-- A citywide rooftop retrofit; the native building supplies local power immediately.
INSERT INTO Types (Type, Kind)
VALUES ('BUILDING_A27_SOLAR_ROOFS', 'KIND_BUILDING');

INSERT INTO Buildings
    (BuildingType, Name, Description, PrereqTech, PrereqDistrict, Cost,
     PurchaseYield, Maintenance, AdvisorType)
VALUES ('BUILDING_A27_SOLAR_ROOFS', 'LOC_BUILDING_A27_SOLAR_ROOFS_NAME',
        'LOC_BUILDING_A27_SOLAR_ROOFS_DESCRIPTION', 'TECH_COMPUTERS',
        'DISTRICT_CITY_CENTER', 320, 'YIELD_GOLD', 1, 'ADVISOR_GENERIC');

-- A single-city supply modifier cannot export power or accumulate it each turn.
-- No powered-city or AI requirements: generation must also work during outages.
INSERT INTO Modifiers (ModifierId, ModifierType)
VALUES ('A27_SOLAR_ROOFS_POWER', 'MODIFIER_SINGLE_CITY_ADJUST_FREE_POWER');
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
('A27_SOLAR_ROOFS_POWER', 'Amount', 3),
('A27_SOLAR_ROOFS_POWER', 'SourceType', 'FREE_POWER_SOURCE_SOLAR');
INSERT INTO BuildingModifiers (BuildingType, ModifierId)
VALUES ('BUILDING_A27_SOLAR_ROOFS', 'A27_SOLAR_ROOFS_POWER');

INSERT INTO AiFavoredItems (ListType, Item, Favored, Value)
VALUES ('A27_MajorBuildings', 'BUILDING_A27_SOLAR_ROOFS', 1, 45);
