--!nonstrict
-- Nurpukan UI Library — rebuilt to match original Main Frame code exactly

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local LocalPlayer = Players.LocalPlayer

local Library = {}
Library.__index = Library

local THEME = {
    Background    = Color3.fromRGB(12, 9, 11),
    CardBg        = Color3.fromRGB(18, 13, 16),
    PillBg        = Color3.fromRGB(16, 12, 14),
    SidebarActive = Color3.fromRGB(27, 16, 19),
    Border        = Color3.fromRGB(36, 24, 28),
    BorderActive  = Color3.fromRGB(90, 36, 42),
    Accent        = Color3.fromRGB(246, 92, 82),
    AccentSoft    = Color3.fromRGB(255, 165, 155),
    AccentDark    = Color3.fromRGB(130, 40, 42),
    TextPrimary   = Color3.fromRGB(235, 235, 235),
    TextMuted     = Color3.fromRGB(120, 110, 115),
    TextDim       = Color3.fromRGB(72, 64, 68),
    Divider       = Color3.fromRGB(48, 36, 40),
    BadgeBg       = Color3.fromRGB(25, 18, 22),
    ToggleOff     = Color3.fromRGB(36, 28, 32),
    KnobOff       = Color3.fromRGB(78, 68, 73),
    KnobOn        = Color3.fromRGB(255, 255, 255),
    PopupBg       = Color3.fromRGB(22, 16, 19),
}

local ICONS = {
    Search="rbxassetid://7733911828", Chevron="rbxassetid://7733717447",
    More="rbxassetid://7734021300", Menu="rbxassetid://7733993211",
    Combat="rbxassetid://7734053426", Movement="rbxassetid://7733799901",
    Visuals="rbxassetid://7733774602", Player="rbxassetid://7733954760",
    Misc="rbxassetid://7734056411", Presets="rbxassetid://7733964719",
    AutoBuy="rbxassetid://7733942651", Accounts="rbxassetid://7733765307",
    User="rbxassetid://7733954760", Chart="rbxassetid://7733749837",
    Clock="rbxassetid://7733734762", Compass="rbxassetid://7733720755",
    Signal="rbxassetid://7734058495", Radar="rbxassetid://7734053426",
    Speed="rbxassetid://7733799901", Settings="rbxassetid://7734056411",
}

local TWEEN_FAST = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local TWEEN_SLOW = TweenInfo.new(0.35, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)

Library.Theme = THEME
Library.Icons = ICONS

local function new(c, p, parent)
    local o = Instance.new(c)
    for k, v in pairs(p or {}) do o[k] = v end
    if parent then o.Parent = parent end
    return o
end
local function corner(p, r) return new("UICorner", {CornerRadius = UDim.new(0, r or 6)}, p) end
local function stroke(p, color, thick, trans)
    return new("UIStroke", {Color = color or THEME.Border, Thickness = thick or 1, Transparency = trans or 0}, p)
end
local function tw(obj, info, props) local t = TweenService:Create(obj, info, props); t:Play(); return t end

for _, n in ipairs({"NurpukanUI", "NurpukanPopups", "NurpukanHotbar"}) do
    local e = CoreGui:FindFirstChild(n); if e then e:Destroy() end
end

-- =============================================================================
function Library:CreateWindow(settings)
    settings = settings or {}
    local W = setmetatable({}, Library)
    W.Theme = THEME
    W.Pages = {}
    W.SidebarButtons = {}
    W.RegisteredRows = {}
    W.OpenPopups = {}
    W.ActiveDropdown = nil
    W.Notifications = {}
    W.IsVisible = false
    W._connections = {}

    local keybind = settings.ToggleKey or settings.MinimizeKeybind or Enum.KeyCode.LeftControl
    local keybindName = typeof(keybind) == "EnumItem" and keybind.Name or tostring(keybind)
    W.Settings = { Keybind = keybind, KeybindName = keybindName }
    _G.NurpukanMenuKey = keybindName

    W.Gui = new("ScreenGui", {
        Name = "NurpukanUI", ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling, IgnoreGuiInset = true,
    }, CoreGui)
    W.PopupGui = new("ScreenGui", {
        Name = "NurpukanPopups", ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 100,
        IgnoreGuiInset = true,
    }, CoreGui)

    -- MAIN
    local Main = new("Frame", {
        Name = "MainFrame", Size = UDim2.new(0, 790, 0, 490),
        Position = UDim2.new(0.5, -395, 0.5, -245),
        BackgroundColor3 = THEME.Background, BorderSizePixel = 0,
        ClipsDescendants = false, Visible = false,
    }, W.Gui)
    corner(Main, 12); stroke(Main, THEME.Border, 1.2)
    W.Main = Main

    new("ImageLabel", {
        BackgroundTransparency = 1, Position = UDim2.new(0, -45, 0, -45),
        Size = UDim2.new(1, 90, 1, 90), ZIndex = 0,
        Image = "rbxassetid://5028857084", ImageColor3 = THEME.AccentDark,
        ImageTransparency = 0.83, ScaleType = Enum.ScaleType.Slice,
        SliceCenter = Rect.new(24, 24, 276, 276),
    }, Main)

    -- DRAG
    local dragging, dragStart, startPos
    Main.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true; dragStart = inp.Position; startPos = Main.Position
        end
    end)
    table.insert(W._connections, UserInputService.InputChanged:Connect(function(inp)
        if dragging and inp.UserInputType == Enum.UserInputType.MouseMovement then
            local d = inp.Position - dragStart
            Main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X,
                                      startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end))
    table.insert(W._connections, UserInputService.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
    end))

    -- TOP BAR
    local topBar = new("Frame", { Size = UDim2.new(1, 0, 0, 56), BackgroundTransparency = 1 }, Main)

    -- Logo
    local logoHolder = new("Frame", {
        Size = UDim2.new(0, 64, 0, 64), Position = UDim2.new(0, 52, 0, -4),
        BackgroundTransparency = 1,
    }, topBar)
    new("ImageLabel", {
        Size = UDim2.new(2.1, 0, 2.1, 0), Position = UDim2.new(-0.55, 0, -0.55, 0),
        BackgroundTransparency = 1, Image = "rbxassetid://5028857084",
        ImageColor3 = THEME.Accent, ImageTransparency = 0.58, ZIndex = 1,
    }, logoHolder)
    local logoImg = new("ImageLabel", {
        Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1,
        Image = settings.Logo or "rbxassetid://139568612294283",
        ScaleType = Enum.ScaleType.Fit,
        ImageColor3 = Color3.fromRGB(255, 255, 255), ZIndex = 3,
    }, logoHolder)
    new("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0.0, Color3.fromRGB(255, 175, 165)),
            ColorSequenceKeypoint.new(0.45, Color3.fromRGB(246, 92, 82)),
            ColorSequenceKeypoint.new(1.0, Color3.fromRGB(165, 32, 42)),
        }),
        Rotation = -35,
    }, logoImg)

    -- Search
    local searchBox = new("Frame", {
        Size = UDim2.new(0, 250, 0, 26), Position = UDim2.new(0, 185, 0, 15),
        BackgroundColor3 = THEME.CardBg, BorderSizePixel = 0,
    }, topBar)
    corner(searchBox, 6); stroke(searchBox, THEME.Border, 0.8)
    new("ImageLabel", {
        Size = UDim2.new(0, 13, 0, 13), Position = UDim2.new(0, 9, 0.5, -6.5),
        BackgroundTransparency = 1, Image = ICONS.Search, ImageColor3 = THEME.TextMuted,
    }, searchBox)
    local searchInput = new("TextBox", {
        PlaceholderText = "Search something", PlaceholderColor3 = THEME.TextMuted,
        TextColor3 = THEME.TextPrimary, Font = Enum.Font.Gotham, TextSize = 11,
        Position = UDim2.new(0, 30, 0, 0), Size = UDim2.new(1, -36, 1, 0),
        BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left,
        Text = "",
    }, searchBox)
    searchInput:GetPropertyChangedSignal("Text"):Connect(function()
        local query = searchInput.Text:lower()
        if query == "" then
            for _, row in ipairs(W.RegisteredRows) do
                if row.Frame then row.Frame.Visible = true end
            end
            local activePage = W.ActivePage
            if not activePage then
                for pName in pairs(W.Pages) do activePage = pName break end
            end
            for pName, pFrame in pairs(W.Pages) do
                pFrame.Visible = (pName == activePage)
            end
            return
        end
        local pageHasMatch, firstWithMatch = {}, nil
        for _, row in ipairs(W.RegisteredRows) do
            local match = row.Name and string.find(row.Name, query, 1, true) ~= nil
            if row.Frame then row.Frame.Visible = match == true end
            if match and row.Page then
                pageHasMatch[row.Page] = true
                if not firstWithMatch then firstWithMatch = row.Page end
            end
        end
        local displayPage = W.ActivePage
        if not pageHasMatch[displayPage] and firstWithMatch then
            displayPage = firstWithMatch
        end
        for pName, pFrame in pairs(W.Pages) do
            pFrame.Visible = (pName == displayPage)
        end
    end)
    W.SearchInput = searchInput

    -- Sidebar
    local sidebar = new("Frame", {
        Size = UDim2.new(0, 155, 1, -58), Position = UDim2.new(0, 14, 0, 54),
        BackgroundTransparency = 1,
    }, Main)
    new("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }, sidebar)
    W.Sidebar = sidebar

    -- Footer
    local footer = new("Frame", {
        Size = UDim2.new(0, 160, 0, 28), Position = UDim2.new(0, 18, 1, -38),
        BackgroundTransparency = 1,
    }, Main)
    new("TextLabel", {
        Size = UDim2.new(1, 0, 0, 13), BackgroundTransparency = 1,
        Text = string.lower(LocalPlayer.Name), Font = Enum.Font.GothamBold,
        TextSize = 10, TextColor3 = THEME.TextMuted, TextXAlignment = Enum.TextXAlignment.Left,
    }, footer)
    new("TextLabel", {
        Size = UDim2.new(1, 0, 0, 11), Position = UDim2.new(0, 0, 0, 13),
        BackgroundTransparency = 1, Text = "Nurpukan • " .. keybindName:upper() .. " to toggle",
        Font = Enum.Font.Gotham, TextSize = 7.5, TextColor3 = THEME.TextDim,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, footer)

    -- Content
    local content = new("Frame", {
        Size = UDim2.new(1, -195, 1, -62), Position = UDim2.new(0, 182, 0, 54),
        BackgroundTransparency = 1,
    }, Main)
    W.Content = content

    -- Menu toggle with animation
    table.insert(W._connections, UserInputService.InputBegan:Connect(function(inp, gp)
        if gp then return end
        local wanted = _G.NurpukanMenuKey or "LeftControl"
        local wantedKey = Enum.KeyCode[wanted]
        if wantedKey and inp.KeyCode == wantedKey then
            W:CloseAllPopups()
            if not W.IsVisible then
                W.IsVisible = true
                Main.Visible = true
                Main.Position = UDim2.new(0.5, -395, 0.5, -215)
                tw(Main, TWEEN_SLOW, { Position = UDim2.new(0.5, -395, 0.5, -245) })
            else
                local t = tw(Main, TWEEN_SLOW, { Position = UDim2.new(0.5, -395, 0.5, -215) })
                W.IsVisible = false
                t.Completed:Connect(function()
                    if not W.IsVisible then Main.Visible = false end
                end)
            end
        end
    end))

    return W
end

-- =============================================================================
function Library:AddCategory(name, order)
    new("TextLabel", {
        Size = UDim2.new(1, 0, 0, 20),
        LayoutOrder = order or (#self.SidebarButtons + 1),
        BackgroundTransparency = 1,
        Text = "   " .. (name or ""):upper(),
        Font = Enum.Font.GothamBold, TextSize = 9,
        TextColor3 = THEME.TextDim, TextXAlignment = Enum.TextXAlignment.Left,
    }, self.Sidebar)
end

function Library:AddSidebarItem(name, iconId, default, order)
    local page = new("Frame", {
        Name = name .. "Page", Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1, Visible = false,
    }, self.Content)

    local c1 = new("ScrollingFrame", {
        Size = UDim2.new(0.485, 0, 1, 0), BackgroundTransparency = 1,
        ScrollBarThickness = 0, CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
    }, page)
    local c2 = new("ScrollingFrame", {
        Size = UDim2.new(0.485, 0, 1, 0), Position = UDim2.new(0.515, 0, 0, 0),
        BackgroundTransparency = 1, ScrollBarThickness = 0,
        CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
    }, page)
    for _, col in ipairs({c1, c2}) do
        new("UIListLayout", { Padding = UDim.new(0, 12), SortOrder = Enum.SortOrder.LayoutOrder }, col)
    end
    self.Pages[name] = page

    local btn = new("TextButton", {
        Size = UDim2.new(1, -4, 0, 29), LayoutOrder = order,
        BackgroundColor3 = default and THEME.SidebarActive or THEME.Background,
        BackgroundTransparency = default and 0 or 1,
        Text = "", AutoButtonColor = false,
    }, self.Sidebar)
    corner(btn, 6)
    local btnStroke = stroke(btn, default and THEME.BorderActive or Color3.fromRGB(0, 0, 0),
                             1, default and 0 or 1)

    local icon = new("ImageLabel", {
        Size = UDim2.new(0, 14, 0, 14), Position = UDim2.new(0, 9, 0.5, -7),
        BackgroundTransparency = 1, Image = iconId or ICONS.Misc,
        ImageColor3 = default and THEME.Accent or THEME.TextMuted,
    }, btn)
    local title = new("TextLabel", {
        Size = UDim2.new(1, -32, 1, 0), Position = UDim2.new(0, 30, 0, 0),
        BackgroundTransparency = 1, Text = name, Font = Enum.Font.GothamMedium,
        TextSize = 11, TextColor3 = default and THEME.TextPrimary or THEME.TextMuted,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, btn)

    self.SidebarButtons[name] = { Btn = btn, Icon = icon, Title = title, Stroke = btnStroke }

    btn.MouseEnter:Connect(function()
        if not self.Pages[name] or not self.Pages[name].Visible then
            tw(title, TWEEN_FAST, { TextColor3 = THEME.TextPrimary })
            tw(icon, TWEEN_FAST, { ImageColor3 = THEME.TextPrimary })
        end
    end)
    btn.MouseLeave:Connect(function()
        if not self.Pages[name] or not self.Pages[name].Visible then
            tw(title, TWEEN_FAST, { TextColor3 = THEME.TextMuted })
            tw(icon, TWEEN_FAST, { ImageColor3 = THEME.TextMuted })
        end
    end)
    btn.MouseButton1Click:Connect(function() self:SwitchPage(name) end)

    return { Page = page, Col1 = c1, Col2 = c2, Name = name }
end

function Library:SwitchPage(name)
    self.ActivePage = name
    self:CloseAllPopups()
    for pageName, frame in pairs(self.Pages) do
        frame.Visible = (pageName == name)
    end
    for sidebarName, tab in pairs(self.SidebarButtons) do
        local isActive = (sidebarName == name)
        tw(tab.Btn, TWEEN_FAST, {
            BackgroundTransparency = isActive and 0 or 1,
            BackgroundColor3 = isActive and THEME.SidebarActive or THEME.Background,
        })
        tw(tab.Stroke, TWEEN_FAST, {
            Transparency = isActive and 0 or 1,
            Color = isActive and THEME.BorderActive or Color3.fromRGB(0, 0, 0),
        })
        tw(tab.Icon, TWEEN_FAST, { ImageColor3 = isActive and THEME.Accent or THEME.TextMuted })
        tw(tab.Title, TWEEN_FAST, { TextColor3 = isActive and THEME.TextPrimary or THEME.TextMuted })
    end
end

function Library:CloseAllPopups()
    local copy = {}
    for popup, data in pairs(self.OpenPopups) do
        copy[popup] = data
    end
    self.OpenPopups = {}
    self.ActiveDropdown = nil
    for popup, data in pairs(copy) do
        if type(data) == "table" and data.closeFn then
            pcall(data.closeFn)
        elseif popup and popup.Parent then
            pcall(function() popup:Destroy() end)
        end
    end
end

function Library:AddCard(pageHandle, column, title, order)
    local parent = column == 2 and pageHandle.Col2 or pageHandle.Col1
    local card = new("Frame", {
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = THEME.CardBg, BorderSizePixel = 0,
        LayoutOrder = order or 1,
    }, parent)
    card:SetAttribute("PageName", pageHandle.Name)
    corner(card, 8); stroke(card, THEME.Border, 0.8)
    new("UIPadding", {
        PaddingTop = UDim.new(0, 11), PaddingBottom = UDim.new(0, 13),
        PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12),
    }, card)
    new("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder }, card)

    local header = new("Frame", {
        Size = UDim2.new(1, 0, 0, 18), BackgroundTransparency = 1, LayoutOrder = 0,
    }, card)
    new("TextLabel", {
        Size = UDim2.new(1, -20, 1, 0), BackgroundTransparency = 1,
        Text = title or "", Font = Enum.Font.GothamBold, TextSize = 12,
        TextColor3 = THEME.TextPrimary, TextXAlignment = Enum.TextXAlignment.Left,
    }, header)
    new("ImageLabel", {
        Size = UDim2.new(0, 12, 0, 12), Position = UDim2.new(1, -12, 0.5, -6),
        BackgroundTransparency = 1, Image = ICONS.Chevron, ImageColor3 = THEME.Accent,
    }, header)

    return card
end

-- =============================================================================
function Library:AddToggle(card, title, description, default, _unused, callback, id)
    local hasDesc = description ~= nil and description ~= ""
    local height = hasDesc and 34 or 25

    local row = new("Frame", {
        Size = UDim2.new(1, 0, 0, height), BackgroundTransparency = 1,
    }, card)

    new("TextLabel", {
        Size = UDim2.new(1, -50, 0, hasDesc and 16 or height),
        BackgroundTransparency = 1, Text = title or "",
        Font = Enum.Font.GothamMedium, TextSize = 11, TextColor3 = THEME.TextPrimary,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = hasDesc and Enum.TextYAlignment.Top or Enum.TextYAlignment.Center,
    }, row)
    if hasDesc then
        new("TextLabel", {
            Size = UDim2.new(1, -50, 0, 12), Position = UDim2.new(0, 0, 0, 18),
            BackgroundTransparency = 1, Text = description,
            Font = Enum.Font.Gotham, TextSize = 9, TextColor3 = THEME.TextMuted,
            TextXAlignment = Enum.TextXAlignment.Left,
        }, row)
    end

    local state = default == true
    local switch = new("TextButton", {
        Size = UDim2.new(0, 34, 0, 18), Position = UDim2.new(1, -34, 0.5, -9),
        BackgroundColor3 = state and THEME.Accent or THEME.ToggleOff,
        Text = "", AutoButtonColor = false,
    }, row)
    corner(switch, 20)
    local knob = new("Frame", {
        Size = UDim2.new(0, 12, 0, 12),
        Position = state and UDim2.new(1, -15, 0.5, -6) or UDim2.new(0, 3, 0.5, -6),
        BackgroundColor3 = state and THEME.KnobOn or THEME.KnobOff,
        BorderSizePixel = 0,
    }, switch)
    corner(knob, 20)

    local function set(v, fire)
        state = v == true
        tw(switch, TWEEN_FAST, { BackgroundColor3 = state and THEME.Accent or THEME.ToggleOff })
        tw(knob, TWEEN_FAST, {
            Position = state and UDim2.new(1, -15, 0.5, -6) or UDim2.new(0, 3, 0.5, -6),
            BackgroundColor3 = state and THEME.KnobOn or THEME.KnobOff,
        })
        if fire and callback then callback(state) end
    end
    switch.MouseButton1Click:Connect(function() set(not state, true) end)
    set(state, false)

    local searchName = (id and id:lower()) or (title and title:lower()) or ""
    table.insert(self.RegisteredRows, { Frame = row, Name = searchName, Page = card:GetAttribute("PageName") })

    return { Set = function(_, v) set(v, true) end, Get = function() return state end, Row = row }
end

function Library:AddSlider(card, title, min, max, default, callback, id)
    local row = new("Frame", { Size = UDim2.new(1, 0, 0, 35), BackgroundTransparency = 1 }, card)
    new("TextLabel", {
        Size = UDim2.new(1, -60, 0, 16), BackgroundTransparency = 1,
        Text = title or "", Font = Enum.Font.GothamMedium, TextSize = 11,
        TextColor3 = THEME.TextPrimary, TextXAlignment = Enum.TextXAlignment.Left,
    }, row)

    local value = math.clamp(default or min, min, max)
    local valueLbl = new("TextLabel", {
        Size = UDim2.new(0, 55, 0, 16), Position = UDim2.new(1, -55, 0, 0),
        BackgroundTransparency = 1, Text = tostring(value),
        Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = THEME.AccentSoft,
        TextXAlignment = Enum.TextXAlignment.Right,
    }, row)

    local bar = new("TextButton", {
        Size = UDim2.new(1, 0, 0, 5), Position = UDim2.new(0, 0, 0, 25),
        BackgroundColor3 = THEME.ToggleOff, Text = "", AutoButtonColor = false,
        BorderSizePixel = 0,
    }, row)
    corner(bar, 5)
    local fill = new("Frame", {
        Size = UDim2.new((value - min) / (max - min), 0, 1, 0),
        BackgroundColor3 = THEME.Accent, BorderSizePixel = 0,
    }, bar)
    corner(fill, 5)

    local dragging = false

    -- авто-детект шага: если min/max дробные, используем шаг 0.5
    local useDecimals = (min % 1 ~= 0) or (max % 1 ~= 0)
    local step = useDecimals and 0.5 or 1
    local range = max - min

    local function update(x)
        local a = math.clamp((x - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)
        local raw = min + range * a
        value = math.floor(raw / step + 0.5) * step
        if value < min then value = min end
        if value > max then value = max end
        local snapped = (range > 0) and ((value - min) / range) or 0
        fill.Size = UDim2.new(snapped, 0, 1, 0)
        valueLbl.Text = useDecimals and string.format("%.1f", value) or tostring(math.floor(value + 0.5))
        if callback then callback(value) end
    end
    
    bar.MouseButton1Down:Connect(function()
        dragging = true; update(UserInputService:GetMouseLocation().X)
    end)
    table.insert(self._connections, UserInputService.InputChanged:Connect(function(inp)
        if dragging and inp.UserInputType == Enum.UserInputType.MouseMovement then update(inp.Position.X) end
    end))
    table.insert(self._connections, UserInputService.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
    end))

    local searchName = (id and id:lower()) or (title and title:lower()) or ""
    table.insert(self.RegisteredRows, { Frame = row, Name = searchName, Page = card:GetAttribute("PageName") })

    return {
        Get = function() return value end,
        Set = function(_, v)
            value = math.clamp(v, min, max)
            local a = (value - min) / (max - min)
            fill.Size = UDim2.new(a, 0, 1, 0); valueLbl.Text = tostring(value)
        end,
        Row = row,
    }
end

function Library:AddDropdown(card, title, options, default, callback, id)
    local row = new("Frame", { Size = UDim2.new(1, 0, 0, 21), BackgroundTransparency = 1 }, card)
    new("TextLabel", {
        Size = UDim2.new(1, -100, 1, 0), BackgroundTransparency = 1,
        Text = title or "", Font = Enum.Font.GothamMedium, TextSize = 11,
        TextColor3 = THEME.TextPrimary, TextXAlignment = Enum.TextXAlignment.Left,
    }, row)

    local selected = default or (options and options[1])
    local valueBtn = new("TextButton", {
        Size = UDim2.new(0, 95, 0, 18), Position = UDim2.new(1, -95, 0.5, -9),
        BackgroundColor3 = THEME.BadgeBg, Text = tostring(selected or "Select..."),
        Font = Enum.Font.GothamMedium, TextSize = 9.5,
        TextColor3 = THEME.TextPrimary, AutoButtonColor = false,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, row)
    corner(valueBtn, 4); stroke(valueBtn, THEME.Border, 0.8)
    new("ImageLabel", {
        Size = UDim2.new(0, 10, 0, 10), Position = UDim2.new(1, -14, 0.5, -5),
        BackgroundTransparency = 1, Image = ICONS.Chevron, ImageColor3 = THEME.TextMuted,
    }, valueBtn)

    local handle = { Button = valueBtn, Value = selected, Row = row }

    valueBtn.MouseButton1Click:Connect(function()
        if self.ActiveDropdown == handle then self:CloseAllPopups() return end
        self:CloseAllPopups()

        local absPos = valueBtn.AbsolutePosition
        local absSize = valueBtn.AbsoluteSize
        local popupH = math.min(#options * 22 + 6, 160)

        local popup = new("Frame", {
            Position = UDim2.fromOffset(absPos.X, absPos.Y + absSize.Y + 2),
            Size = UDim2.fromOffset(math.max(absSize.X, 120), popupH),
            BackgroundColor3 = THEME.PopupBg, BorderSizePixel = 0, ZIndex = 10,
        }, self.PopupGui)
        corner(popup, 6); stroke(popup, THEME.BorderActive, 1)
        new("UIListLayout", { Padding = UDim.new(0, 1) }, popup)
        new("UIPadding", {
            PaddingTop = UDim.new(0, 3), PaddingBottom = UDim.new(0, 3),
            PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 4),
        }, popup)

        for _, opt in ipairs(options) do
            local optBtn = new("TextButton", {
                Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1,
                Text = tostring(opt), Font = Enum.Font.GothamMedium, TextSize = 10,
                TextColor3 = (opt == selected) and THEME.Accent or THEME.TextPrimary,
                TextXAlignment = Enum.TextXAlignment.Left, AutoButtonColor = false,
            }, popup)
            new("UIPadding", { PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 4) }, optBtn)
            optBtn.MouseEnter:Connect(function()
                tw(optBtn, TWEEN_FAST, { BackgroundColor3 = THEME.SidebarActive, BackgroundTransparency = 0 })
            end)
            optBtn.MouseLeave:Connect(function()
                tw(optBtn, TWEEN_FAST, { BackgroundTransparency = 1 })
            end)
            optBtn.MouseButton1Click:Connect(function()
                selected = opt; handle.Value = opt
                valueBtn.Text = tostring(opt)
                self:CloseAllPopups()
                if callback then callback(opt) end
            end)
        end

        self.OpenPopups[popup] = handle
        self.ActiveDropdown = handle
    end)

    local searchName = (id and id:lower()) or (title and title:lower()) or ""
    table.insert(self.RegisteredRows, { Frame = row, Name = searchName, Page = card:GetAttribute("PageName") })

    return {
        Get = function() return handle.Value end,
        Set = function(_, v) handle.Value = v; valueBtn.Text = tostring(v) end,
        Row = row,
    }
end

function Library:AddButton(card, title, callback, id)
    local btn = new("TextButton", {
        Size = UDim2.new(1, 0, 0, 21), BackgroundColor3 = THEME.Accent,
        Text = title or "Button", Font = Enum.Font.GothamBold, TextSize = 11,
        TextColor3 = THEME.TextPrimary, AutoButtonColor = false, BorderSizePixel = 0,
    }, card)
    corner(btn, 4)
    btn.MouseEnter:Connect(function() tw(btn, TWEEN_FAST, { BackgroundColor3 = THEME.AccentDark }) end)
    btn.MouseLeave:Connect(function() tw(btn, TWEEN_FAST, { BackgroundColor3 = THEME.Accent }) end)
    btn.MouseButton1Click:Connect(function() if callback then task.spawn(callback) end end)

    local searchName = (id and id:lower()) or (title and title:lower()) or ""
    table.insert(self.RegisteredRows, { Frame = btn, Name = searchName, Page = card:GetAttribute("PageName") })

    return { Instance = btn }
end

function Library:AddColorPicker(card, title, default, callback, id)
    local cardPage = card:GetAttribute("PageName")
    local searchName = (id and id:lower()) or (title and title:lower()) or ""

    local function hexToCol(hex)
        hex = (hex or "#FFFFFF"):gsub("#", "")
        if #hex < 6 then return Color3.new(1, 1, 1) end
        return Color3.new(
            (tonumber(hex:sub(1, 2), 16) or 255) / 255,
            (tonumber(hex:sub(3, 4), 16) or 255) / 255,
            (tonumber(hex:sub(5, 6), 16) or 255) / 255)
    end

    local row = new("Frame", { Size = UDim2.new(1, 0, 0, 21), BackgroundTransparency = 1 }, card)
    new("TextLabel", {
        Size = UDim2.new(1, -80, 1, 0), BackgroundTransparency = 1,
        Text = title or "", Font = Enum.Font.GothamMedium, TextSize = 11,
        TextColor3 = THEME.TextPrimary, TextXAlignment = Enum.TextXAlignment.Left,
    }, row)

    local preview = new("TextButton", {
        Size = UDim2.new(0, 40, 0, 16), Position = UDim2.new(1, -60, 0.5, -8),
        BackgroundColor3 = hexToCol(default), Text = "", AutoButtonColor = false,
    }, row)
    corner(preview, 3); stroke(preview, THEME.Border, 1)

    local hexLbl = new("TextLabel", {
        Size = UDim2.new(0, 18, 1, 0), Position = UDim2.new(1, -18, 0, 0),
        BackgroundTransparency = 1, Text = default:gsub("#", ""):sub(1, 3):upper(),
        Font = Enum.Font.GothamBold, TextSize = 8, TextColor3 = THEME.TextMuted,
    }, row)

    local currentHex = default:gsub("#", ""):upper()
    local popup = nil
    local popupConnections = {}

    local function closePopup()
        for _, c in ipairs(popupConnections) do c:Disconnect() end
        popupConnections = {}
        if popup then
            self.OpenPopups[popup] = nil
            pcall(function() popup:Destroy() end)
            popup = nil
        end
    end

    local function parseHex(hex)
        hex = hex:gsub("#", "")
        if #hex ~= 6 then return nil end
        local r = tonumber(hex:sub(1, 2), 16)
        local g = tonumber(hex:sub(3, 4), 16)
        local b = tonumber(hex:sub(5, 6), 16)
        if not r or not g or not b then return nil end
        return Color3.fromRGB(r, g, b)
    end

    local function calcPopupPos(anchor, size)
        local absPos = anchor.AbsolutePosition
        local absSize = anchor.AbsoluteSize
        local viewport = workspace.CurrentCamera.ViewportSize
        local px = absPos.X + absSize.X - size.X
        local py = absPos.Y + absSize.Y + 4
        if px < 0 then px = 0 end
        if px + size.X > viewport.X then px = viewport.X - size.X end
        if py + size.Y > viewport.Y then py = absPos.Y - size.Y - 4 end
        if py < 0 then py = 0 end
        return UDim2.fromOffset(px, py)
    end

    local function openPopup()
        if popup then closePopup() return end
        self:CloseAllPopups()

        local POP_W, POP_H = 210, 200
        popup = new("Frame", {
            Size = UDim2.fromOffset(POP_W, POP_H),
            BackgroundColor3 = THEME.PopupBg,
            BorderSizePixel = 0, ZIndex = 10,
        }, self.PopupGui)
        corner(popup, 6); stroke(popup, THEME.BorderActive, 1)
        popup.Position = calcPopupPos(preview, Vector2.new(POP_W, POP_H))

        local hexBox = new("TextBox", {
            Size = UDim2.new(1, -12, 0, 20), Position = UDim2.new(0, 6, 0, 6),
            BackgroundColor3 = THEME.BadgeBg, Text = currentHex,
            PlaceholderText = "RRGGBB", Font = Enum.Font.GothamBold,
            TextSize = 10, TextColor3 = THEME.TextPrimary, ClearTextOnFocus = false,
            TextXAlignment = Enum.TextXAlignment.Center,
        }, popup)
        corner(hexBox, 4); stroke(hexBox, THEME.Border, 1)

        local SQ_W, SQ_H = 190, 100
        local sv = new("Frame", {
            Size = UDim2.fromOffset(SQ_W, SQ_H), Position = UDim2.fromOffset(10, 34),
            BackgroundColor3 = Color3.fromRGB(255, 0, 0), BorderSizePixel = 0,
            ClipsDescendants = true,
        }, popup)
        corner(sv, 4)

        local satOverlay = new("Frame", {
            Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = Color3.new(1, 1, 1),
            BorderSizePixel = 0,
        }, sv)
        new("UIGradient", {
            Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.new(1, 1, 1)),
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0),
                NumberSequenceKeypoint.new(1, 1),
            }),
            Rotation = 0,
        }, satOverlay)

        local valOverlay = new("Frame", {
            Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = Color3.new(0, 0, 0),
            BorderSizePixel = 0,
        }, sv)
        new("UIGradient", {
            Color = ColorSequence.new(Color3.new(0, 0, 0), Color3.new(0, 0, 0)),
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 1),
                NumberSequenceKeypoint.new(1, 0),
            }),
            Rotation = 90,
        }, valOverlay)

        stroke(sv, THEME.Border, 1)

        local dot = new("Frame", {
            Size = UDim2.fromOffset(10, 10), AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 5,
        }, sv)
        corner(dot, 999); stroke(dot, Color3.new(0, 0, 0), 1.5)

        local HUE_Y = 34 + SQ_H + 12
        local hueHit = new("TextButton", {
            Size = UDim2.fromOffset(SQ_W, 14), Position = UDim2.fromOffset(10, HUE_Y),
            BackgroundTransparency = 1, Text = "", AutoButtonColor = false,
        }, popup)

        local hueBar = new("Frame", {
            Size = UDim2.new(1, 0, 0, 10), Position = UDim2.new(0, 0, 0.5, -5),
            BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0,
        }, hueHit)
        corner(hueBar, 999)

        new("UIGradient", {
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0.000, Color3.fromRGB(255, 0, 0)),
                ColorSequenceKeypoint.new(0.167, Color3.fromRGB(255, 255, 0)),
                ColorSequenceKeypoint.new(0.333, Color3.fromRGB(0, 255, 0)),
                ColorSequenceKeypoint.new(0.500, Color3.fromRGB(0, 255, 255)),
                ColorSequenceKeypoint.new(0.667, Color3.fromRGB(0, 0, 255)),
                ColorSequenceKeypoint.new(0.833, Color3.fromRGB(255, 0, 255)),
                ColorSequenceKeypoint.new(1.000, Color3.fromRGB(255, 0, 0)),
            }),
        }, hueBar)

        local hueKnob = new("Frame", {
            Size = UDim2.fromOffset(6, 14), AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0, 0, 0.5, 0),
            BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 5,
        }, hueBar)
        corner(hueKnob, 3); stroke(hueKnob, Color3.new(0, 0, 0), 1)

        local prevBar = new("Frame", {
            Size = UDim2.fromOffset(SQ_W, 10), Position = UDim2.fromOffset(10, HUE_Y + 22),
            BackgroundColor3 = hexToCol(currentHex), BorderSizePixel = 0,
        }, popup)
        corner(prevBar, 999); stroke(prevBar, THEME.Border, 1)

        local h, s, v = Color3.toHSV(hexToCol(currentHex))

        local function updateAll()
            sv.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
            dot.Position = UDim2.new(s, 0, 1 - v, 0)
            hueKnob.Position = UDim2.new(h, 0, 0.5, 0)
            local col = Color3.fromHSV(h, s, v)
            local r = math.floor(col.R * 255 + 0.5)
            local g = math.floor(col.G * 255 + 0.5)
            local b = math.floor(col.B * 255 + 0.5)
            prevBar.BackgroundColor3 = col
            preview.BackgroundColor3 = col
            currentHex = string.format("%02X%02X%02X", r, g, b)
            hexLbl.Text = currentHex:sub(1, 3)
            if not hexBox:IsFocused() then hexBox.Text = currentHex end
            if callback then callback("#" .. currentHex) end
        end

        local svDrag = false
        local function updateSVFromPos(mx, my)
            local relX = math.clamp((mx - sv.AbsolutePosition.X) / sv.AbsoluteSize.X, 0, 1)
            local relY = math.clamp((my - sv.AbsolutePosition.Y) / sv.AbsoluteSize.Y, 0, 1)
            s = relX
            v = 1 - relY
            updateAll()
        end

        local svClick = new("TextButton", {
            Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1,
            Text = "", ZIndex = 6,
        }, sv)
        svClick.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                svDrag = true
                updateSVFromPos(input.Position.X, input.Position.Y)
            end
        end)
        table.insert(popupConnections, UserInputService.InputChanged:Connect(function(input)
            if svDrag and input.UserInputType == Enum.UserInputType.MouseMovement then
                updateSVFromPos(input.Position.X, input.Position.Y)
            end
        end))
        table.insert(popupConnections, UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 then svDrag = false end
        end))

        local hDrag = false
        local function updateHueFromX(x)
            local rel = math.clamp((x - hueBar.AbsolutePosition.X) / hueBar.AbsoluteSize.X, 0, 1)
            h = rel
            updateAll()
        end

        hueHit.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                hDrag = true
                updateHueFromX(input.Position.X)
            end
        end)
        table.insert(popupConnections, UserInputService.InputChanged:Connect(function(input)
            if hDrag and input.UserInputType == Enum.UserInputType.MouseMovement then
                updateHueFromX(input.Position.X)
            end
        end))
        table.insert(popupConnections, UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 then hDrag = false end
        end))

        hexBox.FocusLost:Connect(function()
            local col = parseHex(hexBox.Text)
            if col then
                h, s, v = Color3.toHSV(col)
                updateAll()
            else
                hexBox.Text = currentHex
            end
        end)

        updateAll()
        self.OpenPopups[popup] = { closeFn = closePopup }
    end

    preview.MouseButton1Click:Connect(openPopup)
    if callback then callback("#" .. currentHex) end

    table.insert(self.RegisteredRows, { Frame = row, Name = searchName, Page = cardPage })

    return {
        Get = function() return "#" .. currentHex end,
        Set = function(_, hex)
            currentHex = hex:gsub("#", ""):upper()
            preview.BackgroundColor3 = hexToCol(currentHex)
            hexLbl.Text = currentHex:sub(1, 3)
        end,
        Row = row,
    }
end


function Library:SetSetting(name, value)
    if name == "Keybind" and typeof(value) == "EnumItem" then
        self.Settings.Keybind = value
        self.Settings.KeybindName = value.Name
        _G.NurpukanMenuKey = value.Name
    end
end

function Library:Notify(settings)
    settings = settings or {}
    local toast = new("Frame", {
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, 340, 1, -22 - (#self.Notifications * 76)),
        Size = UDim2.fromOffset(310, 64),
        BackgroundColor3 = THEME.PopupBg, BackgroundTransparency = 0.03, BorderSizePixel = 0,
    }, self.Gui)
    corner(toast, 9); stroke(toast, THEME.Border, 1)
    local bar = new("Frame", {
        Size = UDim2.new(0, 3, 1, -18), Position = UDim2.fromOffset(0, 9),
        BackgroundColor3 = THEME.Accent, BorderSizePixel = 0,
    }, toast)
    corner(bar, 3)
    new("TextLabel", {
        Size = UDim2.new(1, -25, 0, 17), Position = UDim2.fromOffset(14, 9),
        BackgroundTransparency = 1, Text = settings.Title or "Notification",
        Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = THEME.TextPrimary,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, toast)
    new("TextLabel", {
        Size = UDim2.new(1, -25, 0, 24), Position = UDim2.fromOffset(14, 29),
        BackgroundTransparency = 1, Text = settings.Description or "",
        Font = Enum.Font.Gotham, TextSize = 9, TextColor3 = THEME.TextMuted,
        TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
        TextWrapped = true,
    }, toast)
    local timer = new("Frame", {
        Position = UDim2.new(0, 0, 1, -3), Size = UDim2.new(1, 0, 0, 3),
        BackgroundColor3 = THEME.Accent, BorderSizePixel = 0,
    }, toast)

    table.insert(self.Notifications, toast)
    local idx = #self.Notifications
    tw(toast, TWEEN_FAST, { Position = UDim2.new(1, -18, 1, -22 - ((idx - 1) * 76)) })

    local duration = math.max(tonumber(settings.Duration) or 3, 0.5)
    tw(timer, TweenInfo.new(duration, Enum.EasingStyle.Linear), { Size = UDim2.new(0, 0, 0, 3) })

    task.delay(duration, function()
        if not toast.Parent then return end
        tw(toast, TWEEN_FAST, {
            Position = UDim2.new(1, 340, 1, -22 - ((idx - 1) * 76)),
            BackgroundTransparency = 1,
        })
        task.wait(0.24)
        if toast.Parent then toast:Destroy() end
        for i, item in ipairs(self.Notifications) do
            if item == toast then table.remove(self.Notifications, i); break end
        end
        for i, item in ipairs(self.Notifications) do
            if item.Parent then
                tw(item, TWEEN_FAST, { Position = UDim2.new(1, -18, 1, -22 - ((i - 1) * 76)) })
            end
        end
    end)
    return toast
end

function Library:Destroy()
    for _, c in ipairs(self._connections) do pcall(function() c:Disconnect() end) end
    if self.Gui then self.Gui:Destroy() end
    if self.PopupGui then self.PopupGui:Destroy() end
end

return Library
