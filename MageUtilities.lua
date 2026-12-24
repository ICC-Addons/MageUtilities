-- Mage Utilities
-- Small helpers for mages. Each tool lives in its own file as a module
-- (ArcaneBlast.lua so far) with its own settings under MageUtilitiesDB.
local ADDON_NAME, ns = ...
local PREFIX = "|cffffc740Mage Utilities:|r "
local T = ns.Theme

local MODULES = { ns.ArcaneBlast }

local db
local isMage = false

local function Print(msg)
    print(PREFIX .. msg)
end

---------------------------------------------------------------------------
-- Saved settings and start-up
---------------------------------------------------------------------------
local frame = CreateFrame("Frame")
frame:RegisterEvent("ADDON_LOADED")
frame:RegisterEvent("PLAYER_LOGIN")
frame:SetScript("OnEvent", function(self, event, name)
    if event == "ADDON_LOADED" and name == ADDON_NAME then
        MageUtilitiesDB = MageUtilitiesDB or {}
        db = MageUtilitiesDB
        for _, m in ipairs(MODULES) do
            db[m.key] = db[m.key] or {}
            for k, v in pairs(m.defaults) do
                if db[m.key][k] == nil then db[m.key][k] = v end
            end
        end
        self:UnregisterEvent("ADDON_LOADED")
    elseif event == "PLAYER_LOGIN" then
        local _, class = UnitClass("player")
        isMage = (class == "MAGE")
        if isMage then
            for _, m in ipairs(MODULES) do m.Init(db[m.key]) end
        end
    end
end)

---------------------------------------------------------------------------
-- Settings window
---------------------------------------------------------------------------
local window
local function ShowWindow()
    if not isMage then
        Print("these tools only run on mages.")
        return
    end
    if not window then
        local ab, AB = db.arcaneBlast, ns.ArcaneBlast
        window = T.MakeWindow("MageUtilitiesWindow", 320, 300, "Mage Utilities", "Interface\\Icons\\Spell_Arcane_Blast")
        window:SetPoint("CENTER")
        T.MakeMovable(window)
        window.sub:SetText("Arcane Blast tracker")

        local checks = {}
        local function Check(label, key, y)
            local cb = T.MakeCheck(window, label)
            cb:SetPoint("TOPLEFT", 18, y)
            cb.onClick = function(_, on)
                ab[key] = on
                AB.Update()
            end
            checks[key] = cb
        end
        Check("Show the tracker", "enabled", -78)
        Check("Lock position (untick to drag it)", "locked", -102)
        Check("Show empty pips with no stacks", "alwaysShow", -126)
        Check("Show the time left", "showTimer", -150)
        Check("Play a sound at 4 stacks", "sound", -174)

        local scale = T.MakeSlider(window, "Size", 284, 50, 200, "%", function(v)
            ab.scale = v
            AB.Update()
        end)
        scale:SetPoint("TOPLEFT", 18, -200)

        local reset = T.TextButton(window, "Reset position")
        reset:SetWidth(110)
        reset:SetPoint("BOTTOMLEFT", 14, 14)
        reset:SetScript("OnClick", AB.ResetPosition)

        local done = T.TextButton(window, "Done")
        done:SetWidth(80)
        done:SetPoint("BOTTOMRIGHT", -14, 14)
        done:SetScript("OnClick", function() window:Hide() end)

        window:SetScript("OnShow", function()
            for key, cb in pairs(checks) do cb:SetChecked(ab[key]) end
            scale:SetValue(ab.scale or 100)
        end)
        window:Hide()
    end
    window:SetShown(not window:IsShown())
end

---------------------------------------------------------------------------
-- Slash commands
---------------------------------------------------------------------------
SLASH_MAGEUTILITIES1 = "/mageutilities"
SLASH_MAGEUTILITIES2 = "/mageutils"
SlashCmdList.MAGEUTILITIES = function(msg)
    local cmd = (msg or ""):lower():match("^%s*(%S*)")
    local ab, AB = db.arcaneBlast, ns.ArcaneBlast
    if cmd == "" or cmd == "config" then
        ShowWindow()
    elseif not isMage then
        Print("these tools only run on mages.")
    elseif cmd == "lock" or cmd == "unlock" then
        ab.locked = (cmd == "lock")
        AB.Update()
        Print(ab.locked and "tracker locked" or "tracker unlocked: drag it, then /mageutils lock")
    elseif cmd == "reset" then
        AB.ResetPosition()
        Print("tracker moved back to the middle")
    elseif cmd == "status" then
        Print("Arcane Blast: " .. AB.Status())
    elseif cmd == "debug" then
        AB.Debug(Print)
    else
        Print("/mageutils (settings) | lock | unlock | reset | status | debug")
    end
end

-- ICC-Addons minimap button (see Theme.lua)
select(2, ...).Theme.AddLauncher({
    name = "Mage Utilities",
    icon = "Interface\\Icons\\Spell_Arcane_Blast",
    desc = "Arcane Blast stack tracker",
    onClick = function() SlashCmdList.MAGEUTILITIES("") end,
})
