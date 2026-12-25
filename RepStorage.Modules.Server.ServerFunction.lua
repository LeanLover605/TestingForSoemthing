local ReplicatedStorage = game:GetService("ReplicatedStorage");
local u4 = (function() -- Line: 8, Name: createContactMix
    -- upvalues: ReplicatedStorage (copy)
    local UnreliableRemoteEvent = Instance.new("UnreliableRemoteEvent");
    UnreliableRemoteEvent.Name = "NWBContactAudio";
    UnreliableRemoteEvent.Parent = ReplicatedStorage;
    local u1 = {};

    return function(p2) -- Line: 12
        -- upvalues: u1 (copy), UnreliableRemoteEvent (copy)
        local Root = p2.Root;

        if not (Root and p2.ShortId) then
            return;
        end;

        local Position = Root.Position;
        local v3 = math.floor(Position.X / 48) * 65536 + math.floor(Position.Z / 48);
        local os_clock_ret = os.clock();

        if os_clock_ret < (u1[v3] or 0) then
            return;
        end;

        u1[v3] = os_clock_ret + 0.16;
        UnreliableRemoteEvent:FireAllClients(p2.ShortId);
    end;
end)();
local MeleeSteering = require(ReplicatedStorage.Modules.Shared.MeleeSteering);
local Players = game:GetService("Players");
local CollectionService = game:GetService("CollectionService");
local NpcConstants = require(ReplicatedStorage.Modules.Shared.NpcConstants);
local NWBTraversal = require(ReplicatedStorage.Modules.Server.NWBTraversal);
local OfficerWeapons = require(ReplicatedStorage.Modules.Shared.OfficerWeapons);
local Server = require(game.ReplicatedStorage.Blink.Server);
local RegimentFormation = require(ReplicatedStorage.Modules.Shared.RegimentFormation);
local NWBFormationCompaction = require(ReplicatedStorage.Modules.Shared.NWBFormationCompaction);
local GameSettings = require(ReplicatedStorage.Modules.Shared.GameSettings);
local CommonFunctions = require(ReplicatedStorage.Modules.Shared.CommonFunctions);
local RegimentData = require(ReplicatedStorage.Modules.Shared.RegimentData);
local NWBConfig = require(ReplicatedStorage.Modules.Shared.NWBConfig);
local NWBCombatRules = require(ReplicatedStorage.Modules.Shared.NWBCombatRules);
local ArtilleryConfig = require(ReplicatedStorage.Modules.Shared.ArtilleryConfig);
local CommandContract = require(ReplicatedStorage.Modules.Shared.CommandContract);
local u5 = require(ReplicatedStorage.Modules.Shared.ReleasePolicy).Sunday24Enabled == true;
local u17 = {
    SQUARE_FORM_SECONDS = 3,

    squareMarchCap = function(p6, p7, p8) -- Line: 50, Name: squareMarchCap
        if not (p7 and (p7._holdSquare and (p7._squareReadyAt and not (p7.isBroken or (p7.isMelee or (p6.IsFlagBearer or (p6.IsFlagGuard or (p6._goingForFlag or (p6._friendlyFlagCarrier or (p6._isEnemyFlagCarrier or (p6._usingPathfinder or not (p6.Root and (p6._moveTarget and p6._moveTarget == p6.RegimentTarget))))))))))))) then
            return nil;
        end;

        local v9 = p7._squareReadyAt - p8;

        if v9 <= 0.25 then
            return nil;
        end;

        local v10 = p6._moveTarget - p6.Root.Position;
        local v11 = math.sqrt(v10.X * v10.X + v10.Z * v10.Z) / (v9 - 0.15);

        return math.max(3, v11);
    end,

    setSquareBrace = function(p12, p13, p14, p15) -- Line: 61, Name: setSquareBrace
        local v16 = p15 and true or nil;

        if p14._squareBraced == v16 then
            return;
        end;

        p14._squareBraced = v16;
        p12:SetAttribute("NWB_Company" .. p13 .. "_SquareBraced", v16);
    end
};

function u17.resetSquareBrace(p18, p19, p20) -- Line: 68
    -- upvalues: u17 (copy)
    p20._squareReadyAt = nil;
    u17.setSquareBrace(p18, p19, p20, false);
end;

function u17.squareDefends(p21, p22) -- Line: 73
    -- upvalues: RegimentFormation (copy)
    if p21.isBroken or p21.isMelee then
        return false;
    end;

    if p21.drill == "Square" then
        return true;
    end;

    if p21._holdingSquare then
        local v23;

        if p21._aiSquareReadyAt == nil then
            v23 = false;
        else
            v23 = p21._aiSquareReadyAt <= p22;
        end;

        return v23;
    end;

    local v24;

    if p21._holdSquare == true and p21._squareBraced == true then
        v24 = RegimentFormation.isSquareLayout(p21.ranks, p21.files, p21.classKey);
    else
        v24 = false;
    end;

    return v24;
end;

function u17.formationGrid(p25, p26) -- Line: 84
    -- upvalues: RegimentFormation (copy)
    local _slotGeometry = p25._slotGeometry;

    if _slotGeometry and (_slotGeometry.anchor == p25.anchorCF and (_slotGeometry.count == p26 and (_slotGeometry.ranks == p25.ranks and (_slotGeometry.files == p25.files and _slotGeometry.class == p25.classKey)))) then
        return _slotGeometry.slots;
    end;

    local Slots = RegimentFormation.getSlots(p25.anchorCF, p26, p25.ranks, p25.files, p25.classKey);
    p25._slotGeometry = {
        anchor = p25.anchorCF,
        count = p26,
        ranks = p25.ranks,
        files = p25.files,
        class = p25.classKey,
        slots = table.freeze(Slots)
    };

    return Slots;
end;

function u17.sendReadySpawn(p27, p28) -- Line: 93
    -- upvalues: Server (copy)
    local v29 = {};

    for i in pairs(p27) do
        table.insert(v29, i);
    end;

    if #v29 == 1 then
        Server.NpcSpawn.Fire(v29[1], p28);

        return;
    end;

    if #v29 > 1 then
        Server.NpcSpawn.FireList(v29, p28);
    end;
end;

local NewPlayerService = require(ReplicatedStorage.Modules.Server.Modules.NewPlayerService);

local function npcSearchPhase(p30, p31) -- Line: 103
    local v32 = 0;

    for i = 1, #tostring(p30) do
        local v33 = tostring(p30);
        v32 = (v32 * 31 + string.byte(v33, i)) % 997;
        local _ = i;
    end;

    return v32 / 997 * p31;
end;

local u34 = 0;
local u35 = 0;

function u17.restoreFlagVisuals(u36, p37, p38, u39) -- Line: 118
    -- upvalues: u17 (copy)
    local function emit(...) -- Line: 119
        -- upvalues: u39 (copy), u17 (ref), u36 (copy)
        if u39 then
            table.insert(u39, { ... });

            return;
        end;

        u17.flagVisual:FireClient(u36, ...);
    end;

    for i, v in pairs(p37) do
        local v40 = i;

        for i2, v2 in pairs(v) do
            local flagState = v2.flagState;
            local _flagDropRevision = v2._flagDropRevision;

            if flagState then
                if flagState.isDropped or (flagState.isEnemyHeld or flagState.isFriendlyHeld) then
                    if _flagDropRevision then
                        if flagState.isDropped and flagState.worldPos then
                            emit("Drop", v40.UserId, i2, flagState.worldPos, _flagDropRevision);
                        elseif flagState.isEnemyHeld or flagState.isFriendlyHeld then
                            local holderNpcId = flagState.holderNpcId;
                            local v41;

                            if holderNpcId then
                                v41 = p38[holderNpcId];
                            else
                                v41 = holderNpcId;
                            end;

                            if v41 and not (v41._dying or (v41._pendingCompanySpawn or (v41._carriedFlagOwner ~= v40 or v41._carriedFlagCompIdx ~= i2))) and (flagState.isEnemyHeld and v41._isEnemyFlagCarrier or flagState.isFriendlyHeld and v41._friendlyFlagCarrier) then
                                emit("Held", v40.UserId, i2, holderNpcId, flagState.isFriendlyHeld == true, _flagDropRevision, v41.CompanyOwner and v41.CompanyOwner.UserId, v41.CompanyIndex);
                            end;
                        end;
                    end;
                elseif u17.syncBearerVisual then
                    local v42 = u17.syncBearerVisual(v40, i2, v2, u36);

                    if u39 and v42 then
                        emit("Bearer", v40.UserId, i2, v42.id, v42.revision);
                    end;
                end;
            end;
        end;
    end;
end;

function u17.nextFlagRevision(p43) -- Line: 150
    -- upvalues: u35 (ref)
    u35 = math.max(u35, p43._flagDropRevision or 0) + 1;
    p43._flagDropRevision = u35;

    return u35;
end;

local function getDeveloperPerkMultiplier(p44, p45) -- Line: 156
    -- upvalues: RegimentData (copy), NWBConfig (copy)
    if RegimentData.IsDeveloperCompanyPlayer(p44) then
        return tonumber(NWBConfig.DeveloperCompany[p45]) or 1;
    end;

    if not RegimentData.IsPrivateServerMode() then
        return 1;
    end;

    local DeveloperPerks = NWBConfig.DeveloperPerks;

    return DeveloperPerks and (DeveloperPerks.UserIds and (p44 and DeveloperPerks.UserIds[p44.UserId])) and (tonumber(DeveloperPerks[p45]) or 1) or 1;
end;

local u46 = { 3, 5.5, 8, 11, 15 };
local u47 = nil;

local function getMovementExclusions(p48) -- Line: 191
    local v49 = {};

    if p48 and p48.Model then
        table.insert(v49, p48.Model);
    end;

    for _, v in ipairs({ "Npc_Registry_Server", "Npc_Registry" }) do
        local v50 = workspace:FindFirstChild(v);

        if v50 then
            table.insert(v49, v50);
        end;
    end;

    return v49;
end;

local function getNavigationRayParams(p51) -- Line: 205
    -- upvalues: getMovementExclusions (copy)
    local _navigationRayParams = p51._navigationRayParams;

    if _navigationRayParams then
        return _navigationRayParams;
    end;

    local RaycastParams_new_ret = RaycastParams.new();
    RaycastParams_new_ret.FilterType = Enum.RaycastFilterType.Exclude;
    RaycastParams_new_ret.FilterDescendantsInstances = getMovementExclusions(p51);
    RaycastParams_new_ret.IgnoreWater = true;
    RaycastParams_new_ret.RespectCanCollide = true;
    p51._navigationRayParams = RaycastParams_new_ret;

    return RaycastParams_new_ret;
end;

local function isDirectRouteBlocked(p52: any, p53: vector) -- Line: 217
    -- upvalues: NWBConfig (copy), getMovementExclusions (copy)
    if not (p52.Root and p52.Root.Parent) then
        return false;
    end;

    local v54 = p52.Root.Position + Vector3.new(0, 0.35, 0);
    local v55 = p53 - p52.Root.Position;
    local Vector3_new_ret = Vector3.new(v55.X, 0, v55.Z);

    if math.min(NWBConfig.TacticalAI.NavigationProbeMinimumDistance or 8, 3) > Vector3_new_ret.Magnitude then
        return false;
    end;

    local v56 = NWBConfig.TacticalAI.NavigationLookAhead or 36;

    if v56 < Vector3_new_ret.Magnitude then
        Vector3_new_ret = Vector3_new_ret.Unit * v56;
    end;

    local l_workspace = workspace;
    local CFrame_new_ret = CFrame.new(v54);
    local _navigationRayParams = p52._navigationRayParams;

    if not _navigationRayParams then
        _navigationRayParams = RaycastParams.new();
        _navigationRayParams.FilterType = Enum.RaycastFilterType.Exclude;
        _navigationRayParams.FilterDescendantsInstances = getMovementExclusions(p52);
        _navigationRayParams.IgnoreWater = true;
        _navigationRayParams.RespectCanCollide = true;
        p52._navigationRayParams = _navigationRayParams;
    end;

    local v57 = l_workspace:Blockcast(CFrame_new_ret, Vector3.new(1.8, 3.8, 1.8), Vector3_new_ret, _navigationRayParams);
    local AssemblyLinearVelocity = p52.Root.AssemblyLinearVelocity;
    local v58;

    if v57 and math.abs(v57.Normal.Y) < 0.62 or Vector3.new(AssemblyLinearVelocity.X, 0, AssemblyLinearVelocity.Z):Dot(Vector3_new_ret.Unit) >= 1.5 then
        v58 = v57;
    else
        local l_workspace2 = workspace;
        local v59 = Vector3_new_ret.Unit * math.min(4.5, Vector3_new_ret.Magnitude);
        local _navigationRayParams2 = p52._navigationRayParams;

        if not _navigationRayParams2 then
            _navigationRayParams2 = RaycastParams.new();
            _navigationRayParams2.FilterType = Enum.RaycastFilterType.Exclude;
            _navigationRayParams2.FilterDescendantsInstances = getMovementExclusions(p52);
            _navigationRayParams2.IgnoreWater = true;
            _navigationRayParams2.RespectCanCollide = true;
            p52._navigationRayParams = _navigationRayParams2;
        end;

        v58 = l_workspace2:Raycast(v54 - Vector3.new(0, 1.1, 0), v59, _navigationRayParams2);

        if v58 then
            if math.abs(v58.Normal.Y) >= 0.62 then
                v58 = v57;
            end;
        else
            v58 = v57;
        end;
    end;

    if v58 then
        return math.abs(v58.Normal.Y) < 0.62, v58;
    end;

    return false;
end;

local function getClearGroundPosition(p60: any, p61: vector, p62: any) -- Line: 257
    -- upvalues: getMovementExclusions (copy)
    local rayParams = p62.rayParams;

    if not rayParams then
        p62.exclusions = getMovementExclusions(p60);
        rayParams = RaycastParams.new();
        rayParams.FilterType = Enum.RaycastFilterType.Exclude;
        rayParams.FilterDescendantsInstances = p62.exclusions;
        rayParams.IgnoreWater = false;
        rayParams.RespectCanCollide = true;
        p62.rayParams = rayParams;
    end;

    local v63 = workspace:Raycast(p61 + Vector3.new(0, 24, 0), Vector3.new(0, -48, 0), rayParams);

    if v63 and (v63.Instance ~= workspace.Terrain and v63.Position.Y - p61.Y > 3.5) then
        v63 = workspace:Raycast(p61 + Vector3.new(0, 3.4, 0), Vector3.new(0, -12, 0), rayParams);
    end;

    if not (v63 and (v63.Material ~= Enum.Material.Water and v63.Normal.Y >= 0.68)) then
        return nil;
    end;

    if (v63.Instance == workspace.Terrain and 24 or 3.5) < math.abs(v63.Position.Y - p61.Y) then
        return nil;
    end;

    local overlapParams = p62.overlapParams;

    if not overlapParams then
        overlapParams = OverlapParams.new();
        overlapParams.FilterType = Enum.RaycastFilterType.Exclude;
        overlapParams.FilterDescendantsInstances = p62.exclusions;
        overlapParams.RespectCanCollide = true;
        overlapParams.MaxParts = 1;
        p62.overlapParams = overlapParams;
    end;

    local v64 = v63.Position + Vector3.new(0, 2.7, 0);

    for _, v in ipairs(workspace:GetPartBoundsInBox(p62.doorBasis and p62.doorBasis + v64 or CFrame.new(v64), p62.doorSize or Vector3.new(2.2, 4.6, 2.2), overlapParams)) do
        if v.CanCollide then
            return nil;
        end;
    end;

    return Vector3.new(p61.X, v63.Position.Y, p61.Z);
end;

local function resolveFormationTarget(p65: any, p66: vector, p67: vector?, p68: any) -- Line: 312
    -- upvalues: getClearGroundPosition (copy), u46 (copy)
    local v69 = not (p68 and (p65 and (p65.Model and (p68.registry and (p65.Model:IsDescendantOf(p68.registry) and p68))))) and {} or p68;
    local v70 = getClearGroundPosition(p65, p66, v69);

    if v70 then
        return v70;
    end;

    local directions = v69.directions;

    if not directions or v69.facing ~= p67 then
        local v71 = p67 and (Vector3.new(p67.X, 0, p67.Z) or Vector3.new(0, 0, -1)) or Vector3.new(0, 0, -1);
        local v72 = v71.Magnitude < 0.01 and Vector3.new(0, 0, -1) or v71.Unit;
        local Vector3_new_ret = Vector3.new(-v72.Z, 0, v72.X);
        directions = {
            Vector3_new_ret,
            -Vector3_new_ret,
            v72,
            -v72,
            (Vector3_new_ret + v72).Unit,
            (Vector3_new_ret - v72).Unit,
            (-Vector3_new_ret + v72).Unit,
            (-Vector3_new_ret - v72).Unit
        };

        if v69 == p68 then
            v69.directions = directions;
            v69.facing = p67;
        end;
    end;

    for _, v in ipairs(u46) do
        local v73 = v;

        for _, v2 in ipairs(directions) do
            local v74 = getClearGroundPosition(p65, p66 + v2 * v73, v69);

            if v74 then
                return v74;
            end;
        end;
    end;

    return nil;
end;

local u75 = {};
local u76 = 0;
local u77 = nil;

local function placeProbe(p78, p79) -- Line: 368
    -- upvalues: u75 (copy)
    local due = p79.due;
    local sequence = p79.sequence;
    local math_floor_ret = math.floor(p78 / 2);

    while math_floor_ret >= 1 do
        local v80 = u75[math_floor_ret];

        if v80.due < due or v80.due == due and v80.sequence < sequence then
            break;
        end;

        u75[p78] = v80;
        v80.index = p78;
        local math_floor_ret2 = math.floor(math_floor_ret / 2);
        p78 = math_floor_ret;
        math_floor_ret = math_floor_ret2;
    end;

    u75[p78] = p79;
    p79.index = p78;
end;

local function removeNavigationProbe(p81) -- Line: 381
    -- upvalues: u77 (ref), u75 (copy), placeProbe (copy)
    local _navigationProbeEntry = p81._navigationProbeEntry;

    if not _navigationProbeEntry then
        return;
    end;

    p81._navigationProbeEntry = nil;
    local index = _navigationProbeEntry.index;
    _navigationProbeEntry.index = nil;
    _navigationProbeEntry.npc = nil;
    _navigationProbeEntry.target = nil;
    _navigationProbeEntry.token = nil;
    u77 = _navigationProbeEntry;
    local table_remove_ret = table.remove(u75);

    if table_remove_ret == _navigationProbeEntry then
        return;
    end;

    local due = table_remove_ret.due;
    local sequence = table_remove_ret.sequence;
    local v82 = u75[math.floor(index / 2)];

    if v82 and (due < v82.due or due == v82.due and sequence < v82.sequence) then
        placeProbe(index, table_remove_ret);

        return;
    end;

    local v83 = index * 2;

    while v83 <= #u75 do
        local v84 = u75[v83];
        local v85 = u75[v83 + 1];
        local v86;

        if v85 and (v85.due < v84.due or v85.due == v84.due and v85.sequence < v84.sequence) then
            v86 = v83 + 1;
        else
            v86 = v83;
            v85 = v84;
        end;

        if due < v85.due or due == v85.due and sequence < v85.sequence then
            break;
        end;

        u75[index] = v85;
        v85.index = index;
        v83 = v86 * 2;
        index = v86;
    end;

    u75[index] = table_remove_ret;
    table_remove_ret.index = index;
end;

local function scheduleNavigationProbe(p87) -- Line: 414
    -- upvalues: removeNavigationProbe (copy), u76 (ref), u77 (ref), placeProbe (copy), u75 (copy)
    removeNavigationProbe(p87);
    u76 = u76 + 1;
    local v88 = u77;

    if v88 then
        u77 = nil;
        local _moveObstacleProbeAt = p87._moveObstacleProbeAt;
        v88.npc = p87;
        v88.due = _moveObstacleProbeAt;
        v88.sequence = u76;
        local _moveTarget = p87._moveTarget;
        v88.token = p87._moveToken;
        v88.target = _moveTarget;
    else
        v88 = {
            index = 0,
            npc = p87,
            due = p87._moveObstacleProbeAt,
            sequence = u76,
            token = p87._moveToken,
            target = p87._moveTarget
        };
    end;

    p87._navigationProbeEntry = v88;
    placeProbe(#u75 + 1, v88);
end;

local function clearPathRecovery(p89) -- Line: 432
    p89._doorRoute = nil;
    p89._usingPathfinder = false;
    p89._pathTarget = nil;
    p89._pathOnReached = nil;
    p89._pathRetryScheduled = nil;
    p89._pathSegmentTarget = nil;
    p89._pathProgressPosition = nil;
    p89._pathObservedRoute = nil;
    p89._pathObservedIndex = nil;
    p89._pathWaypointProgressAt = nil;
    p89._pathProgressDistance = nil;
    p89._pathProgressAt = nil;
    p89._pathBestGoalDistance = nil;
    p89._pathGoalProgressAt = nil;
    p89._nextPathRetryAt = nil;
end;

local function isFiniteVector3(p90: vector) -- Line: 448
    if typeof(p90) ~= "Vector3" then
        return false;
    end;

    if p90.X ~= p90.X or (p90.Y ~= p90.Y or p90.Z ~= p90.Z) then
        return false;
    end;

    if p90.X == (1 / 0) or p90.X == (-1 / 0) then
        return false;
    end;

    if p90.Y == (1 / 0) or p90.Y == (-1 / 0) then
        return false;
    end;

    return p90.Z ~= (1 / 0) and p90.Z ~= (-1 / 0);
end;

local function clearContactMotion(p91) -- Line: 457
    p91._contactMoveId = nil;
    p91._contactMoveAt = nil;
    p91._contactMove = nil;
end;

local function cancelNpcMove(u92) -- Line: 461
    -- upvalues: removeNavigationProbe (copy)
    if u92._contactMoveId then
        u92._contactMoveId = nil;
        u92._contactMoveAt = nil;
        u92._contactMove = nil;
    end;

    removeNavigationProbe(u92);
    u92._moveToken = (u92._moveToken or 0) + 1;

    if u92._usingPathfinder and (u92.Pathfinder and (u92.Model and u92.Model.Parent)) then
        pcall(function() -- Line: 466
            -- upvalues: u92 (copy)
            u92.Pathfinder:Stop();
        end);
    end;

    u92._moveTarget = nil;
    u92._moveOnReached = nil;
    u92._moveLastGoalDistance = nil;
    u92._moveObstacleProbeAt = nil;
    u92._recoveringToFormationRally = false;
    u92._formationFinalTarget = nil;
    u92._doorRoute = nil;
    u92._usingPathfinder = false;
    u92._pathTarget = nil;
    u92._pathOnReached = nil;
    u92._pathRetryScheduled = nil;
    u92._pathSegmentTarget = nil;
    u92._pathProgressPosition = nil;
    u92._pathObservedRoute = nil;
    u92._pathObservedIndex = nil;
    u92._pathWaypointProgressAt = nil;
    u92._pathProgressDistance = nil;
    u92._pathProgressAt = nil;
    u92._pathBestGoalDistance = nil;
    u92._pathGoalProgressAt = nil;
    u92._nextPathRetryAt = nil;
end;

local function pathSlotAvailable(p93) -- Line: 481
    local _pathRunInFlight = p93._pathRunInFlight;

    return not _pathRunInFlight or _pathRunInFlight.queued and _pathRunInFlight.token ~= p93._moveToken;
end;

local function beginPathRecovery(u94, u95, p96, p97, p98) -- Line: 486
    -- upvalues: removeNavigationProbe (copy), NWBConfig (copy), u17 (copy)
    if u95 and u94._moveTarget == u95 then
        local _pathRunInFlight = u94._pathRunInFlight;

        if not _pathRunInFlight or _pathRunInFlight.queued and _pathRunInFlight.token ~= u94._moveToken then
            if not (u94.Pathfinder and (u94.Model and (u94.Model.Parent and u94.Humanoid))) then
                return false;
            end;

            local v99 = p97 or os.clock();
            removeNavigationProbe(u94);
            u94._moveTarget = nil;
            u94._moveOnReached = nil;
            u94._moveObstacleProbeAt = nil;
            u94._usingPathfinder = true;
            u94._pathTarget = u95;
            u94._pathOnReached = p96;
            u94._pathProgressPosition = u94.Root.Position;
            u94._pathProgressDistance = (u94.Root.Position - u95).Magnitude;
            u94._pathProgressAt = v99;
            u94._pathBestGoalDistance = u94._pathProgressDistance;
            u94._pathGoalProgressAt = v99;
            u94._nextPathRetryAt = v99 + (NWBConfig.TacticalAI.NavigationRetryCooldown or 0.35);
            u94.MoveRetries = 0;

            local function resumeDirect() -- Line: 509
                -- upvalues: u94 (copy), u95 (copy)
                local _pathOnReached = u94._pathOnReached;
                local v100 = u94;
                v100._doorRoute = nil;
                v100._usingPathfinder = false;
                v100._pathTarget = nil;
                v100._pathOnReached = nil;
                v100._pathRetryScheduled = nil;
                v100._pathSegmentTarget = nil;
                v100._pathProgressPosition = nil;
                v100._pathObservedRoute = nil;
                v100._pathObservedIndex = nil;
                v100._pathWaypointProgressAt = nil;
                v100._pathProgressDistance = nil;
                v100._pathProgressAt = nil;
                v100._pathBestGoalDistance = nil;
                v100._pathGoalProgressAt = nil;
                v100._nextPathRetryAt = nil;
                u94._moveTarget = u95;
                u94._moveOnReached = _pathOnReached;
            end;

            if p98 then
                p98 = u94.ClassKey == "line_infantry" and true or u94.ClassKey == "Skirmisher";
            end;

            if u17.requestNpcPath(u94, u95, resumeDirect, nil, p98) then
                return true;
            end;

            local _pathOnReached = u94._pathOnReached;
            u94._doorRoute = nil;
            u94._usingPathfinder = false;
            u94._pathTarget = nil;
            u94._pathOnReached = nil;
            u94._pathRetryScheduled = nil;
            u94._pathSegmentTarget = nil;
            u94._pathProgressPosition = nil;
            u94._pathObservedRoute = nil;
            u94._pathObservedIndex = nil;
            u94._pathWaypointProgressAt = nil;
            u94._pathProgressDistance = nil;
            u94._pathProgressAt = nil;
            u94._pathBestGoalDistance = nil;
            u94._pathGoalProgressAt = nil;
            u94._nextPathRetryAt = nil;
            u94._moveTarget = u95;
            u94._moveOnReached = _pathOnReached;

            return false;
        end;
    end;

    return false;
end;

local function tryDoorway(u101, p102) -- Line: 527
    -- upvalues: getMovementExclusions (copy), getClearGroundPosition (copy), u47 (ref)
    local Root = u101.Root;
    local Humanoid = u101.Humanoid;
    local os_clock_ret = os.clock();

    if not (Root and (Root.Parent and (Humanoid and (Humanoid.Parent and (Humanoid.WalkSpeed >= 2 and not (u101._dying or (u101._downUntil or (u101._clientAuthMovement or (Humanoid.FloorMaterial == Enum.Material.Air or (os_clock_ret < (u101._doorRetryAfter or 0) or workspace:GetAttribute("MatchStage") ~= "MATCH")))))))))) then
        return false;
    end;

    local Position = Root.Position;
    local v103 = (p102 - Position) * Vector3.new(1, 0, 1);

    if v103.Magnitude < 3 then
        return false;
    end;

    local Unit = v103.Unit;
    local v104 = Unit * math.min(v103.Magnitude, 6);
    local _navigationRayParams = u101._navigationRayParams;

    if not _navigationRayParams then
        _navigationRayParams = RaycastParams.new();
        _navigationRayParams.FilterType = Enum.RaycastFilterType.Exclude;
        _navigationRayParams.FilterDescendantsInstances = getMovementExclusions(u101);
        _navigationRayParams.IgnoreWater = true;
        _navigationRayParams.RespectCanCollide = true;
        u101._navigationRayParams = _navigationRayParams;
    end;

    local v105 = u101._doorScale or 1;
    local v106 = Vector3.new(-Unit.Z, 0, Unit.X) * v105;
    local v107 = workspace:Raycast(Position, v104, _navigationRayParams) or (workspace:Raycast(Position + v106, v104, _navigationRayParams) or workspace:Raycast(Position - v106, v104, _navigationRayParams));

    local function fixed(p108) -- Line: 544
        local v109;

        if p108 then
            if p108.Instance == workspace.Terrain then
                v109 = false;
            else
                v109 = p108.Instance:IsA("BasePart") and p108.Instance.Anchored and p108.Instance.CanCollide;
            end;
        else
            v109 = p108;
        end;

        return v109;
    end;

    local v110;

    if v107 then
        if v107.Instance == workspace.Terrain then
            v110 = false;
        else
            v110 = v107.Instance:IsA("BasePart") and v107.Instance.Anchored and v107.Instance.CanCollide;
        end;
    else
        v110 = v107;
    end;

    if not v110 or math.abs(v107.Normal.Y) > 0.1 then
        return false;
    end;

    local Unit2 = (-v107.Normal * Vector3.new(1, 0, 1)).Unit;
    local Vector3_new_ret = Vector3.new(-Unit2.Z, 0, Unit2.X);
    local v111 = (v107.Position - Position):Dot(Unit2);
    local v112 = v103:Dot(Unit2) - v111;

    if Unit:Dot(Unit2) < 0.55 or (v111 < 0.55 or (v111 > 6 or v112 < 2.6)) then
        return false;
    end;

    local v113 = Position + Unit2 * (v111 + 0.12);
    local v114 = nil;

    for _, v in { 0, 2.6, -2.6, 4.75, -4.75 } do
        local v115 = v113 + Vector3_new_ret * v;
        local v116 = workspace:Raycast(v115, -Vector3_new_ret * 9, _navigationRayParams);
        local v117;

        if v116 then
            if v116.Instance == workspace.Terrain then
                v117 = false;
            else
                v117 = v116.Instance:IsA("BasePart") and v116.Instance.Anchored and v116.Instance.CanCollide;
            end;
        else
            v117 = v116;
        end;

        if v117 and v116.Normal:Dot(Vector3_new_ret) >= 0.9 then
            local v118 = workspace:Raycast(v115, Vector3_new_ret * 9, _navigationRayParams);
            local v119;

            if v118 then
                if v118.Instance == workspace.Terrain then
                    v119 = false;
                else
                    v119 = v118.Instance:IsA("BasePart") and v118.Instance.Anchored and v118.Instance.CanCollide;
                end;
            else
                v119 = v118;
            end;

            if v119 and v118.Normal:Dot(Vector3_new_ret) <= -0.9 then
                local v120 = (v118.Position - v116.Position):Dot(Vector3_new_ret);
                local v121 = (v118.Position + v116.Position) * 0.5;

                if 2.6 * v105 <= v120 and v120 <= 9 then
                    local v122 = (v121 - v113):Dot(Vector3_new_ret);

                    if math.abs(v122) <= 5 then
                        v114 = v121;
                        break;
                    end;
                end;
            end;
        end;
    end;

    if not v114 then
        return false;
    end;

    local u123 = Position - Vector3.new(0, 1, 0) * (3 * v105);
    local u124 = {
        doorBasis = CFrame.lookAt(Vector3.new(0, 0, 0), Unit2),
        doorSize = Vector3.new(2.2, 4.6, 2.2) * v105
    };

    local function supported(p125) -- Line: 576
        -- upvalues: getClearGroundPosition (ref), u101 (copy), u123 (copy), u124 (copy), u47 (ref)
        local v126 = getClearGroundPosition(u101, Vector3.new(p125.X, u123.Y, p125.Z), u124);

        if not v126 or math.abs(v126.Y - u123.Y) > 0.55 then
            return nil;
        end;

        if u47 and (u101.CompanyOwner and not u47(u101.CompanyOwner, v126, 2)) then
            return nil;
        end;

        return v126;
    end;

    local v127 = supported(v114 - Unit2 * 2.25);

    if not (v127 and supported(v114)) then
        return false;
    end;

    local v128 = supported(v114 + Unit2 * math.min(3.5, v112 - 0.12));

    if not v128 then
        return false;
    end;

    local u129 = Vector3.new(2.2, 4.85, 2.2) * v105;
    local u130 = Vector3.new(0, 1, 0) * (2.75 * v105);

    local function blocked(p131, p132) -- Line: 590
        -- upvalues: u130 (copy), Unit2 (copy), u129 (copy), _navigationRayParams (copy)
        local v133;

        if (p132 - p131).Magnitude > 0.01 then
            v133 = workspace:Blockcast(CFrame.lookAt(p131 + u130, p131 + u130 + Unit2), u129, p132 - p131, _navigationRayParams);
        else
            v133 = false;
        end;

        return v133;
    end;

    local v134;

    if (v127 - u123).Magnitude > 0.01 then
        v134 = workspace:Blockcast(CFrame.lookAt(u123 + u130, u123 + u130 + Unit2), u129, v127 - u123, _navigationRayParams);
    else
        v134 = false;
    end;

    if not v134 then
        local v135;

        if (v128 - v127).Magnitude > 0.01 then
            v135 = workspace:Blockcast(CFrame.lookAt(v127 + u130, v127 + u130 + Unit2), u129, v128 - v127, _navigationRayParams);
        else
            v135 = false;
        end;

        if not v135 then
            local v136 = (v127 - u123).Magnitude + (v128 - v127).Magnitude;
            u101._doorRetryAfter = os_clock_ret + 6;
            u101._doorRoute = {
                entry = v127,
                exit = v128,
                expires = os_clock_ret + 0.9 + v136 / Humanoid.WalkSpeed
            };
            Humanoid:MoveTo(v127);

            return true;
        end;
    end;

    return false;
end;

local u137 = {};
local u138 = 1;
local u139 = 0;
local u140 = 0;

local function stepPathJobs() -- Line: 605
    -- upvalues: NWBConfig (copy), u138 (ref), u137 (ref), u139 (ref), tryDoorway (copy), getClearGroundPosition (copy), u47 (ref), u140 (ref)
    local v141 = tonumber(NWBConfig.Performance.MaxConcurrentPaths) or 4;
    local math_max_ret = math.max(1, v141);
    local v142 = tonumber(NWBConfig.Performance.PathStartsPerFrame) or 2;
    local math_max_ret2 = math.max(1, v142);
    local v143 = 0;
    local v144 = 0;

    while u138 <= #u137 and (u139 < math_max_ret and (v143 < math_max_ret2 and v144 < 64)) do
        local u145 = u137[u138];
        u137[u138] = false;
        u138 = u138 + 1;
        v144 = v144 + 1;
        local npc = u145.npc;
        u145.queued = false;

        if npc._pathRunInFlight == u145 and (npc.Model and (npc.Model.Parent and (npc.Pathfinder == u145.pathfinder and (npc._moveToken == u145.token and npc._pathTarget == u145.target)))) then
            v143 = v143 + 1;
            u139 = u139 + 1;
            task.defer(function() -- Line: 624
                -- upvalues: npc (copy), u145 (copy), NWBConfig (ref), u137 (ref), tryDoorway (ref), getClearGroundPosition (ref), u47 (ref), u139 (ref)
                local function current() -- Line: 625
                    -- upvalues: npc (ref), u145 (ref)
                    local v146;

                    if npc._pathRunInFlight == u145 then
                        v146 = npc.Model and npc.Model.Parent;

                        if v146 then
                            if npc.Pathfinder == u145.pathfinder and npc._moveToken == u145.token then
                                v146 = npc._pathTarget == u145.target;
                            else
                                v146 = false;
                            end;
                        end;
                    else
                        v146 = false;
                    end;

                    return v146;
                end;

                local v147 = true;
                local v148;

                if npc._pathRunInFlight == u145 then
                    v148 = npc.Model and npc.Model.Parent;

                    if v148 then
                        if npc.Pathfinder == u145.pathfinder and npc._moveToken == u145.token then
                            v148 = npc._pathTarget == u145.target;
                        else
                            v148 = false;
                        end;
                    end;
                else
                    v148 = false;
                end;

                if v148 then
                    v147 = pcall(function() -- Line: 631
                        -- upvalues: u145 (ref), npc (ref), NWBConfig (ref), u137 (ref), tryDoorway (ref), getClearGroundPosition (ref), u47 (ref)
                        if u145.pathfinder.InAir and npc.Humanoid.FloorMaterial == Enum.Material.Air then
                            local os_clock_ret = os.clock();
                            u145.airSince = u145.airSince or os_clock_ret;

                            if os_clock_ret - u145.airSince >= (NWBConfig.TacticalAI.NavigationNoProgressSeconds or 1.45) then
                                u145.retryAfterRun = true;

                                return;
                            end;

                            u145.queued = true;
                            task.delay(0.12, function() -- Line: 643
                                -- upvalues: npc (ref), u145 (ref), u137 (ref)
                                if npc._pathRunInFlight ~= u145 then
                                    return;
                                end;

                                local v149;

                                if npc._pathRunInFlight == u145 then
                                    v149 = npc.Model and npc.Model.Parent;

                                    if v149 then
                                        if npc.Pathfinder == u145.pathfinder and npc._moveToken == u145.token then
                                            v149 = npc._pathTarget == u145.target;
                                        else
                                            v149 = false;
                                        end;
                                    end;
                                else
                                    v149 = false;
                                end;

                                if v149 then
                                    u137[#u137 + 1] = u145;

                                    return;
                                end;

                                npc._pathRunInFlight = nil;
                            end);

                            return;
                        end;

                        u145.pathfinder:Stop();
                        local v150;

                        if npc._pathRunInFlight == u145 then
                            v150 = npc.Model and npc.Model.Parent;

                            if v150 then
                                if npc.Pathfinder == u145.pathfinder and npc._moveToken == u145.token then
                                    v150 = npc._pathTarget == u145.target;
                                else
                                    v150 = false;
                                end;
                            end;
                        else
                            v150 = false;
                        end;

                        if not v150 then
                            return;
                        end;

                        if u145.pathfinder.InAir and npc.Humanoid.FloorMaterial ~= Enum.Material.Air then
                            u145.pathfinder.InAir = false;
                        end;

                        u145.pathfinder.Speed = math.max(npc.Humanoid.WalkSpeed, 1);
                        local target = u145.target;
                        local Position = npc.Root.Position;
                        local v151 = target - Position;
                        npc._pathSegmentTarget = nil;
                        npc._doorRoute = nil;

                        if u145.tryDoor or u145.nearDoor then
                            if tryDoorway(npc, u145.target) then
                                return;
                            end;

                            if u145.tryDoor then
                                npc.Humanoid.Jump = true;
                            end;
                        end;

                        if v151.Magnitude > 1800 then
                            local v152 = v151.Unit * (600 - math.clamp(npc.MoveRetries or 0, 0, 2) * 200);
                            local v153 = {};

                            for i = 3, 1, -1 do
                                local v154 = getClearGroundPosition(npc, Position + v152 * i, v153);

                                if v154 and not (u47 and (npc.CompanyOwner and not u47(npc.CompanyOwner, v154, 2))) then
                                    npc._pathSegmentTarget = v154;
                                    break;
                                end;

                                local _ = i;
                            end;

                            if not npc._pathSegmentTarget then
                                error("No clear waypoint for long order");
                            end;

                            target = npc._pathSegmentTarget;
                        end;

                        u145.running = true;
                        u145.pathfinder:Run(target);
                        local v155;

                        if npc._pathRunInFlight == u145 then
                            v155 = npc.Model and npc.Model.Parent;

                            if v155 then
                                if npc.Pathfinder == u145.pathfinder and npc._moveToken == u145.token then
                                    v155 = npc._pathTarget == u145.target;
                                else
                                    v155 = false;
                                end;
                            end;
                        else
                            v155 = false;
                        end;

                        if v155 and not u145.retryAfterRun then
                            local Position2 = npc.Root.Position;
                            local v156 = Position2.X - u145.target.X;
                            local v157 = Position2.Z - u145.target.Z;
                            local math_sqrt_ret = math.sqrt(v156 * v156 + v157 * v157);
                            local os_clock_ret = os.clock();
                            npc._pathProgressPosition = Position2;
                            npc._pathProgressDistance = math_sqrt_ret;
                            npc._pathBestGoalDistance = math_sqrt_ret;
                            npc._pathProgressAt = os_clock_ret;
                            npc._pathGoalProgressAt = os_clock_ret;
                            npc._pathWaypointProgressAt = os_clock_ret;
                        end;
                    end);
                end;

                u139 = u139 - 1;
                u145.running = false;

                if v147 and u145.queued then
                    return;
                end;

                local v158 = not v147 or u145.retryAfterRun;

                if v158 then
                    if npc._pathRunInFlight == u145 then
                        v158 = npc.Model and npc.Model.Parent;

                        if v158 then
                            if npc.Pathfinder == u145.pathfinder and npc._moveToken == u145.token then
                                v158 = npc._pathTarget == u145.target;
                            else
                                v158 = false;
                            end;
                        end;
                    else
                        v158 = false;
                    end;
                end;

                if npc._pathRunInFlight == u145 then
                    npc._pathRunInFlight = nil;
                end;

                if v158 then
                    if not v147 and u145.onFailed then
                        u145.onFailed();

                        return;
                    end;

                    if npc._requestPathRetry then
                        npc._requestPathRetry(npc);

                        return;
                    end;

                    if u145.onFailed then
                        u145.onFailed();
                    end;
                end;
            end);
        elseif npc._pathRunInFlight == u145 then
            npc._pathRunInFlight = nil;
        end;
    end;

    if u138 > #u137 then
        table.clear(u137);
        u138 = 1;
    elseif u138 > 256 and u138 > #u137 / 2 then
        local v159 = {};

        for i = u138, #u137 do
            v159[#v159 + 1] = u137[i];
            local _ = i;
        end;

        u137 = v159;
        u138 = 1;
    end;

    if u140 <= os.clock() then
        u140 = os.clock() + 1;
        workspace:SetAttribute("NWB_PathJobsActive", u139);
        workspace:SetAttribute("NWB_PathJobsQueued", #u137 - u138 + 1);
    end;
end;

function u17.requestNpcPath(p160, p161, p162, p163, p164) -- Line: 733
    -- upvalues: u137 (ref)
    if p161 and p160._pathTarget == p161 then
        local _pathRunInFlight = p160._pathRunInFlight;

        if (not _pathRunInFlight or _pathRunInFlight.queued and _pathRunInFlight.token ~= p160._moveToken) and (p160.Pathfinder and (p160.Model and (p160.Model.Parent and p160.Humanoid))) then
            local _pathRunInFlight2 = p160._pathRunInFlight;

            if not _pathRunInFlight2 then
                _pathRunInFlight2 = {
                    queued = true,
                    npc = p160
                };
                p160._pathRunInFlight = _pathRunInFlight2;
                u137[#u137 + 1] = _pathRunInFlight2;
            end;

            local Pathfinder = p160.Pathfinder;
            _pathRunInFlight2.token = p160._moveToken;
            _pathRunInFlight2.pathfinder = Pathfinder;
            _pathRunInFlight2.airSince = nil;
            _pathRunInFlight2.nearDoor = p164;
            _pathRunInFlight2.target = p161;
            _pathRunInFlight2.onFailed = p162;
            _pathRunInFlight2.tryDoor = p163;

            return true;
        end;
    end;

    return false;
end;

local function rideBearing(p165, p166, p167, p168) -- Line: 750
    -- upvalues: GameSettings (copy)
    local _rideAt = p165._rideAt;
    local math_clamp_ret = math.clamp(p167 - (_rideAt or p167 - 0.05), 0, 0.15);
    local _rideHeading = p165._rideHeading;

    if not (_rideHeading and (_rideAt and p167 - _rideAt <= 0.36)) then
        local LookVector = p165.Root.CFrame.LookVector;
        local Vector3_new_ret = Vector3.new(LookVector.X, 0, LookVector.Z);

        if Vector3_new_ret.Magnitude > 0.01 then
            _rideHeading = Vector3_new_ret.Unit or p166;
        else
            _rideHeading = p166;
        end;

        p165._rideYaw = 0;
    end;

    local AssemblyLinearVelocity = p165.Root.AssemblyLinearVelocity;
    local v169 = math.sqrt(AssemblyLinearVelocity.X * AssemblyLinearVelocity.X + AssemblyLinearVelocity.Z * AssemblyLinearVelocity.Z) / GameSettings.CAVALRY_WALK_SPEED;
    local math_clamp_ret2 = math.clamp(v169, 0, 1);
    local Y = _rideHeading:Cross(p166).Y;
    local v170 = _rideHeading:Dot(p166);
    local math_clamp_ret3 = math.clamp(v170, -1, 1);
    local math_atan2_ret = math.atan2(Y, math_clamp_ret3);

    if math.abs(math_atan2_ret) > 3.02 then
        math_atan2_ret = math.abs(math_atan2_ret) * (p165._rideSide or 1);
    elseif math.abs(math_atan2_ret) > 0.05 then
        p165._rideSide = math.sign(math_atan2_ret);
    end;

    local math_rad_ret = math.rad(119 - math_clamp_ret2 * 65);
    local v171 = p165._rideYaw or 0;
    local v172 = v171 + (math.clamp(math_atan2_ret * 7, -math_rad_ret, math_rad_ret) - v171) * (1 - math.exp(math_clamp_ret * -12));
    local v173 = -math.abs(math_atan2_ret);
    local math_abs_ret = math.abs(math_atan2_ret);
    local math_clamp_ret4 = math.clamp(v172 * math_clamp_ret, v173, math_abs_ret);
    local Unit = CFrame.fromAxisAngle(Vector3.new(0, 1, 0), math_clamp_ret4):VectorToWorldSpace(_rideHeading).Unit;
    p165._rideHeading = Unit;
    p165._rideAt = p167;
    p165._rideYaw = v172;
    local math_clamp_ret5 = math.clamp((p168 or 40) / 18, 0.22, 1);
    local v174 = (math.abs(math_atan2_ret) - 0.14) / 1.25;
    local v175 = 1 - math.clamp(v174, 0, 1) * 0.87;

    return Unit, math.min(math_clamp_ret5, v175), math.abs(math_atan2_ret);
end;

local function steerMounted(p176, p177, p178) -- Line: 775
    -- upvalues: rideBearing (copy)
    if p178 < (p176._rideNext or 0) then
        return;
    end;

    p176._rideNext = p178 + 0.066;
    local Position = p176.Root.Position;
    local Vector3_new_ret = Vector3.new(p177.X - Position.X, 0, p177.Z - Position.Z);
    local Magnitude = Vector3_new_ret.Magnitude;

    if Magnitude < 0.1 then
        return;
    end;

    local v179, v180, v181 = rideBearing(p176, Vector3_new_ret / Magnitude, p178, Magnitude);
    p176._bendPace = v180;

    if p176._riderPass and p178 - p176._riderPass.tick < 0.3 then
        p176._ridingStraight = false;
        p176.Humanoid:Move(v179, false);

        return;
    end;

    if v181 < 0.055 then
        if not p176._ridingStraight or p178 - (p176._moveLastRefresh or 0) >= 7 then
            p176.Humanoid:MoveTo(p177);
            p176._moveLastRefresh = p178;
        end;

        p176._ridingStraight = true;

        return;
    end;

    p176._ridingStraight = false;
    p176.Humanoid:Move(v179, false);
end;

local function moveNpcTo(u182, p183, p184) -- Line: 797
    -- upvalues: u47 (ref), removeNavigationProbe (copy), NWBConfig (copy), steerMounted (copy), scheduleNavigationProbe (copy)
    if u182.IsFlagBearer and u182._detachedFlagTarget then
        p183 = u182._detachedFlagTarget;
        u182.RegimentTarget = p183;
        p184 = nil;
    end;

    if u47 and (u182.CompanyOwner and not u47(u182.CompanyOwner, p183, 2)) then
        return;
    end;

    local v185 = u182._usingPathfinder and u182._pathTarget or u182._moveTarget;

    if v185 and (u182.IsRegiment and (u182.RegimentTarget == p183 and not u182.IsFlagBearer) and 0.25 or 1.25) >= (v185 - p183).Magnitude then
        if u182._usingPathfinder then
            u182._pathOnReached = p184;

            return;
        end;

        u182._moveOnReached = p184;

        return;
    end;

    removeNavigationProbe(u182);
    u182._moveToken = (u182._moveToken or 0) + 1;
    local Humanoid = u182.Humanoid;

    if not Humanoid then
        return;
    end;

    Humanoid.AutoRotate = true;

    if u182._usingPathfinder and (u182.Pathfinder and (u182.Model and u182.Model.Parent)) then
        pcall(function() -- Line: 819
            -- upvalues: u182 (copy)
            u182.Pathfinder:Stop();
        end);
    end;

    u182._doorRoute = nil;
    u182._usingPathfinder = false;
    u182._pathTarget = nil;
    u182._pathOnReached = nil;
    u182._pathRetryScheduled = nil;
    u182._pathSegmentTarget = nil;
    u182._pathProgressPosition = nil;
    u182._pathObservedRoute = nil;
    u182._pathObservedIndex = nil;
    u182._pathWaypointProgressAt = nil;
    u182._pathProgressDistance = nil;
    u182._pathProgressAt = nil;
    u182._pathBestGoalDistance = nil;
    u182._pathGoalProgressAt = nil;
    u182._nextPathRetryAt = nil;
    local os_clock_ret = os.clock();
    u182._moveTarget = p183;
    u182._moveOnReached = p184;
    u182._moveLastCheckPos = u182.Root.Position;
    u182._moveLastGoalDistance = (u182.Root.Position - p183).Magnitude;
    u182._moveLastCheckTime = os_clock_ret + (u182.ShortId or 0) % 6 * 0.08;
    u182._moveLastRefresh = os_clock_ret;
    u182._moveObstacleProbeAt = os_clock_ret + (NWBConfig.TacticalAI.NavigationProbeBaseDelay or 0.12) + (u182.ShortId or 0) % 9 * (NWBConfig.TacticalAI.NavigationProbeStagger or 0.045);

    if u182.ClassKey == "Cavalry" then
        u182._ridingStraight = false;
        u182._rideNext = nil;
        steerMounted(u182, p183, os_clock_ret);
    else
        Humanoid:MoveTo(p183);
    end;

    scheduleNavigationProbe(u182);
end;

function u17.ridingStride(p186, p187, p188) -- Line: 845
    return (p187 >= 2.3 or p188 <= 8) and 1 or 1 - (p186 * 47 + p186 % 7 * 13) % 101 * 0.0012 * (math.clamp((p188 - 8) / 20, 0, 1) * math.clamp((2.3 - p187) / 1.3, 0, 1));
end;

local function updateNpcMovement(u189, p190) -- Line: 852
    -- upvalues: u47 (ref), cancelNpcMove (copy), removeNavigationProbe (copy), moveNpcTo (copy), NWBConfig (copy), steerMounted (copy), beginPathRecovery (copy)
    if workspace:GetAttribute("NWB_CinematicLock") == true then
        if u189.Humanoid then
            u189.Humanoid:Move(Vector3.new(0, 0, 0));
        end;

        return;
    end;

    local v191 = u189._usingPathfinder and u189._pathTarget or u189._moveTarget;

    if not v191 then
        return;
    end;

    if u47 and (u189.CompanyOwner and not u47(u189.CompanyOwner, v191, 2)) then
        cancelNpcMove(u189);

        if u189.Humanoid then
            u189.Humanoid:Move(Vector3.new(0, 0, 0));
        end;

        return;
    end;

    if not (u189.Root and (u189.Root.Parent and u189.Humanoid)) then
        cancelNpcMove(u189);

        return;
    end;

    local Position = u189.Root.Position;
    local v192 = Position.X - v191.X;
    local v193 = Position.Z - v191.Z;
    local v194 = u189.IsRegiment and not (u189.IsFlagBearer or u189._usingPathfinder);

    if v194 then
        if u189.RegimentTarget == v191 then
            v194 = not (u189._recoveringToFormationRally or (u189._isEnemyFlagCarrier or u189._friendlyFlagCarrier)) and not u189._goingForFlag;
        else
            v194 = false;
        end;
    end;

    local v195 = (v194 or u189.IsFlagBearer and u189.IsPacing and u189.RegimentTarget == v191) and 1.15 or 2.5;

    if v192 * v192 + v193 * v193 > v195 * v195 or math.abs(Position.Y - v191.Y) > 4 then
        local v196 = p190 or os.clock();

        if not u189._usingPathfinder then
            if u189.ClassKey == "Cavalry" then
                steerMounted(u189, v191, v196);
            elseif v196 - (u189._moveLastRefresh or 0) >= 7 then
                u189._moveLastRefresh = v196;
                u189.Humanoid:MoveTo(v191);
            end;

            if v196 < (u189._navigationJumpUntil or 0) then
                return;
            end;

            if v196 - (u189._moveLastCheckTime or 0) < 0.9 then
                return;
            end;

            local _moveLastCheckPos = u189._moveLastCheckPos;
            u189._moveLastCheckPos = Position;
            u189._moveLastCheckTime = v196;

            if u189.ClassKey == "Cavalry" and (u189._riderPass and (v196 - u189._riderPass.tick < 0.35 and _moveLastCheckPos)) then
                local v197 = Position.X - _moveLastCheckPos.X;
                local v198 = Position.Z - _moveLastCheckPos.Z;

                if v197 * v197 + v198 * v198 >= 0.42250000000000004 then
                    return;
                end;
            end;

            local Magnitude = Vector3.new(Position.X - v191.X, 0, Position.Z - v191.Z).Magnitude;
            local v199 = u189._moveLastGoalDistance or Magnitude;
            u189._moveLastGoalDistance = Magnitude;

            if v199 - Magnitude >= 0.65 then
                return;
            end;

            local _moveOnReached = u189._moveOnReached;

            if not beginPathRecovery(u189, v191, _moveOnReached, v196) then
                u189._moveTarget = v191;
                u189._moveOnReached = _moveOnReached;
                u189._moveLastCheckPos = Position;
                u189._moveLastCheckTime = v196;
            end;

            return;
        end;

        if u189._pathRunInFlight or u189._pathRetryScheduled then
            return;
        end;

        local _doorRoute = u189._doorRoute;

        if not _doorRoute then
            local Magnitude = Vector3.new(Position.X - v191.X, 0, Position.Z - v191.Z).Magnitude;
            local v200 = u189._pathProgressPosition or Position;
            local Magnitude2 = Vector3.new(Position.X - v200.X, 0, Position.Z - v200.Z).Magnitude;
            local v201 = u189._pathProgressDistance or Magnitude;
            local v202 = NWBConfig.TacticalAI.NavigationProgressDistance or 0.8;
            u189._pathGoalProgressAt = u189._pathGoalProgressAt or v196;
            u189._pathBestGoalDistance = u189._pathBestGoalDistance or Magnitude;

            if v202 <= (u189._pathBestGoalDistance or Magnitude) - Magnitude then
                u189._pathBestGoalDistance = Magnitude;
                u189._pathGoalProgressAt = v196;
            end;

            local Pathfinder = u189.Pathfinder;
            local v203;

            if Pathfinder then
                v203 = Pathfinder.Route;
            else
                v203 = Pathfinder;
            end;

            local v204 = Pathfinder and Pathfinder.Index or 0;

            if v203 ~= u189._pathObservedRoute or (u189._pathObservedIndex or 0) < v204 then
                u189._pathObservedRoute = v203;
                u189._pathObservedIndex = v204;
                u189._pathWaypointProgressAt = v196;
            end;

            local v205 = v196 - math.max(u189._pathGoalProgressAt or v196, u189._pathWaypointProgressAt or (u189._pathGoalProgressAt or v196)) >= 8;

            if v205 or v202 > Magnitude2 and v202 > v201 - Magnitude then
                if (v205 or v196 - (u189._pathProgressAt or v196) >= (NWBConfig.TacticalAI.NavigationNoProgressSeconds or 1.45)) and (u189._nextPathRetryAt or 0) <= v196 then
                    u189._pathProgressAt = v196;
                    u189._pathBestGoalDistance = Magnitude;
                    u189._pathGoalProgressAt = v196;
                    u189._nextPathRetryAt = v196 + (NWBConfig.TacticalAI.NavigationRetryCooldown or 0.35);

                    if u189._requestPathRetry then
                        u189._requestPathRetry(u189);
                    end;
                end;

                return;
            end;

            u189._pathProgressPosition = Position;
            u189._pathProgressDistance = Magnitude;
            u189._pathProgressAt = v196;

            return;
        end;

        local v206 = Position - (_doorRoute.entry or _doorRoute.exit);

        if v206.X * v206.X + v206.Z * v206.Z > 1.21 or math.abs(v206.Y) > 4 then
            if _doorRoute.expires <= v196 then
                u189._doorRoute = nil;
                u189.Humanoid:Move(Vector3.new(0, 0, 0));

                if u189._requestPathRetry then
                    u189._requestPathRetry(u189);
                end;
            end;

            return;
        end;

        if _doorRoute.entry then
            _doorRoute.entry = nil;
            u189.Humanoid:MoveTo(_doorRoute.exit);

            return;
        end;

        local _pathOnReached = u189._pathOnReached;
        u189._doorRoute = nil;
        u189._usingPathfinder = false;
        u189._pathTarget = nil;
        u189._pathOnReached = nil;
        u189._pathRetryScheduled = nil;
        u189._pathSegmentTarget = nil;
        u189._pathProgressPosition = nil;
        u189._pathObservedRoute = nil;
        u189._pathObservedIndex = nil;
        u189._pathWaypointProgressAt = nil;
        u189._pathProgressDistance = nil;
        u189._pathProgressAt = nil;
        u189._pathBestGoalDistance = nil;
        u189._pathGoalProgressAt = nil;
        u189._nextPathRetryAt = nil;
        moveNpcTo(u189, v191, _pathOnReached);

        return;
    end;

    removeNavigationProbe(u189);
    u189._moveObstacleProbeAt = nil;
    u189._bendPace = nil;
    u189._ridingStraight = false;
    local v207 = u189._usingPathfinder == true;
    local v208 = v207 and u189._pathOnReached or u189._moveOnReached;

    if v207 and (u189.Pathfinder and (u189.Model and u189.Model.Parent)) then
        pcall(function() -- Line: 888
            -- upvalues: u189 (copy)
            u189.Pathfinder:Stop();
        end);
    end;

    u189._moveTarget = nil;
    u189._moveOnReached = nil;
    u189._doorRoute = nil;
    u189._usingPathfinder = false;
    u189._pathTarget = nil;
    u189._pathOnReached = nil;
    u189._pathRetryScheduled = nil;
    u189._pathSegmentTarget = nil;
    u189._pathProgressPosition = nil;
    u189._pathObservedRoute = nil;
    u189._pathObservedIndex = nil;
    u189._pathWaypointProgressAt = nil;
    u189._pathProgressDistance = nil;
    u189._pathProgressAt = nil;
    u189._pathBestGoalDistance = nil;
    u189._pathGoalProgressAt = nil;
    u189._nextPathRetryAt = nil;
    u189.MoveRetries = 0;

    if v208 then
        v208();

        return;
    end;

    if u189.IsRegiment and u189.RegimentFacing then
        u189.Humanoid:Move(Vector3.new(0, 0, 0));
        u189.Humanoid.AutoRotate = false;
        local Vector3_new_ret = Vector3.new(u189.RegimentFacing.X, 0, u189.RegimentFacing.Z);

        if Vector3_new_ret.Magnitude > 0.01 then
            local Position2 = u189.Root.Position;
            u189.Root.CFrame = CFrame.lookAt(Position2, Position2 + Vector3_new_ret.Unit);
        end;
    end;
end;

local function stepNpcNavigationProbes() -- Line: 1017
    -- upvalues: stepPathJobs (copy), u75 (copy), removeNavigationProbe (copy), cancelNpcMove (copy), u47 (ref), isDirectRouteBlocked (copy), NWBTraversal (copy), NWBConfig (copy), getMovementExclusions (copy), beginPathRecovery (copy), scheduleNavigationProbe (copy)
    if workspace:GetAttribute("NWB_CinematicLock") == true then
        return;
    end;

    stepPathJobs();

    if #u75 == 0 then
        return;
    end;

    local os_clock_ret = os.clock();
    local v209 = 0;

    while true do
        local v210;

        while true do
            local v211, v212, v213;

            repeat
                if #u75 <= 0 or v209 >= 64 then
                    return;
                end;

                v213 = os.clock();

                if v209 > 0 and v213 - os_clock_ret >= 0.003 then
                    break;
                end;

                local v214 = u75[1];

                if v213 < v214.due then
                    break;
                end;

                v210 = v214.npc;
                v212 = v214.target;
                v211 = v214.token;
                removeNavigationProbe(v210);
                v209 = v209 + 1;
            until v210._moveToken == v211 and (v210._moveTarget == v212 and (not v210._usingPathfinder and v210._moveObstacleProbeAt));

            v210._moveObstacleProbeAt = nil;

            if not (v210.Root and (v210.Root.Parent and (v210.Model and (v210.Model.Parent and (v210.Humanoid and not (v210._dying or v210.Health ~= nil and v210.Health <= 0)))))) then
                break;
            end;

            if u47 and (v210.CompanyOwner and not u47(v210.CompanyOwner, v212, 2)) then
                cancelNpcMove(v210);
                v210.Humanoid:Move(Vector3.new(0, 0, 0));
            else
                local Position = v210.Root.Position;
                local v215 = Position.X - v212.X;
                local v216 = Position.Z - v212.Z;

                if v215 * v215 + v216 * v216 > 6.25 then
                    local v217, v218 = isDirectRouteBlocked(v210, v212);

                    if v217 then
                        local TryLowFence = NWBTraversal.TryLowFence;
                        local TacticalAI = NWBConfig.TacticalAI;
                        local _navigationRayParams = v210._navigationRayParams;

                        if not _navigationRayParams then
                            _navigationRayParams = RaycastParams.new();
                            _navigationRayParams.FilterType = Enum.RaycastFilterType.Exclude;
                            _navigationRayParams.FilterDescendantsInstances = getMovementExclusions(v210);
                            _navigationRayParams.IgnoreWater = true;
                            _navigationRayParams.RespectCanCollide = true;
                            v210._navigationRayParams = _navigationRayParams;
                        end;

                        if TryLowFence(v210, v212, v218, v213, TacticalAI, _navigationRayParams) then
                            if v210._moveTarget == v212 then
                                v210._moveObstacleProbeAt = v213 + (v210.ClassKey == "Cavalry" and 0.4 or (NWBConfig.TacticalAI.NavigationReprobeInterval or 0.75)) + (v210.ShortId or 0) % 5 * 0.025;
                                scheduleNavigationProbe(v210);
                            end;
                        else
                            if v218 then
                                if v218.Distance <= 4.5 then
                                    v218 = math.abs(v218.Normal.Y) <= 0.1;
                                else
                                    v218 = false;
                                end;
                            end;

                            if not (beginPathRecovery(v210, v212, v210._moveOnReached, v213, v218) or (v210.ClassKey ~= "Cavalry" or v210._moveTarget ~= v212)) then
                                v210._moveObstacleProbeAt = v213 + 0.25 + (v210.ShortId or 0) % 5 * 0.025;
                                scheduleNavigationProbe(v210);
                            end;
                        end;
                    elseif v210._moveTarget == v212 then
                        v210._moveObstacleProbeAt = v213 + (v210.ClassKey == "Cavalry" and 0.4 or (NWBConfig.TacticalAI.NavigationReprobeInterval or 0.75)) + (v210.ShortId or 0) % 5 * 0.025;
                        scheduleNavigationProbe(v210);
                    end;
                end;
            end;
        end;

        cancelNpcMove(v210);
    end;
end;

function u17.init(u219) -- Line: 1067
    -- upvalues: u47 (ref), u5 (copy), CommandContract (copy), ReplicatedStorage (copy), NWBConfig (copy), NpcConstants (copy), CommonFunctions (copy), Players (copy), u34 (ref), cancelNpcMove (copy), GameSettings (copy), u17 (copy), beginPathRecovery (copy), moveNpcTo (copy), CollectionService (copy), RegimentData (copy), NWBCombatRules (copy), NWBTraversal (copy), ArtilleryConfig (copy), getDeveloperPerkMultiplier (copy), RegimentFormation (copy), resolveFormationTarget (copy), u35 (ref), Server (copy), u4 (copy), OfficerWeapons (copy), isFiniteVector3 (copy), NewPlayerService (copy), npcSearchPhase (copy), NWBFormationCompaction (copy), scheduleNavigationProbe (copy), steerMounted (copy), MeleeSteering (copy), rideBearing (copy), updateNpcMovement (copy), stepNpcNavigationProbes (copy)
    local activeNpcs = u219.activeNpcs;
    local companies = u219.companies;
    local serverCanAttack = u219.serverCanAttack;
    local readyPlayers = u219.readyPlayers;
    local farLastSent = u219.farLastSent;
    local combatRayParams = u219.combatRayParams;
    local serverFocusFire = u219.serverFocusFire;
    local MatchManager = u219.MatchManager;
    u47 = MatchManager.isStagingPositionAllowed;
    local resolveDebugMeleeCompany = u219.resolveDebugMeleeCompany;
    local u220 = {};

    local function canShootForCompany(p221: any, p222: number) -- Line: 1081
        -- upvalues: companies (copy), u5 (ref), CommandContract (ref), serverCanAttack (copy), u220 (copy)
        if not (p221 and p222) then
            return true;
        end;

        local v223 = companies[p221] and companies[p221][p222];

        if u5 and (v223 and v223.fireDoctrine == CommandContract.FireDoctrines.HoldFire) then
            return false;
        end;

        local v224 = serverCanAttack[p221];

        if not v224 then
            local v225 = "owner:" .. tostring(p221) .. ":company:" .. tostring(p222);

            if not u220[v225] then
                warn("[NpcCombat] canShoot fallback to true (missing owner state): " .. v225);
                u220[v225] = true;
            end;

            return true;
        end;

        local v226 = v224[p222];

        if v226 ~= nil then
            return v226 == true;
        end;

        local v227 = "owner:" .. tostring(p221) .. ":company:" .. tostring(p222);

        if not u220[v227] then
            warn("[NpcCombat] canShoot fallback to true (missing company state): " .. v227);
            u220[v227] = true;
        end;

        return true;
    end;

    local NapoleonicWarsRojo = ReplicatedStorage:FindFirstChild("NapoleonicWarsRojo");

    if not NapoleonicWarsRojo then
        NapoleonicWarsRojo = Instance.new("Folder");
        NapoleonicWarsRojo.Name = "NapoleonicWarsRojo";
        NapoleonicWarsRojo.Parent = ReplicatedStorage;
    end;

    local function getOrCreateRemoteEvent(p228) -- Line: 1118
        -- upvalues: NapoleonicWarsRojo (ref)
        local v229 = NapoleonicWarsRojo:FindFirstChild(p228);

        if v229 and v229:IsA("RemoteEvent") then
            return v229;
        end;

        if v229 then
            v229:Destroy();
        end;

        local RemoteEvent = Instance.new("RemoteEvent");
        RemoteEvent.Name = p228;
        RemoteEvent.Parent = NapoleonicWarsRojo;

        return RemoteEvent;
    end;

    local StrengthStatus = NapoleonicWarsRojo:FindFirstChild("StrengthStatus");

    if not (StrengthStatus and StrengthStatus:IsA("RemoteEvent")) then
        if StrengthStatus then
            StrengthStatus:Destroy();
        end;

        StrengthStatus = Instance.new("RemoteEvent");
        StrengthStatus.Name = "StrengthStatus";
        StrengthStatus.Parent = NapoleonicWarsRojo;
    end;

    local FlagCaptureProgress = NapoleonicWarsRojo:FindFirstChild("FlagCaptureProgress");

    if not (FlagCaptureProgress and FlagCaptureProgress:IsA("RemoteEvent")) then
        if FlagCaptureProgress then
            FlagCaptureProgress:Destroy();
        end;

        FlagCaptureProgress = Instance.new("RemoteEvent");
        FlagCaptureProgress.Name = "FlagCaptureProgress";
        FlagCaptureProgress.Parent = NapoleonicWarsRojo;
    end;

    local FlagGuardStatus = NapoleonicWarsRojo:FindFirstChild("FlagGuardStatus");

    if not (FlagGuardStatus and FlagGuardStatus:IsA("RemoteEvent")) then
        if FlagGuardStatus then
            FlagGuardStatus:Destroy();
        end;

        FlagGuardStatus = Instance.new("RemoteEvent");
        FlagGuardStatus.Name = "FlagGuardStatus";
        FlagGuardStatus.Parent = NapoleonicWarsRojo;
    end;

    local u230 = NWBConfig.FeatureFlags.FlagGuardSystem and workspace:GetAttribute("NWB_RuleFlagGuards") ~= false;
    local u231 = NWBConfig.FeatureFlags.SuppressionStates and workspace:GetAttribute("NWB_RuleSuppression") ~= false;
    local u232 = workspace:GetAttribute("NWB_RuleMomentum") ~= false;
    local u233 = NWBConfig.FeatureFlags.TerrainEffects and workspace:GetAttribute("NWB_RuleTerrainEffects") ~= false;
    workspace:GetAttributeChangedSignal("NWB_RuleFlagGuards"):Connect(function() -- Line: 1142
        -- upvalues: u230 (ref), NWBConfig (ref)
        local v234 = NWBConfig.FeatureFlags.FlagGuardSystem and workspace:GetAttribute("NWB_RuleFlagGuards") ~= false;
        u230 = v234;
    end);
    workspace:GetAttributeChangedSignal("NWB_RuleSuppression"):Connect(function() -- Line: 1146
        -- upvalues: u231 (ref), NWBConfig (ref)
        local v235 = NWBConfig.FeatureFlags.SuppressionStates and workspace:GetAttribute("NWB_RuleSuppression") ~= false;
        u231 = v235;
    end);
    workspace:GetAttributeChangedSignal("NWB_RuleMomentum"):Connect(function() -- Line: 1150
        -- upvalues: u232 (ref)
        u232 = workspace:GetAttribute("NWB_RuleMomentum") ~= false;
    end);
    workspace:GetAttributeChangedSignal("NWB_RuleTerrainEffects"):Connect(function() -- Line: 1153
        -- upvalues: u233 (ref), NWBConfig (ref)
        local v236 = NWBConfig.FeatureFlags.TerrainEffects and workspace:GetAttribute("NWB_RuleTerrainEffects") ~= false;
        u233 = v236;
    end);
    local spawnNpc = u219.spawnNpc;
    local syncCompanies = u219.syncCompanies;
    local getYaw = u219.getYaw;
    local u237 = NpcConstants;
    local RaycastParams_new_ret = RaycastParams.new();
    RaycastParams_new_ret.FilterType = Enum.RaycastFilterType.Exclude;

    local function updateGroundFilter() -- Line: 1169
        -- upvalues: RaycastParams_new_ret (copy)
        local v238 = {};
        local Npc_Registry_Server = workspace:FindFirstChild("Npc_Registry_Server");
        local Npc_Registry = workspace:FindFirstChild("Npc_Registry");

        if Npc_Registry_Server then
            table.insert(v238, Npc_Registry_Server);
        end;

        if Npc_Registry then
            table.insert(v238, Npc_Registry);
        end;

        RaycastParams_new_ret.FilterDescendantsInstances = v238;
    end;

    updateGroundFilter();

    local function findGroundSpawn(p239: vector) -- Line: 1179
        -- upvalues: CommonFunctions (ref), RaycastParams_new_ret (copy)
        return CommonFunctions.Physics.snapToGround(p239, RaycastParams_new_ret.FilterDescendantsInstances) + Vector3.new(0, 3, 0);
    end;

    local u240 = {};
    local u241 = {};
    local u242 = {};
    local u243 = {};
    local u244 = NWBConfig.Performance.Adaptive or {};

    local function sendRelevantCombat(p245, p246, p247, p248) -- Line: 1192
        -- upvalues: u244 (copy), readyPlayers (copy)
        local ShortId = p245.ShortId;
        local v249 = tonumber(workspace:GetAttribute("NWB_ActiveNpcCount")) or 0;

        if (u244.CrowdedNpcCount or (1 / 0)) > v249 then
            for i in pairs(readyPlayers) do
                if i ~= p248 then
                    p246(i, ShortId, p247);
                end;
            end;

            return;
        end;

        local v250 = (u244.HeavyNpcCount or (1 / 0)) <= v249 and 350 or 450;
        local v251 = v250 * v250;
        local v252 = p245.Root and p245.Root.Position;

        for i in pairs(readyPlayers) do
            if i ~= p248 then
                if i == p245.CompanyOwner then
                    p246(i, ShortId, p247);
                else
                    local Character = i.Character;

                    if Character then
                        Character = Character:FindFirstChild("HumanoidRootPart");
                    end;

                    if Character and v252 then
                        local v253 = Character.Position - v252;

                        if v253:Dot(v253) <= v251 then
                            p246(i, ShortId, p247);
                        end;
                    end;
                end;
            end;
        end;
    end;

    function u219.contactList(p254, p255, p256, p257, p258, p259, p260, p261, p262) -- Line: 1227
        -- upvalues: u219 (copy), u242 (copy)
        local contacts = p254.contacts;

        if p258 and not (contacts and (contacts.stamp == p256 and contacts.revision == u219.contactRevision)) then
            return p254;
        end;

        if contacts then
            if contacts.stamp ~= nil and (contacts.stamp ~= p256 or contacts.revision ~= u219.contactRevision) then
                for _, v in contacts.areas do
                    table.clear(v);
                    table.insert(contacts.spare, v);
                end;

                table.clear(contacts.areas);
                table.clear(contacts.positions);
            end;
        else
            contacts = {
                areas = {},
                spare = {},
                positions = {}
            };
            p254.contacts = contacts;
        end;

        local contactRevision = u219.contactRevision;
        contacts.stamp = p256;
        contacts.revision = contactRevision;
        local math_floor_ret = math.floor(p255.X / 16);
        local math_floor_ret2 = math.floor(p255.Z / 16);
        local v263 = (math_floor_ret * 65536 + math_floor_ret2) * 7;
        local v264 = contacts.areas[v263];

        if p258 then
            if not v264 then
                return p254;
            end;

            if p257 then
                if contacts.first == p257 then
                    return contacts.areas[v263 + 1] or v264;
                end;

                if contacts.second == p257 then
                    return contacts.areas[v263 + 2] or v264;
                end;
            end;

            return v264;
        end;

        local v265 = 16;
        local v266;

        if v264 and (p259 and not p257) then
            if #v264 >= 64 and p260 <= 16 then
                math_floor_ret = math.floor(p255.X / 8);
                math_floor_ret2 = math.floor(p255.Z / 8);
                v263 = v263 + (math_floor_ret % 2 * 2 + 3 + math_floor_ret2 % 2);
                v266 = contacts.areas[v263];
                v265 = 8;
            else
                v266 = v264;
                v264 = p254;
            end;

            if v266 then
                local positions = contacts.positions;

                for _, v in ipairs(v266) do
                    local v267 = positions[v] - p255;

                    if v267:Dot(v267) <= p260 and v.Root then
                        p259(v, v267);
                    end;
                end;

                return nil, p260;
            end;
        else
            v266 = v264;
            v264 = p254;
        end;

        if not v266 then
            local v268 = table.remove(contacts.spare) or {};
            contacts.areas[v263] = v268;
            local v269 = math_floor_ret * v265 + v265 / 2;
            local v270 = math_floor_ret2 * v265 + v265 / 2;
            local v271 = v265 + 0.01;

            for _, v in ipairs(v264) do
                local Root = v.Root;

                if Root then
                    local v272 = contacts.positions[v];

                    if not v272 then
                        v272 = Root.Position;
                        contacts.positions[v] = v272;
                    end;

                    if math.abs(v272.X - v269) <= v271 and math.abs(v272.Z - v270) <= v271 then
                        v268[#v268 + 1] = v;

                        if p259 then
                            local v273 = v272 - p255;

                            if v273:Dot(v273) <= p260 then
                                p259(v, v273);
                            end;
                        elseif p261 and (not p257 or v.TeamName ~= p257) and (not p262 or (u242[v.ShortId] or 0) < p262) then
                            local v274 = v272 - p255;

                            if v274:Dot(v274) <= p260 then
                                local v275 = p261(v, v274);

                                if v275 then
                                    p260 = math.min(p260, v275 * v275 * 1.00001 + 1e-10);
                                end;
                            end;
                        end;
                    end;
                end;
            end;

            if p259 or p261 then
                return nil, p260;
            end;

            return v268;
        end;

        if not p257 or #v266 < 16 then
            return v266;
        end;

        if not contacts.first then
            contacts.first = p257;
        end;

        local v276;

        if contacts.first == p257 then
            v276 = v263 + 1;
        else
            if not contacts.second then
                contacts.second = p257;
            end;

            if contacts.second ~= p257 then
                return v266;
            end;

            v276 = v263 + 2;
        end;

        local v277 = contacts.areas[v276];

        if v277 then
            return v277;
        end;

        local v278 = table.remove(contacts.spare) or {};
        contacts.areas[v276] = v278;

        for _, v in ipairs(v266) do
            if v.TeamName ~= p257 then
                v278[#v278 + 1] = v;
            end;
        end;

        return v278;
    end;

    u219.rideSamples = setmetatable({}, {
        __mode = "k"
    });

    function u219.ridePositions() -- Line: 1342
        -- upvalues: u219 (copy)
        local v279 = time();

        if u219.rideStamp ~= v279 or u219.rideRevision ~= u219.contactRevision then
            table.clear(u219.rideSamples);
            local contactRevision = u219.contactRevision;
            u219.rideStamp = v279;
            u219.rideRevision = contactRevision;
        end;

        return u219.rideSamples;
    end;

    function u219.combatSide(p280, p281, p282, p283) -- Line: 1354
        if #p280 < 64 or not p281 then
            return p280;
        end;

        local combatSide = p280.combatSide;

        if not combatSide then
            combatSide = {
                a = {},
                b = {}
            };
            p280.combatSide = combatSide;
        end;

        if combatSide.stamp ~= p283 then
            if combatSide.stamp ~= nil then
                table.clear(combatSide.a);
                table.clear(combatSide.b);
            end;

            combatSide.stamp = p283;
            combatSide.first = p281;
            combatSide.second = nil;
            combatSide.mixed = false;

            for _, v in ipairs(p280) do
                local TeamName = v.TeamName;

                if TeamName == p281 then
                    combatSide.a[#combatSide.a + 1] = v;
                else
                    if not (TeamName and (not combatSide.second or TeamName == combatSide.second)) then
                        combatSide.mixed = true;
                        break;
                    end;

                    combatSide.second = TeamName;
                    combatSide.b[#combatSide.b + 1] = v;
                end;
            end;
        end;

        if combatSide.mixed then
            return p280;
        end;

        if p281 == combatSide.first then
            return p282 and combatSide.a or combatSide.b;
        end;

        if p281 == combatSide.second then
            return p282 and combatSide.b or combatSide.a;
        end;

        return p280;
    end;

    local function forEachNpcInRadius(p284, p285, p286, p287, p288, p289, p290, p291, p292) -- Line: 1386
        -- upvalues: u219 (copy), u240 (copy), u242 (copy)
        if not p284 then
            return;
        end;

        local v293;

        if p289 == "ride" then
            v293 = u219.ridePositions();
        else
            v293 = false;
        end;

        local v294 = p290 or p285 * p285;
        local math_floor_ret = math.floor((p284.X - p285) / 100);
        local math_floor_ret2 = math.floor((p284.X + p285) / 100);
        local math_floor_ret3 = math.floor((p284.Z - p285) / 100);
        local math_floor_ret4 = math.floor((p284.Z + p285) / 100);

        for i = math_floor_ret, math_floor_ret2 do
            local bit32_lshift_ret = bit32.lshift(i + 32768, 16);
            local _ = i;

            for i2 = math_floor_ret3, math_floor_ret4 do
                local v295 = u240[bit32.bor(bit32_lshift_ret, i2 + 32768)];
                local v296;

                if v295 then
                    if p288 and (p289 and (p285 > 8 and #v295 >= 64)) then
                        v295 = u219.combatSide(v295, p288, false, time());
                    end;

                    if v293 then
                        v296 = i2;

                        for _, v in ipairs(v295) do
                            if not p288 or v.TeamName ~= p288 then
                                local Root = v.Root;

                                if Root then
                                    local v297 = v293[Root];

                                    if not v297 then
                                        v297 = Root.Position;
                                        v293[Root] = v297;
                                    end;

                                    local v298 = v297 - p284;

                                    if v298:Dot(v298) <= v294 and (p286(v, v298, v297) == true and p287) then
                                        return;
                                    end;
                                end;
                            end;
                        end;
                    else
                        local v299, v300;
                        local v299, v300, v294, v296;
                        local v301 = 0;

                        while true do
                            if v301 == 0 then
                                v301 = -1;
                                v299 = nil;

                                if p289 and (p285 <= 8 and #v295 >= 32) then
                                    v301 = 2;
                                    continue;
                                end;

                                v300 = v295;
                                v301 = 1;
                                continue;
                            elseif v301 == 1 then
                                v301 = -1;

                                if p292 then
                                    v296 = i2;

                                    for _, v in ipairs(v300) do
                                        if (not p288 or v.TeamName ~= p288) and p292 > (u242[v.ShortId] or 0) then
                                            local Root = v.Root;

                                            if Root then
                                                local v302 = (v299 and v299[v] or Root.Position) - p284;

                                                if v302:Dot(v302) <= v294 then
                                                    local v303 = p286(v, v302);

                                                    if v303 then
                                                        v294 = math.min(v294, v303 * v303 * 1.00001 + 1e-10);
                                                    end;
                                                end;
                                            end;
                                        end;
                                    end;
                                else
                                    v296 = i2;

                                    for _, v in ipairs(v300) do
                                        if not p288 or v.TeamName ~= p288 then
                                            local Root = v.Root;

                                            if Root then
                                                local v304 = (v299 and v299[v] or Root.Position) - p284;

                                                if v304:Dot(v304) <= v294 then
                                                    local v305;

                                                    if p289 then
                                                        v305 = p286(v, v304);
                                                    else
                                                        v305 = p286(v);
                                                    end;

                                                    if v305 and p287 then
                                                        if p287 == "nearest" then
                                                            v294 = math.min(v294, v305 * v305 * 1.00001 + 1e-10);
                                                        elseif v305 == true then
                                                            return;
                                                        end;
                                                    end;
                                                end;
                                            end;
                                        end;
                                    end;
                                end;

                                v301 = 3;
                                continue;
                            elseif v301 == 2 then
                                v301 = -1;
                                local v306 = time();
                                local v307;

                                if p287 == "spacing" then
                                    v307 = p286;
                                else
                                    v307 = nil;
                                end;

                                local v308;

                                if p287 == "nearest" then
                                    v308 = p286;
                                else
                                    v308 = nil;
                                end;

                                local v309;
                                v300, v309 = u219.contactList(v295, p284, v306, p288, p291, v307, v294, v308, p292);

                                if v300 then
                                    if v300 ~= v295 then
                                        v299 = v295.contacts.positions;
                                    end;

                                    v301 = 1;
                                    continue;
                                end;

                                v294 = v309;
                                v296 = i2;
                                v301 = 3;
                                continue;
                            elseif v301 == 3 then
                                v301 = -1;
                                break;
                            else
                                break;
                            end;
                        end;
                    end;
                else
                    v296 = i2;
                end;
            end;
        end;
    end;

    local u310 = nil;
    local u311 = nil;
    local u312 = nil;
    local u313 = nil;

    function u219.mountedRally(p314, p315, p316) -- Line: 1499
        -- upvalues: activeNpcs (copy)
        local v317 = Vector3.new(0, 0, 0);
        local v318 = 0;

        for _, v in ipairs(p316.slots) do
            local v319 = activeNpcs[v];

            if v319 and (v319.CompanyOwner == p314 and (v319.CompanyIndex == p315 and not (v319._dying or (v319._pendingCompanySpawn or ((v319.Health or 0) <= 0 or not (v319.Root and v319.Root.Parent)))))) then
                v317 = v317 + v319.Root.Position;
                v318 = v318 + 1;
            end;
        end;

        if v318 > 0 then
            return v317 / v318;
        end;

        if p316._emptyRally and not (p316.isBroken or (p316._scatterCommitted or (p316._overrunScheduled or not (p316._rallyMap and (p316._rallyMap == workspace:FindFirstChild("game") and (p316._rallyGeneration == p316._spawnGeneration and not workspace:GetAttribute("MapLoading"))))))) then
            return p316._lastMountedRally;
        end;

        return nil;
    end;

    local function findReinforcementSpawn(p320, p321, p322, p323, p324) -- Line: 1518
        -- upvalues: RaycastParams_new_ret (copy), MatchManager (copy), activeNpcs (copy), forEachNpcInRadius (copy)
        local v325 = p321.classKey == "Cavalry";
        local v326 = v325 and (p322 and p322.Character) and p322.Character:FindFirstChild("HumanoidRootPart");
        p321._reinforcementSpreadSequence = (p321._reinforcementSpreadSequence or 0) + 1;
        local OverlapParams_new_ret = OverlapParams.new();
        OverlapParams_new_ret.FilterType = Enum.RaycastFilterType.Exclude;
        OverlapParams_new_ret.FilterDescendantsInstances = RaycastParams_new_ret.FilterDescendantsInstances;
        OverlapParams_new_ret.MaxParts = 32;
        local v327 = v325 and Vector3.new(4.5, 5.2, 10.5) or Vector3.new(2.4, 5.2, 2.4);
        local u328 = v325 and 7 or 2.25;

        for i = 1, v325 and 32 or 16 do
            local v329 = (p321._reinforcementSpreadSequence + i) * 2.3999632297;
            local v330;

            if v325 then
                v330 = (i - 1) * 0.5 + 9;
            else
                v330 = (i - 1) % 4 * 1.08 + 3.15;
            end;

            local v331 = math.cos(v329) * v330;
            local v332 = math.sin(v329) * v330;
            local Vector3_new_ret = Vector3.new(v331, 0, v332);
            local v333 = workspace:Raycast(p320 + Vector3_new_ret + Vector3.new(0, 8, 0), Vector3.new(0, -20, 0), RaycastParams_new_ret);
            local v334;

            if v333 and (v333.Normal.Y >= 0.65 and v333.Material ~= Enum.Material.Water) then
                local u335 = v333.Position + Vector3.new(0, 3, 0);

                if math.abs(u335.Y - p320.Y) > 4 then
                    v334 = i;
                else
                    local v336, u337, v338, v339, v340;

                    if v326 then
                        local v341 = u335 - v326.Position;

                        if v341.X ^ 2 + v341.Z ^ 2 < 196 then
                            v334 = i;
                        elseif v325 and (p322 and not MatchManager.isStagingPositionAllowed(p322, u335, 5)) then
                            v334 = i;
                        else
                            v336 = v325 and p321.anchorCF and p321.anchorCF.Rotation or CFrame.identity;
                            v334 = i;
                            u337 = true;

                            for _, v in workspace:GetPartBoundsInBox(CFrame.new(u335) * v336, v327, OverlapParams_new_ret) do
                                if v.CanCollide then
                                    u337 = false;
                                    break;
                                end;
                            end;

                            if u337 then
                                for _, v in p321.slots or {} do
                                    v338 = (p324 or activeNpcs)[v];

                                    if v338 and (v338.Root and v338.Health > 0) then
                                        v339 = v338.Root.Position - u335;

                                        if math.abs(v339.Y) < 4 then
                                            if v325 then
                                                v340 = v336:VectorToObjectSpace(v339);
                                            else
                                                v340 = v325;
                                            end;

                                            if v325 and (math.abs(v340.X) < u328 and math.abs(v340.Z) < 11) or v339.X * v339.X + v339.Z * v339.Z < u328 * u328 then
                                                u337 = false;
                                                break;
                                            end;
                                        end;
                                    end;
                                end;

                                if u337 then
                                    forEachNpcInRadius(u335, v325 and 8 or 2.5, function(p342) -- Line: 1559
                                        -- upvalues: u335 (copy), u328 (copy), u337 (ref)
                                        if p342.Health > 0 and (p342.Root and math.abs(p342.Root.Position.Y - u335.Y) < 4) then
                                            local v343 = p342.Root.Position - u335;

                                            if v343.X * v343.X + v343.Z * v343.Z < u328 * u328 then
                                                u337 = false;

                                                return true;
                                            end;
                                        end;
                                    end, true);

                                    if u337 then
                                        return u335;
                                    end;
                                end;
                            end;
                        end;
                    elseif v325 and (p322 and not MatchManager.isStagingPositionAllowed(p322, u335, 5)) then
                        v334 = i;
                    else
                        v336 = v325 and p321.anchorCF and p321.anchorCF.Rotation or CFrame.identity;
                        v334 = i;
                        u337 = true;

                        for _, v in workspace:GetPartBoundsInBox(CFrame.new(u335) * v336, v327, OverlapParams_new_ret) do
                            if v.CanCollide then
                                u337 = false;
                                break;
                            end;
                        end;

                        if u337 then
                            for _, v in p321.slots or {} do
                                v338 = (p324 or activeNpcs)[v];

                                if v338 and (v338.Root and v338.Health > 0) then
                                    v339 = v338.Root.Position - u335;

                                    if math.abs(v339.Y) < 4 then
                                        if v325 then
                                            v340 = v336:VectorToObjectSpace(v339);
                                        else
                                            v340 = v325;
                                        end;

                                        if v325 and (math.abs(v340.X) < u328 and math.abs(v340.Z) < 11) or v339.X * v339.X + v339.Z * v339.Z < u328 * u328 then
                                            u337 = false;
                                            break;
                                        end;
                                    end;
                                end;
                            end;

                            if u337 then
                                forEachNpcInRadius(u335, v325 and 8 or 2.5, function(p342) -- Line: 1559
                                    -- upvalues: u335 (copy), u328 (copy), u337 (ref)
                                    if p342.Health > 0 and (p342.Root and math.abs(p342.Root.Position.Y - u335.Y) < 4) then
                                        local v343 = p342.Root.Position - u335;

                                        if v343.X * v343.X + v343.Z * v343.Z < u328 * u328 then
                                            u337 = false;

                                            return true;
                                        end;
                                    end;
                                end, true);

                                if u337 then
                                    return u335;
                                end;
                            end;
                        end;
                    end;
                end;
            else
                v334 = i;
            end;
        end;

        return nil;
    end;

    u219.findReinforcementSpawn = findReinforcementSpawn;

    local function classifyMoraleState(p344, p345, p346) -- Line: 1572
        -- upvalues: NWBConfig (ref)
        if not p346 then
            p346 = NWBConfig.Suppression.States;
            p344 = math.clamp(p344 or 100, 0, 100);
            p345 = math.clamp(p345 or 0, 0, NWBConfig.Suppression.Maximum);
        end;

        return p344 <= p346.RoutingMorale and "ROUTING" or (p346.PinnedSuppression <= p345 and "PINNED" or ((p346.SuppressedSuppression <= p345 or p344 < p346.ShakenMorale) and "SUPPRESSED" or ((p346.ShakenSuppression <= p345 or p344 < p346.SteadyMorale) and "SHAKEN" or "STEADY")));
    end;

    local function sendFlagCaptureProgress(p347, p348, p349, p350, p351, p352) -- Line: 1588
        -- upvalues: Players (ref), u34 (ref), FlagCaptureProgress (copy)
        if p348 == "FLAG RECOVERED" or p348 == "ENEMY FLAG TAKEN" then
            if p349 then
                p349 = p349.CompanyOwner;
            end;

            if p349 and p349.Parent == Players then
                u34 = u34 + 1;
                FlagCaptureProgress:FireClient(p349, true, p348, 1, 0, u34);
            end;

            return;
        end;

        local v353;

        if p349 then
            v353 = p349.CompanyOwner;
        else
            v353 = p349;
        end;

        if not (v353 and (v353.Parent == Players and (p350 or p352 > 0 and p352 > p351))) then
            v353 = nil;
        end;

        local v354 = p347[p348];

        if v354 and not (v353 and (v354.player == v353 and v354.id == p349.ShortId)) then
            if v354.player.Parent == Players then
                FlagCaptureProgress:FireClient(v354.player, false, "", 0, 0, v354.token);
            end;

            p347[p348] = nil;
            v354 = nil;
        end;

        if not v353 then
            return;
        end;

        local os_clock_ret = os.clock();

        if v354 then
            if v354.guarded == p350 and os_clock_ret < v354.nextAt then
                return;
            end;
        else
            u34 = u34 + 1;
            v354 = {
                player = v353,
                id = p349.ShortId,
                token = u34
            };
            p347[p348] = v354;
        end;

        v354.guarded = p350;
        v354.nextAt = os_clock_ret + (p350 and 0.4 or 0.075);
        FlagCaptureProgress:FireClient(v353, true, p350 and "FLAG GUARDED" or (p348 == "_friendlyHud" and "RECOVER FLAG" or "TAKING ENEMY FLAG"), p350 and 0 or math.clamp(p351 / p352, 0, 1), p352, v354.token);
    end;

    local u355 = nil;

    local function u363(p356, p357) -- Line: 1621
        -- upvalues: companies (copy), sendFlagCaptureProgress (copy), activeNpcs (copy), cancelNpcMove (ref)
        local v358 = companies[p356] and companies[p356][p357];

        if not (v358 and v358.flagState) then
            return;
        end;

        local flagState = v358.flagState;
        sendFlagCaptureProgress(flagState, "_friendlyHud");
        sendFlagCaptureProgress(flagState, "_enemyHud");
        local v359 = {};

        if flagState.captureNpcs then
            for _, v in ipairs(flagState.captureNpcs) do
                table.insert(v359, v);
            end;
        end;

        if flagState.pickupNpcId then
            table.insert(v359, flagState.pickupNpcId);
        end;

        if flagState.holderNpcId then
            table.insert(v359, flagState.holderNpcId);
        end;

        for _, v in ipairs(v359) do
            local v360 = activeNpcs[v];

            if v360 then
                local v361;

                if v360._targetFlagOwner == p356 then
                    v361 = v360._targetFlagCompIdx == p357;
                else
                    v361 = false;
                end;

                local v362;

                if v360._carriedFlagOwner == p356 then
                    v362 = v360._carriedFlagCompIdx == p357;
                else
                    v362 = false;
                end;

                if v361 then
                    v360._goingForFlag = nil;
                    v360._targetFlagOwner = nil;
                    v360._targetFlagCompIdx = nil;
                end;

                if v362 then
                    v360._isEnemyFlagCarrier = false;
                    v360._friendlyFlagCarrier = false;
                    v360._carriedFlagOwner = nil;
                    v360._carriedFlagCompIdx = nil;
                end;

                if v362 or v361 and not v360._carriedFlagOwner then
                    cancelNpcMove(v360);
                end;
            end;
        end;
    end;

    local u364 = nil;
    local u365 = nil;

    local function u367(p366) -- Line: 1668
        -- upvalues: u242 (copy)
        return u242[p366] or 0;
    end;

    local function getRangedTargetCount(p368) -- Line: 1672
        -- upvalues: u243 (copy)
        return u243[p368] or 0;
    end;

    local function getCompanyMaximumStrength(p369) -- Line: 1676
        -- upvalues: GameSettings (ref)
        if p369 then
            p369 = p369.classKey;
        end;

        return GameSettings.GetClassMaxTickets(p369);
    end;

    local u370 = 0;
    local u371 = 0;

    local function recordObjectiveSupport(p372, p373, p374) -- Line: 1694
        local v375;

        if p373 then
            v375 = p373.CompanyOwner;
        else
            v375 = p373;
        end;

        if p373 then
            p373 = p373.CompanyIndex;
        end;

        if not (p372 and (v375 and (p373 and (p374 or 0) > 0))) then
            return;
        end;

        local os_clock_ret = os.clock();
        p372._objectiveSupport = p372._objectiveSupport or {};
        local string_format_ret = string.format("%d:%d", v375.UserId, p373);
        local v376 = p372._objectiveSupport[string_format_ret];

        if not v376 or os_clock_ret - (v376.lastAt or 0) > 20 then
            v376 = {
                damage = 0,
                player = v375,
                companyIndex = p373
            };
            p372._objectiveSupport[string_format_ret] = v376;
        end;

        v376.damage = v376.damage + p374;
        v376.lastAt = os_clock_ret;
    end;

    function u219.noteBreakKill(p377, p378, p379, p380) -- Line: 1717
        -- upvalues: GameSettings (ref), Players (ref), companies (copy)
        if p378.isBroken and GameSettings.IsFlaglessClass(p378.classKey) or ((p378.rushTimer or 0) > 0 or not (p379 and (p377 and (p379 ~= p377 and (p379.Parent == Players and (p377.Team and (p379.Team and p379.Team ~= p377.Team))))))) then
            return;
        end;

        local v381 = companies[p379] and companies[p379][p380];

        if not v381 or p379:GetAttribute("IsSpectator") == true then
            return;
        end;

        local _breakKills = p378._breakKills;

        if not _breakKills then
            _breakKills = {
                order = 0,
                byLine = {}
            };
            p378._breakKills = _breakKills;
        end;

        local v382 = _breakKills.byLine[v381];

        if not v382 then
            v382 = {
                kills = 0,
                who = p379,
                index = p380,
                team = p379.Team
            };
            _breakKills.byLine[v381] = v382;
        end;

        _breakKills.order = _breakKills.order + 1;
        v382.kills = v382.kills + 1;
        v382.reached = _breakKills.order;
    end;

    function u219.topObjectiveLine(u383, p384, p385, p386, p387) -- Line: 1734
        -- upvalues: Players (ref), companies (copy)
        local u388 = p387 or u383.Team;
        local _breakKills = p384._breakKills;

        local function eligible(p389, p390) -- Line: 1737
            -- upvalues: u383 (copy), Players (ref), u388 (copy), companies (ref)
            local v391;

            if p389 then
                if p389 == u383 or p389.Parent ~= Players then
                    v391 = false;
                else
                    v391 = p389.Team and u388;

                    if v391 then
                        if p389.Team == u388 or p389:GetAttribute("IsSpectator") == true then
                            v391 = false;
                        else
                            v391 = companies[p389] and companies[p389][p390];
                        end;
                    end;
                end;
            else
                v391 = p389;
            end;

            return v391;
        end;

        local v392 = nil;

        if _breakKills then
            for i, v in _breakKills.byLine do
                local who = v.who;
                local index = v.index;
                local v393;

                if who then
                    if who == u383 or who.Parent ~= Players then
                        v393 = false;
                    else
                        v393 = who.Team;

                        if v393 then
                            if u388 then
                                if who.Team == u388 or who:GetAttribute("IsSpectator") == true then
                                    v393 = false;
                                else
                                    v393 = companies[who] and companies[who][index];
                                end;
                            else
                                v393 = u388;
                            end;
                        end;
                    end;
                else
                    v393 = who;
                end;

                if v393 == i and (v.who.Team == v.team and not (v392 and (v.kills <= v392.kills and (v.kills ~= v392.kills or v.reached >= v392.reached)))) then
                    v392 = v;
                end;
            end;
        end;

        if v392 then
            return v392.who, v392.index;
        end;

        if p385 then
            if p385 == u383 or p385.Parent ~= Players then
                u388 = false;
            else
                local Team = p385.Team;

                if Team then
                    if u388 then
                        if p385.Team == u388 or p385:GetAttribute("IsSpectator") == true then
                            u388 = false;
                        else
                            u388 = companies[p385] and companies[p385][p386];
                        end;
                    end;
                else
                    u388 = Team;
                end;
            end;
        else
            u388 = p385;
        end;

        if not u388 then
            p385 = nil;
            p386 = nil;
        end;

        return p385, p386;
    end;

    function u219.creditBreak(p394, p395, p396, p397, p398) -- Line: 1753
        -- upvalues: u219 (copy), GameSettings (ref), MatchManager (copy)
        local v399, v400 = u219.topObjectiveLine(p394, p396, p397, p398);

        if GameSettings.IsFlaglessClass(p396.classKey) then
            p396._breakKills = nil;
        end;

        p396._objectiveSupport = nil;
        MatchManager.onCompanyBroke(p394, p395, v399, v400);
    end;

    local function collectObjectiveSupport(p401, p402, p403, p404) -- Line: 1761
        -- upvalues: activeNpcs (copy)
        if not (p401 and p402) then
            return nil;
        end;

        local os_clock_ret = os.clock();
        local v405 = p401._objectiveSupport or {};
        local v406 = 0;

        for i, v in pairs(v405) do
            if v.player and os_clock_ret - (v.lastAt or 0) <= 20 then
                v406 = v406 + math.max(0, v.damage or 0);
            else
                v405[i] = nil;
            end;
        end;

        local v407 = {};

        if p404 then
            for _, v in pairs(activeNpcs) do
                local CompanyOwner = v.CompanyOwner;
                local CompanyIndex = v.CompanyIndex;

                if CompanyOwner and (CompanyIndex and (CompanyOwner ~= p402 or CompanyIndex ~= p403)) and (CompanyOwner.Team == p402.Team and (v.Health > 0 and (v.Root and (v.Root.Position - p404).Magnitude <= 30))) then
                    local string_format_ret = string.format("%d:%d", CompanyOwner.UserId, CompanyIndex);
                    local v408 = v407[string_format_ret];

                    if not v408 then
                        v408 = {
                            count = 0,
                            player = CompanyOwner,
                            companyIndex = CompanyIndex
                        };
                        v407[string_format_ret] = v408;
                    end;

                    v408.count = v408.count + 1;
                end;
            end;
        end;

        local v409 = {};

        for i, v in pairs(v405) do
            local player = v.player;
            local math_max_ret = math.max(0, v.damage or 0);

            if player ~= p402 and (player.Team == p402.Team and (math_max_ret >= 200 and (v406 > 0 and (math_max_ret / v406 or 0) or 0) >= 0.2)) then
                v409[i] = {
                    player = player,
                    companyIndex = v.companyIndex,
                    weight = math_max_ret
                };
            end;
        end;

        for i, v in pairs(v407) do
            if v.count >= 3 then
                local v410 = v409[i];

                if not v410 then
                    v410 = {
                        weight = 0,
                        player = v.player,
                        companyIndex = v.companyIndex
                    };
                    v409[i] = v410;
                end;

                v410.weight = v410.weight + v.count * 200;
            end;
        end;

        p401._objectiveSupport = nil;
        local v411 = {};

        for _, v in pairs(v409) do
            table.insert(v411, v);
        end;

        return #v411 > 0 and v411 and v411 or nil;
    end;

    local function refreshObjectiveSupportStatus() -- Line: 1843
        -- upvalues: u370 (ref), companies (copy)
        local os_clock_ret = os.clock();

        if os_clock_ret < u370 then
            return;
        end;

        u370 = os_clock_ret + 0.25;
        local u412 = {};

        for i, v in pairs(companies) do
            local v413 = {};
            u412[i] = v413;

            for i2 in pairs(v) do
                v413[i2] = {
                    units = 0,
                    role = "",
                    percent = 0
                };
            end;
        end;

        local function mark(p414, p415, p416, p417, p418) -- Line: 1861
            -- upvalues: u412 (copy)
            local v419 = u412[p414];

            if v419 then
                v419 = v419[p415];
            end;

            if not v419 then
                return;
            end;

            if v419.units < p416 or p416 == v419.units and v419.percent < p418 then
                v419.units = p416;
                v419.role = p417;
                v419.percent = p418;
            end;
        end;

        for _, v in pairs(companies) do
            for _, v2 in pairs(v) do
                local lastAttackerPlayer = v2.lastAttackerPlayer;
                local lastAttackerCompIdx = v2.lastAttackerCompIdx;
                local v420;

                if lastAttackerPlayer then
                    v420 = lastAttackerPlayer.Team;
                else
                    v420 = lastAttackerPlayer;
                end;

                local _objectiveSupport = v2._objectiveSupport;

                if lastAttackerPlayer and (lastAttackerCompIdx and (v420 and _objectiveSupport)) then
                    local v421 = 0;
                    local v422 = {};

                    for i, v3 in pairs(_objectiveSupport) do
                        local player = v3.player;

                        if player and os_clock_ret - (v3.lastAt or 0) <= 20 then
                            local math_max_ret = math.max(0, v3.damage or 0);
                            v421 = v421 + math_max_ret;
                            table.insert(v422, {
                                player = player,
                                companyIndex = v3.companyIndex,
                                damage = math_max_ret
                            });
                        else
                            _objectiveSupport[i] = nil;
                        end;
                    end;

                    if v421 > 0 then
                        local v423 = {};
                        local v424 = 0;

                        for _, v3 in ipairs(v422) do
                            if v3.player ~= lastAttackerPlayer and (v3.player.Team == v420 and (v3.damage >= 200 and v3.damage / v421 >= 0.2)) then
                                table.insert(v423, v3);
                                v424 = v424 + v3.damage;
                            end;
                        end;

                        if #v423 ~= 0 and v424 > 0 then
                            local v425 = #v423 + 1;
                            local v426 = u412[lastAttackerPlayer];

                            if v426 then
                                v426 = v426[lastAttackerCompIdx];
                            end;

                            if v426 and (v426.units < v425 or v425 == v426.units and v426.percent < 67) then
                                v426.units = v425;
                                v426.role = "PRIMARY";
                                v426.percent = 67;
                            end;

                            for _, v3 in ipairs(v423) do
                                local math_floor_ret = math.floor(33 * v3.damage / v424 + 0.5);
                                local math_max_ret = math.max(1, math_floor_ret);
                                local companyIndex = v3.companyIndex;
                                local v427 = u412[v3.player];

                                if v427 then
                                    v427 = v427[companyIndex];
                                end;

                                if v427 then
                                    if v427.units < v425 or v425 == v427.units and v427.percent < math_max_ret then
                                        v427.units = v425;
                                        v427.role = "SUPPORT";
                                        v427.percent = math_max_ret;
                                    end;
                                end;
                            end;
                        end;
                    end;
                end;
            end;
        end;

        for i, v in pairs(u412) do
            local v428 = i;

            for i2, v2 in pairs(v) do
                local v429 = "NWB_Company" .. tostring(i2) .. "_";

                if v428:GetAttribute(v429 .. "SupportedUnits") ~= v2.units then
                    v428:SetAttribute(v429 .. "SupportedUnits", v2.units);
                end;

                if v428:GetAttribute(v429 .. "SupportRole") ~= v2.role then
                    v428:SetAttribute(v429 .. "SupportRole", v2.role);
                end;

                if v428:GetAttribute(v429 .. "SupportPercent") ~= v2.percent then
                    v428:SetAttribute(v429 .. "SupportPercent", v2.percent);
                end;
            end;
        end;
    end;

    local function getCompanyStrengthRatio(p430) -- Line: 1949
        -- upvalues: GameSettings (ref)
        if not p430 then
            return 0;
        end;

        if (p430.rushTimer or 0) > 0 then
            return 1;
        end;

        local v431 = p430.tickets or 0;

        if p430 then
            p430 = p430.classKey;
        end;

        local ClassMaxTickets = GameSettings.GetClassMaxTickets(p430);
        local v432 = v431 / math.max(ClassMaxTickets, 1);

        return math.clamp(v432, 0, 1);
    end;

    local function registerBrokenFlagRecoveryPressure(p433, p434, p435, p436) -- Line: 1955
        -- upvalues: companies (copy)
        if not (p433 and (p435 and p436)) then
            return;
        end;

        if p433 == p435 or p433.Team == p435.Team then
            return;
        end;

        local v437 = companies[p435] and companies[p435][p436];

        if not v437 then
            return;
        end;

        v437._brokenFlagRecoveryBlocks = v437._brokenFlagRecoveryBlocks or {};

        for _, v in ipairs(v437._brokenFlagRecoveryBlocks) do
            if v.owner == p433 and v.companyIndex == p434 then
                return;
            end;
        end;

        table.insert(v437._brokenFlagRecoveryBlocks, {
            owner = p433,
            companyIndex = p434
        });
    end;

    local function isAlmostBrokenRecoveryBlocked(p438) -- Line: 1973
        -- upvalues: NWBConfig (ref), GameSettings (ref), companies (copy), activeNpcs (copy)
        local v439;

        if p438 then
            v439 = p438._brokenFlagRecoveryBlocks;
        else
            v439 = p438;
        end;

        if not v439 or #v439 == 0 then
            return false;
        end;

        local v440 = NWBConfig.CompanyStrength.BrokenFlagPressureThreshold or 0.25;
        local v441;

        if p438 then
            if (p438.rushTimer or 0) > 0 then
                v441 = 1;
            else
                local v442 = p438.tickets or 0;

                if p438 then
                    p438 = p438.classKey;
                end;

                local ClassMaxTickets = GameSettings.GetClassMaxTickets(p438);
                local v443 = v442 / math.max(ClassMaxTickets, 1);
                v441 = math.clamp(v443, 0, 1);
            end;
        else
            v441 = 0;
        end;

        local v444 = false;

        for i = #v439, 1, -1 do
            local v445 = v439[i];
            local owner = v445.owner;
            local v446 = owner and companies[owner] and companies[owner][v445.companyIndex];
            local v447;

            if v446 and v446.isBroken then
                local flagState = v446.flagState;
                local v448 = flagState and (flagState.isEnemyHeld and flagState.holderNpcId) and activeNpcs[flagState.holderNpcId];
                local v449 = owner.Team and owner.Team.Name;
                local v450;

                if v448 then
                    if v448.Health > 0 then
                        v450 = v448.Root and v448.Root.Parent and v448.TeamName ~= v449;
                    else
                        v450 = false;
                    end;
                else
                    v450 = v448;
                end;

                if v450 then
                    table.remove(v439, i);
                    v447 = i;
                else
                    v447 = i;
                    v444 = true;
                end;
            else
                table.remove(v439, i);
                v447 = i;
            end;
        end;

        return v441 <= v440 and v444;
    end;

    local function getCombatReadiness(p451, p452) -- Line: 2012
        -- upvalues: NWBConfig (ref), GameSettings (ref)
        local math_clamp_ret = math.clamp((p451.Morale or 100) / 100, 0, 1);
        local math_clamp_ret2 = math.clamp((p451.MeleeStamina or NWBConfig.Melee.MaximumStamina) / NWBConfig.Melee.MaximumStamina, 0, 1);
        local v453;

        if p452 then
            if (p452.rushTimer or 0) > 0 then
                v453 = 1;
            else
                local v454 = p452.tickets or 0;

                if p452 then
                    p452 = p452.classKey;
                end;

                local ClassMaxTickets = GameSettings.GetClassMaxTickets(p452);
                local v455 = v454 / math.max(ClassMaxTickets, 1);
                v453 = math.clamp(v455, 0, 1);
            end;
        else
            v453 = 0;
        end;

        return math.clamp(v453 * NWBConfig.Melee.CompanyStrengthReadinessWeight + math_clamp_ret * NWBConfig.Melee.MoraleReadinessWeight + math_clamp_ret2 * NWBConfig.Melee.StaminaReadinessWeight, 0, 1);
    end;

    local function getLocalMeleeSupportRatio(p456, p457) -- Line: 2028
        -- upvalues: activeNpcs (copy), NWBConfig (ref)
        if not (p456 and (p456.Root and (p457 and p457.slots))) then
            return 0;
        end;

        local v458 = 0;

        for _, v in ipairs(p457.slots) do
            local v459 = activeNpcs[v];

            if v459 and (v459 ~= p456 and (v459.Health > 0 and (v459.Root and not (v459._dying or (v459.IsFlagBearer or (v459.Root.Position - p456.Root.Position).Magnitude > NWBConfig.Melee.LocalSupportRadius))))) then
                v458 = v458 + 1;

                if NWBConfig.Melee.LocalSupportMaximum <= v458 then
                    return 1;
                end;
            end;
        end;

        local v460 = v458 / math.max(NWBConfig.Melee.LocalSupportMaximum, 1);

        return math.clamp(v460, 0, 1);
    end;

    local function isCompanySlow(p461, p462) -- Line: 2050
        -- upvalues: activeNpcs (copy), u237 (copy)
        if not (p461 and p461.slots) then
            return p462 >= 0;
        end;

        local v463 = p462 * #p461.slots;
        local v464 = 0;
        local v465 = 0;

        for _, v in ipairs(p461.slots) do
            local v466 = activeNpcs[v];

            if v466 and (v466.Health > 0 and (v466.Root and not (v466._dying or (v466.IsFlagBearer or (v466.IsFlagGuard or v466.Role ~= u237.ROLE_RANKER))))) then
                v464 = v464 + (v466.Humanoid and v466.Humanoid.MoveDirection.Magnitude * v466.Humanoid.WalkSpeed or 0);

                if v463 < v464 then
                    return false;
                end;

                v465 = v465 + 1;
            end;
        end;

        return (v465 <= 0 and 0 or v464 / v465) <= p462;
    end;

    local function isUnansweredCharge(p467, p468) -- Line: 2078
        -- upvalues: companies (copy), NWBConfig (ref), isCompanySlow (copy)
        local v469;

        if p467 then
            v469 = p467.CompanyOwner;
        else
            v469 = p467;
        end;

        local v470;

        if p468 then
            v470 = p468.CompanyOwner;
        else
            v470 = p468;
        end;

        local v471 = v469 and companies[v469] and companies[v469][p467.CompanyIndex];
        local v472 = v470 and companies[v470] and companies[v470][p468.CompanyIndex];

        if not (v471 and (v471.isMelee and v472)) then
            return false, v472;
        end;

        local isMelee = v472.isMelee;

        if isMelee then
            if v472.meleeTargetPlayer == v469 then
                isMelee = v472.meleeTargetCompIdx == p467.CompanyIndex;
            else
                isMelee = false;
            end;
        end;

        if isMelee then
            return false, v472;
        end;

        return isCompanySlow(v472, NWBConfig.Melee.UnansweredChargeSpeedThreshold or 1.5), v472;
    end;

    local function getMeleePosition(p473, p474) -- Line: 2098
        if not (p473.Root and p474.Root) then
            return "FRONT";
        end;

        local v475 = p473.Root.Position - p474.Root.Position;
        local Vector3_new_ret = Vector3.new(v475.X, 0, v475.Z);

        if Vector3_new_ret.Magnitude < 0.01 then
            return "FRONT";
        end;

        local LookVector = p474.Root.CFrame.LookVector;
        local Vector3_new_ret2 = Vector3.new(LookVector.X, 0, LookVector.Z);

        if Vector3_new_ret2.Magnitude < 0.01 then
            return "FRONT";
        end;

        local v476 = Vector3_new_ret2.Unit:Dot(Vector3_new_ret.Unit);

        return v476 <= -0.45 and "REAR" or (math.abs(v476) < 0.45 and "FLANK" or "FRONT");
    end;

    local function getNpcFromRaycastInstance(p477) -- Line: 2112
        -- upvalues: activeNpcs (copy)
        if p477 then
            p477 = p477:FindFirstAncestorWhichIsA("Model");
        end;

        local v478;

        if p477 then
            v478 = tonumber(p477.Name:match("^NPC_(%d+)$"));
        else
            v478 = p477;
        end;

        if v478 then
            v478 = activeNpcs[v478];
        end;

        return v478, p477;
    end;

    local function raycastPastFriendlyNpcs(p479, p480, p481) -- Line: 2118
        -- upvalues: combatRayParams (copy), activeNpcs (copy)
        local v482 = { p481.Model };

        for i = 1, 12 do
            combatRayParams.FilterDescendantsInstances = v482;
            local v483 = workspace:Raycast(p479, p480, combatRayParams);

            if not v483 then
                return nil;
            end;

            local Instance2 = v483.Instance;

            if Instance2 then
                Instance2 = Instance2:FindFirstAncestorWhichIsA("Model");
            end;

            local v484;

            if Instance2 then
                v484 = tonumber(Instance2.Name:match("^NPC_(%d+)$"));
            else
                v484 = Instance2;
            end;

            if v484 then
                v484 = activeNpcs[v484];
            end;

            if not (v484 and (v484.TeamName == p481.TeamName and Instance2)) then
                if not (v484 and (v484.Model == Instance2 and v484)) then
                    v484 = nil;
                end;

                return v483, v484;
            end;

            v482[#v482 + 1] = Instance2;
            local _ = i;
        end;

        return nil;
    end;

    local function hasLineOfSight(p485, p486, p487) -- Line: 2138
        -- upvalues: raycastPastFriendlyNpcs (copy)
        if not (p485.Root and (p485.Model and (p486 and (p486.Root and p486.Model)))) then
            return false;
        end;

        local v488 = p485.Root.Position + Vector3.new(0, 1.5, 0);
        local v489 = p486.Root.Position + Vector3.new(0, 1.25, 0) - v488;

        if v489.Magnitude < 1 then
            return true;
        end;

        local v490, v491 = raycastPastFriendlyNpcs(v488, v489, p485);
        local v492 = v490 == nil and true or v490.Instance:IsDescendantOf(p486.Model);
        local ShortId = p486.ShortId;
        local os_clock_ret = os.clock();
        p485._rangedSightTarget = ShortId;
        p485._rangedSightCheckedAt = os_clock_ret;
        p485._rangedSightClear = v492;
        local Position = p486.Root.Position;
        p485._rangedSightOrigin = v488;
        p485._rangedSightTargetPosition = Position;

        return not v492 and (p487 and (v491 and (p485.ClassKey == "line_infantry" and (p486.ClassKey ~= "Cavalry" and (v491.ClassKey ~= "Cavalry" and (p486.CompanyOwner and (p486.CompanyIndex and (v491.CompanyOwner == p486.CompanyOwner and (v491.CompanyIndex == p486.CompanyIndex and (v491.TeamName == p486.TeamName and (v491.TeamName ~= p485.TeamName and (v491.Health > 0 and not (v491._dying or (v491._pendingCompanySpawn or not (v491.Root and (v491.Root.Parent and (v491.Model and v491.Model.Parent))))))))))))))))) and true or v492;
    end;

    local function u495(p493, p494) -- Line: 2161
        for i, v in ipairs(p494.slots) do
            if v == p493.ShortId then
                return i;
            end;
        end;

        return 1;
    end;

    local function clampMeleeContactPosition(p496, p497, p498, p499, p500, p501) -- Line: 2168
        -- upvalues: NWBConfig (ref)
        if not (p496 and (p496.Root and (p497 and (p497.Root and p498)))) then
            return p498;
        end;

        local v502 = p501 or p497.Root.Position;

        if p499 then
            p499 = Vector3.new(p499.X, 0, p499.Z);
        end;

        if not p499 or p499.Magnitude < 0.01 then
            local v503 = v502 - (p500 or p496.Root.Position);
            p499 = Vector3.new(v503.X, 0, v503.Z);
        end;

        if p499.Magnitude < 0.01 then
            return p498;
        end;

        local Unit = p499.Unit;
        local v504 = p498 - (v502 - Unit * (NWBConfig.Melee.MinimumOpponentSeparation or 2.35));
        local v505 = Vector3.new(v504.X, 0, v504.Z):Dot(Unit);

        if v505 > 0 then
            p498 = p498 - Unit * v505;
        end;

        return p498;
    end;

    local function u510(p506, p507, p508) -- Line: 2196
        -- upvalues: clampMeleeContactPosition (copy)
        local Position = p507.Root.Position;
        local v509 = Position - p506.Root.Position;
        local Vector3_new_ret = Vector3.new(v509.X, 0, v509.Z);

        if Vector3_new_ret.Magnitude < 0.1 then
            return Position;
        end;

        local Unit = Vector3_new_ret.Unit;
        local ShortId = p507.ShortId;

        if p506._meleeApproachTargetId ~= ShortId or not p506._meleeApproachOffset then
            local Vector3_new_ret2 = Vector3.new(-Unit.Z, 0, Unit.X);
            p506._meleeApproachTargetId = ShortId;
            p506._meleeApproachOffset = Vector3_new_ret2 * (p508 % 2 == 0 and 1 or -1) * 4;
        end;

        return clampMeleeContactPosition(p506, p507, Position + p506._meleeApproachOffset, Unit);
    end;

    local function _(p511, p512, p513) -- Line: 2220
        -- upvalues: NWBConfig (ref)
        if not p512 then
            return false;
        end;

        local v514;

        if p511.Root == nil then
            v514 = false;
        else
            v514 = ((p513 or p511.Root.Position) - p512).Magnitude <= NWBConfig.FlagGuard.ThreatRadius;
        end;

        return v514;
    end;

    local function findIsolatedBearerThreat(p515, p516) -- Line: 2225
        -- upvalues: NWBConfig (ref), u240 (copy), companies (copy)
        if not (p515 and (p515.Root and p516)) then
            return nil;
        end;

        local RamboThreatRadius = NWBConfig.FlagGuard.RamboThreatRadius;
        local v517 = RamboThreatRadius * RamboThreatRadius;
        local math_floor_ret = math.floor((p516.X - RamboThreatRadius) / 100);
        local math_floor_ret2 = math.floor((p516.X + RamboThreatRadius) / 100);
        local math_floor_ret3 = math.floor((p516.Z - RamboThreatRadius) / 100);
        local math_floor_ret4 = math.floor((p516.Z + RamboThreatRadius) / 100);
        local v518 = nil;

        for i = math_floor_ret, math_floor_ret2 do
            local v519 = i;

            for i2 = math_floor_ret3, math_floor_ret4 do
                local bit32_lshift_ret = bit32.lshift(v519 + 32768, 16);
                local v520 = u240[bit32.bor(bit32_lshift_ret, i2 + 32768)];
                local v521;

                if v520 then
                    v521 = i2;

                    for _, v in ipairs(v520) do
                        if v.TeamName ~= p515.TeamName and (v.Health > 0 and (v.Root and not v._dying)) then
                            local v522 = v.CompanyOwner and companies[v.CompanyOwner] and companies[v.CompanyOwner][v.CompanyIndex];

                            if v522 then
                                v522 = v522._lineCenter or v522._cachedCenter;
                            end;

                            local v523 = not v522 or (v.Root.Position - v522).Magnitude >= NWBConfig.FlagGuard.RamboIsolationDistance;
                            local v524 = v.Root.Position - p516;
                            local v525 = v524:Dot(v524);

                            if v523 and v525 < v517 then
                                v518 = v;
                                v517 = v525;
                            end;
                        end;
                    end;
                else
                    v521 = i2;
                end;
            end;
        end;

        return v518;
    end;

    local function shouldProtectFlag(p526) -- Line: 2269
        -- upvalues: u230 (ref), GameSettings (ref)
        if p526 and p526._flagDetached then
            return true;
        end;

        if not (u230 and (p526 and not GameSettings.IsFlaglessClass(p526.classKey))) then
            return false;
        end;

        if p526.flagGuardModeExplicit == true then
            return p526.flagGuardMode ~= "LINE";
        end;

        local flagState = p526.flagState;
        local v527;

        if p526.flagGuardMode == "LINE" and (p526.isMelee ~= true and (p526._incomingChargeThreat ~= true and p526.strengthReason ~= "BLOBBED")) then
            if flagState then
                flagState = flagState.isDropped or flagState.isEnemyHeld;
            end;

            v527 = flagState == true;
        else
            v527 = true;
        end;

        return v527;
    end;

    local function setFlagGuardStatus(p528, p529) -- Line: 2284
        -- upvalues: FlagGuardStatus (copy)
        local v530 = p529 == true;
        local Model = p528.Model;

        if p528._flagGuardStatusSent == v530 then
            if Model and Model:GetAttribute("IsFlagGuard") ~= v530 then
                Model:SetAttribute("IsFlagGuard", v530);
            end;

            return;
        end;

        if Model then
            Model:SetAttribute("IsFlagGuard", v530);
        end;

        p528._flagGuardStatusSent = v530;
        FlagGuardStatus:FireAllClients(p528.ShortId, v530);
    end;

    local function releaseFlagGuardForCarrier(p531) -- Line: 2298
        -- upvalues: setFlagGuardStatus (copy), companies (copy)
        p531._guardCatchupSpeed = nil;

        if not p531.IsFlagGuard then
            return;
        end;

        p531.IsFlagGuard = false;
        setFlagGuardStatus(p531, false);
        local v532 = companies[p531.CompanyOwner];

        if v532 then
            v532 = v532[p531.CompanyIndex];
        end;

        if v532 then
            v532._flagGuardsDesignated = false;
            v532._flagGuardCount = math.max(0, (v532._flagGuardCount or 1) - 1);
        end;
    end;

    local function u555(p533) -- Line: 2313
        -- upvalues: u230 (ref), activeNpcs (copy), setFlagGuardStatus (copy), u313 (ref), GameSettings (ref), NWBConfig (ref), u237 (copy), u310 (ref), shouldProtectFlag (copy)
        if not u230 then
            for _, v in ipairs(p533.slots) do
                local v534 = activeNpcs[v];

                if v534 and v534.IsFlagGuard then
                    v534.IsFlagGuard = false;
                    v534._guardCatchupSpeed = nil;
                    setFlagGuardStatus(v534, false);
                    u313(v534);
                end;
            end;

            p533._flagGuardsDesignated = false;
            p533._flagGuardCount = 0;

            return;
        end;

        if GameSettings.IsFlaglessClass(p533.classKey) then
            return;
        end;

        local v535 = #p533.slots >= NWBConfig.FlagGuard.LargeCompanyThreshold and NWBConfig.FlagGuard.MaximumGuards or NWBConfig.FlagGuard.MinimumGuards;
        local v536 = activeNpcs[p533._flagGuardHint];
        local v537 = v536 and v536.IsFlagGuard;

        if v537 then
            if v536.Health > 0 then
                v537 = p533._flagGuardsDesignated and p533._flagGuardCount == v535;
            else
                v537 = false;
            end;
        end;

        if v537 then
            local v538 = p533.isMelee and 2 or 0;
            local v539 = 0;

            for _, v in ipairs(p533.slots) do
                local v540 = activeNpcs[v];

                if v540 and (v540.IsFlagGuard and v540.Health > 0) then
                    setFlagGuardStatus(v540, true);
                    v539 = v539 + 1;
                elseif v538 > 0 and (v540 and (v540.Health > 0 and not (v540.IsFlagBearer or (v540.Role ~= u237.ROLE_RANKER or (v540._goingForFlag or (v540._isEnemyFlagCarrier or v540._friendlyFlagCarrier)))))) then
                    v538 = v538 - 1;
                end;
            end;

            if v539 == v535 and v538 == 0 then
                return;
            end;
        end;

        local table_create_ret = table.create(#p533.slots);
        local v541 = 0;
        local v542 = {};
        local v543 = 0;

        for _, v in ipairs(p533.slots) do
            local v544 = activeNpcs[v];

            if v544 and (v544.IsFlagGuard and v544.Health > 0) then
                if not v537 then
                    setFlagGuardStatus(v544, true);
                end;

                v541 = v541 + 1;
                v542[v541] = v544;
            elseif v544 and (v544.Health > 0 and not (v544.IsFlagBearer or (v544.Role ~= u237.ROLE_RANKER or (v544._goingForFlag or (v544._isEnemyFlagCarrier or v544._friendlyFlagCarrier))))) then
                v543 = v543 + 1;
                table_create_ret[v543] = v544;
            end;
        end;

        local v545 = v541 + v543;
        local v546 = p533.isMelee and (math.min(2, v545) or 0) or 0;
        local math_max_ret = math.max(0, v545 - v546);
        local math_min_ret = math.min(v535, math_max_ret);

        if math_min_ret < v541 then
            local u547 = ((p533.lastOrderCount or #p533.slots) + 1) * 0.5;
            table.sort(v542, function(p548, p549) -- Line: 2383
                -- upvalues: u547 (copy)
                return math.abs((p548.RegimentSlotIndex or u547) - u547) < math.abs((p549.RegimentSlotIndex or u547) - u547);
            end);

            for i = #v542, 1, -1 do
                if v541 <= math_min_ret then
                    break;
                end;

                local v550 = v542[i];
                v550.IsFlagGuard = false;
                v550._guardCatchupSpeed = nil;
                setFlagGuardStatus(v550, false);

                if p533.isMelee and not v550._meleeFormationIndex then
                    local v551 = (p533._meleeFormationCapacity or 0) + 1;
                    v550._meleeFormationIndex = v551;
                    p533._meleeFormationCapacity = v551;
                end;

                v550.MeleeTarget = nil;
                u310(v550, p533.isMelee and u237.MELEE_IDLE or u237.MELEE_NONE);
                u313(v550);
                v541 = v541 - 1;
                local _ = i;
            end;
        end;

        if math_min_ret <= v541 then
            p533._flagGuardHint = v542[1] and v542[1].ShortId;
            p533._flagGuardsDesignated = true;
            p533._flagGuardCount = v541;

            return;
        end;

        local u552 = ((p533.lastOrderCount or #p533.slots) + 1) * 0.5;
        table.sort(table_create_ret, function(p553, p554) -- Line: 2412
            -- upvalues: u552 (copy)
            return math.abs((p553.RegimentSlotIndex or u552) - u552) < math.abs((p554.RegimentSlotIndex or u552) - u552);
        end);

        for _, v in ipairs(table_create_ret) do
            v.IsFlagGuard = true;
            setFlagGuardStatus(v, true);
            v.MeleeTarget = nil;
            u310(v, shouldProtectFlag(p533) and u237.MELEE_IDLE or u237.MELEE_NONE);
            u313(v);
            v541 = v541 + 1;

            if math_min_ret <= v541 then
                break;
            end;
        end;

        p533._flagGuardHint = nil;
        p533._flagGuardsDesignated = math_min_ret <= v541;
        p533._flagGuardCount = v541;
    end;

    local u556 = {};

    local function v562() -- Line: 2436
        -- upvalues: u556 (copy), u219 (copy), u240 (copy), u242 (copy), u243 (copy), activeNpcs (copy), u241 (copy)
        table.clear(u556);
        local v557 = u219.previousSpatialCells or {};
        u219.previousSpatialCells = v557;

        for i, v in pairs(u240) do
            local contacts = v.contacts;
            local combatSide = v.combatSide;
            table.clear(v);

            if combatSide then
                table.clear(combatSide.a);
                table.clear(combatSide.b);
                combatSide.stamp = nil;
                combatSide.first = nil;
                combatSide.second = nil;
                v.combatSide = combatSide;
            end;

            local v558, v559;

            if contacts then
                v558 = i;
                v559 = v;

                for _, v2 in contacts.areas do
                    table.clear(v2);
                    table.insert(contacts.spare, v2);
                end;

                table.clear(contacts.areas);
                table.clear(contacts.positions);
                contacts.stamp = nil;
                contacts.revision = nil;
                contacts.first = nil;
                contacts.second = nil;
                v559.contacts = contacts;
            else
                v559 = v;
                v558 = i;
            end;

            v557[v558] = v559;
        end;

        table.clear(u240);
        table.clear(u242);
        table.clear(u243);

        for _, v in pairs(activeNpcs) do
            local Root = v.Root;

            if Root and v.Health > 0 then
                local Position = Root.Position;
                local math_floor_ret = math.floor(Position.X / 100);
                local math_floor_ret2 = math.floor(Position.Z / 100);
                local bit32_lshift_ret = bit32.lshift(math_floor_ret + 32768, 16);
                local bit32_bor_ret = bit32.bor(bit32_lshift_ret, math_floor_ret2 + 32768);
                local v560 = u240[bit32_bor_ret];

                if not v560 then
                    v560 = v557[bit32_bor_ret] or (table.remove(u241) or {});
                    v557[bit32_bor_ret] = nil;
                    u240[bit32_bor_ret] = v560;
                end;

                table.insert(v560, v);

                if v.ClassKey == "Skirmisher" and not (v.CompanyOwner or v._practiceKey == nil and v._isPrivateAI ~= true) then
                    u556[#u556 + 1] = v;
                end;

                if v.MeleeTarget and v.MeleeTarget.ShortId then
                    local ShortId = v.MeleeTarget.ShortId;
                    u242[ShortId] = (u242[ShortId] or 0) + 1;
                end;

                local v561 = v.HasBullet and v.WeaponTarget;

                if v561 and (activeNpcs[v561.ShortId] == v561 and (v561.Health > 0 and not (v561._dying or v561._pendingCompanySpawn))) then
                    local ShortId = v561.ShortId;
                    u243[ShortId] = (u243[ShortId] or 0) + 1;
                end;
            end;
        end;

        for _, v in v557 do
            if #u241 >= 32 then
                break;
            end;

            if not (v.contacts or v.combatSide) then
                table.insert(u241, v);
            end;
        end;

        table.clear(v557);
    end;

    local RaycastParams_new_ret2 = RaycastParams.new();
    RaycastParams_new_ret2.FilterType = Enum.RaycastFilterType.Exclude;
    local Npc_Registry_Server = workspace:FindFirstChild("Npc_Registry_Server");

    if Npc_Registry_Server then
        RaycastParams_new_ret2.FilterDescendantsInstances = { Npc_Registry_Server };
    end;

    local u563 = setmetatable({}, {
        __mode = "k"
    });

    local function resetWaterRecovery(p564) -- Line: 2525
        p564._waterEnteredAt = nil;
        p564._waterLastPosition = nil;
        p564._waterLastProgressAt = nil;
        p564._waterRecoveryAttemptAt = nil;
    end;

    local function updateWaterRecovery(p565, p566, p567, p568, p569) -- Line: 2532
        -- upvalues: NWBConfig (ref), u17 (ref), beginPathRecovery (ref), u219 (copy), moveNpcTo (ref)
        local Water = NWBConfig.Terrain.Water;

        if not p568 then
            if p569 then
                p565._lastDryGroundPosition = p569;
                p565._lastDryGroundAt = p566;
            end;

            p565._waterEnteredAt = nil;
            p565._waterLastPosition = nil;
            p565._waterLastProgressAt = nil;
            p565._waterRecoveryAttemptAt = nil;

            return;
        end;

        if not p565._waterEnteredAt then
            p565._waterEnteredAt = p566;
            p565._waterLastPosition = p567;
            p565._waterLastProgressAt = p566;

            return;
        end;

        local v570 = p565._waterLastPosition or p567;

        if Vector3.new(p567.X - v570.X, 0, p567.Z - v570.Z).Magnitude >= 1.1 then
            p565._waterLastPosition = p567;
            p565._waterLastProgressAt = p566;

            return;
        end;

        if (Water.StuckSeconds or 1.6) > p566 - (p565._waterLastProgressAt or p566) then
            return;
        end;

        if (Water.RecoveryCooldown or 2) > p566 - (p565._waterRecoveryAttemptAt or 0) then
            return;
        end;

        p565._waterRecoveryAttemptAt = p566;
        local Humanoid = p565.Humanoid;

        if Humanoid then
            Humanoid.Jump = true;
            pcall(function() -- Line: 2567
                -- upvalues: Humanoid (copy)
                Humanoid:ChangeState(Enum.HumanoidStateType.Jumping);
            end);
        end;

        local v571 = p565._usingPathfinder and p565._pathTarget or p565._moveTarget;
        local v572 = p565._usingPathfinder and p565._pathOnReached or p565._moveOnReached;

        if v571 and (p565.Pathfinder and (p565.Model and p565.Model.Parent)) then
            if p565._usingPathfinder then
                u17.requestNpcPath(p565, v571);
            else
                beginPathRecovery(p565, v571, v572, p566);
            end;
        end;

        if (Water.HardRecoverySeconds or 4) > p566 - (p565._waterLastProgressAt or p566) then
            return;
        end;

        local _lastDryGroundPosition = p565._lastDryGroundPosition;

        if not _lastDryGroundPosition or (Water.MaxSafeGroundDistance or 32) < (p567 - _lastDryGroundPosition).Magnitude then
            return;
        end;

        if not (p565.Root and (p565.Model and p565.Model.Parent)) then
            return;
        end;

        local Pivot = p565.Model:GetPivot();
        p565.Model:PivotTo(Pivot + (_lastDryGroundPosition + Vector3.new(0, 3, 0) - p565.Root.Position));
        u219.contactRevision = (u219.contactRevision or 0) + 1;
        p565._waterEnteredAt = nil;
        p565._waterLastPosition = nil;
        p565._waterLastProgressAt = nil;
        p565._waterRecoveryAttemptAt = nil;

        if v571 then
            moveNpcTo(p565, v571, v572);
        end;
    end;

    local function terrainNameMatches(p573, p574) -- Line: 2605
        local string_lower_ret = string.lower(p573);
        local string_lower_ret2 = string.lower(p574);
        local string_find_ret, v575 = string.find(string_lower_ret, string_lower_ret2, 1, true);

        while string_find_ret do
            local v576 = string_find_ret > 1 and (string.sub(string_lower_ret, string_find_ret - 1, string_find_ret - 1) or "") or "";
            local v577 = v575 < #string_lower_ret and (string.sub(string_lower_ret, v575 + 1, v575 + 1) or "") or "";

            if string.match(v576, "%a") == nil and string.match(v577, "%a") == nil then
                return true;
            end;

            string_find_ret, v575 = string.find(string_lower_ret, string_lower_ret2, v575 + 1, true);
        end;

        return false;
    end;

    local function taggedTerrainMultiplier(p578) -- Line: 2620
        -- upvalues: u563 (copy), NWBConfig (ref), CollectionService (ref), terrainNameMatches (copy)
        local v579 = u563[p578];

        if v579 ~= nil then
            if v579 == false then
                return nil;
            end;

            return v579.multiplier, v579.terrainName;
        end;

        local v580 = p578;

        while p578 and p578 ~= workspace do
            if p578:GetAttribute("NWB_FormationFord") == true then
                local SpeedMultiplier = NWBConfig.Terrain.Water.SpeedMultiplier;
                u563[v580] = {
                    terrainName = "Water",
                    multiplier = SpeedMultiplier
                };

                return SpeedMultiplier, "Water";
            end;

            local Attribute = p578:GetAttribute(NWBConfig.Terrain.AttributeName or "NWB_TerrainType");

            for i, v in pairs(NWBConfig.Terrain) do
                if type(v) == "table" and (v.Tag and CollectionService:HasTag(p578, v.Tag) or type(Attribute) == "string" and string.lower(Attribute) == string.lower(i)) then
                    local v581 = v.SpeedMultiplier or 1;
                    u563[v580] = {
                        multiplier = v581,
                        terrainName = i
                    };

                    return v581, i;
                end;

                if type(v) == "table" then
                    local v582 = i;
                    local v583 = v;

                    for _, v2 in ipairs(v.NameHints or {}) do
                        if terrainNameMatches(p578.Name, v2) then
                            local v584 = v583.SpeedMultiplier or 1;
                            u563[v580] = {
                                multiplier = v584,
                                terrainName = v582
                            };

                            return v584, v582;
                        end;
                    end;
                end;
            end;

            p578 = p578.Parent;
        end;

        u563[v580] = false;

        return nil;
    end;

    u313 = function(p585) -- Line: 2664
        -- upvalues: companies (copy), GameSettings (ref), RegimentData (ref), u232 (ref), NWBConfig (ref), u237 (copy), NWBCombatRules (ref)
        local v586 = companies[p585.CompanyOwner] and companies[p585.CompanyOwner][p585.CompanyIndex];
        local v587 = p585.RegimentKey == "dev_area51_visitors" and (p585.NationKey == "developer" and (v586 and v586.regimentKey == "dev_area51_visitors")) and 32 or GameSettings.WALK_SPEED;

        if p585.ClassKey == "Cavalry" or v586 and v586.classKey == "Cavalry" then
            v587 = GameSettings.CAVALRY_WALK_SPEED;

            if v586 and v586.isBroken then
                v587 = v587 * 0.97;
            end;

            if v586 and (v586.isMelee and not (v586.isBroken or (not v586._mountedOrderTarget or os.clock() - (p585._lineNear or (-1 / 0)) <= 0.65))) then
                v587 = v587 * 1.2;
            end;
        elseif v586 and v586.classKey == "Skirmisher" then
            v587 = GameSettings.SKIRMISHER_WALK_SPEED;
        elseif v586 and v586.classKey == "Artillery" then
            v587 = p585.ArtilleryGunId and GameSettings.ARTILLERY_WALK_SPEED or GameSettings.WALK_SPEED;
        end;

        if v586 and (v586.rushTimer or 0) > 0 then
            if v586.classKey ~= "Cavalry" then
                v587 = v587 * GameSettings.GetRushSpeedMultiplier(RegimentData.IsPrivateServerMode());
            end;
        elseif u232 and (v586 and (v586.momentumTimer or 0) > 0) then
            v587 = v587 * NWBConfig.Momentum.SpeedMultiplier;
        end;

        local v588;

        if (p585.WeaponState == u237.WEAPON_RELOAD_IDLE and true or p585.WeaponState == u237.WEAPON_RELOAD) and (p585.Role == u237.ROLE_RANKER and not (p585.IsFlagGuard or (p585.IsFlagBearer or p585._friendlyFlagCarrier))) then
            v588 = v587 * GameSettings.RELOAD_WALK_SPEED_MULT;
        else
            v588 = v587;
        end;

        local v589 = v588 * (p585._terrainSpeedMultiplier or 1) * (NWBConfig.Suppression.SpeedMultipliers[p585.MoraleState or "STEADY"] or 1);

        if v586 and (not v586.isMelee and (p585.IsFlagGuard or (p585.IsFlagBearer or (p585._friendlyFlagCarrier or p585._goingForFlag == "pickup_friendly")))) and (v586._flagFollowWalkSpeed or v586._rankerWalkSpeed) then
            v589 = v586._flagFollowWalkSpeed or v586._rankerWalkSpeed;
        end;

        if v586 and not (v586.isMelee or (v586.isBroken or (v586.classKey == "Skirmisher" or (v586.classKey == "Artillery" or (p585._formationCatchup ~= true or (p585.WeaponState == u237.WEAPON_RELOAD_IDLE or (p585.WeaponState == u237.WEAPON_RELOAD or (p585.IsFlagBearer or p585.IsFlagGuard)))))))) then
            local v590 = (v586._rankerWalkSpeed or (v586.classKey == "Skirmisher" and GameSettings.SKIRMISHER_WALK_SPEED or GameSettings.WALK_SPEED)) + math.max(0, NWBConfig.TacticalAI.FormationCatchupSpeedBonus or 0);
            v589 = math.max(v589, v590);
        end;

        local v591 = v589 * NWBCombatRules.aimSpeedMultiplier(NWBConfig.AimMovement, p585, v586, u237);

        if p585._inWater then
            v591 = math.min(v591, v587 * NWBConfig.Terrain.Water.SpeedMultiplier);
        end;

        if p585.Humanoid then
            if p585._squareMarchCap then
                v591 = math.min(v591, p585._squareMarchCap);
            end;

            p585.Humanoid.WalkSpeed = p585._downUntil and 0 or v591 * (p585._strideFactor or 1) * (p585._rideContactFactor or 1);
        end;
    end;

    local u592 = {};

    local function surfacePace(p593, p594, p595, p596) -- Line: 2764
        -- upvalues: RaycastParams_new_ret2 (copy), NWBConfig (ref), taggedTerrainMultiplier (copy), NWBTraversal (ref), u592 (copy)
        local v597 = workspace:Raycast(p593 + Vector3.new(0, 2, 0), Vector3.new(0, -10, 0), p595 or RaycastParams_new_ret2);
        local v598 = 1;
        local v599 = p596 or (p594 and (p594.FloorMaterial == Enum.Material.Water or p594:GetState() == Enum.HumanoidStateType.Swimming) and true or false);

        if not v597 then
            if v599 then
                v598 = math.min(v598, NWBConfig.Terrain.Water.SpeedMultiplier);
            end;

            return v598, v599, v597;
        end;

        local Instance2 = v597.Instance;
        local Material = v597.Material;
        local v600, v601 = taggedTerrainMultiplier(Instance2);
        local v602 = v600 or 1;
        local v603 = v599 or (Material == Enum.Material.Water and true or v601 == "Water");

        if not v600 then
            if Material == Enum.Material.Mud then
                v602 = NWBConfig.Terrain.Mud.SpeedMultiplier;
            elseif Material == Enum.Material.Brick or (Material == Enum.Material.Cobblestone or (Material == Enum.Material.Asphalt or Material == Enum.Material.Pavement)) then
                v602 = NWBConfig.Terrain.Road.SpeedMultiplier;
            elseif Material == Enum.Material.Snow then
                v602 = NWBConfig.Terrain.Snow.SpeedMultiplier;
            elseif Material == Enum.Material.Water then
                v602 = NWBConfig.Terrain.Water.SpeedMultiplier;
            else
                v602 = (Material == Enum.Material.Sand or (Material == Enum.Material.Grass or Instance2 == workspace.Terrain)) and (NWBConfig.Terrain.Ground and NWBConfig.Terrain.Ground.SpeedMultiplier or 1) or v602;
            end;
        end;

        if v603 then
            return math.min(v602, NWBConfig.Terrain.Water.SpeedMultiplier), v603, v597;
        end;

        local v604;

        if Instance2 == workspace.Terrain then
            v604 = workspace:GetAttribute("CurrentMap") or false;

            if NWBTraversal.IsAuthoredRoad(v597.Position, v604) then
                v602 = NWBConfig.Terrain.Road.SpeedMultiplier;
            end;
        else
            v604 = nil;
        end;

        if v602 == 1 and (Material == Enum.Material.Grass or (Material == Enum.Material.LeafyGrass or Material == Enum.Material.Ground)) then
            if v604 == nil then
                v604 = workspace:GetAttribute("CurrentMap");
            end;

            if v604 ~= u592.mapId then
                u592.mapId = v604;
                u592.winter = string.find(string.lower((tostring(v604))), "winter", 1, true);
            end;

            if not u592.winter then
                local Attribute = workspace:GetAttribute("CurrentMapDisplayName");

                if Attribute ~= u592.display then
                    u592.display = Attribute;
                    u592.winterDisplay = string.find(string.lower((tostring(Attribute))), "winter", 1, true);
                end;
            end;

            if u592.winter or u592.winterDisplay then
                v602 = NWBConfig.Terrain.Snow.SpeedMultiplier;
            end;
        end;

        return v602, v603, v597;
    end;

    task.spawn(function() -- Line: 2819
        -- upvalues: readyPlayers (copy), u233 (ref), surfacePace (copy), companies (copy)
        local RaycastParams_new_ret3 = RaycastParams.new();
        RaycastParams_new_ret3.FilterType = Enum.RaycastFilterType.Exclude;

        while script.Parent do
            local v605 = { workspace:FindFirstChild("Npc_Registry_Server") };

            for _, v in game:GetService("Players"):GetPlayers() do
                if v.Character then
                    table.insert(v605, v.Character);
                end;
            end;

            RaycastParams_new_ret3.FilterDescendantsInstances = v605;

            for i in pairs(readyPlayers) do
                local Character = i.Character;
                local v606;

                if Character then
                    v606 = Character:FindFirstChildOfClass("Humanoid");
                else
                    v606 = Character;
                end;

                if v606 and (v606.RootPart and v606.Health > 0) then
                    local v607 = (not u233 or i:GetAttribute("NWB_DeploymentStage") ~= "DEPLOYED") and 1 or surfacePace(v606.RootPart.Position, v606, RaycastParams_new_ret3);

                    if v606:GetAttribute("NWB_SurfacePace") ~= v607 then
                        v606:SetAttribute("NWB_SurfacePace", v607);
                    end;

                    local v608 = companies[i] and companies[i][1];
                    local v609 = v608 and (v608.classKey == "Cavalry" and (v608.isBroken and (Character:GetAttribute("NWBCommanderMounted") == true and (i:GetAttribute("NWB_DeploymentStage") == "DEPLOYED" and i:GetAttribute("NWB_IsFieldCommander") ~= true)))) and true or nil;

                    if v606:GetAttribute("NWB_BrokenCavalry") ~= v609 then
                        v606:SetAttribute("NWB_BrokenCavalry", v609);
                    end;
                end;
            end;

            task.wait(0.25);
        end;
    end);

    local function updateNpcTerrain(p610, p611) -- Line: 2845
        -- upvalues: u233 (ref), u313 (ref), NWBConfig (ref), surfacePace (copy), updateWaterRecovery (copy)
        if not u233 then
            if p610._inWater or math.abs((p610._terrainSpeedMultiplier or 1) - 1) > 0.001 then
                p610._inWater = false;
                p610._waterEnteredAt = nil;
                p610._waterLastPosition = nil;
                p610._waterLastProgressAt = nil;
                p610._waterRecoveryAttemptAt = nil;
                p610._terrainSpeedMultiplier = 1;

                if p610.Model then
                    p610.Model:SetAttribute("TerrainSpeedMultiplier", 1);
                end;

                u313(p610);
            end;

            return;
        end;

        local v612 = NWBConfig.Terrain.CheckInterval or 0.45;
        p610._terrainCheckAccum = (p610._terrainCheckAccum or math.random() * v612) + p611;

        if p610._terrainCheckAccum < v612 then
            return;
        end;

        p610._terrainCheckAccum = p610._terrainCheckAccum % v612;

        if not (p610.Root and (p610.Model and p610.Model.Parent)) then
            return;
        end;

        local os_clock_ret = os.clock();
        local Position = p610.Root.Position;
        local _terrainLastCheckPosition = p610._terrainLastCheckPosition;
        local v613 = NWBConfig.Terrain.MovementThreshold or 2.5;
        local v614 = nil;

        if _terrainLastCheckPosition and not p610._waterEnteredAt then
            local v615 = Position - _terrainLastCheckPosition;
            local v616 = NWBConfig.Terrain.StationaryRecheckSeconds or 2.5;

            if v615:Dot(v615) < v613 * v613 and os_clock_ret - (p610._terrainLastRaycastAt or 0) < v616 then
                v614 = p610.Humanoid;

                if v614 then
                    v614 = v614.FloorMaterial == Enum.Material.Water and true or v614:GetState() == Enum.HumanoidStateType.Swimming;
                end;

                if not v614 then
                    return;
                end;
            end;
        end;

        p610._terrainLastCheckPosition = Position;
        p610._terrainLastRaycastAt = os_clock_ret;
        local v617, v618, v619 = surfacePace(Position, p610.Humanoid, nil, v614);
        updateWaterRecovery(p610, os_clock_ret, Position, v618, v619 and v619.Position or nil);
        local v620 = p610._inWater ~= v618;
        p610._inWater = v618;

        if v620 or math.abs((p610._terrainSpeedMultiplier or 1) - v617) > 0.001 then
            p610._terrainSpeedMultiplier = v617;
            p610.Model:SetAttribute("TerrainSpeedMultiplier", v617);
            u313(p610);
        end;
    end;

    local function v639(p621, p622) -- Line: 2895
        -- upvalues: companies (copy), NWBConfig (ref), u232 (ref), GameSettings (ref), u231 (ref), ArtilleryConfig (ref), u5 (ref), getDeveloperPerkMultiplier (ref), classifyMoraleState (copy), u313 (ref)
        local CompanyOwner = p621.CompanyOwner;
        local v623;

        if CompanyOwner then
            v623 = companies[CompanyOwner];
        else
            v623 = CompanyOwner;
        end;

        if v623 then
            v623 = v623[p621.CompanyIndex];
        end;

        local Suppression = NWBConfig.Suppression;
        local MoraleRecovery = NWBConfig.MoraleRecovery;
        local v624;

        if v623 then
            v624 = (v623.rushTimer or 0) > 0;
        else
            v624 = v623;
        end;

        local v625;

        if v623 then
            if (v623.chantTimer or 0) > 0 then
                v625 = true;
            else
                v625 = u232 and (v623.momentumTimer or 0) > 0;
            end;
        else
            v625 = v623;
        end;

        local MAX_MORALE = GameSettings.MAX_MORALE;

        if v623 and not (v625 or v624) then
            local math_max_ret = math.max(0, (v623._secondsWithoutChant or 0) - MoraleRecovery.ChantSilenceGraceSeconds);
            MAX_MORALE = math.max(MoraleRecovery.ChantSilenceMinimumMorale, GameSettings.MAX_MORALE - math_max_ret * MoraleRecovery.ChantSilenceLossPerSecond);
        end;

        local v626;

        if v623 then
            v626 = v623._flagAnchor;
        else
            v626 = v623;
        end;

        local Root = p621.Root;
        local v627 = Root and (v626 or p621.RegimentTarget) and Root.Position;

        if v626 then
            if v627 then
                v626 = v627 - v626;
            else
                v626 = v627;
            end;
        end;

        local v628;

        if v626 then
            v628 = v626.Magnitude;
        else
            v628 = v626;
        end;

        local v629 = 0;

        if MAX_MORALE <= (p621.Morale or GameSettings.MAX_MORALE) and ((p621.Suppression or 0) == 0 and ((p621._artilleryShockDebt or 0) == 0 and not (v628 and (v628 > Suppression.FlagMoraleSafeRadius and not p621.IsFlagBearer)))) and p622 >= 0 then
            p621._artilleryShockDebt = 0;
            p621.Morale = MAX_MORALE;
        else
            local DecayPerSecond = Suppression.DecayPerSecond;

            if v626 and (u231 and ((p621.Suppression or 0) > 0 and v626:Dot(v626) <= Suppression.BearerAuraRadius * Suppression.BearerAuraRadius)) then
                DecayPerSecond = DecayPerSecond * Suppression.BearerAuraDecayMultiplier;
            end;

            local v630;

            if v627 and p621.RegimentTarget and (v623 and not (v623.isMelee or v623.isBroken) or p621._isPrivateAI == true) then
                local v631 = v627 - p621.RegimentTarget;
                v630 = Vector3.new(v631.X, 0, v631.Z).Magnitude <= MoraleRecovery.FormationRadius;
            else
                v630 = false;
            end;

            local v632 = 0;
            local math_min_ret = math.min(p621._artilleryShockDebt or 0, ArtilleryConfig.Shock.RecoveryPerSecond * p622);
            p621._artilleryShockDebt = math.max(0, (p621._artilleryShockDebt or 0) - math_min_ret);
            p621.Morale = math.min(GameSettings.MAX_MORALE, (p621.Morale or GameSettings.MAX_MORALE) + math_min_ret);

            if v630 then
                v632 = v632 + MoraleRecovery.FormationPerSecond;
            end;

            if v628 and v628 <= Suppression.BearerAuraRadius then
                v632 = v632 + MoraleRecovery.FlagPerSecond;
            end;

            if v624 then
                v632 = math.max(v632, GameSettings.MORALE_REGEN_RATE) * GameSettings.MORALE_RUSH_REGEN_MULT;
                DecayPerSecond = DecayPerSecond * 2;
            elseif v625 then
                v632 = math.max(v632 * GameSettings.CHANT_REGEN_BOOST, MoraleRecovery.ChantMinimumPerSecond);
                DecayPerSecond = DecayPerSecond * Suppression.ChantDecayMultiplier;
            end;

            if u5 and (v623 and v623._musicianAuraActive) then
                v632 = v632 * (GameSettings.MUSICIAN_AURA_MORALE_MULT or 1);
            end;

            local v633;

            if v623 then
                v633 = v623.flagState;
            else
                v633 = v623;
            end;

            if v633 and (v633.isDropped or v633.isEnemyHeld) then
                v632 = v632 * 0.45;
                DecayPerSecond = DecayPerSecond * 0.75;
            end;

            v629 = u231 and (math.max(0, (p621.Suppression or 0) - DecayPerSecond * p622) or 0) or 0;

            if Suppression.States.SuppressedSuppression <= v629 then
                v632 = v632 * 0.35;
            elseif Suppression.States.ShakenSuppression <= v629 then
                v632 = v632 * 0.7;
            end;

            local v634 = 0;
            local v635;

            if v628 then
                if Suppression.FlagMoraleSafeRadius < v628 then
                    v635 = not p621.IsFlagBearer;
                else
                    v635 = false;
                end;
            else
                v635 = v628;
            end;

            if v635 and (u231 and (v623 and not (NWBConfig.Chant.PausePassiveMoraleLoss and v625))) and not GameSettings.IsFlaglessClass(v623.classKey) then
                local v636 = (v628 - Suppression.FlagMoraleSafeRadius) / math.max(Suppression.FlagMoraleMaximumDistance - Suppression.FlagMoraleSafeRadius, 1);
                local math_clamp_ret = math.clamp(v636, 0, 1);
                v634 = (Suppression.FlagMoraleMinimumLossPerSecond + (Suppression.FlagMoraleMaximumLossPerSecond - Suppression.FlagMoraleMinimumLossPerSecond) * math_clamp_ret) * getDeveloperPerkMultiplier(CompanyOwner, "MoraleLossMultiplier");
            end;

            if v635 and (v623 and v623.flagAdvanceEnabled) then
                local v637 = (v628 - Suppression.FlagMoraleSafeRadius) / math.max(Suppression.FlagMoraleMaximumDistance - Suppression.FlagMoraleSafeRadius, 1);
                local math_clamp_ret = math.clamp(v637, 0, 1);
                v634 = math.max(v634, v632 + (Suppression.FlagAdvanceMaximumNetMoraleLoss or 2) * math_clamp_ret);
            end;

            local math_clamp_ret = math.clamp((p621.Morale or GameSettings.MAX_MORALE) + (v632 - v634) * p622, 0, GameSettings.MAX_MORALE);
            p621.Morale = math.min(MAX_MORALE, math_clamp_ret);
        end;

        p621.Suppression = v629;
        local v638 = classifyMoraleState(p621.Morale, v629);

        if v638 == p621.MoraleState then
            if (p621._suppressionAttributeAccum or 0) < 0.5 then
                p621._suppressionAttributeAccum = (p621._suppressionAttributeAccum or 0) + p622;

                return;
            end;

            p621._suppressionAttributeAccum = 0;
            p621.Model:SetAttribute("Suppression", (math.floor(v629 + 0.5)));

            return;
        end;

        p621.MoraleState = v638;
        p621.Model:SetAttribute("MoraleState", v638);
        p621.Model:SetAttribute("Suppression", (math.floor(v629 + 0.5)));
        u313(p621);
    end;

    local u640 = {
        FORMATION = 0,
        THREAT = 1,
        WEAK = 2,
        BROKEN = 3
    };

    local function getBearerSafetyState(p641) -- Line: 3044
        -- upvalues: NWBConfig (ref), GameSettings (ref), u640 (copy)
        if NWBConfig.FlagGuard.AutomaticRetreatEnabled == false then
            p641._bearerSafetyState = "FORMATION";
            p641._bearerSafetyUntil = 0;

            return "FORMATION", 0;
        end;

        local v642 = p641.tickets ~= nil and true or p641.classKey ~= nil;
        local v643;

        if v642 then
            local v644;

            if p641 then
                if (p641.rushTimer or 0) > 0 then
                    v644 = 1;
                else
                    local v645 = p641.tickets or 0;
                    local v646;

                    if p641 then
                        v646 = p641.classKey;
                    else
                        v646 = p641;
                    end;

                    local ClassMaxTickets = GameSettings.GetClassMaxTickets(v646);
                    local v647 = v645 / math.max(ClassMaxTickets, 1);
                    v644 = math.clamp(v647, 0, 1);
                end;
            else
                v644 = 0;
            end;

            v643 = v644 or 1;
        else
            v643 = 1;
        end;

        local v648 = p641.isBroken and "BROKEN" or (v642 and (v643 <= NWBConfig.FlagGuard.NearBreakStrengthRatio or p641._moraleState == "ROUTING") and "WEAK" or (p641._incomingChargeThreat and "THREAT" or "FORMATION"));
        local os_clock_ret = os.clock();
        local v649 = p641._bearerSafetyState or "FORMATION";
        local v650 = u640[v649] or 0;
        local v651 = u640[v648] or 0;
        local v652 = NWBConfig.FlagGuard.DecisionHoldSeconds or 1.5;

        if v650 <= v651 and v648 ~= "FORMATION" then
            p641._bearerSafetyState = v648;
            p641._bearerSafetyUntil = os_clock_ret + v652;
        elseif v651 < v650 and os_clock_ret < (p641._bearerSafetyUntil or 0) then
            v648 = v649;
        else
            p641._bearerSafetyState = v648;
            p641._bearerSafetyUntil = v648 == "FORMATION" and 0 or os_clock_ret + v652;
        end;

        local v653 = 0;
        local v654;

        if v648 == "BROKEN" then
            v654 = NWBConfig.FlagGuard.BrokenPullbackOffset or 9.5;
        elseif v648 == "WEAK" then
            v654 = NWBConfig.FlagGuard.NearBreakPullbackOffset or 9.5;
        else
            v654 = v648 == "THREAT" and (NWBConfig.FlagGuard.IncomingChargePullbackOffset or 6.5) or v653;
        end;

        return v648, v654;
    end;

    function u219.paceWidth(p655, p656) -- Line: 3098
        -- upvalues: GameSettings (ref), RegimentFormation (ref), u237 (copy)
        if p655.isMelee or (p655.isBroken or (p655._flagDetached or (p655.flagAdvanceEnabled or (p655.classKey == "FieldCommander" or (GameSettings.IsFlaglessClass(p655.classKey) or (RegimentFormation.isPresetLayout(p655.ranks, p655.files, p655.classKey) or not (p655._stationarySince and (p656 - p655._stationarySince >= 0.35 and (p656 - (p655._liveLineGeometryAt or (-1 / 0)) <= 1 and (p655._liveLineGeometryAt or 0) >= (p655.lastOrderToken or 0)))))))))) then
            return 0;
        end;

        local v657 = math.min(p655.files, p655._stationaryLineCount or 0, 5) - 1;

        return math.max(0, v657) * u237.RANK_SPACING * 0.5;
    end;

    local function getBearerTarget(p658, p659) -- Line: 3109
        -- upvalues: RegimentFormation (ref), u237 (copy), GameSettings (ref), MatchManager (copy), resolveFormationTarget (ref), getBearerSafetyState (copy), u219 (copy), NWBConfig (ref)
        if p659._flagDetached and (p659._flagDetachedAnchor and p658.IsFlagBearer) then
            p658._detachedFlagTarget = p659._flagDetachedAnchor;

            return CFrame.lookAt(p659._flagDetachedAnchor, p659._flagDetachedAnchor + (p659.anchorCF and (p659.anchorCF.LookVector or Vector3.new(0, 0, -1)) or Vector3.new(0, 0, -1)));
        end;

        local anchorCF = p659.anchorCF;
        local CommandTarget = RegimentFormation.getCommandTarget(anchorCF, p659.lastOrderCount or (p659.files or 1), p659.ranks, p659.files, p659.classKey, u237.ROLE_OFFICER, true);
        local v660;

        if p659.classKey == "Cavalry" then
            v660 = RegimentFormation.MOUNT_SPACING;
        else
            v660 = u237.RANK_SPACING;
        end;

        local v661 = (p659.files - 1) * v660 / 2;
        local v662 = (p659.ranks - 1) * u237.RANK_DEPTH;

        if RegimentFormation.isPresetLayout(p659.ranks, p659.files, p659.classKey) then
            local v663;
            v663, v662 = RegimentFormation.getPreviewSize(p659.ranks, p659.files, p659.classKey);
            v661 = v663 / 2;
        end;

        local v664;

        if p659.classKey == "Cavalry" and RegimentFormation.isPresetLayout(p659.ranks, p659.files, p659.classKey) then
            v664 = v662 + RegimentFormation.MOUNT_DEPTH;
        elseif p659.classKey == "Cavalry" then
            v664 = p659.ranks * RegimentFormation.MOUNT_DEPTH;
        else
            v664 = v662 + u237.FLAG_OFFSET_Z;
        end;

        if p659.flagAdvanceEnabled and (p659.flagAdvanceOrigin and p659.flagAdvanceDirection) then
            local flagState = p659.flagState;

            if p659.isBroken or flagState and (flagState.isDropped or (flagState.isEnemyHeld or flagState.isFriendlyHeld)) then
                p659.flagAdvanceEnabled = false;
                p659.flagAdvanceTarget = nil;
            else
                local os_clock_ret = os.clock();
                local v665 = p659.flagAdvanceStarted or os.clock();
                local math_max_ret = math.max(0, os_clock_ret - v665);
                local math_min_ret = math.min(150, math_max_ret * (p659.classKey == "Cavalry" and GameSettings.CAVALRY_WALK_SPEED or (p659.classKey == "Skirmisher" and GameSettings.SKIRMISHER_WALK_SPEED or GameSettings.WALK_SPEED)));
                local v666 = p659.flagAdvanceOrigin + p659.flagAdvanceDirection * math_min_ret;
                local v667 = MatchManager.isStagingPositionAllowed(p658.CompanyOwner, v666, 2) and resolveFormationTarget(p658, v666, p659.flagAdvanceDirection);

                if v667 then
                    return CFrame.lookAt(v667, v667 + p659.flagAdvanceDirection);
                end;

                p659.flagAdvanceEnabled = false;
            end;
        end;

        if CommandTarget then
            return CommandTarget;
        end;

        local BearerMode = p658.BearerMode;
        local _, v668 = getBearerSafetyState(p659);
        local v669;

        if BearerMode == u237.BEARER_MODE_LEFT then
            v669 = anchorCF * CFrame.new(-(v661 + u237.BEARER_SIDE_OFFSET_X), 0, v664 + u237.BEARER_SIDE_OFFSET_Z + v668);
        elseif BearerMode == u237.BEARER_MODE_RIGHT then
            v669 = anchorCF * CFrame.new(v661 + u237.BEARER_SIDE_OFFSET_X, 0, v664 + u237.BEARER_SIDE_OFFSET_Z + v668);
        elseif BearerMode == u237.BEARER_MODE_PACING then
            local v670 = u219.paceWidth(p659, os.clock());
            v669 = anchorCF * CFrame.new(v670 * (p658.PaceDirection or 1), 0, v664 + v668);
        elseif NWBConfig.FlagSupport and BearerMode == (NWBConfig.FlagSupport.Mode or 4) then
            local v671;

            if p659 then
                if (p659.rushTimer or 0) > 0 then
                    v671 = 1;
                else
                    local v672 = p659.tickets or 0;
                    local v673;

                    if p659 then
                        v673 = p659.classKey;
                    else
                        v673 = p659;
                    end;

                    local ClassMaxTickets = GameSettings.GetClassMaxTickets(v673);
                    local v674 = v672 / math.max(ClassMaxTickets, 1);
                    v671 = math.clamp(v674, 0, 1);
                end;
            else
                v671 = 0;
            end;

            v669 = anchorCF * CFrame.new(0, 0, v664 + math.max((NWBConfig.FlagSupport.FormationPullbackOffset or 14) + (1 - v671) * (NWBConfig.FlagSupport.LowStrengthExtraPullback or 0), v668));
        else
            v669 = anchorCF * CFrame.new(0, 0, v664 + v668);
        end;

        return v669 + (p659._flagStackOffset or Vector3.new(0, 0, 0));
    end;

    local function isLiveFlagCarrierNpc(p675, p676) -- Line: 3177
        local v677;

        if p675 then
            v677 = p675.Model;
        else
            v677 = p675;
        end;

        local v678;

        if p675 then
            v678 = p675.Root;
        else
            v678 = p675;
        end;

        if not (v677 and (v677.Parent and (v678 and v678.Parent))) then
            return false;
        end;

        if not (v677:IsDescendantOf(workspace) and v678:IsDescendantOf(v677)) then
            return false;
        end;

        if (tonumber(p675.Health) or 0) <= 0 or p675._dying then
            return false;
        end;

        return p676 == nil and true or p675.TeamName == p676;
    end;

    local function getHeldCompanyFlagPosition(p679, p680, p681) -- Line: 3186
        -- upvalues: activeNpcs (copy), isLiveFlagCarrierNpc (copy)
        local v682 = p679.Team and p679.Team.Name;
        local v683;

        if p681 then
            v683 = p681.flagState;
        else
            v683 = p681;
        end;

        if not (v682 and (v683 and not (v683.isDropped or (v683.isEnemyHeld or p681.bearerRespawnGate)))) then
            return nil;
        end;

        if not v683.isFriendlyHeld then
            for _, v in ipairs(p681.slots or {}) do
                local v684 = activeNpcs[v];

                if v684 and (v684.IsFlagBearer and (v684.CompanyOwner == p679 and (v684.CompanyIndex == p680 and not (v684._pendingCompanySpawn or (v684._isEnemyFlagCarrier or (v684._friendlyFlagCarrier or (v684._carriedFlagOwner ~= nil or (v684._carriedFlagCompIdx ~= nil or not isLiveFlagCarrierNpc(v684, v682))))))))) then
                    return v684.Root.Position, v;
                end;
            end;

            return nil;
        end;

        local v685 = v683.holderNpcId and activeNpcs[v683.holderNpcId];

        if isLiveFlagCarrierNpc(v685, v682) and not (v685._pendingCompanySpawn or (v685._friendlyFlagCarrier ~= true or (v685._isEnemyFlagCarrier or (v685._carriedFlagOwner ~= p679 or v685._carriedFlagCompIdx ~= p680)))) then
            return v685.Root.Position;
        end;

        return nil;
    end;

    function u17.syncBearerVisual(p686, p687, p688, p689) -- Line: 3214
        -- upvalues: GameSettings (ref), getHeldCompanyFlagPosition (copy), u35 (ref), readyPlayers (copy), u17 (ref)
        local flagState = p688.flagState;

        if not flagState or (p688._flagDeparted or (p688._overrunScheduled or (p688.bearerRespawnGate or (flagState.isDropped or (flagState.isEnemyHeld or (flagState.isFriendlyHeld or GameSettings.IsFlaglessClass(p688.classKey))))))) then
            return;
        end;

        local _, v690 = getHeldCompanyFlagPosition(p686, p687, p688);

        if v690 then
            local _normalFlagVisual = p688._normalFlagVisual;

            if _normalFlagVisual and (_normalFlagVisual.id == v690 and _normalFlagVisual.epoch == p688._flagDropRevision) then
                if p689 then
                    u17.flagVisual:FireClient(p689, "Bearer", p686.UserId, p687, v690, _normalFlagVisual.revision);
                end;
            else
                u35 = math.max(u35, p688._flagDropRevision or 0) + 1;
                _normalFlagVisual = {
                    id = v690,
                    epoch = p688._flagDropRevision,
                    revision = u35
                };
                p688._normalFlagVisual = _normalFlagVisual;

                for i in pairs(readyPlayers) do
                    u17.flagVisual:FireClient(i, "Bearer", p686.UserId, p687, v690, _normalFlagVisual.revision);
                end;

                if p689 and not readyPlayers[p689] then
                    u17.flagVisual:FireClient(p689, "Bearer", p686.UserId, p687, v690, _normalFlagVisual.revision);

                    return _normalFlagVisual;
                end;
            end;

            return _normalFlagVisual;
        end;
    end;

    local function skirmishRangeSquared(p691, p692, p693, p694, p695) -- Line: 3240
        -- upvalues: isLiveFlagCarrierNpc (copy)
        if not (p691 and (p691.Root and not (p691._pendingCompanySpawn or (p691._dying or not (p691.TeamName and (p691.TeamName ~= p692 and (p691.Health or 0) > 0)))))) then
            return p695;
        end;

        local Position = p691.Root.Position;
        local v696 = Position - p693;
        local v697 = v696:Dot(v696);

        if p694 then
            local v698 = Position - p694;
            v697 = math.min(v697, v698:Dot(v698));
        end;

        if v697 < p695 and isLiveFlagCarrierNpc(p691) then
            return v697;
        end;

        return p695;
    end;

    local function u739(p699, p700, u701) -- Line: 3254
        -- upvalues: companies (copy), activeNpcs (copy), isLiveFlagCarrierNpc (copy), GameSettings (ref), u556 (copy), skirmishRangeSquared (copy), u219 (copy), u240 (copy)
        local v702 = companies[p699] and companies[p699][p700];

        if not v702 then
            return false;
        end;

        local v703 = nil;

        if v702.flagState and v702.flagState.isDropped then
            v703 = v702.flagState.worldPos;
        elseif v702.flagState and (v702.flagState.isEnemyHeld or v702.flagState.isFriendlyHeld) then
            local v704 = activeNpcs[v702.flagState.holderNpcId];
            local flagState = v702.flagState;
            v704 = v704;
            local v705;

            if v704 then
                if v704._carriedFlagOwner == p699 then
                    v705 = v704._carriedFlagCompIdx == p700;
                else
                    v705 = false;
                end;
            else
                v705 = v704;
            end;

            local isFriendlyHeld = flagState.isFriendlyHeld;

            if isFriendlyHeld then
                if v704 then
                    if v704._friendlyFlagCarrier == true then
                        isFriendlyHeld = not v704._isEnemyFlagCarrier;

                        if isFriendlyHeld then
                            isFriendlyHeld = v704.TeamName == (p699.Team and p699.Team.Name);
                        end;
                    else
                        isFriendlyHeld = false;
                    end;
                else
                    isFriendlyHeld = v704;
                end;
            end;

            local isEnemyHeld = flagState.isEnemyHeld;

            if isEnemyHeld then
                if v704 then
                    if v704._isEnemyFlagCarrier == true then
                        isEnemyHeld = not v704._friendlyFlagCarrier;

                        if isEnemyHeld then
                            if v704.CompanyOwner == flagState.capturingPlayer then
                                isEnemyHeld = v704.CompanyIndex == flagState.capturingCompIdx;
                            else
                                isEnemyHeld = false;
                            end;
                        end;
                    else
                        isEnemyHeld = false;
                    end;
                else
                    isEnemyHeld = v704;
                end;
            end;

            if v705 and (isFriendlyHeld or isEnemyHeld) and isLiveFlagCarrierNpc(v704) then
                v703 = v704.Root.Position;
            end;
        elseif GameSettings.IsFlaglessClass(v702.classKey) then
            v703 = v702._cachedCenter;

            if v702.classKey == "Cavalry" and #v702.slots == 0 then
                v703 = v702._lastMountedRally;
            end;
        else
            for _, v in ipairs(v702.slots) do
                local v706 = activeNpcs[v];

                if v706 and v706.IsFlagBearer then
                    if isLiveFlagCarrierNpc(v706, p699.Team and p699.Team.Name) then
                        v703 = v706.Root.Position;
                        break;
                    end;
                end;
            end;
        end;

        if u701 and not v703 then
            return true;
        end;

        local u707 = v703 or v702._flagAnchor or (v702._cachedCenter or v702._lastSafeFlagPosition) or v702.anchorCF and v702.anchorCF.Position;

        if not u707 then
            return true;
        end;

        local BEARER_NEARBY_RADIUS = GameSettings.BEARER_NEARBY_RADIUS;
        local u708 = BEARER_NEARBY_RADIUS * BEARER_NEARBY_RADIUS;
        local u709 = (1 / 0);
        local u710 = p699.Team and p699.Team.Name;
        local Team = p699.Team;

        if not (Team and u710) then
            return true;
        end;

        local v711 = v702.classKey == "line_infantry";
        local v712;

        if v711 then
            if (v702._stationaryLineCount or 0) > 0 and #v702.slots > 0 then
                v712 = v702._lineCenter;
            else
                v712 = false;
            end;
        else
            v712 = v711;
        end;

        if v711 then
            for _, v in ipairs(u556) do
                if activeNpcs[v.ShortId] == v then
                    u709 = skirmishRangeSquared(v, u710, u707, v712, u709);

                    if u709 <= u708 and not u701 then
                        return true;
                    end;
                end;
            end;
        end;

        for i, v in pairs(companies) do
            local Team2 = i.Team;

            if Team2 and Team2.Name ~= u710 then
                local v713 = i;

                for i2, v2 in pairs(v) do
                    if v2.classKey ~= "FieldCommander" and not v2.isFieldCommander then
                        local v714, v715;

                        if v711 and (v2.classKey == "Skirmisher" and v2.slots) then
                            v714 = v2;
                            v715 = i2;

                            for _, v3 in ipairs(v2.slots) do
                                local v716 = activeNpcs[v3];

                                if v716 and (v716.CompanyOwner == v713 and v716.CompanyIndex == v715) then
                                    u709 = skirmishRangeSquared(v716, u710, u707, v712, u709);

                                    if u709 <= u708 and not u701 then
                                        return true;
                                    end;
                                end;
                            end;
                        else
                            v714 = v2;
                            v715 = i2;
                        end;

                        if not GameSettings.IsFlaglessClass(v714.classKey) then
                            local flagState = v714.flagState;

                            if flagState and (flagState.isDropped or (flagState.isFriendlyHeld or flagState.isEnemyHeld)) then
                                local v717, v718, v719, v720;
                                local u709, v717, v718, v719, v720;
                                local v721 = 0;

                                while true do
                                    if v721 == 0 then
                                        v721 = -1;
                                        v717 = nil;

                                        if flagState.isDropped then
                                            v721 = 1;
                                            continue;
                                        end;

                                        local v722 = flagState.holderNpcId and activeNpcs[flagState.holderNpcId];
                                        local v723;

                                        if v722 then
                                            if v722._carriedFlagOwner == v713 then
                                                v723 = v722._carriedFlagCompIdx == v715;
                                            else
                                                v723 = false;
                                            end;
                                        else
                                            v723 = v722;
                                        end;

                                        local isFriendlyHeld = flagState.isFriendlyHeld;

                                        if isFriendlyHeld then
                                            if v722 then
                                                if v722._friendlyFlagCarrier == true then
                                                    isFriendlyHeld = not v722._isEnemyFlagCarrier and v722.TeamName == Team2.Name;
                                                else
                                                    isFriendlyHeld = false;
                                                end;
                                            else
                                                isFriendlyHeld = v722;
                                            end;
                                        end;

                                        local isEnemyHeld = flagState.isEnemyHeld;

                                        if isEnemyHeld then
                                            if v722 then
                                                if v722._isEnemyFlagCarrier == true then
                                                    isEnemyHeld = not v722._friendlyFlagCarrier;

                                                    if isEnemyHeld then
                                                        if v722.CompanyOwner == flagState.capturingPlayer then
                                                            isEnemyHeld = v722.CompanyIndex == flagState.capturingCompIdx;
                                                        else
                                                            isEnemyHeld = false;
                                                        end;
                                                    end;
                                                else
                                                    isEnemyHeld = false;
                                                end;
                                            else
                                                isEnemyHeld = v722;
                                            end;
                                        end;

                                        if not (v723 and (isFriendlyHeld or isEnemyHeld) and (not v722._pendingCompanySpawn and isLiveFlagCarrierNpc(v722))) then
                                            v721 = 1;
                                            continue;
                                        end;

                                        if not isEnemyHeld or (flagState.isFriendlyHeld or (v722.TeamName ~= u710 or (not v722.CompanyOwner or v722.CompanyOwner.Team ~= Team))) then
                                            v717 = v722.Root.Position;
                                            v720 = v717 or (flagState.worldPos or v714._lastSafeFlagPosition);

                                            if typeof(v720) ~= "Vector3" or (v720.X ~= v720.X or (v720.Y ~= v720.Y or (v720.Z ~= v720.Z or (math.abs(v720.X) == (1 / 0) or (math.abs(v720.Y) == (1 / 0) or math.abs(v720.Z) == (1 / 0)))))) then
                                                return true;
                                            end;

                                            v718 = v720 - u707;
                                            v719 = v718:Dot(v718);

                                            if u701 or v719 <= u708 then
                                                if not u701 then
                                                    return true;
                                                end;

                                                u709 = math.min(u709, v719);
                                            end;
                                        end;

                                        v721 = 2;
                                        continue;
                                    elseif v721 == 1 then
                                        v721 = -1;
                                        v720 = v717 or (flagState.worldPos or v714._lastSafeFlagPosition);

                                        if typeof(v720) ~= "Vector3" or (v720.X ~= v720.X or (v720.Y ~= v720.Y or (v720.Z ~= v720.Z or (math.abs(v720.X) == (1 / 0) or (math.abs(v720.Y) == (1 / 0) or math.abs(v720.Z) == (1 / 0)))))) then
                                            return true;
                                        end;

                                        v718 = v720 - u707;
                                        v719 = v718:Dot(v718);

                                        if u701 or v719 <= u708 then
                                            if not u701 then
                                                return true;
                                            end;

                                            u709 = math.min(u709, v719);
                                        end;

                                        v721 = 2;
                                        continue;
                                    elseif v721 == 2 then
                                        v721 = -1;
                                        break;
                                    else
                                        break;
                                    end;
                                end;
                            end;
                        end;
                    end;
                end;
            end;
        end;

        local math_floor_ret = math.floor((u707.X - BEARER_NEARBY_RADIUS) / 100);
        local math_floor_ret2 = math.floor((u707.X + BEARER_NEARBY_RADIUS) / 100);
        local math_floor_ret3 = math.floor((u707.Z - BEARER_NEARBY_RADIUS) / 100);
        local math_floor_ret4 = math.floor((u707.Z + BEARER_NEARBY_RADIUS) / 100);
        local isBroken = v702.isBroken;
        local u724 = nil;
        local u725 = nil;
        local u726 = nil;
        local u727 = nil;

        local function visit(p728) -- Line: 3399
            -- upvalues: u219 (ref), u710 (copy), u724 (ref), u725 (ref), companies (ref), u726 (ref), u727 (ref), isBroken (copy), GameSettings (ref), u707 (ref), u701 (copy), u708 (copy), u709 (ref), isLiveFlagCarrierNpc (ref)
            if #p728 >= 64 then
                p728 = u219.combatSide(p728, u710, false, time());
            end;

            for _, v in ipairs(p728) do
                if v.TeamName ~= u710 and not v._pendingCompanySpawn then
                    local CompanyOwner = v.CompanyOwner;
                    local CompanyIndex = v.CompanyIndex;

                    if CompanyOwner ~= u724 or CompanyIndex ~= u725 then
                        u724 = CompanyOwner;
                        u725 = CompanyIndex;

                        if CompanyOwner then
                            CompanyOwner = companies[CompanyOwner];
                        end;

                        if CompanyOwner then
                            CompanyOwner = CompanyOwner[CompanyIndex];
                        end;

                        u726 = CompanyOwner;
                        u727 = u726 and u726.classKey;
                    end;

                    local v729, v730, v731;

                    if u726 then
                        if u727 == "Cavalry" or u727 == "Skirmisher" then
                            if not u726.isFieldCommander then
                                v729 = v.Root;

                                if v729 and (not v._dying and v.Health ~= 0) then
                                    v730 = v729.Position - u707;
                                    v731 = v730:Dot(v730);

                                    if (u701 or v731 <= u708) and (v731 < u709 and isLiveFlagCarrierNpc(v)) then
                                        if not u701 then
                                            return true;
                                        end;

                                        u709 = v731;
                                    end;
                                end;
                            end;
                        else
                            local v732 = isBroken and not u726.isBroken;

                            if v.IsFlagBearer or v732 then
                                local flagState = u726.flagState;
                                local bearerRespawnGate = u726.bearerRespawnGate;

                                if not bearerRespawnGate then
                                    if flagState then
                                        bearerRespawnGate = flagState.isDropped or (flagState.isFriendlyHeld or flagState.isEnemyHeld);
                                    else
                                        bearerRespawnGate = flagState;
                                    end;
                                end;

                                if (v732 and (bearerRespawnGate or not flagState) or not bearerRespawnGate and v.IsFlagBearer) and (u727 ~= "FieldCommander" and not GameSettings.IsFlaglessClass(u727)) then
                                    if not u726.isFieldCommander then
                                        v729 = v.Root;

                                        if v729 and (not v._dying and v.Health ~= 0) then
                                            v730 = v729.Position - u707;
                                            v731 = v730:Dot(v730);

                                            if (u701 or v731 <= u708) and (v731 < u709 and isLiveFlagCarrierNpc(v)) then
                                                if not u701 then
                                                    return true;
                                                end;

                                                u709 = v731;
                                            end;
                                        end;
                                    end;
                                end;
                            end;
                        end;
                    elseif v.IsFlagBearer or v.ClassKey == "Cavalry" and (v._practiceKey ~= nil or v._isPrivateAI == true) then
                        v729 = v.Root;

                        if v729 and (not v._dying and v.Health ~= 0) then
                            v730 = v729.Position - u707;
                            v731 = v730:Dot(v730);

                            if (u701 or v731 <= u708) and (v731 < u709 and isLiveFlagCarrierNpc(v)) then
                                if not u701 then
                                    return true;
                                end;

                                u709 = v731;
                            end;
                        end;
                    end;
                end;
            end;
        end;

        for i = math_floor_ret, math_floor_ret2 do
            local bit32_lshift_ret = bit32.lshift(i + 32768, 16);
            local _ = i;

            for i2 = math_floor_ret3, math_floor_ret4 do
                local v733 = u240[bit32.bor(bit32_lshift_ret, i2 + 32768)];

                if v733 and visit(v733) then
                    return true;
                end;

                local _ = i2;
            end;
        end;

        if u701 and u708 < u709 then
            for i, v in pairs(u240) do
                local v734 = bit32.rshift(i, 16) - 32768;
                local v735 = bit32.band(i, 65535) - 32768;

                if math_floor_ret > v734 or (v734 > math_floor_ret2 or (math_floor_ret3 > v735 or v735 > math_floor_ret4)) then
                    local v736 = math.abs(u707.X - (v734 + 0.5) * 100) - 50;
                    local math_max_ret = math.max(0, v736);
                    local v737 = math.abs(u707.Z - (v735 + 0.5) * 100) - 50;
                    local math_max_ret2 = math.max(0, v737);

                    if math_max_ret * math_max_ret + math_max_ret2 * math_max_ret2 < u709 then
                        visit(v);
                    end;
                end;
            end;
        end;

        local v738;

        if u701 and u709 < (1 / 0) then
            v738 = math.sqrt(u709);
        else
            v738 = nil;
        end;

        return u709 <= u708, v738;
    end;

    local function getReinforcementAnchor(p740, p741, p742) -- Line: 3465
        -- upvalues: u219 (copy), GameSettings (ref), getHeldCompanyFlagPosition (copy)
        if not p742 or (p742.isBroken or (p742._overrunScheduled or p742._flagReturnAttempt)) then
            return nil;
        end;

        if p742.classKey == "Cavalry" then
            return u219.mountedRally(p740, p741, p742);
        end;

        if GameSettings.IsFlaglessClass(p742.classKey) then
            return p742._cachedCenter or p742.anchorCF and p742.anchorCF.Position;
        end;

        if not (p740.Team and p740.Team.Name) then
            return nil;
        end;

        local flagState = p742.flagState;
        local v743 = getHeldCompanyFlagPosition(p740, p741, p742);

        if v743 then
            return v743;
        end;

        if (p742.rushTimer or 0) <= 0 or flagState and flagState.isEnemyHeld then
            return nil;
        end;

        return flagState and flagState.worldPos or p742._lastSafeFlagPosition or p742.anchorCF and p742.anchorCF.Position;
    end;

    local function isBrokenRecoveryEligible(p744, p745, p746, p747) -- Line: 3488
        -- upvalues: u739 (ref), u219 (copy), GameSettings (ref), getHeldCompanyFlagPosition (copy)
        if not (p746 and (p746.isBroken and not p746._overrunScheduled)) then
            return false;
        end;

        if p747 == nil then
            p747 = u739(p744, p745);
        end;

        if p747 or u219.contactBlocks(p746, p744) then
            return false;
        end;

        return (GameSettings.IsFlaglessClass(p746.classKey) or getHeldCompanyFlagPosition(p744, p745, p746)) and true or false;
    end;

    local function advanceBrokenRecoveryTimer(p748, p749, p750, p751, p752) -- Line: 3499
        -- upvalues: isBrokenRecoveryEligible (copy), GameSettings (ref), getDeveloperPerkMultiplier (ref)
        local os_clock_ret = os.clock();
        local v753;

        if p750._recoveryTickAt then
            v753 = os_clock_ret - p750._recoveryTickAt;
        else
            v753 = tonumber(p751) or 0;
        end;

        local math_max_ret = math.max(0, v753);
        p750._recoveryTickAt = os_clock_ret;
        local v754 = isBrokenRecoveryEligible(p748, p749, p750, p752);
        local _recoveryWasBlocked = p750._recoveryWasBlocked;
        local v755 = (p750.brokenTimer or GameSettings.BROKEN_RECOVERY_TIME) - math_max_ret;

        if v754 and not _recoveryWasBlocked then
            local v756 = getDeveloperPerkMultiplier(p748, "SafeRecoveryMultiplier") - 1;
            v755 = v755 - math_max_ret * math.max(0, v756);
        end;

        if not GameSettings.IsFlaglessClass(p750.classKey) then
            if v754 then
                if _recoveryWasBlocked then
                    local v757 = 2 - math.min(math_max_ret, 0.1);
                    v755 = math.max(v755, v757);
                end;
            else
                v755 = math.max(v755, 2);
            end;
        end;

        p750._recoveryWasBlocked = not v754;
        p750.brokenTimer = v755 < 1e-6 and 0 or v755;
        p750._brokenRecoveryEligible = v754;

        if p750.brokenTimer > 0 then
            v754 = false;
        end;

        return v754;
    end;

    local function recoveryStatus(p758, p759, p760) -- Line: 3526
        if not p758.isBroken or p758._overrunScheduled then
            return "";
        end;

        local flagState = p758.flagState;

        return flagState and flagState.isEnemyHeld and "ENEMY_HAS_FLAG" or (flagState and flagState.isDropped and "RESCUE_FLAG" or (p760 and "MOVE_AWAY" or ((p759 or 0) > 0 and "SURVIVE" or "REFORMING")));
    end;

    local function u794(p761, p762, p763, p764, p765, p766) -- Line: 3538
        -- upvalues: companies (copy), activeNpcs (copy), u313 (ref), u739 (ref), GameSettings (ref), shouldProtectFlag (copy), classifyMoraleState (copy), RegimentFormation (ref), u17 (ref), RegimentData (ref), readyPlayers (copy), Server (ref)
        local v767 = companies[p761] and companies[p761][p762];

        if not v767 then
            return;
        end;

        if p763 == nil then
            p763 = v767.isBroken;
        end;

        if v767.classKey == "Cavalry" and v767._slowedCavalry == true ~= (v767.isBroken == true) then
            v767._slowedCavalry = v767.isBroken == true;

            for _, v in v767.slots do
                local v768 = activeNpcs[v];

                if v768 then
                    u313(v768);
                end;
            end;
        end;

        if p764 == nil then
            p764 = v767.brokenTimer;
        end;

        local v769;

        if p766 == nil or p763 then
            p766, v769 = u739(p761, p762, p763);
        else
            v769 = nil;
        end;

        local v770 = (v767.rushTimer or 0) > 0;
        local flagState = v767.flagState;
        local v771 = (p765 or not (flagState and (flagState.isDropped or flagState.isEnemyHeld)) or flagState.isFriendlyHeld) and (p765 or 0) or math.max(0, GameSettings.FLAG_CAPTURE_TIME - flagState.captureAccum);
        local v772 = GameSettings.IsFlaglessClass(v767.classKey);
        local v773 = shouldProtectFlag(v767);
        local v774 = 0;
        local v775 = 0;
        local v776 = 0;
        local v777 = 0;
        local v778 = 0;
        local v779 = Vector3.new(0, 0, 0);
        local v780 = 0;

        for _, v in ipairs(v767.slots) do
            local v781 = activeNpcs[v];

            if v781 then
                if v772 and (v781.Root and (v781.Health > 0 and not v781._dying)) then
                    v779 = v779 + v781.Root.Position;
                    v780 = v780 + 1;
                end;

                v775 = v775 + (v781.Morale or 100);
                v776 = v776 + (v781.Suppression or 0);
                v777 = v777 + 1;

                if v781.IsFlagGuard then
                    v778 = v778 + 1;
                end;

                if v781.IsFlagBearer or (v781._goingForFlag or (v781._isEnemyFlagCarrier or (v781._friendlyFlagCarrier or v781.IsFlagGuard and v773))) then
                    v774 = v774 + 1;
                end;
            end;
        end;

        local v782 = v777 > 0 and (math.floor(v775 / v777) or 100) or 100;
        local v783 = v777 > 0 and math.floor(v776 / v777 + 0.5) or 0;
        v767._moraleState = classifyMoraleState(v782, v783);
        v767._avgSuppression = v783;
        v767._flagGuardCount = v778;
        local v784 = "NWB_Company" .. tostring(p762) .. "_";
        local v785;

        if p763 then
            if p766 or not v769 then
                if p766 then
                    if v769 then
                        local math_floor_ret = math.floor(v769);
                        v785 = "blocked|" .. tostring(math_floor_ret) .. "|" .. tostring(GameSettings.BEARER_NEARBY_RADIUS);
                    else
                        v785 = "unknown||" .. tostring(GameSettings.BEARER_NEARBY_RADIUS);
                    end;
                else
                    v785 = "clear||" .. tostring(GameSettings.BEARER_NEARBY_RADIUS);
                end;
            else
                local v786 = GameSettings.BEARER_NEARBY_RADIUS + 1;
                local math_floor_ret = math.floor(v769);
                local math_max_ret = math.max(v786, math_floor_ret);
                v785 = "clear|" .. tostring(math_max_ret) .. "|" .. tostring(GameSettings.BEARER_NEARBY_RADIUS);
            end;
        else
            v785 = "";
        end;

        if p763 then
            v785 = v785 .. "|" .. string.format("%.3f", workspace:GetServerTimeNow());
        end;

        if p761:GetAttribute(v784 .. "RecoveryRange") ~= v785 then
            p761:SetAttribute(v784 .. "RecoveryRange", v785);
        end;

        local v787;

        if v767.isBroken and not v767._overrunScheduled then
            local flagState2 = v767.flagState;
            v787 = flagState2 and flagState2.isEnemyHeld and "ENEMY_HAS_FLAG" or (flagState2 and flagState2.isDropped and "RESCUE_FLAG" or (p766 and "MOVE_AWAY" or ((p764 or 0) > 0 and "SURVIVE" or "REFORMING")));
        else
            v787 = "";
        end;

        local v788 = v784 .. "RallyUntil";
        local v789;

        if v767.classKey == "Cavalry" then
            v789 = GameSettings.RiderRegroupDeadline(v767, workspace:GetServerTimeNow());

            if v789 then
                if p763 then
                    if #v767.slots == 0 then
                        v787 = "RALLY_EMPTY";
                    else
                        v787 = "RALLY";
                    end;
                else
                    v787 = "REMOUNT";
                end;
            elseif p763 then
                v787 = "RIDE";
            end;
        else
            v789 = nil;
        end;

        if p761:GetAttribute(v788) ~= v789 then
            p761:SetAttribute(v788, v789);
        end;

        if p761:GetAttribute(v784 .. "RecoveryStatus") ~= v787 then
            p761:SetAttribute(v784 .. "RecoveryStatus", v787);
        end;

        if v767._holdSquare and (p763 or not (RegimentFormation.isSquareLayout(v767.ranks, v767.files, v767.classKey) or v767._queuedFormation)) then
            v767._holdSquare = nil;
            v767._squareAnchor = nil;
            u17.resetSquareBrace(p761, p762, v767);
            p761:SetAttribute(v784 .. "SquareHeld", nil);
        end;

        p761:SetAttribute(v784 .. "MoraleState", v767._moraleState);
        p761:SetAttribute(v784 .. "Suppression", v783);
        p761:SetAttribute(v784 .. "GuardCount", v778);
        local v790 = (v767._flagDetached or v767.flagAdvanceEnabled) and true or nil;

        if p761:GetAttribute(v784 .. "SeparateColours") ~= v790 then
            p761:SetAttribute(v784 .. "SeparateColours", v790);
        end;

        if p761:GetAttribute(v784 .. "DetachedSlots") ~= v774 then
            p761:SetAttribute(v784 .. "DetachedSlots", v774);
        end;

        p761:SetAttribute(v784 .. "GuardMode", v767.flagGuardModeExplicit and (v767.flagGuardMode or "AUTO") or "AUTO");
        p761:SetAttribute(v784 .. "StrengthReason", v767.strengthReason or "STEADY");
        p761:SetAttribute(v784 .. "StrengthRate", v767.strengthRate or 0);
        p761:SetAttribute(v784 .. "RushRemaining", (math.max(0, v767.rushTimer or 0)));
        p761:SetAttribute(v784 .. "RushDuration", GameSettings.GetRushDuration(RegimentData.IsPrivateServerMode(), nil, v767.classKey));
        local ClassMaxTickets = GameSettings.GetClassMaxTickets(v767.classKey);
        local math_min_ret = math.min(v767.tickets, ClassMaxTickets);
        local v791 = v772 and (v780 > 0 and v779 / v780) or nil;
        local _strengthBroadcastSnapshot = v767._strengthBroadcastSnapshot;
        local v792;

        if _strengthBroadcastSnapshot then
            v792 = not (v791 or _strengthBroadcastSnapshot.marker) or v791 and _strengthBroadcastSnapshot.marker and (v791 - _strengthBroadcastSnapshot.marker).Magnitude < 0.5;
        else
            v792 = _strengthBroadcastSnapshot;
        end;

        if not (_strengthBroadcastSnapshot and (_strengthBroadcastSnapshot.tickets == math_min_ret and (_strengthBroadcastSnapshot.broken == p763 and (_strengthBroadcastSnapshot.timer == p764 and (_strengthBroadcastSnapshot.enemy == p766 and (_strengthBroadcastSnapshot.rushing == v770 and (_strengthBroadcastSnapshot.morale == v782 and (_strengthBroadcastSnapshot.flagTimer == v771 and v792)))))))) then
            v767._strengthBroadcastRevision = (v767._strengthBroadcastRevision or 0) + 1;
            v767._strengthBroadcastSnapshot = {
                tickets = math_min_ret,
                broken = p763,
                timer = p764,
                enemy = p766,
                rushing = v770,
                morale = v782,
                flagTimer = v771,
                marker = v791
            };
        end;

        local _strengthBroadcastRecipients = v767._strengthBroadcastRecipients;

        if not _strengthBroadcastRecipients then
            _strengthBroadcastRecipients = setmetatable({}, {
                __mode = "k"
            });
            v767._strengthBroadcastRecipients = _strengthBroadcastRecipients;
        end;

        local _strengthBroadcastRevision = v767._strengthBroadcastRevision;
        local os_clock_ret = os.clock();
        v767._nextFieldReturnAt = os_clock_ret + 1.25;

        for i in pairs(readyPlayers) do
            local v793 = _strengthBroadcastRecipients[i];

            if not (v793 and (v793.revision == _strengthBroadcastRevision and os_clock_ret - v793.time < 1)) then
                Server.NpcCompanyStrength.Fire(i, p762, math_min_ret, p763, p761.UserId, p764, p766, v770, v782, v771, v791);

                if not v793 then
                    v793 = {};
                    _strengthBroadcastRecipients[i] = v793;
                end;

                v793.revision = _strengthBroadcastRevision;
                v793.time = os_clock_ret;
            end;
        end;
    end;

    local u795 = {};
    local u796 = false;

    local function scheduleCasualtyPresentation(p797, p798, p799, p800) -- Line: 3687
        -- upvalues: u795 (ref), u796 (ref), companies (copy), Players (ref), u794 (ref), syncCompanies (copy)
        local v801 = u795[p797];

        if not v801 then
            v801 = {};
            u795[p797] = v801;
        end;

        local v802 = v801[p798];

        if not v802 or v802.comp ~= p799 then
            v802 = {
                strength = false,
                comp = p799
            };
            v801[p798] = v802;
        end;

        v802.strength = v802.strength or p800;

        if u796 then
            return;
        end;

        u796 = true;
        task.delay(0.1, function() -- Line: 3701
            -- upvalues: u795 (ref), u796 (ref), companies (ref), Players (ref), u794 (ref), syncCompanies (ref)
            local v803 = u795;
            u795 = {};
            u796 = false;

            for i, v in pairs(v803) do
                local v804 = companies[i];

                if i.Parent == Players and v804 then
                    local v805 = i;
                    local v806 = false;

                    for i2, v2 in pairs(v) do
                        if v804[i2] == v2.comp then
                            v806 = true;

                            if v2.strength then
                                u794(v805, i2);
                            end;
                        end;
                    end;

                    if v806 then
                        syncCompanies(v805);
                    end;
                end;
            end;
        end);
    end;

    local function u818(p807, p808, p809, p810, p811) -- Line: 3721
        -- upvalues: MatchManager (copy), activeNpcs (copy), companies (copy), GameSettings (ref), getDeveloperPerkMultiplier (ref), u237 (copy), classifyMoraleState (copy), recordObjectiveSupport (copy), u311 (ref)
        if not MatchManager.isBattleActive() then
            return;
        end;

        if not (p807 and activeNpcs[p807.ShortId]) then
            return;
        end;

        if p807._pendingCompanySpawn == true then
            return;
        end;

        if p807.Health <= 0 or p807._dying then
            return;
        end;

        local CompanyOwner = p807.CompanyOwner;

        if p807._testOwner and not (p807._testLine.testLive and (p809 and p809.CompanyOwner == p807._testOwner)) then
            return;
        end;

        if p809 and (p809._testOwner and (not p809._testLine.testLive or CompanyOwner ~= p809._testOwner)) then
            return;
        end;

        local v812 = CompanyOwner and companies[CompanyOwner] and companies[CompanyOwner][p807.CompanyIndex];

        if v812 and v812._ownerTestInvulnerable == true then
            return;
        end;

        if v812 and (v812.classKey == "Artillery" and ((v812.rushTimer or 0) > 0 and os.clock() < (v812.artilleryRecoveryProtectionUntil or 0))) then
            return;
        end;

        if v812 and ((v812.rushTimer or 0) > 0 and (p810 ~= "RANGED" and (p810 ~= "ARTILLERY" and (not GameSettings.IsFlaglessClass(v812.classKey) and p807.IsFlagBearer)))) then
            return;
        end;

        if p809 and v812 then
            v812.lastAttackerPlayer = p809.CompanyOwner;
            v812.lastAttackerCompIdx = p809.CompanyIndex;
        end;

        if p809 then
            p808 = p808 * GameSettings.GetUnitMultiplier(p809.CompanyOwner, p810 == "MELEE" and "melee" or "ranged");
        end;

        local Health = p807.Health;

        if p808 < Health then
            p808 = p808 * getDeveloperPerkMultiplier(CompanyOwner, "IncomingDamageMultiplier");
        end;

        if p811 then
            p808 = math.min(p808, p811);
        end;

        if p810 == "RANGED" and (v812 and (v812.classKey == "Cavalry" and (Health >= 100 and (p809 and (p809.Root and (p807.Root and (p809.TeamName ~= p807.TeamName and Health <= p808))))))) then
            local Magnitude = (p809.Root.Position - p807.Root.Position).Magnitude;

            if Magnitude > 45 then
                local v813 = (v812._glancingFire or 0) + math.clamp((Magnitude - 45) / 75, 0, 1) * 0.45;

                if v813 >= 0.999999999 then
                    p808 = math.min(p808 * 0.72, Health * 0.8);
                    v813 = math.max(0, v813 - 1);
                end;

                v812._glancingFire = v813;
            end;
        end;

        p807._lastDamageKind = p810 or "UNKNOWN";
        p807._movingWhenLastHit = p807.Humanoid and p807.Humanoid.MoveDirection.Magnitude > 0.05 and true or false;
        local v814;

        if p807.MeleeState == nil then
            v814 = false;
        else
            v814 = p807.MeleeState ~= u237.MELEE_NONE;
        end;

        p807._inMeleeWhenLastHit = v814;
        p807.Health = math.max(0, p807.Health - p808);
        local v815 = Health - p807.Health;
        p807._closeRideHit = nil;

        if v815 > 0 and (p810 == "RANGED" and (v812 and (v812.classKey == "Cavalry" and (p809 and (p809.Root and (p807.Root and (p809.TeamName ~= p807.TeamName and (p809.Root.Position - p807.Root.Position).Magnitude <= 45))))))) then
            p807._closeRideHit = true;
            p807.Morale = math.max(0, (p807.Morale or 100) - 25);
            p807.MoraleState = classifyMoraleState(p807.Morale, p807.Suppression or 0);
        end;

        if MatchManager.CompanyCareerService then
            local v816;

            if p809 then
                v816 = p809._crewCredit or p809;
            else
                v816 = p809;
            end;

            pcall(MatchManager.CompanyCareerService.RecordDamage, MatchManager.CompanyCareerService, p807, v816, v815);
        end;

        recordObjectiveSupport(v812, p809, v815);

        if p807._isRDebugCompany == true then
            local v817;

            if p809 then
                v817 = p809.CompanyOwner;
            else
                v817 = p809;
            end;

            if p807.Health <= 0 and (v817 and (v817.Parent and (v817.Team and v817.Team.Name ~= p807.TeamName))) then
                v817:SetAttribute("NWB_RDebugPracticeKills", (tonumber(v817:GetAttribute("NWB_RDebugPracticeKills")) or 0) + 1);
            end;
        elseif p809 and p809.CompanyOwner then
            MatchManager.onPlayerDamage(p809.CompanyOwner, v815, p809._crewCredit or p809);
        end;

        if p807.Health <= 0 then
            p807._dying = true;
            u311(p807.ShortId, p809, p810);
        end;
    end;

    local function resolveMusketHit(p819, p820, p821, p822, p823) -- Line: 3824
        -- upvalues: companies (copy), u237 (copy), activeNpcs (copy), RegimentFormation (ref), u818 (ref), GameSettings (ref), combatRayParams (copy)
        local CompanyOwner = p819.CompanyOwner;
        local v824 = CompanyOwner and companies[CompanyOwner] and companies[CompanyOwner][p819.CompanyIndex];
        local v825 = nil;
        local v826 = nil;
        local v827, v828;

        if v824 and (p820.Role == u237.ROLE_RANKER and (v824.classKey == "line_infantry" and (p819.TeamName ~= p820.TeamName and (p819.Root and (p819.Model and ((p821 - p819.Root.Position).Magnitude <= 5 and (p819.Health > 0 and not (p819._dying or (activeNpcs[p819.ShortId] ~= p819 or (p823 <= 0 or RegimentFormation.isSquareLayout(v824.ranks, v824.files, v824.classKey))))))))))) then
            local Position = p819.Root.Position;
            local v829 = 8.5;
            local v830 = 0;
            local v831 = 0;
            local v832 = 8.5;

            for _, v in v824.slots do
                local v833 = activeNpcs[v];

                if v833 and (v833 ~= p819 and (v833.Root and (v833.Model and (v833.Health > 0 and not (v833._dying or (v833._pendingCompanySpawn or (v833._downUntil or (v833.CompanyOwner ~= CompanyOwner or (v833.CompanyIndex ~= p819.CompanyIndex or v833.TeamName ~= p819.TeamName))))))))) then
                    local v834 = v833.Root.Position - Position;
                    local Magnitude = v834.Magnitude;

                    if Magnitude < 4.8 then
                        v830 = v830 + 1;
                    end;

                    if Magnitude < 3.5 then
                        v831 = v831 + 1;
                    end;

                    if v829 > Magnitude and (v833.Role == u237.ROLE_RANKER and not (v833.IsFlagBearer or (v833._isEnemyFlagCarrier or v833._friendlyFlagCarrier))) then
                        local v835 = v834:Dot(p822);

                        if v835 > 0.5 and (v834 - p822 * v835).Magnitude <= 2.4 or Magnitude < 1 and (v833.Root.Position - p821):Dot(p822) >= 0 then
                            v829 = Magnitude + math.min(2, (v834 - p822 * v835).Magnitude * 1.5);

                            if v829 < v832 then
                                v826 = v825;
                                v825 = v833;
                                local v836 = v832;
                                v832 = v829;
                                v829 = v836;
                            else
                                v826 = v833;
                            end;
                        end;
                    end;
                end;
            end;

            if v830 < 3 then
                v825 = nil;
            end;

            v827 = v831 >= 3 and true or v830 >= 7;
            v828 = v831 >= 4 and true or v830 >= 8;
        else
            v827 = nil;
            v828 = nil;
        end;

        local Health = p819.Health;
        u818(p819, GameSettings.MUSKET_DAMAGE, p820, "RANGED");

        if not v825 or Health <= p819.Health then
            return;
        end;

        for i = 1, v828 and v826 and 2 or 1 do
            local v837;

            if i == 1 then
                v837 = v825;
            else
                v837 = v826;
            end;

            if activeNpcs[v837.ShortId] ~= v837 or (v837._dying or (v837.Health <= 0 or not (v837.Root and (v837.Model and not (v837.IsFlagBearer or (v837._isEnemyFlagCarrier or v837._friendlyFlagCarrier)))))) then
                break;
            end;

            local v838 = v837.Root.Position - p821;

            if p823 < v838.Magnitude or v838.Magnitude > 0.01 and v838:Dot(p822) <= 0 then
                break;
            end;

            if v838.Magnitude > 0.01 then
                local v839;

                if i == 1 then
                    v839 = { p819.Model };
                else
                    v839 = { p819.Model, v825.Model };
                end;

                combatRayParams.FilterDescendantsInstances = v839;
                local v840 = workspace:Raycast(p821, v838, combatRayParams);

                if v840 and not v840.Instance:IsDescendantOf(v837.Model) then
                    break;
                end;
            end;

            if not v827 then
                v824._packedShotReady = not v824._packedShotReady;

                if v824._packedShotReady then
                    break;
                end;
            end;

            local Health2 = v837.Health;
            u818(v837, GameSettings.MUSKET_DAMAGE, p820, "RANGED");

            if Health2 <= v837.Health then
                break;
            end;

            local _ = i;
        end;
    end;

    local u841 = nil;

    local function u878(p842, p843, p844, p845) -- Line: 3891
        -- upvalues: u231 (ref), GameSettings (ref), u219 (copy), u240 (copy), NWBConfig (ref), u841 (ref), companies (copy), getDeveloperPerkMultiplier (ref), u232 (ref), u233 (ref), classifyMoraleState (copy)
        if not u231 then
            return;
        end;

        local v846 = p843 - p842;
        local Magnitude = v846.Magnitude;

        if Magnitude < 1 then
            return;
        end;

        local Unit = v846.Unit;
        local MORALE_NEAR_MISS_DIST = GameSettings.MORALE_NEAR_MISS_DIST;
        local v847 = u219.ridePositions();
        local v848 = Magnitude + MORALE_NEAR_MISS_DIST;
        local v849 = Magnitude + 2;
        local math_max_ret = math.max(MORALE_NEAR_MISS_DIST, 0.01);
        local v850 = (math.min(p842.X, p843.X) - MORALE_NEAR_MISS_DIST) / 100;
        local math_floor_ret = math.floor(v850);
        local v851 = (math.max(p842.X, p843.X) + MORALE_NEAR_MISS_DIST) / 100;
        local math_floor_ret2 = math.floor(v851);
        local v852 = (math.min(p842.Z, p843.Z) - MORALE_NEAR_MISS_DIST) / 100;
        local math_floor_ret3 = math.floor(v852);
        local v853 = (math.max(p842.Z, p843.Z) + MORALE_NEAR_MISS_DIST) / 100;
        local math_floor_ret4 = math.floor(v853);
        local v854 = nil;
        local v855 = nil;
        local v856 = nil;
        local v857 = p845 or 1;
        local v858 = nil;
        local v859 = nil;
        local v860 = nil;
        local v861 = nil;
        local v862 = 0;
        local v863 = nil;

        for i = math_floor_ret, math_floor_ret2 do
            local bit32_lshift_ret = bit32.lshift(i + 32768, 16);
            local _ = i;

            for i2 = math_floor_ret3, math_floor_ret4 do
                local v864 = u240[bit32.bor(bit32_lshift_ret, i2 + 32768)];
                local v865;

                if v864 then
                    v865 = i2;

                    for _, v in ipairs(u219.combatSide(v864, p844, false, u219.rideStamp)) do
                        if v.TeamName ~= p844 and v.Health > 0 then
                            local Root = v.Root;

                            if Root then
                                local v866 = v847[Root];

                                if not v866 then
                                    v866 = Root.Position;
                                    v847[Root] = v866;
                                end;

                                local v867 = v866 - p842;

                                if v848 >= v867.Magnitude then
                                    local v868 = v867:Dot(Unit);

                                    if v868 > -2 and v868 < v849 then
                                        local Magnitude2 = (v866 - (p842 + Unit * v868)).Magnitude;

                                        if Magnitude2 <= MORALE_NEAR_MISS_DIST then
                                            if not v856 then
                                                local Suppression = NWBConfig.Suppression;
                                                v854 = GameSettings.MORALE_LOSS_BASE;
                                                v859 = Suppression.NearMissGain;
                                                v863 = Suppression.Maximum;
                                                v855 = Suppression.States;
                                                v856 = u841 or {
                                                    byOwner = {}
                                                };
                                                u841 = nil;
                                                v861 = v856.byOwner;
                                            end;

                                            local CompanyOwner = v.CompanyOwner;
                                            local CompanyIndex = v.CompanyIndex;
                                            local v869 = CompanyOwner or false;
                                            local v870;

                                            if v869 == v858 then
                                                v870 = v860;
                                            else
                                                v870 = v861[v869];
                                            end;

                                            if not v870 or v870.index ~= CompanyIndex then
                                                local v871;

                                                if CompanyOwner then
                                                    v871 = companies[CompanyOwner];
                                                else
                                                    v871 = CompanyOwner;
                                                end;

                                                if v871 then
                                                    v871 = v871[CompanyIndex];
                                                end;

                                                local v872;

                                                if v871 then
                                                    v872 = v871.disciplineProfile;
                                                else
                                                    v872 = v871;
                                                end;

                                                if v872 then
                                                    v872 = v872.suppressionMultiplier;
                                                end;

                                                local v873 = (type(v872) ~= "number" or v872 ~= v872) and 1 or v872;

                                                if not v870 then
                                                    v862 = v862 + 1;
                                                    v870 = v856[v862];

                                                    if not v870 then
                                                        v870 = {};
                                                        v856[v862] = v870;
                                                    end;

                                                    v870.modifier = getDeveloperPerkMultiplier(CompanyOwner, "MoraleLossMultiplier");

                                                    if v862 == 1 then
                                                        v858 = v869;
                                                        v860 = v870;
                                                    else
                                                        v861[v869] = v870;
                                                    end;
                                                end;

                                                v870.index = CompanyIndex;
                                                v870.scale = math.clamp(v873, 0.78, 1);
                                                local v874;

                                                if v871 then
                                                    if (v871.chantTimer or 0) > 0 then
                                                        v874 = true;
                                                    else
                                                        v874 = u232 and (v871.momentumTimer or 0) > 0;
                                                    end;
                                                else
                                                    v874 = v871;
                                                end;

                                                v870.resists = v874;
                                            end;

                                            local v875 = 1 - Magnitude2 / math_max_ret;
                                            local v876 = v854 * (0.35 + v875 * 0.65) * v857 * v870.scale;
                                            local v877 = v859 * (0.3 + v875 * 0.7) * v857 * v870.scale;

                                            if v870.resists then
                                                v876 = v876 * GameSettings.CHANT_SUPPRESSION_RESIST;
                                                v877 = v877 * GameSettings.CHANT_SUPPRESSION_RESIST;
                                            end;

                                            if u233 and v866.Y - p842.Y >= NWBConfig.Terrain.HighGroundMinimum then
                                                v876 = v876 * NWBConfig.Terrain.HighGroundSuppressionResistance;
                                                v877 = v877 * NWBConfig.Terrain.HighGroundSuppressionResistance;
                                            end;

                                            if v.IsFlagGuard then
                                                v876 = v876 * NWBConfig.FlagGuard.SuppressionResistance;
                                                v877 = v877 * NWBConfig.FlagGuard.SuppressionResistance;
                                            end;

                                            local math_max_ret2 = math.max(0, (v.Morale or 100) - v876 * v870.modifier);
                                            local math_clamp_ret = math.clamp((v.Suppression or 0) + v877, 0, v863);
                                            v.Morale = math_max_ret2;
                                            v.Suppression = math_clamp_ret;
                                            v.MoraleState = classifyMoraleState(math.min(math_max_ret2, 100), math_clamp_ret, v855);
                                        end;
                                    end;
                                end;
                            end;
                        end;
                    end;
                else
                    v865 = i2;
                end;
            end;
        end;

        if v856 then
            if v862 > 1 then
                table.clear(v861);
            end;

            u841 = v856;
        end;
    end;

    u310 = function(p879, p880) -- Line: 4012
        -- upvalues: u237 (copy), GameSettings (ref), sendRelevantCombat (copy), Server (ref), activeNpcs (copy), isUnansweredCharge (copy), NWBConfig (ref), companies (copy), RegimentData (ref), getDeveloperPerkMultiplier (ref), classifyMoraleState (copy), u17 (ref), u4 (ref), u818 (ref)
        if p879.MeleeState == p880 then
            return;
        end;

        p879.MeleeState = p880;
        p879._meleePathAccum = 0;
        p879.MeleeTimer = (u237.MELEE_DURATIONS[p880] or 0) + math.random() * 0.2;
        p879._meleePursuitAccum = math.random() * 0.2;

        if p880 == u237.MELEE_BOT_START or (p880 == u237.MELEE_UP_START or p880 == u237.MELEE_IDLE) then
            p879.MeleeHasHit = false;
        end;

        local v881;

        if (p880 == u237.MELEE_BOT_ATK or p880 == u237.MELEE_UP_ATK) and (p879.ClassKey == "line_infantry" and (p879.MeleeTarget and (p879.MeleeTarget.ClassKey == "Cavalry" and (p879.MeleeTarget.Root and (p879.Root and ((p879.MeleeTarget.Root.Position - p879.Root.Position).Magnitude <= GameSettings.MELEE_ENGAGE_RANGE + 3.5 and os.clock() >= (p879._hopReady or 0))))))) then
            p879._hopReady = os.clock() + 1.45;
            v881 = p880 == u237.MELEE_BOT_ATK and GameSettings.RideCue.ThrustLow or GameSettings.RideCue.ThrustHigh;
        else
            v881 = p880;
        end;

        sendRelevantCombat(p879, Server.NpcMeleeState.Fire, v881);

        if (p880 == u237.MELEE_BOT_ATK or p880 == u237.MELEE_UP_ATK) and (p879.MeleeTarget and not p879.MeleeHasHit) then
            local MeleeTarget = p879.MeleeTarget;

            if MeleeTarget and (activeNpcs[MeleeTarget.ShortId] and (MeleeTarget.TeamName ~= p879.TeamName and (MeleeTarget.Root.Position - p879.Root.Position).Magnitude <= GameSettings.MELEE_ENGAGE_RANGE + 3.5)) then
                local v882 = math.clamp((p879.Morale or 100) / 100, 0, 1) * 0.5 + 0.5;
                local v883, v884 = isUnansweredCharge(p879, MeleeTarget);
                local v885;

                if MeleeTarget.ClassKey == "Cavalry" then
                    v885 = true;
                elseif v884 then
                    v885 = v884.classKey == "Cavalry";
                else
                    v885 = v884;
                end;

                local v886;

                if v885 then
                    v886 = NWBConfig.Melee.AttackDamageVsCavalry;
                else
                    v886 = NWBConfig.Melee.AttackDamage;
                end;

                local v887 = (v886 or GameSettings.MELEE_DAMAGE) * v882;
                local DeveloperPerks = NWBConfig.DeveloperPerks;
                local CompanyOwner = p879.CompanyOwner;
                local v888 = CompanyOwner and companies[CompanyOwner] and companies[CompanyOwner][p879.CompanyIndex];

                if RegimentData.IsPrivateServerMode() and (DeveloperPerks and (DeveloperPerks.UserIds and (CompanyOwner and DeveloperPerks.UserIds[CompanyOwner.UserId]))) then
                    v887 = v887 * (DeveloperPerks.MeleeDamageMultiplier or 1);
                end;

                local os_clock_ret = os.clock();

                if v888 and os_clock_ret < (v888._screenBreakthroughUntil or 0) then
                    v887 = v887 * (NWBConfig.Melee.ScreenInterceptionAttackerDamageMultiplier or 0.72);
                end;

                if v888 and os_clock_ret < (v888._screenDefenseUntil or 0) then
                    v887 = v887 * (NWBConfig.Melee.ScreenInterceptionDefenderDamageMultiplier or 1.35);
                end;

                if v883 then
                    v887 = math.max(v887 * (NWBConfig.Melee.UnansweredChargeDamageMultiplier or 1.35), NWBConfig.Melee.UnansweredChargeMinimumDamage or 46);
                    local v889 = (NWBConfig.Melee.UnansweredChargeMoraleLoss or 8) * getDeveloperPerkMultiplier(MeleeTarget.CompanyOwner, "MoraleLossMultiplier");
                    MeleeTarget.Morale = math.max(0, (MeleeTarget.Morale or 100) - v889);
                    MeleeTarget.Suppression = math.clamp((MeleeTarget.Suppression or 0) + (NWBConfig.Melee.UnansweredChargeSuppression or 10), 0, NWBConfig.Suppression.Maximum);
                    MeleeTarget.MoraleState = classifyMoraleState(MeleeTarget.Morale, MeleeTarget.Suppression);
                    v884._unansweredChargeUntil = os.clock() + (NWBConfig.Melee.UnansweredChargePressureSeconds or 2.5);
                end;

                local v890 = v888 or p879._testLine;
                local v891 = v884 or MeleeTarget._testLine;

                if v890 and (v890.classKey == "line_infantry" and (v891 and (v891.classKey ~= "Cavalry" and (p879.Role == u237.ROLE_RANKER and not p879.IsFlagBearer)))) then
                    v887 = v887 * ((v890.rushTimer or 0) > 0 and not v890.isBroken and 2.05 or (v890.isMelee and not v890.isBroken and 1.8 or 1.32));
                end;

                if v890 and (v890.classKey == "line_infantry" and (v891 and v891.classKey == "Cavalry")) then
                    local v892 = u17.squareDefends(v890, os_clock_ret);
                    local _lineSince = MeleeTarget._lineSince;

                    if _lineSince then
                        if os_clock_ret - MeleeTarget._lineSince > 1.35 then
                            _lineSince = os_clock_ret - (MeleeTarget._lineNear or 0) < 0.5;
                        else
                            _lineSince = false;
                        end;
                    end;

                    local _, _, v893 = GameSettings.MountedMatchup(v891, v890, v892, _lineSince);
                    v887 = v887 * v893;
                end;

                u4(p879);
                u818(MeleeTarget, v887, p879, "MELEE");
                p879.MeleeHasHit = true;
            end;
        end;

        if p879.MeleeTarget and (p880 == u237.MELEE_BOT_ATK or p880 == u237.MELEE_UP_ATK) then
            local v894 = p879.MeleeTarget.Root and p879.MeleeTarget.Root.Position;

            if v894 then
                local Vector3_new_ret = Vector3.new(v894.X - p879.Root.Position.X, 0, v894.Z - p879.Root.Position.Z);

                if Vector3_new_ret.Magnitude > 0.01 then
                    p879.AimAlign.CFrame = CFrame.lookAt(p879.Root.Position, p879.Root.Position + Vector3_new_ret.Unit);
                end;
            end;
        end;
    end;

    local function u938(u895, p896, u897) -- Line: 4115
        -- upvalues: u237 (copy), MatchManager (copy), OfficerWeapons (ref), GameSettings (ref), isFiniteVector3 (ref), u938 (ref), u231 (ref), NWBConfig (ref), NWBCombatRules (ref), u313 (ref), RegimentData (ref), companies (copy), RegimentFormation (ref), NewPlayerService (ref), activeNpcs (copy), getDeveloperPerkMultiplier (ref), raycastPastFriendlyNpcs (copy), resolveMusketHit (copy), u878 (ref), Server (ref), sendRelevantCombat (copy)
        if u895._lineSalvo then
            u895._lineSalvo = nil;
        end;

        if p896 == u237.WEAPON_FIRE and (u895.ClassKey == "Cavalry" or not MatchManager.isBattleActive()) then
            return;
        end;

        local u898 = OfficerWeapons.Range(u895.Role, GameSettings.COMBAT_RANGE);

        if p896 == u237.WEAPON_FIRE and (u898 < GameSettings.COMBAT_RANGE and (u895.Root and (isFiniteVector3(u897) and (u897 - u895.Root.Position).Magnitude > u898 + 3))) then
            u895.WeaponTarget = nil;
            u938(u895, u237.WEAPON_IDLE, nil);

            return;
        end;

        if p896 == u237.WEAPON_FIRE and not isFiniteVector3(u897) then
            if u895.WeaponTarget and (u895.WeaponTarget.Root and isFiniteVector3(u895.WeaponTarget.Root.Position)) then
                u897 = u895.WeaponTarget.Root.Position;
            else
                if not u895.Root then
                    return;
                end;

                u897 = u895.Root.Position + u895.Root.CFrame.LookVector * GameSettings.COMBAT_RANGE;
            end;
        end;

        if p896 == u237.WEAPON_FIRE and (u897 and u231) then
            local v899 = u895.Root and u895.Root.Position + Vector3.new(0, 1.5, 0);

            if not isFiniteVector3(v899) then
                return;
            end;

            if not isFiniteVector3(u897) then
                if u895.WeaponTarget and u895.WeaponTarget.Root then
                    u897 = u895.WeaponTarget.Root.Position;
                else
                    u897 = v899 + u895.Root.CFrame.LookVector * GameSettings.COMBAT_RANGE;
                end;
            end;

            if not isFiniteVector3(u897) then
                return;
            end;

            local v900 = u897 - v899;

            if v900.Magnitude > 1 then
                local v901 = 1 - math.clamp((u895.Morale or 100) / 100, 0, 1);
                local math_clamp_ret = math.clamp((u895.Suppression or 0) / NWBConfig.Suppression.Maximum, 0, 1);
                local v902 = NWBConfig.Suppression.AimPenaltyDegrees * (v901 + math_clamp_ret);

                if v902 > 0.01 then
                    u897 = v899 + NWBCombatRules.musketDirection(v900.Unit, v902, math.random(), math.random()) * v900.Magnitude;
                end;
            end;
        end;

        u895.WeaponState = p896;
        u895.WeaponTimer = u237.WEAPON_DURATIONS[p896] or 0;
        local math_clamp_ret = math.clamp((u895.Morale or 100) / 100, 0, 1);

        if p896 == u237.WEAPON_MAKE_READY or (p896 == u237.WEAPON_MAKEREADY_IDLE or (p896 == u237.WEAPON_TO_AIM or p896 == u237.WEAPON_AIM_IDLE)) then
            u895.WeaponTimer = u895.WeaponTimer * (NWBConfig.TacticalAI.LowMoraleAimTimeMultiplier + (NWBConfig.TacticalAI.HighMoraleAimTimeMultiplier - NWBConfig.TacticalAI.LowMoraleAimTimeMultiplier) * math_clamp_ret);
        elseif p896 == u237.WEAPON_RELOAD_IDLE or p896 == u237.WEAPON_RELOAD then
            u895.WeaponTimer = u895.WeaponTimer * (NWBConfig.TacticalAI.LowMoraleReloadTimeMultiplier + (NWBConfig.TacticalAI.HighMoraleReloadTimeMultiplier - NWBConfig.TacticalAI.LowMoraleReloadTimeMultiplier) * math_clamp_ret);
        end;

        u313(u895);

        if RegimentData.IsDeveloperCompanyPlayer(u895.CompanyOwner) then
            u895.WeaponTimer = math.max(0.08, u895.WeaponTimer * NWBConfig.DeveloperCompany.WeaponTimeMultiplier);
        end;

        if p896 == u237.WEAPON_FIRE then
            u895.HasBullet = false;
        end;

        if p896 == u237.WEAPON_TO_AIM then
            u895.AimAlign.Enabled = true;
        elseif p896 == u237.WEAPON_FIRE or p896 == u237.WEAPON_IDLE then
            u895.AimAlign.Enabled = false;
        end;

        if p896 == u237.WEAPON_FIRE then
            u895._pendingShotExpires = 0;
            u895._pendingShotConsumed = false;
            u895._pendingShotToken = (u895._pendingShotToken or 0) + 1;
            local _pendingShotToken = u895._pendingShotToken;
            local WeaponTarget = u895.WeaponTarget;

            if u895.CompanyOwner and u895.ClassKey == "line_infantry" then
                local v903 = companies[u895.CompanyOwner] and companies[u895.CompanyOwner][u895.CompanyIndex];

                if v903 and ((v903.ranks or 1) >= 4 or RegimentFormation.isPresetLayout(v903.ranks or 1, v903.files or 1, v903.classKey)) then
                    local os_clock_ret = os.clock();

                    if os_clock_ret - (v903._volleySample or -10) > 0.55 then
                        v903._volleySample = os_clock_ret;
                        v903._volleyCount = 0;
                    end;

                    v903._volleyCount = v903._volleyCount + 1;
                    local _volleyCount = v903._volleyCount;
                    local math_ceil_ret = math.ceil((v903._cachedCount or #v903.slots) * 0.5);

                    if _volleyCount == math.max(3, math_ceil_ret) then
                        v903._massVolleyUntil = os_clock_ret + 9;
                    end;
                end;
            end;

            if not isFiniteVector3(u897) then
                u897 = nil;
            end;

            if u895.CompanyOwner then
                NewPlayerService.fired(u895.CompanyOwner);
                task.defer(function() -- Line: 4226
                    -- upvalues: u895 (copy), _pendingShotToken (copy), MatchManager (ref), activeNpcs (ref), u897 (ref), isFiniteVector3 (ref), WeaponTarget (copy), GameSettings (ref), companies (ref), getDeveloperPerkMultiplier (ref), NWBConfig (ref), u237 (ref), RegimentFormation (ref), NWBCombatRules (ref), raycastPastFriendlyNpcs (ref), u898 (copy), resolveMusketHit (ref), u878 (ref), Server (ref), sendRelevantCombat (ref)
                    if u895._pendingShotToken ~= _pendingShotToken or u895._pendingShotConsumed == true then
                        return;
                    end;

                    if not MatchManager.isBattleActive() then
                        return;
                    end;

                    if not (activeNpcs[u895.ShortId] and (u895.Health > 0 and u895.Root)) then
                        return;
                    end;

                    u895._pendingShotConsumed = true;
                    local v904 = u895.Root.Position + Vector3.new(0, 1.5, 0);
                    local v905 = u897;

                    if not isFiniteVector3(v905) and (WeaponTarget and WeaponTarget.Root) then
                        v905 = WeaponTarget.Root.Position;
                    end;

                    if not (isFiniteVector3(v904) and isFiniteVector3(v905)) then
                        return;
                    end;

                    local v906 = v905 - v904;

                    if v906.Magnitude <= 1 then
                        return;
                    end;

                    local Unit = v906.Unit;
                    local v907 = u895.ClassKey == "Skirmisher" and GameSettings.BULLET_SPREAD_SKIRMISHER_MIN or GameSettings.BULLET_SPREAD_MIN;
                    local v908 = u895.ClassKey == "Skirmisher" and GameSettings.BULLET_SPREAD_SKIRMISHER_MAX or GameSettings.BULLET_SPREAD_MAX;
                    local v909 = (1 - math.clamp((u895.Morale or 100) / 100, 0, 1)) * (GameSettings.MORALE_SPREAD_MAX_MULT - 1);
                    local v910 = (v907 + math.random() * (v908 - v907)) * (1 + v909);
                    local CompanyOwner = u895.CompanyOwner;
                    local v911 = CompanyOwner and companies[CompanyOwner] and companies[CompanyOwner][u895.CompanyIndex];
                    local v912 = getDeveloperPerkMultiplier(CompanyOwner, "AccuracyMultiplier");

                    if v911 then
                        local disciplineProfile = v911.disciplineProfile;
                        v912 = v912 / math.clamp(disciplineProfile and disciplineProfile.spreadMultiplier or 1, 0.88, 1);

                        for _, v in pairs(NWBConfig.FireModes) do
                            if v.Id == v911.fireMode then
                                v912 = v912 * (v.AccuracyMultiplier or 1);
                                break;
                            end;
                        end;

                        if (v911.chantTimer or 0) > 0 then
                            v912 = v912 * (NWBConfig.Chant.AccuracyMultiplier or 1);
                        end;

                        if u895.ClassKey ~= "Skirmisher" and NWBConfig.FormationFire then
                            local math_clamp_ret2 = math.clamp(v911._formationCohesion or 1, 0, 1);
                            local v913 = NWBConfig.FormationFire.OutOfLineCohesion or 0.45;
                            local math_max_ret = math.max(NWBConfig.FormationFire.InLineCohesion or 0.8, v913 + 0.01);
                            local math_clamp_ret3 = math.clamp((math_clamp_ret2 - v913) / (math_max_ret - v913), 0, 1);
                            local v914 = NWBConfig.FormationFire.OutOfLineAccuracyMultiplier or 0.9;
                            v912 = v912 * (v914 + ((NWBConfig.FormationFire.InLineAccuracyMultiplier or 1.06) - v914) * math_clamp_ret3);
                        end;
                    end;

                    if u895.ClassKey == "line_infantry" and u895.Role == u237.ROLE_OFFICER then
                        v912 = v912 * (u895.IsFlagBearer and 0.13 or 0.46);
                    end;

                    local v915 = WeaponTarget and (WeaponTarget.CompanyOwner and companies[WeaponTarget.CompanyOwner]) and companies[WeaponTarget.CompanyOwner][WeaponTarget.CompanyIndex];
                    local v916, v917, v918;

                    if v915 and not (v915.isBroken or (v915.classKey == "Artillery" or (RegimentFormation.isPresetLayout(v915.ranks, v915.files, v915.classKey) or not NWBCombatRules.canUseLineGeometry(NWBConfig.Terrain, os.clock(), v915._stationarySince, v915._liveLineGeometryAt, v915._formationCohesion or 0, v915._stationaryLineCount or 0)))) then
                        v916 = v915._liveLineAxis;
                        v917 = v915._liveLineWidth;
                        v918 = v915._liveLineDepth;
                    else
                        v916 = nil;
                        v917 = nil;
                        v918 = nil;
                    end;

                    local v919 = NWBCombatRules.positionalAccuracyMultiplier(NWBConfig.Terrain, v904, v905, v916, v917, v918);

                    if v919 > 1 and (WeaponTarget and (WeaponTarget.Root and (activeNpcs[WeaponTarget.ShortId] == WeaponTarget and NWBCombatRules.hasRecentClearSight(NWBConfig.Terrain, u895, WeaponTarget, v904, v905, os.clock())))) then
                        v912 = v912 * v919;
                    end;

                    if v915 and (v915.classKey ~= "Cavalry" and (v911 and (v911.classKey == "line_infantry" or v911.classKey == "Skirmisher"))) then
                        v910 = v910 * 0.86;
                    end;

                    local v920 = v912 * GameSettings.GetUnitMultiplier(u895.CompanyOwner, "accuracy");
                    local v921 = v910 / math.max(v920, 0.05);

                    if u895.Humanoid and u895.Humanoid.MoveDirection.Magnitude > 0.05 then
                        v921 = v921 * (u895.ClassKey == "Skirmisher" and GameSettings.BULLET_SPREAD_MOVE_SKIRMISHER_MULT or GameSettings.BULLET_SPREAD_MOVE_MULT);
                    end;

                    local v922 = NWBCombatRules.musketDirection(Unit, v921, math.random(), math.random());
                    local v923 = raycastPastFriendlyNpcs(v904, v922 * u898, u895);
                    local v924 = v904 + v922 * u898;

                    if v923 then
                        v924 = v923.Position;
                        local Instance2 = v923.Instance;

                        if Instance2 then
                            Instance2 = Instance2:FindFirstAncestorWhichIsA("Model");
                        end;

                        if Instance2 then
                            Instance2 = tonumber(Instance2.Name:match("^NPC_(%d+)$"));
                        end;

                        if Instance2 then
                            Instance2 = activeNpcs[Instance2];
                        end;

                        if Instance2 and Instance2.TeamName ~= u895.TeamName then
                            resolveMusketHit(Instance2, u895, v923.Position, v922, u898 - v923.Distance);
                        elseif WeaponTarget and (WeaponTarget.Model and v923.Instance:IsDescendantOf(WeaponTarget.Model)) then
                            resolveMusketHit(WeaponTarget, u895, v923.Position, v922, u898 - v923.Distance);
                        end;
                    end;

                    local v925 = 1;

                    if v911 then
                        for _, v in pairs(NWBConfig.FireModes) do
                            if v.Id == v911.fireMode then
                                v925 = v.SuppressionMultiplier or 1;
                                break;
                            end;
                        end;
                    end;

                    u878(v904, v924, u895.TeamName, v925);
                    Server.NpcFire.Fire(CompanyOwner, u895.ShortId, v924);
                    sendRelevantCombat(u895, Server.NpcFire.Fire, v924, CompanyOwner);
                end);
            else
                local v926 = u895.Root.Position + Vector3.new(0, 1.5, 0);
                local v927 = u897 and u897 - v926;

                if not isFiniteVector3(v927) then
                    return;
                end;

                if v927.Magnitude <= 1 then
                    return;
                end;

                local Unit = v927.Unit;
                local v928 = (1 - (u895.Morale or 100) / 100) * (GameSettings.MORALE_SPREAD_MAX_MULT - 1);
                local v929 = u895.ClassKey == "Skirmisher" and GameSettings.BULLET_SPREAD_SKIRMISHER_MIN or GameSettings.BULLET_SPREAD_MIN;
                local v930 = u895.ClassKey == "Skirmisher" and GameSettings.BULLET_SPREAD_SKIRMISHER_MAX or GameSettings.BULLET_SPREAD_MAX;
                local v931 = (v929 + math.random() * (v930 - v929)) * (1 + v928);
                local CompanyOwner = u895.CompanyOwner;
                local v932 = CompanyOwner and companies[CompanyOwner] and companies[CompanyOwner][u895.CompanyIndex];

                if v932 then
                    v932 = v932.disciplineProfile;
                end;

                local v933 = v931 * math.clamp(v932 and v932.spreadMultiplier or 1, 0.88, 1);

                if u895.Humanoid and u895.Humanoid.MoveDirection.Magnitude > 0.05 then
                    v933 = v933 * (u895.ClassKey == "Skirmisher" and GameSettings.BULLET_SPREAD_MOVE_SKIRMISHER_MULT or GameSettings.BULLET_SPREAD_MOVE_MULT);
                end;

                local UnitMultiplier = GameSettings.GetUnitMultiplier(u895.CompanyOwner, "accuracy");
                local v934 = v933 / math.max(UnitMultiplier, 0.05);
                local v935 = NWBCombatRules.musketDirection(Unit, v934, math.random(), math.random());
                local v936 = raycastPastFriendlyNpcs(v926, v935 * u898, u895);
                local v937 = v926 + v935 * u898;

                if v936 then
                    v937 = v936.Position;
                    local Instance2 = v936.Instance;

                    if Instance2 then
                        Instance2 = Instance2:FindFirstAncestorWhichIsA("Model");
                    end;

                    if Instance2 then
                        Instance2 = tonumber(Instance2.Name:match("^NPC_(%d+)$"));
                    end;

                    if Instance2 then
                        Instance2 = activeNpcs[Instance2];
                    end;

                    if Instance2 and Instance2.TeamName ~= u895.TeamName then
                        resolveMusketHit(Instance2, u895, v936.Position, v935, u898 - v936.Distance);
                    end;
                end;

                u878(v926, v937, u895.TeamName);
                sendRelevantCombat(u895, Server.NpcFire.Fire, v937);
            end;
        end;

        sendRelevantCombat(u895, Server.NpcWeaponState.Fire, p896);
    end;

    local function isFormationLineNpc(p939, p940) -- Line: 4492
        -- upvalues: shouldProtectFlag (copy)
        local v941;

        if p939 then
            if p939.Health > 0 then
                v941 = p939.Root and not p939.IsFlagBearer and not (p939.IsFlagGuard and shouldProtectFlag(p940) or (p939._goingForFlag or p939._isEnemyFlagCarrier)) and not p939._friendlyFlagCarrier;
            else
                v941 = false;
            end;
        else
            v941 = p939;
        end;

        return v941;
    end;

    local function getStableFormationCapacity(p942) -- Line: 4503
        -- upvalues: activeNpcs (copy), shouldProtectFlag (copy)
        local math_max_ret = math.max(p942.lastOrderCount or 0, 0);

        for _, v in ipairs(p942.slots) do
            local v943 = activeNpcs[v];
            local v944;

            if v943 then
                if v943.Health > 0 then
                    v944 = v943.Root and not (v943.IsFlagBearer or v943.IsFlagGuard and shouldProtectFlag(p942) or (v943._goingForFlag or v943._isEnemyFlagCarrier)) and not v943._friendlyFlagCarrier;
                else
                    v944 = false;
                end;
            else
                v944 = v943;
            end;

            if v944 then
                math_max_ret = math.max(math_max_ret, v943.RegimentSlotIndex or 0);
            end;
        end;

        return math.max(math_max_ret, 1);
    end;

    local function getFormationOccupancy(p945, p946) -- Line: 4514
        -- upvalues: activeNpcs (copy), shouldProtectFlag (copy)
        local v947 = {};

        for _, v in ipairs(p945.slots) do
            local v948 = activeNpcs[v];
            local v949;

            if v948 then
                v949 = v948.RegimentSlotIndex;
            else
                v949 = v948;
            end;

            if v ~= p946 then
                local v950;

                if v948 then
                    if v948.Health > 0 then
                        v950 = v948.Root and not (v948.IsFlagBearer or v948.IsFlagGuard and shouldProtectFlag(p945) or (v948._goingForFlag or v948._isEnemyFlagCarrier)) and not v948._friendlyFlagCarrier;
                    else
                        v950 = false;
                    end;
                else
                    v950 = v948;
                end;

                if v950 and (v949 and v949 >= 1) then
                    v947[v949] = v948;
                end;
            end;
        end;

        return v947;
    end;

    local function compactCasualtyRow(p951, p952) -- Line: 4530
        if p951 and p951.classKey ~= "Artillery" then
            p951._closeRanksPending = true;
            p951._nextFormationMaintenance = 0;
        end;

        return p951, p952;
    end;

    function u219.resizeFormation(p953, p954) -- Line: 4540
        -- upvalues: RegimentFormation (ref)
        if RegimentFormation.isPresetLayout(p953.ranks, p953.files, p953.classKey) then
            p953.files = p954;

            return;
        end;

        if p953.classKey == "Cavalry" then
            p953._nextFormationMaintenance = 0;
        end;

        if (p953.originalRanks or p953.ranks) ~= 1 or p953.classKey == "Artillery" then
            p953.files = math.clamp(p953.originalFiles or (p953.files or 1), 1, p954);
            p953.ranks = math.ceil(p954 / p953.files);

            return;
        end;

        local math_max_ret = math.max(1, p954);
        p953.ranks = 1;
        p953.files = math_max_ret;
    end;

    local function findVacantFormationSlot(p955, p956) -- Line: 4555
        -- upvalues: getFormationOccupancy (copy), getStableFormationCapacity (copy), RegimentFormation (ref), u219 (copy)
        local v957 = getFormationOccupancy(p955);
        local v958 = getStableFormationCapacity(p955);
        local v959 = RegimentFormation.lineCapacity(p955, p955.ranks, p955.files);

        if v959 then
            u219.resizeFormation(p955, v959);

            for _, v in ipairs(RegimentFormation.lineSeatOrder(v959, p955.files)) do
                if not v957[v] then
                    return v, v959;
                end;
            end;
        end;

        local math_floor_ret = math.floor(p956 or v958);
        local math_clamp_ret = math.clamp(math_floor_ret, 1, v958);

        if not v957[math_clamp_ret] then
            return math_clamp_ret, v958;
        end;

        local math_max_ret = math.max(p955.files or 1, 1);
        local v960 = math.floor((math_clamp_ret - 1) / math_max_ret) * math_max_ret + 1;
        local math_min_ret = math.min(v960 + math_max_ret - 1, v958);

        for i = 1, math_max_ret do
            local v961 = math_clamp_ret - i;
            local v962 = math_clamp_ret + i;

            if v960 <= v961 and not v957[v961] then
                return v961, v958;
            end;

            if v962 <= math_min_ret and not v957[v962] then
                return v962, v958;
            end;

            local _ = i;
        end;

        for i = 1, v958 do
            if not v957[i] then
                return i, v958;
            end;

            local _ = i;
        end;

        local v963 = v958 + 1;
        p955.lastOrderCount = v963;
        u219.resizeFormation(p955, v963);

        return v963, v963;
    end;

    function u219.replaceEmptyCavalry(p964, p965, p966) -- Line: 4587
        -- upvalues: Players (ref), u312 (ref)
        if p966.classKey ~= "Cavalry" or (#p966.slots ~= 0 or (p966.isBroken or (p966._scatterCommitted or (p966._overrunScheduled or (p964.Parent ~= Players or p964:GetAttribute("IsSpectator") == true))))) then
            return;
        end;

        u312(p964, p965);
    end;

    function u219.casualtyCS(p967, p968, p969, p970, p971) -- Line: 4593
        -- upvalues: GameSettings (ref), NWBConfig (ref), NWBCombatRules (ref)
        if p967.classKey == "Cavalry" then
            return (GameSettings.CAVALRY_CASUALTY_CS or 4) + (p968._closeRideHit and 3 or 0);
        end;

        local CompanyStrength = NWBConfig.CompanyStrength;
        local v972;

        if p968._lastDamageKind == "RANGED" then
            v972 = not (p967.isMelee or (p968._inMeleeWhenLastHit or p967._incomingChargeThreat));

            if v972 then
                if (p967._unansweredChargeUntil or 0) <= p971 then
                    v972 = (p967._screenBreakthroughUntil or 0) <= p971;
                else
                    v972 = false;
                end;
            end;
        else
            v972 = false;
        end;

        local v973 = p969 * (CompanyStrength.CasualtyStrengthLossMultiplier or 1) * NWBCombatRules.closeShootoutLossMultiplier(CompanyStrength, p970, v972);
        local v974 = math.max(1, v973) + (p967._csRemainder or 0);
        local math_floor_ret = math.floor(v974 + 0.5);
        local math_max_ret = math.max(1, math_floor_ret);
        p967._csRemainder = v974 - math_max_ret;

        return math_max_ret;
    end;

    function u219.contactBlocks(p975, u976) -- Line: 4608
        -- upvalues: u240 (copy), activeNpcs (copy)
        local _cachedCenter = p975._cachedCenter;

        local function close(p977) -- Line: 4610
            -- upvalues: u240 (ref), u976 (copy)
            if typeof(p977) ~= "Vector3" then
                return false;
            end;

            for i = math.floor((p977.X - 15) / 100), math.floor((p977.X + 15) / 100) do
                local v978 = i;

                for i2 = math.floor((p977.Z - 15) / 100), math.floor((p977.Z + 15) / 100) do
                    local bit32_lshift_ret = bit32.lshift(v978 + 32768, 16);
                    local v979 = u240[bit32.bor(bit32_lshift_ret, i2 + 32768)];
                    local v980;

                    if v979 then
                        v980 = i2;

                        for _, v in ipairs(v979) do
                            if v.TeamName and (v.TeamName ~= u976.Team.Name and (v.Root and not (v._dying or (v._pendingCompanySpawn or (v.Health or 0) <= 0)))) then
                                local v981 = v.Root.Position - p977;

                                if v981:Dot(v981) <= 225 then
                                    return true;
                                end;
                            end;
                        end;
                    else
                        v980 = i2;
                    end;
                end;
            end;

            return false;
        end;

        if not u976.Team then
            return true;
        end;

        if close(_cachedCenter) then
            return true;
        end;

        local flagState = p975.flagState;

        if flagState and not (flagState.isDropped or flagState.isEnemyHeld) then
            local v982 = flagState.holderNpcId and activeNpcs[flagState.holderNpcId];
            local v983 = v982 and (v982.Root and v982.Root.Position) or p975._flagAnchor;

            if v983 ~= _cachedCenter and close(v983) then
                return true;
            end;
        end;

        return false;
    end;

    function u219.csRecovery(p984, p985, p986) -- Line: 4637
        -- upvalues: u219 (copy), NWBConfig (ref)
        if (p984._nearestEnemyDistance or (1 / 0)) <= 15 or p986 and u219.contactBlocks(p984, p986) then
            return 0, "ENEMY IN CONTACT";
        end;

        local CompanyStrength = NWBConfig.CompanyStrength;

        if p985 then
            return CompanyStrength.NearRecoveryPerSecond or 1, "ENEMY NEARBY";
        end;

        return CompanyStrength.FarRecoveryPerSecond or 3, "SAFE DISTANCE";
    end;

    function u219.stepRushClock(p987, p988, p989) -- Line: 4644
        local v990 = p987.rushTimer or 0;

        if v990 <= 0 then
            p987._rushEnds = nil;

            return false;
        end;

        if not p987._rushEnds then
            p987._rushEnds = p989 + math.max(0, v990 - p988);
        end;

        local math_min_ret = math.min(v990, p987._rushEnds - p989);
        p987.rushTimer = math.max(0, math_min_ret);

        if p987.rushTimer > 0 then
            return false;
        end;

        p987._rushEnds = nil;

        return true;
    end;

    u311 = function(p991, p992, p993) -- Line: 4654
        -- upvalues: activeNpcs (copy), MatchManager (copy), companies (copy), u237 (copy), u231 (ref), u219 (copy), NWBConfig (ref), u240 (copy), getDeveloperPerkMultiplier (ref), classifyMoraleState (copy), readyPlayers (copy), Server (ref), farLastSent (copy), cancelNpcMove (ref), GameSettings (ref), ArtilleryConfig (ref), collectObjectiveSupport (copy), u555 (ref), u355 (ref), registerBrokenFlagRecoveryPressure (copy), scheduleCasualtyPresentation (copy), u794 (ref)
        local u994 = activeNpcs[p991];

        if not u994 or u994._casualtyRecorded then
            return;
        end;

        u994._casualtyRecorded = true;
        local v995 = p992 and p992._testOwner and p992._testOwner == u994.CompanyOwner;

        if not (v995 or (u994._testOwner or not MatchManager.CompanyCareerService)) then
            local v996;

            if p992 then
                v996 = p992._crewCredit or p992;
            else
                v996 = p992;
            end;

            local v997;

            if p992 then
                v997 = p992._crewAssists;
            else
                v997 = p992;
            end;

            pcall(MatchManager.CompanyCareerService.RecordDeath, MatchManager.CompanyCareerService, u994, v996, v997);
        end;

        local v998 = companies[u994.CompanyOwner] and companies[u994.CompanyOwner][u994.CompanyIndex];
        local v999;

        if p993 == "MELEE" or v998 and v998.isMelee == true then
            v999 = true;
        elseif type(u994.MeleeState) == "number" then
            v999 = u994.MeleeState ~= u237.MELEE_NONE;
        else
            v999 = false;
        end;

        local v1000;

        if v999 == true then
            v1000 = u994.Role == u237.ROLE_RANKER;
        else
            v1000 = false;
        end;

        if v1000 then
            u994.HasBullet = false;
        end;

        local IsFlagBearer = u994.IsFlagBearer;
        local _isEnemyFlagCarrier = u994._isEnemyFlagCarrier;
        local _friendlyFlagCarrier = u994._friendlyFlagCarrier;
        local _carriedFlagOwner = u994._carriedFlagOwner;
        local _carriedFlagCompIdx = u994._carriedFlagCompIdx;
        local _carriedFlagOwner2 = u994._carriedFlagOwner;
        local _carriedFlagCompIdx2 = u994._carriedFlagCompIdx;
        local v1001 = u994._lastValidWorldPosition or u994.Root and u994.Root.Position or (u994.RegimentTarget or Vector3.new(0, 0, 0));

        if p993 ~= "VOID" and u994.Root then
            v1001 = u994.Root.Position;
        end;

        local v1002 = u994.Humanoid and u994.Humanoid.MoveDirection.Magnitude > 0.05;
        local CompanyOwner = u994.CompanyOwner;
        local CompanyIndex = u994.CompanyIndex;

        if p993 == "MELEE" and (CompanyOwner and CompanyIndex) then
            local v1003 = companies[CompanyOwner] and companies[CompanyOwner][CompanyIndex];

            if v1003 then
                v1003._recentMeleeCasualties = v1003._recentMeleeCasualties or {};
                table.insert(v1003._recentMeleeCasualties, os.clock());
            end;
        end;

        if u231 then
            local v1004 = u219.ridePositions();
            local DeathShockRadius = NWBConfig.Suppression.DeathShockRadius;
            local v1005 = DeathShockRadius * DeathShockRadius;
            local math_floor_ret = math.floor((v1001.X - DeathShockRadius) / 100);
            local math_floor_ret2 = math.floor((v1001.X + DeathShockRadius) / 100);
            local math_floor_ret3 = math.floor((v1001.Z - DeathShockRadius) / 100);
            local math_floor_ret4 = math.floor((v1001.Z + DeathShockRadius) / 100);
            local v1006 = {};

            for i = math_floor_ret, math_floor_ret2 do
                local v1007 = i;

                for i2 = math_floor_ret3, math_floor_ret4 do
                    local bit32_lshift_ret = bit32.lshift(v1007 + 32768, 16);
                    local v1008 = u240[bit32.bor(bit32_lshift_ret, i2 + 32768)];
                    local v1009;

                    if v1008 then
                        v1009 = i2;

                        for _, v in ipairs(u219.combatSide(v1008, u994.TeamName, true, u219.rideStamp)) do
                            if v ~= u994 and (v.TeamName == u994.TeamName and (v.Health > 0 and v.Root)) then
                                local Root = v.Root;
                                local v1010 = v1004[Root];

                                if not v1010 then
                                    v1010 = Root.Position;
                                    v1004[Root] = v1010;
                                end;

                                local v1011 = v1010 - v1001;
                                local v1012 = v1011:Dot(v1011);

                                if v1012 <= v1005 then
                                    local v1013 = 1 - math.sqrt(v1012) / DeathShockRadius;
                                    local v1014 = v.IsFlagGuard and NWBConfig.FlagGuard.DeathShockResistance or 1;
                                    v.Suppression = math.clamp((v.Suppression or 0) + NWBConfig.Suppression.DeathShockGain * v1013 * v1014, 0, NWBConfig.Suppression.Maximum);
                                    local v1015 = v1006[v.CompanyOwner or false];

                                    if v1015 == nil then
                                        v1015 = getDeveloperPerkMultiplier(v.CompanyOwner, "MoraleLossMultiplier");
                                        v1006[v.CompanyOwner or false] = v1015;
                                    end;

                                    local v1016 = NWBConfig.Suppression.DeathMoraleLoss * v1013 * v1014 * v1015;

                                    if u994._closeRideHit and (v.CompanyOwner == u994.CompanyOwner and v.CompanyIndex == u994.CompanyIndex) then
                                        v1016 = v1016 + 14 * v1013;
                                    end;

                                    v.Morale = math.max(0, (v.Morale or 100) - v1016);
                                    v.MoraleState = classifyMoraleState(v.Morale, v.Suppression);
                                end;
                            end;
                        end;
                    else
                        v1009 = i2;
                    end;
                end;
            end;
        end;

        for i in pairs(readyPlayers) do
            Server.NpcDespawn.Fire(i, p991);

            if farLastSent[i] then
                farLastSent[i][p991] = nil;
            end;
        end;

        cancelNpcMove(u994);

        if u994._goingForFlag then
            local v1017 = u994._targetFlagOwner or CompanyOwner;
            local v1018 = companies[v1017] and companies[v1017][u994._targetFlagCompIdx or CompanyIndex];

            if v1018 and v1018.flagState then
                local flagState = v1018.flagState;

                if flagState.pickupNpcId == p991 then
                    flagState.pickupNpcId = nil;
                end;

                for i = #(flagState.captureNpcs or {}), 1, -1 do
                    if flagState.captureNpcs[i] == p991 then
                        table.remove(flagState.captureNpcs, i);
                        break;
                    end;

                    local _ = i;
                end;
            end;
        end;

        if u994.Pathfinder then
            pcall(function() -- Line: 4773
                -- upvalues: u994 (copy)
                u994.Pathfinder:Stop();
            end);
            pcall(function() -- Line: 4774
                -- upvalues: u994 (copy)
                u994.Pathfinder:Destroy();
            end);
            u994.Pathfinder = nil;
        end;

        if u994.Model then
            u994.Model:Destroy();
        end;

        if not (CompanyOwner and CompanyIndex) then
            if u994._testOwner and (p992 and p992.CompanyOwner == u994._testOwner) then
                local v1019 = v1002 and GameSettings.TICKET_COST_MOVING_RANGE or GameSettings.TICKET_COST_STATIONARY_RANGE;
                local v1020;

                if p993 == "MELEE" then
                    v1020 = NWBConfig.CompanyStrength.MeleeDeathCost or 1.5;
                else
                    v1020 = math.random(v1019[1], v1019[2]) * (NWBConfig.CompanyStrength.RangedDeathCostMultiplier or 1);
                end;

                if u994.ClassKey == "Cavalry" or u994._testLine and u994._testLine.classKey == "Cavalry" then
                    v1020 = GameSettings.CAVALRY_CASUALTY_CS;
                end;

                MatchManager.onPracticeCasualty(u994._testOwner, u994, u994, v1020, p992);
            end;

            activeNpcs[p991] = nil;

            return;
        end;

        local v1021 = companies[CompanyOwner] and companies[CompanyOwner][CompanyIndex];

        if not v1021 then
            activeNpcs[p991] = nil;

            return;
        end;

        if v1021 and v1021.classKey ~= "Artillery" then
            v1021._closeRanksPending = true;
            v1021._nextFormationMaintenance = 0;
        end;

        local v1022;

        if u994._lastDamageKind == "ARTILLERY" then
            v1022 = u994._artilleryDamageProfile == "ROUND_SHOT" and true or u994._artilleryDamageProfile == "IMPACT";
        else
            v1022 = false;
        end;

        local v1023;

        if u994._lastDamageKind == "RANGED" or v1022 then
            if u994._movingWhenLastHit == true then
                v1023 = v1021.classKey ~= "Skirmisher";
            else
                v1023 = false;
            end;
        else
            v1023 = v1022;
        end;

        local v1024 = v1002 and v1021.classKey ~= "Skirmisher" and GameSettings.TICKET_COST_MOVING_RANGE or GameSettings.TICKET_COST_STATIONARY_RANGE;

        if v1023 then
            v1024 = NWBConfig.CompanyStrength.MovingShotDeathCostRange;
        end;

        local v1025 = u994._lastDamageKind == "MELEE";
        local math_random_ret = math.random(v1024[1], v1024[2]);
        local v1026;

        if v1025 then
            v1026 = (NWBConfig.CompanyStrength.MeleeDeathCost or 1.5) * (NWBConfig.CompanyStrength.MeleeDeathCostMultiplier or 1);
        else
            v1026 = math_random_ret * (NWBConfig.CompanyStrength.RangedDeathCostMultiplier or 1);

            if u994._inMeleeWhenLastHit == true then
                v1026 = v1026 * (NWBConfig.CompanyStrength.MeleeEngagedShotDeathCostMultiplier or 0.5);
            end;
        end;

        if v1022 then
            v1026 = v1026 * ArtilleryConfig.CannonballCasualtyStrengthMultiplier;
        end;

        if v1021.classKey == "Artillery" then
            if v1025 then
                v1026 = v1026 * GameSettings.ARTILLERY_MELEE_STRENGTH_MULTIPLIER;
            elseif p992 and (p992.Root and (v1001 and (p992.Root.Position - v1001).Magnitude <= GameSettings.ARTILLERY_CLOSE_FIRE_RADIUS)) then
                v1026 = v1026 * GameSettings.ARTILLERY_CLOSE_FIRE_STRENGTH_MULTIPLIER;
            end;
        end;

        if CompanyOwner then
            MatchManager.onPlayerDeath(CompanyOwner, u994, v995);
        end;

        local v1027 = false;

        for i = #v1021.slots, 1, -1 do
            if v1021.slots[i] == p991 then
                table.remove(v1021.slots, i);

                if v1021.isBroken and (v1021.classKey == "Cavalry" and #v1021.slots == 2) then
                    GameSettings.RiderRegroupDeadline(v1021, workspace:GetServerTimeNow());
                end;

                local v1028;

                if p992 then
                    v1028 = p992.CompanyOwner;
                else
                    v1028 = p992;
                end;

                if v1028 == CompanyOwner or p992 and p992.TeamName == u994.TeamName then
                    v1028 = nil;
                end;

                if v995 then
                    MatchManager.onPracticeCasualty(CompanyOwner, u994, p992, (v1021.rushTimer or 0) <= 0 and v1026 and v1026 or 0);
                elseif (v1021.rushTimer or 0) <= 0 then
                    if v1028 and not (u994._isRDebugCompany or (p992._isRDebugCompany or not MatchManager.isBattleActive())) then
                        u219.noteBreakKill(CompanyOwner, v1021, v1028, p992.CompanyIndex or 1);
                    end;

                    MatchManager.onBotDied(u994.TeamName, v1026 * 0.8, v1028);
                end;

                if v1028 and not v995 then
                    MatchManager.onPlayerKill(v1028, p992._crewCredit or p992);
                end;

                local v1029 = v1021.classKey == "Cavalry" and (#v1021.slots == 1 and not v1021.isBroken) and activeNpcs[v1021.slots[1]];

                if v1029 then
                    v1029.RegimentSlotIndex = 1;
                    v1021.lastOrderCount = 1;
                    u219.resizeFormation(v1021, 1);
                    v1029._formationDesiredTarget = nil;
                    v1029._nextFormationReissue = 0;
                    v1021._closeRanksPending = true;

                    if v1021.isMelee and not v1021._meleeTargetLocked then
                        u219.reformMounted(CompanyOwner, CompanyIndex, v1021);
                    end;
                end;

                if #v1021.slots == 0 and v1021.classKey == "Cavalry" then
                    v1021._lastMountedRally = v1021._cachedCenter or (v1021._lastValidLineCenter or v1001);
                    v1021._rallyMap = workspace:FindFirstChild("game");
                    v1021._rallyGeneration = v1021._spawnGeneration;
                    v1027 = true;
                elseif #v1021.slots == 0 and v1021.classKey ~= "Artillery" then
                    local v1030;

                    if v1021.flagState then
                        v1030 = v1021.flagState.isEnemyHeld or v1021.flagState.isFriendlyHeld or (v1021.flagState.isDropped or IsFlagBearer);
                    else
                        v1030 = IsFlagBearer;
                    end;

                    if not v1030 and (v1021.rushTimer or 0) <= 0 then
                        if not v995 and (v1021.rushTimer or 0) <= 0 then
                            local v1031 = collectObjectiveSupport(v1021, v1021.lastAttackerPlayer, v1021.lastAttackerCompIdx, nil);

                            if GameSettings.IsFlaglessClass(v1021.classKey) then
                                MatchManager.onCompanyScatter(CompanyOwner, CompanyIndex, v1021.lastAttackerPlayer, v1021.lastAttackerCompIdx, v1031);
                            else
                                MatchManager.onCompanyOverrun(CompanyOwner, CompanyIndex, v1021.lastAttackerPlayer, v1021.lastAttackerCompIdx, v1031);
                            end;
                        end;

                        if not v1021._overrunScheduled then
                            v1021._overrunScheduled = true;

                            if u219.respawnAfterOverrun then
                                task.spawn(function() -- Line: 4924
                                    -- upvalues: u219 (ref), CompanyOwner (copy)
                                    u219.respawnAfterOverrun(CompanyOwner);
                                end);
                            end;
                        end;
                    end;
                end;

                break;
            end;

            local _ = i;
        end;

        if u994.IsFlagGuard then
            v1021._flagGuardsDesignated = false;
            u555(v1021);
        end;

        if IsFlagBearer then
            v1021.savedBearerMode = u994.BearerMode or u237.BEARER_MODE_CENTER;
            v1021.savedBearerPacing = u994.IsPacing or false;
            u355(CompanyOwner, CompanyIndex, v1001);
        end;

        if _isEnemyFlagCarrier and (_carriedFlagOwner2 and _carriedFlagCompIdx2) then
            u355(_carriedFlagOwner2, _carriedFlagCompIdx2, v1001);
        end;

        if _friendlyFlagCarrier and (_carriedFlagOwner and _carriedFlagCompIdx) then
            u355(_carriedFlagOwner, _carriedFlagCompIdx, v1001);
        end;

        local v1032;

        if MatchManager.getState().stage ~= "MATCH" and v1021.classKey ~= "Artillery" or (v1021.isBroken or (v1021.rushTimer or 0) > 0) then
            v1032 = false;
        else
            local v1033 = u219.casualtyCS(v1021, u994, v1026, p992 and p992.Root and ((p992.Root.Position - v1001).Magnitude or (1 / 0)) or (1 / 0), os.clock());
            v1021.tickets = math.max(0, v1021.tickets - v1033);

            if v1021.tickets <= 0 then
                v1021.isBroken = true;
                v1021.brokenTimer = GameSettings.BROKEN_RECOVERY_TIME;
                v1021._recoveryTickAt = os.clock();
                v1021._recoveryWasBlocked = nil;
                v1021.brokenBroadcastAccum = 0;
                registerBrokenFlagRecoveryPressure(CompanyOwner, CompanyIndex, v1021.lastAttackerPlayer, v1021.lastAttackerCompIdx);

                if v995 then
                    v1032 = true;
                else
                    u219.creditBreak(CompanyOwner, CompanyIndex, v1021, v1021.lastAttackerPlayer, v1021.lastAttackerCompIdx);
                    v1032 = true;
                end;
            else
                v1032 = true;
            end;
        end;

        if not v1021.respawnQueue then
            v1021.respawnQueue = {};
        end;

        local respawnQueue = v1021.respawnQueue;
        local v1034 = {
            time = os.clock(),
            deadPos = v1001,
            role = u994.Role,
            regimentSlotIndex = u994.RegimentSlotIndex,
            companyCareerSlot = u994._NWBCompanyRankerSlot,
            wasBearer = IsFlagBearer == true,
            artilleryCrewIndex = u994.ArtilleryCrewIndex,
            hasBullet = not v1000,
            meleeFormationIndex = u994._meleeFormationIndex,
            orderToken = u994.OrderToken
        };
        table.insert(respawnQueue, v1034);
        scheduleCasualtyPresentation(CompanyOwner, CompanyIndex, v1021, v1032);
        activeNpcs[p991] = nil;

        if v1027 then
            v1021._emptyRally = true;
            GameSettings.RiderRegroupDeadline(v1021, workspace:GetServerTimeNow());
            u794(CompanyOwner, CompanyIndex);
        end;

        if v1021.classKey == "Artillery" and (#v1021.slots == 0 or v1021.tickets <= 0) and u219.scatterArtilleryCompany then
            u219.scatterArtilleryCompany(CompanyOwner, p992, v1021.tickets <= 0 and "company strength exhausted" or "crew lost");
        end;
    end;

    local function getNextNeededRole(p1035, p1036, p1037) -- Line: 5016
        -- upvalues: u237 (copy), activeNpcs (copy), GameSettings (ref)
        if p1035.classKey == "line_infantry" and (p1036 and p1036.role) then
            if p1036.wasBearer then
                return u237.ROLE_RANKER;
            end;

            if p1036.role ~= u237.ROLE_OFFICER then
                return p1036.role;
            end;

            for _, v in ipairs(p1035.slots) do
                local v1038 = (p1037 or activeNpcs)[v];

                if v1038 and not (v1038.IsFlagBearer or (v1038.Role ~= u237.ROLE_OFFICER or v1038.Health <= 0)) then
                    return u237.ROLE_RANKER;
                end;
            end;

            return u237.ROLE_OFFICER;
        end;

        local v1039 = GameSettings.UsesOpenOrder(p1035.classKey);
        local ClassComposition = GameSettings.GetClassComposition(p1035.classKey);
        local v1040 = {
            officer = 0,
            sapper = 0,
            music_normal = 0,
            music_drum = 0,
            ranker = 0
        };

        for _, v in ipairs(p1035.slots) do
            local v1041 = (p1037 or activeNpcs)[v];

            if v1041 and v1040[v1041.Role] ~= nil then
                local Role = v1041.Role;
                v1040[Role] = v1040[Role] + 1;
            end;
        end;

        if not v1039 then
            if v1040.officer < ClassComposition.officer then
                return u237.ROLE_OFFICER;
            end;

            if v1040.sapper < ClassComposition.sapper then
                return u237.ROLE_SAPPER;
            end;

            if v1040.music_normal < ClassComposition.music_normal then
                return u237.ROLE_MUSIC_NORMAL;
            end;

            if v1040.music_drum < ClassComposition.music_drum then
                return u237.ROLE_MUSIC_DRUM;
            end;
        end;

        return u237.ROLE_RANKER;
    end;

    local function isFiniteWorldPosition(p1042) -- Line: 5056
        local v1043;

        if typeof(p1042) == "Vector3" and (p1042.X == p1042.X and (p1042.Y == p1042.Y and (p1042.Z == p1042.Z and (math.abs(p1042.X) < 1000000 and math.abs(p1042.Y) < 1000000)))) then
            v1043 = math.abs(p1042.Z) < 1000000;
        else
            v1043 = false;
        end;

        return v1043;
    end;

    local function rememberFlagCarrierPosition(p1044, p1045, p1046) -- Line: 5066
        -- upvalues: isFiniteWorldPosition (copy)
        if not isFiniteWorldPosition(p1045) or p1046 == nil then
            return;
        end;

        local _lastSafeFlagPosition = p1044._lastSafeFlagPosition;
        local v1047 = p1044._lastSafeFlagCarrierId ~= p1046 and true or (not isFiniteWorldPosition(_lastSafeFlagPosition) or (p1045 - _lastSafeFlagPosition).Magnitude <= 80);

        if not v1047 then
            local os_clock_ret = os.clock();
            local _pendingSafeFlagPosition = p1044._pendingSafeFlagPosition;
            local v1048 = os_clock_ret - (p1044._pendingSafeFlagAt or os_clock_ret);

            if p1044._pendingSafeFlagCarrierId == p1046 and (isFiniteWorldPosition(_pendingSafeFlagPosition) and (v1048 >= 0.1 and (v1048 <= 1 and (p1045 - _pendingSafeFlagPosition).Magnitude <= math.max(12, 30 * v1048)))) then
                v1047 = true;
            elseif p1044._pendingSafeFlagCarrierId ~= p1046 or not (isFiniteWorldPosition(_pendingSafeFlagPosition) and (v1048 <= 1 and (p1045 - _pendingSafeFlagPosition).Magnitude <= math.max(12, 30 * v1048))) then
                p1044._pendingSafeFlagPosition = p1045;
                p1044._pendingSafeFlagAt = os_clock_ret;
                p1044._pendingSafeFlagCarrierId = p1046;
            end;
        end;

        if v1047 then
            p1044._lastSafeFlagPosition = p1045;
            p1044._lastSafeFlagCarrierId = p1046;
            p1044._pendingSafeFlagPosition = nil;
            p1044._pendingSafeFlagAt = nil;
            p1044._pendingSafeFlagCarrierId = nil;
        end;
    end;

    local function canNpcTakeDroppedFlag(p1049, p1050, p1051, p1052, p1053) -- Line: 5094
        -- upvalues: companies (copy), Players (ref), isFiniteWorldPosition (copy), isLiveFlagCarrierNpc (copy), GameSettings (ref)
        if not p1049 or (p1049._pendingCompanySpawn or (p1049.IsFlagBearer or (p1049._friendlyFlagCarrier or (p1049._isEnemyFlagCarrier or (p1049._carriedFlagOwner ~= nil or p1049._carriedFlagCompIdx ~= nil))))) then
            return false;
        end;

        local v1054;

        if p1053 then
            v1054 = p1053;
        else
            v1054 = companies[p1050] and companies[p1050][p1051];
        end;

        local v1055;

        if v1054 then
            v1055 = v1054.flagState;
        else
            v1055 = v1054;
        end;

        if not (v1055 and (v1055.isDropped and not (v1055.isEnemyHeld or v1055.isFriendlyHeld))) then
            return false;
        end;

        local CompanyOwner = p1049.CompanyOwner;
        local v1056 = CompanyOwner and companies[CompanyOwner] and companies[CompanyOwner][p1049.CompanyIndex];
        local v1057 = p1053 and p1053.team or p1050.Team;

        if p1053 and not (CompanyOwner and (CompanyOwner.Parent == Players and (CompanyOwner.UserId ~= p1050.UserId and (CompanyOwner:GetAttribute("IsSpectator") ~= true and (CompanyOwner.Team ~= nil and CompanyOwner.Team.Name ~= "NO TEAM"))))) then
            return false;
        end;

        if not (v1056 and (v1057 and CompanyOwner.Team)) then
            return false;
        end;

        if CompanyOwner.Team == v1057 ~= p1052 then
            return false;
        end;

        if not (p1052 or (v1056.isMelee or (not v1056._meleeDisengageUntil or os.clock() >= v1056._meleeDisengageUntil))) then
            return false;
        end;

        if v1054.classKey == "Cavalry" or v1056.classKey == "Cavalry" then
            return false;
        end;

        if p1049._goingForFlag and (p1049._targetFlagOwner ~= p1050 or p1049._targetFlagCompIdx ~= p1051) then
            return false;
        end;

        if not (isFiniteWorldPosition(v1055.worldPos) and isLiveFlagCarrierNpc(p1049)) then
            return false;
        end;

        local Magnitude = (p1049.Root.Position - v1055.worldPos).Magnitude;

        return Magnitude <= GameSettings.FLAG_PICKUP_RADIUS, Magnitude;
    end;

    local function resolveSafeFlagDropPosition(p1058, p1059) -- Line: 5124
        -- upvalues: isFiniteWorldPosition (copy), updateGroundFilter (copy), RaycastParams_new_ret (copy)
        local flagState = p1058.flagState;
        local _lastSafeFlagPosition = p1058._lastSafeFlagPosition;
        local v1060 = flagState and flagState.worldPos or (_lastSafeFlagPosition or (p1058._flagAnchor or p1058._cachedCenter or (p1058.anchorCF and (p1058.anchorCF.Position or Vector3.new(0, 3, 0)) or Vector3.new(0, 3, 0))));

        if isFiniteWorldPosition(p1059) then
            v1060 = p1059 or v1060;
        end;

        local v1061 = not isFiniteWorldPosition(v1060) and Vector3.new(0, 3, 0) or v1060;

        if isFiniteWorldPosition(_lastSafeFlagPosition) then
            if (v1061 - _lastSafeFlagPosition).Magnitude <= 80 then
                _lastSafeFlagPosition = v1061;
            end;
        else
            _lastSafeFlagPosition = v1061;
        end;

        updateGroundFilter();
        local v1062 = workspace:Raycast(_lastSafeFlagPosition + Vector3.new(0, 2, 0), Vector3.new(0, -180, 0), RaycastParams_new_ret);

        if v1062 then
            _lastSafeFlagPosition = v1062.Position + Vector3.new(0, 0.05, 0) or _lastSafeFlagPosition;
        end;

        p1058._lastSafeFlagPosition = _lastSafeFlagPosition;

        return _lastSafeFlagPosition;
    end;

    local function recordCompanyColours(p1063, p1064, p1065, p1066) -- Line: 5156
        -- upvalues: MatchManager (copy)
        local CompanyCareerService = MatchManager.CompanyCareerService;

        if CompanyCareerService and type(CompanyCareerService.ColoursEvent) == "function" then
            pcall(CompanyCareerService.ColoursEvent, CompanyCareerService, p1063, p1064, p1065, p1066);
        end;
    end;

    u355 = function(u1067, u1068, p1069) -- Line: 5163
        -- upvalues: MatchManager (copy), companies (copy), resolveSafeFlagDropPosition (copy), u363 (copy), u17 (ref), readyPlayers (copy), u364 (ref)
        if not MatchManager.isBattleActive() then
            return;
        end;

        local u1070 = companies[u1067] and companies[u1067][u1068];

        if not u1070 or u1070.classKey == "Cavalry" then
            return;
        end;

        u1070.flagAdvanceEnabled = false;
        u1070.flagAdvanceOrigin = nil;
        u1070.flagAdvanceDirection = nil;
        u1070.flagAdvanceStarted = nil;
        u1070.flagAdvanceTarget = nil;
        local u1071 = resolveSafeFlagDropPosition(u1070, p1069);
        local flagState = u1070.flagState;
        local v1072, v1073, v1074;

        if flagState and (flagState.isEnemyHeld or flagState.isDropped) then
            v1072 = math.max(flagState.captureAccum or 0, flagState.abandonedAccum or 0);
            v1073 = flagState.capturingPlayer;
            v1074 = flagState.capturingCompIdx;
        else
            v1072 = 0;
            v1073 = nil;
            v1074 = nil;
        end;

        u363(u1067, u1068);
        u1070._outOfCombatTimer = 0;
        u1070._strengthBandAccum = math.min(0, u1070._strengthBandAccum or 0);

        if u1070.isBroken then
            u1070._brokenRecoveryEligible = false;
        end;

        u17.nextFlagRevision(u1070);
        local _flagDropRevision = u1070._flagDropRevision;
        u1070.flagState = {
            isDropped = true,
            isEnemyHeld = false,
            holderNpcId = nil,
            captureBroadcastAccum = 0,
            captureConfirmAccum = 0,
            abandonedAccum = 0,
            pickupHoldNpcId = nil,
            pickupHoldAccum = 0,
            enemyPickupHoldNpcId = nil,
            enemyPickupHoldAccum = 0,
            pickupNpcId = nil,
            reassignCooldown = 0,
            _chaseAccum = 0,
            worldPos = u1071,
            captureAccum = v1072,
            captureNpcs = {},
            capturingPlayer = v1073,
            capturingCompIdx = v1074,
            dropWaseBroken = u1070.isBroken or false,
            dropBrokenTimer = u1070.brokenTimer or 0
        };
        u1070.bearerRespawnGate = true;
        local CompanyCareerService = MatchManager.CompanyCareerService;

        if CompanyCareerService and type(CompanyCareerService.ColoursEvent) == "function" then
            pcall(CompanyCareerService.ColoursEvent, CompanyCareerService, u1067, u1068, u1070, "dropped");
        end;

        for i in pairs(readyPlayers) do
            u17.flagVisual:FireClient(i, "Drop", u1067.UserId, u1068, u1071, _flagDropRevision);
        end;

        task.delay(0.25, function() -- Line: 5239
            -- upvalues: MatchManager (ref), companies (ref), u1067 (copy), u1068 (copy), u1070 (copy), _flagDropRevision (copy), u1071 (copy), readyPlayers (ref), u17 (ref)
            if not MatchManager.isBattleActive() then
                return;
            end;

            local v1075 = companies[u1067] and companies[u1067][u1068];
            local v1076;

            if v1075 then
                v1076 = v1075.flagState;
            else
                v1076 = v1075;
            end;

            if v1075 ~= u1070 or (v1075._flagDropRevision ~= _flagDropRevision or not (v1076 and (v1076.isDropped and not (v1076.isEnemyHeld or v1076.isFriendlyHeld)))) then
                return;
            end;

            local v1077 = v1076.worldPos or u1071;

            for i in pairs(readyPlayers) do
                u17.flagVisual:FireClient(i, "Drop", u1067.UserId, u1068, v1077, _flagDropRevision);
            end;
        end);
        u364(u1067, u1068);
    end;

    local function commitCompanyRecovery(p1078, p1079, p1080, p1081) -- Line: 5263
        -- upvalues: u219 (copy), GameSettings (ref), MatchManager (copy)
        if p1081 then
            p1080._breakKills = nil;
        end;

        p1080.isBroken = false;
        p1080.brokenTimer = 0;
        p1080._brokenRecoveryEligible = false;
        p1080._rallyUntil = nil;
        p1080.bearerRespawnGate = false;
        p1080.isRespawning = false;
        p1080._overrunScheduled = nil;
        u219.clearChargeVolley(p1080);
        p1080._chargeLine = nil;
        p1080._chargeVolleySpent = nil;
        p1080.isMelee = false;
        p1080.meleeDebugTargetIndex = nil;
        p1080.meleeTargetPlayer = nil;
        p1080.meleeTargetCompIdx = nil;
        p1080._lineSalvo = nil;
        p1080._volleyFirstReadyAt = nil;
        p1080._rippleFirstReadyAt = nil;
        p1080._rippleQueue = nil;
        p1080._rippleCursor = nil;
        p1080._rippleNextBeatAt = nil;
        p1080._strengthBandAccum = 0;
        local v1082;

        if p1080 then
            v1082 = p1080.classKey;
        else
            v1082 = p1080;
        end;

        local ClassMaxTickets = GameSettings.GetClassMaxTickets(v1082);

        if p1081 then
            p1080._csRemainder = nil;
            p1080.tickets = math.floor(ClassMaxTickets * GameSettings.BROKEN_RECOVERY_TICKETS_MULT);
        end;

        if p1081 then
            local CompanyCareerService = MatchManager.CompanyCareerService;

            if CompanyCareerService and type(CompanyCareerService.ColoursEvent) == "function" then
                pcall(CompanyCareerService.ColoursEvent, CompanyCareerService, p1078, p1079, p1080, "rallied");
            end;
        end;

        if p1081 and MatchManager.onCompanyRecovered then
            MatchManager.onCompanyRecovered(p1078, p1079);
        end;
    end;

    local function beginFlagReturn(p1083) -- Line: 5300
        if p1083._flagReturnAttempt then
            return nil;
        end;

        local v1084 = {
            flag = p1083.flagState,
            revision = p1083._flagDropRevision,
            wasBroken = p1083.isBroken == true
        };
        p1083._flagReturnAttempt = v1084;

        return v1084;
    end;

    local function releaseFlagReturn(p1085, p1086) -- Line: 5308
        if p1085._flagReturnAttempt == p1086 then
            p1085._flagReturnAttempt = nil;
        end;
    end;

    local function flagReturnStillCurrent(p1087, p1088, p1089, p1090) -- Line: 5312
        -- upvalues: companies (copy), MatchManager (copy), GameSettings (ref), isBrokenRecoveryEligible (copy)
        if not (p1090 and (p1089._flagReturnAttempt == p1090 and (companies[p1087] and (companies[p1087][p1088] == p1089 and (p1089.flagState == p1090.flag and p1089._flagDropRevision == p1090.revision)))) and (p1089.isBroken == true == p1090.wasBroken and (not p1089._overrunScheduled and MatchManager.isBattleActive()))) then
            return false;
        end;

        if not p1090.wasBroken then
            return true;
        end;

        local v1091;

        if (p1089.brokenTimer or GameSettings.BROKEN_RECOVERY_TIME) <= 0 then
            v1091 = isBrokenRecoveryEligible(p1087, p1088, p1089);
        else
            v1091 = false;
        end;

        return v1091;
    end;

    local function discardUnpublishedBearer(u1092) -- Line: 5325
        -- upvalues: activeNpcs (copy)
        if not u1092 then
            return;
        end;

        if activeNpcs[u1092.ShortId] == u1092 then
            activeNpcs[u1092.ShortId] = nil;
        end;

        if u1092.ActiveTween then
            pcall(function() -- Line: 5328
                -- upvalues: u1092 (copy)
                u1092.ActiveTween:Cancel();
            end);
        end;

        if u1092.Pathfinder then
            pcall(function() -- Line: 5330
                -- upvalues: u1092 (copy)
                u1092.Pathfinder:Stop();
            end);
            pcall(function() -- Line: 5331
                -- upvalues: u1092 (copy)
                u1092.Pathfinder:Destroy();
            end);
        end;

        if u1092.Model then
            pcall(function() -- Line: 5333
                -- upvalues: u1092 (copy)
                u1092.Model:Destroy();
            end);
        end;
    end;

    function u219.spawnReturningRider(u1093, u1094, u1095, u1096, u1097) -- Line: 5336
        -- upvalues: u237 (copy), getNextNeededRole (copy), u219 (copy), findReinforcementSpawn (copy), spawnNpc (copy)
        local role = u1096.role;

        if role ~= u237.ROLE_OFFICER and role ~= u237.ROLE_RANKER then
            role = getNextNeededRole(u1095);
        end;

        return spawnNpc(nil, true, u1093, u1094, role, "Cavalry", u1095, u1096.companyCareerSlot, true, function() -- Line: 5339, Name: resolve
            -- upvalues: u1097 (copy), u219 (ref), u1093 (copy), u1094 (copy), u1095 (copy), findReinforcementSpawn (ref), u1096 (copy)
            if not u1097() then
                return nil;
            end;

            local v1098 = u219.mountedRally(u1093, u1094, u1095);

            if not v1098 then
                return nil;
            end;

            local v1099 = findReinforcementSpawn(v1098, u1095, u1093, u1096.companyCareerSlot);

            if v1099 then
                return CFrame.new(v1099) * (u1095.anchorCF and u1095.anchorCF.Rotation or CFrame.identity);
            end;

            return nil;
        end);
    end;

    function u219.commitReturningRider(p1100, p1101, p1102, p1103) -- Line: 5350
        -- upvalues: MatchManager (copy)
        local CompanyCareerService = MatchManager.CompanyCareerService;

        if p1102.ClassKey == "Cavalry" and (CompanyCareerService and CompanyCareerService.BindNpc) then
            pcall(CompanyCareerService.BindNpc, CompanyCareerService, p1100, p1102, p1101, p1103.companyCareerSlot);
        end;
    end;

    local function flushRecoveryReinforcements(u1104, u1105, u1106) -- Line: 5357
        -- upvalues: GameSettings (ref), getReinforcementAnchor (copy), u219 (copy), companies (copy), Players (ref), MatchManager (copy), activeNpcs (copy), getNextNeededRole (copy), findReinforcementSpawn (copy), spawnNpc (copy), isLiveFlagCarrierNpc (copy), discardUnpublishedBearer (copy), u17 (ref), readyPlayers (copy), Server (ref), u237 (copy), u313 (ref), moveNpcTo (ref), syncCompanies (copy), u794 (ref)
        if u1106._recoveryReinforcementAttempt or GameSettings.IsFlaglessClass(u1106.classKey) then
            return;
        end;

        local respawnQueue = u1106.respawnQueue;
        local v1107 = #(respawnQueue or {});
        local v1108 = GameSettings.CompanyBotLimit(u1106) - #u1106.slots;
        local math_min_ret = math.min(v1107, v1108);

        if math_min_ret <= 0 or not getReinforcementAnchor(u1104, u1105, u1106) then
            return;
        end;

        local recovery = u219.recovery;
        local u1109 = {
            revision = u1106._flagDropRevision,
            flag = u1106.flagState,
            team = u1104.Team,
            generation = u1106._spawnGeneration,
            classKey = u1106.classKey,
            map = workspace:FindFirstChild("game")
        };
        local table_move_ret = table.move(respawnQueue, 1, math_min_ret, 1, {});

        local function u1111() -- Line: 5370
            -- upvalues: companies (ref), u1104 (copy), u1105 (copy), u1106 (copy), Players (ref), u1109 (copy), respawnQueue (copy), MatchManager (ref), math_min_ret (copy), GameSettings (ref), getReinforcementAnchor (ref)
            local v1110 = companies[u1104];

            if v1110 then
                if companies[u1104][u1105] == u1106 and (u1104.Parent == Players and (u1104.Team == u1109.team and (u1106._spawnGeneration == u1109.generation and (u1106.classKey == u1109.classKey and (u1106._recoveryReinforcementAttempt == u1109 and (u1106.respawnQueue == respawnQueue and (u1106._flagDropRevision == u1109.revision and (u1106.flagState == u1109.flag and workspace:FindFirstChild("game") == u1109.map)))))))) then
                    v1110 = MatchManager.isBattleActive();

                    if v1110 then
                        if #u1106.slots + math_min_ret <= GameSettings.CompanyBotLimit(u1106) then
                            v1110 = getReinforcementAnchor(u1104, u1105, u1106) ~= nil;
                        else
                            v1110 = false;
                        end;
                    end;
                else
                    v1110 = false;
                end;
            end;

            return v1110;
        end;

        u1106._recoveryReinforcementAttempt = u1109;
        recovery.active = recovery.active + 1;
        task.defer(function() -- Line: 5384
            -- upvalues: u1111 (copy), u1106 (copy), activeNpcs (ref), table_move_ret (copy), recovery (copy), respawnQueue (copy), getReinforcementAnchor (ref), u1104 (copy), u1105 (copy), getNextNeededRole (ref), findReinforcementSpawn (ref), spawnNpc (ref), isLiveFlagCarrierNpc (ref), u1109 (copy), discardUnpublishedBearer (ref), MatchManager (ref), u17 (ref), readyPlayers (ref), Server (ref), u237 (ref), u313 (ref), moveNpcTo (ref), syncCompanies (ref), u794 (ref)
            local os_clock_ret = os.clock();
            local u1112 = {};
            local u1113 = {};
            local v1125, v1126 = xpcall(function() -- Line: 5387, Name: prepare
                -- upvalues: u1111 (ref), u1106 (ref), activeNpcs (ref), table_move_ret (ref), recovery (ref), respawnQueue (ref), getReinforcementAnchor (ref), u1104 (ref), u1105 (ref), getNextNeededRole (ref), findReinforcementSpawn (ref), spawnNpc (ref), u1112 (copy), isLiveFlagCarrierNpc (ref), u1109 (ref), u1113 (copy)
                if not u1111() then
                    return false;
                end;

                local v1114 = {
                    classKey = u1106.classKey,
                    slots = table.clone(u1106.slots),
                    _reinforcementSpreadSequence = u1106._reinforcementSpreadSequence
                };
                local v1115 = setmetatable({}, {
                    __index = activeNpcs
                });

                for i, v in ipairs(table_move_ret) do
                    local v1116 = v;
                    local v1117 = i;

                    while not recovery.hasBudget() do
                        local v1118 = recovery;
                        v1118.waits = v1118.waits + 1;
                        recovery.heartbeat:Wait();

                        if not u1111() then
                            return false;
                        end;
                    end;

                    if not u1111() or respawnQueue[v1117] ~= v1116 then
                        return false;
                    end;

                    local v1119 = getReinforcementAnchor(u1104, u1105, u1106);
                    local v1120 = getNextNeededRole(v1114, v1116, v1115);
                    local v1121 = findReinforcementSpawn(v1119, v1114, u1104, v1116.companyCareerSlot, v1115);
                    u1106._reinforcementSpreadSequence = v1114._reinforcementSpreadSequence;

                    if not v1121 then
                        return false;
                    end;

                    local v1122, v1123 = spawnNpc(CFrame.new(v1121), true, u1104, u1105, v1120, u1106.classKey, u1106, v1116.companyCareerSlot, true);

                    if not v1122 then
                        return false;
                    end;

                    u1112[v1117] = v1122;

                    if activeNpcs[v1122.ShortId] ~= v1122 then
                        return false;
                    end;

                    activeNpcs[v1122.ShortId] = nil;

                    if not (v1123 and isLiveFlagCarrierNpc(v1122, u1109.team.Name)) then
                        return false;
                    end;

                    v1122._pendingCompanySpawn = true;
                    v1122.IsRegiment = true;
                    v1122.CompanyOwner = u1104;
                    local v1124 = v1116.hasBullet ~= false;
                    v1122.Morale = v1116.morale or 100;
                    v1122.HasBullet = v1124;
                    v1115[v1122.ShortId] = v1122;
                    table.insert(v1114.slots, v1122.ShortId);
                    u1113[v1117] = v1123;
                end;

                if not u1111() then
                    return false;
                end;

                for i, v in ipairs(u1112) do
                    if respawnQueue[i] ~= table_move_ret[i] or (activeNpcs[v.ShortId] or not isLiveFlagCarrierNpc(v, u1109.team.Name)) then
                        return false;
                    end;
                end;

                return true;
            end, debug.traceback);
            local v1127 = recovery;
            v1127.active = v1127.active - 1;
            local peakWallMs = recovery.peakWallMs;
            local v1128 = (os.clock() - os_clock_ret) * 1000;
            recovery.peakWallMs = math.max(peakWallMs, v1128);

            if u1106._recoveryReinforcementAttempt == u1109 then
                u1106._recoveryReinforcementAttempt = nil;
            end;

            if not (v1125 and v1126) then
                local v1129 = recovery;
                v1129.aborted = v1129.aborted + 1;

                for _, v in ipairs(u1112) do
                    discardUnpublishedBearer(v);
                end;

                if not v1125 then
                    warn("[Recovery] " .. tostring(v1126));
                end;

                return;
            end;

            local CompanyCareerService = MatchManager.CompanyCareerService;

            for i, v in ipairs(u1112) do
                table.remove(respawnQueue, 1);
                v.RegimentFacing = u1106.anchorCF and u1106.anchorCF.LookVector or Vector3.new(0, 0, -1);
                v._pendingCompanySpawn = nil;
                activeNpcs[v.ShortId] = v;
                table.insert(u1106.slots, v.ShortId);
                u1113[i].pos = v.Root.Position;
            end;

            local v1130 = recovery;
            v1130.committed = v1130.committed + 1;

            if CompanyCareerService and CompanyCareerService.BindNpc then
                for i, v in ipairs(u1112) do
                    pcall(CompanyCareerService.BindNpc, CompanyCareerService, u1104, v, u1105, table_move_ret[i].companyCareerSlot);
                end;
            end;

            u17.sendReadySpawn(readyPlayers, {
                Type = "Batch",
                list = u1113
            });

            for i in pairs(readyPlayers) do
                local v1131 = i;

                for _, v in ipairs(u1112) do
                    Server.NpcWeaponState.Fire(v1131, v.ShortId, u237.WEAPON_IDLE);
                end;
            end;

            for _, v in ipairs(u1112) do
                u313(v);
                moveNpcTo(v, v.Root.Position);
            end;

            syncCompanies(u1104);
            u794(u1104, u1105);
        end);
    end;

    local function spawnReturnBearer(p1132, p1133, u1134, u1135, u1136, u1137) -- Line: 5461
        -- upvalues: u219 (copy), spawnNpc (copy), CommonFunctions (ref), RaycastParams_new_ret (copy), u237 (copy)
        if not u219.recovery.hasBudget() then
            local recovery = u219.recovery;
            recovery.retries = recovery.retries + 1;

            if p1132._flagReturnAttempt == p1133 then
                p1132._flagReturnAttempt = nil;
            end;

            return nil;
        end;

        local v1138, v1139, v1140 = pcall(function() -- Line: 5471
            -- upvalues: spawnNpc (ref), u1134 (copy), CommonFunctions (ref), RaycastParams_new_ret (ref), u1135 (copy), u1136 (copy), u237 (ref), u1137 (copy)
            return spawnNpc(CFrame.new(CommonFunctions.Physics.snapToGround(u1134, RaycastParams_new_ret.FilterDescendantsInstances) + Vector3.new(0, 3, 0)), true, u1135, u1136, u237.ROLE_OFFICER, u1137);
        end);

        if v1138 then
            return v1139, v1140;
        end;

        if p1132._flagReturnAttempt == p1133 then
            p1132._flagReturnAttempt = nil;
        end;

        warn("[Flag] Recovery bearer spawn failed; recovery remains pending");

        return nil;
    end;

    local function finishFlagReturn(p1141, p1142, p1143, p1144) -- Line: 5483
        -- upvalues: u363 (copy), MatchManager (copy)
        local flagState = p1143.flagState;

        if flagState then
            flagState = flagState.isDropped or (flagState.isEnemyHeld or flagState.isFriendlyHeld);
        end;

        u363(p1141, p1142);
        p1143.flagState = {
            isDropped = false,
            isEnemyHeld = false,
            isFriendlyHeld = false,
            worldPos = nil,
            holderNpcId = nil,
            captureAccum = 0,
            captureBroadcastAccum = 0,
            pickupNpcId = nil,
            capturingPlayer = nil,
            capturingCompIdx = nil,
            reassignCooldown = 0,
            _chaseAccum = 0,
            captureNpcs = {}
        };

        if p1143._flagReturnAttempt == p1144 then
            p1143._flagReturnAttempt = nil;
        end;

        if flagState then
            local CompanyCareerService = MatchManager.CompanyCareerService;

            if CompanyCareerService and type(CompanyCareerService.ColoursEvent) == "function" then
                pcall(CompanyCareerService.ColoursEvent, CompanyCareerService, p1141, p1142, p1143, "recovered");
            end;
        end;
    end;

    function u219.releaseRescuedColours(u1145, u1146, u1147, u1148, u1149, p1150) -- Line: 5499
        -- upvalues: flagReturnStillCurrent (copy), activeNpcs (copy), isLiveFlagCarrierNpc (copy), GameSettings (ref), spawnReturnBearer (copy), discardUnpublishedBearer (copy), setFlagGuardStatus (copy), companies (copy), u237 (copy), finishFlagReturn (copy), rememberFlagCarrierPosition (copy), u17 (ref), readyPlayers (copy), Server (ref), commitCompanyRecovery (copy), flushRecoveryReinforcements (copy), u313 (ref), cancelNpcMove (ref), getBearerTarget (copy), moveNpcTo (ref), getStableFormationCapacity (copy), RegimentFormation (ref), syncCompanies (copy), u794 (ref)
        local function v1152() -- Line: 5500
            -- upvalues: flagReturnStillCurrent (ref), u1145 (copy), u1146 (copy), u1147 (copy), u1148 (copy), activeNpcs (ref), u1149 (copy), isLiveFlagCarrierNpc (ref)
            local v1151 = flagReturnStillCurrent(u1145, u1146, u1147, u1148) and u1148.flag.isFriendlyHeld;

            if v1151 then
                if activeNpcs[u1148.flag.holderNpcId] == u1149 then
                    v1151 = u1149;

                    if v1151 then
                        v1151 = isLiveFlagCarrierNpc(u1149, u1145.Team and u1145.Team.Name) and not u1149._pendingCompanySpawn and (not u1149._isEnemyFlagCarrier and u1149._friendlyFlagCarrier);

                        if v1151 then
                            if u1149._carriedFlagOwner == u1145 then
                                v1151 = u1149._carriedFlagCompIdx == u1146;
                            else
                                v1151 = false;
                            end;
                        end;
                    end;
                else
                    v1151 = false;
                end;
            end;

            return v1151;
        end;

        if not v1152() then
            if u1147._flagReturnAttempt == u1148 then
                u1147._flagReturnAttempt = nil;
            end;

            return false;
        end;

        local function available(p1153) -- Line: 5509
            -- upvalues: u1145 (copy), u1146 (copy), isLiveFlagCarrierNpc (ref)
            local v1154;

            if p1153 then
                if p1153.CompanyOwner == u1145 and p1153.CompanyIndex == u1146 then
                    v1154 = not (p1153._pendingCompanySpawn or p1153._isEnemyFlagCarrier or (p1153._friendlyFlagCarrier or p1153._carriedFlagOwner or (p1153._carriedFlagCompIdx or p1153._goingForFlag))) and isLiveFlagCarrierNpc(p1153, u1145.Team.Name);
                else
                    v1154 = false;
                end;
            else
                v1154 = p1153;
            end;

            return v1154;
        end;

        local v1155 = nil;

        if p1150 and not available(p1150) then
            if u1147._flagReturnAttempt == u1148 then
                u1147._flagReturnAttempt = nil;
            end;

            return false;
        end;

        if p1150 or #u1147.slots >= GameSettings.CompanyBotLimit(u1147) then
            if not p1150 then
                local v1156 = (1 / 0);

                for _, v in ipairs(u1147.slots) do
                    local v1157 = activeNpcs[v];

                    if available(v1157) then
                        local Magnitude = (v1157.Root.Position - u1149.Root.Position).Magnitude;

                        if Magnitude < v1156 then
                            p1150 = v1157;
                            v1156 = Magnitude;
                        end;
                    end;
                end;

                if not p1150 then
                    if u1147._flagReturnAttempt == u1148 then
                        u1147._flagReturnAttempt = nil;
                    end;

                    return false;
                end;

                if u1147 and u1147.classKey ~= "Artillery" then
                    u1147._closeRanksPending = true;
                    u1147._nextFormationMaintenance = 0;
                end;

                p1150._guardCatchupSpeed = nil;

                if p1150.IsFlagGuard then
                    p1150.IsFlagGuard = false;
                    setFlagGuardStatus(p1150, false);
                    local v1158 = companies[p1150.CompanyOwner];

                    if v1158 then
                        v1158 = v1158[p1150.CompanyIndex];
                    end;

                    if v1158 then
                        v1158._flagGuardsDesignated = false;
                        v1158._flagGuardCount = math.max(0, (v1158._flagGuardCount or 1) - 1);
                    end;
                end;
            end;
        else
            p1150, v1155 = spawnReturnBearer(u1147, u1148, u1149.Root.Position, u1145, u1146, u1147.classKey or "line_infantry");

            if not (p1150 and (v1155 and (v1152() and (#u1147.slots < GameSettings.CompanyBotLimit(u1147) and (activeNpcs[p1150.ShortId] == p1150 and isLiveFlagCarrierNpc(p1150, u1145.Team.Name)))))) then
                if p1150 then
                    discardUnpublishedBearer(p1150);
                end;

                if u1147._flagReturnAttempt == u1148 then
                    u1147._flagReturnAttempt = nil;
                end;

                return false;
            end;

            p1150.CompanyOwner = u1145;
            p1150.IsRegiment = true;
            p1150.RegimentFacing = u1149.Root.CFrame.LookVector;
            p1150.RegimentTarget = p1150.Root.Position;
            p1150.HasBullet = true;
            p1150.Morale = 100;
            table.insert(u1147.slots, 1, p1150.ShortId);

            for i = #u1147.respawnQueue, 1, -1 do
                if u1147.respawnQueue[i].wasBearer then
                    table.remove(u1147.respawnQueue, i);
                    break;
                end;

                local _ = i;
            end;
        end;

        p1150.IsFlagBearer = true;
        p1150.Role = u237.ROLE_OFFICER;
        p1150.BearerMode = u1147.savedBearerMode or u237.BEARER_MODE_CENTER;
        p1150.IsPacing = u1147.savedBearerPacing or false;
        p1150.PaceDirection = 1;
        p1150.WeaponState = u237.WEAPON_IDLE;
        p1150.WeaponTimer = 0;
        p1150.WeaponTarget = nil;
        p1150.MeleeTarget = nil;

        if p1150.AimAlign then
            p1150.AimAlign.Enabled = false;
        end;

        finishFlagReturn(u1145, u1146, u1147, u1148);
        rememberFlagCarrierPosition(u1147, p1150.Root.Position, p1150.ShortId);
        local v1159 = u17.nextFlagRevision(u1147);

        if v1155 then
            v1155.Type = "Single";
            v1155.isBearer = true;
            v1155.role = p1150.Role;
        end;

        for i in pairs(readyPlayers) do
            if v1155 then
                Server.NpcSpawn.Fire(i, v1155);
            end;

            u17.flagVisual:FireClient(i, "Held", u1145.UserId, u1146, p1150.ShortId, true, v1159, u1145.UserId, u1146);
            Server.NpcBecomeBearer.Fire(i, p1150.ShortId);
            Server.NpcWeaponState.Fire(i, p1150.ShortId, u237.WEAPON_IDLE);
        end;

        commitCompanyRecovery(u1145, u1146, u1147, u1148.wasBroken);
        flushRecoveryReinforcements(u1145, u1146, u1147);
        u313(p1150);

        if u1147.anchorCF then
            cancelNpcMove(p1150);
            p1150.RegimentTarget = getBearerTarget(p1150, u1147).Position;
            moveNpcTo(p1150, p1150.RegimentTarget);
        end;

        u313(u1149);
        local v1160 = companies[u1149.CompanyOwner];

        if v1160 then
            v1160 = v1160[u1149.CompanyIndex];
        end;

        if v1160 and v1160.anchorCF then
            local v1161 = getStableFormationCapacity(v1160);
            local v1162 = u17.formationGrid(v1160, v1161);
            local v1163 = RegimentFormation.getCommandTarget(v1160.anchorCF, v1161, v1160.ranks, v1160.files, v1160.classKey, u1149.Role, false) or v1162[u1149.RegimentSlotIndex];

            if v1163 then
                u1149.RegimentTarget = v1163.Position;
                moveNpcTo(u1149, v1163.Position);
            end;
        end;

        syncCompanies(u1145);
        u794(u1145, u1146);

        return true;
    end;

    local function u1191(p1164, p1165, p1166) -- Line: 5595
        -- upvalues: companies (copy), GameSettings (ref), isBrokenRecoveryEligible (copy), activeNpcs (copy), readyPlayers (copy), Server (ref), farLastSent (copy), u219 (copy), flagReturnStillCurrent (copy), finishFlagReturn (copy), commitCompanyRecovery (copy), syncCompanies (copy), u794 (ref), getBearerTarget (copy), u237 (copy), rememberFlagCarrierPosition (copy), cancelNpcMove (ref), moveNpcTo (ref), spawnReturnBearer (copy), isLiveFlagCarrierNpc (copy), discardUnpublishedBearer (copy), u313 (ref), u17 (ref), u355 (ref), flushRecoveryReinforcements (copy)
        local v1167 = companies[p1164] and companies[p1164][p1165];

        if not v1167 then
            return false;
        end;

        if v1167.isBroken and (v1167._brokenRecoveryEligible ~= true or ((v1167.brokenTimer or GameSettings.BROKEN_RECOVERY_TIME) > 0 or not isBrokenRecoveryEligible(p1164, p1165, v1167))) then
            return false;
        end;

        local v1168;

        if v1167._flagReturnAttempt then
            v1168 = nil;
        else
            v1168 = {
                flag = v1167.flagState,
                revision = v1167._flagDropRevision,
                wasBroken = v1167.isBroken == true
            };
            v1167._flagReturnAttempt = v1168;
        end;

        if not v1168 then
            return false;
        end;

        local v1169 = v1167.isBroken == true;
        local flagState = v1167.flagState;
        local v1170 = flagState and flagState.isFriendlyHeld and activeNpcs[flagState.holderNpcId];
        local v1171 = p1166 or (v1170 and (v1170.Root and v1170.Root.Parent) and v1170.Root.Position or flagState and flagState.worldPos) or v1167.anchorCF and v1167.anchorCF.Position;
        v1167.respawnQueue = v1167.respawnQueue or {};
        local u1172 = nil;

        for i = #v1167.slots, 1, -1 do
            local v1173 = v1167.slots[i];
            local u1174 = activeNpcs[v1173];
            local v1175;

            if u1174 and (u1174.Model and (u1174.Model.Parent and (u1174.Root and (u1174.Root.Parent and ((tonumber(u1174.Health) or 0) > 0 and not u1174._dying))))) then
                if u1174.IsFlagBearer then
                    if u1172 then
                        v1175 = i;

                        for i2 in pairs(readyPlayers) do
                            Server.NpcDespawn.Fire(i2, v1173);

                            if farLastSent[i2] then
                                farLastSent[i2][v1173] = nil;
                            end;
                        end;

                        if u1174.Pathfinder then
                            pcall(function() -- Line: 5638
                                -- upvalues: u1174 (copy)
                                u1174.Pathfinder:Stop();
                            end);
                            pcall(function() -- Line: 5639
                                -- upvalues: u1174 (copy)
                                u1174.Pathfinder:Destroy();
                            end);
                        end;

                        if u1174.Model and u1174.Model.Parent then
                            pcall(function() -- Line: 5642
                                -- upvalues: u1174 (copy)
                                u1174.Model:Destroy();
                            end);
                        end;

                        activeNpcs[v1173] = nil;
                        table.remove(v1167.slots, v1175);
                    else
                        u1172 = u1174;
                        v1175 = i;
                    end;
                else
                    v1175 = i;
                end;
            else
                table.remove(v1167.slots, i);
                v1175 = i;
            end;
        end;

        for i = #v1167.slots, 1, -1 do
            local v1176;

            if activeNpcs[v1167.slots[i]] then
                v1176 = i;
            else
                table.remove(v1167.slots, i);
                v1176 = i;
            end;
        end;

        if flagState and (flagState.isFriendlyHeld and not GameSettings.IsFlaglessClass(v1167.classKey)) then
            return u219.releaseRescuedColours(p1164, p1165, v1167, v1168, v1170, u1172);
        end;

        if GameSettings.IsFlaglessClass(v1167.classKey) then
            if not flagReturnStillCurrent(p1164, p1165, v1167, v1168) then
                if v1167._flagReturnAttempt == v1168 then
                    v1167._flagReturnAttempt = nil;
                end;

                return false;
            end;

            finishFlagReturn(p1164, p1165, v1167, v1168);
            commitCompanyRecovery(p1164, p1165, v1167, v1169);
            syncCompanies(p1164);
            u794(p1164, p1165);

            return true;
        end;

        local v1177 = v1167.classKey or "line_infantry";
        local _ = v1167.ranks or 1;
        local _ = v1167.files or 1;
        local v1178 = v1167.anchorCF or CFrame.new(Vector3.new(0, 0, 0));
        local v1179;

        if v1167.anchorCF then
            v1179 = getBearerTarget(u1172 or {
                PaceDirection = 1,
                BearerMode = v1167.savedBearerMode or u237.BEARER_MODE_CENTER
            }, v1167);
        else
            v1179 = v1178 * CFrame.new(0, 0, u237.FLAG_OFFSET_Z);
        end;

        local v1180 = u1172;

        if u1172 then
            if not flagReturnStillCurrent(p1164, p1165, v1167, v1168) then
                if v1167._flagReturnAttempt == v1168 then
                    v1167._flagReturnAttempt = nil;
                end;

                return false;
            end;

            finishFlagReturn(p1164, p1165, v1167, v1168);
            rememberFlagCarrierPosition(v1167, u1172.Root.Position, u1172.ShortId);
            cancelNpcMove(u1172);

            if v1167.anchorCF then
                if u1172.ActiveTween then
                    u1172.ActiveTween:Cancel();
                    u1172.ActiveTween = nil;
                end;

                if u1172.Pathfinder and (u1172.Model and u1172.Model.Parent) then
                    pcall(function() -- Line: 5702
                        -- upvalues: u1172 (ref)
                        u1172.Pathfinder:Stop();
                    end);
                end;

                u1172.RegimentTarget = v1179.Position;
                u1172.MoveRetries = 0;
                moveNpcTo(u1172, u1172.RegimentTarget);
            end;
        else
            local v1181;

            if v1171 then
                v1181 = v1171;
            else
                local Character = p1164.Character;

                if Character then
                    Character = Character:FindFirstChild("HumanoidRootPart");
                end;

                if not Character then
                    if v1167._flagReturnAttempt == v1168 then
                        v1167._flagReturnAttempt = nil;
                    end;

                    syncCompanies(p1164);
                    u794(p1164, p1165);

                    return;
                end;

                local LookVector = Character.CFrame.LookVector;
                local Unit = Vector3.new(LookVector.X, 0, LookVector.Z).Unit;
                v1181 = Character.Position + Unit * u237.SPAWN_OFFSET;
            end;

            local u1182, v1183 = spawnReturnBearer(v1167, v1168, v1181, p1164, p1165, v1177);

            if not flagReturnStillCurrent(p1164, p1165, v1167, v1168) then
                discardUnpublishedBearer(u1182);

                if v1167._flagReturnAttempt == v1168 then
                    v1167._flagReturnAttempt = nil;
                end;

                return false;
            end;

            local v1184, v1185, v1186, v1187, v1188, v1189, v1190;

            if u1182 then
                if not isLiveFlagCarrierNpc(u1182, p1164.Team and p1164.Team.Name) then
                    discardUnpublishedBearer(u1182);

                    if v1167._flagReturnAttempt == v1168 then
                        v1167._flagReturnAttempt = nil;
                    end;

                    return false;
                end;

                if u1182 then
                    finishFlagReturn(p1164, p1165, v1167, v1168);
                    rememberFlagCarrierPosition(v1167, u1182.Root.Position, u1182.ShortId);
                    u1182.IsRegiment = true;
                    u1182.RegimentFacing = v1178.LookVector;
                    u1182.RegimentTarget = v1179.Position;
                    u1182.CompanyOwner = p1164;
                    u1182.IsFlagBearer = true;
                    u1182.PaceDirection = 1;
                    u1182.BearerMode = v1167.savedBearerMode or u237.BEARER_MODE_CENTER;
                    u1182.IsPacing = v1167.savedBearerPacing or false;
                    u1182.HasBullet = true;
                    u1182.Morale = 100;
                    u313(u1182);
                    table.insert(v1167.slots, 1, u1182.ShortId);

                    if u1182.ActiveTween then
                        u1182.ActiveTween:Cancel();
                        u1182.ActiveTween = nil;
                    end;

                    if u1182.Pathfinder and (u1182.Model and u1182.Model.Parent) then
                        pcall(function() -- Line: 5760
                            -- upvalues: u1182 (copy)
                            u1182.Pathfinder:Stop();
                        end);
                    end;

                    moveNpcTo(u1182, u1182.RegimentTarget);
                    v1183.Type = "Single";
                    v1183.isBearer = true;
                    u17.nextFlagRevision(v1167);
                    v1184 = v1167._flagDropRevision;
                    v1180 = u1182;

                    for i in pairs(readyPlayers) do
                        Server.NpcSpawn.Fire(i, v1183);
                        v1185 = u17.flagVisual;
                        v1186 = "Held";
                        v1187 = p1164.UserId;
                        v1188 = u1182.ShortId;
                        v1189 = true;
                        v1190 = u1182.CompanyOwner and u1182.CompanyOwner.UserId;
                        v1185:FireClient(i, v1186, v1187, p1165, v1188, v1189, v1184, v1190, u1182.CompanyIndex);
                        Server.NpcBecomeBearer.Fire(i, u1182.ShortId);
                        Server.NpcWeaponState.Fire(i, u1182.ShortId, u237.WEAPON_IDLE);
                    end;
                end;
            elseif u1182 then
                finishFlagReturn(p1164, p1165, v1167, v1168);
                rememberFlagCarrierPosition(v1167, u1182.Root.Position, u1182.ShortId);
                u1182.IsRegiment = true;
                u1182.RegimentFacing = v1178.LookVector;
                u1182.RegimentTarget = v1179.Position;
                u1182.CompanyOwner = p1164;
                u1182.IsFlagBearer = true;
                u1182.PaceDirection = 1;
                u1182.BearerMode = v1167.savedBearerMode or u237.BEARER_MODE_CENTER;
                u1182.IsPacing = v1167.savedBearerPacing or false;
                u1182.HasBullet = true;
                u1182.Morale = 100;
                u313(u1182);
                table.insert(v1167.slots, 1, u1182.ShortId);

                if u1182.ActiveTween then
                    u1182.ActiveTween:Cancel();
                    u1182.ActiveTween = nil;
                end;

                if u1182.Pathfinder and (u1182.Model and u1182.Model.Parent) then
                    pcall(function() -- Line: 5760
                        -- upvalues: u1182 (copy)
                        u1182.Pathfinder:Stop();
                    end);
                end;

                moveNpcTo(u1182, u1182.RegimentTarget);
                v1183.Type = "Single";
                v1183.isBearer = true;
                u17.nextFlagRevision(v1167);
                v1184 = v1167._flagDropRevision;
                v1180 = u1182;

                for i in pairs(readyPlayers) do
                    Server.NpcSpawn.Fire(i, v1183);
                    v1185 = u17.flagVisual;
                    v1186 = "Held";
                    v1187 = p1164.UserId;
                    v1188 = u1182.ShortId;
                    v1189 = true;
                    v1190 = u1182.CompanyOwner and u1182.CompanyOwner.UserId;
                    v1185:FireClient(i, v1186, v1187, p1165, v1188, v1189, v1184, v1190, u1182.CompanyIndex);
                    Server.NpcBecomeBearer.Fire(i, u1182.ShortId);
                    Server.NpcWeaponState.Fire(i, u1182.ShortId, u237.WEAPON_IDLE);
                end;
            end;
        end;

        if v1180 then
            commitCompanyRecovery(p1164, p1165, v1167, v1169);
            flushRecoveryReinforcements(p1164, p1165, v1167);
            syncCompanies(p1164);
            u794(p1164, p1165);

            return true;
        end;

        if v1167._flagReturnAttempt == v1168 then
            v1167._flagReturnAttempt = nil;
        end;

        u355(p1164, p1165, v1171);
        syncCompanies(p1164);
        u794(p1164, p1165);

        return false;
    end;

    u364 = function(p1192, p1193) -- Line: 5804
        -- upvalues: companies (copy), activeNpcs (copy), isLiveFlagCarrierNpc (copy), NWBConfig (ref), u313 (ref), u237 (copy), u938 (ref), u310 (ref), moveNpcTo (ref)
        local v1194 = companies[p1192] and companies[p1192][p1193];

        if not v1194 then
            return;
        end;

        local flagState = v1194.flagState;

        if not (flagState and (flagState.isDropped and not flagState.isEnemyHeld)) then
            return;
        end;

        if flagState.pickupNpcId then
            local v1195 = activeNpcs[flagState.pickupNpcId];

            if isLiveFlagCarrierNpc(v1195) and not (v1195._pendingCompanySpawn or (v1195.IsFlagBearer or (v1195._friendlyFlagCarrier or (v1195._isEnemyFlagCarrier or (v1195._carriedFlagOwner ~= nil or (v1195._carriedFlagCompIdx ~= nil or (v1195._goingForFlag ~= "pickup_friendly" or (v1195._targetFlagOwner ~= p1192 or v1195._targetFlagCompIdx ~= p1193)))))))) then
                return;
            end;

            flagState.pickupNpcId = nil;
            flagState.pickupLastDistance = nil;
            flagState.pickupHoldNpcId = nil;
            flagState.pickupNoProgressAccum = 0;
            flagState.pickupHoldAccum = 0;
        end;

        local worldPos = flagState.worldPos;

        if not worldPos then
            return;
        end;

        local v1196 = (1 / 0);
        local v1197 = (1 / 0);
        local u1198 = nil;
        local v1199 = nil;

        for _, v in ipairs(v1194.slots) do
            local v1200 = activeNpcs[v];

            if isLiveFlagCarrierNpc(v1200) and not (v1200._pendingCompanySpawn or (v1200.IsFlagBearer or (v1200._goingForFlag or (v1200._friendlyFlagCarrier or (v1200._isEnemyFlagCarrier or (v1200._carriedFlagOwner ~= nil or (v1200._carriedFlagCompIdx ~= nil or (v1200._flagPickupRetryAfter or 0) > os.clock()))))))) then
                local Magnitude = (v1200.Root.Position - worldPos).Magnitude;

                if Magnitude < v1196 then
                    v1199 = v1200;
                    v1196 = Magnitude;
                end;

                if v1200.IsFlagGuard and Magnitude < v1197 then
                    u1198 = v1200;
                    v1197 = Magnitude;
                end;
            end;
        end;

        if not (u1198 and (v1197 <= (NWBConfig.FlagGuard.PickupPreferenceRadius or 26) and v1197 <= v1196 + (NWBConfig.FlagGuard.PickupPreferenceLeeway or 10))) then
            v1197 = v1196;
            u1198 = v1199;
        end;

        local v1201 = p1192.Team and p1192.Team.Name;
        local v1202 = NWBConfig.FlagGuard.AlliedPickupDistanceAdvantage or 5;
        local v1203 = NWBConfig.FlagGuard.ImmediateAlliedRescueRadius or 16;

        for _, v in pairs(activeNpcs) do
            local v1204;

            if v then
                v1204 = v.CompanyOwner;
            else
                v1204 = v;
            end;

            if v1204 then
                if v1204 == p1192 then
                    v1204 = false;
                elseif v1204.Team and (p1192.Team and v1204.Team == p1192.Team) then
                    v1204 = true;
                elseif v1201 then
                    v1204 = v.TeamName == v1201;
                else
                    v1204 = v1201;
                end;
            end;

            if v1204 and (v.ClassKey ~= "Cavalry" and (isLiveFlagCarrierNpc(v) and not (v._pendingCompanySpawn or (v.IsFlagBearer or (v._goingForFlag or (v._friendlyFlagCarrier or (v._isEnemyFlagCarrier or (v._carriedFlagOwner ~= nil or (v._carriedFlagCompIdx ~= nil or (v._flagPickupRetryAfter or 0) > os.clock()))))))))) then
                local Magnitude = (v.Root.Position - worldPos).Magnitude;

                if not (u1198 and (Magnitude > v1203 or Magnitude >= v1197)) or Magnitude + v1202 < v1197 then
                    v1197 = Magnitude;
                    u1198 = v;
                end;
            end;
        end;

        if u1198 then
            u1198._goingForFlag = "pickup_friendly";
            u1198._targetFlagOwner = p1192;
            u1198._targetFlagCompIdx = p1193;
            flagState.pickupNpcId = u1198.ShortId;
            flagState.pickupLastDistance = v1197;
            flagState.pickupNoProgressAccum = 0;
            u1198._guardCatchupSpeed = nil;
            u313(u1198);

            if u1198.WeaponState ~= u237.WEAPON_IDLE then
                u938(u1198, u237.WEAPON_IDLE, nil);
            end;

            if u1198.MeleeState ~= u237.MELEE_IDLE then
                u310(u1198, u237.MELEE_IDLE);
            end;

            if u1198.ActiveTween then
                u1198.ActiveTween:Cancel();
                u1198.ActiveTween = nil;
            end;

            if u1198.Pathfinder and (u1198.Model and u1198.Model.Parent) then
                pcall(function() -- Line: 5911
                    -- upvalues: u1198 (ref)
                    u1198.Pathfinder:Stop();
                end);
            end;

            moveNpcTo(u1198, worldPos);
        end;
    end;

    local function u1221(p1205, p1206, u1207) -- Line: 5918
        -- upvalues: companies (copy), canNpcTakeDroppedFlag (copy), sendFlagCaptureProgress (copy), GameSettings (ref), u219 (copy), u1191 (ref), Players (ref), u34 (ref), FlagCaptureProgress (copy), activeNpcs (copy), cancelNpcMove (ref), setFlagGuardStatus (copy), u237 (copy), u363 (copy), u313 (ref), rememberFlagCarrierPosition (copy), MatchManager (copy), u17 (ref), readyPlayers (copy), Server (ref), u794 (ref), getBearerTarget (copy), moveNpcTo (ref), u938 (ref), u310 (ref)
        local v1208 = companies[p1205] and companies[p1205][p1206];

        if not v1208 then
            return;
        end;

        local flagState = v1208.flagState;

        if not flagState then
            return;
        end;

        if not canNpcTakeDroppedFlag(u1207, p1205, p1206, true) then
            return;
        end;

        sendFlagCaptureProgress(flagState, "_friendlyHud");
        sendFlagCaptureProgress(flagState, "_enemyHud");
        local pickupNpcId = flagState.pickupNpcId;

        if u1207.CompanyOwner ~= p1205 then
            if not (v1208.isBroken or (#v1208.slots <= 0 or #v1208.slots >= GameSettings.CompanyBotLimit(v1208))) then
                if not u219.recovery.hasBudget() then
                    local recovery = u219.recovery;
                    recovery.retries = recovery.retries + 1;

                    return;
                end;

                u1207._goingForFlag = nil;
                u1207._targetFlagOwner = nil;
                u1207._targetFlagCompIdx = nil;
                flagState.pickupNpcId = nil;

                if u1191(p1205, p1206) then
                    if u1207 then
                        u1207 = u1207.CompanyOwner;
                    end;

                    if u1207 and u1207.Parent == Players then
                        u34 = u34 + 1;
                        FlagCaptureProgress:FireClient(u1207, true, "FLAG RECOVERED", 1, 0, u34);
                    end;
                end;

                return;
            end;

            u1207._goingForFlag = nil;
            u1207._targetFlagOwner = nil;
            u1207._targetFlagCompIdx = nil;
        end;

        if pickupNpcId then
            local v1209 = activeNpcs[pickupNpcId];

            if v1209 and (v1209 == u1207 or v1209._targetFlagOwner == p1205 and (v1209._targetFlagCompIdx == p1206 and v1209._carriedFlagOwner == nil)) then
                v1209._goingForFlag = nil;
                v1209._targetFlagOwner = nil;
                v1209._targetFlagCompIdx = nil;
                cancelNpcMove(v1209);
            end;
        end;

        flagState.pickupNpcId = nil;

        if u1207.CompanyOwner == p1205 and u1207.CompanyIndex == p1206 then
            for _, v in ipairs(v1208.slots) do
                local v1210 = activeNpcs[v];

                if v1210 and (v1210._targetFlagOwner == p1205 and (v1210._targetFlagCompIdx == p1206 and v1210._carriedFlagOwner == nil)) then
                    v1210._goingForFlag = nil;
                    v1210._targetFlagOwner = nil;
                    v1210._targetFlagCompIdx = nil;
                end;
            end;

            if v1208 and v1208.classKey ~= "Artillery" then
                v1208._closeRanksPending = true;
                v1208._nextFormationMaintenance = 0;
            end;

            u1207._guardCatchupSpeed = nil;

            if u1207.IsFlagGuard then
                u1207.IsFlagGuard = false;
                setFlagGuardStatus(u1207, false);
                local v1211 = companies[u1207.CompanyOwner];

                if v1211 then
                    v1211 = v1211[u1207.CompanyIndex];
                end;

                if v1211 then
                    v1211._flagGuardsDesignated = false;
                    v1211._flagGuardCount = math.max(0, (v1211._flagGuardCount or 1) - 1);
                end;
            end;

            u1207.IsFlagBearer = true;
            u1207.Role = u237.ROLE_OFFICER;
            u1207.BearerMode = v1208.savedBearerMode or u237.BEARER_MODE_CENTER;
            u1207.IsPacing = v1208.savedBearerPacing or false;
            u1207.PaceDirection = 1;
            u1207.WeaponState = u237.WEAPON_IDLE;
            u363(p1205, p1206);
            u1207.WeaponTimer = 0;
            u1207.WeaponTarget = nil;
            u1207.AimAlign.Enabled = false;
            u313(u1207);
            local v1212;

            if (v1208.rushTimer or 0) <= 0 then
                v1212 = v1208.isBroken == true;
            else
                v1212 = false;
            end;

            local v1213 = v1212 and (v1208.brokenTimer or 0) or 0;
            v1208.isBroken = v1212;
            v1208.brokenTimer = v1213;
            v1208.flagState = {
                isDropped = false,
                isEnemyHeld = false,
                worldPos = nil,
                holderNpcId = nil,
                captureAccum = 0,
                captureBroadcastAccum = 0,
                pickupNpcId = nil,
                capturingPlayer = nil,
                capturingCompIdx = nil,
                reassignCooldown = 0,
                _chaseAccum = 0,
                captureNpcs = {}
            };
            v1208.bearerRespawnGate = false;
            rememberFlagCarrierPosition(v1208, u1207.Root.Position, u1207.ShortId);
            local CompanyCareerService = MatchManager.CompanyCareerService;

            if CompanyCareerService and type(CompanyCareerService.ColoursEvent) == "function" then
                pcall(CompanyCareerService.ColoursEvent, CompanyCareerService, p1205, p1206, v1208, "recovered");
            end;

            local v1214;

            if u1207 then
                v1214 = u1207.CompanyOwner;
            else
                v1214 = u1207;
            end;

            if v1214 and v1214.Parent == Players then
                u34 = u34 + 1;
                FlagCaptureProgress:FireClient(v1214, true, "FLAG RECOVERED", 1, 0, u34);
            end;

            u17.nextFlagRevision(v1208);
            local _flagDropRevision = v1208._flagDropRevision;

            for i in pairs(readyPlayers) do
                u17.flagVisual:FireClient(i, "Held", p1205.UserId, p1206, u1207.ShortId, true, _flagDropRevision, u1207.CompanyOwner and u1207.CompanyOwner.UserId, u1207.CompanyIndex);
                Server.NpcBecomeBearer.Fire(i, u1207.ShortId);
                Server.NpcWeaponState.Fire(i, u1207.ShortId, u237.WEAPON_IDLE);
            end;

            u794(p1205, p1206);

            if v1208.anchorCF then
                u1207.RegimentTarget = getBearerTarget(u1207, v1208).Position;
                u1207.MoveRetries = 0;

                if u1207.ActiveTween then
                    u1207.ActiveTween:Cancel();
                    u1207.ActiveTween = nil;
                end;

                if u1207.Pathfinder and (u1207.Model and u1207.Model.Parent) then
                    pcall(function() -- Line: 6045
                        -- upvalues: u1207 (copy)
                        u1207.Pathfinder:Stop();
                    end);
                end;

                moveNpcTo(u1207, u1207.RegimentTarget);
            end;
        else
            local v1215 = companies[p1205] and companies[p1205][p1206];

            if not v1215 then
                return;
            end;

            if not v1215.flagState then
                return;
            end;

            u1207._goingForFlag = nil;
            u1207._targetFlagOwner = nil;
            u1207._targetFlagCompIdx = nil;
            local v1216;

            if (v1215.rushTimer or 0) <= 0 then
                v1216 = v1215.isBroken == true;
            else
                v1216 = false;
            end;

            local v1217 = v1216 and (v1215.brokenTimer or 0) or 0;
            v1215.isBroken = v1216;
            v1215.brokenTimer = v1217;
            u1207._guardCatchupSpeed = nil;

            if u1207.IsFlagGuard then
                u1207.IsFlagGuard = false;
                setFlagGuardStatus(u1207, false);
                local v1218 = companies[u1207.CompanyOwner];

                if v1218 then
                    v1218 = v1218[u1207.CompanyIndex];
                end;

                if v1218 then
                    v1218._flagGuardsDesignated = false;
                    v1218._flagGuardCount = math.max(0, (v1218._flagGuardCount or 1) - 1);
                end;
            end;

            u1207._friendlyFlagCarrier = true;
            u1207._carriedFlagOwner = p1205;
            u1207._carriedFlagCompIdx = p1206;
            u938(u1207, u237.WEAPON_IDLE, nil);
            u310(u1207, u237.MELEE_IDLE);
            u1207.WeaponTarget = nil;
            u1207.MeleeTarget = nil;
            u313(u1207);
            v1215.flagState = {
                isDropped = false,
                isEnemyHeld = false,
                isFriendlyHeld = true,
                worldPos = nil,
                captureAccum = 0,
                captureBroadcastAccum = 0,
                pickupNpcId = nil,
                capturingPlayer = nil,
                capturingCompIdx = nil,
                reassignCooldown = 0,
                _chaseAccum = 0,
                holderNpcId = u1207.ShortId,
                captureNpcs = {},
                dropWaseBroken = v1216,
                dropBrokenTimer = v1217
            };
            v1215.bearerRespawnGate = false;
            rememberFlagCarrierPosition(v1215, u1207.Root.Position, u1207.ShortId);
            local v1219;

            if u1207 then
                v1219 = u1207.CompanyOwner;
            else
                v1219 = u1207;
            end;

            if v1219 and v1219.Parent == Players then
                u34 = u34 + 1;
                FlagCaptureProgress:FireClient(v1219, true, "FLAG RECOVERED", 1, 0, u34);
            end;

            u17.nextFlagRevision(v1215);
            local _flagDropRevision = v1215._flagDropRevision;

            for i in pairs(readyPlayers) do
                u17.flagVisual:FireClient(i, "Held", p1205.UserId, p1206, u1207.ShortId, true, _flagDropRevision, u1207.CompanyOwner and u1207.CompanyOwner.UserId, u1207.CompanyIndex);
            end;

            if companies[p1205] then
                for _, v in ipairs(v1215.slots) do
                    local v1220 = activeNpcs[v];

                    if v1220 and (v1220.Root and not v1220.IsFlagBearer) then
                        if u1207.ActiveTween then
                            u1207.ActiveTween:Cancel();
                            u1207.ActiveTween = nil;
                        end;

                        if u1207.Pathfinder then
                            pcall(function() -- Line: 6118
                                -- upvalues: u1207 (copy)
                                u1207.Pathfinder:Stop();
                            end);
                        end;

                        moveNpcTo(u1207, v1220.Root.Position);
                        break;
                    end;
                end;
            end;

            u794(p1205, p1206);
        end;
    end;

    local function v1236(p1222, p1223, p1224, p1225) -- Line: 6131
        -- upvalues: companies (copy), activeNpcs (copy), GameSettings (ref), isLiveFlagCarrierNpc (copy), u237 (copy), u938 (ref), u310 (ref), moveNpcTo (ref)
        local v1226 = companies[p1222] and companies[p1222][p1223];
        local v1227 = companies[p1224] and companies[p1224][p1225];

        if not (v1226 and (v1227 and (v1226.classKey ~= "Cavalry" and v1227.classKey ~= "Cavalry"))) then
            return;
        end;

        local flagState = v1227.flagState;

        if not (flagState and (flagState.isDropped and not flagState.isEnemyHeld)) then
            return;
        end;

        local worldPos = flagState.worldPos;

        if not worldPos then
            return;
        end;

        local v1228 = {};

        for _, v in ipairs(flagState.captureNpcs or {}) do
            local v1229 = activeNpcs[v];

            if v1229 and (v1229._goingForFlag == "capture" and (v1229._targetFlagOwner == p1224 and (v1229._targetFlagCompIdx == p1225 and not (v1229._friendlyFlagCarrier or v1229._isEnemyFlagCarrier)))) then
                table.insert(v1228, v);
            end;
        end;

        flagState.captureNpcs = v1228;
        local v1230 = GameSettings.FLAG_CAPTURE_BOTS - #v1228;

        if v1230 <= 0 then
            return;
        end;

        local v1231 = {};

        for _, v in ipairs(v1226.slots) do
            local v1232 = activeNpcs[v];

            if isLiveFlagCarrierNpc(v1232) and not (v1232.IsFlagBearer or (v1232._goingForFlag or (v1232._friendlyFlagCarrier or (v1232._isEnemyFlagCarrier or (v1232._carriedFlagOwner ~= nil or (v1232._carriedFlagCompIdx ~= nil or (v1232.MeleeState == u237.MELEE_BOT_ATK or v1232.MeleeState == u237.MELEE_UP_ATK))))))) then
                table.insert(v1231, v1232);
            end;
        end;

        table.sort(v1231, function(p1233, p1234) -- Line: 6166
            -- upvalues: worldPos (copy)
            return (p1233.Root.Position - worldPos).Magnitude < (p1234.Root.Position - worldPos).Magnitude;
        end);

        for i = 1, math.min(v1230, #v1231) do
            local u1235 = v1231[i];
            u1235._goingForFlag = "capture";
            u1235._targetFlagOwner = p1224;
            u1235._targetFlagCompIdx = p1225;

            if u1235.WeaponState ~= u237.WEAPON_IDLE then
                u938(u1235, u237.WEAPON_IDLE, nil);
            end;

            u310(u1235, u237.MELEE_IDLE);
            u1235.MeleeTarget = nil;

            if u1235.ActiveTween then
                u1235.ActiveTween:Cancel();
                u1235.ActiveTween = nil;
            end;

            if u1235.Pathfinder and (u1235.Model and u1235.Model.Parent) then
                pcall(function() -- Line: 6183
                    -- upvalues: u1235 (copy)
                    u1235.Pathfinder:Stop();
                end);
            end;

            moveNpcTo(u1235, worldPos);
            table.insert(flagState.captureNpcs, u1235.ShortId);
            flagState.capturingPlayer = p1222;
            flagState.capturingCompIdx = p1223;
            local _ = i;
        end;
    end;

    local function u1258(p1237, p1238, u1239, p1240, p1241) -- Line: 6194
        -- upvalues: companies (copy), canNpcTakeDroppedFlag (copy), u237 (copy), rememberFlagCarrierPosition (copy), GameSettings (ref), sendFlagCaptureProgress (copy), activeNpcs (copy), readyPlayers (copy), Server (ref), Players (ref), u34 (ref), FlagCaptureProgress (copy), u17 (ref), moveNpcTo (ref), isLiveFlagCarrierNpc (copy), NWBConfig (ref), u938 (ref), u310 (ref), cancelNpcMove (ref)
        local v1242 = companies[p1240] and companies[p1240][p1241];

        if not v1242 then
            return;
        end;

        local flagState = v1242.flagState;

        if not (flagState and flagState.isDropped) then
            return;
        end;

        if not (canNpcTakeDroppedFlag(u1239, p1240, p1241, false) and (u1239.CompanyOwner == p1237 and u1239.CompanyIndex == p1238)) then
            return;
        end;

        u1239._isEnemyFlagCarrier = true;
        u1239._carriedFlagOwner = p1240;
        u1239._carriedFlagCompIdx = p1241;
        u1239._goingForFlag = nil;
        u1239.WeaponState = u237.WEAPON_IDLE;
        u1239.WeaponTimer = 0;
        u1239.WeaponTarget = nil;
        u1239.AimAlign.Enabled = false;
        flagState.isDropped = false;
        flagState.isEnemyHeld = true;
        flagState.holderNpcId = u1239.ShortId;
        flagState.worldPos = u1239.Root and u1239.Root.Position or flagState.worldPos;
        rememberFlagCarrierPosition(v1242, flagState.worldPos, u1239.ShortId);
        flagState.captureAccum = math.clamp(flagState.captureAccum or 0, 0, GameSettings.FLAG_CAPTURE_TIME);
        flagState.captureBroadcastAccum = 0;
        flagState.captureConfirmAccum = 0;
        flagState.abandonedAccum = 0;
        flagState.pickupHoldNpcId = nil;
        flagState.pickupHoldAccum = 0;
        flagState.enemyPickupHoldNpcId = nil;
        flagState.enemyPickupHoldAccum = 0;
        flagState._chaseAccum = 0;
        flagState.capturingPlayer = p1237;
        flagState.capturingCompIdx = p1238;
        sendFlagCaptureProgress(flagState, "_friendlyHud");
        sendFlagCaptureProgress(flagState, "_enemyHud");

        if flagState.pickupNpcId then
            local v1243 = activeNpcs[flagState.pickupNpcId];

            if v1243 and (v1243._targetFlagOwner == p1240 and (v1243._targetFlagCompIdx == p1241 and v1243._carriedFlagOwner == nil)) then
                v1243._goingForFlag = nil;
                v1243._targetFlagOwner = nil;
                v1243._targetFlagCompIdx = nil;
            end;

            flagState.pickupNpcId = nil;
        end;

        for _, v in ipairs(flagState.captureNpcs or {}) do
            local v1244 = activeNpcs[v];

            if v1244 and (v1244 ~= u1239 and (v1244._targetFlagOwner == p1240 and (v1244._targetFlagCompIdx == p1241 and v1244._carriedFlagOwner == nil))) then
                v1244._goingForFlag = nil;
                v1244._targetFlagOwner = nil;
                v1244._targetFlagCompIdx = nil;
            end;
        end;

        flagState.captureNpcs = {};

        for i in pairs(readyPlayers) do
            Server.NpcWeaponState.Fire(i, u1239.ShortId, u237.WEAPON_IDLE);
        end;

        local v1245;

        if u1239 then
            v1245 = u1239.CompanyOwner;
        else
            v1245 = u1239;
        end;

        if v1245 and v1245.Parent == Players then
            u34 = u34 + 1;
            FlagCaptureProgress:FireClient(v1245, true, "ENEMY FLAG TAKEN", 1, 0, u34);
        end;

        u17.nextFlagRevision(v1242);
        local _flagDropRevision = v1242._flagDropRevision;

        for i in pairs(readyPlayers) do
            u17.flagVisual:FireClient(i, "Held", p1240.UserId, p1241, u1239.ShortId, false, _flagDropRevision, u1239.CompanyOwner and u1239.CompanyOwner.UserId, u1239.CompanyIndex);
        end;

        local v1246 = companies[p1237] and companies[p1237][p1238];

        if v1246 and v1246.anchorCF then
            if u1239.ActiveTween then
                u1239.ActiveTween:Cancel();
                u1239.ActiveTween = nil;
            end;

            if u1239.Pathfinder and (u1239.Model and u1239.Model.Parent) then
                pcall(function() -- Line: 6272
                    -- upvalues: u1239 (copy)
                    u1239.Pathfinder:Stop();
                end);
            end;

            moveNpcTo(u1239, v1246.anchorCF.Position);
        end;

        local v1247 = {};

        for _, v in ipairs(v1242.slots) do
            local v1248 = activeNpcs[v];

            if isLiveFlagCarrierNpc(v1248) and not (v1248._pendingCompanySpawn or (v1248.IsFlagBearer or (v1248.IsFlagGuard or (v1248._goingForFlag or (v1248._friendlyFlagCarrier or (v1248._isEnemyFlagCarrier or (v1248._carriedFlagOwner ~= nil or v1248._carriedFlagCompIdx ~= nil))))))) then
                table.insert(v1247, v1248);
            end;
        end;

        table.sort(v1247, function(p1249, p1250) -- Line: 6290
            -- upvalues: u1239 (copy)
            return (p1249.Root.Position - u1239.Root.Position).Magnitude < (p1250.Root.Position - u1239.Root.Position).Magnitude;
        end);
        local v1251;

        if v1242.isBroken then
            v1251 = NWBConfig.FlagGuard.BrokenStolenFlagRecoveryRankers or 0;
        else
            v1251 = NWBConfig.FlagGuard.StolenFlagRecoveryRankers or 2;
        end;

        for i = 1, math.min(v1251, #v1247) do
            local v1252 = v1247[i];
            v1252._stolenFlagRecoveryHolderId = u1239.ShortId;
            v1252.MeleeTarget = u1239;

            if v1252.WeaponState ~= u237.WEAPON_IDLE then
                u938(v1252, u237.WEAPON_IDLE, nil);
            end;

            u310(v1252, u237.MELEE_IDLE);
            cancelNpcMove(v1252);
            local _ = i;
        end;

        if v1246 then
            local v1253 = {};

            for _, v in ipairs(v1246.slots) do
                local v1254 = activeNpcs[v];

                if v1254 ~= u1239 and (isLiveFlagCarrierNpc(v1254) and not (v1254._pendingCompanySpawn or (v1254.IsFlagBearer or (v1254.IsFlagGuard or (v1254._goingForFlag or (v1254._friendlyFlagCarrier or (v1254._isEnemyFlagCarrier or (v1254._carriedFlagOwner ~= nil or v1254._carriedFlagCompIdx ~= nil)))))))) then
                    table.insert(v1253, v1254);
                end;
            end;

            table.sort(v1253, function(p1255, p1256) -- Line: 6321
                -- upvalues: u1239 (copy)
                return (p1255.Root.Position - u1239.Root.Position).Magnitude < (p1256.Root.Position - u1239.Root.Position).Magnitude;
            end);

            for i = 1, math.min(NWBConfig.FlagGuard.CapturedFlagEscorts or 2, #v1253) do
                local v1257 = v1253[i];
                v1257._capturedFlagEscortHolderId = u1239.ShortId;
                v1257._capturedFlagEscortSlot = i;
                v1257.MeleeTarget = nil;

                if v1257.WeaponState ~= u237.WEAPON_IDLE then
                    u938(v1257, u237.WEAPON_IDLE, nil);
                end;

                u310(v1257, u237.MELEE_IDLE);
                cancelNpcMove(v1257);
                local _ = i;
            end;
        end;
    end;

    function u219.creditFlagCapture(p1259, p1260, p1261, p1262, p1263, p1264, p1265) -- Line: 6341
        -- upvalues: u232 (ref), NWBConfig (ref), activeNpcs (copy), u313 (ref), u794 (ref), MatchManager (copy)
        if p1263 and u232 then
            p1263.momentumTimer = NWBConfig.Momentum.Duration;

            for _, v in ipairs(p1263.slots) do
                local v1266 = activeNpcs[v];

                if v1266 then
                    u313(v1266);
                end;
            end;

            if p1261 and p1262 then
                u794(p1261, p1262);
            end;
        end;

        MatchManager.onFlagCaptured(p1259, p1260, p1261, p1262, p1264, p1265);
    end;

    u219.departedFlags = {};

    function u219.showDepartedFlag(p1267, p1268) -- Line: 6358
        -- upvalues: u17 (ref)
        u17.flagVisual:FireClient(p1268, "Drop", p1267.owner.UserId, p1267.index, p1267.flagState.worldPos, p1267._flagDropRevision, true, p1267.image);
    end;

    function u219.finishDepartedFlag(p1269, p1270, p1271) -- Line: 6362
        -- upvalues: u219 (copy), sendFlagCaptureProgress (copy), u17 (ref), readyPlayers (copy), MatchManager (copy), companies (copy), collectObjectiveSupport (copy), Players (ref), u34 (ref), FlagCaptureProgress (copy)
        if u219.departedFlags[p1269.key] ~= p1269 then
            return;
        end;

        u219.departedFlags[p1269.key] = nil;
        sendFlagCaptureProgress(p1269.flagState, "_enemyHud");
        local owner = p1269.owner;
        local index = p1269.index;
        local v1272;

        if p1270 then
            v1272 = p1270.CompanyOwner;
        else
            v1272 = p1270;
        end;

        local v1273;

        if p1270 then
            v1273 = p1270.CompanyIndex;
        else
            v1273 = p1270;
        end;

        local v1274 = u17.nextFlagRevision(p1269);

        for i in pairs(readyPlayers) do
            u17.flagVisual:FireClient(i, "Scored", owner.UserId, index, v1272 and (v1272.UserId or 0) or 0, v1273 or 0, v1274);
        end;

        if p1271 or not MatchManager.isBattleActive() then
            return;
        end;

        if not p1270 then
            local v1275, v1276 = u219.topObjectiveLine(owner, p1269, nil, nil, p1269.team);
            MatchManager.onFlagLost(owner, index, v1275, v1276, p1269);

            return;
        end;

        local v1277 = companies[v1272][v1273];
        local v1278 = collectObjectiveSupport(p1269, v1272, v1273, p1269.flagState.worldPos);
        local _ = p1269.flagState;

        if p1270 then
            p1270 = p1270.CompanyOwner;
        end;

        if p1270 and p1270.Parent == Players then
            u34 = u34 + 1;
            FlagCaptureProgress:FireClient(p1270, true, "ENEMY FLAG TAKEN", 1, 0, u34);
        end;

        local CompanyCareerService = MatchManager.CompanyCareerService;

        if CompanyCareerService and type(CompanyCareerService.ColoursEvent) == "function" then
            pcall(CompanyCareerService.ColoursEvent, CompanyCareerService, v1272, v1273, v1277, "captured");
        end;

        u219.creditFlagCapture(owner, index, v1272, v1273, v1277, v1278, p1269);
    end;

    function u219.departFlag(p1279, p1280, p1281, p1282) -- Line: 6387
        -- upvalues: GameSettings (ref), MatchManager (copy), u219 (copy), activeNpcs (copy), isLiveFlagCarrierNpc (copy), Players (ref), companies (copy), u365 (ref), u363 (copy), u17 (ref), isFiniteWorldPosition (copy), readyPlayers (copy)
        local flagState = p1281.flagState;

        if p1281._overrunScheduled or (p1281._scatterCommitted or (p1281._flagDeparted or not (flagState and ((p1281.rushTimer or 0) <= 0 and (not GameSettings.IsFlaglessClass(p1281.classKey) and (p1282 and (p1282.Name == "ATTACKERS" or p1282.Name == "DEFENDERS"))))))) or (not MatchManager.isBattleActive() or (workspace:GetAttribute("MapLoading") or workspace:GetAttribute("NWB_IsTutorialServer"))) then
            return;
        end;

        local v1283 = tostring(p1279.UserId) .. "_" .. p1280;

        if u219.departedFlags[v1283] then
            return;
        end;

        local v1284 = {
            key = v1283,
            owner = p1279,
            index = p1280,
            team = p1282,
            classKey = p1281.classKey,
            name = p1279:GetAttribute("NWB_CompanyDisplayName") or (p1279:GetAttribute("RegimentName") or p1279.Name),
            icon = p1279:GetAttribute("NWB_CompanyIdentifierImage"),
            class = p1279:GetAttribute("NWB_RegimentClass"),
            image = p1279:GetAttribute("NWB_BattlefieldFlagImage"),
            map = workspace:FindFirstChild("game"),
            _breakKills = p1281._breakKills,
            _objectiveSupport = p1281._objectiveSupport,
            flagState = {
                isDropped = true,
                worldPos = flagState.worldPos,
                captureAccum = flagState.captureAccum or 0
            }
        };
        p1281._flagDeparted = true;
        local v1285 = flagState.holderNpcId and activeNpcs[flagState.holderNpcId];

        if flagState.isEnemyHeld and (isLiveFlagCarrierNpc(v1285) and (v1285._isEnemyFlagCarrier and (v1285._carriedFlagOwner == p1279 and (v1285._carriedFlagCompIdx == p1280 and (v1285.CompanyOwner == flagState.capturingPlayer and (v1285.CompanyIndex == flagState.capturingCompIdx and (v1285.CompanyOwner and (v1285.CompanyOwner.Parent == Players and (v1285.CompanyOwner.Team and (v1285.CompanyOwner.Team ~= p1282 and (v1285.CompanyOwner.Team.Name ~= "NO TEAM" and (v1285.CompanyOwner:GetAttribute("IsSpectator") ~= true and (companies[v1285.CompanyOwner] and companies[v1285.CompanyOwner][v1285.CompanyIndex]))))))))))))) then
            u365(p1279, p1280, v1285.CompanyOwner, v1285.CompanyIndex, v1284);

            return;
        end;

        local v1286 = flagState.enemyPickupHoldNpcId and activeNpcs[flagState.enemyPickupHoldNpcId];

        if flagState.isDropped and (v1286 and (v1286._targetFlagOwner == p1279 and v1286._targetFlagCompIdx == p1280)) then
            local v1287 = flagState.enemyPickupHoldAccum or 0;
            local v1288 = companies[v1286.CompanyOwner] and companies[v1286.CompanyOwner][v1286.CompanyIndex];
            v1284.picker = v1286;
            v1284.held = v1287;
            v1284.line = v1288;
        end;

        u363(p1279, p1280);
        v1284._flagDropRevision = u17.nextFlagRevision(p1281);
        u219.departedFlags[v1283] = v1284;

        if isFiniteWorldPosition(flagState.worldPos) and v1284.flagState.captureAccum < GameSettings.FLAG_CAPTURE_TIME then
            for i in pairs(readyPlayers) do
                u219.showDepartedFlag(v1284, i);
            end;

            return;
        end;

        u219.finishDepartedFlag(v1284, nil, false);
    end;

    function u219.stepDepartedFlags(p1289, p1290) -- Line: 6431
        -- upvalues: u219 (copy), MatchManager (copy), GameSettings (ref), forEachNpcInRadius (copy), activeNpcs (copy), canNpcTakeDroppedFlag (copy), sendFlagCaptureProgress (copy), companies (copy)
        if not next(u219.departedFlags) then
            return;
        end;

        local u1291 = {};

        for _, v in pairs(u219.departedFlags) do
            local flagState = v.flagState;

            if MatchManager.isBattleActive() and (not workspace:GetAttribute("MapLoading") and workspace:FindFirstChild("game") == v.map) then
                flagState.captureAccum = flagState.captureAccum + p1289;

                if flagState.captureAccum >= GameSettings.FLAG_CAPTURE_TIME then
                    u219.finishDepartedFlag(v, nil, false);
                else
                    local u1292 = nil;
                    local u1293 = (1 / 0);
                    forEachNpcInRadius(flagState.worldPos, GameSettings.FLAG_PICKUP_RADIUS, function(p1294) -- Line: 6447
                        -- upvalues: u1291 (copy), activeNpcs (ref), canNpcTakeDroppedFlag (ref), v (copy), u1292 (ref), u1293 (ref)
                        if u1291[p1294] or (activeNpcs[p1294.ShortId] ~= p1294 or p1294._goingForFlag) then
                            return;
                        end;

                        local v1295, v1296 = canNpcTakeDroppedFlag(p1294, v.owner, v.index, false, v);

                        if not v1295 then
                            return;
                        end;

                        if p1294 == v.picker then
                            u1292 = p1294;

                            return true;
                        end;

                        if v1296 < u1293 then
                            u1292 = p1294;
                            u1293 = v1296;
                        end;
                    end, true);

                    if u1292 then
                        u1291[u1292] = true;
                        local v1297 = companies[u1292.CompanyOwner][u1292.CompanyIndex];
                        v.held = ((u1292 ~= v.picker or v.line ~= v1297) and 0 or v.held) + p1289;
                        v.picker = u1292;
                        v.line = v1297;
                        sendFlagCaptureProgress(flagState, "_enemyHud", u1292, false, v.held, p1290);

                        if p1290 <= v.held then
                            u219.finishDepartedFlag(v, u1292, false);
                        end;
                    else
                        v.picker = nil;
                        v.held = 0;
                        v.line = nil;
                        sendFlagCaptureProgress(flagState, "_enemyHud");
                    end;
                end;
            else
                u219.finishDepartedFlag(v, nil, true);
            end;
        end;
    end;

    function u219.restoreDepartedFlags(p1298) -- Line: 6470
        -- upvalues: u219 (copy)
        for _, v in pairs(u219.departedFlags) do
            u219.showDepartedFlag(v, p1298);
        end;
    end;

    function u219.retireDepartedFlags(p1299) -- Line: 6473
        -- upvalues: u219 (copy)
        for _, v in pairs(u219.departedFlags) do
            if v.owner.UserId == p1299.UserId then
                u219.finishDepartedFlag(v, nil, v.map ~= workspace:FindFirstChild("game") and true or workspace:GetAttribute("MapLoading"));
            end;
        end;
    end;

    u365 = function(u1300, u1301, p1302, p1303, p1304) -- Line: 6481
        -- upvalues: companies (copy), activeNpcs (copy), collectObjectiveSupport (copy), cancelNpcMove (ref), u363 (copy), u310 (ref), NpcConstants (ref), u938 (ref), getStableFormationCapacity (copy), u17 (ref), RegimentFormation (ref), moveNpcTo (ref), MatchManager (copy), readyPlayers (copy), Server (ref), farLastSent (copy), u219 (copy)
        local v1305 = companies[p1302] and companies[p1302][p1303];

        if v1305 and v1305.classKey == "Cavalry" then
            return;
        end;

        local v1306 = companies[u1300] and companies[u1300][u1301];

        if not (v1306 and (v1306.classKey ~= "Cavalry" and (v1306.rushTimer or 0) <= 0)) then
            return;
        end;

        local flagState = v1306.flagState;

        if not flagState or v1306._overrunScheduled then
            return;
        end;

        local worldPos = flagState.worldPos;
        local v1307 = flagState.holderNpcId and activeNpcs[flagState.holderNpcId];

        if v1307 and v1307.Root then
            worldPos = v1307.Root.Position;
        end;

        local v1308 = collectObjectiveSupport(v1306, p1302, p1303, worldPos);
        local u1309 = {};
        local u1310 = {};

        local function includeCurrentCaptor(p1311) -- Line: 6503
            -- upvalues: activeNpcs (ref), u1310 (copy), u1300 (copy), u1301 (copy), u1309 (copy)
            local v1312 = activeNpcs[p1311];

            if not v1312 or u1310[p1311] then
                return;
            end;

            local v1313;

            if v1312._carriedFlagOwner == u1300 then
                v1313 = v1312._carriedFlagCompIdx == u1301;
            else
                v1313 = false;
            end;

            local v1314;

            if v1312._targetFlagOwner == u1300 and v1312._targetFlagCompIdx == u1301 then
                v1314 = v1312._carriedFlagOwner == nil;
            else
                v1314 = false;
            end;

            if v1313 or v1314 then
                u1310[p1311] = true;
                table.insert(u1309, p1311);
            end;
        end;

        for _, v in ipairs(flagState.captureNpcs or {}) do
            local v1315 = activeNpcs[v];

            if v1315 then
                if not u1310[v] then
                    local v1316;

                    if v1315._carriedFlagOwner == u1300 then
                        v1316 = v1315._carriedFlagCompIdx == u1301;
                    else
                        v1316 = false;
                    end;

                    local v1317;

                    if v1315._targetFlagOwner == u1300 and v1315._targetFlagCompIdx == u1301 then
                        v1317 = v1315._carriedFlagOwner == nil;
                    else
                        v1317 = false;
                    end;

                    if v1316 or v1317 then
                        u1310[v] = true;
                        table.insert(u1309, v);
                    end;
                end;
            end;
        end;

        if flagState.holderNpcId then
            local holderNpcId = flagState.holderNpcId;
            local v1318 = activeNpcs[holderNpcId];

            if v1318 and not u1310[holderNpcId] then
                local v1319;

                if v1318._carriedFlagOwner == u1300 then
                    v1319 = v1318._carriedFlagCompIdx == u1301;
                else
                    v1319 = false;
                end;

                local v1320;

                if v1318._targetFlagOwner == u1300 and v1318._targetFlagCompIdx == u1301 then
                    v1320 = v1318._carriedFlagOwner == nil;
                else
                    v1320 = false;
                end;

                if v1319 or v1320 then
                    u1310[holderNpcId] = true;
                    table.insert(u1309, holderNpcId);
                end;
            end;
        end;

        if flagState.holderNpcId and (u1310[flagState.holderNpcId] and v1305) then
            for _, v in ipairs(v1305.slots or {}) do
                local v1321 = activeNpcs[v];

                if v1321 and v1321._capturedFlagEscortHolderId == flagState.holderNpcId then
                    v1321._capturedFlagEscortHolderId = nil;
                    v1321._capturedFlagEscortSlot = nil;

                    if not (u1310[v] or (v1321._goingForFlag or (v1321._carriedFlagOwner or (v1321.IsFlagBearer or (v1321._friendlyFlagCarrier or v1321._isEnemyFlagCarrier))))) then
                        u1310[v] = true;
                        cancelNpcMove(v1321);
                        v1321.MeleeTarget = nil;
                        v1321._rememberedMeleeTarget = nil;
                        table.insert(u1309, v);
                    end;
                end;
            end;
        end;

        u363(u1300, u1301);
        local v1322 = p1302 and companies[p1302] and companies[p1302][p1303];

        for _, v in ipairs(u1309) do
            local v1323 = activeNpcs[v];

            if v1323 then
                v1323._isEnemyFlagCarrier = false;
                v1323._carriedFlagOwner = nil;
                v1323._carriedFlagCompIdx = nil;
                v1323._goingForFlag = nil;
                v1323._targetFlagOwner = nil;
                v1323._targetFlagCompIdx = nil;

                if v1322 then
                    if v1322.isMelee then
                        u310(v1323, NpcConstants.MELEE_IDLE);
                    else
                        u938(v1323, NpcConstants.WEAPON_IDLE, nil);
                    end;
                end;
            end;
        end;

        if v1322 and (v1322.anchorCF and not v1322.isMelee) then
            local v1324 = getStableFormationCapacity(v1322);
            local v1325 = u17.formationGrid(v1322, v1324);

            for _, v in ipairs(u1309) do
                local v1326 = activeNpcs[v];
                local v1327;

                if v1326 then
                    v1327 = v1326.RegimentSlotIndex;
                else
                    v1327 = v1326;
                end;

                local v1328 = v1326 and RegimentFormation.getCommandTarget(v1322.anchorCF, v1324, v1322.ranks, v1322.files, v1322.classKey, v1326.Role, v1326.IsFlagBearer);

                if v1328 then
                    v1327 = v1328;
                elseif v1327 then
                    v1327 = v1325[v1327];
                end;

                if v1326 and v1327 then
                    v1326.RegimentTarget = v1327.Position;
                    moveNpcTo(v1326, v1327.Position);
                end;
            end;
        end;

        v1306.flagState = {
            isDropped = false,
            isEnemyHeld = false,
            worldPos = nil,
            holderNpcId = nil,
            captureAccum = 0,
            captureBroadcastAccum = 0,
            pickupNpcId = nil,
            capturingPlayer = nil,
            capturingCompIdx = nil,
            reassignCooldown = 0,
            _chaseAccum = 0,
            captureNpcs = {}
        };
        v1306.bearerRespawnGate = true;
        v1306._overrunScheduled = true;
        u17.nextFlagRevision(v1306);
        local _flagDropRevision = v1306._flagDropRevision;
        u1300:SetAttribute("NWB_Company" .. u1301 .. "_RecoveryStatus", "");

        if v1305 and p1302.Team ~= u1300.Team then
            local CompanyCareerService = MatchManager.CompanyCareerService;

            if CompanyCareerService and type(CompanyCareerService.ColoursEvent) == "function" then
                pcall(CompanyCareerService.ColoursEvent, CompanyCareerService, p1302, p1303, v1305, "captured");
            end;
        end;

        if v1322 and not v1322.isMelee then
            v1322.meleeTargetPlayer = nil;
            v1322.meleeTargetCompIdx = nil;
        end;

        for i in pairs(readyPlayers) do
            u17.flagVisual:FireClient(i, "Scored", u1300.UserId, u1301, p1302 and (p1302.UserId or 0) or 0, p1303 or 0, _flagDropRevision);
        end;

        local table_clone_ret = table.clone(v1306.slots or {});

        for _, v in ipairs(table_clone_ret) do
            local u1329 = activeNpcs[v];

            if u1329 then
                cancelNpcMove(u1329);
                u1329.MeleeTarget = nil;
                u1329.WeaponTarget = nil;
                u1329._goingForFlag = nil;
                u1329._targetFlagOwner = nil;
                u1329._targetFlagCompIdx = nil;
                local v1330 = v;

                for i in pairs(readyPlayers) do
                    Server.NpcDespawn.Fire(i, v1330);

                    if farLastSent[i] then
                        farLastSent[i][v1330] = nil;
                    end;
                end;

                if u1329.Pathfinder then
                    pcall(function() -- Line: 6628
                        -- upvalues: u1329 (copy)
                        u1329.Pathfinder:Stop();
                    end);
                    pcall(function() -- Line: 6629
                        -- upvalues: u1329 (copy)
                        u1329.Pathfinder:Destroy();
                    end);
                end;

                if u1329.Model and u1329.Model.Parent then
                    pcall(function() -- Line: 6632
                        -- upvalues: u1329 (copy)
                        u1329.Model:Destroy();
                    end);
                end;

                activeNpcs[v1330] = nil;
            end;
        end;

        table.clear(v1306.slots);
        v1306.respawnQueue = {};
        u219.clearChargeVolley(v1306);
        v1306._chargeLine = nil;
        v1306._chargeVolleySpent = nil;
        v1306.isMelee = false;
        v1306.meleeTargetPlayer = nil;
        v1306.meleeTargetCompIdx = nil;

        if p1302 then
            u219.creditFlagCapture(u1300, u1301, p1302, p1303, v1322, v1308, p1304);
        else
            local v1331, v1332 = u219.topObjectiveLine(u1300, v1306, nil, nil);
            MatchManager.onFlagLost(u1300, u1301, v1331, v1332);
        end;

        if not p1304 and u219.respawnAfterOverrun then
            task.spawn(function() -- Line: 6654
                -- upvalues: u219 (ref), u1300 (copy)
                u219.respawnAfterOverrun(u1300);
            end);
        end;
    end;

    local function v1336(p1333, p1334, p1335) -- Line: 6664
        -- upvalues: u355 (ref)
        u355(p1333, p1334, p1335);
    end;

    u312 = function(u1337, u1338) -- Line: 6669
        -- upvalues: companies (copy), getReinforcementAnchor (copy), NWBConfig (ref), u219 (copy), getNextNeededRole (copy), cancelNpcMove (ref), activeNpcs (copy), CommonFunctions (ref), RaycastParams_new_ret (copy), findReinforcementSpawn (copy), spawnNpc (copy), isLiveFlagCarrierNpc (copy), GameSettings (ref), readyPlayers (copy), Server (ref), u313 (ref), u237 (copy), shouldProtectFlag (copy), findVacantFormationSlot (copy), u17 (ref), RegimentFormation (ref), resolveFormationTarget (ref), moveNpcTo (ref), getYaw (copy), u310 (ref), u938 (ref), syncCompanies (copy), u794 (ref)
        local u1339 = companies[u1337] and companies[u1337][u1338];

        if not u1339 then
            return;
        end;

        if u1339.isBroken then
            return;
        end;

        if u1339.isRespawning then
            return;
        end;

        if u1339._reinforcementAttempt then
            return;
        end;

        if u1339._recoveryReinforcementAttempt then
            return;
        end;

        if u1339._overrunScheduled then
            return;
        end;

        if not u1339.respawnQueue or #u1339.respawnQueue == 0 then
            return;
        end;

        local u1340 = getReinforcementAnchor(u1337, u1338, u1339);

        if not u1340 then
            return;
        end;

        local os_clock_ret = os.clock();
        local v1341 = u1339.classKey == "Cavalry" and 3.25 or (NWBConfig.CompanyStrength.ReinforcementDelaySeconds or 4);
        local v1342 = nil;
        local u1343 = nil;

        for i, v in ipairs(u1339.respawnQueue) do
            local v1344 = tonumber(v.time);

            if not (v1344 and (v1344 == v1344 and (math.abs(v1344) ~= (1 / 0) and os_clock_ret >= v1344))) then
                v.time = os_clock_ret;
                v1344 = os_clock_ret;
            end;

            if v1341 <= os_clock_ret - v1344 then
                u1343 = v;
                v1342 = i;
                break;
            end;
        end;

        if not (v1342 and u1343) then
            return;
        end;

        local u1345, u1346;

        if u1339.classKey == "Artillery" then
            local v1347;
            v1347, u1345 = u219.getArtilleryReinforcementStation(u1337, u1343.artilleryCrewIndex);
            u1346 = v1347;

            if not u1346 then
                return;
            end;
        else
            u1346 = nil;
            u1345 = nil;
        end;

        table.remove(u1339.respawnQueue, v1342);
        local u1348 = getNextNeededRole(u1339, u1343);
        u1339.isRespawning = true;
        local _spawnGeneration = u1339._spawnGeneration;
        local u1349 = {
            flag = u1339.flagState,
            revision = u1339._flagDropRevision
        };
        u1339._reinforcementAttempt = u1349;

        local function isCurrentRespawn() -- Line: 6713
            -- upvalues: companies (ref), u1337 (copy), u1338 (copy), u1339 (copy), _spawnGeneration (copy)
            local v1350;

            if companies[u1337] == nil or (companies[u1337][u1338] ~= u1339 or u1339._spawnGeneration ~= _spawnGeneration) then
                v1350 = false;
            else
                v1350 = not u1339._overrunScheduled;
            end;

            return v1350;
        end;

        local function allowed() -- Line: 6717
            -- upvalues: companies (ref), u1337 (copy), u1338 (copy), u1339 (copy), _spawnGeneration (copy), u1349 (copy), getReinforcementAnchor (ref)
            local v1351;

            if companies[u1337] == nil or (companies[u1337][u1338] ~= u1339 or u1339._spawnGeneration ~= _spawnGeneration) then
                v1351 = false;
            else
                v1351 = not u1339._overrunScheduled;
            end;

            if v1351 then
                if u1339._reinforcementAttempt == u1349 and (u1339.flagState == u1349.flag and u1339._flagDropRevision == u1349.revision) then
                    v1351 = getReinforcementAnchor(u1337, u1338, u1339) ~= nil;
                else
                    v1351 = false;
                end;
            end;

            return v1351;
        end;

        local function finishReinforcement() -- Line: 6722
            -- upvalues: u1339 (copy), u1349 (copy)
            if u1339._reinforcementAttempt == u1349 then
                u1339._reinforcementAttempt = nil;
                u1339.isRespawning = false;
            end;
        end;

        local function deferReinforcement() -- Line: 6728
            -- upvalues: companies (ref), u1337 (copy), u1338 (copy), u1339 (copy), _spawnGeneration (copy), u1343 (ref), u1349 (copy)
            local v1352;

            if companies[u1337] == nil or (companies[u1337][u1338] ~= u1339 or u1339._spawnGeneration ~= _spawnGeneration) then
                v1352 = false;
            else
                v1352 = not u1339._overrunScheduled;
            end;

            if v1352 then
                u1339.respawnQueue = u1339.respawnQueue or {};
                table.insert(u1339.respawnQueue, 1, u1343);
            end;

            if u1339._reinforcementAttempt == u1349 then
                u1339._reinforcementAttempt = nil;
                u1339.isRespawning = false;
            end;
        end;

        local function discardUncommittedReinforcement(u1353) -- Line: 6735
            -- upvalues: cancelNpcMove (ref), activeNpcs (ref)
            if not u1353 then
                return;
            end;

            pcall(cancelNpcMove, u1353);

            if u1353.Pathfinder then
                pcall(function() -- Line: 6739
                    -- upvalues: u1353 (copy)
                    u1353.Pathfinder:Stop();
                end);
                pcall(function() -- Line: 6740
                    -- upvalues: u1353 (copy)
                    u1353.Pathfinder:Destroy();
                end);
            end;

            if u1353.Model then
                pcall(function() -- Line: 6742
                    -- upvalues: u1353 (copy)
                    u1353.Model:Destroy();
                end);
            end;

            if activeNpcs[u1353.ShortId] == u1353 then
                activeNpcs[u1353.ShortId] = nil;
            end;
        end;

        task.spawn(function() -- Line: 6746
            -- upvalues: companies (ref), u1337 (copy), u1338 (copy), u1339 (copy), _spawnGeneration (copy), u1349 (copy), getReinforcementAnchor (ref), u1343 (ref), u1340 (ref), u1346 (ref), u219 (ref), allowed (copy), CommonFunctions (ref), RaycastParams_new_ret (ref), findReinforcementSpawn (ref), spawnNpc (ref), u1348 (copy), discardUncommittedReinforcement (copy), isLiveFlagCarrierNpc (ref), activeNpcs (ref), GameSettings (ref), readyPlayers (ref), Server (ref), u313 (ref), u1345 (ref), u237 (ref), shouldProtectFlag (ref), findVacantFormationSlot (ref), u17 (ref), RegimentFormation (ref), resolveFormationTarget (ref), moveNpcTo (ref), getYaw (ref), u310 (ref), u938 (ref), syncCompanies (ref), u794 (ref)
            local u1354 = nil;
            local u1355 = nil;
            local v1384, v1385 = xpcall(function() -- Line: 6748
                -- upvalues: companies (ref), u1337 (ref), u1338 (ref), u1339 (ref), _spawnGeneration (ref), u1349 (ref), getReinforcementAnchor (ref), u1343 (ref), u1340 (ref), u1346 (ref), u219 (ref), allowed (ref), CommonFunctions (ref), RaycastParams_new_ret (ref), findReinforcementSpawn (ref), spawnNpc (ref), u1348 (ref), u1354 (ref), discardUncommittedReinforcement (ref), isLiveFlagCarrierNpc (ref), activeNpcs (ref), GameSettings (ref), readyPlayers (ref), Server (ref), u313 (ref), u1345 (ref), u237 (ref), shouldProtectFlag (ref), findVacantFormationSlot (ref), u17 (ref), RegimentFormation (ref), resolveFormationTarget (ref), moveNpcTo (ref), u1355 (ref), getYaw (ref), u310 (ref), u938 (ref), syncCompanies (ref), u794 (ref)
                local v1356;

                if companies[u1337] == nil or (companies[u1337][u1338] ~= u1339 or u1339._spawnGeneration ~= _spawnGeneration) then
                    v1356 = false;
                else
                    v1356 = not u1339._overrunScheduled;
                end;

                if v1356 then
                    if u1339._reinforcementAttempt == u1349 and (u1339.flagState == u1349.flag and u1339._flagDropRevision == u1349.revision) then
                        v1356 = getReinforcementAnchor(u1337, u1338, u1339) ~= nil;
                    else
                        v1356 = false;
                    end;
                end;

                if not v1356 then
                    local v1357;

                    if companies[u1337] == nil or (companies[u1337][u1338] ~= u1339 or u1339._spawnGeneration ~= _spawnGeneration) then
                        v1357 = false;
                    else
                        v1357 = not u1339._overrunScheduled;
                    end;

                    if v1357 then
                        u1339.respawnQueue = u1339.respawnQueue or {};
                        table.insert(u1339.respawnQueue, 1, u1343);
                    end;

                    if u1339._reinforcementAttempt == u1349 then
                        u1339._reinforcementAttempt = nil;
                        u1339.isRespawning = false;
                    end;

                    return;
                end;

                u1340 = getReinforcementAnchor(u1337, u1338, u1339);

                if not u1340 then
                    local v1358;

                    if companies[u1337] == nil or (companies[u1337][u1338] ~= u1339 or u1339._spawnGeneration ~= _spawnGeneration) then
                        v1358 = false;
                    else
                        v1358 = not u1339._overrunScheduled;
                    end;

                    if v1358 then
                        u1339.respawnQueue = u1339.respawnQueue or {};
                        table.insert(u1339.respawnQueue, 1, u1343);
                    end;

                    if u1339._reinforcementAttempt == u1349 then
                        u1339._reinforcementAttempt = nil;
                        u1339.isRespawning = false;
                    end;

                    return;
                end;

                local math_random_ret = math.random(-3, 3);
                local Vector3_new_ret = Vector3.new(math_random_ret, 0, math.random(-3, 3));

                if u1346 then
                    u1340 = u1346.Position;
                    local v1359 = math.random(-10, 10) / 10;
                    local v1360 = math.random(5, 15) / 10;
                    Vector3_new_ret = u1346:VectorToWorldSpace((Vector3.new(v1359, 0, v1360)));
                end;

                local v1362, u1363, _ = pcall(function() -- Line: 6759
                    -- upvalues: u1339 (ref), u219 (ref), u1337 (ref), u1338 (ref), u1343 (ref), allowed (ref), u1346 (ref), u1340 (ref), Vector3_new_ret (ref), CommonFunctions (ref), RaycastParams_new_ret (ref), findReinforcementSpawn (ref), spawnNpc (ref), u1348 (ref)
                    if u1339.classKey == "Cavalry" then
                        return u219.spawnReturningRider(u1337, u1338, u1339, u1343, allowed);
                    end;

                    local v1361 = u1346 and CommonFunctions.Physics.snapToGround(u1340 + Vector3_new_ret, RaycastParams_new_ret.FilterDescendantsInstances) + Vector3.new(0, 3, 0) or findReinforcementSpawn(u1340, u1339, u1337, u1343.companyCareerSlot);

                    if v1361 then
                        return spawnNpc(CFrame.new(v1361), true, u1337, u1338, u1348, u1339.classKey, nil, u1343.companyCareerSlot);
                    end;

                    return nil;
                end);

                if not v1362 then
                    warn("[Reinforcement] NPC spawn failed: " .. tostring(u1363));
                    u1363 = nil;
                end;

                u1354 = u1363;
                local v1364;

                if companies[u1337] == nil or (companies[u1337][u1338] ~= u1339 or u1339._spawnGeneration ~= _spawnGeneration) then
                    v1364 = false;
                else
                    v1364 = not u1339._overrunScheduled;
                end;

                if not v1364 then
                    discardUncommittedReinforcement(u1363);

                    if u1339._reinforcementAttempt == u1349 then
                        u1339._reinforcementAttempt = nil;
                        u1339.isRespawning = false;
                    end;

                    return;
                end;

                local v1365;

                if companies[u1337] == nil or (companies[u1337][u1338] ~= u1339 or u1339._spawnGeneration ~= _spawnGeneration) then
                    v1365 = false;
                else
                    v1365 = not u1339._overrunScheduled;
                end;

                if v1365 then
                    if u1339._reinforcementAttempt == u1349 and (u1339.flagState == u1349.flag and u1339._flagDropRevision == u1349.revision) then
                        v1365 = getReinforcementAnchor(u1337, u1338, u1339) ~= nil;
                    else
                        v1365 = false;
                    end;
                end;

                if not v1365 then
                    discardUncommittedReinforcement(u1363);
                    local v1366;

                    if companies[u1337] == nil or (companies[u1337][u1338] ~= u1339 or u1339._spawnGeneration ~= _spawnGeneration) then
                        v1366 = false;
                    else
                        v1366 = not u1339._overrunScheduled;
                    end;

                    if v1366 then
                        u1339.respawnQueue = u1339.respawnQueue or {};
                        table.insert(u1339.respawnQueue, 1, u1343);
                    end;

                    if u1339._reinforcementAttempt == u1349 then
                        u1339._reinforcementAttempt = nil;
                        u1339.isRespawning = false;
                    end;

                    return;
                end;

                if not u1363 then
                    u1343.time = os.clock();
                    u1339.respawnQueue = u1339.respawnQueue or {};
                    table.insert(u1339.respawnQueue, u1343);

                    if u1339._reinforcementAttempt == u1349 then
                        u1339._reinforcementAttempt = nil;
                        u1339.isRespawning = false;
                    end;

                    return;
                end;

                if not isLiveFlagCarrierNpc(u1363, u1337.Team and u1337.Team.Name) then
                    discardUncommittedReinforcement(u1363);
                    local v1367;

                    if companies[u1337] == nil or (companies[u1337][u1338] ~= u1339 or u1339._spawnGeneration ~= _spawnGeneration) then
                        v1367 = false;
                    else
                        v1367 = not u1339._overrunScheduled;
                    end;

                    if v1367 then
                        u1339.respawnQueue = u1339.respawnQueue or {};
                        table.insert(u1339.respawnQueue, 1, u1343);
                    end;

                    if u1339._reinforcementAttempt == u1349 then
                        u1339._reinforcementAttempt = nil;
                        u1339.isRespawning = false;
                    end;

                    return;
                end;

                if u1363 then
                    local v1368 = u1339;
                    u1363._pendingCompanySpawn = true;

                    for i = #v1368.slots, 1, -1 do
                        local v1369;

                        if activeNpcs[v1368.slots[i]] then
                            v1369 = i;
                        else
                            table.remove(v1368.slots, i);
                            v1369 = i;
                        end;
                    end;

                    if GameSettings.CompanyBotLimit(v1368) <= #v1368.slots then
                        for i in pairs(readyPlayers) do
                            Server.NpcDespawn.Fire(i, u1363.ShortId);
                        end;

                        if u1363.Pathfinder then
                            pcall(function() -- Line: 6812
                                -- upvalues: u1363 (ref)
                                u1363.Pathfinder:Destroy();
                            end);
                        end;

                        if u1363.Model and u1363.Model.Parent then
                            pcall(function() -- Line: 6813
                                -- upvalues: u1363 (ref)
                                u1363.Model:Destroy();
                            end);
                        end;

                        activeNpcs[u1363.ShortId] = nil;

                        if u1339._reinforcementAttempt == u1349 then
                            u1339._reinforcementAttempt = nil;
                            u1339.isRespawning = false;
                        end;

                        return;
                    end;

                    local v1370;

                    if #v1368.slots == 0 then
                        v1370 = not GameSettings.IsFlaglessClass(v1368.classKey);
                    else
                        v1370 = false;
                    end;

                    u1363.IsRegiment = true;
                    u1363.CompanyOwner = u1337;
                    u1363.HasBullet = u1343.hasBullet == nil and true or u1343.hasBullet == true;
                    u1363.RegimentFacing = v1368.anchorCF and (v1368.anchorCF.LookVector or Vector3.new(0, 0, -1)) or Vector3.new(0, 0, -1);
                    u1363.CompanyIndex = u1338;
                    u1363.Morale = u1343.morale or 100;
                    u313(u1363);

                    if v1368.classKey == "Artillery" then
                        local success, result = pcall(u219.registerArtilleryReinforcement, u1337, u1363, u1345);
                        local v1371;

                        if companies[u1337] == nil or (companies[u1337][u1338] ~= u1339 or u1339._spawnGeneration ~= _spawnGeneration) then
                            v1371 = false;
                        else
                            v1371 = not u1339._overrunScheduled;
                        end;

                        if not v1371 then
                            discardUncommittedReinforcement(u1363);

                            if u1339._reinforcementAttempt == u1349 then
                                u1339._reinforcementAttempt = nil;
                                u1339.isRespawning = false;
                            end;

                            return;
                        end;

                        if not (success and result) then
                            discardUncommittedReinforcement(u1363);
                            u1343.time = os.clock();
                            table.insert(v1368.respawnQueue, u1343);

                            if u1339._reinforcementAttempt == u1349 then
                                u1339._reinforcementAttempt = nil;
                                u1339.isRespawning = false;
                            end;

                            return;
                        end;
                    end;

                    if v1370 and not GameSettings.IsFlaglessClass(u1339.classKey) then
                        u1363.IsFlagBearer = true;
                        u1363.BearerMode = v1368.savedBearerMode or u237.BEARER_MODE_CENTER;
                        u1363.IsPacing = v1368.savedBearerPacing or false;
                        u1363.PaceDirection = 1;
                        u1363.WeaponState = u237.WEAPON_IDLE;
                        u1363.WeaponTimer = 0;
                        u1363.WeaponTarget = nil;
                        u1363.AimAlign.Enabled = false;
                    elseif v1368.isMelee then
                        u1363.RegimentSlotIndex = u1343.regimentSlotIndex;
                        local v1372 = u1343.meleeFormationIndex or (v1368._meleeFormationCapacity or 0) + 1;
                        u1363._meleeFormationIndex = v1372;
                        v1368._meleeFormationCapacity = math.max(v1368._meleeFormationCapacity or 0, v1372);
                        u1363.MeleeState = u237.MELEE_IDLE;
                        u1363.MeleeTimer = 0;
                        u1363.MeleeTarget = nil;
                    end;

                    table.insert(v1368.slots, u1363.ShortId);

                    if not (u1343.role ~= "flag_guard" and not (u1343.role and u1343.role:find("flag")) or GameSettings.IsFlaglessClass(v1368.classKey)) then
                        u1363.IsFlagGuard = true;
                    end;

                    if not (v1370 or (v1368.isMelee or u1363.IsFlagGuard and shouldProtectFlag(v1368)) or (not v1368.anchorCF or v1368.classKey == "Artillery")) then
                        u1363.RegimentSlotIndex = nil;
                        local v1373, v1374 = findVacantFormationSlot(v1368, u1343.regimentSlotIndex);
                        local v1375 = u17.formationGrid(v1368, v1374);
                        local v1376 = RegimentFormation.getCommandTarget(v1368.anchorCF, v1374, v1368.ranks, v1368.files, v1368.classKey, u1363.Role, u1363.IsFlagBearer) or v1375[v1373];

                        if v1376 then
                            u1363.RegimentSlotIndex = v1373;
                            u1363.OrderToken = v1368.lastOrderToken;
                            u1363.RegimentFacing = v1376.LookVector;
                            u1363.MoveRetries = 0;
                            local v1377 = resolveFormationTarget(u1363, v1376.Position, v1368.anchorCF.LookVector);

                            if v1377 then
                                u1363._formationDesiredTarget = v1376.Position;
                                u1363.RegimentTarget = v1377;
                                moveNpcTo(u1363, v1377);
                            else
                                u1363.RegimentTarget = u1363.Root.Position;
                                u1363._formationDesiredTarget = nil;
                                u1363._formationRejectedDesired = v1376.Position;
                                u1363._formationResolveRetryAt = os.clock() + 1;
                            end;
                        end;
                    end;

                    local v1378;

                    if companies[u1337] == nil or (companies[u1337][u1338] ~= u1339 or u1339._spawnGeneration ~= _spawnGeneration) then
                        v1378 = false;
                    else
                        v1378 = not u1339._overrunScheduled;
                    end;

                    if v1378 then
                        if u1339._reinforcementAttempt == u1349 and (u1339.flagState == u1349.flag and u1339._flagDropRevision == u1349.revision) then
                            v1378 = getReinforcementAnchor(u1337, u1338, u1339) ~= nil;
                        else
                            v1378 = false;
                        end;
                    end;

                    if not v1378 then
                        for i = #v1368.slots, 1, -1 do
                            if v1368.slots[i] == u1363.ShortId then
                                table.remove(v1368.slots, i);
                                break;
                            end;

                            local _ = i;
                        end;

                        discardUncommittedReinforcement(u1363);
                        local v1379;

                        if companies[u1337] == nil or (companies[u1337][u1338] ~= u1339 or u1339._spawnGeneration ~= _spawnGeneration) then
                            v1379 = false;
                        else
                            v1379 = not u1339._overrunScheduled;
                        end;

                        if v1379 then
                            u1339.respawnQueue = u1339.respawnQueue or {};
                            table.insert(u1339.respawnQueue, 1, u1343);
                        end;

                        if u1339._reinforcementAttempt == u1349 then
                            u1339._reinforcementAttempt = nil;
                            u1339.isRespawning = false;
                        end;

                        return;
                    end;

                    u219.commitReturningRider(u1337, u1338, u1363, u1343);

                    if v1368.classKey == "Cavalry" then
                        v1368._emptyRally = nil;
                        v1368._rallyMap = nil;
                    end;

                    u1363._pendingCompanySpawn = nil;
                    u1355 = true;
                    u1354 = nil;
                    u17.sendReadySpawn(readyPlayers, {
                        Type = "Single",
                        id = u1363.ShortId,
                        pos = u1363.Root.CFrame.Position,
                        yaw = getYaw(u1363.Root.CFrame),
                        teamName = u1363.TeamName,
                        isBearer = v1370,
                        companyIndex = u1363.CompanyIndex,
                        ownerUserId = u1337.UserId,
                        role = u1363.Role or "ranker",
                        classKey = u1363.ClassKey or (v1368.classKey or "line_infantry"),
                        nationKey = u1363.NationKey or (v1368.nationKey or ""),
                        regimentKey = u1363.RegimentKey or (v1368.regimentKey or ""),
                        regimentName = u1363.RegimentName or (v1368.regimentName or "")
                    });

                    if v1368.isMelee and not v1370 then
                        if v1368.classKey == "Skirmisher" then
                            u1363._skirmRejoinToken = v1368.lastOrderToken or false;
                        end;

                        if v1368.classKey == "line_infantry" and not u1363.IsFlagGuard then
                            local v1380 = u1363.ShortId * 2.39996323;
                            local v1381 = {
                                at = os.clock(),
                                token = v1368.lastOrderToken
                            };
                            local v1382 = math.cos(v1380) * 4;
                            local v1383 = math.sin(v1380) * 4;
                            v1381.offset = Vector3.new(v1382, 0, v1383);
                            u1363._rallyArrival = v1381;
                        end;

                        u1363.MeleeTarget = nil;
                        u310(u1363, u237.MELEE_IDLE);
                    elseif not v1370 then
                        u938(u1363, not u1363.HasBullet and u237.WEAPON_RELOAD_IDLE or u237.WEAPON_IDLE, nil);
                    end;

                    syncCompanies(u1337);
                    u794(u1337, u1338);
                end;
            end, debug.traceback);

            if not v1384 then
                warn("[Reinforcement] " .. tostring(v1385));

                if u1339._reinforcementAttempt == u1349 and u1354 then
                    local table_find_ret = table.find(u1339.slots, u1354.ShortId);

                    if table_find_ret then
                        table.remove(u1339.slots, table_find_ret);
                    end;

                    pcall(discardUncommittedReinforcement, u1354);
                end;

                if u1339._reinforcementAttempt == u1349 and not u1355 then
                    local v1386;

                    if companies[u1337] == nil or (companies[u1337][u1338] ~= u1339 or u1339._spawnGeneration ~= _spawnGeneration) then
                        v1386 = false;
                    else
                        v1386 = not u1339._overrunScheduled;
                    end;

                    if v1386 then
                        u1343.time = os.clock();
                        u1339.respawnQueue = u1339.respawnQueue or {};

                        if not table.find(u1339.respawnQueue, u1343) then
                            table.insert(u1339.respawnQueue, u1343);
                        end;
                    end;
                end;
            end;

            if u1339._reinforcementAttempt == u1349 then
                u1339._reinforcementAttempt = nil;
                u1339.isRespawning = false;
            end;
        end);
    end;

    local function weaponReach(p1387, p1388) -- Line: 6977
        -- upvalues: OfficerWeapons (ref), GameSettings (ref)
        return OfficerWeapons.Range(p1388, GameSettings.COMBAT_RANGE);
    end;

    local function isValidRangedTarget(p1389, p1390, p1391, p1392, p1393) -- Line: 6981
        -- upvalues: activeNpcs (copy), companies (copy), RegimentFormation (ref), serverFocusFire (copy)
        if not (p1390 and (p1390.ShortId and activeNpcs[p1390.ShortId] == p1390)) then
            return false;
        end;

        if p1390._pendingCompanySpawn or p1390._dying then
            return false;
        end;

        if not (p1389.Root and (p1390.Root and (p1390.Model and p1390.Model.Parent))) then
            return false;
        end;

        if p1390.Health <= 0 or p1390.TeamName == p1389.TeamName then
            return false;
        end;

        local CompanyOwner = p1389.CompanyOwner;
        local CompanyIndex = p1389.CompanyIndex;
        local v1394 = CompanyOwner and companies[CompanyOwner] and companies[CompanyOwner][CompanyIndex];

        if v1394 and RegimentFormation.isSquareLayout(v1394.ranks, v1394.files, v1394.classKey) then
            local v1395 = ((p1393 or p1390.Root.Position) - (p1392 or p1389.Root.Position)) * Vector3.new(1, 0, 1);

            if v1395.Magnitude < 0.05 or (p1389.RegimentFacing or p1389.Root.CFrame.LookVector):Dot(v1395.Unit) < 0.7 then
                return false;
            end;
        end;

        if v1394 and (serverFocusFire and (serverFocusFire[CompanyOwner] and serverFocusFire[CompanyOwner][CompanyIndex])) then
            if v1394.focusFireDebugTargetIndex then
                if p1390._isRDebugCompany ~= true or (p1390.CompanyOwner ~= nil or p1390.CompanyIndex ~= v1394.focusFireDebugTargetIndex) then
                    return false;
                end;
            elseif v1394.focusFireTargetPlayer and (v1394.focusFireTargetCompIdx and (p1390.CompanyOwner ~= v1394.focusFireTargetPlayer or p1390.CompanyIndex ~= v1394.focusFireTargetCompIdx)) then
                return false;
            end;
        end;

        return ((p1393 or p1390.Root.Position) - (p1392 or p1389.Root.Position)).Magnitude <= p1391;
    end;

    local function scoreRangedTarget(p1396, p1397, p1398, p1399, p1400, p1401) -- Line: 7006
        -- upvalues: NWBConfig (ref), NWBCombatRules (ref), companies (copy), u237 (copy), u243 (copy)
        local TacticalAI = NWBConfig.TacticalAI;
        local v1402 = p1400 or p1398.Root.Position;
        local v1403 = v1402 - p1399;
        local CompanyOwner = p1398.CompanyOwner;
        local CompanyIndex = p1398.CompanyIndex;
        local Magnitude = v1403.Magnitude;
        local v1404 = -Magnitude * TacticalAI.DistanceWeight;

        if p1398._isEnemyFlagCarrier then
            v1404 = v1404 + TacticalAI.FlagCarrierPriority;
        end;

        if p1398.IsFlagBearer then
            v1404 = v1404 + (TacticalAI.BearerPriority + NWBCombatRules.bearerPriorityBonus(TacticalAI, Magnitude));
        end;

        local v1405;

        if p1397 then
            v1405 = p1397._flagAnchor;
        else
            v1405 = p1397;
        end;

        if v1405 and (p1398.Root and (v1402 - v1405).Magnitude <= NWBConfig.FlagGuard.ThreatRadius) then
            v1404 = v1404 + TacticalAI.FlagThreatPriority;
        end;

        if p1397 and (CompanyOwner == p1397._preferredEnemyPlayer and CompanyIndex == p1397._preferredEnemyCompIdx) then
            v1404 = v1404 + TacticalAI.PreferredCompanyBonus;
        end;

        if p1401 and Magnitude > 0.01 then
            local v1406 = v1403 * Vector3.new(1, 0, 1);

            if v1406.Magnitude > 0.01 then
                if p1401:Dot(v1406.Unit) >= 0 then
                    v1404 = v1404 + TacticalAI.FrontArcBonus;
                else
                    v1404 = v1404 - TacticalAI.RearArcPenalty;
                end;
            end;
        end;

        local v1407 = v1404 + (1 - math.clamp((p1398.Health or 100) / 100, 0, 1)) * TacticalAI.WoundedPriority + math.clamp((p1398.Suppression or 0) / NWBConfig.Suppression.Maximum, 0, 1) * TacticalAI.SuppressedTargetPriority;

        if CompanyOwner then
            CompanyOwner = companies[CompanyOwner];
        end;

        if CompanyOwner then
            CompanyOwner = CompanyOwner[CompanyIndex];
        end;

        if CompanyOwner then
            CompanyOwner = CompanyOwner._lineCenter;
        end;

        local v1408;

        if CompanyOwner then
            if p1396.Role == u237.ROLE_RANKER then
                v1408 = not p1398.IsFlagBearer and (v1402 - CompanyOwner).Magnitude < 16;
            else
                v1408 = false;
            end;
        else
            v1408 = CompanyOwner;
        end;

        if v1408 then
            v1407 = v1407 + 27;
        end;

        return v1407 - (u243[p1398.ShortId] or 0) * TacticalAI.TargetSaturationPenalty * (v1408 and 0.65 or 1) + math.random() * TacticalAI.DecisionNoise;
    end;

    local function chooseRangedTarget(p1409, p1410, p1411, p1412, p1413) -- Line: 7053
        -- upvalues: activeNpcs (copy), RegimentFormation (ref), isValidRangedTarget (copy), scoreRangedTarget (copy), hasLineOfSight (copy), NWBConfig (ref), u243 (copy)
        local os_clock_ret = os.clock();
        local Position = p1409.Root.Position;
        local v1414 = p1409._blockedRangedTargets or {};
        p1409._blockedRangedTargets = v1414;

        for i, v in pairs(v1414) do
            if not activeNpcs[i] or (Position - v.shooterPosition).Magnitude > 4 then
                v1414[i] = nil;
            end;
        end;

        local _shortList = p1409._shortList;
        local _shortScores = p1409._shortScores;

        if not _shortList then
            _shortList = table.create(5);
            _shortScores = table.create(5);
            p1409._shortList = _shortList;
            p1409._shortScores = _shortScores;
        end;

        local v1415 = 0;
        local v1416 = 0;
        local v1417 = nil;
        local v1418 = (1 / 0);
        local v1419 = p1410 and p1410.anchorCF and p1410.anchorCF.LookVector;
        local v1420;

        if p1413 then
            if p1410 then
                v1420 = RegimentFormation.isSquareLayout(p1410.ranks, p1410.files, p1410.classKey);
            else
                v1420 = p1410;
            end;
        else
            v1420 = p1413;
        end;

        if v1420 then
            v1420 = p1409.RegimentFacing or p1409.Root.CFrame.LookVector;
        end;

        for i, v in ipairs(p1411) do
            local v1421, v1422, v1423;
            local v1421, v1422, v1418, v1423, v1417;
            local v1424 = 0;

            while true do
                if v1424 == 0 then
                    v1424 = -1;
                    v1421 = v.ShortId;

                    if p1413 then
                        v1424 = 1;
                        continue;
                    end;

                    v1423 = v.Root and v.Root.Position;

                    if isValidRangedTarget(p1409, v, p1412, Position, v1423) then
                        v1422 = v1414[v1421];

                        if not v1422 then
                            v1424 = 3;
                            continue;
                        end;

                        if (v1423 - v1422.targetPosition).Magnitude > 4 then
                            v1414[v1421] = nil;
                            v1424 = 3;
                            continue;
                        end;

                        if v1422.expires <= os_clock_ret and v1422.expires < v1418 then
                            v1418 = v1422.expires;
                            v1417 = v;
                        end;
                    end;

                    v1424 = 7;
                    continue;
                elseif v1424 == 1 then
                    v1424 = -1;

                    if v1421 and (activeNpcs[v1421] == v and (v.Health > 0 and (v.Model and v.Model.Parent))) then
                        v1424 = 2;
                        continue;
                    end;

                    v1424 = 7;
                    continue;
                elseif v1424 == 2 then
                    v1424 = -1;
                    v1423 = p1413[i];

                    if v1420 then
                        v1424 = 6;
                        continue;
                    end;

                    v1422 = v1414[v1421];

                    if v1422 then
                        v1424 = 4;
                        continue;
                    end;

                    v1424 = 3;
                    continue;
                elseif v1424 == 3 then
                    v1424 = -1;
                    v1416 = v1416 + 1;
                    local v1425 = scoreRangedTarget(p1409, p1410, v, Position, v1423, v1419);

                    if v1415 ~= 5 or v1425 > _shortScores[5] then
                        local v1426;

                        if v1415 < 5 then
                            v1426 = v1415 + 1;
                        else
                            v1426 = v1415;
                        end;

                        v1415 = v1426;

                        while v1426 > 1 and _shortScores[v1426 - 1] < v1425 do
                            local v1427 = _shortScores[v1426 - 1];
                            _shortList[v1426] = _shortList[v1426 - 1];
                            _shortScores[v1426] = v1427;
                            v1426 = v1426 - 1;
                        end;

                        _shortList[v1426] = v;
                        _shortScores[v1426] = v1425;
                    end;

                    v1424 = 5;
                    continue;
                elseif v1424 == 4 then
                    v1424 = -1;

                    if (v1423 - v1422.targetPosition).Magnitude > 4 then
                        v1414[v1421] = nil;
                        v1424 = 3;
                        continue;
                    end;

                    if v1422.expires <= os_clock_ret and v1422.expires < v1418 then
                        v1418 = v1422.expires;
                        v1417 = v;
                    end;

                    v1424 = 5;
                    continue;
                elseif v1424 == 5 then
                    v1424 = -1;
                    v1424 = 7;
                    continue;
                elseif v1424 == 6 then
                    v1424 = -1;
                    local v1428 = (v1423 - Position) * Vector3.new(1, 0, 1);

                    if v1428.Magnitude >= 0.05 and v1420:Dot(v1428.Unit) >= 0.7 then
                        v1422 = v1414[v1421];

                        if not v1422 then
                            v1424 = 3;
                            continue;
                        end;

                        if (v1423 - v1422.targetPosition).Magnitude > 4 then
                            v1414[v1421] = nil;
                            v1424 = 3;
                            continue;
                        end;

                        if v1422.expires <= os_clock_ret and v1422.expires < v1418 then
                            v1418 = v1422.expires;
                            v1417 = v;
                        end;
                    end;

                    v1424 = 7;
                    continue;
                elseif v1424 == 7 then
                    v1424 = -1;
                    break;
                else
                    break;
                end;
            end;
        end;

        if v1417 then
            v1415 = math.min(5, v1415 + 1);
            _shortList[v1415] = v1417;
            _shortScores[v1415] = scoreRangedTarget(p1409, p1410, v1417, Position, nil, v1419);
        end;

        local v1429 = (-1 / 0);
        local v1430 = nil;

        for i = 1, v1415 do
            if hasLineOfSight(p1409, _shortList[i], true) then
                v1430 = _shortList[i];
                v1429 = _shortScores[i] + NWBConfig.TacticalAI.LineOfSightBonus;
                break;
            end;

            local v1431 = _shortList[i];
            v1414[v1431.ShortId] = {
                expires = os_clock_ret + 0.6,
                shooterPosition = p1409.Root.Position,
                targetPosition = v1431.Root.Position
            };
            local _ = i;
        end;

        if v1430 or v1416 <= (v1417 and 4 or 5) then
            table.clear(v1414);
        end;

        table.clear(_shortList);
        local _rememberedWeaponTarget = p1409._rememberedWeaponTarget;
        local v1432;

        if (p1409._weaponTargetMemoryUntil or 0) > os.clock() then
            v1432 = isValidRangedTarget(p1409, _rememberedWeaponTarget, p1412) and hasLineOfSight(p1409, _rememberedWeaponTarget, true);
        else
            v1432 = false;
        end;

        if v1432 then
            local v1433 = scoreRangedTarget(p1409, p1410, _rememberedWeaponTarget, p1409.Root.Position, nil, v1419) + NWBConfig.TacticalAI.LineOfSightBonus;

            if v1430 then
                if v1429 >= v1433 + NWBConfig.TacticalAI.TargetSwitchMargin then
                    _rememberedWeaponTarget = v1430;
                end;
            end;
        else
            _rememberedWeaponTarget = v1430;
        end;

        if not _rememberedWeaponTarget then
            p1409._rememberedWeaponTarget = nil;
            p1409._weaponTargetMemoryUntil = nil;

            return _rememberedWeaponTarget;
        end;

        p1409._rememberedWeaponTarget = _rememberedWeaponTarget;
        p1409._weaponTargetMemoryUntil = os.clock() + NWBConfig.TacticalAI.TargetMemorySeconds;
        u243[_rememberedWeaponTarget.ShortId] = (u243[_rememberedWeaponTarget.ShortId] or 0) + 1;

        return _rememberedWeaponTarget;
    end;

    local function isEligibleVolleyShooter(p1434, p1435, p1436, p1437, p1438) -- Line: 7155
        -- upvalues: activeNpcs (copy), shouldProtectFlag (copy), canShootForCompany (copy), isValidRangedTarget (copy), OfficerWeapons (ref), GameSettings (ref)
        if not (p1434 and (activeNpcs[p1434.ShortId] == p1434 and (p1434.Health > 0 and (p1434.Root and (p1434.Model and (p1434.Model.Parent and not (p1434.IsFlagBearer or (p1434._goingForFlag or (p1434._isEnemyFlagCarrier or (p1434._friendlyFlagCarrier or p1434.IsFlagGuard and shouldProtectFlag(p1437)))))))))) and (not p1437.isMelee and (p1438 or canShootForCompany(p1435, p1436)))) then
            return false;
        end;

        local v1439 = p1434.MoraleState or "STEADY";

        if v1439 == "PINNED" or v1439 == "ROUTING" then
            return false;
        end;

        local WeaponTarget = p1434.WeaponTarget;
        local v1440 = WeaponTarget and WeaponTarget.Root and isValidRangedTarget(p1434, WeaponTarget, OfficerWeapons.Range(p1434.Role, GameSettings.COMBAT_RANGE));

        return v1440;
    end;

    local function collectReady(p1441, p1442, p1443, p1444, p1445, p1446) -- Line: 7181
        -- upvalues: canShootForCompany (copy), activeNpcs (copy), isEligibleVolleyShooter (copy), u237 (copy), NWBConfig (ref), hasLineOfSight (copy)
        local v1447 = 0;
        local v1448 = 0;
        local table_create_ret = table.create(#p1443.slots);

        if not canShootForCompany(p1441, p1442) then
            return 0, table_create_ret;
        end;

        local v1449 = false;
        local v1450 = true;

        for i, v in ipairs(p1443.slots) do
            local v1451 = activeNpcs[v];

            if isEligibleVolleyShooter(v1451, p1441, p1442, p1443, true) then
                v1447 = v1447 + 1;

                if v1451.HasBullet == true and (v1451.WeaponState == u237.WEAPON_AIM_IDLE and v1451.WeaponTimer <= 0) then
                    v1448 = v1448 + 1;
                    table_create_ret[v1448] = i;
                    v1449 = v1451 == p1444 and true or v1449;

                    if v1451.CompanyOwner ~= p1441 then
                        v1450 = false;
                    end;
                end;
            end;
        end;

        local v1452 = p1445 and (p1445.MinimumReadyFraction or 0.6) or 1;
        local v1453 = v1449 and v1450;

        if v1453 then
            local v1454;

            if p1445 then
                v1454 = p1443._rippleFirstReadyAt;
            else
                v1454 = p1443._volleyFirstReadyAt;
            end;

            local v1455;

            if p1445 then
                v1455 = p1445.MaximumHoldSeconds or 0.8;
            else
                v1455 = NWBConfig.FireModes.Volley.MaximumHoldSeconds or 1.25;
            end;

            local v1456 = p1445 and 0 or 1 / NWBConfig.Performance.CombatUpdateHz;

            if v1456 < v1455 then
                v1453 = not v1454 or (p1446 or os.clock()) - v1454 < v1455 - v1456;
            else
                v1453 = false;
            end;
        end;

        if v1453 and v1448 / v1447 < v1452 then
            for i = 1, v1448 do
                local v1457 = activeNpcs[p1443.slots[table_create_ret[i]]];

                if (v1457.WeaponTarget.Root.Position - v1457.Root.Position).Magnitude <= 6 then
                    v1453 = false;
                    break;
                end;

                local _ = i;
            end;

            if v1453 then
                return v1447, nil;
            end;
        end;

        local v1458 = 0;

        for i = 1, v1448 do
            local v1459 = table_create_ret[i];
            local v1460 = activeNpcs[p1443.slots[v1459]];
            local WeaponTarget = v1460.WeaponTarget;
            local v1461;

            if hasLineOfSight(v1460, WeaponTarget, true) then
                v1458 = v1458 + 1;
                local v1462;

                if p1445 then
                    v1462 = {
                        npc = v1460,
                        order = tonumber(v1460.RegimentSlotIndex) or v1459
                    };
                else
                    v1462 = {
                        npc = v1460,
                        position = WeaponTarget.Root.Position
                    };
                end;

                table_create_ret[v1458] = v1462;
                v1461 = i;
            elseif v1453 and (i < v1448 and (v1458 + v1448 - i) / v1447 < v1452) then
                v1461 = i;

                for i2 = i + 1, v1448 do
                    local v1463 = activeNpcs[p1443.slots[table_create_ret[i2]]];

                    if (v1463.WeaponTarget.Root.Position - v1463.Root.Position).Magnitude <= 6 then
                        v1453 = false;
                        break;
                    end;

                    local _ = i2;
                end;

                if v1453 then
                    return v1447, nil;
                end;
            else
                v1461 = i;
            end;
        end;

        for i = v1458 + 1, v1448 do
            table_create_ret[i] = nil;
            local _ = i;
        end;

        return v1447, table_create_ret;
    end;

    local u1464 = {};

    local function reverseSlot(p1465, p1466) -- Line: 7246
        if p1465.order == p1466.order then
            return p1465.npc.ShortId > p1466.npc.ShortId;
        end;

        return p1465.order > p1466.order;
    end;

    function u219.stageLineShot(p1467, p1468, p1469, p1470) -- Line: 7251
        -- upvalues: u1464 (copy), u495 (ref)
        local _lineSalvo = p1469._lineSalvo;

        if not _lineSalvo then
            _lineSalvo = {
                spent = 0,
                owner = p1467,
                index = p1468,
                company = p1469,
                mode = p1469.fireMode
            };
            p1469._lineSalvo = _lineSalvo;
            u1464[_lineSalvo] = true;
        end;

        local npc = p1470.npc;

        if npc._lineSalvo == _lineSalvo then
            return;
        end;

        npc._lineSalvo = _lineSalvo;
        local WeaponTarget = npc.WeaponTarget;
        local os_clock_ret = os.clock();
        p1470.target = WeaponTarget;
        p1470.aimedAt = os_clock_ret;
        p1470.order = tonumber(npc.RegimentSlotIndex) or u495(npc, p1469);
        _lineSalvo[#_lineSalvo + 1] = p1470;
        _lineSalvo.dirty = true;
    end;

    function u219.stepLineSalvos() -- Line: 7265
        -- upvalues: u1464 (copy), MatchManager (copy), companies (copy), canShootForCompany (copy), reverseSlot (copy), activeNpcs (copy), shouldProtectFlag (copy), NWBConfig (ref), u237 (copy), isValidRangedTarget (copy), GameSettings (ref), weaponReach (copy), u938 (ref)
        if not next(u1464) then
            return;
        end;

        local os_clock_ret = os.clock();
        local v1471 = MatchManager.isBattleActive();

        for i in pairs(u1464) do
            local company = i.company;
            local owner = i.owner;
            local index = i.index;
            local v1472;

            if v1471 then
                if company._lineSalvo == i then
                    v1472 = companies[owner];

                    if v1472 then
                        if companies[owner][index] == company and company.fireMode == i.mode then
                            v1472 = not (company.isMelee or company._chargeVolley) and canShootForCompany(owner, index);
                        else
                            v1472 = false;
                        end;
                    end;
                else
                    v1472 = false;
                end;
            else
                v1472 = v1471;
            end;

            i.start = i.start or os_clock_ret;
            local v1473 = math.floor((os_clock_ret - i.start) * 100 + 1e-6) + 1;
            local v1474;

            if i.dirty and v1472 then
                table.sort(i, reverseSlot);
                i.dirty = nil;
                v1474 = i;
            else
                v1474 = i;
            end;

            while #v1474 > 0 and (not v1472 or v1474.spent < v1473) do
                local table_remove_ret = table.remove(v1474);
                local npc = table_remove_ret.npc;

                if npc._lineSalvo == v1474 then
                    npc._lineSalvo = nil;
                    local MoraleState = npc.MoraleState;

                    if v1472 and (activeNpcs[npc.ShortId] == npc and (npc.CompanyOwner == owner and (npc.CompanyIndex == index and (npc.Health > 0 and (not npc._dying and (npc.Root and (npc.Root.Parent and (npc.Model and (npc.Model.Parent and not (npc._pendingCompanySpawn or npc._downUntil and npc._downUntil > os_clock_ret)))))))))) and not (npc.IsFlagBearer or (npc._goingForFlag or (npc._isEnemyFlagCarrier or (npc._friendlyFlagCarrier or npc.IsFlagGuard and shouldProtectFlag(company)))) or (not npc.IsFlagGuard or v1474.mode ~= NWBConfig.FireModes.Free.Id) and (MoraleState == "PINNED" or MoraleState == "ROUTING")) and (npc.HasBullet and (npc.WeaponState == u237.WEAPON_AIM_IDLE and npc.WeaponTimer <= 0)) then
                        local position = table_remove_ret.position;
                        local target = table_remove_ret.target;
                        local v1475 = os_clock_ret - table_remove_ret.aimedAt;
                        local v1476;

                        if target and (target == npc.WeaponTarget and (target.ClassKey ~= "Cavalry" and (v1475 >= 0 and (v1475 <= 0.45 and not (target._dying or (target._pendingCompanySpawn or not (target.Root and target.Root.Parent))))))) then
                            v1476 = target.Root.Position;

                            if v1476 == position or (v1476 - position).Magnitude > math.min(5, 0.4 + v1475 * 16) then
                                v1476 = position;
                            elseif not isValidRangedTarget(npc, target, math.min(GameSettings.COMBAT_RANGE, weaponReach(owner, npc.Role)), nil, v1476) then
                                v1476 = position;
                            end;
                        else
                            v1476 = position;
                        end;

                        v1474.spent = v1474.spent + 1;
                        u938(npc, u237.WEAPON_FIRE, v1476);
                    end;
                end;
            end;

            if #v1474 == 0 and not (v1472 and (v1474.mode ~= NWBConfig.FireModes.Volley.Id and v1473 < 25)) then
                if company._lineSalvo == v1474 then
                    company._lineSalvo = nil;
                end;

                u1464[v1474] = nil;
            end;
        end;
    end;

    local function releaseVolley(p1477, p1478, p1479, p1480) -- Line: 7323
        -- upvalues: collectReady (copy), NWBConfig (ref), u219 (copy), u938 (ref), u237 (copy)
        if p1479._lineSalvo then
            return false;
        end;

        local v1481, v1482 = collectReady(p1477, p1478, p1479, p1480, nil, nil);

        if not v1482 then
            p1479._volleyFirstReadyAt = p1479._volleyFirstReadyAt or os.clock();

            return false;
        end;

        if v1481 == 0 or #v1482 == 0 then
            p1479._volleyFirstReadyAt = nil;

            return false;
        end;

        local os_clock_ret = os.clock();
        p1479._volleyFirstReadyAt = p1479._volleyFirstReadyAt or os_clock_ret;

        if #v1482 < v1481 and os_clock_ret - p1479._volleyFirstReadyAt < (NWBConfig.FireModes.Volley.MaximumHoldSeconds or 1.25) then
            return false;
        end;

        for _, v in ipairs(v1482) do
            if p1479.classKey == "line_infantry" and (not p1479._chargeVolley and #v1482 > 1) then
                u219.stageLineShot(p1477, p1478, p1479, v);
            else
                u938(v.npc, u237.WEAPON_FIRE, v.position);
            end;
        end;

        p1479._volleyFirstReadyAt = nil;

        return true;
    end;

    local function clearRippleState(p1483) -- Line: 7351
        p1483._rippleFirstReadyAt = nil;
        p1483._rippleQueue = nil;
        p1483._rippleCursor = nil;
        p1483._rippleNextBeatAt = nil;
    end;

    local function releaseRipple(p1484, p1485, p1486, p1487) -- Line: 7358
        -- upvalues: NWBConfig (ref), collectReady (copy), isEligibleVolleyShooter (copy), u237 (copy), hasLineOfSight (copy), u938 (ref)
        local Ripple = NWBConfig.FireModes.Ripple;

        if not Ripple then
            return false;
        end;

        local os_clock_ret = os.clock();
        local _rippleQueue = p1486._rippleQueue;

        if not _rippleQueue then
            local v1488;
            v1488, _rippleQueue = collectReady(p1484, p1485, p1486, p1487, Ripple, os_clock_ret);

            if not _rippleQueue then
                p1486._rippleFirstReadyAt = p1486._rippleFirstReadyAt or os_clock_ret;

                return false;
            end;

            if v1488 == 0 or #_rippleQueue == 0 then
                p1486._rippleFirstReadyAt = nil;
                p1486._rippleQueue = nil;
                p1486._rippleCursor = nil;
                p1486._rippleNextBeatAt = nil;

                return false;
            end;

            p1486._rippleFirstReadyAt = p1486._rippleFirstReadyAt or os_clock_ret;

            if #_rippleQueue / v1488 < (Ripple.MinimumReadyFraction or 0.6) and os_clock_ret - p1486._rippleFirstReadyAt < (Ripple.MaximumHoldSeconds or 0.8) then
                return false;
            end;

            table.sort(_rippleQueue, function(p1489, p1490) -- Line: 7382
                if p1489.order == p1490.order then
                    return tostring(p1489.npc.ShortId) < tostring(p1490.npc.ShortId);
                end;

                return p1489.order < p1490.order;
            end);
            p1486._rippleQueue = _rippleQueue;
            p1486._rippleCursor = 1;
            p1486._rippleNextBeatAt = os_clock_ret;
            p1486._rippleFirstReadyAt = nil;
        end;

        if os_clock_ret < (p1486._rippleNextBeatAt or os_clock_ret) then
            return false;
        end;

        local v1491 = tonumber(p1486._rippleCursor) or 1;
        local math_floor_ret = math.floor(v1491);
        local math_max_ret = math.max(1, math_floor_ret);
        local v1492 = tonumber(Ripple.ShotsPerBeat) or 2;
        local math_floor_ret2 = math.floor(v1492);
        local math_max_ret2 = math.max(1, math_floor_ret2);
        local v1493 = 0;

        while math_max_ret <= #_rippleQueue and v1493 < math_max_ret2 do
            local v1494 = _rippleQueue[math_max_ret];
            math_max_ret = math_max_ret + 1;

            if v1494 then
                v1494 = v1494.npc;
            end;

            local v1495;

            if v1494 then
                v1495 = v1494.WeaponTarget;
            else
                v1495 = v1494;
            end;

            if isEligibleVolleyShooter(v1494, p1484, p1485, p1486) and (v1494.HasBullet == true and (v1494.WeaponState == u237.WEAPON_AIM_IDLE and (v1494.WeaponTimer <= 0 and (v1495 and (v1495.Root and hasLineOfSight(v1494, v1495, true)))))) then
                u938(v1494, u237.WEAPON_FIRE, v1495.Root.Position);
                v1493 = v1493 + 1;
            end;
        end;

        p1486._rippleCursor = math_max_ret;

        if #_rippleQueue < math_max_ret then
            p1486._rippleFirstReadyAt = nil;
            p1486._rippleQueue = nil;
            p1486._rippleCursor = nil;
            p1486._rippleNextBeatAt = nil;
        else
            local v1496 = tonumber(Ripple.BeatIntervalSeconds) or 0.11;
            p1486._rippleNextBeatAt = os_clock_ret + math.max(0.04, v1496);
        end;

        return v1493 > 0;
    end;

    local function fireModeConfig(p1497) -- Line: 7424
        -- upvalues: NWBConfig (ref)
        if p1497 == NWBConfig.FireModes.Volley.Id then
            return NWBConfig.FireModes.Volley;
        end;

        if NWBConfig.FireModes.Ripple and p1497 == NWBConfig.FireModes.Ripple.Id then
            return NWBConfig.FireModes.Ripple;
        end;

        return NWBConfig.FireModes.Free;
    end;

    local function weaponTimerDelta(p1498, p1499) -- Line: 7430
        -- upvalues: u237 (copy), GameSettings (ref), companies (copy), u5 (ref)
        if not ((p1498.WeaponState == u237.WEAPON_RELOAD_IDLE or p1498.WeaponState == u237.WEAPON_RELOAD) and (p1498.Role == u237.ROLE_RANKER and not p1498.IsFlagGuard)) then
            return p1499;
        end;

        local v1500 = p1498.Humanoid and (GameSettings.RELOAD_MOVEMENT_THRESHOLD or 0.05) < p1498.Humanoid.MoveDirection.Magnitude;

        if not v1500 and p1498.Root then
            local AssemblyLinearVelocity = p1498.Root.AssemblyLinearVelocity;
            v1500 = Vector3.new(AssemblyLinearVelocity.X, 0, AssemblyLinearVelocity.Z).Magnitude > 1;
        end;

        local v1501 = p1498.CompanyOwner and companies[p1498.CompanyOwner] and companies[p1498.CompanyOwner][p1498.CompanyIndex];
        local v1502;

        if v1501 then
            v1502 = v1501.disciplineProfile;
        else
            v1502 = v1501;
        end;

        local v1503 = p1499 / math.clamp(v1502 and v1502.reloadTimeMultiplier or 1, 0.88, 1);

        if u5 and (v1501 and v1501._musicianAuraActive) then
            v1503 = v1503 * (GameSettings.MUSICIAN_AURA_RELOAD_MULT or 1);
        end;

        if v1500 then
            return v1503 / math.max(GameSettings.MOVING_RELOAD_TIME_MULT or 1, 1);
        end;

        return v1503;
    end;

    local function setCompanyFireDoctrine(p1504, p1505, p1506) -- Line: 7463
        -- upvalues: u5 (ref), CommandContract (ref), companies (copy), serverCanAttack (copy), u219 (copy), NWBConfig (ref), MatchManager (copy)
        if not u5 then
            return false, "fire doctrine is unavailable in this release";
        end;

        local v1507 = CommandContract.normalizeFireDoctrine(p1506);

        if not v1507 then
            return false, "unknown fire doctrine";
        end;

        local v1508 = tonumber(p1505) or 0;
        local math_floor_ret = math.floor(v1508);
        local v1509 = companies[p1504] and companies[p1504][math_floor_ret];

        if not v1509 then
            return false, "company is not deployed";
        end;

        local v1510;

        if v1507 == CommandContract.FireDoctrines.HoldFire then
            v1510 = false;
        else
            v1510 = v1509.classKey ~= "Artillery";
        end;

        if v1510 then
            v1509._resumeDoctrine = v1507;
        end;

        v1509.fireDoctrine = v1507;
        serverCanAttack[p1504] = serverCanAttack[p1504] or {};
        local v1511 = serverCanAttack[p1504][math_floor_ret] ~= v1510;
        serverCanAttack[p1504][math_floor_ret] = v1510;

        if v1511 and u219.broadcastCanAttackState then
            u219.broadcastCanAttackState(p1504, math_floor_ret, v1510);
        end;

        if v1507 == CommandContract.FireDoctrines.Volley then
            v1509.fireMode = NWBConfig.FireModes.Volley.Id;
        elseif v1507 == CommandContract.FireDoctrines.Ripple then
            v1509.fireMode = NWBConfig.FireModes.Ripple.Id;
        else
            v1509.fireMode = NWBConfig.FireModes.Free.Id;
        end;

        v1509._lineSalvo = nil;
        v1509._volleyFirstReadyAt = nil;
        v1509._rippleFirstReadyAt = nil;
        v1509._rippleQueue = nil;
        v1509._rippleCursor = nil;
        v1509._rippleNextBeatAt = nil;
        local v1512 = "NWB_Company" .. tostring(math_floor_ret) .. "_";
        p1504:SetAttribute(v1512 .. "FireDoctrine", v1507);
        local v1513 = tonumber(p1504:GetAttribute(v1512 .. "FireDoctrineRevision")) or 0;
        p1504:SetAttribute(v1512 .. "FireDoctrineRevision", math.max(0, v1513) + 1);
        local v1514 = tonumber(p1504:GetAttribute("NWB_CompanyStateRevision")) or 0;
        p1504:SetAttribute("NWB_CompanyStateRevision", math.max(0, v1514) + 1);

        if MatchManager and type(MatchManager.notifyCompanyStateChanged) == "function" then
            task.defer(MatchManager.notifyCompanyStateChanged, p1504, "FIRE_DOCTRINE");
        end;

        return true, v1507;
    end;

    local function getCompanyClientState(p1515) -- Line: 7510
        -- upvalues: u5 (ref), CommandContract (ref), companies (copy), NWBConfig (ref), GameSettings (ref)
        local v1516 = u5 and {
            CommandContract.FireDoctrines.HoldFire,
            CommandContract.FireDoctrines.Volley,
            CommandContract.FireDoctrines.Ripple,
            CommandContract.FireDoctrines.FireAtWill
        } or {};
        local v1517 = {
            playerUserId = p1515 and (p1515.UserId or 0) or 0
        };
        local v1518;

        if p1515 then
            local v1519 = tonumber(p1515:GetAttribute("NWB_CompanyStateRevision")) or 0;
            v1518 = math.max(0, v1519) or 0;
        else
            v1518 = 0;
        end;

        v1517.revision = v1518;
        v1517.serverTime = workspace:GetServerTimeNow();
        v1517.allowedFireDoctrines = v1516;
        v1517.companies = {};

        if not p1515 then
            return v1517;
        end;

        local v1520 = false;

        for i, v in pairs(companies[p1515] or {}) do
            local v1521 = "NWB_Company" .. tostring(i) .. "_";
            local v1522;

            if u5 then
                v1522 = v.fireDoctrine;

                if not CommandContract.normalizeFireDoctrine(v1522) then
                    if v.fireMode == NWBConfig.FireModes.Volley.Id then
                        v1522 = CommandContract.FireDoctrines.Volley;
                    elseif NWBConfig.FireModes.Ripple and v.fireMode == NWBConfig.FireModes.Ripple.Id then
                        v1522 = CommandContract.FireDoctrines.Ripple;
                    else
                        v1522 = CommandContract.FireDoctrines.FireAtWill;
                    end;

                    v.fireDoctrine = v1522;
                end;

                if p1515:GetAttribute(v1521 .. "FireDoctrine") ~= v1522 then
                    p1515:SetAttribute(v1521 .. "FireDoctrine", v1522);
                    v1520 = true;
                end;

                if p1515:GetAttribute(v1521 .. "FireDoctrineRevision") == nil then
                    p1515:SetAttribute(v1521 .. "FireDoctrineRevision", 1);
                    v1520 = true;
                end;
            else
                v1522 = nil;
            end;

            local v1523 = u5 and p1515:GetAttribute(v1521 .. "MusicianAuraActive") == true;
            local v1524;

            if u5 then
                v1524 = {
                    active = v1523,
                    affected = v1523
                };
                local v1525 = p1515:GetAttribute(v1521 .. "MusicianAuraType") or "";
                v1524.type = tostring(v1525);
                local v1526 = tonumber(p1515:GetAttribute(v1521 .. "MusicianAuraSourceUserId")) or 0;
                v1524.sourceUserId = math.max(0, v1526);
                local v1527 = tonumber(p1515:GetAttribute(v1521 .. "MusicianAuraSourceCompany")) or 0;
                v1524.sourceCompanyIndex = math.max(0, v1527);
                local v1528 = p1515:GetAttribute(v1521 .. "MusicianAuraSourceRole") or "";
                v1524.sourceRole = tostring(v1528);
                local v1529 = tonumber(p1515:GetAttribute(v1521 .. "MusicianAuraRange")) or (GameSettings.MUSICIAN_AURA_RADIUS or 0);
                v1524.radius = math.max(0, v1529);
                local v1530 = tonumber(p1515:GetAttribute(v1521 .. "MusicianAuraMoralePercent")) or 0;
                v1524.moralePercent = math.max(0, v1530);
                local v1531 = tonumber(p1515:GetAttribute(v1521 .. "MusicianAuraReloadPercent")) or 0;
                v1524.reloadPercent = math.max(0, v1531);
                local math_floor_ret = math.floor(((GameSettings.MUSICIAN_AURA_MORALE_MULT or 1) - 1) * 100 + 0.5);
                v1524.maximumMoralePercent = math.max(0, math_floor_ret);
                local math_floor_ret2 = math.floor(((GameSettings.MUSICIAN_AURA_RELOAD_MULT or 1) - 1) * 100 + 0.5);
                v1524.maximumReloadPercent = math.max(0, math_floor_ret2);
                local v1532 = tonumber(p1515:GetAttribute(v1521 .. "MusicianAuraExpiresAt")) or 0;
                v1524.expiresAt = math.max(0, v1532);
                local v1533 = p1515:GetAttribute(v1521 .. "MusicianAuraStackingRule") or "HIGHEST_SINGLE_SOURCE";
                v1524.stackingRule = tostring(v1533);
                local v1534 = tonumber(p1515:GetAttribute(v1521 .. "MusicianAuraRevision")) or 0;
                v1524.revision = math.max(0, v1534);
                v1524.serverTime = v1517.serverTime;
            else
                v1524 = {
                    active = false,
                    affected = false,
                    type = "",
                    sourceUserId = 0,
                    sourceCompanyIndex = 0,
                    sourceRole = "",
                    radius = 0,
                    moralePercent = 0,
                    reloadPercent = 0,
                    maximumMoralePercent = 0,
                    maximumReloadPercent = 0,
                    expiresAt = 0,
                    stackingRule = "",
                    revision = 0,
                    serverTime = v1517.serverTime
                };
            end;

            local companies2 = v1517.companies;
            local v1535 = {
                companyIndex = i,
                fireDoctrine = v1522
            };
            local v1536;

            if u5 then
                local v1537 = tonumber(p1515:GetAttribute(v1521 .. "FireDoctrineRevision")) or 0;
                v1536 = math.max(0, v1537);
            else
                v1536 = 0;
            end;

            v1535.fireDoctrineRevision = v1536;
            v1535.musicianAura = v1524;
            table.insert(companies2, v1535);
        end;

        table.sort(v1517.companies, function(p1538, p1539) -- Line: 7603
            return p1538.companyIndex < p1539.companyIndex;
        end);

        if v1520 then
            v1517.revision = math.max(1, v1517.revision + 1);
            p1515:SetAttribute("NWB_CompanyStateRevision", v1517.revision);
        end;

        return v1517;
    end;

    local function v1577(p1540, p1541) -- Line: 7611
        -- upvalues: MatchManager (copy), u219 (copy), companies (copy), u237 (copy), canShootForCompany (copy), u938 (ref), weaponTimerDelta (copy), shouldProtectFlag (copy), NWBConfig (ref), npcSearchPhase (ref), OfficerWeapons (ref), GameSettings (ref), serverFocusFire (copy), activeNpcs (copy), u240 (copy), chooseRangedTarget (copy), isValidRangedTarget (copy), weaponReach (copy), hasLineOfSight (copy), releaseVolley (copy), releaseRipple (copy)
        if not MatchManager.isBattleActive() then
            return;
        end;

        if p1540._pendingCompanySpawn == true then
            return;
        end;

        if p1540._goingForFlag or (p1540._isEnemyFlagCarrier or p1540._friendlyFlagCarrier) then
            return;
        end;

        if p1540.IsFlagBearer then
            return;
        end;

        if not p1540.TeamName then
            return;
        end;

        local CompanyOwner = p1540.CompanyOwner;
        local CompanyIndex = p1540.CompanyIndex;
        local v1542 = p1540._isRDebugCompany == true;

        if not ((CompanyOwner or v1542) and CompanyIndex) then
            return;
        end;

        if p1540.ClassKey == "Cavalry" then
            return;
        end;

        if p1540._testLine and p1540._testLine.drill == "Square" then
            u219.squareCycle(p1540, p1540._testLine);

            return;
        end;

        local v1543 = CompanyOwner and companies[CompanyOwner] and companies[CompanyOwner][CompanyIndex];

        if v1543 and v1543.isMelee then
            return;
        end;

        if v1543 and (v1543._meleeDisengageUntil and (p1540.WeaponState == u237.WEAPON_IDLE and (p1540._moveTarget or p1540._usingPathfinder))) and (not (p1540.IsFlagGuard or v1543.classKey ~= "line_infantry" and v1543.classKey ~= "Skirmisher") and os.clock() < v1543._meleeDisengageUntil) then
            return;
        end;

        local v1544;

        if v1542 then
            v1544 = p1540._debugCanShoot == true;
        else
            v1544 = canShootForCompany(CompanyOwner, CompanyIndex);
        end;

        if v1543 and (v1543.reloadPaused and p1540.HasBullet ~= true) then
            if p1540.WeaponState ~= u237.WEAPON_RELOAD_IDLE and p1540.WeaponState ~= u237.WEAPON_RELOAD then
                if p1540.WeaponState == u237.WEAPON_FIRE then
                    p1540.WeaponTimer = p1540.WeaponTimer - weaponTimerDelta(p1540, p1541);

                    if p1540.WeaponTimer <= 0 then
                        u938(p1540, u237.WEAPON_IDLE, nil);
                    end;
                end;

                return;
            end;

            if not p1540._pausedReloadState then
                local WeaponTimer = p1540.WeaponTimer;
                p1540._pausedReloadState = p1540.WeaponState;
                p1540._pausedReloadTimer = WeaponTimer;
            end;

            u938(p1540, u237.WEAPON_IDLE, nil);

            return;
        end;

        if p1540._pausedReloadState and p1540.HasBullet ~= true then
            local _pausedReloadState = p1540._pausedReloadState;
            local _pausedReloadTimer = p1540._pausedReloadTimer;
            p1540._pausedReloadState = nil;
            p1540._pausedReloadTimer = nil;
            u938(p1540, _pausedReloadState, nil);
            local v1545 = tonumber(_pausedReloadTimer) or p1540.WeaponTimer;
            p1540.WeaponTimer = math.max(0.01, v1545);
        elseif p1540.HasBullet == true then
            p1540._pausedReloadState = nil;
            p1540._pausedReloadTimer = nil;
        end;

        if v1543 and (p1540.IsFlagGuard and shouldProtectFlag(v1543)) then
            v1544 = false;
        end;

        local v1546 = p1540.MoraleState or "STEADY";

        if v1546 == "PINNED" or v1546 == "ROUTING" then
            if not p1540.IsFlagGuard then
                v1544 = false;
            end;
        end;

        if not v1544 then
            if p1540.HasBullet == false then
                if p1540.WeaponState == u237.WEAPON_FIRE then
                    p1540.WeaponTimer = p1540.WeaponTimer - weaponTimerDelta(p1540, p1541);

                    if p1540.WeaponTimer <= 0 then
                        u938(p1540, u237.WEAPON_RELOAD_IDLE, nil);
                    end;

                    p1540.WeaponTarget = nil;

                    return;
                end;

                local v1547 = p1540.WeaponState == u237.WEAPON_RELOAD_IDLE and true or p1540.WeaponState == u237.WEAPON_RELOAD;

                if not v1547 then
                    p1540.WeaponTarget = nil;
                    u938(p1540, u237.WEAPON_RELOAD_IDLE, nil);

                    return;
                end;

                if v1547 then
                    p1540.WeaponTimer = p1540.WeaponTimer - weaponTimerDelta(p1540, p1541);

                    if p1540.WeaponTimer <= 0 then
                        if p1540.WeaponState == u237.WEAPON_RELOAD_IDLE then
                            u938(p1540, u237.WEAPON_RELOAD, nil);

                            return;
                        end;

                        if p1540.WeaponState == u237.WEAPON_RELOAD then
                            p1540.WeaponTarget = nil;
                            u938(p1540, u237.WEAPON_IDLE, nil);
                            p1540.HasBullet = true;

                            return;
                        end;
                    end;
                end;
            elseif p1540.WeaponState ~= u237.WEAPON_IDLE then
                u938(p1540, u237.WEAPON_IDLE, nil);
                p1540.WeaponTarget = nil;
            end;

            return;
        end;

        if p1540.WeaponState ~= u237.WEAPON_IDLE then
            p1540.WeaponTimer = p1540.WeaponTimer - weaponTimerDelta(p1540, p1541);
            local WeaponTarget = p1540.WeaponTarget;
            local AimAlign = p1540.AimAlign;

            if WeaponTarget and AimAlign.Enabled then
                local v1548 = WeaponTarget.Root and WeaponTarget.Root.Position;

                if v1548 then
                    local Position = p1540.Root.Position;

                    if not (rawequal(p1540._sightFrom, Position) and (rawequal(p1540._sightTo, v1548) and AimAlign.CFrame == p1540._sightCF)) then
                        local v1549 = (v1548 - Position) * Vector3.new(1, 0, 1);

                        if v1549.Magnitude > 0.01 then
                            local CFrame_lookAt_ret = CFrame.lookAt(Position, Position + v1549.Unit);
                            AimAlign.CFrame = CFrame_lookAt_ret;
                            p1540._sightFrom = Position;
                            p1540._sightTo = v1548;
                            p1540._sightCF = CFrame_lookAt_ret;
                        end;
                    end;
                end;
            end;

            if p1540.WeaponTimer > 0 then
                return;
            end;

            local WeaponTarget2 = p1540.WeaponTarget;
            local v1550 = WeaponTarget2 and WeaponTarget2.Root and WeaponTarget2.Root.Position;

            if p1540.WeaponState == u237.WEAPON_MAKE_READY then
                u938(p1540, u237.WEAPON_MAKEREADY_IDLE, nil);

                return;
            end;

            if p1540.WeaponState == u237.WEAPON_MAKEREADY_IDLE then
                u938(p1540, u237.WEAPON_TO_AIM, nil);

                return;
            end;

            if p1540.WeaponState ~= u237.WEAPON_TO_AIM then
                if p1540.WeaponState == u237.WEAPON_AIM_IDLE then
                    if v1543 and (p1540._lineSalvo and p1540._lineSalvo == v1543._lineSalvo) then
                        return;
                    end;

                    local v1551;

                    if v1550 then
                        v1551 = isValidRangedTarget(p1540, WeaponTarget2, weaponReach(CompanyOwner, p1540.Role));
                    else
                        v1551 = v1550;
                    end;

                    if not v1551 then
                        p1540._weaponLostSightAt = nil;
                        p1540.WeaponTarget = nil;
                        p1540._targetSearchAccum = (1 / 0);
                        u938(p1540, u237.WEAPON_IDLE, nil);

                        return;
                    end;

                    if hasLineOfSight(p1540, WeaponTarget2, true) then
                        p1540._weaponLostSightAt = nil;
                        local v1552 = v1543 and v1543.fireMode or NWBConfig.FireModes.Free.Id;

                        if v1543 and v1552 == NWBConfig.FireModes.Volley.Id then
                            releaseVolley(CompanyOwner, CompanyIndex, v1543, p1540);

                            return;
                        end;

                        if v1543 and (NWBConfig.FireModes.Ripple and v1552 == NWBConfig.FireModes.Ripple.Id) then
                            releaseRipple(CompanyOwner, CompanyIndex, v1543, p1540);

                            return;
                        end;

                        if v1543 and (v1552 == NWBConfig.FireModes.Free.Id and (v1543.classKey == "line_infantry" and not (v1542 or v1543._chargeVolley))) then
                            u219.stageLineShot(CompanyOwner, CompanyIndex, v1543, {
                                npc = p1540,
                                position = v1550
                            });

                            return;
                        end;

                        u938(p1540, u237.WEAPON_FIRE, v1550);

                        return;
                    end;

                    p1540._weaponLostSightAt = p1540._weaponLostSightAt or os.clock();

                    if os.clock() - p1540._weaponLostSightAt >= NWBConfig.TacticalAI.LineOfSightGraceSeconds then
                        p1540._weaponLostSightAt = nil;
                        p1540.WeaponTarget = nil;
                        p1540._targetSearchAccum = (1 / 0);
                        u938(p1540, u237.WEAPON_IDLE, nil);

                        return;
                    end;
                else
                    if p1540.WeaponState == u237.WEAPON_FIRE then
                        u938(p1540, u237.WEAPON_RELOAD_IDLE, nil);

                        return;
                    end;

                    if p1540.WeaponState == u237.WEAPON_RELOAD_IDLE then
                        u938(p1540, u237.WEAPON_RELOAD, nil);

                        return;
                    end;

                    if p1540.WeaponState == u237.WEAPON_RELOAD then
                        p1540.HasBullet = true;

                        if WeaponTarget2 and (WeaponTarget2.Root and (isValidRangedTarget(p1540, WeaponTarget2, weaponReach(CompanyOwner, p1540.Role)) and hasLineOfSight(p1540, WeaponTarget2, true))) then
                            u938(p1540, u237.WEAPON_MAKE_READY, nil);

                            return;
                        end;

                        p1540.WeaponTarget = nil;
                        p1540._targetSearchAccum = (1 / 0);
                        u938(p1540, u237.WEAPON_IDLE, nil);
                    end;
                end;

                return;
            end;

            u938(p1540, u237.WEAPON_AIM_IDLE, nil);
            local v1553 = v1543 and v1543.fireMode or NWBConfig.FireModes.Free.Id;
            local v1554;

            if v1553 == NWBConfig.FireModes.Volley.Id then
                v1554 = NWBConfig.FireModes.Volley;
            elseif NWBConfig.FireModes.Ripple and v1553 == NWBConfig.FireModes.Ripple.Id then
                v1554 = NWBConfig.FireModes.Ripple;
            else
                v1554 = NWBConfig.FireModes.Free;
            end;

            local v1555 = v1554.MinimumDelay or 0;
            local v1556 = v1554.MaximumDelay or v1555;
            p1540.WeaponTimer = p1540.WeaponTimer + (v1555 + math.random() * math.max(0, v1556 - v1555));

            return;
        end;

        if p1540.HasBullet == false then
            u938(p1540, u237.WEAPON_RELOAD_IDLE, nil);

            return;
        end;

        local v1557 = NWBConfig.TacticalAI.TargetSearchIntervals[v1546] or 0.4;
        p1540._targetSearchAccum = (p1540._targetSearchAccum or npcSearchPhase(p1540.ShortId, v1557)) + p1541;

        if p1540._targetSearchAccum < v1557 then
            return;
        end;

        p1540._targetSearchAccum = 0;
        local TeamName = p1540.TeamName;
        local Position = p1540.Root.Position;
        local v1558 = p1540._rangeScratch or {};
        p1540._rangeScratch = v1558;
        table.clear(v1558);
        local v1559 = OfficerWeapons.Range(p1540.Role, GameSettings.COMBAT_RANGE);
        local v1560 = CompanyOwner and (serverFocusFire and serverFocusFire[CompanyOwner]) and serverFocusFire[CompanyOwner][CompanyIndex];
        local v1561;

        if v1560 and (not v1543 or (v1543.focusFireTargetPlayer or v1543.focusFireDebugTargetIndex)) then
            v1561 = nil;
        else
            v1561 = p1540._sampleScratch or {};
            p1540._sampleScratch = v1561;
            table.clear(v1561);
        end;

        local v1562 = v1560 and (v1543 and v1543.focusFireTargetPlayer) and companies[v1543.focusFireTargetPlayer];

        if v1562 then
            v1562 = v1562[v1543.focusFireTargetCompIdx];
        end;

        if v1560 then
            if v1543 then
                v1560 = not v1562;
            else
                v1560 = v1543;
            end;
        end;

        local v1563;

        if v1560 then
            v1563 = v1543.focusFireDebugTargetIndex;
        else
            v1563 = v1560;
        end;

        local v1564;

        if v1560 then
            v1564 = v1543.focusFireTargetPlayer;
        else
            v1564 = v1560;
        end;

        local v1565;

        if v1564 then
            v1565 = v1543.focusFireTargetCompIdx;
        else
            v1565 = v1564;
        end;

        if v1562 and not v1543.focusFireDebugTargetIndex then
            for _, v in ipairs(v1562.slots) do
                local v1566 = activeNpcs[v];

                if v1566 and (v1566.Root and (v1566.TeamName ~= TeamName and not (v1566._pendingCompanySpawn or p1540._testOwner and v1566.CompanyOwner ~= p1540._testOwner))) and (not v1566._testOwner or v1566._testOwner == CompanyOwner) then
                    v1558[#v1558 + 1] = v1566;
                end;
            end;
        else
            local math_floor_ret = math.floor((Position.X - v1559) / 100);
            local math_floor_ret2 = math.floor((Position.X + v1559) / 100);
            local math_floor_ret3 = math.floor((Position.Z - v1559) / 100);
            local math_floor_ret4 = math.floor((Position.Z + v1559) / 100);
            local v1567 = u219.ridePositions();
            local v1568 = 0;

            for i = math_floor_ret, math_floor_ret2 do
                local bit32_lshift_ret = bit32.lshift(i + 32768, 16);
                local _ = i;

                for i2 = math_floor_ret3, math_floor_ret4 do
                    local v1569 = u240[bit32.bor(bit32_lshift_ret, i2 + 32768)];
                    local v1570;

                    if v1569 then
                        v1570 = i2;

                        for _, v in ipairs(v1569) do
                            if not (v == p1540 or (v.TeamName == TeamName or (v._pendingCompanySpawn or (v._dying or p1540._testOwner and v.CompanyOwner ~= p1540._testOwner))) or v._testOwner and v._testOwner ~= CompanyOwner) then
                                local v1571, v1572;

                                if v1563 then
                                    if v._isRDebugCompany == true and (v.CompanyOwner == nil and v.CompanyIndex == v1563) then
                                        v1571 = v.Root;

                                        if v1571 then
                                            v1572 = v1567[v1571];

                                            if not v1572 then
                                                v1572 = v1571.Position;
                                                v1567[v1571] = v1572;
                                            end;

                                            if (v1572 - Position).Magnitude <= v1559 then
                                                v1568 = v1568 + 1;

                                                if v1561 then
                                                    v1561[v1568] = v1572;
                                                end;

                                                v1558[v1568] = v;
                                            end;
                                        end;
                                    end;
                                elseif not (v1565 and (v.CompanyOwner ~= v1564 or v.CompanyIndex ~= v1565)) then
                                    v1571 = v.Root;

                                    if v1571 then
                                        v1572 = v1567[v1571];

                                        if not v1572 then
                                            v1572 = v1571.Position;
                                            v1567[v1571] = v1572;
                                        end;

                                        if (v1572 - Position).Magnitude <= v1559 then
                                            v1568 = v1568 + 1;

                                            if v1561 then
                                                v1561[v1568] = v1572;
                                            end;

                                            v1558[v1568] = v;
                                        end;
                                    end;
                                end;
                            end;
                        end;
                    else
                        v1570 = i2;
                    end;
                end;
            end;
        end;

        if v1560 and not (v1563 or (v1565 or (not v1543.anchorCF or #v1558 <= 0))) then
            local LookVector = v1543.anchorCF.LookVector;
            local v1573 = 0;

            for i, v in ipairs(v1558) do
                local v1574;

                if v1561 then
                    v1574 = v1561[i];
                else
                    v1574 = v.Root.Position;
                end;

                local v1575 = v1574 - Position;
                local Vector3_new_ret = Vector3.new(v1575.X, 0, v1575.Z);

                if Vector3_new_ret.Magnitude > 0.01 and LookVector:Dot(Vector3_new_ret.Unit) >= 0 then
                    v1573 = v1573 + 1;
                    v1558[v1573] = v;

                    if v1561 then
                        v1561[v1573] = v1574;
                    end;
                end;
            end;

            if v1573 > 0 then
                for i = #v1558, v1573 + 1, -1 do
                    v1558[i] = nil;
                    local _ = i;
                end;
            end;
        end;

        if #v1558 == 0 then
            table.clear(p1540._rangeScratch);
        end;

        if #v1558 > 0 then
            local v1576 = chooseRangedTarget(p1540, v1543, v1558, v1559, v1561);
            table.clear(p1540._rangeScratch);

            if not v1576 then
                return;
            end;

            p1540.WeaponTarget = v1576;
            u938(p1540, u237.WEAPON_MAKE_READY, nil);
        end;
    end;

    local function playersAreEnemies(p1578, p1579) -- Line: 7930
        if p1578 == p1579 then
            return false;
        end;

        local Team = p1578.Team;

        return not Team or Team ~= p1579.Team;
    end;

    local function updatePreferredEnemyCompany(p1580, p1581) -- Line: 7936
        -- upvalues: NWBConfig (ref), companies (copy), activeNpcs (copy)
        p1581._rearThreat = nil;

        if not p1581._cachedCenter then
            p1581._preferredEnemyPlayer = nil;
            p1581._preferredEnemyCompIdx = nil;
            p1581._nearestEnemyDistance = (1 / 0);
            p1581._nearestEnemyChargeDistance = (1 / 0);
            p1581._incomingChargeThreat = false;

            return;
        end;

        local v1582 = (1 / 0);
        local v1583 = p1581._flagAnchor or p1581._cachedCenter;
        local v1584 = p1581.isMelee and p1581._chargeLine and not p1581._chargeVolleySpent and (p1581._chargeLine._lineCenter or p1581._chargeLine._cachedCenter);

        if v1584 then
            v1584 = (v1584 - p1581._cachedCenter) * Vector3.new(1, 0, 1);
        end;

        local IncomingChargeDistance = NWBConfig.FlagGuard.IncomingChargeDistance;
        local Team = p1580.Team;
        local v1585 = (1 / 0);
        local v1586 = (1 / 0);
        local v1587 = nil;
        local v1588 = nil;

        for i, v in pairs(companies) do
            if p1580 ~= i and (not Team or Team ~= i.Team) then
                local v1589 = i;

                for i2, v2 in pairs(v) do
                    if v2._cachedCenter and (v2.slots and #v2.slots ~= 0) then
                        local Magnitude = (v2._cachedCenter - p1581._cachedCenter).Magnitude;
                        local v1590, v1591;

                        if Magnitude < v1586 then
                            v1590 = i2;
                            v1591 = v2;

                            for _, v3 in ipairs(v2.slots) do
                                local v1592 = activeNpcs[v3];

                                if v1592 and (v1592.Root and (v1592.Health > 0 and not v1592._dying)) then
                                    v1586 = Magnitude;
                                    break;
                                end;
                            end;
                        else
                            v1590 = i2;
                            v1591 = v2;
                        end;

                        if not v1591.isBroken then
                            if Magnitude < v1585 then
                                v1588 = v1590;
                                v1587 = v1589;
                                v1585 = Magnitude;
                            end;

                            if v1591.isMelee then
                                v1582 = math.min(v1582, Magnitude, v1583 and ((v1591._cachedCenter - v1583).Magnitude or (1 / 0)) or (1 / 0));

                                if v1584 and (v1584.Magnitude > 1 and (v1591._chargeLine == p1581 and (v1591._meleeTargetLocked and (v1591 ~= p1581._chargeLine and (Magnitude < IncomingChargeDistance and (NWBConfig.Melee.PhaseContactDistance < Magnitude and v1584.Unit:Dot(v1591._cachedCenter - p1581._cachedCenter) < -0.5 * Magnitude)))))) then
                                    p1581._rearThreat = {
                                        line = v1591,
                                        player = v1589,
                                        slot = v1590
                                    };
                                    IncomingChargeDistance = Magnitude;
                                end;
                            end;
                        end;
                    end;
                end;
            end;
        end;

        p1581._nearestEnemyChargeDistance = v1582;
        p1581._incomingChargeThreat = v1582 <= (p1581._incomingChargeThreat and NWBConfig.FlagGuard.IncomingChargeReleaseDistance or NWBConfig.FlagGuard.IncomingChargeDistance);
        p1581._nearestEnemyDistance = v1586;
        local focusFireTargetPlayer = p1581.focusFireTargetPlayer;
        local focusFireTargetCompIdx = p1581.focusFireTargetCompIdx;
        local v1593 = focusFireTargetPlayer and companies[focusFireTargetPlayer] and companies[focusFireTargetPlayer][focusFireTargetCompIdx];

        if v1593 and (v1593._cachedCenter and not (v1593.isBroken or (not v1593.slots or #v1593.slots <= 0))) then
            local v1594;

            if p1580 == focusFireTargetPlayer then
                v1594 = false;
            else
                local Team2 = p1580.Team;
                v1594 = not Team2 or Team2 ~= focusFireTargetPlayer.Team;
            end;

            if v1594 then
                p1581._preferredEnemyPlayer = focusFireTargetPlayer;
                p1581._preferredEnemyCompIdx = focusFireTargetCompIdx;
                p1581._preferredEnemyUntil = os.clock() + NWBConfig.TacticalAI.TargetCompanyMemorySeconds;

                return;
            end;
        end;

        local _preferredEnemyPlayer = p1581._preferredEnemyPlayer;
        local _preferredEnemyCompIdx = p1581._preferredEnemyCompIdx;
        local v1595 = _preferredEnemyPlayer and companies[_preferredEnemyPlayer] and companies[_preferredEnemyPlayer][_preferredEnemyCompIdx];

        if (p1581._preferredEnemyUntil or 0) > os.clock() and (v1595 and (v1595._cachedCenter and not (v1595.isBroken or (not v1595.slots or #v1595.slots <= 0)))) then
            local v1596;

            if p1580 == _preferredEnemyPlayer then
                v1596 = false;
            else
                local Team2 = p1580.Team;
                v1596 = not Team2 or Team2 ~= _preferredEnemyPlayer.Team;
            end;

            if v1596 then
                if v1587 and (v1595._cachedCenter - p1581._cachedCenter).Magnitude > v1585 + NWBConfig.TacticalAI.TargetSwitchMargin then
                    _preferredEnemyCompIdx = v1588;
                    _preferredEnemyPlayer = v1587;
                end;
            else
                _preferredEnemyCompIdx = v1588;
                _preferredEnemyPlayer = v1587;
            end;
        else
            _preferredEnemyCompIdx = v1588;
            _preferredEnemyPlayer = v1587;
        end;

        p1581._preferredEnemyPlayer = _preferredEnemyPlayer;
        p1581._preferredEnemyCompIdx = _preferredEnemyCompIdx;
        p1581._preferredEnemyUntil = os.clock() + NWBConfig.TacticalAI.TargetCompanyMemorySeconds;
    end;

    function u219.centerSurvivors(p1597, p1598, p1599) -- Line: 8049
        -- upvalues: u219 (copy), RegimentFormation (ref)
        if not (p1597._closeRanksPending or (p1597._lineOccupants ~= #p1598 or p1597.lastOrderCount ~= p1599)) then
            return;
        end;

        local v1600 = {};
        local v1601 = {};

        for _, v in ipairs(p1598) do
            if v.RegimentSlotIndex then
                table.insert(v1600, v);
            else
                table.insert(v1601, v);
            end;
        end;

        table.sort(v1600, function(p1602, p1603) -- Line: 8057
            if p1602.RegimentSlotIndex == p1603.RegimentSlotIndex then
                return p1602.ShortId < p1603.ShortId;
            end;

            return p1602.RegimentSlotIndex < p1603.RegimentSlotIndex;
        end);
        p1597.lastOrderCount = p1599;
        u219.resizeFormation(p1597, p1599);
        local v1604 = RegimentFormation.lineSeatOrder(p1599, p1597.files);
        local table_move_ret = table.move(v1604, 1, #v1600, 1, {});
        table.sort(table_move_ret);

        local function seat(p1605, p1606) -- Line: 8066
            if p1605.RegimentSlotIndex == p1606 then
                return;
            end;

            p1605.RegimentSlotIndex = p1606;
            p1605._formationDesiredTarget = nil;
            p1605._formationRejectedDesired = nil;
            p1605._formationResolveRetryAt = nil;
            p1605._nextFormationReissue = 0;
            p1605._closeRanksMove = true;
        end;

        for i, v in ipairs(v1600) do
            local v1607 = table_move_ret[i];

            if v.RegimentSlotIndex ~= v1607 then
                v.RegimentSlotIndex = v1607;
                v._formationDesiredTarget = nil;
                v._formationRejectedDesired = nil;
                v._formationResolveRetryAt = nil;
                v._nextFormationReissue = 0;
                v._closeRanksMove = true;
            end;
        end;

        for i, v in ipairs(v1601) do
            local v1608 = v1604[#v1600 + i];

            if v.RegimentSlotIndex ~= v1608 then
                v.RegimentSlotIndex = v1608;
                v._formationDesiredTarget = nil;
                v._formationRejectedDesired = nil;
                v._formationResolveRetryAt = nil;
                v._nextFormationReissue = 0;
                v._closeRanksMove = true;
            end;
        end;

        p1597._lineOccupants = #p1598;
        p1597._closeRanksPending = nil;
    end;

    local function maintainCompanyFormation(p1609) -- Line: 8080
        -- upvalues: NWBConfig (ref), activeNpcs (copy), shouldProtectFlag (copy), RegimentFormation (ref), u219 (copy), u17 (ref), NWBFormationCompaction (ref), resolveFormationTarget (ref), u313 (ref), u237 (copy), moveNpcTo (ref)
        if p1609.classKey == "Artillery" then
            p1609._formationCohesion = 1;

            return 1;
        end;

        if not (p1609.anchorCF and (p1609.slots and not (p1609.isMelee or p1609.isBroken))) then
            return p1609._formationCohesion or 1;
        end;

        local os_clock_ret = os.clock();

        if os_clock_ret < (p1609._nextFormationMaintenance or 0) then
            return p1609._formationCohesion or 1;
        end;

        p1609._nextFormationMaintenance = os_clock_ret + NWBConfig.TacticalAI.FormationMaintenanceInterval;
        local table_create_ret = table.create(#p1609.slots);
        local math_max_ret = math.max(p1609.lastOrderCount or 0, 1);

        for _, v in ipairs(p1609.slots) do
            local v1610 = activeNpcs[v];
            local v1611;

            if v1610 then
                if v1610.Health > 0 then
                    v1611 = v1610.Root and not (v1610.IsFlagBearer or v1610.IsFlagGuard and shouldProtectFlag(p1609) or (v1610._goingForFlag or v1610._isEnemyFlagCarrier)) and not v1610._friendlyFlagCarrier;
                else
                    v1611 = false;
                end;
            else
                v1611 = v1610;
            end;

            if v1611 then
                local RegimentSlotIndex = v1610.RegimentSlotIndex;

                if RegimentSlotIndex then
                    math_max_ret = math.max(math_max_ret, RegimentSlotIndex);
                else
                    p1609._lineOccupants = nil;
                end;

                table.insert(table_create_ret, v1610);
            end;
        end;

        if #table_create_ret == 0 then
            p1609._formationCohesion = 1;

            return 1;
        end;

        local math_max_ret2 = math.max(math_max_ret, #table_create_ret);
        local v1612 = RegimentFormation.lineCapacity(p1609, p1609.ranks, p1609.files);

        if v1612 then
            math_max_ret2 = math.max(v1612, #table_create_ret);
            u219.centerSurvivors(p1609, table_create_ret, math_max_ret2);
        elseif p1609._closeRanksPending or #table_create_ret < math_max_ret2 then
            local v1613 = u17.formationGrid(p1609, math_max_ret2);
            table_create_ret = NWBFormationCompaction.Assign(table_create_ret, v1613);

            if not table_create_ret then
                return p1609._formationCohesion or 1;
            end;

            for i, v in ipairs(table_create_ret) do
                v.RegimentSlotIndex = i;
                v._formationDesiredTarget = nil;
                v._formationRejectedDesired = nil;
                v._formationResolveRetryAt = nil;
                v._nextFormationReissue = 0;
                v._closeRanksMove = true;
            end;

            p1609.lastOrderCount = #table_create_ret;
            u219.resizeFormation(p1609, #table_create_ret);
            p1609._closeRanksPending = nil;
        end;

        local v1614 = p1609.lastOrderCount == #table_create_ret and #table_create_ret or math_max_ret2;

        if (p1609.lastOrderCount or 0) < v1614 or p1609.originalRanks == 1 and p1609.files ~= v1614 then
            p1609.lastOrderCount = v1614;
            u219.resizeFormation(p1609, v1614);
        end;

        local v1615 = u17.formationGrid(p1609, v1614);
        local table_create_ret2 = table.create(v1614);
        local LookVector = p1609.anchorCF.LookVector;
        local v1616 = RegimentFormation.isSquareLayout(p1609.ranks, p1609.files, p1609.classKey);
        local math_max_ret3 = math.max(NWBConfig.TacticalAI.FormationCohesionDistance, NWBConfig.TacticalAI.FormationCatchupStartDistance or 11);
        local math_min_ret = math.min(math_max_ret3, NWBConfig.TacticalAI.FormationCatchupStopDistance or 7);
        local v1617 = 0;
        local v1618 = nil;

        for _, v in ipairs(table_create_ret) do
            local RegimentSlotIndex = v.RegimentSlotIndex;
            local v1619;

            if RegimentSlotIndex and (RegimentSlotIndex >= 1 and (v1614 >= RegimentSlotIndex and not table_create_ret2[RegimentSlotIndex])) then
                v1619 = v;
            else
                v1619 = v;
                local v1620 = (1 / 0);
                RegimentSlotIndex = nil;

                for i = 1, v1614 do
                    local v1621;

                    if table_create_ret2[i] then
                        v1621 = i;
                    else
                        local Magnitude = (v1619.Root.Position - v1615[i].Position).Magnitude;

                        if Magnitude < v1620 then
                            RegimentSlotIndex = i;
                            v1620 = Magnitude;
                            v1621 = RegimentSlotIndex;
                            local v1622 = RegimentSlotIndex;
                            RegimentSlotIndex = v1621;
                            v1622 = v1621;
                        else
                            v1621 = i;
                        end;
                    end;
                end;
            end;

            if RegimentSlotIndex then
                table_create_ret2[RegimentSlotIndex] = true;
                local v1623 = v1616 and RegimentFormation.getCommandTarget(p1609.anchorCF, v1614, p1609.ranks, p1609.files, p1609.classKey, v1619.Role, v1619.IsFlagBearer) or v1615[RegimentSlotIndex];

                if v1623 then
                    local v1624, v1625;
                    local v1626 = 0;

                    while true do
                        if v1626 == 0 then
                            v1626 = -1;
                            v1625 = v1623.Position;
                            local _formationDesiredTarget = v1619._formationDesiredTarget;

                            if _formationDesiredTarget and (v1619.RegimentTarget and (_formationDesiredTarget - v1625).Magnitude <= 0.2) then
                                v1626 = 1;
                                continue;
                            end;

                            if not (v1619._formationRejectedDesired and ((v1619._formationRejectedDesired - v1625).Magnitude <= 0.2 and os_clock_ret < (v1619._formationResolveRetryAt or 0))) then
                                v1618 = v1618 or {
                                    registry = workspace:FindFirstChild("Npc_Registry_Server")
                                };
                                v1624 = resolveFormationTarget(v1619, v1625, LookVector, v1618);

                                if v1624 then
                                    v1619._formationRejectedDesired = nil;
                                    v1626 = 2;
                                    continue;
                                end;

                                v1619._formationDesiredTarget = nil;
                                v1619._formationRejectedDesired = v1625;
                                v1619._formationResolveRetryAt = os_clock_ret + 1;
                            end;

                            v1626 = 3;
                            continue;
                        elseif v1626 == 1 then
                            v1626 = -1;
                            v1624 = v1619.RegimentTarget;
                            v1626 = 2;
                            continue;
                        elseif v1626 == 2 then
                            v1626 = -1;
                            local v1627 = v1619.Root.Position - v1624;
                            local math_sqrt_ret = math.sqrt(v1627.X * v1627.X + v1627.Z * v1627.Z);

                            if math_sqrt_ret <= NWBConfig.TacticalAI.FormationCohesionDistance then
                                v1617 = v1617 + 1;
                            end;

                            v1619.RegimentSlotIndex = RegimentSlotIndex;
                            v1619._formationDesiredTarget = v1625;
                            v1619.RegimentTarget = v1624;
                            local v1628;

                            if v1616 then
                                v1628 = v1623.LookVector;
                            else
                                v1628 = LookVector;
                            end;

                            v1619.RegimentFacing = v1628;
                            local v1629 = v1619.IsFlagGuard and shouldProtectFlag(p1609) or (v1619._goingForFlag or v1619._isEnemyFlagCarrier or (v1619._friendlyFlagCarrier or v1619._recoveringToFormationRally));
                            local v1630;

                            if p1609.classKey == "Skirmisher" or p1609.classKey == "Artillery" then
                                v1630 = false;
                            else
                                v1630 = not v1629 and (v1619._formationCatchup == true and math_min_ret < math_sqrt_ret and true or math_max_ret3 < math_sqrt_ret);
                            end;

                            if v1619._formationCatchup == true ~= v1630 then
                                v1619._formationCatchup = v1630 or nil;
                                u313(v1619);
                            end;

                            local v1631;

                            if v1619.WeaponState == u237.WEAPON_IDLE or v1619.WeaponState == u237.WEAPON_RELOAD_IDLE then
                                v1631 = false;
                            else
                                v1631 = v1619.WeaponState ~= u237.WEAPON_RELOAD;
                            end;

                            if math_sqrt_ret <= 1.15 then
                                v1619._closeRanksMove = nil;
                            end;

                            local v1632;

                            if math_sqrt_ret > 1.5 then
                                v1632 = not v1619._moveTarget and (not v1619._usingPathfinder and not v1631);
                            else
                                v1632 = false;
                            end;

                            if v1619._closeRanksMove == true then
                                v1632 = true;
                            elseif not v1632 then
                                if NWBConfig.TacticalAI.FormationHardRecoveryDistance < math_sqrt_ret then
                                    v1632 = true;
                                elseif NWBConfig.TacticalAI.FormationSoftRecoveryDistance < math_sqrt_ret then
                                    v1632 = not v1631;
                                else
                                    v1632 = false;
                                end;
                            end;

                            if not v1629 and (v1632 and (not v1619._usingPathfinder and (v1619._nextFormationReissue or 0) <= os_clock_ret)) then
                                v1619._nextFormationReissue = os_clock_ret + NWBConfig.TacticalAI.FormationReissueCooldown;

                                if moveNpcTo(v1619, v1624) ~= false then
                                    v1619._closeRanksMove = nil;
                                end;
                            end;

                            v1626 = 3;
                            continue;
                        elseif v1626 == 3 then
                            v1626 = -1;
                            break;
                        else
                            break;
                        end;
                    end;
                end;
            end;
        end;

        p1609._formationCohesion = v1617 / #table_create_ret;

        return p1609._formationCohesion;
    end;

    local function recentMeleeCasualtyScore(p1633, p1634) -- Line: 8262
        -- upvalues: NWBConfig (ref)
        local _recentMeleeCasualties = p1633._recentMeleeCasualties;

        if not _recentMeleeCasualties then
            return 0;
        end;

        local v1635 = NWBConfig.Melee.FeedbackMemorySeconds or 6;
        local v1636 = 0;

        for i = #_recentMeleeCasualties, 1, -1 do
            local v1637 = p1634 - _recentMeleeCasualties[i];
            local v1638;

            if v1635 < v1637 then
                table.remove(_recentMeleeCasualties, i);
                v1638 = i;
            else
                v1636 = v1636 + (1 - v1637 / v1635);
                v1638 = i;
            end;
        end;

        return v1636;
    end;

    local function updateMeleeAdvantage(p1639, p1640) -- Line: 8278
        -- upvalues: resolveDebugMeleeCompany (copy), companies (copy), NWBConfig (ref), GameSettings (ref), recentMeleeCasualtyScore (copy)
        local meleeDebugTargetIndex = p1640.meleeDebugTargetIndex;
        local v1641 = p1640.meleeTargetPlayer or p1640._preferredEnemyPlayer;
        local v1642 = meleeDebugTargetIndex or (p1640.meleeTargetCompIdx or p1640._preferredEnemyCompIdx);
        local v1643;

        if meleeDebugTargetIndex then
            v1643 = resolveDebugMeleeCompany and resolveDebugMeleeCompany(p1639, meleeDebugTargetIndex);
        else
            v1643 = v1641 and (v1642 and companies[v1641]) and companies[v1641][v1642];
        end;

        local v1644 = meleeDebugTargetIndex and 0 or v1641;

        if not p1640.isMelee then
            p1640._meleePressure = 0;
            p1640._meleeAdvantageState = "";
            p1640._meleePhase = "";
            p1640._meleeContactStartedAt = nil;
            p1640._meleeLastContactAt = nil;
            p1640._meleePhaseTargetPlayer = nil;
            p1640._meleePhaseTargetIndex = nil;

            return;
        end;

        if not v1643 or v1643._cachedCount == 0 then
            p1640._meleePressure = 0;
            p1640._meleeAdvantageState = "";
            p1640._meleePhase = "";
            p1640._meleeContactStartedAt = nil;
            p1640._meleeLastContactAt = nil;
            p1640._meleePhaseTargetPlayer = nil;
            p1640._meleePhaseTargetIndex = nil;

            return;
        end;

        if p1640._meleePhaseTargetPlayer ~= v1644 or p1640._meleePhaseTargetIndex ~= v1642 then
            p1640._meleePhaseTargetPlayer = v1644;
            p1640._meleePhaseTargetIndex = v1642;
            p1640._meleeContactStartedAt = nil;
            p1640._meleeLastContactAt = nil;
        end;

        if p1640.isBroken then
            p1640._meleePressure = math.min(p1640._meleePressure or -0.5, -0.5);
            p1640._meleeAdvantageState = "COLLAPSING";
            p1640._meleePhase = "BREAKING";

            return;
        end;

        if v1643.isBroken then
            p1640._meleePressure = math.max(p1640._meleePressure or 0.5, 0.5);
            p1640._meleeAdvantageState = "DOMINATING";
            p1640._meleePhase = "PRESSING";

            return;
        end;

        local os_clock_ret = os.clock();

        if (p1640._meleeContactCount or 0) > 0 and true or (not (p1640._cachedCenter and v1643._cachedCenter) and (1 / 0) or (p1640._cachedCenter - v1643._cachedCenter).Magnitude) <= (NWBConfig.Melee.PhaseContactDistance or 13) then
            p1640._meleeLastContactAt = os_clock_ret;
            p1640._meleeContactStartedAt = p1640._meleeContactStartedAt or os_clock_ret;
        elseif os_clock_ret - (p1640._meleeLastContactAt or 0) > (NWBConfig.Melee.PhaseContactResetSeconds or 2) then
            p1640._meleeContactStartedAt = nil;
            p1640._meleePressure = 0;
            p1640._meleeAdvantageState = "CLOSE";
            p1640._meleePhase = "CLOSING";

            return;
        end;

        local math_max_ret = math.max(0, p1640._cachedCount or 0);
        local math_max_ret2 = math.max(0, v1643._cachedCount or 0);
        local math_max_ret3 = math.max(math_max_ret, math_max_ret2, 1);
        local v1645 = (math_max_ret - math_max_ret2) / math_max_ret3;

        if p1640.classKey == "Cavalry" and v1643.classKey == "line_infantry" or p1640.classKey == "line_infantry" and v1643.classKey == "Cavalry" then
            local v1646 = math_max_ret / GameSettings.CompanyBotLimit(p1640) - math_max_ret2 / GameSettings.CompanyBotLimit(v1643);
            v1645 = math.clamp(v1646, -1, 1);
        end;

        local ClassMaxTickets = GameSettings.GetClassMaxTickets(p1640.classKey);
        local ClassMaxTickets2 = GameSettings.GetClassMaxTickets(v1643.classKey);
        local v1647 = (p1640.tickets or 0) / math.max(ClassMaxTickets, 1);
        local math_clamp_ret = math.clamp(v1647, 0, 1);
        local v1648 = (v1643.tickets or 0) / math.max(ClassMaxTickets2, 1);
        local v1649 = math_clamp_ret - math.clamp(v1648, 0, 1);
        local v1650 = ((p1640._averageMorale or 100) - (v1643._averageMorale or 100)) / 100;
        local v1651 = ((v1643._averageSuppression or 0) - (p1640._averageSuppression or 0)) / math.max(NWBConfig.Suppression.Maximum, 1);
        local math_max_ret4 = math.max(p1640._meleeContactCount or 0, v1643._meleeContactCount or 0, 1);
        local v1652 = ((p1640._meleeContactCount or 0) - (v1643._meleeContactCount or 0)) / math_max_ret4;
        local v1653 = recentMeleeCasualtyScore(p1640, os_clock_ret);
        local v1654 = (recentMeleeCasualtyScore(v1643, os_clock_ret) - v1653) / 3;
        local math_clamp_ret2 = math.clamp(v1654, -1, 1);
        local math_clamp_ret3 = math.clamp(v1645 * 0.28 + v1649 * 0.28 + v1650 * 0.2 + v1651 * 0.08 + v1652 * 0.06 + math_clamp_ret2 * 0.1, -1, 1);
        p1640._meleePressure = (p1640._meleePressure or math_clamp_ret3) + (math_clamp_ret3 - (p1640._meleePressure or math_clamp_ret3)) * (NWBConfig.Melee.FeedbackSmoothing or 0.28);
        local v1655 = NWBConfig.Melee.FeedbackCloseThreshold or 0.12;
        local v1656 = NWBConfig.Melee.FeedbackDominatingThreshold or 0.48;

        if v1656 <= p1640._meleePressure then
            p1640._meleeAdvantageState = "DOMINATING";
        elseif v1655 <= p1640._meleePressure then
            p1640._meleeAdvantageState = "WINNING";
        elseif p1640._meleePressure <= -v1656 then
            p1640._meleeAdvantageState = "COLLAPSING";
        elseif p1640._meleePressure <= -v1655 then
            p1640._meleeAdvantageState = "LOSING";
        else
            p1640._meleeAdvantageState = "CLOSE";
        end;

        if os_clock_ret - (p1640._meleeContactStartedAt or os_clock_ret) < (NWBConfig.Melee.PhaseImpactSeconds or 2.25) then
            p1640._meleePhase = "ENGAGED";

            return;
        end;

        if p1640._meleeAdvantageState == "DOMINATING" or p1640._meleeAdvantageState == "WINNING" then
            p1640._meleePhase = "PRESSING";

            return;
        end;

        if p1640._meleeAdvantageState == "COLLAPSING" then
            p1640._meleePhase = "BREAKING";

            return;
        end;

        p1640._meleePhase = "CONTESTED";
    end;

    function u219.refreshFieldReturn(p1657, p1658, p1659, p1660) -- Line: 8416
        -- upvalues: readyPlayers (copy), Server (ref)
        p1659._nextFieldReturnAt = p1660 + 1.25;
        local _strengthBroadcastSnapshot = p1659._strengthBroadcastSnapshot;
        local Team = p1657.Team;

        if not (_strengthBroadcastSnapshot and (Team and (p1657:GetAttribute("NWB_DeploymentStage") == "DEPLOYED" and not (p1657:GetAttribute("IsSpectator") or p1657:GetAttribute("NWB_IsFieldCommander"))))) then
            return;
        end;

        for i in pairs(readyPlayers) do
            if i ~= p1657 and (i.Team == Team and (i:GetAttribute("NWB_IsFieldCommander") == true and (i:GetAttribute("NWB_DeploymentStage") == "DEPLOYED" and not i:GetAttribute("IsSpectator")))) then
                Server.NpcCompanyStrength.Fire(i, p1658, _strengthBroadcastSnapshot.tickets, _strengthBroadcastSnapshot.broken, p1657.UserId, _strengthBroadcastSnapshot.timer, _strengthBroadcastSnapshot.enemy, _strengthBroadcastSnapshot.rushing, _strengthBroadcastSnapshot.morale, _strengthBroadcastSnapshot.flagTimer, _strengthBroadcastSnapshot.marker);
            end;
        end;
    end;

    local function prepareCompanyMetadata(p1661, p1662) -- Line: 8431
        -- upvalues: companies (copy), activeNpcs (copy), isLiveFlagCarrierNpc (copy), NWBCombatRules (ref), NWBConfig (ref), u237 (copy), GameSettings (ref), classifyMoraleState (copy), rememberFlagCarrierPosition (copy), u555 (ref), u313 (ref), updatePreferredEnemyCompany (copy), updateMeleeAdvantage (copy), u219 (copy), maintainCompanyFormation (copy), u794 (ref), refreshObjectiveSupportStatus (copy), u5 (ref), u371 (ref), MatchManager (copy)
        local os_clock_ret = os.clock();
        local v1663 = tonumber(p1661) or 1;
        local math_max_ret = math.max(1, v1663);
        local v1664 = tonumber(p1662) or 1;
        local math_max_ret2 = math.max(1, v1664);

        for _, v in pairs(companies) do
            for _, v2 in pairs(v) do
                v2._previousSpacing = v2._flagStackOffset or Vector3.new(0, 0, 0);
                v2._flagStackOffset = Vector3.new(0, 0, 0);
                v2._flagStacked = false;
                v2._flagStackCount = 1;
            end;
        end;

        local v1665 = 0;

        for _, v in pairs(companies) do
            for _, v2 in pairs(v) do
                v1665 = v1665 + 1;

                if (v1665 - 1) % math_max_ret2 == math_max_ret - 1 then
                    local v1666 = v2;
                    local v1667 = Vector3.new(0, 0, 0);
                    local v1668 = 0;
                    local v1669 = 0;
                    local v1670 = Vector3.new(0, 0, 0);
                    local v1671 = 0;
                    local v1672 = nil;
                    local v1673 = 0;
                    local v1674 = 0;
                    local v1675 = 0;
                    local v1676 = 0;
                    local v1677 = false;
                    local v1678 = 0;
                    local v1679 = 0;
                    local v1680 = Vector3.new(0, 0, 0);
                    local v1681 = 0;
                    local v1682 = 0;
                    local v1683 = 0;
                    local v1684 = 0;
                    local v1685 = nil;
                    local v1686 = nil;

                    for _, v3 in ipairs(v2.slots) do
                        local v1687 = activeNpcs[v3];

                        if v1687 and (v1687.IsFlagBearer and isLiveFlagCarrierNpc(v1687)) then
                            v1686 = v1687.Root.Position;
                            v1685 = v3;
                        elseif v1687 and v1687.Root then
                            local Position = v1687.Root.Position;
                            local v1688 = nil;
                            v1667 = v1667 + Position;
                            v1668 = v1668 + 1;

                            if not (v1687.IsFlagGuard or (v1687._goingForFlag or (v1687._isEnemyFlagCarrier or v1687._friendlyFlagCarrier))) then
                                v1670 = v1670 + Position;
                                v1671 = v1671 + 1;
                                v1672 = v1672 or Position;
                                local v1689 = Position.X - v1672.X;
                                local v1690 = Position.Z - v1672.Z;
                                v1673 = v1673 + v1689;
                                v1674 = v1674 + v1690;
                                v1675 = v1675 + v1689 * v1689;
                                v1676 = v1676 + v1689 * v1690;
                                v1669 = v1669 + v1690 * v1690;

                                if v1687.Humanoid and (v1687.Health or 0) > 0 then
                                    if not v1677 then
                                        v1688 = v1687.Humanoid.WalkSpeed;
                                        v1677 = NWBCombatRules.lineUnitMoving(NWBConfig.CompanyStrength, Position, v1687.Root.AssemblyLinearVelocity, v1687.Humanoid.MoveDirection, v1688, v1687.RegimentTarget);
                                    end;
                                else
                                    v1677 = true;
                                end;
                            end;

                            v1678 = v1678 + (v1687.Morale or 100);
                            v1679 = v1679 + (v1687.Suppression or 0);

                            if v1687.MeleeTarget and activeNpcs[v1687.MeleeTarget.ShortId] then
                                v1684 = v1684 + 1;
                            end;

                            if v1687.Role == u237.ROLE_RANKER then
                                v1680 = v1680 + Position;
                                v1681 = v1681 + 1;

                                if not v1687.IsFlagGuard and (v1687.Humanoid and (not v1687._downUntil and v1687._formationCatchup ~= true)) then
                                    local v1691 = v1688 or v1687.Humanoid.WalkSpeed;

                                    if (v1687.WeaponState == u237.WEAPON_RELOAD_IDLE and true or v1687.WeaponState == u237.WEAPON_RELOAD) and GameSettings.RELOAD_WALK_SPEED_MULT > 0 then
                                        v1691 = v1691 / GameSettings.RELOAD_WALK_SPEED_MULT;
                                    end;

                                    v1683 = v1683 + v1691;
                                    v1682 = v1682 + 1;
                                end;
                            end;
                        end;
                    end;

                    local v1692 = GameSettings.IsFlaglessClass(v1666.classKey) and v1681 > 0 and v1680 / v1681;

                    if not v1692 then
                        if v1668 > 0 then
                            v1692 = v1667 / v1668 or nil;
                        else
                            v1692 = nil;
                        end;
                    end;

                    v1666._cachedCenter = v1692;

                    if v1671 > 0 then
                        v1666._lineCenter = v1670 / v1671;
                        v1666._lastValidLineCenter = v1666._lineCenter;
                    else
                        v1666._lineCenter = v1666._lastValidLineCenter or v1666._cachedCenter or v1666.anchorCF and v1666.anchorCF.Position;
                    end;

                    local v1693, v1694, v1695, v1696 = NWBCombatRules.lineGeometry(v1671, v1673, v1674, v1675, v1676, v1669);

                    if v1693 then
                        v1693 = Vector3.new(v1693, 0, v1694);
                    end;

                    if v1693 and v1666._liveLineAxis then
                        local v1697 = v1693:Dot(v1666._liveLineAxis);

                        if math.abs(v1697) < 0.99 then
                            v1666._stationarySince = nil;
                        end;
                    end;

                    v1666._liveLineAxis = v1693;
                    v1666._liveLineWidth = v1695;
                    v1666._liveLineDepth = v1696;
                    v1666._liveLineGeometryAt = os_clock_ret;
                    v1666._stationarySince = NWBCombatRules.stationarySince(v1666._stationarySince, os_clock_ret, v1671, v1677);
                    v1666._stationaryLineCount = v1671;
                    v1666._cachedCount = v1668;
                    v1666._rankerCount = v1681;
                    v1666._averageMorale = v1668 > 0 and (v1678 / v1668 or 100) or 100;
                    v1666._averageSuppression = v1668 > 0 and v1679 / v1668 or 0;
                    v1666._meleeContactCount = v1684;
                    v1666._rankerWalkSpeed = v1682 > 0 and v1683 / v1682 or GameSettings.WALK_SPEED;
                    v1666._moraleState = classifyMoraleState(v1666._averageMorale, v1666._averageSuppression);
                    local flagState = v1666.flagState;
                    local v1698 = flagState and flagState.holderNpcId and activeNpcs[flagState.holderNpcId];
                    local v1699 = isLiveFlagCarrierNpc(v1698) and v1698;
                    local v1700 = v1699 and v1699.Root.Position or (flagState and flagState.isDropped and flagState.worldPos or (v1686 or v1666._cachedCenter));

                    if v1699 then
                        v1685 = flagState.holderNpcId or v1685;
                    end;

                    rememberFlagCarrierPosition(v1666, v1700, v1685);
                    v1666._flagAnchor = v1666._lastSafeFlagPosition or v1700;
                    u555(v1666);

                    for _, v3 in ipairs(v1666.slots) do
                        local v1701 = activeNpcs[v3];

                        if v1701 and (v1701.IsFlagGuard or v1701.IsFlagBearer) then
                            u313(v1701);
                        end;
                    end;
                end;
            end;
        end;

        local v1702 = NWBConfig.FlagStacking or {};
        local v1703 = tonumber(v1702.MinimumFlagDistance) or 0;
        local math_max_ret3 = math.max(0, v1703);
        local v1704 = tonumber(v1702.MaximumSeparationOffset) or 0;
        local math_max_ret4 = math.max(0, v1704);

        if math_max_ret3 > 0 and math_max_ret4 > 0 then
            local v1705 = {};

            for i, v in pairs(companies) do
                local v1706 = i;

                for i2, v2 in pairs(v) do
                    local flagState = v2.flagState;
                    local v1707 = not flagState or not (flagState.isDropped or flagState.isEnemyHeld) and not flagState.isFriendlyHeld;

                    if not GameSettings.IsFlaglessClass(v2.classKey) and (v1707 and (v2._flagAnchor and not (v2.isBroken or ((v2.tickets or 0) <= 0 or ((v2._rankerCount or 0) <= 0 or (v2._flagDetached or not (v2._lineCenter and (v1706.Team and not v1706.Neutral)))))))) then
                        local v1708 = v2;
                        local v1709 = i2;
                        local v1710 = false;
                        local v1711 = nil;

                        for _, v3 in ipairs(v2.slots or {}) do
                            local v1712 = activeNpcs[v3];

                            if v1712 and (v1712.IsFlagBearer and (v1712.Health > 0 and (not v1712._dying and (v1712.Root and (v1712.Root.Parent and not (v1712._isEnemyFlagCarrier or (v1712._friendlyFlagCarrier or v1712._pendingCompanySpawn))))))) then
                                v1711 = v1712.Root.Position;
                                v1710 = true;
                                break;
                            end;
                        end;

                        if v1710 then
                            table.insert(v1705, {
                                at = v1711,
                                player = v1706,
                                team = v1706.Team,
                                companyIndex = v1709,
                                comp = v1708
                            });
                        end;
                    end;
                end;
            end;

            for i = 1, #v1705 - 1 do
                local v1713 = v1705[i];
                local _ = i;

                for i2 = i + 1, #v1705 do
                    local v1714 = v1705[i2];
                    local v1715;

                    if v1713.team == nil or (v1713.team ~= v1714.team or (v1713.player == v1714.player or (math.abs(v1713.at.Y - v1714.at.Y) >= 7 or (v1713.comp._lineCenter - v1714.comp._lineCenter).Magnitude >= math_max_ret3 * 1.65))) then
                        v1715 = i2;
                    else
                        local v1716 = v1713.at - v1714.at;
                        local Vector3_new_ret = Vector3.new(v1716.X, 0, v1716.Z);
                        local Magnitude = Vector3_new_ret.Magnitude;

                        if Magnitude < math_max_ret3 then
                            local v1717;

                            if Magnitude > 0.05 then
                                v1717 = Vector3_new_ret.Unit;
                            else
                                local math_rad_ret = math.rad((v1713.player.UserId + v1713.companyIndex * 31) % 360);
                                local math_cos_ret = math.cos(math_rad_ret);
                                local math_sin_ret = math.sin(math_rad_ret);
                                v1717 = Vector3.new(math_cos_ret, 0, math_sin_ret);
                            end;

                            local math_min_ret = math.min((math_max_ret3 - Magnitude) * 0.5, math_max_ret4);
                            local comp = v1713.comp;
                            comp._flagStackOffset = comp._flagStackOffset + v1717 * math_min_ret;
                            local comp2 = v1714.comp;
                            comp2._flagStackOffset = comp2._flagStackOffset - v1717 * math_min_ret;
                            v1713.comp._flagStacked = true;
                            v1714.comp._flagStacked = true;
                            local comp3 = v1713.comp;
                            comp3._flagStackCount = comp3._flagStackCount + 1;
                            local comp4 = v1714.comp;
                            comp4._flagStackCount = comp4._flagStackCount + 1;
                            v1715 = i2;
                        else
                            v1715 = i2;
                        end;
                    end;
                end;
            end;

            for _, v in ipairs(v1705) do
                local _flagStackOffset = v.comp._flagStackOffset;

                if v.comp._flagStacked then
                    if math_max_ret4 < _flagStackOffset.Magnitude then
                        _flagStackOffset = _flagStackOffset.Unit * math_max_ret4;
                    end;

                    v.comp._flagStackOffset = v.comp._previousSpacing:Lerp(_flagStackOffset, 0.5);
                end;
            end;
        end;

        local v1718 = 0;

        for i, v in pairs(companies) do
            local v1719 = i;

            for i2, v2 in pairs(v) do
                v1718 = v1718 + 1;

                if (v1718 - 1) % math_max_ret2 == math_max_ret - 1 then
                    updatePreferredEnemyCompany(v1719, v2);
                    updateMeleeAdvantage(v1719, v2);

                    if v2._chargeLine or v2._chargeVolley then
                        u219.stepChargeVolley(v1719, i2, v2);
                    end;

                    local v1720 = maintainCompanyFormation(v2);
                    local v1721 = v2.isBroken and "BROKEN" or (v2._moraleState == "ROUTING" and "ROUTING" or (v2.isMelee and "CHARGING" or (v1720 < 0.65 and "REFORMING" or ((v2._nearestEnemyDistance or (1 / 0)) <= GameSettings.COMBAT_RANGE and "ENGAGING" or "HOLDING"))));
                    v2._tacticalState = v1721;
                    local v1722 = "NWB_Company" .. tostring(i2) .. "_";

                    if v1719:GetAttribute(v1722 .. "AIState") ~= v1721 then
                        v1719:SetAttribute(v1722 .. "AIState", v1721);
                    end;

                    local v1723 = v2._meleeAdvantageState or "";
                    local v1724 = v2._meleePhase or "";
                    local v1725 = math.clamp(v2._meleePressure or 0, -1, 1) * 100;
                    local math_round_ret = math.round(v1725);

                    if v1719:GetAttribute(v1722 .. "MeleeState") ~= v1723 then
                        v1719:SetAttribute(v1722 .. "MeleeState", v1723);
                    end;

                    if v1719:GetAttribute(v1722 .. "MeleePressure") ~= math_round_ret then
                        v1719:SetAttribute(v1722 .. "MeleePressure", math_round_ret);
                    end;

                    if v1719:GetAttribute(v1722 .. "MeleePhase") ~= v1724 then
                        v1719:SetAttribute(v1722 .. "MeleePhase", v1724);
                    end;

                    local math_floor_ret = math.floor(v1720 * 100 + 0.5);

                    if v1719:GetAttribute(v1722 .. "Cohesion") ~= math_floor_ret then
                        v1719:SetAttribute(v1722 .. "Cohesion", math_floor_ret);
                    end;

                    local v1726 = v2._flagStacked and (math.max(2, v2._flagStackCount or 2) or 0) or 0;

                    if v1719:GetAttribute(v1722 .. "StackedUnits") ~= v1726 then
                        v1719:SetAttribute(v1722 .. "StackedUnits", v1726);
                    end;

                    if GameSettings.IsFlaglessClass(v2.classKey) then
                        if (v2._nextFloatingMarkerAt or 0) <= os_clock_ret then
                            v2._nextFloatingMarkerAt = os_clock_ret + 0.5;
                            u794(v1719, i2);
                        end;
                    elseif (v2._nextFieldReturnAt or 0) <= os_clock_ret then
                        u219.refreshFieldReturn(v1719, i2, v2, os_clock_ret);
                    end;
                end;
            end;
        end;

        refreshObjectiveSupportStatus();
        local os_clock_ret2 = os.clock();

        if u5 and u371 <= os_clock_ret2 then
            u371 = os_clock_ret2 + 0.5;

            local function set(p1727, p1728, p1729) -- Line: 8720
                if p1727:GetAttribute(p1728) ~= p1729 then
                    p1727:SetAttribute(p1728, p1729);
                end;
            end;

            local v1730 = {};

            for i, v in pairs(companies) do
                local v1731 = i;

                for i2, v2 in pairs(v) do
                    local v1732 = i2;

                    for _, v3 in ipairs(v2.slots or {}) do
                        local v1733 = activeNpcs[v3];

                        if v1733 and (v1733.Health > 0 and (not v1733._dying and (v1733.Root and (v1733.Role == u237.ROLE_MUSIC_NORMAL or v1733.Role == u237.ROLE_MUSIC_DRUM)))) then
                            local Team = v1731.Team;

                            if Team then
                                local v1734 = v1730[Team];

                                if not v1734 then
                                    v1734 = {};
                                    v1730[Team] = v1734;
                                end;

                                local UserId = v1731.UserId;
                                local v1735 = tostring(v1733.Role);
                                local v1736 = {
                                    userId = UserId,
                                    companyIndex = v1732,
                                    role = v1735,
                                    position = v1733.Root.Position,
                                    signature = tostring(UserId) .. ":" .. tostring(v1732) .. ":" .. v1735
                                };
                                table.insert(v1734, v1736);
                            end;

                            break;
                        end;
                    end;
                end;
            end;

            local v1737 = tonumber(GameSettings.MUSICIAN_AURA_RADIUS) or 0;
            local math_max_ret5 = math.max(0, v1737);
            local v1738 = next(v1730) ~= nil;

            for i, v in pairs(companies) do
                local v1739;

                if v1738 then
                    v1739 = v1730[i.Team];
                else
                    v1739 = v1738;
                end;

                local v1740 = i;

                for i2, v2 in pairs(v) do
                    local v1741 = v2._cachedCenter or v2.anchorCF and v2.anchorCF.Position;
                    local v1742 = nil;
                    local v1743 = (1 / 0);
                    local v1744, v1745;

                    if v1739 and (v1741 and math_max_ret5 > 0) then
                        v1744 = i2;
                        v1745 = v2;

                        for _, v3 in ipairs(v1739) do
                            local Magnitude = (v3.position - v1741).Magnitude;

                            if Magnitude <= math_max_ret5 and Magnitude < v1743 then
                                v1742 = v3;
                                v1743 = Magnitude;
                            end;
                        end;
                    else
                        v1744 = i2;
                        v1745 = v2;
                    end;

                    v1745._musicianAuraActive = v1742 ~= nil;
                    local v1746 = "NWB_Company" .. tostring(v1744) .. "_MusicianAura";
                    local v1747 = v1746 .. "Active";
                    local v1748 = v1742 ~= nil;

                    if v1740:GetAttribute(v1747) ~= v1748 then
                        v1740:SetAttribute(v1747, v1748);
                    end;

                    local v1749 = v1746 .. "SourceUserId";
                    local v1750 = v1742 and (v1742.userId or 0) or 0;

                    if v1740:GetAttribute(v1749) ~= v1750 then
                        v1740:SetAttribute(v1749, v1750);
                    end;

                    local v1751 = v1746 .. "SourceCompany";
                    local v1752 = v1742 and (v1742.companyIndex or 0) or 0;

                    if v1740:GetAttribute(v1751) ~= v1752 then
                        v1740:SetAttribute(v1751, v1752);
                    end;

                    local v1753 = v1746 .. "SourceRole";
                    local v1754 = v1742 and (v1742.role or "") or "";

                    if v1740:GetAttribute(v1753) ~= v1754 then
                        v1740:SetAttribute(v1753, v1754);
                    end;

                    local v1755 = v1746 .. "Type";
                    local v1756 = v1742 and "MORALE_RELOAD" or "";

                    if v1740:GetAttribute(v1755) ~= v1756 then
                        v1740:SetAttribute(v1755, v1756);
                    end;

                    local v1757 = v1746 .. "Range";

                    if v1740:GetAttribute(v1757) ~= math_max_ret5 then
                        v1740:SetAttribute(v1757, math_max_ret5);
                    end;

                    local v1758 = v1746 .. "StackingRule";

                    if v1740:GetAttribute(v1758) ~= "HIGHEST_SINGLE_SOURCE" then
                        v1740:SetAttribute(v1758, "HIGHEST_SINGLE_SOURCE");
                    end;

                    local v1759 = v1746 .. "ExpiresAt";
                    local v1760 = v1742 and workspace:GetServerTimeNow() + 1.5 or 0;

                    if v1740:GetAttribute(v1759) ~= v1760 then
                        v1740:SetAttribute(v1759, v1760);
                    end;

                    local v1761 = v1746 .. "MoralePercent";
                    local v1762 = v1742 and math.floor(((GameSettings.MUSICIAN_AURA_MORALE_MULT or 1) - 1) * 100 + 0.5) or 0;

                    if v1740:GetAttribute(v1761) ~= v1762 then
                        v1740:SetAttribute(v1761, v1762);
                    end;

                    local v1763 = v1746 .. "ReloadPercent";
                    local v1764 = v1742 and math.floor(((GameSettings.MUSICIAN_AURA_RELOAD_MULT or 1) - 1) * 100 + 0.5) or 0;

                    if v1740:GetAttribute(v1763) ~= v1764 then
                        v1740:SetAttribute(v1763, v1764);
                    end;

                    local v1765 = v1742 and v1742.signature or "0:0:";

                    if v1745._musicianAuraSignature ~= v1765 then
                        v1745._musicianAuraSignature = v1765;
                        local v1766 = tonumber(v1740:GetAttribute(v1746 .. "Revision")) or 0;
                        v1740:SetAttribute(v1746 .. "Revision", math.max(0, v1766) + 1);
                        local v1767 = tonumber(v1740:GetAttribute("NWB_CompanyStateRevision")) or 0;
                        v1740:SetAttribute("NWB_CompanyStateRevision", math.max(0, v1767) + 1);

                        if MatchManager and type(MatchManager.notifyCompanyStateChanged) == "function" then
                            task.defer(MatchManager.notifyCompanyStateChanged, v1740, "MUSICIAN_AURA");
                        end;
                    end;
                end;
            end;
        end;
    end;

    local function syncFlagBearerSpeeds() -- Line: 8815
        -- upvalues: companies (copy), activeNpcs (copy), u237 (copy), GameSettings (ref), u313 (ref)
        for _, v in pairs(companies) do
            for _, v2 in pairs(v) do
                local v1768 = v2;
                local v1769 = 0;
                local v1770 = 0;
                local v1771 = 0;
                local v1772 = 0;
                local v1773 = nil;

                for _, v3 in ipairs(v2.slots) do
                    local v1774 = activeNpcs[v3];

                    if v1774 and (v1774.Model and (v1774.Model.Parent and (v1774.Humanoid and (v1774.Health > 0 and not v1774._dying)))) then
                        if v1774.IsFlagBearer then
                            v1773 = v1774;
                        elseif v1774.Role == u237.ROLE_RANKER and not (v1774._downUntil or (v1774.IsFlagGuard or (v1774._goingForFlag or (v1774._isEnemyFlagCarrier or v1774._friendlyFlagCarrier)))) then
                            local WalkSpeed = v1774.Humanoid.WalkSpeed;

                            if not (v1768.isMelee or (v1774._formationCatchup == true or (v1774.WeaponState ~= u237.WEAPON_RELOAD_IDLE and v1774.WeaponState ~= u237.WEAPON_RELOAD or GameSettings.RELOAD_WALK_SPEED_MULT <= 0))) then
                                WalkSpeed = WalkSpeed / GameSettings.RELOAD_WALK_SPEED_MULT;
                            end;

                            v1771 = v1771 + WalkSpeed;
                            v1772 = v1772 + 1;

                            if v1774._formationCatchup ~= true then
                                v1769 = v1769 + WalkSpeed;
                                v1770 = v1770 + 1;
                            end;
                        end;
                    end;
                end;

                if v1770 > 0 then
                    v1768._rankerWalkSpeed = v1769 / v1770;
                end;

                if v1772 > 0 then
                    local v1775 = v1771 / v1772;
                    v1768._flagFollowWalkSpeed = v1775;

                    if v1773 and not v1773._downUntil then
                        v1773.Humanoid.WalkSpeed = v1775;
                    end;
                else
                    v1768._flagFollowWalkSpeed = nil;

                    if v1773 then
                        u313(v1773);
                    end;
                end;
            end;
        end;
    end;

    local function stepMountedRecovery(u1776, u1777, u1778, p1779, p1780) -- Line: 8868
        -- upvalues: GameSettings (ref), advanceBrokenRecoveryTimer (copy), u1191 (ref), Players (ref), companies (copy), u219 (copy), MatchManager (copy), collectObjectiveSupport (copy), u794 (ref)
        if (u1778.rushTimer or 0) > 0 or (u1778._overrunScheduled or u1778._flagReturnAttempt) then
            return;
        end;

        local ServerTimeNow = workspace:GetServerTimeNow();
        local v1781 = GameSettings.RiderRegroupDeadline(u1778, ServerTimeNow);

        if v1781 then
            v1781 = v1781 <= ServerTimeNow;
        end;

        local v1782 = not u1778._scatterCommitted and advanceBrokenRecoveryTimer(u1776, u1777, u1778, p1779, p1780);

        if v1782 then
            u1191(u1776, u1777);

            return;
        end;

        if u1778.isBroken and (v1781 or u1778._scatterCommitted) then
            local _spawnGeneration = u1778._spawnGeneration;
            local game2 = workspace:FindFirstChild("game");

            if not game2 or (workspace:GetAttribute("MapLoading") or (u1776.Parent ~= Players or u1776:GetAttribute("IsSpectator") == true)) then
                return;
            end;

            local v1783 = not u1778._scatterCommitted;
            u1778._scatterCommitted = true;
            u1778._overrunScheduled = true;
            task.defer(function() -- Line: 8886
                -- upvalues: companies (ref), u1776 (copy), u1777 (copy), u1778 (copy), _spawnGeneration (copy), game2 (copy), Players (ref), u219 (ref)
                if not (companies[u1776] and (companies[u1776][u1777] == u1778 and (u1778._spawnGeneration == _spawnGeneration and u1778._overrunScheduled))) then
                    return;
                end;

                if workspace:FindFirstChild("game") == game2 and not (workspace:GetAttribute("MapLoading") or (u1776.Parent ~= Players or u1776:GetAttribute("IsSpectator") == true)) then
                    u219.respawnAfterOverrun(u1776);

                    return;
                end;

                u1778._overrunScheduled = nil;
            end);

            if v1783 then
                MatchManager.onCompanyScatter(u1776, u1777, u1778.lastAttackerPlayer, u1778.lastAttackerCompIdx, (collectObjectiveSupport(u1778, u1778.lastAttackerPlayer, u1778.lastAttackerCompIdx, nil)));
            end;
        else
            u1778._rallyUi = (u1778._rallyUi or 0) - p1779;

            if u1778._rallyUi <= 0 then
                u1778._rallyUi = 0.35;
                u794(u1776, u1777);
            end;
        end;
    end;

    local function processTickets(p1784) -- Line: 8909
        -- upvalues: MatchManager (copy), companies (copy), u219 (copy), activeNpcs (copy), u313 (ref), u794 (ref), u312 (ref), stepMountedRecovery (copy), u739 (ref), GameSettings (ref), getHeldCompanyFlagPosition (copy), advanceBrokenRecoveryTimer (copy), u1191 (ref), u232 (ref), NWBConfig (ref), isAlmostBrokenRecoveryBlocked (copy), registerBrokenFlagRecoveryPressure (copy), StrengthStatus (copy)
        local State = MatchManager.getState();
        local os_clock_ret = os.clock();

        for i, v in pairs(companies) do
            local v1785 = i;

            for i2, v2 in pairs(v) do
                local v1786 = v2.rushTimer or 0;
                local v1787 = v2.classKey == "Artillery";

                if v1787 or State.stage == "MATCH" then
                    local v1788;

                    if v1786 > 0 and u219.stepRushClock(v2, p1784, os_clock_ret) then
                        v2.strengthRate = 0;
                        v2.strengthReason = "STEADY";
                        v1788 = v2;

                        for _, v3 in ipairs(v2.slots or {}) do
                            local v1789 = activeNpcs[v3];

                            if v1789 then
                                u313(v1789);
                            end;
                        end;

                        u794(v1785, i2);

                        if not v1787 and #v1788.slots == 0 then
                            v1788._emptyRushEnded = true;
                        end;
                    else
                        v1788 = v2;
                    end;

                    if v1787 and (v1788.rushTimer <= 0 and u219.scatterArtilleryCompany) and (v1788._artilleryRushGunLoss or v1788.isBroken or v1786 > 0 and #(v1788.slots or {}) == 0) then
                        u219.scatterArtilleryCompany(v1785, nil, "Broken artillery crew depleted");
                    end;
                else
                    v2._rushEnds = nil;
                end;
            end;
        end;

        if State.stage ~= "MATCH" then
            for i, v in pairs(companies) do
                local v1790 = i;

                for i2, v2 in pairs(v) do
                    if v2.classKey == "Artillery" then
                        u312(v1790, i2);
                    elseif not (v2.classKey ~= "Cavalry" or State.stage ~= "WAITING" and State.stage ~= "INTERMISSION" or workspace:GetAttribute("MapLoading")) then
                        if v2.isBroken then
                            stepMountedRecovery(v1790, i2, v2, p1784, u739(v1790, i2));
                        elseif v2._emptyRally then
                            u219.replaceEmptyCavalry(v1790, i2, v2);
                        else
                            u312(v1790, i2);
                        end;
                    end;
                end;
            end;

            return;
        end;

        for i, v in pairs(companies) do
            local u1791 = i;

            for i2, v2 in pairs(v) do
                if not v2._flagReturnAttempt then
                    local v1792 = u739(u1791, i2);
                    local v1793 = nil;
                    local v1794 = nil;

                    if not v2.isBroken and (v2.rushTimer or 0) <= 0 then
                        if (v2.momentumTimer or 0) <= 0 then
                            v1793 = v1792;
                        end;
                    end;

                    local flagState = v2.flagState;
                    local v1795 = GameSettings.IsFlaglessClass(v2.classKey) or getHeldCompanyFlagPosition(u1791, i2, v2) ~= nil;
                    local v1796 = v2.slots and (#v2.slots or 0) or 0;

                    if (v2.rushTimer or 0) > 0 and (v2.classKey ~= "Artillery" and (v2.isBroken or (v2.tickets or 0) <= 0)) then
                        v2.isBroken = false;
                        v2._breakKills = nil;
                        v2.brokenTimer = 0;
                        v2._rallyUntil = nil;
                        local v1797;

                        if v2 then
                            v1797 = v2.classKey;
                        else
                            v1797 = v2;
                        end;

                        v2.tickets = GameSettings.GetClassMaxTickets(v1797);
                        v2._strengthBandAccum = 0;
                        u794(u1791, i2);
                    end;

                    local v1798, v1799, v1800, v1801, v1802, v1803, v1804, v1805, v1806, v1807, v1808, v1809, v1810, v1811;

                    if v2._emptyRushEnded then
                        v2._emptyRushEnded = nil;

                        if v1796 ~= 0 or (v2.classKey == "Cavalry" or (v2.classKey == "FieldCommander" or flagState and (flagState.isDropped or (flagState.isEnemyHeld or flagState.isFriendlyHeld)))) or (v2._overrunScheduled or not u219.respawnAfterOverrun) then
                            if v2.classKey == "Cavalry" and v2.isBroken then
                                stepMountedRecovery(u1791, i2, v2, p1784, v1792);
                            elseif v1796 == 0 and (v2.classKey == "Cavalry" and v2._emptyRally) then
                                u219.replaceEmptyCavalry(u1791, i2, v2);
                            elseif v1796 == 0 then
                                if v2.isBroken and advanceBrokenRecoveryTimer(u1791, i2, v2, p1784, v1792) and (flagState and (flagState.isFriendlyHeld and flagState.holderNpcId) or GameSettings.IsFlaglessClass(v2.classKey)) then
                                    u1191(u1791, i2);
                                end;

                                if v2.isBroken and (v2.flagState and (v2.flagState.isFriendlyHeld and (companies[u1791] and companies[u1791][i2] == v2))) then
                                    v2.uiUpdateAccum = (v2.uiUpdateAccum or 0) + p1784;

                                    if v2.uiUpdateAccum >= 0.5 then
                                        v2.uiUpdateAccum = 0;
                                        u794(u1791, i2);
                                    end;
                                end;

                                if v2.respawnQueue and #v2.respawnQueue > 0 then
                                    u312(u1791, i2);
                                end;
                            else
                                if workspace:GetAttribute("MatchStage") == "MATCH" and not (v2.isBroken or ((v2.chantTimer or 0) > 0 or ((v2.rushTimer or 0) > 0 or u232 and (v2.momentumTimer or 0) > 0))) then
                                    v2._secondsWithoutChant = (v2._secondsWithoutChant or 0) + p1784;
                                else
                                    v2._secondsWithoutChant = 0;
                                end;

                                if (v2.chantTimer or 0) > 0 then
                                    v2.chantTimer = math.max(0, v2.chantTimer - p1784);
                                end;

                                if u232 and (v2.momentumTimer or 0) > 0 then
                                    v1798 = v2.momentumTimer;
                                    v2.momentumTimer = math.max(0, v2.momentumTimer - p1784);

                                    if v2.momentumTimer <= 0 and v1798 > 0 then
                                        v1799 = v2;
                                        v1800 = i2;

                                        for _, v3 in ipairs(v2.slots) do
                                            v1801 = activeNpcs[v3];

                                            if v1801 then
                                                u313(v1801);
                                            end;
                                        end;

                                        u794(u1791, v1800);
                                    else
                                        v1800 = i2;
                                        v1799 = v2;
                                    end;
                                elseif u232 or (v2.momentumTimer or 0) <= 0 then
                                    v1800 = i2;
                                    v1799 = v2;
                                else
                                    v2.momentumTimer = 0;
                                    v1800 = i2;
                                    v1799 = v2;
                                end;

                                if v1799.isBroken then
                                    v1799.strengthRate = 0;
                                    v1799.strengthReason = "BROKEN";

                                    if advanceBrokenRecoveryTimer(u1791, v1800, v1799, p1784, v1792) then
                                        u1191(u1791, v1800);
                                    end;
                                else
                                    if (v1799.rushTimer or 0) > 0 then
                                        v1802 = GameSettings.GetClassMaxTickets;

                                        if v1799 then
                                            v1803 = v1799.classKey;
                                        else
                                            v1803 = v1799;
                                        end;

                                        v1804 = v1802(v1803);

                                        if v1799.tickets ~= v1804 then
                                            v1799.tickets = v1804;
                                            v1799._strengthBandAccum = 0;
                                            u794(u1791, v1800);
                                        end;
                                    end;

                                    v1805, v1806 = u219.csRecovery(v1799, v1792 or (v1799._nearestEnemyDistance or (1 / 0)) <= NWBConfig.CompanyStrength.SafeRecoveryBonusDistance, u1791);

                                    if not v1795 then
                                        v1805 = 0;
                                        v1806 = "RESCUE FLAG";
                                    end;

                                    if v1799._flagStacked == true and (not v1799.isBroken and (v1799.rushTimer or 0) <= 0) then
                                        v1807 = -(tonumber((NWBConfig.FlagStacking or {}).PassiveLossPerSecond) or 0.35);
                                        v1805 = math.min(v1805, v1807);
                                        v1806 = "FLAG STACKING";
                                    end;

                                    if v1805 < 0 then
                                        if (v1799.rushTimer or 0) > 0 then
                                            v1805 = 0;
                                        elseif u232 and (v1799.momentumTimer or 0) > 0 then
                                            v1805 = v1805 * NWBConfig.Momentum.LossMultiplier;
                                        end;
                                    end;

                                    if (v1799.rushTimer or 0) <= 0 and (v1799._unansweredChargeUntil or 0) > os.clock() then
                                        v1805 = math.min(v1805, NWBConfig.CompanyStrength.UnansweredChargeLossRate or -18);
                                        v1806 = "CHARGE IMPACT";
                                    end;

                                    if (v1799.rushTimer or 0) <= 0 and (v1799._screenBreakthroughUntil or 0) > os.clock() then
                                        v1805 = math.min(v1805, NWBConfig.Melee.ScreenInterceptionStrengthLossRate or -4.5);
                                        v1806 = "SCREENED CHARGE";
                                    end;

                                    if v1799._brokenFlagRecoveryBlocks then
                                        isAlmostBrokenRecoveryBlocked(v1799);
                                    end;

                                    if (v1799.rushTimer or 0) > 0 then
                                        v1805 = 0;
                                        v1806 = "RUSH";
                                    elseif v1805 > 0 and v1799.tickets >= GameSettings.GetClassMaxTickets(v1799.classKey) then
                                        v1805 = 0;
                                        v1806 = "READY";
                                    end;

                                    if v1805 == 0 then
                                        v1799._strengthBandAccum = 0;
                                    end;

                                    if v1799.classKey == "Cavalry" and v1805 < 0 then
                                        v1805 = v1805 * 1.15;
                                    end;

                                    v1808 = v1805 > 0 and 1 or (v1805 < 0 and -1 or 0);

                                    if v1808 ~= 0 and (v1799._lastStrengthRateSign ~= nil and v1808 ~= v1799._lastStrengthRateSign) then
                                        v1799._strengthBandAccum = 0;
                                    end;

                                    if v1808 ~= 0 then
                                        v1799._lastStrengthRateSign = v1808;
                                    end;

                                    v1799.strengthReason = v1806;
                                    v1799.strengthRate = v1805;
                                    v1799._strengthBandAccum = (v1799._strengthBandAccum or 0) + v1805 * p1784;
                                    v1809 = 0;

                                    if v1799._strengthBandAccum >= 1 then
                                        v1809 = math.floor(v1799._strengthBandAccum);
                                    elseif v1799._strengthBandAccum <= -1 then
                                        v1809 = math.ceil(v1799._strengthBandAccum);
                                    end;

                                    if (v1799.rushTimer or 0) > 0 then
                                        v1799._strengthBandAccum = 0;
                                        v1809 = 0;
                                    end;

                                    if v1809 ~= 0 then
                                        v1799._strengthBandAccum = v1799._strengthBandAccum - v1809;
                                        v1810 = v1799.tickets or 0;
                                        v1811 = GameSettings.GetClassMaxTickets(v1799.classKey);
                                        v1799.tickets = math.clamp(v1810 + v1809, 0, v1811);

                                        if v1799.tickets <= 0 and v1810 > 0 then
                                            v1799.isBroken = true;
                                            v1799.brokenTimer = GameSettings.BROKEN_RECOVERY_TIME;
                                            v1799._recoveryTickAt = os.clock();
                                            v1799._recoveryWasBlocked = nil;
                                            v1799.brokenBroadcastAccum = 0;
                                            registerBrokenFlagRecoveryPressure(u1791, v1800, v1799.lastAttackerPlayer, v1799.lastAttackerCompIdx);
                                            u219.creditBreak(u1791, v1800, v1799, v1799.lastAttackerPlayer, v1799.lastAttackerCompIdx);
                                        end;

                                        if v1799.tickets ~= v1810 then
                                            u794(u1791, v1800, nil, nil, nil, v1793);

                                            if v1793 == nil then
                                                v1794 = false;
                                            else
                                                v1794 = not v1799.isBroken;
                                            end;
                                        end;
                                    end;

                                    if v1799.respawnQueue and #v1799.respawnQueue > 0 then
                                        u312(u1791, v1800);
                                        v1794 = false;
                                        v1793 = nil;
                                    end;
                                end;

                                v1799.uiUpdateAccum = (v1799.uiUpdateAccum or 0) + p1784;

                                if v1799.uiUpdateAccum >= 0.5 then
                                    v1799.uiUpdateAccum = 0;

                                    if not (v1794 or GameSettings.IsFlaglessClass(v1799.classKey)) then
                                        u794(u1791, v1800, nil, nil, nil, v1793);
                                    end;

                                    StrengthStatus:FireClient(u1791, v1800, v1799.strengthReason or "STEADY", v1799.strengthRate or 0, v1799._moraleState or "STEADY", v1799._avgSuppression or 0, v1799._flagGuardCount or 0);
                                end;
                            end;
                        else
                            v2._overrunScheduled = true;
                            task.defer(function() -- Line: 8995
                                -- upvalues: companies (ref), u1791 (copy), i2 (copy), v2 (copy), u219 (ref)
                                if companies[u1791] and (companies[u1791][i2] == v2 and (v2._overrunScheduled and (#v2.slots == 0 and (v2.rushTimer or 0) <= 0))) then
                                    u219.respawnAfterOverrun(u1791);

                                    return;
                                end;

                                v2._overrunScheduled = nil;
                            end);
                        end;
                    elseif v2.classKey == "Cavalry" and v2.isBroken then
                        stepMountedRecovery(u1791, i2, v2, p1784, v1792);
                    elseif v1796 == 0 and (v2.classKey == "Cavalry" and v2._emptyRally) then
                        u219.replaceEmptyCavalry(u1791, i2, v2);
                    elseif v1796 == 0 then
                        if v2.isBroken and advanceBrokenRecoveryTimer(u1791, i2, v2, p1784, v1792) and (flagState and (flagState.isFriendlyHeld and flagState.holderNpcId) or GameSettings.IsFlaglessClass(v2.classKey)) then
                            u1191(u1791, i2);
                        end;

                        if v2.isBroken and (v2.flagState and (v2.flagState.isFriendlyHeld and (companies[u1791] and companies[u1791][i2] == v2))) then
                            v2.uiUpdateAccum = (v2.uiUpdateAccum or 0) + p1784;

                            if v2.uiUpdateAccum >= 0.5 then
                                v2.uiUpdateAccum = 0;
                                u794(u1791, i2);
                            end;
                        end;

                        if v2.respawnQueue and #v2.respawnQueue > 0 then
                            u312(u1791, i2);
                        end;
                    else
                        if workspace:GetAttribute("MatchStage") == "MATCH" and not (v2.isBroken or ((v2.chantTimer or 0) > 0 or ((v2.rushTimer or 0) > 0 or u232 and (v2.momentumTimer or 0) > 0))) then
                            v2._secondsWithoutChant = (v2._secondsWithoutChant or 0) + p1784;
                        else
                            v2._secondsWithoutChant = 0;
                        end;

                        if (v2.chantTimer or 0) > 0 then
                            v2.chantTimer = math.max(0, v2.chantTimer - p1784);
                        end;

                        if u232 and (v2.momentumTimer or 0) > 0 then
                            v1798 = v2.momentumTimer;
                            v2.momentumTimer = math.max(0, v2.momentumTimer - p1784);

                            if v2.momentumTimer <= 0 and v1798 > 0 then
                                v1799 = v2;
                                v1800 = i2;

                                for _, v3 in ipairs(v2.slots) do
                                    v1801 = activeNpcs[v3];

                                    if v1801 then
                                        u313(v1801);
                                    end;
                                end;

                                u794(u1791, v1800);
                            else
                                v1800 = i2;
                                v1799 = v2;
                            end;
                        elseif u232 or (v2.momentumTimer or 0) <= 0 then
                            v1800 = i2;
                            v1799 = v2;
                        else
                            v2.momentumTimer = 0;
                            v1800 = i2;
                            v1799 = v2;
                        end;

                        if v1799.isBroken then
                            v1799.strengthRate = 0;
                            v1799.strengthReason = "BROKEN";

                            if advanceBrokenRecoveryTimer(u1791, v1800, v1799, p1784, v1792) then
                                u1191(u1791, v1800);
                            end;
                        else
                            if (v1799.rushTimer or 0) > 0 then
                                v1802 = GameSettings.GetClassMaxTickets;

                                if v1799 then
                                    v1803 = v1799.classKey;
                                else
                                    v1803 = v1799;
                                end;

                                v1804 = v1802(v1803);

                                if v1799.tickets ~= v1804 then
                                    v1799.tickets = v1804;
                                    v1799._strengthBandAccum = 0;
                                    u794(u1791, v1800);
                                end;
                            end;

                            v1805, v1806 = u219.csRecovery(v1799, v1792 or (v1799._nearestEnemyDistance or (1 / 0)) <= NWBConfig.CompanyStrength.SafeRecoveryBonusDistance, u1791);

                            if not v1795 then
                                v1805 = 0;
                                v1806 = "RESCUE FLAG";
                            end;

                            if v1799._flagStacked == true and (not v1799.isBroken and (v1799.rushTimer or 0) <= 0) then
                                v1807 = -(tonumber((NWBConfig.FlagStacking or {}).PassiveLossPerSecond) or 0.35);
                                v1805 = math.min(v1805, v1807);
                                v1806 = "FLAG STACKING";
                            end;

                            if v1805 < 0 then
                                if (v1799.rushTimer or 0) > 0 then
                                    v1805 = 0;
                                elseif u232 and (v1799.momentumTimer or 0) > 0 then
                                    v1805 = v1805 * NWBConfig.Momentum.LossMultiplier;
                                end;
                            end;

                            if (v1799.rushTimer or 0) <= 0 and (v1799._unansweredChargeUntil or 0) > os.clock() then
                                v1805 = math.min(v1805, NWBConfig.CompanyStrength.UnansweredChargeLossRate or -18);
                                v1806 = "CHARGE IMPACT";
                            end;

                            if (v1799.rushTimer or 0) <= 0 and (v1799._screenBreakthroughUntil or 0) > os.clock() then
                                v1805 = math.min(v1805, NWBConfig.Melee.ScreenInterceptionStrengthLossRate or -4.5);
                                v1806 = "SCREENED CHARGE";
                            end;

                            if v1799._brokenFlagRecoveryBlocks then
                                isAlmostBrokenRecoveryBlocked(v1799);
                            end;

                            if (v1799.rushTimer or 0) > 0 then
                                v1805 = 0;
                                v1806 = "RUSH";
                            elseif v1805 > 0 and v1799.tickets >= GameSettings.GetClassMaxTickets(v1799.classKey) then
                                v1805 = 0;
                                v1806 = "READY";
                            end;

                            if v1805 == 0 then
                                v1799._strengthBandAccum = 0;
                            end;

                            if v1799.classKey == "Cavalry" and v1805 < 0 then
                                v1805 = v1805 * 1.15;
                            end;

                            v1808 = v1805 > 0 and 1 or (v1805 < 0 and -1 or 0);

                            if v1808 ~= 0 and (v1799._lastStrengthRateSign ~= nil and v1808 ~= v1799._lastStrengthRateSign) then
                                v1799._strengthBandAccum = 0;
                            end;

                            if v1808 ~= 0 then
                                v1799._lastStrengthRateSign = v1808;
                            end;

                            v1799.strengthReason = v1806;
                            v1799.strengthRate = v1805;
                            v1799._strengthBandAccum = (v1799._strengthBandAccum or 0) + v1805 * p1784;
                            v1809 = 0;

                            if v1799._strengthBandAccum >= 1 then
                                v1809 = math.floor(v1799._strengthBandAccum);
                            elseif v1799._strengthBandAccum <= -1 then
                                v1809 = math.ceil(v1799._strengthBandAccum);
                            end;

                            if (v1799.rushTimer or 0) > 0 then
                                v1799._strengthBandAccum = 0;
                                v1809 = 0;
                            end;

                            if v1809 ~= 0 then
                                v1799._strengthBandAccum = v1799._strengthBandAccum - v1809;
                                v1810 = v1799.tickets or 0;
                                v1811 = GameSettings.GetClassMaxTickets(v1799.classKey);
                                v1799.tickets = math.clamp(v1810 + v1809, 0, v1811);

                                if v1799.tickets <= 0 and v1810 > 0 then
                                    v1799.isBroken = true;
                                    v1799.brokenTimer = GameSettings.BROKEN_RECOVERY_TIME;
                                    v1799._recoveryTickAt = os.clock();
                                    v1799._recoveryWasBlocked = nil;
                                    v1799.brokenBroadcastAccum = 0;
                                    registerBrokenFlagRecoveryPressure(u1791, v1800, v1799.lastAttackerPlayer, v1799.lastAttackerCompIdx);
                                    u219.creditBreak(u1791, v1800, v1799, v1799.lastAttackerPlayer, v1799.lastAttackerCompIdx);
                                end;

                                if v1799.tickets ~= v1810 then
                                    u794(u1791, v1800, nil, nil, nil, v1793);

                                    if v1793 == nil then
                                        v1794 = false;
                                    else
                                        v1794 = not v1799.isBroken;
                                    end;
                                end;
                            end;

                            if v1799.respawnQueue and #v1799.respawnQueue > 0 then
                                u312(u1791, v1800);
                                v1794 = false;
                                v1793 = nil;
                            end;
                        end;

                        v1799.uiUpdateAccum = (v1799.uiUpdateAccum or 0) + p1784;

                        if v1799.uiUpdateAccum >= 0.5 then
                            v1799.uiUpdateAccum = 0;

                            if not (v1794 or GameSettings.IsFlaglessClass(v1799.classKey)) then
                                u794(u1791, v1800, nil, nil, nil, v1793);
                            end;

                            StrengthStatus:FireClient(u1791, v1800, v1799.strengthReason or "STEADY", v1799.strengthRate or 0, v1799._moraleState or "STEADY", v1799._avgSuppression or 0, v1799._flagGuardCount or 0);
                        end;
                    end;
                end;
            end;
        end;
    end;

    local function isValidMeleeTarget(p1812, p1813) -- Line: 9199
        -- upvalues: activeNpcs (copy)
        local v1814 = p1813 and p1813.ShortId;

        if v1814 then
            if activeNpcs[p1813.ShortId] == p1813 and p1813.Health > 0 then
                v1814 = p1813.Root and (p1813.Model and p1813.Model.Parent) and p1813.TeamName ~= p1812.TeamName;
            else
                v1814 = false;
            end;
        end;

        return v1814;
    end;

    local function getMeleeFormationIndex(p1815, p1816) -- Line: 9210
        -- upvalues: activeNpcs (copy), shouldProtectFlag (copy)
        local v1817 = 0;
        local v1818 = nil;

        for _, v in ipairs(p1816.slots) do
            local v1819 = activeNpcs[v];

            if v1819 and (v1819.Health > 0 and not (v1819.IsFlagBearer or (v1819._goingForFlag or (v1819._isEnemyFlagCarrier or (v1819._friendlyFlagCarrier or v1819.IsFlagGuard and shouldProtectFlag(p1816)))))) then
                v1817 = v1817 + 1;
                v1819._meleeFormationIndex = v1817;

                if v1819 == p1815 then
                    v1818 = v1817;
                end;
            end;
        end;

        p1816._meleeFormationCapacity = v1817;

        return v1818, v1817;
    end;

    local function getMeleeBearerRearOffset(p1820, p1821) -- Line: 9234
        -- upvalues: activeNpcs (copy), NWBConfig (ref)
        local v1822 = p1820._lineCenter or p1820._cachedCenter;
        local v1823 = {};

        if v1822 and (p1821 and p1821.Magnitude > 0.01) then
            for _, v in ipairs(p1820.slots) do
                local v1824 = activeNpcs[v];

                if v1824 and (v1824.Root and (v1824.Health > 0 and not (v1824.IsFlagBearer or v1824.IsFlagGuard))) then
                    local v1825 = -(v1824.Root.Position - v1822):Dot(p1821.Unit);

                    if v1825 > 0 then
                        table.insert(v1823, v1825);
                    end;
                end;
            end;
        end;

        table.sort(v1823);
        local v1826;

        if #v1823 > 0 then
            local math_ceil_ret = math.ceil(#v1823 * 0.8);
            v1826 = v1823[math.clamp(math_ceil_ret, 1, #v1823)] or 0;
        else
            v1826 = 0;
        end;

        local math_max_ret = math.max(NWBConfig.FlagGuard.ChargeFollowOffset, v1826 + (NWBConfig.FlagGuard.BlobRearClearance or 2.5));

        return math.min(math_max_ret, NWBConfig.FlagGuard.MaximumChargeFollowOffset or math_max_ret);
    end;

    local function getSelectedMeleeTargetCenter(p1827) -- Line: 9269
        if p1827 then
            return p1827._lineCenter or p1827._cachedCenter;
        end;

        return nil;
    end;

    local function findCompanyOwnerByUserId(p1828) -- Line: 9276
        -- upvalues: Players (ref), companies (copy)
        if p1828 == nil then
            return nil;
        end;

        local PlayerByUserId = Players:GetPlayerByUserId(p1828);

        if PlayerByUserId then
            return PlayerByUserId;
        end;

        for i, v in pairs(companies) do
            if type(v) == "table" and (type(i) ~= "Instance" and i.UserId == p1828) then
                return i;
            end;
        end;

        return nil;
    end;

    local function resolveMeleeTargetCompany(p1829, p1830) -- Line: 9288
        -- upvalues: resolveDebugMeleeCompany (copy), findCompanyOwnerByUserId (copy), companies (copy), NWBConfig (ref)
        if p1830.meleeDebugTargetIndex ~= nil then
            local v1831 = resolveDebugMeleeCompany and resolveDebugMeleeCompany(p1829, p1830.meleeDebugTargetIndex);
            local v1832;

            if v1831 then
                v1832 = v1831._lineCenter or v1831._cachedCenter;
            else
                v1832 = nil;
            end;

            if not (v1831 and (v1832 and (v1831.slots and #v1831.slots > 0))) then
                p1830._isChasingBrokenCompany = nil;

                return nil;
            end;

            p1830._meleeLastTargetCenter = v1832;
            p1830._isChasingBrokenCompany = nil;

            return v1831;
        end;

        local v1833 = p1830.meleeTargetPlayer or findCompanyOwnerByUserId(p1830.meleeTargetOwnerUserId);
        local meleeTargetCompIdx = p1830.meleeTargetCompIdx;
        local v1834;

        if v1833 then
            v1834 = companies[v1833];
        else
            v1834 = v1833;
        end;

        local v1835 = v1834 and (meleeTargetCompIdx and v1834[meleeTargetCompIdx]) or nil;
        local v1836;

        if v1835 then
            v1836 = v1835._lineCenter or v1835._cachedCenter;
        else
            v1836 = nil;
        end;

        local v1837;

        if p1830 then
            v1837 = p1830._lineCenter or p1830._cachedCenter or p1830.anchorCF and p1830.anchorCF.Position;
        else
            v1837 = p1830;
        end;

        local v1838;

        if v1835 then
            v1838 = v1835.isBroken == true;
        else
            v1838 = v1835;
        end;

        local v1839 = v1838 and p1830._meleeTargetLocked;

        if v1839 then
            if v1835._cachedCount == 0 then
                v1839 = false;
            elseif v1835.classKey == "Cavalry" then
                v1839 = true;
            elseif p1830.classKey == "Cavalry" then
                v1839 = p1830._mountedOrderTarget == v1835;
            else
                v1839 = false;
            end;
        end;

        local v1840;

        if v1838 then
            if v1837 then
                if v1836 then
                    v1840 = (v1836 - v1837).Magnitude <= NWBConfig.Melee.BrokenCompanyChaseDistance;
                else
                    v1840 = v1836;
                end;
            else
                v1840 = v1837;
            end;
        else
            v1840 = v1838;
        end;

        local v1841 = v1836 and v1835.slots;

        if v1841 then
            if #v1835.slots > 0 then
                if not v1838 or (v1839 or v1840) then
                    if p1829 == v1833 then
                        v1840 = false;
                    else
                        local Team = p1829.Team;
                        v1840 = not Team or Team ~= v1833.Team;
                    end;
                end;
            else
                v1840 = false;
            end;
        else
            v1840 = v1841;
        end;

        if v1840 then
            p1830._meleeLastTargetCenter = v1836;
            p1830._isChasingBrokenCompany = v1838 or nil;

            return v1835;
        end;

        p1830._isChasingBrokenCompany = nil;

        if v1838 then
            p1830._meleeLastTargetCenter = v1837;
        end;

        return nil;
    end;

    local function getMeleeFormationSlot(p1842, p1843, p1844) -- Line: 9344
        -- upvalues: getMeleeFormationIndex (copy), NWBConfig (ref), activeNpcs (copy), GameSettings (ref)
        local v1845;

        if p1843 then
            v1845 = p1843._lineCenter or p1843._cachedCenter;
        else
            v1845 = p1843;
        end;

        local v1846;

        if p1844 then
            v1846 = p1844._lineCenter or p1844._cachedCenter;
        else
            v1846 = nil;
        end;

        if not v1846 then
            if p1843 then
                v1846 = p1843._meleeLastTargetCenter;
            else
                v1846 = p1843;
            end;
        end;

        if not (v1845 and v1846) then
            return nil;
        end;

        if p1844 then
            p1843._meleeLastTargetCenter = v1846;
        end;

        local v1847 = v1846 - v1845;
        local Vector3_new_ret = Vector3.new(v1847.X, 0, v1847.Z);

        if Vector3_new_ret.Magnitude < 0.1 then
            local v1848 = p1843.anchorCF and (p1843.anchorCF.LookVector or Vector3.new(0, 0, -1)) or Vector3.new(0, 0, -1);
            Vector3_new_ret = Vector3.new(v1848.X, 0, v1848.Z);
        end;

        if Vector3_new_ret.Magnitude < 0.1 then
            return nil;
        end;

        local Unit = Vector3_new_ret.Unit;
        local v1849, v1850 = getMeleeFormationIndex(p1842, p1843);

        if not v1849 or v1850 <= 0 then
            return nil;
        end;

        local v1851;

        if p1844 then
            if p1843.meleeDebugTargetIndex == nil then
                local CompanyOwner = p1842.CompanyOwner;
                local meleeTargetPlayer = p1843.meleeTargetPlayer;
                local v1852;

                if CompanyOwner == meleeTargetPlayer then
                    v1852 = false;
                else
                    local Team = CompanyOwner.Team;
                    v1852 = not Team or Team ~= meleeTargetPlayer.Team;
                end;

                v1851 = v1852 and p1844.isMelee;

                if v1851 then
                    if p1844.meleeTargetPlayer == p1842.CompanyOwner then
                        v1851 = p1844.meleeTargetCompIdx == p1842.CompanyIndex;
                    else
                        v1851 = false;
                    end;
                end;
            else
                v1851 = false;
            end;
        else
            v1851 = p1844;
        end;

        local v1853;

        if v1851 then
            v1853 = (v1845 + v1846) * 0.5 - Unit * (NWBConfig.Melee.MeetingSeparation * 0.5);
        else
            v1853 = v1846 - Unit * NWBConfig.Melee.MeetingSeparation;
        end;

        local Vector3_new_ret2 = Vector3.new(-Unit.Z, 0, Unit.X);
        local math_clamp_ret = math.clamp(p1843.files or NWBConfig.Melee.FormationFiles, 1, v1850);
        local math_min_ret = math.min(NWBConfig.Melee.FormationFiles, math_clamp_ret, v1850);
        local math_floor_ret = math.floor((v1849 - 1) / math_min_ret);
        local v1854 = math_floor_ret * math_min_ret;
        local math_min_ret2 = math.min(math_min_ret, v1850 - v1854);
        local v1855 = (v1849 - v1854 - 1 - (math_min_ret2 - 1) * 0.5) * NWBConfig.Melee.FormationSpacing;
        local v1856 = math_floor_ret * NWBConfig.Melee.FormationDepth;
        p1842.RegimentFacing = Unit;
        local v1857 = v1853 + Vector3_new_ret2 * v1855 - Unit * v1856;
        local v1858 = (1 / 0);
        local v1859 = nil;

        for _, v in ipairs(p1844 and p1844.slots or {}) do
            local v1860 = activeNpcs[v];
            local v1861 = v1860 and v1860.ShortId;

            if v1861 then
                if activeNpcs[v1860.ShortId] == v1860 and v1860.Health > 0 then
                    v1861 = v1860.Root and (v1860.Model and v1860.Model.Parent) and v1860.TeamName ~= p1842.TeamName;
                else
                    v1861 = false;
                end;
            end;

            if v1861 then
                local v1862 = v1857 - v1860.Root.Position;
                local Magnitude = Vector3.new(v1862.X, 0, v1862.Z).Magnitude;

                if Magnitude < v1858 then
                    v1859 = v1860;
                    v1858 = Magnitude;
                end;
            end;
        end;

        local v1863 = NWBConfig.Melee.FormationLeash + GameSettings.MELEE_ENGAGE_RANGE - 1;

        if v1859 and v1863 < v1858 then
            local v1864 = v1857 - v1859.Root.Position;
            local v1865 = v1859.Root.Position + Vector3.new(v1864.X, 0, v1864.Z).Unit * v1863;
            v1857 = Vector3.new(v1865.X, v1857.Y, v1865.Z);
        end;

        return v1857, v1851, Unit;
    end;

    local function moveToMeleePosition(p1866, p1867, p1868, p1869) -- Line: 9416
        -- upvalues: scheduleNavigationProbe (ref), steerMounted (ref), moveNpcTo (ref)
        if not p1867 then
            return;
        end;

        local v1870 = p1866._usingPathfinder and p1866._pathTarget or p1866._moveTarget;

        if not (p1868 or (not v1870 or (p1869 or 2) < (v1870 - p1867).Magnitude)) then
            return;
        end;

        if p1866._usingPathfinder and v1870 then
            return;
        end;

        if not (p1866._moveTarget and (not p1866._usingPathfinder and p1866.Humanoid)) then
            moveNpcTo(p1866, p1867);

            return;
        end;

        p1866._moveTarget = p1867;
        p1866._moveLastGoalDistance = (p1866.Root.Position - p1867).Magnitude;

        if p1866.ClassKey ~= "Cavalry" then
            p1866._moveLastRefresh = os.clock();
            p1866.Humanoid:MoveTo(p1867);

            return;
        end;

        local _navigationProbeEntry = p1866._navigationProbeEntry;

        if _navigationProbeEntry and _navigationProbeEntry.token == p1866._moveToken then
            _navigationProbeEntry.target = p1867;
        elseif not _navigationProbeEntry then
            p1866._moveObstacleProbeAt = os.clock() + 0.12 + (p1866.ShortId or 0) % 6 * 0.025;
            scheduleNavigationProbe(p1866);
        end;

        p1866._ridingStraight = false;
        steerMounted(p1866, p1867, os.clock());
    end;

    local function getMeleeApproachPosition(p1871, p1872, p1873) -- Line: 9454
        -- upvalues: NWBConfig (ref), clampMeleeContactPosition (copy)
        local v1874 = p1872.Root.Position - (p1873 or p1871.Root.Position);
        local Vector3_new_ret = Vector3.new(v1874.X, 0, v1874.Z);

        if Vector3_new_ret.Magnitude < 0.01 then
            return p1872.Root.Position;
        end;

        local Unit = Vector3_new_ret.Unit;
        local Vector3_new_ret2 = Vector3.new(-Unit.Z, 0, Unit.X);
        local v1875 = clampMeleeContactPosition(p1871, p1872, p1872.Root.Position - Unit * NWBConfig.Melee.AttackRingForwardOffset + Vector3_new_ret2 * NWBConfig.Melee.AttackRingSideOffset * ((p1871._meleeClaimIndex or 1) % 2 == 1 and -1 or 1), Unit);

        if not p1873 then
            return v1875;
        end;

        local v1876 = v1875 - p1873;
        local Vector3_new_ret3 = Vector3.new(v1876.X, 0, v1876.Z);

        if Vector3_new_ret3.Magnitude > NWBConfig.Melee.FormationLeash then
            v1875 = p1873 + Vector3_new_ret3.Unit * NWBConfig.Melee.FormationLeash;
        end;

        return clampMeleeContactPosition(p1871, p1872, v1875, Unit);
    end;

    local function getMeleeBlobMotionPosition(p1877, p1878, p1879, p1880) -- Line: 9479
        -- upvalues: getMeleeApproachPosition (copy), NWBConfig (ref), clampMeleeContactPosition (copy)
        local v1881 = getMeleeApproachPosition(p1877, p1878, p1879);

        if not p1879 then
            return v1881;
        end;

        local os_clock_ret = os.clock();
        local v1882 = (p1877.ShortId or 0) % 23 / 23 * 3.141592653589793 * 2;

        if not p1880 or p1880.Magnitude < 0.01 then
            local v1883 = p1878.Root.Position - p1877.Root.Position;
            p1880 = Vector3.new(v1883.X, 0, v1883.Z);
        end;

        if p1880.Magnitude < 0.01 then
            return v1881;
        end;

        local Unit = p1880.Unit;
        local Vector3_new_ret = Vector3.new(-Unit.Z, 0, Unit.X);
        local v1884 = math.sin(os_clock_ret * NWBConfig.Melee.ContactStrafeSpeed + v1882) * NWBConfig.Melee.ContactSideMovement;
        local v1885 = math.sin(os_clock_ret * NWBConfig.Melee.ContactSurgeSpeed + v1882 * 0.65) * NWBConfig.Melee.ContactForwardMovement;
        local v1886 = clampMeleeContactPosition(p1877, p1878, v1881 + Vector3_new_ret * v1884 + Unit * v1885, Unit);
        local v1887 = v1886 - p1879;
        local Vector3_new_ret2 = Vector3.new(v1887.X, 0, v1887.Z);

        if Vector3_new_ret2.Magnitude > NWBConfig.Melee.FormationLeash then
            v1886 = p1879 + Vector3_new_ret2.Unit * NWBConfig.Melee.FormationLeash;
        end;

        return clampMeleeContactPosition(p1877, p1878, v1886, Unit);
    end;

    local function maintainMeleeBlobMotion(p1888, p1889, p1890, p1891, p1892) -- Line: 9516
        -- upvalues: NWBConfig (ref), moveToMeleePosition (copy), getMeleeBlobMotionPosition (copy)
        if not (p1889 and (p1889.Root and p1890)) then
            return;
        end;

        p1888._meleeContactMoveAccum = (p1888._meleeContactMoveAccum or 0) + p1892;

        if p1888._meleeContactMoveAccum < NWBConfig.Melee.ContactMotionInterval then
            return;
        end;

        p1888._meleeContactMoveAccum = 0;
        moveToMeleePosition(p1888, getMeleeBlobMotionPosition(p1888, p1889, p1890, p1891), true);

        if p1888.Humanoid then
            p1888.Humanoid.AutoRotate = false;
        end;

        if p1891 and (p1891.Magnitude > 0.01 and p1888.Root) then
            local Unit = Vector3.new(p1891.X, 0, p1891.Z).Unit;
            p1888.RegimentFacing = Unit;
            local Position = p1888.Root.Position;
            p1888.Root.CFrame = CFrame.lookAt(Position, Position + Unit);
        end;
    end;

    local function findNearestEnemyCenter(u1893, p1894) -- Line: 9540
        -- upvalues: forEachNpcInRadius (copy)
        local os_clock_ret = os.clock();

        if p1894 and (p1894._meleeFallbackCenterAt and os_clock_ret < p1894._meleeFallbackCenterAt) then
            return p1894._meleeFallbackCenter;
        end;

        local v1895 = p1894 and (p1894._lineCenter or p1894._cachedCenter) or u1893 and u1893.Root and u1893.Root.Position;
        local v1896;

        if v1895 then
            if u1893 then
                u1893 = u1893.TeamName;
            end;

            local u1897 = nil;
            local u1898 = 300;
            forEachNpcInRadius(v1895, 300, function(p1899, p1900) -- Line: 9553
                -- upvalues: u1893 (copy), u1898 (ref), u1897 (ref)
                if p1899.TeamName ~= u1893 and (p1899.Health > 0 and (p1899.Root and not p1899._dying)) then
                    local Magnitude = p1900.Magnitude;

                    if Magnitude < u1898 then
                        u1897 = p1899.Root.Position;
                        u1898 = Magnitude;
                    end;
                end;
            end, false, u1893, true);
            v1896 = u1897;
        else
            v1896 = nil;
        end;

        if p1894 then
            p1894._meleeFallbackCenter = v1896;
            p1894._meleeFallbackCenterAt = os_clock_ret + 0.4;
        end;

        return v1896;
    end;

    local function getMeleeLockedTargetCenter(p1901, p1902) -- Line: 9570
        -- upvalues: resolveDebugMeleeCompany (copy), findCompanyOwnerByUserId (copy), companies (copy), findNearestEnemyCenter (copy)
        if not p1902 then
            return nil;
        end;

        local meleeDebugTargetIndex = p1902.meleeDebugTargetIndex;

        if meleeDebugTargetIndex ~= nil then
            local v1903 = resolveDebugMeleeCompany and resolveDebugMeleeCompany(p1901.CompanyOwner, meleeDebugTargetIndex);

            if v1903 then
                return v1903._lineCenter or v1903._cachedCenter;
            end;

            return nil;
        end;

        local v1904 = p1902.meleeTargetPlayer or findCompanyOwnerByUserId(p1902.meleeTargetOwnerUserId);
        local meleeTargetCompIdx = p1902.meleeTargetCompIdx;

        if v1904 then
            v1904 = companies[v1904];
        end;

        local v1905 = v1904 and (meleeTargetCompIdx and v1904[meleeTargetCompIdx]) or nil;

        if p1902.classKey == "Cavalry" then
            if v1905 then
                return v1905._lineCenter or v1905._cachedCenter;
            end;

            return nil;
        end;

        local v1906;

        if v1905 then
            v1906 = v1905._lineCenter or v1905._cachedCenter;
        else
            v1906 = nil;
        end;

        return v1906 or findNearestEnemyCenter(p1901, p1902);
    end;

    local function getMeleeEllipsePhase(p1907) -- Line: 9587
        -- upvalues: NWBConfig (ref)
        local v1908 = NWBConfig.Melee.AttackCooldown or 1;

        return v1908 <= 0 and 0 or math.clamp((p1907.MeleeAttackCooldown or 0) / v1908, 0, 1);
    end;

    local function getCompanyCoordination(p1909) -- Line: 9593
        -- upvalues: NWBConfig (ref), activeNpcs (copy)
        local Steering = NWBConfig.Melee.Steering;

        if not (p1909 and Steering) then
            return 0.5;
        end;

        local os_clock_ret = os.clock();

        if p1909._coordinationAt and os_clock_ret < p1909._coordinationAt then
            return p1909._coordination;
        end;

        local v1910 = tonumber(Steering.CoordinationRadius) or 14;
        local v1911 = tonumber(Steering.CoordinationReference) or 30;
        local v1912 = p1909._lineCenter or p1909._cachedCenter;
        local v1913 = 0;

        if v1912 then
            for _, v in ipairs(p1909.slots or {}) do
                local v1914 = activeNpcs[v];

                if v1914 and (v1914.Root and not (v1914.IsFlagBearer or ((v1914.Health or 0) <= 0 or v1914._dying))) then
                    local v1915 = v1914.Root.Position - v1912;

                    if Vector3.new(v1915.X, 0, v1915.Z).Magnitude <= v1910 then
                        v1913 = v1913 + 1;
                    end;
                end;
            end;
        end;

        local v1916 = v1911 > 0 and (math.clamp(v1913 / v1911, 0, 1) or 1) or 1;
        p1909._coordination = v1916;
        p1909._coordinationCount = v1913;
        p1909._coordinationAt = os_clock_ret + (tonumber(Steering.CoordinationRefreshInterval) or 0.25);

        return v1916;
    end;

    local function getMeleeSeparation(u1917, p1918) -- Line: 9625
        -- upvalues: NWBConfig (ref), forEachNpcInRadius (copy)
        local Steering = NWBConfig.Melee.Steering;

        if not (Steering and u1917.Root) then
            return Vector3.new(0, 0, 0);
        end;

        local os_clock_ret = os.clock();

        if u1917._meleeSeparationAt and os_clock_ret < u1917._meleeSeparationAt then
            return u1917._meleeSeparation;
        end;

        local u1919 = tonumber(Steering.SeparationRadius) or 3.4;
        local u1920 = Vector3.new(0, 0, 0);
        forEachNpcInRadius(p1918, u1919, function(p1921, p1922) -- Line: 9634
            -- upvalues: u1917 (copy), u1919 (copy), u1920 (ref)
            if p1921 == u1917 or (p1921.Health <= 0 or (p1921._dying or not p1921.Root)) then
                return;
            end;

            local v1923 = p1922 * Vector3.new(-1, 0, -1);
            local Magnitude = v1923.Magnitude;

            if Magnitude > 0.001 and Magnitude < u1919 then
                u1920 = u1920 + v1923 / Magnitude * (1 - Magnitude / u1919);
            end;
        end, "spacing", nil, true);
        u1917._meleeSeparation = u1920;
        u1917._meleeSeparationAt = os_clock_ret + (tonumber(Steering.SeparationRefreshInterval) or 0.2);

        return u1920;
    end;

    local function getMeleeAdvanceVelocity(p1924, p1925, p1926, p1927, p1928) -- Line: 9647
        -- upvalues: NWBConfig (ref), getMeleeLockedTargetCenter (copy), MeleeSteering (ref), getMeleeSeparation (copy), getCompanyCoordination (copy)
        local Steering = NWBConfig.Melee.Steering;

        if not (Steering and p1924.Root) then
            return nil;
        end;

        local v1929 = p1925 and (p1925._lineCenter or p1925._cachedCenter);

        if not v1929 then
            if p1925 and p1925.anchorCF then
                v1929 = p1925.anchorCF.Position or p1927;
            else
                v1929 = p1927;
            end;
        end;

        local v1930;

        if p1926 then
            v1930 = p1926._lineCenter or p1926._cachedCenter;
        else
            v1930 = nil;
        end;

        local v1931 = v1930 or (getMeleeLockedTargetCenter(p1924, p1925) or p1928);

        if not v1931 then
            return nil;
        end;

        local v1932 = NWBConfig.Melee.AttackCooldown or 1;

        return MeleeSteering.computeVelocity(p1927, v1929, v1931, p1928, v1932 <= 0 and 0 or math.clamp((p1924.MeleeAttackCooldown or 0) / v1932, 0, 1), getMeleeSeparation(p1924, p1927), (p1924.ShortId or 0) % 2 == 0 and 1 or -1, getCompanyCoordination(p1926), Steering);
    end;

    local function getMeleeSteeringDestination(p1933, p1934, p1935, p1936) -- Line: 9672
        -- upvalues: NWBConfig (ref), clampMeleeContactPosition (copy)
        local Steering = NWBConfig.Melee.Steering;

        if not (Steering and p1934) then
            return nil;
        end;

        if p1934.Magnitude <= 0.001 then
            return nil;
        end;

        local Unit = p1934.Unit;
        local v1937 = Steering.SideBias or 0;

        if v1937 > 0 then
            Unit = (Unit + Vector3.new(-Unit.Z, 0, Unit.X) * (v1937 * ((p1933.ShortId or 0) % 17 / 17 * 2 - 1))).Unit;
        end;

        local v1938 = p1933.Root.Position + Unit * (Steering.Lookahead or 4);
        local Vector3_new_ret = Vector3.new(v1938.X, p1933.Root.Position.Y, v1938.Z);

        if p1935 and p1935.Root then
            Vector3_new_ret = clampMeleeContactPosition(p1933, p1935, Vector3_new_ret, p1936);
        end;

        return Vector3_new_ret;
    end;

    local function pursueMeleeOpponent(u1939, p1940, p1941, p1942, p1943) -- Line: 9694
        -- upvalues: NWBConfig (ref), getMeleeAdvanceVelocity (copy), getMeleeLockedTargetCenter (copy), u237 (copy), activeNpcs (copy), GameSettings (ref), clampMeleeContactPosition (copy), u17 (ref), rideBearing (ref)
        local Steering = NWBConfig.Melee.Steering;

        if not (Steering and (u1939.Root and u1939.Humanoid)) then
            if u1939._contactMoveId then
                u1939._contactMoveId = nil;
                u1939._contactMoveAt = nil;
                u1939._contactMove = nil;
            end;

            return;
        end;

        if u1939._usingPathfinder then
            if u1939.Pathfinder and (u1939.Model and u1939.Model.Parent) then
                pcall(function() -- Line: 9703
                    -- upvalues: u1939 (copy)
                    u1939.Pathfinder:Stop();
                end);
            end;

            u1939._doorRoute = nil;
            u1939._usingPathfinder = false;
            u1939._pathTarget = nil;
            u1939._pathOnReached = nil;
            u1939._pathRetryScheduled = nil;
            u1939._pathSegmentTarget = nil;
            u1939._pathProgressPosition = nil;
            u1939._pathObservedRoute = nil;
            u1939._pathObservedIndex = nil;
            u1939._pathWaypointProgressAt = nil;
            u1939._pathProgressDistance = nil;
            u1939._pathProgressAt = nil;
            u1939._pathBestGoalDistance = nil;
            u1939._pathGoalProgressAt = nil;
            u1939._nextPathRetryAt = nil;

            if not (u1939.Root and u1939.Humanoid) then
                if u1939._contactMoveId then
                    u1939._contactMoveId = nil;
                    u1939._contactMoveAt = nil;
                    u1939._contactMove = nil;
                end;

                return;
            end;
        end;

        if u1939._moveTarget then
            u1939._moveTarget = nil;
            u1939._moveOnReached = nil;
        end;

        local _contactMoveId = u1939._contactMoveId;
        local _contactMoveAt = u1939._contactMoveAt;
        local _contactMove = u1939._contactMove;

        if _contactMoveId then
            u1939._contactMoveId = nil;
            u1939._contactMoveAt = nil;
            u1939._contactMove = nil;
        end;

        local Position = u1939.Root.Position;
        local MeleeTarget = u1939.MeleeTarget;
        local v1944;

        if MeleeTarget and MeleeTarget.Root then
            v1944 = MeleeTarget.Root.Position or nil;
        else
            v1944 = nil;
        end;

        local v1945 = getMeleeAdvanceVelocity(u1939, p1940, p1941, Position, v1944);
        local v1946 = v1945 and (math.clamp(v1945.Magnitude, 0, 1) or 0) or 0;
        local v1947;

        if v1945 and v1946 > 0.001 then
            u1939._skirmRejoinToken = nil;
            v1947 = v1945.Unit;
        else
            local v1948 = v1944 or getMeleeLockedTargetCenter(u1939, p1940);

            if u1939._skirmRejoinToken ~= nil then
                if v1948 or (p1940.classKey ~= "Skirmisher" or not (p1940.isMelee and (not p1940.isBroken and (p1940.lastOrderToken or false) == u1939._skirmRejoinToken))) then
                    u1939._skirmRejoinToken = nil;
                else
                    local v1949 = p1940._lineCenter or p1940._cachedCenter or p1940.anchorCF and p1940.anchorCF.Position;

                    if v1949 and ((v1949 - Position) * Vector3.new(1, 0, 1)).Magnitude > 10 then
                        v1948 = v1949;
                    else
                        u1939._skirmRejoinToken = nil;
                    end;
                end;
            end;

            if not v1948 then
                u1939.Humanoid:Move(Vector3.new(0, 0, 0));

                return;
            end;

            local v1950 = v1948 - Position;
            local Vector3_new_ret = Vector3.new(v1950.X, 0, v1950.Z);

            if Vector3_new_ret.Magnitude <= 0.001 then
                u1939.Humanoid:Move(Vector3.new(0, 0, 0));

                return;
            end;

            v1947 = Vector3_new_ret.Unit;
            v1946 = 1;
        end;

        local v1951;

        if p1943 > 0 and (p1940.isMelee and (p1940.classKey == "line_infantry" and (u1939.Role == u237.ROLE_RANKER and not (u1939.IsFlagGuard or (u1939.IsFlagBearer or (u1939._goingForFlag or (u1939._isEnemyFlagCarrier or (u1939._friendlyFlagCarrier or (u1939._chargeVolley or (u1939._stolenFlagRecoveryHolderId or (u1939._capturedFlagEscortHolderId or p1940.flagState and p1940.flagState.isEnemyHeld))))))))))) and (v1944 and (MeleeTarget.ClassKey ~= "Cavalry" and (activeNpcs[MeleeTarget.ShortId] == MeleeTarget and not (MeleeTarget._dying or ((MeleeTarget.Health or 0) <= 0 or (v1944 - Position).Magnitude > GameSettings.MELEE_ENGAGE_RANGE))))) then
            v1951 = os.clock();

            if _contactMove and (_contactMoveId == MeleeTarget.ShortId and (_contactMoveAt and (_contactMoveAt <= v1951 and v1951 - _contactMoveAt <= 0.35))) then
                local v1952 = _contactMove:Lerp(v1947 * v1946, p1943 / (p1943 + 0.18));
                v1946 = v1952.Magnitude;

                if v1946 <= 0.001 then
                    u1939.Humanoid:Move(Vector3.new(0, 0, 0));

                    return;
                end;

                v1947 = v1952 / v1946;
            end;
        else
            v1951 = nil;
        end;

        local v1953 = Position + v1947 * (Steering.Lookahead or 4);

        if v1944 then
            local v1954 = clampMeleeContactPosition(u1939, MeleeTarget, v1953, p1942, Position, v1944) - Position;
            local Vector3_new_ret = Vector3.new(v1954.X, 0, v1954.Z);
            local Magnitude = Vector3_new_ret.Magnitude;

            if Magnitude <= 0.001 then
                u1939.Humanoid:Move(Vector3.new(0, 0, 0));

                return;
            end;

            v1947 = Vector3_new_ret.Unit;

            if v1951 then
                if MeleeTarget.MeleeTarget == u1939 and (MeleeTarget.ClassKey == "line_infantry" and (MeleeTarget.Role == u237.ROLE_RANKER and not (MeleeTarget.IsFlagGuard or (MeleeTarget.IsFlagBearer or Vector3_new_ret:Dot(v1944 - Position) <= 0)))) then
                    Magnitude = Magnitude * 0.5;
                end;

                local v1955 = Magnitude / math.max(0.01, u1939.Humanoid.WalkSpeed * p1943);
                local math_min_ret = math.min(v1946, v1955);
                u1939._contactMoveId = MeleeTarget.ShortId;
                u1939._contactMoveAt = v1951;
                u1939._contactMove = v1947 * math_min_ret;
                u1939.Humanoid:Move(u1939._contactMove);

                return;
            end;
        end;

        if p1940.classKey == "Cavalry" and (p1941 and p1940._chargeStartedAt) then
            local v1956;

            if p1941 then
                v1956 = p1941._lineCenter or p1941._cachedCenter;
            else
                v1956 = nil;
            end;

            if v1956 then
                v1946 = v1946 * u17.ridingStride(u1939.ShortId, os.clock() - p1940._chargeStartedAt, (v1956 - Position).Magnitude);
            end;
        end;

        if p1940.classKey == "Cavalry" then
            local v1957;
            v1947, v1957 = rideBearing(u1939, v1947, os.clock(), nil);
            v1946 = v1946 * v1957;
        end;

        u1939.Humanoid:Move(v1947 * v1946);
    end;

    local function isMeleeTargetReachable(p1958, p1959) -- Line: 9827
        -- upvalues: NWBConfig (ref), GameSettings (ref)
        if not p1959 then
            return true;
        end;

        local v1960 = p1958 - p1959;

        return Vector3.new(v1960.X, 0, v1960.Z).Magnitude <= NWBConfig.Melee.FormationLeash + GameSettings.MELEE_ENGAGE_RANGE - 0.5;
    end;

    local function isEnemyInTargetCore(p1961, p1962, p1963) -- Line: 9834
        if not p1962 then
            return true;
        end;

        local v1964 = p1961 - p1962;

        return Vector3.new(v1964.X, 0, v1964.Z).Magnitude <= p1963;
    end;

    local function chooseMeleeTarget(u1965, p1966, u1967) -- Line: 9840
        -- upvalues: NWBConfig (ref), forEachNpcInRadius (copy), GameSettings (ref), activeNpcs (copy), u242 (copy), u367 (ref)
        local u1968;

        if p1966 then
            u1968 = p1966._lineCenter or p1966._cachedCenter;
        else
            u1968 = p1966;
        end;

        local v1969 = NWBConfig.Melee.Steering or {};
        local u1970 = tonumber(v1969.TargetCoreRadius) or (tonumber(v1969.LeashRadius) or 10);
        local u1971 = nil;
        local u1972 = nil;
        local MaximumAttackersPerTarget = NWBConfig.Melee.MaximumAttackersPerTarget;
        forEachNpcInRadius(u1965.Root.Position, GameSettings.MELEE_ENGAGE_RANGE, function(p1973, p1974) -- Line: 9851
            -- upvalues: u1972 (ref), u1965 (copy), activeNpcs (ref), u1967 (copy), u1968 (copy), NWBConfig (ref), GameSettings (ref), u1970 (copy), u1971 (ref)
            local Magnitude = p1974.Magnitude;

            if u1972 and u1972 <= Magnitude then
                return;
            end;

            local v1975 = u1965;
            local v1976 = p1973 and p1973.ShortId;

            if v1976 then
                if activeNpcs[p1973.ShortId] == p1973 and p1973.Health > 0 then
                    v1976 = p1973.Root and (p1973.Model and p1973.Model.Parent) and p1973.TeamName ~= v1975.TeamName;
                else
                    v1976 = false;
                end;
            end;

            if not v1976 then
                return;
            end;

            if u1967 or u1968 then
                local Position = p1973.Root.Position;
                local v1977 = u1967;
                local v1978;

                if v1977 then
                    local v1979 = Position - v1977;
                    v1978 = Vector3.new(v1979.X, 0, v1979.Z).Magnitude <= NWBConfig.Melee.FormationLeash + GameSettings.MELEE_ENGAGE_RANGE - 0.5;
                else
                    v1978 = true;
                end;

                if not v1978 then
                    return;
                end;

                local v1980 = u1968;
                local v1981 = u1970;
                local v1982;

                if v1980 then
                    local v1983 = Position - v1980;
                    v1982 = Vector3.new(v1983.X, 0, v1983.Z).Magnitude <= v1981;
                else
                    v1982 = true;
                end;

                if not v1982 then
                    return;
                end;
            end;

            u1971 = p1973;
            u1972 = Magnitude;

            return Magnitude;
        end, "nearest", u1965.TeamName, true, nil, nil, MaximumAttackersPerTarget);

        if u1971 then
            u1965._rememberedMeleeTarget = u1971;
            u242[u1971.ShortId] = u367(u1971.ShortId) + 1;

            return u1971;
        end;

        if not p1966 or #p1966.slots == 0 then
            return nil;
        end;

        local _rememberedMeleeTarget = u1965._rememberedMeleeTarget;

        if _rememberedMeleeTarget then
            local v1984 = _rememberedMeleeTarget and _rememberedMeleeTarget.ShortId;

            if v1984 then
                if activeNpcs[_rememberedMeleeTarget.ShortId] == _rememberedMeleeTarget and _rememberedMeleeTarget.Health > 0 then
                    v1984 = _rememberedMeleeTarget.Root and (_rememberedMeleeTarget.Model and _rememberedMeleeTarget.Model.Parent) and _rememberedMeleeTarget.TeamName ~= u1965.TeamName;
                else
                    v1984 = false;
                end;
            end;

            if v1984 and (u367(_rememberedMeleeTarget.ShortId) < MaximumAttackersPerTarget and table.find(p1966.slots, _rememberedMeleeTarget.ShortId)) then
                local Position = _rememberedMeleeTarget.Root.Position;
                local v1985;

                if u1967 then
                    local v1986 = Position - u1967;
                    v1985 = Vector3.new(v1986.X, 0, v1986.Z).Magnitude <= NWBConfig.Melee.FormationLeash + GameSettings.MELEE_ENGAGE_RANGE - 0.5;
                else
                    v1985 = true;
                end;

                if v1985 then
                    local v1987;

                    if u1968 then
                        local v1988 = Position - u1968;
                        v1987 = Vector3.new(v1988.X, 0, v1988.Z).Magnitude <= u1970;
                    else
                        v1987 = true;
                    end;

                    if v1987 then
                        u242[_rememberedMeleeTarget.ShortId] = u367(_rememberedMeleeTarget.ShortId) + 1;

                        return _rememberedMeleeTarget;
                    end;
                end;
            end;
        end;

        local v1989 = #p1966.slots;
        local math_random_ret = math.random(v1989);
        local v1990 = nil;
        local v1991 = nil;

        for i = 1, v1989 do
            local v1992 = activeNpcs[p1966.slots[(math_random_ret + i - 2) % v1989 + 1]];
            local v1993;

            if v1992 and u367(v1992.ShortId) < MaximumAttackersPerTarget then
                local v1994 = v1992 and v1992.ShortId;

                if v1994 then
                    if activeNpcs[v1992.ShortId] == v1992 and v1992.Health > 0 then
                        v1994 = v1992.Root and (v1992.Model and v1992.Model.Parent) and v1992.TeamName ~= u1965.TeamName;
                    else
                        v1994 = false;
                    end;
                end;

                if v1994 then
                    local Position = v1992.Root.Position;
                    local v1995;

                    if u1967 then
                        local v1996 = Position - u1967;
                        v1995 = Vector3.new(v1996.X, 0, v1996.Z).Magnitude <= NWBConfig.Melee.FormationLeash + GameSettings.MELEE_ENGAGE_RANGE - 0.5;
                    else
                        v1995 = true;
                    end;

                    if v1995 then
                        v1991 = v1991 or v1992;
                        local v1997;

                        if u1968 then
                            local v1998 = Position - u1968;
                            v1997 = Vector3.new(v1998.X, 0, v1998.Z).Magnitude <= u1970;
                        else
                            v1997 = true;
                        end;

                        if v1997 then
                            v1990 = v1992;
                            break;
                        end;

                        v1993 = i;
                    else
                        v1993 = i;
                    end;
                else
                    v1993 = i;
                end;
            else
                v1993 = i;
            end;
        end;

        local v1999 = v1990 or v1991;

        if v1999 then
            u1965._rememberedMeleeTarget = v1999;
            u242[v1999.ShortId] = u367(v1999.ShortId) + 1;
        end;

        return v1999;
    end;

    function u219.canReceiveLineStab(p2000, p2001) -- Line: 9916
        -- upvalues: companies (copy), GameSettings (ref)
        if p2001._pendingCompanySpawn == true then
            return false;
        end;

        local CompanyOwner = p2001.CompanyOwner;

        if p2001._testOwner and (not p2001._testLine.testLive or p2000.CompanyOwner ~= p2001._testOwner) then
            return false;
        end;

        if p2000._testOwner and (not p2000._testLine.testLive or CompanyOwner ~= p2000._testOwner) then
            return false;
        end;

        local v2002 = CompanyOwner and companies[CompanyOwner] and companies[CompanyOwner][p2001.CompanyIndex];

        if not v2002 then
            return true;
        end;

        if v2002._ownerTestInvulnerable == true then
            return false;
        end;

        if (v2002.rushTimer or 0) <= 0 then
            return true;
        end;

        if v2002.classKey == "Artillery" and os.clock() < (v2002.artilleryRecoveryProtectionUntil or 0) then
            return false;
        end;

        return not p2001.IsFlagBearer or GameSettings.IsFlaglessClass(v2002.classKey);
    end;

    local function findMeleeAttackTarget(u2003, p2004, u2005) -- Line: 9929
        -- upvalues: activeNpcs (copy), u219 (copy), forEachNpcInRadius (copy)
        if not (u2003.Root and (p2004 and p2004 > 0)) then
            return nil;
        end;

        local MeleeTarget = u2003.MeleeTarget;
        local v2006 = MeleeTarget and MeleeTarget.ShortId;

        if v2006 then
            if activeNpcs[MeleeTarget.ShortId] == MeleeTarget and MeleeTarget.Health > 0 then
                v2006 = MeleeTarget.Root and (MeleeTarget.Model and MeleeTarget.Model.Parent) and MeleeTarget.TeamName ~= u2003.TeamName;
            else
                v2006 = false;
            end;
        end;

        if v2006 and not (MeleeTarget._dying or ((MeleeTarget.Root.Position - u2003.Root.Position).Magnitude > p2004 or u2005 and not u219.canReceiveLineStab(u2003, MeleeTarget))) then
            return MeleeTarget;
        end;

        local u2007 = nil;
        local u2008 = p2004;
        forEachNpcInRadius(u2003.Root.Position, p2004, function(p2009, p2010) -- Line: 9942
            -- upvalues: u2008 (ref), u2003 (copy), activeNpcs (ref), u2005 (copy), u219 (ref), u2007 (ref)
            local Magnitude = p2010.Magnitude;

            if Magnitude <= u2008 then
                local v2011 = u2003;
                local v2012 = p2009 and p2009.ShortId;

                if v2012 then
                    if activeNpcs[p2009.ShortId] == p2009 and p2009.Health > 0 then
                        v2012 = p2009.Root and (p2009.Model and p2009.Model.Parent) and p2009.TeamName ~= v2011.TeamName;
                    else
                        v2012 = false;
                    end;
                end;

                if v2012 and not (p2009._dying or u2005 and not u219.canReceiveLineStab(u2003, p2009)) then
                    u2007 = p2009;
                    u2008 = Magnitude;

                    return Magnitude;
                end;
            end;
        end, "nearest", u2003.TeamName, true);

        return u2007;
    end;

    local function isMeleeAttackAnim(p2013) -- Line: 9953
        -- upvalues: u237 (copy)
        return p2013 == u237.MELEE_BOT_ATK and true or p2013 == u237.MELEE_UP_ATK;
    end;

    function u219.squareCycle(p2014, p2015) -- Line: 9960
        -- upvalues: activeNpcs (copy), hasLineOfSight (copy), u938 (ref), u237 (copy)
        local os_clock_ret = os.clock();

        if not (p2015.testLive and (p2015.aiEnabled and p2015.fireEnabled)) then
            return;
        end;

        local practiceCompany = p2015.practiceCompany;

        if not (practiceCompany and practiceCompany.slots) then
            return;
        end;

        local v2016 = 46;
        local v2017 = nil;

        for _, v in ipairs(practiceCompany.slots) do
            local v2018 = activeNpcs[v];

            if v2018 and (v2018.CompanyOwner == p2015.testOwner and (v2018.TeamName ~= p2014.TeamName and (v2018.Health > 0 and (v2018.Root and not v2018._dying)))) then
                local Magnitude = (v2018.Root.Position - p2014.Root.Position).Magnitude;

                if Magnitude < v2016 then
                    v2017 = v2018;
                    v2016 = Magnitude;
                end;
            end;
        end;

        if v2017 and (p2015.nextVolley or 0) <= os_clock_ret then
            p2015.volleyAt = os_clock_ret;
            p2015.nextVolley = os_clock_ret + 9;

            if p2015.centerPart and p2015.centerPart.Parent then
                p2015.centerPart:SetAttribute("NWB_Volleys", (p2015.centerPart:GetAttribute("NWB_Volleys") or 0) + 1);
            end;
        end;

        if not p2015.volleyAt then
            return;
        end;

        local v2019 = os_clock_ret - p2015.volleyAt;

        if v2019 <= 0.32 and p2014._squareBeat ~= p2015.volleyAt then
            p2014._squareBeat = p2015.volleyAt;

            if v2017 and hasLineOfSight(p2014, v2017) then
                p2014.WeaponTarget = v2017;
                u938(p2014, u237.WEAPON_FIRE, v2017.Root.Position);
            end;
        else
            if v2019 > 0.45 and p2014.WeaponState == u237.WEAPON_FIRE then
                u938(p2014, u237.WEAPON_RELOAD, nil);

                return;
            end;

            if v2019 >= 8.85 and p2014.WeaponState == u237.WEAPON_RELOAD then
                p2014.HasBullet = true;
                p2014.WeaponTarget = nil;
                u938(p2014, u237.WEAPON_IDLE, nil);
            end;
        end;
    end;

    function u219.rideCue(p2020, p2021) -- Line: 9997
        -- upvalues: sendRelevantCombat (copy), Server (ref)
        sendRelevantCombat(p2020, Server.NpcMeleeState.Fire, p2021);
    end;

    u219.braced = {};
    u219.nextBrace = 0;

    function u219.checkMountedSquares(p2022) -- Line: 10006
        -- upvalues: u219 (copy), companies (copy), RegimentFormation (ref), u17 (ref), activeNpcs (copy)
        if p2022 < u219.nextBrace then
            return;
        end;

        u219.nextBrace = p2022 + 0.05;
        table.clear(u219.braced);

        for i, v in companies do
            local v2023 = i;

            for i2, v2 in v do
                if v2._holdSquare or v2._squareReadyAt then
                    local v2024 = v2.lastOrderCount or math.max(0, #v2.slots - 1);

                    if v2._holdSquare and (v2023.Team and not (v2023.Neutral or (v2.isBroken or (v2.isMelee or not (v2.anchorCF and (#v2.slots >= 4 and (v2024 >= 4 and RegimentFormation.isSquareLayout(v2.ranks, v2.files, v2.classKey)))))))) then
                        if not v2._squareReadyAt then
                            v2._squareReadyAt = p2022 + u17.SQUARE_FORM_SECONDS;
                        end;

                        if p2022 >= v2._squareReadyAt then
                            local v2025 = RegimentFormation.getPreviewSize(v2.ranks, v2024, v2.classKey) * 0.5;
                            local v2026 = v2.anchorCF * CFrame.new(0, 0, v2025);
                            local v2027 = math.min(v2024, #v2.slots) * 0.45;
                            local math_ceil_ret = math.ceil(v2027);
                            local math_max_ret = math.max(4, math_ceil_ret);
                            local v2028 = v2;
                            local v2029 = 0;

                            for _, v3 in v2.slots do
                                local v2030 = activeNpcs[v3];

                                if v2030 and (v2030.Root and (v2030.Health > 0 and not (v2030._dying or (v2030._pendingCompanySpawn or (v2030.IsFlagBearer or (v2030._goingForFlag or (v2030._isEnemyFlagCarrier or v2030._friendlyFlagCarrier))))))) then
                                    local v2031 = v2026:PointToObjectSpace(v2030.Root.Position);
                                    local math_abs_ret = math.abs(v2031.X);
                                    local math_abs_ret2 = math.abs(v2031.Z);
                                    local math_max_ret2 = math.max(math_abs_ret, math_abs_ret2);

                                    if math.abs(v2031.Y) < 7 and math.abs(math_max_ret2 - v2025) <= 4.25 then
                                        v2029 = v2029 + 1;

                                        if math_max_ret <= v2029 then
                                            break;
                                        end;
                                    end;
                                end;
                            end;

                            u17.setSquareBrace(v2023, i2, v2028, math_max_ret <= v2029);

                            if math_max_ret <= v2029 then
                                table.insert(u219.braced, {
                                    frame = v2026,
                                    half = v2025,
                                    team = v2023.Team,
                                    line = v2028
                                });
                            end;
                        end;
                    else
                        u17.resetSquareBrace(v2023, i2, v2);
                    end;
                end;
            end;
        end;

        if #u219.braced == 0 then
            return;
        end;

        for i in companies do
            local Character = i.Character;

            if Character and Character:GetAttribute("NWBCommanderMounted") then
                local HumanoidRootPart = Character:FindFirstChild("HumanoidRootPart");

                if HumanoidRootPart then
                    u219.braceContact(HumanoidRootPart, i, nil);
                end;
            end;
        end;
    end;

    function u219.braceContact(p2032, p2033, p2034) -- Line: 10051
        -- upvalues: u219 (copy), u17 (ref)
        if not (p2033 and (p2033.Team and (not p2033.Neutral and (p2032 and p2032.Parent)))) then
            return false;
        end;

        local Position = p2032.Position;

        for _, v in u219.braced do
            if v.team ~= p2033.Team and u17.squareDefends(v.line, os.clock()) then
                local v2035 = v.half + 2.25;
                local frame = v.frame;

                if (Position - frame.Position).Magnitude <= v2035 * 1.55 + 7 then
                    local v2036 = frame:PointToObjectSpace(Position);
                    local math_abs_ret = math.abs(v2036.X);
                    local math_abs_ret2 = math.abs(v2036.Z);
                    local math_max_ret = math.max(math_abs_ret, math_abs_ret2);

                    if v2035 + 1 >= math_max_ret and math.abs(v2036.Y) <= 8 then
                        local v2037;

                        if math.abs(v2036.X) > math.abs(v2036.Z) then
                            v2037 = Vector3.new(v2036.X < 0 and -1 or 1, 0, 0);
                        else
                            v2037 = Vector3.new(0, 0, v2036.Z < 0 and -1 or 1);
                        end;

                        local v2038 = frame:VectorToWorldSpace(v2037);
                        local AssemblyLinearVelocity = p2032.AssemblyLinearVelocity;
                        local v2039 = AssemblyLinearVelocity:Dot(v2038);

                        if math_max_ret < v2035 then
                            p2032.CFrame = p2032.CFrame + v2038 * math.min(2.25, v2035 - math_max_ret + 0.06);

                            if p2034 then
                                p2034._passPosition = p2032.Position;
                                u219.rideSamples[p2032] = nil;
                            end;
                        end;

                        if v2039 < 0 then
                            p2032.AssemblyLinearVelocity = AssemblyLinearVelocity - v2038 * v2039;
                        end;

                        if p2034 and (p2034.Humanoid and (v2039 < -0.05 or p2034.Humanoid.MoveDirection:Dot(v2038) < -0.05)) then
                            local Vector3_new_ret = Vector3.new(-v2038.Z, 0, v2038.X);
                            p2034.Humanoid:Move((Vector3_new_ret + v2038 * 0.15).Unit, false);

                            return true;
                        end;
                    end;
                end;
            end;
        end;

        return false;
    end;

    function u219.rideThrough(u2040, u2041) -- Line: 10084
        -- upvalues: companies (copy), MatchManager (copy), forEachNpcInRadius (copy), activeNpcs (copy), GameSettings (ref), u219 (copy), hasLineOfSight (copy), u818 (ref), u17 (ref), u237 (copy), u4 (ref), scheduleCasualtyPresentation (copy)
        local CompanyOwner = u2040.CompanyOwner;
        local _testLine = u2040._testLine;
        local u2042;

        if _testLine then
            u2042 = _testLine;
        else
            u2042 = CompanyOwner and companies[CompanyOwner] and companies[CompanyOwner][u2040.CompanyIndex];
        end;

        if not (u2042 and not (u2042.isBroken or (u2040._pendingCompanySpawn or (u2040._dying or _testLine and (_testLine.drill ~= "Riders" or not (u2040._testOwner and (_testLine.testLive and (_testLine.aiEnabled and not _testLine.assembling))))))) and (MatchManager.isBattleActive() and u2040.Root)) then
            u2040._passTime = nil;

            return;
        end;

        local _passPosition = u2040._passPosition;
        local v2043 = u2041 - (u2040._passTime or -1);

        if v2043 < 0.068 then
            return;
        end;

        local Position = u2040.Root.Position;
        u2040._passPosition = Position;
        u2040._passTime = u2041;

        if not _passPosition or v2043 > 0.4 then
            return;
        end;

        local u2044 = (Position - _passPosition) * Vector3.new(1, 0, 1);
        local Magnitude = u2044.Magnitude;
        local v2045 = Magnitude / v2043;

        if v2045 > 68 or Magnitude > 14 then
            return;
        end;

        local u2046;

        if v2045 >= 11 then
            u2046 = (u2040._chargeReady or 0) <= u2041;
        else
            u2046 = false;
        end;

        if not u2046 and u2041 - (u2040._lineNear or -10) > 0.6 then
            return;
        end;

        local u2047;

        if v2045 > 1 then
            u2047 = u2044.Unit;
        else
            u2047 = u2040.Root.CFrame.LookVector;
        end;

        local u2048 = nil;
        local u2049 = nil;
        local u2050 = (1 / 0);
        local u2051 = nil;
        local u2052 = false;
        local u2053;

        if u2046 then
            u2053 = (u2040._nextRaise or 0) <= u2041;
        end;

        local u2054 = not u2046 and (u2041 - (u2040._lineSince or u2041) <= 1.35 and true or u2041 < (u2040._nextCounter or 0));
        local u2055 = (Magnitude + 4) ^ 2 + 20.25;

        local function v2066(p2056, p2057, p2058) -- Line: 10119
            -- upvalues: u2046 (copy), u2055 (copy), u2053 (ref), u2040 (copy), activeNpcs (ref), _testLine (copy), CompanyOwner (copy), companies (ref), u2041 (copy), u2051 (ref), u2054 (copy), u2047 (copy), u2052 (ref), GameSettings (ref), _passPosition (copy), u2044 (copy), u2042 (copy), u2050 (ref), u2048 (ref), u2049 (ref)
            if math.abs(p2057.Y) > 4.5 then
                return;
            end;

            local v2059 = p2057:Dot(p2057);
            local v2060 = v2059 < 51;

            if not (v2060 or u2046 and (u2055 >= v2059 or u2053)) then
                return;
            end;

            local v2061 = u2040;
            local v2062 = p2056 and p2056.ShortId;

            if v2062 then
                if activeNpcs[p2056.ShortId] == p2056 and p2056.Health > 0 then
                    v2062 = p2056.Root and (p2056.Model and p2056.Model.Parent) and p2056.TeamName ~= v2061.TeamName;
                else
                    v2062 = false;
                end;
            end;

            if not v2062 or (p2056._dying or (p2056._pendingCompanySpawn or _testLine and p2056.CompanyOwner ~= u2040._testOwner)) or p2056._testOwner and (p2056._testOwner ~= CompanyOwner or not p2056._testLine.testLive) then
                return;
            end;

            local v2063 = p2056._testLine or p2056.CompanyOwner and companies[p2056.CompanyOwner] and companies[p2056.CompanyOwner][p2056.CompanyIndex];

            if not (v2063 and (v2063.classKey == "line_infantry" or (v2063.classKey == "Skirmisher" or v2063.classKey == "Artillery"))) then
                return;
            end;

            local _riderPass = u2040._riderPass;

            if _riderPass and (_riderPass.ring and (_riderPass.enemy == v2063 and u2041 - _riderPass.tick < 0.35)) then
                return;
            end;

            if v2060 then
                u2051 = p2056;
            end;

            if not u2046 then
                return u2054 and v2060;
            end;

            if u2053 then
                local v2064 = p2057:Dot(u2047);

                if v2064 > 0 and (p2057 - u2047 * v2064).Magnitude < 5 then
                    u2052 = true;
                    u2053 = false;
                end;
            end;

            if u2055 < v2059 or u2041 < (p2056._rideSafeUntil or 0) then
                return;
            end;

            if p2056.IsFlagBearer and (v2063.rushTimer or 0) > 0 then
                return;
            end;

            local v2065 = GameSettings.RideContact(_passPosition, u2044, p2058);

            if v2065 and (u2042.isMelee and p2056.Health <= 80) then
                v2065 = v2065 - 14.1;
            end;

            if v2065 and v2065 < u2050 then
                u2048 = p2056;
                u2049 = v2063;
                u2050 = v2065;
            end;
        end;

        local TeamName = u2040.TeamName;
        local v2067;

        if u2053 then
            v2067 = nil;
        else
            v2067 = not u2046 and 51 or math.max(51, u2055);
        end;

        forEachNpcInRadius(Position, 22, v2066, u2054, TeamName, "ride", v2067);

        if u2051 or u2048 then
            if u2041 - (u2040._lineNear or -10) > 0.6 then
                u2040._lineSince = u2041;
            end;

            u2040._lineNear = u2041;
        end;

        if u2052 and (u2040._nextRaise or 0) <= u2041 then
            u2040._nextRaise = u2041 + 1.2;
            u219.rideCue(u2040, GameSettings.RideCue.Raise);
        end;

        if u2051 and u2041 - u2040._lineSince > 1.35 then
            if (u2040._nextCounter or 0) <= u2041 and hasLineOfSight(u2051, u2040) then
                u2040._nextCounter = u2041 + 1.05;
                u818(u2040, 36, u2051, "MELEE");
            end;

            return;
        end;

        if not u2048 then
            return;
        end;

        local v2068 = u17.squareDefends(u2049, u2041);
        local _riderPass = u2040._riderPass;

        if not v2068 and (u2042.isMelee and (u2042._mountedOrderTarget == u2049 and (_riderPass and not (_riderPass.ring or (_riderPass.enemy ~= u2049 or (u2041 - _riderPass.tick >= 0.35 or (v2045 <= 14 or (v2043 >= 0.32 or (Magnitude > 8 or (u2048.Root.Position - Position).Magnitude > 8.5))))))))) then
            u219.mountedSabre(u2040, u2042, u2049, _riderPass, u2048, u2041, v2045, u2047);

            return;
        end;

        if not hasLineOfSight(u2040, u2048) then
            return;
        end;

        local v2069, v2070 = GameSettings.MountedMatchup(u2042, u2049, v2068, false, true);

        if not v2068 then
            local v2071 = GameSettings.ContactFactor(u2048.RegimentFacing or (u2049.anchorCF and u2049.anchorCF.LookVector or u2048.Root.CFrame.LookVector), u2047);

            if v2071 < 0.73 and (u2048.WeaponState == u237.WEAPON_AIM_IDLE or u2048.WeaponState == u237.WEAPON_FIRE) then
                v2071 = v2071 * 0.65;
            end;

            local math_clamp_ret = math.clamp((v2045 - 13) / 8, 0, 1);
            local math_clamp_ret2 = math.clamp((v2071 - 0.62) / 0.38, 0, 1);
            v2069 = v2069 * (v2071 * (math_clamp_ret * 0.2 + 0.77 - math_clamp_ret2 * 0.19));

            if u2049.classKey == "Skirmisher" then
                v2069 = v2069 * 1.32;
            end;

            if u2048.IsFlagBearer then
                v2069 = v2069 * 1.35;
            end;
        end;

        local math_clamp_ret = math.clamp((u2040.Morale or 100) / 100, 0, 1);
        local v2072;

        if v2068 then
            v2072 = v2069 * (math.clamp(v2045 / 24, 0.6, 1) * (math_clamp_ret * 0.6 + 0.4));
        else
            v2072 = v2069 * (math.clamp(v2045 / 20, 0.7, 1) * (math_clamp_ret * 0.45 + 0.55));
        end;

        local Health = u2048.Health;
        u818(u2048, v2072, u2040, "MELEE", v2068 and 27 or 94);

        if Health <= u2048.Health then
            return;
        end;

        if v2068 then
            v2070 = 2.4;
        elseif u2042.isMelee then
            v2070 = v2070 * 0.54;
        end;

        u2040._chargeReady = u2041 + v2070;
        u2048._rideSafeUntil = u2041 + (v2068 and 2.4 or (u2042.isMelee and 0.34 or 0.55));

        if not v2068 and u2048.Health > 0 then
            u2048._riderPress = u2041 + 4.5;
        end;

        u219.rideCue(u2040, GameSettings.RideCue.Pass);

        if u2040._riderPass and u2040._riderPass.enemy == u2049 then
            u2040._riderPass.strikeAt = u2041;
            u2040._riderPass.strikeDir = u2047;
            u4(u2040);
        end;

        if v2068 then
            if u2048.Health > 0 then
                u818(u2040, 39, u2048, "MELEE");
            end;
        elseif u2048.Health > 0 then
            u2048._downUntil = u2041 + 0.42;

            if u2048.Humanoid then
                u2048.Humanoid.WalkSpeed = 0;
            end;

            u219.rideCue(u2048, GameSettings.RideCue.Knockdown);

            if u2048.CompanyOwner and not (u2049.isBroken or ((u2049.rushTimer or 0) > 0 or (u2049.tickets or 0) <= 1)) then
                u2049.tickets = u2049.tickets - 1;
                scheduleCasualtyPresentation(u2048.CompanyOwner, u2048.CompanyIndex, u2049, true);
            end;
        end;
    end;

    function u219.duel(p2073, p2074, p2075, p2076, p2077, p2078, p2079, u2080) -- Line: 10231
        -- upvalues: GameSettings (ref)
        local _rideDuel = p2075._rideDuel;

        if not (_rideDuel and (_rideDuel.opponent == p2076 and _rideDuel.expires > u2080)) then
            local v2081 = p2074.Root.AssemblyLinearVelocity * Vector3.new(1, 0, 1);
            local v2082;

            if v2081.Magnitude > 2 then
                v2082 = v2081.Unit;
            else
                v2082 = p2074.Root.CFrame.LookVector;
            end;

            local v2083 = GameSettings.RideContest(p2077, v2081.Magnitude, p2078:Dot(p2079), v2082:Dot(-p2079));
            local v2084 = u2080 + (v2083 == 0 and 0.65 or 4);
            _rideDuel = {
                opponent = p2076,
                expires = v2084,
                edge = v2083
            };
            p2075._rideDuel = _rideDuel;
            p2076._rideDuel = {
                opponent = p2075,
                expires = v2084,
                edge = -v2083
            };

            if v2083 ~= 0 then
                local function notify(p2085, p2086) -- Line: 10242
                    -- upvalues: u2080 (copy)
                    if p2085 and p2085.Parent then
                        p2085:SetAttribute("NWB_RideResult", (p2086 > 0 and "+" or "-") .. tostring(u2080));
                    end;
                end;

                local CompanyOwner = p2073.CompanyOwner;

                if CompanyOwner and CompanyOwner.Parent then
                    CompanyOwner:SetAttribute("NWB_RideResult", (v2083 > 0 and "+" or "-") .. tostring(u2080));
                end;

                local CompanyOwner2 = p2074.CompanyOwner;
                local v2087 = -v2083;

                if CompanyOwner2 and CompanyOwner2.Parent then
                    CompanyOwner2:SetAttribute("NWB_RideResult", (v2087 > 0 and "+" or "-") .. tostring(u2080));
                end;
            end;
        end;

        return _rideDuel.edge;
    end;

    function u219.squareCourse(p2088, p2089, p2090, p2091, p2092, p2093) -- Line: 10253
        local v2094 = p2089:PointToObjectSpace(p2088);
        local X = v2094.X;
        local Z = v2094.Z;
        local math_min_ret = math.min(5, p2090 * 0.45);
        local v2095 = p2090 - math_min_ret;
        local v2096 = X - math.clamp(X, -v2095, v2095);
        local v2097 = Z - math.clamp(Z, -v2095, v2095);
        local math_sqrt_ret = math.sqrt(v2096 * v2096 + v2097 * v2097);
        local v2098;

        if math_sqrt_ret > 0.001 then
            v2098 = Vector3.new(v2096 / math_sqrt_ret, 0, v2097 / math_sqrt_ret);
        elseif math.abs(X) > math.abs(Z) then
            local math_sign_ret = math.sign(X);
            v2098 = Vector3.new(math_sign_ret, 0, 0);
        else
            v2098 = Vector3.new(0, 0, Z < 0 and -1 or 1);
        end;

        local v2099 = p2089:VectorToWorldSpace(v2098);
        local Vector3_new_ret = Vector3.new(v2099.X, 0, v2099.Z);
        local v2100 = Vector3_new_ret.Magnitude > 0.01 and Vector3_new_ret.Unit or -p2093;
        local v2101 = Vector3.new(-v2100.Z, 0, v2100.X) * p2091;
        local v2102 = math_sqrt_ret - math_min_ret;
        local v2103 = v2102 - (4.1 + 0.65 * p2092);
        local v2104 = -p2093:Dot(v2100);
        local math_max_ret = math.max(0, v2104);
        local math_clamp_ret = math.clamp((27 - v2102) / 16, 0, 1);
        local math_clamp_ret2 = math.clamp(1 - v2103 / 34, 0.12, 1);
        local math_clamp_ret3 = math.clamp(-v2103 * 0.14 + math_max_ret * math_clamp_ret * 0.95, -1.65, 2.1);
        local v2105 = math.clamp((v2102 - 9) / 24, 0, 1) * 0.48 + 0.52;

        return (v2101 * math_clamp_ret2 + v2100 * math_clamp_ret3) * 17, v2105, v2102;
    end;

    function u219.mountedSabre(p2106, p2107, p2108, p2109, p2110, p2111, p2112, p2113) -- Line: 10278
        -- upvalues: hasLineOfSight (copy), GameSettings (ref), u818 (ref), u4 (ref), u219 (copy)
        if p2107.isBroken or not (p2107.isMelee or p2107.testLive) or (p2111 < (p2106._chargeReady or 0) or (p2111 < (p2110._rideSafeUntil or 0) or not hasLineOfSight(p2106, p2110))) then
            return;
        end;

        local v2114, v2115 = GameSettings.MountedMatchup(p2107, p2108, false, false, false);
        local Health = p2110.Health;
        local math_clamp_ret = math.clamp((p2106.Morale or 100) / 100, 0, 1);
        local v2116 = p2112 > 68 and 0 or math.clamp((p2112 - 9) / 10, 0, 1);
        local v2117 = (v2116 * 0.55 + 2.35) * (math_clamp_ret * 0.45 + 0.55);
        local v2118 = (p2107.rushTimer or 0) > 0;

        if v2118 then
            v2117 = v2117 * 0.94;
        end;

        local v2119;

        if v2116 > 0.5 and (p2108.classKey == "line_infantry" and not p2108.isBroken) then
            v2119 = GameSettings.ContactFactor(p2110.RegimentFacing or (p2108.anchorCF and p2108.anchorCF.LookVector or p2110.Root.CFrame.LookVector), p2113) < 0.73;
        else
            v2119 = false;
        end;

        u818(p2110, v2114 * v2117, p2106, "MELEE", v2116 <= 0.5 and 94 or (v2119 and 96 or 108));

        if Health <= p2110.Health then
            return;
        end;

        p2106._chargeReady = p2111 + v2115 * 0.54 + (v2118 and 0.1 or 0);
        p2110._rideSafeUntil = p2111 + (v2119 and 0.55 or 0.3);
        p2109.strikeAt = p2111;
        p2109.strikeDir = p2113;
        p2109.wind = p2111 + 0.26;

        if p2110.Health > 0 then
            p2110._riderPress = p2111 + 4.5;
        end;

        u4(p2106);
        u219.rideCue(p2106, GameSettings.RideCue.Pass);
    end;

    function u219.riderPass(p2120, p2121, p2122) -- Line: 10311
        -- upvalues: MatchManager (copy), u313 (ref), u17 (ref), RegimentFormation (ref), u219 (copy), activeNpcs (copy), cancelNpcMove (ref), hasLineOfSight (copy), u4 (ref), GameSettings (ref), u818 (ref), u310 (ref), u237 (copy), moveToMeleePosition (copy)
        local os_clock_ret = os.clock();

        if not (MatchManager.isBattleActive() and (p2122 and (p2122.slots and (p2120.Root and p2120.Humanoid)))) then
            return;
        end;

        local v2123 = p2122._lineCenter or (p2122._cachedCenter or p2122.anchorCenter);

        if not v2123 then
            return;
        end;

        local _riderPass = p2120._riderPass;

        if not (_riderPass and (_riderPass.enemy == p2122 and os_clock_ret - _riderPass.tick <= 0.55)) then
            _riderPass = {
                wheel = 0,
                phase = 0,
                enemy = p2122,
                tick = os_clock_ret - 0.1,
                previous = p2120.Root.Position,
                lane = math.sin(p2120.ShortId * 2.39996),
                turn = p2120.ShortId % 2 == 0 and 1 or -1
            };
            p2120._rideContactFactor = nil;
            p2120._riderPass = _riderPass;
            u313(p2120);
        end;

        local v2124 = os_clock_ret - _riderPass.tick;

        if v2124 < 0.085 then
            return;
        end;

        _riderPass.tick = os_clock_ret;
        local Position = p2120.Root.Position;
        local v2125 = (Position - _riderPass.previous) * Vector3.new(1, 0, 1);
        _riderPass.previous = Position;
        local Magnitude = v2125.Magnitude;
        local v2126 = Magnitude / math.max(0.05, v2124);
        local v2127 = Magnitude > 0.12 and v2125.Unit or p2120.Root.CFrame.LookVector * Vector3.new(1, 0, 1);
        local v2128 = v2127.Magnitude < 0.1 and Vector3.new(0, 0, 1) or v2127;
        local v2129 = p2120.ShortId * 2.39996;
        local turn = _riderPass.turn;
        local _passSpread = p2121._passSpread;

        if not _passSpread then
            _passSpread = {
                counts = {}
            };
            p2121._passSpread = _passSpread;
        end;

        if _passSpread.enemy ~= p2122 or (_passSpread.untilTime or 0) <= os_clock_ret then
            table.clear(_passSpread.counts);
            _passSpread.enemy = p2122;
            _passSpread.untilTime = os_clock_ret + 0.085;
        end;

        local v2130 = nil;
        local v2131 = (1 / 0);
        local v2132 = (1 / 0);
        local v2133 = nil;
        local v2134 = (1 / 0);
        local v2135 = Position - v2125;
        local v2136 = v2125:Dot(v2125);
        local v2137;

        if v2136 > 0.04 and v2136 <= 144 then
            v2137 = v2124 < 0.32;
        else
            v2137 = false;
        end;

        local v2138 = p2122.classKey == "Cavalry";
        local v2139 = (p2122.classKey == "line_infantry" or p2122.classKey == "Skirmisher") and true or p2122.classKey == "Artillery";
        local v2140;

        if v2139 then
            v2140 = u17.squareDefends(p2122, os_clock_ret);
        else
            v2140 = v2139;
        end;

        local v2141 = nil;
        local v2142 = nil;

        if v2140 then
            local math_max_ret = math.max(1, p2122.lastOrderCount or #p2122.slots);

            if p2122.anchorCF and RegimentFormation.isSquareLayout(p2122.ranks, p2122.files, p2122.classKey) then
                v2142 = RegimentFormation.getPreviewSize(p2122.ranks, math_max_ret, p2122.classKey) * 0.5;
                v2141 = p2122.anchorCF * CFrame.new(0, 0, v2142);
            else
                v2141 = CFrame.new(v2123);
                local v2143 = math.ceil(math_max_ret / 4) * 2.5;
                v2142 = math.max(4, v2143);
            end;

            v2123 = v2141.Position;

            if not _riderPass.ring then
                _riderPass.run = nil;
                _riderPass.entry = nil;
                _riderPass.bendAt = nil;
                _riderPass.steer = nil;
                _riderPass.strikeAt = nil;
                _riderPass.wheel = 0;
                _riderPass.ring = true;
            end;
        elseif _riderPass.ring then
            _riderPass.ring = nil;
            _riderPass.steer = nil;
            _riderPass.pick = nil;
            _riderPass.focusUntil = nil;
            _riderPass.wheel = 0;
        end;

        local v2144 = u219.ridePositions();
        local v2145 = not v2138;

        if not v2145 then
            if _riderPass.wheel < os_clock_ret and v2126 > 5 then
                v2145 = (p2120._nextPassAt or 0) <= os_clock_ret;
            else
                v2145 = false;
            end;
        end;

        local v2146 = (Position - v2123) * Vector3.new(1, 0, 1);
        local Magnitude2 = v2146.Magnitude;
        local v2147 = Magnitude2 > 0.05 and v2146.Unit or -v2128;
        local Vector3_new_ret = Vector3.new(-v2147.Z, 0, v2147.X);

        for _, v in ipairs(p2122.slots) do
            local v2148 = activeNpcs[v];
            local v2149 = v2148 and v2148.ShortId;

            if v2149 then
                if activeNpcs[v2148.ShortId] == v2148 and v2148.Health > 0 then
                    v2149 = v2148.Root and (v2148.Model and v2148.Model.Parent) and v2148.TeamName ~= p2120.TeamName;
                else
                    v2149 = false;
                end;
            end;

            if not (not v2149 or (v2148._dying or (v2148._pendingCompanySpawn or p2120._testOwner and v2148.CompanyOwner ~= p2120._testOwner)) or v2148._testOwner and v2148._testOwner ~= p2120.CompanyOwner) then
                local Root = v2148.Root;
                local v2150 = v2144[Root];

                if not v2150 then
                    v2150 = Root.Position;
                    v2144[Root] = v2150;
                end;

                local v2151 = v2150 - Position;
                local Magnitude3 = v2151.Magnitude;

                if v2140 then
                    if Magnitude3 < v2134 and (Magnitude3 <= 6.5 and (not v2148.IsFlagBearer and math.abs(v2151.Y) < 4.5)) then
                        if v2151:Dot(v2147) <= 1 then
                            v2134 = Magnitude3;
                            v2133 = v2148;
                        end;
                    end;
                elseif v2139 then
                    if Magnitude3 <= 8.5 and (math.abs(v2151.Y) <= 4.5 and ((p2120._chargeReady or 0) <= os_clock_ret and ((v2148._rideSafeUntil or 0) <= os_clock_ret and (not v2148.IsFlagBearer or (p2122.rushTimer or 0) <= 0)))) then
                        local v2152 = v2151:Dot(v2128);
                        local v2153;

                        if v2152 < 0 and (v2137 and (v2126 <= 68 and -Magnitude <= v2152)) then
                            v2153 = (v2151 - v2128 * v2152).Magnitude;
                        else
                            v2153 = v2152 < -1 and (1 / 0) or Magnitude3;
                        end;

                        local v2154;

                        if v2148.Health <= 92 then
                            v2154 = v2153 - 6.6;
                        else
                            v2154 = v2153;
                        end;

                        if v2153 <= 6.5 then
                            if v2154 < v2134 then
                                v2134 = v2154;
                                v2133 = v2148;
                            end;
                        end;
                    end;
                elseif v2145 then
                    local v2155;

                    if v2137 then
                        local v2156 = (v2150 - v2135):Dot(v2125) / v2136;
                        v2155 = math.clamp(v2156, 0, 1);
                    else
                        v2155 = 1;
                    end;

                    local v2157 = v2150 - (v2135 + v2125 * v2155);
                    local v2158 = v2157:Dot(v2157);

                    if v2158 < 42.25 and (v2155 < 1 or v2151:Dot(v2128) > -1) then
                        local v2159 = v2158 - (v2148.IsFlagBearer and 44 or 0);

                        if v2159 < v2134 then
                            v2134 = v2159;
                            v2133 = v2148;
                        end;
                    end;
                end;

                if v2139 and _riderPass.run then
                    if v2140 or (v2133 or os_clock_ret < (p2120._chargeReady or 0)) then
                        v2130 = v2148;
                        v2132 = Magnitude3;
                        break;
                    end;

                    v2130 = v2148;
                    v2132 = Magnitude3;
                else
                    local v2160 = v2148._riderPress and (os_clock_ret < v2148._riderPress and not (v2139 and (v2140 or (v2148._rideSafeUntil or 0) > os_clock_ret))) and (v2139 and 11 or 7 or 0) or 0;
                    local v2161 = _passSpread.counts[v] or 0;
                    local v2162 = v2151:Dot(v2128);
                    local v2163 = Magnitude3 - math.clamp(v2162, -10, 10) * 0.38 + math.sin(v2129 + v * 3.71 + _riderPass.phase) * 3 - v2160 + math.min(3, v2161) * (v2138 and 9 or 5) - (_riderPass.pick == v and (v2138 and 8 or 6) or 0);

                    if v2148.IsFlagBearer and not (v2138 or (Magnitude3 > 32 or (v2161 >= 2 or (p2122.rushTimer or 0) > 0))) then
                        v2163 = v2163 - 13;
                    end;

                    if v2139 and (_riderPass.pick == v and os_clock_ret < (_riderPass.focusUntil or 0)) then
                        v2163 = v2163 - 15;
                    end;

                    if v2163 < v2131 then
                        v2130 = v2148;
                        v2132 = Magnitude3;
                        v2131 = v2163;
                    end;
                end;
            end;
        end;

        if not v2130 then
            if p2120._testLine then
                if p2120._moveTarget then
                    cancelNpcMove(p2120);
                end;

                return;
            end;

            u219.reformMounted(p2120.CompanyOwner, p2120.CompanyIndex, p2121);

            return;
        end;

        if not _riderPass.run then
            if v2139 and _riderPass.pick ~= v2130.ShortId then
                _riderPass.focusUntil = os_clock_ret + 0.45;
            end;

            _riderPass.pick = v2130.ShortId;

            if _riderPass.pick and _riderPass.wheel <= os_clock_ret then
                _passSpread.counts[_riderPass.pick] = (_passSpread.counts[_riderPass.pick] or 0) + 1;
            end;
        end;

        if not (v2138 or (_riderPass.run or not v2133 and v2132 >= 12)) then
            if os_clock_ret - (p2120._lineNear or (-1 / 0)) > 0.65 then
                p2120._lineSince = os_clock_ret;
            end;

            p2120._lineNear = os_clock_ret;
        end;

        if v2140 and (v2133 and (v2126 > 3 and ((p2120._chargeReady or 0) <= os_clock_ret and ((v2133._rideSafeUntil or 0) <= os_clock_ret and hasLineOfSight(p2120, v2133))))) then
            p2120._chargeReady = os_clock_ret + 1.65;
            v2133._rideSafeUntil = os_clock_ret + 1.25;
            _riderPass.wind = os_clock_ret + 0.34;
            u4(p2120);
            u219.rideCue(p2120, GameSettings.RideCue.Pass);
            u818(v2133, (math.clamp((p2120.Morale or 100) / 100, 0, 1) * 0.6 + 0.4) * 27, p2120, "MELEE", 27);

            if v2133.Health > 0 and not v2133._dying then
                u219.rideCue(v2133, GameSettings.RideCue.Repel);
                u818(p2120, 37, v2133, "MELEE", 39);

                if p2120._dying or p2120.Health <= 0 then
                    return;
                end;
            end;
        elseif v2139 and (not v2140 and v2133) then
            u219.mountedSabre(p2120, p2121, p2122, _riderPass, v2133, os_clock_ret, v2126, v2128);
        elseif not (v2140 or (_riderPass.wheel >= os_clock_ret or not (v2133 and (v2126 > 5 and ((p2120._nextPassAt or 0) <= os_clock_ret and hasLineOfSight(p2120, v2133)))))) then
            local v2164 = (v2133.Root.Position - Position) * Vector3.new(1, 0, 1);
            local v2165;

            if v2164.Magnitude > 0.05 then
                v2165 = v2164.Unit or v2128;
            else
                v2165 = v2128;
            end;

            if v2137 then
                if (v2133.Root.Position - v2135):Dot(v2125) >= 0 then
                    v2137 = v2164:Dot(v2125) < 0;
                else
                    v2137 = false;
                end;
            end;

            if v2137 then
                v2165 = v2128;
            end;

            if v2137 or v2128:Dot(v2165) > -0.2 then
                local v2166;

                if v2138 then
                    v2166 = v2126 < 9;
                else
                    v2166 = v2138;
                end;

                local v2167 = v2138 and 38 or 45;
                local v2168 = v2138 and 1.4 or 1.6;

                if v2138 then
                    local v2169 = u219.duel(p2120, v2133, p2121, p2122, v2126, v2128, v2165, os_clock_ret);
                    v2167 = v2167 * (1 + 0.36 * v2169);
                    v2168 = v2168 - 0.22 * v2169;
                end;

                p2120._nextPassAt = os_clock_ret + v2168;
                _riderPass.phase = _riderPass.phase + 1;
                local v2170;

                if v2138 then
                    local math_sin_ret = math.sin(v2129);
                    v2170 = math.abs(math_sin_ret) * 0.58 + 1.28;
                else
                    local math_sin_ret = math.sin(v2129);
                    v2170 = math.abs(math_sin_ret) * 0.42 + 0.62;
                end;

                _riderPass.wheel = os_clock_ret + v2170;
                _riderPass.exit = v2128;
                _riderPass.curve = nil;
                _riderPass.pick = nil;

                if _riderPass.phase % 2 == 0 then
                    _riderPass.turn = -turn;
                end;

                _riderPass.wind = os_clock_ret + 0.32;
                p2120.MeleeTarget = nil;
                u310(p2120, turn == 1 and u237.MELEE_UP_ATK or u237.MELEE_BOT_ATK);
                u4(p2120);

                if not v2166 then
                    p2120._riderPress = os_clock_ret + 1.35;
                    u818(v2133, v2167, p2120, "MELEE");
                end;
            end;
        end;

        if (_riderPass.wind or 0) < os_clock_ret then
            u310(p2120, u237.MELEE_ADVANCE);
        end;

        if v2138 and (_riderPass.wheel <= os_clock_ret and (v2132 < 10 and (v2126 > 4 and v2128:Dot((v2130.Root.Position - Position) * Vector3.new(1, 0, 1)) < 0))) then
            _riderPass.wheel = os_clock_ret + 1.05 + math.abs(_riderPass.lane) * 0.5;
            _riderPass.exit = v2128;
            _riderPass.curve = nil;
            _riderPass.wind = os_clock_ret + 0.26;
            _riderPass.phase = _riderPass.phase + 1;
            _riderPass.pick = nil;
        end;

        local v2171 = nil;
        local v2172 = nil;

        if v2140 then
            v2171, v2172 = u219.squareCourse(Position, v2141, v2142, 1, _riderPass.lane, v2128);
        elseif v2139 then
            if not _riderPass.run then
                local v2173 = (v2130.Root.Position - Position) * Vector3.new(1, 0, 1);
                local v2174 = v2173:Dot(v2128);
                local v2175 = os_clock_ret - (_riderPass.strikeAt or (-1 / 0)) < 0.35;

                if v2175 or v2132 < 13 and (v2126 > 6 and (v2132 * 0.6 < v2174 or v2132 < 7)) then
                    local v2176;

                    if v2175 then
                        v2176 = _riderPass.strikeDir;
                    else
                        v2176 = v2128;
                    end;

                    if not v2175 and v2174 > 3 then
                        v2176 = v2176:Lerp(v2173.Unit, 0.72).Unit;
                    end;

                    _riderPass.run = v2176;
                    _riderPass.entry = Position;
                    local v2177 = (v2175 and 0 or v2174) + 10 + math.abs(_riderPass.lane) * 3;
                    _riderPass.clearBy = math.clamp(v2177, 10, 24);
                    _riderPass.runUntil = os_clock_ret + 1.12;
                    local v2178 = Vector3.new(-v2176.Z, 0, v2176.X):Dot(-v2146);

                    if math.abs(v2178) > 3 then
                        _riderPass.turn = math.sign(v2178);
                    end;

                    _riderPass.phase = _riderPass.phase + 1;
                    _riderPass.pick = nil;
                end;
            end;

            if _riderPass.run then
                if _riderPass.bendAt or (os_clock_ret >= _riderPass.runUntil or (Position - _riderPass.entry):Dot(_riderPass.run) >= _riderPass.clearBy) then
                    _riderPass.bendAt = _riderPass.bendAt or os_clock_ret;
                    local v2179 = p2120._rideHeading or v2128;

                    if os_clock_ret - _riderPass.bendAt > 1.48 or os_clock_ret - _riderPass.bendAt > 0.3 and v2179:Dot(-v2147) > 0.52 then
                        _riderPass.run = nil;
                        _riderPass.bendAt = nil;
                        _riderPass.entry = nil;
                        _riderPass.steer = nil;
                        _riderPass.wheel = 0;
                        v2171 = -v2147 * 24;
                    else
                        local v2180 = Vector3.new(-v2179.Z, 0, v2179.X) * _riderPass.turn;
                        v2171 = v2179 * 10 + v2180 * 20;
                    end;
                else
                    v2171 = _riderPass.run * 22;
                end;

                if _riderPass.run then
                    _riderPass.wheel = os_clock_ret + 0.25;
                end;
            end;
        end;

        if not v2171 then
            if v2138 and (os_clock_ret < _riderPass.wheel and Magnitude2 < 52) then
                local v2181 = 29 + _riderPass.lane * 5;
                local exit = _riderPass.exit;
                local v2182 = Vector3.new(-exit.Z, 0, exit.X) * turn;
                _riderPass.curve = _riderPass.curve or (v2182:Dot(Vector3_new_ret) >= 0 and 1 or -1);
                local v2183 = Vector3_new_ret * _riderPass.curve * 17 + v2147 * math.clamp(v2181 - Magnitude2, -13, 17);
                local math_clamp_ret = math.clamp((os_clock_ret - (_riderPass.wind or 0) + 0.12) * 1.6, 0, 1);
                v2171 = (exit * 18 + v2182 * 7):Lerp(v2183, math_clamp_ret);
            elseif v2138 or os_clock_ret >= _riderPass.wheel then
                if Magnitude2 > 55 then
                    v2171 = (v2130.Root.Position - Position) * Vector3.new(1, 0, 1) + Vector3_new_ret * _riderPass.lane * math.min(16, Magnitude2 * 0.19);
                else
                    local v2184 = v2130.Root.AssemblyLinearVelocity * Vector3.new(1, 0, 1);

                    if v2184.Magnitude > 28 then
                        v2184 = v2184.Unit * 28;
                    end;

                    v2171 = (v2130.Root.Position - Position) * Vector3.new(1, 0, 1) + v2184 * 0.18 + Vector3_new_ret * (math.sin(v2129 + _riderPass.phase) * math.min(4, Magnitude2 * 0.12));
                end;
            else
                local Vector3_new_ret2 = Vector3.new(-_riderPass.exit.Z, 0, _riderPass.exit.X);
                v2171 = _riderPass.exit * 19 + Vector3_new_ret2 * turn * math.clamp((os_clock_ret - _riderPass.wind) * 16, 0, 8);
            end;
        end;

        if v2138 and (_riderPass.phase > 0 and Magnitude2 > 40) then
            local math_clamp_ret = math.clamp((Magnitude2 - 40) / 13, 0, 1);
            v2171 = v2171:Lerp(-v2147 * 26 + Vector3_new_ret * _riderPass.lane * 12, math_clamp_ret);
        end;

        local v2185 = Vector3.new(0, 0, 0);
        local v2186 = v2138 and p2121._rideDuel;

        if v2186 then
            if p2121._rideDuel.opponent == p2122 and os_clock_ret < p2121._rideDuel.expires then
                v2186 = p2121._rideDuel.edge > 0;
            else
                v2186 = false;
            end;
        end;

        local v2187;

        if v2138 then
            v2187 = math.clamp((v2132 - 5) / 21, 0, 1) * 0.3 + 0.7;
        else
            v2187 = math.clamp((v2132 - 4) / 10, 0, 1) * 0.17 + 0.83;
        end;

        if v2172 then
            v2187 = v2172;
        elseif v2139 and _riderPass.run then
            v2187 = _riderPass.bendAt and 0.9 or 1;
        else
            if os_clock_ret < _riderPass.wheel then
                v2187 = math.max(v2187, v2138 and 0.76 or 0.86);
            end;

            if v2132 > 24 then
                v2187 = v2187 * (0.97 + 0.03 * _riderPass.lane);
            end;
        end;

        local v2188 = v2138 and 10.5 or 6;

        for _, v in ipairs(p2121.slots) do
            local v2189 = activeNpcs[v];

            if v2189 and (v2189 ~= p2120 and (v2189.Root and not v2189._dying)) then
                local v2190 = Position - v2189.Root.Position;

                if v2188 > math.abs(v2190.X) then
                    local v2191 = v2190 * Vector3.new(1, 0, 1);
                    local Magnitude3 = v2191.Magnitude;

                    if Magnitude3 < v2188 then
                        v2185 = v2185 + (Magnitude3 > 0.05 and v2191.Unit or Vector3_new_ret * turn) * (1 - Magnitude3 / v2188);

                        if v2138 and Magnitude3 < 3 then
                            v2187 = math.min(v2187, 0.68);
                        end;
                    end;
                end;
            end;
        end;

        if v2186 and v2132 > 10 then
            v2187 = math.min(1.1, v2187 * 1.14);
        end;

        local v2192 = p2120._rideContactFactor or 1;
        local v2193 = v2192 + (v2187 - v2192) * math.clamp(v2124 * 7, 0, 1);

        if math.abs(v2193 - v2187) >= 0.04 then
            v2187 = v2193;
        end;

        if math.abs(v2187 - v2192) > 0.02 or v2187 == 1 and v2192 ~= 1 then
            p2120._rideContactFactor = math.abs(v2187 - 1) > 0.001 and v2187 and v2187 or nil;
            u313(p2120);
        end;

        if v2171.Magnitude < 0.05 then
            v2171 = _riderPass.steer or v2128;
        end;

        if v2185.Magnitude > 1 then
            v2185 = v2185.Unit;
        end;

        local Unit = v2171.Unit;
        local Unit2 = (Unit + (v2185 - Unit * v2185:Dot(Unit)) * (v2140 and 0.24 or (_riderPass.run and 0.14 or (os_clock_ret < _riderPass.wheel and 0.22 or 0.48)))).Unit;

        if _riderPass.steer and _riderPass.steer:Dot(Unit2) > -0.4 then
            Unit2 = _riderPass.steer:Lerp(Unit2, 1 - math.exp(-v2124 * 10)).Unit;
        end;

        _riderPass.steer = Unit2;
        p2120.MeleeTarget = nil;
        p2120.AimAlign.Enabled = false;
        p2120.Humanoid.AutoRotate = true;
        p2120.RegimentFacing = Unit2;
        moveToMeleePosition(p2120, Position + Unit2 * math.clamp(p2120.Humanoid.WalkSpeed * 0.72, 19, 27), false, 2.5);
    end;

    local function release(p2194, p2195) -- Line: 10638
        -- upvalues: activeNpcs (copy), u237 (copy), u938 (ref)
        if p2194._chargeVolley ~= p2195 then
            return;
        end;

        p2194._chargeVolley = nil;

        if activeNpcs[p2194.ShortId] ~= p2194 or (p2194._dying or (p2194.Health or 0) <= 0) then
            return;
        end;

        if p2194.WeaponTarget == p2195.targets[p2194] then
            p2194.WeaponTarget = nil;
        end;

        p2195.targets[p2194] = nil;

        if p2194.WeaponState == u237.WEAPON_MAKE_READY or (p2194.WeaponState == u237.WEAPON_TO_AIM or p2194.WeaponState == u237.WEAPON_FIRE) then
            u938(p2194, u237.WEAPON_IDLE, nil);
        end;
    end;

    function u219.clearChargeVolley(p2196) -- Line: 10649
        -- upvalues: release (copy)
        local _chargeVolley = p2196._chargeVolley;

        if not _chargeVolley then
            return;
        end;

        p2196._chargeVolley = nil;

        for _, v in ipairs(_chargeVolley.members) do
            release(v, _chargeVolley);
        end;
    end;

    local function u2202(p2197, p2198, p2199, p2200) -- Line: 10656
        -- upvalues: u237 (copy), activeNpcs (copy), NWBConfig (ref), GameSettings (ref)
        if not (p2197 and (p2197.CompanyOwner == p2198 and (p2197.CompanyIndex == p2199 and (p2197.Role == u237.ROLE_RANKER and not (p2197.IsFlagBearer or (p2197.IsFlagGuard or (p2197._goingForFlag or (p2197._isEnemyFlagCarrier or (p2197._friendlyFlagCarrier or (p2197._stolenFlagRecoveryHolderId or (p2197._capturedFlagEscortHolderId or (p2197._rallyArrival or (p2197._pendingCompanySpawn or (p2197.HasBullet ~= true or (p2197._dying or (activeNpcs[p2197.ShortId] ~= p2197 or ((p2197.Health or 0) <= 0 or not (p2197.Root and (p2197.Root.Parent and (p2197.Model and (p2197.Model.Parent and (p2197.AimAlign and (p2197.TeamName and (p2197.TeamName ~= p2200.TeamName and (p2197.MeleeState ~= u237.MELEE_BOT_ATK and p2197.MeleeState ~= u237.MELEE_UP_ATK))))))))))))))))))))))))) then
            return false;
        end;

        local PhaseContactDistance = NWBConfig.Melee.PhaseContactDistance;
        local MeleeTarget = p2197.MeleeTarget;

        if MeleeTarget and (MeleeTarget.Root and (MeleeTarget.Root.Position - p2197.Root.Position).Magnitude <= PhaseContactDistance) then
            return false;
        end;

        local Magnitude = (p2200.Root.Position - p2197.Root.Position).Magnitude;
        local v2201;

        if PhaseContactDistance < Magnitude then
            v2201 = Magnitude <= math.min(GameSettings.COMBAT_RANGE, NWBConfig.TacticalAI.CloseBearerPriorityRange);
        else
            v2201 = false;
        end;

        return v2201;
    end;

    local function clearToLine(p2203, p2204) -- Line: 10673
        -- upvalues: raycastPastFriendlyNpcs (copy), activeNpcs (copy)
        local v2205 = p2203.Root.Position + Vector3.new(0, 1.5, 0);
        local v2206 = raycastPastFriendlyNpcs(v2205, p2204.Root.Position - v2205, p2203);

        if not v2206 or v2206.Instance:IsDescendantOf(p2204.Model) then
            return true;
        end;

        local Instance2 = v2206.Instance;

        if Instance2 then
            Instance2 = Instance2:FindFirstAncestorWhichIsA("Model");
        end;

        if Instance2 then
            Instance2 = tonumber(Instance2.Name:match("^NPC_(%d+)$"));
        end;

        if Instance2 then
            Instance2 = activeNpcs[Instance2];
        end;

        if Instance2 then
            if Instance2.TeamName == p2204.TeamName and Instance2.CompanyOwner == p2204.CompanyOwner then
                Instance2 = Instance2.CompanyIndex == p2204.CompanyIndex;
            else
                Instance2 = false;
            end;
        end;

        return Instance2;
    end;

    local function face(p2207, p2208) -- Line: 10683
        local v2209 = p2208.Root.Position - p2207.Root.Position;
        local Vector3_new_ret = Vector3.new(v2209.X, 0, v2209.Z);

        if Vector3_new_ret.Magnitude > 0.01 then
            p2207.AimAlign.CFrame = CFrame.lookAt(p2207.Root.Position, p2207.Root.Position + Vector3_new_ret);
        end;
    end;

    local function volleyEnemy(p2210, p2211) -- Line: 10689
        -- upvalues: activeNpcs (copy)
        local v2212;

        if p2210 then
            if activeNpcs[p2210.ShortId] == p2210 then
                v2212 = not (p2210._dying or p2210._pendingCompanySpawn);

                if v2212 then
                    if (p2210.Health or 0) > 0 then
                        v2212 = p2210.Root and p2210.Root.Parent and (p2210.Model and p2210.Model.Parent);

                        if v2212 then
                            if p2210.TeamName == p2211.TeamName and p2210.CompanyOwner == p2211.CompanyOwner then
                                v2212 = p2210.CompanyIndex == p2211.CompanyIndex;
                            else
                                v2212 = false;
                            end;
                        end;
                    else
                        v2212 = false;
                    end;
                end;
            else
                v2212 = false;
            end;
        else
            v2212 = p2210;
        end;

        return v2212;
    end;

    local function volleyOrder(p2213, p2214, p2215) -- Line: 10697
        -- upvalues: activeNpcs (copy), volleyEnemy (copy)
        local u2216 = {};
        local v2217 = {};

        for _, v in ipairs(p2213.slots) do
            local v2218 = activeNpcs[v];

            if v2218 ~= p2214 and (volleyEnemy(v2218, p2214) and not u2216[v2218]) then
                local v2219 = v2218.Root.Position - p2215;
                u2216[v2218] = v2219:Dot(v2219);
                table.insert(v2217, v2218);
            end;
        end;

        table.sort(v2217, function(p2220, p2221) -- Line: 10708
            -- upvalues: u2216 (copy)
            if u2216[p2220] == u2216[p2221] then
                return p2220.ShortId < p2221.ShortId;
            end;

            return u2216[p2220] < u2216[p2221];
        end);
        table.insert(v2217, 1, p2214);

        return v2217;
    end;

    function u219.stepChargeVolley(p2222, p2223, u2224) -- Line: 10716
        -- upvalues: u219 (copy), MatchManager (copy), resolveMeleeTargetCompany (copy), companies (copy), GameSettings (ref), NWBConfig (ref), canShootForCompany (copy), activeNpcs (copy), isLiveFlagCarrierNpc (copy), volleyOrder (copy), u237 (copy), u2202 (copy), clearToLine (copy), u310 (ref), u938 (ref), volleyEnemy (copy), release (copy)
        local _chargeVolley = u2224._chargeVolley;

        if not _chargeVolley and u2224._chargeVolleySpent then
            return;
        end;

        local os_clock_ret = os.clock();

        if _chargeVolley and _chargeVolley.fired then
            if _chargeVolley.untilTime <= os_clock_ret then
                u219.clearChargeVolley(u2224);
            end;

            return;
        end;

        local function stop() -- Line: 10724
            -- upvalues: u2224 (copy), u219 (ref)
            u2224._chargeVolleySpent = true;
            u219.clearChargeVolley(u2224);
        end;

        if not (u2224.isMelee and (u2224._meleeTargetLocked and not (u2224.isBroken or u2224.flagState and (u2224.flagState.isEnemyHeld or u2224.flagState.isDropped))) and MatchManager.isBattleActive()) then
            return stop();
        end;

        local v2225;

        if _chargeVolley then
            v2225 = _chargeVolley.rear;
        else
            v2225 = u2224._rearThreat;
        end;

        local v2226 = resolveMeleeTargetCompany(p2222, u2224);

        if v2225 then
            if not (v2226 and (v2226 == u2224._chargeLine and (companies[v2225.player] and companies[v2225.player][v2225.slot] == v2225.line))) then
                return stop();
            end;

            local player = v2225.player;
            local v2227;

            if p2222 == player then
                v2227 = false;
            else
                local Team = p2222.Team;
                v2227 = not Team or Team ~= player.Team;
            end;

            if not (v2227 and (v2225.line.isMelee and (not v2225.line.isBroken and v2225.line._chargeLine == u2224))) then
                return stop();
            end;
        end;

        if v2225 then
            v2226 = v2225.line;
        end;

        if not (v2226 and (v2225 or v2226 == u2224._chargeLine)) or GameSettings.IsFlaglessClass(v2226.classKey) then
            return stop();
        end;

        local v2228 = u2224._lineCenter or u2224._cachedCenter;
        local v2229 = v2226._lineCenter or v2226._cachedCenter;

        if not (v2228 and v2229) then
            return stop();
        end;

        local Magnitude = (v2228 - v2229).Magnitude;

        if not _chargeVolley and NWBConfig.FlagGuard.IncomingChargeDistance < Magnitude then
            return;
        end;

        if Magnitude <= NWBConfig.Melee.PhaseContactDistance or (NWBConfig.FlagGuard.IncomingChargeReleaseDistance < Magnitude or not canShootForCompany(p2222, p2223)) then
            return stop();
        end;

        local flagState = v2226.flagState;

        if v2226.bearerRespawnGate or flagState and (flagState.isDropped or (flagState.isEnemyHeld or flagState.isFriendlyHeld)) then
            return stop();
        end;

        local v2230 = nil;

        for _, v in ipairs(v2226.slots) do
            local v2231 = activeNpcs[v];

            if v2231 and (v2231.IsFlagBearer and not v2231._pendingCompanySpawn) and v2231.CompanyOwner == (v2225 and v2225.player or u2224.meleeTargetPlayer) and (v2231.CompanyIndex == (v2225 and v2225.slot or (u2224.meleeDebugTargetIndex or u2224.meleeTargetCompIdx)) and isLiveFlagCarrierNpc(v2231)) then
                v2230 = v2231;
                break;
            end;
        end;

        if not (v2230 and (not _chargeVolley or _chargeVolley.bearer == v2230)) then
            return stop();
        end;

        if _chargeVolley then
            local v2232 = _chargeVolley.untilTime <= os_clock_ret;
            local v2233 = _chargeVolley.preparing and v2232;
            local v2234 = not _chargeVolley.preparing and v2232;
            local v2235;

            if _chargeVolley.preparing then
                v2235 = u237.WEAPON_MAKE_READY;
            else
                v2235 = u237.WEAPON_TO_AIM;
            end;

            local v2236 = os_clock_ret;
            local v2237 = 0;

            for _, v in ipairs(_chargeVolley.members) do
                if v._chargeVolley == _chargeVolley then
                    local v2238 = _chargeVolley.targets[v];

                    if volleyEnemy(v2238, v2230) and (u2202(v, p2222, p2223, v2238) and (v.WeaponState == v2235 and (v.WeaponTarget == v2238 and (not v2234 or clearToLine(v, v2238))))) then
                        v2237 = v2237 + 1;
                        local v2239 = v2238.Root.Position - v.Root.Position;
                        local Vector3_new_ret = Vector3.new(v2239.X, 0, v2239.Z);

                        if Vector3_new_ret.Magnitude > 0.01 then
                            v.AimAlign.CFrame = CFrame.lookAt(v.Root.Position, v.Root.Position + Vector3_new_ret);
                        end;

                        if v2233 then
                            u938(v, u237.WEAPON_TO_AIM, v2238.Root.Position);
                            local v2240 = os_clock_ret + math.max(v.WeaponTimer, u237.WEAPON_DURATIONS[u237.WEAPON_TO_AIM]) + u237.WEAPON_DURATIONS[u237.WEAPON_AIM_IDLE];
                            v2236 = math.max(v2236, v2240);
                        elseif v2234 then
                            u938(v, u237.WEAPON_FIRE, v2238.Root.Position);
                            v2236 = math.max(v2236, os_clock_ret + v.WeaponTimer);
                        end;
                    else
                        release(v, _chargeVolley);
                    end;
                end;
            end;

            if v2237 == 0 then
                return stop();
            end;

            if v2233 then
                _chargeVolley.preparing = false;
                _chargeVolley.untilTime = v2236;
            end;

            if v2234 then
                _chargeVolley.fired = true;
                _chargeVolley.untilTime = v2236;
            end;

            return;
        end;

        local v2241 = {
            preparing = true,
            bearer = v2230,
            members = {},
            targets = {},
            untilTime = os_clock_ret,
            rear = v2225
        };
        u2224._chargeVolley = v2241;
        u2224._chargeVolleySpent = true;
        local v2242 = volleyOrder(v2226, v2230, v2229);
        local v2243 = 1;

        for _, v in ipairs(u2224.slots) do
            local v2244 = activeNpcs[v];

            if v2244 and (v2244.HasBullet == true and (not v2244._dying and v2244.Role == u237.ROLE_RANKER)) then
                local v2245 = nil;

                for i = 1, math.min(3, #v2242) do
                    local v2246 = v2242[(v2243 + i - 2) % #v2242 + 1];

                    if u2202(v2244, p2222, p2223, v2246) and clearToLine(v2244, v2246) then
                        v2243 = (v2243 + i - 1) % #v2242 + 1;
                        v2245 = v2246;
                        break;
                    end;

                    local _ = i;
                end;

                if v2245 then
                    v2241.targets[v2244] = v2245;
                    table.insert(v2241.members, v2244);
                    v2244._chargeVolley = v2241;
                    v2244.MeleeTarget = nil;
                    v2244._rememberedMeleeTarget = nil;
                    u310(v2244, u237.MELEE_NONE);
                    v2244.WeaponTarget = v2245;
                    local v2247 = v2245.Root.Position - v2244.Root.Position;
                    local Vector3_new_ret = Vector3.new(v2247.X, 0, v2247.Z);

                    if Vector3_new_ret.Magnitude > 0.01 then
                        v2244.AimAlign.CFrame = CFrame.lookAt(v2244.Root.Position, v2244.Root.Position + Vector3_new_ret);
                    end;

                    u938(v2244, u237.WEAPON_MAKE_READY, nil);
                    local untilTime = v2241.untilTime;
                    local v2248 = os_clock_ret + math.max(v2244.WeaponTimer, u237.WEAPON_DURATIONS[u237.WEAPON_MAKE_READY]) + u237.WEAPON_DURATIONS[u237.WEAPON_MAKEREADY_IDLE];
                    v2241.untilTime = math.max(untilTime, v2248);
                end;
            end;
        end;

        if #v2241.members == 0 then
            u2224._chargeVolleySpent = true;
            u219.clearChargeVolley(u2224);
        end;
    end;

    local function v2353(u2249, p2250) -- Line: 10820
        -- upvalues: companies (copy), u313 (ref), u219 (copy), getHeldCompanyFlagPosition (copy), activeNpcs (copy), cancelNpcMove (ref), NWBConfig (ref), GameSettings (ref), forEachNpcInRadius (copy), u237 (copy), u310 (ref), resolveMeleeTargetCompany (copy), u555 (ref), shouldProtectFlag (copy), getBearerSafetyState (copy), getMeleeBearerRearOffset (copy), findIsolatedBearerThreat (copy), moveToMeleePosition (copy), u242 (copy), u367 (ref), findMeleeAttackTarget (copy), pursueMeleeOpponent (copy), npcSearchPhase (ref), u495 (ref), u938 (ref), u510 (ref), chooseMeleeTarget (copy)
        if u2249._contactMoveId and not (u2249.MeleeTarget and (u2249.MeleeTarget.ShortId == u2249._contactMoveId and not (u2249._chargeVolley or (u2249.IsFlagGuard or (u2249.IsFlagBearer or (u2249._goingForFlag or (u2249._isEnemyFlagCarrier or (u2249._friendlyFlagCarrier or (u2249._capturedFlagEscortHolderId or u2249._stolenFlagRecoveryHolderId))))))))) then
            u2249._contactMoveId = nil;
            u2249._contactMoveAt = nil;
            u2249._contactMove = nil;
        end;

        if u2249._chargeVolley then
            return;
        end;

        if u2249._riderPass or u2249._rideContactFactor then
            local v2251 = u2249._testLine or u2249.CompanyOwner and companies[u2249.CompanyOwner] and companies[u2249.CompanyOwner][u2249.CompanyIndex];

            if not (v2251 and (v2251.isMelee or v2251.testLive and v2251.aiEnabled) and (u2249._riderPass and os.clock() - u2249._riderPass.tick <= 0.65)) then
                u2249._riderPass = nil;
                local v2252 = u2249._rideContactFactor ~= nil;
                u2249._rideContactFactor = nil;

                if v2252 then
                    u313(u2249);
                end;
            end;
        end;

        if u2249._testLine and u2249._testLine.drill == "Riders" then
            local _testLine = u2249._testLine;

            if _testLine.testLive and (_testLine.aiEnabled and not _testLine.assembling) then
                u219.riderPass(u2249, _testLine, _testLine.practiceCompany);
            end;

            return;
        end;

        if u2249._goingForFlag or (u2249._isEnemyFlagCarrier or u2249._friendlyFlagCarrier) then
            return;
        end;

        local CompanyOwner = u2249.CompanyOwner;
        local v2253 = CompanyOwner and companies[CompanyOwner] and companies[CompanyOwner][u2249.CompanyIndex];
        local _rallyArrival = u2249._rallyArrival;

        if _rallyArrival then
            if v2253 and (v2253.classKey == "line_infantry" and (v2253.isMelee and (v2253.lastOrderToken == _rallyArrival.token and not (u2249.IsFlagGuard or (u2249.IsFlagBearer or (u2249._capturedFlagEscortHolderId or (u2249._stolenFlagRecoveryHolderId or not (u2249.Root and u2249.Humanoid)))))))) then
                local os_clock_ret = os.clock();

                if (v2253._musterCheckAt or 0) <= os_clock_ret then
                    v2253._musterCheckAt = os_clock_ret + 0.16;
                    local v2254 = getHeldCompanyFlagPosition(CompanyOwner, u2249.CompanyIndex, v2253);
                    v2253._musterAnchor = v2254;

                    if v2254 and not v2253.isBroken then
                        local v2255 = {};

                        for _, v in v2253.slots do
                            local v2256 = activeNpcs[v];
                            v2256 = v2256;
                            local v2257;

                            if v2256 then
                                v2257 = v2256._rallyArrival;
                            else
                                v2257 = v2256;
                            end;

                            if v2257 and (v2257.token == v2253.lastOrderToken and not (v2257.ready or (os_clock_ret - v2257.at < 0.35 or (v2256.CompanyOwner ~= CompanyOwner or (v2256.CompanyIndex ~= u2249.CompanyIndex or (v2256.Health <= 0 or (not v2256.Root or (v2256._dying or (v2256._pendingCompanySpawn or (v2256.IsFlagBearer or (v2256.IsFlagGuard or (v2256._goingForFlag or (v2256._isEnemyFlagCarrier or (v2256._friendlyFlagCarrier or (v2256._capturedFlagEscortHolderId or (v2256._stolenFlagRecoveryHolderId or (v2256.Root.Position - v2254).Magnitude > 12)))))))))))))))) then
                                table.insert(v2255, v2257);
                            end;
                        end;

                        if #v2255 >= 3 or not (v2253.isRespawning or v2253._reinforcementAttempt) and (not v2253.respawnQueue or #v2253.respawnQueue == 0) and (#v2255 == 2 or #v2255 == 1 and (os_clock_ret - v2255[1].at >= 3.4 and ((v2253._meleeContactCount or 0) == 0 and (v2253._nearestEnemyDistance or 0) > 50))) then
                            for _, v in v2255 do
                                v.ready = true;
                            end;
                        end;
                    end;
                end;

                local flagState = v2253.flagState;
                local v2258 = flagState and not flagState.isDropped and not (flagState.isEnemyHeld or v2253.bearerRespawnGate) and v2253._musterAnchor;

                if not (_rallyArrival.ready and (v2258 and not v2253.isBroken)) then
                    _rallyArrival.ready = nil;
                    local v2259 = not v2258 and Vector3.new(0, 0, 0) or (v2258 + _rallyArrival.offset - u2249.Root.Position) * Vector3.new(1, 0, 1);

                    if u2249._moveTarget or u2249._usingPathfinder then
                        cancelNpcMove(u2249);
                    end;

                    u2249.Humanoid:Move(v2259.Magnitude <= 2 and Vector3.new(0, 0, 0) or v2259.Unit, false);

                    return;
                end;

                u2249._rallyArrival = nil;
                u2249.Humanoid:Move(Vector3.new(0, 0, 0), false);
            else
                u2249._rallyArrival = nil;
            end;
        end;

        if v2253 and v2253.classKey == "Artillery" then
            local os_clock_ret = os.clock();

            if os_clock_ret < (u2249._crewCheckAt or 0) then
                return;
            end;

            u2249._crewCheckAt = os_clock_ret + 0.18;
            local u2260 = nil;

            if u2249.ArtilleryGunId and not (v2253.isBroken or (v2253._overrunScheduled or workspace:GetAttribute("MatchStage") ~= "MATCH")) then
                local u2261 = NWBConfig.Melee.AttackRange or GameSettings.MELEE_ENGAGE_RANGE;
                forEachNpcInRadius(u2249.Root.Position, u2261, function(p2262, p2263) -- Line: 10911
                    -- upvalues: u2261 (ref), u2249 (copy), activeNpcs (ref), companies (ref), u237 (ref), u2260 (ref)
                    local Magnitude = p2263.Magnitude;

                    if u2261 < Magnitude then
                        return;
                    end;

                    local v2264 = u2249;
                    local v2265 = p2262 and p2262.ShortId;

                    if v2265 then
                        if activeNpcs[p2262.ShortId] == p2262 and p2262.Health > 0 then
                            v2265 = p2262.Root and (p2262.Model and p2262.Model.Parent) and p2262.TeamName ~= v2264.TeamName;
                        else
                            v2265 = false;
                        end;
                    end;

                    if not v2265 or (p2262._dying or p2262._pendingCompanySpawn) then
                        return;
                    end;

                    local v2266 = p2262._testLine or p2262.CompanyOwner and companies[p2262.CompanyOwner] and companies[p2262.CompanyOwner][p2262.CompanyIndex];

                    if not (v2266 and v2266.isMelee or (p2262._riderPass or (p2262.MeleeState or 0) ~= u237.MELEE_NONE)) then
                        return;
                    end;

                    u2260 = p2262;
                    u2261 = Magnitude;
                end, false, u2249.TeamName, true, nil, true);
            end;

            if u2260 then
                u2249.MeleeTarget = u2260;

                if (u2249.MeleeState or 0) == u237.MELEE_NONE then
                    u310(u2249, u237.MELEE_BOT_START);
                elseif (u2249._crewGuardAt or 0) <= os_clock_ret then
                    u2249._crewStrokeUntil = os_clock_ret + 0.38;
                    u2249._crewGuardAt = os_clock_ret + math.max(0.75, NWBConfig.Melee.AttackCooldown or 1);
                    u2249.MeleeHasHit = false;
                    u310(u2249, u237.MELEE_BOT_ATK);
                elseif u2249.MeleeState == u237.MELEE_BOT_ATK and (u2249._crewStrokeUntil or 0) <= os_clock_ret then
                    u310(u2249, u237.MELEE_BOT_IDLE);
                end;

                return;
            end;

            u2249.MeleeTarget = nil;

            if (u2249.MeleeState or 0) ~= u237.MELEE_NONE then
                u310(u2249, u237.MELEE_NONE);
            end;

            return;
        end;

        local v2267;

        if v2253 and (v2253.classKey == "Cavalry" and v2253.isMelee) then
            v2267 = v2253._meleeTargetLocked and resolveMeleeTargetCompany(CompanyOwner, v2253);

            if not (v2267 and (v2267 == v2253._mountedOrderTarget and v2267._cachedCount ~= 0)) then
                u219.reformMounted(CompanyOwner, u2249.CompanyIndex, v2253);

                return;
            end;
        else
            v2267 = nil;
        end;

        local v2268;

        if u2249._stolenFlagRecoveryHolderId then
            v2268 = activeNpcs[u2249._stolenFlagRecoveryHolderId] or nil;
        else
            v2268 = nil;
        end;

        if u2249._stolenFlagRecoveryHolderId and not (v2268 and (v2268.Health > 0 and (v2268.Root and v2268._isEnemyFlagCarrier))) then
            u2249._stolenFlagRecoveryHolderId = nil;
            v2268 = nil;
        end;

        local u2269;

        if u2249._capturedFlagEscortHolderId then
            u2269 = activeNpcs[u2249._capturedFlagEscortHolderId] or nil;
        else
            u2269 = nil;
        end;

        if u2249._capturedFlagEscortHolderId and not (u2269 and (u2269.Health > 0 and (u2269.Root and u2269._isEnemyFlagCarrier))) then
            u2249._capturedFlagEscortHolderId = nil;
            u2249._capturedFlagEscortSlot = nil;
            u2269 = nil;
        end;

        if v2253 and not (v2253._flagGuardsDesignated or GameSettings.IsFlaglessClass(v2253.classKey)) then
            u555(v2253);
        end;

        local v2270 = u2249.IsFlagGuard and shouldProtectFlag(v2253);
        local v2271;

        if v2270 then
            v2271 = u2249._wasProtectingFlag ~= true;
        else
            v2271 = v2270;
        end;

        u2249._wasProtectingFlag = v2270;

        if v2271 then
            cancelNpcMove(u2249);

            if u2249.Pathfinder and (u2249.Model and u2249.Model.Parent) then
                pcall(function() -- Line: 10980
                    -- upvalues: u2249 (copy)
                    u2249.Pathfinder:Stop();
                end);
            end;

            if u2249.ActiveTween then
                u2249.ActiveTween:Cancel();
                u2249.ActiveTween = nil;
            end;

            u2249.MeleeTarget = nil;
            u2249._rememberedMeleeTarget = nil;
            u2249._guardFollowAccum = NWBConfig.FlagGuard.FollowUpdateInterval;
        end;

        if v2253 and (u2249.Humanoid and (v2253.isMelee and not v2267)) then
            local v2272 = not u2249.MeleeTarget or (not u2249.MeleeTarget.Root or (u2249.MeleeTarget.Root.Position - u2249.Root.Position).Magnitude > GameSettings.MELEE_ENGAGE_RANGE);
            u2249.Humanoid.AutoRotate = v2272;

            if v2272 and not u2249._chargeVolley then
                u2249.AimAlign.Enabled = false;
            end;
        end;

        if not (v2253 and (v2253.isMelee or (v2270 or (v2268 or u2269)))) then
            if u2249._contactMoveId then
                u2249._contactMoveId = nil;
                u2249._contactMoveAt = nil;
                u2249._contactMove = nil;
            end;

            if v2253 then
                local _ = v2253._meleeTargetLocked;
            end;

            if u2249.IsFlagGuard and u2249._guardCatchupSpeed then
                u2249._guardCatchupSpeed = nil;
                u313(u2249);
            end;

            if v2253 and u2249.MeleeState ~= u237.MELEE_NONE then
                u2249.MeleeTarget = nil;
                u310(u2249, u237.MELEE_NONE);

                if u2249.Humanoid then
                    u2249.Humanoid:Move(Vector3.new(0, 0, 0));
                end;
            end;

            return;
        end;

        if (v2253.isMelee or (v2270 or (v2268 or u2269))) and (u2249.MeleeState == nil or u2249.MeleeState == u237.MELEE_NONE) then
            u2249.MeleeTarget = nil;
            u310(u2249, u237.MELEE_IDLE);
        end;

        if v2270 and u2249.Root then
            local v2273 = v2253._flagAnchor or v2253._cachedCenter;

            if v2273 and (u2249.Root.Position - v2273).Magnitude > NWBConfig.FlagGuard.HardLeashDistance then
                u2249.MeleeTarget = nil;
                u2249._rememberedMeleeTarget = nil;
                u2249._targetSearchAccum = 0.25;
                u310(u2249, u237.MELEE_IDLE);
            end;
        end;

        if u2249.IsFlagBearer then
            local v2274 = v2267 or resolveMeleeTargetCompany(CompanyOwner, v2253);
            local v2275 = v2253._lineCenter or v2253._cachedCenter or v2253.anchorCF and v2253.anchorCF.Position;
            local v2276;

            if v2274 then
                v2276 = v2274._lineCenter or v2274._cachedCenter;
            else
                v2276 = nil;
            end;

            local v2277 = v2276 or v2253._meleeLastTargetCenter;
            local v2278 = v2277 and v2275 and v2277 - v2275 or v2253.anchorCF and v2253.anchorCF.LookVector or (u2249.RegimentFacing or Vector3.new(0, 0, -1));
            local Vector3_new_ret = Vector3.new(v2278.X, 0, v2278.Z);
            local v2279;

            if Vector3_new_ret.Magnitude < 0.01 then
                v2279 = v2253._meleeBearerForward or Vector3.new(0, 0, -1);
            else
                v2279 = Vector3_new_ret.Unit;
            end;

            local _meleeBearerForward = v2253._meleeBearerForward;

            if _meleeBearerForward and _meleeBearerForward.Magnitude > 0.01 then
                local math_atan2_ret = math.atan2(_meleeBearerForward.Z, _meleeBearerForward.X);
                local math_atan2_ret2 = math.atan2(v2279.Z, v2279.X);
                local math_sin_ret = math.sin(math_atan2_ret2 - math_atan2_ret);
                local math_cos_ret = math.cos(math_atan2_ret2 - math_atan2_ret);
                local math_atan2_ret3 = math.atan2(math_sin_ret, math_cos_ret);
                local v2280 = 2.0943951023931953 * p2250;
                local v2281 = math_atan2_ret + math.clamp(math_atan2_ret3, -v2280, v2280);
                local math_cos_ret2 = math.cos(v2281);
                local math_sin_ret2 = math.sin(v2281);
                v2279 = Vector3.new(math_cos_ret2, 0, math_sin_ret2);
            end;

            v2253._meleeBearerForward = v2279;
            local v2282;

            if v2253 then
                if (v2253.rushTimer or 0) > 0 then
                    v2282 = 1;
                else
                    local v2283 = v2253.tickets or 0;
                    local v2284;

                    if v2253 then
                        v2284 = v2253.classKey;
                    else
                        v2284 = v2253;
                    end;

                    local ClassMaxTickets = GameSettings.GetClassMaxTickets(v2284);
                    local v2285 = v2283 / math.max(ClassMaxTickets, 1);
                    v2282 = math.clamp(v2285, 0, 1);
                end;
            else
                v2282 = 0;
            end;

            local _, v2286 = getBearerSafetyState(v2253);
            local v2287 = tonumber(NWBConfig.Melee.BearerStandoff) or 50;
            local math_max_ret = math.max(v2287, v2286);
            local MaximumChargeFollowOffset = NWBConfig.FlagGuard.MaximumChargeFollowOffset;

            if not MaximumChargeFollowOffset or math_max_ret < MaximumChargeFollowOffset then
                local v2288 = getMeleeBearerRearOffset(v2253, v2279);
                math_max_ret = math.max(v2288, math_max_ret);
            end;

            if v2253.flagSupportMode == true then
                math_max_ret = math_max_ret + (NWBConfig.FlagSupport and NWBConfig.FlagSupport.ChargePullbackOffset or 12) + (1 - v2282) * (NWBConfig.FlagSupport and NWBConfig.FlagSupport.LowStrengthExtraPullback or 0);
            end;

            local v2289 = (v2275 or u2249.Root.Position) - v2279 * math_max_ret + (v2253._flagStackOffset or Vector3.new(0, 0, 0));
            v2253._bearerThreatScanAccum = (v2253._bearerThreatScanAccum or 0) + p2250;

            if v2253._bearerThreatScanAccum >= 0.2 then
                v2253._bearerThreatScanAccum = 0;
                v2253._bearerRamboThreat = findIsolatedBearerThreat(u2249, u2249.Root.Position);
            end;

            local _bearerRamboThreat = v2253._bearerRamboThreat;

            if _bearerRamboThreat and (_bearerRamboThreat.Health <= 0 or (not _bearerRamboThreat.Root or _bearerRamboThreat._dying)) then
                v2253._bearerRamboThreat = nil;
                _bearerRamboThreat = nil;
            end;

            local v2290 = Vector3.new(0, 0, 0);

            if _bearerRamboThreat and _bearerRamboThreat.Root then
                local v2291 = u2249.Root.Position - _bearerRamboThreat.Root.Position;
                local Vector3_new_ret2 = Vector3.new(v2291.X, 0, v2291.Z);

                if Vector3_new_ret2.Magnitude > 0.1 then
                    v2290 = Vector3_new_ret2.Unit * (v2253.isBroken and NWBConfig.FlagGuard.BrokenThreatEvadeDistance or NWBConfig.FlagGuard.RamboEvadeDistance);
                end;
            end;

            v2253._bearerThreatOffset = (v2253._bearerThreatOffset or Vector3.new(0, 0, 0)):Lerp(v2290, (math.clamp(p2250 * 4, 0, 1)));
            local v2292 = v2289 + v2253._bearerThreatOffset;

            if v2275 then
                local v2293 = v2292 - v2275;
                local Vector3_new_ret2 = Vector3.new(v2293.X, 0, v2293.Z);
                local v2294 = math_max_ret + (v2253.isBroken and NWBConfig.FlagGuard.BrokenThreatEvadeDistance or NWBConfig.FlagGuard.RamboEvadeDistance);

                if v2294 < Vector3_new_ret2.Magnitude then
                    v2292 = v2275 + Vector3_new_ret2.Unit * v2294;
                end;
            end;

            u2249.RegimentFacing = v2279;
            u2249.RegimentTarget = v2292;
            u2249._meleePathAccum = (u2249._meleePathAccum or 0) + p2250;

            if u2249._meleePathAccum >= 0.2 then
                u2249._meleePathAccum = 0;
                local Magnitude = (u2249.Root.Position - v2292).Magnitude;
                local v2295 = u2249._usingPathfinder and u2249._pathTarget or u2249._moveTarget;

                if NWBConfig.FlagGuard.FollowTolerance < Magnitude and (not v2295 or (v2295 - v2292).Magnitude > 2) then
                    moveToMeleePosition(u2249, v2292);
                elseif Magnitude <= NWBConfig.FlagGuard.FollowTolerance and (v2295 and (v2295 - v2292).Magnitude > NWBConfig.FlagGuard.FollowTolerance) then
                    cancelNpcMove(u2249);
                end;
            end;

            return;
        end;

        u2249.MeleeTimer = u2249.MeleeTimer - p2250;
        u2249.MeleeAttackCooldown = math.max(0, (u2249.MeleeAttackCooldown or 0) - p2250);
        local flagState = v2253.flagState;
        local v2296;

        if flagState and (flagState.isEnemyHeld and flagState.holderNpcId) then
            v2296 = activeNpcs[flagState.holderNpcId] or nil;
        else
            v2296 = nil;
        end;

        local v2297 = v2267 or resolveMeleeTargetCompany(CompanyOwner, v2253);

        if v2267 and not (v2296 or (v2268 or u2269)) then
            u219.riderPass(u2249, v2253, v2267);

            return;
        end;

        local v2298 = v2268 or v2296;

        if v2298 and (v2298.Root and u2249.MeleeTarget ~= v2298) then
            u2249.MeleeTarget = v2298;

            if u2249.MeleeState == u237.MELEE_IDLE or u2249.MeleeState == u237.MELEE_ADVANCE then
                u310(u2249, math.random() < 0.5 and u237.MELEE_BOT_START or u237.MELEE_UP_START);
            end;
        end;

        if not (v2270 or (u2269 or (v2298 or not (u2249.MeleeTarget and (u2249.MeleeTarget.Root and ((u2249.MeleeTarget.Root.Position - u2249.Root.Position).Magnitude > GameSettings.MELEE_ENGAGE_RANGE and (u2249.MeleeState == u237.MELEE_BOT_IDLE or (u2249.MeleeState == u237.MELEE_UP_IDLE or u2249.MeleeState == u237.MELEE_ADVANCE)))))))) then
            u2249._meleeInterceptionAccum = (u2249._meleeInterceptionAccum or 0) + p2250;

            if u2249._meleeInterceptionAccum >= 0.25 then
                u2249._meleeInterceptionAccum = 0;
                local v2299 = NWBConfig.Melee.Steering or {};
                local u2300 = tonumber(v2299.TargetCoreRadius) or (tonumber(v2299.LeashRadius) or 10);
                local u2301 = nil;
                local u2302 = nil;
                local u2303 = nil;
                local u2304 = nil;
                forEachNpcInRadius(u2249.Root.Position, GameSettings.MELEE_ENGAGE_RANGE, function(p2305, p2306) -- Line: 9851
                    -- upvalues: u2302 (ref), u2249 (copy), activeNpcs (ref), u2303 (copy), u2304 (copy), NWBConfig (ref), GameSettings (ref), u2300 (copy), u2301 (ref)
                    local Magnitude = p2306.Magnitude;

                    if u2302 and u2302 <= Magnitude then
                        return;
                    end;

                    local v2307 = u2249;
                    local v2308 = p2305 and p2305.ShortId;

                    if v2308 then
                        if activeNpcs[p2305.ShortId] == p2305 and p2305.Health > 0 then
                            v2308 = p2305.Root and (p2305.Model and p2305.Model.Parent) and p2305.TeamName ~= v2307.TeamName;
                        else
                            v2308 = false;
                        end;
                    end;

                    if not v2308 then
                        return;
                    end;

                    if u2303 or u2304 then
                        local Position = p2305.Root.Position;
                        local v2309 = u2303;
                        local v2310;

                        if v2309 then
                            local v2311 = Position - v2309;
                            v2310 = Vector3.new(v2311.X, 0, v2311.Z).Magnitude <= NWBConfig.Melee.FormationLeash + GameSettings.MELEE_ENGAGE_RANGE - 0.5;
                        else
                            v2310 = true;
                        end;

                        if not v2310 then
                            return;
                        end;

                        local v2312 = u2304;
                        local v2313 = u2300;
                        local v2314;

                        if v2312 then
                            local v2315 = Position - v2312;
                            v2314 = Vector3.new(v2315.X, 0, v2315.Z).Magnitude <= v2313;
                        else
                            v2314 = true;
                        end;

                        if not v2314 then
                            return;
                        end;
                    end;

                    u2301 = p2305;
                    u2302 = Magnitude;

                    return Magnitude;
                end, "nearest", u2249.TeamName, true, nil, nil, NWBConfig.Melee.MaximumAttackersPerTarget);
                local v2316;

                if u2301 then
                    u2249._rememberedMeleeTarget = u2301;
                    u242[u2301.ShortId] = u367(u2301.ShortId) + 1;
                    v2316 = u2301;
                else
                    v2316 = nil;
                end;

                if v2316 then
                    local ShortId = u2249.MeleeTarget.ShortId;

                    if ShortId then
                        local v2317 = u367(ShortId) - 1;
                        u242[ShortId] = math.max(0, v2317);
                    end;

                    u2249.MeleeTarget = v2316;
                    cancelNpcMove(u2249);
                    u2249.Humanoid:Move(Vector3.new(0, 0, 0));
                end;
            end;
        end;

        if u2249.MeleeTarget then
            local MeleeTarget = u2249.MeleeTarget;
            local v2318 = MeleeTarget and MeleeTarget.ShortId;

            if v2318 then
                if activeNpcs[MeleeTarget.ShortId] == MeleeTarget and MeleeTarget.Health > 0 then
                    v2318 = MeleeTarget.Root and (MeleeTarget.Model and MeleeTarget.Model.Parent) and MeleeTarget.TeamName ~= u2249.TeamName;
                else
                    v2318 = false;
                end;
            end;

            if v2318 then
                local _ = u2249.MeleeTarget.Root.Position;

                if false then
                    u2249.MeleeTarget = nil;
                    u2249._rememberedMeleeTarget = nil;
                    u310(u2249, u237.MELEE_IDLE);
                end;
            else
                u2249.MeleeTarget = nil;
                u2249._rememberedMeleeTarget = nil;
                u310(u2249, u237.MELEE_IDLE);
            end;
        end;

        if u2269 and (u2249.MeleeTarget and (u2249.MeleeTarget.Root and (u2249.MeleeTarget.Root.Position - u2269.Root.Position).Magnitude > (NWBConfig.FlagGuard.CapturedFlagEscortThreatRadius or 22) * 1.25)) then
            u2249.MeleeTarget = nil;
            u2249._rememberedMeleeTarget = nil;
            u310(u2249, u237.MELEE_IDLE);
        end;

        if v2270 and (u2249.MeleeTarget and (u2249.MeleeTarget ~= v2296 and u2249.MeleeTarget.Root)) then
            local v2319 = v2253._flagAnchor or v2253._cachedCenter;

            if v2319 and (u2249.MeleeTarget.Root.Position - v2319).Magnitude > NWBConfig.FlagGuard.EngagementLeash then
                u2249.MeleeTarget = nil;
                u2249._rememberedMeleeTarget = nil;
                u310(u2249, u237.MELEE_IDLE);
            end;
        end;

        if u2249.MeleeState ~= u237.MELEE_NONE then
            local MeleeState = u2249.MeleeState;

            if not (MeleeState == u237.MELEE_BOT_ATK or MeleeState == u237.MELEE_UP_ATK or (u2249.MeleeAttackCooldown > 0 or v2253._meleeEntryLockUntil and os.clock() < v2253._meleeEntryLockUntil)) then
                local v2320;

                if v2253.classKey == "line_infantry" and u2249.Role == u237.ROLE_RANKER then
                    v2320 = v2253.isMelee and not u2249.IsFlagBearer and not (u2249.IsFlagGuard or v2270) and (not u2269 and not v2298);
                else
                    v2320 = false;
                end;

                local v2321 = findMeleeAttackTarget(u2249, NWBConfig.Melee.AttackRange or GameSettings.MELEE_ENGAGE_RANGE, v2320);

                if v2321 and v2321.Root then
                    u2249.MeleeTarget = v2321;
                    u2249._rememberedMeleeTarget = v2321;
                    local v2322;

                    if u2249.Role == u237.ROLE_RANKER and v2253.classKey == "line_infantry" then
                        v2322 = v2253.isMelee and not (v2253.isBroken or u2249.IsFlagBearer) and v2321.ClassKey ~= "Cavalry" and (v2320 and 0.6 or 0.7) or 0.88;
                    else
                        v2322 = 1;
                    end;

                    u2249.MeleeAttackCooldown = (NWBConfig.Melee.AttackCooldown or 1) * v2322;
                    u2249.MeleeHasHit = false;
                    u310(u2249, math.random() < 0.5 and u237.MELEE_BOT_ATK or u237.MELEE_UP_ATK);
                end;
            end;
        end;

        if not (v2270 or u2269) or u2249.MeleeState ~= u237.MELEE_IDLE then
            pursueMeleeOpponent(u2249, v2253, v2297, nil, p2250);
        end;

        if u2269 and u2249.MeleeState == u237.MELEE_IDLE then
            u2249._targetSearchAccum = (u2249._targetSearchAccum or npcSearchPhase(u2249.ShortId, 0.2)) + p2250;

            if u2249._targetSearchAccum < 0.2 then
                return;
            end;

            u2249._targetSearchAccum = 0;
            local v2323 = NWBConfig.FlagGuard.CapturedFlagEscortThreatRadius or 22;
            local u2324 = nil;
            local u2325 = (-1 / 0);
            local Position = u2269.Root.Position;
            forEachNpcInRadius(Position, v2323, function(p2326, p2327) -- Line: 11267
                -- upvalues: u2249 (copy), Position (copy), u2269 (ref), u2325 (ref), u2324 (ref)
                if p2326.TeamName ~= u2249.TeamName and (p2326.Health > 0 and p2326.Root) then
                    local v2328 = -(p2327 or p2326.Root.Position - Position).Magnitude;

                    if p2326._stolenFlagRecoveryHolderId == u2269.ShortId then
                        v2328 = v2328 + 1000;
                    end;

                    if p2326._goingForFlag == "pickup_friendly" then
                        v2328 = v2328 + 700;
                    end;

                    if u2325 < v2328 then
                        u2324 = p2326;
                        u2325 = v2328;
                    end;
                end;
            end, false, u2249.TeamName, v2323 > 8);

            if not u2324 then
                local v2329 = u2269.Root.Position + u2269.Root.CFrame.RightVector * ((u2249._capturedFlagEscortSlot or 1) % 2 == 0 and 1 or -1) * (NWBConfig.FlagGuard.CapturedFlagEscortOrbitRadius or 4.5);
                u2249._meleePathAccum = (u2249._meleePathAccum or 0) + 0.2;

                if u2249._meleePathAccum >= 0.4 then
                    u2249._meleePathAccum = 0;
                    moveToMeleePosition(u2249, v2329);
                end;

                return;
            end;

            u2249.MeleeTarget = u2324;
            u2249._rememberedMeleeTarget = u2324;
            u310(u2249, math.random() < 0.5 and u237.MELEE_BOT_START or u237.MELEE_UP_START);
        end;

        if u2249.MeleeState == u237.MELEE_IDLE then
            u2249._targetSearchAccum = (u2249._targetSearchAccum or npcSearchPhase(u2249.ShortId, 0.25)) + p2250;

            if u2249._targetSearchAccum < 0.25 then
                return;
            end;

            u2249._targetSearchAccum = 0;
            u555(v2253);

            if v2270 then
                local v2330 = u495(u2249, v2253);
                local u2331 = flagState and flagState.isDropped and flagState.worldPos or (v2253._flagAnchor or v2253._cachedCenter);
                local v2332 = 0;
                local v2333 = 0;
                local v2334 = nil;

                for _, v in ipairs(v2253.slots) do
                    local v2335 = activeNpcs[v];

                    if v2335 and (v2335.IsFlagBearer and v2335.Root) then
                        u2331 = v2335.Root.Position;
                        v2334 = v2335;
                    end;

                    if v2335 and (v2335.IsFlagGuard and v2335.Health > 0) then
                        v2332 = v2332 + 1;

                        if v2335 == u2249 then
                            v2333 = v2332;
                        end;
                    end;
                end;

                local v2336 = u2331 and ((u2249.Root.Position - u2331).Magnitude or (1 / 0)) or (1 / 0);
                local v2337 = NWBConfig.FlagGuard.HardLeashDistance < v2336;
                local v2338;

                if v2253._incomingChargeThreat == true then
                    v2338 = NWBConfig.FlagGuard.EmergencyAssemblyRadius < v2336;
                else
                    v2338 = false;
                end;

                local v2339;

                if v2338 then
                    v2339 = u2249._guardEmergencyAssembly ~= true;
                else
                    v2339 = v2338;
                end;

                u2249._guardEmergencyAssembly = v2338;

                if v2339 then
                    u2249.MeleeTarget = nil;
                    u2249._rememberedMeleeTarget = nil;
                    cancelNpcMove(u2249);

                    if u2249.Pathfinder and (u2249.Model and u2249.Model.Parent) then
                        pcall(function() -- Line: 11339
                            -- upvalues: u2249 (copy)
                            u2249.Pathfinder:Stop();
                        end);
                    end;

                    u2249._guardFollowAccum = NWBConfig.FlagGuard.FollowUpdateInterval;
                end;

                local u2340 = flagState and (flagState.enemyPickupHoldNpcId and activeNpcs[flagState.enemyPickupHoldNpcId]) or nil;
                local u2341 = nil;
                local u2342 = (-1 / 0);

                if v2296 and (v2296.Root and (v2296.Health > 0 and not v2338)) then
                    u2341 = v2296;
                elseif not (v2338 or (not u2331 or v2337)) then
                    local ThreatRadius = NWBConfig.FlagGuard.ThreatRadius;
                    forEachNpcInRadius(u2331, ThreatRadius, function(p2343, p2344) -- Line: 11354
                        -- upvalues: u2249 (copy), u2331 (ref), ThreatRadius (copy), u367 (ref), NWBConfig (ref), u2340 (copy), u2342 (ref), u2341 (ref)
                        if p2343.TeamName == u2249.TeamName or (p2343.Health <= 0 or not p2343.Root) then
                            return;
                        end;

                        local Magnitude = (p2344 or p2343.Root.Position - u2331).Magnitude;

                        if Magnitude > ThreatRadius then
                            return;
                        end;

                        local v2345 = u367(p2343.ShortId);

                        if v2345 < NWBConfig.Melee.MaximumAttackersPerTarget then
                            local v2346 = -Magnitude - v2345 * 8;

                            if p2343 == u2340 then
                                v2346 = v2346 + 10000;
                            end;

                            if p2343._isEnemyFlagCarrier then
                                v2346 = v2346 + NWBConfig.TacticalAI.FlagCarrierPriority;
                            end;

                            if u2342 < v2346 then
                                u2342 = v2346;
                                u2341 = p2343;
                            end;
                        end;
                    end, false, u2249.TeamName, ThreatRadius > 8);
                end;

                if not (u2341 and u2341.Root) then
                    u2249.MeleeTarget = nil;

                    if u2331 then
                        u2249._guardFollowAccum = (u2249._guardFollowAccum or 0) + p2250;

                        if u2249._guardFollowAccum >= NWBConfig.FlagGuard.FollowUpdateInterval then
                            u2249._guardFollowAccum = 0;
                            local v2347 = v2333 / math.max(v2332, 1) * 3.141592653589793 * 2;
                            local v2348 = math.cos(v2347) * NWBConfig.FlagGuard.OrbitRadius;
                            local v2349 = math.sin(v2347) * NWBConfig.FlagGuard.OrbitRadius;
                            local v2350 = u2331 + Vector3.new(v2348, 0, v2349);
                            local Magnitude = (u2249.Root.Position - v2350).Magnitude;
                            local v2351 = (v2334 and (v2334.Humanoid and v2334.Humanoid.WalkSpeed) or (v2253._rankerWalkSpeed or GameSettings.WALK_SPEED)) + (NWBConfig.FlagGuard.CatchupDistance < Magnitude and NWBConfig.FlagGuard.CatchupSpeedBonus or 0);

                            if math.abs((u2249._guardCatchupSpeed or 0) - v2351) > 0.05 then
                                u2249._guardCatchupSpeed = v2351;
                                u313(u2249);
                            end;

                            if NWBConfig.FlagGuard.FollowTolerance < Magnitude and (v2338 or (v2337 or not (u2249._moveTarget or u2249._usingPathfinder))) then
                                moveToMeleePosition(u2249, v2350);
                            end;
                        end;
                    else
                        u2249._guardCatchupSpeed = nil;
                        u313(u2249);
                    end;

                    return;
                end;

                u2249._guardCatchupSpeed = nil;
                u313(u2249);

                if u2249.WeaponState ~= u237.WEAPON_IDLE then
                    u938(u2249, u237.WEAPON_IDLE, nil);
                end;

                u2249.MeleeTarget = u2341;
                u242[u2341.ShortId] = u367(u2341.ShortId) + 1;
                u310(u2249, math.random() < 0.5 and u237.MELEE_BOT_START or u237.MELEE_UP_START);
                cancelNpcMove(u2249);

                if u2249.Pathfinder and (u2249.Model and u2249.Model.Parent) then
                    pcall(function() -- Line: 11385
                        -- upvalues: u2249 (copy)
                        u2249.Pathfinder:Stop();
                    end);
                end;

                u2249.Humanoid.AutoRotate = true;
                u2249.Humanoid:MoveTo(u510(u2249, u2341, v2330));

                return;
            end;

            local v2352 = chooseMeleeTarget(u2249, v2297, nil);

            if v2352 and v2352.Root then
                u2249.MeleeTarget = v2352;
                u310(u2249, math.random() < 0.5 and u237.MELEE_BOT_START or u237.MELEE_UP_START);

                if u2249.Pathfinder and (u2249.Model and u2249.Model.Parent) then
                    pcall(function() -- Line: 11433
                        -- upvalues: u2249 (copy)
                        u2249.Pathfinder:Stop();
                    end);
                end;
            end;
        elseif u2249.MeleeState == u237.MELEE_ADVANCE then
            if not u2249.MeleeTarget then
                u310(u2249, u237.MELEE_IDLE);

                return;
            end;

            u310(u2249, math.random() < 0.5 and u237.MELEE_BOT_START or u237.MELEE_UP_START);
        elseif u2249.MeleeState == u237.MELEE_BOT_START or u2249.MeleeState == u237.MELEE_UP_START then
            if u2249.MeleeTimer <= 0 then
                u310(u2249, u2249.MeleeState == u237.MELEE_BOT_START and u237.MELEE_BOT_IDLE or u237.MELEE_UP_IDLE);
            end;
        elseif u2249.MeleeState == u237.MELEE_BOT_IDLE or u2249.MeleeState == u237.MELEE_UP_IDLE then
            if not (u2249.MeleeTarget and u2249.MeleeTarget.Root) then
                u310(u2249, u237.MELEE_IDLE);
            end;
        elseif u2249.MeleeState == u237.MELEE_BOT_ATK or u2249.MeleeState == u237.MELEE_UP_ATK then
            if u2249.MeleeTimer <= 0 then
                u310(u2249, u2249.MeleeState == u237.MELEE_BOT_ATK and u237.MELEE_BOT_IDLE or u237.MELEE_UP_IDLE);
            end;
        elseif u2249.MeleeState == u237.MELEE_BACKPEDAL and u2249.MeleeTimer <= 0 then
            u2249._meleeImpulse = NWBConfig.Melee.Steering.StepInterval;
            u310(u2249, math.random() < 0.5 and u237.MELEE_BOT_START or u237.MELEE_UP_START);
        end;
    end;

    function u219.stepPacing(p2354, p2355) -- Line: 11466
        -- upvalues: u237 (copy), u219 (copy), getBearerTarget (copy), moveNpcTo (ref)
        if not (p2355.IsPacing and (p2355.BearerMode == u237.BEARER_MODE_PACING and not (p2355._dying or (p2355._downUntil or (p2355._goingForFlag or (p2355._detachedFlagTarget or (p2354._flagDetached or (p2354.flagAdvanceEnabled or (p2354.isMelee or not p2354.anchorCF))))))))) then
            return;
        end;

        local v2356 = u219.paceWidth(p2354, os.clock());
        local Position = getBearerTarget(p2355, p2354).Position;
        local v2357 = Position - p2355.Root.Position;
        local v2358 = v2357.X * v2357.X + v2357.Z * v2357.Z;
        local v2359 = p2355._usingPathfinder and p2355._pathTarget or p2355._moveTarget;

        if v2356 > 0 and v2358 <= 2.25 then
            p2355.PaceDirection = -(p2355.PaceDirection or 1);
            Position = getBearerTarget(p2355, p2354).Position;
        elseif v2358 <= 2.25 and not v2359 then
            return;
        end;

        if v2359 then
            local v2360 = v2359 - Position;

            if v2360.X * v2360.X + v2360.Z * v2360.Z <= 1.5625 then
                return;
            end;
        end;

        if p2355.ActiveTween then
            p2355.ActiveTween:Cancel();
            p2355.ActiveTween = nil;
        end;

        p2355.RegimentTarget = Position;
        moveNpcTo(p2355, Position);
    end;

    return {
        recovery = u219.recovery,
        creditBreak = u219.creditBreak,
        rebuildSpatialHash = v562,
        forEachNpcInRadius = forEachNpcInRadius,

        collectNearSnapshots = function(p2361, p2362, p2363, p2364, p2365) -- Line: 11972, Name: collectNearSnapshots
            -- upvalues: u240 (copy)
            local v2366 = p2362 * p2362;
            local math_floor_ret = math.floor((p2361.Z - p2362) / 100);
            local math_floor_ret2 = math.floor((p2361.Z + p2362) / 100);
            local v2367 = 0;

            for i = math.floor((p2361.X - p2362) / 100), math.floor((p2361.X + p2362) / 100) do
                local bit32_lshift_ret = bit32.lshift(i + 32768, 16);
                local _ = i;

                for i2 = math_floor_ret, math_floor_ret2 do
                    local v2368 = u240[bit32.bor(bit32_lshift_ret, i2 + 32768)];
                    local v2369;

                    if v2368 then
                        if p2365 then
                            local v2370 = p2365[v2368];

                            if v2370 == nil then
                                v2369 = i2;

                                for _, v in ipairs(v2368) do
                                    local v2371 = p2363[v.ShortId];

                                    if v2371 and v.Root then
                                        v2370 = v2370 or {};
                                        local v2372 = #v2370;
                                        v2370[v2372 + 1] = v2371;
                                        v2370[v2372 + 2] = v.Root.Position;
                                    end;
                                end;

                                p2365[v2368] = v2370 or false;
                            else
                                v2369 = i2;
                            end;

                            if v2370 then
                                for i3 = 1, #v2370, 2 do
                                    local v2373 = v2370[i3 + 1] - p2361;
                                    local v2374;

                                    if v2373:Dot(v2373) <= v2366 then
                                        v2367 = v2367 + 1;
                                        p2364[v2367] = v2370[i3];
                                        v2374 = i3;
                                    else
                                        v2374 = i3;
                                    end;
                                end;
                            end;
                        else
                            v2369 = i2;

                            for _, v in ipairs(v2368) do
                                local v2375 = p2363[v.ShortId];

                                if v2375 and v.Root then
                                    local v2376 = v.Root.Position - p2361;

                                    if v2376:Dot(v2376) <= v2366 then
                                        v2367 = v2367 + 1;
                                        p2364[v2367] = v2375;
                                    end;
                                end;
                            end;
                        end;
                    else
                        v2369 = i2;
                    end;
                end;
            end;
        end,

        updateNpcSpeed = u313,
        updateNpcTerrain = updateNpcTerrain,
        updateNpcMorale = v639,
        applyDamage = u818,
        setNpcMeleeState = u310,
        setNpcWeaponState = u938,
        setCompanyFireDoctrine = setCompanyFireDoctrine,

        toggleCompanyOrder = function(p2377, p2378) -- Line: 12028, Name: toggleCompanyOrder
            -- upvalues: companies (copy), u5 (ref), CommandContract (ref), canShootForCompany (copy), setCompanyFireDoctrine (copy)
            local v2379 = companies[p2377] and companies[p2377][p2378];

            if not (u5 and (v2379 and v2379.classKey ~= "Artillery")) then
                return false;
            end;

            local FireDoctrines = CommandContract.FireDoctrines;
            local HoldFire = FireDoctrines.HoldFire;

            if canShootForCompany(p2377, p2378) then
                if v2379.fireDoctrine == FireDoctrines.Volley or v2379.fireDoctrine == FireDoctrines.Ripple then
                    v2379._resumeDoctrine = v2379.fireDoctrine;
                end;
            else
                HoldFire = v2379._resumeDoctrine or FireDoctrines.FireAtWill;

                if v2379.fireDoctrine == FireDoctrines.Volley or v2379.fireDoctrine == FireDoctrines.Ripple then
                    HoldFire = v2379.fireDoctrine;
                end;
            end;

            return setCompanyFireDoctrine(p2377, p2378, HoldFire);
        end,

        getCompanyClientState = getCompanyClientState,
        killNpc = u311,
        applyMoraleSuppression = u878,
        replaceBearer = v1336,
        flushRespawnQueue = u312,
        stepLineSalvos = u219.stepLineSalvos,
        updateNpcCombat = v1577,
        updateNpcMelee = v2353,
        prepareCompanyMetadata = prepareCompanyMetadata,
        clearChargeVolley = u219.clearChargeVolley,
        syncFlagBearerSpeeds = syncFlagBearerSpeeds,
        processTickets = processTickets,
        broadcastStrength = u794,
        isEnemyBearerNearby = u739,
        getBearerTarget = getBearerTarget,
        ensureFlagGuards = u555,
        shouldProtectFlag = shouldProtectFlag,
        dropFlag = u355,
        assignFlagPickup = u364,
        friendlyPickupFlag = u1221,
        assignEnemyCapture = v1236,
        enemyPickupFlag = u1258,
        captureFlag = u365,
        departFlag = u219.departFlag,
        restoreDepartedFlags = u219.restoreDepartedFlags,
        retireDepartedFlags = u219.retireDepartedFlags,

        updateFlagStates = function(p2380) -- Line: 11492
            -- upvalues: GameSettings (ref), companies (copy), NWBConfig (ref), u17 (ref), getBearerSafetyState (copy), activeNpcs (copy), u219 (copy), getBearerTarget (copy), moveNpcTo (ref), isLiveFlagCarrierNpc (copy), rememberFlagCarrierPosition (copy), u1191 (ref), u355 (ref), u794 (ref), u365 (ref), canNpcTakeDroppedFlag (copy), forEachNpcInRadius (copy), cancelNpcMove (ref), u1221 (ref), sendFlagCaptureProgress (copy), u364 (ref), u1258 (ref)
            local FLAG_PICKUP_RADIUS = GameSettings.FLAG_PICKUP_RADIUS;
            local v2381 = GameSettings.FLAG_PICKUP_DELAY or 0.2;
            local v2382 = GameSettings.FLAG_ENEMY_PICKUP_DELAY or 1.5;
            local FLAG_CAPTURE_TIME = GameSettings.FLAG_CAPTURE_TIME;
            local v2383 = GameSettings.FLAG_CAPTURE_CONFIRM_DELAY or 0.5;

            for i, v in pairs(companies) do
                local u2384 = i;

                for i2, v2 in pairs(v) do
                    local flagState = v2.flagState;

                    if not (v2._flagDeparted or (not flagState or v2.classKey == "Cavalry")) then
                        local v2385, v2386, u2387;
                        local v2388 = 0;

                        while true do
                            if v2388 == 0 then
                                v2388 = -1;
                                v2385 = (v2.rushTimer or 0) > 0 and 0 or p2380;

                                if v2385 == 0 then
                                    flagState.captureAccum = 0;
                                    flagState.captureConfirmAccum = 0;
                                end;

                                v2._bearerDecisionAccum = (v2._bearerDecisionAccum or 0) + p2380;

                                if v2._bearerDecisionAccum >= (NWBConfig.FlagGuard.DecisionUpdateInterval or 0.2) then
                                    v2._bearerDecisionAccum = 0;

                                    if not (flagState.isDropped or (flagState.isEnemyHeld or flagState.isFriendlyHeld)) then
                                        local os_clock_ret = os.clock();

                                        if (v2._nextBearerVisualCheck or 0) <= os_clock_ret then
                                            v2._nextBearerVisualCheck = os_clock_ret + 1;
                                            u17.syncBearerVisual(u2384, i2, v2);
                                        end;
                                    end;

                                    if (v2._bearerSafetyState or "FORMATION") == getBearerSafetyState(v2) and not v2.savedBearerPacing or (v2.isMelee or (not v2.anchorCF or (flagState.isDropped or (flagState.isEnemyHeld or flagState.isFriendlyHeld)))) then
                                        u2387 = i2;
                                        v2386 = v2;
                                    else
                                        u2387 = i2;
                                        v2386 = v2;

                                        for _, v3 in ipairs(v2.slots) do
                                            local v2389 = activeNpcs[v3];

                                            if v2389 and (v2389.IsFlagBearer and (v2389.Root and v2389.Root.Parent)) then
                                                if v2386.savedBearerPacing and v2389.IsPacing then
                                                    u219.stepPacing(v2386, v2389);
                                                else
                                                    local Position = getBearerTarget(v2389, v2386).Position;
                                                    local v2390 = v2389._usingPathfinder and v2389._pathTarget or v2389._moveTarget;

                                                    if (v2389.Root.Position - Position).Magnitude > NWBConfig.FlagGuard.FollowTolerance and (not v2390 or (NWBConfig.FlagGuard.DecisionRetargetDistance or 2.5) < (v2390 - Position).Magnitude) then
                                                        v2389.RegimentTarget = Position;
                                                        moveNpcTo(v2389, Position);
                                                    end;
                                                end;

                                                break;
                                            end;
                                        end;
                                    end;
                                else
                                    u2387 = i2;
                                    v2386 = v2;
                                end;

                                if flagState.isFriendlyHeld then
                                    v2388 = 5;
                                    continue;
                                end;

                                v2388 = 1;
                                continue;
                            elseif v2388 == 1 then
                                v2388 = -1;

                                if flagState.isEnemyHeld then
                                    v2388 = 3;
                                    continue;
                                end;

                                v2388 = 2;
                                continue;
                            elseif v2388 == 2 then
                                v2388 = -1;

                                if flagState.isDropped or flagState.isEnemyHeld then
                                    if flagState.isEnemyHeld and not flagState.isFriendlyHeld then
                                        flagState.captureAccum = (flagState.captureAccum or 0) + v2385;
                                        flagState.captureBroadcastAccum = (flagState.captureBroadcastAccum or 0) + p2380;

                                        if flagState.captureBroadcastAccum >= 0.5 then
                                            flagState.captureBroadcastAccum = 0;
                                            u794(u2384, u2387, v2386.isBroken, v2386.brokenTimer, (math.max(0, FLAG_CAPTURE_TIME - flagState.captureAccum)));
                                        end;
                                    end;

                                    local v2391, v2392, v2393;

                                    if flagState.isDropped and not (flagState.isEnemyHeld or flagState.isFriendlyHeld) then
                                        local worldPos = flagState.worldPos;

                                        if worldPos then
                                            flagState.captureAccum = (flagState.captureAccum or 0) + v2385;
                                            flagState.captureBroadcastAccum = (flagState.captureBroadcastAccum or 0) + p2380;

                                            if flagState.captureBroadcastAccum >= 0.5 then
                                                flagState.captureBroadcastAccum = 0;
                                                u794(u2384, u2387, v2386.isBroken, v2386.brokenTimer, (math.max(0, FLAG_CAPTURE_TIME - (flagState.captureAccum or 0))));
                                            end;

                                            if FLAG_CAPTURE_TIME <= flagState.captureAccum then
                                                u365(u2384, u2387, nil, nil);
                                            else
                                                local v2394, v2395, v2396;
                                                local v2397 = 0;

                                                while true do
                                                    if v2397 == 0 then
                                                        v2397 = -1;
                                                        local v2398 = flagState.pickupNpcId and activeNpcs[flagState.pickupNpcId];

                                                        if not canNpcTakeDroppedFlag(v2398, u2384, u2387, true) then
                                                            local u2399 = nil;
                                                            local u2400 = (1 / 0);
                                                            forEachNpcInRadius(worldPos, FLAG_PICKUP_RADIUS, function(p2401) -- Line: 11637
                                                                -- upvalues: canNpcTakeDroppedFlag (ref), u2384 (copy), u2387 (copy), u2400 (ref), u2399 (ref)
                                                                local v2402, v2403 = canNpcTakeDroppedFlag(p2401, u2384, u2387, true);

                                                                if v2402 and v2403 < u2400 then
                                                                    u2399 = p2401;
                                                                    u2400 = v2403;
                                                                end;
                                                            end);

                                                            if u2399 then
                                                                if v2398 and (v2398._goingForFlag == "pickup_friendly" and (v2398._targetFlagOwner == u2384 and (v2398._targetFlagCompIdx == u2387 and v2398._carriedFlagOwner == nil))) then
                                                                    v2398._goingForFlag = nil;
                                                                    v2398._targetFlagOwner = nil;
                                                                    v2398._targetFlagCompIdx = nil;
                                                                    cancelNpcMove(v2398);
                                                                end;

                                                                u2399._goingForFlag = "pickup_friendly";
                                                                u2399._targetFlagOwner = u2384;
                                                                u2399._targetFlagCompIdx = u2387;
                                                                flagState.pickupNpcId = u2399.ShortId;
                                                                flagState.pickupLastDistance = u2400;
                                                                flagState.pickupHoldNpcId = nil;
                                                                flagState.pickupHoldAccum = 0;
                                                                flagState.pickupNoProgressAccum = 0;
                                                            end;
                                                        end;

                                                        if flagState.pickupNpcId then
                                                            v2397 = 2;
                                                            continue;
                                                        end;

                                                        v2397 = 1;
                                                        continue;
                                                    elseif v2397 == 1 then
                                                        v2397 = -1;

                                                        if v2381 > 0 or flagState._friendlyHud then
                                                            local pickupHoldNpcId = flagState.pickupHoldNpcId;

                                                            if pickupHoldNpcId then
                                                                if flagState.pickupHoldNpcId == flagState.pickupNpcId then
                                                                    pickupHoldNpcId = activeNpcs[flagState.pickupHoldNpcId];
                                                                else
                                                                    pickupHoldNpcId = false;
                                                                end;
                                                            end;

                                                            sendFlagCaptureProgress(flagState, "_friendlyHud", pickupHoldNpcId, false, flagState.pickupHoldAccum or 0, v2381);
                                                        end;

                                                        if not flagState.pickupNpcId then
                                                            flagState.reassignCooldown = (flagState.reassignCooldown or 0) + p2380;

                                                            if flagState.reassignCooldown >= GameSettings.FLAG_REASSIGN_DELAY then
                                                                flagState.reassignCooldown = 0;
                                                                u364(u2384, u2387);
                                                            end;
                                                        end;

                                                        flagState.captureConfirmAccum = 0;
                                                        local v2404 = false;

                                                        for _, v3 in ipairs(v2386.slots) do
                                                            local v2405 = activeNpcs[v3];

                                                            if v2405 and (v2405.IsFlagGuard and (isLiveFlagCarrierNpc(v2405) and (v2405.Root.Position - worldPos).Magnitude <= NWBConfig.FlagGuard.PickupBlockRadius)) then
                                                                v2404 = true;
                                                                break;
                                                            end;
                                                        end;

                                                        local u2406 = nil;
                                                        local u2407 = (1 / 0);
                                                        forEachNpcInRadius(worldPos, FLAG_PICKUP_RADIUS, function(p2408) -- Line: 11766
                                                            -- upvalues: canNpcTakeDroppedFlag (ref), u2384 (copy), u2387 (copy), flagState (copy), u2407 (ref), u2406 (ref), activeNpcs (ref)
                                                            local v2409, v2410 = canNpcTakeDroppedFlag(p2408, u2384, u2387, false);

                                                            if not v2409 then
                                                                return;
                                                            end;

                                                            local v2411 = p2408.ShortId == flagState.enemyPickupHoldNpcId;

                                                            if v2411 or v2410 < u2407 then
                                                                u2406 = p2408;
                                                                u2407 = v2411 and -1 or v2410;

                                                                if v2411 and activeNpcs[p2408.ShortId] == p2408 then
                                                                    return true;
                                                                end;
                                                            end;
                                                        end, true);

                                                        if u2406 then
                                                            flagState.captureNpcs = flagState.captureNpcs or {};

                                                            for i3, v3 in ipairs(flagState.captureNpcs) do
                                                                if v3 == u2406.ShortId then
                                                                    table.remove(flagState.captureNpcs, i3);
                                                                    break;
                                                                end;
                                                            end;

                                                            table.insert(flagState.captureNpcs, u2406.ShortId);
                                                            u2406._goingForFlag = "capture";
                                                            u2406._flagPickupProximityOnly = true;
                                                            u2406._targetFlagOwner = u2384;
                                                            u2406._targetFlagCompIdx = u2387;
                                                            flagState.capturingPlayer = u2406.CompanyOwner;
                                                            flagState.capturingCompIdx = u2406.CompanyIndex;
                                                        end;

                                                        local v2412 = false;

                                                        for i3 = #(flagState.captureNpcs or {}), 1, -1 do
                                                            local v2413 = activeNpcs[flagState.captureNpcs[i3]];
                                                            local v2414;

                                                            if isLiveFlagCarrierNpc(v2413) and not (v2413._pendingCompanySpawn or (v2413.IsFlagBearer or (v2413._friendlyFlagCarrier or (v2413._isEnemyFlagCarrier or (v2413._carriedFlagOwner ~= nil or (v2413._carriedFlagCompIdx ~= nil or not (v2413.CompanyOwner and (v2413.CompanyOwner.Team and (u2384.Team and (v2413.CompanyOwner.Team ~= u2384.Team and (v2413._goingForFlag == "capture" and (v2413._targetFlagOwner == u2384 and v2413._targetFlagCompIdx == u2387)))))))))))) then
                                                                local Magnitude = (v2413.Root.Position - worldPos).Magnitude;

                                                                if not v2412 and Magnitude <= FLAG_PICKUP_RADIUS then
                                                                    v2412 = true;

                                                                    if flagState.enemyPickupHoldNpcId ~= v2413.ShortId then
                                                                        flagState.enemyPickupHoldNpcId = v2413.ShortId;
                                                                        flagState.enemyPickupHoldAccum = 0;
                                                                    end;

                                                                    if v2404 then
                                                                        flagState.enemyPickupHoldAccum = 0;
                                                                    else
                                                                        flagState.enemyPickupHoldAccum = (flagState.enemyPickupHoldAccum or 0) + p2380;
                                                                    end;

                                                                    sendFlagCaptureProgress(flagState, "_enemyHud", v2413, v2404, flagState.enemyPickupHoldAccum, v2382);

                                                                    if not v2404 and v2382 <= flagState.enemyPickupHoldAccum then
                                                                        u1258(v2413.CompanyOwner, v2413.CompanyIndex, v2413, u2384, u2387);
                                                                        break;
                                                                    end;
                                                                end;

                                                                if FLAG_PICKUP_RADIUS < Magnitude then
                                                                    v2413._goingForFlag = nil;
                                                                    v2413._flagPickupProximityOnly = nil;
                                                                    v2413._targetFlagOwner = nil;
                                                                    v2413._targetFlagCompIdx = nil;

                                                                    if flagState.enemyPickupHoldNpcId == v2413.ShortId then
                                                                        flagState.enemyPickupHoldNpcId = nil;
                                                                        flagState.enemyPickupHoldAccum = 0;
                                                                    end;

                                                                    table.remove(flagState.captureNpcs, i3);
                                                                    v2414 = i3;
                                                                else
                                                                    v2414 = i3;
                                                                end;
                                                            else
                                                                if v2413 and (v2413._goingForFlag == "capture" and (v2413._targetFlagOwner == u2384 and v2413._targetFlagCompIdx == u2387)) then
                                                                    v2413._goingForFlag = nil;
                                                                    v2413._targetFlagOwner = nil;
                                                                    v2413._targetFlagCompIdx = nil;
                                                                end;

                                                                table.remove(flagState.captureNpcs, i3);
                                                                v2414 = i3;
                                                            end;
                                                        end;

                                                        if not v2412 then
                                                            sendFlagCaptureProgress(flagState, "_enemyHud");
                                                            flagState.enemyPickupHoldNpcId = nil;
                                                            flagState.enemyPickupHoldAccum = 0;
                                                        end;

                                                        if not flagState.isEnemyHeld then
                                                            if flagState.isEnemyHeld then
                                                                v2391 = activeNpcs[flagState.holderNpcId];
                                                                v2392 = isLiveFlagCarrierNpc(v2391);

                                                                if v2392 then
                                                                    if v2391._isEnemyFlagCarrier == true and (v2391._carriedFlagOwner == u2384 and (v2391._carriedFlagCompIdx == u2387 and v2391.CompanyOwner == flagState.capturingPlayer)) then
                                                                        v2392 = v2391.CompanyIndex == flagState.capturingCompIdx;
                                                                    else
                                                                        v2392 = false;
                                                                    end;
                                                                end;

                                                                if v2392 then
                                                                    flagState.worldPos = v2391.Root.Position;

                                                                    if FLAG_CAPTURE_TIME <= flagState.captureAccum then
                                                                        flagState.captureConfirmAccum = (flagState.captureConfirmAccum or 0) + p2380;

                                                                        if v2383 <= flagState.captureConfirmAccum then
                                                                            u365(u2384, u2387, flagState.capturingPlayer, flagState.capturingCompIdx);
                                                                        end;
                                                                    else
                                                                        flagState.captureConfirmAccum = 0;
                                                                    end;
                                                                else
                                                                    v2393 = flagState.worldPos or (v2386._flagAnchor or v2386._cachedCenter) or v2386.anchorCF and v2386.anchorCF.Position;
                                                                    u355(u2384, u2387, v2393);
                                                                end;
                                                            end;
                                                        end;

                                                        v2397 = 6;
                                                        continue;
                                                    elseif v2397 == 2 then
                                                        v2397 = -1;
                                                        v2394 = activeNpcs[flagState.pickupNpcId];
                                                        local v2415 = isLiveFlagCarrierNpc(v2394) and not (v2394._pendingCompanySpawn or v2394.IsFlagBearer or (v2394._friendlyFlagCarrier or v2394._isEnemyFlagCarrier));

                                                        if v2415 then
                                                            if v2394._carriedFlagOwner == nil and (v2394._carriedFlagCompIdx == nil and (v2394._goingForFlag == "pickup_friendly" and v2394._targetFlagOwner == u2384)) then
                                                                v2415 = v2394._targetFlagCompIdx == u2387;
                                                            else
                                                                v2415 = false;
                                                            end;
                                                        end;

                                                        if not v2415 then
                                                            if v2394 and (v2394._goingForFlag == "pickup_friendly" and (v2394._targetFlagOwner == u2384 and v2394._targetFlagCompIdx == u2387)) then
                                                                v2394._goingForFlag = nil;
                                                                v2394._targetFlagOwner = nil;
                                                                v2394._targetFlagCompIdx = nil;
                                                            end;

                                                            flagState.pickupNpcId = nil;
                                                            flagState.pickupLastDistance = nil;
                                                            flagState.pickupNoProgressAccum = 0;
                                                            flagState.pickupHoldNpcId = nil;
                                                            flagState.pickupHoldAccum = 0;
                                                            v2397 = 1;
                                                            continue;
                                                        end;

                                                        v2396 = (v2394.Root.Position - worldPos).Magnitude;
                                                        local pickupLastDistance = flagState.pickupLastDistance;

                                                        if pickupLastDistance and v2396 > pickupLastDistance - (NWBConfig.FlagGuard.PickupProgressThreshold or 0.75) then
                                                            flagState.pickupNoProgressAccum = (flagState.pickupNoProgressAccum or 0) + p2380;
                                                        else
                                                            flagState.pickupLastDistance = v2396;
                                                            flagState.pickupNoProgressAccum = 0;
                                                        end;

                                                        if FLAG_PICKUP_RADIUS < v2396 then
                                                            v2395 = (flagState.pickupNoProgressAccum or 0) >= (NWBConfig.FlagGuard.PickupStallTimeout or 1.5);
                                                        else
                                                            v2395 = false;
                                                        end;

                                                        if v2395 then
                                                            v2397 = 3;
                                                            continue;
                                                        end;

                                                        v2397 = 5;
                                                        continue;
                                                    elseif v2397 == 3 then
                                                        v2397 = -1;
                                                        v2394._goingForFlag = nil;
                                                        v2394._targetFlagOwner = nil;
                                                        v2394._targetFlagCompIdx = nil;
                                                        v2394._flagPickupRetryAfter = os.clock() + (NWBConfig.FlagGuard.PickupStallRetryDelay or 2.5);
                                                        cancelNpcMove(v2394);
                                                        flagState.pickupNpcId = nil;
                                                        flagState.pickupLastDistance = nil;
                                                        flagState.pickupNoProgressAccum = 0;
                                                        flagState.pickupHoldNpcId = nil;
                                                        flagState.pickupHoldAccum = 0;
                                                        flagState.reassignCooldown = GameSettings.FLAG_REASSIGN_DELAY;
                                                        v2397 = 4;
                                                        continue;
                                                    elseif v2397 == 4 then
                                                        v2397 = -1;

                                                        if not v2395 then
                                                            local v2416 = v2394._usingPathfinder and v2394._pathTarget or v2394._moveTarget;

                                                            if not v2416 or (v2416 - worldPos).Magnitude > 3 then
                                                                cancelNpcMove(v2394);

                                                                if v2394.ActiveTween then
                                                                    v2394.ActiveTween:Cancel();
                                                                    v2394.ActiveTween = nil;
                                                                end;

                                                                moveNpcTo(v2394, worldPos);
                                                            end;
                                                        end;

                                                        v2397 = 1;
                                                        continue;
                                                    elseif v2397 == 5 then
                                                        v2397 = -1;

                                                        if v2396 > FLAG_PICKUP_RADIUS then
                                                            if flagState.pickupHoldNpcId == v2394.ShortId then
                                                                flagState.pickupHoldNpcId = nil;
                                                                flagState.pickupHoldAccum = 0;
                                                            end;

                                                            v2397 = 4;
                                                            continue;
                                                        end;

                                                        if flagState.pickupHoldNpcId ~= v2394.ShortId then
                                                            flagState.pickupHoldNpcId = v2394.ShortId;
                                                            flagState.pickupHoldAccum = 0;
                                                        end;

                                                        flagState.pickupHoldAccum = (flagState.pickupHoldAccum or 0) + p2380;

                                                        if v2381 > flagState.pickupHoldAccum then
                                                            v2397 = 4;
                                                            continue;
                                                        end;

                                                        u1221(u2384, u2387, v2394);
                                                        v2397 = 6;
                                                        continue;
                                                    elseif v2397 == 6 then
                                                        v2397 = -1;
                                                        break;
                                                    else
                                                        break;
                                                    end;
                                                end;
                                            end;
                                        end;
                                    elseif flagState.isEnemyHeld then
                                        v2391 = activeNpcs[flagState.holderNpcId];
                                        v2392 = isLiveFlagCarrierNpc(v2391);

                                        if v2392 then
                                            if v2391._isEnemyFlagCarrier == true and (v2391._carriedFlagOwner == u2384 and (v2391._carriedFlagCompIdx == u2387 and v2391.CompanyOwner == flagState.capturingPlayer)) then
                                                v2392 = v2391.CompanyIndex == flagState.capturingCompIdx;
                                            else
                                                v2392 = false;
                                            end;
                                        end;

                                        if v2392 then
                                            flagState.worldPos = v2391.Root.Position;

                                            if FLAG_CAPTURE_TIME <= flagState.captureAccum then
                                                flagState.captureConfirmAccum = (flagState.captureConfirmAccum or 0) + p2380;

                                                if v2383 <= flagState.captureConfirmAccum then
                                                    u365(u2384, u2387, flagState.capturingPlayer, flagState.capturingCompIdx);
                                                end;
                                            else
                                                flagState.captureConfirmAccum = 0;
                                            end;
                                        else
                                            v2393 = flagState.worldPos or (v2386._flagAnchor or v2386._cachedCenter) or v2386.anchorCF and v2386.anchorCF.Position;
                                            u355(u2384, u2387, v2393);
                                        end;
                                    end;
                                end;

                                v2388 = 4;
                                continue;
                            elseif v2388 == 3 then
                                v2388 = -1;
                                local v2417 = activeNpcs[flagState.holderNpcId];
                                local v2418 = isLiveFlagCarrierNpc(v2417);

                                if v2418 then
                                    if v2417._isEnemyFlagCarrier == true and (v2417._carriedFlagOwner == u2384 and (v2417._carriedFlagCompIdx == u2387 and v2417.CompanyOwner == flagState.capturingPlayer)) then
                                        v2418 = v2417.CompanyIndex == flagState.capturingCompIdx;
                                    else
                                        v2418 = false;
                                    end;
                                end;

                                if v2418 then
                                    flagState.worldPos = v2417.Root.Position;
                                    rememberFlagCarrierPosition(v2386, flagState.worldPos, flagState.holderNpcId);
                                    v2388 = 2;
                                    continue;
                                end;

                                u355(u2384, u2387, flagState.worldPos or (v2386._flagAnchor or v2386._cachedCenter) or v2386.anchorCF and v2386.anchorCF.Position);
                                v2388 = 4;
                                continue;
                            elseif v2388 == 4 then
                                v2388 = -1;
                                v2388 = 6;
                                continue;
                            elseif v2388 == 5 then
                                v2388 = -1;
                                local v2419 = activeNpcs[flagState.holderNpcId];

                                if not (isLiveFlagCarrierNpc(v2419) and (v2419._friendlyFlagCarrier == true and (v2419._carriedFlagOwner == u2384 and v2419._carriedFlagCompIdx == u2387))) then
                                    u355(u2384, u2387, flagState.worldPos or v2386._lastSafeFlagPosition or (v2386._flagAnchor or v2386._cachedCenter) or v2386.anchorCF and v2386.anchorCF.Position);
                                    v2388 = 1;
                                    continue;
                                end;

                                flagState.worldPos = v2419.Root.Position;
                                rememberFlagCarrierPosition(v2386, flagState.worldPos, flagState.holderNpcId);

                                if v2386.isBroken or (#v2386.slots <= 0 or v2386._flagReturnAttempt) then
                                    v2388 = 1;
                                    continue;
                                end;

                                u1191(u2384, u2387);
                                v2388 = 6;
                                continue;
                            elseif v2388 == 6 then
                                v2388 = -1;
                                break;
                            else
                                break;
                            end;
                        end;
                    end;
                end;
            end;

            u219.stepDepartedFlags(p2380, v2382);
        end,

        cancelNpcMove = cancelNpcMove,
        moveNpcTo = moveNpcTo,
        checkMountedSquares = u219.checkMountedSquares,

        updateNpcMovement = function(p2420, p2421) -- Line: 12073, Name: updateNpcMovement
            -- upvalues: u313 (ref), u219 (copy), u17 (ref), GameSettings (ref), companies (copy), updateNpcMovement (ref)
            if p2420._downUntil then
                if p2421 < p2420._downUntil then
                    return;
                end;

                p2420._downUntil = nil;
                u313(p2420);

                if p2420._usingPathfinder then
                    p2420._pathProgressAt = p2421;
                elseif p2420._moveTarget then
                    p2420._moveLastCheckTime = p2421;
                end;
            end;

            if p2420.ClassKey == "Cavalry" then
                local v2422;

                if #u219.braced > 0 then
                    v2422 = u219.braceContact(p2420.Root, p2420.CompanyOwner or p2420._testOwner, p2420);
                else
                    v2422 = false;
                end;

                u219.rideThrough(p2420, p2421);

                if v2422 then
                    return;
                end;

                if p2420._dying or p2420.Health <= 0 then
                    return;
                end;

                local v2423 = (p2421 or os.clock()) - (p2420.OrderToken or (-1 / 0));
                local v2424 = (v2423 < 0 or (v2423 >= 2.3 or not (p2420._moveTarget and (p2420.Root and not (p2420._clientAuthMovement or (p2420._usingPathfinder or (p2420._goingForFlag or (p2420._isEnemyFlagCarrier or (p2420._friendlyFlagCarrier or p2420.RegimentTarget ~= p2420._moveTarget))))))))) and 1 or u17.ridingStride(p2420.ShortId, v2423, (p2420._moveTarget - p2420.Root.Position).Magnitude);

                if p2420._moveTarget and not (p2420._usingPathfinder or p2420._clientAuthMovement) then
                    v2424 = v2424 * (p2420._bendPace or 1);
                end;

                if p2420.Root and p2420.Humanoid then
                    p2420._climb = p2420._climb or {};
                    v2424 = v2424 * GameSettings.RideGrade(p2420._climb, p2420.Root.Position, p2420.Humanoid.FloorMaterial ~= Enum.Material.Air, p2421 or os.clock());
                end;

                if math.abs(v2424 - (p2420._strideFactor or 1)) > 0.018 or v2424 == 1 and p2420._strideFactor then
                    if v2424 >= 1 then
                        v2424 = nil;
                    end;

                    p2420._strideFactor = v2424;
                    u313(p2420);
                end;
            end;

            if p2420._squareMarchCap or p2420._moveTarget and (p2420.CompanyOwner and p2420.ClassKey ~= "Cavalry") then
                local v2425 = companies[p2420.CompanyOwner];

                if v2425 then
                    v2425 = v2425[p2420.CompanyIndex];
                end;

                local v2426;

                if v2425 and v2425._squareReadyAt then
                    v2426 = u17.squareMarchCap(p2420, v2425, p2421) or nil;
                else
                    v2426 = nil;
                end;

                if v2426 ~= p2420._squareMarchCap and not (v2426 and (p2420._squareMarchCap and math.abs(v2426 - p2420._squareMarchCap) <= 0.25)) then
                    p2420._squareMarchCap = v2426;
                    u313(p2420);
                end;
            end;

            return updateNpcMovement(p2420, p2421);
        end,

        stepNpcNavigationProbes = stepNpcNavigationProbes,
        resolveFormationTarget = resolveFormationTarget,

        getPlayerCompanyMetrics = function(p2427) -- Line: 11905, Name: getPlayerCompanyMetrics
            -- upvalues: companies (copy), activeNpcs (copy)
            local v2428 = {
                companyCount = 0,
                livingTotal = 0,
                anyMelee = false,
                anyBroken = false
            };
            local v2429 = companies[p2427];

            if not v2429 then
                return v2428;
            end;

            for _, v in pairs(v2429) do
                v2428.companyCount = v2428.companyCount + 1;
                v2428.anyMelee = v2428.anyMelee or v.isMelee == true;
                v2428.anyBroken = v2428.anyBroken or v.isBroken == true;

                for _, v2 in ipairs(v.slots or {}) do
                    local v2430 = activeNpcs[v2];

                    if v2430 and ((tonumber(v2430.Health) or 0) > 0 and not v2430._dying) then
                        v2428.livingTotal = v2428.livingTotal + 1;
                    end;
                end;
            end;

            return v2428;
        end,

        getObjectivePresence = function(p2431, p2432) -- Line: 11931, Name: getObjectivePresence
            -- upvalues: GameSettings (ref), companies (copy), activeNpcs (copy)
            if typeof(p2431) ~= "Vector3" then
                return nil;
            end;

            local v2433 = tonumber(p2432) or 1;
            local math_max_ret = math.max(1, v2433);
            local v2434 = math_max_ret * math_max_ret;
            local v2435 = tonumber(GameSettings.KOTH_BOT_PRESENCE_WEIGHT) or 0;
            local math_max_ret2 = math.max(0, v2435);
            local v2436 = tonumber(GameSettings.KOTH_BOT_COMPANY_PRESENCE_CAP) or 0;
            local math_max_ret3 = math.max(0, v2436);
            local v2437 = tonumber(GameSettings.KOTH_BOT_TEAM_PRESENCE_CAP) or 0;
            local math_max_ret4 = math.max(0, v2437);
            local v2438 = { 0, 0 };
            local v2439 = { 0, 0 };

            for i, v in pairs(companies) do
                local v2440 = i.Team and string.upper(i.Team.Name) or "";
                local v2441 = v2440 == "ATTACKERS" and 1 or (v2440 == "DEFENDERS" and 2 or nil);

                if v2441 then
                    for _, v2 in pairs(v) do
                        local v2442 = 0;

                        for _, v3 in ipairs(v2.slots or {}) do
                            local v2443 = activeNpcs[v3];

                            if v2443 and (v2443.Health > 0 and (not v2443._dying and v2443.Root)) then
                                local v2444 = v2443.Root.Position - p2431;

                                if v2444:Dot(v2444) <= v2434 then
                                    v2442 = v2442 + 1;
                                end;
                            end;
                        end;

                        v2438[v2441] = v2438[v2441] + v2442;
                        v2439[v2441] = v2439[v2441] + math.min(v2442 * math_max_ret2, math_max_ret3);
                    end;

                    v2439[v2441] = math.min(v2439[v2441], math_max_ret4);
                end;
            end;

            return {
                presence = v2439,
                rawBots = v2438
            };
        end,

        spawnAllCompanies = u219.spawnAllCompanies
    };
end;

return u17;
