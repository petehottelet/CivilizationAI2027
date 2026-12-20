local heroes = GameConfiguration.GetValue("GAMEMODE_HEROES")
if heroes == true or heroes == 1 then
    include("ProductionPanel_Babylon_Heroes")
else
    include("ProductionPanel")
end
include("A27Motion")

include("A27QueueMotion")
local populate = PopulateGenericItemData
function PopulateGenericItemData(instance, item)
    local result = populate(instance, item)
    if instance.Icon then A27Motion.play(instance.Icon, item.Type, instance.Icon:GetSizeX()) end
    return result
end
