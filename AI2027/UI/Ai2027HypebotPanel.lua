-- Native UnitPanel/SelectedUnit special-case UNIT_ROCK_BAND for these displays.
-- Add the missing tour information without replacing either stock screen.
local M = {}
local subscriptions = {}

local function SelectedPerformer()
    local unit = UI.GetHeadSelectedUnit()
    if not unit or unit:GetOwner() ~= Game.GetLocalPlayer() then return end
    local row = GameInfo.Units[unit:GetUnitType()]
    if row and row.UnitType == "UNIT_A27_HYPEBOT" then return unit end
end

function M.Refresh()
    local unit = SelectedPerformer()
    Controls.TourPanel:SetHide(unit == nil)
    if not unit then return end
    local band = unit:GetRockBand()
    if not band then
        Controls.TourStats:SetText(Locale.Lookup("LOC_A27_HYPEBOT_TOUR_UNAVAILABLE"))
        Controls.ShowVenues:SetDisabled(true)
        return
    end
    Controls.TourStats:SetText(Locale.Lookup("LOC_A27_HYPEBOT_TOUR_STATS",
        band:GetRockBandLevel(), band:GetAlbumSales()))
    Controls.ShowVenues:SetDisabled(UI.IsGameCoreBusy())
end

function M.ShowVenues()
    local unit = SelectedPerformer()
    if not unit or UI.IsGameCoreBusy() then return end
    local band = unit:GetRockBand()
    if not band then return end
    local plots = {}
    for _, index in ipairs(band:GetActivationHighlightPlots() or {}) do
        plots[#plots + 1] = {"Great_People", index}
    end
    local layer = UILens.CreateLensLayerHash("Hex_Coloring_Great_People")
    UILens.ClearLayerHexes(layer)
    UILens.SetLayerHexesArea(layer, unit:GetOwner(), {}, plots)
    UILens.ToggleLayerOn(layer)
    -- The native selection handler clears this standard layer on deselection.
end

function M.Shutdown()
    for _, event in ipairs(subscriptions) do event.Remove(M.Refresh) end
    subscriptions = {}
end

Controls.ShowVenues:RegisterCallback(Mouse.eLClick, M.ShowVenues)
for _, name in ipairs({"UnitSelectionChanged", "UnitMoveComplete", "UnitPromoted",
    "UnitOperationDeactivated", "UnitRemovedFromMap", "LocalPlayerTurnBegin",
    "LocalPlayerTurnEnd"}) do
    if Events[name] then
        Events[name].Add(M.Refresh)
        subscriptions[#subscriptions + 1] = Events[name]
    end
end
ContextPtr:SetInitHandler(M.Refresh)
ContextPtr:SetShutdown(M.Shutdown)
A27HypebotPanel = M
