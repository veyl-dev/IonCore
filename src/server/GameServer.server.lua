--!strict
local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local GameConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("GameConfig"))
local store = DataStoreService:GetDataStore(GameConfig.DataStoreName)

local remotes = ReplicatedStorage:FindFirstChild("IonCoreRemotes") or Instance.new("Folder")
remotes.Name = "IonCoreRemotes"
remotes.Parent = ReplicatedStorage

local stateUpdate = remotes:FindFirstChild("StateUpdate") or Instance.new("RemoteEvent")
stateUpdate.Name = "StateUpdate"
stateUpdate.Parent = remotes

local craftRequest = remotes:FindFirstChild("CraftRequest") or Instance.new("RemoteEvent")
craftRequest.Name = "CraftRequest"
craftRequest.Parent = remotes

local useItemRequest = remotes:FindFirstChild("UseItemRequest") or Instance.new("RemoteEvent")
useItemRequest.Name = "UseItemRequest"
useItemRequest.Parent = remotes

local getState = remotes:FindFirstChild("GetState") or Instance.new("RemoteFunction")
getState.Name = "GetState"
getState.Parent = remotes

type Profile = {
    Inventory: {[string]: number},
    Hunger: number,
    Thirst: number,
    Discovered: {[string]: boolean},
    QuestStage: number,
}

local profiles: {[Player]: Profile} = {}
local canSave: {[Player]: boolean} = {}
(_G :: any).IonCoreProfiles = profiles
local lastHarvest: {[Instance]: number} = {}
local lastCraft: {[Player]: number} = {}
local lastUse: {[Player]: number} = {}
local rng = Random.new()

local function newProfile(): Profile
    return {
        Inventory = { Berries = 2 },
        Hunger = GameConfig.Stats.MaxHunger,
        Thirst = GameConfig.Stats.MaxThirst,
        Discovered = {},
        QuestStage = 0,
    }
end

local function copyProfile(source: any): Profile
    local profile = newProfile()
    if typeof(source) ~= "table" then
        return profile
    end
    if typeof(source.Inventory) == "table" then
        for item, amount in pairs(source.Inventory) do
            local definition = GameConfig.Items[item]
            if definition and typeof(amount) == "number" and amount == amount then
                profile.Inventory[item] = math.clamp(math.floor(amount), 0, definition.StackLimit)
            end
        end
    end
    if typeof(source.Hunger) == "number" then profile.Hunger = math.clamp(source.Hunger, 0, 100) end
    if typeof(source.Thirst) == "number" then profile.Thirst = math.clamp(source.Thirst, 0, 100) end
    if typeof(source.Discovered) == "table" then profile.Discovered = source.Discovered end
    if typeof(source.QuestStage) == "number" then
        profile.QuestStage = math.clamp(math.floor(source.QuestStage), 0, 4)
    end
    return profile
end

local function snapshot(player: Player)
    local profile = profiles[player]
    if not profile then return nil end
    return {
        Inventory = profile.Inventory,
        Hunger = profile.Hunger,
        Thirst = profile.Thirst,
        Recipes = GameConfig.Recipes,
        QuestStage = profile.QuestStage,
    }
end

local function publish(player: Player)
    local data = snapshot(player)
    if data then stateUpdate:FireClient(player, data) end
end

local function saveProfile(player: Player)
    if canSave[player] ~= true or not profiles[player] then
        return
    end
    local key = "player_" .. player.UserId
    local ok = false
    local lastError: any = nil

    for attempt = 1, 3 do
        ok, lastError = pcall(function()
            store:UpdateAsync(key, function(_previous)
                local current = profiles[player]
                if not current then return nil end
                return {
                    Inventory = current.Inventory,
                    Hunger = current.Hunger,
                    Thirst = current.Thirst,
                    Discovered = current.Discovered,
                    QuestStage = current.QuestStage,
                }
            end)
        end)

        if ok then return end
        if attempt < 3 then
            task.wait(attempt * 2)
        end
    end

    warn("[IonCore] Could not save " .. player.Name .. " after retries: " .. tostring(lastError))
end

local function addItem(player: Player, item: string, amount: number): boolean
    local profile = profiles[player]
    local definition = GameConfig.Items[item]
    if not profile or not definition or amount <= 0 then return false end
    local current = profile.Inventory[item] or 0
    if current + amount > definition.StackLimit then return false end
    profile.Inventory[item] = current + amount
    return true
end

local function canAfford(profile: Profile, ingredients: {[string]: number}): boolean
    for item, amount in pairs(ingredients) do
        if (profile.Inventory[item] or 0) < amount then return false end
    end
    return true
end

local function onCraft(player: Player, recipeName: any)
    local now = os.clock()
    if lastCraft[player] and now - lastCraft[player] < 0.2 then return end
    lastCraft[player] = now
    if typeof(recipeName) ~= "string" or #recipeName > 32 then return end
    local profile = profiles[player]
    local recipe = GameConfig.Recipes[recipeName]
    if not profile or not recipe or not canAfford(profile, recipe.Ingredients) then return end
    local outputItem = recipeName
    local outputAmount = recipe.Output
    local stackLimit = GameConfig.Items[outputItem].StackLimit
    if (profile.Inventory[outputItem] or 0) + outputAmount > stackLimit then return end
    for item, amount in pairs(recipe.Ingredients) do
        profile.Inventory[item] -= amount
        if profile.Inventory[item] <= 0 then profile.Inventory[item] = nil end
    end
    addItem(player, outputItem, outputAmount)
    publish(player)
end

craftRequest.OnServerEvent:Connect(onCraft)

local function onUseItem(player: Player, itemName: any)
    local now = os.clock()
    if lastUse[player] and now - lastUse[player] < 0.25 then return end
    lastUse[player] = now
    if typeof(itemName) ~= "string" or #itemName > 32 then return end
    local profile = profiles[player]
    if not profile then return end

    local hungerRestore = 0
    local thirstRestore = 0
    if itemName == "FieldMeal" then
        hungerRestore = 35
    elseif itemName == "Berries" then
        hungerRestore = 8
    elseif itemName == "Water" then
        thirstRestore = 35
    else
        return
    end

    local current = profile.Inventory[itemName] or 0
    if current < 1 then return end
    profile.Inventory[itemName] = current - 1
    if profile.Inventory[itemName] <= 0 then profile.Inventory[itemName] = nil end
    profile.Hunger = math.min(GameConfig.Stats.MaxHunger, profile.Hunger + hungerRestore)
    profile.Thirst = math.min(GameConfig.Stats.MaxThirst, profile.Thirst + thirstRestore)
    publish(player)
end

useItemRequest.OnServerEvent:Connect(onUseItem)

getState.OnServerInvoke = function(player: Player)
    return snapshot(player)
end

local function connectHarvestNodes()
    local world = Workspace:WaitForChild("IonCoreWorld", 30)
    if not world then
        warn("[IonCore] World folder was not found; harvesting is disabled.")
        return
    end
    local nodes = world:WaitForChild("HarvestNodes", 30)
    if not nodes then
        warn("[IonCore] Harvest node folder was not found; harvesting is disabled.")
        return
    end

    local connectedNodes: {[Instance]: boolean} = {}
    local function connectNode(node: Instance)
        if connectedNodes[node] or not node:IsA("BasePart") then return end
        local promptInstance = node:FindFirstChildOfClass("ProximityPrompt")
        if not promptInstance then
            promptInstance = node:WaitForChild("ProximityPrompt", 10)
        end
        if not promptInstance or not promptInstance:IsA("ProximityPrompt") then return end
        connectedNodes[node] = true
        local prompt = promptInstance

        prompt.Triggered:Connect(function(player: Player)
            local profile = profiles[player]
            if not profile or node:GetAttribute("Available") ~= true then return end
            local character = player.Character
            local root = character and character:FindFirstChild("HumanoidRootPart")
            if not root or not root:IsA("BasePart") or (root.Position - node.Position).Magnitude > GameConfig.MaxResourceDistance then return end
            local now = os.clock()
            if lastHarvest[node] and now - lastHarvest[node] < 0.5 then return end
            lastHarvest[node] = now

            local item = node:GetAttribute("ResourceItem")
            if typeof(item) ~= "string" or not GameConfig.Items[item] then return end
            local minimum = node:GetAttribute("AmountMin")
            local maximum = node:GetAttribute("AmountMax")
            if typeof(minimum) ~= "number" or typeof(maximum) ~= "number" or minimum < 1 or maximum < minimum then return end
            local amount = rng:NextInteger(minimum, maximum)
            if not addItem(player, item, amount) then
                return
            end

            node:SetAttribute("Available", false)
            node.Transparency = 0.75
            prompt.Enabled = false
            publish(player)

            task.delay(GameConfig.ResourceRespawnSeconds, function()
                if node.Parent then
                    node:SetAttribute("Available", true)
                    node.Transparency = 0
                    prompt.Enabled = true
                end
            end)
        end)
    end

    nodes.ChildAdded:Connect(function(node)
        task.spawn(connectNode, node)
    end)
    for _, node in ipairs(nodes:GetChildren()) do
        task.spawn(connectNode, node)
    end
end

Players.PlayerAdded:Connect(function(player)
    local profile = newProfile()
    local ok, saved = pcall(function()
        return store:GetAsync("player_" .. player.UserId)
    end)
    if player.Parent ~= Players then
        return
    end
    if ok and saved then
        profile = copyProfile(saved)
    elseif not ok then
        warn("[IonCore] Data load failed for " .. player.Name .. "; using a temporary session profile.")
    end
    profiles[player] = profile
    canSave[player] = ok
    publish(player)
end)

Players.PlayerRemoving:Connect(function(player)
    saveProfile(player)
    profiles[player] = nil
    canSave[player] = nil
    lastCraft[player] = nil
    lastUse[player] = nil
end)

task.spawn(function()
    while true do
        task.wait(GameConfig.Stats.SurvivalTickSeconds)
        for player, profile in pairs(profiles) do
            profile.Hunger = math.max(0, profile.Hunger - GameConfig.Stats.HungerDrainPerTick)
            profile.Thirst = math.max(0, profile.Thirst - GameConfig.Stats.ThirstDrainPerTick)
            local character = player.Character
            local humanoid = character and character:FindFirstChildOfClass("Humanoid")
            if humanoid and (profile.Hunger <= 0 or profile.Thirst <= 0) then
                humanoid:TakeDamage(3)
            end
            publish(player)
        end
    end
end)

task.spawn(function()
    while true do
        task.wait(GameConfig.SaveInterval)
        for player in pairs(profiles) do
            task.spawn(saveProfile, player)
        end
    end
end)

game:BindToClose(function()
    local pendingSaves = 0
    for player in pairs(profiles) do
        pendingSaves += 1
        task.spawn(function()
            saveProfile(player)
            pendingSaves -= 1
        end)
    end

    local deadline = os.clock() + 25
    while pendingSaves > 0 and os.clock() < deadline do
        task.wait(0.1)
    end
end)

task.spawn(connectHarvestNodes)
print("[IonCore] Server systems initialized.")
