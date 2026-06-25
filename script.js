/* =====================================================
   Amsterdam Roleplay — homepage (index.html)
   ===================================================== */

const $ = (id) => document.getElementById(id);
function settings() { return Store.settings(); }

function applySettings() {
  const s = settings();
  document.querySelectorAll("[data-link]").forEach((el) => {
    const map = { discord: s.discordInvite, connect: s.fivemConnect };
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
  if ($("metaSlots")) $("metaSlots").textContent = s.maxSlots;
  if ($("playersMax")) $("playersMax").textContent = s.maxSlots;
}

function setStatus(online) {
  const text = online ? "Online" : "Offline";
  const cls = online ? "is-online" : "is-offline";
  ["navStatusDot", "cardStatusDot"].forEach((id) => {
    const dot = $(id);
    if (dot) dot.className = "status-dot " + cls;
  });
  ["navStatusText", "cardStatusText"].forEach((id) => {
    const t = $(id);
    if (t) t.textContent = text;
  });
}

function setPlayers(players, max) {
  if ($("playersOnline")) {
    $("playersOnline").textContent = players;
    $("playersOnline").classList.add("is-live");
  }
  if ($("playersMax")) $("playersMax").textContent = max;
  if ($("statPlayers")) {
    $("statPlayers").textContent = players;
    $("statPlayers").classList.add("is-live");
  }
  const bar = $("playersBar");
  if (bar) bar.style.width = Math.max(0, Math.min(100, Math.round((players / max) * 100))) + "%";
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
      if (d.online === false) { setStatus(false); setPlayers(0, d.max || max); return; }
      if (d.clients !== undefined) {
        setStatus(true);
        setPlayers(Number(d.clients) || 0, Number(d.max) || max);
        return;
      }
    } catch (e) { /* volgende */ }
  }
  setStatus(false);
  setPlayers(0, max);
}

async function loadDiscord() {
  const id = settings().discordServerId;
  const markLive = (el) => { if (el) el.classList.add("is-live"); };
  const setDiscordStats = (online, total) => {
    if ($("discordOnline")) {
      $("discordOnline").textContent = Number(online || 0).toLocaleString("nl-NL");
      markLive($("discordOnline"));
    }
    if ($("discordTotal")) {
      $("discordTotal").textContent = Number(total || 0).toLocaleString("nl-NL");
      markLive($("discordTotal"));
    }
  };

  const urls = ["/api/discord/widget"];
  if (id) urls.unshift(`/api/discord/widget?guildId=${encodeURIComponent(id)}`);

  for (const url of urls) {
    try {
      const res = await fetchWithTimeout(url, 8000);
      const data = await res.json().catch(() => ({}));
      if (!res.ok || data.error) continue;
      const online = data.presence_count ?? data.approximate_presence_count ?? 0;
      const total = data.member_count ?? data.approximate_member_count ?? data.members?.length ?? 0;
      setDiscordStats(online, total);
      return;
    } catch (e) { /* volgende URL */ }
  }
}

function updateCartBadge() {
  const el = $("cartCount");
  if (el) el.textContent = Cart.count();
}

document.addEventListener("DOMContentLoaded", () => {
  if ($("year")) $("year").textContent = new Date().getFullYear();
  applySettings();
  updateCartBadge();
  loadServerStatus();
  loadDiscord();
  setInterval(loadServerStatus, 60000);
  setInterval(loadDiscord, 120000);
});
