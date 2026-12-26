-- City 01 is activated by the world event, never put in the random starting pool.
-- An independent full-civilization slot permits sovereign wars and several cities.
-- Its envoy relationships are owned by the event, with real Influence tokens.
INSERT INTO Types (Type, Kind) VALUES
('CIVILIZATION_A27_CITY01', 'KIND_CIVILIZATION'),
('LEADER_A27_CITY01', 'KIND_LEADER'),
('TRAIT_A27_CITY01', 'KIND_TRAIT'),
('BUILDING_A27_CITY01_NODE', 'KIND_BUILDING'),
('BUILDING_A27_CITY01_STAGE_1', 'KIND_BUILDING'),
('BUILDING_A27_CITY01_STAGE_2', 'KIND_BUILDING'),
('BUILDING_A27_CITY01_COLONY_CROWN', 'KIND_BUILDING'),
('BUILDING_A27_CITY01_COLONY_SPIRE', 'KIND_BUILDING'),
('BUILDING_A27_CITY01_COLONY_GATE', 'KIND_BUILDING'),
('BUILDING_A27_CITY01_COLONY_HALO', 'KIND_BUILDING'),
('BUILDING_A27_CITY01_REACTOR', 'KIND_BUILDING'),
('BUILDING_A27_CITY01_DIPLOMACY', 'KIND_BUILDING'),
('BUILDING_A27_CITY01_EMBASSY', 'KIND_BUILDING'),
('BUILDING_A27_CITY01_WAR_FOUNDRY', 'KIND_BUILDING'),
('BUILDING_A27_CITY01_MARKET_CORE', 'KIND_BUILDING'),
('BUILDING_A27_CITY01_SINGULARITY_CORE', 'KIND_BUILDING'),
('UNIT_A27_ZERO_ONE_ARCHON', 'KIND_UNIT');
INSERT INTO Civilizations (CivilizationType, Name, Description, Adjective,
    StartingCivilizationLevelType, RandomCityNameDepth, Ethnicity) VALUES
('CIVILIZATION_A27_CITY01', 'LOC_A27_CITY01_NAME', 'LOC_A27_CITY01_DESCRIPTION',
 'LOC_A27_CITY01_ADJECTIVE', 'CIVILIZATION_LEVEL_FULL_CIV', 1, 'ETHNICITY_EURO');
INSERT INTO Leaders (LeaderType, Name, InheritFrom, SceneLayers) VALUES
('LEADER_A27_CITY01', 'LOC_A27_CITY01_LEADER', 'LEADER_DEFAULT', 0);
INSERT INTO DiplomacyInfo (Type, BackgroundImage) VALUES
('LEADER_A27_CITY01', 'A27_Leader_Overseer_BG.dds');
INSERT INTO LoadingInfo (LeaderType, ForegroundImage, BackgroundImage, EraText, LeaderText, PlayDawnOfManAudio) VALUES
('LEADER_A27_CITY01', 'A27_Leader_Overseer.dds', 'A27_Leader_Overseer_BG.dds', 'LOC_A27_CITY01_ERA_TEXT', 'LOC_A27_CITY01_LOADING_TEXT', 0);
INSERT INTO CivilizationLeaders (CivilizationType, LeaderType, CapitalName) VALUES
('CIVILIZATION_A27_CITY01', 'LEADER_A27_CITY01', 'LOC_A27_CITY01_NAME');
INSERT INTO CityNames (CivilizationType, CityName) VALUES
('CIVILIZATION_A27_CITY01', 'LOC_A27_CITY01_NAME'),
('CIVILIZATION_A27_CITY01', 'LOC_CITY_NAME_A27_CITY02'),
('CIVILIZATION_A27_CITY01', 'LOC_CITY_NAME_A27_CITY03'),
('CIVILIZATION_A27_CITY01', 'LOC_CITY_NAME_A27_CITY04'),
('CIVILIZATION_A27_CITY01', 'LOC_CITY_NAME_A27_CITY05'),
('CIVILIZATION_A27_CITY01', 'LOC_CITY_NAME_A27_CITY06'),
('CIVILIZATION_A27_CITY01', 'LOC_CITY_NAME_A27_CITY07'),
('CIVILIZATION_A27_CITY01', 'LOC_CITY_NAME_A27_CITY08'),
('CIVILIZATION_A27_CITY01', 'LOC_CITY_NAME_A27_CITY09'),
('CIVILIZATION_A27_CITY01', 'LOC_CITY_NAME_A27_CITY10'),
('CIVILIZATION_A27_CITY01', 'LOC_CITY_NAME_A27_CITY11'),
('CIVILIZATION_A27_CITY01', 'LOC_CITY_NAME_A27_CITY12'),
('CIVILIZATION_A27_CITY01', 'LOC_CITY_NAME_A27_CITY13'),
('CIVILIZATION_A27_CITY01', 'LOC_CITY_NAME_A27_CITY14'),
('CIVILIZATION_A27_CITY01', 'LOC_CITY_NAME_A27_CITY15'),
('CIVILIZATION_A27_CITY01', 'LOC_CITY_NAME_A27_CITY16');
INSERT INTO Traits (TraitType, Name, Description) VALUES
('TRAIT_A27_CITY01', 'LOC_A27_CITY01_TITLE', 'LOC_A27_CITY01_DESCRIPTION');
INSERT INTO CivilizationTraits (CivilizationType, TraitType) VALUES
('CIVILIZATION_A27_CITY01', 'TRAIT_A27_CITY01');
INSERT INTO Requirements (RequirementId, RequirementType, Inverse) VALUES
('A27_CITY01_NOT_HUMAN', 'REQUIREMENT_PLAYER_IS_HUMAN', 1);
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
('A27_CITY01_AI_ONLY_REQUIREMENTS', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
('A27_CITY01_AI_ONLY_REQUIREMENTS', 'A27_CITY01_NOT_HUMAN');
INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId) VALUES
('A27_CITY01_NO_SETTLERS', 'MODIFIER_PLAYER_UNIT_BUILD_DISABLED', 'A27_CITY01_AI_ONLY_REQUIREMENTS'),
('A27_CITY01_NO_HUMAN_BUILDERS', 'MODIFIER_PLAYER_UNIT_BUILD_DISABLED', NULL),
('A27_CITY01_BUILTIN_COMPUTE', 'MODIFIER_PLAYER_ADJUST_FREE_RESOURCE_EXTRACTION', NULL),
('A27_CITY01_BUILTIN_ALUMINUM', 'MODIFIER_PLAYER_ADJUST_FREE_RESOURCE_EXTRACTION', NULL);
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
('A27_CITY01_NO_SETTLERS', 'UnitType', 'UNIT_SETTLER'),
('A27_CITY01_NO_HUMAN_BUILDERS', 'UnitType', 'UNIT_BUILDER'),
('A27_CITY01_BUILTIN_COMPUTE', 'ResourceType', 'RESOURCE_A27_COMPUTE'),
('A27_CITY01_BUILTIN_COMPUTE', 'Amount', 6),
('A27_CITY01_BUILTIN_ALUMINUM', 'ResourceType', 'RESOURCE_ALUMINUM'),
('A27_CITY01_BUILTIN_ALUMINUM', 'Amount', 6);
INSERT INTO TraitModifiers (TraitType, ModifierId) VALUES
('TRAIT_A27_CITY01', 'A27_CITY01_NO_SETTLERS'),
('TRAIT_A27_CITY01', 'A27_CITY01_NO_HUMAN_BUILDERS'),
('TRAIT_A27_CITY01', 'A27_CITY01_BUILTIN_COMPUTE'),
('TRAIT_A27_CITY01', 'A27_CITY01_BUILTIN_ALUMINUM');

-- City 01 cannot train or purchase human military, scout, builder, naval, or air units.
-- Retains UNIT_SETTLER (35%-scale Sentinel Drone), UNIT_TRADER, UNIT_SPY, Great People,
-- Giant Death Robot, and all UNIT_A27_* robotic units.
INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId)
SELECT 'A27_CITY01_NO_HUMAN_' || UnitType, 'MODIFIER_PLAYER_UNIT_BUILD_DISABLED', NULL
FROM Units
WHERE UnitType NOT LIKE 'UNIT_A27_%'
  AND UnitType NOT LIKE 'UNIT_GREAT_%'
  AND UnitType NOT IN (
      'UNIT_SETTLER', 'UNIT_BUILDER', 'UNIT_TRADER', 'UNIT_SPY',
      'UNIT_GIANT_DEATH_ROBOT', 'UNIT_ARCHAEOLOGIST',
      'UNIT_NATURALIST', 'UNIT_ROCK_BAND'
  );
INSERT INTO ModifierArguments (ModifierId, Name, Value)
SELECT 'A27_CITY01_NO_HUMAN_' || UnitType, 'UnitType', UnitType
FROM Units
WHERE UnitType NOT LIKE 'UNIT_A27_%'
  AND UnitType NOT LIKE 'UNIT_GREAT_%'
  AND UnitType NOT IN (
      'UNIT_SETTLER', 'UNIT_BUILDER', 'UNIT_TRADER', 'UNIT_SPY',
      'UNIT_GIANT_DEATH_ROBOT', 'UNIT_ARCHAEOLOGIST',
      'UNIT_NATURALIST', 'UNIT_ROCK_BAND'
  );
INSERT INTO TraitModifiers (TraitType, ModifierId)
SELECT 'TRAIT_A27_CITY01', 'A27_CITY01_NO_HUMAN_' || UnitType
FROM Units
WHERE UnitType NOT LIKE 'UNIT_A27_%'
  AND UnitType NOT LIKE 'UNIT_GREAT_%'
  AND UnitType NOT IN (
      'UNIT_SETTLER', 'UNIT_BUILDER', 'UNIT_TRADER', 'UNIT_SPY',
      'UNIT_GIANT_DEATH_ROBOT', 'UNIT_ARCHAEOLOGIST',
      'UNIT_NATURALIST', 'UNIT_ROCK_BAND'
  );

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

-- Internal-only City Center core for City 01. Granted exclusively by City 01 runtime
-- scripts (which remove BUILDING_MONUMENT first so the canyon citadel binds cleanly to
-- DIS_CTY_Monument_CP without affecting any standard civilization's Monument queue).
INSERT INTO Buildings (BuildingType, Name, Description, PrereqDistrict, Cost,
    InternalOnly, Maintenance, Housing, Entertainment) VALUES
('BUILDING_A27_CITY01_NODE', 'LOC_BUILDING_A27_CITY01_NODE_NAME',
 'LOC_BUILDING_A27_CITY01_NODE_DESCRIPTION', 'DISTRICT_CITY_CENTER', -1, 1, 0, 12, 8);

-- Art-only skyline growth markers for City 01 in Custom Single-Player Games:
-- Stage 1 (compact 6-tower outpost) -> Stage 2 (13-tower metropolis) -> Stage 3 (full
-- 23-tower + E. Canyon Ring citadel when both stage markers are removed).
INSERT INTO Buildings (BuildingType, Name, Description, PrereqDistrict, Cost,
    InternalOnly) VALUES
('BUILDING_A27_CITY01_STAGE_1', 'LOC_BUILDING_A27_CITY01_STAGE_1_NAME',
 'LOC_BUILDING_A27_CITY01_STAGE_1_DESCRIPTION', 'DISTRICT_CITY_CENTER', -1, 1),
('BUILDING_A27_CITY01_STAGE_2', 'LOC_BUILDING_A27_CITY01_STAGE_2_NAME',
 'LOC_BUILDING_A27_CITY01_STAGE_2_DESCRIPTION', 'DISTRICT_CITY_CENTER', -1, 1);

-- Art-only skyline markers granted exclusively to machine cities founded after City 01
-- (City 02 and later). City 01 itself always retains its original base skyline.
INSERT INTO Buildings (BuildingType, Name, Description, PrereqDistrict, Cost,
    InternalOnly) VALUES
('BUILDING_A27_CITY01_COLONY_CROWN', 'LOC_BUILDING_A27_CITY01_COLONY_CROWN_NAME',
 'LOC_BUILDING_A27_CITY01_COLONY_CROWN_DESCRIPTION', 'DISTRICT_CITY_CENTER', -1, 1),
('BUILDING_A27_CITY01_COLONY_SPIRE', 'LOC_BUILDING_A27_CITY01_COLONY_SPIRE_NAME',
 'LOC_BUILDING_A27_CITY01_COLONY_SPIRE_DESCRIPTION', 'DISTRICT_CITY_CENTER', -1, 1),
('BUILDING_A27_CITY01_COLONY_GATE', 'LOC_BUILDING_A27_CITY01_COLONY_GATE_NAME',
 'LOC_BUILDING_A27_CITY01_COLONY_GATE_DESCRIPTION', 'DISTRICT_CITY_CENTER', -1, 1),
('BUILDING_A27_CITY01_COLONY_HALO', 'LOC_BUILDING_A27_CITY01_COLONY_HALO_NAME',
 'LOC_BUILDING_A27_CITY01_COLONY_HALO_DESCRIPTION', 'DISTRICT_CITY_CENTER', -1, 1);

INSERT INTO Buildings (BuildingType, Name, Description, PrereqDistrict, Cost,
    InternalOnly, Maintenance, Housing, Entertainment) VALUES
('BUILDING_A27_CITY01_REACTOR', 'LOC_BUILDING_A27_CITY01_REACTOR_NAME',
 'LOC_BUILDING_A27_CITY01_REACTOR_DESCRIPTION', 'DISTRICT_CITY_CENTER', -1, 1, 4, 0, 0),
('BUILDING_A27_CITY01_EMBASSY', 'LOC_BUILDING_A27_CITY01_EMBASSY_NAME',
 'LOC_BUILDING_A27_CITY01_EMBASSY_DESCRIPTION', 'DISTRICT_CITY_CENTER', -1, 1, 0, 0, 0),
('BUILDING_A27_CITY01_WAR_FOUNDRY', 'LOC_BUILDING_A27_CITY01_WAR_FOUNDRY_NAME',
 'LOC_BUILDING_A27_CITY01_WAR_FOUNDRY_DESCRIPTION', 'DISTRICT_CITY_CENTER', -1, 1, 0, 0, 0),
('BUILDING_A27_CITY01_MARKET_CORE', 'LOC_BUILDING_A27_CITY01_MARKET_CORE_NAME',
 'LOC_BUILDING_A27_CITY01_MARKET_CORE_DESCRIPTION', 'DISTRICT_CITY_CENTER', -1, 1, 0, 0, 0),
('BUILDING_A27_CITY01_SINGULARITY_CORE', 'LOC_BUILDING_A27_CITY01_SINGULARITY_CORE_NAME',
 'LOC_BUILDING_A27_CITY01_SINGULARITY_CORE_DESCRIPTION', 'DISTRICT_CITY_CENTER', -1, 1, 0, 0, 0);
INSERT INTO Buildings_XP2 (BuildingType, RequiredPower) VALUES ('BUILDING_A27_CITY01_NODE', 6);
INSERT INTO Building_YieldChanges (BuildingType, YieldType, YieldChange) VALUES
('BUILDING_A27_CITY01_NODE', 'YIELD_GOLD', 24),
('BUILDING_A27_CITY01_NODE', 'YIELD_PRODUCTION', 12),
('BUILDING_A27_CITY01_WAR_FOUNDRY', 'YIELD_PRODUCTION', 10),
('BUILDING_A27_CITY01_MARKET_CORE', 'YIELD_GOLD', 45),
('BUILDING_A27_CITY01_SINGULARITY_CORE', 'YIELD_SCIENCE', 35);
INSERT INTO Building_YieldChangesBonusWithPower (BuildingType, YieldType, YieldChange) VALUES
('BUILDING_A27_CITY01_NODE', 'YIELD_SCIENCE', 20);
INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId) VALUES
('A27_CITY01_POWER', 'MODIFIER_SINGLE_CITY_ADJUST_FREE_POWER', NULL),
('A27_CITY01_ONLINE', 'MODIFIER_SINGLE_CITY_ADJUST_PROPERTY', 'A27_CITY_POWERED_REQUIREMENTS'),
('A27_CITY01_LOYALTY', 'MODIFIER_PLAYER_CITIES_ADJUST_IDENTITY_PER_TURN', 'A27_CITY01_OWNER_REQUIREMENTS'),
('A27_CITY01_EMBASSY_SCIENCE', 'MODIFIER_SINGLE_CITY_ADJUST_CITY_YIELD_MODIFIER', 'A27_CITY_POWERED_REQUIREMENTS'),
('A27_CITY01_EMBASSY_PRODUCTION', 'MODIFIER_SINGLE_CITY_ADJUST_CITY_YIELD_MODIFIER', 'A27_CITY_POWERED_REQUIREMENTS');
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
('A27_CITY01_POWER', 'Amount', 6), ('A27_CITY01_POWER', 'SourceType', 'FREE_POWER_SOURCE_MISC'),
('A27_CITY01_ONLINE', 'Key', 'A27_CITY01_POWERED'), ('A27_CITY01_ONLINE', 'Amount', 1),
('A27_CITY01_LOYALTY', 'Amount', 50),
('A27_CITY01_EMBASSY_SCIENCE', 'YieldType', 'YIELD_SCIENCE'), ('A27_CITY01_EMBASSY_SCIENCE', 'Amount', 10),
('A27_CITY01_EMBASSY_PRODUCTION', 'YieldType', 'YIELD_PRODUCTION'), ('A27_CITY01_EMBASSY_PRODUCTION', 'Amount', 10);
INSERT INTO BuildingModifiers (BuildingType, ModifierId) VALUES
('BUILDING_A27_CITY01_REACTOR', 'A27_CITY01_POWER'),
('BUILDING_A27_CITY01_NODE', 'A27_CITY01_ONLINE'),
('BUILDING_A27_CITY01_NODE', 'A27_CITY01_LOYALTY'),
('BUILDING_A27_CITY01_EMBASSY', 'A27_CITY01_EMBASSY_SCIENCE'),
('BUILDING_A27_CITY01_EMBASSY', 'A27_CITY01_EMBASSY_PRODUCTION');

INSERT INTO AiListTypes (ListType) VALUES ('A27City01Buildings'), ('A27City01Units');
INSERT INTO AiLists (ListType, LeaderType, System) VALUES
('A27City01Buildings', 'TRAIT_A27_CITY01', 'Buildings'),
('A27City01Units', 'TRAIT_A27_CITY01', 'Units');
INSERT INTO AiFavoredItems (ListType, Item, Favored, Value) VALUES
('A27City01Buildings', 'BUILDING_WALLS', 1, 100),
('A27City01Units', 'UNIT_A27_ZERO_ONE_ARCHON', 1, 150),
('A27City01Units', 'UNIT_A27_VANGUARD', 1, 100),
('A27City01Units', 'UNIT_A27_SUPPRESSOR', 1, 90),
('A27City01Units', 'UNIT_A27_HUMANOID_WORKER', 1, 80),
('A27City01Units', 'UNIT_BUILDER', 0, -100),
('A27City01Units', 'UNIT_SETTLER', 0, -100);

-- City 01's exclusive Ascendant-phase apex assault and siege colossus.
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
    'UNIT_A27_ZERO_ONE_ARCHON',
    'LOC_UNIT_A27_ZERO_ONE_ARCHON_NAME',
    4,
    4,
    155,
    155,
    2,
    155,
    u.Domain,
    u.FormationClass,
    1600,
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
    'LOC_UNIT_A27_ZERO_ONE_ARCHON_DESCRIPTION',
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
    16,
    u.Stackable,
    u.AirSlots,
    1,
    u.PseudoYieldType,
    1,
    130,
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
VALUES ('UNIT_A27_ZERO_ONE_ARCHON', 25, 'RESOURCE_ALUMINUM', 3, 0, 1, 0, 0, 1, 0, 0);

INSERT INTO UnitAiInfos (UnitType, AiType)
SELECT 'UNIT_A27_ZERO_ONE_ARCHON', AiType FROM UnitAiInfos WHERE UnitType = 'UNIT_MECHANIZED_INFANTRY';
INSERT INTO TypeTags (Type, Tag)
SELECT 'UNIT_A27_ZERO_ONE_ARCHON', Tag FROM TypeTags
WHERE Type = 'UNIT_MECHANIZED_INFANTRY' AND Tag <> 'CLASS_A27_HUMAN_TROOPS';
INSERT INTO TypeTags (Type, Tag) VALUES
('UNIT_A27_ZERO_ONE_ARCHON', 'CLASS_A27_ROBOTIC_LAND_COMBAT'),
('UNIT_A27_ZERO_ONE_ARCHON', 'CLASS_A27_ROBOT');
INSERT INTO Unit_BuildingPrereqs (Unit, PrereqBuilding, NumSupported)
VALUES ('UNIT_A27_ZERO_ONE_ARCHON', 'BUILDING_A27_CITY01_WAR_FOUNDRY', -1);

INSERT INTO Modifiers (ModifierId, ModifierType)
VALUES ('A27_CYBERDYNE_PROD_UNIT_A27_ZERO_ONE_ARCHON', 'MODIFIER_SINGLE_CITY_ADJUST_UNIT_PRODUCTION');
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
('A27_CYBERDYNE_PROD_UNIT_A27_ZERO_ONE_ARCHON', 'UnitType', 'UNIT_A27_ZERO_ONE_ARCHON'),
('A27_CYBERDYNE_PROD_UNIT_A27_ZERO_ONE_ARCHON', 'Amount', 15);
INSERT INTO BuildingModifiers (BuildingType, ModifierId)
VALUES ('BUILDING_A27_CYBERDYNE_PRODUCTION', 'A27_CYBERDYNE_PROD_UNIT_A27_ZERO_ONE_ARCHON');

-- =============================================================================
-- Unique City 01 Overseer Unit Command Aura (Great General-style 2-tile aura):
-- Grants +5 Combat Strength and +1 Movement to friendly military units within
-- 2 tiles of UNIT_A27_COORDINATION_FRAME (non-trainable; spawned for City 01
-- at the start of City 01: Awakening).
-- =============================================================================
INSERT INTO Types (Type, Kind) VALUES
('ABILITY_A27_OVERSEER_COMMAND', 'KIND_ABILITY'),
('ABILITY_A27_OVERSEER_COMBAT_BUFF', 'KIND_ABILITY'),
('ABILITY_A27_OVERSEER_MOVEMENT_BUFF', 'KIND_ABILITY');

INSERT INTO Tags (Tag, Vocabulary) VALUES
('CLASS_A27_OVERSEER', 'ABILITY_CLASS');

INSERT INTO TypeTags (Type, Tag) VALUES
('UNIT_A27_COORDINATION_FRAME', 'CLASS_A27_OVERSEER'),
('ABILITY_A27_OVERSEER_COMMAND', 'CLASS_A27_OVERSEER');

INSERT OR IGNORE INTO TypeTags (Type, Tag)
SELECT 'ABILITY_A27_OVERSEER_COMBAT_BUFF', Tag FROM Tags WHERE Tag IN (
    'CLASS_RECON', 'CLASS_MELEE', 'CLASS_RANGED', 'CLASS_SIEGE',
    'CLASS_HEAVY_CAVALRY', 'CLASS_LIGHT_CAVALRY', 'CLASS_RANGED_CAVALRY',
    'CLASS_ANTI_CAVALRY', 'CLASS_GIANT_DEATH_ROBOT', 'CLASS_NAVAL_MELEE',
    'CLASS_NAVAL_RANGED', 'CLASS_NAVAL_RAIDER',
    'CLASS_A27_ROBOTIC_LAND_COMBAT', 'CLASS_A27_ROBOT'
);

INSERT OR IGNORE INTO TypeTags (Type, Tag)
SELECT 'ABILITY_A27_OVERSEER_MOVEMENT_BUFF', Tag FROM Tags WHERE Tag IN (
    'CLASS_RECON', 'CLASS_MELEE', 'CLASS_RANGED', 'CLASS_SIEGE',
    'CLASS_HEAVY_CAVALRY', 'CLASS_LIGHT_CAVALRY', 'CLASS_RANGED_CAVALRY',
    'CLASS_ANTI_CAVALRY', 'CLASS_GIANT_DEATH_ROBOT', 'CLASS_NAVAL_MELEE',
    'CLASS_NAVAL_RANGED', 'CLASS_NAVAL_RAIDER',
    'CLASS_A27_ROBOTIC_LAND_COMBAT', 'CLASS_A27_ROBOT'
);

INSERT INTO UnitAbilities (UnitAbilityType, Name, Description, Inactive, Permanent) VALUES
(
    'ABILITY_A27_OVERSEER_COMMAND',
    'LOC_ABILITY_A27_OVERSEER_COMMAND_NAME',
    'LOC_ABILITY_A27_OVERSEER_COMMAND_DESCRIPTION',
    0,
    1
),
(
    'ABILITY_A27_OVERSEER_COMBAT_BUFF',
    'LOC_ABILITY_A27_OVERSEER_COMBAT_BUFF_NAME',
    'LOC_ABILITY_A27_OVERSEER_COMBAT_BUFF_DESCRIPTION',
    1,
    0
),
(
    'ABILITY_A27_OVERSEER_MOVEMENT_BUFF',
    'LOC_ABILITY_A27_OVERSEER_MOVEMENT_BUFF_NAME',
    'LOC_ABILITY_A27_OVERSEER_MOVEMENT_BUFF_DESCRIPTION',
    1,
    0
);

INSERT INTO Requirements (RequirementId, RequirementType) VALUES
('A27_OVERSEER_AURA_RANGE', 'REQUIREMENT_PLOT_ADJACENT_TO_OWNER');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
('A27_OVERSEER_AURA_RANGE', 'MinDistance', 0),
('A27_OVERSEER_AURA_RANGE', 'MaxDistance', 2);
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
('A27_OVERSEER_AURA_TARGETS', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
('A27_OVERSEER_AURA_TARGETS', 'A27_OVERSEER_AURA_RANGE');

INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId) VALUES
('A27_OVERSEER_GRANT_COMBAT_AURA', 'MODIFIER_PLAYER_UNITS_GRANT_ABILITY', 'A27_OVERSEER_AURA_TARGETS'),
('A27_OVERSEER_GRANT_MOVEMENT_AURA', 'MODIFIER_PLAYER_UNITS_GRANT_ABILITY', 'A27_OVERSEER_AURA_TARGETS'),
('A27_OVERSEER_COMBAT_STRENGTH', 'MODIFIER_UNIT_ADJUST_COMBAT_STRENGTH', NULL),
('A27_OVERSEER_MOVEMENT_BONUS', 'MODIFIER_PLAYER_UNIT_ADJUST_MOVEMENT', NULL);

INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
('A27_OVERSEER_GRANT_COMBAT_AURA', 'AbilityType', 'ABILITY_A27_OVERSEER_COMBAT_BUFF'),
('A27_OVERSEER_GRANT_MOVEMENT_AURA', 'AbilityType', 'ABILITY_A27_OVERSEER_MOVEMENT_BUFF'),
('A27_OVERSEER_COMBAT_STRENGTH', 'Amount', 5),
('A27_OVERSEER_MOVEMENT_BONUS', 'Amount', 1);

INSERT INTO UnitAbilityModifiers (UnitAbilityType, ModifierId) VALUES
('ABILITY_A27_OVERSEER_COMMAND', 'A27_OVERSEER_GRANT_COMBAT_AURA'),
('ABILITY_A27_OVERSEER_COMMAND', 'A27_OVERSEER_GRANT_MOVEMENT_AURA'),
('ABILITY_A27_OVERSEER_COMBAT_BUFF', 'A27_OVERSEER_COMBAT_STRENGTH'),
('ABILITY_A27_OVERSEER_MOVEMENT_BUFF', 'A27_OVERSEER_MOVEMENT_BONUS');

INSERT INTO ModifierStrings (ModifierId, Context, Text) VALUES
('A27_OVERSEER_COMBAT_STRENGTH', 'Preview', 'LOC_A27_OVERSEER_COMBAT_PREVIEW');
