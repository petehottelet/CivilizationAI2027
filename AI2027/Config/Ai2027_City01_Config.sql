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
    PortraitBackground,
    SortIndex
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
    'A27_Leader_Overseer_BG.dds',
    10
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
    'UNIT_A27_COORDINATION_FRAME',
    'ICON_A27_CITY01_MEDAL_OVERSEER',
    'LOC_UNIT_A27_COORDINATION_FRAME_NAME',
    'LOC_UNIT_A27_COORDINATION_FRAME_DESCRIPTION',
    10
), (
    'Players:Expansion2_Players',
    'CIVILIZATION_A27_CITY01',
    'LEADER_A27_CITY01',
    'UNIT_A27_ZERO_ONE_ARCHON',
    'ICON_A27_CITY01_MEDAL_SAPIEN',
    'LOC_UNIT_A27_ZERO_ONE_ARCHON_NAME',
    'LOC_UNIT_A27_ZERO_ONE_ARCHON_DESCRIPTION',
    20
), (
    'Players:Expansion2_Players',
    'CIVILIZATION_A27_CITY01',
    'LEADER_A27_CITY01',
    'UNIT_A27_MECHAGODZILLA',
    'ICON_A27_CITY01_MEDAL_KAIJU',
    'LOC_UNIT_A27_MECHAGODZILLA_NAME',
    'LOC_UNIT_A27_MECHAGODZILLA_DESCRIPTION',
    30
), (
    'Players:Expansion2_Players',
    'CIVILIZATION_A27_CITY01',
    'LEADER_A27_CITY01',
    'BUILDING_A27_CITY01_WAR_FOUNDRY',
    'ICON_A27_CITY01_MEDAL_FOUNDRY',
    'LOC_BUILDING_A27_CITY01_WAR_FOUNDRY_NAME',
    'LOC_BUILDING_A27_CITY01_WAR_FOUNDRY_DESCRIPTION',
    40
), (
    'Players:Expansion2_Players',
    'CIVILIZATION_A27_CITY01',
    'LEADER_A27_CITY01',
    'DISTRICT_A27_ANTHROCOMPUTE_TOWER',
    'ICON_A27_CITY01_MEDAL_TOWER',
    'LOC_DISTRICT_A27_ANTHROCOMPUTE_TOWER_NAME',
    'LOC_DISTRICT_A27_ANTHROCOMPUTE_TOWER_DESCRIPTION',
    50
), (
    'Players:Expansion2_Players',
    'CIVILIZATION_A27_CITY01',
    'LEADER_A27_CITY01',
    'IMPROVEMENT_A27_ARC_LINE',
    'ICON_A27_CITY01_MEDAL_ARC_LINE',
    'LOC_IMPROVEMENT_A27_ARC_LINE_NAME',
    'LOC_IMPROVEMENT_A27_ARC_LINE_DESCRIPTION',
    60
);

-- Register Overseer (City 01) on Firaxis's True Start Location Earth maps in an
-- unclaimed Arabian Empty Quarter desert enclave (Huge plot 4758 = 78,36; Standard plot 2738 = 50,32).
INSERT OR IGNORE INTO MapLeaders (Map, LeaderType) VALUES
('{4873eb62-8ccc-4574-b784-dda455e74e68}Maps/EarthMaps/TSLWorldMapHuge_XP2.Civ6Map', 'LEADER_A27_CITY01'),
('{4873eb62-8ccc-4574-b784-dda455e74e68}Maps/EarthMaps/TSLEarthStandard_XP2.Civ6Map', 'LEADER_A27_CITY01');

INSERT OR IGNORE INTO MapStartPositions (Map, Plot, Type, Value) VALUES
('{4873eb62-8ccc-4574-b784-dda455e74e68}Maps/EarthMaps/TSLWorldMapHuge_XP2.Civ6Map', 4758, 'LEADER', 'LEADER_A27_CITY01'),
('{4873eb62-8ccc-4574-b784-dda455e74e68}Maps/EarthMaps/TSLEarthStandard_XP2.Civ6Map', 2738, 'LEADER', 'LEADER_A27_CITY01');
