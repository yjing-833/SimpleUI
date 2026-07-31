local SimpleUI = {}
SimpleUI.__index = SimpleUI

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local LocalPlayer = Players.LocalPlayer

function SimpleUI.new(titleText)
    local self = setmetatable({}, SimpleUI)
    
    self.Toggles = {}
    self.Threads = {}
    self.Values = {}
    self.IsMinimized = false

    local guiName = titleText

    local oldGuiInCore = CoreGui:FindFirstChild(guiName)
    if oldGuiInCore then oldGuiInCore:Destroy() end

    if LocalPlayer:FindFirstChild("PlayerGui") then
        local oldGuiInPlayer = LocalPlayer.PlayerGui:FindFirstChild(guiName)
        if oldGuiInPlayer then oldGuiInPlayer:Destroy() end
    end

    self.ScreenGui = Instance.new("ScreenGui")
    self.ScreenGui.Name = guiName
    self.ScreenGui.ResetOnSpawn = false

    local success, _ = pcall(function() self.ScreenGui.Parent = CoreGui end)
    if not success then self.ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui") end

    self.Frame = Instance.new("Frame")
    self.Frame.Size = UDim2.new(0, 230, 0, 260)
    self.Frame.Position = UDim2.new(0.05, 0, 0.3, 0)
    self.Frame.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
    self.Frame.BorderSizePixel = 0
    self.Frame.Active = true
    self.Frame.Draggable = true
    self.Frame.ClipsDescendants = true
    self.Frame.Parent = self.ScreenGui
    Instance.new("UICorner", self.Frame).CornerRadius = UDim.new(0, 8)

    local TitleBar = Instance.new("Frame")
    TitleBar.Size = UDim2.new(1, 0, 0, 35)
    TitleBar.BackgroundColor3 = Color3.fromRGB(40, 40, 45)
    TitleBar.Parent = self.Frame
    Instance.new("UICorner", TitleBar).CornerRadius = UDim.new(0, 8)

    local TitleText = Instance.new("TextLabel")
    TitleText.Size = UDim2.new(1, -65, 1, 0)
    TitleText.Position = UDim2.new(0, 10, 0, 0)
    TitleText.BackgroundTransparency = 1
    TitleText.Text = titleText or "AUTO FARM HUB"
    TitleText.TextColor3 = Color3.fromRGB(255, 255, 255)
    TitleText.TextSize = 13
    TitleText.Font = Enum.Font.GothamBold
    TitleText.TextXAlignment = Enum.TextXAlignment.Left
    TitleText.Parent = TitleBar

    local ExitBtn = Instance.new("TextButton")
    ExitBtn.Size = UDim2.new(0, 24, 0, 24)
    ExitBtn.Position = UDim2.new(1, -28, 0, 5)
    ExitBtn.BackgroundColor3 = Color3.fromRGB(200, 60, 60)
    ExitBtn.Text = "X"
    ExitBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    ExitBtn.Font = Enum.Font.GothamBold
    ExitBtn.TextSize = 12
    ExitBtn.Parent = TitleBar
    Instance.new("UICorner", ExitBtn).CornerRadius = UDim.new(0, 6)

    ExitBtn.MouseButton1Click:Connect(function()
        self:Destroy()
    end)

    local MiniBtn = Instance.new("TextButton")
    MiniBtn.Size = UDim2.new(0, 24, 0, 24)
    MiniBtn.Position = UDim2.new(1, -56, 0, 5)
    MiniBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
    MiniBtn.Text = "-"
    MiniBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    MiniBtn.Font = Enum.Font.GothamBold
    MiniBtn.TextSize = 14
    MiniBtn.Parent = TitleBar
    Instance.new("UICorner", MiniBtn).CornerRadius = UDim.new(0, 6)

    self.Container = Instance.new("ScrollingFrame")
    self.Container.Size = UDim2.new(1, -12, 1, -45)
    self.Container.Position = UDim2.new(0, 6, 0, 40)
    self.Container.BackgroundTransparency = 1
    self.Container.BorderSizePixel = 0
    self.Container.ScrollBarThickness = 4
    self.Container.ScrollBarImageColor3 = Color3.fromRGB(80, 80, 90)
    self.Container.Parent = self.Frame

    local UIListLayout = Instance.new("UIListLayout")
    UIListLayout.Parent = self.Container
    UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
    UIListLayout.Padding = UDim.new(0, 6)

    UIListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        self.Container.CanvasSize = UDim2.new(0, 0, 0, UIListLayout.AbsoluteContentSize.Y + 10)
    end)

    MiniBtn.MouseButton1Click:Connect(function()
        self.IsMinimized = not self.IsMinimized
        if self.IsMinimized then
            self.Container.Visible = false
            self.Frame.Size = UDim2.new(0, 230, 0, 35)
            MiniBtn.Text = "+"
        else
            self.Container.Visible = true
            self.Frame.Size = UDim2.new(0, 230, 0, 260)
            MiniBtn.Text = "-"
        end
    end)

    return self
end

function SimpleUI:Destroy()
    for id, thread in pairs(self.Threads) do
        if thread then
            task.cancel(thread)
        end
    end
    self.Threads = {}
    local env = (getgenv and getgenv()) or _G
    for id, _ in pairs(self.Toggles) do
        env[id] = false
    end
    self.Toggles = {}

    if self.Connections then
        for _, connection in pairs(self.Connections) do
            if connection and connection.Connected then
                connection:Disconnect()
            end
        end
        self.Connections = {}
    end
    
    if self.ScreenGui then
        self.ScreenGui:Destroy()
        self.ScreenGui = nil
    end
end

function SimpleUI:CreateToggle(id, labelText, loopCallback)
    local env = (getgenv and getgenv()) or _G
    
    if env[id] == nil then
        env[id] = false
    end

    self.Toggles[id] = env[id]

    local Btn = Instance.new("TextButton")
    Btn.Size = UDim2.new(1, -6, 0, 32)
    Btn.Font = Enum.Font.GothamSemibold
    Btn.TextSize = 12
    Btn.Parent = self.Container
    Instance.new("UICorner", Btn).CornerRadius = UDim.new(0, 6)

    local function UpdateVisual()
        if env[id] then
            Btn.BackgroundColor3 = Color3.fromRGB(46, 139, 87)
            Btn.Text = labelText .. ": ON"
            Btn.TextColor3 = Color3.fromRGB(255, 255, 255)
        else
            Btn.BackgroundColor3 = Color3.fromRGB(45, 45, 50)
            Btn.Text = labelText .. ": OFF"
            Btn.TextColor3 = Color3.fromRGB(180, 180, 180)
        end
    end

    UpdateVisual()

    if env[id] and loopCallback then
        self.Threads[id] = task.spawn(function()
            while env[id] do
                loopCallback()
                task.wait()
            end
        end)
    end

    Btn.MouseButton1Click:Connect(function()
        env[id] = not env[id]
        self.Toggles[id] = env[id]
        
        UpdateVisual()

        if env[id] then
            if self.Threads[id] then task.cancel(self.Threads[id]) end
            
            if loopCallback then
                self.Threads[id] = task.spawn(function()
                    while env[id] do
                        loopCallback()
                        task.wait()
                    end
                end)
            end
        else
            if self.Threads[id] then
                task.cancel(self.Threads[id])
                self.Threads[id] = nil
            end
        end
    end)
end

function SimpleUI:CreateButton(labelText, callback)
    local Btn = Instance.new("TextButton")
    Btn.Size = UDim2.new(1, -6, 0, 32)
    Btn.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
    Btn.Text = labelText
    Btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    Btn.Font = Enum.Font.GothamSemibold
    Btn.TextSize = 12
    Btn.Parent = self.Container
    Instance.new("UICorner", Btn).CornerRadius = UDim.new(0, 6)

    Btn.MouseButton1Click:Connect(function()
        task.spawn(callback)
    end)
end

function SimpleUI:CreateInput(id, placeholderText, defaultVal, callback)
    self.Values[id] = defaultVal or ""

    local Box = Instance.new("TextBox")
    Box.Size = UDim2.new(1, -6, 0, 32)
    Box.BackgroundColor3 = Color3.fromRGB(35, 35, 40)
    Box.PlaceholderText = placeholderText
    Box.Text = tostring(defaultVal or "")
    Box.TextColor3 = Color3.fromRGB(255, 255, 255)
    Box.PlaceholderColor3 = Color3.fromRGB(120, 120, 120)
    Box.Font = Enum.Font.Gotham
    Box.TextSize = 12
    Box.Parent = self.Container
    Instance.new("UICorner", Box).CornerRadius = UDim.new(0, 6)

    Box.FocusLost:Connect(function(enterPressed)
        self.Values[id] = Box.Text
        if callback then callback(Box.Text) end
    end)
end

function SimpleUI:CreateSlider(id, labelText, minVal, maxVal, defaultVal, callback)
    self.Values[id] = defaultVal or minVal

    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.new(1, -6, 0, 42)
    Frame.BackgroundColor3 = Color3.fromRGB(35, 35, 40)
    Frame.Parent = self.Container
    Instance.new("UICorner", Frame).CornerRadius = UDim.new(0, 6)

    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(1, -10, 0, 20)
    Label.Position = UDim2.new(0, 5, 0, 2)
    Label.BackgroundTransparency = 1
    Label.Text = labelText .. ": " .. tostring(self.Values[id])
    Label.TextColor3 = Color3.fromRGB(200, 200, 200)
    Label.Font = Enum.Font.Gotham
    Label.TextSize = 11
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = Frame

    local SliderBar = Instance.new("Frame")
    SliderBar.Size = UDim2.new(1, -20, 0, 6)
    SliderBar.Position = UDim2.new(0, 10, 0, 26)
    SliderBar.BackgroundColor3 = Color3.fromRGB(60, 60, 65)
    SliderBar.Parent = Frame
    Instance.new("UICorner", SliderBar).CornerRadius = UDim.new(1, 0)

    local Fill = Instance.new("Frame")
    local initPercent = math.clamp((self.Values[id] - minVal) / (maxVal - minVal), 0, 1)
    Fill.Size = UDim2.new(initPercent, 0, 1, 0)
    Fill.BackgroundColor3 = Color3.fromRGB(46, 139, 87)
    Fill.Parent = SliderBar
    Instance.new("UICorner", Fill).CornerRadius = UDim.new(1, 0)

    local dragging = false
    local function UpdateSlider(input)
        local pos = math.clamp((input.Position.X - SliderBar.AbsolutePosition.X) / SliderBar.AbsoluteSize.X, 0, 1)
        Fill.Size = UDim2.new(pos, 0, 1, 0)
        local val = math.floor(minVal + (maxVal - minVal) * pos)
        self.Values[id] = val
        Label.Text = labelText .. ": " .. tostring(val)
        if callback then callback(val) end
    end

    SliderBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            UpdateSlider(input)
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            UpdateSlider(input)
        end
    end)
end

function SimpleUI:CreateLabel(text)
    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(1, -6, 0, 20)
    Label.BackgroundTransparency = 1
    Label.Text = "—― " .. text .. " —―"
    Label.TextColor3 = Color3.fromRGB(130, 130, 140)
    Label.Font = Enum.Font.GothamBold
    Label.TextSize = 11
    Label.Parent = self.Container
end
return SimpleUI
