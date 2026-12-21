--!nonstrict
--[[
    Nurpukan UI Library — полный переписыв
    Ориентировано на оригинальный Nurpukan script:
      · ScreenGui "NurpukanUI" (main) + "NurpukanPopups" (dropdowns)
      · Поиск через registeredRows
      · Dropdown → popup в отдельном ScreenGui
      · Keybind capture через KeybindListening
      · CloseAllPopups + ActiveDropdown
      · _G.NurpukanMenuKey для toggle
      · HUD container + HudScale
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")

local Library = {}
Library.__index = Library

-- =============================================================================
-- THEME (точная палитра из оригинала)
-- =============================================================================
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
    Search    = "rbxassetid://7733911828",
    Chevron   = "rbxassetid://7733717447",
    More      = "rbxassetid://7734021300",
    Menu      = "rbxassetid://7733993211",
    Combat    = "rbxassetid://7734053426",
    Movement  = "rbxassetid://7733799901",
    Visuals   = "rbxassetid://7733774602",
    Player    = "rbxassetid://7733954760",
    Misc      = "rbxassetid://7734056411",
    Presets   = "rbxassetid://7733964719",
    AutoBuy   = "rbxassetid://7733942651",
    Accounts  = "rbxassetid://7733765307",
    User      = "rbxassetid://7733954760",
    Chart     = "rbxassetid://7733749837",
    Clock     = "rbxassetid://7733734762",
    Compass   = "rbxassetid://7733720755",
    Signal    = "rbxassetid://7734058495",
    Radar     = "rbxassetid://7734053426",
    Speed     = "rbxassetid://7733799901",
    Settings  = "rbxassetid://7734056411",
}

Library.Theme = THEME
Library.Icons = ICONS

local TWEEN_FAST = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local TWEEN_MED  = TweenInfo.new(0.22, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)

-- =============================================================================
-- HELPERS
-- =============================================================================
local function new(class, props, parent)
    local obj = Instance.new(class)
    for k, v in pairs(props or {}) do obj[k] = v end
    if parent then obj.Parent = parent end
    return obj
end

local function corner(p, r)
    return new("UICorner", { CornerRadius = UDim.new(0, r or 8) }, p)
end

local function stroke(p, c, t, tr)
    return new("UIStroke", {
        Color = c or THEME.Border, Thickness = t or 1, Transparency = tr or 0,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    }, p)
end

local function tween(obj, info, props)
    local t = TweenService:Create(obj, info, props)
    t:Play()
    return t
end

local function pad(p, t, b, l, r)
    return new("UIPadding", {
        PaddingTop = UDim.new(0, t or 0), PaddingBottom = UDim.new(0, b or 0),
        PaddingLeft = UDim.new(0, l or 0), PaddingRight = UDim.new(0, r or 0),
    }, p)
end

local function lbl(parent, text, size, color, font)
    return new("TextLabel", {
        BackgroundTransparency = 1,
        Text = text or "",
        TextColor3 = color or THEME.TextPrimary,
        Font = font or Enum.Font.Gotham,
        TextSize = size or 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        BorderSizePixel = 0,
    }, parent)
end

local function getGuiParent()
    if gethui then
        local ok, h = pcall(gethui)
        if ok and h then return h end
    end
    return CoreGui
end

-- Очистка старых экземпляров
for _, n in ipairs({"NurpukanUI", "NurpukanPopups", "NurpukanHotbar"}) do
    local e = CoreGui:FindFirstChild(n)
    if e then e:Destroy() end
end

-- =============================================================================
-- WINDOW
-- =============================================================================
function Library:CreateWindow(settings)
    settings = settings or {}

    local W = setmetatable({}, Library)
    W.Theme = THEME
    W.Settings = {
        Keybind = settings.MinimizeKeybind or Enum.KeyCode.LeftControl,
        Transparency = settings.Transparency or 0,
    }
    W.Tabs = {}
    W.Sections = {}
    W.SectionOrders = {}
    W.RegisteredRows = {}          -- все строки для поиска
    W.Notifications = {}
    W.OpenPopups = {}              -- активные попапы
    W.ActiveDropdown = nil         -- текущий открытый dropdown
    W.KeybindListening = nil       -- текущий keybind
    W.Visible = true
    W._connections = {}

    local guiParent = getGuiParent()

    W.Gui = new("ScreenGui", {
        Name = "NurpukanUI", ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling, IgnoreGuiInset = true,
    }, guiParent)

    W.PopupGui = new("ScreenGui", {
        Name = "NurpukanPopups", ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 100,
        IgnoreGuiInset = true,
    }, guiParent)

    W.Main = new("Frame", {
        Name = "Main", AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = settings.Size or UDim2.fromOffset(600, 420),
        BackgroundColor3 = THEME.Background,
        BackgroundTransparency = W.Settings.Transparency,
        BorderSizePixel = 0,
    }, W.Gui)
    corner(W.Main, 12); stroke(W.Main, THEME.Border, 1)

    -- TopBar
    local topBar = new("Frame", {
        Name = "TopBar", Size = UDim2.new(1, 0, 0, 44),
        BackgroundColor3 = THEME.CardBg,
        BackgroundTransparency = W.Settings.Transparency,
        BorderSizePixel = 0,
    }, W.Main)
    corner(topBar, 12)
    new("Frame", {
        Size = UDim2.new(1, 0, 0, 12), Position = UDim2.new(0, 0, 1, -12),
        BackgroundColor3 = THEME.CardBg,
        BackgroundTransparency = W.Settings.Transparency,
        BorderSizePixel = 0, ZIndex = 0,
    }, topBar)

    local logo = new("Frame", {
        Size = UDim2.fromOffset(28, 28), Position = UDim2.new(0, 14, 0.5, -14),
        BackgroundColor3 = THEME.AccentDark, BorderSizePixel = 0,
    }, topBar)
    corner(logo, 6)
    new("ImageLabel", {
        Size = UDim2.fromScale(0.7, 0.7), Position = UDim2.fromScale(0.5, 0.5),
        AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1,
        Image = "rbxassetid://139568612294283", ImageColor3 = THEME.TextPrimary,
    }, logo)

    local titleLbl = lbl(topBar, settings.Title or "Nurpukan", 14, THEME.TextPrimary, Enum.Font.GothamBold)
    titleLbl.Position = UDim2.new(0, 50, 0, 8); titleLbl.Size = UDim2.new(0, 200, 0, 16)
    local subLbl = lbl(topBar, "UI Library", 9, THEME.TextDim)
    subLbl.Position = UDim2.new(0, 50, 0, 24); subLbl.Size = UDim2.new(0, 200, 0, 12)

    -- Search
    local searchCont = new("Frame", {
        Size = UDim2.fromOffset(180, 26),
        Position = UDim2.new(0.5, -90, 0.5, -13),
        BackgroundColor3 = THEME.PillBg, BorderSizePixel = 0,
    }, topBar)
    corner(searchCont, 6); local searchStroke = stroke(searchCont, THEME.Border, 1)
    new("ImageLabel", {
        Size = UDim2.fromOffset(14, 14), Position = UDim2.new(0, 8, 0.5, -7),
        BackgroundTransparency = 1, Image = ICONS.Search, ImageColor3 = THEME.TextMuted,
    }, searchCont)
    W.SearchInput = new("TextBox", {
        Size = UDim2.new(1, -30, 1, 0), Position = UDim2.new(0, 26, 0, 0),
        BackgroundTransparency = 1, Font = Enum.Font.Gotham, TextSize = 11,
        TextColor3 = THEME.TextPrimary, PlaceholderText = "Search...",
        PlaceholderColor3 = THEME.TextDim, Text = "",
        TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false,
        ClipsDescendants = true,
    }, searchCont)
    W.SearchInput.Changed:Connect(function() W:FilterRows(W.SearchInput.Text) end)
    W.SearchInput.Focused:Connect(function()
        tween(searchStroke, TWEEN_FAST, { Color = THEME.BorderActive })
    end)
    W.SearchInput.FocusLost:Connect(function()
        tween(searchStroke, TWEEN_FAST, { Color = THEME.Border })
    end)

    -- Close
    local closeBtn = new("TextButton", {
        Size = UDim2.fromOffset(24, 24), Position = UDim2.new(1, -34, 0.5, -12),
        BackgroundColor3 = THEME.PillBg, BorderSizePixel = 0,
        Text = "×", Font = Enum.Font.GothamBold, TextSize = 16,
        TextColor3 = THEME.TextMuted, AutoButtonColor = false,
    }, topBar)
    corner(closeBtn, 6)
    closeBtn.MouseButton1Click:Connect(function()
        W.Main.Visible = false; W.Visible = false
        W:CloseAllPopups()
    end)

    -- Body
    local body = new("Frame", {
        Name = "Body", Size = UDim2.new(1, 0, 1, -44),
        Position = UDim2.new(0, 0, 0, 44), BackgroundTransparency = 1,
    }, W.Main)

    -- Sidebar
    W.Sidebar = new("Frame", {
        Name = "Sidebar", Size = UDim2.new(0, 140, 1, 0),
        BackgroundColor3 = THEME.CardBg,
        BackgroundTransparency = W.Settings.Transparency,
        BorderSizePixel = 0,
    }, body)
    corner(W.Sidebar, 12)
    new("Frame", {
        Size = UDim2.new(1, 0, 0, 12), Position = UDim2.new(0, 0, 0, 0),
        BackgroundColor3 = THEME.CardBg,
        BackgroundTransparency = W.Settings.Transparency,
        BorderSizePixel = 0, ZIndex = 0,
    }, W.Sidebar)

    local sidebarScroll = new("ScrollingFrame", {
        Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1,
        BorderSizePixel = 0, ScrollBarThickness = 2,
        ScrollBarImageColor3 = THEME.Accent,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y, ZIndex = 2,
    }, W.Sidebar)
    new("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }, sidebarScroll)
    pad(sidebarScroll, 8, 8, 8, 8)
    W.SidebarScroll = sidebarScroll

    -- Content
    W.Content = new("Frame", {
        Name = "Content", Size = UDim2.new(1, -140, 1, 0),
        Position = UDim2.new(0, 140, 0, 0), BackgroundTransparency = 1,
    }, body)

    -- Drag
    local dragging, dragStart, startPos
    topBar.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true; dragStart = inp.Position; startPos = W.Main.Position
        end
    end)
    topBar.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
    end)
    table.insert(W._connections, UserInputService.InputChanged:Connect(function(inp)
        if dragging and inp.UserInputType == Enum.UserInputType.MouseMovement then
            local d = inp.Position - dragStart
            W.Main.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + d.X,
                startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end))

    -- Toggle key
    _G.NurpukanMenuKey = W.Settings.Keybind.Name or "LeftControl"
    table.insert(W._connections, UserInputService.InputBegan:Connect(function(inp, gp)
        if gp then return end
        if inp.KeyCode == W.Settings.Keybind then
            W.Visible = not W.Visible
            W.Main.Visible = W.Visible
            if not W.Visible then W:CloseAllPopups() end
        end
    end))

    -- Outside click closes popups
    table.insert(W._connections, UserInputService.InputBegan:Connect(function(inp, gp)
        if gp then return end
        if inp.UserInputType == Enum.UserInputType.MouseButton1 then
            if W.ActiveDropdown then W:CloseAllPopups() end
        end
    end))

    return W
end

-- =============================================================================
-- POPUP / SEARCH / MISC
-- =============================================================================
function Library:CloseAllPopups()
    for _, p in pairs(self.OpenPopups) do
        if p and p.Parent then p:Destroy() end
    end
    self.OpenPopups = {}
    self.ActiveDropdown = nil
end

function Library:FilterRows(query)
    query = string.lower(query or "")
    for _, row in ipairs(self.RegisteredRows) do
        if row.Container and row.Container.Parent then
            local match = (query == "") or (row.Search and string.find(string.lower(row.Search), query, 1, true))
            row.Container.Visible = match
            if row.Section then
                local anyVisible = false
                for _, r2 in ipairs(self.RegisteredRows) do
                    if r2.Section == row.Section and r2.Container and r2.Container.Visible then
                        anyVisible = true; break
                    end
                end
                row.Section.Visible = anyVisible
            end
        end
    end
end

function Library:SetTheme(newTheme)
    if type(newTheme) ~= "table" then return end
    for k, v in pairs(newTheme) do self.Theme[k] = v end
end

function Library:SetSetting(name, value)
    if name == "Keybind" and typeof(value) == "EnumItem" then
        self.Settings.Keybind = value
        _G.NurpukanMenuKey = value.Name
    elseif name == "Transparency" then
        self.Settings.Transparency = math.clamp(tonumber(value) or 0, 0, 1)
        self.Main.BackgroundTransparency = self.Settings.Transparency
    end
end

function Library:Destroy()
    for _, c in ipairs(self._connections) do pcall(function() c:Disconnect() end) end
    if self.Gui then self.Gui:Destroy() end
    if self.PopupGui then self.PopupGui:Destroy() end
end

-- =============================================================================
-- SIDEBAR SECTIONS
-- =============================================================================
function Library:AddTabSection(settings)
    settings = settings or {}
    local name = settings.Name or "SECTION"
    local order = settings.Order or (#self.Sections + 1)
    local s = lbl(self.SidebarScroll, string.upper(name), 9, THEME.TextDim, Enum.Font.GothamBold)
    s.Size = UDim2.new(1, -8, 0, 22)
    s.LayoutOrder = order * 100
    s.Position = UDim2.fromOffset(4, 0)
    self.SectionOrders[name] = order
    table.insert(self.Sections, s)
    return s
end

-- =============================================================================
-- TAB
-- =============================================================================
function Library:AddTab(settings)
    settings = settings or {}
    local name = settings.Title or ("Tab " .. tostring(#self.Tabs + 1))
    local iconId = settings.Icon
    if type(iconId) == "string" then iconId = ICONS[iconId] or iconId end

    local button = new("TextButton", {
        Size = UDim2.new(1, -6, 0, 34),
        BackgroundColor3 = THEME.PillBg, BackgroundTransparency = 1,
        Text = "", TextColor3 = THEME.TextMuted,
        Font = Enum.Font.GothamMedium, TextSize = 11, AutoButtonColor = false,
        LayoutOrder = (self.SectionOrders[settings.Section] or (#self.Sections + 1)) * 100
                    + (settings.Order or (#self.Tabs + 1)),
    }, self.SidebarScroll)
    corner(button, 7)

    local iconLbl = nil
    if iconId then
        iconLbl = new("ImageLabel", {
            Size = UDim2.fromOffset(14, 14),
            Position = UDim2.new(0, 12, 0.5, -7),
            BackgroundTransparency = 1,
            Image = iconId, ImageColor3 = THEME.TextMuted,
        }, button)
    end
    local textLbl = lbl(button, name, 11, THEME.TextMuted, Enum.Font.GothamMedium)
    textLbl.Position = UDim2.new(0, iconLbl and 34 or 12, 0, 0)
    textLbl.Size = UDim2.new(1, -(iconLbl and 40 or 16), 1, 0)
    textLbl.TextTruncate = Enum.TextTruncate.AtEnd

    local page = new("ScrollingFrame", {
        Name = name, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
        BorderSizePixel = 0, ScrollBarThickness = 2,
        ScrollBarImageColor3 = THEME.Accent,
        CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Visible = false,
    }, self.Content)
    new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, page)
    new("UIPadding", {
        PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 12),
        PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10),
    }, page)

    local tab = { Name = name, Button = button, Page = page,
                  IconLbl = iconLbl, TextLbl = textLbl }
    self.Tabs[name] = tab
    button.MouseButton1Click:Connect(function() self:SetTab(name) end)
    if not self.ActiveTab then self:SetTab(name) end
    return page
end

function Library:SetTab(name)
    for tabName, tab in pairs(self.Tabs) do
        local active = (tabName == name)
        tab.Page.Visible = active
        tab.Button.BackgroundTransparency = active and 0 or 1
        tab.Button.BackgroundColor3 = active and THEME.SidebarActive or THEME.PillBg
        tab.TextLbl.TextColor3 = active and THEME.AccentSoft or THEME.TextMuted
        if tab.IconLbl then
            tab.IconLbl.ImageColor3 = active and THEME.Accent or THEME.TextMuted
        end
    end
    self.ActiveTab = name
end

-- =============================================================================
-- CONTENT SECTION
-- =============================================================================
function Library:AddSection(settings)
    local parent = settings.Tab
    local sec = new("Frame", {
        Size = UDim2.new(1, 0, 0, 22),
        BackgroundTransparency = 1,
    }, parent)
    local t = lbl(sec, string.upper(settings.Name or "SECTION"), 9, THEME.AccentSoft, Enum.Font.GothamBold)
    t.Size = UDim2.new(1, 0, 1, 0)
    new("Frame", {
        Size = UDim2.new(1, 0, 0, 1),
        Position = UDim2.new(0, 0, 1, -1),
        BackgroundColor3 = THEME.Divider, BorderSizePixel = 0,
    }, sec)
    return sec
end

-- =============================================================================
-- ROW (карточка)
-- =============================================================================
function Library:_CreateRow(tab, height, title, description)
    local card = new("Frame", {
        Size = UDim2.new(1, 0, 0, height or 58),
        BackgroundColor3 = THEME.CardBg,
        BorderSizePixel = 0,
    }, tab)
    corner(card, 8); stroke(card, THEME.Border, 1)
    local t = lbl(card, title or "", 11, THEME.TextPrimary, Enum.Font.GothamSemibold)
    t.Position = UDim2.fromOffset(12, description and 9 or 0)
    t.Size = UDim2.new(1, -140, 0, description and 15 or height)
    if description then
        local d = lbl(card, description, 9, THEME.TextMuted)
        d.Position = UDim2.fromOffset(12, 26)
        d.Size = UDim2.new(1, -140, 0, 14)
    end
    return card
end

local function registerRow(self, card, searchStr, section)
    table.insert(self.RegisteredRows, {
        Container = card,
        Search = searchStr or "",
        Section = section,
    })
end

-- =============================================================================
-- PARAGRAPH
-- =============================================================================
function Library:AddParagraph(settings)
    local card = self:_CreateRow(settings.Tab, settings.Description and 58 or 34,
                                 settings.Title, settings.Description)
    registerRow(self, card, (settings.Title or "") .. " " .. (settings.Description or ""))
    return card
end

-- =============================================================================
-- BUTTON
-- =============================================================================
function Library:AddButton(settings)
    local card = self:_CreateRow(settings.Tab, 58, settings.Title, settings.Description)
    local btn = new("TextButton", {
        Size = UDim2.fromOffset(86, 26),
        Position = UDim2.new(1, -98, 0.5, -13),
        BackgroundColor3 = THEME.PillBg, BorderSizePixel = 0,
        Text = settings.ButtonText or "Run",
        TextColor3 = THEME.TextPrimary,
        Font = Enum.Font.GothamMedium, TextSize = 11, AutoButtonColor = false,
    }, card)
    corner(btn, 6); stroke(btn, THEME.Border, 1)
    btn.MouseEnter:Connect(function()
        tween(btn, TWEEN_FAST, { BackgroundColor3 = THEME.SidebarActive })
    end)
    btn.MouseLeave:Connect(function()
        tween(btn, TWEEN_FAST, { BackgroundColor3 = THEME.PillBg })
    end)
    btn.MouseButton1Click:Connect(function()
        if settings.Callback then task.spawn(settings.Callback) end
    end)
    registerRow(self, card, (settings.Title or "") .. " " .. (settings.Description or ""))
    return btn
end

-- =============================================================================
-- TOGGLE
-- =============================================================================
function Library:AddToggle(settings)
    local card = self:_CreateRow(settings.Tab, 58, settings.Title, settings.Description)
    local state = settings.Default == true

    local switch = new("TextButton", {
        Size = UDim2.fromOffset(34, 18),
        Position = UDim2.new(1, -46, 0.5, -9),
        BackgroundColor3 = state and THEME.Accent or THEME.ToggleOff,
        Text = "", AutoButtonColor = false,
    }, card)
    corner(switch, 20)
    local knob = new("Frame", {
        Size = UDim2.fromOffset(12, 12),
        Position = state and UDim2.new(1, -15, 0.5, -6) or UDim2.new(0, 3, 0.5, -6),
        BackgroundColor3 = state and THEME.KnobOn or THEME.KnobOff,
        BorderSizePixel = 0,
    }, switch)
    corner(knob, 20)

    local function set(value, fire)
        state = value == true
        tween(switch, TWEEN_FAST, {
            BackgroundColor3 = state and THEME.Accent or THEME.ToggleOff,
        })
        tween(knob, TWEEN_FAST, {
            Position = state and UDim2.new(1, -15, 0.5, -6) or UDim2.new(0, 3, 0.5, -6),
            BackgroundColor3 = state and THEME.KnobOn or THEME.KnobOff,
        })
        if fire and settings.Callback then settings.Callback(state) end
    end
    switch.MouseButton1Click:Connect(function() set(not state, true) end)
    set(state, false)

    registerRow(self, card, (settings.Title or "") .. " " .. (settings.Description or ""))
    return { Set = set, Get = function() return state end, Instance = card }
end

-- =============================================================================
-- SLIDER
-- =============================================================================
function Library:AddSlider(settings)
    local card = self:_CreateRow(settings.Tab, 76, settings.Title, settings.Description)
    local min = settings.MinValue or 0
    local max = settings.MaxValue or 100
    local value = math.clamp(settings.Default or min, min, max)

    local valueLbl = lbl(card, tostring(value), 10, THEME.AccentSoft, Enum.Font.GothamBold)
    valueLbl.Size = UDim2.fromOffset(55, 16)
    valueLbl.Position = UDim2.new(1, -67, 0, 12)
    valueLbl.TextXAlignment = Enum.TextXAlignment.Right

    local bar = new("TextButton", {
        Position = UDim2.new(0, 12, 0, 56),
        Size = UDim2.new(1, -24, 0, 4),
        BackgroundColor3 = THEME.ToggleOff, Text = "", AutoButtonColor = false,
    }, card)
    corner(bar, 4)
    local fill = new("Frame", {
        Size = UDim2.new((value - min) / (max - min), 0, 1, 0),
        BackgroundColor3 = THEME.Accent, BorderSizePixel = 0,
    }, bar)
    corner(fill, 4)

    local dragging = false
    local function update(x)
        local a = math.clamp((x - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)
        value = min + (max - min) * a
        if not settings.AllowDecimals then
            value = math.floor(value + 0.5)
        else
            local p = 10 ^ (settings.DecimalAmount or 2)
            value = math.floor(value * p + 0.5) / p
        end
        fill.Size = UDim2.new(a, 0, 1, 0)
        valueLbl.Text = tostring(value)
        if settings.Callback then settings.Callback(value) end
    end
    bar.MouseButton1Down:Connect(function()
        dragging = true; update(UserInputService:GetMouseLocation().X)
    end)
    table.insert(self._connections, UserInputService.InputChanged:Connect(function(inp)
        if dragging and inp.UserInputType == Enum.UserInputType.MouseMovement then
            update(inp.Position.X)
        end
    end))
    table.insert(self._connections, UserInputService.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
    end))

    registerRow(self, card, (settings.Title or "") .. " " .. (settings.Description or ""))
    return {
        Get = function() return value end,
        Set = function(v)
            value = math.clamp(v, min, max)
            local a = (value - min) / (max - min)
            fill.Size = UDim2.new(a, 0, 1, 0)
            valueLbl.Text = tostring(value)
        end,
    }
end

-- =============================================================================
-- INPUT
-- =============================================================================
function Library:AddInput(settings)
    local card = self:_CreateRow(settings.Tab, 62, settings.Title, settings.Description)
    local box = new("TextBox", {
        Size = UDim2.fromOffset(150, 28),
        Position = UDim2.new(1, -162, 0.5, -14),
        BackgroundColor3 = THEME.PillBg, BorderSizePixel = 0,
        TextColor3 = THEME.TextPrimary, PlaceholderColor3 = THEME.TextDim,
        PlaceholderText = settings.Placeholder or "Enter text...",
        Text = settings.Default or "", ClearTextOnFocus = false,
        Font = Enum.Font.Gotham, TextSize = 10,
    }, card)
    corner(box, 6); stroke(box, THEME.Border, 1)
    new("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }, box)
    box.FocusLost:Connect(function(enter)
        if settings.Callback then settings.Callback(box.Text, enter) end
    end)
    registerRow(self, card, (settings.Title or "") .. " " .. (settings.Description or ""))
    return box
end

-- =============================================================================
-- DROPDOWN (с попапом в отдельном ScreenGui)
-- =============================================================================
function Library:AddDropdown(settings)
    local card = self:_CreateRow(settings.Tab, 62, settings.Title, settings.Description)
    local selected = settings.Default
    local options = settings.Options or {}

    local button = new("TextButton", {
        Size = UDim2.fromOffset(150, 28),
        Position = UDim2.new(1, -162, 0.5, -14),
        BackgroundColor3 = THEME.PillBg, BorderSizePixel = 0,
        Text = tostring(selected or "Select..."),
        TextColor3 = THEME.TextPrimary,
        Font = Enum.Font.Gotham, TextSize = 10, AutoButtonColor = false,
    }, card)
    corner(button, 6); stroke(button, THEME.Border, 1)
    local arrow = new("ImageLabel", {
        Size = UDim2.fromOffset(12, 12),
        Position = UDim2.new(1, -16, 0.5, -6),
        BackgroundTransparency = 1, Image = ICONS.Chevron,
        ImageColor3 = THEME.TextMuted,
    }, button)

    local dropdownRef = { Button = button, Options = options, Value = selected }
    local function openPopup()
        self:CloseAllPopups()
        local absPos = button.AbsolutePosition
        local absSize = button.AbsoluteSize
        local popupH = math.min(#options * 26 + 8, 160)

        local popup = new("Frame", {
            Position = UDim2.fromOffset(absPos.X, absPos.Y + absSize.Y + 4),
            Size = UDim2.fromOffset(absSize.X, popupH),
            BackgroundColor3 = THEME.PopupBg,
            BorderSizePixel = 0, ZIndex = 50,
        }, self.PopupGui)
        corner(popup, 6); stroke(popup, THEME.Border, 1)

        local list = new("ScrollingFrame", {
            Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
            BorderSizePixel = 0, ScrollBarThickness = 2,
            ScrollBarImageColor3 = THEME.Accent,
            CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
            ZIndex = 51,
        }, popup)
        new("UIListLayout", { Padding = UDim.new(0, 1) }, list)
        new("UIPadding", {
            PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4),
            PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 4),
        }, list)

        for _, opt in ipairs(options) do
            local optBtn = new("TextButton", {
                Size = UDim2.new(1, 0, 0, 24),
                BackgroundColor3 = THEME.PopupBg, BackgroundTransparency = 1,
                BorderSizePixel = 0, Text = tostring(opt),
                TextColor3 = (opt == selected) and THEME.AccentSoft or THEME.TextPrimary,
                Font = Enum.Font.Gotham, TextSize = 10,
                TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 52,
            }, list)
            new("UIPadding", { PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6) }, optBtn)
            optBtn.MouseEnter:Connect(function()
                tween(optBtn, TWEEN_FAST, { BackgroundTransparency = 0.6 })
            end)
            optBtn.MouseLeave:Connect(function()
                tween(optBtn, TWEEN_FAST, { BackgroundTransparency = 1 })
            end)
            optBtn.MouseButton1Click:Connect(function()
                selected = opt
                dropdownRef.Value = opt
                button.Text = tostring(opt)
                self:CloseAllPopups()
                if settings.Callback then settings.Callback(opt) end
            end)
        end

        self.OpenPopups[popup] = true
        self.ActiveDropdown = dropdownRef
    end

    button.MouseButton1Click:Connect(function()
        if self.ActiveDropdown == dropdownRef then
            self:CloseAllPopups()
        else
            openPopup()
        end
    end)
    button.MouseEnter:Connect(function()
        tween(button, TWEEN_FAST, { BackgroundColor3 = THEME.SidebarActive })
    end)
    button.MouseLeave:Connect(function()
        if self.ActiveDropdown ~= dropdownRef then
            tween(button, TWEEN_FAST, { BackgroundColor3 = THEME.PillBg })
        end
    end)

    registerRow(self, card, (settings.Title or "") .. " " .. (settings.Description or ""))
    return {
        Get = function() return selected end,
        Set = function(v) selected = v; button.Text = tostring(v) end,
        Instance = card,
    }
end

-- =============================================================================
-- KEYBIND
-- =============================================================================
function Library:AddKeybind(settings)
    local card = self:_CreateRow(settings.Tab, 58, settings.Title, settings.Description)
    local current = settings.Default or Enum.KeyCode.Unknown
    local btnRef = { Current = current }

    local button = new("TextButton", {
        Size = UDim2.fromOffset(86, 26),
        Position = UDim2.new(1, -98, 0.5, -13),
        BackgroundColor3 = THEME.PillBg, BorderSizePixel = 0,
        Text = current == Enum.KeyCode.Unknown and "Set key" or current.Name,
        TextColor3 = THEME.TextPrimary,
        Font = Enum.Font.GothamBold, TextSize = 11, AutoButtonColor = false,
    }, card)
    corner(button, 6); stroke(button, THEME.Border, 1)

    button.MouseButton1Click:Connect(function()
        -- если уже слушаем — выходим
        if self.KeybindListening == btnRef then
            self.KeybindListening = nil
            button.Text = current == Enum.KeyCode.Unknown and "Set key" or current.Name
            return
        end
        -- иначе начинаем слушать
        if self.KeybindListening then
            self.KeybindListening.Button.Text =
                (self.KeybindListening.Current == Enum.KeyCode.Unknown) and "Set key"
                or self.KeybindListening.Current.Name
        end
        self.KeybindListening = btnRef
        button.Text = "..."
    end)

    btnRef.Button = button
    btnRef.Current = current

    table.insert(self._connections, UserInputService.InputBegan:Connect(function(inp, gp)
        if gp then return end
        if self.KeybindListening ~= btnRef then return end
        if inp.UserInputType ~= Enum.UserInputType.Keyboard then return end
        current = inp.KeyCode
        btnRef.Current = current
        self.KeybindListening = nil
        button.Text = current == Enum.KeyCode.Escape and "None" or current.Name
        if current == Enum.KeyCode.Escape then current = Enum.KeyCode.Unknown end
        if settings.Callback then settings.Callback(current) end
    end))

    registerRow(self, card, (settings.Title or "") .. " " .. (settings.Description or ""))
    return {
        Get = function() return current end,
        Set = function(k) current = k; button.Text = k.Name end,
    }
end

-- =============================================================================
-- COLORPICKER (циклический, как в оригинале)
-- =============================================================================
function Library:AddColorPicker(settings)
    local card = self:_CreateRow(settings.Tab, 58, settings.Title, settings.Description)
    local colors = {
        "#FFFFFF", "#FF0000", "#00FF00", "#0000FF", "#FFFF00",
        "#FF00FF", "#00FFFF", "#FFA500", "#FF5959", "#FF33FF",
    }
    local idx = 1
    local currentHex = settings.Default or colors[1]

    local preview = new("TextButton", {
        Size = UDim2.fromOffset(42, 22),
        Position = UDim2.new(1, -54, 0.5, -11),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BorderSizePixel = 0, Text = "", AutoButtonColor = false,
    }, card)
    corner(preview, 5); stroke(preview, THEME.Border, 1)
    preview.MouseButton1Click:Connect(function()
        idx = idx % #colors + 1
        currentHex = colors[idx]
        preview.BackgroundColor3 = Color3.new(
            tonumber(currentHex:sub(2, 3), 16) / 255,
            tonumber(currentHex:sub(4, 5), 16) / 255,
            tonumber(currentHex:sub(6, 7), 16) / 255
        )
        if settings.Callback then settings.Callback(currentHex) end
    end)
    preview.BackgroundColor3 = Color3.new(
        tonumber(currentHex:sub(2, 3), 16) / 255,
        tonumber(currentHex:sub(4, 5), 16) / 255,
        tonumber(currentHex:sub(6, 7), 16) / 255
    )

    registerRow(self, card, (settings.Title or "") .. " " .. (settings.Description or ""))
    return {
        Get = function() return currentHex end,
        Set = function(hex)
            currentHex = hex
            preview.BackgroundColor3 = Color3.new(
                tonumber(hex:sub(2, 3), 16) / 255,
                tonumber(hex:sub(4, 5), 16) / 255,
                tonumber(hex:sub(6, 7), 16) / 255
            )
        end,
    }
end

-- =============================================================================
-- NOTIFICATIONS (в стиле оригинала)
-- =============================================================================
function Library:Notify(settings)
    settings = settings or {}
    local toast = new("Frame", {
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, 340, 1, -22 - (#self.Notifications * 76)),
        Size = UDim2.fromOffset(310, 64),
        BackgroundColor3 = THEME.PopupBg,
        BackgroundTransparency = 0.03, BorderSizePixel = 0,
    }, self.Gui)
    corner(toast, 9); stroke(toast, THEME.Border, 1)

    local accentBar = new("Frame", {
        Size = UDim2.new(0, 3, 1, -18),
        Position = UDim2.fromOffset(0, 9),
        BackgroundColor3 = THEME.Accent, BorderSizePixel = 0,
    }, toast)
    corner(accentBar, 3)

    local title = lbl(toast, settings.Title or "Notification", 11, THEME.TextPrimary, Enum.Font.GothamBold)
    title.Position = UDim2.fromOffset(14, 9); title.Size = UDim2.new(1, -25, 0, 17)
    local desc = lbl(toast, settings.Description or "", 9, THEME.TextMuted)
    desc.Position = UDim2.fromOffset(14, 29); desc.Size = UDim2.new(1, -25, 0, 24)
    desc.TextWrapped = true

    local timer = new("Frame", {
        Position = UDim2.new(0, 0, 1, -3),
        Size = UDim2.new(1, 0, 0, 3),
        BackgroundColor3 = THEME.Accent, BorderSizePixel = 0,
    }, toast)

    table.insert(self.Notifications, toast)
    local index = #self.Notifications
    tween(toast, TWEEN_MED, {
        Position = UDim2.new(1, -18, 1, -22 - ((index - 1) * 76)),
    })

    local duration = math.max(tonumber(settings.Duration) or 3, 0.5)
    tween(timer, TweenInfo.new(duration, Enum.EasingStyle.Linear), {
        Size = UDim2.new(0, 0, 0, 3),
    })

    task.delay(duration, function()
        if not toast.Parent then return end
        tween(toast, TWEEN_FAST, {
            Position = UDim2.new(1, 340, 1, -22 - ((index - 1) * 76)),
            BackgroundTransparency = 1,
        })
        task.wait(0.24)
        if toast.Parent then toast:Destroy() end
        for i, item in ipairs(self.Notifications) do
            if item == toast then table.remove(self.Notifications, i); break end
        end
        for i, item in ipairs(self.Notifications) do
            if item.Parent then
                tween(item, TWEEN_MED, {
                    Position = UDim2.new(1, -18, 1, -22 - ((i - 1) * 76)),
                })
            end
        end
    end)
    return toast
end

return Library
