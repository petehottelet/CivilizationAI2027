include("PlotInfo")
include("Ai2027AcademyLens")
local A = A27AcademyPlacement
local purchases = ShowPurchases
local purchase = OnClickPurchasePlot

function ShowPurchases()
    return A.Draw(purchases)
end

function OnClickPurchasePlot(id)
    if A.Selected() and not A.Adjacent(Map.GetPlotByIndex(id)) then return false end
    return purchase(id)
end
