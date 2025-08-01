-- Variables
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()

local aimbotEnabled = false
local wallhackEnabled = false
local guiVisible = true

-- Create GUI
local ScreenGui = Instance.new("ScreenGui", game:GetService("CoreGui"))
ScreenGui.Name = "0xencrypted"

local mainFrame = Instance.new("Frame", ScreenGui)
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 200, 0, 120)
mainFrame.Position = UDim2.new(0.5, -100, 0.5, -60)
mainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Draggable = true

local title = Instance.new("TextLabel", mainFrame)
title.Size = UDim2.new(1, 0, 0, 25)
title.BackgroundTransparency = 1
title.Text = "0xencrypted"
title.TextColor3 = Color3.new(1,1,1)
title.Font = Enum.Font.SourceSansBold
title.TextSize = 20

local function createButton(name, pos, parent)
    local btn = Instance.new("TextButton", parent)
    btn.Name = name
    btn.Size = UDim2.new(0, 80, 0, 30)
    btn.Position = pos
    btn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    btn.TextColor3 = Color3.new(1,1,1)
    btn.Font = Enum.Font.SourceSans
    btn.TextSize = 18
    btn.Text = name
    return btn
end

local aimbotBtn = createButton("Aimbot Off", UDim2.new(0, 10, 0, 40), mainFrame)
local wallhackBtn = createButton("Wallhack Off", UDim2.new(0, 110, 0, 40), mainFrame)

local exitBtn = Instance.new("TextButton", mainFrame)
exitBtn.Size = UDim2.new(0, 25, 0, 25)
exitBtn.Position = UDim2.new(1, -30, 0, 2)
exitBtn.BackgroundColor3 = Color3.fromRGB(150, 0, 0)
exitBtn.TextColor3 = Color3.new(1,1,1)
exitBtn.Text = "X"
exitBtn.Font = Enum.Font.SourceSansBold
exitBtn.TextSize = 20

-- Small circle button when minimized
local circleBtn = Instance.new("TextButton", ScreenGui)
circleBtn.Size = UDim2.new(0, 40, 0, 40)
circleBtn.Position = UDim2.new(1, -50, 0, 10)
circleBtn.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
circleBtn.BorderSizePixel = 0
circleBtn.Text = "0x"
circleBtn.TextColor3 = Color3.new(1,1,1)
circleBtn.Font = Enum.Font.SourceSansBold
circleBtn.TextSize = 18
circleBtn.Visible = false

-- Toggle GUI visibility functions
local function minimizeGUI()
    guiVisible = false
    mainFrame.Visible = false
    circleBtn.Visible = true
end

local function maximizeGUI()
    guiVisible = true
    mainFrame.Visible = true
    circleBtn.Visible = false
end

exitBtn.MouseButton1Click:Connect(minimizeGUI)
circleBtn.MouseButton1Click:Connect(maximizeGUI)

-- Toggle aimbot
aimbotBtn.MouseButton1Click:Connect(function()
    aimbotEnabled = not aimbotEnabled
    if aimbotEnabled then
        aimbotBtn.Text = "Aimbot On"
    else
        aimbotBtn.Text = "Aimbot Off"
    end
end)

-- Toggle wallhack
wallhackBtn.MouseButton1Click:Connect(function()
    wallhackEnabled = not wallhackEnabled
    if wallhackEnabled then
        wallhackBtn.Text = "Wallhack On"
    else
        wallhackBtn.Text = "Wallhack Off"
        -- Reset transparency for all players when turning off
        for _, player in pairs(Players:GetPlayers()) do
            if player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
                for _, part in pairs(player.Character:GetChildren()) do
                    if part:IsA("BasePart") then
                        part.Transparency = 0
                        part.LocalTransparencyModifier = 0
                    end
                end
            end
        end
    end
end)

-- Wallhack logic
RunService.RenderStepped:Connect(function()
    if wallhackEnabled then
        for _, player in pairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
                local localTeam = LocalPlayer.Team
                local playerTeam = player.Team
                if localTeam ~= playerTeam then
                    for _, part in pairs(player.Character:GetChildren()) do
                        if part:IsA("BasePart") then
                            part.LocalTransparencyModifier = 0.7 -- make semi-transparent through walls
                        end
                    end
                else
                    for _, part in pairs(player.Character:GetChildren()) do
                        if part:IsA("BasePart") then
                            part.LocalTransparencyModifier = 0
                        end
                    end
                end
            end
        end
    end
end)

-- Aimbot + autofire logic
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local autofireEnabled = true -- always auto fire when aimbot on

RunService.RenderStepped:Connect(function()
    if not aimbotEnabled then return end

    local closestDist = math.huge
    local targetPart = nil
    local targetPlayer = nil

    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("Head") and player.Character:FindFirstChild("Humanoid") and player.Character.Humanoid.Health > 0 then
            local localTeam = LocalPlayer.Team
            local playerTeam = player.Team
            if localTeam ~= playerTeam then
                local headPos = player.Character.Head.Position
                local screenPos, onScreen = workspace.CurrentCamera:WorldToViewportPoint(headPos)
                if onScreen then
                    local mousePos = Vector2.new(Mouse.X, Mouse.Y)
                    local dist = (Vector2.new(screenPos.X, screenPos.Y) - mousePos).Magnitude
                    if dist < closestDist and dist < 100 then
                        closestDist = dist
                        targetPart = player.Character.Head
                        targetPlayer = player
                    end
                end
            end
        end
    end

    if targetPart then
        local camera = workspace.CurrentCamera
        camera.CFrame = CFrame.new(camera.CFrame.Position, targetPart.Position)

        if autofireEnabled then
            -- Note: Actual mouse click is not possible inside Roblox scripts, so this is just a placeholder
            print("Auto fire triggered on " .. targetPlayer.Name)
        end
    end
end)
