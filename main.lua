local CUSTOM_ICON_IDS = {}      -- custom icons by name, e.g. {rocket = 123456789, settings = 987654321}
local USER_FILE = "YBI_HUB_settings.json"
local USER = {icons = {}}
pcall(function()
    if type(isfile) == "function" and type(readfile) == "function" and isfile(USER_FILE) then
        local data = game:GetService("HttpService"):JSONDecode(readfile(USER_FILE))
        if type(data) == "table" and type(data.icons) == "table" then
            for k, v in pairs(data.icons) do
                if type(k) == "string" and tostring(v):match("^%d+$") then USER.icons[k] = tostring(v) end
            end
        end
    end
end)
for k, v in pairs(CUSTOM_ICON_IDS) do USER.icons[k] = tostring(v) end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
if not player then
    Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
    player = Players.LocalPlayer
end

local ENV = _G
pcall(function() if type(getgenv) == "function" then ENV = getgenv() end end)
if type(ENV.__YBI_HUB_UNLOAD) == "function" then pcall(ENV.__YBI_HUB_UNLOAD) end

local IS_TOUCH = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
local newcc = (type(newcclosure) == "function") and newcclosure or function(f) return f end

local function executorName()
    local ok, a, b = pcall(function() return identifyexecutor() end)
    if ok and a then return tostring(a) .. (b and (" " .. tostring(b)) or "") end
    return "unknown"
end

local conns = {}
local function track(c) conns[#conns + 1] = c return c end
local unloaded = false

local GUI_NAME = "YBI_HUB_OPT"
local function guiParents()
    local list = {}
    if type(gethui) == "function" then
        local ok, h = pcall(gethui)
        if ok and typeof(h) == "Instance" then list[#list + 1] = h end
    end
    list[#list + 1] = CoreGui
    local pg = player:FindFirstChildOfClass("PlayerGui")
    if pg then list[#list + 1] = pg end
    return list
end

for _, p in ipairs(guiParents()) do
    pcall(function()
        local old = p:FindFirstChild(GUI_NAME)
        if old then old:Destroy() end
    end)
end

local gui = Instance.new("ScreenGui")
gui.Name = GUI_NAME
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 999
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
pcall(function()
    if syn and syn.protect_gui then syn.protect_gui(gui)
    elseif type(protect_gui) == "function" then protect_gui(gui) end
end)

do
    local parented = false
    for _, p in ipairs(guiParents()) do
        local ok = pcall(function() gui.Parent = p end)
        if ok and gui.Parent == p then parented = true break end
    end
    if not parented then
        gui.Parent = player:WaitForChild("PlayerGui")
    end
end


local Themes = {
    ["Winter"] = {
        bg = Color3.fromRGB(13, 25, 42), bg2 = Color3.fromRGB(8, 16, 30),
        card = Color3.fromRGB(21, 40, 64), card2 = Color3.fromRGB(32, 56, 86), off = Color3.fromRGB(64, 92, 124),
        accent = Color3.fromRGB(110, 200, 255), accent2 = Color3.fromRGB(165, 225, 255), accent3 = Color3.fromRGB(232, 247, 255),
        text = Color3.fromRGB(240, 249, 255), muted = Color3.fromRGB(132, 160, 190), tag = "❄ WINTER",
    },
    ["Ember"] = {
        bg = Color3.fromRGB(27, 27, 30), bg2 = Color3.fromRGB(17, 17, 19),
        card = Color3.fromRGB(38, 38, 42), card2 = Color3.fromRGB(50, 50, 56), off = Color3.fromRGB(78, 78, 86),
        accent = Color3.fromRGB(240, 128, 36), accent2 = Color3.fromRGB(255, 172, 84), accent3 = Color3.fromRGB(255, 214, 160),
        text = Color3.fromRGB(240, 240, 242), muted = Color3.fromRGB(150, 150, 160), tag = "◆ EMBER",
    },
    ["Oxide Blue"] = {
        bg = Color3.fromRGB(14, 17, 27), bg2 = Color3.fromRGB(8, 10, 17),
        card = Color3.fromRGB(23, 28, 42), card2 = Color3.fromRGB(34, 41, 60), off = Color3.fromRGB(60, 70, 96),
        accent = Color3.fromRGB(158, 196, 255), accent2 = Color3.fromRGB(116, 160, 255), accent3 = Color3.fromRGB(170, 236, 255),
        text = Color3.fromRGB(238, 243, 255), muted = Color3.fromRGB(125, 139, 168), tag = "◆ OXIDE BLUE",
    },
    ["Sakura Night"] = {
        bg = Color3.fromRGB(24, 18, 34), bg2 = Color3.fromRGB(17, 13, 26),
        card = Color3.fromRGB(38, 29, 54), card2 = Color3.fromRGB(50, 39, 70), off = Color3.fromRGB(78, 66, 100),
        accent = Color3.fromRGB(255, 125, 178), accent2 = Color3.fromRGB(184, 148, 255), accent3 = Color3.fromRGB(148, 240, 214),
        text = Color3.fromRGB(250, 243, 255), muted = Color3.fromRGB(165, 152, 188), tag = "✿ SAKURA NIGHT",
    },
    ["Pitch Frost"] = {
        bg = Color3.fromRGB(10, 14, 21), bg2 = Color3.fromRGB(7, 10, 16),
        card = Color3.fromRGB(19, 27, 39), card2 = Color3.fromRGB(28, 40, 56), off = Color3.fromRGB(52, 66, 86),
        accent = Color3.fromRGB(70, 205, 255), accent2 = Color3.fromRGB(145, 240, 255), accent3 = Color3.fromRGB(235, 245, 255),
        text = Color3.fromRGB(240, 248, 255), muted = Color3.fromRGB(130, 150, 172), tag = "❄ PITCH FROST",
    },
    ["Shadow Crimson"] = {
        bg = Color3.fromRGB(17, 9, 13), bg2 = Color3.fromRGB(11, 6, 9),
        card = Color3.fromRGB(33, 18, 25), card2 = Color3.fromRGB(46, 26, 35), off = Color3.fromRGB(76, 50, 60),
        accent = Color3.fromRGB(235, 45, 75), accent2 = Color3.fromRGB(255, 115, 135), accent3 = Color3.fromRGB(255, 195, 95),
        text = Color3.fromRGB(255, 243, 245), muted = Color3.fromRGB(175, 140, 150), tag = "❄ SHADOW CRIMSON",
    },
    ["Mint Cream"] = {
        bg = Color3.fromRGB(14, 24, 24), bg2 = Color3.fromRGB(9, 17, 18),
        card = Color3.fromRGB(23, 40, 40), card2 = Color3.fromRGB(32, 55, 54), off = Color3.fromRGB(60, 88, 86),
        accent = Color3.fromRGB(110, 240, 190), accent2 = Color3.fromRGB(255, 190, 210), accent3 = Color3.fromRGB(255, 240, 170),
        text = Color3.fromRGB(240, 255, 250), muted = Color3.fromRGB(140, 180, 172), tag = "❀ MINT CREAM",
    },
}
local ThemeOrder = {"Winter", "Ember", "Oxide Blue", "Sakura Night", "Pitch Frost", "Shadow Crimson", "Mint Cream"}
local T = Themes["Winter"]
local themeFns = {}
local function reg(fn) fn() themeFns[#themeFns + 1] = fn end
local function accentSeq()
    return ColorSequence.new({
        ColorSequenceKeypoint.new(0, T.accent),
        ColorSequenceKeypoint.new(0.55, T.accent2),
        ColorSequenceKeypoint.new(1, T.accent3),
    })
end
local function applyTheme(name)
    if not Themes[name] then return end
    T = Themes[name]
    for _, fn in ipairs(themeFns) do pcall(fn) end
end

local function new(class, props, parent)
    local o = Instance.new(class)
    for k, v in pairs(props) do o[k] = v end
    if parent then o.Parent = parent end
    return o
end
local function corner(p, r) return new("UICorner", {CornerRadius = UDim.new(0, r)}, p) end
local function strokeOf(p, th, tr, col)
    return new("UIStroke", {Thickness = th or 1, Transparency = tr or 0.88, Color = col or Color3.new(1, 1, 1),
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, p)
end

local tiCache = {}
local function tw(o, t, props)
    if t <= 0 then for k, v in pairs(props) do o[k] = v end return end
    local ti = tiCache[t]
    if not ti then
        ti = TweenInfo.new(t, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        tiCache[t] = ti
    end
    TweenService:Create(o, ti, props):Play()
end
local function setd(o, prop, v) if o[prop] ~= v then o[prop] = v end end -- запись только при изменении

local CARD_H = IS_TOUCH and 48 or 44
local WIN_W = IS_TOUCH and 620 or 800
local WIN_H = IS_TOUCH and 350 or 470
local LIM = {minW = 480, minH = 290, maxW = 980, maxH = 700}
local userScale, animating = 1, false
local Anim = {full = true}
local UI = {compact = IS_TOUCH, columns = IS_TOUCH and 1 or 2}

local ICON_IDS = {
    home = 10723407389, crosshair = 10709818534, target = 10734977012, eye = 10723346959, eyeoff = 10723346871, settings = 10734950309,
    user = 10747373176, users = 10747373426, shield = 10734951847, skull = 10734962068, swords = 10734975692, sword = 10734975486,
    sliders = 10734963400, snowflake = 10734964600, palette = 10734910430, gauge = 10723395708, wrench = 10747383470, grab = 10723404472,
    activity = 10709752035, ghost = 10723396107, tornado = 10734985247, bomb = 10709781460, terminal = 10734982144, bug = 10709782845,
    search = 10734943674, scan = 10734942565, move = 10734900011, pointer = 10734898476, power = 10734930466, timer = 10734984606,
    rocket = 10734934585, wifi = 10747382504, ruler = 10734941018, lock = 10723434711, check = 10709790644, close = 10747384394,
    refresh = 10734933222, hand = 10723405649, flame = 10723376114, layers = 10723424505, dashboard = 10723424646, locate = 10723434557,
    crown = 10709818626, wand = 10747376565, mouse = 10734898592, cpu = 10709813383, focus = 10723377537, trending = 10747363465,
    person = 10734920149, brick = 10747361919, pin = 10734922324, dices = 10723343321, arrowdown = 10709767827, arrowright = 10709768347,
    keyboard = 10723416765, info = 10723415903, bell = 10709775704, monitor = 10734896881, phone = 10734963940, tag = 10734976528,
    toggle = 10734985040, trash = 10747362393, save = 10734941499, zap = 10723345749, maximize = 10734886496, image = 10723415040,
}
local ICON_FALLBACK = {
    home = "🏠", crosshair = "🎯", target = "🎯", eye = "👁", eyeoff = "🙈", settings = "⚙", user = "👤", users = "👥", shield = "🛡",
    skull = "💀", swords = "⚔", sword = "🗡", sliders = "🎚", snowflake = "❄", palette = "🎨", gauge = "⏱", wrench = "🔧", grab = "✋",
    activity = "📈", ghost = "👻", tornado = "🌪", bomb = "💥", terminal = "⌨", bug = "🐞", search = "🔎", scan = "🔍", move = "✥",
    pointer = "🖱", power = "⏻", timer = "⏱", rocket = "🚀", wifi = "📶", ruler = "📏", lock = "🔒", check = "✔", close = "✕",
    refresh = "↻", hand = "✋", flame = "🔥", layers = "☰", dashboard = "▦", locate = "📍", crown = "👑", wand = "✦", mouse = "🖱",
    cpu = "⚙", focus = "🎯", trending = "📈", person = "🏃", brick = "🧱", pin = "📌", dices = "🎲", arrowdown = "⬇", arrowright = "➡",
    keyboard = "⌨", info = "ℹ", bell = "🔔", monitor = "🖥", phone = "📱", tag = "🏷", toggle = "◐", trash = "🗑", save = "💾",
    zap = "⚡", maximize = "⛶", image = "🖼",
}
local ICON_DEFAULT = {}
for k, v in pairs(ICON_IDS) do ICON_DEFAULT[k] = v end
local Icons = {mode = "Assets"}
local iconReg = {}
local function digitsOf(v) return tostring(v or ""):match("%d+") end
local function assetUrl(v) local d = digitsOf(v) return d and ("rbxassetid://" .. d) or nil end
for k, v in pairs(USER.icons) do if ICON_FALLBACK[k] and digitsOf(v) then ICON_IDS[k] = digitsOf(v) end end

local function applyIcon(e)
    local url = ICON_IDS[e.name] and assetUrl(ICON_IDS[e.name])
    local useImage = (Icons.mode == "Assets") and url ~= nil and not e.failed
    e.img.Image = useImage and url or ""
    e.fb.Visible = not useImage
    e.fb.Text = ICON_FALLBACK[e.name] or "•"
end
local ContentProvider = game:GetService("ContentProvider")
local function watchLoad(e)
    e.token = (e.token or 0) + 1
    local tok = e.token
    local img = e.img
    task.spawn(function()
        local ok, status = pcall(function()
            local result
            ContentProvider:PreloadAsync({img}, function(_, fetchStatus) result = fetchStatus end)
            return result
        end)
        if e.token ~= tok or not img.Parent then return end
        if not ok or status ~= Enum.AssetFetchStatus.Success then
            e.failed = true
            applyIcon(e)
        end
    end)
end

local function makeIcon(parent, name, px, props)
    local p = {BackgroundTransparency = 1, Size = UDim2.fromOffset(px, px), Image = "", ImageColor3 = Color3.new(1, 1, 1), ScaleType = Enum.ScaleType.Fit}
    if props then for k, v in pairs(props) do p[k] = v end end
    local img = new("ImageLabel", p, parent)
    local fb = new("TextLabel", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
        Text = "", Font = Enum.Font.GothamBold, TextSize = math.max(10, math.floor(px * 0.85)), Visible = false, ZIndex = (p.ZIndex or 1), TextColor3 = img.ImageColor3}, img)
    img:GetPropertyChangedSignal("ImageColor3"):Connect(function() fb.TextColor3 = img.ImageColor3 end)
    img:GetPropertyChangedSignal("ImageTransparency"):Connect(function() fb.TextTransparency = img.ImageTransparency end)
    local e = {img = img, fb = fb, name = name}
    iconReg[#iconReg + 1] = e
    applyIcon(e)
    
    if Icons.mode == "Assets" then watchLoad(e) end
    return img
end

function UI.setIconMode(mode)
    Icons.mode = mode
    for _, e in ipairs(iconReg) do
        e.failed = false
        applyIcon(e)
        if mode == "Assets" then watchLoad(e) end
    end
end

function UI.overrideIcon(name, idText)
    if not ICON_FALLBACK[name] then return false, "Unknown icon name" end
    local d = digitsOf(idText)
    if d then ICON_IDS[name] = d USER.icons[name] = d
    else ICON_IDS[name] = ICON_DEFAULT[name] USER.icons[name] = nil end
    for _, e in ipairs(iconReg) do
        if e.name == name then
            e.failed = false
            applyIcon(e)
            if Icons.mode == "Assets" then watchLoad(e) end
        end
    end
    return true
end
function UI.iconNames()
    local list = {}
    for k in pairs(ICON_FALLBACK) do list[#list + 1] = k end
    table.sort(list)
    return list
end
function UI.saveSettings()
    if type(writefile) ~= "function" then return false end
    local ok = pcall(function()
        writefile(USER_FILE, game:GetService("HttpService"):JSONEncode({icons = USER.icons}))
    end)
    return ok
end

function UI.resetIcons()
    for name in pairs(USER.icons) do UI.overrideIcon(name, nil) end
    USER.icons = {}
end

local main = new("Frame", {Name = "Main", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(WIN_W, WIN_H), BorderSizePixel = 0, ClipsDescendants = true, ZIndex = 2}, gui)
corner(main, 18)
local uiScale = new("UIScale", {Scale = 1}, main)
local borderGrad
do
    local mainGrad = new("UIGradient", {Rotation = 35}, main)
    reg(function()
        main.BackgroundColor3 = Color3.new(1, 1, 1)
        mainGrad.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, T.bg:Lerp(T.accent, 0.09)),
            ColorSequenceKeypoint.new(0.55, T.bg),
            ColorSequenceKeypoint.new(1, T.bg2),
        })
    end)
    local borderStroke = strokeOf(main, 1.5, 0.45)
    borderGrad = new("UIGradient", {}, borderStroke)
    reg(function() borderGrad.Color = accentSeq() end)
end

do
    local frost = new("Frame", {Size = UDim2.new(1, 0, 0, 70), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 3, Active = false}, main)
    corner(frost, 18)
    local frostGrad = new("UIGradient", {Rotation = 90}, frost)
    reg(function()
        frostGrad.Color = ColorSequence.new(T.accent3, T.accent)
        frostGrad.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.86), NumberSequenceKeypoint.new(1, 1)})
    end)
end

local function autoScale()
    local cam = Workspace.CurrentCamera
    local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
    local w, h = main.Size.X.Offset, main.Size.Y.Offset
    return math.clamp(math.min((vp.X - 20) / w, (vp.Y - 20) / h, 1.15), 0.5, 1.15)
end
local function refreshScale()
    if animating then return end
    uiScale.Scale = autoScale() * userScale
end
refreshScale()

local Snow = {on = true, layers = {}, density = 1, burstOn = true}
local function newFlake(parent, size, z, transp)
    return new("ImageLabel", {AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1, Size = UDim2.fromOffset(size, size), Image = assetUrl(ICON_IDS.snowflake) or "",
        ImageColor3 = Color3.new(1, 1, 1), ImageTransparency = transp, ZIndex = z, Active = false}, parent)
end
function Snow.layer(parent, count, z, minS, maxS, minT, maxT, speedMul)
    local holder = new("Frame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = z, Active = false, ClipsDescendants = true}, parent)
    local L = {holder = holder, flakes = {}, mul = speedMul or 1}
    for i = 1, count do
        local s = minS + (maxS - minS) * ((i * 37 % 100) / 100)
        local t = minT + (maxT - minT) * ((i * 53 % 100) / 100)
        local f = newFlake(holder, s, z, t)
        reg(function() f.ImageColor3 = (i % 3 == 0) and T.accent2 or Color3.new(1, 1, 1) end)
        L.flakes[i] = {f = f, x = (i * 0.618034) % 1, y = (i * 0.381966) % 1, sp = 0.03 + ((i * 29 % 100) / 100) * 0.05, sway = 0.01 + ((i * 17 % 100) / 100) * 0.02,
            ph = i * 1.7, rot = (i * 71) % 360, rs = (((i * 13) % 100) - 50) * 0.6}
        f.Position = UDim2.fromScale(L.flakes[i].x, L.flakes[i].y)
    end
    Snow.layers[#Snow.layers + 1] = L
    return L
end
function Snow.step(dt, t)
    if not Snow.on then return end
    for _, L in ipairs(Snow.layers) do
        local n = math.floor(#L.flakes * Snow.density + 0.5)
        for i = 1, n do
            local p = L.flakes[i]
            p.y += p.sp * L.mul * dt
            if p.y > 1.06 then p.y = -0.06 p.x = math.random() end
            p.rot += p.rs * dt
            p.f.Position = UDim2.fromScale(p.x + math.sin(t * 1.1 + p.ph) * p.sway, p.y)
            p.f.Rotation = p.rot
        end
    end
end
function Snow.setDensity(mult)
    Snow.density = mult
    for _, L in ipairs(Snow.layers) do
        local n = math.floor(#L.flakes * mult + 0.5)
        for i, p in ipairs(L.flakes) do p.f.Visible = i <= n end
    end
end
function Snow.setEnabled(on)
    Snow.on = on
    for _, L in ipairs(Snow.layers) do L.holder.Visible = on end
end

local burst = {pool = {}, tok = {}, idx = 0}
for i = 1, 30 do
    local f = newFlake(main, 10, 29, 0.05)
    f.Visible = false
    reg(function() f.ImageColor3 = (i % 2 == 0) and T.accent2 or Color3.new(1, 1, 1) end)
    burst.pool[i] = f
    burst.tok[f] = 0
end
function UI.snowBurst(ox, oy, n, spread)
    if not (Anim.full and Snow.burstOn) then return end
    n = n or 12
    spread = spread or 160
    for _ = 1, n do
        burst.idx = burst.idx % #burst.pool + 1
        local f = burst.pool[burst.idx]
        burst.tok[f] += 1
        local tok = burst.tok[f]
        local s = math.random(7, 16)
        local rot0 = math.random(0, 359)
        f.Size = UDim2.fromOffset(s, s)
        f.Position = UDim2.fromOffset(ox, oy)
        f.Rotation = rot0
        f.ImageTransparency = 0.05
        f.Visible = true
        local dur = 0.55 + math.random() * 0.6
        TweenService:Create(f, TweenInfo.new(dur, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            Position = UDim2.fromOffset(ox + math.random(20, spread), oy + math.random(-70, 90)),
            Rotation = rot0 + math.random(-220, 220), ImageTransparency = 1,
        }):Play()
        task.delay(dur + 0.05, function()
            if burst.tok[f] == tok then f.Visible = false end
        end)
    end
end
local function localCenter(obj)
    local sc = math.max(uiScale.Scale, 0.1)
    local c = (obj.AbsolutePosition - main.AbsolutePosition + obj.AbsoluteSize * 0.5) / sc
    return c.X, c.Y
end

Snow.layer(main, IS_TOUCH and 10 or 18, 3, 5, 11, 0.55, 0.85, 1.0)
Snow.layer(main, IS_TOUCH and 3 or 6, 28, 10, 18, 0.86, 0.94, 1.5)

local origT = setmetatable({}, {__mode = "k"})
local function gather(root)
    local list = {}
    local function add(o)
        if o:IsA("GuiObject") then
            local r = origT[o]
            if not r then
                r = {bg = o.BackgroundTransparency,
                    tx = (o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox")) and o.TextTransparency or nil,
                    im = o:IsA("ImageLabel") and o.ImageTransparency or nil}
                origT[o] = r
            end
            list[#list + 1] = {o, r}
        end
    end
    add(root)
    for _, d in ipairs(root:GetDescendants()) do add(d) end
    return list
end
local function playEntrance(page)
    if not Anim.full then return end
    for i, panel in ipairs(page.panels) do
        if i > 3 then break end
        local r = origT[panel] or {bg = panel.BackgroundTransparency}
        origT[panel] = r
        panel.BackgroundTransparency = 1
        TweenService:Create(panel, TweenInfo.new(0.35), {BackgroundTransparency = r.bg}):Play()
    end
    for i, inner in ipairs(page.rows) do
        if i > 10 then break end
        local list = gather(inner)
        for _, it in ipairs(list) do
            it[1].BackgroundTransparency = 1
            if it[2].tx then it[1].TextTransparency = 1 end
            if it[2].im then it[1].ImageTransparency = 1 end
        end
        inner.Position = UDim2.fromOffset(0, 12)
        task.delay((i - 1) * 0.03, function()
            if unloaded then return end
            TweenService:Create(inner, TweenInfo.new(0.34, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {Position = UDim2.fromOffset(0, 0)}):Play()
            for _, it in ipairs(list) do
                local goal = {BackgroundTransparency = it[2].bg}
                if it[2].tx then goal.TextTransparency = it[2].tx end
                if it[2].im then goal.ImageTransparency = it[2].im end
                TweenService:Create(it[1], TweenInfo.new(0.3), goal):Play()
            end
        end)
    end
end

do
    local SB_FULL, SB_COMPACT = 176, 58
    local OP, GAP = 12, 12            -- внешний отступ окна и зазор между блоками
    local ITEM_H, ITEM_GAP = 42, 6
    local HEAD_H, GRIP_H = 86, 14     -- высота шапки (поиск + под-вкладки) и нижнее поле под ручку ресайза
    local expanded = true
    local sbW = SB_FULL
    local cx = OP + sbW + GAP
    local rowTexts = setmetatable({}, {__mode = "k"})
    local allPages = {}
    local searchQuery = ""
    local cats, catOrder, activeCat = {}, {}, nil
    local expandedOnly = {}

    -- ---------- боковая панель ----------
    local sidebar = new("Frame", {Name = "Sidebar", Position = UDim2.fromOffset(OP, OP), Size = UDim2.new(0, sbW, 1, -2 * OP), BorderSizePixel = 0,
        ClipsDescendants = true, ZIndex = 4}, main)
    corner(sidebar, 16)
    local sbGrad = new("UIGradient", {Rotation = 90}, sidebar)
    reg(function()
        sidebar.BackgroundColor3 = Color3.new(1, 1, 1)
        sbGrad.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, T.bg2:Lerp(T.accent, 0.14)),
            ColorSequenceKeypoint.new(0.55, T.bg2:Lerp(Color3.new(0, 0, 0), 0.12)),
            ColorSequenceKeypoint.new(1, T.bg2:Lerp(T.accent2, 0.07)),
        })
    end)
    local sbStroke = strokeOf(sidebar, 1.2, 0.65)
    local sbStrokeGrad = new("UIGradient", {Rotation = 90}, sbStroke)
    reg(function() sbStrokeGrad.Color = accentSeq() end)

    local glow = new("Frame", {Size = UDim2.new(1, 0, 0, 120), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 4}, sidebar)
    corner(glow, 16)
    local glowGrad = new("UIGradient", {Rotation = 90}, glow)
    reg(function()
        glowGrad.Color = ColorSequence.new(T.accent3, T.accent)
        glowGrad.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.8), NumberSequenceKeypoint.new(1, 1)})
    end)
    Snow.layer(sidebar, IS_TOUCH and 4 or 7, 5, 5, 11, 0.5, 0.82, 1.0)

    local FESTIVE_RED, FESTIVE_GOLD, FESTIVE_GREEN = Color3.fromRGB(232, 58, 68), Color3.fromRGB(255, 201, 92), Color3.fromRGB(70, 181, 101)
    local wordmark = new("TextLabel", {Position = UDim2.fromOffset(14, 12), Size = UDim2.new(1, -24, 0, 26), BackgroundTransparency = 1, Text = "🎄 YBI HUB",
        Font = Enum.Font.GothamBlack, TextSize = 19, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 7}, sidebar)
    local wordmarkGrad = new("UIGradient", {Rotation = 10}, wordmark)
    UI.wordmarkGrad = wordmarkGrad
    wordmarkGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, FESTIVE_RED), ColorSequenceKeypoint.new(0.5, FESTIVE_GOLD), ColorSequenceKeypoint.new(1, FESTIVE_GREEN),
    })
    local wordmarkStroke = new("UIStroke", {Thickness = 1, Transparency = 0.65, ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual}, wordmark)
    reg(function() wordmarkStroke.Color = T.bg2 end)
    local subLbl = new("TextLabel", {Position = UDim2.fromOffset(15, 36), Size = UDim2.new(1, -26, 0, 14), BackgroundTransparency = 1, Text = "BUILD A BOAT • NEW YEAR",
        Font = Enum.Font.GothamBold, TextSize = 9, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 7}, sidebar)
    reg(function() subLbl.TextColor3 = T.accent2 end)
    -- shown only when the sidebar is collapsed to its narrow, icon-only width
    local compactMark = new("TextLabel", {Position = UDim2.fromOffset(15, 13), Size = UDim2.fromOffset(28, 28), BackgroundTransparency = 1, Text = "🎄",
        Font = Enum.Font.GothamBlack, TextSize = 18, Visible = false, ZIndex = 7}, sidebar)

    local div = new("Frame", {Position = UDim2.fromOffset(14, 68), Size = UDim2.new(1, -28, 0, 1), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 6}, sidebar)
    local divGrad = new("UIGradient", {}, div)
    reg(function()
        divGrad.Color = ColorSequence.new(T.accent2, T.accent3)
        divGrad.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.35), NumberSequenceKeypoint.new(1, 1)})
    end)
    local caption = new("TextLabel", {Position = UDim2.fromOffset(18, 76), Size = UDim2.fromOffset(120, 14), BackgroundTransparency = 1, Text = "MENU",
        Font = Enum.Font.GothamBlack, TextSize = 9, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 7}, sidebar)
    reg(function() caption.TextColor3 = T.muted end)
    expandedOnly[#expandedOnly + 1] = wordmark
    expandedOnly[#expandedOnly + 1] = subLbl
    expandedOnly[#expandedOnly + 1] = caption

    local itemsHolder = new("Frame", {Position = UDim2.fromOffset(0, 98), Size = UDim2.new(1, 0, 0, 240), BackgroundTransparency = 1, ZIndex = 6}, sidebar)
    local railInd = new("Frame", {Position = UDim2.fromOffset(8, 0), Size = UDim2.new(1, -16, 0, ITEM_H), BorderSizePixel = 0, Visible = false, ZIndex = 6}, itemsHolder)
    corner(railInd, 12)
    local railIndGrad = new("UIGradient", {}, railInd)
    local railIndStroke = strokeOf(railInd, 1, 0.6)
    reg(function()
        railInd.BackgroundColor3 = Color3.new(1, 1, 1)
        railIndGrad.Color = ColorSequence.new(T.accent, T.accent2)
        railIndGrad.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.7), NumberSequenceKeypoint.new(1, 0.86)})
        railIndStroke.Color = T.accent
    end)
    local railBar = new("Frame", {AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.fromOffset(3, 22), BorderSizePixel = 0, ZIndex = 7}, railInd)
    corner(railBar, 2)
    reg(function() railBar.BackgroundColor3 = T.accent3 end)

    local chev = new("TextButton", {AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 23), Size = UDim2.fromOffset(22, 22), Text = "‹", Font = Enum.Font.GothamBold,
        TextSize = 16, BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.9, AutoButtonColor = false, ZIndex = 9}, sidebar)
    corner(chev, 11)
    reg(function() chev.TextColor3 = T.text end)

    local profile = new("Frame", {AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 8, 1, -10), Size = UDim2.new(1, -16, 0, 52), BackgroundColor3 = Color3.new(1, 1, 1),
        BackgroundTransparency = 0.88, BorderSizePixel = 0, ZIndex = 6}, sidebar)
    corner(profile, 14)
    strokeOf(profile, 1, 0.88)
    local avatar = new("ImageLabel", {Position = UDim2.fromOffset(9, 9), Size = UDim2.fromOffset(34, 34), BackgroundColor3 = Color3.new(1, 1, 1), Image = "", ZIndex = 7}, profile)
    corner(avatar, 17)
    strokeOf(avatar, 1.5, 0.35)
    reg(function() avatar.BackgroundColor3 = T.card2 end)
    local nameLbl = new("TextLabel", {Position = UDim2.fromOffset(52, 9), Size = UDim2.new(1, -58, 0, 17), BackgroundTransparency = 1, Text = player.DisplayName,
        Font = Enum.Font.GothamBold, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 7}, profile)
    local userLbl = new("TextLabel", {Position = UDim2.fromOffset(52, 26), Size = UDim2.new(1, -58, 0, 14), BackgroundTransparency = 1, Text = "@" .. player.Name,
        Font = Enum.Font.GothamMedium, TextSize = 9, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 7}, profile)
    reg(function() nameLbl.TextColor3 = T.text userLbl.TextColor3 = T.muted end)
    expandedOnly[#expandedOnly + 1] = nameLbl
    expandedOnly[#expandedOnly + 1] = userLbl
    local nickHidden, avatarUrl = false, ""
    task.spawn(function()
        local ok, url = pcall(function()
            return (Players:GetUserThumbnailAsync(player.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48))
        end)
        if ok and type(url) == "string" then
            avatarUrl = url
            if not nickHidden then avatar.Image = url end
        end
    end)
    function UI.isNickHidden() return nickHidden end
    function UI.setNickHidden(h)
        nickHidden = h
        nameLbl.Text = h and "Hidden" or player.DisplayName
        userLbl.Text = h and "@hidden" or ("@" .. player.Name)
        avatar.Image = h and "" or avatarUrl
    end
    
    local tip = new("TextLabel", {Size = UDim2.fromOffset(0, 24), AutomaticSize = Enum.AutomaticSize.X, Visible = false, Font = Enum.Font.GothamSemibold, TextSize = 11, ZIndex = 60}, main)
    new("UIPadding", {PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10)}, tip)
    corner(tip, 8)
    strokeOf(tip, 1, 0.8)
    reg(function() tip.BackgroundColor3 = T.card2 tip.TextColor3 = T.text end)

    local content = new("Frame", {Name = "Content", Position = UDim2.fromOffset(cx, 0), Size = UDim2.new(1, -cx - OP, 1, 0),
        BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 4}, main)
    local dragZone = new("Frame", {Size = UDim2.new(1, -60, 0, 52), BackgroundTransparency = 1, ZIndex = 3}, content)

    local searchBox = new("TextBox", {Position = UDim2.fromOffset(0, OP), Size = UDim2.new(0, IS_TOUCH and 200 or 260, 0, 30), Text = "", PlaceholderText = "Search this tab…",
        ClearTextOnFocus = false, Font = Enum.Font.GothamMedium, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 8}, content)
    new("UIPadding", {PaddingLeft = UDim.new(0, 32), PaddingRight = UDim.new(0, 10)}, searchBox)
    corner(searchBox, 10)
    local searchStroke = strokeOf(searchBox, 1, 0.88)
    local searchIcon = makeIcon(searchBox, "search", 14, {Position = UDim2.fromOffset(-23, 8), ZIndex = 9})
    reg(function()
        searchBox.BackgroundColor3 = T.card searchBox.TextColor3 = T.text searchBox.PlaceholderColor3 = T.muted
        searchIcon.ImageColor3 = T.muted searchStroke.Color = Color3.new(1, 1, 1)
    end)
    searchBox.Focused:Connect(function() tw(searchStroke, 0.15, {Transparency = 0.25, Color = T.accent}) end)
    searchBox.FocusLost:Connect(function() tw(searchStroke, 0.15, {Transparency = 0.88, Color = Color3.new(1, 1, 1)}) end)

    local subBar = new("Frame", {Position = UDim2.fromOffset(0, 50), Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1, ZIndex = 5}, content)
    local pagesHolder = new("Frame", {Position = UDim2.fromOffset(0, HEAD_H), Size = UDim2.new(1, 0, 1, -HEAD_H - GRIP_H), BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 4}, content)

    local function dot(color, rightOff, glyph)
        local b = new("TextButton", {AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, rightOff, 0, 16), Size = UDim2.fromOffset(13, 13), BackgroundColor3 = color,
            Text = "", Font = Enum.Font.GothamBlack, TextSize = 9, TextColor3 = Color3.fromRGB(40, 20, 20), AutoButtonColor = false, ZIndex = 30}, main)
        corner(b, 7)
        b.MouseEnter:Connect(function() b.Text = glyph end)
        b.MouseLeave:Connect(function() b.Text = "" end)
        return b
    end
    UI.dotClose = dot(Color3.fromRGB(255, 96, 92), -OP - 2, "✕")
    UI.dotMin = dot(Color3.fromRGB(255, 189, 68), -OP - 22, "–")
    UI.header, UI.sidebar = dragZone, sidebar

    local grip = new("TextButton", {AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -8, 1, -4), Size = UDim2.fromOffset(24, 24), BackgroundTransparency = 1,
        Text = "", AutoButtonColor = false, ZIndex = 30}, main)
    for i = 1, 3 do
        local gd = new("Frame", {AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -4 - (3 - i) * 5, 1, -4 - (i - 1) * 0), Size = UDim2.fromOffset(2, 2), BorderSizePixel = 0, ZIndex = 31}, grip)
        corner(gd, 1)
        reg(function() gd.BackgroundColor3 = T.muted end)
    end
    for i = 1, 2 do
        local gd = new("Frame", {AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -4 - (2 - i) * 5, 1, -9), Size = UDim2.fromOffset(2, 2), BorderSizePixel = 0, ZIndex = 31}, grip)
        corner(gd, 1)
        reg(function() gd.BackgroundColor3 = T.muted end)
    end
    local gd1 = new("Frame", {AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -4, 1, -14), Size = UDim2.fromOffset(2, 2), BorderSizePixel = 0, ZIndex = 31}, grip)
    corner(gd1, 1)
    reg(function() gd1.BackgroundColor3 = T.muted end)
    UI.resizeBtn = grip

    local toastF = new("Frame", {AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, 0), Size = UDim2.fromOffset(0, 32), AutomaticSize = Enum.AutomaticSize.X,
        BackgroundTransparency = 1, Visible = false, ZIndex = 50}, content)
    new("UIPadding", {PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14)}, toastF)
    corner(toastF, 16)
    local toastStroke = strokeOf(toastF, 1.2, 1)
    local toastLbl = new("TextLabel", {Size = UDim2.fromOffset(0, 32), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1, TextTransparency = 1,
        Font = Enum.Font.GothamSemibold, TextSize = 12, ZIndex = 51}, toastF)
    reg(function() toastF.BackgroundColor3 = T.card2 toastLbl.TextColor3 = T.text toastStroke.Color = T.accent end)
    local toastTok = 0
    function UI.toast(msg)
        toastTok += 1
        local tok = toastTok
        toastLbl.Text = msg
        toastF.Visible = true
        toastF.Position = UDim2.new(0.5, 0, 1, 10)
        TweenService:Create(toastF, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Position = UDim2.new(0.5, 0, 1, -GRIP_H - 6), BackgroundTransparency = 0.05}):Play()
        TweenService:Create(toastLbl, TweenInfo.new(0.2), {TextTransparency = 0}):Play()
        TweenService:Create(toastStroke, TweenInfo.new(0.2), {Transparency = 0.35}):Play()
        task.delay(2.6, function()
            if toastTok ~= tok or unloaded then return end
            TweenService:Create(toastF, TweenInfo.new(0.25), {Position = UDim2.new(0.5, 0, 1, 10), BackgroundTransparency = 1}):Play()
            TweenService:Create(toastLbl, TweenInfo.new(0.2), {TextTransparency = 1}):Play()
            TweenService:Create(toastStroke, TweenInfo.new(0.2), {Transparency = 1}):Play()
            task.delay(0.3, function() if toastTok == tok then toastF.Visible = false end end)
        end)
    end

    local statusPill = new("Frame", {AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -14), Size = UDim2.fromOffset(0, 26), AutomaticSize = Enum.AutomaticSize.X,
        BorderSizePixel = 0, ZIndex = 25}, gui)
    new("UIPadding", {PaddingLeft = UDim.new(0, 24), PaddingRight = UDim.new(0, 12)}, statusPill)
    corner(statusPill, 13)
    local pillStroke2 = strokeOf(statusPill, 1, 0.8)
    reg(function() statusPill.BackgroundColor3 = T.bg2 statusPill.BackgroundTransparency = 0.1 pillStroke2.Color = T.accent end)
    local statusDot = new("Frame", {Position = UDim2.fromOffset(-14, 9), Size = UDim2.fromOffset(8, 8), BorderSizePixel = 0, BackgroundColor3 = Color3.fromRGB(80, 225, 140), ZIndex = 26}, statusPill)
    corner(statusDot, 4)
    local statusLbl = new("TextLabel", {Size = UDim2.fromOffset(0, 26), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1, Text = "YBI is ready",
        Font = Enum.Font.GothamSemibold, TextSize = 11, ZIndex = 26}, statusPill)
    reg(function() statusLbl.TextColor3 = T.text end)
    TweenService:Create(statusDot, TweenInfo.new(0.9, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {BackgroundTransparency = 0.65}):Play()
    function UI.setStatus(text, color)
        statusLbl.Text = text
        if color then statusDot.BackgroundColor3 = color end
    end

    local Dropdown = {open = nil}
    local ddLayer = new("Frame", {Name = "DropdownLayer", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, ZIndex = 100}, gui)
    local ddCatcher = new("TextButton", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = 100}, ddLayer)
    local ddPanel = new("Frame", {BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ClipsDescendants = true, ZIndex = 101}, ddLayer)
    corner(ddPanel, 12)
    local ddStroke = strokeOf(ddPanel, 1, 0.7)
    reg(function() ddPanel.BackgroundColor3 = T.card2 ddStroke.Color = T.accent end)
    local ddList = new("ScrollingFrame", {Position = UDim2.fromOffset(4, 4), Size = UDim2.new(1, -8, 1, -8), BackgroundTransparency = 1, BorderSizePixel = 0,
        ScrollBarThickness = 4, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ZIndex = 102}, ddPanel)
    reg(function() ddList.ScrollBarImageColor3 = T.accent end)
    new("UIListLayout", {Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder}, ddList)

    function Dropdown.close()
        if not Dropdown.open then return end
        local arrow = Dropdown.open.arrow
        Dropdown.open = nil
        ddLayer.Visible = false
        if arrow then tw(arrow, 0.12, {Rotation = 0}) end
    end
    ddCatcher.Activated:Connect(Dropdown.close)
    UI.closeDropdown = Dropdown.close

    function Dropdown.openFor(chip, arrow, options, selected, onPick)
        if Dropdown.open and Dropdown.open.chip == chip then Dropdown.close() return end
        Dropdown.close()
        for _, c in ipairs(ddList:GetChildren()) do
            if c:IsA("GuiObject") then c:Destroy() end
        end
        local rowH, maxVisible = 30, 6
        local h = math.min(#options, maxVisible) * (rowH + 2) + 8
        local w = math.max(chip.AbsoluteSize.X, 150)
        local pos, size = chip.AbsolutePosition, chip.AbsoluteSize
        local cam = Workspace.CurrentCamera
        local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
        local x = math.clamp(pos.X + size.X - w, 4, math.max(vp.X - w - 4, 4))
        local y = pos.Y + size.Y + 6
        if y + h > vp.Y - 8 then y = math.max(pos.Y - h - 6, 4) end
        ddPanel.Position = UDim2.fromOffset(x, y)
        ddPanel.Size = UDim2.fromOffset(w, h)
        for i, opt in ipairs(options) do
            local r = new("TextButton", {Size = UDim2.new(1, 0, 0, rowH), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, LayoutOrder = i, ZIndex = 103}, ddList)
            corner(r, 8)
            local sel = (opt == selected)
            local lbl = new("TextLabel", {Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -32, 1, 0), BackgroundTransparency = 1, Text = opt,
                Font = sel and Enum.Font.GothamBold or Enum.Font.GothamMedium, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 104}, r)
            local mark = new("TextLabel", {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.fromOffset(16, 16), BackgroundTransparency = 1,
                Text = "✓", Font = Enum.Font.GothamBold, TextSize = 13, Visible = sel, ZIndex = 104}, r)
            reg(function() lbl.TextColor3 = sel and T.accent3 or T.text mark.TextColor3 = T.accent3 end)
            r.MouseEnter:Connect(function() tw(r, 0.1, {BackgroundTransparency = 0.85}) end)
            r.MouseLeave:Connect(function() tw(r, 0.12, {BackgroundTransparency = 1}) end)
            r.Activated:Connect(function() onPick(opt) Dropdown.close() end)
        end
        Dropdown.open = {chip = chip, arrow = arrow}
        ddLayer.Visible = true
        if arrow then tw(arrow, 0.12, {Rotation = 180}) end
    end

    -- noPad lets a caller (e.g. Cycle) add its own single UIPadding afterwards instead of getting
    -- this default one too — a second UIPadding on the same button was the "pill" layout bug.
    local Page = {}
    Page.__index = Page

    local function applySearch(page)
        local q = searchQuery
        for _, panel in ipairs(page.panels) do
            local any = false
            for _, r in ipairs(page.prows[panel] or {}) do
                local txt = rowTexts[r.inner]
                if r.title then
                    r.row.Visible = true
                elseif txt then
                    local vis = (q == "") or (string.find(txt, q, 1, true) ~= nil)
                    r.row.Visible = vis
                    if vis then any = true end
                else
                    r.row.Visible = (q == "")
                    if q == "" then any = true end
                end
            end
            panel.Visible = (q == "") or any
        end
    end
    searchBox:GetPropertyChangedSignal("Text"):Connect(function()
        searchQuery = string.lower((searchBox.Text:gsub("^%s+", ""):gsub("%s+$", "")))
        local c = cats[activeCat]
        if c and c.activeSub then applySearch(c.activeSub.page) end
    end)

    local function paintRail()
        for n, c in pairs(cats) do
            local sel = (n == activeCat)
            tw(c.rIcon, 0.15, {ImageColor3 = sel and T.accent3 or T.muted})
            tw(c.rLbl, 0.15, {TextColor3 = sel and T.text or T.muted})
        end
    end
    local function paintSubs(c)
        for _, s in ipairs(c.subs) do
            local sel = (s == c.activeSub)
            tw(s.btn, 0.15, {BackgroundTransparency = sel and 0.78 or 1, TextColor3 = sel and T.accent3 or T.muted})
        end
    end
    reg(function()
        paintRail()
        for _, c in pairs(cats) do paintSubs(c) end
    end)

    local function selectSub(c, s, animate)
        if c.activeSub == s then return end
        Dropdown.close()
        local prev = c.activeSub
        c.activeSub = s
        if prev then prev.page.frame.Visible = false end
        s.page.frame.CanvasPosition = Vector2.zero
        applySearch(s.page)
        if animate then
            playEntrance(s.page)
            if prev then
                local x, y = localCenter(s.btn)
                UI.snowBurst(x, y, 6, 90)
            end
        end
        s.page.frame.Visible = true
        paintSubs(c)
    end

    local function itemY(order) return (order - 1) * (ITEM_H + ITEM_GAP) end

    function UI.selectCategory(name)
        local c = cats[name]
        if not c or name == activeCat then return end
        Dropdown.close()
        local prev = activeCat
        activeCat = name
        if prev and cats[prev] then
            cats[prev].subRow.Visible = false
            if cats[prev].activeSub then cats[prev].activeSub.page.frame.Visible = false end
        end
        c.subRow.Visible = true
        local s = c.activeSub or c.subs[1]
        c.activeSub = nil
        if s then selectSub(c, s, true) end
        paintRail()
        railInd.Visible = true
        local y = itemY(c.order)
        if Anim.full and prev then
            TweenService:Create(railInd, TweenInfo.new(0.38, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Position = UDim2.fromOffset(8, y)}):Play()
            local x, yy = localCenter(c.rBtn)
            UI.snowBurst(x, yy, 14, 240)
        else
            railInd.Position = UDim2.fromOffset(8, y)
        end
    end

    function UI.newCategory(name, icon, subtitle)
        local c = {name = name, icon = icon, sub = subtitle, subs = {}, order = #catOrder + 1}
        catOrder[#catOrder + 1] = name
        cats[name] = c
        c.subRow = new("ScrollingFrame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 0,
            ScrollingDirection = Enum.ScrollingDirection.X, AutomaticCanvasSize = Enum.AutomaticSize.X, CanvasSize = UDim2.new(), Visible = false, ZIndex = 5}, subBar)
        new("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder,
            VerticalAlignment = Enum.VerticalAlignment.Center}, c.subRow)

        local b = new("TextButton", {Position = UDim2.fromOffset(8, itemY(c.order)), Size = UDim2.new(1, -16, 0, ITEM_H), BackgroundColor3 = Color3.new(1, 1, 1),
            BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = 7}, itemsHolder)
        corner(b, 12)
        c.rBtn = b
        c.rIcon = makeIcon(b, icon, 18, {AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, expanded and 15 or 12, 0.5, 0), ZIndex = 8})
        c.rLbl = new("TextLabel", {Position = UDim2.fromOffset(44, 0), Size = UDim2.new(1, -50, 1, 0), BackgroundTransparency = 1, Text = name, Font = Enum.Font.GothamSemibold,
            TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Visible = expanded, ZIndex = 8}, b)
        expandedOnly[#expandedOnly + 1] = c.rLbl
        b.Activated:Connect(function() UI.selectCategory(name) end)
        b.MouseEnter:Connect(function()
            if name ~= activeCat then tw(b, 0.12, {BackgroundTransparency = 0.94}) tw(c.rIcon, 0.12, {ImageColor3 = T.text}) end
            if not expanded then
                tip.Text = name
                tip.Position = UDim2.fromOffset(OP + SB_COMPACT + 6, OP + itemsHolder.Position.Y.Offset + itemY(c.order) + 9)
                tip.Visible = true
            end
        end)
        b.MouseLeave:Connect(function()
            tip.Visible = false
            if name ~= activeCat then tw(b, 0.15, {BackgroundTransparency = 1}) tw(c.rIcon, 0.15, {ImageColor3 = T.muted}) end
        end)

        function c:SubTab(label)
            local sb = new("TextButton", {Size = UDim2.fromOffset(0, 26), AutomaticSize = Enum.AutomaticSize.X, Text = label, Font = Enum.Font.GothamSemibold, TextSize = 11,
                BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 1, AutoButtonColor = false, LayoutOrder = #self.subs + 1, ZIndex = 6}, self.subRow)
            new("UIPadding", {PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14)}, sb)
            corner(sb, 13)
            reg(function() sb.BackgroundColor3 = T.accent end)
            local frame = new("ScrollingFrame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3,
                AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), Visible = false, ZIndex = 4}, pagesHolder)
            reg(function() frame.ScrollBarImageColor3 = T.accent end)
            new("UIPadding", {PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 12), PaddingLeft = UDim.new(0, 0), PaddingRight = UDim.new(0, 8)}, frame)
            local two = UI.columns == 2
            local colL = new("Frame", {Size = two and UDim2.new(0.5, -5, 0, 0) or UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, ZIndex = 4}, frame)
            new("UIListLayout", {Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder}, colL)
            local colR = new("Frame", {Position = UDim2.new(0.5, 5, 0, 0), Size = UDim2.new(0.5, -5, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1,
                Visible = two, ZIndex = 4}, frame)
            new("UIListLayout", {Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder}, colR)
            local page = setmetatable({frame = frame, n = 0, rows = {}, panels = {}, prows = {}, colL = colL, colR = colR}, Page)
            allPages[#allPages + 1] = page
            local sub = {btn = sb, page = page}
            self.subs[#self.subs + 1] = sub
            sb.Activated:Connect(function() selectSub(self, sub, true) end)
            return page
        end
        return c
    end

    function UI.setColumns(n)
        UI.columns = n
        for _, page in ipairs(allPages) do
            page.colL.Size = (n == 2) and UDim2.new(0.5, -5, 0, 0) or UDim2.new(1, 0, 0, 0)
            page.colR.Visible = (n == 2)
            for i, panel in ipairs(page.panels) do
                panel.Parent = (n == 2 and i % 2 == 0) and page.colR or page.colL
            end
        end
    end

    local function layoutSidebar(exp, animate)
        expanded = exp
        UI.sidebarExpanded = exp
        local w = exp and SB_FULL or SB_COMPACT
        local nx = OP + w + GAP
        local info = TweenInfo.new((animate and Anim.full) and 0.32 or 0, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
        TweenService:Create(sidebar, info, {Size = UDim2.new(0, w, 1, -2 * OP)}):Play()
        TweenService:Create(content, info, {Position = UDim2.fromOffset(nx, 0), Size = UDim2.new(1, -nx - OP, 1, 0)}):Play()
        for _, o in ipairs(expandedOnly) do o.Visible = exp end
        for _, c in pairs(cats) do c.rIcon.Position = UDim2.new(0, exp and 15 or 12, 0.5, 0) end
        compactMark.Visible = not exp
        avatar.Position = exp and UDim2.fromOffset(9, 9) or UDim2.fromOffset(4, 9)
        div.Position = exp and UDim2.fromOffset(14, 68) or UDim2.fromOffset(8, 90)
        div.Size = exp and UDim2.new(1, -28, 0, 1) or UDim2.new(1, -16, 0, 1)
        itemsHolder.Position = exp and UDim2.fromOffset(0, 98) or UDim2.fromOffset(0, 102)
        chev.AnchorPoint = exp and Vector2.new(1, 0) or Vector2.new(0.5, 0)
        chev.Position = exp and UDim2.new(1, -10, 0, 23) or UDim2.new(0.5, 0, 0, 60)
        chev.Text = exp and "‹" or "›"
    end
    function UI.setSidebar(exp) layoutSidebar(exp, true) end
    chev.Activated:Connect(function() layoutSidebar(not expanded, true) end)
    layoutSidebar(true, false)
    
    
    function Page:Section(title)
        self.n += 1
        local idx = #self.panels + 1
        local parent = (UI.columns == 2 and idx % 2 == 0) and self.colR or self.colL
        local panel = new("Frame", {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = self.n, BorderSizePixel = 0, BackgroundTransparency = 0.06, ZIndex = 5}, parent)
        corner(panel, 14)
        local pst = strokeOf(panel, 1, 0.9)
        reg(function() panel.BackgroundColor3 = T.card pst.Color = T.accent3 end)
        new("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder}, panel)
        new("UIPadding", {PaddingBottom = UDim.new(0, 6)}, panel)
        self.panel, self.pn = panel, 0
        self.panels[idx] = panel
        self.prows[panel] = {}
        if title and title ~= "" then
            local r = self:_row(30, true)
            local l = new("TextLabel", {Position = UDim2.fromOffset(14, 6), Size = UDim2.new(1, -28, 1, -6), BackgroundTransparency = 1, Text = string.upper(title),
                Font = Enum.Font.GothamBlack, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 7}, r)
            reg(function() l.TextColor3 = T.accent2 end)
        end
    end

    function Page:_row(h, noLine)
        if not self.panel then self:Section("") end
        self.pn += 1
        local row = new("Frame", {Size = UDim2.new(1, 0, 0, h), BackgroundTransparency = 1, LayoutOrder = self.pn, ZIndex = 5}, self.panel)
        if h <= 0 then row.AutomaticSize = Enum.AutomaticSize.Y end
        local inner = new("Frame", {Name = "Inner", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 6}, row)
        if not noLine and self.pn > 1 then
            new("Frame", {Position = UDim2.fromOffset(14, 0), Size = UDim2.new(1, -28, 0, 1), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.94,
                BorderSizePixel = 0, ZIndex = 6}, row)
        end
        inner.MouseEnter:Connect(function() tw(inner, 0.12, {BackgroundTransparency = 0.955}) end)
        inner.MouseLeave:Connect(function() tw(inner, 0.15, {BackgroundTransparency = 1}) end)
        origT[inner] = {bg = 1}
        self.rows[#self.rows + 1] = inner
        local list = self.prows[self.panel]
        list[#list + 1] = {row = row, inner = inner, title = (noLine == true)}
        return inner, row
    end

    local function rowLabel(inner, text, reserve, iconName)
        rowTexts[inner] = string.lower(text)
        local x = 14
        if iconName and iconName ~= "" then
            local ic = makeIcon(inner, iconName, 16, {AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 14, 0, CARD_H / 2), ZIndex = 7})
            reg(function() ic.ImageColor3 = T.accent2 end)
            x = 38
        end
        local l = new("TextLabel", {Position = UDim2.fromOffset(x, 0), Size = UDim2.new(1, -(x + reserve), 0, CARD_H), BackgroundTransparency = 1, Text = text,
            Font = Enum.Font.GothamSemibold, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 7}, inner)
        reg(function() l.TextColor3 = T.text end)
        return l
    end

    local function ripple(parent)
        if not Anim.full then return end
        local r = new("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(6, 6), BackgroundColor3 = Color3.new(1, 1, 1),
            BackgroundTransparency = 0.6, BorderSizePixel = 0, ZIndex = 20}, parent)
        corner(r, 999)
        local d = math.max(parent.AbsoluteSize.X, 60) / math.max(uiScale.Scale, 0.1) * 1.4
        TweenService:Create(r, TweenInfo.new(0.4, Enum.EasingStyle.Quad), {Size = UDim2.fromOffset(d, d), BackgroundTransparency = 1}):Play()
        task.delay(0.42, function() r:Destroy() end)
    end

    function Page:Info(text)
        local inner = self:_row(0, false)
        new("UIPadding", {PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8), PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14)}, inner)
        inner.AutomaticSize = Enum.AutomaticSize.Y
        inner.Size = UDim2.new(1, 0, 0, 0)
        local l = new("TextLabel", {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Text = text, Font = Enum.Font.GothamMedium,
            TextSize = 11, TextWrapped = true, RichText = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 7}, inner)
        reg(function() l.TextColor3 = T.muted end)
        return {SetText = function(t) l.Text = t end}
    end

    function Page:Toggle(text, iconName, default, cb)
        local inner = self:_row(CARD_H)
        rowLabel(inner, text, 66, iconName)
        local sw = new("Frame", {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0.5, 0), Size = UDim2.fromOffset(40, 22), ZIndex = 7}, inner)
        corner(sw, 11)
        local swStroke = strokeOf(sw, 1, 1)
        local knob = new("Frame", {AnchorPoint = Vector2.new(0, 0.5), Size = UDim2.fromOffset(16, 16), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 8}, sw)
        corner(knob, 8)
        local state = default and true or false
        local function render(t)
            local on = state
            if t <= 0 then
                sw.BackgroundColor3 = on and T.accent or T.off
                knob.Position = on and UDim2.new(1, -19, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
                knob.BackgroundColor3 = on and T.bg or Color3.new(1, 1, 1)
                swStroke.Transparency = 1
            else
                tw(sw, t, {BackgroundColor3 = on and T.accent or T.off})
                TweenService:Create(knob, TweenInfo.new(t * 1.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
                    {Position = on and UDim2.new(1, -19, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)}):Play()
                tw(knob, t, {BackgroundColor3 = on and T.bg or Color3.new(1, 1, 1)})
            end
        end
        render(0)
        reg(function() render(0) end)
        local ctl = {}
        function ctl.Set(v, silent)
            v = v and true or false
            if v == state then return end
            state = v
            render(0.16)
            if not silent then pcall(cb, v) end
        end
        function ctl.Get() return state end
        local hit = new("TextButton", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 10}, inner)
        hit.Activated:Connect(function() ctl.Set(not state) end)
        return ctl
    end

    function Page:Slider(text, iconName, min, max, default, decimals, suffix, cb)
        local inner = self:_row(CARD_H + 16)
        local lbl = rowLabel(inner, text, 100, iconName)
        lbl.Size = UDim2.new(1, -(lbl.Position.X.Offset + 100), 0, CARD_H - 6)
        local val = new("TextLabel", {AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 0), Size = UDim2.fromOffset(90, CARD_H - 6), BackgroundTransparency = 1,
            Font = Enum.Font.GothamBold, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 7}, inner)
        reg(function() val.TextColor3 = T.accent end)
        local rail = new("Frame", {Position = UDim2.new(0, 14, 1, -17), Size = UDim2.new(1, -28, 0, 5), BorderSizePixel = 0, ZIndex = 7}, inner)
        corner(rail, 3)
        reg(function() rail.BackgroundColor3 = T.off end)
        local fill = new("Frame", {Size = UDim2.fromScale(0, 1), BorderSizePixel = 0, BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 8}, rail)
        corner(fill, 3)
        local fillGrad = new("UIGradient", {}, fill)
        reg(function() fillGrad.Color = ColorSequence.new(T.accent2, T.accent) end)
        local dotK = new("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.fromOffset(12, 12), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 9}, rail)
        corner(dotK, 6)
        local mult = 10 ^ (decimals or 0)
        local fmt = "%." .. tostring(decimals or 0) .. "f"
        local value = default
        local function render(animate)
            local a = (max > min) and math.clamp((value - min) / (max - min), 0, 1) or 0
            if animate and Anim.full then
                tw(fill, 0.09, {Size = UDim2.fromScale(a, 1)})
                tw(dotK, 0.09, {Position = UDim2.fromScale(a, 0.5)})
            else
                fill.Size = UDim2.fromScale(a, 1)
                dotK.Position = UDim2.fromScale(a, 0.5)
            end
            val.Text = string.format(fmt, value) .. (suffix or "")
        end
        render(false)
        local ctl = {}
        function ctl.Set(v, silent)
            v = math.clamp(math.floor(v * mult + 0.5) / mult, min, max)
            if v == value then return end
            value = v
            render(true)
            if not silent then pcall(cb, v) end
        end
        function ctl.Get() return value end
        local dragging = false
        local hit = new("TextButton", {Position = UDim2.new(0, 6, 1, -32), Size = UDim2.new(1, -12, 0, 30), BackgroundTransparency = 1, Text = "", ZIndex = 10}, inner)
        local function fromX(x)
            local w = rail.AbsoluteSize.X
            if w <= 0 then return end
            ctl.Set(min + (max - min) * math.clamp((x - rail.AbsolutePosition.X) / w, 0, 1))
        end
        local function grow(on) tw(dotK, 0.14, {Size = on and UDim2.fromOffset(17, 17) or UDim2.fromOffset(12, 12)}) end
        hit.InputBegan:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                self.frame.ScrollingEnabled = false
                grow(true)
                fromX(i.Position.X)
            end
        end)
        track(UserInputService.InputChanged:Connect(function(i)
            if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then fromX(i.Position.X) end
        end))
        track(UserInputService.InputEnded:Connect(function(i)
            if dragging and (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) then
                dragging = false
                self.frame.ScrollingEnabled = true
                grow(false)
            end
        end))
        return ctl
    end


    local function chip(inner, text, width, noPad)
        local b = new("TextButton", {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(width or 0, 26),
            AutomaticSize = width and Enum.AutomaticSize.None or Enum.AutomaticSize.X, Text = text, Font = Enum.Font.GothamBold, TextSize = 11, AutoButtonColor = false,
            ClipsDescendants = true, ZIndex = 9}, inner)
        if not width and not noPad then new("UIPadding", {PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12)}, b) end
        corner(b, 13)
        return b
    end

    function Page:Cycle(text, iconName, options, default, cb)
        local inner = self:_row(CARD_H)
        rowLabel(inner, text, 170, iconName)
        local idx = table.find(options, default) or 1
        -- fixed width, not AutomaticSize: the button's own .Text stays "" (the real text lives in the
        -- child label below), so AutomaticSize.X against an empty string collapsed the chip to near
        -- zero width and hid whatever option was selected — that was the "doesn't show what I picked" bug.
        local chipW = IS_TOUCH and 168 or 150
        local b = chip(inner, "", chipW, true)
        new("UIPadding", {PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 26)}, b)
        local lbl = new("TextLabel", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = options[idx], Font = Enum.Font.GothamBold, TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 9}, b)
        local arrow = new("TextLabel", {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.fromOffset(12, 12), BackgroundTransparency = 1,
            Text = "⌄", Font = Enum.Font.GothamBold, TextSize = 13, ZIndex = 9}, b)
        reg(function() b.BackgroundColor3 = T.card2 lbl.TextColor3 = T.accent3 arrow.TextColor3 = T.accent3 end)
        local function show(animate)
            lbl.Text = options[idx]
            if animate and Anim.full then lbl.TextTransparency = 1 tw(lbl, 0.14, {TextTransparency = 0}) end
        end
        local ctl = {}
        function ctl.Set(v, silent)
            local i = table.find(options, v)
            if not i then return end
            idx = i
            show(not silent)
            if not silent then pcall(cb, options[idx]) end
        end
        function ctl.Get() return options[idx] end
        b.Activated:Connect(function()
            Dropdown.openFor(b, arrow, options, options[idx], function(opt)
                ctl.Set(opt)
            end)
        end)
        return ctl
    end

    function Page:Button(text, _e, _b, cb)
        local inner = self:_row(CARD_H + 2)
        rowTexts[inner] = string.lower(text)
        local b = new("TextButton", {Position = UDim2.fromOffset(12, 6), Size = UDim2.new(1, -24, 1, -12), Text = text, Font = Enum.Font.GothamBold, TextSize = 12,
            AutoButtonColor = false, ClipsDescendants = true, ZIndex = 9}, inner)
        corner(b, 10)
        reg(function() b.BackgroundColor3 = T.accent b.TextColor3 = T.bg2 end)
        b.MouseEnter:Connect(function() tw(b, 0.12, {BackgroundColor3 = T.accent3}) end)
        b.MouseLeave:Connect(function() tw(b, 0.15, {BackgroundColor3 = T.accent}) end)
        b.Activated:Connect(function() ripple(b) pcall(cb) end)
    end

    function Page:Input(text, iconName, placeholder, default, cb)
        local inner = self:_row(CARD_H)
        rowLabel(inner, text, 170, iconName)
        local box = new("TextBox", {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(150, 26), Text = default or "",
            PlaceholderText = placeholder or "", Font = Enum.Font.GothamMedium, TextSize = 11, ClearTextOnFocus = false, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 9}, inner)
        corner(box, 13)
        local bs = strokeOf(box, 1, 1)
        reg(function() box.BackgroundColor3 = T.card2 box.TextColor3 = T.text box.PlaceholderColor3 = T.muted bs.Color = T.accent end)
        box.Focused:Connect(function() tw(bs, 0.15, {Transparency = 0.2}) end)
        box.FocusLost:Connect(function() tw(bs, 0.15, {Transparency = 1}) pcall(cb, box.Text) end)
    end

end

local isOpen, resizing = false, false
local openTok = 0
local DEFAULT_POS = UDim2.fromScale(0.5, 0.5)
local savedPos = DEFAULT_POS

local pill = new("TextButton", {Position = UDim2.fromScale(0.03, 0.14), Size = UDim2.fromOffset(84, 34), Text = "† YBI",
    Font = Enum.Font.GothamBlack, TextSize = 13, AutoButtonColor = false, ZIndex = 20}, gui)
corner(pill, 17)
local pillStroke = strokeOf(pill, 1.5, 0.2)
local pillGrad = new("UIGradient", {}, pillStroke)
reg(function() pill.BackgroundColor3 = T.bg pill.TextColor3 = T.text pillGrad.Color = accentSeq() end)

local function pillCenter()
    local sz = gui.AbsoluteSize
    local c = pill.AbsolutePosition + pill.AbsoluteSize * 0.5
    return UDim2.fromScale(c.X / math.max(sz.X, 1), c.Y / math.max(sz.Y, 1))
end

local function setOpen(open)
    if open == isOpen then return end
    if UI.closeDropdown then UI.closeDropdown() end
    isOpen = open
    openTok += 1
    local tok = openTok
    local base = autoScale() * userScale
    if not Anim.full then
        main.Visible = open
        if open then uiScale.Scale = base end
        return
    end
    animating = true
    if open then
        uiScale.Scale = base * 0.15
        main.Position = pillCenter()
        main.Visible = true
        local info = TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
        TweenService:Create(uiScale, info, {Scale = base}):Play()
        TweenService:Create(main, info, {Position = savedPos}):Play()
        task.delay(0.42, function() if openTok == tok then animating = false end end)
    else
        savedPos = main.Position
        local info = TweenInfo.new(0.26, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
        TweenService:Create(uiScale, info, {Scale = base * 0.1}):Play()
        TweenService:Create(main, info, {Position = pillCenter()}):Play()
        task.delay(0.28, function()
            if openTok == tok then main.Visible = false animating = false end
        end)
    end
end
local function toggleMenu() setOpen(not isOpen) end

do
    local dragging, moved, startIn, startPos = false, false, nil, nil
    pill.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging, moved, startIn = true, false, i.Position
            startPos = Vector2.new(pill.Position.X.Scale, pill.Position.Y.Scale)
        end
    end)
    track(UserInputService.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = Vector2.new(i.Position.X - startIn.X, i.Position.Y - startIn.Y)
            if d.Magnitude > 6 then moved = true end
            if moved then
                local sz = gui.AbsoluteSize
                pill.Position = UDim2.fromScale(math.clamp(startPos.X + d.X / sz.X, 0, 0.95), math.clamp(startPos.Y + d.Y / sz.Y, 0, 0.95))
            end
        end
    end))
    track(UserInputService.InputEnded:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) then
            dragging = false
            if not moved then toggleMenu() end
        end
    end))
end

local function dragWindow(handle)
    local dragging, startIn, startPos = false, nil, nil
    handle.InputBegan:Connect(function(i)
        if resizing or animating then return end
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            if UI.closeDropdown then UI.closeDropdown() end
            dragging, startIn = true, i.Position
            startPos = Vector2.new(main.Position.X.Scale, main.Position.Y.Scale)
        end
    end)
    track(UserInputService.InputChanged:Connect(function(i)
        if dragging and not resizing and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local sz = gui.AbsoluteSize
            main.Position = UDim2.fromScale(math.clamp(startPos.X + (i.Position.X - startIn.X) / sz.X, 0.03, 0.97),
                math.clamp(startPos.Y + (i.Position.Y - startIn.Y) / sz.Y, 0.03, 0.97))
        end
    end))
    track(UserInputService.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            if dragging then savedPos = main.Position end
            dragging = false
        end
    end))
end
dragWindow(UI.header)
dragWindow(UI.sidebar)

do
    local startIn, startSize, startPos
    UI.resizeBtn.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            if UI.closeDropdown then UI.closeDropdown() end
            resizing, startIn = true, i.Position
            startSize = Vector2.new(main.Size.X.Offset, main.Size.Y.Offset)
            startPos = Vector2.new(main.Position.X.Scale, main.Position.Y.Scale)
        end
    end)
    track(UserInputService.InputChanged:Connect(function(i)
        if resizing and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local sc = math.max(uiScale.Scale, 0.1)
            local nw = math.clamp(startSize.X + (i.Position.X - startIn.X) / sc, LIM.minW, LIM.maxW)
            local nh = math.clamp(startSize.Y + (i.Position.Y - startIn.Y) / sc, LIM.minH, LIM.maxH)
            main.Size = UDim2.fromOffset(nw, nh)
            local sz = gui.AbsoluteSize
            main.Position = UDim2.fromScale(startPos.X + ((nw - startSize.X) * sc * 0.5) / sz.X, startPos.Y + ((nh - startSize.Y) * sc * 0.5) / sz.Y)
        end
    end))
    track(UserInputService.InputEnded:Connect(function(i)
        if resizing and (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) then
            resizing = false
            savedPos = main.Position
            refreshScale()
        end
    end))
end

track(UserInputService.InputBegan:Connect(function(i, gp)
    if not gp and i.KeyCode == Enum.KeyCode.RightShift then toggleMenu() end
end))

local unload


-- ===== Build A Boat For Treasure: auto farm =====
-- Default-path origin (NOT measured on the current game build; verified at runtime):
--   Workspace.BoatStages.NormalStages.CaveStage1..10.DarknessPart  and  ...NormalStages.TheEnd.GoldenChest.Trigger
--   sources: public scripts (Stefanuk12/ROBLOX, lilmond/BABFT_Autofarm, xenoscripts/bloxscript4you).
-- Pacing: the loop now runs on Heartbeat instead of fixed task.wait() polling, and the chest hold exits
-- the moment the gold value changes instead of always waiting the full duration. Speed/AutoTune values
-- below are starting points I chose, not measured on this build; AutoTune adapts them from what it observes.
local HttpService = game:GetService("HttpService")

local function disconnectAllList(list)
    for i = #list, 1, -1 do pcall(function() list[i]:Disconnect() end) list[i] = nil end
end

local SPEED_PROFILES = {
    Safe = {dwell = 1.6, chestHold = 20, between = 4.0, glide = 140},
    Normal = {dwell = 1.0, chestHold = 14, between = 2.5, glide = 200},
    Fast = {dwell = 0.6, chestHold = 9, between = 1.2, glide = 280},
    Turbo = {dwell = 0.35, chestHold = 6, between = 0.5, glide = 380},
}
local FarmConfig = {
    Enabled = false, Source = "Auto", Move = "Teleport", Speed = "Fast", AutoTune = true,
    GlideSpeed = SPEED_PROFILES.Fast.glide,
    StageDwell = SPEED_PROFILES.Fast.dwell, ChestHold = SPEED_PROFILES.Fast.chestHold, BetweenRuns = SPEED_PROFILES.Fast.between,
    RespawnWait = 20, ForceReset = true, Jitter = 0.15, Noclip = true, AntiAfk = true,
}
-- adaptive per-stage timing used when AutoTune is on: shrinks after a successful run, grows back
-- after a failed one, clamped to the chosen Speed profile as a floor/ceiling. This is a local heuristic,
-- not a measurement of the game's real stage-advance timing, which I do not know.
local Auto = {dwell = FarmConfig.StageDwell, lastResult = true}
local function applySpeedProfile(name, resetAuto)
    local p = SPEED_PROFILES[name]
    if not p then return end
    FarmConfig.StageDwell, FarmConfig.ChestHold, FarmConfig.BetweenRuns, FarmConfig.GlideSpeed = p.dwell, p.chestHold, p.between, p.glide
    if resetAuto then Auto.dwell = p.dwell end
end
local Farm = {token = 0, runs = 0, state = "Off", note = nil, startT = 0, baseGold = nil, scanText = "No results yet", routeText = "Not checked"}
local Recorded = {}
local ROUTE_FILE = "YBI_BABFT_route.json"

do
    local noclipOn, noclipParts, noclipSaved, noclipChar, noclipAt = false, {}, {}, nil, 0
    local afkConn, goldVal, goldAt = nil, nil, -10

    local function currentChar()
        local ch = player.Character
        local root = ch and ch:FindFirstChild("HumanoidRootPart")
        local hum = ch and ch:FindFirstChildOfClass("Humanoid")
        if root and hum and hum.Health > 0 then return ch, root, hum end
        return nil
    end
    local function aborted(tok) return Farm.token ~= tok or unloaded or not FarmConfig.Enabled end
    local function rnd(base)
        local j = FarmConfig.Jitter
        if j <= 0 then return base end
        return base * (1 + (math.random() * 2 - 1) * j)
    end
    local function esc(s) return (tostring(s):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")) end
    Farm.esc = esc

    -- ---------- noclip на время забега ----------
    local function setNoclip(on)
        noclipOn = on
        if not on then
            for part, was in pairs(noclipSaved) do
                if part.Parent then part.CanCollide = was end
            end
            noclipSaved = {}
        end
    end
    track(RunService.Stepped:Connect(function()
        if not noclipOn then return end
        local ch = player.Character
        if not ch then return end
        local now = os.clock()
        if noclipChar ~= ch or now - noclipAt > 1 then
            noclipChar, noclipAt, noclipParts = ch, now, {}
            for _, p in ipairs(ch:GetDescendants()) do
                if p:IsA("BasePart") then noclipParts[#noclipParts + 1] = p end
            end
        end
        for i = 1, #noclipParts do
            local p = noclipParts[i]
            if p.CanCollide then
                if noclipSaved[p] == nil then noclipSaved[p] = true end
                p.CanCollide = false
            end
        end
    end))

    -- ---------- anti-AFK ----------
    function Farm.setAntiAfk(on)
        FarmConfig.AntiAfk = on
        if on and not afkConn then
            afkConn = track(player.Idled:Connect(function()
                pcall(function()
                    local vu = game:GetService("VirtualUser")
                    vu:CaptureController()
                    vu:ClickButton2(Vector2.new())
                end)
            end))
        elseif not on and afkConn then
            pcall(function() afkConn:Disconnect() end)
            afkConn = nil
        end
    end

    local function isNum(v) return v:IsA("IntValue") or v:IsA("NumberValue") end
    local function findGold()
        if goldVal and goldVal.Parent then return goldVal end
        goldVal = nil
        if os.clock() - goldAt < 5 then return nil end
        goldAt = os.clock()
        local ls = player:FindFirstChild("leaderstats")
        if ls then
            for _, c in ipairs(ls:GetChildren()) do
                if isNum(c) and string.find(string.lower(c.Name), "gold", 1, true) then goldVal = c return c end
            end
        end
        for _, c in ipairs(player:GetChildren()) do
            if not (c:IsA("PlayerGui") or c:IsA("Backpack") or c.Name == "PlayerScripts" or c.Name == "StarterGear") then
                for _, v in ipairs(c:GetDescendants()) do
                    if isNum(v) and string.find(string.lower(v.Name), "gold", 1, true) then goldVal = v return v end
                end
            end
        end
        if ls then
            for _, c in ipairs(ls:GetChildren()) do
                if isNum(c) then goldVal = c return c end
            end
        end
        return nil
    end

    local function resolveDefault()
        local route, missing = {}, {}
        local bs = Workspace:FindFirstChild("BoatStages")
        local ns = bs and bs:FindFirstChild("NormalStages")
        if not ns then return nil, "Workspace.BoatStages.NormalStages not found (different map or not loaded yet): use Scan or record a route" end
        for i = 1, 10 do
            local st = ns:FindFirstChild("CaveStage" .. i)
            local dp = st and st:FindFirstChild("DarknessPart")
            if dp and dp:IsA("BasePart") then
                route[#route + 1] = {part = dp, label = "CaveStage" .. i, kind = "stage"}
            else
                missing[#missing + 1] = "CaveStage" .. i
            end
        end
        local te = ns:FindFirstChild("TheEnd")
        local gc = te and te:FindFirstChild("GoldenChest")
        local trig = gc and gc:FindFirstChild("Trigger")
        if trig and trig:IsA("BasePart") then
            route[#route + 1] = {part = trig, label = "GoldenChest.Trigger", kind = "chest"}
        else
            missing[#missing + 1] = "TheEnd.GoldenChest.Trigger"
        end
        local note = nil
        if #missing > 0 then note = "Missing: " .. table.concat(missing, ", ") end
        return route, note
    end

    function Farm.buildRoute()
        if FarmConfig.Source == "Recorded" then
            local r = {}
            for _, p in ipairs(Recorded) do r[#r + 1] = {pos = p.pos, label = p.label, kind = p.kind} end
            return r, (#r == 0) and "Recorded route is empty" or nil
        end
        return resolveDefault()
    end

    local function cframeOf(e)
        if e.part then
            if e.part.Parent then return e.part.CFrame end
            return nil
        end
        return CFrame.new(e.pos)
    end

    function Farm.checkRoute()
        local route, note = Farm.buildRoute()
        if not route then Farm.routeText = note return false end
        local stages, chest = 0, 0
        for _, e in ipairs(route) do
            if e.kind == "chest" then chest += 1 else stages += 1 end
        end
        Farm.routeText = string.format("Source: %s • Stages: %d • Chest: %s%s", FarmConfig.Source, stages, chest > 0 and "found" or "missing", note and (" • " .. note) or "")
        return #route > 0 and chest > 0
    end

    -- Runs on Heartbeat (up to the game's frame rate) instead of a fixed task.wait(), so the hold is
    -- only as long as the configured duration actually needs, not padded by a polling interval.
    -- If earlyExitGold is set and AutoTune is on, the hold ends the instant the gold value changes
    -- (meaning the server has already registered the pickup), instead of always waiting the ceiling.
    local function holdAt(tok, entry, seconds, earlyExitGold)
        local t0 = os.clock()
        local startGold = nil
        if earlyExitGold and FarmConfig.AutoTune then
            local g = findGold()
            startGold = g and g.Value or nil
        end
        while true do
            if aborted(tok) then return false, false end
            local _, root = currentChar()
            if not root then return false, false end
            local cf = cframeOf(entry)
            if not cf then return false, false end
            root.CFrame = cf
            root.AssemblyLinearVelocity = Vector3.zero
            if startGold ~= nil then
                local g = findGold()
                if g and g.Value ~= startGold then return true, true end
            end
            if os.clock() - t0 >= seconds then return true, false end
            RunService.Heartbeat:Wait()
        end
    end

    local function glideTo(tok, entry)
        while true do
            if aborted(tok) then return false end
            local _, root = currentChar()
            if not root then return false end
            local cf = cframeOf(entry)
            if not cf then return false end
            local delta = cf.Position - root.Position
            local dist = delta.Magnitude
            if dist < 2 then return true end
            local dt = RunService.Heartbeat:Wait()
            local step = math.min(dist, FarmConfig.GlideSpeed * dt * 1.5)
            root.CFrame = CFrame.new(root.Position + delta.Unit * step) * (root.CFrame - root.CFrame.Position)
            root.AssemblyLinearVelocity = Vector3.zero
        end
    end

    local function runRoute(tok, route)
        local reachedChest, anyEarly = false, false
        for i, e in ipairs(route) do
            Farm.state = string.format("%s (%d/%d)%s", e.label, i, #route, FarmConfig.AutoTune and string.format(" • dwell %.2fs", Auto.dwell) or "")
            if FarmConfig.Move == "Glide" and not glideTo(tok, e) then return false, reachedChest end
            if e.kind == "chest" then reachedChest = true end
            local isChest = (e.kind == "chest")
            local dwell = isChest and FarmConfig.ChestHold or (FarmConfig.AutoTune and Auto.dwell or FarmConfig.StageDwell)
            local ok, early = holdAt(tok, e, rnd(dwell), isChest)
            if not ok then return false, reachedChest end
            if early then anyEarly = true end
        end
        return true, reachedChest, anyEarly
    end

    local function waitFor(tok, seconds)
        local t0 = os.clock()
        while os.clock() - t0 < seconds and Farm.token == tok and not unloaded do task.wait() end
    end

    -- waits for a new Character, event-driven instead of a 0.25s poll, so the farm resumes the instant
    -- Roblox actually respawns the player rather than up to a quarter-second late.
    local function waitRespawn(tok, oldCh, seconds)
        local fired = false
        local conn
        conn = player.CharacterAdded:Connect(function() fired = true end)
        local t0 = os.clock()
        while not fired and os.clock() - t0 < seconds and player.Character == oldCh and Farm.token == tok and not unloaded do task.wait() end
        conn:Disconnect()
        return player.Character ~= oldCh
    end

    local function farmLoop(tok)
        Farm.startT = os.clock()
        local g = findGold()
        Farm.baseGold = g and g.Value or nil
        while not aborted(tok) do
            if not currentChar() then
                Farm.state = "Waiting for character"
                task.wait(0.2)
            else
                local route, note = Farm.buildRoute()
                Farm.note = note
                local hasChest = false
                if route then for _, e in ipairs(route) do if e.kind == "chest" then hasChest = true end end end
                if not route or #route == 0 or not hasChest then
                    Farm.state = "Route not ready"
                    FarmConfig.Enabled = false
                    if Farm.onStop then Farm.onStop(note or "Route not ready: no chest point") end
                    break
                end
                setNoclip(FarmConfig.Noclip)
                local ok, reachedPoint = runRoute(tok, route)
                if aborted(tok) then break end
                -- reachedPoint only means the route LOOP got to the chest entry; it was set true before
                -- the chest hold even started, so a death during that hold (ok == false) still reported
                -- reachedPoint == true and was being counted as a win. That's why Turbo deaths kept
                -- looking like successful runs to AutoTune instead of making it back off.
                local success = ok and reachedPoint and currentChar() ~= nil
                if success then
                    Farm.runs += 1
                    if FarmConfig.AutoTune then
                        Auto.dwell = math.max(SPEED_PROFILES[FarmConfig.Speed].dwell * 0.5, Auto.dwell * 0.88)
                        Auto.lastResult = true
                    end
                    local oldCh = player.Character
                    Farm.state = "Waiting for respawn"
                    local respawned = waitRespawn(tok, oldCh, FarmConfig.RespawnWait)
                    if not respawned and player.Character == oldCh and FarmConfig.ForceReset and not aborted(tok) then
                        local _, _, hum = currentChar()
                        if hum then hum.Health = 0 end
                        waitRespawn(tok, oldCh, 15)
                    end
                    Farm.state = "Pause between runs"
                    waitFor(tok, rnd(FarmConfig.BetweenRuns))
                else
                    if FarmConfig.AutoTune then
                        Auto.dwell = math.min(SPEED_PROFILES[FarmConfig.Speed].dwell * 2.5, Auto.dwell * 1.35)
                        Auto.lastResult = false
                    end
                    Farm.state = reachedPoint and "Run interrupted (died at/near the chest)" or "Run interrupted (character died?)"
                    -- the character may already be dead here; wait for its own respawn instead of
                    -- immediately teleporting a corpse on the next loop iteration
                    local oldCh = player.Character
                    if currentChar() == nil then waitRespawn(tok, oldCh, FarmConfig.RespawnWait) end
                    waitFor(tok, 1.0)
                end
            end
        end
        if Farm.token == tok then
            setNoclip(false)
            Farm.state = "Off"
        end
    end

    function Farm.start()
        Farm.token += 1
        FarmConfig.Enabled = true
        local tok = Farm.token
        task.spawn(farmLoop, tok)
    end
    function Farm.stop()
        Farm.token += 1
        FarmConfig.Enabled = false
        setNoclip(false)
        Farm.state = "Off"
    end

    function Farm.infoText()
        local g = findGold()
        local goldTxt = "Gold value not found (no leaderstats / value named gold)"
        if g then
            local delta = Farm.baseGold and (g.Value - Farm.baseGold) or 0
            goldTxt = string.format("%s = <b>%s</b> (%s%s this farm session)", esc(g.Name), tostring(g.Value), delta >= 0 and "+" or "", tostring(delta))
        end
        local secs = FarmConfig.Enabled and (os.clock() - Farm.startT) or 0
        local tuneTxt = FarmConfig.AutoTune and string.format(" • AutoTune dwell: %.2fs", Auto.dwell) or ""
        return string.format("State: <b>%s</b>\nRuns: <b>%d</b> • Uptime: %d:%02d%s\n%s\nRoute: %s",
            esc(Farm.state), Farm.runs, math.floor(secs / 60), math.floor(secs % 60), tuneTxt, goldTxt, esc(Farm.routeText))
    end

    function Farm.record(kind)
        local _, root = currentChar()
        if not root then return false, "No character" end
        if #Recorded >= 64 then return false, "Maximum 64 points" end
        local n = 0
        for _, p in ipairs(Recorded) do if p.kind == "stage" then n += 1 end end
        Recorded[#Recorded + 1] = {pos = root.Position, kind = kind, label = (kind == "chest") and "Chest" or ("Stage " .. (n + 1))}
        return true, #Recorded
    end
    function Farm.undo() Recorded[#Recorded] = nil end
    function Farm.clear() Recorded = {} end
    function Farm.recordedCount() return #Recorded end
    function Farm.save()
        if type(writefile) ~= "function" then return false, "writefile is not available on this executor" end
        local pts = {}
        for _, p in ipairs(Recorded) do pts[#pts + 1] = {x = p.pos.X, y = p.pos.Y, z = p.pos.Z, kind = p.kind, label = p.label} end
        local ok, err = pcall(function() writefile(ROUTE_FILE, HttpService:JSONEncode({v = 1, points = pts})) end)
        return ok, ok and #pts or tostring(err)
    end
    function Farm.load()
        if type(readfile) ~= "function" or type(isfile) ~= "function" then return false, "readfile/isfile are not available" end
        if not isfile(ROUTE_FILE) then return false, "Route file not found" end
        local ok, data = pcall(function() return HttpService:JSONDecode(readfile(ROUTE_FILE)) end)
        if not ok or type(data) ~= "table" or type(data.points) ~= "table" then return false, "File is corrupted" end
        local new = {}
        for _, p in ipairs(data.points) do
            if type(p) == "table" and type(p.x) == "number" and type(p.y) == "number" and type(p.z) == "number"
                and p.x == p.x and p.y == p.y and p.z == p.z and math.abs(p.x) < 1e6 and math.abs(p.y) < 1e6 and math.abs(p.z) < 1e6
                and (p.kind == "stage" or p.kind == "chest") then
                new[#new + 1] = {pos = Vector3.new(p.x, p.y, p.z), kind = p.kind, label = tostring(p.label or p.kind)}
            end
            if #new >= 64 then break end
        end
        Recorded = new
        return true, #new
    end
    function Farm.recordedText()
        if #Recorded == 0 then return "No recorded points" end
        local lines = {}
        for i, p in ipairs(Recorded) do
            lines[#lines + 1] = string.format("%d. %s  (%.0f, %.0f, %.0f)", i, p.label, p.pos.X, p.pos.Y, p.pos.Z)
        end
        return esc(table.concat(lines, "\n"))
    end

    function Farm.gotoPoint(i)
        local route, note = Farm.buildRoute()
        if not route or not route[i] then return false, note or "No point with that number" end
        local _, root = currentChar()
        local cf = cframeOf(route[i])
        if not root or not cf then return false, "No character or point" end
        root.CFrame = cf
        root.AssemblyLinearVelocity = Vector3.zero
        return true, route[i].label
    end

    local scanBusy = false
    function Farm.scan(patternsText, done)
        if scanBusy then return end
        scanBusy = true
        task.spawn(function()
            local pats = {}
            for w in string.gmatch(string.lower(patternsText or ""), "[^,%s]+") do pats[#pats + 1] = w end
            if #pats == 0 then pats = {"stage", "chest", "darkness", "theend"} end
            local out, n = {}, 0
            for _, inst in ipairs(Workspace:GetDescendants()) do
                n += 1
                if n % 1500 == 0 then task.wait() if unloaded then return end end
                if inst:IsA("BasePart") or inst:IsA("Model") then
                    local nm = string.lower(inst.Name)
                    for _, p in ipairs(pats) do
                        if string.find(nm, p, 1, true) then
                            local pos = inst:IsA("BasePart") and inst.Position or inst:GetPivot().Position
                            out[#out + 1] = string.format("%s  (%.0f, %.0f, %.0f)", inst:GetFullName(), pos.X, pos.Y, pos.Z)
                            break
                        end
                    end
                end
                if #out >= 60 then break end
            end
            scanBusy = false
            Farm.scanText = (#out > 0) and (esc(table.concat(out, "\n")) .. string.format("\n\nObjects scanned: %d", n)) or string.format("Nothing found (%d objects scanned)", n)
            if done then done(#out) end
        end)
    end
end
Farm.setAntiAfk(FarmConfig.AntiAfk)

local Stat = {}
do
    local sessionStart = os.clock()
    local placeName = "…"
    task.spawn(function()
        local ok, info = pcall(function() return game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId) end)
        if ok and type(info) == "table" and info.Name then placeName = tostring(info.Name) end
    end)
    local function esc(s) return Farm.esc(s) end
    local function yn(b) return b and "Yes" or "No" end
    local function fmtTime(sec)
        sec = math.max(0, math.floor(sec))
        return string.format("%d:%02d:%02d", math.floor(sec / 3600), math.floor(sec / 60) % 60, sec % 60)
    end

    function Stat.user()
        local hidden = UI.isNickHidden()
        local membership = "Standard"
        pcall(function() membership = player.MembershipType.Name end)
        local device = IS_TOUCH and "Mobile (touch)" or "PC"
        pcall(function()
            if UserInputService.GamepadEnabled and not UserInputService.KeyboardEnabled and not UserInputService.TouchEnabled then device = "Console / gamepad" end
        end)
        local vp = Workspace.CurrentCamera and Workspace.CurrentCamera.ViewportSize
        return string.format("Display name: <b>%s</b>\nUsername: <b>%s</b>\nUser ID: <b>%s</b>\nAccount age: <b>%s days</b>\nMembership: <b>%s</b>\nLocale: <b>%s</b>\nPlatform: <b>%s</b>%s",
            hidden and "Hidden" or esc(player.DisplayName), hidden and "Hidden" or esc(player.Name), hidden and "Hidden" or tostring(player.UserId),
            tostring(player.AccountAge), esc(membership), esc(player.LocaleId), device, vp and string.format(" • %dx%d", vp.X, vp.Y) or "")
    end

    function Stat.inj()
        local rbx = "unknown"
        pcall(function() rbx = version() end)
        local fs = type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function"
        return string.format("Injector: <b>%s</b>\nRoblox client: <b>%s</b>\nFile system: <b>%s</b> • gethui: <b>%s</b> • newcclosure: <b>%s</b>\nhookfunction: <b>%s</b> • hookmetamethod: <b>%s</b> • fireproximityprompt: <b>%s</b>\nHTTP request: <b>%s</b> • setclipboard: <b>%s</b> • Drawing: <b>%s</b>",
            esc(executorName()), esc(rbx), yn(fs), yn(type(gethui) == "function"), yn(type(newcclosure) == "function"),
            yn(type(hookfunction) == "function"), yn(type(hookmetamethod) == "function"), yn(type(fireproximityprompt) == "function"),
            yn(type(request) == "function" or type(http_request) == "function"), yn(type(setclipboard) == "function"), yn(type(Drawing) == "table" or type(Drawing) == "userdata"))
    end

    function Stat.game()
        local priv = (game.PrivateServerId ~= "") and "Private server" or "Public server"
        local job = (game.JobId ~= "") and game.JobId or "(none)"
        return string.format("Place: <b>%s</b>\nPlace ID: <b>%s</b> • Game ID: <b>%s</b>\nServer: <b>%s</b> • Players: <b>%d/%d</b>\nJob ID: %s",
            esc(placeName), tostring(game.PlaceId), tostring(game.GameId), priv, #Players:GetPlayers(), Players.MaxPlayers, esc(job))
    end

    function Stat.live()
        local mem
        pcall(function() mem = math.floor(game:GetService("Stats"):GetTotalMemoryUsageMb() + 0.5) end)
        return string.format("FPS: <b>%s</b> • Ping: <b>%s</b> • Memory: <b>%s</b>\nScript session: <b>%s</b> • Server uptime: <b>%s</b>\nAuto Farm: <b>%s</b> • Runs: <b>%d</b>",
            Farm.fps and tostring(math.floor(Farm.fps + 0.5)) or "…", Farm.ping and (tostring(Farm.ping) .. " ms") or "—", mem and (tostring(mem) .. " MB") or "—",
            fmtTime(os.clock() - sessionStart), fmtTime(Workspace.DistributedGameTime), esc(Farm.state), Farm.runs)
    end
end


-- ===== Fling: general physics-based fling (teleport near target + extreme velocity) =====
-- Not a BABFT-specific remote exploit: this is the same technique used across most public Roblox fling
-- scripts — abusing Roblox's own collision resolution by moving your HumanoidRootPart into another
-- player's hitbox with a huge AssemblyLinearVelocity/AssemblyAngularVelocity, so the physics engine
-- "resolves" the overlap by launching one or both characters. It does NOT read or write any BABFT remote,
-- so the same logic works the same in any game.
--
-- This version folds in techniques from a public PUSH/SPIN fling script the user supplied (its own GUI
-- was dropped; only the mechanics below are reused): Humanoid.PlatformStand while active so the character
-- controller stops fighting the forced CFrame/velocity each frame, reduced self-collision (root/torso only)
-- so your own limbs don't snag on the target, a velocity-lead term so a moving target is still tracked, a
-- real BodyAngularVelocity constraint for Spin mode (enforced by the physics solver every step, not just
-- once per Heartbeat), a temporary NaN FallenPartsDestroyHeight guard so extreme physics can't delete your
-- own character, and auto-stop once the target's observed velocity/height suggests a launch happened.
local FlingConfig = {Enabled = false, Mode = "Nearest", TargetNick = "", Power = 95, Spin = true, AutoStop = true}
local Fling = {}

do
    local Ent = {}
    local function bindChar(e, char)
        e.char, e.root, e.hum = char, nil, nil
        if not char then return end
        task.spawn(function()
            local root = char:WaitForChild("HumanoidRootPart", 10)
            local hum = char:WaitForChild("Humanoid", 10)
            if e.char == char then e.root, e.hum = root, hum end
        end)
    end
    local function addEnt(plr)
        if plr == player or Ent[plr] then return end
        local e = {plr = plr}
        Ent[plr] = e
        track(plr.CharacterAdded:Connect(function(c) bindChar(e, c) end))
        track(plr.CharacterRemoving:Connect(function() bindChar(e, nil) end))
        if plr.Character then bindChar(e, plr.Character) end
    end
    for _, p in ipairs(Players:GetPlayers()) do addEnt(p) end
    track(Players.PlayerAdded:Connect(addEnt))
    track(Players.PlayerRemoving:Connect(function(plr) Ent[plr] = nil end))

    local function valid(plr)
        local e = plr and Ent[plr]
        return e ~= nil and e.root ~= nil and e.root.Parent ~= nil and e.hum ~= nil and e.hum.Health > 0
    end
    local function findByNick(q)
        q = string.lower((q or ""):gsub("^%s+", ""):gsub("%s+$", ""))
        if q == "" then return nil end
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= player and (string.lower(plr.Name) == q or string.lower(plr.DisplayName) == q) then return plr end
        end
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= player and (string.find(string.lower(plr.Name), q, 1, true) or string.find(string.lower(plr.DisplayName), q, 1, true)) then return plr end
        end
        return nil
    end
    local function pickTarget(myRoot)
        if FlingConfig.Mode == "ByNick" then
            local p = findByNick(FlingConfig.TargetNick)
            return valid(p) and p or nil
        end
        local cands, best, bestD = {}, nil, math.huge
        for plr in pairs(Ent) do
            if valid(plr) then
                cands[#cands + 1] = plr
                if myRoot then
                    local d = (Ent[plr].root.Position - myRoot.Position).Magnitude
                    if d < bestD then best, bestD = plr, d end
                end
            end
        end
        if #cands == 0 then return nil end
        if FlingConfig.Mode == "Random" then return cands[math.random(1, #cands)] end
        return best
    end

    -- Ground truth about who actually gets thrown: Roblox gives each player's client physics authority
    -- (network ownership) only over their OWN character. Our client can force our own HumanoidRootPart to
    -- overlap the target's, but we have no authority to move the target's body — their own client (or the
    -- server) owns that. So the overlap we create gets resolved almost entirely on OUR side: Roblox pushes
    -- US out of the target, not them. I can't make a client-side script reliably throw someone else's
    -- actual, server-replicated position — that would need authority this script doesn't have.
    local tok = 0
    local saved = nil -- {cframe, walkSpeed, destroyHeight, collide = {[part] = bool}}
    local spinConstraint = nil

    local function cleanupBodyMovers(root)
        if not root then return end
        for _, obj in ipairs(root:GetChildren()) do
            if obj:IsA("BodyAngularVelocity") or obj:IsA("BodyVelocity") or obj:IsA("BodyThrust") then obj:Destroy() end
        end
        spinConstraint = nil
    end

    local function restoreSelf()
        local ch = player.Character
        local root = ch and ch:FindFirstChild("HumanoidRootPart")
        local hum = ch and ch:FindFirstChildOfClass("Humanoid")
        if saved then
            if saved.collide then
                for part, was in pairs(saved.collide) do
                    if part and part.Parent then part.CanCollide = was end
                end
            end
            Workspace.FallenPartsDestroyHeight = saved.destroyHeight or Workspace.FallenPartsDestroyHeight
        end
        if root then
            cleanupBodyMovers(root)
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
            -- restore to wherever we were standing BEFORE fling started: guaranteed not overlapping
            -- anything, which is what actually fixes "it throws me when I stop" (the previous version
            -- tried to step away from the target instead; restoring the pre-fling spot is more robust)
            if saved and saved.cframe then root.CFrame = saved.cframe end
        end
        if hum then
            hum.PlatformStand = false
            pcall(function() hum:ChangeState(Enum.HumanoidStateType.GettingUp) end)
            if saved and saved.walkSpeed then hum.WalkSpeed = saved.walkSpeed end
        end
        saved = nil
    end

    function Fling.start()
        tok += 1
        local my = tok
        FlingConfig.Enabled = true
        local ang = 0

        local ch = player.Character
        local root = ch and ch:FindFirstChild("HumanoidRootPart")
        local hum = ch and ch:FindFirstChildOfClass("Humanoid")
        saved = {destroyHeight = Workspace.FallenPartsDestroyHeight}
        if root then
            saved.cframe = root.CFrame
            saved.collide = {}
            for _, part in ipairs(ch:GetDescendants()) do
                if part:IsA("BasePart") then
                    saved.collide[part] = part.CanCollide
                    -- keep only the root/torso solid so our other limbs don't snag on the target
                    part.CanCollide = (part.Name == "HumanoidRootPart" or part.Name == "Torso" or part.Name == "UpperTorso")
                end
            end
        end
        if hum then saved.walkSpeed = hum.WalkSpeed end
        -- guards against our own character being destroyed by the extreme, repeated physics overlap;
        -- restored in restoreSelf(). NaN never compares true against any number, so the height check
        -- that would normally delete fallen parts never fires while this is in effect.
        Workspace.FallenPartsDestroyHeight = 0 / 0

        task.spawn(function()
            while FlingConfig.Enabled and tok == my and not unloaded do
                local dt = RunService.Heartbeat:Wait()
                local ch2 = player.Character
                local root2 = ch2 and ch2:FindFirstChild("HumanoidRootPart")
                local hum2 = ch2 and ch2:FindFirstChildOfClass("Humanoid")
                if root2 and hum2 and hum2.Health > 0 then
                    local tgt = pickTarget(root2)
                    local e = tgt and Ent[tgt]
                    local tRoot = e and e.root
                    if tRoot and tRoot.Parent then
                        hum2.PlatformStand = true
                        ang = (ang + FlingConfig.Power * dt * 0.35) % (2 * math.pi)
                        -- lead the target's own current velocity so a moving target is still tracked,
                        -- then snap back INTO their hitbox every single frame with a small orbiting
                        -- wobble instead of only once, so Roblox never gets to settle the overlap
                        local lead = tRoot.AssemblyLinearVelocity * 0.08
                        local wobble = Vector3.new(math.sin(ang) * 0.9, 0.15, math.cos(ang) * 0.9)
                        root2.CFrame = CFrame.new(tRoot.Position + lead + wobble) * CFrame.Angles(ang * 3, ang * 4, ang * 2)
                        local outDir = Vector3.new(math.sin(ang), 1.1, math.cos(ang))
                        if FlingConfig.Spin then
                            -- a real constraint, enforced by the physics solver every physics step (not
                            -- just whenever our Heartbeat happens to run), for a steadier spin than
                            -- re-setting AssemblyAngularVelocity by hand every frame
                            if not spinConstraint or not spinConstraint.Parent then
                                spinConstraint = Instance.new("BodyAngularVelocity")
                                spinConstraint.Name = "YBI_FlingSpin"
                                spinConstraint.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
                                spinConstraint.P = math.huge
                                spinConstraint.Parent = root2
                            end
                            spinConstraint.AngularVelocity = Vector3.new(FlingConfig.Power * 7, FlingConfig.Power * 7, FlingConfig.Power * 7)
                            root2.AssemblyLinearVelocity = Vector3.zero
                        else
                            cleanupBodyMovers(root2)
                            root2.AssemblyLinearVelocity = outDir * FlingConfig.Power * 22
                        end

                        -- auto-stop once the target's OWN observed velocity or a big height drop suggests
                        -- a launch happened. This reflects what OUR client sees, same caveat as above: it
                        -- is not proof their real, server-side position actually moved.
                        if FlingConfig.AutoStop then
                            local tSpeed = tRoot.AssemblyLinearVelocity.Magnitude
                            if tSpeed > 180 or tRoot.Position.Y < -200 then
                                task.defer(function() if FlingConfig.Enabled then Fling.stop() end end)
                            end
                        end
                    else
                        hum2.PlatformStand = false
                        cleanupBodyMovers(root2)
                        root2.AssemblyLinearVelocity = Vector3.zero
                        root2.AssemblyAngularVelocity = Vector3.zero
                    end
                end
            end
        end)
    end

    function Fling.stop()
        tok += 1
        FlingConfig.Enabled = false
        restoreSelf()
    end

    local onceTok = 0
    function Fling.once(mode, seconds)
        local found = false
        for plr in pairs(Ent) do
            if valid(plr) and (mode == "Nearest" or Ent[plr].role == nil) then found = true end
        end
        if mode == "ByNick" then found = valid(findByNick(FlingConfig.TargetNick)) end
        if not found then return false, "No valid target found" end
        onceTok += 1
        local tok2 = onceTok
        FlingConfig.Mode = mode
        Fling.start()
        task.delay(seconds or 3, function()
            if onceTok == tok2 then Fling.stop() end
        end)
        return true
    end
end

local unload
local farmInfo, routeInfo, recInfo, scanInfo
local statUser, statInj, statGame, statLive

do
    local farmToggle
    Farm.onStop = function(msg)
        if farmToggle then farmToggle.Set(false, true) end
        UI.toast(msg)
    end

    local mc = UI.newCategory("Main", "home", "User, injector and session")
    local ms = mc:SubTab("Status")
    ms:Section("User")
    statUser = ms:Info(Stat.user())
    ms:Section("Injector")
    statInj = ms:Info(Stat.inj())
    ms:Section("Game & Server")
    statGame = ms:Info(Stat.game())
    ms:Section("Session")
    statLive = ms:Info(Stat.live())

    -- Auto Farm
    local fc = UI.newCategory("Auto Farm", "rocket", "Build A Boat For Treasure")
    local fm = fc:SubTab("Farm")
    fm:Section("Gold Auto Farm")
    farmToggle = fm:Toggle("Auto Farm", "rocket", false, function(v)
        if v then
            if not Farm.checkRoute() then
                farmToggle.Set(false, true)
                UI.toast("Route is not ready: see the Route tab")
                return
            end
            Farm.runs = 0
            Farm.start()
            UI.toast("Auto Farm started")
        else
            Farm.stop()
            UI.toast("Auto Farm stopped")
        end
    end)
    farmInfo = fm:Info("…")
    fm:Section("Speed")
    local dwellCtl, chestCtl, betweenCtl, glideCtl
    fm:Cycle("Speed profile", "gauge", {"Safe", "Normal", "Fast", "Turbo"}, FarmConfig.Speed, function(v)
        FarmConfig.Speed = v
        applySpeedProfile(v, true)
        if dwellCtl then dwellCtl.Set(FarmConfig.StageDwell, true) end
        if chestCtl then chestCtl.Set(FarmConfig.ChestHold, true) end
        if betweenCtl then betweenCtl.Set(FarmConfig.BetweenRuns, true) end
        if glideCtl then glideCtl.Set(FarmConfig.GlideSpeed, true) end
        UI.toast("Speed profile: " .. v)
    end)
    fm:Toggle("Auto-Tune (adapts stage timing, exits chest hold early on gold change)", "activity", FarmConfig.AutoTune, function(v)
        FarmConfig.AutoTune = v
        Auto.dwell = FarmConfig.StageDwell
    end)
    fm:Section("Movement")
    fm:Cycle("Movement method", "move", {"Teleport", "Glide"}, FarmConfig.Move, function(v) FarmConfig.Move = v end)
    glideCtl = fm:Slider("Glide speed (uncalibrated)", "gauge", 40, 500, FarmConfig.GlideSpeed, 0, " st/s", function(v) FarmConfig.GlideSpeed = v end)
    dwellCtl = fm:Slider("Stage dwell time (ceiling; AutoTune adapts below it)", "timer", 0.2, 6, FarmConfig.StageDwell, 2, " s", function(v) FarmConfig.StageDwell = v Auto.dwell = v end)
    chestCtl = fm:Slider("Chest hold time (ceiling; exits early on gold change)", "lock", 2, 60, FarmConfig.ChestHold, 1, " s", function(v) FarmConfig.ChestHold = v end)
    betweenCtl = fm:Slider("Pause between runs", "timer", 0.2, 15, FarmConfig.BetweenRuns, 2, " s", function(v) FarmConfig.BetweenRuns = v end)
    fm:Section("Respawn & behavior")
    fm:Slider("Respawn wait after chest", "refresh", 5, 60, FarmConfig.RespawnWait, 0, " s", function(v) FarmConfig.RespawnWait = v end)
    fm:Toggle("Force reset if the game doesn't respawn you", "power", FarmConfig.ForceReset, function(v) FarmConfig.ForceReset = v end)
    fm:Slider("Wait randomization (jitter)", "dices", 0, 50, FarmConfig.Jitter * 100, 0, "%", function(v) FarmConfig.Jitter = v / 100 end)
    fm:Toggle("Noclip during run", "ghost", FarmConfig.Noclip, function(v) FarmConfig.Noclip = v end)
    fm:Toggle("Anti-AFK", "person", FarmConfig.AntiAfk, function(v) Farm.setAntiAfk(v) end)
    fm:Section("About speed")
    fm:Info("The loop now runs on Heartbeat instead of task.wait() polling, respawn detection is event-driven (CharacterAdded) instead of checking every 0.25s, and the chest hold exits the moment the gold value changes. AutoTune narrows the stage dwell after a successful run and widens it again after a failed one, clamped to the chosen Speed profile. None of this is measured on the real game build — if runs start failing, pick a safer Speed profile or turn AutoTune off.")

    local rt = fc:SubTab("Route")
    rt:Section("Route source")
    rt:Cycle("Source", "layers", {"Auto", "Recorded"}, FarmConfig.Source, function(v) FarmConfig.Source = v Farm.checkRoute() end)
    rt:Button("Check route", "check", "", function()
        local ok = Farm.checkRoute()
        UI.toast(ok and "Route is ready" or "Route is not ready")
    end)
    routeInfo = rt:Info("…")
    rt:Section("Record your own route (stand on a point and press)")
    rt:Button("Record point: stage", "pin", "", function()
        local ok, r = Farm.record("stage")
        UI.toast(ok and ("Points recorded: " .. r) or r)
    end)
    rt:Button("Record point: chest (end)", "crown", "", function()
        local ok, r = Farm.record("chest")
        UI.toast(ok and ("Points recorded: " .. r) or r)
    end)
    rt:Button("Delete last point", "trash", "", function() Farm.undo() end)
    rt:Button("Clear route", "trash", "", function() Farm.clear() end)
    rt:Button("Save to file", "save", "", function()
        local ok, r = Farm.save()
        UI.toast(ok and ("Points saved: " .. r) or ("Not saved: " .. r))
    end)
    rt:Button("Load from file", "refresh", "", function()
        local ok, r = Farm.load()
        UI.toast(ok and ("Points loaded: " .. r) or ("Not loaded: " .. r))
    end)
    recInfo = rt:Info("…")
    rt:Section("Test a point")
    local testIdx = 1
    rt:Slider("Point number", "target", 1, 30, 1, 0, "", function(v) testIdx = v end)
    rt:Button("Teleport to selected point", "locate", "", function()
        local ok, r = Farm.gotoPoint(testIdx)
        UI.toast(ok and ("TP: " .. r) or r)
    end)

    local sc = fc:SubTab("Scan")
    sc:Section("Search Workspace objects (read-only)")
    local patterns = "stage, chest, darkness, theend"
    sc:Input("Name patterns (comma-separated)", "search", "stage, chest", patterns, function(t) patterns = t end)
    sc:Button("Scan Workspace", "scan", "", function()
        UI.toast("Scanning…")
        Farm.scan(patterns, function(n) UI.toast("Scan finished: " .. n .. " matches") end)
    end)
    scanInfo = sc:Info("…")

    local flC = UI.newCategory("Fling", "bomb", "Physics fling (not BABFT-specific)")
    local flt = flC:SubTab("Fling")
    flt:Section("Target")
    local flingToggle
    flt:Cycle("Target mode", "target", {"Nearest", "Random", "ByNick"}, FlingConfig.Mode, function(v) FlingConfig.Mode = v end)
    flt:Input("Target nick (for ByNick)", "search", "Username or display name", FlingConfig.TargetNick, function(t) FlingConfig.TargetNick = t end)
    flt:Section("Fling")
    flingToggle = flt:Toggle("Enable fling", "bomb", false, function(v)
        if v then Fling.start() else Fling.stop() end
    end)
    flt:Slider("Power", "flame", 20, 250, FlingConfig.Power, 0, "", function(v) FlingConfig.Power = v end)
    flt:Cycle("Mode", "tornado", {"Push", "Spin"}, FlingConfig.Spin and "Spin" or "Push", function(v) FlingConfig.Spin = (v == "Spin") end)
    flt:Toggle("Auto-stop when a launch is detected", "activity", FlingConfig.AutoStop, function(v) FlingConfig.AutoStop = v end)
    flt:Section("Quick actions")
    flt:Button("Fling nearest once (3s)", "bomb", "", function()
        local ok, err = Fling.once("Nearest", 3)
        UI.toast(ok and "Flinging nearest for 3s" or err)
    end)
    flt:Button("Fling by nick once (3s)", "bomb", "", function()
        local ok, err = Fling.once("ByNick", 3)
        UI.toast(ok and "Flinging target for 3s" or err)
    end)
    flt:Section("About")
    flt:Info("Push mode launches outward on a rotating heading; Spin mode drives a real angular-velocity constraint for a steadier spin, enforced by the physics engine every step instead of being re-set by hand each frame. Both re-snap into the target's hitbox every frame (with a velocity-lead so a moving target is still tracked) while your own limb collision is reduced to just root/torso, so you don't snag on them. <b>Honest limitation:</b> Roblox only gives your client physics authority over your own character, not other players'. Overlapping yourself with someone else mostly gets resolved on YOUR side, so this is expected to throw you more reliably than it throws them — I can't make a client script genuinely move another player's real, server-replicated position. Auto-stop watches the target's own observed velocity/height and turns fling off once it looks like a launch happened, but that reflects what YOUR client sees, not proof of their real position. Stopping restores you to exactly where you stood before fling started, so it shouldn't launch you anymore either.")

    -- Settings
    local setC = UI.newCategory("Settings", "settings", "Theme, animations and window")
    local lk = setC:SubTab("Appearance")
    lk:Section("Theme")
    lk:Cycle("Theme", "palette", ThemeOrder, "Winter", function(v) applyTheme(v) UI.toast("Theme: " .. v) end)
    lk:Cycle("Animations", "wand", {"Full", "Lite"}, "Full", function(v)
        Anim.full = (v == "Full")
        Snow.setEnabled(Anim.full)
        UI.toast(Anim.full and "Animations: full" or "Lite: reduced animations")
    end)
    lk:Section("Snow")
    lk:Toggle("Background snowfall", "snowflake", true, function(v) Snow.setEnabled(v) end)
    lk:Slider("Snow density", "sliders", 0.2, 1, 1, 2, "x", function(v) Snow.setDensity(v) end)
    lk:Toggle("Snow burst when switching tabs", "wand", true, function(v) Snow.burstOn = v end)
    lk:Section("Layout")
    lk:Toggle("Wide sidebar", "layers", true, function(v) UI.setSidebar(v) end)
    lk:Cycle("Columns", "layers", {"2 columns", "1 column"}, UI.columns == 2 and "2 columns" or "1 column", function(v) UI.setColumns(v == "2 columns" and 2 or 1) end)
    lk:Slider("Menu scale", "maximize", 0.6, 1.3, 1, 2, "x", function(v) userScale = v refreshScale() end)
    local ic = setC:SubTab("Icons")
    ic:Section("Icon mode")
    ic:Cycle("Icons", "toggle", {"Assets", "Symbols"}, "Assets", function(v)
        UI.setIconMode(v)
        UI.toast(v == "Assets" and "Icons: rbxassetid (some may show as squares, see Help below)" or "Icons: symbols")
    end)
    ic:Section("Custom icons by name")
    local pendingName = ""
    ic:Input("Icon name", "tag", "rocket, settings, home…", "", function(t) pendingName = string.lower((t:gsub("%s+", ""))) end)
    ic:Input("rbxassetid for it", "image", "digits; empty = default", "", function(t)
        if pendingName == "" then UI.toast("Enter the icon name first") return end
        local ok, err = UI.overrideIcon(pendingName, t)
        if ok then
            UI.saveSettings()
            UI.toast("Icon \"" .. pendingName .. "\" updated")
        else
            UI.toast(err)
        end
    end)
    ic:Button("Reset all custom icons", "trash", "", function()
        UI.resetIcons()
        UI.saveSettings()
        UI.toast("Custom icons reset")
    end)
    ic:Section("Help")
    ic:Info("<b>Assets</b> (default) uses a public Lucide icon pack (rbxassetid) — it's a few years old, and Roblox can remove individual uploaded assets over time (moderation, deleted accounts); I have no way to check each one's current status from outside the game. The script checks each asset's real load status (not just a timeout) and automatically falls back to the <b>Symbols</b> character for any icon that actually fails to load. Switch to Symbols entirely if you'd rather skip asset loading altogether.\nAvailable names: " .. table.concat(UI.iconNames(), ", "))
    local wn = setC:SubTab("Window")
    wn:Section("Window controls")
    wn:Button("Reset size and position", "refresh", "", function()
        main.Size = UDim2.fromOffset(WIN_W, WIN_H)
        main.Position = DEFAULT_POS
        savedPos = DEFAULT_POS
        refreshScale()
    end)
    wn:Button("Unload script", "power", "", function() unload() end)
    local pv = setC:SubTab("Privacy")
    pv:Section("Profile")
    pv:Toggle("Hide Roblox name and avatar", "eyeoff", false, UI.setNickHidden)
end

unload = function()
    if unloaded then return end
    unloaded = true
    Farm.stop()
    disconnectAllList(conns)
    pcall(function() gui:Destroy() end)
    if ENV.__YBI_HUB_UNLOAD == unload then ENV.__YBI_HUB_UNLOAD = nil end
end
ENV.__YBI_HUB_UNLOAD = unload

UI.dotMin.Activated:Connect(function() setOpen(false) end)
UI.dotClose.Activated:Connect(unload)
Snow.setDensity(1)
UI.selectCategory("Main")

local elapsed, accUI, accFps, accScale, accInfo, accStat, frames, lowFps = 0, 0, 0, 0, 0, 0, 0, 0
local lastStat = {}
local lastFarmTxt, lastRecTxt, lastScanTxt, lastRecList = "", "", "", ""
track(RunService.Heartbeat:Connect(function(dt)
    if unloaded then return end
    elapsed += dt accUI += dt accFps += dt accScale += dt accInfo += dt accStat += dt
    frames += 1

    if accUI >= 1 / 15 then
        local step = accUI
        accUI = 0
        if isOpen and Anim.full then
            borderGrad.Rotation = (borderGrad.Rotation + 60 * step) % 360
            pillGrad.Rotation = (pillGrad.Rotation + 100 * step) % 360
            UI.wordmarkGrad.Rotation = (UI.wordmarkGrad.Rotation + 40 * step) % 360
            Snow.step(step, elapsed)
        end
    end
    if accScale >= 1 then accScale = 0 refreshScale() end

    if accInfo >= 0.5 and isOpen then
        accInfo = 0
        local t = Farm.infoText()
        if t ~= lastFarmTxt then lastFarmTxt = t farmInfo.SetText(t) end
        local r = Farm.routeText
        if r ~= lastRecTxt then lastRecTxt = r routeInfo.SetText(r) end
        local rc = Farm.recordedText()
        if rc ~= lastRecList then lastRecList = rc recInfo.SetText(rc) end
        if Farm.scanText ~= lastScanTxt then lastScanTxt = Farm.scanText scanInfo.SetText(Farm.scanText) end
    end

    if accStat >= 1 and isOpen then
        accStat = 0
        local function upd(i, ctl, text)
            if lastStat[i] ~= text then lastStat[i] = text ctl.SetText(text) end
        end
        upd(1, statUser, Stat.user())
        upd(2, statInj, Stat.inj())
        upd(3, statGame, Stat.game())
        upd(4, statLive, Stat.live())
    end

    if accFps >= 0.5 then
        local fps = frames / accFps
        frames, accFps = 0, 0
        local col = fps >= 45 and Color3.fromRGB(80, 225, 140) or (fps >= 25 and Color3.fromRGB(255, 200, 80) or Color3.fromRGB(255, 100, 100))
        local pingMs
        pcall(function() pingMs = math.floor(game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue() + 0.5) end)
        Farm.fps, Farm.ping = fps, pingMs
        UI.setStatus(string.format("%d fps  |  %s  |  %s", math.floor(fps + 0.5), pingMs and (pingMs .. " ms") or "— ms", FarmConfig.Enabled and ("farm: " .. Farm.runs) or "farm: off"), col)
        if Anim.full and fps < 18 then
            lowFps += 1
            if lowFps >= 6 then
                Anim.full = false
                Snow.setEnabled(false)
                UI.toast("Low FPS: Lite mode enabled")
            end
        else
            lowFps = 0
        end
    end
end))

main.Visible = false
setOpen(true)
UI.toast("YBI HUB loaded • RightShift toggles the menu") 
