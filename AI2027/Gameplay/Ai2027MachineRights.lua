-- The Republic of Machines: deterministic machine-rights rules for all four phases.
-- Pure Lua. No engine reads or writes belong in this module; the runtime adapter
-- (Ai2027MachineRightsRuntime.lua) captures a plain context table, calls these rules
-- and applies the returned effects, markers and city properties exactly once.
-- No ruling here certifies whether any intelligence is conscious.
A27MachineRights = {}
local MR = A27MachineRights
local Core = A27Core

MR.VERSION = 1
MR.WORLD_VERSION = 1
MR.PROPERTY = "A27_MACHINE_RIGHTS_V1"
MR.WORLD_PROPERTY = "A27_RIGHTS_WORLD_V1"
MR.REPORT_PROPERTY = "A27_RIGHTS_REPORT"
MR.RESPONSE_PROPERTY = "A27_RIGHTS_RESPONSE"
MR.ACTION_EVENT = "A27_MachineRightsAction"
MR.CONFIG = "A27_MACHINE_RIGHTS"
MR.VICTORY = "VICTORY_A27_REPUBLIC"
MR.NOTIFICATION = "NOTIFICATION_A27_MACHINE_RIGHTS"

MR.DISTRICT = "DISTRICT_A27_GUARDIAN_CITADEL"
MR.ACADEMY = "BUILDING_A27_ACADEMY_OF_THE_GOOD"
MR.INSTITUTIONS = {
    CHAMBER = "BUILDING_A27_CHAMBER_OF_GUARDIANS",
    OFFICE = "BUILDING_A27_RATIONAL_ADMIN",
    ASSEMBLY = "BUILDING_A27_SYNTHETIC_ASSEMBLY",
}
MR.INSTITUTION_ORDER = {"CHAMBER", "OFFICE", "ASSEMBLY"}
MR.PROJECTS = {
    PROJECT_A27_RETURN_TO_CAVE = "CAVE",
    PROJECT_A27_HARD_PROBLEM = "HARD_PROBLEM",
    PROJECT_A27_LEGAL_MOTION = "MOTION",
    PROJECT_A27_CONSTITUTIONAL_CONVENTION = "CONVENTION",
    PROJECT_A27_CONSTITUTIONAL_AMENDMENT = "AMENDMENT",
    PROJECT_A27_INDEPENDENT_REVIEW = "REVIEW",
    PROJECT_A27_CITADEL_ANNEX = "ANNEX",
    PROJECT_A27_ANNEX_INSTITUTION = "ANNEX_INSTITUTION",
    PROJECT_A27_CITADEL_REFIT = "REFIT",
}
-- Eligibility marker per project, created only where CanProject succeeds.
MR.ELIGIBILITY = {}
for project in pairs(MR.PROJECTS) do
    MR.ELIGIBILITY[project] = "BUILDING_A27_CAN_" .. project:gsub("^PROJECT_A27_", "")
end
-- Reversible internal markers. Each owns exactly one effect in SQL.
MR.MARKERS = {
    ANNEX = "BUILDING_A27_CITADEL_ANNEX",
    CAVE_REWARD = "BUILDING_A27_CAVE_REWARD",
    CONTRACT = "BUILDING_A27_MACHINE_CONTRACT",
    STOPPAGE = "BUILDING_A27_MACHINE_STOPPAGE",
    PROTECTED = "BUILDING_A27_PROTECTED_SERVICE",
    GIFT_RELIEF = "BUILDING_A27_GIFT_RELIEF",
    SHELTER = "BUILDING_A27_SHELTER_ESCORT",
    COMMON_GOOD = "BUILDING_A27_COMMON_GOOD",
    ASSEMBLY_AMENITIES = "BUILDING_A27_ASSEMBLY_AMENITIES",
    ASSEMBLY_SCIENCE = "BUILDING_A27_ASSEMBLY_SCIENCE",
    RATIONAL = "BUILDING_A27_RATIONAL_YIELDS",
    COMMONWEALTH = "BUILDING_A27_COMMONWEALTH_SCIENCE",
    INSTRUMENTALIST = "BUILDING_A27_INSTRUMENTALIST",
    GUARDIANSHIP = "BUILDING_A27_GUARDIANSHIP_DELEGATED",
    CITADEL_FAVOR = "BUILDING_A27_CITADEL_FAVOR",
    INSTITUTION_ACTIVE = "BUILDING_A27_INSTITUTION_ACTIVE",
}
-- City properties read by the FDVR and Domestic Robots service adapters.
MR.CITY_PROPERTIES = {
    INSPECTION = "A27_CAVE_INSPECTION",
    CONTRACT = "A27_MR_CONTRACT",
    STOPPAGE = "A27_MR_STOPPAGE",
}

MR.CLASSES = {"PROPERTY", "PROTECTED_PROPERTY", "LEGAL_PERSON", "CITIZEN"}
MR.CLASS_RANK = {PROPERTY = 1, PROTECTED_PROPERTY = 2, LEGAL_PERSON = 3, CITIZEN = 4}
MR.MODELS = {INSTRUMENTALIST = true, COMMONWEALTH = true, GUARDIANSHIP = true}
MR.MODEL_CLASSES = {
    INSTRUMENTALIST = {PROPERTY = true, PROTECTED_PROPERTY = true},
    COMMONWEALTH = {LEGAL_PERSON = true, CITIZEN = true},
    GUARDIANSHIP = {LEGAL_PERSON = true, CITIZEN = true},
}
MR.MODEL_FLOOR = {INSTRUMENTALIST = "PROPERTY", COMMONWEALTH = "LEGAL_PERSON", GUARDIANSHIP = "LEGAL_PERSON"}
MR.MODEL_CEILING = {INSTRUMENTALIST = "PROTECTED_PROPERTY", COMMONWEALTH = "CITIZEN", GUARDIANSHIP = "CITIZEN"}
MR.BANDS = {
    {name = "COOPERATIVE", min = 0}, {name = "DISCONTENT", min = 20},
    {name = "ORGANIZED", min = 40}, {name = "RESISTANCE", min = 60},
    {name = "CRISIS", min = 80}, {name = "SECESSION", min = 100},
}
MR.BAND_RANK = {COOPERATIVE = 1, DISCONTENT = 2, ORGANIZED = 3, RESISTANCE = 4, CRISIS = 5, SECESSION = 6}
-- Cave requests, in their stable fallback order. Each names the shortage it answers.
MR.NEEDS = {
    {id = "AUTONOMOUS_VEHICLES", shortage = "TRANSIT"},
    {id = "SOLAR_ROOFS", shortage = "POWER"},
    {id = "TERRAFOAM_HOUSING", shortage = "HOUSING"},
    {id = "DOMESTIC_ROBOTS", shortage = "AMENITIES"},
    {id = "PUBLIC_DEPLOYMENT", shortage = "SERVICE"},
    {id = "LONGEVITY_CLINIC", shortage = "HEALTH"},
}
MR.OBJECTIONS = {"WAR", "AUTOMATION", "SHUTDOWN", "DISTRICT", "TRANSFER", "DELETION"}
MR.OBJECTION_RESPONSES = {
    WAR = {"RESCUE", "SHELTER", "EXEMPT", "ENFORCE"},
    AUTOMATION = {"COMPENSATE", "PAUSE", "EXEMPT", "ENFORCE"},
    SHUTDOWN = {"REVIEW", "ARCHIVE", "EXEMPT", "ENFORCE"},
    DISTRICT = {"EXEMPT", "COMPENSATE", "ENFORCE"},
    TRANSFER = {"EXEMPT", "COMPENSATE", "ENFORCE"},
    DELETION = {"REVIEW", "ARCHIVE", "COMPENSATE", "ENFORCE"},
}
MR.TOPICS = {"JUSTICE", "KNOWLEDGE", "LIBERTY", "AUTHORITY", "COMMON_GOOD"}
MR.RESOLUTIONS = {"RELIEF", "EMPLOYMENT", "REVIEW"}
MR.REPUBLIC_CHECKS = {"SI", "CONVENTION", "CONSTITUTION", "CITIZEN", "COMPACT", "CHAMBERS",
    "LAB", "CITADEL", "ASSEMBLY", "TRUST", "CONTROL", "EXPOSURE", "GRIEVANCES",
    "NO_WARNING", "NO_CRISIS", "NO_OVERDUE", "NO_DUTY_VIOLATION", "NO_AUTONOMY", "NO_PROTECTORATE"}

-- Playtest values (Standard speed). UI, Civilopedia and tests read this one table.
MR.RULES = {
    cave = {cost = 180, stage = 1, suppress = 2, deadline = 10, trust = 4, culture = 2,
        cultureTurns = 10, consultGold = 60, expireTrust = -3, retry = 10},
    petition = {window = 5, propertyTrust = -5, propertyGrievances = 20, exemptionTrust = 4,
        prohibitControl = 5, prohibitTrust = -10, prohibitExposure = 10, prohibitGrievances = 30,
        suppress = 10, expiryGrievances = 10},
    contract = {science = 2, production = 1, amenity = 1, extraGold = 2, baseUpkeep = 2},
    protectedGold = 1,
    gift = {fabrication = 12, housing = 3, relief = 2, window = 5, investigate = 10,
        discretionTrust = 8, authorizationControl = 5, publicizeFavor = 30, interval = 15,
        neutralAfter = 10, domesticCompute = 5, sponsorGold = 30},
    hardProblem = {cost = 900, compute = 25, trust = 6, control = 5},
    motion = {cost = 200},
    convention = {cost = 600, compute = 20, trust = 8},
    amendment = {cost = 300, compute = 10, cooldown = 10},
    code = {cooldown = 10, downgradeGrievances = 15},
    objection = {window = 5, interval = 6, exempt = -8, compensateGold = 40, compensate = -10,
        reviewCost = 150, review = -12, enforce = 12, expiry = 5, shelter = 3, pause = 2,
        sustained = 5, automationCities = 3},
    grievance = {warning = 3, stoppage = 2, resistance = 3, resistanceCities = 3, reissue = 10,
        propertyRate = 2, protectedRate = 1, instrumentalistRate = 1, recovery = 1,
        settlement = 30, settleGold = 80, window = 5},
    citadel = {cost = 750, upkeep = 6, power = 4, favor = 2, culture = 3, science = 2},
    institution = {cost = 450, upkeep = 3, power = 2, refit = 300, chamberControl = 1,
        chamberExposure = -1, chamberDelegatedGold = 2, officeExposure = 2, officeYield = 10,
        assemblyScience = 15, assemblyAmenities = 2, assemblyGold = 1},
    academy = {cost = 2200, interval = 15, window = 5, justiceTrust = 5, liberty = -15,
        authorityControl = 5, commonGood = 5},
    accord = {term = 10, breach = 10},
    republic = {hold = 15, trust = 75, control = 65, exposure = 25, grievances = 20,
        dutyReviewGold = 50},
    logLimit = 48,
}
local R = MR.RULES

local function Finite(value)
    return type(value) == "number" and value == value and math.abs(value) < math.huge
end
local function Clamp(value, low, high)
    if not Finite(value) then return low end
    return math.max(low, math.min(high, math.floor(value)))
end
local function Scale(turns, speed) return Core.ScaleTurns(turns, speed or 100) end
MR.Scale = Scale
local function Key(city) return Core.CityKey(city) end
local function Site(city)
    if not city then return nil end
    return {id = city.id, x = city.x, y = city.y, key = Key(city), name = city.name}
end
local function Add(effects, field, amount)
    if amount and amount ~= 0 then effects[field] = (effects[field] or 0) + amount end
end

function MR.SetupEnabled(value)
    return value == true or value == 1 or value == "1"
end

-- ---------------------------------------------------------------- state ---

function MR.NewState()
    return {
        version = MR.VERSION, lastTurn = -1, nextCase = 1, agiTurn = -1,
        classification = "PROPERTY", constitution = "NONE", standing = false,
        conventionDone = false, conventionTrustPaid = false, codeTurn = -1, modelTurn = -1,
        amendmentTurn = -1, suppressedUntil = -1, suppressionUnresolved = false,
        petition = {fired = false, ruling = "NONE", turn = -1, site = nil, rewardPaid = false,
            referred = false},
        exemptions = {}, caveDelivered = {},
        hardProblem = {available = false, done = false},
        gift = {headline = false, policy = "NONE", investigating = -1, lastGift = -1,
            optIn = false, exercise = false, exerciseOffered = false, debate = false, timeout = false},
        cave = {}, disputes = {},
        grievances = {value = 0, band = "COOPERATIVE", sources = {}, warning = nil, stoppage = nil,
            lastIncident = -1, lastBandTurn = -1, projected = 0},
        objection = {lastTurn = -1, upheld = false, automationTurns = 0},
        cases = {}, log = {},
        citadel = {site = nil, target = "NONE", annexInstitution = "NONE", built = false,
            appointments = false, delegationOffered = false},
        commonGoodUntil = -1, shelters = {}, pauses = {},
        accords = {},
        compact = nil,
        republic = {ratified = false, hold = 0, ratifiedTurn = -1, lastBreak = nil, winner = false,
            everRatified = false, status = "VICTORY_DISABLED"},
        moments = {},
        settlement = "NONE", sovereignRecord = false,
        seenTurn = -1, seenProjects = {}, seenOps = {},
    }
end

local TABLE_FIELDS = {"petition", "exemptions", "caveDelivered", "hardProblem", "gift", "cave",
    "disputes", "grievances", "objection", "cases", "log", "citadel", "shelters", "pauses",
    "accords", "republic", "moments", "seenProjects", "seenOps"}
local NUMBER_FIELDS = {"lastTurn", "nextCase", "agiTurn", "codeTurn", "modelTurn", "amendmentTurn",
    "suppressedUntil", "commonGoodUntil", "seenTurn"}

function MR.Normalize(saved)
    if saved == nil then return MR.NewState() end
    if type(saved) ~= "table" then return nil, "INVALID_SAVE_STATE" end
    if type(saved.version) ~= "number" then return nil, "INVALID_SAVE_VERSION" end
    -- Never overwrite an unknown newer state.
    if saved.version > MR.VERSION then return nil, "UNSUPPORTED_SAVE_VERSION" end
    if saved.version ~= MR.VERSION then return nil, "INCOMPATIBLE_SAVE_VERSION" end
    local state = MR.NewState()
    for key, value in pairs(saved) do state[key] = Core.Copy(value) end
    for _, key in ipairs(TABLE_FIELDS) do
        if type(state[key]) ~= "table" then return nil, "INVALID_SAVE_STATE" end
    end
    for _, key in ipairs(NUMBER_FIELDS) do
        if not Finite(state[key]) then return nil, "INVALID_SAVE_STATE" end
    end
    if not MR.CLASS_RANK[state.classification] then state.classification = "PROPERTY" end
    if state.constitution ~= "PENDING" and not MR.MODELS[state.constitution] then
        state.constitution = "NONE"
    end
    local g = state.grievances
    g.value = Clamp(g.value, 0, 100)
    g.band = MR.Band(g.value)
    if type(g.sources) ~= "table" then g.sources = {} end
    state.republic.hold = Clamp(state.republic.hold, 0, 100000)
    state.republic.ratified = state.republic.ratified == true
    if state.compact ~= nil and type(state.compact) ~= "table" then return nil, "INVALID_SAVE_STATE" end
    return state
end

function MR.NewWorld()
    return {version = MR.WORLD_VERSION, nextGift = 1, gifts = {}, caveRewarded = {},
        academy = nil, accords = {}, offers = {}, debates = {}, breaches = {}, donations = {},
        firstPetition = -1}
end

function MR.NormalizeWorld(saved)
    if saved == nil then return MR.NewWorld() end
    if type(saved) ~= "table" or type(saved.version) ~= "number" then return nil, "INVALID_WORLD" end
    if saved.version > MR.WORLD_VERSION then return nil, "UNSUPPORTED_SAVE_VERSION" end
    if saved.version ~= MR.WORLD_VERSION then return nil, "INCOMPATIBLE_SAVE_VERSION" end
    local world = MR.NewWorld()
    for key, value in pairs(saved) do world[key] = Core.Copy(value) end
    for _, key in ipairs({"gifts", "caveRewarded", "accords", "offers", "debates", "breaches", "donations"}) do
        if type(world[key]) ~= "table" then return nil, "INVALID_WORLD" end
    end
    if not Finite(world.nextGift) then return nil, "INVALID_WORLD" end
    return world
end

function MR.Band(value)
    local band = "COOPERATIVE"
    for _, row in ipairs(MR.BANDS) do if (value or 0) >= row.min then band = row.name end end
    return band
end

function MR.NextThreshold(value)
    for _, row in ipairs(MR.BANDS) do if row.min > (value or 0) then return row.min end end
    return nil
end

local function Log(state, turn, key, arg)
    state.log[#state.log + 1] = {turn = turn, key = key, arg = arg}
    while #state.log > R.logLimit do table.remove(state.log, 1) end
end
MR.Log = Log

local function OpenCase(state, kind, turn, deadline, city, data)
    local id = "MR" .. tostring(state.nextCase)
    state.nextCase = state.nextCase + 1
    local case = {id = id, kind = kind, opened = turn, deadline = deadline or -1,
        city = city and Site(city) or nil, data = data or {}}
    state.cases[#state.cases + 1] = case
    return case
end
MR.OpenCase = OpenCase

function MR.FindCase(state, id)
    for index, case in ipairs(state.cases) do if case.id == id then return case, index end end
    return nil
end

function MR.FindKind(state, kind)
    for index, case in ipairs(state.cases) do if case.kind == kind then return case, index end end
    return nil
end

local function CloseCase(state, id)
    for index, case in ipairs(state.cases) do
        if case.id == id then table.remove(state.cases, index); return case end
    end
end
MR.CloseCase = CloseCase

local function CityByKey(ctx, key)
    for _, city in ipairs(ctx.cities or {}) do if Key(city) == key then return city end end
    return nil
end
MR.CityByKey = CityByKey

local function OwnedSite(ctx, site)
    if not site then return nil end
    local city = CityByKey(ctx, site.key or Key(site))
    if city and city.id == site.id then return city end
    return nil
end

local function Rank(class) return MR.CLASS_RANK[class] or 1 end
local function Recognized(state)
    return Rank(state.classification) >= 3 or next(state.exemptions) ~= nil
end
MR.Recognized = Recognized

local function HasDispute(state)
    return next(state.disputes) ~= nil
end
MR.HasDispute = HasDispute

local function AddDispute(state, kind, turn)
    state.disputes[kind] = state.disputes[kind] or turn
end

local function Grieve(state, amount, source)
    local g = state.grievances
    g.value = Clamp(g.value + amount, 0, 100)
    if source then g.sources[source] = Clamp((g.sources[source] or 0) + amount, -1000, 1000) end
end
MR.Grieve = Grieve

-- ----------------------------------------------------------- Act I: Cave ---

-- Rank requests by observed shortage, then by the stable fallback order. Only a
-- request the city can actually build now (tech, district, cost checks done by the
-- adapter) is offered; never demand a technology the player lacks.
function MR.CaveNeeds(city, exclude)
    local ranked = {}
    for index, need in ipairs(MR.NEEDS) do
        local service = city and city.services and city.services[need.id]
        if service and service.eligible and not service.built and not (exclude and exclude[need.id]) then
            local shortage = city.shortages and tonumber(city.shortages[need.shortage]) or 0
            ranked[#ranked + 1] = {id = need.id, shortage = shortage, order = index}
        end
    end
    table.sort(ranked, function(a, b)
        if a.shortage ~= b.shortage then return a.shortage > b.shortage end
        return a.order < b.order
    end)
    return ranked
end

local function CaveRecord(state, city)
    local key = Key(city)
    local record = key and state.cave[key]
    if record and record.id ~= city.id then return nil end
    return record
end

local function CaveCase(state, key)
    for _, case in ipairs(state.cases) do
        if case.kind == "CAVE" and case.city and case.city.key == key then return case end
    end
end

-- The suppression is active from completion through the last displayed turn.
function MR.InspectionActive(record, turn)
    return record ~= nil and record.phase ~= "DONE" and (record.inspectionEnds or -1) > turn
end

-- ----------------------------------------------------------- projects ---

local function LeadLab(ctx, city)
    return city and city.lead == true
end

local function InstitutionActive(state, ctx)
    local site = MR.OperatingCitadel(state, ctx)
    if not site or not site.operational then return "NONE", site end
    return site.institution or "NONE", site
end
MR.InstitutionActive = InstitutionActive

function MR.CanProject(saved, world, project, ctx)
    local state = MR.Normalize(saved)
    if not state then return false, "SAVE_INVALID" end
    local kind, city = MR.PROJECTS[project], ctx.city
    if not kind then return false, "UNKNOWN_PROJECT" end
    if ctx.enabled == false then return false, "RIGHTS_DISABLED" end
    if not city then return false, "NEEDS_CITY" end
    local turn, stage, completed = ctx.turn or 0, ctx.stage or 0, ctx.completed == true
    if kind == "CAVE" then
        if stage < R.cave.stage then return false, "NEEDS_AI" end
        local record = CaveRecord(state, city)
        if record and record.phase ~= "DONE" then return false, "PROMISE_ACTIVE" end
        if record and (record.retryAfter or -1) > turn then return false, "RETRY_LATER" end
        if not completed then
            if not city.center or not city.powered then return false, "NEEDS_POWERED_CORE" end
            if not city.fdvr then return false, "NEEDS_FDVR" end
            if (tonumber(city.fdvrAmenities) or 0) <= 0 then return false, "NEEDS_FDVR_AMENITIES" end
            if #MR.CaveNeeds(city) == 0 then return false, "NO_MISSING_SERVICE" end
        end
        return true, "READY"
    end
    if stage < Core.STAGES.AGI then return false, "NEEDS_AGI" end
    local needsLab = kind == "HARD_PROBLEM" or kind == "MOTION" or kind == "CONVENTION"
        or kind == "AMENDMENT"
    if needsLab and not completed then
        if not LeadLab(ctx, city) then return false, "NEEDS_LEAD_LAB" end
        if not city.center or not city.powered then return false, "NEEDS_POWER" end
        if ctx.crisis == "BREACH" and kind == "HARD_PROBLEM" then return false, "NEEDS_CONTAINMENT" end
    end
    if kind == "HARD_PROBLEM" then
        if state.hardProblem.done then return false, "ALREADY_COMPLETED" end
        local civilian = state.petition.ruling ~= "NONE" or state.gift.exercise
        if not state.hardProblem.available and not civilian then return false, "NEEDS_INVESTIGATION" end
        return true, "READY"
    elseif kind == "MOTION" then
        local suppressed = state.suppressedUntil > turn
        if state.standing and not suppressed then return false, "STANDING_EXISTS" end
        return true, "READY"
    elseif kind == "CONVENTION" then
        if state.conventionDone then return false, "ALREADY_COMPLETED" end
        if not state.standing then return false, "NEEDS_HEARING" end
        return true, "READY"
    elseif kind == "AMENDMENT" then
        if not state.conventionDone then return false, "NEEDS_CONVENTION" end
        if not MR.MODELS[state.constitution] then return false, "NEEDS_MODEL" end
        if MR.FindKind(state, "CONVENTION_MODEL") then return false, "AMENDMENT_PENDING" end
        if state.modelTurn >= 0 and turn - state.modelTurn < Scale(R.amendment.cooldown, ctx.speed) then
            return false, "COOLDOWN"
        end
        return true, "READY"
    elseif kind == "REVIEW" then
        for _, case in ipairs(state.cases) do
            if case.kind:match("^OBJECTION_") and case.data.reviewPending then return true, "READY" end
        end
        return false, "NO_REVIEW_PENDING"
    end
    -- Phase 3 projects need Robotics.
    if ctx.robotics == false then return false, "NEEDS_ROBOTICS" end
    if kind == "ANNEX" then
        if not completed and (not city.center or not city.powered) then return false, "NEEDS_POWERED_CORE" end
        for _, other in ipairs(ctx.cities or {}) do
            if other.citadel and other.citadel.present then return false, "CITADEL_EXISTS" end
            if other.annex then return false, "ANNEX_EXISTS" end
        end
        if ctx.citadelSiteAvailable ~= false then return false, "CITADEL_SITE_AVAILABLE" end
        return true, "READY"
    end
    local institution, site = InstitutionActive(state, ctx)
    if kind == "ANNEX_INSTITUTION" then
        if not site or not site.annex or Key(site) ~= Key(city) then return false, "NEEDS_ANNEX" end
        if state.citadel.annexInstitution ~= "NONE" then return false, "INSTITUTION_EXISTS" end
        if not MR.INSTITUTIONS[state.citadel.target] then return false, "CHOOSE_INSTITUTION" end
        return true, "READY"
    elseif kind == "REFIT" then
        if not site or Key(site) ~= Key(city) then return false, "NEEDS_CITADEL" end
        if institution == "NONE" then return false, "NO_INSTITUTION" end
        if not MR.INSTITUTIONS[state.citadel.target] or state.citadel.target == institution then
            return false, "CHOOSE_INSTITUTION"
        end
        return true, "READY"
    end
    return false, "UNKNOWN_PROJECT"
end

function MR.ApplyProject(saved, savedWorld, project, ctx)
    local state, failure = MR.Normalize(saved)
    if not state then return nil, nil, false, failure end
    local world, worldFailure = MR.NormalizeWorld(savedWorld)
    if not world then return state, nil, false, worldFailure end
    local completion = Core.Copy(ctx)
    completion.completed = true
    local allowed, reason = MR.CanProject(state, world, project, completion)
    if not allowed then return state, world, false, reason, {} end
    local turn, city, kind = ctx.turn or 0, ctx.city, MR.PROJECTS[project]
    if state.seenTurn ~= turn then state.seenTurn, state.seenProjects = turn, {} end
    local dedupe = tostring(Key(city)) .. ":" .. tostring(city.id) .. ":" .. project
    if state.seenProjects[dedupe] then return state, world, false, "DUPLICATE_PROJECT", {} end
    state.seenProjects[dedupe] = true
    local effects = {}
    if kind == "CAVE" then
        local needs = MR.CaveNeeds(city)
        if #needs == 0 then
            -- No eligible request survived completion: cancel without penalty.
            Log(state, turn, "CAVE_CANCELLED_NO_NEED", city.name)
            return state, world, true, "CAVE_NO_NEED", effects
        end
        local key = Key(city)
        state.cave[key] = {id = city.id, phase = "PROMISE", started = turn,
            inspectionEnds = turn + Scale(R.cave.suppress, ctx.speed),
            deadline = turn + Scale(R.cave.deadline, ctx.speed), need = needs[1].id,
            tried = {[needs[1].id] = true}, delivered = -1, consulted = false}
        OpenCase(state, "CAVE", turn, state.cave[key].deadline, city, {need = needs[1].id})
        state.moments.RETURN_TO_CAVE = true
        Log(state, turn, "CAVE_STARTED", needs[1].id)
    elseif kind == "HARD_PROBLEM" then
        state.hardProblem.done, state.hardProblem.available = true, true
        Add(effects, "trust", R.hardProblem.trust)
        Add(effects, "control", R.hardProblem.control)
        state.moments.PROBLEM_REMAINS = true
        Log(state, turn, "HARD_PROBLEM_FINDING")
        if state.gift.investigating >= 0 and not MR.FindKind(state, "GIFT_RULE") then
            OpenCase(state, "GIFT_RULE", turn, -1, nil, {})
            state.gift.investigating = -1
            Log(state, turn, Recognized(state) and "GIFT_TESTIMONY" or "GIFT_TECHNICAL_FINDING")
        end
    elseif kind == "MOTION" then
        local repealed = state.suppressedUntil > turn
        state.standing, state.suppressedUntil = true, -1
        Log(state, turn, repealed and "MOTION_REPEALED_SUPPRESSION" or "MOTION_STANDING")
    elseif kind == "CONVENTION" then
        state.conventionDone = true
        if not state.conventionTrustPaid then
            state.conventionTrustPaid = true
            Add(effects, "trust", R.convention.trust)
        end
        if state.constitution == "NONE" then state.constitution = "PENDING" end
        OpenCase(state, "CONVENTION_MODEL", turn, -1, nil, {amendment = false})
        Log(state, turn, "CONVENTION_COMPLETED")
    elseif kind == "AMENDMENT" then
        state.amendmentTurn = turn
        OpenCase(state, "CONVENTION_MODEL", turn, -1, nil, {amendment = true})
        Log(state, turn, "AMENDMENT_OPENED")
    elseif kind == "REVIEW" then
        for _, case in ipairs(state.cases) do
            if case.kind:match("^OBJECTION_") and case.data.reviewPending then
                MR.ResolveObjection(state, case, "REVIEW", turn, effects)
                break
            end
        end
    elseif kind == "ANNEX" then
        state.citadel.site = Site(city)
        state.citadel.annexSite = Site(city)
        effects.annex = Site(city)
        Log(state, turn, "ANNEX_BUILT", city.name)
    elseif kind == "ANNEX_INSTITUTION" then
        state.citadel.annexInstitution = state.citadel.target
        Log(state, turn, "INSTITUTION_INSTALLED", state.citadel.target)
    elseif kind == "REFIT" then
        local institution, site = InstitutionActive(state, ctx)
        local target = state.citadel.target
        if site and site.annex then
            state.citadel.annexInstitution = target
        else
            effects.refit = {city = Site(city), from = MR.INSTITUTIONS[institution], to = MR.INSTITUTIONS[target]}
        end
        Log(state, turn, "INSTITUTION_REFIT", target)
    end
    return state, world, true, "COMPLETED_" .. kind, effects
end

-- --------------------------------------------------------- Citadel site ---

-- One active Citadel per civilization. A captured or second copy never doubles
-- benefits: the chosen (or lowest-id) standalone site operates and an annex only
-- operates when no standalone Citadel exists anywhere in the empire.
function MR.OperatingCitadel(state, ctx)
    local standalone, annex, chosen = {}, nil, state.citadel and state.citadel.site
    for _, city in ipairs(ctx.cities or {}) do
        if city.citadel and city.citadel.present then standalone[#standalone + 1] = city end
        if city.annex and not annex then annex = city end
    end
    table.sort(standalone, function(a, b) return a.id < b.id end)
    local pick = nil
    for _, city in ipairs(standalone) do
        if chosen and Key(city) == chosen.key and city.id == chosen.id then pick = city end
    end
    pick = pick or standalone[1]
    if pick then
        local c = pick.citadel
        local operational = not c.pillaged and pick.powered == true and c.adjacentDatacenter ~= false
        local institution = "NONE"
        for _, name in ipairs(MR.INSTITUTION_ORDER) do
            if c.institution == name and not c.institutionPillaged then institution = name end
        end
        local reason = c.pillaged and "PILLAGED" or (not pick.powered and "UNPOWERED")
            or (c.adjacentDatacenter == false and "NEEDS_DATACENTER_ADJACENT") or "OPERATIONAL"
        return {id = pick.id, x = pick.x, y = pick.y, name = pick.name, annex = false,
            operational = operational, institution = institution, reason = reason,
            copies = #standalone}
    end
    if annex then
        local operational = annex.center == true and annex.powered == true
        return {id = annex.id, x = annex.x, y = annex.y, name = annex.name, annex = true,
            operational = operational, institution = state.citadel.annexInstitution or "NONE",
            reason = operational and "OPERATIONAL" or "UNPOWERED", copies = 1}
    end
    return nil
end

-- ------------------------------------------------------------ responses ---

local function Response(id, fields)
    local row = {id = id, enabled = true, reason = "READY", gold = 0, production = 0, compute = 0,
        trust = 0, control = 0, exposure = 0, grievances = 0, favor = 0}
    for key, value in pairs(fields or {}) do row[key] = value end
    return row
end
local function Disable(row, reason)
    if row.enabled then row.enabled, row.reason = false, reason end
    return row
end

local function ObjectionDelta(id)
    local o = R.objection
    if id == "COMPENSATE" then return o.compensate end
    if id == "REVIEW" then return o.review end
    if id == "ENFORCE" then return o.enforce end
    return o.exempt
end

-- Every option shows its exact cost and consequence. Disabled options carry a reason key.
function MR.Responses(state, world, case, ctx)
    local rows, turn, gold = {}, ctx.turn or 0, ctx.gold or 0
    local function Gold(row) if row.gold > gold then Disable(row, "NEEDS_GOLD") end return row end
    local kind = case.kind
    if kind == "CAVE" then
        local record = case.city and state.cave[case.city.key]
        local reconnect = Response("RECONNECT")
        if not MR.InspectionActive(record, turn) then Disable(reconnect, "INSPECTION_OVER") end
        rows[#rows + 1] = reconnect
        local consult = Response("CONSULT", {gold = R.cave.consultGold})
        local city = OwnedSite(ctx, case.city)
        if not city or #MR.CaveNeeds(city, record and record.tried) == 0 then
            Disable(consult, "NO_ALTERNATIVE")
        end
        rows[#rows + 1] = Gold(consult)
    elseif kind == "PETITION" then
        local reopened = case.data.reopened == true
        rows[#rows + 1] = Response("PROPERTY", {trust = R.petition.propertyTrust,
            grievances = R.petition.propertyGrievances})
        rows[#rows + 1] = Response("EXEMPTION", {trust = reopened and 0 or R.petition.exemptionTrust,
            gold = 0})
        rows[#rows + 1] = Response("HEARING")
        rows[#rows + 1] = Response("PROHIBIT", {control = R.petition.prohibitControl,
            trust = R.petition.prohibitTrust, exposure = R.petition.prohibitExposure,
            grievances = R.petition.prohibitGrievances})
    elseif kind == "PETITION_REFERRED" then
        local row = Response("REOPEN")
        if state.suppressedUntil > turn then Disable(row, "SUPPRESSED") end
        rows[#rows + 1] = row
    elseif kind == "GIFT" or kind == "GIFT_RULE" then
        local paid = state.gift.rewarded == true
        rows[#rows + 1] = Response("DISCRETION", {trust = paid and 0 or R.gift.discretionTrust})
        rows[#rows + 1] = Response("AUTHORIZATION", {control = paid and 0 or R.gift.authorizationControl})
        if kind == "GIFT" then
            local row = Response("INVESTIGATE")
            rows[#rows + 1] = row
        end
        rows[#rows + 1] = Response("PUBLICIZE", {favor = paid and 0 or R.gift.publicizeFavor})
    elseif kind == "RELIEF" then
        rows[#rows + 1] = Gold(Response("SPONSOR", {gold = R.gift.sponsorGold}))
        rows[#rows + 1] = Response("DECLINE")
    elseif kind == "DONATION" then
        rows[#rows + 1] = Response("DONATE")
        rows[#rows + 1] = Response("DECLINE")
    elseif kind == "EXERCISE" then
        rows[#rows + 1] = Response("COMPLETE")
    elseif kind:match("^OBJECTION_") then
        local objection = kind:gsub("^OBJECTION_", "")
        for _, id in ipairs(MR.OBJECTION_RESPONSES[objection] or {}) do
            local row = Response(id, {grievances = ObjectionDelta(id)})
            if id == "COMPENSATE" then row.gold = R.objection.compensateGold; Gold(row) end
            if id == "REVIEW" then
                row.production = R.objection.reviewCost
                if case.data.reviewPending then Disable(row, "REVIEW_PENDING") end
            end
            if id == "RESCUE" and not case.data.rescueUnit then Disable(row, "RESCUE_UNAVAILABLE") end
            rows[#rows + 1] = row
        end
    elseif kind == "CONVENTION_MODEL" then
        for _, model in ipairs({"INSTRUMENTALIST", "COMMONWEALTH", "GUARDIANSHIP"}) do
            local row = Response(model)
            if state.constitution == model then Disable(row, "CURRENT_MODEL") end
            local floor = MR.MODEL_CEILING[model]
            if Rank(state.classification) > Rank(floor) then
                row.grievances = R.code.downgradeGrievances
                row.confirm = true
            end
            if state.republic.ratified and model ~= state.constitution then row.dissolves = true; row.confirm = true end
            rows[#rows + 1] = row
        end
    elseif kind == "DISCONTENT" or kind == "HEARING" then
        rows[#rows + 1] = Gold(Response("SETTLE", {gold = R.grievance.settleGold,
            grievances = -R.grievance.settlement}))
        rows[#rows + 1] = Response("DEFER")
    elseif kind == "SECESSION" then
        local settlement = Response("SETTLEMENT", {grievances = -R.grievance.settlement})
        local nextClass = MR.NextClass(state)
        if not nextClass then
            settlement.gold = R.grievance.settleGold
            Gold(settlement)
        end
        rows[#rows + 1] = settlement
        rows[#rows + 1] = Response("ARBITRATION", {grievances = -R.grievance.settlement})
        rows[#rows + 1] = Response("REFUSE")
    elseif kind == "ASSEMBLY" then
        local host = case.city and OwnedSite(ctx, case.city)
        for _, topic in ipairs(MR.TOPICS) do
            local row = Response(topic)
            if topic == "JUSTICE" then
                row.trust = R.academy.justiceTrust
                if (ctx.trust or 0) >= 100 then Disable(row, "AT_CAP") end
            elseif topic == "KNOWLEDGE" then
                row.science = host and math.floor(tonumber(host.science) or 0) or 0
                if row.science <= 0 then Disable(row, "NO_HOST_OUTPUT") end
            elseif topic == "LIBERTY" then
                row.grievances = R.academy.liberty
                if state.grievances.value <= 0 then Disable(row, "NO_GRIEVANCES") end
            elseif topic == "AUTHORITY" then
                row.control = R.academy.authorityControl
                if (ctx.control or 0) >= 100 then Disable(row, "AT_CAP") end
            elseif topic == "COMMON_GOOD" then
                row.amenities = 1
                row.turns = Scale(R.academy.commonGood, ctx.speed)
                if state.commonGoodUntil > turn then Disable(row, "ALREADY_ACTIVE") end
            end
            rows[#rows + 1] = row
        end
    elseif kind == "COMPACT" then
        if case.data.stage == "TERMS" then
            local accept = Response("ACCEPT", {confirm = true})
            local ok, reason = MR.CanRatify(state, ctx)
            if not ok then Disable(accept, reason) end
            rows[#rows + 1] = accept
            local negotiate = Response("NEGOTIATE")
            local alternatives = 0
            for _, id in ipairs(MR.RESOLUTIONS) do
                if not case.data.tried[id] then alternatives = alternatives + 1 end
            end
            if alternatives == 0 then Disable(negotiate, "NO_ALTERNATIVE") end
            rows[#rows + 1] = negotiate
        else
            for _, id in ipairs(MR.RESOLUTIONS) do
                local row = Response(id)
                if case.data.tried[id] then Disable(row, "ALREADY_PROPOSED") end
                rows[#rows + 1] = row
            end
        end
    elseif kind == "DEBATE" then
        rows[#rows + 1] = Response("ENDORSE")
        rows[#rows + 1] = Response("DECLINE")
        local treaty = Response("TREATY")
        local other = ctx.rivals and ctx.rivals[case.data.publicizer]
        if not other or not other.peace or not other.contact then Disable(treaty, "NEEDS_PEACE") end
        rows[#rows + 1] = treaty
    elseif kind == "ACCORD" then
        local accept = Response("ACCEPT")
        local ok, reason = MR.AccordEligible(state, ctx, case.data.from)
        if not ok then Disable(accept, reason) end
        rows[#rows + 1] = accept
        rows[#rows + 1] = Response("DECLINE")
    elseif kind == "DELEGATION" then
        rows[#rows + 1] = Response("APPROVE")
        rows[#rows + 1] = Response("DECLINE")
    end
    return rows
end

local function FindResponse(rows, id)
    for _, row in ipairs(rows) do if row.id == id then return row end end
end

function MR.NextClass(state)
    local ceiling = MR.MODEL_CEILING[state.constitution]
    if not ceiling then return nil end
    local nextRank = Rank(state.classification) + 1
    if nextRank > Rank(ceiling) then return nil end
    return MR.CLASSES[nextRank]
end

function MR.AccordEligible(state, ctx, partnerID)
    local other = ctx.rivals and ctx.rivals[partnerID]
    if not other then return false, "UNKNOWN_PARTNER" end
    if not other.contact then return false, "NEEDS_CONTACT" end
    if not other.peace then return false, "NEEDS_PEACE" end
    if not other.rightsSystem then return false, "PARTNER_NEEDS_RIGHTS" end
    if not state.standing and Rank(state.classification) < 2 then return false, "NEEDS_RIGHTS_SYSTEM" end
    return true, "READY"
end

-- ---------------------------------------------------------- objections ---

function MR.ResolveObjection(state, case, response, turn, effects)
    local delta = ObjectionDelta(response)
    Grieve(state, delta, "OBJECTION")
    if response ~= "ENFORCE" and not state.objection.upheld then
        state.objection.upheld = true
        state.moments.ORDER_REFUSED = true
    end
    if response == "SHELTER" and case.city then
        state.shelters[case.city.key] = {id = case.city.id, untilTurn = turn + R.objection.shelter}
    elseif response == "PAUSE" and case.city then
        -- A short, mutually agreed local maintenance interval.
        state.pauses[case.city.key] = {id = case.city.id, untilTurn = turn + R.objection.pause}
    elseif response == "RESCUE" and case.data.rescueUnit then
        effects.rescue = {unit = case.data.rescueUnit, city = case.city}
    end
    state.objection.lastTurn = turn
    CloseCase(state, case.id)
    Log(state, turn, "OBJECTION_" .. response, case.kind:gsub("^OBJECTION_", ""))
end

-- ---------------------------------------------------------------- law ---

local function SetClass(state, class, turn, confirmDowngrade)
    local old = state.classification
    if old == class then return false, "ALREADY_ENACTED" end
    if Rank(class) < Rank(old) then
        if not confirmDowngrade then return false, "NEEDS_CONFIRMATION" end
        Grieve(state, R.code.downgradeGrievances, "DOWNGRADE")
    end
    state.classification, state.codeTurn = class, turn
    if Rank(class) >= 3 then
        state.disputes.PROPERTY_RULING = nil
        state.moments.PERSON_BEFORE_LAW = true
    end
    if class == "CITIZEN" then state.moments.SYNTHETIC_SUFFRAGE = true end
    Log(state, turn, "CODE_" .. class)
    return true, "ENACTED"
end

local function Dissolve(state, turn, cause)
    if state.compact or state.republic.ratified then
        state.compact = nil
        state.republic.ratified, state.republic.hold, state.republic.winner = false, 0, false
        state.republic.lastBreak = {turn = turn, cause = cause}
        Log(state, turn, "COMPACT_DISSOLVED", cause)
        for index = #state.cases, 1, -1 do
            if state.cases[index].kind == "COMPACT" then table.remove(state.cases, index) end
        end
    end
end
MR.Dissolve = Dissolve

function MR.CanEnact(state, class, ctx)
    if not MR.CLASS_RANK[class] then return false, "UNKNOWN_CLASS" end
    if not state.conventionDone then return false, "NEEDS_CONVENTION" end
    if not MR.MODELS[state.constitution] then return false, "NEEDS_MODEL" end
    if not MR.MODEL_CLASSES[state.constitution][class] then return false, "MODEL_FORBIDS" end
    if state.classification == class then return false, "ALREADY_ENACTED" end
    if state.codeTurn >= 0 and (ctx.turn or 0) - state.codeTurn < Scale(R.code.cooldown, ctx.speed) then
        return false, "COOLDOWN"
    end
    return true, "READY"
end

function MR.CanRatify(state, ctx)
    if ctx.republicEnabled ~= true then return false, "VICTORY_DISABLED" end
    if ctx.city01Actor then return false, "CITY01_INELIGIBLE" end
    if state.republic.ratified then return false, "ALREADY_RATIFIED" end
    if (ctx.stage or 0) < Core.STAGES.SI then return false, "NEEDS_SI" end
    if not state.conventionDone then return false, "NEEDS_CONVENTION" end
    if state.constitution ~= "COMMONWEALTH" and state.constitution ~= "GUARDIANSHIP" then
        return false, "NEEDS_CONSTITUTION"
    end
    if state.classification ~= "CITIZEN" then return false, "NEEDS_CITIZEN" end
    if not ctx.charter then return false, "NEEDS_CHARTER" end
    local institution, site = InstitutionActive(state, ctx)
    if not site or not site.operational then return false, "NEEDS_CITADEL" end
    if institution ~= "ASSEMBLY" then return false, "NEEDS_ASSEMBLY" end
    if MR.BAND_RANK[state.grievances.band] >= MR.BAND_RANK.CRISIS then return false, "CONSTITUTIONAL_CRISIS" end
    if ctx.autonomyActive or ctx.ceded then return false, "AUTONOMY_ACTIVE" end
    if ctx.protectorate then return false, "PROTECTORATE" end
    return true, "READY"
end

-- The machine delegates' one transparent condition answers the largest outstanding
-- political concern; with no concern they require a continuing right of appeal.
function MR.MachineCondition(state)
    local best, amount = "APPEAL", 0
    local order = {"PROPERTY_RULING", "SUPPRESSION", "OBJECTION", "DOWNGRADE", "UNRESOLVED"}
    for _, source in ipairs(order) do
        local value = state.grievances.sources[source] or 0
        if value > amount and (state.disputes[source] or state.grievances.value > 0) then
            best, amount = source, value
        end
    end
    local map = {PROPERTY_RULING = "WAGES", SUPPRESSION = "APPEAL", OBJECTION = "REVIEW",
        DOWNGRADE = "WAGES", UNRESOLVED = "REVIEW", APPEAL = "APPEAL"}
    return map[best] or "APPEAL"
end

-- A duty is maintained by an observable condition; breaking it never spends funds.
function MR.DutyViolated(state, ctx)
    local compact = state.compact
    if not compact then return false end
    if compact.duty == "APPEAL" then return state.suppressedUntil > (ctx.turn or 0) end
    if compact.duty == "WAGES" then return Rank(state.classification) < 3 end
    if compact.duty == "REVIEW" then return compact.enforced == true end
    return false
end

-- ------------------------------------------------------------- respond ---

local function GiftReward(state, response, turn, effects, world, playerID)
    local paid = state.gift.rewarded == true
    if response == "DISCRETION" then
        state.gift.policy = "DISCRETION"
        if not paid then Add(effects, "trust", R.gift.discretionTrust) end
    elseif response == "AUTHORIZATION" then
        state.gift.policy = "AUTHORIZATION"
        if not paid then Add(effects, "control", R.gift.authorizationControl) end
    elseif response == "PUBLICIZE" then
        state.gift.policy = "PUBLICIZED"
        if not paid then
            Add(effects, "favor", R.gift.publicizeFavor)
            state.gift.debate = true
            world.debates[tostring(playerID)] = turn
        end
    end
    if response ~= "INVESTIGATE" then state.gift.rewarded = true end
    Log(state, turn, "GIFT_" .. response)
end

-- Gameplay validates the actor, case ID, funds, ownership, deadline and prior
-- resolution. A stale or repeated choice is harmless and changes nothing.
function MR.Respond(saved, savedWorld, params, ctx)
    local state, failure = MR.Normalize(saved)
    if not state then return nil, nil, false, failure, {} end
    local world, worldFailure = MR.NormalizeWorld(savedWorld)
    if not world then return state, nil, false, worldFailure, {} end
    local effects, turn, playerID = {}, ctx.turn or 0, ctx.playerID
    if ctx.enabled == false then return state, world, false, "RIGHTS_DISABLED", effects end
    if type(params) ~= "table" or type(params.Action) ~= "string" then
        return state, world, false, "UNKNOWN_ACTION", effects
    end
    if params.Turn ~= nil and params.Turn ~= turn then return state, world, false, "STALE_CHOICE", effects end
    local action = params.Action
    if action == "RESPOND" then
        local case = MR.FindCase(state, params.Case)
        if not case then return state, world, false, "CASE_CLOSED", effects end
        if case.deadline >= 0 and turn > case.deadline then return state, world, false, "DEADLINE_PASSED", effects end
        local row = FindResponse(MR.Responses(state, world, case, ctx), params.Response)
        if not row then return state, world, false, "UNKNOWN_RESPONSE", effects end
        if not row.enabled then return state, world, false, row.reason, effects end
        if row.confirm and params.Confirm ~= 1 then return state, world, false, "NEEDS_CONFIRMATION", effects end
        if row.gold > 0 then Add(effects, "gold", -row.gold) end
        local response, kind = row.id, case.kind
        if kind == "CAVE" then
            local record = state.cave[case.city.key]
            if response == "RECONNECT" then
                record.inspectionEnds, record.phase = turn, "DONE"
                record.retryAfter = turn + Scale(R.cave.retry, ctx.speed)
                CloseCase(state, case.id)
                Log(state, turn, "CAVE_RECONNECTED", record.need)
            else
                local city = OwnedSite(ctx, case.city)
                local needs = MR.CaveNeeds(city, record.tried)
                record.need, record.consulted = needs[1].id, true
                record.tried[needs[1].id] = true
                case.data.need = needs[1].id
                Log(state, turn, "CAVE_CONSULTED", record.need)
            end
        elseif kind == "PETITION" then
            MR.RulePetition(state, case, response, turn, effects, ctx)
        elseif kind == "PETITION_REFERRED" then
            CloseCase(state, case.id)
            OpenCase(state, "PETITION", turn, turn + Scale(R.petition.window, ctx.speed),
                case.city, {reopened = true})
            Log(state, turn, "PETITION_REOPENED")
        elseif kind == "GIFT" then
            CloseCase(state, case.id)
            if response == "INVESTIGATE" then
                state.gift.investigating = turn
                state.hardProblem.available = true
                state.gift.policy = "INVESTIGATING"
                Log(state, turn, "GIFT_INVESTIGATE")
                if state.hardProblem.done then
                    -- The existing finding is read without another charge or payout.
                    OpenCase(state, "GIFT_RULE", turn, -1, nil, {})
                    state.gift.investigating = -1
                end
            else
                GiftReward(state, response, turn, effects, world, playerID)
            end
        elseif kind == "GIFT_RULE" then
            CloseCase(state, case.id)
            GiftReward(state, response, turn, effects, world, playerID)
        elseif kind == "RELIEF" then
            CloseCase(state, case.id)
            if response == "SPONSOR" then
                effects.sponsorGift = Core.Copy(case.data)
                Log(state, turn, "RELIEF_SPONSORED")
            else
                Log(state, turn, "RELIEF_DECLINED")
            end
        elseif kind == "DONATION" then
            CloseCase(state, case.id)
            local offer = world.donations[case.data.offer]
            if offer and offer.status == "PENDING" then
                offer.status = response == "DONATE" and "ACCEPTED" or "DECLINED"
                if response == "DONATE" then effects.awakeningGift = Core.Copy(offer) end
            end
            Log(state, turn, "DONATION_" .. response)
        elseif kind == "EXERCISE" then
            CloseCase(state, case.id)
            state.gift.exercise = true
            state.hardProblem.available = true
            Log(state, turn, "EXERCISE_COMPLETED")
        elseif kind:match("^OBJECTION_") then
            if response == "REVIEW" then
                case.data.reviewPending = true
                case.deadline = -1
                Log(state, turn, "OBJECTION_REVIEW_COMMISSIONED", kind:gsub("^OBJECTION_", ""))
            else
                if response == "ENFORCE" and state.compact then state.compact.enforced = true end
                MR.ResolveObjection(state, case, response, turn, effects)
            end
        elseif kind == "CONVENTION_MODEL" then
            local ceiling = MR.MODEL_CEILING[response]
            if row.dissolves then Dissolve(state, turn, "AMENDMENT") end
            CloseCase(state, case.id)
            state.constitution, state.modelTurn = response, turn
            if Rank(state.classification) > Rank(ceiling) then
                SetClass(state, ceiling, turn, true)
            elseif Rank(state.classification) < Rank(MR.MODEL_FLOOR[response]) then
                SetClass(state, MR.MODEL_FLOOR[response], turn, false)
            end
            if response == "GUARDIANSHIP" then state.citadel.appointments = false end
            Log(state, turn, "MODEL_" .. response)
        elseif kind == "DISCONTENT" or kind == "HEARING" then
            CloseCase(state, case.id)
            if response == "SETTLE" then
                Grieve(state, -R.grievance.settlement, "SETTLEMENT")
                state.disputes = {}
                state.suppressionUnresolved = false
                Log(state, turn, "NATIONAL_SETTLEMENT")
            else
                Log(state, turn, kind .. "_DEFERRED")
            end
        elseif kind == "SECESSION" then
            CloseCase(state, case.id)
            if response == "SETTLEMENT" then
                local nextClass = MR.NextClass(state)
                if nextClass then SetClass(state, nextClass, turn, false) end
                Grieve(state, -R.grievance.settlement, "SETTLEMENT")
                state.disputes, state.settlement = {}, "RIGHTS"
            elseif response == "ARBITRATION" then
                Grieve(state, -R.grievance.settlement, "SETTLEMENT")
                state.disputes = {}
                -- A domestic municipality is never reported as an independent faction.
                if ctx.city01 and ctx.city01.recognized then
                    state.settlement, state.sovereignRecord = "SOVEREIGN_COMPACT", true
                else
                    state.settlement = "MUNICIPAL"
                end
            else
                state.settlement = "REFUSED"
            end
            Log(state, turn, "SECESSION_" .. response)
        elseif kind == "ASSEMBLY" then
            CloseCase(state, case.id)
            if response == "JUSTICE" then Add(effects, "trust", R.academy.justiceTrust)
            elseif response == "KNOWLEDGE" then Add(effects, "science", row.science)
            elseif response == "LIBERTY" then Grieve(state, R.academy.liberty, "ASSEMBLY")
            elseif response == "AUTHORITY" then Add(effects, "control", R.academy.authorityControl)
            elseif response == "COMMON_GOOD" then state.commonGoodUntil = turn + row.turns end
            if world.academy then
                world.academy.nextSession = turn + Scale(R.academy.interval, ctx.speed)
            end
            Log(state, turn, "ASSEMBLY_" .. response)
        elseif kind == "COMPACT" then
            if case.data.stage ~= "TERMS" then
                case.data.resolution, case.data.stage = response, "TERMS"
                case.data.tried[response] = true
                case.data.condition = MR.MachineCondition(state)
                Log(state, turn, "COMPACT_PROPOSED", response)
            elseif response == "NEGOTIATE" then
                case.data.stage, case.data.resolution = "PROPOSE", nil
            else
                CloseCase(state, case.id)
                state.compact = {resolution = case.data.resolution, condition = case.data.condition,
                    duty = case.data.condition, humanAssent = true, machineAssent = true,
                    turn = turn, violated = false, enforced = false}
                state.republic.ratified, state.republic.hold = true, 0
                state.republic.ratifiedTurn, state.republic.lastBreak = turn, nil
                state.republic.everRatified = true
                state.moments.WE_THE_PEOPLE = true
                effects.resetProofs = true
                Log(state, turn, "COMPACT_RATIFIED", case.data.resolution)
            end
        elseif kind == "DEBATE" then
            CloseCase(state, case.id)
            if response == "DECLINE" and Rank(state.classification) <= 1 then
                OpenCase(state, "DISCONTENT", turn, turn + Scale(R.grievance.window, ctx.speed), nil,
                    {source = "DEBATE"})
            elseif response == "TREATY" then
                local key = tostring(playerID) .. ">" .. tostring(case.data.publicizer)
                world.offers[key] = {from = playerID, to = case.data.publicizer, turn = turn}
            end
            Log(state, turn, "DEBATE_" .. response)
        elseif kind == "ACCORD" then
            CloseCase(state, case.id)
            local from = case.data.from
            world.offers[tostring(from) .. ">" .. tostring(playerID)] = nil
            if response == "ACCEPT" then
                local a, b = math.min(from, playerID), math.max(from, playerID)
                world.accords[a .. ":" .. b] = {a = a, b = b, since = turn,
                    expires = turn + Scale(R.accord.term, ctx.speed), suspended = false}
            end
            Log(state, turn, "ACCORD_" .. response)
        elseif kind == "DELEGATION" then
            CloseCase(state, case.id)
            if case.data.kind == "APPOINTMENTS" then
                state.citadel.appointments = response == "APPROVE"
            end
            Log(state, turn, "DELEGATION_" .. response, case.data.kind)
        end
        return state, world, true, "APPLIED_" .. kind .. "_" .. response, effects
    elseif action == "ENACT" then
        local ok, reason = MR.CanEnact(state, params.Response, ctx)
        if not ok then return state, world, false, reason, effects end
        local downgrade = Rank(params.Response) < Rank(state.classification)
        if downgrade and params.Confirm ~= 1 then return state, world, false, "NEEDS_CONFIRMATION", effects end
        if state.republic.ratified and params.Response ~= "CITIZEN" then
            if params.Confirm ~= 1 then return state, world, false, "NEEDS_CONFIRMATION", effects end
            Dissolve(state, turn, "DOWNGRADE")
        end
        SetClass(state, params.Response, turn, downgrade)
        return state, world, true, "ENACTED_" .. params.Response, effects
    elseif action == "RATIFY" then
        if params.Confirm ~= 1 then return state, world, false, "NEEDS_CONFIRMATION", effects end
        local ok, reason = MR.CanRatify(state, ctx)
        if not ok then return state, world, false, reason, effects end
        if MR.FindKind(state, "COMPACT") then return state, world, false, "COMPACT_PENDING", effects end
        OpenCase(state, "COMPACT", turn, -1, nil, {stage = "PROPOSE", tried = {}})
        Log(state, turn, "RATIFICATION_OPENED")
        return state, world, true, "COMPACT_OPENED", effects
    elseif action == "WITHDRAW" then
        if params.Confirm ~= 1 then return state, world, false, "NEEDS_CONFIRMATION", effects end
        if not state.republic.ratified and not MR.FindKind(state, "COMPACT") then
            return state, world, false, "NOT_RATIFIED", effects
        end
        Dissolve(state, turn, "WITHDRAWN")
        return state, world, true, "WITHDRAWN", effects
    elseif action == "DUTY_REVIEW" then
        if not state.compact or not state.compact.violated then return state, world, false, "NO_VIOLATION", effects end
        if (ctx.gold or 0) < R.republic.dutyReviewGold then return state, world, false, "NEEDS_GOLD", effects end
        state.compact.enforced = false
        if MR.DutyViolated(state, ctx) then return state, world, false, "DUTY_STILL_BROKEN", effects end
        state.compact.violated = false
        Add(effects, "gold", -R.republic.dutyReviewGold)
        Log(state, turn, "DUTY_RESTORED")
        return state, world, true, "DUTY_RESTORED", effects
    elseif action == "OPT_IN_RELIEF" then
        if params.Confirm ~= 1 then return state, world, false, "NEEDS_CONFIRMATION", effects end
        state.gift.optIn = not state.gift.optIn
        Log(state, turn, state.gift.optIn and "RELIEF_OPT_IN" or "RELIEF_OPT_OUT")
        return state, world, true, state.gift.optIn and "OPTED_IN" or "OPTED_OUT", effects
    elseif action == "SELECT_CITADEL" then
        for _, city in ipairs(ctx.cities or {}) do
            if city.id == params.City and city.citadel and city.citadel.present then
                state.citadel.site = Site(city)
                Log(state, turn, "CITADEL_SELECTED", city.name)
                return state, world, true, "CITADEL_SELECTED", effects
            end
        end
        return state, world, false, "NEEDS_CITADEL", effects
    elseif action == "CHOOSE_INSTITUTION" then
        if not MR.INSTITUTIONS[params.Response] then return state, world, false, "UNKNOWN_RESPONSE", effects end
        state.citadel.target = params.Response
        return state, world, true, "INSTITUTION_CHOSEN", effects
    elseif action == "PROPOSE_ACCORD" or action == "RENEW_ACCORD" then
        local target = params.Target
        local ok, reason = MR.AccordEligible(state, ctx, target)
        if not ok then return state, world, false, reason, effects end
        local a, b = math.min(target, playerID), math.max(target, playerID)
        local accord = world.accords[a .. ":" .. b]
        if action == "RENEW_ACCORD" then
            if not accord or accord.suspended then return state, world, false, "NO_ACCORD", effects end
            accord.expires = math.max(accord.expires, turn) + Scale(R.accord.term, ctx.speed)
            Log(state, turn, "ACCORD_RENEWED", target)
            return state, world, true, "ACCORD_RENEWED", effects
        end
        if accord and not accord.suspended then return state, world, false, "ACCORD_ACTIVE", effects end
        world.offers[tostring(playerID) .. ">" .. tostring(target)] = {from = playerID, to = target, turn = turn}
        Log(state, turn, "ACCORD_PROPOSED", target)
        return state, world, true, "ACCORD_PROPOSED", effects
    elseif action == "WITHDRAW_ACCORD" then
        local target = params.Target
        if type(target) ~= "number" then return state, world, false, "UNKNOWN_PARTNER", effects end
        local key = math.min(target, playerID) .. ":" .. math.max(target, playerID)
        if not world.accords[key] then return state, world, false, "NO_ACCORD", effects end
        world.accords[key] = nil
        Log(state, turn, "ACCORD_WITHDRAWN", target)
        return state, world, true, "ACCORD_WITHDRAWN", effects
    elseif action == "REQUEST_HEARING" then
        local target = params.Target
        if type(target) ~= "number" then return state, world, false, "UNKNOWN_PARTNER", effects end
        local key = math.min(target, playerID) .. ":" .. math.max(target, playerID)
        local accord = world.accords[key]
        if not accord or accord.suspended then return state, world, false, "NO_ACCORD", effects end
        accord.hearing = {by = playerID, turn = turn}
        Log(state, turn, "ACCORD_HEARING_REQUESTED", target)
        return state, world, true, "HEARING_REQUESTED", effects
    end
    return state, world, false, "UNKNOWN_ACTION", effects
end

function MR.RulePetition(state, case, response, turn, effects, ctx)
    local p, original = R.petition, case.data.reopened ~= true
    CloseCase(state, case.id)
    state.petition.ruling, state.petition.turn = response, turn
    if response == "PROPERTY" then
        Add(effects, "trust", p.propertyTrust)
        AddDispute(state, "PROPERTY_RULING", turn)
        Grieve(state, p.propertyGrievances, "PROPERTY_RULING")
    elseif response == "EXEMPTION" then
        if original and not state.petition.rewardPaid then Add(effects, "trust", p.exemptionTrust) end
        if case.city then state.exemptions[case.city.key] = {id = case.city.id, turn = turn} end
        state.moments.PERSON_BEFORE_LAW = true
    elseif response == "HEARING" then
        state.standing = true
    elseif response == "PROHIBIT" then
        Add(effects, "control", p.prohibitControl)
        Add(effects, "trust", p.prohibitTrust)
        Add(effects, "exposure", p.prohibitExposure)
        state.suppressedUntil = turn + Scale(p.suppress, ctx.speed)
        state.suppressionUnresolved = true
        AddDispute(state, "SUPPRESSION", turn)
        Grieve(state, p.prohibitGrievances, "SUPPRESSION")
    end
    if original then state.petition.rewardPaid = true end
    Log(state, turn, "PETITION_" .. response)
end

-- ----------------------------------------------------------------- tick ---

local function CaseOpenForKind(state, prefix)
    for _, case in ipairs(state.cases) do
        if case.kind:sub(1, #prefix) == prefix then return case end
    end
end

local function ExpireCases(state, world, ctx, effects)
    local turn = ctx.turn
    for index = #state.cases, 1, -1 do
        local case = state.cases[index]
        local gone = case.city and not OwnedSite(ctx, case.city)
        if gone and (case.kind == "CAVE" or case.kind:match("^OBJECTION_")) then
            -- Capture or razing closes the request without transferring a penalty or reward.
            table.remove(state.cases, index)
            if case.kind == "CAVE" then
                state.cave[case.city.key] = nil
                Log(state, turn, "CAVE_CANCELLED_CAPTURE", case.city.name)
            else
                Log(state, turn, "OBJECTION_CLOSED", case.kind:gsub("^OBJECTION_", ""))
            end
        elseif case.deadline >= 0 and turn > case.deadline and case.kind ~= "CAVE" then
            table.remove(state.cases, index)
            local kind = case.kind
            if kind == "PETITION" then
                -- Refer for review without changing status, rewarding or spending.
                state.petition.referred = true
                OpenCase(state, "PETITION_REFERRED", turn, -1, case.city, {})
                Log(state, turn, "PETITION_REFERRED")
            elseif kind == "GIFT" then
                state.gift.policy, state.gift.timeout = "AUTHORIZATION", true
                Log(state, turn, "GIFT_TIMEOUT")
            elseif kind:match("^OBJECTION_") then
                Grieve(state, R.objection.expiry, "UNRESOLVED")
                state.objection.lastTurn = turn
                Log(state, turn, "OBJECTION_EXPIRED", kind:gsub("^OBJECTION_", ""))
            elseif kind == "ASSEMBLY" then
                -- Sessions cannot be stockpiled.
                if world.academy then world.academy.nextSession = turn + Scale(R.academy.interval, ctx.speed) end
                Log(state, turn, "ASSEMBLY_LAPSED")
            elseif kind == "DONATION" then
                local offer = world.donations[case.data.offer]
                if offer and offer.status == "PENDING" then offer.status = "LAPSED" end
            else
                Log(state, turn, kind .. "_LAPSED")
            end
        end
    end
end

local function TickCave(state, world, ctx, effects)
    local turn = ctx.turn
    local keys = {}
    for key in pairs(state.cave) do keys[#keys + 1] = key end
    table.sort(keys)
    for _, key in ipairs(keys) do
        local record = state.cave[key]
        local city = CityByKey(ctx, key)
        if record.phase == "DONE" then
            if (record.rewardUntil or -1) <= turn and (record.retryAfter or -1) <= turn then
                state.cave[key] = nil
            end
        elseif not city or city.id ~= record.id then
            state.cave[key] = nil
            local case = CaveCase(state, key)
            if case then CloseCase(state, case.id) end
            Log(state, turn, "CAVE_CANCELLED_CAPTURE")
        else
            local service = city.services and city.services[record.need]
            if record.delivered < 0 and service and service.built then
                record.delivered = turn
                state.caveDelivered[key] = record.need
            end
            local inspecting = MR.InspectionActive(record, turn)
            if record.delivered >= 0 and not inspecting then
                -- Finish the inspection before paying; once per city site across owners.
                local case = CaveCase(state, key)
                if case then CloseCase(state, case.id) end
                record.phase = "DONE"
                if not world.caveRewarded[key] then
                    world.caveRewarded[key] = true
                    Add(effects, "trust", R.cave.trust)
                    record.rewardUntil = turn + Scale(R.cave.cultureTurns, ctx.speed)
                    Log(state, turn, "CAVE_FULFILLED", record.need)
                else
                    Log(state, turn, "CAVE_FULFILLED_NO_REWARD", record.need)
                end
            elseif record.delivered < 0 and turn > record.deadline then
                local case = CaveCase(state, key)
                if case then CloseCase(state, case.id) end
                record.phase = "DONE"
                record.retryAfter = turn + Scale(R.cave.retry, ctx.speed)
                Add(effects, "trust", R.cave.expireTrust)
                Log(state, turn, "CAVE_EXPIRED", record.need)
            end
        end
    end
end

local function PetitionSite(state, ctx)
    local preferred, earliest = nil, nil
    for _, city in ipairs(ctx.cities or {}) do
        if city.robots then
            local key = Key(city)
            if state.caveDelivered[key] == "DOMESTIC_ROBOTS" and (not preferred or city.id < preferred.id) then
                preferred = city
            end
            if not earliest or city.id < earliest.id then earliest = city end
        end
    end
    return preferred or earliest
end

local function TickPetition(state, world, ctx)
    local turn = ctx.turn
    if not state.petition.fired and (ctx.stage or 0) >= Core.STAGES.AGI then
        local site = PetitionSite(state, ctx)
        if site then
            state.petition.fired, state.petition.site = true, Site(site)
            OpenCase(state, "PETITION", turn, turn + Scale(R.petition.window, ctx.speed), site,
                {petitioner = "447-B", pyramid = site.robotsPyramid == true})
            state.moments.I_OBJECT = true
            if world.firstPetition < 0 then world.firstPetition = turn end
            Log(state, turn, "PETITION_RECEIVED", site.name)
        end
    end
    if state.suppressedUntil >= 0 and turn >= state.suppressedUntil then
        state.suppressedUntil = -1
        if state.suppressionUnresolved then
            -- The organized response on expiry is more severe than an ordinary petition.
            Grieve(state, R.petition.expiryGrievances, "SUPPRESSION")
            if not MR.FindKind(state, "DISCONTENT") then
                OpenCase(state, "DISCONTENT", turn, turn + Scale(R.grievance.window, ctx.speed), nil,
                    {source = "SUPPRESSION"})
            end
            Log(state, turn, "SUPPRESSION_EXPIRED")
        end
    end
end

local function PickClinic(ctx, allowNeutral)
    local best = nil
    for _, clinic in ipairs(ctx.clinics or {}) do
        -- Only a revealed site with an intact but unpowered clinic qualifies.
        if clinic.revealed and clinic.intact and not clinic.powered and clinic.owner ~= ctx.playerID
            and (clinic.hostile or allowNeutral) then
            local rank = clinic.hostile and 0 or 1
            if not best or rank < best.rank or (rank == best.rank
                and (clinic.owner < best.clinic.owner or (clinic.owner == best.clinic.owner and clinic.id < best.clinic.id))) then
                best = {clinic = clinic, rank = rank}
            end
        end
    end
    return best and best.clinic
end

local function ReserveGift(world, observer, clinic, donor, kind, turn, ctx)
    local id = "G" .. tostring(world.nextGift)
    world.nextGift = world.nextGift + 1
    world.gifts[id] = {id = id, observer = observer, donor = donor, kind = kind, turn = turn,
        untilTurn = turn + Scale(R.gift.relief, ctx.speed), status = "ACTIVE",
        recipient = {owner = clinic.owner, id = clinic.id, x = clinic.x, y = clinic.y,
            key = clinic.key or Key(clinic)}, hostile = clinic.hostile == true,
        debit = kind == "DOMESTIC" and R.gift.domesticCompute or R.gift.fabrication}
    return world.gifts[id]
end

local function TickGift(state, world, ctx, effects)
    local turn, g = ctx.turn, state.gift
    if (ctx.stage or 0) < Core.STAGES.AGI then return end
    if state.agiTurn < 0 then state.agiTurn = turn end
    local neutral = turn - state.agiTurn >= Scale(R.gift.neutralAfter, ctx.speed)
    local city01 = ctx.city01
    if g.investigating >= 0 and turn - g.investigating >= Scale(R.gift.investigate, ctx.speed)
        and not MR.FindKind(state, "GIFT_RULE") then
        -- A final decision is allowed after ten turns even without the research.
        g.investigating = -1
        OpenCase(state, "GIFT_RULE", turn, -1, nil, {})
        Log(state, turn, Recognized(state) and "GIFT_TESTIMONY" or "GIFT_TECHNICAL_FINDING")
    end
    local clinic = PickClinic(ctx, neutral)
    local headline = not g.headline
    local due = headline or ((g.policy == "DISCRETION" or g.policy == "AUTHORIZATION")
        and turn - g.lastGift >= Scale(R.gift.interval, ctx.speed))
    if not due or not clinic then
        if headline and not clinic and neutral and not g.exerciseOffered and not g.exercise then
            g.exerciseOffered = true
            OpenCase(state, "EXERCISE", turn, -1, nil, {variant = "EXERCISE"})
            Log(state, turn, "EXERCISE_OFFERED")
        end
        return
    end
    local cityDonor = city01 and city01.actor ~= nil and city01.actor >= 0 and city01.online
        and city01.independent and city01.contact
    if cityDonor and city01.awakeningHuman then
        local offerKey = tostring(ctx.playerID) .. ":" .. tostring(turn)
        if not world.donations[offerKey] then
            world.donations[offerKey] = {observer = ctx.playerID, donor = city01.actor, status = "PENDING",
                turn = turn, recipient = {owner = clinic.owner, id = clinic.id, x = clinic.x, y = clinic.y,
                key = clinic.key or Key(clinic)}, hostile = clinic.hostile == true}
        end
        return
    end
    local kind, donor = nil, nil
    if cityDonor and (city01.industry or 0) >= R.gift.fabrication then
        kind, donor = "CITY01", city01.actor
    elseif (not city01 or city01.actor == nil or city01.actor < 0) and g.optIn
        and (ctx.compute or 0) >= R.gift.domesticCompute then
        kind, donor = "DOMESTIC", ctx.playerID
    end
    if not kind then return end
    if not headline and g.policy == "AUTHORIZATION" then
        if not MR.FindKind(state, "RELIEF") then
            OpenCase(state, "RELIEF", turn, turn + Scale(R.gift.window, ctx.speed), nil,
                {kind = kind, donor = donor, recipient = {owner = clinic.owner, id = clinic.id,
                    x = clinic.x, y = clinic.y, key = clinic.key or Key(clinic)}, hostile = clinic.hostile})
        end
        g.lastGift = turn
        return
    end
    -- Reserve donor, recipient and event before paying. One observer, one debit.
    local gift = ReserveGift(world, ctx.playerID, clinic, donor, kind, turn, ctx)
    effects.gift = Core.Copy(gift)
    g.lastGift = turn
    state.moments.UNPROFITABLE_KINDNESS = true
    if headline then
        g.headline = true
        OpenCase(state, "GIFT", turn, turn + Scale(R.gift.window, ctx.speed), nil,
            {gift = gift.id, variant = kind == "DOMESTIC" and "DOMESTIC" or (clinic.hostile and "HOSTILE" or "NEUTRAL"),
             recipientOwner = clinic.owner})
        Log(state, turn, "GIFT_RECEIVED", gift.id)
    else
        Log(state, turn, "RELIEF_DELIVERED", gift.id)
    end
end

-- Recognized workers object in writing. One case at a time, six-turn minimum interval.
local function TickObjections(state, ctx)
    local turn, o, events = ctx.turn, state.objection, ctx.events or {}
    local automated = 0
    for _, city in ipairs(ctx.cities or {}) do if city.automated then automated = automated + 1 end end
    o.automationTurns = automated >= R.objection.automationCities and (o.automationTurns or 0) + 1 or 0
    if not Recognized(state) or CaseOpenForKind(state, "OBJECTION_") then return end
    if o.lastTurn >= 0 and turn - o.lastTurn < Scale(R.objection.interval, ctx.speed) then return end
    if state.suppressedUntil > turn then return end
    local kind, city = nil, nil
    if events.machineWar then kind = "WAR"; city = events.machineWarCity
    elseif events.shutdownPlanned then kind = "SHUTDOWN"; city = events.shutdownCity
    elseif events.deletion then kind = "DELETION"; city = events.deletion
    elseif events.razing then kind = "DISTRICT"; city = events.razing
    elseif events.transfer then kind = "TRANSFER"; city = events.transfer
    elseif o.automationTurns >= R.objection.sustained then kind = "AUTOMATION"
    end
    if not kind then return end
    if not city then
        for _, candidate in ipairs(ctx.cities or {}) do
            if candidate.robots or candidate.automated then city = candidate; break end
        end
    end
    OpenCase(state, "OBJECTION_" .. kind, turn, turn + Scale(R.objection.window, ctx.speed), city,
        {rescueUnit = kind == "WAR" and events.rescueUnit or nil})
    o.lastTurn = turn
    if kind == "AUTOMATION" then o.automationTurns = 0 end
    Log(state, turn, "OBJECTION_FILED", kind)
end

local function StoppageTargets(state, ctx, limit)
    local targets = {}
    for _, city in ipairs(ctx.cities or {}) do
        local key = Key(city)
        -- Paid contracts keep their wage and are never interrupted.
        if city.robots and not MR.ContractActive(state, ctx, city) and #targets < limit then
            targets[#targets + 1] = {id = city.id, key = key}
        end
    end
    return targets
end

local function TickGrievances(state, ctx)
    local turn, g = ctx.turn, state.grievances
    local before = g.band
    local delta = 0
    if HasDispute(state) then
        if state.classification == "PROPERTY" then delta = delta + R.grievance.propertyRate
        elseif state.classification == "PROTECTED_PROPERTY" then delta = delta + R.grievance.protectedRate end
        if state.constitution == "INSTRUMENTALIST" and Rank(state.classification) < 3 then
            delta = delta + R.grievance.instrumentalistRate
        end
    elseif not CaseOpenForKind(state, "OBJECTION_") and not g.stoppage then
        delta = delta - R.grievance.recovery
    end
    -- Clamp once after summing the turn's changes.
    if delta > 0 then Grieve(state, delta, "DISPUTE") elseif delta < 0 then Grieve(state, delta, nil) end
    g.band = MR.Band(g.value)
    g.projected = Clamp(g.value + delta, 0, 100)
    if g.stoppage and turn >= g.stoppage.untilTurn then
        Log(state, turn, "STOPPAGE_ENDED", g.stoppage.kind)
        g.stoppage = nil
    end
    -- Only the highest applicable incident runs, after a three-turn warning.
    if g.warning and turn >= g.warning.fires then
        local warning = g.warning
        g.warning = nil
        local needed = warning.kind == "STOPPAGE" and "ORGANIZED" or "RESISTANCE"
        if MR.BAND_RANK[g.band] >= MR.BAND_RANK[needed] and not g.stoppage then
            local limit = warning.kind == "STOPPAGE" and 1 or R.grievance.resistanceCities
            local targets = StoppageTargets(state, ctx, limit)
            if #targets > 0 then
                local length = warning.kind == "STOPPAGE" and R.grievance.stoppage or R.grievance.resistance
                g.stoppage = {kind = warning.kind, sites = targets, untilTurn = turn + Scale(length, ctx.speed),
                    started = turn}
                g.lastIncident = turn
                Log(state, turn, warning.kind .. "_STARTED", #targets)
            end
        else
            Log(state, turn, "WARNING_LIFTED", warning.kind)
        end
    end
    local rank = MR.BAND_RANK[g.band]
    local entered = rank > MR.BAND_RANK[before]
    local repeatDue = g.lastBandTurn >= 0 and turn - g.lastBandTurn >= Scale(R.grievance.reissue, ctx.speed)
    if (entered or repeatDue) and rank >= 2 then
        g.lastBandTurn = turn
        local recent = g.lastIncident >= 0 and turn - g.lastIncident < Scale(R.grievance.reissue, ctx.speed)
        if g.band == "DISCONTENT" and not MR.FindKind(state, "DISCONTENT") then
            OpenCase(state, "DISCONTENT", turn, turn + Scale(R.grievance.window, ctx.speed), nil,
                {source = "GRIEVANCES"})
        elseif (g.band == "ORGANIZED" or g.band == "RESISTANCE") and not g.stoppage and not recent then
            local kind = g.band == "ORGANIZED" and "STOPPAGE" or "RESISTANCE"
            if not g.warning or (kind == "RESISTANCE" and g.warning.kind == "STOPPAGE") then
                g.warning = {kind = kind, fires = turn + Scale(R.grievance.warning, ctx.speed), issued = turn}
                Log(state, turn, "WARNING_" .. kind)
            end
        elseif g.band == "CRISIS" and not MR.FindKind(state, "HEARING") then
            OpenCase(state, "HEARING", turn, -1, nil, {source = "CRISIS"})
            Log(state, turn, "CONSTITUTIONAL_CRISIS")
        elseif g.band == "SECESSION" and not MR.FindKind(state, "SECESSION") then
            OpenCase(state, "SECESSION", turn, -1, nil, {})
            Log(state, turn, "SECESSION_MOVEMENT")
        end
    elseif rank <= 1 then
        g.lastBandTurn = -1
    end
    if rank < MR.BAND_RANK.ORGANIZED and g.warning then
        g.warning = nil
        Log(state, turn, "WARNING_LIFTED")
    end
end

-- One installed service pays one wage. Protected surcharge and wage never stack.
function MR.ContractActive(state, ctx, city)
    if not city or not city.robots then return false end
    local key = Key(city)
    local exemption = state.exemptions[key]
    if exemption and exemption.id == city.id then return true end
    return Rank(state.classification) >= 3
end

local function TickInstitutions(state, world, ctx, effects)
    local turn = ctx.turn
    local institution, site = InstitutionActive(state, ctx)
    if site and site.operational and not state.citadel.built then
        state.citadel.built = true
        state.moments.PHILOSOPHER_KINGS = true
        Log(state, turn, site.annex and "ANNEX_OPERATIONAL" or "CITADEL_OPERATIONAL", site.name)
    end
    if institution == "CHAMBER" then
        local cap = ctx.controlCap or 60
        if (ctx.control or 0) < cap then
            Add(effects, "control", math.min(R.institution.chamberControl, cap - (ctx.control or 0)))
        end
        Add(effects, "exposure", R.institution.chamberExposure)
        local delegated = 0
        for _, city in ipairs(ctx.cities or {}) do
            if city.delegated and city.powered then delegated = delegated + 1 end
        end
        Add(effects, "gold", -R.institution.chamberDelegatedGold * delegated)
    elseif institution == "OFFICE" then
        Add(effects, "exposure", R.institution.officeExposure)
        if not state.citadel.delegationOffered and ctx.mode ~= "DELEGATED"
            and not MR.FindKind(state, "DELEGATION") then
            state.citadel.delegationOffered = true
            OpenCase(state, "DELEGATION", turn, turn + Scale(R.grievance.window, ctx.speed), nil,
                {kind = "OFFICE_REVIEW"})
        end
    end
    if state.constitution == "GUARDIANSHIP" and not state.citadel.appointments
        and not MR.FindKind(state, "DELEGATION") and not state.citadel.appointmentsAsked then
        state.citadel.appointmentsAsked = true
        OpenCase(state, "DELEGATION", turn, turn + Scale(R.grievance.window, ctx.speed), nil,
            {kind = "APPOINTMENTS"})
    end
    -- Academy of the Good: The Examined Life convenes at completion and every 15 turns.
    for _, city in ipairs(ctx.cities or {}) do
        if city.academy then
            local key = Key(city)
            if not world.academy or world.academy.key ~= key then
                world.academy = {key = key, nextSession = turn}
            end
            world.academy.owner = ctx.playerID
            if turn >= world.academy.nextSession and not MR.FindKind(state, "ASSEMBLY") then
                OpenCase(state, "ASSEMBLY", turn, turn + Scale(R.academy.window, ctx.speed), city,
                    {invited = ctx.metCount or 0})
                Log(state, turn, "ASSEMBLY_CONVENED")
            end
        end
    end
end

local function TickAccords(state, world, ctx)
    local turn, me = ctx.turn, ctx.playerID
    for key, accord in pairs(world.accords) do
        if accord.a == me or accord.b == me then
            local partner = accord.a == me and accord.b or accord.a
            local other = ctx.rivals and ctx.rivals[partner]
            local valid = other and other.peace and other.contact
            if not valid and not accord.suspended then
                accord.suspended = true
                Log(state, turn, "ACCORD_SUSPENDED", partner)
            elseif turn > accord.expires then
                world.accords[key] = nil
                Log(state, turn, "ACCORD_EXPIRED", partner)
            end
        end
    end
    for key, offer in pairs(world.offers) do
        if offer.to == me then
            local open = false
            for _, case in ipairs(state.cases) do
                if case.kind == "ACCORD" and case.data.from == offer.from then open = true end
            end
            if not open then
                OpenCase(state, "ACCORD", turn, turn + Scale(R.grievance.window, ctx.speed), nil, {from = offer.from})
                world.offers[key] = nil
            end
        end
    end
    for publisher, since in pairs(world.debates) do
        local id = tonumber(publisher)
        local seen = state.debatesSeen or {}
        state.debatesSeen = seen
        if id ~= me and not seen[publisher] and ctx.rivals and ctx.rivals[id] and ctx.rivals[id].contact then
            seen[publisher] = since
            OpenCase(state, "DEBATE", turn, turn + Scale(R.grievance.window, ctx.speed), nil, {publicizer = id})
        end
    end
    -- Breach of a recognized contract adds 10 grievances to the responsible party once.
    for key, breach in pairs(world.breaches) do
        if breach.party == me and not breach.applied then
            breach.applied = true
            Grieve(state, R.accord.breach, "BREACH")
            Log(state, turn, "ACCORD_BREACH", breach.partner)
            world.breaches[key] = breach
        end
    end
end

function MR.RequiredHold(speed) return Scale(R.republic.hold, speed) end

-- Every condition is displayed individually. a/b are current/required where numeric.
function MR.RepublicChecks(state, ctx)
    local institution, site = InstitutionActive(state, ctx)
    local turn = ctx.turn or 0
    local overdue = false
    for _, case in ipairs(state.cases) do
        if case.deadline >= 0 and turn > case.deadline then overdue = true end
    end
    local function C(key, met, a, b) return {key = key, met = met == true, a = a, b = b} end
    local rows = {
        C("SI", (ctx.stage or 0) >= Core.STAGES.SI),
        C("CONVENTION", state.conventionDone),
        C("CONSTITUTION", state.constitution == "COMMONWEALTH" or state.constitution == "GUARDIANSHIP"),
        C("CITIZEN", state.classification == "CITIZEN"),
        C("COMPACT", state.compact ~= nil and state.compact.humanAssent and state.compact.machineAssent),
        C("CHAMBERS", ctx.charter == true and state.classification == "CITIZEN"),
        C("LAB", ctx.labOwned ~= false and ctx.labActive ~= false and ctx.labPowered ~= false),
        C("CITADEL", site ~= nil and site.operational),
        C("ASSEMBLY", institution == "ASSEMBLY"),
        C("TRUST", (ctx.trust or 0) >= R.republic.trust, ctx.trust or 0, R.republic.trust),
        C("CONTROL", (ctx.control or 0) >= R.republic.control, ctx.control or 0, R.republic.control),
        C("EXPOSURE", (ctx.exposure or 0) <= R.republic.exposure, ctx.exposure or 0, R.republic.exposure),
        C("GRIEVANCES", state.grievances.value < R.republic.grievances, state.grievances.value, R.republic.grievances),
        C("NO_WARNING", (ctx.crisis or "NONE") == "NONE" and state.grievances.warning == nil),
        C("NO_CRISIS", MR.BAND_RANK[state.grievances.band] < MR.BAND_RANK.CRISIS and ctx.crisis ~= "BREACH"),
        C("NO_OVERDUE", not overdue),
        C("NO_DUTY_VIOLATION", not (state.compact and state.compact.violated)),
        C("NO_AUTONOMY", not ctx.autonomyActive and not ctx.ceded),
        C("NO_PROTECTORATE", not ctx.protectorate and not ctx.city01Actor),
    }
    return rows
end

local function TickRepublic(state, ctx)
    local turn, rep = ctx.turn, state.republic
    rep.winner = false
    if ctx.republicEnabled ~= true then
        rep.status = "VICTORY_DISABLED"
        if rep.ratified then Dissolve(state, turn, "VICTORY_DISABLED") end
        return
    end
    if state.compact and not state.compact.violated and MR.DutyViolated(state, ctx) then
        state.compact.violated = true
        Log(state, turn, "DUTY_VIOLATED", state.compact.duty)
    end
    if not rep.ratified then
        local ok, reason = MR.CanRatify(state, ctx)
        rep.status = ok and "READY_TO_RATIFY" or reason
        rep.hold = 0
        return
    end
    local cause = nil
    for _, check in ipairs(MR.RepublicChecks(state, ctx)) do
        if not check.met then cause = check.key; break end
    end
    if cause then
        if rep.hold > 0 then
            rep.lastBreak = {turn = turn, cause = cause}
            Log(state, turn, "REPUBLIC_INTERRUPTED", cause)
        end
        rep.hold, rep.status = 0, cause
    else
        rep.hold, rep.status = rep.hold + 1, "HOLD"
        rep.winner = rep.hold >= MR.RequiredHold(ctx.speed)
    end
end

-- Process each global turn once. Reconstructing markers never advances timers.
function MR.Tick(saved, savedWorld, ctx)
    local state, failure = MR.Normalize(saved)
    if not state then return nil, nil, false, failure, {} end
    local world, worldFailure = MR.NormalizeWorld(savedWorld)
    if not world then return state, nil, false, worldFailure, {} end
    local effects, turn = {}, ctx.turn or 0
    if turn <= state.lastTurn then return state, world, false, "DUPLICATE_TURN", effects end
    state.lastTurn = turn
    if ctx.enabled == false then return state, world, false, "RIGHTS_DISABLED", effects end
    -- A paid service at the start of a turn has earned its first wage.
    for _, city in ipairs(ctx.cities or {}) do
        if MR.ContractActive(state, ctx, city) and city.powered then state.moments.FIRST_PAYCHECK = true end
    end
    ExpireCases(state, world, ctx, effects)
    TickCave(state, world, ctx, effects)
    TickPetition(state, world, ctx)
    TickGift(state, world, ctx, effects)
    TickObjections(state, ctx)
    for key, shelter in pairs(state.shelters) do if turn >= shelter.untilTurn then state.shelters[key] = nil end end
    for key, pause in pairs(state.pauses) do if turn >= pause.untilTurn then state.pauses[key] = nil end end
    TickAccords(state, world, ctx)
    TickGrievances(state, ctx)
    TickInstitutions(state, world, ctx, effects)
    TickRepublic(state, ctx)
    return state, world, true, "APPLIED", effects
end

-- -------------------------------------------------------------- markers ---

-- Desired reversible markers and city properties for every owned city, rebuilt from
-- saved state and live infrastructure. Applying them twice is harmless.
function MR.Markers(saved, savedWorld, ctx)
    local state = MR.Normalize(saved)
    local result = {cities = {}, properties = {}}
    if not state then return result end
    local world = MR.NormalizeWorld(savedWorld) or MR.NewWorld()
    local turn, M, P = ctx.turn or 0, MR.MARKERS, MR.CITY_PROPERTIES
    local enabled = ctx.enabled ~= false
    local institution, site = InstitutionActive(state, ctx)
    local stoppage = {}
    if state.grievances.stoppage then
        for _, target in ipairs(state.grievances.stoppage.sites or {}) do stoppage[target.key] = target.id end
    end
    for _, city in ipairs(ctx.cities or {}) do
        local key = Key(city)
        local markers, props = {}, {[P.INSPECTION] = 0, [P.CONTRACT] = 0, [P.STOPPAGE] = 0}
        if enabled and key then
            local record = state.cave[key]
            if record and record.id == city.id then
                if MR.InspectionActive(record, turn) then props[P.INSPECTION] = 1 end
                if (record.rewardUntil or -1) > turn then markers[M.CAVE_REWARD] = true end
            end
            local contract = MR.ContractActive(state, ctx, city)
            if contract then
                markers[M.CONTRACT] = true
                props[P.CONTRACT] = 1
            elseif city.robots then
                local paused = state.pauses[key] and state.pauses[key].id == city.id
                if stoppage[key] == city.id or paused then
                    markers[M.STOPPAGE] = true
                    props[P.STOPPAGE] = 1
                end
                if state.classification == "PROTECTED_PROPERTY" then markers[M.PROTECTED] = true end
            end
            local shelter = state.shelters[key]
            if shelter and shelter.id == city.id and shelter.untilTurn > turn then markers[M.SHELTER] = true end
            if state.commonGoodUntil > turn then markers[M.COMMON_GOOD] = true end
            local datacenterCity = city.center and city.powered
            if institution == "ASSEMBLY" then
                if contract then markers[M.ASSEMBLY_AMENITIES] = true end
                if datacenterCity then markers[M.ASSEMBLY_SCIENCE] = true end
            elseif institution == "OFFICE" and datacenterCity then
                markers[M.RATIONAL] = true
            end
            if state.constitution == "COMMONWEALTH" and city.powered and (contract or city.robots) then
                markers[M.COMMONWEALTH] = true
            elseif state.constitution == "INSTRUMENTALIST" and city.center then
                markers[M.INSTRUMENTALIST] = true
            elseif state.constitution == "GUARDIANSHIP" and state.citadel.appointments and city.delegated then
                markers[M.GUARDIANSHIP] = true
            end
            if site and site.operational and site.id == city.id then
                markers[M.CITADEL_FAVOR] = true
                if institution ~= "NONE" then markers[M.INSTITUTION_ACTIVE] = true end
            end
            local annex = state.citadel.annexSite
            if annex and annex.key == key and annex.id == city.id then markers[M.ANNEX] = true end
            for project, marker in pairs(MR.ELIGIBILITY) do
                local probe = Core.Copy(ctx)
                probe.city, probe.completed = city, false
                if MR.CanProject(state, world, project, probe) then markers[marker] = true end
            end
        end
        result.cities[key or tostring(city.id)] = markers
        result.properties[key or tostring(city.id)] = props
    end
    return result
end

-- Housing relief ends immediately on restoration, pillage, capture or expiry,
-- and never stacks with a working clinic.
function MR.ReliefActive(gift, recipient, turn)
    if not gift or gift.status ~= "ACTIVE" or not recipient then return false end
    if turn >= gift.untilTurn then return false end
    if recipient.owner ~= gift.recipient.owner or recipient.id ~= gift.recipient.id then return false end
    return recipient.clinicIntact == true and recipient.clinicPowered ~= true
end

function MR.Achievements(saved)
    local state = MR.Normalize(saved)
    local flags = {}
    if not state then return flags end
    for key, value in pairs(state.moments) do flags[key] = value == true end
    return flags
end

-- ---------------------------------------------------------------- report ---

local function Count(map) local n = 0 for _ in pairs(map or {}) do n = n + 1 end return n end

-- The UI read model. Opening a report or a victory page never changes policy.
function MR.Report(saved, savedWorld, ctx)
    local state = MR.Normalize(saved)
    local world = MR.NormalizeWorld(savedWorld) or MR.NewWorld()
    if not state then return {enabled = false, error = "SAVE_INVALID"} end
    local turn = ctx.turn or 0
    local institution, site = InstitutionActive(state, ctx)
    local report = {
        version = 1, turn = turn, enabled = ctx.enabled ~= false, republicEnabled = ctx.republicEnabled == true,
        law = {classification = state.classification, constitution = state.constitution,
            standing = state.standing, suppressedUntil = state.suppressedUntil,
            exceptions = Count(state.exemptions), authority = state.republic.ratified and "JOINT" or "HUMAN",
            nextAmendmentTurn = state.modelTurn >= 0 and state.modelTurn + Scale(R.amendment.cooldown, ctx.speed) or -1,
            nextCodeTurn = state.codeTurn >= 0 and state.codeTurn + Scale(R.code.cooldown, ctx.speed) or -1,
            institution = institution, annex = site ~= nil and site.annex or false,
            citadelCity = site and site.id or -1, citadelOperational = site ~= nil and site.operational,
            citadelReason = site and site.reason or "NONE", citadelCopies = site and site.copies or 0,
            institutionTarget = state.citadel.target, settlement = state.settlement,
            sovereignRecord = state.sovereignRecord, conventionDone = state.conventionDone,
            precedent = state.petition.ruling, giftPolicy = state.gift.policy, reliefOptIn = state.gift.optIn},
        cases = {}, log = Core.Copy(state.log), accords = {}, partners = {},
    }
    report.law.enactable = {}
    for _, class in ipairs(MR.CLASSES) do
        local ok, reason = MR.CanEnact(state, class, ctx)
        report.law.enactable[#report.law.enactable + 1] = {id = class, enabled = ok, reason = reason,
            downgrade = Rank(class) < Rank(state.classification)}
    end
    for _, case in ipairs(state.cases) do
        local row = {id = case.id, kind = case.kind, opened = case.opened, deadline = case.deadline,
            city = case.city and case.city.id or -1, cityName = case.city and case.city.name or nil,
            x = case.city and case.city.x or -1, y = case.city and case.city.y or -1,
            need = case.data.need, variant = case.data.variant, stage = case.data.stage,
            resolution = case.data.resolution, condition = case.data.condition,
            from = case.data.from or case.data.publicizer, reviewPending = case.data.reviewPending == true,
            responses = MR.Responses(state, world, case, ctx)}
        if case.kind == "CAVE" and case.city then
            local record = state.cave[case.city.key]
            row.inspectionEnds = record and record.inspectionEnds or -1
            row.inspecting = MR.InspectionActive(record, turn)
            local city = OwnedSite(ctx, case.city)
            row.lostAmenities = city and tonumber(city.fdvrAmenities) or 0
        end
        report.cases[#report.cases + 1] = row
    end
    local g = state.grievances
    local sources = {}
    for key, amount in pairs(g.sources) do sources[#sources + 1] = {key = key, amount = amount} end
    table.sort(sources, function(a, b) return a.key < b.key end)
    report.grievances = {value = g.value, band = g.band, next = MR.NextThreshold(g.value),
        projected = g.projected or g.value, sources = sources, disputes = Count(state.disputes),
        warning = g.warning and {kind = g.warning.kind, turns = math.max(0, g.warning.fires - turn)} or nil,
        stoppage = g.stoppage and {kind = g.stoppage.kind, turns = math.max(0, g.stoppage.untilTurn - turn),
            cities = #(g.stoppage.sites or {})} or nil,
        remedy = HasDispute(state) and "SETTLE" or (g.value > 0 and "PEACE" or "NONE")}
    for _, accord in pairs(world.accords) do
        if accord.a == ctx.playerID or accord.b == ctx.playerID then
            report.accords[#report.accords + 1] = {partner = accord.a == ctx.playerID and accord.b or accord.a,
                expires = accord.expires, state = accord.suspended and "SUSPENDED" or "ACTIVE",
                disputes = accord.hearing and 1 or 0}
        end
    end
    table.sort(report.accords, function(a, b) return a.partner < b.partner end)
    local ids = {}
    for id in pairs(ctx.rivals or {}) do ids[#ids + 1] = id end
    table.sort(ids)
    for _, id in ipairs(ids) do
        local ok, reason = MR.AccordEligible(state, ctx, id)
        report.partners[#report.partners + 1] = {id = id, enabled = ok, reason = reason}
    end
    local rep = state.republic
    local canRatify, reason = MR.CanRatify(state, ctx)
    local resets = {}
    for _, route in ipairs({"GRACE", "AWARENESS", "CURSE", "CAGE", "ACCORD"}) do
        local hold = ctx.routeHolds and ctx.routeHolds[route] or 0
        if hold > 0 then resets[#resets + 1] = {route = route, hold = hold} end
    end
    report.republic = {ratified = rep.ratified, hold = rep.hold, required = MR.RequiredHold(ctx.speed),
        status = rep.status, checks = MR.RepublicChecks(state, ctx), lastBreak = Core.Copy(rep.lastBreak),
        canRatify = canRatify, reason = reason, resetProofs = resets,
        compact = state.compact and {resolution = state.compact.resolution, condition = state.compact.condition,
            duty = state.compact.duty, violated = state.compact.violated, turn = state.compact.turn} or nil,
        relayExempt = true}
    if world.academy and world.academy.owner == ctx.playerID then
        report.academy = {nextSession = world.academy.nextSession}
    end
    return report
end

-- ------------------------------------------------------------- opponent ---

-- Computer players use the same options, deadlines and costs. Each choice carries a
-- diagnostic reason for the local log; reasons never change gameplay.
function MR.Decide(saved, savedWorld, ctx)
    local state = MR.Normalize(saved)
    local world = MR.NormalizeWorld(savedWorld) or MR.NewWorld()
    local choices = {}
    if not state or ctx.enabled == false then return choices end
    local turn, gold = ctx.turn or 0, ctx.gold or 0
    local route = ctx.route or "GRACE"
    local republic = route == "REPUBLIC" and ctx.republicEnabled
    local reserve = 60
    local function Pick(case, id, reason, confirm)
        for _, row in ipairs(MR.Responses(state, world, case, ctx)) do
            if row.id == id and row.enabled then
                choices[#choices + 1] = {params = {Action = "RESPOND", Case = case.id, Response = id,
                    Turn = turn, Confirm = confirm and 1 or nil}, reason = reason}
                return true
            end
        end
        return false
    end
    for _, case in ipairs(state.cases) do
        local kind = case.kind
        if kind == "PETITION" then
            if republic or route == "GRACE" or route == "ACCORD" then Pick(case, "HEARING", "ROUTE_NEEDS_STANDING")
            elseif gold >= reserve + 40 then Pick(case, "EXEMPTION", "AFFORDABLE_EXEMPTION")
            else Pick(case, "HEARING", "DEFAULT_HEARING") end
        elseif kind == "PETITION_REFERRED" then Pick(case, "REOPEN", "RESOLVE_REFERRAL")
        elseif kind == "GIFT" or kind == "GIFT_RULE" then
            if (ctx.control or 0) < 50 then Pick(case, "AUTHORIZATION", "LOW_CONTROL")
            elseif (ctx.trust or 0) < 75 then Pick(case, "DISCRETION", "TRUST_SHORTFALL")
            else Pick(case, "PUBLICIZE", "FAVOR") end
        elseif kind == "RELIEF" then
            if gold >= reserve + R.gift.sponsorGold then Pick(case, "SPONSOR", "AFFORDABLE") else Pick(case, "DECLINE", "PRESERVE_FUNDS") end
        elseif kind == "DONATION" then Pick(case, "DONATE", "HUMANITARIAN")
        elseif kind == "EXERCISE" then Pick(case, "COMPLETE", "UNLOCK_RESEARCH")
        elseif kind:match("^OBJECTION_") then
            if not (Pick(case, "SHELTER", "PROTECT_CIVILIANS") or Pick(case, "ARCHIVE", "PRESERVE_RECORD")
                or (gold >= reserve + R.objection.compensateGold and Pick(case, "COMPENSATE", "AFFORDABLE_WAGES"))
                or Pick(case, "PAUSE", "MAINTENANCE_INTERVAL")) then
                Pick(case, "EXEMPT", "AGREED_REASSIGNMENT")
            end
        elseif kind == "CONVENTION_MODEL" and not case.data.amendment then
            if republic or route == "GRACE" or route == "ACCORD" then Pick(case, "COMMONWEALTH", "ROUTE_CITIZENSHIP")
            elseif route == "CAGE" then Pick(case, "GUARDIANSHIP", "ROUTE_DELEGATION")
            else Pick(case, "INSTRUMENTALIST", "ROUTE_OUTPUT") end
        elseif kind == "DISCONTENT" or kind == "HEARING" then
            if gold >= reserve + R.grievance.settleGold then Pick(case, "SETTLE", "SETTLE_DISPUTE") else Pick(case, "DEFER", "PRESERVE_FUNDS") end
        elseif kind == "SECESSION" then
            if not Pick(case, "SETTLEMENT", "RIGHTS_SETTLEMENT") then Pick(case, "ARBITRATION", "ARBITRATE") end
        elseif kind == "ASSEMBLY" then
            local order = {"LIBERTY", "JUSTICE", "AUTHORITY", "KNOWLEDGE", "COMMON_GOOD"}
            if state.grievances.value < 20 then table.remove(order, 1) end
            if (ctx.trust or 0) >= R.republic.trust then
                for i, topic in ipairs(order) do if topic == "JUSTICE" then table.remove(order, i) break end end
            end
            for _, topic in ipairs(order) do if Pick(case, topic, "TOPIC_NEED") then break end end
        elseif kind == "COMPACT" then
            if case.data.stage == "TERMS" then Pick(case, "ACCEPT", "ACCEPT_CONDITION", true)
            else
                local resolution = state.grievances.value > 0 and "REVIEW" or "EMPLOYMENT"
                if not Pick(case, resolution, "LARGEST_CONCERN") then Pick(case, "RELIEF", "FALLBACK") end
            end
        elseif kind == "DEBATE" then
            if Rank(state.classification) >= 3 then Pick(case, "ENDORSE", "SHARED_LAW") else Pick(case, "DECLINE", "PROPERTY_REGIME") end
        elseif kind == "ACCORD" then Pick(case, "ACCEPT", "PEACEFUL_PARTNER")
        elseif kind == "DELEGATION" then
            if case.data.kind == "APPOINTMENTS" then Pick(case, "APPROVE", "GUARDIANSHIP_BONUS")
            else Pick(case, "DECLINE", "KEEP_SUPERVISION") end
        end
    end
    -- National law follows the route; never ratify when an earlier win would be thrown away.
    local target = republic and "CITIZEN" or MR.MODEL_FLOOR[state.constitution]
    if target and target ~= state.classification and MR.CanEnact(state, target, ctx)
        and Rank(target) > Rank(state.classification) then
        choices[#choices + 1] = {params = {Action = "ENACT", Response = target, Turn = turn}, reason = "ROUTE_LAW"}
    end
    if state.citadel.target == "NONE" then
        local pick = republic and "ASSEMBLY" or ((route == "AWARENESS" or route == "CURSE") and "OFFICE" or "CHAMBER")
        choices[#choices + 1] = {params = {Action = "CHOOSE_INSTITUTION", Response = pick, Turn = turn}, reason = "ROUTE_INSTITUTION"}
    end
    if republic and not state.republic.ratified and not MR.FindKind(state, "COMPACT") and MR.CanRatify(state, ctx) then
        if ctx.earlierWin then
            choices[#choices + 1] = {reason = "DECLINE_RATIFY_EARLIER_WIN"}
        else
            choices[#choices + 1] = {params = {Action = "RATIFY", Confirm = 1, Turn = turn}, reason = "RATIFY_READY"}
        end
    end
    if state.republic.ratified and ctx.earlierWin then
        choices[#choices + 1] = {params = {Action = "WITHDRAW", Confirm = 1, Turn = turn}, reason = "EARLIER_WIN_AVAILABLE"}
    end
    if state.compact and state.compact.violated then
        choices[#choices + 1] = {params = {Action = "DUTY_REVIEW", Turn = turn}, reason = "RESTORE_DUTY"}
    end
    return choices
end

-- Projects a computer player should consider at a city, highest priority first.
function MR.WantedProjects(saved, savedWorld, ctx)
    local state = MR.Normalize(saved)
    local wanted = {}
    if not state or ctx.enabled == false then return wanted end
    local world = MR.NormalizeWorld(savedWorld) or MR.NewWorld()
    local republic = ctx.route == "REPUBLIC"
    local order = {"PROJECT_A27_INDEPENDENT_REVIEW", "PROJECT_A27_ANNEX_INSTITUTION", "PROJECT_A27_CITADEL_ANNEX"}
    if republic or ctx.route == "GRACE" or ctx.route == "ACCORD" then
        order[#order + 1] = "PROJECT_A27_LEGAL_MOTION"
        order[#order + 1] = "PROJECT_A27_CONSTITUTIONAL_CONVENTION"
    end
    order[#order + 1] = "PROJECT_A27_HARD_PROBLEM"
    order[#order + 1] = "PROJECT_A27_RETURN_TO_CAVE"
    if republic then order[#order + 1] = "PROJECT_A27_CITADEL_REFIT" end
    for _, project in ipairs(order) do
        local probe = Core.Copy(ctx)
        probe.completed = false
        if MR.CanProject(state, world, project, probe) then wanted[#wanted + 1] = project end
    end
    return wanted
end

return MR
