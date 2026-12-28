-- HIIV-1 has independent icon cells so the original seven atlases keep their indices.
INSERT OR IGNORE INTO IconTextureAtlases
    (Name, Baseline, IconSize, IconsPerRow, IconsPerColumn, Filename) VALUES
('ICON_ATLAS_A27_HIIV',       0, 32, 1, 1, 'A27_Hiiv_32.dds'),
('ICON_ATLAS_A27_HIIV',       0, 64, 1, 1, 'A27_Hiiv_64.dds'),
('ICON_ATLAS_A27_HIIV_FILL',  0, 32, 1, 2, 'A27_Hiiv_Fill32.dds'),
('ICON_ATLAS_A27_HIIV_SLOT',  0, 32, 1, 2, 'A27_Hiiv_Slot32.dds'),
('ICON_ATLAS_A27_HIIV_FILL',  6, 22, 1, 2, 'A27_Hiiv_Fill22.dds'),
('ICON_ATLAS_A27_HIIV_SLOT',  6, 22, 1, 2, 'A27_Hiiv_Slot22.dds');

INSERT OR IGNORE INTO IconDefinitions (Name, Atlas, "Index") VALUES
('ICON_GOVERNOR_A27_HIIV',      'ICON_ATLAS_A27_HIIV',      0),
('ICON_GOVERNOR_A27_HIIV_FILL', 'ICON_ATLAS_A27_HIIV_FILL', 0),
('ICON_GOVERNOR_A27_HIIV_SLOT', 'ICON_ATLAS_A27_HIIV_SLOT', 0);

INSERT OR IGNORE INTO IconAliases (Name, OtherName)
SELECT 'ICON_GOVERNOR_A27_HIIV_PROMOTION', Name FROM IconDefinitions
WHERE Name = 'ICON_GOVERNOR_THE_RESOURCE_MANAGER_PROMOTION';
