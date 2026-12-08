--[[ CoolHub Loader ]]
local new, rgb, ud, off, E, W1 = Instance.new, Color3.fromRGB, UDim2.new, UDim2.fromOffset, Enum, Color3.new(1,1,1)

local CONFIG = {
	repo = "ilianazarov2011-ui/CoolHub",
	branch = "main",
	firebase = "https://very-cool-946a4-default-rtdb.firebaseio.com",
	toggleKey = E.KeyCode.RightShift,
	collapseOnLaunch = true,
	syncInterval = 60,
}

local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local UIS = game:GetService("UserInputService")
local Http = game:GetService("HttpService")
local TS = game:GetService("TweenService")
local RS = game:GetService("RunService")
local TPS = game:GetService("TeleportService")
local MPS = game:GetService("MarketplaceService")
local LP = Players.LocalPlayer

local REQ = (syn and syn.request) or http_request or request or (http and http.request)
local SAVE = "CoolHub_stats.json"
local UID = tostring(LP.UserId)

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

local function nameVariants(name)
	local out, seen = { name }, { [name] = true }
	local base, ext = string.match(name, "^(.+)%.(%a+)$")
	if not base then return out end
	for _, cand in ipairs({ string.lower(base), string.upper(base), string.lower(string.sub(base,1,1)) .. string.sub(base,2) }) do
		for _, e in ipairs({ ext, string.upper(ext), string.lower(ext) }) do
			local full = cand .. "." .. e
			if not seen[full] then seen[full] = true; table.insert(out, full) end
		end
	end
	return out
end

local function getRepoFile(name)
	local lastErr = "файл не найден: " .. name
	for _, variant in ipairs(nameVariants(name)) do
		for _, tpl in ipairs(MIRRORS) do
			local url = string.format(tpl, CONFIG.repo, CONFIG.branch, variant) .. "?t=" .. tostring(os.time())
			local body = httpGet(url)
			if looksLikeCode(body) then return body end
			lastErr = "не удалось получить " .. variant
		end
	end
	error(lastErr)
end

local compile = loadstring or load

local function fbUrl(path)
	return CONFIG.firebase .. path .. ".json"
end

local function fbRequest(path, method, payload)
	local url = fbUrl(path)
	local body = payload and Http:JSONEncode(payload) or nil
	if REQ then
		local ok, res = pcall(function()
			return REQ({ Url = url, Method = method, Headers = { ["Content-Type"] = "application/json" }, Body = body })
		end)
		if ok and res then return res.Body or res.body end
	end
	local ok2, res2 = pcall(function()
		if method == "PUT" then return Http:RequestAsync({ Url = url, Method = method, Headers = { ["Content-Type"] = "application/json" }, Body = body })
		end
		return Http:GetAsync(url)
	end)
	if ok2 and res2 then return type(res2) == "table" and res2.Body or res2 end
	return nil
end

--==================== Данные ====================
local function defaults()
	return {
		runsTotal = 0, runsSfoth = 0, runsAftermath = 0, runsResidence = 0,
		genRepairs = 0, repairs = 0, utilClicks = 0, sessions = 0,
		teleports = 0, minutesTotal = 0, maxHubPeers = 0, maxAirStreak = 0,
		resets = 0, framesUsed = 0, copied = 0,
		themesUsed = 0, playDays = 0, maxStreak = 0, dualScript = false,
		usedGojo = false, usedBigJoin = false, bestLbRank = 9999,
		unlocked = {}, equipped = "default", theme = "auto",
	}
end

local Stats = defaults()
local achCountUnlocked = 0

local function saveStats()
	if not writefile then return end
	pcall(function() writefile(SAVE, Http:JSONEncode(Stats)) end)
end

if isfile and isfile(SAVE) then
	local ok, raw = pcall(function() return readfile(SAVE) end)
	if ok and raw then
		local ok2, data = pcall(function() return Http:JSONDecode(raw) end)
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
A("t200h", "🗿 Живая легенда", "Провести в хабе 200 часов", "minutesTotal", 12000)
A("r1", "🚀 Первый запуск", "Запустить любой скрипт", "runsTotal", 1)
A("r3", "🎯 Три запуска", "Запустить скрипты 3 раза", "runsTotal", 3)
A("r5", "🎮 Пять запусков", "Запустить скрипты 5 раз", "runsTotal", 5)
A("r10", "🕹️ Десять запусков", "Запустить скрипты 10 раз", "runsTotal", 10)
A("r25", "📀 Двадцать пять", "Запустить скрипты 25 раз", "runsTotal", 25)
A("r50", "💿 Пятьдесят", "Запустить скрипты 50 раз", "runsTotal", 50)
A("r100", "🗄️ Сто запусков", "Запустить скрипты 100 раз", "runsTotal", 100)
A("r250", "🏆 Двести пятьдесят", "Запустить скрипты 250 раз", "runsTotal", 250)
A("r500", "🧨 Пятьсот", "Запустить скрипты 500 раз", "runsTotal", 500)
A("r777", "🎰 Семьсот семьдесят семь", "Запустить скрипты 777 раз", "runsTotal", 777)
A("r1000", "👑 Тысячник", "Запустить скрипты 1 000 раз", "runsTotal", 1000)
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
A("ludoman", "🎰 Лудоман", "Открыть 20 рамок-ачивок", "framesUsed", 20)
A("chair", "👑 Абсолютный стул", "Открыть 85 достижений", "achCount", 85)
A("plat", "💎 Платина", "Открыть все достижения", "achCount", #achList)

--==================== Рамки ====================
local frames = {}
local function F(id, name, c1, c2, thick, fx, achKey)
	table.insert(frames, { id = id, name = name, c1 = c1, c2 = c2, thick = thick, fx = fx, achKey = achKey })
end

F("default", "Стандарт", rgb(240,240,240), rgb(130,130,130), 2)
F("rookie", "Росток", rgb(95,235,140), rgb(35,145,80), 2.4, nil, "t15m")
F("regular", "Постоялец", rgb(80,210,255), rgb(30,115,220), 2.6, nil, "t1h")
F("veteran", "Ветеран", rgb(255,155,45), rgb(215,50,35), 2.8, "sparks", "t12h")
F("master", "Мастер", rgb(195,90,255), rgb(95,45,210), 3.0, "sparks", "t48h")
F("legend", "Легенда", rgb(255,215,90), rgb(200,110,20), 3.1, "sparks", "t100h")
F("champion", "Чемпион", rgb(120,255,200), rgb(20,160,120), 3.2, "prism", "r50")
F("mythic", "Мифик", rgb(255,90,140), rgb(120,20,90), 3.2, "prism", "r100")
F("love", "Валентин", rgb(255,140,190), rgb(210,40,110), 3.0, "sparks", "ach50")
F("void", "Пустота", rgb(80,80,110), rgb(10,10,20), 3.4, "void", "af25")
F("prism", "Призма", rgb(255,120,255), rgb(90,200,255), 3.4, "prism", "res10")
F("infinity", "Бесконечность", rgb(120,255,255), rgb(60,90,255), 3.5, "infinity", "gen50")
F("jackpot", "Джекпот", rgb(255,225,80), rgb(255,140,20), 3.5, "jackpot", "ludoman")
F("crown", "Корона", rgb(255,240,120), rgb(200,140,20), 3.6, "crown", "ach70")
F("top3", "Топ-3 лидерборда", rgb(255,195,90), rgb(195,115,45), 3.0, nil, "peer1")
F("top1", "Король лидерборда", rgb(255,235,85), rgb(255,155,20), 3.4, "sparks", "peer5")
F("chair", "Абсолютный стул", rgb(255,230,75), rgb(255,120,25), 3.4, "sparks", "chair")
F("plat", "Абсолютная платина", rgb(220,250,255), rgb(255,210,115), 3.5, "infinity", "plat")
F("dev", "Разработчик", rgb(120,255,150), rgb(20,120,60), 3.0, "prism", nil)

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
	if n >= 85 then return "ПЛАТИНА", rgb(220,250,255) end
	if n >= 70 then return "ЛЕГЕНДА", rgb(255,215,90) end
	if n >= 50 then return "МАСТЕР", rgb(195,90,255) end
	if n >= 30 then return "ВЕТЕРАН", rgb(255,155,45) end
	if n >= 15 then return "БОЕЦ", rgb(80,210,255) end
	if n >= 5 then return "НОВИЧОК", rgb(95,235,140) end
	return "ГОСТЬ", rgb(160,160,160)
end

local function getAchCur(a)
	if a.stat == "achCount" then return countUnlocked() end
	if a.stat == "dualScript" then return Stats.dualScript and 1 or 0 end
	if a.stat == "usedGojo" then return Stats.usedGojo and 1 or 0 end
	if a.stat == "usedBigJoin" then return Stats.usedBigJoin and 1 or 0 end
	return tonumber(Stats[a.stat]) or 0
end

local function frameUnlocked(f)
	if not f.achKey then return true end
	return Stats.unlocked[f.achKey] == true
end

--==================== Темы ====================
local Themes = {
	standard = { label = "🖤 Стандарт", header = "COOLHUB // CLASSIC", accent = rgb(232,232,236), accentText = rgb(12,12,14), cardA = rgb(22,23,26), cardB = rgb(30,31,35), cardStroke = rgb(74,76,82), btnBg = rgb(30,31,35), btnText = rgb(232,232,236), border = rgb(228,230,236), panel = rgb(12,13,15), side = rgb(15,16,18), glowT = 0.9 },
	winter = { label = "🎄 Зима", header = "🎄 COOLHUB // WINTER", accent = rgb(125,220,255), accentText = rgb(10,16,24), cardA = rgb(18,26,36), cardB = rgb(26,40,54), cardStroke = rgb(70,140,180), btnBg = rgb(22,40,54), btnText = rgb(160,235,255), border = rgb(255,60,80), panel = rgb(10,14,20), side = rgb(12,18,26), glowT = 0.86 },
	halloween = { label = "🎃 Хэллоуин", header = "🎃 COOLHUB // SPOOKY", accent = rgb(255,140,35), accentText = rgb(14,10,6), cardA = rgb(28,18,10), cardB = rgb(42,26,12), cardStroke = rgb(190,90,30), btnBg = rgb(40,26,12), btnText = rgb(255,180,90), border = rgb(165,55,255), panel = rgb(14,10,8), side = rgb(20,12,8), glowT = 0.86 },
	valentine = { label = "💖 Валентин", header = "💖 COOLHUB // LOVE", accent = rgb(255,115,175), accentText = rgb(18,8,12), cardA = rgb(30,14,22), cardB = rgb(44,20,32), cardStroke = rgb(200,70,130), btnBg = rgb(42,20,30), btnText = rgb(255,170,205), border = rgb(255,120,180), panel = rgb(16,9,13), side = rgb(22,11,17), glowT = 0.86 },
}
local themeKeys = { "standard", "winter", "halloween", "valentine" }
local function seasonTheme()
	local m, d = tonumber(os.date("%m")) or 1, tonumber(os.date("%d")) or 1
	if (m == 10 and d >= 20) or (m == 11 and d <= 5) then return "halloween" end
	if m == 12 or m == 1 then return "winter" end
	if m == 2 and d >= 10 and d <= 18 then return "valentine" end
	return "standard"
end
local function activeTheme()
	local t = Themes[Stats.theme]
	if t then return t end
	return Themes[seasonTheme()]
end

--==================== База ====================
local function toast(title, kind)
	if not Toast or not Toast.Parent then return end
	Toast.Visible = true
	toastHead.Text = kind or "УВЕДОМЛЕНИЕ"
	toastBody.Text = title
	local col = (kind == "ОШИБКА") and rgb(232,50,58) or rgb(255,215,70)
	Toast:FindFirstChildOfClass("UIStroke").Color = col
	toastBar.BackgroundColor3 = col
	Toast.Position = ud(0.5, 0, 1, 96)
	tw(Toast, 0.3, { Position = ud(0.5, 0, 1, 76) }, E.EasingStyle.Back)
	task.delay(3.2, function()
		if not Toast.Parent then return end
		tw(Toast, 0.25, { Position = ud(0.5, 0, 1, 96) })
		task.delay(0.26, function() if Toast.Parent then Toast.Visible = false end end)
	end)
end

local function checkAchievements()
	for _, a in ipairs(achList) do
		if not Stats.unlocked[a.key] and getAchCur(a) >= a.goal then
			Stats.unlocked[a.key] = true
			achCountUnlocked = countUnlocked()
			toast(a.name .. " — открыто!", "ДОСТИЖЕНИЕ")
			saveStats()
			pcall(syncFirebase)
			pcall(refreshFrames)
		end
	end
end

--==================== Firebase ====================
function syncFirebase()
	if not CONFIG.firebase or CONFIG.firebase:find("YOUR-PROJECT") then return end
	local rank = getRankInfo()
	fbRequest("/users/" .. UID, "PUT", {
		name = LP.DisplayName,
		rank = rank,
		ach = countUnlocked(),
		total = #achList,
		minutes = Stats.minutesTotal,
		runs = Stats.runsTotal,
		frame = Stats.equipped,
		theme = Stats.theme,
		ts = os.time(),
		stats = Stats,
	})
end

--==================== UI ====================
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

local SG = new("ScreenGui")
SG.Name, SG.ResetOnSpawn, SG.IgnoreGuiInset, SG.DisplayOrder = "CoolHub_Loader", false, true, 10000
SG.ZIndexBehavior = E.ZIndexBehavior.Sibling
SG.Parent = guiParent
bind(SG.Destroying, function() for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end end)

local paintStroke, paintFill, paintGlow, cardParts, achRows = {}, {}, {}, {}, {}

local function mk(cls, props, parent, rad, sc, th, kind)
	local o = new(cls)
	for k, v in pairs(props or {}) do o[k] = v end
	if rad then new("UICorner", o).CornerRadius = UDim.new(0, rad) end
	if sc then
		local st = new("UIStroke", o)
		st.Color, st.Thickness = sc, th or 1
		st.ApplyStrokeMode, st.LineJoinMode = E.ApplyStrokeMode.Border, E.LineJoinMode.Round
	end
	if parent then o.Parent = parent end
	if kind == "stroke" then table.insert(paintStroke, o)
	elseif kind == "fill" then table.insert(paintFill, o)
	elseif kind == "glow" then table.insert(paintGlow, o) end
	return o
end

local function L(p, props) return mk("TextLabel", props, p) end
local function B(p, props, rad, sc, th) return mk("TextButton", props, p, rad, sc, th) end
local function FR(p, props, rad, sc, th) return mk("Frame", props, p, rad, sc, th) end

local function tw(o, t, props, style, dir)
	local a = TS:Create(o, TweenInfo.new(t, style or E.EasingStyle.Quint, dir or E.EasingDirection.Out), props)
	a:Play()
	return a
end

local pressBase, pressBusy, strokeBase = setmetatable({}, { __mode = "k" }), setmetatable({}, { __mode = "k" }), setmetatable({}, { __mode = "k" })

local function pressScale(o, amount)
	if pressBusy[o] then return end
	pressBusy[o] = true
	amount = amount or 0.965
	local base = pressBase[o]
	if not base then base = o.Size; pressBase[o] = base end
	tw(o, 0.07, { Size = ud(base.X.Scale * amount, base.X.Offset * amount, base.Y.Scale * amount, base.Y.Offset * amount) }, E.EasingStyle.Quad)
	task.delay(0.08, function()
		tw(o, 0.2, { Size = base }, E.EasingStyle.Back)
		task.delay(0.2, function() pressBusy[o] = nil end)
	end)
end

local function ripple(btn, col)
	local corner = btn:FindFirstChildOfClass("UICorner")
	local rad = corner and corner.CornerRadius.Offset or 8
	local r = FR(btn, { Size = off(8,8), Position = ud(0.5,-4,0.5,-4), BackgroundColor3 = col or W1, BackgroundTransparency = 0.72, BorderSizePixel = 0, ZIndex = btn.ZIndex + 1 }, 99)
	tw(r, 0.42, { Size = off(rad * 6, rad * 6), Position = ud(0.5,-rad * 3,0.5,-rad * 3), BackgroundTransparency = 1 })
	task.delay(0.45, function() r:Destroy() end)
end

local function flashStroke(o, col, thick)
	local st = o:FindFirstChildOfClass("UIStroke")
	if not st then return end
	local baseCol, baseThick = strokeBase[o], strokeBase[o .. "t"]
	if not baseCol then baseCol = st.Color; baseThick = st.Thickness; strokeBase[o] = baseCol; strokeBase[o .. "t"] = baseThick end
	st.Color, st.Thickness = col, thick or (baseThick + 1)
	task.delay(0.22, function()
		if st.Parent then tw(st, 0.25, { Color = baseCol, Thickness = baseThick }) end
	end)
end

local function insideRect(gui, pos)
	local a, s = gui.AbsolutePosition, gui.AbsoluteSize
	return pos.X >= a.X and pos.X <= a.X + s.X and pos.Y >= a.Y and pos.Y <= a.Y + s.Y
end

local W, H, TOAST_LANE = 356, 486, 100
local Main = FR(SG, { Size = off(W,H), Position = off(0,0), BackgroundColor3 = rgb(12,13,15), ClipsDescendants = true, ZIndex = 10 }, 14, rgb(228,230,236), 1.2, "stroke")
table.insert(paintStroke, Main)
local mScale = new("UIScale", Main)

local function viewport()
	local cam = workspace.CurrentCamera
	return cam and cam.ViewportSize or Vector2.new(800,450)
end
local function clampWindow()
	local vp, sc = viewport(), mScale.Scale
	Main.Position = off(
		math.clamp(Main.AbsolutePosition.X, 6, math.max(6, vp.X - W * sc - 6)),
		math.clamp(Main.AbsolutePosition.Y, 40, math.max(40, vp.Y - H * sc - TOAST_LANE))
	)
end
local function computeScale()
	local vp = viewport()
	mScale.Scale = math.clamp(math.min((vp.Y - TOAST_LANE - 16) / H, (vp.X - 16) / W, 1), 0.5, 1)
end
local function placeWindow()
	local vp, sc = viewport(), mScale.Scale
	Main.Position = off(math.max(8, (vp.X - W * sc) / 2), math.max(40, (vp.Y - TOAST_LANE - H * sc) / 2))
end
computeScale()
placeWindow()
bind(workspace:GetPropertyChangedSignal("CurrentCamera"), function() computeScale(); placeWindow() end)
if workspace.CurrentCamera then
	bind(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"), function() computeScale(); clampWindow() end)
end

-- шапка
local Head = FR(Main, { Size = ud(1,0,0,38), BackgroundColor3 = rgb(15,16,18), BorderSizePixel = 0, ZIndex = 12 }, 0)
local HeadTitle = L(Head, { Size = ud(1,-92,0,16), Position = off(12,5), BackgroundTransparency = 1, Text = "COOLHUB // CLASSIC", TextColor3 = W1, Font = E.Font.GothamBlack, TextSize = 11, TextXAlignment = E.TextXAlignment.Left, TextTruncate = E.TextTruncate.AtEnd, ZIndex = 13 })
local HeadSub = L(Head, { Size = ud(1,-92,0,10), Position = off(12,22), BackgroundTransparency = 1, Text = "ЗАГРУЗЧИК СКРИПТОВ", TextColor3 = rgb(120,124,132), Font = E.Font.GothamBold, TextSize = 8, TextXAlignment = E.TextXAlignment.Left, ZIndex = 13 })
local closeBtn = B(Head, { Size = off(26,26), Position = ud(1,-34,0,6), BackgroundColor3 = rgb(24,25,29), Text = "✕", TextColor3 = W1, Font = E.Font.GothamBold, TextSize = 12, ZIndex = 13, AutoButtonColor = false }, 7, rgb(70,72,80), 1)
local minBtn = B(Head, { Size = off(26,26), Position = ud(1,-64,0,6), BackgroundColor3 = rgb(24,25,29), Text = "—", TextColor3 = W1, Font = E.Font.GothamBold, TextSize = 12, ZIndex = 13, AutoButtonColor = false }, 7, rgb(70,72,80), 1)

-- сайдбар
local Side = FR(Main, { Size = off(112,1), Position = off(0,38), BackgroundColor3 = rgb(15,16,18), BorderSizePixel = 0, ZIndex = 12 })
local tabs = { { "🎮", "СКРИПТЫ" }, { "🧰", "УТИЛИТЫ" }, { "👤", "ПРОФИЛЬ" }, { "🏆", "АЧИВКИ" }, { "⚙️", "ТЕМЫ" } }
local tabBtns, pages = {}, {}

local Content = FR(Main, { Size = ud(1,-112,1,-38), Position = off(112,38), BackgroundTransparency = 1, ZIndex = 11 })

for i, t in ipairs(tabs) do
	local b = B(Side, { Size = ud(1,-14,0,44), Position = off(7, 8 + (i-1) * 50), BackgroundColor3 = rgb(20,21,24), Text = t[1] .. "\n" .. t[2], TextColor3 = rgb(180,182,188), Font = E.Font.GothamBold, TextSize = 9, ZIndex = 13, AutoButtonColor = false }, 9, rgb(60,62,70), 1)
	table.insert(tabBtns, b)
	local pg = new("ScrollingFrame")
	pg.Size, pg.BackgroundTransparency, pg.BorderSizePixel = ud(1,0,1,0), 1, 0
	pg.ScrollBarThickness, pg.ScrollBarImageColor3 = 3, rgb(90,92,100)
	pg.CanvasSize, pg.Visible, pg.ZIndex = ud(0,0,0,0), false, 12
	pg.Parent = Content
	table.insert(pages, pg)
end

local curTab = 1
local function setTab(i)
	curTab = i
	for idx, b in ipairs(tabBtns) do
		b.TextColor3 = (idx == i) and activeTheme().accent or rgb(180,182,188)
		b:FindFirstChildOfClass("UIStroke").Color = (idx == i) and activeTheme().accent or rgb(60,62,70)
	end
	for idx, pg in ipairs(pages) do pg.Visible = (idx == i) end
end

--==================== Тосты ====================
local Toast = FR(SG, { Size = off(320,58), Position = ud(0.5,0,1,96), AnchorPoint = Vector2.new(0.5,1), BackgroundColor3 = rgb(12,12,13), Visible = false, ZIndex = 400 }, 10, rgb(255,215,70), 1.6)
local toastBar = FR(Toast, { Size = ud(0,3,1,-12), Position = off(8,6), BackgroundColor3 = rgb(255,215,70), BorderSizePixel = 0, ZIndex = 401 }, 2)
local toastHead = L(Toast, { Size = ud(1,-26,0,12), Position = off(18,8), BackgroundTransparency = 1, Text = "ДОСТИЖЕНИЕ", TextColor3 = rgb(150,150,150), Font = E.Font.GothamBold, TextSize = 8, ZIndex = 401 })
local toastBody = L(Toast, { Size = ud(1,-26,0,28), Position = off(18,22), BackgroundTransparency = 1, Text = "", TextColor3 = W1, Font = E.Font.GothamBold, TextSize = 11, TextWrapped = true, ZIndex = 401 })

--==================== Модалка ====================
local ModalBg = FR(SG, { Size = ud(1,0,1,0), BackgroundColor3 = Color3.new(0,0,0), BackgroundTransparency = 0.55, Visible = false, ZIndex = 330 }, 0)
local Modal = FR(ModalBg, { Size = ud(0,300,0,0), AutomaticSize = E.AutomaticSize.Y, Position = ud(0.5,0,0.5,40), AnchorPoint = Vector2.new(0.5,0.5), BackgroundColor3 = rgb(16,17,20), ZIndex = 331 }, 14, rgb(228,230,236), 1.4)
new("UIPadding", Modal).PaddingTop = UDim.new(0,12)
local mp = Modal:FindFirstChildOfClass("UIPadding")
mp.PaddingBottom, mp.PaddingLeft, mp.PaddingRight = UDim.new(0,12), UDim.new(0,12), UDim.new(0,12)
local mList = new("UIListLayout", Modal)
mList.Padding, mList.SortOrder = UDim.new(0,8), E.SortOrder.LayoutOrder

local mHead = FR(Modal, { Size = ud(1,0,0,34), LayoutOrder = 1, BackgroundTransparency = 1, ZIndex = 332 })
local mIcon = mk("ImageLabel", { Size = off(34,34), BackgroundColor3 = rgb(24,25,29), Image = "", ZIndex = 332 }, mHead, 8, rgb(90,92,100), 1)
local mCap = L(mHead, { Size = ud(1,-42,0,10), Position = off(42,4), BackgroundTransparency = 1, Text = "ЗАПУСК СКРИПТА", TextColor3 = rgb(140,144,152), Font = E.Font.GothamBold, TextSize = 8, ZIndex = 332 })
local mTitle = L(mHead, { Size = ud(1,-42,0,18), Position = off(42,15), BackgroundTransparency = 1, Text = "", TextColor3 = W1, Font = E.Font.GothamBlack, TextSize = 13, TextTruncate = E.TextTruncate.AtEnd, ZIndex = 332 })
local mBody = L(Modal, { Size = ud(1,0,0,0), AutomaticSize = E.AutomaticSize.Y, LayoutOrder = 2, BackgroundTransparency = 1, Text = "", TextColor3 = rgb(170,174,182), Font = E.Font.Gotham, TextSize = 11, TextWrapped = true, ZIndex = 332 })
local mRow = FR(Modal, { Size = ud(1,0,0,34), LayoutOrder = 3, BackgroundTransparency = 1, ZIndex = 332 })
local btnYes = B(mRow, { Size = ud(0.5,-4,1,0), BackgroundColor3 = rgb(232,232,236), Text = "Запустить", TextColor3 = rgb(12,12,14), Font = E.Font.GothamBlack, TextSize = 11, ZIndex = 333, AutoButtonColor = false }, 8)
local btnNo = B(mRow, { Size = ud(0.5,-4,1,0), Position = ud(0.5,4,0,0), BackgroundColor3 = rgb(26,27,31), Text = "Отмена", TextColor3 = rgb(200,202,208), Font = E.Font.GothamBold, TextSize = 11, ZIndex = 333, AutoButtonColor = false }, 8, rgb(70,72,80), 1)

local modalOpenAt, pendingAction, isLoading = 0, nil, false

local function closeModal()
	if not ModalBg.Visible then return end
	ModalBg.Visible = false
	mIcon.Visible = true
end

local function openModal(title, body, iconUrl, placeId, action)
	pcall(closeLB)
	modalOpenAt = os.clock()
	pendingAction = action
	mTitle.Text = title
	mBody.Text = body
	btnYes.Text = "Запустить"
	btnYes.BackgroundColor3 = rgb(232,232,236)
	btnYes.TextColor3 = rgb(12,12,14)
	mIcon.Visible = (placeId ~= nil)
	mIcon.Image = iconUrl or ""
	if placeId == nil then
		mCap.Text = "ПОДТВЕРЖДЕНИЕ"
		mTitle.Position = off(0,4)
		mTitle.Size = ud(1,0,0,26)
	else
		mCap.Text = "ЗАПУСК СКРИПТА"
		mTitle.Position = off(42,15)
		mTitle.Size = ud(1,-42,0,18)
	end
	ModalBg.Visible = true
end

bind(btnNo.MouseButton1Click, function() if not isLoading then closeModal() end end)
bind(btnYes.MouseButton1Click, function()
	if not pendingAction or isLoading then return end
	isLoading = true
	btnYes.Text = "ЗАГРУЗКА..."
	local act = pendingAction
	task.spawn(function()
		local ok, err = pcall(act)
		if ok then
			btnYes.Text = "✓ ГОТОВО"
			btnYes.BackgroundColor3 = rgb(190,255,210)
			task.wait(0.7)
			isLoading = false
			closeModal()
		else
			btnYes.Text = "✕ ОШИБКА"
			btnYes.BackgroundColor3 = rgb(255,205,210)
			btnYes.TextColor3 = rgb(140,20,30)
			warn("[CoolHub] " .. tostring(err))
			task.wait(1.3)
			isLoading = false
			closeModal()
		end
	end)
end)

bind(UIS.InputBegan, function(inp, gp)
	if gp then return end
	if inp.KeyCode == E.KeyCode.Escape and ModalBg.Visible and not isLoading then closeModal() end
end)
bind(ModalBg.InputBegan, function(inp)
	if inp.UserInputType == E.UserInputType.MouseButton1 or inp.UserInputType == E.UserInputType.Touch then
		if os.clock() - modalOpenAt < 0.25 then return end
		if not insideRect(Modal, inp.Position) then closeModal() end
	end
end)

--==================== Скрипты ====================
local scripts = {
	{ id = "sfoth", name = "Dark SFOTH", desc = "360° хитбокс, пресеты образов, авто-сбор мечей", file = "DarkSFOTH.lua", placeIds = { 114899836055363 } },
	{ id = "aftermath", name = "Aftermath", desc = "ESP игроков и генераторов, авто-починка, анти-инфекция", file = "Aftermath.lua", placeIds = { 100915453230971 } },
	{ id = "residence", name = "Residence Massacre", desc = "ESP аномалий и генераторов, авто-ремонт", file = "Residence.lua", placeIds = { 14437001043 } },
}

local function isCurrentGame(item)
	for _, pid in ipairs(item.placeIds or {}) do
		if game.PlaceId == pid then return true end
	end
	return false
end

local function placeIcon(pid, img)
	if not pid then return end
	local ok, info = pcall(function() return MPS:GetProductInfo(pid) end)
	if ok and info and info.IconImageAssetId and info.IconImageAssetId > 0 then
		img.Image = "rbxassetid://" .. tostring(info.IconImageAssetId)
	else
		img.Image = "rbxthumb://type=GameIcon&id=" .. tostring(pid) .. "&w=150&h=150"
	end
end

local function launch(item)
	local code = getRepoFile(item.file)
	local fn, err = compile(code)
	if not fn then error(err) end
	local ok, runErr = pcall(fn)
	pcall(function()
		Stats.runsTotal += 1
		if item.id == "sfoth" then Stats.runsSfoth += 1
		elseif item.id == "aftermath" then Stats.runsAftermath += 1
		elseif item.id == "residence" then Stats.runsResidence += 1 end
		if Stats.runsSfoth > 0 and Stats.runsAftermath > 0 then Stats.dualScript = true end
		saveStats(); checkAchievements(); syncFirebase()
	end)
	if CONFIG.collapseOnLaunch then pcall(collapseToMini) end
	if not ok then warn("[CoolHub] скрипт " .. item.id .. ": " .. tostring(runErr)) error(runErr) end
end

local function askConfirm(item)
	openModal("Запуск: " .. item.name, "Скрипт будет загружен из репозитория и выполнен. Продолжить?", nil, item.placeIds[1], function() launch(item) end)
	local ok, info = pcall(function() return MPS:GetProductInfo(item.placeIds[1]) end)
	if ok and info and info.IconImageAssetId and info.IconImageAssetId > 0 then
		mIcon.Image = "rbxassetid://" .. tostring(info.IconImageAssetId)
	else
		mIcon.Image = "rbxthumb://type=GameIcon&id=" .. tostring(item.placeIds[1]) .. "&w=150&h=150"
	end
end

-- сетка 2 в ряд, как в прежней версии
mk("UIGridLayout", { CellSize = ud(0.485,0,0,78), CellPadding = ud(0.03,0,0,8) }, pages[1], nil, nil, nil)
pages[1].CanvasSize = ud(0,0,0,180)

for _, item in ipairs(scripts) do
	local okCard, errCard = pcall(function()
		local here = isCurrentGame(item)
		local card = FR(pages[1], { BackgroundColor3 = rgb(22,23,26), ClipsDescendants = true, ZIndex = 2 }, 10, here and W1 or rgb(74,76,82), here and 2 or 1)

		-- кнопка создаётся ПЕРВОЙ, чтобы не терялась под текстом
		local start = B(card, { Size = off(54,30), Position = ud(1,-62,0.5,-15), Text = "Старт", Font = E.Font.GothamBold, TextSize = 11, BackgroundColor3 = rgb(232,232,236), TextColor3 = rgb(12,12,14), ZIndex = 5, AutoButtonColor = false }, 7, W1, 1.2)
		bind(start.MouseButton1Click, function()
			pressScale(card, 0.97); ripple(start, W1); flashStroke(start, W1, 2)
			askConfirm(item)
		end)

		local icon = mk("ImageLabel", { Size = off(56,56), Position = ud(0,10,0.5,-28), BackgroundColor3 = rgb(28,29,33), Image = "", ZIndex = 3 }, card, 8, here and W1 or rgb(70,72,80), 1.2)
		task.spawn(function() pcall(placeIcon, item.placeIds[1], icon) end)

		L(card, { Size = ud(1,-136,0,20), Position = off(74,6), BackgroundTransparency = 1, Text = item.name .. (here and " [ЗДЕСЬ]" or ""), TextColor3 = W1, Font = E.Font.GothamBlack, TextSize = 11, TextXAlignment = E.TextXAlignment.Left, TextTruncate = E.TextTruncate.AtEnd, ZIndex = 4 })
		L(card, { Size = ud(1,-136,0,40), Position = off(74,26), BackgroundTransparency = 1, Text = item.desc, TextColor3 = rgb(168,170,176), Font = E.Font.Gotham, TextSize = 9, TextWrapped = true, TextXAlignment = E.TextXAlignment.Left, TextYAlignment = E.TextYAlignment.Top, TextTruncate = E.TextTruncate.AtEnd, ZIndex = 4 })

		local glow = FR(card, { Size = ud(1,8,1,8), Position = ud(0,-4,0,-4), BackgroundColor3 = activeTheme().accent, BackgroundTransparency = 0.9, BorderSizePixel = 0, ZIndex = 1 }, 14)
		table.insert(paintGlow, glow)
		table.insert(cardParts, { card = card, icon = icon, btn = start, glow = glow })
	end)
	if not okCard then warn("[CoolHub] карточка: " .. tostring(errCard)) end
end

--==================== Утилиты ====================
mk("UIListLayout", { Padding = UDim.new(0,7) }, pages[2])
local function addUtilBtn(text, cb)
	local b = B(pages[2], { Size = ud(1,-14,0,36), BackgroundColor3 = rgb(22,23,26), Text = "   " .. text, TextColor3 = rgb(215,217,222), Font = E.Font.GothamSemibold, TextSize = 10, TextXAlignment = E.TextXAlignment.Left, TextTruncate = E.TextTruncate.AtEnd, AutoButtonColor = false }, 8, rgb(70,72,80), 1)
	mk("UIPadding", { PaddingLeft = UDim.new(0,10), PaddingRight = UDim.new(0,10) }, b)
	bind(b.MouseButton1Click, function()
		pressScale(b); ripple(b)
		Stats.utilClicks += 1; saveStats(); checkAchievements()
		cb(b)
	end)
	return b
end

local antiAfkConn
local function applyAntiAfk()
	if antiAfkConn then antiAfkConn:Disconnect(); antiAfkConn = nil end
	if Stats.antiAfk then
		antiAfkConn = bind(RS.Heartbeat, function()
			if LP.Character and LP.Character:FindFirstChild("Humanoid") then
				local h = LP.Character.Humanoid
				if h.MoveDirection.Magnitude == 0 then h:Move(Vector3.new(0.1,0,0), false) end
			end
		end)
	end
end

local btnAfk
btnAfk = addUtilBtn("Anti-AFK: ВЫКЛ", function(b)
	Stats.antiAfk = not Stats.antiAfk
	b.Text = "   Anti-AFK: " .. (Stats.antiAfk and "ВКЛ" or "ВЫКЛ")
	saveStats(); applyAntiAfk()
end)

addUtilBtn("♻️ Сбросить персонажа", function()
	Stats.resets += 1
	if LP.Character then pcall(function() LP.Character:BreakJoints() end) end
	saveStats(); checkAchievements()
end)

addUtilBtn("🔁 Перезайти на сервер", function()
	saveStats()
	pcall(function() TPS:TeleportToPlaceInstance(game.PlaceId, game.JobId, LP) end)
end)

addUtilBtn("🌐 Сменить сервер", function()
	saveStats()
	pcall(function() TPS:Teleport(game.PlaceId, LP) end)
end)

addUtilBtn("📋 Скопировать ссылку на игру", function(b)
	local link = "https://www.roblox.com/games/" .. tostring(game.PlaceId)
	if setclipboard then
		setclipboard(link); b.Text = "   ✅ Ссылка скопирована"; Stats.copied += 1; saveStats(); checkAchievements()
		task.delay(2, function() if b.Parent then b.Text = "   📋 Скопировать ссылку на игру" end end)
	else
		toast("Буфер недоступен", "ОШИБКА")
	end
end)

addUtilBtn("🧹 Очистить зависшие окна хаба", function()
	for _, g in ipairs(guiParent:GetChildren()) do
		if g:IsA("ScreenGui") and g ~= SG and g.Name:find("CoolHub") then g:Destroy() end
	end
	toast("Очищено", "ГОТОВО")
end)

addUtilBtn("🔄 Перезагрузить лаунчер (GitHub)", function()
	saveStats(); SG:Destroy()
	task.wait(0.2)
	local code = getRepoFile("Loader.lua")
	local fn = compile(code)
	if fn then fn() end
end)

addUtilBtn("🔍 Умный дамп карты в буфер", function(b)
	local out = {}
	local function scan(root, dep, lim)
		if dep > lim then return end
		for _, ch in ipairs(root:GetChildren()) do
			table.insert(out, string.rep("  ", dep) .. ch.Name .. " [" .. ch.ClassName .. "]")
			if #ch:GetChildren() > 0 then scan(ch, dep + 1, lim) end
		end
	end
	scan(workspace, 0, 2)
	local res = table.concat(out, "\n")
	if setclipboard then setclipboard(res); b.Text = "   ✅ Дамп в буфере (" .. #out .. ")" else print(res) end
	task.delay(2, function() if b.Parent then b.Text = "   🔍 Умный дамп карты в буфер" end end)
end)

addUtilBtn("🗑️ Сбросить всю статистику", function()
	openModal("Сброс статистики", "Все достижения, время и настройки профиля будут обнулены. Продолжить?", nil, nil, function()
		local frame = Stats.equipped
		for k, v in pairs(Stats) do
			if type(v) == "number" then Stats[k] = 0 elseif type(v) == "boolean" then Stats[k] = false end
		end
		Stats.unlocked, Stats.antiAfk, Stats.equipped, Stats.bestLbRank = {}, true, frame, 9999
		saveStats(); checkAchievements(); syncFirebase(); refreshFrames()
	end)
end)

addUtilBtn("❌ Выйти из хаба", function() saveStats(); SG:Destroy() end)

--==================== Профиль ====================
local avBox = FR(pages[3], { Size = off(72,72), Position = off(7,6), BackgroundColor3 = rgb(22,23,26), ZIndex = 2 }, 36, W1, 2)
local avImg = mk("ImageLabel", { Size = ud(1,-6,1,-6), Position = off(3,3), BackgroundColor3 = rgb(28,29,33), Image = "rbxthumb://type=AvatarHeadShot&id=" .. UID .. "&w=150&h=150", ZIndex = 3 }, avBox, 34)
local avStroke = avBox:FindFirstChildOfClass("UIStroke")
local avGrad = new("UIGradient", avStroke)
avGrad.Color = ColorSequence.new(rgb(240,240,240), rgb(130,130,130))

local nameLbl = L(pages[3], { Size = ud(1,-96,0,20), Position = off(88,14), BackgroundTransparency = 1, Text = LP.DisplayName, TextColor3 = W1, Font = E.Font.GothamBlack, TextSize = 13, TextXAlignment = E.TextXAlignment.Left, TextTruncate = E.TextTruncate.AtEnd, ZIndex = 2 })
local rankLbl = L(pages[3], { Size = ud(1,-96,0,14), Position = off(88,36), BackgroundTransparency = 1, Text = "ГОСТЬ", TextColor3 = rgb(160,160,160), Font = E.Font.GothamBold, TextSize = 9, TextXAlignment = E.TextXAlignment.Left, ZIndex = 2 })
local progLbl = L(pages[3], { Size = ud(1,-96,0,14), Position = off(88,52), BackgroundTransparency = 1, Text = "0/0", TextColor3 = rgb(150,152,158), Font = E.Font.Gotham, TextSize = 9, TextXAlignment = E.TextXAlignment.Left, ZIndex = 2 })
local barBg = FR(pages[3], { Size = ud(1,-96,0,6), Position = off(88,70), BackgroundColor3 = rgb(38,40,45), BorderSizePixel = 0, ZIndex = 2 }, 99)
local barFill = FR(barBg, { Size = ud(0,0,1,0), BackgroundColor3 = W1, BorderSizePixel = 0, ZIndex = 3 }, 99)

local statRow = FR(pages[3], { Size = ud(1,-14,0,26), Position = off(7,88), BackgroundTransparency = 1, ZIndex = 2 })
local function statCell(i, cap)
	local c = FR(statRow, { Size = ud(0.25,-4,1,0), Position = ud(i * 0.25,0,0,0), BackgroundColor3 = rgb(20,21,24), ZIndex = 2 }, 7, rgb(60,62,70), 1)
	L(c, { Size = ud(1,0,0,10), Position = off(0,4), BackgroundTransparency = 1, Text = cap, TextColor3 = rgb(130,132,138), Font = E.Font.GothamBold, TextSize = 7, TextXAlignment = E.TextXAlignment.Center, ZIndex = 3 })
	return L(c, { Size = ud(1,0,0,12), Position = off(0,13), BackgroundTransparency = 1, Text = "0", TextColor3 = W1, Font = E.Font.GothamBlack, TextSize = 10, TextXAlignment = E.TextXAlignment.Center, ZIndex = 3 })
end
local cellRuns, cellMin, cellAch, cellPeers = statCell(0, "ЗАПУСКИ"), statCell(1, "МИНУТЫ"), statCell(2, "АЧИВКИ"), statCell(3, "ПИРЫ")

local btnRow = FR(pages[3], { Size = ud(1,-14,0,32), Position = off(7,122), BackgroundTransparency = 1, ZIndex = 2 })
local bFramePick = B(btnRow, { Size = ud(0.485,0,1,0), BackgroundColor3 = rgb(22,23,26), Text = "🖼️ Рамки", TextColor3 = W1, Font = E.Font.GothamBold, TextSize = 10, AutoButtonColor = false }, 8, rgb(70,72,80), 1)
local bLeaderboard = B(btnRow, { Size = ud(0.485,0,1,0), Position = ud(0.515,0,0,0), BackgroundColor3 = rgb(232,232,236), Text = "🏆 Лидерборд", TextColor3 = rgb(12,12,14), Font = E.Font.GothamBold, TextSize = 10, AutoButtonColor = false }, 8, W1, 1)

L(pages[3], { Size = ud(1,-14,0,14), Position = off(7,162), BackgroundTransparency = 1, Text = "ВАШИ РАМКИ", TextColor3 = rgb(130,132,138), Font = E.Font.GothamBold, TextSize = 8, TextXAlignment = E.TextXAlignment.Left, ZIndex = 2 })

local frameList = FR(pages[3], { Size = ud(1,-14,0,0), Position = off(7,178), BackgroundTransparency = 1, ZIndex = 2 })
mk("UIListLayout", { Padding = UDim.new(0,5) }, frameList)

local function refreshProfile()
	local rank, col = getRankInfo()
	rankLbl.Text, rankLbl.TextColor3 = rank, col
	progLbl.Text = countUnlocked() .. "/" .. #achList
	barFill.Size = ud(countUnlocked() / #achList, 0, 1, 0)
	barFill.BackgroundColor3 = col
	cellRuns.Text, cellMin.Text = tostring(Stats.runsTotal), tostring(Stats.minutesTotal)
	cellAch.Text, cellPeers.Text = tostring(countUnlocked()), tostring(Stats.maxHubPeers)
	local f = frameById(Stats.equipped)
	avStroke.Thickness = f.thick
	avGrad.Color = ColorSequence.new(f.c1, f.c2)
end

function refreshFrames()
	for _, r in ipairs(frameList:GetChildren()) do
		if r:IsA("TextButton") then r:Destroy() end
	end
	for _, f in ipairs(frames) do
		local unlocked = frameUnlocked(f)
		local equipped = Stats.equipped == f.id
		local row = B(frameList, { Size = ud(1,0,0,32), BackgroundColor3 = equipped and rgb(34,36,42) or rgb(20,21,24), Text = "", AutoButtonColor = false, ZIndex = 2 }, 8, equipped and W1 or rgb(60,62,70), 1)
		local sw = FR(row, { Size = off(24,24), Position = off(6,4), BackgroundColor3 = f.c1, ZIndex = 3 }, 12)
		local sg = new("UIGradient", sw)
		sg.Color = ColorSequence.new(f.c1, f.c2)
		L(row, { Size = ud(1,-64,0,14), Position = off(38,4), BackgroundTransparency = 1, Text = f.name, TextColor3 = unlocked and W1 or rgb(120,122,128), Font = E.Font.GothamBold, TextSize = 10, TextXAlignment = E.TextXAlignment.Left, ZIndex = 3 })
		L(row, { Size = ud(1,-64,0,12), Position = off(38,18), BackgroundTransparency = 1, Text = equipped and "НАДЕТО" or (unlocked and "ДОСТУПНО" or "ЗАКРЫТО"), TextColor3 = equipped and rgb(150,255,180) or (unlocked and rgb(140,142,148) or rgb(200,110,110)), Font = E.Font.Gotham, TextSize = 8, TextXAlignment = E.TextXAlignment.Left, ZIndex = 3 })
		bind(row.MouseButton1Click, function()
			if not unlocked then
				flashStroke(row, rgb(232,50,58), 1.6)
				toast("Рамка закрыта", "ЗАКРЫТО")
				return
			end
			Stats.equipped = f.id
			Stats.framesUsed += 1
			flashStroke(row, f.c1, 2)
			saveStats(); checkAchievements(); refreshProfile(); refreshFrames(); syncFirebase()
		end)
	end
	frameList.Size = ud(1,-14,0,#frames * 37)
	pages[3].CanvasSize = ud(0,0,0,190 + #frames * 37)
end

bind(bFramePick.MouseButton1Click, function() setTab(3) end)
refreshProfile()
pcall(refreshFrames)

--==================== Лидерборд ====================
local LB
local function closeLB()
	if LB then LB.Visible = false end
end

local function buildLeaderboard()
	LB = FR(Main, { Size = ud(1,0,1,0), BackgroundColor3 = rgb(10,11,13), Visible = false, ZIndex = 340, Active = true }, 0)
	local win = FR(LB, { Size = off(310,330), Position = ud(0.5,0,0.5,0), AnchorPoint = Vector2.new(0.5,0.5), BackgroundColor3 = rgb(16,17,20), ZIndex = 341 }, 12, rgb(228,230,236), 1.2)
	L(win, { Size = ud(1,-44,0,16), Position = off(12,10), BackgroundTransparency = 1, Text = "🏆 ЛИДЕРБОРД", TextColor3 = W1, Font = E.Font.GothamBlack, TextSize = 12, ZIndex = 342 })
	local x = B(win, { Size = off(24,24), Position = ud(1,-32,0,8), BackgroundColor3 = rgb(232,232,236), Text = "✕", TextColor3 = rgb(12,12,14), Font = E.Font.GothamBold, TextSize = 11, ZIndex = 342, AutoButtonColor = false }, 6)
	bind(x.MouseButton1Click, closeLB)
	local list = new("ScrollingFrame")
	list.Size, list.Position, list.BackgroundTransparency, list.BorderSizePixel = ud(1,-24,0,224), off(12,34), 1, 0
	list.ScrollBarThickness, list.CanvasSize, list.ZIndex = 3, ud(0,0,0,0), 342
	list.Parent = win
	mk("UIListLayout", { Padding = UDim.new(0,4) }, list)
	local note = L(win, { Size = ud(1,-24,0,12), Position = off(12,282), BackgroundTransparency = 1, Text = "", TextColor3 = rgb(130,132,138), Font = E.Font.Gotham, TextSize = 8, ZIndex = 342 })
	local refresh = B(win, { Size = ud(1,-24,0,26), Position = off(12,298), BackgroundColor3 = rgb(24,25,29), Text = "Обновить", TextColor3 = W1, Font = E.Font.GothamBold, TextSize = 10, ZIndex = 342, AutoButtonColor = false }, 7, rgb(70,72,80), 1)

	local function fill()
		for _, r in ipairs(list:GetChildren()) do if r:IsA("Frame") then r:Destroy() end end
		note.Text = "Загрузка..."
		local ok, res = pcall(function() return fbRequest("/users", "GET") end)
		if not ok or not res then
			note.Text = "Нет ответа от Firebase"
			return
		end
		local data
		local ok2, dec = pcall(function() return Http:JSONDecode(res) end)
		if ok2 then data = dec end
		if type(data) ~= "table" then
			note.Text = "Пусто — займите первое место"
			return
		end
		local arr = {}
		for uid, u in pairs(data) do
			if type(u) == "table" then table.insert(arr, { uid = uid, name = u.name or "?", ach = tonumber(u.ach) or 0 }) end
		end
		table.sort(arr, function(a, b) return a.ach > b.ach end)
		note.Text = "Всего участников: " .. #arr
		for i = 1, math.min(#arr, 10) do
			local u = arr[i]
			local col = i == 1 and rgb(255,215,70) or (i == 2 and rgb(200,205,215) or (i == 3 and rgb(205,140,80) or rgb(60,62,70)))
			local row = FR(list, { Size = ud(1,0,0,30), BackgroundColor3 = (u.uid == UID) and rgb(30,32,38) or rgb(20,21,24), ZIndex = 342 }, 7, col, i <= 3 and 1.6 or 1)
			L(row, { Size = off(24,30), Position = off(0,0), BackgroundTransparency = 1, Text = tostring(i), TextColor3 = col, Font = E.Font.GothamBlack, TextSize = 11, TextXAlignment = E.TextXAlignment.Center, ZIndex = 343 })
			L(row, { Size = ud(1,-84,0,30), Position = off(28,0), BackgroundTransparency = 1, Text = u.name, TextColor3 = W1, Font = E.Font.GothamBold, TextSize = 10, TextXAlignment = E.TextXAlignment.Left, TextTruncate = E.TextTruncate.AtEnd, ZIndex = 343 })
			L(row, { Size = off(52,30), Position = ud(1,-56,0,0), BackgroundTransparency = 1, Text = u.ach .. " ач.", TextColor3 = col, Font = E.Font.GothamBold, TextSize = 9, TextXAlignment = E.TextXAlignment.Right, ZIndex = 343 })
		end
		list.CanvasSize = ud(0,0,0,#arr * 34)
		local rk = arr[1] and 1 or 9999
		if rk < Stats.bestLbRank then Stats.bestLbRank = rk; saveStats() end
	end

	bind(refresh.MouseButton1Click, fill)
	bind(LB.InputBegan, function(inp)
		if inp.UserInputType == E.UserInputType.MouseButton1 or inp.UserInputType == E.UserInputType.Touch then
			if not insideRect(win, inp.Position) then closeLB() end
		end
	end)
	LB.filled = fill
end

local lbOk, lbErr = pcall(buildLeaderboard)
if not lbOk then warn("[CoolHub] лидерборд: " .. tostring(lbErr)) end

local lbBtn
for _, b in ipairs(pages[3]:GetChildren()) do
	if b:IsA("TextButton") then
		for _, d in ipairs(b:GetChildren()) do
			if d:IsA("TextLabel") and d.Text:find("Лидерборд") then lbBtn = b end
		end
	end
end
if lbBtn then
	bind(lbBtn.MouseButton1Click, function()
		if not LB then return end
		LB.Visible = true
		pcall(LB.filled)
	end)
end

--==================== Ачивки ====================
mk("UIListLayout", { Padding = UDim.new(0,6) }, pages[4])
for _, a in ipairs(achList) do
	local row = FR(pages[4], { Size = ud(1,-14,0,42), BackgroundColor3 = rgb(20,21,24), ZIndex = 2 }, 8, rgb(58,60,66), 1)
	local nm = L(row, { Size = ud(1,-14,0,14), Position = off(8,5), BackgroundTransparency = 1, Text = a.name, TextColor3 = rgb(140,142,148), Font = E.Font.GothamBold, TextSize = 10, TextXAlignment = E.TextXAlignment.Left, TextTruncate = E.TextTruncate.AtEnd, ZIndex = 3 })
	local ds = L(row, { Size = ud(1,-14,0,12), Position = off(8,20), BackgroundTransparency = 1, Text = a.desc, TextColor3 = rgb(115,117,123), Font = E.Font.Gotham, TextSize = 8, TextXAlignment = E.TextXAlignment.Left, TextTruncate = E.TextTruncate.AtEnd, ZIndex = 3 })
	local pr = L(row, { Size = ud(1,-14,0,10), Position = off(8,31), BackgroundTransparency = 1, Text = "", TextColor3 = rgb(110,112,118), Font = E.Font.Gotham, TextSize = 8, TextXAlignment = E.TextXAlignment.Left, ZIndex = 3 })
	table.insert(achRows, { a = a, row = row, nm = nm, ds = ds, pr = pr })
end

local function refreshAch()
	for _, r in ipairs(achRows) do
		local done = Stats.unlocked[r.a.key]
		local cur = math.min(getAchCur(r.a), r.a.goal)
		r.nm.TextColor3 = done and W1 or rgb(140,142,148)
		r.pr.Text = done and "ПОЛУЧЕНО" or (cur .. " / " .. r.a.goal)
		r.pr.TextColor3 = done and rgb(150,255,180) or rgb(110,112,118)
		r.row:FindFirstChildOfClass("UIStroke").Color = done and rgb(120,230,150) or rgb(58,60,66)
	end
end

--==================== Темы ======================
mk("UIListLayout", { Padding = UDim.new(0,7) }, pages[5])
local themeBtns = {}
for _, key in ipairs(themeKeys) do
	local t = Themes[key]
	local b = B(pages[5], { Size = ud(1,-14,0,36), BackgroundColor3 = rgb(22,23,26), Text = "   " .. t.label, TextColor3 = W1, Font = E.Font.GothamBold, TextSize = 10, TextXAlignment = E.TextXAlignment.Left, AutoButtonColor = false }, 8, rgb(70,72,80), 1)
	bind(b.MouseButton1Click, function()
		Stats.theme = key
		Stats.themesUsed += 1
		saveStats(); applyTheme(); checkAchievements(); setTab(curTab)
	end)
	themeBtns[key] = b
end
local bAuto = B(pages[5], { Size = ud(1,-14,0,36), BackgroundColor3 = rgb(22,23,26), Text = "   🕓 По сезону", TextColor3 = W1, Font = E.Font.GothamBold, TextSize = 10, TextXAlignment = E.TextXAlignment.Left, AutoButtonColor = false }, 8, rgb(70,72,80), 1)
bind(bAuto.MouseButton1Click, function()
	Stats.theme = "auto"; saveStats(); applyTheme(); setTab(curTab)
end)

--==================== Тема ======================
local bStroke = Main:FindFirstChildOfClass("UIStroke")
local bGlow = FR(Main, { Size = ud(1,10,1,10), Position = ud(0,-5,0,-5), BackgroundColor3 = rgb(232,232,236), BackgroundTransparency = 0.92, BorderSizePixel = 0, ZIndex = 9 }, 18)
table.insert(paintGlow, bGlow)

function applyTheme()
	local t = activeTheme()
	for _, o in ipairs(paintStroke) do
		local st = o:FindFirstChildOfClass("UIStroke")
		if st and o ~= Main then st.Color = t.cardStroke end
	end
	bStroke.Color = t.border
	for _, o in ipairs(paintGlow) do o.BackgroundColor3 = t.accent end
	for _, o in ipairs(paintFill) do o.BackgroundColor3 = t.border end
	for _, c in ipairs(cardParts) do
		c.card.BackgroundColor3 = t.cardA
		c.card:FindFirstChildOfClass("UIStroke").Color = t.cardStroke
		c.icon:FindFirstChildOfClass("UIStroke").Color = t.cardStroke
		c.btn.BackgroundColor3 = t.accent
		c.btn.TextColor3 = t.accentText
		c.glow.BackgroundColor3 = t.accent
		c.glow.BackgroundTransparency = t.glowT
	end
	Main.BackgroundColor3 = t.panel
	Side.BackgroundColor3 = t.side
	Head.BackgroundColor3 = t.panel
	HeadTitle.Text = t.header
	bLeaderboard.BackgroundColor3 = t.accent
	bLeaderboard.TextColor3 = t.accentText
	barFill.BackgroundColor3 = getRankInfo()
	if miniStroke then
		miniStroke.Color = t.border
		Mini.BackgroundColor3, Mini.TextColor3, Mini.Text = rgb(12,14,16), t.accent, "CH"
	end
	for key, b in pairs(themeBtns) do
		b:FindFirstChildOfClass("UIStroke").Color = (Stats.theme == key) and t.accent or rgb(70,72,80)
	end
	setTab(curTab)
end

--==================== Сворачивание ======================
local collapsed = false
local Mini = B(SG, { Size = off(38,38), Position = ud(1,-46,0,120), BackgroundColor3 = rgb(12,14,16), Text = "CH", TextColor3 = W1, Font = E.Font.GothamBlack, TextSize = 11, Visible = false, ZIndex = 500, AutoButtonColor = false }, 9, rgb(232,232,236), 1.4, "stroke")
local miniStroke = Mini:FindFirstChildOfClass("UIStroke")

local function collapseToMini()
	collapsed = true
	Main.Visible = false
	Mini.Visible = true
end
local function expand()
	collapsed = false
	Mini.Visible = false
	Main.Visible = true
	clampWindow()
end
bind(minBtn.MouseButton1Click, collapseToMini)
bind(Mini.MouseButton1Click, expand)

--==================== Драг ======================
local dragging, dragStart, startPos
bind(Head.InputBegan, function(inp)
	if inp.UserInputType == E.UserInputType.MouseButton1 or inp.UserInputType == E.UserInputType.Touch then
		dragging, dragStart, startPos = true, inp.Position, Main.Position
	end
end)
bind(UIS.InputChanged, function(inp)
	if dragging and (inp.UserInputType == E.UserInputType.MouseMovement or inp.UserInputType == E.UserInputType.Touch) then
		local d = inp.Position - dragStart
		Main.Position = ud(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
	end
end)
bind(UIS.InputEnded, function(inp)
	if inp.UserInputType == E.UserInputType.MouseButton1 or inp.UserInputType == E.UserInputType.Touch then
		if dragging then clampWindow() end
		dragging = false
	end
end)

--==================== Хоткей ======================
bind(UIS.InputBegan, function(inp, gp)
	if gp then return end
	if inp.KeyCode == CONFIG.toggleKey then
		if collapsed then expand() else collapseToMini() end
	end
end)

bind(closeBtn.MouseButton1Click, function() saveStats(); SG:Destroy() end)

--==================== Цикл ======================
local acc, minuteAcc, airTime = 0, 0, 0
bind(RS.Heartbeat, function(dt)
	pcall(function()
		Stats.seconds = (Stats.seconds or 0) + dt
		local ch = LP.Character
		if ch and ch:FindFirstChild("Humanoid") then
			local h = ch.Humanoid
			if h.FloorMaterial == E.Material.Air then
				airTime += dt
			else
				if airTime > Stats.maxAirStreak then Stats.maxAirStreak = airTime; checkAchievements() end
				airTime = 0
			end
		end
		acc += dt; minuteAcc += dt
		if minuteAcc >= 60 then minuteAcc -= 60; Stats.minutesTotal += 1; checkAchievements(); saveStats() end
		if acc >= 0.4 then
			acc = 0
			local rank, col = getRankInfo()
			HeadSub.Text = rank .. " • " .. countUnlocked() .. "/" .. #achList
			HeadSub.TextColor3 = col
			refreshAch()
		end
	end)
end)

task.spawn(function()
	while SG.Parent do
		local n = 0
		for _, p in ipairs(Players:GetPlayers()) do if p ~= LP and p:GetAttribute("CoolHub") then n += 1 end end
		if n > Stats.maxHubPeers then Stats.maxHubPeers = n; checkAchievements() end
		task.wait(6)
	end
end)

task.spawn(function()
	if LP:GetAttribute("CoolHub") == nil then LP:SetAttribute("CoolHub", true) end
	while SG.Parent do pcall(syncFirebase); task.wait(CONFIG.syncInterval) end
end)

-- восстановление из Firebase, если локально пусто
task.spawn(function()
	if Stats.runsTotal > 0 or countUnlocked() > 0 then return end
	local ok, res = pcall(function() return fbRequest("/users/" .. UID, "GET") end)
	if not ok or type(res) ~= "string" or #res < 4 then return end
	local ok2, data = pcall(function() return Http:JSONDecode(res) end)
	if not ok2 or type(data) ~= "table" or type(data.stats) ~= "table" then return end
	for k, v in pairs(data.stats) do
		if Stats[k] ~= nil and type(v) == type(Stats[k]) then Stats[k] = v end
	end
	if type(Stats.unlocked) ~= "table" then Stats.unlocked = {} end
	saveStats(); refreshProfile(); refreshFrames(); checkAchievements(); applyTheme()
	toast("Профиль восстановлен", "ГОТОВО")
end)

Stats.sessions += 1
Stats.playDays = (Stats.playDays or 0) + 1
saveStats()
applyTheme()
refreshProfile()
pcall(refreshFrames)
checkAchievements()
applyAntiAfk()
toast("CoolHub загружен", "ЗАГРУЗКА")
bind(SG.Destroying, saveStats)
