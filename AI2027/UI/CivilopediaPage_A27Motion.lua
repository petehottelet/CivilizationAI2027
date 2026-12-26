include("A27Motion")
include("Ai2027City01Names")

-- CivilopediaSupport builds a private page cache before sorting the tabs
-- and indexing search results. Keep the original PageId for navigation.
local process = CacheData_ProcessData
if process then
    local machine
    function CacheData_ProcessData()
        process()
        machine = A27City01Names.IsLocalPlayerCity01()
        if not machine then return end
        for _, section in ipairs({"DISTRICTS", "BUILDINGS", "WONDERS", "PROJECTS"}) do
            for _, page in ipairs(GetPages(section) or {}) do
                local title = A27City01Names.NameForType(page.PageId)
                if title then
                    page.Title, page.TabName = title, title
                    page.SubTitle = A27City01Names.ProductionText(page.SubTitle)
                end
            end
        end
    end
    local function switchPlayer()
        if machine == nil or machine == A27City01Names.IsLocalPlayerCity01() then return end
        Search.DestroyContext("Civilopedia")
        CacheData()
        PopulateSearchData()
    end
    Events.LocalPlayerChanged.Add(switchPlayer)
    local shutdown = Shutdown
    function Shutdown()
        Events.LocalPlayerChanged.Remove(switchPlayer)
        return shutdown()
    end
end

local statBox = AddRightColumnStatBox
if statBox then
    function AddRightColumnStatBox(title, populate)
        if not A27City01Names.IsLocalPlayerCity01() then return statBox(title, populate) end
        return statBox(title, function(box)
            local label, iconLabel = box.AddLabel, box.AddIconLabel
            function box:AddLabel(text)
                return label(self, A27City01Names.TranslateText(Locale.Lookup(text)))
            end
            function box:AddIconLabel(icon, caption)
                local renamed = type(icon) == "table" and A27City01Names.NameForType(icon[3])
                if renamed then
                    return iconLabel(self, {icon[1], renamed, icon[3], icon[4]}, renamed)
                end
                return iconLabel(self, icon, caption)
            end
            return populate(box)
        end)
    end
end

local chapter = AddChapter
if chapter then
    function AddChapter(header, body)
        if A27City01Names.IsLocalPlayerCity01() then
            if type(body) == "string" then
                body = A27City01Names.TranslateText(Locale.Lookup(body))
            elseif type(body) == "table" then
                -- History and other chapters are arrays of localization keys.
                local paragraphs = {}
                for i, key in ipairs(body) do
                    paragraphs[i] = A27City01Names.ProductionText(Locale.Lookup(key))
                end
                body = paragraphs
            end
        end
        return chapter(header, body)
    end
end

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
