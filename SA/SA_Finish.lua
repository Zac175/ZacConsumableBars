if ZacConsumableBarsDormant then return end ------------------------------------------------------------------------
-- Zac's Consumable Bars - last file
-- ZacUI's own start-up dresses the whole interface. This addon's is this
-- file: the saved variables, the bars' places, the settings window with
-- the one page, the slash command. Nothing else on screen is touched.
------------------------------------------------------------------------
local ADDON_NAME, ns = ...
local ZUI, Print = ns.ZUI, ns.Print
local CB = ns.ConsBars

-- ZacUI's font goes on the game's own font objects from here: not in
-- this addon (the bars take the chosen face themselves).
ns.ApplyFonts = nil

-- THE MENU: the bars' page and this addon's Appearance page.
local PAGE = "consbars"
do
    local menu = ns.ConfigMenu
    if type(menu) == "table" then
        local rows = {}
        for i = #menu, 1, -1 do
            local item = table.remove(menu, i)
            if item.id == "sa_appearance" then rows[2] = item end
            for _, c in ipairs(item.children or {}) do
                if c.id == PAGE then rows[1] = c end
            end
        end
        if rows[1] then rows[1].addon = nil end
        for _, r in ipairs({ rows[1], rows[2] }) do menu[#menu + 1] = r end
    end
end

local function Open()
    if type(ZacConsumableBarsDB) == "table" and type(ZacConsumableBarsDB.config) == "table" then ZacConsumableBarsDB.config.selected = PAGE end
    if ns.OpenConfig then ns.OpenConfig(PAGE) end
end

-- A first install: the three bars are on, showing what is in your bags
-- (ZacUI ships them off, as one part among many; here they are the addon).
local function FirstInstall()
    local c = CB and CB.Cfg and CB.Cfg()
    if type(c) ~= "table" or c == CB.DEFAULTS then return end
    for _, key in ipairs(CB.BARS) do
        if type(c[key]) == "table" then c[key].enabled = true end
    end
    c.main.showOnlyAvailable = true
    c.potions.showOnlyAvailable = true
end

local ev = CreateFrame("Frame")
ev:RegisterEvent("ADDON_LOADED")
ev:RegisterEvent("PLAYER_LOGIN")
ev:SetScript("OnEvent", function(self, event, name)
    if event == "ADDON_LOADED" then
        if name ~= ADDON_NAME then return end
        self:UnregisterEvent("ADDON_LOADED")
        -- a first install: nothing saved yet (what ZacUI left for this addon
        -- to take over, CB_Handoff, is not a setting of its own)
        local fresh = type(ZacConsumableBarsDB) ~= "table"
        if not fresh then
            fresh = true
            for k in pairs(ZacConsumableBarsDB) do if k ~= "handoff" then fresh = false break end end
        end
        ns.freshInstall = fresh
        ZacConsumableBarsDB = ZacConsumableBarsDB or {}
        ZacConsumableBarsCharDB = ZacConsumableBarsCharDB or {}
        local db = ZacConsumableBarsDB
        if ns.freshInstall then
            db.defaultsGen = 2
            db.config = { scale = ns.NEW_WINDOW_SCALE or 0.8 }
        end
        if ns.MoversNewDefaults then ns.MoversNewDefaults() end
        db.modules = db.modules or {}
        db.movers = db.movers or {}
        db.colors = db.colors or {}
        db.palette = db.palette or {}
        db.insets = db.insets or {}
        db.lines = db.lines or {}
        -- the bars' text: a first install starts on ZacUI's own face (the
        -- game's own font objects are never touched by this addon)
        db.font = db.font or { delta = 0 }
        if ns.freshInstall and db.font.name == nil and ns.MEDIA_FONT_HD_NAME then
            db.font.name = ns.MEDIA_FONT_HD_NAME
        end
        if ns.freshInstall then FirstInstall() end
    else
        self:UnregisterEvent("PLAYER_LOGIN")
        if ns.Look and ns.Look.Relatch then ns.Look.Relatch() end
        if ns.ApplyAllMovers then ns.ApplyAllMovers() end
        -- The login line, once per version: on the first login after an
        -- install or an update, on any character of the account, then it
        -- stays out of the chat (ZacConsumableBarsDB.loginLinesVersion).
        local v = ns.STANDALONE.version
        if ZacConsumableBarsDB.loginLinesVersion ~= v then
            ZacConsumableBarsDB.loginLinesVersion = v
            Print("v" .. v .. " loaded. /zcb opens the settings.")
        end
    end
end)

SLASH_ZACCONSUMABLEBARS1 = "/zcb"
SLASH_ZACCONSUMABLEBARS2 = "/consumablebars"
SlashCmdList["ZACCONSUMABLEBARS"] = function(msg)
    msg = (msg or ""):lower():gsub("^%s+", ""):gsub("%s+$", "")
    if msg == "move" or msg == "unlock" or msg == "edit" then
        if ns.ToggleEditMode then ns.ToggleEditMode() return end
    end
    Open()
end
