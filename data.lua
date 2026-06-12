local data = {}

-- Active categories on CatsEyeXI (Waypoints, Abyssea Warp, Proto-Waypoint, Abyssea Conflux removed)
local CATEGORIES = {
    { label = 'Home Points',     cmd = 'hp', file = 'homepoint.xml'     },
    { label = 'Survival Guides', cmd = 'sg', file = 'survivalguide.xml' },
    { label = 'Unity Warp',      cmd = 'uc', file = 'unitywarp.xml'     },
    { label = 'Eschan Portal',   cmd = 'ep', file = 'eschanportal.xml'  },
    { label = 'Runic Portal',    cmd = 'rp', file = 'runicportal.xml'   },
}

-- Verified aliases from homepoint.xml and survivalguide.xml
local VNM_ENTRIES = {
    -- Tier 1
    { alias='Valkurm Dunes',              cmd='sg', tier='Tier 1 (Lv.10-19)' },
    { alias='East Ronfaure [S]',           cmd='sg', tier='Tier 1 (Lv.10-19)' },
    { alias='Buburimu Peninsula',          cmd='sg', tier='Tier 1 (Lv.10-19)' },
    { alias='North Gustaberg [S]',         cmd='sg', tier='Tier 1 (Lv.10-19)' },
    { alias='Meriphataud Mountains',       cmd='sg', tier='Tier 1 (Lv.10-19)' },
    { alias='West Sarutabaruta [S]',       cmd='sg', tier='Tier 1 (Lv.10-19)' },
    { alias='Maze of Shakhrami',           cmd='sg', tier='Tier 1 (Lv.10-19)' },
    { alias='Jugner Forest',               cmd='sg', tier='Tier 1 (Lv.10-19)' },
    { alias='Pashhow Marshlands',          cmd='sg', tier='Tier 1 (Lv.10-19)' },
    -- Tier 2
    { alias='Korroloka Tunnel',            cmd='sg', tier='Tier 2 (Lv.20-29)' },
    { alias='Wajaom Woodlands',            cmd='sg', tier='Tier 2 (Lv.20-29)' },
    { alias='Batallia Downs',              cmd='sg', tier='Tier 2 (Lv.20-29)' },
    { alias='Bhaflau Thickets',            cmd='sg', tier='Tier 2 (Lv.20-29)' },
    { alias='Rolanberry Fields',           cmd='sg', tier='Tier 2 (Lv.20-29)' },
    { alias='Sauromugue Champaign',        cmd='sg', tier='Tier 2 (Lv.20-29)' },
    { alias='Qufim Island',                cmd='sg', tier='Tier 2 (Lv.20-29)' },
    { alias='Yuhtunga Jungle',             cmd='sg', tier='Tier 2 (Lv.20-29)' },
    -- Tier 3
    { alias='Yhoator Jungle',              cmd='sg', tier='Tier 3 (Lv.30-39)' },
    { alias='Grauberg [S]',               cmd='sg', tier='Tier 3 (Lv.30-39)' },
    { alias='Sea Serpent Grotto',          cmd='sg', tier='Tier 3 (Lv.30-39)' },
    { alias='Vunkerl Inlet [S]',           cmd='sg', tier='Tier 3 (Lv.30-39)' },
    { alias="The Sanctuary of Zi'Tah",    cmd='sg', tier='Tier 3 (Lv.30-39)' },
    { alias='Fort Karugo-Narugo [S]',      cmd='sg', tier='Tier 3 (Lv.30-39)' },
    { alias='Eastern Altepa Desert',       cmd='sg', tier='Tier 3 (Lv.30-39)' },
    { alias='Garlaige Citadel',            cmd='sg', tier='Tier 3 (Lv.30-39)' },
    { alias="Crawlers' Nest",             cmd='sg', tier='Tier 3 (Lv.30-39)' },
    -- Tier 4
    { alias='Western Altepa Desert',       cmd='sg', tier='Tier 4 (Lv.40-49)' },
    { alias='Labyrinth of Onzozo',         cmd='sg', tier='Tier 4 (Lv.40-49)' },
    { alias='Garlaige Citadel [S]',        cmd='sg', tier='Tier 4 (Lv.40-49)' },
    { alias='Gustav Tunnel',               cmd='sg', tier='Tier 4 (Lv.40-49)' },
    { alias='Rolanberry Fields [S]',       cmd='sg', tier='Tier 4 (Lv.40-49)' },
    { alias='Toraimarai Canal',            cmd='sg', tier='Tier 4 (Lv.40-49)' },
    { alias='Misareaux Coast',             cmd='sg', tier='Tier 4 (Lv.40-49)' },
    -- Tier 5
    { alias='Bostaunieux Oubliette',       cmd='sg', tier='Tier 5 (Lv.50-59)' },
    { alias='Uleguerand Range',            cmd='hp', tier='Tier 5 (Lv.50-59)' },
    { alias='Kuftal Tunnel',               cmd='sg', tier='Tier 5 (Lv.50-59)' },
    { alias='Aydeewa Subterrane',          cmd='sg', tier='Tier 5 (Lv.50-59)' },
    -- Tier 6
    { alias='The Boyahda Tree',            cmd='hp', tier='Tier 6 (Lv.60-69)' },
    { alias='Caedarva Mire',               cmd='sg', tier='Tier 6 (Lv.60-69)' },
    { alias='Cape Teriggan',               cmd='hp', tier='Tier 6 (Lv.60-69)' },
    { alias='Mount Zhayolm',               cmd='hp', tier='Tier 6 (Lv.60-69)' },
    { alias="Ro'Maeve",                   cmd='sg', tier='Tier 6 (Lv.60-69)' },
    { alias='Bibiki Bay',                  cmd='sg', tier='Tier 6 (Lv.60-69)' },
}

local function parse_aliases(filepath)
    local entries = {}
    local seen = {}
    local f = io.open(filepath, 'r')
    if not f then return entries end
    for line in f:lines() do
        local alias = line:match('alias="([^"]+)"')
        if alias and not seen[alias] then
            seen[alias] = true
            table.insert(entries, alias)
        end
    end
    f:close()
    return entries
end

local function parse_bitflags(filepath, cmd, map)
    local f = io.open(filepath, 'r')
    if not f then return end
    for line in f:lines() do
        local alias  = line:match('alias="([^"]+)"')
        local bf_str = line:match('bitflag="([^"]+)"')
        if alias then
            map[cmd .. ':' .. alias] = tonumber(bf_str) or 0x8000
        end
    end
    f:close()
end

-- Returns true/false if game data is available, nil if player memory is inaccessible.
local function check_game_known(bf)
    if bit.band(bf, 0x8000) ~= 0 then return true end
    local player = AshitaCore:GetMemoryManager():GetPlayer()
    if not player then return nil end
    local masks = player:GetHomepointMasks()
    if not masks then return nil end
    local idx      = bit.band(bf, 0x3FFF)
    local raw      = masks[bit.rshift(idx, 3)]
    local byte_val = type(raw) == 'string' and string.byte(raw) or raw
    local is_set   = bit.band(byte_val, bit.lshift(1, bit.band(idx, 7))) ~= 0
    return bit.band(bf, 0x4000) ~= 0 and not is_set or is_set
end

local function settings_dir()
    return AshitaCore:GetInstallPath() .. '\\config\\addons\\uwgui\\'
end

local function settings_file()
    return settings_dir() .. 'settings.lua'
end

function data.load()
    local base = AshitaCore:GetInstallPath() .. '\\resources\\ashitahelper\\uberwarp\\'
    data.categories = {}
    for _, cat in ipairs(CATEGORIES) do
        local entries = parse_aliases(base .. cat.file)
        table.insert(data.categories, {
            label   = cat.label,
            cmd     = cat.cmd,
            entries = entries,
        })
    end

    data.vnm_entries = VNM_ENTRIES

    data.bitflag_map = {}
    for _, cat in ipairs(CATEGORIES) do
        if cat.cmd == 'hp' or cat.cmd == 'sg' then
            parse_bitflags(base .. cat.file, cat.cmd, data.bitflag_map)
        end
    end

    data.favorites         = {}
    data.known             = {}
    data.history           = {}
    data.dual_box_enabled  = false
    data.second_char_name  = ''
    data.sort_mode         = 'level'
    data.tab_vis           = {
        hp=true, favorites=true, sg=true, uc=true,
        ep=true, rp=true, misc=true, vnm=true,
    }

    local path = settings_file()
    if ashita.fs.exists(path) then
        local chunk, _ = loadfile(path)
        if chunk then
            local ok, result = pcall(chunk)
            if ok and type(result) == 'table' then
                data.favorites        = type(result.favorites)        == 'table'   and result.favorites        or {}
                data.known            = type(result.known)            == 'table'   and result.known            or {}
                data.history          = type(result.history)          == 'table'   and result.history          or {}
                data.dual_box_enabled = type(result.dual_box_enabled) == 'boolean' and result.dual_box_enabled or false
                data.second_char_name = type(result.second_char_name) == 'string'  and result.second_char_name or ''
                if type(result.tab_vis) == 'table' then
                    for k, v in pairs(result.tab_vis) do
                        if type(v) == 'boolean' then
                            data.tab_vis[k] = v
                        end
                    end
                end
                if result.sort_mode == 'level' or result.sort_mode == 'alpha' then
                    data.sort_mode = result.sort_mode
                end
            end
        end
    end
end

function data.save_settings()
    ashita.fs.create_dir(settings_dir())
    local f = io.open(settings_file(), 'w')
    if not f then return end
    f:write('return {\n')
    f:write('    favorites = {\n')
    for k in pairs(data.favorites) do
        f:write(('        [%q] = true,\n'):format(k))
    end
    f:write('    },\n')
    f:write('    known = {\n')
    for k in pairs(data.known) do
        f:write(('        [%q] = true,\n'):format(k))
    end
    f:write('    },\n')
    f:write(('    dual_box_enabled = %s,\n'):format(tostring(data.dual_box_enabled)))
    f:write(('    second_char_name = %q,\n'):format(data.second_char_name))
    f:write('    tab_vis = {\n')
    for k, v in pairs(data.tab_vis) do
        f:write(('        [%q] = %s,\n'):format(k, tostring(v)))
    end
    f:write('    },\n')
    f:write(('    sort_mode = %q,\n'):format(data.sort_mode))
    f:write('    history = {\n')
    for _, entry in ipairs(data.history) do
        f:write(('        { cmd = %q, alias = %q },\n'):format(entry.cmd, entry.alias))
    end
    f:write('    },\n')
    f:write('}\n')
    f:close()
end

local function key(cmd, alias)
    return cmd .. ':' .. alias
end

function data.is_favorite(cmd, alias)
    return data.favorites[key(cmd, alias)] == true
end

function data.toggle_favorite(cmd, alias)
    local k = key(cmd, alias)
    data.favorites[k] = data.favorites[k] and nil or true
    data.save_settings()
end

function data.is_known(cmd, alias)
    -- Game data is additive: if the bit is set, trust it; otherwise fall through to manual.
    if cmd == 'hp' or cmd == 'sg' then
        local bf = data.bitflag_map[cmd .. ':' .. alias]
        if bf ~= nil and check_game_known(bf) == true then return true end
    end
    return data.known[key(cmd, alias)] == true
end

function data.toggle_known(cmd, alias)
    local k = key(cmd, alias)
    data.known[k] = data.known[k] and nil or true
    data.save_settings()
end

local HISTORY_MAX = 20

function data.add_to_history(cmd, alias)
    for i, entry in ipairs(data.history) do
        if entry.cmd == cmd and entry.alias == alias then
            table.remove(data.history, i)
            break
        end
    end
    table.insert(data.history, 1, { cmd = cmd, alias = alias })
    if #data.history > HISTORY_MAX then
        table.remove(data.history)
    end
    data.save_settings()
end

-- Returns favorited entries sorted alphabetically as { cmd, alias } tables
function data.get_favorites()
    local result = {}
    for k in pairs(data.favorites) do
        local cmd, alias = k:match('^([^:]+):(.+)$')
        if cmd and alias then
            table.insert(result, { cmd = cmd, alias = alias })
        end
    end
    table.sort(result, function(a, b) return a.alias < b.alias end)
    return result
end

return data
