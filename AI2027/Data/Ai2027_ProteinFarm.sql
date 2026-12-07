-- Gathering Storm data for the Protein Farm district and its internal cultivation core.
-- The internal core is supplied at district completion by Ai2027ProteinFarmRuntime.lua;
-- it is never a second purchase or buildable item.
INSERT INTO Types (Type, Kind) VALUES
    ('DISTRICT_A27_PROTEIN_FARM', 'KIND_DISTRICT'),
    ('BUILDING_A27_PROTEIN_FARM_CORE', 'KIND_BUILDING');

INSERT INTO Districts
    (DistrictType, Name, Description, PrereqTech, Cost, RequiresPlacement,
     RequiresPopulation, OnePerCity, NoAdjacentCity, Aqueduct, InternalOnly, ZOC,
     CaptureRemovesBuildings, CaptureRemovesCityDefenses, PlunderType, PlunderAmount,
     MilitaryDomain, CostProgressionModel, CostProgressionParam1, Appeal,
     Maintenance, CitizenSlots, CityStrengthModifier, AdvisorType)
VALUES
    ('DISTRICT_A27_PROTEIN_FARM', 'LOC_DISTRICT_A27_PROTEIN_FARM_NAME',
     'LOC_DISTRICT_A27_PROTEIN_FARM_DESCRIPTION', 'TECH_CHEMISTRY', 54, 1,
     0, 1, 0, 0, 0, 0, 0, 0, 'PLUNDER_GOLD', 50, 'NO_DOMAIN',
     'COST_PROGRESSION_NUM_UNDER_AVG_PLUS_TECH', 40, -1, 3, 0, 0, 'ADVISOR_GENERIC');

INSERT INTO Buildings
    (BuildingType, Name, Description, PrereqDistrict, Cost, Maintenance,
     InternalOnly, AdvisorType)
VALUES
    ('BUILDING_A27_PROTEIN_FARM_CORE', 'LOC_BUILDING_A27_PROTEIN_FARM_CORE_NAME',
     'LOC_BUILDING_A27_PROTEIN_FARM_CORE_DESCRIPTION', 'DISTRICT_A27_PROTEIN_FARM',
     1, 0, 1, 'ADVISOR_GENERIC');

INSERT INTO Buildings_XP2 (BuildingType, RequiredPower)
VALUES ('BUILDING_A27_PROTEIN_FARM_CORE', 2);

INSERT INTO Building_YieldChanges (BuildingType, YieldType, YieldChange)
VALUES ('BUILDING_A27_PROTEIN_FARM_CORE', 'YIELD_FOOD', 4);

INSERT INTO Building_YieldChangesBonusWithPower (BuildingType, YieldType, YieldChange)
VALUES ('BUILDING_A27_PROTEIN_FARM_CORE', 'YIELD_FOOD', 4);

-- Native power bridge so gameplay scripts can evaluate Protein Farm power without UI-only CityPower.
INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId) VALUES
('A27_PROTEIN_FARM_POWER_PROPERTY', 'MODIFIER_SINGLE_CITY_ADJUST_PROPERTY', 'A27_CITY_POWERED_REQUIREMENTS');
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
('A27_PROTEIN_FARM_POWER_PROPERTY', 'Key', 'A27_PROTEIN_FARM_POWERED'),
('A27_PROTEIN_FARM_POWER_PROPERTY', 'Amount', 1);
INSERT INTO BuildingModifiers (BuildingType, ModifierId) VALUES
('BUILDING_A27_PROTEIN_FARM_CORE', 'A27_PROTEIN_FARM_POWER_PROPERTY');

-- Sensible Food-oriented district build preference for major civilizations.
INSERT INTO AiListTypes (ListType) VALUES ('A27_ProteinFarmDistricts');
INSERT INTO AiLists (ListType, LeaderType, System) VALUES
    ('A27_ProteinFarmDistricts', 'TRAIT_LEADER_MAJOR_CIV', 'Districts');
INSERT INTO AiFavoredItems (ListType, Item, Favored, Value) VALUES
    ('A27_ProteinFarmDistricts', 'DISTRICT_A27_PROTEIN_FARM', 1, 50);

-- No district citizen yields: Food is automatic, not specialist-dependent.
-- No district adjacency, Compute cost, AI-stage or public-deployment modifiers.
