--[[
    Nurpukan UI Library
    Extracted and redesigned from the Nurpukan interface.
    Roblox Luau ModuleScript. Use: local Library = require(path.to.NurpukanUILibrary)
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Library = {}
Library.__index = Library

local DEFAULT_THEME = {
    -- Exact original Nurpukan palette
    Background = Color3.fromRGB(12, 9, 11),
    Card = Color3.fromRGB(18, 13, 16),
    PillBg = Color3.fromRGB(16, 12, 14),
    SidebarActive = Color3.fromRGB(27, 16, 19),
    Border = Color3.fromRGB(36, 24, 28),
    BorderActive = Color3.fromRGB(90, 36, 42),
    Accent = Color3.fromRGB(246, 92, 82),
    AccentSoft = Color3.fromRGB(255, 165, 155),
    AccentDark = Color3.fromRGB(130, 40, 42),
    Text = Color3.fromRGB(235, 235, 235),
    Muted = Color3.fromRGB(120, 110, 115),
    Dim = Color3.fromRGB(72, 64, 68),
    Divider = Color3.fromRGB(48, 36, 40),
    BadgeBg = Color3.fromRGB(25, 18, 22),
    ToggleOff = Color3.fromRGB(36, 28, 32),
    KnobOff = Color3.fromRGB(78, 68, 73),
    KnobOn = Color3.fromRGB(255, 255, 255),
    Surface = Color3.fromRGB(22, 16, 19),
    SurfaceHover = Color3.fromRGB(31, 21, 25),
    -- Backwards-compatible names
    CardBg = Color3.fromRGB(18, 13, 16),
    PopupBg = Color3.fromRGB(22, 16, 19),
    TextPrimary = Color3.fromRGB(235, 235, 235),
    TextMuted = Color3.fromRGB(120, 110, 115),
    TextDim = Color3.fromRGB(72, 64, 68),
}

local ICONS = {
    Search = "rbxassetid://7733911828", Chevron = "rbxassetid://7733717447",
    More = "rbxassetid://7734021300", Menu = "rbxassetid://7733993211",
    Combat = "rbxassetid://7734053426", Movement = "rbxassetid://7733799901",
    Visuals = "rbxassetid://7733774602", Player = "rbxassetid://7733954760",
    Misc = "rbxassetid://7734056411", Presets = "rbxassetid://7733964719",
    AutoBuy = "rbxassetid://7733942651", Accounts = "rbxassetid://7733765307",
    User = "rbxassetid://7733954760", Chart = "rbxassetid://7733749837",
    Clock = "rbxassetid://7733734762", Compass = "rbxassetid://7733720755",
    Signal = "rbxassetid://7734058495", Radar = "rbxassetid://7734053426",
    Speed = "rbxassetid://7733799901", Settings = "rbxassetid://7734056411",
}


Library.Icons = ICONS

local function create(className, props, parent)
    local object = Instance.new(className)
    for key, value in pairs(props or {}) do object[key] = value end
    object.Parent = parent
    return object
end

local function corner(parent, radius)
    return create("UICorner", { CornerRadius = UDim.new(0, radius or 8) }, parent)
end

local function stroke(parent, color, transparency)
    return create("UIStroke", { Color = color, Transparency = transparency or 0, Thickness = 1 }, parent)
end

local function tween(object, duration, properties)
    local animation = TweenService:Create(object, TweenInfo.new(duration or 0.18, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), properties)
    animation:Play()
    return animation
end

local function label(parent, text, size, color, font)
    return create("TextLabel", {
        BackgroundTransparency = 1,
        Text = text or "",
        TextColor3 = color,
        Font = font or Enum.Font.Gotham,
        TextSize = size or 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        BorderSizePixel = 0,
    }, parent)
end

local function makeButton(parent, text, theme, height)
    local button = create("TextButton", {
        Size = UDim2.new(1, 0, 0, height or 34),
        BackgroundColor3 = theme.Surface,
        Text = text or "",
        TextColor3 = theme.Text,
        Font = Enum.Font.GothamMedium,
        TextSize = 11,
        AutoButtonColor = false,
        BorderSizePixel = 0,
    }, parent)
    corner(button, 7)
    button.MouseEnter:Connect(function() tween(button, 0.15, { BackgroundColor3 = theme.SurfaceHover }) end)
    button.MouseLeave:Connect(function() tween(button, 0.15, { BackgroundColor3 = theme.Surface }) end)
    return button
end

function Library:GetIcon(name)
    return ICONS[name]
end

function Library:CreateWindow(settings)
    settings = settings or {}
    local player = Players.LocalPlayer or Players.PlayerAdded:Wait()
    local playerGui = player:WaitForChild("PlayerGui")
    local theme = table.clone(DEFAULT_THEME)
    local window = setmetatable({
        Theme = theme,
        Tabs = {},
        Sections = {},
        SectionOrders = {},
        Notifications = {},
        Settings = {
            Keybind = settings.MinimizeKeybind or Enum.KeyCode.LeftControl,
            Transparency = settings.Transparency or 0,
            Blur = false,
        },
        Visible = true,
        _connections = {},
    }, Library)

    local gui = create("ScreenGui", {
        Name = "NurpukanLibrary",
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        DisplayOrder = 20,
    }, playerGui)
    window.Gui = gui

    local root = create("Frame", {
        Name = "Window",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = settings.Size or UDim2.fromOffset(720, 470),
        BackgroundColor3 = theme.Background,
        BackgroundTransparency = window.Settings.Transparency,
        BorderSizePixel = 0,
    }, gui)
    window.Root = root
    corner(root, 12)
    stroke(root, theme.Border)

    local top = create("Frame", { Size = UDim2.new(1, 0, 0, 48), BackgroundTransparency = 1 }, root)
    local title = label(top, settings.Title or "Nurpukan", 14, theme.Text, Enum.Font.GothamBold)
    title.Position = UDim2.fromOffset(18, 0)
    title.Size = UDim2.new(1, -100, 1, 0)

    local close = create("TextButton", {
        Size = UDim2.fromOffset(28, 28), Position = UDim2.new(1, -40, 0, 10),
        BackgroundColor3 = theme.Surface, Text = "×", TextColor3 = theme.Muted,
        Font = Enum.Font.GothamBold, TextSize = 18, AutoButtonColor = false,
    }, top)
    corner(close, 7)
    close.MouseButton1Click:Connect(function() window:Destroy() end)

    local sidebar = create("ScrollingFrame", {
        Name = "Sidebar", Position = UDim2.fromOffset(12, 56), Size = UDim2.new(0, 158, 1, -68),
        BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2,
        ScrollBarImageColor3 = theme.Accent, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
    }, root)
    create("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, sidebar)
    window.Sidebar = sidebar

    local content = create("Frame", {
        Name = "Content", Position = UDim2.new(0, 182, 0, 56), Size = UDim2.new(1, -194, 1, -68),
        BackgroundTransparency = 1,
    }, root)
    window.Content = content

    -- Dragging
    local dragging, dragStart, startPosition
    top.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging, dragStart, startPosition = true, input.Position, root.Position
        end
    end)
    top.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = input.Position - dragStart
            root.Position = UDim2.new(startPosition.X.Scale, startPosition.X.Offset + delta.X, startPosition.Y.Scale, startPosition.Y.Offset + delta.Y)
        end
    end)

    table.insert(window._connections, UserInputService.InputBegan:Connect(function(input, processed)
        if not processed and input.KeyCode == window.Settings.Keybind then
            window.Visible = not window.Visible
            root.Visible = window.Visible
        end
    end))

    if settings.Theme == "Light" then
        window:SetTheme("Light")
    elseif settings.Theme == "Void" then
        window:SetTheme("Void")
    elseif type(settings.Theme) == "table" then
        window:SetTheme(settings.Theme)
    end
    return window
end

function Library:SetTheme(newTheme)
    local presets = {
        Dark = DEFAULT_THEME,
        Void = {
            Background = Color3.fromRGB(7, 6, 8), Card = Color3.fromRGB(12, 10, 13),
            Surface = Color3.fromRGB(17, 14, 18), SurfaceHover = Color3.fromRGB(27, 21, 28),
            SidebarActive = Color3.fromRGB(31, 16, 20), Border = Color3.fromRGB(35, 23, 29),
            Accent = Color3.fromRGB(246, 92, 82), AccentSoft = Color3.fromRGB(255, 165, 155),
            Text = Color3.fromRGB(242, 238, 240), Muted = Color3.fromRGB(139, 125, 133),
            Dim = Color3.fromRGB(78, 67, 74), ToggleOff = Color3.fromRGB(40, 31, 37),
        },
        Light = {
            Background = Color3.fromRGB(241, 238, 239), Card = Color3.fromRGB(255,255,255),
            Surface = Color3.fromRGB(246,243,244), SurfaceHover = Color3.fromRGB(235,229,231),
            SidebarActive = Color3.fromRGB(255,226,224), Border = Color3.fromRGB(220,210,213),
            Accent = Color3.fromRGB(210,65,60), AccentSoft = Color3.fromRGB(170,55,55),
            Text = Color3.fromRGB(35,29,31), Muted = Color3.fromRGB(105,92,96),
            Dim = Color3.fromRGB(145,132,136), ToggleOff = Color3.fromRGB(220,211,214),
        },
    }
    if type(newTheme) == "string" then newTheme = presets[newTheme] end
    if type(newTheme) ~= "table" then return end
    local aliases = {
        CardBg = "Card", PopupBg = "Surface", TextPrimary = "Text",
        TextMuted = "Muted", TextDim = "Dim",
    }
    for key, value in pairs(newTheme) do
        self.Theme[aliases[key] or key] = value
    end
    local t = self.Theme
    -- Keep aliases synchronized for scripts that inspect Theme directly.
    t.CardBg, t.PopupBg = t.Card, t.Surface
    t.TextPrimary, t.TextMuted, t.TextDim = t.Text, t.Muted, t.Dim
    self.Root.BackgroundColor3 = t.Background
    for _, tab in pairs(self.Tabs) do
        tab.Button.TextColor3 = tab.Name == self.ActiveTab and t.AccentSoft or t.Muted
        tab.Page.BackgroundColor3 = t.Background
    end
end

function Library:SetSetting(name, value)
    if name == "Keybind" and typeof(value) == "EnumItem" then
        self.Settings.Keybind = value
    elseif name == "Transparency" then
        self.Settings.Transparency = math.clamp(tonumber(value) or 0, 0, 1)
        self.Root.BackgroundTransparency = self.Settings.Transparency
    elseif name == "Blur" then
        self.Settings.Blur = value == true
    end
end

function Library:AddTabSection(settings)
    settings = settings or {}
    local section = label(self.Sidebar, string.upper(settings.Name or "SECTION"), 9, self.Theme.Dim, Enum.Font.GothamBold)
    section.Size = UDim2.new(1, -8, 0, 24)
    local order = settings.Order or (#self.Sections + 1)
    section.LayoutOrder = order * 100
    section.Position = UDim2.fromOffset(4, 0)
    self.SectionOrders[settings.Name or "SECTION"] = order
    table.insert(self.Sections, section)
    return section
end

function Library:AddTab(settings)
    settings = settings or {}
    local name = settings.Title or ("Tab " .. tostring(#self.Tabs + 1))
    assert(not self.Tabs[name], "[Nurpukan UI] Tab already exists: " .. name)
    local iconValue = settings.Icon
    local iconId = type(iconValue) == "string" and (ICONS[iconValue] or (string.find(iconValue, "rbxassetid://", 1, true) and iconValue)) or nil
    local button = create("TextButton", {
        Size = UDim2.new(1, -6, 0, 34), BackgroundColor3 = self.Theme.PillBg,
        BackgroundTransparency = 1, Text = name,
        TextColor3 = self.Theme.Muted, TextXAlignment = Enum.TextXAlignment.Left,
        Font = Enum.Font.GothamMedium, TextSize = 11, AutoButtonColor = false,
        LayoutOrder = (self.SectionOrders[settings.Section] or (#self.Sections + 1)) * 100 + (settings.Order or (#self.Tabs + 1)),
    }, self.Sidebar)
    if iconId then
        button.TextXAlignment = Enum.TextXAlignment.Left
        button.Text = "   " .. name
        local icon = create("ImageLabel", {
            Name = "TabIcon", Size = UDim2.fromOffset(14, 14),
            Position = UDim2.new(0, 9, 0.5, -7), BackgroundTransparency = 1,
            Image = iconId, ImageColor3 = self.Theme.Muted,
        }, button)
        self._connections = self._connections or {}
        table.insert(self._connections, button:GetPropertyChangedSignal("TextColor3"):Connect(function()
            if icon.Parent then icon.ImageColor3 = button.TextColor3 end
        end))
    else
        button.Text = "   " .. name
    end
    corner(button, 7)
    local page = create("ScrollingFrame", {
        Name = name, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
        BorderSizePixel = 0, ScrollBarThickness = 2, ScrollBarImageColor3 = self.Theme.Accent,
        CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Visible = false,
    }, self.Content)
    create("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder }, page)
    create("UIPadding", { PaddingBottom = UDim.new(0, 8), PaddingRight = UDim.new(0, 5) }, page)
    local tab = { Name = name, Button = button, Page = page }
    self.Tabs[name] = tab
    button.MouseButton1Click:Connect(function() self:SetTab(name) end)
    if not self.ActiveTab then self:SetTab(name) end
    return page
end

function Library:SetTab(name)
    for tabName, tab in pairs(self.Tabs) do
        local active = tabName == name
        tab.Page.Visible = active
        tab.Button.BackgroundTransparency = active and 0 or 1
        tab.Button.BackgroundColor3 = active and self.Theme.SidebarActive or self.Theme.PillBg
        tab.Button.TextColor3 = active and self.Theme.AccentSoft or self.Theme.Muted
    end
    self.ActiveTab = name
end

function Library:AddSection(settings)
    local parent = settings.Tab
    assert(parent, "AddSection requires Tab")
    local section = label(parent, string.upper(settings.Name or "SECTION"), 9, self.Theme.AccentSoft, Enum.Font.GothamBold)
    section.Size = UDim2.new(1, -4, 0, 22)
    return section
end

function Library:_CreateCard(settings, height)
    assert(settings.Tab, "Component requires Tab")
    local card = create("Frame", {
        Size = UDim2.new(1, 0, 0, height or 58), BackgroundColor3 = self.Theme.Card,
        BorderSizePixel = 0,
    }, settings.Tab)
    corner(card, 8)
    stroke(card, self.Theme.Border)
    local title = label(card, settings.Title or "", 11, self.Theme.Text, Enum.Font.GothamSemibold)
    title.Position = UDim2.fromOffset(12, 7)
    title.Size = UDim2.new(1, -24, 0, 16)
    if settings.Description then
        local desc = label(card, settings.Description, 9, self.Theme.Muted)
        desc.Position = UDim2.fromOffset(12, 25)
        desc.Size = UDim2.new(1, -24, 0, 14)
    end
    return card
end

function Library:AddParagraph(settings)
    local card = self:_CreateCard(settings, settings.Description and 58 or 38)
    if settings.Description then
        card.Size = UDim2.new(1, 0, 0, 58)
    else
        card.Size = UDim2.new(1, 0, 0, 38)
    end
    return card
end

function Library:AddButton(settings)
    local card = self:_CreateCard(settings, 58)
    local button = makeButton(card, settings.ButtonText or "Run", self.Theme, 26)
    button.Size = UDim2.fromOffset(86, 26)
    button.Position = UDim2.new(1, -98, 0, 16)
    button.MouseButton1Click:Connect(function()
        if settings.Callback then task.spawn(settings.Callback) end
    end)
    return button
end

function Library:AddToggle(settings)
    local card = self:_CreateCard(settings, 58)
    local state = settings.Default == true
    local switch = create("TextButton", {
        Size = UDim2.fromOffset(34, 18), Position = UDim2.new(1, -47, 0, 20),
        BackgroundColor3 = state and self.Theme.Accent or self.Theme.ToggleOff,
        Text = "", AutoButtonColor = false,
    }, card)
    corner(switch, 20)
    local knob = create("Frame", {
        Size = UDim2.fromOffset(12, 12), Position = state and UDim2.new(1, -15, 0, 3) or UDim2.fromOffset(3, 3),
        BackgroundColor3 = state and self.Theme.KnobOn or self.Theme.KnobOff, BorderSizePixel = 0,
    }, switch)
    corner(knob, 20)
    local function set(value, fire)
        state = value == true
        tween(switch, 0.16, { BackgroundColor3 = state and self.Theme.Accent or self.Theme.ToggleOff })
        tween(knob, 0.16, { Position = state and UDim2.new(1, -15, 0, 3) or UDim2.fromOffset(3, 3) })
        if fire and settings.Callback then settings.Callback(state) end
    end
    switch.MouseButton1Click:Connect(function() set(not state, true) end)
    set(state, false)
    return { Set = set, Get = function() return state end, Instance = switch }
end

function Library:AddSlider(settings)
    local card = self:_CreateCard(settings, 76)
    local min = settings.MinValue or 0
    local max = settings.MaxValue or 100
    local value = math.clamp(settings.Default or min, min, max)
    local valueLabel = label(card, tostring(value), 10, self.Theme.AccentSoft, Enum.Font.GothamBold)
    valueLabel.Size = UDim2.fromOffset(55, 16)
    valueLabel.Position = UDim2.new(1, -67, 0, 8)
    local bar = create("TextButton", {
        Position = UDim2.new(0, 12, 0, 51), Size = UDim2.new(1, -24, 0, 5),
        BackgroundColor3 = self.Theme.ToggleOff, Text = "", AutoButtonColor = false,
    }, card)
    corner(bar, 5)
    local fill = create("Frame", { Size = UDim2.new((value-min)/(max-min), 0, 1, 0), BackgroundColor3 = self.Theme.Accent, BorderSizePixel = 0 }, bar)
    corner(fill, 5)
    local dragging = false
    local function update(x)
        local alpha = math.clamp((x - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)
        value = min + (max-min) * alpha
        if not settings.AllowDecimals then value = math.floor(value + 0.5) else
            local precision = 10 ^ (settings.DecimalAmount or 1)
            value = math.floor(value * precision + 0.5) / precision
        end
        fill.Size = UDim2.new(alpha, 0, 1, 0)
        valueLabel.Text = tostring(value)
        if settings.Callback then settings.Callback(value) end
    end
    bar.MouseButton1Down:Connect(function() dragging = true; update(UserInputService:GetMouseLocation().X) end)
    table.insert(self._connections, UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then update(input.Position.X) end
    end))
    table.insert(self._connections, UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
    end))
    return { Get = function() return value end, Set = function(v) update(bar.AbsolutePosition.X + math.clamp((v-min)/(max-min),0,1)*bar.AbsoluteSize.X) end }
end

function Library:AddInput(settings)
    local card = self:_CreateCard(settings, 62)
    local box = create("TextBox", {
        Size = UDim2.fromOffset(150, 28), Position = UDim2.new(1, -162, 0, 17),
        BackgroundColor3 = self.Theme.BadgeBg, TextColor3 = self.Theme.Text,
        PlaceholderColor3 = self.Theme.Dim, PlaceholderText = settings.Placeholder or "Enter text...",
        Text = settings.Default or "", ClearTextOnFocus = false,
        Font = Enum.Font.Gotham, TextSize = 10, BorderSizePixel = 0,
    }, card)
    corner(box, 6)
    create("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }, box)
    box.FocusLost:Connect(function(enterPressed)
        if settings.Callback then settings.Callback(box.Text, enterPressed) end
    end)
    return box
end

function Library:AddDropdown(settings)
    local card = self:_CreateCard(settings, 62)
    local selected = settings.Default
    local button = makeButton(card, tostring(selected or "Select..."), self.Theme, 28)
    button.Size = UDim2.fromOffset(150, 28)
    button.Position = UDim2.new(1, -162, 0, 17)
    local popup
    button.MouseButton1Click:Connect(function()
        if popup and popup.Parent then popup:Destroy(); popup = nil; return end
        popup = create("Frame", {
            Size = UDim2.new(1, -24, 0, math.min(#(settings.Options or {}) * 27 + 8, 140)),
            Position = UDim2.new(0, 12, 1, 4), BackgroundColor3 = self.Theme.Surface,
            BorderSizePixel = 0, ZIndex = 20,
        }, card)
        corner(popup, 7); stroke(popup, self.Theme.Border)
        local list = create("ScrollingFrame", { Size = UDim2.fromScale(1,1), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ZIndex = 21 }, popup)
        create("UIListLayout", { Padding = UDim.new(0,2) }, list)
        for _, option in ipairs(settings.Options or {}) do
            local optionButton = create("TextButton", { Size = UDim2.new(1,-8,0,25), Position = UDim2.fromOffset(4,0), BackgroundTransparency = 1, Text = tostring(option), TextColor3 = self.Theme.Text, Font = Enum.Font.Gotham, TextSize = 10, ZIndex = 22 }, list)
            optionButton.MouseButton1Click:Connect(function()
                selected = option; button.Text = tostring(option); popup:Destroy(); popup = nil
                if settings.Callback then settings.Callback(option) end
            end)
        end
    end)
    return { Get = function() return selected end, Set = function(value) selected = value; button.Text = tostring(value) end }
end

function Library:AddKeybind(settings)
    local card = self:_CreateCard(settings, 58)
    local current = settings.Default or Enum.KeyCode.Unknown
    local listening = false
    local button = makeButton(card, current == Enum.KeyCode.Unknown and "Set key" or current.Name, self.Theme, 26)
    button.Size = UDim2.fromOffset(86, 26)
    button.Position = UDim2.new(1, -98, 0, 16)
    button.MouseButton1Click:Connect(function() listening = true; button.Text = "..." end)
    local connection = UserInputService.InputBegan:Connect(function(input, processed)
        if processed or not listening then return end
        if input.UserInputType == Enum.UserInputType.Keyboard then
            current = input.KeyCode
            listening = false
            button.Text = current == Enum.KeyCode.Escape and "None" or current.Name
            if current == Enum.KeyCode.Escape then current = Enum.KeyCode.Unknown end
            if settings.Callback then settings.Callback(current) end
        end
    end)
    table.insert(self._connections, connection)
    return { Get = function() return current end, Set = function(key) current = key; button.Text = key.Name end }
end

function Library:Notify(settings)
    settings = settings or {}
    local theme = self.Theme
    local toast = create("Frame", {
        AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, 340, 1, -22 - (#self.Notifications * 76)),
        Size = UDim2.fromOffset(310, 64), BackgroundColor3 = theme.Surface,
        BackgroundTransparency = 0.03, BorderSizePixel = 0,
    }, self.Gui)
    corner(toast, 9); stroke(toast, theme.Border)
    local accent = create("Frame", { Size = UDim2.new(0, 3, 1, -18), Position = UDim2.fromOffset(0,9), BackgroundColor3 = theme.Accent, BorderSizePixel = 0 }, toast)
    corner(accent, 3)
    local title = label(toast, settings.Title or "Notification", 11, theme.Text, Enum.Font.GothamBold)
    title.Position = UDim2.fromOffset(14, 9); title.Size = UDim2.new(1,-25,0,17)
    local description = label(toast, settings.Description or "", 9, theme.Muted)
    description.Position = UDim2.fromOffset(14, 29); description.Size = UDim2.new(1,-25,0,24)
    description.TextWrapped = true
    local timer = create("Frame", { Position = UDim2.new(0,0,1,-3), Size = UDim2.new(1,0,0,3), BackgroundColor3 = theme.Accent, BorderSizePixel = 0 }, toast)
    table.insert(self.Notifications, toast)
    local index = #self.Notifications
    toast.Position = UDim2.new(1, 340, 1, -22 - ((index-1)*76))
    tween(toast, 0.28, { Position = UDim2.new(1, -18, 1, -22 - ((index-1)*76)) })
    local duration = math.max(tonumber(settings.Duration) or 3, 0.5)
    tween(timer, duration, { Size = UDim2.new(0,0,0,3) })
    task.delay(duration, function()
        if not toast.Parent then return end
        tween(toast, 0.22, { Position = UDim2.new(1, 340, 1, -22 - ((index-1)*76)), BackgroundTransparency = 1 })
        task.wait(0.24)
        if toast.Parent then toast:Destroy() end
        for i, item in ipairs(self.Notifications) do
            if item == toast then table.remove(self.Notifications, i); break end
        end
        for i, item in ipairs(self.Notifications) do
            if item.Parent then tween(item, 0.2, { Position = UDim2.new(1, -18, 1, -22 - ((i-1)*76)) }) end
        end
    end)
    return toast
end

function Library:Destroy()
    for _, connection in ipairs(self._connections) do pcall(function() connection:Disconnect() end) end
    self._connections = {}
    if self.Gui then self.Gui:Destroy() end
end

return Library
