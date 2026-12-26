-- A supervised city order is independent of the AI network and the empire's policy.
-- The gameplay script is the only writer. UI and gameplay validate the same snapshot.
A27Governor = {
    PROPERTY = "A27_CITY_GOVERNOR_V1",
    MODES = {"BALANCED", "GROWTH", "INDUSTRY", "SCIENCE", "CULTURE", "ECONOMY", "FAITH", "MILITARY"},
}
local G = A27Governor

local function Valid(mode)
    for _, name in ipairs(G.MODES) do
        if mode == name then return true end
    end
    return false
end

function G.Read(city)
    local order = city:GetProperty(G.PROPERTY)
    if type(order) == "table" and order.version == 1 and order.owner == city:GetOwner()
        and order.id == city:GetID() and order.x == city:GetX() and order.y == city:GetY()
        and Valid(order.mode) then return order.mode end
    return nil
end

function G.Stage(player)
    if not player or not player:IsAlive() or not player:IsMajor() or not player:IsHuman()
        or player:GetProperty("A27_SAVE_BLOCKED") == 1 then return nil end
    local state = A27Core.Read(player:GetProperty(A27Core.PROPERTY),
        player:GetProperty(A27Core.LEGACY_PROPERTY))
    if state and state.stage >= A27Core.STAGES.AGENTIC then return state.stage end
end

function G.Network(city)
    local v = city:GetProperty("A27_AUTONOMOUS")
    return (tonumber(v) or 0) == 1
end

-- A turn can start before the report has published its save compatibility flag.
function G.Ready()
    for _, id in ipairs(PlayerManager.GetAliveMajorIDs()) do
        local player = Players[id]
        if not A27Core.Read(player:GetProperty(A27Core.PROPERTY),
            player:GetProperty(A27Core.LEGACY_PROPERTY)) then return false end
    end
    return true
end

function G.Order(playerID, params)
    local player = Players[playerID]
    if type(params) ~= "table" or params.Turn ~= Game.GetCurrentGameTurn()
        or type(params.CityID) ~= "number" or params.CityID % 1 ~= 0
        or not G.Stage(player) or not player:IsTurnActive() or not G.Ready() then return false end
    local city = player:GetCities():FindID(params.CityID)
    if not city or city:GetOwner() ~= playerID or city:GetX() ~= params.X
        or city:GetY() ~= params.Y then return false end
    if params.Mode == "MANUAL" then
        city:SetProperty(G.PROPERTY, nil)
    elseif Valid(params.Mode) and not G.Network(city) then
        city:SetProperty(G.PROPERTY, {version = 1, owner = playerID, id = city:GetID(),
            x = city:GetX(), y = city:GetY(), mode = params.Mode})
    else
        return false
    end
    return true
end

return G
