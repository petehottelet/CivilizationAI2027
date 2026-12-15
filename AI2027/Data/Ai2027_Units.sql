-- New training choices using the owner's installed models and animations.
-- Existing unit balance and upgrade lines are unchanged.
CREATE TEMP TABLE A27_UnitTemplates (UnitType TEXT, BaseType TEXT, StageBuilding TEXT);
INSERT INTO A27_UnitTemplates VALUES
('UNIT_A27_SENTINEL_DRONE', 'UNIT_DRONE', 'BUILDING_A27_RECRUIT_AI'),
('UNIT_A27_AUTONOMOUS_ARMOR', 'UNIT_MODERN_ARMOR', 'BUILDING_A27_RECRUIT_AGI'),
('UNIT_A27_ADAPTIVE_SIEGE', 'UNIT_ROCKET_ARTILLERY', 'BUILDING_A27_RECRUIT_SI'),
('UNIT_A27_HUMANOID_WORKER', 'UNIT_BUILDER', 'BUILDING_A27_RECRUIT_AI'),
('UNIT_A27_SERVICE_HUMANOID', 'UNIT_MEDIC', 'BUILDING_A27_RECRUIT_AI'),
('UNIT_A27_ADVANCED_LOGISTICS_DRONE', 'UNIT_MEDIC', 'BUILDING_A27_RECRUIT_AGENTIC'),
('UNIT_A27_GUARDIAN', 'UNIT_INFANTRY', 'BUILDING_A27_RECRUIT_AI'),
('UNIT_A27_VANGUARD', 'UNIT_MECHANIZED_INFANTRY', 'BUILDING_A27_RECRUIT_AGI'),
('UNIT_A27_SUPPRESSOR', 'UNIT_MACHINE_GUN', 'BUILDING_A27_RECRUIT_AGI'),
('UNIT_A27_T800', 'UNIT_MECHANIZED_INFANTRY', 'BUILDING_A27_RECRUIT_CYBERDYNE_AGI');

INSERT INTO Types (Type, Kind)
SELECT UnitType, 'KIND_UNIT' FROM A27_UnitTemplates;
INSERT INTO Units
    (UnitType, Name, Description, BaseSightRange, BaseMoves, Combat, RangedCombat,
     Range, Bombard, Domain, FormationClass, Cost, CanCapture, PromotionClass,
     PrereqTech, StrategicResource, PurchaseYield, Maintenance, Stackable,
     CanTargetAir, PseudoYieldType, ZoneOfControl, AntiAirCombat, AdvisorType,
     BuildCharges, CanRetreatWhenCaptured, CanEarnExperience)
SELECT t.UnitType, 'LOC_' || t.UnitType || '_NAME', 'LOC_' || t.UnitType || '_DESCRIPTION',
       u.BaseSightRange, u.BaseMoves, u.Combat, u.RangedCombat, u.Range, u.Bombard,
       u.Domain, u.FormationClass, u.Cost, u.CanCapture, u.PromotionClass,
       u.PrereqTech, u.StrategicResource, u.PurchaseYield, u.Maintenance, u.Stackable,
       u.CanTargetAir, u.PseudoYieldType, u.ZoneOfControl, u.AntiAirCombat, u.AdvisorType,
       u.BuildCharges, u.CanRetreatWhenCaptured, u.CanEarnExperience
FROM A27_UnitTemplates t JOIN Units u ON u.UnitType = t.BaseType;

-- Sight is inherited from the native Drone (5); only movement is improved.
UPDATE Units SET Cost = 420, Maintenance = 5, BaseMoves = 4,
                 PrereqTech = 'TECH_COMPUTERS', StrategicResource = 'RESOURCE_ALUMINUM'
WHERE UnitType = 'UNIT_A27_SENTINEL_DRONE';
UPDATE Units SET Cost = 820, Maintenance = 9, Combat = 107, BaseMoves = 5,
                 PrereqTech = 'TECH_ROBOTICS', StrategicResource = 'RESOURCE_ALUMINUM'
WHERE UnitType = 'UNIT_A27_AUTONOMOUS_ARMOR';
-- 140 bombard sits +40 above Rocket Artillery and contests cities and GDRs without one-hit kills.
UPDATE Units SET Cost = 1200, Maintenance = 11, Combat = 100, Bombard = 140,
                 CanCapture = 0, PrereqTech = 'TECH_ADVANCED_AI',
                 StrategicResource = 'RESOURCE_ALUMINUM'
WHERE UnitType = 'UNIT_A27_ADAPTIVE_SIEGE';

UPDATE Units SET Cost = 260, Maintenance = 2, BaseMoves = 3, BuildCharges = 8,
                 PrereqTech = 'TECH_COMPUTERS', StrategicResource = 'RESOURCE_ALUMINUM',
                 CostProgressionModel = 'COST_PROGRESSION_PREVIOUS_COPIES', CostProgressionParam1 = 10
WHERE UnitType = 'UNIT_A27_HUMANOID_WORKER';
UPDATE Units SET Cost = 280, Maintenance = 2, BaseMoves = 3,
                 PrereqTech = 'TECH_COMPUTERS', StrategicResource = 'RESOURCE_ALUMINUM'
WHERE UnitType = 'UNIT_A27_SERVICE_HUMANOID';
UPDATE Units SET Cost = 360, Maintenance = 3, BaseMoves = 4, Combat = 0,
                 RangedCombat = 0, Bombard = 0, Range = 0, CanCapture = 0,
                 PrereqTech = 'TECH_TELECOMMUNICATIONS', StrategicResource = 'RESOURCE_ALUMINUM'
WHERE UnitType = 'UNIT_A27_ADVANCED_LOGISTICS_DRONE';
UPDATE Units SET Cost = 660, Maintenance = 8, Combat = 98, BaseMoves = 3,
                 PrereqTech = 'TECH_COMPUTERS', StrategicResource = 'RESOURCE_ALUMINUM'
WHERE UnitType = 'UNIT_A27_GUARDIAN';
UPDATE Units SET Cost = 780, Maintenance = 9, Combat = 105, BaseMoves = 3,
                 PrereqTech = 'TECH_ROBOTICS', StrategicResource = 'RESOURCE_ALUMINUM'
WHERE UnitType = 'UNIT_A27_VANGUARD';
UPDATE Units SET Cost = 720, Maintenance = 8, Combat = 72, RangedCombat = 86, Range = 2,
                 BaseMoves = 3, PrereqTech = 'TECH_ROBOTICS', StrategicResource = 'RESOURCE_ALUMINUM'
WHERE UnitType = 'UNIT_A27_SUPPRESSOR';
UPDATE Units SET Cost = 1050, Maintenance = 12, Combat = 112, RangedCombat = 0, Bombard = 0,
                 Range = 0, BaseMoves = 3, PrereqTech = 'TECH_ROBOTICS',
                 StrategicResource = 'RESOURCE_ALUMINUM'
WHERE UnitType = 'UNIT_A27_T800';

INSERT INTO UnitAiInfos (UnitType, AiType)
SELECT t.UnitType, a.AiType FROM A27_UnitTemplates t
JOIN UnitAiInfos a ON a.UnitType = t.BaseType;
INSERT INTO TypeTags (Type, Tag)
SELECT t.UnitType, a.Tag FROM A27_UnitTemplates t
JOIN TypeTags a ON a.Type = t.BaseType;
INSERT INTO Unit_BuildingPrereqs (Unit, PrereqBuilding, NumSupported)
SELECT UnitType, StageBuilding, -1 FROM A27_UnitTemplates;
INSERT INTO Units_XP2 (UnitType, ResourceCost, ResourceMaintenanceType, ResourceMaintenanceAmount)
VALUES
('UNIT_A27_SENTINEL_DRONE', 10, 'RESOURCE_ALUMINUM', 1),
('UNIT_A27_AUTONOMOUS_ARMOR', 20, 'RESOURCE_ALUMINUM', 1),
('UNIT_A27_ADAPTIVE_SIEGE', 30, 'RESOURCE_ALUMINUM', 2),
('UNIT_A27_HUMANOID_WORKER', 10, NULL, 0),
('UNIT_A27_SERVICE_HUMANOID', 5, NULL, 0),
('UNIT_A27_ADVANCED_LOGISTICS_DRONE', 10, NULL, 0),
('UNIT_A27_GUARDIAN', 10, 'RESOURCE_ALUMINUM', 1),
('UNIT_A27_VANGUARD', 20, 'RESOURCE_ALUMINUM', 1),
('UNIT_A27_SUPPRESSOR', 20, 'RESOURCE_ALUMINUM', 1),
('UNIT_A27_T800', 30, 'RESOURCE_ALUMINUM', 2);

-- Builder charges need the native improvement-permission rows as well.
INSERT INTO Improvement_ValidBuildUnits (ImprovementType, UnitType, ConsumesCharge, ValidRepairOnly)
SELECT ImprovementType, 'UNIT_A27_HUMANOID_WORKER', ConsumesCharge, ValidRepairOnly
FROM Improvement_ValidBuildUnits WHERE UnitType = 'UNIT_BUILDER';
UPDATE Units_XP2 SET CanEarnExperience = 0, CanFormMilitaryFormation = 0
WHERE UnitType IN ('UNIT_A27_HUMANOID_WORKER', 'UNIT_A27_SERVICE_HUMANOID',
                  'UNIT_A27_ADVANCED_LOGISTICS_DRONE', 'UNIT_A27_SENTINEL_DRONE');
-- SI siege batteries cannot merge into Corps/Armies (matching Giant Death Robots).
UPDATE Units_XP2 SET CanFormMilitaryFormation = 0
WHERE UnitType = 'UNIT_A27_ADAPTIVE_SIEGE';
INSERT INTO UnitCaptures (CapturedUnitType, BecomesUnitType)
VALUES ('UNIT_A27_HUMANOID_WORKER', 'UNIT_A27_HUMANOID_WORKER');
DROP TABLE A27_UnitTemplates;
