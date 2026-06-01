-- ANTI-BAT ULTRA LÉGER - NE RESET PAS
-- Seulement velocity spoof, rien qui touche à la tête ou rotation

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer

-- ===== COULEURS =====
local C_MAIN_BG = Color3.fromRGB(10, 12, 10)
local C_CARD_BG = Color3.fromRGB(15, 26, 20)
local C_NEON_GREEN = Color3.fromRGB(0, 220, 90)
local C_TEXT_WHITE = Color3.fromRGB(255, 255, 255)
local C_TEXT_GRAY = Color3.fromRGB(130, 130, 130)
local C_TOGGLE_OFF = Color3.fromRGB(28, 28, 30)

-- ===== VARIABLES =====
local antiBatEnabled = false
local antiBatConnection = nil
local SPOOF_RANGE = 1500  -- Puissance modérée

-- ===== FONCTIONS =====
local function getHRP()
    local char = player.Character
    return char and char:FindFirstChild("HumanoidRootPart")
end

-- ===== DÉSACTIVE LES SCRIPTS DANS LES ITEMS =====
local function killItemScripts()
    local char = player.Character
    if not char then return end
    
    for _, tool in ipairs(char:GetChildren()) do
        if tool:IsA("Tool") then
            for _, script in ipairs(tool:GetDescendants()) do
                if script:IsA("Script") or script:IsA("LocalScript") then
                    pcall(function()
                        script.Disabled = true
                    end)
                end
            end
        end
    end
end

-- ===== ANTI-BAT (RIEN QUE LA VELOCITY) =====
local function startAntiBat()
    if antiBatConnection then return end
    antiBatEnabled = true
    
    killItemScripts()
    
    antiBatConnection = RunService.RenderStepped:Connect(function()
        if not antiBatEnabled then return end
        
        local hrp = getHRP()
        if not hrp then return end
        
        killItemScripts()
        
        -- Seulement la velocity, rien d'autre
        local realVelocity = hrp.AssemblyLinearVelocity
        
        local fakeVelocity = Vector3.new(
            math.random(-SPOOF_RANGE, SPOOF_RANGE),
            realVelocity.Y,
            math.random(-SPOOF_RANGE, SPOOF_RANGE)
        )
        
        hrp.AssemblyLinearVelocity = fakeVelocity
        hrp.AssemblyLinearVelocity = realVelocity  -- Restauration immédiate
    end)
    
    print("✅ Anti-Bat ACTIVÉ (version légère)")
end

local function stopAntiBat()
    antiBatEnabled = false
    if antiBatConnection then
        antiBatConnection:Disconnect()
        antiBatConnection = nil
    end
    print("❌ Anti-Bat DÉSACTIVÉ")
end

-- ===== UI =====
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "AntiBat_Light"
ScreenGui.ResetOnSpawn = false
pcall(function() ScreenGui.Parent = CoreGui end)
if not ScreenGui.Parent then ScreenGui.Parent = player.PlayerGui end

local mainFrame = Instance.new("Frame", ScreenGui)
mainFrame.Size = UDim2.new(0, 310, 0, 135)
mainFrame.Position = UDim2.new(0.5, -155, 0.4, -67)
mainFrame.BackgroundColor3 = C_MAIN_BG
mainFrame.BorderSizePixel = 0
Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 6)

-- Draggable
local dragging, dragInput, dragStart, startPos
mainFrame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = mainFrame.Position
    end
end)
mainFrame.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        local delta = input.Position - dragStart
        mainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)
mainFrame.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

local titleLabel = Instance.new("TextLabel", mainFrame)
titleLabel.Size = UDim2.new(0.8, 0, 0, 35)
titleLabel.Position = UDim2.new(0, 14, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "Ⓞⓤⓢⓢⓐⓜⓐ ANTI-BAT"
titleLabel.TextColor3 = C_TEXT_WHITE
titleLabel.Font = Enum.Font.GothamMedium
titleLabel.TextSize = 14
titleLabel.TextXAlignment = Enum.TextXAlignment.Left

local topDot = Instance.new("Frame", mainFrame)
topDot.Size = UDim2.new(0, 8, 0, 8)
topDot.Position = UDim2.new(1, -20, 0, 14)
topDot.BackgroundColor3 = C_NEON_GREEN
topDot.BorderSizePixel = 0
Instance.new("UICorner", topDot).CornerRadius = UDim.new(1, 0)

local cardFrame = Instance.new("Frame", mainFrame)
cardFrame.Size = UDim2.new(1, -24, 0, 75)
cardFrame.Position = UDim2.new(0, 12, 0, 42)
cardFrame.BackgroundColor3 = C_CARD_BG
cardFrame.BorderSizePixel = 0
Instance.new("UICorner", cardFrame).CornerRadius = UDim.new(0, 10)

local cardStroke = Instance.new("UIStroke", cardFrame)
cardStroke.Color = C_NEON_GREEN
cardStroke.Thickness = 1.5

local labelAntiBat = Instance.new("TextLabel", cardFrame)
labelAntiBat.Size = UDim2.new(0.6, 0, 0, 25)
labelAntiBat.Position = UDim2.new(0, 16, 0, 14)
labelAntiBat.BackgroundTransparency = 1
labelAntiBat.Text = "Anti Bat"
labelAntiBat.TextColor3 = C_TEXT_WHITE
labelAntiBat.Font = Enum.Font.GothamBold
labelAntiBat.TextSize = 18
labelAntiBat.TextXAlignment = Enum.TextXAlignment.Left

local statusLabel = Instance.new("TextLabel", cardFrame)
statusLabel.Size = UDim2.new(0.6, 0, 0, 20)
statusLabel.Position = UDim2.new(0, 16, 0, 39)
statusLabel.BackgroundTransparency = 1
statusLabel.Text = "INACTIVE"
statusLabel.TextColor3 = C_TEXT_GRAY
statusLabel.Font = Enum.Font.GothamBold
statusLabel.TextSize = 12
statusLabel.TextXAlignment = Enum.TextXAlignment.Left

local toggleTrack = Instance.new("Frame", cardFrame)
toggleTrack.Size = UDim2.new(0, 46, 0, 24)
toggleTrack.Position = UDim2.new(1, -62, 0.5, -12)
toggleTrack.BackgroundColor3 = C_TOGGLE_OFF
toggleTrack.BorderSizePixel = 0
Instance.new("UICorner", toggleTrack).CornerRadius = UDim.new(1, 0)

local toggleThumb = Instance.new("Frame", toggleTrack)
toggleThumb.Size = UDim2.new(0, 18, 0, 18)
toggleThumb.Position = UDim2.new(0, 3, 0.5, -9)
toggleThumb.BackgroundColor3 = C_TEXT_WHITE
toggleThumb.BorderSizePixel = 0
Instance.new("UICorner", toggleThumb).CornerRadius = UDim.new(1, 0)

local clickBtn = Instance.new("TextButton", toggleTrack)
clickBtn.Size = UDim2.new(1, 0, 1, 0)
clickBtn.BackgroundTransparency = 1
clickBtn.Text = ""

clickBtn.MouseButton1Click:Connect(function()
    if not antiBatEnabled then
        startAntiBat()
        statusLabel.Text = "ACTIVE"
        statusLabel.TextColor3 = C_NEON_GREEN
        TweenService:Create(toggleTrack, TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(10, 45, 25)}):Play()
        TweenService:Create(toggleThumb, TweenInfo.new(0.15), {Position = UDim2.new(1, -21, 0.5, -9)}):Play()
    else
        stopAntiBat()
        statusLabel.Text = "INACTIVE"
        statusLabel.TextColor3 = C_TEXT_GRAY
        TweenService:Create(toggleTrack, TweenInfo.new(0.15), {BackgroundColor3 = C_TOGGLE_OFF}):Play()
        TweenService:Create(toggleThumb, TweenInfo.new(0.15), {Position = UDim2.new(0, 3, 0.5, -9)}):Play()
    end
end)

print("✅ Anti-Bat léger chargé - Ne reset pas")
print("👉 Active PUIS prend le brainrot")
