-- Conditional gameplay rules loaded ONLY when the City 01: Awakening game mode
-- (GAMEMODE_A27_CITY01 = 1) is enabled in game setup.
--
-- 1. In this mode, City 01 starts directly at AGI (Stage 3) and rival empires
--    begin at Applied/Agentic AI without having manually incremented C++ project
--    completion counters. Lua eligibility markers (BUILDING_A27_CAN_*) continue
--    to enforce every stage, lab, power, and breakthrough prerequisite.
DELETE FROM ProjectPrereqs
WHERE PrereqProjectType IN (
    'PROJECT_A27_TRAIN_AI',
    'PROJECT_A27_TRAIN_AGENTIC',
    'PROJECT_A27_TRAIN_AGI',
    'PROJECT_A27_DEVELOP_LLM',
    'PROJECT_A27_REASONING_MODELS',
    'PROJECT_A27_LONG_AGENTS',
    'PROJECT_A27_SOFTWARE_FACTORY'
);

-- 2. Allow the human City 01 player (regardless of chosen leader slot) to train
--    the Zero One Archon once they advance to Superintelligence and unlock
--    BUILDING_A27_CITY01_WAR_FOUNDRY. Unit_BuildingPrereqs keeps it exclusive to
--    City 01's powered War Foundries.
UPDATE Units
SET TraitType = NULL
WHERE UnitType = 'UNIT_A27_ZERO_ONE_ARCHON';
