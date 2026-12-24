-- Arcane Blast tracker
-- Shows how many Arcane Blast stacks you have (the debuff stacks up to 4)
-- as a row of pips, with a bar for the time left before they drop off.
-- The pips turn gold at 4 stacks.
local _, ns = ...
local T = ns.Theme

local MAX = 4
local AB_NAME = "Arcane Blast"
local ARCANE = { 0.62, 0.45, 1.00 }
local PIP, GAP = 24, 4
local WIDTH = MAX * PIP + (MAX - 1) * GAP

local M = {
    key = "arcaneBlast",
    defaults = {
        enabled = true,
        locked = true,
        alwaysShow = false, -- show the empty pips with no stacks
        showTimer = true,
        sound = true,       -- play a sound on reaching 4 stacks
        scale = 100,
    },
}
ns.ArcaneBlast = M

local db
local frame, pips, bar, timeText, hint
local stacks, duration, expires = 0, 0, 0

-- Returns v unless it's a secret value, which can't be compared.
local function Plain(v)
    if issecretvalue and issecretvalue(v) then return nil end
    return v
end

-- Reads aura i on you. Returns exists, then name, stacks, duration,
-- expiration, spellId, each nil if it's a secret value.
local function ReadAura(i, filter)
    local getAura = C_UnitAuras and C_UnitAuras.GetAuraDataByIndex
    if getAura then
        local a = getAura("player", i, filter)
        if not a then return false end
        return true, Plain(a.name), Plain(a.applications), Plain(a.duration), Plain(a.expirationTime), Plain(a.spellId)
    end
    local fn = (filter == "HARMFUL") and UnitDebuff or UnitBuff
    if not fn then return false end
    local nm, _, c, _, du, ex, _, _, _, id = fn("player", i)
    if not nm then return false end
    return true, Plain(nm), Plain(c), Plain(du), Plain(ex), Plain(id)
end

-- If an aura's name came back secret, the aura list can't be trusted and
-- the tracker counts your casts instead.
local sawSecret = false

-- Finds Arcane Blast on you (debuff first, then buff): stacks, duration, expiration.
local function Scan()
    sawSecret = false
    for _, filter in ipairs({ "HARMFUL", "HELPFUL" }) do
        local ok, n, d, e = pcall(function()
            for i = 1, 40 do
                local exists, name, count, du, ex = ReadAura(i, filter)
                if not exists then break end
                if name == nil then sawSecret = true end
                if name == AB_NAME then
                    count = tonumber(count) or 0
                    if count < 1 then count = 1 end
                    return math.min(count, MAX), tonumber(du) or 0, tonumber(ex) or 0
                end
            end
        end)
        if ok and n then return n, d, e end
        if not ok then sawSecret = true end
    end
    return 0, 0, 0
end

-- Cast counting, used when the aura can't be read
-- Used until the real duration is seen out of combat (then saved).
local DEFAULT_DURATION = 18
local learnedDuration -- the debuff's real duration, once seen
local castStacks, castExpires = 0, 0
local lastCast = "none yet"

local function SpellName(id)
    local name
    if C_Spell and C_Spell.GetSpellName then
        name = C_Spell.GetSpellName(id)
    elseif GetSpellInfo then
        name = GetSpellInfo(id)
    end
    return Plain(name)
end

-- Arcane Blast spell IDs. Known ones from other versions to start with;
-- the IDs actually cast are learned (and saved) whenever the name can be read.
local AB_IDS = { [30451] = true, [42894] = true, [42896] = true, [42897] = true, [400574] = true }

local function OnCast(spellID)
    local id = Plain(spellID)
    local name = id and SpellName(id)
    lastCast = tostring(name) .. " (" .. tostring(id) .. ")"
    if name == AB_NAME and id then
        AB_IDS[id] = true
        db.spellIDs = db.spellIDs or {}
        db.spellIDs[id] = true
    elseif not (id and AB_IDS[id]) then
        return
    end
    -- The effect lasts a fixed time from its first application; later
    -- casts add stacks without refreshing it.
    local now = GetTime()
    if now >= castExpires then
        castStacks = 0
        castExpires = now + (learnedDuration or DEFAULT_DURATION)
    end
    castStacks = math.min(castStacks + 1, MAX)
end

-- Stacks from the aura when it can be read; otherwise (aura names secret,
-- or the Arcane Blast aura never seen) from counting casts.
local auraSeen = false
local source = "aura"
local function Current()
    local n, d, e = Scan()
    if n > 0 then
        auraSeen = true
        if d > 0 and d ~= learnedDuration then
            learnedDuration = d
            db.duration = d
        end
        castStacks, castExpires = n, e
        source = "aura"
        return n, d, e
    end
    if sawSecret or not auraSeen then
        source = "casts"
        if castStacks > 0 and GetTime() < castExpires then
            return castStacks, learnedDuration or DEFAULT_DURATION, castExpires
        end
    else
        source = "aura"
    end
    return 0, 0, 0
end

---------------------------------------------------------------------------
-- Display
---------------------------------------------------------------------------
local function Paint()
    if not frame then return end
    local unlocked = not db.locked
    local full = stacks >= MAX
    local c = full and T.C.accent or ARCANE
    for i = 1, MAX do
        local p = pips[i]
        if i <= stacks then
            p.fill:SetColorTexture(c[1], c[2], c[3], 1)
            p.fill:Show()
            p:SetBackdropBorderColor(c[1], c[2], c[3], 1)
        else
            p.fill:Hide()
            local b = T.C.border
            p:SetBackdropBorderColor(b[1], b[2], b[3], 1)
        end
    end
    local timing = db.showTimer and stacks > 0 and duration > 0
    bar:SetShown(timing)
    timeText:SetShown(timing)
    if timing then bar:SetStatusBarColor(c[1], c[2], c[3], 1) end
    hint:SetShown(unlocked)
    frame:EnableMouse(unlocked)
    frame:SetShown(db.enabled and (stacks > 0 or db.alwaysShow or unlocked))
end

local nextResync = 0
local function OnUpdate()
    if duration <= 0 then return end
    local now = GetTime()
    -- Counting casts but out of combat again: re-read the real debuff
    -- now and then, so the count resyncs and the duration gets learned.
    if source == "casts" and now >= nextResync and not UnitAffectingCombat("player") then
        nextResync = now + 0.5
        stacks, duration, expires = Current()
        Paint()
        if duration <= 0 then return end
    end
    local left = expires - now
    if left <= 0 then
        stacks, duration, expires = Current()
        Paint()
        return
    end
    bar:SetValue(left / duration)
    timeText:SetText(string.format("%.1f", left))
end

local function SavePosition(f)
    local point, _, rel, x, y = f:GetPoint()
    db.point = { point, rel, x, y }
end

local function ApplyPosition()
    frame:ClearAllPoints()
    local p = db.point
    if p then
        frame:SetPoint(p[1], UIParent, p[2], p[3], p[4])
    else
        frame:SetPoint("CENTER", UIParent, "CENTER", 0, -140)
    end
    frame:SetScale((db.scale or 100) / 100)
end

local function Build()
    frame = CreateFrame("Frame", "MageUtilitiesArcaneBlast", UIParent)
    frame:SetSize(WIDTH, PIP + 12)
    frame:SetFrameStrata("MEDIUM")
    T.MakeMovable(frame, SavePosition)

    pips = {}
    for i = 1, MAX do
        local p = CreateFrame("Frame", nil, frame, "BackdropTemplate")
        T.Flat(p, { 0, 0, 0, 0.55 })
        p:SetSize(PIP, PIP)
        p:SetPoint("TOPLEFT", (i - 1) * (PIP + GAP), 0)
        p.fill = p:CreateTexture(nil, "ARTWORK")
        p.fill:SetPoint("TOPLEFT", 3, -3)
        p.fill:SetPoint("BOTTOMRIGHT", -3, 3)
        pips[i] = p
    end

    bar = CreateFrame("StatusBar", nil, frame)
    bar:SetStatusBarTexture(T.WHITE)
    bar:SetMinMaxValues(0, 1)
    bar:SetSize(WIDTH, 4)
    bar:SetPoint("TOPLEFT", 0, -(PIP + 5))
    local bg = T.Fill(bar, "BACKGROUND", { 1, 1, 1, 0.08 })
    bg:SetAllPoints()

    timeText = T.FS(frame, 11, T.C.dim)
    timeText:SetPoint("LEFT", frame, "TOPRIGHT", 6, -PIP / 2)

    hint = T.FS(frame, 10, T.C.accent)
    hint:SetPoint("BOTTOM", frame, "TOP", 0, 4)
    hint:SetText("Arcane Blast: drag to move")

    frame:SetScript("OnUpdate", OnUpdate)
    ApplyPosition()
end

local function Refresh()
    local before = stacks
    stacks, duration, expires = Current()
    if db.sound and stacks >= MAX and before < MAX and PlaySound then
        pcall(PlaySound, (SOUNDKIT and SOUNDKIT.RAID_WARNING) or 8959)
    end
    Paint()
end

---------------------------------------------------------------------------
-- Module hooks, called by MageUtilities.lua
---------------------------------------------------------------------------
function M.Init(moduleDB)
    db = moduleDB
    learnedDuration = db.duration
    for id in pairs(db.spellIDs or {}) do AB_IDS[id] = true end
    Build()
    local ev = CreateFrame("Frame")
    if ev.RegisterUnitEvent then
        ev:RegisterUnitEvent("UNIT_AURA", "player")
    else
        ev:RegisterEvent("UNIT_AURA")
    end
    ev:RegisterEvent("PLAYER_ENTERING_WORLD")
    ev:RegisterEvent("UNIT_SPELLCAST_SUCCEEDED")
    ev:RegisterEvent("PLAYER_REGEN_ENABLED")
    ev:SetScript("OnEvent", function(_, event, unit, ...)
        if (event == "UNIT_AURA" or event == "UNIT_SPELLCAST_SUCCEEDED") and unit ~= "player" then return end
        if event == "UNIT_SPELLCAST_SUCCEEDED" then
            -- (unit, castGUID, spellID) on current clients, (unit, name, rank, lineID, spellID) on old ones
            local a2, a3, _, a5 = ...
            pcall(OnCast, type(a5) == "number" and a5 or a3)
        end
        Refresh()
    end)
    Refresh()
end

-- Redraws after a setting changes
function M.Update()
    if not frame then return end
    ApplyPosition()
    Refresh()
end

function M.ResetPosition()
    db.point = nil
    M.Update()
end

function M.Status()
    return stacks .. "/" .. MAX .. " stacks (from " .. source .. ")"
end

-- Prints what the game reports for your auras, to see why stacks aren't found
function M.Debug(out)
    local function S(v) return v == nil and "|cffff6659secret/nil|r" or tostring(v) end
    out("Arcane Blast: " .. M.Status() .. ", last cast: " .. lastCast)
    out("Debuff duration: " .. (learnedDuration and (learnedDuration .. "s (learned)") or (DEFAULT_DURATION .. "s (guess, not learned yet)")))
    for _, filter in ipairs({ "HARMFUL", "HELPFUL" }) do
        local count = 0
        for i = 1, 40 do
            local ok, exists, name, c, d, _, id = pcall(ReadAura, i, filter)
            if not ok then out(filter .. " " .. i .. ": error " .. tostring(exists)); break end
            if not exists then break end
            count = count + 1
            out(filter .. " " .. i .. ": " .. S(name) .. "  stacks " .. S(c) .. "  dur " .. S(d) .. "  id " .. S(id))
        end
        if count == 0 then out(filter .. ": none") end
    end
end
