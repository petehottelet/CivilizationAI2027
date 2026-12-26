-- City 01-only GovernmentScreen wrapper chaining Expansion 2.
-- Re-themes Policy Card titles & descriptions strictly when the local player
-- is CIVILIZATION_A27_CITY01; Trajan and all human leaders stay 100% vanilla.
include("GovernmentScreen_Expansion2")
include("Ai2027City01Names")

local baseRealizePolicyCard = RealizePolicyCard
if baseRealizePolicyCard then
    function RealizePolicyCard(cardInstance, policyType)
        local result = baseRealizePolicyCard(cardInstance, policyType)
        if not cardInstance or not A27City01Names or not A27City01Names.IsActive() then
            return result
        end
        local renamed = A27City01Names.NameForType(policyType)
        local title = renamed
        if title and cardInstance.Title and cardInstance.Title.SetText then
            cardInstance.Title:SetText(title)
            if cardInstance.Title.SetToolTipString then
                cardInstance.Title:SetToolTipString(title)
            end
        elseif cardInstance.Title and cardInstance.Title.GetText then
            local ok, current = pcall(cardInstance.Title.GetText, cardInstance.Title)
            if ok and type(current) == "string" then title = current end
        end
        local desc = nil
        if cardInstance.Description and cardInstance.Description.GetText
            and cardInstance.Description.SetText then
            local ok, rawDesc = pcall(cardInstance.Description.GetText, cardInstance.Description)
            if ok and type(rawDesc) == "string" and rawDesc ~= "" then
                desc = A27City01Names.TranslateText(rawDesc)
                if desc ~= rawDesc then
                    cardInstance.Description:SetText(desc)
                end
            end
        end
        if cardInstance.Draggable and cardInstance.Draggable.SetToolTipString and title then
            local tip = desc and (title .. "[NEWLINE][NEWLINE]" .. desc) or title
            cardInstance.Draggable:SetToolTipString(tip)
        end
        return result
    end
end

local baseRealizePoliciesList = RealizePoliciesList
if baseRealizePoliciesList then
    function RealizePoliciesList(...)
        local result = baseRealizePoliciesList(...)
        if not A27City01Names or not A27City01Names.IsActive() then return result end
        if Controls and Controls.PoliciesListStack and Controls.PoliciesListStack.GetChildren then
            local ok, children = pcall(Controls.PoliciesListStack.GetChildren, Controls.PoliciesListStack)
            if ok and type(children) == "table" then
                for _, child in ipairs(children) do
                    if child and child.GetChildren then
                        local okSub, subs = pcall(child.GetChildren, child)
                        if okSub and type(subs) == "table" then
                            for _, sub in ipairs(subs) do
                                A27City01Names.TranslateControlText(sub)
                                A27City01Names.TranslateControlTooltip(sub)
                            end
                        end
                    end
                    A27City01Names.TranslateControlText(child)
                    A27City01Names.TranslateControlTooltip(child)
                end
            end
        end
        return result
    end
end
