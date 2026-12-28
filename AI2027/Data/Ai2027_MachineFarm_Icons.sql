-- Some map controls derive the icon from the improvement type.
INSERT OR REPLACE INTO IconDefinitions (Name, Atlas, "Index")
SELECT 'ICON_IMPROVEMENT_A27_MACHINE_FARM', Atlas, "Index"
FROM IconDefinitions WHERE Name = 'ICON_A27_C01_IMPROVEMENT_FARM';
