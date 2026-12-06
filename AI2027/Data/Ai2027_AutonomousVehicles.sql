-- A city-owned transport service, built once in the Datacenter.
INSERT INTO Types (Type, Kind) VALUES
('BUILDING_A27_AUTONOMOUS_VEHICLES', 'KIND_BUILDING'),
('BUILDING_A27_AUTONOMOUS_VEHICLES_SERVICE', 'KIND_BUILDING');

INSERT INTO Buildings
    (BuildingType, Name, Description, PrereqTech, PrereqDistrict, Cost,
     PurchaseYield, Maintenance, AdvisorType)
VALUES ('BUILDING_A27_AUTONOMOUS_VEHICLES', 'LOC_BUILDING_A27_AUTONOMOUS_VEHICLES_NAME',
        'LOC_BUILDING_A27_AUTONOMOUS_VEHICLES_DESCRIPTION', 'TECH_COMPUTERS',
        'DISTRICT_A27_DATACENTER', 420, 'YIELD_GOLD', 2, 'ADVISOR_GENERIC');
INSERT INTO BuildingPrereqs (Building, PrereqBuilding)
VALUES ('BUILDING_A27_AUTONOMOUS_VEHICLES', 'BUILDING_A27_COMPUTE_CENTER');
INSERT INTO Buildings_XP2 (BuildingType, RequiredPower)
VALUES ('BUILDING_A27_AUTONOMOUS_VEHICLES', 1);
INSERT INTO Building_ResourceCosts
    (BuildingType, ResourceType, StartProductionCost, PerTurnMaintenanceCost)
VALUES ('BUILDING_A27_AUTONOMOUS_VEHICLES', 'RESOURCE_A27_COMPUTE', 6, 0);

-- The runtime installs one reversible native benefit only while the service is online.
INSERT INTO Buildings
    (BuildingType, Name, Description, Cost, PrereqDistrict, InternalOnly,
     Maintenance, Entertainment)
VALUES ('BUILDING_A27_AUTONOMOUS_VEHICLES_SERVICE',
        'LOC_BUILDING_A27_AUTONOMOUS_VEHICLES_NAME', 'LOC_A27_AUTONOMOUS_VEHICLES_SERVICE_DESCRIPTION',
        1, 'DISTRICT_CITY_CENTER', 1, 0, 2);
INSERT INTO Building_YieldChanges (BuildingType, YieldType, YieldChange) VALUES
('BUILDING_A27_AUTONOMOUS_VEHICLES_SERVICE', 'YIELD_GOLD', 6),
('BUILDING_A27_AUTONOMOUS_VEHICLES_SERVICE', 'YIELD_PRODUCTION', 2);

INSERT INTO AiFavoredItems (ListType, Item, Favored, Value)
VALUES ('A27_MajorBuildings', 'BUILDING_A27_AUTONOMOUS_VEHICLES', 1, 40);
