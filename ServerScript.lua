-- BielBlox Saber | ServerScriptService
-- Cria um sabre de luz replicado para todos os jogadores.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local remote = ReplicatedStorage:FindFirstChild("BielBloxSabreRemote")
if not remote then
    remote = Instance.new("RemoteEvent")
    remote.Name = "BielBloxSabreRemote"
    remote.Parent = ReplicatedStorage
end

local TOOL_NAME = "Sabre de Luz"
local DAMAGE = 25
local HIT_COOLDOWN = 0.7

local function weld(part, base)
    local w = Instance.new("WeldConstraint")
    w.Part0 = base
    w.Part1 = part
    w.Parent = base
end

local function makePart(parent, name, size, color, material, offset, shape, transparency)
    local p = Instance.new("Part")
    p.Name = name
    p.Size = size
    p.Color = color
    p.Material = material
    p.Shape = shape or Enum.PartType.Block
    p.Anchored = false
    p.CanCollide = false
    p.CanTouch = false
    p.Massless = true
    p.Transparency = transparency or 0
    p.CFrame = parent.CFrame * offset
    p.Parent = parent.Parent
    weld(p, parent)
    return p
end

local function createSabre(player)
    local backpack = player:WaitForChild("Backpack")
    if backpack:FindFirstChild(TOOL_NAME) then return end

    local tool = Instance.new("Tool")
    tool.Name = TOOL_NAME
    tool.RequiresHandle = true
    tool.CanBeDropped = false
    tool.ToolTip = "Clique para ligar/desligar a lâmina"
    tool.Parent = backpack

    local handle = Instance.new("Part")
    handle.Name = "Handle"
    handle.Size = Vector3.new(0.42, 1.65, 0.42)
    handle.Color = Color3.fromRGB(145, 112, 65)
    handle.Material = Enum.Material.Metal
    handle.Shape = Enum.PartType.Cylinder
    handle.CanCollide = false
    handle.Massless = true
    handle.Parent = tool

    -- A orientação do cabo fica alinhada ao eixo Y da Tool.
    handle.CFrame = CFrame.new(0, 0, 0) * CFrame.Angles(0, 0, math.rad(90))

    -- Acessórios metálicos do cabo.
    makePart(handle, "Base dourada", Vector3.new(0.5, 0.16, 0.5),
        Color3.fromRGB(218, 170, 78), Enum.Material.Metal,
        CFrame.new(0, -0.72, 0), Enum.PartType.Cylinder)

    makePart(handle, "Anel inferior", Vector3.new(0.48, 0.10, 0.48),
        Color3.fromRGB(235, 205, 130), Enum.Material.Metal,
        CFrame.new(0, -0.55, 0), Enum.PartType.Cylinder)

    makePart(handle, "Empunhadura escura", Vector3.new(0.44, 0.72, 0.44),
        Color3.fromRGB(35, 29, 24), Enum.Material.Slate,
        CFrame.new(0, -0.05, 0), Enum.PartType.Cylinder)

    for i = 1, 5 do
        makePart(handle, "Ranhura " .. i, Vector3.new(0.455, 0.045, 0.455),
            Color3.fromRGB(190, 145, 65), Enum.Material.Metal,
            CFrame.new(0, -0.32 + i * 0.12, 0), Enum.PartType.Cylinder)
    end

    makePart(handle, "Anel do emissor", Vector3.new(0.62, 0.18, 0.62),
        Color3.fromRGB(235, 190, 100), Enum.Material.Metal,
        CFrame.new(0, 0.78, 0), Enum.PartType.Cylinder)

    makePart(handle, "Bocal", Vector3.new(0.48, 0.25, 0.48),
        Color3.fromRGB(65, 68, 73), Enum.Material.Metal,
        CFrame.new(0, 0.94, 0), Enum.PartType.Cylinder)

    makePart(handle, "Botão vermelho", Vector3.new(0.13, 0.13, 0.08),
        Color3.fromRGB(220, 35, 25), Enum.Material.Neon,
        CFrame.new(0.22, 0.35, 0), Enum.PartType.Ball)

    -- Lâmina: núcleo branco e brilho azul ao redor.
    local glow = makePart(handle, "Brilho azul", Vector3.new(0.31, 5.7, 0.31),
        Color3.fromRGB(50, 155, 255), Enum.Material.Neon,
        CFrame.new(0, 3.85, 0), Enum.PartType.Cylinder, 1)
    glow.CanTouch = true

    local core = makePart(handle, "Núcleo branco", Vector3.new(0.15, 5.65, 0.15),
        Color3.fromRGB(245, 250, 255), Enum.Material.Neon,
        CFrame.new(0, 3.85, 0), Enum.PartType.Cylinder, 1)
    core.CanTouch = true

    local light = Instance.new("PointLight")
    light.Name = "Luz da lâmina"
    light.Color = Color3.fromRGB(90, 175, 255)
    light.Brightness = 2.5
    light.Range = 14
    light.Enabled = false
    light.Parent = core

    local sparks = Instance.new("ParticleEmitter")
    sparks.Name = "Faíscas"
    sparks.Enabled = false
    sparks.Rate = 18
    sparks.Lifetime = NumberRange.new(0.15, 0.35)
    sparks.Speed = NumberRange.new(2, 6)
    sparks.SpreadAngle = Vector2.new(180, 180)
    sparks.Color = ColorSequence.new(Color3.fromRGB(100, 190, 255))
    sparks.Parent = core

    local active = false
    local hitTimes = {}

    local function setActive(value)
        active = value
        glow.Transparency = value and 0.35 or 1
        core.Transparency = value and 0 or 1
        light.Enabled = value
        sparks.Enabled = value
        remote:FireClient(player, "State", active)
    end

    local function toggle()
        if tool.Parent ~= player.Character then return end
        setActive(not active)
    end

    tool.Activated:Connect(toggle)

    remote.OnServerEvent:Connect(function(sender, action)
        if sender ~= player or action ~= "Toggle" then return end
        if tool.Parent ~= player.Character then return end
        toggle()
    end)

    core.Touched:Connect(function(hit)
        if not active then return end
        local character = hit:FindFirstAncestorOfClass("Model")
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if not humanoid or character == player.Character then return end

        local now = os.clock()
        if hitTimes[humanoid] and now - hitTimes[humanoid] < HIT_COOLDOWN then
            return
        end
        hitTimes[humanoid] = now
        humanoid:TakeDamage(DAMAGE)
    end)

    tool.Unequipped:Connect(function()
        if active then setActive(false) end
    end)
end

Players.PlayerAdded:Connect(createSabre)
for _, player in ipairs(Players:GetPlayers()) do
    task.spawn(createSabre, player)
end
