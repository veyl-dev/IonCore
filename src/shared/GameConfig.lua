--!strict
local GameConfig = {}

GameConfig.DataStoreName = "IonCore_PlayerData_v1"
GameConfig.SaveInterval = 90
GameConfig.MaxResourceDistance = 22
GameConfig.ResourceRespawnSeconds = 45

GameConfig.Stats = {
    MaxHealth = 100,
    MaxHunger = 100,
    MaxThirst = 100,
    HungerDrainPerTick = 0.45,
    ThirstDrainPerTick = 0.7,
    SurvivalTickSeconds = 8,
}

GameConfig.Items = {
    Wood = { DisplayName = "Driftwood", StackLimit = 99 },
    Stone = { DisplayName = "Basalt Shard", StackLimit = 99 },
    IonShard = { DisplayName = "Ion Shard", StackLimit = 99 },
    Fiber = { DisplayName = "Vine Fiber", StackLimit = 99 },
    Berries = { DisplayName = "Glowberries", StackLimit = 20 },
    StoneTool = { DisplayName = "Flint Edge", StackLimit = 1 },
    IonTorch = { DisplayName = "Ion Lantern", StackLimit = 10 },
    FieldMeal = { DisplayName = "Field Meal", StackLimit = 10 },
    Water = { DisplayName = "Spring Water", StackLimit = 10 },
    Mireglass = { DisplayName = "Mireglass", StackLimit = 99 },
    CinderOre = { DisplayName = "Cinder Ore", StackLimit = 99 },
    AuralithBloom = { DisplayName = "Auralith Bloom", StackLimit = 99 },
}

GameConfig.Recipes = {
    StoneTool = {
        DisplayName = "Flint Edge",
        Description = "A basic tool for surviving the wilds.",
        Ingredients = { Stone = 3, Wood = 2, Fiber = 1 },
        Output = 1,
    },
    IonTorch = {
        DisplayName = "Ion Lantern",
        Description = "A portable light powered by condensed energy.",
        Ingredients = { Wood = 2, IonShard = 2, Fiber = 1 },
        Output = 1,
    },
    FieldMeal = {
        DisplayName = "Field Meal",
        Description = "Restores hunger when consumed.",
        Ingredients = { Berries = 3, Fiber = 1 },
        Output = 1,
    },
}

GameConfig.Buildables = {
    Foundation = {
        DisplayName = "Field Foundation",
        Size = Vector3.new(12, 1, 12),
        Color = Color3.fromRGB(111, 125, 119),
        Material = Enum.Material.Slate,
        Cost = { Wood = 8, Stone = 4 },
    },
    Wall = {
        DisplayName = "Field Wall",
        Size = Vector3.new(12, 10, 1),
        Color = Color3.fromRGB(117, 91, 68),
        Material = Enum.Material.WoodPlanks,
        Cost = { Wood = 10, Fiber = 2 },
    },
    Beacon = {
        DisplayName = "Ion Beacon",
        Size = Vector3.new(3, 8, 3),
        Color = Color3.fromRGB(65, 220, 255),
        Material = Enum.Material.Neon,
        Cost = { Wood = 4, IonShard = 3 },
    },
}

GameConfig.Resources = {
    { Item = "Wood", Name = "Driftwood Tree", AmountMin = 2, AmountMax = 4, Color = Color3.fromRGB(113, 91, 70), Material = Enum.Material.Wood, Shape = Enum.PartType.Cylinder },
    { Item = "Stone", Name = "Basalt Deposit", AmountMin = 2, AmountMax = 4, Color = Color3.fromRGB(94, 105, 119), Material = Enum.Material.Slate, Shape = Enum.PartType.Block },
    { Item = "IonShard", Name = "Ion Outcrop", AmountMin = 1, AmountMax = 3, Color = Color3.fromRGB(65, 220, 255), Material = Enum.Material.Neon, Shape = Enum.PartType.Block },
    { Item = "Fiber", Name = "Vine Cluster", AmountMin = 2, AmountMax = 4, Color = Color3.fromRGB(90, 155, 105), Material = Enum.Material.Grass, Shape = Enum.PartType.Ball },
    { Item = "Berries", Name = "Glowberry Bush", AmountMin = 1, AmountMax = 3, Color = Color3.fromRGB(185, 91, 255), Material = Enum.Material.Neon, Shape = Enum.PartType.Ball },
    { Item = "Water", Name = "Condensation Bloom", AmountMin = 1, AmountMax = 2, Color = Color3.fromRGB(82, 190, 226), Material = Enum.Material.Glass, Shape = Enum.PartType.Ball },
    { Item = "Mireglass", Name = "Mireglass Cluster", AmountMin = 2, AmountMax = 4, Color = Color3.fromRGB(83, 185, 153), Material = Enum.Material.Glass, Shape = Enum.PartType.Ball },
    { Item = "CinderOre", Name = "Cinder Ore Seam", AmountMin = 2, AmountMax = 4, Color = Color3.fromRGB(239, 104, 63), Material = Enum.Material.Neon, Shape = Enum.PartType.Block },
    { Item = "AuralithBloom", Name = "Auralith Bloom", AmountMin = 1, AmountMax = 3, Color = Color3.fromRGB(128, 226, 214), Material = Enum.Material.Neon, Shape = Enum.PartType.Ball },
}

return GameConfig
