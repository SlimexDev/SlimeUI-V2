---------------------------------------------------------------------
-- Styles, palettes and the theme engine
-- Two looks: Slime (round, bubbly, Fredoka titles) and Tech (sharp, hairlines, mono labels).
-- A palette only changes the accent (A -> B gradient, Ink on top of it, AText for accent text).
---------------------------------------------------------------------
local Styles = {
    Slime = {
        Name = "Slime",
        Tech = false,
        Size = Vector2.new(960, 620),
        SideW = 228,
        TabH = 42,
        TabGap = 6,
        R = { Window = 26, Card = 22, Tile = 20, Tab = 21, Search = 19, Button = 17, Field = 12, Menu = 18, Chip = 13 },
        Title = Font.new(FONT_ROUND, W_BOLD),
        Mono = Font.new(FONT_MONO, W_MED),
        C = {
            Window = RGB(12, 14, 18),
            Sidebar = RGB(10, 12, 15),
            SideLine = RGB(23, 26, 32),
            Card = RGB(17, 20, 26),
            CardLine = RGB(27, 31, 38),
            RowLine = RGB(26, 30, 37),
            Field = RGB(18, 21, 27),
            FieldLine = RGB(29, 33, 41),
            Inset = RGB(11, 13, 17),
            Track = RGB(26, 30, 37),
            Off = RGB(35, 40, 49),
            OffLine = RGB(35, 40, 49),
            KnobOff = RGB(201, 206, 214),
            Knob = RGB(238, 240, 243),
            Text = RGB(238, 240, 243),
            Label = RGB(154, 161, 172),
            Sub = RGB(125, 132, 145),
            Faint = RGB(95, 102, 114),
            Border = RGB(36, 41, 50),
            Chip = RGB(26, 30, 37),
            Menu = RGB(16, 19, 24),
            MenuLine = RGB(36, 41, 50),
            MenuSel = RGB(24, 28, 35),
            Island = RGB(12, 14, 18),
            IdleBg = RGB(20, 23, 29),
        },
    },
    Tech = {
        Name = "Tech",
        Tech = true,
        Size = Vector2.new(960, 620),
        SideW = 232,
        TabH = 38,
        TabGap = 4,
        R = { Window = 18, Card = 14, Tile = 14, Tab = 10, Search = 10, Button = 9, Field = 8, Menu = 12, Chip = 6 },
        Title = Font.new(FONT_BODY, W_SEMI),
        Mono = Font.new(FONT_MONO, W_MED),
        C = {
            Window = RGB(7, 8, 11),
            Sidebar = RGB(9, 10, 13),
            SideLine = RGB(24, 25, 28),
            Card = RGB(12, 14, 18),
            CardLine = RGB(27, 29, 33),
            RowLine = RGB(24, 26, 30),
            Field = RGB(13, 15, 19),
            FieldLine = RGB(31, 33, 37),
            Inset = RGB(7, 8, 11),
            Track = RGB(26, 29, 34),
            Off = RGB(19, 21, 26),
            OffLine = RGB(38, 40, 45),
            KnobOff = RGB(139, 145, 156),
            Knob = RGB(242, 244, 247),
            Text = RGB(242, 244, 247),
            Label = RGB(161, 167, 179),
            Sub = RGB(122, 129, 141),
            Faint = RGB(79, 85, 96),
            Border = RGB(34, 36, 40),
            Chip = RGB(22, 24, 29),
            Menu = RGB(12, 14, 18),
            MenuLine = RGB(36, 41, 50),
            MenuSel = RGB(20, 23, 28),
            Island = RGB(7, 8, 11),
            IdleBg = RGB(13, 15, 19),
        },
    },
}
SlimeUI.Styles = Styles

SlimeUI.Palettes = {
    Slime = {
        Order = { "Slime", "Berry", "Honey", "Ocean" },
        Slime = { A = RGB(61, 220, 151), B = RGB(34, 211, 238), Ink = RGB(3, 20, 14), Text = RGB(116, 240, 189) },
        Berry = { A = RGB(255, 111, 177), B = RGB(176, 123, 255), Ink = RGB(42, 6, 24), Text = RGB(255, 163, 207) },
        Honey = { A = RGB(255, 194, 61), B = RGB(255, 138, 61), Ink = RGB(42, 21, 0), Text = RGB(255, 217, 138) },
        Ocean = { A = RGB(79, 184, 255), B = RGB(87, 227, 224), Ink = RGB(3, 24, 42), Text = RGB(154, 214, 255) },
    },
    Tech = {
        Order = { "Matrix", "Ember", "Neon", "Ice" },
        Matrix = { A = RGB(61, 220, 151), B = RGB(34, 211, 238), Ink = RGB(3, 20, 14), Text = RGB(116, 240, 189) },
        Ember = { A = RGB(255, 138, 61), B = RGB(255, 207, 90), Ink = RGB(28, 12, 2), Text = RGB(255, 178, 127) },
        Neon = { A = RGB(255, 95, 176), B = RGB(167, 123, 255), Ink = RGB(29, 6, 19), Text = RGB(255, 159, 208) },
        Ice = { A = RGB(108, 198, 255), B = RGB(165, 243, 252), Ink = RGB(3, 18, 31), Text = RGB(169, 216, 255) },
    },
}

-- Theme.T holds the current colours: the style's tokens plus A, B, Ink, AText from the palette
local Theme = { Style = Styles.Slime, Palette = "Slime", T = {}, Binds = setmetatable({}, { __mode = "k" }), Hooks = {} }

function Theme.Build(style, paletteName)
    local set = SlimeUI.Palettes[style.Name]
    local p = set[paletteName or ""] or set[set.Order[1]]
    local T = table.clone(style.C)
    T.A, T.B, T.Ink, T.AText = p.A, p.B, p.Ink, p.Text
    Theme.Style = style
    Theme.Palette = set[paletteName or ""] and paletteName or set.Order[1]
    Theme.T = T
    return T
end

-- Bind(inst, { BackgroundColor3 = "Card", TextColor3 = function(T) return T.A end })
local function Bind(inst, map)
    Theme.Binds[inst] = map
    local T = Theme.T
    for prop, key in pairs(map) do
        local v
        if type(key) == "function" then
            v = key(T)
        else
            v = T[key]
        end
        if v ~= nil then
            inst[prop] = v
        end
    end
    return inst
end

-- Hook(fn): fn(T, animated) runs now and after every palette change
local function Hook(fn)
    table.insert(Theme.Hooks, fn)
    fn(Theme.T, false)
end

local function Repaint(animated)
    local T = Theme.T
    for inst, map in pairs(Theme.Binds) do
        if inst.Parent then
            local props = {}
            for prop, key in pairs(map) do
                local v
                if type(key) == "function" then
                    v = key(T)
                else
                    v = T[key]
                end
                props[prop] = v
            end
            if animated then
                Tween(inst, 0.35, props)
            else
                for p, v in pairs(props) do
                    inst[p] = v
                end
            end
        end
    end
    for _, fn in ipairs(Theme.Hooks) do
        pcall(fn, T, animated)
    end
end

-- A UIGradient in the accent colours that follows the palette
local function AccentGradient(parent, rotation)
    local g = New("UIGradient", { Rotation = rotation or 0, Parent = parent })
    Hook(function(T)
        g.Color = ColorSequence.new(T.A, T.B)
    end)
    return g
end
