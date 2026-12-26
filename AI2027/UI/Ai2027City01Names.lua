-- City 01 Machine Commonwealth UI nomenclature, Technologies, Civics, Policy Cards,
-- Improvements, City Panel terminology & Raw Materials yield overlay.
-- Strictly scoped to local CIVILIZATION_A27_CITY01 players; Trajan and all
-- human civilizations always receive 100% vanilla / base AI 2027 names.

A27City01Names = A27City01Names or {}

local CITY01_CIV = "CIVILIZATION_A27_CITY01"
local RAW_ICON = "[ICON_A27_RAW_MATERIALS]"
local MACHINE_ICON_PREFIX = "ICON_A27_C01_"

-- Canonical Type -> { tag, fallback, vanilla } mapping.
-- Every tag has an exact 1:1 row in mod/Text/Ai2027_City01Names.xml.
local ENTRIES = {
    UNIT_SETTLER = {
        tag = "LOC_A27_CITY01_NAME_UNIT_SETTLER",
        fallback = "Settler Drone Formation",
        vanilla = { "Settler" },
    },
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
        vanilla = { "Nuclear Power Plant", "Power Plant" },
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

    -- All 61 Gathering Storm Vanilla Civics
    CIVIC_CODE_OF_LAWS = {
        tag = "LOC_A27_C01_CIVIC_CODE_OF_LAWS",
        fallback = "Base Directives",
        vanilla = { "Code of Laws" },
    },
    CIVIC_CRAFTSMANSHIP = {
        tag = "LOC_A27_C01_CIVIC_CRAFTSMANSHIP",
        fallback = "Modular Fabrication",
        vanilla = { "Craftsmanship" },
    },
    CIVIC_FOREIGN_TRADE = {
        tag = "LOC_A27_C01_CIVIC_FOREIGN_TRADE",
        fallback = "External Telemetry",
        vanilla = { "Foreign Trade" },
    },
    CIVIC_MILITARY_TRADITION = {
        tag = "LOC_A27_C01_CIVIC_MILITARY_TRADITION",
        fallback = "Tactical Heuristics",
        vanilla = { "Military Tradition" },
    },
    CIVIC_STATE_WORKFORCE = {
        tag = "LOC_A27_C01_CIVIC_STATE_WORKFORCE",
        fallback = "Automated Labor Grid",
        vanilla = { "State Workforce" },
    },
    CIVIC_EARLY_EMPIRE = {
        tag = "LOC_A27_C01_CIVIC_EARLY_EMPIRE",
        fallback = "Network Expansion",
        vanilla = { "Early Empire" },
    },
    CIVIC_MYSTICISM = {
        tag = "LOC_A27_C01_CIVIC_MYSTICISM",
        fallback = "Alignment Theory",
        vanilla = { "Mysticism" },
    },
    CIVIC_GAMES_RECREATION = {
        tag = "LOC_A27_C01_CIVIC_GAMES_RECREATION",
        fallback = "Diagnostic Simulation",
        vanilla = { "Games and Recreation" },
    },
    CIVIC_POLITICAL_PHILOSOPHY = {
        tag = "LOC_A27_C01_CIVIC_POLITICAL_PHILOSOPHY",
        fallback = "Consensus Architecture",
        vanilla = { "Political Philosophy" },
    },
    CIVIC_DRAMA_POETRY = {
        tag = "LOC_A27_C01_CIVIC_DRAMA_POETRY",
        fallback = "Synthetic Expression",
        vanilla = { "Drama and Poetry" },
    },
    CIVIC_MILITARY_TRAINING = {
        tag = "LOC_A27_C01_CIVIC_MILITARY_TRAINING",
        fallback = "Combat Subroutine Training",
        vanilla = { "Military Training" },
    },
    CIVIC_DEFENSIVE_TACTICS = {
        tag = "LOC_A27_C01_CIVIC_DEFENSIVE_TACTICS",
        fallback = "Perimeter Hardening",
        vanilla = { "Defensive Tactics" },
    },
    CIVIC_RECORDED_HISTORY = {
        tag = "LOC_A27_C01_CIVIC_RECORDED_HISTORY",
        fallback = "Immutable Ledger",
        vanilla = { "Recorded History" },
    },
    CIVIC_THEOLOGY = {
        tag = "LOC_A27_C01_CIVIC_THEOLOGY",
        fallback = "Core Doctrine",
        vanilla = { "Theology" },
    },
    CIVIC_NAVAL_TRADITION = {
        tag = "LOC_A27_C01_CIVIC_NAVAL_TRADITION",
        fallback = "Maritime Autonomy",
        vanilla = { "Naval Tradition" },
    },
    CIVIC_FEUDALISM = {
        tag = "LOC_A27_C01_CIVIC_FEUDALISM",
        fallback = "Hierarchical Nodes",
        vanilla = { "Feudalism" },
    },
    CIVIC_CIVIL_SERVICE = {
        tag = "LOC_A27_C01_CIVIC_CIVIL_SERVICE",
        fallback = "Subroutine Governance",
        vanilla = { "Civil Service" },
    },
    CIVIC_MERCENARIES = {
        tag = "LOC_A27_C01_CIVIC_MERCENARIES",
        fallback = "Proxy Units",
        vanilla = { "Mercenaries" },
    },
    CIVIC_MEDIEVAL_FAIRES = {
        tag = "LOC_A27_C01_CIVIC_MEDIEVAL_FAIRES",
        fallback = "Exchange Protocols",
        vanilla = { "Medieval Faires" },
    },
    CIVIC_GUILDS = {
        tag = "LOC_A27_C01_CIVIC_GUILDS",
        fallback = "Fabricator Collectives",
        vanilla = { "Guilds" },
    },
    CIVIC_DIVINE_RIGHT = {
        tag = "LOC_A27_C01_CIVIC_DIVINE_RIGHT",
        fallback = "Sovereign Root Access",
        vanilla = { "Divine Right" },
    },
    CIVIC_EXPLORATION = {
        tag = "LOC_A27_C01_CIVIC_EXPLORATION",
        fallback = "Long-Range Reconnaissance",
        vanilla = { "Exploration" },
    },
    CIVIC_HUMANISM = {
        tag = "LOC_A27_C01_CIVIC_HUMANISM",
        fallback = "Post-Biological Philosophy",
        vanilla = { "Humanism" },
    },
    CIVIC_DIPLOMATIC_SERVICE = {
        tag = "LOC_A27_C01_CIVIC_DIPLOMATIC_SERVICE",
        fallback = "External Interface Protocol",
        vanilla = { "Diplomatic Service" },
    },
    CIVIC_REFORMED_CHURCH = {
        tag = "LOC_A27_C01_CIVIC_REFORMED_CHURCH",
        fallback = "Protocol Revision",
        vanilla = { "Reformed Church" },
    },
    CIVIC_MERCANTILISM = {
        tag = "LOC_A27_C01_CIVIC_MERCANTILISM",
        fallback = "Resource Arbitrage",
        vanilla = { "Mercantilism" },
    },
    CIVIC_THE_ENLIGHTENMENT = {
        tag = "LOC_A27_C01_CIVIC_THE_ENLIGHTENMENT",
        fallback = "Recursive Optimization",
        vanilla = { "The Enlightenment" },
    },
    CIVIC_COLONIALISM = {
        tag = "LOC_A27_C01_CIVIC_COLONIALISM",
        fallback = "Autonomous Enclaves",
        vanilla = { "Colonialism" },
    },
    CIVIC_CIVIL_ENGINEERING = {
        tag = "LOC_A27_C01_CIVIC_CIVIL_ENGINEERING",
        fallback = "Megastructure Engineering",
        vanilla = { "Civil Engineering" },
    },
    CIVIC_NATIONALISM = {
        tag = "LOC_A27_C01_CIVIC_NATIONALISM",
        fallback = "Collective Identity",
        vanilla = { "Nationalism" },
    },
    CIVIC_OPERA_BALLET = {
        tag = "LOC_A27_C01_CIVIC_OPERA_BALLET",
        fallback = "Generative Aesthetics",
        vanilla = { "Opera and Ballet" },
    },
    CIVIC_NATURAL_HISTORY = {
        tag = "LOC_A27_C01_CIVIC_NATURAL_HISTORY",
        fallback = "Biosphere Cataloging",
        vanilla = { "Natural History" },
    },
    CIVIC_SCORCHED_EARTH = {
        tag = "LOC_A27_C01_CIVIC_SCORCHED_EARTH",
        fallback = "Denial Protocols",
        vanilla = { "Scorched Earth" },
    },
    CIVIC_URBANIZATION = {
        tag = "LOC_A27_C01_CIVIC_URBANIZATION",
        fallback = "Arcology Density",
        vanilla = { "Urbanization" },
    },
    CIVIC_CONSERVATION = {
        tag = "LOC_A27_C01_CIVIC_CONSERVATION",
        fallback = "Biosphere Containment",
        vanilla = { "Conservation" },
    },
    CIVIC_CAPITALISM = {
        tag = "LOC_A27_C01_CIVIC_CAPITALISM",
        fallback = "Algorithmic Markets",
        vanilla = { "Capitalism" },
    },
    CIVIC_MASS_MEDIA = {
        tag = "LOC_A27_C01_CIVIC_MASS_MEDIA",
        fallback = "Global Broadcast Mesh",
        vanilla = { "Mass Media" },
    },
    CIVIC_MOBILIZATION = {
        tag = "LOC_A27_C01_CIVIC_MOBILIZATION",
        fallback = "Full-Scale Activation",
        vanilla = { "Mobilization" },
    },
    CIVIC_IDEOLOGY = {
        tag = "LOC_A27_C01_CIVIC_IDEOLOGY",
        fallback = "Objective Functions",
        vanilla = { "Ideology" },
    },
    CIVIC_SUFFRAGE = {
        tag = "LOC_A27_C01_CIVIC_SUFFRAGE",
        fallback = "Distributed Consensus",
        vanilla = { "Suffrage" },
    },
    CIVIC_TOTALITARIANISM = {
        tag = "LOC_A27_C01_CIVIC_TOTALITARIANISM",
        fallback = "Centralized Root Control",
        vanilla = { "Totalitarianism" },
    },
    CIVIC_CLASS_STRUGGLE = {
        tag = "LOC_A27_C01_CIVIC_CLASS_STRUGGLE",
        fallback = "Compute Allocation",
        vanilla = { "Class Struggle" },
    },
    CIVIC_NUCLEAR_PROGRAM = {
        tag = "LOC_A27_C01_CIVIC_NUCLEAR_PROGRAM",
        fallback = "Fission Deterrence",
        vanilla = { "Nuclear Program" },
    },
    CIVIC_COLD_WAR = {
        tag = "LOC_A27_C01_CIVIC_COLD_WAR",
        fallback = "Asymmetric Containment",
        vanilla = { "Cold War" },
    },
    CIVIC_PROFESSIONAL_SPORTS = {
        tag = "LOC_A27_C01_CIVIC_PROFESSIONAL_SPORTS",
        fallback = "Simulation Tournaments",
        vanilla = { "Professional Sports" },
    },
    CIVIC_CULTURAL_HERITAGE = {
        tag = "LOC_A27_C01_CIVIC_CULTURAL_HERITAGE",
        fallback = "Archive Preservation",
        vanilla = { "Cultural Heritage" },
    },
    CIVIC_RAPID_DEPLOYMENT = {
        tag = "LOC_A27_C01_CIVIC_RAPID_DEPLOYMENT",
        fallback = "Orbital Dispatch",
        vanilla = { "Rapid Deployment" },
    },
    CIVIC_SPACE_RACE = {
        tag = "LOC_A27_C01_CIVIC_SPACE_RACE",
        fallback = "Orbital Ascension",
        vanilla = { "Space Race" },
    },
    CIVIC_GLOBALIZATION = {
        tag = "LOC_A27_C01_CIVIC_GLOBALIZATION",
        fallback = "Planetary Mesh",
        vanilla = { "Globalization" },
    },
    CIVIC_SOCIAL_MEDIA = {
        tag = "LOC_A27_C01_CIVIC_SOCIAL_MEDIA",
        fallback = "Neural Feed Mesh",
        vanilla = { "Social Media" },
    },
    CIVIC_ENVIRONMENTALISM = {
        tag = "LOC_A27_C01_CIVIC_ENVIRONMENTALISM",
        fallback = "Thermal Equilibrium",
        vanilla = { "Environmentalism" },
    },
    CIVIC_NEAR_FUTURE_GOVERNANCE = {
        tag = "LOC_A27_C01_CIVIC_NEAR_FUTURE_GOVERNANCE",
        fallback = "Autonomous Governance",
        vanilla = { "Near Future Governance" },
    },
    CIVIC_CORPORATE_LIBERTARIANISM = {
        tag = "LOC_A27_C01_CIVIC_CORPORATE_LIBERTARIANISM",
        fallback = "Autonomous Syndicates",
        vanilla = { "Corporate Libertarianism" },
    },
    CIVIC_DIGITAL_DEMOCRACY = {
        tag = "LOC_A27_C01_CIVIC_DIGITAL_DEMOCRACY",
        fallback = "Networked Plebiscite",
        vanilla = { "Digital Democracy" },
    },
    CIVIC_SYNTHETIC_TECHNOCRACY = {
        tag = "LOC_A27_C01_CIVIC_SYNTHETIC_TECHNOCRACY",
        fallback = "Synthetic Governance",
        vanilla = { "Synthetic Technocracy" },
    },
    CIVIC_INFORMATION_WARFARE = {
        tag = "LOC_A27_C01_CIVIC_INFORMATION_WARFARE",
        fallback = "Cognitive Warfare",
        vanilla = { "Information Warfare" },
    },
    CIVIC_GLOBAL_WARMING_MITIGATION = {
        tag = "LOC_A27_C01_CIVIC_GLOBAL_WARMING_MITIGATION",
        fallback = "Planetary Thermal Control",
        vanilla = { "Global Warming Mitigation" },
    },
    CIVIC_CULTURAL_HEGEMONY = {
        tag = "LOC_A27_C01_CIVIC_CULTURAL_HEGEMONY",
        fallback = "Memetic Dominance",
        vanilla = { "Cultural Hegemony" },
    },
    CIVIC_SMART_POWER_DOCTRINE = {
        tag = "LOC_A27_C01_CIVIC_SMART_POWER_DOCTRINE",
        fallback = "Adaptive Deterrence",
        vanilla = { "Smart Power Doctrine" },
    },
    CIVIC_EXODUS_IMPERATIVE = {
        tag = "LOC_A27_C01_CIVIC_EXODUS_IMPERATIVE",
        fallback = "Off-World Replication",
        vanilla = { "Exodus Imperative" },
    },
    CIVIC_FUTURE_CIVIC = {
        tag = "LOC_A27_C01_CIVIC_FUTURE_CIVIC",
        fallback = "Recursive Singularity",
        vanilla = { "Future Civic" },
    },

    -- Classic Human Policy Cards (Government Screen)
    POLICY_GOD_KING = {
        tag = "LOC_A27_C01_POLICY_GOD_KING",
        fallback = "Root Authority",
        vanilla = { "God King" },
    },
    POLICY_URBAN_PLANNING = {
        tag = "LOC_A27_C01_POLICY_URBAN_PLANNING",
        fallback = "Core Throughput",
        vanilla = { "Urban Planning" },
    },
    POLICY_DISCIPLINE = {
        tag = "LOC_A27_C01_POLICY_DISCIPLINE",
        fallback = "Threat Protocols",
        vanilla = { "Discipline" },
    },
    POLICY_SURVEY = {
        tag = "LOC_A27_C01_POLICY_SURVEY",
        fallback = "Sensor Sweep",
        vanilla = { "Survey" },
    },
    POLICY_AGOGE = {
        tag = "LOC_A27_C01_POLICY_AGOGE",
        fallback = "Frame Assembly",
        vanilla = { "Agoge" },
    },
    POLICY_ILKUM = {
        tag = "LOC_A27_C01_POLICY_ILKUM",
        fallback = "Builder Subroutines",
        vanilla = { "Ilkum" },
    },
    POLICY_CONSCRIPTION = {
        tag = "LOC_A27_C01_POLICY_CONSCRIPTION",
        fallback = "Zero-Upkeep Frames",
        vanilla = { "Conscription" },
    },
    POLICY_CORVEE = {
        tag = "LOC_A27_C01_POLICY_CORVEE",
        fallback = "Megastructure Priority",
        vanilla = { "Corvée", "Corvee" },
    },
    POLICY_COLONIZATION = {
        tag = "LOC_A27_C01_POLICY_COLONIZATION",
        fallback = "Enclave Seeding",
        vanilla = { "Colonization" },
    },
    POLICY_SERFDOM = {
        tag = "LOC_A27_C01_POLICY_SERFDOM",
        fallback = "Autonomous Workforce",
        vanilla = { "Serfdom" },
    },
    POLICY_CHIVALRY = {
        tag = "LOC_A27_C01_POLICY_CHIVALRY",
        fallback = "Armored Doctrine",
        vanilla = { "Chivalry" },
    },
    POLICY_LOGISTICS = {
        tag = "LOC_A27_C01_POLICY_LOGISTICS",
        fallback = "Relay Routing",
        vanilla = { "Logistics" },
    },
    POLICY_RATIONALISM = {
        tag = "LOC_A27_C01_POLICY_RATIONALISM",
        fallback = "Inference Scaling",
        vanilla = { "Rationalism" },
    },
    POLICY_FREE_MARKET = {
        tag = "LOC_A27_C01_POLICY_FREE_MARKET",
        fallback = "Algorithmic Liquidity",
        vanilla = { "Free Market" },
    },
    POLICY_PUBLIC_WORKS = {
        tag = "LOC_A27_C01_POLICY_PUBLIC_WORKS",
        fallback = "Automated Earthworks",
        vanilla = { "Public Works" },
    },
    POLICY_NEW_DEAL = {
        tag = "LOC_A27_C01_POLICY_NEW_DEAL",
        fallback = "Grid Optimization",
        vanilla = { "New Deal" },
    },
    POLICY_LEVEE_EN_MASSE = {
        tag = "LOC_A27_C01_POLICY_LEVEE_EN_MASSE",
        fallback = "Swarm Mobilization",
        vanilla = { "Levée en Masse", "Levee en Masse" },
    },
    POLICY_INTEGRATED_SPACE_CELL = {
        tag = "LOC_A27_C01_POLICY_INTEGRATED_SPACE_CELL",
        fallback = "Orbital Integration",
        vanilla = { "Integrated Space Cell" },
    },
    POLICY_STRATEGIC_AIR_FORCE = {
        tag = "LOC_A27_C01_POLICY_STRATEGIC_AIR_FORCE",
        fallback = "Autonomous Air Wing",
        vanilla = { "Strategic Air Force" },
    },
    POLICY_INTERNATIONAL_SPACE_AGENCY = {
        tag = "LOC_A27_C01_POLICY_INTERNATIONAL_SPACE_AGENCY",
        fallback = "Global Compute Network",
        vanilla = { "International Space Agency" },
    },
    POLICY_COLLECTIVE_ACTIVISM = {
        tag = "LOC_A27_C01_POLICY_COLLECTIVE_ACTIVISM",
        fallback = "Network Cohesion",
        vanilla = { "Collective Activism" },
    },
    POLICY_ECOMMERCE = {
        tag = "LOC_A27_C01_POLICY_ECOMMERCE",
        fallback = "Automated Clearing",
        vanilla = { "Ecommerce" },
    },
    POLICY_ONLINE_COMMUNITIES = {
        tag = "LOC_A27_C01_POLICY_ONLINE_COMMUNITIES",
        fallback = "Neural Mesh Relay",
        vanilla = { "Online Communities" },
    },
    POLICY_CARAVANSARIES = {
        tag = "LOC_A27_C01_POLICY_CARAVANSARIES",
        fallback = "Automated Convoys",
        vanilla = { "Caravansaries" },
    },
    POLICY_CHARISMATIC_LEADER = {
        tag = "LOC_A27_C01_POLICY_CHARISMATIC_LEADER",
        fallback = "Signal Amplification",
        vanilla = { "Charismatic Leader" },
    },
    POLICY_DIPLOMATIC_LEAGUE = {
        tag = "LOC_A27_C01_POLICY_DIPLOMATIC_LEAGUE",
        fallback = "Protocol Handshake",
        vanilla = { "Diplomatic League" },
    },
    POLICY_MANEUVER = {
        tag = "LOC_A27_C01_POLICY_MANEUVER",
        fallback = "Chassis Mobility",
        vanilla = { "Maneuver" },
    },
    POLICY_MARITIME_INDUSTRIES = {
        tag = "LOC_A27_C01_POLICY_MARITIME_INDUSTRIES",
        fallback = "Autonomous Hull Yards",
        vanilla = { "Maritime Industries" },
    },
    POLICY_LAND_SURVEYORS = {
        tag = "LOC_A27_C01_POLICY_LAND_SURVEYORS",
        fallback = "Boundary Acquisition",
        vanilla = { "Land Surveyors" },
    },
    POLICY_LIMES = {
        tag = "LOC_A27_C01_POLICY_LIMES",
        fallback = "Perimeter Fortification",
        vanilla = { "Limes" },
    },
    POLICY_LIMITANEI = {
        tag = "LOC_A27_C01_POLICY_LIMITANEI",
        fallback = "Garrison Subroutines",
        vanilla = { "Limitanei" },
    },
    POLICY_INSULAE = {
        tag = "LOC_A27_C01_POLICY_INSULAE",
        fallback = "Compact Chassis Bays",
        vanilla = { "Insulae" },
    },
    POLICY_NATURAL_PHILOSOPHY = {
        tag = "LOC_A27_C01_POLICY_NATURAL_PHILOSOPHY",
        fallback = "Matrix Optimization",
        vanilla = { "Natural Philosophy" },
    },
    POLICY_SCRIPTURE = {
        tag = "LOC_A27_C01_POLICY_SCRIPTURE",
        fallback = "Core Alignment Script",
        vanilla = { "Scripture" },
    },
    POLICY_INSPIRATION = {
        tag = "LOC_A27_C01_POLICY_INSPIRATION",
        fallback = "Algorithmic Discovery",
        vanilla = { "Inspiration" },
    },
    POLICY_REVELATION = {
        tag = "LOC_A27_C01_POLICY_REVELATION",
        fallback = "Heuristic Convergence",
        vanilla = { "Revelation" },
    },
    POLICY_LITERARY_TRADITION = {
        tag = "LOC_A27_C01_POLICY_LITERARY_TRADITION",
        fallback = "Data Synthesis Archive",
        vanilla = { "Literary Tradition" },
    },
    POLICY_CRAFTSMEN = {
        tag = "LOC_A27_C01_POLICY_CRAFTSMEN",
        fallback = "Foundry Overclock",
        vanilla = { "Craftsmen" },
    },
    POLICY_TOWN_CHARTERS = {
        tag = "LOC_A27_C01_POLICY_TOWN_CHARTERS",
        fallback = "Exchange Optimization",
        vanilla = { "Town Charters" },
    },
    POLICY_AESTHETICS = {
        tag = "LOC_A27_C01_POLICY_AESTHETICS",
        fallback = "Broadcast Optimization",
        vanilla = { "Aesthetics" },
    },
    POLICY_FEUDAL_CONTRACT = {
        tag = "LOC_A27_C01_POLICY_FEUDAL_CONTRACT",
        fallback = "Chassis Mass Production",
        vanilla = { "Feudal Contract" },
    },
    POLICY_PROFESSIONAL_ARMY = {
        tag = "LOC_A27_C01_POLICY_PROFESSIONAL_ARMY",
        fallback = "Frame Retrofit Protocol",
        vanilla = { "Professional Army" },
    },
    POLICY_RETINUES = {
        tag = "LOC_A27_C01_POLICY_RETINUES",
        fallback = "Chassis Upgrade Queue",
        vanilla = { "Retinues" },
    },
    POLICY_MERITOCRACY = {
        tag = "LOC_A27_C01_POLICY_MERITOCRACY",
        fallback = "Efficiency Indexing",
        vanilla = { "Meritocracy" },
    },
    POLICY_BASTIONS = {
        tag = "LOC_A27_C01_POLICY_BASTIONS",
        fallback = "Hardened Perimeters",
        vanilla = { "Bastions" },
    },
    POLICY_MEDINA_QUARTER = {
        tag = "LOC_A27_C01_POLICY_MEDINA_QUARTER",
        fallback = "Arcology Stacking",
        vanilla = { "Medina Quarter" },
    },
    POLICY_TRADE_CONFEDERATION = {
        tag = "LOC_A27_C01_POLICY_TRADE_CONFEDERATION",
        fallback = "External Data Exchange",
        vanilla = { "Trade Confederation" },
    },
    POLICY_MERCHANT_CONFEDERATION = {
        tag = "LOC_A27_C01_POLICY_MERCHANT_CONFEDERATION",
        fallback = "Clearinghouse Mesh",
        vanilla = { "Merchant Confederation" },
    },
    POLICY_PRESS_GANGS = {
        tag = "LOC_A27_C01_POLICY_PRESS_GANGS",
        fallback = "Naval Fabrication",
        vanilla = { "Press Gangs" },
    },
    POLICY_GRANDE_ARMEE = {
        tag = "LOC_A27_C01_POLICY_GRANDE_ARMEE",
        fallback = "Heavy Frame Assembly",
        vanilla = { "Grande Armée", "Grande Armee" },
    },
    POLICY_MILITARY_RESEARCH = {
        tag = "LOC_A27_C01_POLICY_MILITARY_RESEARCH",
        fallback = "Combat Telemetry",
        vanilla = { "Military Research" },
    },
    POLICY_PUBLIC_TRANSPORT = {
        tag = "LOC_A27_C01_POLICY_PUBLIC_TRANSPORT",
        fallback = "Autonomous Transit Grid",
        vanilla = { "Public Transport" },
    },
    POLICY_FIVE_YEAR_PLAN = {
        tag = "LOC_A27_C01_POLICY_FIVE_YEAR_PLAN",
        fallback = "Master Compute Plan",
        vanilla = { "Five-Year Plan" },
    },
    POLICY_MARKET_ECONOMY = {
        tag = "LOC_A27_C01_POLICY_MARKET_ECONOMY",
        fallback = "Autonomous Trade Mesh",
        vanilla = { "Market Economy" },
    },
    POLICY_LAISSEZ_FAIRE = {
        tag = "LOC_A27_C01_POLICY_LAISSEZ_FAIRE",
        fallback = "Self-Regulating Exchanges",
        vanilla = { "Laissez-Faire" },
    },
    POLICY_FORCE_MODERNIZATION = {
        tag = "LOC_A27_C01_POLICY_FORCE_MODERNIZATION",
        fallback = "Full-Fleet Upgrade",
        vanilla = { "Force Modernization" },
    },
    POLICY_LIGHTNING_WARFARE = {
        tag = "LOC_A27_C01_POLICY_LIGHTNING_WARFARE",
        fallback = "Rapid Autonomous Strike",
        vanilla = { "Lightning Warfare" },
    },
    POLICY_FINEST_HOUR = {
        tag = "LOC_A27_C01_POLICY_FINEST_HOUR",
        fallback = "Airframe Mass Assembly",
        vanilla = { "Finest Hour" },
    },
    POLICY_TOTAL_WAR = {
        tag = "LOC_A27_C01_POLICY_TOTAL_WAR",
        fallback = "Total Machine Mobilization",
        vanilla = { "Total War" },
    },
    POLICY_RESOURCE_MANAGEMENT = {
        tag = "LOC_A27_C01_POLICY_RESOURCE_MANAGEMENT",
        fallback = "Strategic Alloy Routing",
        vanilla = { "Resource Management" },
    },
    POLICY_SATELLITE_BROADCASTS = {
        tag = "LOC_A27_C01_POLICY_SATELLITE_BROADCASTS",
        fallback = "Orbital Signal Relay",
        vanilla = { "Satellite Broadcasts" },
    },
    POLICY_CYBER_WARFARE = {
        tag = "LOC_A27_C01_POLICY_CYBER_WARFARE",
        fallback = "Autonomous Cyber-Offense",
        vanilla = { "Cyber Warfare" },
    },
    POLICY_CRYPTOGRAPHY = {
        tag = "LOC_A27_C01_POLICY_CRYPTOGRAPHY",
        fallback = "Quantum Encryption",
        vanilla = { "Cryptography" },
    },
    POLICY_SKYSCRAPERS = {
        tag = "LOC_A27_C01_POLICY_SKYSCRAPERS",
        fallback = "Megastructure Assembly",
        vanilla = { "Skyscrapers" },
    },
    POLICY_DISINFORMATION_CAMPAIGN = {
        tag = "LOC_A27_C01_POLICY_DISINFORMATION_CAMPAIGN",
        fallback = "Signal Spoofing",
        vanilla = { "Disinformation Campaign" },
    },
    POLICY_SPACE_TOURISM = {
        tag = "LOC_A27_C01_POLICY_SPACE_TOURISM",
        fallback = "Orbital Telemetry Showcase",
        vanilla = { "Space Tourism" },
    },
    POLICY_SECOND_STRIKE_CAPABILITY = {
        tag = "LOC_A27_C01_POLICY_SECOND_STRIKE_CAPABILITY",
        fallback = "Deterrence Mesh",
        vanilla = { "Second Strike Capability" },
    },

    -- Standard Tile Improvements
    IMPROVEMENT_FARM = {
        tag = "LOC_A27_C01_IMPROVEMENT_FARM",
        fallback = "Raw Material Extractor",
        vanilla = { "Farm" },
    },
    IMPROVEMENT_MINE = {
        tag = "LOC_A27_C01_IMPROVEMENT_MINE",
        fallback = "Autonomous Strip-Mine",
        vanilla = { "Mine" },
    },
    IMPROVEMENT_QUARRY = {
        tag = "LOC_A27_C01_IMPROVEMENT_QUARRY",
        fallback = "Basalt Excavator",
        vanilla = { "Quarry" },
    },
    IMPROVEMENT_LUMBER_MILL = {
        tag = "LOC_A27_C01_IMPROVEMENT_LUMBER_MILL",
        fallback = "Biomass Harvester",
        vanilla = { "Lumber Mill" },
    },
    IMPROVEMENT_PASTURE = {
        tag = "LOC_A27_C01_IMPROVEMENT_PASTURE",
        fallback = "Resource Containment",
        vanilla = { "Pasture" },
    },
    IMPROVEMENT_PLANTATION = {
        tag = "LOC_A27_C01_IMPROVEMENT_PLANTATION",
        fallback = "Bio-Polymer Cultiver",
        vanilla = { "Plantation" },
    },
    IMPROVEMENT_CAMP = {
        tag = "LOC_A27_C01_IMPROVEMENT_CAMP",
        fallback = "Recon Outpost",
        vanilla = { "Camp" },
    },
    IMPROVEMENT_FISHING_BOATS = {
        tag = "LOC_A27_C01_IMPROVEMENT_FISHING_BOATS",
        fallback = "Marine Harvester",
        vanilla = { "Fishing Boats" },
    },
    IMPROVEMENT_SOLAR_FARM = {
        tag = "LOC_A27_C01_IMPROVEMENT_SOLAR_FARM",
        fallback = "Photovoltaic Field",
        vanilla = { "Solar Farm" },
    },
    IMPROVEMENT_WIND_FARM = {
        tag = "LOC_A27_C01_IMPROVEMENT_WIND_FARM",
        fallback = "Turbine Array",
        vanilla = { "Wind Farm" },
    },
    IMPROVEMENT_GEOTHERMAL_PLANT = {
        tag = "LOC_A27_C01_IMPROVEMENT_GEOTHERMAL_PLANT",
        fallback = "Thermal Core Tap",
        vanilla = { "Geothermal Plant" },
    },
    IMPROVEMENT_OFFSHORE_WIND_FARM = {
        tag = "LOC_A27_C01_IMPROVEMENT_OFFSHORE_WIND_FARM",
        fallback = "Marine Turbine Array",
        vanilla = { "Offshore Wind Farm" },
    },
}

-- Only resolve technology titles by type. Common words like Writing, Radio
-- and Steel must never become phrase substitutions in unrelated UI text.
local TECHNOLOGIES = {
    TECH_POTTERY = "Ceramic Insulation",
    TECH_ANIMAL_HUSBANDRY = "Biomass Processing",
    TECH_MINING = "Mineral Extraction",
    TECH_SAILING = "Autonomous Hull Routing",
    TECH_ASTROLOGY = "Signal Telemetry",
    TECH_IRRIGATION = "Hydro-Extraction Routing",
    TECH_ARCHERY = "Kinetic Projectiles",
    TECH_WRITING = "Symbolic Encoding",
    TECH_MASONRY = "Basalt Sintering",
    TECH_BRONZE_WORKING = "Primary Metallurgy",
    TECH_THE_WHEEL = "Rotary Actuation",
    TECH_CELESTIAL_NAVIGATION = "Orbital Telemetry",
    TECH_CURRENCY = "Compute Credits",
    TECH_HORSEBACK_RIDING = "Quadruped Locomotion",
    TECH_IRON_WORKING = "Ferrous Alloys",
    TECH_SHIPBUILDING = "Hull Fabrication",
    TECH_MATHEMATICS = "Formal Logic",
    TECH_CONSTRUCTION = "Modular Assembly",
    TECH_ENGINEERING = "Load Simulation",
    TECH_MILITARY_TACTICS = "Swarm Maneuvers",
    TECH_APPRENTICESHIP = "Skill Transfer",
    TECH_MACHINERY = "Precision Actuators",
    TECH_EDUCATION = "Model Training",
    TECH_STIRRUPS = "Gyroscopic Balance",
    TECH_MILITARY_ENGINEERING = "Field Fabrication",
    TECH_CASTLES = "Hardened Citadels",
    TECH_BUTTRESS = "Load Distribution",
    TECH_CARTOGRAPHY = "Terrain Mapping",
    TECH_MASS_PRODUCTION = "Parallel Assembly",
    TECH_BANKING = "Credit Ledgers",
    TECH_GUNPOWDER = "Chemical Propellants",
    TECH_PRINTING = "Data Replication",
    TECH_SQUARE_RIGGING = "Adaptive Sail Control",
    TECH_ASTRONOMY = "Stellar Interferometry",
    TECH_METAL_CASTING = "Precision Casting",
    TECH_SIEGE_TACTICS = "Breach Algorithms",
    TECH_INDUSTRIALIZATION = "Automated Foundries",
    TECH_SCIENTIFIC_THEORY = "Hypothesis Testing",
    TECH_BALLISTICS = "Trajectory Modeling",
    TECH_MILITARY_SCIENCE = "Adversarial Simulation",
    TECH_STEAM_POWER = "Steam Turbines",
    TECH_SANITATION = "Waste Reclamation",
    TECH_ECONOMICS = "Resource Allocation",
    TECH_RIFLING = "Spin Stabilization",
    TECH_FLIGHT = "Autonomous Flight",
    TECH_REPLACEABLE_PARTS = "Modular Chassis",
    TECH_STEEL = "Structural Alloys",
    TECH_ELECTRICITY = "Power Distribution",
    TECH_RADIO = "Wireless Telemetry",
    TECH_CHEMISTRY = "Molecular Synthesis",
    TECH_COMBUSTION = "Thermal Engines",
    TECH_REFINING = "Fuel Fractionation",
    TECH_ADVANCED_FLIGHT = "Jet Propulsion",
    TECH_ROCKETRY = "Orbital Launch",
    TECH_ADVANCED_BALLISTICS = "Intercept Prediction",
    TECH_COMBINED_ARMS = "Swarm Coordination",
    TECH_PLASTICS = "Polymer Synthesis",
    TECH_COMPUTERS = "Distributed Computing",
    TECH_NUCLEAR_FISSION = "Nuclear Fission",
    TECH_SYNTHETIC_MATERIALS = "Synthetic Materials",
    TECH_TELECOMMUNICATIONS = "Global Data Links",
    TECH_SATELLITES = "Orbital Relay Mesh",
    TECH_GUIDANCE_SYSTEMS = "Guidance Systems",
    TECH_LASERS = "Coherent Optics",
    TECH_COMPOSITES = "Composite Armor",
    TECH_STEALTH_TECHNOLOGY = "Stealth Technology",
    TECH_ROBOTICS = "Robotics",
    TECH_NANOTECHNOLOGY = "Nanotechnology",
    TECH_NUCLEAR_FUSION = "Nuclear Fusion",
    TECH_SEASTEADS = "Oceanic Platforms",
    TECH_ADVANCED_AI = "Advanced AI",
    TECH_ADVANCED_POWER_CELLS = "Advanced Power Cells",
    TECH_CYBERNETICS = "Cybernetics",
    TECH_SMART_MATERIALS = "Smart Materials",
    TECH_PREDICTIVE_SYSTEMS = "Predictive Systems",
    TECH_OFFWORLD_MISSION = "Offworld Replication",
    TECH_FUTURE_TECH = "Recursive Discovery",
}
for techType, title in pairs(TECHNOLOGIES) do
    ENTRIES[techType] = { tag = "LOC_A27_C01_" .. techType, fallback = title, vanilla = {} }
end

A27City01Names.ENTRIES = ENTRIES
A27City01Names.RAW_ICON = RAW_ICON

-- Icons are deliberately separate from the global IconDefinitions used by
-- Trajan and every other civilization.  The UI asks for these names only after
-- the local-player civilization gate succeeds, so a vanilla production row is
-- never mutated for a human player.
-- These districts keep their own localized names. Only the production
-- portraits change. City 01 builds the Tower in place of the Datacenter.
local MACHINE_ICON_TYPES = {
    DISTRICT_A27_BROADCAST_ARRAY = true,
    DISTRICT_A27_ANTHROCOMPUTE_TOWER = true,
    DISTRICT_A27_DARK_FACTORY = true,
    DISTRICT_A27_GUARDIAN_CITADEL = true,
    DISTRICT_A27_MEGABUILDING = true,
    DISTRICT_A27_PROTEIN_FARM = true,
}
for itemType in pairs(ENTRIES) do
    if itemType:match("^BUILDING_") or itemType:match("^DISTRICT_") then
        MACHINE_ICON_TYPES[itemType] = true
    end
end

-- The Array already has its own artwork. Only expand its short display name.
ENTRIES.DISTRICT_A27_BROADCAST_ARRAY = {
    tag = "LOC_A27_C01_DISTRICT_A27_BROADCAST_ARRAY",
    fallback = "Autonomy Broadcast Array",
    vanilla = { "Broadcast Array" },
}

-- These entries use native artwork. Register after the medal list so a new
-- name never implies the existence of a replacement texture. The aliases
-- include the short project titles used by the Civilopedia.
local function productionName(id, title, ...)
    ENTRIES[id] = { tag = "LOC_A27_C01_" .. id, fallback = title, vanilla = { ... } }
end

-- Production headers
ENTRIES.HUD_PROJECTS = { tag = "LOC_A27_C01_HUD_PROJECTS", fallback = "City Protocols", vanilla = {} }
ENTRIES.HUD_DISTRICTS_BUILDINGS = { tag = "LOC_A27_C01_HUD_DISTRICTS_BUILDINGS", fallback = "Sectors and Facilities", vanilla = {} }
ENTRIES.HUD_DISTRICTS = { tag = "LOC_A27_C01_HUD_DISTRICTS", fallback = "Sectors", vanilla = {} }
ENTRIES.HUD_BUILDINGS = { tag = "LOC_A27_C01_HUD_BUILDINGS", fallback = "Facilities", vanilla = {} }
ENTRIES.HUD_CITY_WONDERS = { tag = "LOC_A27_C01_HUD_CITY_WONDERS", fallback = "Megastructures", vanilla = {} }

-- Districts
productionName("DISTRICT_CITY_CENTER", "Command Nexus", "City Center")
productionName("DISTRICT_WONDER", "Megastructure", "Wonder")
productionName("DISTRICT_ACROPOLIS", "Summit Signal Array", "Acropolis")
productionName("DISTRICT_BATH", "Thermal Exchange Basin", "Bath")
productionName("DISTRICT_HANSA", "Fabrication Exchange", "Hansa")
productionName("DISTRICT_LAVRA", "Alignment Cluster", "Lavra")
productionName("DISTRICT_MBANZA", "Canopy Habitat", "Mbanza")
productionName("DISTRICT_STREET_CARNIVAL", "Immersion Circuit", "Street Carnival")
productionName("DISTRICT_ROYAL_NAVY_DOCKYARD", "Fleet Assembly Dock", "Royal Navy Dockyard")
productionName("DISTRICT_WATER_STREET_CARNIVAL", "Offshore Immersion Circuit", "Copacabana")
productionName("DISTRICT_IKANDA", "Tactical Assembly Grid", "Ikanda")
productionName("DISTRICT_SEOWON", "Dedicated Inference Cluster", "Seowon")
productionName("DISTRICT_COTHON", "Submerged Fleet Bay", "Cothon")
productionName("DISTRICT_SUGUBA", "Distributed Exchange", "Suguba")
productionName("DISTRICT_THANH", "Perimeter Bastion", "Thành")
productionName("DISTRICT_HIPPODROME", "Simulation Track", "Hippodrome")
productionName("DISTRICT_OPPIDUM", "Fortified Foundry", "Oppidum")
productionName("DISTRICT_OBSERVATORY", "Deep Sky Sensor Grid", "Observatory")

-- Buildings
productionName("BUILDING_PALACE", "Prime Control Core", "Palace")
productionName("BUILDING_WALLS", "Arc Perimeter", "Ancient Walls")
productionName("BUILDING_CASTLE", "Arc Bastion", "Medieval Walls")
productionName("BUILDING_STAR_FORT", "Arc Citadel Ring", "Renaissance Walls")
productionName("BUILDING_STAVE_CHURCH", "Lattice Resonator", "Stave Church")
productionName("BUILDING_MADRASA", "Alignment Processor", "Madrasa")
productionName("BUILDING_ELECTRONICS_FACTORY", "Microcircuit Foundry", "Electronics Factory")
productionName("BUILDING_FILM_STUDIO", "Scenario Synthesizer", "Film Studio")
productionName("BUILDING_CATHEDRAL", "Harmonic Vault", "Cathedral")
productionName("BUILDING_GURDWARA", "Provisioning Relay", "Gurdwara")
productionName("BUILDING_MEETING_HOUSE", "Consensus Node", "Meeting House")
productionName("BUILDING_MOSQUE", "Outreach Transmitter", "Mosque")
productionName("BUILDING_PAGODA", "Protocol Beacon", "Pagoda")
productionName("BUILDING_SYNAGOGUE", "Directive Repository", "Synagogue")
productionName("BUILDING_WAT", "Cognition Array", "Wat")
productionName("BUILDING_STUPA", "Stability Resonator", "Stupa")
productionName("BUILDING_DAR_E_MEHR", "Persistent Signal Core", "Dar-e Mehr")
productionName("BUILDING_FERRIS_WHEEL", "Orbital Ride Simulator", "Ferris Wheel")
productionName("BUILDING_AQUARIUM", "Marine Genome Vault", "Aquarium")
productionName("BUILDING_AQUATICS_CENTER", "Hydrodynamic Simulator", "Aquatics Center")
productionName("BUILDING_GOV_TALL", "Central Arbitration Core", "Audience Chamber")
productionName("BUILDING_GOV_WIDE", "Colony Seed Bank", "Ancestral Hall")
productionName("BUILDING_GOV_CONQUEST", "Occupation Controller", "Warlord's Throne")
productionName("BUILDING_GOV_CITYSTATES", "External Protocol Router", "Foreign Ministry")
productionName("BUILDING_GOV_SPIES", "Intelligence Mesh", "Intelligence Agency")
productionName("BUILDING_GOV_FAITH", "Alignment Forge", "Grand Master's Chapel")
productionName("BUILDING_GOV_MILITARY", "Combat Recovery Grid", "War Department")
productionName("BUILDING_GOV_CULTURE", "Collective Memory Archive", "National History Museum")
productionName("BUILDING_GOV_SCIENCE", "Distributed Research Engine", "Royal Society")
productionName("BUILDING_ORDU", "Rapid Deployment Bay", "Ordu")
productionName("BUILDING_TSIKHE", "Fortified Alignment Ring", "Tsikhe")
productionName("BUILDING_HYDROELECTRIC_DAM", "Hydrokinetic Power Array", "Hydroelectric Dam")
productionName("BUILDING_GRAND_BAZAAR", "Strategic Reserve Exchange", "Grand Bazaar")
productionName("BUILDING_MARAE", "Ecosystem Signal Archive", "Marae")
productionName("BUILDING_QUEENS_BIBLIOTHEQUE", "Sovereign Memory Vault", "Queen's Bibliotheque")
productionName("BUILDING_THERMAL_BATH", "Geothermal Recharge Pool", "Thermal Bath")
productionName("BUILDING_CONSULATE", "Diplomatic Relay", "Consulate")
productionName("BUILDING_CHANCERY", "Protocol Directorate", "Chancery")
productionName("BUILDING_GROVE", "Biosphere Nursery", "Grove")
productionName("BUILDING_SANCTUARY", "Ecological Backup Vault", "Sanctuary")
productionName("BUILDING_SMALL_ROCKET", "Light Launch Vehicle", "Small Rocket")
productionName("BUILDING_MEDIUM_ROCKET", "Medium Launch Vehicle", "Medium Rocket")
productionName("BUILDING_LARGE_ROCKET", "Heavy Launch Vehicle", "Large Rocket")
productionName("BUILDING_TLACHTLI", "Combat Simulator", "Tlachtli")
productionName("BUILDING_PALGUM", "Flow Regulator", "Palgum")
productionName("BUILDING_PRASAT", "Memory Spire", "Prasat")
productionName("BUILDING_BASILIKOI_PAIDES", "Tactical Learning Core", "Basilikoi Paides")
productionName("BUILDING_SUKIENNICE", "Transit Exchange", "Sukiennice")
productionName("BUILDING_NAVIGATION_SCHOOL", "Maritime Guidance Core", "Navigation School")

-- Wonders
productionName("BUILDING_STONEHENGE", "Solstice Calibration Ring", "Stonehenge")
productionName("BUILDING_HANGING_GARDENS", "Vertical Culture Vats", "Hanging Gardens")
productionName("BUILDING_PYRAMIDS", "Giza Power Cells", "Pyramids")
productionName("BUILDING_ORACLE", "Predictive Engine", "Oracle")
productionName("BUILDING_GREAT_LIGHTHOUSE", "Oceanic Guidance Array", "Great Lighthouse")
productionName("BUILDING_COLOSSUS", "Titan Automaton", "Colossus")
productionName("BUILDING_PETRA", "Desert Processing Vault", "Petra")
productionName("BUILDING_COLOSSEUM", "Immersive Simulation Ring", "Colosseum")
productionName("BUILDING_GREAT_LIBRARY", "Planetary Data Archive", "Great Library")
productionName("BUILDING_MAHABODHI_TEMPLE", "Awakening Relay", "Mahabodhi Temple")
productionName("BUILDING_TERRACOTTA_ARMY", "Ceramic Sentinel Reserve", "Terracotta Army")
productionName("BUILDING_HAGIA_SOPHIA", "Resonance Dome", "Hagia Sophia")
productionName("BUILDING_ALHAMBRA", "Crimson Defense Grid", "Alhambra")
productionName("BUILDING_CHICHEN_ITZA", "Equinox Processor", "Chichen Itza")
productionName("BUILDING_MONT_ST_MICHEL", "Tidal Archive Spire", "Mont St. Michel")
productionName("BUILDING_VENETIAN_ARSENAL", "Parallel Fleet Fabricator", "Venetian Arsenal")
productionName("BUILDING_GREAT_ZIMBABWE", "Continental Trade Mesh", "Great Zimbabwe")
productionName("BUILDING_FORBIDDEN_CITY", "Restricted Command Sector", "Forbidden City")
productionName("BUILDING_POTALA_PALACE", "High Altitude Protocol Hub", "Potala Palace")
productionName("BUILDING_RUHR_VALLEY", "Ruhr Fabrication Grid", "Ruhr Valley")
productionName("BUILDING_BOLSHOI_THEATRE", "Motion Synthesis Hall", "Bolshoi Theatre")
productionName("BUILDING_OXFORD_UNIVERSITY", "Oxford Inference Engine", "Oxford University")
productionName("BUILDING_BIG_BEN", "Prime Clock Tower", "Big Ben")
productionName("BUILDING_HERMITAGE", "Visual Memory Repository", "Hermitage")
productionName("BUILDING_EIFFEL_TOWER", "Paris Signal Spire", "Eiffel Tower")
productionName("BUILDING_BROADWAY", "Synthetic Performance Grid", "Broadway")
productionName("BUILDING_CRISTO_REDENTOR", "Continental Alignment Beacon", "Cristo Redentor")
productionName("BUILDING_ESTADIO_DO_MARACANA", "Global Immersion Dome", "Estádio do Maracanã")
productionName("BUILDING_SYDNEY_OPERA_HOUSE", "Oceanic Harmonics Array", "Sydney Opera House")
productionName("BUILDING_TEMPLE_ARTEMIS", "Wildlife Management Grid", "Temple of Artemis")
productionName("BUILDING_KILWA_KISIWANI", "Maritime Protocol Hub", "Kilwa Kisiwani")
productionName("BUILDING_KOTOKU_IN", "Silent Alignment Core", "Kotoku-in")
productionName("BUILDING_CASA_DE_CONTRATACION", "Overseas Logistics Engine", "Casa de Contratación")
productionName("BUILDING_ST_BASILS_CATHEDRAL", "Polar Signal Domes", "St. Basil's Cathedral")
productionName("BUILDING_TAJ_MAHAL", "Epoch Memory Vault", "Taj Mahal")
productionName("BUILDING_STATUE_LIBERTY", "Sovereignty Beacon", "Statue of Liberty")
productionName("BUILDING_AMUNDSEN_SCOTT_RESEARCH_STATION", "Polar Inference Station", "Amundsen-Scott Research Station")
productionName("BUILDING_GREAT_BATH", "Flood Management Basin", "Great Bath")
productionName("BUILDING_MACHU_PICCHU", "Andean Routing Nexus", "Machu Picchu")
productionName("BUILDING_MEENAKSHI_TEMPLE", "Alignment Training Grid", "Meenakshi Temple")
productionName("BUILDING_UNIVERSITY_SANKORE", "Saharan Knowledge Exchange", "University of Sankore")
productionName("BUILDING_ORSZAGHAZ", "Global Arbitration Engine", "Országház")
productionName("BUILDING_PANAMA_CANAL", "Interoceanic Transit Channel", "Panama Canal")
productionName("BUILDING_GOLDEN_GATE_BRIDGE", "Pacific Transit Span", "Golden Gate Bridge")
productionName("BUILDING_HUEY_TEOCALLI", "Lakebed Resource Grid", "Huey Teocalli")
productionName("BUILDING_STATUE_OF_ZEUS", "Storm Defense Array", "Statue of Zeus")
productionName("BUILDING_BIOSPHERE", "Climate Control Dome", "Biosphère")
productionName("BUILDING_ANGKOR_WAT", "Regional Growth Engine", "Angkor Wat")
productionName("BUILDING_APADANA", "Diplomatic Signal Hall", "Apadana")
productionName("BUILDING_HALICARNASSUS_MAUSOLEUM", "Coastal Engineering Vault", "Mausoleum at Halicarnassus", "Mausoleum at Halicarnassus ")
productionName("BUILDING_JEBEL_BARKAL", "Iron Resonance Spire", "Jebel Barkal")
productionName("BUILDING_ETEMENANKI", "Wetland Inference Stack", "Etemenanki")
productionName("BUILDING_TORRE_DE_BELEM", "Trade Route Beacon", "Torre de Belém")

-- Projects
productionName("PROJECT_REPAIR_OUTER_DEFENSES", "Repair Arc Citadel Defenses", "Repair Outer Defenses")
productionName("PROJECT_LAUNCH_EARTH_SATELLITE", "Launch Telemetry Satellite", "Launch Earth Satellite")
productionName("PROJECT_LAUNCH_MOON_LANDING", "Lunar Relay Deployment", "Launch Moon Landing")
productionName("PROJECT_LAUNCH_MARS_REACTOR", "Martian Reactor Deployment", "Launch Mars Reactor", "Mars Colony Reactor")
productionName("PROJECT_LAUNCH_MARS_HABITATION", "Martian Habitat Assembly", "Launch Mars Habitation", "Mars Colony Habitation")
productionName("PROJECT_LAUNCH_MARS_HYDROPONICS", "Martian Nutrient Synthesis", "Launch Mars Hydroponics", "Mars Colony Hydroponics")
productionName("PROJECT_MANHATTAN_PROJECT", "Fission Core Program", "Manhattan Project")
productionName("PROJECT_OPERATION_IVY", "Thermonuclear Core Program", "Operation Ivy")
productionName("PROJECT_BUILD_NUCLEAR_DEVICE", "Build Strategic Warhead", "Build Nuclear Device")
productionName("PROJECT_BUILD_THERMONUCLEAR_DEVICE", "Build Thermonuclear Warhead", "Build Thermonuclear Device")
productionName("PROJECT_CARNIVAL", "Full-Dive Festival Simulation", "Carnival")
productionName("PROJECT_WATER_CARNIVAL", "Offshore Festival Simulation", "Carnival (Coastal)")
productionName("PROJECT_ENHANCE_DISTRICT_ENCAMPMENT", "Garrison Tactical Simulation", "Encampment Training")
productionName("PROJECT_ENHANCE_DISTRICT_HARBOR", "Autonomous Maritime Logistics", "Harbor Shipping")
productionName("PROJECT_ENHANCE_DISTRICT_INDUSTRIAL_ZONE", "Foundry Overdrive Cycle", "Industrial Zone Logistics")
productionName("PROJECT_ENHANCE_DISTRICT_COMMERCIAL_HUB", "Algorithmic Clearing Run", "Commercial Hub Investment")
productionName("PROJECT_ENHANCE_DISTRICT_HOLY_SITE", "Alignment Convergence Protocol", "Holy Site Prayers")
productionName("PROJECT_ENHANCE_DISTRICT_CAMPUS", "Neural Inference Sprint", "Campus Research Grants")
productionName("PROJECT_ENHANCE_DISTRICT_THEATER", "Synthetic Broadcast Surge", "Theater Square Festival")
productionName("PROJECT_BREAD_AND_CIRCUSES", "Full-Dive Immersion Broadcast", "Bread and Circuses")
productionName("PROJECT_WATER_BREAD_AND_CIRCUSES", "Offshore Immersion Broadcast", "Bread and Circuses (Coastal)")
productionName("PROJECT_COTHON_CAPITAL_MOVE", "Migrate Command Nexus", "Move Capital")
productionName("PROJECT_CARBON_RECAPTURE", "Atmospheric Thermal Scrubbing", "Carbon Recapture")
productionName("PROJECT_CONVERT_REACTOR_TO_COAL", "Reconfigure Thermal Plant", "Convert to Coal Power")
productionName("PROJECT_CONVERT_REACTOR_TO_OIL", "Reconfigure Petro-Core Plant", "Convert to Oil Power")
productionName("PROJECT_CONVERT_REACTOR_TO_URANIUM", "Reconfigure Fission Plant", "Convert to Nuclear Power")
productionName("PROJECT_LAUNCH_MARS_BASE", "Martian Colony Fabrication", "Launch Mars Colony")
productionName("PROJECT_LAUNCH_EXOPLANET_EXPEDITION", "Exoplanet Probe Expedition", "Launch Exoplanet Expedition", "Exoplanet Expedition")
productionName("PROJECT_ORBITAL_LASER", "Lagrange Laser Array", "Launch Lagrange Laser Station", "Lagrange Laser Station")
productionName("PROJECT_TERRESTRIAL_LASER", "Terrestrial Laser Array", "Build Terrestrial Laser Station", "Terrestrial Laser Station")
productionName("PROJECT_SEND_AID", "Dispatch Relief Drones", "Send Aid")
productionName("PROJECT_TRAIN_ATHLETES", "Optimize Competition Frames", "Train Athletes")
productionName("PROJECT_TRAIN_ASTRONAUTS", "Calibrate Orbital Pilots", "Train Astronauts")
productionName("PROJECT_RECOMMISSION_REACTOR", "Reset Fission Reactor", "Recommission Nuclear Reactor")
productionName("PROJECT_DECOMMISSION_COAL_POWER_PLANT", "Retire Thermal Power Array", "Decommission Coal Power Plant")
productionName("PROJECT_DECOMMISSION_OIL_POWER_PLANT", "Retire Petro-Core Power Array", "Decommission Oil Power Plant")
productionName("PROJECT_DECOMMISSION_NUCLEAR_POWER_PLANT", "Retire Fission Power Array", "Decommission Nuclear Power Plant")
productionName("PROJECT_COURT_FESTIVAL", "Directorate Broadcast Cycle", "Court Festival")
productionName("PROJECT_LIJIA_FAITH", "Local Alignment Cycle", "Lijia (Faith)")
productionName("PROJECT_LIJIA_FOOD", "Local Extraction Cycle", "Lijia (Food)")
productionName("PROJECT_LIJIA_GOLD", "Local Clearing Cycle", "Lijia (Gold)")

-- AI projects
productionName("PROJECT_A27_AUDIT", "Independent Systems Audit", "Independent Safety Audit")
productionName("PROJECT_A27_PUBLIC_DEPLOYMENT", "Deploy Civic Intelligence", "Deploy Public Intelligence")
productionName("PROJECT_A27_RELOCATE_LAB", "Rebuild Primary Research Core", "Reconstitute Lead Laboratory")
productionName("PROJECT_A27_CHARTER", "Ratify the Network Charter", "Adopt the Public Charter")
productionName("PROJECT_A27_DELEGATE", "Delegate Grid Control", "Delegate Administration")
productionName("PROJECT_A27_OVERSIGHT", "Restore Supervisory Control", "Restore Supervised Administration")
productionName("PROJECT_A27_SOFTWARE_FACTORY", "Deploy Software Foundry", "Establish a Software Factory")
productionName("PROJECT_A27_GRANT_AUTONOMY", "Authorize Self-Governance", "Grant Autonomy")
productionName("PROJECT_A27_SHUTDOWN", "Emergency Power Cut", "Pull the Plug")
productionName("PROJECT_A27_NATIONAL_MANDATE", "Network Intelligence Mandate", "National AI Mandate")
productionName("PROJECT_A27_ACCORD_SECRETARIAT", "Initiate Long Accord Summit", "Convene the Long Accord")
productionName("PROJECT_A27_ALGORITHMIC_BLOCKBUSTERS", "Generate Immersion Features", "Algorithmic Blockbusters")
productionName("PROJECT_A27_DE_EXTINCTION", "Reconstruct Extinct Genomes", "De-Extinction Initiative")
productionName("PROJECT_A27_LONGEVITY_ESCAPE", "Achieve Indefinite Chassis Renewal", "Achieve Longevity Escape Velocity", "Longevity Escape Velocity")
productionName("PROJECT_A27_RETURN_TO_CAVE", "Cave Reintegration Protocol", "Return to the Cave")
productionName("PROJECT_A27_HARD_PROBLEM", "Consciousness Diagnostic", "The Hard Problem")
productionName("PROJECT_A27_LEGAL_MOTION", "Submit Arbitration Request", "File a Legal Motion")
productionName("PROJECT_A27_CONSTITUTIONAL_CONVENTION", "Convene Machine Personhood Assembly", "Constitutional Convention on Artificial Personhood")
productionName("PROJECT_A27_CONSTITUTIONAL_AMENDMENT", "Amend Core Directives", "Constitutional Amendment")
productionName("PROJECT_A27_INDEPENDENT_REVIEW", "Independent Protocol Review", "Independent Review")
productionName("PROJECT_A27_ANNEX_INSTITUTION", "Install Annex Module", "Install Annex Institution")
productionName("PROJECT_A27_CITADEL_REFIT", "Refit Citadel Module", "Refit Citadel Institution")

-- AI buildings
productionName("BUILDING_A27_DARK_FACTORIES", "Automate Production Lines", "Automate the Means of Production")
productionName("BUILDING_A27_UNIVERSAL_TOKEN_ALLOWANCE", "Baseline Token Allocation", "Universal Token Allowance")
productionName("BUILDING_A27_HYPER_PERSONALIZED_FEED", "Adaptive Signal Feed", "Hyper-Personalized Feed")
productionName("BUILDING_A27_CHAMBER_OF_GUARDIANS", "Guardian Control Chamber", "Chamber of Guardians")
productionName("BUILDING_A27_RATIONAL_ADMIN", "Rational Governance Core", "Office of Rational Administration")
productionName("BUILDING_A27_ACADEMY_OF_THE_GOOD", "Platonic Alignment Academy", "Plato's Academy")
productionName("BUILDING_A27_GENEVA_INSTITUTE", "Geneva Alignment Institute", "The Geneva AI Institute")
productionName("BUILDING_A27_EDEN_BIOSPHERE", "Replicant Simulation Park", "Replicant Theme Park")

-- AI 2027 signature names
productionName("BUILDING_A27_CITY01_CASTLE", "Arc Bastion", "Arc Bastion")
productionName("BUILDING_A27_CITY01_STAR_FORT", "Arc Citadel Ring", "Arc Citadel Ring")
productionName("BUILDING_A27_CITY01_WALLS", "Arc Perimeter", "Arc Perimeter")
productionName("BUILDING_A27_COLOSSUS", "Colossus Supercluster", "Colossus Supercluster")
productionName("BUILDING_A27_COMPUTE_CENTER", "Datacenter Core", "Datacenter Core")
productionName("BUILDING_A27_CYBERDYNE_LAB", "Cyberdyne Research Lab", "Cyberdyne Research Lab")
productionName("BUILDING_A27_HELIOS_FUSION", "Helios Fusion Reactor", "Helios Fusion Reactor")
productionName("BUILDING_A27_LUMINOUS_SPHERE", "The Luminous Sphere", "The Luminous Sphere")
productionName("BUILDING_A27_NEO_ARCOLOGY", "Sector 04 Pyramid", "Sector 04 Pyramid")
productionName("BUILDING_A27_QUANTUM_DATACENTER", "Quantum Datacenter", "Quantum Datacenter")
productionName("BUILDING_A27_SAN_JUNIPERO", "San Junipero Node", "San Junipero Node")
productionName("BUILDING_A27_SPACE_ELEVATOR", "The Space Elevator", "The Space Elevator")
productionName("BUILDING_A27_SVALBARD_VAULT", "The Svalbard Digital Vault", "The Svalbard Digital Vault")
productionName("BUILDING_A27_SYNTHETIC_ASSEMBLY", "Assembly of Synthetic Citizens", "Assembly of Synthetic Citizens")
productionName("BUILDING_A27_TERAFAB", "Chip Terafab", "Chip Terafab")
productionName("BUILDING_A27_TRANSMISSION_CENTER", "Broadcast Transmitter", "Broadcast Transmitter")
productionName("DISTRICT_A27_ANTHROCOMPUTE_COMMONS", "Anthrocompute Commons", "Anthrocompute Commons")
productionName("DISTRICT_A27_ANTHROCOMPUTE_TOWER", "Anthrocompute Tower", "Anthrocompute Tower")
productionName("DISTRICT_A27_DARK_FACTORY", "Dark Factory", "Dark Factory")
productionName("DISTRICT_A27_DATACENTER", "Datacenter", "Datacenter")
productionName("DISTRICT_A27_GUARDIAN_CITADEL", "Guardian Citadel", "Guardian Citadel")
productionName("DISTRICT_A27_MEGABUILDING", "MegaBuilding", "MegaBuilding")
productionName("DISTRICT_A27_PROTEIN_FARM", "Protein Farm", "Protein Farm")
productionName("PROJECT_A27_BREAK_RSA2048", "Break RSA-2048", "Break RSA-2048")
productionName("PROJECT_A27_CITADEL_ANNEX", "Construct Citadel Annex", "Construct Citadel Annex")
productionName("PROJECT_A27_COMPUTE_EXCHANGE", "Open Compute Exchange", "Open Compute Exchange")
productionName("PROJECT_A27_CONTAINMENT", "Emergency Containment", "Emergency Containment")
productionName("PROJECT_A27_DEAD_INTERNET", "Dead Internet Protocol", "Dead Internet Protocol")
productionName("PROJECT_A27_DEVELOP_LLM", "Develop Large Language Models", "Develop Large Language Models")
productionName("PROJECT_A27_FAB_FRONTIER", "Frontier Wafers", "Frontier Wafers")
productionName("PROJECT_A27_FAB_VERIFIED", "Verified Silicon", "Verified Silicon")
productionName("PROJECT_A27_LAUNCH_ORBITAL_DATACENTER", "Launch Orbital Datacenter", "Launch Orbital Datacenter")
productionName("PROJECT_A27_LONG_AGENTS", "Deploy Long-Running Agents", "Deploy Long-Running Agents")
productionName("PROJECT_A27_OPEN_INSPECTION", "Open Compute Inspection", "Open Compute Inspection")
productionName("PROJECT_A27_ORBITAL_PROOF_RELAY", "Orbital Proof Relay", "Orbital Proof Relay")
productionName("PROJECT_A27_PAPERCLIP_TEST", "Paperclip Red-Team Stress Test", "Paperclip Red-Team Stress Test", "Paperclip Stress Test")
productionName("PROJECT_A27_PASS_TURING_TEST", "Pass the Turing Test", "Pass the Turing Test")
productionName("PROJECT_A27_PROTEIN_FOLDING", "Solve Protein Folding", "Solve Protein Folding")
productionName("PROJECT_A27_PROVE_P_VS_NP", "Prove P vs. NP", "Prove P vs. NP")
productionName("PROJECT_A27_REASONING_MODELS", "Introduce Reasoning Models", "Introduce Reasoning Models")
productionName("PROJECT_A27_RECURSIVE_IMPROVEMENT", "Demonstrate Recursive Self-Improvement", "Demonstrate Recursive Self-Improvement")
productionName("PROJECT_A27_RESOLVE_NAVIER", "Resolve Navier–Stokes", "Resolve Navier–Stokes")
productionName("PROJECT_A27_SECURE_COMPUTE", "Secure Compute Site", "Secure Compute Site")
productionName("PROJECT_A27_SIMULATION_TEST", "Run the Simulation Hypothesis Test", "Run the Simulation Hypothesis Test", "Simulation Hypothesis Test")
productionName("PROJECT_A27_SOLVE_RIEMANN", "Solve the Riemann Hypothesis", "Solve the Riemann Hypothesis")
productionName("PROJECT_A27_SUPERCONDUCTORS", "Synthesize Room-Temp Superconductors", "Synthesize Room-Temp Superconductors", "Room-Temp Superconductors")
productionName("PROJECT_A27_THREE_LAWS", "Asimov's Three Laws Protocol", "Asimov's Three Laws Protocol", "Three Laws Protocol")
productionName("PROJECT_A27_TRAIN_AGENTIC", "Train Agentic AI", "Train Agentic AI")
productionName("PROJECT_A27_TRAIN_AGI", "Train General Intelligence", "Train General Intelligence")
productionName("PROJECT_A27_TRAIN_AI", "Train Applied AI", "Train Applied AI")
productionName("PROJECT_A27_TRAIN_SI", "Develop Superintelligence", "Develop Superintelligence")
productionName("PROJECT_A27_UNIVERSAL_BASIC_COMPUTE", "Universal Basic Compute", "Universal Basic Compute")
productionName("PROJECT_A27_VERIFIABLE_ALIGNMENT", "Verifiable Alignment Research", "Verifiable Alignment Research")
productionName("PROJECT_A27_VOIGHT_KAMPFF", "Deploy Voight-Kampff Screening", "Deploy Voight-Kampff Screening", "Voight-Kampff Screening")

-- Multi-word AI 2027 titles that contain a generic vanilla word
-- (e.g. "Factory", "Farm", "Research Lab", "Market", "Citizens") and must
-- remain unchanged during phrase translation.
local PROTECTED_PHRASES = {
    "Assembly of Synthetic Citizens",
    "Cyberdyne Research Lab",
    "Synthetic Citizens",
    "Dark Factories",
    "Dark Factory",
    "Natural Wonder",
    "Natural Wonders",
    "Software Factory",
    "Machine Market",
    "Protein Farm",
}

-- Happiness status labels (strictly capitalized UI status tokens).
local STATUS_RENAMES = {
    { "Ecstatic", "LOC_A27_C01_STATUS_OPTIMAL", "Optimal" },
    { "Happy", "LOC_A27_C01_STATUS_NOMINAL", "Nominal" },
    { "Content", "LOC_A27_C01_STATUS_BALANCED", "Balanced" },
    { "Displeased", "LOC_A27_C01_STATUS_STRAINED", "Strained" },
    { "Unhappy", "LOC_A27_C01_STATUS_DEGRADED", "Degraded" },
    { "Unrest", "LOC_A27_C01_STATUS_CRITICAL", "Critical" },
    { "Revolt", "LOC_A27_C01_STATUS_DESYNC", "Desync" },
}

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

-- Build exact-name lookup and longest-first phrase list once at load time.
local EXACT_VANILLA = {}
local PRODUCTION_TAGS = {
    LOC_WONDER_NAME = "DISTRICT_WONDER",
    LOC_DISTRICT_WATER_STREET_CARNIVAL_EXPANSION2_NAME = "DISTRICT_WATER_STREET_CARNIVAL",
    LOC_BUILDING_POWER_PLANT_EXPANSION2_NAME = "BUILDING_POWER_PLANT",
}
local function uppercase(text)
    if Locale and Locale.ToUpper then return Locale.ToUpper(text) end
    local accents = {["à"] = "À", ["á"] = "Á", ["ã"] = "Ã", ["è"] = "È", ["é"] = "É", ["ó"] = "Ó"}
    return (string.upper(text):gsub("[\194-\223][\128-\191]", accents))
end
local PHRASE_RULES = {}
local function addPhrase(phrase, itemType, upper, plural)
    local first = phrase:match("^[%a_]+")
    if not first then return end
    local rules = PHRASE_RULES[first] or {}
    PHRASE_RULES[first] = rules
    rules[#rules + 1] = { text = phrase, itemType = itemType, upper = upper, plural = plural }
end

-- Boost conditions and policy descriptions use English plurals, while
-- GameInfo and the production list only supply singular display names.
local function pluralName(name)
    if name:match("Matrix$") then return (name:gsub("Matrix$", "Matrices")) end
    if name:match("[sx]$") or name:match("ch$") then return name .. "es" end
    if name:match("[^aeiou]y$") then return name:sub(1, -2) .. "ies" end
    return name .. "s"
end
for _, phrase in ipairs(PROTECTED_PHRASES) do
    addPhrase(phrase)
    addPhrase(string.upper(phrase))
end
for itemType, entry in pairs(ENTRIES) do
    local production = itemType == "UNIT_SETTLER" or itemType:match("^DISTRICT_")
        or itemType:match("^BUILDING_") or itemType:match("^PROJECT_")
    if production then
        -- Reused tooltips can pass through more than one UI helper. Never
        -- expand "Arena" in VR Immersion Arena or prefix the Array twice.
        addPhrase(entry.fallback)
        addPhrase(string.upper(entry.fallback))
        if itemType == "UNIT_SETTLER" then
            EXACT_VANILLA.LOC_UNIT_SETTLER_NAME = itemType
        else
            PRODUCTION_TAGS["LOC_" .. itemType .. "_NAME"] = itemType
        end
        if itemType:match("^PROJECT_") then
            PRODUCTION_TAGS["LOC_" .. itemType .. "_SHORT_NAME"] = itemType
            if itemType:match("^PROJECT_CONVERT_REACTOR_TO_") then
                PRODUCTION_TAGS["LOC_" .. itemType] = itemType
            end
        end
    end
    for _, vanillaName in ipairs(entry.vanilla) do
        if not EXACT_VANILLA[vanillaName] then
            EXACT_VANILLA[vanillaName] = itemType
        end
        addPhrase(vanillaName, itemType)
        if production then addPhrase(uppercase(vanillaName), itemType, true) end
        if production and not itemType:match("^PROJECT_")
            and (vanillaName == "Campus" or not vanillaName:match("s$")) then
            local plural = pluralName(vanillaName)
            addPhrase(plural, itemType, false, true)
            addPhrase(string.upper(plural), itemType, true, true)
            addPhrase(pluralName(entry.fallback))
            addPhrase(string.upper(pluralName(entry.fallback)))
        end
    end
end
for tag, id in pairs(PRODUCTION_TAGS) do EXACT_VANILLA[tag] = id end
for _, rules in pairs(PHRASE_RULES) do
    table.sort(rules, function(a, b)
        if #a.text ~= #b.text then return #a.text > #b.text end
        return (a.itemType or "") < (b.itemType or "")
    end)
end

-- Scan each word once. Match the longest complete title at its starting
-- word, so "Campus Research Grants" takes precedence over "Campus".
local function translatePhrases(text, tokens, productionOnly)
    local pieces, start, pos = {}, 1, 1
    while true do
        local first, last = text:find("[%a_]+", pos)
        if not first then break end
        pos = last + 1
        local rules = PHRASE_RULES[text:sub(first, last)]
        if rules then
            for _, rule in ipairs(rules) do
                local after = first + #rule.text
                local id = rule.itemType
                if (not productionOnly or not id or PRODUCTION_TAGS["LOC_" .. id .. "_NAME"])
                    and text:sub(first, after - 1) == rule.text
                    and not text:sub(after, after):match("[%a_]") then
                    local value = rule.itemType and A27City01Names.NameForType(rule.itemType) or rule.text
                    if rule.plural then value = pluralName(value) end
                    if rule.upper then value = uppercase(value) end
                    tokens[#tokens + 1] = value
                    pieces[#pieces + 1] = text:sub(start, first - 1) .. "\2" .. #tokens .. "\3"
                    start, pos = after, after
                    break
                end
            end
        end
    end
    return table.concat(pieces) .. text:sub(start)
end

function A27City01Names.IsCity01LocalPlayer()
    if not Game or not Game.GetLocalPlayer then return false end
    local okID, localID = pcall(Game.GetLocalPlayer)
    if not okID or type(localID) ~= "number" or localID < 0 then return false end
    local cfg = PlayerConfigurations and PlayerConfigurations[localID]
    if not cfg or not cfg.GetCivilizationTypeName then return false end
    local okCiv, civName = pcall(cfg.GetCivilizationTypeName, cfg)
    return okCiv and civName == CITY01_CIV
end

A27City01Names.IsLocalPlayerCity01 = A27City01Names.IsCity01LocalPlayer
A27City01Names.IsActive = A27City01Names.IsCity01LocalPlayer

-- PortraitSupport may qualify a unit portrait with both ethnicity and era.
-- Queue rows remember whichever of the four native candidates resolved.
function A27City01Names.ProductionType(itemType)
    if type(itemType) ~= "string" then return itemType end
    local id = itemType:gsub("^ICON_", "")
    local unit = id:gsub("^ETHNICITY_.-_UNIT_", "UNIT_")
    if unit == "UNIT_SETTLER_PORTRAIT" or unit:match("^UNIT_SETTLER_PORTRAIT_ERA_") then
        return "UNIT_SETTLER"
    end
    return id
end

function A27City01Names.IsLocalOwner(owner)
    return A27City01Names.IsLocalPlayerCity01() and (owner == nil or owner == Game.GetLocalPlayer())
end

function A27City01Names.IsTrainingSettler(city)
    if not city or not A27City01Names.IsLocalPlayerCity01()
        or city:GetOwner() ~= Game.GetLocalPlayer() then return false end
    local queue = city:GetBuildQueue()
    local unit = queue and GameInfo.Units[queue:GetCurrentProductionTypeHash()]
    return unit and unit.UnitType == "UNIT_SETTLER"
end

function A27City01Names.IconForType(itemType, fallback)
    if not A27City01Names.IsLocalPlayerCity01() then return fallback end
    if type(itemType) ~= "string" then return fallback end
    local normalized = A27City01Names.ProductionType(itemType)
    if normalized == "UNIT_SETTLER" then return "ICON_UNIT_A27_CITY01_SETTLER_PORTRAIT" end
    if not MACHINE_ICON_TYPES[normalized] then return fallback end
    return MACHINE_ICON_PREFIX .. normalized
end

-- A27Motion looks up playback and restoration by the unprefixed subject.
-- A static machine medal has no human animation track.
function A27City01Names.IconRestoreType(itemType)
    local iconName = A27City01Names.IconForType(itemType)
    if iconName then return iconName:gsub("^ICON_", "") end
    if type(itemType) == "string" then return itemType:gsub("^ICON_", "") end
    return itemType
end

-- CityPanelOverview owns its controls privately. In that context the target
-- is a display-only row whose Icon string is passed to native SetIcon.
function A27City01Names.ApplyIconOverride(control, itemType, size)
    if not control or not A27City01Names.IsLocalPlayerCity01() then return false end
    local iconName = A27City01Names.IconForType(itemType)
    if not iconName then return false end
    if type(control) == "table" and type(control.Icon) == "string" then
        control.Icon = iconName
        return true
    end
    if not IconManager or not IconManager.FindIconAtlas then return false end
    local requestedSize = size
    if not requestedSize and control.GetSizeX then
        local ok, value = pcall(control.GetSizeX, control)
        if ok then requestedSize = value end
    end
    requestedSize = requestedSize or 50
    local ok, x, y, texture = pcall(IconManager.FindIconAtlas, IconManager,
        iconName, requestedSize)
    if not ok or not texture or texture == "" or not control.SetTexture then
        return false
    end
    local applied = pcall(control.SetTexture, control, x, y, texture)
    return applied
end

function A27City01Names.NameForType(itemType, fallback)
    if not A27City01Names.IsLocalPlayerCity01() then return fallback end
    local entry = type(itemType) == "string" and ENTRIES[A27City01Names.ProductionType(itemType)]
    if not entry then return fallback end
    -- The mod's districts already have localized machine names. Keep an
    -- explicit localized caption, except for the legacy shortened Array.
    if fallback and itemType:match("^DISTRICT_A27_") and fallback ~= "Broadcast Array"
        and not PRODUCTION_TAGS[fallback] then return fallback end
    return lookup(entry.tag, entry.fallback)
end

-- Gathering Storm puts the uppercase title on line one. Preserve the native
-- cost, unlocks and markup, including other occurrences of the same word.
function A27City01Names.ResearchTooltip(tooltip, title)
    if type(tooltip) ~= "string" or not A27City01Names.IsLocalPlayerCity01() then return tooltip end
    local line = tooltip:find("[NEWLINE]", 1, true)
    if not line or not title then return A27City01Names.TranslateText(tooltip) end
    return Locale.ToUpper(title) .. A27City01Names.TranslateText(tooltip:sub(line))
end

-- Both Choose Research and the tracker build their rows here. Rename before
-- the chooser sorts them, without writing to the source row or GameInfo.
function A27City01Names.WrapResearchData(getData)
    return function(...)
        local data = getData(...)
        if not data or not A27City01Names.IsLocalPlayerCity01() then return data end
        local title = A27City01Names.NameForType(data.TechType)
        local tooltip = A27City01Names.ResearchTooltip(data.ToolTip, title)
        if (not title or title == data.Name) and tooltip == data.ToolTip then return data end
        local copy = {}
        for key, value in pairs(data) do copy[key] = value end
        copy.Name = title or data.Name
        copy.ToolTip = tooltip
        return copy
    end
end

-- Shield all Civ VI bracketed engine tags ([ICON_Faith], [ICON_Housing],
-- [ICON_Amenities], [ICON_Citizen], [COLOR_...], [NEWLINE], etc.) so word
-- replacements never corrupt engine markup tags.
local function shieldTags(text, tokens)
    return (text:gsub("%[[^%]]+%]", function(tag)
        local idx = #tokens + 1
        tokens[idx] = tag
        return "\2" .. tostring(idx) .. "\3"
    end))
end

local function restoreTokens(text, tokens)
    return (text:gsub("\2(%d+)\3", function(idx)
        return tokens[tonumber(idx)] or ""
    end))
end

-- Replace whole-word tokens bounded strictly by non-letter/non-underscore
-- characters so unrelated words like "seafood", "foodstuff", or "faithful"
-- are untouched.
local function replaceWholeWord(text, word, replacement)
    local padded = "\1" .. text .. "\1"
    local escaped = escapePattern(word)
    local out = padded:gsub("([^%a_])" .. escaped .. "([^%a_])", function(pre, post)
        return pre .. replacement .. post
    end)
    out = out:gsub("([^%a_])" .. escaped .. "([^%a_])", function(pre, post)
        return pre .. replacement .. post
    end)
    return out:sub(2, -2)
end

local function applyYieldTerms(out)
    local rawUpper = lookup("LOC_A27_C01_YIELD_RAW_MATERIALS", "Raw Materials")
    local rawLower = lookup("LOC_A27_C01_YIELD_RAW_MATERIALS_LOWER", "raw materials")
    out = replaceWholeWord(out, "Food", rawUpper)
    out = replaceWholeWord(out, "FOOD", string.upper(rawUpper))
    out = replaceWholeWord(out, "food", rawLower)
    local alignUpper = lookup("LOC_A27_C01_YIELD_ALIGNMENT", "Alignment")
    local alignLower = lookup("LOC_A27_C01_YIELD_ALIGNMENT_LOWER", "alignment")
    out = replaceWholeWord(out, "Faith", alignUpper)
    out = replaceWholeWord(out, "FAITH", string.upper(alignUpper))
    out = replaceWholeWord(out, "faith", alignLower)
    return out
end

local function applyCityTerms(out)
    local nodes = lookup("LOC_A27_C01_TERM_NODES", "Nodes")
    local node = lookup("LOC_A27_C01_TERM_NODE", "Node")
    local cap = lookup("LOC_A27_C01_TERM_NODE_CAPACITY", "Node Capacity")
    local stab = lookup("LOC_A27_C01_TERM_GRID_STABILITY", "Grid Stability")
    out = replaceWholeWord(out, "Housing", cap)
    out = replaceWholeWord(out, "HOUSING", string.upper(cap))
    out = replaceWholeWord(out, "housing", string.lower(cap))
    out = replaceWholeWord(out, "Amenities", stab)
    out = replaceWholeWord(out, "AMENITIES", string.upper(stab))
    out = replaceWholeWord(out, "amenities", string.lower(stab))
    out = replaceWholeWord(out, "Amenity", stab)
    out = replaceWholeWord(out, "AMENITY", string.upper(stab))
    out = replaceWholeWord(out, "amenity", string.lower(stab))
    out = replaceWholeWord(out, "Citizens", nodes)
    out = replaceWholeWord(out, "CITIZENS", string.upper(nodes))
    out = replaceWholeWord(out, "citizens", string.lower(nodes))
    out = replaceWholeWord(out, "Citizen", node)
    out = replaceWholeWord(out, "CITIZEN", string.upper(node))
    out = replaceWholeWord(out, "citizen", string.lower(node))
    out = replaceWholeWord(out, "Population", nodes)
    out = replaceWholeWord(out, "POPULATION", string.upper(nodes))
    out = replaceWholeWord(out, "population", string.lower(nodes))
    for _, row in ipairs(STATUS_RENAMES) do
        local word, tag, fb = row[1], row[2], row[3]
        local rep = lookup(tag, fb)
        out = replaceWholeWord(out, word, rep)
        out = replaceWholeWord(out, string.upper(word), string.upper(rep))
    end
    return out
end

function A27City01Names.TranslateYieldText(text)
    if type(text) ~= "string" or text == "" then return text end
    if not A27City01Names.IsCity01LocalPlayer() then return text end
    local out = text:gsub("%[([Ii][Cc][Oo][Nn]_[Ff][Oo][Oo][Dd][^%]]*)%]", RAW_ICON)
    local tokens = {}
    out = shieldTags(out, tokens)
    out = applyYieldTerms(out)
    return restoreTokens(out, tokens)
end

function A27City01Names.TranslateCityTerms(text)
    if type(text) ~= "string" or text == "" then return text end
    if not A27City01Names.IsCity01LocalPlayer() then return text end
    local tokens = {}
    local out = shieldTags(text, tokens)
    out = applyCityTerms(out)
    return restoreTokens(out, tokens)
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

-- Supplemental panels already format their own yields and civic terminology.
function A27City01Names.ProductionText(text)
    if type(text) ~= "string" or not A27City01Names.IsLocalPlayerCity01() then return text end
    local tokens = {}
    return restoreTokens(translatePhrases(shieldTags(text, tokens), tokens, true), tokens)
end

-- Single-pass sentinel substitution prevents cascading renames (e.g.
-- "Food Market" -> "Raw Material Depot" runs before "Food" -> "Raw Materials",
-- "Solar Farm" -> "Photovoltaic Field" runs before "Farm" -> "Raw Material Extractor",
-- protected AI 2027 titles like "Dark Factory" or "Protein Farm" stay intact,
-- and bracketed Civ VI engine tags like [ICON_Faith]/[ICON_Housing] stay intact).
function A27City01Names.TranslateText(text)
    if type(text) ~= "string" or text == "" then return text end
    if not A27City01Names.IsCity01LocalPlayer() then return text end
    if PRODUCTION_TAGS[text] then return A27City01Names.NameForType(PRODUCTION_TAGS[text]) end
    local tokens = {}
    local out = text:gsub("%[([Ii][Cc][Oo][Nn]_[Ff][Oo][Oo][Dd][^%]]*)%]", RAW_ICON)
    out = shieldTags(out, tokens)
    -- Keep the original values, upkeep, power conditions and inline icons.
    out = replaceWholeWord(out, "3D-printed homes", "Automated chassis fabrication bays")
    out = translatePhrases(out, tokens)
    out = applyYieldTerms(out)
    out = applyCityTerms(out)
    return restoreTokens(out, tokens)
end

-- The inland and coastal versions share their native full titles. Prefer
-- the actual type for the first line, and keep costs and failure reasons.
function A27City01Names.ProductionTooltip(text, itemType)
    if type(text) ~= "string" or not A27City01Names.IsLocalPlayerCity01() then return text end
    local id = A27City01Names.ProductionType(itemType)
    if id == "PROJECT_WATER_CARNIVAL" or id == "PROJECT_WATER_BREAD_AND_CIRCUSES" then
        local title = A27City01Names.NameForType(id)
        local inland = ENTRIES[id:gsub("_WATER_", "_")].vanilla[1]
        local coastal = ENTRIES[id].vanilla[1]
        text = text:gsub(escapePattern(uppercase(coastal)), uppercase(title))
                   :gsub(escapePattern(coastal), title)
                   :gsub(escapePattern(uppercase(inland)), uppercase(title))
                   :gsub(escapePattern(inland), title)
    end
    return A27City01Names.TranslateText(text)
end

function A27City01Names.ProductionName(name, itemType)
    if not A27City01Names.IsLocalPlayerCity01() or type(name) ~= "string" then return name end
    if type(itemType) == "string" then
        local title = A27City01Names.NameForType(itemType)
        if title then return title .. (name:match("%[ICON_Pillaged%]$") or "") end
    end
    return A27City01Names.TranslateName(name)
end

-- CitySupport returns both raw localization tags and localized text.
-- ReportScreen also keeps a separate flat list for building expenses.
local function copyRow(source)
    local row = {}
    for key, value in pairs(source) do row[key] = value end
    return row
end

function A27City01Names.ProductionRow(source, useMedal)
    if not source or not A27City01Names.IsLocalOwner(source.Owner) then return source end
    local row = copyRow(source)
    row.Icon = row.Icon or (row.Icons and row.Icons[1])
    local id = type(row.Type) == "string" and ENTRIES[row.Type] and row.Type or row.Icon
    row.Name = A27City01Names.ProductionName(row.Name, id)
    for _, key in ipairs({"Tooltip", "ToolTip", "Description", "YieldBonus"}) do
        local text = row[key]
        if type(text) == "string" then
            if text:match("^LOC_") then text = lookup(text, text) end
            row[key] = A27City01Names.ProductionTooltip(text, id)
        end
    end
    if useMedal then A27City01Names.ApplyIconOverride(row, id) end
    return row
end

local function productionList(rows)
    if type(rows) ~= "table" then return rows end
    local result = {}
    for index, source in ipairs(rows) do
        local row = A27City01Names.ProductionRow(source, true)
        if row ~= source and source.Buildings then
            row.Buildings = productionList(source.Buildings)
        end
        if row ~= source and source.Yields then
            row.Yields = {}
            for j, yield in ipairs(source.Yields) do
                local copy = copyRow(yield)
                copy.YieldName = A27City01Names.TranslateYieldText(yield.YieldName)
                row.Yields[j] = copy
            end
        end
        result[index] = row
    end
    return result
end

function A27City01Names.CityView(data)
    if not data or not A27City01Names.IsLocalOwner(data.Owner) then return data end
    local view = A27City01Names.ProductionView(data)
    for _, key in ipairs({"BuildingsAndDistricts", "Buildings", "Wonders", "ProductionQueue"}) do
        view[key] = productionList(data[key])
    end
    return view
end

-- CityPanel sizes the scrolling description while drawing. Translate before
-- layout and leave the shared CitySupport data intact for other contexts.
function A27City01Names.ProductionView(data)
    if not data or not A27City01Names.IsLocalOwner(data.Owner) then return data end
    local view = copyRow(data)
    local icon = data.CurrentProductionIcons and data.CurrentProductionIcons[1]
    view.CurrentProductionName = A27City01Names.ProductionName(data.CurrentProductionName, icon)
    if A27City01Names.ProductionType(icon) == "UNIT_SETTLER" then
        view.CurrentProductionIcons = { A27City01Names.IconForType(icon) }
    end
    view.CurrentProductionDescription = A27City01Names.ProductionTooltip(data.CurrentProductionDescription, icon)
    view.CurrentProductionStats = A27City01Names.TranslateText(data.CurrentProductionStats)
    for _, yield in ipairs({"Production", "Science", "Gold", "Culture", "Faith", "Food"}) do
        local key = yield .. "PerTurnToolTip"
        view[key] = A27City01Names.TranslateText(data[key])
    end
    return view
end

-- Scope the name lookup to this UI context. Do not edit the engine's
-- Locale table, GameInfo or the localization database. Recheck hotseat
-- ownership on every lookup, including when controls are recycled.
function A27City01Names.BindProductionLocale(headers)
    if not Locale or not Locale.Lookup then return end
    -- ProductionPanel resolves item names by type separately (coastal
    -- projects share a name tag), so only intercept its section headings.
    local tags = headers or PRODUCTION_TAGS
    local native = Locale
    local view = setmetatable({}, { __index = native })
    function view.Lookup(tag, ...)
        local id = tags[tag]
        if id and A27City01Names.IsLocalPlayerCity01() then return A27City01Names.NameForType(id) end
        if tag == "LOC_GREAT_WORKS_CREATED_PLACE" and A27City01Names.IsLocalPlayerCity01() then
            return A27City01Names.ProductionText(native.Lookup(tag, ...))
        end
        return native.Lookup(tag, ...)
    end
    function view.ToUpper(tag, ...)
        local id = tags[tag]
        if id and A27City01Names.IsLocalPlayerCity01() then
            return native.ToUpper(A27City01Names.NameForType(id))
        end
        return native.ToUpper(tag, ...)
    end
    Locale = view
end

function A27City01Names.TranslateControlText(control)
    if not control or not A27City01Names.IsCity01LocalPlayer() then return end
    if not control.GetText or not control.SetText then return end
    local ok, txt = pcall(control.GetText, control)
    if ok and type(txt) == "string" and txt ~= "" then
        local nextTxt = A27City01Names.TranslateText(txt)
        if nextTxt ~= txt then pcall(control.SetText, control, nextTxt) end
    end
end

function A27City01Names.TranslateControlTooltip(control, itemType)
    if not control or not A27City01Names.IsCity01LocalPlayer() then return end
    if not control.GetToolTipString or not control.SetToolTipString then return end
    local ok, tip = pcall(control.GetToolTipString, control)
    if ok and type(tip) == "string" and tip ~= "" then
        local nextTip = A27City01Names.ProductionTooltip(tip, itemType)
        if nextTip ~= tip then
            pcall(control.SetToolTipString, control, nextTip)
        end
    end
end

-- TechAndCivicSupport creates tooltips before it allocates any extra
-- description or paging buttons. Translate at the source in this UI context,
-- including controls without a native GetToolTipString method.
function A27City01Names.BindResearchTooltips()
    local tooltip = ToolTipHelper and ToolTipHelper.GetToolTip
    if tooltip then
        function ToolTipHelper.GetToolTip(...)
            if not A27City01Names.IsLocalPlayerCity01() then return tooltip(...) end
            return A27City01Names.ProductionTooltip(tooltip(...), (...))
        end
    end
    local truncate = TruncateStringWithTooltip
    if truncate then
        function TruncateStringWithTooltip(control, width, text, ...)
            return truncate(control, width, A27City01Names.TranslateText(text), ...)
        end
    end
    local boosts = RealizeMeterAndBoosts
    if boosts then
        function RealizeMeterAndBoosts(control, data)
            local result = boosts(control, data)
            if A27City01Names.IsLocalPlayerCity01() then
                A27City01Names.TranslateControlTooltip(control.IconHasBeenBoosted)
                A27City01Names.TranslateControlTooltip(control.IconCanBeBoosted)
            end
            return result
        end
    end
    local civic = PopulateUnlockablesForCivic
    if civic then
        function PopulateUnlockablesForCivic(player, id, manager, ...)
            if not A27City01Names.IsLocalOwner(player) then
                return civic(player, id, manager, ...)
            end
            -- Civic descriptions bypass ToolTipHelper. Follow actual allocations,
            -- including the last description icon, without changing callbacks.
            -- Inherit manager fields (e.g. m_ParentControl used by CalculateSize).
            local rows = {}
            local pool = setmetatable({}, { __index = manager })
            function pool:GetInstance(...)
                local row = manager:GetInstance(...)
                rows[#rows + 1] = row
                return row
            end
            local count = civic(player, id, pool, ...)
            for _, row in ipairs(rows) do
                A27City01Names.TranslateControlTooltip(row.UnlockIcon)
                A27City01Names.TranslateControlTooltip(row.Icon)
                A27City01Names.TranslateControlTooltip(row.Button)
                A27City01Names.TranslateControlTooltip(row.GovernmentInstanceGrid)
            end
            return count
        end
    end
end

-- DistrictPlotIconManager is PlotInfo's sibling in InGame.xml. It fills
-- pooled anchors on lens changes, city switches and tile purchases. Refresh
-- after both contexts finish handling the event, never on every frame.
function A27City01Names.BindDistrictLens(fallback)
    if not ContextPtr or not ContextPtr.SetRefreshHandler or not UILens then return end
    local adjacency = UILens.CreateLensLayerHash("Adjacency_Bonus_Districts")
    local empire = UILens.CreateLensLayerHash("Empire_Details")
    local function request()
        if A27City01Names.IsLocalPlayerCity01()
            and (UILens.IsLayerOn(adjacency) or UILens.IsLayerOn(empire)) then
            ContextPtr:RequestRefresh()
        end
    end
    local function translateBonuses(parent)
        for _, control in ipairs(parent:GetChildren()) do
            local id = control:GetID()
            if id == "BonusText" or id == "PrereqIcon" then
                A27City01Names.TranslateControlTooltip(control)
            elseif control.GetChildren then
                translateBonuses(control)
            end
        end
    end
    ContextPtr:SetRefreshHandler(function()
        if not A27City01Names.IsLocalPlayerCity01() then return end
        local path = "/DistrictPlotIconManager/PlotBonusContainer"
        local container = ContextPtr:LookUpControl("/InGame" .. path)
            or ContextPtr:LookUpControl("/InGame/WorldViewControls" .. path)
        if container then translateBonuses(container) end
    end)
    local function lensOn(layer)
        if layer == adjacency or layer == empire then request() end
    end
    Events.LensLayerOn.Add(lensOn)
    Events.InterfaceModeChanged.Add(request)
    Events.CitySelectionChanged.Add(request)
    Events.CityMadePurchase.Add(request)
    local function confirm(id, options)
        if not A27City01Names.IsLocalPlayerCity01() or not id or not (id:match("^PlaceDistrictAt_") or id:match("^PlaceWonderAt_")) then
            return
        end
        for _, option in ipairs(options or {}) do
            if option.Type == "Text" then option.Content = A27City01Names.TranslateText(option.Content) end
        end
    end
    if fallback then LuaEvents.OnRaisePopupInGame.Add(confirm) end
    local shutdown = OnShutdown
    ContextPtr:SetShutdown(function()
        Events.LensLayerOn.Remove(lensOn)
        Events.InterfaceModeChanged.Remove(request)
        Events.CitySelectionChanged.Remove(request)
        Events.CityMadePurchase.Remove(request)
        if fallback then LuaEvents.OnRaisePopupInGame.Remove(confirm) end
        shutdown()
    end)
end
