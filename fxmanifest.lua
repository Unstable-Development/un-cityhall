fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'Unstable Development'
description 'Un-Cityhall - Direct Job Assignment System with Multi-Job Support'
version '1.0.0'

shared_scripts {
    '@ox_lib/init.lua',
    'config.lua'
}

client_scripts {
    'client/main.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/main.lua'
}

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/style.css',
    'html/script.js'
}

dependencies {
    'qb-core',
    'ox_lib',
    'slrn_qbmultijob'
}
