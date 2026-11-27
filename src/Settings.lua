---------------------------------------------------------------------
-- Built-in Settings tab (colour, background, island notifications, intro,
-- window, config) and config save / load
---------------------------------------------------------------------

-- Colour picker card: Slime "Slime colour", Tech "Accent"
function Tab:_swatches()
    local S, W = Theme.Style, self.Window
    local tech = S.Tech
    local set = SlimeUI.Palettes[S.Name]
    local card = UI.Card(self:_host(), { Name = "Colours", Height = tech and 112 or 116, LayoutOrder = self:_next() })
    Bind(Text({
        Position = UDim2.fromOffset(16, 15),
        Size = UDim2.new(1, -32, 0, 18),
        Text = tech and "Accent" or "Slime colour",
        TextSize = 14,
        FontFace = F(tech and W_MED or W_SEMI),
        Parent = card,
    }), { TextColor3 = "Text" })
    Bind(Text({
        Position = UDim2.fromOffset(16, 34),
        Size = UDim2.new(1, -32, 0, 16),
        Text = tech and "Tints bars, toggles and the island" or "Tints the mascot, toggles, bars and the island",
        TextSize = 12,
        Parent = card,
    }), { TextColor3 = "Sub" })
    local grid = New("Frame", {
        Name = "Swatches",
        Position = UDim2.fromOffset(16, 58),
        Size = UDim2.new(1, -32, 0, tech and 46 or 50),
        BackgroundTransparency = 1,
        Parent = card,
    })
    New("UIGridLayout", {
        CellSize = UDim2.new(0.25, -8, 1, 0),
        CellPadding = UDim2.fromOffset(10, 0),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = grid,
    })
    local buttons = {}
    local function paint()
        for name, b in pairs(buttons) do
            local p = set[name]
            local on = W.Palette == name
            Tween(b.Frame, 0.25, { BackgroundColor3 = on and p.A or (tech and RGB(9, 10, 13) or RGB(13, 16, 20)), BackgroundTransparency = on and 0.88 or 0 })
            b.Stroke.Color = on and p.A or (tech and RGB(26, 28, 31) or RGB(29, 33, 41))
            b.Stroke.Transparency = on and 0.66 or 0
        end
    end
    for i, name in ipairs(set.Order) do
        local p = set[name]
        local b = New("TextButton", {
            Name = name,
            AutoButtonColor = false,
            Text = "",
            LayoutOrder = i,
            Parent = grid,
        }, { Corner(tech and 10 or "full") })
        local st = Stroke(WHITE, 0, 1, b)
        if tech then
            New("Frame", {
                AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.new(0, 12, 0.5, 0),
                Size = UDim2.fromOffset(20, 20),
                BackgroundColor3 = WHITE,
                BorderSizePixel = 0,
                Parent = b,
            }, { Corner(6), New("UIGradient", { Rotation = 45, Color = ColorSequence.new(p.A, p.B) }) })
        else
            UI.Mascot(b, {
                AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.new(0, 12, 0.5, 0),
                Size = UDim2.fromOffset(24, 24),
                Shine = false,
                Bob = false,
                Colors = { A = p.A, B = p.B, Ink = p.Ink },
            })
        end
        Bind(Text({
            Position = UDim2.fromOffset(tech and 42 or 46, 0),
            Size = UDim2.new(1, -50, 1, 0),
            Text = name,
            TextSize = tech and 13 or 14,
            FontFace = tech and F(W_MED) or S.Title,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = b,
        }), { TextColor3 = "Text" })
        UI.Press(b)
        buttons[name] = { Frame = b, Stroke = st }
        W:_on(b.MouseButton1Click, function()
            if W.Palette == name then
                return
            end
            W:SetPalette(name)
            if W.Island then
                W.Island:Notify({
                    Title = (tech and "Accent: " or "Slime colour: ") .. name,
                    Content = tech and "Applied to every control" or "Your slime changed colour",
                    Ok = true,
                })
            end
        end)
    end
    Hook(function()
        paint()
    end)
    return card
end

function Window:_buildSettings()
    local S = self.S
    local tech = S.Tech
    local tab = self:Tab({
        Name = "Settings",
        Icon = "sliders-horizontal",
        Description = tech and "Interface" or "Colours and behaviour",
        _order = 1e6,
        _settings = true,
    })
    self.SettingsTab = tab
    tab:_swatches()

    local look = tab:Section(nil)
    look:Toggle({
        Name = tech and "Background grid" or "Background bubbles",
        Description = tech and "The moving floor behind the window" or "Floating blobs and bubbles behind the window",
        Default = self.BackdropOn,
        Callback = function(v)
            self:SetBackdrop(v)
        end,
    })
    look:Toggle({
        Name = "Island notifications",
        Description = "Show feature changes in the top pill",
        Default = self.IslandNotify,
        Callback = function(v)
            self.IslandNotify = v
            self:_saveLook()
            if v and self.Island then
                self.Island:Notify({ Title = "Notifications on", Content = "Changes show up here", Ok = true })
            end
        end,
    })
    look:Button({
        Name = "Intro",
        Description = tech and "Logo loads, then the window builds itself from tiles" or "A slime drop splashes and the window jiggles open",
        ButtonText = "Replay",
        Callback = function()
            self:ReplayIntro()
        end,
    })

    local win = tab:Section("Window")
    win:Slider({
        Name = "UI scale",
        Min = 60,
        Max = 130,
        Increment = 5,
        Default = 100,
        Suffix = "%",
        Callback = function(v)
            self:SetScale(v / 100)
        end,
    })
    win:Toggle({
        Name = "Background blur",
        Description = "Blur the game world behind the window",
        Default = self.BlurEnabled,
        Callback = function(v)
            self:SetBlur(v)
        end,
    })
    win:Keybind({
        Name = "Show / hide",
        Description = "Key that opens and closes the window",
        Default = self.ToggleKey,
        Changed = function(k)
            self.ToggleKey = k
        end,
    })

    if typeof(writefile) == "function" then
        local cfg = tab:Section("Config")
        local nameBox = cfg:Input({ Name = "Config name", Placeholder = "default", Default = "default" })
        cfg:Button({
            Name = "Save config",
            Description = "Store every option with a flag",
            ButtonText = "Save",
            ButtonIcon = "save",
            Callback = function()
                local n = Trim(nameBox.Value) ~= "" and Trim(nameBox.Value) or "default"
                local ok = self:SaveConfig(n)
                self:Notify({ Title = ok and "Config saved" or "Couldn't save config", Content = n, Type = ok and "Success" or "Error", Duration = 3 })
            end,
        })
        cfg:Button({
            Name = "Load config",
            Description = "Put saved options back",
            ButtonText = "Load",
            ButtonIcon = "folder-open",
            Callback = function()
                local n = Trim(nameBox.Value) ~= "" and Trim(nameBox.Value) or "default"
                local ok = self:LoadConfig(n)
                self:Notify({ Title = ok and "Config loaded" or "Config not found", Content = n, Type = ok and "Success" or "Warning", Duration = 3 })
            end,
        })
    end

    local about = tab:Section("About")
    about:Paragraph(self.Title, "Made with SlimeUI " .. SlimeUI.Version .. " by " .. SlimeUI.Author .. ".")
    about:Button({
        Name = "Unload",
        Description = "Close the window and remove everything",
        ButtonText = "Unload",
        Style = "Danger",
        Callback = function()
            self:Destroy()
        end,
    })
end

---------------------------------------------------------------------
-- Config: every option with a Flag is saved as JSON in <Folder>/configs/<name>.json
---------------------------------------------------------------------
function Window:SaveConfig(name)
    if typeof(writefile) ~= "function" then
        return false
    end
    local data = {}
    for flag, api in pairs(SlimeUI.Options) do
        local v = api.Value
        if typeof(v) == "EnumItem" then
            v = { __enum = "KeyCode", name = v.Name }
        end
        if v ~= nil then
            data[flag] = v
        end
    end
    return WriteJSON(SlimeUI.Folder .. "/configs/" .. tostring(name or "default") .. ".json", data)
end

function Window:LoadConfig(name)
    local data = ReadJSON(SlimeUI.Folder .. "/configs/" .. tostring(name or "default") .. ".json")
    if not data then
        return false
    end
    for flag, v in pairs(data) do
        local api = SlimeUI.Options[flag]
        if api and api.Set then
            if type(v) == "table" and v.__enum == "KeyCode" then
                v = Enum.KeyCode[v.name]
            end
            pcall(api.Set, api, v)
        end
    end
    return true
end
