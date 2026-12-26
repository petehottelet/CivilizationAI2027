-- Native UnitPanel/SelectedUnit special-case UNIT_ROCK_BAND for these displays.
-- Add the missing tour information without replacing either stock screen.
local M = {collapsed = false}
local subscriptions = {}

local function PlayClick()
    if UI and UI.PlaySound then pcall(UI.PlaySound, "Play_UI_Click") end
end

local function ApplyCollapse()
    if Controls.TourBody and Controls.TourBody.SetHide then
        Controls.TourBody:SetHide(M.collapsed)
    end
    if Controls.TourPanel and Controls.TourPanel.SetSizeY then
        Controls.TourPanel:SetSizeY(M.collapsed and 44 or 186)
    end
end

local function SelectedPerformer()
    local unit = UI.GetHeadSelectedUnit()
    if not unit or unit:GetOwner() ~= Game.GetLocalPlayer() then return end
    local row = GameInfo.Units[unit:GetUnitType()]
    if row and row.UnitType == "UNIT_A27_HYPEBOT" then return unit end
end

function M.Refresh()
    if ContextPtr and ContextPtr.SetHide then ContextPtr:SetHide(false) end
    local unit = SelectedPerformer()
    Controls.TourPanel:SetHide(unit == nil)
    if not unit then return end
    local band = unit:GetRockBand()
    if not band then
        Controls.TourStats:SetText(Locale.Lookup("LOC_A27_2P4C_TOUR_UNAVAILABLE"))
        if Controls.TourAlbum then Controls.TourAlbum:SetText("") end
        Controls.ShowVenues:SetDisabled(true)
        return
    end
    local level = band:GetRockBandLevel()
    Controls.TourStats:SetText(Locale.Lookup("LOC_A27_2P4C_TOUR_STATS",
        level, band:GetAlbumSales()))
    if Controls.TourAlbum then
        local unitID = unit.GetID and unit:GetID() or 0
        local albumIdx = ((unitID + (tonumber(level) or 0)) % 8) + 1
        Controls.TourAlbum:SetText(Locale.Lookup("LOC_A27_2P4C_ALBUM_LINE",
            Locale.Lookup("LOC_A27_2P4C_ALBUM_" .. tostring(albumIdx))))
    end
    if Controls.TourNotice and Controls.TourNotice.SetHide then
        Controls.TourNotice:SetHide(true)
    end
    Controls.ShowVenues:SetDisabled(UI.IsGameCoreBusy())
    ApplyCollapse()
end

function M.ShowVenues()
    local unit = SelectedPerformer()
    if not unit or UI.IsGameCoreBusy() then return end
    local band = unit:GetRockBand()
    if not band then return end
    PlayClick()
    local plots = {}
    for _, index in ipairs(band:GetActivationHighlightPlots() or {}) do
        plots[#plots + 1] = {"Great_People", index}
    end
    local layer = UILens.CreateLensLayerHash("Hex_Coloring_Great_People")
    UILens.ClearLayerHexes(layer)
    UILens.SetLayerHexesArea(layer, unit:GetOwner(), {}, plots)
    UILens.ToggleLayerOn(layer)
    if Controls.TourNotice and Controls.TourNotice.SetHide and Controls.TourNotice.SetText then
        if #plots == 0 then
            Controls.TourNotice:SetText(Locale.Lookup("LOC_A27_2P4C_NO_VENUES"))
            Controls.TourNotice:SetHide(false)
        else
            Controls.TourNotice:SetHide(true)
        end
    end
    -- The native selection handler clears this standard layer on deselection.
end

function M.Shutdown()
    for _, hook in ipairs(subscriptions) do hook[1].Remove(hook[2]) end
    subscriptions = {}
end

local function RefreshLocal(playerID)
    if playerID ~= nil and playerID ~= Game.GetLocalPlayer() then return end
    M.Refresh()
end

Controls.ShowVenues:RegisterCallback(Mouse.eLClick, M.ShowVenues)
if Controls.TourCollapse and Controls.TourCollapse.RegisterCallback then
    Controls.TourCollapse:RegisterCallback(Mouse.eLClick, function()
        M.collapsed = not M.collapsed
        PlayClick()
        ApplyCollapse()
    end)
end
for _, hook in ipairs({
    {Events.UnitSelectionChanged, RefreshLocal}, {Events.UnitMoveComplete, RefreshLocal},
    {Events.UnitPromoted, RefreshLocal}, {Events.UnitOperationDeactivated, RefreshLocal},
    {Events.UnitRemovedFromMap, RefreshLocal}, {Events.LocalPlayerTurnBegin, M.Refresh},
    {Events.LocalPlayerTurnEnd, M.Refresh}, {Events.LocalPlayerChanged, M.Refresh}
}) do
    if hook[1] then
        hook[1].Add(hook[2])
        subscriptions[#subscriptions + 1] = hook
    end
end
ContextPtr:SetInitHandler(M.Refresh)
ContextPtr:SetShutdown(M.Shutdown)
A27_2P4CPanel = M
