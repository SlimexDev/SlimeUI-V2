---------------------------------------------------------------------
-- Startup and intros
-- Slime: a drop falls, splashes, the window grows out of the splash, cards pop in,
--        the mascot says hi and the island buds up.
-- Tech:  a loader counts to 100 %, the logo flies into the sidebar, the window builds
--        itself from tiles, then the island extends.
---------------------------------------------------------------------
function Window:_start()
    local opts = self.Opts
    if opts.Island ~= false then
        self.Island = UI.Island(self)
    end
    self.Backdrop = UI.Backdrop(self)
    self.Cmd = UI.CommandPalette(self)
    table.insert(self._cmds, {
        Title = "Replay intro",
        Group = "Look",
        Rank = 4,
        Run = function()
            self:ReplayIntro()
        end,
    })
    task.defer(function()
        if not self.Current then
            local first
            for _, t in ipairs(self.Tabs) do
                if not first or t.Order < first.Order then
                    first = t
                end
            end
            if first then
                self:SelectTab(first)
            end
        end
    end)
    if opts.Intro == false or opts.Loader == false then
        task.defer(function()
            self:_open(false)
        end)
    else
        task.defer(function()
            self:_intro()
        end)
    end
end

function Window:_open(fromIntro)
    if self.Destroyed then
        return
    end
    self._introShow = fromIntro
    self:SetVisible(true)
    self._introRunning = false
    self:_afterOpen()
end

-- after the window is up: cards pop in, "Hi there!", the island appears
function Window:_afterOpen()
    local S = self.S
    task.delay(0.1, function()
        if self.Current and not self.Destroyed then
            UI.Pop(self.Current.Page)
        end
    end)
    if not S.Tech and not self.Compact then
        task.delay(0.65, function()
            if self.Visible and not self.Destroyed then
                UI.Hi(self.Brand, UDim2.fromOffset(32, -16), "Hi there!")
            end
        end)
    end
    if self.Island then
        task.delay(S.Tech and 0.7 or 0.75, function()
            if self.Destroyed then
                return
            end
            if self.Island.Root.Visible then
                self.Island:Gulp()
                self.Island:Refresh()
            else
                self.Island:Bud()
            end
        end)
    end
end

function Window:_intro()
    if self.Destroyed then
        return
    end
    self._introRunning = true
    self:_blur(self.BlurEnabled)
    if self.S.Tech then
        self:_introTech()
    else
        self:_introSlime()
    end
end

function Window:ReplayIntro()
    if self._introRunning or self.Destroyed then
        return
    end
    if self.Cmd then
        self.Cmd:Close()
    end
    self._visToken = {}
    self.Visible = false
    self._collapsed = false
    self._animating = false
    self.Holder.Visible = false
    self.Main.GroupTransparency = 1
    if self.Backdrop then
        self.Backdrop.GroupTransparency = 1
    end
    if self.Island then
        self.Island:Refresh()
    end
    self:_intro()
end

-- where the window will sit on screen (absolute pixels)
function Window:_screenRect()
    local _, s = self:_metrics()
    local vp = self.Gui.AbsoluteSize
    local pos = self._restore or UDim2.fromScale(0.5, 0.5)
    local cx = vp.X * pos.X.Scale + pos.X.Offset
    local cy = vp.Y * pos.Y.Scale + pos.Y.Offset
    local w, h = self.Base.X * s, self.Base.Y * s
    return cx, cy, w, h, s
end

function Window:_introSlime()
    local root = New("Frame", { Name = "Intro", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 60, Parent = self.Gui })
    local cx, cy, _, _, s = self:_screenRect()
    local T = Theme.T
    local function blob(w, h, color)
        local f = New("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Size = UDim2.fromOffset(w, h),
            BackgroundColor3 = color or WHITE,
            BorderSizePixel = 0,
            ZIndex = 61,
            Parent = root,
        }, { Corner(0.5, true) })
        if not color then
            New("UIGradient", { Rotation = 90, Color = ColorSequence.new(T.A, T.B), Parent = f })
        end
        return f
    end
    -- the drop falls, stretching, then squashes flat on landing
    local drop = blob(40, 56)
    drop.Position = UDim2.fromOffset(cx, cy - 420)
    Tween(drop, 0.6, { Position = UDim2.fromOffset(cx, cy) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
    task.delay(0.6, function()
        Tween(drop, 0.12, { Size = UDim2.fromOffset(100, 22) }, Enum.EasingStyle.Quad)
        Tween(drop, 0.3, { Size = UDim2.fromOffset(150, 10), BackgroundTransparency = 1 })
        -- splash: droplets fly out and fall
        local dirs = { { -90, -60, 24 }, { 95, -50, 24 }, { -40, -100, 16 }, { 50, -95, 16 }, { -130, -20, 16 }, { 135, -15, 16 }, { -70, -30, 12 }, { 75, -35, 12 } }
        for i, d in ipairs(dirs) do
            local p = blob(d[3], d[3], i % 2 == 0 and T.B or T.A)
            p.Position = UDim2.fromOffset(cx, cy)
            local tx, ty = cx + d[1], cy + d[2]
            Tween(p, 0.42, { Position = UDim2.fromOffset(tx, ty) }, Enum.EasingStyle.Quad)
            task.delay(0.3, function()
                Tween(p, 0.4, { Position = UDim2.fromOffset(tx, ty + 34), Size = UDim2.fromOffset(4, 4), BackgroundTransparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
            end)
        end
        -- the window grows out of the splash and wobbles into shape
        task.delay(0.08, function()
            self.Scale.Scale = s * 0.06
            self:_open(true)
            Tween(self.Scale, 1.1, { Scale = s }, Enum.EasingStyle.Elastic)
        end)
        task.delay(1.2, function()
            root:Destroy()
        end)
    end)
end

function Window:_introTech()
    local S = self.S
    local root = New("Frame", { Name = "Intro", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 60, Parent = self.Gui })
    local cx, cy, w, h, s = self:_screenRect()
    local T = Theme.T
    -- loader: title, a thin bar, the current step and a percentage
    local loader = New("CanvasGroup", {
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.fromOffset(cx, cy + 20),
        Size = UDim2.fromOffset(300, 70),
        BackgroundTransparency = 1,
        GroupTransparency = 1,
        ZIndex = 62,
        Parent = root,
    })
    Text({ Size = UDim2.new(1, 0, 0, 24), Text = self.Title, TextSize = 20, FontFace = F(W_SEMI), TextColor3 = T.Text, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 63, Parent = loader })
    local track = New("Frame", { Position = UDim2.fromOffset(0, 36), Size = UDim2.new(1, 0, 0, 2), BackgroundColor3 = RGB(22, 24, 29), BorderSizePixel = 0, ZIndex = 63, Parent = loader }, { Corner(1) })
    local bar = New("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = WHITE, BorderSizePixel = 0, ZIndex = 64, Parent = track })
    New("UIGradient", { Color = ColorSequence.new(T.A, T.B), Parent = bar })
    local msg = Text({ Position = UDim2.fromOffset(0, 46), Size = UDim2.new(1, -50, 0, 14), Text = "RESOLVING GAME", TextSize = 11, FontFace = S.Mono, TextColor3 = T.Sub, ZIndex = 63, Parent = loader })
    local pct = Text({ AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 46), Size = UDim2.fromOffset(50, 14), Text = "0%", TextSize = 11, FontFace = S.Mono, TextColor3 = T.Sub, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 63, Parent = loader })
    loader.Position = UDim2.fromOffset(cx, cy + 28)
    Tween(loader, 0.45, { GroupTransparency = 0, Position = UDim2.fromOffset(cx, cy + 20) })
    -- the logo above the loader
    local logo = UI.Mascot(root, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(cx, cy - 30), Size = UDim2.fromOffset(72, 72), Bob = false, Shine = false, ZIndex = 63 })
    local msgs = { "RESOLVING GAME", "CHECKING KEY", "LOADING MODULES", "READY" }
    task.spawn(function()
        local p = 0
        while p < 100 do
            p = math.min(100, p + 2 + math.random(0, 2))
            bar.Size = UDim2.fromScale(p / 100, 1)
            pct.Text = p .. "%"
            msg.Text = msgs[math.min(4, math.floor(p / 26) + 1)]
            if p >= 100 then
                pct.TextColor3 = T.AText
            end
            task.wait(0.022)
        end
    end)
    task.delay(1.15, function()
        -- stage 1: loader leaves, the logo flies to the sidebar, tiles build the window
        Tween(loader, 0.3, { GroupTransparency = 1, Position = UDim2.fromOffset(cx, cy + 14) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        local lx, ly = cx - w / 2 + (18 + 17) * s, cy - h / 2 + (18 + 17) * s
        Tween(logo.Root, 0.75, { Position = UDim2.fromOffset(lx, ly), Size = UDim2.fromOffset(34 * s, 34 * s) }, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut)
        local grid = New("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromOffset(cx, cy),
            Size = UDim2.fromOffset(w, h),
            BackgroundTransparency = 1,
            ClipsDescendants = true,
            ZIndex = 61,
            Parent = root,
        }, { Corner(S.R.Window * s) })
        local cols, rows = 12, 8
        for r = 0, rows - 1 do
            for c = 0, cols - 1 do
                local tile = New("Frame", {
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.fromScale((c + 0.5) / cols, (r + 0.5) / rows),
                    Size = UDim2.new(1 / cols, -1, 1 / rows, -1),
                    BackgroundColor3 = T.A,
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    ZIndex = 61,
                    Parent = grid,
                })
                local sc = New("UIScale", { Scale = 0.5, Parent = tile })
                task.delay((c + r) * 0.032, function()
                    Tween(sc, 0.5, { Scale = 1 }, Enum.EasingStyle.Quint)
                    Tween(tile, 0.22, { BackgroundTransparency = 0.45 })
                    task.delay(0.25, function()
                        Tween(tile, 0.3, { BackgroundColor3 = RGB(10, 12, 16), BackgroundTransparency = 0 })
                    end)
                end)
            end
        end
        task.delay(0.93, function()
            -- stage 2: the real window appears under the tiles, the tiles fade away
            self.Scale.Scale = s
            self:_open(true)
            if self.Current then
                UI.Scramble(self.HeadTitle, self.Current.Name, 0.42)
            end
            for _, tile in ipairs(grid:GetChildren()) do
                if tile:IsA("Frame") then
                    Tween(tile, 0.45, { BackgroundTransparency = 1 })
                end
            end
            Tween(logo.Root, 0.2, { Size = UDim2.fromOffset(30 * s, 30 * s) })
            task.delay(0.1, function()
                logo.Root.Visible = false
            end)
            task.delay(0.6, function()
                root:Destroy()
            end)
        end)
    end)
end
