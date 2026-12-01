# SlimeUI 2

A Roblox UI library with two looks, built to match the approved mockups in `mockups/`:

- **Slime**: round, bubbly, with Fredoka titles and a slime mascot.
- **Tech**: sharp corners, hairlines, mono labels.

The API follows SlimeUI 1 (`CreateWindow`, `Tab`, `Section`, `Toggle`, ...), so a v1 script mostly only needs the new file and a `Style`.

## Build

```
python build/build.py
```

This joins `src/` (in the order in `src/order.txt`) into `dist/SlimeUI2.lua`.

## Use

```lua
local SlimeUI = loadstring(game:HttpGet("<raw link to dist/SlimeUI2.lua>"))()
local Window = SlimeUI:CreateWindow({
    Title = "Slime Hub",
    Subtitle = "Vox Seas",
    Style = "Slime",            -- or "Tech"
    Folder = "SlimeHub",        -- key, look and configs are saved here
    KeySystem = { Api = "https://…/api", Link = "…", Discord = "…", Premium = "…" },
})
if type(Window) ~= "table" or not rawget(Window, "Gui") then return end
```

There is one window per game session. If `CreateWindow` runs again while an earlier run is still waiting (key check, key screen, logo download), the earlier call closes its key screen and returns the empty window, so the line above ends that run. The newest run wins.

Test this in game (Roblox attached, any game): `python tests/run.py`.

## Tabs and elements

| Call | What it does |
| --- | --- |
| `Window:Tab({ Name, Icon, Description })` or `Window:Tab(name, icon, description)` | Adds a tab. |
| `Tab:Section(name)` | A card that holds rows (`nil` = no title). |
| `Toggle`, `Slider`, `Button`, `Dropdown` (with `Multi`), `Segmented`, `Keybind`, `Input`, `Label`, `Paragraph`, `KeyStatus` | Elements; they work on a section or directly on a tab. |

Every element takes `Flag` and `Callback`. Elements with a flag are saved by `Window:SaveConfig(name)` and `Window:LoadConfig(name)`.

## Widgets from the mockups

| Call | What it does |
| --- | --- |
| `local left, right = Tab:Columns(2)` | Side-by-side columns; each column takes the same calls as a tab. |
| `Tab:Stats()` | FPS, Ping, Key and Executor tiles. Pass items to show your own tiles. |
| `Tab:Task({ Title, Steps })` | The "Now doing" card. The API is `SetStep`, `SetProgress`, `SetRunning`, `Done`. |
| `Tab:Session()` | Time in game plus an activity chart. |
| `Tab:Counters({ { Name = "Tasks done" }, { Name = "Money", Format = "short" } })` | Counter cards. `api:Add(n)` updates the value and the rate per minute. |
| `Tab:Goal({ Title = "Finish 10 tasks", Max = 10 })` | Session goal. |
| `Tab:Activity()` | Activity log. `api:Log(text)`; toggles the player flips are logged too. |
| `Tab:Places({ Items = { { Name, Sub } }, Current, Callback })` | Teleport cards: with a picture (Slime) or compact (Tech). |

## Window

| Call | What it does |
| --- | --- |
| `Window:Notify({ Title, Content, Type, Duration })` | Shows a notification in the dynamic island. |
| `Window:SetVisible(bool)`, `Window:Toggle()` | Hides into the island and comes back. RightShift does the same. |
| `Window:SetPalette("Honey")` | Slime: Slime / Berry / Honey / Ocean. Tech: Matrix / Ember / Neon / Ice. |
| `Window:SetBackdrop(bool)` | Turns the background effect on or off. |
| `Window:SetScale(n)`, `Window:SetBlur(bool)` | Window size and background blur. |
| `Window:OpenSearch()` | Opens the command palette (also Ctrl+K). |
| `Window:ReplayIntro()`, `Window:Destroy()` | Plays the intro again, or removes the window. |

The built-in Settings tab has the colour picker, background effect, island notifications, intro replay, UI scale, blur, toggle key, configs and Unload.

On small screens the sidebar turns into an icon rail. This updates when the screen size changes.
