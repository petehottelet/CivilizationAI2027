-- Native touring performer: concerts, album sales, promotions and retirement.
-- Copies of each unit type raise only that type's price, so 2P4C starts at the price of
-- a fifth Rock Band instead of opening a second price ladder at the bottom.
INSERT INTO Types (Type, Kind) VALUES ('UNIT_A27_HYPEBOT', 'KIND_UNIT');

INSERT INTO Units
    (UnitType, Name, BaseSightRange, BaseMoves, Combat, RangedCombat, Range, Bombard, Domain, FormationClass, Cost, PopulationCost, FoundCity, FoundReligion, MakeTradeRoute, EvangelizeBelief, LaunchInquisition, RequiresInquisition, BuildCharges, ReligiousStrength, ReligionEvictPercent, SpreadCharges, ReligiousHealCharges, ExtractsArtifacts, Description, Flavor, CanCapture, CanRetreatWhenCaptured, TraitType, AllowBarbarians, CostProgressionModel, CostProgressionParam1, PromotionClass, InitialLevel, NumRandomChoices, PrereqTech, PrereqCivic, PrereqDistrict, PrereqPopulation, LeaderType, CanTrain, StrategicResource, PurchaseYield, MustPurchase, Maintenance, Stackable, AirSlots, CanTargetAir, PseudoYieldType, ZoneOfControl, AntiAirCombat, Spy, WMDCapable, ParkCharges, IgnoreMoves, TeamVisibility, ObsoleteTech, ObsoleteCivic, MandatoryObsoleteTech, MandatoryObsoleteCivic, AdvisorType, EnabledByReligion, TrackReligion, DisasterCharges, UseMaxMeleeTrainedStrength, ImmediatelyName, CanEarnExperience)
SELECT 'UNIT_A27_HYPEBOT', 'LOC_UNIT_A27_HYPEBOT_NAME', u.BaseSightRange, 5, u.Combat, u.RangedCombat, u.Range, u.Bombard, u.Domain, u.FormationClass, u.Cost + 4 * u.CostProgressionParam1, u.PopulationCost, u.FoundCity, u.FoundReligion, u.MakeTradeRoute, u.EvangelizeBelief, u.LaunchInquisition, u.RequiresInquisition, u.BuildCharges, u.ReligiousStrength, u.ReligionEvictPercent, u.SpreadCharges, u.ReligiousHealCharges, u.ExtractsArtifacts, 'LOC_UNIT_A27_HYPEBOT_DESCRIPTION', u.Flavor, u.CanCapture, u.CanRetreatWhenCaptured, u.TraitType, u.AllowBarbarians, u.CostProgressionModel, u.CostProgressionParam1, u.PromotionClass, u.InitialLevel, u.NumRandomChoices, 'TECH_ROBOTICS', u.PrereqCivic, u.PrereqDistrict, u.PrereqPopulation, u.LeaderType, u.CanTrain, u.StrategicResource, u.PurchaseYield, u.MustPurchase, u.Maintenance, u.Stackable, u.AirSlots, u.CanTargetAir, u.PseudoYieldType, u.ZoneOfControl, u.AntiAirCombat, u.Spy, u.WMDCapable, u.ParkCharges, u.IgnoreMoves, u.TeamVisibility, u.ObsoleteTech, u.ObsoleteCivic, u.MandatoryObsoleteTech, u.MandatoryObsoleteCivic, 'ADVISOR_CULTURE', u.EnabledByReligion, u.TrackReligion, u.DisasterCharges, u.UseMaxMeleeTrainedStrength, u.ImmediatelyName, u.CanEarnExperience
FROM Units u WHERE u.UnitType = 'UNIT_ROCK_BAND';

INSERT INTO Units_XP2
    (UnitType, ResourceCost, ResourceMaintenanceType, ResourceMaintenanceAmount,
     TourismBomb, CanEarnExperience, TourismBombPossible, CanFormMilitaryFormation,
     MajorCivOnly, CanCauseDisasters, CanSacrificeUnits)
SELECT 'UNIT_A27_HYPEBOT', ResourceCost, ResourceMaintenanceType, ResourceMaintenanceAmount,
       TourismBomb, CanEarnExperience, TourismBombPossible, CanFormMilitaryFormation,
       MajorCivOnly, CanCauseDisasters, CanSacrificeUnits
FROM Units_XP2 WHERE UnitType = 'UNIT_ROCK_BAND';

INSERT INTO TypeTags (Type, Tag)
SELECT 'UNIT_A27_HYPEBOT', Tag FROM TypeTags WHERE Type = 'UNIT_ROCK_BAND';
INSERT INTO UnitAiInfos (UnitType, AiType)
SELECT 'UNIT_A27_HYPEBOT', AiType FROM UnitAiInfos WHERE UnitType = 'UNIT_ROCK_BAND';
INSERT INTO Unit_BuildingPrereqs (Unit, PrereqBuilding, NumSupported)
VALUES ('UNIT_A27_HYPEBOT', 'BUILDING_A27_RECRUIT_AGI', -1);

-- Preserve the native capture/retreat contract if an additional rule supplies a capture row.
INSERT INTO UnitCaptures (CapturedUnitType, BecomesUnitType)
SELECT 'UNIT_A27_HYPEBOT', CASE WHEN BecomesUnitType = 'UNIT_ROCK_BAND'
       THEN 'UNIT_A27_HYPEBOT' ELSE BecomesUnitType END
FROM UnitCaptures WHERE CapturedUnitType = 'UNIT_ROCK_BAND';

-- Unit-type-specific policies need their own 2P4C bindings. Native bands stay unchanged.
INSERT INTO Requirements (RequirementId, RequirementType)
VALUES ('A27_REQUIRES_2P4C', 'REQUIREMENT_UNIT_TYPE_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value)
VALUES ('A27_REQUIRES_2P4C', 'UnitType', 'UNIT_A27_HYPEBOT');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType)
VALUES ('A27_UNIT_IS_2P4C', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId)
VALUES ('A27_UNIT_IS_2P4C', 'A27_REQUIRES_2P4C');

CREATE TEMP TABLE A27_2P4CPolicies (ModifierId TEXT PRIMARY KEY);
INSERT INTO A27_2P4CPolicies VALUES
('FUTURE_VICTORY_CULTURE_ROCK_BAND_PROMOTIONS'),
('MUSIC_CENSORSHIP_BLOCK_ROCK_BAND_ENTRY'),
('FLOWER_POWER_ROCKBAND_DISCOUNT'),
('FLOWER_POWER_TOURISM_BOMB_CONCERT_VALUE');

INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId, Permanent)
SELECT 'A27_2P4C_' || m.ModifierId, m.ModifierType,
       CASE WHEN m.SubjectRequirementSetId = 'UNIT_IS_ROCK_BAND'
            THEN 'A27_UNIT_IS_2P4C' ELSE m.SubjectRequirementSetId END, m.Permanent
FROM Modifiers m JOIN A27_2P4CPolicies p USING (ModifierId);
INSERT INTO ModifierArguments (ModifierId, Name, Value)
SELECT 'A27_2P4C_' || a.ModifierId, a.Name,
       CASE WHEN a.Name = 'UnitType' AND a.Value = 'UNIT_ROCK_BAND'
            THEN 'UNIT_A27_HYPEBOT' ELSE a.Value END
FROM ModifierArguments a JOIN A27_2P4CPolicies p USING (ModifierId);
INSERT INTO PolicyModifiers (PolicyType, ModifierId)
SELECT a.PolicyType, 'A27_2P4C_' || a.ModifierId
FROM PolicyModifiers a JOIN A27_2P4CPolicies p USING (ModifierId);
DROP TABLE A27_2P4CPolicies;
