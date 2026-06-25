StoreLogs = StoreLogs or {}

local history = {}
local MAX_LOGS = 250

local function loadHistory()
    local raw = LoadResourceFile(GetCurrentResourceName(), 'data/store-history.json')
    if not raw or raw == '' then
        history = {}
        return
    end

    local ok, decoded = pcall(json.decode, raw)
    if not ok or type(decoded) ~= 'table' then
        history = {}
        return
    end

    history = decoded
end

local function saveHistory()
    SaveResourceFile(
        GetCurrentResourceName(),
        'data/store-history.json',
        json.encode(history),
        -1
    )
end

function StoreLogs.append(entry)
    entry.id = entry.id or ('%s-%s'):format(os.time(), math.random(1000, 9999))
    entry.timestamp = entry.timestamp or os.date('%Y-%m-%d %H:%M:%S')

    table.insert(history, 1, entry)

    local maxEntries = (Config.Logs and Config.Logs.maxEntries) or MAX_LOGS
    while #history > maxEntries do
        table.remove(history)
    end

    saveHistory()
end

function StoreLogs.getHistory(limit)
    limit = limit or 100
    local result = {}

    for i = 1, math.min(limit, #history) do
        result[#result + 1] = history[i]
    end

    return result
end

function sendToDiscord(title, description, color)
    local webhook = Config.Webhook
    if not webhook or webhook == '' then
        return
    end

    local embed = {{
        ['title'] = title,
        ['description'] = description,
        ['color'] = color or 3447003,
        ['footer'] = { ['text'] = 'Amsterdam RP Store • ' .. os.date('%Y-%m-%d %H:%M:%S') },
    }}

    PerformHttpRequest(webhook, function() end, 'POST',
        json.encode({
            username = (Config.Logs and Config.Logs.discordName) or 'Amsterdam RP Store',
            avatar_url = (Config.Logs and Config.Logs.avatarUrl) or nil,
            embeds = embed,
        }),
        { ['Content-Type'] = 'application/json' }
    )
end

---@param entry table { type, title, description?, color?, summary?, actor?, target?, amount?, product?, items?, detail? }
function logStoreEvent(entry)
    if not entry or not entry.type or not entry.title then
        return
    end

    StoreLogs.append({
        type = entry.type,
        title = entry.title,
        summary = entry.summary or entry.description,
        actor = entry.actor,
        target = entry.target,
        amount = entry.amount,
        product = entry.product,
        items = entry.items,
        detail = entry.detail,
    })

    if entry.discord ~= false and entry.description then
        sendToDiscord(entry.title, entry.description, entry.color)
    end
end

AddEventHandler('onResourceStart', function(resourceName)
    if resourceName == GetCurrentResourceName() then
        loadHistory()
    end
end)

loadHistory()
