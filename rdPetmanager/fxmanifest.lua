fx_version 'cerulean'
game 'gta5'

author 'RD - JIM'
description 'Rd Pet Manager'
version '1.2'

client_script 'client.lua'

server_scripts {
    '@mysql-async/lib/MySQL.lua',
    'server.lua'
}

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/style.css',
    'html/script.js',
    'html/images/*.png',
    'html/images/*.gif',
    'html/images/animals/*.png',
    'html/images/animals/*.gif',
    'html/images/videos/petsystem.mp4'
}
