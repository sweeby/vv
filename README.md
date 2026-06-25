# Amsterdam Roleplay — Webstore

Een complete webstore gekoppeld aan **tebexwrapper** (Matrix Tebex Wrapper): alle
producten uit `config.lua`, winkelmandje, checkout, Discord rollen en in-game
levering via dezelfde commands als op de server.

## Snel starten

1. Dubbelklik **`start-localhost.bat`** (start `server.py` op poort 8080).
2. Open **http://localhost:8080/admin.html** → login (`admin123` standaard).
3. Klik **Sync tebexwrapper** → laadt alle producten uit `tebexwrapper/tebexwrapper/config.lua`.
4. Open **http://localhost:8080/store.html** → pakketten staan klaar.

## Bestanden

| Bestand | Wat |
|---|---|
| `index.html` | Homepage |
| `store.html` | Webstore (pakketten, cart, checkout) |
| `admin.html` | Admin-panel |
| `store-data.js` | Data-laag (localStorage + tebex sync) |
| `store.js` / `admin.js` | Storefront / admin logica |
| `server.py` | Lokale server + status-proxy + Discord API + catalog API |
| `tools/sync-from-tebexwrapper.py` | Parser: config.lua → `data/tebex-catalog.json` |
| `data/tebex-catalog.json` | Geëxporteerde productcatalog (auto gegenereerd) |
| `tebexwrapper/` | Jouw FiveM store resource (bron van alle producten) |

## Tebexwrapper koppeling

### Producten synchroniseren

- **Admin** → knop **Sync tebexwrapper** (of `POST /api/sync-catalog`).
- Leest `Config.StoreData.categories` + `Config.Redeem` + `Config.DiscordRoleGrants`.
- Vult website-pakketten, prijzen, features, Discord rol IDs en **delivery commands**.

### In-game commands (zelfde als tebexwrapper)

| Type | Command |
|---|---|
| Coins (Tebex) | `matrixwrapper:sendProduct {id} {packageId} {price} {transaction}` |
| Product / pack | `matrixwrapper:webDeliver {id} {type} {productId} [amount]` |
| Pack | `matrixwrapper:webDeliver {id} pack {packId}` |

Placeholders bij checkout: `{id}` = FiveM ID / license, `{transaction}` = bestelcode, `{price}` = betaald bedrag.

### Levering op de server

1. Zorg dat **tebexwrapper** draait op je FiveM server (bevat `matrixwrapper:webDeliver`).
2. Speler moet **online** zijn bij levering (FiveM ID, `license:…` of RP-naam).
3. Admin → **Bestellingen** → **Markeer betaald** → kopieer/plak commands in txAdmin console, of voer ze automatisch uit via je eigen backend/RCON.

### Prijzen

- In-game store gebruikt **coins**; de website toont **euro** via **Coin → euro koers** (admin → Instellingen, standaard 1.0).
- Coin-pakketten uit `Config.Redeem` behouden hun vaste EUR-prijs.

## Discord rollen

1. Kopieer `discord-config.example.json` → `discord-config.json` (bot token + guild ID).
2. Start via `start-localhost.bat` (server.py nodig).
3. Rollen worden bij sync uit `Config.DiscordRoleGrants.byProductId` gezet per pakket.
4. Bij **Markeer betaald** worden rollen automatisch gegeven (als ingeschakeld).

## API (server.py)

| Endpoint | Beschrijving |
|---|---|
| `GET /api/status` | FiveM server online/spelers |
| `GET /api/catalog` | Huidige tebex-catalog JSON |
| `POST /api/sync-catalog` | Opnieuw parsen van config.lua |
| `GET /api/logs` | Website activiteitenlog |
| `POST /api/logs` | Handmatige log regel toevoegen |
| `POST /api/discord/assign-roles` | Discord rollen toekennen |

## Discord logs (webhook)

Kopieer `webhook-config.example.json` naar **`webhook-config.json`** (of gebruik de bestaande).
Logs worden automatisch gestuurd bij:

- Nieuwe webstore bestelling
- Bestelling gemarkeerd als betaald
- `/redeem` voltooid in-game

Bekijk alles ook in **Admin → Website logs** (lokaal in `data/website-logs.json`).

In-game logs (store aankopen, Tebex, /redeem) gaan via `Config.Webhook` in tebexwrapper.

## /redeem — webstore + Tebex

| Code | Wat |
|---|---|
| `tbx-...` | Tebex betaling → coins (bestaande flow) |
| `ARP-XXXX-YYYY` | Website bestelling → producten via tebexwrapper |

**Flow website:**

1. Klant bestelt op de site → krijgt code `ARP-...`
2. Admin → **Markeer betaald** → redeem-bestand wordt aangemaakt
3. Speler in-game: **`/redeem ARP-XXXX-YYYY`** → items worden geleverd

Redeem-bestanden staan in `tebexwrapper/tebexwrapper/data/website-redeem/`.
Secret staat in `website-config.json` + `Config.WebsiteRedeem.secret` (zelfde waarde).

## Opmerkingen

- Bestellingen staan in **localStorage** (per browser). Voor centrale orders is een database/backend nodig.
- Geheimen (bot tokens, webhooks) staan alleen in `config.lua` / `discord-config.json` — niet in de browser.
- De oude `fivem-resource/arp_store/` is vervangen door **tebexwrapper** voor levering.
