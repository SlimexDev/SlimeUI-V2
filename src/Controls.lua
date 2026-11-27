---------------------------------------------------------------------
-- Shared building blocks (internal): cards, press feedback, bubbles, the mascot, pop-in
---------------------------------------------------------------------
local UI = {}

-- Card: rounded panel in the card colour with a hairline
function UI.Card(parent, props)
    props = props or {}
    local S = Theme.Style
    local card = New(props.Class or "Frame", {
        Name = props.Name or "Card",
        Position = props.Position,
        Size = props.Size or UDim2.new(1, 0, 0, props.Height or 60),
        AutomaticSize = props.AutomaticSize,
        LayoutOrder = props.LayoutOrder or 0,
        ClipsDescendants = props.Clip == true,
        Parent = parent,
    }, { Corner(props.Radius or S.R.Card) })
    Bind(card, { BackgroundColor3 = props.Fill or "Card" })
    Bind(Stroke(WHITE, 0, 1, card), { Color = props.Line or "CardLine" })
    return card
end

-- Press feedback: shrink on press, spring back on release
function UI.Press(button, amount)
    local sc = button:FindFirstChild("PressScale") or New("UIScale", { Name = "PressScale", Parent = button })
    button.MouseButton1Down:Connect(function()
        Tween(sc, 0.1, { Scale = amount or 0.94 })
    end)
    button.MouseButton1Up:Connect(function()
        Tween(sc, 0.4, { Scale = 1 }, Enum.EasingStyle.Back)
    end)
    button.MouseLeave:Connect(function()
        Tween(sc, 0.25, { Scale = 1 })
    end)
    return sc
end

-- Hover tint for an element that has a background
function UI.Hover(button, target, base, over)
    target = target or button
    button.MouseEnter:Connect(function()
        Tween(target, 0.15, { BackgroundTransparency = over })
    end)
    button.MouseLeave:Connect(function()
        Tween(target, 0.25, { BackgroundTransparency = base })
    end)
end

-- Small bubbles that rise inside a frame (slime liquids, charts)
function UI.Bubbles(frame, count, transparency, rise)
    -- turned off: the bubbles spilled out of their frames in game
    if true then
        return
    end
    for i = 1, count do
        local size = 3 + (i % 3)
        local x = (i - 0.5) / count + (i % 2 == 0 and 0.06 or -0.05)
        local b = New("Frame", {
            Name = "Bubble",
            AnchorPoint = Vector2.new(0.5, 1),
            Position = UDim2.new(x, 0, 1, 2),
            Size = UDim2.fromOffset(size, size),
            BackgroundColor3 = WHITE,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ZIndex = frame.ZIndex + 1,
            Parent = frame,
        }, { Corner("full") })
        task.spawn(function()
            task.wait(i * 0.7)
            while b.Parent do
                b.Position = UDim2.new(x, 0, 1, 2)
                b.BackgroundTransparency = 1
                Tween(b, 0.4, { BackgroundTransparency = transparency or 0.45 })
                Tween(b, 2.2, { Position = UDim2.new(x, 0, 1, -(rise or 38)) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
                task.delay(1.4, function()
                    Tween(b, 0.8, { BackgroundTransparency = 1 })
                end)
                task.wait(2.2 + math.random() * 0.8)
            end
        end)
    end
end

-- Children of a container pop in one after another (intro, tab switch)
function UI.Pop(container)
    local tech = Theme.Style.Tech
    local kids = {}
    for _, ch in ipairs(container:GetChildren()) do
        if ch:IsA("GuiObject") and ch.Visible then
            table.insert(kids, ch)
        end
    end
    table.sort(kids, function(a, b)
        return a.LayoutOrder < b.LayoutOrder
    end)
    for i, ch in ipairs(kids) do
        if i > 12 then
            break
        end
        local sc = ch:FindFirstChild("PopScale") or New("UIScale", { Name = "PopScale", Parent = ch })
        sc.Scale = tech and 0.96 or 0.86
        task.delay((i - 1) * (tech and 0.04 or 0.05), function()
            Tween(sc, tech and 0.4 or 0.65, { Scale = 1 }, tech and Enum.EasingStyle.Quint or Enum.EasingStyle.Back)
        end)
    end
end

---------------------------------------------------------------------
-- The slime mascot, built from frames: a gradient blob with three drips,
-- blinking eyes, a shine and an optional mouth ("happy" or "flat").
-- props: Position, Size (offset), AnchorPoint, ZIndex, LayoutOrder, Shine, Bob, Mouth, Colors = { A, B, Ink }
---------------------------------------------------------------------
function UI.Mascot(parent, props)
    props = props or {}
    local z = props.ZIndex or 1
    local px = props.Size and props.Size.X.Offset or 26
    local root = New("Frame", {
        Name = "Mascot",
        AnchorPoint = props.AnchorPoint or Vector2.new(0, 0),
        Position = props.Position or UDim2.new(),
        Size = props.Size or UDim2.fromOffset(26, 26),
        BackgroundTransparency = 1,
        ZIndex = z,
        LayoutOrder = props.LayoutOrder or 0,
        Parent = parent,
    })
    local body = New("Frame", { Name = "Body", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = z, Parent = root })
    local parts = {}
    local function blob(x, y, w, h)
        local f = New("Frame", {
            Position = UDim2.fromScale(x, y),
            Size = UDim2.fromScale(w, h),
            BackgroundColor3 = WHITE,
            BorderSizePixel = 0,
            ZIndex = z,
            Parent = body,
        }, { Corner(0.5, true) })
        table.insert(parts, { New("UIGradient", { Rotation = 90, Parent = f }), y, math.min(1, y + h) })
    end
    blob(0.125, 0.1, 0.75, 0.7)
    blob(0.16, 0.42, 0.68, 0.4)
    blob(0.19, 0.64, 0.15, 0.2)
    blob(0.41, 0.7, 0.16, 0.22)
    blob(0.69, 0.66, 0.14, 0.24)

    local eyes = {}
    for i, ex in ipairs({ 0.39, 0.61 }) do
        eyes[i] = New("Frame", {
            Name = "Eye",
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(ex, 0.44),
            Size = UDim2.fromScale(0.115, 0.13),
            BorderSizePixel = 0,
            ZIndex = z + 1,
            Parent = body,
        }, { Corner(0.5, true) })
    end
    if props.Shine ~= false then
        New("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.34, 0.27),
            Size = UDim2.fromScale(0.17, 0.09),
            BackgroundColor3 = WHITE,
            BackgroundTransparency = 0.5,
            BorderSizePixel = 0,
            ZIndex = z + 1,
            Parent = body,
        }, { Corner(0.5, true) })
    end
    -- a clipped ring shows a smile, a short bar shows a flat mouth
    local smile = New("Frame", {
        Name = "Smile",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.585),
        Size = UDim2.fromScale(0.15, 0.06),
        BackgroundTransparency = 1,
        ClipsDescendants = true,
        Visible = false,
        ZIndex = z + 1,
        Parent = body,
    })
    local ring = New("Frame", {
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.fromScale(0, 1),
        Size = UDim2.fromScale(1, 2.5),
        BackgroundTransparency = 1,
        ZIndex = z + 1,
        Parent = smile,
    }, { Corner(0.5, true) })
    local ringStroke = New("UIStroke", { Thickness = math.max(1, px * 0.035), Parent = ring })
    local flat = New("Frame", {
        Name = "Flat",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.595),
        Size = UDim2.new(0.1, 0, 0, math.max(1, math.floor(px * 0.035 + 0.5))),
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = z + 1,
        Parent = body,
    }, { Corner(0.5, true) })

    local function paint(T)
        local c = props.Colors
        local a, b, ink = c and c.A or T.A, c and c.B or T.B, c and c.Ink or T.Ink
        for _, p in ipairs(parts) do
            p[1].Color = ColorSequence.new(a:Lerp(b, p[2]), a:Lerp(b, p[3]))
        end
        for _, e in ipairs(eyes) do
            e.BackgroundColor3 = ink
        end
        ringStroke.Color = ink
        flat.BackgroundColor3 = ink
    end
    if props.Colors then
        paint(Theme.T)
    else
        Hook(paint)
    end

    local m = { Root = root, Body = body, Eyes = eyes }
    -- SetColors({ A, B, Ink }) paints the slime in other colours; SetColors(nil) goes back to the palette
    function m:SetColors(c)
        props.Colors = c
        paint(Theme.T)
    end
    function m:SetMood(mood)
        smile.Visible = mood == "happy"
        flat.Visible = mood == "flat"
        self.Mood = mood
    end
    function m:Squash()
        local sc = root:FindFirstChild("Squash") or New("UIScale", { Name = "Squash", Parent = root })
        sc.Scale = 1.2
        Tween(sc, 0.6, { Scale = 1 }, Enum.EasingStyle.Elastic)
    end
    m:SetMood(props.Mouth)
    if props.Bob ~= false then
        Loop(body, 1.3, { Position = UDim2.fromOffset(0, -math.max(1, math.floor(px * 0.06 + 0.5))) })
    end
    task.spawn(function()
        while root.Parent do
            task.wait(3 + math.random() * 2.5)
            if not root.Parent then
                break
            end
            for _, e in ipairs(eyes) do
                Tween(e, 0.07, { Size = UDim2.fromScale(0.115, 0.016) })
            end
            task.wait(0.1)
            for _, e in ipairs(eyes) do
                Tween(e, 0.12, { Size = UDim2.fromScale(0.115, 0.13) })
            end
        end
    end)
    return m
end

---------------------------------------------------------------------
-- The hub logo: a still image. opts.Logo = rbxassetid / number / workspace file;
-- by default the Slime Hub logo is downloaded once into <Folder>/logo.png.
---------------------------------------------------------------------
local LOGO_URL = "https://raw.githubusercontent.com/SlimexDev/SlimeUI/main/assets/logo.png"

local function IsImageData(data)
    return type(data) == "string" and #data > 8
        and (string.sub(data, 1, 8) == "\137PNG\r\n\26\n" or string.sub(data, 1, 3) == "\255\216\255")
end

function UI.LogoImage(opts)
    opts = opts or {}
    local src = opts.Logo
    if type(src) == "number" then
        return "rbxassetid://" .. src
    end
    if type(src) == "string" and string.find(src, "rbxasset", 1, true) then
        return src
    end
    local path = type(src) == "string" and src or (SlimeUI.Folder .. "/logo.png")
    if typeof(isfile) ~= "function" or typeof(getcustomasset) ~= "function" then
        return nil
    end
    local ok, data = pcall(function()
        return isfile(path) and readfile(path) or nil
    end)
    if not (ok and IsImageData(data)) and src == nil and typeof(writefile) == "function" then
        local got, body = pcall(function()
            return game:HttpGet(opts.LogoUrl or LOGO_URL)
        end)
        if got and IsImageData(body) then
            EnsureFolder(SlimeUI.Folder)
            pcall(writefile, path, body)
            data = body
        end
    end
    if not IsImageData(data) then
        return nil
    end
    local ok2, asset = pcall(getcustomasset, path)
    return ok2 and asset or nil
end

-- props: Size, Position, AnchorPoint, ZIndex. W can be a window or { Opts = keySystemOptions }
function UI.Logo(parent, W, size, props)
    props = props or {}
    if W._logoImage == nil then
        W._logoImage = UI.LogoImage(W.Opts) or false
    end
    local img = W._logoImage
    if img then
        return New("ImageLabel", {
            Name = "Logo",
            AnchorPoint = props.AnchorPoint,
            Position = props.Position,
            Size = size,
            BackgroundTransparency = 1,
            Image = img,
            ScaleType = Enum.ScaleType.Fit,
            ZIndex = props.ZIndex or 1,
            Parent = parent,
        })
    end
    -- no image available: a rounded tile with the first letter
    local f = New("Frame", {
        Name = "Logo",
        AnchorPoint = props.AnchorPoint,
        Position = props.Position,
        Size = size,
        BackgroundColor3 = WHITE,
        ZIndex = props.ZIndex or 1,
        Parent = parent,
    }, { Corner(0.3, true) })
    AccentGradient(f, 45)
    Bind(Text({
        Size = UDim2.fromScale(1, 1),
        Text = string.upper(string.sub(tostring(W.Opts and W.Opts.Title or "S"), 1, 1)),
        TextScaled = true,
        FontFace = Theme.Style.Title,
        TextXAlignment = Enum.TextXAlignment.Center,
        ZIndex = (props.ZIndex or 1) + 1,
        Parent = f,
    }, { Pad(4, 4, 4, 4) }), { TextColor3 = "Ink" })
    return f
end
