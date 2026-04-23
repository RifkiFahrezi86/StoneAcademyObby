local CourseConfig = {}

CourseConfig.Theme = {
    RockColor = Color3.fromRGB(110, 127, 148),
    TrimColor = Color3.fromRGB(243, 203, 118),
    AccentColor = Color3.fromRGB(86, 224, 226),
    DangerColor = Color3.fromRGB(255, 122, 96),
    DecorationColor = Color3.fromRGB(46, 61, 84),
    SkyAccent = Color3.fromRGB(188, 243, 255),
    DeepBackground = Color3.fromRGB(9, 18, 30),
    PanelTop = Color3.fromRGB(58, 82, 108),
    PanelBottom = Color3.fromRGB(16, 28, 41),
    HighlightGlow = Color3.fromRGB(255, 222, 161),
    FoamColor = Color3.fromRGB(235, 248, 255),
    MistColor = Color3.fromRGB(141, 211, 224),
}

CourseConfig.TextureIds = {
    RoughStone = "",
    Stone1 = "",
}

CourseConfig.StageCount = 7

CourseConfig.StageLabels = {
    [0] = "Base Camp",
    [1] = "Anchored Steps",
    [2] = "Balance Beam",
    [3] = "Event Ride",
    [4] = "Lava Rhythm",
    [5] = "Chunk Bridge",
    [6] = "Sky Gauntlet",
    [7] = "Summit Finish",
}

-- Per-stage color palettes for visual variety
CourseConfig.StagePalette = {
    [1] = {
        primary = Color3.fromRGB(124, 182, 232),
        secondary = Color3.fromRGB(88, 148, 210),
        glow = Color3.fromRGB(166, 218, 255),
    },
    [2] = {
        primary = Color3.fromRGB(108, 206, 152),
        secondary = Color3.fromRGB(72, 168, 118),
        glow = Color3.fromRGB(148, 238, 186),
    },
    [3] = {
        primary = Color3.fromRGB(168, 132, 224),
        secondary = Color3.fromRGB(128, 96, 196),
        glow = Color3.fromRGB(198, 172, 255),
    },
    [4] = {
        primary = Color3.fromRGB(255, 156, 106),
        secondary = Color3.fromRGB(224, 112, 72),
        glow = Color3.fromRGB(255, 192, 148),
    },
    [5] = {
        primary = Color3.fromRGB(142, 152, 168),
        secondary = Color3.fromRGB(96, 108, 128),
        glow = Color3.fromRGB(178, 192, 210),
    },
    [6] = {
        primary = Color3.fromRGB(108, 196, 224),
        secondary = Color3.fromRGB(72, 156, 192),
        glow = Color3.fromRGB(156, 228, 248),
    },
    [7] = {
        primary = Color3.fromRGB(243, 203, 118),
        secondary = Color3.fromRGB(212, 168, 82),
        glow = Color3.fromRGB(255, 232, 172),
    },
}

CourseConfig.LessonBoards = {
    {
        title = "Cara Bermain",
        body = "1) Tekan Play untuk mulai\n2) Sentuh checkpoint untuk simpan progres\n3) Finish secepat mungkin untuk bonus coin dan catatan waktu terbaik!",
    },
    {
        title = "Tips Pro",
        body = "Kumpulkan coin untuk membeli trail keren di Boutique. Claim daily reward setiap hari untuk streak bonus!",
    },
    {
        title = "Tantangan",
        body = "Kejar waktu terbaik untuk masuk Global Leaderboard. Selesaikan tanpa mati untuk achievement No Death Run!",
    },
}

CourseConfig.TutorialSteps = {
    {
        icon = "▶",
        title = "START",
        body = "Tekan Play dari menu atau navbar",
    },
    {
        icon = "🏁",
        title = "CHECKPOINT",
        body = "Sentuh pad untuk simpan progres",
    },
    {
        icon = "⏱",
        title = "FINISH",
        body = "Capai summit untuk reward dan catatan waktu",
    },
}

return CourseConfig