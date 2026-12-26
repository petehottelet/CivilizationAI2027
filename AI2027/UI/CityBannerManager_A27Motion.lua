include("A27Motion")
include("Ai2027City01Names")

local previous, uninit = CityBanner.UpdateProduction, CityBanner.Uninitialize
local district = CityBanner.UpdateDistrictBanner
if district then
    function CityBanner:UpdateDistrictBanner(...)
        local result = district(self, ...)
        local subject = self.GetDistrict and self:GetDistrict()
        if self.m_Instance and A27City01Names.IsLocalOwner(subject and subject:GetOwner()) then
            A27City01Names.TranslateControlTooltip(self.m_Instance.DistrictIcon)
        end
        return result
    end
end

local function release(banner)
    local manager = banner.m_StatProductionIM
    local old = manager and manager:GetAllocatedInstance(1)
    if old then
        A27Motion.cancel(old.Icon, true)
        A27Motion.cancel(old.IconMeter, true)
    end
end

function CityBanner:UpdateProduction(city)
    release(self)
    previous(self, city)
    if not self.m_StatProductionIM then return end
    local item = self.m_StatProductionIM:GetAllocatedInstance(1)
    if not item then return end
    if not city or city:GetOwner() ~= Game.GetLocalPlayer() then return end
    local id = A27Motion.production(city)
    if A27City01Names and A27City01Names.IsLocalPlayerCity01() then
        if not id and A27City01Names.IsTrainingSettler(city) then
            id = "UNIT_SETTLER"
        end
        local name = A27City01Names.NameForType(id)
        if name and item.Button and item.Button.SetToolTipString and not item.Button.GetToolTipString then
            local turns = city:GetBuildQueue():GetTurnsLeft(id)
            item.Button:SetToolTipString(Locale.Lookup("LOC_CITY_BANNER_PRODUCING", name)
                .. "[NEWLINE]  " .. Locale.Lookup("LOC_CITY_BANNER_TURNS_LEFT_UNTIL_COMPLETE",
                    turns > 0 and turns or "-"))
        end
        A27City01Names.TranslateControlTooltip(item.Button, id)
        A27City01Names.TranslateControlTooltip(item.Icon, id)
        if A27City01Names.ApplyIconOverride(item.Icon, id, 32) then
            A27City01Names.ApplyIconOverride(item.IconMeter, id, 32)
            return
        end
    end
    if not id then return end
    -- Both layers use the same frame. The TextureBar still clips to actual progress.
    A27Motion.play(item.Icon, id, 32)
    A27Motion.play(item.IconMeter, id, 32)
end

function CityBanner:Uninitialize(...)
    release(self)
    return uninit(self, ...)
end
