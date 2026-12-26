-- Isolated Raw Materials yield icon for City 01 UI nomenclature overlay.
-- Rebuild with: python tools/build_raw_materials_icon.py
INSERT INTO IconTextureAtlases (Name, IconSize, Filename, IconsPerRow, IconsPerColumn)
VALUES
('ICON_ATLAS_A27_RAW_MATERIALS', 22, 'A27_RawMaterials_22.dds', 1, 1),
('ICON_ATLAS_A27_RAW_MATERIALS', 32, 'A27_RawMaterials_32.dds', 1, 1),
('ICON_ATLAS_A27_RAW_MATERIALS', 38, 'A27_RawMaterials_38.dds', 1, 1),
('ICON_ATLAS_A27_RAW_MATERIALS', 50, 'A27_RawMaterials_50.dds', 1, 1),
('ICON_ATLAS_A27_RAW_MATERIALS', 64, 'A27_RawMaterials_64.dds', 1, 1),
('ICON_ATLAS_A27_RAW_MATERIALS', 80, 'A27_RawMaterials_80.dds', 1, 1),
('ICON_ATLAS_A27_RAW_MATERIALS', 256, 'A27_RawMaterials_256.dds', 1, 1);

-- Register both the prefixed lookup icon and unprefixed font-icon tag so
-- [ICON_A27_RAW_MATERIALS] renders natively in Civ VI inline text.
INSERT INTO IconDefinitions (Name, Atlas, "Index") VALUES
('ICON_A27_RAW_MATERIALS', 'ICON_ATLAS_A27_RAW_MATERIALS', 0),
('A27_RAW_MATERIALS', 'ICON_ATLAS_A27_RAW_MATERIALS', 0);
