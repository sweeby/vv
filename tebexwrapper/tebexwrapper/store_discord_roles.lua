StoreDiscordRoles = StoreDiscordRoles or {}

local function isEnabled()
    local cfg = Config.DiscordRoleGrants
    return cfg == nil or cfg.enabled ~= false
end

function StoreDiscordRoles.resolveRoleId(item)
    if not isEnabled() or type(item) ~= 'table' then
        return nil
    end

    if item.discordRoleId and item.discordRoleId ~= '' then
        return tostring(item.discordRoleId)
    end

    local grants = Config.DiscordRoleGrants or {}
    local productId = item.id and tostring(item.id) or nil

    if productId and grants.byProductId and grants.byProductId[productId] then
        return tostring(grants.byProductId[productId])
    end

    if item.type and productId and grants.byTypeAndId then
        local key = ('%s:%s'):format(item.type, productId)
        if grants.byTypeAndId[key] then
            return tostring(grants.byTypeAndId[key])
        end
    end

    if productId and GetResourceState('amrp_discordperms') == 'started' then
        local ok, roleId = pcall(function()
            return exports['amrp_discordperms']:GetRoleIdByName(productId)
        end)

        if ok and roleId then
            return tostring(roleId)
        end
    end

    return nil
end

function StoreDiscordRoles.grantRole(source, roleId, productLabel)
    if not roleId or GetResourceState('amrp_discordperms') ~= 'started' then
        return false, 'Discord permissies niet beschikbaar.'
    end

    local ok, success, message = pcall(function()
        return exports['amrp_discordperms']:GrantDiscordRole(source, roleId)
    end)

    if not ok then
        print(('[tebexwrapper] Discord rol fout voor %s: %s'):format(GetPlayerName(source) or source, success))
        return false, 'Discord rol kon niet worden toegekend.'
    end

    if success then
        print(('[tebexwrapper] Discord rol %s toegekend aan %s (%s)'):format(
            roleId,
            GetPlayerName(source) or source,
            productLabel or 'store'
        ))

        Notify(source, 'Discord Rol', 'Je Discord rol is automatisch toegekend!', 'fa-brands fa-discord')
        return true, message
    end

    print(('[tebexwrapper] Discord rol mislukt voor %s: %s'):format(GetPlayerName(source) or source, message or '?'))
    return false, message
end

function StoreDiscordRoles.grantForItem(source, item)
    local roleId = StoreDiscordRoles.resolveRoleId(item)
    if not roleId then
        return false
    end

    local label = item.name or item.id or roleId
    return StoreDiscordRoles.grantRole(source, roleId, label)
end

function StoreDiscordRoles.grantForPurchase(source, item)
    if not isEnabled() or type(item) ~= 'table' then
        return
    end

    local grantedRoles = {}

    local function grantOnce(purchaseItem)
        local roleId = StoreDiscordRoles.resolveRoleId(purchaseItem)
        if not roleId or grantedRoles[roleId] then
            return
        end

        grantedRoles[roleId] = true
        StoreDiscordRoles.grantRole(source, roleId, purchaseItem.name or purchaseItem.id)
    end

    grantOnce(item)

    if item.type == 'pack' and item.items then
        for _, packItem in ipairs(item.items) do
            grantOnce(packItem)
        end
    end
end
