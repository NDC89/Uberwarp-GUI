local regions = {}

-- Ordered prefix table: first match wins. [S] zones are caught earlier by pattern check.
-- Each entry: { prefix, region_label }
local PREFIXES = {
    -- Capital Cities ---------------------------------------------------------
    { "Southern San d'Oria",       'Capital Cities' },
    { "Northern San d'Oria",       'Capital Cities' },
    { "Port San d'Oria",           'Capital Cities' },
    { "Bastok Mines",              'Capital Cities' },
    { "Bastok Markets",            'Capital Cities' },
    { "Port Bastok",               'Capital Cities' },
    { "Metalworks",                'Capital Cities' },
    { "Windurst Waters",           'Capital Cities' },
    { "Windurst Walls",            'Capital Cities' },
    { "Port Windurst",             'Capital Cities' },
    { "Windurst Woods",            'Capital Cities' },
    { "Ru'Lude Gardens",           'Capital Cities' },
    { "Upper Jeuno",               'Capital Cities' },
    { "Lower Jeuno",               'Capital Cities' },
    { "Port Jeuno",                'Capital Cities' },
    { "Rabao",                     'Capital Cities' },
    { "Selbina",                   'Capital Cities' },
    { "Mhaura",                    'Capital Cities' },
    { "Kazham",                    'Capital Cities' },
    { "Norg",                      'Capital Cities' },

    -- Seekers of Adoulin -----------------------------------------------------
    { "Western Adoulin",           'Seekers of Adoulin' },
    { "Eastern Adoulin",           'Seekers of Adoulin' },
    { "Ceizak Battlegrounds",      'Seekers of Adoulin' },
    { "Foret de Hennetiel",        'Seekers of Adoulin' },
    { "Yorcia Weald",              'Seekers of Adoulin' },
    { "Morimar Basalt Fields",     'Seekers of Adoulin' },
    { "Marjami Ravine",            'Seekers of Adoulin' },
    { "Kamihr Drifts",             'Seekers of Adoulin' },
    { "Ra'Kaznar Inner Court",     'Seekers of Adoulin' },
    { "Leafallia",                 'Seekers of Adoulin' },

    -- Treasures of Aht Urhgan ------------------------------------------------
    { "Al Zahbi",                  'Aht Urhgan' },
    { "Aht Urhgan Whitegate",      'Aht Urhgan' },
    { "Nashmau",                   'Aht Urhgan' },
    { "Mount Zhayolm",             'Aht Urhgan' },
    { "Caedarva Mire",             'Aht Urhgan' },
    { "Bhaflau Thickets",          'Aht Urhgan' },
    { "Wajaom Woodlands",          'Aht Urhgan' },
    { "Arrapago Reef",             'Aht Urhgan' },
    { "Halvung",                   'Aht Urhgan' },
    { "Mamook",                    'Aht Urhgan' },
    { "Aydeewa Subterrane",        'Aht Urhgan' },
    { "Alzadaal Undersea Ruins",   'Aht Urhgan' },
    { "Cape Teriggan",             'Aht Urhgan' },

    -- Chains of Promathia ----------------------------------------------------
    { "Tavnazian Safehold",        'Chains of Promathia' },
    { "Misareaux Coast",           'Chains of Promathia' },
    { "Riverne - Site",            'Chains of Promathia' },
    { "Attohwa Chasm",             'Chains of Promathia' },
    { "Pso'Xja",                   'Chains of Promathia' },
    { "Newton Movalpolos",         'Chains of Promathia' },
    { "Oldton Movalpolos",         'Chains of Promathia' },
    { "Lufaise Meadows",           'Chains of Promathia' },
    { "Carpenters' Landing",       'Chains of Promathia' },
    { "Phomiuna Aqueducts",        'Chains of Promathia' },
    { "Sacrarium",                 'Chains of Promathia' },

    -- Rise of the Zilart -----------------------------------------------------
    { "Al'Taieu",                  'Rise of the Zilart' },
    { "Grand Palace of Hu'Xzoi",   'Rise of the Zilart' },
    { "The Garden of Ru'Hmet",     'Rise of the Zilart' },
    { "Ru'Aun Gardens",            'Rise of the Zilart' },
    { "The Shrine of Ru'Avitau",   'Rise of the Zilart' },
    { "Fei'Yin",                   'Rise of the Zilart' },
    { "Qufim Island",              'Rise of the Zilart' },
    { "The Boyahda Tree",          'Rise of the Zilart' },
    { "Upper Delkfutt's Tower",    'Rise of the Zilart' },
    { "Lower Delkfutt's Tower",    'Rise of the Zilart' },
    { "Den of Rancor",             'Rise of the Zilart' },
    { "Temple of Uggalepih",       'Rise of the Zilart' },
    { "Behemoth's Dominion",       'Rise of the Zilart' },
    { "Valley of Sorrows",         'Rise of the Zilart' },
    { "Ro'Maeve",                  'Rise of the Zilart' },
    { "Bibiki Bay",                'Rise of the Zilart' },

    -- Valdeaunia -------------------------------------------------------------
    { "Uleguerand Range",          'Valdeaunia' },

    -- Sandy Areas ------------------------------------------------------------
    { "West Ronfaure",             "Sandy Areas" },
    { "East Ronfaure",             "Sandy Areas" },
    { "La Theine Plateau",         "Sandy Areas" },
    { "Valkurm Dunes",             "Sandy Areas" },
    { "Jugner Forest",             "Sandy Areas" },
    { "Batallia Downs",            "Sandy Areas" },
    { "Beaucedine Glacier",        "Sandy Areas" },
    { "Xarcabard",                 "Sandy Areas" },
    { "Ranguemont Pass",           "Sandy Areas" },
    { "King Ranperre's Tomb",      "Sandy Areas" },
    { "Ordelle's Caves",           "Sandy Areas" },
    { "The Eldieme Necropolis",    "Sandy Areas" },
    { "Fort Ghelsba",              "Sandy Areas" },
    { "Castle Zvahl Baileys",      "Sandy Areas" },
    { "Castle Zvahl Keep",         "Sandy Areas" },
    { "Yughott Grotto",            "Sandy Areas" },

    -- Bastok Areas -----------------------------------------------------------
    { "North Gustaberg",           "Bastok Areas" },
    { "South Gustaberg",           "Bastok Areas" },
    { "Konschtat Highlands",       "Bastok Areas" },
    { "Pashhow Marshlands",        "Bastok Areas" },
    { "Rolanberry Fields",         "Bastok Areas" },
    { "Dangruf Wadi",              "Bastok Areas" },
    { "Zeruhn Mines",              "Bastok Areas" },
    { "Gusgen Mines",              "Bastok Areas" },
    { "Korroloka Tunnel",          "Bastok Areas" },
    { "Beadeaux",                  "Bastok Areas" },
    { "Palborough Mines",          "Bastok Areas" },

    -- Windurst Areas ---------------------------------------------------------
    { "West Sarutabaruta",         "Windurst Areas" },
    { "East Sarutabaruta",         "Windurst Areas" },
    { "Tahrongi Canyon",           "Windurst Areas" },
    { "Buburimu Peninsula",        "Windurst Areas" },
    { "Meriphataud Mountains",     "Windurst Areas" },
    { "Sauromugue Champaign",      "Windurst Areas" },
    { "The Sanctuary of Zi'Tah",   "Windurst Areas" },
    { "Inner Horutoto Ruins",      "Windurst Areas" },
    { "Castle Oztroja",            "Windurst Areas" },
    { "Davoi",                     "Windurst Areas" },
    { "Maze of Shakhrami",         "Windurst Areas" },
    { "Garlaige Citadel",          "Windurst Areas" },

    -- Eastern Lands ----------------------------------------------------------
    { "Yuhtunga Jungle",           "Eastern Lands" },
    { "Yhoator Jungle",            "Eastern Lands" },
    { "Eastern Altepa Desert",     "Eastern Lands" },
    { "Western Altepa Desert",     "Eastern Lands" },
    { "Ifrit's Cauldron",          "Eastern Lands" },
    { "Quicksand Caves",           "Eastern Lands" },

    -- Dungeons ---------------------------------------------------------------
    { "Dragon's Aery",             'Dungeons' },
    { "Bostaunieux Oubliette",     'Dungeons' },
    { "Toraimarai Canal",          'Dungeons' },
    { "Crawlers' Nest",            'Dungeons' },
    { "Kuftal Tunnel",             'Dungeons' },
    { "Sea Serpent Grotto",        'Dungeons' },
    { "Giddeus",                   'Dungeons' },
    { "Gustav Tunnel",             'Dungeons' },
    { "Labyrinth of Onzozo",       'Dungeons' },
}

-- Display order of regions per tab. Tabs not listed here render flat (no grouping).
local ORDER = {
    sg = {
        'Capital Cities',
        'Wings of the Goddess',
        'Chains of Promathia',
        'Aht Urhgan',
        'Rise of the Zilart',
        'Sandy Areas',
        'Bastok Areas',
        'Windurst Areas',
        'Eastern Lands',
        'Dungeons',
        'Seekers of Adoulin',
    },
    uc = {
        'Sandy Areas',
        'Bastok Areas',
        'Windurst Areas',
        'Eastern Lands',
        'Rise of the Zilart',
        'Chains of Promathia',
        'Aht Urhgan',
        'Valdeaunia',
        'Dungeons',
    },
}

-- Returns the region label for an alias.
function regions.get(alias)
    if alias:find('%[S%]') then
        return 'Wings of the Goddess'
    end
    for _, p in ipairs(PREFIXES) do
        if alias:sub(1, #p[1]) == p[1] then
            return p[2]
        end
    end
    return 'Other'
end

-- Groups a flat list of alias strings (or {alias,cmd} tables) by region.
-- Returns: list of { name=string, entries=list }
function regions.group(entries, cmd_type)
    local order     = ORDER[cmd_type] or {}
    local in_order  = {}
    for _, r in ipairs(order) do in_order[r] = true end

    local buckets = {}   -- region_name → { entries }
    for _, entry in ipairs(entries) do
        local alias  = type(entry) == 'table' and entry.alias or entry
        local region = regions.get(alias)
        if not buckets[region] then buckets[region] = {} end
        table.insert(buckets[region], entry)
    end

    local groups = {}
    for _, region_name in ipairs(order) do
        if buckets[region_name] then
            table.insert(groups, { name = region_name, entries = buckets[region_name] })
        end
    end
    for region_name, list in pairs(buckets) do
        if not in_order[region_name] then
            table.insert(groups, { name = region_name, entries = list })
        end
    end
    return groups
end

return regions
