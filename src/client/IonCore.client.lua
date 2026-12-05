--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Debris = game:GetService("Debris")
local GuiService = game:GetService("GuiService")

local player = Players.LocalPlayer
local GameConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("GameConfig"))
local playerGui = player:WaitForChild("PlayerGui")
local remotes = ReplicatedStorage:WaitForChild("IonCoreRemotes")
local stateUpdate = remotes:WaitForChild("StateUpdate") :: RemoteEvent
local craftRequest = remotes:WaitForChild("CraftRequest") :: RemoteEvent
local useItemRequest = remotes:WaitForChild("UseItemRequest") :: RemoteEvent
local buildRequest = remotes:WaitForChild("BuildRequest") :: RemoteEvent
local buildFeedback = remotes:WaitForChild("BuildFeedback") :: RemoteEvent
local attackRequest = remotes:WaitForChild("AttackRequest") :: RemoteEvent
local lanternRequest = remotes:WaitForChild("LanternRequest") :: RemoteEvent
local resonanceRequest = remotes:WaitForChild("ResonanceRequest") :: RemoteEvent
local resonanceResult = remotes:WaitForChild("ResonanceResult") :: RemoteEvent
local dialogueEvent = remotes:WaitForChild("DialogueEvent") :: RemoteEvent
local questRequest = remotes:WaitForChild("QuestRequest") :: RemoteEvent
local getState = remotes:WaitForChild("GetState") :: RemoteFunction

local gui = Instance.new("ScreenGui")
gui.Name = "IonCoreHUD"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = false
gui.Parent = playerGui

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

local questTracker = makeLabel(gui, "QuestTracker", "FIND EIRA VENN", UDim2.fromOffset(230, 48), UDim2.new(0, 14, 0, 150))
questTracker.TextXAlignment = Enum.TextXAlignment.Left
questTracker.TextYAlignment = Enum.TextYAlignment.Top
questTracker.Font = Enum.Font.GothamMedium
questTracker.TextSize = 12

local inventoryPanel = Instance.new("Frame")
inventoryPanel.Name = "InventoryPanel"
inventoryPanel.AnchorPoint = Vector2.new(1, 0)
inventoryPanel.Position = UDim2.new(1, -14, 0, 14)
inventoryPanel.Size = UDim2.fromOffset(230, 360)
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
inventoryText.Size = UDim2.new(1, -24, 0, 120)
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
    button.Position = UDim2.fromOffset(10, 170 + (index - 1) * 30)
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
eatButton.Position = UDim2.fromOffset(10, 262)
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
drinkButton.Position = UDim2.fromOffset(10, 292)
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

local berriesButton = Instance.new("TextButton")
berriesButton.Name = "UseGlowberries"
berriesButton.Size = UDim2.new(1, -20, 0, 27)
berriesButton.Position = UDim2.fromOffset(10, 322)
berriesButton.BackgroundColor3 = Color3.fromRGB(101, 61, 120)
berriesButton.TextColor3 = Color3.fromRGB(251, 237, 255)
berriesButton.Font = Enum.Font.GothamBold
berriesButton.TextSize = 11
berriesButton.Text = "USE  GLOWBERRIES"
berriesButton.Parent = inventoryPanel
Instance.new("UICorner", berriesButton).CornerRadius = UDim.new(0, 7)
berriesButton.Activated:Connect(function()
    useItemRequest:FireServer("Berries")
end)

local buildPanel = Instance.new("Frame")
buildPanel.Name = "BuildPanel"
buildPanel.Size = UDim2.fromOffset(190, 158)
buildPanel.Position = UDim2.new(0, 14, 1, -172)
buildPanel.BackgroundColor3 = Color3.fromRGB(15, 27, 37)
buildPanel.BackgroundTransparency = 0.08
buildPanel.Visible = false
buildPanel.Parent = gui
Instance.new("UICorner", buildPanel).CornerRadius = UDim.new(0, 10)

local buildTitle = makeLabel(buildPanel, "BuildTitle", "FIELD CONSTRUCTION", UDim2.new(1, -12, 0, 26), UDim2.fromOffset(6, 5))
buildTitle.BackgroundTransparency = 1
buildTitle.Font = Enum.Font.GothamBold
buildTitle.TextSize = 11

local selectedBuild: string? = nil
local buildStatus = makeLabel(gui, "BuildStatus", "", UDim2.fromOffset(260, 30), UDim2.new(0.5, -130, 1, -46))
buildStatus.Visible = false
buildStatus.TextSize = 12

local function makeBuildButton(label: string, buildType: string, y: number)
    local button = Instance.new("TextButton")
    button.Name = "Build" .. buildType
    button.Size = UDim2.new(1, -12, 0, 28)
    button.Position = UDim2.fromOffset(6, y)
    button.BackgroundColor3 = Color3.fromRGB(32, 91, 111)
    button.TextColor3 = Color3.fromRGB(240, 250, 250)
    button.Font = Enum.Font.GothamMedium
    button.TextSize = 11
    button.Text = label
    button.Parent = buildPanel
    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 6)
    button.Activated:Connect(function()
        selectedBuild = buildType
        buildStatus.Text = "Selected " .. label .. " — tap ground to place."
        buildStatus.Visible = true
    end)
end

makeBuildButton("FOUNDATION  •  8W / 4S", "Foundation", 36)
makeBuildButton("WALL  •  10W / 2F", "Wall", 68)
makeBuildButton("ION BEACON  •  4W / 3I", "Beacon", 100)

local buildToggle = Instance.new("TextButton")
buildToggle.Name = "BuildToggle"
buildToggle.Size = UDim2.fromOffset(112, 36)
buildToggle.Position = UDim2.new(0, 14, 1, -54)
buildToggle.BackgroundColor3 = Color3.fromRGB(27, 104, 124)
buildToggle.TextColor3 = Color3.fromRGB(245, 252, 255)
buildToggle.Font = Enum.Font.GothamBold
buildToggle.TextSize = 12
buildToggle.Text = "BUILD  [B]"
buildToggle.Parent = gui
Instance.new("UICorner", buildToggle).CornerRadius = UDim.new(0, 8)
buildToggle.Activated:Connect(function()
    buildPanel.Visible = not buildPanel.Visible
    if not buildPanel.Visible then selectedBuild = nil end
end)

local removeButton = Instance.new("TextButton")
removeButton.Name = "RemoveStructure"
removeButton.Size = UDim2.fromOffset(112, 30)
removeButton.Position = UDim2.new(0, 14, 1, -90)
removeButton.BackgroundColor3 = Color3.fromRGB(106, 62, 58)
removeButton.TextColor3 = Color3.fromRGB(255, 240, 235)
removeButton.Font = Enum.Font.GothamBold
removeButton.TextSize = 11
removeButton.Text = "REMOVE MODE"
removeButton.Visible = true
removeButton.Parent = gui
Instance.new("UICorner", removeButton).CornerRadius = UDim.new(0, 8)

local dialoguePanel = Instance.new("Frame")
dialoguePanel.Name = "DialoguePanel"
dialoguePanel.AnchorPoint = Vector2.new(0.5, 1)
dialoguePanel.Position = UDim2.new(0.5, 0, 1, -78)
dialoguePanel.Size = UDim2.fromOffset(410, 154)
dialoguePanel.BackgroundColor3 = Color3.fromRGB(13, 26, 36)
dialoguePanel.BackgroundTransparency = 0.04
dialoguePanel.Visible = false
dialoguePanel.Parent = gui
Instance.new("UICorner", dialoguePanel).CornerRadius = UDim.new(0, 12)

local dialogueName = makeLabel(dialoguePanel, "Speaker", "EIRA VENN", UDim2.new(1, -54, 0, 26), UDim2.fromOffset(12, 8))
dialogueName.BackgroundTransparency = 1
dialogueName.TextColor3 = Color3.fromRGB(123, 222, 238)
dialogueName.Font = Enum.Font.GothamBold
dialogueName.TextXAlignment = Enum.TextXAlignment.Left

local dialogueText = Instance.new("TextLabel")
dialogueText.Name = "DialogueText"
dialogueText.Position = UDim2.fromOffset(12, 36)
dialogueText.Size = UDim2.new(1, -24, 0, 66)
dialogueText.BackgroundTransparency = 1
dialogueText.TextColor3 = Color3.fromRGB(231, 241, 242)
dialogueText.TextWrapped = true
dialogueText.TextXAlignment = Enum.TextXAlignment.Left
dialogueText.TextYAlignment = Enum.TextYAlignment.Top
dialogueText.Font = Enum.Font.Gotham
dialogueText.TextSize = 13
dialogueText.Parent = dialoguePanel

local closeDialogue = Instance.new("TextButton")
closeDialogue.Name = "CloseDialogue"
closeDialogue.Size = UDim2.fromOffset(30, 26)
closeDialogue.Position = UDim2.new(1, -38, 0, 7)
closeDialogue.BackgroundColor3 = Color3.fromRGB(52, 69, 78)
closeDialogue.TextColor3 = Color3.fromRGB(255, 255, 255)
closeDialogue.Text = "X"
closeDialogue.Font = Enum.Font.GothamBold
closeDialogue.TextSize = 12
closeDialogue.Parent = dialoguePanel
Instance.new("UICorner", closeDialogue).CornerRadius = UDim.new(0, 6)
closeDialogue.Activated:Connect(function()
    dialoguePanel.Visible = false
end)

local questAction = Instance.new("TextButton")
questAction.Name = "QuestAction"
questAction.Size = UDim2.new(1, -24, 0, 30)
questAction.Position = UDim2.new(0, 12, 1, -38)
questAction.BackgroundColor3 = Color3.fromRGB(32, 105, 122)
questAction.TextColor3 = Color3.fromRGB(240, 250, 250)
questAction.Font = Enum.Font.GothamBold
questAction.TextSize = 11
questAction.Text = "ACCEPT FIRST EXPEDITION"
questAction.Parent = dialoguePanel
Instance.new("UICorner", questAction).CornerRadius = UDim.new(0, 7)
questAction.Activated:Connect(function()
    questRequest:FireServer()
end)

dialogueEvent.OnClientEvent:Connect(function(speaker: string, message: string, questStage: number?)
    dialogueName.Text = string.upper(speaker)
    dialogueText.Text = message
    local stage = questStage or 0
    questAction.Visible = true
    questAction.Active = stage < 4
    questAction.AutoButtonColor = stage < 4
    if stage == 0 then
        questAction.Text = "ACCEPT FIRST EXPEDITION"
    elseif stage == 1 then
        questAction.Text = "CHECK / TURN IN SUPPLIES"
    elseif stage == 2 then
        questAction.Text = "START FRONTIER SURVEY"
    elseif stage == 3 then
        questAction.Text = "TURN IN FRONTIER SAMPLES"
    else
        questAction.Text = "EXPEDITIONS COMPLETE"
    end
    dialoguePanel.Visible = true
end)

local attackButton = Instance.new("TextButton")
attackButton.Name = "AttackButton"
attackButton.Size = UDim2.fromOffset(104, 52)
attackButton.AnchorPoint = Vector2.new(1, 1)
attackButton.Position = UDim2.new(1, -18, 1, -24)
attackButton.BackgroundColor3 = Color3.fromRGB(136, 66, 59)
attackButton.TextColor3 = Color3.fromRGB(255, 244, 239)
attackButton.Font = Enum.Font.GothamBold
attackButton.TextSize = 14
attackButton.Text = "STRIKE  [F]"
attackButton.Parent = gui
Instance.new("UICorner", attackButton).CornerRadius = UDim.new(0, 12)
attackButton.Activated:Connect(function()
    attackRequest:FireServer()
end)

local lanternButton = Instance.new("TextButton")
lanternButton.Name = "LanternButton"
lanternButton.Size = UDim2.fromOffset(104, 38)
lanternButton.AnchorPoint = Vector2.new(1, 1)
lanternButton.Position = UDim2.new(1, -18, 1, -84)
lanternButton.BackgroundColor3 = Color3.fromRGB(36, 108, 124)
lanternButton.TextColor3 = Color3.fromRGB(235, 251, 255)
lanternButton.Font = Enum.Font.GothamBold
lanternButton.TextSize = 11
lanternButton.Text = "ION LANTERN"
lanternButton.Parent = gui
Instance.new("UICorner", lanternButton).CornerRadius = UDim.new(0, 10)
lanternButton.Activated:Connect(function()
    lanternRequest:FireServer()
end)

local resonanceButton = Instance.new("TextButton")
resonanceButton.Name = "ResonanceButton"
resonanceButton.Size = UDim2.fromOffset(104, 34)
resonanceButton.AnchorPoint = Vector2.new(1, 1)
resonanceButton.Position = UDim2.new(1, -18, 1, -132)
resonanceButton.BackgroundColor3 = Color3.fromRGB(66, 83, 139)
resonanceButton.TextColor3 = Color3.fromRGB(242, 244, 255)
resonanceButton.Font = Enum.Font.GothamBold
resonanceButton.TextSize = 11
resonanceButton.Text = "RESONATE  [R]"
resonanceButton.Parent = gui
Instance.new("UICorner", resonanceButton).CornerRadius = UDim.new(0, 10)
resonanceButton.Activated:Connect(function()
    resonanceRequest:FireServer()
end)

resonanceResult.OnClientEvent:Connect(function(ok: boolean, message: string, nodes: {Instance})
    buildStatus.Text = message
    buildStatus.Visible = true
    buildStatus.TextColor3 = ok and Color3.fromRGB(140, 236, 255) or Color3.fromRGB(255, 174, 155)
    if ok then
        for _, node in ipairs(nodes) do
            if node and node:IsA("BasePart") and node.Parent then
                local highlight = Instance.new("Highlight")
                highlight.Name = "ResonanceReveal"
                highlight.Adornee = node
                highlight.FillColor = Color3.fromRGB(76, 224, 255)
                highlight.OutlineColor = Color3.fromRGB(202, 249, 255)
                highlight.FillTransparency = 0.72
                highlight.OutlineTransparency = 0.05
                highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                highlight.Parent = workspace
                Debris:AddItem(highlight, 5)
            end
        end
    end
    task.delay(3, function()
        if buildStatus.Parent then
            buildStatus.Visible = false
            buildStatus.TextColor3 = Color3.fromRGB(224, 244, 247)
        end
    end)
end)

local removeMode = false
removeButton.Activated:Connect(function()
    removeMode = not removeMode
    buildPanel.Visible = removeMode or buildPanel.Visible
    selectedBuild = nil
    removeButton.Text = removeMode and "REMOVE: ON" or "REMOVE MODE"
    buildStatus.Text = removeMode and "Tap one of your structures to remove it." or "Removal mode off."
    buildStatus.Visible = true
end)

buildFeedback.OnClientEvent:Connect(function(ok: boolean, message: string)
    buildStatus.Text = message
    buildStatus.Visible = true
    buildStatus.TextColor3 = ok and Color3.fromRGB(148, 245, 188) or Color3.fromRGB(255, 174, 155)
    task.delay(3, function()
        if buildStatus.Parent then
            buildStatus.Visible = false
            buildStatus.TextColor3 = Color3.fromRGB(224, 244, 247)
        end
    end)
end)

local function tryBuildAt(screenPosition: Vector2)
    if not buildPanel.Visible or (not selectedBuild and not removeMode) then return end
    local inset = GuiService:GetGuiInset()
    local viewportPosition = screenPosition - inset
    local guiObjects = playerGui:GetGuiObjectsAtPosition(viewportPosition.X, viewportPosition.Y)
    if #guiObjects > 0 then return end

    local camera = workspace.CurrentCamera
    if not camera then return end
    local ray = camera:ViewportPointToRay(viewportPosition.X, viewportPosition.Y)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    if player.Character then params.FilterDescendantsInstances = { player.Character } end
    local hit = workspace:Raycast(ray.Origin, ray.Direction * 300, params)
    if not hit then
        buildStatus.Text = "Aim at a visible ground location."
        buildStatus.Visible = true
        return
    end
    if removeMode then
        buildRequest:FireServer("Remove", "", hit.Position)
    elseif selectedBuild then
        buildRequest:FireServer("Place", selectedBuild, hit.Position)
    end
end

UserInputService.InputBegan:Connect(function(input, processed)
    if processed then return end
    if input.KeyCode == Enum.KeyCode.B and not UserInputService.TouchEnabled then
        buildPanel.Visible = not buildPanel.Visible
        if not buildPanel.Visible then selectedBuild = nil end
    elseif input.KeyCode == Enum.KeyCode.F and not UserInputService.TouchEnabled then
        attackRequest:FireServer()
    elseif input.KeyCode == Enum.KeyCode.R and not UserInputService.TouchEnabled then
        resonanceRequest:FireServer()
    elseif input.UserInputType == Enum.UserInputType.MouseButton1 then
        tryBuildAt(UserInputService:GetMouseLocation())
    elseif input.UserInputType == Enum.UserInputType.Touch then
        tryBuildAt(Vector2.new(input.Position.X, input.Position.Y))
    end
end)

local function render(data: any)
    if typeof(data) ~= "table" then return end
    hungerLabel.Text = "HUNGER   " .. tostring(math.floor(data.Hunger or 0))
    thirstLabel.Text = "THIRST   " .. tostring(math.floor(data.Thirst or 0))
    local questStage = data.QuestStage or 0
    if questStage == 0 then
        questTracker.Text = "OBJECTIVE\nFind Eira Venn"
    elseif questStage == 1 then
        questTracker.Text = "FIRST EXPEDITION\n5 Driftwood • 3 Basalt • 2 Ion"
    elseif questStage == 2 then
        questTracker.Text = "OBJECTIVE\nReturn to Eira Venn"
    elseif questStage == 3 then
        questTracker.Text = "FRONTIER SURVEY\n2 Mireglass • 2 Cinder Ore • 2 Auralith"
    else
        questTracker.Text = "EXPEDITIONS COMPLETE\nThe frontier is open."
    end
    local lines = {}
    local inventory = data.Inventory or {}
    for item, amount in pairs(inventory) do
        local definition = GameConfig.Items[item]
        local displayName = definition and definition.DisplayName or item
        table.insert(lines, displayName .. "  x" .. tostring(amount))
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
    inventoryPanel.Size = narrow and UDim2.fromOffset(150, 360) or UDim2.fromOffset(230, 360)
    inventoryPanel.Position = narrow and UDim2.new(1, -8, 0, 8) or UDim2.new(1, -14, 0, 14)
    stats.Size = narrow and UDim2.fromOffset(106, 82) or UDim2.fromOffset(210, 82)
    stats.Position = narrow and UDim2.new(0, 8, 0, 54) or UDim2.new(0, 14, 0, 60)
    hungerLabel.TextSize = narrow and 10 or 14
    thirstLabel.TextSize = narrow and 10 or 14
    questTracker.Size = narrow and UDim2.fromOffset(140, 64) or UDim2.fromOffset(230, 48)
    questTracker.Position = narrow and UDim2.new(0, 8, 0, 146) or UDim2.new(0, 14, 0, 150)
    questTracker.TextSize = narrow and 9 or 12
    inventoryTitle.TextSize = narrow and 10 or 14
    inventoryText.TextSize = narrow and 10 or 13
    buildPanel.Position = narrow and UDim2.new(0, 8, 1, -218) or UDim2.new(0, 14, 1, -218)
    buildToggle.Position = narrow and UDim2.new(0, 8, 1, -54) or UDim2.new(0, 14, 1, -54)
    removeButton.Position = narrow and UDim2.new(0, 8, 1, -90) or UDim2.new(0, 14, 1, -90)
    dialoguePanel.Size = narrow and UDim2.new(1, -16, 0, 164) or UDim2.fromOffset(410, 154)
    dialoguePanel.Position = UDim2.new(0.5, 0, 1, narrow and -110 or -78)
    dialogueText.Size = UDim2.new(1, -24, 0, narrow and 76 or 66)
    questAction.TextSize = narrow and 10 or 11
    dialogueText.TextSize = narrow and 12 or 13
    attackButton.Size = narrow and UDim2.fromOffset(88, 46) or UDim2.fromOffset(104, 52)
    attackButton.Position = narrow and UDim2.new(1, -10, 1, -14) or UDim2.new(1, -18, 1, -24)
    lanternButton.Size = narrow and UDim2.fromOffset(88, 34) or UDim2.fromOffset(104, 38)
    lanternButton.Position = narrow and UDim2.new(1, -10, 1, -66) or UDim2.new(1, -18, 1, -84)
    resonanceButton.Size = narrow and UDim2.fromOffset(88, 30) or UDim2.fromOffset(104, 34)
    resonanceButton.Position = narrow and UDim2.new(1, -10, 1, -106) or UDim2.new(1, -18, 1, -132)
    header.Position = narrow and UDim2.new(0, 8, 0, 8) or UDim2.new(0, 14, 0, 14)
    header.Size = narrow and UDim2.fromOffset(112, 38) or UDim2.fromOffset(250, 38)
    header.TextSize = narrow and 10 or 16
end

adaptForScreen()
if workspace.CurrentCamera then
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(adaptForScreen)
end
