-- Additive native preferences for major civilizations.
-- These are preferences, not forced orders or a replacement victory strategy.
INSERT INTO AiListTypes (ListType) VALUES
('A27_MajorBuildings'),
('A27_MajorProjects'),
('A27_MajorUnits'),
('A27_MajorTechnologies');

INSERT INTO AiLists (ListType, LeaderType, System) VALUES
('A27_MajorBuildings', 'TRAIT_LEADER_MAJOR_CIV', 'Buildings'),
('A27_MajorProjects', 'TRAIT_LEADER_MAJOR_CIV', 'Projects'),
('A27_MajorUnits', 'TRAIT_LEADER_MAJOR_CIV', 'Units'),
('A27_MajorTechnologies', 'TRAIT_LEADER_MAJOR_CIV', 'Technologies');

INSERT INTO AiFavoredItems (ListType, Item, Favored) VALUES
('A27_MajorBuildings', 'BUILDING_A27_COMPUTE_CENTER', 1),
('A27_MajorBuildings', 'BUILDING_A27_VR_SIMULACRUM', 1),
('A27_MajorBuildings', 'BUILDING_A27_CYBERDYNE_LAB', 1),
('A27_MajorProjects', 'PROJECT_A27_TRAIN_AI', 1),
('A27_MajorProjects', 'PROJECT_A27_TRAIN_AGENTIC', 1),
('A27_MajorProjects', 'PROJECT_A27_TRAIN_AGI', 1),
('A27_MajorProjects', 'PROJECT_A27_TRAIN_SI', 1),
('A27_MajorProjects', 'PROJECT_A27_PUBLIC_DEPLOYMENT', 1),
('A27_MajorProjects', 'PROJECT_A27_CHARTER', 1),
('A27_MajorProjects', 'PROJECT_A27_CONTAINMENT', 1),
('A27_MajorProjects', 'PROJECT_A27_AUDIT', 1),
('A27_MajorProjects', 'PROJECT_A27_RESOLVE_NAVIER', 1),
('A27_MajorProjects', 'PROJECT_A27_SOLVE_RIEMANN', 1),
('A27_MajorProjects', 'PROJECT_A27_DEVELOP_LLM', 1),
('A27_MajorProjects', 'PROJECT_A27_REASONING_MODELS', 1),
('A27_MajorProjects', 'PROJECT_A27_LONG_AGENTS', 1),
('A27_MajorProjects', 'PROJECT_A27_SOFTWARE_FACTORY', 1),
('A27_MajorProjects', 'PROJECT_A27_RECURSIVE_IMPROVEMENT', 1),
('A27_MajorUnits', 'UNIT_A27_SENTINEL_DRONE', 1),
('A27_MajorUnits', 'UNIT_A27_AUTONOMOUS_ARMOR', 1),
('A27_MajorUnits', 'UNIT_A27_ADAPTIVE_SIEGE', 1),
('A27_MajorUnits', 'UNIT_A27_HUMANOID_WORKER', 1),
('A27_MajorUnits', 'UNIT_A27_SERVICE_HUMANOID', 1),
('A27_MajorUnits', 'UNIT_A27_GUARDIAN', 1),
('A27_MajorUnits', 'UNIT_A27_AUTONOMOUS_INFANTRY', 1),
('A27_MajorUnits', 'UNIT_A27_VANGUARD', 1),
('A27_MajorUnits', 'UNIT_A27_SUPPRESSOR', 1),
('A27_MajorUnits', 'UNIT_A27_T800', 1),
('A27_MajorUnits', 'UNIT_A27_REMOTE_ARMOR', 1),
('A27_MajorUnits', 'UNIT_A27_ADVANCED_FRAME', 1),
('A27_MajorUnits', 'UNIT_A27_ADVANCED_ARMOR', 1),
('A27_MajorUnits', 'UNIT_A27_PRECISION_DRONE', 1),
('A27_MajorUnits', 'UNIT_A27_HUNTER_INTERCEPTOR', 1),
('A27_MajorUnits', 'UNIT_A27_COORDINATION_FRAME', 1),
('A27_MajorUnits', 'UNIT_A27_SI_DRAGON', 1),
('A27_MajorUnits', 'UNIT_A27_AERIAL_HUNTER_KILLER', 1),
('A27_MajorUnits', 'UNIT_A27_HUNTER_KILLER_TANK', 1),
('A27_MajorUnits', 'UNIT_A27_SI_VANGUARD', 1),
('A27_MajorUnits', 'UNIT_A27_SI_SUPPRESSOR', 1),
('A27_MajorUnits', 'UNIT_A27_SI_AUTONOMOUS_ARMOR', 1),
('A27_MajorUnits', 'UNIT_A27_SI_HUNTER_INTERCEPTOR', 1),
('A27_MajorUnits', 'UNIT_A27_SI_AERIAL_HUNTER_KILLER', 1),
('A27_MajorUnits', 'UNIT_A27_SI_HUNTER_KILLER_TANK', 1),
('A27_MajorUnits', 'UNIT_A27_PATHFINDER_SCOUT', 1),
('A27_MajorTechnologies', 'TECH_COMPUTERS', 1),
('A27_MajorTechnologies', 'TECH_SATELLITES', 1),
('A27_MajorTechnologies', 'TECH_ROBOTICS', 1),
('A27_MajorTechnologies', 'TECH_ADVANCED_AI', 1);

-- Static preferences cannot read Control, Trust, or Exposure.
-- Audit and Containment depend on their dynamic eligibility markers.
-- Do not favor alternating administration modes or moving a healthy lead
-- laboratory between cities.
-- Supervised administration remains the default; ordinary eligibility and
-- project costs apply equally to human and computer-controlled civilizations.

-- Autonomous submarine recruitment.
INSERT INTO AiFavoredItems (ListType, Item, Favored) VALUES
('A27_MajorUnits', 'UNIT_A27_AGENTIC_SUBMARINE', 1),
('A27_MajorUnits', 'UNIT_A27_AGI_SUBMARINE', 1),
('A27_MajorUnits', 'UNIT_A27_SI_SUBMARINE', 1);
