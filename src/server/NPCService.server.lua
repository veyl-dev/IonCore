--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local GameConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("GameConfig"))
local remotes = ReplicatedStorage:WaitForChild("IonCoreRemotes")
local dialogueEvent = remotes:FindFirstChild("DialogueEvent") or Instance.new("RemoteEvent")
dialogueEvent.Name = "DialogueEvent"
dialogueEvent.Parent = remotes

local questRequest = remotes:FindFirstChild("QuestRequest") or Instance.new("RemoteEvent")
questRequest.Name = "QuestRequest"
questRequest.Parent = remotes

local lastQuestRequest: {[Player]: number} = {}

local world = Workspace:WaitForChild("IonCoreWorld", 30)
if not world then
    warn("[IonCore] Character service could not find the world.")
    return
end

local characters = world:FindFirstChild("Characters") or Instance.new("Folder")
characters.Name = "Characters"
characters.Parent = world

local existing = characters:FindFirstChild("Eira Venn")
if existing then existing:Destroy() end

local eira = Instance.new("Model")
eira.Name = "Eira Venn"
eira.Parent = characters

local origin = Vector3.new(18, 0.5, 18)

local function makeBodyPart(name: string, size: Vector3, offset: Vector3, color: Color3, material: Enum.Material): Part
    local part = Instance.new("Part")
    part.Name = name
    part.Size = size
    part.Position = origin + offset
    part.Anchored = true
    part.CanCollide = false
    part.Color = color
    part.Material = material
    part.TopSurface = Enum.SurfaceType.Smooth
    part.BottomSurface = Enum.SurfaceType.Smooth
    part.Parent = eira
    return part
end

local coat = makeBodyPart("Field Coat", Vector3.new(2.1, 2.5, 1.1), Vector3.new(0, 1.75, 0), Color3.fromRGB(48, 75, 83), Enum.Material.Fabric)
local head = makeBodyPart("Head", Vector3.new(1.15, 1.15, 1.05), Vector3.new(0, 3.55, 0), Color3.fromRGB(202, 164, 137), Enum.Material.SmoothPlastic)
local hood = makeBodyPart("Survey Hood", Vector3.new(1.4, 0.45, 1.3), Vector3.new(0, 4.1, 0.05), Color3.fromRGB(37, 54, 64), Enum.Material.Fabric)
local leftArm = makeBodyPart("Left Sleeve", Vector3.new(0.55, 2.1, 0.65), Vector3.new(-1.3, 1.8, 0), Color3.fromRGB(67, 91, 96), Enum.Material.Fabric)
local rightArm = makeBodyPart("Right Sleeve", Vector3.new(0.55, 2.1, 0.65), Vector3.new(1.3, 1.8, 0), Color3.fromRGB(67, 91, 96), Enum.Material.Fabric)
local leftLeg = makeBodyPart("Left Boot", Vector3.new(0.75, 1.2, 0.85), Vector3.new(-0.55, 0.6, 0), Color3.fromRGB(42, 49, 54), Enum.Material.Leather)
local rightLeg = makeBodyPart("Right Boot", Vector3.new(0.75, 1.2, 0.85), Vector3.new(0.55, 0.6, 0), Color3.fromRGB(42, 49, 54), Enum.Material.Leather)

local pack = makeBodyPart("Survey Pack", Vector3.new(1.4, 1.6, 0.55), Vector3.new(0, 2.0, 0.78), Color3.fromRGB(121, 104, 75), Enum.Material.Leather)
local ionBadge = makeBodyPart("Ion Badge", Vector3.new(0.35, 0.35, 0.12), Vector3.new(0.62, 2.25, -0.58), Color3.fromRGB(76, 218, 239), Enum.Material.Neon)
coat.Name = "Torso"
head.Name = "Head"
leftArm.Name = "Left Arm"
rightArm.Name = "Right Arm"
leftLeg.Name = "Left Leg"
rightLeg.Name = "Right Leg"
eira.PrimaryPart = coat

local prompt = Instance.new("ProximityPrompt")
prompt.ActionText = "Talk"
prompt.ObjectText = "Eira Venn"
prompt.HoldDuration = 0.2
prompt.MaxActivationDistance = 10
prompt.RequiresLineOfSight = false
prompt.Parent = head

local tag = Instance.new("BillboardGui")
tag.Name = "Nameplate"
tag.Size = UDim2.fromOffset(180, 42)
tag.StudsOffset = Vector3.new(0, 1.2, 0)
tag.AlwaysOnTop = true
tag.Parent = head

local nameLabel = Instance.new("TextLabel")
nameLabel.Size = UDim2.fromScale(1, 1)
nameLabel.BackgroundTransparency = 1
nameLabel.Text = "EIRA VENN  •  CARTOGRAPHER"
nameLabel.TextColor3 = Color3.fromRGB(183, 239, 247)
nameLabel.TextStrokeTransparency = 0.4
nameLabel.Font = Enum.Font.GothamBold
nameLabel.TextSize = 11
nameLabel.Parent = tag

local function showEiraDialogue(player: Player, message: string?)
    local profiles = (_G :: any).IonCoreProfiles
    local profile = profiles and profiles[player]
    local stage = profile and profile.QuestStage or 0
    local defaultMessage = "You're awake. Good. The tide is quiet for now, but the Shardfall never stays safe for long. Gather Driftwood, Basalt, and Ion Shards. Build a shelter before the Riftmaw tracks your Resonance."
    dialogueEvent:FireClient(player, "Eira Venn", message or defaultMessage, stage)
end

prompt.Triggered:Connect(function(player)
    showEiraDialogue(player)
end)

questRequest.OnServerEvent:Connect(function(player: Player)
    local now = os.clock()
    if lastQuestRequest[player] and now - lastQuestRequest[player] < 0.75 then return end
    lastQuestRequest[player] = now

    local profiles = (_G :: any).IonCoreProfiles
    local profile = profiles and profiles[player]
    if not profile then return end

    if profile.QuestStage == 0 then
        profile.QuestStage = 1
        showEiraDialogue(player, "Your first expedition begins now. Bring me 5 Driftwood, 3 Basalt Shards, and 2 Ion Shards. The old survey beacon may still respond to them.")
        return
    end

    if profile.QuestStage == 2 then
        showEiraDialogue(player, "You have earned your place among the Wayfarers. The next trail lies beyond the Shardfall.")
        return
    end

    local required = { Wood = 5, Stone = 3, IonShard = 2 }
    for item, amount in pairs(required) do
        if (profile.Inventory[item] or 0) < amount then
            local have = profile.Inventory[item] or 0
            showEiraDialogue(player, "Your pack is not ready yet. You have " .. tostring(have) .. " of " .. tostring(amount) .. " " .. item .. ". Gather the rest and return.")
            return
        end
    end

    if (profile.Inventory.IonTorch or 0) >= GameConfig.Items.IonTorch.StackLimit
        or (profile.Inventory.FieldMeal or 0) + 2 > GameConfig.Items.FieldMeal.StackLimit then
        showEiraDialogue(player, "Make room in your pack before I hand over your expedition supplies.")
        return
    end

    for item, amount in pairs(required) do
        profile.Inventory[item] -= amount
        if profile.Inventory[item] <= 0 then profile.Inventory[item] = nil end
    end
    profile.Inventory.IonTorch = (profile.Inventory.IonTorch or 0) + 1
    profile.Inventory.FieldMeal = (profile.Inventory.FieldMeal or 0) + 2
    profile.QuestStage = 2

    local stateUpdate = remotes:FindFirstChild("StateUpdate")
    if stateUpdate and stateUpdate:IsA("RemoteEvent") then
        stateUpdate:FireClient(player, {
            Inventory = profile.Inventory,
            Hunger = profile.Hunger,
            Thirst = profile.Thirst,
            QuestStage = profile.QuestStage,
        })
    end
    showEiraDialogue(player, "You did it. Take this Ion Lantern and two Field Meals. The Resonance is already shifting beneath the shelf. Stay alert, Wayfarer.")
end)

Players.PlayerRemoving:Connect(function(player)
    lastQuestRequest[player] = nil
end)

print("[IonCore] Eira Venn introduced at the Shardfall arrival camp.")
