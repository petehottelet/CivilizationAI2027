-- Shared by the Awakening and ordinary gameplay script contexts.
A27City01Deployment = {}
local D = A27City01Deployment
local MISSING = "A27_CITY01_OPENING_MISSING"

local COLONY_VARIANTS = {
    "BUILDING_A27_CITY01_COLONY_CROWN",
    "BUILDING_A27_CITY01_COLONY_SPIRE",
    "BUILDING_A27_CITY01_COLONY_GATE",
    "BUILDING_A27_CITY01_COLONY_HALO",
}

-- Keep the original four labels as the first sign set on each skyline.
-- Look for an explicit sign marker before a legacy unsuffixed marker.
local COLONY_MARKERS, BASE_MARKERS = {}, {}
for _, base in ipairs(COLONY_VARIANTS) do
    for i = 1, 4 do
        local marker = base .. "_H" .. i
        COLONY_MARKERS[#COLONY_MARKERS + 1] = marker
        BASE_MARKERS[marker] = base
    end
    COLONY_MARKERS[#COLONY_MARKERS + 1] = base
    BASE_MARKERS[base] = base
end
local DISPLAY = "A27_CITY01_COLONY_MARKER"

local function SyncSeed()
    if GameConfiguration and GameConfiguration.GetValue then
        local ok, seed = pcall(GameConfiguration.GetValue, "GAME_SYNC_RANDOM_SEED")
        if ok and type(seed) == "number" then return math.floor(seed) end
    end
    return 0
end

local function Projection(city, base, seed)
    -- The plot never changes on a transfer. Mix both coordinates with the
    -- synchronized seed independently of founding order or the gameplay RNG.
    local v = (seed % 32749 + city:GetX() * 1031 + city:GetY() * 2029) % 32749
    local index = ((v * (v + 1777) + 104729) % 32749) % 5
    if index == 0 then return base end
    local marker = base .. "_H" .. index
    return GameInfo.Buildings[marker] and marker or base
end

local CAPITAL_STAGES = {
    "BUILDING_A27_CITY01_STAGE_1",
    "BUILDING_A27_CITY01_STAGE_2",
    "BUILDING_A27_CITY01_STAGE_3",
}

local function SetCapitalStage(city, setBuilding, stage)
    for i, marker in ipairs(CAPITAL_STAGES) do
        if i ~= stage then setBuilding(city, marker, false) end
    end
    if stage then setBuilding(city, CAPITAL_STAGES[stage], true) end
end

-- Only the original City 01 calls this. Awakening and the emergent city
-- start fully grown. Custom games pass their current growth stage.
function D.ClearColonyVariants(city, setBuilding, stage)
    for _, marker in ipairs(COLONY_MARKERS) do
        if GameInfo.Buildings[marker] then setBuilding(city, marker, false) end
    end
    if city:GetProperty(DISPLAY) then city:SetProperty(DISPLAY, nil) end
    SetCapitalStage(city, setBuilding, stage or 3)
end

-- The property distinguishes a saved first sign set from a pre-hologram city.
-- It also restores the assignment if a transfer stripped the hidden building.
function D.EnsureColonyVariant(city, playerID, setBuilding)
    SetCapitalStage(city, setBuilding, nil)
    local buildings = city:GetBuildings()
    local saved = city:GetProperty(DISPLAY)
    local selected
    if BASE_MARKERS[saved] and GameInfo.Buildings[saved] then selected = saved end
    local existing = {}
    for _, marker in ipairs(COLONY_MARKERS) do
        local row = GameInfo.Buildings[marker]
        if row and buildings:HasBuilding(row.Index) then
            existing[#existing + 1] = marker
            if not selected then
                if BASE_MARKERS[marker] == marker then
                    selected = Projection(city, marker, SyncSeed())
                else
                    selected = marker
                end
            end
        end
    end
    local key, seq
    if not selected then
        -- Only a newly assigned skyline advances the four-city sequence.
        key = "A27_CITY01_COLONY_SEQ_" .. tostring(playerID)
        local prior = Game:GetProperty(key)
        local seed = SyncSeed()
        seq = tonumber(prior) or seed % #COLONY_VARIANTS
        selected = Projection(city, COLONY_VARIANTS[seq % #COLONY_VARIANTS + 1], seed)
    end
    local row = GameInfo.Buildings[selected]
    if not row then return false end
    if not buildings:HasBuilding(row.Index)
        or (buildings.IsPillaged and buildings:IsPillaged(row.Index)) then
        if not setBuilding(city, selected, true) then return false end
    end
    -- Keep the previous skyline if the replacement cannot be created yet.
    for _, marker in ipairs(existing) do
        if marker ~= selected then setBuilding(city, marker, false) end
    end
    if saved ~= selected then city:SetProperty(DISPLAY, selected) end
    if key then Game:SetProperty(key, seq + 1) end
    return true
end

local function AtPlot(units, index, x, y)
    for _, unit in units:Members() do
        if unit:GetType() == index and unit:GetX() == x and unit:GetY() == y then
            return unit
        end
    end
end

-- Black Death and Civ Royale use the numeric index with PlayerUnits:Create.
-- Australia's UnitManager.InitUnit takes the unit type string instead.
function D.CreateAt(playerID, name, x, y)
    local row = GameInfo.Units[name]
    if not row or row.Index == nil then return nil end
    local units = Players[playerID]:GetUnits()
    if units.Create then
        local ok, unit = pcall(units.Create, units, row.Index, x, y)
        if ok and unit then return unit end
        -- Never issue a second grant if the first call mutated the map.
        unit = AtPlot(units, row.Index, x, y)
        if unit then return unit end
    end
    if UnitManager and UnitManager.InitUnit then
        local ok, unit = pcall(UnitManager.InitUnit, playerID, name, x, y)
        if ok and unit then return unit end
        return AtPlot(units, row.Index, x, y)
    end
end

local function OpenLand(plot, playerID)
    local owner = plot:GetOwner()
    if owner ~= -1 and owner ~= playerID then return false end
    if plot:IsWater() or plot:IsImpassable() or (plot.IsCity and plot:IsCity())
        or (plot.IsMountain and plot:IsMountain())
        or (plot.IsNaturalWonder and plot:IsNaturalWonder())
        or (plot.GetDistrictType and (plot:GetDistrictType() or -1) >= 0) then
        return false
    end
    -- Arc Line improvements can host units. Use the native plot directly,
    -- without relying on a desktop Lua global table in the gameplay context.
    return not (plot.IsUnit and plot:IsUnit())
        and not (plot.GetUnitCount and (plot:GetUnitCount() or 0) > 0)
end

function D.SpawnNear(playerID, name, cx, cy, opening)
    if not GameInfo.Units[name] or not Map or not Map.GetPlot then return nil end
    local rings = {{}, {}, {}}
    for dx = -3, 3 do
        for dy = -3, 3 do
            local plot = Map.GetPlot(cx + dx, cy + dy)
            if plot then
                local ring = rings[Map.GetPlotDistance(cx, cy, plot:GetX(), plot:GetY())]
                if ring and OpenLand(plot, playerID) then ring[#ring + 1] = plot end
            end
        end
    end
    -- Keep the last adjacent hex for the player's choice on crowded starts.
    local reserved = opening and #rings[1] > 0 and table.remove(rings[1])
    for _, ring in ipairs(rings) do
        for _, plot in ipairs(ring) do
            local unit = D.CreateAt(playerID, name, plot:GetX(), plot:GetY())
            if unit then return unit end
        end
    end
    if reserved then return D.CreateAt(playerID, name, reserved:GetX(), reserved:GetY()) end
end

local function Describe(name, unit)
    if not unit then return name .. " failed" end
    return name .. "@(" .. unit:GetX() .. "," .. unit:GetY() .. ")"
end

-- Only failed grants are retried. Never infer a missing grant from a later
-- combat loss, a spent worker or an Overseer on its recharge cooldown.
function D.Opening(playerID, x, y, roster, retryRoster)
    local player = Players[playerID]
    local pending = roster or player:GetProperty(MISSING)
    if type(pending) ~= "table" or #pending == 0 then return end
    -- Drop discontinued grants from older saves without removing any deployed units.
    if retryRoster and not roster then
        local allowed, retained = {}, {}
        for _, name in ipairs(retryRoster) do allowed[name] = true end
        for _, name in ipairs(pending) do
            if allowed[name] then retained[#retained + 1] = name end
        end
        if #retained < #pending then
            player:SetProperty(MISSING, #retained > 0 and retained or nil)
            pending = retained
        end
    end
    local missing, results = {}, {}
    for _, name in ipairs(pending) do
        local unit = D.SpawnNear(playerID, name, x, y, true)
        if not unit then missing[#missing + 1] = name end
        results[#results + 1] = Describe(name, unit)
    end
    if roster or #missing < #pending then
        player:SetProperty(MISSING, #missing > 0 and missing or nil)
        print("[A27City01] opening " .. (#pending - #missing) .. "/" .. #pending
            .. " " .. table.concat(results, " "))
    end
    return #missing == 0
end

function D.Choose(playerID, hero, name, x, y)
    local unit = D.SpawnNear(playerID, name, x, y)
    print("[A27City01] Archon " .. hero .. " " .. Describe(name, unit))
    if not unit then return false end
    -- Publish the identity before clearing pending. A property-change listener
    -- can run before the UI unit collection has received the new unit.
    Game:SetProperty("A27_CITY01_MODE_HERO", hero)
    Game:SetProperty("A27_CITY01_HERO_UNIT_ID", unit:GetID())
    Game:SetProperty("A27_CITY01_HERO_CHOSEN", 1)
    Game:SetProperty("A27_CITY01_HERO_PENDING", 0)
    return true
end
