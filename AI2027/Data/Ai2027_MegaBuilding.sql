INSERT INTO Types (Type, Kind) VALUES ('DISTRICT_A27_MEGABUILDING', 'KIND_DISTRICT');

INSERT INTO Districts
    (DistrictType, Name, Description, PrereqTech, Housing, Entertainment, Maintenance,
     Cost, CostProgressionModel, CostProgressionParam1, RequiresPlacement,
     RequiresPopulation, OnePerCity, NoAdjacentCity, Aqueduct, InternalOnly,
     CaptureRemovesBuildings, CaptureRemovesCityDefenses, PlunderType, PlunderAmount,
     MilitaryDomain, AdvisorType)
VALUES
    ('DISTRICT_A27_MEGABUILDING', 'LOC_DISTRICT_A27_MEGABUILDING_NAME',
     'LOC_DISTRICT_A27_MEGABUILDING_DESCRIPTION', 'TECH_STEEL', 10, -2, 4,
     72, 'COST_PROGRESSION_GAME_PROGRESS', 1000, 1, 0, 1, 0, 0, 0,
     0, 0, 'PLUNDER_GOLD', 50, 'NO_DOMAIN', 'ADVISOR_GENERIC');
