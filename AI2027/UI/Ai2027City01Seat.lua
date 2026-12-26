-- Each UI context must check the current seat, even during a world-wide bootstrap.
A27City01Seat = {}

function A27City01Seat.IsLocalPlayer()
    local id = Game and Game.GetLocalPlayer and Game.GetLocalPlayer()
    local cfg = id and id >= 0 and PlayerConfigurations and PlayerConfigurations[id]
    return cfg and cfg.GetCivilizationTypeName
        and cfg:GetCivilizationTypeName() == "CIVILIZATION_A27_CITY01" or false
end

function A27City01Seat.IsOpeningTurn()
    if not A27City01Seat.IsLocalPlayer() then return false end
    local start = GameConfiguration and GameConfiguration.GetStartTurn
        and GameConfiguration.GetStartTurn() or 1
    local turn = Game.GetCurrentGameTurn and Game.GetCurrentGameTurn()
    return turn ~= nil and turn <= start
end
