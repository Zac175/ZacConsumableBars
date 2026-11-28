if ZacConsumableBarsDormant then return end ------------------------------------------------------------------------
-- Zac's Consumable Bars - the Appearance page
-- ZacUI picks the font and the style for its whole interface on pages of
-- its own. Here there are only the bars and this window, so the two
-- choices sit on one small page, written with the same page kit.
------------------------------------------------------------------------
local ADDON_NAME, ns = ...
local UI, CB = ns.UI, ns.ConsBars
if not (UI and CB and ns.RegisterPage) then return end
local M = UI.M
local Look, Media = ns.Look, ns.Media

local function Redraw()
    if CB.Button and CB.Button.Restyle then pcall(CB.Button.Restyle) end
    if CB.Live and CB.Live.Refresh then pcall(CB.Live.Refresh) end
    if ns.SettingsChanged then ns.SettingsChanged("appearance") end
    if ns.RefreshConfig then ns.RefreshConfig() end
end

ns.RegisterPage("SAAppearance", function(L)
    L:Header("Appearance", "The font and the style of the bars and of this window")

    L:Card("Font")
    local face = UI.FontFaceDropdown(L.current, {
        width = 240,
        defaultLabel = "The game's font",
        defaultPath = function() return ns.GAME_FONT end,
        get = function()
            local n = ZacConsumableBarsDB.font and ZacConsumableBarsDB.font.name
            return (n and n ~= "") and n or nil
        end,
        set = function(value)
            if Media and Media.SetFont then Media.SetFont(value) end
            Redraw()
        end,
    })
    L:Row(face, M.DROPDOWN_H + 6)
    L:Desc("Every text on the bars and in this window. A text's size, outline and colour are on the bars' Text tab.")
    L:EndCard()

    if Look and Look.Choices and Look.ConfirmApply then
        local choices = Look.Choices()
        if #choices > 1 then
            L:Card("Style")
            local items = {}
            for _, c in ipairs(choices) do items[#items + 1] = { value = c.id, text = c.name .. "  -  " .. (c.tag or "") } end
            local function Current() return Look.Pending() or Look.Active() end
            local drop = UI.Field(L.current, "The bars wear", function(h)
                return UI.Dropdown(h, { width = 240,
                    items = function() return items end,
                    selected = function()
                        for _, it in ipairs(items) do if it.value == Current() then return it.text end end
                        return items[1].text
                    end,
                    selectedValue = Current,
                    onSelect = function(id)
                        if id == Look.Active() then Look.Discard() return end
                        if not Look.StageEverywhere(id) then return end
                        Look.ConfirmApply("The bars go to the " .. Look.Get(id).name .. " look.", function()
                            Look.Discard()
                            if ns.RefreshConfig then ns.RefreshConfig() end
                        end)
                    end })
            end, { width = 240 })
            L:Add(drop, 8)
            L:Desc("ZacUI is the flat, thin-edged one. The others draw the buttons with the game's own art. "
                .. "A change takes one reload; every setting stays.")
            L:EndCard()
        end
    end
end)

-- its row in the menu (SA_Finish keeps it)
local menu = ns.ConfigMenu
if type(menu) == "table" then
    menu[#menu + 1] = { id = "sa_appearance", label = "Appearance", page = "SAAppearance",
        keywords = "appearance font fonts face typeface text style look looks zacui flat classic blizzard game art skin" }
end
