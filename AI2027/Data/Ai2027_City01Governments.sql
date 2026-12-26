-- Exclusive Tier-4 Government for City 01 / The Machine Commonwealth.
-- Strictly gated behind an unresearchable internal civic (Cost = -1) granted
-- exclusively to CIVILIZATION_A27_CITY01 at Turn 1 via GameplayScripts.
-- Human civilizations cannot research or unlock GOVERNMENT_A27_MACHINE_CONSENSUS
-- and continue unlocking GOVERNMENT_SYNTHETIC_TECHNOCRACY normally.

INSERT INTO Types (Type, Kind) VALUES
('CIVIC_A27_MACHINE_CONSENSUS', 'KIND_CIVIC'),
('GOVERNMENT_A27_MACHINE_CONSENSUS', 'KIND_GOVERNMENT');

INSERT INTO Civics (CivicType, Name, Description, EraType, Cost, UITreeRow, AdvisorType) VALUES
('CIVIC_A27_MACHINE_CONSENSUS',
 'LOC_CIVIC_A27_MACHINE_CONSENSUS_NAME',
 'LOC_CIVIC_A27_MACHINE_CONSENSUS_DESCRIPTION',
 'ERA_FUTURE', -1, 0, 'ADVISOR_GENERIC');

INSERT INTO Civics_XP2 (CivicType, RandomPrereqs, HiddenUntilPrereqComplete) VALUES
('CIVIC_A27_MACHINE_CONSENSUS', 0, 1);

INSERT INTO Governments (
    GovernmentType, Name, PrereqCivic,
    InherentBonusDesc, AccumulatedBonusShortDesc, AccumulatedBonusDesc,
    BonusType, OtherGovernmentIntolerance,
    InfluencePointsPerTurn, InfluencePointsThreshold, InfluenceTokensPerThreshold,
    Tier
) VALUES (
    'GOVERNMENT_A27_MACHINE_CONSENSUS',
    'LOC_GOVERNMENT_A27_MACHINE_CONSENSUS_NAME',
    'CIVIC_A27_MACHINE_CONSENSUS',
    'LOC_GOVT_INHERENT_BONUS_A27_MACHINE_CONSENSUS',
    'LOC_GOVT_ACCUMULATED_BONUS_BRIEF_A27_MACHINE_CONSENSUS',
    'LOC_GOVT_ACCUMULATED_BONUS_BRIEF_A27_MACHINE_CONSENSUS',
    'GOVERNMENTBONUS_OVERALL_PRODUCTION',
    -20, 9, 250, 4, 'Tier4'
);

INSERT INTO Governments_XP2 (GovernmentType, Favor) VALUES
('GOVERNMENT_A27_MACHINE_CONSENSUS', 4);

-- 8 Policy Slots (Tier 4): 2 Military, 2 Economic, 1 Diplomatic, 3 Wildcard.
INSERT INTO Government_SlotCounts (GovernmentType, GovernmentSlotType, NumSlots) VALUES
('GOVERNMENT_A27_MACHINE_CONSENSUS', 'SLOT_MILITARY', 2),
('GOVERNMENT_A27_MACHINE_CONSENSUS', 'SLOT_ECONOMIC', 2),
('GOVERNMENT_A27_MACHINE_CONSENSUS', 'SLOT_DIPLOMATIC', 1),
('GOVERNMENT_A27_MACHINE_CONSENSUS', 'SLOT_WILDCARD', 3);

-- Inherent Machine Bonuses (no human -10% Tourism penalty):
--   +3 clean Power in all cities
--   +30% Production toward all City Projects
--   +20% Production toward all robotic units (CLASS_A27_ROBOT)
INSERT INTO Modifiers (ModifierId, ModifierType) VALUES
('A27_MACHINE_CONSENSUS_CITY_POWER', 'MODIFIER_PLAYER_CITIES_ADJUST_FREE_POWER'),
('A27_MACHINE_CONSENSUS_PROJECT_PRODUCTION', 'MODIFIER_PLAYER_CITIES_ADJUST_ALL_PROJECTS_PRODUCTION');

INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
('A27_MACHINE_CONSENSUS_CITY_POWER', 'Amount', 3),
('A27_MACHINE_CONSENSUS_CITY_POWER', 'SourceType', 'FREE_POWER_SOURCE_MISC'),
('A27_MACHINE_CONSENSUS_PROJECT_PRODUCTION', 'Amount', 30);

INSERT INTO GovernmentModifiers (GovernmentType, ModifierId) VALUES
('GOVERNMENT_A27_MACHINE_CONSENSUS', 'A27_MACHINE_CONSENSUS_CITY_POWER'),
('GOVERNMENT_A27_MACHINE_CONSENSUS', 'A27_MACHINE_CONSENSUS_PROJECT_PRODUCTION');

INSERT INTO Modifiers (ModifierId, ModifierType)
SELECT DISTINCT 'A27_MACHINE_CONSENSUS_ROBOT_PROD_' || tt.Type,
       'MODIFIER_PLAYER_CITIES_ADJUST_UNIT_PRODUCTION'
FROM TypeTags tt
JOIN Units u ON u.UnitType = tt.Type
WHERE tt.Tag = 'CLASS_A27_ROBOT';

INSERT INTO ModifierArguments (ModifierId, Name, Value)
SELECT DISTINCT 'A27_MACHINE_CONSENSUS_ROBOT_PROD_' || tt.Type, 'UnitType', tt.Type
FROM TypeTags tt
JOIN Units u ON u.UnitType = tt.Type
WHERE tt.Tag = 'CLASS_A27_ROBOT'
UNION ALL
SELECT DISTINCT 'A27_MACHINE_CONSENSUS_ROBOT_PROD_' || tt.Type, 'Amount', 20
FROM TypeTags tt
JOIN Units u ON u.UnitType = tt.Type
WHERE tt.Tag = 'CLASS_A27_ROBOT';

INSERT INTO GovernmentModifiers (GovernmentType, ModifierId)
SELECT DISTINCT 'GOVERNMENT_A27_MACHINE_CONSENSUS',
       'A27_MACHINE_CONSENSUS_ROBOT_PROD_' || tt.Type
FROM TypeTags tt
JOIN Units u ON u.UnitType = tt.Type
WHERE tt.Tag = 'CLASS_A27_ROBOT';

-- Barbarians may only field units up through the Modern Era: NEVER any AI 2027
-- robotic/custom unit (UNIT_A27_*) and NEVER Atomic, Information, or Future Era units.
UPDATE Units
SET AllowBarbarians = 0
WHERE UnitType LIKE 'UNIT_A27_%'
   OR PrereqTech IN (
       SELECT TechnologyType FROM Technologies
       WHERE EraType IN ('ERA_ATOMIC', 'ERA_INFORMATION', 'ERA_FUTURE')
   )
   OR PrereqCivic IN (
       SELECT CivicType FROM Civics
       WHERE EraType IN ('ERA_ATOMIC', 'ERA_INFORMATION', 'ERA_FUTURE')
   );

-- Tag all AI 2027 units UNITTYPE_MAJOR_CIV_ONLY (matching Firaxis's Giant Death Robot)
-- so C++ Barbarian camp spawn logic skips every UNIT_A27_* unconditionally.
INSERT OR IGNORE INTO UnitAiInfos (UnitType, AiType)
SELECT UnitType, 'UNITTYPE_MAJOR_CIV_ONLY'
FROM Units
WHERE UnitType LIKE 'UNIT_A27_%';

-- Also disable all UNIT_A27_* and Atomic/Information/Future units directly on
-- TRAIT_BARBARIAN so Barbarian camps strictly cap at Modern Era units.
INSERT OR IGNORE INTO Modifiers (ModifierId, ModifierType)
SELECT 'A27_BARBARIAN_BLOCK_' || u.UnitType, 'MODIFIER_PLAYER_UNIT_BUILD_DISABLED'
FROM Units u
WHERE EXISTS (SELECT 1 FROM Traits WHERE TraitType = 'TRAIT_BARBARIAN')
  AND (
      u.UnitType LIKE 'UNIT_A27_%'
      OR u.PrereqTech IN (
          SELECT TechnologyType FROM Technologies
          WHERE EraType IN ('ERA_ATOMIC', 'ERA_INFORMATION', 'ERA_FUTURE')
      )
      OR u.PrereqCivic IN (
          SELECT CivicType FROM Civics
          WHERE EraType IN ('ERA_ATOMIC', 'ERA_INFORMATION', 'ERA_FUTURE')
      )
  );

INSERT OR IGNORE INTO ModifierArguments (ModifierId, Name, Value)
SELECT 'A27_BARBARIAN_BLOCK_' || u.UnitType, 'UnitType', u.UnitType
FROM Units u
WHERE EXISTS (SELECT 1 FROM Traits WHERE TraitType = 'TRAIT_BARBARIAN')
  AND (
      u.UnitType LIKE 'UNIT_A27_%'
      OR u.PrereqTech IN (
          SELECT TechnologyType FROM Technologies
          WHERE EraType IN ('ERA_ATOMIC', 'ERA_INFORMATION', 'ERA_FUTURE')
      )
      OR u.PrereqCivic IN (
          SELECT CivicType FROM Civics
          WHERE EraType IN ('ERA_ATOMIC', 'ERA_INFORMATION', 'ERA_FUTURE')
      )
  );

INSERT OR IGNORE INTO TraitModifiers (TraitType, ModifierId)
SELECT 'TRAIT_BARBARIAN', 'A27_BARBARIAN_BLOCK_' || u.UnitType
FROM Units u
WHERE EXISTS (SELECT 1 FROM Traits WHERE TraitType = 'TRAIT_BARBARIAN')
  AND (
      u.UnitType LIKE 'UNIT_A27_%'
      OR u.PrereqTech IN (
          SELECT TechnologyType FROM Technologies
          WHERE EraType IN ('ERA_ATOMIC', 'ERA_INFORMATION', 'ERA_FUTURE')
      )
      OR u.PrereqCivic IN (
          SELECT CivicType FROM Civics
          WHERE EraType IN ('ERA_ATOMIC', 'ERA_INFORMATION', 'ERA_FUTURE')
      )
  );
