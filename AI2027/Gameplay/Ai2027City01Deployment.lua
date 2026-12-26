-- Shared by the Awakening and ordinary gameplay script contexts.
A27City01Deployment = {}
local D = A27City01Deployment
local MISSING = "A27_CITY01_OPENING_MISSING"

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
