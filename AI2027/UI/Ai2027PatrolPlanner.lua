-- Pure decisions for bounded patrols. The adapter supplies only visible,
-- passable plots and operations the engine currently permits.
A27PatrolPlanner = {HEAL_DAMAGE = 40, MIN_COMBAT_MARGIN = -3}
local P = A27PatrolPlanner

function P.Choose(unit, candidates, anchorDistance, turn)
    if unit.damage >= P.HEAL_DAMAGE then return nil, "HEAL" end
    local best, bestScore = nil, -math.huge
    for _, option in ipairs(candidates) do
        local score
        if option.attack and option.visible and option.atWar and not option.city
            and option.anchorDistance <= 5
            and option.margin >= P.MIN_COMBAT_MARGIN then
            score = 1000 + option.margin - option.anchorDistance * 2
        elseif not option.attack and option.visible and option.safe and not option.enemy
            and not option.cityEnemy and option.friendlyLand then
            -- A six-sector route rotates each turn. Return toward the center
            -- when outside the radius, and avoid repeating a tile this turn.
            if anchorDistance > 5 then
                if option.anchorDistance < anchorDistance then
                    score = 200 - option.anchorDistance * 10
                end
            elseif option.anchorDistance <= 5 and not option.visited then
                local desired = (turn + unit.id) % 6
                local difference = math.abs(option.direction - desired)
                difference = math.min(difference, 6 - difference)
                score = 30 - difference * 8 - math.abs(option.anchorDistance - 3) * 3
            end
        end
        if score and (score > bestScore or score == bestScore
            and (not best or option.index < best.index)) then
            best, bestScore = option, score
        end
    end
    return best, best and (best.attack and "ATTACK" or "PATROL") or "HOLD"
end

return P
