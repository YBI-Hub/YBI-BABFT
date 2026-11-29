--[[
    YBI HUB • Build A Boat — автофарм (GUI v3)
    Один файл, PC + телефон. Все прежние функции (aim, ESP, troll, хуки) удалены, остались GUI и автофарм.
    Необязательные функции исполнителя (gethui, writefile/readfile/isfile, newcclosure) проверяются заранее.
]]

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

-- ===== окружение исполнителя =====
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

-- ===== GUI-контейнер =====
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


-- ===== тема =====
local Themes = {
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
local ThemeOrder = {"Ember", "Oxide Blue", "Sakura Night", "Pitch Frost", "Shadow Crimson", "Mint Cream"}
local T = Themes["Ember"]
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

-- ===== мелкие помощники =====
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
local function tw(o, t, props)
    if t <= 0 then for k, v in pairs(props) do o[k] = v end return end
    TweenService:Create(o, TweenInfo.new(t, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props):Play()
end
local function setd(o, prop, v) if o[prop] ~= v then o[prop] = v end end -- запись только при изменении

local CARD_H = IS_TOUCH and 48 or 44


-- ===== UI в стиле Oxide: сайдбар-профиль, шапка с под-вкладками, панели строк, нижний док =====
local WIN_W = IS_TOUCH and 600 or 780
local WIN_H = IS_TOUCH and 336 or 460
local LIM = {minW = 480, minH = 290, maxW = 980, maxH = 700}
local userScale, animating = 1, false
local Anim = {full = true}
local UI = {compact = IS_TOUCH, columns = IS_TOUCH and 1 or 2}

-- ===== иконки Lucide по rbxassetid (ID взяты из Fluent/src/Icons.lua; один ассет = одна иконка) =====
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
    eye2 = 10723346959, toggle = 10734985040, trash = 10747362393, save = 10734941499, zap = 10723345749, maximize = 10734886496,
}
local ICON_FALLBACK = {
    home = "🏠", crosshair = "🎯", target = "🎯", eye = "👁", eyeoff = "🙈", settings = "⚙", user = "👤", users = "👥", shield = "🛡",
    skull = "💀", swords = "⚔", sword = "🗡", sliders = "🎚", snowflake = "❄", palette = "🎨", gauge = "⏱", wrench = "🔧", grab = "✋",
    activity = "📈", ghost = "👻", tornado = "🌪", bomb = "💥", terminal = "⌨", bug = "🐞", search = "🔎", scan = "🔍", move = "✥",
    pointer = "🖱", power = "⏻", timer = "⏱", rocket = "🚀", wifi = "📶", ruler = "📏", lock = "🔒", check = "✔", close = "✕",
    refresh = "↻", hand = "✋", flame = "🔥", layers = "☰", dashboard = "▦", locate = "◎", crown = "👑", wand = "✦", mouse = "🖱",
    cpu = "⚙", focus = "◎", trending = "📈", person = "🏃", brick = "🧱", pin = "📌", dices = "🎲", arrowdown = "⬇", arrowright = "➡",
    keyboard = "⌨", info = "ℹ", bell = "🔔", monitor = "🖥", phone = "📱", tag = "🏷", eye2 = "👁", toggle = "◐", trash = "🗑", save = "💾",
    zap = "⚡", maximize = "⛶",
}
local iconImages = {}
-- возвращает ImageLabel; если ассет не загрузился за ~4 с, показывает эмодзи-запасной вариант
local function makeIcon(parent, name, px, props)
    local id = ICON_IDS[name]
    local p = {BackgroundTransparency = 1, Size = UDim2.fromOffset(px, px), Image = id and ("rbxassetid://" .. id) or "", ImageColor3 = Color3.new(1, 1, 1),
        ScaleType = Enum.ScaleType.Fit}
    if props then for k, v in pairs(props) do p[k] = v end end
    local img = new("ImageLabel", p, parent)
    local fb = new("TextLabel", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
        Text = ICON_FALLBACK[name] or "•", TextSize = math.max(10, math.floor(px * 0.8)), Visible = false, ZIndex = (p.ZIndex or 1)}, img)
    iconImages[#iconImages + 1] = img
    task.spawn(function()
        local t0 = os.clock()
        while img.Parent and not img.IsLoaded and os.clock() - t0 < 4 do task.wait(0.25) end
        if img.Parent and not img.IsLoaded then
            fb.Visible = true
            fb.TextColor3 = img.ImageColor3
        end
    end)
    return img
end
local function setIcon(img, name)
    local id = ICON_IDS[name]
    img.Image = id and ("rbxassetid://" .. id) or ""
    local fb = img:FindFirstChildWhichIsA("TextLabel")
    if fb then fb.Text = ICON_FALLBACK[name] or "•" end
end
task.spawn(function() pcall(function() game:GetService("ContentProvider"):PreloadAsync(iconImages) end) end)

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

-- лепестки (мало, 15 Гц, можно отключить)
local petals = {}
local petalsOn = not IS_TOUCH
do
    local layer = new("Frame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 3, Active = false}, main)
    for i = 1, 12 do
        local f = new("TextLabel", {Size = UDim2.fromOffset(12, 12), BackgroundTransparency = 1, Text = (i % 3 == 0) and "❀" or "·",
            TextSize = (i % 3 == 0) and 11 or 16, TextTransparency = 0.6, ZIndex = 3, Visible = petalsOn}, layer)
        reg(function() f.TextColor3 = (i % 2 == 0) and T.accent or T.accent2 end)
        petals[i] = {f = f, x = (i * 0.0713) % 1, y = (i * 0.137) % 1, sp = 0.02 + (i % 4) * 0.01, ph = i * 1.3, amp = 0.012 + (i % 3) * 0.006}
    end
end

-- плавное появление строк: исходные прозрачности кешируются один раз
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
    local RAIL_W, HEAD_H, RAIL_STEP = 56, 84, 44
    local cx = RAIL_W + 10
    local rowTexts = setmetatable({}, {__mode = "k"})
    local allPages = {}
    local searchQuery = ""

    -- ---------- левая рейка с иконками ----------
    local rail = new("Frame", {Name = "Rail", Position = UDim2.fromOffset(10, 10), Size = UDim2.new(0, RAIL_W, 1, -20), BorderSizePixel = 0, ZIndex = 4}, main)
    corner(rail, 14)
    strokeOf(rail, 1, 0.92)
    reg(function() rail.BackgroundColor3 = T.bg2:Lerp(Color3.new(0, 0, 0), 0.25) end)

    local logo = new("TextLabel", {Position = UDim2.fromOffset(10, 10), Size = UDim2.fromOffset(36, 36), Text = "", BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 6}, rail)
    corner(logo, 11)
    local logoGrad = new("UIGradient", {Rotation = 45}, logo)
    reg(function() logoGrad.Color = ColorSequence.new(T.accent, T.accent2) end)
    makeIcon(logo, "snowflake", 20, {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ZIndex = 7})

    local railList = new("Frame", {Position = UDim2.fromOffset(0, 60), Size = UDim2.new(1, 0, 1, -122), BackgroundTransparency = 1, ZIndex = 5}, rail)
    local railInd = new("Frame", {Position = UDim2.fromOffset(6, 2), Size = UDim2.new(1, -12, 0, 40), BorderSizePixel = 0, Visible = false, ZIndex = 5}, railList)
    corner(railInd, 12)
    local railIndGrad = new("UIGradient", {}, railInd)
    reg(function()
        railInd.BackgroundColor3 = Color3.new(1, 1, 1)
        railIndGrad.Color = ColorSequence.new(T.accent, T.accent2)
        railIndGrad.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.72), NumberSequenceKeypoint.new(1, 0.86)})
    end)
    local railBar = new("Frame", {AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.fromOffset(3, 20), BorderSizePixel = 0, ZIndex = 6}, railInd)
    corner(railBar, 2)
    reg(function() railBar.BackgroundColor3 = T.accent end)

    local avatar = new("ImageLabel", {AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -12), Size = UDim2.fromOffset(32, 32),
        BackgroundColor3 = Color3.new(1, 1, 1), Image = "", ZIndex = 6}, rail)
    corner(avatar, 16)
    strokeOf(avatar, 1.5, 0.3)
    reg(function() avatar.BackgroundColor3 = T.card2 end)
    local nameLbl = new("TextLabel", {Visible = false, Text = player.DisplayName, Size = UDim2.fromOffset(1, 1), BackgroundTransparency = 1}, avatar)
    local userLbl = new("TextLabel", {Visible = false, Text = "@" .. player.Name, Size = UDim2.fromOffset(1, 1), BackgroundTransparency = 1}, avatar)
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
    function UI.setNickHidden(h)
        nickHidden = h
        nameLbl.Text = h and "Hidden" or player.DisplayName
        userLbl.Text = h and "@hidden" or ("@" .. player.Name)
        avatar.Image = h and "" or avatarUrl
    end

    -- подсказка к иконке рейки
    local tip = new("TextLabel", {Size = UDim2.fromOffset(0, 24), AutomaticSize = Enum.AutomaticSize.X, Visible = false, Font = Enum.Font.GothamSemibold, TextSize = 11, ZIndex = 60}, main)
    new("UIPadding", {PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10)}, tip)
    corner(tip, 8)
    strokeOf(tip, 1, 0.8)
    reg(function() tip.BackgroundColor3 = T.card2 tip.TextColor3 = T.text end)

    -- ---------- контент: поиск, под-вкладки, страницы ----------
    local content = new("Frame", {Name = "Content", Position = UDim2.fromOffset(cx, 0), Size = UDim2.new(1, -cx - 6, 1, 0),
        BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 4}, main)
    local dragZone = new("Frame", {Size = UDim2.new(1, -60, 0, 48), BackgroundTransparency = 1, ZIndex = 3}, content)

    local searchBox = new("TextBox", {Position = UDim2.fromOffset(4, 10), Size = UDim2.new(0, IS_TOUCH and 190 or 250, 0, 28), Text = "", PlaceholderText = "Поиск в этой вкладке…",
        ClearTextOnFocus = false, Font = Enum.Font.GothamMedium, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 8}, content)
    new("UIPadding", {PaddingLeft = UDim.new(0, 30), PaddingRight = UDim.new(0, 8)}, searchBox)
    corner(searchBox, 9)
    local searchStroke = strokeOf(searchBox, 1, 0.9)
    local searchIcon = makeIcon(searchBox, "search", 14, {Position = UDim2.fromOffset(-22, 7), ZIndex = 9})
    reg(function()
        searchBox.BackgroundColor3 = T.card searchBox.TextColor3 = T.text searchBox.PlaceholderColor3 = T.muted
        searchIcon.ImageColor3 = T.muted searchStroke.Color = Color3.new(1, 1, 1)
    end)
    searchBox.Focused:Connect(function() tw(searchStroke, 0.15, {Transparency = 0.3, Color = T.accent}) end)
    searchBox.FocusLost:Connect(function() tw(searchStroke, 0.15, {Transparency = 0.9, Color = Color3.new(1, 1, 1)}) end)

    local subBar = new("Frame", {Position = UDim2.fromOffset(0, 46), Size = UDim2.new(1, -8, 0, 30), BackgroundTransparency = 1, ZIndex = 5}, content)
    local pagesHolder = new("Frame", {Position = UDim2.fromOffset(0, HEAD_H), Size = UDim2.new(1, 0, 1, -HEAD_H), BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 4}, content)

    -- кнопки окна
    local function dot(color, rightOff, glyph)
        local b = new("TextButton", {AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, rightOff, 0, 11), Size = UDim2.fromOffset(13, 13), BackgroundColor3 = color,
            Text = "", Font = Enum.Font.GothamBlack, TextSize = 9, TextColor3 = Color3.fromRGB(40, 20, 20), AutoButtonColor = false, ZIndex = 30}, main)
        corner(b, 7)
        b.MouseEnter:Connect(function() b.Text = glyph end)
        b.MouseLeave:Connect(function() b.Text = "" end)
        return b
    end
    UI.dotClose = dot(Color3.fromRGB(255, 96, 92), -12, "✕")
    UI.dotMin = dot(Color3.fromRGB(255, 189, 68), -32, "–")
    UI.header, UI.sidebar = dragZone, rail

    local resizeBtn = new("TextButton", {AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -3, 1, -3), Size = UDim2.fromOffset(22, 22), BackgroundTransparency = 1,
        Text = "◢", TextSize = 12, Font = Enum.Font.GothamBold, AutoButtonColor = false, ZIndex = 30}, main)
    reg(function() resizeBtn.TextColor3 = T.muted end)
    UI.resizeBtn = resizeBtn

    -- ---------- тост ----------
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
        TweenService:Create(toastF, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Position = UDim2.new(0.5, 0, 1, -14), BackgroundTransparency = 0.05}):Play()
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

    -- ---------- статус-пилюля внизу экрана (FPS | ping | режим) ----------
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

    -- ---------- категории (иконки рейки) и под-вкладки ----------
    local cats, catOrder, activeCat = {}, {}, nil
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
            tw(c.rIcon, 0.15, {ImageColor3 = (n == activeCat) and T.accent or T.muted})
        end
    end
    local function paintSubs(c)
        for _, s in ipairs(c.subs) do
            local sel = (s == c.activeSub)
            tw(s.btn, 0.15, {BackgroundTransparency = sel and 0.8 or 1, TextColor3 = sel and T.accent or T.muted})
        end
    end
    reg(function()
        paintRail()
        for _, c in pairs(cats) do paintSubs(c) end
    end)

    local function selectSub(c, s, animate)
        if c.activeSub == s then return end
        local prev = c.activeSub
        c.activeSub = s
        if prev then prev.page.frame.Visible = false end
        s.page.frame.CanvasPosition = Vector2.zero
        applySearch(s.page)
        if animate then playEntrance(s.page) end
        s.page.frame.Visible = true
        paintSubs(c)
    end

    function UI.selectCategory(name)
        local c = cats[name]
        if not c or name == activeCat then return end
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
        local y = 2 + (c.order - 1) * RAIL_STEP
        if Anim.full and prev then
            TweenService:Create(railInd, TweenInfo.new(0.38, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Position = UDim2.fromOffset(6, y)}):Play()
        else
            railInd.Position = UDim2.fromOffset(6, y)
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

        local ry = 2 + (c.order - 1) * RAIL_STEP
        local b = new("TextButton", {Position = UDim2.fromOffset(6, ry), Size = UDim2.new(1, -12, 0, 40), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = 7}, railList)
        c.rIcon = makeIcon(b, icon, 20, {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ZIndex = 8})
        b.Activated:Connect(function() UI.selectCategory(name) end)
        b.MouseEnter:Connect(function()
            tip.Text = name
            tip.Position = UDim2.fromOffset(RAIL_W + 18, 10 + 60 + ry + 8)
            tip.Visible = true
            if name ~= activeCat then tw(c.rIcon, 0.12, {ImageColor3 = T.text}) end
        end)
        b.MouseLeave:Connect(function()
            tip.Visible = false
            if name ~= activeCat then tw(c.rIcon, 0.12, {ImageColor3 = T.muted}) end
        end)

        function c:SubTab(label)
            local sb = new("TextButton", {Size = UDim2.fromOffset(0, 26), AutomaticSize = Enum.AutomaticSize.X, Text = label, Font = Enum.Font.GothamSemibold, TextSize = 11,
                BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 1, AutoButtonColor = false, LayoutOrder = #self.subs + 1, ZIndex = 6}, self.subRow)
            new("UIPadding", {PaddingLeft = UDim.new(0, 13), PaddingRight = UDim.new(0, 13)}, sb)
            corner(sb, 13)
            reg(function() sb.BackgroundColor3 = T.accent end)
            local frame = new("ScrollingFrame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3,
                AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), Visible = false, ZIndex = 4}, pagesHolder)
            reg(function() frame.ScrollBarImageColor3 = T.accent end)
            new("UIPadding", {PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 16), PaddingLeft = UDim.new(0, 2), PaddingRight = UDim.new(0, 8)}, frame)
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

    -- ---------- строки ----------
    function Page:Section(title)
        self.n += 1
        local idx = #self.panels + 1
        local parent = (UI.columns == 2 and idx % 2 == 0) and self.colR or self.colL
        local panel = new("Frame", {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = self.n, BorderSizePixel = 0, ZIndex = 5}, parent)
        corner(panel, 14)
        strokeOf(panel, 1, 0.92)
        reg(function() panel.BackgroundColor3 = T.card end)
        new("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder}, panel)
        new("UIPadding", {PaddingBottom = UDim.new(0, 4)}, panel)
        self.panel, self.pn = panel, 0
        self.panels[idx] = panel
        self.prows[panel] = {}
        if title and title ~= "" then
            local r = self:_row(28, true)
            local l = new("TextLabel", {Position = UDim2.fromOffset(14, 4), Size = UDim2.new(1, -28, 1, -4), BackgroundTransparency = 1, Text = string.upper(title),
                Font = Enum.Font.GothamBlack, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 7}, r)
            reg(function() l.TextColor3 = T.accent end)
        end
    end

    function Page:_row(h, noLine)
        if not self.panel then self:Section("") end
        self.pn += 1
        local row = new("Frame", {Size = UDim2.new(1, 0, 0, h), BackgroundTransparency = 1, LayoutOrder = self.pn, ZIndex = 5}, self.panel)
        if h <= 0 then row.AutomaticSize = Enum.AutomaticSize.Y end
        local inner = new("Frame", {Name = "Inner", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 6}, row)
        if not noLine and self.pn > 1 then
            new("Frame", {Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -24, 0, 1), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.94,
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

    local function chip(inner, text, width)
        local b = new("TextButton", {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(width or 0, 26),
            AutomaticSize = width and Enum.AutomaticSize.None or Enum.AutomaticSize.X, Text = text, Font = Enum.Font.GothamBold, TextSize = 11, AutoButtonColor = false,
            ClipsDescendants = true, ZIndex = 9}, inner)
        if not width then new("UIPadding", {PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12)}, b) end
        corner(b, 13)
        return b
    end

    function Page:Cycle(text, iconName, options, default, cb)
        local inner = self:_row(CARD_H)
        rowLabel(inner, text, 160, iconName)
        local idx = table.find(options, default) or 1
        local b = chip(inner, options[idx] .. "  ≡")
        reg(function() b.BackgroundColor3 = T.card2 b.TextColor3 = T.accent3 end)
        local function show()
            b.Text = options[idx] .. "  ≡"
            if Anim.full then b.TextTransparency = 1 tw(b, 0.14, {TextTransparency = 0}) end
        end
        local ctl = {}
        function ctl.Set(v, silent)
            local i = table.find(options, v)
            if not i then return end
            idx = i
            show()
            if not silent then pcall(cb, options[idx]) end
        end
        function ctl.Get() return options[idx] end
        b.Activated:Connect(function()
            idx = idx % #options + 1
            show()
            pcall(cb, options[idx])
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
-- ===== плавающая кнопка, открытие/сворачивание, перетаскивание, ресайз =====
local isOpen, resizing = false, false
local openTok = 0
local DEFAULT_POS = UDim2.fromScale(0.5, 0.5)
local savedPos = DEFAULT_POS

local pill = new("TextButton", {Position = UDim2.fromScale(0.03, 0.14), Size = UDim2.fromOffset(84, 34), Text = "❄ YBI",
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


-- ===== Build A Boat For Treasure: автофарм =====
-- Происхождение путей по умолчанию (НЕ измерено на текущей версии игры; проверяется в рантайме):
--   Workspace.BoatStages.NormalStages.CaveStage1..10.DarknessPart  и  ...NormalStages.TheEnd.GoldenChest.Trigger
--   источники: публичные скрипты (Stefanuk12/ROBLOX, lilmond/BABFT_Autofarm, xenoscripts/bloxscript4you).
-- Паузы: этап ≈ 2 с (lilmond: 20 × 0.1 с), между забегами 5 с (Stefanuk12). Остальное — настраиваемые значения без калибровки.
local HttpService = game:GetService("HttpService")

local function disconnectAllList(list)
    for i = #list, 1, -1 do pcall(function() list[i]:Disconnect() end) list[i] = nil end
end

local FarmConfig = {
    Enabled = false, Source = "Авто", Move = "Teleport", GlideSpeed = 140,
    StageDwell = 2.0, HoldStep = 0.1, ChestHold = 30, BetweenRuns = 5,
    RespawnWait = 20, ForceReset = true, Jitter = 0.2, Noclip = true, AntiAfk = true,
}
local Farm = {token = 0, runs = 0, state = "выключен", note = nil, startT = 0, baseGold = nil, scanText = "результатов пока нет", routeText = "не проверен"}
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

    -- ---------- значение золота (только чтение; ищем в leaderstats и среди значений игрока) ----------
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

    -- ---------- маршрут ----------
    local function resolveDefault()
        local route, missing = {}, {}
        local bs = Workspace:FindFirstChild("BoatStages")
        local ns = bs and bs:FindFirstChild("NormalStages")
        if not ns then return nil, "Workspace.BoatStages.NormalStages не найден (карта другая или не загрузилась): используй Скан или запись маршрута" end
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
        if #missing > 0 then note = "не найдено: " .. table.concat(missing, ", ") end
        return route, note
    end

    function Farm.buildRoute()
        if FarmConfig.Source == "Записанный" then
            local r = {}
            for _, p in ipairs(Recorded) do r[#r + 1] = {pos = p.pos, label = p.label, kind = p.kind} end
            return r, (#r == 0) and "записанный маршрут пуст" or nil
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
        Farm.routeText = string.format("источник: %s • этапов: %d • сундук: %s%s", FarmConfig.Source, stages, chest > 0 and "есть" or "нет", note and (" • " .. note) or "")
        return #route > 0 and chest > 0
    end

    -- ---------- движение ----------
    local function holdAt(tok, entry, seconds)
        local t0 = os.clock()
        repeat
            if aborted(tok) then return false end
            local _, root = currentChar()
            if not root then return false end
            local cf = cframeOf(entry)
            if not cf then return false end
            root.CFrame = cf
            root.AssemblyLinearVelocity = Vector3.zero
            task.wait(FarmConfig.HoldStep)
        until os.clock() - t0 >= seconds
        return true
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
            if dist < 1.5 then return true end
            local dt = RunService.Heartbeat:Wait()
            local step = math.min(dist, FarmConfig.GlideSpeed * dt)
            root.CFrame = CFrame.new(root.Position + delta.Unit * step) * (root.CFrame - root.CFrame.Position)
            root.AssemblyLinearVelocity = Vector3.zero
        end
    end

    local function runRoute(tok, route)
        local reachedChest = false
        for i, e in ipairs(route) do
            Farm.state = string.format("%s (%d/%d)", e.label, i, #route)
            if FarmConfig.Move == "Glide" and not glideTo(tok, e) then return false, reachedChest end
            if e.kind == "chest" then reachedChest = true end
            local dwell = (e.kind == "chest") and FarmConfig.ChestHold or FarmConfig.StageDwell
            if not holdAt(tok, e, rnd(dwell)) then return false, reachedChest end
        end
        return true, reachedChest
    end

    local function waitFor(tok, seconds)
        local t0 = os.clock()
        while os.clock() - t0 < seconds and Farm.token == tok and not unloaded do task.wait(0.25) end
    end

    local function farmLoop(tok)
        Farm.startT = os.clock()
        local g = findGold()
        Farm.baseGold = g and g.Value or nil
        while not aborted(tok) do
            if not currentChar() then
                Farm.state = "жду персонажа"
                task.wait(0.5)
            else
                local route, note = Farm.buildRoute()
                Farm.note = note
                local hasChest = false
                if route then for _, e in ipairs(route) do if e.kind == "chest" then hasChest = true end end end
                if not route or #route == 0 or not hasChest then
                    Farm.state = "маршрут не готов"
                    FarmConfig.Enabled = false
                    if Farm.onStop then Farm.onStop(note or "маршрут не готов: нет сундука") end
                    break
                end
                setNoclip(FarmConfig.Noclip)
                local _, reached = runRoute(tok, route)
                if aborted(tok) then break end
                if reached then
                    Farm.runs += 1
                    local oldCh = player.Character
                    Farm.state = "жду респавн"
                    local t0 = os.clock()
                    while os.clock() - t0 < FarmConfig.RespawnWait and player.Character == oldCh and Farm.token == tok and not unloaded do task.wait(0.25) end
                    if player.Character == oldCh and FarmConfig.ForceReset and not aborted(tok) then
                        local _, _, hum = currentChar()
                        if hum then hum.Health = 0 end
                        local t1 = os.clock()
                        while os.clock() - t1 < 15 and player.Character == oldCh and Farm.token == tok and not unloaded do task.wait(0.25) end
                    end
                    Farm.state = "пауза между забегами"
                    waitFor(tok, rnd(FarmConfig.BetweenRuns))
                else
                    Farm.state = "забег прерван (персонаж умер?)"
                    waitFor(tok, 1.5)
                end
            end
        end
        if Farm.token == tok then
            setNoclip(false)
            Farm.state = "выключен"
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
        Farm.state = "выключен"
    end

    function Farm.infoText()
        local g = findGold()
        local goldTxt = "значение золота не найдено (нет leaderstats / поля с «gold»)"
        if g then
            local delta = Farm.baseGold and (g.Value - Farm.baseGold) or 0
            goldTxt = string.format("%s = <b>%s</b> (%s%s за сессию фарма)", esc(g.Name), tostring(g.Value), delta >= 0 and "+" or "", tostring(delta))
        end
        local secs = FarmConfig.Enabled and (os.clock() - Farm.startT) or 0
        return string.format("Состояние: <b>%s</b>\nЗабегов: <b>%d</b> • в работе: %d:%02d\n%s\nМаршрут: %s",
            esc(Farm.state), Farm.runs, math.floor(secs / 60), math.floor(secs % 60), goldTxt, esc(Farm.routeText))
    end

    -- ---------- запись маршрута ----------
    function Farm.record(kind)
        local _, root = currentChar()
        if not root then return false, "нет персонажа" end
        if #Recorded >= 64 then return false, "максимум 64 точки" end
        local n = 0
        for _, p in ipairs(Recorded) do if p.kind == "stage" then n += 1 end end
        Recorded[#Recorded + 1] = {pos = root.Position, kind = kind, label = (kind == "chest") and "Chest" or ("Stage " .. (n + 1))}
        return true, #Recorded
    end
    function Farm.undo() Recorded[#Recorded] = nil end
    function Farm.clear() Recorded = {} end
    function Farm.recordedCount() return #Recorded end
    function Farm.save()
        if type(writefile) ~= "function" then return false, "writefile недоступен на этом исполнителе" end
        local pts = {}
        for _, p in ipairs(Recorded) do pts[#pts + 1] = {x = p.pos.X, y = p.pos.Y, z = p.pos.Z, kind = p.kind, label = p.label} end
        local ok, err = pcall(function() writefile(ROUTE_FILE, HttpService:JSONEncode({v = 1, points = pts})) end)
        return ok, ok and #pts or tostring(err)
    end
    function Farm.load()
        if type(readfile) ~= "function" or type(isfile) ~= "function" then return false, "readfile/isfile недоступны" end
        if not isfile(ROUTE_FILE) then return false, "файл маршрута не найден" end
        local ok, data = pcall(function() return HttpService:JSONDecode(readfile(ROUTE_FILE)) end)
        if not ok or type(data) ~= "table" or type(data.points) ~= "table" then return false, "файл повреждён" end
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
        if #Recorded == 0 then return "записанных точек нет" end
        local lines = {}
        for i, p in ipairs(Recorded) do
            lines[#lines + 1] = string.format("%d. %s  (%.0f, %.0f, %.0f)", i, p.label, p.pos.X, p.pos.Y, p.pos.Z)
        end
        return esc(table.concat(lines, "\n"))
    end

    function Farm.gotoPoint(i)
        local route, note = Farm.buildRoute()
        if not route or not route[i] then return false, note or "точки с таким номером нет" end
        local _, root = currentChar()
        local cf = cframeOf(route[i])
        if not root or not cf then return false, "нет персонажа или точки" end
        root.CFrame = cf
        root.AssemblyLinearVelocity = Vector3.zero
        return true, route[i].label
    end

    -- ---------- скан Workspace (только чтение, с паузами, чтобы не вешать клиент) ----------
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
            Farm.scanText = (#out > 0) and (esc(table.concat(out, "\n")) .. string.format("\n\nпросмотрено объектов: %d", n)) or string.format("ничего не найдено (просмотрено %d объектов)", n)
            if done then done(#out) end
        end)
    end
end
Farm.setAntiAfk(FarmConfig.AntiAfk)

-- ===== вкладки =====
local unload
local farmInfo, routeInfo, recInfo, scanInfo

do
    local farmToggle
    Farm.onStop = function(msg)
        if farmToggle then farmToggle.Set(false, true) end
        UI.toast(msg)
    end

    local fc = UI.newCategory("Автофарм", "rocket", "Build A Boat For Treasure")
    local fm = fc:SubTab("Фарм")
    fm:Section("Автофарм золота")
    farmToggle = fm:Toggle("Автофарм", "rocket", false, function(v)
        if v then
            if not Farm.checkRoute() then
                farmToggle.Set(false, true)
                UI.toast("Маршрут не готов — см. вкладку «Маршрут»")
                return
            end
            Farm.runs = 0
            Farm.start()
            UI.toast("Автофарм запущен")
        else
            Farm.stop()
            UI.toast("Автофарм остановлен")
        end
    end)
    farmInfo = fm:Info("…")
    fm:Section("Движение")
    fm:Cycle("Метод перемещения", "move", {"Teleport", "Glide"}, FarmConfig.Move, function(v) FarmConfig.Move = v end)
    fm:Slider("Скорость Glide (не откалибровано)", "gauge", 40, 400, FarmConfig.GlideSpeed, 0, " st/s", function(v) FarmConfig.GlideSpeed = v end)
    fm:Slider("Пауза на этапе", "timer", 0.5, 6, FarmConfig.StageDwell, 1, " с", function(v) FarmConfig.StageDwell = v end)
    fm:Slider("Удержание у сундука", "lock", 5, 120, FarmConfig.ChestHold, 0, " с", function(v) FarmConfig.ChestHold = v end)
    fm:Slider("Пауза между забегами", "timer", 1, 30, FarmConfig.BetweenRuns, 0, " с", function(v) FarmConfig.BetweenRuns = v end)
    fm:Section("Респавн и поведение")
    fm:Slider("Ждать респавн после сундука", "refresh", 5, 60, FarmConfig.RespawnWait, 0, " с", function(v) FarmConfig.RespawnWait = v end)
    fm:Toggle("Ресет, если игра не респавнит сама", "power", FarmConfig.ForceReset, function(v) FarmConfig.ForceReset = v end)
    fm:Slider("Случайность пауз (jitter)", "dices", 0, 50, FarmConfig.Jitter * 100, 0, "%", function(v) FarmConfig.Jitter = v / 100 end)
    fm:Toggle("Noclip во время забега", "ghost", FarmConfig.Noclip, function(v) FarmConfig.Noclip = v end)
    fm:Toggle("Anti-AFK", "person", FarmConfig.AntiAfk, function(v) Farm.setAntiAfk(v) end)

    local rt = fc:SubTab("Маршрут")
    rt:Section("Источник маршрута")
    rt:Cycle("Источник", "layers", {"Авто", "Записанный"}, FarmConfig.Source, function(v) FarmConfig.Source = v Farm.checkRoute() end)
    rt:Button("Проверить маршрут", "check", "", function()
        local ok = Farm.checkRoute()
        UI.toast(ok and "Маршрут готов" or "Маршрут не готов")
    end)
    routeInfo = rt:Info("…")
    rt:Section("Запись своего маршрута (встань в точку и нажми)")
    rt:Button("Записать точку: этап", "pin", "", function()
        local ok, r = Farm.record("stage")
        UI.toast(ok and ("Записано точек: " .. r) or r)
    end)
    rt:Button("Записать точку: сундук (конец)", "crown", "", function()
        local ok, r = Farm.record("chest")
        UI.toast(ok and ("Записано точек: " .. r) or r)
    end)
    rt:Button("Удалить последнюю", "trash", "", function() Farm.undo() end)
    rt:Button("Очистить маршрут", "trash", "", function() Farm.clear() end)
    rt:Button("Сохранить в файл", "save", "", function()
        local ok, r = Farm.save()
        UI.toast(ok and ("Сохранено точек: " .. r) or ("Не сохранено: " .. r))
    end)
    rt:Button("Загрузить из файла", "refresh", "", function()
        local ok, r = Farm.load()
        UI.toast(ok and ("Загружено точек: " .. r) or ("Не загружено: " .. r))
    end)
    recInfo = rt:Info("…")
    rt:Section("Проверка точки")
    local testIdx = 1
    rt:Slider("Номер точки", "target", 1, 30, 1, 0, "", function(v) testIdx = v end)
    rt:Button("Телепорт к выбранной точке", "locate", "", function()
        local ok, r = Farm.gotoPoint(testIdx)
        UI.toast(ok and ("TP: " .. r) or r)
    end)

    local sc = fc:SubTab("Скан")
    sc:Section("Поиск объектов в Workspace (только чтение)")
    local patterns = "stage, chest, darkness, theend"
    sc:Input("Шаблоны имён (через запятую)", "search", "stage, chest", patterns, function(t) patterns = t end)
    sc:Button("Сканировать Workspace", "scan", "", function()
        UI.toast("Скан…")
        Farm.scan(patterns, function(n) UI.toast("Скан завершён: " .. n .. " совпад.") end)
    end)
    scanInfo = sc:Info("…")

    local sr = fc:SubTab("Источники")
    sr:Section("Откуда данные")
    sr:Info("Пути <b>Workspace.BoatStages.NormalStages.CaveStage1–10.DarknessPart</b> и <b>…TheEnd.GoldenChest.Trigger</b> взяты из публичных скриптов (Stefanuk12/ROBLOX, lilmond/BABFT_Autofarm, др.). Они <b>не проверены</b> на текущей версии игры: перед стартом скрипт проверяет, что пути существуют. Паузы 2 с на этап и 5 с между забегами — из тех же скриптов; удержание у сундука (30 с) и скорость Glide выбраны мной и не откалиброваны.\nКак игра выдаёт золото и что происходит у сундука, я не измерял: если нет прироста, используй Скан и запись маршрута.")
    sr:Info(string.format("Исполнитель: <b>%s</b>\nwritefile/readfile/isfile: <b>%s</b>\nПлатформа: <b>%s</b>", Farm.esc(executorName()),
        (type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function") and "есть" or "нет (сохранение маршрута недоступно)",
        IS_TOUCH and "телефон" or "ПК"))

    -- Настройки
    local setC = UI.newCategory("Настройки", "settings", "Тема, анимации и окно")
    local lk = setC:SubTab("Внешний вид")
    lk:Section("Тема и анимации")
    lk:Cycle("Тема", "palette", ThemeOrder, "Ember", function(v) applyTheme(v) UI.toast("Тема: " .. v) end)
    lk:Cycle("Анимации", "wand", {"Full", "Lite"}, "Full", function(v)
        Anim.full = (v == "Full")
        petalsOn = Anim.full and not IS_TOUCH
        for _, p in ipairs(petals) do p.f.Visible = petalsOn end
        UI.toast(Anim.full and "Анимации: полные" or "Lite: без лишних анимаций")
    end)
    lk:Toggle("Лепестки в меню", "snowflake", petalsOn, function(v)
        petalsOn = v
        for _, p in ipairs(petals) do p.f.Visible = v end
    end)
    lk:Section("Раскладка")
    lk:Cycle("Колонки", "layers", {"2 колонки", "1 колонка"}, UI.columns == 2 and "2 колонки" or "1 колонка", function(v) UI.setColumns(v == "2 колонки" and 2 or 1) end)
    lk:Slider("Масштаб меню", "maximize", 0.6, 1.3, 1, 2, "x", function(v) userScale = v refreshScale() end)
    local wn = setC:SubTab("Окно")
    wn:Section("Управление окном")
    wn:Button("Сбросить размер и позицию", "refresh", "", function()
        main.Size = UDim2.fromOffset(WIN_W, WIN_H)
        main.Position = DEFAULT_POS
        savedPos = DEFAULT_POS
        refreshScale()
    end)
    wn:Button("Выгрузить скрипт", "power", "", function() unload() end)
    local pv = setC:SubTab("Приватность")
    pv:Section("Профиль")
    pv:Toggle("Скрывать ник и аватар Roblox", "eyeoff", false, UI.setNickHidden)
end

-- ===== выгрузка =====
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
UI.selectCategory("Автофарм")

-- ===== главный цикл интерфейса (лёгкий) =====
local elapsed, accUI, accFps, accScale, accInfo, frames, lowFps = 0, 0, 0, 0, 0, 0, 0
local lastFarmTxt, lastRecTxt, lastScanTxt, lastRecList = "", "", "", ""
track(RunService.Heartbeat:Connect(function(dt)
    if unloaded then return end
    elapsed += dt accUI += dt accFps += dt accScale += dt accInfo += dt
    frames += 1

    if accUI >= 1 / 15 then
        local step = accUI
        accUI = 0
        if isOpen and Anim.full then
            borderGrad.Rotation = (borderGrad.Rotation + 60 * step) % 360
            pillGrad.Rotation = (pillGrad.Rotation + 100 * step) % 360
            if petalsOn then
                for _, p in ipairs(petals) do
                    p.y += p.sp * step
                    if p.y > 1.05 then p.y = -0.05 end
                    p.f.Position = UDim2.fromScale(math.clamp(p.x + math.sin(elapsed * 1.4 + p.ph) * p.amp, 0, 0.98), p.y)
                end
            end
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

    if accFps >= 0.5 then
        local fps = frames / accFps
        frames, accFps = 0, 0
        local col = fps >= 45 and Color3.fromRGB(80, 225, 140) or (fps >= 25 and Color3.fromRGB(255, 200, 80) or Color3.fromRGB(255, 100, 100))
        local pingMs
        pcall(function() pingMs = math.floor(game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue() + 0.5) end)
        UI.setStatus(string.format("%d fps  |  %s  |  %s", math.floor(fps + 0.5), pingMs and (pingMs .. " ms") or "— ms", FarmConfig.Enabled and ("farm: " .. Farm.runs) or "farm: off"), col)
        if Anim.full and fps < 18 then
            lowFps += 1
            if lowFps >= 6 then
                Anim.full = false
                petalsOn = false
                for _, p in ipairs(petals) do p.f.Visible = false end
                UI.toast("Низкий FPS → включён Lite-режим")
            end
        else
            lowFps = 0
        end
    end
end))

-- первое открытие: окно «вылетает» из кнопки
main.Visible = false
setOpen(true)
UI.toast("YBI HUB загружен • RightShift — меню")
