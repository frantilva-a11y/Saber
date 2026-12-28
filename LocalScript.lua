-- BielBlox Saber | StarterPlayer > StarterPlayerScripts
-- Painel simples para ligar/desligar o sabre.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local remote = ReplicatedStorage:WaitForChild("BielBloxSabreRemote")

local gui = Instance.new("ScreenGui")
gui.Name = "BielBloxSabrePanel"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local panel = Instance.new("Frame")
panel.Name = "Painel"
panel.Size = UDim2.fromOffset(220, 112)
panel.Position = UDim2.new(0, 14, 0.48, 0)
panel.BackgroundColor3 = Color3.fromRGB(19, 23, 34)
panel.BorderSizePixel = 0
panel.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = panel

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(65, 155, 255)
stroke.Thickness = 1.5
stroke.Parent = panel

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -16, 0, 32)
title.Position = UDim2.fromOffset(8, 5)
title.BackgroundTransparency = 1
title.Text = "⚔ BIELBLOX SABRE"
title.TextColor3 = Color3.fromRGB(170, 215, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 15
title.Parent = panel

local button = Instance.new("TextButton")
button.Size = UDim2.new(1, -20, 0, 42)
button.Position = UDim2.fromOffset(10, 42)
button.BackgroundColor3 = Color3.fromRGB(35, 105, 190)
button.Text = "LIGAR / DESLIGAR"
button.TextColor3 = Color3.new(1, 1, 1)
button.Font = Enum.Font.GothamBold
button.TextSize = 14
button.Parent = panel

local buttonCorner = Instance.new("UICorner")
buttonCorner.CornerRadius = UDim.new(0, 8)
buttonCorner.Parent = button

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -12, 0, 20)
status.Position = UDim2.fromOffset(6, 87)
status.BackgroundTransparency = 1
status.Text = "Status: desligado"
status.TextColor3 = Color3.fromRGB(190, 195, 205)
status.Font = Enum.Font.Gotham
status.TextSize = 11
status.Parent = panel

button.Activated:Connect(function()
    remote:FireServer("Toggle")
end)

remote.OnClientEvent:Connect(function(action, enabled)
    if action == "State" then
        status.Text = enabled and "Status: LIGADO" or "Status: desligado"
        status.TextColor3 = enabled
            and Color3.fromRGB(100, 200, 255)
            or Color3.fromRGB(190, 195, 205)
    end
end)
