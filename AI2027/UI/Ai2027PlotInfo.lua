include("PlotInfo")
include("Ai2027AcademyLens")
include("Ai2027City01Names")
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

if A27City01Names then A27City01Names.BindDistrictLens(false) end
