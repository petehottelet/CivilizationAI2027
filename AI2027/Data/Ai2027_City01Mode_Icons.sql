-- Icon bindings for the City 01: Awakening game mode toggle and mode core marker.
-- Reuses City 01's existing illustration cell (atlas index 74) across all sizes.
INSERT INTO IconDefinitions (Name, Atlas, "Index") VALUES
('ICON_GAMEMODE_A27_CITY01', 'ICON_ATLAS_A27_ILLUSTRATIONS', 74),
('ICON_GameMode_A27_City01', 'ICON_ATLAS_A27_ILLUSTRATIONS', 74),
('ICON_BUILDING_A27_CITY01_MODE_CORE', 'ICON_ATLAS_A27_ILLUSTRATIONS', 74),
('ICON_BUILDING_A27_CITY01_MODE_CORE_FOW', 'ICON_ATLAS_A27_ILLUSTRATIONS', 74);

-- Bind City 01's playable leader icon to the Overseer unit portrait (index 14).
INSERT INTO IconDefinitions (Name, Atlas, "Index") VALUES
('ICON_LEADER_A27_OVERSEER', 'ICON_ATLAS_A27_PORTRAITS', 14);
