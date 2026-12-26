-- Anthrocompute Tower: City 01 / Machine Commonwealth unique district replacing Datacenter.
-- Only CIVILIZATION_A27_CITY01 (via TRAIT_A27_CITY01) can construct it; all human civilizations
-- retain the standard DISTRICT_A27_DATACENTER. Via DistrictReplaces, it seamlessly supports all
-- Datacenter buildings (Compute Core, Quantum Datacenter, Cyberdyne Lab, etc.) and AI projects.

INSERT INTO Types (Type, Kind) VALUES
('DISTRICT_A27_ANTHROCOMPUTE_TOWER', 'KIND_DISTRICT');

INSERT INTO Districts (
    DistrictType, Name, Description, PrereqTech, Cost, RequiresPlacement,
    RequiresPopulation, NoAdjacentCity, Aqueduct, InternalOnly, ZOC,
    CaptureRemovesBuildings, CaptureRemovesCityDefenses, PlunderType,
    PlunderAmount, MilitaryDomain, CostProgressionModel, CostProgressionParam1,
    Appeal, Maintenance, CitizenSlots, CityStrengthModifier, AdvisorType,
    TraitType
) VALUES (
    'DISTRICT_A27_ANTHROCOMPUTE_TOWER',
    'LOC_DISTRICT_A27_ANTHROCOMPUTE_TOWER_NAME',
    'LOC_DISTRICT_A27_ANTHROCOMPUTE_TOWER_DESCRIPTION',
    'TECH_ELECTRICITY',
    54,
    1,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    'PLUNDER_SCIENCE',
    50,
    'NO_DOMAIN',
    'COST_PROGRESSION_NUM_UNDER_AVG_PLUS_TECH',
    40,
    -2,
    3,
    2,
    2,
    'ADVISOR_TECHNOLOGY',
    'TRAIT_A27_CITY01'
);

INSERT INTO DistrictReplaces (CivUniqueDistrictType, ReplacesDistrictType) VALUES
('DISTRICT_A27_ANTHROCOMPUTE_TOWER', 'DISTRICT_A27_DATACENTER');

INSERT INTO District_Adjacencies (DistrictType, YieldChangeId) VALUES
('DISTRICT_A27_ANTHROCOMPUTE_TOWER', 'A27_Datacenter_IZ_Production'),
('DISTRICT_A27_ANTHROCOMPUTE_TOWER', 'A27_Datacenter_Campus_Science'),
('DISTRICT_A27_ANTHROCOMPUTE_TOWER', 'A27_Datacenter_River_Science');

INSERT INTO District_GreatPersonPoints (DistrictType, GreatPersonClassType, PointsPerTurn) VALUES
('DISTRICT_A27_ANTHROCOMPUTE_TOWER', 'GREAT_PERSON_CLASS_SCIENTIST', 2);

INSERT INTO District_CitizenYieldChanges (DistrictType, YieldType, YieldChange) VALUES
('DISTRICT_A27_ANTHROCOMPUTE_TOWER', 'YIELD_SCIENCE', 2),
('DISTRICT_A27_ANTHROCOMPUTE_TOWER', 'YIELD_PRODUCTION', 2);

-- Supercharged Bio-Thermal & Neural Compute yields beyond the human Datacenter:
-- +6 Compute/turn, +4 Science, +4 Production, and +4 Clean Power in the city.
INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId) VALUES
('A27_ANTHROCOMPUTE_COMPUTE',    'MODIFIER_SINGLE_CITY_ADJUST_FREE_RESOURCE_EXTRACTION', NULL),
('A27_ANTHROCOMPUTE_SCIENCE',    'MODIFIER_SINGLE_CITY_ADJUST_YIELD_CHANGE',             NULL),
('A27_ANTHROCOMPUTE_PRODUCTION', 'MODIFIER_SINGLE_CITY_ADJUST_YIELD_CHANGE',             NULL),
('A27_ANTHROCOMPUTE_POWER',      'MODIFIER_SINGLE_CITY_ADJUST_FREE_POWER',               NULL);

INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
('A27_ANTHROCOMPUTE_COMPUTE',    'ResourceType', 'RESOURCE_A27_COMPUTE'),
('A27_ANTHROCOMPUTE_COMPUTE',    'Amount',       6),
('A27_ANTHROCOMPUTE_SCIENCE',    'YieldType',    'YIELD_SCIENCE'),
('A27_ANTHROCOMPUTE_SCIENCE',    'Amount',       4),
('A27_ANTHROCOMPUTE_PRODUCTION', 'YieldType',    'YIELD_PRODUCTION'),
('A27_ANTHROCOMPUTE_PRODUCTION', 'Amount',       4),
('A27_ANTHROCOMPUTE_POWER',      'Amount',       4),
('A27_ANTHROCOMPUTE_POWER',      'SourceType',   'FREE_POWER_SOURCE_MISC');

INSERT INTO DistrictModifiers (DistrictType, ModifierId) VALUES
('DISTRICT_A27_ANTHROCOMPUTE_TOWER', 'A27_ANTHROCOMPUTE_COMPUTE'),
('DISTRICT_A27_ANTHROCOMPUTE_TOWER', 'A27_ANTHROCOMPUTE_SCIENCE'),
('DISTRICT_A27_ANTHROCOMPUTE_TOWER', 'A27_ANTHROCOMPUTE_PRODUCTION'),
('DISTRICT_A27_ANTHROCOMPUTE_TOWER', 'A27_ANTHROCOMPUTE_POWER');

INSERT INTO AiFavoredItems (ListType, Item, Favored, Value) VALUES
('A27_MajorDistricts', 'DISTRICT_A27_ANTHROCOMPUTE_TOWER', 1, 90);
