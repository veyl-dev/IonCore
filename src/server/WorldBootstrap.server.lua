--!strict
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("GameConfig"))

local existing = Workspace:FindFirstChild("IonCoreWorld")
if existing then
    existing:Destroy()
end

local world = Instance.new("Folder")
world.Name = "IonCoreWorld"
world.Parent = Workspace

local function makePart(name: string, size: Vector3, position: Vector3, color: Color3, material: Enum.Material, parent: Instance): Part
    local part = Instance.new("Part")
    part.Name = name
    part.Size = size
    part.Position = position
    part.Anchored = true
    part.TopSurface = Enum.SurfaceType.Smooth
    part.BottomSurface = Enum.SurfaceType.Smooth
    part.Color = color
    part.Material = material
    part.Parent = parent
    return part
end

-- A compact starter region: a dark basalt shelf surrounded by luminous water.
makePart("The Shardfall Shelf", Vector3.new(420, 18, 420), Vector3.new(0, -11, 0), Color3.fromRGB(48, 61, 72), Enum.Material.Slate, world)
makePart("Living Ground", Vector3.new(340, 3, 340), Vector3.new(0, -1, 0), Color3.fromRGB(83, 112, 91), Enum.Material.Ground, world)
local water = makePart("Ion Tide", Vector3.new(900, 2, 900), Vector3.new(0, -19, 0), Color3.fromRGB(26, 116, 145), Enum.Material.Glass, world)
water.Transparency = 0.35
water.CanCollide = false

Lighting.ClockTime = 14
Lighting.Brightness = 2
Lighting.Ambient = Color3.fromRGB(100, 126, 145)
Lighting.OutdoorAmbient = Color3.fromRGB(125, 145, 160)
Lighting.FogColor = Color3.fromRGB(104, 151, 164)
Lighting.FogStart = 260
Lighting.FogEnd = 850

local spawn = Instance.new("SpawnLocation")
spawn.Name = "Wayfarer Arrival"
spawn.Size = Vector3.new(12, 1, 12)
spawn.Position = Vector3.new(0, 2, 0)
spawn.Anchored = true
spawn.Neutral = true
spawn.Color = Color3.fromRGB(55, 203, 222)
spawn.Material = Enum.Material.Neon
spawn.Parent = world

local nodes = Instance.new("Folder")
nodes.Name = "HarvestNodes"
nodes.Parent = world

local rng = Random.new(24017)
for index = 1, 70 do
    local definition = GameConfig.Resources[((index - 1) % #GameConfig.Resources) + 1]
    local angle = rng:NextNumber(0, math.pi * 2)
    local radius = rng:NextNumber(28, 150)
    local x = math.cos(angle) * radius
    local z = math.sin(angle) * radius
    local y = 1.5

    local node = makePart(definition.Name, Vector3.new(3.5, 4, 3.5), Vector3.new(x, y, z), definition.Color, definition.Material, nodes)
    node.Shape = definition.Shape
    node:SetAttribute("ResourceItem", definition.Item)
    node:SetAttribute("AmountMin", definition.AmountMin)
    node:SetAttribute("AmountMax", definition.AmountMax)
    node:SetAttribute("Available", true)

    if definition.Item == "Wood" then
        node.Size = Vector3.new(3, 9, 3)
        node.Position = Vector3.new(x, 4, z)
        node.Shape = Enum.PartType.Cylinder
    elseif definition.Item == "IonShard" then
        node.Size = Vector3.new(3, 5, 3)
        node.Position = Vector3.new(x, 2, z)
        node.Material = Enum.Material.Neon
    end

    local prompt = Instance.new("ProximityPrompt")
    prompt.ActionText = "Gather"
    prompt.ObjectText = definition.Name
    prompt.HoldDuration = 0.65
    prompt.MaxActivationDistance = 12
    prompt.RequiresLineOfSight = false
    prompt.Parent = node
end

print("[IonCore] Shardfall starter region generated.")
