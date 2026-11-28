-- Opt in only after all five glow-only variations are compiled and checked in game.
-- Current unit ArtDefs are native aliases, so this table intentionally has no rows.
CREATE TABLE IF NOT EXISTS A27_UnitGlowArt (
    UnitType TEXT NOT NULL PRIMARY KEY REFERENCES Units(UnitType),
    MemberType TEXT NOT NULL,
    Verified INTEGER NOT NULL DEFAULT 0 CHECK (Verified IN (0, 1))
);
