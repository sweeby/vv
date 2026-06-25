#!/usr/bin/env python3
"""Parse tebexwrapper/config.lua → data/tebex-catalog.json for the webstore."""

from __future__ import annotations

import json
import re
import sys
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
CONFIG = ROOT / "tebexwrapper" / "tebexwrapper" / "config.lua"
OUT = ROOT / "data" / "tebex-catalog.json"

CATEGORY_LABELS = {
    "killmessages": "Kill Messages",
    "fireworks": "Vuurwerk",
    "vip": "VIP",
    "autos": "Voertuigen",
    "wapens": "Wapens",
    "geld": "Geld",
    "ammo": "Munitie",
    "LimiedEdition": "Limited Edition",
    "taken": "Taken",
    "wapenloodsen": "Wapenloodsen",
    "drugsloodslevels": "Drugsloods Levels",
    "tunership": "Tunerschip",
    "packs": "Pakketten",
    "crates": "Mystery Crates",
    "coins": "Coins",
}

COIN_EUR_RATE = 1.0

# Officiële coin-pakketten (1 coin = €1), zelfde als Tebex store
CANONICAL_COIN_PACKAGES = [
    (600, 600.0),
    (300, 300.0),
    (150, 150.0),
    (100, 100.0),
    (75, 75.0),
    (50, 50.0),
    (35, 35.0),
    (20, 20.0),
    (15, 15.0),
    (5, 5.0),
]


def read_config() -> str:
    return CONFIG.read_text(encoding="utf-8")


def extract_block(text: str, marker: str, end_marker: str | None = None) -> str:
    start = text.find(marker)
    if start < 0:
        return ""
    start += len(marker)
    if end_marker:
        end = text.find(end_marker, start)
        if end < 0:
            return text[start:]
        return text[start:end]
    return text[start:]


def balanced_brace_slice(text: str, open_index: int) -> tuple[str, int]:
    depth = 0
    i = open_index
    while i < len(text):
        ch = text[i]
        if ch == "{":
            depth += 1
        elif ch == "}":
            depth -= 1
            if depth == 0:
                return text[open_index : i + 1], i + 1
        i += 1
    return text[open_index:], len(text)


def strip_comments(line: str) -> str:
    out = []
    in_str = None
    i = 0
    while i < len(line):
        ch = line[i]
        if in_str:
            out.append(ch)
            if ch == in_str and (i == 0 or line[i - 1] != "\\"):
                in_str = None
            i += 1
            continue
        if ch in ("'", '"'):
            in_str = ch
            out.append(ch)
            i += 1
            continue
        if ch == "-" and i + 1 < len(line) and line[i + 1] == "-":
            break
        out.append(ch)
        i += 1
    return "".join(out)


def parse_lua_string(value: str) -> str | None:
    value = value.strip()
    if not value:
        return None
    m = re.match(r"^['\"](.*)['\"]$", value, re.DOTALL)
    if m:
        return m.group(1)
    m = re.match(r"^\[(=*)\[(.*)\]\1\]$", value, re.DOTALL)
    if m:
        return m.group(2)
    return value


def parse_field(block: str, key: str):
    pattern = re.compile(
        rf"(?<![\w]){re.escape(key)}\s*=\s*"
        r"(?:"
        r"(['\"][^'\"]*['\"])|"
        r"(\[\[.*?\]\])|"
        r"(\[\=[^\]]*\=\])|"
        r"(-?\d+(?:\.\d+)?)|"
        r"(true|false)"
        r")",
        re.DOTALL,
    )
    m = pattern.search(block)
    if not m:
        return None
    for g in m.groups():
        if g is None:
            continue
        if g in ("true", "false"):
            return g == "true"
        if re.fullmatch(r"-?\d+(?:\.\d+)?", g):
            return float(g) if "." in g else int(g)
        return parse_lua_string(g)
    return None


def parse_images(block: str) -> list[str]:
    m = re.search(r"images\s*=\s*\{", block)
    if not m:
        return []
    inner, _ = balanced_brace_slice(block, m.end() - 1)
    urls = re.findall(r"['\"](https?://[^'\"]+)['\"]", inner)
    return urls


def parse_pack_items(block: str) -> list[dict]:
    m = re.search(r"items\s*=\s*\{", block)
    if not m:
        return []
    inner, _ = balanced_brace_slice(block, m.end() - 1)
    items = []
    idx = 0
    while idx < len(inner):
        if inner[idx] != "{":
            idx += 1
            continue
        item_block, next_idx = balanced_brace_slice(inner, idx)
        idx = next_idx
        items.append(
            {
                "id": parse_field(item_block, "id"),
                "name": parse_field(item_block, "name"),
                "type": parse_field(item_block, "type"),
                "amount": parse_field(item_block, "amount") or 1,
            }
        )
    return items


def slugify(text: str) -> str:
    s = re.sub(r"[^a-z0-9]+", "-", (text or "").lower()).strip("-")
    return s[:48] or "item"


def build_command(product: dict) -> str:
    ptype = product.get("tebexType") or product.get("type") or "item"
    pid = product.get("wrapperId") or product.get("id")
    amount = product.get("amount") or 1

    if product.get("category") == "coins":
        coins = product.get("coinAmount") or amount
        tebex_id = product.get("tebexPackageId") or coins
        return (
            "matrixwrapper:sendProduct {id} "
            f"{tebex_id} {{price}} {{transaction}}"
        )

    if ptype == "pack":
        return f"matrixwrapper:webDeliver {{id}} pack {pid}"

    return f"matrixwrapper:webDeliver {{id}} {ptype} {pid} {amount}"


def find_category_before(text: str, index: int) -> str | None:
    prefix = text[:index]
    matches = list(re.finditer(r"^\s{8}([A-Za-z_][\w]*)\s*=\s*\{", prefix, re.MULTILINE))
    if not matches:
        return None
    return matches[-1].group(1)


def find_category_title(text: str, cat_key: str, index: int) -> str:
    prefix = text[:index]
    matches = list(re.finditer(rf"^\s{{8}}{re.escape(cat_key)}\s*=\s*\{{", prefix, re.MULTILINE))
    if not matches:
        return CATEGORY_LABELS.get(cat_key, cat_key)
    start = matches[-1].end() - 1
    block, _ = balanced_brace_slice(prefix, start)
    return parse_field(block, "title") or CATEGORY_LABELS.get(cat_key, cat_key)


def parse_all_store_products(store_section: str) -> list[dict]:
    products: list[dict] = []
    seen_keys: set[str] = set()
    idx = 0
    while idx < len(store_section):
        m = re.search(r"\{\s*\n\s+id\s*=", store_section[idx:])
        if not m:
            break
        start = idx + m.start()
        block, next_idx = balanced_brace_slice(store_section, start)
        idx = next_idx
        if block.lstrip().startswith("--"):
            continue
        if parse_field(block, "price") is None:
            continue
        if parse_field(block, "type") is None:
            continue
        raw_id = parse_field(block, "id")
        name = parse_field(block, "name") or raw_id
        if not raw_id or not name:
            continue

        cat_key = find_category_before(store_section, start) or "overig"
        title = find_category_title(store_section, cat_key, start)
        unique = f"{cat_key}-{raw_id}-{slugify(str(name))}"
        if unique in seen_keys:
            n = 2
            while f"{unique}-{n}" in seen_keys:
                n += 1
            unique = f"{unique}-{n}"
        seen_keys.add(unique)

        coin_price = float(parse_field(block, "price"))
        ptype = str(parse_field(block, "type"))
        amount = parse_field(block, "amount") or 1
        description = parse_field(block, "description") or ""
        images = parse_images(block)
        items = parse_pack_items(block) if ptype == "pack" else []

        features = []
        if description:
            features.append(str(description))
        features.append(
            f"{int(coin_price) if coin_price.is_integer() else coin_price} coins in-game waarde"
        )
        if items:
            for it in items[:8]:
                features.append(f"{it.get('name') or it.get('id')} x{it.get('amount', 1)}")
            if len(items) > 8:
                features.append(f"+ {len(items) - 8} extra items")

        products.append(
            {
                "id": unique,
                "wrapperId": str(raw_id),
                "category": cat_key,
                "categoryLabel": title,
                "name": str(name),
                "description": str(description),
                "coinPrice": coin_price,
                "price": round(coin_price * COIN_EUR_RATE, 2),
                "discount": True,
                "type": ptype,
                "tebexType": ptype,
                "amount": amount,
                "image": images[0] if images else "",
                "images": images,
                "packItems": items,
                "features": features,
            }
        )
    return products


def parse_categories(store_section: str) -> list[dict]:
    return parse_all_store_products(store_section)


def parse_discord_roles(text: str) -> dict[str, str]:
    block = extract_block(text, "byProductId = {", "\n    },")
    roles = {}
    for line in block.splitlines():
        line = strip_comments(line).strip()
        m = re.match(r"\['([^']+)'\]\s*=\s*'(\d+)'", line)
        if m:
            roles[m.group(1)] = m.group(2)
            continue
        m = re.match(r"(\w+)\s*=\s*'(\d+)'", line)
        if m:
            roles[m.group(1)] = m.group(2)
    return roles


def parse_coin_packages(_text: str) -> list[dict]:
    products = []
    for coins, price in CANONICAL_COIN_PACKAGES:
        price_key = f"{price:.2f}"
        products.append(
            {
                "id": f"coins-{coins}",
                "wrapperId": str(coins),
                "category": "coins",
                "categoryLabel": "Coins",
                "name": f"{coins} Coins",
                "description": f"{coins} in-game coins",
                "coinPrice": coins,
                "coinAmount": coins,
                "tebexPackageId": coins,
                "price": price,
                "discount": True,
                "type": "coins",
                "tebexType": "coins",
                "amount": coins,
                "image": "",
                "images": [],
                "packItems": [],
                "features": [
                    f"{coins} in-game coins",
                    "Direct geleverd na betaling",
                    f"€{price_key.replace('.', ',')}",
                ],
            }
        )
    return products


def build_catalog() -> dict:
    text = read_config()
    store_section = extract_block(text, "Config.StoreData = {", "\nfunction GiveProduct")
    products = parse_categories(store_section)
    products.extend(parse_coin_packages(text))
    roles = parse_discord_roles(text)

    for product in products:
        lookup = product.get("wrapperId") or product.get("id")
        role_id = roles.get(str(lookup)) or roles.get(product.get("id", ""))
        product["discordRoleId"] = role_id or ""
        product["discordRoleName"] = ""
        product["command"] = build_command(product)

    by_category: dict[str, list] = {}
    for p in products:
        by_category.setdefault(p["category"], []).append(p["id"])

    return {
        "generatedAt": datetime.now(timezone.utc).isoformat(),
        "source": str(CONFIG.relative_to(ROOT)).replace("\\", "/"),
        "coinEurRate": COIN_EUR_RATE,
        "categoryLabels": CATEGORY_LABELS,
        "productCount": len(products),
        "products": products,
        "categories": [
            {
                "id": key,
                "label": CATEGORY_LABELS.get(key, products[0]["categoryLabel"] if by_category.get(key) else key),
                "count": len(by_category.get(key, [])),
            }
            for key in sorted(by_category.keys(), key=lambda k: CATEGORY_LABELS.get(k, k))
        ],
    }


def main() -> int:
    if not CONFIG.exists():
        print(f"Config niet gevonden: {CONFIG}", file=sys.stderr)
        return 1
    catalog = build_catalog()
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(json.dumps(catalog, ensure_ascii=False, indent=2), encoding="utf-8")
    print(f"OK: {catalog['productCount']} producten -> {OUT}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
