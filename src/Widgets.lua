---------------------------------------------------------------------
-- Widgets from the mockups: columns, status tiles, "Now doing", session chart,
-- counters, session goal, activity log and the teleport places.
-- Every widget can go in a tab or in a column: Tab:Columns(2) returns columns
-- that take the same calls as a tab.
---------------------------------------------------------------------

-- local left, right = Tab:Columns(2)
function Tab:Columns(n)
    n = math.max(1, math.floor(tonumber(n) or 2))
    local gap = 12
    local row = New("Frame", {
        Name = "Columns",
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        LayoutOrder = self:_next(),
        Parent = self:_host(),
    })
    local cols = {}
    for i = 1, n do
        local f = New("Frame", {
            Name = "Column" .. i,
            Position = UDim2.new((i - 1) / n, math.floor((i - 1) * gap / n), 0, 0),
            Size = UDim2.new(1 / n, -math.ceil(gap * (n - 1) / n), 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Parent = row,
        }, { List(gap) })
        cols[i] = setmetatable({ Tab = self, Frame = f }, {
            __index = function(_, k)
                local fn = Tab[k]
                if type(fn) ~= "function" then
                    return nil
                end
                return function(col, ...)
                    local tab = col.Tab
                    local oldCol, oldSec = tab._column, tab._section
                    tab._column, tab._section = col.Frame, rawget(col, "_section")
                    local res = table.pack(pcall(fn, tab, ...))
                    rawset(col, "_section", tab._section)
                    tab._column, tab._section = oldCol, oldSec
                    if not res[1] then
                        error(res[2], 2)
                    end
                    return table.unpack(res, 2, res.n)
                end
            end,
        })
    end
    return table.unpack(cols)
end

---------------------------------------------------------------------
-- Status tiles. No items: FPS, Ping, Key and Executor, kept up to date.
-- Tab:Stats({ { Name = "Coins", Value = "1.2M", Unit = "", Sub = "+20K / min", Bar = 0.6 } }) -> api:Set(name, props)
---------------------------------------------------------------------
function Tab:Stats(items)
    local S, W = Theme.Style, self.Window
    local tech = S.Tech
    local auto = items == nil
    if auto then
        items = {
            { Name = "FPS", Value = "60" },
            { Name = "Ping", Value = "0", Unit = "ms" },
            { Name = "Key", Value = "-" },
            { Name = "Executor", Value = "-" },
        }
    end
    local n = #items
    local h = tech and 82 or 92
    local holder = New("Frame", {
        Name = "Stats",
        Size = UDim2.new(1, 0, 0, h),
        BackgroundTransparency = 1,
        LayoutOrder = self:_next(),
        Parent = self:_host(),
    })
    New("UIGridLayout", {
        CellSize = UDim2.new(1 / n, -math.ceil(12 * (n - 1) / n), 1, 0),
        CellPadding = UDim2.fromOffset(12, 0),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = holder,
    })
    local tiles = {}
    for i, it in ipairs(items) do
        local tile = UI.Card(holder, { Name = "Tile", LayoutOrder = i, Radius = S.R.Tile, Clip = true })
        local name = Bind(Text({
            Name = "Label",
            Position = UDim2.fromOffset(14, 13),
            Size = UDim2.new(1, -40, 0, 14),
            Text = tech and string.upper(it.Name or "") or (it.Name or ""),
            TextSize = tech and 11 or 12,
            FontFace = tech and S.Mono or F(W_REG),
            Parent = tile,
        }), { TextColor3 = tech and "Sub" or "Label" })
        local dot = New("Frame", {
            Name = "Dot",
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -14, 0, 20),
            Size = UDim2.fromOffset(tech and 6 or 9, tech and 6 or 9),
            BorderSizePixel = 0,
            Parent = tile,
        }, { Corner("full") })
        local value = Bind(Text({
            Name = "Value",
            Position = UDim2.fromOffset(14, tech and 35 or 33),
            Size = UDim2.new(1, -24, 0, tech and 22 or 26),
            Text = it.Value or "",
            TextSize = tech and 22 or 24,
            FontFace = tech and S.Mono or S.Title,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = tile,
        }), { TextColor3 = "Text" })
        local unit = Bind(Text({
            Name = "Unit",
            Position = UDim2.fromOffset(14, tech and 43 or 43),
            Size = UDim2.fromOffset(60, 14),
            Text = it.Unit or "",
            TextSize = tech and 11 or 12,
            FontFace = tech and S.Mono or F(W_MED),
            Parent = tile,
        }), { TextColor3 = "Sub" })
        local sub = Bind(Text({
            Name = "Sub",
            Position = UDim2.fromOffset(14, 63),
            Size = UDim2.new(1, -24, 0, 14),
            Text = it.Sub or "",
            TextSize = 11,
            Visible = not tech,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = tile,
        }), { TextColor3 = "Sub" })
        local track = New("Frame", {
            Name = "Bar",
            AnchorPoint = Vector2.new(0, 1),
            Position = tech and UDim2.new(0, 14, 1, -13) or UDim2.new(0, 0, 1, 0),
            Size = tech and UDim2.new(1, -28, 0, 3) or UDim2.new(1, 0, 0, 5),
            BackgroundColor3 = tech and RGB(34, 37, 45) or RGB(35, 40, 49),
            BorderSizePixel = 0,
            Parent = tile,
        }, { Corner(tech and 2 or 0) })
        local bar = New("Frame", {
            Name = "Fill",
            Size = UDim2.new(math.clamp(it.Bar or 0, 0, 1), 0, 1, 0),
            BackgroundColor3 = WHITE,
            BorderSizePixel = 0,
            Parent = track,
        }, { Corner(tech and 2 or 3) })
        AccentGradient(bar, 0)
        local t = { Frame = tile, Item = it, Value = value, Unit = unit, Sub = sub, Bar = bar, Dot = dot }
        function t.paint()
            dot.BackgroundColor3 = t.Item.Good == false and AMBER or Theme.T.A
            local w = TextWidth(value.Text, value.TextSize, tech and "mono" or "round")
            unit.Position = UDim2.fromOffset(14 + w + (tech and 4 or 3), tech and 43 or 43)
        end
        Hook(t.paint)
        tiles[i] = t
        tiles[it.Name or i] = t
    end
    local api = { Tiles = tiles }
    function api:Set(which, props)
        local t = tiles[which]
        if not t then
            return
        end
        for k, v in pairs(props) do
            t.Item[k] = v
        end
        if props.Value ~= nil then
            t.Value.Text = tostring(props.Value)
        end
        if props.Unit ~= nil then
            t.Unit.Text = tostring(props.Unit)
        end
        if props.Sub ~= nil then
            t.Sub.Text = tostring(props.Sub)
        end
        if props.Bar ~= nil then
            Tween(t.Bar, 0.5, { Size = UDim2.new(math.clamp(props.Bar, 0, 1), 0, 1, 0) }, Enum.EasingStyle.Back)
        end
        t.paint()
    end
    if auto then
        task.spawn(function()
            local frames, last = 0, os.clock()
            local conn = RunService.Heartbeat:Connect(function()
                frames += 1
            end)
            local exec
            pcall(function()
                if identifyexecutor then
                    exec = tostring((identifyexecutor()))
                end
            end)
            while holder.Parent do
                task.wait(1)
                local now = os.clock()
                local fps = math.floor(frames / math.max(0.001, now - last) + 0.5)
                frames, last = 0, now
                api:Set("FPS", { Value = tostring(fps), Bar = fps / 60, Good = fps >= 55, Sub = fps >= 55 and "Smooth" or "A bit slow" })
                local ping
                pcall(function()
                    ping = math.floor(game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue() + 0.5)
                end)
                if ping then
                    api:Set("Ping", { Value = tostring(ping), Bar = math.clamp(1 - ping / 100, 0.1, 1), Good = ping < 80, Sub = ping < 120 and "Stable" or "High" })
                end
                local info = W.KeyInfo
                if type(info) == "table" then
                    local frac, _, premium, rem = UI.KeyLeft(info)
                    local val, u = "Lifetime", ""
                    if rem then
                        if rem >= 86400 then
                            val, u = tostring(math.floor(rem / 86400)), "days"
                        elseif rem >= 3600 then
                            val, u = tostring(math.floor(rem / 3600)), "hours"
                        else
                            val, u = tostring(math.floor(rem / 60)), "min"
                        end
                    end
                    api:Set("Key", { Value = val, Unit = u, Bar = frac, Good = premium and frac > 0.1, Sub = premium and "Premium" or "Free" })
                else
                    api:Set("Key", { Value = "None", Unit = "", Bar = 0, Good = false, Sub = "No key system" })
                end
                api:Set("Executor", { Value = exec and "Ready" or "Unknown", Bar = 1, Good = exec ~= nil, Sub = exec or "Unknown" })
            end
            conn:Disconnect()
        end)
    end
    return api
end

---------------------------------------------------------------------
-- "Now doing": what the script is working on.
-- Tab:Task({ Title = "Auto farm", Steps = { "Find", "Move", "Work", "Collect" }, OnPause = fn })
-- api: SetStep(i, text), SetText(t), SetProgress(0..1), SetRunning(bool), Done(), Paused, Running, Cycles
---------------------------------------------------------------------
function Tab:Task(o)
    o = o or {}
    local S, W = Theme.Style, self.Window
    local tech = S.Tech
    local steps = o.Steps or { "Find", "Move", "Work", "Collect" }
    local card = UI.Card(self:_host(), { Name = "Task", Height = tech and 84 or 88, LayoutOrder = self:_next() })
    local api = { Title = o.Title or self.Name, Steps = steps, Step = 1, Progress = 0, Running = true, Paused = false, Cycles = 0, Text = o.Text or "Starting" }

    -- left: Slime mascot / Tech dashed ring with the step number
    local badge = New("Frame", {
        Name = "Badge",
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 18, 0.5, 0),
        Size = UDim2.fromOffset(tech and 52 or 58, tech and 52 or 58),
        BackgroundTransparency = 1,
        Parent = card,
    })
    local mascot, ring, stepNum
    if tech then
        ring = New("Frame", { Name = "Ring", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = badge })
        for i = 0, 7 do
            -- 8 dashes around the circle
            local a = math.rad(i * 45)
            local d = New("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.new(0.5, math.cos(a) * 24.5, 0.5, math.sin(a) * 24.5),
                Size = UDim2.fromOffset(12, 1.5),
                Rotation = i * 45 + 90,
                BorderSizePixel = 0,
                Parent = ring,
            })
            Bind(d, { BackgroundColor3 = "A" })
            d.BackgroundTransparency = 0.68
        end
        local box = New("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(36, 36),
            BackgroundTransparency = 0.9,
            Parent = badge,
        }, { Corner(10) })
        Bind(box, { BackgroundColor3 = "A" })
        Bind(Stroke(WHITE, 0.68, 1, box), { Color = "A" })
        stepNum = Bind(Text({
            Size = UDim2.fromScale(1, 1),
            Text = "01",
            TextSize = 13,
            FontFace = S.Mono,
            TextXAlignment = Enum.TextXAlignment.Center,
            Parent = box,
        }), { TextColor3 = "AText" })
    else
        local logo = UI.Logo(badge, W, UDim2.fromOffset(52, 52), { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5) })
        local pop = New("UIScale", { Parent = logo })
        mascot = {
            SetMood = function() end,
            Squash = function()
                pop.Scale = 1.2
                Tween(pop, 0.6, { Scale = 1 }, Enum.EasingStyle.Elastic)
            end,
        }
    end
    local plus = Bind(Text({
        Name = "Plus",
        AnchorPoint = Vector2.new(0.5, 1),
        Position = UDim2.new(0.5, 0, 0, 0),
        Size = UDim2.fromOffset(40, 18),
        Text = "+1",
        TextSize = tech and 12 or 16,
        FontFace = tech and S.Mono or S.Title,
        TextTransparency = 1,
        TextXAlignment = Enum.TextXAlignment.Center,
        ZIndex = 5,
        Parent = badge,
    }), { TextColor3 = "AText" })

    local x = tech and 88 or 92
    local head = Bind(Text({
        Name = "Head",
        Position = UDim2.fromOffset(x, 18),
        Size = UDim2.fromOffset(tech and 92 or 66, 18),
        Text = tech and "NOW RUNNING" or "Now doing",
        TextSize = tech and 11 or 12,
        FontFace = tech and S.Mono or F(W_REG),
        Parent = card,
    }), { TextColor3 = "Sub" })
    local text = Bind(Text({
        Name = "Text",
        Position = UDim2.fromOffset(x + (tech and 96 or 72), tech and 15 or 13),
        Size = UDim2.new(1, -x - (tech and 96 or 72) - 190, 0, 22),
        Text = "",
        TextSize = tech and 15 or 19,
        FontFace = tech and F(W_SEMI) or S.Title,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = card,
    }), { TextColor3 = "Text" })
    local timeL = Text({
        Name = "Time",
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -124, 0, 17),
        Size = UDim2.fromOffset(70, 18),
        Text = "00:00",
        TextSize = tech and 12 or 14,
        FontFace = tech and S.Mono or S.Title,
        TextColor3 = tech and RGB(161, 167, 179) or RGB(154, 161, 172),
        TextXAlignment = Enum.TextXAlignment.Right,
        Parent = card,
    })

    -- progress: Slime liquid bar with a wave, Tech 24 segments
    local track, fill, segs
    if tech then
        track = New("Frame", {
            Name = "Segments",
            Position = UDim2.fromOffset(x, 45),
            Size = UDim2.new(1, -x - 124, 0, 10),
            BackgroundTransparency = 1,
            Parent = card,
        })
        segs = {}
        for i = 1, 24 do
            segs[i] = New("Frame", {
                Position = UDim2.new((i - 1) / 24, 0, 0, 0),
                Size = UDim2.new(1 / 24, -3, 1, 0),
                BackgroundColor3 = RGB(38, 42, 50),
                BorderSizePixel = 0,
                Parent = track,
            }, { Corner(2) })
        end
    else
        track = New("Frame", {
            Name = "Track",
            Position = UDim2.fromOffset(x, 44),
            Size = UDim2.new(1, -x - 124, 0, 14),
            BorderSizePixel = 0,
            ClipsDescendants = true,
            Parent = card,
        }, { Corner(7) })
        Bind(track, { BackgroundColor3 = "Track" })
        fill = New("Frame", {
            Name = "Fill",
            Size = UDim2.fromScale(0, 1),
            BackgroundColor3 = WHITE,
            BorderSizePixel = 0,
            ClipsDescendants = true,
            Parent = track,
        }, { Corner(7) })
        AccentGradient(fill, 0)
        local wave = New("Frame", {
            Name = "Wave",
            Size = UDim2.new(2, 0, 1, 0),
            BackgroundColor3 = WHITE,
            BackgroundTransparency = 0.65,
            BorderSizePixel = 0,
            Parent = fill,
        })
        New("UIGradient", {
            Transparency = NumberSequence.new({
                NSK(0, 1), NSK(0.125, 0.35), NSK(0.25, 1), NSK(0.375, 0.35), NSK(0.5, 1),
                NSK(0.625, 0.35), NSK(0.75, 1), NSK(0.875, 0.35), NSK(1, 1),
            }),
            Parent = wave,
        })
        wave.Visible = false
    end

    track.Visible = false -- the progress bar is gone; progress still shows in the island
    local chips = New("Frame", {
        Name = "Steps",
        Position = UDim2.fromOffset(x, tech and 45 or 46),
        Size = UDim2.new(1, -x - 124, 0, tech and 24 or 26),
        BackgroundTransparency = 1,
        Parent = card,
    }, { List(6, Enum.FillDirection.Horizontal) })
    local chipList = {}
    for i, name in ipairs(steps) do
        local c = New("Frame", {
            Name = "Step",
            Size = UDim2.new(0, 0, 1, 0),
            AutomaticSize = Enum.AutomaticSize.X,
            LayoutOrder = i,
            Parent = chips,
        }, { Corner(tech and 6 or "full"), Pad(0, tech and 9 or 11, 0, tech and 9 or 11) })
        local st = Stroke(WHITE, 0, 1, c)
        local l = Text({
            Size = UDim2.new(0, 0, 1, 0),
            AutomaticSize = Enum.AutomaticSize.X,
            Text = tech and string.format("%02d %s", i, string.upper(name)) or name,
            TextSize = tech and 11 or 13,
            FontFace = tech and S.Mono or S.Title,
            Parent = c,
        })
        chipList[i] = { Frame = c, Stroke = st, Label = l }
    end

    local btn = New("TextButton", {
        Name = "Pause",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -18, 0.5, 0),
        Size = UDim2.fromOffset(tech and 84 or 92, tech and 30 or 36),
        AutoButtonColor = false,
        Text = "",
        Parent = card,
    }, { Corner(tech and 8 or "full") })
    local btnGrad = New("UIGradient", { Parent = btn })
    local btnEdge = Stroke(WHITE, 0, 1, btn)
    local btnLabel = Text({
        Size = UDim2.fromScale(1, 1),
        Text = "Pause",
        TextSize = tech and 11 or 14,
        FontFace = tech and S.Mono or S.Title,
        TextXAlignment = Enum.TextXAlignment.Center,
        Parent = btn,
    })
    UI.Press(btn)

    local elapsed = 0
    local function paint()
        local T = Theme.T
        local active = api.Running and not api.Paused
        btnGrad.Color = ColorSequence.new(T.A, T.B)
        for i, c in ipairs(chipList) do
            local on = active and i == api.Step
            local done = active and i < api.Step
            c.Frame.BackgroundColor3 = T.A
            c.Frame.BackgroundTransparency = on and 0.88 or 1
            c.Stroke.Color = on and T.A or (tech and RGB(38, 41, 47) or RGB(41, 46, 57))
            c.Stroke.Transparency = on and 0.66 or 0
            c.Label.TextColor3 = on and T.AText or (done and (tech and RGB(161, 167, 179) or RGB(154, 161, 172)) or (tech and RGB(79, 85, 96) or RGB(95, 102, 114)))
        end
        if active then
            btnGrad.Enabled = false
            btn.BackgroundColor3 = tech and T.Card or T.Track
            btn.BackgroundTransparency = tech and 1 or 0
            btnEdge.Color = tech and RGB(55, 58, 65) or RGB(54, 60, 71)
            btnEdge.Transparency = 0
            btnLabel.TextColor3 = tech and RGB(199, 204, 212) or T.Text
        else
            btnGrad.Enabled = true
            btn.BackgroundColor3 = WHITE
            btn.BackgroundTransparency = 0
            btnEdge.Transparency = 1
            btnLabel.TextColor3 = T.Ink
        end
        local word = not api.Running and "Start" or (api.Paused and "Resume" or "Pause")
        btnLabel.Text = tech and string.upper(word) or word
        text.Text = not api.Running and "Nothing running" or (api.Paused and "Paused" or api.Text)
        if stepNum then
            stepNum.Text = string.format("%02d", api.Step)
        end
        if mascot then
            mascot:SetMood(active and "happy" or "flat")
        end
        if segs then
            local lit = active and math.ceil(api.Progress * 24) or 0
            for i, s in ipairs(segs) do
                s.BackgroundColor3 = i <= lit and T.A or RGB(38, 42, 50)
            end
        end
    end
    Hook(function()
        paint()
    end)
    local spin
    task.spawn(function()
        while card.Parent do
            local active = api.Running and not api.Paused
            if ring then
                if active and not spin then
                    spin = Scroll(ring, 10, { Rotation = 360 })
                elseif not active and spin then
                    spin:Cancel()
                    spin = nil
                end
            end
            task.wait(1)
            if api.Running and not api.Paused then
                elapsed += 1
                if tech then
                    timeL.Text = string.format("%02d:%02d:%02d", math.floor(elapsed / 3600), math.floor(elapsed / 60) % 60, elapsed % 60)
                else
                    timeL.Text = string.format("%02d:%02d", math.floor(elapsed / 60) % 100, elapsed % 60)
                end
            end
        end
    end)

    function api:SetStep(i, newText)
        self.Step = math.clamp(tonumber(i) or 1, 1, #steps)
        if newText then
            self.Text = newText
        end
        paint()
    end
    function api:SetText(t)
        self.Text = tostring(t)
        paint()
    end
    function api:SetProgress(p)
        self.Progress = math.clamp(tonumber(p) or 0, 0, 1)
        if fill then
            Tween(fill, 0.5, { Size = UDim2.fromScale(self.Running and math.max(0.06, self.Progress) or 0, 1) }, Enum.EasingStyle.Back)
        else
            paint()
        end
    end
    function api:SetRunning(on)
        self.Running = on and true or false
        if not self.Running then
            self.Paused = false
            self:SetProgress(0)
        end
        paint()
    end
    function api:Done()
        self.Cycles += 1
        W._activity += 1
        plus.Position = UDim2.new(0.5, 0, 0, 6)
        plus.TextTransparency = 0
        local ps = plus:FindFirstChild("Pop") or New("UIScale", { Name = "Pop", Parent = plus })
        ps.Scale = 0.5
        Tween(ps, 0.25, { Scale = 1.2 }, Enum.EasingStyle.Back)
        Tween(plus, 0.9, { Position = UDim2.new(0.5, 0, 0, -26), TextTransparency = 1 }, Enum.EasingStyle.Quad)
        if mascot then
            mascot:Squash()
        end
    end
    W:_on(btn.MouseButton1Click, function()
        if not api.Running then
            api.Running, api.Paused = true, false
        else
            api.Paused = not api.Paused
        end
        paint()
        if o.OnPause then
            task.spawn(o.OnPause, api.Paused, api.Running)
        end
    end)
    paint()
    W._task = W._task or api
    return api
end

---------------------------------------------------------------------
-- Session: time in the game + an activity chart. api:Push(0..100), api:SetNote(text)
---------------------------------------------------------------------
function Tab:Session(o)
    o = o or {}
    local S, W = Theme.Style, self.Window
    local tech = S.Tech
    local h = o.Height or (tech and 138 or 150)
    local card = UI.Card(self:_host(), { Name = "Session", Height = h, LayoutOrder = self:_next(), Clip = true })
    Bind(Text({
        Name = "Head",
        Position = UDim2.fromOffset(18, 15),
        Size = UDim2.new(1, -36, 0, 16),
        Text = tech and string.upper(o.Title or "Session") or (o.Title or "Session"),
        TextSize = tech and 11 or 13,
        FontFace = tech and S.Mono or F(W_REG),
        Parent = card,
    }), { TextColor3 = tech and "Sub" or "Label" })
    local note = Bind(Text({
        Name = "Note",
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -18, 0, 15),
        Size = UDim2.fromOffset(220, 16),
        Text = o.Note or (tech and (#Players:GetPlayers() .. " / " .. Players.MaxPlayers .. " players") or "since you joined"),
        TextSize = tech and 11 or 12,
        FontFace = tech and S.Mono or F(W_REG),
        TextXAlignment = Enum.TextXAlignment.Right,
        Parent = card,
    }), { TextColor3 = tech and "Faint" or "Sub" })
    local clock = Bind(Text({
        Name = "Clock",
        Position = UDim2.fromOffset(18, tech and 37 or 35),
        Size = UDim2.new(1, -36, 0, 40),
        Text = "00:00:00",
        TextSize = tech and 34 or 38,
        FontFace = tech and S.Mono or S.Title,
        Parent = card,
    }), { TextColor3 = "Text" })
    -- activity as rounded bars (a smooth line can't be drawn cleanly with frames)
    local CH = tech and 52 or 58
    local chart = New("Frame", {
        Name = "Chart",
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.new(0, 18, 1, -14),
        Size = UDim2.new(1, -36, 0, CH),
        BackgroundTransparency = 1,
        Parent = card,
    })
    local N = 24
    local values = {}
    for i = 1, N do
        values[i] = (o.Values and tonumber(o.Values[i])) or 6
    end
    local bars = {}
    for i = 1, N do
        bars[i] = New("Frame", {
            Name = "Bar",
            AnchorPoint = Vector2.new(0, 1),
            Position = UDim2.new((i - 1) / N, 0, 1, 0),
            Size = UDim2.new(1 / N, -4, 0, 4),
            BackgroundColor3 = WHITE,
            BorderSizePixel = 0,
            Parent = chart,
        }, { Corner(tech and 2 or 3), New("UIGradient", { Rotation = 90 }) })
    end
    local api = { Values = values }
    local function render(animated)
        local T = Theme.T
        for i, b in ipairs(bars) do
            local h = math.max(4, math.clamp(values[i], 0, 100) / 100 * CH)
            local col = T.A:Lerp(T.B, (i - 1) / (N - 1))
            b.UIGradient.Color = ColorSequence.new(col, col:Lerp(T.Card, 0.35))
            b.BackgroundTransparency = i == N and 0 or (0.15 + 0.5 * (1 - i / N))
            local size = UDim2.new(1 / N, -4, 0, h)
            if animated then
                Tween(b, 0.5, { Size = size }, Enum.EasingStyle.Back)
            else
                b.Size = size
            end
        end
    end
    function api:Push(v)
        table.remove(values, 1)
        table.insert(values, math.clamp(tonumber(v) or 0, 0, 100))
        render(true)
    end
    function api:SetNote(t)
        note.Text = tostring(t)
    end
    Hook(function()
        render(false)
    end)
    task.spawn(function()
        local tick = 0
        while card.Parent do
            -- time() is how long this client has been in the game; o.Start = an os.time() to count from instead
            local e = o.Start and math.max(0, math.floor(os.time() - o.Start)) or math.floor(time())
            clock.Text = string.format("%02d:%02d:%02d", math.floor(e / 3600), math.floor(e / 60) % 60, e % 60)
            tick += 1
            if tech and not o.Note and tick % 5 == 0 then
                note.Text = #Players:GetPlayers() .. " / " .. Players.MaxPlayers .. " players"
            end
            if o.Auto ~= false and tick % 3 == 0 then
                local ev = W._activity
                W._activity = 0
                local running = W:_runningCount()
                local level = 8 + running * 9 + ev * 14
                if running > 0 then
                    level += math.random(-4, 4)
                end
                api:Push(math.clamp(level, 3, 96))
            end
            task.wait(1)
        end
    end)
    return api
end

---------------------------------------------------------------------
-- Counters side by side: Tab:Counters({ { Name = "Tasks done" }, { Name = "Money earned", Format = "short" } })
-- returns apis: api:Set(v), api:Add(n), api.Value. The rate line works itself out.
---------------------------------------------------------------------
function Tab:Counters(list)
    list = list or {}
    local S, W = Theme.Style, self.Window
    local tech = S.Tech
    local h = list.Height or (tech and 138 or 150)
    local n = math.max(1, #list)
    local holder = New("Frame", {
        Name = "Counters",
        Size = UDim2.new(1, 0, 0, h),
        BackgroundTransparency = 1,
        LayoutOrder = self:_next(),
        Parent = self:_host(),
    })
    New("UIGridLayout", {
        CellSize = UDim2.new(1 / n, -math.ceil(12 * (n - 1) / n), 1, 0),
        CellPadding = UDim2.fromOffset(12, 0),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = holder,
    })
    local apis = {}
    for i, it in ipairs(list) do
        local card = UI.Card(holder, { Name = "Counter", LayoutOrder = i })
        Bind(Text({
            Name = "Label",
            Position = UDim2.fromOffset(16, 15),
            Size = UDim2.new(1, -32, 0, 16),
            Text = tech and string.upper(it.Name or "") or (it.Name or ""),
            TextSize = tech and 11 or 13,
            FontFace = tech and S.Mono or F(W_REG),
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = card,
        }), { TextColor3 = tech and "Sub" or "Label" })
        local value = Bind(Text({
            Name = "Value",
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 16, 0.5, 4),
            Size = UDim2.new(1, -24, 0, 40),
            Text = "0",
            TextSize = tech and 30 or 36,
            FontFace = tech and S.Mono or S.Title,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = card,
        }), { TextColor3 = "Text" })
        local vs = New("UIScale", { Parent = value })
        local rate = Text({
            Name = "Rate",
            AnchorPoint = Vector2.new(0, 1),
            Position = UDim2.new(0, 16, 1, -15),
            Size = UDim2.new(1, -32, 0, 16),
            Text = "",
            TextSize = tech and 11 or 12,
            FontFace = tech and S.Mono or F(W_SEMI),
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = card,
        })
        local api = { Value = tonumber(it.Value) or 0, Name = it.Name, _hist = {} }
        local function rateText()
            local now = os.clock()
            local hist = api._hist
            while #hist > 1 and now - hist[1][1] > 60 do
                table.remove(hist, 1)
            end
            local first = hist[1]
            if not first or now - first[1] < 4 then
                return it.Hint or (tech and "WAITING" or "Counting…"), false
            end
            local per = (api.Value - first[2]) / (now - first[1]) * 60
            if per <= 0 then
                return tech and "PAUSED" or "Paused", false
            end
            return "+" .. FormatNumber(per, "short") .. (tech and " / min" or " per minute"), true
        end
        local function paintRate()
            local text, good = rateText()
            rate.Text = text
            rate.TextColor3 = good and Theme.T.AText or (tech and Theme.T.Faint or Theme.T.Sub)
        end
        local function show(pop)
            if type(it.Format) == "function" then
                value.Text = tostring(it.Format(api.Value))
            else
                value.Text = FormatNumber(api.Value, it.Format)
            end
            if pop then
                vs.Scale = 1.16
                Tween(vs, 0.5, { Scale = 1 }, Enum.EasingStyle.Back)
            end
        end
        function api:Set(v)
            v = tonumber(v) or 0
            local changed = v ~= self.Value
            self.Value = v
            table.insert(self._hist, { os.clock(), v })
            show(changed)
            paintRate()
            if changed then
                W._activity += 1
            end
        end
        function api:Add(d)
            self:Set(self.Value + (tonumber(d) or 1))
        end
        table.insert(api._hist, { os.clock(), api.Value })
        Hook(function()
            paintRate()
        end)
        show(false)
        task.spawn(function()
            while card.Parent do
                task.wait(2)
                pcall(paintRate)
            end
        end)
        apis[i] = api
        apis[it.Name or i] = api
    end
    return apis
end

function Tab:Counter(o)
    return self:Counters({ o or {} })[1]
end

---------------------------------------------------------------------
-- Session goal: Slime = liquid bar, Tech = ring of 40 ticks.
-- Tab:Goal({ Title = "Finish 10 tasks", Max = 10, Repeat = true }) -> api:Add(1), api:Set(n)
---------------------------------------------------------------------
function Tab:Goal(o)
    o = o or {}
    local S, W = Theme.Style, self.Window
    local tech = S.Tech
    local card = UI.Card(self:_host(), { Name = "Goal", Height = o.Height or (tech and 108 or 128), LayoutOrder = self:_next() })
    local x = tech and 116 or 18
    local head = Bind(Text({
        Name = "Head",
        Position = UDim2.fromOffset(x, tech and 24 or 15),
        Size = UDim2.new(1, -x - 110, 0, 16),
        Text = tech and string.upper(o.Label or "Session goal") or (o.Label or "Session goal"),
        TextSize = tech and 11 or 13,
        FontFace = tech and S.Mono or F(W_REG),
        Parent = card,
    }), { TextColor3 = tech and "Sub" or "Label" })
    local title = Bind(Text({
        Name = "Title",
        Position = UDim2.fromOffset(x, tech and 46 or 33),
        Size = UDim2.new(1, -x - (tech and 18 or 110), 0, 22),
        Text = o.Title or "Finish 10 tasks",
        TextSize = tech and 15 or 18,
        FontFace = tech and F(W_SEMI) or S.Title,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = card,
    }), { TextColor3 = "Text" })
    local noteL = Bind(Text({
        Name = "Note",
        AnchorPoint = Vector2.new(0, tech and 0 or 1),
        Position = tech and UDim2.fromOffset(x, 72) or UDim2.new(0, 18, 1, -14),
        Size = UDim2.new(1, -x - 18, 0, 16),
        Text = o.Note or "Each game decides what a task is",
        TextSize = tech and 11 or 12,
        FontFace = tech and S.Mono or F(W_REG),
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = card,
    }), { TextColor3 = "Sub" })
    local api = { Value = 0, Max = math.max(1, tonumber(o.Max) or 10), Done = 0 }
    local count, cs, fill, ticks
    if tech then
        local ring = New("Frame", {
            Name = "Ring",
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 18, 0.5, 0),
            Size = UDim2.fromOffset(80, 80),
            BackgroundTransparency = 1,
            Parent = card,
        })
        ticks = {}
        for i = 0, 39 do
            local a = i / 40 * math.pi * 2 - math.pi / 2
            local r = 35 / 88 * 80
            ticks[i + 1] = New("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.new(0.5, math.cos(a) * r, 0.5, math.sin(a) * r),
                Size = UDim2.fromOffset(7, 2),
                Rotation = math.deg(a),
                BackgroundColor3 = RGB(42, 46, 55),
                BorderSizePixel = 0,
                Parent = ring,
            }, { Corner(1) })
        end
        count = Bind(Text({
            Name = "Count",
            Size = UDim2.fromScale(1, 1),
            Text = "0/10",
            TextSize = 15,
            FontFace = S.Mono,
            TextXAlignment = Enum.TextXAlignment.Center,
            Parent = ring,
        }), { TextColor3 = "Text" })
    else
        count = Bind(Text({
            Name = "Count",
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, -18, 0, 20),
            Size = UDim2.fromOffset(100, 30),
            Text = "0/10",
            TextSize = 24,
            FontFace = S.Title,
            TextXAlignment = Enum.TextXAlignment.Right,
            Parent = card,
        }), { TextColor3 = "AText" })
        local track = New("Frame", {
            Name = "Track",
            Position = UDim2.fromOffset(18, 64),
            Size = UDim2.new(1, -36, 0, 28),
            BorderSizePixel = 0,
            ClipsDescendants = true,
            Parent = card,
        }, { Corner(14) })
        Bind(track, { BackgroundColor3 = "Track" })
        fill = New("Frame", {
            Name = "Fill",
            Size = UDim2.fromScale(0.08, 1),
            BackgroundColor3 = WHITE,
            BorderSizePixel = 0,
            ClipsDescendants = true,
            Parent = track,
        }, { Corner(14) })
        AccentGradient(fill, 0)
        UI.Bubbles(fill, 3, 0.45, 32)
    end
    cs = New("UIScale", { Parent = count })
    local function show(pop)
        local shown = api.Value
        if o.Repeat ~= false then
            shown = api.Value % api.Max
        end
        count.Text = shown .. "/" .. api.Max
        if fill then
            Tween(fill, 0.7, { Size = UDim2.fromScale(math.max(0.08, shown / api.Max), 1) }, Enum.EasingStyle.Back)
        end
        if ticks then
            local lit = math.floor(shown / api.Max * 40 + 0.5)
            for i, t in ipairs(ticks) do
                Tween(t, 0.3, { BackgroundColor3 = i <= lit and Theme.T.A or RGB(42, 46, 55) })
            end
        end
        if pop then
            cs.Scale = 1.2
            Tween(cs, 0.5, { Scale = 1 }, Enum.EasingStyle.Back)
        end
    end
    function api:Set(v)
        local before = math.floor(self.Value / self.Max)
        self.Value = math.max(0, tonumber(v) or 0)
        local after = math.floor(self.Value / self.Max)
        show(true)
        W._activity += 1
        if after > before then
            self.Done += after - before
            if W.Island and W.IslandNotify ~= false then
                W.Island:Notify({ Title = "Goal reached", Content = title.Text, Ok = true, Duration = 2.6 })
            end
            if o.Reached then
                task.spawn(o.Reached, self.Done)
            end
        end
    end
    function api:Add(d)
        self:Set(self.Value + (tonumber(d) or 1))
    end
    function api:SetMax(m)
        self.Max = math.max(1, tonumber(m) or self.Max)
        show(false)
    end
    function api:SetTitle(t)
        title.Text = tostring(t)
    end
    Hook(function()
        show(false)
    end)
    return api
end

---------------------------------------------------------------------
-- Activity log (Tech Home): newest line at the bottom, older lines fade out at the top.
-- api:Log(text). Toggles flipped by the user are logged too.
---------------------------------------------------------------------
function Tab:Activity(o)
    o = o or {}
    local S, W = Theme.Style, self.Window
    local tech = S.Tech
    local card = UI.Card(self:_host(), { Name = "Activity", Height = o.Height or 128, LayoutOrder = self:_next() })
    Bind(Text({
        Name = "Head",
        Position = UDim2.fromOffset(16, 14),
        Size = UDim2.new(1, -32, 0, 14),
        Text = tech and "ACTIVITY" or (o.Title or "Activity"),
        TextSize = tech and 11 or 13,
        FontFace = tech and S.Mono or F(W_REG),
        Parent = card,
    }), { TextColor3 = tech and "Sub" or "Label" })
    local box = New("CanvasGroup", {
        Name = "Lines",
        Position = UDim2.fromOffset(16, 36),
        Size = UDim2.new(1, -32, 1, -48),
        BackgroundTransparency = 1,
        Parent = card,
    })
    New("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NSK(0, 1), NSK(0.45, 0), NSK(1, 0) }), Parent = box })
    local list = New("Frame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Parent = box,
    }, { List(5, Enum.FillDirection.Vertical, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Bottom) })
    local api = { Lines = {} }
    local n = 0
    function api:Log(text)
        n += 1
        local e = math.floor(time())
        local line = New("Frame", {
            Size = UDim2.new(1, 0, 0, 15),
            BackgroundTransparency = 1,
            LayoutOrder = n,
            Parent = list,
        })
        Text({
            Size = UDim2.fromOffset(62, 15),
            Text = string.format("%02d:%02d:%02d", math.floor(e / 3600), math.floor(e / 60) % 60, e % 60),
            TextSize = 11,
            FontFace = S.Mono,
            TextColor3 = RGB(79, 85, 96),
            Parent = line,
        })
        local t = Text({
            Position = UDim2.fromOffset(68, 0),
            Size = UDim2.new(1, -68, 1, 0),
            Text = tostring(text),
            TextSize = 11,
            FontFace = tech and S.Mono or F(W_REG),
            TextColor3 = RGB(199, 204, 212),
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = line,
        })
        t.TextTransparency = 1
        t.Position = UDim2.fromOffset(68, 8)
        Tween(t, 0.35, { TextTransparency = 0, Position = UDim2.fromOffset(68, 0) })
        table.insert(self.Lines, line)
        while #self.Lines > 8 do
            table.remove(self.Lines, 1):Destroy()
        end
    end
    W._log = W._log or api
    if o.Welcome ~= false then
        api:Log("Session started")
    end
    return api
end

---------------------------------------------------------------------
-- Places (teleport list): Slime = picture cards, Tech = sea chart + cards.
-- Tab:Places({ Items = { { Name = "Starter Island", Sub = "Lv 1" }, ... }, Current = 1, Callback = function(item, i) end })
---------------------------------------------------------------------
local PLACE_COLORS = {
    { RGB(143, 211, 255), RGB(58, 143, 209), RGB(241, 215, 155) },
    { RGB(255, 179, 138), RGB(46, 110, 168), RGB(201, 154, 91) },
    { RGB(255, 211, 138), RGB(47, 127, 184), RGB(232, 184, 106) },
    { RGB(207, 233, 255), RGB(74, 135, 196), RGB(238, 246, 255) },
    { RGB(201, 184, 255), RGB(91, 111, 209), RGB(243, 231, 194) },
    { RGB(255, 138, 106), RGB(90, 58, 110), RGB(58, 42, 46) },
}
local MAP_SPOTS = { { 12, 72 }, { 28, 42 }, { 47, 66 }, { 63, 26 }, { 79, 52 }, { 90, 80 }, { 20, 22 }, { 55, 85 }, { 38, 18 } }

function Tab:Places(o)
    o = o or {}
    local S, W = Theme.Style, self.Window
    local tech = S.Tech
    local items = o.Items or {}
    local api = { Current = o.Current or 1, Items = items }
    local cards, mapDots = {}, {}
    local host = self:_host()

    local marker
    if tech then
        -- sea chart: faint grid, dashed route, diamond dots, a pulsing marker
        local chart = UI.Card(host, { Name = "Chart", Height = 176, LayoutOrder = self:_next(), Fill = "Sidebar", Clip = true })
        for i = 1, 40 do
            New("Frame", { Position = UDim2.fromOffset(i * 24, 0), Size = UDim2.new(0, 1, 1, 0), BackgroundColor3 = WHITE, BackgroundTransparency = 0.965, BorderSizePixel = 0, Parent = chart })
            if i < 8 then
                New("Frame", { Position = UDim2.fromOffset(0, i * 24), Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = WHITE, BackgroundTransparency = 0.965, BorderSizePixel = 0, Parent = chart })
            end
        end
        Bind(Text({ Position = UDim2.fromOffset(14, 12), Size = UDim2.fromOffset(120, 14), Text = string.upper(o.Title or "Sea chart"), TextSize = 11, FontFace = S.Mono, Parent = chart }), { TextColor3 = "Sub" })
        local spots = {}
        for i, it in ipairs(items) do
            local m = it.Map or MAP_SPOTS[(i - 1) % #MAP_SPOTS + 1]
            spots[i] = m
        end
        -- dashed route between the places, drawn as short dashes
        local route = New("Frame", { Name = "Route", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = chart })
        local function drawRoute()
            route:ClearAllChildren()
            local size = chart.AbsoluteSize / math.max(0.01, W.Scale.Scale)
            for i = 2, #spots do
                local a = Vector2.new(spots[i - 1][1] / 100 * size.X, spots[i - 1][2] / 100 * size.Y)
                local b = Vector2.new(spots[i][1] / 100 * size.X, spots[i][2] / 100 * size.Y)
                local d = b - a
                local len = d.Magnitude
                local steps = math.floor(len / 7)
                for k = 0, steps - 1 do
                    local p = a + d * ((k * 7 + 1.5) / len)
                    local dash = New("Frame", {
                        AnchorPoint = Vector2.new(0.5, 0.5),
                        Position = UDim2.fromOffset(p.X, p.Y),
                        Size = UDim2.fromOffset(3, 1.2),
                        Rotation = math.deg(math.atan2(d.Y, d.X)),
                        BackgroundTransparency = 0.68,
                        BorderSizePixel = 0,
                        Parent = route,
                    })
                    Bind(dash, { BackgroundColor3 = "A" })
                end
            end
        end
        task.defer(drawRoute)
        for i, it in ipairs(items) do
            local m = spots[i]
            local holder = New("Frame", {
                Position = UDim2.new(m[1] / 100, -4, m[2] / 100, -4),
                Size = UDim2.fromOffset(160, 8),
                BackgroundTransparency = 1,
                Parent = chart,
            })
            local dot = New("Frame", { Size = UDim2.fromOffset(8, 8), Rotation = 45, BorderSizePixel = 0, Parent = holder }, { Corner(2) })
            Text({ Position = UDim2.fromOffset(14, -4), Size = UDim2.fromOffset(140, 16), Text = it.Name, TextSize = 11, FontFace = S.Mono, TextColor3 = RGB(161, 167, 179), Parent = holder })
            mapDots[i] = dot
        end
        marker = New("Frame", {
            Name = "Marker",
            AnchorPoint = Vector2.new(0.5, 0.5),
            Size = UDim2.fromOffset(22, 22),
            BackgroundTransparency = 1,
            Parent = chart,
        }, { Corner("full") })
        local ms = Bind(Stroke(WHITE, 0.3, 1.5, marker), { Color = "A" })
        Loop(marker, 1.2, { Size = UDim2.fromOffset(28, 28) })
        Loop(ms, 1.2, { Transparency = 0.8 })
        api._spots = spots
    end

    local grid = New("Frame", {
        Name = "Places",
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        LayoutOrder = self:_next(),
        Parent = host,
    })
    New("UIGridLayout", {
        CellSize = UDim2.new(1 / 3, -(tech and 7 or 8), 0, tech and 58 or 144),
        CellPadding = UDim2.fromOffset(tech and 10 or 12, tech and 10 or 12),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = grid,
    })
    local function paint()
        local T = Theme.T
        for i, c in ipairs(cards) do
            local here = i == api.Current
            c.BtnText.Text = here and (tech and "HERE" or "Here") or (tech and "GO" or "Go")
            if here then
                c.Grad.Enabled = false
                c.Btn.BackgroundColor3 = T.A
                c.Btn.BackgroundTransparency = 0.88
                c.Edge.Color, c.Edge.Transparency = T.A, 0.66
                c.BtnText.TextColor3 = T.AText
            elseif tech then
                c.Grad.Enabled = false
                c.Btn.BackgroundTransparency = 1
                c.Edge.Color, c.Edge.Transparency = WHITE, 0.9
                c.BtnText.TextColor3 = RGB(199, 204, 212)
            else
                c.Grad.Enabled = true
                c.Btn.BackgroundColor3 = WHITE
                c.Btn.BackgroundTransparency = 0
                c.Edge.Transparency = 1
                c.BtnText.TextColor3 = T.Ink
            end
            if c.Here then
                c.Here.Visible = here
            end
        end
        for i, d in ipairs(mapDots) do
            d.BackgroundColor3 = i == api.Current and T.A or RGB(61, 66, 75)
        end
        if marker and api._spots[api.Current] then
            local m = api._spots[api.Current]
            Tween(marker, 0.6, { Position = UDim2.fromScale(m[1] / 100, m[2] / 100) }, Enum.EasingStyle.Back)
        end
        for i, c in ipairs(cards) do
            c.Btn.Size = UDim2.fromOffset(TextWidth(c.BtnText.Text, tech and 11 or 14, tech and "mono" or "round") + (tech and 22 or 30), tech and 28 or 32)
        end
    end
    for i, it in ipairs(items) do
        local card = UI.Card(grid, { Name = "Place", LayoutOrder = i, Radius = tech and 12 or 22, Clip = not tech })
        local c = {}
        if not tech then
            local col = PLACE_COLORS[(i - 1) % #PLACE_COLORS + 1]
            local sky, sea, land = it.Sky or col[1], it.Sea or col[2], it.Land or col[3]
            local pic = New("Frame", {
                Name = "Picture",
                Position = UDim2.fromOffset(14, 14),
                Size = UDim2.new(1, -28, 0, 72),
                BackgroundColor3 = WHITE,
                ClipsDescendants = true,
                Parent = card,
            }, { Corner(16) })
            New("UIGradient", { Rotation = 90, Color = ColorSequence.new(sky, sky:Lerp(WHITE, 0.55)), Parent = pic })
            New("Frame", { Name = "Sea", AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 24), BackgroundColor3 = sea, BorderSizePixel = 0, Parent = pic })
            local isle = New("Frame", {
                Name = "Land",
                AnchorPoint = Vector2.new(0.5, 1),
                Position = UDim2.new(0.5, 0, 1, -14),
                Size = UDim2.new(0.4, 0, 0, 30),
                BackgroundColor3 = land,
                BorderSizePixel = 0,
                Parent = pic,
            }, { Corner(0.5, true) })
            Loop(isle, 2.4, { Position = UDim2.new(0.5, 0, 1, -16) })
            Text({ AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 7), Size = UDim2.fromOffset(60, 16), Text = it.Sub or "", TextSize = 12, FontFace = S.Title, TextColor3 = WHITE, TextXAlignment = Enum.TextXAlignment.Right, Parent = pic })
            local here = New("Frame", {
                Name = "Here",
                Position = UDim2.fromOffset(10, 8),
                Size = UDim2.fromOffset(0, 18),
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundColor3 = RGB(24, 27, 34),
                Visible = false,
                Parent = pic,
            }, { Corner(10), Pad(0, 8, 0, 8) })
            Bind(Text({ Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X, Text = "You are here", TextSize = 11, FontFace = F(W_SEMI), Parent = here }), { TextColor3 = "AText" })
            Loop(here, 1.3, { Position = UDim2.fromOffset(10, 6) })
            c.Here = here
            Bind(Text({ Position = UDim2.new(0, 14, 1, -46), Size = UDim2.new(1, -110, 0, 32), Text = it.Name, TextSize = 16, FontFace = S.Title, TextTruncate = Enum.TextTruncate.AtEnd, Parent = card }), { TextColor3 = "Text" })
        else
            Bind(Text({ Position = UDim2.fromOffset(12, 11), Size = UDim2.new(1, -90, 0, 18), Text = it.Name, TextSize = 14, FontFace = F(W_SEMI), TextTruncate = Enum.TextTruncate.AtEnd, Parent = card }), { TextColor3 = "Text" })
            Bind(Text({ Position = UDim2.fromOffset(12, 32), Size = UDim2.new(1, -90, 0, 14), Text = it.Sub or "", TextSize = 11, FontFace = S.Mono, Parent = card }), { TextColor3 = "Sub" })
        end
        local btn = New("TextButton", {
            Name = "Go",
            AnchorPoint = tech and Vector2.new(1, 0.5) or Vector2.new(1, 1),
            Position = tech and UDim2.new(1, -12, 0.5, 0) or UDim2.new(1, -14, 1, -14),
            Size = UDim2.fromOffset(52, tech and 28 or 32),
            AutoButtonColor = false,
            Text = "",
            Parent = card,
        }, { Corner(tech and 7 or "full") })
        c.Grad = AccentGradient(btn, 0)
        c.Edge = Stroke(WHITE, 1, 1, btn)
        c.BtnText = Text({ Size = UDim2.fromScale(1, 1), Text = "Go", TextSize = tech and 11 or 14, FontFace = tech and S.Mono or S.Title, TextXAlignment = Enum.TextXAlignment.Center, Parent = btn })
        c.Btn = btn
        UI.Press(btn)
        W:_on(btn.MouseButton1Click, function()
            if api.Current == i then
                return
            end
            api:Set(i)
            if o.Callback then
                task.spawn(o.Callback, it, i)
            end
        end)
        cards[i] = c
    end
    function api:Set(i)
        if type(i) == "string" then
            for k, it in ipairs(items) do
                if it.Name == i then
                    i = k
                end
            end
        end
        self.Current = tonumber(i) or self.Current
        paint()
    end
    Hook(function()
        paint()
    end)
    return api
end

---------------------------------------------------------------------
-- Discord card: server name, a line about it, the invite and a Join button.
-- Join copies the invite and asks the Discord app (if it's open) to show it.
-- Tab:Discord({ Invite = "https://discord.gg/xxxx", Name = "Slime Hub", Text = "Updates, keys and giveaways" })
---------------------------------------------------------------------
function Tab:Discord(o)
    o = o or {}
    local S, W = Theme.Style, self.Window
    local tech = S.Tech
    local BLURPLE = RGB(88, 101, 242)
    local invite = tostring(o.Invite or "")
    local code = string.match(invite, "discord%.gg/([%w%-]+)") or string.match(invite, "invite/([%w%-]+)") or invite
    local card = UI.Card(self:_host(), { Name = "Discord", Height = 86, LayoutOrder = self:_next(), Clip = true })
    local glow = New("Frame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = BLURPLE,
        BorderSizePixel = 0,
        Parent = card,
    }, { Corner(S.R.Card), New("UIGradient", { Transparency = NumberSequence.new(0.82, 1) }) })
    local _ = glow
    local tile = New("Frame", {
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 18, 0.5, 0),
        Size = UDim2.fromOffset(46, 46),
        BackgroundColor3 = BLURPLE,
        Parent = card,
    }, { Corner(tech and 11 or 14) })
    Icon("message-circle", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(22, 22),
        ImageColor3 = WHITE,
        Parent = tile,
    })
    Bind(Text({
        Position = UDim2.fromOffset(78, 17),
        Size = UDim2.new(1, -230, 0, 20),
        Text = o.Name or (W.Title .. " Discord"),
        TextSize = tech and 15 or 17,
        FontFace = tech and F(W_SEMI) or S.Title,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = card,
    }), { TextColor3 = "Text" })
    Bind(Text({
        Position = UDim2.fromOffset(78, 38),
        Size = UDim2.new(1, -230, 0, 16),
        Text = o.Text or "Updates, keys and help from the community",
        TextSize = 12,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = card,
    }), { TextColor3 = "Sub" })
    Text({
        Position = UDim2.fromOffset(78, 56),
        Size = UDim2.new(1, -230, 0, 14),
        Text = "discord.gg/" .. code,
        TextSize = 11,
        FontFace = S.Mono,
        TextColor3 = RGB(184, 191, 255),
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = card,
    })
    local btn = New("TextButton", {
        Name = "Join",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -18, 0.5, 0),
        Size = UDim2.fromOffset(tech and 124 or 132, tech and 34 or 38),
        BackgroundColor3 = BLURPLE,
        AutoButtonColor = false,
        Text = "",
        Parent = card,
    }, { Corner(tech and S.R.Button or "full") })
    Text({
        Size = UDim2.fromScale(1, 1),
        Text = tech and "JOIN DISCORD" or "Join Discord",
        TextSize = tech and 11 or 15,
        FontFace = tech and Font.new(FONT_MONO, W_SEMI) or S.Title,
        TextColor3 = WHITE,
        TextXAlignment = Enum.TextXAlignment.Center,
        Parent = btn,
    })
    UI.Press(btn)
    UI.Hover(btn, btn, 0, 0.12)
    local api = { Invite = invite }
    function api:Join()
        local copied = type(setclipboard) == "function" and pcall(setclipboard, "https://discord.gg/" .. code)
        -- ask a running Discord app to open the invite (does nothing if Discord is closed)
        task.spawn(function()
            local req = (syn and syn.request) or (http and http.request) or http_request or request
            if type(req) == "function" then
                pcall(req, {
                    Url = "http://127.0.0.1:6463/rpc?v=1",
                    Method = "POST",
                    Headers = { ["Content-Type"] = "application/json", Origin = "https://discord.com" },
                    Body = HttpService:JSONEncode({ cmd = "INVITE_BROWSER", nonce = HttpService:GenerateGUID(false), args = { code = code } }),
                })
            end
        end)
        W:Notify({
            Title = copied and "Discord invite copied" or "Join our Discord",
            Content = copied and "Paste it in your browser to join" or ("discord.gg/" .. code),
            Icon = "message-circle",
            Ok = true,
        })
        if o.Callback then
            task.spawn(o.Callback)
        end
    end
    W:_on(btn.MouseButton1Click, function()
        api:Join()
    end)
    table.insert(W._cmds, { Title = "Join Discord", Group = self.Name, Rank = 2, Right = function()
        return "Join"
    end, Run = function()
        api:Join()
    end })
    return api
end
