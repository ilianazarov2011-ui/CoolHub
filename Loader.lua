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
local BASE = "https://githubusercontent.com"
local FIREBASE_URL = "https://firebaseio.com"

local scripts = {
	{ id = "sfoth", name = "Dark SFOTH", desc = "Образы BigJoinRU & 75x, бой, хитбокс и сбор мечей", file = "DarkSFOTH.lua", placeIds = { 114899836055363 } },
	{ id = "aftermath", name = "AFTERMATH", desc = "Автопилот убежища, ремонт, анти-инфекция", file = "Aftermath.lua", placeIds = { 112900328111176, 100915453230971 } },
	{ id = "residence", name = "Residence Massacre", desc = "ESP аномалий, генераторов и яркий свет", file = "Residence.lua", placeIds = { 14437001043, 14896802601, 16667550979, 140260816701736, 14908286297, 124095328182831, 100255403764514 } }
}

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
bind(SG.Destroying, function()
	clearConns(charConns)
	clearConns(conns)
end)

local Themes = {
	default = { label = "🖤 Стандарт", title = "COOLHUB // ULTIMATE LAUNCHER", bg = Color3.fromRGB(11,11,11), header = Color3.fromRGB(20,20,20), side = Color3.fromRGB(16,16,16), accent = Color3.fromRGB(245,245,245), accentText = Color3.fromRGB(10,10,10), stroke1 = Color3.fromRGB(255,255,255), stroke2 = Color3.fromRGB(55,55,55), particle = Color3.fromRGB(220,220,220), snowDown = false },
	halloween = { label = "🎃 Хэллоуин", title = "🎃 COOLHUB // SPOOKY EDITION", bg = Color3.fromRGB(16,11,20), header = Color3.fromRGB(28,17,34), side = Color3.fromRGB(22,14,28), accent = Color3.fromRGB(255,125,25), accentText = Color3.fromRGB(15,10,5), stroke1 = Color3.fromRGB(255,130,30), stroke2 = Color3.fromRGB(145,45,220), particle = Color3.fromRGB(255,145,40), snowDown = false },
	christmas = { label = "🎄 Рождество", title = "🎄 COOLHUB // WINTER EDITION", bg = Color3.fromRGB(10,16,26), header = Color3.fromRGB(16,26,42), side = Color3.fromRGB(13,21,35), accent = Color3.fromRGB(135,220,255), accentText = Color3.fromRGB(10,18,28), stroke1 = Color3.fromRGB(170,235,255), stroke2 = Color3.fromRGB(255,75,95), particle = Color3.fromRGB(235,248,255), snowDown = true },
	valentine = { label = "💖 Валентин", title = "💖 COOLHUB // LOVE EDITION", bg = Color3.fromRGB(22,10,18), header = Color3.fromRGB(36,15,28), side = Color3.fromRGB(28,12,22), accent = Color3.fromRGB(255,115,175), accentText = Color3.fromRGB(25,8,16), stroke1 = Color3.fromRGB(255,135,190), stroke2 = Color3.fromRGB(220,45,105), particle = Color3.fromRGB(255,165,205), snowDown = false }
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
			pcall(function()
				local s = mk("Sound", { SoundId = "rbxassetid://4590662766", Volume = 0.6 }, SG)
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

local MiniBtn = mk("TextButton", { Size = UDim2.new(0,46,0,46), Position = UDim2.new(0,14,0.5,-23), Text = "CH", Font = Enum.Font.GothamBlack, TextSize = 15, BackgroundColor3 = activeTheme.bg, TextColor3 = Color3.new(1,1,1), Visible = false }, SG, 99, activeTheme.accent, 1.6)
local miniStroke = MiniBtn:FindFirstChildOfClass("UIStroke")

local M = mk("Frame", { Size = UDim2.new(0,560,0,380), Position = UDim2.new(0.5,0,0.5,0), AnchorPoint = Vector2.new(0.5,0.5), BackgroundColor3 = activeTheme.bg, ClipsDescendants = true }, SG, 14, Color3.new(1,1,1), 1.8)
local S = M:FindFirstChildOfClass("UIStroke")
local StrokeGrad = mk("UIGradient", { Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, activeTheme.stroke1), ColorSequenceKeypoint.new(0.5, activeTheme.stroke2), ColorSequenceKeypoint.new(1, activeTheme.stroke1) }) }, S)
local baseScale = 1
local cam = workspace.CurrentCamera
if cam and cam.ViewportSize.X < 620 then baseScale = math.clamp(cam.ViewportSize.X / 620, 0.72, 1) end
local UIScale = mk("UIScale", { Scale = baseScale * 0.82 }, M)
tw(UIScale, 0.45, { Scale = baseScale }, Enum.EasingStyle.Back)

local BgParticles = mk("Frame", { Size = UDim2.new(1,0,1,0), BackgroundTransparency = 1, ZIndex = 0 }, M)
local dots = {}
for i = 1, 14 do
	local sz = math.random(2, 4)
	local d = mk("Frame", { Size = UDim2.new(0,sz,0,sz), Position = UDim2.new(math.random(),0,math.random(),0), BackgroundColor3 = activeTheme.particle, BackgroundTransparency = math.random(60,86)/100, BorderSizePixel = 0 }, BgParticles, 99)
	table.insert(dots, { obj = d, spd = math.random(8, 22) / 100 })
end

local H = mk("Frame", { Size = UDim2.new(1,0,0,46), BackgroundColor3 = activeTheme.header, BorderSizePixel = 0 }, M, 14)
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

local isAnimWin = false
local function collapseToMini()
	if not M.Visible or isAnimWin then return end
	isAnimWin = true
	tw(UIScale, 0.22, { Scale = baseScale * 0.7 }, Enum.EasingStyle.Back)
	task.wait(0.22)
	M.Visible, MiniBtn.Visible, MiniBtn.Size = false, true, UDim2.new(0,10,0,10)
	tw(MiniBtn, 0.28, { Size = UDim2.new(0,46,0,46) }, Enum.EasingStyle.Back)
	isAnimWin = false
end

local function expandFromMini()
	if M.Visible or isAnimWin then return end
	isAnimWin = true
	MiniBtn.Visible, M.Visible, UIScale.Scale = false, true, baseScale * 0.8
	tw(UIScale, 0.35, { Scale = baseScale }, Enum.EasingStyle.Back)
	task.wait(0.35)
	isAnimWin = false
end

bind(MinBtn.MouseButton1Click, function() task.spawn(collapseToMini) end)
bind(MiniBtn.MouseButton1Click, function() task.spawn(expandFromMini) end)
bind(UserInputService.InputBegan, function(inp, gp)
	if not gp and inp.KeyCode == Enum.KeyCode.RightShift then task.spawn(M.Visible and collapseToMini or expandFromMini) end
end)

local Sidebar = mk("Frame", { Size = UDim2.new(0,145,1,-62), Position = UDim2.new(0,12,0,54), BackgroundColor3 = activeTheme.side }, M, 10, Color3.fromRGB(48,48,48))
mk("UIListLayout", { Padding = UDim.new(0,6) }, Sidebar)
mk("UIPadding", { PaddingTop = UDim.new(0,10), PaddingLeft = UDim.new(0,8), PaddingRight = UDim.new(0,8) }, Sidebar)

local Content = mk("Frame", { Size = UDim2.new(1,-178,1,-62), Position = UDim2.new(0,166,0,54), BackgroundTransparency = 1 }, M)
local tabs, pages, currentTab, primaryButtons = {}, {}, 1, {}

local function switchTab(idx)
	currentTab = idx
	for j = 1, 3 do
		pages[j].Visible = (j == idx)
		tw(tabs[j], 0.22, {
			BackgroundColor3 = (j == idx) and activeTheme.accent or Color3.fromRGB(24,24,24),
			TextColor3 = (j == idx) and activeTheme.accentText or Color3.fromRGB(215,215,215)
		})
	end
end

for i, title in ipairs({ "Все скрипты", "Утилиты", "Профиль" }) do
	local tb = mk("TextButton", { Size = UDim2.new(1,0,0,36), Text = title, Font = Enum.Font.GothamBold, TextSize = 12 }, Sidebar, 8)
	local pg = mk("ScrollingFrame", { Size = UDim2.new(1,0,1,0), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 4, ScrollBarImageColor3 = activeTheme.accent, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(0,0,0,0) }, Content)
	mk("UIPadding", { PaddingTop = UDim.new(0,2), PaddingLeft = UDim.new(0,2), PaddingRight = UDim.new(0,6) }, pg)
	tabs[i], pages[i] = tb, pg
	bind(tb.MouseButton1Click, function() switchTab(i) end)
end
switchTab(1)
local function applyTheme(key)
	local realKey = (key == "auto") and detectSeasonTheme() or key
	activeTheme = Themes[realKey] or Themes.default
	M.BackgroundColor3, MiniBtn.BackgroundColor3, miniStroke.Color = activeTheme.bg, activeTheme.bg, activeTheme.accent
	H.BackgroundColor3, Sidebar.BackgroundColor3, T.Text = activeTheme.header, activeTheme.side, activeTheme.title
	CloseBtn.BackgroundColor3, CloseBtn.TextColor3 = activeTheme.accent, activeTheme.accentText
	StrokeGrad.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, activeTheme.stroke1), ColorSequenceKeypoint.new(0.5, activeTheme.stroke2), ColorSequenceKeypoint.new(1, activeTheme.stroke1) })
	for _, pt in ipairs(dots) do pt.obj.BackgroundColor3 = activeTheme.particle end
	for _, pg in ipairs(pages) do pg.ScrollBarImageColor3 = activeTheme.accent end
	for _, btn in ipairs(primaryButtons) do if btn and btn.Parent then btn.BackgroundColor3, btn.TextColor3 = activeTheme.accent, activeTheme.accentText end end
	switchTab(currentTab)
end

local saveFile = "CoolHub_SaveV2.json"
local Stats = {
	seconds = 0, runsTotal = 0, runsSfoth = 0, runsAftermath = 0, walkDist = 0, flyDist = 0,
	maxAirStreak = 0, jumps = 0, maxIdleStreak = 0, maxHubPeers = 0, genRepairs = 0,
	maxSwordsLife = 0, maxSfothSurvive = 0, maxKillStreak = 0, hitboxMulti5 = 0,
	bestLbRank = 9999, gotFreeTool = false, nightOwl = false, friday13 = false, dualScript = false,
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
	{ key = "first", name = "🚀 Первый контакт", desc = "Впервые запустить любой скрипт", goal = 1, stat = "runsTotal" },
	{ key = "free_tool", name = "🎁 ЭТО БЕСПЛАТНО?!?!?", desc = "Получить любой тул со стенда в Dark SFOTH", goal = 1, stat = "gotFreeTool" },
	{ key = "sfoth10", name = "⚔️ Гроза арены", desc = "Запустить Dark SFOTH 10 раз", goal = 10, stat = "runsSfoth" },
	{ key = "nah_id_win", name = "😎 Nah, I'd win", desc = "Запустить Dark SFOTH 25 раз", goal = 25, stat = "runsSfoth" },
	{ key = "am10", name = "☣️ Выживший в бункере", desc = "Запустить AFTERMATH 10 раз", goal = 10, stat = "runsAftermath" },
	{ key = "dual", name = "🎭 Двуликий", desc = "Запустить Dark SFOTH и AFTERMATH за одну сессию", goal = 1, stat = "dualScript" },
	{ key = "ludoman", name = "🎰 Лудоман", desc = "Запустить любой скрипт 777 раз", goal = 777, stat = "runsTotal" },
	{ key = "peer1", name = "🤝 Ты мой враг или друг?", desc = "Встретить игрока с активным хабом", goal = 1, stat = "maxHubPeers" },
	{ key = "party10", name = "🎉 Вечеринка", desc = "Встретить 10 игроков с хабом в одной игре", goal = 10, stat = "maxHubPeers" },
	{ key = "party15", name = "🥳 Мега-пати", desc = "Встретить 15 игроков с хабом в одной игре", goal = 15, stat = "maxHubPeers" },
	{ key = "small_run", name = "👟 Маленькая пробежка", desc = "Пройти пешком 50 000 студов", goal = 50000, stat = "walkDist" },
	{ key = "walk1m", name = "🏃 Я не могу остановиться", desc = "Пройти пешком 1 000 000 студов", goal = 1000000, stat = "walkDist" },
	{ key = "air10h", name = "🕊️ Повелитель небес", desc = "Пробыть в воздухе 10 часов подряд", goal = 36000, stat = "maxAirStreak" },
	{ key = "wtf_air", name = "🤯 Что здесь происходит", desc = "Находиться в воздухе 1 000 часов подряд", goal = 3600000, stat = "maxAirStreak" },
	{ key = "fly1t", name = "✈️ Любитель полётов", desc = "Пролететь 1 000 000 000 000 студов", goal = 1e12, stat = "flyDist" },
	{ key = "abyss_fly", name = "🌌 Покоритель бездны", desc = "Пролететь 10 триллионов студов", goal = 1e13, stat = "flyDist" },
	{ key = "jump1k", name = "🐇 Кузнечик", desc = "Совершить 1 000 прыжков", goal = 1000, stat = "jumps" },
	{ key = "kangaroo", name = "🦘 Кенгуру", desc = "Совершить 50 000 прыжков", goal = 50000, stat = "jumps" },
	{ key = "night", name = "🦉 Ночной дозор", desc = "Запустить хаб с 03:00 до 05:00 ночи", goal = 1, stat = "nightOwl" },
	{ key = "friday13", name = "📅 Пятница 13-е", desc = "Запустить CoolHub в пятницу, 13-го числа", goal = 1, stat = "friday13" },
	{ key = "idle30", name = "🗿 Каменная статуя", desc = "Простоять неподвижно 30 минут подряд", goal = 1800, stat = "maxIdleStreak" },
	{ key = "monument", name = "🏛️ Монумент", desc = "Простоять неподвижно 2 часа подряд", goal = 7200, stat = "maxIdleStreak" },
	{ key = "chairs100", name = "🪑 Стулья стульями", desc = "Накопить 100 часов в хабе", goal = 360000, stat = "seconds" },
	{ key = "chair", name = "👑 Абсолютный Стул", desc = "Накопить 99 999 часов в хабе", goal = 99999 * 3600, stat = "seconds" },
	{ key = "generatoring", name = "⚡ Генераторин", desc = "Починить генератор 10 раз в AFTERMATH", goal = 10, stat = "genRepairs" },
	{ key = "engineer50", name = "☣️ Инженер от бога", desc = "Починить генератор 50 раз в AFTERMATH", goal = 50, stat = "genRepairs" },
	{ key = "energy100", name = "🏭 Главный энергетик", desc = "Починить генератор 100 раз в AFTERMATH", goal = 100, stat = "genRepairs" },
	{ key = "blades5", name = "🗡️ Коллекционер клинков", desc = "Подобрать 5 разных мечей за одну жизнь в SFOTH", goal = 5, stat = "maxSwordsLife" },
	{ key = "spartan", name = "🛡️ Спартанец", desc = "Выжить 15 минут без смертей в Dark SFOTH", goal = 900, stat = "maxSfothSurvive" },
	{ key = "berserk", name = "🔥 Берсерк", desc = "Сделать серию из 10 убийств без смертей в SFOTH", goal = 10, stat = "maxKillStreak" },
	{ key = "hitbox5", name = "🌀 Мастер хитбокса", desc = "Поразить 5 противников за 3 секунды в SFOTH", goal = 1, stat = "hitboxMulti5" },
	{ key = "top10", name = "🔟 Десятка лучших", desc = "Попасть в топ-10 глобального лидерборда", goal = 1, fn = function() return (Stats.bestLbRank <= 10) and 1 or 0 end },
	{ key = "top3", name = "🥉 Подиум", desc = "Попасть в топ-3 глобального лидерборда", goal = 1, fn = function() return (Stats.bestLbRank <= 3) and 1 or 0 end },
	{ key = "top1", name = "🥇 Лидер списка", desc = "Занять 1-е место в глобальном лидерборде", goal = 1, fn = function() return (Stats.bestLbRank == 1) and 1 or 0 end },
	{ key = "platinum", name = "🏆 Платина", desc = "Открыть все остальные 34 достижения в хабе", goal = 34, fn = function()
		local c = 0; for k, v in pairs(Stats.unlocked) do if k ~= "platinum" and v then c += 1 end end; return c
	end }
}

local function getAchCur(a)
	if a.fn then return a.fn() end
	local v = Stats[a.stat]
	return (type(v) == "boolean") and (v and 1 or 0) or math.floor(v or 0)
end

local function countUnlocked()
	local c = 0; for _, a in ipairs(achList) do if Stats.unlocked[a.key] then c += 1 end end; return c
end

local function checkAchievements()
	local changed = false
	for _, a in ipairs(achList) do
		if not Stats.unlocked[a.key] and getAchCur(a) >= a.goal then
			Stats.unlocked[a.key], changed = true, true
			showAchievementToast(a.name)
		end
	end
	if changed then saveStats() end
end

local hourNow = tonumber(os.date("%H")) or 12
if hourNow >= 3 and hourNow < 5 then Stats.nightOwl = true end
if tonumber(os.date("%w")) == 5 and tonumber(os.date("%d")) == 13 then Stats.friday13 = true end

local ranks = {
	{ name = "🌱 Новичок", min = 0, max = 3600, col = Color3.fromRGB(185,185,185) },
	{ name = "⚡ Постоялец", min = 3600, max = 36000, col = Color3.fromRGB(115,215,255) },
	{ name = "🔥 Ветеран", min = 36000, max = 180000, col = Color3.fromRGB(255,155,55) },
	{ name = "💎 Мастер CoolHub", min = 180000, max = 360000, col = Color3.fromRGB(185,95,255) },
	{ name = "👑 Абсолютный Стул", min = 360000, max = math.huge, col = Color3.fromRGB(255,215,70) }
}
local function getRankInfo(sec)
	local cur = ranks[1]
	for _, r in ipairs(ranks) do if sec >= r.min then cur = r end end
	return cur, math.floor(sec / 60) + 1
end

local ProfileFrames = {
	{ id = "default", name = "⚪ Стандарт", tag = "", c1 = Color3.fromRGB(90,90,90), c2 = Color3.fromRGB(160,160,160), thick = 1.6, check = function() return true end },
	{ id = "arena", name = "🔥 Арена", tag = "[🔥 АРЕНА]", c1 = Color3.fromRGB(255,70,35), c2 = Color3.fromRGB(255,190,45), thick = 2.4, check = function() return Stats.unlocked.sfoth10 == true end },
	{ id = "bunker", name = "☣️ Бункер", tag = "[☣️ ИНЖЕНЕР]", c1 = Color3.fromRGB(45,235,110), c2 = Color3.fromRGB(20,130,65), thick = 2.4, check = function() return Stats.unlocked.generatoring == true end },
	{ id = "hakari", name = "🎰 Джекпот Хакари", tag = "[🎰 777 JACKPOT]", c1 = Color3.fromRGB(50,255,130), c2 = Color3.fromRGB(255,220,40), thick = 2.8, sparks = true, check = function() return Stats.unlocked.ludoman == true end },
	{ id = "gold", name = "👑 Золото", tag = "[👑 ЭЛИТА]", c1 = Color3.fromRGB(255,215,65), c2 = Color3.fromRGB(255,250,180), thick = 2.5, check = function() return countUnlocked() >= 20 end },
	{ id = "neon", name = "🌌 Неон Топ-3", tag = "[🌌 ТОП-3]", c1 = Color3.fromRGB(165,70,255), c2 = Color3.fromRGB(55,220,255), thick = 2.6, check = function() return Stats.unlocked.top3 == true end },
	{ id = "platinum", name = "🏆 Платина", tag = "[🏆 ПЛАТИНА]", c1 = Color3.fromRGB(255,255,255), c2 = Color3.fromRGB(255,215,70), thick = 3.0, check = function() return Stats.unlocked.platinum == true end }
}
local function getFrameById(fid)
	for _, fr in ipairs(ProfileFrames) do if fr.id == fid then return fr end end
	return ProfileFrames[1]
end

local function addStatValue(key, val, isMax)
	if Stats[key] == nil then return end
	if type(Stats[key]) == "boolean" then Stats[key] = true
	elseif isMax then if val > Stats[key] then Stats[key] = val end
	else Stats[key] += (val or 1) end
	checkAchievements() saveStats()
end
if type(getgenv) == "function" then getgenv().CoolHub_AddStat = addStatValue end
_G.CoolHub_AddStat = addStatValue

local Overlay = mk("Frame", { Size = UDim2.new(1,0,1,0), BackgroundColor3 = Color3.new(0,0,0), BackgroundTransparency = 1, Visible = false, ZIndex = 20 }, M)
local Modal = mk("Frame", { Size = UDim2.new(0,340,0,195), Position = UDim2.new(0.5,0,0.5,0), AnchorPoint = Vector2.new(0.5,0.5), BackgroundColor3 = Color3.fromRGB(18,18,18), ZIndex = 21 }, Overlay, 12, Color3.fromRGB(245,245,245), 1.5)
local mScale = mk("UIScale", { Scale = 0.8 }, Modal)
local mIcon = mk("ImageLabel", { Size = UDim2.new(0,56,0,56), Position = UDim2.new(0,16,0,16), BackgroundColor3 = Color3.fromRGB(30,30,30), ZIndex = 22 }, Modal, 10)
local mTitle = mk("TextLabel", { Size = UDim2.new(1,-92,0,24), Position = UDim2.new(0,82,0,16), BackgroundTransparency = 1, TextColor3 = Color3.new(1,1,1), Font = Enum.Font.GothamBlack, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 22 }, Modal)
mk("TextLabel", { Size = UDim2.new(1,-92,0,36), Position = UDim2.new(0,82,0,40), BackgroundTransparency = 1, TextColor3 = Color3.fromRGB(185,185,185), Font = Enum.Font.Gotham, TextSize = 11, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, Text = "Вы точно хотите запустить этот скрипт?", ZIndex = 22 }, Modal)
local mDesc = mk("TextLabel", { Size = UDim2.new(1,-32,0,36), Position = UDim2.new(0,16,0,84), BackgroundTransparency = 1, TextColor3 = Color3.fromRGB(150,150,150), Font = Enum.Font.Gotham, TextSize = 11, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 22 }, Modal)
local btnNo = mk("TextButton", { Size = UDim2.new(0.44,0,0,36), Position = UDim2.new(0.04,0,1,-48), Text = "НЕТ (ОТМЕНА)", Font = Enum.Font.GothamBold, TextSize = 11, BackgroundColor3 = Color3.fromRGB(32,32,32), TextColor3 = Color3.fromRGB(235,235,235), ZIndex = 22 }, Modal, 8)
local btnYes = mk("TextButton", { Size = UDim2.new(0.44,0,0,36), Position = UDim2.new(0.52,0,1,-48), Text = "ДА, ЗАПУСТИТЬ", Font = Enum.Font.GothamBlack, TextSize = 11, BackgroundColor3 = activeTheme.accent, TextColor3 = activeTheme.accentText, ZIndex = 22 }, Modal, 8)
table.insert(primaryButtons, btnYes)

local pendingScript, isLoading, iconCache, sessionRan = nil, false, {}, {}
local function closeModal()
	tw(mScale, 0.16, { Scale = 0.8 }) tw(Overlay, 0.16, { BackgroundTransparency = 1 })
	task.wait(0.16) Overlay.Visible, pendingScript = false, nil
end

local function applyGameIcon(imgLabel, placeIds)
	local id = placeIds and placeIds[1] or 0
	if id <= 0 then return end
	if iconCache[id] then imgLabel.Image = iconCache[id] return end
	task.spawn(function()
		local ok, info = pcall(function() return MarketplaceService:GetProductInfo(id) end)
		if ok and info and info.IconImageAssetId and info.IconImageAssetId > 0 then
			iconCache[id] = "rbxassetid://" .. tostring(info.IconImageAssetId)
			if imgLabel.Parent then imgLabel.Image = iconCache[id] end
		end
	end)
end

local function askConfirm(item)
	if isLoading then return end
	pendingScript, mTitle.Text, mDesc.Text, btnYes.Text = item, item.name, item.desc, "ДА, ЗАПУСТИТЬ"
	applyGameIcon(mIcon, item.placeIds)
	Overlay.Visible, mScale.Scale = true, 0.8
	tw(Overlay, 0.2, { BackgroundTransparency = 0.42 }) tw(mScale, 0.28, { Scale = 1 }, Enum.EasingStyle.Back)
end

 local function fetchScriptCode(fileName)
	local stamp = tostring(math.floor(os.time() / 60))
	local urls = {
		BASE .. fileName .. "?t=" .. stamp,
		"https://jsdelivr.net" .. fileName .. "?t=" .. stamp,
		"https://jsdelivr.net" .. fileName .. "?t=" .. stamp
	}
	local lastErr = "Нет ответа от сервера"
	local rFn = (syn and syn.request) or http_request or request or (http and http.request)
	for _, u in ipairs(urls) do
		local ok1, res1 = pcall(function() return game:HttpGet(u) end)
		if ok1 and type(res1) == "string" and #res1 > 20 and not string.find(res1, "404: Not Found", 1, true) then
			return res1
		end
		lastErr = tostring(res1)

		if rFn then
			local ok2, res2 = pcall(function() return rFn({ Url = u, Method = "GET" }) end)
			if ok2 and res2 and type(res2.Body) == "string" and #res2.Body > 20 and not string.find(res2.Body, "404: Not Found", 1, true) then
				return res2.Body
			end
		end
	end
	error(lastErr)
end

bind(btnYes.MouseButton1Click, function()
	if not pendingScript or isLoading then return end
	local item = pendingScript
	isLoading, btnYes.Text = true, "ЗАГРУЗКА..."
	task.spawn(function()
		local ok, err = pcall(function()
			local code = fetchScriptCode(item.file)
			local fn, cErr = loadstring(code)
			if not fn then error(cErr) end
			fn()
		end)
		if ok then
			Stats.runsTotal += 1; sessionRan[item.id] = true
			if item.id == "sfoth" then Stats.runsSfoth += 1 elseif item.id == "aftermath" then Stats.runsAftermath += 1 end
			if sessionRan.sfoth and sessionRan.aftermath then Stats.dualScript = true end
			checkAchievements() saveStats()
			isLoading = false; closeModal(); collapseToMini()
		else
			btnYes.Text = "ОШИБКА СЕТИ/DNS"; warn("[CoolHub] " .. tostring(err))
			task.wait(1.6); isLoading = false; closeModal()
		end
	end)
end)
mk("UIGridLayout", { CellSize = UDim2.new(0.485,0,0,78), CellPadding = UDim2.new(0.03,0,0,10), SortOrder = Enum.SortOrder.LayoutOrder }, pages[1])
for idx, item in ipairs(scripts) do
	local isRec = table.find(item.placeIds, game.PlaceId) ~= nil
	local card = mk("TextButton", { LayoutOrder = isRec and 0 or idx, Text = "", BackgroundColor3 = isRec and activeTheme.accent or Color3.fromRGB(22,22,22) }, pages[1], 10, isRec and Color3.new(1,1,1) or Color3.fromRGB(65,65,65))
	if isRec then table.insert(primaryButtons, card) end
	local ico = mk("ImageLabel", { Size = UDim2.new(0,52,0,52), Position = UDim2.new(0,10,0.5,-26), BackgroundColor3 = Color3.fromRGB(34,34,34) }, card, 8)
	applyGameIcon(ico, item.placeIds)
	mk("TextLabel", { Size = UDim2.new(1,-74,0,22), Position = UDim2.new(0,70,0,10), Text = isRec and ("★ " .. item.name) or item.name, Font = Enum.Font.GothamBlack, TextSize = 12, TextColor3 = isRec and activeTheme.accentText or Color3.fromRGB(245,245,245), BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, card)
	mk("TextLabel", { Size = UDim2.new(1,-74,0,34), Position = UDim2.new(0,70,0,34), Text = item.desc, Font = Enum.Font.Gotham, TextSize = 10, TextWrapped = true, TextColor3 = isRec and Color3.fromRGB(45,45,45) or Color3.fromRGB(155,155,155), BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top }, card)
	bind(card.MouseButton1Click, function() askConfirm(item) end)
end

mk("UIListLayout", { Padding = UDim.new(0,8) }, pages[2])
local function utilBtn(txt, primary)
	local b = mk("TextButton", { Size = UDim2.new(1,0,0,36), Text = txt, Font = Enum.Font.GothamBold, TextSize = 11, BackgroundColor3 = primary and activeTheme.accent or Color3.fromRGB(22,22,22), TextColor3 = primary and activeTheme.accentText or Color3.fromRGB(240,240,240) }, pages[2], 8, primary and Color3.new(1,1,1) or Color3.fromRGB(65,65,65))
	if primary then table.insert(primaryButtons, b) end
	return b
end

local bAfk = utilBtn(Stats.antiAfk and "🛡️ Anti-AFK (Не кикает за АФК): ВКЛ" or "🛡️ Anti-AFK (Не кикает за АФК): ВЫКЛ", true)
local initKey = themeKeys[themeModeIdx]
local bTheme = utilBtn((initKey == "auto") and ("🎨 Тема оформления: Авто (" .. activeTheme.label .. ")") or ("🎨 Тема оформления: " .. activeTheme.label))
local bBeacon = utilBtn(Stats.beacon and "📡 Сигнал CoolHub для игроков рядом: ВКЛ" or "📡 Сигнал CoolHub для игроков рядом: ВЫКЛ")
local bReload = utilBtn("🔄 Перезагрузить лаунчер (Обновить с GitHub)")
local bCopy = utilBtn("📋 Скопировать PlaceId (" .. tostring(game.PlaceId) .. ")")
local bRejoin = utilBtn("🚪 Перезайти на этот сервер (Rejoin)")
local bHop = utilBtn("🌐 Сменить сервер (Server Hop)")
local bDump = utilBtn("🔍 Сделать дамп карты (В буфер обмена)")

bind(LP.Idled, function() if Stats.antiAfk then pcall(function() VirtualUser:CaptureController() VirtualUser:ClickButton2(Vector2.new()) end) end end)
bind(bAfk.MouseButton1Click, function() Stats.antiAfk = not Stats.antiAfk; saveStats(); bAfk.Text = Stats.antiAfk and "🛡️ Anti-AFK (Не кикает за АФК): ВКЛ" or "🛡️ Anti-AFK (Не кикает за АФК): ВЫКЛ" end)
bind(bTheme.MouseButton1Click, function()
	themeModeIdx = (themeModeIdx % #themeKeys) + 1; Stats.themeIdx = themeModeIdx; saveStats()
	local k = themeKeys[themeModeIdx]; applyTheme(k)
	bTheme.Text = (k == "auto") and ("🎨 Тема оформления: Авто (" .. activeTheme.label .. ")") or ("🎨 Тема оформления: " .. activeTheme.label)
end)

local function applyBeacon(char)
	if not Stats.beacon or not char then return end
	local r = char:FindFirstChild("HumanoidRootPart") or char:WaitForChild("HumanoidRootPart", 5)
	if r and not r:FindFirstChild("BM75") then mk("Sound", { Name = "BM75", Volume = 0 }, r) end
end
bind(bBeacon.MouseButton1Click, function()
	Stats.beacon = not Stats.beacon; saveStats()
	bBeacon.Text = Stats.beacon and "📡 Сигнал CoolHub для игроков рядом: ВКЛ" or "📡 Сигнал CoolHub для игроков рядом: ВЫКЛ"
	if Stats.beacon then applyBeacon(LP.Character) else local r = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart"); if r and r:FindFirstChild("BM75") then r.BM75:Destroy() end end
end)

bind(bReload.MouseButton1Click, function()
	bReload.Text = "Обновление..."; saveStats()
	task.spawn(function()
		local ok, code = pcall(function() return fetchScriptCode("Loader.lua") end)
		local fn = ok and type(code) == "string" and loadstring(code)
		if fn then SG:Destroy() fn() return end
		if bReload.Parent then bReload.Text = "Ошибка загрузки!"; task.wait(1.5); if bReload.Parent then bReload.Text = "🔄 Перезагрузить лаунчер (Обновить с GitHub)" end end
	end)
end)

bind(bCopy.MouseButton1Click, function()
	if setclipboard then setclipboard(tostring(game.PlaceId)); bCopy.Text = "PlaceId скопирован!"; task.wait(1.2); if bCopy.Parent then bCopy.Text = "📋 Скопировать PlaceId (" .. tostring(game.PlaceId) .. ")" end end
end)
bind(bRejoin.MouseButton1Click, function() saveStats() TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LP) end)

bind(bHop.MouseButton1Click, function()
	bHop.Text = "Поиск сервера..."
	task.spawn(function()
		local url = string.format("https://roblox.com", game.PlaceId)
		local ok, data = pcall(function() return HttpService:JSONDecode(game:HttpGet(url)) end)
		if ok and data and type(data.data) == "table" then
			local valid = {}
			for _, srv in ipairs(data.data) do
				if srv.id ~= game.JobId and (srv.playing or 0) < (srv.maxPlayers or 0) then table.insert(valid, srv.id) end
			end
			if #valid > 0 then saveStats() TeleportService:TeleportToPlaceInstance(game.PlaceId, valid[math.random(1, #valid)], LP) return end
		end
		if bHop.Parent then bHop.Text = "Другой сервер не найден"; task.wait(1.5); if bHop.Parent then bHop.Text = "🌐 Сменить сервер (Server Hop)" end end
	end)
end)
local ignoreDump = {
	Pines = true, Bushes = true, Grass = true, SnowClouds = true, RainClouds = true,
	Tiles = true, Fence = true, Wall = true, Roof = true, Rock = true,
	Table = true, Chair = true, OfficeChair = true, Plant = true, Pole = true,
	Painting = true, BookShelf = true, TallDrawer = true, WoodPile = true,
	Pine = true, LowPine = true, SmallPine = true, TallPine = true, SuperTallPine = true
}

bind(bDump.MouseButton1Click, function()
	bDump.Text = "Сканирование карты..."
	task.spawn(function()
		local out = { "=== COOLHUB SMART DUMP (" .. tostring(game.PlaceId) .. ") ===" }
		local function scan(root, label, maxD)
			table.insert(out, "\n--- " .. label .. " ---")
			local function walk(obj, d, pref)
				if d > maxD or #out > 650 then return end
				local seen = {}
				for _, ch in ipairs(obj:GetChildren()) do
					local nm, cls = ch.Name, ch.ClassName
					if not ignoreDump[nm] and not string.find(nm, "Wall", 1, true) and not string.find(nm, "Roof", 1, true) then
						local isKey = ch:IsA("Folder") or ch:IsA("Model") or ch:IsA("Tool") or ch:IsA("RemoteEvent") or ch:IsA("RemoteFunction") or ch:IsA("ClickDetector") or ch:IsA("ProximityPrompt") or ch:IsA("TouchTransmitter") or ch:IsA("ValueBase")
						if isKey and not Players:GetPlayerFromCharacter(ch) then
							seen[nm] = (seen[nm] or 0) + 1
							if seen[nm] <= 3 then
								table.insert(out, pref .. nm .. " [" .. cls .. "]")
								walk(ch, d + 1, pref .. "  ")
							elseif seen[nm] == 4 then
								table.insert(out, pref .. "... (и ещё копии: " .. nm .. ")")
							end
						end
					end
				end
			end
			walk(root, 1, "")
		end
		scan(workspace, "WORKSPACE", 3) scan(game:GetService("ReplicatedStorage"), "REPLICATED STORAGE", 4) scan(game:GetService("Lighting"), "LIGHTING", 2)
		local res = table.concat(out, "\n")
		if setclipboard then setclipboard(res) bDump.Text = "✅ Умный дамп скопирован (" .. #out .. " стр.)!" else warn(res) bDump.Text = "⚠️ Выведено в консоль (F9)" end
		task.wait(1.8); if bDump.Parent then bDump.Text = "🔍 Сделать дамп карты (В буфер обмена)" end
	end)
end)

mk("UIListLayout", { Padding = UDim.new(0,8), SortOrder = Enum.SortOrder.LayoutOrder }, pages[3])
local pCard = mk("Frame", { LayoutOrder = 1, Size = UDim2.new(1,0,0,86), BackgroundColor3 = Color3.fromRGB(20,20,20) }, pages[3], 10, Color3.fromRGB(60,60,60))
local avHolder = mk("Frame", { Size = UDim2.new(0,60,0,60), Position = UDim2.new(0,11,0,13), BackgroundTransparency = 1 }, pCard)
local av = mk("ImageButton", { Size = UDim2.new(1,0,1,0), BackgroundColor3 = Color3.fromRGB(32,32,32), AutoButtonColor = false, Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(LP.UserId) .. "&w=150&h=150" }, avHolder, 99, Color3.new(1,1,1), 2)
local avStroke = av:FindFirstChildOfClass("UIStroke")
local avGrad = mk("UIGradient", {}, avStroke)

local gameName = "Загрузка..."
local pInfo = mk("TextLabel", { Size = UDim2.new(1,-86,0,50), Position = UDim2.new(0,80,0,7), BackgroundTransparency = 1, TextColor3 = Color3.fromRGB(240,240,240), Font = Enum.Font.GothamSemibold, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true }, pCard)
local bFrame = mk("TextButton", { Size = UDim2.new(1,-88,0,20), Position = UDim2.new(0,80,0,59), BackgroundColor3 = Color3.fromRGB(30,30,30), TextColor3 = Color3.fromRGB(235,235,235), Font = Enum.Font.GothamBold, TextSize = 10 }, pCard, 6)

local function applyAvatarFrameUI()
	local fr = getFrameById(Stats.selectedFrame)
	if not fr.check() then fr = ProfileFrames[1]; Stats.selectedFrame = fr.id end
	avStroke.Thickness = fr.thick
	avGrad.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, fr.c1), ColorSequenceKeypoint.new(0.5, fr.c2), ColorSequenceKeypoint.new(1, fr.c1) })
	bFrame.Text = "🖼️ Рамка: " .. fr.name .. " (сменить)"
	pInfo.Text = string.format("Игрок: %s%s\nИгра: %s\nPlaceId: %d", LP.Name, (fr.tag ~= "") and (" " .. fr.tag) or "", gameName, game.PlaceId)
end

task.spawn(function()
	local ok, info = pcall(function() return MarketplaceService:GetProductInfo(game.PlaceId) end)
	gameName = (ok and info and info.Name) or "Неизвестная игра"; applyAvatarFrameUI()
end)

local function cycleAvatarFrame()
	local curIdx = 1; for i, fr in ipairs(ProfileFrames) do if fr.id == Stats.selectedFrame then curIdx = i break end end
	for step = 1, #ProfileFrames do
		local cand = ProfileFrames[((curIdx + step - 1) % #ProfileFrames) + 1]
		if cand.check() then Stats.selectedFrame = cand.id; applyAvatarFrameUI(); saveStats(); return end
	end
end
bind(bFrame.MouseButton1Click, cycleAvatarFrame) bind(av.MouseButton1Click, cycleAvatarFrame) applyAvatarFrameUI()

local function spawnHakariSpark()
	if not avHolder.Parent then return end
	local sz, ang, r1 = math.random(2,4), math.rad(math.random(0,359)), math.random(40,48)
	local sp = mk("Frame", { Size = UDim2.new(0,sz,0,sz), AnchorPoint = Vector2.new(0.5,0.5), Position = UDim2.new(0.5,math.cos(ang)*30,0.5,math.sin(ang)*30), BackgroundColor3 = (math.random(1,2)==1) and Color3.fromRGB(55,255,135) or Color3.fromRGB(255,220,50), BorderSizePixel = 0, ZIndex = 6 }, avHolder)
	tw(sp, 0.45, { Position = UDim2.new(0.5,math.cos(ang)*r1,0.5,math.sin(ang)*r1), BackgroundTransparency = 1, Size = UDim2.new(0,1,0,1) })
	Debris:AddItem(sp, 0.48)
end
local rCard = mk("Frame", { LayoutOrder = 2, Size = UDim2.new(1,0,0,92), BackgroundColor3 = Color3.fromRGB(20,20,20) }, pages[3], 10, Color3.fromRGB(60,60,60))
local rankTitle = mk("TextLabel", { Size = UDim2.new(1,-24,0,22), Position = UDim2.new(0,12,0,8), BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left }, rCard)
local timeStats = mk("TextLabel", { Size = UDim2.new(1,-24,0,16), Position = UDim2.new(0,12,0,32), BackgroundTransparency = 1, TextColor3 = Color3.fromRGB(185,185,185), Font = Enum.Font.Gotham, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left }, rCard)
local barBg = mk("Frame", { Size = UDim2.new(1,-24,0,10), Position = UDim2.new(0,12,0,54), BackgroundColor3 = Color3.fromRGB(35,35,35) }, rCard, 99)
local barFill = mk("Frame", { Size = UDim2.new(0,0,1,0), BackgroundColor3 = activeTheme.accent }, barBg, 99)
local nextRankLbl = mk("TextLabel", { Size = UDim2.new(1,-24,0,16), Position = UDim2.new(0,12,0,69), BackgroundTransparency = 1, TextColor3 = Color3.fromRGB(130,130,130), Font = Enum.Font.Gotham, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left }, rCard)

local bLeaderboard = mk("TextButton", { LayoutOrder = 3, Size = UDim2.new(1,0,0,36), Text = "🌍 Глобальный Лидерборд пользователей CoolHub", Font = Enum.Font.GothamBlack, TextSize = 11, BackgroundColor3 = activeTheme.accent, TextColor3 = activeTheme.accentText }, pages[3], 8)
table.insert(primaryButtons, bLeaderboard)

local LbOverlay = mk("Frame", { Size = UDim2.new(1,0,1,0), BackgroundColor3 = Color3.new(0,0,0), BackgroundTransparency = 0.35, Visible = false, ZIndex = 30 }, M)
local LbBox = mk("Frame", { Size = UDim2.new(0,440,0,310), Position = UDim2.new(0.5,0,0.5,0), AnchorPoint = Vector2.new(0.5,0.5), BackgroundColor3 = Color3.fromRGB(16,16,16), ZIndex = 31 }, LbOverlay, 12, Color3.fromRGB(245,245,245))
mk("TextLabel", { Size = UDim2.new(1,-50,0,36), Position = UDim2.new(0,14,0,4), BackgroundTransparency = 1, Text = "🌍 ГЛОБАЛЬНЫЙ ТОП COOLHUB", TextColor3 = Color3.new(1,1,1), Font = Enum.Font.GothamBlack, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 32 }, LbBox)
local bLbClose = mk("TextButton", { Size = UDim2.new(0,28,0,28), Position = UDim2.new(1,-36,0,8), Text = "X", Font = Enum.Font.GothamBold, TextSize = 12, BackgroundColor3 = Color3.fromRGB(35,35,35), TextColor3 = Color3.new(1,1,1), ZIndex = 32 }, LbBox, 7)
bind(bLbClose.MouseButton1Click, function() LbOverlay.Visible = false end)
local LbScroll = mk("ScrollingFrame", { Size = UDim2.new(1,-24,1,-50), Position = UDim2.new(0,12,0,42), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 4, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(0,0,0,0), ZIndex = 32 }, LbBox)
mk("UIListLayout", { Padding = UDim.new(0,6) }, LbScroll)

local reqFunc = (syn and syn.request) or http_request or request or (http and http.request)
local cloudReady, isFetchingLb = false, false
local function isFirebaseConfigured() return reqFunc and FIREBASE_URL ~= "https://firebaseio.com" end

local function restoreFromFirebase()
	if not isFirebaseConfigured() then return end
	local ok, res = pcall(function() return reqFunc({ Url = string.format("%s/users/%d.json", FIREBASE_URL, LP.UserId), Method = "GET" }) end)
	if not ok or not res or not res.Body then return end
	cloudReady = true
	local dOk, cloud = pcall(function() return HttpService:JSONDecode(res.Body) end)
	if not dOk or type(cloud) ~= "table" then return end
	local src = (type(cloud.fullStats) == "table") and cloud.fullStats or cloud
	for k, v in pairs(src) do
		if k == "unlocked" and type(v) == "table" then for ak, avVal in pairs(v) do if avVal == true then Stats.unlocked[ak] = true end end
		elseif k == "selectedFrame" and type(v) == "string" and Stats.selectedFrame == "default" then Stats.selectedFrame = v
		elseif type(Stats[k]) == "number" and type(v) == "number" then if k == "bestLbRank" then if v > 0 and v < Stats.bestLbRank then Stats.bestLbRank = v end elseif v > Stats[k] then Stats[k] = v end
		elseif type(Stats[k]) == "boolean" and v == true then Stats[k] = true end
	end
	checkAchievements() applyAvatarFrameUI() saveStats()
end

local function syncFirebase()
	if not isFirebaseConfigured() or not cloudReady then return end
	local rInfo, lvl = getRankInfo(Stats.seconds)
	local payload = HttpService:JSONEncode({ userId = LP.UserId, name = LP.Name, rank = rInfo.name, lvl = lvl, seconds = math.floor(Stats.seconds), achs = countUnlocked(), frame = Stats.selectedFrame, fullStats = Stats, updatedAt = os.time() })
	pcall(function() reqFunc({ Url = string.format("%s/users/%d.json", FIREBASE_URL, LP.UserId), Method = "PATCH", Headers = { ["Content-Type"] = "application/json" }, Body = payload }) end)
end

local function clearLbRows() for _, ch in ipairs(LbScroll:GetChildren()) do if ch:IsA("Frame") or ch:IsA("TextLabel") then ch:Destroy() end end end
local function showLbMsg(msg) clearLbRows() mk("TextLabel", { Size = UDim2.new(1,0,0,44), BackgroundTransparency = 1, Text = msg, TextColor3 = Color3.fromRGB(185,185,185), Font = Enum.Font.GothamBold, TextSize = 11, ZIndex = 33 }, LbScroll) end

bind(bLeaderboard.MouseButton1Click, function()
	LbOverlay.Visible = true
	if isFetchingLb then return end
	if not isFirebaseConfigured() then showLbMsg("⚠️ Укажите ссылку FIREBASE_URL в начале скрипта.") return end
	isFetchingLb = true; showLbMsg("Загрузка и синхронизация облака...")
	task.spawn(function()
		syncFirebase()
		local ok, res = pcall(function() return reqFunc({ Url = FIREBASE_URL .. "/users.json", Method = "GET" }) end)
		if not LbOverlay.Visible then isFetchingLb = false; return end
		if not ok or not res or not res.Body then showLbMsg("❌ Ошибка загрузки данных.") isFetchingLb = false; return end
		local dOk, usersMap = pcall(function() return HttpService:JSONDecode(res.Body) end)
		if not dOk or type(usersMap) ~= "table" then showLbMsg("Список игроков пока пуст.") isFetchingLb = false; return end
		local list = {}; for _, u in pairs(usersMap) do if type(u) == "table" and u.name then table.insert(list, u) end end
		table.sort(list, function(a, b) return (a.seconds or 0) > (b.seconds or 0) end)
		for idx, u in ipairs(list) do if u.userId == LP.UserId and idx < Stats.bestLbRank then Stats.bestLbRank = idx; checkAchievements(); saveStats() end end
		clearLbRows()
		for pos = 1, math.min(#list, 50) do
			local u = list[pos]; local isMe = (u.userId == LP.UserId); local uFrame = getFrameById(u.frame or "default")
			local row = mk("Frame", { Size = UDim2.new(1,0,0,42), BackgroundColor3 = isMe and Color3.fromRGB(40,38,28) or Color3.fromRGB(28,28,28), ZIndex = 33 }, LbScroll, 7, isMe and Color3.fromRGB(255,215,70) or nil)
			mk("ImageLabel", { Size = UDim2.new(0,32,0,32), Position = UDim2.new(0,6,0,5), BackgroundColor3 = Color3.fromRGB(40,40,40), Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(u.userId or 1) .. "&w=150&h=150", ZIndex = 34 }, row, 99, uFrame.c1, 1.6)
			local hrs, mins = math.floor((u.seconds or 0) / 3600), math.floor(((u.seconds or 0) % 3600) / 60)
			mk("TextLabel", { Size = UDim2.new(1,-48,1,0), Position = UDim2.new(0,44,0,0), BackgroundTransparency = 1, TextColor3 = Color3.new(1,1,1), Font = Enum.Font.GothamSemibold, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 34, Text = string.format("#%d  %s | %s (Ур.%d) | %dч %dм | 🏆 %d/%d", pos, tostring(u.name), tostring(u.rank or "Новичок"), u.lvl or 1, hrs, mins, u.achs or 0, #achList) }, row)
		end
		isFetchingLb = false
	end)
end)
local achHeadBox = mk("Frame", { LayoutOrder = 4, Size = UDim2.new(1,0,0,28), BackgroundColor3 = Color3.fromRGB(28,28,28) }, pages[3], 7)
local achHeader = mk("TextLabel", { Size = UDim2.new(1,-110,1,0), Position = UDim2.new(0,8,0,0), BackgroundTransparency = 1, TextColor3 = Color3.fromRGB(255,215,70), Font = Enum.Font.GothamBlack, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left }, achHeadBox)
local fModes, fNames, fIdx = { "all", "locked", "done" }, { all = "Все", locked = "В процессе", done = "Открытые" }, 1
local bFilter = mk("TextButton", { Size = UDim2.new(0,98,0,20), Position = UDim2.new(1,-102,0.5,-10), BackgroundColor3 = Color3.fromRGB(40,40,40), TextColor3 = Color3.fromRGB(235,235,235), Font = Enum.Font.GothamBold, TextSize = 10, Text = "Фильтр: Все" }, achHeadBox, 6)

local achCards = {}
for i, a in ipairs(achList) do
	local box = mk("Frame", { LayoutOrder = 4 + i, Size = UDim2.new(1,0,0,48), BackgroundColor3 = Color3.fromRGB(18,18,18) }, pages[3], 8, Color3.fromRGB(50,50,50))
	local t1 = mk("TextLabel", { Size = UDim2.new(1,-16,0,18), Position = UDim2.new(0,8,0,5), BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left }, box)
	local t2 = mk("TextLabel", { Size = UDim2.new(1,-16,0,16), Position = UDim2.new(0,8,0,25), BackgroundTransparency = 1, Font = Enum.Font.Gotham, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left }, box)
	achCards[a.key] = { box = box, st = box:FindFirstChildOfClass("UIStroke"), t1 = t1, t2 = t2, data = a, idx = i }
end

local function refreshProfileUI()
	local curRank, lvl = getRankInfo(Stats.seconds)
	rankTitle.Text, rankTitle.TextColor3, barFill.BackgroundColor3 = string.format("%s  [Ур. %d]", curRank.name, lvl), curRank.col, curRank.col
	local hrs, mins, secs = math.floor(Stats.seconds / 3600), math.floor((Stats.seconds % 3600) / 60), math.floor(Stats.seconds % 60)
	timeStats.Text = string.format("Время в CoolHub: %d ч %d мин %d сек", hrs, mins, secs)
	if curRank.max < math.huge then
		tw(barFill, 0.25, { Size = UDim2.new(math.clamp((Stats.seconds - curRank.min) / (curRank.max - curRank.min), 0.03, 1), 0, 1, 0) })
		local leftMin = math.ceil((curRank.max - Stats.seconds) / 60)
		nextRankLbl.Text = (leftMin > 120) and string.format("До следующего звания: ~%d ч", math.ceil(leftMin / 60)) or string.format("До следующего звания: ~%d мин", leftMin)
	else barFill.Size = UDim2.new(1,0,1,0); nextRankLbl.Text = "Абсолютный титул достигнут: СТУЛ!" end
	local mode = fModes[fIdx]
	for _, it in pairs(achCards) do
		local isDone = Stats.unlocked[it.data.key] == true
		it.box.LayoutOrder = isDone and (100 + it.idx) or (4 + it.idx)
		it.box.Visible = (mode == "all") or (mode == "locked" and not isDone) or (mode == "done" and isDone)
		it.box.BackgroundColor3 = isDone and Color3.fromRGB(44,38,18) or Color3.fromRGB(18,18,18)
		it.st.Color = isDone and Color3.fromRGB(255,215,70) or Color3.fromRGB(50,50,50)
		it.st.Thickness = isDone and 1.6 or 1
		it.t1.Text = (isDone and "✅ " or "🔒 ") .. it.data.name
		it.t1.TextColor3 = isDone and Color3.fromRGB(255,225,85) or Color3.fromRGB(215,215,215)
		if isDone then it.t2.TextColor3, it.t2.Text = Color3.fromRGB(235,205,115), it.data.desc .. "  ★ [ВЫПОЛНЕНО]"
		else
			local curVal = math.min(getAchCur(it.data), it.data.goal)
			it.t2.TextColor3 = Color3.fromRGB(145,145,145)
			it.t2.Text = string.format("%s (%d%% • %s / %s)", it.data.desc, math.floor((curVal / math.max(it.data.goal, 1)) * 100), fmtNum(curVal), fmtNum(it.data.goal))
		end
	end
	achHeader.Text = string.format("🏆 ДОСТИЖЕНИЯ (%d / %d)", countUnlocked(), #achList)
	applyAvatarFrameUI()
end

bind(bFilter.MouseButton1Click, function() fIdx = (fIdx % #fModes) + 1; bFilter.Text = "Фильтр: " .. fNames[fModes[fIdx]]; refreshProfileUI() end)
bind(CloseBtn.MouseButton1Click, function() saveStats() task.spawn(syncFirebase) tw(UIScale, 0.2, { Scale = 0.05 }) task.wait(0.2) SG:Destroy() end)

local sfothAliveTime, lifeTools, lastPos, airStreak, idleStreak = 0, {}, nil, 0, 0
local function checkFreeTool(tool)
	if game.PlaceId == 114899836055363 and tool:IsA("Tool") and tool.Name ~= "ClassicSword" then
		Stats.gotFreeTool, lifeTools[tool.Name] = true, true
		local cnt = 0; for _ in pairs(lifeTools) do cnt += 1 end
		if cnt > Stats.maxSwordsLife then Stats.maxSwordsLife = cnt end
		checkAchievements()
	end
end

local function hookChar(c)
	clearConns(charConns)
	lastPos, airStreak, idleStreak, sfothAliveTime = nil, 0, 0, 0; table.clear(lifeTools)
	if not c then return end
	applyBeacon(c)
	local bp = LP:FindFirstChild("Backpack") or LP:WaitForChild("Backpack", 5)
	if bp then bind(bp.ChildAdded, checkFreeTool, charConns) end
	local hum = c:WaitForChild("Humanoid", 5)
	if hum then bind(hum.Jumping, function(act) if act then Stats.jumps += 1; checkAchievements() end end, charConns) end
	bind(c.ChildAdded, checkFreeTool, charConns)
end

if LP.Character then task.spawn(hookChar, LP.Character) end
bind(LP.CharacterAdded, hookChar)
checkAchievements() refreshProfileUI()
task.spawn(function() restoreFromFirebase() syncFirebase() end)

local sparkT, logicT, saveT, uiT, peerT, fbT = 0, 0, 0, 0, 0, 0
bind(RunService.RenderStepped, function(dt)
	if not SG.Parent or not M.Visible then return end
	StrokeGrad.Rotation = (StrokeGrad.Rotation + dt * 65) % 360
	avGrad.Rotation = (avGrad.Rotation + dt * 110) % 360
	for _, pt in ipairs(dots) do
		local dir = activeTheme.snowDown and 1 or -1
		local ny = pt.obj.Position.Y.Scale + dir * pt.spd * dt
		if ny < -0.05 then ny = 1.05 elseif ny > 1.05 then ny = -0.05 end
		pt.obj.Position = UDim2.new(pt.obj.Position.X.Scale, 0, ny, 0)
	end
	if pages[3].Visible and getFrameById(Stats.selectedFrame).sparks then
		sparkT += dt; if sparkT >= 0.16 then sparkT = 0; spawnHakariSpark() end
	end
end)

bind(RunService.Heartbeat, function(dt)
	if not SG.Parent then return end
	Stats.seconds += dt; logicT += dt
	if logicT >= 0.25 then
		local step = logicT; logicT = 0
		local c = LP.Character; local r = c and c:FindFirstChild("HumanoidRootPart"); local h = c and c:FindFirstChildOfClass("Humanoid")
		if r and h and h.Health > 0 then
			if game.PlaceId == 114899836055363 then sfothAliveTime += step; if sfothAliveTime > Stats.maxSfothSurvive then Stats.maxSfothSurvive = sfothAliveTime end end
			local pos = r.Position
			if lastPos then
				local dist = (pos - lastPos).Magnitude
				if dist < 250 then
					if h.FloorMaterial == Enum.Material.Air or h.PlatformStand then Stats.flyDist += dist; airStreak += step; if airStreak > Stats.maxAirStreak then Stats.maxAirStreak = airStreak end
					else Stats.walkDist += dist; airStreak = 0 end
				end
				if dist < 0.05 then idleStreak += step; if idleStreak > Stats.maxIdleStreak then Stats.maxIdleStreak = idleStreak end else idleStreak = 0 end
			end
			lastPos = pos
		else lastPos, airStreak, idleStreak = nil, 0, 0 end
	end
	peerT += dt
	if peerT >= 3 then
		peerT = 0; local peers = 0
		for _, pl in ipairs(Players:GetPlayers()) do
			if pl ~= LP and pl.Character then
				local pc = pl.Character; local pr = pc:FindFirstChild("HumanoidRootPart")
				if pc:FindFirstChild("HL") or (pr and (pr:FindFirstChild("KS") or pr:FindFirstChild("BM75"))) then peers += 1 end
			end
		end
		if peers > Stats.maxHubPeers then Stats.maxHubPeers = peers end
	end
	uiT += dt; if uiT >= 1 then uiT = 0; checkAchievements(); if M.Visible and pages[3].Visible then refreshProfileUI() end end
	saveT += dt; if saveT >= 6 then saveT = 0; saveStats() end
	fbT += dt; if fbT >= 45 and cloudReady then fbT = 0; task.spawn(syncFirebase) end
end)

print("[CoolHub] Успешно загружен!")
