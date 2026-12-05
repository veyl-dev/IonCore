--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local remotes = ReplicatedStorage:WaitForChild("IonCoreRemotes")
local lanternRequest = remotes:FindFirstChild("LanternRequest") or Instance.new("RemoteEvent")
lanternRequest.Name = "LanternRequest"
lanternRequest.Parent = remotes

local enabled: {[Player]: boolean} = {}
local lastToggle: {[Player]: number} = {}

local function setLantern(player: Player, state: boolean)
    enabled[player] = state
    local character = player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not root then return end

    local existing = root:FindFirstChild("IonLanternLight")
    if existing then existing:Destroy() end
    if not state then return end

    local light = Instance.new("PointLight")
    light.Name = "IonLanternLight"
    light.Color = Color3.fromRGB(93, 220, 245)
    light.Brightness = 2.1
    light.Range = 26
    light.Shadows = true
    light.Parent = root
end

local function onCharacterAdded(player: Player)
    task.wait(0.5)
    if enabled[player] then
        setLantern(player, true)
    end
end

Players.PlayerAdded:Connect(function(player)
    enabled[player] = false
    player.CharacterAdded:Connect(function()
        onCharacterAdded(player)
    end)
end)

lanternRequest.OnServerEvent:Connect(function(player: Player)
    local now = os.clock()
    if lastToggle[player] and now - lastToggle[player] < 0.4 then return end
    lastToggle[player] = now

    local profiles = (_G :: any).IonCoreProfiles
    local profile = profiles and profiles[player]
    if not profile or (profile.Inventory.IonTorch or 0) < 1 then return end
    setLantern(player, not enabled[player])
end)

Players.PlayerRemoving:Connect(function(player)
    enabled[player] = nil
    lastToggle[player] = nil
end)

for _, player in ipairs(Players:GetPlayers()) do
    enabled[player] = false
    player.CharacterAdded:Connect(function()
        onCharacterAdded(player)
    end)
end

print("[IonCore] Ion Lantern equipment service initialized.")
