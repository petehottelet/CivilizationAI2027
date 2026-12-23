-- Isolated atlases; existing shared atlas indices remain unchanged.
INSERT INTO IconTextureAtlases (Name, IconSize, Filename, IconsPerRow, IconsPerColumn) VALUES
('ICON_ATLAS_A27_DARK_FACTORY', 16, 'dark-factory-16.dds', 2, 1),
('ICON_ATLAS_A27_DARK_FACTORY', 22, 'dark-factory-22.dds', 2, 1),
('ICON_ATLAS_A27_DARK_FACTORY', 24, 'dark-factory-24.dds', 2, 1),
('ICON_ATLAS_A27_DARK_FACTORY', 30, 'dark-factory-30.dds', 2, 1),
('ICON_ATLAS_A27_DARK_FACTORY', 32, 'dark-factory-32.dds', 2, 1),
('ICON_ATLAS_A27_DARK_FACTORY', 36, 'dark-factory-36.dds', 2, 1),
('ICON_ATLAS_A27_DARK_FACTORY', 38, 'dark-factory-38.dds', 2, 1),
('ICON_ATLAS_A27_DARK_FACTORY', 40, 'dark-factory-40.dds', 2, 1),
('ICON_ATLAS_A27_DARK_FACTORY', 44, 'dark-factory-44.dds', 2, 1),
('ICON_ATLAS_A27_DARK_FACTORY', 48, 'dark-factory-48.dds', 2, 1),
('ICON_ATLAS_A27_DARK_FACTORY', 50, 'dark-factory-50.dds', 2, 1),
('ICON_ATLAS_A27_DARK_FACTORY', 64, 'dark-factory-64.dds', 2, 1),
('ICON_ATLAS_A27_DARK_FACTORY', 70, 'dark-factory-70.dds', 2, 1),
('ICON_ATLAS_A27_DARK_FACTORY', 80, 'dark-factory-80.dds', 2, 1),
('ICON_ATLAS_A27_DARK_FACTORY', 95, 'dark-factory-95.dds', 2, 1),
('ICON_ATLAS_A27_DARK_FACTORY', 128, 'dark-factory-128.dds', 2, 1),
('ICON_ATLAS_A27_DARK_FACTORY', 200, 'dark-factory-200.dds', 2, 1),
('ICON_ATLAS_A27_DARK_FACTORY', 256, 'dark-factory-256.dds', 2, 1);

INSERT INTO IconDefinitions (Name, Atlas, "Index") VALUES
('ICON_DISTRICT_A27_DARK_FACTORY', 'ICON_ATLAS_A27_DARK_FACTORY', 0),
('ICON_DISTRICT_A27_DARK_FACTORY_FOW', 'ICON_ATLAS_A27_DARK_FACTORY', 1),
('ICON_BUILDING_A27_DARK_FACTORY_CORE', 'ICON_ATLAS_A27_DARK_FACTORY', 0),
('ICON_BUILDING_A27_DARK_FACTORY_CORE_FOW', 'ICON_ATLAS_A27_DARK_FACTORY', 1);
