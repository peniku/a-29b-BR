local DbOption  = require('Options.DbOption')
local i18n		= require('i18n')
local oms       = require('optionsModsScripts')

local _ = i18n.ptranslate


return {
	frontFlirFromRear		= DbOption.new():setValue(0):combo({DbOption.Item(_('Off (More FPS)')):Value(0),
																DbOption.Item(_('ON')):Value(1),}),
	aiHelper				= DbOption.new():setValue(false):checkbox(),
    CPLocalList				= oms.getCPLocalList("Cockpit_A29B"),	
}
