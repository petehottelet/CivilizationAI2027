-- Conditional gameplay rules loaded ONLY when the City 01: Awakening game mode
-- (GAMEMODE_A27_CITY01 = 1) is enabled in game setup.
--
-- 1. In this mode, City 01 starts directly at Superintelligence (Stage 4) and
--    rival empires begin at Applied/Agentic AI without having manually
--    incremented C++ project completion counters. Lua eligibility markers
--    (BUILDING_A27_CAN_*) continue to enforce every stage, lab, power, and
--    breakthrough prerequisite.
DELETE FROM ProjectPrereqs
WHERE PrereqProjectType IN (
    'PROJECT_A27_TRAIN_AI',
    'PROJECT_A27_TRAIN_AGENTIC',
    'PROJECT_A27_TRAIN_AGI',
    'PROJECT_A27_TRAIN_SI',
    'PROJECT_A27_DEVELOP_LLM',
    'PROJECT_A27_REASONING_MODELS',
    'PROJECT_A27_LONG_AGENTS',
    'PROJECT_A27_SOFTWARE_FACTORY'
);

-- 2. Keep UNIT_A27_ZERO_ONE_ARCHON on TRAIT_A27_CITY01 so it displays cleanly
--    on the Loading Screen Features & Abilities list for City 01 / Overseer,
--    while keeping the Kaiju Form trainable via War Foundry without duplicating
--    an extra unit slot on the Loading Screen.
UPDATE Units
SET TraitType = NULL
WHERE UnitType = 'UNIT_A27_MECHAGODZILLA';

-- The ordinary power property is attached to Datacenter Cores. A powered
-- satellite without a Datacenter is also eligible in Awakening. Observe the
-- Genesis Core owner's cities with the same reversible native requirement.
INSERT INTO Types (Type, Kind)
VALUES ('MODIFIER_A27_AWAKENING_CITY_POWER', 'KIND_MODIFIER');
INSERT INTO DynamicModifiers (ModifierType, CollectionType, EffectType)
VALUES ('MODIFIER_A27_AWAKENING_CITY_POWER', 'COLLECTION_PLAYER_CITIES', 'EFFECT_ADJUST_CITY_PROPERTY');
INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId)
VALUES ('A27_AWAKENING_GRID', 'MODIFIER_A27_AWAKENING_CITY_POWER', 'A27_CITY_POWERED_REQUIREMENTS');
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
('A27_AWAKENING_GRID', 'Key', 'A27_AWAKENING_POWERED'),
('A27_AWAKENING_GRID', 'Amount', 1);
INSERT INTO BuildingModifiers (BuildingType, ModifierId)
VALUES ('BUILDING_A27_CITY01_MODE_CORE', 'A27_AWAKENING_GRID');

-- CALENDAR_STANDARD_FROM_START_ERA reads the selected era's Year. Keep
-- every starting era's gameplay bonuses intact while dating the awakening.
UPDATE StartEras SET Year = 2027;

-- Six months per turn. Collapse the historical intervals first because
-- repeated turn counts would collide in the GameSpeed_Turns primary key.
CREATE TEMP TABLE A27_AwakeningTurns AS
SELECT GameSpeedType, SUM(TurnsPerIncrement) AS TotalTurns
FROM GameSpeed_Turns
GROUP BY GameSpeedType;

DELETE FROM GameSpeed_Turns;
INSERT INTO GameSpeed_Turns (GameSpeedType, MonthIncrement, TurnsPerIncrement)
SELECT GameSpeedType, 6, TotalTurns FROM A27_AwakeningTurns;
DROP TABLE A27_AwakeningTurns;
