-- Chip Terafab: one-per-civilization Industrial Zone lithography complex supplying
-- regional Compute and Datacenter Core production, plus post-AGI fab allocation projects.
INSERT INTO Types (Type, Kind) VALUES
('BUILDING_A27_TERAFAB', 'KIND_BUILDING'),
('BUILDING_A27_CAN_TERAFAB', 'KIND_BUILDING'),
('BUILDING_A27_TERAFAB_SUPPLY_1', 'KIND_BUILDING'),
('BUILDING_A27_TERAFAB_SUPPLY_2', 'KIND_BUILDING'),
('BUILDING_A27_TERAFAB_CORE_DISCOUNT', 'KIND_BUILDING'),
('BUILDING_A27_CAN_FAB_FRONTIER', 'KIND_BUILDING'),
('BUILDING_A27_CAN_FAB_VERIFIED', 'KIND_BUILDING'),
('PROJECT_A27_FAB_FRONTIER', 'KIND_PROJECT'),
('PROJECT_A27_FAB_VERIFIED', 'KIND_PROJECT');

INSERT INTO Buildings
    (BuildingType, Name, Description, PrereqTech, PrereqDistrict, Cost,
     PurchaseYield, Maintenance, MaxPlayerInstances, AdvisorType)
VALUES
    ('BUILDING_A27_TERAFAB', 'LOC_BUILDING_A27_TERAFAB_NAME',
     'LOC_BUILDING_A27_TERAFAB_DESCRIPTION', 'TECH_LASERS',
     'DISTRICT_INDUSTRIAL_ZONE', 900, 'YIELD_GOLD', 6, 1, 'ADVISOR_TECHNOLOGY');

INSERT INTO Buildings_XP2 (BuildingType, RequiredPower)
VALUES ('BUILDING_A27_TERAFAB', 8);

-- Local yields only (not regional): weaker than a Factory on yields alone; value is chip supply.
INSERT INTO Building_YieldChanges (BuildingType, YieldType, YieldChange) VALUES
('BUILDING_A27_TERAFAB', 'YIELD_PRODUCTION', 2);

INSERT INTO Building_YieldChangesBonusWithPower (BuildingType, YieldType, YieldChange) VALUES
('BUILDING_A27_TERAFAB', 'YIELD_PRODUCTION', 4),
('BUILDING_A27_TERAFAB', 'YIELD_SCIENCE', 2);

INSERT INTO Building_GreatPersonPoints (BuildingType, GreatPersonClassType, PointsPerTurn) VALUES
('BUILDING_A27_TERAFAB', 'GREAT_PERSON_CLASS_ENGINEER', 1);

-- Native power bridge so Terafab cities without a Datacenter Core still report power to gameplay.
INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId) VALUES
('A27_TERAFAB_POWER_PROPERTY', 'MODIFIER_SINGLE_CITY_ADJUST_PROPERTY', 'A27_CITY_POWERED_REQUIREMENTS');
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
('A27_TERAFAB_POWER_PROPERTY', 'Key', 'A27_TERAFAB_POWERED'),
('A27_TERAFAB_POWER_PROPERTY', 'Amount', 1);
INSERT INTO BuildingModifiers (BuildingType, ModifierId) VALUES
('BUILDING_A27_TERAFAB', 'A27_TERAFAB_POWER_PROPERTY');

-- Internal reversible markers managed by gameplay; never directly constructible.
INSERT INTO Buildings
    (BuildingType, Name, Description, Cost, PrereqDistrict, InternalOnly, Maintenance)
VALUES
('BUILDING_A27_CAN_TERAFAB', 'LOC_BUILDING_A27_CAN_TERAFAB_NAME',
 'LOC_A27_MARKER_DESCRIPTION', 1, 'DISTRICT_CITY_CENTER', 1, 0),
('BUILDING_A27_TERAFAB_SUPPLY_1', 'LOC_BUILDING_A27_TERAFAB_SUPPLY_1_NAME',
 'LOC_A27_TERAFAB_SUPPLY_1_DESCRIPTION', 1, 'DISTRICT_CITY_CENTER', 1, 0),
('BUILDING_A27_TERAFAB_SUPPLY_2', 'LOC_BUILDING_A27_TERAFAB_SUPPLY_2_NAME',
 'LOC_A27_TERAFAB_SUPPLY_2_DESCRIPTION', 1, 'DISTRICT_CITY_CENTER', 1, 0),
('BUILDING_A27_TERAFAB_CORE_DISCOUNT', 'LOC_BUILDING_A27_TERAFAB_CORE_DISCOUNT_NAME',
 'LOC_A27_TERAFAB_CORE_DISCOUNT_DESCRIPTION', 1, 'DISTRICT_CITY_CENTER', 1, 0),
('BUILDING_A27_CAN_FAB_FRONTIER', 'LOC_A27_ELIGIBILITY_MARKER_NAME',
 'LOC_A27_MARKER_DESCRIPTION', 1, 'DISTRICT_CITY_CENTER', 1, 0),
('BUILDING_A27_CAN_FAB_VERIFIED', 'LOC_A27_ELIGIBILITY_MARKER_NAME',
 'LOC_A27_MARKER_DESCRIPTION', 1, 'DISTRICT_CITY_CENTER', 1, 0);

-- Single marker prerequisite avoids Civ VI's multi-row BuildingPrereqs OR semantics.
-- Gameplay grants BUILDING_A27_CAN_TERAFAB only to cities with an intact Factory
-- (or unique replacement) while the civilization owns no Terafab.
INSERT INTO BuildingPrereqs (Building, PrereqBuilding) VALUES
('BUILDING_A27_TERAFAB', 'BUILDING_A27_CAN_TERAFAB');

-- Chip Supply yields +2 Science (+4 under Frontier Wafers) alongside regional Compute
-- so the fab remains valuable even when Compute approaches its stockpile cap.
INSERT INTO Building_YieldChanges (BuildingType, YieldType, YieldChange) VALUES
('BUILDING_A27_TERAFAB_SUPPLY_1', 'YIELD_SCIENCE', 2),
('BUILDING_A27_TERAFAB_SUPPLY_2', 'YIELD_SCIENCE', 4);

INSERT INTO Modifiers (ModifierId, ModifierType) VALUES
('A27_TERAFAB_SUPPLY_1_COMPUTE', 'MODIFIER_SINGLE_CITY_ADJUST_FREE_RESOURCE_EXTRACTION'),
('A27_TERAFAB_SUPPLY_2_COMPUTE', 'MODIFIER_SINGLE_CITY_ADJUST_FREE_RESOURCE_EXTRACTION'),
('A27_TERAFAB_CORE_PRODUCTION', 'MODIFIER_SINGLE_CITY_ADJUST_BUILDING_PRODUCTION');

INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
('A27_TERAFAB_SUPPLY_1_COMPUTE', 'ResourceType', 'RESOURCE_A27_COMPUTE'),
('A27_TERAFAB_SUPPLY_1_COMPUTE', 'Amount', 1),
('A27_TERAFAB_SUPPLY_2_COMPUTE', 'ResourceType', 'RESOURCE_A27_COMPUTE'),
('A27_TERAFAB_SUPPLY_2_COMPUTE', 'Amount', 2),
('A27_TERAFAB_CORE_PRODUCTION', 'BuildingType', 'BUILDING_A27_COMPUTE_CENTER'),
('A27_TERAFAB_CORE_PRODUCTION', 'Amount', 25);

INSERT INTO BuildingModifiers (BuildingType, ModifierId) VALUES
('BUILDING_A27_TERAFAB_SUPPLY_1', 'A27_TERAFAB_SUPPLY_1_COMPUTE'),
('BUILDING_A27_TERAFAB_SUPPLY_2', 'A27_TERAFAB_SUPPLY_2_COMPUTE'),
('BUILDING_A27_TERAFAB_CORE_DISCOUNT', 'A27_TERAFAB_CORE_PRODUCTION');

-- Post-AGI fab allocation projects (0 Compute cost; completing one replaces the other).
INSERT INTO Projects
    (ProjectType, Name, ShortName, Description, Cost, PrereqTech, PrereqDistrict,
     RequiredBuilding, MaxPlayerInstances, AdvisorType)
VALUES
('PROJECT_A27_FAB_FRONTIER', 'LOC_PROJECT_A27_FAB_FRONTIER_NAME',
 'LOC_PROJECT_A27_FAB_FRONTIER_NAME', 'LOC_PROJECT_A27_FAB_FRONTIER_DESCRIPTION',
 300, 'TECH_ROBOTICS', 'DISTRICT_INDUSTRIAL_ZONE', 'BUILDING_A27_CAN_FAB_FRONTIER',
 NULL, 'ADVISOR_TECHNOLOGY'),
('PROJECT_A27_FAB_VERIFIED', 'LOC_PROJECT_A27_FAB_VERIFIED_NAME',
 'LOC_PROJECT_A27_FAB_VERIFIED_NAME', 'LOC_PROJECT_A27_FAB_VERIFIED_DESCRIPTION',
 300, 'TECH_ROBOTICS', 'DISTRICT_INDUSTRIAL_ZONE', 'BUILDING_A27_CAN_FAB_VERIFIED',
 NULL, 'ADVISOR_TECHNOLOGY');

INSERT INTO ProjectPrereqs (ProjectType, PrereqProjectType, MinimumPlayerInstances) VALUES
('PROJECT_A27_FAB_FRONTIER', 'PROJECT_A27_TRAIN_AGI', 1),
('PROJECT_A27_FAB_VERIFIED', 'PROJECT_A27_TRAIN_AGI', 1);

-- Computer opponents favor the Terafab once they operate a Datacenter Core (enforced
-- via BUILDING_A27_CAN_TERAFAB) and choose their allocation from their selected route.
INSERT INTO AiFavoredItems (ListType, Item, Favored, Value) VALUES
('A27_MajorBuildings', 'BUILDING_A27_TERAFAB', 1, 35),
('A27_MajorProjects', 'PROJECT_A27_FAB_FRONTIER', 1, 55),
('A27_MajorProjects', 'PROJECT_A27_FAB_VERIFIED', 1, 55);
