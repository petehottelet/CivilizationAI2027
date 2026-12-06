-- A once-per-city household service supported by the Datacenter Core.
INSERT INTO Types (Type, Kind) VALUES
('BUILDING_A27_DOMESTIC_ROBOTS', 'KIND_BUILDING'),
('BUILDING_A27_DOMESTIC_ROBOTS_SERVICE', 'KIND_BUILDING');

INSERT INTO Buildings
    (BuildingType, Name, Description, PrereqTech, PrereqDistrict, Cost,
     PurchaseYield, Maintenance, AdvisorType)
VALUES ('BUILDING_A27_DOMESTIC_ROBOTS', 'LOC_BUILDING_A27_DOMESTIC_ROBOTS_NAME',
        'LOC_BUILDING_A27_DOMESTIC_ROBOTS_DESCRIPTION', 'TECH_COMPUTERS',
        'DISTRICT_A27_DATACENTER', 400, 'YIELD_GOLD', 2, 'ADVISOR_GENERIC');
INSERT INTO BuildingPrereqs (Building, PrereqBuilding)
VALUES ('BUILDING_A27_DOMESTIC_ROBOTS', 'BUILDING_A27_COMPUTE_CENTER');
INSERT INTO Buildings_XP2 (BuildingType, RequiredPower)
VALUES ('BUILDING_A27_DOMESTIC_ROBOTS', 1);
INSERT INTO Building_ResourceCosts
    (BuildingType, ResourceType, StartProductionCost, PerTurnMaintenanceCost)
VALUES ('BUILDING_A27_DOMESTIC_ROBOTS', 'RESOURCE_A27_COMPUTE', 6, 0);

-- Native yields live on one reversible marker, never on the visible building.
INSERT INTO Buildings
    (BuildingType, Name, Description, Cost, PrereqDistrict, InternalOnly,
     Maintenance, Entertainment)
VALUES ('BUILDING_A27_DOMESTIC_ROBOTS_SERVICE',
        'LOC_BUILDING_A27_DOMESTIC_ROBOTS_NAME', 'LOC_A27_DOMESTIC_ROBOTS_SERVICE_DESCRIPTION',
        1, 'DISTRICT_CITY_CENTER', 1, 0, 1);
INSERT INTO Building_YieldChanges (BuildingType, YieldType, YieldChange)
VALUES ('BUILDING_A27_DOMESTIC_ROBOTS_SERVICE', 'YIELD_PRODUCTION', 4);

INSERT INTO AiFavoredItems (ListType, Item, Favored, Value)
VALUES ('A27_MajorBuildings', 'BUILDING_A27_DOMESTIC_ROBOTS', 1, 40);
