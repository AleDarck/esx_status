fx_version 'adamant'

game 'gta5'

description 'Handles the overall status system for Hunger, Thrist and others'

version '1.2.0'
legacyversion '1.11.2'

lua54 'yes'

shared_script '@es_extended/imports.lua'

shared_scripts {
	'config.lua'
}

server_scripts {
	'@oxmysql/lib/MySQL.lua',
	'server/main.lua'
}

client_scripts {
	'client/classes/status.lua',
	'client/main.lua',
	
	-- Status definitions
	'client/status/hunger.lua',
	'client/status/thirst.lua',
	'client/status/pee.lua',
	'client/status/defecate.lua',
	'client/status/stress.lua'
}

ui_page 'html/ui.html'

files {
	'html/ui.html',
	'html/css/app.css',
	'html/scripts/app.js'
}

dependency 'es_extended'