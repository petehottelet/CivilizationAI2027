-- One local household-service benefit, rebuilt from intact infrastructure and native power.
A27DomesticRobots = {}
local V = A27DomesticRobots
V.BUILDING = "BUILDING_A27_DOMESTIC_ROBOTS"
V.CENTER = "BUILDING_A27_COMPUTE_CENTER"
V.SERVICE = "BUILDING_A27_DOMESTIC_ROBOTS_SERVICE"

local function Intact(city, name)
    local row = GameInfo.Buildings[name]
    local buildings = city:GetBuildings()
    return row ~= nil and buildings:HasBuilding(row.Index) and not buildings:IsPillaged(row.Index)
end

function V.SyncCity(city)
    local row = GameInfo.Buildings[V.SERVICE]
    if not row then return false end
    local property = city:GetProperty("A27_POWERED")
    local power = tonumber(property) or 0
    local contractProp = city:GetProperty("A27_MR_CONTRACT")
    local stoppageProp = city:GetProperty("A27_MR_STOPPAGE")
    local paidContract = (tonumber(contractProp) or 0) > 0
    local stoppage = (tonumber(stoppageProp) or 0) > 0
    -- Remove the ordinary +4 Production service while replaced by a paid Machine
    -- Specialist contract or paused by a labor stoppage (essential care / Amenity
    -- lives on the replacement marker so neither stacks with ordinary output).
    local online = Intact(city, V.BUILDING) and Intact(city, V.CENTER) and power > 0
        and not paidContract and not stoppage
    local buildings = city:GetBuildings()
    if buildings:HasBuilding(row.Index) and (not online or buildings:IsPillaged(row.Index)) then
        buildings:RemoveBuilding(row.Index)
    end
    if online and not buildings:HasBuilding(row.Index) then
        city:GetBuildQueue():CreateBuilding(row.Index)
    end
    local active = Intact(city, V.SERVICE)
    local operational = active or (Intact(city, V.BUILDING) and Intact(city, V.CENTER) and power > 0
        and (paidContract or stoppage))
    local value = operational and 1 or 0
    if city:GetProperty("A27_DOMESTIC_ROBOTS_ACTIVE") ~= value then
        city:SetProperty("A27_DOMESTIC_ROBOTS_ACTIVE", value)
    end
    return active == online
end

return V
