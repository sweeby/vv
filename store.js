/* =====================================================
   Amsterdam Roleplay — store pagina (pakketten + cart)
   ===================================================== */

const $ = (id) => document.getElementById(id);
function settings() { return Store.settings(); }

function applySettings() {
  const s = settings();
  const map = { discord: s.discordInvite, connect: s.fivemConnect };
  document.querySelectorAll("[data-link]").forEach((el) => {
    const href = map[el.dataset.link];
    if (href && href !== "#") {
      el.setAttribute("href", href);
      el.setAttribute("target", "_blank");
      el.setAttribute("rel", "noopener noreferrer");
    }
  });
  const banner = $("promoBanner");
  if (banner) {
    if (s.bannerEnabled && s.bannerText) {
      $("promoText").textContent = s.bannerText;
      banner.hidden = false;
      document.body.classList.add("has-promo");
    } else {
      banner.hidden = true;
      document.body.classList.remove("has-promo");
    }
  }
}

function setStatus(online) {
  const text = online ? "Online" : "Offline";
  const cls = online ? "is-online" : "is-offline";
  ["navStatusDot"].forEach((id) => {
    const dot = $(id);
    if (dot) dot.className = "status-dot " + cls;
  });
  ["navStatusText"].forEach((id) => {
    const t = $(id);
    if (t) t.textContent = text;
  });
}

async function fetchWithTimeout(url, ms = 7000) {
  const ctrl = new AbortController();
  const t = setTimeout(() => ctrl.abort(), ms);
  try {
    return await fetch(url, { cache: "no-store", signal: ctrl.signal });
  } finally {
    clearTimeout(t);
  }
}

async function loadServerStatus() {
  const s = settings();
  const max = Number(s.maxSlots) || 128;
  const q = `ip=${encodeURIComponent(s.serverIp)}&port=${s.serverPort || 30120}`;
  for (const api of [`/api/status?${q}`, `/status.php?${q}`]) {
    try {
      const res = await fetchWithTimeout(api, 6000);
      if (!res.ok) continue;
      const d = await res.json();
      setStatus(!!d.online);
      return;
    } catch (e) { /* volgende */ }
  }
  setStatus(false);
}

function packageCard(pkg, s) {
  const hasDiscount = pkg.discount && Number(s.discountPercent) > 0;
  const newPrice = discountedPrice(pkg, s);
  const period = pkg.period ? `<span class="pkg__period">${pkg.period}</span>` : "";
  const tags = [];
  if (hasDiscount) tags.push(`<span class="pkg__tag pkg__tag--sale">−${s.discountPercent}% korting</span>`);
  if (pkg.badge) tags.push(`<span class="pkg__tag pkg__tag--hot">${pkg.badge}</span>`);
  const tagsHtml = tags.length ? `<div class="pkg__tags">${tags.join("")}</div>` : "";
  const features = (pkg.features || []).map((f) => `<li>${f}</li>`).join("");

  return `
    <article class="pkg${pkg.badge ? " pkg--featured" : ""}" data-category="${pkg.category}">
      ${tagsHtml}
      <span class="pkg__cat">${CATEGORY_LABELS[pkg.category] || pkg.category}</span>
      <h3 class="pkg__name">${pkg.name}</h3>
      <div class="pkg__price">
        ${hasDiscount ? `<span class="pkg__old">${formatPrice(pkg.price, s)}</span>` : ""}
        <div class="pkg__price-now">${formatPrice(newPrice, s)}${period}</div>
      </div>
      <ul class="pkg__features">${features}</ul>
      <button class="btn btn--primary btn--block" data-add="${pkg.id}">In winkelmandje</button>
    </article>`;
}

function renderStore(filter = "all") {
  const grid = $("storeGrid");
  if (!grid) return;
  const s = settings();
  const pkgs = Store.packagesForSale();
  const items = filter === "all" ? pkgs : pkgs.filter((p) => p.category === filter);
  grid.innerHTML = items.length
    ? items.map((p) => packageCard(p, s)).join("")
    : `<p class="store-empty">Geen pakketten in deze categorie.</p>`;
}

function sanitizeCart() {
  const before = Cart.get();
  const items = before.filter((line) => Store.isForSale(Store.findPackage(line.id)));
  if (items.length !== before.length) Cart.save(items);
}

function initStore() {
  const grid = $("storeGrid");
  const tabs = $("storeTabs");
  if (!grid || !tabs) return;
  sanitizeCart();
  const pkgs = Store.packagesForSale();
  const cats = ["all", ...new Set(pkgs.map((p) => p.category))];
  tabs.innerHTML = cats
    .map((c, i) => `<button class="store-tab${i === 0 ? " is-active" : ""}" data-filter="${c}">${CATEGORY_LABELS[c] || c}</button>`)
    .join("");
  tabs.addEventListener("click", (e) => {
    const btn = e.target.closest(".store-tab");
    if (!btn) return;
    tabs.querySelectorAll(".store-tab").forEach((b) => b.classList.remove("is-active"));
    btn.classList.add("is-active");
    renderStore(btn.dataset.filter);
  });
  grid.addEventListener("click", (e) => {
    const btn = e.target.closest("[data-add]");
    if (!btn) return;
    const pkg = Store.findPackage(btn.dataset.add);
    if (!Store.isForSale(pkg)) return;
    Cart.add(btn.dataset.add, 1);
    updateCartCount();
    const orig = btn.textContent;
    btn.textContent = "Toegevoegd ✓";
    btn.disabled = true;
    setTimeout(() => { btn.textContent = orig; btn.disabled = false; }, 900);
    openCart();
  });
  renderStore("all");
}

function updateCartCount() {
  const el = $("cartCount");
  if (el) el.textContent = Cart.count();
}

function cartTotals() {
  const s = settings();
  let subtotal = 0, afterSale = 0;
  Cart.get().forEach((line) => {
    const pkg = Store.findPackage(line.id);
    if (!pkg) return;
    subtotal += pkg.price * line.qty;
    afterSale += discountedPrice(pkg, s) * line.qty;
  });
  subtotal = +subtotal.toFixed(2);
  afterSale = +afterSale.toFixed(2);
  const saved = +(subtotal - afterSale).toFixed(2);
  const applied = Coupon.getApplied();
  const coupon = applied ? Store.findCoupon(applied) : null;
  const codeDiscount = coupon ? Coupon.discountAmount(coupon, afterSale) : 0;
  const total = Math.max(0, +(afterSale - codeDiscount).toFixed(2));
  return { subtotal, afterSale, saved, codeDiscount, couponCode: coupon ? coupon.code : null, total };
}

function showCouponMsg(text, ok) {
  const el = $("couponMsg");
  if (!el) return;
  if (!text) { el.hidden = true; el.textContent = ""; return; }
  el.hidden = false;
  el.textContent = text;
  el.className = "cart-coupon__msg" + (ok ? " is-ok" : " is-err");
}

function syncCouponInput() {
  const input = $("couponInput");
  if (!input) return;
  const applied = Coupon.getApplied();
  if (applied && Store.findCoupon(applied)) {
    input.value = applied;
    showCouponMsg(`Code ${applied} toegepast`, true);
  }
}

function renderCart() {
  const s = settings();
  const wrap = $("cartItems");
  const items = Cart.get();
  if (!items.length) {
    wrap.innerHTML = `<p class="cart-empty">Je winkelmandje is leeg.</p>`;
    $("cartTotals").innerHTML = "";
    $("checkoutBtn").disabled = true;
    updateCartCount();
    return;
  }
  $("checkoutBtn").disabled = false;
  wrap.innerHTML = items.map((line) => {
    const pkg = Store.findPackage(line.id);
    if (!pkg) return "";
    if (!Store.isForSale(pkg)) return "";
    return `
      <div class="cart-item">
        <div class="cart-item__info">
          <span class="cart-item__name">${pkg.name}</span>
          <span class="cart-item__price">${formatPrice(discountedPrice(pkg, s), s)}</span>
        </div>
        <div class="cart-item__qty">
          <button class="qty-btn" data-dec="${pkg.id}">−</button>
          <span>${line.qty}</span>
          <button class="qty-btn" data-inc="${pkg.id}">+</button>
          <button class="cart-item__remove" data-remove="${pkg.id}">&times;</button>
        </div>
      </div>`;
  }).join("");
  const t = cartTotals();
  $("cartTotals").innerHTML = `
    <div class="totals-row"><span>Subtotaal</span><span>${formatPrice(t.subtotal, s)}</span></div>
    ${t.saved > 0 ? `<div class="totals-row totals-row--save"><span>Store korting</span><span>-${formatPrice(t.saved, s)}</span></div>` : ""}
    ${t.codeDiscount > 0 ? `<div class="totals-row totals-row--save"><span>Code ${t.couponCode}</span><span>-${formatPrice(t.codeDiscount, s)}</span></div>` : ""}
    <div class="totals-row totals-row--total"><span>Totaal</span><span>${formatPrice(t.total, s)}</span></div>`;
  syncCouponInput();
  updateCartCount();
}

function openCart() {
  renderCart();
  $("cartDrawer").hidden = false;
  $("overlay").hidden = false;
  requestAnimationFrame(() => {
    $("cartDrawer").classList.add("is-open");
    $("overlay").classList.add("is-open");
  });
}
function closeCart() {
  $("cartDrawer").classList.remove("is-open");
  $("overlay").classList.remove("is-open");
  setTimeout(() => { $("cartDrawer").hidden = true; $("overlay").hidden = true; }, 250);
}

function initCart() {
  if (!$("cartBtn")) return;
  $("cartBtn").addEventListener("click", openCart);
  $("cartClose").addEventListener("click", closeCart);
  $("overlay").addEventListener("click", closeCart);
  $("cartItems").addEventListener("click", (e) => {
    const inc = e.target.closest("[data-inc]");
    const dec = e.target.closest("[data-dec]");
    const rem = e.target.closest("[data-remove]");
    if (inc) Cart.setQty(inc.dataset.inc, (Cart.get().find((i) => i.id === inc.dataset.inc)?.qty || 0) + 1);
    else if (dec) Cart.setQty(dec.dataset.dec, (Cart.get().find((i) => i.id === dec.dataset.dec)?.qty || 0) - 1);
    else if (rem) Cart.remove(rem.dataset.remove);
    else return;
    renderCart();
  });
  $("checkoutBtn").addEventListener("click", openCheckout);
  $("couponApply").addEventListener("click", () => {
    const raw = $("couponInput").value.trim();
    if (!raw) { Coupon.clear(); showCouponMsg("", false); renderCart(); return; }
    const check = Coupon.validate(raw, cartTotals().afterSale, settings());
    if (!check.ok) { Coupon.clear(); showCouponMsg(check.error, false); renderCart(); return; }
    Coupon.setApplied(check.coupon.code);
    showCouponMsg(`Code ${check.coupon.code} toegepast`, true);
    renderCart();
  });
  $("couponInput").addEventListener("keydown", (e) => {
    if (e.key === "Enter") { e.preventDefault(); $("couponApply").click(); }
  });
  updateCartCount();
}

function openModal(html) {
  $("modalContent").innerHTML = html;
  $("modalOverlay").hidden = false;
  requestAnimationFrame(() => $("modalOverlay").classList.add("is-open"));
}
function closeModal() {
  $("modalOverlay").classList.remove("is-open");
  setTimeout(() => ($("modalOverlay").hidden = true), 250);
}

function openCheckout() {
  if (!Cart.get().length) return;
  const s = settings();
  const t = cartTotals();
  const lines = Cart.get().map((line) => {
    const pkg = Store.findPackage(line.id);
    return pkg ? `<li>${line.qty}× ${pkg.name}</li>` : "";
  }).join("");
  openModal(`
    <h2 class="modal__title" id="modalTitle">Afrekenen</h2>
    <ul class="checkout-summary">${lines}</ul>
    <div class="checkout-total">
      Te betalen: <strong>${formatPrice(t.total, s)}</strong>
      ${t.couponCode ? `<span class="checkout-coupon">Code: ${t.couponCode}</span>` : ""}
    </div>
    <form id="checkoutForm" class="checkout-form">
      <label>FiveM ID / license / RP-naam (speler moet online zijn voor levering)
        <input type="text" id="coId" required placeholder="bv. 12345678 (FiveM ID) of license:abc..." />
      </label>
      <label>Discord User ID
        <input type="text" id="coDiscord" required placeholder="123456789012345678" inputmode="numeric" />
      </label>
      <p class="checkout-hint">Developer Mode aan → rechtsklik profiel → <strong>ID kopiëren</strong>.</p>
      <label>E-mailadres
        <input type="email" id="coEmail" required placeholder="voor je bevestiging" />
      </label>
      <button type="submit" class="btn btn--primary btn--block" id="checkoutSubmitBtn">Bestelling plaatsen</button>
    </form>
  `);
  $("checkoutForm").addEventListener("submit", submitOrder);
  StripePay.getConfig().then((cfg) => {
    const btn = $("checkoutSubmitBtn");
    if (btn && cfg.enabled) btn.textContent = "Doorgaan naar Stripe betaling";
  });
}

function buildCommands(ingameId, orderCode) {
  return buildOrderCommands(Cart.get(), ingameId, orderCode, settings());
}

function submitOrder(e) {
  e.preventDefault();
  const s = settings();
  const ingameId = $("coId").value.trim();
  const discordId = $("coDiscord").value.trim().replace(/\D/g, "");
  const email = $("coEmail").value.trim();
  if (!ingameId || !email || !discordId) return;
  const cartLines = Cart.get();
  const t = cartTotals();
  const orderCode = genOrderCode();
  const order = {
    code: orderCode,
    date: new Date().toISOString(),
    ingameId, discordId, email,
    items: cartLines.map((line) => {
      const pkg = Store.findPackage(line.id);
      return { id: line.id, name: pkg ? pkg.name : line.id, qty: line.qty };
    }),
    deliverables: buildDeliverables(cartLines),
    total: t.total,
    couponCode: t.couponCode || null,
    couponDiscount: t.codeDiscount || 0,
    commands: buildOrderCommands(cartLines, ingameId, orderCode, s),
    status: "open",
    redeemed: false,
  };

  const submitBtn = $("checkoutForm").querySelector('button[type="submit"]');
  if (submitBtn) submitBtn.disabled = true;

  (async () => {
    let savedOnServer = false;
    try {
      await Orders.createOnServer(order);
      savedOnServer = true;
    } catch (err) {
      /* lokaal fallback */
    }
    if (!Orders.find(orderCode)) Orders.add(order);

    let stripeEnabled = false;
    try {
      const stripeCfg = await StripePay.getConfig();
      stripeEnabled = !!stripeCfg.enabled;
      if (stripeEnabled) {
        const session = await StripePay.createCheckoutSession(orderCode);
        Cart.clear();
        Coupon.clear();
        updateCartCount();
        closeCart();
        renderCart();
        window.location.href = session.url;
        return;
      }
    } catch (err) {
      if (stripeEnabled) {
        openModal(`
          <h2 class="modal__title">Stripe fout</h2>
          <p class="checkout-hint">${err.message || "Betaling starten mislukt."}</p>
          <p class="checkout-hint">Bestelcode: <strong>${orderCode}</strong></p>
        `);
        return;
      }
    }

    Cart.clear();
    Coupon.clear();
    updateCartCount();
    closeCart();
    renderCart();

    const payBlock = s.payLink
      ? `<a class="btn btn--primary btn--block" href="${s.payLink}" target="_blank" rel="noopener noreferrer">Nu betalen</a>`
      : `<div class="pay-instructions"><p>Maak <strong>${formatPrice(order.total, s)}</strong> over en vermeld code <strong>${order.code}</strong>.</p></div>`;

    openModal(`
      <div class="order-confirm">
        <div class="order-confirm__check">✓</div>
        <h2 class="modal__title">Bedankt!</h2>
        <div class="order-code">${order.code}</div>
        <p class="checkout-hint">Na betaling (bevestigd door staff) haal je je spullen op in-game met:<br /><strong>/redeem ${order.code}</strong></p>
        ${payBlock}
      </div>
    `);
  })();
}

function initModal() {
  if (!$("modalOverlay")) return;
  $("modalClose").addEventListener("click", closeModal);
  $("modalOverlay").addEventListener("click", (e) => { if (e.target === $("modalOverlay")) closeModal(); });
  document.addEventListener("keydown", (e) => {
    if (e.key === "Escape") { closeModal(); closeCart(); }
  });
}

async function handleStripeReturn() {
  const params = new URLSearchParams(window.location.search);
  const mode = params.get("stripe");
  if (!mode) return;

  if (mode === "cancel") {
    const code = params.get("order") || "";
    history.replaceState({}, "", "store.html");
    openModal(`
      <h2 class="modal__title">Betaling geannuleerd</h2>
      <p class="checkout-hint">Je betaling is niet afgerond.${code ? ` Bestelcode <strong>${code}</strong> staat nog open.` : ""}</p>
      <button type="button" class="btn btn--primary btn--block" onclick="document.getElementById('modalOverlay').classList.remove('is-open');document.getElementById('modalOverlay').hidden=true;">Terug naar store</button>
    `);
    return;
  }

  if (mode !== "success") return;
  const sessionId = params.get("session_id");
  history.replaceState({}, "", "store.html");
  if (!sessionId) return;

  openModal(`
    <h2 class="modal__title">Betaling verwerken…</h2>
    <p class="checkout-hint">Even geduld, we bevestigen je betaling.</p>
  `);

  try {
    const result = await StripePay.confirmSession(sessionId);
    const order = result.order;
    Orders.update(order.code, order);
    Cart.clear();
    Coupon.clear();
    updateCartCount();
    openModal(`
      <div class="order-confirm">
        <div class="order-confirm__check">✓</div>
        <h2 class="modal__title">Betaling gelukt!</h2>
        <div class="order-code">${order.code}</div>
        <p class="checkout-hint">Je bestelling is betaald. Haal je spullen op in-game met:<br /><strong>/redeem ${order.code}</strong></p>
      </div>
    `);
  } catch (err) {
    openModal(`
      <h2 class="modal__title">Betaling controleren mislukt</h2>
      <p class="checkout-hint">${err.message || "Neem contact op met staff als je wel hebt betaald."}</p>
    `);
  }
}

document.addEventListener("DOMContentLoaded", async () => {
  if ($("year")) $("year").textContent = new Date().getFullYear();
  applySettings();
  try {
    const catalog = await Store.loadCatalogFromAnySource();
    const localAt = settings().tebexCatalogAt;
    const remoteAt = catalog.generatedAt;
    if (!Store.packages().length || (remoteAt && (!localAt || remoteAt > localAt))) {
      Store.applyCatalog(catalog);
    }
  } catch (e) { /* admin/sync nodig */ }
  initStore();
  initCart();
  initModal();
  handleStripeReturn();
  loadServerStatus();
  setInterval(loadServerStatus, 60000);
});
