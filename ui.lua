require('common')
local imgui   = require('imgui')
local regions = require('regions')
local hp_data = require('hp_data')

local ui = {}

ui.is_open    = { false }
local search_buf      = { '' }
local known_only      = { false }
local show_search     = { false }
local dual_box        = { false }
local second_char_buf = { '' }
local data_ref        = nil

local MISC_CMDS = {
    { label = 'Crystal Warp',     cmd = '/uw cw' },
    { label = "Enter/Exit Escha", cmd = '/uw ee' },
    { label = "Enter Al'Taieu",   cmd = '/uw ea' },
    { label = 'Scalable Area',    cmd = '/uw sa' },
    { label = 'Castoff Point',    cmd = '/uw cp' },
    { label = 'Upstream',         cmd = '/uw cu' },
    { label = 'Enter Abyssea',    cmd = '/uw ae' },
}

-- Categories that use region grouping (by cmd key)
local GROUPED_TABS  = { hp = true, sg = true, uc = true }
-- Built in ui.init from data_ref.categories (excludes hp, always visible)
local TAB_TOGGLES   = {}

local function send(cmd)
    AshitaCore:GetChatManager():QueueCommand(1, cmd)
end

local function warp(uw_type, alias)
    send('/uw ' .. uw_type .. ' ' .. alias)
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
local function render_row(alias, cmd, search, ko, prefix, display_name)
    local show_text = display_name or alias
    if search ~= '' and not show_text:lower():find(search, 1, true)
                    and not alias:lower():find(search, 1, true) then return end
    if ko and not data_ref.is_known(cmd, alias) then return end

    local star    = data_ref.is_favorite(cmd, alias) and '[*] ' or ''
    local display = display_name or (prefix and (prefix .. ' - ' .. alias) or alias)
    local label   = star .. display .. '##uw_' .. cmd
    local popup_id = 'uwpop_' .. cmd .. '_' .. alias

    local is_known = data_ref.is_known(cmd, alias)
    if not is_known then
        imgui.PushStyleColor(ImGuiCol_Text, { 0.5, 0.5, 0.5, 1.0 })
    end
    if imgui.Selectable(label, false, 0, { 0, 0 }) then
        warp(cmd, alias)
    end
    if not is_known then
        imgui.PopStyleColor(1)
    end

    if imgui.IsItemHovered(0) and imgui.IsMouseReleased(1) then
        imgui.OpenPopup(popup_id)
    end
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
                for _, zone in ipairs(area.zones) do
                    if hp_zone_visible(zone, search, ko) then
                        imgui.TextColored({ 1.0, 0.85, 0.35, 1.0 }, zone.name)
                        imgui.Indent(12)
                        for i, label in ipairs(zone.points) do
                            local alias = hp_alias(zone, i)
                            render_row(alias, 'hp', search, ko, nil, label)
                        end
                        imgui.Unindent(12)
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
        render_group(g.name, g.entries, cmd, search, ko, nil, false)
    end
end

function ui.init(d)
    data_ref           = d
    dual_box[1]        = d.dual_box_enabled
    second_char_buf[1] = d.second_char_name

    -- Build toggle list: Favorites first, then XML categories except hp, then Misc + VNM
    TAB_TOGGLES = { { id = 'favorites', label = 'Favorites' } }
    for _, cat in ipairs(d.categories) do
        if cat.cmd ~= 'hp' then
            table.insert(TAB_TOGGLES, { id = cat.cmd, label = cat.label })
        end
    end
    table.insert(TAB_TOGGLES, { id = 'misc', label = 'Misc' })
    table.insert(TAB_TOGGLES, { id = 'vnm',  label = 'VNM'  })
end

function ui.render()
    if not ui.is_open[1] then return end

    imgui.SetNextWindowSize({ 360, 540 }, ImGuiCond_FirstUseEver)
    imgui.SetNextWindowSizeConstraints({ 260, 300 }, { FLT_MAX, FLT_MAX })

    if imgui.Begin('Uberwarp', ui.is_open, ImGuiWindowFlags_None) then
        if imgui.SmallButton('Search') then
            show_search[1] = not show_search[1]
            if not show_search[1] then search_buf[1] = '' end
        end
        imgui.SameLine()
        if show_search[1] then
            imgui.SetNextItemWidth(-115)
            imgui.InputText('##uw_search', search_buf, 64, 0, nil, nil)
            imgui.SameLine()
        end
        imgui.Checkbox('Known Only', known_only)
        imgui.Separator()

        local search = search_buf[1]:lower()
        local ko     = known_only[1]

        if imgui.BeginTabBar('##uw_tabs', ImGuiTabBarFlags_NoCloseWithMiddleMouseButton) then

            -- Favorites tab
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

            -- XML-backed category tabs
            for _, cat in ipairs(data_ref.categories) do
                local vis = (cat.cmd == 'hp') or data_ref.tab_vis[cat.cmd]
                if vis and imgui.BeginTabItem(cat.label) then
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

            -- Settings tab (always visible)
            if imgui.BeginTabItem('Settings') then
                imgui.BeginChild('##uw_settings', { 0, 0 }, false, ImGuiWindowFlags_None)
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
