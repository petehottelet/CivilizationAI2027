-- The native Buildings.AdjacentDistrict column holds one type. The Academy
-- keeps the game's terrain and construction checks and adds this test in
-- both the WorldInput lens and the gameplay context.
A27AcademyPlacement = {}
local A = A27AcademyPlacement
A.TYPE = "BUILDING_A27_ACADEMY_OF_THE_GOOD"

local neighbors
local function NeighborTypes()
    local allowed = {}
    local function Add(kind)
        local row = GameInfo.Districts[kind]
        if row then allowed[row.Index] = true end
    end
    Add("DISTRICT_CAMPUS")
    Add("DISTRICT_A27_GUARDIAN_CITADEL")
    if GameInfo.DistrictReplaces then
        for row in GameInfo.DistrictReplaces() do
            if row.ReplacesDistrictType == "DISTRICT_CAMPUS"
                or row.ReplacesDistrictType == "DISTRICT_A27_GUARDIAN_CITADEL" then
                Add(row.CivUniqueDistrictType)
            end
        end
    end
    return allowed
end

function A.Adjacent(plot)
    if not plot then return false end
    neighbors = neighbors or NeighborTypes()
    local x, y = plot:GetX(), plot:GetY()
    for direction = 0, 5 do
        local other = Map.GetAdjacentPlot(x, y, direction)
        if other and neighbors[other:GetDistrictType()] then return true end
    end
    return false
end

return A
