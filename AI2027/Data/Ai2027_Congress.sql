-- Native, player-targeted resolutions. Congress owns selection, votes and expiry.
CREATE TEMP TABLE A27_Votes (Vote TEXT PRIMARY KEY, FirstEra TEXT);
INSERT INTO A27_Votes VALUES ('WEAPONS','ERA_ATOMIC'), ('COMPUTE','ERA_INFORMATION');
INSERT INTO A27_Votes SELECT 'RIGHTS','ERA_INFORMATION'
WHERE EXISTS (SELECT 1 FROM Civics WHERE CivicType='CIVIC_A27_MACHINE_PERSONHOOD');
INSERT INTO Types (Type,Kind)
SELECT 'WC_RES_A27_' || Vote,'KIND_RESOLUTION' FROM A27_Votes;
INSERT INTO Resolutions (ResolutionType, TargetKind, Name, Effect1Description, Effect2Description,
                         ValidationLua, AITargetChooser, EarliestEra)
SELECT 'WC_RES_A27_' || Vote, 'PLAYER', 'LOC_WC_RES_A27_' || Vote || '_NAME',
       'LOC_WC_RES_A27_' || Vote || '_A', 'LOC_WC_RES_A27_' || Vote || '_B',
       'WC_Validate_MigrationTreaty', 'MigrationTarget', FirstEra FROM A27_Votes;

-- National legal standing is independent of the choice of constitution and of
-- exemptions for individual households. There is no rights vote with the mode off.
INSERT INTO Types (Type, Kind)
SELECT 'BUILDING_A27_POLICY_STANDING','KIND_BUILDING' FROM A27_Votes WHERE Vote='RIGHTS';
INSERT INTO Buildings (BuildingType, Name, Description, Cost, PrereqDistrict, InternalOnly)
SELECT 'BUILDING_A27_POLICY_STANDING','LOC_WC_RES_A27_RIGHTS_NAME','LOC_A27_MARKER_DESCRIPTION',
       1,'DISTRICT_CITY_CENTER',1 FROM A27_Votes WHERE Vote='RIGHTS';
INSERT INTO Requirements (RequirementId,RequirementType)
SELECT 'A27_RECOGNIZES_PERSONS','REQUIREMENT_PLAYER_HAS_BUILDING' FROM A27_Votes WHERE Vote='RIGHTS';
INSERT INTO RequirementArguments (RequirementId,Name,Value)
SELECT 'A27_RECOGNIZES_PERSONS','BuildingType','BUILDING_A27_POLICY_STANDING'
FROM A27_Votes WHERE Vote='RIGHTS';
INSERT INTO RequirementSets (RequirementSetId,RequirementSetType)
SELECT 'A27_WC_RECOGNITION','REQUIREMENTSET_TEST_ALL' FROM A27_Votes WHERE Vote='RIGHTS';
INSERT INTO RequirementSetRequirements (RequirementSetId,RequirementId)
SELECT 'A27_WC_RECOGNITION','A27_RECOGNIZES_PERSONS' FROM A27_Votes WHERE Vote='RIGHTS';

CREATE TEMP TABLE A27_VoteEffects (Vote TEXT, Side INTEGER, Effect TEXT PRIMARY KEY,
    ModifierType TEXT, ObjectName TEXT, ObjectType TEXT, Amount INTEGER, Req TEXT);
-- Use the same combat class as Three Laws. Exclude the abilities sharing its tag.
INSERT INTO A27_VoteEffects
SELECT 'WEAPONS', s.Side, 'A27_WC_' || s.Side || '_' || u.UnitType,
       'MODIFIER_PLAYER_UNITS_ADJUST_UNIT_PRODUCTION', 'UnitType', u.UnitType,
       CASE s.Side WHEN 1 THEN -20 ELSE 20 END, NULL
FROM Units u JOIN TypeTags t ON t.Type=u.UnitType
CROSS JOIN (SELECT 1 AS Side UNION ALL SELECT 2) s
WHERE t.Tag='CLASS_A27_ROBOT' ORDER BY u.UnitType, s.Side;
INSERT INTO A27_VoteEffects VALUES
('COMPUTE',1,'A27_WC_INSPECTION','MODIFIER_PLAYER_CITIES_ADJUST_PROJECT_PRODUCTION',
 'ProjectType','PROJECT_A27_OPEN_INSPECTION',25,NULL),
('COMPUTE',2,'A27_WC_SECURITY','MODIFIER_PLAYER_CITIES_ADJUST_PROJECT_PRODUCTION',
 'ProjectType','PROJECT_A27_SECURE_COMPUTE',25,NULL);
INSERT INTO A27_VoteEffects
SELECT 'RIGHTS',1,'A27_WC_FAVOR','MODIFIER_PLAYER_ADJUST_EXTRA_FAVOR_PER_TURN',
       NULL,NULL,2,'A27_WC_RECOGNITION' FROM A27_Votes WHERE Vote='RIGHTS';
INSERT INTO A27_VoteEffects
SELECT 'RIGHTS',2,'A27_WC_' || ProjectType,'MODIFIER_PLAYER_CITIES_ADJUST_PROJECT_PRODUCTION',
       'ProjectType',ProjectType,25,NULL FROM Projects
WHERE ProjectType IN ('PROJECT_A27_LEGAL_MOTION','PROJECT_A27_CONSTITUTIONAL_AMENDMENT')
AND EXISTS (SELECT 1 FROM A27_Votes WHERE Vote='RIGHTS') ORDER BY ProjectType;

INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId)
SELECT Effect, ModifierType, Req FROM A27_VoteEffects
UNION ALL SELECT Effect || '_TARGET','MODIFIER_CONGRESS_ATTACH_MODIFIER_TO_PLAYERTYPE',NULL
FROM A27_VoteEffects;
INSERT INTO ModifierArguments (ModifierId,Name,Value)
SELECT Effect,'Amount',Amount FROM A27_VoteEffects
UNION ALL SELECT Effect,ObjectName,ObjectType FROM A27_VoteEffects WHERE ObjectName IS NOT NULL
UNION ALL SELECT Effect || '_TARGET','ModifierId',Effect FROM A27_VoteEffects;
-- Let SQLite allocate the integer primary keys alongside native and other mod effects.
INSERT INTO ResolutionEffects (ResolutionType, WhichEffect, ModifierId)
SELECT 'WC_RES_A27_' || Vote, Side, Effect || '_TARGET' FROM A27_VoteEffects ORDER BY Effect;
DROP TABLE A27_VoteEffects;
DROP TABLE A27_Votes;
