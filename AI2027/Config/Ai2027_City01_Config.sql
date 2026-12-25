-- Playable Civilization & Leader registration for City 01 (led by Overseer).
-- Loaded in FrontEnd Setup so players can select City 01 / Overseer directly,
-- giving proper loading screens, timeline identity, colors, and unique items.
INSERT INTO Players (
    Domain,
    CivilizationType,
    LeaderType,
    CivilizationName,
    CivilizationIcon,
    LeaderName,
    LeaderIcon,
    CivilizationAbilityName,
    CivilizationAbilityDescription,
    CivilizationAbilityIcon,
    LeaderAbilityName,
    LeaderAbilityDescription,
    LeaderAbilityIcon,
    Portrait,
    PortraitBackground
) VALUES (
    'Players:Expansion2_Players',
    'CIVILIZATION_A27_CITY01',
    'LEADER_A27_CITY01',
    'LOC_A27_CITY01_NAME',
    'ICON_CIVILIZATION_A27_CITY01',
    'LOC_A27_CITY01_LEADER',
    'ICON_LEADER_A27_OVERSEER',
    'LOC_TRAIT_CIVILIZATION_A27_CITY01_NAME',
    'LOC_TRAIT_CIVILIZATION_A27_CITY01_DESCRIPTION',
    'ICON_CIVILIZATION_A27_CITY01',
    'LOC_TRAIT_LEADER_A27_CITY01_NAME',
    'LOC_TRAIT_LEADER_A27_CITY01_DESCRIPTION',
    'ICON_LEADER_A27_OVERSEER',
    'A27_Leader_Overseer.dds',
    'A27_Moment_NETWORK.dds'
);

INSERT INTO PlayerItems (
    Domain,
    CivilizationType,
    LeaderType,
    Type,
    Icon,
    Name,
    Description,
    SortIndex
) VALUES (
    'Players:Expansion2_Players',
    'CIVILIZATION_A27_CITY01',
    'LEADER_A27_CITY01',
    'UNIT_A27_ZERO_ONE_ARCHON',
    'ICON_UNIT_A27_ZERO_ONE_ARCHON',
    'LOC_UNIT_A27_ZERO_ONE_ARCHON_NAME',
    'LOC_UNIT_A27_ZERO_ONE_ARCHON_DESCRIPTION',
    10
), (
    'Players:Expansion2_Players',
    'CIVILIZATION_A27_CITY01',
    'LEADER_A27_CITY01',
    'BUILDING_A27_CITY01_WAR_FOUNDRY',
    'ICON_BUILDING_A27_CITY01_WAR_FOUNDRY',
    'LOC_BUILDING_A27_CITY01_WAR_FOUNDRY_NAME',
    'LOC_BUILDING_A27_CITY01_WAR_FOUNDRY_DESCRIPTION',
    20
);
