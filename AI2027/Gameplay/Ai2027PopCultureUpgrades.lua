-- Reversible city-service synchronization for the pop-culture city upgrades
-- and the timed Algorithmic Blockbusters surge.
A27PopCultureUpgrades = {}
local U = A27PopCultureUpgrades

U.CENTER = "BUILDING_A27_COMPUTE_CENTER"
U.VR_SIMULACRUM = "BUILDING_A27_VR_SIMULACRUM"
U.DARK_FACTORIES = "BUILDING_A27_DARK_FACTORIES"
U.DARK_FACTORIES_SERVICE = "BUILDING_A27_DARK_FACTORIES_SERVICE"
U.FACTORIES = {BUILDING_FACTORY = true}
local industrialZones = {DISTRICT_INDUSTRIAL_ZONE = true}
if GameInfo and GameInfo.DistrictReplaces then
    for row in GameInfo.DistrictReplaces() do
        if row.ReplacesDistrictType == "DISTRICT_INDUSTRIAL_ZONE" then
            industrialZones[row.CivUniqueDistrictType] = true
        end
    end
end
if GameInfo and GameInfo.BuildingReplaces then
    for row in GameInfo.BuildingReplaces() do
        if row.ReplacesBuildingType == "BUILDING_FACTORY" then
            U.FACTORIES[row.CivUniqueBuildingType] = true
        end
    end
end
U.TOKEN_ALLOWANCE = "BUILDING_A27_UNIVERSAL_TOKEN_ALLOWANCE"
U.TOKEN_ALLOWANCE_SERVICE = "BUILDING_A27_UNIVERSAL_TOKEN_ALLOWANCE_SERVICE"
-- Keep the building and its local service compatible with existing cities.
U.WETWARE_EXCHANGE = "BUILDING_A27_ELECTRIC_SHEEP"
U.WETWARE_EXCHANGE_SERVICE = "BUILDING_A27_ELECTRIC_SHEEP_SERVICE"
U.LEGACY_SHEEP_TOUR = "BUILDING_A27_ELECTRIC_SHEEP_TOUR"
U.HOLO_COMPANION = "BUILDING_A27_HOLO_COMPANION"
U.HOLO_COMPANION_SERVICE = "BUILDING_A27_HOLO_COMPANION_SERVICE"
U.FEED = "BUILDING_A27_HYPER_PERSONALIZED_FEED"
U.FEED_SERVICE = "BUILDING_A27_HYPER_PERSONALIZED_FEED_SERVICE"
U.SYNTHETIC_CINEMA = "BUILDING_A27_SYNTHETIC_CINEMA"
U.SYNTHETIC_CINEMA_SERVICE = "BUILDING_A27_SYNTHETIC_CINEMA_SERVICE"
U.SYNTHETIC_CINEMA_TOUR = "BUILDING_A27_SYNTHETIC_CINEMA_TOUR"
U.BLOCKBUSTER_SURGE = "BUILDING_A27_BLOCKBUSTER_SURGE"
U.BLOCKBUSTER_TOUR = "BUILDING_A27_BLOCKBUSTER_TOUR"
U.BLOCKBUSTER_PROJECT = "PROJECT_A27_ALGORITHMIC_BLOCKBUSTERS"
U.LONGEVITY_CLINIC = "BUILDING_A27_LONGEVITY_CLINIC"
U.LONGEVITY_CLINIC_SERVICE = "BUILDING_A27_LONGEVITY_CLINIC_SERVICE"
U.NEURAL_LINK_CLINIC = "BUILDING_A27_NEURAL_LINK_CLINIC"
U.NEURAL_LINK_SERVICE = "BUILDING_A27_NEURAL_LINK_SERVICE"
U.SAN_JUNIPERO = "BUILDING_A27_SAN_JUNIPERO"
U.SAN_JUNIPERO_SERVICE = "BUILDING_A27_SAN_JUNIPERO_SERVICE"
U.SAN_JUNIPERO_TOUR = "BUILDING_A27_SAN_JUNIPERO_TOUR"
U.BASELINE_BUREAU = "BUILDING_A27_BASELINE_BUREAU"
U.BASELINE_BUREAU_SERVICE = "BUILDING_A27_BASELINE_BUREAU_SERVICE"

U.RULES = {
    blockbusterGold = 150,
    blockbusterSurgeTurns = 5,
    blockbusterPublicTrust = 2,
}

U.SERVICES = {
    {
        building = U.DARK_FACTORIES,
        service = U.DARK_FACTORIES_SERVICE,
        property = "A27_DARK_FACTORIES_ACTIVE",
        needsCenter = false,
        needsFactory = true,
    },
    {
        building = U.TOKEN_ALLOWANCE,
        service = U.TOKEN_ALLOWANCE_SERVICE,
        property = "A27_UNIVERSAL_TOKEN_ALLOWANCE_ACTIVE",
        needsCenter = true,
    },
    {
        building = U.WETWARE_EXCHANGE,
        service = U.WETWARE_EXCHANGE_SERVICE,
        property = "A27_ELECTRIC_SHEEP_ACTIVE",
        needsCenter = true,
    },
    {
        building = U.HOLO_COMPANION,
        service = U.HOLO_COMPANION_SERVICE,
        property = "A27_HOLO_COMPANION_ACTIVE",
        needsCenter = true,
    },
    {
        building = U.FEED,
        service = U.FEED_SERVICE,
        property = "A27_FEED_ACTIVE",
        needsCenter = true,
    },
    {
        building = U.SYNTHETIC_CINEMA,
        service = U.SYNTHETIC_CINEMA_SERVICE,
        property = "A27_SYNTHETIC_CINEMA_ACTIVE",
        needsCenter = true,
    },
    {
        building = U.LONGEVITY_CLINIC,
        service = U.LONGEVITY_CLINIC_SERVICE,
        property = "A27_LONGEVITY_CLINIC_ACTIVE",
        needsCenter = false,
    },
    {
        building = U.NEURAL_LINK_CLINIC,
        service = U.NEURAL_LINK_SERVICE,
        property = "A27_NEURAL_LINK_ACTIVE",
        needsCenter = true,
    },
    {
        building = U.SAN_JUNIPERO,
        service = U.SAN_JUNIPERO_SERVICE,
        property = "A27_SAN_JUNIPERO_ACTIVE",
        needsCenter = true,
        prereq = U.VR_SIMULACRUM,
    },
    {
        building = U.BASELINE_BUREAU,
        service = U.BASELINE_BUREAU_SERVICE,
        property = "A27_BASELINE_BUREAU_ACTIVE",
        needsCenter = true,
    },
}

local function Intact(city, name)
    local row = GameInfo.Buildings[name]
    local buildings = city:GetBuildings()
    return row ~= nil and buildings:HasBuilding(row.Index) and not buildings:IsPillaged(row.Index)
end

local function SetMarker(city, name, desired)
    local row = GameInfo.Buildings[name]
    if not row then return false, false end
    local buildings = city:GetBuildings()
    local present = buildings:HasBuilding(row.Index)
    if present then
        if desired and not buildings:IsPillaged(row.Index) then return true, true end
        buildings:RemoveBuilding(row.Index)
    elseif not desired then
        return true, false
    end
    if desired and (not present or not buildings:HasBuilding(row.Index)) then
        city:GetBuildQueue():CreateBuilding(row.Index)
    end
    -- A native write can fail. Publish what actually survived the change.
    local active = Intact(city, name)
    return active == desired, active
end

local function IndustrialZoneOnline(city)
    local districts = city.GetDistricts and city:GetDistricts()
    if not districts then return false end
    if districts.Members then
        for _, district in districts:Members() do
            local row = GameInfo.Districts[district:GetType()]
            if row and industrialZones[row.DistrictType]
                and (not district.IsComplete or district:IsComplete())
                and (not district.IsPillaged or not district:IsPillaged()) then
                return true
            end
        end
    elseif districts.HasDistrict then
        for name in pairs(industrialZones) do
            local row = GameInfo.Districts[name]
            if row and districts:HasDistrict(row.Index, false, true) then return true end
        end
    end
    return false
end

local function HasFactory(city)
    for name in pairs(U.FACTORIES) do
        if Intact(city, name) then return IndustrialZoneOnline(city) end
    end
    return false
end

-- Only complete pairs of residents count. Apply the savings as city yields
-- so repeated refreshes never make additional payments to the treasury.
local savings = {1, 2, 4, 8}
local function SyncSavings(city, active)
    local gold = active and math.min(10, math.floor(city:GetPopulation() / 2)) or 0
    local ready = true
    -- Remove old bits before adding new ones, especially at the 7 to 8 transition.
    for _, enable in ipairs({false, true}) do
        for _, amount in ipairs(savings) do
            local wanted = math.floor(gold / amount) % 2 == 1
            if wanted == enable
                and not SetMarker(city, U.DARK_FACTORIES .. "_GOLD_" .. amount, wanted) then
                ready = false
            end
        end
    end
    return ready
end

-- Reads live power and building state, so a premiere finished during an outage pays nothing.
function U.CinemaOnline(city)
    local power = city:GetProperty("A27_POWERED")
    return (tonumber(power) or 0) > 0 and Intact(city, U.CENTER) and Intact(city, U.SYNTHETIC_CINEMA)
end

function U.BlockbusterGold(speed)
    local mult = tonumber(speed) or 100
    if mult < 25 then mult = 25 elseif mult > 1000 then mult = 1000 end
    return math.max(50, math.floor(U.RULES.blockbusterGold * mult / 100))
end

function U.BlockbusterDuration(speed)
    local mult = tonumber(speed) or 100
    if mult < 25 then mult = 25 elseif mult > 1000 then mult = 1000 end
    return math.max(2, math.ceil(U.RULES.blockbusterSurgeTurns * mult / 100))
end

local function SetActive(city, key, active)
    local value = active and 1 or 0
    if city:GetProperty(key) ~= value then city:SetProperty(key, value) end
end

function U.SyncCity(city, currentTurn, hasTourHost, hosts)
    local rawPower = city:GetProperty("A27_POWERED")
    local rawUpgradePower = city:GetProperty("A27_UPGRADE_POWERED")
    local corePowered = (tonumber(rawPower) or 0) > 0
    local upgradePowered = (tonumber(rawUpgradePower) or 0) > 0 or corePowered
    local centerIntact = Intact(city, U.CENTER)
    local allOk = true
    local activeMap = {}
    for _, spec in ipairs(U.SERVICES) do
        local isPowered = corePowered or (not spec.needsCenter and upgradePowered)
        local online = isPowered and Intact(city, spec.building)
            and (not spec.needsCenter or centerIntact)
            and (not spec.needsFactory or HasFactory(city))
            and (not spec.prereq or Intact(city, spec.prereq))
        local ok, active = SetMarker(city, spec.service, online)
        if not ok then allOk = false end
        SetActive(city, spec.property, active)
        activeMap[spec.building] = active
    end
    if not SyncSavings(city, activeMap[U.DARK_FACTORIES]) then allOk = false end
    -- A prior host for one service must not inherit the cinema vacancy.
    local function CanHost(key)
        if type(hosts) == "table" and hosts[key] ~= nil then return hosts[key] end
        return hasTourHost == true
    end
    local cinemaTourHost = CanHost("cinema")
    local juniperoTourHost = CanHost("junipero")
    local blockbusterTourHost = CanHost("blockbuster")
    local tourWanted = cinemaTourHost and activeMap[U.SYNTHETIC_CINEMA] == true
    if GameInfo.Buildings[U.SYNTHETIC_CINEMA_TOUR] then
        if not SetMarker(city, U.SYNTHETIC_CINEMA_TOUR, tourWanted) then allOk = false end
    end
    -- The exchange has no Tourism bonus. Clear the old host on load.
    if GameInfo.Buildings[U.LEGACY_SHEEP_TOUR] and not SetMarker(city, U.LEGACY_SHEEP_TOUR, false) then
        allOk = false
    end
    if GameInfo.Buildings[U.SAN_JUNIPERO_TOUR] then
        if not SetMarker(city, U.SAN_JUNIPERO_TOUR, juniperoTourHost and activeMap[U.SAN_JUNIPERO] == true) then
            allOk = false
        end
    end
    local rawSurge = city:GetProperty("A27_BLOCKBUSTER_UNTIL")
    local surgeUntil = tonumber(rawSurge) or -1
    local turn = tonumber(currentTurn) or 0
    local surgeOnline = activeMap[U.SYNTHETIC_CINEMA] == true and surgeUntil >= turn
    if GameInfo.Buildings[U.BLOCKBUSTER_SURGE] then
        if not SetMarker(city, U.BLOCKBUSTER_SURGE, surgeOnline) then allOk = false end
    end
    if GameInfo.Buildings[U.BLOCKBUSTER_TOUR] then
        if not SetMarker(city, U.BLOCKBUSTER_TOUR, blockbusterTourHost and surgeOnline) then
            allOk = false
        end
    end
    SetActive(city, "A27_BLOCKBUSTER_ACTIVE", surgeOnline)
    activeMap[U.BLOCKBUSTER_SURGE] = surgeOnline
    return allOk, activeMap
end

return U
