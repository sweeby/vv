--[[ =====================================================
  Amsterdam Roleplay — arp_store
  Leest store.json (geexporteerd vanuit het website-adminmenu)
  zodat de in-game store exact klopt met de website.
  Levert pakketten in-game door het ingestelde command uit te voeren.
===================================================== ]]

local Store = { packages = {}, byId = {}, settings = {} }

local function loadStore()
  local raw = LoadResourceFile(GetCurrentResourceName(), 'store.json')
  if not raw then
    print('^1[arp_store] store.json niet gevonden. Exporteer hem in het adminmenu en plaats in de resource.^0')
    return
  end
  local data = json.decode(raw)
  if not data or not data.packages then
    print('^1[arp_store] store.json is ongeldig.^0')
    return
  end
  Store.settings = data
  Store.packages = data.packages
  Store.byId = {}
  for _, pkg in ipairs(data.packages) do
    Store.byId[pkg.id] = pkg
  end
  print(('^2[arp_store] %d pakketten geladen uit store.json^0'):format(#data.packages))
end

-- Identifier van een speler ophalen volgens config
local function getIdentifier(src)
  if Config.IdentifierType == 'serverid' then
    return tostring(src)
  end
  for _, id in ipairs(GetPlayerIdentifiers(src)) do
    if id:find('^' .. Config.IdentifierType .. ':') then
      return id
    end
  end
  return nil
end

-- Levert 1 pakket aan een speler (voert het command uit)
local function deliverPackage(serverId, packageId)
  local pkg = Store.byId[packageId]
  if not pkg then
    print(('^1[arp_store] onbekend pakket: %s^0'):format(packageId))
    return false
  end
  if not pkg.command or pkg.command == '' then
    print(('^3[arp_store] pakket %s heeft geen command ingesteld^0'):format(packageId))
    return false
  end

  local ident = getIdentifier(serverId)
  if not ident then
    print(('^1[arp_store] kon identifier (%s) niet vinden voor speler %s^0'):format(Config.IdentifierType, serverId))
    return false
  end

  local cmd = pkg.command:gsub('{id}', ident):gsub('{player}', tostring(serverId))
  ExecuteCommand(cmd)
  print(('^2[arp_store] geleverd: "%s" aan %s^0'):format(pkg.name, ident))
  return true
end

-- Admin command:  arp_give <serverId> <packageId>
RegisterCommand('arp_give', function(source, args)
  if source ~= 0 then
    if not IsPlayerAceAllowed(source, Config.AcePermission) then
      return
    end
  end
  local serverId = tonumber(args[1])
  local packageId = args[2]
  if not serverId or not packageId then
    print('^3[arp_store] gebruik: arp_give <serverId> <packageId>^0')
    return
  end
  deliverPackage(serverId, packageId)
end, true)

-- Herlaad store.json zonder restart:  arp_reload
RegisterCommand('arp_reload', function(source)
  if source ~= 0 and not IsPlayerAceAllowed(source, Config.AcePermission) then return end
  loadStore()
end, true)

-- Exports zodat andere resources (bv een in-game store menu) dezelfde data gebruiken
exports('GetPackages', function() return Store.packages end)
exports('GetPackage', function(id) return Store.byId[id] end)
exports('DeliverPackage', function(serverId, packageId) return deliverPackage(serverId, packageId) end)

--[[ Optionele HTTP-endpoint voor een eigen backend.
     Roep aan met POST /arp  body: {"secret":"...","serverId":12,"packageId":"coins-1000"}
     Zet Config.HttpEnabled = true om te activeren. ]]
if Config.HttpEnabled then
  SetHttpHandler(function(req, res)
    if req.method ~= 'POST' then
      res.send('Method not allowed'); return
    end
    req.setDataHandler(function(body)
      local ok, data = pcall(json.decode, body)
      if not ok or not data or data.secret ~= Config.HttpSecret then
        res.writeHead(403); res.send('Forbidden'); return
      end
      local success = deliverPackage(tonumber(data.serverId), data.packageId)
      res.writeHead(success and 200 or 400, { ['Content-Type'] = 'application/json' })
      res.send(json.encode({ ok = success }))
    end)
  end)
end

AddEventHandler('onResourceStart', function(resource)
  if resource == GetCurrentResourceName() then loadStore() end
end)
