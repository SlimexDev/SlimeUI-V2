---------------------------------------------------------------------
-- Helpers
---------------------------------------------------------------------
local function New(class, props, children)
    local obj = Instance.new(class)
    local parent
    for k, v in pairs(props or {}) do
        if k == "Parent" then
            parent = v
        else
            obj[k] = v
        end
    end
    for _, child in ipairs(children or {}) do
        child.Parent = obj
    end
    if parent then
        obj.Parent = parent
    end
    return obj
end

-- Corner(12) = 12 px, Corner("full") = pill / circle, Corner(0.5, true) = 50 % of the short side
local function Corner(r, scale)
    if r == "full" then
        return New("UICorner", { CornerRadius = UDim.new(1, 0) })
    end
    if scale then
        return New("UICorner", { CornerRadius = UDim.new(r, 0) })
    end
    return New("UICorner", { CornerRadius = UDim.new(0, r) })
end

local function Stroke(color, transparency, thickness, parent)
    return New("UIStroke", {
        Color = color or WHITE,
        Transparency = transparency or 0,
        Thickness = thickness or 1,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Parent = parent,
    })
end

local function Pad(t, r, b, l)
    return New("UIPadding", {
        PaddingTop = UDim.new(0, t or 0),
        PaddingRight = UDim.new(0, r or 0),
        PaddingBottom = UDim.new(0, b or 0),
        PaddingLeft = UDim.new(0, l or 0),
    })
end

local function List(padding, direction, halign, valign)
    return New("UIListLayout", {
        Padding = UDim.new(0, padding or 0),
        FillDirection = direction or Enum.FillDirection.Vertical,
        HorizontalAlignment = halign or Enum.HorizontalAlignment.Left,
        VerticalAlignment = valign or Enum.VerticalAlignment.Top,
        SortOrder = Enum.SortOrder.LayoutOrder,
    })
end

local function Tween(obj, time, props, style, direction)
    local t = TweenService:Create(obj, TweenInfo.new(time, style or Enum.EasingStyle.Quint, direction or Enum.EasingDirection.Out), props)
    t:Play()
    return t
end

-- Back and forth forever (bobbing, pulsing)
local function Loop(obj, time, props, style)
    local t = TweenService:Create(obj, TweenInfo.new(time, style or Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), props)
    t:Play()
    return t
end

-- One way forever (scrolling waves, moving grids)
local function Scroll(obj, time, props)
    local t = TweenService:Create(obj, TweenInfo.new(time, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1, false), props)
    t:Play()
    return t
end

local function Text(props, children)
    props.BackgroundTransparency = 1
    props.FontFace = props.FontFace or F(W_REG)
    props.TextSize = props.TextSize or 14
    props.TextXAlignment = props.TextXAlignment or Enum.TextXAlignment.Left
    return New("TextLabel", props, children)
end

local function Icon(name, props)
    props.BackgroundTransparency = 1
    props.Image = GetIcon(name) or ""
    props.ScaleType = Enum.ScaleType.Fit
    return New("ImageLabel", props)
end

local function Trim(s)
    s = tostring(s or "")
    s = (string.gsub(s, "^%s+", ""))
    return (string.gsub(s, "%s+$", ""))
end

local function ViewportSize()
    local cam = workspace.CurrentCamera
    return cam and cam.ViewportSize or Vector2.new(1280, 720)
end

local function IsTouch()
    return UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
end

local function IsClick(input)
    return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end

local function IsMove(input)
    return input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch
end

-- Width of a text in pixels: kind = "round" (Fredoka), "mono", "bold", "semi", else body
local function TextWidth(text, size, kind)
    local font = (kind == "round" and Enum.Font.FredokaOne)
        or (kind == "mono" and Enum.Font.RobotoMono)
        or (kind == "bold" and Enum.Font.BuilderSansBold)
        or (kind == "semi" and Enum.Font.BuilderSansBold)
        or Enum.Font.BuilderSansMedium
    local ok, v = pcall(function()
        return TextService:GetTextSize(tostring(text), size, font, Vector2.new(4000, 400)).X
    end)
    return math.ceil(ok and v or #tostring(text) * size * 0.55)
end

-- 352 -> "352", 12500 -> "12,500"; "short": 2540000 -> "2.54M", 75000 -> "75K"
local function FormatNumber(v, mode)
    v = tonumber(v) or 0
    local a = math.abs(v)
    if mode == "short" or (mode == nil and a >= 100000) then
        if a >= 1e9 then
            return string.format("%.2fB", v / 1e9)
        elseif a >= 1e7 then
            return string.format("%.1fM", v / 1e6)
        elseif a >= 1e6 then
            return string.format("%.2fM", v / 1e6)
        elseif a >= 1e4 then
            return string.format("%.0fK", v / 1e3)
        elseif a >= 1e3 then
            return string.format("%.1fK", v / 1e3)
        end
        return tostring(math.floor(v + 0.5))
    end
    local s = tostring(math.floor(v + 0.5))
    local k
    repeat
        s, k = string.gsub(s, "^(-?%d+)(%d%d%d)", "%1,%2")
    until k == 0
    return s
end

local function GuiParent()
    local ok, hui = pcall(function()
        return gethui and gethui()
    end)
    if ok and typeof(hui) == "Instance" and not hui:IsA("ScreenGui") then
        return hui
    end
    local ok2, core = pcall(function()
        return game:GetService("CoreGui")
    end)
    if ok2 and core then
        local can = pcall(function()
            local probe = Instance.new("Folder")
            probe.Parent = core
            probe:Destroy()
        end)
        if can then
            return core
        end
    end
    return LocalPlayer:WaitForChild("PlayerGui")
end

local function NewScreenGui(name, order)
    local gui = New("ScreenGui", {
        Name = name,
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        DisplayOrder = order,
    })
    pcall(function()
        if syn and syn.protect_gui then
            syn.protect_gui(gui)
        end
    end)
    gui.Parent = GuiParent()
    return gui
end

local function EnsureFolder(path)
    if typeof(makefolder) ~= "function" or typeof(isfolder) ~= "function" then
        return
    end
    local acc = ""
    for part in string.gmatch(path, "[^/]+") do
        acc = acc == "" and part or (acc .. "/" .. part)
        pcall(function()
            if not isfolder(acc) then
                makefolder(acc)
            end
        end)
    end
end

local function ReadJSON(path)
    local ok, data = pcall(function()
        if typeof(isfile) ~= "function" or not isfile(path) then
            return nil
        end
        return HttpService:JSONDecode(readfile(path))
    end)
    return ok and type(data) == "table" and data or nil
end

local function WriteJSON(path, data)
    return (pcall(function()
        local folder = string.match(path, "^(.*)/[^/]+$")
        if folder then
            EnsureFolder(folder)
        end
        writefile(path, HttpService:JSONEncode(data))
    end))
end

-- Object returned when the key screen is closed: any field is a function that returns it again,
-- so `Window:Tab(...)` and friends never error in scripts that forget to check.
local Null
Null = setmetatable({}, {
    __index = function()
        return function()
            return Null
        end
    end,
})
