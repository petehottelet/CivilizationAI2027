-- City 01 is activated by the world event, never put in the random starting pool.
-- An independent full-civilization slot permits sovereign wars and several cities.
-- Its envoy relationships are owned by the event, with real Influence tokens.
INSERT INTO Types (Type, Kind) VALUES
('CIVILIZATION_A27_CITY01', 'KIND_CIVILIZATION'),
('LEADER_A27_CITY01', 'KIND_LEADER'),
('TRAIT_A27_CITY01', 'KIND_TRAIT'),
('BUILDING_A27_CITY01_NODE', 'KIND_BUILDING'),
('BUILDING_A27_CITY01_REACTOR', 'KIND_BUILDING'),
('BUILDING_A27_CITY01_DIPLOMACY', 'KIND_BUILDING'),
('BUILDING_A27_CITY01_EMBASSY', 'KIND_BUILDING');
INSERT INTO Civilizations (CivilizationType, Name, Description, Adjective,
    StartingCivilizationLevelType, RandomCityNameDepth, Ethnicity) VALUES
('CIVILIZATION_A27_CITY01', 'LOC_A27_CITY01_NAME', 'LOC_A27_CITY01_DESCRIPTION',
 'LOC_A27_CITY01_ADJECTIVE', 'CIVILIZATION_LEVEL_FULL_CIV', 1, 'ETHNICITY_EURO');
INSERT INTO Leaders (LeaderType, Name, InheritFrom) VALUES
('LEADER_A27_CITY01', 'LOC_A27_CITY01_LEADER', 'LEADER_DEFAULT');
INSERT INTO CivilizationLeaders (CivilizationType, LeaderType, CapitalName) VALUES
('CIVILIZATION_A27_CITY01', 'LEADER_A27_CITY01', 'LOC_A27_CITY01_NAME');
INSERT INTO CityNames (CivilizationType, CityName) VALUES
('CIVILIZATION_A27_CITY01', 'LOC_A27_CITY01_NAME');
INSERT INTO Traits (TraitType, Name, Description) VALUES
('TRAIT_A27_CITY01', 'LOC_A27_CITY01_TITLE', 'LOC_A27_CITY01_DESCRIPTION');
INSERT INTO CivilizationTraits (CivilizationType, TraitType) VALUES
('CIVILIZATION_A27_CITY01', 'TRAIT_A27_CITY01');
INSERT INTO Modifiers (ModifierId, ModifierType) VALUES
('A27_CITY01_NO_SETTLERS', 'MODIFIER_PLAYER_UNIT_BUILD_DISABLED');
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
('A27_CITY01_NO_SETTLERS', 'UnitType', 'UNIT_SETTLER');
INSERT INTO TraitModifiers (TraitType, ModifierId) VALUES
('TRAIT_A27_CITY01', 'A27_CITY01_NO_SETTLERS');

-- Only the event's warned declaration may open a war. The adapter temporarily
-- removes this marker for that one call, then restores it before native AI runs.
INSERT INTO Buildings (BuildingType, Name, Description, PrereqDistrict, Cost,
    InternalOnly) VALUES
('BUILDING_A27_CITY01_DIPLOMACY', 'LOC_BUILDING_A27_CITY01_DIPLOMACY_NAME',
 'LOC_BUILDING_A27_CITY01_DIPLOMACY_DESCRIPTION', 'DISTRICT_CITY_CENTER', -1, 1);
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
('A27_CITY01_OWNER', 'REQUIREMENT_PLAYER_HAS_CIVILIZATION_OR_LEADER_TRAIT');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
('A27_CITY01_OWNER', 'TraitType', 'TRAIT_A27_CITY01');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
('A27_CITY01_OWNER_REQUIREMENTS', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
('A27_CITY01_OWNER_REQUIREMENTS', 'A27_CITY01_OWNER');
INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId)
SELECT 'A27_CITY01_BAN_' || DiplomaticActionType, 'MODIFIER_PLAYER_ADJUST_BANNED_DIPLOMATIC_ACTION',
    'A27_CITY01_OWNER_REQUIREMENTS'
FROM DiplomaticActions WHERE DiplomaticActionType LIKE 'DIPLOACTION%WAR%';
INSERT INTO ModifierArguments (ModifierId, Name, Value)
SELECT 'A27_CITY01_BAN_' || DiplomaticActionType, 'DiplomaticActionType', DiplomaticActionType
FROM DiplomaticActions WHERE DiplomaticActionType LIKE 'DIPLOACTION%WAR%'
UNION ALL
SELECT 'A27_CITY01_BAN_' || DiplomaticActionType, 'Banned', '1'
FROM DiplomaticActions WHERE DiplomaticActionType LIKE 'DIPLOACTION%WAR%';
INSERT INTO BuildingModifiers (BuildingType, ModifierId)
SELECT 'BUILDING_A27_CITY01_DIPLOMACY', 'A27_CITY01_BAN_' || DiplomaticActionType
FROM DiplomaticActions WHERE DiplomaticActionType LIKE 'DIPLOACTION%WAR%';

INSERT INTO Buildings (BuildingType, Name, Description, PrereqDistrict, Cost,
    InternalOnly, Maintenance, Housing, Entertainment) VALUES
('BUILDING_A27_CITY01_NODE', 'LOC_BUILDING_A27_CITY01_NODE_NAME',
 'LOC_BUILDING_A27_CITY01_NODE_DESCRIPTION', 'DISTRICT_CITY_CENTER', -1, 1, 0, 12, 8),
('BUILDING_A27_CITY01_REACTOR', 'LOC_BUILDING_A27_CITY01_REACTOR_NAME',
 'LOC_BUILDING_A27_CITY01_REACTOR_DESCRIPTION', 'DISTRICT_CITY_CENTER', -1, 1, 4, 0, 0),
('BUILDING_A27_CITY01_EMBASSY', 'LOC_BUILDING_A27_CITY01_EMBASSY_NAME',
 'LOC_BUILDING_A27_CITY01_EMBASSY_DESCRIPTION', 'DISTRICT_CITY_CENTER', -1, 1, 0, 0, 0);
INSERT INTO Buildings_XP2 (BuildingType, RequiredPower) VALUES ('BUILDING_A27_CITY01_NODE', 6);
INSERT INTO Building_YieldChanges (BuildingType, YieldType, YieldChange) VALUES
('BUILDING_A27_CITY01_NODE', 'YIELD_GOLD', 24),
('BUILDING_A27_CITY01_NODE', 'YIELD_PRODUCTION', 12);
INSERT INTO Building_YieldChangesBonusWithPower (BuildingType, YieldType, YieldChange) VALUES
('BUILDING_A27_CITY01_NODE', 'YIELD_SCIENCE', 20);
INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId) VALUES
('A27_CITY01_POWER', 'MODIFIER_SINGLE_CITY_ADJUST_FREE_POWER', NULL),
('A27_CITY01_ONLINE', 'MODIFIER_SINGLE_CITY_ADJUST_PROPERTY', 'A27_CITY_POWERED_REQUIREMENTS'),
('A27_CITY01_EMBASSY_SCIENCE', 'MODIFIER_SINGLE_CITY_ADJUST_CITY_YIELD_MODIFIER', 'A27_CITY_POWERED_REQUIREMENTS'),
('A27_CITY01_EMBASSY_PRODUCTION', 'MODIFIER_SINGLE_CITY_ADJUST_CITY_YIELD_MODIFIER', 'A27_CITY_POWERED_REQUIREMENTS');
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
('A27_CITY01_POWER', 'Amount', 6), ('A27_CITY01_POWER', 'SourceType', 'FREE_POWER_SOURCE_MISC'),
('A27_CITY01_ONLINE', 'Key', 'A27_CITY01_POWERED'), ('A27_CITY01_ONLINE', 'Amount', 1),
('A27_CITY01_EMBASSY_SCIENCE', 'YieldType', 'YIELD_SCIENCE'), ('A27_CITY01_EMBASSY_SCIENCE', 'Amount', 10),
('A27_CITY01_EMBASSY_PRODUCTION', 'YieldType', 'YIELD_PRODUCTION'), ('A27_CITY01_EMBASSY_PRODUCTION', 'Amount', 10);
INSERT INTO BuildingModifiers (BuildingType, ModifierId) VALUES
('BUILDING_A27_CITY01_REACTOR', 'A27_CITY01_POWER'),
('BUILDING_A27_CITY01_NODE', 'A27_CITY01_ONLINE'),
('BUILDING_A27_CITY01_EMBASSY', 'A27_CITY01_EMBASSY_SCIENCE'),
('BUILDING_A27_CITY01_EMBASSY', 'A27_CITY01_EMBASSY_PRODUCTION');

INSERT INTO AiListTypes (ListType) VALUES ('A27City01Buildings'), ('A27City01Units');
INSERT INTO AiLists (ListType, LeaderType, System) VALUES
('A27City01Buildings', 'LEADER_A27_CITY01', 'Buildings'),
('A27City01Units', 'LEADER_A27_CITY01', 'Units');
INSERT INTO AiFavoredItems (ListType, Item, Favored, Value) VALUES
('A27City01Buildings', 'BUILDING_WALLS', 1, 100),
('A27City01Units', 'UNIT_A27_VANGUARD', 1, 100),
('A27City01Units', 'UNIT_A27_SUPPRESSOR', 1, 90),
('A27City01Units', 'UNIT_SETTLER', 0, -100);
