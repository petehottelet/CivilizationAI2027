-- Gathering Storm data for the Dark Factory district and its internal lights-out core.
-- The internal core is supplied at district completion by Ai2027DarkFactoryRuntime.lua;
-- it is never a second purchase or buildable item.
INSERT INTO Types (Type, Kind) VALUES
    ('DISTRICT_A27_DARK_FACTORY', 'KIND_DISTRICT'),
    ('BUILDING_A27_DARK_FACTORY_CORE', 'KIND_BUILDING');

INSERT INTO Districts
    (DistrictType, Name, Description, PrereqTech, Cost, RequiresPlacement,
     RequiresPopulation, OnePerCity, NoAdjacentCity, Aqueduct, InternalOnly, ZOC,
     CaptureRemovesBuildings, CaptureRemovesCityDefenses, PlunderType, PlunderAmount,
     MilitaryDomain, CostProgressionModel, CostProgressionParam1, Appeal,
     Maintenance, CitizenSlots, CityStrengthModifier, AdvisorType)
VALUES
    ('DISTRICT_A27_DARK_FACTORY', 'LOC_DISTRICT_A27_DARK_FACTORY_NAME',
     'LOC_DISTRICT_A27_DARK_FACTORY_DESCRIPTION', 'TECH_ROBOTICS', 60, 1,
     0, 1, 0, 0, 0, 0, 0, 0, 'PLUNDER_GOLD', 75, 'NO_DOMAIN',
     'COST_PROGRESSION_NUM_UNDER_AVG_PLUS_TECH', 40, -1, 4, 0, 0, 'ADVISOR_GENERIC');

-- Strategic adjacency bonuses: thrives beside Industrial Zones, Datacenters, Mines, and Quarries.
INSERT INTO Adjacency_YieldChanges
    (ID, Description, YieldType, YieldChange, TilesRequired, AdjacentDistrict,
     AdjacentImprovement)
VALUES
    ('A27_DarkFactory_IZ_Production', 'LOC_A27_DARK_FACTORY_IZ_PRODUCTION',
     'YIELD_PRODUCTION', 2, 1, 'DISTRICT_INDUSTRIAL_ZONE', NULL),
    ('A27_DarkFactory_Datacenter_Production', 'LOC_A27_DARK_FACTORY_DATACENTER_PRODUCTION',
     'YIELD_PRODUCTION', 2, 1, 'DISTRICT_A27_DATACENTER', NULL),
    ('A27_DarkFactory_Mine_Production', 'LOC_A27_DARK_FACTORY_MINE_PRODUCTION',
     'YIELD_PRODUCTION', 1, 1, NULL, 'IMPROVEMENT_MINE'),
    ('A27_DarkFactory_Quarry_Production', 'LOC_A27_DARK_FACTORY_QUARRY_PRODUCTION',
     'YIELD_PRODUCTION', 1, 1, NULL, 'IMPROVEMENT_QUARRY');

INSERT INTO District_Adjacencies (DistrictType, YieldChangeId) VALUES
    ('DISTRICT_A27_DARK_FACTORY', 'A27_DarkFactory_IZ_Production'),
    ('DISTRICT_A27_DARK_FACTORY', 'A27_DarkFactory_Datacenter_Production'),
    ('DISTRICT_A27_DARK_FACTORY', 'A27_DarkFactory_Mine_Production'),
    ('DISTRICT_A27_DARK_FACTORY', 'A27_DarkFactory_Quarry_Production');

INSERT INTO District_GreatPersonPoints (DistrictType, GreatPersonClassType, PointsPerTurn)
VALUES ('DISTRICT_A27_DARK_FACTORY', 'GREAT_PERSON_CLASS_ENGINEER', 2);

-- Internal automated assembly core: supplies base and powered Production, Amenities, and Gold.
INSERT INTO Buildings
    (BuildingType, Name, Description, PrereqDistrict, Cost, Maintenance,
     InternalOnly, Entertainment, AdvisorType)
VALUES
    ('BUILDING_A27_DARK_FACTORY_CORE', 'LOC_BUILDING_A27_DARK_FACTORY_CORE_NAME',
     'LOC_BUILDING_A27_DARK_FACTORY_CORE_DESCRIPTION', 'DISTRICT_A27_DARK_FACTORY',
     1, 0, 1, 1, 'ADVISOR_GENERIC');

INSERT INTO Buildings_XP2 (BuildingType, RequiredPower, EntertainmentBonusWithPower)
VALUES ('BUILDING_A27_DARK_FACTORY_CORE', 3, 2);

INSERT INTO Building_YieldChanges (BuildingType, YieldType, YieldChange)
VALUES ('BUILDING_A27_DARK_FACTORY_CORE', 'YIELD_PRODUCTION', 4);

INSERT INTO Building_YieldChangesBonusWithPower (BuildingType, YieldType, YieldChange) VALUES
    ('BUILDING_A27_DARK_FACTORY_CORE', 'YIELD_PRODUCTION', 6),
    ('BUILDING_A27_DARK_FACTORY_CORE', 'YIELD_GOLD', 4);

-- Native power bridge so gameplay scripts evaluate Dark Factory power without UI-only CityPower.
INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId) VALUES
    ('A27_DARK_FACTORY_POWER_PROPERTY', 'MODIFIER_SINGLE_CITY_ADJUST_PROPERTY',
     'A27_CITY_POWERED_REQUIREMENTS');
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
    ('A27_DARK_FACTORY_POWER_PROPERTY', 'Key', 'A27_DARK_FACTORY_POWERED'),
    ('A27_DARK_FACTORY_POWER_PROPERTY', 'Amount', 1);
INSERT INTO BuildingModifiers (BuildingType, ModifierId) VALUES
    ('BUILDING_A27_DARK_FACTORY_CORE', 'A27_DARK_FACTORY_POWER_PROPERTY');

-- Sensible late-game manufacturing preference for major civilizations.
INSERT INTO AiListTypes (ListType) VALUES ('A27_DarkFactoryDistricts');
INSERT INTO AiLists (ListType, LeaderType, System) VALUES
    ('A27_DarkFactoryDistricts', 'TRAIT_LEADER_MAJOR_CIV', 'Districts');
INSERT INTO AiFavoredItems (ListType, Item, Favored, Value) VALUES
    ('A27_DarkFactoryDistricts', 'DISTRICT_A27_DARK_FACTORY', 1, 60);

-- Zero citizen slots: lights-out robotic lines require no human labor on the factory floor.
