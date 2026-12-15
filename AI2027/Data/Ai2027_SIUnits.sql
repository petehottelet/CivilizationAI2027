-- SI combat sits +10 to +20 above the strongest native counterparts while preserving roles.
-- These are additional recruitment choices; existing units are not converted.
-- One token combines SI capability and an intact local Cyberdyne laboratory.
INSERT INTO Types (Type, Kind)
VALUES ('BUILDING_A27_CAN_TRAIN_SI_CYBERDYNE', 'KIND_BUILDING');
INSERT INTO Buildings
    (BuildingType, Name, Description, Cost, PrereqDistrict, InternalOnly)
VALUES ('BUILDING_A27_CAN_TRAIN_SI_CYBERDYNE',
        'LOC_BUILDING_A27_CAN_TRAIN_SI_CYBERDYNE_NAME',
        'LOC_BUILDING_A27_CAN_TRAIN_SI_CYBERDYNE_DESCRIPTION',
        1, 'DISTRICT_CITY_CENTER', 1);

CREATE TEMP TABLE A27_SITemplates
    (UnitType TEXT, BaseType TEXT, StageBuilding TEXT, Cost INTEGER,
     Combat INTEGER, RangedCombat INTEGER);
INSERT INTO A27_SITemplates VALUES
('UNIT_A27_SI_SUPPRESSOR', 'UNIT_A27_SUPPRESSOR', 'BUILDING_A27_RECRUIT_SI', 1250, 120, 140),
('UNIT_A27_SI_AUTONOMOUS_ARMOR', 'UNIT_A27_AUTONOMOUS_ARMOR', 'BUILDING_A27_RECRUIT_SI', 1350, 148, 0),
('UNIT_A27_SI_HUNTER_INTERCEPTOR', 'UNIT_A27_HUNTER_INTERCEPTOR', 'BUILDING_A27_RECRUIT_SI', 1200, 130, 130),
('UNIT_A27_SI_AERIAL_HUNTER_KILLER', 'UNIT_A27_AERIAL_HUNTER_KILLER', 'BUILDING_A27_CAN_TRAIN_SI_CYBERDYNE', 1300, 136, 0),
('UNIT_A27_SI_HUNTER_KILLER_TANK', 'UNIT_A27_HUNTER_KILLER_TANK', 'BUILDING_A27_CAN_TRAIN_SI_CYBERDYNE', 1450, 150, 0);

INSERT INTO Types (Type, Kind) SELECT UnitType, 'KIND_UNIT' FROM A27_SITemplates;
INSERT INTO Units
    (UnitType, Name, BaseSightRange, BaseMoves, Combat, RangedCombat, Range, Bombard, Domain, FormationClass, Cost, PopulationCost, FoundCity, FoundReligion, MakeTradeRoute, EvangelizeBelief, LaunchInquisition, RequiresInquisition, BuildCharges, ReligiousStrength, ReligionEvictPercent, SpreadCharges, ReligiousHealCharges, ExtractsArtifacts, Description, Flavor, CanCapture, CanRetreatWhenCaptured, TraitType, AllowBarbarians, CostProgressionModel, CostProgressionParam1, PromotionClass, InitialLevel, NumRandomChoices, PrereqTech, PrereqCivic, PrereqDistrict, PrereqPopulation, LeaderType, CanTrain, StrategicResource, PurchaseYield, MustPurchase, Maintenance, Stackable, AirSlots, CanTargetAir, PseudoYieldType, ZoneOfControl, AntiAirCombat, Spy, WMDCapable, ParkCharges, IgnoreMoves, TeamVisibility, ObsoleteTech, ObsoleteCivic, MandatoryObsoleteTech, MandatoryObsoleteCivic, AdvisorType, EnabledByReligion, TrackReligion, DisasterCharges, UseMaxMeleeTrainedStrength, ImmediatelyName, CanEarnExperience)
SELECT
    t.UnitType,
    'LOC_' || t.UnitType || '_NAME',
    u.BaseSightRange,
    CASE WHEN t.UnitType='UNIT_A27_SI_AUTONOMOUS_ARMOR' THEN 4 ELSE u.BaseMoves END,
    t.Combat,
    t.RangedCombat,
    CASE WHEN t.UnitType='UNIT_A27_SI_HUNTER_INTERCEPTOR' THEN 8 ELSE u.Range END,
    u.Bombard,
    u.Domain,
    u.FormationClass,
    t.Cost,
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
    'LOC_' || t.UnitType || '_DESCRIPTION',
    u.Flavor,
    u.CanCapture,
    u.CanRetreatWhenCaptured,
    u.TraitType,
    u.AllowBarbarians,
    u.CostProgressionModel,
    u.CostProgressionParam1,
    u.PromotionClass,
    u.InitialLevel,
    u.NumRandomChoices,
    CASE WHEN u.Domain='DOMAIN_AIR' THEN u.PrereqTech ELSE 'TECH_ADVANCED_AI' END,
    u.PrereqCivic,
    u.PrereqDistrict,
    u.PrereqPopulation,
    u.LeaderType,
    u.CanTrain,
    u.StrategicResource,
    u.PurchaseYield,
    u.MustPurchase,
    u.Maintenance + 1,
    u.Stackable,
    u.AirSlots,
    u.CanTargetAir,
    u.PseudoYieldType,
    u.ZoneOfControl,
    CASE WHEN t.UnitType='UNIT_A27_SI_AERIAL_HUNTER_KILLER' THEN 130 ELSE u.AntiAirCombat END,
    u.Spy,
    u.WMDCapable,
    u.ParkCharges,
    u.IgnoreMoves,
    u.TeamVisibility,
    NULL,
    NULL,
    NULL,
    NULL,
    u.AdvisorType,
    u.EnabledByReligion,
    u.TrackReligion,
    u.DisasterCharges,
    u.UseMaxMeleeTrainedStrength,
    u.ImmediatelyName,
    u.CanEarnExperience
FROM A27_SITemplates t JOIN Units u ON u.UnitType=t.BaseType;

-- SI combat units cannot merge into Corps/Armies (matching Giant Death Robots)
-- so late-game engagements stay contestable rather than routine one-hit kills.
INSERT INTO Units_XP2
    (UnitType, ResourceCost, ResourceMaintenanceType, ResourceMaintenanceAmount,
     TourismBomb, CanEarnExperience, TourismBombPossible, CanFormMilitaryFormation,
     MajorCivOnly, CanCauseDisasters, CanSacrificeUnits)
SELECT t.UnitType, u.ResourceCost + 5, u.ResourceMaintenanceType,
       u.ResourceMaintenanceAmount, u.TourismBomb, u.CanEarnExperience,
       u.TourismBombPossible, 0, u.MajorCivOnly,
       u.CanCauseDisasters, u.CanSacrificeUnits
FROM A27_SITemplates t JOIN Units_XP2 u ON u.UnitType=t.BaseType;

INSERT INTO UnitAiInfos (UnitType, AiType)
SELECT t.UnitType, a.AiType FROM A27_SITemplates t JOIN UnitAiInfos a ON a.UnitType=t.BaseType;
-- Differentiate SI ground roles so the AI fills city-breaker and AA-escort slots distinctly.
DELETE FROM UnitAiInfos WHERE UnitType = 'UNIT_A27_SI_AUTONOMOUS_ARMOR' AND AiType = 'UNITTYPE_CAVALRY';
INSERT INTO UnitAiInfos (UnitType, AiType)
VALUES ('UNIT_A27_SI_AUTONOMOUS_ARMOR', 'UNITTYPE_SIEGE_ALL');
DELETE FROM UnitAiInfos WHERE UnitType = 'UNIT_A27_SI_AERIAL_HUNTER_KILLER' AND AiType = 'UNITTYPE_MELEE';
INSERT INTO UnitAiInfos (UnitType, AiType)
VALUES ('UNIT_A27_SI_AERIAL_HUNTER_KILLER', 'UNITTYPE_SIEGE_SUPPORT');
INSERT INTO TypeTags (Type, Tag)
SELECT t.UnitType, a.Tag FROM A27_SITemplates t JOIN TypeTags a ON a.Type=t.BaseType;
INSERT INTO Unit_BuildingPrereqs (Unit, PrereqBuilding, NumSupported)
SELECT UnitType, StageBuilding, -1 FROM A27_SITemplates;
DROP TABLE A27_SITemplates;

-- The Giant Death Robot outclasses every pre-SI unit; train it only at SI in a powered Datacenter city.
DELETE FROM Unit_BuildingPrereqs WHERE Unit = 'UNIT_GIANT_DEATH_ROBOT';
INSERT INTO Unit_BuildingPrereqs (Unit, PrereqBuilding, NumSupported)
VALUES ('UNIT_GIANT_DEATH_ROBOT', 'BUILDING_A27_RECRUIT_SI', -1);

-- SI role abilities and the R3X anti-Giant Death Robot specialization.
-- Whole-game wall attack scoped to the unit itself (COLLECTION_OWNER) so CAT-9
-- deals full damage to Renaissance Walls and Urban Defenses without buffing other heavy cavalry.
INSERT INTO Types (Type, Kind) VALUES
('MODIFIER_A27_UNIT_ENABLE_WALL_ATTACK_WHOLE_GAME', 'KIND_MODIFIER'),
('ABILITY_A27_SI_HK_TANK_DISTRICT_PENALTY', 'KIND_ABILITY'),
('ABILITY_A27_SI_ARMOR_CITY_BREAKER', 'KIND_ABILITY'),
('ABILITY_A27_TREX_ANTI_GDR', 'KIND_ABILITY');
INSERT INTO DynamicModifiers (ModifierType, CollectionType, EffectType) VALUES
('MODIFIER_A27_UNIT_ENABLE_WALL_ATTACK_WHOLE_GAME', 'COLLECTION_OWNER',
 'EFFECT_ADJUST_UNIT_ENABLE_WALL_ATTACK_WHOLE_GAME_PROMOTION_CLASS');
INSERT INTO Tags (Tag, Vocabulary) VALUES
('CLASS_A27_SI_HK_TANK', 'ABILITY_CLASS'),
('CLASS_A27_SI_CITY_BREAKER', 'ABILITY_CLASS'),
('CLASS_A27_TREX_ANTI_GDR', 'ABILITY_CLASS');
INSERT INTO TypeTags (Type, Tag) VALUES
('UNIT_A27_SI_HUNTER_KILLER_TANK', 'CLASS_A27_SI_HK_TANK'),
('ABILITY_A27_SI_HK_TANK_DISTRICT_PENALTY', 'CLASS_A27_SI_HK_TANK'),
('UNIT_A27_SI_AUTONOMOUS_ARMOR', 'CLASS_A27_SI_CITY_BREAKER'),
('ABILITY_A27_SI_ARMOR_CITY_BREAKER', 'CLASS_A27_SI_CITY_BREAKER'),
('UNIT_A27_ADAPTIVE_SIEGE', 'CLASS_A27_TREX_ANTI_GDR'),
('ABILITY_A27_TREX_ANTI_GDR', 'CLASS_A27_TREX_ANTI_GDR');
INSERT INTO UnitAbilities (UnitAbilityType, Name, Description) VALUES
('ABILITY_A27_SI_HK_TANK_DISTRICT_PENALTY',
 'LOC_ABILITY_A27_SI_HK_TANK_DISTRICT_PENALTY_NAME',
 'LOC_ABILITY_A27_SI_HK_TANK_DISTRICT_PENALTY_DESCRIPTION'),
('ABILITY_A27_SI_ARMOR_CITY_BREAKER',
 'LOC_ABILITY_A27_SI_ARMOR_CITY_BREAKER_NAME',
 'LOC_ABILITY_A27_SI_ARMOR_CITY_BREAKER_DESCRIPTION'),
('ABILITY_A27_TREX_ANTI_GDR',
 'LOC_ABILITY_A27_TREX_ANTI_GDR_NAME',
 'LOC_ABILITY_A27_TREX_ANTI_GDR_DESCRIPTION');

INSERT INTO Requirements (RequirementId, RequirementType) VALUES
('A27_PLAYER_IS_ATTACKING', 'REQUIREMENT_PLAYER_IS_ATTACKING'),
('A27_OPPONENT_IS_DISTRICT', 'REQUIREMENT_OPPONENT_IS_DISTRICT'),
('A27_OPPONENT_IS_GDR', 'REQUIREMENT_OPPONENT_UNIT_TAG_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
('A27_OPPONENT_IS_GDR', 'Tag', 'CLASS_GIANT_DEATH_ROBOT');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
('A27_ATTACKING_DISTRICT_REQUIREMENTS', 'REQUIREMENTSET_TEST_ALL'),
('A27_OPPONENT_IS_GDR_REQUIREMENTS', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
('A27_ATTACKING_DISTRICT_REQUIREMENTS', 'A27_PLAYER_IS_ATTACKING'),
('A27_ATTACKING_DISTRICT_REQUIREMENTS', 'A27_OPPONENT_IS_DISTRICT'),
('A27_OPPONENT_IS_GDR_REQUIREMENTS', 'A27_OPPONENT_IS_GDR');

INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId) VALUES
('A27_SI_HK_TANK_DISTRICT_PENALTY', 'MODIFIER_UNIT_ADJUST_COMBAT_STRENGTH',
 'A27_ATTACKING_DISTRICT_REQUIREMENTS'),
('A27_SI_ARMOR_DISTRICT_BONUS', 'MODIFIER_UNIT_ADJUST_COMBAT_STRENGTH',
 'A27_ATTACKING_DISTRICT_REQUIREMENTS'),
('A27_SI_ARMOR_WALL_ATTACK', 'MODIFIER_A27_UNIT_ENABLE_WALL_ATTACK_WHOLE_GAME', NULL),
('A27_TREX_ANTI_GDR_COMBAT', 'MODIFIER_UNIT_ADJUST_COMBAT_STRENGTH',
 'A27_OPPONENT_IS_GDR_REQUIREMENTS');
-- +57 offsets Civ VI's -17 COMBAT_BOMBARD_VS_UNIT_STRENGTH_MODIFIER so R3X hits
-- promoted 140-strength GDRs at 180 effective Bombard (+40 margin, guaranteed low-roll kill).
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
('A27_SI_HK_TANK_DISTRICT_PENALTY', 'Amount', -10),
('A27_SI_ARMOR_DISTRICT_BONUS', 'Amount', 10),
('A27_SI_ARMOR_WALL_ATTACK', 'PromotionClass', 'PROMOTION_CLASS_HEAVY_CAVALRY'),
('A27_TREX_ANTI_GDR_COMBAT', 'Amount', 57);
INSERT INTO UnitAbilityModifiers (UnitAbilityType, ModifierId) VALUES
('ABILITY_A27_SI_HK_TANK_DISTRICT_PENALTY', 'A27_SI_HK_TANK_DISTRICT_PENALTY'),
('ABILITY_A27_SI_ARMOR_CITY_BREAKER', 'A27_SI_ARMOR_DISTRICT_BONUS'),
('ABILITY_A27_SI_ARMOR_CITY_BREAKER', 'A27_SI_ARMOR_WALL_ATTACK'),
('ABILITY_A27_TREX_ANTI_GDR', 'A27_TREX_ANTI_GDR_COMBAT');
INSERT INTO ModifierStrings (ModifierId, Context, Text) VALUES
('A27_SI_HK_TANK_DISTRICT_PENALTY', 'Preview', 'LOC_ABILITY_A27_SI_HK_TANK_DISTRICT_PENALTY_PREVIEW'),
('A27_SI_ARMOR_DISTRICT_BONUS', 'Preview', 'LOC_ABILITY_A27_SI_ARMOR_CITY_BREAKER_PREVIEW'),
('A27_TREX_ANTI_GDR_COMBAT', 'Preview', 'LOC_ABILITY_A27_TREX_ANTI_GDR_PREVIEW');
