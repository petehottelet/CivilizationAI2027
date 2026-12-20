-- World first, scored by the production listener. The native screen supplies the frame.
INSERT INTO Types (Type, Kind) VALUES
    ('MOMENT_A27_T800', 'KIND_MOMENT'),
    ('NOTIFICATION_A27_MOMENT_T800', 'KIND_NOTIFICATION');

INSERT INTO Moments (MomentType, Name, Description, InstanceDescription,
                     InterestLevel, EraScore, BackgroundTexture)
VALUES ('MOMENT_A27_T800', 'LOC_A27_MOMENT_T800', 'LOC_A27_CARD_T800',
        'LOC_A27_T800_CAPTION', 3, 3, 'A27_Moment_T800.dds');

INSERT INTO Notifications (NotificationType, Message, Summary, SeverityType,
                           ExpiresEndOfTurn, AutoNotify, AutoActivate)
VALUES ('NOTIFICATION_A27_MOMENT_T800', 'LOC_A27_CARD_T800', 'LOC_A27_MOMENT_T800',
        'MID', 1, 0, 1);
