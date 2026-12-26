-- Playable late-game mode: start as a newly-spawned AGI-level City 01 in barren
-- unclaimed territory while the rest of the world is populated by thriving empires
-- and city-states.
INSERT INTO Parameters (
    Key1, Key2, ParameterId, Name, Description, Domain, DefaultValue,
    ConfigurationGroup, ConfigurationId, GroupId, Visible, ReadOnly,
    SupportsSinglePlayer, SupportsLANMultiplayer, SupportsInternetMultiplayer,
    SupportsHotSeat, SupportsPlayByCloud, SortIndex
) VALUES (
    'Ruleset', 'RULESET_EXPANSION_2', 'GameMode_A27_City01',
    'LOC_GAMEMODE_A27_CITY01_NAME', 'LOC_GAMEMODE_A27_CITY01_DESCRIPTION',
    'bool', 0, 'Game', 'GAMEMODE_A27_CITY01', 'GameModes', 1, 0,
    1, 0, 0, 0, 0, 1
);

-- Enabling City 01: Awakening in Create Game automatically presets True Start
-- Location Earth Huge, Huge map size, No Turn Limit (disabling Score Victory),
-- the AI 2027 Race Preset, and the Turn-1 Sapien/Kaiju Archon choice modal
-- while keeping every setting customizable (Static = 0).
INSERT INTO ConfigurationUpdates (
    Key1, Key2, SourceGroup, SourceId, SourceValue,
    TargetGroup, TargetId, TargetValue, Hash, Static
) VALUES
(
    'Ruleset', 'RULESET_EXPANSION_2', 'Game', 'GAMEMODE_A27_CITY01', 1,
    'Map', 'MAP_SCRIPT',
    '{4873eb62-8ccc-4574-b784-dda455e74e68}Maps/EarthMaps/TSLWorldMapHuge_XP2.Civ6Map',
    0, 0
),
(
    'Ruleset', 'RULESET_EXPANSION_2', 'Game', 'GAMEMODE_A27_CITY01', 1,
    'Map', 'MAP_SIZE', 'MAPSIZE_HUGE', 1, 0
),
(
    'Ruleset', 'RULESET_EXPANSION_2', 'Game', 'GAMEMODE_A27_CITY01', 1,
    'Game', 'GAME_TURN_LIMIT', 'TURNLIMIT_NONE', 1, 0
),
(
    'Ruleset', 'RULESET_EXPANSION_2', 'Game', 'GAMEMODE_A27_CITY01', 1,
    'Game', 'A27_RACE_PRESET', 1, 0, 0
),
(
    'Ruleset', 'RULESET_EXPANSION_2', 'Game', 'GAMEMODE_A27_CITY01', 1,
    'Game', 'A27_CITY01_HERO_PROMPT', 1, 0, 0
);

-- Allow the hidden GameCalendar parameter to use the scenario calendar.
-- Pin it while Awakening is active and undo the selection on uncheck.
INSERT INTO DomainValues (Domain, Value, Name, SortIndex)
VALUES ('StandardCalendars', 'CALENDAR_STANDARD_FROM_START_ERA', 'LOC_EMPTY', 2);

INSERT INTO ConfigurationUpdates (
    Key1, Key2, SourceGroup, SourceId, SourceValue,
    TargetGroup, TargetId, TargetValue, Hash, Static
) VALUES
(
    'Ruleset', 'RULESET_EXPANSION_2', 'Game', 'GAMEMODE_A27_CITY01', 1,
    'Game', 'CALENDAR_TYPE', 'CALENDAR_STANDARD_FROM_START_ERA', 1, 1
),
(
    'Ruleset', 'RULESET_EXPANSION_2', 'Game', 'GAMEMODE_A27_CITY01', 0,
    'Game', 'CALENDAR_TYPE', 'CALENDAR_STANDARD', 1, 0
);

-- Starting Hero selector shown whenever City 01: Awakening is enabled.
-- Players start Turn 1 with one free Hero unit of their chosen archetype.
INSERT INTO DomainValues (Domain, Value, Name, Description, SortIndex) VALUES
(
    'A27_City01_Hero_Domain', 'ARCHON',
    'LOC_A27_CITY01_HERO_ARCHON_NAME',
    'LOC_A27_CITY01_HERO_ARCHON_DESCRIPTION', 10
),
(
    'A27_City01_Hero_Domain', 'MECHAGODZILLA',
    'LOC_A27_CITY01_HERO_MECHAGODZILLA_NAME',
    'LOC_A27_CITY01_HERO_MECHAGODZILLA_DESCRIPTION', 20
);

INSERT INTO Parameters (
    Key1, Key2, ParameterId, Name, Description, Domain, DefaultValue,
    ConfigurationGroup, ConfigurationId, GroupId, Visible, ReadOnly,
    SupportsSinglePlayer, SupportsLANMultiplayer, SupportsInternetMultiplayer,
    SupportsHotSeat, SupportsPlayByCloud, SortIndex
) VALUES (
    'Ruleset', 'RULESET_EXPANSION_2', 'A27_City01_Hero',
    'LOC_A27_CITY01_HERO_NAME', 'LOC_A27_CITY01_HERO_DESCRIPTION',
    'A27_City01_Hero_Domain', 'ARCHON', 'Game', 'A27_CITY01_HERO',
    'GameOptions', 1, 0, 1, 0, 0, 0, 0, 111
);

INSERT INTO ParameterDependencies (
    ParameterId, ConfigurationGroup, ConfigurationId, Operator, ConfigurationValue
) VALUES (
    'A27_City01_Hero', 'Game', 'GAMEMODE_A27_CITY01', 'Equals', 1
);

-- GameModeItems entry for Create Game's hover placard, preventing fallback to stale
-- Apocalypse meteor tooltip/art and displaying City 01: Awakening's Overseer & Archon card.
INSERT INTO GameModeItems (
    GameModeType, Name, Description, Icon,
    UnitIcon, UnitDescription, UnitName,
    Portrait, Background, SortIndex
) VALUES (
    'GAMEMODE_A27_CITY01',
    'LOC_GAMEMODE_A27_CITY01_NAME',
    'LOC_GAMEMODE_A27_CITY01_DESCRIPTION',
    'ICON_GAMEMODE_A27_CITY01',
    'ICON_UNIT_A27_ZERO_ONE_ARCHON',
    'LOC_UNIT_A27_ZERO_ONE_ARCHON_DESCRIPTION',
    'LOC_UNIT_A27_ZERO_ONE_ARCHON_NAME',
    'A27_Leader_Overseer.dds',
    'A27_Leader_Overseer_BG.dds',
    10
);

-- These flags belong to the match. BasicGameOptions supplies native checkboxes
-- on both the Create Game page and the advanced options page.
INSERT INTO Parameters (
    Key1, Key2, ParameterId, Name, Description, Domain, DefaultValue,
    ConfigurationGroup, ConfigurationId, GroupId, Visible, ReadOnly,
    SupportsSinglePlayer, SupportsLANMultiplayer, SupportsInternetMultiplayer,
    SupportsHotSeat, SupportsPlayByCloud, SortIndex
) VALUES
(
    'Ruleset', 'RULESET_EXPANSION_2', 'A27_City01_QuickMovement',
    'LOC_A27_CITY01_QUICK_MOVEMENT_NAME', 'LOC_A27_CITY01_QUICK_MOVEMENT_DESCRIPTION',
    'bool', 1, 'Game', 'A27_CITY01_QUICK_MOVEMENT', 'BasicGameOptions', 1, 0,
    1, 0, 0, 0, 0, 112
),
(
    'Ruleset', 'RULESET_EXPANSION_2', 'A27_City01_QuickCombat',
    'LOC_A27_CITY01_QUICK_COMBAT_NAME', 'LOC_A27_CITY01_QUICK_COMBAT_DESCRIPTION',
    'bool', 1, 'Game', 'A27_CITY01_QUICK_COMBAT', 'BasicGameOptions', 1, 0,
    1, 0, 0, 0, 0, 113
);

INSERT INTO ParameterDependencies (
    ParameterId, ConfigurationGroup, ConfigurationId, Operator, ConfigurationValue
) VALUES
    ('A27_City01_QuickMovement', 'Game', 'GAMEMODE_A27_CITY01', 'Equals', 1),
    ('A27_City01_QuickCombat', 'Game', 'GAMEMODE_A27_CITY01', 'Equals', 1);
