-- Autonomous naval raiders. Native stealth, detection and promotions are retained.
-- Each tier is a separate recruitment choice; no upgrade bypasses the laboratory gate.
CREATE TEMP TABLE A27_SubmarineTemplates
    (UnitType TEXT, BaseType TEXT, StageBuilding TEXT, Tech TEXT, Cost INTEGER,
     Gold INTEGER, Combat INTEGER, Ranged INTEGER, Moves INTEGER, Sight INTEGER,
     Aluminum INTEGER, Upkeep INTEGER);
INSERT INTO A27_SubmarineTemplates VALUES
('UNIT_A27_AGENTIC_SUBMARINE', 'UNIT_SUBMARINE', 'BUILDING_A27_RECRUIT_AGENTIC', 'TECH_TELECOMMUNICATIONS', 650, 7, 70, 80, 5, 3, 15, 1),
('UNIT_A27_AGI_SUBMARINE', 'UNIT_SUBMARINE', 'BUILDING_A27_RECRUIT_AGI', 'TECH_ROBOTICS', 800, 9, 80, 90, 6, 3, 20, 1),
('UNIT_A27_SI_SUBMARINE', 'UNIT_SUBMARINE', 'BUILDING_A27_RECRUIT_SI', 'TECH_ADVANCED_AI', 1300, 11, 100, 110, 6, 4, 30, 2);

INSERT INTO Types (Type, Kind) SELECT UnitType, 'KIND_UNIT' FROM A27_SubmarineTemplates;
INSERT INTO Units
    (UnitType, Name, BaseSightRange, BaseMoves, Combat, RangedCombat, Range, Bombard, Domain, FormationClass, Cost, PopulationCost, FoundCity, FoundReligion, MakeTradeRoute, EvangelizeBelief, LaunchInquisition, RequiresInquisition, BuildCharges, ReligiousStrength, ReligionEvictPercent, SpreadCharges, ReligiousHealCharges, ExtractsArtifacts, Description, Flavor, CanCapture, CanRetreatWhenCaptured, TraitType, AllowBarbarians, CostProgressionModel, CostProgressionParam1, PromotionClass, InitialLevel, NumRandomChoices, PrereqTech, PrereqCivic, PrereqDistrict, PrereqPopulation, LeaderType, CanTrain, StrategicResource, PurchaseYield, MustPurchase, Maintenance, Stackable, AirSlots, CanTargetAir, PseudoYieldType, ZoneOfControl, AntiAirCombat, Spy, WMDCapable, ParkCharges, IgnoreMoves, TeamVisibility, ObsoleteTech, ObsoleteCivic, MandatoryObsoleteTech, MandatoryObsoleteCivic, AdvisorType, EnabledByReligion, TrackReligion, DisasterCharges, UseMaxMeleeTrainedStrength, ImmediatelyName, CanEarnExperience)
SELECT t.UnitType, 'LOC_' || t.UnitType || '_NAME', u.BaseSightRange, u.BaseMoves, u.Combat, u.RangedCombat, u.Range, u.Bombard, u.Domain, u.FormationClass, u.Cost, u.PopulationCost, u.FoundCity, u.FoundReligion, u.MakeTradeRoute, u.EvangelizeBelief, u.LaunchInquisition, u.RequiresInquisition, u.BuildCharges, u.ReligiousStrength, u.ReligionEvictPercent, u.SpreadCharges, u.ReligiousHealCharges, u.ExtractsArtifacts, 'LOC_' || t.UnitType || '_DESCRIPTION', u.Flavor, u.CanCapture, u.CanRetreatWhenCaptured, u.TraitType, u.AllowBarbarians, u.CostProgressionModel, u.CostProgressionParam1, u.PromotionClass, u.InitialLevel, u.NumRandomChoices, u.PrereqTech, u.PrereqCivic, u.PrereqDistrict, u.PrereqPopulation, u.LeaderType, u.CanTrain, u.StrategicResource, u.PurchaseYield, u.MustPurchase, u.Maintenance, u.Stackable, u.AirSlots, u.CanTargetAir, u.PseudoYieldType, u.ZoneOfControl, u.AntiAirCombat, u.Spy, u.WMDCapable, u.ParkCharges, u.IgnoreMoves, u.TeamVisibility, u.ObsoleteTech, u.ObsoleteCivic, u.MandatoryObsoleteTech, u.MandatoryObsoleteCivic, u.AdvisorType, u.EnabledByReligion, u.TrackReligion, u.DisasterCharges, u.UseMaxMeleeTrainedStrength, u.ImmediatelyName, u.CanEarnExperience
FROM A27_SubmarineTemplates t JOIN Units u ON u.UnitType=t.BaseType;

UPDATE Units SET
    Cost=(SELECT Cost FROM A27_SubmarineTemplates t WHERE t.UnitType=Units.UnitType),
    Maintenance=(SELECT Gold FROM A27_SubmarineTemplates t WHERE t.UnitType=Units.UnitType),
    Combat=(SELECT Combat FROM A27_SubmarineTemplates t WHERE t.UnitType=Units.UnitType),
    RangedCombat=(SELECT Ranged FROM A27_SubmarineTemplates t WHERE t.UnitType=Units.UnitType),
    BaseMoves=(SELECT Moves FROM A27_SubmarineTemplates t WHERE t.UnitType=Units.UnitType),
    BaseSightRange=(SELECT Sight FROM A27_SubmarineTemplates t WHERE t.UnitType=Units.UnitType),
    PrereqTech=(SELECT Tech FROM A27_SubmarineTemplates t WHERE t.UnitType=Units.UnitType),
    StrategicResource='RESOURCE_ALUMINUM', WMDCapable=0,
    ObsoleteTech=NULL, ObsoleteCivic=NULL,
    MandatoryObsoleteTech=NULL, MandatoryObsoleteCivic=NULL
WHERE UnitType IN (SELECT UnitType FROM A27_SubmarineTemplates);

INSERT INTO Units_XP2
    (UnitType, ResourceCost, ResourceMaintenanceType, ResourceMaintenanceAmount,
     TourismBomb, CanEarnExperience, TourismBombPossible, CanFormMilitaryFormation,
     MajorCivOnly, CanCauseDisasters, CanSacrificeUnits)
SELECT t.UnitType, t.Aluminum, 'RESOURCE_ALUMINUM', t.Upkeep,
       u.TourismBomb, u.CanEarnExperience, u.TourismBombPossible,
       CASE WHEN t.UnitType='UNIT_A27_SI_SUBMARINE' THEN 0 ELSE u.CanFormMilitaryFormation END,
       u.MajorCivOnly, u.CanCauseDisasters, u.CanSacrificeUnits
FROM A27_SubmarineTemplates t JOIN Units_XP2 u ON u.UnitType=t.BaseType;
INSERT INTO UnitAiInfos (UnitType, AiType)
SELECT t.UnitType, a.AiType FROM A27_SubmarineTemplates t
JOIN UnitAiInfos a ON a.UnitType=t.BaseType;
INSERT INTO TypeTags (Type, Tag)
SELECT t.UnitType, a.Tag FROM A27_SubmarineTemplates t JOIN TypeTags a ON a.Type=t.BaseType;
INSERT INTO Unit_BuildingPrereqs (Unit, PrereqBuilding, NumSupported)
SELECT UnitType, StageBuilding, -1 FROM A27_SubmarineTemplates;
DROP TABLE A27_SubmarineTemplates;
