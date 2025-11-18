fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'auto-generated'
description 'Racing Tablet - Street racing system for ox_core'
version '1.0.0'

shared_scripts {
    '@ox_lib/init.lua',
    'config.lua'
}

client_scripts {
    'client/main.lua',
    'client/racing.lua',
    'client/tracks.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/main.lua',
    'server/racing.lua',
    'server/tracks.lua'
}

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/style.css',
    'html/script.js'
}
