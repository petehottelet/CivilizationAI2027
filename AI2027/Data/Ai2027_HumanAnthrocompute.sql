-- Anthrocompute Commons: a civic district where citizens volunteer taste and judgment.
-- The district keeps its adjacency at all times. Its participation tiers are internal
-- buildings supplied and withdrawn by Ai2027HumanAnthrocomputeRuntime.lua, so every
-- yield below is native and Lua never adds Culture or Compute directly.
INSERT INTO Types (Type, Kind) VALUES
    ('DISTRICT_A27_ANTHROCOMPUTE_COMMONS', 'KIND_DISTRICT'),
    ('BUILDING_A27_COMMONS_READING_CIRCLES', 'KIND_BUILDING'),
    ('BUILDING_A27_COMMONS_OPEN_SEMINARS', 'KIND_BUILDING'),
    ('BUILDING_A27_COMMONS_CIVIC_ASSEMBLY', 'KIND_BUILDING'),
    ('BUILDING_A27_COMMONS_LIT_BEACON', 'KIND_BUILDING');

-- Unlocked by Post-Work Society. Like the mod's other late districts it sits outside the
-- population district limit, so a full city can still place one. No citizen slots:
-- nobody is assigned to work here.
INSERT INTO Districts
    (DistrictType, Name, Description, PrereqCivic, Cost, RequiresPlacement,
     RequiresPopulation, OnePerCity, NoAdjacentCity, Aqueduct, InternalOnly, ZOC,
     CaptureRemovesBuildings, CaptureRemovesCityDefenses, PlunderType, PlunderAmount,
     MilitaryDomain, CostProgressionModel, CostProgressionParam1, Appeal,
     Maintenance, CitizenSlots, CityStrengthModifier, AdvisorType)
VALUES
    ('DISTRICT_A27_ANTHROCOMPUTE_COMMONS', 'LOC_DISTRICT_A27_ANTHROCOMPUTE_COMMONS_NAME',
     'LOC_DISTRICT_A27_ANTHROCOMPUTE_COMMONS_DESCRIPTION', 'CIVIC_A27_POST_WORK_SOCIETY', 60, 1,
     0, 1, 0, 0, 0, 0, 0, 0, 'PLUNDER_CULTURE', 50, 'NO_DOMAIN',
     'COST_PROGRESSION_NUM_UNDER_AVG_PLUS_TECH', 40, 1, 1, 0, 0, 'ADVISOR_CULTURE');

-- City 01 cannot build the Commons: the engine's own exclusion table, as used for Holy Sites.
INSERT INTO ExcludedDistricts (DistrictType, TraitType) VALUES
    ('DISTRICT_A27_ANTHROCOMPUTE_COMMONS', 'TRAIT_A27_CITY01');

-- Major bonuses beside places of art and study, standard bonuses beside homes.
INSERT INTO Adjacency_YieldChanges
    (ID, Description, YieldType, YieldChange, TilesRequired, AdjacentDistrict)
VALUES
    ('A27_Commons_Theater_Culture', 'LOC_A27_COMMONS_THEATER_CULTURE',
     'YIELD_CULTURE', 2, 1, 'DISTRICT_THEATER'),
    ('A27_Commons_Campus_Science', 'LOC_A27_COMMONS_CAMPUS_SCIENCE',
     'YIELD_SCIENCE', 2, 1, 'DISTRICT_CAMPUS'),
    ('A27_Commons_Neighborhood_Culture', 'LOC_A27_COMMONS_NEIGHBORHOOD_CULTURE',
     'YIELD_CULTURE', 1, 1, 'DISTRICT_NEIGHBORHOOD'),
    ('A27_Commons_MegaBuilding_Culture', 'LOC_A27_COMMONS_MEGABUILDING_CULTURE',
     'YIELD_CULTURE', 1, 1, 'DISTRICT_A27_MEGABUILDING');

INSERT INTO District_Adjacencies (DistrictType, YieldChangeId) VALUES
    ('DISTRICT_A27_ANTHROCOMPUTE_COMMONS', 'A27_Commons_Theater_Culture'),
    ('DISTRICT_A27_ANTHROCOMPUTE_COMMONS', 'A27_Commons_Campus_Science'),
    ('DISTRICT_A27_ANTHROCOMPUTE_COMMONS', 'A27_Commons_Neighborhood_Culture'),
    ('DISTRICT_A27_ANTHROCOMPUTE_COMMONS', 'A27_Commons_MegaBuilding_Culture');

-- Four cumulative participation tiers. Each is worth +2 Culture and +1 Compute per turn and
-- needs no Power. They can never be built or bought.
INSERT INTO Buildings
    (BuildingType, Name, Description, PrereqDistrict, Cost, Maintenance,
     InternalOnly, AdvisorType)
VALUES
    ('BUILDING_A27_COMMONS_READING_CIRCLES', 'LOC_BUILDING_A27_COMMONS_READING_CIRCLES_NAME',
     'LOC_BUILDING_A27_COMMONS_READING_CIRCLES_DESCRIPTION',
     'DISTRICT_A27_ANTHROCOMPUTE_COMMONS', 1, 0, 1, 'ADVISOR_CULTURE'),
    ('BUILDING_A27_COMMONS_OPEN_SEMINARS', 'LOC_BUILDING_A27_COMMONS_OPEN_SEMINARS_NAME',
     'LOC_BUILDING_A27_COMMONS_OPEN_SEMINARS_DESCRIPTION',
     'DISTRICT_A27_ANTHROCOMPUTE_COMMONS', 1, 0, 1, 'ADVISOR_CULTURE'),
    ('BUILDING_A27_COMMONS_CIVIC_ASSEMBLY', 'LOC_BUILDING_A27_COMMONS_CIVIC_ASSEMBLY_NAME',
     'LOC_BUILDING_A27_COMMONS_CIVIC_ASSEMBLY_DESCRIPTION',
     'DISTRICT_A27_ANTHROCOMPUTE_COMMONS', 1, 0, 1, 'ADVISOR_CULTURE'),
    ('BUILDING_A27_COMMONS_LIT_BEACON', 'LOC_BUILDING_A27_COMMONS_LIT_BEACON_NAME',
     'LOC_BUILDING_A27_COMMONS_LIT_BEACON_DESCRIPTION',
     'DISTRICT_A27_ANTHROCOMPUTE_COMMONS', 1, 0, 1, 'ADVISOR_CULTURE');

INSERT INTO Building_YieldChanges (BuildingType, YieldType, YieldChange) VALUES
    ('BUILDING_A27_COMMONS_READING_CIRCLES', 'YIELD_CULTURE', 2),
    ('BUILDING_A27_COMMONS_OPEN_SEMINARS', 'YIELD_CULTURE', 2),
    ('BUILDING_A27_COMMONS_CIVIC_ASSEMBLY', 'YIELD_CULTURE', 2),
    ('BUILDING_A27_COMMONS_LIT_BEACON', 'YIELD_CULTURE', 2);

INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId) VALUES
    ('A27_COMMONS_READING_CIRCLES_COMPUTE',
     'MODIFIER_SINGLE_CITY_ADJUST_FREE_RESOURCE_EXTRACTION', NULL),
    ('A27_COMMONS_OPEN_SEMINARS_COMPUTE',
     'MODIFIER_SINGLE_CITY_ADJUST_FREE_RESOURCE_EXTRACTION', NULL),
    ('A27_COMMONS_CIVIC_ASSEMBLY_COMPUTE',
     'MODIFIER_SINGLE_CITY_ADJUST_FREE_RESOURCE_EXTRACTION', NULL),
    ('A27_COMMONS_LIT_BEACON_COMPUTE',
     'MODIFIER_SINGLE_CITY_ADJUST_FREE_RESOURCE_EXTRACTION', NULL);

INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
    ('A27_COMMONS_READING_CIRCLES_COMPUTE', 'ResourceType', 'RESOURCE_A27_COMPUTE'),
    ('A27_COMMONS_READING_CIRCLES_COMPUTE', 'Amount', 1),
    ('A27_COMMONS_OPEN_SEMINARS_COMPUTE', 'ResourceType', 'RESOURCE_A27_COMPUTE'),
    ('A27_COMMONS_OPEN_SEMINARS_COMPUTE', 'Amount', 1),
    ('A27_COMMONS_CIVIC_ASSEMBLY_COMPUTE', 'ResourceType', 'RESOURCE_A27_COMPUTE'),
    ('A27_COMMONS_CIVIC_ASSEMBLY_COMPUTE', 'Amount', 1),
    ('A27_COMMONS_LIT_BEACON_COMPUTE', 'ResourceType', 'RESOURCE_A27_COMPUTE'),
    ('A27_COMMONS_LIT_BEACON_COMPUTE', 'Amount', 1);

INSERT INTO BuildingModifiers (BuildingType, ModifierId) VALUES
    ('BUILDING_A27_COMMONS_READING_CIRCLES', 'A27_COMMONS_READING_CIRCLES_COMPUTE'),
    ('BUILDING_A27_COMMONS_OPEN_SEMINARS', 'A27_COMMONS_OPEN_SEMINARS_COMPUTE'),
    ('BUILDING_A27_COMMONS_CIVIC_ASSEMBLY', 'A27_COMMONS_CIVIC_ASSEMBLY_COMPUTE'),
    ('BUILDING_A27_COMMONS_LIT_BEACON', 'A27_COMMONS_LIT_BEACON_COMPUTE');

-- A late civic landmark worth planning for, below the Dark Factory's priority.
INSERT INTO AiListTypes (ListType) VALUES ('A27_CommonsDistricts');
INSERT INTO AiLists (ListType, LeaderType, System) VALUES
    ('A27_CommonsDistricts', 'TRAIT_LEADER_MAJOR_CIV', 'Districts');
INSERT INTO AiFavoredItems (ListType, Item, Favored, Value) VALUES
    ('A27_CommonsDistricts', 'DISTRICT_A27_ANTHROCOMPUTE_COMMONS', 1, 40);
