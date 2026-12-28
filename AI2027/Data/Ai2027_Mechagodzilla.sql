-- City 01 alternate apex Hero: Mechagodzilla (Destruction Colossus) alongside
-- asymmetric hero abilities differentiating Zero One Archon (well-rounded sovereign)
-- from Mechagodzilla (offensive & siege destruction specialist).
INSERT INTO Types (Type, Kind) VALUES
('UNIT_A27_MECHAGODZILLA', 'KIND_UNIT'),
('ABILITY_A27_ARCHON_SOVEREIGN', 'KIND_ABILITY'),
('ABILITY_A27_MECHAGODZILLA_DESTRUCTION', 'KIND_ABILITY');

INSERT INTO Units
    (UnitType, Name, BaseSightRange, BaseMoves, Combat, RangedCombat, Range, Bombard, Domain,
     FormationClass, Cost, PopulationCost, FoundCity, FoundReligion, MakeTradeRoute,
     EvangelizeBelief, LaunchInquisition, RequiresInquisition, BuildCharges, ReligiousStrength,
     ReligionEvictPercent, SpreadCharges, ReligiousHealCharges, ExtractsArtifacts, Description,
     Flavor, CanCapture, CanRetreatWhenCaptured, TraitType, AllowBarbarians, CostProgressionModel,
     CostProgressionParam1, PromotionClass, InitialLevel, NumRandomChoices, PrereqTech, PrereqCivic,
     PrereqDistrict, PrereqPopulation, LeaderType, CanTrain, StrategicResource, PurchaseYield,
     MustPurchase, Maintenance, Stackable, AirSlots, CanTargetAir, PseudoYieldType, ZoneOfControl,
     AntiAirCombat, Spy, WMDCapable, ParkCharges, IgnoreMoves, TeamVisibility, ObsoleteTech,
     ObsoleteCivic, MandatoryObsoleteTech, MandatoryObsoleteCivic, AdvisorType, EnabledByReligion,
     TrackReligion, DisasterCharges, UseMaxMeleeTrainedStrength, ImmediatelyName, CanEarnExperience)
SELECT
    'UNIT_A27_MECHAGODZILLA',
    'LOC_UNIT_A27_MECHAGODZILLA_NAME',
    4,
    5,
    165,
    160,
    3,
    165, -- Civ6Common sends a ranged strike instead of a move attack if Bombard > Combat.
    u.Domain,
    u.FormationClass,
    1700,
    u.PopulationCost,
    u.FoundCity,
    u.FoundReligion,
    u.MakeTradeRoute,
    u.EvangelizeBelief,
    u.LaunchInquisition,
    u.RequiresInquisition,
    u.BuildCharges,
    u.ReligiousStrength,
    u.ReligionEvictPercent,
    u.SpreadCharges,
    u.ReligiousHealCharges,
    u.ExtractsArtifacts,
    'LOC_UNIT_A27_MECHAGODZILLA_DESCRIPTION',
    u.Flavor,
    1,
    u.CanRetreatWhenCaptured,
    'TRAIT_A27_CITY01',
    0,
    u.CostProgressionModel,
    u.CostProgressionParam1,
    u.PromotionClass,
    u.InitialLevel,
    u.NumRandomChoices,
    'TECH_ADVANCED_AI',
    NULL,
    NULL,
    0,
    NULL,
    1,
    'RESOURCE_ALUMINUM',
    u.PurchaseYield,
    u.MustPurchase,
    18,
    u.Stackable,
    u.AirSlots,
    1,
    u.PseudoYieldType,
    1,
    105,
    0,
    0,
    0,
    u.IgnoreMoves,
    u.TeamVisibility,
    NULL,
    NULL,
    NULL,
    NULL,
    'ADVISOR_CONQUEST',
    u.EnabledByReligion,
    u.TrackReligion,
    u.DisasterCharges,
    u.UseMaxMeleeTrainedStrength,
    u.ImmediatelyName,
    1
FROM Units u WHERE u.UnitType = 'UNIT_MECHANIZED_INFANTRY';

INSERT INTO Units_XP2
    (UnitType, ResourceCost, ResourceMaintenanceType, ResourceMaintenanceAmount,
     TourismBomb, CanEarnExperience, TourismBombPossible, CanFormMilitaryFormation,
     MajorCivOnly, CanCauseDisasters, CanSacrificeUnits)
VALUES ('UNIT_A27_MECHAGODZILLA', 25, 'RESOURCE_ALUMINUM', 3, 0, 1, 0, 0, 1, 0, 0);

INSERT INTO UnitAiInfos (UnitType, AiType)
SELECT 'UNIT_A27_MECHAGODZILLA', AiType FROM UnitAiInfos WHERE UnitType = 'UNIT_MECHANIZED_INFANTRY'
UNION SELECT 'UNIT_A27_MECHAGODZILLA', 'UNITTYPE_RANGED';

INSERT INTO Tags (Tag, Vocabulary) VALUES
('CLASS_A27_ZERO_ONE_ARCHON', 'ABILITY_CLASS'),
('CLASS_A27_MECHAGODZILLA', 'ABILITY_CLASS');

INSERT INTO TypeTags (Type, Tag)
SELECT 'UNIT_A27_MECHAGODZILLA', Tag FROM TypeTags
WHERE Type = 'UNIT_MECHANIZED_INFANTRY' AND Tag <> 'CLASS_A27_HUMAN_TROOPS';

INSERT INTO TypeTags (Type, Tag) VALUES
('UNIT_A27_MECHAGODZILLA', 'CLASS_A27_ROBOTIC_LAND_COMBAT'),
('UNIT_A27_MECHAGODZILLA', 'CLASS_A27_ROBOT'),
('UNIT_A27_ZERO_ONE_ARCHON', 'CLASS_A27_ZERO_ONE_ARCHON'),
('ABILITY_A27_ARCHON_SOVEREIGN', 'CLASS_A27_ZERO_ONE_ARCHON'),
('UNIT_A27_MECHAGODZILLA', 'CLASS_A27_MECHAGODZILLA'),
('ABILITY_A27_MECHAGODZILLA_DESTRUCTION', 'CLASS_A27_MECHAGODZILLA');

INSERT INTO Unit_BuildingPrereqs (Unit, PrereqBuilding, NumSupported)
VALUES ('UNIT_A27_MECHAGODZILLA', 'BUILDING_A27_CITY01_WAR_FOUNDRY', -1);

INSERT INTO AiFavoredItems (ListType, Item, Favored, Value)
VALUES ('A27City01Units', 'UNIT_A27_MECHAGODZILLA', 1, 145);

INSERT INTO Modifiers (ModifierId, ModifierType)
VALUES ('A27_CYBERDYNE_PROD_UNIT_A27_MECHAGODZILLA', 'MODIFIER_SINGLE_CITY_ADJUST_UNIT_PRODUCTION');
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
('A27_CYBERDYNE_PROD_UNIT_A27_MECHAGODZILLA', 'UnitType', 'UNIT_A27_MECHAGODZILLA'),
('A27_CYBERDYNE_PROD_UNIT_A27_MECHAGODZILLA', 'Amount', 15);
INSERT INTO BuildingModifiers (BuildingType, ModifierId)
VALUES ('BUILDING_A27_CYBERDYNE_PRODUCTION', 'A27_CYBERDYNE_PROD_UNIT_A27_MECHAGODZILLA');

-- =============================================================================
-- An exact tie between ranged and bombard prevents the game from finding
-- ground targets. Prefer ranged fire for Sapien, the inverse of Kaiju's
-- siege profile. Leave melee and the active ranged strike at full strength.
UPDATE Units SET Bombard = RangedCombat - 1
WHERE UnitType = 'UNIT_A27_ZERO_ONE_ARCHON' AND Bombard = RangedCombat AND RangedCombat > 0;

-- Asymmetric Hero Abilities:
--   1. Zero One Archon (Well-Rounded Sovereign): Move after attacking, +7 Defense,
--      and +15 HP/turn Autonomous Field Repair to self and adjacent robotic units.
--   2. Mechagodzilla (Destruction Colossus): +10 Attacking, +17 vs. Districts &
--      Cities, and full Wall-Breaker damage directly against City Walls.
-- =============================================================================
INSERT INTO UnitAbilities (UnitAbilityType, Name, Description) VALUES
(
    'ABILITY_A27_ARCHON_SOVEREIGN',
    'LOC_ABILITY_A27_ARCHON_SOVEREIGN_NAME',
    'LOC_ABILITY_A27_ARCHON_SOVEREIGN_DESCRIPTION'
),
(
    'ABILITY_A27_MECHAGODZILLA_DESTRUCTION',
    'LOC_ABILITY_A27_MECHAGODZILLA_DESTRUCTION_NAME',
    'LOC_ABILITY_A27_MECHAGODZILLA_DESTRUCTION_DESCRIPTION'
);

-- The explicit strike still uses Bombard (165 > 160 RangedCombat). Restore
-- the remaining 20 strength in combat only, never on melee attacks or defense.
INSERT INTO Requirements (RequirementId, RequirementType, Inverse) VALUES
('A27_KAIJU_NOT_MELEE', 'REQUIREMENT_COMBAT_TYPE_MATCHES', 1),
('A27_HERO_IS_DEFENDING', 'REQUIREMENT_PLAYER_IS_ATTACKING', 1),
('A27_HERO_IS_ATTACKING', 'REQUIREMENT_PLAYER_IS_ATTACKING', 0),
('A27_HERO_OPPONENT_IS_DISTRICT', 'REQUIREMENT_OPPONENT_IS_DISTRICT', 0),
('A27_ARCHON_REPAIR_ADJACENT', 'REQUIREMENT_PLOT_ADJACENT_TO_OWNER', 0),
('A27_ARCHON_REPAIR_ROBOTIC', 'REQUIREMENT_UNIT_TAG_MATCHES', 0);

INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
('A27_KAIJU_NOT_MELEE', 'CombatType', 'COMBAT_MELEE'),
('A27_ARCHON_REPAIR_ADJACENT', 'MinDistance', 0),
('A27_ARCHON_REPAIR_ADJACENT', 'MaxDistance', 1),
('A27_ARCHON_REPAIR_ROBOTIC', 'Tag', 'CLASS_A27_ROBOTIC_LAND_COMBAT');

INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
('A27_KAIJU_BOMBARD_REQUIREMENTS', 'REQUIREMENTSET_TEST_ALL'),
('A27_HERO_DEFENDING_REQUIREMENTS', 'REQUIREMENTSET_TEST_ALL'),
('A27_HERO_ATTACKING_REQUIREMENTS', 'REQUIREMENTSET_TEST_ALL'),
('A27_HERO_VS_DISTRICT_REQUIREMENTS', 'REQUIREMENTSET_TEST_ALL'),
('A27_ARCHON_REPAIR_TARGETS', 'REQUIREMENTSET_TEST_ALL');

INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
('A27_KAIJU_BOMBARD_REQUIREMENTS', 'A27_HERO_IS_ATTACKING'),
('A27_KAIJU_BOMBARD_REQUIREMENTS', 'A27_KAIJU_NOT_MELEE'),
('A27_HERO_DEFENDING_REQUIREMENTS', 'A27_HERO_IS_DEFENDING'),
('A27_HERO_ATTACKING_REQUIREMENTS', 'A27_HERO_IS_ATTACKING'),
('A27_HERO_VS_DISTRICT_REQUIREMENTS', 'A27_HERO_OPPONENT_IS_DISTRICT'),
('A27_ARCHON_REPAIR_TARGETS', 'A27_ARCHON_REPAIR_ADJACENT'),
('A27_ARCHON_REPAIR_TARGETS', 'A27_ARCHON_REPAIR_ROBOTIC');

INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId) VALUES
('A27_KAIJU_BOMBARD', 'MODIFIER_UNIT_ADJUST_COMBAT_STRENGTH', 'A27_KAIJU_BOMBARD_REQUIREMENTS'),
('A27_ARCHON_MOVE_AFTER_ATTACK', 'MODIFIER_PLAYER_UNIT_ADJUST_ATTACK_AND_MOVE', NULL),
('A27_ARCHON_DEFENSE_BONUS', 'MODIFIER_UNIT_ADJUST_COMBAT_STRENGTH', 'A27_HERO_DEFENDING_REQUIREMENTS'),
('A27_ARCHON_FIELD_REPAIR', 'MODIFIER_PLAYER_UNITS_ADJUST_HEAL_PER_TURN', 'A27_ARCHON_REPAIR_TARGETS'),
('A27_MECHAGODZILLA_ATTACK_BONUS', 'MODIFIER_UNIT_ADJUST_COMBAT_STRENGTH', 'A27_HERO_ATTACKING_REQUIREMENTS'),
('A27_MECHAGODZILLA_DISTRICT_BONUS', 'MODIFIER_UNIT_ADJUST_COMBAT_STRENGTH', 'A27_HERO_VS_DISTRICT_REQUIREMENTS'),
('A27_MECHAGODZILLA_WALL_BREAKER', 'MODIFIER_PLAYER_UNIT_ADJUST_ENABLE_WALL_ATTACK', NULL);

INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
('A27_KAIJU_BOMBARD', 'Amount', 20),
('A27_ARCHON_MOVE_AFTER_ATTACK', 'CanMove', 1),
('A27_ARCHON_DEFENSE_BONUS', 'Amount', 7),
('A27_ARCHON_FIELD_REPAIR', 'Amount', 15),
('A27_ARCHON_FIELD_REPAIR', 'Type', 'ALL'),
('A27_MECHAGODZILLA_ATTACK_BONUS', 'Amount', 10),
('A27_MECHAGODZILLA_DISTRICT_BONUS', 'Amount', 17),
('A27_MECHAGODZILLA_WALL_BREAKER', 'Enable', 1);

INSERT INTO UnitAbilityModifiers (UnitAbilityType, ModifierId) VALUES
('ABILITY_A27_MECHAGODZILLA_DESTRUCTION', 'A27_KAIJU_BOMBARD'),
('ABILITY_A27_ARCHON_SOVEREIGN', 'A27_ARCHON_MOVE_AFTER_ATTACK'),
('ABILITY_A27_ARCHON_SOVEREIGN', 'A27_ARCHON_DEFENSE_BONUS'),
('ABILITY_A27_ARCHON_SOVEREIGN', 'A27_ARCHON_FIELD_REPAIR'),
('ABILITY_A27_MECHAGODZILLA_DESTRUCTION', 'A27_MECHAGODZILLA_ATTACK_BONUS'),
('ABILITY_A27_MECHAGODZILLA_DESTRUCTION', 'A27_MECHAGODZILLA_DISTRICT_BONUS'),
('ABILITY_A27_MECHAGODZILLA_DESTRUCTION', 'A27_MECHAGODZILLA_WALL_BREAKER');

INSERT INTO ModifierStrings (ModifierId, Context, Text) VALUES
('A27_KAIJU_BOMBARD', 'Preview', '+{1_Amount} {LOC_A27_CITY01_STAT_BOMBARD_LABEL}'),
('A27_ARCHON_DEFENSE_BONUS', 'Preview', 'LOC_A27_ARCHON_DEFENSE_PREVIEW'),
('A27_ARCHON_FIELD_REPAIR', 'Summary', 'LOC_ABILITY_A27_ARCHON_SOVEREIGN_DESCRIPTION'),
('A27_MECHAGODZILLA_ATTACK_BONUS', 'Preview', 'LOC_A27_MECHAGODZILLA_ATTACK_PREVIEW'),
('A27_MECHAGODZILLA_DISTRICT_BONUS', 'Preview', 'LOC_A27_MECHAGODZILLA_DISTRICT_PREVIEW');

-- Use plot ownership, even when allied territory counts as FRIENDLY for healing.
-- ALL also offsets stacked passive bonuses (including the Dead Sea's +100,
-- Logistics and Sovereign Aegis). Direct ChangeDamage repairs bypass this rate.
INSERT INTO Requirements (RequirementId, RequirementType, Inverse)
VALUES ('A27_ARCHON_ABROAD', 'REQUIREMENT_UNIT_IN_OWNER_TERRITORY', 1);
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType)
VALUES ('A27_ARCHON_OUTSIDE_BORDERS', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId)
VALUES ('A27_ARCHON_OUTSIDE_BORDERS', 'A27_ARCHON_ABROAD');
INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId)
VALUES ('A27_ARCHON_NO_PASSIVE_REPAIR', 'MODIFIER_PLAYER_UNIT_ADJUST_HEAL_PER_TURN',
        'A27_ARCHON_OUTSIDE_BORDERS');
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
('A27_ARCHON_NO_PASSIVE_REPAIR', 'Amount', -1000),
('A27_ARCHON_NO_PASSIVE_REPAIR', 'Type', 'ALL');
INSERT INTO UnitAbilityModifiers (UnitAbilityType, ModifierId) VALUES
('ABILITY_A27_ARCHON_SOVEREIGN', 'A27_ARCHON_NO_PASSIVE_REPAIR'),
('ABILITY_A27_MECHAGODZILLA_DESTRUCTION', 'A27_ARCHON_NO_PASSIVE_REPAIR');

-- GS exposes GetBuildCharges and ChangeAbilityCount. A temporary ability
-- applies a permanent one-charge adjustment without issuing a build order.
INSERT INTO Types (Type, Kind) VALUES
('ABILITY_A27_SPEND_REPAIR_CHARGE', 'KIND_ABILITY'),
('ABILITY_A27_RESTORE_OVERSEER_CHARGE', 'KIND_ABILITY');
INSERT INTO TypeTags (Type, Tag) VALUES
('ABILITY_A27_SPEND_REPAIR_CHARGE', 'CLASS_BUILDER'),
('ABILITY_A27_SPEND_REPAIR_CHARGE', 'CLASS_A27_OVERSEER'),
('ABILITY_A27_RESTORE_OVERSEER_CHARGE', 'CLASS_A27_OVERSEER');
INSERT INTO UnitAbilities (UnitAbilityType, Name, Inactive, Permanent) VALUES
('ABILITY_A27_SPEND_REPAIR_CHARGE', 'LOC_A27_ARCHON_REPAIR_NAME', 1, 0),
('ABILITY_A27_RESTORE_OVERSEER_CHARGE', 'LOC_A27_OVERSEER_RECHARGE_NAME', 1, 0);
INSERT INTO Modifiers (ModifierId, ModifierType, Permanent) VALUES
('A27_SPEND_REPAIR_CHARGE', 'MODIFIER_UNIT_ADJUST_BUILDER_CHARGES', 1),
('A27_RESTORE_OVERSEER_CHARGE', 'MODIFIER_UNIT_ADJUST_BUILDER_CHARGES', 1);
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
('A27_SPEND_REPAIR_CHARGE', 'Amount', -1),
('A27_RESTORE_OVERSEER_CHARGE', 'Amount', 1);
INSERT INTO UnitAbilityModifiers (UnitAbilityType, ModifierId) VALUES
('ABILITY_A27_SPEND_REPAIR_CHARGE', 'A27_SPEND_REPAIR_CHARGE'),
('ABILITY_A27_RESTORE_OVERSEER_CHARGE', 'A27_RESTORE_OVERSEER_CHARGE');
