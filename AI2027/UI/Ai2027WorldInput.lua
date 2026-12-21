include("WorldInput_Expansion2")
include("Ai2027AcademyLens")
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
