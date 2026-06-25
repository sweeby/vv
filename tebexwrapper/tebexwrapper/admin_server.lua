StoreAdmin = StoreAdmin or {}

local overrides = { products = {}, categories = {} }

local function loadOverrides()
    local raw = LoadResourceFile(GetCurrentResourceName(), 'data/admin-overrides.json')
    if not raw or raw == '' then
        overrides = { products = {}, categories = {} }
        return
    end

    local ok, decoded = pcall(json.decode, raw)
    if not ok or type(decoded) ~= 'table' then
        overrides = { products = {}, categories = {} }
        return
    end

    overrides = decoded
    overrides.products = overrides.products or {}
    overrides.categories = overrides.categories or {}
end

local VALID_THEMES = {
    default = true,
    christmas = true,
    summer = true,
}

local function saveOverrides()
    SaveResourceFile(
        GetCurrentResourceName(),
        'data/admin-overrides.json',
        json.encode(overrides),
        -1
    )
end

local function clampPercent(value)
    return math.min(100, math.max(0, math.floor(tonumber(value) or 0)))
end

function StoreAdmin.getThemeConfig()
    local base = Config.Theme or {}
    local saved = overrides.theme or {}

    local available = {}
    local sourceAvailable = saved.available or base.available or { 'default', 'christmas', 'summer' }

    for _, themeName in ipairs(sourceAvailable) do
        themeName = tostring(themeName)
        if VALID_THEMES[themeName] then
            available[#available + 1] = themeName
        end
    end

    if #available == 0 then
        available = { 'default', 'christmas', 'summer' }
    end

    local defaultTheme = tostring(saved.default or base.default or available[1] or 'default')
    if not VALID_THEMES[defaultTheme] then
        defaultTheme = available[1]
    end

    local defaultAllowed = false
    for _, themeName in ipairs(available) do
        if themeName == defaultTheme then
            defaultAllowed = true
            break
        end
    end

    if not defaultAllowed then
        defaultTheme = available[1]
    end

    return {
        default = defaultTheme,
        allowPlayerSwitch = false,
        available = available,
        updatedBy = saved.updatedBy,
        updatedAt = saved.updatedAt,
    }
end

function StoreAdmin.saveThemeConfig(data, adminName)
    if type(data) ~= 'table' then
        return false, 'Ongeldige thema data.'
    end

    local available = {}
    if type(data.available) == 'table' then
        for _, themeName in ipairs(data.available) do
            themeName = tostring(themeName)
            if VALID_THEMES[themeName] then
                available[#available + 1] = themeName
            end
        end
    end

    if #available == 0 then
        return false, 'Selecteer minimaal één thema.'
    end

    local defaultTheme = tostring(data.default or available[1])
    if not VALID_THEMES[defaultTheme] then
        return false, 'Ongeldig standaard thema.'
    end

    local defaultAllowed = false
    for _, themeName in ipairs(available) do
        if themeName == defaultTheme then
            defaultAllowed = true
            break
        end
    end

    if not defaultAllowed then
        return false, 'Standaard thema moet beschikbaar zijn.'
    end

    overrides.theme = {
        default = defaultTheme,
        allowPlayerSwitch = false,
        available = available,
        updatedBy = adminName,
        updatedAt = os.date('%Y-%m-%d %H:%M:%S'),
    }

    saveOverrides()
    return true
end

function StoreAdmin.getGlobalDiscount()
    local base = Config.GlobalDiscount or {}
    local saved = overrides.discount or {}

    return {
        enabled = saved.enabled == true,
        percent = clampPercent(saved.percent ~= nil and saved.percent or base.percent or 0),
        bannerText = tostring(saved.bannerText or base.bannerText or 'SPECIALE AANBIEDING'),
        updatedBy = saved.updatedBy,
        updatedAt = saved.updatedAt,
    }
end

function StoreAdmin.saveGlobalDiscount(data, adminName)
    if type(data) ~= 'table' then
        return false, 'Ongeldige korting data.'
    end

    overrides.discount = {
        enabled = data.enabled == true,
        percent = clampPercent(data.percent),
        bannerText = tostring(data.bannerText or 'SPECIALE AANBIEDING'),
        updatedBy = adminName,
        updatedAt = os.date('%Y-%m-%d %H:%M:%S'),
    }

    saveOverrides()
    return true
end

local function getAdminConfig()
    return Config.Admin or {}
end

function StoreAdmin.HasAccess(source)
    local cfg = getAdminConfig()
    if cfg.enabled == false then
        return false
    end

    if source == 0 then
        return true
    end

    local resource = cfg.discordResource or 'amrp_discordperms'
    local role = string.lower(cfg.discordRole or 'storeadmin')

    if GetResourceState(resource) ~= 'started' then
        return false
    end

    local ok, hasRole = pcall(function()
        return exports[resource]:HasRole(source, role)
    end)

    return ok and hasRole == true
end

function StoreAdmin.getProductPrice(productId, defaultPrice)
    local entry = overrides.products[productId]
    if entry and entry.price then
        return tonumber(entry.price) or defaultPrice
    end
    return defaultPrice
end

function StoreAdmin.getProductDiscountPercent(productId)
    local entry = overrides.products[productId]
    if entry and entry.discountPercent ~= nil then
        return clampPercent(entry.discountPercent)
    end

    local global = StoreAdmin.getGlobalDiscount()
    if global.enabled then
        return clampPercent(global.percent)
    end

    return 0
end

function StoreAdmin.getProductFinalPrice(productId, defaultPrice)
    local listPrice = StoreAdmin.getProductPrice(productId, defaultPrice)
    local discount = StoreAdmin.getProductDiscountPercent(productId)

    if discount > 0 then
        return math.max(0, math.floor(listPrice * (1 - discount / 100)))
    end

    return listPrice
end

function StoreAdmin.isCategoryHidden(categoryKey)
    local entry = overrides.categories and overrides.categories[categoryKey]
    return entry ~= nil and entry.hidden == true
end

function StoreAdmin.getAllCategories()
    local categories = {}

    for categoryKey, category in pairs(Config.StoreData.categories or {}) do
        local entry = overrides.categories and overrides.categories[categoryKey] or {}
        local productCount = 0

        if category.products then
            productCount = #category.products
        end

        categories[#categories + 1] = {
            id = categoryKey,
            title = category.title or categoryKey,
            hidden = entry.hidden == true,
            productCount = productCount,
            updatedBy = entry.updatedBy,
            updatedAt = entry.updatedAt,
        }
    end

    table.sort(categories, function(a, b)
        return tostring(a.title) < tostring(b.title)
    end)

    return categories
end

function StoreAdmin.saveCategoriesVisibility(categoriesData, adminName)
    if type(categoriesData) ~= 'table' then
        return false, 'Ongeldige categorie data.'
    end

    overrides.categories = overrides.categories or {}
    local updated = 0

    for categoryKey, settings in pairs(categoriesData) do
        if Config.StoreData.categories[categoryKey] and type(settings) == 'table' then
            overrides.categories[categoryKey] = {
                hidden = settings.hidden == true,
                updatedBy = adminName,
                updatedAt = os.date('%Y-%m-%d %H:%M:%S'),
            }
            updated = updated + 1
        end
    end

    if updated == 0 then
        return false, 'Geen geldige categorieën om op te slaan.'
    end

    saveOverrides()
    return true
end

function StoreAdmin.getPublicConfig()
    local publicConfig = {
        Webhook = Config.Webhook,
        StoreData = {
            categories = {},
        },
        DiscountCodes = Config.DiscountCodes,
        Cheat = Config.Cheat,
        Admin = nil,
        Theme = StoreAdmin.getThemeConfig(),
        GlobalDiscount = StoreAdmin.getGlobalDiscount(),
    }

    for categoryKey, category in pairs(Config.StoreData.categories or {}) do
        if StoreAdmin.isCategoryHidden(categoryKey) then
            goto continue_category
        end

        publicConfig.StoreData.categories[categoryKey] = {
            title = category.title,
            description = category.description,
            icon = category.icon,
            products = {},
        }

        for _, product in pairs(category.products or {}) do
            local copy = {}
            for key, value in pairs(product) do
                copy[key] = value
            end

            local listPrice = StoreAdmin.getProductPrice(product.id, product.price)
            local discountPercent = StoreAdmin.getProductDiscountPercent(product.id)

            copy.originalPrice = listPrice
            copy.discountPercent = discountPercent
            copy.price = StoreAdmin.getProductFinalPrice(product.id, product.price)

            table.insert(publicConfig.StoreData.categories[categoryKey].products, copy)
        end

        ::continue_category::
    end

    return publicConfig
end

function StoreAdmin.getAllProducts()
    local products = {}

    for categoryKey, category in pairs(Config.StoreData.categories or {}) do
        for _, product in pairs(category.products or {}) do
            local entry = overrides.products[product.id] or {}
            local listPrice = StoreAdmin.getProductPrice(product.id, product.price)
            local discountPercent = StoreAdmin.getProductDiscountPercent(product.id)

            products[#products + 1] = {
                category = categoryKey,
                id = product.id,
                name = product.name,
                type = product.type,
                price = listPrice,
                finalPrice = StoreAdmin.getProductFinalPrice(product.id, product.price),
                basePrice = product.price,
                discountPercent = entry.discountPercent,
            }
        end
    end

    table.sort(products, function(a, b)
        return tostring(a.name) < tostring(b.name)
    end)

    return products
end

function StoreAdmin.resolveTarget(target)
    if not target or target == '' then
        return nil, nil, 'Geen speler ID of identifier opgegeven.'
    end

    local ESX = exports['es_extended']:getSharedObject()
    local xPlayer
    local asNumber = tonumber(target)

    if asNumber then
        xPlayer = ESX.GetPlayerFromId(asNumber)
        if xPlayer then
            local license = GetPlayerIdentifierByType(tostring(xPlayer.source), 'license')
            return xPlayer.source, license or xPlayer.identifier, nil
        end
    end

    local identifier = tostring(target)
    if not identifier:find(':') then
        identifier = 'license:' .. identifier
    end

    xPlayer = ESX.GetPlayerFromIdentifier(identifier)
    if xPlayer then
        local license = GetPlayerIdentifierByType(tostring(xPlayer.source), 'license')
        return xPlayer.source, license or xPlayer.identifier, nil
    end

    return nil, identifier, nil
end

function StoreAdmin.resolveTargetByDiscord(discordId)
    if not discordId or discordId == '' then
        return nil, nil, 'Geen Discord ID opgegeven.'
    end

    discordId = tostring(discordId):gsub('discord:', '')

    for _, playerId in ipairs(GetPlayers()) do
        local source = tonumber(playerId)
        local playerDiscord = GetPlayerIdentifierByType(tostring(source), 'discord')

        if playerDiscord and playerDiscord:gsub('discord:', '') == discordId then
            return StoreAdmin.resolveTarget(source)
        end
    end

    return nil, nil, 'Speler met dit Discord account is niet online. Gebruik server ID of license.'
end

function StoreAdmin.saveProductOverride(productId, data, adminName)
    overrides.products[productId] = overrides.products[productId] or {}

    if data.price ~= nil then
        overrides.products[productId].price = math.floor(tonumber(data.price) or 0)
    end

    if data.discountPercent ~= nil and data.discountPercent ~= '' then
        overrides.products[productId].discountPercent = clampPercent(data.discountPercent)
    elseif data.clearDiscount then
        overrides.products[productId].discountPercent = nil
    end

    overrides.products[productId].updatedBy = adminName
    overrides.products[productId].updatedAt = os.date('%Y-%m-%d %H:%M:%S')

    saveOverrides()
end

function StoreAdmin.saveProductPrice(productId, price, adminName)
    StoreAdmin.saveProductOverride(productId, { price = price }, adminName)
end

function StoreAdmin.reloadOverrides()
    loadOverrides()
end

AddEventHandler('onResourceStart', function(resourceName)
    if resourceName == GetCurrentResourceName() then
        loadOverrides()
    end
end)

loadOverrides()
