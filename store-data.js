/* =====================================================
   Amsterdam Roleplay — gedeelde store-data
   -----------------------------------------------------
   Eén bron van waarheid voor zowel de website (index.html)
   als het admin-menu (admin.html). Alles wordt opgeslagen in
   de browser (localStorage) en kan geëxporteerd worden naar
   store.json voor de FiveM-resource.
   ===================================================== */

const STORE_KEY = "arp_store_v1";
const CART_KEY = "arp_cart_v1";
const ORDERS_KEY = "arp_orders_v1";
const COUPON_KEY = "arp_coupon_v1";

/* ---------- Standaard data (seed) ---------- */
const DEFAULT_DATA = {
  settings: {
    serverName: "Amsterdam Roleplay",
    currency: "€",
    discountPercent: 50,
    bannerEnabled: true,
    bannerText: "−50% KORTING OP ALLES — beperkte tijd!",
    discordInvite: "https://discord.gg/EgdWVuw9jn",
    discordServerId: "1416816652644909109",
    fivemConnect: "https://servers.fivem.net/servers/detail/8emey4v",
    serverIp: "185.229.35.13",
    serverPort: 30120,
    maxSlots: 128,
    // Admin-wachtwoord (verander dit!). Login geldt voor deze browser-sessie.
    adminPassword: "admin123",
    // Hoe wordt er afgerekend? "manual" toont betaalinstructies + bestelcode.
    // Vul payLink in om door te sturen naar een eigen betaallink (Mollie/Stripe/PayPal).
    payLink: "",
    // Discord rollen: bot-token staat in discord-config.json (server-side, niet in browser!)
    discordAutoRoles: true,
    // 1 coin = X euro op de website (pas aan na sync)
    coinEurRate: 1.0,
    // Laatste tebexwrapper sync (ISO datum)
    tebexCatalogAt: "",
  },
  packages: [],
  couponCodes: [
    { id: "c-welkom", code: "WELKOM10", type: "percent", value: 10, active: true, minOrder: 0 },
    { id: "c-vip", code: "VIP5", type: "fixed", value: 5, active: true, minOrder: 10 },
  ],
};

const CATEGORY_LABELS = {
  all: "Alles",
  coins: "Coins",
  killmessages: "Kill Messages",
  fireworks: "Vuurwerk",
  vip: "VIP",
  autos: "Voertuigen",
  wapens: "Wapens",
  geld: "Geld",
  ammo: "Munitie",
  LimiedEdition: "Limited Edition",
  taken: "Taken",
  wapenloodsen: "Wapenloodsen",
  drugsloodslevels: "Drugsloods Levels",
  tunership: "Tunerschip",
  packs: "Pakketten",
  crates: "Mystery Crates",
  ranks: "Ranks",
  voertuigen: "Voertuigen",
};

function mergeCategoryLabels(extra) {
  if (!extra || typeof extra !== "object") return;
  Object.assign(CATEGORY_LABELS, extra);
}

function catalogProductToPackage(product, coinEurRate) {
  const rate = Number(coinEurRate) || 1;
  const coinPrice = Number(product.coinPrice) || Number(product.price) || 0;
  const isCoin = product.category === "coins" || product.tebexType === "coins";
  const price =
    isCoin && product.price != null
      ? Number(product.price)
      : +(coinPrice * rate).toFixed(2);
  return {
    id: product.id,
    wrapperId: product.wrapperId || product.id,
    category: product.category || "overig",
    name: product.name || product.id,
    price,
    coinPrice,
    discount: product.discount !== false,
    badge: product.badge || undefined,
    period: product.period || undefined,
    features: product.features || [],
    command: product.command || "",
    tebexType: product.tebexType || product.type || "",
    amount: product.amount || 1,
    tebexPackageId: product.tebexPackageId || null,
    coinAmount: product.coinAmount || null,
    image: product.image || "",
    discordRoleId: product.discordRoleId || "",
    discordRoleName: product.discordRoleName || "",
    forSale: product.forSale !== false,
  };
}

function buildOrderCommand(pkg, ingameId, orderCode, itemPrice) {
  if (!pkg?.command) return "";
  const price = Number(itemPrice ?? pkg.price ?? 0).toFixed(2);
  return pkg.command
    .replaceAll("{id}", ingameId)
    .replaceAll("{player}", ingameId)
    .replaceAll("{transaction}", orderCode)
    .replaceAll("{price}", price);
}

function buildOrderCommands(cartLines, ingameId, orderCode, settings) {
  const cmds = [];
  cartLines.forEach((line) => {
    const pkg = Store.findPackage(line.id);
    if (!pkg) return;
    const itemPrice = discountedPrice(pkg, settings);
    for (let i = 0; i < line.qty; i++) {
      const cmd = buildOrderCommand(pkg, ingameId, orderCode, itemPrice);
      if (cmd) cmds.push(cmd);
    }
  });
  return cmds;
}

function buildDeliverables(cartLines) {
  const out = [];
  cartLines.forEach((line) => {
    const pkg = Store.findPackage(line.id);
    if (!pkg) return;
    for (let i = 0; i < line.qty; i++) {
      if (pkg.category === "coins" || pkg.tebexType === "coins") {
        out.push({
          type: "coins",
          id: pkg.wrapperId || pkg.id,
          coinAmount: pkg.coinAmount || pkg.amount || 0,
          tebexPackageId: pkg.tebexPackageId || null,
          price: pkg.price,
          name: pkg.name,
          qty: 1,
        });
      } else if (pkg.tebexType === "pack" || pkg.type === "pack") {
        out.push({
          type: "pack",
          id: pkg.wrapperId || pkg.id,
          name: pkg.name,
          qty: 1,
        });
      } else {
        out.push({
          type: pkg.tebexType || pkg.type || "item",
          id: pkg.wrapperId || pkg.id,
          amount: pkg.amount || 1,
          name: pkg.name,
          qty: 1,
        });
      }
    }
  });
  return out;
}

/* ---------- Store helpers ---------- */
const Store = {
  get() {
    try {
      const raw = localStorage.getItem(STORE_KEY);
      if (!raw) return structuredClone(DEFAULT_DATA);
      const data = JSON.parse(raw);
      // settings aanvullen met nieuwe defaults
      data.settings = { ...DEFAULT_DATA.settings, ...(data.settings || {}) };
      if (!Array.isArray(data.packages)) data.packages = structuredClone(DEFAULT_DATA.packages);
      if (!Array.isArray(data.couponCodes)) data.couponCodes = structuredClone(DEFAULT_DATA.couponCodes);
      return data;
    } catch (e) {
      return structuredClone(DEFAULT_DATA);
    }
  },
  save(data) {
    localStorage.setItem(STORE_KEY, JSON.stringify(data));
  },
  reset() {
    localStorage.setItem(STORE_KEY, JSON.stringify(DEFAULT_DATA));
    return structuredClone(DEFAULT_DATA);
  },
  settings() {
    return this.get().settings;
  },
  packages() {
    return this.get().packages;
  },
  packagesForSale() {
    return this.get().packages.filter((p) => p.forSale !== false);
  },
  isForSale(pkg) {
    return !!pkg && pkg.forSale !== false;
  },
  findPackage(id) {
    return this.get().packages.find((p) => p.id === id) || null;
  },
  couponCodes() {
    return this.get().couponCodes || [];
  },
  findCoupon(code) {
    const c = (code || "").trim().toUpperCase();
    if (!c) return null;
    return this.couponCodes().find((x) => x.active && String(x.code).toUpperCase() === c) || null;
  },
  applyCatalog(catalog, options = {}) {
    const data = this.get();
    const rate = options.coinEurRate ?? catalog.coinEurRate ?? data.settings.coinEurRate ?? 1;
    const prevForSale = Object.fromEntries(
      (data.packages || []).map((p) => [p.id, p.forSale !== false])
    );
    mergeCategoryLabels(catalog.categoryLabels);
    data.packages = (catalog.products || []).map((p) => {
      const pkg = catalogProductToPackage(p, rate);
      if (prevForSale[pkg.id] === false) pkg.forSale = false;
      return pkg;
    });
    data.settings.coinEurRate = rate;
    data.settings.tebexCatalogAt = catalog.generatedAt || new Date().toISOString();
    if (options.save !== false) this.save(data);
    return data;
  },
  async loadCatalogFromAnySource() {
    const urls = ["/api/catalog", "/data/tebex-catalog.json"];
    let lastError = null;
    for (const url of urls) {
      try {
        const res = await fetch(url, { cache: "no-store" });
        if (!res.ok) {
          lastError = new Error(`HTTP ${res.status} voor ${url}`);
          continue;
        }
        const body = await res.json();
        const catalog = body.catalog || body;
        if (catalog && Array.isArray(catalog.products) && catalog.products.length) {
          return catalog;
        }
      } catch (e) {
        lastError = e;
      }
    }
    throw lastError || new Error("Catalog niet gevonden");
  },
  async syncFromTebexwrapper(options = {}) {
    // 1) Probeer live sync via server.py
    try {
      const res = await fetch("/api/sync-catalog", { method: "POST", cache: "no-store" });
      if (res.ok) {
        const body = await res.json();
        if (body.ok && body.catalog) {
          return this.applyCatalog(body.catalog, options);
        }
      }
    } catch (e) {
      /* fallback hieronder */
    }

    try {
      const res = await fetch("/api/sync-catalog", { cache: "no-store" });
      if (res.ok) {
        const body = await res.json();
        if (body.ok && body.catalog) {
          return this.applyCatalog(body.catalog, options);
        }
      }
    } catch (e) {
      /* fallback hieronder */
    }

    // 2) Fallback: bestaande catalog JSON
    const catalog = await this.loadCatalogFromAnySource();
    return this.applyCatalog(catalog, options);
  },
  async fetchCatalog() {
    return this.loadCatalogFromAnySource();
  },
};

/* ---------- Kortingscodes ---------- */
const Coupon = {
  getApplied() {
    return localStorage.getItem(COUPON_KEY) || "";
  },
  setApplied(code) {
    if (code) localStorage.setItem(COUPON_KEY, code.trim().toUpperCase());
    else localStorage.removeItem(COUPON_KEY);
  },
  clear() {
    localStorage.removeItem(COUPON_KEY);
  },
  validate(code, orderTotal, settings) {
    const coupon = Store.findCoupon(code);
    if (!coupon) return { ok: false, error: "Ongeldige kortingscode" };
    const min = Number(coupon.minOrder) || 0;
    if (min > 0 && orderTotal < min) {
      return {
        ok: false,
        error: `Minimaal ${formatPrice(min, settings)} bestellen voor deze code`,
      };
    }
    return { ok: true, coupon };
  },
  discountAmount(coupon, orderTotal) {
    if (!coupon) return 0;
    let off = 0;
    if (coupon.type === "fixed") off = Math.min(Number(coupon.value) || 0, orderTotal);
    else off = orderTotal * ((Number(coupon.value) || 0) / 100);
    return +off.toFixed(2);
  },
};

/* ---------- Prijs / korting ---------- */
function discountedPrice(pkg, settings) {
  const pct = pkg.discount ? Number(settings.discountPercent) || 0 : 0;
  return +(pkg.price * (1 - pct / 100)).toFixed(2);
}
function formatPrice(value, settings) {
  return (settings.currency || "€") + value.toFixed(2).replace(".", ",");
}

/* ---------- Cart helpers ---------- */
const Cart = {
  get() {
    try {
      return JSON.parse(localStorage.getItem(CART_KEY)) || [];
    } catch (e) {
      return [];
    }
  },
  save(items) {
    localStorage.setItem(CART_KEY, JSON.stringify(items));
  },
  add(id, qty = 1) {
    const items = this.get();
    const existing = items.find((i) => i.id === id);
    if (existing) existing.qty += qty;
    else items.push({ id, qty });
    this.save(items);
    return items;
  },
  setQty(id, qty) {
    let items = this.get();
    if (qty <= 0) items = items.filter((i) => i.id !== id);
    else {
      const it = items.find((i) => i.id === id);
      if (it) it.qty = qty;
    }
    this.save(items);
    return items;
  },
  remove(id) {
    const items = this.get().filter((i) => i.id !== id);
    this.save(items);
    return items;
  },
  clear() {
    this.save([]);
    Coupon.clear();
  },
  count() {
    return this.get().reduce((n, i) => n + i.qty, 0);
  },
};

/* ---------- Orders (lokaal, zelfde browser) ---------- */
const Orders = {
  get() {
    try {
      return JSON.parse(localStorage.getItem(ORDERS_KEY)) || [];
    } catch (e) {
      return [];
    }
  },
  save(list) {
    localStorage.setItem(ORDERS_KEY, JSON.stringify(list));
  },
  add(order) {
    const list = this.get();
    list.unshift(order);
    this.save(list);
    return order;
  },
  setStatus(code, status) {
    const list = this.get();
    const o = list.find((x) => x.code === code);
    if (o) o.status = status;
    this.save(list);
  },
  update(code, patch) {
    const list = this.get();
    const o = list.find((x) => x.code === code);
    if (o) Object.assign(o, patch);
    this.save(list);
    return o;
  },
  find(code) {
    return this.get().find((x) => x.code === code) || null;
  },
  remove(code) {
    this.save(this.get().filter((x) => x.code !== code));
  },
  async syncFromServer() {
    const res = await fetch("/api/orders", { cache: "no-store" });
    if (!res.ok) return this.get();
    const body = await res.json();
    if (Array.isArray(body.orders)) {
      this.save(body.orders);
      return body.orders;
    }
    return this.get();
  },
  async createOnServer(order) {
    const res = await fetch("/api/orders", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify(order),
    });
    const body = await res.json();
    if (!res.ok || !body.ok) throw new Error(body.error || "Bestelling opslaan mislukt");
    return body.order;
  },
  async markPaidOnServer(code) {
    const res = await fetch(`/api/orders/${encodeURIComponent(code)}/paid`, {
      method: "POST",
    });
    const body = await res.json();
    if (!res.ok || !body.ok) throw new Error(body.error || "Status bijwerken mislukt");
    this.update(code, body.order);
    return body.order;
  },
};

/* ---------- Stripe betalingen ---------- */
const StripePay = {
  _config: null,
  async getConfig() {
    if (this._config) return this._config;
    try {
      const res = await fetch("/api/stripe/config", { cache: "no-store" });
      if (!res.ok) return { enabled: false };
      const body = await res.json();
      this._config = { enabled: !!body.enabled, publishableKey: body.publishableKey || "" };
      return this._config;
    } catch (e) {
      return { enabled: false };
    }
  },
  async createCheckoutSession(orderCode) {
    const res = await fetch("/api/stripe/create-checkout-session", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ orderCode }),
    });
    const body = await res.json();
    if (!res.ok || !body.ok) throw new Error(body.error || "Stripe checkout mislukt");
    return body;
  },
  async confirmSession(sessionId) {
    const res = await fetch("/api/stripe/confirm", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ sessionId }),
    });
    const body = await res.json();
    if (!res.ok || !body.ok) throw new Error(body.error || "Betaling bevestigen mislukt");
    return body;
  },
};

/* ---------- Website logs (server-side) ---------- */
const LOCAL_LOGS_KEY = "arp_website_logs_local";

function filterWebsiteLogs(logs, type, limit) {
  let list = Array.isArray(logs) ? logs.slice() : [];
  if (type) list = list.filter((x) => x.type === type);
  list.sort((a, b) => String(b.at || "").localeCompare(String(a.at || "")));
  return list.slice(0, limit);
}

function readLocalWebsiteLogs() {
  try {
    return JSON.parse(localStorage.getItem(LOCAL_LOGS_KEY) || "[]");
  } catch (e) {
    return [];
  }
}

function saveLocalWebsiteLog(entry) {
  const list = readLocalWebsiteLogs();
  list.unshift(entry);
  localStorage.setItem(LOCAL_LOGS_KEY, JSON.stringify(list.slice(0, 200)));
}

const WebsiteLogs = {
  async serverOnline() {
    try {
      const res = await fetch("/api/logs?limit=1", { cache: "no-store" });
      return res.ok;
    } catch (e) {
      return false;
    }
  },
  async fetch(limit = 200, type = "") {
    const q = new URLSearchParams({ limit: String(limit) });
    if (type) q.set("type", type);

    try {
      const res = await fetch(`/api/logs?${q}`, { cache: "no-store" });
      if (res.ok) {
        const body = await res.json();
        if (Array.isArray(body.logs) && body.logs.length) {
          return filterWebsiteLogs(body.logs, type, limit);
        }
      }
    } catch (e) {
      /* fallback hieronder */
    }

    try {
      const res = await fetch("/data/website-logs.json", { cache: "no-store" });
      if (res.ok) {
        const logs = await res.json();
        const filtered = filterWebsiteLogs(logs, type, limit);
        if (filtered.length) return filtered;
      }
    } catch (e) {
      /* fallback hieronder */
    }

    return filterWebsiteLogs(readLocalWebsiteLogs(), type, limit);
  },
  async add(type, title, message = "", meta = null) {
    const entry = {
      id: `${Date.now()}-${Math.random().toString(36).slice(2, 6)}`,
      type: String(type || "info").slice(0, 32),
      title: String(title || "Log").slice(0, 120),
      message: String(message || "").slice(0, 2000),
      meta: meta && typeof meta === "object" ? meta : {},
      at: new Date().toISOString(),
    };
    saveLocalWebsiteLog(entry);
    try {
      const res = await fetch("/api/logs", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          type: entry.type,
          title: entry.title,
          message: entry.message,
          meta: entry.meta,
        }),
      });
      if (res.ok) return true;
    } catch (e) {
      /* lokaal backup blijft staan */
    }
    return false;
  },
};

function genOrderCode() {
  const part = () => Math.random().toString(36).slice(2, 6).toUpperCase();
  return "ARP-" + part() + "-" + part();
}
