---------------------------------------------------------------------
-- Dynamic island, notifications, the running pill and the sidebar key card
---------------------------------------------------------------------

-- "23 days left" / "5h 12m left" / "Lifetime" / "Expired", plus how full the meter is (0..1)
function UI.KeyLeft(info)
    local premium = info.Tier == "premium"
    local expiresAt = tonumber(info.ExpiresAt) or (tonumber(info.Remaining) and (info._t0 or os.time()) + tonumber(info.Remaining)) or nil
    if not expiresAt then
        return 1, "Lifetime", premium
    end
    local rem = expiresAt - os.time()
    if rem <= 0 then
        return 0, "Expired", premium
    end
    local d, h, m = math.floor(rem / 86400), math.floor(rem % 86400 / 3600), math.floor(rem % 3600 / 60)
    local text
    if d > 0 then
        text = d .. (d == 1 and " day left" or " days left")
    elseif h > 0 then
        text = string.format("%dh %dm left", h, m)
    else
        text = string.format("%dm left", math.max(1, m))
    end
    return math.clamp(rem / (premium and 30 * 86400 or 72 * 3600), 0.08, 1), text, premium, rem
end

---------------------------------------------------------------------
-- Sidebar key card: Slime = liquid tank, Tech = battery cells.
-- Without key info it shows the player instead.
---------------------------------------------------------------------
function UI.KeyCard(side, W)
    local S = W.S
    local info = W.KeyInfo
    if type(info) == "table" then
        info._t0 = info._t0 or os.time()
    end
    local card = UI.Card(side, {
        Name = "KeyCard",
        Class = "TextButton",
        Size = UDim2.new(1, -28, 0, S.Tech and 66 or 68),
        Radius = S.Tech and 12 or 18,
        Fill = S.Tech and "Field" or "Card",
    })
    card.AnchorPoint = Vector2.new(0, 1)
    card.Position = UDim2.new(0, 14, 1, -14)
    card.AutoButtonColor = false
    card.Text = ""
    local hover = New("UIScale", { Parent = card })
    W:_on(card.MouseEnter, function()
        Tween(hover, 0.35, { Scale = S.Tech and 1 or 1.02 }, Enum.EasingStyle.Back)
    end)
    W:_on(card.MouseLeave, function()
        Tween(hover, 0.35, { Scale = 1 }, Enum.EasingStyle.Back)
    end)

    local titleL = Bind(Text({
        Name = "Title",
        Position = UDim2.fromOffset(S.Tech and 54 or 57, S.Tech and 15 or 14),
        Size = UDim2.new(1, -64, 0, 18),
        Text = "",
        TextSize = S.Tech and 14 or 15,
        FontFace = S.Tech and F(W_SEMI) or S.Title,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = card,
    }), { TextColor3 = "Text" })
    local leftL = Text({
        Name = "Left",
        Position = UDim2.fromOffset(S.Tech and 54 or 57, S.Tech and 36 or 35),
        Size = UDim2.new(1, -64, 0, 15),
        Text = "",
        TextSize = S.Tech and 11 or 12,
        FontFace = S.Tech and S.Mono or F(W_REG),
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = card,
    })
    Hook(function(T)
        leftL.TextColor3 = S.Tech and T.AText or T.Sub
    end)

    if type(info) ~= "table" then
        -- no key system: show the player
        titleL.Text = LocalPlayer.DisplayName
        leftL.Text = "@" .. LocalPlayer.Name
        Hook(function(T)
            leftL.TextColor3 = T.Sub
        end)
        local av = New("ImageLabel", {
            Name = "Avatar",
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 12, 0.5, 0),
            Size = UDim2.fromOffset(34, 34),
            Image = "",
            Parent = card,
        }, { Corner("full") })
        Bind(av, { BackgroundColor3 = "Track" })
        titleL.Position = UDim2.fromOffset(56, S.Tech and 15 or 14)
        leftL.Position = UDim2.fromOffset(56, S.Tech and 36 or 35)
        task.spawn(function()
            local ok, img = pcall(function()
                return Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
            end)
            if ok and av.Parent then
                av.Image = img
            end
        end)
        return card
    end

    local update
    if S.Tech then
        -- battery: 6 cells filling from the bottom, a little cap on top
        local bat = New("Frame", {
            Name = "Battery",
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 12, 0.5, 2),
            Size = UDim2.fromOffset(30, 40),
            BackgroundTransparency = 1,
            Parent = card,
        }, { Corner(6), Pad(3, 3, 3, 3), List(2, Enum.FillDirection.Vertical, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Bottom) })
        Stroke(WHITE, 0.86, 1.5, bat)
        New("Frame", {
            Name = "Cap",
            Position = UDim2.fromOffset(7, -9),
            Size = UDim2.fromOffset(10, 3),
            BackgroundColor3 = WHITE,
            BackgroundTransparency = 0.86,
            BorderSizePixel = 0,
            Parent = bat,
        }, { Corner(1) })
        local cells = {}
        for i = 1, 6 do
            cells[i] = New("Frame", {
                Name = "Cell",
                Size = UDim2.new(1, 0, 0, 3),
                BorderSizePixel = 0,
                LayoutOrder = 7 - i,
                Parent = bat,
            }, { Corner(2) })
        end
        update = function(frac)
            local lit = math.clamp(math.ceil(frac * 6 - 0.01), 0, 6)
            local T = Theme.T
            for i, c in ipairs(cells) do
                local on = i <= lit
                c.BackgroundColor3 = i > 4 and T.B or T.A
                c.BackgroundTransparency = on and 0 or 1
                if on and not c:GetAttribute("In") then
                    c:SetAttribute("In", true)
                    c.Size = UDim2.new(1, 0, 0, 1)
                    task.delay(i * 0.08, function()
                        Tween(c, 0.4, { Size = UDim2.new(1, 0, 0, 3) }, Enum.EasingStyle.Back)
                    end)
                end
            end
        end
    else
        -- tank: liquid with a moving wave on top and bubbles inside
        local tank = New("CanvasGroup", {
            Name = "Tank",
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 12, 0.5, 0),
            Size = UDim2.fromOffset(34, 44),
            Parent = card,
        }, { Corner(11) })
        Bind(tank, { BackgroundColor3 = "Track" })
        local fill = New("Frame", {
            Name = "Liquid",
            AnchorPoint = Vector2.new(0, 1),
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.fromScale(1, 0),
            BackgroundColor3 = WHITE,
            BorderSizePixel = 0,
            Parent = tank,
        })
        AccentGradient(fill, 45)
        local wave = New("Frame", {
            Name = "Wave",
            Position = UDim2.new(0, 0, 0, -4),
            Size = UDim2.new(2, 0, 0, 8),
            BackgroundTransparency = 1,
            Parent = fill,
        })
        for i = 0, 3 do
            Bind(New("Frame", {
                Position = UDim2.fromScale(i * 0.25, 0),
                Size = UDim2.fromScale(0.25, 1),
                BorderSizePixel = 0,
                Parent = wave,
            }, { Corner(0.5, true) }), { BackgroundColor3 = "A" })
        end
        Scroll(wave, 2.4, { Position = UDim2.new(-1, 0, 0, -4) })
        UI.Bubbles(fill, 2, 0.45, 30)
        update = function(frac)
            Tween(fill, 0.9, { Size = UDim2.fromScale(1, frac) }, Enum.EasingStyle.Back)
        end
    end
    task.spawn(function()
        while card.Parent do
            local frac, text, premium = UI.KeyLeft(info)
            titleL.Text = premium and "Premium key" or "Free key"
            leftL.Text = text
            update(frac)
            task.wait(30)
        end
    end)
    return card
end

---------------------------------------------------------------------
-- "4 running" / "Resting" pill next to Hide
---------------------------------------------------------------------
function UI.RunningPill(parent, W, hide)
    local S = W.S
    local h = S.Tech and 32 or 36
    local right = (S.Tech and 20 or 22) + hide.Size.X.Offset + 12
    local pill = New("Frame", {
        Name = "Running",
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -right, 0, S.Tech and 30 or 22),
        Size = UDim2.fromOffset(110, h),
        ZIndex = 3,
        Parent = parent,
    }, { Corner(S.Tech and 9 or "full") })
    local st = Stroke(WHITE, 0, 1, pill)
    local dot = New("Frame", {
        Name = "Dot",
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, S.Tech and 12 or 14, 0.5, 0),
        Size = UDim2.fromOffset(S.Tech and 6 or 9, S.Tech and 6 or 9),
        BorderSizePixel = 0,
        ZIndex = 4,
        Parent = pill,
    }, { Corner("full") })
    local txt = Text({
        Name = "Text",
        Position = UDim2.fromOffset(S.Tech and 26 or 31, 0),
        Size = UDim2.new(1, -30, 1, 0),
        Text = "",
        TextSize = S.Tech and 11 or 13,
        FontFace = S.Tech and S.Mono or F(W_SEMI),
        ZIndex = 4,
        Parent = pill,
    })
    if not S.Tech then
        Loop(dot, 1.3, { Position = UDim2.new(0, 14, 0.5, -2) })
    end
    local api = { Frame = pill, Count = -1, Text = txt }
    local function paint()
        local T = Theme.T
        local on = api.Count > 0
        pill.BackgroundColor3 = on and T.A or T.IdleBg
        pill.BackgroundTransparency = on and 0.88 or 0
        st.Color = on and T.A or (S.Tech and RGB(38, 40, 45) or RGB(29, 33, 41))
        st.Transparency = on and 0.66 or 0
        txt.TextColor3 = on and T.AText or T.Label
        dot.BackgroundColor3 = on and T.A or (S.Tech and RGB(79, 85, 96) or RGB(95, 102, 114))
    end
    function api:Set(n)
        n = tonumber(n) or 0
        if n == self.Count then
            return
        end
        self.Count = n
        local text
        if S.Tech then
            text = n > 0 and (n .. " RUNNING") or "IDLE"
        else
            text = n > 0 and (n .. " running") or "Resting"
        end
        txt.Text = text
        local w = (S.Tech and 26 or 31) + TextWidth(text, S.Tech and 11 or 13, S.Tech and "mono" or "semi") + (S.Tech and 14 or 16)
        Tween(pill, 0.45, { Size = UDim2.fromOffset(w, h) }, Enum.EasingStyle.Back)
        paint()
    end
    Hook(function()
        paint()
    end)
    api:Set(0)
    return api
end

---------------------------------------------------------------------
-- Island
---------------------------------------------------------------------
local Island = {}
Island.__index = Island

function UI.Island(W)
    local S = W.S
    local tech = S.Tech
    local H, NH = tech and 42 or 44, 64
    local isl = setmetatable({ W = W, Queue = {}, H = H, NH = NH, Mode = nil, Width = 0, Height = 0 }, Island)

    local root = New("TextButton", {
        Name = "Island",
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 0, 10),
        Size = UDim2.fromOffset(tech and 250 or 240, H),
        AutoButtonColor = false,
        Text = "",
        ClipsDescendants = true,
        Visible = false,
        ZIndex = 45,
        Parent = W.Gui,
    }, { Corner("full") })
    Bind(root, { BackgroundColor3 = "Island" })
    Stroke(WHITE, tech and 0.88 or 0.9, 1, root)
    isl.Root = root
    isl.Scale = New("UIScale", { Parent = root })

    local function layer(name)
        return New("CanvasGroup", {
            Name = name,
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            GroupTransparency = 1,
            ZIndex = 46,
            Parent = root,
        })
    end
    isl.Layers = { idle = layer("Idle"), live = layer("Live"), note = layer("Note") }
    local L = isl.Layers

    -- idle: mascot + title + "4 running"
    UI.Mascot(L.idle, {
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, tech and 10 or 9, 0.5, 0),
        Size = UDim2.fromOffset(tech and 22 or 26, tech and 22 or 26),
        Shine = false,
        Bob = not tech,
        ZIndex = 47,
    })
    isl.IdleX = tech and 42 or 45
    isl.IdleTitle = Bind(Text({
        Name = "Title",
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, isl.IdleX, 0.5, 0),
        Size = UDim2.fromOffset(200, 20),
        Text = W.Title,
        TextSize = tech and 14 or 15,
        FontFace = tech and F(W_SEMI) or S.Title,
        ZIndex = 47,
        Parent = L.idle,
    }), { TextColor3 = "Text" })
    isl.IdleLabel = Bind(Text({
        Name = "Label",
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, isl.IdleX + 100, 0.5, 0),
        Size = UDim2.fromOffset(160, 18),
        Text = "",
        TextSize = tech and 11 or 13,
        FontFace = tech and S.Mono or F(W_REG),
        ZIndex = 47,
        Parent = L.idle,
    }), { TextColor3 = "Label" })

    -- live: what the task is doing right now
    if tech then
        isl.LiveDot = New("Frame", {
            Name = "Dot",
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 14, 0.5, 0),
            Size = UDim2.fromOffset(7, 7),
            BorderSizePixel = 0,
            ZIndex = 47,
            Parent = L.live,
        }, { Corner("full") })
        Bind(isl.LiveDot, { BackgroundColor3 = "A" })
        Loop(isl.LiveDot, 0.9, { BackgroundTransparency = 0.6 })
    else
        UI.Mascot(L.live, {
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 9, 0.5, 0),
            Size = UDim2.fromOffset(26, 26),
            Shine = false,
            ZIndex = 47,
        })
    end
    isl.LiveTitle = Bind(Text({
        Name = "Title",
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, tech and 31 or 45, 0.5, 0),
        Size = UDim2.fromOffset(100, 20),
        Text = "",
        TextSize = tech and 13 or 14,
        FontFace = tech and F(W_SEMI) or S.Title,
        ZIndex = 47,
        Parent = L.live,
    }), { TextColor3 = "Text" })
    isl.LiveStep = Bind(Text({
        Name = "Step",
        AnchorPoint = Vector2.new(0, 0.5),
        Size = UDim2.fromOffset(80, 18),
        Text = "",
        TextSize = tech and 11 or 12,
        FontFace = tech and S.Mono or F(W_REG),
        ZIndex = 47,
        Parent = L.live,
    }), { TextColor3 = tech and "Sub" or "Label" })
    isl.LiveCount = Bind(Text({
        Name = "Count",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -16, 0.5, 0),
        Size = UDim2.fromOffset(60, 18),
        Text = "",
        TextSize = tech and 12 or 14,
        FontFace = tech and S.Mono or S.Title,
        TextXAlignment = Enum.TextXAlignment.Right,
        ZIndex = 47,
        Parent = L.live,
    }), { TextColor3 = "AText" })
    isl.LiveTrack = New("Frame", {
        Name = "Track",
        AnchorPoint = Vector2.new(0, 0.5),
        Size = UDim2.fromOffset(80, tech and 9 or 10),
        BackgroundTransparency = tech and 1 or 0,
        BackgroundColor3 = RGB(31, 36, 44),
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = 47,
        Parent = L.live,
    }, { Corner(tech and 0 or 5) })
    if tech then
        isl.LiveBars = {}
        for i = 1, 12 do
            isl.LiveBars[i] = New("Frame", {
                AnchorPoint = Vector2.new(1, 0),
                Position = UDim2.new(1, -(12 - i) * 6, 0, 0),
                Size = UDim2.new(0, 4, 1, 0),
                BackgroundColor3 = RGB(26, 29, 34),
                BorderSizePixel = 0,
                ZIndex = 48,
                Parent = isl.LiveTrack,
            }, { Corner(2) })
        end
    else
        isl.LiveFill = New("Frame", {
            Name = "Fill",
            Size = UDim2.fromScale(0, 1),
            BackgroundColor3 = WHITE,
            BorderSizePixel = 0,
            ZIndex = 48,
            Parent = isl.LiveTrack,
        }, { Corner(5) })
        AccentGradient(isl.LiveFill, 0)
    end

    -- note: icon, title, text and a draining bar
    isl.NoteScale = New("UIScale", { Parent = L.note })
    isl.NoteIcon = New("Frame", {
        Name = "Icon",
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, tech and 12 or 11, 0.5, 0),
        Size = UDim2.fromOffset(tech and 34 or 36, tech and 34 or 36),
        BackgroundColor3 = WHITE,
        BorderSizePixel = 0,
        ZIndex = 47,
        Parent = L.note,
    }, { Corner(tech and 10 or "full") })
    isl.NoteGrad = AccentGradient(isl.NoteIcon, 45)
    isl.NoteGlyph = Icon("check", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(18, 18),
        ZIndex = 48,
        Parent = isl.NoteIcon,
    })
    isl.NoteX = tech and 60 or 60
    isl.NoteTitle = Bind(Text({
        Name = "Title",
        Position = UDim2.fromOffset(isl.NoteX, tech and 13 or 12),
        Size = UDim2.new(1, -isl.NoteX - 80, 0, 20),
        Text = "",
        TextSize = tech and 14 or 15,
        FontFace = tech and F(W_SEMI) or S.Title,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 47,
        Parent = L.note,
    }), { TextColor3 = "Text" })
    isl.NoteSub = Bind(Text({
        Name = "Content",
        Position = UDim2.fromOffset(isl.NoteX, tech and 35 or 34),
        Size = UDim2.new(1, -isl.NoteX - 80, 0, 16),
        Text = "",
        TextSize = tech and 11 or 12,
        FontFace = tech and S.Mono or F(W_REG),
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 47,
        Parent = L.note,
    }), { TextColor3 = "Label" })
    local drainTrack = New("Frame", {
        Name = "Drain",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -16, 0.5, 0),
        Size = UDim2.fromOffset(tech and 52 or 46, tech and 3 or 5),
        BackgroundColor3 = tech and RGB(26, 29, 34) or RGB(31, 36, 44),
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = 47,
        Parent = L.note,
    }, { Corner(3) })
    isl.Drain = New("Frame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = WHITE,
        BorderSizePixel = 0,
        ZIndex = 48,
        Parent = drainTrack,
    }, { Corner(3) })
    AccentGradient(isl.Drain, 0)
    Hook(function()
        isl:_paintNote()
    end)

    W:_on(root.MouseEnter, function()
        Tween(isl.Scale, 0.35, { Scale = 1.04 }, Enum.EasingStyle.Back)
    end)
    W:_on(root.MouseLeave, function()
        Tween(isl.Scale, 0.35, { Scale = 1 }, Enum.EasingStyle.Back)
    end)
    W:_on(root.MouseButton1Click, function()
        if not W.Destroyed and not W._introRunning then
            W:Toggle()
        end
    end)
    task.spawn(function()
        while root.Parent do
            task.wait(0.25)
            if root.Visible then
                pcall(isl.Refresh, isl)
            end
            if W.Pill then
                pcall(W.Pill.Set, W.Pill, W:_runningCount())
            end
        end
    end)
    return isl
end

function Island:_paintNote()
    local T, tech = Theme.T, self.W.S.Tech
    local o = self.Note
    local kind = o and o.Kind
    if kind == "Error" or kind == "Warning" then
        self.NoteGrad.Enabled = false
        self.NoteIcon.BackgroundColor3 = kind == "Error" and RED or AMBER
        self.NoteGlyph.ImageColor3 = WHITE
    elseif o and o.Ok == false then
        self.NoteGrad.Enabled = false
        self.NoteIcon.BackgroundColor3 = tech and RGB(26, 29, 34) or RGB(35, 40, 49)
        self.NoteGlyph.ImageColor3 = tech and RGB(199, 204, 212) or RGB(201, 206, 214)
    else
        self.NoteGrad.Enabled = true
        self.NoteIcon.BackgroundColor3 = WHITE
        self.NoteGlyph.ImageColor3 = T.Ink
    end
end

function Island:_want()
    if self.Note then
        return "note"
    end
    local t = self.W._task
    if self.W.Visible and t and t.Running and not t.Paused then
        return "live"
    end
    return "idle"
end

function Island:Refresh(force)
    local W, tech = self.W, self.W.S.Tech
    local running = W:_runningCount()
    local label
    if not W.Visible then
        label = tech and "TAP TO OPEN" or "Tap to open"
    else
        label = tech and (running .. " RUNNING") or (running .. " running")
    end
    self.IdleLabel.Text = label
    local tw = TextWidth(W.Title, tech and 14 or 15, tech and "semi" or "round")
    self.IdleTitle.Size = UDim2.fromOffset(tw + 4, 20)
    self.IdleLabel.Position = UDim2.new(0, self.IdleX + tw + 10, 0.5, 0)
    local lw = TextWidth(label, tech and 11 or 13, tech and "mono" or nil)
    local idleW = math.max(W.Visible and (tech and 250 or 240) or (tech and 280 or 270), self.IdleX + tw + 10 + lw + 16)

    local liveW = 350
    local t = W._task
    if t then
        local step = t.Paused and "Paused" or (t.Steps and t.Steps[t.Step] or "")
        if tech then
            step = string.upper(step)
        end
        self.LiveTitle.Text = t.Title or "Working"
        self.LiveStep.Text = step
        self.LiveCount.Text = (tech and "x" or "×") .. tostring(t.Cycles or 0)
        local x0 = tech and 31 or 45
        local w1 = TextWidth(self.LiveTitle.Text, tech and 13 or 14, tech and "semi" or "round")
        local w2 = TextWidth(step, tech and 11 or 12, tech and "mono" or nil)
        local w3 = TextWidth(self.LiveCount.Text, tech and 12 or 14, tech and "mono" or "round")
        self.LiveTitle.Size = UDim2.fromOffset(w1 + 4, 20)
        self.LiveStep.Position = UDim2.new(0, x0 + w1 + 10, 0.5, 0)
        local trackX = x0 + w1 + 10 + w2 + 10
        local trackW = math.max(tech and 70 or 60, liveW - trackX - w3 - 26)
        liveW = trackX + trackW + 10 + w3 + 16
        self.LiveTrack.Position = UDim2.new(0, trackX, 0.5, 0)
        self.LiveTrack.Size = UDim2.fromOffset(trackW, tech and 9 or 10)
        local p = math.clamp(t.Progress or 0, 0, 1)
        if self.LiveFill then
            Tween(self.LiveFill, 0.5, { Size = UDim2.fromScale(math.max(p, 0.04), 1) }, Enum.EasingStyle.Back)
        else
            local lit = math.ceil(p * 12)
            for i, b in ipairs(self.LiveBars) do
                b.BackgroundColor3 = i <= lit and Theme.T.A or RGB(26, 29, 34)
            end
        end
    end

    local mode = self:_want()
    if mode ~= self.Mode or force then
        self.Mode = mode
        for name, l in pairs(self.Layers) do
            if name == mode then
                task.delay(0.06, function()
                    if self.Mode == name then
                        Tween(l, 0.3, { GroupTransparency = 0 })
                    end
                end)
            else
                Tween(l, 0.15, { GroupTransparency = 1 })
            end
        end
        if mode == "note" then
            self.NoteScale.Scale = 0.9
            Tween(self.NoteScale, 0.4, { Scale = 1 }, Enum.EasingStyle.Back)
        end
    end
    local w, h
    if mode == "note" then
        w, h = self.NoteW or (tech and 392 or 384), self.NH
    elseif mode == "live" then
        w, h = liveW, self.H
    else
        w, h = idleW, self.H
    end
    if w ~= self.Width or h ~= self.Height then
        self.Width, self.Height = w, h
        Tween(self.Root, tech and 0.55 or 0.6, { Size = UDim2.fromOffset(w, h) }, Enum.EasingStyle.Back)
    end
end

function Island:_next()
    local o = table.remove(self.Queue, 1)
    if not o then
        self.Note = nil
        self:Refresh()
        return
    end
    local tech = self.W.S.Tech
    self.Note = o
    local token = {}
    self._tok = token
    self.NoteTitle.Text = o.Title or self.W.Title
    self.NoteSub.Text = o.Content or ""
    local glyph = (o.Icon and GetIcon(o.Icon))
        or (o.Kind == "Error" and GetIcon("x"))
        or (o.Kind == "Warning" and GetIcon("alert-triangle"))
        or (o.Ok == false and GetIcon("minus"))
        or GetIcon("check")
    self.NoteGlyph.Image = glyph or ""
    self:_paintNote()
    local tw = math.max(
        TextWidth(self.NoteTitle.Text, tech and 14 or 15, tech and "semi" or "round"),
        TextWidth(self.NoteSub.Text, tech and 11 or 12, tech and "mono" or nil)
    )
    self.NoteW = math.clamp(self.NoteX + tw + 16 + (tech and 52 or 46) + 16, tech and 392 or 384, 560)
    local dur = math.clamp(tonumber(o.Duration) or 2.6, 1.2, 10)
    if #self.Queue > 0 then
        dur = math.min(dur, 1.6)
    end
    self.Drain.Size = UDim2.fromScale(1, 1)
    Tween(self.Drain, dur, { Size = UDim2.fromScale(0, 1) }, Enum.EasingStyle.Linear)
    self:Refresh()
    task.delay(dur, function()
        if self._tok == token then
            self:_next()
        end
    end)
end

-- o = { Title, Content, Ok, Kind = "Error" | "Warning", Icon, Duration }
function Island:Notify(o)
    table.insert(self.Queue, o)
    while #self.Queue > 4 do
        table.remove(self.Queue, 1)
    end
    if not self.Root.Visible then
        return -- shown once the island appears
    end
    if not self.Note then
        self:_next()
    elseif #self.Queue == 1 then
        local token = {}
        self._tok = token
        task.delay(0.9, function()
            if self._tok == token then
                self:_next()
            end
        end)
    end
end

-- First appearance: Slime buds up from below, Tech extends from a thin line
function Island:Bud()
    local root, tech = self.Root, self.W.S.Tech
    root.Visible = true
    self:Refresh(true)
    if tech then
        root.Size = UDim2.fromOffset(self.Width * 0.06, self.Height * 0.4)
        Tween(root, 0.55, { Size = UDim2.fromOffset(self.Width, self.Height) }, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut)
    else
        self.Scale.Scale = 0.3
        root.Position = UDim2.new(0.5, 0, 0, 50)
        Tween(root, 0.8, { Position = UDim2.new(0.5, 0, 0, 10) }, Enum.EasingStyle.Back)
        Tween(self.Scale, 0.8, { Scale = 1 }, Enum.EasingStyle.Back)
    end
    if #self.Queue > 0 and not self.Note then
        task.delay(0.6, function()
            if not self.Note then
                self:_next()
            end
        end)
    end
end

-- Swallowing / spitting the window
function Island:Gulp()
    if not self.Root.Visible then
        return
    end
    Tween(self.Scale, 0.14, { Scale = 1.12 }, Enum.EasingStyle.Quad)
    task.delay(0.14, function()
        Tween(self.Scale, 0.6, { Scale = 1 }, Enum.EasingStyle.Elastic)
    end)
end

---------------------------------------------------------------------
-- Notifications: through the island, or a toast when the island is off
---------------------------------------------------------------------
function Window:Notify(a, b, c)
    local o = type(a) == "table" and a or { Title = a, Content = b, Duration = c }
    local n = {
        Title = o.Title or self.Title,
        Content = o.Content or o.Text,
        Ok = o.Ok,
        Kind = (o.Type == "Error" or o.Type == "Warning") and o.Type or nil,
        Icon = o.Icon,
        Duration = o.Duration,
    }
    if self.Island then
        self.Island:Notify(n)
        return
    end
    -- toast in the top right
    local S, T = self.S, Theme.T
    self._toasts = self._toasts or New("Frame", {
        Name = "Toasts",
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -16, 0, 16),
        Size = UDim2.new(0, 340, 1, -32),
        BackgroundTransparency = 1,
        Parent = self.Gui,
    }, { List(10) })
    local toast = UI.Card(self._toasts, { Height = 64, Radius = S.Tech and 12 or 22, Fill = "Card" })
    toast.LayoutOrder = -os.clock() * 1000
    local sc = New("UIScale", { Scale = 0.85, Parent = toast })
    Tween(sc, 0.5, { Scale = 1 }, Enum.EasingStyle.Back)
    Text({ Position = UDim2.fromOffset(16, 12), Size = UDim2.new(1, -32, 0, 20), Text = n.Title, TextColor3 = T.Text, TextSize = 14, FontFace = S.Tech and F(W_SEMI) or S.Title, TextTruncate = Enum.TextTruncate.AtEnd, Parent = toast })
    Text({ Position = UDim2.fromOffset(16, 33), Size = UDim2.new(1, -32, 0, 18), Text = n.Content or "", TextColor3 = T.Label, TextSize = 12, TextTruncate = Enum.TextTruncate.AtEnd, Parent = toast })
    task.delay(math.clamp(tonumber(n.Duration) or 3, 1, 10), function()
        Tween(sc, 0.25, { Scale = 0.9 })
        Tween(toast, 0.25, { BackgroundTransparency = 1 })
        task.delay(0.26, function()
            toast:Destroy()
        end)
    end)
end

-- A feature toggle was flipped by the user: say so in the island
function Window:_feature(tab, o, on)
    if tab.IsSettings then
        return
    end
    if self._log then
        self._log:Log((o.Name or "Feature") .. (on and " enabled" or " disabled"))
    end
    if not self.Island or self.IslandNotify == false then
        return
    end
    self.Island:Notify({
        Title = (o.Name or "Feature") .. (on and " on" or " off"),
        Content = on and (o.Description or "Running") or "Stopped",
        Ok = on,
        Duration = 2.6,
    })
end
