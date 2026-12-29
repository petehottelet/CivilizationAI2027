-- Native strategic resource glyphs center 5px above the text baseline (22 / 2 - 6).
-- The top bar uses the 16px chip, so its baseline needs to be 16 / 2 - 5 = 3.
-- Reuse the illustration cells and leave the map and fog-of-war definitions alone.
INSERT INTO IconTextureAtlases (Name, IconSize, Filename, IconsPerRow, IconsPerColumn, Baseline)
SELECT 'ICON_ATLAS_A27_COMPUTE_FONT', IconSize, Filename, IconsPerRow, IconsPerColumn,
       CASE WHEN IconSize = 16 THEN 3 ELSE Baseline END
FROM IconTextureAtlases
WHERE Name = 'ICON_ATLAS_A27_ILLUSTRATIONS';

UPDATE IconDefinitions
SET Atlas = 'ICON_ATLAS_A27_COMPUTE_FONT'
WHERE Name = 'RESOURCE_A27_COMPUTE';
