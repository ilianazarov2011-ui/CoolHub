local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local MarketplaceService = game:GetService("MarketplaceService")
local UserInputService = game:GetService("UserInputService")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local VirtualUser = game:GetService("VirtualUser")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VirtualInputManager = game:GetService("VirtualInputManager")
local Debris = game:GetService("Debris")

local LP = Players.LocalPlayer
local BASE = "https://githubusercontent.com"
local FIREBASE_URL = "https://firebaseio.com"

local conns, charConns = {}, {}
local function bind(sig, fn, list)
	local c = sig:Connect(fn)
	table.insert(list or conns, c)
	return c
end

local function clearConns(list)
	for _, c in ipairs(list) do
		if c.Connected then pcall(function() c:Disconnect() end) end
	end
	table.clear(list)
end

local guiParent = (type(gethui) == "function" and gethui()) or CoreGui
if not pcall(function() return guiParent.Name end) then guiParent = LP:WaitForChild("PlayerGui") end
if guiParent:FindFirstChild("CoolHub_Loader") then guiParent.CoolHub_Loader:Destroy() end

local function mk(cls, props, parent, rad, strokeCol, strokeThick)
	local o = Instance.new(cls)
	for k, v in pairs(props or {}) do o[k] = v end
	if rad then Instance.new("UICorner", o).CornerRadius = UDim.new(0, rad) end
	if strokeCol then
		local st = Instance.new("UIStroke", o)
		st.Color = strokeCol
		st.Thickness = strokeThick or 1
	end
	if parent then o.Parent = parent end
	return o
end

local function tw(obj, t, props, style)
	local a = TweenService:Create(obj, TweenInfo.new(t, style or Enum.EasingStyle.Quint, Enum.EasingDirection.Out), props)
	a:Play()
	return a
end

local function fmtNum(n)
	n = math.floor(n or 0)
	if n >= 1e12 then return string.format("%.2fT", n / 1e12) end
	if n >= 1e9 then return string.format("%.2fB", n / 1e9) end
	if n >= 1e6 then return string.format("%.2fM", n / 1e6) end
	if n >= 1e3 then return string.format("%.1fK", n / 1e3) end
	return tostring(n)
end

local SG = mk("ScreenGui", { Name = "CoolHub_Loader", ResetOnSpawn = false, IgnoreGuiInset = true }, guiParent)
bind(SG.Destroying, function() clearConns(charConns); clearConns(conns) end)

local Themes = {
	default = { label = "🖤 Стандарт", title = "COOLHUB // ULTIMATE LAUNCHER", bg = Color3.fromRGB(11,11,11), header = Color3.fromRGB(20,20,20), side = Color3.fromRGB(16,16,16), accent = Color3.fromRGB(245,245,245), accentText = Color3.fromRGB(10,10,10), stroke1 = Color3.fromRGB(255,255,255), stroke2 = Color3.fromRGB(55,55,55), particle = Color3.fromRGB(220,220,220), dir = -1 },
	halloween = { label = "🎃 Хэллоуин", title = "🎃 COOLHUB // SPOOKY EDITION", bg = Color3.fromRGB(16,11,20), header = Color3.fromRGB(28,17,34), side = Color3.fromRGB(22,14,28), accent = Color3.fromRGB(255,125,25), accentText = Color3.fromRGB(15,10,5), stroke1 = Color3.fromRGB(255,130,30), stroke2 = Color3.fromRGB(145,45,220), particle = Color3.fromRGB(255,145,40), dir = -1 },
	christmas = { label = "🎄 Рождество", title = "🎄 COOLHUB // WINTER EDITION", bg = Color3.fromRGB(10,16,26), header = Color3.fromRGB(16,26,42), side = Color3.fromRGB(13,21,35), accent = Color3.fromRGB(135,220,255), accentText = Color3.fromRGB(10,18,28), stroke1 = Color3.fromRGB(170,235,255), stroke2 = Color3.fromRGB(255,75,95), particle = Color3.fromRGB(235,248,255), dir = 1 },
	valentine = { label = "💖 Валентин", title = "💖 COOLHUB // LOVE EDITION", bg = Color3.fromRGB(22,10,18), header = Color3.fromRGB(36,15,28), side = Color3.fromRGB(28,12,22), accent = Color3.fromRGB(255,115,175), accentText = Color3.fromRGB(25,8,16), stroke1 = Color3.fromRGB(255,135,190), stroke2 = Color3.fromRGB(220,45,105), particle = Color3.fromRGB(255,165,205), dir = -1 }
}

local function detectSeasonTheme()
	local m, d = tonumber(os.date("%m")) or 1, tonumber(os.date("%d")) or 1
	if (m == 10 and d >= 20) or (m == 11 and d <= 5) then return "halloween" end
	if m == 12 or m == 1 then return "christmas" end
	if m == 2 and d >= 10 and d <= 18 then return "valentine" end
	return "default"
end

local themeKeys, themeModeIdx = { "auto", "default", "halloween", "christmas", "valentine" }, 1
local activeTheme = Themes[detectSeasonTheme()]
local Toast = mk("Frame", { Size = UDim2.new(0,310,0,58), Position = UDim2.new(0.5,0,0,-90), AnchorPoint = Vector2.new(0.5,0), BackgroundColor3 = Color3.fromRGB(16,16,16), Visible = false, ZIndex = 100 }, SG, 12, Color3.fromRGB(255,215,70), 1.6)
mk("TextLabel", { Size = UDim2.new(1,-20,0,20), Position = UDim2.new(0,10,0,6), BackgroundTransparency = 1, Text = "🏆 ДОСТИЖЕНИЕ ОТКРЫТО!", TextColor3 = Color3.fromRGB(255,215,70), Font = Enum.Font.GothamBlack, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 101 }, Toast)
local tBody = mk("TextLabel", { Size = UDim2.new(1,-20,0,26), Position = UDim2.new(0,10,0,26), BackgroundTransparency = 1, TextColor3 = Color3.new(1,1,1), Font = Enum.Font.GothamBold, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 101 }, Toast)

local toastQueue, showingToast = {}, false
local function showAchievementToast(title)
	table.insert(toastQueue, title)
	if showingToast then return end
	showingToast = true
	task.spawn(function()
		while #toastQueue > 0 and SG.Parent do
			tBody.Text = table.remove(toastQueue, 1)
			Toast.Position, Toast.Visible = UDim2.new(0.5, 0, 0, -90), true
			pcall(function() local s = mk("Sound", { SoundId = "rbxassetid://4590662766", Volume = 0.6 }, SG); s:Play(); Debris:AddItem(s, 2) end)
			tw(Toast, 0.35, { Position = UDim2.new(0.5, 0, 0, 16) }, Enum.EasingStyle.Back)
			task.wait(3.0)
			tw(Toast, 0.28, { Position = UDim2.new(0.5, 0, 0, -90) })
			task.wait(0.32)
			Toast.Visible = false
		end
		showingToast = false
	end)
end

local MiniBtn = mk("TextButton", { Size = UDim2.new(0,46,0,46), Position = UDim2.new(0,14,0.5,-23), Text = "CH", Font = Enum.Font.GothamBlack, TextSize = 15, BackgroundColor3 = activeTheme.bg, TextColor3 = Color3.new(1,1,1), Visible = false }, SG, 99, activeTheme.accent, 1.6)
local miniStroke = MiniBtn:FindFirstChildOfClass("UIStroke")

local M = mk("Frame", { Size = UDim2.new(0,565,0,385), Position = UDim2.new(0.5,0,0.5,0), AnchorPoint = Vector2.new(0.5,0.5), BackgroundColor3 = activeTheme.bg, ClipsDescendants = true }, SG, 14, Color3.new(1,1,1), 1.8)
local S = M:FindFirstChildOfClass("UIStroke")
local StrokeGrad = mk("UIGradient", { Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, activeTheme.stroke1), ColorSequenceKeypoint.new(0.5, activeTheme.stroke2), ColorSequenceKeypoint.new(1, activeTheme.stroke1) }) }, S)

local baseScale = 1
local cam = workspace.CurrentCamera
if cam and cam.ViewportSize.X < 620 then baseScale = math.clamp(cam.ViewportSize.X / 620, 0.72, 1) end
local UIScale = mk("UIScale", { Scale = baseScale * 0.82 }, M)
tw(UIScale, 0.45, { Scale = baseScale }, Enum.EasingStyle.Back)

local BgParticles = mk("Frame", { Size = UDim2.new(1,0,1,0), BackgroundTransparency = 1, ZIndex = 0 }, M)
local dots = {}
for i = 1, 16 do
	local sz = math.random(2, 4)
	local d = mk("Frame", { Size = UDim2.new(0,sz,0,sz), Position = UDim2.new(math.random(),0,math.random(),0), BackgroundColor3 = activeTheme.particle, BackgroundTransparency = math.random(55,85)/100, BorderSizePixel = 0 }, BgParticles, 99)
	table.insert(dots, { obj = d, spd = math.random(8, 22) / 100 })
end

local H = mk("Frame", { Size = UDim2.new(1,0,0,46), BackgroundColor3 = activeTheme.header, BorderSizePixel = 0 }, M, 14)
local GarlandBar = mk("Frame", { Size = UDim2.new(1,-24,0,6), Position = UDim2.new(0,12,1,-4), BackgroundTransparency = 1, ZIndex = 3 }, H)
local bulbs = {}
local bulbCols = { Color3.fromRGB(255,65,85), Color3.fromRGB(70,235,130), Color3.fromRGB(95,195,255), Color3.fromRGB(255,215,65) }
for i = 1, 16 do
	local b = mk("Frame", { Size = UDim2.new(0,5,0,5), Position = UDim2.new((i - 0.5) / 16, -2, 0, 0), BackgroundColor3 = bulbCols[(i % #bulbCols) + 1], BorderSizePixel = 0, ZIndex = 4 }, GarlandBar, 99)
	table.insert(bulbs, b)
end

local function makeDraggable(handle, target)
	local dragging, dragInput, dragStart, startPos
	bind(handle.InputBegan, function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			dragging, dragStart, startPos = true, inp.Position, target.Position
			local ec; ec = inp.Changed:Connect(function() if inp.UserInputState == Enum.UserInputState.End then dragging = false ec:Disconnect() end end)
		end
	end)
	bind(handle.InputChanged, function(inp) if inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch then dragInput = inp end end)
	bind(UserInputService.InputChanged, function(inp)
		if inp == dragInput and dragging then
			local d = inp.Position - dragStart
			target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end)
end
makeDraggable(H, M) makeDraggable(MiniBtn, MiniBtn)

local T = mk("TextLabel", { Size = UDim2.new(1,-105,1,0), Position = UDim2.new(0,16,0,0), Text = activeTheme.title, TextColor3 = Color3.new(1,1,1), BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left, Font = Enum.Font.GothamBlack, TextSize = 15 }, H)
local MinBtn = mk("TextButton", { Size = UDim2.new(0,32,0,32), Position = UDim2.new(1,-78,0,7), Text = "—", Font = Enum.Font.GothamBold, TextSize = 14, BackgroundColor3 = Color3.fromRGB(35,35,35), TextColor3 = Color3.fromRGB(245,245,245) }, H, 8)
local CloseBtn = mk("TextButton", { Size = UDim2.new(0,32,0,32), Position = UDim2.new(1,-40,0,7), Text = "X", Font = Enum.Font.GothamBold, TextSize = 14, BackgroundColor3 = activeTheme.accent, TextColor3 = activeTheme.accentText }, H, 8)
local function collapseToMini()
	tw(UIScale, 0.22, { Scale = 0.05 })
	task.wait(0.22)
	M.Visible, MiniBtn.Visible = false, true
end
bind(MinBtn.MouseButton1Click, collapseToMini)
bind(MiniBtn.MouseButton1Click, function()
	MiniBtn.Visible, M.Visible = false, true
	tw(UIScale, 0.28, { Scale = baseScale }, Enum.EasingStyle.Back)
end)

local Sidebar = mk("Frame", { Size = UDim2.new(0,136,1,-58), Position = UDim2.new(0,10,0,52), BackgroundColor3 = activeTheme.side }, M, 10, Color3.fromRGB(45,45,45))
mk("UIListLayout", { Padding = UDim.new(0,6), HorizontalAlignment = Enum.HorizontalAlignment.Center }, Sidebar)
mk("UIPadding", { PaddingTop = UDim.new(0,8) }, Sidebar)

local Content = mk("Frame", { Size = UDim2.new(1,-162,1,-58), Position = UDim2.new(0,152,0,52), BackgroundTransparency = 1 }, M)
local pages, navBtns, primaryButtons, currentTab = {}, {}, {}, 1

local function switchTab(idx)
	currentTab = idx
	for i, pg in ipairs(pages) do pg.Visible = (i == idx) end
	for i, b in ipairs(navBtns) do
		local act = (i == idx)
		tw(b, 0.18, { BackgroundColor3 = act and activeTheme.accent or Color3.fromRGB(26,26,26) })
		b.TextColor3 = act and activeTheme.accentText or Color3.fromRGB(205,205,205)
	end
end

for i, name in ipairs({ "🎮 Все скрипты", "🛠️ Утилиты", "👤 Профиль" }) do
	local b = mk("TextButton", { Size = UDim2.new(1,-14,0,34), Text = name, Font = Enum.Font.GothamBold, TextSize = 11, BackgroundColor3 = (i==1) and activeTheme.accent or Color3.fromRGB(26,26,26), TextColor3 = (i==1) and activeTheme.accentText or Color3.fromRGB(205,205,205) }, Sidebar, 8)
	table.insert(navBtns, b)
	local pg = mk("ScrollingFrame", { Size = UDim2.new(1,0,1,0), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = activeTheme.accent, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(0,0,0,0), Visible = (i==1) }, Content)
	table.insert(pages, pg)
	bind(b.MouseButton1Click, function() switchTab(i) end)
end

local function applyTheme(key)
	local realKey = (key == "auto") and detectSeasonTheme() or key
	activeTheme = Themes[realKey] or Themes.default
	M.BackgroundColor3, MiniBtn.BackgroundColor3, miniStroke.Color = activeTheme.bg, activeTheme.bg, activeTheme.accent
	H.BackgroundColor3, Sidebar.BackgroundColor3, T.Text = activeTheme.header, activeTheme.side, activeTheme.title
	CloseBtn.BackgroundColor3, CloseBtn.TextColor3 = activeTheme.accent, activeTheme.accentText
	GarlandBar.Visible = (realKey == "christmas" or realKey == "halloween")
	StrokeGrad.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, activeTheme.stroke1), ColorSequenceKeypoint.new(0.5, activeTheme.stroke2), ColorSequenceKeypoint.new(1, activeTheme.stroke1) })
	for _, pt in ipairs(dots) do pt.obj.BackgroundColor3 = activeTheme.particle end
	for _, pg in ipairs(pages) do pg.ScrollBarImageColor3 = activeTheme.accent end
	for _, btn in ipairs(primaryButtons) do if btn and btn.Parent then btn.BackgroundColor3, btn.TextColor3 = activeTheme.accent, activeTheme.accentText end end
	switchTab(currentTab)
end

local saveFile = "CoolHub_SaveV2.json"
local Stats = {
	seconds = 0, runsTotal = 0, runsSfoth = 0, runsAftermath = 0, runsResidence = 0,
	walkDist = 0, flyDist = 0, maxAirStreak = 0, maxIdleStreak = 0, maxHubPeers = 0,
	genRepairs = 0, maxSwordsLife = 0, maxSfothSurvive = 0, maxKillStreak = 0, hitboxMulti5 = 0,
	bestLbRank = 9999, gotFreeTool = false, nightOwl = false, friday13 = false,
	dualScript = false, allThree = false, holidayGuest = false, usedGojo = false, usedBigJoin = false,
	utilClicks = 0, dumpsMade = 0, themeChanges = 0,
	selectedFrame = "default", antiAfk = true, beacon = false, themeIdx = 1, unlocked = {}
}

pcall(function()
	if isfile and isfile(saveFile) then
		local dec = HttpService:JSONDecode(readfile(saveFile))
		if type(dec) == "table" then
			for k, v in pairs(dec) do if Stats[k] ~= nil then Stats[k] = v end end
		end
	end
end)

themeModeIdx = math.clamp(Stats.themeIdx or 1, 1, #themeKeys)
applyTheme(themeKeys[themeModeIdx])

local function saveStats()
	pcall(function() if writefile then writefile(saveFile, HttpService:JSONEncode(Stats)) end end)
end
local achList = {
	-- Запуски и утилиты (16)
	{ key = "run1", name = "🚀 Первый контакт", desc = "Запустить любой скрипт 1 раз", goal = 1, stat = "runsTotal" },
	{ key = "run5", name = "⚡ Двойной удар", desc = "Запустить скрипты 5 раз", goal = 5, stat = "runsTotal" },
	{ key = "run25", name = "🔥 Постоянный клиент", desc = "Запустить скрипты 25 раз", goal = 25, stat = "runsTotal" },
	{ key = "run50", name = "💎 Фанат хаба", desc = "Запустить скрипты 50 раз", goal = 50, stat = "runsTotal" },
	{ key = "run100", name = "💯 Сотня", desc = "Запустить скрипты 100 раз", goal = 100, stat = "runsTotal" },
	{ key = "run250", name = "⚙️ Ветеран запуска", desc = "Запустить скрипты 250 раз", goal = 250, stat = "runsTotal" },
	{ key = "run500", name = "🤖 Машина запуска", desc = "Запустить скрипты 500 раз", goal = 500, stat = "runsTotal" },
	{ key = "ludoman", name = "🎰 Лудоман", desc = "Запустить скрипты 777 раз", goal = 777, stat = "runsTotal" },
	{ key = "run1000", name = "👑 Тысячник", desc = "Запустить скрипты 1 000 раз", goal = 1000, stat = "runsTotal" },
	{ key = "dual", name = "🎭 Двуликий", desc = "Запустить 2 разных скрипта за одну сессию", goal = 1, stat = "dualScript" },
	{ key = "all3", name = "🌌 Всеядный", desc = "Запустить все 3 скрипта за одну сессию", goal = 1, stat = "allThree" },
	{ key = "util5", name = "🛠️ Исследователь утилит", desc = "Использовать утилиты хаба 5 раз", goal = 5, stat = "utilClicks" },
	{ key = "util25", name = "🧰 Мастер инструментов", desc = "Использовать утилиты хаба 25 раз", goal = 25, stat = "utilClicks" },
	{ key = "dump1", name = "🗺️ Картограф", desc = "Сделать 1 умный дамп карты", goal = 1, stat = "dumpsMade" },
	{ key = "dump10", name = "📚 Архивариус", desc = "Сделать 10 умных дампов карт", goal = 10, stat = "dumpsMade" },
	{ key = "theme5", name = "🎨 Смена стиля", desc = "Переключить тему оформления 5 раз", goal = 5, stat = "themeChanges" },

	-- Время в хабе (14)
	{ key = "t1m", name = "⏱️ Первая минута", desc = "Провести 1 минуту в CoolHub", goal = 60, stat = "seconds" },
	{ key = "t15m", name = "🌱 Разминка", desc = "Провести 15 минут в CoolHub", goal = 900, stat = "seconds" },
	{ key = "t1h", name = "⏰ Часовой", desc = "Провести 1 час в CoolHub", goal = 3600, stat = "seconds" },
	{ key = "t3h", name = "☕ Посиделки", desc = "Провести 3 часа в CoolHub", goal = 10800, stat = "seconds" },
	{ key = "t12h", name = "🌗 Полусутки", desc = "Провести 12 часов в CoolHub", goal = 43200, stat = "seconds" },
	{ key = "t24h", name = "🌞 Сутки в сети", desc = "Провести 24 часа в CoolHub", goal = 86400, stat = "seconds" },
	{ key = "t50h", name = "🏅 Марафонец", desc = "Провести 50 часов в CoolHub", goal = 180000, stat = "seconds" },
	{ key = "chairs100", name = "🪑 Стулья стульями", desc = "Накопить 100 часов в хабе", goal = 360000, stat = "seconds" },
	{ key = "t250h", name = "💠 Четверть тысячи", desc = "Накопить 250 часов в хабе", goal = 900000, stat = "seconds" },
	{ key = "t500h", name = "🔮 Полутысячник", desc = "Накопить 500 часов в хабе", goal = 1800000, stat = "seconds" },
	{ key = "t1000h", name = "⏳ Тысяча часов", desc = "Накопить 1 000 часов в хабе", goal = 3600000, stat = "seconds" },
	{ key = "t10000h", name = "🌌 Вне времени", desc = "Накопить 10 000 часов в хабе", goal = 36000000, stat = "seconds" },
	{ key = "t50000h", name = "🔱 Повелитель стульев", desc = "Накопить 50 000 часов в хабе", goal = 180000000, stat = "seconds" },
	{ key = "chair", name = "👑 Абсолютный Стул", desc = "Накопить 99 999 часов в хабе", goal = 99999 * 3600, stat = "seconds" },

	-- Ходьба, полёты и АФК без прыжков (18)
	{ key = "w1k", name = "👟 Первые шаги", desc = "Пройти 1 000 студов", goal = 1000, stat = "walkDist" },
	{ key = "w10k", name = "🚶 Прогулка", desc = "Пройти 10 000 студов", goal = 10000, stat = "walkDist" },
	{ key = "walk50k", name = "🏃 Маленькая пробежка", desc = "Пройти 50 000 студов", goal = 50000, stat = "walkDist" },
	{ key = "w250k", name = "🎽 Марафон", desc = "Пройти 250 000 студов", goal = 250000, stat = "walkDist" },
	{ key = "cantstop", name = "⚡ Я не могу остановиться", desc = "Пройти 1 000 000 студов", goal = 1000000, stat = "walkDist" },
	{ key = "w5m", name = "🌍 Кругосветка", desc = "Пройти 5 000 000 студов", goal = 5000000, stat = "walkDist" },
	{ key = "w25m", name = "🧭 Вечный странник", desc = "Пройти 25 000 000 студов", goal = 25000000, stat = "walkDist" },
	{ key = "air1m", name = "🎈 Отрыв от земли", desc = "Провести 1 минуту в воздухе", goal = 60, stat = "maxAirStreak" },
	{ key = "air15m", name = "🦅 Парящий", desc = "Провести 15 минут подряд в воздухе", goal = 900, stat = "maxAirStreak" },
	{ key = "air1h", name = "✈️ Пилот", desc = "Провести 1 час подряд в воздухе", goal = 3600, stat = "maxAirStreak" },
	{ key = "sky10h", name = "🕊️ Повелитель небес", desc = "Провести 10 часов подряд в воздухе", goal = 36000, stat = "maxAirStreak" },
	{ key = "air100h", name = "🚀 Стратосфера", desc = "Провести 100 часов подряд в воздухе", goal = 360000, stat = "maxAirStreak" },
	{ key = "fly1t", name = "🌠 Любитель полётов", desc = "Пролететь суммарно 1 триллион студов", goal = 1000000000000, stat = "flyDist" },
	{ key = "fly10t", name = "🌌 Покоритель бездны", desc = "Пролететь суммарно 10 триллионов студов", goal = 10000000000000, stat = "flyDist" },
	{ key = "idle5m", name = "☕ Перекур", desc = "Простоять неподвижно 5 минут", goal = 300, stat = "maxIdleStreak" },
	{ key = "idle15m", name = "🤔 Задумчивый", desc = "Простоять неподвижно 15 минут", goal = 900, stat = "maxIdleStreak" },
	{ key = "idle30", name = "🗿 Каменная статуя", desc = "Простоять неподвижно 30 минут подряд", goal = 1800, stat = "maxIdleStreak" },
	{ key = "monument", name = "🏛️ Монумент", desc = "Простоять неподвижно 2 часа подряд", goal = 7200, stat = "maxIdleStreak" },
	-- Dark SFOTH (18)
	{ key = "sf1", name = "⚔️ Новичок арены", desc = "Запустить Dark SFOTH 1 раз", goal = 1, stat = "runsSfoth" },
	{ key = "sf10", name = "🛡️ Гроза арены", desc = "Запустить Dark SFOTH 10 раз", goal = 10, stat = "runsSfoth" },
	{ key = "nahwin", name = "🤞 Nah, I'd win", desc = "Запустить Dark SFOTH 25 раз", goal = 25, stat = "runsSfoth" },
	{ key = "sf50", name = "🔥 Ветеран SFOTH", desc = "Запустить Dark SFOTH 50 раз", goal = 50, stat = "runsSfoth" },
	{ key = "sf100", name = "🏆 Легенда арены", desc = "Запустить Dark SFOTH 100 раз", goal = 100, stat = "runsSfoth" },
	{ key = "free", name = "🎁 ЭТО БЕСПЛАТНО?!?!?", desc = "Подобрать любой бесплатный тул в Dark SFOTH", goal = 1, stat = "gotFreeTool" },
	{ key = "swords5", name = "🗡️ Коллекционер клинков", desc = "Собрать 5 разных мечей за одну жизнь в SFOTH", goal = 5, stat = "maxSwordsLife" },
	{ key = "swords8", name = "⚔️ Оружейный барон", desc = "Собрать 8 разных мечей за одну жизнь в SFOTH", goal = 8, stat = "maxSwordsLife" },
	{ key = "ks3", name = "🩸 Первая кровь", desc = "Сделать серию из 3 убийств в Dark SFOTH", goal = 3, stat = "maxKillStreak" },
	{ key = "ks5", name = "🔥 Неудержимый", desc = "Сделать серию из 5 убийств в Dark SFOTH", goal = 5, stat = "maxKillStreak" },
	{ key = "ks10", name = "⚡ Берсерк", desc = "Сделать серию из 10 убийств в Dark SFOTH", goal = 10, stat = "maxKillStreak" },
	{ key = "ks20", name = "💀 Бог войны", desc = "Сделать серию из 20 убийств в Dark SFOTH", goal = 20, stat = "maxKillStreak" },
	{ key = "sf5m", name = "⏳ Выживший на краю", desc = "Прожить 5 минут без смертей в Dark SFOTH", goal = 300, stat = "maxSfothSurvive" },
	{ key = "spartan", name = "🛡️ Спартанец", desc = "Прожить 15 минут без смертей в Dark SFOTH", goal = 900, stat = "maxSfothSurvive" },
	{ key = "immortal", name = "🔱 Бессмертный гладиатор", desc = "Прожить 30 минут без смертей в Dark SFOTH", goal = 1800, stat = "maxSfothSurvive" },
	{ key = "hb5", name = "🌀 Мастер хитбокса", desc = "Поразить 5 противников за 3 секунды в SFOTH", goal = 1, stat = "hitboxMulti5" },
	{ key = "gojo", name = "👁️ Шесть Глаз", desc = "Активировать образ Годжо Сатору в Dark SFOTH", goal = 1, stat = "usedGojo" },
	{ key = "bigjoin", name = "👑 Наследие BigJoinRU", desc = "Активировать образ BigJoinRU в Dark SFOTH", goal = 1, stat = "usedBigJoin" },

	-- AFTERMATH (10)
	{ key = "af1", name = "☣️ Вход в зону", desc = "Запустить AFTERMATH 1 раз", goal = 1, stat = "runsAftermath" },
	{ key = "af10", name = "🛡️ Выживший в бункере", desc = "Запустить AFTERMATH 10 раз", goal = 10, stat = "runsAftermath" },
	{ key = "af25", name = "☢️ Сталкер пустоши", desc = "Запустить AFTERMATH 25 раз", goal = 25, stat = "runsAftermath" },
	{ key = "af50", name = "🎖️ Ветеран AFTERMATH", desc = "Запустить AFTERMATH 50 раз", goal = 50, stat = "runsAftermath" },
	{ key = "gen1", name = "💡 Искра жизни", desc = "Починить генератор 1 раз в AFTERMATH", goal = 1, stat = "genRepairs" },
	{ key = "gen10", name = "⚡ Генераторин", desc = "Починить генератор 10 раз в AFTERMATH", goal = 10, stat = "genRepairs" },
	{ key = "gen25", name = "🔧 Мастер-электрик", desc = "Починить генератор 25 раз в AFTERMATH", goal = 25, stat = "genRepairs" },
	{ key = "gen50", name = "🛠️ Инженер от бога", desc = "Починить генератор 50 раз в AFTERMATH", goal = 50, stat = "genRepairs" },
	{ key = "gen100", name = "🏭 Главный энергетик", desc = "Починить генератор 100 раз в AFTERMATH", goal = 100, stat = "genRepairs" },
	{ key = "gen250", name = "🔌 Повелитель тока", desc = "Починить генератор 250 раз в AFTERMATH", goal = 250, stat = "genRepairs" },

	-- Социальные, Лидерборд, Секретные и Платина (12)
	{ key = "peer1", name = "🤝 Ты мой враг или друг?", desc = "Быть на сервере с 1 пользователем CoolHub", goal = 1, stat = "maxHubPeers" },
	{ key = "peer5", name = "👥 Команда", desc = "Быть на сервере с 5 пользователями CoolHub", goal = 5, stat = "maxHubPeers" },
	{ key = "peer10", name = "🥳 Вечеринка", desc = "Быть на сервере с 10 пользователями CoolHub", goal = 10, stat = "maxHubPeers" },
	{ key = "peer15", name = "🎉 Мега-пати", desc = "Быть на сервере с 15 пользователями CoolHub", goal = 15, stat = "maxHubPeers" },
	{ key = "top10", name = "🔟 Десятка лучших", desc = "Войти в топ-10 глобального лидерборда", goal = 10, stat = "bestLbRank", inv = true },
	{ key = "top3", name = "🥉 Подиум", desc = "Войти в топ-3 глобального лидерборда", goal = 3, stat = "bestLbRank", inv = true },
	{ key = "top1", name = "🥇 Лидер списка", desc = "Занять 1-е место в глобальном лидерборде", goal = 1, stat = "bestLbRank", inv = true },
	{ key = "owl", name = "🦉 Ночной дозор", desc = "Запустить хаб ночью (с 03:00 до 05:00)", goal = 1, stat = "nightOwl" },
	{ key = "fri13", name = "🔪 Пятница 13-е", desc = "Запустить хаб в пятницу 13-го числа", goal = 1, stat = "friday13" },
	{ key = "holiday", name = "🎊 Праздничный гость", desc = "Запустить хаб во время сезонного праздника", goal = 1, stat = "holidayGuest" },
	{ key = "ach50", name = "💎 Полпути к вершине", desc = "Открыть 50 достижений CoolHub", goal = 50, stat = "achCount" },
	{ key = "plat", name = "👑 АБСОЛЮТНАЯ ПЛАТИНА", desc = "Открыть все остальные достижения хаба", goal = #achList - 1, stat = "achCount" }
}
achList[#achList].goal = #achList - 1

local hrNow, wdNow, mdNow = tonumber(os.date("%H")) or 12, tonumber(os.date("%w")) or 1, tonumber(os.date("%d")) or 1
if hrNow >= 3 and hrNow < 5 then Stats.nightOwl = true end
if wdNow == 5 and mdNow == 13 then Stats.friday13 = true end
if detectSeasonTheme() ~= "default" then Stats.holidayGuest = true end

local Ranks = {
	{ name = "🌱 Новичок", min = 0, max = 3600, col = Color3.fromRGB(165,165,165) },
	{ name = "⚡ Постоялец", min = 3600, max = 36000, col = Color3.fromRGB(95,215,255) },
	{ name = "🔥 Ветеран", min = 36000, max = 180000, col = Color3.fromRGB(255,145,60) },
	{ name = "💎 Мастер", min = 180000, max = 360000, col = Color3.fromRGB(190,95,255) },
	{ name = "🪑 СТУЛ", min = 360000, max = math.huge, col = Color3.fromRGB(255,215,65) }
}

local function getRankInfo(sec)
	local cur = Ranks[1]
	for _, r in ipairs(Ranks) do if sec >= r.min then cur = r end end
	return cur, math.floor(sec / 60) + 1
end

local function countUnlocked()
	local n = 0
	for _, a in ipairs(achList) do if Stats.unlocked[a.key] then n += 1 end end
	return n
end

local function getAchCur(a)
	if a.stat == "achCount" then return countUnlocked() end
	local v = Stats[a.stat]
	if type(v) == "boolean" then return v and 1 or 0 end
	return tonumber(v) or 0
end

local function checkAchievements()
	local changed = false
	for _, a in ipairs(achList) do
		if not Stats.unlocked[a.key] then
			local cur = getAchCur(a)
			local done = a.inv and (cur <= a.goal and cur > 0) or (cur >= a.goal)
			if done then
				Stats.unlocked[a.key] = true
				changed = true
				showAchievementToast(a.name)
			end
		end
	end
	if changed then saveStats() end
end

_G.CoolHub_AddStat = function(key, val)
	if type(Stats[key]) == "number" then Stats[key] += (val or 1)
	elseif type(Stats[key]) == "boolean" then Stats[key] = true end
	checkAchievements()
end
_G.CoolHub_SetMax = function(key, val)
	if type(Stats[key]) == "number" and (val or 0) > Stats[key] then Stats[key] = val; checkAchievements() end
end

local ProfileFrames = {
	{ id = "default", name = "⚪ Стандарт", tag = "", c1 = Color3.fromRGB(240,240,240), c2 = Color3.fromRGB(130,130,130), thick = 2, check = function() return true end },
	{ id = "rookie", name = "🌱 Росток (15 мин)", tag = "[🌱 РОСТОК]", c1 = Color3.fromRGB(95,235,140), c2 = Color3.fromRGB(35,145,80), thick = 2.2, check = function() return Stats.unlocked.t15m == true end },
	{ id = "regular", name = "⚡ Постоялец (1 час)", tag = "[⚡ ПОСТОЯЛЕЦ]", c1 = Color3.fromRGB(80,210,255), c2 = Color3.fromRGB(30,115,220), thick = 2.4, check = function() return Stats.unlocked.t1h == true end },
	{ id = "veteran", name = "🔥 Ветеран (10 часов)", tag = "[🔥 ВЕТЕРАН]", c1 = Color3.fromRGB(255,155,45), c2 = Color3.fromRGB(215,50,35), thick = 2.5, check = function() return Stats.unlocked.t12h == true end },
	{ id = "master", name = "💎 Мастер (50 часов)", tag = "[💎 МАСТЕР]", c1 = Color3.fromRGB(195,90,255), c2 = Color3.fromRGB(95,45,210), thick = 2.6, check = function() return Stats.unlocked.t50h == true end },
	{ id = "frost", name = "❄️ Ледяной Кристалл", tag = "[❄️ МОРОЗ]", c1 = Color3.fromRGB(185,245,255), c2 = Color3.fromRGB(65,165,255), thick = 2.5, sparks = true, check = function() return Stats.unlocked.holiday == true end },
	{ id = "love", name = "💖 Амур", tag = "[💖 LOVE]", c1 = Color3.fromRGB(255,120,185), c2 = Color3.fromRGB(220,35,95), thick = 2.5, sparks = true, check = function() return Stats.unlocked.holiday == true end },
	{ id = "berserk", name = "🔥 Берсерк (10 киллов)", tag = "[🔥 БЕРСЕРК]", c1 = Color3.fromRGB(255,75,45), c2 = Color3.fromRGB(130,15,15), thick = 2.6, sparks = true, check = function() return Stats.unlocked.ks10 == true end },
	{ id = "spartan", name = "🛡️ Спартанец (15 мин)", tag = "[🛡️ СПАРТА]", c1 = Color3.fromRGB(255,205,75), c2 = Color3.fromRGB(165,105,25), thick = 2.5, check = function() return Stats.unlocked.spartan == true end },
	{ id = "hitbox", name = "🌀 Мастер Хитбокса", tag = "[🌀 ХИТБОКС]", c1 = Color3.fromRGB(55,245,215), c2 = Color3.fromRGB(125,65,255), thick = 2.5, check = function() return Stats.unlocked.hb5 == true end },
	{ id = "gen", name = "⚡ Генераторин (10 рем.)", tag = "[⚡ ТОК]", c1 = Color3.fromRGB(255,235,65), c2 = Color3.fromRGB(45,165,255), thick = 2.5, check = function() return Stats.unlocked.gen10 == true end },
	{ id = "eng", name = "🏭 Главный Энергетик", tag = "[🏭 ЭНЕРГИЯ]", c1 = Color3.fromRGB(70,255,165), c2 = Color3.fromRGB(20,145,95), thick = 2.6, check = function() return Stats.unlocked.gen100 == true end },
	{ id = "gojo", name = "🤞 Nah, I'd win (Годжо)", tag = "[🤞 БЕСКОНЕЧНОСТЬ]", c1 = Color3.fromRGB(115,235,255), c2 = Color3.fromRGB(45,85,255), thick = 2.8, sparks = true, check = function() return Stats.unlocked.nahwin == true or Stats.unlocked.gojo == true end },
	{ id = "bigjoin", name = "👑 BigJoinRU (Легенда)", tag = "[👑 BIGJOINRU]", c1 = Color3.fromRGB(255,225,85), c2 = Color3.fromRGB(255,55,75), thick = 3.0, sparks = true, check = function() return Stats.unlocked.bigjoin == true or LP.Name == "BigJoinRU" end },
	{ id = "hakari", name = "🎰 Джекпот Хакари", tag = "[🎰 777 JACKPOT]", c1 = Color3.fromRGB(45,255,125), c2 = Color3.fromRGB(255,215,50), thick = 2.8, sparks = true, check = function() return Stats.unlocked.ludoman == true end },
	{ id = "top3", name = "🥉 Подиум Лидерборда", tag = "[🥉 ТОП-3]", c1 = Color3.fromRGB(255,195,90), c2 = Color3.fromRGB(195,115,45), thick = 2.7, check = function() return Stats.unlocked.top3 == true end },
	{ id = "top1", name = "🥇 Король Лидерборда", tag = "[🥇 ТОП-1]", c1 = Color3.fromRGB(255,235,85), c2 = Color3.fromRGB(255,155,20), thick = 3.0, sparks = true, check = function() return Stats.unlocked.top1 == true end },
	{ id = "chair", name = "👑 Абсолютный Стул", tag = "[👑 АБСОЛЮТНЫЙ СТУЛ]", c1 = Color3.fromRGB(255,230,75), c2 = Color3.fromRGB(255,120,25), thick = 3.0, sparks = true, check = function() return Stats.unlocked.chair == true end },
	{ id = "platinum", name = "💎 АБСОЛЮТНАЯ ПЛАТИНА", tag = "[💎 ПЛАТИНА]", c1 = Color3.fromRGB(220,250,255), c2 = Color3.fromRGB(255,210,115), thick = 3.0, sparks = true, check = function() return Stats.unlocked.plat == true end }
}

local function getFrameById(id)
	for _, fr in ipairs(ProfileFrames) do if fr.id == id then return fr end end
	return ProfileFrames[1]
end
local function makeGameWin(name, titleText, h)
	if guiParent:FindFirstChild(name) then guiParent[name]:Destroy() end
	local sg = mk("ScreenGui", { Name = name, ResetOnSpawn = false }, guiParent)
	local f = mk("Frame", { Size = UDim2.new(0, 275, 0, h), Position = UDim2.new(0.03, 0, 0.25, 0), BackgroundColor3 = Color3.fromRGB(13,13,13), Active = true, Draggable = true }, sg, 12, Color3.fromRGB(245,245,245), 1.5)
	mk("TextLabel", { Size = UDim2.new(1,-42,0,34), Position = UDim2.new(0,12,0,0), BackgroundTransparency = 1, Text = titleText, TextColor3 = Color3.new(1,1,1), Font = Enum.Font.GothamBlack, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left }, f)
	local cl = mk("TextButton", { Size = UDim2.new(0,26,0,26), Position = UDim2.new(1,-32,0,4), Text = "X", Font = Enum.Font.GothamBold, TextSize = 12, BackgroundColor3 = Color3.fromRGB(240,240,240), TextColor3 = Color3.fromRGB(12,12,12) }, f, 7)
	cl.MouseButton1Click:Connect(function() sg:Destroy() end)
	local box = mk("Frame", { Size = UDim2.new(1,-20,1,-42), Position = UDim2.new(0,10,0,36), BackgroundTransparency = 1 }, f)
	mk("UIListLayout", { Padding = UDim.new(0,6) }, box)
	return sg, box
end

local function addGameToggle(parent, text, cb)
	local on = false
	local b = mk("TextButton", { Size = UDim2.new(1,0,0,32), BackgroundColor3 = Color3.fromRGB(22,22,22), TextColor3 = Color3.fromRGB(225,225,225), Font = Enum.Font.GothamBold, TextSize = 11, Text = text .. ": ВЫКЛ" }, parent, 8, Color3.fromRGB(55,55,55))
	b.MouseButton1Click:Connect(function()
		on = not on
		b.BackgroundColor3 = on and Color3.fromRGB(245,245,245) or Color3.fromRGB(22,22,22)
		b.TextColor3 = on and Color3.fromRGB(12,12,12) or Color3.fromRGB(225,225,225)
		b.Text = text .. (on and ": ВКЛ" or ": ВЫКЛ")
		cb(on)
	end)
end

local function addGameBtn(parent, text, cb)
	local b = mk("TextButton", { Size = UDim2.new(1,0,0,30), BackgroundColor3 = Color3.fromRGB(28,28,28), TextColor3 = Color3.fromRGB(240,240,240), Font = Enum.Font.GothamSemibold, TextSize = 11, Text = text }, parent, 8, Color3.fromRGB(65,65,65))
	b.MouseButton1Click:Connect(cb)
end

local function runSfothScript()
	local sg, box = makeGameWin("CoolHub_SFOTH", "COOLHUB // DARK SFOTH", 230)
	local auraOn, reachDist, streak, hitTimes = false, 22, 0, {}
	addGameToggle(box, "360° Аура меча (Reach 22)", function(s) auraOn = s end)
	addGameBtn(box, "Образ: Годжо Сатору (Бесконечность)", function()
		Stats.usedGojo = true; checkAchievements(); saveStats()
		local c = LP.Character; local h = c and c:FindFirstChildOfClass("Humanoid")
		if h then h.WalkSpeed = 24 end
	end)
	addGameBtn(box, "Образ: BigJoinRU (Легенда)", function()
		Stats.usedBigJoin = true; checkAchievements(); saveStats()
		local c = LP.Character; local h = c and c:FindFirstChildOfClass("Humanoid")
		if h then h.WalkSpeed = 26 end
	end)
	local loop; loop = RunService.Heartbeat:Connect(function()
		if not sg.Parent then loop:Disconnect() return end
		local c = LP.Character; local r = c and c:FindFirstChild("HumanoidRootPart"); local h = c and c:FindFirstChildOfClass("Humanoid")
		if not r or not h or h.Health <= 0 then streak = 0 return end
		if not auraOn then return end
		local tool = c:FindFirstChildOfClass("Tool")
		local handle = tool and (tool:FindFirstChild("Handle") or tool:FindFirstChildWhichIsA("BasePart"))
		if not handle then return end
		for _, pl in ipairs(Players:GetPlayers()) do
			if pl ~= LP and pl.Character then
				local er = pl.Character:FindFirstChild("HumanoidRootPart"); local eh = pl.Character:FindFirstChildOfClass("Humanoid")
				if er and eh and eh.Health > 0 and (er.Position - r.Position).Magnitude <= reachDist then
					pcall(function() tool:Activate() end)
					if firetouchinterest then
						pcall(firetouchinterest, handle, er, 0)
						pcall(firetouchinterest, handle, er, 1)
					end
					local now = os.clock()
					table.insert(hitTimes, now)
					for i = #hitTimes, 1, -1 do if now - hitTimes[i] > 3 then table.remove(hitTimes, i) end end
					if #hitTimes >= 5 then Stats.hitboxMulti5 = 1; checkAchievements() end
					if eh.Health <= 0 then streak += 1; _G.CoolHub_SetMax("maxKillStreak", streak) end
				end
			end
		end
	end)
end

local function runAftermathScript()
	local sg, box = makeGameWin("CoolHub_Aftermath", "COOLHUB // AFTERMATH", 230)
	local espOn, autoGen, antiInf = false, false, false
	addGameToggle(box, "ESP Игроков и Генераторов", function(s) espOn = s end)
	addGameToggle(box, "Авто-починка генераторов", function(s) autoGen = s end)
	addGameToggle(box, "Анти-инфекция / Стабилизация", function(s) antiInf = s end)
	local tAcc, lastRep = 0, 0
	local loop; loop = RunService.Heartbeat:Connect(function(dt)
		if not sg.Parent then loop:Disconnect() return end
		if antiInf and LP.Character then
			for _, d in ipairs(LP.Character:GetDescendants()) do
				if (d:IsA("NumberValue") or d:IsA("IntValue")) and string.find(string.lower(d.Name), "infect", 1, true) and d.Value > 0 then d.Value = 0 end
			end
		end
		tAcc += dt; if tAcc < 0.8 then return end; tAcc = 0
		if espOn then
			for _, pl in ipairs(Players:GetPlayers()) do
				if pl ~= LP and pl.Character and not pl.Character:FindFirstChild("CH_AF_HL") then
					local hl = Instance.new("Highlight", pl.Character); hl.Name = "CH_AF_HL"; hl.FillColor = Color3.fromRGB(90,220,255)
				end
			end
		end
		if autoGen and os.clock() - lastRep >= 1.5 then
			local r = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
			if r then
				for _, obj in ipairs(workspace:GetDescendants()) do
					if string.find(string.lower(obj.Name), "gen", 1, true) then
						local pp = obj:FindFirstChildWhichIsA("ProximityPrompt", true)
						local p = obj:IsA("BasePart") and obj or obj:FindFirstChildWhichIsA("BasePart", true)
						if pp and pp.Enabled and p and (p.Position - r.Position).Magnitude < 18 and fireproximityprompt then
							lastRep = os.clock(); pcall(fireproximityprompt, pp); _G.CoolHub_AddStat("genRepairs", 1) break
						end
					end
				end
			end
		end
	end)
end
local function runResidenceScript()
	local PID = game.PlaceId
	if guiParent:FindFirstChild("CoolHub_Residence") then guiParent.CoolHub_Residence:Destroy() end
	local placeNames = {
		[14437001043] = "COOLHUB // RM (LOBBY)",
		[14896802601] = "COOLHUB // RM (NIGHT 1: HOUSE)",
		[16667550979] = "COOLHUB // RM (NIGHT 2: FACTORY)",
		[140260816701736] = "COOLHUB // RM (NIGHT 3: CAMP)",
		[14908286297] = "COOLHUB // RM (PAYBACK)",
		[124095328182831] = "COOLHUB // RM (MANSION)",
		[100255403764514] = "COOLHUB // RM (THE BUNKER)"
	}
	local rConns, espItems, heldKey = {}, {}, nil
	local function rBind(sig, fn) local c = sig:Connect(fn); table.insert(rConns, c); return c end
	local function clearEsp(tag)
		for i = #espItems, 1, -1 do
			local it = espItems[i]
			if not tag or it.tag == tag then
				if it.hl then pcall(function() it.hl:Destroy() end) end
				if it.bb then pcall(function() it.bb:Destroy() end) end
				table.remove(espItems, i)
			end
		end
	end
	local function releaseKey()
		if heldKey then pcall(function() VirtualInputManager:SendKeyEvent(false, heldKey, false, game) end); heldKey = nil end
	end

	local rSG = mk("ScreenGui", { Name = "CoolHub_Residence", ResetOnSpawn = false }, guiParent)
	rBind(rSG.Destroying, function()
		releaseKey(); clearEsp()
		for _, c in ipairs(rConns) do if c.Connected then pcall(function() c:Disconnect() end) end end
	end)

	local rMain = mk("Frame", { Size = UDim2.new(0,295,0,395), Position = UDim2.new(0.03,0,0.22,0), BackgroundColor3 = Color3.fromRGB(13,13,13), Active = true, Draggable = true }, rSG, 12, Color3.fromRGB(245,245,245), 1.5)
	mk("TextLabel", { Size = UDim2.new(1,-44,0,34), Position = UDim2.new(0,14,0,0), BackgroundTransparency = 1, Text = placeNames[PID] or "COOLHUB // RESIDENCE MASSACRE", TextColor3 = Color3.new(1,1,1), Font = Enum.Font.GothamBlack, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left }, rMain)
	local rCl = mk("TextButton", { Size = UDim2.new(0,26,0,26), Position = UDim2.new(1,-32,0,4), Text = "X", Font = Enum.Font.GothamBold, TextSize = 12, BackgroundColor3 = Color3.fromRGB(240,240,240), TextColor3 = Color3.fromRGB(12,12,12) }, rMain, 7)
	rBind(rCl.MouseButton1Click, function() rSG:Destroy() end)

	local objLbl = mk("TextLabel", { Size = UDim2.new(1,-24,0,22), Position = UDim2.new(0,12,0,32), BackgroundColor3 = Color3.fromRGB(22,22,22), TextColor3 = Color3.fromRGB(255,215,70), Font = Enum.Font.GothamBold, TextSize = 10, TextTruncate = Enum.TextTruncate.AtEnd, Text = "Статус: готов к работе" }, rMain, 6)
	local rScroll = mk("ScrollingFrame", { Size = UDim2.new(1,-16,1,-64), Position = UDim2.new(0,8,0,58), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(0,0,0,0) }, rMain)
	mk("UIListLayout", { Padding = UDim.new(0,6) }, rScroll)

	local function rToggle(label, cb)
		local on = false
		local btn = mk("TextButton", { Size = UDim2.new(1,0,0,32), BackgroundColor3 = Color3.fromRGB(22,22,22), TextColor3 = Color3.fromRGB(225,225,225), Font = Enum.Font.GothamBold, TextSize = 11, Text = label .. ": ВЫКЛ" }, rScroll, 8, Color3.fromRGB(55,55,55))
		rBind(btn.MouseButton1Click, function()
			on = not on
			btn.BackgroundColor3 = on and Color3.fromRGB(245,245,245) or Color3.fromRGB(22,22,22)
			btn.TextColor3 = on and Color3.fromRGB(12,12,12) or Color3.fromRGB(225,225,225)
			btn.Text = label .. (on and ": ВКЛ" or ": ВЫКЛ")
			cb(on)
		end)
	end
	local function rAction(label, cb)
		local btn = mk("TextButton", { Size = UDim2.new(1,0,0,30), BackgroundColor3 = Color3.fromRGB(28,28,28), TextColor3 = Color3.fromRGB(240,240,240), Font = Enum.Font.GothamSemibold, TextSize = 11, Text = label }, rScroll, 8, Color3.fromRGB(65,65,65))
		rBind(btn.MouseButton1Click, cb)
	end
	local function markTarget(target, tag, label, color)
		if not target or target:FindFirstChild("CH_ESP") then return end
		local hl = Instance.new("Highlight"); hl.Name = "CH_ESP"; hl.FillColor = color; hl.OutlineColor = Color3.new(1,1,1); hl.FillTransparency = 0.55; hl.Adornee = target; hl.Parent = target
		local part = target:IsA("BasePart") and target or target:FindFirstChildWhichIsA("BasePart", true)
		local bb, txt
		if part then
			bb = Instance.new("BillboardGui", part); bb.Size = UDim2.new(0,175,0,24); bb.AlwaysOnTop = true; bb.StudsOffset = Vector3.new(0,2.5,0)
			txt = Instance.new("TextLabel", bb); txt.Size = UDim2.new(1,0,1,0); txt.BackgroundTransparency = 1; txt.TextColor3 = color; txt.TextStrokeTransparency = 0.2; txt.Font = Enum.Font.GothamBlack; txt.TextSize = 11; txt.Text = label
		end
		table.insert(espItems, { target = target, tag = tag, hl = hl, bb = bb, txt = txt, part = part, base = label })
	end
	local function tpTo(m)
		local r = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
		local p = m and (m:IsA("BasePart") and m or m:FindFirstChildWhichIsA("BasePart", true))
		if r and p then r.CFrame = p.CFrame + Vector3.new(0,3.5,0) end
	end
	local function useObj(obj)
		if not obj then return false end
		local cd = obj:FindFirstChildWhichIsA("ClickDetector", true)
		if cd and cd.MaxActivationDistance > 0 and fireclickdetector then pcall(fireclickdetector, cd); return true end
		local pp = obj:FindFirstChildWhichIsA("ProximityPrompt", true)
		if pp and pp.Enabled and fireproximityprompt then pcall(fireproximityprompt, pp); return true end
		return false
	end
	local function isSparkingNode(obj)
		for _, d in ipairs(obj:GetDescendants()) do
			if (d:IsA("ParticleEmitter") or d:IsA("PointLight") or d:IsA("Sparkles") or d:IsA("Highlight")) and d.Enabled == true then return true end
			if d:IsA("SelectionBox") and d.Visible == true then return true end
			if d:IsA("Sound") and d.IsPlaying == true then return true end
		end
		return false
	end

	local lastSafeClick = 0
	local function safeRepair(cont)
		if not cont or os.clock() - lastSafeClick < 1.2 then return end
		local cds = {}
		for _, ch in ipairs(cont:GetDescendants()) do
			if ch:IsA("ClickDetector") and ch.MaxActivationDistance > 0 then table.insert(cds, ch) end
		end
		if #cds == 1 then lastSafeClick = os.clock(); if fireclickdetector then pcall(fireclickdetector, cds[1]) end; return end
		for _, cd in ipairs(cds) do
			if cd.Parent and isSparkingNode(cd.Parent) then lastSafeClick = os.clock(); if fireclickdetector then pcall(fireclickdetector, cd) end; return end
		end
	end

	local infStamLight, stamCache, lastStamScan = false, {}, 0
	local function updateStaminaLight()
		if not infStamLight then return end
		local c, bp = LP.Character, LP:FindFirstChild("Backpack")
		for _, box in ipairs({ c, bp }) do
			if box then
				for _, t in ipairs(box:GetChildren()) do
					if t:IsA("Tool") then
						local bat = t:FindFirstChild("Battery", true); if bat and bat:IsA("NumberValue") and bat.Value < 100 then bat.Value = 100 end
						local chg = t:FindFirstChild("Charges", true); if chg and (chg:IsA("NumberValue") or chg:IsA("IntValue")) and chg.Value < 99 then chg.Value = 99 end
					end
				end
			end
		end
		if os.clock() - lastStamScan > 2 then
			lastStamScan = os.clock(); table.clear(stamCache)
			for _, ro in ipairs({ c, LP, LP:FindFirstChild("PlayerGui") }) do
				if ro then
					for _, d in ipairs(ro:GetDescendants()) do
						if (d:IsA("NumberValue") or d:IsA("IntValue")) then
							local lw = string.lower(d.Name)
							if string.find(lw, "stamina", 1, true) or string.find(lw, "sprint", 1, true) or string.find(lw, "endurance", 1, true) then table.insert(stamCache, d) end
						end
					end
				end
			end
		end
		for _, st in ipairs(stamCache) do if st and st.Parent and st.Value < 100 then st.Value = 100 end end
	end

	local autoFixN1, autoRepelLarry, autoN2Pow, autoN2Pest, autoN2Press = false, false, false, false, false
	local tLarry, tN2Pow, tN2Rad, tN2Prs = 0, 0, 0, 0
	local autoDodgeN3, autoHideN3, autoShootN3 = false, false, false
	local tDashN3, tHideN3, tShotN3 = 0, 0, 0
	local autoPbRoom, autoPbBed, autoBunkVent = false, false, false
	local espAnom, espObj, fbOn = false, false, false

	local function sideStep(root, hPart)
		if os.clock() - tDashN3 < 1.1 then return end; tDashN3 = os.clock()
		local fly = Vector3.new(root.Position.X - hPart.Position.X, 0, root.Position.Z - hPart.Position.Z).Unit
		local rVec = fly:Cross(Vector3.yAxis).Unit
		local pref = ((root.Position - hPart.Position):Dot(rVec) >= 0) and rVec or -rVec
		local prm = RaycastParams.new(); prm.FilterDescendantsInstances = { LP.Character }; prm.FilterType = Enum.RaycastFilterType.Exclude
		local fin = workspace:Raycast(root.Position, pref * 6, prm) and (-pref) or pref
		if not workspace:Raycast(root.Position, fin * 6, prm) then root.CFrame = root.CFrame + (fin * 5.5) end
	end

	if PID == 140260816701736 then
		local rem = ReplicatedStorage:FindFirstChild("Remotes")
		local hAtk = rem and rem:FindFirstChild("HeadAttack")
		if hAtk and hAtk:IsA("RemoteEvent") then
			rBind(hAtk.OnClientEvent, function()
				if not autoDodgeN3 then return end
				local root = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
				local wh = ReplicatedStorage:FindFirstChild("WorkerHeadVal")
				local ho = (wh and wh.Value and wh.Value.Parent) and wh.Value or workspace:FindFirstChild("Head")
				local hp = ho and (ho:FindFirstChild("HumanoidRootPart") or ho:FindFirstChildWhichIsA("BasePart", true))
				if root and hp and (hp.Position - root.Position).Magnitude < 22 then sideStep(root, hp) end
			end)
		end
	end
	rToggle("ESP Аномалий и угроз", function(s) espAnom = s; if not s then clearEsp("anomaly") end end)
	rToggle("ESP Предметов, щитков и укрытий", function(s) espObj = s; if not s then clearEsp("objects") end end)
	rToggle("Яркий свет (Fullbright)", function(s) fbOn = s; if not s then Lighting.GlobalShadows = true end end)
	if PID == 14896802601 or PID == 16667550979 or PID == 140260816701736 or PID == 124095328182831 or PID == 100255403764514 then
		rToggle("Бесконечная стамина и фонарик", function(s) infStamLight = s end)
	end

	if PID == 14896802601 then
		rToggle("Авто-отгон Ларри светом в комнате", function(s) autoRepelLarry = s end)
		rToggle("Авто-починка щитка (ключ + искры)", function(s) autoFixN1 = s end)
		rAction("ТП к Щитку / Генератору", function() tpTo(workspace:FindFirstChild("FuseBox") or workspace:FindFirstChild("Generator")) end)
		rAction("ТП в Шкаф (Укрытие)", function() local c = workspace:FindFirstChild("Closets"); tpTo(c and c:FindFirstChildWhichIsA("Model")) end)
	elseif PID == 16667550979 then
		rToggle("Авто-отгон Ларри кнопкой у окна", function(s) autoRepelLarry = s end)
		rToggle("Авто-радио от Песта + ремонт вышки", function(s) autoN2Pest = s end)
		rToggle("Авто-запитка энергии (PowerCell)", function(s) autoN2Pow = s end)
		rToggle("Авто-сброс панелей давления", function(s) autoN2Press = s end)
		rAction("ТП к Генератору / Радиовышке", function() tpTo(workspace:FindFirstChild("Generator") or workspace:FindFirstChild("RadioTower")) end)
	elseif PID == 140260816701736 then
		rToggle("Авто-уворот от прыжка Головы", function(s) autoDodgeN3 = s end)
		rToggle("Авто-прятки под кровать при прорыве", function(s) autoHideN3 = s end)
		rToggle("Экономный авто-выстрел в Голову", function(s) autoShootN3 = s end)
		rAction("ТП в безопасную кабину", function()
			local c = workspace:FindFirstChild("Cabins")
			if c then for _, cab in ipairs(c:GetChildren()) do local u = cab:FindFirstChild("Unsafe"); if not u or u.Value == false then tpTo(cab:FindFirstChild("Floor") or cab) return end end end
		end)
	elseif PID == 14908286297 then
		rToggle("Авто-лампа, будильник и шкаф", function(s) autoPbRoom = s end)
		rToggle("Авто-кровать и мини-игра (QTE)", function(s) autoPbBed = s; if not s then releaseKey() end end)
	elseif PID == 124095328182831 then
		rAction("ТП к Батарейкам / Вазе конфет", function() tpTo(workspace:FindFirstChild("BatteryCrate") or workspace:FindFirstChild("CandyBowl")) end)
		rAction("ТП в Шкаф / Кровать", function() tpTo(workspace:FindFirstChild("Closet") or workspace:FindFirstChild("Bed")) end)
	elseif PID == 100255403764514 then
		rToggle("Авто-прочистка вентиляции", function(s) autoBunkVent = s end)
		rAction("ТП к Генератору / Вентиляции", function() tpTo(workspace:FindFirstChild("Generator") or workspace:FindFirstChild("Ventilation")) end)
		rAction("ТП к финальному Радио (6 AM)", function() tpTo(workspace:FindFirstChild("Radio")) end)
	end

	local ignoreNpc = { Worker = true, Worker1 = true, Worker2 = true, Skeleton = true, Mom = true, StarterCharacter = true, Kid = true }
	local ignorePb = { Lamp = true, Radio = true, Bed = true, MomDoor = true, BedroomDoor = true, FrontDoor = true, LockedDoor = true, StorageDoor = true }
	local scanT = 0

	rBind(RunService.Heartbeat, function(dt)
		if fbOn then Lighting.Brightness, Lighting.ClockTime, Lighting.FogEnd, Lighting.GlobalShadows = 2.5, 14, 100000, false end
		updateStaminaLight()

		if PID == 14896802601 then
			if autoFixN1 then
				local c, bp = LP.Character, LP:FindFirstChild("Backpack")
				local hum = c and c:FindFirstChildOfClass("Humanoid")
				if c and hum and bp then
					local wr = c:FindFirstChild("Wrench") or bp:FindFirstChild("Wrench")
					if not wr then useObj(workspace:FindFirstChild("WrenchGiver"))
					else if wr.Parent ~= c then pcall(function() hum:EquipTool(wr) end) end; safeRepair(workspace:FindFirstChild("FuseBox")) end
				end
			end
			if autoRepelLarry and os.clock() - tLarry >= 1.4 then
				local lr = workspace:FindFirstChild("Mutant"); local lp = lr and (lr:FindFirstChild("HumanoidRootPart") or lr:FindFirstChildWhichIsA("BasePart", true))
				local lts = workspace:FindFirstChild("Lights")
				if lp and lts then
					local bCd, bD = nil, 32
					for _, lt in ipairs(lts:GetChildren()) do
						local onL = false
						for _, d in ipairs(lt:GetDescendants()) do if (d:IsA("PointLight") or d:IsA("SpotLight")) and d.Enabled then onL = true break end end
						if not onL then
							local sw = lt:FindFirstChild("Switch"); local cd = sw and sw:FindFirstChildWhichIsA("ClickDetector", true)
							local p = (sw and sw:FindFirstChildWhichIsA("BasePart", true)) or lt:FindFirstChildWhichIsA("BasePart", true)
							if cd and cd.MaxActivationDistance > 0 and p then local dist = (p.Position - lp.Position).Magnitude; if dist < bD then bD, bCd = dist, cd end end
						end
					end
					if bCd and fireclickdetector then tLarry = os.clock(); pcall(fireclickdetector, bCd) end
				end
			end
		elseif PID == 16667550979 then
			if autoRepelLarry and os.clock() - tLarry >= 1.4 then
				local mv = ReplicatedStorage:FindFirstChild("MutantVal"); local lr = (mv and mv.Value) or workspace:FindFirstChild("Mutant")
				local lp = lr and (lr:FindFirstChild("HumanoidRootPart") or lr:FindFirstChildWhichIsA("BasePart", true)); local fl = workspace:FindFirstChild("Floodlights")
				if lp and fl then
					local bCd, bD = nil, 35
					for _, lt in ipairs(fl:GetChildren()) do
						local sw = lt:FindFirstChild("Switch"); local cd = sw and sw:FindFirstChildWhichIsA("ClickDetector", true)
						local p = (sw and sw:FindFirstChildWhichIsA("BasePart", true)) or lt:FindFirstChildWhichIsA("BasePart", true)
						if cd and cd.MaxActivationDistance > 0 and p then local dist = (p.Position - lp.Position).Magnitude; if dist < bD then bD, bCd = dist, cd end end
					end
					if bCd and fireclickdetector then tLarry = os.clock(); pcall(fireclickdetector, bCd) end
				end
			end
			if autoN2Pest then
				local twr = workspace:FindFirstChild("RadioTower"); local broken = false
				if twr then for _, d in ipairs(twr:GetDescendants()) do if (d:IsA("ParticleEmitter") or d:IsA("PointLight") or d:IsA("Highlight")) and d.Enabled then broken = true break end end end
				if broken then safeRepair(twr) else
					local gr = workspace:FindFirstChild("Grids")
					if gr then for _, g in ipairs(gr:GetChildren()) do local pr = g:FindFirstChild("Progress"); if pr and pr.Value > 0 and os.clock() - tN2Rad >= 1.5 then tN2Rad = os.clock(); useObj(workspace:FindFirstChild("Radio")); break end end end
				end
			end
			if autoN2Pow and os.clock() - tN2Pow >= 0.7 then
				local c, bp = LP.Character, LP:FindFirstChild("Backpack"); local hum = c and c:FindFirstChildOfClass("Humanoid")
				if c and hum and bp then
					local cell = c:FindFirstChild("PowerCell") or bp:FindFirstChild("PowerCell")
					if not cell then if useObj(workspace:FindFirstChild("PowerCell")) then tN2Pow = os.clock() end
					else if cell.Parent ~= c then pcall(function() hum:EquipTool(cell) end) end; if useObj(workspace:FindFirstChild("Generator")) then tN2Pow = os.clock() end end
				end
			end
			if autoN2Press and os.clock() - tN2Prs >= 0.8 then
				local pp = workspace:FindFirstChild("PressurePanels")
				if pp then for _, pnl in ipairs(pp:GetChildren()) do local fl = pnl:FindFirstChild("Failing"); if fl and fl.Value then for _, h in ipairs(pnl:GetChildren()) do if string.find(h.Name, "Handle", 1, true) and useObj(h) then tN2Prs = os.clock() break end end end end end
			end
		elseif PID == 140260816701736 then
			local c = LP.Character; local r = c and c:FindFirstChild("HumanoidRootPart"); local hum = c and c:FindFirstChildOfClass("Humanoid"); local bp = LP:FindFirstChild("Backpack")
			local wh = ReplicatedStorage:FindFirstChild("WorkerHeadVal"); local ho = (wh and wh.Value and wh.Value.Parent) and wh.Value or workspace:FindFirstChild("Head")
			local hp = ho and (ho:FindFirstChild("HumanoidRootPart") or ho:FindFirstChildWhichIsA("BasePart", true))
			if r and hp and hp.Transparency < 1 then
				if autoDodgeN3 and (hp.Position - r.Position).Magnitude < 20 and Vector3.new(hp.AssemblyLinearVelocity.X, 0, hp.AssemblyLinearVelocity.Z).Magnitude > 6 then sideStep(r, hp) end
				if autoShootN3 and hum and bp and (hp.Position - r.Position).Magnitude < 22 and os.clock() - tShotN3 >= 3.5 then
					local sg = c:FindFirstChild("Shotgun") or bp:FindFirstChild("Shotgun"); local am = sg and sg:FindFirstChild("Ammo")
					if sg and am and am.Value > 0 then tShotN3 = os.clock(); if sg.Parent ~= c then pcall(function() hum:EquipTool(sg) end) end; r.CFrame = CFrame.lookAt(r.Position, Vector3.new(hp.Position.X, r.Position.Y, hp.Position.Z)); pcall(function() sg:Activate() end) end
				end
			end
			if autoHideN3 and r and os.clock() - tHideN3 >= 1.2 then
				local cabs = workspace:FindFirstChild("Cabins")
				if cabs then for _, cab in ipairs(cabs:GetChildren()) do local fl = cab:FindFirstChild("Floor") or cab:FindFirstChildWhichIsA("BasePart", true); local u = cab:FindFirstChild("Unsafe"); if fl and (fl.Position - r.Position).Magnitude < 25 and u and u.Value then for _, ch in ipairs(cab:GetChildren()) do if ch.Name == "Bed" and useObj(ch) then tHideN3 = os.clock() break end end end end end
			end
		elseif PID == 14908286297 then
			if autoPbRoom then
				local lmp = workspace:FindFirstChild("Lamp"); local ht = lmp and lmp:FindFirstChild("Heat"); if ht and ht.Value >= 8.5 then useObj(lmp) end
for _, cd in ipairs(workspace:GetDescendants()) do if cd:IsA("ClickDetector") and cd.MaxActivationDistance > 0 then local pm = cd:FindFirstAncestorOfClass("Model"); local nm = pm and pm.Name or cd.Parent.Name; if not ignorePb[nm] and not string.find(nm, "Teddy", 1, true) then for _, s in ipairs((pm or cd.Parent):GetDescendants()) do if s:IsA("Sound") and s.IsPlaying and fireclickdetector then pcall(fireclickdetector, cd) break end end end end end
useObj(workspace:FindFirstChild("Closet"))
end
if autoPbBed then
local bed, pest = workspace:FindFirstChild("Bed"), workspace:FindFirstChild("Pest")
if bed then
local hid = bed:FindFirstChild("Hidden"); local isHid = hid and hid.Value == true
local bp2 = bed:FindFirstChildWhichIsA("BasePart", true); local pp2 = pest and pest:FindFirstChildWhichIsA("BasePart", true)
local atk = (bp2 and pp2 and (pp2.Position - bp2.Position).Magnitude < 28 and pp2.Transparency < 1)
if atk and not isHid then useObj(bed:FindFirstChild("Detectors") or bed)
elseif isHid then
local pg, tk = LP:FindFirstChild("PlayerGui"), nil
if pg then for _, g in ipairs(pg:GetDescendants()) do if (g:IsA("TextLabel") or g:IsA("TextButton")) and g.Visible and g.AbsoluteSize.X > 10 then local tx = string.upper(g.Text or ""); if #tx == 1 and string.match(tx, "%a") then tk = Enum.KeyCode[tx] break elseif g:IsA("TextButton") and (string.find(tx, "HOLD", 1, true) or string.find(tx, "BREATH", 1, true)) then local pos = g.AbsolutePosition + g.AbsoluteSize / 2; pcall(function() VirtualInputManager:SendMouseButtonEvent(pos.X, pos.Y, 0, true, game, 0) end) end end end end
if tk ~= heldKey then releaseKey(); if tk then heldKey = tk; pcall(function() VirtualInputManager:SendKeyEvent(true, heldKey, false, game) end) end end
if not atk then releaseKey(); useObj(bed:FindFirstChild("Detectors") or bed) end
else releaseKey() end
end
end
elseif PID == 100255403764514 and autoBunkVent then
local vent = workspace:FindFirstChild("Ventilation"); local deb = vent and vent:FindFirstChild("Debris")
if deb and #deb:GetChildren() > 0 then useObj(vent) end
end
local mo = ReplicatedStorage:FindFirstChild("MemoryObjective")
if mo and mo.Value ~= "" then objLbl.Text = "Цель: " .. tostring(mo.Value)
elseif PID == 14908286297 then
local sc = workspace:FindFirstChild("StarterCharacter"); local san = sc and sc:FindFirstChild("Sanity"); local lmp = workspace:FindFirstChild("Lamp"); local ht = lmp and lmp:FindFirstChild("Heat")
objLbl.Text = string.format("Рассудок: %d%% | Лампа: %.1f/10", math.floor((san and san.Value or 100)), (ht and ht.Value or 0))
elseif PID == 124095328182831 then
local dm = workspace:FindFirstChild("DoorMonster"); local pr = dm and dm:FindFirstChild("Progress")
objLbl.Text = (pr and pr.Value > 0) and "ДВЕРЬ: ПЕСТ ЗА ДВЕРЬЮ (НЕ ОТКРЫВАТЬ)" or "Дверь: чисто / ребёнок"
end
local r = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
if r then for _, it in ipairs(espItems) do if it.txt and it.part and it.part.Parent then it.txt.Text = string.format("%s [%dm]", it.base, math.floor((it.part.Position - r.Position).Magnitude)) end end end
scanT += dt; if scanT < 1.1 then return end; scanT = 0
if espAnom then
for _, vn in ipairs({ "MutantVal", "StalkerVal", "WorkerHeadVal" }) do local ov = ReplicatedStorage:FindFirstChild(vn); if ov and ov.Value then markTarget(ov.Value, "anomaly", string.upper(ov.Value.Name), Color3.fromRGB(255,50,50)) end end
for _, mn in ipairs({ "Mutant", "Pest", "Trench1", "Trench2", "Head", "DoorMonster", "BunkerRat" }) do local m = workspace:FindFirstChild(mn); if m then markTarget(m, "anomaly", string.upper(mn), Color3.fromRGB(255,55,55)) end end
for _, obj in ipairs(workspace:GetChildren()) do if obj:IsA("Model") and not Players:GetPlayerFromCharacter(obj) and not ignoreNpc[obj.Name] and not string.find(obj.Name, "ViewModel", 1, true) and obj:FindFirstChildOfClass("Humanoid") then markTarget(obj, "anomaly", string.upper(obj.Name), Color3.fromRGB(255,65,65)) end end
end
if espObj then
for _, nm in ipairs({ "Generator", "FuseBox", "PowerCell", "WrenchGiver", "BloxyColaGiver", "RadioTower", "Radio", "BatteryCrate", "CandyBowl", "Ventilation" }) do for _, ch in ipairs(workspace:GetChildren()) do if ch.Name == nm then markTarget(ch, "objects", string.upper(nm), Color3.fromRGB(75,240,145)) end end end
local fc = workspace:FindFirstChild("FakeCandyBag"); if fc then markTarget(fc, "objects", "ЛОВУШКА (FAKE CANDY)", Color3.fromRGB(255,60,60)) end
for _, fn in ipairs({ "JerryCans", "JerryCans2" }) do local jc = workspace:FindFirstChild(fn); if jc then for _, c in ipairs(jc:GetChildren()) do markTarget(c, "objects", "КАНИСТРА", Color3.fromRGB(255,195,55)) end end end
local ap = workspace:FindFirstChild("AmmoPiles"); if ap then for _, p in ipairs(ap:GetChildren()) do if p:FindFirstChild("Shells") then markTarget(p, "objects", "ПАТРОНЫ", Color3.fromRGB(255,165,65)) end end end
local cabs = workspace:FindFirstChild("Cabins"); if cabs then for _, cab in ipairs(cabs:GetChildren()) do local u = cab:FindFirstChild("Unsafe"); local bad = (u and u.Value == true) or cab:FindFirstChild("BrokenFusebox"); markTarget(cab, "objects", bad and "КАБИНА (ОПАСНО)" or "КАБИНА (БЕЗОПАСНО)", bad and Color3.fromRGB(255,65,65) or Color3.fromRGB(70,255,130)) end end
end
end)
end
local scripts = {
	{ id = "sfoth", name = "Dark SFOTH", desc = "360° хитбокс-аура, пресеты Годжо/BigJoinRU и счётчик киллов", run = runSfothScript, placeIds = { 487316, 1215581239 } },
	{ id = "aftermath", name = "AFTERMATH", desc = "ESP игроков и генераторов, авто-починка и анти-инфекция", run = runAftermathScript, placeIds = { 13967662135, 14822302723 } },
	{ id = "residence", name = "Residence Massacre", desc = "ESP аномалий, безопасный ремонт, авто-отгон и все 7 локаций", run = runResidenceScript, placeIds = { 14437001043, 14896802601, 16667550979, 140260816701736, 14908286297, 124095328182831, 100255403764514 } }
}

local function isCurrentGame(item)
	for _, id in ipairs(item.placeIds or {}) do if game.PlaceId == id then return true end end
	return false
end

local ModalBg = mk("Frame", { Size = UDim2.new(1,0,1,0), BackgroundColor3 = Color3.new(0,0,0), BackgroundTransparency = 0.45, Visible = false, ZIndex = 20 }, M)
local Modal = mk("Frame", { Size = UDim2.new(0,315,0,148), Position = UDim2.new(0.5,0,0.5,0), AnchorPoint = Vector2.new(0.5,0.5), BackgroundColor3 = Color3.fromRGB(20,20,20), ZIndex = 21 }, ModalBg, 12, Color3.fromRGB(255,255,255), 1.5)
local mTitle = mk("TextLabel", { Size = UDim2.new(1,-24,0,30), Position = UDim2.new(0,12,0,10), BackgroundTransparency = 1, Text = "Запуск скрипта", TextColor3 = Color3.new(1,1,1), Font = Enum.Font.GothamBlack, TextSize = 14, ZIndex = 22 }, Modal)
local mDesc = mk("TextLabel", { Size = UDim2.new(1,-24,0,46), Position = UDim2.new(0,12,0,42), BackgroundTransparency = 1, Text = "", TextColor3 = Color3.fromRGB(190,190,190), Font = Enum.Font.Gotham, TextSize = 11, TextWrapped = true, ZIndex = 22 }, Modal)
local btnYes = mk("TextButton", { Size = UDim2.new(0.45,0,0,34), Position = UDim2.new(0.04,0,1,-44), Text = "Запустить", Font = Enum.Font.GothamBold, TextSize = 12, BackgroundColor3 = activeTheme.accent, TextColor3 = activeTheme.accentText, ZIndex = 22 }, Modal, 8)
local btnNo = mk("TextButton", { Size = UDim2.new(0.45,0,0,34), Position = UDim2.new(0.51,0,1,-44), Text = "Отмена", Font = Enum.Font.GothamBold, TextSize = 12, BackgroundColor3 = Color3.fromRGB(40,40,40), TextColor3 = Color3.new(1,1,1), ZIndex = 22 }, Modal, 8)
table.insert(primaryButtons, btnYes)

local pendingScript, isLoading, sessionRan = nil, false, {}
local function closeModal() ModalBg.Visible, pendingScript = false, nil end
local function askConfirm(item)
	pendingScript, mTitle.Text, mDesc.Text = item, "Запуск: " .. item.name, "Вы действительно хотите запустить этот скрипт?"
	btnYes.BackgroundColor3, btnYes.TextColor3, btnYes.Text, ModalBg.Visible = activeTheme.accent, activeTheme.accentText, "Запустить", true
end
bind(btnNo.MouseButton1Click, closeModal)

bind(btnYes.MouseButton1Click, function()
	if not pendingScript or isLoading then return end
	local item = pendingScript
	isLoading, btnYes.Text = true, "ЗАПУСК..."
	task.spawn(function()
		local ok, err = pcall(item.run)
		if ok then
			Stats.runsTotal += 1; sessionRan[item.id] = true
			if item.id == "sfoth" then Stats.runsSfoth += 1 elseif item.id == "aftermath" then Stats.runsAftermath += 1 elseif item.id == "residence" then Stats.runsResidence += 1 end
			if (sessionRan.sfoth and sessionRan.aftermath) or (sessionRan.sfoth and sessionRan.residence) or (sessionRan.aftermath and sessionRan.residence) then Stats.dualScript = true end
			if sessionRan.sfoth and sessionRan.aftermath and sessionRan.residence then Stats.allThree = true end
			checkAchievements() saveStats()
			isLoading = false; closeModal(); collapseToMini()
		else
			btnYes.Text = "ОШИБКА (F9)"; warn("[CoolHub] " .. tostring(err))
			task.wait(1.4); isLoading = false; closeModal()
		end
	end)
end)

mk("UIGridLayout", { CellSize = UDim2.new(0.485,0,0,78), CellPadding = UDim2.new(0.03,0,0,8) }, pages[1])
for _, item in ipairs(scripts) do
	local here = isCurrentGame(item)
	local card = mk("Frame", { BackgroundColor3 = here and Color3.fromRGB(26,28,24) or Color3.fromRGB(20,20,20) }, pages[1], 10, here and Color3.fromRGB(90,225,135) or Color3.fromRGB(50,50,50), here and 1.4 or 1)
	mk("TextLabel", { Size = UDim2.new(1,-76,0,22), Position = UDim2.new(0,10,0,6), BackgroundTransparency = 1, Text = item.name .. (here and " [ЗДЕСЬ]" or ""), TextColor3 = here and Color3.fromRGB(115,245,155) or Color3.new(1,1,1), Font = Enum.Font.GothamBold, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, card)
	mk("TextLabel", { Size = UDim2.new(1,-76,0,42), Position = UDim2.new(0,10,0,28), BackgroundTransparency = 1, Text = item.desc, TextColor3 = Color3.fromRGB(165,165,165), Font = Enum.Font.Gotham, TextSize = 10, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top }, card)
	local b = mk("TextButton", { Size = UDim2.new(0,56,0,30), Position = UDim2.new(1,-64,0.5,-15), Text = "Старт", Font = Enum.Font.GothamBold, TextSize = 11, BackgroundColor3 = activeTheme.accent, TextColor3 = activeTheme.accentText }, card, 7)
	table.insert(primaryButtons, b)
	bind(b.MouseButton1Click, function() askConfirm(item) end)
end

-- Вкладка Утилиты
mk("UIListLayout", { Padding = UDim.new(0,7) }, pages[2])
local function addUtilBtn(text, cb)
	local b = mk("TextButton", { Size = UDim2.new(1,-6,0,34), BackgroundColor3 = Color3.fromRGB(22,22,22), TextColor3 = Color3.new(1,1,1), Font = Enum.Font.GothamSemibold, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, Text = "   " .. text }, pages[2], 8, Color3.fromRGB(50,50,50))
	bind(b.MouseButton1Click, function() Stats.utilClicks += 1; checkAchievements(); saveStats(); cb(b) end)
	return b
end

addUtilBtn("Anti-AFK: " .. (Stats.antiAfk and "ВКЛ" or "ВЫКЛ"), function(b) Stats.antiAfk = not Stats.antiAfk; b.Text = "   Anti-AFK: " .. (Stats.antiAfk and "ВКЛ" or "ВЫКЛ"); saveStats() end)
addUtilBtn("Тема: " .. (themeModeIdx == 1 and ("Авто (" .. activeTheme.label .. ")") or Themes[themeKeys[themeModeIdx]].label), function(b)
	themeModeIdx = (themeModeIdx % #themeKeys) + 1; Stats.themeIdx = themeModeIdx; Stats.themeChanges += 1
	local k = themeKeys[themeModeIdx]; applyTheme(k)
	b.Text = "   Тема: " .. (k == "auto" and ("Авто (" .. activeTheme.label .. ")") or Themes[k].label)
	checkAchievements(); saveStats()
end)

local fpsBoostOn = false
addUtilBtn("FPS Booster (Без теней и эффектов): ВЫКЛ", function(b)
	fpsBoostOn = not fpsBoostOn
	b.Text = "   FPS Booster (Без теней и эффектов): " .. (fpsBoostOn and "ВКЛ" or "ВЫКЛ")
	Lighting.GlobalShadows = not fpsBoostOn
	for _, v in ipairs(Lighting:GetChildren()) do if v:IsA("PostEffect") then v.Enabled = not fpsBoostOn end end
	for _, d in ipairs(workspace:GetDescendants()) do if d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("Smoke") then d.Enabled = not fpsBoostOn end end
end)

addUtilBtn("Разблокировать камеру (Zoom Unlock 400)", function(b)
	LP.CameraMaxZoomDistance = 400; LP.CameraMinZoomDistance = 0.5
	b.Text = "   Камера разблокирована (Zoom 400)!"
end)

addUtilBtn("Очистить зависшие окна хаба (Reset UI)", function(b)
	for _, nm in ipairs({ "CoolHub_SFOTH", "CoolHub_Aftermath", "CoolHub_Residence" }) do if guiParent:FindFirstChild(nm) then guiParent[nm]:Destroy() end end
	b.Text = "   Окна скриптов очищены!"
end)

addUtilBtn("Сигнал CoolHub: " .. (Stats.beacon and "ВКЛ" or "ВЫКЛ"), function(b)
	Stats.beacon = not Stats.beacon; b.Text = "   Сигнал CoolHub: " .. (Stats.beacon and "ВКЛ" or "ВЫКЛ"); saveStats()
	if Stats.beacon then local c = LP.Character; local hrp = c and c:FindFirstChild("HumanoidRootPart"); if hrp and not hrp:FindFirstChild("CoolHub_UserTag") then mk("BoolValue", { Name = "CoolHub_UserTag", Value = true }, hrp) end end
end)

addUtilBtn("Перезайти на сервер (Rejoin)", function() saveStats(); TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LP) end)
addUtilBtn("Сменить сервер (Server Hop)", function()
	saveStats()
	local ok, data = pcall(function() return HttpService:JSONDecode(game:HttpGet("https://roblox.com" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100")) end)
	if ok and data and data.data then for _, srv in ipairs(data.data) do if srv.id ~= game.JobId and srv.playing < srv.maxPlayers then TeleportService:TeleportToPlaceInstance(game.PlaceId, srv.id, LP) return end end end
end)

addUtilBtn("Умный дамп карты + PlayerGui (В буфер)", function(b)
	Stats.dumpsMade += 1; checkAchievements(); saveStats()
	local junk = { MeshPart=true, Part=true, WedgePart=true, TrussPart=true, UnionOperation=true, CornerWedgePart=true, Texture=true, Decal=true, Weld=true, WeldConstraint=true, Motor6D=true, Attachment=true, SpecialMesh=true, BlockMesh=true, CylinderMesh=true, Sound=true, PointLight=true, SpotLight=true, SurfaceLight=true, ParticleEmitter=true, Beam=true, Trail=true, Script=true, LocalScript=true, ModuleScript=true, TouchTransmitter=true }
	local trash = { "tree", "pine", "bush", "grass", "rock", "stone", "leaf", "leaves", "cloud", "fence", "plank", "wall", "roof", "pillar", "terrain", "foliage", "snow", "icicle", "cobweb" }
	local out = { "=== COOLHUB SMART DUMP (" .. game.PlaceId .. ") ===" }
	local function isTrash(n) local lw = string.lower(n); for _, w in ipairs(trash) do if string.find(lw, w, 1, true) then return true end end; return false end
	local function scan(inst, dep, lim)
		if dep > lim then return end
		local seen, chs = {}, inst:GetChildren()
		for _, ch in ipairs(chs) do
			if not junk[ch.ClassName] and not isTrash(ch.Name) then
				seen[ch.Name] = (seen[ch.Name] or 0) + 1
				if seen[ch.Name] <= 3 then
					local extra = ch:IsA("ValueBase") and (" = " .. tostring(ch.Value)) or ""
					table.insert(out, string.rep("  ", dep) .. ch.Name .. " [" .. ch.ClassName .. "]" .. extra)
					if #ch:GetChildren() > 0 then scan(ch, dep + 1, lim) end
				elseif seen[ch.Name] == 4 then table.insert(out, string.rep("  ", dep) .. "... (и ещё копии: " .. ch.Name .. ")") end
			end
		end
	end
table.insert(out, "\n--- WORKSPACE ---"); scan(workspace, 0, 3)
table.insert(out, "\n--- REPLICATED STORAGE ---"); scan(ReplicatedStorage, 0, 3)
table.insert(out, "\n--- PLAYER GUI ---"); if LP:FindFirstChild("PlayerGui") then scan(LP.PlayerGui, 0, 3) end
local res = table.concat(out, "\n")
if setclipboard then setclipboard(res); b.Text = "   Умный дамп скопирован (" .. #out .. " строк)!"
else print(res); b.Text = "   Дамп выведен в консоль F9!" end
end)
-- Вкладка Профиль
mk("UIListLayout", { Padding = UDim.new(0,8) }, pages[3])
local PCard = mk("Frame", { Size = UDim2.new(1,-6,0,96), BackgroundColor3 = Color3.fromRGB(20,20,20) }, pages[3], 10, Color3.fromRGB(50,50,50))
local AvHolder = mk("Frame", { Size = UDim2.new(0,66,0,66), Position = UDim2.new(0,12,0.5,-33), BackgroundColor3 = Color3.fromRGB(30,30,30) }, PCard, 99, Color3.fromRGB(240,240,240), 2.4)
local avStroke = AvHolder:FindFirstChildOfClass("UIStroke")
local avGrad = mk("UIGradient", { Color = ColorSequence.new(Color3.fromRGB(240,240,240), Color3.fromRGB(130,130,130)) }, avStroke)
local SparkBox = mk("Frame", { Size = UDim2.new(1,16,1,16), Position = UDim2.new(0,-8,0,-8), BackgroundTransparency = 1, ZIndex = 4 }, AvHolder)
mk("ImageLabel", { Size = UDim2.new(1,0,1,0), BackgroundTransparency = 1, Image = "rbxthumb://type=AvatarHeadShot&id=" .. LP.UserId .. "&w=150&h=150", ZIndex = 2 }, AvHolder, 99)

local nameLbl = mk("TextLabel", { Size = UDim2.new(1,-92,0,22), Position = UDim2.new(0,88,0,10), BackgroundTransparency = 1, Text = LP.DisplayName, TextColor3 = Color3.new(1,1,1), Font = Enum.Font.GothamBlack, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, PCard)
local rankLbl = mk("TextLabel", { Size = UDim2.new(1,-92,0,18), Position = UDim2.new(0,88,0,34), BackgroundTransparency = 1, Text = "🌱 Новичок | Ур. 1", TextColor3 = Color3.fromRGB(165,165,165), Font = Enum.Font.GothamBold, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left }, PCard)
local timeLbl = mk("TextLabel", { Size = UDim2.new(1,-92,0,16), Position = UDim2.new(0,88,0,54), BackgroundTransparency = 1, Text = "Время: 0ч 0м | Запусков: 0", TextColor3 = Color3.fromRGB(185,185,185), Font = Enum.Font.Gotham, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left }, PCard)
local barBg = mk("Frame", { Size = UDim2.new(1,-96,0,6), Position = UDim2.new(0,88,0,76), BackgroundColor3 = Color3.fromRGB(35,35,35), BorderSizePixel = 0 }, PCard, 99)
local barFill = mk("Frame", { Size = UDim2.new(0.05,0,1,0), BackgroundColor3 = activeTheme.accent, BorderSizePixel = 0 }, barBg, 99)

local curFrameObj = getFrameById(Stats.selectedFrame)
local function applyAvatarFrameUI()
	curFrameObj = getFrameById(Stats.selectedFrame)
	avStroke.Thickness = curFrameObj.thick
	avGrad.Color = ColorSequence.new(curFrameObj.c1, curFrameObj.c2)
	nameLbl.Text = (curFrameObj.tag ~= "" and (curFrameObj.tag .. " ") or "") .. LP.DisplayName
	SparkBox.Visible = (curFrameObj.sparks == true)
end
applyAvatarFrameUI()

local btnRow = mk("Frame", { Size = UDim2.new(1,-6,0,32), BackgroundTransparency = 1 }, pages[3])
local bFramePick = mk("TextButton", { Size = UDim2.new(0.485,0,1,0), BackgroundColor3 = Color3.fromRGB(26,26,26), TextColor3 = Color3.new(1,1,1), Font = Enum.Font.GothamBold, TextSize = 11, Text = "🖼️ Рамки (" .. #ProfileFrames .. ")" }, btnRow, 8, Color3.fromRGB(60,60,60))
local bLeaderboard = mk("TextButton", { Size = UDim2.new(0.485,0,1,0), Position = UDim2.new(0.515,0,0,0), BackgroundColor3 = activeTheme.accent, TextColor3 = activeTheme.accentText, Font = Enum.Font.GothamBold, TextSize = 11, Text = "🏆 Лидерборд" }, btnRow, 8)
table.insert(primaryButtons, bLeaderboard)

local FrameOverlay = mk("Frame", { Size = UDim2.new(1,0,1,0), BackgroundColor3 = Color3.new(0,0,0), BackgroundTransparency = 0.4, Visible = false, ZIndex = 30 }, M)
local FrameWin = mk("Frame", { Size = UDim2.new(0,360,0,295), Position = UDim2.new(0.5,0,0.5,0), AnchorPoint = Vector2.new(0.5,0.5), BackgroundColor3 = Color3.fromRGB(16,16,16), ZIndex = 31 }, FrameOverlay, 12, Color3.new(1,1,1), 1.5)
mk("TextLabel", { Size = UDim2.new(1,-44,0,34), Position = UDim2.new(0,12,0,0), BackgroundTransparency = 1, Text = "🖼️ ВЫБОР РАМКИ АВАТАРКИ", TextColor3 = Color3.new(1,1,1), Font = Enum.Font.GothamBlack, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 32 }, FrameWin)
local frClose = mk("TextButton", { Size = UDim2.new(0,26,0,26), Position = UDim2.new(1,-32,0,4), Text = "X", Font = Enum.Font.GothamBold, TextSize = 12, BackgroundColor3 = Color3.fromRGB(240,240,240), TextColor3 = Color3.fromRGB(12,12,12), ZIndex = 32 }, FrameWin, 7)
bind(frClose.MouseButton1Click, function() FrameOverlay.Visible = false end)
local FrScroll = mk("ScrollingFrame", { Size = UDim2.new(1,-16,1,-42), Position = UDim2.new(0,8,0,38), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(0,0,0,0), ZIndex = 32 }, FrameWin)
mk("UIListLayout", { Padding = UDim.new(0,5) }, FrScroll)

bind(bFramePick.MouseButton1Click, function()
	for _, ch in ipairs(FrScroll:GetChildren()) do if ch:IsA("TextButton") then ch:Destroy() end end
	for _, fr in ipairs(ProfileFrames) do
		local ok = fr.check()
		local act = (Stats.selectedFrame == fr.id)
		local b = mk("TextButton", { Size = UDim2.new(1,-4,0,32), BackgroundColor3 = act and Color3.fromRGB(35,45,35) or Color3.fromRGB(24,24,24), TextColor3 = ok and Color3.new(1,1,1) or Color3.fromRGB(120,120,120), Font = Enum.Font.GothamBold, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 33, Text = "   " .. fr.name .. (act and " [ВЫБРАНО]" or (ok and "" or " [ЗАКРЫТО]")) }, FrScroll, 7, ok and fr.c1 or Color3.fromRGB(45,45,45), act and 1.6 or 1)
		bind(b.MouseButton1Click, function()
			if not ok then return end
			Stats.selectedFrame = fr.id; applyAvatarFrameUI(); saveStats(); FrameOverlay.Visible = false
		end)
	end
	FrameOverlay.Visible = true
end)

local LbOverlay = mk("Frame", { Size = UDim2.new(1,0,1,0), BackgroundColor3 = Color3.new(0,0,0), BackgroundTransparency = 0.4, Visible = false, ZIndex = 30 }, M)
local LbWin = mk("Frame", { Size = UDim2.new(0,440,0,305), Position = UDim2.new(0.5,0,0.5,0), AnchorPoint = Vector2.new(0.5,0.5), BackgroundColor3 = Color3.fromRGB(16,16,16), ZIndex = 31 }, LbOverlay, 12, Color3.new(1,1,1), 1.5)
mk("TextLabel", { Size = UDim2.new(1,-44,0,34), Position = UDim2.new(0,12,0,0), BackgroundTransparency = 1, Text = "🏆 ГЛОБАЛЬНЫЙ ЛИДЕРБОРД COOLHUB", TextColor3 = Color3.new(1,1,1), Font = Enum.Font.GothamBlack, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 32 }, LbWin)
local lbClose = mk("TextButton", { Size = UDim2.new(0,26,0,26), Position = UDim2.new(1,-32,0,4), Text = "X", Font = Enum.Font.GothamBold, TextSize = 12, BackgroundColor3 = Color3.fromRGB(240,240,240), TextColor3 = Color3.fromRGB(12,12,12), ZIndex = 32 }, LbWin, 7)
bind(lbClose.MouseButton1Click, function() LbOverlay.Visible = false end)
local LbScroll = mk("ScrollingFrame", { Size = UDim2.new(1,-16,1,-42), Position = UDim2.new(0,8,0,38), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(0,0,0,0), ZIndex = 32 }, LbWin)
mk("UIListLayout", { Padding = UDim.new(0,5) }, LbScroll)

local reqFunc = (syn and syn.request) or http_request or request or (http and http.request)
local cloudReady, isFetchingLb = false, false
local function restoreFromFirebase()
	if not reqFunc then return false end
	local ok, res = pcall(function() return reqFunc({ Url = string.format("%s/users/%d.json", FIREBASE_URL, LP.UserId), Method = "GET" }) end)
	if not ok or not res or (res.StatusCode and res.StatusCode >= 400) or not res.Body then return false end
	cloudReady = true
	local dOk, cloud = pcall(function() return HttpService:JSONDecode(res.Body) end)
	if dOk and type(cloud) == "table" then
		local src = (type(cloud.fullStats) == "table") and cloud.fullStats or cloud
		for k, v in pairs(src) do
			if k == "unlocked" and type(v) == "table" then for ak, av in pairs(v) do if av then Stats.unlocked[ak] = true end end
			elseif type(Stats[k]) == "number" and type(v) == "number" and k ~= "bestLbRank" and v > Stats[k] then Stats[k] = v
			elseif type(Stats[k]) == "boolean" and v == true then Stats[k] = true end
		end
		checkAchievements() applyAvatarFrameUI() saveStats()
	end
	return true
end

local function syncFirebase()
	if not reqFunc then return end
	if not cloudReady then restoreFromFirebase() end
	local rInfo, lvl = getRankInfo(Stats.seconds)
	local payload = HttpService:JSONEncode({ userId = LP.UserId, name = LP.Name, rank = rInfo.name, lvl = lvl, seconds = math.floor(Stats.seconds), achs = countUnlocked(), frame = Stats.selectedFrame, fullStats = Stats, updatedAt = os.time() })
	local ok, res = pcall(function() return reqFunc({ Url = string.format("%s/users/%d.json", FIREBASE_URL, LP.UserId), Method = "PATCH", Headers = { ["Content-Type"] = "application/json" }, Body = payload }) end)
	if ok and res and (not res.StatusCode or res.StatusCode < 400) then cloudReady = true end
end

local function clearLb() for _, ch in ipairs(LbScroll:GetChildren()) do if ch:IsA("Frame") or ch:IsA("TextLabel") then ch:Destroy() end end end
local function msgLb(txt) clearLb() mk("TextLabel", { Size = UDim2.new(1,0,0,44), BackgroundTransparency = 1, Text = txt, TextColor3 = Color3.fromRGB(185,185,185), Font = Enum.Font.GothamBold, TextSize = 11, TextWrapped = true, ZIndex = 33 }, LbScroll) end

bind(bLeaderboard.MouseButton1Click, function()
	LbOverlay.Visible = true
	if isFetchingLb or not reqFunc then return end
	isFetchingLb = true; msgLb("Загрузка топа игроков...")
	task.spawn(function()
		syncFirebase()
		local ok, res = pcall(function() return reqFunc({ Url = FIREBASE_URL .. "/users.json", Method = "GET" }) end)
		if not LbOverlay.Visible then isFetchingLb = false; return end
		if not ok or not res or not res.Body or (res.StatusCode and res.StatusCode >= 400) then msgLb("Ошибка сети/DNS. Включите VPN или Частный DNS (dns.google)."); isFetchingLb = false; return end
		local dOk, map = pcall(function() return HttpService:JSONDecode(res.Body) end)
		if not dOk or type(map) ~= "table" then msgLb("Список пуст."); isFetchingLb = false; return end
local list = {}; for _, u in pairs(map) do if type(u) == "table" and u.name then table.insert(list, u) end end
table.sort(list, function(a, b) return (a.seconds or 0) > (b.seconds or 0) end)
for idx, u in ipairs(list) do if u.userId == LP.UserId and idx < Stats.bestLbRank then Stats.bestLbRank = idx; checkAchievements(); saveStats() end end
clearLb()
for pos = 1, math.min(#list, 50) do
local u = list[pos]; local isMe = (u.userId == LP.UserId); local uf = getFrameById(u.frame or "default")
local row = mk("Frame", { Size = UDim2.new(1,0,0,40), BackgroundColor3 = isMe and Color3.fromRGB(40,38,28) or Color3.fromRGB(28,28,28), ZIndex = 33 }, LbScroll, 7, isMe and Color3.fromRGB(255,215,70) or nil)
mk("ImageLabel", { Size = UDim2.new(0,30,0,30), Position = UDim2.new(0,6,0,5), BackgroundColor3 = Color3.fromRGB(40,40,40), Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(u.userId or 1) .. "&w=150&h=150", ZIndex = 34 }, row, 99, uf.c1, 1.5)
local hrs, mins = math.floor((u.seconds or 0) / 3600), math.floor(((u.seconds or 0) % 3600) / 60)
mk("TextLabel", { Size = UDim2.new(1,-44,1,0), Position = UDim2.new(0,42,0,0), BackgroundTransparency = 1, TextColor3 = Color3.new(1,1,1), Font = Enum.Font.GothamSemibold, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 34, Text = string.format("#%d %s | %s (Ур.%d) | %dч %dм | %d/%d", pos, tostring(u.name), tostring(u.rank or "Новичок"), u.lvl or 1, hrs, mins, u.achs or 0, #achList) }, row)
end
isFetchingLb = false
end)
end)
local achHead = mk("TextLabel", { Size = UDim2.new(1,-6,0,22), BackgroundTransparency = 1, Text = "ДОСТИЖЕНИЯ (" .. countUnlocked() .. "/" .. #achList .. ")", TextColor3 = Color3.new(1,1,1), Font = Enum.Font.GothamBlack, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left }, pages[3])
local achCards = {}
for _, a in ipairs(achList) do
local box = mk("Frame", { Size = UDim2.new(1,-6,0,46), BackgroundColor3 = Color3.fromRGB(20,20,20) }, pages[3], 8, Color3.fromRGB(45,45,45))
local t1 = mk("TextLabel", { Size = UDim2.new(1,-70,0,18), Position = UDim2.new(0,10,0,5), BackgroundTransparency = 1, Text = a.name, TextColor3 = Color3.fromRGB(165,165,165), Font = Enum.Font.GothamBold, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left }, box)
local t2 = mk("TextLabel", { Size = UDim2.new(1,-70,0,16), Position = UDim2.new(0,10,0,24), BackgroundTransparency = 1, Text = a.desc, TextColor3 = Color3.fromRGB(130,130,130), Font = Enum.Font.Gotham, TextSize = 9, TextXAlignment = Enum.TextXAlignment.Left }, box)
local st = mk("TextLabel", { Size = UDim2.new(0,56,0,20), Position = UDim2.new(1,-64,0.5,-10), BackgroundTransparency = 1, Text = "0%", TextColor3 = Color3.fromRGB(150,150,150), Font = Enum.Font.GothamBlack, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Right }, box)
table.insert(achCards, { a = a, box = box, t1 = t1, st = st })
end
bind(LP.Idled, function() if Stats.antiAfk then VirtualUser:CaptureController(); VirtualUser:ClickButton2(Vector2.new()) end end)
bind(CloseBtn.MouseButton1Click, function() saveStats(); SG:Destroy() end)
local lastPos, airTime, idleTime, sfothAlive, saveAcc, fbAcc, bulbTick = nil, 0, 0, 0, 0, 0, 0
task.spawn(function() restoreFromFirebase(); syncFirebase() end)
bind(RunService.Heartbeat, function(dt)
Stats.seconds += dt; saveAcc += dt; fbAcc += dt; bulbTick += dt
StrokeGrad.Rotation = (StrokeGrad.Rotation + dt * 65) % 360
avGrad.Rotation = (avGrad.Rotation + dt * 110) % 360
if bulbTick >= 0.45 then
bulbTick = 0
for idx, b in ipairs(bulbs) do
local lit = ((math.floor(os.clock() * 2) + idx) % 2 == 0)
b.BackgroundTransparency = lit and 0 or 0.65
end
end
for _, pt in ipairs(dots) do
local ny = pt.obj.Position.Y.Scale + (pt.spd * dt * activeTheme.dir)
if ny < -0.05 then ny = 1.05 elseif ny > 1.05 then ny = -0.05 end
pt.obj.Position = UDim2.new(pt.obj.Position.X.Scale, 0, ny, 0)
end
local c = LP.Character; local hrp = c and c:FindFirstChild("HumanoidRootPart"); local hum = c and c:FindFirstChildOfClass("Humanoid")
if hrp and hum and hum.Health > 0 then
if lastPos then
local d = (hrp.Position - lastPos).Magnitude
if d > 0.05 and d < 120 then
idleTime = 0
if hum.FloorMaterial == Enum.Material.Air then Stats.flyDist += d else Stats.walkDist += d end
elseif d <= 0.05 then
idleTime += dt; _G.CoolHub_SetMax("maxIdleStreak", idleTime)
end
end
lastPos = hrp.Position
if hum.FloorMaterial == Enum.Material.Air then airTime += dt; _G.CoolHub_SetMax("maxAirStreak", airTime) else airTime = 0 end
if sessionRan.sfoth then sfothAlive += dt; _G.CoolHub_SetMax("maxSfothSurvive", sfothAlive) else sfothAlive = 0 end
else
lastPos, airTime, sfothAlive = nil, 0, 0
end
if saveAcc >= 1 then
saveAcc = 0; checkAchievements()
local rInfo, lvl = getRankInfo(Stats.seconds)
rankLbl.Text = rInfo.name .. " | Ур. " .. lvl; rankLbl.TextColor3 = rInfo.col
timeLbl.Text = string.format("Время: %dч %dм | Запусков: %d", math.floor(Stats.seconds / 3600), math.floor((Stats.seconds % 3600) / 60), Stats.runsTotal)
barFill.Size = UDim2.new(math.clamp((Stats.seconds % 60) / 60, 0.04, 1), 0, 1, 0)
achHead.Text = "ДОСТИЖЕНИЯ (" .. countUnlocked() .. "/" .. #achList .. ")"
for _, item in ipairs(achCards) do
local unl = Stats.unlocked[item.a.key] == true
item.t1.TextColor3 = unl and Color3.fromRGB(255,215,70) or Color3.fromRGB(165,165,165)
item.st.TextColor3 = unl and Color3.fromRGB(115,245,155) or Color3.fromRGB(150,150,150)
item.st.Text = unl and "ГОТОВО" or (math.floor(math.clamp(getAchCur(item.a) / item.a.goal, 0, 1) * 100) .. "%")
end
saveStats()
end
if fbAcc >= 45 then fbAcc = 0; task.spawn(syncFirebase) end
end)
