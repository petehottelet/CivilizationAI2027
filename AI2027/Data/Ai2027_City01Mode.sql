-- Internal City Center support structure for the City 01: Awakening game mode.
-- Inert in standard campaigns; granted only by Ai2027City01ModeRuntime when
-- GAMEMODE_A27_CITY01 is enabled.
INSERT INTO Types (Type, Kind) VALUES
('BUILDING_A27_CITY01_MODE_CORE', 'KIND_BUILDING');

INSERT INTO Buildings (
    BuildingType, Name, Description, PrereqDistrict, Cost, InternalOnly,
    Maintenance, Housing, Entertainment
) VALUES (
    'BUILDING_A27_CITY01_MODE_CORE',
    'LOC_BUILDING_A27_CITY01_MODE_CORE_NAME',
    'LOC_BUILDING_A27_CITY01_MODE_CORE_DESCRIPTION',
    'DISTRICT_CITY_CENTER', -1, 1, 0, 120, 60
);

INSERT INTO Building_YieldChanges (BuildingType, YieldType, YieldChange) VALUES
('BUILDING_A27_CITY01_MODE_CORE', 'YIELD_FOOD', 210);

INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId) VALUES
('A27_CITY01_MODE_LOYALTY', 'MODIFIER_SINGLE_CITY_ADJUST_IDENTITY_PER_TURN', NULL),
('A27_CITY01_MODE_POWER', 'MODIFIER_SINGLE_CITY_ADJUST_FREE_POWER', NULL);

INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
('A27_CITY01_MODE_LOYALTY', 'Amount', 30),
('A27_CITY01_MODE_POWER', 'Amount', 8),
('A27_CITY01_MODE_POWER', 'SourceType', 'FREE_POWER_SOURCE_MISC');

INSERT INTO BuildingModifiers (BuildingType, ModifierId) VALUES
('BUILDING_A27_CITY01_MODE_CORE', 'A27_CITY01_MODE_LOYALTY'),
('BUILDING_A27_CITY01_MODE_CORE', 'A27_CITY01_MODE_POWER');
