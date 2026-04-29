-- 🐊 CROCO HUB - BRAINROT STEALER 🐊
-- By Croco | discord.gg/bES4cJPgqc

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local CoreGui = game:GetService("CoreGui")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local rootpart = character:WaitForChild("HumanoidRootPart")

-- ========================================
-- SETTINGS
-- ========================================

local settings = {
    -- Movement
    fly = false,
    flySpeed = 50,
    noclip = false,
    speed = false,
    walkSpeed = 16,
    infiniteJump = false,
    
    -- Teleport
    basePosition = nil,
    
    -- Misc
    antiAFK = false
}

local connections = {}
local flyConnection = nil

-- ========================================
-- NOTIFICATION
-- ========================================

local function notify(title, text)
    game:GetService("StarterGui"):SetCore("SendNotification", {
        Title = "🐊 " .. title;
        Text = text;
        Duration = 3;
    })
end

-- ========================================
-- FIND BASE
-- ========================================

local function findBase()
    -- Chercher la base du joueur
    for _, obj in pairs(Workspace:GetChildren()) do
        if obj:IsA("Model") then
            local name = obj.Name:lower()
            if name:find("base") or name:find("plot") or name:find(player.Name:lower()) then
                return obj
            end
        end
    end
    
    -- Sinon utiliser position actuelle
    return nil
end

-- ========================================
-- FLY SYSTEM
-- ========================================

local function startFly()
    if flyConnection then
        flyConnection:Disconnect()
    end
    
    local bodyVelocity = Instance.new("BodyVelocity")
    bodyVelocity.MaxForce = Vector3.new(9e9, 9e9, 9e9)
    bodyVelocity.Velocity = Vector3.zero
    bodyVelocity.Parent = rootpart
    
    local bodyGyro = Instance.new("BodyGyro")
    bodyGyro.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
    bodyGyro.P = 10000
    bodyGyro.D = 500
    bodyGyro.Parent = rootpart
    
    flyConnection = RunService.Heartbeat:Connect(function()
        if not settings.fly then return end
        
        local cam = workspace.CurrentCamera
        local moveDir = Vector3.zero
        
        -- WASD movement
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then
            moveDir = moveDir + cam.CFrame.LookVector
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then
            moveDir = moveDir - cam.CFrame.LookVector
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then
            moveDir = moveDir - cam.CFrame.RightVector
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then
            moveDir = moveDir + cam.CFrame.RightVector
        end
        
        -- Space / Shift for up/down
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
            moveDir = moveDir + Vector3.new(0, 1, 0)
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
            moveDir = moveDir - Vector3.new(0, 1, 0)
        end
        
        -- Apply velocity
        if moveDir.Magnitude > 0 then
            bodyVelocity.Velocity = moveDir.Unit * settings.flySpeed
        else
            bodyVelocity.Velocity = Vector3.zero
        end
        
        bodyGyro.CFrame = cam.CFrame
    end)
end

local function stopFly()
    if flyConnection then
        flyConnection:Disconnect()
        flyConnection = nil
    end
    
    if rootpart:FindFirstChild("BodyVelocity") then
        rootpart.BodyVelocity:Destroy()
    end
    if rootpart:FindFirstChild("BodyGyro") then
        rootpart.BodyGyro:Destroy()
    end
end

-- ========================================
-- TELEPORT
-- ========================================

local function saveBase()
    settings.basePosition = rootpart.CFrame
    notify("Base Saved", "Position sauvegardée! (F pour TP)")
end

local function tpToBase()
    if settings.basePosition then
        rootpart.CFrame = settings.basePosition
        notify("TP Base", "Téléporté!")
    else
        notify("Erreur", "Sauvegarde ta base d'abord!")
    end
end

-- ========================================
-- NOCLIP
-- ========================================

local function updateNoclip()
    if settings.noclip and character then
        for _, part in pairs(character:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = false
            end
        end
    end
end

-- ========================================
-- GUI
-- ========================================

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "CrocoHubBrainrot"
ScreenGui.ResetOnSpawn = false
ScreenGui.DisplayOrder = 999999

pcall(function()
    ScreenGui.Parent = gethui and gethui() or CoreGui
end)

local Main = Instance.new("Frame")
Main.Size = UDim2.new(0, 320, 0, 400)
Main.Position = UDim2.new(0.5, -160, 0.5, -200)
Main.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
Main.BorderSizePixel = 0
Main.Active = true
Main.Draggable = true
Main.Parent = ScreenGui

Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 12)

local Stroke = Instance.new("UIStroke", Main)
Stroke.Color = Color3.fromRGB(40, 200, 80)
Stroke.Thickness = 3

-- Title
local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 55)
Title.BackgroundColor3 = Color3.fromRGB(40, 200, 80)
Title.BorderSizePixel = 0
Title.Parent = Main

Instance.new("UICorner", Title).CornerRadius = UDim.new(0, 12)

local TitleFix = Instance.new("Frame", Title)
TitleFix.Size = UDim2.new(1, 0, 0, 28)
TitleFix.Position = UDim2.new(0, 0, 1, -28)
TitleFix.BackgroundColor3 = Color3.fromRGB(40, 200, 80)
TitleFix.BorderSizePixel = 0

local TitleText = Instance.new("TextLabel", Title)
TitleText.Size = UDim2.new(1, -50, 0, 30)
TitleText.Position = UDim2.new(0, 15, 0, 8)
TitleText.BackgroundTransparency = 1
TitleText.Text = "🐊 CROCO HUB"
TitleText.Font = Enum.Font.GothamBold
TitleText.TextSize = 20
TitleText.TextColor3 = Color3.fromRGB(255, 255, 255)
TitleText.TextXAlignment = Enum.TextXAlignment.Left

local Subtitle = Instance.new("TextLabel", Title)
Subtitle.Size = UDim2.new(1, -50, 0, 15)
Subtitle.Position = UDim2.new(0, 15, 0, 38)
Subtitle.BackgroundTransparency = 1
Subtitle.Text = "Brainrot Stealer | By Croco"
Subtitle.Font = Enum.Font.Gotham
Subtitle.TextSize = 11
Subtitle.TextColor3 = Color3.fromRGB(255, 255, 255)
Subtitle.TextTransparency = 0.4
Subtitle.TextXAlignment = Enum.TextXAlignment.Left

-- Close
local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 35, 0, 35)
CloseBtn.Position = UDim2.new(1, -42, 0, 10)
CloseBtn.BackgroundColor3 = Color3.fromRGB(255, 60, 60)
CloseBtn.Text = "X"
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 18
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.Parent = Main

Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 8)

CloseBtn.MouseButton1Click:Connect(function()
    ScreenGui:Destroy()
end)

-- Content
local Content = Instance.new("ScrollingFrame")
Content.Size = UDim2.new(1, -20, 1, -75)
Content.Position = UDim2.new(0, 10, 0, 65)
Content.BackgroundTransparency = 1
Content.BorderSizePixel = 0
Content.ScrollBarThickness = 4
Content.ScrollBarImageColor3 = Color3.fromRGB(40, 200, 80)
Content.CanvasSize = UDim2.new(0, 0, 0, 0)
Content.Parent = Main

local List = Instance.new("UIListLayout", Content)
List.Padding = UDim.new(0, 8)
List.SortOrder = Enum.SortOrder.LayoutOrder

List:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    Content.CanvasSize = UDim2.new(0, 0, 0, List.AbsoluteContentSize.Y + 10)
end)

-- ========================================
-- UI COMPONENTS
-- ========================================

local function createLabel(text)
    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(1, 0, 0, 25)
    Label.BackgroundTransparency = 1
    Label.Text = text
    Label.Font = Enum.Font.GothamBold
    Label.TextSize = 13
    Label.TextColor3 = Color3.fromRGB(40, 200, 80)
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = Content
end

local function createToggle(text, callback)
    local Toggle = Instance.new("Frame")
    Toggle.Size = UDim2.new(1, 0, 0, 40)
    Toggle.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
    Toggle.BorderSizePixel = 0
    Toggle.Parent = Content
    
    Instance.new("UICorner", Toggle).CornerRadius = UDim.new(0, 8)
    
    local Label = Instance.new("TextLabel", Toggle)
    Label.Size = UDim2.new(1, -55, 1, 0)
    Label.Position = UDim2.new(0, 10, 0, 0)
    Label.BackgroundTransparency = 1
    Label.Text = text
    Label.Font = Enum.Font.GothamBold
    Label.TextSize = 14
    Label.TextColor3 = Color3.fromRGB(255, 255, 255)
    Label.TextXAlignment = Enum.TextXAlignment.Left
    
    local Btn = Instance.new("TextButton", Toggle)
    Btn.Size = UDim2.new(0, 40, 0, 20)
    Btn.Position = UDim2.new(1, -48, 0.5, -10)
    Btn.BackgroundColor3 = Color3.fromRGB(50, 50, 55)
    Btn.Text = ""
    Btn.AutoButtonColor = false
    
    Instance.new("UICorner", Btn).CornerRadius = UDim.new(1, 0)
    
    local Circle = Instance.new("Frame", Btn)
    Circle.Size = UDim2.new(0, 16, 0, 16)
    Circle.Position = UDim2.new(0, 2, 0.5, -8)
    Circle.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    Circle.BorderSizePixel = 0
    
    Instance.new("UICorner", Circle).CornerRadius = UDim.new(1, 0)
    
    local enabled = false
    
    Btn.MouseButton1Click:Connect(function()
        enabled = not enabled
        callback(enabled)
        
        TweenService:Create(Btn, TweenInfo.new(0.2), {
            BackgroundColor3 = enabled and Color3.fromRGB(40, 200, 80) or Color3.fromRGB(50, 50, 55)
        }):Play()
        
        TweenService:Create(Circle, TweenInfo.new(0.2), {
            Position = enabled and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8)
        }):Play()
    end)
end

local function createButton(text, callback)
    local Btn = Instance.new("TextButton")
    Btn.Size = UDim2.new(1, 0, 0, 40)
    Btn.BackgroundColor3 = Color3.fromRGB(40, 200, 80)
    Btn.Text = text
    Btn.Font = Enum.Font.GothamBold
    Btn.TextSize = 14
    Btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    Btn.AutoButtonColor = false
    Btn.BorderSizePixel = 0
    Btn.Parent = Content
    
    Instance.new("UICorner", Btn).CornerRadius = UDim.new(0, 8)
    
    Btn.MouseButton1Click:Connect(callback)
end

local function createSlider(text, min, max, default, callback)
    local Slider = Instance.new("Frame")
    Slider.Size = UDim2.new(1, 0, 0, 60)
    Slider.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
    Slider.BorderSizePixel = 0
    Slider.Parent = Content
    
    Instance.new("UICorner", Slider).CornerRadius = UDim.new(0, 8)
    
    local Label = Instance.new("TextLabel", Slider)
    Label.Size = UDim2.new(0.7, 0, 0, 20)
    Label.Position = UDim2.new(0, 10, 0, 8)
    Label.BackgroundTransparency = 1
    Label.Text = text
    Label.Font = Enum.Font.GothamBold
    Label.TextSize = 13
    Label.TextColor3 = Color3.fromRGB(255, 255, 255)
    Label.TextXAlignment = Enum.TextXAlignment.Left
    
    local Value = Instance.new("TextLabel", Slider)
    Value.Size = UDim2.new(0, 50, 0, 20)
    Value.Position = UDim2.new(1, -60, 0, 8)
    Value.BackgroundColor3 = Color3.fromRGB(40, 40, 45)
    Value.Text = tostring(default)
    Value.Font = Enum.Font.GothamBold
    Value.TextSize = 12
    Value.TextColor3 = Color3.fromRGB(40, 200, 80)
    
    Instance.new("UICorner", Value).CornerRadius = UDim.new(0, 5)
    
    local Track = Instance.new("Frame", Slider)
    Track.Size = UDim2.new(1, -20, 0, 5)
    Track.Position = UDim2.new(0, 10, 1, -18)
    Track.BackgroundColor3 = Color3.fromRGB(50, 50, 55)
    Track.BorderSizePixel = 0
    
    Instance.new("UICorner", Track).CornerRadius = UDim.new(1, 0)
    
    local Fill = Instance.new("Frame", Track)
    Fill.Size = UDim2.new((default - min) / (max - min), 0, 1, 0)
    Fill.BackgroundColor3 = Color3.fromRGB(40, 200, 80)
    Fill.BorderSizePixel = 0
    
    Instance.new("UICorner", Fill).CornerRadius = UDim.new(1, 0)
    
    local Thumb = Instance.new("Frame", Track)
    Thumb.Size = UDim2.new(0, 12, 0, 12)
    Thumb.Position = UDim2.new((default - min) / (max - min), -6, 0.5, -6)
    Thumb.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    Thumb.BorderSizePixel = 0
    
    Instance.new("UICorner", Thumb).CornerRadius = UDim.new(1, 0)
    
    local dragging = false
    
    local function update(value)
        value = math.clamp(math.floor(value), min, max)
        local percent = (value - min) / (max - min)
        
        Fill.Size = UDim2.new(percent, 0, 1, 0)
        Thumb.Position = UDim2.new(percent, -6, 0.5, -6)
        Value.Text = tostring(value)
        
        callback(value)
    end
    
    Track.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            local percent = math.clamp((input.Position.X - Track.AbsolutePosition.X) / Track.AbsoluteSize.X, 0, 1)
            update(min + (percent * (max - min)))
        end
    end)
    
    Track.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
    
    UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local percent = math.clamp((input.Position.X - Track.AbsolutePosition.X) / Track.AbsoluteSize.X, 0, 1)
            update(min + (percent * (max - min)))
        end
    end)
end

-- ========================================
-- BUILD UI
-- ========================================

createLabel("━━━ MOVEMENT ━━━")

createToggle("Fly (WASD + Space/Shift)", function(enabled)
    settings.fly = enabled
    if enabled then
        notify("Fly", "Activé!")
        startFly()
    else
        stopFly()
    end
end)

createSlider("Fly Speed", 10, 200, 50, function(value)
    settings.flySpeed = value
end)

createToggle("Noclip", function(enabled)
    settings.noclip = enabled
    if enabled then
        notify("Noclip", "Activé!")
    end
end)

createToggle("Speed", function(enabled)
    settings.speed = enabled
    if enabled then
        humanoid.WalkSpeed = settings.walkSpeed
        notify("Speed", "Activé!")
    else
        humanoid.WalkSpeed = 16
    end
end)

createSlider("Walk Speed", 16, 200, 16, function(value)
    settings.walkSpeed = value
    if settings.speed then
        humanoid.WalkSpeed = value
    end
end)

createToggle("Infinite Jump", function(enabled)
    settings.infiniteJump = enabled
end)

createLabel("━━━ TELEPORT ━━━")

createButton("📍 Save Base Position", function()
    saveBase()
end)

createButton("🏠 TP to Base (F)", function()
    tpToBase()
end)

createLabel("━━━ MISC ━━━")

createToggle("Anti-AFK", function(enabled)
    settings.antiAFK = enabled
end)

createButton("🔄 Respawn", function()
    character:BreakJoints()
    notify("Respawn", "Respawning...")
end)

createLabel("━━━ CREDITS ━━━")

createButton("📋 Copy Discord", function()
    setclipboard("https://discord.gg/bES4cJPgqc")
    notify("Discord", "Lien copié!")
end)

-- ========================================
-- KEYBINDS
-- ========================================

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    
    -- F pour TP base
    if input.KeyCode == Enum.KeyCode.F then
        tpToBase()
    end
end)

-- ========================================
-- LOOPS
-- ========================================

RunService.Stepped:Connect(function()
    updateNoclip()
end)

UserInputService.JumpRequest:Connect(function()
    if settings.infiniteJump and humanoid then
        humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
    end
end)

RunService.Heartbeat:Connect(function()
    if settings.antiAFK then
        local vu = game:GetService("VirtualUser")
        vu:CaptureController()
        vu:ClickButton2(Vector2.new())
    end
    
    if settings.speed and humanoid then
        humanoid.WalkSpeed = settings.walkSpeed
    end
end)

player.CharacterAdded:Connect(function(char)
    character = char
    humanoid = char:WaitForChild("Humanoid")
    rootpart = char:WaitForChild("HumanoidRootPart")
end)

-- ========================================
-- INIT
-- ========================================

notify("Croco Hub", "Brainrot Stealer loaded!")

print("━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
print("🐊 CROCO HUB - BRAINROT STEALER")
print("By Croco")
print("━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
print("")
print("✨ Features:")
print("• Fly (WASD + Space/Shift)")
print("• Noclip")
print("• Speed")
print("• Infinite Jump")
print("• TP Base (F)")
print("• Anti-AFK")
print("")
print("📌 Discord: discord.gg/bES4cJPgqc")
print("━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
