-- Three additional victories and the production projects that earn them.
CREATE TEMP TABLE A27_EndingProjects (Suffix TEXT, Cost INTEGER, OnceOnly INTEGER);
INSERT INTO A27_EndingProjects VALUES
('SECURE_COMPUTE', 500, NULL), ('NATIONAL_MANDATE', 1000, 1),
('COMPUTE_EXCHANGE', 1000, 1), ('ACCORD_SECRETARIAT', 900, 1),
('OPEN_INSPECTION', 250, NULL), ('VERIFIABLE_ALIGNMENT', 650, NULL);
INSERT INTO Types (Type, Kind)
SELECT 'PROJECT_A27_' || Suffix, 'KIND_PROJECT' FROM A27_EndingProjects
UNION ALL SELECT 'BUILDING_A27_CAN_' || Suffix, 'KIND_BUILDING' FROM A27_EndingProjects;
INSERT INTO Types (Type, Kind) VALUES
('PROJECT_A27_ORBITAL_PROOF_RELAY', 'KIND_PROJECT'),
('BUILDING_A27_CAN_ORBITAL_PROOF_RELAY', 'KIND_BUILDING'),
('BUILDING_A27_CAN_CHARTER', 'KIND_BUILDING'),
('BUILDING_A27_SECURED_COMPUTE', 'KIND_BUILDING'),
('BUILDING_A27_LICENSED_COMPUTE', 'KIND_BUILDING'),
('VICTORY_A27_AWARENESS', 'KIND_VICTORY'),
('VICTORY_A27_CURSE', 'KIND_VICTORY'),
('VICTORY_A27_ACCORD', 'KIND_VICTORY');
INSERT INTO Buildings (BuildingType, Name, Description, Cost, PrereqDistrict, InternalOnly)
SELECT Type, 'LOC_' || Type || '_NAME', 'LOC_A27_MARKER_DESCRIPTION', 1, 'DISTRICT_CITY_CENTER', 1
FROM Types WHERE Type IN (SELECT 'BUILDING_A27_CAN_' || Suffix FROM A27_EndingProjects)
OR Type IN ('BUILDING_A27_CAN_CHARTER', 'BUILDING_A27_CAN_ORBITAL_PROOF_RELAY', 'BUILDING_A27_SECURED_COMPUTE', 'BUILDING_A27_LICENSED_COMPUTE');
INSERT INTO Projects (ProjectType, Name, ShortName, Description, Cost, PrereqTech,
    PrereqDistrict, RequiredBuilding, MaxPlayerInstances, AdvisorType)
SELECT 'PROJECT_A27_' || Suffix, 'LOC_' || 'PROJECT_A27_' || Suffix || '_NAME',
    'LOC_' || 'PROJECT_A27_' || Suffix || '_NAME', 'LOC_' || 'PROJECT_A27_' || Suffix || '_DESCRIPTION',
    Cost, 'TECH_ROBOTICS', 'DISTRICT_A27_DATACENTER', 'BUILDING_A27_CAN_' || Suffix, OnceOnly, 'ADVISOR_TECHNOLOGY'
FROM A27_EndingProjects;
-- Offworld Mission Spaceport relay: shortens the civ's AI ending hold by 1 Standard turn (min 6)
-- at the cost of +5 Exposure; buildable up to three times while any AI ending is enabled.
INSERT INTO Projects (ProjectType, Name, ShortName, Description, Cost, PrereqTech,
    PrereqDistrict, RequiredBuilding, MaxPlayerInstances, AdvisorType, SpaceRace)
VALUES ('PROJECT_A27_ORBITAL_PROOF_RELAY', 'LOC_PROJECT_A27_ORBITAL_PROOF_RELAY_NAME',
    'LOC_PROJECT_A27_ORBITAL_PROOF_RELAY_NAME', 'LOC_PROJECT_A27_ORBITAL_PROOF_RELAY_DESCRIPTION',
    600, 'TECH_OFFWORLD_MISSION', 'DISTRICT_SPACEPORT', 'BUILDING_A27_CAN_ORBITAL_PROOF_RELAY',
    3, 'ADVISOR_TECHNOLOGY', 1);
INSERT INTO ProjectPrereqs (ProjectType, PrereqProjectType, MinimumPlayerInstances)
SELECT 'PROJECT_A27_' || Suffix, 'PROJECT_A27_TRAIN_AGI', 1 FROM A27_EndingProjects;
INSERT INTO Project_ResourceCosts (ProjectType, ResourceType, StartProductionCost) VALUES
('PROJECT_A27_NATIONAL_MANDATE', 'RESOURCE_A27_COMPUTE', 15),
('PROJECT_A27_COMPUTE_EXCHANGE', 'RESOURCE_A27_COMPUTE', 15);
INSERT INTO AiFavoredItems (ListType, Item, Favored, Value)
SELECT 'A27_MajorProjects', 'PROJECT_A27_' || Suffix, 1, 80 FROM A27_EndingProjects;
INSERT INTO AiFavoredItems (ListType, Item, Favored, Value) VALUES
('A27_MajorProjects', 'PROJECT_A27_ORBITAL_PROOF_RELAY', 1, 70),
('A27_MajorProjects', 'PROJECT_A27_GRANT_AUTONOMY', 1, 80),
('A27_MajorProjects', 'PROJECT_A27_SHUTDOWN', 1, 80),
('A27_MajorProjects', 'PROJECT_A27_RELOCATE_LAB', 1, 80),
('A27_MajorDistricts', 'DISTRICT_A27_BROADCAST_ARRAY', 1, 70),
('A27_MajorBuildings', 'BUILDING_A27_TRANSMISSION_CENTER', 1, 70);
UPDATE Projects SET RequiredBuilding = 'BUILDING_A27_CAN_CHARTER' WHERE ProjectType = 'PROJECT_A27_CHARTER';

-- Benefits exist only while the gameplay-owned marker remains present.
INSERT INTO Modifiers (ModifierId, ModifierType) VALUES
('A27_SECURED_PRODUCTION', 'MODIFIER_SINGLE_CITY_ADJUST_CITY_YIELD_MODIFIER'),
('A27_LICENSED_PRODUCTION', 'MODIFIER_SINGLE_CITY_ADJUST_CITY_YIELD_MODIFIER'),
('A27_LICENSED_SCIENCE', 'MODIFIER_SINGLE_CITY_ADJUST_CITY_YIELD_MODIFIER');
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
('A27_SECURED_PRODUCTION', 'YieldType', 'YIELD_PRODUCTION'), ('A27_SECURED_PRODUCTION', 'Amount', 15),
('A27_LICENSED_PRODUCTION', 'YieldType', 'YIELD_PRODUCTION'), ('A27_LICENSED_PRODUCTION', 'Amount', 15),
('A27_LICENSED_SCIENCE', 'YieldType', 'YIELD_SCIENCE'), ('A27_LICENSED_SCIENCE', 'Amount', 15);
INSERT INTO BuildingModifiers (BuildingType, ModifierId) VALUES
('BUILDING_A27_SECURED_COMPUTE', 'A27_SECURED_PRODUCTION'),
('BUILDING_A27_LICENSED_COMPUTE', 'A27_LICENSED_PRODUCTION'),
('BUILDING_A27_LICENSED_COMPUTE', 'A27_LICENSED_SCIENCE');

INSERT INTO Victories (VictoryType, Name, Blurb, Description, Icon, RequirementSetId,
    EnabledByDefault, CriticalPercentage, RequiresMultipleTeams)
SELECT Type, 'LOC_' || Type || '_NAME', 'LOC_' || Type || '_BLURB', 'LOC_' || Type || '_DESCRIPTION',
    'ICON_' || Type, 'A27_VICTORY_MANUAL_ONLY', 1, 90, 0
FROM Types WHERE Type IN ('VICTORY_A27_AWARENESS', 'VICTORY_A27_CURSE', 'VICTORY_A27_ACCORD');
DROP TABLE A27_EndingProjects;

-- Native victory strategies for all five AI race endings, sharing one set of
-- ordinary research and production priority lists so science-minded opponents
-- still have an active late-game victory strategy while Science Victory is off.
INSERT INTO Strategies (StrategyType, VictoryType, NumConditionsNeeded) VALUES
('VICTORY_STRATEGY_A27_INTELLIGENCE', 'VICTORY_A27_INTELLIGENCE', 3),
('VICTORY_STRATEGY_A27_AWARENESS', 'VICTORY_A27_AWARENESS', 3),
('VICTORY_STRATEGY_A27_CURSE', 'VICTORY_A27_CURSE', 3),
('VICTORY_STRATEGY_A27_AUTOPIA', 'VICTORY_A27_AUTOPIA', 3),
('VICTORY_STRATEGY_A27_ACCORD', 'VICTORY_A27_ACCORD', 3);

CREATE TEMP TABLE A27_StrategyConditionTemplates (
    ConditionFunction TEXT,
    ThresholdValue INTEGER,
    Disqualifier INTEGER
);
INSERT INTO A27_StrategyConditionTemplates VALUES
('Is Industrial', 0, 0),
('Good Tech City', 2, 0),
('Has Tech Lead', 33, 0),
('Lags Military', 25, 0),
('Has Science Wonders', 1, 0),
('Is Not Major', 0, 1);

INSERT INTO StrategyConditions (StrategyType, ConditionFunction, ThresholdValue, Disqualifier)
SELECT s.StrategyType, c.ConditionFunction, c.ThresholdValue, c.Disqualifier
FROM Strategies s
CROSS JOIN A27_StrategyConditionTemplates c
WHERE s.StrategyType LIKE 'VICTORY_STRATEGY_A27_%';
DROP TABLE A27_StrategyConditionTemplates;

INSERT INTO AiListTypes (ListType) VALUES
('A27_AiRaceYields'),
('A27_AiRaceDistricts'),
('A27_AiRaceBuildings'),
('A27_AiRaceTechnologies'),
('A27_AiRaceProjects');

INSERT INTO AiLists (ListType, LeaderType, System) VALUES
('A27_AiRaceYields', NULL, 'Yields'),
('A27_AiRaceDistricts', NULL, 'Districts'),
('A27_AiRaceBuildings', NULL, 'Buildings'),
('A27_AiRaceTechnologies', NULL, 'Technologies'),
('A27_AiRaceProjects', NULL, 'Projects');

-- Scale every shared A27_AiRace* list to 1/5 of its target weight because all 5
-- VICTORY_STRATEGY_A27_* strategies attach these lists simultaneously (preventing 5x
-- additive stacking: e.g. 5 * 10 = +50 Science, 5 * 6 = +30 Datacenter, 5 * 7 = +35 AI stages).
INSERT INTO AiFavoredItems (ListType, Item, Favored, Value) VALUES
('A27_AiRaceYields', 'YIELD_SCIENCE', 1, 10),
('A27_AiRaceDistricts', 'DISTRICT_CAMPUS', 1, 6),
('A27_AiRaceDistricts', 'DISTRICT_INDUSTRIAL_ZONE', 1, 5),
('A27_AiRaceDistricts', 'DISTRICT_A27_DATACENTER', 1, 6),
('A27_AiRaceBuildings', 'BUILDING_A27_COMPUTE_CENTER', 1, 7),
('A27_AiRaceBuildings', 'BUILDING_RESEARCH_LAB', 1, 5),
('A27_AiRaceBuildings', 'BUILDING_FACTORY', 1, 5),
('A27_AiRaceTechnologies', 'TECH_ELECTRICITY', 1, 5),
('A27_AiRaceTechnologies', 'TECH_COMPUTERS', 1, 6),
('A27_AiRaceTechnologies', 'TECH_TELECOMMUNICATIONS', 1, 6),
('A27_AiRaceTechnologies', 'TECH_ROBOTICS', 1, 7),
('A27_AiRaceTechnologies', 'TECH_ADVANCED_AI', 1, 7),
('A27_AiRaceProjects', 'PROJECT_A27_TRAIN_AI', 1, 7),
('A27_AiRaceProjects', 'PROJECT_A27_TRAIN_AGENTIC', 1, 7),
('A27_AiRaceProjects', 'PROJECT_A27_TRAIN_AGI', 1, 7),
('A27_AiRaceProjects', 'PROJECT_A27_TRAIN_SI', 1, 7);

-- Treat the five defining AI victory projects like the training milestones.
-- Native project bonuses apply equally to every civilization. Routine safety
-- work and repeatable services retain their ordinary production costs.
UPDATE Projects SET SpaceRace = 1 WHERE ProjectType IN (
    'PROJECT_A27_CHARTER', 'PROJECT_A27_NATIONAL_MANDATE',
    'PROJECT_A27_COMPUTE_EXCHANGE', 'PROJECT_A27_GRANT_AUTONOMY',
    'PROJECT_A27_ACCORD_SECRETARIAT'
);

-- Each opponent's selected route and city eligibility still gate these choices.
INSERT INTO AiFavoredItems (ListType, Item, Favored, Value)
SELECT 'A27_AiRaceProjects', ProjectType, 1, 7 FROM Projects WHERE ProjectType IN (
    'PROJECT_A27_CHARTER', 'PROJECT_A27_NATIONAL_MANDATE',
    'PROJECT_A27_COMPUTE_EXCHANGE', 'PROJECT_A27_GRANT_AUTONOMY',
    'PROJECT_A27_ACCORD_SECRETARIAT', 'PROJECT_A27_AUDIT',
    'PROJECT_A27_SECURE_COMPUTE', 'PROJECT_A27_PUBLIC_DEPLOYMENT',
    'PROJECT_A27_OPEN_INSPECTION', 'PROJECT_A27_VERIFIABLE_ALIGNMENT',
    'PROJECT_A27_CONTAINMENT', 'PROJECT_A27_RELOCATE_LAB'
);

-- Favor native power plants when present in the loaded ruleset so AI powers its 6-Power Cores.
INSERT INTO AiFavoredItems (ListType, Item, Favored, Value)
SELECT 'A27_AiRaceBuildings', BuildingType, 1, 6
FROM Buildings
WHERE BuildingType IN (
    'BUILDING_COAL_POWER_PLANT',
    'BUILDING_FOSSIL_FUEL_POWER_PLANT',
    'BUILDING_POWER_PLANT'
);
INSERT INTO AiFavoredItems (ListType, Item, Favored, Value)
SELECT 'A27_MajorBuildings', BuildingType, 1, 65
FROM Buildings
WHERE BuildingType IN (
    'BUILDING_COAL_POWER_PLANT',
    'BUILDING_FOSSIL_FUEL_POWER_PLANT',
    'BUILDING_POWER_PLANT'
);

INSERT INTO Strategy_Priorities (StrategyType, ListType)
SELECT s.StrategyType, l.ListType
FROM Strategies s
CROSS JOIN AiListTypes l
WHERE s.StrategyType LIKE 'VICTORY_STRATEGY_A27_%'
  AND l.ListType LIKE 'A27_AiRace%';
