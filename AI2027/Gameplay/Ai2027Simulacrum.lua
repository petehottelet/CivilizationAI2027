-- City-local virtual space. Read native totals, excluding our own contribution.
A27Simulacrum = {}
local S = A27Simulacrum
S.BUILDING = "BUILDING_A27_VR_SIMULACRUM"
S.CENTER = "BUILDING_A27_COMPUTE_CENTER"
S.RATE = 25
S.HOUSING_CAP, S.AMENITIES_CAP = 6, 3
S.MARKERS = {
    {name = "BUILDING_A27_VR_HOUSING_1", field = "housing", amount = 1},
    {name = "BUILDING_A27_VR_HOUSING_2", field = "housing", amount = 2},
    {name = "BUILDING_A27_VR_HOUSING_4", field = "housing", amount = 4},
    {name = "BUILDING_A27_VR_AMENITIES_1", field = "amenities", amount = 1},
    {name = "BUILDING_A27_VR_AMENITIES_2", field = "amenities", amount = 2},
}

local function Finite(value)
    return type(value) == "number" and value == value and math.abs(value) < math.huge
end

function S.Bonuses(housing, amenities, currentHousing, currentAmenities)
    if not Finite(housing) or not Finite(amenities) then return nil end
    return {
        housing = math.min(S.HOUSING_CAP,
            math.floor(math.max(0, housing - (currentHousing or 0)) * S.RATE / 100)),
        amenities = math.min(S.AMENITIES_CAP,
            math.floor(math.max(0, amenities - (currentAmenities or 0)) * S.RATE / 100)),
    }
end

function S.IsMarker(name)
    for _, marker in ipairs(S.MARKERS) do if marker.name == name then return true end end
    return false
end

local function Intact(city, name)
    local row = GameInfo.Buildings[name]
    local buildings = city:GetBuildings()
    return row ~= nil and buildings:HasBuilding(row.Index) and not buildings:IsPillaged(row.Index)
end

local function Applied(city)
    local current = {housing = 0, amenities = 0}
    for _, marker in ipairs(S.MARKERS) do
        if Intact(city, marker.name) then current[marker.field] = current[marker.field] + marker.amount end
    end
    return current
end

local function SetMarker(city, name, desired)
    local row = GameInfo.Buildings[name]
    if not row then return false end
    local buildings = city:GetBuildings()
    local present = buildings:HasBuilding(row.Index)
    if present and (not desired or buildings:IsPillaged(row.Index)) then
        buildings:RemoveBuilding(row.Index)
    end
    if desired and not buildings:HasBuilding(row.Index) then city:GetBuildQueue():CreateBuilding(row.Index) end
    return buildings:HasBuilding(row.Index) == desired and (not desired or Intact(city, name))
end

function S.SyncCity(city)
    local current = Applied(city)
    local power = city:GetProperty("A27_POWERED")
    local online = Intact(city, S.BUILDING) and Intact(city, S.CENTER) and (tonumber(power) or 0) > 0
    local desired, ready = {housing = 0, amenities = 0}, true
    if online then
        local growth = city.GetGrowth and city:GetGrowth()
        local housing = growth and growth.GetHousing and growth:GetHousing()
        local amenities = growth and growth.GetAmenities and growth:GetAmenities()
        desired = S.Bonuses(housing, amenities, current.housing, current.amenities)
        ready = desired ~= nil
        desired = desired or {housing = 0, amenities = 0}
        -- Return to the Cave suppresses only the additional FDVR Amenities during
        -- the two-turn public inspection; FDVR Housing and normal upkeep stay intact.
        local inspection = city:GetProperty("A27_CAVE_INSPECTION")
        if (tonumber(inspection) or 0) > 0 then
            desired.amenities = 0
        end
    end
    -- Remove unwanted bits first; partial writes cannot temporarily overshoot the cap.
    for _, enabled in ipairs({false, true}) do
        for _, marker in ipairs(S.MARKERS) do
            local wanted = math.floor(desired[marker.field] / marker.amount) % 2 == 1
            if wanted == enabled and not SetMarker(city, marker.name, wanted) then ready = false end
        end
    end
    local applied = Applied(city)
    local function publish(key, value)
        if city:GetProperty(key) ~= value then city:SetProperty(key, value) end
    end
    publish("A27_VR_HOUSING", applied.housing)
    publish("A27_VR_AMENITIES", applied.amenities)
    publish("A27_VR_READY", ready and 1 or 0)
    return ready
end

return S
