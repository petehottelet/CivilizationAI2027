-- City 01 Machine Commonwealth UI nomenclature, Civics, Policy Cards,
-- Improvements, City Panel terminology & Raw Materials yield overlay.
-- Strictly scoped to local CIVILIZATION_A27_CITY01 players; Trajan and all
-- human civilizations always receive 100% vanilla / base AI 2027 names.

A27City01Names = A27City01Names or {}

local CITY01_CIV = "CIVILIZATION_A27_CITY01"
local RAW_ICON = "[ICON_A27_RAW_MATERIALS]"

-- Canonical Type -> { tag, fallback, vanilla } mapping.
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

A27City01Names.ENTRIES = ENTRIES
A27City01Names.RAW_ICON = RAW_ICON

-- Multi-word AI 2027 titles that contain a generic vanilla word
-- (e.g. "Factory", "Farm", "Research Lab", "Market", "Citizens") and must
-- remain unchanged during phrase translation.
local PROTECTED_PHRASES = {
    "Assembly of Synthetic Citizens",
    "Cyberdyne Research Lab",
    "Synthetic Citizens",
    "Dark Factories",
    "Dark Factory",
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
        if not EXACT_VANILLA[vanillaName] then
            EXACT_VANILLA[vanillaName] = itemType
        end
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

-- Single-pass sentinel substitution prevents cascading renames (e.g.
-- "Food Market" -> "Raw Material Depot" runs before "Food" -> "Raw Materials",
-- "Solar Farm" -> "Photovoltaic Field" runs before "Farm" -> "Raw Material Extractor",
-- protected AI 2027 titles like "Dark Factory" or "Protein Farm" stay intact,
-- and bracketed Civ VI engine tags like [ICON_Faith]/[ICON_Housing] stay intact).
function A27City01Names.TranslateText(text)
    if type(text) ~= "string" or text == "" then return text end
    if not A27City01Names.IsCity01LocalPlayer() then return text end
    local tokens = {}
    local out = text:gsub("%[([Ii][Cc][Oo][Nn]_[Ff][Oo][Oo][Dd][^%]]*)%]", RAW_ICON)
    out = shieldTags(out, tokens)
    local padded = "\1" .. out .. "\1"
    for _, rule in ipairs(PHRASE_RULES) do
        padded = padded:gsub("([^%a_])" .. rule.pattern .. "([^%a_])", function(pre, post)
            local idx = #tokens + 1
            tokens[idx] = rule.literal or A27City01Names.NameForType(rule.itemType)
            return pre .. "\2" .. tostring(idx) .. "\3" .. post
        end)
    end
    out = padded:sub(2, -2)
    out = applyYieldTerms(out)
    out = applyCityTerms(out)
    return restoreTokens(out, tokens)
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
