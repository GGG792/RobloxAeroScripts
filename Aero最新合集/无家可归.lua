local WindUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/Yisan886/Aero/refs/heads/main/ui.lua.txt"))()

WindUI:AddTheme({
    Name = "My Theme",
    Accent = Color3.fromHex("#18181b"),
    Background = Color3.fromHex("#101010"),
    Outline = Color3.fromHex("#FFFFFF"),
    Text = Color3.fromHex("#FFFFFF"),
    Placeholder = Color3.fromHex("#7a7a7a"),
    Button = Color3.fromHex("#52525b"),
    Icon = Color3.fromHex("#a1a1aa"),
})

local Window = WindUI:CreateWindow({
    Title = "Aero      ",
    Folder = "Aero",
    SideBarWidth = 180,
    Background = "https://chaton-images.s3.us-east-2.amazonaws.com/GHn9L9UJLf0XcVNyCpbG72D0rmNmBEWndPkh6CjJNya8GLnWzz1vImvt8wlJSBwv_2700x1519x1393696.jpeg", -- video 
    BackgroundImageTransparency = 0.5,
    OpenButton = {
        Title = "打开脚本",
        CornerRadius = UDim.new(1, 0),
        StrokeThickness = 3,
        Enabled = true,
        Draggable = true,
        OnlyMobile = false,
        Scale = 0.9,
        Color = ColorSequence.new(
            Color3.fromHex("#30FF6A"),
            Color3.fromHex("#e7ff2f")
        ),
    },
    Topbar = {
        Height = 44,
        ButtonsType = "Mac",
    },
})

Window:Tag({
    Title = "V1.03",
    Color = Color3.fromHex("00CED1"),
    Radius = 2,
})

Window:Tag({
    Title = "神不如平",
    Icon = "crown",
    Color = Color3.fromHex("FFD700"),
    Radius = 2,
})

Window:Tag({
    Title = "苏达",
    Icon = "square-chevron-right",
    Color = Color3.fromHex("#30ff6a"),
    Radius = 2,
})

local COLOR_SCHEMES = {
    ["彩虹颜色"] = {ColorSequence.new({
        ColorSequenceKeypoint.new(0,    Color3.fromHex("FF0000")),
        ColorSequenceKeypoint.new(0.16, Color3.fromHex("FFA500")),
        ColorSequenceKeypoint.new(0.33, Color3.fromHex("FFFF00")),
        ColorSequenceKeypoint.new(0.5,  Color3.fromHex("00FF00")),
        ColorSequenceKeypoint.new(0.66, Color3.fromHex("0000FF")),
        ColorSequenceKeypoint.new(0.83, Color3.fromHex("4B0082")),
        ColorSequenceKeypoint.new(1,    Color3.fromHex("EE82EE"))
    }), "palette"},

    ["绿黄渐变"] = {ColorSequence.new({
        ColorSequenceKeypoint.new(0,   Color3.fromHex("30FF6A")),
        ColorSequenceKeypoint.new(0.5, Color3.fromHex("a8ff00")),
        ColorSequenceKeypoint.new(1,   Color3.fromHex("e7ff2f"))
    }), "waves"},
}

local borderAnimation
local animationSpeed = 5

local function createRainbowBorder(window, colorScheme)
    local mainFrame = window.UIElements.Main
    if not mainFrame then return nil end

    local existingStroke = mainFrame:FindFirstChild("RainbowStroke")
    if existingStroke then existingStroke:Destroy() end

    if not mainFrame:FindFirstChildOfClass("UICorner") then
        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 16)
        corner.Parent = mainFrame
    end

    local rainbowStroke = Instance.new("UIStroke")
    rainbowStroke.Name = "RainbowStroke"
    rainbowStroke.Thickness = 2
    rainbowStroke.Color = Color3.new(1, 1, 1)
    rainbowStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    rainbowStroke.LineJoinMode = Enum.LineJoinMode.Round
    rainbowStroke.Parent = mainFrame

    local glowEffect = Instance.new("UIGradient")
    glowEffect.Name = "GlowEffect"
    local schemeData = COLOR_SCHEMES[colorScheme or "彩虹颜色"]
    glowEffect.Color = schemeData and schemeData[1] or COLOR_SCHEMES["彩虹颜色"][1]
    glowEffect.Rotation = 0
    glowEffect.Parent = rainbowStroke

    return rainbowStroke
end

local function startBorderAnimation(window, speed)
    local mainFrame = window.UIElements.Main
    if not mainFrame then return nil end
    local rainbowStroke = mainFrame:FindFirstChild("RainbowStroke")
    if not rainbowStroke then return nil end
    local glowEffect = rainbowStroke:FindFirstChild("GlowEffect")
    if not glowEffect then return nil end

    return game:GetService("RunService").Heartbeat:Connect(function()
        if not rainbowStroke or rainbowStroke.Parent == nil then return end
        glowEffect.Rotation = (tick() * speed * 10) % 360
    end)
end

local rainbowStroke = createRainbowBorder(Window, "彩虹颜色")
if rainbowStroke then
    borderAnimation = startBorderAnimation(Window, animationSpeed)
end

local Lighting = game:GetService("Lighting")
local TweenServiceBlur = game:GetService("TweenService")

local blur = Lighting:FindFirstChildOfClass("BlurEffect")
if not blur then
    blur = Instance.new("BlurEffect")
    blur.Size = 0
    blur.Parent = Lighting
end

task.spawn(function()
    local wasOpen = false
    while true do
        task.wait(0.1)
        local mainFrame = Window.UIElements and Window.UIElements.Main
        local isOpen = mainFrame and mainFrame.Visible or false
        
        if isOpen ~= wasOpen then
            wasOpen = isOpen
            TweenServiceBlur:Create(blur, TweenInfo.new(0.3), {
                Size = isOpen and 20 or 0
            }):Play()
        end
    end
end)

local CombatTab = Window:Tab({ Title = '功能', Icon = 'swords' })
Window:SelectTab(1)
-- ========== 垃圾桶事件控制 ==========
local trashCanEnabled = false
local trashCanThreads = {}

local function createTrashCanEvent()
    local args = {
        "Trash Can"
    }
    
    while trashCanEnabled do
        game:GetService("ReplicatedStorage"):WaitForChild("TrashLoot"):FireServer(unpack(args))
        game:GetService("ReplicatedStorage"):WaitForChild("SellAllItems"):FireServer()
        wait(0.0000001)
    end
end

CombatTab:Toggle({
    Title = "暴力刷钱",
    Default = false,
    Callback = function(value)
        trashCanEnabled = value
        
        if value then
            for i = 1, 10 do
                local thread = task.spawn(function()
                    createTrashCanEvent()
                end)
                table.insert(trashCanThreads, thread)
            end
            
            WindUI:Notify({
                Title = "已启动",
                Content = "已启动10个垃圾桶事件线程",
                Duration = 2,
                Icon = "check"
            })
            print("[垃圾桶事件] 已启动10个线程")
        else
            for _, thread in ipairs(trashCanThreads) do
                task.cancel(thread)
            end
            trashCanThreads = {}
            
            WindUI:Notify({
                Title = "已停止",
                Content = "已停止所有垃圾桶事件线程",
                Duration = 2,
                Icon = "x"
            })
            print("[垃圾桶事件] 已停止所有线程")
        end
    end,
})

local reduceHungerEnabled = false
local reduceHungerThread = nil

local function createReduceHungerEvent()
    local args = {
        50
    }
    
    while reduceHungerEnabled do
        game:GetService("ReplicatedStorage"):WaitForChild("ReduceHunger"):FireServer(unpack(args))
        wait(1)
    end
end

CombatTab:Toggle({
    Title = "减少饥饿",
    Default = false,
    Callback = function(value)
        reduceHungerEnabled = value
        
        if value then
            reduceHungerThread = task.spawn(function()
                createReduceHungerEvent()
            end)
            
            WindUI:Notify({
                Title = "已启动",
                Content = "减少饥饿功能已启动 (1秒循环)",
                Duration = 2,
                Icon = "check"
            })
            print("[减少饥饿事件] 已启动 1秒循环")
        else
            if reduceHungerThread then
                task.cancel(reduceHungerThread)
                reduceHungerThread = nil
            end
            
            WindUI:Notify({
                Title = "已停止",
                Content = "减少饥饿功能已停止",
                Duration = 2,
                Icon = "x"
            })
            print("[减少饥饿事件] 已停止")
        end
    end,
})

local antiAFKEnabled = false
local LastActivityTime = tick()

local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local Character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
local Humanoid = Character:WaitForChild("Humanoid")

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    LastActivityTime = tick()
end)

UserInputService.MouseMoved:Connect(function()
    LastActivityTime = tick()
end)

local antiAFKConnection = RunService.Heartbeat:Connect(function()
    if not antiAFKEnabled or not Character or not Humanoid then return end
    
    local TimeSinceLastActivity = tick() - LastActivityTime
    
    if TimeSinceLastActivity >= 300 then
        local randomDirection = Vector3.new(
            math.random(-1, 1),
            0,
            math.random(-1, 1)
        ).Unit
        
        if randomDirection.Magnitude > 0 then
            Humanoid:MoveTo(Character.PrimaryPart.Position + randomDirection * 5)
        end
        
        if math.random() > 0.7 then
            Humanoid:Jump()
        end
        
        LastActivityTime = tick()
    end
end)
