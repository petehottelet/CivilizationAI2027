-- Run after the roster and Barbarian Clans. Keep shared combat tags, training
-- requirements, upgrade paths and Units_XP2.MajorCivOnly intact.
CREATE TEMP TABLE A27_BarredUnits (UnitType TEXT PRIMARY KEY);
INSERT INTO A27_BarredUnits
SELECT u.UnitType FROM Units u
LEFT JOIN Technologies t ON t.TechnologyType = u.PrereqTech
LEFT JOIN Civics c ON c.CivicType = u.PrereqCivic
WHERE u.UnitType GLOB 'UNIT_A27_*'
   OR t.EraType IN ('ERA_ATOMIC', 'ERA_INFORMATION', 'ERA_FUTURE')
   OR c.EraType IN ('ERA_ATOMIC', 'ERA_INFORMATION', 'ERA_FUTURE');

-- AllowBarbarians defaults to zero even on Warriors. Camps and raids select
-- from TypeTags, so give each role its own filtered copy of the original pool.
CREATE TEMP TABLE A27_SpawnTags (Tag TEXT PRIMARY KEY NOT NULL);
INSERT OR IGNORE INTO A27_SpawnTags
SELECT ScoutTag FROM BarbarianTribes
UNION SELECT MeleeTag FROM BarbarianTribes
UNION SELECT RangedTag FROM BarbarianTribes
UNION SELECT SiegeTag FROM BarbarianTribes
UNION SELECT DefenderTag FROM BarbarianTribes
UNION SELECT SupportTag FROM BarbarianTribes
UNION SELECT MeleeTag FROM BarbarianAttackForces
UNION SELECT RangeTag FROM BarbarianAttackForces
UNION SELECT SiegeTag FROM BarbarianAttackForces
UNION SELECT SupportTag FROM BarbarianAttackForces;

INSERT INTO Tags (Tag, Vocabulary)
SELECT 'A27_BARB_' || Tag, 'ABILITY_CLASS' FROM A27_SpawnTags;
INSERT INTO TypeTags (Type, Tag)
SELECT DISTINCT tt.Type, 'A27_BARB_' || tt.Tag
FROM TypeTags tt JOIN A27_SpawnTags s ON s.Tag = tt.Tag
JOIN Units u ON u.UnitType = tt.Type
WHERE tt.Type NOT IN (SELECT UnitType FROM A27_BarredUnits);

UPDATE BarbarianTribes SET
    ScoutTag = 'A27_BARB_' || ScoutTag,
    MeleeTag = 'A27_BARB_' || MeleeTag,
    RangedTag = 'A27_BARB_' || RangedTag,
    SiegeTag = 'A27_BARB_' || SiegeTag,
    DefenderTag = 'A27_BARB_' || DefenderTag,
    SupportTag = 'A27_BARB_' || SupportTag;
UPDATE BarbarianAttackForces SET
    MeleeTag = 'A27_BARB_' || MeleeTag,
    RangeTag = 'A27_BARB_' || RangeTag,
    SiegeTag = 'A27_BARB_' || SiegeTag,
    SupportTag = 'A27_BARB_' || SupportTag;
DELETE FROM BarbarianTribe_ExtraUnits
WHERE UnitType IN (SELECT UnitType FROM A27_BarredUnits);
DELETE FROM BarbarianTribe_UnitConditions
WHERE UnitType IN (SELECT UnitType FROM A27_BarredUnits);

-- Retain the existing AI role and barbarian-only production restrictions.
UPDATE Units SET AllowBarbarians = 0
WHERE UnitType IN (SELECT UnitType FROM A27_BarredUnits);
INSERT OR IGNORE INTO UnitAiInfos (UnitType, AiType)
SELECT UnitType, 'UNITTYPE_MAJOR_CIV_ONLY' FROM A27_BarredUnits
WHERE UnitType GLOB 'UNIT_A27_*';

INSERT OR IGNORE INTO Modifiers (ModifierId, ModifierType)
SELECT 'A27_BARBARIAN_BLOCK_' || UnitType, 'MODIFIER_PLAYER_UNIT_BUILD_DISABLED'
FROM A27_BarredUnits WHERE EXISTS (SELECT 1 FROM Traits WHERE TraitType = 'TRAIT_BARBARIAN');
INSERT OR IGNORE INTO ModifierArguments (ModifierId, Name, Value)
SELECT 'A27_BARBARIAN_BLOCK_' || UnitType, 'UnitType', UnitType
FROM A27_BarredUnits WHERE EXISTS (SELECT 1 FROM Traits WHERE TraitType = 'TRAIT_BARBARIAN');
INSERT OR IGNORE INTO TraitModifiers (TraitType, ModifierId)
SELECT 'TRAIT_BARBARIAN', 'A27_BARBARIAN_BLOCK_' || UnitType
FROM A27_BarredUnits WHERE EXISTS (SELECT 1 FROM Traits WHERE TraitType = 'TRAIT_BARBARIAN');

DROP TABLE A27_SpawnTags;
DROP TABLE A27_BarredUnits;
