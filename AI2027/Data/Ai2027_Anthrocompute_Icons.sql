-- Isolated 1x1 circular 3D icon atlas for City 01's unique Anthrocompute Tower district.
INSERT OR IGNORE INTO IconTextureAtlases (Name, IconSize, Filename, IconsPerRow, IconsPerColumn) VALUES
('ICON_ATLAS_A27_ANTHROCOMPUTE', 32,  'A27_Anthrocompute_32.dds',  1, 1),
('ICON_ATLAS_A27_ANTHROCOMPUTE', 38,  'A27_Anthrocompute_38.dds',  1, 1),
('ICON_ATLAS_A27_ANTHROCOMPUTE', 50,  'A27_Anthrocompute_50.dds',  1, 1),
('ICON_ATLAS_A27_ANTHROCOMPUTE', 80,  'A27_Anthrocompute_80.dds',  1, 1),
('ICON_ATLAS_A27_ANTHROCOMPUTE', 128, 'A27_Anthrocompute_128.dds', 1, 1),
('ICON_ATLAS_A27_ANTHROCOMPUTE', 200, 'A27_Anthrocompute_200.dds', 1, 1),
('ICON_ATLAS_A27_ANTHROCOMPUTE', 256, 'A27_Anthrocompute_256.dds', 1, 1);

INSERT OR IGNORE INTO IconDefinitions (Name, Atlas, "Index") VALUES
('ICON_DISTRICT_A27_ANTHROCOMPUTE_TOWER',     'ICON_ATLAS_A27_ANTHROCOMPUTE', 0),
('ICON_DISTRICT_A27_ANTHROCOMPUTE_TOWER_FOW', 'ICON_ATLAS_A27_ANTHROCOMPUTE', 0);
