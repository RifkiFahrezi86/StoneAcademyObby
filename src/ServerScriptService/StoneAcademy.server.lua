local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local Terrain = Workspace.Terrain
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Debris = game:GetService("Debris")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CourseConfig = require(Shared:WaitForChild("CourseConfig"))

local COURSE_NAME = "StoneAcademyCourse"
local RESPAWN_OFFSET = Vector3.new(0, 5, 0)

local courseModel = Workspace:FindFirstChild(COURSE_NAME)
if courseModel then
    courseModel:Destroy()
end

courseModel = Instance.new("Model")
courseModel.Name = COURSE_NAME
courseModel.Parent = Workspace

local checkpointPositions = {}
local checkpointTouchLock = {}

Workspace:SetAttribute("StoneBuildError", "")

local LOBBY_AMBIENCE_SOUND_ID = "rbxassetid://9112854440"
local CHECKPOINT_SOUND_ID = "rbxassetid://9113088820"
local FINISH_FANFARE_SOUND_ID = "rbxassetid://9113420779"
local LOBBY_MUSIC_SOUND_ID = "rbxassetid://1837849285"
local COIN_COLLECT_SOUND_ID = "rbxassetid://9114379873"
local WORLD_TEXT_ENABLED = true
local TUTORIAL_BOARDS_ENABLED = true

local function createOrReplaceEffect(parent, className, name)
    local existing = parent:FindFirstChild(name)
    if existing then
        existing:Destroy()
    end

    local effect = Instance.new(className)
    effect.Name = name
    effect.Parent = parent
    return effect
end

local function configureWorld()
    Workspace.Gravity = 196.2
    Workspace.FallenPartsDestroyHeight = -60

    Lighting.Brightness = 2.2
    Lighting.ClockTime = 14.2
    Lighting.Ambient = Color3.fromRGB(118, 122, 128)
    Lighting.OutdoorAmbient = Color3.fromRGB(144, 149, 158)
    Lighting.FogColor = CourseConfig.Theme.SkyAccent
    Lighting.FogStart = 120
    Lighting.FogEnd = 700

    Terrain.WaterColor = Color3.fromRGB(44, 94, 115)
    Terrain.WaterReflectance = 0.08
    Terrain.WaterTransparency = 0.32
    Terrain.WaterWaveSize = 0.18
    Terrain.WaterWaveSpeed = 6

    local atmosphere = createOrReplaceEffect(Lighting, "Atmosphere", "StoneAcademyAtmosphere")
    atmosphere.Color = CourseConfig.Theme.SkyAccent
    atmosphere.Decay = Color3.fromRGB(121, 129, 138)
    atmosphere.Density = 0.31
    atmosphere.Glare = 0.03
    atmosphere.Haze = 1.45

    local bloom = createOrReplaceEffect(Lighting, "BloomEffect", "StoneAcademyBloom")
    bloom.Intensity = 0.18
    bloom.Size = 18
    bloom.Threshold = 1.75

    local sunRays = createOrReplaceEffect(Lighting, "SunRaysEffect", "StoneAcademySunRays")
    sunRays.Intensity = 0.02
    sunRays.Spread = 0.64

    local colorCorrection = createOrReplaceEffect(Lighting, "ColorCorrectionEffect", "StoneAcademyColorCorrection")
    colorCorrection.Brightness = 0
    colorCorrection.Contrast = 0.05
    colorCorrection.Saturation = -0.03
    colorCorrection.TintColor = Color3.fromRGB(248, 242, 230)

    local clouds = createOrReplaceEffect(Terrain, "Clouds", "StoneAcademyClouds")
    clouds.Cover = 0.42
    clouds.Density = 0.71
    clouds.Color = Color3.fromRGB(251, 247, 238)
end

local function applyOptionalTexture(part, textureId)
    if textureId == "" then
        return
    end

    for _, face in ipairs(Enum.NormalId:GetEnumItems()) do
        local texture = Instance.new("Texture")
        texture.Face = face
        texture.Texture = "rbxassetid://" .. textureId
        texture.StudsPerTileU = 8
        texture.StudsPerTileV = 8
        texture.Parent = part
    end
end

local function createPart(name, size, cframe, properties)
    local part = Instance.new("Part")
    part.Name = name
    part.Size = size
    part.CFrame = cframe
    part.Anchored = true
    part.TopSurface = Enum.SurfaceType.Smooth
    part.BottomSurface = Enum.SurfaceType.Smooth
    part.Parent = courseModel

    for propertyName, value in pairs(properties or {}) do
        part[propertyName] = value
    end

    return part
end

local function createSound(parent, name, soundId, volume, looped, playbackSpeed, rollOffMaxDistance)
    local sound = Instance.new("Sound")
    sound.Name = name
    sound.SoundId = soundId
    sound.Volume = volume
    sound.Looped = looped == true
    sound.PlaybackSpeed = playbackSpeed or 1
    sound.RollOffMaxDistance = rollOffMaxDistance or 90
    sound.Parent = parent

    if sound.Looped then
        sound:Play()
    end

    return sound
end

local function playOneShotSound(parent, soundId, volume, playbackSpeed)
    local sound = createSound(parent, "OneShotSound", soundId, volume, false, playbackSpeed, 100)
    sound:Play()
    Debris:AddItem(sound, 4)
    return sound
end

local function addRoundedFrame(parent)
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 14)
    corner.Parent = parent

    local stroke = Instance.new("UIStroke")
    stroke.Color = CourseConfig.Theme.HighlightGlow
    stroke.Transparency = 0.62
    stroke.Thickness = 1.2
    stroke.Parent = parent
end

local function addPanelGradient(parent, topColor, bottomColor)
    local gradient = Instance.new("UIGradient")
    gradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, topColor),
        ColorSequenceKeypoint.new(1, bottomColor),
    })
    gradient.Rotation = 90
    gradient.Parent = parent
end

local function createTextSurface(part, face, title, body)
    local surfaceGui = Instance.new("SurfaceGui")
    surfaceGui.Face = face
    surfaceGui.PixelsPerStud = 42
    surfaceGui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
    surfaceGui.Parent = part

    local frame = Instance.new("Frame")
    frame.Size = UDim2.fromScale(1, 1)
    frame.BackgroundColor3 = CourseConfig.Theme.PanelBottom
    frame.BackgroundTransparency = 0.04
    frame.Parent = surfaceGui
    addRoundedFrame(frame)
    addPanelGradient(frame, CourseConfig.Theme.PanelTop, CourseConfig.Theme.PanelBottom)

    local glowBar = Instance.new("Frame")
    glowBar.BackgroundColor3 = CourseConfig.Theme.TrimColor
    glowBar.BorderSizePixel = 0
    glowBar.Position = UDim2.fromOffset(16, 14)
    glowBar.Size = UDim2.new(0.26, 0, 0, 8)
    glowBar.Parent = frame
    local glowBarCorner = Instance.new("UICorner")
    glowBarCorner.CornerRadius = UDim.new(1, 0)
    glowBarCorner.Parent = glowBar

    local padding = Instance.new("UIPadding")
    padding.PaddingTop = UDim.new(0, 28)
    padding.PaddingBottom = UDim.new(0, 16)
    padding.PaddingLeft = UDim.new(0, 16)
    padding.PaddingRight = UDim.new(0, 16)
    padding.Parent = frame

    local titleLabel = Instance.new("TextLabel")
    titleLabel.BackgroundTransparency = 1
    titleLabel.Size = UDim2.new(1, 0, 0, 54)
    titleLabel.Font = Enum.Font.GothamBlack
    titleLabel.TextColor3 = CourseConfig.Theme.TrimColor
    titleLabel.TextScaled = true
    titleLabel.Text = title
    titleLabel.Parent = frame

    local bodyLabel = Instance.new("TextLabel")
    bodyLabel.BackgroundTransparency = 1
    bodyLabel.Position = UDim2.new(0, 0, 0, 62)
    bodyLabel.Size = UDim2.new(1, 0, 1, -62)
    bodyLabel.Font = Enum.Font.GothamMedium
    bodyLabel.TextColor3 = Color3.fromRGB(243, 246, 250)
    bodyLabel.TextSize = 24
    bodyLabel.TextWrapped = true
    bodyLabel.TextXAlignment = Enum.TextXAlignment.Left
    bodyLabel.TextYAlignment = Enum.TextYAlignment.Top
    bodyLabel.Text = body
    bodyLabel.Parent = frame
end

local function createBillboard(part, title, subtitle)
    local attachment = Instance.new("Attachment")
    attachment.Parent = part

    local billboard = Instance.new("BillboardGui")
    billboard.Adornee = attachment
    billboard.AlwaysOnTop = true
    billboard.ExtentsOffsetWorldSpace = Vector3.new(0, 5.6, 0)
    billboard.Size = UDim2.fromOffset(200, 82)
    billboard.Parent = part

    local frame = Instance.new("Frame")
    frame.Size = UDim2.fromScale(1, 1)
    frame.BackgroundColor3 = CourseConfig.Theme.PanelBottom
    frame.BackgroundTransparency = 0.04
    frame.Parent = billboard
    addRoundedFrame(frame)
    addPanelGradient(frame, CourseConfig.Theme.PanelTop, CourseConfig.Theme.PanelBottom)

    local titleLabel = Instance.new("TextLabel")
    titleLabel.BackgroundTransparency = 1
    titleLabel.Size = UDim2.new(1, 0, 0.55, 0)
    titleLabel.Font = Enum.Font.GothamBlack
    titleLabel.TextScaled = true
    titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    titleLabel.Text = title
    titleLabel.Parent = frame

    local subtitleLabel = Instance.new("TextLabel")
    subtitleLabel.BackgroundTransparency = 1
    subtitleLabel.Position = UDim2.new(0, 0, 0.52, 0)
    subtitleLabel.Size = UDim2.new(1, 0, 0.42, 0)
    subtitleLabel.Font = Enum.Font.GothamMedium
    subtitleLabel.TextScaled = true
    subtitleLabel.TextColor3 = CourseConfig.Theme.TrimColor
    subtitleLabel.Text = subtitle
    subtitleLabel.Parent = frame
end

local function createGlowCap(name, size, cframe, color)
    local cap = createPart(name, size, cframe, {
        Material = Enum.Material.Neon,
        Color = color,
        Transparency = 0.16,
        CanCollide = false,
        CanTouch = false,
        CanQuery = false,
        CastShadow = false,
    })

    return cap
end

local function createBeacon(name, position, color)
    local pedestal = createPart(name .. "Pedestal", Vector3.new(5, 3, 5), CFrame.new(position + Vector3.new(0, 1.5, 0)), {
        Material = Enum.Material.Slate,
        Color = CourseConfig.Theme.DecorationColor,
    })
    local pedestalTrim = createGlowCap(name .. "PedestalTrim", Vector3.new(3.8, 0.28, 3.8), CFrame.new(position + Vector3.new(0, 3.1, 0)), color)
    local core = createPart(name .. "Core", Vector3.new(1.4, 12, 1.4), CFrame.new(position + Vector3.new(0, 9.5, 0)), {
        Material = Enum.Material.Neon,
        Color = color,
        Transparency = 0.1,
        CanCollide = false,
        CanTouch = false,
        CanQuery = false,
        CastShadow = false,
    })
    local orb = createPart(name .. "Orb", Vector3.new(3.2, 3.2, 3.2), CFrame.new(position + Vector3.new(0, 16, 0)), {
        Shape = Enum.PartType.Ball,
        Material = Enum.Material.Neon,
        Color = color,
        CanCollide = false,
        CanTouch = false,
        CanQuery = false,
        CastShadow = false,
    })

    pedestalTrim.Transparency = 0.08
    applyOptionalTexture(pedestal, CourseConfig.TextureIds.Stone1)

    local pointLight = Instance.new("PointLight")
    pointLight.Range = 28
    pointLight.Brightness = 2.4
    pointLight.Color = color
    pointLight.Parent = orb

    local emitter = Instance.new("ParticleEmitter")
    emitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
    emitter.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, color),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255)),
    })
    emitter.LightEmission = 0.65
    emitter.Lifetime = NumberRange.new(0.8, 1.4)
    emitter.Speed = NumberRange.new(0.2, 1.4)
    emitter.Rate = 6
    emitter.SpreadAngle = Vector2.new(30, 30)
    emitter.Parent = orb

    return pedestal, core, orb
end

local function createFloatingRockCluster(namePrefix, center)
    local formations = {
        {
            offset = Vector3.new(-15, 18, -12),
            size = Vector3.new(10, 7, 12),
            rotation = Vector3.new(24, 18, 8),
        },
        {
            offset = Vector3.new(-2, 24, 10),
            size = Vector3.new(12, 8, 10),
            rotation = Vector3.new(16, -20, 14),
        },
        {
            offset = Vector3.new(14, 20, -6),
            size = Vector3.new(8, 6, 8),
            rotation = Vector3.new(30, 12, -18),
        },
    }

    for index, formation in ipairs(formations) do
        local rock = createPart(namePrefix .. index, formation.size, CFrame.new(center + formation.offset) * CFrame.Angles(math.rad(formation.rotation.X), math.rad(formation.rotation.Y), math.rad(formation.rotation.Z)), {
            Material = Enum.Material.Rock,
            Color = CourseConfig.Theme.DecorationColor,
        })
        applyOptionalTexture(rock, CourseConfig.TextureIds.RoughStone)

        local shard = createPart(namePrefix .. "Crystal" .. index, Vector3.new(1.4, 6.5, 1.4), CFrame.new(center + formation.offset + Vector3.new(0, 5.5, 0)) * CFrame.Angles(math.rad(8), 0, math.rad(26)), {
            Material = Enum.Material.SmoothPlastic,
            Color = index % 2 == 0 and CourseConfig.Theme.AccentColor or CourseConfig.Theme.TrimColor,
            CanCollide = false,
            CanTouch = false,
            CanQuery = false,
            CastShadow = false,
        })
        shard.Transparency = 0.08

        local shardLight = Instance.new("PointLight")
        shardLight.Range = 10
        shardLight.Brightness = 0.8
        shardLight.Color = shard.Color
        shardLight.Parent = shard
    end
end

local function createPalmTree(namePrefix, basePosition)
    local leafColor = Color3.fromRGB(67, 174, 128)
    local trunkColor = Color3.fromRGB(133, 102, 74)
    local trunkSegments = {
        { offset = Vector3.new(0, 2.2, 0), rotation = Vector3.new(0, 0, -6), size = Vector3.new(2, 4, 2) },
        { offset = Vector3.new(0.3, 5.6, 0), rotation = Vector3.new(0, 0, -10), size = Vector3.new(1.8, 4.2, 1.8) },
        { offset = Vector3.new(0.9, 8.9, 0), rotation = Vector3.new(0, 0, -14), size = Vector3.new(1.6, 3.8, 1.6) },
    }

    for index, segment in ipairs(trunkSegments) do
        createPart(namePrefix .. "Trunk" .. index, segment.size, CFrame.new(basePosition + segment.offset) * CFrame.Angles(math.rad(segment.rotation.X), math.rad(segment.rotation.Y), math.rad(segment.rotation.Z)), {
            Material = Enum.Material.Wood,
            Color = trunkColor,
        })
    end

    local canopyOrigin = basePosition + Vector3.new(1.6, 10.6, 0)
    local leafRotations = {
        Vector3.new(18, 0, 10),
        Vector3.new(10, 72, -8),
        Vector3.new(16, 144, 12),
        Vector3.new(8, 216, -10),
        Vector3.new(14, 288, 6),
    }

    for index, rotation in ipairs(leafRotations) do
        createPart(namePrefix .. "Leaf" .. index, Vector3.new(14, 0.6, 3), CFrame.new(canopyOrigin) * CFrame.Angles(math.rad(rotation.X), math.rad(rotation.Y), math.rad(rotation.Z)), {
            Material = Enum.Material.SmoothPlastic,
            Color = leafColor,
            CanCollide = false,
            CanTouch = false,
            CanQuery = false,
        })
    end

    for index, coconutOffset in ipairs({Vector3.new(0.4, 9.8, 1.2), Vector3.new(1.2, 9.6, -0.8), Vector3.new(1.7, 9.9, 0.1)}) do
        createPart(namePrefix .. "Coconut" .. index, Vector3.new(1.2, 1.2, 1.2), CFrame.new(basePosition + coconutOffset), {
            Shape = Enum.PartType.Ball,
            Material = Enum.Material.SmoothPlastic,
            Color = Color3.fromRGB(83, 60, 41),
        })
    end
end

local function createDock(namePrefix, center, size)
    local deck = createPart(namePrefix .. "Deck", size, CFrame.new(center + Vector3.new(0, 0.6, 0)), {
        Material = Enum.Material.WoodPlanks,
        Color = Color3.fromRGB(162, 126, 85),
    })
    local glow = createGlowCap(namePrefix .. "Glow", Vector3.new(size.X - 4, 0.18, size.Z - 2), deck.CFrame * CFrame.new(0, -0.5, 0), CourseConfig.Theme.HighlightGlow)
    glow.Transparency = 0.9

    for _, xOffset in ipairs({-(size.X / 2) + 2, (size.X / 2) - 2}) do
        for _, zOffset in ipairs({-(size.Z / 2) + 2, (size.Z / 2) - 2}) do
            createPart(namePrefix .. "Post" .. tostring(xOffset) .. tostring(zOffset), Vector3.new(1.2, 6, 1.2), CFrame.new(center + Vector3.new(xOffset, -2.4, zOffset)), {
                Material = Enum.Material.Wood,
                Color = Color3.fromRGB(108, 78, 56),
            })
        end
    end
end

local function createBuoy(namePrefix, position, color)
    local base = createPart(namePrefix .. "Float", Vector3.new(2.8, 2.8, 2.8), CFrame.new(position), {
        Shape = Enum.PartType.Ball,
        Material = Enum.Material.SmoothPlastic,
        Color = color,
        CanCollide = false,
        CanTouch = false,
        CanQuery = false,
    })
    local pole = createPart(namePrefix .. "Pole", Vector3.new(0.45, 5.5, 0.45), CFrame.new(position + Vector3.new(0, 4.1, 0)), {
        Material = Enum.Material.Metal,
        Color = Color3.fromRGB(230, 235, 241),
        CanCollide = false,
        CanTouch = false,
        CanQuery = false,
    })
    local lightOrb = createPart(namePrefix .. "Light", Vector3.new(1.3, 1.3, 1.3), CFrame.new(position + Vector3.new(0, 6.9, 0)), {
        Shape = Enum.PartType.Ball,
        Material = Enum.Material.Neon,
        Color = CourseConfig.Theme.TrimColor,
        CanCollide = false,
        CanTouch = false,
        CanQuery = false,
    })

    local pointLight = Instance.new("PointLight")
    pointLight.Color = CourseConfig.Theme.TrimColor
    pointLight.Range = 14
    pointLight.Brightness = 1.4
    pointLight.Parent = lightOrb

    TweenService:Create(base, TweenInfo.new(2.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {
        Position = base.Position + Vector3.new(0, 1.1, 0),
    }):Play()
    TweenService:Create(pole, TweenInfo.new(2.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {
        Position = pole.Position + Vector3.new(0, 1.1, 0),
    }):Play()
    TweenService:Create(lightOrb, TweenInfo.new(2.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {
        Position = lightOrb.Position + Vector3.new(0, 1.1, 0),
    }):Play()
end

local function createAmbientMist(namePrefix, position, size, rate)
    local anchor = createPart(namePrefix .. "Anchor", size, CFrame.new(position), {
        Transparency = 1,
        CanCollide = false,
        CanTouch = false,
        CanQuery = false,
        CastShadow = false,
    })

    local attachment = Instance.new("Attachment")
    attachment.Parent = anchor

    local mist = Instance.new("ParticleEmitter")
    mist.Texture = "rbxasset://textures/particles/smoke_main.dds"
    mist.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, CourseConfig.Theme.FoamColor),
        ColorSequenceKeypoint.new(1, CourseConfig.Theme.AccentColor),
    })
    mist.LightEmission = 0.2
    mist.Lifetime = NumberRange.new(3.2, 4.8)
    mist.Rate = rate or 10
    mist.Rotation = NumberRange.new(0, 360)
    mist.RotSpeed = NumberRange.new(-16, 16)
    mist.Size = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 3.2),
        NumberSequenceKeypoint.new(0.55, 7.5),
        NumberSequenceKeypoint.new(1, 10.5),
    })
    mist.Speed = NumberRange.new(0.6, 1.3)
    mist.SpreadAngle = Vector2.new(24, 24)
    mist.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.72),
        NumberSequenceKeypoint.new(0.35, 0.56),
        NumberSequenceKeypoint.new(1, 1),
    })
    mist.Parent = attachment

    local sparkles = Instance.new("ParticleEmitter")
    sparkles.Texture = "rbxasset://textures/particles/sparkles_main.dds"
    sparkles.Color = ColorSequence.new(CourseConfig.Theme.HighlightGlow)
    sparkles.LightEmission = 0.72
    sparkles.Lifetime = NumberRange.new(1.6, 2.2)
    sparkles.Rate = math.max(3, math.floor((rate or 10) * 0.35))
    sparkles.Size = NumberSequence.new(0.35, 0.1)
    sparkles.Speed = NumberRange.new(0.2, 0.6)
    sparkles.SpreadAngle = Vector2.new(16, 16)
    sparkles.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.25),
        NumberSequenceKeypoint.new(1, 1),
    })
    sparkles.Parent = attachment

    return anchor
end

local function createMenuCameraRig(anchorPosition, focusPosition)
    createPart("MenuCameraAnchor", Vector3.new(1, 1, 1), CFrame.new(anchorPosition), {
        Transparency = 1,
        CanCollide = false,
        CanTouch = false,
        CanQuery = false,
        CastShadow = false,
    })
    createPart("MenuCameraFocus", Vector3.new(1, 1, 1), CFrame.new(focusPosition), {
        Transparency = 1,
        CanCollide = false,
        CanTouch = false,
        CanQuery = false,
        CastShadow = false,
    })
end

local function createCoastalLobby()
    local sandbar = createPart("LobbySandbar", Vector3.new(154, 2, 88), CFrame.new(-6, -1.8, 0), {
        Material = Enum.Material.Sand,
        Color = Color3.fromRGB(227, 203, 152),
    })
    sandbar.Transparency = 0.04

    local northWater = createPart("LobbyOceanNorth", Vector3.new(190, 1.2, 58), CFrame.new(-4, -3.3, -42), {
        Material = Enum.Material.Glass,
        Color = Color3.fromRGB(76, 196, 214),
        Transparency = 0.34,
        Reflectance = 0.06,
        CanCollide = false,
        CanTouch = false,
        CanQuery = false,
        CastShadow = false,
    })
    local southWater = createPart("LobbyOceanSouth", Vector3.new(190, 1.2, 58), CFrame.new(-4, -3.3, 42), {
        Material = Enum.Material.Glass,
        Color = Color3.fromRGB(76, 196, 214),
        Transparency = 0.34,
        Reflectance = 0.06,
        CanCollide = false,
        CanTouch = false,
        CanQuery = false,
        CastShadow = false,
    })

    createGlowCap("LobbyFoamNorth", Vector3.new(108, 0.18, 4), northWater.CFrame * CFrame.new(0, 0.72, 26), CourseConfig.Theme.FoamColor).Transparency = 0.6
    createGlowCap("LobbyFoamSouth", Vector3.new(108, 0.18, 4), southWater.CFrame * CFrame.new(0, 0.72, -26), CourseConfig.Theme.FoamColor).Transparency = 0.6

    createDock("NorthDock", Vector3.new(34, -0.2, -24), Vector3.new(34, 1, 12))
    createDock("SouthDock", Vector3.new(-32, -0.2, 24), Vector3.new(30, 1, 12))

    createPalmTree("PalmNorthA", Vector3.new(-52, -0.8, -28))
    createPalmTree("PalmNorthB", Vector3.new(58, -0.8, -20))
    createPalmTree("PalmSouthA", Vector3.new(-58, -0.8, 24))
    createPalmTree("PalmSouthB", Vector3.new(52, -0.8, 30))

    createBuoy("BuoyNorth", Vector3.new(64, -2.2, -46), CourseConfig.Theme.AccentColor)
    createBuoy("BuoySouth", Vector3.new(-60, -2.2, 48), Color3.fromRGB(255, 154, 113))

    createAmbientMist("LobbyMistNorth", Vector3.new(26, -1.4, -38), Vector3.new(6, 6, 6), 12)
    createAmbientMist("LobbyMistSouth", Vector3.new(-18, -1.4, 38), Vector3.new(6, 6, 6), 11)
    createAmbientMist("LobbyMistCenter", Vector3.new(0, 1.8, 0), Vector3.new(6, 8, 6), 7)

    createMenuCameraRig(Vector3.new(-62, 20, -40), Vector3.new(4, 6, 0))
end

local function createCheckpointSetpiece(stageNumber, position, isFinish)
    local color = isFinish and CourseConfig.Theme.AccentColor or CourseConfig.Theme.TrimColor
    local sideOffset = isFinish and 18 or 16
    local beaconHeight = position.Y - 1

    createBeacon("Checkpoint" .. stageNumber .. "LeftBeacon", Vector3.new(position.X, beaconHeight, position.Z - sideOffset), color)
    createBeacon("Checkpoint" .. stageNumber .. "RightBeacon", Vector3.new(position.X, beaconHeight, position.Z + sideOffset), color)

    if isFinish then
        createGlowCap("Checkpoint" .. stageNumber .. "Halo", Vector3.new(20, 0.35, 20), CFrame.new(position + Vector3.new(0, 8.8, 0)), color)
        createFloatingRockCluster("FinishSkyRock_", position + Vector3.new(0, 4, 0))
    end
end

local function createShowcaseDais(namePrefix, center, size, color)
    local base = createPart(namePrefix .. "Base", size, CFrame.new(center + Vector3.new(0, -(size.Y / 2), 0)), {
        Material = Enum.Material.Slate,
        Color = CourseConfig.Theme.DecorationColor,
    })
    local trim = createGlowCap(namePrefix .. "Trim", Vector3.new(size.X - 8, 0.35, size.Z - 8), CFrame.new(center + Vector3.new(0, 0.25, 0)), color)
    local underGlow = createGlowCap(namePrefix .. "UnderGlow", Vector3.new(size.X - 18, 0.22, size.Z - 18), CFrame.new(center + Vector3.new(0, -0.2, 0)), CourseConfig.Theme.HighlightGlow)

    applyOptionalTexture(base, CourseConfig.TextureIds.RoughStone)
    trim.Transparency = 0.1
    underGlow.Transparency = 0.86
end

local function createLobbyPortal(namePrefix, center, accentColor)
    local outerRing = createPart(namePrefix .. "OuterRing", Vector3.new(1, 14, 14), CFrame.new(center) * CFrame.Angles(0, 0, math.rad(90)), {
        Shape = Enum.PartType.Cylinder,
        Material = Enum.Material.ForceField,
        Color = accentColor,
        Transparency = 0.58,
        CanCollide = false,
        CanTouch = false,
        CanQuery = false,
        CastShadow = false,
    })
    local innerRing = createPart(namePrefix .. "InnerRing", Vector3.new(1, 9, 9), CFrame.new(center) * CFrame.Angles(0, 0, math.rad(90)), {
        Shape = Enum.PartType.Cylinder,
        Material = Enum.Material.ForceField,
        Color = CourseConfig.Theme.TrimColor,
        Transparency = 0.68,
        CanCollide = false,
        CanTouch = false,
        CanQuery = false,
        CastShadow = false,
    })
    local core = createPart(namePrefix .. "Core", Vector3.new(5.5, 5.5, 5.5), CFrame.new(center), {
        Shape = Enum.PartType.Ball,
        Material = Enum.Material.ForceField,
        Color = accentColor,
        Transparency = 0.58,
        CanCollide = false,
        CanTouch = false,
        CanQuery = false,
        CastShadow = false,
    })

    local light = Instance.new("PointLight")
    light.Range = 15
    light.Brightness = 0.9
    light.Color = accentColor
    light.Parent = core

    TweenService:Create(outerRing, TweenInfo.new(9, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1), {
        Orientation = outerRing.Orientation + Vector3.new(0, 360, 0),
    }):Play()

    TweenService:Create(innerRing, TweenInfo.new(7, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1), {
        Orientation = innerRing.Orientation + Vector3.new(0, -360, 0),
    }):Play()

    return outerRing, innerRing, core
end

local function createStoreTotem(namePrefix, basePosition, accentColor, title, body)
    local pedestal = createPart(namePrefix .. "Pedestal", Vector3.new(10, 4, 10), CFrame.new(basePosition + Vector3.new(0, 2, 0)), {
        Material = Enum.Material.Slate,
        Color = CourseConfig.Theme.DecorationColor,
    })
    local crystal = createPart(namePrefix .. "Crystal", Vector3.new(2.2, 8, 2.2), CFrame.new(basePosition + Vector3.new(0, 9, 0)) * CFrame.Angles(math.rad(8), 0, math.rad(20)), {
        Material = Enum.Material.SmoothPlastic,
        Color = accentColor,
        CanCollide = false,
        CanTouch = false,
        CanQuery = false,
        CastShadow = false,
    })

    applyOptionalTexture(pedestal, CourseConfig.TextureIds.RoughStone)
    createGlowCap(namePrefix .. "Trim", Vector3.new(7.5, 0.3, 7.5), CFrame.new(basePosition + Vector3.new(0, 4.15, 0)), accentColor)

    if WORLD_TEXT_ENABLED then
        local board = createPart(namePrefix .. "Board", Vector3.new(12, 10, 1), CFrame.new(basePosition + Vector3.new(0, 10, -5.5)), {
            Material = Enum.Material.Slate,
            Color = CourseConfig.Theme.DecorationColor,
        })
        createTextSurface(board, Enum.NormalId.Front, title, body)
        createTextSurface(board, Enum.NormalId.Back, title, body)
    end

    local crystalLight = Instance.new("PointLight")
    crystalLight.Range = 18
    crystalLight.Brightness = 1.5
    crystalLight.Color = accentColor
    crystalLight.Parent = crystal
end

local function createLobbyWelcomeDeck()
    createShowcaseDais("LobbyWelcomeDeck", Vector3.new(10, 4, 26), Vector3.new(34, 4, 14), CourseConfig.Theme.TrimColor)

    local leftChip = createPart("LobbyDailyChip", Vector3.new(8, 2, 4), CFrame.new(-3, 5.5, 30), {
        Material = Enum.Material.Metal,
        Color = CourseConfig.Theme.TrimColor,
    })

    local rightChip = createPart("LobbyRankChip", Vector3.new(8, 2, 4), CFrame.new(23, 5.5, 30), {
        Material = Enum.Material.Metal,
        Color = CourseConfig.Theme.AccentColor,
    })

    if WORLD_TEXT_ENABLED then
        local board = createPart("LobbyWelcomeBoard", Vector3.new(22, 10, 1), CFrame.new(10, 11, 19), {
            Material = Enum.Material.Slate,
            Color = CourseConfig.Theme.DecorationColor,
        })
        createTextSurface(board, Enum.NormalId.Front, "WELCOME BACK", "Claim daily reward, chase top time, and clear every stage for a stronger wins rank.")
        createTextSurface(board, Enum.NormalId.Back, "WELCOME BACK", "Claim daily reward, chase top time, and clear every stage for a stronger wins rank.")
        createBillboard(leftChip, "DAILY", "Claim Ready")
        createBillboard(rightChip, "RANKED", "Time + Wins")
    end
end

local function createAmbientSoundscape()
    local ambienceAnchor = createPart("LobbyAmbienceAnchor", Vector3.new(1, 1, 1), CFrame.new(-6, 8, 14), {
        Transparency = 1,
        CanCollide = false,
        CanTouch = false,
        CanQuery = false,
        CastShadow = false,
    })

    createSound(ambienceAnchor, "LobbyAmbience", LOBBY_AMBIENCE_SOUND_ID, 0.08, true, 0.28, 140)
end

local function createFinishCelebration(center)
    createShowcaseDais("FinishCelebration", center + Vector3.new(0, 5, -22), Vector3.new(30, 4, 12), CourseConfig.Theme.TrimColor)

    local trophyBase = createPart("FinishTrophyBase", Vector3.new(8, 4, 8), CFrame.new(center + Vector3.new(0, 7, -22)), {
        Material = Enum.Material.Metal,
        Color = CourseConfig.Theme.DecorationColor,
    })
    local cup = createPart("FinishTrophyCup", Vector3.new(5, 5, 5), CFrame.new(center + Vector3.new(0, 11.5, -22)), {
        Shape = Enum.PartType.Cylinder,
        Material = Enum.Material.Metal,
        Color = CourseConfig.Theme.TrimColor,
    })
    cup.CFrame = cup.CFrame * CFrame.Angles(0, 0, math.rad(90))

    local trophyLight = Instance.new("PointLight")
    trophyLight.Range = 18
    trophyLight.Brightness = 1.2
    trophyLight.Color = CourseConfig.Theme.TrimColor
    trophyLight.Parent = trophyBase

    local bannerLeft = createPart("FinishBannerLeft", Vector3.new(12, 1.2, 4), CFrame.new(center + Vector3.new(-14, 14, -8)) * CFrame.Angles(0, 0, math.rad(14)), {
        Material = Enum.Material.Fabric,
        Color = CourseConfig.Theme.TrimColor,
    })
    local bannerRight = createPart("FinishBannerRight", Vector3.new(12, 1.2, 4), CFrame.new(center + Vector3.new(14, 14, -8)) * CFrame.Angles(0, 0, math.rad(-14)), {
        Material = Enum.Material.Fabric,
        Color = CourseConfig.Theme.AccentColor,
    })
    bannerLeft.CanCollide = false
    bannerRight.CanCollide = false

    for index, xOffset in ipairs({-12, 12}) do
        local confettiAnchor = createPart("FinishConfettiAnchor" .. index, Vector3.new(1, 1, 1), CFrame.new(center + Vector3.new(xOffset, 16, 0)), {
            Transparency = 1,
            CanCollide = false,
            CanTouch = false,
            CanQuery = false,
            CastShadow = false,
        })

        local attachment = Instance.new("Attachment")
        attachment.Parent = confettiAnchor

        local emitter = Instance.new("ParticleEmitter")
        emitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
        emitter.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, CourseConfig.Theme.TrimColor),
            ColorSequenceKeypoint.new(0.5, CourseConfig.Theme.AccentColor),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255)),
        })
        emitter.LightEmission = 0.72
        emitter.Lifetime = NumberRange.new(1.6, 2.4)
        emitter.Rate = 8
        emitter.Speed = NumberRange.new(2, 5)
        emitter.SpreadAngle = Vector2.new(40, 40)
        emitter.Size = NumberSequence.new(0.4, 0.15)
        emitter.Parent = attachment
    end
end

local function createLobbyPublishHub()
    createLobbyPortal("SpawnPortal", Vector3.new(-38, 10, -26), CourseConfig.Theme.AccentColor)

    createStoreTotem(
        "DoubleCoinsHub",
        Vector3.new(-28, 0, -15),
        CourseConfig.Theme.TrimColor,
        "Double Coins",
        "Gamepass untuk menggandakan coin collectible dan reward finish. Isi ID Roblox di MetaConfig untuk mengaktifkannya."
    )

    createStoreTotem(
        "SkipStageHub",
        Vector3.new(-28, 0, 15),
        CourseConfig.Theme.DangerColor,
        "Skip Stage",
        "Developer product sekali beli untuk lompat ke checkpoint berikutnya. Cocok untuk monetisasi obby klasik."
    )

    createStoreTotem(
        "VipHub",
        Vector3.new(28, 0, -15),
        CourseConfig.Theme.AccentColor,
        "VIP Lounge",
        "Gamepass VIP membuka lounge eksklusif dan akses langsung ke trail Royal Nova."
    )

    createStoreTotem(
        "CoinPackHub",
        Vector3.new(28, 0, 15),
        Color3.fromRGB(255, 173, 107),
        "Coin Packs",
        "Developer product coin pack dipakai untuk mempercepat progres boutique trail."
    )

    createShowcaseDais("VipLounge", Vector3.new(-72, 11, 0), Vector3.new(44, 8, 34), CourseConfig.Theme.AccentColor)
    local vipSpawn = createPart("VIPLoungeSpawn", Vector3.new(10, 1, 10), CFrame.new(-72, 15.5, 0), {
        Material = Enum.Material.Neon,
        Color = CourseConfig.Theme.AccentColor,
    })
    vipSpawn.Transparency = 0.2
    if WORLD_TEXT_ENABLED then
        createBillboard(vipSpawn, "VIP LOUNGE", "Exclusive Access")
    end

    local vipAccessPad = createPart("VIPAccessPad", Vector3.new(10, 1, 10), CFrame.new(18, 1.5, -16), {
        Material = Enum.Material.Metal,
        Color = CourseConfig.Theme.AccentColor,
    })
    if WORLD_TEXT_ENABLED then
        createBillboard(vipAccessPad, "VIP PAD", "Requires VIP")
    end
    createGlowCap("VIPAccessTrim", Vector3.new(7, 0.25, 7), vipAccessPad.CFrame * CFrame.new(0, 0.65, 0), CourseConfig.Theme.TrimColor)

    createBeacon("VipLoungeBeaconLeft", Vector3.new(-84, 11, -10), CourseConfig.Theme.AccentColor)
    createBeacon("VipLoungeBeaconRight", Vector3.new(-84, 11, 10), CourseConfig.Theme.AccentColor)
    createFloatingRockCluster("VipSkyRock_", Vector3.new(-72, 4, 0))
    createLobbyWelcomeDeck()
    createAmbientSoundscape()
end

local function createArch(namePrefix, center, title)
    local leftPillar = createPart(namePrefix .. "LeftPillar", Vector3.new(3, 18, 3), CFrame.new(center + Vector3.new(-9, 9, 0)), {
        Material = Enum.Material.Rock,
        Color = CourseConfig.Theme.DecorationColor,
    })
    local rightPillar = createPart(namePrefix .. "RightPillar", Vector3.new(3, 18, 3), CFrame.new(center + Vector3.new(9, 9, 0)), {
        Material = Enum.Material.Rock,
        Color = CourseConfig.Theme.DecorationColor,
    })
    local beam = createPart(namePrefix .. "Beam", Vector3.new(24, 3, 3), CFrame.new(center + Vector3.new(0, 16, 0)), {
        Material = Enum.Material.Slate,
        Color = CourseConfig.Theme.TrimColor,
    })

    applyOptionalTexture(leftPillar, CourseConfig.TextureIds.RoughStone)
    applyOptionalTexture(rightPillar, CourseConfig.TextureIds.RoughStone)

    if WORLD_TEXT_ENABLED then
        createTextSurface(beam, Enum.NormalId.Front, title, "Roblox obby yang mengubah materi dasar jadi lintasan interaktif.")
        createTextSurface(beam, Enum.NormalId.Back, title, "Roblox obby yang mengubah materi dasar jadi lintasan interaktif.")
    end
end

local function createLessonBoard(boardInfo, position)
    if not TUTORIAL_BOARDS_ENABLED then
        return
    end

    local board = createPart("Lesson_" .. boardInfo.title, Vector3.new(14, 10, 1), CFrame.new(position), {
        Material = Enum.Material.Slate,
        Color = CourseConfig.Theme.DecorationColor,
    })

    applyOptionalTexture(board, CourseConfig.TextureIds.Stone1)
    createTextSurface(board, Enum.NormalId.Front, boardInfo.title, boardInfo.body)
    createTextSurface(board, Enum.NormalId.Back, boardInfo.title, boardInfo.body)
end

local function createTutorialStepMarker(stepNumber, stepInfo, position, accentColor)
    local pedestal = createPart("TutorialStep" .. stepNumber .. "Pedestal", Vector3.new(6, 2, 6), CFrame.new(position + Vector3.new(0, 1, 0)), {
        Material = Enum.Material.Slate,
        Color = CourseConfig.Theme.DecorationColor,
    })
    createGlowCap("TutorialStep" .. stepNumber .. "Trim", Vector3.new(4.4, 0.25, 4.4), pedestal.CFrame * CFrame.new(0, 1.15, 0), accentColor)
    createBillboard(pedestal, string.format("%s %s", stepInfo.icon, stepInfo.title), stepInfo.body)
end

local function bindHazard(part)
    local localTouchLock = {}

    part.Touched:Connect(function(hit)
        local character = hit.Parent
        if not character then
            return
        end

        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if not humanoid then
            return
        end

        local key = tostring(character)
        if localTouchLock[key] then
            return
        end

        localTouchLock[key] = true
        humanoid.Health = 0

        task.delay(0.35, function()
            localTouchLock[key] = nil
        end)
    end)
end

local function getStageName(stageNumber)
    return CourseConfig.StageLabels[stageNumber] or "Progress"
end

local function updatePlayerStage(player, stageNumber)
    local currentStage = player:GetAttribute("CurrentStage") or 0
    if stageNumber <= currentStage then
        return
    end

    player:SetAttribute("CurrentStage", stageNumber)
    player:SetAttribute("StageName", getStageName(stageNumber))
    if stageNumber >= CourseConfig.StageCount and player:GetAttribute("FinishedAt") == nil then
        player:SetAttribute("FinishedAt", os.time())
    end

    local leaderstats = player:FindFirstChild("leaderstats")
    if not leaderstats then
        return
    end

    local stageValue = leaderstats:FindFirstChild("Stage")
    if stageValue then
        stageValue.Value = stageNumber
    end
end

local function createCheckpointPad(stageNumber, position, title, isFinish)
    local pad = createPart(isFinish and "FinishPad" or ("Checkpoint_" .. stageNumber), Vector3.new(14, 2, 14), CFrame.new(position), {
        Material = isFinish and Enum.Material.Neon or Enum.Material.Metal,
        Color = isFinish and CourseConfig.Theme.AccentColor or CourseConfig.Theme.TrimColor,
    })
    createGlowCap(pad.Name .. "TopTrim", Vector3.new(10, 0.28, 10), pad.CFrame * CFrame.new(0, 1.18, 0), isFinish and CourseConfig.Theme.TrimColor or CourseConfig.Theme.AccentColor)
    createCheckpointSetpiece(stageNumber, position, isFinish)

    local light = Instance.new("PointLight")
    light.Range = 16
    light.Brightness = isFinish and 3 or 1.8
    light.Color = pad.Color
    light.Parent = pad

    local checkpointEmitter = Instance.new("ParticleEmitter")
    checkpointEmitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
    checkpointEmitter.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, isFinish and CourseConfig.Theme.TrimColor or CourseConfig.Theme.AccentColor),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255)),
    })
    checkpointEmitter.LightEmission = 0.78
    checkpointEmitter.Lifetime = NumberRange.new(0.45, 0.8)
    checkpointEmitter.Speed = NumberRange.new(3, 8)
    checkpointEmitter.Rate = 0
    checkpointEmitter.SpreadAngle = Vector2.new(140, 140)
    checkpointEmitter.Parent = pad

    if WORLD_TEXT_ENABLED then
        createBillboard(pad, title, getStageName(stageNumber))
    end

    local finishEmitter = nil
    if isFinish then
        finishEmitter = Instance.new("ParticleEmitter")
        finishEmitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
        finishEmitter.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, CourseConfig.Theme.TrimColor),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255)),
        })
        finishEmitter.LightEmission = 0.8
        finishEmitter.Lifetime = NumberRange.new(0.7, 1.2)
        finishEmitter.Speed = NumberRange.new(6, 12)
        finishEmitter.Rate = 0
        finishEmitter.SpreadAngle = Vector2.new(180, 180)
        finishEmitter.Parent = pad
    end

    checkpointPositions[stageNumber] = pad.Position + Vector3.new(0, 2, 0)

    pad.Touched:Connect(function(hit)
        local character = hit.Parent
        local player = character and Players:GetPlayerFromCharacter(character)
        if not player then
            return
        end

        local key = tostring(player.UserId) .. ":" .. tostring(stageNumber)
        if checkpointTouchLock[key] then
            return
        end

        checkpointTouchLock[key] = true
        task.delay(1, function()
            checkpointTouchLock[key] = nil
        end)

        updatePlayerStage(player, stageNumber)
        checkpointEmitter:Emit(isFinish and 38 or 18)
        playOneShotSound(pad, isFinish and FINISH_FANFARE_SOUND_ID or CHECKPOINT_SOUND_ID, isFinish and 0.28 or 0.22, isFinish and 1 or 1.06)

        if finishEmitter then
            finishEmitter:Emit(40)
            playOneShotSound(pad, "rbxassetid://9113420779", 0.35, 1)
        end
    end)

    return pad
end

local function createMovingPlatform(name, startPosition, travelVector, duration)
    local platform = createPart(name, Vector3.new(10, 2, 10), CFrame.new(startPosition), {
        Material = Enum.Material.Metal,
        Color = CourseConfig.Theme.AccentColor,
    })

    local light = Instance.new("PointLight")
    light.Range = 14
    light.Brightness = 1.7
    light.Color = CourseConfig.Theme.AccentColor
    light.Parent = platform

    local tween = TweenService:Create(platform, TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {
        Position = startPosition + travelVector,
    })
    tween:Play()

    return platform
end

local function createCollapsingChunk(name, position)
    local chunk = createPart(name, Vector3.new(10, 2, 10), CFrame.new(position), {
        Material = Enum.Material.Slate,
        Color = CourseConfig.Theme.RockColor,
    })
    local originalCFrame = chunk.CFrame
    local originalColor = chunk.Color
    local triggered = false

    chunk.Touched:Connect(function(hit)
        local player = hit.Parent and Players:GetPlayerFromCharacter(hit.Parent)
        if not player or triggered then
            return
        end

        triggered = true

        task.delay(0.35, function()
            if not chunk.Parent then
                return
            end

            chunk.Anchored = false
            chunk.Color = CourseConfig.Theme.DangerColor
            chunk.AssemblyAngularVelocity = Vector3.new(2, 0, 4)

            task.delay(3.5, function()
                if not chunk.Parent then
                    return
                end

                chunk.AssemblyLinearVelocity = Vector3.zero
                chunk.AssemblyAngularVelocity = Vector3.zero
                chunk.CFrame = originalCFrame
                chunk.Anchored = true
                chunk.Color = originalColor
                triggered = false
            end)
        end)
    end)

    return chunk
end

local function createStageGate(stageNumber, position)
    local palette = CourseConfig.StagePalette[stageNumber] or CourseConfig.StagePalette[1]
    local stageName = CourseConfig.StageLabels[stageNumber] or "Stage"

    local leftPillar = createPart("Gate" .. stageNumber .. "Left", Vector3.new(2.5, 16, 2.5), CFrame.new(position + Vector3.new(-8, 8, 0)), {
        Material = Enum.Material.Slate,
        Color = palette.secondary,
    })
    local rightPillar = createPart("Gate" .. stageNumber .. "Right", Vector3.new(2.5, 16, 2.5), CFrame.new(position + Vector3.new(8, 8, 0)), {
        Material = Enum.Material.Slate,
        Color = palette.secondary,
    })
    local crossbar = createPart("Gate" .. stageNumber .. "Bar", Vector3.new(20, 2.4, 2.4), CFrame.new(position + Vector3.new(0, 14.5, 0)), {
        Material = Enum.Material.SmoothPlastic,
        Color = palette.primary,
    })

    createGlowCap("Gate" .. stageNumber .. "GlowL", Vector3.new(1.8, 0.3, 1.8), leftPillar.CFrame * CFrame.new(0, 8.2, 0), palette.glow)
    createGlowCap("Gate" .. stageNumber .. "GlowR", Vector3.new(1.8, 0.3, 1.8), rightPillar.CFrame * CFrame.new(0, 8.2, 0), palette.glow)

    local light = Instance.new("PointLight")
    light.Range = 20
    light.Brightness = 1.6
    light.Color = palette.glow
    light.Parent = crossbar

    if WORLD_TEXT_ENABLED then
        createBillboard(crossbar, string.format("STAGE %d", stageNumber), stageName)
    end
end

local function createSpinningObstacle(name, position, axis, speed, size)
    local spinner = createPart(name, size or Vector3.new(14, 2, 3), CFrame.new(position), {
        Material = Enum.Material.SmoothPlastic,
        Color = CourseConfig.Theme.DangerColor,
        CanCollide = true,
    })
    bindHazard(spinner)

    local angularVelocity = Instance.new("BodyAngularVelocity")
    angularVelocity.AngularVelocity = axis * speed
    angularVelocity.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
    angularVelocity.P = 10000
    angularVelocity.Parent = spinner
    spinner.Anchored = false

    local hinge = Instance.new("HingeConstraint")
    local anchorPart = createPart(name .. "Anchor", Vector3.new(1, 1, 1), CFrame.new(position), {
        Transparency = 1,
        CanCollide = false,
        CanTouch = false,
        CanQuery = false,
    })
    local att0 = Instance.new("Attachment")
    att0.Parent = spinner
    local att1 = Instance.new("Attachment")
    att1.Parent = anchorPart
    hinge.Attachment0 = att0
    hinge.Attachment1 = att1
    hinge.ActuatorType = Enum.ActuatorType.Motor
    hinge.AngularVelocity = speed
    hinge.MotorMaxTorque = 100000
    hinge.Parent = anchorPart

    return spinner
end

local function createDecorations()
    local lava = createPart("LavaSea", Vector3.new(900, 4, 180), CFrame.new(300, -14, 0), {
        Material = Enum.Material.Neon,
        Color = CourseConfig.Theme.DangerColor,
    })
    bindHazard(lava)

    local northCliff = createPart("NorthCliff", Vector3.new(900, 42, 14), CFrame.new(300, 12, -78), {
        Material = Enum.Material.Rock,
        Color = CourseConfig.Theme.DecorationColor,
    })
    local southCliff = createPart("SouthCliff", Vector3.new(900, 40, 14), CFrame.new(300, 11, 78), {
        Material = Enum.Material.Rock,
        Color = CourseConfig.Theme.DecorationColor,
    })

    applyOptionalTexture(northCliff, CourseConfig.TextureIds.RoughStone)
    applyOptionalTexture(southCliff, CourseConfig.TextureIds.RoughStone)

    createShowcaseDais("CourseBase", Vector3.new(300, -2, 0), Vector3.new(700, 6, 74), CourseConfig.Theme.TrimColor)

    local floatingCenters = {
        Vector3.new(92, 0, -26),
        Vector3.new(214, 2, 22),
        Vector3.new(332, 1, -24),
        Vector3.new(466, 8, 22),
        Vector3.new(570, 10, -22),
    }

    for index, center in ipairs(floatingCenters) do
        createFloatingRockCluster("AmbientFloat_" .. index .. "_", center)
    end

    for _, pillarX in ipairs({60, 150, 240, 330, 420, 510, 580}) do
        local leftPillar = createPart("LeftRock_" .. pillarX, Vector3.new(18, 28, 18), CFrame.new(pillarX, 6, -56), {
            Material = Enum.Material.Rock,
            Color = CourseConfig.Theme.DecorationColor,
        })
        local rightPillar = createPart("RightRock_" .. pillarX, Vector3.new(18, 32, 18), CFrame.new(pillarX + 12, 8, 56), {
            Material = Enum.Material.Rock,
            Color = CourseConfig.Theme.DecorationColor,
        })

        applyOptionalTexture(leftPillar, CourseConfig.TextureIds.Stone1)
        applyOptionalTexture(rightPillar, CourseConfig.TextureIds.RoughStone)
    end

    -- Custom sky
    local sky = createOrReplaceEffect(Lighting, "Sky", "StoneAcademySky")
    sky.SkyboxBk = "rbxassetid://1012890"
    sky.SkyboxDn = "rbxassetid://1012891"
    sky.SkyboxFt = "rbxassetid://1012887"
    sky.SkyboxLf = "rbxassetid://1012889"
    sky.SkyboxRt = "rbxassetid://1012888"
    sky.SkyboxUp = "rbxassetid://1012890"
    sky.StarCount = 2000
    sky.CelestialBodiesShown = true
end

local function safeBuildStep(stepName, callback)
    local success, err = pcall(callback)
    if not success then
        warn(string.format("StoneAcademy step failed [%s]: %s", stepName, tostring(err)))
    end

    return success, err
end

local function buildCourse()
    safeBuildStep("world", configureWorld)
    safeBuildStep("decorations", createDecorations)

    safeBuildStep("start-core", function()
        createShowcaseDais("StartPlaza", Vector3.new(0, 0, 0), Vector3.new(92, 5, 54), CourseConfig.Theme.AccentColor)

        local startIsland = createPart("StartIsland", Vector3.new(68, 2, 36), CFrame.new(0, 0, 0), {
            Material = Enum.Material.Slate,
            Color = CourseConfig.Theme.RockColor,
        })
        applyOptionalTexture(startIsland, CourseConfig.TextureIds.RoughStone)
        createGlowCap("StartIslandTrim", Vector3.new(56, 0.3, 24), CFrame.new(0, 1.25, 0), CourseConfig.Theme.TrimColor)

        local spawnPad = createPart("SpawnPad", Vector3.new(12, 1, 12), CFrame.new(-18, 1.5, 0), {
            Material = Enum.Material.Metal,
            Color = CourseConfig.Theme.AccentColor,
        })
        checkpointPositions[0] = spawnPad.Position + Vector3.new(0, 2, 0)
        if WORLD_TEXT_ENABLED then
            createBillboard(spawnPad, "START", getStageName(0))
        end
        createCheckpointSetpiece(0, spawnPad.Position, false)
        createBeacon("LobbyLeft", Vector3.new(-38, 0, -16), CourseConfig.Theme.AccentColor)
        createBeacon("LobbyRight", Vector3.new(-38, 0, 16), CourseConfig.Theme.AccentColor)
    end)

    safeBuildStep("start-decor", function()
        createLobbyPublishHub()
        createArch("StartArch", Vector3.new(4, 0, -11), "STONE ACADEMY")
        createMenuCameraRig(Vector3.new(-52, 22, -26), Vector3.new(4, 6, 0))

        if TUTORIAL_BOARDS_ENABLED then
            for index, stepInfo in ipairs(CourseConfig.TutorialSteps) do
                local markerX = -22 + ((index - 1) * 22)
                createTutorialStepMarker(index, stepInfo, Vector3.new(markerX, 0, 18), CourseConfig.StagePalette[index] or CourseConfig.Theme.AccentColor)
            end
        end
    end)

    safeBuildStep("stage-1", function()
        createStageGate(1, Vector3.new(38, 0, 0))

        local stageOnePositions = {
            Vector3.new(44, 2.5, 0),
            Vector3.new(58, 4.5, 7),
            Vector3.new(72, 6.5, -7),
            Vector3.new(86, 8.5, 0),
        }

        for index, position in ipairs(stageOnePositions) do
            local palette = CourseConfig.StagePalette[1]
            createPart("Stage1Step_" .. index, Vector3.new(10, 2, 10), CFrame.new(position), {
                Material = Enum.Material.Slate,
                Color = palette.primary,
            })
        end

        createCheckpointPad(1, Vector3.new(104, 10, 0), "CP 1", false)
    end)

    safeBuildStep("stage-2", function()
        createStageGate(2, Vector3.new(112, 0, 0))

        local beam = createPart("BalanceBeam", Vector3.new(36, 1, 4), CFrame.new(130, 10, 0), {
            Material = Enum.Material.Metal,
            Color = CourseConfig.StagePalette[2].primary,
        })
        if WORLD_TEXT_ENABLED then
            createBillboard(beam, "KEEP CENTER", "Balance Beam")
        end
        createCheckpointPad(2, Vector3.new(156, 10, 0), "CP 2", false)
    end)

    safeBuildStep("stage-3", function()
        createStageGate(3, Vector3.new(166, 0, 0))

        createMovingPlatform("MoverA", Vector3.new(178, 10, -10), Vector3.new(0, 0, 20), 2.6)
        createMovingPlatform("MoverB", Vector3.new(192, 10, 12), Vector3.new(0, 0, -24), 3.1)
        createMovingPlatform("MoverC", Vector3.new(206, 10, -8), Vector3.new(0, 0, 18), 2.8)

        if WORLD_TEXT_ENABLED then
            local eventBoard = createPart("EventBoard", Vector3.new(10, 8, 1), CFrame.new(193, 14, 26), {
                Material = Enum.Material.Slate,
                Color = CourseConfig.Theme.DecorationColor,
            })
            createTextSurface(eventBoard, Enum.NormalId.Front, "Moving Platforms", "Platform bergerak bolak-balik. Timing lompatan sangat penting!")
            createTextSurface(eventBoard, Enum.NormalId.Back, "Moving Platforms", "Platform bergerak bolak-balik. Timing lompatan sangat penting!")
        end
        createCheckpointPad(3, Vector3.new(220, 10, 0), "CP 3", false)
    end)

    safeBuildStep("stage-4", function()
        createStageGate(4, Vector3.new(232, 0, 0))

        local lavaArena = createPart("LavaRhythmZone", Vector3.new(72, 3, 44), CFrame.new(264, 4, 0), {
            Material = Enum.Material.Neon,
            Color = CourseConfig.Theme.DangerColor,
        })
        bindHazard(lavaArena)

        local zigzagPads = {
            Vector3.new(242, 10, -12),
            Vector3.new(256, 10, 10),
            Vector3.new(270, 10, -10),
            Vector3.new(284, 10, 12),
        }

        for index, position in ipairs(zigzagPads) do
            local palette = CourseConfig.StagePalette[4]
            createPart("LavaPad_" .. index, Vector3.new(10, 2, 10), CFrame.new(position), {
                Material = Enum.Material.Slate,
                Color = index % 2 == 0 and palette.primary or palette.secondary,
            })
        end

        createCheckpointPad(4, Vector3.new(302, 10, 0), "CP 4", false)
    end)

    safeBuildStep("stage-5", function()
        createStageGate(5, Vector3.new(316, 0, 0))

        if WORLD_TEXT_ENABLED then
            local chunkSign = createPart("ChunkSign", Vector3.new(10, 8, 1), CFrame.new(350, 14, 24), {
                Material = Enum.Material.Slate,
                Color = CourseConfig.Theme.DecorationColor,
            })
            createTextSurface(chunkSign, Enum.NormalId.Front, "Chunk Bridge", "Platform ini runtuh saat disentuh! Lari cepat sebelum jatuh ke lava!")
            createTextSurface(chunkSign, Enum.NormalId.Back, "Chunk Bridge", "Platform ini runtuh saat disentuh! Lari cepat sebelum jatuh ke lava!")
        end

        for index, xPosition in ipairs({326, 340, 354, 368, 382}) do
            createCollapsingChunk("Chunk_" .. index, Vector3.new(xPosition, 10, 0))
        end

        createCheckpointPad(5, Vector3.new(400, 10, 0), "CP 5", false)
    end)

    safeBuildStep("stage-6", function()
        createStageGate(6, Vector3.new(410, 0, 0))

        -- Sky Gauntlet: combination of moving + collapsing + climbing
        local skySteps = {
            Vector3.new(422, 12, 0),
            Vector3.new(434, 15, -6),
            Vector3.new(446, 18, 6),
            Vector3.new(458, 21, -6),
            Vector3.new(470, 24, 6),
        }

        for index, position in ipairs(skySteps) do
            local palette = CourseConfig.StagePalette[6]
            createPart("SkyStep_" .. index, Vector3.new(10, 2, 10), CFrame.new(position), {
                Material = Enum.Material.Slate,
                Color = palette.primary,
            })
        end

        -- Moving platform mid-air
        createMovingPlatform("SkyMover", Vector3.new(482, 26, -8), Vector3.new(0, 0, 16), 2.4)

        createCheckpointPad(6, Vector3.new(496, 28, 0), "CP 6", false)
    end)

    safeBuildStep("stage-7-expert", function()
        createStageGate(7, Vector3.new(506, 0, 0))

        -- Expert stage: collapsing chunks + moving platforms
        for index, xPos in ipairs({518, 532, 546}) do
            createCollapsingChunk("ExpertChunk_" .. index, Vector3.new(xPos, 28, (index % 2 == 0) and 8 or -8))
        end

        createMovingPlatform("ExpertMover1", Vector3.new(558, 28, -6), Vector3.new(0, 0, 14), 2.0)
        createMovingPlatform("ExpertMover2", Vector3.new(572, 30, 8), Vector3.new(0, 0, -16), 2.2)

        -- Final climbing steps
        local finalSteps = {
            Vector3.new(586, 32, -4),
            Vector3.new(598, 35, 6),
            Vector3.new(610, 38, -4),
        }
        for index, position in ipairs(finalSteps) do
            createPart("FinalStep_" .. index, Vector3.new(10, 2, 10), CFrame.new(position), {
                Material = Enum.Material.Slate,
                Color = CourseConfig.StagePalette[7].primary,
            })
        end

        -- Summit finish
        createShowcaseDais("FinishPlaza", Vector3.new(628, 39, 0), Vector3.new(64, 6, 48), CourseConfig.Theme.AccentColor)
        createArch("FinishArch", Vector3.new(628, 23, 0), "FINISH")
        createCheckpointPad(7, Vector3.new(628, 39, 0), "FINISH", true)
        createFinishCelebration(Vector3.new(628, 39, 0))
    end)

    -- Lobby background music
    safeBuildStep("lobby-music", function()
        local musicAnchor = createPart("LobbyMusicAnchor", Vector3.new(1, 1, 1), CFrame.new(-6, 10, 0), {
            Transparency = 1,
            CanCollide = false,
            CanTouch = false,
            CanQuery = false,
            CastShadow = false,
        })
        createSound(musicAnchor, "LobbyMusic", LOBBY_MUSIC_SOUND_ID, 0.12, true, 1, 300)
    end)
end

local function buildEmergencySpawn(errorMessage)
    warn("StoneAcademy build fallback activated: " .. tostring(errorMessage))

    local errorText = tostring(errorMessage)
    errorText = string.gsub(errorText, "ServerScriptService%.StoneAcademy%.server:", "server:")
    if #errorText > 180 then
        errorText = string.sub(errorText, 1, 177) .. "..."
    end

    Workspace:SetAttribute("StoneBuildError", errorText)

    createShowcaseDais("EmergencyPlaza", Vector3.new(0, 6, 0), Vector3.new(70, 5, 42), CourseConfig.Theme.TrimColor)

    local emergencyFloor = createPart("EmergencyFloor", Vector3.new(52, 2, 28), CFrame.new(0, 7, 0), {
        Material = Enum.Material.Slate,
        Color = CourseConfig.Theme.RockColor,
    })
    applyOptionalTexture(emergencyFloor, CourseConfig.TextureIds.RoughStone)

    local spawnPad = createPart("SpawnPad", Vector3.new(12, 1, 12), CFrame.new(0, 8.5, 0), {
        Material = Enum.Material.Metal,
        Color = CourseConfig.Theme.AccentColor,
    })
    checkpointPositions[0] = spawnPad.Position + Vector3.new(0, 2, 0)

    createBillboard(spawnPad, "RECOVERY SPAWN", "Open Output for server error")

    local infoBoard = createPart("EmergencyBoard", Vector3.new(14, 8, 1), CFrame.new(0, 14, -9), {
        Material = Enum.Material.Slate,
        Color = CourseConfig.Theme.DecorationColor,
    })
    createTextSurface(infoBoard, Enum.NormalId.Front, "Build Recovery", "Course gagal dibuat penuh saat runtime. Error: " .. errorText)
    createTextSurface(infoBoard, Enum.NormalId.Back, "Build Recovery", "Course gagal dibuat penuh saat runtime. Error: " .. errorText)
end

local function teleportCharacterToCheckpoint(player, character)
    local rootPart = character:WaitForChild("HumanoidRootPart", 10)
    if not rootPart then
        return
    end

    local currentStage = math.clamp(player:GetAttribute("CurrentStage") or 0, 0, CourseConfig.StageCount)
    local targetPosition = checkpointPositions[currentStage] or checkpointPositions[0]
    if not targetPosition then
        return
    end

    character:PivotTo(CFrame.new(targetPosition + RESPAWN_OFFSET))
end

local function connectDeathCounter(player, character)
    local humanoid = character:WaitForChild("Humanoid", 10)
    if not humanoid then
        return
    end

    humanoid.Died:Connect(function()
        local leaderstats = player:FindFirstChild("leaderstats")
        if not leaderstats then
            return
        end

        local deathsValue = leaderstats:FindFirstChild("Deaths")
        if deathsValue then
            deathsValue.Value += 1
            player:SetAttribute("Deaths", deathsValue.Value)
        end
    end)
end

local function setupPlayer(player)
    local leaderstats = player:FindFirstChild("leaderstats")
    if not leaderstats then
        leaderstats = Instance.new("Folder")
        leaderstats.Name = "leaderstats"
        leaderstats.Parent = player
    end

    local stageValue = leaderstats:FindFirstChild("Stage")
    if not stageValue then
        stageValue = Instance.new("IntValue")
        stageValue.Name = "Stage"
        stageValue.Parent = leaderstats
    end

    local deathsValue = leaderstats:FindFirstChild("Deaths")
    if not deathsValue then
        deathsValue = Instance.new("IntValue")
        deathsValue.Name = "Deaths"
        deathsValue.Parent = leaderstats
    end

    if player:GetAttribute("CurrentStage") == nil then
        player:SetAttribute("CurrentStage", 0)
    end

    if player:GetAttribute("JoinTimestamp") == nil then
        player:SetAttribute("JoinTimestamp", os.time())
    end

    if player:GetAttribute("FinishedAt") ~= nil and (player:GetAttribute("CurrentStage") or 0) < CourseConfig.StageCount then
        player:SetAttribute("FinishedAt", nil)
    end

    player:SetAttribute("StageTotal", CourseConfig.StageCount)
    player:SetAttribute("StageName", getStageName(player:GetAttribute("CurrentStage") or 0))
    player:SetAttribute("Deaths", deathsValue.Value)
    stageValue.Value = player:GetAttribute("CurrentStage") or 0

    player.CharacterAdded:Connect(function(character)
        connectDeathCounter(player, character)
        task.defer(teleportCharacterToCheckpoint, player, character)
    end)

    if player.Character then
        connectDeathCounter(player, player.Character)
        task.defer(teleportCharacterToCheckpoint, player, player.Character)
    end
end

local buildSuccess, buildError = pcall(buildCourse)
if not buildSuccess then
    buildEmergencySpawn(buildError)
else
    Workspace:SetAttribute("StoneBuildError", "")
end

Players.PlayerAdded:Connect(setupPlayer)

for _, player in ipairs(Players:GetPlayers()) do
    setupPlayer(player)
end