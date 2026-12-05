--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local remotes = ReplicatedStorage:WaitForChild("IonCoreRemotes")
local attackRequest = remotes:FindFirstChild("AttackRequest") or Instance.new("RemoteEvent")
attackRequest.Name = "AttackRequest"
attackRequest.Parent = remotes

local ATTACK_RANGE = 9
local ATTACK_DAMAGE = 25
local ATTACK_COOLDOWN = 0.8
local lastAttack: {[Player]: number} = {}

attackRequest.OnServerEvent:Connect(function(player: Player)
    local now = os.clock()
    if lastAttack[player] and now - lastAttack[player] < ATTACK_COOLDOWN then
        return
    end
    lastAttack[player] = now

    local profiles = (_G :: any).IonCoreProfiles
    local profile = profiles and profiles[player]
    if not profile or (profile.Inventory.StoneTool or 0) < 1 then
        return
    end

    local character = player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not root then return end

    local world = Workspace:FindFirstChild("IonCoreWorld")
    local wildlife = world and world:FindFirstChild("Wildlife")
    if not wildlife then return end

    local targetHumanoid: Humanoid? = nil
    local nearestDistance = ATTACK_RANGE
    for _, creature in ipairs(wildlife:GetChildren()) do
        if creature:IsA("Model") and creature:GetAttribute("CreatureType") == "Riftmaw" then
            local creatureRoot = creature:FindFirstChild("HumanoidRootPart")
            local humanoid = creature:FindFirstChildOfClass("Humanoid")
            if creatureRoot and creatureRoot:IsA("BasePart") and humanoid and humanoid.Health > 0 then
                local distance = (root.Position - creatureRoot.Position).Magnitude
                if distance <= nearestDistance then
                    nearestDistance = distance
                    targetHumanoid = humanoid
                end
            end
        end
    end

    if targetHumanoid then
        targetHumanoid:TakeDamage(ATTACK_DAMAGE)
    end
end)

Players.PlayerRemoving:Connect(function(player)
    lastAttack[player] = nil
end)

print("[IonCore] Melee combat service initialized.")
