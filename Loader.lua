--[[ CoolHub Loader ]]
local new, rgb, ud, off, E, W1 = Instance.new, Color3.fromRGB, UDim2.new, UDim2.fromOffset, Enum, Color3.new(1,1,1)

local CONFIG = {
	repo = "ilianazarov2011-ui/CoolHub", branch = "main",
	firebase = "https://very-cool-946a-default-rtdb.firebaseio.com",
	toggleKey = E.KeyCode.RightShift, collapseOnLaunch = true, syncInterval = 60,
}

local Players, CoreGui, UIS, Http, TS, RS, TPS, Light = game:GetService("Players"), game:GetService("CoreGui"),
	game:GetService("UserInputService"), game:GetService("HttpService"), game:GetService("TweenService"),
	game:GetService("RunService"), game:GetService("TeleportService"), game:GetService("Lighting")

local LP = Players.LocalPlayer
local REQ = (syn and syn.request) or http_request or request or (http and http.request)

local MIRRORS = {
	"https://raw.githubusercontent.com/%s/%s/%s", "https://cdn.jsdelivr.net/gh/%s@%s/%s",
	"https://fastly.jsdelivr.net/gh/%s@%s/%s", "https://gcore.jsdelivr.net/gh/%s@%s/%s",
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
			local body = httpGet(string.format(tpl, CONFIG.repo, CONFIG.branch, variant) .. "?t=" .. tostring(os.time()))
			if looksLikeCode(body) then return body end
			lastErr = "не удалось получить " .. variant
		end
	end
	error(lastErr)
end

local compile = loadstring or load

local function httpJson(url, method, payload)
	local body = payload and Http:JSONEncode(payload) or nil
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

local function split(s)
	local out = {}
	for p in (s .. "|"):gmatch("([^|]*)|") do out[#out+1] = p end
	return out
end
local function cols(s)
	local t = split(s)
	return rgb(tonumber(t[1]), tonumber(t[2]), tonumber(t[3]))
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

local SG = new("ScreenGui")
SG.Name, SG.ResetOnSpawn, SG.IgnoreGuiInset, SG.DisplayOrder = "CoolHub_Loader", false, true, 10000
SG.ZIndexBehavior = E.ZIndexBehavior.Sibling
SG.Parent = guiParent
bind(SG.Destroying, function() for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end end)

local paintStroke, paintGrad, paintFill, paintGlow, cardParts = {}, {}, {}, {}, {}

local function mk(cls, props, parent, rad, sc, th, kind)
	local o = new(cls)
	for k, v in pairs(props or {}) do o[k] = v end
	if rad then new("UICorner", o).CornerRadius = UDim.new(0, rad) end
	if sc then
		local st = new("UIStroke", o)
		st.Color, st.Thickness, st.ApplyStrokeMode = sc, th or 1, E.ApplyStrokeMode.Border
		st.LineJoinMode = E.LineJoinMode.Round
	end
	if parent then o.Parent = parent end
	if kind == "stroke" then table.insert(paintStroke, o)
	elseif kind == "fill" then table.insert(paintFill, o)
	elseif kind == "grad" then table.insert(paintGrad, o) end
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

local function neon(parent, size, pos, rad, color, z)
	local g = FR(parent, { Size = size + UDim2.new(0, 8, 0, 8), Position = pos - off(4, 4), BackgroundColor3 = color, BackgroundTransparency = 0.84, BorderSizePixel = 0, ZIndex = z - 1 }, rad + 4)
	table.insert(paintGlow, g)
	local b = B(parent, { Size = size, Position = pos, BackgroundColor3 = rgb(18,19,22), AutoButtonColor = false, Text = "", ZIndex = z }, rad, color, 1.4, "stroke")
	return b, g
end

-- анимации
local pressBase = setmetatable({}, { __mode = "k" })
local pressBusy = setmetatable({}, { __mode = "k" })
local strokeBase = setmetatable({}, { __mode = "k" })

local function pressScale(o, amount)
	amount = amount or 0.965
	local base = pressBase[o]
	if not base then base = o.Size; pressBase[o] = base end
	if pressBusy[o] then return end
	pressBusy[o] = true
	tw(o, 0.07, { Size = ud(base.X.Scale * amount, base.X.Offset * amount, base.Y.Scale * amount, base.Y.Offset * amount) }, E.EasingStyle.Quad)
	task.delay(0.09, function()
		tw(o, 0.22, { Size = base }, E.EasingStyle.Back, E.EasingDirection.Out)
		task.delay(0.24, function() pressBusy[o] = nil end)
	end)
end

local function ripple(btn, col)
	local corner = btn:FindFirstChildOfClass("UICorner")
	local rad = corner and math.clamp(corner.CornerRadius.Offset, 6, 20) or 8
	local r = FR(btn, { Size = off(8,8), Position = ud(0.5,-4,0.5,-4), BackgroundColor3 = col or W1, BackgroundTransparency = 0.72, BorderSizePixel = 0, ZIndex = btn.ZIndex + 1 }, 99)
	tw(r, 0.42, { Size = off(rad*6, rad*6), Position = ud(0.5, -rad*3, 0.5, -rad*3), BackgroundTransparency = 1 }, E.EasingStyle.Quad, E.EasingDirection.Out)
	task.delay(0.45, function() if r.Parent then r:Destroy() end end)
end

local function flashStroke(o, col)
	local st = o:FindFirstChildOfClass("UIStroke")
	if not st then return end
	if not strokeBase[st] then strokeBase[st] = { c = st.Color, t = st.Thickness } end
	local base = strokeBase[st]
	st.Color = col or W1
	st.Thickness = base.t + 1.2
	tw(st, 0.4, { Color = base.c, Thickness = base.t }, E.EasingStyle.Quad, E.EasingDirection.Out)
end

local function shake(o)
	local base = o.Position
	for i = 1, 4 do
		local d = (i % 2 == 0) and 7 or -7
		task.delay((i - 1) * 0.055, function() tw(o, 0.055, { Position = base + off(d, 0) }, E.EasingStyle.Sine) end)
	end
	task.delay(0.24, function() tw(o, 0.14, { Position = base }, E.EasingStyle.Back, E.EasingDirection.Out) end)
end

local function insideRect(frame, pos)
	local a, s = frame.AbsolutePosition, frame.AbsoluteSize
	return pos.X >= a.X and pos.Y >= a.Y and pos.X <= a.X + s.X and pos.Y <= a.Y + s.Y
end

local Stats = { theme = "auto" }

-- темы
local Themes = {}
for line in ([=[
standard|Стандарт|COOLHUB // CLASSIC|228,230,236|14,15,17|74,76,82|0.95|54,56,62|28,29,33|226,228,234|30,31,35|15,16,18|12,13,14|9,10,11
winter|Зима|COOLHUB // WINTER|112,216,245|10,16,20|232,50,58|0.84|70,140,170|18,32,40|140,225,250|26,42,52|13,19,24|12,16,20|9,12,15
halloween|Хэллоуин|COOLHUB // HALLOWEEN|255,152,52|20,12,6|160,70,235|0.84|150,95,40|38,24,12|255,180,100|44,29,15|18,13,10|18,12,9|13,9,7
valentine|Валентин|COOLHUB // VALENTINE|255,118,164|24,8,14|190,30,85|0.84|160,70,105|40,18,28|255,150,190|46,22,33|19,11,15|20,10,14|14,8,10
]=]):gmatch("[^\n]+") do
	local f = split(line)
	Themes[f[1]] = {
		label = f[2], header = f[3], accent = cols(f[4]), accentText = cols(f[5]), border = cols(f[6]),
		glowT = tonumber(f[7]), cardStroke = cols(f[8]), btnBg = cols(f[9]), btnText = cols(f[10]),
		cardA = cols(f[11]), cardB = cols(f[12]), panel = cols(f[13]), side = cols(f[14]),
	}
end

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

-- сохранение
local SAVE = "CoolHub/stats.json"
local function defaults()
	return {
		minutesTotal = 0, runsTotal = 0, runsSfoth = 0, runsAftermath = 0, runsResidence = 0,
		genRepairs = 0, repairs = 0, maxHubPeers = 0, utilClicks = 0, sessions = 0,
		maxAirStreak = 0, teleports = 0, resets = 0, framesUsed = 0, copied = 0,
		themesUsed = 0, dualScript = false, usedGojo = false, usedBigJoin = false,
		unlocked = {}, equipped = "default", theme = "auto",
	}
end

local function saveStats()
	if not writefile then return end
	pcall(function() writefile(SAVE, Http:JSONEncode(Stats)) end)
end

local saveQueued = false
local function saveSoon()
	if saveQueued then return end
	saveQueued = true
	task.delay(2, function()
		saveQueued = false
		saveStats()
	end)
end

local loaded = defaults()
if isfile and isfile(SAVE) then
	local ok, raw = pcall(function() return readfile(SAVE) end)
	if ok and raw then
		local ok2, data = pcall(function() return Http:JSONDecode(raw) end)
		if ok2 and type(data) == "table" then
			for k, v in pairs(data) do if loaded[k] ~= nil then loaded[k] = v end end
		end
	end
end
if type(loaded.unlocked) ~= "table" then loaded.unlocked = {} end
for k, v in pairs(loaded) do Stats[k] = v end

-- достижения
local achList = {}
for line in ([=[
t5m|⏱️ Пять минут|Провести в хабе 5 минут|minutesTotal|5
t15m|🌱 Росток|Провести в хабе 15 минут|minutesTotal|15
t1h|⚡ Постоялец|Провести в хабе 1 час|minutesTotal|60
t3h|🔥 Разогрев|Провести в хабе 3 часа|minutesTotal|180
t6h|🕯️ Завсегдатай|Провести в хабе 6 часов|minutesTotal|360
t12h|🔥 Ветеран|Провести в хабе 12 часов|minutesTotal|720
t24h|🌙 Сутки|Провести в хабе 24 часа|minutesTotal|1440
t48h|🌑 Двое суток|Провести в хабе 48 часов|minutesTotal|2880
t72h|🌒 Трое суток|Провести в хабе 72 часа|minutesTotal|4320
t100h|🏛️ Легенда хаба|Провести в хабе 100 часов|minutesTotal|6000
r1|🚀 Первый запуск|Запустить любой скрипт|runsTotal|1
r3|🎯 Три запуска|Запустить скрипты 3 раза|runsTotal|3
r5|🎮 Пять запусков|Запустить скрипты 5 раз|runsTotal|5
r10|🕹️ Десять запусков|Запустить скрипты 10 раз|runsTotal|10
r25|📀 Двадцать пять|Запустить скрипты 25 раз|runsTotal|25
r50|💿 Пятьдесят|Запустить скрипты 50 раз|runsTotal|50
r100|🗄️ Сто запусков|Запустить скрипты 100 раз|runsTotal|100
r250|🏆 Двести пятьдесят|Запустить скрипты 250 раз|runsTotal|250
r500|🧿 Пятьсот|Запустить скрипты 500 раз|runsTotal|500
s1|⚔️ Первый меч|Запустить Dark SFOTH|runsSfoth|1
s3|🗡️ Три клинка|Запустить Dark SFOTH 3 раза|runsSfoth|3
s5|🛡️ Пять клинков|Запустить Dark SFOTH 5 раз|runsSfoth|5
s10|🌪️ Вихрь стали|Запустить Dark SFOTH 10 раз|runsSfoth|10
s25|🏵️ Мастер клинка|Запустить Dark SFOTH 25 раз|runsSfoth|25
s50|🏵️ Полсотни клинков|Запустить Dark SFOTH 50 раз|runsSfoth|50
af1|☣️ Вход в зону|Запустить AFTERMATH|runsAftermath|1
af10|🛡️ Выживший|Запустить AFTERMATH 10 раз|runsAftermath|10
af25|☢️ Сталкер пустоши|Запустить AFTERMATH 25 раз|runsAftermath|25
af50|🎖️ Ветеран зоны|Запустить AFTERMATH 50 раз|runsAftermath|50
af100|☠️ Хозяин зоны|Запустить AFTERMATH 100 раз|runsAftermath|100
res1|🏚️ Первый рейд|Запустить Residence Massacre|runsResidence|1
res3|🔦 Три рейда|Запустить Residence 3 раза|runsResidence|3
res5|🩸 Пять рейдов|Запустить Residence 5 раз|runsResidence|5
res10|🧱 Десять рейдов|Запустить Residence 10 раз|runsResidence|10
res25|🏚️ Хозяин особняка|Запустить Residence 25 раз|runsResidence|25
res50|🕯️ Полсотни рейдов|Запустить Residence 50 раз|runsResidence|50
gen1|💡 Искра|Починить генератор|genRepairs|1
gen5|🔌 Проводник|Починить 5 генераторов|genRepairs|5
gen10|⚡ Электрик|Починить 10 генераторов|genRepairs|10
gen25|🔧 Мастер-электрик|Починить 25 генераторов|genRepairs|25
gen50|🛠️ Инженер|Починить 50 генераторов|genRepairs|50
gen100|🏭 Главный энергетик|Починить 100 генераторов|genRepairs|100
gen250|🌐 Повелитель тока|Починить 250 генераторов|genRepairs|250
gen500|🔋 Живое электричество|Починить 500 генераторов|genRepairs|500
rep1|🩹 Первый ремонт|Починить что-либо 1 раз|repairs|1
rep50|🧰 Ремонтник|Починить что-либо 50 раз|repairs|50
peer1|🤝 Не один|Быть на сервере с пользователем CoolHub|maxHubPeers|1
peer5|👥 Компания|Быть на сервере с 5 пользователями CoolHub|maxHubPeers|5
peer10|🎉 Толпа|Быть на сервере с 10 пользователями CoolHub|maxHubPeers|10
ach5|⭐ Пять ачивок|Открыть 5 достижений|achCount|5
ach10|🌟 Десять ачивок|Открыть 10 достижений|achCount|10
ach20|✨ Двадцать ачивок|Открыть 20 достижений|achCount|20
ach30|💫 Тридцать ачивок|Открыть 30 достижений|achCount|30
ach40|🔰 Сорок ачивок|Открыть 40 достижений|achCount|40
ach50|🎖️ Пятьдесят ачивок|Открыть 50 достижений|achCount|50
ach60|🏅 Шестьдесят ачивок|Открыть 60 достижений|achCount|60
ach70|🥇 Семьдесят ачивок|Открыть 70 достижений|achCount|70
ach80|👑 Восемьдесят ачивок|Открыть 80 достижений|achCount|80
ach85|💎 Почти всё|Открыть 85 достижений|achCount|85
u1|🖱️ Первый клик|Нажать утилиту|utilClicks|1
u5|🖲️ Пять утилит|Нажать утилиты 5 раз|utilClicks|5
u10|⌨️ Десять утилит|Нажать утилиты 10 раз|utilClicks|10
u50|🧩 Пятьдесят утилит|Нажать утилиты 50 раз|utilClicks|50
u100|🛠️ Сто утилит|Нажать утилиты 100 раз|utilClicks|100
sess1|🚪 Первая сессия|Запустить хаб|sessions|1
sess2|🚪 Две сессии|Запустить хаб 2 раза|sessions|2
sess5|🚪 Пять сессий|Запустить хаб 5 раз|sessions|5
sess20|🚪 Двадцать сессий|Запустить хаб 20 раз|sessions|20
air5|🪂 Пять секунд|Пять секунд в воздухе|maxAirStreak|5
air8|🪁 Восемь секунд|Восемь секунд в воздухе|maxAirStreak|8
air15|🎈 Пятнадцать секунд|Пятнадцать секунд в воздухе|maxAirStreak|15
air30|🌬️ Тридцать секунд|Тридцать секунд в воздухе|maxAirStreak|30
tp1|🌀 Первый прыжок|Телепортироваться|teleports|1
tp10|🌀 Десять прыжков|Телепортироваться 10 раз|teleports|10
tp30|🌍 Тридцать прыжков|Телепортироваться 30 раз|teleports|30
rst1|♻️ Первый сброс|Сбросить персонажа|resets|1
rst3|♻️ Три сброса|Сбросить персонажа 3 раза|resets|3
fr1|🖼️ Первая рамка|Надеть любую рамку|framesUsed|1
fr3|🖼️ Три рамки|Сменить рамку 3 раза|framesUsed|3
fr10|🖼️ Десять рамок|Сменить рамку 10 раз|framesUsed|10
cp1|📋 Копировщик|Скопировать ссылку на игру|copied|1
th1|🎨 Первая тема|Сменить тему|themesUsed|1
th3|🎨 Три темы|Сменить тему 3 раза|themesUsed|3
gojo|👁️ Шесть Глаз|Активировать образ Годжо|usedGojo|1
bigjoin|👑 Наследие|Активировать образ BigJoinRU|usedBigJoin|1
dual1|🔀 Двойной запуск|Запустить SFOTH и AFTERMATH в одной сессии|dualScript|1
ludoman|🎰 Лудоман|Сменить рамку 20 раз|framesUsed|20
]=]):gmatch("[^\n]+") do
	local f = split(line)
	achList[#achList+1] = { key = f[1], name = f[2], desc = f[3], stat = f[4], goal = tonumber(f[5]) }
end

-- рамки
local frames = {}
for line in ([=[
default|Стандарт|240,240,240|130,130,130|2|
rookie|Росток|95,235,140|35,145,80|2.4|t15m
regular|Постоялец|80,210,255|30,115,220|2.6|t1h
veteran|Ветеран|255,155,45|215,50,35|2.8|t12h
master|Мастер|195,90,255|95,45,210|3.0|t48h
legend|Легенда|255,215,90|200,110,20|3.1|t100h
champion|Чемпион|120,255,200|20,160,120|3.2|r50
mythic|Мифик|255,90,140|120,20,90|3.2|r100
love|Валентин|255,140,190|210,40,110|3.0|ach50
void|Пустота|80,80,110|10,10,20|3.4|af25
prism|Призма|255,120,255|90,200,255|3.4|res10
infinity|Бесконечность|120,255,255|60,90,255|3.5|gen50
jackpot|Джекпот|255,225,80|255,140,20|3.5|ludoman
crown|Корона|255,240,120|200,140,20|3.6|ach70
top3|Топ-3 лидерборда|255,195,90|195,115,45|3.0|peer1
top1|Король лидерборда|255,235,85|255,155,20|3.4|peer5
chair|Абсолютный стул|255,230,75|255,120,25|3.4|r250
plat|Абсолютная платина|220,250,255|255,210,115|3.5|ach85
dev|Разработчик|120,255,150|20,120,60|3.0|
]=]):gmatch("[^\n]+") do
	local f = split(line)
	frames[#frames+1] = { id = f[1], name = f[2], c1 = cols(f[3]), c2 = cols(f[4]), thick = tonumber(f[5]), achKey = (f[6] ~= "" and f[6] or nil) }
end

local function frameById(id)
	for _, f in ipairs(frames) do if f.id == id then return f end end
	return frames[1]
end
local function isFrameOpen(f) return not f.achKey or Stats.unlocked[f.achKey] == true end
local function achName(key)
	for _, a in ipairs(achList) do if a.key == key then return a.name end end
	return key or "?"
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

-- тосты
local Toast = FR(SG, { Size = off(360,58), Position = ud(0.5,0,1,84), AnchorPoint = Vector2.new(0.5,1), BackgroundColor3 = rgb(12,12,13), Visible = false, ZIndex = 400 }, 10, rgb(255,215,70), 1.6)
FR(Toast, { Size = ud(0,3,1,-12), Position = off(8,6), BackgroundColor3 = rgb(255,215,70), BorderSizePixel = 0, ZIndex = 401 }, 2)
local toastHead = L(Toast, { Size = ud(1,-26,0,14), Position = off(18,8), BackgroundTransparency = 1, Text = "ДОСТИЖЕНИЕ", TextColor3 = rgb(150,150,150), Font = E.Font.GothamBold, TextSize = 9, TextXAlignment = E.TextXAlignment.Left, ZIndex = 401 })
local toastBody = L(Toast, { Size = ud(1,-26,0,30), Position = off(18,22), BackgroundTransparency = 1, TextColor3 = rgb(255,215,70), Font = E.Font.GothamBlack, TextSize = 12, TextXAlignment = E.TextXAlignment.Left, TextWrapped = true, TextYAlignment = E.TextYAlignment.Top, ZIndex = 401 })

local toastQueue, toastBusy = {}, false
local function toast(title, kind)
	toastQueue[#toastQueue+1] = { t = title, k = kind or "ДОСТИЖЕНИЕ" }
	if toastBusy then return end
	toastBusy = true
	task.spawn(function()
		while #toastQueue > 0 and SG.Parent do
			local item = table.remove(toastQueue, 1)
			toastHead.Text, toastBody.Text = item.k, item.t
			Toast.Visible = true
			tw(Toast, 0.3, { Position = ud(0.5,0,1,-14) }, E.EasingStyle.Back)
			task.wait(2.8)
			tw(Toast, 0.25, { Position = ud(0.5,0,1,84) })
			task.wait(0.3)
			Toast.Visible = false
		end
		toastBusy = false
	end)
end

local refreshAch, refreshFrames, refreshProfile, paintThemes, closeLB

local function checkAchievements()
	local changed = false
	for _, a in ipairs(achList) do
		if not Stats.unlocked[a.key] and getAchCur(a) >= a.goal then
			Stats.unlocked[a.key] = true
			changed = true
			toast(a.name)
			for _, f in ipairs(frames) do
				if f.achKey == a.key then task.delay(0.4, function() toast("🔓 " .. f.name, "РАМКА ОТКРЫТА") end) end
			end
		end
	end
	if changed then
		saveStats()
		if refreshAch then refreshAch() end
		if refreshFrames then refreshFrames() end
		if refreshProfile then refreshProfile() end
	end
end

_G.CoolHub_AddStat = function(k, v)
	if type(Stats[k]) == "number" then Stats[k] += (v or 1) elseif type(Stats[k]) == "boolean" then Stats[k] = true end
	checkAchievements()
	saveSoon()
end
getgenv().CoolHub_AddStat = _G.CoolHub_AddStat
_G.CoolHub_SetMax = function(k, v)
	if type(Stats[k]) == "number" and (v or 0) > Stats[k] then Stats[k] = v; checkAchievements(); saveSoon() end
end
getgenv().CoolHub_SetMax = _G.CoolHub_SetMax

-- окно
local W, H, TOP, SIDE, GAP, CH = 640, 360, 44, 136, 10, 118
local CW = math.floor((W - SIDE - GAP * 3) / 2)

local Mini = B(SG, { Size = off(46,46), Position = ud(0,12,0.5,-23), Text = "CH", Font = E.Font.GothamBlack, TextSize = 15, BackgroundColor3 = rgb(10,10,11), TextColor3 = W1, Visible = false, ZIndex = 200, AutoButtonColor = false }, 10, rgb(232,50,58), 1.6)
local miniStroke = Mini:FindFirstChildOfClass("UIStroke")

local Main = FR(SG, { Size = off(W,H), BackgroundColor3 = rgb(13,14,16), ZIndex = 100, ClipsDescendants = true }, 14)
local mScale = new("UIScale", Main)

local Border = FR(Main, { Size = ud(1,0,1,0), BackgroundTransparency = 1, ZIndex = 102 }, 14, rgb(232,50,58), 1.6)
local bStroke = Border:FindFirstChildOfClass("UIStroke")
bStroke.ApplyStrokeMode = E.ApplyStrokeMode.Border
bStroke.LineJoinMode = E.LineJoinMode.Round
local bGlow = FR(Main, { Size = ud(1,12,1,12), Position = ud(0,-6,0,-6), BackgroundColor3 = rgb(232,50,58), BackgroundTransparency = 0.9, BorderSizePixel = 0, ZIndex = 99 }, 19)

local function viewport() return workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(800,450) end
local function clampWindow()
	local vp, sc = viewport(), mScale.Scale
	Main.Position = off(math.clamp(Main.AbsolutePosition.X, 6, math.max(6, vp.X - W*sc - 6)), math.clamp(Main.AbsolutePosition.Y, 40, math.max(40, vp.Y - H*sc - 10)))
end
local function computeScale()
	local vp = viewport()
	mScale.Scale = math.clamp(math.min((vp.Y - 24) / H, (vp.X - 16) / W, 1), 0.5, 1)
end
local function placeWindow()
	local vp, sc = viewport(), mScale.Scale
	Main.Position = off(math.max(8, (vp.X - W*sc)/2), math.max(40, (vp.Y - H*sc)/2))
end
computeScale()
placeWindow()
bind(workspace:GetPropertyChangedSignal("CurrentCamera"), function()
	computeScale(); placeWindow()
end)
if workspace.CurrentCamera then
	bind(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"), function()
		computeScale(); clampWindow()
	end)
end

local function bracket(x, y, ax, ay)
	for _, sz in ipairs({ off(16,2), off(2,16) }) do
		table.insert(paintFill, FR(Main, { Size = sz, Position = ud(x,0,y,0), AnchorPoint = Vector2.new(ax,ay), BackgroundColor3 = rgb(232,50,58), BorderSizePixel = 0, ZIndex = 103 }, 1))
	end
end
bracket(0,0,0,0) bracket(1,0,1,0) bracket(0,1,0,1) bracket(1,1,1,1)

-- снег
local SnowLayer = FR(Main, { Size = ud(1,0,1,0), BackgroundTransparency = 1, ZIndex = 103, ClipsDescendants = true }, 14)
for i = 1, 10 do
	local flake = FR(SnowLayer, { Size = off(math.random(2,4), math.random(2,4)), BackgroundColor3 = rgb(225,245,255), BackgroundTransparency = 0.4, BorderSizePixel = 0, ZIndex = 103 }, 3)
	task.spawn(function()
		while SG.Parent do
			if SnowLayer.Visible then
				local x, dur = math.random(6, W - 6), math.random(50,110) / 10
				flake.Position = off(x, -8)
				flake.BackgroundTransparency = 0.35
				tw(flake, dur, { Position = off(x + math.random(-26,26), H + 8), BackgroundTransparency = 0.9 }, E.EasingStyle.Linear)
				task.wait(dur + math.random(0,30) / 10)
			else
				task.wait(0.8)
			end
		end
	end)
end

local Garland = FR(Main, { Size = ud(1,-20,0,7), Position = ud(0,10,0,TOP-3), BackgroundTransparency = 1, ZIndex = 109 })
local garlandCols = { W1, rgb(112,216,245), rgb(232,50,58), rgb(150,240,255) }
local garlandDots = {}
for i = 1, math.floor(W / 16) do
	garlandDots[i] = FR(Garland, { Size = off(5,5), Position = ud(0,(i-1)*16+4,0,0), BackgroundColor3 = garlandCols[(i-1) % #garlandCols + 1], BorderSizePixel = 0, ZIndex = 109 }, 3)
end
task.spawn(function()
	local step = 1
	while SG.Parent do
		if Garland.Visible then
			for i, d in ipairs(garlandDots) do d.BackgroundTransparency = (((i + step) % 3) == 0) and 0 or 0.72 end
			step += 1
		end
		task.wait(0.35)
	end
end)

-- шапка
local Top = FR(Main, { Size = ud(1,0,0,TOP), BackgroundColor3 = rgb(16,17,19), BorderSizePixel = 0, ZIndex = 105, ClipsDescendants = true }, 14)
local HeadTitle = L(Top, { Size = ud(1,-140,1,0), Position = off(14,0), BackgroundTransparency = 1, Text = "COOLHUB", Font = E.Font.GothamBlack, TextSize = 13, TextColor3 = W1, TextXAlignment = E.TextXAlignment.Left, TextTruncate = E.TextTruncate.AtEnd, ZIndex = 107 })
local HeadGrad = new("UIGradient", HeadTitle)
HeadGrad.Color, HeadGrad.Rotation = ColorSequence.new(W1, rgb(150,155,165)), 20

local shine = FR(Top, { Size = off(70,1), Position = off(-100,0), BackgroundColor3 = W1, BackgroundTransparency = 0.93, BorderSizePixel = 0, ZIndex = 108, Rotation = -16 }, 0, nil, nil)
shine.Size = ud(0,70,1,0)
new("UIGradient", shine).Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0,1), NumberSequenceKeypoint.new(0.5,0.35), NumberSequenceKeypoint.new(1,1) })
task.spawn(function()
	while SG.Parent do
		shine.Position = off(-100, 0)
		tw(shine, 1.1, { Position = off(W + 40, 0) }, E.EasingStyle.Quad)
		task.wait(2.4)
	end
end)

L(Top, { Size = off(34,14), Position = ud(1,-110,0.5,-7), BackgroundTransparency = 1, Text = "v1.0", Font = E.Font.GothamBold, TextSize = 8, TextColor3 = rgb(120,124,132), TextXAlignment = E.TextXAlignment.Right, ZIndex = 107 })

local minBtn, minGlow = neon(Top, ud(0,30,0,26), ud(1,-72,0.5,-13), 7, rgb(150,155,165), 106)
minBtn.Text, minBtn.Font, minBtn.TextSize, minBtn.TextColor3 = "—", E.Font.GothamBold, 13, rgb(225,228,235)
minGlow.BackgroundTransparency = 0.93
local closeBtn, closeGlow = neon(Top, ud(0,30,0,26), ud(1,-38,0.5,-13), 7, rgb(232,80,90), 106)
closeBtn.Text, closeBtn.Font, closeBtn.TextSize, closeBtn.TextColor3 = "X", E.Font.GothamBlack, 12, rgb(255,120,130)
closeBtn.BackgroundColor3 = rgb(30,16,18)

-- сайдбар
local Side = FR(Main, { Size = ud(0,SIDE,1,-TOP), Position = ud(0,0,0,TOP), BackgroundColor3 = rgb(10,11,12), BorderSizePixel = 0, ZIndex = 105 })
FR(Side, { Size = ud(1,0,0,1), BackgroundColor3 = rgb(38,40,46), BorderSizePixel = 0, ZIndex = 106 })
local SideInner = FR(Side, { Size = ud(1,-14,1,-14), Position = off(7,7), BackgroundColor3 = rgb(14,15,17), ZIndex = 106 }, 12, rgb(46,48,54), 1.2)

local navBtns = {}
for i, d in ipairs({ { "🎮", "Скрипты" }, { "🛠", "Утилиты" }, { "👤", "Профиль" }, { "🏆", "Достижения" }, { "⚙", "Настройки" } }) do
	local b, g = neon(SideInner, ud(1,-16,0,48), ud(0,8,0,8 + (i-1)*54), 10, rgb(112,216,245), 107)
	g.BackgroundTransparency = 0.9
	local ic = L(b, { Size = off(22,1), Position = off(6,0), BackgroundTransparency = 1, Text = d[1], Font = E.Font.GothamBold, TextSize = 13, TextColor3 = rgb(140,145,155), ZIndex = 108 })
	ic.Size = ud(0,22,1,0)
	local tx = L(b, { Size = ud(1,-32,1,0), Position = off(28,0), BackgroundTransparency = 1, Text = d[2], Font = E.Font.GothamBold, TextSize = 8, TextColor3 = rgb(140,145,155), TextXAlignment = E.TextXAlignment.Left, TextTruncate = E.TextTruncate.AtEnd, ZIndex = 108 })
	local bar = FR(b, { Size = ud(0,2,1,-14), Position = off(0,7), BackgroundColor3 = rgb(112,216,245), BorderSizePixel = 0, Visible = false, ZIndex = 109 }, 1)
	navBtns[i] = { btn = b, ic = ic, tx = tx, glow = g, bar = bar, icBase = ic.Position }
end

-- контент
local Content = FR(Main, { Size = ud(1,-SIDE,1,-TOP), Position = ud(0,SIDE,0,TOP), BackgroundTransparency = 1, ZIndex = 104 })
local pages = {}
for i = 1, 5 do
	local page = mk("ScrollingFrame", { Size = ud(1,0,1,0), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = rgb(70,73,80), CanvasSize = ud(0,0,0,0), Visible = i == 1, ZIndex = 104 }, Content)
	local pad = new("UIPadding", page)
	pad.PaddingLeft, pad.PaddingRight, pad.PaddingTop, pad.PaddingBottom = UDim.new(0,GAP), UDim.new(0,GAP), UDim.new(0,GAP), UDim.new(0,10)
	pages[i] = page
end

local function setTab(i)
	for k, p in ipairs(pages) do p.Visible = (k == i) end
	local t = activeTheme()
	for k, n in ipairs(navBtns) do
		local on = k == i
		n.btn.BackgroundColor3 = on and rgb(24,26,30) or rgb(18,19,22)
		n.glow.BackgroundTransparency = on and 0.72 or 0.94
		n.ic.TextColor3 = on and t.accent or rgb(140,145,155)
		n.tx.TextColor3 = on and t.accent or rgb(140,145,155)
		n.bar.BackgroundColor3 = t.accent
		n.bar.Visible = on
		local st = n.btn:FindFirstChildOfClass("UIStroke")
		if st then st.Transparency = on and 0 or 0.65 end
		if on then
			n.ic.Position = n.icBase + off(5, 0)
			tw(n.ic, 0.3, { Position = n.icBase }, E.EasingStyle.Back, E.EasingDirection.Out)
			ripple(n.btn, t.accent)
			flashStroke(n.btn, t.accent)
		end
	end
	if i == 3 then
		if refreshProfile then refreshProfile() end
		if refreshFrames then refreshFrames() end
	end
	if i == 4 and refreshAch then refreshAch() end
end
for i, n in ipairs(navBtns) do bind(n.btn.MouseButton1Click, function() pressScale(n.btn, 0.95); setTab(i) end) end

-- иконки игр
local uniCache = {}
local function placeIcon(placeId, img)
	local uni = uniCache[placeId]
	if not uni then
		local ok, res = httpJson("https://apis.roblox.com/universes/v1/places/" .. placeId .. "/universe")
		if ok and type(res) == "string" then
			local ok2, data = pcall(function() return Http:JSONDecode(res) end)
			if ok2 and data and data.universeId then uni = data.universeId end
		end
		uniCache[placeId] = uni
	end
	img.Image = "rbxthumb://type=GameIcon&id=" .. tostring(uni or placeId) .. "&w=150&h=150"
end

-- модалка
local ModalBg = FR(Main, { Size = ud(1,0,1,0), BackgroundColor3 = Color3.new(0,0,0), BackgroundTransparency = 1, Visible = false, ZIndex = 300 })
local Modal = FR(ModalBg, { Size = off(300,0), AutomaticSize = E.AutomaticSize.Y, Position = ud(0.5,0,0.5,40), AnchorPoint = Vector2.new(0.5,0.5), BackgroundColor3 = rgb(17,18,21), ZIndex = 301 }, 14, rgb(232,50,58), 1.4)
local mPad = new("UIPadding", Modal)
mPad.PaddingTop, mPad.PaddingBottom = UDim.new(0,12), UDim.new(0,12)
mPad.PaddingLeft, mPad.PaddingRight = UDim.new(0,12), UDim.new(0,12)
local ModalList = new("UIListLayout", Modal)
ModalList.Padding, ModalList.SortOrder = UDim.new(0,8), E.SortOrder.LayoutOrder

local mHead = FR(Modal, { Size = ud(1,0,0,34), LayoutOrder = 1, BackgroundTransparency = 1 })
local mIcon = mk("ImageLabel", { Size = off(34,34), BackgroundColor3 = rgb(24,25,29), Image = "", Visible = false, ZIndex = 302 }, mHead, 8, rgb(120,124,132), 1)
local mHeadCap = L(mHead, { Size = ud(1,-42,0,10), Position = off(42,4), BackgroundTransparency = 1, Text = "ЗАПУСК СКРИПТА", Font = E.Font.GothamBold, TextSize = 8, TextColor3 = rgb(140,144,152), TextXAlignment = E.TextXAlignment.Left, ZIndex = 302 })
local mTitle = L(mHead, { Size = ud(1,-42,0,18), Position = off(42,15), BackgroundTransparency = 1, Text = "", Font = E.Font.GothamBlack, TextSize = 13, TextColor3 = W1, TextXAlignment = E.TextXAlignment.Left, TextTruncate = E.TextTruncate.AtEnd, ZIndex = 302 })
local mBody = L(Modal, { Size = ud(1,0,0,0), LayoutOrder = 2, AutomaticSize = E.AutomaticSize.Y, BackgroundTransparency = 1, Text = "", Font = E.Font.Gotham, TextSize = 11, TextColor3 = rgb(165,169,177), TextXAlignment = E.TextXAlignment.Left, TextWrapped = true, ZIndex = 302 })
local mFile = L(Modal, { Size = ud(1,0,0,12), LayoutOrder = 3, BackgroundTransparency = 1, Text = "", Font = E.Font.Code, TextSize = 9, TextColor3 = rgb(110,114,122), TextXAlignment = E.TextXAlignment.Left, ZIndex = 302 })

local mBtns = FR(Modal, { Size = ud(1,0,0,30), LayoutOrder = 4, BackgroundTransparency = 1, ZIndex = 302 })
local btnYes, btnYesGlow = neon(mBtns, ud(0.5,-4,1,0), ud(0,0,0,0), 7, rgb(228,230,236), 303)
btnYes.Text, btnYes.Font, btnYes.TextSize, btnYes.TextColor3 = "Запустить", E.Font.GothamBold, 12, rgb(228,230,236)
btnYes.BackgroundColor3, btnYes.ClipsDescendants = rgb(26,27,31), true
local btnNo, btnNoGlow = neon(mBtns, ud(0.5,-4,1,0), ud(0.5,4,0,0), 7, rgb(120,124,132), 303)
btnNo.Text, btnNo.Font, btnNo.TextSize, btnNo.TextColor3 = "Отмена", E.Font.GothamBold, 12, rgb(200,204,212)
btnNoGlow.BackgroundTransparency = 0.94

local pending, loading, openedAt, activeBar = nil, false, 0, nil

local function clearBar()
	if activeBar then
		if activeBar.Parent then activeBar:Destroy() end
		activeBar = nil
	end
end

local function resetYesBtn()
	clearBar()
	pressBase[btnYes] = ud(0.5,-4,1,0)
	btnYes.Size, btnYes.BackgroundColor3 = ud(0.5,-4,1,0), rgb(26,27,31)
	btnYes.TextColor3, btnYes.Text = rgb(228,230,236), "Запустить"
	btnNo.Visible, btnNo.Size = true, ud(0.5,-4,1,0)
end

local function openModal(title, body, file, placeId, cb)
	mTitle.Text, mBody.Text, mFile.Text = title, body, file or ""
	mFile.Visible = file ~= nil
	mIcon.Image = ""
	mIcon.Visible = placeId ~= nil
	mHeadCap.Position = placeId and off(42, 4) or off(0, 4)
	mTitle.Position = placeId and off(42, 15) or off(0, 15)
	mTitle.Size = placeId and ud(1, -42, 0, 18) or ud(1, 0, 0, 18)
	mHeadCap.Size = placeId and ud(1, -42, 0, 10) or ud(1, 0, 0, 10)
	if placeId then task.spawn(function() pcall(placeIcon, placeId, mIcon) end) end
	pending, loading = cb, false
	openedAt = os.clock()
	resetYesBtn()
	ModalBg.Visible, ModalBg.BackgroundTransparency = true, 1
	Modal.Position, Modal.Size = ud(0.5,0,0.5,40), off(300,0)
	tw(ModalBg, 0.18, { BackgroundTransparency = 0.55 }, E.EasingStyle.Quad)
	tw(Modal, 0.34, { Position = ud(0.5,0,0.5,0) }, E.EasingStyle.Back, E.EasingDirection.Out)
end

local function closeModal()
	if not ModalBg.Visible then return end
	pending, loading = nil, false
	tw(Modal, 0.16, { Position = ud(0.5,0,0.5,24) }, E.EasingStyle.Quad, E.EasingDirection.In)
	tw(ModalBg, 0.18, { BackgroundTransparency = 1 })
	task.delay(0.2, function() ModalBg.Visible = false; Modal.Size = off(300,0) end)
end

bind(btnNo.MouseButton1Click, function()
	if loading then return end
	pressScale(btnNo, 0.92); ripple(btnNo)
	closeModal()
end)

bind(btnYes.MouseButton1Click, function()
	ripple(btnYes)
	if loading or not pending then return end
	pressScale(btnYes, 0.94)
	local fn = pending
	loading = true
	btnYes.Text, btnYes.TextColor3 = "ЗАГРУЗКА", rgb(160,164,172)
	btnNo.Visible = false
	tw(btnYes, 0.22, { Size = ud(1,0,1,0) }, E.EasingStyle.Quad)
	pressBase[btnYes] = ud(1,0,1,0)

	local bar = FR(btnYes, { Size = ud(0,0,1,0), BackgroundColor3 = W1, BackgroundTransparency = 0.84, BorderSizePixel = 0, ZIndex = 303 }, 7)
	activeBar = bar
	local shim = FR(bar, { Size = off(40,1), BackgroundColor3 = W1, BackgroundTransparency = 0.7, BorderSizePixel = 0, ZIndex = 303 })
	shim.Size = ud(0,40,1,0)
	new("UIGradient", shim).Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0,1), NumberSequenceKeypoint.new(0.5,0.4), NumberSequenceKeypoint.new(1,1) })
	tw(bar, 1.4, { Size = ud(0.86,0,1,0) }, E.EasingStyle.Quad)
	task.spawn(function()
		while activeBar == bar and bar.Parent do
			shim.Position = off(-40,0)
			tw(shim, 0.6, { Position = ud(1,0,0,0) }, E.EasingStyle.Linear)
			task.wait(0.62)
		end
	end)

	task.spawn(function()
		local ok, err = pcall(fn)
		loading = false
		if not ok then
			warn("[CoolHub] " .. tostring(err))
			btnYes.Text, btnYes.TextColor3 = "✕  ОШИБКА", rgb(255,120,128)
			bar.BackgroundColor3 = rgb(255,80,90)
			shake(Modal)
			task.delay(1.8, function()
				if not ModalBg.Visible then return end
				resetYesBtn()
				pressBase[btnYes], btnYes.Size = ud(1,0,1,0), ud(1,0,1,0)
				btnYes.Text, btnYes.TextColor3 = "Повторить", rgb(228,230,236)
			end)
		else
			bar.BackgroundColor3 = rgb(110,240,155)
			tw(bar, 0.2, { Size = ud(1,0,1,0) })
			tw(btnYes, 0.2, { BackgroundColor3 = rgb(24,46,32) })
			btnYes.Text, btnYes.TextColor3 = "✓  ГОТОВО", rgb(150,255,180)
			task.delay(0.6, closeModal)
		end
	end)
end)

bind(UIS.InputBegan, function(inp)
	if not ModalBg.Visible or loading then return end
	if inp.UserInputType ~= E.UserInputType.MouseButton1 and inp.UserInputType ~= E.UserInputType.Touch then return end
	if os.clock() - openedAt < 0.2 then return end
	if not insideRect(Modal, Vector2.new(inp.Position.X, inp.Position.Y)) then closeModal() end
end)

-- перетаскивание
local dragging, dragStart, startPos
bind(Top.InputBegan, function(inp)
	if inp.UserInputType ~= E.UserInputType.MouseButton1 and inp.UserInputType ~= E.UserInputType.Touch then return end
	dragging, dragStart, startPos = true, inp.Position, Main.AbsolutePosition
end)
bind(UIS.InputChanged, function(inp)
	if not dragging then return end
	if inp.UserInputType ~= E.UserInputType.MouseMovement and inp.UserInputType ~= E.UserInputType.Touch then return end
	local d = inp.Position - dragStart
	Main.Position = off(startPos.X + d.X, startPos.Y + d.Y)
end)
bind(UIS.InputEnded, function(inp)
	if inp.UserInputType == E.UserInputType.MouseButton1 or inp.UserInputType == E.UserInputType.Touch then
		if dragging then dragging = false; clampWindow() end
	end
end)

local collapsed = false
local function collapse()
	collapsed = true
	if ModalBg.Visible then closeModal() end
	Mini.Visible = true
	Mini.Size = off(30,30)
	tw(Mini, 0.2, { Size = off(46,46) }, E.EasingStyle.Back)
	Main.Visible = false
end
local function expand()
	collapsed = false
	Mini.Visible, Main.Visible = false, true
	computeScale()
	clampWindow()
end
bind(minBtn.MouseButton1Click, collapse)
bind(closeBtn.MouseButton1Click, collapse)
bind(Mini.MouseButton1Click, expand)
bind(UIS.InputBegan, function(inp, gp)
	if gp then return end
	if inp.KeyCode == CONFIG.toggleKey then
		if collapsed then expand() else collapse() end
	elseif inp.KeyCode == E.KeyCode.Escape then
		if ModalBg.Visible and not loading then
			closeModal()
		elseif closeLB then
			closeLB()
		end
	end
end)

-- тема
local function applyTheme()
	local t = activeTheme()
	for _, o in ipairs(paintStroke) do
		local st = o:FindFirstChildOfClass("UIStroke")
		if st then st.Color = t.accent end
	end
	for _, o in ipairs(paintGlow) do o.BackgroundColor3 = t.accent end
	for _, o in ipairs(paintGrad) do if o:IsA("UIGradient") then o.Color = ColorSequence.new(t.cardA, t.cardB) end end
	for _, o in ipairs(paintFill) do
		o.BackgroundColor3 = t.border
		if o:IsA("TextButton") then o.TextColor3 = t.accentText end
	end
	for _, c in ipairs(cardParts) do
		c.card:FindFirstChildOfClass("UIStroke").Color = t.cardStroke
		c.icon:FindFirstChildOfClass("UIStroke").Color = t.cardStroke
		c.btn.BackgroundColor3, c.btn.TextColor3 = t.btnBg, t.btnText
		c.btn:FindFirstChildOfClass("UIStroke").Color = t.cardStroke
		c.glow.BackgroundColor3 = t.accent
		c.glow.BackgroundTransparency = t.glowT
	end
	bStroke.Color, bGlow.BackgroundColor3 = t.border, t.border
	Main.BackgroundColor3, Side.BackgroundColor3 = t.panel, t.side
	HeadTitle.Text = t.header
	if miniStroke then
		miniStroke.Color = t.border
		Mini.BackgroundColor3, Mini.TextColor3 = t.panel, t.accent
	end
	local isWinter = (Stats.theme == "winter") or (Stats.theme == "auto" and seasonTheme() == "winter")
	SnowLayer.Visible, Garland.Visible = isWinter, isWinter
end

-- скрипты
local scripts = {
	{ id = "sfoth", name = "Dark SFOTH", desc = "360° хитбокс, пресеты образов и авто-сбор мечей", file = "DarkSFOTH.lua", placeIds = { 114899836055363, 487316, 1215581239 } },
	{ id = "aftermath", name = "Aftermath", desc = "ESP игроков и генераторов, авто-починка и анти-инфекция", file = "Aftermath.lua", placeIds = { 100915453230971, 112900328111176, 13967662135 } },
	{ id = "residence", name = "Residence Massacre", desc = "ESP аномалий и генераторов, авто-ремонт и яркий свет", file = "Residence.lua", placeIds = { 14437001043, 14896802601, 16667550979 } },
}
local function isHere(item)
	for _, id in ipairs(item.placeIds or {}) do if id == game.PlaceId then return true end end
	return false
end

local function launch(item)
	local fn, err = compile(getRepoFile(item.file))
	if not fn then error(err) end
	local ok, runErr = pcall(fn)
	pcall(function()
		Stats.runsTotal += 1
		if item.id == "sfoth" then Stats.runsSfoth += 1
		elseif item.id == "aftermath" then Stats.runsAftermath += 1
		elseif item.id == "residence" then Stats.runsResidence += 1 end
		if Stats.runsSfoth > 0 and Stats.runsAftermath > 0 then Stats.dualScript = true end
		saveStats()
		checkAchievements()
		syncFirebase()
	end)
	if CONFIG.collapseOnLaunch then pcall(collapse) end
	if not ok then
		warn("[CoolHub] скрипт " .. item.id .. ": " .. tostring(runErr))
		error(runErr)
	end
end

pages[1].CanvasSize = ud(0,0,0,GAP*3 + CH*2)
for i, item in ipairs(scripts) do
	local slot = ({ { GAP, GAP }, { GAP*2 + CW, GAP }, { GAP, GAP*2 + CH } })[i]
	if slot then
		local okCard, errCard = pcall(function()
			local t = activeTheme()
			local card = FR(pages[1], { Size = off(CW,CH), Position = off(slot[1], slot[2]), BackgroundColor3 = rgb(20,21,24), ClipsDescendants = true, ZIndex = 2 }, 11, t.cardStroke, isHere(item) and 1.8 or 1)
			local cg = new("UIGradient", card)
			cg.Rotation, cg.Color = 90, ColorSequence.new(t.cardA, t.cardB)
			table.insert(paintGrad, cg)
			local cardGlow = FR(card, { Size = ud(1,10,1,10), Position = ud(0,-5,0,-5), BackgroundColor3 = t.accent, BackgroundTransparency = t.glowT, BorderSizePixel = 0, ZIndex = 1 }, 15)
			local icon = mk("ImageLabel", { Size = off(42,42), Position = off(9,9), BackgroundColor3 = rgb(24,25,29), Image = "", ZIndex = 3 }, card, 8, t.cardStroke, 1)
			task.spawn(function() pcall(placeIcon, item.placeIds[1], icon) end)
			L(card, { Size = ud(1,-70,0,18), Position = off(58,21), BackgroundTransparency = 1, Text = item.name, Font = E.Font.GothamBlack, TextSize = 11, TextColor3 = W1, TextXAlignment = E.TextXAlignment.Left, TextTruncate = E.TextTruncate.AtEnd, ZIndex = 4 })
			L(card, { Size = ud(1,-70,0,30), Position = off(58,43), BackgroundTransparency = 1, Text = item.desc, Font = E.Font.Gotham, TextSize = 9, TextColor3 = rgb(155,159,168), TextWrapped = true, TextYAlignment = E.TextYAlignment.Top, TextTruncate = E.TextTruncate.AtEnd, ZIndex = 4 })
			local start = B(card, { Size = ud(1,-18,0,26), Position = ud(0,9,1,-35), Text = "Старт", Font = E.Font.GothamBlack, TextSize = 10, BackgroundColor3 = t.btnBg, TextColor3 = t.btnText, AutoButtonColor = false, ZIndex = 5 }, 6, t.cardStroke, 1.3)
			bind(start.MouseButton1Click, function()
				pressScale(start, 0.94)
				ripple(start, t.accent)
				flashStroke(card, t.accent)
				openModal(item.name, item.desc, "Файл: " .. item.file, item.placeIds[1], function() launch(item) end)
			end)
			bind(start.MouseEnter, function() flashStroke(start, t.accent) end)
			table.insert(cardParts, { card = card, icon = icon, btn = start, glow = cardGlow })
			bind(card.MouseEnter, function()
				tw(card:FindFirstChildOfClass("UIStroke"), 0.12, { Color = t.accent, Transparency = 0 })
				tw(cardGlow, 0.15, { BackgroundTransparency = math.max(0.6, t.glowT - 0.18) })
				tw(start:FindFirstChildOfClass("UIStroke"), 0.12, { Transparency = 0 })
			end)
			bind(card.MouseLeave, function()
				tw(card:FindFirstChildOfClass("UIStroke"), 0.2, { Color = t.cardStroke })
				tw(cardGlow, 0.2, { BackgroundTransparency = t.glowT })
				tw(start:FindFirstChildOfClass("UIStroke"), 0.2, { Transparency = 0.35 })
			end)
		end)
		if not okCard then warn("[CoolHub] карточка " .. item.id .. ": " .. tostring(errCard)) end
	end
end

-- хелпер страницы-списка
local function listify(pg, pad)
	local l = new("UIListLayout", pg)
	l.Padding, l.SortOrder = UDim.new(0, pad), E.SortOrder.LayoutOrder
	local function upd() pg.CanvasSize = ud(0,0,0, l.AbsoluteContentSize.Y + 18) end
	upd()
	bind(l:GetPropertyChangedSignal("AbsoluteContentSize"), upd)
	return l
end

-- утилиты
local function buildUtils()
	listify(pages[2], 6)
	local utilList = {
		{ "🔄 Переподключиться", function() Stats.teleports += 1; TPS:Teleport(game.PlaceId, LP) end },
		{ "🌐 Сменить сервер", function()
			local ok, res = httpJson("https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100")
			if not ok or type(res) ~= "string" then error("нет ответа") end
			for _, s in ipairs(Http:JSONDecode(res).data or {}) do
				if s.playing < s.maxPlayers and s.id ~= game.JobId then
					Stats.teleports += 1
					TPS:TeleportToPlaceInstance(game.PlaceId, s.id, LP)
					return
				end
			end
			error("свободных серверов нет")
		end },
		{ "📋 Скопировать ссылку", function()
			if setclipboard then setclipboard("https://www.roblox.com/games/" .. game.PlaceId) end
			Stats.copied += 1
			toast("Ссылка скопирована", "УТИЛИТА")
		end },
		{ "💡 Полная яркость", function() Light.Brightness, Light.ClockTime, Light.Ambient = 2.4, 14, rgb(150,150,150) end },
		{ "♻️ Сбросить персонажа", function() Stats.resets += 1; if LP.Character then LP.Character:BreakJoints() end end },
		{ "🛰️ Инфо о сервере", function() toast("JobId: " .. string.sub(game.JobId, 1, 12), "СЕРВЕР") end },
		{ "🧹 Убрать хаб", function() SG:Destroy() end },
	}
	for i, u in ipairs(utilList) do
		local b = B(pages[2], { Size = ud(1,0,0,34), LayoutOrder = i, Text = "  " .. u[1], Font = E.Font.GothamBold, TextSize = 10, BackgroundColor3 = rgb(20,21,24), TextColor3 = rgb(210,214,222), TextXAlignment = E.TextXAlignment.Left, AutoButtonColor = false }, 8, rgb(60,64,72), 1)
		bind(b.MouseButton1Click, function()
			pressScale(b, 0.98)
			ripple(b)
			flashStroke(b, activeTheme().accent)
			Stats.utilClicks += 1
			local ok, err = pcall(u[2])
			if not ok then toast("Ошибка: " .. tostring(err), "УТИЛИТА") end
			checkAchievements()
			saveStats()
		end)
		bind(b.MouseEnter, function() tw(b:FindFirstChildOfClass("UIStroke"), 0.12, { Color = activeTheme().accent, Transparency = 0 }); tw(b, 0.12, { BackgroundColor3 = rgb(26,28,32) }) end)
		bind(b.MouseLeave, function() tw(b:FindFirstChildOfClass("UIStroke"), 0.15, { Color = rgb(60,64,72) }); tw(b, 0.15, { BackgroundColor3 = rgb(20,21,24) }) end)
	end
end
local okU, errU = pcall(buildUtils)
if not okU then warn("[CoolHub] утилиты: " .. tostring(errU)) end

-- профиль
local function buildProfile()
	listify(pages[3], 6)

	local PCard = FR(pages[3], { Size = ud(1,0,0,76), LayoutOrder = 1, BackgroundColor3 = rgb(20,21,24) }, 10, rgb(60,64,72), 1)
	local AvHolder = FR(PCard, { Size = off(52,52), Position = ud(0,10,0.5,-26), BackgroundColor3 = rgb(26,27,31) }, 99)
	local avStroke = new("UIStroke", AvHolder)
	avStroke.Thickness, avStroke.ApplyStrokeMode = 2.2, E.ApplyStrokeMode.Border
	local avGrad = new("UIGradient", avStroke)
	avGrad.Color = ColorSequence.new(rgb(240,240,240), rgb(130,130,130))
	mk("ImageLabel", { Size = ud(1,-4,1,-4), Position = off(2,2), BackgroundTransparency = 1, Image = "rbxthumb://type=AvatarHeadShot&id=" .. LP.UserId .. "&w=150&h=150" }, AvHolder, 99)

	L(PCard, { Size = ud(1,-80,0,16), Position = off(70,10), BackgroundTransparency = 1, Text = LP.DisplayName, Font = E.Font.GothamBlack, TextSize = 11, TextColor3 = W1, TextXAlignment = E.TextXAlignment.Left, TextTruncate = E.TextTruncate.AtEnd })
	local rankLbl = L(PCard, { Size = ud(1,-80,0,14), Position = off(70,28), BackgroundTransparency = 1, Text = "", Font = E.Font.GothamBold, TextSize = 9, TextXAlignment = E.TextXAlignment.Left })
	local achLbl = L(PCard, { Size = ud(1,-80,0,13), Position = off(70,45), BackgroundTransparency = 1, Text = "", Font = E.Font.Gotham, TextSize = 9, TextColor3 = rgb(150,154,162), TextXAlignment = E.TextXAlignment.Left })

	refreshProfile = function()
		local rank, col = getRankInfo()
		rankLbl.Text, rankLbl.TextColor3 = "РАНГ: " .. rank, col
		achLbl.Text = "Достижений: " .. countUnlocked() .. " / " .. #achList
		local f = frameById(Stats.equipped)
		avGrad.Color, avStroke.Thickness = ColorSequence.new(f.c1, f.c2), f.thick
	end
	refreshProfile()

	local lbBtn = B(pages[3], { Size = ud(1,0,0,30), LayoutOrder = 2, Text = "🏆 Лидерборд", Font = E.Font.GothamBold, TextSize = 10, BackgroundColor3 = rgb(24,23,18), TextColor3 = rgb(255,215,90), AutoButtonColor = false }, 8, rgb(120,100,35), 1.3)
	L(pages[3], { Size = ud(1,0,0,14), LayoutOrder = 3, BackgroundTransparency = 1, Text = "РАМКИ", Font = E.Font.GothamBlack, TextSize = 9, TextColor3 = rgb(160,164,172), TextXAlignment = E.TextXAlignment.Left })

	local frameRows = {}

	local function paint(entry)
		local f, locked, equipped = entry.f, not isFrameOpen(entry.f), Stats.equipped == entry.f.id
		entry.swStroke.Transparency = locked and 0.72 or 0
		entry.nm.TextColor3 = locked and rgb(150,154,162) or W1
		local rowStroke = entry.row:FindFirstChildOfClass("UIStroke")
		rowStroke.Color = locked and rgb(50,52,58) or f.c1
		strokeBase[rowStroke] = { c = rowStroke.Color, t = 1 }
		if equipped then
			entry.st.Text, entry.st.TextColor3 = "НАДЕТА", rgb(120,255,160)
		elseif locked then
			entry.st.Text, entry.st.TextColor3 = "ЗАКРЫТА — " .. achName(f.achKey), rgb(120,124,132)
		else
			entry.st.Text, entry.st.TextColor3 = "ОТКРЫТА", rgb(150,154,162)
		end
		entry.btn.Text = equipped and "Надета" or (locked and "Закрыта" or "Надеть")
		entry.btn.TextColor3 = locked and rgb(120,124,132) or rgb(200,204,212)
	end

	for i, f in ipairs(frames) do
		local row = B(pages[3], { Size = ud(1,0,0,36), LayoutOrder = 100 + i, BackgroundColor3 = rgb(20,21,24), AutoButtonColor = false, Text = "" }, 8, rgb(50,52,58), 1)
		local sw = FR(row, { Size = off(24,24), Position = ud(0,8,0.5,-12), BackgroundColor3 = rgb(13,14,16) }, 12, f.c1, f.thick)
		new("UIGradient", sw:FindFirstChildOfClass("UIStroke")).Color = ColorSequence.new(f.c1, f.c2)
		local nm = L(row, { Size = ud(1,-90,0,14), Position = off(38,4), BackgroundTransparency = 1, Text = f.name, Font = E.Font.GothamBold, TextSize = 9, TextColor3 = W1, TextXAlignment = E.TextXAlignment.Left, TextTruncate = E.TextTruncate.AtEnd })
		local st = L(row, { Size = ud(1,-90,0,12), Position = off(38,19), BackgroundTransparency = 1, Text = "", Font = E.Font.Gotham, TextSize = 8, TextColor3 = rgb(120,124,132), TextXAlignment = E.TextXAlignment.Left, TextTruncate = E.TextTruncate.AtEnd })
		local btn = B(row, { Size = off(46,22), Position = ud(1,-54,0.5,-11), Text = "Надеть", Font = E.Font.GothamBold, TextSize = 9, BackgroundColor3 = rgb(30,34,40), TextColor3 = rgb(200,204,212), AutoButtonColor = false }, 5)

		local entry = { f = f, row = row, nm = nm, st = st, btn = btn, swStroke = sw:FindFirstChildOfClass("UIStroke") }
		frameRows[i] = entry
		paint(entry)

		bind(row.MouseButton1Click, function()
			pressScale(row, 0.98)
			if not isFrameOpen(f) then
				flashStroke(row, rgb(255,110,120))
				shake(row)
				task.delay(0.45, function() paint(entry) end)
				toast("Нужно достижение: " .. achName(f.achKey), "РАМКА ЗАКРЫТА")
				return
			end
			ripple(row, f.c1)
			Stats.equipped, Stats.framesUsed = f.id, Stats.framesUsed + 1
			saveStats()
			for _, r in ipairs(frameRows) do paint(r) end
			refreshProfile()
			checkAchievements()
			tw(avStroke, 0.1, { Thickness = f.thick + 3, Color = W1 }, E.EasingStyle.Quad)
			task.delay(0.16, function() tw(avStroke, 0.4, { Thickness = f.thick, Color = f.c1 }, E.EasingStyle.Back) end)
			local sg = sw:FindFirstChildOfClass("UIStroke"):FindFirstChildOfClass("UIGradient")
			tw(sg, 0.35, { Rotation = 90 }, E.EasingStyle.Quad)
			task.delay(0.36, function() tw(sg, 0.4, { Rotation = 0 }) end)
			toast("Надета: " .. f.name, "РАМКА")
		end)
	end

	refreshFrames = function() for _, r in ipairs(frameRows) do paint(r) end end

	-- лидерборд
	local LBBg = FR(Main, { Size = ud(1,0,1,0), BackgroundColor3 = Color3.new(0,0,0), BackgroundTransparency = 0.6, Visible = false, ZIndex = 310 })
	local LB = FR(LBBg, { Size = off(340,330), Position = ud(0.5,0,0.5,0), AnchorPoint = Vector2.new(0.5,0.5), BackgroundColor3 = rgb(7,7,8), ZIndex = 311 }, 16, rgb(232,50,58), 1.6)
	L(LB, { Size = ud(1,-50,0,18), Position = off(14,12), BackgroundTransparency = 1, Text = "ЛИДЕРБОРД", Font = E.Font.GothamBlack, TextSize = 13, TextColor3 = W1, TextXAlignment = E.TextXAlignment.Left, ZIndex = 312 })
	L(LB, { Size = ud(1,-50,0,12), Position = off(14,28), BackgroundTransparency = 1, Text = "ТОП-10 ПО ОЧКАМ", Font = E.Font.GothamBold, TextSize = 8, TextColor3 = rgb(130,134,142), TextXAlignment = E.TextXAlignment.Left, ZIndex = 312 })
	local lbClose = B(LB, { Size = off(24,24), Position = ud(1,-34,0,10), Text = "X", Font = E.Font.GothamBlack, TextSize = 11, BackgroundColor3 = rgb(30,16,18), TextColor3 = rgb(255,120,130), AutoButtonColor = false, ZIndex = 312 }, 6, rgb(232,80,90), 1.2)

	local lbScroll = mk("ScrollingFrame", { Size = ud(1,-24,0,224), Position = off(12,50), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = rgb(90,94,102), CanvasSize = ud(0,0,0,0), ZIndex = 312 }, LB)
	new("UIPadding", lbScroll).PaddingTop = UDim.new(0, 4)
	local lbLay = new("UIListLayout", lbScroll)
	lbLay.Padding, lbLay.SortOrder = UDim.new(0,4), E.SortOrder.LayoutOrder

	local lbRows = {}
	for i = 1, 10 do
		local bg = (i == 1 and rgb(255,199,0)) or (i == 2 and rgb(178,178,178)) or (i == 3 and rgb(168,102,62)) or rgb(18,19,22)
		local txtCol = (i > 3) and rgb(225,228,235) or rgb(16,12,6)
		local row = FR(lbScroll, { Size = ud(1,0,0,24), LayoutOrder = i, BackgroundColor3 = bg, BorderSizePixel = 0, ZIndex = 312 }, 5, rgb(40,42,48), 1)
		L(row, { Size = off(22,24), BackgroundTransparency = 1, Text = (i == 1 and "👑") or tostring(i), Font = E.Font.GothamBlack, TextSize = 9, TextColor3 = txtCol, ZIndex = 313 })
		local av = mk("ImageLabel", { Size = off(18,18), Position = off(24,3), BackgroundColor3 = rgb(30,32,36), Image = "", ZIndex = 313 }, row, 9)
		local nm = L(row, { Size = ud(1,-110,0,24), Position = off(48,0), BackgroundTransparency = 1, Text = "—", Font = E.Font.GothamBold, TextSize = 9, TextColor3 = txtCol, TextXAlignment = E.TextXAlignment.Left, TextTruncate = E.TextTruncate.AtEnd, ZIndex = 313 })
		local pts = L(row, { Size = off(54,24), Position = ud(1,-60,0,0), BackgroundTransparency = 1, Text = "", Font = E.Font.GothamBlack, TextSize = 9, TextColor3 = txtCol, TextXAlignment = E.TextXAlignment.Right, ZIndex = 313 })
		lbRows[i] = { row = row, nm = nm, pts = pts, av = av }
	end

	local lbNote = L(LB, { Size = ud(1,-24,0,14), Position = ud(0,12,0,282), BackgroundTransparency = 1, Text = "", Font = E.Font.Gotham, TextSize = 8, TextColor3 = rgb(140,144,152), TextXAlignment = E.TextXAlignment.Left, ZIndex = 312 })
	local lbRefresh = B(LB, { Size = ud(1,-24,0,20), Position = ud(0,12,0,298), Text = "Обновить", Font = E.Font.GothamBold, TextSize = 9, BackgroundColor3 = rgb(24,25,29), TextColor3 = rgb(220,224,232), AutoButtonColor = false, ZIndex = 312 }, 6, rgb(70,74,82), 1)

	local function loadLB()
		lbNote.Text = "Загрузка..."
		task.spawn(function()
			local ok, body = httpJson(CONFIG.firebase .. "/users.json")
			if not ok or type(body) ~= "string" then lbNote.Text = "Не удалось загрузить." return end
			local ok2, data = pcall(function() return Http:JSONDecode(body) end)
			if not ok2 or type(data) ~= "table" then lbNote.Text = "Пока пусто." return end
			local list = {}
			for uid, rec in pairs(data) do
				if type(rec) == "table" then
					list[#list+1] = { id = tonumber(uid) or 0, name = tostring(rec.name or "?"), points = tonumber(rec.points) or 0 }
				end
			end
			table.sort(list, function(a, b) return a.points > b.points end)
			for i, r in ipairs(lbRows) do
				local rec = list[i]
				local s = r.row:FindFirstChildOfClass("UIStroke")
				if rec then
					r.nm.Text = rec.name .. (rec.id == LP.UserId and "  (ты)" or "")
					r.pts.Text = tostring(rec.points)
					r.av.Image = rec.id > 0 and ("rbxthumb://type=AvatarHeadShot&id=" .. rec.id .. "&w=48&h=48") or ""
					s.Color = rec.id == LP.UserId and rgb(120,255,160) or rgb(40,42,48)
					s.Transparency = rec.id == LP.UserId and 0 or 1
				else
					r.nm.Text, r.pts.Text, r.av.Image, s.Transparency = "—", "", "", 1
				end
			end
			lbNote.Text = #list == 0 and "Ещё никто не запускал." or ("Всего участников: " .. #list)
		end)
	end

	local function openLB()
		LBBg.Visible, LBBg.BackgroundTransparency = true, 1
		tw(LBBg, 0.2, { BackgroundTransparency = 0.6 })
		LB.Size = off(300, 316)
		tw(LB, 0.3, { Size = off(340, 330) }, E.EasingStyle.Back)
		for _, r in ipairs(lbRows) do r.nm.Text, r.pts.Text, r.av.Image = "—", "", "" end
		loadLB()
	end

	closeLB = function()
		if not LBBg.Visible then return end
		tw(LB, 0.16, { Size = off(320, 316) }, E.EasingStyle.Quad, E.EasingDirection.In)
		tw(LBBg, 0.18, { BackgroundTransparency = 1 })
		task.delay(0.2, function() LBBg.Visible = false end)
	end

	bind(lbBtn.MouseButton1Click, function() pressScale(lbBtn, 0.98); ripple(lbBtn, rgb(255,215,90)); openLB() end)
	bind(lbRefresh.MouseButton1Click, function() pressScale(lbRefresh, 0.96); loadLB() end)
	bind(lbClose.MouseButton1Click, function() pressScale(lbClose, 0.9); closeLB() end)
	bind(UIS.InputBegan, function(inp)
		if not LBBg.Visible then return end
		if inp.UserInputType ~= E.UserInputType.MouseButton1 and inp.UserInputType ~= E.UserInputType.Touch then return end
		if not insideRect(LB, Vector2.new(inp.Position.X, inp.Position.Y)) then closeLB() end
	end)
end
local okP, errP = pcall(buildProfile)
if not okP then warn("[CoolHub] профиль: " .. tostring(errP)) end

-- достижения
local function buildAchievements()
	listify(pages[4], 5)

	local head = FR(pages[4], { Size = ud(1,0,0,34), LayoutOrder = 1, BackgroundColor3 = rgb(20,21,24) }, 8, rgb(60,64,72), 1)
	local headText = L(head, { Size = ud(1,-12,1,0), Position = off(9,0), BackgroundTransparency = 1, Text = "ОТКРЫТО 0 / 0", Font = E.Font.GothamBlack, TextSize = 10, TextColor3 = rgb(228,230,236), TextXAlignment = E.TextXAlignment.Left })
	local headFill = FR(head, { Size = ud(0,0,0,3), Position = ud(0,9,1,-7), BackgroundColor3 = rgb(120,255,160), BorderSizePixel = 0 }, 2)

	local rows = {}
	for i, a in ipairs(achList) do
		local row = FR(pages[4], { Size = ud(1,0,0,42), LayoutOrder = i + 1, BackgroundColor3 = rgb(20,21,24) }, 8, rgb(52,54,60), 1)
		L(row, { Size = ud(1,-80,0,15), Position = off(9,5), BackgroundTransparency = 1, Text = a.name, Font = E.Font.GothamBold, TextSize = 10, TextColor3 = rgb(200,204,212), TextXAlignment = E.TextXAlignment.Left, TextTruncate = E.TextTruncate.AtEnd })
		L(row, { Size = ud(1,-80,0,13), Position = off(9,22), BackgroundTransparency = 1, Text = a.desc, Font = E.Font.Gotham, TextSize = 8, TextColor3 = rgb(140,144,152), TextXAlignment = E.TextXAlignment.Left, TextTruncate = E.TextTruncate.AtEnd })
		local status = L(row, { Size = ud(0,68,1,0), Position = ud(1,-74,0,0), BackgroundTransparency = 1, Text = "", Font = E.Font.GothamBlack, TextSize = 9, TextXAlignment = E.TextXAlignment.Right })
		rows[i] = { a = a, row = row, status = status }
	end

	refreshAch = function()
		local total, got = #achList, countUnlocked()
		headText.Text = "ОТКРЫТО " .. got .. " / " .. total
		tw(headFill, 0.4, { Size = ud(math.clamp(got / math.max(total, 1), 0, 1), -18, 0, 3) })
		for _, r in ipairs(rows) do
			local done = Stats.unlocked[r.a.key]
			r.status.Text = done and "ОТКРЫТО" or (math.min(getAchCur(r.a), r.a.goal) .. " / " .. r.a.goal)
			r.status.TextColor3 = done and rgb(120,255,160) or rgb(150,154,162)
			r.row.BackgroundColor3 = done and rgb(22,30,24) or rgb(20,21,24)
			local s = r.row:FindFirstChildOfClass("UIStroke")
			s.Color = done and rgb(60,130,85) or rgb(52,54,60)
			s.Transparency = done and 0.4 or 1
		end
	end
	refreshAch()
end
local okA, errA = pcall(buildAchievements)
if not okA then warn("[CoolHub] достижения: " .. tostring(errA)) end

-- настройки
local function buildSettings()
	listify(pages[5], 6)
	local n = 0

	local function row(label, text, cb)
		n += 1
		local r = FR(pages[5], { Size = ud(1,0,0,34), LayoutOrder = n, BackgroundColor3 = rgb(20,21,24) }, 8, rgb(60,64,72), 1)
		L(r, { Size = ud(1,-92,1,0), Position = off(9,0), BackgroundTransparency = 1, Text = label, Font = E.Font.GothamBold, TextSize = 10, TextColor3 = W1, TextXAlignment = E.TextXAlignment.Left, TextTruncate = E.TextTruncate.AtEnd })
		local b = B(r, { Size = off(76,22), Position = ud(1,-84,0.5,-11), Text = text, Font = E.Font.GothamBold, TextSize = 9, BackgroundColor3 = rgb(30,34,40), TextColor3 = rgb(200,204,212), AutoButtonColor = false }, 5, rgb(70,76,86), 1)
		bind(b.MouseButton1Click, function() pressScale(b, 0.92); ripple(b); cb() end)
		return b
	end

	n += 1
	local themeHead = FR(pages[5], { Size = ud(1,0,0,22), LayoutOrder = n, BackgroundTransparency = 1 })
	L(themeHead, { Size = ud(1,0,1,0), BackgroundTransparency = 1, Text = "Тема оформления", Font = E.Font.GothamBold, TextSize = 10, TextColor3 = W1, TextXAlignment = E.TextXAlignment.Left })

	n += 1
	local themeBar = FR(pages[5], { Size = ud(1,0,0,30), LayoutOrder = n, BackgroundTransparency = 1 })
	local tLay = new("UIListLayout", themeBar)
	tLay.FillDirection, tLay.Padding = E.FillDirection.Horizontal, UDim.new(0,5)

	local themeBtns = {}
	paintThemes = function()
		for _, e in ipairs(themeBtns) do
			local on = Stats.theme == e.key
			e.btn.BackgroundColor3 = on and rgb(240,240,240) or rgb(24,25,29)
			e.btn.TextColor3 = on and rgb(12,12,12) or rgb(200,204,212)
			local st = e.btn:FindFirstChildOfClass("UIStroke")
			if st then st.Color = on and W1 or rgb(60,64,72) end
		end
	end

	for _, e in ipairs({ { "auto", "Авто" }, { "standard", "Стандарт" }, { "winter", "Зима" }, { "halloween", "Хэллоуин" }, { "valentine", "Валентин" } }) do
		local b = B(themeBar, { Size = ud(0,88,1,0), Text = e[2], Font = E.Font.GothamBold, TextSize = 9, BackgroundColor3 = rgb(24,25,29), TextColor3 = rgb(200,204,212), AutoButtonColor = false, TextTruncate = E.TextTruncate.AtEnd }, 6, rgb(60,64,72), 1)
		bind(b.MouseButton1Click, function()
			pressScale(b, 0.94)
			Stats.theme, Stats.themesUsed = e[1], Stats.themesUsed + 1
			saveStats()
			applyTheme()
			paintThemes()
			toast("Тема: " .. e[2], "ОФОРМЛЕНИЕ")
			checkAchievements()
		end)
		themeBtns[#themeBtns+1] = { key = e[1], btn = b }
	end
	paintThemes()

	local toggleBtn
	toggleBtn = row("Сворачивать после запуска", CONFIG.collapseOnLaunch and "Вкл" or "Выкл", function()
		CONFIG.collapseOnLaunch = not CONFIG.collapseOnLaunch
		toggleBtn.Text = CONFIG.collapseOnLaunch and "Вкл" or "Выкл"
		toast(CONFIG.collapseOnLaunch and "Автосворачивание вкл" or "Автосворачивание выкл", "НАСТРОЙКА")
	end)

	row("Синхронизация", "Отправить", function()
		toast(syncFirebase() and "Профиль отправлен" or "Не удалось отправить", "СИНХРО")
	end)

	row("Сбросить прогресс", "Сброс", function()
		openModal("Сброс прогресса", "Достижения, рамки и статистика будут обнулены. Это не отменить.", nil, nil, function()
			Stats = defaults()
			Stats.unlocked = {}
			saveStats()
			applyTheme()
			if paintThemes then paintThemes() end
			if refreshAch then refreshAch() end
			if refreshFrames then refreshFrames() end
			if refreshProfile then refreshProfile() end
			toast("Прогресс сброшен", "СБРОС")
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

-- firebase
function syncFirebase()
	if not LP.UserId or LP.UserId == 0 then return false end
	return httpJson(CONFIG.firebase .. "/users/" .. LP.UserId .. ".json", "PUT", {
		userId = LP.UserId, name = LP.DisplayName,
		points = countUnlocked() * 10 + Stats.runsTotal + math.floor(Stats.minutesTotal / 5),
		rank = getRankInfo(), frame = Stats.equipped, ach = countUnlocked(), seen = os.time(),
	})
end

-- цикл
local acc, minuteAcc, airTime = 0, 0, 0

bind(LP.CharacterAdded, function(ch)
	airTime = 0
	local tag = new("BillboardGui")
	tag.Name, tag.Size, tag.StudsOffset, tag.AlwaysOnTop = "CoolHub_UserTag", ud(0,120,0,20), Vector3.new(0,2.6,0), true
	local t = new("TextLabel", tag)
	t.Size, t.BackgroundTransparency, t.Text, t.Font = ud(1,0,1,0), 1, "CoolHub", E.Font.GothamBlack
	t.TextSize, t.TextColor3 = 11, rgb(235,235,235)
	tag.Parent = ch:WaitForChild("Head")
end)

bind(RS.Heartbeat, function(dt)
	local ch = LP.Character
	local hum = ch and ch:FindFirstChildOfClass("Humanoid")
	if hum then
		if hum.FloorMaterial == E.Material.Air then
			airTime += dt
		elseif airTime > 0 then
			if airTime > Stats.maxAirStreak then
				Stats.maxAirStreak = airTime
				checkAchievements()
			end
			airTime = 0
		end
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

Stats.sessions += 1
saveStats()
setTab(1)
applyTheme()
checkAchievements()
toast("CoolHub загружен", "ЗАГРУЗКА")
bind(SG.Destroying, saveStats)
