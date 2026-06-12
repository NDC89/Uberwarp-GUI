-- Hierarchical Home Points data: Area -> Zone -> labeled bind points.
-- zone.alias is the base XML alias; subsequent points append "2", "3", etc.
return {
    { area = "San d'Oria", zones = {
        { name = "Southern San d'Oria", alias = "Southern San d'Oria", points = {
            "HP #1 (Exit). G-10",
            "HP #2 (AH). J-9",
            "HP #3 (Mog). M-5",
            "HP #4. E-8",
        }},
        { name = "Northern San d'Oria", alias = "Northern San d'Oria", points = {
            "HP #1 (Exit). E-8",
            "HP #2. J-7",
            "HP #3 (Mog). K-9",
            "HP #4. F-5",
        }},
        { name = "Port San d'Oria", alias = "Port San d'Oria", points = {
            "HP #1. G-9",
            "HP #2 (Mog). J-9",
            "HP #3 (AH). H-10",
        }},
    }},
    { area = "Bastok", zones = {
        { name = "Bastok Mines", alias = "Bastok Mines", points = {
            "HP #1 (AH). I-8",
            "HP #2 (Mog). K-8",
            "HP #3. K-7",
        }},
        { name = "Bastok Markets", alias = "Bastok Markets", points = {
            "HP #1 (Exit). F-9",
            "HP #2 (AH). E-7",
            "HP #3 (Mog). I-6",
            "HP #4. I-8",
        }},
        { name = "Port Bastok", alias = "Port Bastok", points = {
            "HP #1 (Exit). J-7",
            "HP #2 (Mog). J-13",
            "HP #3. E-6",
        }},
        { name = "Metalworks", alias = "Metalworks", points = {
            "HP #1. I-8",
            "HP #2. F-8",
        }},
    }},
    { area = "Windurst", zones = {
        { name = "Windurst Waters", alias = "Windurst Waters", points = {
            "HP #1 (Exit). G-7 (North)",
            "HP #2 (Mog). K-11 (North)",
            "HP #3. J-8 (South)",
            "HP #4. E-9 (North)",
        }},
        { name = "Windurst Walls", alias = "Windurst Walls", points = {
            "HP #1. F-7",
            "HP #2 (Mog). C-12",
            "HP #3 (AH). I-11",
        }},
        { name = "Port Windurst", alias = "Port Windurst", points = {
            "HP #1. C-7",
            "HP #2 (Exit). B-4 (Shiva's Gate)",
            "HP #3 (Mog). L-4",
        }},
        { name = "Windurst Woods", alias = "Windurst Woods", points = {
            "HP #1. H-9",
            "HP #2 (Exit). K-10",
            "HP #3 (Mog). F-7",
            "HP #4 (AH). J-12",
            "HP #5. G-13",
        }},
    }},
    { area = "Jeuno", zones = {
        { name = "Ru'Lude Gardens", alias = "Ru'Lude Gardens", points = {
            "HP #1. H-8",
            "HP #2 (Mog). I-9",
            "HP #3 (AH). F-9",
        }},
        { name = "Upper Jeuno", alias = "Upper Jeuno", points = {
            "HP #1 (Exit). F-5",
            "HP #2 (Mog). I-11",
            "HP #3 (AH). G-9 (Infirmary)",
        }},
        { name = "Lower Jeuno", alias = "Lower Jeuno", points = {
            "HP #1 (Exit). G-11",
            "HP #2 (Mog). I-5",
        }},
        { name = "Port Jeuno", alias = "Port Jeuno", points = {
            "HP #1 (Exit). J-8",
            "HP #2 (Mog). F-8",
        }},
    }},
    { area = "CoP", zones = {
        { name = "Tavnazian Safehold", alias = "Tavnazian Safehold", points = {
            "HP #1. I-6 (middle floor)",
            "HP #2. H-8 (lower floor)",
            "HP #3. J-7 (upper floor)",
        }},
        { name = "Misareaux Coast", alias = "Misareaux Coast", points = {
            "HP #1. G-5 (Undulating Confluence to Escha - Ru'Aun)",
        }},
        { name = "Riverne - Site B01", alias = "Riverne - Site #B01", points = {
            "HP #1. E-8 ( Monarch Linn)",
        }},
        { name = "Riverne - Site A01", alias = "Riverne - Site #A01", points = {
            "HP #1. I-9 ( Unstable Displacement for Ouryu Cometh)",
        }},
        { name = "Newton Movalpolos", alias = "Newton Movalpolos", points = {
            "HP #1. M-9 (Entrance to Mine Shaft 2716)",
        }},
        { name = "Ru'Aun Gardens", alias = "Ru'Aun Gardens", points = {
            "HP #1. H-4 (Entrance to AAHM)",
            "HP #2. E-7 (Entrance to AAMR)",
            "HP #3. F-10 (Entrance to AATT)",
            "HP #4. K-7 (Entrance to AAEV)",
            "HP #5. J-10 (Entrance to AAGK)",
        }},
        { name = "The Shrine of Ru'Avitau", alias = "The Shrine of Ru'Avitau", points = {
            "HP #1. H-7 (Map 1, entrance to The Celestial Nexus)",
        }},
        { name = "Al'Taieu", alias = "Al'Taieu", points = {
            "HP #1. H-4 (Entrance to Temenos)",
            "HP #2. E-6 (Entrance to Central and Western Apollyon)",
            "HP #3. L-6 (Entrance to Central and Eastern Apollyon)",
        }},
        { name = "Grand Palace of Hu'Xzoi", alias = "Grand Palace of Hu'Xzoi", points = {
            "HP #1. H-8",
        }},
        { name = "Garden of Ru'Hmet", alias = "The Garden of Ru'Hmet", points = {
            "HP #1. H-9 (Map 1)",
        }},
    }},
    { area = "ToAU", zones = {
        { name = "Aht Urhgan Whitegate", alias = "Aht Urhgan Whitegate", points = {
            "HP #1. H-9",
            "HP #2. L-9",
            "HP #3 (AH). F-6",
            "HP #4 (Mog). F-10",
        }},
        { name = "Bhaflau Thickets", alias = "Bhaflau Thickets", points = {
            "HP #1. I-9 (Map 2,  Jade Sepulcher)",
        }},
        { name = "Mount Zhayolm", alias = "Mount Zhayolm", points = {
            "HP #1. D-8",
        }},
        { name = "Nashmau", alias = "Nashmau", points = {
            "HP #1. G-8",
        }},
        { name = "Caedarva Mire", alias = "Caedarva Mire", points = {
            "HP #1. E-9 (Entrance to Talacca Cove)",
        }},
    }},
    { area = "Ronfaure", zones = {
        { name = "Yughott Grotto", alias = "Yughott Grotto", points = {
            "HP #1. J-6 (Map 2)",
        }},
    }},
    { area = "Zulkheim", zones = {
        { name = "Selbina", alias = "Selbina", points = {
            "HP #1. I-8",
        }},
    }},
    { area = "Gustaberg", zones = {
        { name = "Palborough Mines", alias = "Palborough Mines", points = {
            "HP #1. H-10 (Map 3)",
        }},
    }},
    { area = "Sarutabaruta", zones = {
        { name = "Giddeus", alias = "Giddeus", points = {
            "HP #1. G-12 (Map 1, entrance to Balga's Dais)",
        }},
        { name = "Toraimarai Canal", alias = "Toraimarai Canal", points = {
            "HP #1. G-8 (Entrance to Full Moon Fountain)",
        }},
    }},
    { area = "Kolshushu", zones = {
        { name = "Mhaura", alias = "Mhaura", points = {
            "HP #1. H-8",
        }},
    }},
    { area = "Aragoneu", zones = {
        { name = "Attohwa Chasm", alias = "Attohwa Chasm", points = {
            "HP #1. G-6 (Entrance to Boneyard Gully)",
        }},
    }},
    { area = "Fauregandi", zones = {
        { name = "Pso'Xja", alias = "Pso'Xja", points = {
            "HP #1. (Map 8, entrance to The Shrouded Maw)",
        }},
        { name = "Fei'Yin", alias = "Fei'Yin", points = {
            "HP #1. K-8 (Map 1)",
            "HP #2. I-5 (Entrance to Cloister of Frost)",
        }},
    }},
    { area = "Valdeaunia", zones = {
        { name = "Uleguerand Range", alias = "Uleguerand Range", points = {
            "HP #1. H-7 (Entrance to Bearclaw Pinnacle)",
            "HP #2. J-9 (Entrance to Bearclaw Pinnacle)",
            "HP #3. K-7 (Entrance to Bearclaw Pinnacle)",
            "HP #4. H-5 (Entrance to Bearclaw Pinnacle)",
            "HP #5. G-9 (Entrance to Bearclaw Pinnacle)",
        }},
        { name = "Castle Zvahl Keep", alias = "Castle Zvahl Keep", points = {
            "HP #1. G-7 (Map 4)",
        }},
    }},
    { area = "Qufim", zones = {
        { name = "Qufim Island", alias = "Qufim Island", points = {
            "HP #1. G-7 ( Undulating Confluence to Escha - Zi'Tah)",
        }},
        { name = "Upper Delkfutt's Tower", alias = "Upper Delkfutt's Tower", points = {
            "HP #1. F-9 (Map 3/Floor 12, entrance to Stellar Fulcrum)",
        }},
    }},
    { area = "RoZ", zones = {
        { name = "The Boyahda Tree", alias = "The Boyahda Tree", points = {
            "HP #1. J-12 (Entrance to Cloister of Storms)",
        }},
        { name = "Quicksand Caves", alias = "Quicksand Caves", points = {
            "HP #1. D-5 (Map 4)",
            "HP #2. C-8 (Entrance to Cloister of Tremors)",
        }},
        { name = "Rabao", alias = "Rabao", points = {
            "HP #1. F-10",
            "HP #2. G-6",
        }},
        { name = "Cape Teriggan", alias = "Cape Teriggan", points = {
            "HP #1. F-5 (Entrance to Cloister of Gales)",
        }},
        { name = "Kazham", alias = "Kazham", points = {
            "HP #1. I-9",
        }},
        { name = "Norg", alias = "Norg", points = {
            "HP #1. H-9",
            "HP #2 (AH). G-7",
        }},
        { name = "Den of Rancor", alias = "Den of Rancor", points = {
            "HP #1. E-4 (Map 2, entrance to Sacrificial Chamber)",
            "HP #2. I-8 (Map 6, entrance to Cloister of Tides)",
        }},
        { name = "Ifrit's Cauldron", alias = "Ifrit's Cauldron", points = {
            "HP #1. G-6 (Entrance to Cloister of Flames)",
        }},
    }},
    { area = "Wings of the Goddess", zones = {
        { name = "Southern San d'Oria [S]", alias = "Southern San d'Oria [S]", points = { "HP #1. G-10" }},
        { name = "Bastok Markets [S]",      alias = "Bastok Markets [S]",      points = { "HP #1. F-9"  }},
        { name = "Windurst Waters [S]",     alias = "Windurst Waters [S]",     points = { "HP #1. G-7"  }},
        { name = "Xarcabard [S]",           alias = "Xarcabard [S]",           points = { "HP #1. H-9"  }},
        { name = "Castle Zvahl Keep [S]",   alias = "Castle Zvahl Keep [S]",   points = { "HP #1. G-7 (Map 4)" }},
    }},
}
