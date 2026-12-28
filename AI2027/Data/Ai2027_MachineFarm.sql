-- Civ VI adds its own farmyard to IMPROVEMENT_FARM independently of the
-- Landmark selector. Keep the builder command and use a repair-only variant
-- for completed City 01 farms. Read the active Gathering Storm rules.
INSERT INTO Types (Type, Kind) VALUES ('IMPROVEMENT_A27_MACHINE_FARM', 'KIND_IMPROVEMENT');

INSERT INTO Improvements
    (ImprovementType, Name, Description, Icon, Buildable, PlunderType, PlunderAmount,
     Housing, TilesRequired, PrereqTech, PrereqCivic, Workable, Capturable, Removable)
SELECT 'IMPROVEMENT_A27_MACHINE_FARM', 'LOC_A27_C01_IMPROVEMENT_FARM', Description,
       'ICON_A27_C01_IMPROVEMENT_FARM', Buildable, PlunderType, PlunderAmount,
       Housing, TilesRequired, PrereqTech, PrereqCivic, Workable, Capturable, Removable
FROM Improvements WHERE ImprovementType = 'IMPROVEMENT_FARM';

INSERT INTO Improvement_ValidBuildUnits (ImprovementType, UnitType, ConsumesCharge, ValidRepairOnly)
SELECT 'IMPROVEMENT_A27_MACHINE_FARM', UnitType, ConsumesCharge, 1
FROM Improvement_ValidBuildUnits WHERE ImprovementType = 'IMPROVEMENT_FARM';
INSERT INTO Improvement_ValidFeatures (ImprovementType, FeatureType, PrereqTech, PrereqCivic)
SELECT 'IMPROVEMENT_A27_MACHINE_FARM', FeatureType, PrereqTech, PrereqCivic
FROM Improvement_ValidFeatures WHERE ImprovementType = 'IMPROVEMENT_FARM';
INSERT INTO Improvement_ValidTerrains (ImprovementType, TerrainType, PrereqTech, PrereqCivic)
SELECT 'IMPROVEMENT_A27_MACHINE_FARM', TerrainType, PrereqTech, PrereqCivic
FROM Improvement_ValidTerrains WHERE ImprovementType = 'IMPROVEMENT_FARM';
INSERT INTO Improvement_ValidResources (ImprovementType, ResourceType, MustRemoveFeature)
SELECT 'IMPROVEMENT_A27_MACHINE_FARM', ResourceType, MustRemoveFeature
FROM Improvement_ValidResources WHERE ImprovementType = 'IMPROVEMENT_FARM';
INSERT INTO Improvement_YieldChanges (ImprovementType, YieldType, YieldChange)
SELECT 'IMPROVEMENT_A27_MACHINE_FARM', YieldType, YieldChange
FROM Improvement_YieldChanges WHERE ImprovementType = 'IMPROVEMENT_FARM';
INSERT INTO Improvement_BonusYieldChanges (ImprovementType, YieldType, BonusYieldChange, PrereqTech, PrereqCivic)
SELECT 'IMPROVEMENT_A27_MACHINE_FARM', YieldType, BonusYieldChange, PrereqTech, PrereqCivic
FROM Improvement_BonusYieldChanges WHERE ImprovementType = 'IMPROVEMENT_FARM';
INSERT INTO ImprovementModifiers (ImprovementType, ModifierId)
SELECT 'IMPROVEMENT_A27_MACHINE_FARM', ModifierId
FROM ImprovementModifiers WHERE ImprovementType = 'IMPROVEMENT_FARM';
INSERT INTO RandomEvent_PillagedImprovements (ImprovementType, RandomEventType)
SELECT 'IMPROVEMENT_A27_MACHINE_FARM', RandomEventType
FROM RandomEvent_PillagedImprovements WHERE ImprovementType = 'IMPROVEMENT_FARM';

-- Both types count for farm chains, including the switch to mechanized
-- agriculture. Carry forward district adjacencies such as the Observatory.
INSERT INTO Adjacency_YieldChanges
    (ID, Description, YieldType, YieldChange, TilesRequired, AdjacentImprovement,
     PrereqCivic, PrereqTech, ObsoleteCivic, ObsoleteTech)
SELECT 'A27_Machine_' || ID, Description, YieldType, YieldChange, TilesRequired,
       'IMPROVEMENT_A27_MACHINE_FARM', PrereqCivic, PrereqTech, ObsoleteCivic, ObsoleteTech
FROM Adjacency_YieldChanges WHERE AdjacentImprovement = 'IMPROVEMENT_FARM';
INSERT INTO Improvement_Adjacencies (ImprovementType, YieldChangeId)
SELECT ImprovementType, 'A27_Machine_' || YieldChangeId
FROM Improvement_Adjacencies JOIN Adjacency_YieldChanges ON ID = YieldChangeId
WHERE AdjacentImprovement = 'IMPROVEMENT_FARM';
INSERT INTO Improvement_Adjacencies (ImprovementType, YieldChangeId)
SELECT 'IMPROVEMENT_A27_MACHINE_FARM', YieldChangeId
FROM Improvement_Adjacencies WHERE ImprovementType = 'IMPROVEMENT_FARM';
INSERT INTO District_Adjacencies (DistrictType, YieldChangeId)
SELECT DistrictType, 'A27_Machine_' || YieldChangeId
FROM District_Adjacencies JOIN Adjacency_YieldChanges ON ID = YieldChangeId
WHERE AdjacentImprovement = 'IMPROVEMENT_FARM';

-- Keep other conditions in each set intact. An ANY subexpression replaces
-- just the Farm predicate, even when the parent set requires ALL conditions.
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
    ('A27_HAS_MACHINE_FARM', 'REQUIREMENT_PLOT_IMPROVEMENT_TYPE_MATCHES'),
    ('A27_BY_MACHINE_FARM', 'REQUIREMENT_PLOT_ADJACENT_IMPROVEMENT_TYPE_MATCHES'),
    ('A27_HAS_EITHER_FARM', 'REQUIREMENT_REQUIREMENTSET_IS_MET'),
    ('A27_BY_EITHER_FARM', 'REQUIREMENT_REQUIREMENTSET_IS_MET');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
    ('A27_EITHER_FARM', 'REQUIREMENTSET_TEST_ANY'),
    ('A27_NEAR_EITHER_FARM', 'REQUIREMENTSET_TEST_ANY');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
    ('A27_HAS_MACHINE_FARM', 'ImprovementType', 'IMPROVEMENT_A27_MACHINE_FARM'),
    ('A27_BY_MACHINE_FARM', 'ImprovementType', 'IMPROVEMENT_A27_MACHINE_FARM'),
    ('A27_HAS_EITHER_FARM', 'RequirementSetId', 'A27_EITHER_FARM'),
    ('A27_BY_EITHER_FARM', 'RequirementSetId', 'A27_NEAR_EITHER_FARM');
UPDATE RequirementSetRequirements SET RequirementId = 'A27_HAS_EITHER_FARM'
WHERE RequirementId IN ('REQUIRES_PLOT_HAS_FARM', 'REQUIRES_PLOT_HAS_FARM_GRANCOLOMBIA_MAYA');
UPDATE RequirementSetRequirements SET RequirementId = 'A27_BY_EITHER_FARM'
WHERE RequirementId = 'REQUIRES_PLOT_ADJACENT_TO_FARM';
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
    ('A27_EITHER_FARM', 'REQUIRES_PLOT_HAS_FARM'),
    ('A27_EITHER_FARM', 'A27_HAS_MACHINE_FARM'),
    ('A27_NEAR_EITHER_FARM', 'REQUIRES_PLOT_ADJACENT_TO_FARM'),
    ('A27_NEAR_EITHER_FARM', 'A27_BY_MACHINE_FARM');

-- Public Transport awards gold for replacing either farm with a Neighborhood.
INSERT INTO Modifiers (ModifierId, ModifierType)
SELECT 'A27_PUBLIC_TRANSPORT_MACHINE_FARM', ModifierType FROM Modifiers
WHERE ModifierId = 'PUBLICTRANSPORT_FARMREPLACEGOLD';
INSERT INTO ModifierArguments (ModifierId, Name, Value)
SELECT 'A27_PUBLIC_TRANSPORT_MACHINE_FARM', Name,
       CASE WHEN Name = 'ImprovementType' THEN 'IMPROVEMENT_A27_MACHINE_FARM' ELSE Value END
FROM ModifierArguments WHERE ModifierId = 'PUBLICTRANSPORT_FARMREPLACEGOLD';
INSERT INTO PolicyModifiers (PolicyType, ModifierId)
SELECT PolicyType, 'A27_PUBLIC_TRANSPORT_MACHINE_FARM' FROM PolicyModifiers
WHERE ModifierId = 'PUBLICTRANSPORT_FARMREPLACEGOLD';
