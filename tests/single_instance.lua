-- Several script copies loading at once must end with one window and one key screen.
-- Runs inside the executor, in any game: python "SlimeUI V2/tests/run.py"
local env = getgenv()
local DIR = "SlimeHub/_dev/libtest"
local source = readfile(DIR .. "/SlimeUI2.lua")

local function check(name, ok, detail)
    print(("[TEST] %s %s %s"):format(name, ok and "PASS" or "FAIL", detail or ""))
end

local function allGuis(name)
    local found = {}
    for _, root in { game:GetService("CoreGui"), gethui and gethui() } do
        for _, g in root:GetDescendants() do
            if g:IsA("ScreenGui") and g.Name == name and not table.find(found, g) then
                table.insert(found, g)
            end
        end
    end
    return found
end

local userGuis = {}
for _, name in { "SlimeUI2", "SlimeUIKey" } do
    for _, g in allGuis(name) do
        userGuis[g] = true
    end
end

local function guis(name)
    local list = {}
    for _, g in allGuis(name) do
        if not userGuis[g] then
            table.insert(list, g)
        end
    end
    return list
end

local runs = {}

local function launch(keySystem)
    local run = { Done = false }
    table.insert(runs, run)
    task.spawn(function()
        run.UI = loadstring(source, "=SlimeUI2")()
        run.Window = run.UI:CreateWindow({
            Title = "SlimeUI test",
            Folder = DIR,
            ToggleKey = Enum.KeyCode.F15,
            Intro = false,
            KeySystem = keySystem and keySystem(),
        })
        run.Done = true
    end)
    return run
end

local function savedKey(delay)
    return function()
        return { Validate = function() task.wait(delay) return true end }
    end
end

local function keyScreen()
    return { SaveKey = false, Validate = function() return true end }
end

local function live(run)
    local w = run.Window
    return type(w) == "table" and rawget(w, "Gui") ~= nil and not rawget(w, "Destroyed")
end

local function dropped(run)
    return run.Done and type(run.Window) == "table" and rawget(run.Window, "Gui") == nil
end

local function count(fn)
    local n = 0
    for _, r in runs do
        if fn(r) then n += 1 end
    end
    return n
end

local function click(button)
    for _, c in getconnections(button.MouseButton1Click) do
        c:Fire()
    end
end

local function reset()
    for _, g in guis("SlimeUIKey") do
        local close = g:FindFirstChild("Close", true)
        if close then click(close) end
    end
    task.wait(1)
    for _, r in runs do
        if live(r) then pcall(function() r.Window:Destroy() end) end
    end
    task.wait(0.6)
    for _, name in { "SlimeUI2", "SlimeUIKey" } do
        for _, g in guis(name) do
            g:Destroy()
        end
    end
    table.clear(runs)
end

local userWindow, userLibrary = env.__SlimeUIWindow, env.SlimeUI2
env.__SlimeUIWindow = nil

local ok, err = pcall(function()
    if not isfolder("SlimeHub/_dev") then makefolder("SlimeHub/_dev") end
    if not isfolder(DIR) then makefolder(DIR) end

    if isfile(DIR .. "/logo.png") then delfile(DIR .. "/logo.png") end
    for _ = 1, 3 do launch() end
    task.wait(6)
    check("FirstRunNoKey", count(live) == 1 and count(dropped) == 2 and #guis("SlimeUI2") == 1 and live(runs[3]),
        ("3 bản, chưa có logo: windows=%d liveHubs=%d earlyExit=%d"):format(#guis("SlimeUI2"), count(live), count(dropped)))
    reset()

    writefile(DIR .. "/key.txt", "SLIME-LIBTEST")
    for _ = 1, 3 do launch(savedKey(1.5)) end
    task.wait(5)
    check("SavedKey", count(live) == 1 and count(dropped) == 2 and #guis("SlimeUI2") == 1 and live(runs[3]),
        ("3 bản, key đã lưu: windows=%d liveHubs=%d earlyExit=%d"):format(#guis("SlimeUI2"), count(live), count(dropped)))

    local old = runs[3]
    local new = launch(savedKey(0.5))
    task.wait(3)
    check("ReExecute", live(new) and not live(old) and #guis("SlimeUI2") == 1,
        ("chạy lại khi đã có window: newLive=%s oldLive=%s windows=%d"):format(tostring(live(new)), tostring(live(old)), #guis("SlimeUI2")))
    reset()

    local slow = launch(savedKey(3))
    task.wait(0.2)
    local fast = launch(savedKey(0.5))
    task.wait(6)
    check("SlowOldRun", live(fast) and dropped(slow) and #guis("SlimeUI2") == 1,
        ("bản cũ check key chậm hơn: fastLive=%s slowExit=%s windows=%d"):format(tostring(live(fast)), tostring(dropped(slow)), #guis("SlimeUI2")))
    reset()

    for _ = 1, 3 do
        launch(keyScreen)
        task.wait(0.2)
    end
    task.wait(2.5)
    local screens = #guis("SlimeUIKey")
    check("OneKeyScreen", screens == 1 and count(dropped) == 2,
        ("3 bản chưa có key: keyScreens=%d earlyExit=%d"):format(screens, count(dropped)))
    local pending = runs[3].UI._KeyScreen
    if pending then
        pending.KeyBox.Text = "SLIME-LIBTEST"
        pending.Verify()
    end
    task.wait(6)
    check("VerifyOnce", count(live) == 1 and live(runs[3]) and #guis("SlimeUI2") == 1 and #guis("SlimeUIKey") == 0,
        ("nhập key một lần: windows=%d keyScreens=%d liveHubs=%d"):format(#guis("SlimeUI2"), #guis("SlimeUIKey"), count(live)))
    reset()

    local closed = launch(keyScreen)
    task.wait(2)
    local screen = guis("SlimeUIKey")[1]
    if screen then click(screen:FindFirstChild("Close", true)) end
    task.wait(1.2)
    local exited = dropped(closed) and #guis("SlimeUIKey") == 0
    writefile(DIR .. "/key.txt", "SLIME-LIBTEST")
    local again = launch(savedKey(0.5))
    task.wait(3)
    check("CloseThenRun", exited and live(again) and #guis("SlimeUI2") == 1,
        ("đóng màn key rồi chạy lại: closedExit=%s newLive=%s windows=%d"):format(tostring(exited), tostring(live(again)), #guis("SlimeUI2")))
    reset()

    local waiting = launch(keyScreen)
    task.wait(2)
    local plain = launch()
    task.wait(3)
    check("NoKeyReplacesPending", live(plain) and dropped(waiting) and #guis("SlimeUI2") == 1 and #guis("SlimeUIKey") == 0,
        ("bản không key chạy khi đang chờ key: newLive=%s pendingExit=%s keyScreens=%d"):format(tostring(live(plain)), tostring(dropped(waiting)), #guis("SlimeUIKey")))
end)

pcall(reset)
env.__SlimeUIWindow, env.SlimeUI2 = userWindow, userLibrary
if not ok then
    print("[TEST] single_instance FAIL error: " .. tostring(err))
end
