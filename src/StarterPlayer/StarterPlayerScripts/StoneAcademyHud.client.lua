local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local CourseConfig = require(Shared:WaitForChild("CourseConfig"))
local DEATH_SOUND_ID = "rbxassetid://5221638920"
local COUNTDOWN_TICK_SOUND_ID = "rbxassetid://9113088820"
local COUNTDOWN_GO_SOUND_ID = "rbxassetid://9113420779"

local existingGui = playerGui:FindFirstChild("StoneAcademyHud")
if existingGui then
    existingGui:Destroy()
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "StoneAcademyHud"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.DisplayOrder = 15
screenGui.Parent = playerGui

local frame = Instance.new("Frame")
frame.AnchorPoint = Vector2.new(1, 0)
frame.Position = UDim2.new(1, -22, 0, 22)
frame.Size = UDim2.fromOffset(376, 186)
frame.BackgroundColor3 = CourseConfig.Theme.PanelBottom
frame.BackgroundTransparency = 0.03
frame.Parent = screenGui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 18)
corner.Parent = frame

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(255, 255, 255)
stroke.Transparency = 0.68
stroke.Thickness = 1.2
stroke.Parent = frame

local gradient = Instance.new("UIGradient")
gradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, CourseConfig.Theme.PanelTop),
    ColorSequenceKeypoint.new(1, CourseConfig.Theme.PanelBottom),
})
gradient.Rotation = 90
gradient.Parent = frame

local sheen = Instance.new("Frame")
sheen.BackgroundColor3 = CourseConfig.Theme.FoamColor
sheen.BackgroundTransparency = 0.9
sheen.BorderSizePixel = 0
sheen.Position = UDim2.fromOffset(12, 10)
sheen.Size = UDim2.new(1, -24, 0, 46)
sheen.Parent = frame

local sheenCorner = Instance.new("UICorner")
sheenCorner.CornerRadius = UDim.new(0, 16)
sheenCorner.Parent = sheen

local sheenGradient = Instance.new("UIGradient")
sheenGradient.Transparency = NumberSequence.new({
    NumberSequenceKeypoint.new(0, 0.12),
    NumberSequenceKeypoint.new(1, 0.96),
})
sheenGradient.Rotation = 90
sheenGradient.Parent = sheen

local padding = Instance.new("UIPadding")
padding.PaddingTop = UDim.new(0, 16)
padding.PaddingBottom = UDim.new(0, 18)
padding.PaddingLeft = UDim.new(0, 16)
padding.PaddingRight = UDim.new(0, 16)
padding.Parent = frame

local liveBadge = Instance.new("TextLabel")
liveBadge.AnchorPoint = Vector2.new(1, 0)
liveBadge.Position = UDim2.new(1, 0, 0, 0)
liveBadge.Size = UDim2.fromOffset(98, 28)
liveBadge.BackgroundColor3 = CourseConfig.Theme.AccentColor
liveBadge.Font = Enum.Font.GothamBlack
liveBadge.TextColor3 = Color3.fromRGB(17, 20, 25)
liveBadge.TextSize = 14
liveBadge.Text = "LIVE RUN"
liveBadge.Parent = frame

local liveBadgeCorner = Instance.new("UICorner")
liveBadgeCorner.CornerRadius = UDim.new(1, 0)
liveBadgeCorner.Parent = liveBadge

local badgeGradient = Instance.new("UIGradient")
badgeGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, CourseConfig.Theme.TrimColor),
    ColorSequenceKeypoint.new(1, CourseConfig.Theme.AccentColor),
})
badgeGradient.Rotation = 0
badgeGradient.Parent = liveBadge

local titleLabel = Instance.new("TextLabel")
titleLabel.BackgroundTransparency = 1
titleLabel.Size = UDim2.new(1, -90, 0, 30)
titleLabel.Font = Enum.Font.GothamBlack
titleLabel.TextColor3 = CourseConfig.Theme.TrimColor
titleLabel.TextSize = 22
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Text = "Stone Academy Rush"
titleLabel.Parent = frame

local stageLabel = Instance.new("TextLabel")
stageLabel.BackgroundTransparency = 1
stageLabel.Position = UDim2.new(0, 0, 0, 36)
stageLabel.Size = UDim2.new(1, 0, 0, 34)
stageLabel.Font = Enum.Font.GothamBold
stageLabel.TextColor3 = Color3.fromRGB(245, 247, 250)
stageLabel.TextSize = 30
stageLabel.TextXAlignment = Enum.TextXAlignment.Left
stageLabel.Parent = frame

local nameLabel = Instance.new("TextLabel")
nameLabel.BackgroundTransparency = 1
nameLabel.Position = UDim2.new(0, 0, 0, 72)
nameLabel.Size = UDim2.new(1, 0, 0, 22)
nameLabel.Font = Enum.Font.GothamMedium
nameLabel.TextColor3 = CourseConfig.Theme.AccentColor
nameLabel.TextSize = 18
nameLabel.TextXAlignment = Enum.TextXAlignment.Left
nameLabel.Parent = frame

local statsRow = Instance.new("Frame")
statsRow.BackgroundTransparency = 1
statsRow.Position = UDim2.new(0, 0, 0, 100)
statsRow.Size = UDim2.new(1, 0, 0, 42)
statsRow.Parent = frame

local statsLayout = Instance.new("UIListLayout")
statsLayout.FillDirection = Enum.FillDirection.Horizontal
statsLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
statsLayout.Padding = UDim.new(0, 8)
statsLayout.Parent = statsRow

local function createStatChip(labelText)
    local chip = Instance.new("Frame")
    chip.Size = UDim2.fromOffset(104, 42)
    chip.BackgroundColor3 = CourseConfig.Theme.DecorationColor
    chip.BackgroundTransparency = 0.04
    chip.Parent = statsRow

    local chipCorner = Instance.new("UICorner")
    chipCorner.CornerRadius = UDim.new(0, 14)
    chipCorner.Parent = chip

    local chipStroke = Instance.new("UIStroke")
    chipStroke.Color = Color3.fromRGB(255, 255, 255)
    chipStroke.Transparency = 0.76
    chipStroke.Thickness = 1
    chipStroke.Parent = chip

    local chipGradient = Instance.new("UIGradient")
    chipGradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, CourseConfig.Theme.DecorationColor:Lerp(CourseConfig.Theme.FoamColor, 0.12)),
        ColorSequenceKeypoint.new(1, CourseConfig.Theme.PanelBottom),
    })
    chipGradient.Rotation = 90
    chipGradient.Parent = chip

    local chipLabel = Instance.new("TextLabel")
    chipLabel.BackgroundTransparency = 1
    chipLabel.Position = UDim2.new(0, 10, 0, 6)
    chipLabel.Size = UDim2.new(1, -20, 0, 12)
    chipLabel.Font = Enum.Font.GothamBold
    chipLabel.TextColor3 = Color3.fromRGB(173, 180, 188)
    chipLabel.TextSize = 11
    chipLabel.TextXAlignment = Enum.TextXAlignment.Left
    chipLabel.Text = labelText
    chipLabel.Parent = chip

    local chipValue = Instance.new("TextLabel")
    chipValue.BackgroundTransparency = 1
    chipValue.Position = UDim2.new(0, 10, 0, 18)
    chipValue.Size = UDim2.new(1, -20, 0, 18)
    chipValue.Font = Enum.Font.GothamBlack
    chipValue.TextColor3 = Color3.fromRGB(245, 247, 250)
    chipValue.TextSize = 18
    chipValue.TextXAlignment = Enum.TextXAlignment.Left
    chipValue.Parent = chip

    return chipValue
end

local deathsValueLabel = createStatChip("DEATHS")
local timeValueLabel = createStatChip("TIME")
local modeValueLabel = createStatChip("MODE")

local hintLabel = Instance.new("TextLabel")
hintLabel.BackgroundTransparency = 1
hintLabel.Position = UDim2.new(0, 0, 0, 146)
hintLabel.Size = UDim2.new(1, 0, 0, 18)
hintLabel.Font = Enum.Font.GothamMedium
hintLabel.TextColor3 = Color3.fromRGB(193, 202, 212)
hintLabel.TextSize = 16
hintLabel.TextXAlignment = Enum.TextXAlignment.Left
hintLabel.Parent = frame

local barTrack = Instance.new("Frame")
barTrack.AnchorPoint = Vector2.new(0, 1)
barTrack.Position = UDim2.new(0, 0, 1, 0)
barTrack.Size = UDim2.new(1, 0, 0, 10)
barTrack.BackgroundColor3 = CourseConfig.Theme.DecorationColor
barTrack.Parent = frame

local barCorner = Instance.new("UICorner")
barCorner.CornerRadius = UDim.new(1, 0)
barCorner.Parent = barTrack

local barFill = Instance.new("Frame")
barFill.Size = UDim2.new(0, 0, 1, 0)
barFill.BackgroundColor3 = CourseConfig.Theme.AccentColor
barFill.Parent = barTrack

local fillCorner = Instance.new("UICorner")
fillCorner.CornerRadius = UDim.new(1, 0)
fillCorner.Parent = barFill

local fillGradient = Instance.new("UIGradient")
fillGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, CourseConfig.Theme.TrimColor),
    ColorSequenceKeypoint.new(1, CourseConfig.Theme.AccentColor),
})
fillGradient.Parent = barFill

local toast = Instance.new("Frame")
toast.AnchorPoint = Vector2.new(0.5, 0)
toast.Position = UDim2.new(0.5, 0, 0, -90)
toast.Size = UDim2.fromOffset(340, 72)
toast.BackgroundColor3 = CourseConfig.Theme.PanelBottom
toast.BackgroundTransparency = 0.03
toast.Parent = screenGui

local toastCorner = Instance.new("UICorner")
toastCorner.CornerRadius = UDim.new(0, 18)
toastCorner.Parent = toast

local toastStroke = Instance.new("UIStroke")
toastStroke.Color = Color3.fromRGB(255, 255, 255)
toastStroke.Transparency = 0.8
toastStroke.Thickness = 1.2
toastStroke.Parent = toast

local toastGradient = Instance.new("UIGradient")
toastGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, CourseConfig.Theme.PanelTop),
    ColorSequenceKeypoint.new(1, CourseConfig.Theme.PanelBottom),
})
toastGradient.Rotation = 90
toastGradient.Parent = toast

local toastTitle = Instance.new("TextLabel")
toastTitle.BackgroundTransparency = 1
toastTitle.Position = UDim2.new(0, 16, 0, 10)
toastTitle.Size = UDim2.new(1, -32, 0, 24)
toastTitle.Font = Enum.Font.GothamBlack
toastTitle.TextColor3 = CourseConfig.Theme.TrimColor
toastTitle.TextSize = 20
toastTitle.TextXAlignment = Enum.TextXAlignment.Left
toastTitle.Parent = toast

local toastBody = Instance.new("TextLabel")
toastBody.BackgroundTransparency = 1
toastBody.Position = UDim2.new(0, 16, 0, 34)
toastBody.Size = UDim2.new(1, -32, 0, 22)
toastBody.Font = Enum.Font.GothamMedium
toastBody.TextColor3 = Color3.fromRGB(235, 239, 244)
toastBody.TextSize = 15
toastBody.TextXAlignment = Enum.TextXAlignment.Left
toastBody.Parent = toast

local toastToken = 0
local lastShownStage = player:GetAttribute("CurrentStage") or 0

local deathOverlay = Instance.new("Frame")
deathOverlay.Size = UDim2.fromScale(1, 1)
deathOverlay.BackgroundTransparency = 1
deathOverlay.Parent = screenGui

local function createDeathEdge(size, position, rotation)
    local edge = Instance.new("Frame")
    edge.Size = size
    edge.Position = position
    edge.BackgroundColor3 = CourseConfig.Theme.DangerColor
    edge.BackgroundTransparency = 1
    edge.BorderSizePixel = 0
    edge.Rotation = rotation or 0
    edge.Parent = deathOverlay

    local gradient = Instance.new("UIGradient")
    gradient.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.1),
        NumberSequenceKeypoint.new(1, 1),
    })
    gradient.Rotation = rotation or 0
    gradient.Parent = edge

    return edge
end

local deathEdges = {
    createDeathEdge(UDim2.new(1, 0, 0, 130), UDim2.fromOffset(0, 0), 90),
    createDeathEdge(UDim2.new(1, 0, 0, 130), UDim2.new(0, 0, 1, -130), -90),
    createDeathEdge(UDim2.new(0, 130, 1, 0), UDim2.fromOffset(0, 0), 0),
    createDeathEdge(UDim2.new(0, 130, 1, 0), UDim2.new(1, -130, 0, 0), 180),
}

local respawnLabel = Instance.new("TextLabel")
respawnLabel.AnchorPoint = Vector2.new(0.5, 0.5)
respawnLabel.Position = UDim2.fromScale(0.5, 0.5)
respawnLabel.Size = UDim2.fromOffset(320, 54)
respawnLabel.BackgroundTransparency = 1
respawnLabel.Font = Enum.Font.GothamBlack
respawnLabel.Text = "RESPAWNING..."
respawnLabel.TextColor3 = Color3.fromRGB(255, 240, 238)
respawnLabel.TextSize = 28
respawnLabel.TextTransparency = 1
respawnLabel.Parent = deathOverlay

local deathSound = Instance.new("Sound")
deathSound.SoundId = DEATH_SOUND_ID
deathSound.Volume = 0.7
deathSound.Parent = screenGui

local deathToken = 0
local lastCountdownBeat = -1

local countdownTickSound = Instance.new("Sound")
countdownTickSound.SoundId = COUNTDOWN_TICK_SOUND_ID
countdownTickSound.Volume = 0.45
countdownTickSound.Parent = screenGui

local countdownGoSound = Instance.new("Sound")
countdownGoSound.SoundId = COUNTDOWN_GO_SOUND_ID
countdownGoSound.Volume = 0.32
countdownGoSound.Parent = screenGui

local function formatElapsed(totalSeconds)
    local minutes = math.floor(totalSeconds / 60)
    local seconds = totalSeconds % 60
    return string.format("%02d:%02d", minutes, seconds)
end

local function showToast(titleText, bodyText)
    toastToken += 1
    local currentToken = toastToken

    toastTitle.Text = titleText
    toastBody.Text = bodyText

    TweenService:Create(toast, TweenInfo.new(0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
        Position = UDim2.new(0.5, 0, 0, 18),
    }):Play()

    task.delay(2.4, function()
        if currentToken ~= toastToken then
            return
        end

        TweenService:Create(toast, TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {
            Position = UDim2.new(0.5, 0, 0, -90),
        }):Play()
    end)
end

local function playDeathFeedback()
    deathToken += 1
    local currentToken = deathToken

    deathSound:Play()

    for _, edge in ipairs(deathEdges) do
        edge.BackgroundTransparency = 1
        TweenService:Create(edge, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            BackgroundTransparency = 0.3,
        }):Play()
    end

    respawnLabel.TextTransparency = 1
    TweenService:Create(respawnLabel, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        TextTransparency = 0,
    }):Play()

    task.delay(0.18, function()
        if currentToken ~= deathToken then
            return
        end

        for _, edge in ipairs(deathEdges) do
            TweenService:Create(edge, TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                BackgroundTransparency = 1,
            }):Play()
        end

        TweenService:Create(respawnLabel, TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
            TextTransparency = 1,
        }):Play()
    end)
end

local function bindCharacter(character)
    local humanoid = character:FindFirstChildOfClass("Humanoid") or character:WaitForChild("Humanoid")
    humanoid.Died:Connect(function()
        playDeathFeedback()
    end)
end

local function updateCountdownAudio()
    local countdownActive = player:GetAttribute("CountdownActive") == true
    if not countdownActive then
        lastCountdownBeat = -1
        return
    end

    local countdownEndsAt = player:GetAttribute("CountdownEndsAt") or 0
    local remaining = math.max(0, math.ceil(countdownEndsAt - Workspace:GetServerTimeNow()))
    if remaining == lastCountdownBeat then
        return
    end

    lastCountdownBeat = remaining
    if remaining > 0 then
        countdownTickSound.TimePosition = 0
        countdownTickSound:Play()
    else
        countdownGoSound.TimePosition = 0
        countdownGoSound:Play()
    end
end

local function updateRunStats()
    local deaths = player:GetAttribute("Deaths") or 0
    local runStartedAt = player:GetAttribute("RunStartedAt") or 0
    local runFinishedAt = player:GetAttribute("RunFinishedAt") or 0

    deathsValueLabel.Text = tostring(deaths)

    if runStartedAt > 0 then
        local elapsed = math.max(0, (runFinishedAt > 0 and runFinishedAt or Workspace:GetServerTimeNow()) - runStartedAt)
        timeValueLabel.Text = formatElapsed(elapsed)
    else
        timeValueLabel.Text = "--:--"
    end
end

local function updateHud()
    local currentStage = math.clamp(player:GetAttribute("CurrentStage") or 0, 0, CourseConfig.StageCount)
    local stageTotal = player:GetAttribute("StageTotal") or CourseConfig.StageCount
    local progress = stageTotal > 0 and (currentStage / stageTotal) or 0
    local countdownActive = player:GetAttribute("CountdownActive") == true
    local hasStartedRun = player:GetAttribute("HasStartedRun") == true
    local needsMenu = player:GetAttribute("NeedsMenu") == true
    local runFinishedAt = player:GetAttribute("RunFinishedAt") or 0

    -- Hide HUD during menu and finish overlay
    local showHud = hasStartedRun or (currentStage > 0 and runFinishedAt <= 0)
    frame.Visible = showHud and not needsMenu

    stageLabel.Text = string.format("Stage %d / %d", currentStage, stageTotal)
    nameLabel.Text = CourseConfig.StageLabels[currentStage] or "Keep moving"

    if currentStage >= stageTotal then
        modeValueLabel.Text = "CLEAR"
    elseif countdownActive then
        modeValueLabel.Text = "COUNT"
    elseif needsMenu then
        modeValueLabel.Text = "READY"
    elseif hasStartedRun then
        modeValueLabel.Text = "LIVE"
    else
        modeValueLabel.Text = "OPEN"
    end

    if currentStage >= stageTotal then
        hintLabel.Text = "Summit clear! Replay untuk kejar waktu terbaik."
    elseif countdownActive then
        hintLabel.Text = "Countdown aktif. Bersiap untuk sprint!"
    elseif needsMenu then
        hintLabel.Text = "Buka menu utama untuk memulai run."
    else
        hintLabel.Text = "Sentuh checkpoint untuk simpan progres. Hindari lava!"
    end

    if currentStage > lastShownStage then
        if currentStage >= stageTotal then
            showToast("Summit Clear! 🏆", "Kamu menyelesaikan Stone Academy Obby!")
        else
            showToast("Checkpoint Aman ✅", string.format("Stage %d: %s", currentStage, CourseConfig.StageLabels[currentStage] or "Progress"))
        end
        lastShownStage = currentStage
    end

    TweenService:Create(barFill, TweenInfo.new(0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
        Size = UDim2.new(progress, 0, 1, 0),
    }):Play()

    updateRunStats()
end

player:GetAttributeChangedSignal("CurrentStage"):Connect(updateHud)
player:GetAttributeChangedSignal("StageTotal"):Connect(updateHud)
player:GetAttributeChangedSignal("Deaths"):Connect(updateRunStats)
player:GetAttributeChangedSignal("RunStartedAt"):Connect(updateRunStats)
player:GetAttributeChangedSignal("RunFinishedAt"):Connect(function()
    updateRunStats()
    updateHud()
end)
player:GetAttributeChangedSignal("NeedsMenu"):Connect(updateHud)
player:GetAttributeChangedSignal("CountdownActive"):Connect(function()
    updateHud()
    updateCountdownAudio()
end)
player:GetAttributeChangedSignal("CountdownEndsAt"):Connect(updateCountdownAudio)
player:GetAttributeChangedSignal("HasStartedRun"):Connect(updateHud)

player.CharacterAdded:Connect(bindCharacter)

if player.Character then
    bindCharacter(player.Character)
end

task.spawn(function()
    while screenGui.Parent do
        updateRunStats()
        updateCountdownAudio()
        task.wait(0.25)
    end
end)

showToast("Ready", "Masuk ke pad biru lalu mulai lari ke summit.")
updateHud()