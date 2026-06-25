TebexRedeem = TebexRedeem or {}

local redeemTable = 'vx_tebexwrapper_redemptions'
local redeemInProgress = {}
local tebexPackageCache = {}
local tebexPackageCacheLoaded = false

local function getRedeemConfig()
    return Config.Redeem or {}
end

local function getTebexSecret()
    local secret = GetConvar('sv_tebexSecret', '')
    if secret == '' and Config.DiscordApi and Config.DiscordApi.secret then
        secret = Config.DiscordApi.secret
    end
    return secret
end

local function normalizeTransactionCode(code)
    code = string.lower(string.gsub(tostring(code or ''), '%s+', ''))
    if code == '' then
        return nil
    end

    if not code:find('^tbx%-') then
        code = 'tbx-' .. code
    end

    return code
end

local function ensureRedeemTable()
    MySQL.query.await(([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `transaction_id` VARCHAR(64) NOT NULL,
            `identifier` VARCHAR(128) NOT NULL,
            `amount` INT NOT NULL DEFAULT 0,
            `source` VARCHAR(32) NOT NULL DEFAULT 'redeem',
            `redeemed_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            PRIMARY KEY (`transaction_id`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
    ]]):format(redeemTable))
end

CreateThread(function()
    ensureRedeemTable()
end)

local function cacheTebexPackagesFromBody(body)
    local ok, data = pcall(json.decode, body)
    if not ok or type(data) ~= 'table' then
        return 0
    end

    local list = data
    if type(data.data) == 'table' then
        list = data.data
    end

    local count = 0

    for _, pkg in pairs(list) do
        if type(pkg) == 'table' then
            local id = tonumber(pkg.id or pkg.package_id)
            if id then
                tebexPackageCache[id] = pkg
                count = count + 1
            end
        end
    end

    return count
end

local function loadTebexPackageCache(cb)
    if tebexPackageCacheLoaded then
        if cb then cb() end
        return
    end

    local secret = getTebexSecret()
    if secret == '' then
        tebexPackageCacheLoaded = true
        if cb then cb() end
        return
    end

    PerformHttpRequest('https://plugin.tebex.io/packages', function(statusCode, body)
        if statusCode == 200 and body and body ~= '' then
            local count = cacheTebexPackagesFromBody(body)
            print(('[tebexwrapper] Tebex package cache geladen: %s pakketten'):format(count))
        else
            print(('[tebexwrapper] Tebex package cache MISLUKT: HTTP %s'):format(tostring(statusCode)))
        end

        tebexPackageCacheLoaded = true
        if cb then cb() end
    end, 'GET', '', {
        ['X-Tebex-Secret'] = secret,
        ['Accept'] = 'application/json',
    })
end

CreateThread(function()
    Wait(5000)
    loadTebexPackageCache()
end)

local function getCoinsFromTebexPackageData(pkg)
    if type(pkg) ~= 'table' then
        return nil
    end

    local commandSources = {
        pkg.commands,
        pkg.game_server_commands,
        pkg.gameServerCommands,
        pkg.deliverables,
    }

    for _, source in ipairs(commandSources) do
        if type(source) == 'table' then
            for _, command in pairs(source) do
                local coins = parseCoinsFromText(type(command) == 'table' and (command.command or command.text or command.value) or command)
                if coins and coins > 0 then
                    return coins
                end
            end
        elseif type(source) == 'string' then
            local coins = parseCoinsFromText(source)
            if coins and coins > 0 then
                return coins
            end
        end
    end

    return parseCoinsFromText(json.encode(pkg))
end

local function getCoinsFromTebexPackageId(packageId)
    packageId = tonumber(packageId)
    if not packageId then
        return nil
    end

    local cfg = getRedeemConfig()
    if cfg.packages and cfg.packages[packageId] then
        return cfg.packages[packageId]
    end

    local cached = tebexPackageCache[packageId]
    if cached then
        return getCoinsFromTebexPackageData(cached)
    end

    return nil
end

function TebexRedeem.isUsed(transactionId)
    transactionId = normalizeTransactionCode(transactionId)
    if not transactionId then
        return false
    end

    local result = MySQL.query.await(
        ('SELECT `transaction_id` FROM `%s` WHERE `transaction_id` = ? LIMIT 1'):format(redeemTable),
        { transactionId }
    )

    return result[1] ~= nil
end

function TebexRedeem.markUsed(transactionId, identifier, amount, sourceType)
    transactionId = normalizeTransactionCode(transactionId)
    if not transactionId or not identifier then
        return false
    end

    MySQL.insert.await(
        ('INSERT IGNORE INTO `%s` (`transaction_id`, `identifier`, `amount`, `source`) VALUES (?, ?, ?, ?)'):format(redeemTable),
        { transactionId, identifier, math.floor(tonumber(amount) or 0), sourceType or 'redeem' }
    )

    return true
end

exports('isTebexRedeemed', function(transactionId)
    return TebexRedeem.isUsed(transactionId)
end)

exports('markTebexRedeemed', function(transactionId, identifier, amount, sourceType)
    return TebexRedeem.markUsed(transactionId, identifier, amount, sourceType)
end)

local function getPlayerFivemId(source)
    local fivem = GetPlayerIdentifierByType(tostring(source), 'fivem')
    if fivem then
        return fivem:gsub('^fivem:', '')
    end
    return nil
end

local function getPlayerIdentifier(source)
    local xPlayer = ESX.GetPlayerFromId(source)
    if xPlayer and xPlayer.identifier then
        return xPlayer.identifier
    end

    return GetPlayerIdentifierByType(tostring(source), 'license')
        or GetPlayerIdentifierByType(tostring(source), 'steam')
end

local function getPaymentStatus(payment)
    local status = payment.status or payment.payment_status or payment.state or ''
    if type(status) == 'number' then
        if status == 1 then return 'complete' end
        if status == 2 then return 'refund' end
        if status == 3 then return 'chargeback' end
    end
    return string.lower(tostring(status))
end

local function extractNumericPrice(value)
    if value == nil then
        return nil
    end

    if type(value) == 'number' then
        return value
    end

    if type(value) == 'table' then
        return extractNumericPrice(value.amount or value.price or value.total or value.base_currency_price)
    end

    if type(value) == 'string' then
        local num = string.match(value, '(%d+[%.]?%d*)')
        return tonumber(num)
    end

    return nil
end

local function normalizePriceKey(price)
    local num = extractNumericPrice(price)
    if not num then
        return nil
    end
    return string.format('%.2f', num)
end

local function lookupCoinsByPrice(price)
    local cfg = getRedeemConfig()
    if not cfg.prices then
        return nil
    end

    local key = normalizePriceKey(price)
    if key and cfg.prices[key] then
        return cfg.prices[key]
    end

    local num = extractNumericPrice(price)
    if not num then
        return nil
    end

    local bestCoins = nil
    local bestDiff = 999999

    for priceStr, coins in pairs(cfg.prices) do
        local configuredPrice = tonumber(priceStr)
        if configuredPrice then
            local diff = math.abs(num - configuredPrice)
            if diff <= 0.05 and diff < bestDiff then
                bestDiff = diff
                bestCoins = coins
            end
        end
    end

    return bestCoins
end

local function unwrapTebexPayment(raw)
    if type(raw) ~= 'table' then
        return nil
    end

    if raw[1] and type(raw[1]) == 'table' and (raw[1].packages or raw[1].amount or raw[1].status) then
        return raw[1]
    end

    if type(raw.data) == 'table' and (raw.data.packages or raw.data.amount or raw.data.status) then
        return raw.data
    end

    return raw
end

local function iterPackages(payment)
    local packages = payment.packages or payment.items or payment.products or {}

    if type(packages) ~= 'table' then
        return {}
    end

    if packages[1] ~= nil then
        return packages
    end

    local list = {}
    for _, pkg in pairs(packages) do
        if type(pkg) == 'table' then
            list[#list + 1] = pkg
        end
    end

    return list
end

local function getPackageEntry(pkg)
    if type(pkg) ~= 'table' then
        return {}
    end

    if type(pkg.package) == 'table' then
        return {
            id = pkg.package.id or pkg.id or pkg.package_id,
            name = pkg.package.name or pkg.name,
            quantity = pkg.quantity or pkg.qty or 1,
            price = pkg.paid_price or pkg.price or pkg.package.price,
        }
    end

    return {
        id = pkg.id or pkg.package_id,
        name = pkg.name or pkg.package_name,
        quantity = pkg.quantity or pkg.qty or 1,
        price = pkg.paid_price or pkg.price,
    }
end

local function parseCoinsFromText(text)
    if not text or text == '' then
        return nil
    end

    local lowerText = string.lower(tostring(text))
    local cfg = getRedeemConfig()
    local packages = cfg.packages or {}

    local fromCommand = string.match(lowerText, 'matrixwrapper:sendproduct%s+[%w_]+%s+(%d+)')
    if fromCommand then
        local num = tonumber(fromCommand)
        if num and packages[num] then
            return packages[num]
        end
        if num and num > 0 and num < 10000 then
            return num
        end
    end

    local fromName = string.match(lowerText, '(%d+)%s*coins?')
    if fromName then
        return tonumber(fromName)
    end

    local fromMunten = string.match(lowerText, '(%d+)%s*munten')
    if fromMunten then
        return tonumber(fromMunten)
    end

    return nil
end

local function lookupCoinsByPackageName(name)
    local cfg = getRedeemConfig()
    if not name or not cfg.packageNames then
        return nil
    end

    local lowerName = string.lower(tostring(name))
    for key, amount in pairs(cfg.packageNames) do
        if lowerName:find(string.lower(key), 1, true) then
            return amount
        end
    end

    return nil
end

local function parseCoinsFromPaymentNotes(payment)
    local notes = payment.notes or payment.note or {}
    if type(notes) == 'string' then
        return parseCoinsFromText(notes)
    end

    if type(notes) == 'table' then
        for _, note in ipairs(notes) do
            if type(note) == 'string' then
                local coins = parseCoinsFromText(note)
                if coins then return coins end
            elseif type(note) == 'table' then
                local coins = parseCoinsFromText(note.note or note.text or note.message)
                if coins then return coins end
            end
        end
    end

    return nil
end

local function parseCoinsFromPaymentPayload(payment)
    local encoded = json.encode(payment)
    if encoded then
        local coins = parseCoinsFromText(encoded)
        if coins then
            return coins
        end
    end

    return parseCoinsFromPaymentNotes(payment)
end

local function resolveCoinsFromPackage(pkg)
    local cfg = getRedeemConfig()
    local entry = getPackageEntry(pkg)
    local qty = tonumber(entry.quantity) or 1
    local coins = nil
    local pkgId = tonumber(entry.id)

    if pkgId and cfg.packages and cfg.packages[pkgId] then
        coins = cfg.packages[pkgId]
    end

    if not coins and pkgId then
        coins = getCoinsFromTebexPackageId(pkgId)
    end

    if not coins and entry.name then
        coins = parseCoinsFromText(entry.name)
    end

    if not coins and entry.name then
        coins = lookupCoinsByPackageName(entry.name)
    end

    if not coins and entry.name then
        local onlyNumber = string.match(string.lower(tostring(entry.name)), '^(%d+)x?$')
        if onlyNumber then
            coins = tonumber(onlyNumber)
        end
    end

    if not coins and entry.price then
        coins = lookupCoinsByPrice(entry.price)
    end

    if coins and coins > 0 then
        return coins * qty
    end

    return 0
end

local function resolveCoinsFromPayment(payment)
    payment = unwrapTebexPayment(payment)
    if not payment then
        return 0
    end

    local total = 0

    for _, pkg in ipairs(iterPackages(payment)) do
        total = total + resolveCoinsFromPackage(pkg)
    end

    if total < 1 then
        total = parseCoinsFromPaymentPayload(payment) or 0
    end

    if total < 1 then
        local priceFields = {
            payment.amount,
            payment.price,
            payment.total,
            payment.paid_price,
            payment.price_paid,
        }

        for _, priceField in ipairs(priceFields) do
            local coins = lookupCoinsByPrice(priceField)
            if coins and coins > 0 then
                total = coins
                break
            end
        end
    end

    return math.floor(total)
end

local function debugPaymentMapping(transactionId, payment, amount)
    payment = unwrapTebexPayment(payment)
    local packages = iterPackages(payment or {})
    local packageInfo = {}

    for index, pkg in ipairs(packages) do
        local entry = getPackageEntry(pkg)
        packageInfo[#packageInfo + 1] = ('[%s] id=%s name=%s qty=%s'):format(
            index,
            tostring(entry.id or '?'),
            tostring(entry.name or '?'),
            tostring(entry.quantity or 1)
        )
    end

    print(('[tebexwrapper] /redeem debug %s | amount=%s | status=%s | packages=%s | resolved=%s'):format(
        transactionId,
        tostring(payment and (payment.amount or payment.price or '?')),
        tostring(payment and (payment.status or '?')),
        #packageInfo > 0 and table.concat(packageInfo, ', ') or 'geen',
        tostring(amount)
    ))
end

local function paymentMatchesPlayer(payment, source)
    local cfg = getRedeemConfig()
    if cfg.requireMatchingFivem == false then
        return true
    end

    local playerFivem = getPlayerFivemId(source)
    if not playerFivem then
        return false, 'Je FiveM account kon niet worden gecontroleerd. Log opnieuw in en probeer het nog eens.'
    end

    local payPlayer = payment.player or payment.customer or {}
    local payId = tostring(payPlayer.id or payPlayer.uuid or payPlayer.identifier or payPlayer.ign or '')
    payId = payId:gsub('^fivem:', '')

    if payId == '' or payId == '0' or payId == '{id}' then
        return true
    end

    if payId ~= playerFivem then
        return false, 'Deze Tebex code hoort bij een ander FiveM account.'
    end

    return true
end

local function finishRedeem(source, transactionId, identifier, amount, payment)
    local newCoins = updatePlayerCoins(source, amount, 'add')

    TebexRedeem.markUsed(transactionId, identifier, amount, 'redeem')

    Notify(
        source,
        'Code Ingewisseld',
        ('Je hebt %s coins ontvangen via /redeem! Nieuw saldo: %s'):format(amount, newCoins),
        'fa-solid fa-ticket'
    )

    exports['amrp_announcements']:sendDisplayDonation(
        'NIEUWE DONATIE!',
        'Ondersteuning voor de server',
        GetPlayerName(source),
        ('Heeft zojuist %sx coins ingewisseld via Tebex code!'):format(amount),
        true
    )

    logStoreEvent({
        type = 'tebex_redeem',
        title = '🎟️ Tebex Code Ingewisseld',
        description = ('**Speler:** %s (%s)\n**Code:** `%s`\n**Coins:** %s\n**Nieuw saldo:** %s')
            :format(GetPlayerName(source), identifier, transactionId, amount, newCoins),
        color = 5763719,
        summary = ('%s wisselde Tebex code in voor %s coins'):format(GetPlayerName(source), amount),
        target = {
            name = GetPlayerName(source),
            id = source,
            identifier = identifier,
        },
        amount = amount,
        detail = ('Transactie: %s'):format(transactionId),
    })

    print(('[tebexwrapper] /redeem OK: %s coins -> %s (%s)'):format(amount, GetPlayerName(source), transactionId))
end

local function fetchTebexPayment(transactionId, cb)
    local secret = getTebexSecret()
    if secret == '' then
        cb(false, 'Tebex secret ontbreekt op de server (sv_tebexSecret).')
        return
    end

    local url = ('https://plugin.tebex.io/payments/%s'):format(transactionId)

    PerformHttpRequest(url, function(statusCode, body)
        if statusCode == 404 then
            cb(false, 'Ongeldige Tebex code. Controleer de code uit je e-mail of Tebex betaling.')
            return
        end

        if statusCode ~= 200 or not body or body == '' then
            cb(false, 'Tebex kon niet worden bereikt. Probeer het later opnieuw.')
            return
        end

        local ok, payment = pcall(json.decode, body)
        if not ok or type(payment) ~= 'table' then
            cb(false, 'Kon Tebex betaling niet uitlezen. Neem contact op met staff.')
            return
        end

        cb(true, payment)
    end, 'GET', '', {
        ['X-Tebex-Secret'] = secret,
        ['Accept'] = 'application/json',
    })
end

local function fetchCoinsFromTebexPackages(payment, cb)
    local packages = iterPackages(unwrapTebexPayment(payment) or {})
    if #packages < 1 then
        cb(0)
        return
    end

    loadTebexPackageCache(function()
        local secret = getTebexSecret()
        local index = 1
        local totalCoins = 0

        local function fetchNext()
            if index > #packages then
                cb(totalCoins)
                return
            end

            local entry = getPackageEntry(packages[index])
            local packageId = tonumber(entry.id)
            index = index + 1

            if not packageId then
                fetchNext()
                return
            end

            local cachedCoins = getCoinsFromTebexPackageId(packageId)
            if cachedCoins and cachedCoins > 0 then
                local qty = tonumber(entry.quantity) or 1
                totalCoins = totalCoins + (cachedCoins * qty)
                fetchNext()
                return
            end

            if secret == '' then
                fetchNext()
                return
            end

            local url = ('https://plugin.tebex.io/package/%s'):format(packageId)

            PerformHttpRequest(url, function(statusCode, body)
                if statusCode == 200 and body and body ~= '' then
                    local ok, pkg = pcall(json.decode, body)
                    if ok and type(pkg) == 'table' then
                        tebexPackageCache[packageId] = pkg
                        local coins = getCoinsFromTebexPackageData(pkg) or parseCoinsFromText(body)
                        if coins and coins > 0 then
                            local qty = tonumber(entry.quantity) or 1
                            totalCoins = totalCoins + (coins * qty)
                        end
                    else
                        local coins = parseCoinsFromText(body)
                        if coins and coins > 0 then
                            local qty = tonumber(entry.quantity) or 1
                            totalCoins = totalCoins + (coins * qty)
                        end
                    end
                else
                    print(('[tebexwrapper] Tebex package %s ophalen MISLUKT: HTTP %s'):format(packageId, tostring(statusCode)))
                end

                fetchNext()
            end, 'GET', '', {
                ['X-Tebex-Secret'] = secret,
                ['Accept'] = 'application/json',
            })
        end

        fetchNext()
    end)
end

local function completeRedeemAttempt(source, transactionId, identifier, payment, done)
    local amount = resolveCoinsFromPayment(payment)
    debugPaymentMapping(transactionId, payment, amount)

    if amount >= 1 then
        finishRedeem(source, transactionId, identifier, amount, payment)
        if done then done() end
        return
    end

    fetchCoinsFromTebexPackages(payment, function(packageCoins)
        debugPaymentMapping(transactionId, payment, packageCoins)

        if packageCoins >= 1 then
            finishRedeem(source, transactionId, identifier, packageCoins, payment)
        else
            Notify(source, 'Redeem', 'Deze Tebex aankoop bevat geen coins pakket. Neem contact op met staff.', 'fa-solid fa-circle-question')
            print(('[tebexwrapper] /redeem MISLUKT: geen coin mapping voor %s (zie debug regel hierboven)'):format(transactionId))
        end

        if done then done() end
    end)
end

local function normalizeWebsiteOrderCode(code)
    code = string.upper(string.gsub(tostring(code or ''), '%s+', ''))
    if code == '' then
        return nil
    end
    if not code:find('^ARP%-') then
        return nil
    end
    return code
end

local function getWebsiteRedeemConfig()
    return Config.WebsiteRedeem or {}
end

local function loadWebsiteRedeemPayload(code, cb)
    local resource = GetCurrentResourceName()
    local relative = ('data/website-redeem/%s.json'):format(code)
    local raw = LoadResourceFile(resource, relative)
    if raw and raw ~= '' then
        local ok, data = pcall(json.decode, raw)
        if ok and type(data) == 'table' then
            cb(data, 'file')
            return
        end
    end

    local cfg = getWebsiteRedeemConfig()
    local apiUrl = tostring(cfg.apiUrl or ''):gsub('/+$', '')
    local secret = tostring(cfg.secret or '')

    if cfg.enabled == false or apiUrl == '' or secret == '' then
        cb(nil, nil)
        return
    end

    local url = ('%s/api/redeem/%s?secret=%s'):format(apiUrl, code, secret)

    PerformHttpRequest(url, function(statusCode, body)
        if statusCode ~= 200 or not body or body == '' then
            cb(nil, nil)
            return
        end

        local ok, data = pcall(json.decode, body)
        if ok and type(data) == 'table' and data.ok and data.order then
            cb(data.order, 'api')
            return
        end

        cb(nil, nil)
    end, 'GET')
end

local function markWebsiteRedeemComplete(code, identifier, source)
    TebexRedeem.markUsed(code, identifier, 0, 'website_redeem')

    local cfg = getWebsiteRedeemConfig()
    local apiUrl = tostring(cfg.apiUrl or ''):gsub('/+$', '')
    local secret = tostring(cfg.secret or '')

    if apiUrl ~= '' and secret ~= '' then
        PerformHttpRequest(
            ('%s/api/redeem/%s/complete?secret=%s'):format(apiUrl, code, secret),
            function() end,
            'POST',
            json.encode({
                identifier = identifier,
                playerName = GetPlayerName(source),
            }),
            { ['Content-Type'] = 'application/json' }
        )
    end
end

local function deliverWebsiteRedeemItem(source, item)
    local resource = GetCurrentResourceName()
    local delivered = {}

    if type(item) ~= 'table' then
        return delivered
    end

    local qty = math.max(1, tonumber(item.qty) or 1)
    local itemType = tostring(item.type or '')

    if itemType == 'coins' then
        local amount = math.floor(tonumber(item.coinAmount or item.amount) or 0)
        if amount < 1 then
            return delivered
        end

        for _ = 1, qty do
            local newCoins = updatePlayerCoins(source, amount, 'add')
            delivered[#delivered + 1] = ('%s coins (saldo: %s)'):format(amount, newCoins)
        end

        return delivered
    end

    if itemType == 'pack' then
        local product = exports[resource]:FindStoreProduct(tostring(item.id), 'pack')
        if not product then
            return delivered
        end

        for _ = 1, qty do
            local packDelivered = exports[resource]:DeliverWebsiteProduct(source, product, 1)
            for _, line in ipairs(packDelivered or {}) do
                delivered[#delivered + 1] = line
            end
        end

        return delivered
    end

    local product = exports[resource]:FindStoreProduct(
        tostring(item.id),
        itemType ~= '' and itemType or nil,
        item.amount
    )

    if not product then
        return delivered
    end

    local packDelivered = exports[resource]:DeliverWebsiteProduct(source, product, qty)
    for _, line in ipairs(packDelivered or {}) do
        delivered[#delivered + 1] = line
    end

    return delivered
end

local function finishWebsiteRedeem(source, code, identifier, payload)
    local delivered = {}
    local items = payload.deliverables or payload.items or {}

    for _, item in ipairs(items) do
        local lines = deliverWebsiteRedeemItem(source, item)
        for _, line in ipairs(lines) do
            delivered[#delivered + 1] = line
        end
    end

    if #delivered < 1 then
        Notify(source, 'Redeem', 'Deze bestelling kon niet worden geleverd. Neem contact op met staff.', 'fa-solid fa-circle-xmark')
        print(('[tebexwrapper] /redeem website MISLUKT: geen items geleverd voor %s'):format(code))
        return
    end

    markWebsiteRedeemComplete(code, identifier, source)

    Notify(
        source,
        'Bestelling Opgehaald',
        ('Je webstore bestelling `%s` is geleverd!'):format(code),
        'fa-solid fa-gift'
    )

    exports['amrp_announcements']:sendDisplayDonation(
        'WEBSTORE OPHALEN!',
        'Website bestelling ingewisseld',
        GetPlayerName(source),
        ('Heeft bestelling %s opgehaald via /redeem'):format(code),
        true
    )

    logStoreEvent({
        type = 'website_redeem',
        title = '🌐 Website /redeem',
        description = ('**Speler:** %s (%s)\n**Code:** `%s`\n**Geleverd:**\n- %s')
            :format(GetPlayerName(source), identifier, code, table.concat(delivered, "\n- ")),
        color = 5763719,
        summary = ('%s haalde webstore order %s op'):format(GetPlayerName(source), code),
        target = {
            name = GetPlayerName(source),
            id = source,
            identifier = identifier,
        },
        items = delivered,
        detail = ('Order: %s'):format(code),
    })

    print(('[tebexwrapper] /redeem website OK: %s -> %s'):format(code, GetPlayerName(source)))
end

local function processWebsiteRedeem(source, rawCode)
    local cfg = getWebsiteRedeemConfig()
    if cfg.enabled == false then
        Notify(source, 'Redeem', 'Website codes staan uit.', 'fa-solid fa-ban')
        return
    end

    local code = normalizeWebsiteOrderCode(rawCode)
    if not code then
        Notify(source, 'Redeem', 'Gebruik: /redeem ARP-JOUW-CODE (van de webstore).', 'fa-solid fa-circle-info')
        return
    end

    if redeemInProgress[source] then
        Notify(source, 'Redeem', 'Even geduld, je vorige code wordt nog verwerkt.', 'fa-solid fa-hourglass')
        return
    end

    if TebexRedeem.isUsed(code) then
        Notify(source, 'Redeem', 'Deze bestelcode is al gebruikt.', 'fa-solid fa-lock')
        return
    end

    local identifier = getPlayerIdentifier(source)
    if not identifier then
        Notify(source, 'Redeem', 'Je account kon niet worden gevonden.', 'fa-solid fa-user-slash')
        return
    end

    redeemInProgress[source] = true
    Notify(source, 'Redeem', 'Bestelling wordt opgezocht...', 'fa-solid fa-spinner')

    loadWebsiteRedeemPayload(code, function(payload, sourceType)
        if not payload then
            redeemInProgress[source] = nil
            Notify(
                source,
                'Redeem',
                'Bestelling niet gevonden of nog niet betaald. Wacht tot staff je betaling heeft bevestigd.',
                'fa-solid fa-circle-question'
            )
            return
        end

        local status = string.lower(tostring(payload.status or ''))
        if status ~= '' and status ~= 'betaald' then
            redeemInProgress[source] = nil
            Notify(source, 'Redeem', 'Deze bestelling is nog niet betaald/bevestigd.', 'fa-solid fa-hourglass')
            return
        end

        if cfg.requireMatchingPlayer ~= false and payload.ingameId and payload.ingameId ~= '' then
            local resource = GetCurrentResourceName()
            local targetSource = select(1, exports[resource]:ResolveWebDeliverTarget(payload.ingameId))
            if targetSource and targetSource ~= source then
                redeemInProgress[source] = nil
                Notify(source, 'Redeem', 'Deze code hoort bij een andere speler.', 'fa-solid fa-user-lock')
                return
            end
        end

        finishWebsiteRedeem(source, code, identifier, payload)
        redeemInProgress[source] = nil
    end)
end

local function processRedeem(source, rawCode)
    local websiteCode = normalizeWebsiteOrderCode(rawCode)
    if websiteCode then
        processWebsiteRedeem(source, websiteCode)
        return
    end

    local cfg = getRedeemConfig()
    if cfg.enabled == false then
        Notify(source, 'Redeem', 'Code inwisselen staat momenteel uit.', 'fa-solid fa-ban')
        return
    end

    local transactionId = normalizeTransactionCode(rawCode)
    if not transactionId or not transactionId:find('^tbx%-') then
        Notify(source, 'Redeem', 'Gebruik: /redeem tbx-joucode (staat in je Tebex e-mail).', 'fa-solid fa-circle-info')
        return
    end

    if redeemInProgress[source] then
        Notify(source, 'Redeem', 'Even geduld, je vorige code wordt nog gecontroleerd.', 'fa-solid fa-hourglass')
        return
    end

    if TebexRedeem.isUsed(transactionId) then
        Notify(source, 'Redeem', 'Deze code is al gebruikt. Als je de coins al hebt ontvangen hoef je niets te doen.', 'fa-solid fa-lock')
        return
    end

    local identifier = getPlayerIdentifier(source)
    if not identifier then
        Notify(source, 'Redeem', 'Je account kon niet worden gevonden.', 'fa-solid fa-user-slash')
        return
    end

    redeemInProgress[source] = true
    Notify(source, 'Redeem', 'Code wordt gecontroleerd bij Tebex...', 'fa-solid fa-spinner')

    fetchTebexPayment(transactionId, function(success, paymentOrMessage)
        if not success then
            redeemInProgress[source] = nil
            Notify(source, 'Redeem', paymentOrMessage, 'fa-solid fa-circle-xmark')
            return
        end

        if TebexRedeem.isUsed(transactionId) then
            redeemInProgress[source] = nil
            Notify(source, 'Redeem', 'Deze code is al gebruikt.', 'fa-solid fa-lock')
            return
        end

        local payment = unwrapTebexPayment(paymentOrMessage)
        if not payment then
            redeemInProgress[source] = nil
            Notify(source, 'Redeem', 'Kon Tebex betaling niet uitlezen. Neem contact op met staff.', 'fa-solid fa-circle-xmark')
            return
        end

        local status = getPaymentStatus(payment)

        if status == 'refund' or status == 'chargeback' then
            redeemInProgress[source] = nil
            Notify(source, 'Redeem', 'Deze betaling is terugbetaeld of geannuleerd.', 'fa-solid fa-ban')
            return
        end

        if status ~= '' and status ~= 'complete' and status ~= 'completed' and status ~= 'success' then
            redeemInProgress[source] = nil
            Notify(source, 'Redeem', 'Deze betaling is nog niet voltooid bij Tebex.', 'fa-solid fa-hourglass')
            return
        end

        local matches, matchMessage = paymentMatchesPlayer(payment, source)
        if not matches then
            redeemInProgress[source] = nil
            Notify(source, 'Redeem', matchMessage, 'fa-solid fa-user-lock')
            return
        end

        completeRedeemAttempt(source, transactionId, identifier, payment, function()
            redeemInProgress[source] = nil
        end)
    end)
end

RegisterCommand(getRedeemConfig().command or 'redeem', function(source, args)
    if source == 0 then
        print('[tebexwrapper] /redeem is alleen voor spelers in-game.')
        return
    end

    local code = args[1]
    if not code or code == '' then
        Notify(source, 'Redeem', 'Gebruik: /redeem tbx-joucode', 'fa-solid fa-circle-info')
        return
    end

    processRedeem(source, code)
end, false)

pcall(function()
    TriggerEvent('chat:addSuggestion', '/' .. (getRedeemConfig().command or 'redeem'), 'Wissel Tebex code (tbx-...) of webstore code (ARP-...) in', {
        { name = 'code', help = 'Bijv. tbx-55917126a77243-f8d1cc of ARP-ABCD-EFGH' },
    })
end)
