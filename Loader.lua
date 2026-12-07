-- COOLHUB // ULTIMATE LAUNCHER
local CONFIG = {
	repo = "ilianazarov2011-ui/CoolHub",
	branch = "main",
	firebase = "https://very-cool-946a4-default-rtdb.firebaseio.com",
	toggleKey = Enum.KeyCode.RightShift,
	collapseOnLaunch = true,
	syncInterval = 60,
}

local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local VirtualUser = game:GetService("VirtualUser")
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Debris = game:GetService("Debris")

local LP = Players.LocalPlayer
local REQUEST_FN = (syn and syn.request) or http_request or request or (http and http.request)
local compile = loadstring or load

local conns, charConns = {}, {}
local function bind(sig, fn, list)
	local c = sig:Connect(fn)
	table.insert(list or conns, c)
	return c
end
local function clearConns(list)
	for _, c in ipairs(list) do if c.Connected then pcall(function() c:Disconnect() end) end end
	table.clear(list)
end

local guiParent = (type(gethui) == "function" and gethui()) or CoreGui
if not pcall(function() return guiParent.Name end) then guiParent = LP:WaitForChild("PlayerGui") end
if guiParent:FindFirstChild("CoolHub_Loader") then guiParent.CoolHub_Loader:Destroy() end

local allBtnStrokes = {}
local function mk(cls, props, parent, rad, strokeCol, strokeThick, isBtnStroke)
	local o = Instance.new(cls)
	for k, v in pairs(props or {}) do o[k] = v end
	if rad then Instance.new("UICorner", o).CornerRadius = UDim.new(0, rad) end
	if strokeCol then
		local st = Instance.new("UIStroke", o)
		st.Color = strokeCol
		st.Thickness = strokeThick or 1
		if isBtnStroke then table.insert(allBtnStrokes, st) end
	end
	if parent then o.Parent = parent end
	return o
end
local function tw(obj, t, props, style)
	local a = TweenService:Create(obj, TweenInfo.new(t, style or Enum.EasingStyle.Quint, Enum.EasingDirection.Out), props)
	a:Play()
	return a
end
local function viewport()
	local cam = workspace.CurrentCamera
	return cam and cam.ViewportSize or Vector2.new(1280, 720)
end

--=============================================================
-- Сеть
--=============================================================
local function looksLikeCode(s)
	if type(s) ~= "string" or #s < 30 then return false end
	local head = string.lower(string.sub(s, 1, 220))
	if string.find(head, "<!doctype", 1, true) or string.find(head, "<html", 1, true) then return false end
	if string.find(s, "404: Not Found", 1, true) then return false end
	return true
end

local function httpGet(url)
	local ok, body = pcall(function() return game:HttpGet(url) end)
	if ok and looksLikeCode(body) then return body end
	if REQUEST_FN then
		local ok2, res = pcall(function()
			return REQUEST_FN({ Url = url, Method = "GET", Headers = { ["Cache-Control"] = "no-cache", ["Pragma"] = "no-cache" } })
		end)
		local b = ok2 and res and (res.Body or res.body)
		if looksLikeCode(b) then return b end
	end
	return nil
end

local function getRepoFile(fileName)
	local path = CONFIG.repo .. "@" .. CONFIG.branch .. "/" .. fileName
	local raw = CONFIG.repo .. "/" .. CONFIG.branch .. "/" .. fileName
	local bust = "?nocache=" .. tostring(math.floor(os.clock() * 1000000)) .. tostring(math.random(1000, 9999))
	local urls = {
		"https://raw.githubusercontent.com/" .. raw .. bust,
		"https://cdn.jsdelivr.net/gh/" .. path .. bust,
		"https://fastly.jsdelivr.net/gh/" .. path .. bust,
		"https://gcore.jsdelivr.net/gh/" .. path .. bust,
		"https://testingcf.jsdelivr.net/gh/" .. path .. bust,
	}
	for _, u in ipairs(urls) do
		local body = httpGet(u)
		if body then return body end
	end
	error("Не удалось загрузить " .. fileName .. " (все зеркала недоступны)")
end

local function httpGetJson(url)
	local done, body = false, nil
	task.spawn(function()
		if REQUEST_FN then
			local ok, res = pcall(function() return REQUEST_FN({ Url = url, Method = "GET" }) end)
			if ok and res and res.Body and (not res.StatusCode or res.StatusCode < 400) then body = res.Body end
		end
		if not body then
			local ok2, b = pcall(function() return game:HttpGet(url) end)
			if ok2 and type(b) == "string" and #b > 0 then body = b end
		end
		done = true
	end)
	local t = 0
	while not done and t < 7 do task.wait(0.15) t += 0.15 end
	return body
end

--=============================================================
-- Темы
--=============================================================
local Themes = {
	default   = { title = "COOLHUB // ULTIMATE LAUNCHER", accent = Color3.fromRGB(245,245,245), accentText = Color3.fromRGB(10,10,10), stroke1 = Color3.fromRGB(255,255,255), stroke2 = Color3.fromRGB(255,255,255), btnNeon = Color3.fromRGB(235,235,235), particle = Color3.fromRGB(230,230,230), dir = -1, border = Color3.fromRGB(255,255,255) },
	newyear   = { title = "🎄 COOLHUB // WINTER EDITION", accent = Color3.fromRGB(125,220,255), accentText = Color3.fromRGB(10,16,24), stroke1 = Color3.fromRGB(255,45,65), stroke2 = Color3.fromRGB(255,255,255), btnNeon = Color3.fromRGB(140,225,255), particle = Color3.fromRGB(255,255,255), dir = -1, border = Color3.fromRGB(125,220,255) },
	halloween = { title = "🎃 COOLHUB // HALLOWEEN", accent = Color3.fromRGB(255,140,40), accentText = Color3.fromRGB(18,10,4), stroke1 = Color3.fromRGB(255,140,40), stroke2 = Color3.fromRGB(150,70,255), btnNeon = Color3.fromRGB(255,165,70), particle = Color3.fromRGB(255,150,60), dir = 1, border = Color3.fromRGB(255,140,40) },
	valentine = { title = "💗 COOLHUB // VALENTINE", accent = Color3.fromRGB(255,120,175), accentText = Color3.fromRGB(22,8,14), stroke1 = Color3.fromRGB(255,105,160), stroke2 = Color3.fromRGB(255,210,230), btnNeon = Color3.fromRGB(255,140,190), particle = Color3.fromRGB(255,160,200), dir = -1, border = Color3.fromRGB(255,120,175) },
	summer    = { title = "🌊 COOLHUB // SUMMER", accent = Color3.fromRGB(80,225,235), accentText = Color3.fromRGB(6,20,24), stroke1 = Color3.fromRGB(70,225,235), stroke2 = Color3.fromRGB(255,240,140), btnNeon = Color3.fromRGB(110,235,245), particle = Color3.fromRGB(180,250,255), dir = -1, border = Color3.fromRGB(80,225,235) },
	neon      = { title = "🟣 COOLHUB // NEON", accent = Color3.fromRGB(190,110,255), accentText = Color3.fromRGB(14,6,22), stroke1 = Color3.fromRGB(190,110,255), stroke2 = Color3.fromRGB(90,240,255), btnNeon = Color3.fromRGB(200,130,255), particle = Color3.fromRGB(190,130,255), dir = 1, border = Color3.fromRGB(190,110,255) },
}
local themeKeys = { "default", "newyear", "halloween", "valentine", "summer", "neon" }

local function detectSeasonTheme()
	local m = tonumber(os.date("%m")) or 1
	if m == 12 or m == 1 then return "newyear" end
	if m == 10 then return "halloween" end
	if m == 2 then return "valentine" end
	if m == 6 or m == 7 or m == 8 then return "summer" end
	return "default"
end

local activeTheme = Themes.default
local getRankInfo, countUnlocked, checkAchievements

--=============================================================
-- Статистика
--=============================================================
local saveFile = "CoolHub_SaveV2.json"
local Stats = {
	seconds = 0, runsTotal = 0, runsSfoth = 0, runsAftermath = 0,
	walkDist = 0, flyDist = 0, maxAirStreak = 0, maxIdleStreak = 0, maxHubPeers = 0,
	genRepairs = 0, maxSwordsLife = 0, maxSfothSurvive = 0, maxKillStreak = 0, hitboxMulti5 = 0,
	usedGojo = 0, usedBigJoin = 0, gotFreeTool = 0,
	utilClicks = 0, dumpsMade = 0, themeChanges = 0,
	bestLbRank = 9999, selectedFrame = "default", theme = "auto",
	antiAfk = true, sounds = true, beacon = false,
	dualScript = false, nightOwl = false, friday13 = false, holidayGuest = false,
	unlocked = {},
}
local StatsDefault = {}
for k, v in pairs(Stats) do if k ~= "unlocked" then StatsDefault[k] = v end end

local function saveStats()
	pcall(function()
		if not writefile then return end
		local copy = {}
		for k, v in pairs(Stats) do if k ~= "unlocked" then copy[k] = v end end
		copy.unlocked = Stats.unlocked
		writefile(saveFile, HttpService:JSONEncode(copy))
	end)
end

local function loadStats()
	pcall(function()
		if not (isfile and readfile and isfile(saveFile)) then return end
		local d = HttpService:JSONDecode(readfile(saveFile))
		if type(d) ~= "table" then return end
		for k, v in pairs(StatsDefault) do if type(d[k]) == type(v) then Stats[k] = d[k] end end
		if type(d.unlocked) == "table" then
			for k, v in pairs(d.unlocked) do if v then Stats.unlocked[k] = true end end
		end
	end)
end
loadStats()

local hrNow, wdNow, mdNow = tonumber(os.date("%H")) or 12, tonumber(os.date("%w")) or 1, tonumber(os.date("%d")) or 1
if hrNow >= 3 and hrNow < 5 then Stats.nightOwl = true end
if wdNow == 5 and mdNow == 13 then Stats.friday13 = true end
if detectSeasonTheme() ~= "default" then Stats.holidayGuest = true end

local cloudReady, lastPayload = false, ""

local function restoreFromFirebase()
	local raw = httpGetJson(string.format("%s/users/%d.json", CONFIG.firebase, LP.UserId))
	if not raw then return false end
	cloudReady = true
	local dOk, cloud = pcall(function() return HttpService:JSONDecode(raw) end)
	if dOk and type(cloud) == "table" then
		local src = (type(cloud.fullStats) == "table") and cloud.fullStats or cloud
		for k, v in pairs(src) do
			if k == "unlocked" and type(v) == "table" then
				for ak, av in pairs(v) do if av then Stats.unlocked[ak] = true end end
			elseif type(Stats[k]) == "number" and type(v) == "number" and k ~= "bestLbRank" and v > Stats[k] then
				Stats[k] = v
			elseif type(Stats[k]) == "boolean" and v == true then
				Stats[k] = true
			end
		end
	end
	return true
end

local function syncFirebase()
	if not REQUEST_FN then return end
	if not cloudReady then restoreFromFirebase() end
	local rInfo = getRankInfo(Stats.seconds)
	local payload = HttpService:JSONEncode({
		userId = LP.UserId, name = LP.Name, rank = rInfo.name, lvl = rInfo.lvl,
		seconds = math.floor(Stats.seconds), achs = countUnlocked(),
		frame = Stats.selectedFrame, fullStats = Stats, updatedAt = os.time(),
	})
	if payload == lastPayload then return end
	lastPayload = payload
	local ok, res = pcall(function()
		return REQUEST_FN({
			Url = string.format("%s/users/%d.json", CONFIG.firebase, LP.UserId),
			Method = "PATCH",
			Headers = { ["Content-Type"] = "application/json" },
			Body = payload,
		})
	end)
	if ok and res and (not res.StatusCode or res.StatusCode < 400) then cloudReady = true end
end

--=============================================================
-- Ранги
--=============================================================
local Ranks = {
	{ name = "🌱 Новичок", min = 0, col = Color3.fromRGB(165,165,165) },
	{ name = "⚡ Постоялец", min = 3600, col = Color3.fromRGB(95,215,255) },
	{ name = "🔥 Ветеран", min = 36000, col = Color3.fromRGB(255,145,60) },
	{ name = "💎 Мастер", min = 180000, col = Color3.fromRGB(195,90,255) },
	{ name = "🏆 Легенда", min = 900000, col = Color3.fromRGB(255,215,70) },
	{ name = "👑 СТУЛ", min = 3600000, col = Color3.fromRGB(255,120,25) },
}
function getRankInfo(sec)
	for i, r in ipairs(Ranks) do
		local nx = Ranks[i + 1]
		if not nx or sec < nx.min then
			return { name = r.name, col = r.col, lvl = i, min = r.min, max = nx and nx.min or math.huge }
		end
	end
	local l = Ranks[#Ranks]
	return { name = l.name, col = l.col, lvl = #Ranks, min = l.min, max = math.huge }
end
local function rankProgress(sec)
	local r = getRankInfo(sec)
	if r.max == math.huge then return 1 end
	return math.clamp((sec - r.min) / (r.max - r.min), 0, 1)
end

--=============================================================
-- Достижения
--=============================================================
local achList = {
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
	{ key = "util5", name = "🛠️ Исследователь утилит", desc = "Использовать утилиты хаба 5 раз", goal = 5, stat = "utilClicks" },
	{ key = "util25", name = "🧰 Мастер инструментов", desc = "Использовать утилиты хаба 25 раз", goal = 25, stat = "utilClicks" },
	{ key = "dump1", name = "🗺️ Картограф", desc = "Сделать 1 умный дамп карты", goal = 1, stat = "dumpsMade" },
	{ key = "dump10", name = "📚 Архивариус", desc = "Сделать 10 умных дампов карт", goal = 10, stat = "dumpsMade" },
	{ key = "theme5", name = "🎨 Смена стиля", desc = "Переключить тему оформления 5 раз", goal = 5, stat = "themeChanges" },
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
	{ key = "plat", name = "👑 АБСОЛЮТНАЯ ПЛАТИНА", desc = "Открыть все остальные достижения хаба", goal = 86, stat = "achCount" },
}
achList[#achList].goal = #achList - 1

function countUnlocked()
	local n = 0
	for _, a in ipairs(achList) do if Stats.unlocked[a.key] then n = n + 1 end end
	return n
end
local function getAchCur(a)
	if a.stat == "achCount" then return countUnlocked() end
	local v = Stats[a.stat]
	if type(v) == "boolean" then return v and 1 or 0 end
	return tonumber(v) or 0
end
local function achProgress(a)
	local cur = getAchCur(a)
	if a.inv then return (cur > 0 and cur < 9999) and math.clamp(a.goal / cur, 0, 1) or 0 end
	return math.clamp(cur / a.goal, 0, 1)
end

--=============================================================
-- Рамки
--=============================================================
local ProfileFrames = {
	{ id = "default", name = "⚪ Стандарт", tag = "", c1 = Color3.fromRGB(240,240,240), c2 = Color3.fromRGB(130,130,130), thick = 2, check = function() return true end },
	{ id = "rookie", name = "🌱 Росток (15 мин)", tag = "[🌱 РОСТОК]", c1 = Color3.fromRGB(95,235,140), c2 = Color3.fromRGB(35,145,80), thick = 2.4, check = function() return Stats.unlocked.t15m == true end },
	{ id = "regular", name = "⚡ Постоялец (1 час)", tag = "[⚡ ПОСТОЯЛЕЦ]", c1 = Color3.fromRGB(80,210,255), c2 = Color3.fromRGB(30,115,220), thick = 2.6, check = function() return Stats.unlocked.t1h == true end },
	{ id = "veteran", name = "🔥 Ветеран (12 часов)", tag = "[🔥 ВЕТЕРАН]", c1 = Color3.fromRGB(255,155,45), c2 = Color3.fromRGB(215,50,35), thick = 2.8, sparks = true, check = function() return Stats.unlocked.t12h == true end },
	{ id = "master", name = "💎 Мастер (50 часов)", tag = "[💎 МАСТЕР]", c1 = Color3.fromRGB(195,90,255), c2 = Color3.fromRGB(95,45,210), thick = 3.0, sparks = true, check = function() return Stats.unlocked.t50h == true end },
	{ id = "frost", name = "❄️ Ледяной Кристалл", tag = "[❄️ МОРОЗ]", c1 = Color3.fromRGB(185,245,255), c2 = Color3.fromRGB(65,165,255), thick = 3.0, sparks = true, check = function() return Stats.unlocked.holiday == true end },
	{ id = "love", name = "💖 Амур", tag = "[💖 LOVE]", c1 = Color3.fromRGB(255,120,185), c2 = Color3.fromRGB(220,35,95), thick = 3.0, sparks = true, check = function() return Stats.unlocked.ach50 == true end },
	{ id = "berserk", name = "🔥 Берсерк (10 киллов)", tag = "[🔥 БЕРСЕРК]", c1 = Color3.fromRGB(255,75,45), c2 = Color3.fromRGB(130,15,15), thick = 3.0, sparks = true, check = function() return Stats.unlocked.ks10 == true end },
	{ id = "spartan", name = "🛡️ Спартанец (15 мин)", tag = "[🛡️ СПАРТА]", c1 = Color3.fromRGB(255,205,75), c2 = Color3.fromRGB(165,105,25), thick = 2.8, check = function() return Stats.unlocked.spartan == true end },
	{ id = "hitbox", name = "🌀 Мастер Хитбокса", tag = "[🌀 ХИТБОКС]", c1 = Color3.fromRGB(55,245,215), c2 = Color3.fromRGB(125,65,255), thick = 3.0, sparks = true, check = function() return Stats.unlocked.hb5 == true end },
	{ id = "gen", name = "⚡ Генераторин (10 рем.)", tag = "[⚡ ТОК]", c1 = Color3.fromRGB(255,235,65), c2 = Color3.fromRGB(45,165,255), thick = 2.8, check = function() return Stats.unlocked.gen10 == true end },
	{ id = "eng", name = "🏭 Главный Энергетик", tag = "[🏭 ЭНЕРГИЯ]", c1 = Color3.fromRGB(70,255,165), c2 = Color3.fromRGB(20,145,95), thick = 3.0, sparks = true, check = function() return Stats.unlocked.gen100 == true end },
	{ id = "gojo", name = "🤞 Nah, I'd win (Годжо)", tag = "[🤞 БЕСКОНЕЧНОСТЬ]", c1 = Color3.fromRGB(125,240,255), c2 = Color3.fromRGB(40,85,255), thick = 3.2, sparks = true, fx = "infinity", sub = "Nah, I'd win", check = function() return Stats.unlocked.nahwin == true or Stats.unlocked.gojo == true end },
	{ id = "bigjoin", name = "👑 BigJoinRU (Легенда)", tag = "[👑 BIGJOINRU]", c1 = Color3.fromRGB(255,225,85), c2 = Color3.fromRGB(255,50,75), thick = 3.4, sparks = true, check = function() return Stats.unlocked.bigjoin == true or LP.Name == "BigJoinRU" end },
	{ id = "hakari", name = "🎰 Джекпот Хакари", tag = "[🎰 777 JACKPOT]", c1 = Color3.fromRGB(45,255,125), c2 = Color3.fromRGB(255,215,50), thick = 3.2, sparks = true, fx = "jackpot", sub = "777 JACKPOT", check = function() return Stats.unlocked.ludoman == true end },
	{ id = "top3", name = "🥉 Подиум Лидерборда", tag = "[🥉 ТОП-3]", c1 = Color3.fromRGB(255,195,90), c2 = Color3.fromRGB(195,115,45), thick = 3.0, check = function() return Stats.unlocked.top3 == true end },
	{ id = "top1", name = "🥇 Король Лидерборда", tag = "[🥇 ТОП-1]", c1 = Color3.fromRGB(255,235,85), c2 = Color3.fromRGB(255,155,20), thick = 3.4, sparks = true, fx = "crown", check = function() return Stats.unlocked.top1 == true end },
	{ id = "chair", name = "👑 Абсолютный Стул", tag = "[👑 АБСОЛЮТНЫЙ СТУЛ]", c1 = Color3.fromRGB(255,230,75), c2 = Color3.fromRGB(255,120,25), thick = 3.4, sparks = true, check = function() return Stats.unlocked.chair == true end },
	{ id = "platinum", name = "💎 АБСОЛЮТНАЯ ПЛАТИНА", tag = "[💎 ПЛАТИНА]", c1 = Color3.fromRGB(185,105,255), c2 = Color3.fromRGB(18,12,28), thick = 3.5, sparks = true, fx = "void", sub = "purple / black", check = function() return Stats.unlocked.plat == true end },
}
local function getFrameById(id)
	for _, fr in ipairs(ProfileFrames) do if fr.id == id then return fr end end
	return ProfileFrames[1]
end

--=============================================================
-- GUI
--=============================================================
local SG = mk("ScreenGui", { Name = "CoolHub_Loader", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 10000 }, guiParent)
bind(SG.Destroying, function() clearConns(charConns) clearConns(conns) end)

local Toast = mk("Frame", { Size = UDim2.new(0.62,0,0,74), Position = UDim2.new(0.5,0,0,-100), AnchorPoint = Vector2.new(0.5,0), BackgroundColor3 = Color3.fromRGB(9,9,11), Visible = false, ZIndex = 100 }, SG, 10, Color3.fromRGB(85,85,95), 1)
mk("Frame", { Size = UDim2.new(0,4,1,-12), Position = UDim2.new(0,5,0,6), BackgroundColor3 = Color3.fromRGB(255,200,60), BorderSizePixel = 0, ZIndex = 101 }, Toast, 99)
mk("TextLabel", { Size = UDim2.new(1,-26,0,16), Position = UDim2.new(0,14,0,8), BackgroundTransparency = 1, Text = "🏆 ДОСТИЖЕНИЕ ОТКРЫТО", TextColor3 = Color3.fromRGB(145,145,155), Font = Enum.Font.GothamBold, TextSize = 9, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 101 }, Toast)
local ToastName = mk("TextLabel", { Size = UDim2.new(1,-26,0,36), Position = UDim2.new(0,14,0,25), BackgroundTransparency = 1, Text = "", TextColor3 = Color3.fromRGB(255,215,90), Font = Enum.Font.GothamBlack, TextSize = 13, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextStrokeTransparency = 0.35, TextStrokeColor3 = Color3.new(0,0,0), ZIndex = 101 }, Toast)

local toastQueue, toastBusy = {}, false
local function toast(text)
	table.insert(toastQueue, text)
	if toastBusy then return end
	toastBusy = true
	task.spawn(function()
		while #toastQueue > 0 do
			local t = table.remove(toastQueue, 1)
			if SG.Parent then
				ToastName.Text = t
				Toast.Visible = true
				Toast.Position = UDim2.new(0.5,0,0,-100)
				if Stats.sounds then pcall(function()
					local s = mk("Sound", { SoundId = "rbxassetid://4590662766", Volume = 0.5 }, SG)
					s:Play()
					Debris:AddItem(s, 2)
				end) end
				tw(Toast, 0.3, { Position = UDim2.new(0.5,0,0,14) }, Enum.EasingStyle.Back)
				task.wait(2.6)
				tw(Toast, 0.25, { Position = UDim2.new(0.5,0,0,-100) })
				task.wait(0.3)
				Toast.Visible = false
			end
			task.wait(0.1)
		end
		toastBusy = false
	end)
end

local MiniBtn = mk("TextButton", { Size = UDim2.new(0,46,0,46), Position = UDim2.new(0,14,0.5,-23), Text = "CH", Font = Enum.Font.GothamBlack, TextSize = 15, BackgroundColor3 = Color3.fromRGB(11,11,11), TextColor3 = Color3.new(1,1,1), Visible = false }, SG, 99, Color3.fromRGB(235,235,235), 1.8, true)

local TOP_INSET, BOTTOM_GAP = 34, 12
local M = mk("Frame", { Size = UDim2.new(0,565,0,385), Position = UDim2.new(0.5,0,0.5,0), AnchorPoint = Vector2.new(0.5,0.5), BackgroundColor3 = Color3.fromRGB(11,11,11), ClipsDescendants = true }, SG, 14)
local Border = mk("Frame", { Size = UDim2.new(1,-2,1,-2), Position = UDim2.new(0,1,0,1), BackgroundTransparency = 1, ZIndex = 10 }, M, 13, Color3.new(1,1,1), 1.5)
local S = Border:FindFirstChildOfClass("UIStroke")
S.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
local StrokeGrad = mk("UIGradient", { Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, activeTheme.stroke1),
	ColorSequenceKeypoint.new(0.25, activeTheme.stroke2),
	ColorSequenceKeypoint.new(0.5, activeTheme.stroke1),
	ColorSequenceKeypoint.new(0.75, activeTheme.stroke2),
	ColorSequenceKeypoint.new(1, activeTheme.stroke1),
}) }, S)

local UIScale = mk("UIScale", { Scale = 1 }, M)
local function clampToViewport()
	local vp, sz = viewport(), M.AbsoluteSize
	local ap = M.AnchorPoint
	local minX = 8 + sz.X * ap.X
	local maxX = math.max(minX, vp.X - 8 - sz.X * (1 - ap.X))
	local minY = TOP_INSET + sz.Y * ap.Y
	local maxY = math.max(minY, vp.Y - 8 - sz.Y * (1 - ap.Y))
	local pos = M.AbsolutePosition
	M.Position = UDim2.fromOffset(math.clamp(pos.X, minX, maxX), math.clamp(pos.Y, minY, maxY))
end
local function computeScale()
	local vp = viewport()
	UIScale.Scale = math.clamp(math.min((vp.X - 24) / 565, (vp.Y - TOP_INSET - BOTTOM_GAP) / 385), 0.45, 1)
	task.defer(function() if M.Parent then clampToViewport() end end)
end
computeScale()
if workspace.CurrentCamera then bind(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"), computeScale) end

local H = mk("Frame", { Size = UDim2.new(1,0,0,44), BackgroundColor3 = Color3.fromRGB(20,20,20), BorderSizePixel = 0, ZIndex = 5 }, M, 14)
local T = mk("TextLabel", { Size = UDim2.new(1,-100,1,0), Position = UDim2.new(0,14,0,0), BackgroundTransparency = 1, Text = activeTheme.title, TextColor3 = Color3.new(1,1,1), Font = Enum.Font.GothamBlack, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 6 }, H)

local drag, dIn, dStart, dragAbs
bind(H.InputBegan, function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
		drag = true dStart = i.Position dragAbs = M.AbsolutePosition
	end
end)
bind(H.InputChanged, function(i) if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then dIn = i end end)
bind(UserInputService.InputChanged, function(i)
	if not drag or i ~= dIn then return end
	local d = i.Position - dStart
	M.Position = UDim2.fromOffset(dragAbs.X + d.X, dragAbs.Y + d.Y)
end)
bind(UserInputService.InputEnded, function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
		drag = false
		clampToViewport()
	end
end)

local CloseBtn = mk("TextButton", { Size = UDim2.new(0,28,0,28), Position = UDim2.new(1,-70,0,8), Text = "X", Font = Enum.Font.GothamBold, TextSize = 13, BackgroundColor3 = activeTheme.accent, TextColor3 = activeTheme.accentText, ZIndex = 7 }, H, 7)
local MinBtn = mk("TextButton", { Size = UDim2.new(0,28,0,28), Position = UDim2.new(1,-36,0,8), Text = "—", Font = Enum.Font.GothamBold, TextSize = 13, BackgroundColor3 = Color3.fromRGB(240,240,240), TextColor3 = Color3.fromRGB(12,12,12), ZIndex = 7 }, H, 7)

local BgParticles = mk("Frame", { Size = UDim2.new(1,0,1,0), BackgroundTransparency = 1, ZIndex = 1 }, M)
local dots = {}
for _ = 1, 16 do
	local sz = math.random(2, 4)
	local d = mk("Frame", { Size = UDim2.new(0,sz,0,sz), Position = UDim2.new(math.random(),0,math.random(),0), BackgroundColor3 = activeTheme.particle, BackgroundTransparency = math.random(55,85)/100, BorderSizePixel = 0, ZIndex = 1 }, BgParticles, 99)
	table.insert(dots, { obj = d, spd = math.random(8, 22) / 100 })
end

local Body = mk("Frame", { Size = UDim2.new(1,0,1,-44), Position = UDim2.new(0,0,0,44), BackgroundTransparency = 1, ZIndex = 2 }, M)
local Sidebar = mk("Frame", { Size = UDim2.new(0,132,1,-16), Position = UDim2.new(0,10,0,8), BackgroundColor3 = Color3.fromRGB(16,16,16), ZIndex = 2 }, Body, 10)
mk("UIListLayout", { Padding = UDim.new(0,5) }, Sidebar)
local spad = mk("UIPadding", {}, Sidebar)
spad.PaddingTop = UDim.new(0,7) spad.PaddingLeft = UDim.new(0,6) spad.PaddingRight = UDim.new(0,6)
local Content = mk("Frame", { Size = UDim2.new(1,-154,1,-16), Position = UDim2.new(0,150,0,8), BackgroundTransparency = 1, ZIndex = 2 }, Body)

local navBtns, pages = {}, {}
local currentTab = 1
local function switchTab(idx)
	currentTab = idx
	for i, b in ipairs(navBtns) do
		b.BackgroundColor3 = (i == idx) and activeTheme.accent or Color3.fromRGB(22,22,22)
		b.TextColor3 = (i == idx) and activeTheme.accentText or Color3.fromRGB(205,205,205)
	end
	for i, pg in ipairs(pages) do pg.Visible = (i == idx) end
end
for i, name in ipairs({ "🚀 Скрипты", "🛠️ Утилиты", "👤 Профиль", "ℹ️ О хабе" }) do
	local b = mk("TextButton", { Size = UDim2.new(1,-14,0,34), Text = name, Font = Enum.Font.GothamBold, TextSize = 11, BackgroundColor3 = (i == 1) and activeTheme.accent or Color3.fromRGB(22,22,22), TextColor3 = (i == 1) and activeTheme.accentText or Color3.fromRGB(205,205,205), ZIndex = 3 }, Sidebar, 8, activeTheme.btnNeon, 1.2, true)
	table.insert(navBtns, b)
	local pg = mk("ScrollingFrame", { Size = UDim2.new(1,0,1,0), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = activeTheme.accent, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(0,0,0,0), Visible = (i == 1) }, Content)
	mk("UIListLayout", { Padding = UDim.new(0,6) }, pg)
	mk("UIPadding", { PaddingRight = UDim.new(0,6) }, pg)
	table.insert(pages, pg)
	bind(b.MouseButton1Click, function() switchTab(i) end)
end

local primaryButtons, cardStrokes = {}, {}

--=============================================================
-- Тема
--=============================================================
local function applyTheme(key)
	local real = (key == "auto") and detectSeasonTheme() or key
	activeTheme = Themes[real] or Themes.default
	T.Text = activeTheme.title
	CloseBtn.BackgroundColor3, CloseBtn.TextColor3 = activeTheme.accent, activeTheme.accentText
	StrokeGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, activeTheme.stroke1),
		ColorSequenceKeypoint.new(0.25, activeTheme.stroke2),
		ColorSequenceKeypoint.new(0.5, activeTheme.stroke1),
		ColorSequenceKeypoint.new(0.75, activeTheme.stroke2),
		ColorSequenceKeypoint.new(1, activeTheme.stroke1),
	})
	for _, st in ipairs(allBtnStrokes) do if st and st.Parent then st.Color = activeTheme.btnNeon end end
	for _, st in ipairs(cardStrokes) do if st and st.Parent then st.Color = activeTheme.border end end
	for _, pt in ipairs(dots) do pt.obj.BackgroundColor3 = activeTheme.particle end
	for _, pg in ipairs(pages) do pg.ScrollBarImageColor3 = activeTheme.accent end
	for _, btn in ipairs(primaryButtons) do if btn and btn.Parent then btn.BackgroundColor3, btn.TextColor3 = activeTheme.accent, activeTheme.accentText end end
	if btnNo and btnNo.Parent then btnNo.BackgroundColor3, btnNo.TextColor3 = Color3.fromRGB(30,30,30), Color3.new(1,1,1) end
	switchTab(currentTab)
end

--=============================================================
-- Модалка
--=============================================================
local ModalBg = mk("Frame", { Size = UDim2.new(1,0,1,0), BackgroundColor3 = Color3.new(0,0,0), BackgroundTransparency = 0.45, Visible = false, ZIndex = 80 }, SG)
local Modal = mk("Frame", { Size = UDim2.new(0.6,0,0,150), Position = UDim2.new(0.5,0,0.5,0), AnchorPoint = Vector2.new(0.5,0.5), BackgroundColor3 = Color3.fromRGB(14,14,14), ZIndex = 81 }, ModalBg, 12, Color3.new(1,1,1), 1.5)
local mTitle = mk("TextLabel", { Size = UDim2.new(1,-24,0,26), Position = UDim2.new(0,12,0,10), BackgroundTransparency = 1, Text = "", TextColor3 = Color3.new(1,1,1), Font = Enum.Font.GothamBlack, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 82 }, Modal)
local mDesc = mk("TextLabel", { Size = UDim2.new(1,-24,0,44), Position = UDim2.new(0,12,0,36), BackgroundTransparency = 1, Text = "", TextColor3 = Color3.fromRGB(175,175,175), Font = Enum.Font.Gotham, TextSize = 10, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 82 }, Modal)
local btnYes = mk("TextButton", { Size = UDim2.new(0.45,0,0,34), Position = UDim2.new(0.04,0,1,-44), Text = "Запустить", Font = Enum.Font.GothamBold, TextSize = 12, BackgroundColor3 = activeTheme.accent, TextColor3 = activeTheme.accentText, ZIndex = 82 }, Modal, 8, activeTheme.btnNeon, 1.2, true)
table.insert(primaryButtons, btnYes)
local btnNo = mk("TextButton", { Size = UDim2.new(0.45,0,0,34), Position = UDim2.new(0.51,0,1,-44), Text = "Отмена", Font = Enum.Font.GothamBold, TextSize = 12, BackgroundColor3 = Color3.fromRGB(30,30,30), TextColor3 = Color3.new(1,1,1), ZIndex = 82 }, Modal, 8, activeTheme.btnNeon, 1.2, true)
table.insert(primaryButtons, btnNo)

local pendingAction, isLoading, sessionRan = nil, false, {}
local function closeModal() ModalBg.Visible = false pendingAction = nil end
local function showConfirm(title, desc, yesText, cb)
	pendingAction = cb
	mTitle.Text, mDesc.Text, btnYes.Text = title, desc, yesText
	btnYes.BackgroundColor3, btnYes.TextColor3 = activeTheme.accent, activeTheme.accentText
	ModalBg.Visible = true
end
bind(btnNo.MouseButton1Click, closeModal)
bind(ModalBg.InputBegan, function(inp)
	if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then closeModal() end
end)

local function collapseToMini()
	M.Visible = false
	MiniBtn.Visible = true
end
bind(MiniBtn.MouseButton1Click, function() MiniBtn.Visible = false M.Visible = true end)

local function launchScript(item)
	local ok, err = pcall(function()
		local code = getRepoFile(item.file)
		local fn, cErr = compile(code)
		if not fn then error(cErr) end
		fn()
	end)
	if ok then
		Stats.runsTotal += 1
		sessionRan[item.id] = true
		if item.id == "sfoth" then Stats.runsSfoth += 1 elseif item.id == "aftermath" then Stats.runsAftermath += 1 end
		if sessionRan.sfoth and sessionRan.aftermath then Stats.dualScript = true end
		checkAchievements()
		saveStats()
		closeModal()
		if CONFIG.collapseOnLaunch then collapseToMini() end
	else
		error(err)
	end
end

bind(btnYes.MouseButton1Click, function()
	if not pendingAction or isLoading then return end
	local action = pendingAction
	isLoading = true
	task.spawn(function()
		local ok, err = pcall(action)
		if not ok then
			btnYes.Text = "ОШИБКА (СМ. F9)"
			warn("[CoolHub] " .. tostring(err))
			task.wait(1.4)
			if ModalBg.Visible then closeModal() end
		end
		isLoading = false
	end)
end)

--=============================================================
-- Карточки скриптов
--=============================================================
local scripts = {
	{ id = "sfoth", name = "Dark SFOTH", desc = "Хитбокс, образы, авто-сбор мечей", file = "DarkSFOTH.lua", placeIds = { 114899836055363, 487316, 1215581239 } },
	{ id = "aftermath", name = "Aftermath", desc = "ESP, авто-починка, анти-инфекция", file = "AFTERMATH.lua", placeIds = { 100915453230971, 11290032811 } },
	{ id = "residence", name = "Residence Massacre", desc = "Станина, батарейки, PAYBACK", file = "Residence.lua", placeIds = { 13343658511 } },
}
local function isHere(placeIds)
	for _, id in ipairs(placeIds or {}) do if game.PlaceId == id then return true end end
	return false
end

local uniCache = {}
local function placeIcon(placeId, img)
	local function apply(id)
		if img and img.Parent then
			img.Image = "rbxthumb://type=GameIcon&id=" .. tostring(id) .. "&w=150&h=150"
		end
	end
	if uniCache[placeId] then apply(uniCache[placeId]) return end
	task.spawn(function()
		local ok, raw = pcall(function()
			return game:HttpGet("https://apis.roblox.com/universes/v1/places/" .. tostring(placeId) .. "/universe")
		end)
		if ok and type(raw) == "string" then
			local ok2, dec = pcall(function() return HttpService:JSONDecode(raw) end)
			if ok2 and type(dec) == "table" and dec.universeId then
				uniCache[placeId] = dec.universeId
				apply(dec.universeId)
				return
			end
		end
		apply(placeId)
	end)
end

for _, item in ipairs(scripts) do
	local card = mk("Frame", { Size = UDim2.new(1,-6,0,112), BackgroundColor3 = Color3.fromRGB(18,18,18), ClipsDescendants = true, ZIndex = 3 }, pages[1], 10, activeTheme.border, 1.4)
	table.insert(cardStrokes, card:FindFirstChildOfClass("UIStroke"))
	local thumb = mk("Frame", { Size = UDim2.new(0,52,0,52), Position = UDim2.new(0,10,0,10), BackgroundColor3 = Color3.fromRGB(30,30,30), ClipsDescendants = true, ZIndex = 4 }, card, 8, Color3.fromRGB(60,60,60), 1)
	mk("TextLabel", { Size = UDim2.new(1,0,1,0), BackgroundTransparency = 1, Text = string.sub(item.name, 1, 1), TextColor3 = Color3.fromRGB(110,110,110), Font = Enum.Font.GothamBlack, TextSize = 18, ZIndex = 4 }, thumb)
	local thumbImg = mk("ImageLabel", { Size = UDim2.new(1,0,1,0), BackgroundTransparency = 1, Image = "", ZIndex = 5 }, thumb)
	placeIcon(item.placeIds[1], thumbImg)
	mk("TextLabel", { Size = UDim2.new(1,-84,0,18), Position = UDim2.new(0,70,0,10), BackgroundTransparency = 1, Text = item.name, TextColor3 = Color3.new(1,1,1), Font = Enum.Font.GothamBlack, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true, ZIndex = 4 }, card)
	mk("TextLabel", { Size = UDim2.new(1,-84,0,32), Position = UDim2.new(0,70,0,32), BackgroundTransparency = 1, Text = item.desc, TextColor3 = Color3.fromRGB(140,140,140), Font = Enum.Font.Gotham, TextSize = 10, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 4 }, card)
	local b = mk("TextButton", { Size = UDim2.new(1,-84,0,28), Position = UDim2.new(0,70,1,-40), Text = isHere(item.placeIds) and "▶ ЗАПУСТИТЬ (ты в этой игре)" or "▶ ЗАПУСТИТЬ", Font = Enum.Font.GothamBlack, TextSize = 11, BackgroundColor3 = activeTheme.accent, TextColor3 = activeTheme.accentText, ZIndex = 4 }, card, 7, activeTheme.btnNeon, 1.2, true)
	table.insert(primaryButtons, b)
	bind(b.MouseButton1Click, function()
		showConfirm(item.name, "Загрузить скрипт «" .. item.name .. "»? Хаб свернётся в кнопку CH.", "Запустить", function() launchScript(item) end)
	end)
end

local function addUtilBtn(text, cb)
	local b = mk("TextButton", { Size = UDim2.new(1,-6,0,34), Text = "   " .. text, Font = Enum.Font.GothamBold, TextSize = 11, BackgroundColor3 = Color3.fromRGB(20,20,20), TextColor3 = Color3.new(1,1,1), TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true, ZIndex = 3 }, pages[2], 8, activeTheme.btnNeon, 1.2, true)
	bind(b.MouseButton1Click, function()
		if cb ~= nil then cb(b) end
		if Stats.utilClicks > 0 or true then Stats.utilClicks += 1 end
		checkAchievements()
	end)
	return b
end

--=============================================================
-- Профиль
--=============================================================
local profTop = mk("Frame", { Size = UDim2.new(1,-6,0,100), BackgroundTransparency = 1, ZIndex = 3 }, pages[3])
local avHolder = mk("Frame", { Size = UDim2.new(0,74,0,74), Position = UDim2.new(0,0,0,0), BackgroundColor3 = Color3.fromRGB(20,20,20), ZIndex = 3 }, profTop, 99)
local AuraBox = mk("Frame", { Size = UDim2.new(1,10,1,10), Position = UDim2.new(0.5,0,0.5,0), AnchorPoint = Vector2.new(0.5,0.5), BackgroundTransparency = 1, Visible = false, ZIndex = 4 }, avHolder, 99)
local AuraStroke = mk("UIStroke", { Thickness = 2, Transparency = 0.15 }, AuraBox)
local AuraGrad = mk("UIGradient", { Rotation = 0 }, AuraStroke)
local avStroke = mk("UIStroke", { Thickness = 2 }, avHolder)
local avGrad = mk("UIGradient", { Rotation = 0 })
avGrad.Parent = avStroke
mk("ImageLabel", { Size = UDim2.new(1,0,1,0), BackgroundTransparency = 1, Image = "rbxthumb://type=AvatarHeadShot&id=" .. LP.UserId .. "&w=150&h=150", ZIndex = 5 }, avHolder, 99)
local SparkBox = mk("Frame", { Size = UDim2.new(1,0,1,0), BackgroundTransparency = 1, Visible = false, ZIndex = 6 }, avHolder)

local nameLbl = mk("TextLabel", { Size = UDim2.new(1,-90,0,20), Position = UDim2.new(0,82,0,4), BackgroundTransparency = 1, Text = LP.DisplayName, TextColor3 = Color3.new(1,1,1), Font = Enum.Font.GothamBlack, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 4 }, profTop)
local rankLbl = mk("TextLabel", { Size = UDim2.new(1,-90,0,16), Position = UDim2.new(0,82,0,24), BackgroundTransparency = 1, Text = "", TextColor3 = Color3.fromRGB(200,200,200), Font = Enum.Font.GothamBold, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 4 }, profTop)
local timeLbl = mk("TextLabel", { Size = UDim2.new(1,-90,0,16), Position = UDim2.new(0,82,0,42), BackgroundTransparency = 1, Text = "", TextColor3 = Color3.fromRGB(150,150,150), Font = Enum.Font.Gotham, TextSize = 9, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 4 }, profTop)

local barBg = mk("Frame", { Size = UDim2.new(1,0,0,8), Position = UDim2.new(0,0,0,82), BackgroundColor3 = Color3.fromRGB(35,35,35), BorderSizePixel = 0, ZIndex = 4 }, profTop, 99)
local barFill = mk("Frame", { Size = UDim2.new(0.05,0,1,0), BackgroundColor3 = activeTheme.accent, BorderSizePixel = 0, ZIndex = 5 }, barBg, 99)

local FX = {
	infinity = { seq = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(125,240,255)), ColorSequenceKeypoint.new(0.5, Color3.fromRGB(40,85,255)), ColorSequenceKeypoint.new(1, Color3.fromRGB(125,240,255)) }), ripple = 2.2, phraseEvery = 3.2 },
	jackpot  = { seq = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(45,255,125)), ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255,215,70)), ColorSequenceKeypoint.new(1, Color3.fromRGB(45,255,125)) }), labelEvery = 3, slot = true },
	void     = { seq = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(190,120,255)), ColorSequenceKeypoint.new(0.5, Color3.fromRGB(40,20,60)), ColorSequenceKeypoint.new(1, Color3.fromRGB(190,120,255)) }), phraseEvery = 4 },
	crown    = { seq = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(255,220,80)), ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255,150,20)), ColorSequenceKeypoint.new(1, Color3.fromRGB(255,220,80)) }) },
	prism    = { seq = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(235,250,255)), ColorSequenceKeypoint.new(0.33, Color3.fromRGB(160,220,255)), ColorSequenceKeypoint.new(0.66, Color3.fromRGB(220,180,255)), ColorSequenceKeypoint.new(1, Color3.fromRGB(235,250,255)) }) },
}
local fxSpawned, fxTick = {}, 0

local function spawnRipple()
	local r = mk("Frame", { Size = UDim2.new(1,0,1,0), Position = UDim2.new(0.5,0,0.5,0), AnchorPoint = Vector2.new(0.5,0.5), BackgroundTransparency = 1, ZIndex = 4 }, avHolder, 99)
	local st = mk("UIStroke", { Thickness = 2, Transparency = 0.2 }, r)
	tw(r, 0.9, { Size = UDim2.new(1.9,0,1.9,0) })
	tw(st, 0.9, { Transparency = 1 })
	table.insert(fxSpawned, r)
	Debris:AddItem(r, 1)
end

local function spawnJackpot()
	local l = mk("TextLabel", { Size = UDim2.new(1,0,0,14), Position = UDim2.new(0,0,1,2), BackgroundTransparency = 1, Text = "777", TextColor3 = Color3.fromRGB(255,215,70), Font = Enum.Font.GothamBlack, TextSize = 11, ZIndex = 7, TextStrokeTransparency = 0.4 }, avHolder)
	tw(l, 0.7, { Position = UDim2.new(0,0,1,14), TextTransparency = 1 })
	table.insert(fxSpawned, l)
	Debris:AddItem(l, 0.8)
end

local function spawnPhrase(txt, col)
	local l = mk("TextLabel", { Size = UDim2.new(1,60,0,16), Position = UDim2.new(-0.4,0,0.5,-8), BackgroundTransparency = 1, Text = txt, TextColor3 = col, Font = Enum.Font.GothamBlack, TextSize = 10, ZIndex = 7, TextStrokeTransparency = 0.2, TextStrokeColor3 = Color3.new(0,0,0) }, avHolder)
	tw(l, 1.5, { Position = UDim2.new(0.7,0,0.5,-8), TextTransparency = 1 })
	table.insert(fxSpawned, l)
	Debris:AddItem(l, 1.7)
end

local function spawnSlot()
	local txt = ({ "7", "7", "7", "◆", "✦", "★" })[math.random(1, 6)]
	local l = mk("TextLabel", { Size = UDim2.new(0,16,0,14), Position = UDim2.new(math.random(),0,0.5,-7), BackgroundTransparency = 1, Text = txt, TextColor3 = Color3.fromRGB(45,255,125), Font = Enum.Font.GothamBlack, TextSize = 10, ZIndex = 7, TextStrokeTransparency = 0.35 }, avHolder)
	tw(l, 0.6, { Position = UDim2.new(l.Position.X.Scale, 0, 0.05, 0), TextTransparency = 1 })
	table.insert(fxSpawned, l)
	Debris:AddItem(l, 0.7)
end

local curFrameObj = getFrameById(Stats.selectedFrame)
local function applyAvatarFrameUI()
	curFrameObj = getFrameById(Stats.selectedFrame)
	avStroke.Thickness = curFrameObj.thick
	avGrad.Color = ColorSequence.new(curFrameObj.c1, curFrameObj.c2)
	nameLbl.Text = (curFrameObj.tag ~= "" and (curFrameObj.tag .. " ") or "") .. LP.DisplayName
	SparkBox.Visible = (curFrameObj.sparks == true)
	local cfg = curFrameObj.fx and FX[curFrameObj.fx]
	AuraBox.Visible = cfg ~= nil
	if cfg then AuraGrad.Color = cfg.seq end
	for _, o in ipairs(fxSpawned) do if o and o.Parent then o:Destroy() end end
	table.clear(fxSpawned)
end
applyAvatarFrameUI()

local btnRow = mk("Frame", { Size = UDim2.new(1,-6,0,32), BackgroundTransparency = 1, ZIndex = 3 }, pages[3])
local bFramePick = mk("TextButton", { Size = UDim2.new(0.485,0,1,0), BackgroundColor3 = Color3.fromRGB(22,22,22), TextColor3 = Color3.new(1,1,1), Font = Enum.Font.GothamBold, TextSize = 11, Text = "🖼️ Рамки (" .. #ProfileFrames .. ")", ZIndex = 4 }, btnRow, 8, activeTheme.btnNeon, 1.2, true)
local bLeaderboard = mk("TextButton", { Size = UDim2.new(0.485,0,1,0), Position = UDim2.new(0.515,0,0,0), BackgroundColor3 = activeTheme.accent, TextColor3 = activeTheme.accentText, Font = Enum.Font.GothamBold, TextSize = 11, Text = "🏆 Лидерборд", ZIndex = 4 }, btnRow, 8, activeTheme.btnNeon, 1.2, true)
table.insert(primaryButtons, bLeaderboard)

local FrameOverlay = mk("Frame", { Size = UDim2.new(1,0,1,0), BackgroundColor3 = Color3.new(0,0,0), BackgroundTransparency = 0.4, Visible = false, ZIndex = 30 }, M)
local FrameWin = mk("Frame", { Size = UDim2.new(0,360,0,295), Position = UDim2.new(0.5,0,0.5,0), AnchorPoint = Vector2.new(0.5,0.5), BackgroundColor3 = Color3.fromRGB(14,14,14), ZIndex = 31 }, FrameOverlay, 12, Color3.new(1,1,1), 1.5)
mk("TextLabel", { Size = UDim2.new(1,-44,0,34), Position = UDim2.new(0,12,0,0), BackgroundTransparency = 1, Text = "🖼️ ВЫБОР РАМКИ", TextColor3 = Color3.new(1,1,1), Font = Enum.Font.GothamBlack, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 32 }, FrameWin)
local frClose = mk("TextButton", { Size = UDim2.new(0,26,0,26), Position = UDim2.new(1,-32,0,4), Text = "X", Font = Enum.Font.GothamBold, TextSize = 12, BackgroundColor3 = Color3.fromRGB(240,240,240), TextColor3 = Color3.fromRGB(12,12,12), ZIndex = 32 }, FrameWin, 7)
bind(frClose.MouseButton1Click, function() FrameOverlay.Visible = false end)
local FrScroll = mk("ScrollingFrame", { Size = UDim2.new(1,-16,1,-42), Position = UDim2.new(0,8,0,38), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(0,0,0,0), ZIndex = 32 }, FrameWin)
mk("UIListLayout", { Padding = UDim.new(0,5) }, FrScroll)

bind(bFramePick.MouseButton1Click, function()
	for _, ch in ipairs(FrScroll:GetChildren()) do if ch:IsA("TextButton") then ch:Destroy() end end
	for _, fr in ipairs(ProfileFrames) do
		local ok = fr.check()
		local act = (Stats.selectedFrame == fr.id)
		local b = mk("TextButton", { Size = UDim2.new(1,-4,0,38), BackgroundColor3 = act and Color3.fromRGB(30,42,30) or Color3.fromRGB(20,20,20), Text = "", ZIndex = 33 }, FrScroll, 7, ok and fr.c1 or Color3.fromRGB(45,45,45), act and 1.8 or 1.2)
		mk("TextLabel", { Size = UDim2.new(1,-16,0,18), Position = UDim2.new(0,10,0,3), BackgroundTransparency = 1, Text = fr.name .. (act and " [ВЫБРАНО]" or (ok and "" or " [ЗАКРЫТО]")), TextColor3 = ok and Color3.new(1,1,1) or Color3.fromRGB(120,120,120), Font = Enum.Font.GothamBold, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 34 }, b)
		if fr.sub then
			mk("TextLabel", { Size = UDim2.new(1,-16,0,14), Position = UDim2.new(0,10,0,20), BackgroundTransparency = 1, Text = fr.sub, TextColor3 = fr.c1, Font = Enum.Font.Gotham, TextSize = 9, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 34 }, b)
		end
		bind(b.MouseButton1Click, function()
			Stats.selectedFrame = fr.id
			applyAvatarFrameUI()
			saveStats()
			toast((ok and "Рамка надета: " or "Примерка (закрыта): ") .. fr.name)
			FrameOverlay.Visible = false
		end)
	end
	FrameOverlay.Visible = true
end)

--=============================================================
-- Лидерборд
--=============================================================
local LbOverlay = mk("Frame", { Size = UDim2.new(1,0,1,0), BackgroundColor3 = Color3.new(0,0,0), BackgroundTransparency = 0.4, Visible = false, ZIndex = 30 }, M)
local LbWin = mk("Frame", { Size = UDim2.new(0,440,0,305), Position = UDim2.new(0.5,0,0.5,0), AnchorPoint = Vector2.new(0.5,0.5), BackgroundColor3 = Color3.fromRGB(14,14,14), ZIndex = 31 }, LbOverlay, 12, Color3.new(1,1,1), 1.5)
mk("TextLabel", { Size = UDim2.new(1,-44,0,34), Position = UDim2.new(0,12,0,0), BackgroundTransparency = 1, Text = "🏆 ЛИДЕРБОРД COOLHUB", TextColor3 = Color3.new(1,1,1), Font = Enum.Font.GothamBlack, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 32 }, LbWin)
local lbClose = mk("TextButton", { Size = UDim2.new(0,26,0,26), Position = UDim2.new(1,-32,0,4), Text = "X", Font = Enum.Font.GothamBold, TextSize = 12, BackgroundColor3 = Color3.fromRGB(240,240,240), TextColor3 = Color3.fromRGB(12,12,12), ZIndex = 32 }, LbWin, 7)
bind(lbClose.MouseButton1Click, function() LbOverlay.Visible = false end)
local LbScroll = mk("ScrollingFrame", { Size = UDim2.new(1,-16,1,-42), Position = UDim2.new(0,8,0,38), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(0,0,0,0), ZIndex = 32 }, LbWin)
mk("UIListLayout", { Padding = UDim.new(0,5) }, LbScroll)
local isFetchingLb = false

local function clearLb()
	for _, ch in ipairs(LbScroll:GetChildren()) do if ch:IsA("Frame") or ch:IsA("TextLabel") then ch:Destroy() end end
end
local function msgLb(txt)
	clearLb()
	mk("TextLabel", { Size = UDim2.new(1,0,0,44), BackgroundTransparency = 1, Text = txt, TextColor3 = Color3.fromRGB(185,185,185), Font = Enum.Font.GothamBold, TextSize = 11, TextWrapped = true, ZIndex = 33 }, LbScroll)
end

bind(bLeaderboard.MouseButton1Click, function()
	LbOverlay.Visible = true
	if isFetchingLb then return end
	isFetchingLb = true
	msgLb("Загрузка топа игроков...")
	task.spawn(function()
		local raw = httpGetJson(CONFIG.firebase .. "/users.json")
		task.spawn(syncFirebase)
		if not LbOverlay.Visible then isFetchingLb = false return end
		if not raw then msgLb("Нет доступа к Firebase (проверь правила базы).") isFetchingLb = false return end
		if raw == "null" or raw == "{}" then msgLb("Пока никого нет.") isFetchingLb = false return end
		local dOk, map = pcall(function() return HttpService:JSONDecode(raw) end)
		if not dOk or type(map) ~= "table" then msgLb("Список игроков пуст.") isFetchingLb = false return end
		local list = {}
		for _, u in pairs(map) do if type(u) == "table" and u.name then table.insert(list, u) end end
		table.sort(list, function(a, b) return (a.seconds or 0) > (b.seconds or 0) end)
		for idx, u in ipairs(list) do
			if u.userId == LP.UserId and idx < Stats.bestLbRank then Stats.bestLbRank = idx checkAchievements() saveStats() end
		end
		clearLb()
		if #list == 0 then msgLb("Пока никого нет.") isFetchingLb = false return end
		for pos = 1, math.min(#list, 50) do
			local u = list[pos]
			local isMe = (u.userId == LP.UserId)
			local uf = getFrameById(u.frame or "default")
			local row = mk("Frame", { Size = UDim2.new(1,0,0,40), BackgroundColor3 = isMe and Color3.fromRGB(36,34,24) or Color3.fromRGB(22,22,22), ZIndex = 33 }, LbScroll, 7, isMe and Color3.fromRGB(255,215,70) or uf.c1, 1.2)
			mk("ImageLabel", { Size = UDim2.new(0,30,0,30), Position = UDim2.new(0,6,0,5), BackgroundColor3 = Color3.fromRGB(35,35,35), Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(u.userId or 1) .. "&w=150&h=150", ZIndex = 34 }, row, 99, uf.c1, 1.5)
			local hrs, mins = math.floor((u.seconds or 0) / 3600), math.floor(((u.seconds or 0) % 3600) / 60)
			mk("TextLabel", { Size = UDim2.new(1,-44,1,0), Position = UDim2.new(0,42,0,0), BackgroundTransparency = 1, TextColor3 = Color3.new(1,1,1), Font = Enum.Font.GothamSemibold, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 34, Text = string.format("#%d %s | %s (Ур.%d) | %dч %dм | %d/%d", pos, tostring(u.name), tostring(u.rank or "Новичок"), u.lvl or 1, hrs, mins, u.achs or 0, #achList) }, row)
		end
		isFetchingLb = false
	end)
end)
bind(LbOverlay.InputBegan, function(inp)
	if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then LbOverlay.Visible = false end
end)

--=============================================================
-- Достижения
--=============================================================
local achHead = mk("TextLabel", { Size = UDim2.new(1,-6,0,22), BackgroundTransparency = 1, Text = "ДОСТИЖЕНИЯ (0/" .. #achList .. ")", TextColor3 = Color3.new(1,1,1), Font = Enum.Font.GothamBlack, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 3 }, pages[3])
local achCards = {}
for _, a in ipairs(achList) do
	local box = mk("Frame", { Size = UDim2.new(1,-6,0,46), BackgroundColor3 = Color3.fromRGB(18,18,18), ZIndex = 3 }, pages[3], 8, Color3.fromRGB(45,45,45))
	local t1 = mk("TextLabel", { Size = UDim2.new(1,-70,0,18), Position = UDim2.new(0,10,0,5), BackgroundTransparency = 1, Text = a.name, TextColor3 = Color3.fromRGB(165,165,165), Font = Enum.Font.GothamBold, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 4 }, box)
	local t2 = mk("TextLabel", { Size = UDim2.new(1,-70,0,16), Position = UDim2.new(0,10,0,24), BackgroundTransparency = 1, Text = a.desc, TextColor3 = Color3.fromRGB(130,130,130), Font = Enum.Font.Gotham, TextSize = 9, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 4 }, box)
	local st = mk("TextLabel", { Size = UDim2.new(0,56,0,20), Position = UDim2.new(1,-64,0.5,-10), BackgroundTransparency = 1, Text = "0%", TextColor3 = Color3.fromRGB(150,150,150), Font = Enum.Font.GothamBlack, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 4 }, box)
	table.insert(achCards, { a = a, t1 = t1, st = st })
end

function checkAchievements()
	local changed = false
	for _, a in ipairs(achList) do
		if not Stats.unlocked[a.key] then
			local cur = getAchCur(a)
			local done = a.inv and (cur > 0 and cur <= a.goal and cur < 9999) or (cur >= a.goal)
			if done then
				Stats.unlocked[a.key] = true
				changed = true
				toast(a.name)
			end
		end
	end
	if changed then saveStats() end
end

local function addStat(key, val)
	if type(Stats[key]) == "number" then Stats[key] += (val or 1)
	elseif type(Stats[key]) == "boolean" then Stats[key] = true end
	checkAchievements()
end
local function setMax(key, val)
	if type(Stats[key]) == "number" and (val or 0) > Stats[key] then
		Stats[key] = val
		checkAchievements()
	end
end
_G.CoolHub_AddStat = addStat
_G.CoolHub_SetMax = setMax
if type(getgenv) == "function" then
	getgenv().CoolHub_AddStat = addStat
	getgenv().CoolHub_SetMax = setMax
end

--=============================================================
-- Утилиты
--=============================================================
addUtilBtn("⌨️ Сменить клавишу скрытия", function(b)
	b.Text = "   ⌨️ Клавиша: " .. CONFIG.toggleKey.Name .. " (жми новую)"
	local c
	c = bind(UserInputService.InputBegan, function(inp, gpe)
		if gpe then return end
		if inp.KeyCode ~= Enum.KeyCode.Unknown and inp.KeyCode ~= Enum.KeyCode.Escape then
			CONFIG.toggleKey = inp.KeyCode
			b.Text = "   ⌨️ Клавиша: " .. inp.KeyCode.Name
			if c then c:Disconnect() end
		end
	end)
end)

addUtilBtn("🎨 Сменить тему", function()
	local idx = 1
	for i, k in ipairs(themeKeys) do if k == Stats.theme then idx = i end end
	idx = idx % #themeKeys + 1
	Stats.theme = themeKeys[idx]
	Stats.themeChanges += 1
	applyTheme(Stats.theme)
	saveStats()
end)

addUtilBtn("🔍 Умный дамп карты (в буфер)", function(b)
	Stats.dumpsMade += 1
	local junk = { Script = true, LocalScript = true, ModuleScript = true, Sound = true, Animation = true, Decal = true, Texture = true, SpecialMesh = true, Highlight = true }
	local function isTrash(n) return n == "Health" or n == "Humanoid" or n == "HumanoidRootPart" or n == "Animator" end
	local out, seen = {}, {}
	local function scan(root, dep, lim)
		for _, ch in ipairs(root:GetChildren()) do
			if not junk[ch.ClassName] and not isTrash(ch.Name) then
				seen[ch.Name] = (seen[ch.Name] or 0) + 1
				if seen[ch.Name] <= 3 then
					local extra = ch:IsA("ValueBase") and (" = " .. tostring(ch.Value)) or ""
					table.insert(out, string.rep("  ", dep) .. ch.Name .. " [" .. ch.ClassName .. "]" .. extra)
					if #ch:GetChildren() > 0 and dep < lim then scan(ch, dep + 1, lim) end
				elseif seen[ch.Name] == 4 then
					table.insert(out, string.rep("  ", dep) .. "... (и ещё копии: " .. ch.Name .. ")")
				end
			end
		end
	end
	table.insert(out, "--- WORKSPACE ---") scan(workspace, 0, 3)
	table.insert(out, "--- REPLICATED STORAGE ---") scan(ReplicatedStorage, 0, 3)
	local res = table.concat(out, "\n")
	if setclipboard then
		setclipboard(res)
		b.Text = "   ✅ Дамп скопирован (" .. #out .. " строк)!"
	else
		print(res)
		b.Text = "   ✅ Дамп выведен в консоль F9!"
	end
end)

addUtilBtn("😴 Анти-АФК: " .. (Stats.antiAfk and "ВКЛ" or "ВЫКЛ"), function(b)
	Stats.antiAfk = not Stats.antiAfk
	b.Text = "   😴 Анти-АФК: " .. (Stats.antiAfk and "ВКЛ" or "ВЫКЛ")
	saveStats()
end)

addUtilBtn("🔊 Звуки: " .. (Stats.sounds and "ВКЛ" or "ВЫКЛ"), function(b)
	Stats.sounds = not Stats.sounds
	b.Text = "   🔊 Звуки: " .. (Stats.sounds and "ВКЛ" or "ВЫКЛ")
	saveStats()
end)

addUtilBtn("📷 Разблокировать камеру (Zoom 400)", function(b)
	LP.CameraMaxZoomDistance = 400
	LP.CameraMinZoomDistance = 0.5
	b.Text = "   📷 Камера разблокирована!"
end)

addUtilBtn("🧹 Очистить окна хаба", function(b)
	for _, nm in ipairs({ "CoolHub_SFOTH", "CoolHub_SFOTH_FE", "CoolHub_Aftermath", "CoolHub_AM", "CoolHub_Residence" }) do
		if guiParent:FindFirstChild(nm) then guiParent[nm]:Destroy() end
	end
	b.Text = "   🧹 Окна скриптов очищены!"
end)

addUtilBtn("📡 Сигнал CoolHub: " .. (Stats.beacon and "ВКЛ" or "ВЫКЛ"), function(b)
	Stats.beacon = not Stats.beacon
	b.Text = "   📡 Сигнал CoolHub: " .. (Stats.beacon and "ВКЛ" or "ВЫКЛ")
	saveStats()
	if Stats.beacon then
		local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
		if hrp and not hrp:FindFirstChild("CoolHub_UserTag") then mk("BoolValue", { Name = "CoolHub_UserTag", Value = true }, hrp) end
	end
end)

addUtilBtn("🔄 Перезагрузить лаунчер (с GitHub)", function(b)
	b.Text = "   Обновление..."
	saveStats()
	task.spawn(function()
		local ok, code = pcall(function() return getRepoFile("Loader.lua") end)
		local fn = ok and type(code) == "string" and compile(code)
		if fn then SG:Destroy() fn() return end
		if b.Parent then
			b.Text = "   Ошибка загрузки!"
			task.wait(1.5)
			if b.Parent then b.Text = "   🔄 Перезагрузить лаунчер (с GitHub)" end
		end
	end)
end)

addUtilBtn("🔁 Перезайти на сервер", function()
	saveStats()
	TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LP)
end)

addUtilBtn("🌐 Сменить сервер", function()
	saveStats()
	local url = string.format("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100", game.PlaceId)
	local ok, data = pcall(function() return HttpService:JSONDecode(game:HttpGet(url)) end)
	if not ok or not data or not data.data then return end
	for _, srv in ipairs(data.data) do
		if srv.id ~= game.JobId and srv.playing < srv.maxPlayers then
			TeleportService:TeleportToPlaceInstance(game.PlaceId, srv.id, LP)
			return
		end
	end
end)

addUtilBtn("🗑️ Сбросить прогресс", function()
	showConfirm("Сброс прогресса", "Достижения, время и настройки профиля обнулятся. Продолжить?", "Сбросить", function()
		local frame = Stats.selectedFrame
		for k, v in pairs(StatsDefault) do Stats[k] = v end
		Stats.unlocked = {}
		Stats.selectedFrame = frame
		applyTheme(Stats.theme or "auto")
		applyAvatarFrameUI()
		saveStats()
		closeModal()
		toast("Прогресс сброшен")
	end)
end)

--=============================================================
-- О хабе
--=============================================================
mk("TextLabel", { Size = UDim2.new(1,-6,0,300), BackgroundTransparency = 1, Text = "COOLHUB\n\nХаб для Dark SFOTH, AFTERMATH и Residence.\n\nКлавиша скрытия/показа: " .. CONFIG.toggleKey.Name .. "\nТема: авто по сезону\nПрогресс: локально + облако\n\nЛидерборд: Firebase Realtime Database", TextColor3 = Color3.fromRGB(200,200,200), Font = Enum.Font.Gotham, TextSize = 11, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 3 }, pages[4])

--=============================================================
-- Heartbeat
--=============================================================
local lastPos, airTime, idleTime, saveAcc, fbAcc, sparkAcc, slotAcc, uiAcc = nil, 0, 0, 0, 0, 0, 0, 0

bind(LP.CharacterAdded, function()
	lastPos, airTime, idleTime = nil, 0, 0
	if Stats.beacon then
		task.spawn(function()
			task.wait(0.5)
			local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
			if hrp and not hrp:FindFirstChild("CoolHub_UserTag") then
				mk("BoolValue", { Name = "CoolHub_UserTag", Value = true }, hrp)
			end
		end)
	end
end)

task.spawn(function() task.wait(0.6) restoreFromFirebase() syncFirebase() checkAchievements() end)

bind(RunService.Heartbeat, function(dt)
	if not SG.Parent then return end
	Stats.seconds += dt
	saveAcc += dt fbAcc += dt sparkAcc += dt fxTick += dt uiAcc += dt
	StrokeGrad.Rotation = (StrokeGrad.Rotation + dt * 22) % 360
	avGrad.Rotation = (avGrad.Rotation + dt * 110) % 360
	if AuraBox.Visible then AuraGrad.Rotation = (AuraGrad.Rotation + dt * 90) % 360 end

	for _, pt in ipairs(dots) do
		local ny = pt.obj.Position.Y.Scale + (pt.spd * dt * activeTheme.dir)
		if ny < -0.05 then ny = 1.05 elseif ny > 1.05 then ny = -0.05 end
		pt.obj.Position = UDim2.new(pt.obj.Position.X.Scale, 0, ny, 0)
	end

	local c = LP.Character
	local hrp = c and c:FindFirstChild("HumanoidRootPart")
	local hum = c and c:FindFirstChildOfClass("Humanoid")
	if hrp and hum and hum.Health > 0 then
		if lastPos then
			local d = (hrp.Position - lastPos).Magnitude
			if hum.FloorMaterial == Enum.Material.Air then
				Stats.flyDist += d
				airTime += dt
				if airTime > Stats.maxAirStreak then Stats.maxAirStreak = airTime end
			else
				Stats.walkDist += d
				airTime = 0
			end
			if d < 0.05 then idleTime += dt else idleTime = 0 end
			if idleTime > Stats.maxIdleStreak then Stats.maxIdleStreak = idleTime end
		end
		lastPos = hrp.Position
	else
		idleTime = 0
	end

	local peers = 0
	for _, pl in ipairs(Players:GetPlayers()) do
		if pl.Character and pl.Character:FindFirstChild("CoolHub_UserTag") then peers += 1 end
	end
	if peers > Stats.maxHubPeers then Stats.maxHubPeers = peers end

	if uiAcc >= 0.25 then
		uiAcc = 0
		local rInfo = getRankInfo(Stats.seconds)
		rankLbl.Text = "Ранг: " .. rInfo.name .. " (Ур. " .. rInfo.lvl .. ")"
		rankLbl.TextColor3 = rInfo.col
		barFill.Size = UDim2.new(math.clamp(rankProgress(Stats.seconds), 0.02, 1), 0, 1, 0)
		barFill.BackgroundColor3 = rInfo.col
		timeLbl.Text = string.format("Время: %dч %dм | Запусков: %d", math.floor(Stats.seconds / 3600), math.floor((Stats.seconds % 3600) / 60), Stats.runsTotal)
		achHead.Text = "ДОСТИЖЕНИЯ (" .. countUnlocked() .. "/" .. #achList .. ")"
		for _, item in ipairs(achCards) do
			local unl = Stats.unlocked[item.a.key] == true
			item.t1.TextColor3 = unl and Color3.fromRGB(255,215,70) or Color3.fromRGB(165,165,165)
			item.st.TextColor3 = unl and Color3.fromRGB(115,245,155) or Color3.fromRGB(150,150,150)
			item.st.Text = unl and "ГОТОВО" or (math.floor(achProgress(item.a) * 100) .. "%")
		end
	end

	if SparkBox.Visible and sparkAcc >= 0.25 then
		sparkAcc = 0
		local sp = mk("Frame", { Size = UDim2.new(0,4,0,4), Position = UDim2.new(math.random(),0,math.random(),0), BackgroundColor3 = (math.random(1,2) == 1) and curFrameObj.c1 or curFrameObj.c2, BorderSizePixel = 0, ZIndex = 7 }, SparkBox, 99)
		tw(sp, 0.55, { Position = UDim2.new(sp.Position.X.Scale, 0, sp.Position.Y.Scale - 0.28, 0), BackgroundTransparency = 1 })
		Debris:AddItem(sp, 0.6)
	end

	if curFrameObj.fx then
		local cfg = FX[curFrameObj.fx]
		local limit = cfg.ripple or cfg.labelEvery or cfg.phraseEvery or 1
		if fxTick >= limit then
			fxTick = 0
			if curFrameObj.fx == "infinity" then
				spawnRipple()
				spawnPhrase("Nah, I'd win", Color3.fromRGB(150,240,255))
			elseif curFrameObj.fx == "jackpot" then
				spawnJackpot()
			elseif curFrameObj.fx == "void" then
				spawnPhrase("✧ void ✧", Color3.fromRGB(195,130,255))
			end
		end
	end

	if curFrameObj.fx == "jackpot" then
		slotAcc += dt
		if slotAcc >= 0.3 then slotAcc = 0 spawnSlot() end
	end

	if saveAcc >= 5 then saveAcc = 0 saveStats() end
	if fbAcc >= CONFIG.syncInterval then fbAcc = 0 task.spawn(syncFirebase) end
end)

--=============================================================
-- События
--=============================================================
bind(CloseBtn.MouseButton1Click, function() saveStats() SG:Destroy() end)
bind(MinBtn.MouseButton1Click, collapseToMini)
bind(LP.Idled, function()
	if not Stats.antiAfk then return end
	VirtualUser:CaptureController()
	VirtualUser:ClickButton2(Vector2.new())
end)
bind(UserInputService.InputBegan, function(inp, gpe)
	if gpe then return end
	if inp.KeyCode == CONFIG.toggleKey then
		if M.Visible then collapseToMini() else MiniBtn.Visible = false M.Visible = true end
	elseif inp.KeyCode == Enum.KeyCode.Escape then
		if ModalBg.Visible then closeModal()
		elseif FrameOverlay.Visible then FrameOverlay.Visible = false
		elseif LbOverlay.Visible then LbOverlay.Visible = false end
	elseif inp.KeyCode == Enum.KeyCode.Return and ModalBg.Visible and not isLoading then
		if btnYes.Parent then btnYes:Activate() end
	end
end)

applyTheme(Stats.theme or "auto")
applyAvatarFrameUI()
checkAchievements()
