local Players = game:GetService("Players")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local TweenService = game:GetService("TweenService")

ReplicatedFirst:RemoveDefaultLoadingScreen()

local player = Players.LocalPlayer
if not player then
    return
end

local playerGui = player:WaitForChild("PlayerGui")

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "StoneAcademyBoot"
screenGui.IgnoreGuiInset = true
screenGui.DisplayOrder = 1000
screenGui.ResetOnSpawn = false
screenGui.Parent = playerGui

local backdrop = Instance.new("Frame")
backdrop.BackgroundColor3 = Color3.fromRGB(11, 15, 21)
backdrop.BorderSizePixel = 0
backdrop.Size = UDim2.fromScale(1, 1)
backdrop.Parent = screenGui

local backdropGradient = Instance.new("UIGradient")
backdropGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(24, 31, 40)),
    ColorSequenceKeypoint.new(0.45, Color3.fromRGB(16, 21, 30)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(7, 11, 17)),
})
backdropGradient.Rotation = 90
backdropGradient.Parent = backdrop

local glow = Instance.new("Frame")
glow.AnchorPoint = Vector2.new(0.5, 0.5)
glow.BackgroundColor3 = Color3.fromRGB(224, 196, 126)
glow.BackgroundTransparency = 0.82
glow.BorderSizePixel = 0
glow.Position = UDim2.fromScale(0.5, 0.5)
glow.Size = UDim2.fromOffset(860, 860)
glow.Parent = backdrop

local glowCorner = Instance.new("UICorner")
glowCorner.CornerRadius = UDim.new(1, 0)
glowCorner.Parent = glow

local card = Instance.new("Frame")
card.AnchorPoint = Vector2.new(0.5, 0.5)
card.BackgroundColor3 = Color3.fromRGB(15, 20, 28)
card.BackgroundTransparency = 0.08
card.BorderSizePixel = 0
card.Position = UDim2.fromScale(0.5, 0.5)
card.Size = UDim2.fromOffset(620, 320)
card.Parent = backdrop

local cardCorner = Instance.new("UICorner")
cardCorner.CornerRadius = UDim.new(0, 28)
cardCorner.Parent = card

local cardStroke = Instance.new("UIStroke")
cardStroke.Color = Color3.fromRGB(224, 196, 126)
cardStroke.Transparency = 0.2
cardStroke.Thickness = 2
cardStroke.Parent = card

local slab = Instance.new("Frame")
slab.BackgroundColor3 = Color3.fromRGB(224, 196, 126)
slab.BorderSizePixel = 0
slab.Position = UDim2.fromOffset(30, 28)
slab.Rotation = -5
slab.Size = UDim2.fromOffset(130, 12)
slab.Parent = card

local slabCorner = Instance.new("UICorner")
slabCorner.CornerRadius = UDim.new(1, 0)
slabCorner.Parent = slab

local title = Instance.new("TextLabel")
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBlack
title.Text = "STONE ACADEMY"
title.TextColor3 = Color3.fromRGB(245, 247, 250)
title.TextSize = 42
title.TextXAlignment = Enum.TextXAlignment.Left
title.Position = UDim2.fromOffset(34, 58)
title.Size = UDim2.fromOffset(420, 52)
title.Parent = card

local subtitle = Instance.new("TextLabel")
subtitle.BackgroundTransparency = 1
subtitle.Font = Enum.Font.GothamBold
subtitle.Text = "Professional obby sprint with 7 stages, checkpoints, trails, achievements, and global rankings."
subtitle.TextColor3 = Color3.fromRGB(210, 217, 225)
subtitle.TextSize = 18
subtitle.TextWrapped = true
subtitle.TextXAlignment = Enum.TextXAlignment.Left
subtitle.TextYAlignment = Enum.TextYAlignment.Top
subtitle.Position = UDim2.fromOffset(36, 116)
subtitle.Size = UDim2.fromOffset(420, 54)
subtitle.Parent = card

local accentWord = Instance.new("TextLabel")
accentWord.BackgroundTransparency = 1
accentWord.Font = Enum.Font.GothamBlack
accentWord.Text = "OBBY"
accentWord.TextColor3 = Color3.fromRGB(224, 196, 126)
accentWord.TextSize = 68
accentWord.TextXAlignment = Enum.TextXAlignment.Right
accentWord.Position = UDim2.fromOffset(366, 44)
accentWord.Size = UDim2.fromOffset(220, 78)
accentWord.Parent = card

local tipLabel = Instance.new("TextLabel")
tipLabel.BackgroundTransparency = 1
tipLabel.Font = Enum.Font.GothamMedium
tipLabel.Text = "Tip: collect coins for trail upgrades and claim your daily reward before sprinting."
tipLabel.TextColor3 = Color3.fromRGB(165, 176, 188)
tipLabel.TextSize = 15
tipLabel.TextWrapped = true
tipLabel.TextXAlignment = Enum.TextXAlignment.Left
tipLabel.TextYAlignment = Enum.TextYAlignment.Top
tipLabel.Position = UDim2.fromOffset(36, 188)
tipLabel.Size = UDim2.fromOffset(400, 38)
tipLabel.Parent = card

local progressTrack = Instance.new("Frame")
progressTrack.BackgroundColor3 = Color3.fromRGB(43, 49, 60)
progressTrack.BorderSizePixel = 0
progressTrack.Position = UDim2.fromOffset(36, 246)
progressTrack.Size = UDim2.fromOffset(548, 16)
progressTrack.Parent = card

local progressTrackCorner = Instance.new("UICorner")
progressTrackCorner.CornerRadius = UDim.new(1, 0)
progressTrackCorner.Parent = progressTrack

local progressFill = Instance.new("Frame")
progressFill.BackgroundColor3 = Color3.fromRGB(224, 196, 126)
progressFill.BorderSizePixel = 0
progressFill.Size = UDim2.fromScale(0, 1)
progressFill.Parent = progressTrack

local progressFillCorner = Instance.new("UICorner")
progressFillCorner.CornerRadius = UDim.new(1, 0)
progressFillCorner.Parent = progressFill

local progressText = Instance.new("TextLabel")
progressText.BackgroundTransparency = 1
progressText.Font = Enum.Font.GothamBold
progressText.Text = "Loading 0%"
progressText.TextColor3 = Color3.fromRGB(245, 247, 250)
progressText.TextSize = 15
progressText.TextXAlignment = Enum.TextXAlignment.Right
progressText.Position = UDim2.fromOffset(430, 214)
progressText.Size = UDim2.fromOffset(154, 24)
progressText.Parent = card

local shards = {}
local shardPositions = {
    { position = UDim2.fromOffset(472, 180), size = UDim2.fromOffset(78, 16), rotation = 22 },
    { position = UDim2.fromOffset(486, 140), size = UDim2.fromOffset(62, 12), rotation = -28 },
    { position = UDim2.fromOffset(510, 100), size = UDim2.fromOffset(90, 18), rotation = 9 },
}

for _, shardInfo in ipairs(shardPositions) do
    local shard = Instance.new("Frame")
    shard.BackgroundColor3 = Color3.fromRGB(92, 103, 117)
    shard.BackgroundTransparency = 0.08
    shard.BorderSizePixel = 0
    shard.Position = shardInfo.position
    shard.Rotation = shardInfo.rotation
    shard.Size = shardInfo.size
    shard.Parent = card

    local shardCorner = Instance.new("UICorner")
    shardCorner.CornerRadius = UDim.new(1, 0)
    shardCorner.Parent = shard

    table.insert(shards, shard)
end

local fadeTargets = {backdrop, glow, card, slab, title, subtitle, accentWord, tipLabel, progressTrack, progressFill, progressText}
for _, shard in ipairs(shards) do
    table.insert(fadeTargets, shard)
end

for _, shard in ipairs(shards) do
    TweenService:Create(shard, TweenInfo.new(2.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {
        Position = shard.Position + UDim2.fromOffset(0, -12),
    }):Play()
end

local tips = {
    "Tip: collect coins for trail upgrades and claim your daily reward before sprinting.",
    "Tip: VIP players can enter the lounge and unlock the RoyalNova trail instantly.",
    "Tip: finishing faster improves your global time rank, while repeat clears push your win rank.",
}

task.spawn(function()
    local tipIndex = 1
    while screenGui.Parent do
        task.wait(2.2)
        tipIndex = (tipIndex % #tips) + 1
        tipLabel.Text = tips[tipIndex]
    end
end)

local startTime = os.clock()
local visualProgress = 0

repeat
    local targetProgress = math.clamp((os.clock() - startTime) / 2.2, 0, 0.9)
    if game:IsLoaded() then
        targetProgress = 1
    end

    visualProgress += (targetProgress - visualProgress) * 0.18
    if targetProgress >= 1 and visualProgress > 0.995 then
        visualProgress = 1
    end

    progressFill.Size = UDim2.fromScale(visualProgress, 1)
    progressText.Text = string.format("Loading %d%%", math.floor(visualProgress * 100 + 0.5))
    task.wait(0.05)
until game:IsLoaded() and visualProgress >= 1

task.wait(0.2)

for _, guiObject in ipairs(fadeTargets) do
    if guiObject:IsA("Frame") then
        TweenService:Create(guiObject, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            BackgroundTransparency = 1,
        }):Play()
    elseif guiObject:IsA("TextLabel") then
        TweenService:Create(guiObject, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            TextTransparency = 1,
            BackgroundTransparency = 1,
        }):Play()
    end
end

task.wait(0.5)
screenGui:Destroy()