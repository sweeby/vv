#!/usr/bin/env python3
"""Lokale webserver + status-proxy + Discord rollen voor Amsterdam Roleplay."""
import http.server
import json
import re
import socketserver
import subprocess
import sys
import urllib.error
import urllib.parse
import urllib.request
from datetime import datetime, timezone
from pathlib import Path

PORT = 8080
ROOT = Path(__file__).resolve().parent
DEFAULT_IP = "185.229.35.13"
DEFAULT_PORT = 30120
DISCORD_CONFIG = ROOT / "discord-config.json"
STRIPE_CONFIG = ROOT / "stripe-config.json"
CATALOG_FILE = ROOT / "data" / "tebex-catalog.json"
SYNC_SCRIPT = ROOT / "tools" / "sync-from-tebexwrapper.py"
ORDERS_FILE = ROOT / "data" / "orders.json"
REDEEM_DIR = ROOT / "tebexwrapper" / "tebexwrapper" / "data" / "website-redeem"
WEBHOOK_CONFIG = ROOT / "webhook-config.json"
WEBSITE_CONFIG = ROOT / "website-config.json"
LOGS_FILE = ROOT / "data" / "website-logs.json"
MAX_WEBSITE_LOGS = 500


def load_discord_config():
    for path in (DISCORD_CONFIG, ROOT / "discord-config.example.json"):
        if not path.exists():
            continue
        try:
            data = json.loads(path.read_text(encoding="utf-8"))
            token = str(data.get("botToken") or "").strip()
            guild = str(data.get("guildId") or "").strip()
            if token and guild:
                return {"botToken": token, "guildId": guild}
        except (json.JSONDecodeError, OSError):
            continue
    return None


def load_stripe_config():
    for path in (STRIPE_CONFIG, ROOT / "stripe-config.example.json"):
        if not path.exists():
            continue
        try:
            data = json.loads(path.read_text(encoding="utf-8"))
            secret = str(data.get("secretKey") or "").strip()
            publishable = str(data.get("publishableKey") or "").strip()
            if not secret or not publishable:
                continue
            if "JOUW_STRIPE" in secret or "JOUW_STRIPE" in publishable:
                continue
            return {
                "enabled": data.get("enabled", True) is not False,
                "secretKey": secret,
                "publishableKey": publishable,
                "baseUrl": str(data.get("baseUrl") or "").strip().rstrip("/"),
            }
        except (json.JSONDecodeError, OSError):
            continue
    return None


def stripe_base_url(handler=None):
    cfg = load_stripe_config() or {}
    if cfg.get("baseUrl"):
        return cfg["baseUrl"]
    if handler:
        host = handler.headers.get("Host") or f"localhost:{PORT}"
        proto = handler.headers.get("X-Forwarded-Proto") or "http"
        return f"{proto}://{host}"
    return f"http://localhost:{PORT}"


def stripe_api(method, path, secret_key, params=None):
    url = f"https://api.stripe.com/v1{path}"
    headers = {
        "Authorization": f"Bearer {secret_key}",
        "User-Agent": "AmsterdamRP-Store/1.0",
    }
    data = None
    if params is not None:
        headers["Content-Type"] = "application/x-www-form-urlencoded"
        data = urllib.parse.urlencode(params, doseq=True).encode("utf-8")
    req = urllib.request.Request(url, data=data, headers=headers, method=method)
    try:
        with urllib.request.urlopen(req, timeout=20) as resp:
            raw = resp.read().decode("utf-8")
            return resp.status, json.loads(raw) if raw else {}
    except urllib.error.HTTPError as e:
        raw = e.read().decode("utf-8", errors="replace")
        try:
            err = json.loads(raw)
        except json.JSONDecodeError:
            err = {"message": raw or str(e)}
        return e.code, err


def load_catalog():
    if not CATALOG_FILE.exists():
        return None
    try:
        return json.loads(CATALOG_FILE.read_text(encoding="utf-8"))
    except (json.JSONDecodeError, OSError):
        return None


def run_catalog_sync():
    if not SYNC_SCRIPT.exists():
        return False, "Sync-script niet gevonden (tools/sync-from-tebexwrapper.py)"
    try:
        result = subprocess.run(
            [sys.executable, str(SYNC_SCRIPT)],
            cwd=str(ROOT),
            capture_output=True,
            text=True,
            timeout=120,
            check=False,
        )
    except (OSError, subprocess.TimeoutExpired) as exc:
        return False, str(exc)
    if result.returncode != 0:
        err = (result.stderr or result.stdout or "sync mislukt").strip()
        return False, err
    catalog = load_catalog()
    if not catalog:
        return False, "Catalog kon niet worden gelezen na sync"
    return True, catalog


def load_webhook_config():
    if not WEBHOOK_CONFIG.exists():
        return None
    try:
        data = json.loads(WEBHOOK_CONFIG.read_text(encoding="utf-8"))
        if data.get("webhookUrl"):
            return data
    except (json.JSONDecodeError, OSError):
        pass
    return None


def load_website_config():
    if not WEBSITE_CONFIG.exists():
        return {"redeemSecret": "3df12bb153055b3771065713c57fe8a41f1765d0"}
    try:
        return json.loads(WEBSITE_CONFIG.read_text(encoding="utf-8"))
    except (json.JSONDecodeError, OSError):
        return {"redeemSecret": "3df12bb153055b3771065713c57fe8a41f1765d0"}


def send_discord_webhook(title, description, color=3447003, fields=None):
    cfg = load_webhook_config()
    if not cfg:
        return False
    embed = {
        "title": title,
        "description": description,
        "color": color,
        "timestamp": datetime.now(timezone.utc).isoformat(),
        "footer": {"text": "Amsterdam RP Webstore"},
    }
    if fields:
        embed["fields"] = fields
    payload = {
        "username": cfg.get("username") or "Amsterdam RP Webstore",
        "embeds": [embed],
    }
    if cfg.get("avatarUrl"):
        payload["avatar_url"] = cfg["avatarUrl"]
    data = json.dumps(payload).encode("utf-8")
    req = urllib.request.Request(
        cfg["webhookUrl"],
        data=data,
        headers={"Content-Type": "application/json", "User-Agent": "AmsterdamRP-Store/1.0"},
        method="POST",
    )
    try:
        with urllib.request.urlopen(req, timeout=10):
            return True
    except urllib.error.URLError:
        return False


def load_orders():
    if not ORDERS_FILE.exists():
        return []
    try:
        data = json.loads(ORDERS_FILE.read_text(encoding="utf-8"))
        return data if isinstance(data, list) else []
    except (json.JSONDecodeError, OSError):
        return []


def save_orders(orders):
    ORDERS_FILE.parent.mkdir(parents=True, exist_ok=True)
    ORDERS_FILE.write_text(json.dumps(orders, ensure_ascii=False, indent=2), encoding="utf-8")


def find_order(code):
    code = str(code or "").strip().upper()
    for order in load_orders():
        if str(order.get("code", "")).upper() == code:
            return order
    return None


def mark_order_paid(code, payment_method="manual"):
    order = find_order(code)
    if not order:
        return None, "Bestelling niet gevonden"
    if str(order.get("status", "")).lower() == "betaald":
        return order, None
    order["status"] = "betaald"
    order["paidAt"] = datetime.now(timezone.utc).isoformat()
    order["paymentMethod"] = payment_method
    upsert_order(order)
    write_redeem_file(order)
    send_discord_webhook(
        "Bestelling betaald — klaar voor /redeem",
        (
            f"**Code:** `{order['code']}`\n"
            f"**Speler:** {order.get('ingameId', '—')}\n"
            f"**Totaal:** EUR {float(order.get('total') or 0):.2f}\n"
            f"**Betaalmethode:** {payment_method}\n\n"
            f"Speler kan in-game: `/redeem {order['code']}`"
        ),
        color=5763719,
    )
    append_website_log(
        "order_paid",
        f"Bestelling betaald {order['code']}",
        f"Klaar voor /redeem · EUR {float(order.get('total') or 0):.2f} · {payment_method}",
        {"code": order["code"], "ingameId": order.get("ingameId"), "paymentMethod": payment_method},
    )
    return order, None


def upsert_order(order):
    orders = load_orders()
    code = str(order.get("code", "")).upper()
    order["code"] = code
    replaced = False
    for i, existing in enumerate(orders):
        if str(existing.get("code", "")).upper() == code:
            orders[i] = {**existing, **order}
            replaced = True
            break
    if not replaced:
        orders.insert(0, order)
    save_orders(orders)
    return order


def build_redeem_payload(order):
    return {
        "code": order.get("code"),
        "status": order.get("status"),
        "ingameId": order.get("ingameId"),
        "discordId": order.get("discordId"),
        "email": order.get("email"),
        "total": order.get("total"),
        "deliverables": order.get("deliverables") or [],
        "items": order.get("items") or [],
        "commands": order.get("commands") or [],
    }


def write_redeem_file(order):
    REDEEM_DIR.mkdir(parents=True, exist_ok=True)
    code = str(order.get("code", "")).upper()
    path = REDEEM_DIR / f"{code}.json"
    path.write_text(json.dumps(build_redeem_payload(order), ensure_ascii=False, indent=2), encoding="utf-8")


def remove_redeem_file(code):
    code = str(code or "").upper()
    path = REDEEM_DIR / f"{code}.json"
    if path.exists():
        path.unlink(missing_ok=True)


def check_redeem_secret(query):
    params = urllib.parse.parse_qs(query or "")
    secret = (params.get("secret") or [""])[0]
    expected = str(load_website_config().get("redeemSecret") or "")
    return secret and expected and secret == expected


def load_website_logs():
    if not LOGS_FILE.exists():
        return []
    try:
        data = json.loads(LOGS_FILE.read_text(encoding="utf-8"))
        return data if isinstance(data, list) else []
    except (json.JSONDecodeError, OSError):
        return []


def save_website_logs(logs):
    LOGS_FILE.parent.mkdir(parents=True, exist_ok=True)
    LOGS_FILE.write_text(json.dumps(logs, ensure_ascii=False, indent=2), encoding="utf-8")


def append_website_log(log_type, title, message="", meta=None):
    logs = load_website_logs()
    entry = {
        "id": f"{int(datetime.now(timezone.utc).timestamp())}-{len(logs)}",
        "type": str(log_type or "info"),
        "title": str(title or ""),
        "message": str(message or ""),
        "meta": meta if isinstance(meta, dict) else {},
        "at": datetime.now(timezone.utc).isoformat(),
    }
    logs.insert(0, entry)
    save_website_logs(logs[:MAX_WEBSITE_LOGS])
    return entry


def json_response(handler, status, body):
    payload = json.dumps(body).encode("utf-8")
    handler.send_response(status)
    handler.send_header("Content-Type", "application/json; charset=utf-8")
    handler.send_header("Access-Control-Allow-Origin", "*")
    handler.send_header("Access-Control-Allow-Methods", "GET, POST, OPTIONS")
    handler.send_header("Access-Control-Allow-Headers", "Content-Type")
    handler.send_header("Content-Length", str(len(payload)))
    handler.end_headers()
    handler.wfile.write(payload)


def discord_api(method, path, token, body=None):
    url = f"https://discord.com/api/v10{path}"
    headers = {
        "Authorization": f"Bot {token}",
        "User-Agent": "AmsterdamRP-Store/1.0",
    }
    data = None
    if body is not None:
        headers["Content-Type"] = "application/json"
        data = json.dumps(body).encode("utf-8")
    req = urllib.request.Request(url, data=data, headers=headers, method=method)
    try:
        with urllib.request.urlopen(req, timeout=10) as resp:
            raw = resp.read().decode("utf-8")
            return resp.status, json.loads(raw) if raw else {}
    except urllib.error.HTTPError as e:
        raw = e.read().decode("utf-8", errors="replace")
        try:
            err = json.loads(raw)
        except json.JSONDecodeError:
            err = {"message": raw or str(e)}
        return e.code, err


class Handler(http.server.SimpleHTTPRequestHandler):
    def __init__(self, *args, **kwargs):
        super().__init__(*args, directory=str(ROOT), **kwargs)

    @staticmethod
    def api_path(raw_path):
        path = urllib.parse.urlparse(raw_path).path
        return path.rstrip("/") or "/"

    def end_headers(self):
        self.send_header("Cache-Control", "no-store")
        super().end_headers()

    def do_OPTIONS(self):
        self.send_response(204)
        self.send_header("Access-Control-Allow-Origin", "*")
        self.send_header("Access-Control-Allow-Methods", "GET, POST, OPTIONS")
        self.send_header("Access-Control-Allow-Headers", "Content-Type")
        self.end_headers()

    def do_GET(self):
        parsed = urllib.parse.urlparse(self.path)
        path = self.api_path(self.path)
        if path in ("/api/status", "/status.php"):
            self.handle_status(parsed.query)
            return
        if path == "/api/discord/widget":
            self.handle_discord_widget(parsed.query)
            return
        if path == "/api/catalog":
            self.handle_catalog()
            return
        if path == "/api/sync-catalog":
            self.handle_sync_catalog()
            return
        if path == "/api/orders":
            self.handle_orders_list()
            return
        if path == "/api/logs":
            self.handle_logs_get(parsed.query)
            return
        if path == "/api/stripe/config":
            self.handle_stripe_config()
            return
        redeem_match = re.match(r"^/api/redeem/([^/]+)$", path)
        if redeem_match:
            self.handle_redeem_get(redeem_match.group(1), parsed.query)
            return
        super().do_GET()

    def do_POST(self):
        path = self.api_path(self.path)
        if path == "/api/discord/assign-roles":
            length = int(self.headers.get("Content-Length", 0))
            raw = self.rfile.read(length).decode("utf-8") if length else "{}"
            try:
                body = json.loads(raw)
            except json.JSONDecodeError:
                json_response(self, 400, {"ok": False, "error": "Ongeldige JSON"})
                return
            self.handle_assign_roles(body)
            return
        if path == "/api/sync-catalog":
            self.handle_sync_catalog()
            return
        if path == "/api/orders":
            length = int(self.headers.get("Content-Length", 0))
            raw = self.rfile.read(length).decode("utf-8") if length else "{}"
            try:
                body = json.loads(raw)
            except json.JSONDecodeError:
                json_response(self, 400, {"ok": False, "error": "Ongeldige JSON"})
                return
            self.handle_orders_create(body)
            return
        paid_match = re.match(r"^/api/orders/([^/]+)/paid$", path)
        if paid_match:
            self.handle_order_paid(paid_match.group(1))
            return
        complete_match = re.match(r"^/api/redeem/([^/]+)/complete$", path)
        if complete_match:
            length = int(self.headers.get("Content-Length", 0))
            raw = self.rfile.read(length).decode("utf-8") if length else "{}"
            try:
                body = json.loads(raw)
            except json.JSONDecodeError:
                body = {}
            self.handle_redeem_complete(
                complete_match.group(1),
                urllib.parse.urlparse(self.path).query,
                body,
            )
            return
        if path == "/api/logs":
            length = int(self.headers.get("Content-Length", 0))
            raw = self.rfile.read(length).decode("utf-8") if length else "{}"
            try:
                body = json.loads(raw)
            except json.JSONDecodeError:
                json_response(self, 400, {"ok": False, "error": "Ongeldige JSON"})
                return
            self.handle_logs_create(body)
            return
        if path == "/api/stripe/create-checkout-session":
            length = int(self.headers.get("Content-Length", 0))
            raw = self.rfile.read(length).decode("utf-8") if length else "{}"
            try:
                body = json.loads(raw)
            except json.JSONDecodeError:
                json_response(self, 400, {"ok": False, "error": "Ongeldige JSON"})
                return
            self.handle_stripe_create_session(body)
            return
        if path == "/api/stripe/confirm":
            length = int(self.headers.get("Content-Length", 0))
            raw = self.rfile.read(length).decode("utf-8") if length else "{}"
            try:
                body = json.loads(raw)
            except json.JSONDecodeError:
                json_response(self, 400, {"ok": False, "error": "Ongeldige JSON"})
                return
            self.handle_stripe_confirm(body)
            return
        json_response(self, 404, {"ok": False, "error": "Niet gevonden"})

    def handle_status(self, query):
        params = urllib.parse.parse_qs(query)
        ip = (params.get("ip") or [DEFAULT_IP])[0]
        port = int((params.get("port") or [str(DEFAULT_PORT)])[0])
        url = f"http://{ip}:{port}/dynamic.json"
        try:
            req = urllib.request.Request(url, headers={"User-Agent": "AmsterdamRP-Status/1.0"})
            with urllib.request.urlopen(req, timeout=6) as resp:
                data = json.loads(resp.read().decode())
            body = {
                "online": True,
                "clients": int(data.get("clients", 0)),
                "max": int(data.get("sv_maxclients", 128)),
                "hostname": data.get("hostname", ""),
            }
        except (urllib.error.URLError, TimeoutError, ValueError, json.JSONDecodeError):
            body = {"online": False, "clients": 0, "max": 128}
        json_response(self, 200, body)

    def handle_discord_widget(self, query):
        params = urllib.parse.parse_qs(query)
        guild_id = (params.get("guildId") or [""])[0].strip()
        cfg = load_discord_config()
        bot_error = None

        if cfg and cfg.get("botToken"):
            target_guild = guild_id or cfg.get("guildId")
            status, data = discord_api(
                "GET",
                f"/guilds/{target_guild}?with_counts=true",
                cfg["botToken"],
            )
            if status == 200 and isinstance(data, dict):
                json_response(
                    self,
                    200,
                    {
                        "id": data.get("id"),
                        "name": data.get("name"),
                        "presence_count": int(data.get("approximate_presence_count") or 0),
                        "member_count": int(data.get("approximate_member_count") or 0),
                        "source": "bot",
                    },
                )
                return
            bot_error = data if isinstance(data, dict) else {"message": str(data)}

        target = guild_id or (cfg or {}).get("guildId") or ""
        if not target:
            json_response(self, 400, {"error": "guildId ontbreekt"})
            return

        url = f"https://discord.com/api/guilds/{target}/widget.json"
        try:
            req = urllib.request.Request(url, headers={"User-Agent": "AmsterdamRP-Store/1.0"})
            with urllib.request.urlopen(req, timeout=8) as resp:
                data = json.loads(resp.read().decode())
            json_response(
                self,
                200,
                {
                    "presence_count": int(data.get("presence_count") or 0),
                    "member_count": len(data.get("members") or []),
                    "source": "widget",
                },
            )
        except (urllib.error.URLError, TimeoutError, json.JSONDecodeError) as exc:
            hint = "Start via start-localhost.bat en controleer discord-config.json (botToken + guildId)."
            json_response(
                self,
                502,
                {
                    "error": "Discord stats niet beschikbaar",
                    "hint": hint,
                    "botError": bot_error,
                    "detail": str(exc),
                },
            )

    def handle_assign_roles(self, body):
        cfg = load_discord_config()
        if not cfg:
            json_response(self, 503, {
                "ok": False,
                "error": "discord-config.json ontbreekt. Kopieer discord-config.example.json en vul je bot-token in.",
            })
            return

        discord_id = str(body.get("discordId", "")).strip()
        role_ids = body.get("roleIds") or []
        if not discord_id.isdigit() or len(discord_id) < 17:
            json_response(self, 400, {"ok": False, "error": "Ongeldige Discord ID"})
            return
        if not role_ids:
            json_response(self, 400, {"ok": False, "error": "Geen rollen opgegeven"})
            return

        token = cfg["botToken"]
        guild = cfg["guildId"]
        assigned = []
        errors = []

        for role_id in role_ids:
            rid = str(role_id).strip()
            if not rid.isdigit():
                continue
            status, result = discord_api(
                "PUT",
                f"/guilds/{guild}/members/{discord_id}/roles/{rid}",
                token,
            )
            if status in (204, 200):
                assigned.append(rid)
            else:
                msg = result.get("message", "Onbekende fout") if isinstance(result, dict) else str(result)
                errors.append(f"{rid}: {msg}")

        if assigned and not errors:
            json_response(self, 200, {"ok": True, "assigned": assigned})
            append_website_log(
                "discord_roles",
                "Discord rollen toegekend",
                f"{len(assigned)} rol(len) voor Discord ID {discord_id}",
                {"discordId": discord_id, "roleIds": assigned},
            )
        elif assigned:
            json_response(self, 207, {"ok": True, "assigned": assigned, "errors": errors})
            append_website_log(
                "discord_roles",
                "Discord rollen deels toegekend",
                "; ".join(errors),
                {"discordId": discord_id, "assigned": assigned, "errors": errors},
            )
        else:
            json_response(self, 400, {"ok": False, "error": "; ".join(errors) or "Rollen toekennen mislukt"})
            append_website_log(
                "error",
                "Discord rollen mislukt",
                "; ".join(errors) or "Onbekende fout",
                {"discordId": discord_id, "roleIds": role_ids},
            )

    def handle_catalog(self):
        catalog = load_catalog()
        if not catalog:
            json_response(self, 404, {"ok": False, "error": "Catalog ontbreekt. Run sync in admin."})
            return
        json_response(self, 200, {"ok": True, "catalog": catalog})

    def handle_sync_catalog(self):
        ok, result = run_catalog_sync()
        if not ok:
            append_website_log("error", "Catalog sync mislukt", str(result))
            json_response(self, 500, {"ok": False, "error": result})
            return
        append_website_log(
            "catalog_sync",
            "Tebexwrapper gesynchroniseerd",
            f"{result.get('productCount', 0)} producten geladen",
            {"generatedAt": result.get("generatedAt"), "productCount": result.get("productCount")},
        )
        json_response(
            self,
            200,
            {
                "ok": True,
                "productCount": result.get("productCount", 0),
                "generatedAt": result.get("generatedAt"),
                "catalog": result,
            },
        )

    def handle_orders_list(self):
        json_response(self, 200, {"ok": True, "orders": load_orders()})

    def handle_orders_create(self, body):
        code = str(body.get("code", "")).strip().upper()
        if not code or not code.startswith("ARP-"):
            json_response(self, 400, {"ok": False, "error": "Ongeldige bestelcode"})
            return
        order = upsert_order(
            {
                **body,
                "code": code,
                "status": body.get("status") or "open",
                "redeemed": False,
                "createdAt": body.get("date") or datetime.now(timezone.utc).isoformat(),
            }
        )
        items_text = "\n".join(
            f"- {item.get('qty', 1)}x {item.get('name', item.get('id', '?'))}"
            for item in (order.get("items") or [])
        )
        send_discord_webhook(
            "Nieuwe webstore bestelling",
            (
                f"**Code:** `{code}`\n"
                f"**Speler:** {order.get('ingameId', '—')}\n"
                f"**Discord:** {order.get('discordId', '—')}\n"
                f"**E-mail:** {order.get('email', '—')}\n"
                f"**Totaal:** EUR {float(order.get('total') or 0):.2f}\n\n"
                f"**Items:**\n{items_text or '—'}"
            ),
            color=3447003,
        )
        append_website_log(
            "order_new",
            f"Nieuwe bestelling {code}",
            f"EUR {float(order.get('total') or 0):.2f} · {order.get('ingameId', '—')}",
            {
                "code": code,
                "total": order.get("total"),
                "ingameId": order.get("ingameId"),
                "discordId": order.get("discordId"),
                "items": order.get("items"),
            },
        )
        json_response(self, 200, {"ok": True, "order": order})

    def handle_order_paid(self, code):
        order, err = mark_order_paid(code, "manual")
        if err:
            json_response(self, 404, {"ok": False, "error": err})
            return
        json_response(self, 200, {"ok": True, "order": order})

    def handle_stripe_config(self):
        cfg = load_stripe_config()
        if not cfg or not cfg.get("enabled"):
            json_response(self, 200, {"ok": True, "enabled": False})
            return
        json_response(
            self,
            200,
            {
                "ok": True,
                "enabled": True,
                "publishableKey": cfg["publishableKey"],
            },
        )

    def handle_stripe_create_session(self, body):
        cfg = load_stripe_config()
        if not cfg or not cfg.get("enabled"):
            json_response(self, 503, {"ok": False, "error": "Stripe niet geconfigureerd"})
            return

        code = str(body.get("orderCode") or body.get("code") or "").strip().upper()
        order = find_order(code)
        if not order:
            json_response(self, 404, {"ok": False, "error": "Bestelling niet gevonden"})
            return
        if str(order.get("status", "")).lower() == "betaald":
            json_response(self, 400, {"ok": False, "error": "Bestelling is al betaald"})
            return

        total = float(order.get("total") or 0)
        if total < 0.5:
            json_response(self, 400, {"ok": False, "error": "Minimumbedrag is €0,50"})
            return

        base = stripe_base_url(self)
        success_url = f"{base}/store.html?stripe=success&session_id={{CHECKOUT_SESSION_ID}}"
        cancel_url = f"{base}/store.html?stripe=cancel&order={urllib.parse.quote(code)}"

        items = order.get("items") or []
        item_summary = ", ".join(
            f"{item.get('qty', 1)}x {item.get('name', item.get('id', '?'))}"
            for item in items
        ) or f"Bestelling {code}"

        params = {
            "mode": "payment",
            "success_url": success_url,
            "cancel_url": cancel_url,
            "client_reference_id": code,
            "customer_email": str(order.get("email") or ""),
            "metadata[order_code]": code,
            "line_items[0][quantity]": "1",
            "line_items[0][price_data][currency]": "eur",
            "line_items[0][price_data][product_data][name]": f"AmsterdamRP {code}",
            "line_items[0][price_data][product_data][description]": item_summary[:500],
            "line_items[0][price_data][unit_amount]": str(int(round(total * 100))),
        }

        status, data = stripe_api("POST", "/checkout/sessions", cfg["secretKey"], params)
        if status != 200 or not isinstance(data, dict) or not data.get("url"):
            msg = data.get("error", {}).get("message") if isinstance(data, dict) else str(data)
            json_response(self, 502, {"ok": False, "error": msg or "Stripe sessie mislukt"})
            append_website_log("error", "Stripe checkout mislukt", msg or "Onbekende fout", {"code": code})
            return

        order["stripeSessionId"] = data.get("id")
        upsert_order(order)
        append_website_log(
            "order_new",
            f"Stripe checkout gestart {code}",
            f"EUR {total:.2f}",
            {"code": code, "sessionId": data.get("id")},
        )
        json_response(
            self,
            200,
            {"ok": True, "url": data.get("url"), "sessionId": data.get("id")},
        )

    def handle_stripe_confirm(self, body):
        cfg = load_stripe_config()
        if not cfg or not cfg.get("enabled"):
            json_response(self, 503, {"ok": False, "error": "Stripe niet geconfigureerd"})
            return

        session_id = str(body.get("sessionId") or body.get("session_id") or "").strip()
        if not session_id:
            json_response(self, 400, {"ok": False, "error": "sessionId ontbreekt"})
            return

        status, session = stripe_api(
            "GET",
            f"/checkout/sessions/{urllib.parse.quote(session_id, safe='')}",
            cfg["secretKey"],
        )
        if status != 200 or not isinstance(session, dict):
            msg = session.get("error", {}).get("message") if isinstance(session, dict) else "Stripe sessie ongeldig"
            json_response(self, 400, {"ok": False, "error": msg})
            return

        if session.get("payment_status") != "paid":
            json_response(self, 400, {"ok": False, "error": "Betaling nog niet voltooid"})
            return

        code = (
            (session.get("metadata") or {}).get("order_code")
            or session.get("client_reference_id")
            or ""
        ).strip().upper()
        if not code:
            json_response(self, 400, {"ok": False, "error": "Bestelcode ontbreekt in Stripe sessie"})
            return

        order = find_order(code)
        if not order:
            json_response(self, 404, {"ok": False, "error": "Bestelling niet gevonden"})
            return

        expected_cents = int(round(float(order.get("total") or 0) * 100))
        paid_cents = int(session.get("amount_total") or 0)
        if expected_cents > 0 and abs(paid_cents - expected_cents) > 1:
            json_response(
                self,
                400,
                {"ok": False, "error": "Betaald bedrag komt niet overeen met bestelling"},
            )
            return

        order, err = mark_order_paid(code, "stripe")
        if err:
            json_response(self, 404, {"ok": False, "error": err})
            return
        order["stripeSessionId"] = session_id
        order["stripePaymentIntent"] = session.get("payment_intent")
        upsert_order(order)
        json_response(self, 200, {"ok": True, "order": order})

    def handle_redeem_get(self, code, query):
        if not check_redeem_secret(query):
            json_response(self, 401, {"ok": False, "error": "Ongeldige secret"})
            return
        order = find_order(code)
        if not order:
            json_response(self, 404, {"ok": False, "error": "Bestelling niet gevonden"})
            return
        if str(order.get("status", "")).lower() != "betaald":
            json_response(self, 400, {"ok": False, "error": "Bestelling nog niet betaald"})
            return
        if order.get("redeemed"):
            json_response(self, 400, {"ok": False, "error": "Al ingewisseld"})
            return
        json_response(self, 200, {"ok": True, "order": build_redeem_payload(order)})

    def handle_redeem_complete(self, code, query, body):
        if not check_redeem_secret(query):
            json_response(self, 401, {"ok": False, "error": "Ongeldige secret"})
            return
        order = find_order(code)
        if not order:
            json_response(self, 404, {"ok": False, "error": "Bestelling niet gevonden"})
            return
        order["redeemed"] = True
        order["redeemedAt"] = datetime.now(timezone.utc).isoformat()
        order["redeemedBy"] = body.get("playerName") or body.get("identifier") or ""
        upsert_order(order)
        remove_redeem_file(code)
        items_text = "\n".join(
            f"- {d.get('type', '?')}: {d.get('id', d.get('name', '?'))}"
            for d in (order.get("deliverables") or [])
        )
        send_discord_webhook(
            "Website /redeem voltooid",
            (
                f"**Code:** `{order['code']}`\n"
                f"**Speler:** {order.get('redeemedBy') or order.get('ingameId', '—')}\n\n"
                f"**Geleverd:**\n{items_text or '—'}"
            ),
            color=3066993,
        )
        append_website_log(
            "redeem_complete",
            f"/redeem voltooid {order['code']}",
            order.get("redeemedBy") or order.get("ingameId") or "—",
            {"code": order["code"], "deliverables": order.get("deliverables")},
        )
        json_response(self, 200, {"ok": True})

    def handle_logs_get(self, query):
        params = urllib.parse.parse_qs(query)
        limit = min(int((params.get("limit") or ["200"])[0]), MAX_WEBSITE_LOGS)
        type_filter = (params.get("type") or [""])[0].strip()
        logs = load_website_logs()
        if type_filter:
            logs = [x for x in logs if x.get("type") == type_filter]
        json_response(self, 200, {"ok": True, "logs": logs[:limit], "total": len(logs)})

    def handle_logs_create(self, body):
        log_type = str(body.get("type") or "info").strip()[:32]
        title = str(body.get("title") or "Log").strip()[:120]
        message = str(body.get("message") or "").strip()[:2000]
        meta = body.get("meta") if isinstance(body.get("meta"), dict) else {}
        entry = append_website_log(log_type, title, message, meta)
        json_response(self, 200, {"ok": True, "log": entry})


if __name__ == "__main__":
    socketserver.TCPServer.allow_reuse_address = True
    try:
        httpd = socketserver.TCPServer(("", PORT), Handler)
    except OSError:
        print(f"Poort {PORT} is al in gebruik. Sluit het andere venster en probeer opnieuw.")
        raise SystemExit(1)
    dc = load_discord_config()
    st = load_stripe_config()
    print("=" * 44)
    print("  Amsterdam Roleplay - lokale webserver")
    print(f"  Site:  http://localhost:{PORT}")
    print(f"  Admin: http://localhost:{PORT}/admin.html")
    print(f"  Status-proxy: /api/status")
    print(f"  Catalog:      /api/catalog ({'ok' if CATALOG_FILE.exists() else 'sync nodig'})")
    wh = load_webhook_config()
    print(f"  Webhook:      {'gekoppeld' if wh else 'webhook-config.json instellen'}")
    print(f"  Orders:       /api/orders")
    print(f"  Logs:         /api/logs")
    print(f"  Discord: {'gekoppeld' if dc else 'discord-config.json nog instellen'}")
    print(f"  Stripe:  {'gekoppeld' if st and st.get('enabled') else 'stripe-config.json instellen'}")
    print("  (sluit dit venster om te stoppen)")
    print("=" * 44)
    httpd.serve_forever()
