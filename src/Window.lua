---------------------------------------------------------------------
-- Window: shell, sidebar, header, pages, dragging, scaling, show / hide
---------------------------------------------------------------------
local Window = {}
Window.__index = Window
local Tab = {}
Tab.__index = Tab
local Section = {}
Section.__index = Section

function SlimeUI:CreateWindow(opts)
    opts = opts or {}
    if env.__SlimeUIWindow then
        pcall(function()
            env.__SlimeUIWindow:Destroy()
        end)
    end
    if opts.Folder then
        SlimeUI.Folder = opts.Folder
    end
    local style = Styles[opts.Style or ""] or Styles.Slime

    if opts.KeySystem then
        local ks = opts.KeySystem == true and {} or opts.KeySystem
        ks.Title = ks.Title or opts.Title
        ks.Style = ks.Style or style.Name
        ks.Palette = ks.Palette or opts.Palette
        if not self:KeySystem(ks) then
            return Null
        end
    end

    local look = (ReadJSON(SlimeUI.Folder .. "/look.json") or {})[style.Name] or {}
    Theme.Binds = setmetatable({}, { __mode = "k" })
    Theme.Hooks = {}
    Theme.Build(style, look.Palette or opts.Palette)
    table.clear(SlimeUI.Flags)
    table.clear(SlimeUI.Options)

    local key = opts.ToggleKey or Enum.KeyCode.RightShift
    if type(key) == "string" then
        key = Enum.KeyCode[key]
    end
    local W = setmetatable({
        Title = opts.Title or "Slime Hub",
        Subtitle = opts.Subtitle or ("by " .. SlimeUI.Author),
        Style = style.Name,
        S = style,
        Opts = opts,
        Tabs = {},
        Flags = SlimeUI.Flags,
        Options = SlimeUI.Options,
        ToggleKey = key,
        Visible = false,
        UserScale = 1,
        BlurEnabled = opts.Blur == true,
        Palette = Theme.Palette,
        BackdropOn = look.Fx ~= false,
        IslandNotify = look.Notify ~= false,
        KeyInfo = opts.KeyInfo or SlimeUI.KeyInfo or (type(rawget(env, "SlimeKey")) == "table" and env.SlimeKey) or nil,
        _conns = {},
        _toggles = {},
        _cmds = {},
        _activity = 0,
    }, Window)
    env.__SlimeUIWindow = W
    W:_build()
    if opts.SettingsTab ~= false then
        W:_buildSettings()
    end
    W:_start()
    return W
end

function Window:_on(signal, fn)
    local c = signal:Connect(fn)
    table.insert(self._conns, c)
    return c
end

-- Base size, scale and whether the sidebar is an icon rail (small screens)
function Window:_metrics()
    local vp = ViewportSize()
    local compact = self.Opts.Compact
    if compact == nil then
        compact = vp.X < 900 or vp.Y < 520 or IsTouch()
    end
    local base = compact and Vector2.new(700, 440) or (self.Opts.Size or self.S.Size)
    if self.Zoomed then
        base = base * 1.12
    end
    local fit = math.min((vp.X - 24) / base.X, (vp.Y - 24) / base.Y)
    local scale = math.clamp(math.min(self.UserScale, fit), 0.45, 1.5)
    return base, scale, compact
end

---------------------------------------------------------------------
-- Build
---------------------------------------------------------------------
function Window:_build()
    local S = self.S
    local base, scale, compact = self:_metrics()
    self.Compact = compact
    self.Base = base

    local Gui = NewScreenGui("SlimeUI2", 9999)
    self.Gui = Gui
    local Holder = New("Frame", {
        Name = "Window",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(base.X, base.Y),
        BackgroundTransparency = 1,
        Visible = false,
        Parent = Gui,
    })
    self.Holder = Holder
    self.Scale = New("UIScale", { Scale = scale, Parent = Holder })

    local Main = New("CanvasGroup", {
        Name = "Main",
        Size = UDim2.fromScale(1, 1),
        GroupTransparency = 1,
        ZIndex = 2,
        Parent = Holder,
    }, { Corner(S.R.Window) })
    Bind(Main, { BackgroundColor3 = "Window" })
    self.Main = Main
    local edge = Stroke(WHITE, S.Tech and 0 or 0.92, 1, Main)
    if S.Tech then
        -- Tech: a frame that is brighter at the top
        New("UIGradient", {
            Rotation = 90,
            Transparency = NumberSequence.new({ NSK(0, 0.84), NSK(0.34, 0.95), NSK(1, 0.93) }),
            Parent = edge,
        })
    end
    self.Edge = edge

    -- Tech: the bright line the window turns into while hiding / showing
    self.Flash = New("Frame", {
        Name = "Flash",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = WHITE,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 4,
        Parent = Holder,
    }, { Corner(2) })
    local fg = New("UIGradient", { Parent = self.Flash })
    Hook(function(T)
        fg.Color = ColorSequence.new({ CSK(0, T.B), CSK(0.5, T.A), CSK(1, T.B) })
    end)

    self:_buildSidebar()
    self:_buildHeader()

    self.Pages = New("Frame", {
        Name = "Pages",
        BackgroundTransparency = 1,
        ClipsDescendants = true,
        Parent = Main,
    })

    -- Move bar under the window (drag it to move)
    local bar = New("Frame", {
        Name = "MoveBar",
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 1, 12),
        Size = UDim2.fromOffset(120, S.Tech and 4 or 6),
        BorderSizePixel = 0,
        ZIndex = 3,
        Parent = Holder,
    }, { Corner("full") })
    Bind(bar, { BackgroundColor3 = function(T)
        return S.Tech and RGB(34, 37, 43) or RGB(38, 42, 49)
    end })
    local barHit = New("TextButton", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.new(1, 40, 0, 24),
        BackgroundTransparency = 1,
        Text = "",
        Parent = bar,
    })
    self.MoveBar = bar
    self:_on(barHit.MouseEnter, function()
        Tween(bar, 0.25, { Size = UDim2.fromOffset(150, S.Tech and 4 or 6), BackgroundColor3 = Theme.T.Sub })
    end)
    self:_on(barHit.MouseLeave, function()
        Tween(bar, 0.3, { Size = UDim2.fromOffset(120, S.Tech and 4 or 6), BackgroundColor3 = S.Tech and RGB(34, 37, 43) or RGB(38, 42, 49) })
    end)
    self:_on(barHit.InputBegan, function(input)
        self:_dragStart(input)
    end)

    -- Resize corner
    local grip = New("TextButton", {
        Name = "Resize",
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, 6, 1, 6),
        Size = UDim2.fromOffset(26, 26),
        BackgroundTransparency = 1,
        Text = "",
        ZIndex = 5,
        Visible = self.Opts.Resizable ~= false,
        Parent = Holder,
    })
    local arc = New("Frame", {
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, -6, 1, -6),
        Size = UDim2.fromOffset(S.R.Window * 2, S.R.Window * 2),
        BackgroundTransparency = 1,
        Parent = grip,
    }, { Corner("full") })
    local arcStroke = Stroke(WHITE, 1, 3, arc)
    local arcClip = New("Frame", {
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, 0, 1, 0),
        Size = UDim2.fromOffset(S.R.Window + 8, S.R.Window + 8),
        BackgroundTransparency = 1,
        ClipsDescendants = true,
        Parent = grip,
    })
    arc.Parent = arcClip
    arc.Position = UDim2.new(1, -2, 1, -2)
    self:_on(grip.MouseEnter, function()
        Tween(arcStroke, 0.2, { Transparency = 0.5 })
    end)
    self:_on(grip.MouseLeave, function()
        if not self._resizing then
            Tween(arcStroke, 0.3, { Transparency = 1 })
        end
    end)
    self:_on(grip.InputBegan, function(input)
        if not IsClick(input) then
            return
        end
        self._resizing = { start = input.Position, base = self.Base }
        local c
        c = input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                c:Disconnect()
                self._resizing = nil
                Tween(arcStroke, 0.3, { Transparency = 1 })
            end
        end)
    end)
    self.Grip = grip

    -- dragging and resizing follow the pointer
    self:_on(UserInputService.InputChanged, function(input)
        if not IsMove(input) then
            return
        end
        if self._drag then
            local d = input.Position - self._drag.start
            local p = self._drag.pos
            Tween(Holder, 0.1, { Position = UDim2.new(p.X.Scale, p.X.Offset + d.X, p.Y.Scale, p.Y.Offset + d.Y) })
        elseif self._resizing then
            local d = (input.Position - self._resizing.start) / self.Scale.Scale
            local b = self._resizing.base
            local minS = self.Compact and Vector2.new(560, 360) or Vector2.new(760, 480)
            self.Opts.Size = Vector2.new(math.max(minS.X, b.X + d.X * 2), math.max(minS.Y, b.Y + d.Y * 2))
            self:_applyLayout(false)
        end
    end)

    -- Toggle key
    self:_on(UserInputService.InputBegan, function(input, gpe)
        if gpe or self._binding then
            return
        end
        if self.ToggleKey and input.KeyCode == self.ToggleKey then
            self:Toggle()
        end
    end)

    if workspace.CurrentCamera then
        self:_on(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"), function()
            self:_applyLayout(false)
        end)
    end
    self:_applyLayout(false)
end

function Window:_dragStart(input)
    if not IsClick(input) then
        return
    end
    self._drag = { start = input.Position, pos = self.Holder.Position }
    self:_closeMenu()
    local c
    c = input.Changed:Connect(function()
        if input.UserInputState == Enum.UserInputState.End then
            c:Disconnect()
            self._drag = nil
            self:_clampPosition()
        end
    end)
end

-- Keep the window on screen
function Window:_clampPosition()
    local vp = self.Gui.AbsoluteSize
    local s = self.Scale.Scale
    local w, h = self.Base.X * s, self.Base.Y * s
    local p = self.Holder.Position
    local x = math.clamp(p.X.Offset, -vp.X / 2 + 60 - w / 2, vp.X / 2 - 60 + w / 2)
    local y = math.clamp(p.Y.Offset, -vp.Y / 2 + h / 2, math.max(-vp.Y / 2 + h / 2, vp.Y / 2 + h / 2 - 60))
    if x ~= p.X.Offset or y ~= p.Y.Offset then
        Tween(self.Holder, 0.3, { Position = UDim2.new(0.5, x, 0.5, y) })
    end
end

---------------------------------------------------------------------
-- Sidebar: logo, title, search, tabs, key card
---------------------------------------------------------------------
function Window:_buildSidebar()
    local S, Main = self.S, self.Main
    local side = New("Frame", {
        Name = "Sidebar",
        Size = UDim2.new(0, S.SideW, 1, 0),
        ClipsDescendants = true,
        Parent = Main,
    })
    Bind(side, { BackgroundColor3 = "Sidebar" })
    Bind(New("Frame", {
        Name = "Line",
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.fromScale(1, 0),
        Size = UDim2.new(0, 1, 1, 0),
        BorderSizePixel = 0,
        Parent = side,
    }), { BackgroundColor3 = "SideLine" })
    self.Side = side

    -- brand: mascot (or a custom logo) + title + subtitle; dragging it moves the window
    local brand = New("Frame", {
        Name = "Brand",
        Position = UDim2.fromOffset(18, 18),
        Size = UDim2.new(1, -30, 0, S.Tech and 34 or 42),
        BackgroundTransparency = 1,
        Parent = side,
    })
    local logoSize = S.Tech and 34 or 42
    if self.Opts.Logo then
        self.Logo = New("ImageLabel", {
            Name = "Logo",
            Size = UDim2.fromOffset(logoSize, logoSize),
            BackgroundTransparency = 1,
            Image = tostring(self.Opts.Logo),
            ScaleType = Enum.ScaleType.Fit,
            Parent = brand,
        })
    else
        self.Logo = UI.Mascot(brand, { Size = UDim2.fromOffset(logoSize, logoSize), Bob = not S.Tech, Shine = not S.Tech }).Root
    end
    local tx = logoSize + 11
    self.TitleLabel = Bind(Text({
        Name = "Title",
        Position = UDim2.fromOffset(tx, S.Tech and 0 or 1),
        Size = UDim2.new(1, -tx, 0, S.Tech and 19 or 23),
        Text = self.Title,
        TextSize = S.Tech and 16 or 20,
        FontFace = S.Title,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = brand,
    }), { TextColor3 = "Text" })
    self.SubLabel = Bind(Text({
        Name = "Subtitle",
        Position = UDim2.fromOffset(tx, S.Tech and 20 or 24),
        Size = UDim2.new(1, -tx, 0, 15),
        Text = self.Subtitle,
        TextSize = S.Tech and 11 or 12,
        FontFace = S.Tech and S.Mono or F(W_REG),
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = brand,
    }), { TextColor3 = "Sub" })
    self.Brand = brand
    local dragHit = New("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", Parent = brand })
    self:_on(dragHit.InputBegan, function(input)
        self:_dragStart(input)
    end)

    -- search pill: opens the command palette (also Ctrl+K)
    local search = New("TextButton", {
        Name = "Search",
        Position = UDim2.fromOffset(14, S.Tech and 70 or 76),
        Size = UDim2.new(1, -28, 0, S.Tech and 36 or 38),
        AutoButtonColor = false,
        Text = "",
        Parent = side,
    }, { Corner(S.R.Search) })
    Bind(search, { BackgroundColor3 = "Field" })
    Bind(Stroke(WHITE, 0, 1, search), { Color = "FieldLine" })
    Bind(Icon("search", {
        Name = "Glass",
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 12, 0.5, 0),
        Size = UDim2.fromOffset(16, 16),
        Parent = search,
    }), { ImageColor3 = "Sub" })
    local searchText = Bind(Text({
        Name = "Label",
        Position = UDim2.fromOffset(38, 0),
        Size = UDim2.new(1, -96, 1, 0),
        Text = "Search",
        TextSize = 13,
        Parent = search,
    }), { TextColor3 = "Label" })
    local chip = New("Frame", {
        Name = "Shortcut",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -8, 0.5, 0),
        Size = UDim2.fromOffset(44, 20),
        Parent = search,
    }, { Corner(S.Tech and 5 or 10) })
    Bind(chip, { BackgroundColor3 = "Chip" })
    Bind(Text({
        Size = UDim2.fromScale(1, 1),
        Text = "Ctrl K",
        TextSize = 11,
        FontFace = S.Tech and S.Mono or F(W_MED),
        TextXAlignment = Enum.TextXAlignment.Center,
        Parent = chip,
    }), { TextColor3 = "Label" })
    UI.Hover(search, search, 0, 0)
    UI.Press(search, 0.97)
    self:_on(search.MouseButton1Click, function()
        self:OpenSearch()
    end)
    self.Search, self.SearchText, self.SearchChip = search, searchText, chip

    -- Tech: "MODULES" over the tab list
    if S.Tech then
        self.ModulesLabel = Bind(Text({
            Name = "Modules",
            Position = UDim2.fromOffset(24, 124),
            Size = UDim2.fromOffset(120, 14),
            Text = "MODULES",
            TextSize = 11,
            FontFace = S.Mono,
            Parent = side,
        }), { TextColor3 = "Faint" })
    end

    -- tab list with the selection indicator
    local list = New("ScrollingFrame", {
        Name = "Tabs",
        Position = UDim2.fromOffset(14, S.Tech and 146 or 130),
        Size = UDim2.new(1, -28, 1, -(S.Tech and 146 or 130) - 96),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 0,
        CanvasSize = UDim2.new(),
        ClipsDescendants = not S.Tech,
        Parent = side,
    })
    self.TabList = list
    local ind = New("Frame", {
        Name = "Indicator",
        Size = UDim2.new(1, 0, 0, S.TabH),
        BackgroundColor3 = WHITE,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 1,
        Parent = list,
    }, { Corner(S.R.Tab) })
    self.Indicator = ind
    if S.Tech then
        -- soft accent box, hairline, and a gradient bar at the sidebar's left edge
        local st = Stroke(WHITE, 1, 1, ind)
        local bar = New("Frame", {
            Name = "Bar",
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, -14, 0.5, 0),
            Size = UDim2.fromOffset(3, 16),
            BackgroundColor3 = WHITE,
            BorderSizePixel = 0,
            Parent = ind,
        }, { Corner(2) })
        AccentGradient(bar, 90)
        Hook(function(T)
            ind.BackgroundColor3 = T.A
            st.Color = T.A
        end)
        self._indStroke, self._indBar = st, bar
    else
        AccentGradient(ind, 0)
        -- a lagging trail and two drips: slime dripping between tabs
        local function drip(name, x, w, h, key)
            local f = New("Frame", {
                Name = name,
                Position = UDim2.fromOffset(x, 0),
                Size = UDim2.fromOffset(w, h),
                BackgroundColor3 = WHITE,
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ZIndex = 0,
                Parent = list,
            }, { Corner("full") })
            Bind(f, { BackgroundColor3 = key })
            return f
        end
        local trail = New("Frame", {
            Name = "Trail",
            Position = UDim2.fromOffset(10, 4),
            Size = UDim2.new(1, -20, 0, S.TabH - 8),
            BackgroundColor3 = WHITE,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ZIndex = 0,
            Parent = list,
        }, { Corner("full") })
        AccentGradient(trail, 0)
        self.Drips = { trail, drip("Drip1", 32, 16, 18, "A"), drip("Drip2", 148, 11, 13, "B") }
    end

    -- key card at the bottom
    self.KeyCard = UI.KeyCard(side, self)
end

---------------------------------------------------------------------
-- Header: title, subtitle, running pill, Hide button
---------------------------------------------------------------------
function Window:_buildHeader()
    local S, Main = self.S, self.Main
    local head = New("Frame", {
        Name = "Header",
        BackgroundTransparency = 1,
        Parent = Main,
    })
    self.Head = head
    local dragHit = New("TextButton", { Name = "Drag", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", Parent = head })
    self:_on(dragHit.InputBegan, function(input)
        self:_dragStart(input)
    end)
    if S.Tech then
        self.Crumb = Bind(Text({
            Name = "Crumb",
            Position = UDim2.fromOffset(0, 18),
            Size = UDim2.new(1, -280, 0, 14),
            Text = "",
            TextSize = 11,
            FontFace = S.Mono,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = head,
        }), { TextColor3 = "Faint" })
    end
    self.HeadTitle = Bind(Text({
        Name = "Title",
        Position = UDim2.fromOffset(0, S.Tech and 36 or 18),
        Size = UDim2.new(1, -280, 0, S.Tech and 30 or 36),
        Text = "",
        TextSize = S.Tech and 26 or 30,
        FontFace = S.Title,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = head,
    }), { TextColor3 = "Text" })
    New("UIScale", { Name = "Jelly", Parent = self.HeadTitle })
    if not S.Tech then
        self.HeadSub = Bind(Text({
            Name = "Subtitle",
            Position = UDim2.fromOffset(0, 55),
            Size = UDim2.new(1, -280, 0, 17),
            Text = "",
            TextSize = 13,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = head,
        }), { TextColor3 = "Sub" })
    end

    -- Hide button
    local h = S.Tech and 32 or 36
    local hide = New("TextButton", {
        Name = "Hide",
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -(S.Tech and 20 or 22), 0, S.Tech and 30 or 22),
        Size = UDim2.fromOffset(S.Tech and 74 or 82, h),
        AutoButtonColor = false,
        BackgroundTransparency = 1,
        Text = "",
        ZIndex = 3,
        Parent = Main,
    }, { Corner(S.Tech and S.R.Button or "full") })
    Bind(hide, { BackgroundColor3 = "Text" })
    Bind(Stroke(WHITE, 0, 1, hide), { Color = "Border" })
    Bind(Icon("chevron-up", {
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 11, 0.5, 0),
        Size = UDim2.fromOffset(16, 16),
        Parent = hide,
    }), { ImageColor3 = "Label" })
    Bind(Text({
        Position = UDim2.fromOffset(33, 0),
        Size = UDim2.new(1, -38, 1, 0),
        Text = "Hide",
        TextSize = 13,
        FontFace = F(W_MED),
        Parent = hide,
    }), { TextColor3 = "Label" })
    UI.Hover(hide, hide, 1, 0.955)
    UI.Press(hide)
    self:_on(hide.MouseButton1Click, function()
        self:_hideToIsland()
    end)
    self.HideButton = hide

    -- "4 running" / "Resting"
    self.Pill = UI.RunningPill(Main, self, hide)
end

---------------------------------------------------------------------
-- Layout: sizes everything for the current screen; re-runs when the screen size changes
---------------------------------------------------------------------
function Window:_applyLayout(animated)
    local S = self.S
    local base, scale, compact = self:_metrics()
    local changed = compact ~= self.Compact
    self.Compact, self.Base = compact, base
    local sideW = compact and 68 or S.SideW
    local headH = compact and 70 or (S.Tech and 80 or 86)
    local padL, padR = compact and 18 or (S.Tech and 24 or 26), compact and 16 or (S.Tech and 20 or 22)

    if self.Visible and not self._animating then
        if animated then
            Tween(self.Holder, 0.4, { Size = UDim2.fromOffset(base.X, base.Y) })
            Tween(self.Scale, 0.4, { Scale = scale })
        else
            self.Holder.Size = UDim2.fromOffset(base.X, base.Y)
            self.Scale.Scale = scale
        end
    elseif not self._animating then
        self.Holder.Size = UDim2.fromOffset(base.X, base.Y)
        self.Scale.Scale = scale
    end

    self.Side.Size = UDim2.new(0, sideW, 1, 0)
    self.Head.Position = UDim2.fromOffset(sideW + padL, 0)
    self.Head.Size = UDim2.new(1, -sideW - padL - padR, 0, headH)
    self.Pages.Position = UDim2.fromOffset(sideW + padL - 6, headH)
    self.Pages.Size = UDim2.new(1, -sideW - padL - padR + 12, 1, -headH - 10)

    -- sidebar: full (titles, search pill, key card) or an icon rail
    self.TitleLabel.Visible = not compact
    self.SubLabel.Visible = not compact
    self.Brand.Position = compact and UDim2.fromOffset(17, 16) or UDim2.fromOffset(18, 18)
    self.Search.Position = compact and UDim2.fromOffset(14, 62) or UDim2.fromOffset(14, S.Tech and 70 or 76)
    self.Search.Size = compact and UDim2.fromOffset(40, 40) or UDim2.new(1, -28, 0, S.Tech and 36 or 38)
    self.SearchText.Visible = not compact
    self.SearchChip.Visible = not compact
    if self.ModulesLabel then
        self.ModulesLabel.Visible = not compact
    end
    local listTop = compact and 116 or (S.Tech and 146 or 130)
    self.TabList.Position = UDim2.fromOffset(compact and 10 or 14, listTop)
    self.TabList.Size = UDim2.new(1, compact and -20 or -28, 1, -listTop - (compact and 12 or 96))
    if self.KeyCard then
        self.KeyCard.Visible = not compact
    end
    self.HeadTitle.TextSize = compact and 22 or (S.Tech and 26 or 30)
    if self.HeadSub then
        self.HeadSub.Visible = not compact
    end
    if self.Pill then
        self.Pill.Frame.Visible = not compact
    end
    if changed or self._tabsDirty then
        self._tabsDirty = false
        for _, t in ipairs(self.Tabs) do
            t:_layoutButton()
        end
    end
    self:_relayoutTabs()
    if self.Island then
        self.Island:Refresh()
    end
end

---------------------------------------------------------------------
-- Tabs list
---------------------------------------------------------------------
function Window:_relayoutTabs()
    local S = self.S
    local sorted = table.clone(self.Tabs)
    table.sort(sorted, function(a, b)
        return a.Order < b.Order
    end)
    local h = self.Compact and 44 or S.TabH
    local gap = self.Compact and 6 or S.TabGap
    local y = 0
    for i, t in ipairs(sorted) do
        t.TabButton.Position = UDim2.fromOffset(0, y)
        t.TabButton.Size = UDim2.new(1, 0, 0, h)
        if t.IndexLabel then
            -- Tech numbers the tabs in the order they are shown: 01, 02, ...
            t.IndexLabel.Text = string.format("%02d", i)
        end
        y += h + gap
    end
    self.TabList.CanvasSize = UDim2.fromOffset(0, y)
    self:_moveIndicator(false)
end

function Window:_moveIndicator(animated)
    local S, ind, cur = self.S, self.Indicator, self.Current
    if not cur then
        ind.BackgroundTransparency = 1
        return
    end
    local h = self.Compact and 44 or S.TabH
    local y = cur.TabButton.Position.Y.Offset
    local target = UDim2.fromOffset(0, y)
    local alpha = S.Tech and 0.9 or 0
    if self._indStroke then
        self._indStroke.Transparency = 0.68
    end
    if animated then
        local y0 = ind.Position.Y.Offset
        local top = math.min(y0, y)
        -- stretch over both tabs, then settle on the new one
        Tween(ind, 0.13, { Position = UDim2.fromOffset(0, top), Size = UDim2.new(1, 0, 0, math.abs(y - y0) + h), BackgroundTransparency = alpha }, Enum.EasingStyle.Quad)
        task.delay(0.13, function()
            if self.Current == cur then
                Tween(ind, S.Tech and 0.32 or 0.45, { Position = target, Size = UDim2.new(1, 0, 0, h) }, S.Tech and Enum.EasingStyle.Quint or Enum.EasingStyle.Back)
            end
        end)
    else
        ind.Position = target
        ind.Size = UDim2.new(1, 0, 0, h)
        ind.BackgroundTransparency = alpha
    end
    if self.Drips then
        local d = self.Drips
        local show = not self.Compact
        for _, f in ipairs(d) do
            f.BackgroundTransparency = show and 0 or 1
        end
        if animated then
            Tween(d[1], 0.75, { Position = UDim2.fromOffset(10, y + 4) }, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut)
            Tween(d[2], 0.95, { Position = UDim2.fromOffset(32, y + h - 12) }, Enum.EasingStyle.Back)
            Tween(d[3], 1.1, { Position = UDim2.fromOffset(148, y + h - 10) }, Enum.EasingStyle.Back)
        else
            d[1].Position = UDim2.fromOffset(10, y + 4)
            d[2].Position = UDim2.fromOffset(32, y + h - 12)
            d[3].Position = UDim2.fromOffset(148, y + h - 10)
        end
    end
end

function Window:SelectTab(tab)
    if type(tab) == "string" then
        for _, t in ipairs(self.Tabs) do
            if t.Name == tab then
                tab = t
                break
            end
        end
    end
    if type(tab) ~= "table" or self.Current == tab then
        return
    end
    local S = self.S
    local prev = self.Current
    self.Current = tab
    self:_closeMenu()
    for _, t in ipairs(self.Tabs) do
        t.Page.Visible = t == tab
        t:_paint()
    end
    self:_moveIndicator(prev ~= nil)

    local dir = (prev and prev.Order > tab.Order) and -1 or 1
    self.HeadTitle.Text = tab.Name
    if self.HeadSub then
        self.HeadSub.Text = tab.Description
    end
    if self.Crumb then
        self.Crumb.Text = string.upper(self.Subtitle .. " / " .. (tab.Description ~= "" and tab.Description or tab.Name))
    end
    if prev then
        if S.Tech then
            UI.Scramble(self.HeadTitle, tab.Name, 0.36)
        else
            local js = self.HeadTitle.Jelly
            js.Scale = 0.8
            Tween(js, 0.6, { Scale = 1 }, Enum.EasingStyle.Elastic)
        end
        tab.Page.Position = UDim2.fromOffset(0, 18 * dir)
        Tween(tab.Page, 0.45, { Position = UDim2.fromOffset(0, 0) })
        UI.Pop(tab.Page)
    end
    tab.IconScale.Scale = 0.7
    Tween(tab.IconScale, 0.5, { Scale = 1 }, Enum.EasingStyle.Back)
end

---------------------------------------------------------------------
-- Show / hide
---------------------------------------------------------------------
function Window:_islandCenter()
    local isl = self.Island
    local h = isl and isl.Root.Size.Y.Offset or 44
    return UDim2.new(0.5, 0, 0, 10 + h / 2)
end

function Window:_blur(on)
    if on then
        if not self.BlurFx or not self.BlurFx.Parent then
            self.BlurFx = New("BlurEffect", { Name = "SlimeUIBlur", Size = 0, Parent = Lighting })
        end
        Tween(self.BlurFx, 0.45, { Size = 10 })
    elseif self.BlurFx then
        Tween(self.BlurFx, 0.3, { Size = 0 })
    end
end

function Window:SetVisible(v)
    v = v and true or false
    if v == self.Visible or self.Destroyed then
        return
    end
    self.Visible = v
    self:_closeMenu()
    if self.Cmd then
        self.Cmd:Close()
    end
    local S, Holder, Main = self.S, self.Holder, self.Main
    local _, s = self:_metrics()
    local useIsland = self.Island ~= nil
    self._animating = true
    local token = {}
    self._visToken = token
    local function done(after)
        task.delay(after, function()
            if self._visToken == token then
                self._animating = false
                if not self.Visible then
                    Holder.Visible = false
                end
                self:_applyLayout(false)
            end
        end)
    end
    if self.Backdrop then
        Tween(self.Backdrop, v and 0.6 or 0.2, { GroupTransparency = (v and self.BackdropOn) and 0 or 1 })
    end
    if v then
        self:_blur(self.BlurEnabled)
        local back = self._restore or UDim2.fromScale(0.5, 0.5)
        Holder.Size = UDim2.fromOffset(self.Base.X, self.Base.Y)
        Holder.Visible = true
        if useIsland and self._collapsed then
            local isl = self.Island
            isl:Gulp()
            Holder.Position = self:_islandCenter()
            if S.Tech then
                -- CRT on: a line leaves the island, widens, then opens up
                local iw = isl.Root.Size.X.Offset
                self.Scale.Scale = s
                Holder.Size = UDim2.fromOffset(iw / s, 3 / s)
                Main.GroupTransparency = 0.5
                self.Flash.BackgroundTransparency = 0
                Tween(Holder, 0.3, { Position = back, Size = UDim2.fromOffset(self.Base.X, 3 / s) }, Enum.EasingStyle.Quint)
                task.delay(0.3, function()
                    if self._visToken == token then
                        Tween(Holder, 0.34, { Size = UDim2.fromOffset(self.Base.X, self.Base.Y) }, Enum.EasingStyle.Quint)
                        Tween(Main, 0.3, { GroupTransparency = 0 })
                        Tween(self.Flash, 0.35, { BackgroundTransparency = 1 })
                    end
                end)
                done(0.7)
            else
                -- Slime spits the window back out of the island
                self.Scale.Scale = s * 0.06
                Main.GroupTransparency = 0.2
                Tween(Holder, 0.7, { Position = back }, Enum.EasingStyle.Back)
                Tween(self.Scale, 0.7, { Scale = s }, Enum.EasingStyle.Back)
                Tween(Main, 0.25, { GroupTransparency = 0 })
                done(0.75)
            end
        else
            Holder.Position = back
            if self._introShow then
                -- the intro already placed and is animating the window
                self._introShow = nil
                Main.GroupTransparency = 0
                done(S.Tech and 0.1 or 1.15)
            else
                self.Scale.Scale = s * (S.Tech and 0.96 or 0.9)
                Tween(self.Scale, S.Tech and 0.45 or 0.8, { Scale = s }, S.Tech and Enum.EasingStyle.Quint or Enum.EasingStyle.Elastic)
                Tween(Main, 0.3, { GroupTransparency = 0 })
                done(0.5)
            end
        end
        self._collapsed = false
        if self.Island then
            self.Island:Refresh()
        end
    else
        self:_blur(false)
        self._restore = Holder.Position
        if useIsland then
            self._collapsed = true
            local isl = self.Island
            local target = self:_islandCenter()
            if S.Tech then
                -- CRT off: squash to a bright line, then the line flies into the island
                self.Flash.BackgroundTransparency = 1
                Tween(self.Flash, 0.16, { BackgroundTransparency = 0 })
                Tween(Holder, 0.22, { Size = UDim2.fromOffset(self.Base.X, 3 / s) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
                Tween(Main, 0.22, { GroupTransparency = 0.5 })
                task.delay(0.22, function()
                    if self._visToken ~= token then
                        return
                    end
                    Tween(Holder, 0.36, { Position = target, Size = UDim2.fromOffset(isl.Root.Size.X.Offset / s, 2 / s) }, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut)
                    Tween(Main, 0.25, { GroupTransparency = 1 })
                    task.delay(0.26, function()
                        Tween(self.Flash, 0.12, { BackgroundTransparency = 1 })
                    end)
                end)
                task.delay(0.55, function()
                    if self._visToken == token then
                        isl:Gulp()
                        isl:Refresh()
                    end
                end)
                done(0.62)
            else
                -- Slime: a little squash, then the island slurps the window up
                Tween(self.Scale, 0.1, { Scale = s * 1.03 }, Enum.EasingStyle.Quad)
                task.delay(0.1, function()
                    if self._visToken ~= token then
                        return
                    end
                    Tween(Holder, 0.5, { Position = target }, Enum.EasingStyle.Back, Enum.EasingDirection.In)
                    Tween(self.Scale, 0.5, { Scale = s * 0.05 }, Enum.EasingStyle.Back, Enum.EasingDirection.In)
                    task.delay(0.3, function()
                        Tween(Main, 0.2, { GroupTransparency = 1 })
                    end)
                end)
                task.delay(0.55, function()
                    if self._visToken == token then
                        isl:Gulp()
                        isl:Refresh()
                    end
                end)
                done(0.65)
            end
        else
            Tween(self.Scale, 0.22, { Scale = s * 0.93 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
            Tween(Main, 0.22, { GroupTransparency = 1 })
            done(0.25)
        end
        if self.Island then
            self.Island:Refresh()
        end
    end
end

function Window:Toggle()
    self:SetVisible(not self.Visible)
end

function Window:_hideToIsland()
    self:SetVisible(false)
    if not self._hintShown then
        self._hintShown = true
        local how = self.Island and "Click the island at the top" or "Use the floating button"
        if self.ToggleKey then
            how = how .. " or press " .. self.ToggleKey.Name
        end
        self:Notify({ Title = self.Title .. " is hidden", Content = how .. " to open it again.", Icon = "eye-off", Duration = 4 })
    end
end

function Window:SetScale(s)
    self.UserScale = math.clamp(tonumber(s) or 1, 0.5, 1.5)
    self:_applyLayout(true)
end

function Window:SetBlur(on)
    self.BlurEnabled = on and true or false
    if self.Visible then
        self:_blur(self.BlurEnabled)
    end
end

function Window:Zoom(on)
    if on == nil then
        on = not self.Zoomed
    end
    self.Zoomed = on
    self:_applyLayout(true)
end

-- Colour palette: Slime / Berry / Honey / Ocean (Slime style), Matrix / Ember / Neon / Ice (Tech)
function Window:SetPalette(name)
    local set = SlimeUI.Palettes[self.Style]
    if not set[name or ""] then
        return false
    end
    Theme.Build(self.S, name)
    self.Palette = name
    Repaint(true)
    self:_saveLook()
    return true
end

function Window:_saveLook()
    local all = ReadJSON(SlimeUI.Folder .. "/look.json") or {}
    all[self.Style] = { Palette = self.Palette, Fx = self.BackdropOn, Notify = self.IslandNotify }
    if typeof(writefile) == "function" then
        WriteJSON(SlimeUI.Folder .. "/look.json", all)
    end
end

-- How many feature toggles are on (Settings toggles do not count)
function Window:_runningCount()
    local n = 0
    for _, t in ipairs(self._toggles) do
        if t.Api.Value and not t.Tab.IsSettings then
            n += 1
        end
    end
    return n
end

function Window:Destroy()
    if self.Destroyed then
        return
    end
    self.Destroyed = true
    self:_closeMenu()
    for _, c in ipairs(self._conns) do
        pcall(function()
            c:Disconnect()
        end)
    end
    table.clear(self._conns)
    if self.BlurFx then
        local fx = self.BlurFx
        Tween(fx, 0.25, { Size = 0 })
        task.delay(0.3, function()
            fx:Destroy()
        end)
    end
    Tween(self.Main, 0.25, { GroupTransparency = 1 })
    Tween(self.Scale, 0.25, { Scale = self.Scale.Scale * 0.92 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
    local gui = self.Gui
    task.delay(0.3, function()
        gui:Destroy()
    end)
    if env.__SlimeUIWindow == self then
        env.__SlimeUIWindow = nil
    end
end
