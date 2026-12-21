-- WorldInput owns the highlighted tiles and PlotInfo owns the Gold buttons.
-- Both use this filter while the Academy is selected.
include("Ai2027AcademyPlacement")
local A = A27AcademyPlacement

function A.Selected()
    if UI.GetInterfaceMode() ~= InterfaceModeTypes.BUILDING_PLACEMENT then return false end
    local hash = UI.GetInterfaceModeParameter(CityOperationTypes.PARAM_BUILDING_TYPE)
    local row = hash and GameInfo.Buildings[hash]
    return row and row.BuildingType == A.TYPE
end

local function Filter(results, key)
    if not results or not results[key] then return results end
    local valid = {}
    for _, id in ipairs(results[key]) do
        if A.Adjacent(Map.GetPlotByIndex(id)) then valid[#valid + 1] = id end
    end
    results[key] = valid
    return results
end

function A.Draw(draw)
    if not A.Selected() then return draw() end
    -- Each stock function owns private hover or purchase state. Scope the
    -- filtered lists to one call without replacing any engine methods.
    local native = CityManager
    CityManager = setmetatable({
        GetOperationTargets = function(...)
            return Filter(native.GetOperationTargets(...), CityOperationResults.PLOTS)
        end,
        GetCommandTargets = function(...)
            return Filter(native.GetCommandTargets(...), CityCommandResults.PLOTS)
        end,
    }, {__index = native})
    local ok, err = pcall(draw)
    CityManager = native
    if not ok then error(err) end
end
