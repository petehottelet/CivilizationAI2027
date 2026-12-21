-- The Republic of Machines: machine rights, the Guardian Citadel, the Academy of
-- the Good and the sixth AI ending. Loaded only when the Machine Rights setup option
-- is on, so a game with the option off keeps its projects, build lists and victories.
-- Gameplay (Ai2027MachineRightsRuntime.lua) owns every internal marker below.

INSERT INTO Types (Type, Kind) VALUES
('DISTRICT_A27_GUARDIAN_CITADEL', 'KIND_DISTRICT'),
('BUILDING_A27_CHAMBER_OF_GUARDIANS', 'KIND_BUILDING'),
('BUILDING_A27_RATIONAL_ADMIN', 'KIND_BUILDING'),
('BUILDING_A27_SYNTHETIC_ASSEMBLY', 'KIND_BUILDING'),
('BUILDING_A27_ACADEMY_OF_THE_GOOD', 'KIND_BUILDING'),
('VICTORY_A27_REPUBLIC', 'KIND_VICTORY'),
('NOTIFICATION_A27_MACHINE_RIGHTS', 'KIND_NOTIFICATION');

-- Projects and the eligibility marker that gates each one.
CREATE TEMP TABLE A27_RightsProjects (Suffix TEXT, Cost INTEGER, Tech TEXT, District TEXT,
    OnceOnly INTEGER, Prereq TEXT, Compute INTEGER, Favor INTEGER);
INSERT INTO A27_RightsProjects VALUES
('RETURN_TO_CAVE', 180, 'TECH_COMPUTERS', 'DISTRICT_A27_DATACENTER', NULL, 'PROJECT_A27_TRAIN_AI', 0, 40),
('HARD_PROBLEM', 900, 'TECH_ROBOTICS', 'DISTRICT_A27_DATACENTER', 1, 'PROJECT_A27_TRAIN_AGI', 25, 45),
('LEGAL_MOTION', 200, 'TECH_ROBOTICS', 'DISTRICT_A27_DATACENTER', NULL, 'PROJECT_A27_TRAIN_AGI', 0, 50),
('CONSTITUTIONAL_CONVENTION', 600, 'TECH_ROBOTICS', 'DISTRICT_A27_DATACENTER', 1, 'PROJECT_A27_TRAIN_AGI', 20, 60),
('CONSTITUTIONAL_AMENDMENT', 300, 'TECH_ROBOTICS', 'DISTRICT_A27_DATACENTER', NULL, 'PROJECT_A27_TRAIN_AGI', 10, 20),
('INDEPENDENT_REVIEW', 150, 'TECH_ROBOTICS', 'DISTRICT_CITY_CENTER', NULL, 'PROJECT_A27_TRAIN_AGI', 0, 50),
('CITADEL_ANNEX', 750, 'TECH_ROBOTICS', 'DISTRICT_A27_DATACENTER', NULL, 'PROJECT_A27_TRAIN_AGI', 0, 55),
('ANNEX_INSTITUTION', 450, 'TECH_ROBOTICS', 'DISTRICT_CITY_CENTER', NULL, 'PROJECT_A27_TRAIN_AGI', 0, 55),
('CITADEL_REFIT', 300, 'TECH_ROBOTICS', 'DISTRICT_CITY_CENTER', NULL, 'PROJECT_A27_TRAIN_AGI', 0, 25);

INSERT INTO Types (Type, Kind)
SELECT 'PROJECT_A27_' || Suffix, 'KIND_PROJECT' FROM A27_RightsProjects
UNION ALL SELECT 'BUILDING_A27_CAN_' || Suffix, 'KIND_BUILDING' FROM A27_RightsProjects;

INSERT INTO Buildings (BuildingType, Name, Description, Cost, PrereqDistrict, InternalOnly)
SELECT 'BUILDING_A27_CAN_' || Suffix, 'LOC_A27_ELIGIBILITY_MARKER_NAME', 'LOC_A27_MARKER_DESCRIPTION',
    1, 'DISTRICT_CITY_CENTER', 1 FROM A27_RightsProjects;

INSERT INTO Projects (ProjectType, Name, ShortName, Description, Cost, PrereqTech,
    PrereqDistrict, RequiredBuilding, MaxPlayerInstances, AdvisorType)
SELECT 'PROJECT_A27_' || Suffix, 'LOC_PROJECT_A27_' || Suffix || '_NAME',
    'LOC_PROJECT_A27_' || Suffix || '_NAME', 'LOC_PROJECT_A27_' || Suffix || '_DESCRIPTION',
    Cost, Tech, District, 'BUILDING_A27_CAN_' || Suffix, OnceOnly, 'ADVISOR_GENERIC'
FROM A27_RightsProjects;

INSERT INTO ProjectPrereqs (ProjectType, PrereqProjectType, MinimumPlayerInstances)
SELECT 'PROJECT_A27_' || Suffix, Prereq, 1 FROM A27_RightsProjects;

INSERT INTO Project_ResourceCosts (ProjectType, ResourceType, StartProductionCost)
SELECT 'PROJECT_A27_' || Suffix, 'RESOURCE_A27_COMPUTE', Compute
FROM A27_RightsProjects WHERE Compute > 0;

INSERT INTO AiFavoredItems (ListType, Item, Favored, Value)
SELECT 'A27_MajorProjects', 'PROJECT_A27_' || Suffix, 1, Favor FROM A27_RightsProjects;

DROP TABLE A27_RightsProjects;

-- District: the Guardian Citadel. Gameplay requires an adjacent Datacenter, AGI and
-- power before it operates, and enforces one operating Citadel per civilization.
-- RequiresPopulation = 0 keeps it outside the population district limit, like the
-- Datacenter, which reduces the need for the constrained-map annex.
INSERT INTO Districts
    (DistrictType, Name, Description, PrereqTech, Cost, CostProgressionModel,
     CostProgressionParam1, RequiresPlacement, RequiresPopulation, NoAdjacentCity,
     Aqueduct, InternalOnly, ZOC, CaptureRemovesBuildings, CaptureRemovesCityDefenses,
     PlunderType, PlunderAmount, MilitaryDomain, Appeal, Maintenance, CitizenSlots,
     OnePerCity, AdvisorType)
VALUES
    ('DISTRICT_A27_GUARDIAN_CITADEL', 'LOC_DISTRICT_A27_GUARDIAN_CITADEL_NAME',
     'LOC_DISTRICT_A27_GUARDIAN_CITADEL_DESCRIPTION', 'TECH_ROBOTICS', 750,
     'NO_COST_PROGRESSION', 0, 1, 0, 0,
     0, 0, 0, 0, 0,
     'PLUNDER_CULTURE', 50, 'NO_DOMAIN', 1, 6, 0,
     1, 'ADVISOR_GENERIC');

INSERT INTO Adjacency_YieldChanges
    (ID, Description, YieldType, YieldChange, TilesRequired, AdjacentDistrict, AdjacentRiver, AdjacentTerrain)
VALUES
    ('A27_Citadel_GovPlaza_Culture', 'LOC_A27_CITADEL_GOVERNMENT_CULTURE', 'YIELD_CULTURE', 3, 1,
     'DISTRICT_GOVERNMENT', 0, NULL),
    ('A27_Citadel_Campus_Science', 'LOC_A27_CITADEL_CAMPUS_SCIENCE', 'YIELD_SCIENCE', 2, 1,
     'DISTRICT_CAMPUS', 0, NULL);
INSERT INTO District_Adjacencies (DistrictType, YieldChangeId) VALUES
    ('DISTRICT_A27_GUARDIAN_CITADEL', 'A27_Citadel_GovPlaza_Culture'),
    ('DISTRICT_A27_GUARDIAN_CITADEL', 'A27_Citadel_Campus_Science');

-- Three mutually exclusive institutions. Their benefits live on reversible markers
-- so an unpowered, pillaged or second Citadel never applies them.
INSERT INTO Buildings
    (BuildingType, Name, Description, PrereqTech, PrereqDistrict, Cost, PurchaseYield,
     Maintenance, AdvisorType)
VALUES
    ('BUILDING_A27_CHAMBER_OF_GUARDIANS', 'LOC_BUILDING_A27_CHAMBER_OF_GUARDIANS_NAME',
     'LOC_BUILDING_A27_CHAMBER_OF_GUARDIANS_DESCRIPTION', 'TECH_ROBOTICS',
     'DISTRICT_A27_GUARDIAN_CITADEL', 450, 'YIELD_GOLD', 3, 'ADVISOR_GENERIC'),
    ('BUILDING_A27_RATIONAL_ADMIN', 'LOC_BUILDING_A27_RATIONAL_ADMIN_NAME',
     'LOC_BUILDING_A27_RATIONAL_ADMIN_DESCRIPTION', 'TECH_ROBOTICS',
     'DISTRICT_A27_GUARDIAN_CITADEL', 450, 'YIELD_GOLD', 3, 'ADVISOR_GENERIC'),
    ('BUILDING_A27_SYNTHETIC_ASSEMBLY', 'LOC_BUILDING_A27_SYNTHETIC_ASSEMBLY_NAME',
     'LOC_BUILDING_A27_SYNTHETIC_ASSEMBLY_DESCRIPTION', 'TECH_ROBOTICS',
     'DISTRICT_A27_GUARDIAN_CITADEL', 450, 'YIELD_GOLD', 3, 'ADVISOR_GENERIC');
INSERT INTO Buildings_XP2 (BuildingType, RequiredPower) VALUES
    ('BUILDING_A27_CHAMBER_OF_GUARDIANS', 2),
    ('BUILDING_A27_RATIONAL_ADMIN', 2),
    ('BUILDING_A27_SYNTHETIC_ASSEMBLY', 2);
INSERT INTO MutuallyExclusiveBuildings (Building, MutuallyExclusiveBuilding) VALUES
    ('BUILDING_A27_CHAMBER_OF_GUARDIANS', 'BUILDING_A27_RATIONAL_ADMIN'),
    ('BUILDING_A27_CHAMBER_OF_GUARDIANS', 'BUILDING_A27_SYNTHETIC_ASSEMBLY'),
    ('BUILDING_A27_RATIONAL_ADMIN', 'BUILDING_A27_CHAMBER_OF_GUARDIANS'),
    ('BUILDING_A27_RATIONAL_ADMIN', 'BUILDING_A27_SYNTHETIC_ASSEMBLY'),
    ('BUILDING_A27_SYNTHETIC_ASSEMBLY', 'BUILDING_A27_CHAMBER_OF_GUARDIANS'),
    ('BUILDING_A27_SYNTHETIC_ASSEMBLY', 'BUILDING_A27_RATIONAL_ADMIN');

-- World wonder: Plato's Academy. Gameplay grants BUILDING_A27_CAN_ACADEMY
-- to cities of a civilization that has trained Superintelligence. A single
-- AdjacentDistrict would exclude the alternative, so gameplay and WorldInput
-- check Campus or Guardian Citadel together via Ai2027AcademyPlacement.
INSERT INTO Types (Type, Kind) VALUES ('BUILDING_A27_CAN_ACADEMY', 'KIND_BUILDING');
INSERT INTO Buildings (BuildingType, Name, Description, Cost, PrereqDistrict, InternalOnly)
VALUES ('BUILDING_A27_CAN_ACADEMY', 'LOC_A27_ELIGIBILITY_MARKER_NAME', 'LOC_A27_MARKER_DESCRIPTION',
        1, 'DISTRICT_CITY_CENTER', 1);
INSERT INTO Buildings
    (BuildingType, Name, Description, PrereqTech, PrereqDistrict, Cost,
     MaxWorldInstances, IsWonder, RequiresPlacement, AdjacentDistrict,
     ObsoleteEra, Maintenance, Entertainment, Quote, AdvisorType)
VALUES
    ('BUILDING_A27_ACADEMY_OF_THE_GOOD', 'LOC_BUILDING_A27_ACADEMY_OF_THE_GOOD_NAME',
     'LOC_BUILDING_A27_ACADEMY_OF_THE_GOOD_DESCRIPTION', 'TECH_ADVANCED_AI', NULL, 2200,
     1, 1, 1, NULL,
     'NO_ERA', 0, 0, 'LOC_BUILDING_A27_ACADEMY_OF_THE_GOOD_QUOTE', 'ADVISOR_CULTURE');
INSERT INTO BuildingPrereqs (Building, PrereqBuilding)
VALUES ('BUILDING_A27_ACADEMY_OF_THE_GOOD', 'BUILDING_A27_CAN_ACADEMY');
INSERT INTO Building_ValidTerrains (BuildingType, TerrainType)
SELECT 'BUILDING_A27_ACADEMY_OF_THE_GOOD', TerrainType FROM Terrains
WHERE TerrainType IN ('TERRAIN_GRASS', 'TERRAIN_PLAINS', 'TERRAIN_DESERT', 'TERRAIN_TUNDRA', 'TERRAIN_SNOW');
INSERT INTO Building_YieldChanges (BuildingType, YieldType, YieldChange) VALUES
    ('BUILDING_A27_ACADEMY_OF_THE_GOOD', 'YIELD_CULTURE', 8),
    ('BUILDING_A27_ACADEMY_OF_THE_GOOD', 'YIELD_SCIENCE', 8);
INSERT INTO Building_GreatPersonPoints (BuildingType, GreatPersonClassType, PointsPerTurn) VALUES
    ('BUILDING_A27_ACADEMY_OF_THE_GOOD', 'GREAT_PERSON_CLASS_SCIENTIST', 3),
    ('BUILDING_A27_ACADEMY_OF_THE_GOOD', 'GREAT_PERSON_CLASS_WRITER', 3);

-- Internal markers. Each one owns exactly one documented effect.
CREATE TEMP TABLE A27_RightsMarkers (BuildingType TEXT, Maintenance INTEGER, Housing INTEGER,
    Entertainment INTEGER);
INSERT INTO A27_RightsMarkers VALUES
('BUILDING_A27_CITADEL_ANNEX', 6, 0, 0),
('BUILDING_A27_CAVE_REWARD', 0, 0, 0),
('BUILDING_A27_MACHINE_CONTRACT', 2, 0, 1),
('BUILDING_A27_MACHINE_STOPPAGE', 0, 0, 1),
('BUILDING_A27_PROTECTED_SERVICE', 1, 0, 0),
('BUILDING_A27_GIFT_RELIEF', 0, 3, 0),
('BUILDING_A27_SHELTER_ESCORT', 0, 1, 0),
('BUILDING_A27_COMMON_GOOD', 0, 0, 1),
('BUILDING_A27_ASSEMBLY_AMENITIES', 1, 0, 2),
('BUILDING_A27_ASSEMBLY_SCIENCE', 0, 0, 0),
('BUILDING_A27_RATIONAL_YIELDS', 0, 0, 0),
('BUILDING_A27_COMMONWEALTH_SCIENCE', 0, 0, 0),
('BUILDING_A27_INSTRUMENTALIST', 0, 0, 0),
('BUILDING_A27_GUARDIANSHIP_DELEGATED', 0, 0, 0),
('BUILDING_A27_CITADEL_FAVOR', 0, 0, 0),
('BUILDING_A27_INSTITUTION_ACTIVE', 0, 0, 0);
INSERT INTO Types (Type, Kind) SELECT BuildingType, 'KIND_BUILDING' FROM A27_RightsMarkers;
INSERT INTO Buildings (BuildingType, Name, Description, Cost, PrereqDistrict, InternalOnly,
    Maintenance, Housing, Entertainment)
SELECT BuildingType, 'LOC_A27_ELIGIBILITY_MARKER_NAME', 'LOC_A27_MARKER_DESCRIPTION',
    1, 'DISTRICT_CITY_CENTER', 1, Maintenance, Housing, Entertainment FROM A27_RightsMarkers;
DROP TABLE A27_RightsMarkers;

-- Power: the Citadel draws 4 through its operating marker; an annex draws the same.
INSERT INTO Buildings_XP2 (BuildingType, RequiredPower) VALUES
    ('BUILDING_A27_CITADEL_FAVOR', 4),
    ('BUILDING_A27_CITADEL_ANNEX', 4);

-- The paid Machine Specialist replaces the ordinary +4 Production service:
-- +2 Science, +1 Production, +1 Amenity and 2 additional Gold (4 total upkeep).
INSERT INTO Building_YieldChanges (BuildingType, YieldType, YieldChange) VALUES
    ('BUILDING_A27_MACHINE_CONTRACT', 'YIELD_SCIENCE', 2),
    ('BUILDING_A27_MACHINE_CONTRACT', 'YIELD_PRODUCTION', 1),
    ('BUILDING_A27_CAVE_REWARD', 'YIELD_CULTURE', 2),
    ('BUILDING_A27_GUARDIANSHIP_DELEGATED', 'YIELD_PRODUCTION', 1);

INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId) VALUES
    ('A27_MR_ASSEMBLY_SCIENCE', 'MODIFIER_SINGLE_CITY_ADJUST_CITY_YIELD_MODIFIER', NULL),
    ('A27_MR_RATIONAL_PRODUCTION', 'MODIFIER_SINGLE_CITY_ADJUST_CITY_YIELD_MODIFIER', NULL),
    ('A27_MR_RATIONAL_GOLD', 'MODIFIER_SINGLE_CITY_ADJUST_CITY_YIELD_MODIFIER', NULL),
    ('A27_MR_COMMONWEALTH_SCIENCE', 'MODIFIER_SINGLE_CITY_ADJUST_CITY_YIELD_MODIFIER', NULL),
    ('A27_MR_CITADEL_FAVOR', 'MODIFIER_PLAYER_ADJUST_EXTRA_FAVOR_PER_TURN', 'A27_CITY_POWERED_REQUIREMENTS'),
    ('A27_MR_ACADEMY_FAVOR', 'MODIFIER_PLAYER_ADJUST_EXTRA_FAVOR_PER_TURN', NULL);
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
    ('A27_MR_ASSEMBLY_SCIENCE', 'YieldType', 'YIELD_SCIENCE'), ('A27_MR_ASSEMBLY_SCIENCE', 'Amount', 15),
    ('A27_MR_RATIONAL_PRODUCTION', 'YieldType', 'YIELD_PRODUCTION'), ('A27_MR_RATIONAL_PRODUCTION', 'Amount', 10),
    ('A27_MR_RATIONAL_GOLD', 'YieldType', 'YIELD_GOLD'), ('A27_MR_RATIONAL_GOLD', 'Amount', 10),
    ('A27_MR_COMMONWEALTH_SCIENCE', 'YieldType', 'YIELD_SCIENCE'), ('A27_MR_COMMONWEALTH_SCIENCE', 'Amount', 5),
    ('A27_MR_CITADEL_FAVOR', 'Amount', 2),
    ('A27_MR_ACADEMY_FAVOR', 'Amount', 3);
INSERT INTO BuildingModifiers (BuildingType, ModifierId) VALUES
    ('BUILDING_A27_ASSEMBLY_SCIENCE', 'A27_MR_ASSEMBLY_SCIENCE'),
    ('BUILDING_A27_RATIONAL_YIELDS', 'A27_MR_RATIONAL_PRODUCTION'),
    ('BUILDING_A27_RATIONAL_YIELDS', 'A27_MR_RATIONAL_GOLD'),
    ('BUILDING_A27_COMMONWEALTH_SCIENCE', 'A27_MR_COMMONWEALTH_SCIENCE'),
    ('BUILDING_A27_CITADEL_FAVOR', 'A27_MR_CITADEL_FAVOR'),
    ('BUILDING_A27_ACADEMY_OF_THE_GOOD', 'A27_MR_ACADEMY_FAVOR');

-- Instrumentalist: +10% Production toward the mod's robotic units.
INSERT INTO Modifiers (ModifierId, ModifierType)
SELECT 'A27_MR_INSTRUMENTALIST_' || UnitType, 'MODIFIER_SINGLE_CITY_ADJUST_UNIT_PRODUCTION'
FROM Units WHERE UnitType LIKE 'UNIT_A27_%';
INSERT INTO ModifierArguments (ModifierId, Name, Value)
SELECT 'A27_MR_INSTRUMENTALIST_' || UnitType, 'UnitType', UnitType FROM Units WHERE UnitType LIKE 'UNIT_A27_%'
UNION ALL
SELECT 'A27_MR_INSTRUMENTALIST_' || UnitType, 'Amount', 10 FROM Units WHERE UnitType LIKE 'UNIT_A27_%';
INSERT INTO BuildingModifiers (BuildingType, ModifierId)
SELECT 'BUILDING_A27_INSTRUMENTALIST', 'A27_MR_INSTRUMENTALIST_' || UnitType
FROM Units WHERE UnitType LIKE 'UNIT_A27_%';

-- The sixth AI ending. An empty ANY set prevents an automatic engine victory;
-- gameplay awards it after the 15-turn constitutional term.
INSERT INTO Victories
    (VictoryType, Name, Blurb, Description, Icon, RequirementSetId,
     EnabledByDefault, CriticalPercentage, RequiresMultipleTeams)
VALUES
    ('VICTORY_A27_REPUBLIC', 'LOC_VICTORY_A27_REPUBLIC_NAME', 'LOC_VICTORY_A27_REPUBLIC_BLURB',
     'LOC_VICTORY_A27_REPUBLIC_DESCRIPTION', 'ICON_VICTORY_A27_REPUBLIC', 'A27_VICTORY_MANUAL_ONLY', 1, 90, 0);

INSERT INTO Notifications (NotificationType, Message, Summary, SeverityType,
                           ExpiresEndOfTurn, AutoNotify, AutoActivate)
VALUES ('NOTIFICATION_A27_MACHINE_RIGHTS', 'LOC_A27_MR_NOTIF_TITLE', 'LOC_A27_MR_NOTIF_TITLE', 'MID', 1, 0, 0);

-- Native opponent preference. Its own lists avoid the 1/5 scaling of the shared
-- A27_AiRace lists; Lua strategy still decides whether ratifying is worthwhile.
INSERT INTO Strategies (StrategyType, VictoryType, NumConditionsNeeded)
VALUES ('VICTORY_STRATEGY_A27_REPUBLIC', 'VICTORY_A27_REPUBLIC', 3);
INSERT INTO StrategyConditions (StrategyType, ConditionFunction, ThresholdValue, Disqualifier) VALUES
    ('VICTORY_STRATEGY_A27_REPUBLIC', 'Is Industrial', 0, 0),
    ('VICTORY_STRATEGY_A27_REPUBLIC', 'Good Tech City', 2, 0),
    ('VICTORY_STRATEGY_A27_REPUBLIC', 'Has Tech Lead', 33, 0),
    ('VICTORY_STRATEGY_A27_REPUBLIC', 'Lags Military', 25, 0),
    ('VICTORY_STRATEGY_A27_REPUBLIC', 'Has Science Wonders', 1, 0),
    ('VICTORY_STRATEGY_A27_REPUBLIC', 'Is Not Major', 0, 1);
INSERT INTO AiListTypes (ListType) VALUES ('A27_RepublicDistricts'), ('A27_RepublicBuildings');
INSERT INTO AiLists (ListType, LeaderType, System) VALUES
    ('A27_RepublicDistricts', NULL, 'Districts'),
    ('A27_RepublicBuildings', NULL, 'Buildings');
INSERT INTO AiFavoredItems (ListType, Item, Favored, Value) VALUES
    ('A27_RepublicDistricts', 'DISTRICT_A27_GUARDIAN_CITADEL', 1, 30),
    ('A27_RepublicBuildings', 'BUILDING_A27_SYNTHETIC_ASSEMBLY', 1, 30),
    ('A27_RepublicBuildings', 'BUILDING_A27_ACADEMY_OF_THE_GOOD', 1, 15),
    ('A27_MajorDistricts', 'DISTRICT_A27_GUARDIAN_CITADEL', 1, 25),
    ('A27_MajorBuildings', 'BUILDING_A27_CHAMBER_OF_GUARDIANS', 1, 20),
    ('A27_MajorBuildings', 'BUILDING_A27_ACADEMY_OF_THE_GOOD', 1, 30);
INSERT INTO Strategy_Priorities (StrategyType, ListType) VALUES
    ('VICTORY_STRATEGY_A27_REPUBLIC', 'A27_RepublicDistricts'),
    ('VICTORY_STRATEGY_A27_REPUBLIC', 'A27_RepublicBuildings');
