-- The AI race is the default science-era victory path; players can re-enable Science Victory in setup.
UPDATE Victories SET EnabledByDefault = 0 WHERE VictoryType = 'VICTORY_TECHNOLOGY';

-- Base SetupParameters.xml hardcodes '1 AS DefaultValue' in QueryId='Victories' and
-- VictoryUpdates only writes 1 for EnabledByDefault = 1. Respect V.EnabledByDefault
-- and default only VICTORY_TECHNOLOGY to 0 on ruleset selection so all other native
-- victories stay enabled by default while Science Victory starts unchecked and toggleable.
UPDATE Queries
SET SQL = REPLACE(SQL, '1 AS DefaultValue', 'V.EnabledByDefault AS DefaultValue')
WHERE QueryId = 'Victories';

-- Setup sorts by SortIndex, then by localized name. Keep the stock victories
-- at 20 and put all AI endings together after them, even as labels change.
UPDATE Queries
SET SQL = REPLACE(SQL, '20 AS SortIndex',
    'CASE WHEN V.VictoryType GLOB ''VICTORY_A27_*'' THEN 30 ELSE 20 END AS SortIndex')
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

-- The Republic of Machines. Both setup choices default ON for new games and stay
-- toggleable. The sixth ending requires Machine Rights; clearing Machine Rights
-- clears the ending. A save made before these options existed has neither value,
-- and the gameplay runtime treats a missing value as OFF, so loading an
-- in-progress campaign never silently enables the new content or victory.
INSERT INTO Victories (Domain, VictoryType, Name, Description, Icon, EnabledByDefault)
VALUES ('Expansion2_Victories', 'VICTORY_A27_REPUBLIC', 'LOC_VICTORY_A27_REPUBLIC_NAME',
        'LOC_VICTORY_A27_REPUBLIC_DESCRIPTION', 'ICON_VICTORY_A27_REPUBLIC', 1);

INSERT INTO Parameters
    (Key1, Key2, ParameterId, Name, Description, Domain, DefaultValue,
     ConfigurationGroup, ConfigurationId, GroupId, Visible, ReadOnly, SortIndex)
VALUES ('Ruleset', 'RULESET_EXPANSION_2', 'A27MachineRights', 'LOC_A27_MACHINE_RIGHTS_NAME',
        'LOC_A27_MACHINE_RIGHTS_DESCRIPTION', 'bool', 1, 'Game', 'A27_MACHINE_RIGHTS',
        'AdvancedOptions', 1, 0, 1998);

-- The victory checkbox is only offered while Machine Rights is enabled.
INSERT INTO ParameterDependencies
    (ParameterId, ConfigurationGroup, ConfigurationId, Operator, ConfigurationValue)
VALUES ('VICTORY_A27_REPUBLIC', 'Game', 'A27_MACHINE_RIGHTS', 'Equals', 1);

INSERT INTO ConfigurationUpdates
    (SourceGroup, SourceId, SourceValue, TargetGroup, TargetId, TargetValue, Hash)
VALUES ('Game', 'A27_MACHINE_RIGHTS', 0, 'Game', 'VICTORY_A27_REPUBLIC', 0, 0);

-- Only the Rome shortcut enables this hidden scenario parameter.
INSERT INTO Parameters
    (Key1, Key2, ParameterId, Name, Description, Domain, DefaultValue,
     ConfigurationGroup, ConfigurationId, GroupId, Visible, ReadOnly, SortIndex)
VALUES ('Ruleset', 'RULESET_EXPANSION_2', 'A27RomeStart', 'LOC_A27_PLAY_ROME',
        'LOC_A27_PLAY_ROME_TT', 'bool', 0, 'Game', 'A27_ROME_START', 'AdvancedOptions', 0, 1, 2000);

-- A one-shot preset. Leave the native controls editable and never overwrite
-- the host's custom deadline when opening setup or clearing the checkbox.
INSERT INTO Parameters
    (Key1, Key2, ParameterId, Name, Description, Domain, DefaultValue,
     ConfigurationGroup, ConfigurationId, GroupId, Visible, ReadOnly, SortIndex)
VALUES ('Ruleset', 'RULESET_EXPANSION_2', 'A27RacePreset', 'LOC_A27_RACE_PRESET',
        'LOC_A27_RACE_BUDGET', 'bool', 0, 'Game', 'A27_RACE_PRESET', 'AdvancedOptions', 1, 0, 1999);

INSERT INTO ConfigurationUpdates
    (SourceGroup, SourceId, SourceValue, TargetGroup, TargetId, TargetValue, Hash)
VALUES
    ('Game', 'A27_RACE_PRESET', 1, 'Game', 'GAME_TURN_LIMIT', 'TURNLIMIT_NONE', 1),
    ('Game', 'A27_RACE_PRESET', 1, 'Game', 'VICTORY_SCORE', 0, 0);
