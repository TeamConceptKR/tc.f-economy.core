fx_version 'cerulean'
game 'gta5'
name 'tc.f-economy.core'
description 'Lightweight account-based economy core.'
version '0.1.0'

lua54 'yes'

dependency 'tc.d-core.systemframework'
dependency 'tc.d-core.developmentkits'

dependencies { 'tc.d-database.ext-oxmysql' }

server_script "@tc.d-database.ext-oxmysql/lib/MySQL.lua"

shared_scripts { 'shared/**.lua' }
server_scripts { 'server/**.lua' }
