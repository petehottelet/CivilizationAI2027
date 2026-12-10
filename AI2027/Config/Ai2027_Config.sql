-- The AI race is the default science-era victory path; players can re-enable Science Victory in setup.
UPDATE Victories SET EnabledByDefault = 0 WHERE VictoryType = 'VICTORY_TECHNOLOGY';

-- Base SetupParameters.xml hardcodes '1 AS DefaultValue' in QueryId='Victories' and
-- VictoryUpdates only writes 1 for EnabledByDefault = 1. Respect V.EnabledByDefault
-- and default only VICTORY_TECHNOLOGY to 0 on ruleset selection so all other native
-- victories stay enabled by default while Science Victory starts unchecked and toggleable.
UPDATE Queries
SET SQL = REPLACE(SQL, '1 AS DefaultValue', 'V.EnabledByDefault AS DefaultValue')
WHERE QueryId = 'Victories';

INSERT INTO ConfigurationUpdates
    (SourceGroup, SourceId, SourceValue, TargetGroup, TargetId, TargetValue)
VALUES
    ('Game', 'RULESET', 'RULESET_STANDARD', 'Game', 'VICTORY_TECHNOLOGY', 0),
    ('Game', 'RULESET', 'RULESET_EXPANSION_2', 'Game', 'VICTORY_TECHNOLOGY', 0);

INSERT INTO Victories (Domain, VictoryType, Name, Description, Icon)
VALUES ('Expansion2_Victories', 'VICTORY_A27_INTELLIGENCE',
        'LOC_VICTORY_A27_INTELLIGENCE_NAME', 'LOC_VICTORY_A27_INTELLIGENCE_DESCRIPTION',
        'ICON_VICTORY_A27_INTELLIGENCE');
INSERT INTO Victories (Domain, VictoryType, Name, Description, Icon)
VALUES ('Expansion2_Victories', 'VICTORY_A27_AUTOPIA',
        'LOC_VICTORY_A27_AUTOPIA_NAME', 'LOC_VICTORY_A27_AUTOPIA_DESCRIPTION',
        'ICON_VICTORY_A27_AUTOPIA');
INSERT INTO Victories (Domain, VictoryType, Name, Description, Icon) VALUES
('Expansion2_Victories', 'VICTORY_A27_AWARENESS', 'LOC_VICTORY_A27_AWARENESS_NAME',
 'LOC_VICTORY_A27_AWARENESS_DESCRIPTION', 'ICON_VICTORY_A27_AWARENESS'),
('Expansion2_Victories', 'VICTORY_A27_CURSE', 'LOC_VICTORY_A27_CURSE_NAME',
 'LOC_VICTORY_A27_CURSE_DESCRIPTION', 'ICON_VICTORY_A27_CURSE'),
('Expansion2_Victories', 'VICTORY_A27_ACCORD', 'LOC_VICTORY_A27_ACCORD_NAME',
 'LOC_VICTORY_A27_ACCORD_DESCRIPTION', 'ICON_VICTORY_A27_ACCORD');
