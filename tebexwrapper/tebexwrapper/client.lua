ESX = exports["es_extended"]:getSharedObject()

local isWrapperOpen = false
local coins = 0

local Config = lib.callback.await('matrix-tebexwrapper:request:config', false)

local function refreshLocalCoins()
    local amount = tonumber(lib.callback.await('matrix-tebexwrapper:request:coins', false))
    if amount ~= nil then
        coins = amount
    end
    return coins
end

local function pushCoinsToNui()
    SendNUIMessage({
        action = 'updateCoins',
        coins = coins,
    })
end

function getPlayerMugshot()
    local playerPed = PlayerPedId()
    local mugshotHandle = RegisterPedheadshot(playerPed)
    
    while not IsPedheadshotReady(mugshotHandle) or not IsPedheadshotValid(mugshotHandle) do
        Wait(100)
    end
    
    local mugshotURL = GetPedheadshotTxdString(mugshotHandle)
    UnregisterPedheadshot(mugshotHandle)
    
    return mugshotURL
end

lib.callback.register('matrix-tebexwrapper:client:update:coins', function(amount)
    coins = tonumber(amount) or 0
    if isWrapperOpen then
        pushCoinsToNui()
    end
end)

RegisterCommand('store', function()
    local avatarURL = getPlayerMugshot()
    local account = lib.callback.await('matrix-tebexwrapper:request:account', false) or {}
    coins = tonumber(account.coins) or refreshLocalCoins() or 0

    SetNuiFocus(true, true)

    local isAdmin = lib.callback.await('matrix-tebexwrapper:admin:hasAccess', false) == true
    local adminProducts = nil

    if isAdmin then
        local productData = lib.callback.await('matrix-tebexwrapper:admin:getProducts', false)
        if productData and productData.success then
            adminProducts = productData.products
        end
    end

    local liveConfig = lib.callback.await('matrix-tebexwrapper:request:config', false) or Config
    
    SendNUIMessage({ 
        action = "open", 
        coins = coins,
        account = account,
        avatar = avatarURL,
        storeData = liveConfig.StoreData or Config.StoreData,
        discountCodes = liveConfig.DiscountCodes or Config.DiscountCodes,
        name = account.name or lib.callback.await('matrix-tebexwrapper:request:name', false),
        isAdmin = isAdmin,
        adminProducts = adminProducts,
        theme = liveConfig.Theme or Config.Theme,
        globalDiscount = liveConfig.GlobalDiscount,
    }) 
    
    Config.Theme = liveConfig.Theme or Config.Theme
    Config.GlobalDiscount = liveConfig.GlobalDiscount or Config.GlobalDiscount
    isWrapperOpen = true
end)

RegisterNetEvent('matrix-tebexwrapper:client:storeRefresh', function(payload)
    if type(payload) ~= 'table' then return end

    if payload.storeData then
        Config.StoreData = payload.storeData
    end
    if payload.globalDiscount then
        Config.GlobalDiscount = payload.globalDiscount
    end
    if payload.theme then
        Config.Theme = payload.theme
    end

    if isWrapperOpen then
        local nuiPayload = {
            action = 'storeRefresh',
            globalDiscount = payload.globalDiscount,
            theme = payload.theme,
            reloadCategories = payload.reloadCategories,
        }

        if payload.storeData then
            nuiPayload.storeData = payload.storeData
        elseif payload.reloadCategories or (payload.globalDiscount and not payload.storeData) then
            local liveConfig = lib.callback.await('matrix-tebexwrapper:request:config', false)
            if liveConfig and liveConfig.StoreData then
                Config.StoreData = liveConfig.StoreData
                nuiPayload.storeData = liveConfig.StoreData
            end
        end

        SendNUIMessage(nuiPayload)
    end
end)

RegisterNetEvent('matrix-tebexwrapper:client:themeUpdated', function(theme)
    if type(theme) ~= 'table' then return end
    Config.Theme = theme
    if isWrapperOpen then
        SendNUIMessage({
            action = 'updateTheme',
            theme = theme,
        })
    end
end)

RegisterNUICallback("close", function()
    SetNuiFocus(false, false)
    SendNUIMessage({ action = "close" })
    isWrapperOpen = false
end)

RegisterNUICallback("checkoutCart", function(data, cb)
    if coins < 1 then
        SetNuiFocus(false, false)
        SendNUIMessage({ action = "close" })
        isWrapperOpen = false

        ESX.ShowNotification('Je hebt niet genoeg coins!', 'error') 
        return 
    end
    
    if data.total > coins then
        SetNuiFocus(false, false)
        SendNUIMessage({ action = "close" })
        isWrapperOpen = false

        ESX.ShowNotification('Je hebt niet genoeg coins!', 'error') 
        return
    end

    SetNuiFocus(false, false)
    SendNUIMessage({ action = "close" })
    isWrapperOpen = false

    lib.callback.await('matrix-tebexwrapper:process:cart', false, data)
    refreshLocalCoins()
    if isWrapperOpen then
        pushCoinsToNui()
    end
    cb('success')
end)

RegisterNUICallback("testDriveVehicle", function(data, cb)
    exports['tebex_testrit']:testDriveVehicle(data.productSpawn, data.productName)
    
    SetNuiFocus(false, false)
    SendNUIMessage({ action = "close" })
    isWrapperOpen = false

    cb('success')
end)

RegisterNUICallback("openCrate", function(data, cb)
    if coins < data.price then
        ESX.ShowNotification('Je hebt niet genoeg coins!', 'error') 
        cb({success = false, message = 'Not enough coins'})
        return 
    end

    local result = lib.callback.await('matrix-tebexwrapper:open:crate', false, data)
    
    if result.success then
        coins = math.max(0, coins - data.price)
        if isWrapperOpen then
            pushCoinsToNui()
        end
    end
    
    cb(result)
end)

RegisterNUICallback('adminGiveCoins', function(data, cb)
    local result = lib.callback.await('matrix-tebexwrapper:admin:giveCoins', false, data) or { success = false }
    if result.success then
        refreshLocalCoins()
        if isWrapperOpen then
            pushCoinsToNui()
        end
    end
    cb(result)
end)

RegisterNUICallback('adminRemoveCoins', function(data, cb)
    local result = lib.callback.await('matrix-tebexwrapper:admin:removeCoins', false, data) or { success = false }
    if result.success then
        refreshLocalCoins()
        if isWrapperOpen then
            pushCoinsToNui()
        end
    end
    cb(result)
end)

RegisterNUICallback('adminGiveProduct', function(data, cb)
    cb(lib.callback.await('matrix-tebexwrapper:admin:giveProduct', false, data) or { success = false })
end)

RegisterNUICallback('adminGetHistory', function(_, cb)
    cb(lib.callback.await('matrix-tebexwrapper:admin:getHistory', false) or { success = false })
end)

RegisterNUICallback('adminGetUsers', function(data, cb)
    cb(lib.callback.await('matrix-tebexwrapper:admin:getUsers', false, data) or { success = false })
end)

RegisterNUICallback('adminGetTheme', function(_, cb)
    cb(lib.callback.await('matrix-tebexwrapper:admin:getTheme', false) or { success = false })
end)

RegisterNUICallback('adminUpdateTheme', function(data, cb)
    cb(lib.callback.await('matrix-tebexwrapper:admin:updateTheme', false, data) or { success = false })
end)

RegisterNUICallback('adminGetDiscount', function(_, cb)
    cb(lib.callback.await('matrix-tebexwrapper:admin:getDiscount', false) or { success = false })
end)

RegisterNUICallback('adminUpdateDiscount', function(data, cb)
    local result = lib.callback.await('matrix-tebexwrapper:admin:updateDiscount', false, data) or { success = false }
    if result.success then
        local discount = result.globalDiscount or result.discount
        if discount then
            Config.GlobalDiscount = discount
            result.globalDiscount = discount
        end
    end
    cb(result)
end)

RegisterNUICallback('adminGetCategories', function(_, cb)
    cb(lib.callback.await('matrix-tebexwrapper:admin:getCategories', false) or { success = false })
end)

RegisterNUICallback('adminUpdateCategories', function(data, cb)
    local result = lib.callback.await('matrix-tebexwrapper:admin:updateCategories', false, data) or { success = false }
    if result.success then
        local liveConfig = lib.callback.await('matrix-tebexwrapper:request:config', false)
        if liveConfig and liveConfig.StoreData then
            Config.StoreData = liveConfig.StoreData
            result.storeData = liveConfig.StoreData
        end
    end
    cb(result)
end)

RegisterNUICallback('adminUpdateProductPrice', function(data, cb)
    local result = lib.callback.await('matrix-tebexwrapper:admin:updateProductPrice', false, data)
    if result and result.success and result.storeData then
        Config.StoreData = result.storeData
        SendNUIMessage({
            action = 'storeRefresh',
            storeData = result.storeData,
            globalDiscount = result.globalDiscount,
            adminProducts = result.products,
        })
    end
    cb(result or { success = false })
end)

RegisterNUICallback("spinWheel", function(data, cb)
    if coins < data.price then
        ESX.ShowNotification('Je hebt niet genoeg coins!', 'error') 
        cb({success = false, message = 'Not enough coins'})
        return 
    end

    local result = lib.callback.await('matrix-tebexwrapper:spin:wheel', false, data)
    
    if result.success then
        coins = math.max(0, coins - data.price)
        if isWrapperOpen then
            pushCoinsToNui()
        end
    end
    
    cb(result)
end)

CreateThread(function()
    Wait(2000)
    refreshLocalCoins()
end)