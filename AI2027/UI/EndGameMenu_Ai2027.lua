-- Loaded by the native EndGameMenu_ extension point.
-- Register the new victories without replacing the endgame screen.
if Styles then
    local base = Styles.GENERIC_VICTORY or Styles.VICTORY_SCORE
    if base then
        for victoryType, icon in pairs({
            VICTORY_A27_INTELLIGENCE = "ICON_VICTORY_A27_INTELLIGENCE",
            VICTORY_A27_AUTOPIA = "ICON_VICTORY_A27_AUTOPIA",
            VICTORY_A27_AWARENESS = "ICON_VICTORY_A27_AWARENESS",
            VICTORY_A27_CURSE = "ICON_VICTORY_A27_CURSE",
            VICTORY_A27_ACCORD = "ICON_VICTORY_A27_ACCORD",
        }) do
            local style = {}
            for key, value in pairs(base) do style[key] = value end
            style.RibbonIcon = icon
            style.Movie = nil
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
