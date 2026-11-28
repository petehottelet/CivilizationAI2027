-- ASI refinements preserve each AGI unit's complete role, reach and counters.
-- These are additional recruitment choices; existing units are not converted.
-- One token combines ASI capability and an intact local Cyberdyne laboratory.
INSERT INTO Types (Type, Kind)
VALUES ('BUILDING_A27_CAN_TRAIN_ASI_CYBERDYNE', 'KIND_BUILDING');
INSERT INTO Buildings
    (BuildingType, Name, Description, Cost, PrereqDistrict, InternalOnly)
VALUES ('BUILDING_A27_CAN_TRAIN_ASI_CYBERDYNE',
        'LOC_BUILDING_A27_CAN_TRAIN_ASI_CYBERDYNE_NAME',
        'LOC_BUILDING_A27_CAN_TRAIN_ASI_CYBERDYNE_DESCRIPTION',
        1, 'DISTRICT_CITY_CENTER', 1);

CREATE TEMP TABLE A27_ASITemplates
    (UnitType TEXT, BaseType TEXT, StageBuilding TEXT, Cost INTEGER);
INSERT INTO A27_ASITemplates VALUES
('UNIT_A27_ASI_VANGUARD', 'UNIT_A27_VANGUARD', 'BUILDING_A27_STAGE_ASI', 750),
('UNIT_A27_ASI_SUPPRESSOR', 'UNIT_A27_SUPPRESSOR', 'BUILDING_A27_STAGE_ASI', 795),
('UNIT_A27_ASI_AUTONOMOUS_ARMOR', 'UNIT_A27_AUTONOMOUS_ARMOR', 'BUILDING_A27_STAGE_ASI', 840),
('UNIT_A27_ASI_HUNTER_INTERCEPTOR', 'UNIT_A27_HUNTER_INTERCEPTOR', 'BUILDING_A27_STAGE_ASI', 790),
('UNIT_A27_ASI_AERIAL_HUNTER_KILLER', 'UNIT_A27_AERIAL_HUNTER_KILLER', 'BUILDING_A27_CAN_TRAIN_ASI_CYBERDYNE', 860),
('UNIT_A27_ASI_HUNTER_KILLER_TANK', 'UNIT_A27_HUNTER_KILLER_TANK', 'BUILDING_A27_CAN_TRAIN_ASI_CYBERDYNE', 990);

INSERT INTO Types (Type, Kind) SELECT UnitType, 'KIND_UNIT' FROM A27_ASITemplates;
INSERT INTO Units
    (UnitType, Name, BaseSightRange, BaseMoves, Combat, RangedCombat, Range, Bombard, Domain, FormationClass, Cost, PopulationCost, FoundCity, FoundReligion, MakeTradeRoute, EvangelizeBelief, LaunchInquisition, RequiresInquisition, BuildCharges, ReligiousStrength, ReligionEvictPercent, SpreadCharges, ReligiousHealCharges, ExtractsArtifacts, Description, Flavor, CanCapture, CanRetreatWhenCaptured, TraitType, AllowBarbarians, CostProgressionModel, CostProgressionParam1, PromotionClass, InitialLevel, NumRandomChoices, PrereqTech, PrereqCivic, PrereqDistrict, PrereqPopulation, LeaderType, CanTrain, StrategicResource, PurchaseYield, MustPurchase, Maintenance, Stackable, AirSlots, CanTargetAir, PseudoYieldType, ZoneOfControl, AntiAirCombat, Spy, WMDCapable, ParkCharges, IgnoreMoves, TeamVisibility, ObsoleteTech, ObsoleteCivic, MandatoryObsoleteTech, MandatoryObsoleteCivic, AdvisorType, EnabledByReligion, TrackReligion, DisasterCharges, UseMaxMeleeTrainedStrength, ImmediatelyName, CanEarnExperience)
SELECT
    t.UnitType,
    'LOC_' || t.UnitType || '_NAME',
    u.BaseSightRange,
    u.BaseMoves,
    u.Combat + 3,
    CASE WHEN u.RangedCombat > 0 THEN u.RangedCombat + 3 ELSE 0 END,
    u.Range,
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
    u.AntiAirCombat,
    u.Spy,
    u.WMDCapable,
    u.ParkCharges,
    u.IgnoreMoves,
    u.TeamVisibility,
    u.ObsoleteTech,
    u.ObsoleteCivic,
    u.MandatoryObsoleteTech,
    u.MandatoryObsoleteCivic,
    u.AdvisorType,
    u.EnabledByReligion,
    u.TrackReligion,
    u.DisasterCharges,
    u.UseMaxMeleeTrainedStrength,
    u.ImmediatelyName,
    u.CanEarnExperience
FROM A27_ASITemplates t JOIN Units u ON u.UnitType=t.BaseType;

INSERT INTO Units_XP2
    (UnitType, ResourceCost, ResourceMaintenanceType, ResourceMaintenanceAmount,
     TourismBomb, CanEarnExperience, TourismBombPossible, CanFormMilitaryFormation,
     MajorCivOnly, CanCauseDisasters, CanSacrificeUnits)
SELECT t.UnitType, u.ResourceCost + 5, u.ResourceMaintenanceType,
       u.ResourceMaintenanceAmount, u.TourismBomb, u.CanEarnExperience,
       u.TourismBombPossible, u.CanFormMilitaryFormation, u.MajorCivOnly,
       u.CanCauseDisasters, u.CanSacrificeUnits
FROM A27_ASITemplates t JOIN Units_XP2 u ON u.UnitType=t.BaseType;

INSERT INTO UnitAiInfos (UnitType, AiType)
SELECT t.UnitType, a.AiType FROM A27_ASITemplates t JOIN UnitAiInfos a ON a.UnitType=t.BaseType;
INSERT INTO TypeTags (Type, Tag)
SELECT t.UnitType, a.Tag FROM A27_ASITemplates t JOIN TypeTags a ON a.Type=t.BaseType;
INSERT INTO Unit_BuildingPrereqs (Unit, PrereqBuilding, NumSupported)
SELECT UnitType, StageBuilding, -1 FROM A27_ASITemplates;
DROP TABLE A27_ASITemplates;
