--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("IonCoreRemotes")
local stateUpdate = remotes:WaitForChild("StateUpdate") :: RemoteEvent
local craftRequest = remotes:WaitForChild("CraftRequest") :: RemoteEvent
local useItemRequest = remotes:WaitForChild("UseItemRequest") :: RemoteEvent
local getState = remotes:WaitForChild("GetState") :: RemoteFunction

local gui = Instance.new("ScreenGui")
gui.Name = "IonCoreHUD"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = false
gui.Parent = player:WaitForChild("PlayerGui")

local function makeLabel(parent: Instance, name: string, text: string, size: UDim2, position: UDim2): TextLabel
    local label = Instance.new("TextLabel")
    label.Name = name
    label.Size = size
    label.Position = position
    label.BackgroundColor3 = Color3.fromRGB(15, 27, 37)
    label.BackgroundTransparency = 0.12
    label.TextColor3 = Color3.fromRGB(224, 244, 247)
    label.Font = Enum.Font.GothamMedium
    label.TextSize = 14
    label.Text = text
    label.TextWrapped = true
    label.Parent = parent
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 9)
    corner.Parent = label
    return label
end

local header = makeLabel(gui, "Title", "IONCORE  /  SHARDFALL", UDim2.fromOffset(250, 38), UDim2.new(0, 14, 0, 14))
header.TextXAlignment = Enum.TextXAlignment.Left
header.TextSize = 16

local stats = Instance.new("Frame")
stats.Name = "SurvivalStats"
stats.Size = UDim2.fromOffset(210, 82)
stats.Position = UDim2.new(0, 14, 0, 60)
stats.BackgroundTransparency = 1
stats.Parent = gui

local hungerLabel = makeLabel(stats, "Hunger", "HUNGER  100", UDim2.new(1, 0, 0, 34), UDim2.fromOffset(0, 0))
local thirstLabel = makeLabel(stats, "Thirst", "THIRST  100", UDim2.new(1, 0, 0, 34), UDim2.fromOffset(0, 40))

local inventoryPanel = Instance.new("Frame")
inventoryPanel.Name = "InventoryPanel"
inventoryPanel.AnchorPoint = Vector2.new(1, 0)
inventoryPanel.Position = UDim2.new(1, -14, 0, 14)
inventoryPanel.Size = UDim2.fromOffset(230, 300)
inventoryPanel.BackgroundColor3 = Color3.fromRGB(15, 27, 37)
inventoryPanel.BackgroundTransparency = 0.08
inventoryPanel.Parent = gui
Instance.new("UICorner", inventoryPanel).CornerRadius = UDim.new(0, 12)

local inventoryTitle = makeLabel(inventoryPanel, "InventoryTitle", "FIELD INVENTORY", UDim2.new(1, -16, 0, 30), UDim2.fromOffset(8, 8))
inventoryTitle.BackgroundTransparency = 1
inventoryTitle.Font = Enum.Font.GothamBold

local inventoryText = Instance.new("TextLabel")
inventoryText.Name = "InventoryContents"
inventoryText.Position = UDim2.fromOffset(12, 44)
inventoryText.Size = UDim2.new(1, -24, 0, 90)
inventoryText.BackgroundTransparency = 1
inventoryText.TextColor3 = Color3.fromRGB(190, 218, 226)
inventoryText.TextXAlignment = Enum.TextXAlignment.Left
inventoryText.TextYAlignment = Enum.TextYAlignment.Top
inventoryText.Font = Enum.Font.Gotham
inventoryText.TextSize = 13
inventoryText.TextWrapped = true
inventoryText.Parent = inventoryPanel

local recipes = { "StoneTool", "IonTorch", "FieldMeal" }
for index, recipeName in ipairs(recipes) do
    local button = Instance.new("TextButton")
    button.Name = recipeName
    button.Size = UDim2.new(1, -20, 0, 27)
    button.Position = UDim2.fromOffset(10, 140 + (index - 1) * 30)
    button.BackgroundColor3 = Color3.fromRGB(32, 91, 111)
    button.TextColor3 = Color3.fromRGB(240, 250, 250)
    button.Font = Enum.Font.GothamMedium
    button.TextSize = 12
    button.Text = "CRAFT  " .. (recipeName == "StoneTool" and "FLINT EDGE" or recipeName == "IonTorch" and "ION LANTERN" or "FIELD MEAL")
    button.Parent = inventoryPanel
    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 7)
    button.Activated:Connect(function()
        craftRequest:FireServer(recipeName)
    end)
end

local eatButton = Instance.new("TextButton")
eatButton.Name = "EatFieldMeal"
eatButton.Size = UDim2.new(1, -20, 0, 27)
eatButton.Position = UDim2.fromOffset(10, 232)
eatButton.BackgroundColor3 = Color3.fromRGB(111, 91, 47)
eatButton.TextColor3 = Color3.fromRGB(255, 247, 222)
eatButton.Font = Enum.Font.GothamBold
eatButton.TextSize = 12
eatButton.Text = "USE  FIELD MEAL"
eatButton.Parent = inventoryPanel
Instance.new("UICorner", eatButton).CornerRadius = UDim.new(0, 7)
eatButton.Activated:Connect(function()
    useItemRequest:FireServer("FieldMeal")
end)

local drinkButton = Instance.new("TextButton")
drinkButton.Name = "DrinkWater"
drinkButton.Size = UDim2.new(1, -20, 0, 27)
drinkButton.Position = UDim2.fromOffset(10, 262)
drinkButton.BackgroundColor3 = Color3.fromRGB(35, 104, 132)
drinkButton.TextColor3 = Color3.fromRGB(232, 249, 255)
drinkButton.Font = Enum.Font.GothamBold
drinkButton.TextSize = 12
drinkButton.Text = "DRINK  SPRING WATER"
drinkButton.Parent = inventoryPanel
Instance.new("UICorner", drinkButton).CornerRadius = UDim.new(0, 7)
drinkButton.Activated:Connect(function()
    useItemRequest:FireServer("Water")
end)

local function render(data: any)
    if typeof(data) ~= "table" then return end
    hungerLabel.Text = "HUNGER   " .. tostring(math.floor(data.Hunger or 0))
    thirstLabel.Text = "THIRST   " .. tostring(math.floor(data.Thirst or 0))
    local lines = {}
    local inventory = data.Inventory or {}
    for item, amount in pairs(inventory) do
        table.insert(lines, item .. "  x" .. tostring(amount))
    end
    table.sort(lines)
    inventoryText.Text = #lines > 0 and table.concat(lines, "\n") or "Your pack is empty."
end

stateUpdate.OnClientEvent:Connect(render)

local ok, initialState = pcall(function()
    return getState:InvokeServer()
end)
if ok then render(initialState) end

-- Keep the inventory usable on narrow phone screens.
local function adaptForScreen()
    local camera = workspace.CurrentCamera
    if not camera then return end
    local narrow = camera.ViewportSize.X < 700
    inventoryPanel.Size = narrow and UDim2.fromOffset(190, 300) or UDim2.fromOffset(230, 300)
    inventoryPanel.Position = narrow and UDim2.new(1, -8, 0, 8) or UDim2.new(1, -14, 0, 14)
    stats.Position = narrow and UDim2.new(0, 8, 0, 54) or UDim2.new(0, 14, 0, 60)
    header.Position = narrow and UDim2.new(0, 8, 0, 8) or UDim2.new(0, 14, 0, 14)
    header.Size = narrow and UDim2.fromOffset(112, 38) or UDim2.fromOffset(250, 38)
    header.TextSize = narrow and 10 or 16
end

adaptForScreen()
if workspace.CurrentCamera then
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(adaptForScreen)
end
