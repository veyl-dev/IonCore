--!strict
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local PathfindingService = game:GetService("PathfindingService")

local SPAWN_COUNT = 11
local RESPAWN_SECONDS = 40
local AGGRO_RANGE = 65
local ATTACK_RANGE = 5
local ATTACK_DAMAGE = 10
local ATTACK_COOLDOWN = 2.2

local world = Workspace:WaitForChild("IonCoreWorld", 30)
if not world then
    warn("[IonCore] Creature system could not find the world.")
    return
end

local creatureFolder = world:FindFirstChild("Wildlife") or Instance.new("Folder")
creatureFolder.Name = "Wildlife"
creatureFolder.Parent = world

local spawnPoints = {
    Vector3.new(65, 3, 42),
    Vector3.new(-72, 3, 58),
    Vector3.new(94, 3, -55),
    Vector3.new(-88, 3, -72),
    Vector3.new(125, 3, 20),
    Vector3.new(500, 3, 55),
    Vector3.new(545, 3, -65),
    Vector3.new(-500, 3, 55),
    Vector3.new(-545, 3, -65),
    Vector3.new(55, 3, 500),
    Vector3.new(-65, 3, 545),
}

local function nearestTarget(position: Vector3): (Player?, number)
    local selected: Player? = nil
    local bestDistance = AGGRO_RANGE
    for _, player in ipairs(Players:GetPlayers()) do
        local character = player.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if root and humanoid and humanoid.Health > 0 then
            local distance = (root.Position - position).Magnitude
            if distance < bestDistance then
                selected = player
                bestDistance = distance
            end
        end
    end
    return selected, bestDistance
end

local function makeCreature(spawnPosition: Vector3)
    local model = Instance.new("Model")
    model.Name = "Riftmaw"
    model:SetAttribute("CreatureType", "Riftmaw")

    local root = Instance.new("Part")
    root.Name = "HumanoidRootPart"
    root.Size = Vector3.new(3.5, 2.5, 5)
    root.Position = spawnPosition
    root.Color = Color3.fromRGB(42, 55, 66)
    root.Material = Enum.Material.Slate
    root.Anchored = false
    root.CanCollide = true
    root.Parent = model

    local shell = Instance.new("Part")
    shell.Name = "GlassbackShell"
    shell.Shape = Enum.PartType.Ball
    shell.Size = Vector3.new(4.5, 3.2, 4.8)
    shell.Position = spawnPosition + Vector3.new(0, 1.1, 0)
    shell.Color = Color3.fromRGB(61, 135, 148)
    shell.Material = Enum.Material.Glass
    shell.Transparency = 0.18
    shell.CanCollide = false
    shell.Massless = true
    shell.Parent = model

    local eye = Instance.new("Part")
    eye.Name = "IonEye"
    eye.Shape = Enum.PartType.Ball
    eye.Size = Vector3.new(0.65, 0.65, 0.65)
    eye.Position = spawnPosition + Vector3.new(0, 0.6, -2.15)
    eye.Color = Color3.fromRGB(90, 231, 255)
    eye.Material = Enum.Material.Neon
    eye.CanCollide = false
    eye.Massless = true
    eye.Parent = model

    local shellWeld = Instance.new("WeldConstraint")
    shellWeld.Part0 = root
    shellWeld.Part1 = shell
    shellWeld.Parent = root

    local eyeWeld = Instance.new("WeldConstraint")
    eyeWeld.Part0 = root
    eyeWeld.Part1 = eye
    eyeWeld.Parent = root

    local humanoid = Instance.new("Humanoid")
    humanoid.Name = "Humanoid"
    humanoid.MaxHealth = 80
    humanoid.Health = 80
    humanoid.WalkSpeed = 11
    humanoid.DisplayName = "Riftmaw"
    humanoid.Parent = model

    model.PrimaryPart = root
    model.Parent = creatureFolder
    root:SetNetworkOwner(nil)

    local alive = true
    local lastAttack = 0
    local lastPath = 0
    local currentTarget: Player? = nil

    humanoid.Died:Connect(function()
        alive = false
        task.delay(3, function()
            if model.Parent then model:Destroy() end
        end)
        task.delay(RESPAWN_SECONDS, function()
            if creatureFolder.Parent then
                makeCreature(spawnPosition)
            end
        end)
    end)

    task.spawn(function()
        while alive and model.Parent and humanoid.Health > 0 do
            local target, distance = nearestTarget(root.Position)
            currentTarget = target

            if target and target.Character then
                local targetRoot = target.Character:FindFirstChild("HumanoidRootPart")
                local targetHumanoid = target.Character:FindFirstChildOfClass("Humanoid")
                if targetRoot and targetHumanoid and targetHumanoid.Health > 0 then
                    if distance <= ATTACK_RANGE then
                        humanoid:MoveTo(root.Position)
                        if os.clock() - lastAttack >= ATTACK_COOLDOWN then
                            lastAttack = os.clock()
                            targetHumanoid:TakeDamage(ATTACK_DAMAGE)
                        end
                    elseif os.clock() - lastPath >= 1.2 then
                        lastPath = os.clock()
                        local path = PathfindingService:CreatePath({
                            AgentRadius = 2.5,
                            AgentHeight = 4,
                            AgentCanJump = true,
                        })
                        local ok = pcall(function()
                            path:ComputeAsync(root.Position, targetRoot.Position)
                        end)
                        if ok and path.Status == Enum.PathStatus.Success then
                            local waypoints = path:GetWaypoints()
                            local nextWaypoint = waypoints[math.min(2, #waypoints)]
                            if nextWaypoint then
                                if nextWaypoint.Action == Enum.PathWaypointAction.Jump then
                                    humanoid.Jump = true
                                end
                                humanoid:MoveTo(nextWaypoint.Position)
                            end
                        else
                            humanoid:MoveTo(targetRoot.Position)
                        end
                    end
                end
            else
                currentTarget = nil
            end

            task.wait(0.35)
        end
    end)

    return model
end

for index = 1, SPAWN_COUNT do
    makeCreature(spawnPoints[index])
end

print("[IonCore] Riftmaw wildlife initialized.")
