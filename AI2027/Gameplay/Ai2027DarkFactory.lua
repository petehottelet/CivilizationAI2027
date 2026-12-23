-- Dark Factory district lifecycle: pure state decisions separated from engine mutations.
-- Native SQL tables supply +4 base Production / +1 base Amenity, plus +6 powered Production /
-- +2 powered Amenities / +4 powered Gold and 3 Power demand via the internal core;
-- Lua never adds yields directly and never grants a completion reward on capture or reload.
A27DarkFactory = {}
local D = A27DarkFactory

D.DISTRICT = "DISTRICT_A27_DARK_FACTORY"
D.CORE = "BUILDING_A27_DARK_FACTORY_CORE"
D.STATE_PROPERTY = "A27_DARK_FACTORY_STATE"
D.DAMAGE_PROPERTY = "A27_DARK_FACTORY_CORE_DAMAGED"
D.LEDGER_PROPERTY = "A27_DARK_FACTORY_LEDGER_V1"

-- Pure decision function. Priority: pillaged (1) > construction (2) > unpowered (3) > powered (4).
function D.ResolveState(snapshot)
    if not snapshot or not snapshot.hasDistrict then
        return {
            state = "none",
            wantCore = false,
            pillageDistrict = false,
            clearCoreDamage = true,
            productionTotal = 0,
            amenitiesTotal = 0,
            goldTotal = 0,
            powerDemand = 0,
        }
    end
    local districtPillaged = snapshot.districtPillaged == true
    local corePillaged = snapshot.corePillaged == true
    if districtPillaged or corePillaged then
        return {
            state = "pillaged",
            wantCore = false,
            pillageDistrict = (corePillaged and not districtPillaged),
            clearCoreDamage = districtPillaged,
            productionTotal = 0,
            amenitiesTotal = 0,
            goldTotal = 0,
            powerDemand = 0,
        }
    end
    if not snapshot.districtComplete then
        return {
            state = "construction",
            wantCore = false,
            pillageDistrict = false,
            clearCoreDamage = true,
            productionTotal = 0,
            amenitiesTotal = 0,
            goldTotal = 0,
            powerDemand = 0,
        }
    end
    local powered = snapshot.corePowered == true
    return {
        state = powered and "powered" or "unpowered",
        wantCore = true,
        pillageDistrict = false,
        clearCoreDamage = true,
        productionTotal = powered and 10 or 4,
        amenitiesTotal = powered and 3 or 1,
        goldTotal = powered and 4 or 0,
        powerDemand = 3,
    }
end

local function FindDistrict(city, districtIndex)
    if not city or not city.GetDistricts then return nil, false, false, false end
    local districts = city:GetDistricts()
    if not districts then return nil, false, false, false end
    local districtObj = nil
    if districts.GetDistrictByType then
        local ok, found = pcall(districts.GetDistrictByType, districts, districtIndex)
        if ok and found then districtObj = found end
    end
    if not districtObj and districts.Members then
        local ok, iter, state, init = pcall(districts.Members, districts)
        if ok and iter then
            for _, d in iter, state, init do
                if d and d.GetType and d:GetType() == districtIndex then
                    districtObj = d
                    break
                end
            end
        end
    end
    if districtObj then
        local complete = true
        if districtObj.IsComplete then
            local ok, value = pcall(districtObj.IsComplete, districtObj)
            if ok and value ~= nil then complete = (value == true) end
        end
        local pillaged = false
        if districtObj.IsPillaged then
            local ok, value = pcall(districtObj.IsPillaged, districtObj)
            if ok and value ~= nil then pillaged = (value == true) end
        end
        return districtObj, true, complete, pillaged
    end
    if districts.HasDistrict then
        local okAny, hasAny = pcall(districts.HasDistrict, districts, districtIndex)
        if not okAny or not hasAny then
            return nil, false, false, false
        end
        local okIntact, hasIntact = pcall(districts.HasDistrict, districts, districtIndex, true, false)
        local okReady, hasReady = pcall(districts.HasDistrict, districts, districtIndex, true, true)
        local pillaged = false
        if districts.IsPillaged then
            local okP, isP = pcall(districts.IsPillaged, districts, districtIndex)
            if okP and isP ~= nil then pillaged = (isP == true) end
        elseif okIntact and hasIntact == false then
            pillaged = true
        end
        local complete = false
        if okReady and hasReady == true then
            complete = true
        elseif pillaged and districts.HasDistrict then
            local okComp, hasComp = pcall(districts.HasDistrict, districts, districtIndex, false, true)
            if okComp and hasComp ~= nil then complete = (hasComp == true) end
        end
        return nil, true, complete, pillaged
    end
    return nil, false, false, false
end

local function ReadNativeCorePower(city)
    -- Never reuse A27_POWERED (Datacenter flag) or mere power-plant ownership.
    -- Prefer the Dark Factory's own native city-property power bridge in Gameplay context;
    -- fall back to CityPower when available (UI/test harness), failing closed to false.
    if not city then return false end
    if city.GetProperty then
        local prop = city:GetProperty("A27_DARK_FACTORY_POWERED")
        if prop ~= nil then return (tonumber(prop) or 0) > 0 end
    end
    if not city.GetPower then return false end
    local ok, power = pcall(city.GetPower, city)
    if not ok or not power then return false end
    if power.IsFullyPowered then
        local okFull, full = pcall(power.IsFullyPowered, power)
        if okFull and full ~= nil then return full == true end
    end
    if power.GetRequiredPower then
        local okReq, req = pcall(power.GetRequiredPower, power)
        if okReq and tonumber(req) and tonumber(req) > 0 then
            local supplied = 0
            if power.GetFreePower then
                local okFree, free = pcall(power.GetFreePower, power)
                if okFree and tonumber(free) then supplied = supplied + tonumber(free) end
            end
            if power.GetGeneratedPower then
                local okGen, gen = pcall(power.GetGeneratedPower, power)
                if okGen and tonumber(gen) then supplied = supplied + tonumber(gen) end
            end
            return supplied >= tonumber(req)
        end
    end
    return false
end

function D.ReadCitySnapshot(city)
    local districtRow = GameInfo.Districts and GameInfo.Districts[D.DISTRICT]
    local coreRow = GameInfo.Buildings and GameInfo.Buildings[D.CORE]
    if not city or not districtRow or not coreRow then return nil, nil end
    local districtObj, hasDistrict, districtComplete, districtPillaged =
        FindDistrict(city, districtRow.Index)
    local buildings = city.GetBuildings and city:GetBuildings()
    local hasCore = buildings ~= nil and buildings:HasBuilding(coreRow.Index) == true
    local corePillaged = hasCore and buildings:IsPillaged(coreRow.Index) == true
    local coreDamagedPending = city.GetProperty and (city:GetProperty(D.DAMAGE_PROPERTY) == 1) or false
    local corePowered = (hasDistrict and districtComplete and not districtPillaged
        and not corePillaged and not coreDamagedPending and hasCore)
        and ReadNativeCorePower(city) or false
    return {
        hasDistrict = hasDistrict,
        districtComplete = districtComplete,
        districtPillaged = districtPillaged,
        hasCore = hasCore,
        corePillaged = corePillaged,
        coreDamagedPending = coreDamagedPending,
        corePowered = corePowered,
    }, districtObj
end

local function ReverifyOwnedCity(playerID, cityID)
    local player = Players and Players[playerID]
    if not player or not player:IsAlive() or not player:IsMajor() then return nil end
    local cities = player.GetCities and player:GetCities()
    local city = cities and cities:FindID(cityID)
    if not city then return nil end
    if city.GetOwner and city:GetOwner() ~= playerID then return nil end
    return city
end

local function SetCityProperty(city, key, value)
    if city and city.SetProperty then city:SetProperty(key, value) end
end

local function ReadLedger(player)
    if not player or not player.GetProperty then return {} end
    local saved = player:GetProperty(D.LEDGER_PROPERTY)
    if type(saved) ~= "table" then return {} end
    local copy = {}
    for k, v in pairs(saved) do copy[k] = v end
    return copy
end

local function WriteLedger(player, ledger)
    if player and player.SetProperty then
        player:SetProperty(D.LEDGER_PROPERTY, ledger)
    end
end

function D.PrunePlayerLedger(playerID)
    local player = Players and Players[playerID]
    if not player or not player.GetProperty then return end
    local ledger = ReadLedger(player)
    local active = {}
    if player:IsAlive() and player:IsMajor() and player.GetCities then
        for _, city in player:GetCities():Members() do
            if city then active[city:GetID()] = true end
        end
    end
    local changed = false
    for cityID in pairs(ledger) do
        if not active[cityID] then
            ledger[cityID] = nil
            changed = true
        end
    end
    if changed then WriteLedger(player, ledger) end
end

function D.DeleteCityState(playerID, cityID)
    local player = Players and Players[playerID]
    if not player or not player.GetProperty then return end
    local ledger = ReadLedger(player)
    if ledger[cityID] ~= nil then
        ledger[cityID] = nil
        WriteLedger(player, ledger)
    end
end

-- Idempotent per-city reconciliation. Rechecks owner, city, and district before every mutation.
function D.SyncCity(playerID, cityID)
    local districtRow = GameInfo.Districts and GameInfo.Districts[D.DISTRICT]
    local coreRow = GameInfo.Buildings and GameInfo.Buildings[D.CORE]
    if not districtRow or not coreRow then return false, "none" end

    local city = ReverifyOwnedCity(playerID, cityID)
    if not city then
        D.DeleteCityState(playerID, cityID)
        return true, "none"
    end

    local snapshot, districtObj = D.ReadCitySnapshot(city)
    if not snapshot then return false, "none" end
    local decision = D.ResolveState(snapshot)

    if decision.pillageDistrict then
        city = ReverifyOwnedCity(playerID, cityID)
        if not city then
            D.DeleteCityState(playerID, cityID)
            return true, "none"
        end
        if districtObj and districtObj.SetPillaged then
            pcall(districtObj.SetPillaged, districtObj, true)
        end
        SetCityProperty(city, D.DAMAGE_PROPERTY, 0)
    elseif decision.clearCoreDamage and snapshot.coreDamagedPending then
        SetCityProperty(city, D.DAMAGE_PROPERTY, 0)
    end

    city = ReverifyOwnedCity(playerID, cityID)
    if not city then
        D.DeleteCityState(playerID, cityID)
        return true, "none"
    end
    local buildings = city:GetBuildings()
    local hasCore = buildings:HasBuilding(coreRow.Index) == true

    if not decision.wantCore then
        if hasCore then
            buildings:RemoveBuilding(coreRow.Index)
        end
    else
        if not hasCore then
            city:GetBuildQueue():CreateBuilding(coreRow.Index)
        end
    end

    city = ReverifyOwnedCity(playerID, cityID)
    if not city then
        D.DeleteCityState(playerID, cityID)
        return true, "none"
    end
    local afterSnapshot = D.ReadCitySnapshot(city)
    local afterDecision = D.ResolveState(afterSnapshot)
    local actualCoreIntact = afterSnapshot.hasCore and not afterSnapshot.corePillaged
    local ok = (actualCoreIntact == afterDecision.wantCore)

    if afterDecision.state == "none" then
        SetCityProperty(city, D.STATE_PROPERTY, nil)
        D.DeleteCityState(playerID, cityID)
    else
        SetCityProperty(city, D.STATE_PROPERTY, afterDecision.state)
        local player = Players[playerID]
        local ledger = ReadLedger(player)
        ledger[cityID] = afterDecision.state
        WriteLedger(player, ledger)
    end
    return ok, afterDecision.state
end

return D
