---------------------------------------------------------------------
-- Extras: Tech text scramble, the backdrop, the command palette, "Hi there!"
---------------------------------------------------------------------

-- Tech: letters resolve from random glyphs into the real text
function UI.Scramble(label, text, duration)
    local glyphs = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789/<>#_"
    local token = {}
    UI._scramble = UI._scramble or setmetatable({}, { __mode = "k" })
    UI._scramble[label] = token
    task.spawn(function()
        local start = os.clock()
        while UI._scramble[label] == token do
            local p = math.clamp((os.clock() - start) / (duration or 0.4), 0, 1)
            local shown = math.floor(#text * p)
            local out = string.sub(text, 1, shown)
            for i = shown + 1, #text do
                local ch = string.sub(text, i, i)
                if ch == " " then
                    out ..= " "
                else
                    local r = math.random(1, #glyphs)
                    out ..= string.sub(glyphs, r, r)
                end
            end
            label.Text = out
            if p >= 1 then
                break
            end
            task.wait(0.03)
        end
        if UI._scramble[label] == token then
            label.Text = text
        end
    end)
end

-- "Hi there!" speech bubble next to the sidebar mascot (Slime)
function UI.Hi(parent, position, text)
    local S = Theme.Style
    local b = New("Frame", {
        Name = "Hi",
        Position = position,
        Size = UDim2.fromOffset(0, 24),
        AutomaticSize = Enum.AutomaticSize.X,
        BackgroundColor3 = WHITE,
        BorderSizePixel = 0,
        ZIndex = 9,
        Parent = parent,
    }, { Corner(12), Pad(0, 10, 0, 10) })
    AccentGradient(b, 0)
    local l = Bind(Text({
        Size = UDim2.new(0, 0, 1, 0),
        AutomaticSize = Enum.AutomaticSize.X,
        Text = text or "Hi there!",
        TextSize = 13,
        FontFace = S.Title,
        ZIndex = 10,
        Parent = b,
    }), { TextColor3 = "Ink" })
    local sc = New("UIScale", { Scale = 0.4, Parent = b })
    Tween(sc, 0.45, { Scale = 1 }, Enum.EasingStyle.Back)
    task.delay(2.4, function()
        Tween(sc, 0.3, { Scale = 0.8 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        Tween(b, 0.3, { BackgroundTransparency = 1 })
        Tween(l, 0.3, { TextTransparency = 1 })
        task.delay(0.35, function()
            b:Destroy()
        end)
    end)
    return b
end

---------------------------------------------------------------------
-- Backdrop behind the window: Slime = drifting blobs + rising bubbles,
-- Tech = a moving perspective floor. It lives in the window holder, so it moves and hides with it.
---------------------------------------------------------------------
function UI.Backdrop(W)
    local S = W.S
    local bd = New("CanvasGroup", {
        Name = "Backdrop",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.new(1, 320, 1, 210),
        BackgroundTransparency = 1,
        GroupTransparency = 1,
        ZIndex = 0,
        Parent = W.Holder,
    })
    -- the moving floor / blobs and bubbles spilled outside the window in game: nothing is drawn now
    if true then
        return bd
    end
    if S.Tech then
        -- floor: horizontal lines that get closer towards the horizon and scroll towards you,
        -- plus lines that fan out from the vanishing point; faded towards the top
        local floor = New("Frame", {
            Name = "Floor",
            AnchorPoint = Vector2.new(0, 1),
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.new(1, 0, 0, 360),
            BackgroundTransparency = 1,
            ClipsDescendants = true,
            Parent = bd,
        })
        New("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NSK(0, 1), NSK(0.1, 1), NSK(0.8, 0), NSK(1, 0) }), Parent = bd })
        local rows = {}
        for i = 1, 14 do
            rows[i] = New("Frame", { Size = UDim2.new(1, 0, 0, 1), BorderSizePixel = 0, Parent = floor })
        end
        for i = -10, 10 do
            local f = New("Frame", {
                AnchorPoint = Vector2.new(0.5, 0),
                Position = UDim2.fromScale(0.5, 0),
                Size = UDim2.new(0, 1, 0, 760),
                Rotation = -i * 7,
                BorderSizePixel = 0,
                Parent = floor,
            })
            Bind(f, { BackgroundColor3 = "A" })
            f.BackgroundTransparency = 0.9
        end
        Hook(function(T)
            for _, r in ipairs(rows) do
                r.BackgroundColor3 = T.A
            end
        end)
        task.spawn(function()
            local phase = 0
            while bd.Parent do
                phase = (phase + 0.012) % 1
                for i, r in ipairs(rows) do
                    local z = (i - 1 + phase) / #rows -- 0 = horizon, 1 = near
                    local y = 360 * (z * z)
                    r.Position = UDim2.fromOffset(0, y)
                    r.BackgroundTransparency = 0.95 - 0.06 * z
                end
                task.wait(1 / 30)
            end
        end)
    else
        local b1 = New("Frame", { Name = "Blob", Position = UDim2.new(0, -120, 0, 400), Size = UDim2.fromOffset(460, 420), BorderSizePixel = 0, Parent = bd }, { Corner(0.48, true) })
        local b2 = New("Frame", { Name = "Blob", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 140, 0, -120), Size = UDim2.fromOffset(420, 400), BorderSizePixel = 0, Parent = bd }, { Corner(0.48, true) })
        Bind(b1, { BackgroundColor3 = "A" })
        Bind(b2, { BackgroundColor3 = "B" })
        b1.BackgroundTransparency, b2.BackgroundTransparency = 0.94, 0.95
        Loop(b1, 9, { Position = UDim2.new(0, -90, 0, 380), Size = UDim2.fromOffset(430, 450) })
        Loop(b2, 11, { Position = UDim2.new(1, 110, 0, -96), Size = UDim2.fromOffset(450, 380) })
        local spots = { { 60, 14, 0 }, { 180, 8, 4 }, { 300, 20, 7 }, { 420, 10, 2 }, { 560, 16, 9 }, { 700, 9, 5 }, { 820, 22, 1 }, { 940, 12, 6 }, { 1060, 18, 3 }, { 1180, 10, 8 } }
        for i, s in ipairs(spots) do
            local b = New("Frame", {
                Name = "Bubble",
                AnchorPoint = Vector2.new(0.5, 0),
                Position = UDim2.new(s[1] / 1280, 0, 1, 30),
                Size = UDim2.fromOffset(s[2], s[2]),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                Parent = bd,
            }, { Corner("full") })
            local st = Stroke(WHITE, 1, 1.5, b)
            Hook(function(T)
                b.BackgroundColor3 = T.A
                st.Color = T.A
            end)
            local dur = 11 + (i % 4) * 2
            task.spawn(function()
                task.wait(s[3])
                while b.Parent do
                    b.Position = UDim2.new(s[1] / 1280, 0, 1, 30)
                    Tween(b, dur, { Position = UDim2.new(s[1] / 1280, -8, 0.22, 0) }, Enum.EasingStyle.Linear)
                    Tween(b, dur * 0.12, { BackgroundTransparency = 0.88 })
                    Tween(st, dur * 0.12, { Transparency = 0.68 })
                    task.wait(dur * 0.65)
                    Tween(b, dur * 0.35, { BackgroundTransparency = 1 })
                    Tween(st, dur * 0.35, { Transparency = 1 })
                    task.wait(dur * 0.35 + 0.05)
                end
            end)
        end
    end
    return bd
end

function Window:SetBackdrop(on)
    self.BackdropOn = on and true or false
    if self.Backdrop then
        Tween(self.Backdrop, 0.4, { GroupTransparency = (self.BackdropOn and self.Visible) and 0 or 1 })
    end
    self:_saveLook()
end

---------------------------------------------------------------------
-- Command palette (Search / Ctrl+K): find toggles, buttons and tabs and run them
---------------------------------------------------------------------
function UI.CommandPalette(W)
    local S = W.S
    local tech = S.Tech
    local pal = { Open = false, Sel = 1, Items = {}, Rows = {} }
    local overlay = New("TextButton", {
        Name = "Search",
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = RGB(19, 21, 27),
        BackgroundTransparency = 1,
        AutoButtonColor = false,
        Text = "",
        Visible = false,
        ZIndex = 40,
        Parent = W.Main,
    })
    local panel = New("Frame", {
        Name = "Panel",
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 0, 34),
        Size = UDim2.fromOffset(480, 66),
        BackgroundColor3 = tech and RGB(24, 27, 34) or RGB(28, 32, 40),
        ClipsDescendants = true,
        ZIndex = 41,
        Parent = overlay,
    }, { Corner(tech and 12 or 22) })
    Stroke(RGB(48, 54, 66), 0, 1, panel)
    local psc = New("UIScale", { Parent = panel })
    Icon("search", {
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 16, 0, 27),
        Size = UDim2.fromOffset(18, 18),
        ImageColor3 = RGB(125, 132, 145),
        ZIndex = 42,
        Parent = panel,
    })
    local box = New("TextBox", {
        Name = "Query",
        Position = UDim2.fromOffset(46, 0),
        Size = UDim2.new(1, -110, 0, 54),
        BackgroundTransparency = 1,
        Text = "",
        PlaceholderText = "Search features, tabs, places",
        TextSize = 15,
        FontFace = F(W_REG),
        TextXAlignment = Enum.TextXAlignment.Left,
        ClearTextOnFocus = false,
        ZIndex = 42,
        Parent = panel,
    })
    Bind(box, { TextColor3 = "Text", PlaceholderColor3 = "Sub" })
    local esc = New("Frame", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -14, 0, 27),
        Size = UDim2.fromOffset(34, 20),
        BackgroundColor3 = RGB(38, 43, 53),
        ZIndex = 42,
        Parent = panel,
    }, { Corner(tech and 5 or 10) })
    Text({ Size = UDim2.fromScale(1, 1), Text = "Esc", TextSize = 11, FontFace = tech and S.Mono or F(W_MED), TextColor3 = RGB(154, 161, 172), TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 43, Parent = esc })
    New("Frame", { Position = UDim2.fromOffset(0, 54), Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = RGB(40, 45, 55), BorderSizePixel = 0, ZIndex = 42, Parent = panel })
    local list = New("Frame", {
        Name = "Results",
        Position = UDim2.fromOffset(6, 60),
        Size = UDim2.new(1, -12, 0, 0),
        BackgroundTransparency = 1,
        ZIndex = 42,
        Parent = panel,
    }, { List(2) })
    local empty = Text({
        Position = UDim2.fromOffset(18, 60),
        Size = UDim2.new(1, -36, 0, 44),
        Text = "Nothing matches that.",
        TextSize = 13,
        TextColor3 = RGB(125, 132, 145),
        Visible = false,
        ZIndex = 42,
        Parent = panel,
    })

    local function paintSel()
        for i, r in ipairs(pal.Rows) do
            r.BackgroundTransparency = i == pal.Sel and 0 or 1
        end
    end
    local function build()
        for _, r in ipairs(pal.Rows) do
            r:Destroy()
        end
        table.clear(pal.Rows)
        local q = string.lower(Trim(box.Text))
        local sorted = table.clone(W._cmds)
        for i, c in ipairs(sorted) do
            c._i = c._i or i
        end
        table.sort(sorted, function(a, b)
            if (a.Rank or 9) ~= (b.Rank or 9) then
                return (a.Rank or 9) < (b.Rank or 9)
            end
            return a._i < b._i
        end)
        local out = {}
        for _, c in ipairs(sorted) do
            if q == "" or string.find(string.lower(c.Title), q, 1, true) then
                table.insert(out, c)
            end
            if (q == "" and #out >= 6) or #out >= 7 then
                break
            end
        end
        pal.Items = out
        pal.Sel = math.clamp(pal.Sel, 1, math.max(1, #out))
        local T = Theme.T
        for i, c in ipairs(out) do
            local r = New("TextButton", {
                Name = "Result",
                Size = UDim2.new(1, 0, 0, 42),
                BackgroundColor3 = tech and RGB(32, 36, 44) or RGB(36, 41, 51),
                BackgroundTransparency = 1,
                AutoButtonColor = false,
                Text = "",
                LayoutOrder = i,
                ZIndex = 43,
                Parent = list,
            }, { Corner(tech and 8 or 14) })
            Text({ Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -170, 1, 0), Text = c.Title, TextSize = 14, TextColor3 = T.Text, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 44, Parent = r })
            Text({
                AnchorPoint = Vector2.new(1, 0),
                Position = UDim2.new(1, -54, 0, 0),
                Size = UDim2.fromOffset(110, 42),
                Text = c.Group or "",
                TextSize = 12,
                FontFace = tech and S.Mono or F(W_REG),
                TextColor3 = T.Sub,
                TextXAlignment = Enum.TextXAlignment.Right,
                ZIndex = 44,
                Parent = r,
            })
            Text({
                AnchorPoint = Vector2.new(1, 0),
                Position = UDim2.new(1, -12, 0, 0),
                Size = UDim2.fromOffset(36, 42),
                Text = c.Right and c.Right() or "",
                TextSize = 12,
                FontFace = F(W_SEMI),
                TextColor3 = (c.Hot and c.Hot()) and T.AText or T.Sub,
                TextXAlignment = Enum.TextXAlignment.Right,
                ZIndex = 44,
                Parent = r,
            })
            r.MouseEnter:Connect(function()
                pal.Sel = i
                paintSel()
            end)
            r.MouseButton1Click:Connect(function()
                pal:Run(c)
            end)
            pal.Rows[i] = r
        end
        empty.Visible = #out == 0
        Tween(panel, 0.25, { Size = UDim2.fromOffset(480, 60 + (#out == 0 and 48 or #out * 44) + 6) })
        paintSel()
    end
    function pal:Run(c)
        self:Close()
        task.spawn(function()
            pcall(c.Run)
        end)
    end
    function pal:Show()
        if self.Open then
            return
        end
        if not W.Visible then
            W:SetVisible(true)
        end
        self.Open = true
        box.Text = ""
        self.Sel = 1
        overlay.Visible = true
        overlay.BackgroundTransparency = 1
        Tween(overlay, 0.25, { BackgroundTransparency = 0.28 })
        psc.Scale = 0.92
        Tween(psc, 0.4, { Scale = 1 }, Enum.EasingStyle.Back)
        build()
        task.defer(function()
            box:CaptureFocus()
        end)
    end
    function pal:Close()
        if not self.Open then
            return
        end
        self.Open = false
        box:ReleaseFocus()
        Tween(overlay, 0.2, { BackgroundTransparency = 1 })
        Tween(psc, 0.2, { Scale = 0.95 })
        task.delay(0.2, function()
            if not self.Open then
                overlay.Visible = false
            end
        end)
    end
    overlay.MouseButton1Click:Connect(function()
        pal:Close()
    end)
    box:GetPropertyChangedSignal("Text"):Connect(function()
        if pal.Open then
            pal.Sel = 1
            build()
        end
    end)
    box.FocusLost:Connect(function(enter)
        if enter and pal.Open and pal.Items[pal.Sel] then
            pal:Run(pal.Items[pal.Sel])
        end
    end)
    W:_on(UserInputService.InputBegan, function(input)
        if input.UserInputType ~= Enum.UserInputType.Keyboard then
            return
        end
        local k = input.KeyCode
        if pal.Open then
            if k == Enum.KeyCode.Escape then
                pal:Close()
            elseif k == Enum.KeyCode.Down then
                pal.Sel = math.min(pal.Sel + 1, #pal.Items)
                paintSel()
            elseif k == Enum.KeyCode.Up then
                pal.Sel = math.max(pal.Sel - 1, 1)
                paintSel()
            end
        elseif k == Enum.KeyCode.K and (UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)) then
            pal:Show()
        end
    end)
    pal.Box = box
    return pal
end

function Window:OpenSearch()
    if self.Cmd then
        self.Cmd:Show()
    end
end
