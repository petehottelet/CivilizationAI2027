-- Shared presentation boundary for report text and gameplay notifications.
A27Text = {}

local function Resolve(key, ...)
    if not Locale or not Locale.Lookup then return nil end
    local ok, value = pcall(Locale.Lookup, key, ...)
    if ok and type(value) == "string" and value ~= "" and not value:match("^LOC_[%w_]+") then
        return value
    end
    return nil
end

function A27Text.TryLookup(key, ...)
    if key == nil or key == "" then return nil end
    return Resolve(key, ...)
end

function A27Text.Lookup(key, ...)
    -- Missing translations and unknown saved statuses must not expose identifiers.
    -- Keep a readable final fallback even if the entire text catalog failed to load.
    return Resolve(key, ...) or Resolve("LOC_A27_TEXT_UNAVAILABLE") or "Information unavailable."
end

return A27Text
