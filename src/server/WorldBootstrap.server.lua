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
local water = makePart("Ion Tide", Vector3.new(1800, 2, 1800), Vector3.new(0, -1.5, 0), Color3.fromRGB(26, 116, 145), Enum.Material.Glass, world)
water.Transparency = 0.35
water.CanCollide = false
water.CanQuery = false

-- Three distant regions branch away from Shardfall through narrow causeways.
local biomes = Instance.new("Folder")
biomes.Name = "FrontierRegions"
biomes.Parent = world

makePart("Murkglass Fen", Vector3.new(300, 3, 300), Vector3.new(500, -1, 0), Color3.fromRGB(64, 103, 91), Enum.Material.Mud, biomes)
makePart("Cinderfold", Vector3.new(300, 3, 300), Vector3.new(-500, -1, 0), Color3.fromRGB(93, 65, 58), Enum.Material.Basalt, biomes)
makePart("Auralith Canopy", Vector3.new(300, 3, 300), Vector3.new(0, -1, 500), Color3.fromRGB(73, 119, 103), Enum.Material.LeafyGrass, biomes)

makePart("Fen Causeway", Vector3.new(210, 2, 34), Vector3.new(260, -0.5, 0), Color3.fromRGB(75, 101, 91), Enum.Material.Ground, biomes)
makePart("Cinder Causeway", Vector3.new(210, 2, 34), Vector3.new(-260, -0.5, 0), Color3.fromRGB(91, 72, 65), Enum.Material.Basalt, biomes)
makePart("Canopy Causeway", Vector3.new(34, 2, 210), Vector3.new(0, -0.5, 260), Color3.fromRGB(74, 117, 101), Enum.Material.LeafyGrass, biomes)

local function addRegionMarker(title: string, position: Vector3, accent: Color3)
    local post = makePart(title .. " Marker", Vector3.new(1.2, 7, 1.2), position, Color3.fromRGB(42, 54, 61), Enum.Material.Metal, biomes)
    post.CanCollide = false
    post.CanQuery = false

    local board = Instance.new("BillboardGui")
    board.Name = "RegionName"
    board.Size = UDim2.fromOffset(220, 42)
    board.StudsOffset = Vector3.new(0, 4.5, 0)
    board.AlwaysOnTop = true
    board.Parent = post

    local label = Instance.new("TextLabel")
    label.Size = UDim2.fromScale(1, 1)
    label.BackgroundColor3 = Color3.fromRGB(12, 25, 34)
    label.BackgroundTransparency = 0.18
    label.Text = string.upper(title)
    label.TextColor3 = accent
    label.TextStrokeTransparency = 0.7
    label.Font = Enum.Font.GothamBold
    label.TextSize = 14
    label.Parent = board
    Instance.new("UICorner", label).CornerRadius = UDim.new(0, 8)
end

addRegionMarker("Murkglass Fen", Vector3.new(500, 4, 138), Color3.fromRGB(120, 229, 194))
addRegionMarker("Cinderfold", Vector3.new(-500, 4, 138), Color3.fromRGB(255, 147, 104))
addRegionMarker("Auralith Canopy", Vector3.new(138, 4, 500), Color3.fromRGB(149, 245, 222))
addRegionMarker("Shardfall", Vector3.new(0, 4, -145), Color3.fromRGB(121, 226, 247))

for index = 1, 9 do
    local x = 410 + index * 18
    local z = (index % 2 == 0) and 70 or -70
    local pool = makePart("Murkglass Pool", Vector3.new(18, 0.5, 32), Vector3.new(x, 0.25, z), Color3.fromRGB(37, 119, 112), Enum.Material.Glass, biomes)
    pool.Transparency = 0.3
    pool.CanCollide = false
    pool.CanQuery = false
end

for index = 1, 12 do
    local x = -500 + math.cos(index * 0.9) * 105
    local z = math.sin(index * 0.9) * 105
    local vent = makePart("Cinder Vent", Vector3.new(5, 2, 5), Vector3.new(x, 2, z), Color3.fromRGB(238, 101, 57), Enum.Material.Neon, biomes)
    vent.Shape = Enum.PartType.Cylinder
    vent.CFrame = vent.CFrame * CFrame.Angles(0, 0, math.rad(90))
    vent.CanCollide = false
    vent.CanQuery = false
end

for index = 1, 18 do
    local angle = (math.pi * 2 / 18) * index
    local x = math.cos(angle) * 105
    local z = 500 + math.sin(angle) * 105
    local trunk = makePart("Auralith Growth", Vector3.new(5, 24, 5), Vector3.new(x, 12, z), Color3.fromRGB(59, 93, 84), Enum.Material.Wood, biomes)
    trunk.CanQuery = false
    local crown = makePart("Auralith Crown", Vector3.new(13, 13, 13), Vector3.new(x, 26, z), Color3.fromRGB(91, 177, 154), Enum.Material.Neon, biomes)
    crown.Shape = Enum.PartType.Ball
    crown.CanCollide = false
    crown.CanQuery = false
end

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

-- Tall mineral fins form the recognizable silhouette of the Shardfall coast.
local landmarks = Instance.new("Folder")
landmarks.Name = "ShardfallLandmarks"
landmarks.Parent = world

for index = 1, 22 do
    local angle = (math.pi * 2 / 22) * index
    local radius = rng:NextNumber(145, 185)
    local height = rng:NextNumber(12, 30)
    local x = math.cos(angle) * radius
    local z = math.sin(angle) * radius
    local fin = makePart("Basalt Fin", Vector3.new(rng:NextNumber(5, 10), height, rng:NextNumber(5, 10)), Vector3.new(x, height / 2, z), Color3.fromRGB(56, 72, 82), Enum.Material.Slate, landmarks)
    fin.CFrame = fin.CFrame * CFrame.Angles(0, rng:NextNumber(-0.5, 0.5), rng:NextNumber(-0.12, 0.12))
end

for index = 1, 12 do
    local angle = rng:NextNumber(0, math.pi * 2)
    local radius = rng:NextNumber(45, 135)
    local x = math.cos(angle) * radius
    local z = math.sin(angle) * radius
    local height = rng:NextNumber(5, 11)
    local crystal = makePart("Resonance Spire", Vector3.new(2.5, height, 2.5), Vector3.new(x, height / 2 + 0.5, z), Color3.fromRGB(54, 196, 218), Enum.Material.Neon, landmarks)
    crystal.Shape = Enum.PartType.Wedge
    crystal.CFrame = crystal.CFrame * CFrame.Angles(0, rng:NextNumber(0, math.pi * 2), rng:NextNumber(-0.08, 0.08))
    crystal.CanCollide = false
    crystal.CanQuery = false
end

local function spawnResource(definition: any, x: number, z: number)
    local node = makePart(definition.Name, Vector3.new(3.5, 4, 3.5), Vector3.new(x, 1.5, z), definition.Color, definition.Material, nodes)
    node.Shape = definition.Shape
    node:SetAttribute("ResourceItem", definition.Item)
    node:SetAttribute("AmountMin", definition.AmountMin)
    node:SetAttribute("AmountMax", definition.AmountMax)
    node:SetAttribute("Available", true)

    if definition.Item == "Wood" then
        node.Size = Vector3.new(3, 9, 3)
        node.Position = Vector3.new(x, 4, z)
        node.Shape = Enum.PartType.Cylinder
        node.CFrame = CFrame.new(x, 4, z) * CFrame.Angles(0, 0, math.rad(90))
        local canopy = makePart("Driftwood Canopy", Vector3.new(8, 8, 8), Vector3.new(x, 9, z), Color3.fromRGB(72, 133, 106), Enum.Material.Grass, world)
        canopy.Shape = Enum.PartType.Ball
        canopy.CanCollide = false
        canopy.CanQuery = false
    elseif definition.Item == "IonShard" then
        node.Size = Vector3.new(3, 5, 3)
        node.Position = Vector3.new(x, 2, z)
        node.Material = Enum.Material.Neon
    elseif definition.Item == "Mireglass" then
        node.Size = Vector3.new(5, 4, 5)
    elseif definition.Item == "CinderOre" then
        node.Size = Vector3.new(5, 4, 5)
    elseif definition.Item == "AuralithBloom" then
        node.Size = Vector3.new(4, 6, 4)
    end

    local prompt = Instance.new("ProximityPrompt")
    prompt.ActionText = "Gather"
    prompt.ObjectText = definition.Name
    prompt.HoldDuration = 0.65
    prompt.MaxActivationDistance = 12
    prompt.RequiresLineOfSight = false
    prompt.Parent = node
end

-- Shardfall has its own starter resource set.
for index = 1, 70 do
    local definition = GameConfig.Resources[((index - 1) % 6) + 1]
    local angle = rng:NextNumber(0, math.pi * 2)
    local radius = rng:NextNumber(28, 150)
    spawnResource(definition, math.cos(angle) * radius, math.sin(angle) * radius)
end

-- Each frontier biome has its own signature material.
for index = 1, 18 do
    local angle = rng:NextNumber(0, math.pi * 2)
    local radius = rng:NextNumber(30, 125)
    spawnResource(GameConfig.Resources[7], 500 + math.cos(angle) * radius, math.sin(angle) * radius)
    spawnResource(GameConfig.Resources[8], -500 + math.cos(angle) * radius, math.sin(angle) * radius)
    spawnResource(GameConfig.Resources[9], math.cos(angle) * radius, 500 + math.sin(angle) * radius)
end

print("[IonCore] Shardfall and frontier regions generated.")
