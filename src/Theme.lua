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
            Window = RGB(24, 27, 34),
            Sidebar = RGB(20, 23, 29),
            SideLine = RGB(37, 41, 50),
            Card = RGB(31, 35, 44),
            CardLine = RGB(45, 50, 61),
            RowLine = RGB(42, 47, 57),
            Field = RGB(35, 39, 48),
            FieldLine = RGB(50, 56, 68),
            Inset = RGB(24, 27, 34),
            Track = RGB(46, 51, 62),
            Off = RGB(58, 64, 77),
            OffLine = RGB(58, 64, 77),
            KnobOff = RGB(201, 206, 214),
            Knob = RGB(238, 240, 243),
            Text = RGB(238, 240, 243),
            Label = RGB(176, 183, 195),
            Sub = RGB(145, 153, 167),
            Faint = RGB(115, 123, 137),
            Border = RGB(60, 66, 79),
            Chip = RGB(45, 50, 61),
            Menu = RGB(32, 36, 45),
            MenuLine = RGB(60, 66, 79),
            MenuSel = RGB(44, 49, 59),
            Island = RGB(24, 27, 34),
            IdleBg = RGB(35, 39, 48),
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
            Window = RGB(20, 22, 27),
            Sidebar = RGB(16, 18, 23),
            SideLine = RGB(37, 40, 47),
            Card = RGB(28, 31, 37),
            CardLine = RGB(44, 48, 56),
            RowLine = RGB(40, 44, 51),
            Field = RGB(30, 33, 39),
            FieldLine = RGB(50, 54, 63),
            Inset = RGB(20, 22, 27),
            Track = RGB(46, 50, 58),
            Off = RGB(40, 44, 51),
            OffLine = RGB(62, 67, 77),
            KnobOff = RGB(139, 145, 156),
            Knob = RGB(242, 244, 247),
            Text = RGB(242, 244, 247),
            Label = RGB(180, 186, 197),
            Sub = RGB(146, 153, 165),
            Faint = RGB(108, 115, 128),
            Border = RGB(58, 63, 73),
            Chip = RGB(42, 46, 54),
            Menu = RGB(28, 31, 37),
            MenuLine = RGB(58, 63, 73),
            MenuSel = RGB(42, 46, 54),
            Island = RGB(20, 22, 27),
            IdleBg = RGB(30, 33, 39),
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
