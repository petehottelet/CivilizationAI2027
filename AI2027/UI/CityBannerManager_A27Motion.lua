include("A27Motion")
include("Ai2027City01Names")

local previous, uninit = CityBanner.UpdateProduction, CityBanner.Uninitialize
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
    if A27City01Names and A27City01Names.IsActive() then
        A27City01Names.TranslateControlTooltip(item.Button)
        A27City01Names.TranslateControlTooltip(item.Icon)
    end
    local id = A27Motion.production(city)
    if not id then return end
    -- Both layers use the same frame. The TextureBar still clips to actual progress.
    A27Motion.play(item.Icon, id, 32)
    A27Motion.play(item.IconMeter, id, 32)
end

function CityBanner:Uninitialize(...)
    release(self)
    return uninit(self, ...)
end
