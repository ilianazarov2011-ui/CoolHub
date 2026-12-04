-- === [ЧАСТЬ 1 / 13] ===
local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local MarketplaceService = game:GetService("MarketplaceService")
local UserInputService = game:GetService("UserInputService")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local VirtualUser = game:GetService("VirtualUser")
local Debris = game:GetService("Debris")

local LP = Players.LocalPlayer
local BASE = "https://" .. "raw." .. "githubusercontent" .. ".com/ilianazarov2011-ui/CoolHub/main/"

-- ВСТАВЬ СЮДА СВОЮ ССЫЛКУ ИЗ FIREBASE REALTIME DATABASE (без слэша на конце):
local FIREBASE_URL = "https://firebaseio.com"

local scripts = {
	{ id = "sfoth", name = "Dark SFOTH", desc = "Образы BigJoinRU & 75x, бой, хитбокс и сбор мечей", file = "DarkSFOTH.lua", placeIds = { 114899836055363 } },
	{ id = "aftermath", name = "AFTERMATH", desc = "Автопилот убежища, ремонт, анти-инфекция", file = "Aftermath.lua", placeIds = { 112900328111176, 100915453230971 } }
}

local connections = {}
local function bind(signal, fn)
	local conn = signal:Connect(fn)
	table.insert(connections, conn)
	return conn
end

local function cleanupAll()
	for _, conn in ipairs(connections) do
		if conn.Connected then
			pcall(function() conn:Disconnect() end)
		end
	end
	table.clear(connections)
end

local guiParent = (type(gethui) == "function" and gethui()) or CoreGui
if not pcall(function() return guiParent.Name end) then
	guiParent = LP:WaitForChild("PlayerGui")
end
if guiParent:FindFirstChild("CoolHub_Loader") then
	guiParent.CoolHub_Loader:Destroy()
end

local SG = Instance.new("ScreenGui")
SG.Name = "CoolHub_Loader"
SG.ResetOnSpawn = false
SG.IgnoreGuiInset = true
SG.Parent = guiParent
bind(SG.Destroying, cleanupAll)

local function tw(obj, t, props, style)
	local info = TweenInfo.new(t, style or Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	local anim = TweenService:Create(obj, info, props)
	anim:Play()
	return anim
end

local function fmtNum(n)
	n = math.floor(n or 0)
	if n >= 1e12 then return string.format("%.2fT", n / 1e12) end
	if n >= 1e9 then return string.format("%.2fB", n / 1e9) end
	if n >= 1e6 then return string.format("%.2fM", n / 1e6) end
	if n >= 1e3 then return string.format("%.1fK", n / 1e3) end
	return tostring(n)
end
-- === [ЧАСТЬ 2 / 13] ===
local Themes = {
	default = {
		label = "🖤 Стандарт",
		title = "COOLHUB // ULTIMATE LAUNCHER",
		bg = Color3.fromRGB(11, 11, 11),
		header = Color3.fromRGB(20, 20, 20),
		side = Color3.fromRGB(16, 16, 16),
		accent = Color3.fromRGB(245, 245, 245),
		accentText = Color3.fromRGB(10, 10, 10),
		stroke1 = Color3.fromRGB(255, 255, 255),
		stroke2 = Color3.fromRGB(55, 55, 55),
		particle = Color3.fromRGB(220, 220, 220),
		snowDown = false
	},
	halloween = {
		label = "🎃 Хэллоуин",
		title = "🎃 COOLHUB // SPOOKY EDITION",
		bg = Color3.fromRGB(16, 11, 20),
		header = Color3.fromRGB(28, 17, 34),
		side = Color3.fromRGB(22, 14, 28),
		accent = Color3.fromRGB(255, 125, 25),
		accentText = Color3.fromRGB(15, 10, 5),
		stroke1 = Color3.fromRGB(255, 130, 30),
		stroke2 = Color3.fromRGB(145, 45, 220),
		particle = Color3.fromRGB(255, 145, 40),
		snowDown = false
	},
	christmas = {
		label = "🎄 Рождество",
		title = "🎄 COOLHUB // WINTER EDITION",
		bg = Color3.fromRGB(10, 16, 26),
		header = Color3.fromRGB(16, 26, 42),
		side = Color3.fromRGB(13, 21, 35),
		accent = Color3.fromRGB(135, 220, 255),
		accentText = Color3.fromRGB(10, 18, 28),
		stroke1 = Color3.fromRGB(170, 235, 255),
		stroke2 = Color3.fromRGB(255, 75, 95),
		particle = Color3.fromRGB(235, 248, 255),
		snowDown = true
	}
}

local function detectSeasonTheme()
	local m = tonumber(os.date("%m")) or 1
	local d = tonumber(os.date("%d")) or 1
	if (m == 10 and d >= 25) or (m == 11 and d <= 3) then return "halloween" end
	if (m == 12 and d >= 20) or (m == 1 and d <= 10) then return "christmas" end
	return "default"
end

local themeKeys = { "auto", "default", "halloween", "christmas" }
local themeModeIdx = 1
local activeTheme = Themes[detectSeasonTheme()]
-- === [ЧАСТЬ 3 / 13] ===
local Toast = Instance.new("Frame", SG)
Toast.Size = UDim2.new(0, 310, 0, 58)
Toast.Position = UDim2.new(0.5, 0, 0, -90)
Toast.AnchorPoint = Vector2.new(0.5, 0)
Toast.BackgroundColor3 = Color3.fromRGB(16, 16, 16)
Toast.Visible = false
Toast.ZIndex = 100
Instance.new("UICorner", Toast).CornerRadius = UDim.new(0, 12)
local tStroke = Instance.new("UIStroke", Toast)
tStroke.Color = Color3.fromRGB(255, 215, 70)
tStroke.Thickness = 1.6

local tHead = Instance.new("TextLabel", Toast)
tHead.Size = UDim2.new(1, -20, 0, 20)
tHead.Position = UDim2.new(0, 10, 0, 6)
tHead.BackgroundTransparency = 1
tHead.Text = "🏆 ДОСТИЖЕНИЕ ОТКРЫТО!"
tHead.TextColor3 = Color3.fromRGB(255, 215, 70)
tHead.Font = Enum.Font.GothamBlack
tHead.TextSize = 11
tHead.TextXAlignment = Enum.TextXAlignment.Left
tHead.ZIndex = 101

local tBody = Instance.new("TextLabel", Toast)
tBody.Size = UDim2.new(1, -20, 0, 26)
tBody.Position = UDim2.new(0, 10, 0, 26)
tBody.BackgroundTransparency = 1
tBody.TextColor3 = Color3.new(1, 1, 1)
tBody.Font = Enum.Font.GothamBold
tBody.TextSize = 12
tBody.TextXAlignment = Enum.TextXAlignment.Left
tBody.TextTruncate = Enum.TextTruncate.AtEnd
tBody.ZIndex = 101

local toastQueue, showingToast = {}, false
local function showAchievementToast(title)
	table.insert(toastQueue, title)
	if showingToast then return end
	showingToast = true
	task.spawn(function()
		while #toastQueue > 0 and SG.Parent do
			local nextTitle = table.remove(toastQueue, 1)
			tBody.Text = nextTitle
			Toast.Position = UDim2.new(0.5, 0, 0, -90)
			Toast.Visible = true
			pcall(function()
				local s = Instance.new("Sound", SG)
				s.SoundId = "rbxassetid://4590662766"
				s.Volume = 0.8
				s:Play()
				Debris:AddItem(s, 2)
			end)
			tw(Toast, 0.35, { Position = UDim2.new(0.5, 0, 0, 16) }, Enum.EasingStyle.Back)
			task.wait(3.2)
			tw(Toast, 0.28, { Position = UDim2.new(0.5, 0, 0, -90) })
			task.wait(0.32)
			Toast.Visible = false
		end
		showingToast = false
	end)
end
-- === [ЧАСТЬ 4 / 13] ===
local MiniBtn = Instance.new("TextButton", SG)
MiniBtn.Size = UDim2.new(0, 46, 0, 46)
MiniBtn.Position = UDim2.new(0, 14, 0.5, -23)
MiniBtn.Text = "CH"
MiniBtn.Font = Enum.Font.GothamBlack
MiniBtn.TextSize = 15
MiniBtn.BackgroundColor3 = activeTheme.bg
MiniBtn.TextColor3 = Color3.new(1, 1, 1)
MiniBtn.Visible = false
Instance.new("UICorner", MiniBtn).CornerRadius = UDim.new(1, 0)
local miniStroke = Instance.new("UIStroke", MiniBtn)
miniStroke.Color = activeTheme.accent
miniStroke.Thickness = 1.6

local M = Instance.new("Frame", SG)
M.Size = UDim2.new(0, 560, 0, 380)
M.Position = UDim2.new(0.5, 0, 0.5, 0)
M.AnchorPoint = Vector2.new(0.5, 0.5)
M.BackgroundColor3 = activeTheme.bg
M.ClipsDescendants = true
Instance.new("UICorner", M).CornerRadius = UDim.new(0, 14)

local baseScale = 1
local cam = workspace.CurrentCamera
if cam and cam.ViewportSize.X < 620 then
	baseScale = math.clamp(cam.ViewportSize.X / 620, 0.72, 1)
end

local UIScale = Instance.new("UIScale", M)
UIScale.Scale = baseScale * 0.82
tw(UIScale, 0.45, { Scale = baseScale }, Enum.EasingStyle.Back)

local S = Instance.new("UIStroke", M)
S.Color = Color3.new(1, 1, 1)
S.Thickness = 1.8
local StrokeGrad = Instance.new("UIGradient", S)
StrokeGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, activeTheme.stroke1),
	ColorSequenceKeypoint.new(0.5, activeTheme.stroke2),
	ColorSequenceKeypoint.new(1, activeTheme.stroke1)
})

local BgParticles = Instance.new("Frame", M)
BgParticles.Size = UDim2.new(1, 0, 1, 0)
BgParticles.BackgroundTransparency = 1
BgParticles.ZIndex = 0
local dots = {}
for i = 1, 16 do
	local d = Instance.new("Frame", BgParticles)
	local sz = math.random(2, 4)
	d.Size = UDim2.new(0, sz, 0, sz)
	d.Position = UDim2.new(math.random(), 0, math.random(), 0)
	d.BackgroundColor3 = activeTheme.particle
	d.BackgroundTransparency = math.random(60, 86) / 100
	d.BorderSizePixel = 0
	Instance.new("UICorner", d).CornerRadius = UDim.new(1, 0)
	table.insert(dots, { obj = d, spd = math.random(8, 22) / 100 })
end

local H = Instance.new("Frame", M)
H.Size = UDim2.new(1, 0, 0, 46)
H.BackgroundColor3 = activeTheme.header
H.BorderSizePixel = 0
Instance.new("UICorner", H).CornerRadius = UDim.new(0, 14)

local function makeDraggable(handle, target)
	local dragging, dragInput, dragStart, startPos
	bind(handle.InputBegan, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = target.Position
			local endConn
			endConn = input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
					if endConn then endConn:Disconnect() end
				end
			end)
		end
	end)
	bind(handle.InputChanged, function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)
	bind(UserInputService.InputChanged, function(input)
		if input == dragInput and dragging then
			local delta = input.Position - dragStart
			target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		end
	end)
end
makeDraggable(H, M)
makeDraggable(MiniBtn, MiniBtn)
-- === [ЧАСТЬ 5 / 13] ===
local T = Instance.new("TextLabel", H)
T.Size = UDim2.new(1, -105, 1, 0)
T.Position = UDim2.new(0, 16, 0, 0)
T.Text = activeTheme.title
T.TextColor3 = Color3.new(1, 1, 1)
T.BackgroundTransparency = 1
T.TextXAlignment = Enum.TextXAlignment.Left
T.Font = Enum.Font.GothamBlack
T.TextSize = 15

local MinBtn = Instance.new("TextButton", H)
MinBtn.Size = UDim2.new(0, 32, 0, 32)
MinBtn.Position = UDim2.new(1, -78, 0, 7)
MinBtn.Text = "—"
MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextSize = 14
MinBtn.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
MinBtn.TextColor3 = Color3.fromRGB(245, 245, 245)
Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(0, 8)

local CloseBtn = Instance.new("TextButton", H)
CloseBtn.Size = UDim2.new(0, 32, 0, 32)
CloseBtn.Position = UDim2.new(1, -40, 0, 7)
CloseBtn.Text = "X"
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 14
CloseBtn.BackgroundColor3 = activeTheme.accent
CloseBtn.TextColor3 = activeTheme.accentText
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 8)

local isAnimWin = false
local function collapseToMini()
	if not M.Visible or isAnimWin then return end
	isAnimWin = true
	tw(UIScale, 0.22, { Scale = baseScale * 0.7 }, Enum.EasingStyle.Back)
	task.wait(0.22)
	M.Visible = false
	MiniBtn.Visible = true
	MiniBtn.Size = UDim2.new(0, 10, 0, 10)
	tw(MiniBtn, 0.28, { Size = UDim2.new(0, 46, 0, 46) }, Enum.EasingStyle.Back)
	isAnimWin = false
end

local function expandFromMini()
	if M.Visible or isAnimWin then return end
	isAnimWin = true
	MiniBtn.Visible = false
	M.Visible = true
	UIScale.Scale = baseScale * 0.8
	tw(UIScale, 0.35, { Scale = baseScale }, Enum.EasingStyle.Back)
	task.wait(0.35)
	isAnimWin = false
end

bind(MinBtn.MouseButton1Click, function() task.spawn(collapseToMini) end)
bind(MiniBtn.MouseButton1Click, function() task.spawn(expandFromMini) end)
bind(UserInputService.InputBegan, function(input, gp)
	if not gp and input.KeyCode == Enum.KeyCode.RightShift then
		if M.Visible then task.spawn(collapseToMini) else task.spawn(expandFromMini) end
	end
end)

local Sidebar = Instance.new("Frame", M)
Sidebar.Size = UDim2.new(0, 145, 1, -62)
Sidebar.Position = UDim2.new(0, 12, 0, 54)
Sidebar.BackgroundColor3 = activeTheme.side
Instance.new("UICorner", Sidebar).CornerRadius = UDim.new(0, 10)
Instance.new("UIStroke", Sidebar).Color = Color3.fromRGB(48, 48, 48)
Instance.new("UIListLayout", Sidebar).Padding = UDim.new(0, 6)
local SidePad = Instance.new("UIPadding", Sidebar)
SidePad.PaddingTop = UDim.new(0, 10)
SidePad.PaddingLeft = UDim.new(0, 8)
SidePad.PaddingRight = UDim.new(0, 8)

local Content = Instance.new("Frame", M)
Content.Size = UDim2.new(1, -178, 1, -62)
Content.Position = UDim2.new(0, 166, 0, 54)
Content.BackgroundTransparency = 1

local tabs, pages, currentTab = {}, {}, 1
local function switchTab(idx)
	currentTab = idx
	for j = 1, 3 do
		pages[j].Visible = (j == idx)
		tw(tabs[j], 0.22, {
			BackgroundColor3 = (j == idx) and activeTheme.accent or Color3.fromRGB(24, 24, 24),
			TextColor3 = (j == idx) and activeTheme.accentText or Color3.fromRGB(215, 215, 215)
		})
	end
end

for i, title in ipairs({ "Все скрипты", "Утилиты", "Профиль" }) do
	local tb = Instance.new("TextButton", Sidebar)
	tb.Size = UDim2.new(1, 0, 0, 36)
	tb.Text = title
	tb.Font = Enum.Font.GothamBold
	tb.TextSize = 12
	Instance.new("UICorner", tb).CornerRadius = UDim.new(0, 8)
	tabs[i] = tb

	local pg = Instance.new("ScrollingFrame", Content)
	pg.Size = UDim2.new(1, 0, 1, 0)
	pg.BackgroundTransparency = 1
	pg.BorderSizePixel = 0
	pg.ScrollBarThickness = 4
	pg.ScrollBarImageColor3 = activeTheme.accent
	pg.AutomaticCanvasSize = Enum.AutomaticSize.Y
	pg.CanvasSize = UDim2.new(0, 0, 0, 0)
	local pad = Instance.new("UIPadding", pg)
	pad.PaddingTop = UDim.new(0, 2)
	pad.PaddingLeft = UDim.new(0, 2)
	pad.PaddingRight = UDim.new(0, 6)
	pages[i] = pg
	bind(tb.MouseButton1Click, function() switchTab(i) end)
end
switchTab(1)

local primaryButtons = {}
local function applyTheme(key)
	local realKey = (key == "auto") and detectSeasonTheme() or key
	activeTheme = Themes[realKey] or Themes.default
	M.BackgroundColor3 = activeTheme.bg
	MiniBtn.BackgroundColor3 = activeTheme.bg
	miniStroke.Color = activeTheme.accent
	H.BackgroundColor3 = activeTheme.header
	Sidebar.BackgroundColor3 = activeTheme.side
	T.Text = activeTheme.title
	CloseBtn.BackgroundColor3 = activeTheme.accent
	CloseBtn.TextColor3 = activeTheme.accentText
	StrokeGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, activeTheme.stroke1),
		ColorSequenceKeypoint.new(0.5, activeTheme.stroke2),
		ColorSequenceKeypoint.new(1, activeTheme.stroke1)
	})
	for _, pt in ipairs(dots) do pt.obj.BackgroundColor3 = activeTheme.particle end
	for _, pg in ipairs(pages) do pg.ScrollBarImageColor3 = activeTheme.accent end
	for _, btn in ipairs(primaryButtons) do
		if btn and btn.Parent then
			btn.BackgroundColor3 = activeTheme.accent
			btn.TextColor3 = activeTheme.accentText
		end
	end
	switchTab(currentTab)
end
-- === [ЧАСТЬ 6 / 13] ===
local saveFile = "CoolHub_SaveV2.json"
local Stats = {
	seconds = 0,
	runsTotal = 0,
	runsSfoth = 0,
	runsAftermath = 0,
	walkDist = 0,
	flyDist = 0,
	maxAirStreak = 0,
	jumps = 0,
	maxIdleStreak = 0,
	maxHubPeers = 0,
	genRepairs = 0,
	maxSwordsLife = 0,
	maxSfothSurvive = 0,
	maxKillStreak = 0,
	hitboxMulti5 = 0,
	bestLbRank = 9999,
	gotFreeTool = false,
	nightOwl = false,
	friday13 = false,
	dualScript = false,
	selectedFrame = "default",
	unlocked = {}
}

pcall(function()
	if isfile and isfile(saveFile) then
		local decoded = HttpService:JSONDecode(readfile(saveFile))
		if type(decoded) == "table" then
			for k, v in pairs(decoded) do
				if Stats[k] ~= nil then Stats[k] = v end
			end
		end
	end
end)

local function saveStats()
	pcall(function()
		if writefile then writefile(saveFile, HttpService:JSONEncode(Stats)) end
	end)
end

local CHAIR_SEC = 99999 * 3600
local achList = {
	{ key = "first", name = "🚀 Первый контакт", desc = "Впервые запустить любой скрипт", goal = 1, cur = function() return Stats.runsTotal end },
	{ key = "free_tool", name = "🎁 ЭТО БЕСПЛАТНО?!?!?", desc = "Получить любой тул со стенда в Dark SFOTH", goal = 1, cur = function() return Stats.gotFreeTool and 1 or 0 end },
	{ key = "sfoth10", name = "⚔️ Гроза арены", desc = "Запустить Dark SFOTH 10 раз", goal = 10, cur = function() return Stats.runsSfoth end },
	{ key = "nah_id_win", name = "😎 Nah, I'd win", desc = "Запустить Dark SFOTH 25 раз", goal = 25, cur = function() return Stats.runsSfoth end },
	{ key = "am10", name = "☣️ Выживший в бункере", desc = "Запустить AFTERMATH 10 раз", goal = 10, cur = function() return Stats.runsAftermath end },
	{ key = "dual", name = "🎭 Двуликий", desc = "Запустить Dark SFOTH и AFTERMATH за одну сессию", goal = 1, cur = function() return Stats.dualScript and 1 or 0 end },
	{ key = "ludoman", name = "🎰 Лудоман", desc = "Запустить любой скрипт 777 раз", goal = 777, cur = function() return Stats.runsTotal end },
	{ key = "peer1", name = "🤝 Ты мой враг или друг?", desc = "Встретить игрока с активным хабом", goal = 1, cur = function() return Stats.maxHubPeers end },
	{ key = "party10", name = "🎉 Вечеринка", desc = "Встретить 10 игроков с хабом в одной игре", goal = 10, cur = function() return Stats.maxHubPeers end },
	{ key = "party15", name = "🥳 Мега-пати", desc = "Встретить 15 игроков с хабом в одной игре", goal = 15, cur = function() return Stats.maxHubPeers end },
	{ key = "small_run", name = "👟 Маленькая пробежка", desc = "Пройти пешком 50 000 студов", goal = 50000, cur = function() return math.floor(Stats.walkDist) end },
	{ key = "walk1m", name = "🏃 Я не могу остановиться", desc = "Пройти пешком 1 000 000 студов", goal = 1000000, cur = function() return math.floor(Stats.walkDist) end },
	{ key = "air10h", name = "🕊️ Повелитель небес", desc = "Пробыть в воздухе 10 часов подряд", goal = 36000, cur = function() return math.floor(Stats.maxAirStreak) end },
	{ key = "wtf_air", name = "🤯 Что сдесь происходит", desc = "Находиться в воздухе 1 000 часов подряд", goal = 3600000, cur = function() return math.floor(Stats.maxAirStreak) end },
	{ key = "fly1t", name = "✈️ Любитель полётов", desc = "Пролететь 1 000 000 000 000 студов", goal = 1e12, cur = function() return math.floor(Stats.flyDist) end },
	{ key = "abyss_fly", name = "🌌 Покоритель бездны", desc = "Пролететь 10 триллионов студов", goal = 1e13, cur = function() return math.floor(Stats.flyDist) end },
	{ key = "jump1k", name = "🐇 Кузнечик", desc = "Совершить 1 000 прыжков", goal = 1000, cur = function() return Stats.jumps end },
	{ key = "kangaroo", name = "🦘 Кенгуру", desc = "Совершить 50 000 прыжков", goal = 50000, cur = function() return Stats.jumps end },
-- === [ЧАСТЬ 7 / 13] ===
	{ key = "night", name = "🦉 Ночной дозор", desc = "Запустить хаб с 03:00 до 05:00 ночи", goal = 1, cur = function() return Stats.nightOwl and 1 or 0 end },
	{ key = "friday13", name = "📅 Пятница 13-е", desc = "Запустить CoolHub в пятницу, 13-го числа", goal = 1, cur = function() return Stats.friday13 and 1 or 0 end },
	{ key = "idle30", name = "🗿 Каменная статуя", desc = "Простоять неподвижно 30 минут подряд", goal = 1800, cur = function() return math.floor(Stats.maxIdleStreak) end },
	{ key = "monument", name = "🏛️ Монумент", desc = "Простоять неподвижно 2 часа подряд", goal = 7200, cur = function() return math.floor(Stats.maxIdleStreak) end },
	{ key = "chairs100", name = "🪑 Стулья стульями", desc = "Накопить 100 часов в хабе", goal = 360000, cur = function() return math.floor(Stats.seconds) end },
	{ key = "chair", name = "👑 Абсолютный Стул", desc = "Накопить 99 999 часов в хабе", goal = CHAIR_SEC, cur = function() return math.floor(Stats.seconds) end },
	{ key = "generatoring", name = "⚡ Генераторин", desc = "Починить генератор 10 раз в AFTERMATH", goal = 10, cur = function() return Stats.genRepairs end },
	{ key = "engineer50", name = "☣️ Инженер от бога", desc = "Починить генератор 50 раз в AFTERMATH", goal = 50, cur = function() return Stats.genRepairs end },
	{ key = "energy100", name = "🏭 Главный энергетик", desc = "Починить генератор 100 раз в AFTERMATH", goal = 100, cur = function() return Stats.genRepairs end },
	{ key = "blades5", name = "🗡️ Коллекционер клинков", desc = "Подобрать 5 разных мечей за одну жизнь в SFOTH", goal = 5, cur = function() return Stats.maxSwordsLife end },
	{ key = "spartan", name = "🛡️ Спартанец", desc = "Выжить 15 минут без смертей в Dark SFOTH", goal = 900, cur = function() return math.floor(Stats.maxSfothSurvive) end },
	{ key = "berserk", name = "🔥 Берсерк", desc = "Сделать серию из 10 убийств без смертей в SFOTH", goal = 10, cur = function() return Stats.maxKillStreak end },
	{ key = "hitbox5", name = "🌀 Мастер хитбокса", desc = "Поразить 5 противников за 3 секунды в SFOTH", goal = 1, cur = function() return Stats.hitboxMulti5 end },
	{ key = "top10", name = "🔟 Десятка лучших", desc = "Попасть в топ-10 глобального лидерборда", goal = 1, cur = function() return (Stats.bestLbRank <= 10) and 1 or 0 end },
	{ key = "top3", name = "🥉 Подиум", desc = "Попасть в топ-3 глобального лидерборда", goal = 1, cur = function() return (Stats.bestLbRank <= 3) and 1 or 0 end },
	{ key = "top1", name = "🥇 Лидер списка", desc = "Занять 1-е место в глобальном лидерборде", goal = 1, cur = function() return (Stats.bestLbRank == 1) and 1 or 0 end },
	{ key = "platinum", name = "🏆 Платина", desc = "Открыть все остальные 34 достижения в хабе", goal = 34, cur = function()
		local c = 0
		for k, v in pairs(Stats.unlocked) do
			if k ~= "platinum" and v then c = c + 1 end
		end
		return c
	end }
}

local function countUnlocked()
	local c = 0
	for _, a in ipairs(achList) do
		if Stats.unlocked[a.key] then c = c + 1 end
	end
	return c
end

local function checkAchievements()
	local changed = false
	for _, a in ipairs(achList) do
		if not Stats.unlocked[a.key] and a.cur() >= a.goal then
			Stats.unlocked[a.key] = true
			changed = true
			showAchievementToast(a.name)
		end
	end
	if changed then saveStats() end
end

local hourNow = tonumber(os.date("%H")) or 12
if hourNow >= 3 and hourNow < 5 then Stats.nightOwl = true end
if tonumber(os.date("%w")) == 5 and tonumber(os.date("%d")) == 13 then Stats.friday13 = true end

local ProfileFrames = {
	{ id = "default", name = "⚪ Стандарт", tag = "", c1 = Color3.fromRGB(90, 90, 90), c2 = Color3.fromRGB(160, 160, 160), thick = 1.6, check = function() return true end },
	{ id = "arena", name = "🔥 Арена", tag = "[🔥 АРЕНА]", c1 = Color3.fromRGB(255, 70, 35), c2 = Color3.fromRGB(255, 190, 45), thick = 2.4, check = function() return Stats.unlocked.sfoth10 == true end },
	{ id = "bunker", name = "☣️ Бункер", tag = "[☣️ ИНЖЕНЕР]", c1 = Color3.fromRGB(45, 235, 110), c2 = Color3.fromRGB(20, 130, 65), thick = 2.4, check = function() return Stats.unlocked.generatoring == true end },
	{ id = "hakari", name = "🎰 Джекпот Хакари", tag = "[🎰 777 JACKPOT]", c1 = Color3.fromRGB(50, 255, 130), c2 = Color3.fromRGB(255, 220, 40), thick = 2.8, sparks = true, check = function() return Stats.unlocked.ludoman == true end },
	{ id = "gold", name = "👑 Золото", tag = "[👑 ЭЛИТА]", c1 = Color3.fromRGB(255, 215, 65), c2 = Color3.fromRGB(255, 250, 180), thick = 2.5, check = function() return countUnlocked() >= 20 end },
	{ id = "neon", name = "🌌 Неон Топ-3", tag = "[🌌 ТОП-3]", c1 = Color3.fromRGB(165, 70, 255), c2 = Color3.fromRGB(55, 220, 255), thick = 2.6, check = function() return Stats.unlocked.top3 == true end },
	{ id = "platinum", name = "🏆 Платина", tag = "[🏆 ПЛАТИНА]", c1 = Color3.fromRGB(255, 255, 255), c2 = Color3.fromRGB(255, 215, 70), thick = 3.0, check = function() return Stats.unlocked.platinum == true end }
}

local function getFrameById(fid)
	for _, fr in ipairs(ProfileFrames) do
		if fr.id == fid then return fr end
	end
	return ProfileFrames[1]
end

local function addStatValue(key, val, isMax)
	if Stats[key] == nil then return end
	if type(Stats[key]) == "boolean" then
		Stats[key] = true
	elseif isMax then
		if val > Stats[key] then Stats[key] = val end
	else
		Stats[key] = Stats[key] + (val or 1)
	end
	checkAchievements()
	saveStats()
end

if type(getgenv) == "function" then getgenv().CoolHub_AddStat = addStatValue end
_G.CoolHub_AddStat = addStatValue
-- === [ЧАСТЬ 8 / 13] ===
local Overlay = Instance.new("Frame", M)
Overlay.Size = UDim2.new(1, 0, 1, 0)
Overlay.BackgroundColor3 = Color3.new(0, 0, 0)
Overlay.BackgroundTransparency = 1
Overlay.Visible = false
Overlay.ZIndex = 20

local Modal = Instance.new("Frame", Overlay)
Modal.Size = UDim2.new(0, 340, 0, 195)
Modal.Position = UDim2.new(0.5, 0, 0.5, 0)
Modal.AnchorPoint = Vector2.new(0.5, 0.5)
Modal.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
Modal.ZIndex = 21
Instance.new("UICorner", Modal).CornerRadius = UDim.new(0, 12)
local mStroke = Instance.new("UIStroke", Modal)
mStroke.Color = Color3.fromRGB(245, 245, 245)
mStroke.Thickness = 1.5
local mScale = Instance.new("UIScale", Modal)
mScale.Scale = 0.8

local mIcon = Instance.new("ImageLabel", Modal)
mIcon.Size = UDim2.new(0, 56, 0, 56)
mIcon.Position = UDim2.new(0, 16, 0, 16)
mIcon.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
mIcon.ZIndex = 22
Instance.new("UICorner", mIcon).CornerRadius = UDim.new(0, 10)

local mTitle = Instance.new("TextLabel", Modal)
mTitle.Size = UDim2.new(1, -92, 0, 24)
mTitle.Position = UDim2.new(0, 82, 0, 16)
mTitle.BackgroundTransparency = 1
mTitle.TextColor3 = Color3.new(1, 1, 1)
mTitle.Font = Enum.Font.GothamBlack
mTitle.TextSize = 14
mTitle.TextXAlignment = Enum.TextXAlignment.Left
mTitle.ZIndex = 22

local mAsk = Instance.new("TextLabel", Modal)
mAsk.Size = UDim2.new(1, -92, 0, 36)
mAsk.Position = UDim2.new(0, 82, 0, 40)
mAsk.BackgroundTransparency = 1
mAsk.TextColor3 = Color3.fromRGB(185, 185, 185)
mAsk.Font = Enum.Font.Gotham
mAsk.TextSize = 11
mAsk.TextWrapped = true
mAsk.TextXAlignment = Enum.TextXAlignment.Left
mAsk.Text = "Вы точно хотите запустить этот скрипт?"
mAsk.ZIndex = 22

local mDesc = Instance.new("TextLabel", Modal)
mDesc.Size = UDim2.new(1, -32, 0, 36)
mDesc.Position = UDim2.new(0, 16, 0, 84)
mDesc.BackgroundTransparency = 1
mDesc.TextColor3 = Color3.fromRGB(150, 150, 150)
mDesc.Font = Enum.Font.Gotham
mDesc.TextSize = 11
mDesc.TextWrapped = true
mDesc.TextXAlignment = Enum.TextXAlignment.Left
mDesc.ZIndex = 22

local btnNo = Instance.new("TextButton", Modal)
btnNo.Size = UDim2.new(0.44, 0, 0, 36)
btnNo.Position = UDim2.new(0.04, 0, 1, -48)
btnNo.Text = "НЕТ (ОТМЕНА)"
btnNo.Font = Enum.Font.GothamBold
btnNo.TextSize = 11
btnNo.BackgroundColor3 = Color3.fromRGB(32, 32, 32)
btnNo.TextColor3 = Color3.fromRGB(235, 235, 235)
btnNo.ZIndex = 22
Instance.new("UICorner", btnNo).CornerRadius = UDim.new(0, 8)

local btnYes = Instance.new("TextButton", Modal)
btnYes.Size = UDim2.new(0.44, 0, 0, 36)
btnYes.Position = UDim2.new(0.52, 0, 1, -48)
btnYes.Text = "ДА, ЗАПУСТИТЬ"
btnYes.Font = Enum.Font.GothamBlack
btnYes.TextSize = 11
btnYes.BackgroundColor3 = activeTheme.accent
btnYes.TextColor3 = activeTheme.accentText
btnYes.ZIndex = 22
Instance.new("UICorner", btnYes).CornerRadius = UDim.new(0, 8)
table.insert(primaryButtons, btnYes)

local pendingScript, isLoading, iconCache, sessionRan = nil, false, {}, {}

local function closeModal()
	tw(mScale, 0.16, { Scale = 0.8 })
	tw(Overlay, 0.16, { BackgroundTransparency = 1 })
	task.wait(0.16)
	Overlay.Visible = false
	pendingScript = nil
end

local function applyGameIcon(imgLabel, placeIds)
	local id = placeIds and placeIds[1] or 0
	if not id or id <= 0 then return end
	if iconCache[id] then imgLabel.Image = iconCache[id] return end
	task.spawn(function()
		local ok, info = pcall(function() return MarketplaceService:GetProductInfo(id) end)
		if ok and info and info.IconImageAssetId and info.IconImageAssetId > 0 then
			local url = "rbxassetid://" .. tostring(info.IconImageAssetId)
			iconCache[id] = url
			if imgLabel and imgLabel.Parent then imgLabel.Image = url end
		end
	end)
end

local function askConfirm(item)
	if isLoading then return end
	pendingScript = item
	mTitle.Text = item.name
	mDesc.Text = item.desc
	applyGameIcon(mIcon, item.placeIds)
	btnYes.Text = "ДА, ЗАПУСТИТЬ"
	Overlay.Visible = true
	mScale.Scale = 0.8
	tw(Overlay, 0.2, { BackgroundTransparency = 0.42 })
	tw(mScale, 0.28, { Scale = 1 }, Enum.EasingStyle.Back)
end

bind(btnNo.MouseButton1Click, function() task.spawn(closeModal) end)
bind(btnYes.MouseButton1Click, function()
	if not pendingScript or isLoading then return end
	local item = pendingScript
	isLoading = true
	btnYes.Text = "ЗАГРУЗКА..."
	local ok, err = pcall(function()
		local code = game:HttpGet(BASE .. item.file)
		local fn, cErr = loadstring(code)
		if not fn then error(cErr) end
		fn()
	end)
	if ok then
		Stats.runsTotal = Stats.runsTotal + 1
		sessionRan[item.id] = true
		if item.id == "sfoth" then Stats.runsSfoth = Stats.runsSfoth + 1 end
		if item.id == "aftermath" then Stats.runsAftermath = Stats.runsAftermath + 1 end
		if sessionRan.sfoth and sessionRan.aftermath then Stats.dualScript = true end
		checkAchievements()
		saveStats()
		isLoading = false
		closeModal()
		collapseToMini()
	else
		btnYes.Text = "ОШИБКА (СМ. F9)"
		warn("[CoolHub] " .. tostring(err))
		task.wait(1.4)
		isLoading = false
		closeModal()
	end
end)
-- === [ЧАСТЬ 9 / 13] ===
local grid = Instance.new("UIGridLayout", pages[1])
grid.CellSize = UDim2.new(0.485, 0, 0, 78)
grid.CellPadding = UDim2.new(0.03, 0, 0, 10)
grid.SortOrder = Enum.SortOrder.LayoutOrder

for idx, item in ipairs(scripts) do
	local isRec = table.find(item.placeIds, game.PlaceId) ~= nil
	local card = Instance.new("TextButton", pages[1])
	card.LayoutOrder = isRec and 0 or idx
	card.Text = ""
	card.BackgroundColor3 = isRec and activeTheme.accent or Color3.fromRGB(22, 22, 22)
	Instance.new("UICorner", card).CornerRadius = UDim.new(0, 10)
	local st = Instance.new("UIStroke", card)
	st.Color = isRec and Color3.new(1, 1, 1) or Color3.fromRGB(65, 65, 65)
	if isRec then table.insert(primaryButtons, card) end

	local ico = Instance.new("ImageLabel", card)
	ico.Size = UDim2.new(0, 52, 0, 52)
	ico.Position = UDim2.new(0, 10, 0.5, -26)
	ico.BackgroundColor3 = Color3.fromRGB(34, 34, 34)
	applyGameIcon(ico, item.placeIds)
	Instance.new("UICorner", ico).CornerRadius = UDim.new(0, 8)

	local tLbl = Instance.new("TextLabel", card)
	tLbl.Size = UDim2.new(1, -74, 0, 22)
	tLbl.Position = UDim2.new(0, 70, 0, 10)
	tLbl.Text = isRec and ("★ " .. item.name) or item.name
	tLbl.Font = Enum.Font.GothamBlack
	tLbl.TextSize = 12
	tLbl.TextColor3 = isRec and activeTheme.accentText or Color3.fromRGB(245, 245, 245)
	tLbl.BackgroundTransparency = 1
	tLbl.TextXAlignment = Enum.TextXAlignment.Left
	tLbl.TextTruncate = Enum.TextTruncate.AtEnd

	local sLbl = Instance.new("TextLabel", card)
	sLbl.Size = UDim2.new(1, -74, 0, 34)
	sLbl.Position = UDim2.new(0, 70, 0, 34)
	sLbl.Text = item.desc
	sLbl.Font = Enum.Font.Gotham
	sLbl.TextSize = 10
	sLbl.TextWrapped = true
	sLbl.TextColor3 = isRec and Color3.fromRGB(45, 45, 45) or Color3.fromRGB(155, 155, 155)
	sLbl.BackgroundTransparency = 1
	sLbl.TextXAlignment = Enum.TextXAlignment.Left
	sLbl.TextYAlignment = Enum.TextYAlignment.Top

	bind(card.MouseButton1Click, function() askConfirm(item) end)
end

local uLay = Instance.new("UIListLayout", pages[2])
uLay.Padding = UDim.new(0, 8)

local function utilBtn(txt, primary)
	local b = Instance.new("TextButton", pages[2])
	b.Size = UDim2.new(1, 0, 0, 36)
	b.Text = txt
	b.Font = Enum.Font.GothamBold
	b.TextSize = 11
	b.BackgroundColor3 = primary and activeTheme.accent or Color3.fromRGB(22, 22, 22)
	b.TextColor3 = primary and activeTheme.accentText or Color3.fromRGB(240, 240, 240)
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
	local st = Instance.new("UIStroke", b)
	st.Color = primary and Color3.new(1, 1, 1) or Color3.fromRGB(65, 65, 65)
	if primary then table.insert(primaryButtons, b) end
	return b
end

local antiAfkOn, beaconOn = true, false
local bAfk = utilBtn("🛡️ Anti-AFK (Не кикает за АФК): ВКЛ", true)
local bTheme = utilBtn("🎨 Тема оформления: Авто (" .. activeTheme.label .. ")", false)
local bBeacon = utilBtn("📡 Сигнал CoolHub для игроков рядом: ВЫКЛ", false)
local bReload = utilBtn("🔄 Перезагрузить лаунчер (Обновить с GitHub)", false)
local bCopy = utilBtn("📋 Скопировать PlaceId (" .. tostring(game.PlaceId) .. ")", false)
local bRejoin = utilBtn("🚪 Перезайти на этот сервер (Rejoin)", false)
local bHop = utilBtn("🌐 Сменить сервер (Server Hop)", false)

bind(LP.Idled, function()
	if antiAfkOn then
		pcall(function() VirtualUser:CaptureController() VirtualUser:ClickButton2(Vector2.new()) end)
	end
end)

bind(bAfk.MouseButton1Click, function()
	antiAfkOn = not antiAfkOn
	bAfk.Text = antiAfkOn and "🛡️ Anti-AFK (Не кикает за АФК): ВКЛ" or "🛡️ Anti-AFK (Не кикает за АФК): ВЫКЛ"
end)

bind(bTheme.MouseButton1Click, function()
	themeModeIdx = (themeModeIdx % #themeKeys) + 1
	local k = themeKeys[themeModeIdx]
	applyTheme(k)
	bTheme.Text = (k == "auto") and ("🎨 Тема оформления: Авто (" .. activeTheme.label .. ")") or ("🎨 Тема оформления: " .. activeTheme.label)
end)

local function applyBeacon(char)
	if not beaconOn or not char then return end
	local r = char:FindFirstChild("HumanoidRootPart") or char:WaitForChild("HumanoidRootPart", 5)
	if r and not r:FindFirstChild("BM75") then
		local mark = Instance.new("Sound", r)
		mark.Name = "BM75"
		mark.Volume = 0
	end
end

bind(bBeacon.MouseButton1Click, function()
	beaconOn = not beaconOn
	bBeacon.Text = beaconOn and "📡 Сигнал CoolHub для игроков рядом: ВКЛ" or "📡 Сигнал CoolHub для игроков рядом: ВЫКЛ"
	if beaconOn then
		applyBeacon(LP.Character)
	else
		local r = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
		if r and r:FindFirstChild("BM75") then r.BM75:Destroy() end
	end
end)

bind(bReload.MouseButton1Click, function()
	bReload.Text = "Обновление..."
	saveStats()
	local ok, code = pcall(function() return game:HttpGet(BASE .. "Loader.lua") end)
	if ok and type(code) == "string" then
		SG:Destroy()
		local fn = loadstring(code)
		if fn then fn() end
	else
		bReload.Text = "Ошибка загрузки!"
		task.wait(1.5)
		if bReload.Parent then bReload.Text = "🔄 Перезагрузить лаунчер (Обновить с GitHub)" end
	end
end)

bind(bCopy.MouseButton1Click, function()
	if setclipboard then
		setclipboard(tostring(game.PlaceId))
		bCopy.Text = "PlaceId скопирован!"
		task.wait(1.2)
		if bCopy.Parent then bCopy.Text = "📋 Скопировать PlaceId (" .. tostring(game.PlaceId) .. ")" end
	end
end)

bind(bRejoin.MouseButton1Click, function()
	saveStats()
	TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LP)
end)

bind(bHop.MouseButton1Click, function()
	bHop.Text = "Поиск сервера..."
	local url = string.format("https://roblox.com", game.PlaceId)
	local ok, data = pcall(function() return HttpService:JSONDecode(game:HttpGet(url)) end)
	if ok and data and type(data.data) == "table" then
		local valid = {}
		for _, srv in ipairs(data.data) do
			if srv.id ~= game.JobId and type(srv.playing) == "number" and type(srv.maxPlayers) == "number" and srv.playing < srv.maxPlayers then
				table.insert(valid, srv.id)
			end
		end
		if #valid > 0 then
			saveStats()
			TeleportService:TeleportToPlaceInstance(game.PlaceId, valid[math.random(1, #valid)], LP)
			return
		end
	end
	bHop.Text = "Другой сервер не найден"
	task.wait(1.5)
	if bHop.Parent then bHop.Text = "🌐 Сменить сервер (Server Hop)" end
end)
-- === [ЧАСТЬ 10 / 13] ===
local pLay = Instance.new("UIListLayout", pages[3])
pLay.Padding = UDim.new(0, 8)
pLay.SortOrder = Enum.SortOrder.LayoutOrder

local pCard = Instance.new("Frame", pages[3])
pCard.LayoutOrder = 1
pCard.Size = UDim2.new(1, 0, 0, 86)
pCard.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
Instance.new("UICorner", pCard).CornerRadius = UDim.new(0, 10)
Instance.new("UIStroke", pCard).Color = Color3.fromRGB(60, 60, 60)

local avHolder = Instance.new("Frame", pCard)
avHolder.Size = UDim2.new(0, 60, 0, 60)
avHolder.Position = UDim2.new(0, 11, 0, 13)
avHolder.BackgroundTransparency = 1

local av = Instance.new("ImageButton", avHolder)
av.Size = UDim2.new(1, 0, 1, 0)
av.BackgroundColor3 = Color3.fromRGB(32, 32, 32)
av.AutoButtonColor = false
Instance.new("UICorner", av).CornerRadius = UDim.new(1, 0)
pcall(function()
	av.Image = Players:GetUserThumbnailAsync(LP.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
end)

local avStroke = Instance.new("UIStroke", av)
avStroke.Color = Color3.new(1, 1, 1)
avStroke.Thickness = 2
local avGrad = Instance.new("UIGradient", avStroke)

local gameName = "Неизвестная игра"
pcall(function() gameName = MarketplaceService:GetProductInfo(game.PlaceId).Name end)

local pInfo = Instance.new("TextLabel", pCard)
pInfo.Size = UDim2.new(1, -86, 0, 50)
pInfo.Position = UDim2.new(0, 80, 0, 7)
pInfo.BackgroundTransparency = 1
pInfo.TextColor3 = Color3.fromRGB(240, 240, 240)
pInfo.Font = Enum.Font.GothamSemibold
pInfo.TextSize = 11
pInfo.TextXAlignment = Enum.TextXAlignment.Left
pInfo.TextYAlignment = Enum.TextYAlignment.Top
pInfo.TextWrapped = true

local bFrame = Instance.new("TextButton", pCard)
bFrame.Size = UDim2.new(1, -88, 0, 20)
bFrame.Position = UDim2.new(0, 80, 0, 59)
bFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
bFrame.TextColor3 = Color3.fromRGB(235, 235, 235)
bFrame.Font = Enum.Font.GothamBold
bFrame.TextSize = 10
Instance.new("UICorner", bFrame).CornerRadius = UDim.new(0, 6)

local function applyAvatarFrameUI()
	local fr = getFrameById(Stats.selectedFrame)
	if not fr.check() then
		fr = ProfileFrames[1]
		Stats.selectedFrame = fr.id
	end
	avStroke.Thickness = fr.thick
	avGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, fr.c1),
		ColorSequenceKeypoint.new(0.5, fr.c2),
		ColorSequenceKeypoint.new(1, fr.c1)
	})
	bFrame.Text = "🖼️ Рамка: " .. fr.name .. " (сменить)"
	local tagStr = (fr.tag ~= "") and (" " .. fr.tag) or ""
	pInfo.Text = string.format("Игрок: %s%s\nИгра: %s\nPlaceId: %d", LP.Name, tagStr, gameName, game.PlaceId)
end

local function cycleAvatarFrame()
	local curIdx = 1
	for i, fr in ipairs(ProfileFrames) do
		if fr.id == Stats.selectedFrame then curIdx = i break end
	end
	for step = 1, #ProfileFrames do
		local nextIdx = ((curIdx + step - 1) % #ProfileFrames) + 1
		local cand = ProfileFrames[nextIdx]
		if cand.check() then
			Stats.selectedFrame = cand.id
			applyAvatarFrameUI()
			saveStats()
			return
		end
	end
end

bind(bFrame.MouseButton1Click, cycleAvatarFrame)
bind(av.MouseButton1Click, cycleAvatarFrame)
applyAvatarFrameUI()

local function spawnHakariSpark()
	if not avHolder.Parent then return end
	local sp = Instance.new("Frame", avHolder)
	local sz = math.random(2, 4)
	sp.Size = UDim2.new(0, sz, 0, sz)
	sp.AnchorPoint = Vector2.new(0.5, 0.5)
	local ang = math.rad(math.random(0, 359))
	local r0 = 30
	local r1 = math.random(40, 48)
	sp.Position = UDim2.new(0.5, math.cos(ang) * r0, 0.5, math.sin(ang) * r0)
	sp.BackgroundColor3 = (math.random(1, 2) == 1) and Color3.fromRGB(55, 255, 135) or Color3.fromRGB(255, 220, 50)
	sp.BorderSizePixel = 0
	sp.ZIndex = 6
	Instance.new("UICorner", sp).CornerRadius = UDim.new(1, 0)
	tw(sp, 0.45, {
		Position = UDim2.new(0.5, math.cos(ang) * r1, 0.5, math.sin(ang) * r1),
		BackgroundTransparency = 1,
		Size = UDim2.new(0, 1, 0, 1)
	})
	Debris:AddItem(sp, 0.48)
end
-- === [ЧАСТЬ 11 / 13] ===
local rCard = Instance.new("Frame", pages[3])
rCard.LayoutOrder = 2
rCard.Size = UDim2.new(1, 0, 0, 92)
rCard.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
Instance.new("UICorner", rCard).CornerRadius = UDim.new(0, 10)
Instance.new("UIStroke", rCard).Color = Color3.fromRGB(60, 60, 60)

local rankTitle = Instance.new("TextLabel", rCard)
rankTitle.Size = UDim2.new(1, -24, 0, 22)
rankTitle.Position = UDim2.new(0, 12, 0, 8)
rankTitle.BackgroundTransparency = 1
rankTitle.Font = Enum.Font.GothamBlack
rankTitle.TextSize = 13
rankTitle.TextXAlignment = Enum.TextXAlignment.Left

local timeStats = Instance.new("TextLabel", rCard)
timeStats.Size = UDim2.new(1, -24, 0, 16)
timeStats.Position = UDim2.new(0, 12, 0, 32)
timeStats.BackgroundTransparency = 1
timeStats.TextColor3 = Color3.fromRGB(185, 185, 185)
timeStats.Font = Enum.Font.Gotham
timeStats.TextSize = 11
timeStats.TextXAlignment = Enum.TextXAlignment.Left

local barBg = Instance.new("Frame", rCard)
barBg.Size = UDim2.new(1, -24, 0, 10)
barBg.Position = UDim2.new(0, 12, 0, 54)
barBg.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
Instance.new("UICorner", barBg).CornerRadius = UDim.new(1, 0)

local barFill = Instance.new("Frame", barBg)
barFill.Size = UDim2.new(0, 0, 1, 0)
barFill.BackgroundColor3 = activeTheme.accent
Instance.new("UICorner", barFill).CornerRadius = UDim.new(1, 0)

local nextRankLbl = Instance.new("TextLabel", rCard)
nextRankLbl.Size = UDim2.new(1, -24, 0, 16)
nextRankLbl.Position = UDim2.new(0, 12, 0, 69)
nextRankLbl.BackgroundTransparency = 1
nextRankLbl.TextColor3 = Color3.fromRGB(130, 130, 130)
nextRankLbl.Font = Enum.Font.Gotham
nextRankLblnextRankLbl
	local ok, err = pcall(function()
		local code = game:HttpGet(BASE .. item.file)
		local fn, cErr = loadstring(code)
		if not fn then error(cErr) end
		fn()
	end)
	if ok then
		Stats.runsTotal = Stats.runsTotal + 1
		sessionRan[item.id] = true
		if item.id == "sfoth" then Stats.runsSfoth = Stats.runsSfoth + 1 end
		if item.id == "aftermath" then Stats.runsAftermath = Stats.runsAftermath + 1 end
		if sessionRan.sfoth and sessionRan.aftermath then Stats.dualScript = true end
		checkAchievements()
		saveStats()
		isLoading = false
		closeModal()
		collapseToMini()
	else
		btnYes.Text = "ОШИБКА (СМ. F9)"
		warn("[CoolHub] " .. tostring(err))
		task.wait(1.4)
		isLoading = false
		closeModal()
	end
end)
-- === [ЧАСТЬ 9 / 14] ===
local grid = Instance.new("UIGridLayout", pages[1])
grid.CellSize = UDim2.new(0.485, 0, 0, 78)
grid.CellPadding = UDim2.new(0.03, 0, 0, 10)
grid.SortOrder = Enum.SortOrder.LayoutOrder

for idx, item in ipairs(scripts) do
	local isRec = table.find(item.placeIds, game.PlaceId) ~= nil
	local card = Instance.new("TextButton", pages[1])
	card.LayoutOrder = isRec and 0 or idx
	card.Text = ""
	card.BackgroundColor3 = isRec and activeTheme.accent or Color3.fromRGB(22, 22, 22)
	Instance.new("UICorner", card).CornerRadius = UDim.new(0, 10)
	local st = Instance.new("UIStroke", card)
	st.Color = isRec and Color3.new(1, 1, 1) or Color3.fromRGB(65, 65, 65)
	if isRec then table.insert(primaryButtons, card) end

	local ico = Instance.new("ImageLabel", card)
	ico.Size = UDim2.new(0, 52, 0, 52)
	ico.Position = UDim2.new(0, 10, 0.5, -26)
	ico.BackgroundColor3 = Color3.fromRGB(34, 34, 34)
	applyGameIcon(ico, item.placeIds)
	Instance.new("UICorner", ico).CornerRadius = UDim.new(0, 8)

	local tLbl = Instance.new("TextLabel", card)
	tLbl.Size = UDim2.new(1, -74, 0, 22)
	tLbl.Position = UDim2.new(0, 70, 0, 10)
	tLbl.Text = isRec and ("★ " .. item.name) or item.name
	tLbl.Font = Enum.Font.GothamBlack
	tLbl.TextSize = 12
	tLbl.TextColor3 = isRec and activeTheme.accentText or Color3.fromRGB(245, 245, 245)
	tLbl.BackgroundTransparency = 1
	tLbl.TextXAlignment = Enum.TextXAlignment.Left
	tLbl.TextTruncate = Enum.TextTruncate.AtEnd

	local sLbl = Instance.new("TextLabel", card)
	sLbl.Size = UDim2.new(1, -74, 0, 34)
	sLbl.Position = UDim2.new(0, 70, 0, 34)
	sLbl.Text = item.desc
	sLbl.Font = Enum.Font.Gotham
	sLbl.TextSize = 10
	sLbl.TextWrapped = true
	sLbl.TextColor3 = isRec and Color3.fromRGB(45, 45, 45) or Color3.fromRGB(155, 155, 155)
	sLbl.BackgroundTransparency = 1
	sLbl.TextXAlignment = Enum.TextXAlignment.Left
	sLbl.TextYAlignment = Enum.TextYAlignment.Top

	bind(card.MouseButton1Click, function() askConfirm(item) end)
end
-- === [ЧАСТЬ 10 / 14] ===
local uLay = Instance.new("UIListLayout", pages[2])
uLay.Padding = UDim.new(0, 8)

local function utilBtn(txt, primary)
	local b = Instance.new("TextButton", pages[2])
	b.Size = UDim2.new(1, 0, 0, 36)
	b.Text = txt
	b.Font = Enum.Font.GothamBold
	b.TextSize = 11
	b.BackgroundColor3 = primary and activeTheme.accent or Color3.fromRGB(22, 22, 22)
	b.TextColor3 = primary and activeTheme.accentText or Color3.fromRGB(240, 240, 240)
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
	local st = Instance.new("UIStroke", b)
	st.Color = primary and Color3.new(1, 1, 1) or Color3.fromRGB(65, 65, 65)
	if primary then table.insert(primaryButtons, b) end
	return b
end

local antiAfkOn, beaconOn = true, false
local bAfk = utilBtn("🛡️ Anti-AFK (Не кикает за АФК): ВКЛ", true)
local bTheme = utilBtn("🎨 Тема оформления: Авто (" .. activeTheme.label .. ")", false)
local bBeacon = utilBtn("📡 Сигнал CoolHub для игроков рядом: ВЫКЛ", false)
local bReload = utilBtn("🔄 Перезагрузить лаунчер (Обновить с GitHub)", false)
local bCopy = utilBtn("📋 Скопировать PlaceId (" .. tostring(game.PlaceId) .. ")", false)
local bRejoin = utilBtn("🚪 Перезайти на этот сервер (Rejoin)", false)
local bHop = utilBtn("🌐 Сменить сервер (Server Hop)", false)

bind(LP.Idled, function()
	if antiAfkOn then pcall(function() VirtualUser:CaptureController() VirtualUser:ClickButton2(Vector2.new()) end) end
end)
bind(bAfk.MouseButton1Click, function()
	antiAfkOn = not antiAfkOn
	bAfk.Text = antiAfkOn and "🛡️ Anti-AFK (Не кикает за АФК): ВКЛ" or "🛡️ Anti-AFK (Не кикает за АФК): ВЫКЛ"
end)
bind(bTheme.MouseButton1Click, function()
	themeModeIdx = (themeModeIdx % #themeKeys) + 1
	local k = themeKeys[themeModeIdx]
	applyTheme(k)
	bTheme.Text = (k == "auto") and ("🎨 Тема оформления: Авто (" .. activeTheme.label .. ")") or ("🎨 Тема оформления: " .. activeTheme.label)
end)

local function applyBeacon(char)
	if not beaconOn or not char then return end
	local r = char:FindFirstChild("HumanoidRootPart") or char:WaitForChild("HumanoidRootPart", 5)
	if r and not r:FindFirstChild("BM75") then
		local mark = Instance.new("Sound", r) mark.Name = "BM75" mark.Volume = 0
	end
end
bind(bBeacon.MouseButton1Click, function()
	beaconOn = not beaconOn
	bBeacon.Text = beaconOn and "📡 Сигнал CoolHub для игроков рядом: ВКЛ" or "📡 Сигнал CoolHub для игроков рядом: ВЫКЛ"
	if beaconOn then applyBeacon(LP.Character) else
		local r = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
		if r and r:FindFirstChild("BM75") then r.BM75:Destroy() end
	end
end)
bind(bReload.MouseButton1Click, function()
	bReload.Text = "Обновление..." saveStats()
	local ok, code = pcall(function() return game:HttpGet(BASE .. "Loader.lua") end)
	if ok and type(code) == "string" then SG:Destroy() local fn = loadstring(code) if fn then fn() end
	else bReload.Text = "Ошибка загрузки!" task.wait(1.5) if bReload.Parent then bReload.Text = "🔄 Перезагрузить лаунчер (Обновить с GitHub)" end end
end)
bind(bCopy.MouseButton1Click, function()
	if setclipboard then setclipboard(tostring(game.PlaceId)) bCopy.Text = "PlaceId скопирован!" task.wait(1.2)
		if bCopy.Parent then bCopy.Text = "📋 Скопировать PlaceId (" .. tostring(game.PlaceId) .. ")" end end
end)
bind(bRejoin.MouseButton1Click, function() saveStats() TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LP) end)
bind(bHop.MouseButton1Click, function()
	bHop.Text = "Поиск сервера..."
	local url = string.format("https://roblox.com", game.PlaceId)
	local ok, data = pcall(function() return HttpService:JSONDecode(game:HttpGet(url)) end)
	if ok and data and type(data.data) == "table" then
		local valid = {}
		for _, srv in ipairs(data.data) do
			if srv.id ~= game.JobId and type(srv.playing) == "number" and type(srv.maxPlayers) == "number" and srv.playing < srv.maxPlayers then table.insert(valid, srv.id) end
		end
		if #valid > 0 then saveStats() TeleportService:TeleportToPlaceInstance(game.PlaceId, valid[math.random(1, #valid)], LP) return end
	end
	bHop.Text = "Другой сервер не найден" task.wait(1.5) if bHop.Parent then bHop.Text = "🌐 Сменить сервер (Server Hop)" end
end)
-- === [ЧАСТЬ 11 / 14] ===
local pLay = Instance.new("UIListLayout", pages[3])
pLay.Padding = UDim.new(0, 8)
pLay.SortOrder = Enum.SortOrder.LayoutOrder

local pCard = Instance.new("Frame", pages[3])
pCard.LayoutOrder = 1
pCard.Size = UDim2.new(1, 0, 0, 86)
pCard.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
Instance.new("UICorner", pCard).CornerRadius = UDim.new(0, 10)
Instance.new("UIStroke", pCard).Color = Color3.fromRGB(60, 60, 60)

local avHolder = Instance.new("Frame", pCard)
avHolder.Size = UDim2.new(0, 60, 0, 60)
avHolder.Position = UDim2.new(0, 11, 0, 13)
avHolder.BackgroundTransparency = 1

local av = Instance.new("ImageButton", avHolder)
av.Size = UDim2.new(1, 0, 1, 0)
av.BackgroundColor3 = Color3.fromRGB(32, 32, 32)
av.AutoButtonColor = false
Instance.new("UICorner", av).CornerRadius = UDim.new(1, 0)
pcall(function() av.Image = Players:GetUserThumbnailAsync(LP.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150) end)

local avStroke = Instance.new("UIStroke", av)
avStroke.Color = Color3.new(1, 1, 1)
avStroke.Thickness = 2
local avGrad = Instance.new("UIGradient", avStroke)

local gameName = "Неизвестная игра"
pcall(function() gameName = MarketplaceService:GetProductInfo(game.PlaceId).Name end)

local pInfo = Instance.new("TextLabel", pCard)
pInfo.Size = UDim2.new(1, -86, 0, 50)
pInfo.Position = UDim2.new(0, 80, 0, 7)
pInfo.BackgroundTransparency = 1
pInfo.TextColor3 = Color3.fromRGB(240, 240, 240)
pInfo.Font = Enum.Font.GothamSemibold
pInfo.TextSize = 11
pInfo.TextXAlignment = Enum.TextXAlignment.Left
pInfo.TextYAlignment = Enum.TextYAlignment.Top
pInfo.TextWrapped = true

local bFrame = Instance.new("TextButton", pCard)
bFrame.Size = UDim2.new(1, -88, 0, 20)
bFrame.Position = UDim2.new(0, 80, 0, 59)
bFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
bFrame.TextColor3 = Color3.fromRGB(235, 235, 235)
bFrame.Font = Enum.Font.GothamBold
bFrame.TextSize = 10
Instance.new("UICorner", bFrame).CornerRadius = UDim.new(0, 6)

local function applyAvatarFrameUI()
	local fr = getFrameById(Stats.selectedFrame)
	if not fr.check() then fr = ProfileFrames[1] Stats.selectedFrame = fr.id end
	avStroke.Thickness = fr.thick
	avGrad.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, fr.c1), ColorSequenceKeypoint.new(0.5, fr.c2), ColorSequenceKeypoint.new(1, fr.c1) })
	bFrame.Text = "🖼️ Рамка: " .. fr.name .. " (сменить)"
	local tagStr = (fr.tag ~= "") and (" " .. fr.tag) or ""
	pInfo.Text = string.format("Игрок: %s%s\nИгра: %s\nPlaceId: %d", LP.Name, tagStr, gameName, game.PlaceId)
end

local function cycleAvatarFrame()
	local curIdx = 1
	for i, fr in ipairs(ProfileFrames) do if fr.id == Stats.selectedFrame then curIdx = i break end end
	for step = 1, #ProfileFrames do
		local nextIdx = ((curIdx + step - 1) % #ProfileFrames) + 1
		local cand = ProfileFrames[nextIdx]
		if cand.check() then Stats.selectedFrame = cand.id applyAvatarFrameUI() saveStats() return end
	end
end

bind(bFrame.MouseButton1Click, cycleAvatarFrame)
bind(av.MouseButton1Click, cycleAvatarFrame)
applyAvatarFrameUI()

local function spawnHakariSpark()
	if not avHolder.Parent then return end
	local sp = Instance.new("Frame", avHolder)
	local sz = math.random(2, 4)
	sp.Size = UDim2.new(0, sz, 0, sz)
	sp.AnchorPoint = Vector2.new(0.5, 0.5)
	local ang = math.rad(math.random(0, 359))
	local r0, r1 = 30, math.random(40, 48)
	sp.Position = UDim2.new(0.5, math.cos(ang) * r0, 0.5, math.sin(ang) * r0)
	sp.BackgroundColor3 = (math.random(1, 2) == 1) and Color3.fromRGB(55, 255, 135) or Color3.fromRGB(255, 220, 50)
	sp.BorderSizePixel = 0 sp.ZIndex = 6
	Instance.new("UICorner", sp).CornerRadius = UDim.new(1, 0)
	tw(sp, 0.45, { Position = UDim2.new(0.5, math.cos(ang) * r1, 0.5, math.sin(ang) * r1), BackgroundTransparency = 1, Size = UDim2.new(0, 1, 0, 1) })
	Debris:AddItem(sp, 0.48)
end
-- === [ЧАСТЬ 12 / 14] ===
local rCard = Instance.new("Frame", pages[3])
rCard.LayoutOrder = 2 rCard.Size = UDim2.new(1, 0, 0, 92) rCard.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
Instance.new("UICorner", rCard).CornerRadius = UDim.new(0, 10)
Instance.new("UIStroke", rCard).Color = Color3.fromRGB(60, 60, 60)

local rankTitle = Instance.new("TextLabel", rCard)
rankTitle.Size = UDim2.new(1, -24, 0, 22) rankTitle.Position = UDim2.new(0, 12, 0, 8) rankTitle.BackgroundTransparency = 1
rankTitle.Font = Enum.Font.GothamBlack rankTitle.TextSize = 13 rankTitle.TextXAlignment = Enum.TextXAlignment.Left

local timeStats = Instance.new("TextLabel", rCard)
timeStats.Size = UDim2.new(1, -24, 0, 16) timeStats.Position = UDim2.new(0, 12, 0, 32) timeStats.BackgroundTransparency = 1
timeStats.TextColor3 = Color3.fromRGB(185, 185, 185) timeStats.Font = Enum.Font.Gotham timeStats.TextSize = 11 timeStats.TextXAlignment = Enum.TextXAlignment.Left

local barBg = Instance.new("Frame", rCard)
barBg.Size = UDim2.new(1, -24, 0, 10) barBg.Position = UDim2.new(0, 12, 0, 54) barBg.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
Instance.new("UICorner", barBg).CornerRadius = UDim.new(1, 0)

local barFill = Instance.new("Frame", barBg)
barFill.Size = UDim2.new(0, 0, 1, 0) barFill.BackgroundColor3 = activeTheme.accent
Instance.new("UICorner", barFill).CornerRadius = UDim.new(1, 0)

local nextRankLbl = Instance.new("TextLabel", rCard)
nextRankLbl.Size = UDim2.new(1, -24, 0, 16) nextRankLbl.Position = UDim2.new(0, 12, 0, 69) nextRankLbl.BackgroundTransparency = 1
nextRankLbl.TextColor3 = Color3.fromRGB(130, 130, 130) nextRankLbl.Font = Enum.Font.Gotham nextRankLbl.TextSize = 10 nextRankLbl.TextXAlignment = Enum.TextXAlignment.Left

local bLeaderboard = Instance.new("TextButton", pages[3])
bLeaderboard.LayoutOrder = 3 bLeaderboard.Size = UDim2.new(1, 0, 0, 36)
bLeaderboard.Text = "🌍 Глобальный Лидерборд пользователей CoolHub"
bLeaderboard.Font = Enum.Font.GothamBlack bLeaderboard.TextSize = 11
bLeaderboard.BackgroundColor3 = activeTheme.accent bLeaderboard.TextColor3 = activeTheme.accentText
Instance.new("UICorner", bLeaderboard).CornerRadius = UDim.new(0, 8)
table.insert(primaryButtons, bLeaderboard)

local LbOverlay = Instance.new("Frame", M)
LbOverlay.Size = UDim2.new(1, 0, 1, 0) LbOverlay.BackgroundColor3 = Color3.new(0, 0, 0)
LbOverlay.BackgroundTransparency = 0.35 LbOverlay.Visible = false LbOverlay.ZIndex = 30

local LbBox = Instance.new("Frame", LbOverlay)
LbBox.Size = UDim2.new(0, 440, 0, 310) LbBox.Position = UDim2.new(0.5, 0, 0.5, 0)
LbBox.AnchorPoint = Vector2.new(0.5, 0.5) LbBox.BackgroundColor3 = Color3.fromRGB(16, 16, 16) LbBox.ZIndex = 31
Instance.new("UICorner", LbBox).CornerRadius = UDim.new(0, 12)
Instance.new("UIStroke", LbBox).Color = Color3.fromRGB(245, 245, 245)

local LbHead = Instance.new("TextLabel", LbBox)
LbHead.Size = UDim2.new(1, -50, 0, 36) LbHead.Position = UDim2.new(0, 14, 0, 4)
LbHead.BackgroundTransparency = 1 LbHead.Text = "🌍 ТОП ИГРОКОВ COOLHUB (ОБЛАКО)"
LbHead.TextColor3 = Color3.new(1, 1, 1) LbHead.Font = Enum.Font.GothamBlack LbHead.TextSize = 13
LbHead.TextXAlignment = Enum.TextXAlignment.Left LbHead.ZIndex = 32

local LbClose = Instance.new("TextButton", LbBox)
LbClose.Size = UDim2.new(0, 28, 0, 28) LbClose.Position = UDim2.new(1, -34, 0, 6)
LbClose.Text = "X" LbClose.Font = Enum.Font.GothamBold LbClose.TextSize = 12
LbClose.BackgroundColor3 = Color3.fromRGB(245, 245, 245) LbClose.TextColor3 = Color3.fromRGB(10, 10, 10) LbClose.ZIndex = 32
Instance.new("UICorner", LbClose).CornerRadius = UDim.new(0, 7)
bind(LbClose.MouseButton1Click, function() LbOverlay.Visible = false end)

local LbScroll = Instance.new("ScrollingFrame", LbBox)
LbScroll.Size = UDim2.new(1, -24, 1, -48) LbScroll.Position = UDim2.new(0, 12, 0, 42)
LbScroll.BackgroundColor3 = Color3.fromRGB(22, 22, 22) LbScroll.BorderSizePixel = 0
LbScroll.ScrollBarThickness = 4 LbScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y LbScroll.CanvasSize = UDim2.new(0, 0, 0, 0) LbScroll.ZIndex = 32
Instance.new("UICorner", LbScroll).CornerRadius = UDim.new(0, 8)
Instance.new("UIListLayout", LbScroll).Padding = UDim.new(0, 5)
local lbPad = Instance.new("UIPadding", LbScroll) lbPad.PaddingTop = UDim.new(0, 6) lbPad.PaddingLeft = UDim.new(0, 6) lbPad.PaddingRight = UDim.new(0, 6)
-- === [ЧАСТЬ 13 / 14] ===
local ranks = {
	{ name = "🌱 Новичок", min = 0, max = 300, col = Color3.fromRGB(200, 200, 200) },
	{ name = "⚡ Любитель", min = 300, max = 1200, col = Color3.fromRGB(100, 220, 255) },
	{ name = "🔥 Опытный", min = 1200, max = 3600, col = Color3.fromRGB(120, 255, 140) },
	{ name = "💎 Ветеран", min = 3600, max = 10800, col = Color3.fromRGB(200, 130, 255) },
	{ name = "👑 Элита CoolHub", min = 10800, max = 36000, col = Color3.fromRGB(255, 215, 70) },
	{ name = "🌌 Легенда Хаба", min = 36000, max = CHAIR_SEC, col = Color3.fromRGB(255, 90, 90) },
	{ name = "🪑 СТУЛ", min = CHAIR_SEC, max = math.huge, col = Color3.fromRGB(210, 150, 85) }
}

local function getRankInfo(sec)
	local cur = ranks[1]
	for _, r in ipairs(ranks) do if sec >= r.min then cur = r end end
	return cur, math.floor(sec / 60) + 1
end

local reqFunc = (syn and syn.request) or http_request or request or (http and http.request)
local function isFirebaseConfigured()
	return reqFunc and FIREBASE_URL ~= "https://firebaseio.com" and not string.find(FIREBASE_URL, "ТВОЙ%-ПРОЕКТ")
end

local function restoreFromFirebase()
	if not isFirebaseConfigured() then return end
	local ok, res = pcall(function() return reqFunc({ Url = string.format("%s/users/%d.json", FIREBASE_URL, LP.UserId), Method = "GET" }) end)
	if not ok or not res or not res.Body then return end
	local dOk, cloud = pcall(function() return HttpService:JSONDecode(res.Body) end)
	if not dOk or type(cloud) ~= "table" then return end

	local src = (type(cloud.fullStats) == "table") and cloud.fullStats or cloud
	for k, v in pairs(src) do
		if k == "unlocked" and type(v) == "table" then
			for ak, avVal in pairs(v) do if avVal == true then Stats.unlocked[ak] = true end end
		elseif k == "selectedFrame" and type(v) == "string" and Stats.selectedFrame == "default" then
			Stats.selectedFrame = v
		elseif type(Stats[k]) == "number" and type(v) == "number" then
			if k == "bestLbRank" then if v > 0 and v < Stats.bestLbRank then Stats.bestLbRank = v end
			elseif v > Stats[k] then Stats[k] = v end
		elseif type(Stats[k]) == "boolean" and v == true then Stats[k] = true end
	end
	checkAchievements() applyAvatarFrameUI() saveStats()
end

local function syncFirebase()
	if not isFirebaseConfigured() then return end
	local rInfo, lvl = getRankInfo(Stats.seconds)
	local payload = HttpService:JSONEncode({
		userId = LP.UserId, name = LP.Name, rank = rInfo.name, lvl = lvl,
		seconds = math.floor(Stats.seconds), achs = countUnlocked(),
		frame = Stats.selectedFrame, fullStats = Stats, updatedAt = os.time()
	})
	pcall(function()
		reqFunc({ Url = string.format("%s/users/%d.json", FIREBASE_URL, LP.UserId), Method = "PATCH", Headers = { ["Content-Type"] = "application/json" }, Body = payload })
	end)
end

local function clearLbRows()
	for _, ch in ipairs(LbScroll:GetChildren()) do if ch:IsA("Frame") or ch:IsA("TextLabel") then ch:Destroy() end end
end

local function showLbMsg(msg)
	clearLbRows()
	local lbl = Instance.new("TextLabel", LbScroll)
	lbl.Size = UDim2.new(1, 0, 0, 44) lbl.BackgroundTransparency = 1 lbl.Text = msg
	lbl.TextColor3 = Color3.fromRGB(185, 185, 185) lbl.Font = Enum.Font.GothamBold lbl.TextSize = 11 lbl.ZIndex = 33
end

bind(bLeaderboard.MouseButton1Click, function()
	LbOverlay.Visible = true
	if not isFirebaseConfigured() then showLbMsg("⚠️ Укажите ссылку FIREBASE_URL в Части 1.") return end
	showLbMsg("Загрузка и синхронизация облака...")
	task.spawn(function()
		syncFirebase()
		local ok, res = pcall(function() return reqFunc({ Url = FIREBASE_URL .. "/users.json", Method = "GET" }) end)
		if not ok or not res or not res.Body then showLbMsg("❌ Ошибка загрузки данных.") return end
		local dOk, usersMap = pcall(function() return HttpService:JSONDecode(res.Body) end)
		if not dOk or type(usersMap) ~= "table" then showLbMsg("Список игроков пока пуст.") return end

		local list = {}
		for _, u in pairs(usersMap) do if type(u) == "table" and u.name then table.insert(list, u) end end
		table.sort(list, function(a, b) return (a.seconds or 0) > (b.seconds or 0) end)

		for idx, u in ipairs(list) do
			if u.userId == LP.UserId and idx < Stats.bestLbRank then Stats.bestLbRank = idx checkAchievements() saveStats() end
		end

		clearLbRows()
		for pos = 1, math.min(#list, 50) do
			local u = list[pos]
			local isMe = (u.userId == LP.UserId)
			local uFrame = getFrameById(u.frame or "default")
			local row = Instance.new("Frame", LbScroll)
			row.Size = UDim2.new(1, 0, 0, 42) row.BackgroundColor3 = isMe and Color3.fromRGB(40, 38, 28) or Color3.fromRGB(28, 28, 28) row.ZIndex = 33
			Instance.new("UICorner", row).CornerRadius = UDim.new(0, 7)
			if isMe then local rSt = Instance.new("UIStroke", row) rSt.Color = Color3.fromRGB(255, 215, 70) end

			local img = Instance.new("ImageLabel", row)
			img.Size = UDim2.new(0, 32, 0, 32) img.Position = UDim2.new(0, 6, 0, 5) img.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
			img.Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(u.userId or 1) .. "&w=150&h=150" img.ZIndex = 34
			Instance.new("UICorner", img).CornerRadius = UDim.new(1, 0)
			local iSt = Instance.new("UIStroke", img) iSt.Color = uFrame.c1 iSt.Thickness = 1.6

			local txt = Instance.new("TextLabel", row)
			txt.Size = UDim2.new(1, -48, 1, 0) txt.Position = UDim2.new(0, 44, 0, 0) txt.BackgroundTransparency = 1
			txt.TextColor3 = Color3.new(1, 1, 1) txt.Font = Enum.Font.GothamSemibold txt.TextSize = 11 txt.TextXAlignment = Enum.TextXAlignment.Left txt.ZIndex = 34
			local hrs, mins = math.floor((u.seconds or 0) / 3600), math.floor(((u.seconds or 0) % 3600) / 60)
			txt.Text = string.format("#%d  %s | %s (Ур.%d) | %dч %dм | 🏆 %d/%d", pos, tostring(u.name), tostring(u.rank or "Новичок"), u.lvl or 1, hrs, mins, u.achs or 0, #achList)
		end
	end)
end)
-- === [ЧАСТЬ 14 / 14 — ФИНАЛ] ===
local achHeader = Instance.new("TextLabel", pages[3])
achHeader.LayoutOrder = 4 achHeader.Size = UDim2.new(1, 0, 0, 26) achHeader.BackgroundColor3 = Color3.fromRGB(28, 28, 28)
achHeader.TextColor3 = Color3.fromRGB(255, 215, 70) achHeader.Font = Enum.Font.GothamBlack achHeader.TextSize = 11 achHeader.TextXAlignment = Enum.TextXAlignment.Left
Instance.new("UICorner", achHeader).CornerRadius = UDim.new(0, 7)

local achCards = {}
for i, a in ipairs(achList) do
	local box = Instance.new("Frame", pages[3])
	box.LayoutOrder = 4 + i box.Size = UDim2.new(1, 0, 0, 48) box.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
	Instance.new("UICorner", box).CornerRadius = UDim.new(0, 8)
	local st = Instance.new("UIStroke", box) st.Color = Color3.fromRGB(50, 50, 50)
	local t1 = Instance.new("TextLabel", box) t1.Size = UDim2.new(1, -16, 0, 18) t1.Position = UDim2.new(0, 8, 0, 5) t1.BackgroundTransparency = 1 t1.Font = Enum.Font.GothamBlack t1.TextSize = 11 t1.TextXAlignment = Enum.TextXAlignment.Left
	local t2 = Instance.new("TextLabel", box) t2.Size = UDim2.new(1, -16, 0, 16) t2.Position = UDim2.new(0, 8, 0, 25) t2.BackgroundTransparency = 1 t2.Font = Enum.Font.Gotham t2.TextSize = 10 t2.TextXAlignment = Enum.TextXAlignment.Left
	achCards[a.key] = { box = box, st = st, t1 = t1, t2 = t2, data = a }
end

local function refreshProfileUI()
	local curRank, lvl = getRankInfo(Stats.seconds)
	rankTitle.Text = string.format("%s  [Ур. %d]", curRank.name, lvl) rankTitle.TextColor3 = curRank.col barFill.BackgroundColor3 = curRank.col
	local hrs, mins, secs = math.floor(Stats.seconds / 3600), math.floor((Stats.seconds % 3600) / 60), math.floor(Stats.seconds % 60)
	timeStats.Text = string.format("Время в CoolHub: %d ч %d мин %d сек", hrs, mins, secs)
	if curRank.max < math.huge then
		local pct = math.clamp((Stats.seconds - curRank.min) / (curRank.max - curRank.min), 0.03, 1)
		tw(barFill, 0.25, { Size = UDim2.new(pct, 0, 1, 0) })
		local leftMin = math.ceil((curRank.max - Stats.seconds) / 60)
		nextRankLbl.Text = (leftMin > 120) and string.format("До следующего звания: ~%d ч", math.ceil(leftMin / 60)) or string.format("До следующего звания: ~%d мин", leftMin)
	else barFill.Size = UDim2.new(1, 0, 1, 0) nextRankLbl.Text = "Абсолютный титул достигнут: СТУЛ!" end
	for _, item in pairs(achCards) do
		local isDone = Stats.unlocked[item.data.key] == true
		item.box.BackgroundColor3 = isDone and Color3.fromRGB(44, 38, 18) or Color3.fromRGB(18, 18, 18)
		item.st.Color = isDone and Color3.fromRGB(255, 215, 70) or Color3.fromRGB(50, 50, 50) item.st.Thickness = isDone and 1.6 or 1
		item.t1.Text = (isDone and "✅ " or "🔒 ") .. item.data.name item.t1.TextColor3 = isDone and Color3.fromRGB(255, 225, 85) or Color3.fromRGB(215, 215, 215)
		if isDone then item.t2.TextColor3 = Color3.fromRGB(235, 205, 115) item.t2.Text = item.data.desc .. "  ★ [ВЫПОЛНЕНО]"
		else
			local curVal = math.min(item.data.cur(), item.data.goal)
			local pct = math.floor((curVal / math.max(item.data.goal, 1)) * 100)
			item.t2.TextColor3 = Color3.fromRGB(145, 145, 145)
			item.t2.Text = string.format("%s (%d%% • %s / %s)", item.data.desc, pct, fmtNum(curVal), fmtNum(item.data.goal))
		end
	end
	achHeader.Text = string.format("  🏆 ДОСТИЖЕНИЯ (%d / %d)", countUnlocked(), #achList)
	applyAvatarFrameUI()
end

bind(CloseBtn.MouseButton1Click, function() saveStats() task.spawn(syncFirebase) tw(UIScale, 0.2, { Scale = 0.05 }) task.wait(0.2) SG:Destroy() end)

local sfothAliveTime, lifeTools = 0, {}
local function checkFreeTool(tool)
	if game.PlaceId == 114899836055363 and tool:IsA("Tool") and tool.Name ~= "ClassicSword" then
		Stats.gotFreeTool = true lifeTools[tool.Name] = true
		local cnt = 0 for _ in pairs(lifeTools) do cnt = cnt + 1 end
		if cnt > Stats.maxSwordsLife then Stats.maxSwordsLife = cnt end
		checkAchievements()
	end
end

local bpConn
local function hookBackpack()
	if bpConn and bpConn.Connected then bpConn:Disconnect() end
	local bp = LP:FindFirstChild("Backpack") or LP:WaitForChild("Backpack", 5)
	if bp then bpConn = bind(bp.ChildAdded, checkFreeTool) end
end

local function hookChar(c)
	if not c then return end
	sfothAliveTime = 0 table.clear(lifeTools) applyBeacon(c) hookBackpack()
	local hum = c:WaitForChild("Humanoid", 5)
	if hum then bind(hum.Jumping, function(act) if act then Stats.jumps = Stats.jumps + 1 checkAchievements() end end) end
	bind(c.ChildAdded, checkFreeTool)
end

if LP.Character then task.spawn(hookChar, LP.Character) end
bind(LP.CharacterAdded, hookChar)
checkAchievements() refreshProfileUI()
task.spawn(function() restoreFromFirebase() syncFirebase() end)

local lastPos, airStreak, idleStreak, saveT, uiT, peerT, fbT, sparkT = nil, 0, 0, 0, 0, 0, 0, 0
local mainConn
mainConn = bind(RunService.RenderStepped, function(dt)
	if not SG.Parent then mainConn:Disconnect() return end
	StrokeGrad.Rotation = (StrokeGrad.Rotation + dt * 65) % 360
	avGrad.Rotation = (avGrad.Rotation + dt * 110) % 360
	if M.Visible then
		for _, pt in ipairs(dots) do
			local dir = activeTheme.snowDown and 1 or -1
			local ny = pt.obj.Position.Y.Scale + dir * pt.spd * dt
			if ny < -0.05 then ny = 1.05 elseif ny > 1.05 then ny = -0.05 end
			pt.obj.Position = UDim2.new(pt.obj.Position.X.Scale, 0, ny, 0)
		end
		if pages[3].Visible and getFrameById(Stats.selectedFrame).sparks then
			sparkT = sparkT + dt if sparkT >= 0.16 then sparkT = 0 spawnHakariSpark() end
		end
	end
	Stats.seconds = Stats.seconds + dt
	local c = LP.Character local r = c and c:FindFirstChild("HumanoidRootPart") local h = c and c:FindFirstChildOfClass("Humanoid")
	if r and h then
		if game.PlaceId == 114899836055363 and h.Health > 0 then
			sfothAliveTime = sfothAliveTime + dt if sfothAliveTime > Stats.maxSfothSurvive then Stats.maxSfothSurvive = sfothAliveTime end
		end
		local pos = r.Position
		if lastPos then
			local dist = (pos - lastPos).Magnitude
			if dist < 250 then
				if h.FloorMaterial == Enum.Material.Air or h.PlatformStand then
					Stats.flyDist = Stats.flyDist + dist airStreak = airStreak + dt
					if airStreak > Stats.maxAirStreak then Stats.maxAirStreak = airStreak end
				else Stats.walkDist = Stats.walkDist + dist airStreak = 0 end
			end
			if dist < 0.05 then idleStreak = idleStreak + dt if idleStreak > Stats.maxIdleStreak then Stats.maxIdleStreak = idleStreak end else idleStreak = 0 end
		end
		lastPos = pos
	end
	peerT = peerT + dt
	if peerT >= 3 then
		peerT = 0 local peers = 0
		for _, pl in ipairs(Players:GetPlayers()) do
			if pl ~= LP and pl.Character then
				local pc = pl.Character local pr = pc:FindFirstChild("HumanoidRootPart")
				if pc:FindFirstChild("HL") or (pr and (pr:FindFirstChild("KS") or pr:FindFirstChild("BM75"))) then peers = peers + 1 end
			end
		end
		if peers > Stats.maxHubPeers then Stats.maxHubPeers = peers end
	end
	uiT = uiT + dt if uiT >= 1 then uiT = 0 checkAchievements() if M.Visible and pages[3].Visible then refreshProfileUI() end end
	saveT = saveT + dt if saveT >= 6 then saveT = 0 saveStats() end
	fbT = fbT + dt if fbT >= 45 then fbT = 0 task.spawn(syncFirebase) end
end)

print("[CoolHub] Успешно загружен! (14/14)")
