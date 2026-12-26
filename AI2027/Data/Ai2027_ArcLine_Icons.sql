-- Isolated 4x1 icon atlas for City 01's Arc Line frontier improvement and city wall tiers.
--   0: ICON_IMPROVEMENT_A27_ARC_LINE      (Arc Line - Frontier Iris Gate & Twin Pylons)
--   1: ICON_BUILDING_A27_CITY01_WALLS     (Arc Perimeter - Tier 1 Armored Rampart)
--   2: ICON_BUILDING_A27_CITY01_CASTLE    (Arc Bastion - Tier 2 Relay Keep)
--   3: ICON_BUILDING_A27_CITY01_STAR_FORT (Arc Citadel Ring - Tier 3 Hex Citadel Ring)
INSERT INTO IconTextureAtlases (Name, IconSize, Filename, IconsPerRow, IconsPerColumn) VALUES
('ICON_ATLAS_A27_ARC_LINE', 32,  'A27_ArcLine_32.dds',  4, 1),
('ICON_ATLAS_A27_ARC_LINE', 38,  'A27_ArcLine_38.dds',  4, 1),
('ICON_ATLAS_A27_ARC_LINE', 50,  'A27_ArcLine_50.dds',  4, 1),
('ICON_ATLAS_A27_ARC_LINE', 80,  'A27_ArcLine_80.dds',  4, 1),
('ICON_ATLAS_A27_ARC_LINE', 128, 'A27_ArcLine_128.dds', 4, 1),
('ICON_ATLAS_A27_ARC_LINE', 200, 'A27_ArcLine_200.dds', 4, 1),
('ICON_ATLAS_A27_ARC_LINE', 256, 'A27_ArcLine_256.dds', 4, 1);

INSERT INTO IconDefinitions (Name, Atlas, "Index") VALUES
('ICON_IMPROVEMENT_A27_ARC_LINE',          'ICON_ATLAS_A27_ARC_LINE', 0),
('ICON_IMPROVEMENT_A27_ARC_LINE_FOW',      'ICON_ATLAS_A27_ARC_LINE', 0),
('ICON_BUILDING_A27_CITY01_WALLS',         'ICON_ATLAS_A27_ARC_LINE', 1),
('ICON_BUILDING_A27_CITY01_WALLS_FOW',     'ICON_ATLAS_A27_ARC_LINE', 1),
('ICON_BUILDING_A27_CITY01_CASTLE',        'ICON_ATLAS_A27_ARC_LINE', 2),
('ICON_BUILDING_A27_CITY01_CASTLE_FOW',    'ICON_ATLAS_A27_ARC_LINE', 2),
('ICON_BUILDING_A27_CITY01_STAR_FORT',     'ICON_ATLAS_A27_ARC_LINE', 3),
('ICON_BUILDING_A27_CITY01_STAR_FORT_FOW', 'ICON_ATLAS_A27_ARC_LINE', 3);
