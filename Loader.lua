--[[ CoolHub Loader (hardened) ]]
local CONFIG = {
	repo = "ilianazarov2011-ui/CoolHub",
	branch = "main",
	firebase = "https://very-cool-946a4-default-rtdb.firebaseio.com",
	toggleKey = Enum.KeyCode.RightShift,
	collapseOnLaunch = true,
	syncInterval = 60,
}
CONFIG.syncInterval = math.max(15, tonumber(CONFIG.syncInterval) or 60)

-- настройки слоя загрузки
local ONLY_RAW = true   -- true = только GitHub; false = включить jsDelivr-резервы
local RETRIES = 2
local VERBOSE = true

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
local genv = (type(getgenv) == "function" and getgenv()) or _G

--==================== Источники ====================
-- Порядок источников фиксированный: раньше здесь был shuffle, из-за него
-- каждый файл тянулся со случайного зеркала и результат плавал.
local SOURCES = {
	"https://raw.githubusercontent.com/%s/%s/%s",
	"https://cdn.jsdelivr.net/gh/%s@%s/%s",
	"https://gcore.jsdelivr.net/gh/%s@%s/%s",
}

local CACHE_DIR = "CoolHub/cache"
if makefolder then pcall(makefolder, CACHE_DIR) end

local function log(...)
	if VERBOSE then warn("[CoolHub] " .. table.concat({ ... }, " ")) end
end

local BAD_MARKERS = {
	"<!doctype", "<html", "<head", "<body", "<title",
	"404: not found", "403: forbidden", "429: too many requests",
	"couldn't find the requested file", "rate limit", "too many requests",
	"\"message\":", "\"error\":",
}

local function looksLikeCode(s)
	if type(s) ~= "string" or #s < 40 then return false end
	local head = string.lower(string.sub(s, 1, 400))
	for i = 1, #BAD_MARKERS do
		if string.find(head, BAD_MARKERS[i], 1, true) then return false end
	end
	local first = string.sub(head, 1, 1)
	if first == "{" or first == "[" or head == "null" then return false end
	local lua = string.find(s, "function", 1, true)
		or string.find(s, "local ", 1, true)
		or string.find(s, "return", 1, true)
		or string.find(s, "--", 1, true)
	if not lua then return false end
	return true
end

local function cachePath(name) return CACHE_DIR .. "/" .. name end

local function writeCache(name, body)
	if not writefile then return end
	pcall(writefile, cachePath(name), body)
end

local function readCache(name)
	if not (isfile and readfile) then return nil end
	local ok, body = pcall(readfile, cachePath(name))
	if ok and looksLikeCode(body) then return body end
	return nil
end

local function requestOnce(url)
	local opts = {
		Url = url,
		Method = "GET",
		Headers = { ["Cache-Control"] = "no-cache", ["User-Agent"] = "CoolHub-Loader" },
	}
	if REQ then
		local ok, res = pcall(REQ, opts)
		if ok and res then
			local body = res.Body or res.body
			local code = tonumber(res.StatusCode or res.Status or 200) or 200
			if type(body) == "string" and code < 400 then return body end
			log(url, "-> HTTP", tostring(code))
		end
	end
	local ok2, body2 = pcall(function() return game:HttpGet(url, true) end)
	if ok2 and type(body2) == "string" then return body2 end
	return nil
end

local function httpGet(url)
	for attempt = 1, RETRIES do
		local body = requestOnce(url)
		if looksLikeCode(body) then return body end
		if attempt < RETRIES then task.wait(0.3 * attempt) end
	end
	return nil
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

local fileCache = {}

local function getRepoFile(name, fresh)
	if not fresh then
		local hit = fileCache[name]
		if hit then return hit end
	end

	local limit = ONLY_RAW and 1 or #SOURCES
	local lastErr = "файл не найден: " .. name
	local tried = {}

	for _, variant in ipairs(nameVariants(name)) do
		for si = 1, limit do
			local url = string.format(SOURCES[si], CONFIG.repo, CONFIG.branch, variant)
			if si == 1 then url = url .. "?t=" .. tostring(os.time()) end
			if not tried[url] then
				tried[url] = true
				log("GET", url)
				local body = httpGet(url)
				if body then
					fileCache[name] = body
					writeCache(name, body)
					return body
				end
				lastErr = "не удалось получить " .. variant .. " из " .. SOURCES[si]
			end
		end
	end

	local disk = readCache(name)
	if disk then
		warn("[CoolHub] сеть недоступна, " .. name .. " взят из локального кэша")
		fileCache[name] = disk
		return disk
	end

	error(lastErr, 0)
end

local compile = loadstring or load

local function httpJson(url, method, payload)
	local body = payload and HttpService:JSONEncode(payload) or nil
	if REQ then
		local ok, res = pcall(function()
			return REQ({ Url = url, Method = method or "GET", Body = body, Headers = { ["Content-Type"] = "application/json" } })
		end)
		if ok and res and type(res.Body) == "string" then return true, res.Body end
	end
	if method == "GET" or not method then
		local ok, res = pcall(function() return game:HttpGet(url) end)
		if ok and type(res) == "string" then return true, res end
		return false
	end
	local ok2, res2 = pcall(function()
		return HttpService:RequestAsync({ Url = url, Method = method, Headers = { ["Content-Type"] = "application/json" }, Body = body })
	end)
	if ok2 and res2 and res2.Success and type(res2.Body) == "string" then return true, res2.Body end
	return false
end

local containers = {}
if type(gethui) == "function" then
	local ok, h = pcall(gethui)
	if ok and h then table.insert(containers, h) end
end
table.insert(containers, CoreGui)
if LP:FindFirstChild("PlayerGui") then table.insert(containers, LP.PlayerGui) end
for _, c in ipairs(containers) do
	for _, g in ipairs(c:GetChildren()) do
		if g:IsA("ScreenGui") and g.Name == "CoolHub_Loader" then pcall(function() g:Destroy() end) end
	end
end
local guiParent = containers[1]
if not pcall(function() return guiParent.Name end) then guiParent = LP:WaitForChild("PlayerGui") end

local conns = {}
local function bind(sig, fn)
	local c = sig:Connect(fn)
	table.insert(conns, c)
	return c
end

--==================== Клик ====================
local PRESS_SLOP = 12

local pressState = nil

local function rectHit(g, pos)
	local a, s = g.AbsolutePosition, g.AbsoluteSize
	return pos.X >= a.X - 2 and pos.Y >= a.Y - 2 and pos.X <= a.X + s.X + 2 and pos.Y <= a.Y + s.Y + 2
end

local function click(b, fn)
	b.Active = true
	b.Selectable = true
	local busy = false
	local function run()
		if busy then return end
		busy = true
		task.spawn(function() pcall(fn) end)
		task.delay(0.2, function() busy = false end)
	end

	b.InputBegan:Connect(function(i)
		if i.UserInputType ~= Enum.UserInputType.MouseButton1 and i.UserInputType ~= Enum.UserInputType.Touch then return end
		if pressState then return end
		pressState = {
			btn = b,
			fn = run,
			inp = i,
			pos = Vector2.new(i.Position.X, i.Position.Y),
			moved = false,
		}
		local self = pressState
		task.delay(3, function()
			if pressState == self then pressState = nil end
		end)
	end)
end

bind(UserInputService.InputChanged, function(i)
	if not pressState or i ~= pressState.inp then return end
	if i.UserInputType ~= Enum.UserInputType.MouseMovement and i.UserInputType ~= Enum.UserInputType.Touch then return end
	local d = Vector2.new(i.Position.X, i.Position.Y) - pressState.pos
	if d.Magnitude > PRESS_SLOP then pressState.moved = true end
end)

bind(UserInputService.InputEnded, function(i)
	if not pressState or i ~= pressState.inp then return end
	local st = pressState
	pressState = nil
	if st.moved then return end
	if not st.btn.Parent or not st.btn.Visible then return end
	if not rectHit(st.btn, Vector2.new(i.Position.X, i.Position.Y)) then return end
	st.fn()
end)

local SG = Instance.new("ScreenGui")
SG.Name = "CoolHub_Loader"
SG.ResetOnSpawn = false
SG.IgnoreGuiInset = true
SG.DisplayOrder = 1000000
SG.Enabled = true
SG.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
local okParent = pcall(function() SG.Parent = guiParent end)
if not okParent then SG.Parent = LP:WaitForChild("PlayerGui") end
bind(SG.Destroying, function() for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end; pressState = nil end)

local paintStroke, paintGrad, paintFill, paintGlow = {}, {}, {}, {}
local cardParts = {}

local function mk(cls, props, parent, rad, strokeCol, strokeThick, kind)
	local o = Instance.new(cls)
	for k, v in pairs(props or {}) do pcall(function() o[k] = v end) end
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

local function tw(o, t, props, style, dir)
	local a = TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out), props)
	a:Play()
	return a
end

local function safeTw(o, t, props, style, dir)
	local ok, res = pcall(tw, o, t, props, style, dir)
	if ok then return res end
end

local function neon(parent, size, pos, rad, color, z)
	local g = mk("Frame", {
		Size = size + UDim2.new(0, 8, 0, 8),
		Position = pos - UDim2.fromOffset(4, 4),
		BackgroundColor3 = color,
		BackgroundTransparency = 0.84,
		BorderSizePixel = 0,
		ZIndex = z - 1,
	}, parent, rad + 4)
	table.insert(paintGlow, g)
	local b = mk("TextButton", { Size = size, Position = pos, BackgroundColor3 = Color3.fromRGB(18,19,22), AutoButtonColor = false, Text = "", ZIndex = z }, parent, rad, color, 1.4, "stroke")
	return b, g
end

--==================== Анимации ====================
local pressBase = setmetatable({}, { __mode = "k" })
local pressBusy = setmetatable({}, { __mode = "k" })
local strokeBase = setmetatable({}, { __mode = "k" })

local function pressScale(o, amount)
	amount = amount or 0.965
	local base = pressBase[o]
	if not base then base = o.Size; pressBase[o] = base end
	if pressBusy[o] then return end
	pressBusy[o] = true
	tw(o, 0.07, { Size = UDim2.new(base.X.Scale * amount, base.X.Offset * amount, base.Y.Scale * amount, base.Y.Offset * amount) }, Enum.EasingStyle.Quad)
	task.delay(0.09, function()
		tw(o, 0.22, { Size = base }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		task.delay(0.24, function() pressBusy[o] = nil end)
	end)
end

local function ripple(btn, col)
	local corner = btn:FindFirstChildOfClass("UICorner")
	local rad = corner and math.clamp(corner.CornerRadius.Offset, 6, 20) or 8
	local r = mk("Frame", { Size = UDim2.new(0, 8, 0, 8), Position = UDim2.new(0.5, -4, 0.5, -4), BackgroundColor3 = col or Color3.fromRGB(255,255,255), BackgroundTransparency = 0.72, BorderSizePixel = 0, ZIndex = btn.ZIndex + 1 }, btn, 99)
	tw(r, 0.42, { Size = UDim2.new(0, rad * 6, 0, rad * 6), Position = UDim2.new(0.5, -rad * 3, 0.5, -rad * 3), BackgroundTransparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	task.delay(0.45, function() if r.Parent then r:Destroy() end end)
end

local function flashStroke(o, col)
	local st = o:FindFirstChildOfClass("UIStroke")
	if not st then return end
	if not strokeBase[st] then strokeBase[st] = { c = st.Color, t = st.Thickness } end
	local base = strokeBase[st]
	st.Color = col or Color3.fromRGB(255,255,255)
	st.Thickness = base.t + 1.2
	tw(st, 0.4, { Color = base.c, Thickness = base.t }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
end

local function shake(o)
	local base = o.Position
	for i = 1, 4 do
		local d = (i % 2 == 0) and 7 or -7
		task.delay((i - 1) * 0.055, function() tw(o, 0.055, { Position = base + UDim2.fromOffset(d, 0) }, Enum.EasingStyle.Sine) end)
	end
	task.delay(0.24, function() tw(o, 0.14, { Position = base }, Enum.EasingStyle.Back, Enum.EasingDirection.Out) end)
end

local function insideRect(frame, pos)
	local a, s = frame.AbsolutePosition, frame.AbsoluteSize
	return pos.X >= a.X and pos.Y >= a.Y and pos.X <= a.X + s.X and pos.Y <= a.Y + s.Y
end

--==================== Статистика ====================
local Stats = { theme = "auto" }
local lastHead

--==================== Темы ====================
local Themes = {
	standard = {
		label = "Стандарт", header = "COOLHUB // CLASSIC",
		accent = Color3.fromRGB(228,230,236), accentText = Color3.fromRGB(14,15,17),
		border = Color3.fromRGB(74,76,82), glowT = 0.95,
		cardStroke = Color3.fromRGB(54,56,62), btnBg = Color3.fromRGB(28,29,33), btnText = Color3.fromRGB(226,228,234),
		cardA = Color3.fromRGB(30,31,35), cardB = Color3.fromRGB(15,16,18),
		panel = Color3.fromRGB(12,13,14), side = Color3.fromRGB(9,10,11),
	},
	winter = {
		label = "Зима", header = "COOLHUB // WINTER",
		accent = Color3.fromRGB(112,216,245), accentText = Color3.fromRGB(10,16,20),
		border = Color3.fromRGB(232,50,58), glowT = 0.84,
		cardStroke = Color3.fromRGB(70,140,170), btnBg = Color3.fromRGB(18,32,40), btnText = Color3.fromRGB(140,225,250),
		cardA = Color3.fromRGB(26,42,52), cardB = Color3.fromRGB(13,19,24),
		panel = Color3.fromRGB(12,16,20), side = Color3.fromRGB(9,12,15),
	},
	halloween = {
		label = "Хэллоуин", header = "COOLHUB // HALLOWEEN",
		accent = Color3.fromRGB(255,152,52), accentText = Color3.fromRGB(20,12,6),
		border = Color3.fromRGB(160,70,235), glowT = 0.84,
		cardStroke = Color3.fromRGB(150,95,40), btnBg = Color3.fromRGB(38,24,12), btnText = Color3.fromRGB(255,180,100),
		cardA = Color3.fromRGB(44,29,15), cardB = Color3.fromRGB(18,13,10),
		panel = Color3.fromRGB(18,12,9), side = Color3.fromRGB(13,9,7),
	},
	valentine = {
		label = "Валентин", header = "COOLHUB // VALENTINE",
		accent = Color3.fromRGB(255,118,164), accentText = Color3.fromRGB(24,8,14),
		border = Color3.fromRGB(190,30,85), glowT = 0.84,
		cardStroke = Color3.fromRGB(160,70,105), btnBg = Color3.fromRGB(40,18,28), btnText = Color3.fromRGB(255,150,190),
		cardA = Color3.fromRGB(46,22,33), cardB = Color3.fromRGB(19,11,15),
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

--==================== Данные ====================
local SAVE = "CoolHub/stats.json"
if makefolder then pcall(makefolder, "CoolHub") end
local function defaults()
	return {
		minutesTotal = 0, runsTotal = 0, runsSfoth = 0, runsAftermath = 0, runsResidence = 0, runsStudlands = 0, runsWega = 0,
		genRepairs = 0, repairs = 0, maxHubPeers = 0, utilClicks = 0, sessions = 0,
		maxAirStreak = 0, teleports = 0, resets = 0, framesUsed = 0, copied = 0,
		themesUsed = 0, dualScript = false, usedGojo = false, usedBigJoin = false,
		unlocked = {}, equipped = "default", theme = "auto",
		collapseOnLaunch = true,
	}
end

local saveQueued = false
local function saveStats(now)
	if not writefile then return end
	if now then
		saveQueued = false
		pcall(function() writefile(SAVE, HttpService:JSONEncode(Stats)) end)
		return
	end
	if saveQueued then return end
	saveQueued = true
	task.delay(2, function()
		saveQueued = false
		pcall(function() writefile(SAVE, HttpService:JSONEncode(Stats)) end)
	end)
end

local loaded = defaults()
if isfile and isfile(SAVE) then
	local ok, raw = pcall(function() return readfile(SAVE) end)
	if ok and type(raw) == "string" then
		local ok2, data = pcall(function() return HttpService:JSONDecode(raw) end)
		if ok2 and type(data) == "table" then
			for k, def in pairs(loaded) do
				local v = data[k]
				if v ~= nil and type(v) == type(def) then loaded[k] = v end
			end
		end
	end
end
if type(loaded.unlocked) ~= "table" then loaded.unlocked = {} end
for k, v in pairs(loaded) do Stats[k] = v end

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
A("t72h", "🌒 Трое суток", "Провести в хабе 72 часа", "minutesTotal", 4320)
A("t100h", "🏛️ Легенда хаба", "Провести в хабе 100 часов", "minutesTotal", 6000)
A("r1", "🚀 Первый запуск", "Запустить любой скрипт", "runsTotal", 1)
A("r3", "🎯 Три запуска", "Запустить скрипты 3 раза", "runsTotal", 3)
A("r5", "🎮 Пять запусков", "Запустить скрипты 5 раз", "runsTotal", 5)
A("r10", "🕹️ Десять запусков", "Запустить скрипты 10 раз", "runsTotal", 10)
A("r25", "📀 Двадцать пять", "Запустить скрипты 25 раз", "runsTotal", 25)
A("r50", "💿 Пятьдесят", "Запустить скрипты 50 раз", "runsTotal", 50)
A("r100", "🗄️ Сто запусков", "Запустить скрипты 100 раз", "runsTotal", 100)
A("r250", "🏆 Двести пятьдесят", "Запустить скрипты 250 раз", "runsTotal", 250)
A("r500", "🧿 Пятьсот", "Запустить скрипты 500 раз", "runsTotal", 500)
A("s1", "⚔️ Первый меч", "Запустить Dark SFOTH", "runsSfoth", 1)
A("s3", "🗡️ Три клинка", "Запустить Dark SFOTH 3 раза", "runsSfoth", 3)
A("s5", "🛡️ Пять клинков", "Запустить Dark SFOTH 5 раз", "runsSfoth", 5)
A("s10", "🌪️ Вихрь стали", "Запустить Dark SFOTH 10 раз", "runsSfoth", 10)
A("s25", "🏵️ Мастер клинка", "Запустить Dark SFOTH 25 раз", "runsSfoth", 25)
A("s50", "🏵️ Полсотни клинков", "Запустить Dark SFOTH 50 раз", "runsSfoth", 50)
A("af1", "☣️ Вход в зону", "Запустить AFTERMATH", "runsAftermath", 1)
A("af10", "🛡️ Выживший", "Запустить AFTERMATH 10 раз", "runsAftermath", 10)
A("af25", "☢️ Сталкер пустоши", "Запустить AFTERMATH 25 раз", "runsAftermath", 25)
A("af50", "🎖️ Ветеран зоны", "Запустить AFTERMATH 50 раз", "runsAftermath", 50)
A("af100", "☠️ Хозяин зоны", "Запустить AFTERMATH 100 раз", "runsAftermath", 100)
A("res1", "🏚️ Первый рейд", "Запустить Residence Massacre", "runsResidence", 1)
A("res3", "🔦 Три рейда", "Запустить Residence 3 раза", "runsResidence", 3)
A("res5", "🩸 Пять рейдов", "Запустить Residence 5 раз", "runsResidence", 5)
A("res10", "🧱 Десять рейдов", "Запустить Residence 10 раз", "runsResidence", 10)
A("res25", "🏚️ Хозяин особняка", "Запустить Residence 25 раз", "runsResidence", 25)
A("res50", "🕯️ Полсотни рейдов", "Запустить Residence 50 раз", "runsResidence", 50)
A("st1", "🏝️ Первый шаг", "Запустить Studlands", "runsStudlands", 1)
A("st10", "🧭 Путешественник", "Запустить Studlands 10 раз", "runsStudlands", 10)
A("st25", "🗺️ Исследователь", "Запустить Studlands 25 раз", "runsStudlands", 25)
A("gen1", "💡 Искра", "Починить генератор", "genRepairs", 1)
A("gen5", "🔌 Проводник", "Починить 5 генераторов", "genRepairs", 5)
A("gen10", "⚡ Электрик", "Починить 10 генераторов", "genRepairs", 10)
A("gen25", "🔧 Мастер-электрик", "Починить 25 генераторов", "genRepairs", 25)
A("gen50", "🛠️ Инженер", "Починить 50 генераторов", "genRepairs", 50)
A("gen100", "🏭 Главный энергетик", "Починить 100 генераторов", "genRepairs", 100)
A("gen250", "🌐 Повелитель тока", "Починить 250 генераторов", "genRepairs", 250)
A("gen500", "🔋 Живое электричество", "Починить 500 генераторов", "genRepairs", 500)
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

--==================== Рамки ====================
local frames = {}
local function F(id, name, c1, c2, thick, achKey)
	table.insert(frames, { id = id, name = name, c1 = c1, c2 = c2, thick = thick, achKey = achKey })
end

F("default", "Стандарт", Color3.fromRGB(240,240,240), Color3.fromRGB(130,130,130), 2)
F("rookie", "Росток", Color3.fromRGB(95,235,140), Color3.fromRGB(35,145,80), 2.4, "t15m")
F("regular", "Постоялец", Color3.fromRGB(80,210,255), Color3.fromRGB(30,115,220), 2.6, "t1h")
F("veteran", "Ветеран", Color3.fromRGB(255,155,45), Color3.fromRGB(215,50,35), 2.8, "t12h")
F("master", "Мастер", Color3.fromRGB(195,90,255), Color3.fromRGB(95,45,210), 3.0, "t48h")
F("legend", "Легенда", Color3.fromRGB(255,215,90), Color3.fromRGB(200,110,20), 3.1, "t100h")
F("champion", "Чемпион", Color3.fromRGB(120,255,200), Color3.fromRGB(20,160,120), 3.2, "r50")
F("mythic", "Мифик", Color3.fromRGB(255,90,140), Color3.fromRGB(120,20,90), 3.2, "r100")
F("love", "Валентин", Color3.fromRGB(255,140,190), Color3.fromRGB(210,40,110), 3.0, "ach50")
F("void", "Пустота", Color3.fromRGB(80,80,110), Color3.fromRGB(10,10,20), 3.4, "af25")
F("prism", "Призма", Color3.fromRGB(255,120,255), Color3.fromRGB(90,200,255), 3.4, "res10")
F("infinity", "Бесконечность", Color3.fromRGB(120,255,255), Color3.fromRGB(60,90,255), 3.5, "gen50")
F("jackpot", "Джекпот", Color3.fromRGB(255,225,80), Color3.fromRGB(255,140,20), 3.5, "ludoman")
F("crown", "Корона", Color3.fromRGB(255,240,120), Color3.fromRGB(200,140,20), 3.6, "ach70")
F("top3", "Топ-3 лидерборда", Color3.fromRGB(255,195,90), Color3.fromRGB(195,115,45), 3.0, "peer1")
F("top1", "Король лидерборда", Color3.fromRGB(255,235,85), Color3.fromRGB(255,155,20), 3.4, "peer5")
F("chair", "Абсолютный стул", Color3.fromRGB(255,230,75), Color3.fromRGB(255,120,25), 3.4, "r250")
F("plat", "Абсолютная платина", Color3.fromRGB(220,250,255), Color3.fromRGB(255,210,115), 3.5, "ach85")
F("dev", "Разработчик", Color3.fromRGB(120,255,150), Color3.fromRGB(20,120,60), 3.0, nil)

local function frameById(id)
	for _, f in ipairs(frames) do if f.id == id then return f end end
	return frames[1]
end

do
	local found = false
	for _, f in ipairs(frames) do
		if f.id == Stats.equipped then found = true break end
	end
	if not found then Stats.equipped = "default" end
	if Stats.theme ~= "auto" and not Themes[Stats.theme] then Stats.theme = "auto" end
end

local function isFrameOpen(f)
	return not f.achKey or Stats.unlocked[f.achKey] == true
end

local function achName(key)
	for _, a in ipairs(achList) do if a.key == key then return a.name end end
	return key
end

local unlockedCount = 0
local function recalcUnlocked()
	local n = 0
	for _, a in ipairs(achList) do if Stats.unlocked[a.key] then n += 1 end end
	unlockedCount = n
	return n
end
recalcUnlocked()

local function countUnlocked()
	return unlockedCount
end

local function getRankInfo()
	local n = unlockedCount
	if n >= 85 then return "ПЛАТИНА", Color3.fromRGB(220,250,255) end
	if n >= 70 then return "ЛЕГЕНДА", Color3.fromRGB(255,215,90) end
	if n >= 50 then return "МАСТЕР", Color3.fromRGB(195,90,255) end
	if n >= 30 then return "ВЕТЕРАН", Color3.fromRGB(255,155,45) end
	if n >= 15 then return "БОЕЦ", Color3.fromRGB(80,210,255) end
	if n >= 5 then return "НОВИЧОК", Color3.fromRGB(95,235,140) end
	return "ГОСТЬ", Color3.fromRGB(160,160,160)
end

local function getAchCur(a)
	if a.stat == "achCount" then return unlockedCount end
	if a.stat == "dualScript" then return Stats.dualScript and 1 or 0 end
	if a.stat == "usedGojo" then return Stats.usedGojo and 1 or 0 end
	if a.stat == "usedBigJoin" then return Stats.usedBigJoin and 1 or 0 end
	return tonumber(Stats[a.stat]) or 0
end

--==================== Тосты ====================
local Toast = mk("Frame", { Size = UDim2.new(0, 360, 0, 58), Position = UDim2.new(0.5, 0, 1, 84), AnchorPoint = Vector2.new(0.5, 1), BackgroundColor3 = Color3.fromRGB(12,12,13), Visible = false, ZIndex = 400 }, SG, 10, Color3.fromRGB(255,215,70), 1.6)
mk("Frame", { Size = UDim2.new(0, 3, 1, -12), Position = UDim2.new(0, 8, 0, 6), BackgroundColor3 = Color3.fromRGB(255,215,70), BorderSizePixel = 0, ZIndex = 401 }, Toast, 2)
local toastHead = mk("TextLabel", { Size = UDim2.new(1, -26, 0, 14), Position = UDim2.new(0, 18, 0, 8), BackgroundTransparency = 1, Text = "ДОСТИЖЕНИЕ", TextColor3 = Color3.fromRGB(150,150,150), Font = Enum.Font.GothamBold, TextSize = 9, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 401 }, Toast)
local toastBody = mk("TextLabel", { Size = UDim2.new(1, -26, 0, 30), Position = UDim2.new(0, 18, 0, 22), BackgroundTransparency = 1, TextColor3 = Color3.fromRGB(255,215,70), Font = Enum.Font.GothamBlack, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 401 }, Toast)

local toastQueue, toastBusy = {}, false
local function toast(title, kind)
	if not SG.Parent then return end
	if #toastQueue >= 6 then table.remove(toastQueue, 1) end
	table.insert(toastQueue, { t = title, k = kind or "ДОСТИЖЕНИЕ" })
	if toastBusy then return end
	toastBusy = true
	task.spawn(function()
		while #toastQueue > 0 do
			if not SG.Parent then break end
			local item = table.remove(toastQueue, 1)
			toastHead.Text = item.k
			toastBody.Text = item.t
			Toast.Visible = true
			safeTw(Toast, 0.3, { Position = UDim2.new(0.5, 0, 1, -14) }, Enum.EasingStyle.Back)
			task.wait(2.8)
			if not SG.Parent then break end
			safeTw(Toast, 0.25, { Position = UDim2.new(0.5, 0, 1, 84) })
			task.wait(0.3)
			Toast.Visible = false
		end
		toastBusy = false
	end)
end

local refreshAch, refreshFrames, refreshProfile, placeIcon, syncFirebase, closeLB

local function checkAchievements()
	if not SG.Parent then return end
	local changed = false
	for _, a in ipairs(achList) do
		if not Stats.unlocked[a.key] and getAchCur(a) >= a.goal then
			Stats.unlocked[a.key] = true
			unlockedCount += 1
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

local achQueued = false
local function queueCheck()
	if achQueued then return end
	achQueued = true
	task.delay(0.25, function()
		achQueued = false
		if SG.Parent then pcall(checkAchievements) end
	end)
end

_G.CoolHub_AddStat = function(k, v)
	if not SG.Parent then return end
	if type(Stats[k]) == "number" then Stats[k] += (v or 1) elseif type(Stats[k]) == "boolean" then Stats[k] = true end
	queueCheck()
end
genv.CoolHub_AddStat = _G.CoolHub_AddStat
_G.CoolHub_SetMax = function(k, v)
	if not SG.Parent then return end
	if type(Stats[k]) == "number" and (v or 0) > Stats[k] then Stats[k] = v; queueCheck() end
end
genv.CoolHub_SetMax = _G.CoolHub_SetMax

--==================== Окно ====================
local W, H, TOP, SIDE = 640, 360, 44, 136
local GAP = 10
local COL_GAP = 10
local COLS = 2
local CONTENT_W = W - SIDE - GAP * 2
local CW = math.max(120, math.floor((CONTENT_W - COL_GAP * (COLS - 1)) / COLS))
local CH = 118

local Mini = mk("TextButton", { Size = UDim2.new(0, 46, 0, 46), Position = UDim2.new(0, 12, 0.5, -23), Text = "CH", Font = Enum.Font.GothamBlack, TextSize = 15, BackgroundColor3 = Color3.fromRGB(10,10,11), TextColor3 = Color3.new(1,1,1), Visible = false, ZIndex = 200, AutoButtonColor = false }, SG, 10, Color3.fromRGB(232,50,58), 1.6)
local miniStroke = Mini:FindFirstChildOfClass("UIStroke")

local Main = mk("Frame", { Size = UDim2.fromOffset(W, H), BackgroundColor3 = Color3.fromRGB(13,14,16), ZIndex = 100, ClipsDescendants = true }, SG, 14)
local mScale = Instance.new("UIScale", Main)

local Border = mk("Frame", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, ZIndex = 102 }, Main, 14, Color3.fromRGB(232,50,58), 1.6)
local bStroke = Border:FindFirstChildOfClass("UIStroke")
bStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
bStroke.LineJoinMode = Enum.LineJoinMode.Round
local bGlow = mk("Frame", { Size = UDim2.new(1, 12, 1, 12), Position = UDim2.new(0, -6, 0, -6), BackgroundColor3 = Color3.fromRGB(232,50,58), BackgroundTransparency = 0.9, BorderSizePixel = 0, ZIndex = 99 }, Main, 19)

local function viewport()
	return workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(800, 450)
end

local function clampWindow()
	local vp, sc = viewport(), mScale.Scale
	local x = math.clamp(Main.AbsolutePosition.X, 6, math.max(6, vp.X - W * sc - 6))
	local y = math.clamp(Main.AbsolutePosition.Y, 40, math.max(40, vp.Y - H * sc - 74))
	Main.Position = UDim2.fromOffset(x, y)
end

local function computeScale()
	local vp = viewport()
	mScale.Scale = math.clamp(math.min((vp.Y - 84) / H, (vp.X - 16) / W, 1), 0.5, 1)
end

local function placeWindow()
	local vp, sc = viewport(), mScale.Scale
	Main.Position = UDim2.fromOffset(math.max(8, (vp.X - W * sc) / 2), math.max(40, (vp.Y - 74 - H * sc) / 2))
end

computeScale()
placeWindow()
bind(workspace:GetPropertyChangedSignal("CurrentCamera"), function() pcall(computeScale); pcall(placeWindow) end)
if workspace.CurrentCamera then
	bind(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"), function() pcall(computeScale); pcall(clampWindow) end)
end

--==================== Уголки ====================
local function bracket(x, y, ax, ay)
	local f = mk("Frame", { Size = UDim2.new(0, 16, 0, 2), Position = UDim2.new(x, 0, y, 0), AnchorPoint = Vector2.new(ax, ay), BackgroundColor3 = Color3.fromRGB(232,50,58), BorderSizePixel = 0, ZIndex = 103 }, Main, 1)
	table.insert(paintFill, f)
	local v = mk("Frame", { Size = UDim2.new(0, 2, 0, 16), Position = UDim2.new(x, 0, y, 0), AnchorPoint = Vector2.new(ax, ay), BackgroundColor3 = Color3.fromRGB(232,50,58), BorderSizePixel = 0, ZIndex = 103 }, Main, 1)
	table.insert(paintFill, v)
end

bracket(0, 0, 0, 0)
bracket(1, 0, 1, 0)
bracket(0, 1, 0, 1)
bracket(1, 1, 1, 1)

--==================== Зима ====================
local SnowLayer = mk("Frame", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, ZIndex = 103, ClipsDescendants = true }, Main, 14)

for i = 1, 18 do
	local flake = mk("Frame", { Size = UDim2.new(0, math.random(2, 4), 0, math.random(2, 4)), BackgroundColor3 = Color3.fromRGB(225,245,255), BackgroundTransparency = 0.4, BorderSizePixel = 0, ZIndex = 103 }, SnowLayer, 3)
	task.spawn(function()
		while SG.Parent do
			if SnowLayer.Visible then
				local x = math.random(6, W - 6)
				local dur = math.random(50, 110) / 10
				flake.Position = UDim2.fromOffset(x, -8)
				flake.BackgroundTransparency = 0.35
				safeTw(flake, dur, {
					Position = UDim2.fromOffset(x + math.random(-26, 26), H + 8),
					BackgroundTransparency = 0.9,
				}, Enum.EasingStyle.Linear)
				task.wait(dur + math.random(0, 30) / 10)
			else
				task.wait(0.8)
			end
		end
	end)
end

local Garland = mk("Frame", { Size = UDim2.new(1, -20, 0, 7), Position = UDim2.new(0, 10, 0, TOP - 3), BackgroundTransparency = 1, ZIndex = 109 }, Main)
local garlandCols = { Color3.fromRGB(255,255,255), Color3.fromRGB(112,216,245), Color3.fromRGB(232,50,58), Color3.fromRGB(150,240,255) }
local garlandDots = {}
for i = 1, math.floor(W / 16) do
	local dot = mk("Frame", { Size = UDim2.new(0, 5, 0, 5), Position = UDim2.new(0, (i - 1) * 16 + 4, 0, 0), BackgroundColor3 = garlandCols[(i - 1) % #garlandCols + 1], BorderSizePixel = 0, ZIndex = 109 }, Garland, 3)
	table.insert(garlandDots, dot)
end

task.spawn(function()
	local step = 1
	while SG.Parent do
		if Garland.Visible then
			for i, d in ipairs(garlandDots) do
				d.BackgroundTransparency = (((i + step) % 3) == 0) and 0 or 0.72
			end
			step += 1
		end
		task.wait(0.35)
	end
end)

--==================== Шапка ====================
local Top = mk("Frame", { Size = UDim2.new(1, 0, 0, TOP), BackgroundColor3 = Color3.fromRGB(16,17,19), BorderSizePixel = 0, ZIndex = 105, ClipsDescendants = true }, Main, 14)

local HeadTitle = mk("TextLabel", { Size = UDim2.new(1, -140, 1, 0), Position = UDim2.new(0, 14, 0, 0), BackgroundTransparency = 1, Text = "COOLHUB", Font = Enum.Font.GothamBlack, TextSize = 13, TextColor3 = Color3.new(1,1,1), TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 107 }, Top)
local HeadGrad = Instance.new("UIGradient", HeadTitle)
HeadGrad.Color = ColorSequence.new(Color3.new(1,1,1), Color3.fromRGB(150,155,165))
HeadGrad.Rotation = 20

local shine = mk("Frame", { Size = UDim2.new(0, 70, 1, 0), Position = UDim2.new(0, -100, 0, 0), BackgroundColor3 = Color3.new(1,1,1), BackgroundTransparency = 0.93, BorderSizePixel = 0, ZIndex = 108, Rotation = -16 }, Top)
local shineGrad = Instance.new("UIGradient", shine)
shineGrad.Transparency = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 1),
	NumberSequenceKeypoint.new(0.5, 0.35),
	NumberSequenceKeypoint.new(1, 1),
})

task.spawn(function()
	while SG.Parent do
		shine.Position = UDim2.new(0, -100, 0, 0)
		safeTw(shine, 1.1, { Position = UDim2.new(0, W + 40, 0, 0) }, Enum.EasingStyle.Quad)
		task.wait(2.4)
	end
end)

mk("TextLabel", { Size = UDim2.new(0, 34, 0, 14), Position = UDim2.new(1, -110, 0.5, -7), BackgroundTransparency = 1, Text = "v1.1", Font = Enum.Font.GothamBold, TextSize = 8, TextColor3 = Color3.fromRGB(120,124,132), TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 107 }, Top)

local minBtn, minGlow = neon(Top, UDim2.new(0, 30, 0, 26), UDim2.new(1, -72, 0.5, -13), 7, Color3.fromRGB(150,155,165), 106)
minBtn.Text, minBtn.Font, minBtn.TextSize, minBtn.TextColor3 = "—", Enum.Font.GothamBold, 13, Color3.fromRGB(225,228,235)
minGlow.BackgroundTransparency = 0.93

local closeBtn, closeGlow = neon(Top, UDim2.new(0, 30, 0, 26), UDim2.new(1, -38, 0.5, -13), 7, Color3.fromRGB(232,80,90), 106)
closeBtn.Text, closeBtn.Font, closeBtn.TextSize, closeBtn.TextColor3 = "X", Enum.Font.GothamBlack, 12, Color3.fromRGB(255,120,130)
closeBtn.BackgroundColor3 = Color3.fromRGB(30,16,18)

click(minBtn, function() pressScale(minBtn, 0.9); ripple(minBtn) end)
click(closeBtn, function() pressScale(closeBtn, 0.9); ripple(closeBtn) end)

--==================== Сайдбар =====================
local Side = mk("Frame", { Size = UDim2.new(0, SIDE, 1, -TOP), Position = UDim2.new(0, 0, 0, TOP), BackgroundColor3 = Color3.fromRGB(10,11,12), BorderSizePixel = 0, ZIndex = 105 }, Main)
mk("Frame", { Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = Color3.fromRGB(38,40,46), BorderSizePixel = 0, ZIndex = 106 }, Side)

local SideInner = mk("Frame", { Size = UDim2.new(1, -14, 1, -14), Position = UDim2.new(0, 7, 0, 7), BackgroundColor3 = Color3.fromRGB(14,15,17), ZIndex = 106 }, Side, 12, Color3.fromRGB(46,48,54), 1.2)

local navDefs = {
	{ icon = "🎮", text = "Скрипты" },
	{ icon = "🛠", text = "Утилиты" },
	{ icon = "👤", text = "Профиль" },
	{ icon = "🏆", text = "Достижения" },
	{ icon = "⚙", text = "Настройки" },
}
local navBtns = {}

for i, d in ipairs(navDefs) do
	local b, g = neon(SideInner, UDim2.new(1, -16, 0, 48), UDim2.new(0, 8, 0, 8 + (i - 1) * 54), 10, Color3.fromRGB(112,216,245), 107)
	g.BackgroundTransparency = 0.9
	local ic = mk("TextLabel", { Size = UDim2.new(0, 22, 1, 0), Position = UDim2.new(0, 6, 0, 0), BackgroundTransparency = 1, Text = d.icon, Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = Color3.fromRGB(140,145,155), ZIndex = 108 }, b)
	local tx = mk("TextLabel", { Size = UDim2.new(1, -32, 1, 0), Position = UDim2.new(0, 28, 0, 0), BackgroundTransparency = 1, Text = d.text, Font = Enum.Font.GothamBold, TextSize = 8, TextColor3 = Color3.fromRGB(140,145,155), TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 108 }, b)
	local bar = mk("Frame", { Size = UDim2.new(0, 2, 1, -14), Position = UDim2.new(0, 0, 0, 7), BackgroundColor3 = Color3.fromRGB(112,216,245), BorderSizePixel = 0, Visible = false, ZIndex = 109 }, b, 1)
	table.insert(navBtns, { btn = b, ic = ic, tx = tx, glow = g, bar = bar, icBase = ic.Position })
end

--==================== Контент ====================
local Content = mk("Frame", { Size = UDim2.new(1, -SIDE, 1, -TOP), Position = UDim2.new(0, SIDE, 0, TOP), BackgroundTransparency = 1, ZIndex = 104 }, Main)
local pages = {}

for i = 1, 5 do
	local page = mk("ScrollingFrame", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = Color3.fromRGB(70,73,80), CanvasSize = UDim2.new(0, 0, 0, 0), Visible = i == 1, ZIndex = 104 }, Content)
	local pad = Instance.new("UIPadding", page)
	pad.PaddingLeft = UDim.new(0, GAP)
	pad.PaddingRight = UDim.new(0, GAP)
	pad.PaddingTop = UDim.new(0, GAP)
	pad.PaddingBottom = UDim.new(0, 10)
	table.insert(pages, page)
end

local function setTab(i)
	for k, p in ipairs(pages) do p.Visible = (k == i) end
	local t = activeTheme()
	for k, n in ipairs(navBtns) do
		local on = k == i
		n.btn.BackgroundColor3 = on and Color3.fromRGB(24,26,30) or Color3.fromRGB(18,19,22)
		n.glow.BackgroundTransparency = on and 0.72 or 0.94
		n.ic.TextColor3 = on and t.accent or Color3.fromRGB(140,145,155)
		n.tx.TextColor3 = on and t.accent or Color3.fromRGB(140,145,155)
		n.bar.BackgroundColor3 = t.accent
		n.bar.Visible = on
		local st = n.btn:FindFirstChildOfClass("UIStroke")
		if st then st.Transparency = on and 0 or 0.65 end
		if on then
			n.ic.Position = n.icBase + UDim2.fromOffset(5, 0)
			tw(n.ic, 0.3, { Position = n.icBase }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			ripple(n.btn, t.accent)
			flashStroke(n.btn, t.accent)
		end
	end
	if i == 3 and refreshProfile then refreshProfile() end
	if i == 4 and refreshAch then refreshAch() end
	if i == 3 and refreshFrames then refreshFrames() end
end
for i, n in ipairs(navBtns) do click(n.btn, function() pressScale(n.btn, 0.95); setTab(i) end) end

--==================== Окно запуска ====================
local ModalBg = mk("Frame", { Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = Color3.new(0,0,0), BackgroundTransparency = 1, Visible = false, Active = true, ZIndex = 300 }, Main)
local Modal = mk("Frame", { Size = UDim2.new(0, 300, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Position = UDim2.new(0.5, 0, 0.5, 40), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = Color3.fromRGB(17,18,21), ZIndex = 301 }, ModalBg, 14, Color3.fromRGB(232,50,58), 1.4)
local mPad = Instance.new("UIPadding", Modal)
mPad.PaddingTop = UDim.new(0, 12)
mPad.PaddingBottom = UDim.new(0, 12)
mPad.PaddingLeft = UDim.new(0, 12)
mPad.PaddingRight = UDim.new(0, 12)
local ModalList = Instance.new("UIListLayout", Modal)
ModalList.Padding = UDim.new(0, 8)
ModalList.SortOrder = Enum.SortOrder.LayoutOrder

local mHead = mk("Frame", { Size = UDim2.new(1, 0, 0, 34), LayoutOrder = 1, BackgroundTransparency = 1 }, Modal)
local mIcon = mk("ImageLabel", { Size = UDim2.fromOffset(34, 34), BackgroundColor3 = Color3.fromRGB(24,25,29), Image = "", ZIndex = 302 }, mHead, 8, Color3.fromRGB(120,124,132), 1)
mk("TextLabel", { Size = UDim2.new(1, -42, 0, 10), Position = UDim2.new(0, 42, 0, 4), BackgroundTransparency = 1, Text = "ЗАПУСК СКРИПТА", Font = Enum.Font.GothamBold, TextSize = 8, TextColor3 = Color3.fromRGB(140,144,152), TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 302 }, mHead)
local mTitle = mk("TextLabel", { Size = UDim2.new(1, -42, 0, 18), Position = UDim2.new(0, 42, 0, 15), BackgroundTransparency = 1, Text = "", Font = Enum.Font.GothamBlack, TextSize = 13, TextColor3 = Color3.new(1,1,1), TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 302 }, mHead)

local mBody = mk("TextLabel", { Size = UDim2.new(1, 0, 0, 0), LayoutOrder = 2, AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Text = "", Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = Color3.fromRGB(165,169,177), TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true, ZIndex = 302 }, Modal)
local mFile = mk("TextLabel", { Size = UDim2.new(1, 0, 0, 12), LayoutOrder = 3, BackgroundTransparency = 1, Text = "", Font = Enum.Font.Code, TextSize = 9, TextColor3 = Color3.fromRGB(110,114,122), TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 302 }, Modal)

local mBtns = mk("Frame", { Size = UDim2.new(1, 0, 0, 30), LayoutOrder = 4, BackgroundTransparency = 1, ZIndex = 302 }, Modal)
local btnYes, btnYesGlow = neon(mBtns, UDim2.new(0.5, -4, 1, 0), UDim2.new(0, 0, 0, 0), 7, Color3.fromRGB(228,230,236), 303)
btnYes.Text, btnYes.Font, btnYes.TextSize, btnYes.TextColor3 = "Запустить", Enum.Font.GothamBold, 12, Color3.fromRGB(228,230,236)
btnYes.BackgroundColor3 = Color3.fromRGB(26,27,31)
btnYes.ClipsDescendants = true
local btnNo, btnNoGlow = neon(mBtns, UDim2.new(0.5, -4, 1, 0), UDim2.new(0.5, 4, 0, 0), 7, Color3.fromRGB(120,124,132), 303)
btnNo.Text, btnNo.Font, btnNo.TextSize, btnNo.TextColor3 = "Отмена", Enum.Font.GothamBold, 12, Color3.fromRGB(200,204,212)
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
	pressBase[btnYes] = UDim2.new(0.5, -4, 1, 0)
	btnYes.Size = UDim2.new(0.5, -4, 1, 0)
	btnYes.BackgroundColor3 = Color3.fromRGB(26,27,31)
	btnYes.TextColor3 = Color3.fromRGB(228,230,236)
	btnYes.Text = "Запустить"
	btnNo.Visible = true
	btnNo.Size = UDim2.new(0.5, -4, 1, 0)
end

local function openModal(title, body, file, placeId, cb)
	if loading then return end
	mTitle.Text, mBody.Text, mFile.Text = title, body, file or ""
	mFile.Visible = file ~= nil
	mIcon.Image = ""
	mIcon.Visible = placeId ~= nil
	if closeLB then closeLB() end
	if placeId then task.spawn(function() pcall(placeIcon, placeId, mIcon) end) end
	pending, loading = cb, false
	openedAt = os.clock()
	resetYesBtn()
	ModalBg.Visible = true
	ModalBg.BackgroundTransparency = 1
	Modal.Position = UDim2.new(0.5, 0, 0.5, 40)
	Modal.Size = UDim2.new(0, 300, 0, 0)
	tw(ModalBg, 0.18, { BackgroundTransparency = 0.55 }, Enum.EasingStyle.Quad)
	tw(Modal, 0.34, { Position = UDim2.new(0.5, 0, 0.5, 0) }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
end

local function closeModal()
	if not ModalBg.Visible then return end
	pending = nil
	loading = false
	tw(Modal, 0.16, { Position = UDim2.new(0.5, 0, 0.5, 24) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	tw(ModalBg, 0.18, { BackgroundTransparency = 1 })
	task.delay(0.2, function()
		ModalBg.Visible = false
		Modal.Size = UDim2.new(0, 300, 0, 0)
	end)
end

click(btnNo, function()
	if loading then return end
	pressScale(btnNo, 0.92); ripple(btnNo)
	closeModal()
end)

click(btnYes, function()
	ripple(btnYes)
	if loading or not pending then return end
	pressScale(btnYes, 0.94)
	local fn = pending
	pending = nil
	loading = true
	btnYes.Text = "ЗАГРУЗКА"
	btnYes.TextColor3 = Color3.fromRGB(160,164,172)
	btnNo.Visible = false
	tw(btnYes, 0.22, { Size = UDim2.new(1, 0, 1, 0) }, Enum.EasingStyle.Quad)
	pressBase[btnYes] = UDim2.new(1, 0, 1, 0)

	local bar = mk("Frame", { Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = Color3.fromRGB(255,255,255), BackgroundTransparency = 0.84, BorderSizePixel = 0, ZIndex = 303 }, btnYes, 7)
	activeBar = bar
	local shim = mk("Frame", { Size = UDim2.new(0, 40, 1, 0), BackgroundColor3 = Color3.new(1,1,1), BackgroundTransparency = 0.7, BorderSizePixel = 0, ZIndex = 303 }, bar)
	local shimG = Instance.new("UIGradient", shim)
	shimG.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.4), NumberSequenceKeypoint.new(1, 1) })
	tw(bar, 1.4, { Size = UDim2.new(0.86, 0, 1, 0) }, Enum.EasingStyle.Quad)
	task.spawn(function()
		while activeBar == bar and bar.Parent do
			shim.Position = UDim2.new(0, -40, 0, 0)
			safeTw(shim, 0.6, { Position = UDim2.new(1, 0, 0, 0) }, Enum.EasingStyle.Linear)
			task.wait(0.62)
		end
	end)

	task.spawn(function()
		local ok, err = pcall(fn)
		loading = false
		if not ok then
			warn("[CoolHub] " .. tostring(err))
			pending = fn
			btnYes.Text = "✕  ОШИБКА"
			btnYes.TextColor3 = Color3.fromRGB(255,120,128)
			bar.BackgroundColor3 = Color3.fromRGB(255,80,90)
			shake(Modal)
			task.delay(1.8, function()
				if not ModalBg.Visible then return end
				resetYesBtn()
				pressBase[btnYes] = UDim2.new(1, 0, 1, 0)
				btnYes.Size = UDim2.new(1, 0, 1, 0)
				btnYes.Text = "Повторить"
				btnYes.TextColor3 = Color3.fromRGB(228,230,236)
			end)
		else
			bar.BackgroundColor3 = Color3.fromRGB(110,240,155)
			tw(bar, 0.2, { Size = UDim2.new(1, 0, 1, 0) })
			tw(btnYes, 0.2, { BackgroundColor3 = Color3.fromRGB(24,46,32) })
			btnYes.Text = "✓  ГОТОВО"
			btnYes.TextColor3 = Color3.fromRGB(150,255,180)
			task.delay(0.6, closeModal)
		end
	end)
end)

bind(UserInputService.InputBegan, function(inp)
	if not ModalBg.Visible or loading then return end
	if inp.UserInputType ~= Enum.UserInputType.MouseButton1 and inp.UserInputType ~= Enum.UserInputType.Touch then return end
	if os.clock() - openedAt < 0.2 then return end
	if not insideRect(Modal, Vector2.new(inp.Position.X, inp.Position.Y)) then closeModal() end
end)

--==================== Драг ====================
local dragging, dragStart, startPos
bind(Top.InputBegan, function(inp)
	if inp.UserInputType ~= Enum.UserInputType.MouseButton1 and inp.UserInputType ~= Enum.UserInputType.Touch then return end
	local p = Vector2.new(inp.Position.X, inp.Position.Y)
	if insideRect(minBtn, p) or insideRect(closeBtn, p) then return end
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
		if dragging then dragging = false; pcall(clampWindow) end
	end
end)

local collapsed = false
local function collapse()
	collapsed = true
	Mini.Visible = true
	Mini.Size = UDim2.new(0, 30, 0, 30)
	tw(Mini, 0.2, { Size = UDim2.new(0, 46, 0, 46) }, Enum.EasingStyle.Back)
	Main.Visible = false
end
local function expand()
	collapsed = false
	Mini.Visible = false
	Main.Visible = true
	pcall(computeScale)
	pcall(clampWindow)
end
click(minBtn, collapse)
click(closeBtn, collapse)
click(Mini, expand)
bind(UserInputService.InputBegan, function(inp, gp)
	if gp then return end
	if inp.KeyCode == CONFIG.toggleKey then
		if collapsed then expand() else collapse() end
	elseif inp.KeyCode == Enum.KeyCode.Escape then
		if ModalBg.Visible and not loading then closeModal()
		elseif closeLB then closeLB() end
	end
end)

--==================== Тема ====================
local function applyTheme()
	local t = activeTheme()
	for _, o in ipairs(paintStroke) do
		local st = o:FindFirstChildOfClass("UIStroke")
		if st then st.Color = t.accent end
	end
	for _, o in ipairs(paintGlow) do
		o.BackgroundColor3 = t.accent
	end
	for _, o in ipairs(paintGrad) do
		if o:IsA("UIGradient") then o.Color = ColorSequence.new(t.cardA, t.cardB) end
	end
	for _, o in ipairs(paintFill) do
		o.BackgroundColor3 = t.border
		if o:IsA("TextButton") then o.TextColor3 = t.accentText end
	end
	for _, c in ipairs(cardParts) do
		c.card:FindFirstChildOfClass("UIStroke").Color = t.cardStroke
		c.icon:FindFirstChildOfClass("UIStroke").Color = t.cardStroke
		c.btn.BackgroundColor3 = t.btnBg
		c.btn.TextColor3 = t.btnText
		c.btn:FindFirstChildOfClass("UIStroke").Color = t.cardStroke
		c.glow.BackgroundColor3 = t.accent
		c.glow.BackgroundTransparency = t.glowT
	end
	bStroke.Color = t.border
	bGlow.BackgroundColor3 = t.border
	Main.BackgroundColor3 = t.panel
	Side.BackgroundColor3 = t.side
	HeadTitle.Text = t.header
	lastHead = nil

	if miniStroke then
		miniStroke.Color = t.border
		Mini.BackgroundColor3 = t.panel
		Mini.TextColor3 = t.accent
	end

	local isWinter = (Stats.theme == "winter") or (Stats.theme == "auto" and seasonTheme() == "winter")
	SnowLayer.Visible = isWinter
	Garland.Visible = isWinter
end

--==================== Скрипты ====================
local scripts = {
	{ id = "sfoth", name = "Dark SFOTH", desc = "360° хитбокс, пресеты образов и авто-сбор мечей", file = "DarkSFOTH.lua", placeIds = { 114899836055363, 487316, 1215581239 } },
	{ id = "aftermath", name = "Aftermath", desc = "ESP игроков и генераторов, авто-починка и анти-инфекция", file = "Aftermath.lua", placeIds = { 100915453230971, 112900328111176, 13967662135 } },
	{ id = "residence", name = "Residence Massacre", desc = "ESP аномалий и генераторов, авто-ремонт и яркий свет", file = "Residence.lua", placeIds = { 14437001043, 14896802601, 16667550979 } },
	{ id = "studlands", name = "Studlands", desc = "ESP зон, ресурсов и сундуков, телепорты и авто-фарм", file = "Studlands.lua", placeIds = { 12337261447 } },
	{ id = "wega", name = "Wega's Challenge", desc = "ESP уродов и кукол, сигнал сближения, телепорты по лапам", file = "WegaLappin.lua", placeIds = { 115524032584243, 121647740689565 } },
}

local function isHere(item)
	for _, id in ipairs(item.placeIds or {}) do if id == game.PlaceId then return true end end
	return false
end

local uniCache = {}
function placeIcon(placeId, img)
	local uni = uniCache[placeId]
	if not uni then
		local ok, res = httpJson("https://apis.roblox.com/universes/v1/places/" .. placeId .. "/universe")
		if ok and type(res) == "string" then
			local ok2, data = pcall(function() return HttpService:JSONDecode(res) end)
			if ok2 and data and data.universeId then uni = data.universeId end
		end
		if uni then uniCache[placeId] = uni end
	end
	if uni then img.Image = "rbxthumb://type=GameIcon&id=" .. tostring(uni) .. "&w=150&h=150"
	else img.Image = "rbxthumb://type=GameIcon&id=" .. tostring(placeId) .. "&w=150&h=150" end
end

local launching = false
local lastLaunch = {}

local function launch(item)
	if launching then error("уже выполняется запуск", 0) end
	local prev = lastLaunch[item.id]
	if prev and os.clock() - prev < 2 then error("подожди пару секунд", 0) end

	launching = true
	local ok, err = pcall(function()
		local code = getRepoFile(item.file)
		local fn, compileErr = compile(code)
		if not fn then error(compileErr or "не удалось скомпилировать", 0) end
		local ran, runErr = pcall(fn)
		if not ran then error(runErr, 0) end
		lastLaunch[item.id] = os.clock()
		pcall(function()
			Stats.runsTotal += 1
			if item.id == "sfoth" then Stats.runsSfoth += 1
			elseif item.id == "aftermath" then Stats.runsAftermath += 1
			elseif item.id == "residence" then Stats.runsResidence += 1
			elseif item.id == "studlands" then Stats.runsStudlands += 1
			elseif item.id == "wega" then Stats.runsWega += 1 end
			if Stats.runsSfoth > 0 and Stats.runsAftermath > 0 then Stats.dualScript = true end
			saveStats()
			checkAchievements()
			if syncFirebase then syncFirebase() end
		end)
	end)
	launching = false

	if Stats.collapseOnLaunch then pcall(collapse) end
	if not ok then
		warn("[CoolHub] скрипт " .. item.id .. ": " .. tostring(err))
		error(err, 0)
	end
end

local function slotOf(i)
	local col = (i - 1) % COLS
	local row = math.floor((i - 1) / COLS)
	return col * (CW + COL_GAP), GAP + row * (CH + COL_GAP)
end
local rowsTotal = math.ceil(#scripts / COLS)
pages[1].CanvasSize = UDim2.new(0, CONTENT_W, 0, GAP * 2 + rowsTotal * CH + (rowsTotal - 1) * COL_GAP)

for i, item in ipairs(scripts) do
	local sx, sy = slotOf(i)
	local solo = false
	local okCard, errCard = pcall(function()
		local here = isHere(item)
		local t = activeTheme()
		local card = mk("Frame", {
			Size = solo and UDim2.new(1, 0, 0, CH) or UDim2.fromOffset(CW, CH),
			Position = UDim2.fromOffset(sx, sy),
			BackgroundColor3 = Color3.fromRGB(20,21,24),
			ClipsDescendants = true,
			ZIndex = 2,
		}, pages[1], 11, t.cardStroke, here and 1.8 or 1)

		local cg = Instance.new("UIGradient", card)
		cg.Rotation = 90
		cg.Color = ColorSequence.new(t.cardA, t.cardB)
		table.insert(paintGrad, cg)

		local cardGlow = mk("Frame", { Size = UDim2.new(1, 10, 1, 10), Position = UDim2.new(0, -5, 0, -5), BackgroundColor3 = t.accent, BackgroundTransparency = t.glowT, BorderSizePixel = 0, ZIndex = 1 }, card, 15)

		local icon = mk("ImageLabel", { Size = UDim2.new(0, 42, 0, 42), Position = UDim2.new(0, 9, 0, 9), BackgroundColor3 = Color3.fromRGB(24,25,29), Image = "", ZIndex = 3 }, card, 8, t.cardStroke, 1)
		task.spawn(function() pcall(placeIcon, item.placeIds[1], icon) end)

		mk("TextLabel", { Size = UDim2.new(1, -70, 0, 18), Position = UDim2.new(0, 58, 0, 21), BackgroundTransparency = 1, Text = item.name, Font = Enum.Font.GothamBlack, TextSize = 11, TextColor3 = Color3.new(1,1,1), TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 4 }, card)
		mk("TextLabel", { Size = UDim2.new(1, -70, 0, 30), Position = UDim2.new(0, 58, 0, 43), BackgroundTransparency = 1, Text = item.desc, Font = Enum.Font.Gotham, TextSize = 9, TextColor3 = Color3.fromRGB(155,159,168), TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 4 }, card)

		local start = mk("TextButton", { Size = UDim2.new(1, -18, 0, 26), Position = UDim2.new(0, 9, 1, -35), Text = "Старт", Font = Enum.Font.GothamBlack, TextSize = 10, BackgroundColor3 = t.btnBg, TextColor3 = t.btnText, AutoButtonColor = false, ZIndex = 5 }, card, 6, t.cardStroke, 1.3)
		click(start, function()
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

--==================== Утилиты ====================
local function buildUtils()
	local lay = Instance.new("UIListLayout", pages[2])
	lay.Padding = UDim.new(0, 6)
	lay.SortOrder = Enum.SortOrder.LayoutOrder
	local function upd() pages[2].CanvasSize = UDim2.new(0, 0, 0, lay.AbsoluteContentSize.Y + 18) end
	upd()
	bind(lay:GetPropertyChangedSignal("AbsoluteContentSize"), upd)

	local utilList = {
		{ "🔄 Переподключиться", function() Stats.teleports += 1; TeleportService:Teleport(game.PlaceId, LP) end },
		{ "🌐 Сменить сервер", function()
			local ok, res = httpJson("https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100")
			if not ok or type(res) ~= "string" then error("нет ответа", 0) end
			local ok2, data = pcall(function() return HttpService:JSONDecode(res) end)
			if not ok2 or type(data) ~= "table" or type(data.data) ~= "table" then error("плохой ответ сервера", 0) end
			for _, s in ipairs(data.data) do
				if s.playing < s.maxPlayers and s.id ~= game.JobId then
					Stats.teleports += 1
					TeleportService:TeleportToPlaceInstance(game.PlaceId, s.id, LP)
					return
				end
			end
			error("свободных серверов нет", 0)
		end },
		{ "📋 Скопировать ссылку", function()
			if setclipboard then setclipboard("https://www.roblox.com/games/" .. game.PlaceId) end
			Stats.copied += 1
			toast("Ссылка скопирована", "УТИЛИТА")
		end },
		{ "💡 Полная яркость", function() Lighting.Brightness = 2.4; Lighting.ClockTime = 14; Lighting.Ambient = Color3.fromRGB(150,150,150) end },
		{ "♻️ Сбросить персонажа", function() Stats.resets += 1; if LP.Character then LP.Character:BreakJoints() end end },
		{ "🛰️ Инфо о сервере", function() toast("JobId: " .. string.sub(game.JobId, 1, 12), "СЕРВЕР") end },
		{ "🔍 Умный дамп карты в буфер", function()
			local MAX_LINES, MAX_DEPTH = 4000, 3
			local out, seen, total = {}, {}, 0
			local junk = { Script = true, LocalScript = true, ModuleScript = true, Camera = true, Terrain = true, Sound = true, ParticleEmitter = true, Beam = true, Trail = true, Attachment = true }

			local function attrs(o)
				local ok, list = pcall(function() return o:GetAttributes() end)
				if not ok or type(list) ~= "table" then return "" end
				local parts = {}
				for k, v in pairs(list) do table.insert(parts, tostring(k) .. "=" .. tostring(v)) end
				if #parts == 0 then return "" end
				table.sort(parts)
				return " {" .. table.concat(parts, ", ") .. "}"
			end

			local function extra(o)
				local s = attrs(o)
				if o:IsA("ValueBase") then s = s .. " = " .. tostring(o.Value) end
				if o:IsA("BasePart") then
					local p = o.Position
					s = s .. string.format(" @%.0f,%.0f,%.0f", p.X, p.Y, p.Z)
				elseif o:IsA("Model") and o.PrimaryPart then
					local p = o.PrimaryPart.Position
					s = s .. string.format(" @%.0f,%.0f,%.0f", p.X, p.Y, p.Z)
				end
				return s
			end

			local function scan(root, dep, lim)
				if dep > lim or total >= MAX_LINES then return end
				local kids = root:GetChildren()
				table.sort(kids, function(a, b) return a.Name < b.Name end)
				for _, ch in ipairs(kids) do
					if total >= MAX_LINES then
						table.insert(out, string.rep("  ", dep) .. "... лимит строк достигнут")
						return
					end
					if not junk[ch.ClassName] then
						local key = ch.ClassName .. "/" .. ch.Name
						seen[key] = (seen[key] or 0) + 1
						if seen[key] <= 2 then
							table.insert(out, string.rep("  ", dep) .. ch.Name .. " [" .. ch.ClassName .. "]" .. extra(ch))
							total += 1
							if #ch:GetChildren() > 0 then scan(ch, dep + 1, lim) end
						elseif seen[key] == 3 then
							table.insert(out, string.rep("  ", dep) .. "... и ещё копии: " .. ch.Name)
							total += 1
						end
					end
				end
			end

			table.insert(out, "=== COOLHUB DUMP " .. os.date("%Y-%m-%d %H:%M:%S") .. " ===")
			table.insert(out, "Place: " .. game.PlaceId .. " | JobId: " .. game.JobId)
			local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
			table.insert(out, "Игроков: " .. #Players:GetPlayers() .. (hrp and string.format(" | Позиция: %.0f,%.0f,%.0f", hrp.Position.X, hrp.Position.Y, hrp.Position.Z) or " | персонажа нет"))
			table.insert(out, "--- ИГРОКИ ---")
			for _, p in ipairs(Players:GetPlayers()) do
				table.insert(out, "  " .. p.Name .. " (" .. p.DisplayName .. ") id=" .. p.UserId)
			end
			table.insert(out, "--- WORKSPACE ---")
			scan(workspace, 0, MAX_DEPTH)
			table.insert(out, "--- REPLICATED STORAGE ---")
			scan(game:GetService("ReplicatedStorage"), 0, MAX_DEPTH)
			table.insert(out, "--- PLAYER GUI ---")
			if LP:FindFirstChild("PlayerGui") then scan(LP.PlayerGui, 0, MAX_DEPTH) end
			table.insert(out, "=== КОНЕЦ ===")

			local res = table.concat(out, "\n")
			local copied = false
			if setclipboard then copied = pcall(setclipboard, res) end
			if copied then
				toast("Дамп: " .. #out .. " строк в буфере", "УТИЛИТА")
			else
				print(res)
				toast("Дамп: " .. #out .. " строк в F9", "УТИЛИТА")
			end
		end },
		{ "🧹 Убрать хаб", function() SG:Destroy() end },
	}

	for i, u in ipairs(utilList) do
		local b = mk("TextButton", { Size = UDim2.new(1, 0, 0, 34), LayoutOrder = i, Text = "  " .. u[1], Font = Enum.Font.GothamBold, TextSize = 10, BackgroundColor3 = Color3.fromRGB(20,21,24), TextColor3 = Color3.fromRGB(210,214,222), TextXAlignment = Enum.TextXAlignment.Left, AutoButtonColor = false }, pages[2], 8, Color3.fromRGB(60,64,72), 1)
		click(b, function()
			pressScale(b, 0.98)
			ripple(b)
			flashStroke(b, activeTheme().accent)
			Stats.utilClicks += 1
			local ok, err = pcall(u[2])
			if not ok then toast("Ошибка: " .. tostring(err), "УТИЛИТА") end
			pcall(checkAchievements)
			saveStats()
		end)
		bind(b.MouseEnter, function() tw(b:FindFirstChildOfClass("UIStroke"), 0.12, { Color = activeTheme().accent, Transparency = 0 }); tw(b, 0.12, { BackgroundColor3 = Color3.fromRGB(26,28,32) }) end)
		bind(b.MouseLeave, function() tw(b:FindFirstChildOfClass("UIStroke"), 0.15, { Color = Color3.fromRGB(60,64,72) }); tw(b, 0.15, { BackgroundColor3 = Color3.fromRGB(20,21,24) }) end)
	end
end
local okU, errU = pcall(buildUtils)
if not okU then warn("[CoolHub] утилиты: " .. tostring(errU)) end

--==================== Профиль ====================
local function buildProfile()
	local lay = Instance.new("UIListLayout", pages[3])
	lay.Padding = UDim.new(0, 6)
	lay.SortOrder = Enum.SortOrder.LayoutOrder
	local function upd() pages[3].CanvasSize = UDim2.new(0, 0, 0, lay.AbsoluteContentSize.Y + 18) end
	upd()
	bind(lay:GetPropertyChangedSignal("AbsoluteContentSize"), upd)

	local PCard = mk("Frame", { Size = UDim2.new(1, 0, 0, 76), LayoutOrder = 1, BackgroundColor3 = Color3.fromRGB(20,21,24) }, pages[3], 10, Color3.fromRGB(60,64,72), 1)
	local AvHolder = mk("Frame", { Size = UDim2.new(0, 52, 0, 52), Position = UDim2.new(0, 10, 0.5, -26), BackgroundColor3 = Color3.fromRGB(26,27,31) }, PCard, 99)
	local avStroke = Instance.new("UIStroke", AvHolder)
	avStroke.Thickness = 2.2
	avStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	local avGrad = Instance.new("UIGradient", avStroke)
	avGrad.Color = ColorSequence.new(Color3.fromRGB(240,240,240), Color3.fromRGB(130,130,130))
	mk("ImageLabel", { Size = UDim2.new(1, -4, 1, -4), Position = UDim2.new(0, 2, 0, 2), BackgroundTransparency = 1, Image = "rbxthumb://type=AvatarHeadShot&id=" .. LP.UserId .. "&w=150&h=150" }, AvHolder, 99)

	mk("TextLabel", { Size = UDim2.new(1, -80, 0, 16), Position = UDim2.new(0, 70, 0, 10), BackgroundTransparency = 1, Text = LP.DisplayName, Font = Enum.Font.GothamBlack, TextSize = 11, TextColor3 = Color3.new(1,1,1), TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, PCard)
	local rankLbl = mk("TextLabel", { Size = UDim2.new(1, -80, 0, 14), Position = UDim2.new(0, 70, 0, 28), BackgroundTransparency = 1, Text = "", Font = Enum.Font.GothamBold, TextSize = 9, TextXAlignment = Enum.TextXAlignment.Left }, PCard)
	local achLbl = mk("TextLabel", { Size = UDim2.new(1, -80, 0, 13), Position = UDim2.new(0, 70, 0, 45), BackgroundTransparency = 1, Text = "", Font = Enum.Font.Gotham, TextSize = 9, TextColor3 = Color3.fromRGB(150,154,162), TextXAlignment = Enum.TextXAlignment.Left }, PCard)

	refreshProfile = function()
		local rank, col = getRankInfo()
		rankLbl.Text, rankLbl.TextColor3 = "РАНГ: " .. rank, col
		achLbl.Text = "Достижений: " .. countUnlocked() .. " / " .. #achList
		local f = frameById(Stats.equipped)
		avGrad.Color = ColorSequence.new(f.c1, f.c2)
		avStroke.Thickness = f.thick
	end
	refreshProfile()

	local lbBtn = mk("TextButton", { Size = UDim2.new(1, 0, 0, 30), LayoutOrder = 2, Text = "🏆 Лидерборд", Font = Enum.Font.GothamBold, TextSize = 10, BackgroundColor3 = Color3.fromRGB(24,23,18), TextColor3 = Color3.fromRGB(255,215,90), AutoButtonColor = false }, pages[3], 8, Color3.fromRGB(120,100,35), 1.3)
	mk("TextLabel", { Size = UDim2.new(1, 0, 0, 14), LayoutOrder = 3, BackgroundTransparency = 1, Text = "РАМКИ", Font = Enum.Font.GothamBlack, TextSize = 9, TextColor3 = Color3.fromRGB(160,164,172), TextXAlignment = Enum.TextXAlignment.Left }, pages[3])

	local frameRows = {}

	local function paint(entry)
		local f = entry.f
		local locked = not isFrameOpen(f)
		local equipped = Stats.equipped == f.id
		entry.swStroke.Transparency = locked and 0.72 or 0
		entry.nm.TextColor3 = locked and Color3.fromRGB(150,154,162) or Color3.new(1,1,1)
		local rowStroke = entry.row:FindFirstChildOfClass("UIStroke")
		rowStroke.Color = locked and Color3.fromRGB(50,52,58) or (equipped and Color3.new(1,1,1) or Color3.fromRGB(92,96,104))
		strokeBase[rowStroke] = { c = rowStroke.Color, t = 1 }
		if equipped then
			entry.st.Text = "НАДЕТА"
			entry.st.TextColor3 = Color3.fromRGB(120,255,160)
		elseif locked then
			entry.st.Text = "ЗАКРЫТА — " .. achName(f.achKey)
			entry.st.TextColor3 = Color3.fromRGB(120,124,132)
		else
			entry.st.Text = "ОТКРЫТА"
			entry.st.TextColor3 = Color3.fromRGB(150,154,162)
		end
		entry.btn.Text = equipped and "Надета" or (locked and "Закрыта" or "Надеть")
		entry.btn.TextColor3 = locked and Color3.fromRGB(120,124,132) or Color3.fromRGB(200,204,212)
	end

	for i, f in ipairs(frames) do
		local row = mk("TextButton", { Size = UDim2.new(1, 0, 0, 36), LayoutOrder = 100 + i, BackgroundColor3 = Color3.fromRGB(20,21,24), AutoButtonColor = false, Text = "" }, pages[3], 8, Color3.fromRGB(50,52,58), 1)
		local sw = mk("Frame", { Size = UDim2.new(0, 24, 0, 24), Position = UDim2.new(0, 8, 0.5, -12), BackgroundColor3 = Color3.fromRGB(13,14,16) }, row, 12, f.c1, f.thick)
		local sg = Instance.new("UIGradient", sw:FindFirstChildOfClass("UIStroke"))
		sg.Color = ColorSequence.new(f.c1, f.c2)
		local nm = mk("TextLabel", { Size = UDim2.new(1, -90, 0, 14), Position = UDim2.new(0, 38, 0, 4), BackgroundTransparency = 1, Text = f.name, Font = Enum.Font.GothamBold, TextSize = 9, TextColor3 = Color3.new(1,1,1), TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, row)
		local st = mk("TextLabel", { Size = UDim2.new(1, -90, 0, 12), Position = UDim2.new(0, 38, 0, 19), BackgroundTransparency = 1, Text = "", Font = Enum.Font.Gotham, TextSize = 8, TextColor3 = Color3.fromRGB(120,124,132), TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, row)
		local btn = mk("TextButton", { Size = UDim2.new(0, 46, 0, 22), Position = UDim2.new(1, -54, 0.5, -11), Text = "Надеть", Font = Enum.Font.GothamBold, TextSize = 9, BackgroundColor3 = Color3.fromRGB(30,34,40), TextColor3 = Color3.fromRGB(200,204,212), AutoButtonColor = false }, row, 5)

		local entry = { f = f, row = row, nm = nm, st = st, btn = btn, swStroke = sw:FindFirstChildOfClass("UIStroke") }
		table.insert(frameRows, entry)
		paint(entry)

		click(row, function()
			pressScale(row, 0.98)
			if not isFrameOpen(f) then
				flashStroke(row, Color3.fromRGB(255,110,120))
				shake(row)
				task.delay(0.45, function() paint(entry) end)
				toast("Нужно достижение: " .. achName(f.achKey), "РАМКА ЗАКРЫТА")
				return
			end
			ripple(row, f.c1)
			if Stats.equipped ~= f.id then Stats.framesUsed += 1 end
			Stats.equipped = f.id
			saveStats()
			if syncFirebase then syncFirebase() end
			for _, r in ipairs(frameRows) do paint(r) end
			refreshProfile()
			checkAchievements()
			tw(avStroke, 0.1, { Thickness = f.thick + 3, Color = Color3.fromRGB(255,255,255) }, Enum.EasingStyle.Quad)
			task.delay(0.16, function()
				tw(avStroke, 0.4, { Thickness = f.thick, Color = f.c1 }, Enum.EasingStyle.Back)
			end)
			tw(sg, 0.35, { Rotation = 90 }, Enum.EasingStyle.Quad)
			task.delay(0.36, function() tw(sg, 0.4, { Rotation = 0 }) end)
			toast("Надета: " .. f.name, "РАМКА")
		end)
	end

	refreshFrames = function() for _, r in ipairs(frameRows) do paint(r) end end

	-- Лидерборд топ-10
	local LBBg = mk("Frame", { Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = Color3.new(0,0,0), BackgroundTransparency = 0.6, Visible = false, Active = true, ZIndex = 310 }, Main)
	closeLB = function() LBBg.Visible = false end
	local LB = mk("Frame", { Size = UDim2.fromOffset(340, 310), Position = UDim2.new(0.5, 0, 0.5, 0), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = Color3.fromRGB(7,7,8), ZIndex = 311 }, LBBg, 16, Color3.fromRGB(232,50,58), 1.6)
	mk("TextLabel", { Size = UDim2.new(1, -50, 0, 18), Position = UDim2.new(0, 14, 0, 12), BackgroundTransparency = 1, Text = "ЛИДЕРБОРД", Font = Enum.Font.GothamBlack, TextSize = 13, TextColor3 = Color3.new(1,1,1), TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 312 }, LB)
	mk("TextLabel", { Size = UDim2.new(1, -50, 0, 12), Position = UDim2.new(0, 14, 0, 28), BackgroundTransparency = 1, Text = "ТОП-10 ПО ОЧКАМ", Font = Enum.Font.GothamBold, TextSize = 8, TextColor3 = Color3.fromRGB(130,134,142), TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 312 }, LB)
	local lbClose = mk("TextButton", { Size = UDim2.fromOffset(24, 24), Position = UDim2.new(1, -34, 0, 10), Text = "X", Font = Enum.Font.GothamBlack, TextSize = 11, BackgroundColor3 = Color3.fromRGB(30,16,18), TextColor3 = Color3.fromRGB(255,120,130), AutoButtonColor = false, ZIndex = 312 }, LB, 6, Color3.fromRGB(232,80,90), 1.2)

	local lbScroll = mk("ScrollingFrame", { Size = UDim2.new(1, -24, 1, -84), Position = UDim2.fromOffset(12, 46), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = Color3.fromRGB(90,94,102), CanvasSize = UDim2.new(0,0,0,0), ZIndex = 312 }, LB)
	local lbLay = Instance.new("UIListLayout", lbScroll)
	lbLay.Padding = UDim.new(0, 4)
	lbLay.SortOrder = Enum.SortOrder.LayoutOrder

	local lbRows = {}
	for i = 1, 10 do
		local bg = (i == 1 and Color3.fromRGB(255,199,0)) or (i == 2 and Color3.fromRGB(178,178,178)) or (i == 3 and Color3.fromRGB(168,102,62)) or Color3.fromRGB(18,19,22)
		local dark = (i > 3)
		local txtCol = dark and Color3.fromRGB(225,228,235) or Color3.fromRGB(16,12,6)
		local row = mk("Frame", { Size = UDim2.new(1, 0, 0, 24), LayoutOrder = i, BackgroundColor3 = bg, BorderSizePixel = 0, ZIndex = 312 }, lbScroll, 5, Color3.fromRGB(40,42,48), 1)
		row:FindFirstChildOfClass("UIStroke").Transparency = 1
		mk("TextLabel", { Size = UDim2.fromOffset(22, 24), BackgroundTransparency = 1, Text = (i == 1 and "👑") or tostring(i), Font = Enum.Font.GothamBlack, TextSize = 9, TextColor3 = txtCol, ZIndex = 313 }, row)
		local av = mk("ImageLabel", { Size = UDim2.fromOffset(18, 18), Position = UDim2.fromOffset(24, 3), BackgroundColor3 = Color3.fromRGB(30,32,36), Image = "", ZIndex = 313 }, row, 9)
		local nm = mk("TextLabel", { Size = UDim2.new(1, -110, 0, 24), Position = UDim2.fromOffset(48, 0), BackgroundTransparency = 1, Text = "—", Font = Enum.Font.GothamBold, TextSize = 9, TextColor3 = txtCol, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 313 }, row)
		local pts = mk("TextLabel", { Size = UDim2.new(0, 54, 0, 24), Position = UDim2.new(1, -60, 0, 0), BackgroundTransparency = 1, Text = "", Font = Enum.Font.GothamBlack, TextSize = 9, TextColor3 = txtCol, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 313 }, row)
		table.insert(lbRows, { row = row, nm = nm, pts = pts, av = av })
	end

	local lbNote = mk("TextLabel", { Size = UDim2.new(1, -24, 0, 14), Position = UDim2.new(0, 12, 1, -38), BackgroundTransparency = 1, Text = "", Font = Enum.Font.Gotham, TextSize = 8, TextColor3 = Color3.fromRGB(140,144,152), TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 312 }, LB)
	local lbRefresh = mk("TextButton", { Size = UDim2.new(1, -24, 0, 20), Position = UDim2.new(0, 12, 1, -24), Text = "Обновить", Font = Enum.Font.GothamBold, TextSize = 9, BackgroundColor3 = Color3.fromRGB(24,25,29), TextColor3 = Color3.fromRGB(220,224,232), AutoButtonColor = false, ZIndex = 312 }, LB, 6, Color3.fromRGB(70,74,82), 1)

	local lbGen = 0
	local function loadLB()
		lbGen += 1
		local gen = lbGen
		lbNote.Text = "Загрузка..."
		task.spawn(function()
			local ok, body = httpJson(CONFIG.firebase .. "/users.json")
			if gen ~= lbGen then return end
			if not ok or type(body) ~= "string" then
				lbNote.Text = "Не удалось загрузить."
				return
			end
			local ok2, data = pcall(function() return HttpService:JSONDecode(body) end)
			if gen ~= lbGen then return end
			if not ok2 or type(data) ~= "table" then
				lbNote.Text = "Ошибка данных."
				return
			end
			local list = {}
			for uid, rec in pairs(data) do
				if type(rec) == "table" then
					table.insert(list, { id = tonumber(uid) or 0, name = tostring(rec.name or "?"), points = tonumber(rec.points) or 0 })
				end
			end
			table.sort(list, function(a, b) return a.points > b.points end)

			for i, r in ipairs(lbRows) do
				local rec = list[i]
				local st = r.row:FindFirstChildOfClass("UIStroke")
				if rec then
					r.nm.Text = rec.name .. (rec.id == LP.UserId and "  (ты)" or "")
					r.pts.Text = tostring(rec.points)
					r.av.Image = rec.id > 0 and ("rbxthumb://type=AvatarHeadShot&id=" .. rec.id .. "&w=48&h=48") or ""
					st.Transparency = 1
				else
					r.nm.Text = "—"
					r.pts.Text = ""
					r.av.Image = ""
					st.Transparency = 1
				end
			end
			lbScroll.CanvasSize = UDim2.new(0, 0, 0, #list * 28)
			lbNote.Text = #list == 0 and "Ещё никто не запускал." or ("Всего участников: " .. #list)
		end)
	end

	local function openLB()
		LBBg.Visible = true
		LBBg.BackgroundTransparency = 1
		tw(LBBg, 0.2, { BackgroundTransparency = 0.6 })
		LB.Size = UDim2.fromOffset(300, 310)
		tw(LB, 0.3, { Size = UDim2.fromOffset(340, 310) }, Enum.EasingStyle.Back)
		for _, r in ipairs(lbRows) do
			r.nm.Text = "—"
			r.pts.Text = ""
			r.av.Image = ""
			r.row:FindFirstChildOfClass("UIStroke").Transparency = 1
		end
		loadLB()
	end

	click(lbBtn, function() pressScale(lbBtn, 0.98); ripple(lbBtn, Color3.fromRGB(255,215,90)); openLB() end)
	click(lbRefresh, function() pressScale(lbRefresh, 0.96); loadLB() end)
	click(lbClose, function()
		pressScale(lbClose, 0.9)
		tw(LB, 0.16, { Size = UDim2.fromOffset(320, 296) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		tw(LBBg, 0.18, { BackgroundTransparency = 1 })
		task.delay(0.2, function() LBBg.Visible = false end)
	end)
	bind(UserInputService.InputBegan, function(inp)
		if not LBBg.Visible then return end
		if inp.UserInputType ~= Enum.UserInputType.MouseButton1 and inp.UserInputType ~= Enum.UserInputType.Touch then return end
		if not insideRect(LB, Vector2.new(inp.Position.X, inp.Position.Y)) then LBBg.Visible = false end
	end)
end
local okP, errP = pcall(buildProfile)
if not okP then warn("[CoolHub] профиль: " .. tostring(errP)) end

--==================== Достижения ====================
local function buildAchievements()
	local lay = Instance.new("UIListLayout", pages[4])
	lay.Padding = UDim.new(0, 5)
	lay.SortOrder = Enum.SortOrder.LayoutOrder
	local function upd() pages[4].CanvasSize = UDim2.new(0, 0, 0, lay.AbsoluteContentSize.Y + 18) end
	upd()
	bind(lay:GetPropertyChangedSignal("AbsoluteContentSize"), upd)

	local head = mk("Frame", { Size = UDim2.new(1, 0, 0, 34), LayoutOrder = 1, BackgroundColor3 = Color3.fromRGB(20,21,24) }, pages[4], 8, Color3.fromRGB(60,64,72), 1)
	mk("TextLabel", { Size = UDim2.new(1, -12, 1, 0), Position = UDim2.new(0, 9, 0, 0), BackgroundTransparency = 1, Text = "ОТКРЫТО 0 / 0", Font = Enum.Font.GothamBlack, TextSize = 10, TextColor3 = Color3.fromRGB(228,230,236), TextXAlignment = Enum.TextXAlignment.Left }, head)
	local headFill = mk("Frame", { Size = UDim2.new(0, 0, 0, 3), Position = UDim2.new(0, 9, 1, -7), BackgroundColor3 = Color3.fromRGB(120,255,160), BorderSizePixel = 0 }, head, 2)
	local headText = head:FindFirstChildOfClass("TextLabel")

	local rows = {}
	local order = 1
	for _, a in ipairs(achList) do
		order += 1
		local row = mk("Frame", { Size = UDim2.new(1, 0, 0, 42), LayoutOrder = order, BackgroundColor3 = Color3.fromRGB(20,21,24) }, pages[4], 8, Color3.fromRGB(52,54,60), 1)
		mk("TextLabel", { Size = UDim2.new(1, -80, 0, 15), Position = UDim2.new(0, 9, 0, 5), BackgroundTransparency = 1, Text = a.name, Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = Color3.fromRGB(200,204,212), TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, row)
		mk("TextLabel", { Size = UDim2.new(1, -80, 0, 13), Position = UDim2.new(0, 9, 0, 22), BackgroundTransparency = 1, Text = a.desc, Font = Enum.Font.Gotham, TextSize = 8, TextColor3 = Color3.fromRGB(140,144,152), TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, row)
		local status = mk("TextLabel", { Size = UDim2.new(0, 68, 1, 0), Position = UDim2.new(1, -74, 0, 0), BackgroundTransparency = 1, Text = "", Font = Enum.Font.GothamBlack, TextSize = 9, TextXAlignment = Enum.TextXAlignment.Right }, row)
		table.insert(rows, { a = a, row = row, status = status })
	end

	refreshAch = function()
		local total = #achList
		local got = countUnlocked()
		headText.Text = "ОТКРЫТО " .. got .. " / " .. total
		tw(headFill, 0.4, { Size = UDim2.new(math.clamp(got / math.max(total, 1), 0, 1), -18, 0, 3) })
		for _, r in ipairs(rows) do
			local done = Stats.unlocked[r.a.key]
			local cur = math.min(getAchCur(r.a), r.a.goal)
			r.status.Text = done and "ОТКРЫТО" or (cur .. " / " .. r.a.goal)
			r.status.TextColor3 = done and Color3.fromRGB(120,255,160) or Color3.fromRGB(150,154,162)
			r.row.BackgroundColor3 = done and Color3.fromRGB(22,30,24) or Color3.fromRGB(20,21,24)
			r.row:FindFirstChildOfClass("UIStroke").Color = done and Color3.fromRGB(60,130,85) or Color3.fromRGB(52,54,60)
			r.row:FindFirstChildOfClass("UIStroke").Transparency = done and 0.4 or 1
		end
	end
	refreshAch()
end
local okA, errA = pcall(buildAchievements)
if not okA then warn("[CoolHub] достижения: " .. tostring(errA)) end

--==================== Настройки ====================
local function buildSettings()
	local lay = Instance.new("UIListLayout", pages[5])
	lay.Padding = UDim.new(0, 6)
	lay.SortOrder = Enum.SortOrder.LayoutOrder
	local function upd() pages[5].CanvasSize = UDim2.new(0, 0, 0, lay.AbsoluteContentSize.Y + 18) end
	upd()
	bind(lay:GetPropertyChangedSignal("AbsoluteContentSize"), upd)

	local n = 0
	local function row(label, text, cb)
		n += 1
		local r = mk("Frame", { Size = UDim2.new(1, 0, 0, 34), LayoutOrder = n, BackgroundColor3 = Color3.fromRGB(20,21,24) }, pages[5], 8, Color3.fromRGB(60,64,72), 1)
		mk("TextLabel", { Size = UDim2.new(1, -92, 1, 0), Position = UDim2.new(0, 9, 0, 0), BackgroundTransparency = 1, Text = label, Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = Color3.new(1,1,1), TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, r)
		local b = mk("TextButton", { Size = UDim2.new(0, 76, 0, 22), Position = UDim2.new(1, -84, 0.5, -11), Text = text, Font = Enum.Font.GothamBold, TextSize = 9, BackgroundColor3 = Color3.fromRGB(30,34,40), TextColor3 = Color3.fromRGB(200,204,212), AutoButtonColor = false }, r, 5, Color3.fromRGB(70,76,86), 1)
		click(b, function() pressScale(b, 0.92); ripple(b); cb() end)
		return b
	end

	n += 1
	local themeHead = mk("Frame", { Size = UDim2.new(1, 0, 0, 22), LayoutOrder = n, BackgroundTransparency = 1 }, pages[5])
	mk("TextLabel", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "Тема оформления", Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = Color3.new(1,1,1), TextXAlignment = Enum.TextXAlignment.Left }, themeHead)

	n += 1
	local themeBar = mk("Frame", { Size = UDim2.new(1, 0, 0, 30), LayoutOrder = n, BackgroundTransparency = 1 }, pages[5])
	local tLay = Instance.new("UIListLayout", themeBar)
	tLay.FillDirection = Enum.FillDirection.Horizontal
	tLay.Padding = UDim.new(0, 5)

	local themeOpts = {
		{ key = "auto", label = "Авто" },
		{ key = "standard", label = "Стандарт" },
		{ key = "winter", label = "Зима" },
		{ key = "halloween", label = "Хэллоуин" },
		{ key = "valentine", label = "Валентин" },
	}
	local themeBtns = {}

	local function paintThemes()
		for _, e in ipairs(themeBtns) do
			local on = (Stats.theme == e.key)
			e.btn.BackgroundColor3 = on and Color3.fromRGB(240,240,240) or Color3.fromRGB(24,25,29)
			e.btn.TextColor3 = on and Color3.fromRGB(12,12,12) or Color3.fromRGB(200,204,212)
			local st = e.btn:FindFirstChildOfClass("UIStroke")
			if st then st.Color = on and Color3.new(1,1,1) or Color3.fromRGB(60,64,72) end
		end
	end

	for _, e in ipairs(themeOpts) do
		local b = mk("TextButton", { Size = UDim2.new(0, 88, 1, 0), Text = e.label, Font = Enum.Font.GothamBold, TextSize = 9, BackgroundColor3 = Color3.fromRGB(24,25,29), TextColor3 = Color3.fromRGB(200,204,212), AutoButtonColor = false, TextTruncate = Enum.TextTruncate.AtEnd }, themeBar, 6, Color3.fromRGB(60,64,72), 1)
		click(b, function()
			pressScale(b, 0.94)
			Stats.theme = e.key
			Stats.themesUsed += 1
			saveStats()
			applyTheme()
			paintThemes()
			toast("Тема: " .. e.label, "ОФОРМЛЕНИЕ")
			checkAchievements()
		end)
		table.insert(themeBtns, { key = e.key, btn = b })
	end
	paintThemes()

	local collapseBtn = row("Сворачивать после запуска", Stats.collapseOnLaunch and "Вкл" or "Выкл", function()
		Stats.collapseOnLaunch = not Stats.collapseOnLaunch
		collapseBtn.Text = Stats.collapseOnLaunch and "Вкл" or "Выкл"
		saveStats()
		toast(Stats.collapseOnLaunch and "Автосворачивание вкл" or "Автосворачивание выкл", "НАСТРОЙКА")
	end)

	row("Синхронизация", "Отправить", function()
		local ok = syncFirebase and syncFirebase(true)
		toast(ok and "Профиль отправлен" or "Не удалось отправить", "СИНХРО")
	end)

	row("Сбросить прогресс", "Сброс", function()
		openModal("Сброс прогресса", "Достижения, рамки и статистика будут обнулены. Это не отменить.", nil, nil, function()
			Stats = defaults()
			Stats.unlocked = {}
			unlockedCount = 0
			lastHead = nil
			toastQueue = {}
			saveStats(true)
			applyTheme()
			paintThemes()
			if refreshAch then refreshAch() end
			if refreshFrames then refreshFrames() end
			if refreshProfile then refreshProfile() end
			if syncFirebase then syncFirebase(true) end
			toast("Прогресс сброшен", "СБРОС")
		end)
	end)

	row("Перезагрузить лоадер", "Reload", function()
		local ok, code = pcall(getRepoFile, "Loader.lua", true)
		if not ok then toast("Не удалось скачать лоадер", "ОШИБКА") return end
		local fn = compile(code)
		if not fn then toast("Файл битый", "ОШИБКА") return end
		saveStats(true)
		SG:Destroy()
		task.defer(fn)
	end)
end
local okS, errS = pcall(buildSettings)
if not okS then warn("[CoolHub] настройки: " .. tostring(errS)) end

--==================== Firebase ====================
local lastSync = 0
function syncFirebase(force)
	if not LP.UserId or LP.UserId == 0 then return false end
	local now = os.clock()
	if not force and now - lastSync < 10 then return false end
	lastSync = now
	local ok = httpJson(CONFIG.firebase .. "/users/" .. LP.UserId .. ".json", "PUT", {
		userId = LP.UserId,
		name = LP.DisplayName,
		points = countUnlocked() * 10 + Stats.runsTotal + math.floor(Stats.minutesTotal / 5),
		rank = getRankInfo(),
		frame = Stats.equipped,
		equipped = Stats.equipped,
		unlocked = Stats.unlocked,
		ach = countUnlocked(),
		seen = os.time(),
	})
	return ok
end

--==================== Цикл ====================
local acc, minuteAcc, airTime = 0, 0, 0

local function attachTag(ch)
	local head = ch:FindFirstChild("Head") or ch:WaitForChild("Head", 10)
	if not head or head:FindFirstChild("CoolHub_UserTag") then return end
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
	tag.Parent = head
end

bind(LP.CharacterAdded, function(ch)
	airTime = 0
	task.spawn(function() pcall(attachTag, ch) end)
end)
if LP.Character then task.spawn(function() pcall(attachTag, LP.Character) end) end
bind(SG.Destroying, function()
	local ch = LP.Character
	local head = ch and ch:FindFirstChild("Head")
	local tag = head and head:FindFirstChild("CoolHub_UserTag")
	if tag then tag:Destroy() end
end)

bind(RunService.Heartbeat, function(dt)
	local ch = LP.Character
	local hum = ch and ch:FindFirstChildOfClass("Humanoid")

	if hum then
		if hum.FloorMaterial == Enum.Material.Air then
			airTime = airTime + dt
		else
			if airTime > Stats.maxAirStreak then Stats.maxAirStreak = airTime; queueCheck() end
			airTime = 0
		end
	end

	acc += dt
	minuteAcc += dt
	if minuteAcc >= 60 then
		minuteAcc -= 60
		Stats.minutesTotal += 1
		pcall(checkAchievements)
		saveStats()
	end
	if acc >= 0.4 then
		acc = 0
		local head = activeTheme().header .. "  •  " .. countUnlocked() .. "/" .. #achList
		if head ~= lastHead then
			lastHead = head
			HeadTitle.Text = head
		end
	end
end)

task.spawn(function()
	while SG.Parent do
		local n = 0
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= LP and p:GetAttribute("CoolHub") then n += 1 end
		end
		if n > Stats.maxHubPeers then Stats.maxHubPeers = n; queueCheck() end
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

task.spawn(function()
	if Stats.equipped ~= "default" or countUnlocked() > 0 then return end
	local ok, body = httpJson(CONFIG.firebase .. "/users/" .. LP.UserId .. ".json")
	if not ok or type(body) ~= "string" then return end
	local ok2, data = pcall(function() return HttpService:JSONDecode(body) end)
	if not ok2 or type(data) ~= "table" then return end
	if type(data.unlocked) == "table" then
		for k, v in pairs(data.unlocked) do if v == true then Stats.unlocked[k] = true end end
	end
	recalcUnlocked()
	local eq = type(data.equipped) == "string" and data.equipped or (type(data.frame) == "string" and data.frame or nil)
	if eq then Stats.equipped = eq end
	saveStats()
	if refreshProfile then refreshProfile() end
	if refreshFrames then refreshFrames() end
	if refreshAch then refreshAch() end
	pcall(checkAchievements)
	toast("Рамки и прогресс восстановлены", "СИНХРО")
end)

--==================== Старт ====================
Stats.sessions += 1
saveStats()
setTab(1)
applyTheme()
checkAchievements()
toast("CoolHub загружен", "ЗАГРУЗКА")
bind(SG.Destroying, function() saveStats(true) end)
