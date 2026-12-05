--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local remotes = ReplicatedStorage:WaitForChild("IonCoreRemotes")
local resonanceRequest = remotes:FindFirstChild("ResonanceRequest") or Instance.new("RemoteEvent")
resonanceRequest.Name = "ResonanceRequest"
resonanceRequest.Parent = remotes

local resonanceResult = remotes:FindFirstChild("ResonanceResult") or Instance.new("RemoteEvent")
resonanceResult.Name = "ResonanceResult"
resonanceResult.Parent = remotes

local PULSE_RANGE = 100
local PULSE_COOLDOWN = 18
local PULSE_COST = 1
local REVEAL_LIMIT = 24
local lastPulse: {[Player]: number} = {}
local lastRequest: {[Player]: number} = {}

resonanceRequest.OnServerEvent:Connect(function(player: Player)
    local now = os.clock()
    if lastRequest[player] and now - lastRequest[player] < 0.5 then return end
    lastRequest[player] = now
    if lastPulse[player] and now - lastPulse[player] < PULSE_COOLDOWN then
        resonanceResult:FireClient(player, false, "The Resonator is still recharging.", {})
        return
    end

    local profiles = (_G :: any).IonCoreProfiles
    local profile = profiles and profiles[player]
    if not profile then return end
    if (profile.Inventory.IonShard or 0) < PULSE_COST then
        resonanceResult:FireClient(player, false, "A Resonance pulse requires 1 Ion Shard.", {})
        return
    end

    local character = player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not root then return end

    local world = Workspace:FindFirstChild("IonCoreWorld")
    local nodes = world and world:FindFirstChild("HarvestNodes")
    if not nodes then return end

    local found = {}
    for _, node in ipairs(nodes:GetChildren()) do
        if node:IsA("BasePart") and node:GetAttribute("Available") == true then
            local item = node:GetAttribute("ResourceItem")
            local isResonant = item == "IonShard" or item == "Mireglass" or item == "CinderOre" or item == "AuralithBloom"
            if isResonant and (node.Position - root.Position).Magnitude <= PULSE_RANGE then
                table.insert(found, node)
                if #found >= REVEAL_LIMIT then break end
            end
        end
    end

    lastPulse[player] = now
    if #found == 0 then
        resonanceResult:FireClient(player, false, "No rare deposits answered the pulse. Try a different area.", {})
        return
    end

    profile.Inventory.IonShard -= PULSE_COST
    if profile.Inventory.IonShard <= 0 then profile.Inventory.IonShard = nil end

    local stateUpdate = remotes:FindFirstChild("StateUpdate")
    if stateUpdate and stateUpdate:IsA("RemoteEvent") then
        stateUpdate:FireClient(player, {
            Inventory = profile.Inventory,
            Hunger = profile.Hunger,
            Thirst = profile.Thirst,
            QuestStage = profile.QuestStage,
        })
    end
    resonanceResult:FireClient(player, true, "Resonance reveals " .. tostring(#found) .. " nearby deposits.", found)
end)

Players.PlayerRemoving:Connect(function(player)
    lastPulse[player] = nil
    lastRequest[player] = nil
end)

print("[IonCore] Resonance discovery system initialized.")
