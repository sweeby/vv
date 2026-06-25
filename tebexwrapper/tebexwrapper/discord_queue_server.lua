local RESOURCE_NAME = GetCurrentResourceName()

local function getApiBasePath()
    local resourcePath = GetResourcePath(RESOURCE_NAME) or ''
    resourcePath = resourcePath:gsub('\\', '/'):gsub('/+$', '')
    return resourcePath .. '/data/discord-api'
end

local IN_DIR
local OUT_DIR

local function ensureDirs()
    IN_DIR = getApiBasePath() .. '/in'
    OUT_DIR = getApiBasePath() .. '/out'

    os.execute(('mkdir "%s" 2>nul'):format(IN_DIR:gsub('/', '\\')))
    os.execute(('mkdir "%s" 2>nul'):format(OUT_DIR:gsub('/', '\\')))
end

local function readDiskFile(filePath)
    local file = io.open(filePath, 'rb')
    if not file then
        return nil
    end

    local content = file:read('*a')
    file:close()
    return content
end

local function writeDiskFile(filePath, content)
    local file = io.open(filePath, 'wb')
    if not file then
        return false
    end

    file:write(content)
    file:close()
    return true
end

local function deleteDiskFile(filePath)
    os.remove(filePath)
end

local function listIncomingFiles()
    local files = {}
    local handle = io.popen(('dir /b "%s" 2>nul'):format(IN_DIR:gsub('/', '\\')))

    if not handle then
        return files
    end

    for fileName in handle:lines() do
        if fileName:match('%.json$') then
            files[#files + 1] = fileName
        end
    end

    handle:close()
    return files
end

local function processRequestFile(fileName)
    local inPath = IN_DIR .. '/' .. fileName
    local outPath = OUT_DIR .. '/' .. fileName
    local raw = readDiskFile(inPath)

    if not raw or raw == '' then
        deleteDiskFile(inPath)
        return
    end

    local ok, payload = pcall(json.decode, raw)
    if not ok or type(payload) ~= 'table' then
        writeDiskFile(outPath, json.encode({
            success = false,
            message = 'Ongeldige request JSON.',
        }))
        deleteDiskFile(inPath)
        return
    end

    local headers = {
        Authorization = 'Bearer ' .. tostring((Config.DiscordApi and Config.DiscordApi.secret) or ''),
    }

    local okApi, apiResult = pcall(function()
        return exports[RESOURCE_NAME]:HandleDiscordCoinsApi(payload, headers)
    end)

    if not okApi or type(apiResult) ~= 'table' then
        writeDiskFile(outPath, json.encode({
            success = false,
            message = 'Store API fout.',
        }))
        deleteDiskFile(inPath)
        return
    end

    writeDiskFile(outPath, json.encode(apiResult.body or {
        success = false,
        message = 'Onbekende API response.',
    }))
    deleteDiskFile(inPath)
end

ensureDirs()

CreateThread(function()
    while true do
        for _, fileName in ipairs(listIncomingFiles()) do
            processRequestFile(fileName)
        end

        Wait(300)
    end
end)

print(('[tebexwrapper] Discord file queue actief in %s'):format(getApiBasePath()))
