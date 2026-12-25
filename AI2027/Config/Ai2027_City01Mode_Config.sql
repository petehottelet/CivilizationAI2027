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
    1, 0, 0, 0, 0, 110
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
