---------------------------------------------------------------------
-- Tabs, sections and elements (sizes and colours follow the Slime / Tech mockups)
---------------------------------------------------------------------
local ElementNames = { "Toggle", "Slider", "Button", "Dropdown", "Segmented", "Keybind", "Input", "Label", "Paragraph", "KeyStatus" }

function Window:Tab(a, b, c)
    local o = type(a) == "table" and a or { Name = a, Icon = b, Description = c }
    local S = self.S
    self._tabN = (self._tabN or 0) + 1
    local t = setmetatable({
        Window = self,
        Name = o.Name or ("Tab " .. self._tabN),
        Icon = o.Icon,
        Description = o.Description or "",
        Order = o.Order or o._order or self._tabN,
        IsSettings = o._settings == true,
        Index = self._tabN,
        Sections = {},
        Elements = {},
    }, Tab)

    local btn = New("TextButton", {
        Name = "Tab",
        Size = UDim2.new(1, 0, 0, S.TabH),
        BackgroundColor3 = WHITE,
        BackgroundTransparency = 1,
        AutoButtonColor = false,
        Text = "",
        ZIndex = 2,
        Parent = self.TabList,
    }, { Corner(S.R.Tab) })
    local iconBox = New("Frame", {
        Name = "Icon",
        AnchorPoint = Vector2.new(0, 0.5),
        Size = UDim2.fromOffset(S.Tech and 17 or 19, S.Tech and 17 or 19),
        BackgroundTransparency = 1,
        ZIndex = 3,
        Parent = btn,
    })
    t.IconScale = New("UIScale", { Parent = iconBox })
    local img = GetIcon(o.Icon)
    if img then
        t.Glyph = New("ImageLabel", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            Image = img,
            ScaleType = Enum.ScaleType.Fit,
            ZIndex = 3,
            Parent = iconBox,
        })
    else
        t.Glyph = Text({
            Size = UDim2.fromScale(1, 1),
            Text = string.upper(string.sub(t.Name, 1, 1)),
            TextSize = 15,
            FontFace = F(W_BOLD),
            TextXAlignment = Enum.TextXAlignment.Center,
            ZIndex = 3,
            Parent = iconBox,
        })
    end
    t.NameLabel = Text({
        Name = "Name",
        Size = UDim2.new(1, -(S.Tech and 74 or 56), 1, 0),
        Text = t.Name,
        TextSize = S.Tech and 14 or 16,
        FontFace = S.Tech and F(W_MED) or S.Title,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 3,
        Parent = btn,
    })
    if S.Tech then
        t.IndexLabel = Text({
            Name = "Index",
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -10, 0.5, 0),
            Size = UDim2.fromOffset(26, 14),
            Text = string.format("%02d", t.IsSettings and #self.Tabs + 1 or t.Index),
            TextSize = 11,
            FontFace = S.Mono,
            TextXAlignment = Enum.TextXAlignment.Right,
            ZIndex = 3,
            Parent = btn,
        })
    end
    t.TabButton, t.IconBox = btn, iconBox

    t.Page = New("ScrollingFrame", {
        Name = "Page",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 0,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollingDirection = Enum.ScrollingDirection.Y,
        Visible = false,
        Parent = self.Pages,
    }, { List(12), Pad(6, 6, 20, 6) })

    self:_on(btn.MouseEnter, function()
        if self.Current ~= t then
            Tween(btn, 0.15, { BackgroundTransparency = 0.955 })
        end
        Tween(t.IconScale, 0.3, { Scale = 1.1 }, Enum.EasingStyle.Back)
    end)
    self:_on(btn.MouseLeave, function()
        Tween(btn, 0.2, { BackgroundTransparency = 1 })
        Tween(t.IconScale, 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
    end)
    self:_on(btn.MouseButton1Click, function()
        btn.BackgroundTransparency = 1
        self:SelectTab(t)
    end)

    table.insert(self.Tabs, t)
    if not t.IsSettings then
        table.insert(self._cmds, {
            Title = "Open " .. t.Name,
            Group = "Tab",
            Rank = 3,
            Run = function()
                if not self.Visible then
                    self:SetVisible(true)
                end
                self:SelectTab(t)
            end,
        })
    end
    t:_layoutButton()
    Hook(function()
        t:_paint()
    end)
    self:_relayoutTabs()
    if not self.Current and not t.IsSettings then
        self:SelectTab(t)
    end
    return t
end
Window.AddTab = Window.Tab

function Tab:_layoutButton()
    local S, compact = self.Window.S, self.Window.Compact
    if compact then
        self.IconBox.AnchorPoint = Vector2.new(0.5, 0.5)
        self.IconBox.Position = UDim2.fromScale(0.5, 0.5)
    else
        self.IconBox.AnchorPoint = Vector2.new(0, 0.5)
        self.IconBox.Position = UDim2.new(0, S.Tech and 10 or 14, 0.5, 0)
    end
    self.NameLabel.Position = UDim2.fromOffset(S.Tech and 38 or 45, 0)
    self.NameLabel.Visible = not compact
    if self.IndexLabel then
        self.IndexLabel.Visible = not compact
    end
end

function Tab:_paint()
    local W, T = self.Window, Theme.T
    local on = W.Current == self
    local tech = W.S.Tech
    local nameC, iconC
    if tech then
        nameC = on and T.Text or T.KnobOff
        iconC = on and T.AText or T.KnobOff
    else
        nameC = on and T.Ink or T.Label
        iconC = nameC
    end
    Tween(self.NameLabel, 0.25, { TextColor3 = nameC })
    self.NameLabel.FontFace = tech and F(W_MED) or W.S.Title
    if self.Glyph:IsA("ImageLabel") then
        Tween(self.Glyph, 0.25, { ImageColor3 = iconC })
    else
        self.Glyph.TextColor3 = iconC
    end
    if self.IndexLabel then
        self.IndexLabel.TextColor3 = on and T.AText or RGB(61, 66, 75)
    end
end

function Tab:Select()
    self.Window:SelectTab(self)
end

function Tab:_next()
    self._n = (self._n or 0) + 1
    return self._n
end

-- Things added to a tab go into its page, or into a column (see Tab:Columns)
function Tab:_host()
    return self._column or self.Page
end

function Tab:Section(name)
    local S = Theme.Style
    local sec = setmetatable({ Tab = self, Window = self.Window, Rows = {}, Name = name }, Section)
    local holder = New("Frame", {
        Name = "Section",
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        LayoutOrder = self:_next(),
        Parent = self:_host(),
    }, { List(8) })
    if name and name ~= "" then
        Bind(Text({
            Name = "Title",
            Size = UDim2.new(1, 0, 0, S.Tech and 14 or 18),
            Text = S.Tech and string.upper(name) or name,
            TextSize = S.Tech and 11 or 15,
            FontFace = S.Tech and S.Mono or S.Title,
            LayoutOrder = 0,
            Parent = holder,
        }, { Pad(0, 0, 0, S.Tech and 4 or 6) }), { TextColor3 = S.Tech and "Faint" or "Label" })
    end
    local card = UI.Card(holder, { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 1 })
    List(0).Parent = card
    if not S.Tech then
        Pad(6, 4, 6, 4).Parent = card
    end
    sec.Holder, sec.Card = holder, card
    table.insert(self.Sections, sec)
    self._section = sec
    return sec
end
Tab.AddSection = Tab.Section

function Tab:_current()
    if not self._section then
        self:Section(nil)
    end
    return self._section
end

for _, n in ipairs(ElementNames) do
    Tab[n] = function(self, ...)
        local s = self:_current()
        return s[n](s, ...)
    end
    Tab["Add" .. n] = Tab[n]
end
Tab.Textbox = Tab.Input
Tab.AddTextbox = Tab.Input

---------------------------------------------------------------------
-- Rows
---------------------------------------------------------------------
-- o = { Name, Description, Height, Right (px kept free on the right), Top, Kind, SearchName, Auto }
local function Row(sec, o)
    local S = Theme.Style
    local px = S.Tech and 16 or 14
    local desc = o.Description
    local h = o.Height or (desc and 60 or 48)
    local row = New("Frame", {
        Name = o.Kind or "Row",
        Size = UDim2.new(1, 0, 0, o.Auto and 0 or h),
        AutomaticSize = o.Auto and Enum.AutomaticSize.Y or Enum.AutomaticSize.None,
        BackgroundTransparency = 1,
        LayoutOrder = #sec.Rows + 1,
        Parent = sec.Card,
    })
    local sep = New("Frame", {
        Name = "Sep",
        Size = UDim2.new(1, 0, 0, 1),
        BorderSizePixel = 0,
        Visible = #sec.Rows > 0,
        Parent = row,
    })
    Bind(sep, { BackgroundColor3 = "RowLine" })
    local nameL, descL
    if o.Name then
        local top = o.Top or (desc and 11 or 0)
        nameL = Bind(Text({
            Name = "Name",
            Position = UDim2.fromOffset(px, top),
            Size = UDim2.new(1, -px - (o.Right or 120), 0, (desc or o.Top) and 18 or h),
            Text = o.Name,
            TextSize = 14,
            FontFace = F(S.Tech and W_MED or W_SEMI),
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = row,
        }), { TextColor3 = "Text" })
        if desc then
            descL = Bind(Text({
                Name = "Desc",
                Position = UDim2.fromOffset(px, top + 20),
                Size = UDim2.new(1, -px - (o.Right or 120), 0, 16),
                Text = desc,
                TextSize = 12,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Parent = row,
            }), { TextColor3 = "Sub" })
        end
    end
    local entry = { Row = row, Sep = sep, Name = string.lower(o.SearchName or o.Name or "") }
    table.insert(sec.Rows, entry)
    table.insert(sec.Tab.Elements, entry)
    return row, nameL, descL, px
end

local function Flag(o, api, value)
    if o.Flag then
        SlimeUI.Flags[o.Flag] = value
        SlimeUI.Options[o.Flag] = api
    end
end

local function SetFlag(o, value)
    if o.Flag then
        SlimeUI.Flags[o.Flag] = value
    end
end

---------------------------------------------------------------------
-- Toggle: Slime 48x28 pill with a 20 px knob, Tech 40x22 with a square knob
---------------------------------------------------------------------
function Section:Toggle(a, b, c)
    local o = type(a) == "table" and a or { Name = a, Default = b, Callback = c }
    local S, W, sec = Theme.Style, self.Window, self
    local stateLine = S.Tech and not o.Description
    local row, _, descL, px = Row(self, {
        Name = o.Name,
        Description = o.Description or (stateLine and "OFF" or nil),
        Right = 84,
        Kind = "Toggle",
    })
    if stateLine then
        descL.FontFace = S.Mono
        descL.TextSize = 11
    end
    local SW, SH, KS, KI = 48, 28, 20, 4
    if S.Tech then
        SW, SH, KS, KI = 40, 22, 16, 3
    end
    local hit = New("TextButton", { Name = "Hit", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", Parent = row })
    local track = New("TextButton", {
        Name = "Switch",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -px, 0.5, 0),
        Size = UDim2.fromOffset(SW, SH),
        AutoButtonColor = false,
        Text = "",
        ZIndex = 2,
        Parent = row,
    }, { Corner(S.Tech and 7 or "full") })
    local grad = New("UIGradient", { Enabled = false, Parent = track })
    local edge = Stroke(WHITE, 1, 1, track)
    local state = o.Default == true
    local knob = New("Frame", {
        Name = "Knob",
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, state and (SW - KS - KI) or KI, 0.5, 0),
        Size = UDim2.fromOffset(KS, KS),
        BorderSizePixel = 0,
        ZIndex = 3,
        Parent = track,
    }, { Corner(S.Tech and 5 or "full") })

    local api = { Type = "Toggle", Value = state }
    local function paint(animated)
        local T = Theme.T
        grad.Color = ColorSequence.new(T.A, T.B)
        grad.Enabled = state
        local props = { BackgroundColor3 = state and WHITE or T.Off }
        local kc = state and T.Ink or T.KnobOff
        if animated then
            Tween(track, 0.35, props)
            Tween(knob, 0.3, { BackgroundColor3 = kc })
        else
            track.BackgroundColor3 = props.BackgroundColor3
            knob.BackgroundColor3 = kc
        end
        edge.Color = T.OffLine
        edge.Transparency = (S.Tech and not state) and 0 or 1
        if stateLine then
            descL.Text = state and "RUNNING" or "OFF"
            descL.TextColor3 = state and T.AText or T.Faint
        end
    end
    Hook(function(_, animated)
        paint(animated)
    end)
    local function drops()
        local cx = SW - KI - KS / 2
        for _, d in ipairs({ { -14, -16 }, { 2, -22 }, { 16, -14 } }) do
            local p = New("Frame", {
                Name = "Drop",
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.new(0, cx, 0.5, 0),
                Size = UDim2.fromOffset(8, 8),
                BackgroundColor3 = Theme.T.A,
                BorderSizePixel = 0,
                ZIndex = 4,
                Parent = track,
            }, { Corner("full") })
            Tween(p, 0.55, { Position = UDim2.new(0, cx + d[1], 0.5, d[2]), Size = UDim2.fromOffset(3, 3), BackgroundTransparency = 1 }, Enum.EasingStyle.Quad)
            task.delay(0.6, function()
                p:Destroy()
            end)
        end
    end
    function api:Set(v, silent)
        local was = state
        state = v and true or false
        api.Value = state
        SetFlag(o, state)
        paint(true)
        Tween(knob, S.Tech and 0.42 or 0.5, { Position = UDim2.new(0, state and (SW - KS - KI) or KI, 0.5, 0) }, Enum.EasingStyle.Back)
        if not S.Tech and state ~= was then
            -- slime knob squashes as it lands
            knob.Size = UDim2.fromOffset(KS + 8, KS - 6)
            Tween(knob, 0.6, { Size = UDim2.fromOffset(KS, KS) }, Enum.EasingStyle.Elastic)
            if state then
                drops()
            end
        end
        if not silent and o.Callback then
            task.spawn(o.Callback, state)
        end
    end
    local function flip()
        api:Set(not state)
        W:_feature(sec.Tab, o, state)
    end
    W:_on(track.MouseButton1Click, flip)
    W:_on(hit.MouseButton1Click, flip)
    paint(false)
    Flag(o, api, state)
    table.insert(W._toggles, { Api = api, Tab = self.Tab })
    if not self.Tab.IsSettings then
        table.insert(W._cmds, {
            Title = o.Name or "Toggle",
            Group = "Toggle",
            Rank = 1,
            Right = function()
                return api.Value and "On" or "Off"
            end,
            Hot = function()
                return api.Value
            end,
            Run = flip,
        })
    end
    return api
end

---------------------------------------------------------------------
-- Slider: name + value on top, the track underneath
---------------------------------------------------------------------
function Section:Slider(a, b, c, d, e)
    local o = type(a) == "table" and a or { Name = a, Min = b, Max = c, Default = d, Callback = e }
    local S, W = Theme.Style, self.Window
    local min, max = tonumber(o.Min) or 0, tonumber(o.Max) or 100
    if max < min then
        min, max = max, min
    end
    local inc = tonumber(o.Increment) or 1
    if inc <= 0 then
        inc = 1
    end
    local decimals = 0
    local dot = string.find(tostring(inc), ".", 1, true)
    if dot then
        decimals = #tostring(inc) - dot
    end
    local value = math.clamp(tonumber(o.Default) or min, min, max)
    local suffix = Trim(o.Suffix or "")
    local trackH = S.Tech and 4 or 10
    local h = (o.Description and 18 or 0) + (S.Tech and 68 or 78)
    local row, _, _, px = Row(self, { Name = o.Name, Description = o.Description, Height = h, Top = 15, Right = 130, Kind = "Slider" })

    -- value: Slime "180 studs/s" in Fredoka, Tech a mono pill
    local valueHolder = New("Frame", {
        Name = "Value",
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -px, 0, S.Tech and 13 or 12),
        Size = UDim2.fromOffset(0, S.Tech and 22 or 24),
        AutomaticSize = Enum.AutomaticSize.X,
        Parent = row,
    }, { List(4, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center) })
    local box = New("TextBox", {
        Name = "Box",
        Size = UDim2.fromOffset(0, S.Tech and 22 or 24),
        AutomaticSize = Enum.AutomaticSize.X,
        BackgroundTransparency = 1,
        Text = "",
        TextSize = S.Tech and 13 or 18,
        FontFace = S.Tech and S.Mono or S.Title,
        ClearTextOnFocus = false,
        LayoutOrder = 1,
        Parent = valueHolder,
    })
    local unit
    if S.Tech then
        valueHolder.BackgroundTransparency = 0.9
        Corner(6).Parent = valueHolder
        Pad(0, 8, 0, 8).Parent = valueHolder
        Bind(valueHolder, { BackgroundColor3 = "A" })
        Bind(box, { TextColor3 = "AText" })
    else
        valueHolder.BackgroundTransparency = 1
        Bind(box, { TextColor3 = "Text" })
        if suffix ~= "" then
            unit = Bind(Text({
                Name = "Unit",
                Size = UDim2.fromOffset(0, 24),
                AutomaticSize = Enum.AutomaticSize.X,
                Text = suffix,
                TextSize = 12,
                LayoutOrder = 2,
                Parent = valueHolder,
            }), { TextColor3 = "Sub" })
        end
    end

    local track = New("Frame", {
        Name = "Track",
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.new(0, px, 1, S.Tech and -15 or -16),
        Size = UDim2.new(1, -px * 2, 0, trackH),
        BorderSizePixel = 0,
        Parent = row,
    }, { Corner(S.Tech and 2 or 5) })
    Bind(track, { BackgroundColor3 = "Track" })
    local fill = New("Frame", {
        Name = "Fill",
        Size = UDim2.fromScale(0, 1),
        BackgroundColor3 = WHITE,
        BorderSizePixel = 0,
        Parent = track,
    }, { Corner(S.Tech and 2 or 5) })
    AccentGradient(fill, 0)
    local thumb = New("Frame", {
        Name = "Thumb",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0, 0.5),
        Size = S.Tech and UDim2.fromOffset(6, 16) or UDim2.fromOffset(24, 24),
        BorderSizePixel = 0,
        ZIndex = 2,
        Parent = track,
    }, { Corner(S.Tech and 3 or "full") })
    Bind(thumb, { BackgroundColor3 = "Knob" })
    if not S.Tech then
        Bind(New("UIStroke", { Thickness = 4, Parent = thumb }), { Color = "A" })
    end
    local hit = New("TextButton", {
        Name = "Hit",
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, -12, 0.5, 0),
        Size = UDim2.new(1, 24, 0, 30),
        BackgroundTransparency = 1,
        Text = "",
        ZIndex = 3,
        Parent = track,
    })

    local api = { Type = "Slider" }
    local function fmt(v)
        return string.format("%." .. decimals .. "f", v)
    end
    local function render(slow)
        local alpha = (max > min) and (value - min) / (max - min) or 0
        local t = slow and 0.45 or 0.08
        Tween(fill, t, { Size = UDim2.fromScale(alpha, 1) }, slow and Enum.EasingStyle.Back or Enum.EasingStyle.Quint)
        Tween(thumb, t, { Position = UDim2.fromScale(alpha, 0.5) }, slow and Enum.EasingStyle.Back or Enum.EasingStyle.Quint)
        box.Text = S.Tech and (fmt(value) .. (suffix ~= "" and (" " .. suffix) or "")) or fmt(value)
    end
    function api:Set(v, silent, slow)
        v = tonumber(v) or value
        v = math.clamp(math.floor((v - min) / inc + 0.5) * inc + min, min, max)
        v = tonumber(fmt(v))
        local changed = v ~= value
        value = v
        api.Value = v
        SetFlag(o, v)
        render(slow)
        if changed and not silent and o.Callback then
            task.spawn(o.Callback, v)
        end
    end
    local sliding = false
    local function fromX(x)
        local alpha = math.clamp((x - track.AbsolutePosition.X) / math.max(1, track.AbsoluteSize.X), 0, 1)
        api:Set(min + (max - min) * alpha)
    end
    W:_on(hit.InputBegan, function(input)
        if not IsClick(input) then
            return
        end
        sliding = true
        self.Tab.Page.ScrollingEnabled = false
        Tween(thumb, 0.2, { Size = S.Tech and UDim2.fromOffset(8, 20) or UDim2.fromOffset(28, 28) }, Enum.EasingStyle.Back)
        fromX(input.Position.X)
        local cn
        cn = input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                cn:Disconnect()
                sliding = false
                self.Tab.Page.ScrollingEnabled = true
                Tween(thumb, 0.3, { Size = S.Tech and UDim2.fromOffset(6, 16) or UDim2.fromOffset(24, 24) }, Enum.EasingStyle.Back)
            end
        end)
    end)
    W:_on(UserInputService.InputChanged, function(input)
        if sliding and IsMove(input) then
            fromX(input.Position.X)
        end
    end)
    W:_on(box.FocusLost, function()
        local n = tonumber((string.gsub(box.Text, "[^%d%.%-]", "")))
        if n then
            api:Set(n, false, true)
        else
            render(true)
        end
    end)
    api.Value = value
    render(true)
    Flag(o, api, value)
    return api
end

---------------------------------------------------------------------
-- Button: Default = outline, Primary = accent gradient, Danger = red
---------------------------------------------------------------------
function Section:Button(a, b)
    local o = type(a) == "table" and a or { Name = a, Callback = b }
    local S, W = Theme.Style, self.Window
    local kind = o.Style or (o.Primary and "Primary") or (o.Danger and "Danger") or "Default"
    local row, _, _, px = Row(self, { Name = o.Name, Description = o.Description, Right = 150, Kind = "Button" })
    local btn = New("TextButton", {
        Name = "Button",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -px, 0.5, 0),
        Size = UDim2.fromOffset(0, S.Tech and 32 or 34),
        AutomaticSize = Enum.AutomaticSize.X,
        AutoButtonColor = false,
        Text = "",
        ZIndex = 2,
        Parent = row,
    }, { Corner(S.Tech and S.R.Button or "full"), Pad(0, S.Tech and 14 or 16, 0, S.Tech and 14 or 16) })
    local inner = New("Frame", {
        Size = UDim2.fromScale(0, 1),
        AutomaticSize = Enum.AutomaticSize.X,
        BackgroundTransparency = 1,
        Parent = btn,
    }, { List(6, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center) })
    local icon = Icon(o.ButtonIcon or "", {
        Size = UDim2.fromOffset(14, 14),
        Visible = o.ButtonIcon ~= nil and GetIcon(o.ButtonIcon) ~= nil,
        LayoutOrder = 1,
        Parent = inner,
    })
    local label = Text({
        Size = UDim2.fromScale(0, 1),
        AutomaticSize = Enum.AutomaticSize.X,
        Text = o.ButtonText or "Run",
        TextSize = (kind == "Primary" and not S.Tech) and 14 or 13,
        FontFace = (kind == "Primary" and not S.Tech) and S.Title or F(S.Tech and W_MED or W_SEMI),
        LayoutOrder = 2,
        Parent = inner,
    })
    local grad = New("UIGradient", { Enabled = kind == "Primary", Parent = btn })
    local edge = Stroke(WHITE, 1, 1, btn)
    local baseT = 0
    Hook(function(T)
        grad.Color = ColorSequence.new(T.A, T.B)
        local fg
        if kind == "Primary" then
            btn.BackgroundColor3, baseT, fg = WHITE, 0, T.Ink
            edge.Transparency = 1
        elseif kind == "Danger" then
            btn.BackgroundColor3, baseT, fg = RED, 0.86, RED
            edge.Color, edge.Transparency = RED, 0.6
        else
            btn.BackgroundColor3, baseT, fg = T.Text, 1, T.Text
            edge.Color, edge.Transparency = T.Border, 0
        end
        btn.BackgroundTransparency = baseT
        label.TextColor3 = fg
        icon.ImageColor3 = fg
    end)
    UI.Press(btn)
    W:_on(btn.MouseEnter, function()
        Tween(btn, 0.15, { BackgroundTransparency = kind == "Default" and 0.955 or math.max(0, baseT - 0.06) })
    end)
    W:_on(btn.MouseLeave, function()
        Tween(btn, 0.2, { BackgroundTransparency = baseT })
    end)
    W:_on(btn.MouseButton1Click, function()
        if o.Callback then
            task.spawn(o.Callback)
        end
    end)
    if not self.Tab.IsSettings then
        table.insert(W._cmds, {
            Title = o.Name or "Button",
            Group = self.Tab.Name,
            Rank = 2,
            Right = function()
                return o.ButtonText or "Run"
            end,
            Run = function()
                if o.Callback then
                    o.Callback()
                end
            end,
        })
    end
    return {
        Type = "Button",
        Button = btn,
        SetText = function(_, t)
            label.Text = tostring(t)
        end,
    }
end

---------------------------------------------------------------------
-- Popup menu (dropdowns)
---------------------------------------------------------------------
function Window:_closeMenu()
    local m = self._menu
    if not m then
        return
    end
    self._menu = nil
    if m.OnClose then
        m.OnClose()
    end
    Tween(m.Scale, 0.12, { Scale = 0.96 })
    Tween(m.Menu, 0.12, { GroupTransparency = 1 })
    m.Overlay.Active = false
    task.delay(0.14, function()
        m.Overlay:Destroy()
    end)
end

function Window:_openMenu(anchor, options, isSelected, onPick, onClose)
    self:_closeMenu()
    local S, T = self.S, Theme.T
    local overlay = New("TextButton", {
        Name = "MenuOverlay",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
        ZIndex = 60,
        Parent = self.Gui,
    })
    overlay.MouseButton1Click:Connect(function()
        self:_closeMenu()
    end)
    local itemH, pad = 34, 6
    local height = math.min(math.max(#options, 1) * (itemH + 2) + pad * 2, 260)
    local width = math.max(anchor.AbsoluteSize.X, 200)
    local rel = anchor.AbsolutePosition - self.Gui.AbsolutePosition
    local x = math.clamp(rel.X + anchor.AbsoluteSize.X - width, 8, math.max(8, self.Gui.AbsoluteSize.X - width - 8))
    local y = rel.Y + anchor.AbsoluteSize.Y + 6
    local up = y + height > self.Gui.AbsoluteSize.Y - 8
    if up then
        y = rel.Y - 6
    end
    local menu = New("CanvasGroup", {
        Name = "Menu",
        AnchorPoint = up and Vector2.new(0, 1) or Vector2.new(0, 0),
        Position = UDim2.fromOffset(x, y),
        Size = UDim2.fromOffset(width, height),
        BackgroundColor3 = T.Menu,
        GroupTransparency = 1,
        Active = true,
        ZIndex = 61,
        Parent = overlay,
    }, { Corner(S.R.Menu) })
    Stroke(T.MenuLine, 0, 1, menu)
    local sc = New("UIScale", { Scale = 0.94, Parent = menu })
    Tween(sc, 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
    Tween(menu, 0.2, { GroupTransparency = 0 })
    self._menu = { Overlay = overlay, Menu = menu, Scale = sc, OnClose = onClose }
    local scroll = New("ScrollingFrame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = T.Sub,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ZIndex = 62,
        Parent = menu,
    }, { List(2), Pad(pad, pad, pad, pad) })
    if #options == 0 then
        Text({ Size = UDim2.new(1, 0, 0, itemH), Text = "No options", TextColor3 = T.Sub, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 63, Parent = scroll })
    end
    for i, opt in ipairs(options) do
        local item = New("TextButton", {
            Name = "Option",
            Size = UDim2.new(1, 0, 0, itemH),
            BackgroundColor3 = T.MenuSel,
            BackgroundTransparency = 1,
            AutoButtonColor = false,
            Text = "",
            LayoutOrder = i,
            ZIndex = 63,
            Parent = scroll,
        }, { Corner(S.Tech and 7 or 12) })
        local check = Icon("check", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -10, 0.5, 0),
            Size = UDim2.fromOffset(14, 14),
            ImageColor3 = T.AText,
            ImageTransparency = isSelected(opt) and 0 or 1,
            ZIndex = 64,
            Parent = item,
        })
        local label = Text({
            Position = UDim2.fromOffset(12, 0),
            Size = UDim2.new(1, -40, 1, 0),
            Text = tostring(opt),
            TextColor3 = isSelected(opt) and T.Text or T.Label,
            TextSize = 13,
            FontFace = F(W_MED),
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 64,
            Parent = item,
        })
        item.MouseEnter:Connect(function()
            item.BackgroundTransparency = 0
        end)
        item.MouseLeave:Connect(function()
            item.BackgroundTransparency = 1
        end)
        item.MouseButton1Click:Connect(function()
            local close = onPick(opt)
            if close then
                self:_closeMenu()
            else
                local on = isSelected(opt)
                Tween(check, 0.15, { ImageTransparency = on and 0 or 1 })
                label.TextColor3 = on and T.Text or T.Label
            end
        end)
    end
end

---------------------------------------------------------------------
-- Dropdown
---------------------------------------------------------------------
function Section:Dropdown(a, b, c, d)
    local o = type(a) == "table" and a or { Name = a, Options = b, Default = c, Callback = d }
    local S, W = Theme.Style, self.Window
    local options = o.Options or o.Values or {}
    local multi = o.Multi == true
    local value
    if multi then
        value = {}
        for _, v in ipairs(type(o.Default) == "table" and o.Default or {}) do
            value[v] = true
        end
    else
        value = o.Default
    end
    local row, _, _, px = Row(self, { Name = o.Name, Description = o.Description, Right = 200, Kind = "Dropdown" })
    local btn = New("TextButton", {
        Name = "Select",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -px, 0.5, 0),
        Size = UDim2.fromOffset(180, S.Tech and 32 or 34),
        AutoButtonColor = false,
        Text = "",
        ZIndex = 2,
        Parent = row,
    }, { Corner(S.Tech and S.R.Field or "full") })
    Bind(btn, { BackgroundColor3 = "Field" })
    local edge = Bind(Stroke(WHITE, 0, 1, btn), { Color = "FieldLine" })
    local label = Bind(Text({
        Position = UDim2.fromOffset(14, 0),
        Size = UDim2.new(1, -40, 1, 0),
        Text = "",
        TextSize = 13,
        FontFace = S.Tech and S.Mono or F(W_MED),
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 3,
        Parent = btn,
    }), { TextColor3 = "Text" })
    local chev = Bind(Icon("chevron-down", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -12, 0.5, 0),
        Size = UDim2.fromOffset(14, 14),
        ZIndex = 3,
        Parent = btn,
    }), { ImageColor3 = "Sub" })
    UI.Press(btn, 0.97)

    local api = { Type = "Dropdown" }
    local function output()
        if multi then
            local list = {}
            for _, opt in ipairs(options) do
                if value[opt] then
                    table.insert(list, opt)
                end
            end
            return list
        end
        return value
    end
    local function display()
        if multi then
            local list = output()
            label.Text = #list == 0 and "None" or table.concat(list, ", ")
        else
            label.Text = value ~= nil and tostring(value) or "Select"
        end
    end
    function api:Set(v, silent)
        if multi then
            value = {}
            for _, x in ipairs(type(v) == "table" and v or { v }) do
                value[x] = true
            end
        else
            value = v
        end
        api.Value = output()
        SetFlag(o, api.Value)
        display()
        if not silent and o.Callback then
            task.spawn(o.Callback, api.Value)
        end
    end
    function api:Refresh(newOptions, keep)
        options = newOptions or {}
        if not keep then
            api:Set(multi and {} or nil, true)
        end
        display()
    end
    W:_on(btn.MouseButton1Click, function()
        Tween(chev, 0.25, { Rotation = 180 })
        edge.Color = Theme.T.A
        W:_openMenu(btn, options, function(opt)
            return multi and value[opt] == true or value == opt
        end, function(opt)
            if multi then
                value[opt] = not value[opt] or nil
                api:Set(output())
                return false
            end
            api:Set(opt)
            return true
        end, function()
            Tween(chev, 0.25, { Rotation = 0 })
            edge.Color = Theme.T.FieldLine
        end)
    end)
    api.Value = output()
    display()
    Flag(o, api, api.Value)
    return api
end

---------------------------------------------------------------------
-- Segmented: name on top, a full-width bar with a sliding pill
---------------------------------------------------------------------
function Section:Segmented(a, b, c, d)
    local o = type(a) == "table" and a or { Name = a, Options = b, Default = c, Callback = d }
    local S, W = Theme.Style, self.Window
    local options = o.Options or {}
    local value = table.find(options, o.Default) and o.Default or options[1]
    local barH = S.Tech and 36 or 42
    local h = (o.Description and 18 or 0) + 15 + 18 + (S.Tech and 10 or 11) + barH + 15
    local row, _, _, px = Row(self, { Name = o.Name, Description = o.Description, Height = h, Top = 15, Right = 20, Kind = "Segmented" })
    local bar = New("Frame", {
        Name = "Bar",
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.new(0, px, 1, -15),
        Size = UDim2.new(1, -px * 2, 0, barH),
        Parent = row,
    }, { Corner(S.Tech and S.R.Button + 1 or 18) })
    Bind(bar, { BackgroundColor3 = "Inset" })
    Bind(Stroke(WHITE, 0, 1, bar), { Color = S.Tech and "CardLine" or "RowLine" })
    local inset = S.Tech and 3 or 4
    local n = math.max(1, #options)
    local pill = New("Frame", {
        Name = "Pill",
        Position = UDim2.fromOffset(inset, inset),
        Size = UDim2.new(1 / n, -inset * 2 / n, 1, -inset * 2),
        BackgroundColor3 = WHITE,
        BorderSizePixel = 0,
        Parent = bar,
    }, { Corner(S.Tech and 7 or 15) })
    local pg = New("UIGradient", { Parent = pill })
    local pst = Stroke(WHITE, 1, 1, pill)
    local buttons = {}
    local api = { Type = "Segmented" }
    local function paint()
        local T = Theme.T
        pg.Enabled = true
        pg.Color = ColorSequence.new(T.A, T.B)
        pill.BackgroundTransparency = 0
        pst.Transparency = 1
        for opt, b in pairs(buttons) do
            local on = opt == value
            Tween(b, 0.25, { TextColor3 = on and T.Ink or (S.Tech and T.KnobOff or T.Label) })
        end
    end
    local function place(animated)
        local idx = table.find(options, value) or 1
        local pos = UDim2.new((idx - 1) / n, inset + (idx - 1) * (-inset * 2 / n), 0, inset)
        if animated then
            Tween(pill, 0.5, { Position = pos }, Enum.EasingStyle.Back)
        else
            pill.Position = pos
        end
    end
    for i, opt in ipairs(options) do
        local b = New("TextButton", {
            Name = "Option",
            Position = UDim2.new((i - 1) / n, 0, 0, 0),
            Size = UDim2.new(1 / n, 0, 1, 0),
            BackgroundTransparency = 1,
            Text = tostring(opt),
            TextSize = S.Tech and 13 or 14,
            FontFace = S.Tech and F(W_MED) or S.Title,
            ZIndex = 2,
            Parent = bar,
        })
        buttons[opt] = b
        W:_on(b.MouseButton1Click, function()
            if value ~= opt then
                api:Set(opt)
            end
        end)
    end
    function api:Set(v, silent)
        if not table.find(options, v) then
            return
        end
        value = v
        api.Value = v
        SetFlag(o, v)
        place(true)
        paint()
        if not silent and o.Callback then
            task.spawn(o.Callback, v)
        end
    end
    Hook(function()
        paint()
    end)
    api.Value = value
    place(false)
    paint()
    Flag(o, api, value)
    return api
end

---------------------------------------------------------------------
-- Keybind: a key chip; click it and press a key to change it
---------------------------------------------------------------------
function Section:Keybind(a, b, c)
    local o = type(a) == "table" and a or { Name = a, Default = b, Callback = c }
    local S, W = Theme.Style, self.Window
    local key = o.Default
    if type(key) == "string" then
        key = Enum.KeyCode[key]
    end
    local row, _, _, px = Row(self, { Name = o.Name, Description = o.Description, Right = 140, Kind = "Keybind" })
    local chip = New("TextButton", {
        Name = "Key",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -px, 0.5, 0),
        Size = UDim2.fromOffset(0, S.Tech and 28 or 30),
        AutomaticSize = Enum.AutomaticSize.X,
        AutoButtonColor = false,
        Text = "",
        ZIndex = 2,
        Parent = row,
    }, { Corner(S.Tech and S.R.Chip or "full"), Pad(0, 12, 0, 12) })
    Bind(chip, { BackgroundColor3 = "Chip" })
    local edge = Stroke(WHITE, 1, 1, chip)
    local label = Bind(Text({
        Size = UDim2.fromScale(0, 1),
        AutomaticSize = Enum.AutomaticSize.X,
        Text = "",
        TextSize = 12,
        FontFace = S.Tech and S.Mono or F(W_SEMI),
        ZIndex = 3,
        Parent = chip,
    }), { TextColor3 = "Text" })
    UI.Press(chip)
    local api = { Type = "Keybind" }
    local function display()
        label.Text = key and key.Name or "None"
    end
    function api:Set(k, silent)
        if type(k) == "string" then
            k = Enum.KeyCode[k]
        end
        key = k
        api.Value = k
        SetFlag(o, k)
        display()
        if not silent and o.Changed then
            task.spawn(o.Changed, k)
        end
    end
    W:_on(chip.MouseButton1Click, function()
        if W._binding then
            return
        end
        W._binding = true
        label.Text = "Press a key…"
        edge.Color, edge.Transparency = Theme.T.A, 0.3
        local cn
        cn = UserInputService.InputBegan:Connect(function(input)
            if input.UserInputType ~= Enum.UserInputType.Keyboard then
                return
            end
            cn:Disconnect()
            edge.Transparency = 1
            if input.KeyCode == Enum.KeyCode.Escape then
                display()
            elseif input.KeyCode == Enum.KeyCode.Backspace then
                api:Set(nil)
            else
                api:Set(input.KeyCode)
            end
            task.defer(function()
                W._binding = false
            end)
        end)
    end)
    W:_on(UserInputService.InputBegan, function(input, gpe)
        if gpe or W._binding then
            return
        end
        if key and input.KeyCode == key and o.Callback then
            task.spawn(o.Callback)
        end
    end)
    api.Value = key
    display()
    Flag(o, api, key)
    return api
end

---------------------------------------------------------------------
-- Input: a text field on the right
---------------------------------------------------------------------
function Section:Input(a, b, c)
    local o = type(a) == "table" and a or { Name = a, Placeholder = b, Callback = c }
    local S, W = Theme.Style, self.Window
    local row, _, _, px = Row(self, { Name = o.Name, Description = o.Description, Right = 220, Kind = "Input" })
    local box = New("TextBox", {
        Name = "Box",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -px, 0.5, 0),
        Size = UDim2.fromOffset(190, S.Tech and 32 or 34),
        Text = tostring(o.Default or ""),
        PlaceholderText = o.Placeholder or "",
        TextSize = 13,
        FontFace = S.Tech and S.Mono or F(W_REG),
        TextXAlignment = Enum.TextXAlignment.Left,
        ClearTextOnFocus = o.ClearOnFocus == true,
        ClipsDescendants = true,
        ZIndex = 2,
        Parent = row,
    }, { Corner(S.Tech and S.R.Field or "full"), Pad(0, 12, 0, 12) })
    Bind(box, { BackgroundColor3 = "Field", TextColor3 = "Text", PlaceholderColor3 = "Faint" })
    local edge = Bind(Stroke(WHITE, 0, 1, box), { Color = "FieldLine" })
    local api = { Type = "Input", Value = box.Text }
    function api:Set(t, silent)
        box.Text = tostring(t or "")
        api.Value = box.Text
        SetFlag(o, api.Value)
        if not silent and o.Callback then
            task.spawn(o.Callback, api.Value)
        end
    end
    W:_on(box.Focused, function()
        Tween(edge, 0.15, { Color = Theme.T.A })
    end)
    W:_on(box.FocusLost, function(enter)
        Tween(edge, 0.25, { Color = Theme.T.FieldLine })
        local t = box.Text
        if o.Numeric then
            t = string.gsub(t, "[^%d%.%-]", "")
            box.Text = t
        end
        api.Value = t
        SetFlag(o, t)
        if o.Callback then
            task.spawn(o.Callback, t, enter)
        end
    end)
    if o.Numeric then
        W:_on(box:GetPropertyChangedSignal("Text"), function()
            local clean = string.gsub(box.Text, "[^%d%.%-]", "")
            if clean ~= box.Text then
                box.Text = clean
            end
        end)
    end
    Flag(o, api, api.Value)
    return api
end

---------------------------------------------------------------------
-- Label and Paragraph
---------------------------------------------------------------------
function Section:Label(a)
    local o = type(a) == "table" and a or { Text = a }
    local S = Theme.Style
    local row, _, _, px = Row(self, { Auto = true, Kind = "Label", SearchName = o.Text })
    local label = Bind(Text({
        Name = "Text",
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        Text = tostring(o.Text or ""),
        TextSize = 13,
        FontFace = S.Tech and F(W_REG) or F(W_MED),
        TextWrapped = true,
        Parent = row,
    }, { Pad(13, px, 13, px) }), { TextColor3 = "Label" })
    return {
        Type = "Label",
        Label = label,
        Set = function(_, t)
            label.Text = tostring(t)
        end,
    }
end

function Section:Paragraph(a, b)
    local o = type(a) == "table" and a or { Title = a, Content = b }
    local S = Theme.Style
    local row, _, _, px = Row(self, { Auto = true, Kind = "Paragraph", SearchName = o.Title })
    local box = New("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        Parent = row,
    }, { List(3), Pad(13, px, 14, px) })
    local title = Bind(Text({
        Name = "Title",
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        Text = tostring(o.Title or ""),
        TextSize = S.Tech and 14 or 15,
        FontFace = S.Tech and F(W_SEMI) or S.Title,
        TextWrapped = true,
        LayoutOrder = 1,
        Parent = box,
    }), { TextColor3 = "Text" })
    local content = Bind(Text({
        Name = "Content",
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        Text = tostring(o.Content or ""),
        TextSize = 13,
        TextWrapped = true,
        Visible = (o.Content or "") ~= "",
        LayoutOrder = 2,
        Parent = box,
    }), { TextColor3 = "Sub" })
    return {
        Type = "Paragraph",
        Set = function(_, t, c)
            if t ~= nil then
                title.Text = tostring(t)
            end
            if c ~= nil then
                content.Text = tostring(c)
                content.Visible = tostring(c) ~= ""
            end
        end,
    }
end

---------------------------------------------------------------------
-- KeyStatus: tier, time left, expiry, masked key and a copy button
---------------------------------------------------------------------
function Section:KeyStatus(o)
    o = o or {}
    local W = self.Window
    local info = o.Info or W.KeyInfo or SlimeUI.KeyInfo
    if type(info) ~= "table" or type(info.Key) ~= "string" then
        local empty = self:Label(o.EmptyText or "No key info: this script was started without the key system.")
        return { Type = "KeyStatus", Refresh = function() end, TimeLeft = function() return nil end, Label = empty }
    end
    local startedAt = os.time()
    local expiresAt = tonumber(info.ExpiresAt) or (tonumber(info.Remaining) and startedAt + tonumber(info.Remaining)) or nil
    local function mask(k)
        if #k <= 8 then
            return string.rep("•", #k)
        end
        return string.sub(k, 1, 4) .. string.rep("•", math.min(10, #k - 8)) .. string.sub(k, -4)
    end
    local function left(s)
        local d, h, m = math.floor(s / 86400), math.floor(s % 86400 / 3600), math.floor(s % 3600 / 60)
        if d > 0 then
            return d .. "d " .. h .. "h"
        elseif h > 0 then
            return h .. "h " .. m .. "m"
        end
        return math.max(1, m) .. "m"
    end
    self:Label("Type: " .. (info.Tier == "premium" and "Premium" or "Free"))
    local status = self:Label("Status: Active")
    local leftL = self:Label("Time left: …")
    self:Label("Expires: " .. (expiresAt and os.date("%Y-%m-%d %H:%M", expiresAt) or "Never (lifetime)"))
    if o.ShowKey ~= false then
        self:Label("Key: " .. mask(info.Key))
    end
    local api = { Type = "KeyStatus" }
    function api:TimeLeft()
        return expiresAt and math.max(0, expiresAt - os.time()) or nil
    end
    function api:Refresh()
        local s = api:TimeLeft()
        if not s then
            leftL:Set("Time left: Lifetime")
        elseif s <= 0 then
            status:Set("Status: Expired")
            leftL:Set("Time left: 0m (get a new key to keep playing)")
        else
            status:Set(s <= 3600 and "Status: Expiring soon" or "Status: Active")
            leftL:Set("Time left: " .. left(s))
        end
    end
    if o.CopyButton ~= false then
        self:Button({
            Name = "Copy Key",
            Description = "Copy your key to the clipboard",
            ButtonText = "Copy",
            ButtonIcon = "copy",
            Callback = function()
                local ok = type(setclipboard) == "function" and pcall(setclipboard, info.Key)
                W:Notify({ Title = o.Title or W.Title, Content = ok and "Key copied to clipboard!" or "Could not copy the key.", Ok = ok == true, Duration = 3 })
            end,
        })
    end
    api:Refresh()
    task.spawn(function()
        while W.Gui and W.Gui.Parent do
            task.wait(30)
            pcall(api.Refresh, api)
        end
    end)
    return api
end

for _, n in ipairs(ElementNames) do
    Section["Add" .. n] = Section[n]
end
Section.Textbox = Section.Input
Section.AddTextbox = Section.Input
