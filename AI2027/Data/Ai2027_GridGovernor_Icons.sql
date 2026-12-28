-- GRID-6 has independent icon cells so the original seven atlases keep their indices.
INSERT OR IGNORE INTO IconTextureAtlases
    (Name, Baseline, IconSize, IconsPerRow, IconsPerColumn, Filename) VALUES
('ICON_ATLAS_A27_GRID',       0, 32, 1, 1, 'A27_Grid_32.dds'),
('ICON_ATLAS_A27_GRID',       0, 64, 1, 1, 'A27_Grid_64.dds'),
('ICON_ATLAS_A27_GRID_FILL',  0, 32, 1, 2, 'A27_Grid_Fill32.dds'),
('ICON_ATLAS_A27_GRID_SLOT',  0, 32, 1, 2, 'A27_Grid_Slot32.dds'),
('ICON_ATLAS_A27_GRID_FILL',  6, 22, 1, 2, 'A27_Grid_Fill22.dds'),
('ICON_ATLAS_A27_GRID_SLOT',  6, 22, 1, 2, 'A27_Grid_Slot22.dds');

INSERT OR IGNORE INTO IconDefinitions (Name, Atlas, "Index") VALUES
('ICON_GOVERNOR_A27_GRID',      'ICON_ATLAS_A27_GRID',      0),
('ICON_GOVERNOR_A27_GRID_FILL', 'ICON_ATLAS_A27_GRID_FILL', 0),
('ICON_GOVERNOR_A27_GRID_SLOT', 'ICON_ATLAS_A27_GRID_SLOT', 0);

INSERT OR IGNORE INTO IconAliases (Name, OtherName)
SELECT 'ICON_GOVERNOR_A27_GRID_PROMOTION', Name FROM IconDefinitions
WHERE Name = 'ICON_GOVERNOR_THE_RESOURCE_MANAGER_PROMOTION';
