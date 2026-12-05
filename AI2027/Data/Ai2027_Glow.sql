-- Opt in only after all five glow-only variations are compiled and checked in game.
-- Native color candidates are prepared separately. Register only the exact cooked
-- members that passed purchase/render/save-load acceptance; source masks alone
-- must never enable paid customization.
CREATE TABLE IF NOT EXISTS A27_UnitGlowArt (
    UnitType TEXT NOT NULL PRIMARY KEY REFERENCES Units(UnitType),
    MemberType TEXT NOT NULL,
    Verified INTEGER NOT NULL DEFAULT 0 CHECK (Verified IN (0, 1))
);
