-- My Addon
-- One or two lines about what the addon does and how.

local ADDON_NAME, ns = ...
local PREFIX = "|cffffc740My Addon:|r "

-- Every ICC-Addons window uses the shared theme in Theme.lua (flat dark
-- panels, thin borders, gold accent). Build windows and controls with it
-- instead of Blizzard templates:
--   T.MakeWindow(name, w, h, title, icon)  window with header and close button
--   T.TextButton / T.MakeChip / T.MakeCheck / T.MakeSlider / T.MakeInput
--   T.Panel / T.Divider / T.MakeScroll / T.FS (text) / T.Tip (tooltip)
local T = ns.Theme

local DEFAULTS = {
    enabled = true,
}

local db

local function Print(msg)
    print(PREFIX .. msg)
end

---------------------------------------------------------------------------
-- Saved settings
---------------------------------------------------------------------------
local frame = CreateFrame("Frame")
frame:RegisterEvent("ADDON_LOADED")
frame:SetScript("OnEvent", function(self, event, name)
    if event == "ADDON_LOADED" and name == ADDON_NAME then
        MyAddonDB = MyAddonDB or {}
        db = MyAddonDB
        for k, v in pairs(DEFAULTS) do
            if db[k] == nil then db[k] = v end
        end
        self:UnregisterEvent("ADDON_LOADED")
    end
end)

---------------------------------------------------------------------------
-- Settings window (an example of the theme; change or remove it)
---------------------------------------------------------------------------
local window

local function ShowWindow()
    if not window then
        window = T.MakeWindow("MyAddonWindow", 320, 150, "My Addon", "Interface\\Icons\\INV_Misc_QuestionMark")
        window:SetPoint("CENTER")
        T.MakeMovable(window)
        window.sub:SetText("Settings")
        local enabled = T.MakeCheck(window, "Enabled")
        enabled:SetPoint("TOPLEFT", 18, -84)
        enabled.onClick = function(_, checked) db.enabled = checked end
        window:SetScript("OnShow", function() enabled:SetChecked(db.enabled) end)
        local done = T.TextButton(window, "Done")
        done:SetWidth(80)
        done:SetPoint("BOTTOMRIGHT", -14, 14)
        done:SetScript("OnClick", function() window:Hide() end)
        window:Hide()
    end
    window:SetShown(not window:IsShown())
end

---------------------------------------------------------------------------
-- Slash commands
---------------------------------------------------------------------------
SLASH_MYADDON1 = "/myaddon"
SlashCmdList.MYADDON = function(msg)
    local cmd = (msg or ""):lower():match("^%s*(%S*)")
    if cmd == "config" then
        ShowWindow()
    elseif cmd == "on" or cmd == "off" then
        db.enabled = (cmd == "on")
        Print(db.enabled and "enabled" or "disabled")
    else
        Print("status: " .. (db.enabled and "on" or "off"))
        Print("/myaddon on | off | config")
    end
end

-- ICC-Addons minimap button (see Theme.lua)
select(2, ...).Theme.AddLauncher({
    name = "My Addon",
    icon = "Interface\\Icons\\INV_Misc_QuestionMark",
    desc = "One line about what it does",
    onClick = function() SlashCmdList.MYADDON("") end,
})
