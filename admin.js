/* =====================================================
   Amsterdam Roleplay — Admin panel
   Beheert settings + packages (store-data.js / localStorage).
   ===================================================== */

const $ = (id) => document.getElementById(id);
let data = Store.get();

/* ---------- Login ---------- */
const AUTH_KEY = "arp_admin_auth";

function isLoggedIn() {
  return sessionStorage.getItem(AUTH_KEY) === "1";
}
function showApp() {
  $("loginScreen").hidden = true;
  $("adminApp").hidden = false;
  const activeTab = document.querySelector(".admin-tab.is-active");
  if (activeTab?.dataset.panel === "logs") renderLogs();
}
function initLogin() {
  if (isLoggedIn()) {
    showApp();
    return;
  }
  $("loginForm").addEventListener("submit", (e) => {
    e.preventDefault();
    const pass = $("loginPass").value;
    if (pass === (data.settings.adminPassword || "admin123")) {
      sessionStorage.setItem(AUTH_KEY, "1");
      $("loginError").hidden = true;
      showApp();
    } else {
      $("loginError").hidden = false;
      $("loginPass").value = "";
    }
  });
}
function logout() {
  sessionStorage.removeItem(AUTH_KEY);
  location.reload();
}

/* ---------- Toast ---------- */
let toastTimer;
function toast(msg, type = "ok") {
  const el = $("toast");
  el.textContent = msg;
  el.hidden = false;
  el.className = "toast is-show" + (type === "err" ? " toast--err" : type === "warn" ? " toast--warn" : "");
  clearTimeout(toastTimer);
  toastTimer = setTimeout(() => {
    el.classList.remove("is-show");
    setTimeout(() => (el.hidden = true), 250);
  }, type === "err" ? 3200 : 1800);
}

/* ---------- Tabs ---------- */
function initTabs() {
  document.querySelectorAll(".admin-tab").forEach((tab) => {
    tab.addEventListener("click", () => {
      document.querySelectorAll(".admin-tab").forEach((t) => t.classList.remove("is-active"));
      document.querySelectorAll(".admin-panel").forEach((p) => p.classList.remove("is-active"));
      tab.classList.add("is-active");
      $("panel-" + tab.dataset.panel).classList.add("is-active");
      if (tab.dataset.panel === "orders") {
        Orders.syncFromServer().then(() => renderOrders()).catch(() => renderOrders());
      }
      if (tab.dataset.panel === "logs") {
        renderLogs();
      }
    });
  });
}

/* ---------- Settings form ---------- */
function loadSettings() {
  const s = data.settings;
  $("set-serverName").value = s.serverName || "";
  $("set-currency").value = s.currency || "€";
  $("set-bannerEnabled").checked = !!s.bannerEnabled;
  $("set-bannerText").value = s.bannerText || "";
  $("set-discountPercent").value = s.discountPercent ?? 0;
  $("set-coinEurRate").value = s.coinEurRate ?? 1;
  $("set-maxSlots").value = s.maxSlots ?? 128;
  $("set-serverIp").value = s.serverIp || "";
  $("set-serverPort").value = s.serverPort || 30120;
  $("set-discordInvite").value = s.discordInvite || "";
  $("set-discordServerId").value = s.discordServerId || "";
  $("set-discordAutoRoles").checked = s.discordAutoRoles !== false;
  $("set-fivemConnect").value = s.fivemConnect || "";
  $("set-payLink").value = s.payLink || "";
  $("set-adminPassword").value = s.adminPassword || "";
}

function readSettings() {
  const s = data.settings;
  s.serverName = $("set-serverName").value.trim();
  s.currency = $("set-currency").value.trim() || "€";
  s.bannerEnabled = $("set-bannerEnabled").checked;
  s.bannerText = $("set-bannerText").value.trim();
  s.discountPercent = Number($("set-discountPercent").value) || 0;
  s.coinEurRate = Number($("set-coinEurRate").value) || 1;
  s.maxSlots = Number($("set-maxSlots").value) || 128;
  s.serverIp = $("set-serverIp").value.trim();
  s.serverPort = Number($("set-serverPort").value) || 30120;
  s.discordInvite = $("set-discordInvite").value.trim();
  s.discordServerId = $("set-discordServerId").value.trim();
  s.discordAutoRoles = $("set-discordAutoRoles").checked;
  s.fivemConnect = $("set-fivemConnect").value.trim();
  s.payLink = $("set-payLink").value.trim();
  s.adminPassword = $("set-adminPassword").value.trim() || "admin123";
}

/* ---------- Packages list ---------- */
function refreshCategorySelect(selected) {
  const sel = $("pkg-category");
  if (!sel) return;
  const cats = [...new Set(data.packages.map((p) => p.category))];
  if (!cats.length) cats.push("coins", "packs", "autos", "vip");
  sel.innerHTML = cats
    .sort((a, b) => (CATEGORY_LABELS[a] || a).localeCompare(CATEGORY_LABELS[b] || b))
    .map((c) => `<option value="${c}">${CATEGORY_LABELS[c] || c}</option>`)
    .join("");
  if (selected) sel.value = selected;
}

function updateTebexSyncStatus() {
  const el = $("tebexSyncStatus");
  if (!el) return;
  const at = data.settings.tebexCatalogAt;
  const count = data.packages.length;
  const hidden = data.packages.filter((p) => p.forSale === false).length;
  const hiddenText = hidden ? ` · ${hidden} niet te koop` : "";
  el.textContent = at
    ? `${count} producten · sync ${new Date(at).toLocaleString("nl-NL")}${hiddenText}`
    : count
      ? `${count} producten (handmatig)${hiddenText}`
      : "Nog niet gesynchroniseerd";
}

function renderPackages() {
  const wrap = $("pkgList");
  updateTebexSyncStatus();
  refreshCategorySelect();
  if (!data.packages.length) {
    wrap.innerHTML = `<p class="hint">Nog geen pakketten. Klik op <strong>Sync tebexwrapper</strong> om alles uit config.lua te laden.</p>`;
    return;
  }
  wrap.innerHTML = data.packages
    .map(
      (p) => `
      <div class="pkg-row${p.forSale === false ? " pkg-row--nosale" : ""}" data-id="${p.id}">
        <div class="pkg-row__main">
          <span class="pkg-row__cat">${CATEGORY_LABELS[p.category] || p.category}</span>
          <strong>${p.name}</strong>
          ${p.forSale === false ? `<span class="pkg-row__nosale">Dit verkopen wij niet</span>` : ""}
          ${p.badge ? `<span class="pkg-row__badge">${p.badge}</span>` : ""}
        </div>
        <div class="pkg-row__meta">
          <span>${data.settings.currency}${Number(p.price).toFixed(2)}</span>
          ${p.discount ? `<span class="pkg-row__disc">korting</span>` : ""}
          ${p.discordRoleId ? `<span class="pkg-row__role">Discord: ${p.discordRoleName || p.discordRoleId}</span>` : ""}
          <code>${p.command || "—"}</code>
        </div>
        <div class="pkg-row__actions">
          <button class="btn btn--ghost btn--sm" type="button" data-toggle-sale="${p.id}" title="Toggle te koop">
            ${p.forSale === false ? "Weer verkopen" : "Niet verkopen"}
          </button>
          <button class="btn btn--ghost btn--sm" data-edit="${p.id}">Bewerken</button>
        </div>
      </div>`
    )
    .join("");

  wrap.querySelectorAll("[data-edit]").forEach((btn) =>
    btn.addEventListener("click", () => openPkgEditor(btn.dataset.edit))
  );
  wrap.querySelectorAll("[data-toggle-sale]").forEach((btn) =>
    btn.addEventListener("click", () => togglePackageForSale(btn.dataset.toggleSale))
  );
}

function togglePackageForSale(id) {
  const pkg = data.packages.find((p) => p.id === id);
  if (!pkg) return;
  pkg.forSale = pkg.forSale === false ? true : false;
  Store.save(data);
  renderPackages();
  toast(pkg.forSale === false ? "Verborgen op webstore" : "Weer te koop op webstore");
  WebsiteLogs.add(
    "admin",
    pkg.forSale === false ? "Pakket niet te koop" : "Pakket weer te koop",
    pkg.name
  );
}

/* ---------- Package editor ---------- */
function openPkgEditor(id) {
  const isNew = !id;
  const pkg = isNew
    ? { id: "", category: "coins", name: "", price: 9.99, discount: true, forSale: true, features: [], command: "" }
    : data.packages.find((p) => p.id === id);
  if (!pkg) return;

  $("pkgModalTitle").textContent = isNew ? "Nieuw pakket" : "Pakket bewerken";
  $("pkg-id").value = pkg.id;
  $("pkg-name").value = pkg.name;
  $("pkg-category").value = pkg.category;
  $("pkg-price").value = pkg.price;
  $("pkg-period").value = pkg.period || "";
  $("pkg-badge").value = pkg.badge || "";
  $("pkg-discount").checked = !!pkg.discount;
  $("pkg-forSale-off").checked = pkg.forSale === false;
  $("pkg-features").value = (pkg.features || []).join("\n");
  $("pkg-command").value = pkg.command || "";
  $("pkg-discordRoleId").value = pkg.discordRoleId || "";
  $("pkg-discordRoleName").value = pkg.discordRoleName || "";
  $("pkgDeleteBtn").style.display = isNew ? "none" : "";

  $("pkgModalOverlay").hidden = false;
  requestAnimationFrame(() => $("pkgModalOverlay").classList.add("is-open"));
}
function closePkgEditor() {
  $("pkgModalOverlay").classList.remove("is-open");
  setTimeout(() => ($("pkgModalOverlay").hidden = true), 200);
}

function slugify(name) {
  return (
    name.toLowerCase().replace(/[^a-z0-9]+/g, "-").replace(/^-|-$/g, "") ||
    "pkg-" + Math.random().toString(36).slice(2, 7)
  );
}

function savePackage(e) {
  e.preventDefault();
  const existingId = $("pkg-id").value;
  const name = $("pkg-name").value.trim();
  const pkg = {
    id: existingId || slugify(name),
    category: $("pkg-category").value,
    name,
    price: Number($("pkg-price").value) || 0,
    period: $("pkg-period").value.trim() || undefined,
    badge: $("pkg-badge").value.trim() || undefined,
    discount: $("pkg-discount").checked,
    forSale: !$("pkg-forSale-off").checked,
    features: $("pkg-features").value.split("\n").map((l) => l.trim()).filter(Boolean),
    command: $("pkg-command").value.trim(),
    discordRoleId: $("pkg-discordRoleId").value.trim(),
    discordRoleName: $("pkg-discordRoleName").value.trim(),
  };

  if (existingId) {
    const i = data.packages.findIndex((p) => p.id === existingId);
    if (i >= 0) data.packages[i] = pkg;
  } else {
    if (data.packages.some((p) => p.id === pkg.id)) pkg.id += "-" + Math.random().toString(36).slice(2, 5);
    data.packages.push(pkg);
  }
  Store.save(data);
  renderPackages();
  closePkgEditor();
  toast("Pakket opgeslagen");
}

function deletePackage() {
  const id = $("pkg-id").value;
  if (!id) return closePkgEditor();
  if (!confirm("Dit pakket verwijderen?")) return;
  data.packages = data.packages.filter((p) => p.id !== id);
  Store.save(data);
  renderPackages();
  closePkgEditor();
  toast("Pakket verwijderd");
}

/* ---------- Kortingscodes ---------- */
function renderCoupons() {
  const wrap = $("couponList");
  if (!data.couponCodes.length) {
    wrap.innerHTML = `<p class="hint">Nog geen kortingscodes.</p>`;
    return;
  }
  wrap.innerHTML = data.couponCodes
    .map((c) => {
      const val =
        c.type === "fixed"
          ? `${data.settings.currency}${Number(c.value).toFixed(2)} korting`
          : `${c.value}% korting`;
      return `
      <div class="pkg-row">
        <div class="pkg-row__main">
          <strong>${c.code}</strong>
          ${c.active ? `<span class="pkg-row__disc">actief</span>` : `<span class="pkg-row__role">uit</span>`}
        </div>
        <div class="pkg-row__meta">
          <span>${val}</span>
          ${c.minOrder ? `<span>min. ${data.settings.currency}${Number(c.minOrder).toFixed(2)}</span>` : ""}
        </div>
        <button class="btn btn--ghost btn--sm" data-edit-coupon="${c.id}">Bewerken</button>
      </div>`;
    })
    .join("");
  wrap.querySelectorAll("[data-edit-coupon]").forEach((btn) =>
    btn.addEventListener("click", () => openCouponEditor(btn.dataset.editCoupon))
  );
}

function openCouponEditor(id) {
  const isNew = !id;
  const c = isNew
    ? { id: "", code: "", type: "percent", value: 10, active: true, minOrder: 0 }
    : data.couponCodes.find((x) => x.id === id);
  if (!c) return;
  $("couponModalTitle").textContent = isNew ? "Nieuwe kortingscode" : "Code bewerken";
  $("coupon-id").value = c.id;
  $("coupon-code").value = c.code;
  $("coupon-type").value = c.type || "percent";
  $("coupon-value").value = c.value;
  $("coupon-minOrder").value = c.minOrder || 0;
  $("coupon-active").checked = c.active !== false;
  $("couponDeleteBtn").style.display = isNew ? "none" : "";
  $("couponModalOverlay").hidden = false;
  requestAnimationFrame(() => $("couponModalOverlay").classList.add("is-open"));
}

function closeCouponEditor() {
  $("couponModalOverlay").classList.remove("is-open");
  setTimeout(() => ($("couponModalOverlay").hidden = true), 200);
}

function saveCoupon(e) {
  e.preventDefault();
  const existingId = $("coupon-id").value;
  const code = $("coupon-code").value.trim().toUpperCase();
  const coupon = {
    id: existingId || "c-" + code.toLowerCase().replace(/[^a-z0-9]/g, ""),
    code,
    type: $("coupon-type").value,
    value: Number($("coupon-value").value) || 0,
    minOrder: Number($("coupon-minOrder").value) || 0,
    active: $("coupon-active").checked,
  };
  if (existingId) {
    const i = data.couponCodes.findIndex((x) => x.id === existingId);
    if (i >= 0) data.couponCodes[i] = coupon;
  } else {
    if (data.couponCodes.some((x) => x.code === code)) {
      alert("Deze code bestaat al.");
      return;
    }
    data.couponCodes.push(coupon);
  }
  Store.save(data);
  renderCoupons();
  closeCouponEditor();
  toast("Kortingscode opgeslagen");
}

function deleteCoupon() {
  const id = $("coupon-id").value;
  if (!id) return closeCouponEditor();
  if (!confirm("Deze kortingscode verwijderen?")) return;
  data.couponCodes = data.couponCodes.filter((x) => x.id !== id);
  Store.save(data);
  renderCoupons();
  closeCouponEditor();
  toast("Code verwijderd");
}

/* ---------- Discord rollen ---------- */
function getOrderRoleIds(order) {
  const roles = [];
  order.items.forEach((item) => {
    const pkg = data.packages.find((p) => p.id === item.id);
    if (pkg && pkg.discordRoleId) roles.push(pkg.discordRoleId);
  });
  return [...new Set(roles)];
}

async function assignDiscordRoles(order) {
  if (!order.discordId) {
    return { ok: false, error: "Geen Discord ID bij deze bestelling" };
  }
  const roleIds = getOrderRoleIds(order);
  if (!roleIds.length) {
    return { ok: false, error: "Geen Discord rollen gekoppeld aan deze pakketten" };
  }
  const res = await fetch("/api/discord/assign-roles", {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ discordId: order.discordId, roleIds }),
  });
  return res.json();
}

async function markOrderPaid(code) {
  const order = Orders.find(code);
  if (!order) return;
  try {
    await Orders.markPaidOnServer(code);
  } catch (e) {
    Orders.setStatus(code, "betaald");
  }

  if (data.settings.discordAutoRoles !== false && order.discordId) {
    try {
      const result = await assignDiscordRoles(order);
      if (result.ok) {
        Orders.update(code, { discordRolesGiven: true, discordRoleErrors: null });
        toast("Betaald + Discord rollen gegeven");
      } else {
        Orders.update(code, { discordRolesGiven: false, discordRoleErrors: result.error });
        toast("Betaald, Discord rollen mislukt: " + (result.error || "onbekend"));
      }
    } catch (e) {
      toast("Betaald. Start server.py voor Discord-koppeling.");
    }
  } else {
    toast("Gemarkeerd als betaald");
  }
  renderOrders();
}

async function giveDiscordRoles(code) {
  const order = Orders.find(code);
  if (!order) return;
  try {
    const result = await assignDiscordRoles(order);
    if (result.ok) {
      Orders.update(code, { discordRolesGiven: true, discordRoleErrors: null });
      toast("Discord rollen gegeven");
    } else {
      Orders.update(code, { discordRolesGiven: false, discordRoleErrors: result.error });
      toast("Mislukt: " + (result.error || "onbekend"));
    }
  } catch (e) {
    toast("Discord API niet bereikbaar. Draai start-localhost.bat (server.py).");
  }
  renderOrders();
}

/* ---------- Website logs ---------- */
const LOG_TYPE_LABELS = {
  order_new: "Nieuwe bestelling",
  order_paid: "Betaald",
  redeem_complete: "/redeem",
  catalog_sync: "Sync",
  discord_roles: "Discord",
  admin: "Admin",
  error: "Fout",
  info: "Info",
  stripe_checkout: "Stripe",
};

async function renderLogs() {
  const wrap = $("logList");
  if (!wrap) return;
  wrap.innerHTML = `<p class="hint">Logs laden…</p>`;
  const filter = $("logFilter")?.value || "";
  try {
    const [logs, online] = await Promise.all([
      WebsiteLogs.fetch(200, filter),
      WebsiteLogs.serverOnline(),
    ]);
    if (!logs.length) {
      wrap.innerHTML = online
        ? `<p class="hint">Nog geen logs. Doe een testbestelling in de <a href="store.html">webstore</a>.</p>`
        : `<p class="hint">Server niet bereikbaar. Start <strong>start-localhost.bat</strong> (niet HTML direct openen). Open daarna <a href="http://localhost:8080/admin.html">http://localhost:8080/admin.html</a>.</p>`;
      return;
    }
    wrap.innerHTML = logs
      .map((log) => {
        const when = log.at ? new Date(log.at).toLocaleString("nl-NL") : "—";
        const type = log.type || "info";
        const meta = log.meta && Object.keys(log.meta).length
          ? `<details class="log-card__meta"><summary>Details</summary><pre>${JSON.stringify(log.meta, null, 2)}</pre></details>`
          : "";
        return `
        <article class="log-card log-card--${type}">
          <div class="log-card__head">
            <span class="log-card__type">${LOG_TYPE_LABELS[type] || type}</span>
            <time>${when}</time>
          </div>
          <strong class="log-card__title">${log.title || "—"}</strong>
          ${log.message ? `<p class="log-card__msg">${log.message}</p>` : ""}
          ${meta}
        </article>`;
      })
      .join("");
  } catch (e) {
    wrap.innerHTML = `<p class="hint">Logs laden mislukt. Start <strong>start-localhost.bat</strong> en ververs de pagina.</p>`;
  }
}

/* ---------- Orders ---------- */
function renderOrders() {
  const wrap = $("orderList");
  const orders = Orders.get();
  if (!orders.length) {
    wrap.innerHTML = `<p class="hint">Nog geen bestellingen in deze browser.</p>`;
    return;
  }
  wrap.innerHTML = orders
    .map(
      (o) => `
      <div class="order-card">
        <div class="order-card__head">
          <strong>${o.code}</strong>
          <span class="order-status order-status--${o.status}">${o.status}</span>
        </div>
        <div class="order-card__meta">
          <span>${new Date(o.date).toLocaleString("nl-NL")}</span>
          <span>${data.settings.currency}${Number(o.total).toFixed(2)}</span>
        </div>
        <div class="order-card__body">
          <div><b>Speler:</b> ${o.ingameId}</div>
          <div><b>Discord ID:</b> ${o.discordId || "—"}</div>
          <div><b>E-mail:</b> ${o.email}</div>
          ${o.couponCode ? `<div><b>Kortingscode:</b> ${o.couponCode} (-${data.settings.currency}${Number(o.couponDiscount || 0).toFixed(2)})</div>` : ""}
          ${o.redeemed ? `<div class="order-discord-ok">In-game opgehaald via /redeem</div>` : ""}
          ${o.status === "betaald" && !o.redeemed ? `<div class="order-discord-ok">Klaar voor /redeem ${o.code}</div>` : ""}
          ${o.discordRolesGiven ? `<div class="order-discord-ok">Discord rollen toegekend</div>` : ""}
          ${o.discordRoleErrors ? `<div class="order-discord-err">${o.discordRoleErrors}</div>` : ""}
          <ul>${o.items.map((i) => `<li>${i.qty}× ${i.name}</li>`).join("")}</ul>
          <details>
            <summary>In-game commands (${o.commands.length})</summary>
            <pre>${o.commands.join("\n") || "—"}</pre>
          </details>
        </div>
        <div class="order-card__actions">
          ${o.status !== "betaald" ? `<button class="btn btn--primary btn--sm" type="button" data-paid="${o.code}">Markeer betaald</button>` : ""}
          ${o.discordId && getOrderRoleIds(o).length ? `<button class="btn btn--ghost btn--sm btn--discord" type="button" data-roles="${o.code}">Geef Discord rollen</button>` : ""}
          <button class="btn btn--ghost btn--sm btn--danger" type="button" data-del="${o.code}">Verwijderen</button>
        </div>
      </div>`
    )
    .join("");

  wrap.querySelectorAll("[data-paid]").forEach((b) =>
    b.addEventListener("click", () => markOrderPaid(b.dataset.paid))
  );
  wrap.querySelectorAll("[data-roles]").forEach((b) =>
    b.addEventListener("click", () => giveDiscordRoles(b.dataset.roles))
  );
  wrap.querySelectorAll("[data-del]").forEach((b) =>
    b.addEventListener("click", () => {
      Orders.remove(b.dataset.del);
      renderOrders();
    })
  );
}

/* ---------- Export / import ---------- */
function download(filename, text) {
  const blob = new Blob([text], { type: "application/json" });
  const url = URL.createObjectURL(blob);
  const a = document.createElement("a");
  a.href = url;
  a.download = filename;
  a.click();
  URL.revokeObjectURL(url);
}

function exportJSON() {
  download("amsterdamrp-store.json", JSON.stringify(data, null, 2));
}

function exportFivem() {
  const out = {
    serverName: data.settings.serverName,
    currency: data.settings.currency,
    discountPercent: data.settings.discountPercent,
    tebexCatalogAt: data.settings.tebexCatalogAt || "",
    packages: data.packages.map((p) => ({
      id: p.id,
      wrapperId: p.wrapperId || p.id,
      category: p.category,
      name: p.name,
      price: p.price,
      coinPrice: p.coinPrice,
      discount: !!p.discount,
      command: p.command || "",
      tebexType: p.tebexType || "",
      amount: p.amount || 1,
      discordRoleId: p.discordRoleId || "",
    })),
  };
  download("store.json", JSON.stringify(out, null, 2));
}

async function syncTebexwrapper() {
  if (
    data.packages.length &&
    !confirm("Alle huidige pakketten vervangen door tebexwrapper catalog?")
  ) {
    return;
  }
  toast("Synchroniseren…", "warn");
  try {
    readSettings();
    data = await Store.syncFromTebexwrapper({ coinEurRate: data.settings.coinEurRate });
    Store.save(data);
    loadSettings();
    renderPackages();
    toast(`${data.packages.length} producten geladen`, "ok");
    WebsiteLogs.add("admin", "Pakketten geladen", `${data.packages.length} producten uit tebexwrapper`);
  } catch (e) {
    toast(
      (e.message || e) + " — open de site via start-localhost.bat (niet dubbelklik op html)",
      "err"
    );
  }
}

async function ensurePackagesLoaded() {
  if (data.packages.length) return;
  if (location.protocol === "file:") {
    toast("Open admin via start-localhost.bat → http://localhost:8080/admin.html", "err");
    return;
  }
  try {
    readSettings();
    data = await Store.syncFromTebexwrapper({ coinEurRate: data.settings.coinEurRate });
    Store.save(data);
    loadSettings();
    renderPackages();
    toast(`${data.packages.length} pakketten automatisch geladen`);
    WebsiteLogs.add("admin", "Pakketten auto-geladen", `${data.packages.length} producten`);
  } catch (e) {
    updateTebexSyncStatus();
  }
}

function importJSON(file) {
  const reader = new FileReader();
  reader.onload = () => {
    try {
      const parsed = JSON.parse(reader.result);
      if (!parsed.settings || !Array.isArray(parsed.packages)) throw new Error("ongeldig");
      if (!Array.isArray(parsed.couponCodes)) parsed.couponCodes = [];
      data = parsed;
      Store.save(data);
      loadSettings();
      renderPackages();
      renderCoupons();
      toast("Import gelukt");
    } catch (e) {
      alert("Ongeldig JSON-bestand.");
    }
  };
  reader.readAsText(file);
}

/* ---------- Init ---------- */
document.addEventListener("DOMContentLoaded", () => {
  initLogin();
  $("logoutBtn").addEventListener("click", logout);
  initTabs();
  loadSettings();
  renderPackages();
  renderCoupons();
  ensurePackagesLoaded();
  Orders.syncFromServer().then(() => renderOrders()).catch(() => {});

  $("saveBtn").addEventListener("click", () => {
    readSettings();
    Store.save(data);
    toast("Instellingen opgeslagen");
  });
  $("resetBtn").addEventListener("click", () => {
    if (!confirm("Alles terugzetten naar standaard? Dit verwijdert je aanpassingen.")) return;
    data = Store.reset();
    loadSettings();
    renderPackages();
    renderCoupons();
    toast("Teruggezet naar standaard");
  });

  $("addPkgBtn").addEventListener("click", () => openPkgEditor(null));
  $("addCouponBtn").addEventListener("click", () => openCouponEditor(null));
  $("couponForm").addEventListener("submit", saveCoupon);
  $("couponDeleteBtn").addEventListener("click", deleteCoupon);
  $("couponModalClose").addEventListener("click", closeCouponEditor);
  $("couponModalOverlay").addEventListener("click", (e) => {
    if (e.target === $("couponModalOverlay")) closeCouponEditor();
  });
  $("pkgForm").addEventListener("submit", savePackage);
  $("pkgDeleteBtn").addEventListener("click", deletePackage);
  $("pkgModalClose").addEventListener("click", closePkgEditor);
  $("pkgModalOverlay").addEventListener("click", (e) => {
    if (e.target === $("pkgModalOverlay")) closePkgEditor();
  });

  $("exportBtn").addEventListener("click", exportJSON);
  $("fivemBtn").addEventListener("click", exportFivem);
  $("syncTebexBtn").addEventListener("click", syncTebexwrapper);
  $("syncTebexPanelBtn").addEventListener("click", syncTebexwrapper);
  $("refreshLogsBtn")?.addEventListener("click", renderLogs);
  $("logFilter")?.addEventListener("change", renderLogs);
  $("importBtn").addEventListener("click", () => $("importFile").click());
  $("importFile").addEventListener("change", (e) => {
    if (e.target.files[0]) importJSON(e.target.files[0]);
  });
});
