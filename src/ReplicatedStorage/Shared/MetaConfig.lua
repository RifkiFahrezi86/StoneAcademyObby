local MetaConfig = {}

MetaConfig.CountdownSeconds = 3
MetaConfig.CoinRespawnSeconds = 18
MetaConfig.CoinRewardDefault = 12
MetaConfig.CompletionReward = 160
MetaConfig.GlobalLeaderboardPageSize = 8
MetaConfig.GlobalLeaderboardRefreshSeconds = 20

MetaConfig.DailyRewards = {
    45,
    60,
    80,
    110,
    145,
    190,
    260,
}

-- Time bonus thresholds: finish under X seconds → bonus coins
MetaConfig.TimeBonusThresholds = {
    { maxSeconds = 60,  bonusCoins = 120, label = "Lightning Run" },
    { maxSeconds = 120, bonusCoins = 60,  label = "Speed Demon" },
    { maxSeconds = 180, bonusCoins = 30,  label = "Fast Finish" },
}

-- Achievement definitions
MetaConfig.Achievements = {
    {
        id = "FirstClear",
        name = "First Clear",
        description = "Selesaikan obby untuk pertama kali.",
        icon = "🏆",
        requirement = "wins >= 1",
    },
    {
        id = "SpeedDemon",
        name = "Speed Demon",
        description = "Finish dalam waktu kurang dari 2 menit.",
        icon = "⚡",
        requirement = "bestTime > 0 and bestTime <= 120",
    },
    {
        id = "NoDeathRun",
        name = "No Death Run",
        description = "Selesaikan run tanpa mati sama sekali.",
        icon = "💎",
        requirement = "noDeathClear",
    },
    {
        id = "CoinHoarder",
        name = "Coin Hoarder",
        description = "Kumpulkan total 500 coin.",
        icon = "💰",
        requirement = "totalCoinsEarned >= 500",
    },
    {
        id = "TrailMaster",
        name = "Trail Master",
        description = "Miliki 3 trail atau lebih.",
        icon = "🌈",
        requirement = "ownedTrailCount >= 3",
    },
    {
        id = "Streak7",
        name = "Weekly Warrior",
        description = "Capai daily streak 7 hari berturut-turut.",
        icon = "🔥",
        requirement = "dailyRewardStreak >= 7",
    },
    {
        id = "TenWins",
        name = "Veteran Runner",
        description = "Selesaikan obby 10 kali.",
        icon = "⭐",
        requirement = "wins >= 10",
    },
}

MetaConfig.TrailCatalog = {
    {
        id = "Classic",
        name = "Classic Glow",
        price = 0,
        colorA = Color3.fromRGB(255, 255, 255),
        colorB = Color3.fromRGB(208, 165, 96),
        lightColor = Color3.fromRGB(239, 224, 201),
        lifetime = 0.42,
        minLength = 0.08,
    },
    {
        id = "AquaPulse",
        name = "Aqua Pulse",
        price = 120,
        colorA = Color3.fromRGB(134, 243, 255),
        colorB = Color3.fromRGB(43, 127, 255),
        lightColor = Color3.fromRGB(108, 202, 255),
        lifetime = 0.52,
        minLength = 0.08,
    },
    {
        id = "Sunflare",
        name = "Sunflare",
        price = 220,
        colorA = Color3.fromRGB(255, 224, 122),
        colorB = Color3.fromRGB(255, 114, 84),
        lightColor = Color3.fromRGB(255, 177, 117),
        lifetime = 0.56,
        minLength = 0.08,
    },
    {
        id = "VoidMint",
        name = "Void Mint",
        price = 340,
        colorA = Color3.fromRGB(131, 255, 184),
        colorB = Color3.fromRGB(66, 79, 98),
        lightColor = Color3.fromRGB(124, 255, 193),
        lifetime = 0.6,
        minLength = 0.08,
    },
    {
        id = "RoyalNova",
        name = "Royal Nova",
        price = 480,
        colorA = Color3.fromRGB(255, 130, 196),
        colorB = Color3.fromRGB(121, 114, 255),
        lightColor = Color3.fromRGB(197, 156, 255),
        lifetime = 0.66,
        minLength = 0.08,
    },
    {
        id = "StormSurge",
        name = "Storm Surge",
        price = 600,
        colorA = Color3.fromRGB(82, 148, 255),
        colorB = Color3.fromRGB(36, 36, 82),
        lightColor = Color3.fromRGB(110, 168, 255),
        lifetime = 0.72,
        minLength = 0.06,
    },
    {
        id = "InfernoCrest",
        name = "Inferno Crest",
        price = 800,
        colorA = Color3.fromRGB(255, 96, 48),
        colorB = Color3.fromRGB(255, 200, 48),
        lightColor = Color3.fromRGB(255, 148, 72),
        lifetime = 0.78,
        minLength = 0.06,
    },
}

MetaConfig.CoinSpawns = {
    { position = Vector3.new(18, 5, -12), reward = 10 },
    { position = Vector3.new(64, 10, 15), reward = 10 },
    { position = Vector3.new(130, 14, 0), reward = 12 },
    { position = Vector3.new(190, 15, 18), reward = 12 },
    { position = Vector3.new(262, 14, -24), reward = 14 },
    { position = Vector3.new(350, 14, -14), reward = 16 },
    { position = Vector3.new(442, 22, 0), reward = 18 },
    { position = Vector3.new(486, 33, 0), reward = 20 },
    -- Stage 7 coins
    { position = Vector3.new(540, 30, -8), reward = 22 },
    { position = Vector3.new(590, 34, 12), reward = 24 },
    { position = Vector3.new(640, 38, -6), reward = 28 },
}

MetaConfig.Monetization = {
    gamepasses = {
        {
            key = "DoubleCoins",
            id = 0,
            name = "Double Coins",
            description = "Melipatgandakan coin dari collectible dan finish reward.",
        },
        {
            key = "VIP",
            id = 0,
            name = "VIP Lounge",
            description = "Membuka akses lounge eksklusif dan trail VIP Royal Nova.",
        },
    },
    devProducts = {
        {
            key = "CoinPackSmall",
            id = 0,
            name = "120 Coins",
            rewardCoins = 120,
        },
        {
            key = "CoinPackLarge",
            id = 0,
            name = "350 Coins",
            rewardCoins = 350,
        },
        {
            key = "SkipStage",
            id = 0,
            name = "Skip Stage",
            skipStages = 1,
        },
    },
}

return MetaConfig