fx_version 'adamant'
game 'gta5'
data_file 'DLC_ITYP_REQUEST' 'gfx_leaderboard.ytyp'
this_is_a_map 'yes'
client_scripts {
    'config.lua',
    "client/client_open.lua",
    "client/client.lua"
}

server_scripts {
    'config.lua',
    'server/server_open.lua',
    'server/server.lua'
}

ui_page "html/index.html"

files {
    "html/**/*",
}

lua54 "yes"

escrow_ignore {
    "config.lua",
    "client/client_open.lua",
    'server/server_open.lua',
    "client/client.lua",
    'server/server.lua',
    'stream/*',
}