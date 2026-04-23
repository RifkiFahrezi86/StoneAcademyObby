local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Runtime = ReplicatedStorage:WaitForChild("StoneAcademyRuntime")

local CourseConfig = require(Shared:WaitForChild("CourseConfig"))
local MetaConfig = require(Shared:WaitForChild("MetaConfig"))
local requestRemote = Runtime:WaitForChild("Request")

local existingGui = playerGui:FindFirstChild("StoneAcademyMetaUi")
if existingGui then
    existingGui:Destroy()
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "StoneAcademyMetaUi"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.DisplayOrder = 20
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = playerGui

local trailCards = {}
local leaderboardRows = {}
local winLeaderboardRows = {}
local lastShownFinishStamp = 0
local globalLeaderboardEntries = {}
local globalWinsLeaderboardEntries = {}
local nextGlobalLeaderboardRefreshAt = 0
local menuCameraAngle = 0
local menuCameraFov = 70
local shopOverlay
local boostsOverlay
local finishOverlay
local leaderboardPanel
local statusPanel
local widgetDock
local leaderboardDockButton
local statusDockButton
local menuDockButton
local lobbyNavBar
local navBoardsButton
local navShopButton
local navStoreButton
local navProfileButton
local navPlayButton
local runningBoardsButton
local profileOverlay
local lastStageSpotlightStage = -1
local leaderboardPanelOpen = true
local statusPanelOpen = true
local menuDismissed = false
local runningBoardsRequested = false

local UI_STATES = {
    MENU = "MENU",
    LOBBY = "LOBBY",
    RUNNING = "RUNNING",
    FINISH = "FINISH",
}

local function createCorner(parent, radius)
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, radius)
    corner.Parent = parent
end

local function createStroke(parent, transparency, thickness)
    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(255, 255, 255)
    stroke.Transparency = transparency
    stroke.Thickness = thickness
    stroke.Parent = parent
end

local function createGradient(parent, topColor, bottomColor, rotation)
    local gradient = Instance.new("UIGradient")
    gradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, topColor),
        ColorSequenceKeypoint.new(1, bottomColor),
    })
    gradient.Rotation = rotation or 90
    gradient.Parent = parent
end

local function createAmbientBlob(parent, size, position, color, transparency, rotation)
    local blob = Instance.new("Frame")
    blob.AnchorPoint = Vector2.new(0.5, 0.5)
    blob.BackgroundColor3 = color
    blob.BackgroundTransparency = transparency
    blob.BorderSizePixel = 0
    blob.Position = position
    blob.Size = size
    blob.Rotation = rotation or 0
    blob.Parent = parent
    createCorner(blob, 999)

    local gradient = Instance.new("UIGradient")
    gradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, color:Lerp(Color3.new(1, 1, 1), 0.08)),
        ColorSequenceKeypoint.new(1, color),
    })
    gradient.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.04),
        NumberSequenceKeypoint.new(1, 0.24),
    })
    gradient.Rotation = 45
    gradient.Parent = blob

    return blob
end

local function createPanel(parent, size, position, anchorPoint)
    local panel = Instance.new("Frame")
    panel.Size = size
    panel.Position = position
    panel.AnchorPoint = anchorPoint or Vector2.new(0, 0)
    panel.BackgroundColor3 = CourseConfig.Theme.PanelBottom
    panel.BackgroundTransparency = 0.03
    panel.Parent = parent
    createCorner(panel, 22)

    local shadow = Instance.new("Frame")
    shadow.Name = "Shadow"
    shadow.AnchorPoint = Vector2.new(0.5, 0.5)
    shadow.BackgroundColor3 = CourseConfig.Theme.DeepBackground
    shadow.BackgroundTransparency = 0.5
    shadow.BorderSizePixel = 0
    shadow.Position = UDim2.fromScale(0.5, 0.5) + UDim2.fromOffset(0, 14)
    shadow.Size = UDim2.new(1, 18, 1, 22)
    shadow.ZIndex = panel.ZIndex - 1
    shadow.Parent = panel
    createCorner(shadow, 28)

    local shadowGradient = Instance.new("UIGradient")
    shadowGradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, CourseConfig.Theme.DeepBackground),
        ColorSequenceKeypoint.new(1, CourseConfig.Theme.PanelBottom),
    })
    shadowGradient.Rotation = 90
    shadowGradient.Parent = shadow

    createStroke(panel, 0.72, 1.2)
    createGradient(panel, CourseConfig.Theme.PanelTop, CourseConfig.Theme.PanelBottom, 90)

    local topSheen = Instance.new("Frame")
    topSheen.Name = "TopSheen"
    topSheen.BackgroundColor3 = CourseConfig.Theme.FoamColor
    topSheen.BackgroundTransparency = 0.9
    topSheen.BorderSizePixel = 0
    topSheen.Size = UDim2.new(1, -28, 0, 52)
    topSheen.Position = UDim2.fromOffset(14, 10)
    topSheen.Parent = panel
    createCorner(topSheen, 18)

    local sheenGradient = Instance.new("UIGradient")
    sheenGradient.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.08),
        NumberSequenceKeypoint.new(1, 0.95),
    })
    sheenGradient.Rotation = 90
    sheenGradient.Parent = topSheen

    return panel
end

local function createLabel(parent, text, size, position, textSize, color, font)
    local label = Instance.new("TextLabel")
    label.BackgroundTransparency = 1
    label.Size = size
    label.Position = position or UDim2.fromOffset(0, 0)
    label.Font = font or Enum.Font.GothamMedium
    label.Text = text
    label.TextSize = textSize
    label.TextColor3 = color or Color3.fromRGB(245, 247, 250)
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = parent
    return label
end

local function createButton(parent, text, size, position, backgroundColor, textColor)
    local button = Instance.new("TextButton")
    button.Size = size
    button.Position = position
    button.BackgroundColor3 = backgroundColor
    button.Font = Enum.Font.GothamBold
    button.Text = text
    button.TextSize = 18
    button.TextColor3 = textColor or Color3.fromRGB(20, 23, 28)
    button.AutoButtonColor = true
    button.Parent = parent
    createCorner(button, 18)
    createStroke(button, 0.7, 1.1)
    createGradient(button, backgroundColor:Lerp(Color3.new(1, 1, 1), 0.14), backgroundColor:Lerp(CourseConfig.Theme.PanelBottom, 0.14), 90)

    local scale = Instance.new("UIScale")
    scale.Scale = 1
    scale.Parent = button

    local baseColor = backgroundColor
    local hoverColor = backgroundColor:Lerp(Color3.new(1, 1, 1), 0.1)

    local function tweenButton(targetScale, targetColor)
        TweenService:Create(scale, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            Scale = targetScale,
        }):Play()
        TweenService:Create(button, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            BackgroundColor3 = targetColor,
        }):Play()
    end

    button.MouseEnter:Connect(function()
        tweenButton(1.035, hoverColor)
    end)

    button.MouseLeave:Connect(function()
        tweenButton(1, baseColor)
    end)

    button.MouseButton1Down:Connect(function()
        tweenButton(0.97, hoverColor)
    end)

    button.MouseButton1Up:Connect(function()
        tweenButton(1.035, hoverColor)
    end)

    return button
end

local function formatElapsed(totalSeconds)
    if totalSeconds <= 0 then
        return "00:00.00"
    end

    local minutes = math.floor(totalSeconds / 60)
    local seconds = math.floor(totalSeconds % 60)
    local centiseconds = math.floor((totalSeconds - math.floor(totalSeconds)) * 100)
    return string.format("%02d:%02d.%02d", minutes, seconds, centiseconds)
end

local function getOwnedTrails()
    local owned = {
        Classic = true,
    }

    local serialized = player:GetAttribute("OwnedTrails")
    if typeof(serialized) ~= "string" then
        return owned
    end

    for trailId in string.gmatch(serialized, "[^,]+") do
        owned[trailId] = true
    end

    return owned
end

local function getServerNow()
    return Workspace:GetServerTimeNow()
end

local function getMenuCameraRig()
    local courseModel = Workspace:FindFirstChild("StoneAcademyCourse")
    if not courseModel then
        return nil, nil
    end

    return courseModel:FindFirstChild("MenuCameraAnchor"), courseModel:FindFirstChild("MenuCameraFocus")
end

local function isCursorUiMode()
    return player:GetAttribute("NeedsMenu") == true
        or (shopOverlay and shopOverlay.Visible)
        or (boostsOverlay and boostsOverlay.Visible)
    or (profileOverlay and profileOverlay.Visible)
        or (finishOverlay and finishOverlay.Visible)
end

local function syncMouseState()
    if isCursorUiMode() then
        UserInputService.MouseIconEnabled = true
        UserInputService.MouseBehavior = Enum.MouseBehavior.Default
        return
    end

    UserInputService.MouseIconEnabled = true
    UserInputService.MouseBehavior = Enum.MouseBehavior.Default
end

local function releaseMenuCamera(currentCamera)
    if not currentCamera or currentCamera.CameraType ~= Enum.CameraType.Scriptable then
        return
    end

    menuCameraFov = 70
    currentCamera.CameraType = Enum.CameraType.Custom
    currentCamera.FieldOfView = 70

    local character = player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if humanoid then
        currentCamera.CameraSubject = humanoid
    end
end

local function updateMenuCamera(deltaTime)
    local currentCamera = Workspace.CurrentCamera
    if not currentCamera then
        return
    end

    syncMouseState()

    if player:GetAttribute("NeedsMenu") ~= true then
        releaseMenuCamera(currentCamera)
        return
    end

    local anchor, focus = getMenuCameraRig()
    if not anchor or not focus then
        releaseMenuCamera(currentCamera)
        return
    end

    menuCameraAngle += deltaTime * 0.34
    menuCameraFov += (54 - menuCameraFov) * math.clamp(deltaTime * 4.5, 0, 1)

    local orbitOffset = Vector3.new(
        math.cos(menuCameraAngle) * 6.5,
        math.sin(menuCameraAngle * 1.3) * 1.4,
        math.sin(menuCameraAngle) * 4.5
    )
    local targetPosition = anchor.Position + orbitOffset
    local focusPosition = focus.Position + Vector3.new(0, 2.8, 0)

    currentCamera.CameraType = Enum.CameraType.Scriptable
    currentCamera.FieldOfView = menuCameraFov
    currentCamera.CFrame = CFrame.new(targetPosition, focusPosition)
end

local overlay = Instance.new("Frame")
overlay.Size = UDim2.fromScale(1, 1)
overlay.BackgroundColor3 = CourseConfig.Theme.DeepBackground
overlay.BackgroundTransparency = 0.24
overlay.Visible = false
overlay.Parent = screenGui
createGradient(overlay, CourseConfig.Theme.PanelTop, CourseConfig.Theme.DeepBackground, 0)

createAmbientBlob(screenGui, UDim2.fromOffset(440, 440), UDim2.new(0, -40, 0, 90), CourseConfig.Theme.AccentColor, 0.88, 12)
createAmbientBlob(screenGui, UDim2.fromOffset(380, 380), UDim2.new(1, 120, 1, -40), CourseConfig.Theme.TrimColor, 0.9, -18)
createAmbientBlob(overlay, UDim2.fromOffset(620, 620), UDim2.new(0, -90, 0, -80), CourseConfig.Theme.AccentColor, 0.9, 0)
createAmbientBlob(overlay, UDim2.fromOffset(580, 580), UDim2.new(1, 80, 0.5, 0), CourseConfig.Theme.TrimColor, 0.92, 0)

local menuPanel = createPanel(overlay, UDim2.fromOffset(980, 540), UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5))
local closeMenuButton = createButton(menuPanel, "Close", UDim2.fromOffset(112, 40), UDim2.new(1, -132, 0, 18), Color3.fromRGB(36, 43, 53), Color3.fromRGB(245, 247, 250))

local leftColumn = Instance.new("Frame")
leftColumn.BackgroundTransparency = 1
leftColumn.Size = UDim2.new(0.56, 0, 1, 0)
leftColumn.Parent = menuPanel

local rightColumn = Instance.new("Frame")
rightColumn.BackgroundTransparency = 1
rightColumn.Size = UDim2.new(0.4, 0, 1, 0)
rightColumn.Position = UDim2.new(0.58, 0, 0, 0)
rightColumn.Parent = menuPanel

local leftPadding = Instance.new("UIPadding")
leftPadding.PaddingTop = UDim.new(0, 30)
leftPadding.PaddingBottom = UDim.new(0, 30)
leftPadding.PaddingLeft = UDim.new(0, 30)
leftPadding.PaddingRight = UDim.new(0, 30)
leftPadding.Parent = leftColumn

local rightPadding = leftPadding:Clone()
rightPadding.Parent = rightColumn

createLabel(leftColumn, "OBSTACLE COURSE", UDim2.new(1, 0, 0, 22), UDim2.fromOffset(0, 0), 14, CourseConfig.Theme.AccentColor, Enum.Font.GothamBold)
createLabel(leftColumn, "Stone Academy Rush", UDim2.new(1, 0, 0, 70), UDim2.fromOffset(0, 24), 56, Color3.fromRGB(249, 245, 235), Enum.Font.GothamBlack)

local menuBody = createLabel(leftColumn, "Lompat cepat, sentuh checkpoint, dan selesaikan 7 stage untuk mencatat waktu terbaikmu di papan global.", UDim2.new(1, -8, 0, 74), UDim2.fromOffset(0, 104), 18, Color3.fromRGB(216, 227, 236), Enum.Font.GothamMedium)
menuBody.TextWrapped = true
menuBody.TextYAlignment = Enum.TextYAlignment.Top

local liveOpsRow = Instance.new("Frame")
liveOpsRow.BackgroundTransparency = 1
liveOpsRow.Size = UDim2.new(1, 0, 0, 34)
liveOpsRow.Position = UDim2.fromOffset(0, 174)
liveOpsRow.Parent = leftColumn

local liveOpsLayout = Instance.new("UIListLayout")
liveOpsLayout.FillDirection = Enum.FillDirection.Horizontal
liveOpsLayout.Padding = UDim.new(0, 10)
liveOpsLayout.Parent = liveOpsRow

local function createPill(parent, text, backgroundColor, textColor)
    local pill = Instance.new("TextLabel")
    pill.AutomaticSize = Enum.AutomaticSize.X
    pill.BackgroundColor3 = backgroundColor
    pill.BackgroundTransparency = 0.06
    pill.Font = Enum.Font.GothamBold
    pill.Size = UDim2.fromOffset(48, 30)
    pill.Text = "  " .. text .. "  "
    pill.TextColor3 = textColor or Color3.fromRGB(18, 23, 30)
    pill.TextSize = 13
    pill.Parent = parent
    createCorner(pill, 999)
    return pill
end

createPill(liveOpsRow, "7 STAGE", CourseConfig.Theme.TrimColor)
createPill(liveOpsRow, "GLOBAL RANK", CourseConfig.Theme.AccentColor)
createPill(liveOpsRow, "ACHIEVEMENTS", Color3.fromRGB(255, 166, 120))

local ribbon = Instance.new("Frame")
ribbon.Size = UDim2.fromOffset(170, 8)
ribbon.Position = UDim2.fromOffset(0, 218)
ribbon.BackgroundColor3 = CourseConfig.Theme.TrimColor
ribbon.Parent = leftColumn
createCorner(ribbon, 999)
createGradient(ribbon, CourseConfig.Theme.TrimColor, CourseConfig.Theme.AccentColor, 0)

local heroStats = Instance.new("Frame")
heroStats.BackgroundTransparency = 1
heroStats.Size = UDim2.new(1, 0, 0, 72)
heroStats.Position = UDim2.fromOffset(0, 240)
heroStats.Parent = leftColumn

local heroStatsLayout = Instance.new("UIListLayout")
heroStatsLayout.FillDirection = Enum.FillDirection.Horizontal
heroStatsLayout.Padding = UDim.new(0, 10)
heroStatsLayout.Parent = heroStats

local function createHeroChip(valueText, labelText, accentColor)
    local chip = createPanel(heroStats, UDim2.fromOffset(138, 72), UDim2.fromOffset(0, 0), Vector2.new(0, 0))
    chip.BackgroundTransparency = 0.01

    local accent = Instance.new("Frame")
    accent.BackgroundColor3 = accentColor
    accent.BorderSizePixel = 0
    accent.Position = UDim2.fromOffset(12, 12)
    accent.Size = UDim2.fromOffset(26, 8)
    accent.Parent = chip
    createCorner(accent, 999)

    local valueLabel = createLabel(chip, valueText, UDim2.new(1, -24, 0, 28), UDim2.fromOffset(12, 24), 24, Color3.fromRGB(248, 250, 252), Enum.Font.GothamBlack)
    valueLabel.TextYAlignment = Enum.TextYAlignment.Center

    local bodyLabel = createLabel(chip, labelText, UDim2.new(1, -24, 0, 18), UDim2.fromOffset(12, 48), 12, Color3.fromRGB(195, 208, 219), Enum.Font.GothamBold)
    bodyLabel.TextYAlignment = Enum.TextYAlignment.Center
end

createHeroChip("7", "STAGES", CourseConfig.Theme.AccentColor)
createHeroChip("2", "LEADERBOARDS", CourseConfig.Theme.TrimColor)
createHeroChip("7", "ACHIEVEMENTS", Color3.fromRGB(255, 164, 120))

local playButton = createButton(leftColumn, "Play Run", UDim2.fromOffset(206, 54), UDim2.fromOffset(0, 330), CourseConfig.Theme.TrimColor)
local openShopButton = createButton(leftColumn, "Open Trail Boutique", UDim2.fromOffset(242, 54), UDim2.fromOffset(220, 330), Color3.fromRGB(37, 73, 91), Color3.fromRGB(245, 247, 250))

createLabel(leftColumn, "Cara Bermain", UDim2.new(1, 0, 0, 26), UDim2.fromOffset(0, 404), 24, Color3.fromRGB(248, 244, 236), Enum.Font.GothamBold)

local bulletBody = createLabel(leftColumn, "1. Tekan Play untuk memulai run.\n2. Sentuh checkpoint untuk simpan progres.\n3. Finish secepat mungkin untuk bonus coin dan catatan waktu terbaik!", UDim2.new(1, -6, 0, 86), UDim2.fromOffset(0, 440), 18, Color3.fromRGB(207, 216, 224), Enum.Font.GothamMedium)
bulletBody.TextWrapped = true
bulletBody.TextYAlignment = Enum.TextYAlignment.Top

local highlightPanel = createPanel(rightColumn, UDim2.new(1, 0, 1, 0), UDim2.fromOffset(0, 0), Vector2.new(0, 0))
createLabel(highlightPanel, "Feature Deck", UDim2.new(1, -36, 0, 28), UDim2.fromOffset(18, 18), 24, CourseConfig.Theme.TrimColor, Enum.Font.GothamBlack)

local featureStack = Instance.new("Frame")
featureStack.BackgroundTransparency = 1
featureStack.Size = UDim2.new(1, -36, 0, 312)
featureStack.Position = UDim2.fromOffset(18, 60)
featureStack.Parent = highlightPanel

local featureLayout = Instance.new("UIListLayout")
featureLayout.Padding = UDim.new(0, 12)
featureLayout.Parent = featureStack

local function createFeatureCard(titleText, bodyText, accentColor)
    local card = createPanel(featureStack, UDim2.new(1, 0, 0, 96), UDim2.fromOffset(0, 0), Vector2.new(0, 0))
    card.BackgroundTransparency = 0.02

    local accent = Instance.new("Frame")
    accent.Size = UDim2.fromOffset(8, 54)
    accent.Position = UDim2.fromOffset(14, 20)
    accent.BackgroundColor3 = accentColor
    accent.Parent = card
    createCorner(accent, 999)

    createLabel(card, titleText, UDim2.new(1, -44, 0, 26), UDim2.fromOffset(34, 16), 20, Color3.fromRGB(248, 244, 236), Enum.Font.GothamBold)
    local body = createLabel(card, bodyText, UDim2.new(1, -44, 0, 40), UDim2.fromOffset(34, 42), 15, Color3.fromRGB(203, 212, 220), Enum.Font.GothamMedium)
    body.TextWrapped = true
    body.TextYAlignment = Enum.TextYAlignment.Top
end

createFeatureCard("Countdown Start", "Timer 3 detik untuk persiapan. Semua run dimulai dengan ritme yang adil.", CourseConfig.Theme.AccentColor)
createFeatureCard("Trail Boutique", "Kumpulkan coin untuk membeli trail keren. 7 pilihan tersedia!", CourseConfig.Theme.TrimColor)
createFeatureCard("Time Bonus", "Finish lebih cepat = bonus coin lebih besar. Kejar Lightning Run!", Color3.fromRGB(255, 162, 103))

local premiumCard = createPanel(highlightPanel, UDim2.new(1, -36, 0, 154), UDim2.new(0, 18, 1, -172), Vector2.new(0, 0))
premiumCard.BackgroundTransparency = 0.02
createLabel(premiumCard, "Tips Pro", UDim2.new(1, -24, 0, 24), UDim2.fromOffset(12, 12), 20, Color3.fromRGB(248, 244, 236), Enum.Font.GothamBold)
local premiumBody = createLabel(premiumCard, "Fokusmu: start, jaga ritme, sentuh checkpoint, kejar finish tercepat!", UDim2.new(1, -24, 0, 34), UDim2.fromOffset(12, 40), 14, Color3.fromRGB(203, 212, 220), Enum.Font.GothamMedium)
premiumBody.TextWrapped = true
premiumBody.TextYAlignment = Enum.TextYAlignment.Top

local premiumGuide = createLabel(premiumCard, "Claim daily reward setiap hari untuk streak bonus. Buka Boutique untuk trail keren, dan Store untuk boost tambahan.", UDim2.new(1, -24, 0, 54), UDim2.fromOffset(12, 84), 15, Color3.fromRGB(214, 222, 230), Enum.Font.GothamMedium)
premiumGuide.TextWrapped = true
premiumGuide.TextYAlignment = Enum.TextYAlignment.Top

local menuToast = createPanel(leftColumn, UDim2.new(1, -6, 0, 54), UDim2.fromOffset(0, 494), Vector2.new(0, 0))
menuToast.BackgroundTransparency = 0.02
local menuToastLabel = createLabel(menuToast, "Tekan Play untuk mulai, atau buka Boutique untuk lihat trail.", UDim2.new(1, -24, 1, 0), UDim2.fromOffset(12, 0), 15, Color3.fromRGB(214, 222, 230), Enum.Font.GothamMedium)
menuToastLabel.TextYAlignment = Enum.TextYAlignment.Center

shopOverlay = Instance.new("Frame")
shopOverlay.Size = UDim2.fromScale(1, 1)
shopOverlay.BackgroundColor3 = CourseConfig.Theme.DeepBackground
shopOverlay.BackgroundTransparency = 0.3
shopOverlay.Visible = false
shopOverlay.Parent = screenGui

createAmbientBlob(shopOverlay, UDim2.fromOffset(580, 580), UDim2.new(0, -80, 0.2, 0), CourseConfig.Theme.AccentColor, 0.91, 0)
createAmbientBlob(shopOverlay, UDim2.fromOffset(520, 520), UDim2.new(1, 40, 0.85, 0), CourseConfig.Theme.TrimColor, 0.93, 0)

local shopPanel = createPanel(shopOverlay, UDim2.fromOffset(920, 550), UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5))
createLabel(shopPanel, "Trail Boutique", UDim2.new(1, -40, 0, 32), UDim2.fromOffset(20, 18), 30, CourseConfig.Theme.TrimColor, Enum.Font.GothamBlack)
createLabel(shopPanel, "Pilih dan equip trail untuk tampil keren di setiap run!", UDim2.new(1, -40, 0, 20), UDim2.fromOffset(20, 52), 16, Color3.fromRGB(206, 214, 223), Enum.Font.GothamMedium)
local shopCoinsLabel = createLabel(shopPanel, "Coins: 0", UDim2.new(0, 180, 0, 26), UDim2.fromOffset(20, 82), 20, CourseConfig.Theme.AccentColor, Enum.Font.GothamBlack)
local closeShopButton = createButton(shopPanel, "Close", UDim2.fromOffset(120, 42), UDim2.new(1, -140, 0, 20), Color3.fromRGB(36, 43, 53), Color3.fromRGB(245, 247, 250))

boostsOverlay = Instance.new("Frame")
boostsOverlay.Size = UDim2.fromScale(1, 1)
boostsOverlay.BackgroundColor3 = CourseConfig.Theme.DeepBackground
boostsOverlay.BackgroundTransparency = 0.34
boostsOverlay.Visible = false
boostsOverlay.Parent = screenGui

createAmbientBlob(boostsOverlay, UDim2.fromOffset(420, 420), UDim2.new(0, -50, 0.32, 0), CourseConfig.Theme.TrimColor, 0.92, 0)
createAmbientBlob(boostsOverlay, UDim2.fromOffset(460, 460), UDim2.new(1, 40, 0.72, 0), CourseConfig.Theme.AccentColor, 0.93, 0)

local boostsPanel = createPanel(boostsOverlay, UDim2.fromOffset(560, 296), UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5))
createLabel(boostsPanel, "Boost Store", UDim2.new(1, -40, 0, 30), UDim2.fromOffset(20, 20), 30, CourseConfig.Theme.TrimColor, Enum.Font.GothamBlack)
local boostsBody = createLabel(boostsPanel, "Boost untuk mempercepat progresmu. Gunakan coin atau Robux!", UDim2.new(1, -40, 0, 42), UDim2.fromOffset(20, 56), 15, Color3.fromRGB(206, 214, 223), Enum.Font.GothamMedium)
boostsBody.TextWrapped = true
boostsBody.TextYAlignment = Enum.TextYAlignment.Top
local closeBoostsButton = createButton(boostsPanel, "Close", UDim2.fromOffset(112, 40), UDim2.new(1, -132, 0, 18), Color3.fromRGB(36, 43, 53), Color3.fromRGB(245, 247, 250))

local boostsGrid = Instance.new("Frame")
boostsGrid.BackgroundTransparency = 1
boostsGrid.Size = UDim2.new(1, -40, 0, 108)
boostsGrid.Position = UDim2.fromOffset(20, 126)
boostsGrid.Parent = boostsPanel

local boostsLayout = Instance.new("UIGridLayout")
boostsLayout.CellSize = UDim2.fromOffset(240, 42)
boostsLayout.CellPadding = UDim2.fromOffset(10, 10)
boostsLayout.Parent = boostsGrid

local doubleCoinsButton = createButton(boostsGrid, "Double Coins", UDim2.fromOffset(240, 42), UDim2.fromOffset(0, 0), CourseConfig.Theme.TrimColor)
doubleCoinsButton.TextSize = 15
local vipButton = createButton(boostsGrid, "VIP Lounge", UDim2.fromOffset(240, 42), UDim2.fromOffset(0, 0), CourseConfig.Theme.AccentColor)
vipButton.TextSize = 15
local coinPackButton = createButton(boostsGrid, "+120 Coins", UDim2.fromOffset(240, 42), UDim2.fromOffset(0, 0), Color3.fromRGB(255, 183, 110))
coinPackButton.TextSize = 15
local largePackButton = createButton(boostsGrid, "+350 Coins", UDim2.fromOffset(240, 42), UDim2.fromOffset(0, 0), Color3.fromRGB(255, 139, 94))
largePackButton.TextSize = 15
local skipStageButton = createButton(boostsGrid, "Skip Stage", UDim2.fromOffset(240, 42), UDim2.fromOffset(0, 0), Color3.fromRGB(221, 114, 114), Color3.fromRGB(255, 244, 244))
skipStageButton.TextSize = 15

local boostsHint = createLabel(boostsPanel, "Fokus utama tetap clear run yang bersih dan cepat. Boost hanya untuk yang butuh bantuan!", UDim2.new(1, -40, 0, 38), UDim2.fromOffset(20, 246), 14, Color3.fromRGB(192, 202, 211), Enum.Font.GothamMedium)
boostsHint.TextWrapped = true

profileOverlay = Instance.new("Frame")
profileOverlay.Size = UDim2.fromScale(1, 1)
profileOverlay.BackgroundColor3 = CourseConfig.Theme.DeepBackground
profileOverlay.BackgroundTransparency = 0.32
profileOverlay.Visible = false
profileOverlay.Parent = screenGui

createAmbientBlob(profileOverlay, UDim2.fromOffset(500, 500), UDim2.new(0, -60, 0.24, 0), CourseConfig.Theme.AccentColor, 0.92, 0)
createAmbientBlob(profileOverlay, UDim2.fromOffset(520, 520), UDim2.new(1, 60, 0.78, 0), CourseConfig.Theme.TrimColor, 0.94, 0)

local profilePanel = createPanel(profileOverlay, UDim2.fromOffset(640, 430), UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5))
createLabel(profilePanel, "Profil Runner", UDim2.new(1, -40, 0, 34), UDim2.fromOffset(20, 18), 30, CourseConfig.Theme.TrimColor, Enum.Font.GothamBlack)
local profileBody = createLabel(profilePanel, "Pantau progres, achievement, dan statistik utama run kamu di sini.", UDim2.new(1, -40, 0, 24), UDim2.fromOffset(20, 54), 15, Color3.fromRGB(206, 214, 223), Enum.Font.GothamMedium)
profileBody.TextWrapped = true
local closeProfileButton = createButton(profilePanel, "Close", UDim2.fromOffset(112, 40), UDim2.new(1, -132, 0, 18), Color3.fromRGB(36, 43, 53), Color3.fromRGB(245, 247, 250))

local profileStatsCard = createPanel(profilePanel, UDim2.new(1, -40, 0, 118), UDim2.fromOffset(20, 94), Vector2.new(0, 0))
profileStatsCard.BackgroundTransparency = 0.02
createLabel(profileStatsCard, "Statistik", UDim2.new(1, -24, 0, 22), UDim2.fromOffset(12, 12), 18, Color3.fromRGB(248, 244, 236), Enum.Font.GothamBold)
local profileStatsBody = createLabel(profileStatsCard, "Wins 0\nBest Time --:--.--\nTotal Coins 0\nNo Death Clears 0\nTrail Owned 1", UDim2.new(1, -24, 0, 82), UDim2.fromOffset(12, 34), 15, Color3.fromRGB(214, 222, 230), Enum.Font.GothamMedium)
profileStatsBody.TextWrapped = true
profileStatsBody.TextYAlignment = Enum.TextYAlignment.Top

local profileAchievementsCard = createPanel(profilePanel, UDim2.new(1, -40, 0, 170), UDim2.fromOffset(20, 226), Vector2.new(0, 0))
profileAchievementsCard.BackgroundTransparency = 0.02
createLabel(profileAchievementsCard, "Achievements", UDim2.new(1, -24, 0, 22), UDim2.fromOffset(12, 12), 18, Color3.fromRGB(248, 244, 236), Enum.Font.GothamBold)
local profileAchievementsBody = createLabel(profileAchievementsCard, "Belum ada achievement. Selesaikan run, kumpulkan coin, dan jaga streak harian untuk membuka badge.", UDim2.new(1, -24, 0, 130), UDim2.fromOffset(12, 38), 14, Color3.fromRGB(214, 222, 230), Enum.Font.GothamMedium)
profileAchievementsBody.TextWrapped = true
profileAchievementsBody.TextYAlignment = Enum.TextYAlignment.Top

local shopScroll = Instance.new("ScrollingFrame")
shopScroll.Size = UDim2.new(1, -40, 1, -146)
shopScroll.Position = UDim2.fromOffset(20, 118)
shopScroll.BackgroundTransparency = 1
shopScroll.BorderSizePixel = 0
shopScroll.CanvasSize = UDim2.fromOffset(0, 0)
shopScroll.ScrollBarThickness = 6
shopScroll.Parent = shopPanel

local shopLayout = Instance.new("UIGridLayout")
shopLayout.CellSize = UDim2.fromOffset(270, 196)
shopLayout.CellPadding = UDim2.fromOffset(14, 14)
shopLayout.Parent = shopScroll

leaderboardPanel = createPanel(screenGui, UDim2.fromOffset(280, 302), UDim2.fromOffset(22, 22), Vector2.new(0, 0))
createLabel(leaderboardPanel, "Global Speedrun", UDim2.new(1, -28, 0, 28), UDim2.fromOffset(16, 14), 24, CourseConfig.Theme.TrimColor, Enum.Font.GothamBlack)
createLabel(leaderboardPanel, "Top speedrunner dunia. Kejar posisi teratas!", UDim2.new(1, -28, 0, 34), UDim2.fromOffset(16, 42), 14, Color3.fromRGB(198, 206, 214), Enum.Font.GothamMedium)
local closeLeaderboardButton = createButton(leaderboardPanel, "X", UDim2.fromOffset(30, 30), UDim2.new(1, -44, 0, 14), Color3.fromRGB(44, 52, 62), Color3.fromRGB(245, 247, 250))
closeLeaderboardButton.TextSize = 14

local leaderboardList = Instance.new("Frame")
leaderboardList.BackgroundTransparency = 1
leaderboardList.Size = UDim2.new(1, -32, 1, -98)
leaderboardList.Position = UDim2.fromOffset(16, 82)
leaderboardList.Parent = leaderboardPanel

local leaderboardLayout = Instance.new("UIListLayout")
leaderboardLayout.Padding = UDim.new(0, 8)
leaderboardLayout.Parent = leaderboardList

for index = 1, 6 do
    local row = createPanel(leaderboardList, UDim2.new(1, 0, 0, 30), UDim2.fromOffset(0, 0), Vector2.new(0, 0))
    row.BackgroundTransparency = 0.03
    local nameLabel = createLabel(row, string.format("%d. Waiting...", index), UDim2.new(0.68, 0, 1, 0), UDim2.fromOffset(12, 0), 14, Color3.fromRGB(246, 248, 250), Enum.Font.GothamBold)
    nameLabel.TextYAlignment = Enum.TextYAlignment.Center
    local valueLabel = createLabel(row, "--", UDim2.new(0.3, 0, 1, 0), UDim2.new(1, -90, 0, 0), 14, CourseConfig.Theme.AccentColor, Enum.Font.GothamBold)
    valueLabel.TextXAlignment = Enum.TextXAlignment.Right
    valueLabel.TextYAlignment = Enum.TextYAlignment.Center
    leaderboardRows[index] = {
        nameLabel = nameLabel,
        valueLabel = valueLabel,
    }
end

statusPanel = createPanel(screenGui, UDim2.fromOffset(280, 300), UDim2.new(0, 22, 1, -322), Vector2.new(0, 0))
createLabel(statusPanel, "Status", UDim2.new(1, -24, 0, 24), UDim2.fromOffset(16, 12), 20, CourseConfig.Theme.TrimColor, Enum.Font.GothamBlack)
local statusValueLabel = createLabel(statusPanel, "Tekan Play dari menu atau navbar untuk memulai.", UDim2.new(1, -24, 0, 20), UDim2.fromOffset(16, 42), 15, Color3.fromRGB(207, 216, 224), Enum.Font.GothamMedium)
local statusCoinsLabel = createLabel(statusPanel, "Coins 0 | Best --:--.-- | Wins 0", UDim2.new(1, -24, 0, 18), UDim2.fromOffset(16, 68), 14, Color3.fromRGB(175, 184, 193), Enum.Font.GothamBold)
local closeStatusButton = createButton(statusPanel, "X", UDim2.fromOffset(30, 30), UDim2.new(1, -44, 0, 10), Color3.fromRGB(44, 52, 62), Color3.fromRGB(245, 247, 250))
closeStatusButton.TextSize = 14
local claimDailyButton = createButton(statusPanel, "Claim Daily", UDim2.fromOffset(118, 34), UDim2.fromOffset(16, 98), CourseConfig.Theme.TrimColor)
local openShopQuickButton = createButton(statusPanel, "Boutique", UDim2.fromOffset(118, 34), UDim2.fromOffset(146, 98), CourseConfig.Theme.AccentColor)
local dailyInfoLabel = createLabel(statusPanel, "Daily reward ready.", UDim2.new(1, -24, 0, 18), UDim2.fromOffset(16, 138), 14, Color3.fromRGB(207, 216, 224), Enum.Font.GothamMedium)
createLabel(statusPanel, "Global Wins", UDim2.new(1, -24, 0, 22), UDim2.fromOffset(16, 168), 18, CourseConfig.Theme.TrimColor, Enum.Font.GothamBold)

local winsList = Instance.new("Frame")
winsList.BackgroundTransparency = 1
winsList.Size = UDim2.new(1, -32, 0, 96)
winsList.Position = UDim2.fromOffset(16, 196)
winsList.Parent = statusPanel

local winsLayout = Instance.new("UIListLayout")
winsLayout.Padding = UDim.new(0, 6)
winsLayout.Parent = winsList

for index = 1, 4 do
    local row = createPanel(winsList, UDim2.new(1, 0, 0, 19), UDim2.fromOffset(0, 0), Vector2.new(0, 0))
    row.BackgroundTransparency = 0.03
    local nameLabel = createLabel(row, string.format("%d. Waiting...", index), UDim2.new(0.66, 0, 1, 0), UDim2.fromOffset(10, 0), 13, Color3.fromRGB(246, 248, 250), Enum.Font.GothamBold)
    nameLabel.TextYAlignment = Enum.TextYAlignment.Center
    local valueLabel = createLabel(row, "--", UDim2.new(0.28, 0, 1, 0), UDim2.new(1, -86, 0, 0), 13, CourseConfig.Theme.AccentColor, Enum.Font.GothamBold)
    valueLabel.TextXAlignment = Enum.TextXAlignment.Right
    valueLabel.TextYAlignment = Enum.TextYAlignment.Center
    winLeaderboardRows[index] = {
        nameLabel = nameLabel,
        valueLabel = valueLabel,
    }
end

widgetDock = Instance.new("Frame")
widgetDock.BackgroundTransparency = 1
widgetDock.Size = UDim2.fromOffset(116, 92)
widgetDock.Position = UDim2.new(0, 22, 0.5, -46)
widgetDock.Parent = screenGui

local widgetDockLayout = Instance.new("UIListLayout")
widgetDockLayout.Padding = UDim.new(0, 10)
widgetDockLayout.Parent = widgetDock

leaderboardDockButton = createButton(widgetDock, "Open Boards", UDim2.fromOffset(116, 40), UDim2.fromOffset(0, 0), Color3.fromRGB(36, 48, 60), Color3.fromRGB(245, 247, 250))
leaderboardDockButton.TextSize = 13
statusDockButton = createButton(widgetDock, "Open Status", UDim2.fromOffset(116, 40), UDim2.fromOffset(0, 0), Color3.fromRGB(36, 48, 60), Color3.fromRGB(245, 247, 250))
statusDockButton.TextSize = 13

menuDockButton = createButton(screenGui, "Open Menu", UDim2.fromOffset(124, 42), UDim2.new(1, -146, 0, 22), Color3.fromRGB(36, 48, 60), Color3.fromRGB(245, 247, 250))
menuDockButton.TextSize = 13

lobbyNavBar = createPanel(screenGui, UDim2.fromOffset(690, 60), UDim2.new(0.5, -345, 0, 20), Vector2.new(0, 0))
lobbyNavBar.BackgroundTransparency = 0.02

local lobbyNavPadding = Instance.new("UIPadding")
lobbyNavPadding.PaddingTop = UDim.new(0, 10)
lobbyNavPadding.PaddingBottom = UDim.new(0, 10)
lobbyNavPadding.PaddingLeft = UDim.new(0, 10)
lobbyNavPadding.PaddingRight = UDim.new(0, 10)
lobbyNavPadding.Parent = lobbyNavBar

local lobbyNavLayout = Instance.new("UIListLayout")
lobbyNavLayout.FillDirection = Enum.FillDirection.Horizontal
lobbyNavLayout.Padding = UDim.new(0, 10)
lobbyNavLayout.Parent = lobbyNavBar

navBoardsButton = createButton(lobbyNavBar, "Boards", UDim2.fromOffset(122, 40), UDim2.fromOffset(0, 0), Color3.fromRGB(36, 48, 60), Color3.fromRGB(245, 247, 250))
navBoardsButton.TextSize = 14
navShopButton = createButton(lobbyNavBar, "Boutique", UDim2.fromOffset(122, 40), UDim2.fromOffset(0, 0), CourseConfig.Theme.AccentColor)
navShopButton.TextSize = 14
navStoreButton = createButton(lobbyNavBar, "Store", UDim2.fromOffset(122, 40), UDim2.fromOffset(0, 0), Color3.fromRGB(56, 67, 82), Color3.fromRGB(245, 247, 250))
navStoreButton.TextSize = 14
navProfileButton = createButton(lobbyNavBar, "Profil", UDim2.fromOffset(122, 40), UDim2.fromOffset(0, 0), Color3.fromRGB(74, 96, 122), Color3.fromRGB(245, 247, 250))
navProfileButton.TextSize = 14
navPlayButton = createButton(lobbyNavBar, "Play", UDim2.fromOffset(122, 40), UDim2.fromOffset(0, 0), CourseConfig.Theme.TrimColor)
navPlayButton.TextSize = 14

runningBoardsButton = createButton(screenGui, "Boards", UDim2.fromOffset(118, 42), UDim2.new(1, -140, 0, 22), Color3.fromRGB(36, 48, 60), Color3.fromRGB(245, 247, 250))
runningBoardsButton.TextSize = 13

local countdownLabel = createLabel(screenGui, "3", UDim2.fromOffset(280, 170), UDim2.new(0.5, -140, 0.5, -85), 108, Color3.fromRGB(255, 246, 230), Enum.Font.GothamBlack)
countdownLabel.TextXAlignment = Enum.TextXAlignment.Center
countdownLabel.TextYAlignment = Enum.TextYAlignment.Center
countdownLabel.TextStrokeTransparency = 0.72
countdownLabel.TextStrokeColor3 = CourseConfig.Theme.DeepBackground
countdownLabel.Visible = false

local stageSpotlight = createPanel(screenGui, UDim2.fromOffset(360, 92), UDim2.new(0.5, -180, 0, 28), Vector2.new(0, 0))
stageSpotlight.Visible = false

local stageSpotlightTitle = createLabel(stageSpotlight, "NEW STAGE", UDim2.new(1, -28, 0, 20), UDim2.fromOffset(14, 14), 14, CourseConfig.Theme.AccentColor, Enum.Font.GothamBold)
local stageSpotlightBody = createLabel(stageSpotlight, "Stage 1 - Anchored Steps", UDim2.new(1, -28, 0, 34), UDim2.fromOffset(14, 36), 24, Color3.fromRGB(247, 248, 250), Enum.Font.GothamBlack)
stageSpotlightBody.TextScaled = false

local buildErrorPanel = createPanel(screenGui, UDim2.fromOffset(620, 88), UDim2.new(0.5, -310, 0, 18), Vector2.new(0, 0))
buildErrorPanel.Visible = false

local buildErrorTitle = createLabel(buildErrorPanel, "SERVER BUILD ERROR", UDim2.new(1, -24, 0, 18), UDim2.fromOffset(12, 10), 13, Color3.fromRGB(255, 164, 120), Enum.Font.GothamBold)
local buildErrorBody = createLabel(buildErrorPanel, "", UDim2.new(1, -24, 0, 44), UDim2.fromOffset(12, 30), 15, Color3.fromRGB(247, 248, 250), Enum.Font.GothamMedium)
buildErrorBody.TextWrapped = true
buildErrorBody.TextYAlignment = Enum.TextYAlignment.Top

local function getUiState()
    local needsMenu = player:GetAttribute("NeedsMenu") == true
    local hasStartedRun = player:GetAttribute("HasStartedRun") == true
    local countdownActive = player:GetAttribute("CountdownActive") == true
    local runFinishedAt = player:GetAttribute("RunFinishedAt") or 0
    local currentStage = player:GetAttribute("CurrentStage") or 0

    if finishOverlay and finishOverlay.Visible then
        return UI_STATES.FINISH
    end

    if overlay.Visible or needsMenu then
        return UI_STATES.MENU
    end

    if hasStartedRun and runFinishedAt <= 0 then
        return UI_STATES.RUNNING
    end

    if (not hasStartedRun and currentStage == 0 and not countdownActive) or menuDismissed then
        return UI_STATES.LOBBY
    end

    return UI_STATES.LOBBY
end

local function updateAuxPanelsVisibility()
    local uiState = getUiState()
    local hasModalOpen = shopOverlay.Visible or (boostsOverlay and boostsOverlay.Visible) or (profileOverlay and profileOverlay.Visible)
    local showLobbyPanels = uiState == UI_STATES.LOBBY and not hasModalOpen
    local showRunningBoards = uiState == UI_STATES.RUNNING and not hasModalOpen and runningBoardsRequested

    if uiState ~= UI_STATES.RUNNING then
        runningBoardsRequested = false
        showRunningBoards = false
    end

    leaderboardPanel.Visible = (showLobbyPanels and leaderboardPanelOpen) or showRunningBoards
    statusPanel.Visible = showLobbyPanels and statusPanelOpen
    widgetDock.Visible = showLobbyPanels and ((not leaderboardPanelOpen) or (not statusPanelOpen))
    leaderboardDockButton.Visible = showLobbyPanels and not leaderboardPanelOpen
    statusDockButton.Visible = showLobbyPanels and not statusPanelOpen
    menuDockButton.Visible = showLobbyPanels and menuDismissed
    lobbyNavBar.Visible = showLobbyPanels
    runningBoardsButton.Visible = uiState == UI_STATES.RUNNING and not hasModalOpen and not runningBoardsRequested
end

finishOverlay = Instance.new("Frame")
finishOverlay.Size = UDim2.fromScale(1, 1)
finishOverlay.BackgroundColor3 = CourseConfig.Theme.DeepBackground
finishOverlay.BackgroundTransparency = 0.24
finishOverlay.Visible = false
finishOverlay.Parent = screenGui

createAmbientBlob(finishOverlay, UDim2.fromOffset(640, 640), UDim2.new(0.5, 0, 0.5, 0), CourseConfig.Theme.HighlightGlow, 0.92, 0)

local finishPanel = createPanel(finishOverlay, UDim2.fromOffset(580, 410), UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5))
createLabel(finishPanel, "Summit Clear", UDim2.new(1, -40, 0, 40), UDim2.fromOffset(20, 20), 34, CourseConfig.Theme.TrimColor, Enum.Font.GothamBlack)
local finishBody = createLabel(finishPanel, "Kamu menyelesaikan run. Bonus coin masuk otomatis, dan best time diperbarui jika lebih cepat.", UDim2.new(1, -40, 0, 48), UDim2.fromOffset(20, 64), 17, Color3.fromRGB(208, 216, 224), Enum.Font.GothamMedium)
finishBody.TextWrapped = true
finishBody.TextYAlignment = Enum.TextYAlignment.Top
local closeFinishButton = createButton(finishPanel, "X", UDim2.fromOffset(36, 36), UDim2.new(1, -56, 0, 20), Color3.fromRGB(36, 43, 53), Color3.fromRGB(245, 247, 250))
closeFinishButton.TextSize = 16

local finishBadgeRow = Instance.new("Frame")
finishBadgeRow.BackgroundTransparency = 1
finishBadgeRow.Size = UDim2.new(1, -40, 0, 30)
finishBadgeRow.Position = UDim2.fromOffset(20, 112)
finishBadgeRow.Parent = finishPanel

local finishBadgeLayout = Instance.new("UIListLayout")
finishBadgeLayout.FillDirection = Enum.FillDirection.Horizontal
finishBadgeLayout.Padding = UDim.new(0, 8)
finishBadgeLayout.Parent = finishBadgeRow

local finishPrimaryBadge = createPill(finishBadgeRow, "PUBLISH READY CLEAR", CourseConfig.Theme.TrimColor)
local finishSecondaryBadge = createPill(finishBadgeRow, "+0 COINS", CourseConfig.Theme.AccentColor)

createLabel(finishPanel, "Run Time", UDim2.new(0.4, 0, 0, 18), UDim2.fromOffset(20, 150), 14, Color3.fromRGB(174, 181, 188), Enum.Font.GothamBold)
local finishRunValue = createLabel(finishPanel, "00:00.00", UDim2.new(0.4, 0, 0, 34), UDim2.fromOffset(20, 168), 30, Color3.fromRGB(248, 244, 236), Enum.Font.GothamBlack)
createLabel(finishPanel, "Best Time", UDim2.new(0.4, 0, 0, 18), UDim2.fromOffset(308, 150), 14, Color3.fromRGB(174, 181, 188), Enum.Font.GothamBold)
local finishBestValue = createLabel(finishPanel, "00:00.00", UDim2.new(0.4, 0, 0, 34), UDim2.fromOffset(308, 168), 30, CourseConfig.Theme.AccentColor, Enum.Font.GothamBlack)

local rewardCard = createPanel(finishPanel, UDim2.new(1, -40, 0, 114), UDim2.fromOffset(20, 228), Vector2.new(0, 0))
rewardCard.BackgroundTransparency = 0.02
createLabel(rewardCard, "Reward", UDim2.new(1, -24, 0, 20), UDim2.fromOffset(12, 12), 16, Color3.fromRGB(175, 182, 188), Enum.Font.GothamBold)
local rewardValueLabel = createLabel(rewardCard, "+0 Coins", UDim2.new(1, -24, 0, 34), UDim2.fromOffset(12, 34), 30, Color3.fromRGB(255, 212, 120), Enum.Font.GothamBlack)
local rewardHelpLabel = createLabel(rewardCard, "Replay untuk mengejar waktu yang lebih tajam atau buka boutique untuk membeli trail baru.", UDim2.new(1, -24, 0, 28), UDim2.fromOffset(12, 74), 15, Color3.fromRGB(207, 216, 223), Enum.Font.GothamMedium)
rewardHelpLabel.TextWrapped = true

local finishReplayButton = createButton(finishPanel, "Replay Run", UDim2.fromOffset(174, 48), UDim2.fromOffset(20, 344), CourseConfig.Theme.TrimColor)
local finishShopButton = createButton(finishPanel, "Trail Boutique", UDim2.fromOffset(190, 48), UDim2.fromOffset(206, 344), Color3.fromRGB(36, 43, 53), Color3.fromRGB(245, 247, 250))
local finishContinueButton = createButton(finishPanel, "Continue", UDim2.fromOffset(138, 48), UDim2.new(1, -158, 1, -58), Color3.fromRGB(36, 43, 53), Color3.fromRGB(245, 247, 250))

local menuPanelTargetPosition = menuPanel.Position
local shopPanelTargetPosition = shopPanel.Position
local boostsPanelTargetPosition = boostsPanel.Position
local profilePanelTargetPosition = profilePanel.Position
local finishPanelTargetPosition = finishPanel.Position

local function tweenPanelOpen(overlayFrame, panel, targetTransparency, targetPosition)
    overlayFrame.Visible = true
    overlayFrame.BackgroundTransparency = 1
    panel.Position = targetPosition + UDim2.fromOffset(0, 26)
    TweenService:Create(overlayFrame, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        BackgroundTransparency = targetTransparency,
    }):Play()
    TweenService:Create(panel, TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
        Position = targetPosition,
    }):Play()
end

local function tweenPanelClose(overlayFrame, panel, targetPosition, onComplete)
    if not overlayFrame.Visible then
        if onComplete then
            onComplete()
        end
        return
    end

    TweenService:Create(overlayFrame, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
        BackgroundTransparency = 1,
    }):Play()
    TweenService:Create(panel, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
        Position = targetPosition + UDim2.fromOffset(0, 26),
    }):Play()

    task.delay(0.16, function()
        overlayFrame.Visible = false
        panel.Position = targetPosition
        if onComplete then
            onComplete()
        end
    end)
end

local function updateProfileOverlay()
    local achievementsSerialized = player:GetAttribute("Achievements") or ""
    local unlockedAchievements = {}

    for achievementId in string.gmatch(achievementsSerialized, "[^,]+") do
        unlockedAchievements[achievementId] = true
    end

    profileStatsBody.Text = string.format(
        "Wins %d\nBest Time %s\nTotal Coins %d\nNo Death Clears %d\nTrail Owned %d",
        player:GetAttribute("Wins") or 0,
        (player:GetAttribute("BestTime") or 0) > 0 and formatElapsed(player:GetAttribute("BestTime") or 0) or "--:--.--",
        player:GetAttribute("TotalCoinsEarned") or 0,
        player:GetAttribute("NoDeathClears") or 0,
        player:GetAttribute("OwnedTrailCount") or 1
    )

    local achievementLines = {}
    for _, achievement in ipairs(MetaConfig.Achievements) do
        local unlocked = unlockedAchievements[achievement.id] == true
        table.insert(
            achievementLines,
            string.format("%s %s%s", unlocked and "[UNLOCKED]" or "[LOCKED]", achievement.name, unlocked and "" or " - " .. achievement.description)
        )
    end
    profileAchievementsBody.Text = table.concat(achievementLines, "\n")
end

local function openMenuOverlay()
    tweenPanelOpen(overlay, menuPanel, 0.24, menuPanelTargetPosition)
end

local function closeMenuOverlay(onComplete)
    tweenPanelClose(overlay, menuPanel, menuPanelTargetPosition, onComplete)
end

local function openFinishOverlay()
    tweenPanelOpen(finishOverlay, finishPanel, 0.24, finishPanelTargetPosition)
end

local function closeFinishOverlay(onComplete)
    tweenPanelClose(finishOverlay, finishPanel, finishPanelTargetPosition, onComplete)
end

local function openProfileOverlay()
    requestRemote:InvokeServer("GetAchievements")
    updateProfileOverlay()
    tweenPanelOpen(profileOverlay, profilePanel, 0.32, profilePanelTargetPosition)
end

local function closeProfileOverlay(onComplete)
    tweenPanelClose(profileOverlay, profilePanel, profilePanelTargetPosition, onComplete)
end

local function setMenuToast(text)
    menuToastLabel.Text = text
end

local function refreshShopCards()
    local coins = player:GetAttribute("Coins") or 0
    local equippedTrail = player:GetAttribute("EquippedTrail") or "Classic"
    local owned = getOwnedTrails()

    shopCoinsLabel.Text = string.format("Coins: %d", coins)

    for trailId, card in pairs(trailCards) do
        local trailDefinition = card.definition

        if equippedTrail == trailId then
            card.button.Text = "Equipped"
            card.button.BackgroundColor3 = CourseConfig.Theme.AccentColor
            card.button.TextColor3 = Color3.fromRGB(18, 21, 26)
        elseif owned[trailId] then
            card.button.Text = "Equip"
            card.button.BackgroundColor3 = Color3.fromRGB(36, 43, 53)
            card.button.TextColor3 = Color3.fromRGB(245, 247, 250)
        else
            card.button.Text = string.format("Buy %d", trailDefinition.price)
            if coins >= trailDefinition.price then
                card.button.BackgroundColor3 = CourseConfig.Theme.TrimColor
                card.button.TextColor3 = Color3.fromRGB(18, 21, 26)
            else
                card.button.BackgroundColor3 = Color3.fromRGB(77, 49, 49)
                card.button.TextColor3 = Color3.fromRGB(244, 225, 225)
            end
        end
    end
end

local function createTrailCard(trailDefinition)
    local card = createPanel(shopScroll, UDim2.fromOffset(270, 196), UDim2.fromOffset(0, 0), Vector2.new(0, 0))
    card.BackgroundTransparency = 0.02

    local preview = Instance.new("Frame")
    preview.Size = UDim2.new(1, -24, 0, 46)
    preview.Position = UDim2.fromOffset(12, 12)
    preview.BackgroundColor3 = trailDefinition.colorA
    preview.Parent = card
    createCorner(preview, 14)
    createGradient(preview, trailDefinition.colorA, trailDefinition.colorB, 0)

    createLabel(card, trailDefinition.name, UDim2.new(1, -24, 0, 24), UDim2.fromOffset(12, 68), 20, Color3.fromRGB(247, 248, 250), Enum.Font.GothamBold)
    createLabel(card, string.format("Price %d coins", trailDefinition.price), UDim2.new(1, -24, 0, 18), UDim2.fromOffset(12, 96), 15, Color3.fromRGB(204, 212, 220), Enum.Font.GothamMedium)
    createLabel(card, string.format("Lifetime %.2fs", trailDefinition.lifetime), UDim2.new(1, -24, 0, 18), UDim2.fromOffset(12, 118), 14, trailDefinition.lightColor, Enum.Font.GothamBold)

    local actionButton = createButton(card, "Buy", UDim2.new(1, -24, 0, 42), UDim2.fromOffset(12, 142), CourseConfig.Theme.TrimColor)

    trailCards[trailDefinition.id] = {
        definition = trailDefinition,
        button = actionButton,
    }

    actionButton.MouseButton1Click:Connect(function()
        local owned = getOwnedTrails()
        local equipped = player:GetAttribute("EquippedTrail") or "Classic"
        local action = nil

        if owned[trailDefinition.id] then
            if equipped ~= trailDefinition.id then
                action = "EquipTrail"
            end
        else
            action = "PurchaseTrail"
        end

        if not action then
            return
        end

        local result = requestRemote:InvokeServer(action, {
            trailId = trailDefinition.id,
        })

        if result and result.message then
            setMenuToast(result.message)
        end
        refreshShopCards()
    end)
end

for _, trailDefinition in ipairs(MetaConfig.TrailCatalog) do
    createTrailCard(trailDefinition)
end

shopLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    shopScroll.CanvasSize = UDim2.fromOffset(0, shopLayout.AbsoluteContentSize.Y + 12)
end)

local function updateLeaderboard()
    if os.clock() >= nextGlobalLeaderboardRefreshAt then
        nextGlobalLeaderboardRefreshAt = os.clock() + MetaConfig.GlobalLeaderboardRefreshSeconds
        local result = requestRemote:InvokeServer("GetGlobalLeaderboards")
        if result and result.ok then
            if typeof(result.timeEntries) == "table" then
                globalLeaderboardEntries = result.timeEntries
            end

            if typeof(result.winEntries) == "table" then
                globalWinsLeaderboardEntries = result.winEntries
            end
        end
    end

    for index, row in ipairs(leaderboardRows) do
        local entry = globalLeaderboardEntries[index]
        if entry then
            row.nameLabel.Text = string.format("%d. %s", index, entry.name)
            row.valueLabel.Text = formatElapsed(entry.bestTime or 0)
        else
            row.nameLabel.Text = string.format("%d. Waiting...", index)
            row.valueLabel.Text = "--"
        end
    end

    for index, row in ipairs(winLeaderboardRows) do
        local entry = globalWinsLeaderboardEntries[index]
        if entry then
            row.nameLabel.Text = string.format("%d. %s", index, entry.name)
            row.valueLabel.Text = string.format("%d", entry.wins or 0)
        else
            row.nameLabel.Text = string.format("%d. Waiting...", index)
            row.valueLabel.Text = "--"
        end
    end
end

local function updateDailyRewardStatus()
    local isReady = player:GetAttribute("DailyRewardReady") == true
    local rewardAmount = player:GetAttribute("DailyRewardAmount") or 0
    local streak = player:GetAttribute("DailyRewardStreak") or 1
    local nextClaimAt = player:GetAttribute("DailyRewardNextAt") or 0

    if isReady then
        claimDailyButton.Text = string.format("Claim +%d", rewardAmount)
        claimDailyButton.BackgroundColor3 = CourseConfig.Theme.TrimColor
        claimDailyButton.TextColor3 = Color3.fromRGB(20, 23, 28)
        dailyInfoLabel.Text = string.format("Daily streak day %d ready now.", streak)
    else
        claimDailyButton.Text = "Claimed"
        claimDailyButton.BackgroundColor3 = Color3.fromRGB(54, 60, 70)
        claimDailyButton.TextColor3 = Color3.fromRGB(245, 247, 250)

        local secondsLeft = math.max(0, nextClaimAt - os.time())
        local hoursLeft = math.floor(secondsLeft / 3600)
        local minutesLeft = math.floor((secondsLeft % 3600) / 60)
        dailyInfoLabel.Text = string.format("Next daily in %02dh %02dm | streak %d", hoursLeft, minutesLeft, streak)
    end
end

local function promptGamepassPurchase(gamepassKey)
    local result = requestRemote:InvokeServer("PromptGamepassPurchase", {
        gamepassKey = gamepassKey,
    })

    if result and result.message then
        setMenuToast(result.message)
    end
end

local function promptDevProductPurchase(productKey)
    local result = requestRemote:InvokeServer("PromptDevProductPurchase", {
        productKey = productKey,
    })

    if result and result.message then
        setMenuToast(result.message)
    end
end

local function updateFinishOverlay(forceVisible)
    local runFinishedAt = player:GetAttribute("RunFinishedAt") or 0
    local lastRunDuration = player:GetAttribute("LastRunDuration") or 0
    local lastRunReward = player:GetAttribute("LastRunReward") or 0
    local bestTime = player:GetAttribute("BestTime") or 0
    local isNewBest = bestTime > 0 and math.abs(bestTime - lastRunDuration) <= 0.05

    if runFinishedAt > 0 and runFinishedAt ~= lastShownFinishStamp then
        lastShownFinishStamp = runFinishedAt
        openFinishOverlay()
    elseif forceVisible ~= nil then
        if forceVisible then
            openFinishOverlay()
        else
            closeFinishOverlay()
        end
    end

    finishRunValue.Text = formatElapsed(lastRunDuration)
    finishBestValue.Text = bestTime > 0 and formatElapsed(bestTime) or "--:--.--"
    rewardValueLabel.Text = string.format("+%d Coins", lastRunReward)
    finishPrimaryBadge.Text = isNewBest and "  NEW BEST  " or "  CLEAN CLEAR  "
    finishSecondaryBadge.Text = string.format("  +%d COINS  ", lastRunReward)

    -- Time bonus display
    local timeBonus = player:GetAttribute("LastTimeBonus") or 0
    local timeBonusLabel = player:GetAttribute("LastTimeBonusLabel") or ""
    if timeBonus > 0 and timeBonusLabel ~= "" then
        finishBody.Text = isNewBest
            and string.format("New best time! %s bonus: +%d coin tambahan!", timeBonusLabel, timeBonus)
            or string.format("Run selesai! %s bonus: +%d coin. Replay untuk kejar waktu yang lebih tajam!", timeBonusLabel, timeBonus)
    else
        finishBody.Text = isNewBest
            and "Run terbaik baru tercatat! Kamu punya clear yang lebih tajam untuk dibawa ke leaderboard global."
            or "Run selesai dengan bersih. Replay untuk kejar waktu terbaik atau buka Boutique untuk trail baru!"
    end
    updateAuxPanelsVisibility()
end

local function updateBuildErrorPanel()
    local buildErrorText = Workspace:GetAttribute("StoneBuildError")
    if typeof(buildErrorText) == "string" and buildErrorText ~= "" then
        buildErrorPanel.Visible = true
        buildErrorBody.Text = buildErrorText
        return
    end

    buildErrorPanel.Visible = false
    buildErrorBody.Text = ""
end

local function showStageSpotlight(stageNumber)
    if stageNumber <= 0 or stageNumber == lastStageSpotlightStage then
        return
    end

    lastStageSpotlightStage = stageNumber
    stageSpotlightTitle.Text = stageNumber >= CourseConfig.StageCount and "SUMMIT READY" or "NEW STAGE"
    stageSpotlightBody.Text = string.format("Stage %d - %s", stageNumber, CourseConfig.StageLabels[stageNumber] or "Progress")
    stageSpotlight.Visible = true
    stageSpotlight.BackgroundTransparency = 0.03
    stageSpotlight.Position = UDim2.new(0.5, -180, 0, 28)

    TweenService:Create(stageSpotlight, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        Position = UDim2.new(0.5, -180, 0, 42),
    }):Play()

    task.delay(2.2, function()
        if not stageSpotlight.Parent or (player:GetAttribute("CurrentStage") or 0) ~= stageNumber then
            return
        end

        TweenService:Create(stageSpotlight, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
            BackgroundTransparency = 1,
            Position = UDim2.new(0.5, -180, 0, 18),
        }):Play()
        task.delay(0.22, function()
            if stageSpotlight.Parent then
                stageSpotlight.Visible = false
            end
        end)
    end)
end

local function updateStatus()
    local coins = player:GetAttribute("Coins") or 0
    local wins = player:GetAttribute("Wins") or 0
    local bestTime = player:GetAttribute("BestTime") or 0
    local countdownActive = player:GetAttribute("CountdownActive") == true
    local hasStartedRun = player:GetAttribute("HasStartedRun") == true
    local runStartedAt = player:GetAttribute("RunStartedAt") or 0
    local runFinishedAt = player:GetAttribute("RunFinishedAt") or 0
    local currentStage = player:GetAttribute("CurrentStage") or 0

    statusCoinsLabel.Text = string.format("Coins %d | Best %s | Wins %d", coins, bestTime > 0 and formatElapsed(bestTime) or "--:--.--", wins)

    if player:GetAttribute("NeedsMenu") == true then
        statusValueLabel.Text = "Tekan Play dari menu atau navbar untuk memulai."
    elseif countdownActive then
        statusValueLabel.Text = "Countdown aktif. Bersiap sprint!"
    elseif hasStartedRun and runStartedAt > 0 then
        local elapsed = (runFinishedAt > 0 and runFinishedAt or getServerNow()) - runStartedAt
        statusValueLabel.Text = string.format("Running %s | Stage %d / %d", formatElapsed(math.max(0, elapsed)), currentStage, CourseConfig.StageCount)
    elseif runFinishedAt > 0 then
        statusValueLabel.Text = "Run selesai! Replay untuk kejar waktu terbaik."
    else
        statusValueLabel.Text = "Buka Boutique untuk trail, lalu replay course."
    end

    if player:GetAttribute("NeedsMenu") ~= true then
        showStageSpotlight(currentStage)
    end

    if player:GetAttribute("HasGamepass_DoubleCoins") == true then
        doubleCoinsButton.Text = "Double Coins Owned"
    else
        doubleCoinsButton.Text = "Double Coins"
    end

    if player:GetAttribute("HasGamepass_VIP") == true then
        vipButton.Text = "VIP Owned"
    else
        vipButton.Text = "VIP Lounge"
    end
end

local function updateMenuVisibility()
    local needsMenu = player:GetAttribute("NeedsMenu") == true
    local hasStartedRun = player:GetAttribute("HasStartedRun") == true
    local currentStage = player:GetAttribute("CurrentStage") or 0
    local countdownActive = player:GetAttribute("CountdownActive") == true
    local runFinishedAt = player:GetAttribute("RunFinishedAt") or 0
    local shouldShowMenu = needsMenu or (not hasStartedRun and not countdownActive and currentStage == 0 and runFinishedAt <= 0)

    if needsMenu then
        menuDismissed = false
    end

    if shouldShowMenu and not menuDismissed then
        openMenuOverlay()
        updateAuxPanelsVisibility()
    else
        closeMenuOverlay(function()
            updateAuxPanelsVisibility()
        end)
    end
end

local function updateCountdown()
    local countdownEndsAt = player:GetAttribute("CountdownEndsAt") or 0
    local remaining = countdownEndsAt - getServerNow()

    if remaining > 0 then
        countdownLabel.Visible = true
        local rounded = math.ceil(remaining)
        countdownLabel.Text = rounded > 0 and tostring(rounded) or "GO"
    else
        countdownLabel.Visible = false
    end
end

local function openShop()
    tweenPanelOpen(shopOverlay, shopPanel, 0.3, shopPanelTargetPosition)
    local result = requestRemote:InvokeServer("GetShopState")
    if result and result.message then
        setMenuToast(result.message)
    end
    refreshShopCards()
    updateAuxPanelsVisibility()
end

local function closeShop()
    tweenPanelClose(shopOverlay, shopPanel, shopPanelTargetPosition, function()
        updateAuxPanelsVisibility()
    end)
end

local function openBoosts()
    tweenPanelOpen(boostsOverlay, boostsPanel, 0.34, boostsPanelTargetPosition)
    updateAuxPanelsVisibility()
end

local function closeBoosts()
    tweenPanelClose(boostsOverlay, boostsPanel, boostsPanelTargetPosition, function()
        updateAuxPanelsVisibility()
    end)
end

playButton.MouseButton1Click:Connect(function()
    local result = requestRemote:InvokeServer("StartRun")
    if result and result.message then
        setMenuToast(result.message)
    end
end)

doubleCoinsButton.MouseButton1Click:Connect(function()
    promptGamepassPurchase("DoubleCoins")
end)

vipButton.MouseButton1Click:Connect(function()
    promptGamepassPurchase("VIP")
end)

coinPackButton.MouseButton1Click:Connect(function()
    promptDevProductPurchase("CoinPackSmall")
end)

largePackButton.MouseButton1Click:Connect(function()
    promptDevProductPurchase("CoinPackLarge")
end)

skipStageButton.MouseButton1Click:Connect(function()
    promptDevProductPurchase("SkipStage")
end)

claimDailyButton.MouseButton1Click:Connect(function()
    local result = requestRemote:InvokeServer("ClaimDailyReward")
    if result and result.message then
        setMenuToast(result.message)
    end
    updateDailyRewardStatus()
end)

closeLeaderboardButton.MouseButton1Click:Connect(function()
    if getUiState() == UI_STATES.RUNNING then
        runningBoardsRequested = false
    end
    leaderboardPanelOpen = false
    updateAuxPanelsVisibility()
end)

closeStatusButton.MouseButton1Click:Connect(function()
    statusPanelOpen = false
    updateAuxPanelsVisibility()
end)

closeMenuButton.MouseButton1Click:Connect(function()
    menuDismissed = true
    closeMenuOverlay(function()
        updateAuxPanelsVisibility()
    end)
end)

closeProfileButton.MouseButton1Click:Connect(function()
    closeProfileOverlay(function()
        updateAuxPanelsVisibility()
    end)
end)

leaderboardDockButton.MouseButton1Click:Connect(function()
    leaderboardPanelOpen = true
    updateAuxPanelsVisibility()
end)

statusDockButton.MouseButton1Click:Connect(function()
    statusPanelOpen = true
    updateAuxPanelsVisibility()
end)

menuDockButton.MouseButton1Click:Connect(function()
    menuDismissed = false
    openMenuOverlay()
    updateAuxPanelsVisibility()
end)

runningBoardsButton.MouseButton1Click:Connect(function()
    runningBoardsRequested = true
    leaderboardPanelOpen = true
    updateAuxPanelsVisibility()
end)

navBoardsButton.MouseButton1Click:Connect(function()
    leaderboardPanelOpen = true
    statusPanelOpen = true
    updateAuxPanelsVisibility()
end)

navShopButton.MouseButton1Click:Connect(openShop)
navStoreButton.MouseButton1Click:Connect(openBoosts)
navProfileButton.MouseButton1Click:Connect(function()
    openProfileOverlay()
    updateAuxPanelsVisibility()
end)
navPlayButton.MouseButton1Click:Connect(function()
    local result = requestRemote:InvokeServer("StartRun")
    if result and result.message then
        setMenuToast(result.message)
    end
end)

openShopButton.MouseButton1Click:Connect(openShop)
closeShopButton.MouseButton1Click:Connect(closeShop)
openShopQuickButton.MouseButton1Click:Connect(openShop)
closeBoostsButton.MouseButton1Click:Connect(closeBoosts)

finishReplayButton.MouseButton1Click:Connect(function()
    local result = requestRemote:InvokeServer("ReplayRun")
    if result and result.message then
        setMenuToast(result.message)
    end
    closeFinishOverlay(function()
        updateAuxPanelsVisibility()
    end)
end)

finishShopButton.MouseButton1Click:Connect(function()
    closeFinishOverlay(function()
        updateAuxPanelsVisibility()
        openShop()
    end)
end)

finishContinueButton.MouseButton1Click:Connect(function()
    closeFinishOverlay(function()
        updateAuxPanelsVisibility()
    end)
end)

closeFinishButton.MouseButton1Click:Connect(function()
    closeFinishOverlay(function()
        updateAuxPanelsVisibility()
    end)
end)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed or input.KeyCode ~= Enum.KeyCode.Escape then
        return
    end

    if boostsOverlay.Visible then
        closeBoosts()
        return
    end

    if profileOverlay.Visible then
        closeProfileOverlay(function()
            updateAuxPanelsVisibility()
        end)
        return
    end

    if shopOverlay.Visible then
        closeShop()
        return
    end

    if finishOverlay.Visible then
        closeFinishOverlay(function()
            updateAuxPanelsVisibility()
        end)
        return
    end

    if overlay.Visible then
        menuDismissed = true
        closeMenuOverlay(function()
            updateAuxPanelsVisibility()
        end)
    end
end)

player:GetAttributeChangedSignal("NeedsMenu"):Connect(updateMenuVisibility)
player:GetAttributeChangedSignal("Coins"):Connect(function()
    refreshShopCards()
    updateStatus()
end)
player:GetAttributeChangedSignal("Wins"):Connect(updateStatus)
player:GetAttributeChangedSignal("BestTime"):Connect(function()
    refreshShopCards()
    updateStatus()
    updateFinishOverlay()
end)
player:GetAttributeChangedSignal("HasGamepass_DoubleCoins"):Connect(updateStatus)
player:GetAttributeChangedSignal("HasGamepass_VIP"):Connect(updateStatus)
player:GetAttributeChangedSignal("Achievements"):Connect(updateProfileOverlay)
player:GetAttributeChangedSignal("TotalCoinsEarned"):Connect(updateProfileOverlay)
player:GetAttributeChangedSignal("NoDeathClears"):Connect(updateProfileOverlay)
player:GetAttributeChangedSignal("OwnedTrailCount"):Connect(updateProfileOverlay)
player:GetAttributeChangedSignal("OwnedTrails"):Connect(refreshShopCards)
player:GetAttributeChangedSignal("EquippedTrail"):Connect(refreshShopCards)
player:GetAttributeChangedSignal("DailyRewardReady"):Connect(updateDailyRewardStatus)
player:GetAttributeChangedSignal("DailyRewardAmount"):Connect(updateDailyRewardStatus)
player:GetAttributeChangedSignal("DailyRewardStreak"):Connect(updateDailyRewardStatus)
player:GetAttributeChangedSignal("DailyRewardNextAt"):Connect(updateDailyRewardStatus)
player:GetAttributeChangedSignal("CountdownEndsAt"):Connect(updateCountdown)
player:GetAttributeChangedSignal("CountdownActive"):Connect(updateStatus)
player:GetAttributeChangedSignal("RunStartedAt"):Connect(updateStatus)
player:GetAttributeChangedSignal("RunFinishedAt"):Connect(function()
    updateStatus()
    updateFinishOverlay()
end)
player:GetAttributeChangedSignal("CurrentStage"):Connect(updateStatus)
player:GetAttributeChangedSignal("LastRunDuration"):Connect(updateFinishOverlay)
player:GetAttributeChangedSignal("LastRunReward"):Connect(updateFinishOverlay)

Workspace:GetAttributeChangedSignal("StoneBuildError"):Connect(updateBuildErrorPanel)

RunService.RenderStepped:Connect(updateMenuCamera)

Players.PlayerAdded:Connect(updateLeaderboard)
Players.PlayerRemoving:Connect(updateLeaderboard)

task.spawn(function()
    while screenGui.Parent do
        updateCountdown()
        updateStatus()
        updateLeaderboard()
        task.wait(0.15)
    end
end)

updateMenuVisibility()
refreshShopCards()
updateLeaderboard()
updateStatus()
updateDailyRewardStatus()
updateFinishOverlay(false)
updateBuildErrorPanel()
updateAuxPanelsVisibility()
setMenuToast("Tekan Play untuk mulai, atau buka Boutique untuk lihat trail.")