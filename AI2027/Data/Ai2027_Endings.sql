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
('BUILDING_A27_CAN_CHARTER', 'KIND_BUILDING'),
('BUILDING_A27_SECURED_COMPUTE', 'KIND_BUILDING'),
('BUILDING_A27_LICENSED_COMPUTE', 'KIND_BUILDING'),
('VICTORY_A27_AWARENESS', 'KIND_VICTORY'),
('VICTORY_A27_CURSE', 'KIND_VICTORY'),
('VICTORY_A27_ACCORD', 'KIND_VICTORY');
INSERT INTO Buildings (BuildingType, Name, Description, Cost, PrereqDistrict, InternalOnly)
SELECT Type, 'LOC_' || Type || '_NAME', 'LOC_A27_MARKER_DESCRIPTION', 1, 'DISTRICT_CITY_CENTER', 1
FROM Types WHERE Type IN (SELECT 'BUILDING_A27_CAN_' || Suffix FROM A27_EndingProjects)
OR Type IN ('BUILDING_A27_CAN_CHARTER', 'BUILDING_A27_SECURED_COMPUTE', 'BUILDING_A27_LICENSED_COMPUTE');
INSERT INTO Projects (ProjectType, Name, ShortName, Description, Cost, PrereqTech,
    PrereqDistrict, RequiredBuilding, MaxPlayerInstances, AdvisorType)
SELECT 'PROJECT_A27_' || Suffix, 'LOC_' || 'PROJECT_A27_' || Suffix || '_NAME',
    'LOC_' || 'PROJECT_A27_' || Suffix || '_NAME', 'LOC_' || 'PROJECT_A27_' || Suffix || '_DESCRIPTION',
    Cost, 'TECH_ROBOTICS', 'DISTRICT_A27_DATACENTER', 'BUILDING_A27_CAN_' || Suffix, OnceOnly, 'ADVISOR_TECHNOLOGY'
FROM A27_EndingProjects;
INSERT INTO ProjectPrereqs (ProjectType, PrereqProjectType, MinimumPlayerInstances)
SELECT 'PROJECT_A27_' || Suffix, 'PROJECT_A27_TRAIN_AGI', 1 FROM A27_EndingProjects;
INSERT INTO Project_ResourceCosts (ProjectType, ResourceType, StartProductionCost) VALUES
('PROJECT_A27_NATIONAL_MANDATE', 'RESOURCE_A27_COMPUTE', 15),
('PROJECT_A27_COMPUTE_EXCHANGE', 'RESOURCE_A27_COMPUTE', 15);
INSERT INTO AiFavoredItems (ListType, Item, Favored, Value)
SELECT 'A27_MajorProjects', 'PROJECT_A27_' || Suffix, 1, 80 FROM A27_EndingProjects;
INSERT INTO AiFavoredItems (ListType, Item, Favored, Value) VALUES
('A27_MajorProjects', 'PROJECT_A27_GRANT_AUTONOMY', 1, 80),
('A27_MajorProjects', 'PROJECT_A27_SHUTDOWN', 1, 80),
('A27_MajorProjects', 'PROJECT_A27_RELOCATE_LAB', 1, 80),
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
