-- Local to each participating UI context. Never install an update callback over
-- another mod. A single InGame context provides the shared frame clock.
include("A27LiveCatalog")
A27Motion = {}
local running = {}

function A27Motion.enabled()
    return Options.GetUserOption("Interface", "PlayHistoricMomentAnimation") ~= 0
end

function A27Motion.cancel(image, restore)
    local entry = image and running[image]
    if not entry then return end
    running[image] = nil
    if restore then
        local x, y, texture = IconManager:FindIconAtlas("ICON_" .. (entry.original or entry.id), entry.size)
        if texture and texture ~= "" then image:SetTexture(x, y, texture) end
    end
end

function A27Motion.clear()
    for image in pairs(running) do A27Motion.cancel(image, true) end
end

local function showFrame(image, sheet, pitch, frame)
    -- Bind both texture and offset. Non-multiple-of-four cells have DDS padding.
    image:SetTexture(frame % 8 * pitch, math.floor(frame / 8) * pitch, sheet)
end

function A27Motion.play(image, id, size, valid, original)
    if not image then return end
    A27Motion.cancel(image, false)
    local source = A27AnimatedIcons[id]
    if not source or not source.sizes[size] then return end

    -- Small controls retain the native icon chosen by the parent, including
    -- local civilization overrides. Never put them on the animation clock.
    local lens = source.index == A27AnimatedIcons.PROJECT_A27_DEVELOP_LLM.index
    if not lens and (size <= 80 or not A27Motion.enabled()) then return end
    if image:GetSizeX() ~= size or image:GetSizeY() ~= size then return end
    local pitch = math.ceil(size / 4) * 4
    local sheet = "A27_LiveArt_" .. source.index .. "_" .. size .. ".dds"
    if lens then
        -- The project and its aliases use the same bright red still at every size.
        showFrame(image, sheet, pitch, 20)
        return
    end
    running[image] = {id = id, size = size, pitch = pitch,
        sheet = sheet, valid = valid, original = original, time = 0, frame = -1}
end

local function step(image, track, dt)
    if track.valid and not track.valid() then
        -- Pooled controls may already belong to a different row. Don't repaint them.
        running[image] = nil
        return
    end
    if not A27Motion.enabled() then A27Motion.cancel(image, true); return end
    if not image:IsVisible() then return end
    track.time = track.time + dt
    if track.time >= 6 then
        A27Motion.cancel(image, true)
        return
    end
    local frame = math.floor(track.time * 64 / 6)
    if frame == track.frame then return end
    showFrame(image, track.sheet, track.pitch, frame)
    track.frame = frame
end

local function tick(dt)
    for image, track in pairs(running) do
        if not pcall(step, image, track, dt) then
            pcall(A27Motion.cancel, image, true)
            running[image] = nil
        end
    end
end

function A27Motion.production(city)
    if not city or city:GetOwner() ~= Game.GetLocalPlayer() then return end
    local queue = city:GetBuildQueue()
    local hash = queue and queue:GetCurrentProductionTypeHash()
    if not hash or hash == 0 then return end
    local building, district, project = GameInfo.Buildings[hash],
        GameInfo.Districts[hash], GameInfo.Projects[hash]
    return building and building.BuildingType or district and district.DistrictType
        or project and project.ProjectType
end

LuaEvents.A27ArtPulse.Add(tick)
if not A27OnTree then Events.LocalPlayerChanged.Add(A27Motion.clear) end
