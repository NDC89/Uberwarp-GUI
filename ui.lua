require('common')
local imgui   = require('imgui')
local regions = require('regions')
local hp_data = require('hp_data')

local ui = {}

ui.is_open    = { false }
local search_buf      = { '' }
local known_only      = { false }
local show_vnm        = { false }
local dual_box        = { false }
local second_char_buf = { '' }
local data_ref        = nil
local zone_open       = {}

local MISC_CMDS = {
    { label = 'Crystal Warp',     cmd = '/uw cw' },
    { label = "Enter/Exit Escha", cmd = '/uw ee' },
    { label = "Enter Al'Taieu",   cmd = '/uw ea' },
    { label = 'Scalable Area',    cmd = '/uw sa' },
    { label = 'Castoff Point',    cmd = '/uw cp' },
    { label = 'Upstream',         cmd = '/uw cu' },
    { label = 'Enter Abyssea',    cmd = '/uw ae' },
}

local CMD_TAG = {
    hp  = { label = '[HP]',  color = { 0.3, 0.85, 1.0,  1.0 } },
    sg  = { label = '[SG]',  color = { 0.4, 1.0,  0.4,  1.0 } },
    uc  = { label = '[UW]',  color = { 1.0, 0.65, 0.2,  1.0 } },
    ep  = { label = '[EP]',  color = { 0.8, 0.5,  1.0,  1.0 } },
    rp  = { label = '[RP]',  color = { 1.0, 0.5,  0.5,  1.0 } },
    vnm = { label = '[VNM]', color = { 1.0, 0.85, 0.35, 1.0 } },
}

-- Categories that use region grouping (by cmd key)
local GROUPED_TABS = { hp = true, sg = true, uc = true }
-- Built in ui.init from data_ref.categories
local TAB_TOGGLES  = {}

local function send(cmd)
    AshitaCore:GetChatManager():QueueCommand(1, cmd)
end

local function warp(uw_type, alias)
    send('/uw ' .. uw_type .. ' ' .. alias)
    data_ref.add_to_history(uw_type, alias)
    if data_ref.dual_box_enabled and data_ref.second_char_name ~= '' then
        send('/ms sendto ' .. data_ref.second_char_name .. ' /uw ' .. uw_type .. ' ' .. alias)
    end
end

local function warp_cmd(cmd)
    send(cmd)
    if data_ref.dual_box_enabled and data_ref.second_char_name ~= '' then
        send('/ms sendto ' .. data_ref.second_char_name .. ' ' .. cmd)
    end
end

-- Renders a single warp row. prefix is prepended before alias; display_name overrides the full label.
-- tag: optional cmd key (e.g. 'hp', 'sg') — renders a right-aligned colored type tag when provided.
local function render_row(alias, cmd, search, ko, prefix, display_name, tag)
    local show_text = display_name or alias
    if search ~= '' and not show_text:lower():find(search, 1, true)
                    and not alias:lower():find(search, 1, true) then return end
    if ko and not data_ref.is_known(cmd, alias) then return end

    local is_fav  = data_ref.is_favorite(cmd, alias)
    local base    = display_name or (prefix and (prefix .. ' - ' .. alias) or alias)
    local display = is_fav and ('[' .. base .. ']') or base
    local label   = display .. '##uw_' .. cmd
    local popup_id = 'uwpop_' .. cmd .. '_' .. alias

    local tag_info = tag and (CMD_TAG[tag] or { label = '[' .. tag:upper() .. ']', color = { 0.7, 0.7, 0.7, 1.0 } }) or nil

    -- Tag on the left: TextColored doesn't respond to PushStyleColor so it stays vivid even for unknowns
    if tag_info then
        imgui.TextColored(tag_info.color, tag_info.label)
        imgui.SameLine()
    end

    local is_known = data_ref.is_known(cmd, alias)
    if not is_known then imgui.PushStyleColor(ImGuiCol_Text, { 0.5, 0.5, 0.5, 1.0 }) end
    if imgui.Selectable(label, false, 0, { 0, 0 }) then warp(cmd, alias) end
    if not is_known then imgui.PopStyleColor(1) end

    local hovered   = imgui.IsItemHovered(0)
    local right_clk = imgui.IsMouseReleased(1)

    if hovered and right_clk then imgui.OpenPopup(popup_id) end
    if imgui.BeginPopup(popup_id, 0) then
        local fav_label = data_ref.is_favorite(cmd, alias) and 'Remove from Favorites' or 'Add to Favorites'
        if imgui.MenuItem(fav_label) then data_ref.toggle_favorite(cmd, alias) end
        local known_label = data_ref.is_known(cmd, alias) and 'Mark as Unknown' or 'Mark as Known'
        if imgui.MenuItem(known_label) then data_ref.toggle_known(cmd, alias) end
        imgui.EndPopup()
    end
end

-- HP tab: warp alias for the i-th point in a zone (1-indexed)
local function hp_alias(zone, i)
    return i == 1 and zone.alias or (zone.alias .. i)
end

-- HP tab: true if any point (or the zone name) matches current search/ko filters
local function hp_zone_visible(zone, search, ko)
    if search == '' and not ko then return true end
    if search ~= '' and zone.name:lower():find(search, 1, true) and not ko then
        return true
    end
    for i, label in ipairs(zone.points) do
        local alias = hp_alias(zone, i)
        if (search == '' or label:lower():find(search, 1, true)
                         or alias:lower():find(search, 1, true)) and
           (not ko or data_ref.is_known('hp', alias)) then
            return true
        end
    end
    return false
end

-- HP tab: Area (collapsible) → Zone (gold label) → Points (clickable rows)
local function render_hp_tab(search, ko)
    for _, area in ipairs(hp_data) do
        local area_vis = false
        for _, zone in ipairs(area.zones) do
            if hp_zone_visible(zone, search, ko) then area_vis = true; break end
        end
        if area_vis then
            local flags = (search ~= '') and ImGuiTreeNodeFlags_DefaultOpen or 0
            if imgui.CollapsingHeader(area.area, flags) then
                local zones = area.zones
                if data_ref.sort_mode == 'alpha' then
                    zones = {}
                    for _, z in ipairs(area.zones) do zones[#zones+1] = z end
                    table.sort(zones, function(a, b) return a.name < b.name end)
                end
                for _, zone in ipairs(zones) do
                    if hp_zone_visible(zone, search, ko) then
                        local zkey    = area.area .. '|' .. zone.name
                        local is_open = (zone_open[zkey] == true) or (search ~= '')
                        local indicator = is_open and ' -' or ' +'
                        imgui.TextColored({ 1.0, 0.85, 0.35, 1.0 }, zone.name .. indicator)
                        if imgui.IsItemClicked(0) then
                            zone_open[zkey] = not (zone_open[zkey] == true)
                        end
                        if is_open then
                            imgui.Indent(12)
                            for i, label in ipairs(zone.points) do
                                local alias = hp_alias(zone, i)
                                render_row(alias, 'hp', search, ko, nil, label)
                            end
                            imgui.Unindent(12)
                        end
                        imgui.Spacing()
                    end
                end
            end
        end
    end
end

-- Renders a region/tier section header (gold text + separator), then its entries.
-- Returns true if at least one entry was visible (header was shown).
local function render_group(group_name, entries, cmd, search, ko, prefix_fn, collapsible)
    -- Check visibility first to avoid drawing an orphan header
    local has_visible = false
    for _, entry in ipairs(entries) do
        local alias     = type(entry) == 'table' and entry.alias or entry
        local entry_cmd = type(entry) == 'table' and (entry.cmd or cmd) or cmd
        if (search == '' or alias:lower():find(search, 1, true)) and
           (not ko or data_ref.is_known(entry_cmd, alias)) then
            has_visible = true
            break
        end
    end
    if not has_visible then return false end

    local open
    if collapsible then
        -- Auto-expand when searching so results aren't hidden behind a closed header
        local flags = (search ~= '') and ImGuiTreeNodeFlags_DefaultOpen or 0
        open = imgui.CollapsingHeader(group_name, flags)
    else
        imgui.TextColored({ 1.0, 0.85, 0.35, 1.0 }, group_name)
        imgui.Separator()
        open = true
    end

    if open then
        for _, entry in ipairs(entries) do
            local alias     = type(entry) == 'table' and entry.alias or entry
            local entry_cmd = type(entry) == 'table' and (entry.cmd or cmd) or cmd
            local prefix    = prefix_fn and prefix_fn(entry) or nil
            render_row(alias, entry_cmd, search, ko, prefix)
        end
    end
    imgui.Spacing()
    return true
end

-- Renders a flat alias list with region headers injected.
local function render_grouped_tab(entries, cmd, search, ko)
    local groups = regions.group(entries, cmd)
    for _, g in ipairs(groups) do
        local group_entries = g.entries
        if data_ref.sort_mode == 'alpha' then
            group_entries = {}
            for _, e in ipairs(g.entries) do group_entries[#group_entries+1] = e end
            table.sort(group_entries, function(a, b)
                local na = type(a) == 'table' and a.alias or a
                local nb = type(b) == 'table' and b.alias or b
                return na < nb
            end)
        end
        render_group(g.name, group_entries, cmd, search, ko, nil, false)
    end
end

function ui.init(d)
    data_ref           = d
    dual_box[1]        = d.dual_box_enabled
    second_char_buf[1] = d.second_char_name

    -- Build toggle list: all XML categories (including hp), then Misc + VNM, then Favorites last
    TAB_TOGGLES = {}
    for _, cat in ipairs(d.categories) do
        table.insert(TAB_TOGGLES, { id = cat.cmd, label = cat.label })
    end
    table.insert(TAB_TOGGLES, { id = 'misc',      label = 'Misc'      })
    table.insert(TAB_TOGGLES, { id = 'vnm',       label = 'VNM'       })
    table.insert(TAB_TOGGLES, { id = 'favorites', label = 'Favorites' })
end

function ui.render()
    if not ui.is_open[1] then return end

    imgui.SetNextWindowSize({ 360, 540 }, ImGuiCond_FirstUseEver)
    imgui.SetNextWindowSizeConstraints({ 260, 300 }, { FLT_MAX, FLT_MAX })

    if imgui.Begin('Uberwarp', ui.is_open, ImGuiWindowFlags_None) then
        imgui.SetNextItemWidth(-140)
        imgui.InputText('##uw_search', search_buf, 64, 0, nil, nil)
        imgui.SameLine()
        if imgui.SmallButton('X') then search_buf[1] = '' end
        imgui.SameLine()
        imgui.Checkbox('Known Only', known_only)
        imgui.SameLine()
        imgui.Checkbox('VNM', show_vnm)
        imgui.Separator()

        local search = search_buf[1]:lower()
        local ko     = known_only[1]

        if imgui.BeginTabBar('##uw_tabs', ImGuiTabBarFlags_NoCloseWithMiddleMouseButton) then

            -- Search / History tab (always first, always visible)
            if imgui.BeginTabItem('Search') then
                imgui.BeginChild('##uw_search_tab', { 0, 0 }, false, ImGuiWindowFlags_None)
                if search == '' then
                    if #data_ref.history == 0 then
                        imgui.TextDisabled('No warp history yet.')
                        imgui.TextDisabled('Use the warp buttons to build history.')
                    else
                        imgui.TextColored({ 1.0, 0.85, 0.35, 1.0 }, 'Recent Warps')
                        imgui.Separator()
                        imgui.Spacing()
                        for _, entry in ipairs(data_ref.history) do
                            render_row(entry.alias, entry.cmd, '', false, nil, nil, entry.cmd)
                        end
                    end
                else
                    -- HP results: flat list with [HP] tags.
                    -- Filter is handled here (not inside render_row) so zone-name matches
                    -- correctly show all their points (render_row would re-filter them out).
                    for _, area in ipairs(hp_data) do
                        for _, zone in ipairs(area.zones) do
                            if hp_zone_visible(zone, search, ko) then
                                local zone_name_hit = zone.name:lower():find(search, 1, true)
                                for i, point_label in ipairs(zone.points) do
                                    local alias   = hp_alias(zone, i)
                                    local ko_ok   = not ko or data_ref.is_known('hp', alias)
                                    local txt_hit = point_label:lower():find(search, 1, true) or alias:lower():find(search, 1, true)
                                    if ko_ok and (zone_name_hit or txt_hit) then
                                        render_row(alias, 'hp', '', false, nil, point_label, 'hp')
                                    end
                                end
                            end
                        end
                    end
                    -- Non-HP XML categories with their type tags
                    for _, cat in ipairs(data_ref.categories) do
                        if cat.cmd ~= 'hp' then
                            for _, alias in ipairs(cat.entries) do
                                render_row(alias, cat.cmd, search, ko, nil, nil, cat.cmd)
                            end
                        end
                    end
                    -- Misc commands (no tag — these are button-style one-shots)
                    for _, m in ipairs(MISC_CMDS) do
                        if m.label:lower():find(search, 1, true) then
                            if imgui.Button(m.label, { -1, 0 }) then warp_cmd(m.cmd) end
                        end
                    end
                    -- VNM entries: opt-in only (VNM is an event, not a warp type)
                    if show_vnm[1] then
                        local seen = {}
                        for _, entry in ipairs(data_ref.vnm_entries) do
                            if entry.alias:lower():find(search, 1, true) and not seen[entry.alias] then
                                seen[entry.alias] = true
                                render_row(entry.alias, entry.cmd, search, ko, nil, nil, 'vnm')
                            end
                        end
                    end
                end
                imgui.EndChild()
                imgui.EndTabItem()
            end

            -- XML-backed category tabs (all toggleable, including HP)
            for _, cat in ipairs(data_ref.categories) do
                if data_ref.tab_vis[cat.cmd] and imgui.BeginTabItem(cat.label) then
                    imgui.BeginChild('##uw_' .. cat.cmd, { 0, 0 }, false, ImGuiWindowFlags_None)
                    if cat.cmd == 'hp' then
                        render_hp_tab(search, ko)
                    elseif GROUPED_TABS[cat.cmd] then
                        render_grouped_tab(cat.entries, cat.cmd, search, ko)
                    else
                        for _, alias in ipairs(cat.entries) do
                            render_row(alias, cat.cmd, search, ko)
                        end
                    end
                    imgui.EndChild()
                    imgui.EndTabItem()
                end
            end

            -- Misc tab
            if data_ref.tab_vis.misc and imgui.BeginTabItem('Misc') then
                imgui.BeginChild('##uw_misc', { 0, 0 }, false, ImGuiWindowFlags_None)
                for _, m in ipairs(MISC_CMDS) do
                    if search == '' or m.label:lower():find(search, 1, true) then
                        if imgui.Button(m.label, { -1, 0 }) then warp_cmd(m.cmd) end
                    end
                end
                imgui.EndChild()
                imgui.EndTabItem()
            end

            -- VNM tab (grouped by tier)
            if data_ref.tab_vis.vnm and imgui.BeginTabItem('VNM') then
                imgui.BeginChild('##uw_vnm', { 0, 0 }, false, ImGuiWindowFlags_None)
                -- Build tier groups preserving insertion order
                local tier_groups = {}
                local tier_index  = {}
                for _, entry in ipairs(data_ref.vnm_entries) do
                    if not tier_index[entry.tier] then
                        table.insert(tier_groups, { name = entry.tier, entries = {} })
                        tier_index[entry.tier] = #tier_groups
                    end
                    table.insert(tier_groups[tier_index[entry.tier]].entries, entry)
                end
                for _, g in ipairs(tier_groups) do
                    render_group(g.name, g.entries, nil, search, ko, function(e)
                        return e.cmd:upper()
                    end)
                end
                imgui.EndChild()
                imgui.EndTabItem()
            end

            -- Favorites tab (last before Settings)
            if data_ref.tab_vis.favorites and imgui.BeginTabItem('Favorites') then
                imgui.BeginChild('##uw_fav', { 0, 0 }, false, ImGuiWindowFlags_None)
                local favs = data_ref.get_favorites()
                if #favs == 0 then
                    imgui.TextDisabled('No favorites yet.')
                    imgui.TextDisabled('Right-click any destination to add one.')
                else
                    for _, entry in ipairs(favs) do
                        render_row(entry.alias, entry.cmd, search, ko)
                    end
                end
                imgui.EndChild()
                imgui.EndTabItem()
            end

            -- Settings tab (always visible)
            if imgui.BeginTabItem('Settings') then
                imgui.BeginChild('##uw_settings', { 0, 0 }, false, ImGuiWindowFlags_None)
                imgui.Spacing()
                imgui.Text('Sort Order')
                imgui.Separator()
                imgui.Spacing()
                if imgui.RadioButton('Level Range', data_ref.sort_mode == 'level') then
                    data_ref.sort_mode = 'level'
                    data_ref.save_settings()
                end
                imgui.SameLine()
                if imgui.RadioButton('Alphabetical', data_ref.sort_mode == 'alpha') then
                    data_ref.sort_mode = 'alpha'
                    data_ref.save_settings()
                end
                imgui.Spacing()
                imgui.Text('Visible Tabs')
                imgui.Separator()
                imgui.Spacing()
                for _, t in ipairs(TAB_TOGGLES) do
                    local tmp = { data_ref.tab_vis[t.id] }
                    if imgui.Checkbox(t.label, tmp) then
                        data_ref.tab_vis[t.id] = tmp[1]
                        data_ref.save_settings()
                    end
                end
                imgui.Spacing()
                imgui.Text('Dual Box')
                imgui.Separator()
                imgui.Spacing()
                if imgui.Checkbox('Enable Dual Box', dual_box) then
                    data_ref.dual_box_enabled = dual_box[1]
                    data_ref.save_settings()
                end
                imgui.Spacing()
                imgui.Text('Second Character Name:')
                imgui.SetNextItemWidth(180)
                imgui.InputText('##uw_second_char', second_char_buf, 32, 0, nil, nil)
                imgui.SameLine()
                if imgui.SmallButton('Set') then
                    data_ref.second_char_name = second_char_buf[1]
                    data_ref.save_settings()
                end
                if dual_box[1] and data_ref.second_char_name ~= '' then
                    imgui.Spacing()
                    imgui.TextColored({ 0.4, 1.0, 0.4, 1.0 }, 'Sending to: ' .. data_ref.second_char_name)
                end
                imgui.EndChild()
                imgui.EndTabItem()
            end

            imgui.EndTabBar()
        end
    end
    imgui.End()
end

return ui
