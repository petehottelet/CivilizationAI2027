include("Ai2027City01Names")

-- Initialize seeds the shared filter history with the native Library tag.
-- Install the local lookup only when building the search index, then keep
-- City 01 searches separate so a later human seat sees its own suggestions.
local late, changed = LateInitialize, OnLocalPlayerChanged
local machine, histories
function LateInitialize()
    A27City01Names.BindProductionLocale()
    machine = A27City01Names.IsLocalPlayerCity01()
    histories = {}
    return late()
end

local function historyForSeat(original)
    if not histories or not A27City01Names.IsLocalPlayerCity01() then return original end
    if not histories[original] then
        local history = {}
        for i, text in ipairs(original) do history[i] = A27City01Names.ProductionText(text) end
        histories[original] = history
    end
    return histories[original]
end

local suggestions, update = UpdateSuggestions, UpdateHistory
function UpdateSuggestions(box, panel, manager, history)
    return suggestions(box, panel, manager, historyForSeat(history))
end

function UpdateHistory(history, text)
    return update(historyForSeat(history), text)
end

function OnLocalPlayerChanged(...)
    changed(...)
    local active = A27City01Names.IsLocalPlayerCity01()
    if not g_bSuggestionsInitialized or machine == active then return end
    machine = active
    Search.DestroyContext(SEARCHCONTEXT_SUGGESTIONS)
    g_bSuggestionsInitialized = Search.CreateContext(SEARCHCONTEXT_SUGGESTIONS, "", "", "...")
    if g_bSuggestionsInitialized then
        PopulateSuggestionData()
        Search.Optimize(SEARCHCONTEXT_SUGGESTIONS)
    end
end
