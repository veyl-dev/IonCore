--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local GameConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("GameConfig"))
local remotes = ReplicatedStorage:WaitForChild("IonCoreRemotes")

local buildRequest = remotes:FindFirstChild("BuildRequest") or Instance.new("RemoteEvent")
buildRequest.Name = "BuildRequest"
buildRequest.Parent = remotes

local buildFeedback = remotes:FindFirstChild("BuildFeedback") or Instance.new("RemoteEvent")
buildFeedback.Name = "BuildFeedback"
buildFeedback.Parent = remotes

local MAX_BUILD_DISTANCE = 48
local MAX_STRUCTURES_PER_PLAYER = 80
local GRID = 4
local lastRequest: {[Player]: number} = {}

local function getProfileFolder(): Folder?
    local world = Workspace:FindFirstChild("IonCoreWorld")
    if not world then return nil end
    local folder = world:FindFirstChild("PlayerStructures")
    if not folder then
        folder = Instance.new("Folder")
        folder.Name = "PlayerStructures"
        folder.Parent = world
    end
    return folder :: Folder
end

local function snap(value: number): number
    return math.floor(value / GRID + 0.5) * GRID
end

local function hasCost(inventory: {[string]: number}, cost: {[string]: number}): boolean
    for item, amount in pairs(cost) do
        if (inventory[item] or 0) < amount then return false end
    end
    return true
end

local function spend(inventory: {[string]: number}, cost: {[string]: number})
    for item, amount in pairs(cost) do
        inventory[item] -= amount
        if inventory[item] <= 0 then inventory[item] = nil end
    end
end

local function send(player: Player, ok: boolean, message: string)
    buildFeedback:FireClient(player, ok, message)
end

buildRequest.OnServerEvent:Connect(function(player: Player, action: any, buildType: any, requestedPosition: any)
    local now = os.clock()
    if lastRequest[player] and now - lastRequest[player] < 0.25 then return end
    lastRequest[player] = now

    local profile = ( _G :: any ).IonCoreProfiles
    local playerProfile = profile and profile[player]
    if not playerProfile then
        send(player, false, "Your expedition data is still loading.")
        return
    end

    local character = player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not root then return end

    local folder = getProfileFolder()
    if not folder then
        send(player, false, "The world is not ready.")
        return
    end

    if action == "Remove" then
        if typeof(requestedPosition) ~= "Vector3" then return end
        local target: BasePart? = nil
        local bestDistance = 12
        for _, object in ipairs(folder:GetChildren()) do
            if object:IsA("BasePart") and object:GetAttribute("OwnerUserId") == player.UserId then
                local distance = (object.Position - requestedPosition).Magnitude
                if distance < bestDistance then
                    bestDistance = distance
                    target = object
                end
            end
        end
        if not target or (root.Position - target.Position).Magnitude > MAX_BUILD_DISTANCE then
            send(player, false, "No owned structure close enough to remove.")
            return
        end
        target:Destroy()
        send(player, true, "Structure removed.")
        return
    end

    if action ~= "Place" or typeof(buildType) ~= "string" or typeof(requestedPosition) ~= "Vector3" then return end
    local definition = GameConfig.Buildables[buildType]
    if not definition then return end
    if (root.Position - requestedPosition).Magnitude > MAX_BUILD_DISTANCE then
        send(player, false, "Move closer to build.")
        return
    end
    if math.abs(requestedPosition.X) > 850 or math.abs(requestedPosition.Z) > 850 then
        send(player, false, "You are outside the buildable region.")
        return
    end

    local currentCount = 0
    for _, object in ipairs(folder:GetChildren()) do
        if object:IsA("BasePart") and object:GetAttribute("OwnerUserId") == player.UserId then
            currentCount += 1
        end
    end
    if currentCount >= MAX_STRUCTURES_PER_PLAYER then
        send(player, false, "You have reached your structure limit.")
        return
    end
    if not hasCost(playerProfile.Inventory, definition.Cost) then
        send(player, false, "You do not have the required materials.")
        return
    end

    local x = snap(requestedPosition.X)
    local z = snap(requestedPosition.Z)
    local rayParams = RaycastParams.new()
    rayParams.FilterType = Enum.RaycastFilterType.Exclude
    local world = Workspace:FindFirstChild("IonCoreWorld")
    local ignoredInstances: {Instance} = { character, folder }
    if world then
        for _, folderName in ipairs({ "HarvestNodes", "ShardfallLandmarks", "Characters", "Wildlife" }) do
            local ignoredFolder = world:FindFirstChild(folderName)
            if ignoredFolder then
                table.insert(ignoredInstances, ignoredFolder)
            end
        end
    end
    rayParams.FilterDescendantsInstances = ignoredInstances
    local origin = Vector3.new(x, 180, z)
    local result = Workspace:Raycast(origin, Vector3.new(0, -260, 0), rayParams)
    if not result or result.Normal.Y < 0.85 then
        send(player, false, "Structures need stable, level ground.")
        return
    end
    if (root.Position - result.Position).Magnitude > MAX_BUILD_DISTANCE then
        send(player, false, "That location is too far away.")
        return
    end

    local size = definition.Size
    local position = Vector3.new(x, result.Position.Y + size.Y / 2, z)
    local overlap = OverlapParams.new()
    overlap.FilterType = Enum.RaycastFilterType.Exclude
    -- Keep existing player structures in the overlap query so players cannot stack pieces inside one another.
    overlap.FilterDescendantsInstances = { character }
    local blockers = Workspace:GetPartBoundsInBox(CFrame.new(position), size * 0.92, overlap)
    for _, part in ipairs(blockers) do
        if part.CanCollide and part.Transparency < 1 then
            send(player, false, "There is not enough room to place that.")
            return
        end
    end

    spend(playerProfile.Inventory, definition.Cost)
    local structure = Instance.new("Part")
    structure.Name = definition.DisplayName
    structure.Size = size
    structure.CFrame = CFrame.new(position)
    structure.Anchored = true
    structure.Material = definition.Material
    structure.Color = definition.Color
    structure.TopSurface = Enum.SurfaceType.Smooth
    structure.BottomSurface = Enum.SurfaceType.Smooth
    structure:SetAttribute("OwnerUserId", player.UserId)
    structure:SetAttribute("BuildType", buildType)
    structure.Parent = folder

    local stateUpdate = remotes:FindFirstChild("StateUpdate")
    if stateUpdate and stateUpdate:IsA("RemoteEvent") then
        stateUpdate:FireClient(player, {
            Inventory = playerProfile.Inventory,
            Hunger = playerProfile.Hunger,
            Thirst = playerProfile.Thirst,
            QuestStage = playerProfile.QuestStage,
        })
    end
    send(player, true, definition.DisplayName .. " placed.")
end)

Players.PlayerRemoving:Connect(function(player)
    lastRequest[player] = nil
end)

print("[IonCore] Building service initialized. Structures are session-only in this milestone.")
