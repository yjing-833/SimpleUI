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

    local guiName = titleText or "AUTO FARM HUB"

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
    TitleText.Text = guiName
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

    if self.ScreenGui then
        self.ScreenGui:Destroy()
    end
end

-- ========================================================
-- 1. TẠO DROPDOWN CHỌN OPTION (OPTION SELECTOR)
-- ========================================================
function SimpleUI:CreateSelectDropdown(id, labelText, optionsList, defaultOption, callback, parentContainer)
    local targetContainer = parentContainer or self.Container
    optionsList = optionsList or {}
    
    local selectedVal = defaultOption or optionsList[1] or ""
    self.Values[id] = selectedVal

    local DropdownFrame = Instance.new("Frame")
    DropdownFrame.Size = UDim2.new(1, -6, 0, 36)
    DropdownFrame.BackgroundColor3 = Color3.fromRGB(35, 35, 42)
    DropdownFrame.ClipsDescendants = true
    DropdownFrame.Parent = targetContainer
    Instance.new("UICorner", DropdownFrame).CornerRadius = UDim.new(0, 6)

    local MainBtn = Instance.new("TextButton")
    MainBtn.Size = UDim2.new(1, 0, 0, 36)
    MainBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
    MainBtn.Text = "  " .. labelText .. ": " .. tostring(selectedVal)
    MainBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    MainBtn.Font = Enum.Font.GothamSemibold
    MainBtn.TextSize = 11
    MainBtn.TextXAlignment = Enum.TextXAlignment.Left
    MainBtn.Parent = DropdownFrame
    Instance.new("UICorner", MainBtn).CornerRadius = UDim.new(0, 6)

    local ArrowLabel = Instance.new("TextLabel")
    ArrowLabel.Size = UDim2.new(0, 20, 1, 0)
    ArrowLabel.Position = UDim2.new(1, -25, 0, 0)
    ArrowLabel.BackgroundTransparency = 1
    ArrowLabel.Text = "▼"
    ArrowLabel.TextColor3 = Color3.fromRGB(150, 150, 150)
    ArrowLabel.Font = Enum.Font.GothamBold
    ArrowLabel.TextSize = 10
    ArrowLabel.Parent = MainBtn

    local ListFrame = Instance.new("Frame")
    ListFrame.Size = UDim2.new(1, -8, 0, 0)
    ListFrame.Position = UDim2.new(0, 4, 0, 40)
    ListFrame.BackgroundTransparency = 1
    ListFrame.Parent = DropdownFrame

    local ListLayout = Instance.new("UIListLayout")
    ListLayout.Parent = ListFrame
    ListLayout.SortOrder = Enum.SortOrder.LayoutOrder
    ListLayout.Padding = UDim.new(0, 4)

    local isOpen = false

    local function RefreshOptions()
        -- Xóa danh sách cũ
        for _, child in pairs(ListFrame:GetChildren()) do
            if child:IsA("TextButton") then child:Destroy() end
        end

        -- Render danh sách option mới
        for _, opt in ipairs(optionsList) do
            local OptBtn = Instance.new("TextButton")
            OptBtn.Size = UDim2.new(1, 0, 0, 26)
            OptBtn.BackgroundColor3 = (opt == selectedVal) and Color3.fromRGB(46, 139, 87) or Color3.fromRGB(50, 50, 60)
            OptBtn.Text = tostring(opt)
            OptBtn.TextColor3 = Color3.fromRGB(240, 240, 240)
            OptBtn.Font = Enum.Font.Gotham
            OptBtn.TextSize = 11
            OptBtn.Parent = ListFrame
            Instance.new("UICorner", OptBtn).CornerRadius = UDim.new(0, 4)

            OptBtn.MouseButton1Click:Connect(function()
                selectedVal = opt
                self.Values[id] = opt
                MainBtn.Text = "  " .. labelText .. ": " .. tostring(selectedVal)
                
                -- Đóng menu sau khi chọn
                isOpen = false
                DropdownFrame.Size = UDim2.new(1, -6, 0, 36)
                ArrowLabel.Text = "▼"
                
                RefreshOptions()
                if callback then callback(opt) end
            end)
        end
    end

    RefreshOptions()

    MainBtn.MouseButton1Click:Connect(function()
        isOpen = not isOpen
        if isOpen then
            local listHeight = ListLayout.AbsoluteContentSize.Y
            ListFrame.Size = UDim2.new(1, -8, 0, listHeight)
            DropdownFrame.Size = UDim2.new(1, -6, 0, 44 + listHeight)
            ArrowLabel.Text = "▲"
        else
            DropdownFrame.Size = UDim2.new(1, -6, 0, 36)
            ArrowLabel.Text = "▼"
        end
    end)

    -- Trả về bảng điều khiển nâng cao (cho phép cập nhật lại danh sách Option động)
    local controller = {}
    function controller:Refresh(newOptionsList, newDefault)
        optionsList = newOptionsList or {}
        selectedVal = newDefault or optionsList[1] or ""
        self.Values[id] = selectedVal
        MainBtn.Text = "  " .. labelText .. ": " .. tostring(selectedVal)
        RefreshOptions()
    end
    return controller
end

-- ========================================================
-- 2. TẠO DROPDOWN KHUNG (CONTAINER CHỨA ELEMENT KHÁC)
-- ========================================================
function SimpleUI:CreateDropdown(labelText, parentContainer)
    local targetContainer = parentContainer or self.Container

    local DropdownFrame = Instance.new("Frame")
    DropdownFrame.Size = UDim2.new(1, -6, 0, 32)
    DropdownFrame.BackgroundColor3 = Color3.fromRGB(35, 35, 42)
    DropdownFrame.ClipsDescendants = true
    DropdownFrame.Parent = targetContainer
    Instance.new("UICorner", DropdownFrame).CornerRadius = UDim.new(0, 6)

    local HeaderBtn = Instance.new("TextButton")
    HeaderBtn.Size = UDim2.new(1, 0, 0, 32)
    HeaderBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 60)
    HeaderBtn.Text = "  [+] " .. (labelText or "Dropdown")
    HeaderBtn.TextColor3 = Color3.fromRGB(220, 220, 220)
    HeaderBtn.Font = Enum.Font.GothamBold
    HeaderBtn.TextSize = 12
    HeaderBtn.TextXAlignment = Enum.TextXAlignment.Left
    HeaderBtn.Parent = DropdownFrame
    Instance.new("UICorner", HeaderBtn).CornerRadius = UDim.new(0, 6)

    local ContentFrame = Instance.new("Frame")
    ContentFrame.Size = UDim2.new(1, -10, 0, 0)
    ContentFrame.Position = UDim2.new(0, 5, 0, 36)
    ContentFrame.BackgroundTransparency = 1
    ContentFrame.Parent = DropdownFrame

    local ContentLayout = Instance.new("UIListLayout")
    ContentLayout.Parent = ContentFrame
    ContentLayout.SortOrder = Enum.SortOrder.LayoutOrder
    ContentLayout.Padding = UDim.new(0, 5)

    local isOpen = false

    local function ResizeDropdown()
        local contentHeight = ContentLayout.AbsoluteContentSize.Y
        if isOpen then
            ContentFrame.Size = UDim2.new(1, -10, 0, contentHeight)
            DropdownFrame.Size = UDim2.new(1, -6, 0, 36 + contentHeight + 6)
            HeaderBtn.Text = "  [-] " .. (labelText or "Dropdown")
        else
            DropdownFrame.Size = UDim2.new(1, -6, 0, 32)
            HeaderBtn.Text = "  [+] " .. (labelText or "Dropdown")
        end
    end

    ContentLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        if isOpen then ResizeDropdown() end
    end)

    HeaderBtn.MouseButton1Click:Connect(function()
        isOpen = not isOpen
        ResizeDropdown()
    end)

    local dropdownObj = {}
    local uiSelf = self

    function dropdownObj:CreateToggle(id, text, callback)
        uiSelf:CreateToggle(id, text, callback, ContentFrame)
    end
    function dropdownObj:CreateButton(text, callback)
        uiSelf:CreateButton(text, callback, ContentFrame)
    end
    function dropdownObj:CreateInput(id, placeholder, defaultVal, callback)
        uiSelf:CreateInput(id, placeholder, defaultVal, callback, ContentFrame)
    end
    function dropdownObj:CreateSlider(id, text, minVal, maxVal, defaultVal, callback)
        uiSelf:CreateSlider(id, text, minVal, maxVal, defaultVal, callback, ContentFrame)
    end
    function dropdownObj:CreateSelectDropdown(id, text, optionsList, defaultOption, callback)
        return uiSelf:CreateSelectDropdown(id, text, optionsList, defaultOption, callback, ContentFrame)
    end
    function dropdownObj:CreateLabel(text)
        uiSelf:CreateLabel(text, ContentFrame)
    end
    function dropdownObj:CreateDropdown(text)
        return uiSelf:CreateDropdown(text, ContentFrame)
    end

    return dropdownObj
end

-- ========================================================
-- CÁC PHƯƠNG THỨC NỀN TẢNG KHÁC
-- ========================================================
function SimpleUI:CreateToggle(id, labelText, loopCallback, parentContainer)
    local targetContainer = parentContainer or self.Container
    local env = (getgenv and getgenv()) or _G
    
    if env[id] == nil then env[id] = false end
    self.Toggles[id] = env[id]

    local Btn = Instance.new("TextButton")
    Btn.Size = UDim2.new(1, -6, 0, 32)
    Btn.Font = Enum.Font.GothamSemibold
    Btn.TextSize = 12
    Btn.Parent = targetContainer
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

function SimpleUI:CreateButton(labelText, callback, parentContainer)
    local targetContainer = parentContainer or self.Container
    local Btn = Instance.new("TextButton")
    Btn.Size = UDim2.new(1, -6, 0, 32)
    Btn.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
    Btn.Text = labelText
    Btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    Btn.Font = Enum.Font.GothamSemibold
    Btn.TextSize = 12
    Btn.Parent = targetContainer
    Instance.new("UICorner", Btn).CornerRadius = UDim.new(0, 6)

    Btn.MouseButton1Click:Connect(function()
        task.spawn(callback)
    end)
end

function SimpleUI:CreateInput(id, placeholderText, defaultVal, callback, parentContainer)
    local targetContainer = parentContainer or self.Container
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
    Box.Parent = targetContainer
    Instance.new("UICorner", Box).CornerRadius = UDim.new(0, 6)

    Box.FocusLost:Connect(function(enterPressed)
        self.Values[id] = Box.Text
        if callback then callback(Box.Text) end
    end)
end

function SimpleUI:CreateSlider(id, labelText, minVal, maxVal, defaultVal, callback, parentContainer)
    local targetContainer = parentContainer or self.Container
    self.Values[id] = defaultVal or minVal

    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.new(1, -6, 0, 42)
    Frame.BackgroundColor3 = Color3.fromRGB(35, 35, 40)
    Frame.Parent = targetContainer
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

function SimpleUI:CreateLabel(text, parentContainer)
    local targetContainer = parentContainer or self.Container
    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(1, -6, 0, 20)
    Label.BackgroundTransparency = 1
    Label.Text = "—― " .. text .. " —―"
    Label.TextColor3 = Color3.fromRGB(130, 130, 140)
    Label.Font = Enum.Font.GothamBold
    Label.TextSize = 11
    Label.Parent = targetContainer
end

return SimpleUI
