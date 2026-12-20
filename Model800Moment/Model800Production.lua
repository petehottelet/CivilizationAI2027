-- A construction event, never a census of existing or newly acquired units.
local CLAIM = "A27_T800_WORLD_FIRST_V1"
local CARD = "A27_T800_CARD_V1"
local scoring = false

local function publish(entry)
    local notice = GameInfo.Types.NOTIFICATION_A27_MOMENT_T800
    for _, id in ipairs(PlayerManager.GetAliveMajorIDs()) do
        local viewer = Players[id]
        if viewer:IsHuman() then
            -- A witness sees the world event but learns no hidden city, site or leader.
            local built = id == entry.owner
            viewer:SetProperty(CARD, {
                turn = entry.turn, era = entry.era, score = built and entry.score or 0,
            })
            if notice and NotificationManager and ParameterTypes then
                local message = built and "LOC_A27_T800_BUILDER" or "LOC_A27_T800_WITNESS"
                pcall(NotificationManager.SendNotification, id, notice.Hash, {
                    [ParameterTypes.SUMMARY] = Locale.Lookup("LOC_A27_MOMENT_T800"),
                    [ParameterTypes.MESSAGE] = Locale.Lookup(message),
                })
            end
        end
    end
end

local function tryAward()
    if scoring then return end
    local entry = Game:GetProperty(CLAIM)
    if type(entry) ~= "table" or entry.awarded ~= false then return end
    local eras = Game.GetEras and Game.GetEras()
    if not eras or not eras.ChangePlayerEraScore then return end
    scoring = true
    local ok, result = pcall(eras.ChangePlayerEraScore, eras, entry.owner, entry.score)
    scoring = false
    if not ok or result == false then return end
    entry.awarded = true
    Game:SetProperty(CLAIM, entry)
    publish(entry)
end

local function completed(playerID, cityID, order, item, canceled)
    -- ORDER_TRAIN = 0. Buildings and units can have the same database index.
    if order ~= 0 or canceled == true or canceled == 1 then return end
    local unit = GameInfo.Units[item]
    if not unit or unit.UnitType ~= "UNIT_A27_T800" or Game:GetProperty(CLAIM) ~= nil then return end
    local player = Players[playerID]
    if not player or not player:IsAlive() or not player:IsMajor()
        or not player:GetCities():FindID(cityID) then return end
    local config = PlayerConfigurations and PlayerConfigurations[playerID]
    if config and config:GetCivilizationTypeName() == "CIVILIZATION_A27_CITY01" then return end

    -- Reserve the world first before calling the scoring API, even on a busy turn.
    local eras = Game.GetEras and Game.GetEras()
    Game:SetProperty(CLAIM, {
        owner = playerID, turn = Game.GetCurrentGameTurn(), awarded = false,
        era = eras and eras.GetCurrentEra and eras:GetCurrentEra(),
        score = GameInfo.Moments.MOMENT_A27_T800.EraScore,
    })
    tryAward()
end

Events.CityProductionCompleted.Add(completed)
GameEvents.OnGameTurnStarted.Add(tryAward)
