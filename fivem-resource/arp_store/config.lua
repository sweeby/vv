Config = {}

-- Welke identifier wordt in {id} gezet bij het uitvoeren van een command?
-- Opties: "license", "steam", "discord", "fivem", "serverid"
-- (serverid = het in-game server-ID van de speler, bv 12)
Config.IdentifierType = "license"

-- ACE-permissie die nodig is om /arp_give te gebruiken (console heeft altijd toegang).
-- Voeg in je server.cfg toe:  add_ace group.admin arp.store allow
Config.AcePermission = "arp.store"

-- Optionele HTTP-koppeling (voor een eigen backend dat na betaling levert).
-- Laat HttpEnabled op false tenzij je een eigen secure backend gebruikt.
Config.HttpEnabled = false
Config.HttpSecret = "VERANDER-DIT-IN-EEN-LANG-GEHEIM"
