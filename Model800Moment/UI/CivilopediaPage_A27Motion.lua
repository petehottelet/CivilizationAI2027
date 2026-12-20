include("A27Motion")

local portrait, tall, reset = AddPortrait, AddTallPortrait, ResetPageContent
local function animate(icon, isTall)
    local section, page = GetCurrentPage()
    local id = section == "MOMENTS" and page or (icon or ""):gsub("^ICON_", "")
    if not A27AnimatedIcons[id] then return end
    if id == "MOMENT_A27_T800" then AddQuote("LOC_A27_T800_CAPTION") end
    for _, row in ipairs(Controls.RightColumnStack:GetChildren()) do
        if not row:IsHidden() then
            if isTall and row:GetSizeX() == 256 and row:GetSizeY() == 256 then
                A27Motion.play(row, id, 256)
                return
            elseif not isTall then
                for _, child in ipairs(row:GetChildren()) do
                    if child:GetID() == "PortraitIcon" and not child:IsHidden() then
                        A27Motion.play(child, id, 256)
                        return
                    end
                end
            end
        end
    end
end

function AddPortrait(icon, color)
    portrait(icon, color)
    animate(icon, false)
end

function AddTallPortrait(icon)
    tall(icon)
    animate(icon, true)
end

function ResetPageContent()
    A27Motion.clear()
    reset()
end
