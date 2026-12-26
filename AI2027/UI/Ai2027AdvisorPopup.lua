include("AdvisorPopup")
include("Ai2027City01Seat")

local baseShow = ShowAdvisorPopup
local showingMachine = false

function ShowAdvisorPopup(data)
    -- Check at display time, including queued dialogs and hotseat changes.
    if data and data.ShowPortrait then
        local machine = A27City01Seat.IsLocalPlayer()
        if machine ~= showingMachine then
            -- AdvisorPortrait is the glow. Its ring holds the unnamed 128px
            -- image, which normally samples tile zero of the Advisors128 atlas.
            local glow = Controls.AdvisorPortrait
            local ring = glow and glow.GetChildren and glow:GetChildren()[1]
            local face = ring and ring.GetChildren and ring:GetChildren()[1]
            if face and face.SetTexture then
                face:SetTexture(0, 0, machine and "A27_City01_Advisor.dds" or "Advisors128")
                showingMachine = machine
            end
        end
    end
    return baseShow(data)
end
