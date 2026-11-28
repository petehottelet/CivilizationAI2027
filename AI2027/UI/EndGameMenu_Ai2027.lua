-- Loaded by the native EndGameMenu_ extension point.
-- Register the new victory without replacing the endgame screen.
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
            style.Movie, style.SndStart, style.SndStop = nil, nil, nil
            Styles[victoryType] = style
        end
    end
end

-- Preserve the native presentation and substitute only the machine-world epilogue.
if TeamVictoryData then
    local previousTeamVictoryData = TeamVictoryData
    function TeamVictoryData(team, victoryType)
        local data = previousTeamVictoryData(team, victoryType)
        if data and victoryType == "VICTORY_A27_AUTOPIA" and Game.GetProperty
            and Game:GetProperty("A27_CITY01_ENDING") == 1 then
            data.VictoryBlurb = Locale.Lookup("LOC_A27_CITY01_ENDING")
        end
        return data
    end
end
