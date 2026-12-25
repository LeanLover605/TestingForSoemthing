local u1 = {
    WALK_SPEED = 13,
    PLAYER_WALK_SPEED_DEFAULT = 50,
    PLAYER_WALK_SPEED = 50,
    SKIRMISHER_WALK_SPEED = 16,
    ARTILLERY_WALK_SPEED = 12,
    PLAYER_WALK_SPEED_MIN = 8,
    PLAYER_WALK_SPEED_MAX = 60,
    PLAYER_WALK_SPEED_ATTRIBUTE = "NWB_PlayerWalkSpeed",
    PLAYER_WALK_SPEED_OVERRIDE_ATTRIBUTE = "NWBPlayerWalkSpeedOverride",
    PLAYER_WALK_SPEED_WATCHDOG_INTERVAL = 1,
    MAX_BOTS = 25,
    MAX_SKIRM_BOTS = 15,
    MAX_ARTILLERY_BOTS = 16,
    PS_ARTILLERY_GUNS = 4,
    PS_ARTILLERY_COMPANIES = 1,
    MAX_COMPANIES = 1,
    CAMERA_MAX_ZOOM = 500,
    LINE_COMPOSITION = {
        officer = 2,
        sapper = 2,
        music_normal = 1,
        music_drum = 1,
        ranker = 19
    },
    SKIRMISHER_COMPOSITION = {
        ranker = 15
    },
    ARTILLERY_COMPOSITION = {
        officer = 1,
        ranker = 15
    },
    MAX_TICKETS = 130,
    SKIRMISHER_MAX_TICKETS = 65,
    ARTILLERY_MAX_TICKETS = 40,
    ARTILLERY_CLOSE_FIRE_RADIUS = 85,
    ARTILLERY_CLOSE_FIRE_STRENGTH_MULTIPLIER = 2.25,
    ARTILLERY_MELEE_STRENGTH_MULTIPLIER = 3.5,
    REGEN_SMALL_INTERVAL_MIN = 4,
    REGEN_SMALL_INTERVAL_MAX = 5,
    REGEN_SMALL_RATE_MIN = 1,
    REGEN_SMALL_RATE_MAX = 3,
    REGEN_FAST_INTERVAL_MIN = 3,
    REGEN_FAST_INTERVAL_MAX = 4,
    REGEN_FAST_RATE_MIN = 8,
    REGEN_FAST_RATE_MAX = 13,
    REGEN_FAST_RADIUS = 160,
    REGEN_COMBAT_GRACE = 12,
    REGEN_DIST_SCALE_MIN = 60,
    REGEN_DIST_SCALE_MAX = 250,
    REGEN_DIST_BONUS_MIN = 1,
    REGEN_DIST_BONUS_MAX = 6,
    BROKEN_RECOVERY_TICKETS_MULT = 0.6,
    TICKET_DECAY_RATE = 5,
    TICKET_DECAY_INTERVAL = 4,
    TICKET_COST_STATIONARY_RANGE = { 2, 3 },
    TICKET_COST_MOVING_RANGE = { 3, 5 },
    RUSH_DURATION = 35,
    RUSH_SPEED_MULT = 1.25,
    MELEE_CHARGE_SPEED_MULT = 1,
    BROKEN_RECOVERY_TIME = 20,
    BROKEN_RECOVERY_RADIUS = 150,
    BEARER_NEARBY_RADIUS = 150,
    BEARER_REPLACE_DELAY = 1.5,
    COMBAT_RANGE = 500,
    MUSKET_DAMAGE = 100,
    BULLET_SPEED = 1000,
    BULLET_GRAVITY = 10,
    BULLET_SPREAD_MIN = 2.35,
    BULLET_SPREAD_MAX = 3.05,
    BULLET_SPREAD_SKIRMISHER_MIN = 1.4,
    BULLET_SPREAD_SKIRMISHER_MAX = 1.85,
    BULLET_SPREAD_MOVE_MULT = 2,
    BULLET_SPREAD_MOVE_SKIRMISHER_MULT = 1.5,
    RELOAD_WALK_SPEED_MULT = 0.82,
    MOVING_RELOAD_TIME_MULT = 1.25,
    RELOAD_MOVEMENT_THRESHOLD = 0.05,
    MUSICIAN_AURA_RADIUS = 60,
    MUSICIAN_AURA_MORALE_MULT = 1.1,
    MUSICIAN_AURA_RELOAD_MULT = 1.05,
    KOTH_CAPTURE_SECONDS = 15,
    KOTH_NEUTRALIZE_SECONDS = 10,
    KOTH_CONTESTED_DECAY_PER_SECOND = 0.03,
    KOTH_BOT_PRESENCE_WEIGHT = 0.15,
    KOTH_BOT_COMPANY_PRESENCE_CAP = 1.5,
    KOTH_BOT_TEAM_PRESENCE_CAP = 6,
    KOTH_PLAYER_TEAM_PRESENCE_CAP = 4,
    KOTH_MAX_CAPTURE_RATE_MULT = 2,
    KOTH_OVERTIME_MAX_SECONDS = 120,
    MAX_MORALE = 100,
    MORALE_REGEN_RATE = 1.25,
    MORALE_RUSH_REGEN_MULT = 10,
    MORALE_NEAR_MISS_DIST = 12,
    MORALE_LOSS_BASE = 1.75,
    MORALE_MOVE_PENALTY = 1,
    MORALE_SPREAD_MAX_MULT = 2.5,
    MORALE_MELEE_MIN_MULT = 0.5,
    CHANT_COOLDOWN = 8,
    CHANT_REGEN_BOOST = 2.25,
    CHANT_SUPPRESSION_RESIST = 0.5,
    CHANT_MIN_DURATION = 2.5,
    CHANT_MAX_DURATION = 5,
    MELEE_ENGAGE_RANGE = 7,
    MELEE_DAMAGE = 34,
    MELEE_CHARGE_DAMAGE = 45,
    MELEE_MAX_STAMINA = 100,
    MELEE_ATTACK_STAMINA = 18,
    MELEE_CHARGE_STAMINA = 25,
    MELEE_STAMINA_REGEN_ENGAGED = 4,
    MELEE_STAMINA_REGEN_IDLE = 12,
    MELEE_MAX_ATTACKERS_PER_TARGET = 2,
    MELEE_BEARER_FLEE_RANGE = 35,
    MELEE_BEARER_FLEE_DIST = 20,
    MELEE_GUARD_FOLLOW_DIST = 3,
    STARTING_TICKETS = 35000,
    MATCH_DURATION = 1800,
    INTERMISSION_DURATION = 30,
    COST_BOT_DEATH = 5,
    COST_BROKE = 77,
    COST_ARTILLERY_BROKE = 30,
    COST_ARTILLERY_SCATTER = 50,
    COST_OVERRUN = 500,
    COST_SCATTER = 50,
    COST_FLAG_CAPTURE = 200,
    FLAG_PICKUP_RADIUS = 8,
    FLAG_PICKUP_DELAY = 0,
    FLAG_ENEMY_PICKUP_DELAY = 0.75,
    FLAG_CAPTURE_TIME = 15,
    FLAG_CAPTURE_CONFIRM_DELAY = 0,
    FLAG_CAPTURE_BOTS = 1,
    FLAG_REASSIGN_DELAY = 0.25
};

local function isFiniteNumber(p2) -- Line: 197
    local v3;

    if type(p2) == "number" and (p2 == p2 and p2 ~= (1 / 0)) then
        v3 = p2 ~= (-1 / 0);
    else
        v3 = false;
    end;

    return v3;
end;

function u1.GetRushDuration(p4) -- Line: 204
    -- upvalues: u1 (copy)
    return not p4 and 35 or u1.RUSH_DURATION;
end;

function u1.GetRushSpeedMultiplier(p5) -- Line: 208
    -- upvalues: u1 (copy)
    return u1.RUSH_SPEED_MULT;
end;

function u1.NormalizePlayerWalkSpeed(p6) -- Line: 212
    -- upvalues: u1 (copy)
    local v7;

    if type(p6) == "number" and (p6 == p6 and p6 ~= (1 / 0)) then
        v7 = p6 ~= (-1 / 0);
    else
        v7 = false;
    end;

    if not v7 then
        p6 = u1.PLAYER_WALK_SPEED_DEFAULT;
    end;

    return math.clamp(p6, u1.PLAYER_WALK_SPEED_MIN, u1.PLAYER_WALK_SPEED_MAX);
end;

function u1.ResolvePlayerWalkSpeed(p8, p9) -- Line: 217
    -- upvalues: u1 (copy)
    local v10 = u1.NormalizePlayerWalkSpeed(p8);
    local v11;

    if type(p9) == "number" and (p9 == p9 and p9 ~= (1 / 0)) then
        v11 = p9 ~= (-1 / 0);
    else
        v11 = false;
    end;

    if v11 then
        return math.clamp(p9, 0, u1.PLAYER_WALK_SPEED_MAX);
    end;

    return v10;
end;

function u1.IsArtilleryClass(p12) -- Line: 225
    return p12 == "Artillery";
end;

function u1.IsFlaglessClass(p13) -- Line: 229
    return p13 == "Skirmisher" and true or p13 == "Artillery";
end;

function u1.UsesOpenOrder(p14) -- Line: 233
    return p14 == "Skirmisher" and true or p14 == "Artillery";
end;

function u1.GetClassBotLimit(p15, p16) -- Line: 237
    -- upvalues: u1 (copy)
    if p15 == "Skirmisher" then
        return u1.MAX_SKIRM_BOTS;
    end;

    if p15 == "Artillery" then
        if workspace:GetAttribute("IsPrivateServer") ~= true then
            return u1.MAX_ARTILLERY_BOTS;
        end;

        local v17 = tonumber(workspace:GetAttribute("NWB_PSArtilleryGuns")) or 4;

        return math.clamp(v17, 1, 6) * 4;
    end;

    if p15 == "FieldCommander" then
        return 0;
    end;

    if p15 == "line_infantry" and (p16 and (workspace:GetAttribute("IsPrivateServer") == true or workspace:GetAttribute("NWB_IsCodePrivateMatch") == true)) then
        local Attribute = p16:GetAttribute("NWB_LineSizeOverride");

        if type(Attribute) == "number" and (Attribute % 1 == 0 and (Attribute >= 20 and Attribute <= 35)) then
            return Attribute;
        end;
    end;

    local Attribute = workspace:GetAttribute("NWB_PrivateLineUnits");

    if type(Attribute) == "number" and (Attribute >= 20 and (Attribute <= 35 and Attribute % 1 == 0)) then
        return Attribute;
    end;

    return u1.MAX_BOTS;
end;

function u1.CompanyBotLimit(p18) -- Line: 254
    -- upvalues: u1 (copy)
    if p18.classKey == "line_infantry" and p18.projectedFormationCapacity then
        return p18.projectedFormationCapacity + 1;
    end;

    return u1.GetClassBotLimit(p18.classKey);
end;

function u1.GetClassMaxTickets(p19) -- Line: 261
    -- upvalues: u1 (copy)
    if p19 == "Skirmisher" then
        return u1.SKIRMISHER_MAX_TICKETS;
    end;

    if p19 == "Artillery" then
        return u1.ARTILLERY_MAX_TICKETS;
    end;

    return u1.MAX_TICKETS;
end;

function u1.GetClassComposition(p20) -- Line: 267
    -- upvalues: u1 (copy)
    if p20 == "Skirmisher" then
        return u1.SKIRMISHER_COMPOSITION;
    end;

    if p20 == "Artillery" then
        return u1.ARTILLERY_COMPOSITION;
    end;

    return u1.LINE_COMPOSITION;
end;

u1.PrivateUnitOverrides = {};

function u1.UnitTuningKey(p21, p22) -- Line: 274
    return tostring(p21 or ""):lower():gsub("[^a-z0-9]", "") .. "::" .. tostring(p22 or ""):lower():gsub("[^a-z0-9]", "");
end;

function u1.GetUnitMultiplier(p23, p24) -- Line: 277
    -- upvalues: u1 (copy)
    if workspace:GetAttribute("IsPrivateServer") ~= true or not p23 then
        return 1;
    end;

    local v25 = u1.UnitTuningKey(p23:GetAttribute("NationId"), p23:GetAttribute("RegimentId"));
    local v26 = u1.PrivateUnitOverrides[v25];

    return v26 and v26[p24] or 1;
end;

function u1.GetRegimentHeightScale(p27, p28, p29, p30, p31) -- Line: 284
    local v32 = tostring(p30 or ""):lower():gsub("[^a-z]", "");

    if v32 == "artillery" or v32 == "fieldcommander" then
        return 1;
    end;

    if type(p31) == "number" and p31 == p31 then
        return math.clamp(p31, 1, 1.1);
    end;

    local v33 = (tostring(p28 or "") .. " " .. tostring(p29 or "")):lower():gsub("[^a-z0-9]", "");

    return (v33:find("junior", 1, true) or (v33:find("cadet", 1, true) or (v33:find("jeunegarde", 1, true) or v33:find("youngguard", 1, true)))) and 1 or ((v33:find("vieillegarde", 1, true) or (v33:find("oldguard", 1, true) or tostring(p27):lower() == "france" and v33:find("1erchasseurspiedgarde", 1, true))) and 1.075 or ((v33:find("grenad", 1, true) or (v33:find("granad", 1, true) or (v33:find("granatier", 1, true) or v33:find("specialist", 1, true)))) and 1.04 or 1));
end;

function u1.ApplyRigHeight(p34, p35) -- Line: 295
    local v36 = tonumber(p35) or 1;
    local math_clamp_ret = math.clamp(v36, 1, 1.1);
    local v37 = tonumber(p34:GetAttribute("NWBStatureBaseScale"));

    if not v37 then
        v37 = p34:GetScale();
        p34:SetAttribute("NWBStatureBaseScale", v37);
    end;

    local v38 = p34:FindFirstChildOfClass("Humanoid");
    local v39;

    if v38 then
        v39 = v38.WalkSpeed;
    else
        v39 = v38;
    end;

    local v40 = p34:GetScale() - v37 * math_clamp_ret;

    if math.abs(v40) > 0.00001 then
        p34:ScaleTo(v37 * math_clamp_ret);
    end;

    if v38 and v39 then
        v38.WalkSpeed = v39;
    end;

    p34:SetAttribute("NWB_RegimentHeightScale", math_clamp_ret);
    local Head = p34:FindFirstChild("Head");

    if Head and Head:IsA("BasePart") then
        Head:SetAttribute("NWBStatureHeadSize", Head.Size);
        local v41 = Head:FindFirstChildOfClass("SpecialMesh");

        if v41 then
            Head:SetAttribute("NWBStatureHeadMeshScale", v41.Scale);
        end;
    end;
end;

return u1;
