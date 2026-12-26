include("WorldInput_Expansion2")
include("Ai2027AcademyLens")
include("Ai2027City01Names")
-- StrategicView_MapPlacement builds the confirmation and all extra success
-- conditions together. Keep the native purchase/build callbacks intact.
local addText = PopupDialogInGame and PopupDialogInGame.AddText
if addText then
    function PopupDialogInGame:AddText(message)
        if self.ID and (self.ID:match("^PlaceDistrictAt_") or self.ID:match("^PlaceWonderAt_")) and A27City01Names.IsLocalPlayerCity01() then
            message = A27City01Names.TranslateText(message)
        end
        return addText(self, message)
    end
end

local A = A27AcademyPlacement
local draw = RealizePlotArtForWonderPlacement
local confirm = ConfirmPlaceWonder

function RealizePlotArtForWonderPlacement()
    return A.Draw(draw)
end

function ConfirmPlaceWonder(input)
    if A.Selected() then
        local id = UI.GetCursorPlotID()
        if not Map.IsPlot(id) or not A.Adjacent(Map.GetPlotByIndex(id)) then return false end
    end
    return confirm(input)
end
