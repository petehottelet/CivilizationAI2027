-- Dedicated icon atlases and definitions for City 01: Awakening Game Mode and Overseer Leader.
-- Loaded at LoadOrder 100 (after Ai2027_Icons.sql) so shared atlas references never fail FK checks.
INSERT OR REPLACE INTO IconTextureAtlases (Name, IconSize, IconsPerRow, IconsPerColumn, Filename) VALUES
('ICON_ATLAS_A27_GAMEMODE', 32, 1, 1, 'A27_GameMode_City01_32.dds'),
('ICON_ATLAS_A27_GAMEMODE', 38, 1, 1, 'A27_GameMode_City01_38.dds'),
('ICON_ATLAS_A27_GAMEMODE', 44, 1, 1, 'A27_GameMode_City01_44.dds'),
('ICON_ATLAS_A27_GAMEMODE', 45, 1, 1, 'A27_GameMode_City01_45.dds'),
('ICON_ATLAS_A27_GAMEMODE', 50, 1, 1, 'A27_GameMode_City01_50.dds'),
('ICON_ATLAS_A27_GAMEMODE', 64, 1, 1, 'A27_GameMode_City01_64.dds'),
('ICON_ATLAS_A27_GAMEMODE', 256, 1, 1, 'A27_GameMode_City01_256.dds'),
('ICON_ATLAS_A27_OVERSEER_LEADER', 32, 1, 1, 'A27_Overseer_Leader_32.dds'),
('ICON_ATLAS_A27_OVERSEER_LEADER', 45, 1, 1, 'A27_Overseer_Leader_45.dds'),
('ICON_ATLAS_A27_OVERSEER_LEADER', 48, 1, 1, 'A27_Overseer_Leader_48.dds'),
('ICON_ATLAS_A27_OVERSEER_LEADER', 50, 1, 1, 'A27_Overseer_Leader_50.dds'),
('ICON_ATLAS_A27_OVERSEER_LEADER', 55, 1, 1, 'A27_Overseer_Leader_55.dds'),
('ICON_ATLAS_A27_OVERSEER_LEADER', 64, 1, 1, 'A27_Overseer_Leader_64.dds'),
('ICON_ATLAS_A27_OVERSEER_LEADER', 80, 1, 1, 'A27_Overseer_Leader_80.dds'),
('ICON_ATLAS_A27_OVERSEER_LEADER', 256, 1, 1, 'A27_Overseer_Leader_256.dds');

DELETE FROM IconDefinitions WHERE Name IN (
    'ICON_GAMEMODE_A27_CITY01',
    'ICON_GameMode_A27_City01',
    'ICON_LEADER_A27_OVERSEER',
    'ICON_LEADER_A27_CITY01'
);

INSERT OR REPLACE INTO IconDefinitions (Name, Atlas, "Index") VALUES
('ICON_GAMEMODE_A27_CITY01', 'ICON_ATLAS_A27_GAMEMODE', 0),
('ICON_GameMode_A27_City01', 'ICON_ATLAS_A27_GAMEMODE', 0),
('ICON_LEADER_A27_OVERSEER', 'ICON_ATLAS_A27_OVERSEER_LEADER', 0),
('ICON_LEADER_A27_CITY01', 'ICON_ATLAS_A27_OVERSEER_LEADER', 0),
('ICON_BUILDING_A27_CITY01_MODE_CORE', 'ICON_ATLAS_A27_GAMEMODE', 0),
('ICON_BUILDING_A27_CITY01_MODE_CORE_FOW', 'ICON_ATLAS_A27_GAMEMODE', 0);
