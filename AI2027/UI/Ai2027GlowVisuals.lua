-- The native UI Units tuner documents these SimUnitSystem APIs. No unit is
-- replaced: only its compiled glow material variation changes.
include("Ai2027Glow")
A27GlowVisuals = {}
local V, G = A27GlowVisuals, A27Glow
local indices = {}
for index, color in ipairs(G.ORDER) do indices["A27_GLOW_" .. color] = index end

local function Snapshot(unit)
    local art = G.Art(unit)
    if not art or not SimUnitSystem or not SimUnitSystem.GetVisMemberCount
        or not SimUnitSystem.GetVisMemberArtState or not SimUnitSystem.ChangeVisMemberArtVariation
        or (unit.IsEmbarked and unit:IsEmbarked()) then return nil end
    local count = SimUnitSystem.GetVisMemberCount(unit)
    if type(count) ~= "number" or count < 1 or count > 64 or count % 1 ~= 0 then return nil end
    local members = {}
    for member = 0, count - 1 do
        local state = SimUnitSystem.GetVisMemberArtState(unit, member)
        local index = state and indices[state.Variation]
        if not index or state.Type ~= art.MemberType then return nil end
        members[#members + 1] = {member = member, index = index}
    end
    return members
end

function V.Available(unit)
    local ok, members = pcall(Snapshot, unit)
    return ok and members ~= nil
end

function V.Matches(unit, color)
    local ok, members = pcall(Snapshot, unit)
    if not ok or not members then return false end
    local target = indices["A27_GLOW_" .. G.Canonical(unit, color)]
    for _, item in ipairs(members) do if item.index ~= target then return false end end
    return true
end

local function Move(unit, member, target)
    -- One-step calls match the native tuner contract. Read back every step so
    -- missing/misordered variants never silently recolor some other attachment.
    for _ = 1, #G.ORDER do
        local state = SimUnitSystem.GetVisMemberArtState(unit, member)
        local current = state and indices[state.Variation]
        if not current then return false end
        if current == target then return true end
        local delta = current < target and 1 or -1
        local prior = state.Variation
        local changed = pcall(SimUnitSystem.ChangeVisMemberArtVariation, unit, member, delta)
        local read, after = pcall(SimUnitSystem.GetVisMemberArtState, unit, member)
        if not changed or not read or not after or indices[after.Variation] ~= current + delta then
            -- A malformed intermediate variant may have an unknown name. Undo
            -- the last actual change before the normal per-member restoration,
            -- which can only navigate from recognized variant names.
            if read and after and after.Variation ~= prior then
                pcall(SimUnitSystem.ChangeVisMemberArtVariation, unit, member, -delta)
            end
            return false
        end
    end
    return false
end

local function ApplyColor(unit, color, preview)
    local ok, members = pcall(Snapshot, unit)
    if not ok or not members then return false end
    local target = indices["A27_GLOW_" .. G.Canonical(unit, color)]
    if not target then return false end
    for _, item in ipairs(members) do
        local moved, applied = pcall(Move, unit, item.member, target)
        if not moved or not applied then
            for _, original in ipairs(members) do pcall(Move, unit, original.member, original.index) end
            return false
        end
    end
    if preview then
        local restored = true
        for _, item in ipairs(members) do
            local moved, applied = pcall(Move, unit, item.member, item.index)
            restored = restored and moved and applied
        end
        return restored
    end
    return true
end

function V.CanEquip(unit, color)
    -- Check the actual target and restore the current look before requesting Gold.
    -- A no-op native call or a missing variant must not become a paid unlock.
    return ApplyColor(unit, color, true)
end

function V.Apply(unit)
    return ApplyColor(unit, G.Read(unit).color, false)
end

function V.Sync()
    local visibility = PlayersVisibility[Game.GetLocalPlayer()]
    if not visibility or (UI.IsGameCoreBusy and UI.IsGameCoreBusy()) then return end
    for _, player in pairs(Players) do
        if player:IsAlive() then
            for _, unit in player:GetUnits():Members() do
                if G.Art(unit) and visibility:IsVisible(unit:GetX(), unit:GetY()) then V.Apply(unit) end
            end
        end
    end
end

return V
