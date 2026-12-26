include("ReportScreen_Expansion2")
include("Ai2027City01Names")

-- The yields, expenses and city status tabs all use GetCityData.
local cityData = GetCityData
function GetCityData(city, ...)
    local data = cityData(city, ...)
    if not city or not A27City01Names.IsLocalOwner(city:GetOwner()) then return data end
    return A27City01Names.CityView(data)
end
