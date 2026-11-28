-- Extend the native Victory and Defeat group with searchable AI victory guides.
-- Both layouts use the game's existing Simple renderer and chapter headings.
INSERT INTO CivilopediaPageLayouts (PageLayoutId, ScriptTemplate) VALUES
('A27_VictoryOverview', 'Simple'),
('A27_Victory', 'Simple');

INSERT INTO CivilopediaPageLayoutChapters (PageLayoutId, ChapterId, SortIndex) VALUES
('A27_VictoryOverview', 'CONTENT', 10),
('A27_VictoryOverview', 'PATHS', 20),
('A27_VictoryOverview', 'START', 30),
('A27_VictoryOverview', 'PROGRESS', 40),
('A27_VictoryOverview', 'COMPUTE', 50),
('A27_Victory', 'CONTENT', 10),
('A27_Victory', 'REQUIREMENTS', 20),
('A27_Victory', 'PROGRESS', 30),
('A27_Victory', 'COUNTERPLAY', 40);

INSERT INTO CivilopediaPages
    (SectionId, PageId, PageGroupId, PageLayoutId, Name, SortIndex) VALUES
('CONCEPTS', 'A27_VICTORIES', 'VICTORY', 'A27_VictoryOverview', 'LOC_A27_PEDIA_VICTORIES_NAME', 100),
('CONCEPTS', 'VICTORY_A27_INTELLIGENCE', 'VICTORY', 'A27_Victory', 'LOC_VICTORY_A27_INTELLIGENCE_NAME', 110),
('CONCEPTS', 'VICTORY_A27_AWARENESS', 'VICTORY', 'A27_Victory', 'LOC_VICTORY_A27_AWARENESS_NAME', 120),
('CONCEPTS', 'VICTORY_A27_CURSE', 'VICTORY', 'A27_Victory', 'LOC_VICTORY_A27_CURSE_NAME', 130),
('CONCEPTS', 'VICTORY_A27_AUTOPIA', 'VICTORY', 'A27_Victory', 'LOC_VICTORY_A27_AUTOPIA_NAME', 140),
('CONCEPTS', 'VICTORY_A27_ACCORD', 'VICTORY', 'A27_Victory', 'LOC_VICTORY_A27_ACCORD_NAME', 150),
('CONCEPTS', 'A27_CITY01', 'VICTORY', 'A27_Victory', 'LOC_A27_CITY01_TITLE', 160);

INSERT INTO CivilopediaPageSearchTerms (SectionId, PageId, Term)
SELECT SectionId, PageId, 'LOC_A27_PEDIA_SEARCH_AI' FROM CivilopediaPages
WHERE PageLayoutId IN ('A27_VictoryOverview', 'A27_Victory')
UNION ALL
SELECT SectionId, PageId, 'LOC_A27_PEDIA_SEARCH_INTELLIGENCE' FROM CivilopediaPages
WHERE PageLayoutId IN ('A27_VictoryOverview', 'A27_Victory');

INSERT INTO CivilopediaPageSearchTerms (SectionId, PageId, Term) VALUES
('CONCEPTS', 'A27_VICTORIES', 'LOC_A27_PEDIA_SEARCH_AGI'),
('CONCEPTS', 'A27_VICTORIES', 'LOC_A27_PEDIA_SEARCH_ASI'),
('CONCEPTS', 'VICTORY_A27_INTELLIGENCE', 'LOC_A27_PEDIA_SEARCH_ABUNDANCE'),
('CONCEPTS', 'VICTORY_A27_AWARENESS', 'LOC_A27_PEDIA_SEARCH_COMPUTE'),
('CONCEPTS', 'VICTORY_A27_CURSE', 'LOC_A27_PEDIA_SEARCH_COMPUTE'),
('CONCEPTS', 'VICTORY_A27_AUTOPIA', 'LOC_A27_PEDIA_SEARCH_AUTONOMY'),
('CONCEPTS', 'VICTORY_A27_ACCORD', 'LOC_A27_PEDIA_SEARCH_ALIGNMENT'),
('CONCEPTS', 'VICTORY_A27_ACCORD', 'LOC_A27_PEDIA_SEARCH_SLOWDOWN'),
('CONCEPTS', 'A27_CITY01', 'LOC_A27_PEDIA_SEARCH_CITY01'),
('CONCEPTS', 'A27_CITY01', 'LOC_A27_PEDIA_SEARCH_AGI');
