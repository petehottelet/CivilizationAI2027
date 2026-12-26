-- City 01 Arc Line frontier wall improvement and exclusive City 01 city-wall tiers.
-- Existing frontier posts retain their bonuses. The automatic perimeter uses no plot slots.
-- City 01 city walls replace human stone walls via BuildingReplaces + TRAIT_A27_CITY01
-- so every other civilization keeps its stock stone walls untouched.

INSERT INTO Types (Type, Kind) VALUES
('TRAIT_A27_CITY01_INTERNAL', 'KIND_TRAIT'),
('IMPROVEMENT_A27_ARC_LINE', 'KIND_IMPROVEMENT'),
('BUILDING_A27_CITY01_WALLS', 'KIND_BUILDING'),
('BUILDING_A27_CITY01_CASTLE', 'KIND_BUILDING'),
('BUILDING_A27_CITY01_STAR_FORT', 'KIND_BUILDING');

-- Internal-only trait for City 01's 3 city-wall replacements so BuildingReplaces
-- replaces human stone walls without crowding the Loading Screen Features list.
INSERT INTO Traits (TraitType, InternalOnly) VALUES
('TRAIT_A27_CITY01_INTERNAL', 1);

INSERT INTO CivilizationTraits (CivilizationType, TraitType) VALUES
('CIVILIZATION_A27_CITY01', 'TRAIT_A27_CITY01_INTERNAL');

-- Bind Overseer and War Foundry to TRAIT_A27_CITY01 so the Loading Screen
-- displays City 01's 4 iconic exclusives: Zero One Archon, Overseer,
-- Zero One War Foundry, and Arc Line.
UPDATE Units SET TraitType = 'TRAIT_A27_CITY01'
WHERE UnitType = 'UNIT_A27_COORDINATION_FRAME';

UPDATE Buildings SET TraitType = 'TRAIT_A27_CITY01'
WHERE BuildingType = 'BUILDING_A27_CITY01_WAR_FOUNDRY';

-- =============================================================================
-- Frontier Improvement: Arc Line (City 01 / Overseer exclusive)
-- =============================================================================
INSERT INTO Improvements (
    ImprovementType, Name, Description, Icon, PlunderType, PlunderAmount,
    Buildable, PrereqTech, TraitType, BuildInLine, BuildOnFrontier,
    DefenseModifier, GrantFortification
) VALUES (
    'IMPROVEMENT_A27_ARC_LINE',
    'LOC_IMPROVEMENT_A27_ARC_LINE_NAME',
    'LOC_IMPROVEMENT_A27_ARC_LINE_DESCRIPTION',
    'ICON_IMPROVEMENT_A27_ARC_LINE',
    'PLUNDER_GOLD',
    50,
    0,
    'TECH_ROBOTICS',
    'TRAIT_A27_CITY01',
    0,
    1,
    6,
    2
);

-- No valid build units. The city wall tiers draw the perimeter automatically.
-- Keep the trait and plot rules for the feature entry and posts in older saves.

-- Valid on all non-mountain land terrains (including desert, tundra, and polar snow enclaves).
INSERT INTO Improvement_ValidTerrains (ImprovementType, TerrainType) VALUES
('IMPROVEMENT_A27_ARC_LINE', 'TERRAIN_GRASS'),
('IMPROVEMENT_A27_ARC_LINE', 'TERRAIN_GRASS_HILLS'),
('IMPROVEMENT_A27_ARC_LINE', 'TERRAIN_PLAINS'),
('IMPROVEMENT_A27_ARC_LINE', 'TERRAIN_PLAINS_HILLS'),
('IMPROVEMENT_A27_ARC_LINE', 'TERRAIN_DESERT'),
('IMPROVEMENT_A27_ARC_LINE', 'TERRAIN_DESERT_HILLS'),
('IMPROVEMENT_A27_ARC_LINE', 'TERRAIN_TUNDRA'),
('IMPROVEMENT_A27_ARC_LINE', 'TERRAIN_TUNDRA_HILLS'),
('IMPROVEMENT_A27_ARC_LINE', 'TERRAIN_SNOW'),
('IMPROVEMENT_A27_ARC_LINE', 'TERRAIN_SNOW_HILLS');

INSERT INTO Improvement_ValidFeatures (ImprovementType, FeatureType) VALUES
('IMPROVEMENT_A27_ARC_LINE', 'FEATURE_FOREST'),
('IMPROVEMENT_A27_ARC_LINE', 'FEATURE_JUNGLE'),
('IMPROVEMENT_A27_ARC_LINE', 'FEATURE_MARSH'),
('IMPROVEMENT_A27_ARC_LINE', 'FEATURE_VOLCANIC_SOIL'),
('IMPROVEMENT_A27_ARC_LINE', 'FEATURE_FLOODPLAINS'),
('IMPROVEMENT_A27_ARC_LINE', 'FEATURE_FLOODPLAINS_GRASSLAND'),
('IMPROVEMENT_A27_ARC_LINE', 'FEATURE_FLOODPLAINS_PLAINS'),
('IMPROVEMENT_A27_ARC_LINE', 'FEATURE_OASIS'),
('IMPROVEMENT_A27_ARC_LINE', 'FEATURE_GEOTHERMAL_FISSURE');

-- Existing posts allow land resources without clearing the feature.
-- The automatic wall is independent of terrain and resource eligibility.
INSERT INTO Improvement_ValidResources (ImprovementType, ResourceType, MustRemoveFeature)
SELECT 'IMPROVEMENT_A27_ARC_LINE', ResourceType, 0
FROM Resources
WHERE ResourceType NOT IN (
    'RESOURCE_FISH', 'RESOURCE_CRABS', 'RESOURCE_PEARLS', 'RESOURCE_WHALES'
);

-- Base yields + chaining adjacency yields for continuous perimeter segments.
INSERT INTO Improvement_YieldChanges (ImprovementType, YieldType, YieldChange) VALUES
('IMPROVEMENT_A27_ARC_LINE', 'YIELD_PRODUCTION', 1),
('IMPROVEMENT_A27_ARC_LINE', 'YIELD_GOLD', 1);

INSERT INTO Adjacency_YieldChanges (
    ID, Description, YieldType, YieldChange, TilesRequired, AdjacentImprovement
) VALUES
('A27_ArcLine_Science', 'Placeholder', 'YIELD_SCIENCE', 1, 1, 'IMPROVEMENT_A27_ARC_LINE'),
('A27_ArcLine_Production', 'Placeholder', 'YIELD_PRODUCTION', 1, 1, 'IMPROVEMENT_A27_ARC_LINE'),
('A27_ArcLine_Gold', 'Placeholder', 'YIELD_GOLD', 1, 1, 'IMPROVEMENT_A27_ARC_LINE');

INSERT INTO Improvement_Adjacencies (ImprovementType, YieldChangeId) VALUES
('IMPROVEMENT_A27_ARC_LINE', 'A27_ArcLine_Science'),
('IMPROVEMENT_A27_ARC_LINE', 'A27_ArcLine_Production'),
('IMPROVEMENT_A27_ARC_LINE', 'A27_ArcLine_Gold');

INSERT INTO Improvements_XP2 (ImprovementType, DisasterResistant) VALUES
('IMPROVEMENT_A27_ARC_LINE', 1);

-- =============================================================================
-- City 01-Exclusive City Wall Tiers (Arc Line Bridgehead / Perimeter Rings)
-- Replaces Ancient, Medieval, and Renaissance stone walls ONLY for City 01.
-- =============================================================================
INSERT INTO Buildings (
    BuildingType, Name, Description, PrereqTech, PrereqDistrict,
    Cost, PurchaseYield, Maintenance, AdvisorType, ObsoleteEra,
    OuterDefenseHitPoints, OuterDefenseStrength, TraitType
)
SELECT
    'BUILDING_A27_CITY01_WALLS',
    'LOC_BUILDING_A27_CITY01_WALLS_NAME',
    'LOC_BUILDING_A27_CITY01_WALLS_DESCRIPTION',
    b.PrereqTech, b.PrereqDistrict, b.Cost, b.PurchaseYield, b.Maintenance,
    b.AdvisorType, b.ObsoleteEra, b.OuterDefenseHitPoints, b.OuterDefenseStrength,
    'TRAIT_A27_CITY01_INTERNAL'
FROM Buildings b WHERE b.BuildingType = 'BUILDING_WALLS';

INSERT INTO Buildings (
    BuildingType, Name, Description, PrereqTech, PrereqDistrict,
    Cost, PurchaseYield, Maintenance, AdvisorType, ObsoleteEra,
    OuterDefenseHitPoints, OuterDefenseStrength, TraitType
)
SELECT
    'BUILDING_A27_CITY01_CASTLE',
    'LOC_BUILDING_A27_CITY01_CASTLE_NAME',
    'LOC_BUILDING_A27_CITY01_CASTLE_DESCRIPTION',
    b.PrereqTech, b.PrereqDistrict, b.Cost, b.PurchaseYield, b.Maintenance,
    b.AdvisorType, b.ObsoleteEra, b.OuterDefenseHitPoints, b.OuterDefenseStrength,
    'TRAIT_A27_CITY01_INTERNAL'
FROM Buildings b WHERE b.BuildingType = 'BUILDING_CASTLE';

INSERT INTO Buildings (
    BuildingType, Name, Description, PrereqTech, PrereqDistrict,
    Cost, PurchaseYield, Maintenance, AdvisorType, ObsoleteEra,
    OuterDefenseHitPoints, OuterDefenseStrength, TraitType
)
SELECT
    'BUILDING_A27_CITY01_STAR_FORT',
    'LOC_BUILDING_A27_CITY01_STAR_FORT_NAME',
    'LOC_BUILDING_A27_CITY01_STAR_FORT_DESCRIPTION',
    b.PrereqTech, b.PrereqDistrict, b.Cost, b.PurchaseYield, b.Maintenance,
    b.AdvisorType, b.ObsoleteEra, b.OuterDefenseHitPoints, b.OuterDefenseStrength,
    'TRAIT_A27_CITY01_INTERNAL'
FROM Buildings b WHERE b.BuildingType = 'BUILDING_STAR_FORT';

INSERT INTO BuildingReplaces (CivUniqueBuildingType, ReplacesBuildingType) VALUES
('BUILDING_A27_CITY01_WALLS', 'BUILDING_WALLS'),
('BUILDING_A27_CITY01_CASTLE', 'BUILDING_CASTLE'),
('BUILDING_A27_CITY01_STAR_FORT', 'BUILDING_STAR_FORT');

INSERT INTO BuildingPrereqs (Building, PrereqBuilding) VALUES
('BUILDING_A27_CITY01_CASTLE', 'BUILDING_A27_CITY01_WALLS'),
('BUILDING_A27_CITY01_STAR_FORT', 'BUILDING_A27_CITY01_CASTLE');

INSERT INTO BuildingModifiers (BuildingType, ModifierId)
SELECT 'BUILDING_A27_CITY01_CASTLE', ModifierId
FROM BuildingModifiers WHERE BuildingType = 'BUILDING_CASTLE';

INSERT INTO BuildingModifiers (BuildingType, ModifierId)
SELECT 'BUILDING_A27_CITY01_STAR_FORT', ModifierId
FROM BuildingModifiers WHERE BuildingType = 'BUILDING_STAR_FORT';
