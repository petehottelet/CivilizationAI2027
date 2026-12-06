-- Shared read helpers and gameplay-authoritative cosmetic purchases.
-- Unlocks belong to the individual unit and survive saves and capture.
A27Glow = {
    PROPERTY = "A27_GLOW_V1", BASE_COST = 100,
    ORDER = {"DEFAULT", "RED", "BLUE", "YELLOW", "GREEN"},
    COLORS = {
        RED = {255, 75, 75}, BLUE = {75, 155, 255},
        YELLOW = {255, 220, 65}, GREEN = {80, 225, 110},
        PURPLE = {185, 105, 255}, AMBER = {255, 170, 55},
        CYAN = {90, 225, 255}, WHITE = {235, 245, 255},
    },
    -- Explicit eligibility: armor paint and ordinary camera lenses are not glow.
    UNITS = {
        UNIT_A27_HUMANOID_WORKER = "WHITE",
        UNIT_A27_PRECISION_DRONE = "CYAN",
        UNIT_A27_SUPPRESSOR = "AMBER",
        UNIT_A27_AUTONOMOUS_ARMOR = "AMBER",
        UNIT_A27_HUNTER_INTERCEPTOR = "AMBER",
        UNIT_A27_T800 = "RED",
        UNIT_A27_COORDINATION_FRAME = "PURPLE",
        UNIT_A27_ADAPTIVE_SIEGE = "PURPLE",
        UNIT_A27_SI_DRAGON = "PURPLE",
        UNIT_A27_SI_SUPPRESSOR = "PURPLE",
        UNIT_A27_SI_AUTONOMOUS_ARMOR = "PURPLE",
        UNIT_A27_SI_HUNTER_INTERCEPTOR = "PURPLE",
        UNIT_A27_SI_AERIAL_HUNTER_KILLER = "PURPLE",
        UNIT_A27_SI_HUNTER_KILLER_TANK = "PURPLE",
        UNIT_A27_PATHFINDER_SCOUT = "CYAN",
        UNIT_A27_ADVANCED_FRAME = "CYAN",
        UNIT_A27_ADVANCED_ARMOR = "CYAN",
        UNIT_A27_AERIAL_HUNTER_KILLER = "RED",
        UNIT_A27_HUNTER_KILLER_TANK = "RED",
        UNIT_A27_AGENTIC_SUBMARINE = "CYAN",
        UNIT_A27_AGI_SUBMARINE = "AMBER",
        UNIT_A27_SI_SUBMARINE = "PURPLE",
    },
}
local G = A27Glow

local function Integer(value)
    return type(value) == "number" and value >= 0 and value < math.huge and value % 1 == 0
end

function G.UnitType(unit)
    local kind = unit and (unit.GetUnitType and unit:GetUnitType() or unit:GetType())
    local row = kind and GameInfo.Units[kind]
    return row and row.UnitType or nil
end

function G.Default(unit)
    return G.UNITS[G.UnitType(unit)]
end

function G.Art(unit)
    -- The sealed-visor replacement has no accepted color variants.
    if G.UnitType(unit) == "UNIT_A27_SI_SUPPRESSOR" then return nil end
    local rows = GameInfo.A27_UnitGlowArt
    local row = G.Default(unit) and rows and rows[G.UnitType(unit)]
    if row and (row.Verified == 1 or row.Verified == true)
        and type(row.MemberType) == "string" and row.MemberType ~= "" then return row end
end

function G.ColorAllowed(color)
    return color == "DEFAULT" or color == "RED" or color == "BLUE"
        or color == "YELLOW" or color == "GREEN"
end

function G.Canonical(unit, color)
    return color == G.Default(unit) and "DEFAULT" or color
end

function G.Read(unit)
    local state = {version = 1, revision = 0, color = "DEFAULT", owned = {}}
    if not G.Default(unit) then return state end
    local saved = unit:GetProperty(G.PROPERTY)
    if type(saved) ~= "table" or saved.version ~= 1 then return state end
    if Integer(saved.revision) then state.revision = saved.revision end
    if type(saved.owned) == "table" then
        for _, color in ipairs(G.ORDER) do
            if color ~= "DEFAULT" and saved.owned[color] == true then state.owned[color] = true end
        end
    end
    if G.ColorAllowed(saved.color) then
        local color = G.Canonical(unit, saved.color)
        if color == "DEFAULT" or state.owned[color] then state.color = color end
    end
    return state
end

function G.Owns(unit, state, color)
    return G.Canonical(unit, color) == "DEFAULT" or state.owned[color] == true
end

function G.Cost()
    local row = GameInfo.GameSpeeds[GameConfiguration.GetGameSpeedType()]
    local multiplier = row and tonumber(row.CostMultiplier) or 100
    if not multiplier or multiplier <= 0 or multiplier == math.huge then multiplier = 100 end
    return math.max(1, math.floor(G.BASE_COST * multiplier / 100 + .5))
end

function G.Price(unit, state, color)
    return G.Owns(unit, state, color) and 0 or G.Cost()
end

function G.Purchase(playerID, parameters)
    if type(parameters) ~= "table" or not Integer(parameters.UnitID)
        or not Integer(parameters.Revision) or not G.ColorAllowed(parameters.Color) then return false end
    local player = Players[playerID]
    if not player or not player:IsAlive() or not player:IsHuman()
        or not player:IsTurnActive() then return false end
    local unit = player:GetUnits():FindID(parameters.UnitID)
    if not unit or unit:GetOwner() ~= playerID or not G.Default(unit)
        or parameters.UnitType ~= G.UnitType(unit) or not G.Art(unit) then return false end
    local state = G.Read(unit)
    -- A delayed request cannot overwrite a newer choice or buy a second color.
    if parameters.Revision ~= state.revision then return false end
    local color = G.Canonical(unit, parameters.Color)
    if state.color == color then return true end
    local cost = G.Price(unit, state, color)
    local treasury = player:GetTreasury()
    if not treasury or (cost > 0 and treasury:GetGoldBalance() < cost) then return false end
    if cost > 0 then treasury:ChangeGoldBalance(-cost) end
    if color ~= "DEFAULT" then state.owned[color] = true end
    state.color, state.revision = color, state.revision + 1
    unit:SetProperty(G.PROPERTY, state)
    return true
end

return G
