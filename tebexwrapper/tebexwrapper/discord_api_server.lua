local function isAuthorized(data, headers)
    local cfg = Config.DiscordApi or {}
    if cfg.enabled == false then
        return false, 'Discord API is uitgeschakeld.'
    end

    local secret = tostring(cfg.secret or '')

    if data and data.secret and data.secret == secret and secret ~= '' then
        return true
    end

    local authHeader = headers and (headers['Authorization'] or headers['authorization'])
    if authHeader and authHeader == ('Bearer ' .. secret) then
        return true
    end

    if not secret or secret == '' or secret == 'AMRP_STORE_API_VERANDER_MIJ' then
        return false, 'Discord API secret is niet ingesteld in config.lua.'
    end

    return false, 'Ongeldige API secret.'
end

exports('HandleDiscordCoinsApi', function(data, headers)
    local okAuth, authMessage = isAuthorized(data, headers)
    if not okAuth then
        return { status = 401, body = { success = false, message = authMessage } }
    end

    if type(data) ~= 'table' then
        return { status = 400, body = { success = false, message = 'Ongeldige JSON body.' } }
    end

    local action = tostring(data.action or 'add')
    if action ~= 'add' and action ~= 'remove' and action ~= 'check' then
        return { status = 400, body = { success = false, message = 'Actie moet add, remove of check zijn.' } }
    end

    local adminLabel = ('Discord: %s'):format(data.discordUser or data.discordUserId or 'Onbekend')
    local target = data.target

    if (not target or target == '') and data.discordTargetId then
        local playerSource, identifier, err = StoreAdmin.resolveTargetByDiscord(data.discordTargetId)
        if err then
            return { status = 400, body = { success = false, message = err } }
        end
        target = playerSource or identifier
    end

    if not target or target == '' then
        return { status = 400, body = { success = false, message = 'Geen speler opgegeven (target of discordTargetId).' } }
    end

    if action == 'check' then
        local playerSource, identifier, err = StoreAdmin.resolveTarget(target)
        if err then
            return { status = 400, body = { success = false, message = err } }
        end

        local coins = playerSource and getPlayerCoins(playerSource) or getPlayerCoins(identifier)
        return {
            status = 200,
            body = {
                success = true,
                message = ('Saldo: %s coins'):format(coins),
                coins = coins,
                target = playerSource or identifier,
            },
        }
    end

    local result = PerformAdminCoins(0, target, data.amount, action, adminLabel)
    return {
        status = result.success and 200 or 400,
        body = result,
    }
end)
