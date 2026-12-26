-- Unit portraits plus 22px inline text, 32px production flags and the 80px city HUD.
INSERT OR IGNORE INTO IconTextureAtlases (Name, IconSize, Filename, IconsPerRow, IconsPerColumn)
VALUES
('ICON_ATLAS_A27_CITY01_SETTLER_DRONE', 22, 'A27_City01SettlerDrone_22.dds', 1, 1),
('ICON_ATLAS_A27_CITY01_SETTLER_DRONE', 32, 'A27_City01SettlerDrone_32.dds', 1, 1),
('ICON_ATLAS_A27_CITY01_SETTLER_DRONE', 38, 'A27_City01SettlerDrone_38.dds', 1, 1),
('ICON_ATLAS_A27_CITY01_SETTLER_DRONE', 50, 'A27_City01SettlerDrone_50.dds', 1, 1),
('ICON_ATLAS_A27_CITY01_SETTLER_DRONE', 70, 'A27_City01SettlerDrone_70.dds', 1, 1),
('ICON_ATLAS_A27_CITY01_SETTLER_DRONE', 80, 'A27_City01SettlerDrone_80.dds', 1, 1),
('ICON_ATLAS_A27_CITY01_SETTLER_DRONE', 95, 'A27_City01SettlerDrone_95.dds', 1, 1),
('ICON_ATLAS_A27_CITY01_SETTLER_DRONE', 200, 'A27_City01SettlerDrone_200.dds', 1, 1),
('ICON_ATLAS_A27_CITY01_SETTLER_DRONE', 256, 'A27_City01SettlerDrone_256.dds', 1, 1);

-- Inline text also resolves the name without its ICON_ prefix.
INSERT OR IGNORE INTO IconDefinitions (Name, Atlas, "Index") VALUES
('ICON_UNIT_A27_CITY01_SETTLER_PORTRAIT', 'ICON_ATLAS_A27_CITY01_SETTLER_DRONE', 0),
('UNIT_A27_CITY01_SETTLER_PORTRAIT', 'ICON_ATLAS_A27_CITY01_SETTLER_DRONE', 0);
