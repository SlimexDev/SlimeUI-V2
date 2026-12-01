---------------------------------------------------------------------
-- Key system: the key check (local list, key server or your own Validate)
-- and the two Get Key screens from the mockups.
-- SlimeUI:KeySystem({ Style = "Slime" | "Tech", Title, Subtitle, Key = { ... } | Api = url, Link, Discord, Premium, SaveKey, FileName })
-- returns true, info when the key is good, false when the player closed the screen
-- or cancelled() turned true (CreateWindow uses it when a newer run takes over).
---------------------------------------------------------------------
function SlimeUI:KeySystem(o, cancelled)
    o = o or {}
    local file = o.FileName or (SlimeUI.Folder .. "/key.txt")
    local keys = o.Key or o.Keys
    if type(keys) == "string" then
        keys = { keys }
    end
    local apiUrl, apiHwid, apiTimeout = nil, nil, 10
    if type(o.Api) == "string" then
        apiUrl = o.Api
    elseif type(o.Api) == "table" then
        apiUrl, apiHwid = o.Api.Url, o.Api.Hwid
        apiTimeout = tonumber(o.Api.Timeout) or apiTimeout
    end
    if type(apiUrl) == "string" then
        apiUrl = string.gsub(apiUrl, "/+$", "")
    else
        apiUrl = nil
    end
    local NETWORK = "Couldn't reach the key server. Try again."
    local style = Styles[o.Style or ""] or Styles.Slime
    local WRONG = style.Tech and "This key is not valid or has expired" or "That key is wrong or ran out. Grab a new one."
    local info

    local function hwid()
        if type(apiHwid) == "function" then
            local ok, h = pcall(apiHwid)
            if ok and h ~= nil and tostring(h) ~= "" then
                return tostring(h)
            end
        end
        if typeof(gethwid) == "function" then
            local ok, h = pcall(gethwid)
            if ok and h ~= nil and tostring(h) ~= "" then
                return tostring(h)
            end
        end
        local ok, id = pcall(function()
            return game:GetService("RbxAnalyticsService"):GetClientId()
        end)
        return ok and id or "unknown"
    end

    -- returns valid, message, networkError
    local function remote(k)
        local url = apiUrl .. "/verify?key=" .. HttpService:UrlEncode(k) .. "&hwid=" .. HttpService:UrlEncode(hwid())
        local finished, ok, body = false, false, nil
        task.spawn(function()
            ok, body = pcall(function()
                return game:HttpGet(url)
            end)
            finished = true
        end)
        local started = os.clock()
        while not finished and os.clock() - started < apiTimeout do
            task.wait(0.05)
        end
        if not finished or not ok or type(body) ~= "string" then
            return false, NETWORK, true
        end
        local decoded, data = pcall(function()
            return HttpService:JSONDecode(body)
        end)
        if not decoded or type(data) ~= "table" then
            return false, NETWORK, true
        end
        if data.valid == true then
            info = { Key = data.key or k, Tier = data.tier or "free", ExpiresAt = tonumber(data.expiresAt), Remaining = tonumber(data.remaining) }
            return true
        end
        return false, type(data.message) == "string" and data.message or WRONG
    end

    local function check(k)
        k = Trim(k)
        if k == "" then
            return false, "Paste a key first."
        end
        if o.Validate then
            local ok, res, msg = pcall(o.Validate, k)
            if not ok then
                return false, "Couldn't check the key. Try again."
            end
            if res then
                return true
            end
            return false, msg or WRONG
        end
        if apiUrl then
            return remote(k)
        end
        for _, v in ipairs(keys or {}) do
            if Trim(v) == k then
                return true
            end
        end
        return false, WRONG
    end

    -- a key saved last time skips the screen
    local savedKey, savedMsg
    if o.SaveKey ~= false and typeof(isfile) == "function" and typeof(readfile) == "function" then
        local ok, saved = pcall(function()
            return isfile(file) and readfile(file) or nil
        end)
        if ok and saved and Trim(saved) ~= "" then
            local valid, msg = check(saved)
            if valid then
                SlimeUI.KeyInfo = info
                return true, info
            end
            savedKey, savedMsg = Trim(saved), msg
        end
    end
    if cancelled and cancelled() then
        return false
    end

    local look = (ReadJSON(SlimeUI.Folder .. "/look.json") or {})[style.Name] or {}
    Theme.Binds = setmetatable({}, { __mode = "k" })
    Theme.Hooks = {}
    Theme.Build(style, look.Palette or o.Palette)

    local screen = {
        o = o,
        S = style,
        Check = check,
        Info = function()
            return info
        end,
        File = file,
        SavedKey = savedKey,
        SavedMsg = savedMsg,
        Result = nil,
    }
    local gui = NewScreenGui("SlimeUIKey", 10000)
    screen.Gui = gui
    screen.Conns = {}
    if style.Tech then
        UI.KeyTech(screen)
    else
        UI.KeySlime(screen)
    end
    while screen.Result == nil do
        if cancelled and cancelled() then
            screen.Result = false
            gui:Destroy()
        else
            task.wait(0.05)
        end
    end
    for _, c in ipairs(screen.Conns) do
        pcall(function()
            c:Disconnect()
        end)
    end
    SlimeUI._KeyScreen = nil
    if screen.Result then
        SlimeUI.KeyInfo = info
    end
    return screen.Result, screen.Result and info or nil
end

---------------------------------------------------------------------
-- shared pieces of both key screens
---------------------------------------------------------------------
local function KeyOn(screen, sig, fn)
    local c = sig:Connect(fn)
    table.insert(screen.Conns, c)
    return c
end

-- copy a link and say so
local function KeyCopy(screen, url, title, sub)
    local ok = false
    if type(setclipboard) == "function" and type(url) == "string" then
        ok = pcall(setclipboard, url)
    end
    screen.Toast(ok and title or "Couldn't copy the link", ok and sub or tostring(url or ""))
end

-- runs the check; 3 wrong keys in a row lock Verify for 5 seconds
local function KeyVerify(screen, key, onResult)
    if screen.Busy then
        return
    end
    if screen.LockedUntil and os.clock() < screen.LockedUntil then
        onResult(false, string.format("Too many tries. Wait %ds.", math.ceil(screen.LockedUntil - os.clock())), false)
        return
    end
    screen.Busy = true
    task.spawn(function()
        local started = os.clock()
        local ok, msg, network = screen.Check(key)
        local minTime = screen.S.Tech and 1.3 or 1.1
        if os.clock() - started < minTime then
            task.wait(minTime - (os.clock() - started))
        end
        screen.Busy = false
        if ok then
            screen.Fails = 0
            if screen.o.SaveKey ~= false and typeof(writefile) == "function" then
                pcall(function()
                    local folder = string.match(screen.File, "^(.*)/[^/]+$")
                    if folder then
                        EnsureFolder(folder)
                    end
                    writefile(screen.File, Trim(key))
                end)
            end
        else
            screen.Fails = (screen.Fails or 0) + 1
            if screen.Fails >= 3 then
                screen.Fails = 0
                screen.LockedUntil = os.clock() + 5
            end
        end
        onResult(ok, msg, network)
    end)
end

local function KeyClose(screen, result, delay)
    task.delay(delay or 0, function()
        screen.Result = result
        task.delay(0.4, function()
            screen.Gui:Destroy()
        end)
    end)
end

-- link buttons under the form (Discord, Premium)
local function KeyLinks(screen)
    local o, list = screen.o, {}
    if type(o.Discord) == "string" and o.Discord ~= "" then
        table.insert(list, { Text = "Discord", Icon = "message-circle", Color = RGB(88, 101, 242), TextColor = RGB(184, 191, 255), Url = o.Discord, Title = "Discord invite copied", Sub = "Paste it in your browser to join" })
    end
    if type(o.Premium) == "string" and o.Premium ~= "" then
        table.insert(list, { Text = "Premium", Icon = "crown", Color = RGB(255, 194, 61), TextColor = screen.S.Tech and RGB(255, 210, 122) or RGB(255, 217, 138), Url = o.Premium, Title = "Premium link copied", Sub = screen.S.Tech and "Premium keys never expire" or "Premium keys never run out" })
    end
    return list
end

---------------------------------------------------------------------
-- Slime key screen: a reacting mascot over a round card
---------------------------------------------------------------------
function UI.KeySlime(screen)
    local o, S, gui = screen.o, screen.S, screen.Gui
    local T = Theme.T
    local vp = ViewportSize()
    local dim = New("Frame", { Name = "Dim", Size = UDim2.fromScale(1, 1), BackgroundColor3 = RGB(19, 21, 27), BackgroundTransparency = 1, Parent = gui })
    Tween(dim, 0.4, { BackgroundTransparency = 0.35 })
    local fake = { S = S, Holder = dim }
    local bd = UI.Backdrop(fake)
    bd.Size = UDim2.fromScale(1, 1)
    Tween(bd, 0.6, { GroupTransparency = 0 })

    local links = KeyLinks(screen)
    local W0 = 460
    local H0 = 66 + 74 + 14 + 100 + 14 + 48 + (#links > 0 and (14 + 42) or 0) + 14 + 16 + 16 + 31 + 20
    local holder = New("Frame", {
        Name = "Card",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 30),
        Size = UDim2.fromOffset(W0, H0),
        BackgroundTransparency = 1,
        Visible = false,
        Parent = gui,
    })
    local fit = math.min(1, (vp.Y - 140) / H0, (vp.X - 24) / W0)
    local scale = New("UIScale", { Scale = fit, Parent = holder })
    local card = New("Frame", { Name = "Body", Size = UDim2.fromScale(1, 1), BackgroundColor3 = RGB(24, 27, 34), Parent = holder }, { Corner(28) })
    Stroke(WHITE, 0.92, 1, card)

    -- close (returns false)
    local close = New("TextButton", { Name = "Close", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 14), Size = UDim2.fromOffset(30, 30), BackgroundTransparency = 1, Text = "", Parent = card }, { Corner("full") })
    Icon("x", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(15, 15), ImageColor3 = RGB(95, 102, 114), Parent = close })
    UI.Hover(close, close, 1, 0.94)
    close.BackgroundColor3 = WHITE

    local content = New("Frame", { Name = "Content", Position = UDim2.fromOffset(30, 66), Size = UDim2.new(1, -60, 1, -86), BackgroundTransparency = 1, Parent = card })
    local form = New("Frame", { Name = "Form", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = content }, { List(14) })
    local y = 0
    local head = New("Frame", { Size = UDim2.new(1, 0, 0, 56), BackgroundTransparency = 1, LayoutOrder = 1, Parent = form })
    Text({ Size = UDim2.new(1, 0, 0, 34), Text = o.Title or "Slime Hub", TextSize = 30, FontFace = S.Title, TextColor3 = T.Text, TextXAlignment = Enum.TextXAlignment.Center, Parent = head })
    Text({ Position = UDim2.fromOffset(0, 37), Size = UDim2.new(1, 0, 0, 18), Text = o.Subtitle or "Paste your key to start farming", TextSize = 14, TextColor3 = T.Label, TextXAlignment = Enum.TextXAlignment.Center, Parent = head })

    local field = New("Frame", { Size = UDim2.new(1, 0, 0, 100), BackgroundTransparency = 1, LayoutOrder = 2, Parent = form })
    Text({ Size = UDim2.new(1, 0, 0, 18), Text = "Your key", TextSize = 14, FontFace = S.Title, TextColor3 = RGB(201, 206, 214), Parent = field })
    local boxBg = New("Frame", { Position = UDim2.fromOffset(0, 26), Size = UDim2.new(1, 0, 0, 52), BackgroundColor3 = RGB(22, 25, 31), Parent = field }, { Corner(26) })
    local boxEdge = Stroke(RGB(43, 49, 60), 0, 2, boxBg)
    Icon("key", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 16, 0.5, 0), Size = UDim2.fromOffset(18, 18), ImageColor3 = RGB(125, 132, 145), Parent = boxBg })
    local box = New("TextBox", {
        Name = "KeyBox",
        Position = UDim2.fromOffset(44, 0),
        Size = UDim2.new(1, -60, 1, 0),
        BackgroundTransparency = 1,
        Text = screen.SavedKey or "",
        PlaceholderText = o.Placeholder or "Paste your key here",
        PlaceholderColor3 = RGB(79, 85, 96),
        TextColor3 = T.Text,
        TextSize = 14,
        FontFace = S.Mono,
        TextXAlignment = Enum.TextXAlignment.Left,
        ClearTextOnFocus = false,
        ClipsDescendants = true,
        Parent = boxBg,
    })
    local note = Text({ Position = UDim2.fromOffset(6, 84), Size = UDim2.new(1, -6, 0, 16), Text = "", TextSize = 12.5, TextColor3 = T.Sub, TextTruncate = Enum.TextTruncate.AtEnd, Parent = field })

    local row1 = New("Frame", { Size = UDim2.new(1, 0, 0, 48), BackgroundTransparency = 1, LayoutOrder = 3, Parent = form })
    local getKey = New("TextButton", { Name = "GetKey", Size = UDim2.new(0.5, -5, 1, 0), BackgroundColor3 = WHITE, BackgroundTransparency = 1, AutoButtonColor = false, Text = "", Parent = row1 }, { Corner("full") })
    Stroke(RGB(54, 60, 71), 0, 1, getKey)
    local gk = New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0, 1), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1, Parent = getKey }, { List(8, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center) })
    Icon("link", { Size = UDim2.fromOffset(17, 17), ImageColor3 = T.Text, LayoutOrder = 1, Parent = gk })
    Text({ Size = UDim2.fromScale(0, 1), AutomaticSize = Enum.AutomaticSize.X, Text = "Get key", TextSize = 16, FontFace = S.Title, TextColor3 = T.Text, LayoutOrder = 2, Parent = gk })
    UI.Hover(getKey, getKey, 1, 0.95)
    UI.Press(getKey)
    local verify = New("TextButton", { Name = "Verify", Position = UDim2.new(0.5, 5, 0, 0), Size = UDim2.new(0.5, -5, 1, 0), BackgroundColor3 = RGB(38, 55, 52), AutoButtonColor = false, Text = "", ClipsDescendants = true, Parent = row1 }, { Corner("full") })
    local vfill = New("Frame", { Name = "Fill", Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE, BorderSizePixel = 0, ClipsDescendants = true, Parent = verify }, { Corner("full") })
    New("UIGradient", { Rotation = 45, Color = ColorSequence.new(T.A, T.B), Parent = vfill })
    local vwave = New("Frame", { Size = UDim2.new(2, 0, 1, 0), BackgroundColor3 = WHITE, BackgroundTransparency = 0.7, BorderSizePixel = 0, Parent = vfill })
    New("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NSK(0, 1), NSK(0.2, 0.3), NSK(1, 1) }), Parent = vwave })
    vwave.Visible = false
    local vtext = Text({ Size = UDim2.fromScale(1, 1), Text = "Verify", TextSize = 16, FontFace = S.Title, TextColor3 = T.Ink, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 2, Parent = verify })
    UI.Press(verify)

    if #links > 0 then
        local row2 = New("Frame", { Size = UDim2.new(1, 0, 0, 42), BackgroundTransparency = 1, LayoutOrder = 4, Parent = form })
        for i, l in ipairs(links) do
            local w = #links == 1 and UDim2.fromScale(1, 1) or UDim2.new(0.5, -5, 1, 0)
            local b = New("TextButton", { Name = l.Text, Position = i == 2 and UDim2.new(0.5, 5, 0, 0) or UDim2.new(), Size = w, BackgroundColor3 = l.Color, BackgroundTransparency = 0.88, AutoButtonColor = false, Text = "", Parent = row2 }, { Corner("full") })
            Stroke(l.Color, 0.62, 1, b)
            local inner = New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0, 1), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1, Parent = b }, { List(8, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center) })
            Icon(l.Icon, { Size = UDim2.fromOffset(16, 16), ImageColor3 = l.TextColor, LayoutOrder = 1, Parent = inner })
            Text({ Size = UDim2.fromScale(0, 1), AutomaticSize = Enum.AutomaticSize.X, Text = l.Text, TextSize = 15, FontFace = S.Title, TextColor3 = l.TextColor, LayoutOrder = 2, Parent = inner })
            UI.Hover(b, b, 0.88, 0.8)
            UI.Press(b)
            KeyOn(screen, b.MouseButton1Click, function()
                KeyCopy(screen, l.Url, l.Title, l.Sub)
            end)
        end
    end
    Text({ Size = UDim2.new(1, 0, 0, 16), Text = o.Note or "Free keys last 6 to 72 hours. Premium never runs out.", TextSize = 12, TextColor3 = RGB(95, 102, 114), TextXAlignment = Enum.TextXAlignment.Center, LayoutOrder = 5, Parent = form })

    -- success view
    local okView = New("Frame", { Name = "Welcome", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, Parent = content })
    Text({ Position = UDim2.fromOffset(0, 10), Size = UDim2.new(1, 0, 0, 38), Text = "Welcome back!", TextSize = 32, FontFace = S.Title, TextColor3 = T.Text, TextXAlignment = Enum.TextXAlignment.Center, Parent = okView })
    local chip = New("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 60), Size = UDim2.fromOffset(0, 34), AutomaticSize = Enum.AutomaticSize.X, Parent = okView }, { Corner("full"), Pad(0, 16, 0, 16) })
    local chipStroke = Stroke(WHITE, 0.6, 1, chip)
    local chipText = Text({ Size = UDim2.fromScale(0, 1), AutomaticSize = Enum.AutomaticSize.X, Text = "", TextSize = 15, FontFace = S.Title, Parent = chip })
    Text({ Position = UDim2.fromOffset(0, 124), Size = UDim2.new(0.6, 0, 0, 20), Text = "Loading " .. (o.Title or "Slime Hub"), TextSize = 15, FontFace = S.Title, TextColor3 = T.Text, Parent = okView })
    Text({ AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 125), Size = UDim2.new(0.4, 0, 0, 18), Text = o.Game or "", TextSize = 13, TextColor3 = T.Label, TextXAlignment = Enum.TextXAlignment.Right, Parent = okView })
    local loadTrack = New("Frame", { Position = UDim2.fromOffset(0, 152), Size = UDim2.new(1, 0, 0, 22), BackgroundColor3 = RGB(38, 43, 53), ClipsDescendants = true, Parent = okView }, { Corner(11) })
    local loadFill = New("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = WHITE, BorderSizePixel = 0, ClipsDescendants = true, Parent = loadTrack }, { Corner(11) })
    New("UIGradient", { Color = ColorSequence.new(T.A, T.B), Parent = loadFill })
    local lw = New("Frame", { Size = UDim2.new(2, 0, 1, 0), BackgroundColor3 = WHITE, BackgroundTransparency = 0.7, BorderSizePixel = 0, Parent = loadFill })
    New("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NSK(0, 1), NSK(0.25, 0.35), NSK(1, 1) }), Parent = lw })
    lw.Visible = false

    -- footer
    local foot = New("Frame", { Name = "Footer", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 30, 1, -20), Size = UDim2.new(1, -60, 0, 31), BackgroundTransparency = 1, Parent = card })
    New("Frame", { Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = RGB(35, 39, 48), BorderSizePixel = 0, Parent = foot })
    Text({ Position = UDim2.fromOffset(0, 14), Size = UDim2.new(1, 0, 0, 16), Text = (o.Title or "Slime Hub") .. " · by " .. SlimeUI.Author, TextSize = 12, TextColor3 = RGB(95, 102, 114), Parent = foot })

    -- the mascot sits on top of the card, with a speech bubble
    local mbox = New("Frame", { Name = "Mascot", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, -58), Size = UDim2.fromOffset(116, 116), BackgroundTransparency = 1, ZIndex = 5, Parent = holder })
    local mscale = New("UIScale", { Parent = mbox })
    local logoImg = UI.Logo(mbox, { Opts = o }, UDim2.fromOffset(104, 104), { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ZIndex = 5 })
    local logoHolder = New("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 5, Parent = mbox })
    logoImg.Parent = logoHolder
    local body = New("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, Parent = logoHolder })
    local m = {
        Root = logoHolder,
        Body = body,
        Eyes = {},
        SetMood = function() end,
        SetColors = function(_, c)
            -- a wrong key tints the logo red
            if logoImg:IsA("ImageLabel") then
                Tween(logoImg, 0.25, { ImageColor3 = c and RGB(255, 150, 150) or WHITE })
            end
        end,
    }
    -- extra faces: sad (brows, tear), happy (^ ^ eyes, open smile, blush)
    local function piece(props, r)
        props.BorderSizePixel = 0
        props.ZIndex = 7
        props.Parent = body
        props.AnchorPoint = props.AnchorPoint or Vector2.new(0.5, 0.5)
        return New("Frame", props, { Corner(r or 0.5, r == nil) })
    end
    local sad = New("Frame", { Name = "Sad", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, ZIndex = 7, Parent = body })
    local happy = New("Frame", { Name = "Happy", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, ZIndex = 7, Parent = body })
    local inkRed = RGB(54, 21, 24)
    for _, d in ipairs({ { 0.38, -20 }, { 0.62, 20 } }) do
        New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(d[1], 0.4), Size = UDim2.fromScale(0.11, 0.035), Rotation = d[2], BackgroundColor3 = inkRed, BorderSizePixel = 0, ZIndex = 7, Parent = sad }, { Corner(0.5, true) })
    end
    local tear = New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.67, 0.54), Size = UDim2.fromScale(0.045, 0.067), BackgroundColor3 = RGB(154, 214, 255), BorderSizePixel = 0, ZIndex = 8, Parent = sad }, { Corner(0.5, true) })
    for _, ex in ipairs({ 0.39, 0.61 }) do
        for _, side in ipairs({ -1, 1 }) do
            New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(ex + side * 0.025, 0.445), Size = UDim2.fromScale(0.07, 0.035), Rotation = side * -45, BackgroundColor3 = T.Ink, BorderSizePixel = 0, ZIndex = 8, Parent = happy }, { Corner(0.5, true) })
        end
        New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(ex == 0.39 and 0.31 or 0.69, 0.54), Size = UDim2.fromScale(0.085, 0.05), BackgroundColor3 = RGB(255, 143, 179), BackgroundTransparency = 0.3, BorderSizePixel = 0, ZIndex = 8, Parent = happy }, { Corner(0.5, true) })
    end
    local grin = New("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.55), Size = UDim2.fromScale(0.2, 0.06), BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 8, Parent = happy })
    New("Frame", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5, 1), Size = UDim2.fromScale(1, 3.3), BackgroundColor3 = T.Ink, BorderSizePixel = 0, ZIndex = 8, Parent = grin }, { Corner(0.5, true) })
    local _ = piece
    local function face(mood)
        local bad, ok = mood == "bad", mood == "ok"
        sad.Visible, happy.Visible = bad, ok
        for _, e in ipairs(m.Eyes) do
            e.Visible = not ok
            e.BackgroundColor3 = bad and inkRed or T.Ink
        end
        m:SetMood((not bad and not ok) and "happy" or nil)
        m:SetColors(bad and { A = RGB(255, 138, 122), B = RGB(255, 107, 107), Ink = inkRed } or nil)
        local shift = mood == "typing" and UDim2.fromOffset(-1, 2) or (mood == "checking" and UDim2.fromOffset(0, -1) or UDim2.new())
        for i, e in ipairs(m.Eyes) do
            Tween(e, 0.25, { Position = UDim2.new(i == 1 and 0.39 or 0.61, shift.X.Offset, 0.44, shift.Y.Offset) })
        end
    end
    local say = New("Frame", { Name = "Say", Position = UDim2.fromOffset(104, 2), Size = UDim2.fromOffset(0, 32), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = WHITE, Visible = false, ZIndex = 9, Parent = mbox }, { Corner(14), Pad(0, 12, 0, 12) })
    local sayGrad = New("UIGradient", { Rotation = 45, Color = ColorSequence.new(T.A, T.B), Parent = say })
    local sayText = Text({ Size = UDim2.fromScale(0, 1), AutomaticSize = Enum.AutomaticSize.X, Text = "Hi! Need a key?", TextSize = 14, FontFace = S.Title, TextColor3 = T.Ink, ZIndex = 10, Parent = say })
    local sayScale = New("UIScale", { Parent = say })
    local function speak(text, bad)
        if sayText.Text ~= text or not say.Visible then
            sayText.Text = text
            say.Visible = true
            sayScale.Scale = 0.6
            Tween(sayScale, 0.45, { Scale = 1 }, Enum.EasingStyle.Back)
        end
        sayGrad.Enabled = not bad
        say.BackgroundColor3 = bad and RGB(255, 107, 107) or WHITE
        sayText.TextColor3 = bad and inkRed or T.Ink
    end

    -- top toast for copied links
    local toast = New("Frame", { Name = "Toast", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, -70), Size = UDim2.fromOffset(380, 60), BackgroundColor3 = RGB(24, 27, 34), Parent = gui }, { Corner("full") })
    Stroke(WHITE, 0.9, 1, toast)
    local tIcon = New("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 11, 0.5, 0), Size = UDim2.fromOffset(38, 38), BackgroundColor3 = WHITE, Parent = toast }, { Corner("full"), New("UIGradient", { Rotation = 45, Color = ColorSequence.new(T.A, T.B) }) })
    Icon("link", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(17, 17), ImageColor3 = T.Ink, Parent = tIcon })
    local tTitle = Text({ Position = UDim2.fromOffset(61, 11), Size = UDim2.new(1, -78, 0, 20), Text = "", TextSize = 15, FontFace = S.Title, TextColor3 = T.Text, Parent = toast })
    local tSub = Text({ Position = UDim2.fromOffset(61, 31), Size = UDim2.new(1, -78, 0, 16), Text = "", TextSize = 12, TextColor3 = T.Label, TextTruncate = Enum.TextTruncate.AtEnd, Parent = toast })
    local toastToken
    function screen.Toast(title, sub)
        tTitle.Text, tSub.Text = title, sub or ""
        local tok = {}
        toastToken = tok
        Tween(toast, 0.5, { Position = UDim2.new(0.5, 0, 0, 28) }, Enum.EasingStyle.Back)
        task.delay(2.6, function()
            if toastToken == tok then
                Tween(toast, 0.35, { Position = UDim2.new(0.5, 0, 0, -70) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
            end
        end)
    end

    -- state
    local phase = "idle"
    local idleLoop
    local function setPhase(p, msg)
        phase = p
        local bad, checking = p == "bad", p == "checking"
        boxEdge.Color = bad and RGB(255, 107, 107) or RGB(43, 49, 60)
        note.Text = bad and msg or "Your key is saved on this device after it checks out."
        note.TextColor3 = bad and RGB(255, 138, 138) or T.Sub
        face(p)
        if idleLoop then
            idleLoop:Cancel()
            idleLoop = nil
        end
        m.Root.Position = UDim2.new()
        if p == "ok" then
            speak("Welcome back!")
        elseif bad then
            speak("Hmm, that one didn't work", true)
            -- shake the card, sad wobble
            local base = card.Position
            task.spawn(function()
                for _, dx in ipairs({ 12, -10, 8, -6, 3, 0 }) do
                    Tween(card, 0.05, { Position = base + UDim2.fromOffset(dx, 0) }, Enum.EasingStyle.Sine)
                    task.wait(0.05)
                end
                card.Position = base
            end)
        elseif checking then
            speak("Checking...")
            idleLoop = Loop(m.Root, 0.28, { Position = UDim2.fromOffset(0, -10) }, Enum.EasingStyle.Quad)
        elseif p == "typing" then
            speak("Ooh, a key!")
            idleLoop = Loop(m.Root, 1.3, { Position = UDim2.fromOffset(0, -3) })
        else
            speak("Hi! Need a key?")
            idleLoop = Loop(m.Root, 1.3, { Position = UDim2.fromOffset(0, -3) })
        end
        -- Verify button: liquid fills up while checking
        if checking then
            vfill.Size = UDim2.fromScale(0, 1)
            Tween(vfill, 1.6, { Size = UDim2.fromScale(0.92, 1) }, Enum.EasingStyle.Quad)
            vtext.Text = "Checking..."
            vtext.TextColor3 = T.Text
        else
            Tween(vfill, 0.3, { Size = UDim2.fromScale(1, 1) })
            vtext.Text = "Verify"
            vtext.TextColor3 = T.Ink
        end
    end

    local function confetti()
        local colors = { T.A, T.B, RGB(255, 194, 61), RGB(255, 111, 177) }
        local spots = { { -80, -60, 10 }, { 70, -70, 12 }, { -110, 10, 8 }, { 110, 0, 9 }, { -50, -100, 7 }, { 40, -105, 8 }, { -130, -40, 6 }, { 130, -40, 7 }, { -20, -120, 6 }, { 95, -95, 7 }, { -95, -85, 6 }, { 20, -70, 5 } }
        for i, c in ipairs(spots) do
            local p = New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(c[3], c[3]), BackgroundColor3 = colors[(i - 1) % 4 + 1], BorderSizePixel = 0, ZIndex = 4, Parent = mbox }, { Corner("full") })
            Tween(p, 0.7, { Position = UDim2.new(0.5, c[1], 0.5, c[2]) }, Enum.EasingStyle.Quad)
            task.delay(0.5, function()
                Tween(p, 0.6, { Position = UDim2.new(0.5, c[1], 0.5, c[2] + 60), BackgroundTransparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
            end)
        end
    end

    local function doVerify()
        if phase == "checking" or phase == "ok" then
            return
        end
        local k = Trim(box.Text)
        if k == "" then
            setPhase("bad", "Paste a key first.")
            return
        end
        setPhase("checking")
        KeyVerify(screen, k, function(ok, msg, network)
            if not ok then
                setPhase("bad", msg or "That key is wrong or ran out. Grab a new one.")
                return
            end
            setPhase("ok")
            -- joy jump + confetti, then the welcome view with a loading bar
            mscale.Scale = 1
            Tween(m.Root, 0.25, { Position = UDim2.fromOffset(0, -24) }, Enum.EasingStyle.Quad)
            task.delay(0.25, function()
                Tween(m.Root, 0.5, { Position = UDim2.new() }, Enum.EasingStyle.Bounce)
            end)
            confetti()
            local i = screen.Info() or {}
            local premium = i.Tier == "premium"
            local _, left = UI.KeyLeft(i)
            local timed = i.ExpiresAt ~= nil or i.Remaining ~= nil
            if premium then
                chipText.Text = timed and ("Premium · " .. left) or "Premium · forever"
            else
                chipText.Text = timed and ("Free · " .. left) or "Key accepted"
            end
            chip.BackgroundColor3 = premium and RGB(255, 194, 61) or T.A
            chip.BackgroundTransparency = 0.88
            chipStroke.Color = premium and RGB(255, 194, 61) or T.A
            chipText.TextColor3 = premium and RGB(255, 217, 138) or T.AText
            form.Visible = false
            okView.Visible = true
            UI.Pop(okView)
            Tween(loadFill, 1.6, { Size = UDim2.fromScale(1, 1) }, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)
            task.delay(2, function()
                Tween(scale, 0.35, { Scale = fit * 0.9 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
                Tween(dim, 0.35, { BackgroundTransparency = 1 })
                Tween(bd, 0.35, { GroupTransparency = 1 })
                for _, d in ipairs(holder:GetDescendants()) do
                    if d:IsA("GuiObject") then
                        Tween(d, 0.3, { BackgroundTransparency = 1 })
                        if d:IsA("TextLabel") or d:IsA("TextBox") then
                            Tween(d, 0.3, { TextTransparency = 1 })
                        elseif d:IsA("ImageLabel") then
                            Tween(d, 0.3, { ImageTransparency = 1 })
                        end
                    elseif d:IsA("UIStroke") then
                        Tween(d, 0.3, { Transparency = 1 })
                    end
                end
                KeyClose(screen, true, 0.3)
            end)
        end)
    end
    KeyOn(screen, verify.MouseButton1Click, doVerify)
    KeyOn(screen, box.FocusLost, function(enter)
        if enter then
            doVerify()
        end
    end)
    KeyOn(screen, box:GetPropertyChangedSignal("Text"), function()
        if phase == "bad" or phase == "idle" or phase == "typing" then
            local want = #box.Text > 0 and "typing" or "idle"
            if phase ~= want then
                setPhase(want)
            end
        end
    end)
    KeyOn(screen, getKey.MouseButton1Click, function()
        KeyCopy(screen, o.Link, "Key link copied", "Open it in your browser and finish the checkpoints")
    end)
    KeyOn(screen, close.MouseButton1Click, function()
        Tween(scale, 0.25, { Scale = fit * 0.9 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        Tween(dim, 0.25, { BackgroundTransparency = 1 })
        Tween(bd, 0.25, { GroupTransparency = 1 })
        holder.Visible = false
        KeyClose(screen, false, 0.2)
    end)

    -- intro: a drop falls, then the card springs up with the mascot
    local drop = New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, -420), Size = UDim2.fromOffset(44, 52), BackgroundColor3 = WHITE, ZIndex = 20, Parent = gui }, { Corner(0.5, true), New("UIGradient", { Rotation = 45, Color = ColorSequence.new(T.A, T.B) }) })
    Tween(drop, 0.6, { Position = UDim2.new(0.5, 0, 0.5, 0) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
    task.delay(0.6, function()
        Tween(drop, 0.2, { Size = UDim2.fromOffset(140, 12), BackgroundTransparency = 1 })
        holder.Visible = true
        scale.Scale = fit * 0.3
        Tween(scale, 0.8, { Scale = fit }, Enum.EasingStyle.Back)
        Tween(holder, 0.8, { Position = UDim2.fromScale(0.5, 0.5) }, Enum.EasingStyle.Back)
        mscale.Scale = 0.2
        task.delay(0.25, function()
            Tween(mscale, 0.7, { Scale = 1 }, Enum.EasingStyle.Elastic)
        end)
        task.delay(0.3, function()
            drop:Destroy()
        end)
        UI.Pop(form)
    end)
    setPhase(screen.SavedMsg and "bad" or "idle", screen.SavedMsg and ("Your saved key didn't work: " .. screen.SavedMsg) or nil)
    SlimeUI._KeyScreen = { Gui = gui, KeyBox = box, Verify = doVerify }
end

---------------------------------------------------------------------
-- Tech key screen: loader, tile build, lock island, length cells, check steps
---------------------------------------------------------------------
function UI.KeyTech(screen)
    local o, S, gui = screen.o, screen.S, screen.Gui
    local T = Theme.T
    local vp = ViewportSize()
    local dim = New("Frame", { Name = "Dim", Size = UDim2.fromScale(1, 1), BackgroundColor3 = RGB(17, 19, 23), BackgroundTransparency = 1, Parent = gui })
    Tween(dim, 0.4, { BackgroundTransparency = 0.3 })
    local bd = UI.Backdrop({ S = S, Holder = dim })
    bd.Size = UDim2.fromScale(1, 1)
    Tween(bd, 0.6, { GroupTransparency = 0 })

    local links = KeyLinks(screen)
    local W0, H0 = 440, 540
    local fit = math.min(1, (vp.Y - 120) / H0, (vp.X - 24) / W0)
    local holder = New("Frame", { Name = "Card", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(W0, H0), BackgroundTransparency = 1, Parent = gui })
    local scale = New("UIScale", { Scale = fit, Parent = holder })
    local card = New("CanvasGroup", { Name = "Body", Size = UDim2.fromScale(1, 1), BackgroundColor3 = RGB(19, 21, 27), GroupTransparency = 1, Parent = holder }, { Corner(18) })
    local edge = Stroke(WHITE, 0, 1, card)
    New("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NSK(0, 0.84), NSK(0.34, 0.95), NSK(1, 0.93) }), Parent = edge })
    local close = New("TextButton", { Name = "Close", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -16, 0, 18), Size = UDim2.fromOffset(28, 28), BackgroundColor3 = WHITE, BackgroundTransparency = 1, Text = "", Parent = card }, { Corner(7) })
    Icon("x", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(14, 14), ImageColor3 = RGB(79, 85, 96), Parent = close })
    UI.Hover(close, close, 1, 0.94)

    local pad = New("Frame", { Name = "Content", Position = UDim2.fromOffset(26, 24), Size = UDim2.new(1, -52, 1, -42), BackgroundTransparency = 1, Parent = card })
    -- header
    local logoSlot = New("Frame", { Size = UDim2.fromOffset(40, 40), BackgroundTransparency = 1, Parent = pad })
    Text({ Position = UDim2.fromOffset(54, 2), Size = UDim2.new(1, -90, 0, 14), Text = string.upper((o.Title or "Slime Hub") .. " / " .. (o.Game or "Key system")), TextSize = 11, FontFace = S.Mono, TextColor3 = RGB(79, 85, 96), Parent = pad })
    local title = Text({ Position = UDim2.fromOffset(54, 16), Size = UDim2.new(1, -90, 0, 28), Text = "Key required", TextSize = 24, FontFace = F(W_SEMI), TextColor3 = T.Text, Parent = pad })

    -- form
    local form = New("Frame", { Name = "Form", Position = UDim2.fromOffset(0, 58), Size = UDim2.new(1, 0, 1, -100), BackgroundTransparency = 1, Parent = pad })
    Text({ Size = UDim2.new(0.6, 0, 0, 14), Text = "ACCESS KEY", TextSize = 11, FontFace = S.Mono, TextColor3 = T.Sub, Parent = form })
    local lenL = Text({ AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.fromOffset(80, 14), Text = "0 / 19", TextSize = 11, FontFace = S.Mono, TextColor3 = RGB(79, 85, 96), TextXAlignment = Enum.TextXAlignment.Right, Parent = form })
    local boxBg = New("Frame", { Position = UDim2.fromOffset(0, 23), Size = UDim2.new(1, 0, 0, 46), BackgroundColor3 = RGB(22, 25, 32), Parent = form }, { Corner(9) })
    local boxEdge = Stroke(WHITE, 0.92, 1, boxBg)
    Text({ Position = UDim2.fromOffset(14, 0), Size = UDim2.fromOffset(12, 46), Text = ">", TextSize = 14, FontFace = S.Mono, TextColor3 = T.A, Parent = boxBg })
    local box = New("TextBox", {
        Name = "KeyBox",
        Position = UDim2.fromOffset(32, 0),
        Size = UDim2.new(1, -46, 1, 0),
        BackgroundTransparency = 1,
        Text = screen.SavedKey or "",
        PlaceholderText = o.Placeholder or "SLIME-XXXX-XXXX-XXX",
        PlaceholderColor3 = RGB(61, 66, 75),
        TextColor3 = T.Text,
        TextSize = 15,
        FontFace = S.Mono,
        TextXAlignment = Enum.TextXAlignment.Left,
        ClearTextOnFocus = false,
        ClipsDescendants = true,
        Parent = boxBg,
    })
    local cellsRow = New("Frame", { Position = UDim2.fromOffset(0, 78), Size = UDim2.new(1, 0, 0, 4), BackgroundTransparency = 1, Parent = form })
    local cells = {}
    for i = 1, 19 do
        cells[i] = New("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new((i - 1) / 19, 0, 1, 0), Size = UDim2.new(1 / 19, -3, 1, 0), BackgroundColor3 = RGB(34, 37, 45), BorderSizePixel = 0, Parent = cellsRow }, { Corner(1) })
    end
    local note = Text({ Position = UDim2.fromOffset(0, 90), Size = UDim2.new(1, 0, 0, 15), Text = "Saved on this device after verifying", TextSize = 11.5, FontFace = S.Mono, TextColor3 = RGB(79, 85, 96), TextTruncate = Enum.TextTruncate.AtEnd, Parent = form })

    local getKey = New("TextButton", { Name = "GetKey", Position = UDim2.fromOffset(0, 119), Size = UDim2.new(0.5, -5, 0, 44), BackgroundColor3 = WHITE, BackgroundTransparency = 1, AutoButtonColor = false, Text = "", Parent = form }, { Corner(10) })
    Stroke(WHITE, 0.9, 1, getKey)
    local gk = New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0, 1), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1, Parent = getKey }, { List(8, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center) })
    Icon("link", { Size = UDim2.fromOffset(15, 15), ImageColor3 = T.Text, LayoutOrder = 1, Parent = gk })
    Text({ Size = UDim2.fromScale(0, 1), AutomaticSize = Enum.AutomaticSize.X, Text = "Get key", TextSize = 13.5, FontFace = F(W_MED), TextColor3 = T.Text, LayoutOrder = 2, Parent = gk })
    UI.Hover(getKey, getKey, 1, 0.955)
    local verify = New("TextButton", { Name = "Verify", Position = UDim2.new(0.5, 5, 0, 119), Size = UDim2.new(0.5, -5, 0, 44), BackgroundColor3 = WHITE, AutoButtonColor = false, Text = "", Parent = form }, { Corner(10) })
    local vgrad = New("UIGradient", { Rotation = 45, Color = ColorSequence.new(T.A, T.B), Parent = verify })
    local vedge = Stroke(T.A, 1, 1, verify)
    local vin = New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0, 1), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1, Parent = verify }, { List(8, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center) })
    local spinner = Icon("loader", { Size = UDim2.fromOffset(14, 14), ImageColor3 = T.AText, Visible = false, LayoutOrder = 1, Parent = vin })
    local vtext = Text({ Size = UDim2.fromScale(0, 1), AutomaticSize = Enum.AutomaticSize.X, Text = "VERIFY", TextSize = 12, FontFace = Font.new(FONT_MONO, W_SEMI), TextColor3 = T.Ink, LayoutOrder = 2, Parent = vin })
    UI.Press(verify)

    -- check steps (shown while checking or after a failed step) and the link row
    local steps = New("Frame", { Name = "Steps", Position = UDim2.fromOffset(0, 177), Size = UDim2.new(1, 0, 0, 120), BackgroundTransparency = 1, Visible = false, Parent = form }, { List(6) })
    local stepRows = {}
    for i, label in ipairs({ "Contact key server", "Match this device", "Check expiry" }) do
        local r = New("Frame", { Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = RGB(24, 27, 34), LayoutOrder = i, Parent = steps }, { Corner(8) })
        local rs = Stroke(WHITE, 0.95, 1, r)
        local badge = New("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 10, 0.5, 0), Size = UDim2.fromOffset(36, 18), BackgroundColor3 = WHITE, BackgroundTransparency = 0.96, Parent = r }, { Corner(4) })
        local bt = Text({ Size = UDim2.fromScale(1, 1), Text = "--", TextSize = 11, FontFace = S.Mono, TextColor3 = RGB(79, 85, 96), TextXAlignment = Enum.TextXAlignment.Center, Parent = badge })
        Text({ Position = UDim2.fromOffset(56, 0), Size = UDim2.new(1, -66, 1, 0), Text = label, TextSize = 11.5, FontFace = S.Mono, TextColor3 = RGB(199, 204, 212), Parent = r })
        stepRows[i] = { Row = r, Stroke = rs, Badge = badge, Text = bt }
    end
    local linkRow = New("Frame", { Name = "Links", Position = UDim2.fromOffset(0, 177), Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1, Visible = #links > 0, Parent = form })
    for i, l in ipairs(links) do
        local b = New("TextButton", { Name = l.Text, Position = i == 2 and UDim2.new(0.5, 5, 0, 0) or UDim2.new(), Size = #links == 1 and UDim2.fromScale(1, 1) or UDim2.new(0.5, -5, 1, 0), BackgroundColor3 = l.Color, BackgroundTransparency = 1, AutoButtonColor = false, Text = "", Parent = linkRow }, { Corner(9) })
        Stroke(l.Color, 0.6, 1, b)
        local inner = New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0, 1), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1, Parent = b }, { List(8, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center) })
        Icon(l.Icon, { Size = UDim2.fromOffset(15, 15), ImageColor3 = l.TextColor, LayoutOrder = 1, Parent = inner })
        Text({ Size = UDim2.fromScale(0, 1), AutomaticSize = Enum.AutomaticSize.X, Text = l.Text, TextSize = 13, FontFace = F(W_MED), TextColor3 = l.TextColor, LayoutOrder = 2, Parent = inner })
        UI.Hover(b, b, 1, 0.9)
        KeyOn(screen, b.MouseButton1Click, function()
            KeyCopy(screen, l.Url, l.Title, l.Sub)
        end)
    end

    -- granted view
    local okView = New("Frame", { Name = "Granted", Position = UDim2.fromOffset(0, 58), Size = UDim2.new(1, 0, 1, -100), BackgroundTransparency = 1, Visible = false, Parent = pad })
    local okBox = New("Frame", { Position = UDim2.fromOffset(0, 40), Size = UDim2.fromOffset(44, 44), BackgroundColor3 = WHITE, Parent = okView }, { Corner(12), New("UIGradient", { Rotation = 45, Color = ColorSequence.new(T.A, T.B) }) })
    Icon("check", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(22, 22), ImageColor3 = T.Ink, Parent = okBox })
    local grant = Text({ Position = UDim2.fromOffset(58, 40), Size = UDim2.new(1, -58, 0, 44), Text = "ACCESS GRANTED", TextSize = 24, FontFace = Font.new(FONT_MONO, W_SEMI), TextColor3 = T.AText, Parent = okView })
    local chipVals = {}
    for i, name in ipairs({ "TIER", "EXPIRES", "DEVICE" }) do
        local c = New("Frame", { Position = UDim2.new((i - 1) / 3, (i - 1) * 3, 0, 104), Size = UDim2.new(1 / 3, -6, 0, 54), BackgroundColor3 = RGB(24, 27, 34), Parent = okView }, { Corner(10) })
        Stroke(WHITE, 0.94, 1, c)
        Text({ Position = UDim2.fromOffset(12, 10), Size = UDim2.new(1, -24, 0, 14), Text = name, TextSize = 11, FontFace = S.Mono, TextColor3 = T.Sub, Parent = c })
        chipVals[i] = Text({ Position = UDim2.fromOffset(12, 29), Size = UDim2.new(1, -24, 0, 16), Text = "", TextSize = 14, FontFace = S.Mono, TextColor3 = T.Text, Parent = c })
    end
    Text({ Position = UDim2.fromOffset(0, 176), Size = UDim2.new(0.7, 0, 0, 14), Text = string.upper("Loading " .. (o.Title or "Slime Hub")), TextSize = 11, FontFace = S.Mono, TextColor3 = T.Sub, Parent = okView })
    local loadPct = Text({ AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 176), Size = UDim2.fromOffset(60, 14), Text = "0%", TextSize = 11, FontFace = S.Mono, TextColor3 = T.Sub, TextXAlignment = Enum.TextXAlignment.Right, Parent = okView })
    local loadRow = New("Frame", { Position = UDim2.fromOffset(0, 198), Size = UDim2.new(1, 0, 0, 8), BackgroundTransparency = 1, Parent = okView })
    local loadSegs = {}
    for i = 1, 24 do
        loadSegs[i] = New("Frame", { Position = UDim2.new((i - 1) / 24, 0, 0, 0), Size = UDim2.new(1 / 24, -3, 1, 0), BackgroundColor3 = RGB(38, 42, 50), BorderSizePixel = 0, Parent = loadRow }, { Corner(2) })
    end

    -- footer
    local foot = New("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, 0), Size = UDim2.new(1, 0, 0, 27), BackgroundTransparency = 1, Parent = pad })
    New("Frame", { Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = WHITE, BackgroundTransparency = 0.95, BorderSizePixel = 0, Parent = foot })
    Text({ Position = UDim2.fromOffset(0, 12), Size = UDim2.new(1, 0, 0, 14), Text = "BY " .. string.upper(SlimeUI.Author), TextSize = 11, FontFace = S.Mono, TextColor3 = RGB(79, 85, 96), Parent = foot })

    -- lock island at the top: LOCKED / VERIFYING / DENIED / UNLOCKED, and toasts
    local isl = New("Frame", { Name = "Lock", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 28), Size = UDim2.fromOffset(16, 42), BackgroundColor3 = RGB(19, 21, 27), ClipsDescendants = true, Visible = false, Parent = gui }, { Corner("full") })
    local islEdge = Stroke(WHITE, 0.88, 1, isl)
    local lockView = New("CanvasGroup", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = isl })
    local lockBox = New("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 12, 0.5, 0), Size = UDim2.fromOffset(24, 24), BackgroundColor3 = RGB(34, 37, 45), Parent = lockView }, { Corner(7) })
    local lockGrad = New("UIGradient", { Rotation = 45, Color = ColorSequence.new(T.A, T.B), Enabled = false, Parent = lockBox })
    local lockIcon = Icon("lock", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(14, 14), ImageColor3 = RGB(161, 167, 179), Parent = lockBox })
    Text({ Position = UDim2.fromOffset(46, 0), Size = UDim2.fromOffset(120, 42), Text = o.Title or "Slime Hub", TextSize = 14, FontFace = F(W_SEMI), TextColor3 = T.Text, Parent = lockView })
    local lockLabel = Text({ Position = UDim2.fromOffset(46 + TextWidth(o.Title or "Slime Hub", 14, "semi") + 10, 0), Size = UDim2.fromOffset(120, 42), Text = "LOCKED", TextSize = 11, FontFace = S.Mono, TextColor3 = RGB(161, 167, 179), Parent = lockView })
    local toastView = New("CanvasGroup", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, GroupTransparency = 1, Parent = isl })
    local tIcon = New("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 12, 0.5, 0), Size = UDim2.fromOffset(34, 34), BackgroundColor3 = WHITE, Parent = toastView }, { Corner(10), New("UIGradient", { Rotation = 45, Color = ColorSequence.new(T.A, T.B) }) })
    Icon("link", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(16, 16), ImageColor3 = T.Ink, Parent = tIcon })
    local tTitle = Text({ Position = UDim2.fromOffset(60, 12), Size = UDim2.new(1, -140, 0, 18), Text = "", TextSize = 14, FontFace = F(W_SEMI), TextColor3 = T.Text, Parent = toastView })
    local tSub = Text({ Position = UDim2.fromOffset(60, 32), Size = UDim2.new(1, -140, 0, 14), Text = "", TextSize = 11, FontFace = S.Mono, TextColor3 = RGB(161, 167, 179), TextTruncate = Enum.TextTruncate.AtEnd, Parent = toastView })
    local dTrack = New("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -16, 0.5, 0), Size = UDim2.fromOffset(52, 3), BackgroundColor3 = RGB(38, 42, 50), ClipsDescendants = true, Parent = toastView }, { Corner(2) })
    local drain = New("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE, BorderSizePixel = 0, Parent = dTrack }, { New("UIGradient", { Color = ColorSequence.new(T.A, T.B) }) })
    local lockState = "LOCKED"
    local function lockW()
        return lockState == "UNLOCKED" and 290 or 260
    end
    local function paintLock()
        local ok, bad = lockState == "UNLOCKED", lockState == "DENIED"
        lockLabel.Text = lockState
        islEdge.Color = ok and T.A or (bad and RGB(255, 107, 107) or WHITE)
        islEdge.Transparency = (ok or bad) and 0.6 or 0.88
        lockGrad.Enabled = ok
        lockBox.BackgroundColor3 = ok and WHITE or (bad and RGB(255, 107, 107) or RGB(34, 37, 45))
        lockBox.BackgroundTransparency = bad and 0.85 or 0
        lockIcon.Image = GetIcon(ok and "unlock" or "lock") or lockIcon.Image
        lockIcon.ImageColor3 = ok and T.Ink or (bad and RGB(255, 138, 138) or RGB(161, 167, 179))
        lockLabel.TextColor3 = ok and T.AText or (bad and RGB(255, 138, 138) or RGB(161, 167, 179))
    end
    local function setLock(s)
        lockState = s
        paintLock()
        if isl.Visible and toastView.GroupTransparency > 0.5 then
            Tween(isl, 0.55, { Size = UDim2.fromOffset(lockW(), 42) }, Enum.EasingStyle.Back)
        end
    end
    local toastToken
    function screen.Toast(t1, t2)
        tTitle.Text, tSub.Text = t1, t2 or ""
        local tok = {}
        toastToken = tok
        Tween(lockView, 0.15, { GroupTransparency = 1 })
        Tween(toastView, 0.3, { GroupTransparency = 0 })
        Tween(isl, 0.55, { Size = UDim2.fromOffset(400, 62) }, Enum.EasingStyle.Back)
        drain.Size = UDim2.fromScale(1, 1)
        Tween(drain, 2.6, { Size = UDim2.fromScale(0, 1) }, Enum.EasingStyle.Linear)
        task.delay(2.6, function()
            if toastToken == tok then
                Tween(toastView, 0.15, { GroupTransparency = 1 })
                Tween(lockView, 0.3, { GroupTransparency = 0 })
                Tween(isl, 0.55, { Size = UDim2.fromOffset(lockW(), 42) }, Enum.EasingStyle.Back)
            end
        end)
    end

    local phase = "idle"
    local function paintCells()
        local n = math.min(19, #box.Text)
        lenL.Text = n .. " / 19"
        lenL.TextColor3 = n >= 15 and T.AText or RGB(79, 85, 96)
        for i, c in ipairs(cells) do
            local on = i <= n
            local col = on and (phase == "bad" and RGB(255, 107, 107) or T.A) or RGB(34, 37, 45)
            if on and c:GetAttribute("On") ~= true then
                c.Size = UDim2.new(1 / 19, -3, 0.2, 0)
                Tween(c, 0.4, { Size = UDim2.new(1 / 19, -3, 1, 0) }, Enum.EasingStyle.Back)
            end
            c:SetAttribute("On", on)
            Tween(c, 0.2, { BackgroundColor3 = col })
        end
    end
    local function step(i, state)
        local r = stepRows[i]
        local look = {
            ok = { "OK", T.A, 0.88, T.AText, T.A, 0.6 },
            err = { "ERR", RGB(255, 107, 107), 0.86, RGB(255, 138, 138), RGB(255, 107, 107), 0.6 },
            run = { "···", RGB(34, 211, 238), 0.88, RGB(127, 231, 247), RGB(34, 211, 238), 0.65 },
            idle = { "--", WHITE, 0.96, RGB(79, 85, 96), WHITE, 0.95 },
        }
        local l = look[state]
        r.Text.Text = l[1]
        r.Badge.BackgroundColor3 = l[2]
        r.Badge.BackgroundTransparency = l[3]
        r.Text.TextColor3 = l[4]
        r.Stroke.Color = l[5]
        r.Stroke.Transparency = l[6]
    end
    local function setPhase(p, msg)
        phase = p
        local bad, checking = p == "bad", p == "checking"
        boxEdge.Color = bad and RGB(255, 107, 107) or WHITE
        boxEdge.Transparency = bad and 0.3 or 0.92
        note.Text = bad and msg or "Saved on this device after verifying"
        note.TextColor3 = bad and RGB(255, 138, 138) or RGB(79, 85, 96)
        vgrad.Enabled = not checking
        verify.BackgroundColor3 = checking and T.A or WHITE
        verify.BackgroundTransparency = checking and 0.9 or 0
        vedge.Transparency = checking and 0.65 or 1
        vtext.Text = checking and "VERIFYING" or "VERIFY"
        vtext.TextColor3 = checking and T.AText or T.Ink
        spinner.Visible = checking
        setLock(p == "ok" and "UNLOCKED" or (bad and "DENIED" or (checking and "VERIFYING" or "LOCKED")))
        paintCells()
        if bad then
            local base = holder.Position
            task.spawn(function()
                for _, dx in ipairs({ 10, -8, 6, -4, 2, 0 }) do
                    Tween(holder, 0.05, { Position = base + UDim2.fromOffset(dx, 0) }, Enum.EasingStyle.Sine)
                    task.wait(0.05)
                end
                holder.Position = base
            end)
        end
    end
    local spin = Scroll(spinner, 0.8, { Rotation = 360 })
    local _ = spin

    local function doVerify()
        if phase == "checking" or phase == "ok" then
            return
        end
        local k = Trim(box.Text)
        if k == "" then
            steps.Visible, linkRow.Visible = false, #links > 0
            setPhase("bad", "Paste a key first")
            return
        end
        setPhase("checking")
        steps.Visible, linkRow.Visible = true, false
        for i = 1, 3 do
            step(i, i == 1 and "run" or "idle")
        end
        local shown = 1
        local token = {}
        screen.StepToken = token
        task.spawn(function()
            while phase == "checking" and screen.StepToken == token and shown < 3 do
                task.wait(0.42)
                if phase ~= "checking" or screen.StepToken ~= token then
                    break
                end
                step(shown, "ok")
                shown += 1
                step(shown, "run")
            end
        end)
        KeyVerify(screen, k, function(ok, msg, network)
            screen.StepToken = nil
            if not ok then
                local at = network and 1 or 3
                for i = 1, 3 do
                    step(i, i < at and "ok" or (i == at and "err" or "idle"))
                end
                setPhase("bad", msg or "This key is not valid or has expired")
                return
            end
            for i = 1, 3 do
                step(i, "ok")
            end
            task.wait(0.25)
            setPhase("ok")
            local i = screen.Info() or {}
            local premium = i.Tier == "premium"
            local _, left = UI.KeyLeft(i)
            chipVals[1].Text = premium and "Premium" or "Free"
            chipVals[1].TextColor3 = premium and RGB(255, 210, 122) or T.AText
            chipVals[2].Text = (i.ExpiresAt or i.Remaining) and string.gsub(left, " left", "") or "Never"
            chipVals[3].Text = "Bound"
            form.Visible = false
            okView.Visible = true
            UI.Scramble(title, "Unlocked", 0.4)
            UI.Scramble(grant, "ACCESS GRANTED", 0.45)
            okBox.Size = UDim2.fromOffset(10, 10)
            Tween(okBox, 0.45, { Size = UDim2.fromOffset(44, 44) }, Enum.EasingStyle.Back)
            task.spawn(function()
                for p = 0, 100, 4 do
                    loadPct.Text = p .. "%"
                    local lit = math.floor(p / 100 * 24 + 0.5)
                    for s = 1, 24 do
                        loadSegs[s].BackgroundColor3 = s <= lit and T.A or RGB(38, 42, 50)
                    end
                    task.wait(0.06)
                end
                task.wait(0.3)
                -- close: the card collapses into a line and fades
                Tween(holder, 0.25, { Size = UDim2.fromOffset(W0, 3) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
                Tween(card, 0.3, { GroupTransparency = 1 })
                Tween(dim, 0.35, { BackgroundTransparency = 1 })
                Tween(bd, 0.35, { GroupTransparency = 1 })
                Tween(isl, 0.3, { Size = UDim2.fromOffset(16, 42) })
                task.delay(0.3, function()
                    isl.Visible = false
                end)
                KeyClose(screen, true, 0.35)
            end)
        end)
    end
    KeyOn(screen, verify.MouseButton1Click, doVerify)
    KeyOn(screen, box.FocusLost, function(enter)
        if enter then
            doVerify()
        end
    end)
    KeyOn(screen, box:GetPropertyChangedSignal("Text"), function()
        local up = string.upper(box.Text)
        if up ~= box.Text then
            box.Text = up
            return
        end
        if phase == "bad" then
            phase = "idle"
            steps.Visible, linkRow.Visible = false, #links > 0
            setPhase("idle")
        else
            paintCells()
        end
    end)
    KeyOn(screen, getKey.MouseButton1Click, function()
        KeyCopy(screen, o.Link, "Key link copied", "Open it in your browser, finish the checkpoints")
    end)
    KeyOn(screen, close.MouseButton1Click, function()
        Tween(card, 0.2, { GroupTransparency = 1 })
        Tween(dim, 0.25, { BackgroundTransparency = 1 })
        Tween(bd, 0.25, { GroupTransparency = 1 })
        isl.Visible = false
        KeyClose(screen, false, 0.2)
    end)

    -- intro: loader, logo flies into the header, tiles build the card, the lock island extends
    local loader = New("CanvasGroup", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0.5, 28), Size = UDim2.fromOffset(300, 70), BackgroundTransparency = 1, GroupTransparency = 1, ZIndex = 20, Parent = gui })
    Text({ Size = UDim2.new(1, 0, 0, 24), Text = o.Title or "Slime Hub", TextSize = 20, FontFace = F(W_SEMI), TextColor3 = T.Text, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 21, Parent = loader })
    local ltrack = New("Frame", { Position = UDim2.fromOffset(0, 36), Size = UDim2.new(1, 0, 0, 2), BackgroundColor3 = RGB(34, 37, 45), BorderSizePixel = 0, ZIndex = 21, Parent = loader })
    local lbar = New("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = WHITE, BorderSizePixel = 0, ZIndex = 22, Parent = ltrack }, { New("UIGradient", { Color = ColorSequence.new(T.A, T.B) }) })
    local lmsg = Text({ Position = UDim2.fromOffset(0, 46), Size = UDim2.new(1, -50, 0, 14), Text = "STARTING", TextSize = 11, FontFace = S.Mono, TextColor3 = T.Sub, ZIndex = 21, Parent = loader })
    local lpct = Text({ AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 46), Size = UDim2.fromOffset(50, 14), Text = "0%", TextSize = 11, FontFace = S.Mono, TextColor3 = T.Sub, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 21, Parent = loader })
    Tween(loader, 0.45, { GroupTransparency = 0, Position = UDim2.new(0.5, 0, 0.5, 20) })
    local logo = { Root = UI.Logo(gui, { Opts = o }, UDim2.fromOffset(72, 72), { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, -30), ZIndex = 22 }) }
    task.spawn(function()
        local p = 0
        local msgs = { "STARTING", "READING SAVED KEY", "CONNECTING", "READY" }
        while p < 100 do
            p = math.min(100, p + 2 + math.random(0, 2))
            lbar.Size = UDim2.fromScale(p / 100, 1)
            lpct.Text = p .. "%"
            lmsg.Text = msgs[math.min(4, math.floor(p / 26) + 1)]
            if p >= 100 then
                lpct.TextColor3 = T.AText
            end
            task.wait(0.022)
        end
    end)
    task.delay(1.15, function()
        Tween(loader, 0.3, { GroupTransparency = 1, Position = UDim2.new(0.5, 0, 0.5, 14) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        local s = fit
        local cx, cy = gui.AbsoluteSize.X / 2, gui.AbsoluteSize.Y / 2
        local lx, ly = cx - W0 * s / 2 + (26 + 20) * s, cy - H0 * s / 2 + (24 + 20) * s
        Tween(logo.Root, 0.75, { Position = UDim2.fromOffset(lx, ly), Size = UDim2.fromOffset(40 * s, 40 * s) }, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut)
        local grid = New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(W0 * s, H0 * s), BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 15, Parent = gui }, { Corner(18 * s) })
        for r = 0, 8 do
            for c = 0, 7 do
                local tile = New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale((c + 0.5) / 8, (r + 0.5) / 9), Size = UDim2.new(1 / 8, -1, 1 / 9, -1), BackgroundColor3 = T.A, BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 15, Parent = grid })
                local sc = New("UIScale", { Scale = 0.5, Parent = tile })
                task.delay((c + r) * 0.034, function()
                    Tween(sc, 0.5, { Scale = 1 }, Enum.EasingStyle.Quint)
                    Tween(tile, 0.22, { BackgroundTransparency = 0.45 })
                    task.delay(0.25, function()
                        Tween(tile, 0.3, { BackgroundColor3 = RGB(22, 25, 32), BackgroundTransparency = 0 })
                    end)
                end)
            end
        end
        task.delay(0.85, function()
            card.GroupTransparency = 0
            logo.Root.Parent = logoSlot
            logo.Root.AnchorPoint = Vector2.new(0, 0)
            logo.Root.Position = UDim2.new()
            logo.Root.Size = UDim2.fromOffset(40, 40)
            UI.Scramble(title, "Key required", 0.42)
            for _, tile in ipairs(grid:GetChildren()) do
                if tile:IsA("Frame") then
                    Tween(tile, 0.45, { BackgroundTransparency = 1 })
                end
            end
            task.delay(0.5, function()
                grid:Destroy()
                loader:Destroy()
            end)
        end)
        task.delay(1.45, function()
            -- the lock island extends from a thin line
            isl.Visible = true
            isl.Size = UDim2.fromOffset(16, 17)
            Tween(isl, 0.55, { Size = UDim2.fromOffset(lockW(), 42) }, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut)
        end)
    end)
    setPhase(screen.SavedMsg and "bad" or "idle", screen.SavedMsg and ("Saved key failed: " .. screen.SavedMsg) or nil)
    SlimeUI._KeyScreen = { Gui = gui, KeyBox = box, Verify = doVerify }
end
