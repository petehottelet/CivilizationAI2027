-- Each size fits a whole six-second loop in one texture. A frame change
-- adjusts only the source rectangle, never the layout or the game clock.
include("A27PortraitRoster")

function A27PortraitPlayer(image, unitType, size, fallback)
    local file = "A27_Live_" .. unitType:sub(10) .. "_" .. size .. ".dds"
    local stride = size == 95 and 96 or 256
    local elapsed, last, loaded = 0, -1, false
    local function update(dt)
        elapsed = (elapsed + dt) % 6
        local frame = math.floor(elapsed * 24)
        if frame == last then return end
        local x, y = (frame % 12) * stride, math.floor(frame / 12) * stride
        if not loaded then
            if image:SetTexture(x, y, file) == false then return false end
            loaded = true
            image:SetHide(false)
        else
            image:SetTextureOffsetVal(x, y)
        end
        last = frame
    end
    local function stop()
        if loaded then image:UnloadTexture() end
        if fallback then
            image:SetIcon(fallback)
        else
            image:SetHide(true)
        end
        elapsed, last, loaded = 0, -1, false
    end
    return {
        step = function(dt)
            local ok, result = pcall(update, dt)
            return ok and result ~= false
        end,
        stop = stop
    }
end
