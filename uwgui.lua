addon.name    = 'uwgui'
addon.author  = 'nickd'
addon.version = '1.2'
addon.desc    = 'GUI wrapper for the Uberwarp plugin'

require('common')
local data = require('data')
local ui   = require('ui')

ashita.events.register('load', 'uwgui_load', function()
    data.load()
    ui.init(data)
end)

ashita.events.register('unload', 'uwgui_unload', function()
    data.save_settings()
end)

ashita.events.register('d3d_present', 'uwgui_render', function()
    ui.render()
end)

ashita.events.register('command', 'uwgui_command', function(e)
    local args = e.command:args()
    if #args == 0 or not args[1]:any('/uwg', '/uwgui') then
        return
    end
    e.blocked = true
    ui.is_open[1] = not ui.is_open[1]
end)
