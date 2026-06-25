

ESX = exports["es_extended"]:getSharedObject()

local function getCoinsTable()
    return (Config.CoinsStorage and Config.CoinsStorage.table) or 'vx_tebexwrapper_coins'
end

local function normalizeCoinsIdentifier(identifier)
    if not identifier or identifier == '' then
        return nil
    end

    identifier = tostring(identifier)

    if identifier:find('^license:') or identifier:find('^steam:') then
        return identifier
    end

    if identifier:find(':') then
        return identifier
    end

    return 'license:' .. identifier
end

local function getCoinsIdentifierFromSource(source)
    local license = GetPlayerIdentifierByType(tostring(source), 'license')
    if license then
        return license
    end

    local steam = GetPlayerIdentifierByType(tostring(source), 'steam')
    if steam then
        return steam
    end

    return nil
end

local function ensureCoinsRow(identifier)
    if not identifier then
        return
    end

    MySQL.insert.await(
        ('INSERT IGNORE INTO `%s` (`identifier`, `coins`) VALUES (?, 0)'):format(getCoinsTable()),
        { identifier }
    )
end

local function applyCoinsChange(identifier, change)
    if not identifier then
        return 0
    end

    ensureCoinsRow(identifier)
    MySQL.update.await(
        ('UPDATE `%s` SET `coins` = COALESCE(`coins`, 0) + ? WHERE `identifier` = ?'):format(getCoinsTable()),
        { change, identifier }
    )

    local result = MySQL.query.await(
        ('SELECT `coins` FROM `%s` WHERE `identifier` = ?'):format(getCoinsTable()),
        { identifier }
    )

    return tonumber(result[1] and result[1].coins) or 0
end

local function logPlayer(source)
    if not source or source <= 0 then
        return { name = 'Systeem', id = 0 }
    end

    local xPlayer = ESX.GetPlayerFromId(source)
    return {
        name = xPlayer and xPlayer.getName() or GetPlayerName(source) or 'Onbekend',
        id = source,
        identifier = xPlayer and xPlayer.identifier or getCoinsIdentifierFromSource(source),
    }
end

local function logTarget(playerSource, identifier)
    if playerSource then
        return logPlayer(playerSource)
    end

    return {
        name = identifier or 'Offline speler',
        id = nil,
        identifier = identifier,
    }
end

local function getCoinsForIdentifier(identifier)
    if not identifier then
        return 0
    end

    local result = MySQL.query.await(
        ('SELECT `coins` FROM `%s` WHERE `identifier` = ?'):format(getCoinsTable()),
        { identifier }
    )

    if not result[1] then
        return 0
    end

    return tonumber(result[1].coins) or 0
end

local function findOnlinePlayerByFivemId(cfxID)
    cfxID = tostring(cfxID or '')

    if cfxID == '' or cfxID == '0' then
        return nil, nil
    end

    for _, playerId in ipairs(GetPlayers()) do
        local source = tonumber(playerId)
        if source then
            local fivem = GetPlayerIdentifierByType(tostring(source), 'fivem')
            if fivem and fivem:gsub('fivem:', '') == cfxID then
                return source, getCoinsIdentifierFromSource(source)
            end
        end
    end

    return nil, nil
end

local function claimPendingFivemCoins(source)
    local fivem = GetPlayerIdentifierByType(tostring(source), 'fivem')
    local licenseId = getCoinsIdentifierFromSource(source)

    if not fivem or not licenseId then
        return
    end

    local pending = getCoinsForIdentifier(fivem)
    if pending < 1 then
        return
    end

    local newCoins = applyCoinsChange(licenseId, pending)
    MySQL.update.await(
        ('UPDATE `%s` SET `coins` = 0 WHERE `identifier` = ?'):format(getCoinsTable()),
        { fivem }
    )

    lib.callback.await('matrix-tebexwrapper:client:update:coins', source, newCoins)
    Notify(source, 'Coins Ontvangen', ('Je hebt %s coins ontvangen van een Tebex aankoop!'):format(pending), 'fa-solid fa-coins')

    logStoreEvent({
        type = 'tebex_payment',
        title = '💳 Tebex Coins Geclaimd',
        description = ('**Speler:** %s\n**FiveM:** %s\n**Aantal:** %s Coins\n**Nieuw saldo:** %s')
            :format(GetPlayerName(source), fivem, pending, newCoins),
        color = 3447003,
        summary = ('%s claimde %s Tebex coins na inloggen'):format(GetPlayerName(source), pending),
        target = logPlayer(source),
        amount = pending,
        detail = ('FiveM: %s | Saldo: %s'):format(fivem, newCoins),
    })
end

AddEventHandler('esx:playerLoaded', function(playerId)
    local source = tonumber(playerId)
    if not source then
        return
    end

    SetTimeout(3000, function()
        if GetPlayerPing(source) > 0 then
            claimPendingFivemCoins(source)
        end
    end)
end)

lib.callback.register('matrix-tebexwrapper:request:config', function(source)
    if StoreAdmin and StoreAdmin.getPublicConfig then
        return StoreAdmin.getPublicConfig()
    end
    return Config
end)

lib.callback.register('matrix-tebexwrapper:request:coins', function(source)
    return getPlayerCoins(source)
end)

lib.callback.register('matrix-tebexwrapper:request:account', function(source)
    local xPlayer = ESX.GetPlayerFromId(source)
    local account = {
        coins = getPlayerCoins(source),
        name = xPlayer and xPlayer.getName() or GetPlayerName(source) or 'Speler',
        discord = { connected = false },
    }

    if GetResourceState('amrp_discordperms') == 'started' then
        local ok, discord = pcall(function()
            return exports['amrp_discordperms']:GetDiscordInfo(source)
        end)
        if ok and type(discord) == 'table' then
            account.discord = discord
        end
    end

    return account
end)

lib.callback.register('matrix-tebexwrapper:request:name', function(source)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then
        return 'Gebruiker'
    end
    return xPlayer.getName()
end)

local usedDiscountCodes = {}

lib.callback.register('matrix-tebexwrapper:process:cart', function(source, data)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return end

    local playerCoins = tonumber(getPlayerCoins(source)) or 0
    local totalPrice = data.total

    if playerCoins < totalPrice then
        logStoreEvent({
            type = 'cheat_attempt',
            title = '🚨 Cheat Gedetecteerd',
            description = ("**Speler:** %s (%s)\n**Reden:** Probeerde te kopen zonder genoeg coins.\n**Coins:** %s | **Prijs:** %s")
                :format(GetPlayerName(source), xPlayer.identifier, playerCoins, totalPrice),
            color = 15158332,
            summary = ('%s probeerde te kopen zonder genoeg coins (%s/%s)'):format(GetPlayerName(source), playerCoins, totalPrice),
            actor = logPlayer(source),
            amount = totalPrice,
            detail = 'Winkelwagen checkout',
        })
        if Config.Cheat.kick then
            DropPlayer(source, Config.Cheat.kickmessage)
        end
        return
    end

    local gekochteItems = {}

    for _, item in ipairs(data.items) do
        if item.type == 'pack' and item.items then
            for i = 1, item.quantity do
                for _, packItem in ipairs(item.items) do
                    GiveProduct(source, packItem.type, packItem.id, packItem.amount)
                    table.insert(gekochteItems, ("%s x%s"):format(packItem.name, packItem.amount))
                end
            end
        else
            GiveProduct(source, item.type, item.id, item.amount * item.quantity)
            table.insert(gekochteItems, ("%s x%s"):format(item.name, item.amount * item.quantity))
        end

        if StoreDiscordRoles then
            StoreDiscordRoles.grantForPurchase(source, item)
        end
    end

    if data.discount and data.discount.code then
        if not usedDiscountCodes[xPlayer.identifier] then
            usedDiscountCodes[xPlayer.identifier] = {}
        end
        table.insert(usedDiscountCodes[xPlayer.identifier], data.discount.code)
    end

    updatePlayerCoins(source, totalPrice, 'remove')
    Notify(source, 'Aankoop Gelukt', 'Je aankoop is succesvol verwerkt!', 'fa-solid fa-receipt')
    exports['amrp_announcements']:sendDisplayDonation('NIEUWE DONATIE!', 'Ondersteuning voor de server', GetPlayerName(xPlayer.source), 'Heeft zojuist '..totalPrice..'x coins aan spullen gekocht!', true)

    logStoreEvent({
        type = 'purchase',
        title = '🛒 Store Aankoop',
        description = ("**Speler:** %s (%s)\n**Betaald:** %s Coins\n**Gekocht:**\n- %s")
            :format(xPlayer.getName(), xPlayer.identifier, totalPrice, table.concat(gekochteItems, "\n- ")),
        color = 3066993,
        summary = ('%s kocht items voor %s coins'):format(xPlayer.getName(), totalPrice),
        actor = logPlayer(source),
        amount = totalPrice,
        items = gekochteItems,
    })
end)

local function getRandomReward(rewards)
    local totalProbability = 0
    for _, reward in pairs(rewards) do
        totalProbability = totalProbability + reward.probability
    end
    local random = math.random() * totalProbability
    local currentProbability = 0
    for _, reward in pairs(rewards) do
        currentProbability = currentProbability + reward.probability
        if random <= currentProbability then
            return reward
        end
    end
    return rewards[1]
end

lib.callback.register('matrix-tebexwrapper:open:crate', function(source, data)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then
        return {success = false, message = "Speler niet gevonden"}
    end

    local crateId = data.crateId
    local price = data.price
    local playerCoins = tonumber(getPlayerCoins(source)) or 0

    if playerCoins < price then
        logStoreEvent({
            type = 'cheat_attempt',
            title = '🚨 Cheat Gedetecteerd',
            description = ("**Speler:** %s (%s)\n**Reden:** Probeerde een crate te openen zonder genoeg coins.\n**Coins:** %s | **Prijs:** %s")
                :format(GetPlayerName(source), xPlayer.identifier, playerCoins, price),
            color = 15158332,
            summary = ('%s probeerde crate te openen zonder coins'):format(GetPlayerName(source)),
            actor = logPlayer(source),
            amount = price,
            detail = 'Crate openen',
        })
        return {success = false, message = "Niet genoeg coins"}
    end

    local crateData = nil
    for _, category in pairs(Config.StoreData.categories) do
        if category.products then
            for _, product in pairs(category.products) do
                if product.id == crateId and product.type == "crate" then
                    crateData = product
                    break
                end
            end
        end
        if crateData then break end
    end

    if not crateData or not crateData.rewards then
        return {success = false, message = "Crate niet gevonden"}
    end

    updatePlayerCoins(source, price, 'remove')

    local reward = getRandomReward(crateData.rewards)
    GiveProduct(source, reward.type, reward.id, reward.amount)

    if StoreDiscordRoles then
        StoreDiscordRoles.grantForItem(source, reward)
    end

    logStoreEvent({
        type = 'crate_open',
        title = '🎁 Crate Geopend',
        description = ("**Speler:** %s (%s)\n**Crate:** %s\n**Beloning:** %s x%s")
            :format(xPlayer.getName(), xPlayer.identifier, crateData.name or crateId, reward.name or reward.id, reward.amount),
        color = 15844367,
        summary = ('%s opende %s en kreeg %s x%s'):format(xPlayer.getName(), crateData.name or crateId, reward.name or reward.id, reward.amount),
        actor = logPlayer(source),
        amount = price,
        product = { id = crateId, name = crateData.name or crateId, reward = reward.name or reward.id, rewardAmount = reward.amount },
    })

    return {success = true, reward = reward, allRewards = crateData.rewards}
end)

function GeneratePlate()
    local charset = {}
    for i = 48, 57 do table.insert(charset, string.char(i)) end
    for i = 65, 90 do table.insert(charset, string.char(i)) end
    local function randomPlate()
        local plate = ""
        for i = 1, 4 do
            plate = plate .. charset[math.random(1, #charset)]
        end
        return 'AMRP' .. plate
    end
    local plate
    local result
    repeat
        plate = randomPlate()
        result = MySQL.Sync.fetchScalar("SELECT plate FROM owned_vehicles WHERE plate = @plate LIMIT 1", {['@plate'] = plate})
    until not result
    return plate
end

giveVehicle = function(player, model, type)
    local xPlayer = ESX.GetPlayerFromId(player)
    if not xPlayer then return end
    local plate = GeneratePlate()
    local vehicleProps = { model = GetHashKey(model), plate = plate }
    MySQL.Sync.execute(
        "INSERT INTO owned_vehicles (owner, plate, vehicle, stored, type) VALUES (@owner, @plate, @vehicle, @stored, @type);",
        {['@owner'] = xPlayer.identifier, ['@plate'] = plate, ['@vehicle'] = json.encode(vehicleProps), ['@stored'] = 0, ['@type'] = type}
    )
    logStoreEvent({
        type = 'vehicle_give',
        title = '🚗 Voertuig Gegeven',
        description = ("**Speler:** %s (%s)\n**Model:** %s\n**Kenteken:** %s")
            :format(xPlayer.getName(), xPlayer.identifier, model, plate),
        color = 15158332,
        summary = ('%s kreeg voertuig %s (%s)'):format(xPlayer.getName(), model, plate),
        actor = logPlayer(player),
        product = { id = model, plate = plate, type = type },
    })
end

getPlayerCoins = function(player)
    local identifier

    if type(player) == 'number' then
        identifier = getCoinsIdentifierFromSource(player)
    else
        identifier = normalizeCoinsIdentifier(player)
    end

    if not identifier then
        return 0
    end

    local result = MySQL.query.await(
        ('SELECT `coins` FROM `%s` WHERE `identifier` = ?'):format(getCoinsTable()),
        { identifier }
    )

    if not result[1] then
        ensureCoinsRow(identifier)
        return 0
    end

    return tonumber(result[1].coins) or 0
end

updatePlayerCoins = function(player, amount, action)
    local xPlayer = ESX.GetPlayerFromId(player)
    if not xPlayer and type(player) == 'string' then
        xPlayer = ESX.GetPlayerFromIdentifier(player)
    end

    local identifier
    local targetSource

    if xPlayer then
        identifier = getCoinsIdentifierFromSource(xPlayer.source)
        targetSource = xPlayer.source
    elseif type(player) == 'string' then
        identifier = normalizeCoinsIdentifier(player)
    end

    if not identifier then
        return 0
    end

    local sign = (action == 'remove') and -1 or 1
    local change = sign * tonumber(amount)
    local newCoins = applyCoinsChange(identifier, change)

    if targetSource then
        lib.callback.await('matrix-tebexwrapper:client:update:coins', targetSource, newCoins)
    end

    return newCoins
end

updatePlayerCoinsOffline = function(player, amount, action)
    local identifier = normalizeCoinsIdentifier(player)
    if not identifier then
        return 0
    end

    for _, playerId in ipairs(GetPlayers()) do
        local source = tonumber(playerId)
        if source and getCoinsIdentifierFromSource(source) == identifier then
            return updatePlayerCoins(source, amount, action)
        end
    end

    local sign = (action == 'remove') and -1 or 1
    local change = sign * tonumber(amount)
    local newCoins = applyCoinsChange(identifier, change)

    return newCoins
end

local function resolveTebexCoinAmount(amountArg, priceArg)
    local cfg = Config.Redeem or {}
    local packages = cfg.packages or {}
    local prices = cfg.prices or {}
    local numericArg = math.floor(tonumber(amountArg) or 0)

    if numericArg >= 1 and packages[numericArg] then
        return packages[numericArg]
    end

    if numericArg >= 1 and numericArg < 10000 then
        return numericArg
    end

    local priceKey = string.format('%.2f', tonumber(priceArg) or 0)
    if prices[priceKey] then
        return prices[priceKey]
    end

    return 0
end

RegisterCommand('matrixwrapper:sendProduct', function(source, args, rawCommand)
    if source > 0 then return end
    local data = {
        cfxID       = tostring(args[1] or '0'),
        amount      = tonumber(args[2]) or 0,
        price       = tonumber(args[3]) or 0.00,
        transaction = tostring(args[4] or ''),
        packageId   = tonumber(args[2]),
    }
    print(('[tebexwrapper] Tebex command ontvangen: matrixwrapper:sendProduct %s %s %s %s'):format(
        tostring(data.cfxID),
        tostring(args[2] or '0'),
        tostring(data.price),
        data.transaction ~= '' and data.transaction or '-'
    ))
    MatrixWrapperSendPayment(data)
end, false)

local function markTebexTransactionRedeemed(transactionId, identifier, amount)
    if not transactionId or transactionId == '' or transactionId == '{transaction}' then
        return
    end

    if GetResourceState(GetCurrentResourceName()) ~= 'started' then
        return
    end

    pcall(function()
        exports[GetCurrentResourceName()]:markTebexRedeemed(transactionId, identifier, amount, 'tebex_auto')
    end)
end

MatrixWrapperSendPayment = function(data)
    if not data or not data.cfxID then return end

    local amount = resolveTebexCoinAmount(data.amount, data.price)
    if amount < 1 then
        print(('[tebexwrapper] Tebex payment MISLUKT: ongeldig aantal/package (%s). Gebruik: matrixwrapper:sendProduct {id} {packageId} {price} {transaction}'):format(tostring(data.amount)))
        return
    end

    local cfxID = tostring(data.cfxID)
    local playerSource, licenseId = findOnlinePlayerByFivemId(cfxID)

    if playerSource and licenseId then
        local newCoins = updatePlayerCoins(playerSource, amount, 'add')
        Notify(playerSource, 'Coins Ontvangen', 'Je hebt '..amount..'x coins ontvangen!', 'fa-solid fa-coins')
        exports['amrp_announcements']:sendDisplayDonation('NIEUWE DONATIE!', 'Ondersteuning voor de server', GetPlayerName(playerSource), 'Heeft zojuist '..amount..'x coins gekocht!', true)
        logStoreEvent({
            type = 'tebex_payment',
            title = '💳 Tebex Coins Ontvangen',
            description = ("**Speler:** %s (%s)\n**cfxID:** %s\n**Aantal:** %s Coins\n**Nieuw saldo:** %s")
                :format(GetPlayerName(playerSource), licenseId, cfxID, amount, newCoins),
            color = 3447003,
            summary = ('%s kocht %s coins via Tebex (online)'):format(GetPlayerName(playerSource), amount),
            target = logPlayer(playerSource),
            amount = amount,
            detail = ('cfxID: %s | Saldo: %s'):format(cfxID, newCoins),
        })
        markTebexTransactionRedeemed(data.transaction, licenseId, amount)
        print(('[tebexwrapper] Tebex payment OK: %s coins -> %s (online)'):format(amount, GetPlayerName(playerSource)))
        return
    end

    local fivemKey = 'fivem:' .. cfxID
    local newCoins = updatePlayerCoinsOffline(fivemKey, amount, 'add')
    logStoreEvent({
        type = 'tebex_payment',
        title = '💳 Tebex Coins Wachtend',
        description = ("**FiveM ID:** %s\n**Aantal:** %s Coins\n**Tijdelijk saldo:** %s\n**Status:** Wordt toegekend bij volgende login")
            :format(cfxID, amount, newCoins),
        color = 3447003,
        summary = ('%s coins via Tebex wachten op fivem:%s'):format(amount, cfxID),
        target = logTarget(nil, fivemKey),
        amount = amount,
        detail = ('cfxID: %s | Pending saldo: %s'):format(cfxID, newCoins),
    })
    markTebexTransactionRedeemed(data.transaction, fivemKey, amount)
    print(('[tebexwrapper] Tebex payment queued: %s coins voor fivem:%s (speler offline, claim bij login)'):format(amount, cfxID))
end

local function findStoreProduct(productId, productType, amount)
    local matches = {}
    productId = tostring(productId or '')

    for _, category in pairs(Config.StoreData.categories or {}) do
        if category.products then
            for _, product in pairs(category.products) do
                if tostring(product.id) == productId then
                    local typeOk = not productType or product.type == productType
                    local amountOk = not amount or tonumber(product.amount or 1) == tonumber(amount)
                    if typeOk and amountOk then
                        matches[#matches + 1] = product
                    end
                end
            end
        end
    end

    return matches[1]
end

local function resolveWebDeliverTarget(targetArg)
    targetArg = tostring(targetArg or '')

    if targetArg == '' then
        return nil, nil
    end

    local playerSource, licenseId = findOnlinePlayerByFivemId(targetArg)
    if playerSource then
        return playerSource, licenseId
    end

    if targetArg:find('^license:') or targetArg:find('^steam:') then
        for _, playerId in ipairs(GetPlayers()) do
            local source = tonumber(playerId)
            local xPlayer = ESX.GetPlayerFromId(source)
            if xPlayer and xPlayer.identifier == targetArg then
                return source, targetArg
            end
        end
    end

    for _, playerId in ipairs(GetPlayers()) do
        local source = tonumber(playerId)
        if source and GetPlayerName(source) and GetPlayerName(source):lower() == targetArg:lower() then
            return source, getCoinsIdentifierFromSource(source)
        end
    end

    return nil, nil
end

local function deliverWebsiteProduct(playerSource, product, quantity)
    quantity = math.max(1, tonumber(quantity) or 1)
    local delivered = {}

    for _ = 1, quantity do
        if product.type == 'pack' and product.items then
            for _, packItem in ipairs(product.items) do
                GiveProduct(playerSource, packItem.type, packItem.id, packItem.amount or 1)
                delivered[#delivered + 1] = ('%s x%s'):format(packItem.name or packItem.id, packItem.amount or 1)
            end
        else
            GiveProduct(playerSource, product.type, product.id, product.amount or 1)
            delivered[#delivered + 1] = ('%s x%s'):format(product.name or product.id, product.amount or 1)
        end

        if StoreDiscordRoles then
            StoreDiscordRoles.grantForPurchase(playerSource, product)
        end
    end

    return delivered
end

exports('FindStoreProduct', findStoreProduct)
exports('DeliverWebsiteProduct', deliverWebsiteProduct)
exports('ResolveWebDeliverTarget', resolveWebDeliverTarget)

RegisterCommand('matrixwrapper:webDeliver', function(source, args, rawCommand)
    if source > 0 then return end

    local target = tostring(args[1] or '')
    local productType = tostring(args[2] or '')
    local productId = tostring(args[3] or '')
    local amountArg = args[4]
    local quantity = tonumber(args[5]) or 1

    if target == '' or productType == '' or productId == '' then
        print('[tebexwrapper] webDeliver MISLUKT: matrixwrapper:webDeliver {fivemId|license} {type} {productId} [amount] [qty]')
        return
    end

    local product
    if productType == 'pack' then
        product = findStoreProduct(productId, 'pack')
    else
        product = findStoreProduct(productId, productType, amountArg)
    end

    if not product then
        print(('[tebexwrapper] webDeliver MISLUKT: product niet gevonden (%s / %s / %s)'):format(
            productType, productId, tostring(amountArg or '-')
        ))
        return
    end

    local playerSource, licenseId = resolveWebDeliverTarget(target)
    if not playerSource then
        print(('[tebexwrapper] webDeliver MISLUKT: speler niet online (%s)'):format(target))
        return
    end

    local delivered = deliverWebsiteProduct(playerSource, product, quantity)
    Notify(playerSource, 'Webstore', 'Je website-aankoop is geleverd!', 'fa-solid fa-gift')

    logStoreEvent({
        type = 'website_delivery',
        title = '🌐 Website Levering',
        description = ("**Speler:** %s (%s)\n**Product:** %s\n**Geleverd:**\n- %s")
            :format(
                GetPlayerName(playerSource),
                licenseId or target,
                product.name or product.id,
                table.concat(delivered, "\n- ")
            ),
        color = 5763719,
        summary = ('%s kreeg %s via webstore'):format(GetPlayerName(playerSource), product.name or product.id),
        target = logPlayer(playerSource),
        product = { id = product.id, name = product.name or product.id, type = product.type },
    })

    print(('[tebexwrapper] webDeliver OK: %s -> %s (%s)'):format(
        product.name or product.id,
        GetPlayerName(playerSource),
        table.concat(delivered, ', ')
    ))
end, false)

getLicenseFromCFX = function(cfxID)
    local source = select(1, findOnlinePlayerByFivemId(cfxID))
    if not source then
        return nil
    end

    local license = GetPlayerIdentifierByType(tostring(source), 'license')
    if license then
        return license:gsub('^license:', '')
    end

    return nil
end

exports('giveOnlinePlayerCoins', function(player, amount)
    updatePlayerCoins(player, amount, 'add')
end)

exports('giveOfflinePlayerCoins', function(player, amount)
    updatePlayerCoinsOffline(player, amount, 'add')
end)

exports('removeOnlinePlayerCoins', function(player, amount)
    updatePlayerCoins(player, amount, 'remove')
end)

exports('removeOfflinePlayerCoins', function(player, amount)
    updatePlayerCoinsOffline(player, amount, 'remove')
end)

local function adminDeny(_, message)
    return { success = false, message = message or 'Geen toegang.' }
end

local function getAdminLabel(adminSource, overrideLabel)
    if overrideLabel and overrideLabel ~= '' then
        return overrideLabel
    end

    if not adminSource or adminSource <= 0 then
        return 'Console'
    end

    return GetPlayerName(adminSource) or ('ID %s'):format(adminSource)
end

function PerformAdminCoins(adminSource, target, amount, action, adminLabel)
    amount = math.floor(tonumber(amount) or 0)
    if amount < 1 then
        return { success = false, message = 'Ongeldig aantal coins.' }
    end

    local playerSource, identifier, err = StoreAdmin.resolveTarget(target)
    if err then
        return { success = false, message = err }
    end

    local adminName = getAdminLabel(adminSource, adminLabel)
    local isAdd = action ~= 'remove'
    local logType = isAdd and 'admin_coins_add' or 'admin_coins_remove'
    local logTitle = isAdd and '🛠️ Admin Coins Gegeven' or '🛠️ Admin Coins Afgehaald'
    local logColor = isAdd and 15105570 or 15158332

    if playerSource then
        local newCoins = updatePlayerCoins(playerSource, amount, isAdd and 'add' or 'remove')

        if isAdd then
            Notify(playerSource, 'Coins Ontvangen', ('Je hebt %s coins ontvangen!'):format(amount), 'fa-solid fa-coins')
        end

        logStoreEvent({
            type = logType,
            title = logTitle,
            description = ('**Admin:** %s\n**Speler:** %s (ID %s)\n**Identifier:** %s\n**Aantal:** %s\n**Nieuw saldo:** %s')
                :format(adminName, GetPlayerName(playerSource), playerSource, identifier, amount, newCoins),
            color = logColor,
            summary = ('%s %s %s coins aan %s'):format(
                adminName,
                isAdd and 'gaf' or 'haalde',
                amount,
                GetPlayerName(playerSource)
            ),
            actor = adminSource and adminSource > 0 and logPlayer(adminSource) or { name = adminName, id = 0 },
            target = logTarget(playerSource, identifier),
            amount = amount,
            detail = ('Nieuw saldo: %s'):format(newCoins),
        })

        return {
            success = true,
            message = ('%s coins %s speler %s. Nieuw saldo: %s.'):format(
                amount,
                isAdd and 'gegeven aan' or 'afgehaald van',
                playerSource,
                newCoins
            ),
            newCoins = newCoins,
        }
    end

    local newCoins = updatePlayerCoinsOffline(identifier, amount, isAdd and 'add' or 'remove')
    logStoreEvent({
        type = logType,
        title = logTitle .. ' (Offline)',
        description = ('**Admin:** %s\n**Identifier:** %s\n**Aantal:** %s\n**Nieuw saldo:** %s')
            :format(adminName, identifier, amount, newCoins),
        color = logColor,
        summary = ('%s %s %s coins aan %s (offline)'):format(
            adminName,
            isAdd and 'gaf' or 'haalde',
            amount,
            identifier
        ),
        actor = adminSource and adminSource > 0 and logPlayer(adminSource) or { name = adminName, id = 0 },
        target = logTarget(nil, identifier),
        amount = amount,
        detail = ('Nieuw saldo: %s'):format(newCoins),
    })

    return {
        success = true,
        message = ('%s coins %s %s (offline). Nieuw saldo: %s.'):format(
            amount,
            isAdd and 'gegeven aan' or 'afgehaald van',
            identifier,
            newCoins
        ),
        newCoins = newCoins,
    }
end

exports('PerformAdminCoins', PerformAdminCoins)

local function identifierKey(value)
    if not value or value == '' then
        return nil
    end

    value = tostring(value)

    if value:find(':') then
        return value:match('^[^:]+:(.+)$') or value
    end

    return value
end

local function buildCoinsIndex()
    local rows = MySQL.query.await(
        ('SELECT `identifier`, `coins` FROM `%s`'):format(getCoinsTable())
    )

    local byKey = {}

    for _, row in ipairs(rows or {}) do
        local key = identifierKey(row.identifier)

        if key then
            local coins = tonumber(row.coins) or 0
            local existing = byKey[key]

            if not existing or coins > (existing.coins or 0) then
                byKey[key] = {
                    coins = coins,
                    target = row.identifier,
                }
            end
        end
    end

    return byKey
end

local function buildOnlineIndex()
    local online = {}

    for _, playerId in ipairs(GetPlayers()) do
        local playerSource = tonumber(playerId)
        local xPlayer = ESX.GetPlayerFromId(playerSource)

        if xPlayer then
            local key = identifierKey(xPlayer.identifier)

            if key then
                online[key] = playerSource
            end
        end
    end

    return online
end

local function getUserDisplayName(row)
    local first = row.firstname and tostring(row.firstname):gsub('^%s+', ''):gsub('%s+$', '') or ''
    local last = row.lastname and tostring(row.lastname):gsub('^%s+', ''):gsub('%s+$', '') or ''
    local full = (first .. ' ' .. last):gsub('^%s+', ''):gsub('%s+$', '')

    if full ~= '' then
        return full
    end

    if row.name and row.name ~= '' then
        return tostring(row.name)
    end

    return tostring(row.identifier or 'Onbekend')
end

local function buildAdminUserEntry(row, coinsIndex, onlineIndex)
    local key = identifierKey(row.identifier)
    local coinInfo = key and coinsIndex[key] or nil
    local coins = coinInfo and coinInfo.coins or 0
    local serverId = key and onlineIndex[key] or nil

    return {
        identifier = row.identifier,
        name = getUserDisplayName(row),
        discord = row.discord,
        coins = coins,
        online = serverId ~= nil,
        serverId = serverId,
        target = serverId or (coinInfo and coinInfo.target) or row.identifier,
        inDatabase = true,
    }
end

lib.callback.register('matrix-tebexwrapper:admin:getUsers', function(source, data)
    if not StoreAdmin or not StoreAdmin.HasAccess(source) then
        return adminDeny(source)
    end

    data = data or {}

    local search = tostring(data.search or ''):lower():gsub('%%', '')
    local filter = tostring(data.filter or 'all')
    local page = math.max(1, math.floor(tonumber(data.page) or 1))
    local limit = math.min(50, math.max(10, math.floor(tonumber(data.limit) or 25)))
    local offset = (page - 1) * limit

    local coinsIndex = buildCoinsIndex()
    local onlineIndex = buildOnlineIndex()

    local whereParts = {}
    local params = {}

    if search ~= '' then
        local pattern = '%' .. search .. '%'
        whereParts[#whereParts + 1] = [[(
            LOWER(CONCAT(IFNULL(`firstname`, ''), ' ', IFNULL(`lastname`, ''))) LIKE ?
            OR LOWER(IFNULL(`name`, '')) LIKE ?
            OR LOWER(`identifier`) LIKE ?
            OR LOWER(IFNULL(`discord`, '')) LIKE ?
            OR LOWER(IFNULL(`license`, '')) LIKE ?
            OR LOWER(IFNULL(`steam`, '')) LIKE ?
        )]]
        params[#params + 1] = pattern
        params[#params + 1] = pattern
        params[#params + 1] = pattern
        params[#params + 1] = pattern
        params[#params + 1] = pattern
        params[#params + 1] = pattern
    end

    local whereSql = #whereParts > 0 and (' WHERE ' .. table.concat(whereParts, ' AND ')) or ''

    local totalUsers = tonumber(MySQL.scalar.await(
        'SELECT COUNT(*) FROM `users`' .. whereSql,
        params
    )) or 0

    local fetchLimit = limit
    local fetchOffset = offset

    if filter ~= 'all' then
        fetchLimit = math.min(500, limit * 10)
        fetchOffset = 0
    end

    local queryParams = {}
    for i = 1, #params do
        queryParams[i] = params[i]
    end
    queryParams[#queryParams + 1] = fetchLimit
    queryParams[#queryParams + 1] = fetchOffset

    local userRows = MySQL.query.await(
        ('SELECT `identifier`, `firstname`, `lastname`, `name`, `discord`, `license`, `steam` FROM `users`%s ORDER BY `identifier` LIMIT ? OFFSET ?'):format(whereSql),
        queryParams
    ) or {}

    local users = {}
    local matchedKeys = {}

    for _, row in ipairs(userRows) do
        local entry = buildAdminUserEntry(row, coinsIndex, onlineIndex)
        local key = identifierKey(row.identifier)
        matchedKeys[key] = true

        if filter == 'coins' and entry.coins <= 0 then
            goto continue_user
        end

        if filter == 'online' and not entry.online then
            goto continue_user
        end

        if #users >= limit then
            break
        end

        users[#users + 1] = entry

        ::continue_user::
    end

    if page == 1 and (filter == 'all' or filter == 'coins') and #users < limit then
        for key, coinInfo in pairs(coinsIndex) do
            if matchedKeys[key] then
                goto continue_orphan
            end

            if filter == 'coins' and (coinInfo.coins or 0) <= 0 then
                goto continue_orphan
            end

            local identifier = tostring(coinInfo.target or key)
            local haystack = identifier:lower()

            if search ~= '' and not haystack:find(search, 1, true) then
                goto continue_orphan
            end

            users[#users + 1] = {
                identifier = identifier,
                name = ('Onbekende speler (%s)'):format(identifier:sub(1, 12)),
                discord = nil,
                coins = coinInfo.coins or 0,
                online = false,
                serverId = nil,
                target = coinInfo.target or identifier,
                inDatabase = false,
            }

            if #users >= limit then
                break
            end

            ::continue_orphan::
        end
    end

    table.sort(users, function(a, b)
        if a.online ~= b.online then
            return a.online
        end

        if a.coins ~= b.coins then
            return a.coins > b.coins
        end

        return tostring(a.name) < tostring(b.name)
    end)

    local totalPages = math.max(1, math.ceil(totalUsers / limit))

    local onlineCount = 0
    for _ in pairs(onlineIndex) do
        onlineCount = onlineCount + 1
    end

    return {
        success = true,
        users = users,
        page = page,
        limit = limit,
        total = totalUsers,
        totalPages = totalPages,
        onlineCount = onlineCount,
    }
end)

lib.callback.register('matrix-tebexwrapper:admin:hasAccess', function(source)
    return StoreAdmin and StoreAdmin.HasAccess(source) or false
end)

lib.callback.register('matrix-tebexwrapper:admin:getProducts', function(source)
    if not StoreAdmin or not StoreAdmin.HasAccess(source) then
        return adminDeny(source)
    end

    return {
        success = true,
        products = StoreAdmin.getAllProducts(),
    }
end)

lib.callback.register('matrix-tebexwrapper:admin:getHistory', function(source)
    if not StoreAdmin or not StoreAdmin.HasAccess(source) then
        return adminDeny(source)
    end

    return {
        success = true,
        history = StoreLogs.getHistory((Config.Logs and Config.Logs.maxEntries) or 100),
    }
end)

lib.callback.register('matrix-tebexwrapper:admin:giveCoins', function(source, data)
    if not StoreAdmin or not StoreAdmin.HasAccess(source) then
        return adminDeny(source)
    end

    return PerformAdminCoins(source, data and data.target, data and data.amount, 'add')
end)

lib.callback.register('matrix-tebexwrapper:admin:removeCoins', function(source, data)
    if not StoreAdmin or not StoreAdmin.HasAccess(source) then
        return adminDeny(source)
    end

    return PerformAdminCoins(source, data and data.target, data and data.amount, 'remove')
end)

lib.callback.register('matrix-tebexwrapper:admin:giveProduct', function(source, data)
    if not StoreAdmin or not StoreAdmin.HasAccess(source) then
        return adminDeny(source)
    end

    local playerSource, identifier, err = StoreAdmin.resolveTarget(data and data.target)
    if err then
        return { success = false, message = err }
    end
    if not playerSource then
        return { success = false, message = 'Speler moet online zijn om een product te geven.' }
    end

    local productType = tostring(data and data.productType or '')
    local productId = tostring(data and data.productId or '')
    local amount = math.floor(tonumber(data and data.amount) or 1)

    if productType == '' or productId == '' or amount < 1 then
        return { success = false, message = 'Vul product type, ID en aantal in.' }
    end

    local ok = GiveProduct(playerSource, productType, productId, amount)
    if not ok then
        return { success = false, message = 'Product kon niet worden gegeven.' }
    end

    if StoreDiscordRoles then
        StoreDiscordRoles.grantForItem(playerSource, {
            id = productId,
            type = productType,
            name = productId,
        })
    end

    logStoreEvent({
        type = 'admin_product',
        title = '🛠️ Admin Product Gegeven',
        description = ('**Admin:** %s (ID %s)\n**Speler:** %s (ID %s)\n**Product:** %s x%s (%s)')
            :format(GetPlayerName(source), source, GetPlayerName(playerSource), playerSource, productId, amount, productType),
        color = 15105570,
        summary = ('%s gaf %sx %s aan %s'):format(GetPlayerName(source), amount, productId, GetPlayerName(playerSource)),
        actor = logPlayer(source),
        target = logTarget(playerSource, identifier),
        product = { id = productId, type = productType, amount = amount },
    })

    return { success = true, message = ('%sx %s gegeven aan speler %s.'):format(amount, productId, playerSource) }
end)

lib.callback.register('matrix-tebexwrapper:admin:updateProductPrice', function(source, data)
    if not StoreAdmin or not StoreAdmin.HasAccess(source) then
        return adminDeny(source)
    end

    local productId = tostring(data and data.productId or '')
    local price = math.floor(tonumber(data and data.price) or -1)
    local discountPercent = data and data.discountPercent

    if productId == '' or price < 0 then
        return { success = false, message = 'Ongeldig product of prijs.' }
    end

    local overrideData = { price = price }
    if discountPercent ~= nil and discountPercent ~= '' then
        overrideData.discountPercent = discountPercent
    else
        overrideData.clearDiscount = true
    end

    StoreAdmin.saveProductOverride(productId, overrideData, GetPlayerName(source))
    logStoreEvent({
        type = 'admin_price',
        title = '🛠️ Admin Product Bijgewerkt',
        description = ('**Admin:** %s (ID %s)\n**Product:** %s\n**Prijs:** %s\n**Korting:** %s%%')
            :format(GetPlayerName(source), source, productId, price, overrideData.discountPercent or 'globaal'),
        color = 15105570,
        summary = ('%s wijzigde %s (prijs/korting)'):format(GetPlayerName(source), productId),
        actor = logPlayer(source),
        product = { id = productId, price = price },
    })

    local publicConfig = StoreAdmin.getPublicConfig()
    TriggerClientEvent('matrix-tebexwrapper:client:storeRefresh', -1, {
        storeData = publicConfig.StoreData,
        globalDiscount = StoreAdmin.getGlobalDiscount(),
    })

    return {
        success = true,
        message = ('Product %s bijgewerkt.'):format(productId),
        products = StoreAdmin.getAllProducts(),
        storeData = publicConfig.StoreData,
        globalDiscount = StoreAdmin.getGlobalDiscount(),
    }
end)

lib.callback.register('matrix-tebexwrapper:admin:getDiscount', function(source)
    if not StoreAdmin or not StoreAdmin.HasAccess(source) then
        return adminDeny(source)
    end

    return {
        success = true,
        discount = StoreAdmin.getGlobalDiscount(),
    }
end)

lib.callback.register('matrix-tebexwrapper:admin:updateDiscount', function(source, data)
    if not StoreAdmin or not StoreAdmin.HasAccess(source) then
        return adminDeny(source)
    end

    local ok, err = StoreAdmin.saveGlobalDiscount(data, GetPlayerName(source))
    if not ok then
        return { success = false, message = err or 'Korting kon niet worden opgeslagen.' }
    end

    local discount = StoreAdmin.getGlobalDiscount()

    logStoreEvent({
        type = 'admin_discount',
        title = '🏷️ Store Korting Gewijzigd',
        description = ('**Admin:** %s (ID %s)\n**Actief:** %s\n**Percentage:** %s%%\n**Banner:** %s')
            :format(GetPlayerName(source), source, discount.enabled and 'Ja' or 'Nee', discount.percent, discount.bannerText),
        color = 15844367,
        summary = ('%s zette store korting op %s%%'):format(GetPlayerName(source), discount.percent),
        actor = logPlayer(source),
        amount = discount.percent,
        detail = discount.enabled and 'Korting actief' or 'Korting uitgeschakeld',
    })

    TriggerClientEvent('matrix-tebexwrapper:client:storeRefresh', -1, {
        globalDiscount = discount,
    })

    return {
        success = true,
        message = discount.enabled and ('Globale korting van %s%% opgeslagen.'):format(discount.percent) or 'Globale korting uitgeschakeld.',
        discount = discount,
        globalDiscount = discount,
    }
end)

lib.callback.register('matrix-tebexwrapper:admin:getTheme', function(source)
    if not StoreAdmin or not StoreAdmin.HasAccess(source) then
        return adminDeny(source)
    end

    return {
        success = true,
        theme = StoreAdmin.getThemeConfig(),
    }
end)

lib.callback.register('matrix-tebexwrapper:admin:updateTheme', function(source, data)
    if not StoreAdmin or not StoreAdmin.HasAccess(source) then
        return adminDeny(source)
    end

    local ok, err = StoreAdmin.saveThemeConfig(data, GetPlayerName(source))
    if not ok then
        return { success = false, message = err or 'Thema kon niet worden opgeslagen.' }
    end

    local theme = StoreAdmin.getThemeConfig()

    logStoreEvent({
        type = 'admin_theme',
        title = '🎨 Store Thema Gewijzigd',
        description = ('**Admin:** %s (ID %s)\n**Thema:** %s\n**Spelers mogen wisselen:** %s\n**Beschikbaar:** %s')
            :format(GetPlayerName(source), source, theme.default, theme.allowPlayerSwitch and 'Ja' or 'Nee', table.concat(theme.available, ', ')),
        color = 10181046,
        summary = ('%s stelde store thema in op %s'):format(GetPlayerName(source), theme.default),
        actor = logPlayer(source),
        detail = ('Beschikbaar: %s'):format(table.concat(theme.available, ', ')),
    })

    TriggerClientEvent('matrix-tebexwrapper:client:themeUpdated', -1, theme)

    return {
        success = true,
        message = ('Thema opgeslagen: %s.'):format(theme.default),
        theme = theme,
    }
end)

lib.callback.register('matrix-tebexwrapper:admin:getCategories', function(source)
    if not StoreAdmin or not StoreAdmin.HasAccess(source) then
        return adminDeny(source)
    end

    return {
        success = true,
        categories = StoreAdmin.getAllCategories(),
    }
end)

lib.callback.register('matrix-tebexwrapper:admin:updateCategories', function(source, data)
    if not StoreAdmin or not StoreAdmin.HasAccess(source) then
        return adminDeny(source)
    end

    local ok, err = StoreAdmin.saveCategoriesVisibility(data and data.categories, GetPlayerName(source))
    if not ok then
        return { success = false, message = err or 'Categorieën konden niet worden opgeslagen.' }
    end

    local categories = StoreAdmin.getAllCategories()
    local hiddenNames = {}

    for _, category in ipairs(categories) do
        if category.hidden then
            hiddenNames[#hiddenNames + 1] = category.title
        end
    end

    logStoreEvent({
        type = 'admin_categories',
        title = '📁 Store Categorieën Gewijzigd',
        description = ('**Admin:** %s (ID %s)\n**Verborgen:** %s'):format(
            GetPlayerName(source),
            source,
            #hiddenNames > 0 and table.concat(hiddenNames, ', ') or 'Geen'
        ),
        color = 9807270,
        summary = ('%s wijzigde zichtbaarheid van store categorieën'):format(GetPlayerName(source)),
        actor = logPlayer(source),
        detail = #hiddenNames > 0 and ('Verborgen: %s'):format(table.concat(hiddenNames, ', ')) or 'Alle categorieën zichtbaar',
    })

    TriggerClientEvent('matrix-tebexwrapper:client:storeRefresh', -1, {
        reloadCategories = true,
    })

    return {
        success = true,
        message = 'Categorie zichtbaarheid opgeslagen.',
        categories = categories,
    }
end)