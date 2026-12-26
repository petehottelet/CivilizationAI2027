-- Complete native template contracts for the expanded roster.
-- Native models are temporary presentation; no installed meshes are distributed.
CREATE TEMP TABLE A27_ExpandedTemplates (UnitType TEXT, BaseType TEXT, StageBuilding TEXT);
INSERT INTO A27_ExpandedTemplates VALUES
('UNIT_A27_AUTONOMOUS_INFANTRY', 'UNIT_INFANTRY', 'BUILDING_A27_RECRUIT_AI'),
('UNIT_A27_REMOTE_ARMOR', 'UNIT_CAVALRY', 'BUILDING_A27_RECRUIT_AI'),
('UNIT_A27_ADVANCED_FRAME', 'UNIT_MODERN_AT', 'BUILDING_A27_RECRUIT_AGENTIC'),
('UNIT_A27_ADVANCED_ARMOR', 'UNIT_MODERN_ARMOR', 'BUILDING_A27_RECRUIT_AGENTIC'),
('UNIT_A27_PRECISION_DRONE', 'UNIT_BOMBER', 'BUILDING_A27_RECRUIT_AGENTIC'),
('UNIT_A27_HUNTER_INTERCEPTOR', 'UNIT_JET_FIGHTER', 'BUILDING_A27_RECRUIT_AGI'),
('UNIT_A27_COORDINATION_FRAME', 'UNIT_MILITARY_ENGINEER', 'BUILDING_A27_CAN_TRAIN_COORDINATION'),
('UNIT_A27_SI_DRAGON', 'UNIT_JET_BOMBER', 'BUILDING_A27_RECRUIT_SI'),
('UNIT_A27_AERIAL_HUNTER_KILLER', 'UNIT_HELICOPTER', 'BUILDING_A27_RECRUIT_CYBERDYNE_AGI'),
('UNIT_A27_HUNTER_KILLER_TANK', 'UNIT_TANK', 'BUILDING_A27_RECRUIT_CYBERDYNE_AGI'),
('UNIT_A27_PATHFINDER_SCOUT', 'UNIT_SCOUT', 'BUILDING_A27_RECRUIT_AGENTIC');

INSERT INTO Types (Type, Kind) SELECT UnitType, 'KIND_UNIT' FROM A27_ExpandedTemplates;

INSERT INTO Units
    (UnitType, Name, BaseSightRange, BaseMoves, Combat, RangedCombat, Range, Bombard, Domain, FormationClass, Cost, PopulationCost, FoundCity, FoundReligion, MakeTradeRoute, EvangelizeBelief, LaunchInquisition, RequiresInquisition, BuildCharges, ReligiousStrength, ReligionEvictPercent, SpreadCharges, ReligiousHealCharges, ExtractsArtifacts, Description, Flavor, CanCapture, CanRetreatWhenCaptured, TraitType, AllowBarbarians, CostProgressionModel, CostProgressionParam1, PromotionClass, InitialLevel, NumRandomChoices, PrereqTech, PrereqCivic, PrereqDistrict, PrereqPopulation, LeaderType, CanTrain, StrategicResource, PurchaseYield, MustPurchase, Maintenance, Stackable, AirSlots, CanTargetAir, PseudoYieldType, ZoneOfControl, AntiAirCombat, Spy, WMDCapable, ParkCharges, IgnoreMoves, TeamVisibility, ObsoleteTech, ObsoleteCivic, MandatoryObsoleteTech, MandatoryObsoleteCivic, AdvisorType, EnabledByReligion, TrackReligion, DisasterCharges, UseMaxMeleeTrainedStrength, ImmediatelyName, CanEarnExperience)
SELECT t.UnitType, 'LOC_' || t.UnitType || '_NAME', u.BaseSightRange, u.BaseMoves, u.Combat, u.RangedCombat, u.Range, u.Bombard, u.Domain, u.FormationClass, u.Cost, u.PopulationCost, u.FoundCity, u.FoundReligion, u.MakeTradeRoute, u.EvangelizeBelief, u.LaunchInquisition, u.RequiresInquisition, u.BuildCharges, u.ReligiousStrength, u.ReligionEvictPercent, u.SpreadCharges, u.ReligiousHealCharges, u.ExtractsArtifacts, 'LOC_' || t.UnitType || '_DESCRIPTION', u.Flavor, u.CanCapture, u.CanRetreatWhenCaptured, u.TraitType, u.AllowBarbarians, u.CostProgressionModel, u.CostProgressionParam1, u.PromotionClass, u.InitialLevel, u.NumRandomChoices, u.PrereqTech, u.PrereqCivic, u.PrereqDistrict, u.PrereqPopulation, u.LeaderType, u.CanTrain, u.StrategicResource, u.PurchaseYield, u.MustPurchase, u.Maintenance, u.Stackable, u.AirSlots, u.CanTargetAir, u.PseudoYieldType, u.ZoneOfControl, u.AntiAirCombat, u.Spy, u.WMDCapable, u.ParkCharges, u.IgnoreMoves, u.TeamVisibility, u.ObsoleteTech, u.ObsoleteCivic, u.MandatoryObsoleteTech, u.MandatoryObsoleteCivic, u.AdvisorType, u.EnabledByReligion, u.TrackReligion, u.DisasterCharges, u.UseMaxMeleeTrainedStrength, u.ImmediatelyName, u.CanEarnExperience
FROM A27_ExpandedTemplates t JOIN Units u ON u.UnitType=t.BaseType;

-- Light industrial infantry trades Guardian Humanoid armor for mobility and lower upkeep.
UPDATE Units SET ObsoleteTech=NULL, ObsoleteCivic=NULL, MandatoryObsoleteTech=NULL, MandatoryObsoleteCivic=NULL
WHERE UnitType IN (SELECT UnitType FROM A27_ExpandedTemplates);
UPDATE Units SET Cost=560, Maintenance=6, Combat=96, BaseMoves=4, BaseSightRange=3,
    PrereqTech='TECH_COMPUTERS', StrategicResource='RESOURCE_ALUMINUM'
WHERE UnitType='UNIT_A27_AUTONOMOUS_INFANTRY';
UPDATE Units SET Cost=620, Maintenance=7, Combat=97, BaseMoves=5, BaseSightRange=3, PrereqTech='TECH_COMPUTERS', StrategicResource='RESOURCE_ALUMINUM' WHERE UnitType='UNIT_A27_REMOTE_ARMOR';
UPDATE Units SET Cost=700, Maintenance=8, Combat=100, BaseMoves=3, PrereqTech='TECH_TELECOMMUNICATIONS', StrategicResource='RESOURCE_ALUMINUM' WHERE UnitType='UNIT_A27_ADVANCED_FRAME';
UPDATE Units SET Cost=740, Maintenance=9, Combat=102, BaseMoves=4, PrereqTech='TECH_TELECOMMUNICATIONS', StrategicResource='RESOURCE_ALUMINUM' WHERE UnitType='UNIT_A27_ADVANCED_ARMOR';
UPDATE Units SET Cost=740, Maintenance=8, Combat=95, Bombard=125, Range=15, CanCapture=0, StrategicResource='RESOURCE_ALUMINUM' WHERE UnitType='UNIT_A27_PRECISION_DRONE';
UPDATE Units SET Cost=715, Maintenance=10, Combat=115, RangedCombat=115, Range=7, StrategicResource='RESOURCE_ALUMINUM' WHERE UnitType='UNIT_A27_HUNTER_INTERCEPTOR';
UPDATE Units SET Cost=400, Maintenance=4, BaseMoves=6, BaseSightRange=4, BuildCharges=4, PrereqTech='TECH_ADVANCED_AI', StrategicResource='RESOURCE_ALUMINUM', CanTrain=0, MustPurchase=0, PurchaseYield=NULL WHERE UnitType='UNIT_A27_COORDINATION_FRAME';
UPDATE Units SET Cost=1200, Maintenance=14, Combat=110, Bombard=140, StrategicResource='RESOURCE_ALUMINUM' WHERE UnitType='UNIT_A27_SI_DRAGON';
-- Cyberdyne vehicles become available with Robotics (AGI) once the civilization holds a Cyberdyne license.
-- The gunship retains Helicopter hover/light-cavalry rules, not airbase missions.
UPDATE Units SET Cost=780, Maintenance=9, Combat=104, BaseMoves=5, BaseSightRange=4, PrereqTech='TECH_ROBOTICS', StrategicResource='RESOURCE_ALUMINUM' WHERE UnitType='UNIT_A27_AERIAL_HUNTER_KILLER';
UPDATE Units SET Cost=900, Maintenance=10, Combat=110, BaseMoves=5, BaseSightRange=3, PrereqTech='TECH_ROBOTICS', StrategicResource='RESOURCE_ALUMINUM' WHERE UnitType='UNIT_A27_HUNTER_KILLER_TANK';

INSERT INTO Units_XP2 (UnitType, TourismBomb, CanEarnExperience, TourismBombPossible, CanFormMilitaryFormation, MajorCivOnly, CanCauseDisasters, CanSacrificeUnits)
SELECT t.UnitType, COALESCE(u.TourismBomb, 0), COALESCE(u.CanEarnExperience, 1), COALESCE(u.TourismBombPossible, 0), COALESCE(u.CanFormMilitaryFormation, 1), COALESCE(u.MajorCivOnly, 0), COALESCE(u.CanCauseDisasters, 0), COALESCE(u.CanSacrificeUnits, 0)
FROM A27_ExpandedTemplates t LEFT JOIN Units_XP2 u ON u.UnitType=t.BaseType;
UPDATE Units_XP2 SET ResourceCost=10, ResourceMaintenanceType='RESOURCE_ALUMINUM', ResourceMaintenanceAmount=1 WHERE UnitType='UNIT_A27_REMOTE_ARMOR';
UPDATE Units_XP2 SET ResourceCost=5, ResourceMaintenanceType=NULL,
    ResourceMaintenanceAmount=0 WHERE UnitType='UNIT_A27_AUTONOMOUS_INFANTRY';
UPDATE Units_XP2 SET ResourceCost=15, ResourceMaintenanceType='RESOURCE_ALUMINUM', ResourceMaintenanceAmount=1 WHERE UnitType='UNIT_A27_ADVANCED_FRAME';
UPDATE Units_XP2 SET ResourceCost=20, ResourceMaintenanceType='RESOURCE_ALUMINUM', ResourceMaintenanceAmount=1 WHERE UnitType='UNIT_A27_ADVANCED_ARMOR';
UPDATE Units_XP2 SET ResourceCost=15, ResourceMaintenanceType='RESOURCE_ALUMINUM', ResourceMaintenanceAmount=1 WHERE UnitType='UNIT_A27_PRECISION_DRONE';
UPDATE Units_XP2 SET ResourceCost=20, ResourceMaintenanceType='RESOURCE_ALUMINUM', ResourceMaintenanceAmount=1 WHERE UnitType='UNIT_A27_HUNTER_INTERCEPTOR';
UPDATE Units_XP2 SET ResourceCost=10, ResourceMaintenanceType=NULL, ResourceMaintenanceAmount=0 WHERE UnitType='UNIT_A27_COORDINATION_FRAME';
UPDATE Units_XP2 SET ResourceCost=30, ResourceMaintenanceType='RESOURCE_ALUMINUM', ResourceMaintenanceAmount=2 WHERE UnitType='UNIT_A27_SI_DRAGON';
UPDATE Units_XP2 SET ResourceCost=20, ResourceMaintenanceType='RESOURCE_ALUMINUM', ResourceMaintenanceAmount=2 WHERE UnitType IN ('UNIT_A27_AERIAL_HUNTER_KILLER', 'UNIT_A27_HUNTER_KILLER_TANK');

INSERT INTO UnitAiInfos (UnitType, AiType)
SELECT t.UnitType, a.AiType FROM A27_ExpandedTemplates t JOIN UnitAiInfos a ON a.UnitType=t.BaseType;
INSERT INTO TypeTags (Type, Tag)
SELECT t.UnitType, a.Tag FROM A27_ExpandedTemplates t JOIN TypeTags a ON a.Type=t.BaseType;
-- Coordination eligibility combines SI authority with an intact local Armory.
-- One token enforces both conditions without depending on multi-building OR semantics.
INSERT INTO Unit_BuildingPrereqs (Unit, PrereqBuilding, NumSupported)
SELECT UnitType, StageBuilding, -1 FROM A27_ExpandedTemplates;
INSERT INTO Improvement_ValidBuildUnits (ImprovementType, UnitType, ConsumesCharge, ValidRepairOnly)
SELECT ImprovementType, 'UNIT_A27_COORDINATION_FRAME', ConsumesCharge, ValidRepairOnly FROM Improvement_ValidBuildUnits WHERE UnitType='UNIT_MILITARY_ENGINEER';
INSERT INTO Route_ValidBuildUnits (RouteType, UnitType)
SELECT RouteType, 'UNIT_A27_COORDINATION_FRAME' FROM Route_ValidBuildUnits WHERE UnitType='UNIT_MILITARY_ENGINEER';
INSERT INTO District_BuildChargeProductions (DistrictType, UnitType, PercentProductionPerCharge)
SELECT DistrictType, 'UNIT_A27_COORDINATION_FRAME', PercentProductionPerCharge FROM District_BuildChargeProductions WHERE UnitType='UNIT_MILITARY_ENGINEER';
INSERT INTO Building_BuildChargeProductions (BuildingType, UnitType, PercentProductionPerCharge)
SELECT BuildingType, 'UNIT_A27_COORDINATION_FRAME', PercentProductionPerCharge FROM Building_BuildChargeProductions WHERE UnitType='UNIT_MILITARY_ENGINEER';
DROP TABLE A27_ExpandedTemplates;

-- A fast sensor platform with light defensive strength, not a second assault unit.
-- Native Scout class/AI tags retain recon promotions and the Auto Explore action.
UPDATE Units SET Cost=360, Maintenance=3, Combat=45, RangedCombat=0, Bombard=0,
    Range=0, BaseMoves=8, BaseSightRange=4, PrereqTech='TECH_TELECOMMUNICATIONS',
    StrategicResource='RESOURCE_ALUMINUM' WHERE UnitType='UNIT_A27_PATHFINDER_SCOUT';
UPDATE Units_XP2 SET ResourceCost=5, ResourceMaintenanceType=NULL,
    ResourceMaintenanceAmount=0 WHERE UnitType='UNIT_A27_PATHFINDER_SCOUT';
