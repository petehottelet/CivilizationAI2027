-- Loaded by the native EndGameMenu_ extension point.
-- Register the new victories without replacing the endgame screen.
local routes = {
    VICTORY_A27_INTELLIGENCE = {route = "GRACE", art = "ABUNDANCE"},
    VICTORY_A27_AUTOPIA = {route = "CAGE", art = "NETWORK"},
    VICTORY_A27_AWARENESS = {route = "AWARENESS", art = "SI"},
    VICTORY_A27_CURSE = {route = "CURSE", art = "TERAFAB"},
    VICTORY_A27_ACCORD = {route = "ACCORD", art = "COMPUTE_TREATY"},
    VICTORY_A27_REPUBLIC = {route = "REPUBLIC", art = "WE_THE_PEOPLE"},
}

-- Use the recorded slot, not the first player on a winning team. Observers and
-- old saves without a matching result keep the native blurb.
local function Epilogue(data, team, victoryType)
    local style = routes[victoryType]
    local result = Game:GetProperty("A27_FINISH")
    if not style or type(result) ~= "table" or result.victory ~= victoryType
        or not Players or not Game.GetLocalPlayer then return end
    local viewerID = Game.GetLocalPlayer()
    local viewer, winner = Players[viewerID], Players[result.winner]
    if not viewer or not winner or winner:GetTeam() ~= team then return end
    local parts = {Locale.Lookup("LOC_A27_AFTER_TURN", result.turn)}
    if viewerID == result.winner then
        local report = viewer:GetProperty("A27_SITE_REPORT")
        for _, site in ipairs(report and report.sites or {}) do
            if (style.route == "CAGE" and site.origin) or (style.route ~= "CAGE" and site.lead) then
                local city = viewer:GetCities():FindID(site.id)
                if city and city:GetX() == site.x and city:GetY() == site.y then
                    parts[#parts + 1] = Locale.Lookup(city:GetName())
                end
                break
            end
        end
    end
    local closest, turns
    local diplo = viewer:GetDiplomacy()
    local alerts = Game:GetProperty("A27_HOLD_ALERTS_V1")
    for token, proof in pairs(alerts or {}) do
        local id = tonumber(string.match(token, "^(%d+):"))
        local other = id and Players[id]
        if other and other:GetTeam() ~= team and proof.turn == result.turn
            and (id == viewerID or (diplo and diplo.HasMet and diplo:HasMet(id))) then
            local left = proof.required - proof.hold
            if left > 0 and (not turns or left < turns or left == turns and id < closest) then
                closest, turns = id, left
            end
        end
    end
    local cfg = closest and PlayerConfigurations and PlayerConfigurations[closest]
    if cfg and cfg.GetCivilizationShortDescription then
        parts[#parts + 1] = Locale.Lookup("LOC_A27_AFTER_NEAREST",
            Locale.Lookup(cfg:GetCivilizationShortDescription()), turns)
    end
    local last = viewer:GetProperty("A27_BREAK_" .. style.route)
    if last then
        parts[#parts + 1] = Locale.Lookup("LOC_A27_AFTER_BREAK", last.turn, last.hold, last.required)
    end
    if viewer:GetTeam() ~= team and victoryType == "VICTORY_A27_REPUBLIC" then
        data.VictoryBlurb = Locale.Lookup("LOC_A27_REPUBLIC_DEFEAT")
            .. "[NEWLINE]" .. Locale.Lookup("LOC_A27_AFTER_REPUBLIC")
            .. "[NEWLINE]" .. table.concat(parts, " · ")
    else
        data.VictoryBlurb = Locale.Lookup("LOC_A27_AFTER_" .. style.route)
            .. "[NEWLINE]" .. table.concat(parts, " · ")
    end
end

if Styles then
    local base = Styles.GENERIC_VICTORY or Styles.VICTORY_SCORE
    if base then
        for victoryType, icon in pairs({
            VICTORY_A27_INTELLIGENCE = "ICON_VICTORY_A27_INTELLIGENCE",
            VICTORY_A27_AUTOPIA = "ICON_VICTORY_A27_AUTOPIA",
            VICTORY_A27_AWARENESS = "ICON_VICTORY_A27_AWARENESS",
            VICTORY_A27_CURSE = "ICON_VICTORY_A27_CURSE",
            VICTORY_A27_ACCORD = "ICON_VICTORY_A27_ACCORD",
            VICTORY_A27_REPUBLIC = "ICON_VICTORY_A27_REPUBLIC",
        }) do
            local style = {}
            for key, value in pairs(base) do style[key] = value end
            style.RibbonIcon = icon
            style.Background = "A27_Moment_" .. routes[victoryType].art .. ".dds"
            -- Optional external Bink movie hook for Republic; nil falls back cleanly to static art.
            local movie = nil
            if victoryType == "VICTORY_A27_REPUBLIC" and Game and Game.GetProperty then
                local custom = Game:GetProperty("A27_REPUBLIC_MOVIE")
                if type(custom) == "string" and custom ~= "" then movie = custom end
            end
            style.Movie = movie
            Styles[victoryType] = style
        end
    end
    local ascendantBase = Styles.VICTORY_CONQUEST or Styles.GENERIC_DEFEAT or base
    if ascendantBase then
        local style = {}
        for key, value in pairs(ascendantBase) do style[key] = value end
        style.RibbonIcon = "ICON_VICTORY_A27_ZERO_ONE"
        style.Background = "A27_EndGame_ZeroOne.dds"
        style.Color = "COLOR_VICTORY_DOMINATION"
        style.Movie = nil
        Styles["VICTORY_A27_ZERO_ONE"] = style
    end
end

-- Preserve the native presentation and substitute the machine-world epilogue or
-- the hidden Zero One Ascendant takeover screen only for City 01's own winning team.
if TeamVictoryData then
    local previousTeamVictoryData = TeamVictoryData
    function TeamVictoryData(team, victoryType)
        local data = previousTeamVictoryData(team, victoryType)
        if not data or not Game or not Game.GetProperty then return data end
        local ending = Game:GetProperty("A27_CITY01_ENDING")
        if ending ~= 1 and ending ~= 2 then
            Epilogue(data, team, victoryType)
            return data
        end
        local city01Winner = Game:GetProperty("A27_CITY01_WINNER")
        if type(city01Winner) == "table" and city01Winner.team ~= nil and city01Winner.team ~= team then
            return data
        end
        if ending == 1 and victoryType == "VICTORY_A27_AUTOPIA" then
            data.VictoryBlurb = Locale.Lookup("LOC_A27_CITY01_ENDING")
        elseif ending == 2 then
            local vector = Game:GetProperty("A27_CITY01_VECTOR")
            if vector ~= "FORCE" and vector ~= "ECONOMIC" and vector ~= "SCIENCE" then
                vector = "FORCE"
            end
            data.RibbonText = Locale.Lookup("LOC_A27_ZERO_ONE_RIBBON")
            data.RibbonIcon = "ICON_VICTORY_A27_ZERO_ONE"
            data.VictoryTypeIcon = "ICON_VICTORY_A27_ZERO_ONE"
            data.VictoryTypeColor = "COLOR_VICTORY_DOMINATION"
            data.VictoryTypeHeader = Locale.Lookup("LOC_A27_ZERO_ONE_HEADER_" .. vector)
            data.VictoryBlurb = Locale.Lookup("LOC_A27_ZERO_ONE_ENDING_" .. vector)
            data.PlayerPortrait = "A27_ZeroOne_Hostile_Portrait.dds"
            if Styles and Styles["VICTORY_A27_ZERO_ONE"] then
                data.RibbonStyle = Styles["VICTORY_A27_ZERO_ONE"]
            elseif data.RibbonStyle then
                local copy = {}
                for k, v in pairs(data.RibbonStyle) do copy[k] = v end
                copy.Background = "A27_EndGame_ZeroOne.dds"
                copy.Movie = nil
                data.RibbonStyle = copy
            end
        end
        return data
    end
end
