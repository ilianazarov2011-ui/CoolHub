--[[ CoolHub Loader ]]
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
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local TeleportService = game:GetService("TeleportService")
local Lighting = game:GetService("Lighting")

local LP = Players.LocalPlayer
local REQ = (syn and syn.request) or http_request or request or (http and http.request)

local MIRRORS = {
	"https://raw.githubusercontent.com/%s/%s/%s",
	"https://cdn.jsdelivr.net/gh/%s@%s/%s",
	"https://fastly.jsdelivr.net/gh/%s@%s/%s",
	"https://gcore.jsdelivr.net/gh/%s@%s/%s",
	"https://testingcf.jsdelivr.net/gh/%s@%s/%s",
}

local function httpGet(url)
	local ok, body = pcall(function() return game:HttpGet(url, true) end)
	if ok and type(body) == "string" then return body end
	if REQ then
		local ok2, res = pcall(function() return REQ({ Url = url, Method = "GET", Headers = { ["Cache-Control"] = "no-cache" } }) end)
		if ok2 and res then return res.Body or res.body end
	end
	return nil
end

local function looksLikeCode(s)
	if type(s) ~= "string" or #s < 40 then return false end
	local head = string.lower(string.sub(s, 1, 300))
	if string.find(head, "<!doctype", 1, true) or string.find(head, "<html", 1, true) then return false end
	if string.find(head, "404: not found", 1, true) then return false end
	return true
end

local function getRepoFile(name)
	local lastErr
	for _, tpl in ipairs(MIRRORS) do
		local url = string.format(tpl, CONFIG.repo, CONFIG.branch, name) .. "?t=" .. tostring(os.time())
		local body = httpGet(url)
		if looksLikeCode(body) then return body end
		lastErr = "не удалось получить " .. name
	end
	error(lastErr or "файл не найден: " .. name)
end

local compile = loadstring or load

local function httpJson(url, method, payload)
	local body = payload and HttpService:JSONEncode(payload) or nil
	if REQ then
		local ok, res = pcall(function()
			return REQ({ Url = url, Method = method or "GET", Body = body, Headers = { ["Content-Type"] = "application/json" } })
		end)
		if ok and res and res.Body then return true, res.Body end
	end
	if method == "GET" or not method then
		local ok, res = pcall(function() return game:HttpGet(url) end)
		return ok, res
	end
	return false
end

local guiParent = (type(gethui) == "function" and gethui()) or CoreGui
if not pcall(function() return guiParent.Name end) then guiParent = LP:WaitForChild("PlayerGui") end
local old = guiParent:FindFirstChild("CoolHub_Loader")
if old then old:Destroy() end

local conns = {}
local function bind(sig, fn)
	local c = sig:Connect(fn)
	table.insert(conns, c)
	return c
end

local SG = Instance.new("ScreenGui")
SG.Name = "CoolHub_Loader"
SG.ResetOnSpawn = false
SG.IgnoreGuiInset = true
SG.DisplayOrder = 10000
SG.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
SG.Parent = guiParent
bind(SG.Destroying, function() for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end end)

local paintStroke, paintGrad, paintFill = {}, {}, {}

local function mk(cls, props, parent, rad, strokeCol, strokeThick, kind)
	local o = Instance.new(cls)
	for k, v in pairs(props or {}) do o[k] = v end
	if rad then Instance.new("UICorner", o).CornerRadius = UDim.new(0, rad) end
	if strokeCol then
		local st = Instance.new("UIStroke", o)
		st.Color, st.Thickness, st.ApplyStrokeMode = strokeCol, strokeThick or 1, Enum.ApplyStrokeMode.Border
		st.LineJoinMode = Enum.LineJoinMode.Round
	end
	if parent then o.Parent = parent end
	if kind == "stroke" then table.insert(paintStroke, o)
	elseif kind == "fill" then table.insert(paintFill, o)
	elseif kind == "grad" then table.insert(paintGrad, o) end
	return o
end

local function tw(o, t, props, style)
	local a = TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quint, Enum.EasingDirection.Out), props)
	a:Play()
	return a
end

--==================== Темы =====================
local Themes = {
	standard = {
		label = "Стандарт", header = "🖤 COOLHUB // CLASSIC",
		accent = Color3.fromRGB(240,240,242), accentText = Color3.fromRGB(14,15,17),
		border = Color3.fromRGB(150,152,160), badge = Color3.fromRGB(38,40,46),
		cardA = Color3.fromRGB(32,33,37), cardB = Color3.fromRGB(16,17,19),
		panel = Color3.fromRGB(13,14,16), side = Color3.fromRGB(10,11,12),
	},
	winter = {
		label = "Зима", header = "🎄 COOLHUB // WINTER EDITION",
		accent = Color3.fromRGB(112,216,245), accentText = Color3.fromRGB(12,16,20),
		border = Color3.fromRGB(232,50,58), badge = Color3.fromRGB(26,56,66),
		cardA = Color3.fromRGB(28,42,50), cardB = Color3.fromRGB(14,20,24),
		panel = Color3.fromRGB(12,16,20), side = Color3.fromRGB(9,12,15),
	},
	halloween = {
		label = "Хэллоуин", header = "🎃 COOLHUB // HALLOWEEN",
		accent = Color3.fromRGB(255,152,52), accentText = Color3.fromRGB(20,12,6),
		border = Color3.fromRGB(150,70,220), badge = Color3.fromRGB(62,34,12),
		cardA = Color3.fromRGB(42,29,16), cardB = Color3.fromRGB(18,13,10),
		panel = Color3.fromRGB(18,12,9), side = Color3.fromRGB(13,9,7),
	},
	valentine = {
		label = "Валентин", header = "💖 COOLHUB // VALENTINE",
		accent = Color3.fromRGB(255,118,164), accentText = Color3.fromRGB(24,8,14),
		border = Color3.fromRGB(180,30,80), badge = Color3.fromRGB(70,20,40),
		cardA = Color3.fromRGB(44,22,32), cardB = Color3.fromRGB(19,11,15),
		panel = Color3.fromRGB(20,10,14), side = Color3.fromRGB(14,8,10),
	},
}
local themeKeys = { "standard", "winter", "halloween", "valentine" }

local function seasonTheme()
	local d = tonumber(os.date("%m%d")) or 0
	if d >= 1201 or d <= 114 then return "winter" end
	if d >= 1001 and d <= 1105 then return "halloween" end
	if d >= 207 and d <= 218 then return "valentine" end
	return "standard"
end

local function activeTheme()
	return Themes[Stats.theme == "auto" and seasonTheme() or Stats.theme] or Themes.standard
end

--==================== Статистика ====================
local SAVE = "CoolHub/stats.json"
local function defaults()
	return {
		minutesTotal = 0, runsTotal = 0, runsSfoth = 0, runsAftermath = 0, runsResidence = 0,
		genRepairs = 0, repairs = 0, maxHubPeers = 0, utilClicks = 0, sessions = 0,
		maxAirStreak = 0, teleports = 0, resets = 0, framesUsed = 0, copied = 0,
		themesUsed = 0, playDays = 0, dualScript = false, usedGojo = false, usedBigJoin = false,
		unlocked = {}, equipped = "default", theme = "auto",
	}
end

local Stats = defaults()

local function saveStats()
	if not writefile then return end
	pcall(function() writefile(SAVE, HttpService:JSONEncode(Stats)) end)
end

if isfile and isfile(SAVE) then
	local ok, raw = pcall(function() return readfile(SAVE) end)
	if ok and raw then
		local ok2, data = pcall(function() return HttpService:JSONDecode(raw) end)
		if ok2 and type(data) == "table" then
			for k, v in pairs(data) do if Stats[k] ~= nil then Stats[k] = v end end
		end
	end
end
if type(Stats.unlocked) ~= "table" then Stats.unlocked = {} end

--==================== Достижения ====================
local achList = {}
local function A(key, name, desc, stat, goal)
	table.insert(achList, { key = key, name = name, desc = desc, stat = stat, goal = goal })
end

A("t5m", "⏱️ Пять минут", "Провести в хабе 5 минут", "minutesTotal", 5)
A("t15m", "🌱 Росток", "Провести в хабе 15 минут", "minutesTotal", 15)
A("t1h", "⚡ Постоялец", "Провести в хабе 1 час", "minutesTotal", 60)
A("t3h", "🔥 Разогрев", "Провести в хабе 3 часа", "minutesTotal", 180)
A("t6h", "🕯️ Завсегдатай", "Провести в хабе 6 часов", "minutesTotal", 360)
A("t12h", "🔥 Ветеран", "Провести в хабе 12 часов", "minutesTotal", 720)
A("t24h", "🌙 Сутки", "Провести в хабе 24 часа", "minutesTotal", 1440)
A("t48h", "🌑 Двое суток", "Провести в хабе 48 часов", "minutesTotal", 2880)
A("t100h", "🏛️ Легенда хаба", "Провести в хабе 100 часов", "minutesTotal", 6000)
A("r1", "🚀 Первый запуск", "Запустить любой скрипт", "runsTotal", 1)
A("r3", "🎯 Три запуска", "Запустить скрипты 3 раза", "runsTotal", 3)
A("r5", "🎮 Пять запусков", "Запустить скрипты 5 раз", "runsTotal", 5)
A("r10", "🕹️ Десять запусков", "Запустить скрипты 10 раз", "runsTotal", 10)
A("r25", "📀 Двадцать пять", "Запустить скрипты 25 раз", "runsTotal", 25)
A("r50", "💿 Пятьдесят", "Запустить скрипты 50 раз", "runsTotal", 50)
A("r100", "🗄️ Сто запусков", "Запустить скрипты 100 раз", "runsTotal", 100)
A("r250", "🏆 Двести пятьдесят", "Запустить скрипты 250 раз", "runsTotal", 250)
A("s1", "⚔️ Первый меч", "Запустить Dark SFOTH", "runsSfoth", 1)
A("s3", "🗡️ Три клинка", "Запустить Dark SFOTH 3 раза", "runsSfoth", 3)
A("s5", "🛡️ Пять клинков", "Запустить Dark SFOTH 5 раз", "runsSfoth", 5)
A("s10", "🌪️ Вихрь стали", "Запустить Dark SFOTH 10 раз", "runsSfoth", 10)
A("s25", "🏵️ Мастер клинка", "Запустить Dark SFOTH 25 раз", "runsSfoth", 25)
A("af1", "☣️ Вход в зону", "Запустить AFTERMATH", "runsAftermath", 1)
A("af10", "🛡️ Выживший", "Запустить AFTERMATH 10 раз", "runsAftermath", 10)
A("af25", "☢️ Сталкер пустоши", "Запустить AFTERMATH 25 раз", "runsAftermath", 25)
A("af50", "🎖️ Ветеран зоны", "Запустить AFTERMATH 50 раз", "runsAftermath", 50)
A("res1", "🏚️ Первый рейд", "Запустить Residence Massacre", "runsResidence", 1)
A("res3", "🔦 Три рейда", "Запустить Residence 3 раза", "runsResidence", 3)
A("res5", "🩸 Пять рейдов", "Запустить Residence 5 раз", "runsResidence", 5)
A("res10", "🧱 Десять рейдов", "Запустить Residence 10 раз", "runsResidence", 10)
A("res25", "🏚️ Хозяин особняка", "Запустить Residence 25 раз", "runsResidence", 25)
A("gen1", "💡 Искра", "Починить генератор", "genRepairs", 1)
A("gen5", "🔌 Проводник", "Починить 5 генераторов", "genRepairs", 5)
A("gen10", "⚡ Электрик", "Починить 10 генераторов", "genRepairs", 10)
A("gen25", "🔧 Мастер-электрик", "Починить 25 генераторов", "genRepairs", 25)
A("gen50", "🛠️ Инженер", "Починить 50 генераторов", "genRepairs", 50)
A("gen100", "🏭 Главный энергетик", "Починить 100 генераторов", "genRepairs", 100)
A("gen250", "🌐 Повелитель тока", "Починить 250 генераторов", "genRepairs", 250)
A("rep1", "🩹 Первый ремонт", "Починить что-либо 1 раз", "repairs", 1)
A("rep50", "🧰 Ремонтник", "Починить что-либо 50 раз", "repairs", 50)
A("peer1", "🤝 Не один", "Быть на сервере с пользователем CoolHub", "maxHubPeers", 1)
A("peer5", "👥 Компания", "Быть на сервере с 5 пользователями CoolHub", "maxHubPeers", 5)
A("peer10", "🎉 Толпа", "Быть на сервере с 10 пользователями CoolHub", "maxHubPeers", 10)
A("ach5", "⭐ Пять ачивок", "Открыть 5 достижений", "achCount", 5)
A("ach10", "🌟 Десять ачивок", "Открыть 10 достижений", "achCount", 10)
A("ach20", "✨ Двадцать ачивок", "Открыть 20 достижений", "achCount", 20)
A("ach30", "💫 Тридцать ачивок", "Открыть 30 достижений", "achCount", 30)
A("ach40", "🔰 Сорок ачивок", "Открыть 40 достижений", "achCount", 40)
A("ach50", "🎖️ Пятьдесят ачивок", "Открыть 50 достижений", "achCount", 50)
A("ach60", "🏅 Шестьдесят ачивок", "Открыть 60 достижений", "achCount", 60)
A("ach70", "🥇 Семьдесят ачивок", "Открыть 70 достижений", "achCount", 70)
A("ach80", "👑 Восемьдесят ачивок", "Открыть 80 достижений", "achCount", 80)
A("ach85", "💎 Почти всё", "Открыть 85 достижений", "achCount", 85)
A("u1", "🖱️ Первый клик", "Нажать утилиту", "utilClicks", 1)
A("u5", "🖲️ Пять утилит", "Нажать утилиты 5 раз", "utilClicks", 5)
A("u10", "⌨️ Десять утилит", "Нажать утилиты 10 раз", "utilClicks", 10)
A("u50", "🧩 Пятьдесят утилит", "Нажать утилиты 50 раз", "utilClicks", 50)
A("u100", "🛠️ Сто утилит", "Нажать утилиты 100 раз", "utilClicks", 100)
A("sess1", "🚪 Первая сессия", "Запустить хаб", "sessions", 1)
A("sess2", "🚪 Две сессии", "Запустить хаб 2 раза", "sessions", 2)
A("sess5", "🚪 Пять сессий", "Запустить хаб 5 раз", "sessions", 5)
A("sess20", "🚪 Двадцать сессий", "Запустить хаб 20 раз", "sessions", 20)
A("air5", "🪂 Пять секунд", "Пять секунд в воздухе", "maxAirStreak", 5)
A("air8", "🪁 Восемь секунд", "Восемь секунд в воздухе", "maxAirStreak", 8)
A("air15", "🎈 Пятнадцать секунд", "Пятнадцать секунд в воздухе", "maxAirStreak", 15)
A("air30", "🌬️ Тридцать секунд", "Тридцать секунд в воздухе", "maxAirStreak", 30)
A("tp1", "🌀 Первый прыжок", "Телепортироваться", "teleports", 1)
A("tp10", "🌀 Десять прыжков", "Телепортироваться 10 раз", "teleports", 10)
A("tp30", "🌍 Тридцать прыжков", "Телепортироваться 30 раз", "teleports", 30)
A("rst1", "♻️ Первый сброс", "Сбросить персонажа", "resets", 1)
A("rst3", "♻️ Три сброса", "Сбросить персонажа 3 раза", "resets", 3)
A("fr1", "🖼️ Первая рамка", "Надеть любую рамку", "framesUsed", 1)
A("fr3", "🖼️ Три рамки", "Сменить рамку 3 раза", "framesUsed", 3)
A("fr10", "🖼️ Десять рамок", "Сменить рамку 10 раз", "framesUsed", 10)
A("cp1", "📋 Копировщик", "Скопировать ссылку на игру", "copied", 1)
A("th1", "🎨 Первая тема", "Сменить тему", "themesUsed", 1)
A("th3", "🎨 Три темы", "Сменить тему 3 раза", "themesUsed", 3)
A("gojo", "👁️ Шесть Глаз", "Активировать образ Годжо", "usedGojo", 1)
A("bigjoin", "👑 Наследие", "Активировать образ BigJoinRU", "usedBigJoin", 1)
A("dual1", "🔀 Двойной запуск", "Запустить SFOTH и AFTERMATH в одной сессии", "dualScript", 1)
A("ludoman", "🎰 Лудоман", "Сменить рамку 20 раз", "framesUsed", 20)
A("chair", "👑 Абсолютный стул", "Открыть 85 достижений", "achCount", 85)
A("plat", "💎 Платина", "Открыть все достижения", "achCount", #achList)

--==================== Рамки ====================
local frames = {}
local function F(id, name, c1, c2, thick, fx, achKey)
	table.insert(frames, { id = id, name = name, c1 = c1, c2 = c2, thick = thick, fx = fx, achKey = achKey })
end

F("default", "Стандарт", Color3.fromRGB(240,240,240), Color3.fromRGB(130,130,130), 2)
F("rookie", "Росток", Color3.fromRGB(95,235,140), Color3.fromRGB(35,145,80), 2.4, nil, "t15m")
F("regular", "Постоялец", Color3.fromRGB(80,210,255), Color3.fromRGB(30,115,220), 2.6, nil, "t1h")
F("veteran", "Ветеран", Color3.fromRGB(255,155,45), Color3.fromRGB(215,50,35), 2.8, "sparks", "t12h")
F("master", "Мастер", Color3.fromRGB(195,90,255), Color3.fromRGB(95,45,210), 3.0, "sparks", "t48h")
F("legend", "Легенда", Color3.fromRGB(255,215,90), Color3.fromRGB(200,110,20), 3.1, "sparks", "t100h")
F("champion", "Чемпион", Color3.fromRGB(120,255,200), Color3.fromRGB(20,160,120), 3.2, "prism", "r50")
F("mythic", "Мифик", Color3.fromRGB(255,90,140), Color3.fromRGB(120,20,90), 3.2, "prism", "r100")
F("love", "Валентин", Color3.fromRGB(255,140,190), Color3.fromRGB(210,40,110), 3.0, "sparks", "ach50")
F("void", "Пустота", Color3.fromRGB(80,80,110), Color3.fromRGB(10,10,20), 3.4, "void", "af25")
F("prism", "Призма", Color3.fromRGB(255,120,255), Color3.fromRGB(90,200,255), 3.4, "prism", "res10")
F("infinity", "Бесконечность", Color3.fromRGB(120,255,255), Color3.fromRGB(60,90,255), 3.5, "infinity", "gen50")
F("jackpot", "Джекпот", Color3.fromRGB(255,225,80), Color3.fromRGB(255,140,20), 3.5, "jackpot", "ludoman")
F("crown", "Корона", Color3.fromRGB(255,240,120), Color3.fromRGB(200,140,20), 3.6, "crown", "ach70")
F("top3", "Топ-3 лидерборда", Color3.fromRGB(255,195,90), Color3.fromRGB(195,115,45), 3.0, nil, "peer1")
F("top1", "Король лидерборда", Color3.fromRGB(255,235,85), Color3.fromRGB(255,155,20), 3.4, "sparks", "peer5")
F("chair", "Абсолютный стул", Color3.fromRGB(255,230,75), Color3.fromRGB(255,120,25), 3.4, "sparks", "chair")
F("plat", "Абсолютная платина", Color3.fromRGB(220,250,255), Color3.fromRGB(255,210,115), 3.5, "infinity", "plat")
F("dev", "Разработчик", Color3.fromRGB(120,255,150), Color3.fromRGB(20,120,60), 3.0, "prism", nil)

local function frameById(id)
	for _, f in ipairs(frames) do if f.id == id then return f end end
	return frames[1]
end

local function countUnlocked()
	local n = 0
	for _, a in ipairs(achList) do if Stats.unlocked[a.key] then n += 1 end end
	return n
end

local function getRankInfo()
	local n = countUnlocked()
	if n >= 85 then return "ПЛАТИНА", Color3.fromRGB(220,250,255) end
	if n >= 70 then return "ЛЕГЕНДА", Color3.fromRGB(255,215,90) end
	if n >= 50 then return "МАСТЕР", Color3.fromRGB(195,90,255) end
	if n >= 30 then return "ВЕТЕРАН", Color3.fromRGB(255,155,45) end
	if n >= 15 then return "БОЕЦ", Color3.fromRGB(80,210,255) end
	if n >= 5 then return "НОВИЧОК", Color3.fromRGB(95,235,140) end
	return "ГОСТЬ", Color3.fromRGB(160,160,160)
end

local function getAchCur(a)
	if a.stat == "achCount" then return countUnlocked() end
	if a.stat == "dualScript" then return Stats.dualScript and 1 or 0 end
	if a.stat == "usedGojo" then return Stats.usedGojo and 1 or 0 end
	if a.stat == "usedBigJoin" then return Stats.usedBigJoin and 1 or 0 end
	return tonumber(Stats[a.stat]) or 0
end

--==================== Тосты ====================
local Toast = mk("Frame", { Size = UDim2.new(0, 320, 0, 54), Position = UDim2.new(0.5, 0, 0, -80), AnchorPoint = Vector2.new(0.5, 0), BackgroundColor3 = Color3.fromRGB(12,12,13), Visible = false, ZIndex = 400 }, SG, 10, Color3.fromRGB(255,215,70), 1.4)
mk("Frame", { Size = UDim2.new(0, 3, 1, -12), Position = UDim2.new(0, 8, 0, 6), BackgroundColor3 = Color3.fromRGB(255,215,70), BorderSizePixel = 0, ZIndex = 401 }, Toast, 2)
mk("TextLabel", { Size = UDim2.new(1, -26, 0, 16), Position = UDim2.new(0, 18, 0, 8), BackgroundTransparency = 1, Text = "ДОСТИЖЕНИЕ", TextColor3 = Color3.fromRGB(150,150,150), Font = Enum.Font.GothamBold, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 401 }, Toast)
local toastBody = mk("TextLabel", { Size = UDim2.new(1, -26, 0, 26), Position = UDim2.new(0, 18, 0, 24), BackgroundTransparency = 1, TextColor3 = Color3.fromRGB(255,215,70), Font = Enum.Font.GothamBlack, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 401 }, Toast)

local toastQueue, toastBusy = {}, false
local function toast(title)
	table.insert(toastQueue, title)
	if toastBusy then return end
	toastBusy = true
	task.spawn(function()
		while #toastQueue > 0 and SG.Parent do
			toastBody.Text = table.remove(toastQueue, 1)
			Toast.Visible = true
			tw(Toast, 0.3, { Position = UDim2.new(0.5, 0, 0, 14) }, Enum.EasingStyle.Back)
			task.wait(2.8)
			tw(Toast, 0.25, { Position = UDim2.new(0.5, 0, 0, -80) })
			task.wait(0.3)
			Toast.Visible = false
		end
		toastBusy = false
	end)
end

local function checkAchievements()
	local changed = false
	for _, a in ipairs(achList) do
		if not Stats.unlocked[a.key] and getAchCur(a) >= a.goal then
			Stats.unlocked[a.key] = true
			changed = true
			toast(a.name)
		end
	end
	if changed then saveStats() end
end

_G.CoolHub_AddStat = function(k, v)
	if type(Stats[k]) == "number" then Stats[k] += (v or 1) elseif type(Stats[k]) == "boolean" then Stats[k] = true end
	checkAchievements()
end
getgenv().CoolHub_AddStat = _G.CoolHub_AddStat
_G.CoolHub_SetMax = function(k, v)
	if type(Stats[k]) == "number" and (v or 0) > Stats[k] then Stats[k] = v; checkAchievements() end
end
getgenv().CoolHub_SetMax = _G.CoolHub_SetMax

--==================== Окно ====================
local W, H, TOP, SIDE = 580, 412, 56, 150

local Mini = mk("TextButton", { Size = UDim2.new(0, 46, 0, 46), Position = UDim2.new(0, 12, 0.5, -23), Text = "CH", Font = Enum.Font.GothamBlack, TextSize = 15, BackgroundColor3 = Color3.fromRGB(10,10,11), TextColor3 = Color3.new(1,1,1), Visible = false, ZIndex = 200, AutoButtonColor = false }, SG, 10, Color3.fromRGB(232,50,58), 1.4)

local Main = mk("Frame", { Size = UDim2.fromOffset(W, H), BackgroundColor3 = Color3.fromRGB(13,14,16), ZIndex = 100, ClipsDescendants = true }, SG, 14)
local mScale = Instance.new("UIScale", Main)

local Border = mk("Frame", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, ZIndex = 102 }, Main, 14, Color3.fromRGB(232,50,58), 1.4)
local bStroke = Border:FindFirstChildOfClass("UIStroke")
bStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
bStroke.LineJoinMode = Enum.LineJoinMode.Round

local function viewport()
	return workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(800, 450)
end

local function clampWindow()
	local vp, sc = viewport(), mScale.Scale
	local x = math.clamp(Main.AbsolutePosition.X, 6, math.max(6, vp.X - W * sc - 6))
	local y = math.clamp(Main.AbsolutePosition.Y, 40, math.max(40, vp.Y - H * sc - 10))
	Main.Position = UDim2.fromOffset(x, y)
end

local function computeScale()
	local vp = viewport()
	mScale.Scale = math.clamp(math.min((vp.Y - 24) / H, (vp.X - 16) / W, 1), 0.5, 1)
end

local function placeWindow()
	local vp, sc = viewport(), mScale.Scale
	Main.Position = UDim2.fromOffset(math.max(8, (vp.X - W * sc) / 2), math.max(40, (vp.Y - H * sc) / 2))
end

computeScale()
placeWindow()
bind(workspace:GetPropertyChangedSignal("CurrentCamera"), function() computeScale(); placeWindow() end)

--==================== Шапка ====================
local Top = mk("Frame", { Size = UDim2.new(1, 0, 0, TOP), BackgroundColor3 = Color3.fromRGB(16,17,19), BorderSizePixel = 0, ZIndex = 105 }, Main, 14)
local HeadTitle = mk("TextLabel", { Size = UDim2.new(1, -120, 1, 0), Position = UDim2.new(0, 18, 0, 0), BackgroundTransparency = 1, Text = "COOLHUB", Font = Enum.Font.GothamBlack, TextSize = 15, TextColor3 = Color3.new(1,1,1), TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 106 }, Top)

local minBtn = mk("TextButton", { Size = UDim2.new(0, 34, 0, 30), Position = UDim2.new(1, -80, 0.5, -15), Text = "—", Font = Enum.Font.GothamBold, TextSize = 14, BackgroundColor3 = Color3.fromRGB(32,33,37), TextColor3 = Color3.fromRGB(220,222,228), AutoButtonColor = false, ZIndex = 106 }, Top, 7)
local closeBtn = mk("TextButton", { Size = UDim2.new(0, 34, 0, 30), Position = UDim2.new(1, -42, 0.5, -15), Text = "X", Font = Enum.Font.GothamBlack, TextSize = 13, BackgroundColor3 = Color3.fromRGB(112,216,245), TextColor3 = Color3.fromRGB(12,16,20), AutoButtonColor = false, ZIndex = 106 }, Top, 7, nil, nil, "fill")

--==================== Сайдбар ====================
local Side = mk("Frame", { Size = UDim2.new(0, SIDE, 1, -TOP), Position = UDim2.new(0, 0, 0, TOP), BackgroundColor3 = Color3.fromRGB(10,11,12), BorderSizePixel = 0, ZIndex = 105 }, Main)
mk("Frame", { Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = Color3.fromRGB(38,40,46), BorderSizePixel = 0, ZIndex = 106 }, Side)

local navDefs = {
	{ icon = "🎮", text = "Все скрипты" },
	{ icon = "🛠", text = "Утилиты" },
	{ icon = "👤", text = "Профиль" },
	{ icon = "⚙", text = "Настройки" },
}
local navBtns = {}

for i, d in ipairs(navDefs) do
	local b = mk("TextButton", { Size = UDim2.new(1, -20, 0, 54), Position = UDim2.new(0, 10, 0, 12 + (i - 1) * 62), BackgroundColor3 = Color3.fromRGB(20,21,24), AutoButtonColor = false, Text = "", ZIndex = 106 }, Side, 12)
	local ic = mk("TextLabel", { Size = UDim2.new(0, 26, 1, 0), Position = UDim2.new(0, 10, 0, 0), BackgroundTransparency = 1, Text = d.icon, Font = Enum.Font.GothamBold, TextSize = 16, TextColor3 = Color3.fromRGB(112,216,245), ZIndex = 107 }, b)
	local tx = mk("TextLabel", { Size = UDim2.new(1, -44, 1, 0), Position = UDim2.new(0, 40, 0, 0), BackgroundTransparency = 1, Text = d.text, Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = Color3.fromRGB(112,216,245), TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 107 }, b)
	table.insert(navBtns, { btn = b, ic = ic, tx = tx })
end

mk("TextLabel", { Size = UDim2.new(1, -16, 0, 16), Position = UDim2.new(0, 10, 1, -22), BackgroundTransparency = 1, Text = "Shift — скрыть", Font = Enum.Font.Gotham, TextSize = 8, TextColor3 = Color3.fromRGB(92,95,102), ZIndex = 106 }, Side)

--==================== Контент ====================
local Content = mk("Frame", { Size = UDim2.new(1, -SIDE, 1, -TOP), Position = UDim2.new(0, SIDE, 0, TOP), BackgroundTransparency = 1, ZIndex = 104 }, Main)
local pages = {}

for i = 1, 4 do
	local page = mk("ScrollingFrame", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = Color3.fromRGB(70,73,80), CanvasSize = UDim2.new(0, 0, 0, 0), Visible = i == 1, ZIndex = 104 }, Content)
	local pad = Instance.new("UIPadding", page)
	pad.PaddingLeft = UDim.new(0, 12)
	pad.PaddingRight = UDim.new(0, 12)
	pad.PaddingTop = UDim.new(0, 12)
	pad.PaddingBottom = UDim.new(0, 16)
	table.insert(pages, page)
end

local function setTab(i)
	for k, p in ipairs(pages) do p.Visible = (k == i) end
	local t = activeTheme()
	for k, n in ipairs(navBtns) do
		local on = k == i
		n.btn.BackgroundColor3 = on and t.accent or Color3.fromRGB(20,21,24)
		n.ic.TextColor3 = on and t.accentText or t.accent
		n.tx.TextColor3 = on and t.accentText or t.accent
	end
end
for i, n in ipairs(navBtns) do bind(n.btn.MouseButton1Click, function() setTab(i) end) end

--==================== Модалка ====================
local ModalBg = mk("Frame", { Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = Color3.new(0,0,0), BackgroundTransparency = 0.55, Visible = false, ZIndex = 300 }, Main)
local Modal = mk("Frame", { Size = UDim2.new(0, 300, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Position = UDim2.new(0.5, 0, 0.5, 0), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = Color3.fromRGB(20,21,24), ZIndex = 301 }, ModalBg, 12, Color3.fromRGB(232,50,58), 1.2)
local mPad = Instance.new("UIPadding", Modal)
mPad.PaddingTop = UDim.new(0, 14)
mPad.PaddingBottom = UDim.new(0, 14)
mPad.PaddingLeft = UDim.new(0, 14)
mPad.PaddingRight = UDim.new(0, 14)
local ModalList = Instance.new("UIListLayout", Modal)
ModalList.Padding = UDim.new(0, 9)

local mTitle = mk("TextLabel", { Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 1, Text = "", Font = Enum.Font.GothamBlack, TextSize = 14, TextColor3 = Color3.new(1,1,1), TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true, ZIndex = 302 }, Modal)
local mBody = mk("TextLabel", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Text = "", Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = Color3.fromRGB(170,174,182), TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true, ZIndex = 302 }, Modal)
local mBtns = mk("Frame", { Size = UDim2.new(1, 0, 0, 32), BackgroundTransparency = 1, ZIndex = 302 }, Modal)
local btnYes = mk("TextButton", { Size = UDim2.new(0.5, -4, 1, 0), Text = "Запустить", Font = Enum.Font.GothamBold, TextSize = 12, BackgroundColor3 = Color3.fromRGB(112,216,245), TextColor3 = Color3.fromRGB(12,16,20), AutoButtonColor = false, ZIndex = 303 }, mBtns, 8, nil, nil, "fill")
local btnNo = mk("TextButton", { Size = UDim2.new(0.5, -4, 1, 0), Position = UDim2.new(0.5, 4, 0, 0), Text = "Отмена", Font = Enum.Font.GothamBold, TextSize = 12, BackgroundColor3 = Color3.fromRGB(32,33,37), TextColor3 = Color3.new(1,1,1), AutoButtonColor = false, ZIndex = 303 }, mBtns, 8)

local pending, loading = nil, false
local function openModal(title, body, confirmText, cb)
	mTitle.Text, mBody.Text, btnYes.Text = title, body, confirmText or "Запустить"
	pending, loading = cb, false
	ModalBg.Visible = true
end
local function closeModal() ModalBg.Visible = false; pending = nil end

bind(btnNo.MouseButton1Click, function() if not loading then closeModal() end end)
bind(ModalBg.InputBegan, function(inp) if inp.UserInputType == Enum.UserInputType.MouseButton1 and not loading then closeModal() end end)
bind(btnYes.MouseButton1Click, function()
	if not pending or loading then return end
	local fn = pending
	loading = true
	btnYes.Text = "ЗАГРУЗКА..."
	task.spawn(function()
		local ok, err = pcall(fn)
		if not ok then
			btnYes.Text = "ОШИБКА (F9)"
			warn("[CoolHub] " .. tostring(err))
			task.wait(1.6)
			loading = false
			btnYes.Text = "Запустить"
		else
			loading = false
			closeModal()
		end
	end)
end)

--==================== Драг ====================
local dragging, dragStart, startPos
bind(Top.InputBegan, function(inp)
	if inp.UserInputType ~= Enum.UserInputType.MouseButton1 and inp.UserInputType ~= Enum.UserInputType.Touch then return end
	dragging = true
	dragStart = inp.Position
	startPos = Main.AbsolutePosition
end)
bind(UserInputService.InputChanged, function(inp)
	if not dragging then return end
	if inp.UserInputType ~= Enum.UserInputType.MouseMovement and inp.UserInputType ~= Enum.UserInputType.Touch then return end
	local d = inp.Position - dragStart
	Main.Position = UDim2.fromOffset(startPos.X + d.X, startPos.Y + d.Y)
end)
bind(UserInputService.InputEnded, function(inp)
	if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
		if dragging then dragging = false; clampWindow() end
	end
end)

local collapsed = false
local function collapse() collapsed = true; Main.Visible = false; Mini.Visible = true end
local function expand() collapsed = false; Mini.Visible = false; Main.Visible = true; computeScale(); clampWindow() end
bind(minBtn.MouseButton1Click, collapse)
bind(Mini.MouseButton1Click, expand)
bind(closeBtn.MouseButton1Click, collapse)
bind(UserInputService.InputBegan, function(inp, gp)
	if gp then return end
	if inp.KeyCode == CONFIG.toggleKey then
		if collapsed then expand() else collapse() end
	elseif inp.KeyCode == Enum.KeyCode.Escape and ModalBg.Visible and not loading then
		closeModal()
	end
end)

--==================== Применение темы ====================
local function applyTheme()
	local t = activeTheme()
	for _, o in ipairs(paintStroke) do
		local st = o:FindFirstChildOfClass("UIStroke")
		if st then st.Color = t.accent end
	end
	for _, o in ipairs(paintGrad) do
		if o:IsA("UIGradient") then o.Color = ColorSequence.new(t.cardA, t.cardB) end
	end
	for _, o in ipairs(paintFill) do
		o.BackgroundColor3 = t.accent
		if o:IsA("TextButton") then o.TextColor3 = t.accentText end
	end
	bStroke.Color = t.border
	Main.BackgroundColor3 = t.panel
	Side.BackgroundColor3 = t.side
	HeadTitle.Text = t.header .. "  •  " .. getRankInfo()
end

--==================== Скрипты ====================
local scripts = {
	{ id = "sfoth", name = "Dark SFOTH", desc = "360° хитбокс, пресеты образов, авто-сбор мечей", file = "DarkSFOTH.lua", placeIds = { 114899836055363, 487316, 1215581239 } },
	{ id = "aftermath", name = "Aftermath", desc = "ESP игроков и генераторов, авто-починка, анти-инфекция", file = "AFTERMATH.lua", placeIds = { 100915453230971, 112900328111176, 13967662135 } },
	{ id = "residence", name = "Residence Massacre", desc = "ESP аномалий и генераторов, авто-ремонт, свет", file = "Residence.lua", placeIds = { 14437001043, 14896802601, 16667550979 } },
}

local function isHere(item)
	for _, id in ipairs(item.placeIds or {}) do if id == game.PlaceId then return true end end
	return false
end

local uniCache = {}
local function placeIcon(placeId, img)
	local uni = uniCache[placeId]
	if not uni then
		local ok, res = httpJson("https://apis.roblox.com/universes/v1/places/" .. placeId .. "/universe")
		if ok and type(res) == "string" then
			local ok2, data = pcall(function() return HttpService:JSONDecode(res) end)
			if ok2 and data and data.universeId then uni = data.universeId end
		end
		uniCache[placeId] = uni
	end
	if uni then img.Image = "rbxthumb://type=GameIcon&id=" .. tostring(uni) .. "&w=150&h=150"
	else img.Image = "rbxthumb://type=GameIcon&id=" .. tostring(placeId) .. "&w=150&h=150" end
end

local function launch(item)
	local code = getRepoFile(item.file)
	local fn, err = compile(code)
	if not fn then error(err) end
	fn()
	Stats.runsTotal += 1
	if item.id == "sfoth" then Stats.runsSfoth += 1 elseif item.id == "aftermath" then Stats.runsAftermath += 1 elseif item.id == "residence" then Stats.runsResidence += 1 end
	saveStats()
	checkAchievements()
	syncFirebase()
	if CONFIG.collapseOnLaunch then collapse() end
end

local grid = Instance.new("UIGridLayout", pages[1])
grid.CellSize = UDim2.new(0, 192, 0, 152)
grid.CellPadding = UDim2.new(0, 10, 0, 10)
grid.SortOrder = Enum.SortOrder.LayoutOrder
grid.HorizontalAlignment = Enum.HorizontalAlignment.Center
local function syncCanvas()
	pages[1].CanvasSize = UDim2.new(0, 0, 0, grid.AbsoluteContentSize.Y + 24)
end
syncCanvas()
bind(grid:GetPropertyChangedSignal("AbsoluteContentSize"), syncCanvas)

local order = 0
for _, item in ipairs(scripts) do
	order += 1
	local okCard, errCard = pcall(function()
		local here = isHere(item)
		local card = mk("Frame", { Size = UDim2.new(0, 192, 0, 152), LayoutOrder = order, BackgroundColor3 = Color3.fromRGB(20,21,24), ClipsDescendants = true, ZIndex = 2 }, pages[1], 12, here and Color3.new(1,1,1) or Color3.fromRGB(58,61,68), here and 1.8 or 1)

		local cg = Instance.new("UIGradient", card)
		cg.Rotation = 90
		cg.Color = ColorSequence.new(Color3.fromRGB(31,32,37), Color3.fromRGB(16,17,19))
		table.insert(paintGrad, cg)

		local icon = mk("ImageLabel", { Size = UDim2.new(0, 54, 0, 54), Position = UDim2.new(0, 10, 0, 10), BackgroundColor3 = Color3.fromRGB(24,25,29), Image = "", ZIndex = 3 }, card, 10)
		mk("TextLabel", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = string.upper(string.sub(item.name, 1, 1)), Font = Enum.Font.GothamBlack, TextSize = 20, TextColor3 = Color3.fromRGB(120,124,132), ZIndex = 4 }, icon)
		task.spawn(function() pcall(placeIcon, item.placeIds[1], icon) end)

		mk("TextLabel", { Size = UDim2.new(1, -78, 0, 18), Position = UDim2.new(0, 70, 0, 12), BackgroundTransparency = 1, Text = item.name, Font = Enum.Font.GothamBlack, TextSize = 12, TextColor3 = Color3.new(1,1,1), TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 4 }, card)

		if here then
			mk("TextLabel", { Size = UDim2.new(0, 44, 0, 15), Position = UDim2.new(1, -52, 0, 12), BackgroundColor3 = Color3.fromRGB(26,56,66), Text = "ЗДЕСЬ", Font = Enum.Font.GothamBlack, TextSize = 7, TextColor3 = Color3.new(1,1,1), ZIndex = 5 }, card, 4)
		end

		mk("TextLabel", { Size = UDim2.new(1, -80, 0, 36), Position = UDim2.new(0, 70, 0, 34), BackgroundTransparency = 1, Text = item.desc, Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = Color3.fromRGB(165,169,177), TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 4 }, card)

		local start = mk("TextButton", { Size = UDim2.new(1, -20, 0, 32), Position = UDim2.new(0, 10, 1, -42), Text = "Старт", Font = Enum.Font.GothamBold, TextSize = 11, BackgroundColor3 = Color3.fromRGB(112,216,245), TextColor3 = Color3.fromRGB(12,16,20), AutoButtonColor = false, ZIndex = 5 }, card, 7, nil, nil, "fill")
		bind(start.MouseButton1Click, function()
			openModal(item.name, item.desc .. "\n\nФайл: " .. item.file, "Запустить", function() launch(item) end)
		end)
	end)
	if not okCard then warn("[CoolHub] карточка " .. item.id .. ": " .. tostring(errCard)) end
end

--==================== Утилиты ====================
local function buildUtils()
	local lay = Instance.new("UIListLayout", pages[2])
	lay.Padding = UDim.new(0, 8)
	lay.SortOrder = Enum.SortOrder.LayoutOrder
	local function upd() pages[2].CanvasSize = UDim2.new(0, 0, 0, lay.AbsoluteContentSize.Y + 24) end
	upd()
	bind(lay:GetPropertyChangedSignal("AbsoluteContentSize"), upd)

	local utilList = {
		{ "🔄 Переподключиться", function() TeleportService:Teleport(game.PlaceId, LP) end },
		{ "🌐 Сменить сервер", function()
			local ok, res = httpJson("https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100")
			if not ok or type(res) ~= "string" then error("нет ответа") end
			local data = HttpService:JSONDecode(res)
			for _, s in ipairs(data.data or {}) do
				if s.playing < s.maxPlayers and s.id ~= game.JobId then TeleportService:TeleportToPlaceInstance(game.PlaceId, s.id, LP); return end
			end
			error("свободных серверов нет")
		end },
		{ "📋 Скопировать ссылку", function()
			if setclipboard then setclipboard("https://www.roblox.com/games/" .. game.PlaceId) end
			Stats.copied += 1; toast("Ссылка скопирована"); saveStats(); checkAchievements()
		end },
		{ "💡 Полная яркость", function() Lighting.Brightness = 2.4; Lighting.ClockTime = 14; Lighting.Ambient = Color3.fromRGB(150,150,150) end },
		{ "♻️ Сбросить персонажа", function() if LP.Character then LP.Character:BreakJoints() end; Stats.resets += 1; checkAchievements() end },
		{ "🛰️ Инфо о сервере", function() toast("JobId: " .. string.sub(game.JobId, 1, 12)) end },
		{ "🧹 Убрать хаб", function() SG:Destroy() end },
	}

	for i, u in ipairs(utilList) do
		local b = mk("TextButton", { Size = UDim2.new(1, 0, 0, 36), LayoutOrder = i, Text = "  " .. u[1], Font = Enum.Font.GothamBold, TextSize = 11, BackgroundColor3 = Color3.fromRGB(20,21,24), TextColor3 = Color3.new(1,1,1), TextXAlignment = Enum.TextXAlignment.Left, AutoButtonColor = false }, pages[2], 9, Color3.fromRGB(56,59,66), 1)
		bind(b.MouseButton1Click, function()
			Stats.utilClicks += 1
			checkAchievements()
			saveStats()
			local ok, err = pcall(u[2])
			if not ok then toast("Ошибка: " .. tostring(err)) end
		end)
	end
end
local okU, errU = pcall(buildUtils)
if not okU then warn("[CoolHub] утилиты: " .. tostring(errU)) end

--==================== Профиль ====================
local function buildProfile()
	local lay = Instance.new("UIListLayout", pages[3])
	lay.Padding = UDim.new(0, 8)
	lay.SortOrder = Enum.SortOrder.LayoutOrder
	local function upd() pages[3].CanvasSize = UDim2.new(0, 0, 0, lay.AbsoluteContentSize.Y + 24) end
	upd()
	bind(lay:GetPropertyChangedSignal("AbsoluteContentSize"), upd)

	local PCard = mk("Frame", { Size = UDim2.new(1, 0, 0, 88), BackgroundColor3 = Color3.fromRGB(20,21,24) }, pages[3], 12, Color3.fromRGB(56,59,66), 1)
	local AvHolder = mk("Frame", { Size = UDim2.new(0, 60, 0, 60), Position = UDim2.new(0, 12, 0.5, -30), BackgroundColor3 = Color3.fromRGB(26,27,31) }, PCard, 99)
	local avStroke = Instance.new("UIStroke", AvHolder)
	avStroke.Thickness = 2.4
	avStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	local avGrad = Instance.new("UIGradient", avStroke)
	avGrad.Color = ColorSequence.new(Color3.fromRGB(240,240,240), Color3.fromRGB(130,130,130))
	mk("ImageLabel", { Size = UDim2.new(1, -4, 1, -4), Position = UDim2.new(0, 2, 0, 2), BackgroundTransparency = 1, Image = "rbxthumb://type=AvatarHeadShot&id=" .. LP.UserId .. "&w=150&h=150" }, AvHolder, 99)

	mk("TextLabel", { Size = UDim2.new(1, -90, 0, 18), Position = UDim2.new(0, 82, 0, 12), BackgroundTransparency = 1, Text = LP.DisplayName, Font = Enum.Font.GothamBlack, TextSize = 13, TextColor3 = Color3.new(1,1,1), TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, PCard)
	local rankLbl = mk("TextLabel", { Size = UDim2.new(1, -90, 0, 16), Position = UDim2.new(0, 82, 0, 32), BackgroundTransparency = 1, Text = "", Font = Enum.Font.GothamBold, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left }, PCard)
	local achLbl = mk("TextLabel", { Size = UDim2.new(1, -90, 0, 14), Position = UDim2.new(0, 82, 0, 52), BackgroundTransparency = 1, Text = "", Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = Color3.fromRGB(150,154,162), TextXAlignment = Enum.TextXAlignment.Left }, PCard)

	local function refresh()
		local rank, col = getRankInfo()
		rankLbl.Text, rankLbl.TextColor3 = "РАНГ: " .. rank, col
		achLbl.Text = "Достижений: " .. countUnlocked() .. " / " .. #achList
		local f = frameById(Stats.equipped)
		avGrad.Color = ColorSequence.new(f.c1, f.c2)
		avStroke.Thickness = f.thick
	end
	refresh()

	local lbBtn = mk("TextButton", { Size = UDim2.new(1, 0, 0, 34), Text = "🏆 Лидерборд", Font = Enum.Font.GothamBold, TextSize = 11, BackgroundColor3 = Color3.fromRGB(22,23,26), TextColor3 = Color3.fromRGB(255,215,90), AutoButtonColor = false }, pages[3], 9, Color3.fromRGB(80,68,26), 1)
	mk("TextLabel", { Size = UDim2.new(1, 0, 0, 16), BackgroundTransparency = 1, Text = "РАМКИ", Font = Enum.Font.GothamBlack, TextSize = 10, TextColor3 = Color3.fromRGB(160,164,172), TextXAlignment = Enum.TextXAlignment.Left }, pages[3])

	for i, f in ipairs(frames) do
		local locked = f.achKey and not Stats.unlocked[f.achKey]
		local row = mk("TextButton", { Size = UDim2.new(1, 0, 0, 44), LayoutOrder = 100 + i, BackgroundColor3 = Color3.fromRGB(20,21,24), AutoButtonColor = false, Text = "" }, pages[3], 9, locked and Color3.fromRGB(50,52,58) or f.c1, 1)
		local sw = mk("Frame", { Size = UDim2.new(0, 30, 0, 30), Position = UDim2.new(0, 9, 0.5, -15), BackgroundColor3 = Color3.fromRGB(13,14,16) }, row, 15, f.c1, f.thick)
		local sg = Instance.new("UIGradient", sw:FindFirstChildOfClass("UIStroke"))
		sg.Color = ColorSequence.new(f.c1, f.c2)
		mk("TextLabel", { Size = UDim2.new(1, -104, 0, 15), Position = UDim2.new(0, 46, 0, 8), BackgroundTransparency = 1, Text = f.name, Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = locked and Color3.fromRGB(150,154,162) or Color3.new(1,1,1), TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, row)
		mk("TextLabel", { Size = UDim2.new(1, -104, 0, 13), Position = UDim2.new(0, 46, 0, 25), BackgroundTransparency = 1, Text = Stats.equipped == f.id and "НАДЕТА" or (locked and "ЗАКРЫТА" or "ОТКРЫТА"), Font = Enum.Font.Gotham, TextSize = 9, TextColor3 = Stats.equipped == f.id and Color3.fromRGB(120,255,160) or Color3.fromRGB(120,124,132), TextXAlignment = Enum.TextXAlignment.Left }, row)
		mk("TextButton", { Size = UDim2.new(0, 50, 0, 24), Position = UDim2.new(1, -58, 0.5, -12), Text = "Надеть", Font = Enum.Font.GothamBold, TextSize = 10, BackgroundColor3 = Color3.fromRGB(34,35,39), TextColor3 = Color3.new(1,1,1), AutoButtonColor = false }, row, 6)
		bind(row.MouseButton1Click, function()
			Stats.equipped = f.id
			Stats.framesUsed += 1
			saveStats()
			checkAchievements()
			refresh()
			toast((locked and "Примерка (закрыта): " or "Надета: ") .. f.name)
		end)
	end

	lbBtn.MouseButton1Click:Connect(function()
		openModal("Лидерборд", "Загрузка...", "Обновить", function()
			local ok, body = httpJson(CONFIG.firebase .. "/users.json?orderBy=\"points\"&limitToLast=20")
			if not ok or type(body) ~= "string" then mBody.Text = "Не удалось загрузить." return end
			local ok2, data = pcall(function() return HttpService:JSONDecode(body) end)
			if not ok2 or type(data) ~= "table" then mBody.Text = "Пусто." return end
			local list = {}
			for uid, rec in pairs(data) do
				if type(rec) == "table" then table.insert(list, { name = rec.name or "?", points = tonumber(rec.points) or 0 }) end
			end
			table.sort(list, function(a, b) return a.points > b.points end)
			if #list == 0 then mBody.Text = "Пока никого нет." return end
			local out = {}
			for i2, r in ipairs(list) do
				if i2 > 12 then break end
				table.insert(out, i2 .. ". " .. r.name .. " — " .. r.points)
			end
			mBody.Text = table.concat(out, "\n")
		end)
	end)
end
local okP, errP = pcall(buildProfile)
if not okP then warn("[CoolHub] профиль: " .. tostring(errP)) end

--==================== Настройки ====================
local function buildSettings()
	local lay = Instance.new("UIListLayout", pages[4])
	lay.Padding = UDim.new(0, 8)
	lay.SortOrder = Enum.SortOrder.LayoutOrder
	local function upd() pages[4].CanvasSize = UDim2.new(0, 0, 0, lay.AbsoluteContentSize.Y + 24) end
	upd()
	bind(lay:GetPropertyChangedSignal("AbsoluteContentSize"), upd)

	local n = 0
	local function row(label, text, cb)
		n += 1
		local r = mk("Frame", { Size = UDim2.new(1, 0, 0, 40), LayoutOrder = n, BackgroundColor3 = Color3.fromRGB(20,21,24) }, pages[4], 9, Color3.fromRGB(56,59,66), 1)
		mk("TextLabel", { Size = UDim2.new(1, -100, 1, 0), Position = UDim2.new(0, 10, 0, 0), BackgroundTransparency = 1, Text = label, Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = Color3.new(1,1,1), TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, r)
		local b = mk("TextButton", { Size = UDim2.new(0, 84, 0, 26), Position = UDim2.new(1, -92, 0.5, -13), Text = text, Font = Enum.Font.GothamBold, TextSize = 10, BackgroundColor3 = Color3.fromRGB(34,35,39), TextColor3 = Color3.new(1,1,1), AutoButtonColor = false }, r, 6)
		bind(b.MouseButton1Click, cb)
		return b
	end

	local themeBtn = row("Тема оформления", Themes[Stats.theme] and Themes[Stats.theme].label or "Зима", function()
		local cur = table.find(themeKeys, Stats.theme)
		local nxt = themeKeys[(cur or 0) % #themeKeys + 1]
		Stats.theme = nxt
		Stats.themesUsed += 1
		applyTheme()
		themeBtn.Text = Themes[nxt].label
		saveStats()
		checkAchievements()
	end)

	row("Сворачивать после запуска", CONFIG.collapseOnLaunch and "Вкл" or "Выкл", function()
		CONFIG.collapseOnLaunch = not CONFIG.collapseOnLaunch
		toast(CONFIG.collapseOnLaunch and "Автосворачивание вкл" or "Автосворачивание выкл")
	end)

	row("Синхронизация", "Отправить", function()
		toast(syncFirebase() and "Профиль отправлен" or "Не удалось отправить")
	end)

	row("Сбросить прогресс", "Сброс", function()
		openModal("Сброс прогресса", "Достижения, рамки и статистика будут обнулены.", "Сбросить", function()
			Stats = defaults()
			Stats.unlocked = {}
			saveStats()
			applyTheme()
			toast("Прогресс сброшен")
		end)
	end)

	row("Перезагрузить лоадер", "Reload", function()
		SG:Destroy()
		local fn = compile(getRepoFile("Loader.lua"))
		if fn then fn() else error("не удалось перезагрузить") end
	end)
end
local okS, errS = pcall(buildSettings)
if not okS then warn("[CoolHub] настройки: " .. tostring(errS)) end

--==================== Firebase ====================
function syncFirebase()
	if not LP.UserId or LP.UserId == 0 then return false end
	return httpJson(CONFIG.firebase .. "/users/" .. LP.UserId .. ".json", "PUT", {
		name = LP.DisplayName,
		points = countUnlocked() * 10 + Stats.runsTotal + math.floor(Stats.minutesTotal / 5),
		rank = getRankInfo(),
		frame = Stats.equipped,
		ach = countUnlocked(),
		seen = os.time(),
	})
end

--==================== Цикл ====================
local acc, minuteAcc, airTime, lastPos = 0, 0, 0, nil

bind(LP.CharacterAdded, function(ch)
	lastPos, airTime = nil, 0
	local tag = Instance.new("BillboardGui")
	tag.Name = "CoolHub_UserTag"
	tag.Size = UDim2.new(0, 120, 0, 20)
	tag.StudsOffset = Vector3.new(0, 2.6, 0)
	tag.AlwaysOnTop = true
	local t = Instance.new("TextLabel", tag)
	t.Size = UDim2.new(1, 0, 1, 0)
	t.BackgroundTransparency = 1
	t.Text = "CoolHub"
	t.Font = Enum.Font.GothamBlack
	t.TextSize = 11
	t.TextColor3 = Color3.fromRGB(235,235,235)
	tag.Parent = ch:WaitForChild("Head")
end)

bind(RunService.Heartbeat, function(dt)
	local ch = LP.Character
	if not ch then return end
	local hrp = ch:FindFirstChild("HumanoidRootPart")
	local hum = ch:FindFirstChildOfClass("Humanoid")
	if not hrp or not hum then return end

	if lastPos then
		local d = (Vector3.new(hrp.Position.X, 0, hrp.Position.Z) - Vector3.new(lastPos.X, 0, lastPos.Z)).Magnitude
		if d < 60 then Stats.movedDist = (Stats.movedDist or 0) + d end
	end
	lastPos = hrp.Position

	if hum.FloorMaterial == Enum.Material.Air then
		airTime += dt
		if airTime > Stats.maxAirStreak then Stats.maxAirStreak = airTime; checkAchievements() end
	else
		airTime = 0
	end

	acc += dt
	minuteAcc += dt
	if minuteAcc >= 60 then
		minuteAcc -= 60
		Stats.minutesTotal += 1
		checkAchievements()
		saveStats()
	end

	if acc >= 0.4 then
		acc = 0
		HeadTitle.Text = activeTheme().header .. "  •  " .. countUnlocked() .. "/" .. #achList
	end
end)

task.spawn(function()
	while SG.Parent do
		local n = 0
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= LP and p:GetAttribute("CoolHub") then n += 1 end
		end
		if n > Stats.maxHubPeers then Stats.maxHubPeers = n; checkAchievements() end
		task.wait(6)
	end
end)

task.spawn(function()
	if LP:GetAttribute("CoolHub") == nil then LP:SetAttribute("CoolHub", true) end
	while SG.Parent do
		pcall(syncFirebase)
		task.wait(CONFIG.syncInterval)
	end
end)

--==================== Старт ====================
Stats.sessions += 1
saveStats()
setTab(1)
applyTheme()
checkAchievements()
toast("CoolHub загружен")
bind(SG.Destroying, saveStats)
