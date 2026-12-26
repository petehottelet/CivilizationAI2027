-- Isolated icon atlas for City 01's Arc Line frontier improvement and city walls.
INSERT INTO IconTextureAtlases (Name, IconSize, Filename, IconsPerRow, IconsPerColumn) VALUES
('ICON_ATLAS_A27_ARC_LINE', 32,  'A27_ArcLine_32.dds',  1, 1),
('ICON_ATLAS_A27_ARC_LINE', 38,  'A27_ArcLine_38.dds',  1, 1),
('ICON_ATLAS_A27_ARC_LINE', 50,  'A27_ArcLine_50.dds',  1, 1),
('ICON_ATLAS_A27_ARC_LINE', 80,  'A27_ArcLine_80.dds',  1, 1),
('ICON_ATLAS_A27_ARC_LINE', 128, 'A27_ArcLine_128.dds', 1, 1),
('ICON_ATLAS_A27_ARC_LINE', 200, 'A27_ArcLine_200.dds', 1, 1),
('ICON_ATLAS_A27_ARC_LINE', 256, 'A27_ArcLine_256.dds', 1, 1);

INSERT INTO IconDefinitions (Name, Atlas, "Index") VALUES
('ICON_IMPROVEMENT_A27_ARC_LINE',       'ICON_ATLAS_A27_ARC_LINE', 0),
('ICON_BUILDING_A27_CITY01_WALLS',      'ICON_ATLAS_A27_ARC_LINE', 0),
('ICON_BUILDING_A27_CITY01_CASTLE',     'ICON_ATLAS_A27_ARC_LINE', 0),
('ICON_BUILDING_A27_CITY01_STAR_FORT',  'ICON_ATLAS_A27_ARC_LINE', 0);
