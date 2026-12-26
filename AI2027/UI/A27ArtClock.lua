include("A27Motion")
include("Ai2027City01Names")

local routes = {
    GRACE = "INTELLIGENCE", CAGE = "AUTOPIA", CURSE = "CURSE",
    AWARENESS = "AWARENESS", ACCORD = "ACCORD", ZERO_ONE = "ZERO_ONE",
}
local bound = {}
local paths = {}
local function visible(path)
    local function lookup(key)
        local ok, value = pcall(function() return ContextPtr:LookUpControl(key) end)
        if ok then return value end
    end
    local control = paths[path]
    if not control then
        local direct = path:gsub("^/InGame/[^/]+/", "/InGame/")
        control = lookup(direct) or lookup(path)
        if not control and direct:find("/Ai2027Panel/") then
            control = lookup((direct:gsub("/InGame/", "/InGame/AdditionalUserInterfaces/")))
        end
        paths[path] = control
    end
    if control and control:IsVisible() then return control end
end

-- Bind once per visible subject. The base HUD still owns selection and text.
local function bind(slot, control, key, size, valid)
    local old = bound[slot]
    if old and old.id == key and old.control == control then return end
    if old then
        A27Motion.cancel(old.control, control == nil)
        bound[slot] = nil
    end
    if not control or not key or not A27AnimatedIcons[key] then return end
    bound[slot] = {id = key, control = control}
    A27Motion.play(control, A27City01Names.IconRestoreType(key), size, valid)
    A27City01Names.ApplyIconOverride(control, key, size)
end

local function refresh()
    local production = A27Motion.production(UI.GetHeadSelectedCity())
    local function current()
        return production == A27Motion.production(UI.GetHeadSelectedCity())
    end
    bind("city", visible("/InGame/HUD/CityPanel/ProductionIcon"), production, 80, current)
    local base = "/InGame/PartialScreens/Ai2027Panel/"
    local function choice()
        for route, suffix in pairs(routes) do
            if route ~= "ZERO_ONE" and visible(base .. "VictoryCardSelect_" .. route) then
                return "VICTORY_A27_" .. suffix
            end
        end
    end
    local selected = choice()
    for route, suffix in pairs(routes) do
        local id = "VICTORY_A27_" .. suffix
        local medal = visible(base .. "VictoryCardIcon_" .. route)
        bind(route, medal, id, 38)
    end
    bind("selected", visible(base .. "EndingSelectedIcon"), selected, 64, function() return choice() == selected end)

    local popup = "/InGame/WorldPopups/TechCivicCompletedPopup/"
    local name = visible(popup .. "ResearchName")
    local tech = name and GameInfo.Technologies.TECH_A27_QUANTUM_COMPUTING
    local function matches()
        return tech and name:GetText() == Locale.ToUpper(Locale.Lookup(tech.Name))
    end
    bind("discovery", visible(popup .. "ResearchIcon"), matches() and tech.TechnologyType, 160, matches)
end

-- Read only what the local UI already displays. Keep every meter at its real
-- width and color, and briefly lift its opacity when the value changes.
local cues, badges = {}, {}
local function accent(path, field, delay)
    local control = visible(path)
    local value = control and (field == "text" and control:GetText() or control:GetSizeX())
    local old = cues[path]
    if old and control == old.control and value == old.value then return end
    if old then old.control:SetAlpha(1) end
    if not control then cues[path] = nil; return end
    cues[path] = {control = control, value = value, time = -delay}
end

local function stepCues(dt)
    for _, cue in pairs(cues) do
        if cue.time < 0.8 then
            cue.time = math.min(0.8, cue.time + dt)
            if cue.time >= 0 then
                local crest = math.sin(math.pi * cue.time / 0.8)
                cue.control:SetAlpha(1 - 0.32 * crest * crest)
            end
        end
    end
end

local function badge(slot, context, id)
    local base = "/InGame/AdditionalUserInterfaces/" .. context .. "/"
    local panel, title = visible(base .. slot .. "Panel"), visible(base .. slot .. "Title")
    local icon = badges[slot]
    -- Leave room for the collapse button, including longer localized titles.
    if not panel or not title or title:GetSizeX() + 112 > panel:GetSizeX() then
        if icon then icon:SetHide(true) end
        bind(slot, nil)
        return
    end
    if not icon then
        local instance = {}
        ContextPtr:BuildInstanceForControl("A27Badge", instance, panel)
        icon = instance.Badge
        if not icon then return end
        badges[slot] = icon
    end
    icon:SetHide(false)
    bind(slot, icon, id, 40)
end

local function details()
    local base = "/InGame/PartialScreens/Ai2027Panel/"
    for i, name in ipairs({"Control", "Trust", "Exposure"}) do
        accent(base .. name .. "BarFill", "width", (i - 1) * 0.09)
    end
    for route in pairs(routes) do accent(base .. "VictoryCardBarFill_" .. route, "width", 0) end
    accent(base .. "VictoryAlertIcon", "width", 0)
    accent(base .. "OpenButtonAlert", "text", 0)
    for _, title in ipairs({"AutonomyTitle", "City01Title", "RaceTickerTitle", "AgreementsTitle"}) do
        accent(base .. title, "text", 0)
    end
    for i, name in ipairs({"DEFAULT", "RED", "BLUE", "YELLOW", "GREEN"}) do
        accent("/InGame/AdditionalUserInterfaces/Ai2027GlowPanel/GlowSwatch" .. name,
            "width", (i - 1) * 0.1)
    end
    badge("Tour", "Ai2027_2P4CPanel", "NOTIFICATION_A27_MOMENT_LIVE_AT_ZERO_ONE")
    badge("Patrol", "Ai2027PatrolPanel", "NOTIFICATION_A27_MOMENT_AUTONOMOUS")
end

local function reset()
    for _, cue in pairs(cues) do pcall(function() cue.control:SetAlpha(1) end) end
    for _, icon in pairs(badges) do icon:SetHide(true) end
    bound, paths, cues = {}, {}, {}
end

local elapsed, scan = 0, 0
local function update(dt)
    elapsed, scan = elapsed + dt, scan + dt
    if elapsed < 1 / 24 then return end
    if scan >= 0.25 then
        scan = 0
        if A27Motion.enabled() then
            pcall(refresh)
            pcall(details)
        elseif next(cues) or next(bound) then
            reset()
        end
    end
    if next(cues) then pcall(stepCues, elapsed) end
    LuaEvents.A27ArtPulse(elapsed)
    elapsed = 0
end

Events.LocalPlayerChanged.Add(reset)
ContextPtr:SetInitHandler(function()
    ContextPtr:SetHide(false)
    ContextPtr:SetUpdate(update)
end)
ContextPtr:SetShutdown(function()
    ContextPtr:ClearUpdate()
    Events.LocalPlayerChanged.Remove(reset)
    reset()
    A27Motion.clear()
end)
