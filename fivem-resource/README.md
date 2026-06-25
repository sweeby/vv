# arp_store — FiveM resource

Koppelt de website-store aan je FiveM-server. De resource leest `store.json`
(die je exporteert in het admin-menu van de website), zodat de in-game data
exact klopt met wat op de site staat.

## Installatie
1. Kopieer de map `arp_store` naar je server `resources/` map.
2. Zet in je `server.cfg`:
   ```
   ensure arp_store
   add_ace group.admin arp.store allow
   ```
3. Exporteer in het **admin-menu** (admin.html → knop “Download store.json (FiveM)”)
   en vervang `arp_store/store.json` met dat bestand. Daarna `arp_reload` in de console.

## Commands
- `arp_give <serverId> <packageId>` — levert een pakket aan een speler.
  - bv: `arp_give 12 coins-2500`
- `arp_reload` — herlaadt `store.json` zonder restart.

De `{id}` in een pakket-command wordt vervangen door de identifier van de speler
(zie `Config.IdentifierType` in `config.lua`: license/steam/discord/fivem/serverid).

## Exports (voor een eigen in-game store menu)
```lua
local packages = exports.arp_store:GetPackages()      -- alle pakketten
local pkg      = exports.arp_store:GetPackage('coins-2500')
exports.arp_store:DeliverPackage(serverId, 'coins-2500')
```

## Automatische levering na betaling (de echte koppeling)
De website is statisch (alleen browser) en kan zelf **geen** items aan de server
geven — dat hoort ook niet, want dan kan iedereen gratis items pakken. Je hebt
hiervoor een kleine **backend** nodig die:
1. de betaling ontvangt/verifieert (Mollie, Stripe, PayPal …),
2. daarna de server aanroept.

Twee opties om de server te laten leveren:
- **Console command** (simpel): je backend stuurt `arp_give <id> <packageId>`
  via RCON / txAdmin.
- **HTTP-endpoint** (in deze resource, optioneel): zet `Config.HttpEnabled = true`
  en `Config.HttpSecret`. Je backend doet dan:
  ```
  POST http://<server-ip>:30120/arp_store/arp
  body: {"secret":"<secret>","serverId":12,"packageId":"coins-2500"}
  ```

Zonder backend kun je nu al alles beheren en handmatig leveren: in het
admin-menu zie je per **bestelling** de exacte commands die je in de console plakt.
