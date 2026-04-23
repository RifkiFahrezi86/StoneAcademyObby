local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DataStoreService = game:GetService("DataStoreService")
local MarketplaceService = game:GetService("MarketplaceService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local Debris = game:GetService("Debris")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CourseConfig = require(Shared:WaitForChild("CourseConfig"))
local MetaConfig = require(Shared:WaitForChild("MetaConfig"))

local COURSE_NAME = "StoneAcademyCourse"
local PROFILE_STORE_NAME = "StoneAcademyProfilesV2"
local GLOBAL_BEST_TIME_STORE_NAME = "StoneAcademyGlobalBestTimesV1"
local GLOBAL_WINS_STORE_NAME = "StoneAcademyGlobalWinsV1"
local RESPAWN_OFFSET = Vector3.new(0, 5, 0)

local courseModel = Workspace:WaitForChild(COURSE_NAME)

local runtimeFolder = ReplicatedStorage:FindFirstChild("StoneAcademyRuntime")
if not runtimeFolder then
    runtimeFolder = Instance.new("Folder")
    runtimeFolder.Name = "StoneAcademyRuntime"
    runtimeFolder.Parent = ReplicatedStorage
end

local requestRemote = runtimeFolder:FindFirstChild("Request")
if not requestRemote then
    requestRemote = Instance.new("RemoteFunction")
    requestRemote.Name = "Request"
    requestRemote.Parent = runtimeFolder
end

local trailById = {}
for _, trailDefinition in ipairs(MetaConfig.TrailCatalog) do
    trailById[trailDefinition.id] = trailDefinition
end

local gamepassByKey = {}
local gamepassById = {}
for _, gamepassDefinition in ipairs(MetaConfig.Monetization.gamepasses) do
    gamepassByKey[gamepassDefinition.key] = gamepassDefinition
    if gamepassDefinition.id > 0 then
        gamepassById[gamepassDefinition.id] = gamepassDefinition
    end
end

local devProductByKey = {}
local devProductById = {}
for _, devProductDefinition in ipairs(MetaConfig.Monetization.devProducts) do
    devProductByKey[devProductDefinition.key] = devProductDefinition
    if devProductDefinition.id > 0 then
        devProductById[devProductDefinition.id] = devProductDefinition
    end
end

local profileStore = DataStoreService:GetDataStore(PROFILE_STORE_NAME)
local globalBestTimeStore = DataStoreService:GetOrderedDataStore(GLOBAL_BEST_TIME_STORE_NAME)
local globalWinsStore = DataStoreService:GetOrderedDataStore(GLOBAL_WINS_STORE_NAME)
local playerProfiles = {}
local playerEntitlements = {}
local coinTouchLocks = {}
local vipPadTouchLocks = {}
local globalLeaderboardCache = {
    updatedAt = 0,
    entries = {},
}
local globalWinsLeaderboardCache = {
    updatedAt = 0,
    entries = {},
}
local userNameCache = {}
local syncProfileAttributes

local COIN_COLLECT_SOUND_ID = "rbxassetid://9114379873"

local function getDefaultProfile()
    return {
        coins = 0,
        wins = 0,
        bestTime = 0,
        lastDailyClaimDay = -1,
        dailyRewardStreak = 0,
        equippedTrail = "Classic",
        ownedTrails = {
            Classic = true,
        },
        totalCoinsEarned = 0,
        achievements = {},
        noDeathClears = 0,
    }
end

local function listToOwnedSet(ownedTrails)
    local ownedSet = {
        Classic = true,
    }

    if typeof(ownedTrails) == "table" then
        for key, value in pairs(ownedTrails) do
            if typeof(key) == "number" then
                if trailById[value] then
                    ownedSet[value] = true
                end
            elseif value == true and trailById[key] then
                ownedSet[key] = true
            end
        end
    end

    return ownedSet
end

local function getOwnedTrailList(ownedSet)
    local ownedTrails = {}

    for trailId, isOwned in pairs(ownedSet) do
        if isOwned then
            table.insert(ownedTrails, trailId)
        end
    end

    table.sort(ownedTrails)
    return ownedTrails
end

local function serializeOwnedTrails(ownedSet)
    return table.concat(getOwnedTrailList(ownedSet), ",")
end

local function serializeOwnedGamepasses(ownedSet)
    local ownedGamepasses = {}

    for gamepassKey, isOwned in pairs(ownedSet) do
        if isOwned then
            table.insert(ownedGamepasses, gamepassKey)
        end
    end

    table.sort(ownedGamepasses)
    return table.concat(ownedGamepasses, ",")
end

local function hydrateProfile(savedProfile)
    local defaultProfile = getDefaultProfile()
    local mergedProfile = {
        coins = defaultProfile.coins,
        wins = defaultProfile.wins,
        bestTime = defaultProfile.bestTime,
        lastDailyClaimDay = defaultProfile.lastDailyClaimDay,
        dailyRewardStreak = defaultProfile.dailyRewardStreak,
        equippedTrail = defaultProfile.equippedTrail,
        ownedTrails = defaultProfile.ownedTrails,
        totalCoinsEarned = defaultProfile.totalCoinsEarned,
        achievements = defaultProfile.achievements,
        noDeathClears = defaultProfile.noDeathClears,
    }

    if typeof(savedProfile) ~= "table" then
        return mergedProfile
    end

    if typeof(savedProfile.coins) == "number" then
        mergedProfile.coins = math.max(0, math.floor(savedProfile.coins))
    end

    if typeof(savedProfile.wins) == "number" then
        mergedProfile.wins = math.max(0, math.floor(savedProfile.wins))
    end

    if typeof(savedProfile.bestTime) == "number" then
        mergedProfile.bestTime = math.max(0, savedProfile.bestTime)
    end

    if typeof(savedProfile.lastDailyClaimDay) == "number" then
        mergedProfile.lastDailyClaimDay = math.floor(savedProfile.lastDailyClaimDay)
    end

    if typeof(savedProfile.dailyRewardStreak) == "number" then
        mergedProfile.dailyRewardStreak = math.max(0, math.floor(savedProfile.dailyRewardStreak))
    end

    mergedProfile.ownedTrails = listToOwnedSet(savedProfile.ownedTrails)

    if typeof(savedProfile.equippedTrail) == "string" and mergedProfile.ownedTrails[savedProfile.equippedTrail] then
        mergedProfile.equippedTrail = savedProfile.equippedTrail
    end

    if typeof(savedProfile.totalCoinsEarned) == "number" then
        mergedProfile.totalCoinsEarned = math.max(0, math.floor(savedProfile.totalCoinsEarned))
    end

    if typeof(savedProfile.achievements) == "table" then
        mergedProfile.achievements = savedProfile.achievements
    end

    if typeof(savedProfile.noDeathClears) == "number" then
        mergedProfile.noDeathClears = math.max(0, math.floor(savedProfile.noDeathClears))
    end

    return mergedProfile
end

local function getProfileSaveData(profile)
    return {
        coins = profile.coins,
        wins = profile.wins,
        bestTime = profile.bestTime,
        lastDailyClaimDay = profile.lastDailyClaimDay,
        dailyRewardStreak = profile.dailyRewardStreak,
        equippedTrail = profile.equippedTrail,
        ownedTrails = getOwnedTrailList(profile.ownedTrails),
        totalCoinsEarned = profile.totalCoinsEarned,
        achievements = profile.achievements,
        noDeathClears = profile.noDeathClears,
    }
end

local function getProfileKey(player)
    return string.format("player_%d", player.UserId)
end

local function getUserDisplayName(userId)
    if userNameCache[userId] then
        return userNameCache[userId]
    end

    local resolvedName = tostring(userId)
    pcall(function()
        resolvedName = Players:GetNameFromUserIdAsync(userId)
    end)

    userNameCache[userId] = resolvedName
    return resolvedName
end

local function getEntitlements(player)
    local entitlements = playerEntitlements[player]
    if not entitlements then
        entitlements = {
            gamepasses = {},
        }
        playerEntitlements[player] = entitlements
    end

    return entitlements
end

local function syncEntitlementAttributes(player)
    local entitlements = getEntitlements(player)
    player:SetAttribute("OwnedGamepasses", serializeOwnedGamepasses(entitlements.gamepasses))

    for gamepassKey in pairs(gamepassByKey) do
        player:SetAttribute("HasGamepass_" .. gamepassKey, entitlements.gamepasses[gamepassKey] == true)
    end
end

local function ownsGamepass(player, gamepassKey)
    return getEntitlements(player).gamepasses[gamepassKey] == true
end

local function refreshGamepassOwnership(player)
    local entitlements = getEntitlements(player)

    for gamepassKey, gamepassDefinition in pairs(gamepassByKey) do
        local hasPass = false

        if gamepassDefinition.id > 0 then
            pcall(function()
                hasPass = MarketplaceService:UserOwnsGamePassAsync(player.UserId, gamepassDefinition.id)
            end)
        end

        entitlements.gamepasses[gamepassKey] = hasPass
    end

    syncEntitlementAttributes(player)

    local profile = playerProfiles[player]
    if profile and ownsGamepass(player, "VIP") then
        profile.ownedTrails.RoyalNova = true
        syncProfileAttributes(player)
    end
end

local function getCoinMultiplier(player)
    if ownsGamepass(player, "DoubleCoins") then
        return 2
    end

    return 1
end

local function refreshGlobalLeaderboard(forceRefresh)
    local cacheAge = os.clock() - globalLeaderboardCache.updatedAt
    if not forceRefresh and cacheAge < MetaConfig.GlobalLeaderboardRefreshSeconds then
        return globalLeaderboardCache.entries
    end

    local refreshedEntries = {}
    local success = pcall(function()
        local page = globalBestTimeStore:GetSortedAsync(true, MetaConfig.GlobalLeaderboardPageSize)
        local rows = page:GetCurrentPage()

        for _, row in ipairs(rows) do
            local userId = tonumber(row.key)
            if userId then
                table.insert(refreshedEntries, {
                    userId = userId,
                    name = getUserDisplayName(userId),
                    bestTime = row.value / 1000,
                })
            end
        end
    end)

    if success then
        globalLeaderboardCache.entries = refreshedEntries
        globalLeaderboardCache.updatedAt = os.clock()
    end

    return globalLeaderboardCache.entries
end

local function refreshGlobalWinsLeaderboard(forceRefresh)
    local cacheAge = os.clock() - globalWinsLeaderboardCache.updatedAt
    if not forceRefresh and cacheAge < MetaConfig.GlobalLeaderboardRefreshSeconds then
        return globalWinsLeaderboardCache.entries
    end

    local refreshedEntries = {}
    local success = pcall(function()
        local page = globalWinsStore:GetSortedAsync(false, MetaConfig.GlobalLeaderboardPageSize)
        local rows = page:GetCurrentPage()

        for _, row in ipairs(rows) do
            local userId = tonumber(row.key)
            if userId then
                table.insert(refreshedEntries, {
                    userId = userId,
                    name = getUserDisplayName(userId),
                    wins = row.value,
                })
            end
        end
    end)

    if success then
        globalWinsLeaderboardCache.entries = refreshedEntries
        globalWinsLeaderboardCache.updatedAt = os.clock()
    end

    return globalWinsLeaderboardCache.entries
end

local function getCurrentDayIndex()
    return math.floor(os.time() / 86400)
end

local function getDailyRewardState(profile)
    local currentDayIndex = getCurrentDayIndex()
    local isReady = profile.lastDailyClaimDay < currentDayIndex
    local projectedStreak = 1

    if profile.lastDailyClaimDay == currentDayIndex - 1 then
        projectedStreak = math.min(profile.dailyRewardStreak + 1, #MetaConfig.DailyRewards)
    elseif profile.lastDailyClaimDay == currentDayIndex then
        projectedStreak = math.max(1, math.min(profile.dailyRewardStreak, #MetaConfig.DailyRewards))
    end

    local rewardAmount = MetaConfig.DailyRewards[projectedStreak] or MetaConfig.DailyRewards[#MetaConfig.DailyRewards]
    local nextClaimAt = (currentDayIndex + 1) * 86400

    return {
        ready = isReady,
        streak = projectedStreak,
        rewardAmount = rewardAmount,
        nextClaimAt = nextClaimAt,
    }
end

local function ensureLeaderstats(player)
    local leaderstats = player:FindFirstChild("leaderstats")
    if not leaderstats then
        leaderstats = Instance.new("Folder")
        leaderstats.Name = "leaderstats"
        leaderstats.Parent = player
    end

    local coinsValue = leaderstats:FindFirstChild("Coins")
    if not coinsValue then
        coinsValue = Instance.new("IntValue")
        coinsValue.Name = "Coins"
        coinsValue.Parent = leaderstats
    end

    local winsValue = leaderstats:FindFirstChild("Wins")
    if not winsValue then
        winsValue = Instance.new("IntValue")
        winsValue.Name = "Wins"
        winsValue.Parent = leaderstats
    end

    local bestTimeValue = leaderstats:FindFirstChild("BestTime")
    if not bestTimeValue then
        bestTimeValue = Instance.new("NumberValue")
        bestTimeValue.Name = "BestTime"
        bestTimeValue.Parent = leaderstats
    end

    return leaderstats, coinsValue, winsValue, bestTimeValue
end

local function updateStageDisplay(player, stageNumber)
    local leaderstats = player:FindFirstChild("leaderstats")
    if not leaderstats then
        return
    end

    local stageValue = leaderstats:FindFirstChild("Stage")
    if stageValue then
        stageValue.Value = stageNumber
    end
end

syncProfileAttributes = function(player)
    local profile = playerProfiles[player]
    if not profile then
        return
    end

    local dailyRewardState = getDailyRewardState(profile)

    local _, coinsValue, winsValue, bestTimeValue = ensureLeaderstats(player)

    coinsValue.Value = profile.coins
    winsValue.Value = profile.wins
    bestTimeValue.Value = profile.bestTime

    player:SetAttribute("Coins", profile.coins)
    player:SetAttribute("Wins", profile.wins)
    player:SetAttribute("BestTime", profile.bestTime)
    player:SetAttribute("OwnedTrails", serializeOwnedTrails(profile.ownedTrails))
    player:SetAttribute("EquippedTrail", profile.equippedTrail)
    player:SetAttribute("DailyRewardReady", dailyRewardState.ready)
    player:SetAttribute("DailyRewardAmount", dailyRewardState.rewardAmount)
    player:SetAttribute("DailyRewardStreak", dailyRewardState.streak)
    player:SetAttribute("DailyRewardNextAt", dailyRewardState.nextClaimAt)
    player:SetAttribute("TotalCoinsEarned", profile.totalCoinsEarned)
    player:SetAttribute("NoDeathClears", profile.noDeathClears)

    -- Serialize achievements
    local achievedList = {}
    for achievementId, _ in pairs(profile.achievements) do
        table.insert(achievedList, achievementId)
    end
    table.sort(achievedList)
    player:SetAttribute("Achievements", table.concat(achievedList, ","))

    -- Count owned trails for achievement check
    local ownedCount = 0
    for _ in pairs(profile.ownedTrails) do
        ownedCount += 1
    end
    player:SetAttribute("OwnedTrailCount", ownedCount)
end

local function saveProfile(player)
    local profile = playerProfiles[player]
    if not profile then
        return true
    end

    local success = pcall(function()
        profileStore:SetAsync(getProfileKey(player), getProfileSaveData(profile))
    end)

    return success
end

local function loadProfile(player)
    local savedProfile = nil

    pcall(function()
        savedProfile = profileStore:GetAsync(getProfileKey(player))
    end)

    playerProfiles[player] = hydrateProfile(savedProfile)
    syncProfileAttributes(player)
end

local function clearTrailVisual(character)
    local trailFolder = character:FindFirstChild("StoneTrailVisual")
    if trailFolder then
        trailFolder:Destroy()
    end

    local rootPart = character:FindFirstChild("HumanoidRootPart")
    if rootPart then
        local topAttachment = rootPart:FindFirstChild("StoneTrailTop")
        if topAttachment then
            topAttachment:Destroy()
        end

        local bottomAttachment = rootPart:FindFirstChild("StoneTrailBottom")
        if bottomAttachment then
            bottomAttachment:Destroy()
        end

        local trailLight = rootPart:FindFirstChild("StoneTrailLight")
        if trailLight then
            trailLight:Destroy()
        end
    end
end

local function applyTrailVisual(player, character)
    local profile = playerProfiles[player]
    if not profile then
        return
    end

    local trailDefinition = trailById[profile.equippedTrail] or trailById.Classic
    local rootPart = character:FindFirstChild("HumanoidRootPart") or character:WaitForChild("HumanoidRootPart", 10)
    if not rootPart or not trailDefinition then
        return
    end

    clearTrailVisual(character)

    local trailFolder = Instance.new("Folder")
    trailFolder.Name = "StoneTrailVisual"
    trailFolder.Parent = character

    local attachment0 = Instance.new("Attachment")
    attachment0.Name = "StoneTrailTop"
    attachment0.Position = Vector3.new(0, 1.55, 0.35)
    attachment0.Parent = rootPart

    local attachment1 = Instance.new("Attachment")
    attachment1.Name = "StoneTrailBottom"
    attachment1.Position = Vector3.new(0, 0.3, -0.65)
    attachment1.Parent = rootPart

    local trail = Instance.new("Trail")
    trail.Name = "EquippedTrail"
    trail.Attachment0 = attachment0
    trail.Attachment1 = attachment1
    trail.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, trailDefinition.colorA),
        ColorSequenceKeypoint.new(1, trailDefinition.colorB),
    })
    trail.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.1),
        NumberSequenceKeypoint.new(1, 1),
    })
    trail.WidthScale = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.95),
        NumberSequenceKeypoint.new(1, 0),
    })
    trail.FaceCamera = true
    trail.Lifetime = trailDefinition.lifetime
    trail.MinLength = trailDefinition.minLength
    trail.LightEmission = 0.82
    trail.Parent = trailFolder

    local trailLight = Instance.new("PointLight")
    trailLight.Name = "StoneTrailLight"
    trailLight.Color = trailDefinition.lightColor
    trailLight.Brightness = 0.9
    trailLight.Range = 10
    trailLight.Parent = rootPart
end

local function setCharacterLock(character, isLocked)
    local humanoid = character:FindFirstChildOfClass("Humanoid") or character:WaitForChild("Humanoid", 10)
    local rootPart = character:FindFirstChild("HumanoidRootPart") or character:WaitForChild("HumanoidRootPart", 10)
    if not humanoid or not rootPart then
        return
    end

    if humanoid:GetAttribute("StoredWalkSpeed") == nil then
        humanoid:SetAttribute("StoredWalkSpeed", humanoid.WalkSpeed)
    end

    if humanoid.UseJumpPower then
        if humanoid:GetAttribute("StoredJumpPower") == nil then
            humanoid:SetAttribute("StoredJumpPower", humanoid.JumpPower)
        end
    elseif humanoid:GetAttribute("StoredJumpHeight") == nil then
        humanoid:SetAttribute("StoredJumpHeight", humanoid.JumpHeight)
    end

    if isLocked then
        humanoid.WalkSpeed = 0
        if humanoid.UseJumpPower then
            humanoid.JumpPower = 0
        else
            humanoid.JumpHeight = 0
        end
        humanoid.AutoRotate = false
        rootPart.Anchored = true
        return
    end

    humanoid.WalkSpeed = humanoid:GetAttribute("StoredWalkSpeed") or 16
    if humanoid.UseJumpPower then
        humanoid.JumpPower = humanoid:GetAttribute("StoredJumpPower") or 50
    else
        humanoid.JumpHeight = humanoid:GetAttribute("StoredJumpHeight") or 7.2
    end
    humanoid.AutoRotate = true
    rootPart.Anchored = false
end

local function getCheckpointPart(stageNumber)
    if stageNumber <= 0 then
        return courseModel:FindFirstChild("SpawnPad")
    end

    if stageNumber >= CourseConfig.StageCount then
        return courseModel:FindFirstChild("FinishPad")
    end

    return courseModel:FindFirstChild("Checkpoint_" .. stageNumber)
end

local function teleportPlayerToStage(player, stageNumber)
    local checkpointPart = getCheckpointPart(stageNumber)
    local character = player.Character
    if not checkpointPart or not character then
        return
    end

    character:PivotTo(CFrame.new(checkpointPart.Position + RESPAWN_OFFSET))
end

local function resetRunState(player)
    player:SetAttribute("CurrentStage", 0)
    player:SetAttribute("StageName", CourseConfig.StageLabels[0])
    player:SetAttribute("FinishedAt", nil)
    player:SetAttribute("HasStartedRun", false)
    player:SetAttribute("RunStartedAt", 0)
    player:SetAttribute("RunFinishedAt", 0)
    player:SetAttribute("LastRunDuration", 0)
    player:SetAttribute("LastRunReward", 0)
    player:SetAttribute("CountdownEndsAt", 0)
    player:SetAttribute("CountdownActive", false)
    updateStageDisplay(player, 0)
end

local function awardCoins(player, amount, applyMultiplier)
    local profile = playerProfiles[player]
    if not profile then
        return
    end

    local rewardAmount = amount
    if applyMultiplier ~= false then
        rewardAmount *= getCoinMultiplier(player)
    end

    local finalAmount = math.max(0, math.floor(rewardAmount))
    profile.coins += finalAmount
    profile.totalCoinsEarned += finalAmount
    syncProfileAttributes(player)
end

local function updateGlobalBestTime(player, duration)
    if duration <= 0 then
        return
    end

    task.spawn(function()
        pcall(function()
            globalBestTimeStore:SetAsync(tostring(player.UserId), math.floor(duration * 1000))
        end)
        refreshGlobalLeaderboard(true)
    end)
end

local function updateGlobalWins(player, wins)
    if wins <= 0 then
        return
    end

    task.spawn(function()
        pcall(function()
            globalWinsStore:SetAsync(tostring(player.UserId), wins)
        end)
        refreshGlobalWinsLeaderboard(true)
    end)
end

local function claimDailyReward(player)
    local profile = playerProfiles[player]
    if not profile then
        return {
            ok = false,
            message = "Profile belum siap.",
        }
    end

    local dailyRewardState = getDailyRewardState(profile)
    if not dailyRewardState.ready then
        return {
            ok = false,
            message = "Daily reward belum siap. Coba lagi besok.",
        }
    end

    local currentDayIndex = getCurrentDayIndex()
    if profile.lastDailyClaimDay == currentDayIndex - 1 then
        profile.dailyRewardStreak = math.min(profile.dailyRewardStreak + 1, #MetaConfig.DailyRewards)
    else
        profile.dailyRewardStreak = 1
    end

    profile.lastDailyClaimDay = currentDayIndex

    local rewardAmount = MetaConfig.DailyRewards[profile.dailyRewardStreak] or MetaConfig.DailyRewards[#MetaConfig.DailyRewards]
    awardCoins(player, rewardAmount, false)
    syncProfileAttributes(player)
    task.spawn(saveProfile, player)

    return {
        ok = true,
        message = string.format("Daily reward claimed: +%d coins.", rewardAmount),
        rewardAmount = rewardAmount,
    }
end

local function beginCountdown(player, shouldResetRun)
    if player:GetAttribute("CountdownActive") then
        return {
            ok = false,
            message = "Countdown sedang berjalan.",
        }
    end

    if shouldResetRun then
        resetRunState(player)
    end

    local character = player.Character
    if not character then
        return {
            ok = false,
            message = "Karakter belum siap.",
        }
    end

    player:SetAttribute("NeedsMenu", false)
    player:SetAttribute("CountdownActive", true)
    player:SetAttribute("CountdownEndsAt", Workspace:GetServerTimeNow() + MetaConfig.CountdownSeconds)

    teleportPlayerToStage(player, 0)
    setCharacterLock(character, true)

    task.delay(MetaConfig.CountdownSeconds + 0.05, function()
        if not player.Parent then
            return
        end

        player:SetAttribute("CountdownActive", false)
        player:SetAttribute("CountdownEndsAt", 0)
        player:SetAttribute("HasStartedRun", true)
        player:SetAttribute("RunStartedAt", Workspace:GetServerTimeNow())
        player:SetAttribute("RunFinishedAt", 0)
        player:SetAttribute("DeathsAtRunStart", player:GetAttribute("Deaths") or 0)

        local currentCharacter = player.Character
        if currentCharacter then
            setCharacterLock(currentCharacter, false)
        end
    end)

    return {
        ok = true,
    }
end

local function purchaseTrail(player, trailId)
    local profile = playerProfiles[player]
    local trailDefinition = trailById[trailId]
    if not profile or not trailDefinition then
        return {
            ok = false,
            message = "Trail tidak ditemukan.",
        }
    end

    if profile.ownedTrails[trailId] then
        return {
            ok = true,
            message = "Trail sudah dimiliki.",
        }
    end

    if profile.coins < trailDefinition.price then
        return {
            ok = false,
            message = "Coin belum cukup.",
        }
    end

    profile.coins -= trailDefinition.price
    profile.ownedTrails[trailId] = true
    profile.equippedTrail = trailId
    syncProfileAttributes(player)

    if player.Character then
        applyTrailVisual(player, player.Character)
    end

    task.spawn(saveProfile, player)

    return {
        ok = true,
        message = "Trail berhasil dibeli.",
    }
end

local function equipTrail(player, trailId)
    local profile = playerProfiles[player]
    if not profile or not profile.ownedTrails[trailId] or not trailById[trailId] then
        return {
            ok = false,
            message = "Trail belum dimiliki.",
        }
    end

    profile.equippedTrail = trailId
    syncProfileAttributes(player)

    if player.Character then
        applyTrailVisual(player, player.Character)
    end

    task.spawn(saveProfile, player)

    return {
        ok = true,
        message = "Trail dipakai.",
    }
end

local function getShopState(player)
    local profile = playerProfiles[player]
    if not profile then
        return {
            ok = false,
        }
    end

    return {
        ok = true,
        ownedTrails = getOwnedTrailList(profile.ownedTrails),
        equippedTrail = profile.equippedTrail,
        coins = profile.coins,
    }
end

local function promptGamepassPurchase(player, gamepassKey)
    local gamepassDefinition = gamepassByKey[gamepassKey]
    if not gamepassDefinition then
        return {
            ok = false,
            message = "Gamepass tidak ditemukan.",
        }
    end

    if gamepassDefinition.id <= 0 then
        return {
            ok = false,
            message = "Isi ID gamepass Roblox dulu di MetaConfig.",
        }
    end

    if ownsGamepass(player, gamepassKey) then
        return {
            ok = false,
            message = "Gamepass sudah dimiliki.",
        }
    end

    MarketplaceService:PromptGamePassPurchase(player, gamepassDefinition.id)
    return {
        ok = true,
        message = "Prompt gamepass dibuka.",
    }
end

local function promptDevProductPurchase(player, productKey)
    local productDefinition = devProductByKey[productKey]
    if not productDefinition then
        return {
            ok = false,
            message = "Product tidak ditemukan.",
        }
    end

    if productDefinition.id <= 0 then
        return {
            ok = false,
            message = "Isi ID developer product Roblox dulu di MetaConfig.",
        }
    end

    MarketplaceService:PromptProductPurchase(player, productDefinition.id)
    return {
        ok = true,
        message = "Prompt product dibuka.",
    }
end

local function checkAndGrantAchievements(player)
    local profile = playerProfiles[player]
    if not profile then
        return
    end

    local ownedCount = 0
    for _ in pairs(profile.ownedTrails) do
        ownedCount += 1
    end

    local checks = {
        { id = "FirstClear", condition = profile.wins >= 1 },
        { id = "SpeedDemon", condition = profile.bestTime > 0 and profile.bestTime <= 120 },
        { id = "NoDeathRun", condition = profile.noDeathClears > 0 },
        { id = "CoinHoarder", condition = profile.totalCoinsEarned >= 500 },
        { id = "TrailMaster", condition = ownedCount >= 3 },
        { id = "Streak7", condition = profile.dailyRewardStreak >= 7 },
        { id = "TenWins", condition = profile.wins >= 10 },
    }

    for _, check in ipairs(checks) do
        if check.condition and not profile.achievements[check.id] then
            profile.achievements[check.id] = os.time()
        end
    end
end

local function handleRunFinished(player)
    local profile = playerProfiles[player]
    if not profile then
        return
    end

    local currentStage = player:GetAttribute("CurrentStage") or 0
    if currentStage < CourseConfig.StageCount then
        return
    end

    local runStartedAt = player:GetAttribute("RunStartedAt") or 0
    local runFinishedAt = player:GetAttribute("RunFinishedAt") or 0
    if runStartedAt <= 0 or runFinishedAt > 0 then
        return
    end

    local finishedAt = Workspace:GetServerTimeNow()
    local duration = math.max(0, finishedAt - runStartedAt)
    local completionReward = math.max(0, math.floor(MetaConfig.CompletionReward * getCoinMultiplier(player)))
    local isNewBest = profile.bestTime <= 0 or duration < profile.bestTime

    -- Time bonus
    local timeBonus = 0
    local timeBonusLabel = ""
    for _, threshold in ipairs(MetaConfig.TimeBonusThresholds) do
        if duration <= threshold.maxSeconds then
            timeBonus = math.floor(threshold.bonusCoins * getCoinMultiplier(player))
            timeBonusLabel = threshold.label
            break
        end
    end

    local totalReward = completionReward + timeBonus

    player:SetAttribute("RunFinishedAt", finishedAt)
    player:SetAttribute("LastRunDuration", duration)
    player:SetAttribute("LastRunReward", totalReward)
    player:SetAttribute("LastTimeBonusLabel", timeBonusLabel)
    player:SetAttribute("LastTimeBonus", timeBonus)
    player:SetAttribute("HasStartedRun", false)

    profile.coins += totalReward
    profile.totalCoinsEarned += totalReward
    profile.wins += 1
    updateGlobalWins(player, profile.wins)

    -- No death run check
    local deaths = player:GetAttribute("Deaths") or 0
    local deathsAtStart = player:GetAttribute("DeathsAtRunStart") or 0
    if deaths == deathsAtStart then
        profile.noDeathClears += 1
    end

    if isNewBest then
        profile.bestTime = duration
        updateGlobalBestTime(player, duration)
    end

    checkAndGrantAchievements(player)
    syncProfileAttributes(player)
    task.spawn(saveProfile, player)
end

local function onCharacterAdded(player, character)
    applyTrailVisual(player, character)

    task.defer(function()
        if not character.Parent then
            return
        end

        teleportPlayerToStage(player, math.clamp(player:GetAttribute("CurrentStage") or 0, 0, CourseConfig.StageCount))

        local shouldLock = player:GetAttribute("NeedsMenu") == true or player:GetAttribute("CountdownActive") == true
        setCharacterLock(character, shouldLock)
    end)
end

local function skipPlayerStage(player, stageDelta)
    local currentStage = player:GetAttribute("CurrentStage") or 0
    local targetStage = math.clamp(currentStage + stageDelta, 0, CourseConfig.StageCount)

    player:SetAttribute("NeedsMenu", false)
    player:SetAttribute("CountdownActive", false)
    player:SetAttribute("CountdownEndsAt", 0)

    if player:GetAttribute("RunStartedAt") == nil or (player:GetAttribute("RunStartedAt") or 0) <= 0 then
        player:SetAttribute("HasStartedRun", true)
        player:SetAttribute("RunStartedAt", Workspace:GetServerTimeNow())
    end

    player:SetAttribute("CurrentStage", targetStage)
    player:SetAttribute("StageName", CourseConfig.StageLabels[targetStage] or "Progress")
    updateStageDisplay(player, targetStage)
    teleportPlayerToStage(player, targetStage)

    if player.Character then
        setCharacterLock(player.Character, false)
    end
end

local function grantDevProductReward(player, productDefinition)
    if productDefinition.rewardCoins then
        awardCoins(player, productDefinition.rewardCoins, false)
        return
    end

    if productDefinition.skipStages then
        skipPlayerStage(player, productDefinition.skipStages)
    end
end

local function bindVipLobbyAccess()
    local vipPad = courseModel:FindFirstChild("VIPAccessPad")
    local vipSpawn = courseModel:FindFirstChild("VIPLoungeSpawn")
    if not vipPad or not vipSpawn then
        return
    end

    vipPad.Touched:Connect(function(hit)
        local character = hit.Parent
        local player = character and Players:GetPlayerFromCharacter(character)
        if not player or not ownsGamepass(player, "VIP") then
            return
        end

        local touchKey = tostring(player.UserId)
        if vipPadTouchLocks[touchKey] then
            return
        end

        vipPadTouchLocks[touchKey] = true
        task.delay(1, function()
            vipPadTouchLocks[touchKey] = nil
        end)

        if player.Character then
            player.Character:PivotTo(CFrame.new(vipSpawn.Position + RESPAWN_OFFSET))
        end
    end)
end

local function createCoinFolder()
    local existingFolder = courseModel:FindFirstChild("CoinSet")
    if existingFolder then
        existingFolder:Destroy()
    end

    local coinFolder = Instance.new("Folder")
    coinFolder.Name = "CoinSet"
    coinFolder.Parent = courseModel
    return coinFolder
end

local function createCoin(coinFolder, index, coinInfo)
    local coin = Instance.new("Part")
    coin.Name = "Coin_" .. index
    coin.Shape = Enum.PartType.Ball
    coin.Size = Vector3.new(3, 3, 3)
    coin.CFrame = CFrame.new(coinInfo.position)
    coin.Anchored = true
    coin.CanCollide = false
    coin.Material = Enum.Material.Neon
    coin.Color = CourseConfig.Theme.TrimColor
    coin.CastShadow = false
    coin.Parent = coinFolder

    local pointLight = Instance.new("PointLight")
    pointLight.Color = CourseConfig.Theme.TrimColor
    pointLight.Range = 14
    pointLight.Brightness = 1.6
    pointLight.Parent = coin

    local billboard = Instance.new("BillboardGui")
    billboard.AlwaysOnTop = true
    billboard.Size = UDim2.fromOffset(70, 22)
    billboard.ExtentsOffsetWorldSpace = Vector3.new(0, 2.8, 0)
    billboard.Parent = coin

    local label = Instance.new("TextLabel")
    label.BackgroundTransparency = 1
    label.Size = UDim2.fromScale(1, 1)
    label.Font = Enum.Font.GothamBlack
    label.TextColor3 = Color3.fromRGB(255, 248, 227)
    label.TextScaled = true
    label.Text = "+" .. tostring(coinInfo.reward or MetaConfig.CoinRewardDefault)
    label.Parent = billboard

    TweenService:Create(coin, TweenInfo.new(1.8 + (index * 0.07), Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {
        Position = coin.Position + Vector3.new(0, 1.25, 0),
    }):Play()

    coin.Touched:Connect(function(hit)
        if not coin.Parent or coin.Transparency >= 1 then
            return
        end

        local character = hit.Parent
        local player = character and Players:GetPlayerFromCharacter(character)
        if not player then
            return
        end

        local lockKey = tostring(player.UserId) .. ":" .. coin.Name
        if coinTouchLocks[lockKey] then
            return
        end

        coinTouchLocks[lockKey] = true
        task.delay(1, function()
            coinTouchLocks[lockKey] = nil
        end)

        local reward = coinInfo.reward or MetaConfig.CoinRewardDefault
        awardCoins(player, reward)

        -- Coin collect sound
        local collectSound = Instance.new("Sound")
        collectSound.SoundId = COIN_COLLECT_SOUND_ID
        collectSound.Volume = 0.5
        collectSound.PlaybackSpeed = 1.1
        collectSound.Parent = coin
        collectSound:Play()
        Debris:AddItem(collectSound, 2)

        coin.Transparency = 1
        coin.CanTouch = false
        pointLight.Enabled = false
        billboard.Enabled = false

        task.delay(MetaConfig.CoinRespawnSeconds, function()
            if not coin.Parent then
                return
            end

            coin.Transparency = 0
            coin.CanTouch = true
            pointLight.Enabled = true
            billboard.Enabled = true
        end)
    end)
end

local function buildCoins()
    local coinFolder = createCoinFolder()

    for index, coinInfo in ipairs(MetaConfig.CoinSpawns) do
        createCoin(coinFolder, index, coinInfo)
    end
end

requestRemote.OnServerInvoke = function(player, action, payload)
    if action == "StartRun" then
        return beginCountdown(player, false)
    end

    if action == "ReplayRun" then
        return beginCountdown(player, true)
    end

    if action == "PurchaseTrail" then
        return purchaseTrail(player, payload and payload.trailId)
    end

    if action == "EquipTrail" then
        return equipTrail(player, payload and payload.trailId)
    end

    if action == "GetShopState" then
        return getShopState(player)
    end

    if action == "GetGlobalLeaderboard" then
        return {
            ok = true,
            entries = refreshGlobalLeaderboard(false),
        }
    end

    if action == "GetGlobalLeaderboards" then
        return {
            ok = true,
            timeEntries = refreshGlobalLeaderboard(false),
            winEntries = refreshGlobalWinsLeaderboard(false),
        }
    end

    if action == "ClaimDailyReward" then
        local result = claimDailyReward(player)
        checkAndGrantAchievements(player)
        syncProfileAttributes(player)
        return result
    end

    if action == "GetAchievements" then
        local profile = playerProfiles[player]
        if profile then
            checkAndGrantAchievements(player)
            syncProfileAttributes(player)
        end
        return { ok = true }
    end

    if action == "PromptGamepassPurchase" then
        return promptGamepassPurchase(player, payload and payload.gamepassKey)
    end

    if action == "PromptDevProductPurchase" then
        return promptDevProductPurchase(player, payload and payload.productKey)
    end

    return {
        ok = false,
        message = "Action tidak dikenal.",
    }
end

local function setupPlayer(player)
    player:SetAttribute("NeedsMenu", true)
    player:SetAttribute("CountdownActive", false)
    player:SetAttribute("CountdownEndsAt", 0)
    player:SetAttribute("HasStartedRun", false)
    player:SetAttribute("RunStartedAt", 0)
    player:SetAttribute("RunFinishedAt", 0)
    player:SetAttribute("LastRunDuration", 0)
    player:SetAttribute("LastRunReward", 0)

    loadProfile(player)
    refreshGamepassOwnership(player)

    player:GetAttributeChangedSignal("CurrentStage"):Connect(function()
        handleRunFinished(player)
    end)

    player.CharacterAdded:Connect(function(character)
        onCharacterAdded(player, character)
    end)

    if player.Character then
        onCharacterAdded(player, player.Character)
    end
end

local function cleanupPlayer(player)
    saveProfile(player)
    playerProfiles[player] = nil
end

buildCoins()
bindVipLobbyAccess()

refreshGlobalLeaderboard(true)
refreshGlobalWinsLeaderboard(true)

Players.PlayerAdded:Connect(setupPlayer)
Players.PlayerRemoving:Connect(cleanupPlayer)

MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, gamePassId, wasPurchased)
    if not wasPurchased or not player then
        return
    end

    local gamepassDefinition = gamepassById[gamePassId]
    if not gamepassDefinition then
        return
    end

    local entitlements = getEntitlements(player)
    entitlements.gamepasses[gamepassDefinition.key] = true
    syncEntitlementAttributes(player)

    local profile = playerProfiles[player]
    if profile and gamepassDefinition.key == "VIP" then
        profile.ownedTrails.RoyalNova = true
        syncProfileAttributes(player)
        if player.Character then
            applyTrailVisual(player, player.Character)
        end
    end

    task.spawn(saveProfile, player)
end)

MarketplaceService.ProcessReceipt = function(receiptInfo)
    local player = Players:GetPlayerByUserId(receiptInfo.PlayerId)
    if not player then
        return Enum.ProductPurchaseDecision.NotProcessedYet
    end

    local productDefinition = devProductById[receiptInfo.ProductId]
    if not productDefinition then
        return Enum.ProductPurchaseDecision.PurchaseGranted
    end

    grantDevProductReward(player, productDefinition)
    task.spawn(saveProfile, player)
    return Enum.ProductPurchaseDecision.PurchaseGranted
end

for _, player in ipairs(Players:GetPlayers()) do
    setupPlayer(player)
end

task.spawn(function()
    while true do
        task.wait(60)
        for _, player in ipairs(Players:GetPlayers()) do
            syncProfileAttributes(player)
        end
    end
end)

game:BindToClose(function()
    for _, player in ipairs(Players:GetPlayers()) do
        saveProfile(player)
    end
end)