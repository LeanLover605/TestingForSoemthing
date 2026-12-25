local StaffPermissions = require(script.Parent.StaffPermissions);
local v1 = {};
local v2 = {};

for i in StaffPermissions.UserRoles do
    if StaffPermissions.Can(i, "PANEL_VIEW") then
        v1[i] = true;
    end;

    local CosmeticBadge = StaffPermissions.GetCosmeticBadge(i);

    if CosmeticBadge then
        v2[i] = CosmeticBadge;
    end;
end;

local table_freeze_ret = table.freeze(v1);
local table_freeze_ret2 = table.freeze(v2);
local v3 = {
    IsPrivatePlaytest = false,
    Version = "2.3.0-beta",
    OwnerUserId = 10358115563,
    CoOwnerUserId = 2787051639,
    DeveloperCompany = table.freeze({
        UserId = 10358115563,
        RegimentId = "rowboat_area51",
        Name = "51st \"Totally Historical\" Regiment",
        WeaponTimeMultiplier = 1,
        CombatRange = 500,
        DamageMultiplier = 1,
        IncomingDamageMultiplier = 0.94,
        AccuracyMultiplier = 1,
        MoraleLossMultiplier = 1,
        CompanyStrengthLossMultiplier = 1
    }),
    AdminUserIds = table_freeze_ret,
    CosmeticBadges = table_freeze_ret2,
    DeveloperPerks = {
        AccuracyMultiplier = 1,
        MeleeDamageMultiplier = 1,
        IncomingDamageMultiplier = 0.94,
        SafeRecoveryMultiplier = 1,
        MoraleLossMultiplier = 1,
        CompanyStrengthLossMultiplier = 1,
        UserIds = table.freeze({
            [10358115563] = true
        })
    },
    Audio = {
        UseBuiltInMusketFallback = true,
        MusketFallbackSoundId = "rbxassetid://117143350236972",
        MusketPlaybackSpeedMin = 0.92,
        MusketPlaybackSpeedMax = 0.98,
        EmergencyMusketSoundId = "rbxasset://sounds/snap.mp3",
        RankerOfficerSoundWeight = 1,
        RankerMusketSoundWeight = 5,
        OfficerPistolSoundWeight = 4,
        OfficerMusketSoundWeight = 2,
        PowderPourSoundId = "rbxassetid://88116362372668",
        RamrodSoundId = "rbxassetid://128039653216179",
        WindAmbienceSoundId = "rbxassetid://73605277760782",
        FlagWaveSoundId = "rbxassetid://128960126595780",
        DeathSoundVolume = 0.52,
        MusketCloseVolume = 0.9,
        MusketFarVolume = 0.45,
        ReloadVolume = 0.48,
        WindAmbienceVolume = 0.18,
        FlagWaveVolume = 0.16,
        ChantVolumeMultiplier = 1.5,
        MusketFireSoundIds = table.freeze({ "rbxassetid://104734366893223", "rbxassetid://132631652472878", "rbxassetid://121769263084473", "rbxassetid://88887487164466", "rbxassetid://122508213730497" }),
        OfficerFireSoundIds = table.freeze({ "rbxassetid://132631652472878", "rbxassetid://104734366893223" }),
        DeathSoundIds = table.freeze({ "rbxassetid://86298739121855", "rbxassetid://114464227844193", "rbxassetid://85964619475400", "rbxassetid://79498136171279", "rbxassetid://126645155359570", "rbxassetid://87645109019991", "rbxassetid://124044987668568", "rbxassetid://6108566293", "rbxassetid://17000725105", "rbxassetid://6108540937", "rbxassetid://6108565657" })
    },
    PublicServerLimits = {
        MaximumPlayers = 0,
        RedirectOverflowPlayers = false,
        MaximumSkirmisherLines = 2,
        MaximumSkirmisherLinesPerSide = 1
    },
    MenuSafety = {
        PostDeployCooldownSeconds = 12,
        RecentCasualtyCooldownSeconds = 8,
        UnsafeEnemyDistance = 42,
        LowStrengthRatio = 0.25
    },
    FlagStacking = {
        MinimumFlagDistance = 20,
        MaximumSeparationOffset = 5,
        RecoveryMultiplier = 0.15,
        PassiveLossPerSecond = 0.35
    },
    FlagSupport = {
        Mode = 4,
        FormationPullbackOffset = 14,
        ChargePullbackOffset = 12,
        LowStrengthExtraPullback = 6,
        MinimumRecoverySeparation = 12,
        RecoveryMultiplier = 1.2
    },
    MatchRules = {
        IndecisiveTicketDifference = 100
    },
    FinalPush = {
        TriggerRemainingSeconds = 300,
        ShortRoundFraction = 0.2,
        CinematicSeconds = 8
    },
    PublicServerConnection = {
        Enabled = false,
        ConnectionId = "NWB_PUBLIC_GLOBAL_V3",
        LeaseSeconds = 35,
        HeartbeatSeconds = 6
    }
};
local v4 = {
    TacticalFireModes = true,
    MeleeRework = true,
    FlagGuardSystem = true,
    SuppressionStates = true,
    TacticalAI = true,
    EndMatchReport = true,
    CompanyStrengthBands = true,
    TerrainEffects = true,
    MatchPresentation = true,
    HostedServers = false
};
local v5;

if game.GameId == 10605922284 then
    v5 = game.PlaceId == 129117266875770;
else
    v5 = false;
end;

v4.Cavalry = v5;
v3.FeatureFlags = v4;
v3.Stars = {
    Thresholds = { 248, 372, 495, 660, 825, 990, 1155, 1403, 1650, 1898 }
};
v3.Objectives = {
    BotDeathCost = 5,
    CompanyBreakCost = 77,
    CompanyOverrunCost = 500,
    CompanyScatterCost = 50,
    FlagCaptureCost = 200
};
v3.FireModes = {
    Free = {
        Id = "FREE",
        AccuracyMultiplier = 1,
        SuppressionMultiplier = 1,
        MinimumDelay = 0.05,
        MaximumDelay = 0.18
    },
    Volley = {
        Id = "VOLLEY",
        AccuracyMultiplier = 1.1,
        SuppressionMultiplier = 1.15,
        MinimumDelay = 0.05,
        MaximumDelay = 0.2,
        MaximumHoldSeconds = 1.25
    },
    Ripple = {
        Id = "RIPPLE",
        AccuracyMultiplier = 1.04,
        SuppressionMultiplier = 1.08,
        MinimumDelay = 0.05,
        MaximumDelay = 0.16,
        MaximumHoldSeconds = 0.8,
        MinimumReadyFraction = 0.6,
        ShotsPerBeat = 2,
        BeatIntervalSeconds = 0.11
    }
};
v3.FormationFire = {
    OutOfLineCohesion = 0.45,
    InLineCohesion = 0.8,
    OutOfLineAccuracyMultiplier = 0.9,
    InLineAccuracyMultiplier = 1.03
};
v3.Melee = {
    AttackCooldown = 1.35,
    AttackRange = 7,
    AttackDamage = 35,
    AttackDamageVsCavalry = 28,
    EntryStabDelay = 2,
    NormalDamage = 28,
    ChargeDamage = 38,
    MaximumAttackersPerTarget = 1,
    MinimumHitChance = 0.32,
    MaximumHitChance = 0.88,
    BaseHitChance = 0.72,
    ReadinessHitWeight = 0.38,
    CompanyStrengthReadinessWeight = 0.55,
    MoraleReadinessWeight = 0.3,
    StaminaReadinessWeight = 0.15,
    LocalSupportRadius = 8,
    LocalSupportMaximum = 4,
    LocalSupportHitWeight = 0.14,
    LocalSupportDamageBonus = 0.1,
    LoneAttackerThreshold = 0.25,
    LoneAttackerHitPenalty = 0.08,
    MaximumStamina = 100,
    AttackStaminaCost = 18,
    ChargeStaminaCost = 25,
    EngagedRecoveryPerSecond = 4,
    DisengagedRecoveryPerSecond = 12,
    MinimumReadinessDamageMultiplier = 0.88,
    MaximumReadinessDamageMultiplier = 1.04,
    MaximumRandomVariation = 0,
    MoraleDamageOnHit = 3,
    SuppressionOnHit = 5,
    SupportedPressureResistance = 0.25,
    WindupDuration = 0.48,
    RecoveryDuration = 0.48,
    TimingVariation = 0.04,
    ChargeHitBonus = 0.08,
    FlankHitBonus = 0.07,
    RearHitBonus = 0.12,
    FlankDamageMultiplier = 1.1,
    RearDamageMultiplier = 1.2,
    SapperDamageMultiplier = 1.1,
    ContactEngageRadius = 3.5,
    ContactMovementThreshold = 0.05,
    StationaryChargeShockMorale = 8,
    StationaryChargeShockCooldown = 10,
    DisengageGraceSeconds = 4,
    StationaryChargeShockFraction = 0.25,
    BraceDamageReduction = 0.2,
    BraceHitReduction = 0.12,
    BraceDuration = 1,
    MaximumPursuitDistance = 90,
    BrokenCompanyChaseDistance = 90,
    TargetSwitchMargin = 18,
    LowMoraleReactionMultiplier = 1.4,
    HighMoraleReactionMultiplier = 0.88,
    FormationFiles = 8,
    FormationSpacing = 2.6,
    FormationDepth = 2.5,
    MeetingSeparation = 5,
    FormationSlotTolerance = 3,
    FormationLeash = 4.5,
    MinimumOpponentSeparation = 2.35,
    LocalTargetRadius = 11.5,
    AttackRingForwardOffset = 3,
    AttackRingSideOffset = 1.5,
    ReservePressureDistance = 2.5,
    ContactMotionInterval = 0.18,
    ContactSideMovement = 2.15,
    ContactForwardMovement = 1.45,
    ContactStrafeSpeed = 2.6,
    ContactSurgeSpeed = 1.75,
    Steering = {
        LeashRadius = 10,
        HardLeashRadius = 16,
        TargetCoreRadius = 10,
        FalloffPower = 1.5,
        SeparationRadius = 3.4,
        SeparationWeight = 0.85,
        SeparationMax = 1,
        CoreRadius = 6.5,
        CorePushWeight = 0.55,
        OrbitRadius = 16,
        OrbitWeight = 0.6,
        MinCommitment = 0.62,
        MeleeRange = 7,
        RetreatRange = 4.5,
        RetreatWeight = 0.6,
        CoordinationRadius = 14,
        CoordinationReference = 30,
        CoordinationRefreshInterval = 0.25,
        CoordinationCurve = 0.55,
        CoordinationLeashBonus = 1.4,
        CoordinationRetreatRelief = 0.95,
        CoordinationCommitBonus = 0.9,
        CoordinationPushRelief = 0.95,
        SeparationRefreshInterval = 0.2,
        StepInterval = 0.11,
        Lookahead = 4.5,
        RetargetTolerance = 0.6,
        SideBias = 0.2,
        ZeroVertical = true
    },
    BearerStandoff = 10,
    CounterWindow = 1.35,
    CounterHitBonus = 0.12,
    CounterDamageMultiplier = 1.08,
    CounterWindupMultiplier = 0.78,
    UnansweredChargeSpeedThreshold = 1.5,
    UnansweredChargeDamageMultiplier = 1.18,
    UnansweredChargeMinimumDamage = 32,
    UnansweredChargeMoraleLoss = 5,
    UnansweredChargeSuppression = 7,
    UnansweredChargePressureSeconds = 1.5,
    ScreenInterceptionRadius = 6.5,
    ScreenInterceptionSeconds = 4,
    ScreenInterceptionAttackerDamageMultiplier = 0.72,
    ScreenInterceptionDefenderDamageMultiplier = 1.35,
    ScreenInterceptionMoraleLoss = 12,
    ScreenInterceptionSuppression = 16,
    ScreenInterceptionStrengthLossRate = -4.5,
    FeedbackMemorySeconds = 6,
    FeedbackSmoothing = 0.28,
    FeedbackCloseThreshold = 0.12,
    FeedbackDominatingThreshold = 0.48,
    PhaseContactDistance = 13,
    PhaseImpactSeconds = 2.25,
    PhaseContactResetSeconds = 2
};
v3.Momentum = {
    Duration = 15,
    SpeedMultiplier = 1.05,
    LossMultiplier = 0.9
};
v3.AimMovement = {
    WalkSpeedMultiplier = 0.85
};
v3.CompanyStrength = {
    CasualtyTickets = 2,
    NearRecoveryPerSecond = 1,
    FarRecoveryPerSecond = 3,
    CasualtyStrengthLossMultiplier = 0.85,
    SafeRecoveryBonusDistance = 150,
    SafeRecoveryBonusMultiplier = 1.15,
    StationaryRecoveryMultiplier = 1.1,
    StationaryRecoveryDelaySeconds = 2,
    StationarySpeedThreshold = 0.75,
    StationaryTargetTolerance = 2.5,
    CloseShootoutRange = 120,
    CloseShootoutLossMultiplier = 0.9,
    StrengthRegenBase = 1.6,
    StrengthRegenPerMember = 0.15,
    StrengthEnemyRangeStart = 80,
    StrengthEnemyRangeFalloff = 160,
    StrengthRangePower = 1.8,
    FlagRouteTime = 20,
    FlagRouteEscapeRange = 150,
    FlagMustBeHeld = true,
    RecoveryGraceSeconds = 4.5,
    RecoveryGraceMultiplier = 0.55,
    RecoveryMinimumRosterMultiplier = 0.6,
    FlagUnsafeRecoveryMultiplier = 0.15,
    BrokenFlagPressureThreshold = 0.25,
    BrokenFlagPressureRecoveryMultiplier = 0.5,
    PassivePressureMultiplier = 0.3,
    MeleePassiveLossFloor = -0.85,
    MeleeDeathCost = 1.5,
    MeleeDeathCostMultiplier = 1,
    ReinforcementDelaySeconds = 4,
    RangedDeathCostMultiplier = 1,
    MeleeEngagedShotDeathCostMultiplier = 0.5,
    UnansweredChargeLossRate = -2.2,
    MovingShotDeathCostRange = { 3, 5 },
    Bands = { {
            MinimumDistance = 180,
            Rate = 5,
            Reason = "SAFE DISTANCE"
        }, {
            MinimumDistance = 130,
            Rate = 2.5,
            Reason = "REFORMING"
        }, {
            MinimumDistance = 90,
            Rate = 0.8,
            Reason = "RECOVERING"
        }, {
            MinimumDistance = 0,
            Rate = 0,
            Reason = "ENGAGED"
        } }
};
v3.Chant = {
    AccuracyMultiplier = 1.05,
    PausePassiveMoraleLoss = true,
    ImmediateMoraleGain = 22,
    ImmediateSuppressionRecovery = 15
};
v3.MoraleRecovery = {
    FormationRadius = 8,
    FormationPerSecond = 0.5,
    FlagPerSecond = 0.3,
    ChantMinimumPerSecond = 1.75,
    ChantSilenceGraceSeconds = 20,
    ChantSilenceLossPerSecond = 0.1,
    ChantSilenceMinimumMorale = 70,
    MovingSpeedThreshold = 1.25
};
v3.FlagGuard = {
    AutomaticRetreatEnabled = false,
    MinimumGuards = 3,
    MaximumGuards = 3,
    LargeCompanyThreshold = 22,
    IncomingChargeDistance = 65,
    IncomingChargeReleaseDistance = 80,
    ChargeFollowOffset = 5,
    MaximumChargeFollowOffset = 8,
    BlobRearClearance = 1.5,
    NearBreakStrengthRatio = 0.25,
    NearBreakPullbackOffset = 9.5,
    BrokenPullbackOffset = 9.5,
    IncomingChargePullbackOffset = 6.5,
    DecisionHoldSeconds = 1.5,
    DecisionUpdateInterval = 0.2,
    DecisionRetargetDistance = 2.5,
    RamboThreatRadius = 14,
    RamboIsolationDistance = 16,
    RamboEvadeDistance = 2.5,
    BrokenThreatEvadeDistance = 1.5,
    OrbitRadius = 5.5,
    FollowTolerance = 2.75,
    FollowUpdateInterval = 0.15,
    CatchupDistance = 8,
    CatchupSpeedBonus = 0,
    EmergencyAssemblyRadius = 8,
    HardLeashDistance = 20,
    EngagementLeash = 24,
    ThreatRadius = 24,
    PickupBlockRadius = 8,
    PickupPreferenceRadius = 26,
    PickupPreferenceLeeway = 10,
    AlliedPickupDistanceAdvantage = 5,
    PickupProgressThreshold = 0.75,
    PickupStallTimeout = 1.5,
    PickupStallRetryDelay = 2.5,
    BrokenStolenFlagRecoveryRankers = 0,
    BearerMinimumBehindCenter = 2.5,
    RecoveryPriorityBonus = 1000,
    StolenFlagRecoveryRankers = 2,
    CapturedFlagEscorts = 2,
    CapturedFlagEscortThreatRadius = 22,
    CapturedFlagEscortOrbitRadius = 4.5,
    SuppressionResistance = 0.65,
    DeathShockResistance = 0.65,
    ShowMarker = false,
    MarkerDistance = 85,
    MarkerHeight = 3.25
};
v3.Suppression = {
    Maximum = 100,
    NearMissGain = 7,
    DecayPerSecond = 10,
    ChantDecayMultiplier = 2.25,
    BearerAuraRadius = 22,
    BearerAuraDecayMultiplier = 1.5,
    FlagMoraleSafeRadius = 28,
    FlagMoraleMaximumDistance = 70,
    FlagMoraleMinimumLossPerSecond = 0.15,
    FlagMoraleMaximumLossPerSecond = 0.65,
    FlagAdvanceMaximumNetMoraleLoss = 2,
    DeathShockRadius = 24,
    DeathShockGain = 12,
    DeathMoraleLoss = 2,
    AimPenaltyDegrees = 2.2,
    States = {
        SteadyMorale = 72,
        ShakenMorale = 50,
        RoutingMorale = 18,
        ShakenSuppression = 24,
        SuppressedSuppression = 48,
        PinnedSuppression = 74
    },
    SpeedMultipliers = {
        STEADY = 1,
        SHAKEN = 0.96,
        SUPPRESSED = 0.88,
        PINNED = 0.68,
        ROUTING = 0.78
    }
};
v3.TacticalAI = {
    TargetSearchIntervals = {
        STEADY = 0.3,
        SHAKEN = 0.42,
        SUPPRESSED = 0.62,
        PINNED = 1.1,
        ROUTING = 1.25
    },
    FlagCarrierPriority = 120,
    FlagThreatPriority = 650,
    BearerPriority = 15,
    CloseBearerPriorityRange = 120,
    CloseBearerPriorityBonus = 35,
    WoundedPriority = 55,
    SuppressedTargetPriority = 35,
    DistanceWeight = 0.16,
    DecisionNoise = 4,
    TargetMemorySeconds = 1.8,
    LineOfSightGraceSeconds = 0.35,
    TargetCompanyMemorySeconds = 2.6,
    TargetSwitchMargin = 24,
    TargetSaturationPenalty = 75,
    PreferredCompanyBonus = 48,
    FrontArcBonus = 20,
    RearArcPenalty = 36,
    LineOfSightBonus = 32,
    FormationMaintenanceInterval = 0.5,
    FormationSoftRecoveryDistance = 5.5,
    FormationHardRecoveryDistance = 14,
    FormationReissueCooldown = 1,
    FormationCohesionDistance = 8,
    FormationCatchupStartDistance = 11,
    FormationCatchupStopDistance = 7,
    FormationCatchupSpeedBonus = 1.5,
    NavigationProbeMinimumDistance = 3,
    NavigationFenceMaxHeight = 3.5,
    NavigationLookAhead = 36,
    NavigationReprobeInterval = 0.75,
    NavigationProbeBaseDelay = 0.12,
    NavigationProbeStagger = 0.045,
    NavigationProgressDistance = 0.8,
    NavigationNoProgressSeconds = 1.45,
    NavigationRetryCooldown = 0.35,
    LowMoraleAimTimeMultiplier = 1.25,
    HighMoraleAimTimeMultiplier = 0.92,
    LowMoraleReloadTimeMultiplier = 1.2,
    HighMoraleReloadTimeMultiplier = 0.98,
    SkirmisherCrouchWhileFiring = true,
    SkirmisherCrouchDepth = 0.52
};
v3.MatchReport = {
    DisplaySeconds = 9,
    KillValue = 20,
    FlagValue = 200
};
v3.MapSystem = {
    VotingEnabled = true,
    OptimizationEnabled = true,
    MeshRenderFidelity = "PERFORMANCE",
    SmallShadowSize = 10,
    NeutralizeNeonMapParts = true,
    RotationKeys = { "willingsweiher", "leipzig", "la-haye-sainte", "quatre-bras" },
    DecorationNameHints = { "leaf", "leaves", "foliage", "bush", "shrub", "flower", "fern", "branch", "limb", "pot", "debris" },
    NoShadowNameHints = { "tile", "ground", "dirt", "road", "pavement", "grass", "leaf", "foliage", "branch", "limb", "debris" }
};
v3.Performance = {
    SpatialUpdateHz = 20,
    NearReplicationHz = 15,
    CompanyUpdateHz = 10,
    CombatUpdateHz = 20,
    StatusUpdateHz = 10,
    MovementUpdateHz = 6,
    ClientRagdollPhysicsCap = 10,
    ClientRagdollStaticCap = 20,
    ClientInfiniteRagdollCap = 80,
    ClientEffectWorkChunk = 300,
    NpcSpawnsPerFrame = 3,
    MaxConcurrentPaths = 4,
    PathStartsPerFrame = 2,
    AssetOptimization = {
        DisableOutfitBackpacks = true,
        OutfitRenderFidelity = "PERFORMANCE",
        OutfitCastShadows = false,
        NpcBodyCastShadows = false,
        OutfitCanQuery = false,
        StripOutfitScripts = true,
        StripOutfitAudio = true,
        OutfitLodDistance = 600,
        CrowdedOutfitLodDistance = 420,
        HeavyOutfitLodDistance = 280,
        ExtremeOutfitLodDistance = 180,
        LowQualityLodMultiplier = 0.65,
        HighQualityLodMultiplier = 1.2,
        RoleVisualPartWarning = 28,
        RegimentVisualPartWarning = 120,
        MapPartWarning = 18000,
        MapEmitterWarning = 180,
        MapLightWarning = 140
    },
    Adaptive = {
        CrowdedNpcCount = 240,
        HeavyNpcCount = 440,
        ExtremeNpcCount = 720,
        CrowdedCombatDivisor = 2,
        HeavyCombatDivisor = 3,
        ExtremeCombatDivisor = 5,
        CrowdedStatusDivisor = 2,
        HeavyStatusDivisor = 3,
        ExtremeStatusDivisor = 5,
        CrowdedCompanyDivisor = 2,
        HeavyCompanyDivisor = 3,
        ExtremeCompanyDivisor = 5,
        CrowdedSpatialHz = 15,
        HeavySpatialHz = 10,
        ExtremeSpatialHz = 6,
        CrowdedNearHz = 12,
        HeavyNearHz = 8,
        ExtremeNearHz = 5,
        CrowdedNearRadius = 400,
        HeavyNearRadius = 300,
        ExtremeNearRadius = 220,
        CrowdedFarHz = 3,
        HeavyFarHz = 2,
        ExtremeFarHz = 0.75,
        CrowdedRagdollPhysicsCap = 5,
        HeavyRagdollPhysicsCap = 3,
        ExtremeRagdollPhysicsCap = 1,
        CrowdedRagdollStaticCap = 10,
        HeavyRagdollStaticCap = 6,
        ExtremeRagdollStaticCap = 3,
        CrowdedInfiniteRagdollCap = 24,
        HeavyInfiniteRagdollCap = 12,
        ExtremeInfiniteRagdollCap = 6
    },
    ClientPresets = {
        POTATO = {
            Shadows = "OFF",
            Effects = "OFF",
            WeatherDetail = "OFF",
            TerrainDecoration = false,
            Atmosphere = "OFF",
            Ragdolls = "OFF",
            Audio = "LOW",
            NpcUpdates = "LOW",
            OutfitDetail = "LOW",
            TextureQuality = "LOW",
            Accessories = "OFF",
            RandomCosmetics = "OFF",
            PostEffects = false,
            ShowFps = true
        },
        MINIMUM = {
            Shadows = "OFF",
            Effects = "OFF",
            WeatherDetail = "OFF",
            TerrainDecoration = false,
            Atmosphere = "OFF",
            Ragdolls = "OFF",
            Audio = "LOW",
            NpcUpdates = "LOW",
            OutfitDetail = "LOW",
            TextureQuality = "LOW",
            Accessories = "ON",
            RandomCosmetics = "OFF",
            PostEffects = false,
            ShowFps = true
        },
        LOW = {
            Shadows = "OFF",
            Effects = "REDUCED",
            WeatherDetail = "REDUCED",
            TerrainDecoration = false,
            Atmosphere = "REDUCED",
            Ragdolls = "LOW",
            Audio = "LOW",
            NpcUpdates = "LOW",
            OutfitDetail = "LOW",
            TextureQuality = "MEDIUM",
            Accessories = "ON",
            RandomCosmetics = "ON",
            PostEffects = false,
            ShowFps = false
        },
        BATTLE = {
            Shadows = "OFF",
            Effects = "REDUCED",
            WeatherDetail = "REDUCED",
            TerrainDecoration = false,
            Atmosphere = "REDUCED",
            Ragdolls = "LOW",
            Audio = "MEDIUM",
            NpcUpdates = "MEDIUM",
            OutfitDetail = "MEDIUM",
            TextureQuality = "HIGH",
            Accessories = "ON",
            RandomCosmetics = "OFF",
            PostEffects = false,
            ShowFps = false
        },
        BALANCED = {
            Shadows = "ON",
            Effects = "REDUCED",
            WeatherDetail = "REDUCED",
            TerrainDecoration = true,
            Atmosphere = "FULL",
            Ragdolls = "LOW",
            Audio = "MEDIUM",
            NpcUpdates = "MEDIUM",
            OutfitDetail = "MEDIUM",
            TextureQuality = "MEDIUM",
            Accessories = "ON",
            RandomCosmetics = "ON",
            PostEffects = true,
            ShowFps = false
        },
        HIGH = {
            Shadows = "ON",
            Effects = "FULL",
            WeatherDetail = "FULL",
            TerrainDecoration = true,
            Atmosphere = "FULL",
            Ragdolls = "FULL",
            Audio = "FULL",
            NpcUpdates = "HIGH",
            OutfitDetail = "HIGH",
            TextureQuality = "HIGH",
            Accessories = "ON",
            RandomCosmetics = "ON",
            PostEffects = true,
            ShowFps = false
        }
    }
};
v3.Terrain = {
    AttributeName = "NWB_TerrainType",
    CheckInterval = 0.45,
    StationaryRecheckSeconds = 2.5,
    MovementThreshold = 2.5,
    SpectatorSpawnTag = "NWB_SpectatorSpawn",
    HighGroundMinimum = 8,
    HighGroundMaximumRange = 150,
    HighGroundAccuracyMultiplier = 1.1,
    EnfiladeMinimumAspectRatio = 2,
    EnfiladeStartDot = 0.65,
    EnfiladeAccuracyMultiplier = 1.04,
    EnfiladeStationarySeconds = 2,
    EnfiladeMinimumCohesion = 0.8,
    EnfiladeMinimumMembers = 4,
    LiveGeometryMaximumAge = 1.5,
    PositionalSightMaximumAge = 0.25,
    PositionalSightMaximumMovement = 1.5,
    PositionalMaximumRange = 150,
    PositionalAccuracyCap = 1.12,
    HighGroundSuppressionResistance = 0.85,
    Ground = {
        SpeedMultiplier = 1
    },
    Road = {
        Tag = "NWB_Road",
        SpeedMultiplier = 1.08,
        NameHints = { "road", "roadway", "cobble", "cobblestone", "pavement" }
    },
    Mud = {
        Tag = "NWB_Mud",
        SpeedMultiplier = 0.75,
        NameHints = { "mud", "dirt", "bog" }
    },
    Snow = {
        Tag = "NWB_Snow",
        SpeedMultiplier = 0.92,
        NameHints = { "snow" }
    },
    Water = {
        Tag = "NWB_Water",
        SpeedMultiplier = 0.48,
        ArtilleryMaximumWadeDepth = 2.5,
        StuckSeconds = 1.6,
        HardRecoverySeconds = 4,
        RecoveryCooldown = 2,
        MaxSafeGroundDistance = 32,
        NameHints = { "water" }
    }
};

function v3.IsAdminUserId(p6: number) -- Line: 846
    -- upvalues: table_freeze_ret (copy)
    return table_freeze_ret[p6] == true;
end;

return table.freeze(v3);
