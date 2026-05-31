--[[
    Mobile Speed Controller Pro
    تطوير: Assistant AI
    المميزات: مقاوم للموت + تحكم سلس + واجهة سوداء
]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer

-- متغيرات السرعة
local currentSpeed = 16 -- السرعة الافتراضية لروبلوكس
local isScriptEnabled = true

-- 1. إنشاء الشاشة
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "SpeedControlGui"
screenGui.ResetOnSpawn = false -- لا يختفي عند الموت
screenGui.Parent = player:WaitForChild("PlayerGui")

-- 2. الإطار الرئيسي (أسود صغير)
local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 180, 0, 130)
mainFrame.Position = UDim2.new(0.5, -90, 0.4, 0)
mainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Parent = screenGui

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 15)
mainCorner.Parent = mainFrame

-- عنوان الواجهة
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 30)
title.BackgroundTransparency = 1
title.Text = "SPEED HUB"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 14
title.Parent = mainFrame

-- 3. عرض السرعة الحالية
local speedDisplay = Instance.new("TextLabel")
speedDisplay.Size = UDim2.new(1, 0, 0, 40)
speedDisplay.Position = UDim2.new(0, 0, 0.25, 0)
speedDisplay.BackgroundTransparency = 1
speedDisplay.Text = "Speed: " .. currentSpeed
speedDisplay.TextColor3 = Color3.fromRGB(0, 255, 150) -- لون أخضر مضيء
speedDisplay.Font = Enum.Font.GothamBold
speedDisplay.TextSize = 22
speedDisplay.Parent = mainFrame

-- 4. زر الزيادة (+) أخضر
local plusBtn = Instance.new("TextButton")
plusBtn.Text = "+"
plusBtn.Size = UDim2.new(0, 50, 0, 40)
plusBtn.Position = UDim2.new(0.6, 0, 0.6, 0)
plusBtn.BackgroundColor3 = Color3.fromRGB(46, 204, 113)
plusBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
plusBtn.Font = Enum.Font.GothamBold
plusBtn.TextSize = 25
plusBtn.Parent = mainFrame

local plusCorner = Instance.new("UICorner")
plusCorner.CornerRadius = UDim.new(0, 8)
plusCorner.Parent = plusBtn

-- 5. زر النقصان (-) أحمر/برتقالي
local minusBtn = Instance.new("TextButton")
minusBtn.Text = "-"
minusBtn.Size = UDim2.new(0, 50, 0, 40)
minusBtn.Position = UDim2.new(0.1, 0, 0.6, 0)
minusBtn.BackgroundColor3 = Color3.fromRGB(231, 76, 60)
minusBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
minusBtn.Font = Enum.Font.GothamBold
minusBtn.TextSize = 25
minusBtn.Parent = mainFrame

local minusCorner = Instance.new("UICorner")
minusCorner.CornerRadius = UDim.new(0, 8)
minusCorner.Parent = minusBtn

-- 6. وظيفة تحديث السرعة
local function applySpeed()
    local character = player.Character
    if character then
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if humanoid then
            humanoid.WalkSpeed = currentSpeed
        end
    end
    speedDisplay.Text = "Speed: " .. currentSpeed
end

plusBtn.MouseButton1Click:Connect(function()
    currentSpeed = currentSpeed + 5
    applySpeed()
end)

minusBtn.MouseButton1Click:Connect(function()
    if currentSpeed > 0 then
        currentSpeed = currentSpeed - 5
        applySpeed()
    end
end)

-- 7. التأكد من بقاء السرعة ثابتة (حتى بعد الموت أو تغيرها من الماب)
RunService.Stepped:Connect(function()
    if isScriptEnabled then
        local character = player.Character
        if character then
            local humanoid = character:FindFirstChildOfClass("Humanoid")
            if humanoid and humanoid.WalkSpeed ~= currentSpeed then
                humanoid.WalkSpeed = currentSpeed
            end
        end
    end
end)

-- 8. زر إغلاق صغير (X)
local close = Instance.new("TextButton")
close.Size = UDim2.new(0, 20, 0, 20)
close.Position = UDim2.new(1, -25, 0, 5)
close.BackgroundTransparency = 1
close.Text = "✕"
close.TextColor3 = Color3.fromRGB(255, 100, 100)
close.TextSize = 16
close.Parent = mainFrame

close.MouseButton1Click:Connect(function()
    isScriptEnabled = false
    screenGui:Destroy()
end)

-- 9. برمجة السحب (Drag) للهاتف
local dragging, dragInput, dragStart, startPos

local function update(input)
    local delta = input.Position - dragStart
    mainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
end

mainFrame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = mainFrame.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

mainFrame.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        update(input)
    end
end)
