--[[
    MintUI Library v1.0.0
    Dark crypto-aesthetic UI framework for Roblox executors
    Inspired by AutoMint — clean corners, green accents, animated reveals
    
    USAGE EXAMPLE:
    
    local MintUI = loadstring(game:HttpGet("YOUR_RAW_URL_HERE"))()
    
    local Window = MintUI:CreateWindow({
        Title = "My Script",
        Subtitle = "v1.0.0 — Dark Mode",
        Version = "1.0.0",
        LoadingText = "Initializing secure environment...",
        AutoDestroy = true, -- destroys old UI on re-inject
    })
    
    local Tab = Window:CreateTab("Main", "rbxassetid://7734053495")
    
    Tab:CreateButton({ Label = "Click Me", Callback = function() print("clicked") end })
    Tab:CreateToggle({ Label = "God Mode", Default = false, Callback = function(v) print(v) end })
    Tab:CreateSlider({ Label = "Speed", Min = 0, Max = 100, Default = 16, Callback = function(v) print(v) end })
    Tab:CreateTextbox({ Label = "Name", Placeholder = "Enter name...", Callback = function(v) print(v) end })
    Tab:CreateDropdown({ Label = "Team", Options = {"Red", "Blue", "Green"}, Callback = function(v) print(v) end })
    Tab:CreateLabel("This is a label")
    Tab:CreateDivider()
    
    Window:Notify({ Title = "Loaded", Description = "MintUI initialized successfully.", Duration = 4 })
--]]

local MintUI = {}
MintUI.__index = MintUI

-- ─────────────────────────────────────────
--  SERVICES
-- ─────────────────────────────────────────
local Players        = game:GetService("Players")
local TweenService   = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService     = game:GetService("RunService")
local CoreGui        = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()

-- ─────────────────────────────────────────
--  THEME
-- ─────────────────────────────────────────
local Theme = {
    Background    = Color3.fromRGB(15, 17, 15),
    Surface       = Color3.fromRGB(22, 24, 22),
    SurfaceHover  = Color3.fromRGB(28, 31, 28),
    Border        = Color3.fromRGB(38, 42, 38),
    Accent        = Color3.fromRGB(57, 220, 90),
    AccentDim     = Color3.fromRGB(35, 140, 55),
    AccentGlow    = Color3.fromRGB(57, 220, 90),
    TextPrimary   = Color3.fromRGB(240, 245, 240),
    TextSecondary = Color3.fromRGB(130, 145, 130),
    TextMuted     = Color3.fromRGB(75, 90, 75),
    TabActive     = Color3.fromRGB(57, 220, 90),
    TabInactive   = Color3.fromRGB(55, 62, 55),
    ButtonBg      = Color3.fromRGB(30, 34, 30),
    ButtonHover   = Color3.fromRGB(57, 220, 90),
    ToggleOff     = Color3.fromRGB(45, 50, 45),
    ToggleOn      = Color3.fromRGB(57, 220, 90),
    SliderFill    = Color3.fromRGB(57, 220, 90),
    SliderBg      = Color3.fromRGB(35, 40, 35),
    NotifBg       = Color3.fromRGB(20, 23, 20),
    Shadow        = Color3.fromRGB(0, 0, 0),
}

-- ─────────────────────────────────────────
--  UTILITY HELPERS
-- ─────────────────────────────────────────
local function Tween(obj, props, duration, style, direction)
    style = style or Enum.EasingStyle.Quart
    direction = direction or Enum.EasingDirection.Out
    local ti = TweenInfo.new(duration or 0.3, style, direction)
    TweenService:Create(obj, ti, props):Play()
end

local function MakeCorner(parent, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 10)
    c.Parent = parent
    return c
end

local function MakeStroke(parent, color, thickness, transparency)
    local s = Instance.new("UIStroke")
    s.Color = color or Theme.Border
    s.Thickness = thickness or 1
    s.Transparency = transparency or 0
    s.Parent = parent
    return s
end

local function MakePadding(parent, top, bottom, left, right)
    local p = Instance.new("UIPadding")
    p.PaddingTop    = UDim.new(0, top    or 8)
    p.PaddingBottom = UDim.new(0, bottom or 8)
    p.PaddingLeft   = UDim.new(0, left   or 10)
    p.PaddingRight  = UDim.new(0, right  or 10)
    p.Parent = parent
    return p
end

local function MakeListLayout(parent, padding, direction, halign, valign)
    local l = Instance.new("UIListLayout")
    l.Padding = UDim.new(0, padding or 6)
    l.FillDirection = direction or Enum.FillDirection.Vertical
    l.HorizontalAlignment = halign or Enum.HorizontalAlignment.Left
    l.VerticalAlignment = valign or Enum.VerticalAlignment.Top
    l.SortOrder = Enum.SortOrder.LayoutOrder
    l.Parent = parent
    return l
end

local function New(class, props, children)
    local obj = Instance.new(class)
    for k, v in pairs(props or {}) do
        obj[k] = v
    end
    for _, child in ipairs(children or {}) do
        child.Parent = obj
    end
    return obj
end

local function AutoSize(frame)
    local layout = frame:FindFirstChildOfClass("UIListLayout")
    if layout then
        layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            frame.Size = UDim2.new(1, 0, 0, layout.AbsoluteContentSize.Y + 16)
        end)
        frame.Size = UDim2.new(1, 0, 0, layout.AbsoluteContentSize.Y + 16)
    end
end

-- ─────────────────────────────────────────
--  DRAGGING
-- ─────────────────────────────────────────
local function MakeDraggable(titleBar, window)
    local dragging = false
    local dragStart, startPos

    titleBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = input.Position
            startPos = window.Position
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = input.Position - dragStart
            window.Position = UDim2.new(
                startPos.X.Scale,
                startPos.X.Offset + delta.X,
                startPos.Y.Scale,
                startPos.Y.Offset + delta.Y
            )
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
end

-- ─────────────────────────────────────────
--  LOADING SCREEN
-- ─────────────────────────────────────────
local function ShowLoader(screenGui, config, callback)
    local overlay = New("Frame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = Theme.Background,
        BackgroundTransparency = 0,
        ZIndex = 100,
        Parent = screenGui,
    })
    MakeCorner(overlay, 14)

    -- Glow blob bottom right
    New("Frame", {
        Size = UDim2.new(0, 300, 0, 300),
        Position = UDim2.new(1, -120, 1, -120),
        BackgroundColor3 = Theme.Accent,
        BackgroundTransparency = 0.85,
        ZIndex = 99,
        Parent = overlay,
    }, { Instance.new("UICorner") })

    -- Version badge
    local badge = New("Frame", {
        Size = UDim2.new(0, 260, 0, 22),
        Position = UDim2.new(0, 24, 0, 24),
        BackgroundTransparency = 1,
        ZIndex = 101,
        Parent = overlay,
    })
    local badgeDot = New("Frame", {
        Size = UDim2.new(0, 7, 0, 7),
        Position = UDim2.new(0, 0, 0.5, -3),
        BackgroundColor3 = Theme.Accent,
        ZIndex = 102,
        Parent = badge,
    }, { Instance.new("UICorner") })
    New("TextLabel", {
        Size = UDim2.new(1, -14, 1, 0),
        Position = UDim2.new(0, 14, 0, 0),
        BackgroundTransparency = 1,
        Text = "V" .. (config.Version or "1.0.0") .. " — " .. (config.Subtitle or "LOADING"),
        TextColor3 = Theme.Accent,
        TextSize = 11,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 102,
        Parent = badge,
    })

    -- Big title
    local titleLine1 = New("TextLabel", {
        Size = UDim2.new(1, -48, 0, 60),
        Position = UDim2.new(0, 24, 0.32, 0),
        BackgroundTransparency = 1,
        Text = config.Title or "MintUI",
        TextColor3 = Theme.TextPrimary,
        TextSize = 48,
        Font = Enum.Font.GothamBlack,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTransparency = 1,
        ZIndex = 101,
        Parent = overlay,
    })

    local titleLine2 = New("TextLabel", {
        Size = UDim2.new(1, -48, 0, 60),
        Position = UDim2.new(0, 24, 0.32, 58),
        BackgroundTransparency = 1,
        Text = "executor.",
        TextColor3 = Theme.Accent,
        TextSize = 48,
        Font = Enum.Font.GothamBlack,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTransparency = 1,
        ZIndex = 101,
        Parent = overlay,
    })

    -- Subtitle desc
    local desc = New("TextLabel", {
        Size = UDim2.new(0, 380, 0, 50),
        Position = UDim2.new(0, 24, 0.32, 128),
        BackgroundTransparency = 1,
        Text = config.LoadingText or "Initializing secure environment...",
        TextColor3 = Theme.TextSecondary,
        TextSize = 13,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextWrapped = true,
        TextTransparency = 1,
        ZIndex = 101,
        Parent = overlay,
    })

    -- Progress bar track
    local barTrack = New("Frame", {
        Size = UDim2.new(0, 340, 0, 3),
        Position = UDim2.new(0, 24, 0.32, 200),
        BackgroundColor3 = Theme.Border,
        BackgroundTransparency = 0,
        ZIndex = 101,
        Parent = overlay,
    })
    MakeCorner(barTrack, 2)

    local barFill = New("Frame", {
        Size = UDim2.new(0, 0, 1, 0),
        BackgroundColor3 = Theme.Accent,
        ZIndex = 102,
        Parent = barTrack,
    })
    MakeCorner(barFill, 2)

    -- Status text
    local statusText = New("TextLabel", {
        Size = UDim2.new(0, 340, 0, 20),
        Position = UDim2.new(0, 24, 0.32, 212),
        BackgroundTransparency = 1,
        Text = "Connecting...",
        TextColor3 = Theme.TextMuted,
        TextSize = 11,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTransparency = 1,
        ZIndex = 101,
        Parent = overlay,
    })

    -- ANIMATE IN
    task.delay(0.1, function()
        Tween(titleLine1, { TextTransparency = 0, Position = UDim2.new(0, 24, 0.32, 0) }, 0.5)
    end)
    task.delay(0.25, function()
        Tween(titleLine2, { TextTransparency = 0 }, 0.5)
    end)
    task.delay(0.4, function()
        Tween(desc, { TextTransparency = 0 }, 0.5)
        Tween(statusText, { TextTransparency = 0 }, 0.4)
    end)

    -- Progress animation
    local stages = {
        { text = "Connecting to server...",    pct = 0.2,  delay = 0.6 },
        { text = "Verifying environment...",   pct = 0.45, delay = 1.1 },
        { text = "Loading modules...",         pct = 0.7,  delay = 1.7 },
        { text = "Building interface...",      pct = 0.9,  delay = 2.3 },
        { text = "Done.",                      pct = 1.0,  delay = 2.8 },
    }

    for _, stage in ipairs(stages) do
        task.delay(stage.delay, function()
            statusText.Text = stage.text
            Tween(barFill, { Size = UDim2.new(stage.pct, 0, 1, 0) }, 0.45, Enum.EasingStyle.Quart)
        end)
    end

    -- Fade out loader, fade in window
    task.delay(3.4, function()
        Tween(overlay, { BackgroundTransparency = 1 }, 0.5)
        Tween(titleLine1, { TextTransparency = 1 }, 0.3)
        Tween(titleLine2, { TextTransparency = 1 }, 0.3)
        Tween(desc, { TextTransparency = 1 }, 0.3)
        Tween(statusText, { TextTransparency = 1 }, 0.3)
        Tween(barTrack, { BackgroundTransparency = 1 }, 0.3)
        task.delay(0.55, function()
            overlay:Destroy()
            if callback then callback() end
        end)
    end)
end

-- ─────────────────────────────────────────
--  NOTIFICATION SYSTEM
-- ─────────────────────────────────────────
local NotifHolder

local function InitNotifHolder(screenGui)
    NotifHolder = New("Frame", {
        Size = UDim2.new(0, 300, 1, 0),
        Position = UDim2.new(1, -314, 0, 0),
        BackgroundTransparency = 1,
        ZIndex = 200,
        Parent = screenGui,
    })
    MakeListLayout(NotifHolder, 8, Enum.FillDirection.Vertical, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Bottom)
    MakePadding(NotifHolder, 12, 12, 0, 0)
end

local function PushNotif(config)
    if not NotifHolder then return end

    local notif = New("Frame", {
        Size = UDim2.new(1, 0, 0, 70),
        BackgroundColor3 = Theme.NotifBg,
        BackgroundTransparency = 0,
        ZIndex = 201,
        Parent = NotifHolder,
    })
    MakeCorner(notif, 10)
    MakeStroke(notif, Theme.Border, 1)
    MakePadding(notif, 12, 12, 14, 14)

    -- Green left bar
    New("Frame", {
        Size = UDim2.new(0, 3, 1, -20),
        Position = UDim2.new(0, 0, 0, 10),
        BackgroundColor3 = Theme.Accent,
        ZIndex = 202,
        Parent = notif,
    }, { Instance.new("UICorner") })

    New("TextLabel", {
        Size = UDim2.new(1, -10, 0, 18),
        Position = UDim2.new(0, 10, 0, 0),
        BackgroundTransparency = 1,
        Text = config.Title or "Notification",
        TextColor3 = Theme.TextPrimary,
        TextSize = 13,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 202,
        Parent = notif,
    })

    New("TextLabel", {
        Size = UDim2.new(1, -10, 0, 32),
        Position = UDim2.new(0, 10, 0, 22),
        BackgroundTransparency = 1,
        Text = config.Description or "",
        TextColor3 = Theme.TextSecondary,
        TextSize = 11,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextWrapped = true,
        ZIndex = 202,
        Parent = notif,
    })

    -- Slide in
    notif.Position = UDim2.new(1, 20, notif.Position.Y.Scale, notif.Position.Y.Offset)
    Tween(notif, { Position = UDim2.new(0, 0, notif.Position.Y.Scale, notif.Position.Y.Offset) }, 0.35)

    task.delay(config.Duration or 4, function()
        Tween(notif, { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0) }, 0.3)
        task.delay(0.35, function() notif:Destroy() end)
    end)
end

-- ─────────────────────────────────────────
--  ELEMENT BUILDERS (Tab methods)
-- ─────────────────────────────────────────
local ElementBuilders = {}

function ElementBuilders:CreateButton(config)
    local btn = New("Frame", {
        Size = UDim2.new(1, 0, 0, 44),
        BackgroundColor3 = Theme.ButtonBg,
        ZIndex = 10,
        Parent = self._container,
    })
    MakeCorner(btn, 9)
    MakeStroke(btn, Theme.Border, 1)

    New("TextLabel", {
        Size = UDim2.new(1, -16, 1, 0),
        Position = UDim2.new(0, 14, 0, 0),
        BackgroundTransparency = 1,
        Text = config.Label or "Button",
        TextColor3 = Theme.TextPrimary,
        TextSize = 13,
        Font = Enum.Font.GothamSemibold,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 11,
        Parent = btn,
    })

    -- Arrow indicator
    New("TextLabel", {
        Size = UDim2.new(0, 30, 1, 0),
        Position = UDim2.new(1, -34, 0, 0),
        BackgroundTransparency = 1,
        Text = "→",
        TextColor3 = Theme.Accent,
        TextSize = 14,
        Font = Enum.Font.GothamBold,
        ZIndex = 11,
        Parent = btn,
    })

    local clickable = New("TextButton", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = "",
        ZIndex = 12,
        Parent = btn,
    })

    clickable.MouseEnter:Connect(function()
        Tween(btn, { BackgroundColor3 = Theme.SurfaceHover }, 0.15)
    end)
    clickable.MouseLeave:Connect(function()
        Tween(btn, { BackgroundColor3 = Theme.ButtonBg }, 0.15)
    end)
    clickable.MouseButton1Click:Connect(function()
        Tween(btn, { BackgroundColor3 = Theme.AccentDim }, 0.08)
        task.delay(0.1, function()
            Tween(btn, { BackgroundColor3 = Theme.ButtonBg }, 0.15)
        end)
        if config.Callback then config.Callback() end
    end)

    return btn
end

function ElementBuilders:CreateToggle(config)
    local state = config.Default or false

    local row = New("Frame", {
        Size = UDim2.new(1, 0, 0, 44),
        BackgroundColor3 = Theme.ButtonBg,
        ZIndex = 10,
        Parent = self._container,
    })
    MakeCorner(row, 9)
    MakeStroke(row, Theme.Border, 1)

    New("TextLabel", {
        Size = UDim2.new(1, -64, 1, 0),
        Position = UDim2.new(0, 14, 0, 0),
        BackgroundTransparency = 1,
        Text = config.Label or "Toggle",
        TextColor3 = Theme.TextPrimary,
        TextSize = 13,
        Font = Enum.Font.GothamSemibold,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 11,
        Parent = row,
    })

    -- Track
    local track = New("Frame", {
        Size = UDim2.new(0, 42, 0, 22),
        Position = UDim2.new(1, -54, 0.5, -11),
        BackgroundColor3 = state and Theme.ToggleOn or Theme.ToggleOff,
        ZIndex = 11,
        Parent = row,
    })
    MakeCorner(track, 11)

    local knob = New("Frame", {
        Size = UDim2.new(0, 16, 0, 16),
        Position = state and UDim2.new(0, 23, 0.5, -8) or UDim2.new(0, 3, 0.5, -8),
        BackgroundColor3 = Theme.TextPrimary,
        ZIndex = 12,
        Parent = track,
    })
    MakeCorner(knob, 8)

    local clickable = New("TextButton", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = "",
        ZIndex = 13,
        Parent = row,
    })

    clickable.MouseButton1Click:Connect(function()
        state = not state
        Tween(track, { BackgroundColor3 = state and Theme.ToggleOn or Theme.ToggleOff }, 0.2)
        Tween(knob, { Position = state and UDim2.new(0, 23, 0.5, -8) or UDim2.new(0, 3, 0.5, -8) }, 0.2)
        if config.Callback then config.Callback(state) end
    end)

    return row
end

function ElementBuilders:CreateSlider(config)
    local min = config.Min or 0
    local max = config.Max or 100
    local value = config.Default or min

    local wrap = New("Frame", {
        Size = UDim2.new(1, 0, 0, 56),
        BackgroundColor3 = Theme.ButtonBg,
        ZIndex = 10,
        Parent = self._container,
    })
    MakeCorner(wrap, 9)
    MakeStroke(wrap, Theme.Border, 1)
    MakePadding(wrap, 8, 8, 14, 14)

    local topRow = New("Frame", {
        Size = UDim2.new(1, 0, 0, 18),
        BackgroundTransparency = 1,
        ZIndex = 11,
        Parent = wrap,
    })

    New("TextLabel", {
        Size = UDim2.new(0.7, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = config.Label or "Slider",
        TextColor3 = Theme.TextPrimary,
        TextSize = 13,
        Font = Enum.Font.GothamSemibold,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 12,
        Parent = topRow,
    })

    local valLabel = New("TextLabel", {
        Size = UDim2.new(0.3, 0, 1, 0),
        Position = UDim2.new(0.7, 0, 0, 0),
        BackgroundTransparency = 1,
        Text = tostring(value),
        TextColor3 = Theme.Accent,
        TextSize = 13,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Right,
        ZIndex = 12,
        Parent = topRow,
    })

    local track = New("Frame", {
        Size = UDim2.new(1, 0, 0, 4),
        Position = UDim2.new(0, 0, 0, 28),
        BackgroundColor3 = Theme.SliderBg,
        ZIndex = 11,
        Parent = wrap,
    })
    MakeCorner(track, 2)

    local fill = New("Frame", {
        Size = UDim2.new((value - min) / (max - min), 0, 1, 0),
        BackgroundColor3 = Theme.SliderFill,
        ZIndex = 12,
        Parent = track,
    })
    MakeCorner(fill, 2)

    local handle = New("Frame", {
        Size = UDim2.new(0, 12, 0, 12),
        Position = UDim2.new((value - min) / (max - min), -6, 0.5, -6),
        BackgroundColor3 = Theme.TextPrimary,
        ZIndex = 13,
        Parent = track,
    })
    MakeCorner(handle, 6)

    local sliding = false
    local clickable = New("TextButton", {
        Size = UDim2.new(1, 0, 0, 24),
        Position = UDim2.new(0, 0, 0, -10),
        BackgroundTransparency = 1,
        Text = "",
        ZIndex = 14,
        Parent = track,
    })

    local function UpdateSlider(inputX)
        local trackPos = track.AbsolutePosition.X
        local trackSize = track.AbsoluteSize.X
        local pct = math.clamp((inputX - trackPos) / trackSize, 0, 1)
        value = math.floor(min + pct * (max - min))
        valLabel.Text = tostring(value)
        fill.Size = UDim2.new(pct, 0, 1, 0)
        handle.Position = UDim2.new(pct, -6, 0.5, -6)
        if config.Callback then config.Callback(value) end
    end

    clickable.MouseButton1Down:Connect(function()
        sliding = true
        UpdateSlider(Mouse.X)
    end)
    UserInputService.InputChanged:Connect(function(input)
        if sliding and input.UserInputType == Enum.UserInputType.MouseMovement then
            UpdateSlider(Mouse.X)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            sliding = false
        end
    end)

    return wrap
end

function ElementBuilders:CreateTextbox(config)
    local wrap = New("Frame", {
        Size = UDim2.new(1, 0, 0, 44),
        BackgroundColor3 = Theme.ButtonBg,
        ZIndex = 10,
        Parent = self._container,
    })
    MakeCorner(wrap, 9)
    MakeStroke(wrap, Theme.Border, 1)
    MakePadding(wrap, 0, 0, 14, 14)

    New("TextLabel", {
        Size = UDim2.new(0.45, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = config.Label or "Input",
        TextColor3 = Theme.TextPrimary,
        TextSize = 13,
        Font = Enum.Font.GothamSemibold,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 11,
        Parent = wrap,
    })

    local inputBg = New("Frame", {
        Size = UDim2.new(0.5, 0, 0, 28),
        Position = UDim2.new(0.5, 0, 0.5, -14),
        BackgroundColor3 = Theme.Surface,
        ZIndex = 11,
        Parent = wrap,
    })
    MakeCorner(inputBg, 7)
    MakeStroke(inputBg, Theme.Border, 1)

    local box = New("TextBox", {
        Size = UDim2.new(1, -12, 1, 0),
        Position = UDim2.new(0, 8, 0, 0),
        BackgroundTransparency = 1,
        Text = "",
        PlaceholderText = config.Placeholder or "Enter value...",
        PlaceholderColor3 = Theme.TextMuted,
        TextColor3 = Theme.TextPrimary,
        TextSize = 12,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 12,
        ClearTextOnFocus = false,
        Parent = inputBg,
    })

    box.Focused:Connect(function()
        Tween(inputBg, { BackgroundColor3 = Theme.SurfaceHover }, 0.15)
        MakeStroke(inputBg, Theme.Accent, 1)
    end)
    box.FocusLost:Connect(function(enter)
        Tween(inputBg, { BackgroundColor3 = Theme.Surface }, 0.15)
        MakeStroke(inputBg, Theme.Border, 1)
        if config.Callback then config.Callback(box.Text) end
    end)

    return wrap
end

function ElementBuilders:CreateDropdown(config)
    local options = config.Options or {}
    local selected = options[1] or "Select..."
    local open = false

    local wrap = New("Frame", {
        Size = UDim2.new(1, 0, 0, 44),
        BackgroundColor3 = Theme.ButtonBg,
        ZIndex = 10,
        ClipsDescendants = false,
        Parent = self._container,
    })
    MakeCorner(wrap, 9)
    MakeStroke(wrap, Theme.Border, 1)
    MakePadding(wrap, 0, 0, 14, 14)

    New("TextLabel", {
        Size = UDim2.new(0.5, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = config.Label or "Dropdown",
        TextColor3 = Theme.TextPrimary,
        TextSize = 13,
        Font = Enum.Font.GothamSemibold,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 11,
        Parent = wrap,
    })

    local selLabel = New("TextLabel", {
        Size = UDim2.new(0.45, -20, 1, 0),
        Position = UDim2.new(0.5, 0, 0, 0),
        BackgroundTransparency = 1,
        Text = selected,
        TextColor3 = Theme.Accent,
        TextSize = 12,
        Font = Enum.Font.GothamSemibold,
        TextXAlignment = Enum.TextXAlignment.Right,
        ZIndex = 11,
        Parent = wrap,
    })

    New("TextLabel", {
        Size = UDim2.new(0, 16, 1, 0),
        Position = UDim2.new(1, -16, 0, 0),
        BackgroundTransparency = 1,
        Text = "▾",
        TextColor3 = Theme.TextSecondary,
        TextSize = 12,
        Font = Enum.Font.GothamBold,
        ZIndex = 11,
        Parent = wrap,
    })

    -- Dropdown panel
    local panel = New("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        Position = UDim2.new(0, 0, 1, 4),
        BackgroundColor3 = Theme.Surface,
        ZIndex = 20,
        ClipsDescendants = true,
        Parent = wrap,
    })
    MakeCorner(panel, 9)
    MakeStroke(panel, Theme.Border, 1)
    MakeListLayout(panel, 2)
    MakePadding(panel, 4, 4, 4, 4)

    for _, opt in ipairs(options) do
        local optBtn = New("TextButton", {
            Size = UDim2.new(1, 0, 0, 32),
            BackgroundColor3 = Theme.ButtonBg,
            Text = opt,
            TextColor3 = Theme.TextPrimary,
            TextSize = 12,
            Font = Enum.Font.Gotham,
            ZIndex = 21,
            Parent = panel,
        })
        MakeCorner(optBtn, 6)

        optBtn.MouseEnter:Connect(function()
            Tween(optBtn, { BackgroundColor3 = Theme.SurfaceHover }, 0.1)
        end)
        optBtn.MouseLeave:Connect(function()
            Tween(optBtn, { BackgroundColor3 = Theme.ButtonBg }, 0.1)
        end)
        optBtn.MouseButton1Click:Connect(function()
            selected = opt
            selLabel.Text = opt
            open = false
            Tween(panel, { Size = UDim2.new(1, 0, 0, 0) }, 0.2)
            if config.Callback then config.Callback(opt) end
        end)
    end

    local targetH = #options * 36 + 8
    local clickable = New("TextButton", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = "",
        ZIndex = 12,
        Parent = wrap,
    })
    clickable.MouseButton1Click:Connect(function()
        open = not open
        Tween(panel, { Size = UDim2.new(1, 0, 0, open and targetH or 0) }, 0.25)
    end)

    return wrap
end

function ElementBuilders:CreateLabel(text)
    local lbl = New("TextLabel", {
        Size = UDim2.new(1, 0, 0, 24),
        BackgroundTransparency = 1,
        Text = text or "",
        TextColor3 = Theme.TextSecondary,
        TextSize = 12,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 10,
        Parent = self._container,
    })
    MakePadding(lbl, 0, 0, 4, 0)
    return lbl
end

function ElementBuilders:CreateDivider()
    local div = New("Frame", {
        Size = UDim2.new(1, 0, 0, 1),
        BackgroundColor3 = Theme.Border,
        ZIndex = 10,
        Parent = self._container,
    })
    return div
end

-- ─────────────────────────────────────────
--  CREATE WINDOW
-- ─────────────────────────────────────────
function MintUI:CreateWindow(config)
    config = config or {}

    -- Destroy old instance if AutoDestroy
    if config.AutoDestroy then
        local old = CoreGui:FindFirstChild("MintUI_" .. (config.Title or "MintUI"))
        if old then
            -- Destroy animation
            local oldMain = old:FindFirstChildOfClass("Frame")
            if oldMain then
                Tween(oldMain, { BackgroundTransparency = 1, Size = UDim2.new(0, 0, 0, 0), Position = UDim2.new(0.5, 0, 0.5, 0) }, 0.35, Enum.EasingStyle.Back, Enum.EasingDirection.In)
            end
            task.delay(0.4, function() old:Destroy() end)
        end
    end

    -- ScreenGui
    local screenGui = New("ScreenGui", {
        Name = "MintUI_" .. (config.Title or "MintUI"),
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        Parent = (pcall(function() return CoreGui end)) and CoreGui or LocalPlayer.PlayerGui,
    })

    InitNotifHolder(screenGui)

    -- Main window frame
    local WIN_W, WIN_H = 640, 440
    local main = New("Frame", {
        Name = "MainWindow",
        Size = UDim2.new(0, 0, 0, 0),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = Theme.Background,
        ZIndex = 5,
        ClipsDescendants = true,
        Parent = screenGui,
    })
    MakeCorner(main, 14)
    MakeStroke(main, Theme.Border, 1)

    -- Shadow
    New("Frame", {
        Size = UDim2.new(1, 20, 1, 20),
        Position = UDim2.new(0, -10, 0, -10),
        BackgroundColor3 = Theme.Shadow,
        BackgroundTransparency = 0.6,
        ZIndex = 4,
        Parent = main,
    }, { Instance.new("UICorner") })

    -- Glow blob
    New("Frame", {
        Size = UDim2.new(0, 200, 0, 200),
        Position = UDim2.new(1, -80, 1, -80),
        BackgroundColor3 = Theme.Accent,
        BackgroundTransparency = 0.88,
        ZIndex = 5,
        Parent = main,
    }, { Instance.new("UICorner") })

    -- ── SIDEBAR ──
    local sidebar = New("Frame", {
        Size = UDim2.new(0, 160, 1, 0),
        BackgroundColor3 = Theme.Surface,
        ZIndex = 6,
        Parent = main,
    })
    MakeStroke(sidebar, Theme.Border, 1)

    -- Logo area
    local logoArea = New("Frame", {
        Size = UDim2.new(1, 0, 0, 72),
        BackgroundTransparency = 1,
        ZIndex = 7,
        Parent = sidebar,
    })
    MakePadding(logoArea, 16, 0, 14, 0)

    -- Green dot logo
    New("Frame", {
        Size = UDim2.new(0, 8, 0, 8),
        Position = UDim2.new(0, 0, 0, 22),
        BackgroundColor3 = Theme.Accent,
        ZIndex = 8,
        Parent = logoArea,
    }, { Instance.new("UICorner") })

    New("TextLabel", {
        Size = UDim2.new(1, 0, 0, 20),
        Position = UDim2.new(0, 14, 0, 16),
        BackgroundTransparency = 1,
        Text = config.Title or "MintUI",
        TextColor3 = Theme.TextPrimary,
        TextSize = 14,
        Font = Enum.Font.GothamBlack,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 8,
        Parent = logoArea,
    })

    -- Version badge
    local vBadge = New("Frame", {
        Size = UDim2.new(1, -16, 0, 18),
        Position = UDim2.new(0, 8, 0, 44),
        BackgroundColor3 = Theme.Background,
        ZIndex = 8,
        Parent = logoArea,
    })
    MakeCorner(vBadge, 4)
    New("TextLabel", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = "V" .. (config.Version or "1.0.0") .. " — " .. (config.Subtitle or "STABLE"),
        TextColor3 = Theme.Accent,
        TextSize = 9,
        Font = Enum.Font.GothamBold,
        ZIndex = 9,
        Parent = vBadge,
    })

    -- Tab list
    local tabList = New("Frame", {
        Size = UDim2.new(1, 0, 1, -80),
        Position = UDim2.new(0, 0, 0, 80),
        BackgroundTransparency = 1,
        ZIndex = 7,
        Parent = sidebar,
    })
    MakeListLayout(tabList, 4)
    MakePadding(tabList, 8, 8, 8, 8)

    -- ── CONTENT AREA ──
    local content = New("Frame", {
        Size = UDim2.new(1, -160, 1, 0),
        Position = UDim2.new(0, 160, 0, 0),
        BackgroundTransparency = 1,
        ZIndex = 6,
        ClipsDescendants = true,
        Parent = main,
    })

    -- Content header
    local contentHeader = New("Frame", {
        Size = UDim2.new(1, 0, 0, 48),
        BackgroundTransparency = 1,
        ZIndex = 7,
        Parent = content,
    })
    MakePadding(contentHeader, 14, 0, 16, 16)
    MakeStroke(contentHeader, Theme.Border, 1)

    local headerTitle = New("TextLabel", {
        Size = UDim2.new(0.6, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = "Dashboard",
        TextColor3 = Theme.TextPrimary,
        TextSize = 15,
        Font = Enum.Font.GothamBlack,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 8,
        Parent = contentHeader,
    })

    -- Close button
    local closeBtn = New("TextButton", {
        Size = UDim2.new(0, 28, 0, 28),
        Position = UDim2.new(1, -36, 0.5, -14),
        BackgroundColor3 = Theme.Surface,
        Text = "✕",
        TextColor3 = Theme.TextSecondary,
        TextSize = 11,
        Font = Enum.Font.GothamBold,
        ZIndex = 8,
        Parent = contentHeader,
    })
    MakeCorner(closeBtn, 7)
    closeBtn.MouseButton1Click:Connect(function()
        Tween(main, { Size = UDim2.new(0, 0, 0, 0), Position = UDim2.new(0.5, 0, 0.5, 0) }, 0.3, Enum.EasingStyle.Back, Enum.EasingDirection.In)
        task.delay(0.35, function() screenGui:Destroy() end)
    end)

    -- Minimize
    local minBtn = New("TextButton", {
        Size = UDim2.new(0, 28, 0, 28),
        Position = UDim2.new(1, -68, 0.5, -14),
        BackgroundColor3 = Theme.Surface,
        Text = "−",
        TextColor3 = Theme.TextSecondary,
        TextSize = 13,
        Font = Enum.Font.GothamBold,
        ZIndex = 8,
        Parent = contentHeader,
    })
    MakeCorner(minBtn, 7)
    local minimized = false
    minBtn.MouseButton1Click:Connect(function()
        minimized = not minimized
        if minimized then
            Tween(main, { Size = UDim2.new(0, WIN_W, 0, 48) }, 0.3)
        else
            Tween(main, { Size = UDim2.new(0, WIN_W, 0, WIN_H) }, 0.35)
        end
    end)

    -- Scrollable content pane
    local scrollPane = New("ScrollingFrame", {
        Size = UDim2.new(1, 0, 1, -48),
        Position = UDim2.new(0, 0, 0, 48),
        BackgroundTransparency = 1,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = Theme.Accent,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        ZIndex = 7,
        Parent = content,
    })

    local scrollLayout = MakeListLayout(scrollPane, 6)
    MakePadding(scrollPane, 12, 12, 14, 14)

    scrollLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        scrollPane.CanvasSize = UDim2.new(0, 0, 0, scrollLayout.AbsoluteContentSize.Y + 24)
    end)

    MakeDraggable(contentHeader, main)

    -- ── WINDOW OBJECT ──
    local Window = { _tabs = {}, _activeTab = nil, _screenGui = screenGui, _main = main }

    function Window:Notify(cfg) PushNotif(cfg) end

    function Window:CreateTab(name, icon)
        local tabBtn = New("TextButton", {
            Size = UDim2.new(1, 0, 0, 36),
            BackgroundColor3 = Theme.TabInactive,
            Text = "",
            ZIndex = 8,
            Parent = tabList,
        })
        MakeCorner(tabBtn, 8)

        New("TextLabel", {
            Size = UDim2.new(1, -12, 1, 0),
            Position = UDim2.new(0, 12, 0, 0),
            BackgroundTransparency = 1,
            Text = name,
            TextColor3 = Theme.TextSecondary,
            TextSize = 12,
            Font = Enum.Font.GothamSemibold,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 9,
            Parent = tabBtn,
        })

        -- Tab indicator bar
        local indicator = New("Frame", {
            Size = UDim2.new(0, 3, 0.6, 0),
            Position = UDim2.new(0, 0, 0.2, 0),
            BackgroundColor3 = Theme.Accent,
            BackgroundTransparency = 1,
            ZIndex = 9,
            Parent = tabBtn,
        })
        MakeCorner(indicator, 2)

        -- Content container for this tab
        local tabContainer = New("Frame", {
            Size = UDim2.new(1, 0, 0, 0),
            BackgroundTransparency = 1,
            Visible = false,
            ZIndex = 8,
            Parent = scrollPane,
        })
        MakeListLayout(tabContainer, 6)
        tabContainer.Size = UDim2.new(1, 0, 0, 0)
        MakeListLayout(tabContainer, 6):GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            tabContainer.Size = UDim2.new(1, 0, 0, tabContainer:FindFirstChildOfClass("UIListLayout").AbsoluteContentSize.Y)
        end)

        local Tab = setmetatable({ _container = tabContainer }, { __index = ElementBuilders })

        tabBtn.MouseButton1Click:Connect(function()
            -- Deactivate all tabs
            for _, t in ipairs(Window._tabs) do
                t.btn.BackgroundColor3 = Theme.TabInactive
                t.indicator.BackgroundTransparency = 1
                t.labelColor(Theme.TextSecondary)
                t.container.Visible = false
            end
            -- Activate this tab
            tabBtn.BackgroundColor3 = Theme.SurfaceHover
            indicator.BackgroundTransparency = 0
            tabContainer.Visible = true
            headerTitle.Text = name
            -- Find label child and recolor
            for _, c in ipairs(tabBtn:GetChildren()) do
                if c:IsA("TextLabel") then c.TextColor3 = Theme.TextPrimary end
            end
        end)

        local function setLabelColor(col)
            for _, c in ipairs(tabBtn:GetChildren()) do
                if c:IsA("TextLabel") then c.TextColor3 = col end
            end
        end

        table.insert(Window._tabs, {
            btn = tabBtn,
            indicator = indicator,
            container = tabContainer,
            labelColor = setLabelColor,
        })

        -- Auto-activate first tab
        if #Window._tabs == 1 then
            tabBtn.BackgroundColor3 = Theme.SurfaceHover
            indicator.BackgroundTransparency = 0
            tabContainer.Visible = true
            setLabelColor(Theme.TextPrimary)
        end

        return Tab
    end

    -- Show loader then animate window open
    ShowLoader(screenGui, config, function()
        -- Open animation
        Tween(main, { Size = UDim2.new(0, WIN_W, 0, WIN_H) }, 0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
    end)

    return Window
end

return MintUI
