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
    1, 1, 1, 1, 1, 110
);
