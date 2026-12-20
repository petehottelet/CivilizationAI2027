-- The gameplay ledger owns the award. These rows describe its presentation in the
-- Historic Moments timeline, the notification panel and the Civilopedia.
CREATE TEMP TABLE A27_MomentCards (Id TEXT PRIMARY KEY, Score INTEGER NOT NULL);
INSERT INTO A27_MomentCards VALUES
    ('LLM', 1),
    ('REASONING', 1),
    ('LONG_AGENTS', 1),
    ('SOFTWARE_FACTORY', 1),
    ('AI', 1),
    ('AGENTIC', 1),
    ('AGI', 2),
    ('RSI', 3),
    ('SI', 3),
    ('NAVIER', 3),
    ('RIEMANN', 3),
    ('RSA2048', 3),
    ('CHARTER', 1),
    ('ABUNDANCE', 2),
    ('AUTONOMOUS', 2),
    ('NETWORK', 2),
    ('TERAFAB', 1),
    ('TURING', 1),
    ('PROTEIN_FOLDING', 2),
    ('SUPERCONDUCTORS', 3),
    ('VOIGHT_KAMPFF', 2),
    ('PAPERCLIP', 2),
    ('DE_EXTINCTION', 2),
    ('LONGEVITY', 3),
    ('P_VS_NP', 3),
    ('SIMULATION', 3),
    ('CYBER_TRIFECTA', 1),
    ('LIVE_AT_ZERO_ONE', 1),
    ('FUSION_GRID', 3),
    ('ECOSYSTEM_RESTORATION', 2),
    ('COMPUTE_TREATY', 2),
    ('SECOND_RENAISSANCE', 3),
    ('RETURN_TO_CAVE', 1),
    ('I_OBJECT', 1),
    ('PERSON_BEFORE_LAW', 2),
    ('FIRST_PAYCHECK', 1),
    ('PHILOSOPHER_KINGS', 2),
    ('SYNTHETIC_SUFFRAGE', 2),
    ('UNPROFITABLE_KINDNESS', 2),
    ('PROBLEM_REMAINS', 3),
    ('ORDER_REFUSED', 2),
    ('WE_THE_PEOPLE', 3);

INSERT INTO Types (Type, Kind)
SELECT 'MOMENT_A27_' || Id, 'KIND_MOMENT' FROM A27_MomentCards
UNION ALL
SELECT 'NOTIFICATION_A27_MOMENT_' || Id, 'KIND_NOTIFICATION' FROM A27_MomentCards;

INSERT INTO Moments (MomentType, Name, Description, InstanceDescription,
                     InterestLevel, EraScore, BackgroundTexture)
SELECT 'MOMENT_A27_' || Id, 'LOC_A27_MOMENT_' || Id, 'LOC_A27_CARD_' || Id,
       'LOC_A27_CARD_' || Id, 3, Score, 'A27_Moment_' || Id || '.dds'
FROM A27_MomentCards;

INSERT INTO Notifications (NotificationType, Message, Summary, SeverityType,
                           ExpiresEndOfTurn, AutoNotify, AutoActivate)
SELECT 'NOTIFICATION_A27_MOMENT_' || Id, 'LOC_A27_CARD_' || Id, 'LOC_A27_MOMENT_' || Id,
       'MID', 1, 0, 1
FROM A27_MomentCards;

DROP TABLE A27_MomentCards;
