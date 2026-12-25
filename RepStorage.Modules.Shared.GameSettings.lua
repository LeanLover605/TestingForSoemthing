local u1 = {
    WALK_SPEED = 13,
    PLAYER_WALK_SPEED_DEFAULT = 50,
    PLAYER_WALK_SPEED = 50,
    SKIRMISHER_WALK_SPEED = 16,
    ARTILLERY_WALK_SPEED = 12,
    CAVALRY_WALK_SPEED = 30.25,
    CAVALRY_COMMANDER_LEAD = 3.25,
    CAVALRY_SCATTER_GRACE = 10,
    MAX_CAVALRY_BOTS = 12,
    CAVALRY_MAX_TICKETS = 60,
    CAVALRY_CASUALTY_CS = 4,
    CAVALRY_COMPOSITION = {
        officer = 2,
        ranker = 10,
        sapper = 0,
        music_drum = 0,
        music_normal = 0
    },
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
    RUSH_DURATION = 45,
    RUSH_DURATION_BY_MAP = {
        quatrebras = 35,
        quatrebraswinter = 35,
        leipzig = 45,
        willingsweiher = 45,
        willingsweiherwinter = 45
    },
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

local function isFiniteNumber(p2) -- Line: 211
    local v3;

    if type(p2) == "number" and (p2 == p2 and p2 ~= (1 / 0)) then
        v3 = p2 ~= (-1 / 0);
    else
        v3 = false;
    end;

    return v3;
end;

function u1.GetRushDuration(p4, p5, p6) -- Line: 218
    -- upvalues: u1 (copy)
    local v7 = p5 or (workspace:GetAttribute("CurrentMap") or "");
    local v8 = string.lower((tostring(v7))):gsub("[^%w]", "");
    local v9 = u1.RUSH_DURATION_BY_MAP[v8] or u1.RUSH_DURATION;

    if p6 == "Cavalry" then
        return math.max(0, v9 - 10);
    end;

    return v9;
end;

function u1.GetRushSpeedMultiplier(p10) -- Line: 227
    -- upvalues: u1 (copy)
    return u1.RUSH_SPEED_MULT;
end;

function u1.NormalizePlayerWalkSpeed(p11) -- Line: 231
    -- upvalues: u1 (copy)
    local v12;

    if type(p11) == "number" and (p11 == p11 and p11 ~= (1 / 0)) then
        v12 = p11 ~= (-1 / 0);
    else
        v12 = false;
    end;

    if not v12 then
        p11 = u1.PLAYER_WALK_SPEED_DEFAULT;
    end;

    return math.clamp(p11, u1.PLAYER_WALK_SPEED_MIN, u1.PLAYER_WALK_SPEED_MAX);
end;

function u1.ResolvePlayerWalkSpeed(p13, p14) -- Line: 236
    -- upvalues: u1 (copy)
    local v15 = u1.NormalizePlayerWalkSpeed(p13);
    local v16;

    if type(p14) == "number" and (p14 == p14 and p14 ~= (1 / 0)) then
        v16 = p14 ~= (-1 / 0);
    else
        v16 = false;
    end;

    if v16 then
        return math.clamp(p14, 0, u1.PLAYER_WALK_SPEED_MAX);
    end;

    return v15;
end;

function u1.IsArtilleryClass(p17) -- Line: 244
    return p17 == "Artillery";
end;

function u1.IsFlaglessClass(p18) -- Line: 248
    return (p18 == "Skirmisher" or p18 == "Artillery") and true or p18 == "Cavalry";
end;

function u1.UsesOpenOrder(p19) -- Line: 252
    return p19 == "Skirmisher" and true or p19 == "Artillery";
end;

function u1.GetClassBotLimit(p20, p21) -- Line: 256
    -- upvalues: u1 (copy)
    if p20 == "Cavalry" then
        return u1.MAX_CAVALRY_BOTS;
    end;

    if p20 == "Skirmisher" then
        return u1.MAX_SKIRM_BOTS;
    end;

    if p20 == "Artillery" then
        if workspace:GetAttribute("IsPrivateServer") ~= true then
            return u1.MAX_ARTILLERY_BOTS;
        end;

        local v22 = tonumber(workspace:GetAttribute("NWB_PSArtilleryGuns")) or 4;

        return math.clamp(v22, 1, 6) * 4;
    end;

    if p20 == "FieldCommander" then
        return 0;
    end;

    if p20 == "line_infantry" and (p21 and (workspace:GetAttribute("IsPrivateServer") == true or workspace:GetAttribute("NWB_IsCodePrivateMatch") == true)) then
        local Attribute = p21:GetAttribute("NWB_LineSizeOverride");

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

function u1.CompanyBotLimit(p23) -- Line: 274
    -- upvalues: u1 (copy)
    if p23.classKey == "line_infantry" and p23.projectedFormationCapacity then
        return p23.projectedFormationCapacity + 1;
    end;

    return u1.GetClassBotLimit(p23.classKey);
end;

function u1.PracticeStrength(p24, p25, p26) -- Line: 283
    -- upvalues: u1 (copy)
    local ClassMaxTickets = u1.GetClassMaxTickets(p24);

    if p24 == "Cavalry" then
        return math.clamp(ClassMaxTickets - (p25 - p26) * u1.CAVALRY_CASUALTY_CS, 0, ClassMaxTickets);
    end;

    local v27 = ClassMaxTickets * p26 / math.max(1, p25) + 0.5;

    return math.floor(v27);
end;

function u1.MountedPace(p28, p29, p30) -- Line: 291
    -- upvalues: u1 (copy)
    if p29 then
        return math.min(p28, 39);
    end;

    return math.min(p28, u1.CAVALRY_WALK_SPEED + u1.CAVALRY_COMMANDER_LEAD) * (p30 and 0.97 or 1);
end;

function u1.RideGrade(p31, p32, p33, p34) -- Line: 298
    if not (p33 and (p31.sampleAt and p34 - p31.sampleAt <= 0.55)) then
        p31.samplePoint = p32;
        p31.sampleAt = p33 and p34 and p34 or nil;
        p31.grade = 1;

        return 1;
    end;

    local v35 = p34 - p31.sampleAt;

    if v35 < 0.12 then
        return p31.grade;
    end;

    local v36 = p32 - p31.samplePoint;
    p31.sampleAt = p34;
    p31.samplePoint = p32;
    local math_sqrt_ret = math.sqrt(v36.X * v36.X + v36.Z * v36.Z);
    local v37 = (math_sqrt_ret <= 1 or (math_sqrt_ret >= v35 * 42 or (v36.Y <= 0 or v36.Y >= math_sqrt_ret))) and 0 or math.clamp((v36.Y / math_sqrt_ret - 0.17) / 0.42, 0, 1);
    p31.grade = p31.grade + (1 - v37 * 0.18 - p31.grade) * (1 - math.exp(-v35 * 6));

    if p31.grade > 0.997 then
        p31.grade = 1;
    end;

    return p31.grade;
end;

function u1.RiderRegroupDeadline(p38, p39) -- Line: 321
    -- upvalues: u1 (copy)
    if p38.classKey ~= "Cavalry" then
        return nil;
    end;

    local v40 = #p38.slots;
    local isBroken = p38.isBroken;

    if isBroken then
        if v40 < 3 then
            isBroken = (p38.rushTimer or 0) <= 0;
        else
            isBroken = false;
        end;
    end;

    if isBroken then
        p38._rallyUntil = p38._rallyUntil or p39 + u1.CAVALRY_SCATTER_GRACE;
    else
        p38._rallyUntil = nil;
    end;

    return p38._rallyUntil;
end;

u1.RideCue = table.freeze({
    Raise = 240,
    Pass = 241,
    Knockdown = 242,
    ThrustLow = 243,
    ThrustHigh = 244,
    Repel = 245
});

function u1.RideContest(p41, p42, p43, p44) -- Line: 336
    local v45 = math.clamp(p41 / 34, 0, 1) * 0.5 + math.clamp(p43, 0, 1) * 0.5;
    local v46 = math.clamp(p42 / 34, 0, 1) * 0.5 + math.clamp(p44, 0, 1) * 0.5;

    return math.abs(v45 - v46) < 0.19 and 0 or (v46 < v45 and 1 or -1);
end;

function u1.RideContact(p47, p48, p49) -- Line: 343
    local v50 = p48:Dot(p48);

    if v50 < 0.04 or v50 > 196 then
        return nil;
    end;

    local v51 = (p49 - p47):Dot(p48) / v50;

    if v51 < 0 then
        return nil;
    end;

    local v52 = p49 - p47 - p48 * math.min(1, v51);

    if math.abs(v52.Y) > 4.5 then
        return nil;
    end;

    local v53 = v52.X ^ 2 + v52.Z ^ 2;

    if v53 <= 14.0625 then
        return v53;
    end;

    return nil;
end;

function u1.ContactFactor(p54, p55) -- Line: 355
    if not p54 then
        return 1;
    end;

    local v56 = p54 * Vector3.new(1, 0, 1);

    if v56.Magnitude < 0.01 then
        return 1;
    end;

    local v57 = v56.Unit:Dot(p55);
    local math_clamp_ret = math.clamp(v57, -1, 1);

    return math_clamp_ret * (math_clamp_ret < 0 and 0.38 or 0.32) + 1;
end;

function u1.MountedMatchup(p58, p59, p60, p61, p62) -- Line: 363
    -- upvalues: u1 (copy)
    local math_clamp_ret = math.clamp((p58.tickets or u1.CAVALRY_MAX_TICKETS) / u1.CAVALRY_MAX_TICKETS, 0, 1);
    local math_clamp_ret2 = math.clamp((p59.tickets or u1.MAX_TICKETS) / u1.MAX_TICKETS, 0, 1);
    local math_clamp_ret3 = math.clamp((math_clamp_ret2 - math_clamp_ret - 0.1) / 0.38, 0, 1);
    local math_clamp_ret4 = math.clamp((math_clamp_ret - math_clamp_ret2) / 0.5, 0, 1);
    local v63 = math_clamp_ret3 * math_clamp_ret3 * (3 - math_clamp_ret3 * 2);

    if not p60 then
        if p61 then
            return 17, 2.05, 1.65;
        end;

        return (p62 and 118 or 39) + math_clamp_ret4 * 4 - v63 * 12, 1.3 - math_clamp_ret4 * 0.05 + v63 * 0.33, 0.78 - math_clamp_ret4 * 0.04 + v63 * 0.37;
    end;

    local v64 = p62 and 25 or 14;
    local v65 = 1.95;

    if p61 then
        return v64, v65, 1.55;
    end;

    return v64, v65, 1.26;
end;

function u1.GetClassMaxTickets(p66) -- Line: 377
    -- upvalues: u1 (copy)
    if p66 == "Cavalry" then
        return u1.CAVALRY_MAX_TICKETS;
    end;

    if p66 == "Skirmisher" then
        return u1.SKIRMISHER_MAX_TICKETS;
    end;

    if p66 == "Artillery" then
        return u1.ARTILLERY_MAX_TICKETS;
    end;

    return u1.MAX_TICKETS;
end;

function u1.GetClassComposition(p67) -- Line: 384
    -- upvalues: u1 (copy)
    if p67 == "Cavalry" then
        return u1.CAVALRY_COMPOSITION;
    end;

    if p67 == "Skirmisher" then
        return u1.SKIRMISHER_COMPOSITION;
    end;

    if p67 == "Artillery" then
        return u1.ARTILLERY_COMPOSITION;
    end;

    return u1.LINE_COMPOSITION;
end;

u1.PrivateUnitOverrides = {};

function u1.UnitTuningKey(p68, p69) -- Line: 392
    return tostring(p68 or ""):lower():gsub("[^a-z0-9]", "") .. "::" .. tostring(p69 or ""):lower():gsub("[^a-z0-9]", "");
end;

function u1.GetUnitMultiplier(p70, p71) -- Line: 395
    -- upvalues: u1 (copy)
    if workspace:GetAttribute("IsPrivateServer") ~= true or not p70 then
        return 1;
    end;

    local v72 = u1.UnitTuningKey(p70:GetAttribute("NationId"), p70:GetAttribute("RegimentId"));
    local v73 = u1.PrivateUnitOverrides[v72];

    return v73 and v73[p71] or 1;
end;

function u1.GetRegimentHeightScale(p74, p75, p76, p77, p78) -- Line: 402
    local v79 = tostring(p77 or ""):lower():gsub("[^a-z]", "");

    if v79 == "artillery" or v79 == "fieldcommander" then
        return 1;
    end;

    if type(p78) == "number" and p78 == p78 then
        return math.clamp(p78, 1, 1.1);
    end;

    local v80 = (tostring(p75 or "") .. " " .. tostring(p76 or "")):lower():gsub("[^a-z0-9]", "");

    return (v80:find("junior", 1, true) or (v80:find("cadet", 1, true) or (v80:find("jeunegarde", 1, true) or v80:find("youngguard", 1, true)))) and 1 or ((v80:find("vieillegarde", 1, true) or (v80:find("oldguard", 1, true) or tostring(p74):lower() == "france" and v80:find("1erchasseurspiedgarde", 1, true))) and 1.075 or ((v80:find("grenad", 1, true) or (v80:find("granad", 1, true) or (v80:find("granatier", 1, true) or v80:find("specialist", 1, true)))) and 1.04 or 1));
end;

function u1.ApplyRigHeight(p81, p82) -- Line: 413
    local v83 = tonumber(p82) or 1;
    local math_clamp_ret = math.clamp(v83, 1, 1.1);
    local v84 = tonumber(p81:GetAttribute("NWBStatureBaseScale"));

    if not v84 then
        v84 = p81:GetScale();
        p81:SetAttribute("NWBStatureBaseScale", v84);
    end;

    local v85 = p81:FindFirstChildOfClass("Humanoid");
    local v86;

    if v85 then
        v86 = v85.WalkSpeed;
    else
        v86 = v85;
    end;

    local v87 = p81:GetScale() - v84 * math_clamp_ret;

    if math.abs(v87) > 0.00001 then
        p81:ScaleTo(v84 * math_clamp_ret);
    end;

    if v85 and v86 then
        v85.WalkSpeed = v86;
    end;

    p81:SetAttribute("NWB_RegimentHeightScale", math_clamp_ret);
    local Head = p81:FindFirstChild("Head");

    if Head and Head:IsA("BasePart") then
        Head:SetAttribute("NWBStatureHeadSize", Head.Size);
        local v88 = Head:FindFirstChildOfClass("SpecialMesh");

        if v88 then
            Head:SetAttribute("NWBStatureHeadMeshScale", v88.Scale);
        end;
    end;
end;

return u1;
