include("CityStates_Expansion2")

-- Count the game-reported Envoys when Firaxis rebuilds the list. Stepper
-- previews include pending changes, so reading the row labels would double count.
local viewList, addRow = ViewList, AddCityStateRow
local assigned = 0

function ViewList()
    assigned = 0
    return viewList()
end

function AddCityStateRow(cityState)
    if cityState.isAlive then assigned = assigned + cityState.Tokens end
    return addRow(cityState)
end

-- A partial send leaves the list open. Keep the native click and eligibility
-- checks, but only offer confirmation while there are changes to submit.
local realizeButtons = RealizeEnvoyChangeButtons
function RealizeEnvoyChangeButtons()
    realizeButtons()
    if Controls.ConfirmFrame:IsHidden() then return end

    local button = Controls.ConfirmButton
    local queued = SumEnvoyChanges()
    if queued > 0 then
        button:SetText(Locale.Lookup("LOC_CITY_STATES_CONFIRM_PLACEMENT") .. " (" .. queued .. ")")
    else
        local influence = Players[Game.GetLocalPlayer()]:GetInfluence()
        button:SetText(Locale.Lookup("LOC_A27_ENVOYS_BALANCE", assigned, influence:GetTokensToGive()))
    end
    button:SetAlpha(button:IsDisabled() and 0.7 or 1)
    button:SetToolTipString(Locale.Lookup("LOC_A27_ENVOYS_HELP"))
end
