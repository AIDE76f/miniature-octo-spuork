-- الخدمات الأساسية المطلوبة
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- 1. إنشاء الواجهة الأساسية (ScreenGui)
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "SpeedBoostGUI"
screenGui.ResetOnSpawn = false -- منع اختفاء الواجهة عند الموت
screenGui.Parent = playerGui

-- 2. إطار الواجهة الرئيسي (Main Frame)
local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 250, 0, 130)
mainFrame.Position = UDim2.new(0.5, -125, 0.5, -65)
mainFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 30) -- لون داكن عصري
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Parent = screenGui

-- إضافة حواف دائرية للإطار
local frameCorner = Instance.new("UICorner")
frameCorner.CornerRadius = UDim.new(0, 12)
frameCorner.Parent = mainFrame

-- 3. عنوان الواجهة (Title Label)
local titleLabel = Instance.new("TextLabel")
titleLabel.Name = "Title"
titleLabel.Size = UDim2.new(1, 0, 0, 40)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "⚡ مسرع اللاعب"
titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextSize = 18
titleLabel.Parent = mainFrame

-- 4. زر التفعيل (Toggle Button)
local toggleButton = Instance.new("TextButton")
toggleButton.Name = "ToggleButton"
toggleButton.Size = UDim2.new(0, 160, 0, 45)
toggleButton.Position = UDim2.new(0.5, -80, 0.55, -10)
toggleButton.BackgroundColor3 = Color3.fromRGB(0, 170, 255) -- أزرق فاتح
toggleButton.Text = "تفعيل (2x)"
toggleButton.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleButton.Font = Enum.Font.GothamSemibold
toggleButton.TextSize = 16
toggleButton.AutoButtonColor = false -- لتعطيل اللون الافتراضي عند الضغط واستخدام الأنميشن الخاص بنا
toggleButton.Parent = mainFrame

local buttonCorner = Instance.new("UICorner")
buttonCorner.CornerRadius = UDim.new(0, 8)
buttonCorner.Parent = toggleButton

-- 5. إعدادات السرعة ومتغيرات التحكم
local isSpeedBoosted = false
local defaultSpeed = 16
local boostedSpeed = defaultSpeed * 2

-- 6. دالة تغيير السرعة وتغيير شكل الزر
local function toggleSpeed()
    local character = player.Character or player.CharacterAdded:Wait()
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    
    if humanoid then
        isSpeedBoosted = not isSpeedBoosted
        
        -- إعداد الأنميشن (Tween) لتغيير اللون بسلاسة
        local tweenInfo = TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        local goalColor = {}
        
        if isSpeedBoosted then
            humanoid.WalkSpeed = boostedSpeed
            toggleButton.Text = "إلغاء (1x)"
            goalColor.BackgroundColor3 = Color3.fromRGB(255, 75, 75) -- لون أحمر عند التفعيل للإشارة إلى الإيقاف
        else
            humanoid.WalkSpeed = defaultSpeed
            toggleButton.Text = "تفعيل (2x)"
            goalColor.BackgroundColor3 = Color3.fromRGB(0, 170, 255) -- العودة للون الأزرق
        end
        
        -- تشغيل الأنميشن
        local colorTween = TweenService:Create(toggleButton, tweenInfo, goalColor)
        colorTween:Play()
    end
end

-- 7. دالة لجعل الواجهة قابلة للسحب باستخدام الماوس أو اللمس
local function makeDraggable(guiObject)
    local dragging, dragInput, dragStart, startPos
    
    guiObject.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = guiObject.Position
            
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)
    
    guiObject.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)
    
    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            guiObject.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
end

-- 8. التأكد من تطبيق السرعة حتى بعد موت اللاعب وإعادة ترسبنه
player.CharacterAdded:Connect(function(character)
    local humanoid = character:WaitForChild("Humanoid", 5)
    if humanoid and isSpeedBoosted then
        humanoid.WalkSpeed = boostedSpeed
    end
end)

-- 9. ربط الوظائف
toggleButton.MouseButton1Click:Connect(toggleSpeed)
makeDraggable(mainFrame)
