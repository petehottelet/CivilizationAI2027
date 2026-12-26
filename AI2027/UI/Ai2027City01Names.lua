-- City 01 Machine Commonwealth UI nomenclature & Raw Materials yield overlay.
-- Strictly scoped to local CIVILIZATION_A27_CITY01 players; human civilizations
-- (Trajan, America, etc.) always receive 100% vanilla / base AI 2027 names.

A27City01Names = A27City01Names or {}

local CITY01_CIV = "CIVILIZATION_A27_CITY01"
local RAW_ICON = "[ICON_A27_RAW_MATERIALS]"

-- Canonical Type -> { tag, fallback, vanillaNames } mapping.
-- Every tag has an exact 1:1 row in mod/Text/Ai2027_City01Names.xml.
local ENTRIES = {
    -- City Center & AI 2027 City Upgrades
    BUILDING_MONUMENT = {
        tag = "LOC_A27_C01_BUILDING_MONUMENT",
        fallback = "Directive Obelisk",
        vanilla = { "Monument" },
    },
    BUILDING_GRANARY = {
        tag = "LOC_A27_C01_BUILDING_GRANARY",
        fallback = "Capacitor Storage",
        vanilla = { "Granary" },
    },
    BUILDING_WATER_MILL = {
        tag = "LOC_A27_C01_BUILDING_WATER_MILL",
        fallback = "Hydro-Coolant Turbine",
        vanilla = { "Water Mill" },
    },
    BUILDING_SEWER = {
        tag = "LOC_A27_C01_BUILDING_SEWER",
        fallback = "Thermal Purge Conduit",
        vanilla = { "Sewer" },
    },
    BUILDING_FLOOD_BARRIER = {
        tag = "LOC_A27_C01_BUILDING_FLOOD_BARRIER",
        fallback = "Tidal Surge Bulkhead",
        vanilla = { "Flood Barrier" },
    },
    BUILDING_A27_SOLAR_ROOFS = {
        tag = "LOC_A27_C01_BUILDING_A27_SOLAR_ROOFS",
        fallback = "Photovoltaic Collector Array",
        vanilla = { "Solar Roofs" },
    },
    BUILDING_A27_TERRAFOAM_HOUSING = {
        tag = "LOC_A27_C01_BUILDING_A27_TERRAFOAM_HOUSING",
        fallback = "Chassis Bay Complex",
        vanilla = { "Terrafoam Housing" },
    },
    BUILDING_A27_DOMESTIC_ROBOTS = {
        tag = "LOC_A27_C01_BUILDING_A27_DOMESTIC_ROBOTS",
        fallback = "Maintenance Drone Grid",
        vanilla = { "Domestic Robots" },
    },
    BUILDING_A27_AUTONOMOUS_VEHICLES = {
        tag = "LOC_A27_C01_BUILDING_A27_AUTONOMOUS_VEHICLES",
        fallback = "Transit Mesh Network",
        vanilla = { "Autonomous Vehicles" },
    },
    BUILDING_A27_HOLO_COMPANION = {
        tag = "LOC_A27_C01_BUILDING_A27_HOLO_COMPANION",
        fallback = "Synthetic Liaison Nodes",
        vanilla = { "DiJi Network", "Holo-Companion" },
    },
    BUILDING_A27_NEURAL_LINK_CLINIC = {
        tag = "LOC_A27_C01_BUILDING_A27_NEURAL_LINK_CLINIC",
        fallback = "Synaptic Relay Clinic",
        vanilla = { "Neural Link Clinic" },
    },
    BUILDING_A27_LONGEVITY_CLINIC = {
        tag = "LOC_A27_C01_BUILDING_A27_LONGEVITY_CLINIC",
        fallback = "Chassis Renewal Bay",
        vanilla = { "Longevity and Bioprinting Clinic", "Longevity Clinic" },
    },
    BUILDING_A27_BASELINE_BUREAU = {
        tag = "LOC_A27_C01_BUILDING_A27_BASELINE_BUREAU",
        fallback = "Telemetry Audit Core",
        vanilla = { "Baseline Screening Bureau", "Baseline Bureau" },
    },
    BUILDING_A27_VR_SIMULACRUM = {
        tag = "LOC_A27_C01_BUILDING_A27_VR_SIMULACRUM",
        fallback = "Simulation Matrix",
        vanilla = { "Full-Dive VR", "VR Simulacrum" },
    },
    BUILDING_A27_ELECTRIC_SHEEP = {
        tag = "LOC_A27_C01_BUILDING_A27_ELECTRIC_SHEEP",
        fallback = "Sub-Core Exchange",
        vanilla = { "Wetware Exchange" },
    },
    BUILDING_A27_SYNTHETIC_CINEMA = {
        tag = "LOC_A27_C01_BUILDING_A27_SYNTHETIC_CINEMA",
        fallback = "Broadcast Synthesis Spire",
        vanilla = { "Synthetic Cinema" },
    },

    -- All 18 Standard Districts (16 reskinned in districts.json + Canal & Dam)
    DISTRICT_CAMPUS = {
        tag = "LOC_A27_C01_DISTRICT_CAMPUS",
        fallback = "Neural Research Matrix",
        vanilla = { "Campus" },
    },
    DISTRICT_INDUSTRIAL_ZONE = {
        tag = "LOC_A27_C01_DISTRICT_INDUSTRIAL_ZONE",
        fallback = "Automated Heavy Foundry",
        vanilla = { "Industrial Zone" },
    },
    DISTRICT_COMMERCIAL_HUB = {
        tag = "LOC_A27_C01_DISTRICT_COMMERCIAL_HUB",
        fallback = "Algorithmic Exchange Plaza",
        vanilla = { "Commercial Hub" },
    },
    DISTRICT_THEATER = {
        tag = "LOC_A27_C01_DISTRICT_THEATER",
        fallback = "Synthetic Broadcast Amphitheater",
        vanilla = { "Theater Square" },
    },
    DISTRICT_ENCAMPMENT = {
        tag = "LOC_A27_C01_DISTRICT_ENCAMPMENT",
        fallback = "Machine Garrison Citadel",
        vanilla = { "Encampment" },
    },
    DISTRICT_AERODROME = {
        tag = "LOC_A27_C01_DISTRICT_AERODROME",
        fallback = "Autonomous Drone Airfield",
        vanilla = { "Aerodrome" },
    },
    DISTRICT_SPACEPORT = {
        tag = "LOC_A27_C01_DISTRICT_SPACEPORT",
        fallback = "Orbital Mass-Driver Pad",
        vanilla = { "Spaceport" },
    },
    DISTRICT_HARBOR = {
        tag = "LOC_A27_C01_DISTRICT_HARBOR",
        fallback = "Autonomous Deepwater Pier",
        vanilla = { "Harbor" },
    },
    DISTRICT_ENTERTAINMENT_COMPLEX = {
        tag = "LOC_A27_C01_DISTRICT_ENTERTAINMENT_COMPLEX",
        fallback = "VR Immersion Arena",
        vanilla = { "Entertainment Complex" },
    },
    DISTRICT_WATER_ENTERTAINMENT_COMPLEX = {
        tag = "LOC_A27_C01_DISTRICT_WATER_ENTERTAINMENT_COMPLEX",
        fallback = "Offshore Immersion Rig",
        vanilla = { "Water Park" },
    },
    DISTRICT_NEIGHBORHOOD = {
        tag = "LOC_A27_C01_DISTRICT_NEIGHBORHOOD",
        fallback = "Modular Habitation Arcology",
        vanilla = { "Neighborhood" },
    },
    DISTRICT_AQUEDUCT = {
        tag = "LOC_A27_C01_DISTRICT_AQUEDUCT",
        fallback = "Coolant Conduit Viaduct",
        vanilla = { "Aqueduct" },
    },
    DISTRICT_GOVERNMENT = {
        tag = "LOC_A27_C01_DISTRICT_GOVERNMENT",
        fallback = "Central Directorate Plaza",
        vanilla = { "Government Plaza" },
    },
    DISTRICT_DIPLOMATIC_QUARTER = {
        tag = "LOC_A27_C01_DISTRICT_DIPLOMATIC_QUARTER",
        fallback = "Machine Protocol Consulate",
        vanilla = { "Diplomatic Quarter" },
    },
    DISTRICT_HOLY_SITE = {
        tag = "LOC_A27_C01_DISTRICT_HOLY_SITE",
        fallback = "Alignment Conduit Sanctum",
        vanilla = { "Holy Site" },
    },
    DISTRICT_PRESERVE = {
        tag = "LOC_A27_C01_DISTRICT_PRESERVE",
        fallback = "Biosphere Containment Sanctuary",
        vanilla = { "Preserve" },
    },
    DISTRICT_CANAL = {
        tag = "LOC_A27_C01_DISTRICT_CANAL",
        fallback = "Hydro-Logistics Channel",
        vanilla = { "Canal" },
    },
    DISTRICT_DAM = {
        tag = "LOC_A27_C01_DISTRICT_DAM",
        fallback = "Hydro-Grid Regulator",
        vanilla = { "Dam" },
    },

    -- Standard District Tier Buildings
    BUILDING_LIBRARY = {
        tag = "LOC_A27_C01_BUILDING_LIBRARY",
        fallback = "Data Archive",
        vanilla = { "Library" },
    },
    BUILDING_UNIVERSITY = {
        tag = "LOC_A27_C01_BUILDING_UNIVERSITY",
        fallback = "Inference Core",
        vanilla = { "University" },
    },
    BUILDING_RESEARCH_LAB = {
        tag = "LOC_A27_C01_BUILDING_RESEARCH_LAB",
        fallback = "Quantum Research Lab",
        vanilla = { "Research Lab" },
    },
    BUILDING_WORKSHOP = {
        tag = "LOC_A27_C01_BUILDING_WORKSHOP",
        fallback = "Assembly Bay",
        vanilla = { "Workshop" },
    },
    BUILDING_FACTORY = {
        tag = "LOC_A27_C01_BUILDING_FACTORY",
        fallback = "Fabrication Plant",
        vanilla = { "Factory" },
    },
    BUILDING_COAL_POWER_PLANT = {
        tag = "LOC_A27_C01_BUILDING_COAL_POWER_PLANT",
        fallback = "Thermal Power Array",
        vanilla = { "Coal Power Plant" },
    },
    BUILDING_FOSSIL_FUEL_POWER_PLANT = {
        tag = "LOC_A27_C01_BUILDING_FOSSIL_FUEL_POWER_PLANT",
        fallback = "Petro-Core Power Array",
        vanilla = { "Oil Power Plant" },
    },
    BUILDING_POWER_PLANT = {
        tag = "LOC_A27_C01_BUILDING_POWER_PLANT",
        fallback = "Fission Power Array",
        vanilla = { "Nuclear Power Plant" },
    },
    BUILDING_MARKET = {
        tag = "LOC_A27_C01_BUILDING_MARKET",
        fallback = "Compute Exchange",
        vanilla = { "Market" },
    },
    BUILDING_BANK = {
        tag = "LOC_A27_C01_BUILDING_BANK",
        fallback = "Clearing Vault",
        vanilla = { "Bank" },
    },
    BUILDING_STOCK_EXCHANGE = {
        tag = "LOC_A27_C01_BUILDING_STOCK_EXCHANGE",
        fallback = "Algorithmic Bourse",
        vanilla = { "Stock Exchange" },
    },
    BUILDING_AMPHITHEATER = {
        tag = "LOC_A27_C01_BUILDING_AMPHITHEATER",
        fallback = "Signal Amphitheater",
        vanilla = { "Amphitheater" },
    },
    BUILDING_MUSEUM_ART = {
        tag = "LOC_A27_C01_BUILDING_MUSEUM_ART",
        fallback = "Archive Vault",
        vanilla = { "Art Museum" },
    },
    BUILDING_MUSEUM_ARTIFACT = {
        tag = "LOC_A27_C01_BUILDING_MUSEUM_ARTIFACT",
        fallback = "Memory Vault",
        vanilla = { "Archaeological Museum" },
    },
    BUILDING_BROADCAST_CENTER = {
        tag = "LOC_A27_C01_BUILDING_BROADCAST_CENTER",
        fallback = "Relay Broadcast Spire",
        vanilla = { "Broadcast Center" },
    },
    BUILDING_BARRACKS = {
        tag = "LOC_A27_C01_BUILDING_BARRACKS",
        fallback = "Frame Bay",
        vanilla = { "Barracks" },
    },
    BUILDING_STABLE = {
        tag = "LOC_A27_C01_BUILDING_STABLE",
        fallback = "Chassis Hangar",
        vanilla = { "Stable" },
    },
    BUILDING_ARMORY = {
        tag = "LOC_A27_C01_BUILDING_ARMORY",
        fallback = "Ordnance Foundry",
        vanilla = { "Armory" },
    },
    BUILDING_MILITARY_ACADEMY = {
        tag = "LOC_A27_C01_BUILDING_MILITARY_ACADEMY",
        fallback = "Tactical Simulation Core",
        vanilla = { "Military Academy" },
    },
    BUILDING_ARENA = {
        tag = "LOC_A27_C01_BUILDING_ARENA",
        fallback = "Simulation Pod",
        vanilla = { "Arena" },
    },
    BUILDING_ZOO = {
        tag = "LOC_A27_C01_BUILDING_ZOO",
        fallback = "Bio-Specimen Dome",
        vanilla = { "Zoo" },
    },
    BUILDING_STADIUM = {
        tag = "LOC_A27_C01_BUILDING_STADIUM",
        fallback = "Full-Dive Dome",
        vanilla = { "Stadium" },
    },
    BUILDING_LIGHTHOUSE = {
        tag = "LOC_A27_C01_BUILDING_LIGHTHOUSE",
        fallback = "Navigational Beacon",
        vanilla = { "Lighthouse" },
    },
    BUILDING_SHIPYARD = {
        tag = "LOC_A27_C01_BUILDING_SHIPYARD",
        fallback = "Autonomous Drydock",
        vanilla = { "Shipyard" },
    },
    BUILDING_SEAPORT = {
        tag = "LOC_A27_C01_BUILDING_SEAPORT",
        fallback = "Deepwater Logistics Terminal",
        vanilla = { "Seaport" },
    },
    BUILDING_HANGAR = {
        tag = "LOC_A27_C01_BUILDING_HANGAR",
        fallback = "Drone Hangar",
        vanilla = { "Hangar" },
    },
    BUILDING_AIRPORT = {
        tag = "LOC_A27_C01_BUILDING_AIRPORT",
        fallback = "Autonomous Air Hub",
        vanilla = { "Airport" },
    },
    BUILDING_SHRINE = {
        tag = "LOC_A27_C01_BUILDING_SHRINE",
        fallback = "Alignment Relay",
        vanilla = { "Shrine" },
    },
    BUILDING_TEMPLE = {
        tag = "LOC_A27_C01_BUILDING_TEMPLE",
        fallback = "Conduit Spire",
        vanilla = { "Temple" },
    },
    BUILDING_FOOD_MARKET = {
        tag = "LOC_A27_C01_BUILDING_FOOD_MARKET",
        fallback = "Raw Material Depot",
        vanilla = { "Food Market" },
    },
    BUILDING_SHOPPING_MALL = {
        tag = "LOC_A27_C01_BUILDING_SHOPPING_MALL",
        fallback = "Distribution Concourse",
        vanilla = { "Shopping Mall" },
    },
}

A27City01Names.ENTRIES = ENTRIES
A27City01Names.RAW_ICON = RAW_ICON

local function lookup(tag, fallback)
    if Locale and Locale.Lookup then
        local ok, value = pcall(Locale.Lookup, tag)
        if ok and type(value) == "string" and value ~= "" and value ~= tag then
            return value
        end
    end
    return fallback
end

local function escapePattern(s)
    return (s:gsub("([%^%$%(%)%%%.%[%]%*%+%-%?])", "%%%1"))
end

-- Multi-word AI 2027 titles that contain a generic vanilla building word
-- (e.g. "Factory", "Research Lab", "Market") and must stay unchanged.
local PROTECTED_PHRASES = {
    "Cyberdyne Research Lab",
    "Dark Factories",
    "Dark Factory",
    "Software Factory",
    "Machine Market",
}

-- Build exact-name lookup and longest-first phrase list once at load time.
local EXACT_VANILLA = {}
local PHRASE_RULES = {}
for _, phrase in ipairs(PROTECTED_PHRASES) do
    PHRASE_RULES[#PHRASE_RULES + 1] = {
        pattern = escapePattern(phrase),
        literal = phrase,
        length = #phrase,
    }
end
for itemType, entry in pairs(ENTRIES) do
    for _, vanillaName in ipairs(entry.vanilla) do
        EXACT_VANILLA[vanillaName] = itemType
        PHRASE_RULES[#PHRASE_RULES + 1] = {
            pattern = escapePattern(vanillaName),
            itemType = itemType,
            length = #vanillaName,
        }
    end
end
table.sort(PHRASE_RULES, function(a, b)
    if a.length ~= b.length then return a.length > b.length end
    return (a.itemType or a.literal) < (b.itemType or b.literal)
end)

function A27City01Names.IsCity01LocalPlayer()
    if not Game or not Game.GetLocalPlayer then return false end
    local okID, localID = pcall(Game.GetLocalPlayer)
    if not okID or type(localID) ~= "number" or localID < 0 then return false end
    local cfg = PlayerConfigurations and PlayerConfigurations[localID]
    if not cfg or not cfg.GetCivilizationTypeName then return false end
    local okCiv, civName = pcall(cfg.GetCivilizationTypeName, cfg)
    return okCiv and civName == CITY01_CIV
end

A27City01Names.IsActive = A27City01Names.IsCity01LocalPlayer

function A27City01Names.NameForType(itemType, fallback)
    if not A27City01Names.IsCity01LocalPlayer() then return fallback end
    local entry = itemType and ENTRIES[itemType]
    if not entry then return fallback end
    return lookup(entry.tag, entry.fallback)
end

-- Replace whole-word Food / food / FOOD and all [ICON_Food*] tags strictly
-- for City 01, leaving words like "seafood" or "foodstuff" untouched.
local function replaceWholeWord(text, word, replacement)
    local padded = "\1" .. text .. "\1"
    local escaped = escapePattern(word)
    local out = padded:gsub("([^%a])" .. escaped .. "([^%a])", function(pre, post)
        return pre .. replacement .. post
    end)
    -- Repeat once to handle back-to-back single-separator occurrences.
    out = out:gsub("([^%a])" .. escaped .. "([^%a])", function(pre, post)
        return pre .. replacement .. post
    end)
    return out:sub(2, -2)
end

function A27City01Names.TranslateYieldText(text)
    if type(text) ~= "string" or text == "" then return text end
    if not A27City01Names.IsCity01LocalPlayer() then return text end
    local out = text:gsub("%[([Ii][Cc][Oo][Nn]_[Ff][Oo][Oo][Dd][^%]]*)%]", RAW_ICON)
    local upper = lookup("LOC_A27_C01_YIELD_RAW_MATERIALS", "Raw Materials")
    local lower = lookup("LOC_A27_C01_YIELD_RAW_MATERIALS_LOWER", "raw materials")
    out = replaceWholeWord(out, "Food", upper)
    out = replaceWholeWord(out, "FOOD", string.upper(upper))
    out = replaceWholeWord(out, "food", lower)
    return out
end

function A27City01Names.TranslateName(text)
    if type(text) ~= "string" or text == "" then return text end
    if not A27City01Names.IsCity01LocalPlayer() then return text end
    local body, suffix = text:match("^(.-)(%[ICON_Pillaged%])$")
    local core = body or text
    local itemType = EXACT_VANILLA[core]
    if itemType then
        local renamed = A27City01Names.NameForType(itemType, core)
        return suffix and (renamed .. suffix) or renamed
    end
    return A27City01Names.TranslateText(text)
end

-- Single-pass sentinel substitution prevents cascading renames (e.g.
-- "Food Market" -> "Raw Material Depot" runs before "Food" -> "Raw Materials",
-- and "Research Lab" -> "Quantum Research Lab" never matches a second time).
function A27City01Names.TranslateText(text)
    if type(text) ~= "string" or text == "" then return text end
    if not A27City01Names.IsCity01LocalPlayer() then return text end
    local tokens = {}
    local padded = "\1" .. text .. "\1"
    for _, rule in ipairs(PHRASE_RULES) do
        padded = padded:gsub("([^%a])" .. rule.pattern .. "([^%a])", function(pre, post)
            local idx = #tokens + 1
            tokens[idx] = rule.literal or A27City01Names.NameForType(rule.itemType)
            return pre .. "\2" .. tostring(idx) .. "\3" .. post
        end)
    end
    local out = padded:sub(2, -2)
    out = A27City01Names.TranslateYieldText(out)
    out = out:gsub("\2(%d+)\3", function(idx)
        return tokens[tonumber(idx)] or ""
    end)
    return out
end

function A27City01Names.TranslateControlTooltip(control)
    if not control or not A27City01Names.IsCity01LocalPlayer() then return end
    if not control.GetToolTipString or not control.SetToolTipString then return end
    local ok, tip = pcall(control.GetToolTipString, control)
    if ok and type(tip) == "string" and tip ~= "" then
        local nextTip = A27City01Names.TranslateText(tip)
        if nextTip ~= tip then
            pcall(control.SetToolTipString, control, nextTip)
        end
    end
end
