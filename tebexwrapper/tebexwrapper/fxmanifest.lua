server_script '@ElectronAC/src/include/server.lua'
client_script '@ElectronAC/src/include/client.lua'
fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'Aspect'
description '[MATRIX] Tebex Wrapper'

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/assets/categories/wapens.png',
    'data/admin-overrides.json',
    'data/store-history.json',
}

dependencies {
    'ox_lib',
    'es_extended',
    'oxmysql',
    'amrp_discordperms',
}

shared_scripts {
    '@ox_lib/init.lua',
    '@es_extended/imports.lua',
}

client_script {'client.lua'}

server_scripts {
    'config.lua',
    'admin_server.lua',
    'logs_server.lua',
    'store_discord_roles.lua',
    'server.lua',
    'redeem_server.lua',
    'discord_api_server.lua',
    'discord_queue_server.lua',
    '@oxmysql/lib/MySQL.lua',
}
