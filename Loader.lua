--=============================================================
-- CoolHub Loader
--=============================================================
local CONFIG = {
	repo = "ilianazarov2011-ui/CoolHub",
	branch = "main",
	firebase = "https://YOUR-PROJECT-default-rtdb.firebaseio.com",
	toggleKey = Enum.KeyCode.RightShift,
	collapseOnLaunch = true,
	syncInterval = 60,
}

local TOP_INSET = 36
local BOTTOM_GAP = 36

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
local Debris = game:GetService("Debris")

local LP = Players.LocalPlayer
local compile = loadstring or load
local REQUEST_FN = (syn and syn.request) or http_request or request or (http and http.request)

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
		local ok2, res = pcall(function() return REQUEST_FN({ Url = url, Method = "GET" }) end)
		local b = ok2 and res and (res.Body or res.body)
		if looksLikeCode(b) then return b end
	end
	return nil
end

local function getRepoFile(fileName)
	local path = CONFIG.repo .. "@" .. CONFIG.branch .. "/" .. fileName
	local raw = CONFIG.repo .. "/" .. CONFIG.branch .. "/" .. fileName
	local urls = {
		"https://cdn.jsdelivr.net/gh/" .. path,
		"https://fastly.jsdelivr.net/gh/" .. path,
		"https://gcore.jsdelivr.net/gh/" .. path,
		"https://testingcf.jsdelivr.net/gh/" .. path,
		"https://raw.githubusercontent.com/" .. raw,
	}
	for _, u in ipairs(urls) do
		local body = httpGet(u)
		if body then return body end
	end
	error("Не удалось загрузить " .. fileName .. ": все зеркала недоступны")
end

--=============================================================
-- GUI-хелперы
--=============================================================
local guiParent = (type(gethui) == "function" and gethui()) or CoreGui
if not pcall(function() return guiParent.Name end) then guiParent = LP:WaitForChild("PlayerGui") end
if guiParent:FindFirstChild("CoolHub_Loader") then guiParent.CoolHub_Loader:Destroy() end

local allBtnStrokes, innerFrameGrads = {}, {}
local utilStrokes = {}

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

local function addInnerGlow(frame, col)
	local g = Instance.new("UIGradient")
	g.Rotation = 45
	g.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, col),
		ColorSequenceKeypoint.new(0.55, Color3.fromRGB(16,16,16)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(14,14,14))
	})
	g.Parent = frame
	table.insert(innerFrameGrads, g)
	return g
end

local function tw(obj, t, props, style)
	local a = TweenService:Create(obj, TweenInfo.new(t, style or Enum.EasingStyle.Quint, Enum.EasingDirection.Out), props)
	a:Play()
	return a
end

local SG = mk("ScreenGui", { Name = "CoolHub_Loader", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 999 }, guiParent)
bind(SG.Destroying, function() clearConns(charConns); clearConns(conns) end)

--=============================================================
-- Темы
--=============================================================
local Themes = {
	default = { label = "🖤 Стандарт", title = "COOLHUB // ULTIMATE LAUNCHER", inner = Color3.fromRGB(48,48,52), accent = Color3.fromRGB(245,245,245), accentText = Color3.fromRGB(10,10,10), stroke1 = Color3.fromRGB(255,255,255), stroke2 = Color3.fromRGB(255,255,255), btnNeon = Color3.fromRGB(235,235,235), particle = Color3.fromRGB(230,230,230), dir = -1, outline = Color3.fromRGB(150,150,150) },
	christmas = { label = "🎄 Зима", title = "🎄 COOLHUB // WINTER EDITION", inner = Color3.fromRGB(24,62,92), accent = Color3.fromRGB(125,220,255), accentText = Color3.fromRGB(10,16,24), stroke1 = Color3.fromRGB(255,45,65), stroke2 = Color3.fromRGB(45,235,105), btnNeon = Color3.fromRGB(115,215,255), particle = Color3.fromRGB(240,248,255), dir = 1, outline = Color3.fromRGB(130,225,255) },
	halloween = { label = "🎃 Хэллоуин", title = "🎃 COOLHUB // SPOOKY EDITION", inner = Color3.fromRGB(82,38,14), accent = Color3.fromRGB(255,140,35), accentText = Color3.fromRGB(12,10,8), stroke1 = Color3.fromRGB(165,55,255), stroke2 = Color3.fromRGB(255,125,25), btnNeon = Color3.fromRGB(255,135,35), particle = Color3.fromRGB(255,145,40), dir = -1, outline = Color3.fromRGB(255,140,35) },
	valentine = { label = "💖 Валентин", title = "💖 COOLHUB // LOVE EDITION", inner = Color3.fromRGB(85,26,56), accent = Color3.fromRGB(255,115,175), accentText = Color3.fromRGB(15,8,12), stroke1 = Color3.fromRGB(255,95,165), stroke2 = Color3.fromRGB(255,215,235), btnNeon = Color3.fromRGB(255,115,175), particle = Color3.fromRGB(255,165,205), dir = -1, outline = Color3.fromRGB(255,120,185) }
}

local function detectSeasonTheme()
	local m, d = tonumber(os.date("%m")) or 1, tonumber(os.date("%d")) or 1
	if (m == 10 and d >= 20) or (m == 11 and d <= 5) then return "halloween" end
	if m == 12 or m == 1 then return "christmas" end
	if m == 2 and d >= 10 and d <= 18 then return "valentine" end
	return "default"
end

local themeKeys, themeModeIdx = { "auto", "default", "christmas", "halloween", "valentine" }, 1
local activeTheme = Themes[detectSeasonTheme()]

--=============================================================
-- Тосты
--=============================================================
local Toast = mk("Frame", { Size = UDim2.new(0,310,0,58), Position = UDim2.new(0.5,0,0,-90), AnchorPoint = Vector2.new(0.5,0), BackgroundColor3 = Color3.fromRGB(14,14,14), Visible = false, ZIndex = 100 }, SG, 12, Color3.fromRGB(255,215,70), 1.6)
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
				s:Play(); Debris:AddItem(s, 2)
			end)
			tw(Toast, 0.35, { Position = UDim2.new(0.5, 0, 0, 16) }, Enum.EasingStyle.Back)
			task.wait(3)
			tw(Toast, 0.28, { Position = UDim2.new(0.5, 0, 0, -90) })
			task.wait(0.32)
			Toast.Visible = false
		end
		showingToast = false
	end)
end

--=============================================================
-- Окно
--=============================================================
local MiniBtn = mk("TextButton", { Size = UDim2.new(0,46,0,46), Position = UDim2.new(0,14,0.5,0), AnchorPoint = Vector2.new(0,0.5), Text = "CH", Font = Enum.Font.GothamBlack, TextSize = 15, BackgroundColor3 = Color3.fromRGB(11,11,11), TextColor3 = Color3.new(1,1,1), Visible = false }, SG, 99, activeTheme.btnNeon, 1.8, true)

local M = mk("Frame", { Size = UDim2.new(0,565,0,385), Position = UDim2.new(0.5,0,0.5,0), AnchorPoint = Vector2.new(0.5,0.5), BackgroundColor3 = Color3.fromRGB(11,11,11), ClipsDescendants = true }, SG, 14, Color3.new(1,1,1), 1.4)
local S = M:FindFirstChildOfClass("UIStroke")
local StrokeGrad = mk("UIGradient", { Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, activeTheme.stroke1),
	ColorSequenceKeypoint.new(0.38, activeTheme.stroke1),
	ColorSequenceKeypoint.new(0.5, activeTheme.stroke2),
	ColorSequenceKeypoint.new(0.62, activeTheme.stroke1),
	ColorSequenceKeypoint.new(1, activeTheme.stroke1)
}) }, S)

local function computeScale()
	local vp = viewport()
	local byH = (vp.Y - TOP_INSET - BOTTOM_GAP) / 385
	local byW = (vp.X - 24) / 565
	return math.clamp(math.min(byH, byW), 0.5, 1)
end
local baseScale = computeScale()
local UIScale = mk("UIScale", { Scale = baseScale * 0.82 }, M)
tw(UIScale, 0.45, { Scale = baseScale }, Enum.EasingStyle.Back)

local BgParticles = mk("Frame", { Size = UDim2.new(1,0,1,0), BackgroundTransparency = 1, ZIndex = 0 }, M)
local dots = {}
for _ = 1, 16 do
	local sz = math.random(2, 4)
	local d = mk("Frame", { Size = UDim2.new(0,sz,0,sz), Position = UDim2.new(math.random(),0,math.random(),0), BackgroundColor3 = activeTheme.particle, BackgroundTransparency = math.random(55,85)/100, BorderSizePixel = 0 }, BgParticles, 99)
	table.insert(dots, { obj = d, spd = math.random(8, 22) / 100 })
end

local H = mk("Frame", { Size = UDim2.new(1,0,0,46), BackgroundColor3 = Color3.fromRGB(18,18,18), BorderSizePixel = 0 }, M, 14)

local function reclamp(target, scaleRef)
	local sz, vp = target.AbsoluteSize, viewport()
	local sc = (scaleRef and scaleRef.Scale) or 1
	if sc <= 0.01 then return end
	local ap = target.AbsolutePosition
	local ax, ay = target.AnchorPoint.X, target.AnchorPoint.Y
	local nx = math.clamp(ap.X, 4, math.max(4, vp.X - sz.X - 4))
	local ny = math.clamp(ap.Y, TOP_INSET, math.max(TOP_INSET, vp.Y - sz.Y - BOTTOM_GAP))
	if nx ~= ap.X or ny ~= ap.Y then
		target.Position = UDim2.fromOffset((nx + sz.X * ax) / sc, (ny + sz.Y * ay) / sc)
	end
end

local function makeDraggable(handle, target, scaleRef)
	local dragging, dragInput, dragStart, startAbs
	bind(handle.InputBegan, function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			dragging, dragStart, startAbs = true, inp.Position, target.AbsolutePosition
			local ec
			ec = inp.Changed:Connect(function()
				if inp.UserInputState == Enum.UserInputState.End then dragging = false; ec:Disconnect() end
			end)
		end
	end)
	bind(handle.InputChanged, function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch then
			dragInput = inp
		end
	end)
	bind(UserInputService.InputChanged, function(inp)
		if inp ~= dragInput or not dragging then return end
		local d = inp.Position - dragStart
		local sz, vp = target.AbsoluteSize, viewport()
		local sc = (scaleRef and scaleRef.Scale) or 1
		if sc <= 0.01 then sc = 0.01 end
		local ax, ay = target.AnchorPoint.X, target.AnchorPoint.Y
		local nx = math.clamp(startAbs.X + d.X, 4, math.max(4, vp.X - sz.X - 4))
		local ny = math.clamp(startAbs.Y + d.Y, TOP_INSET, math.max(TOP_INSET, vp.Y - sz.Y - BOTTOM_GAP))
		target.Position = UDim2.fromOffset((nx + sz.X * ax) / sc, (ny + sz.Y * ay) / sc)
	end)
end
makeDraggable(H, M, UIScale)
makeDraggable(MiniBtn, MiniBtn)

local T = mk("TextLabel", { Size = UDim2.new(1,-105,1,0), Position = UDim2.new(0,16,0,0), Text = activeTheme.title, TextColor3 = Color3.new(1,1,1), BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Font = Enum.Font.GothamBlack, TextSize = 15 }, H)
local MinBtn = mk("TextButton", { Size = UDim2.new(0,32,0,32), Position = UDim2.new(1,-78,0,7), Text = "—", Font = Enum.Font.GothamBold, TextSize = 14, BackgroundColor3 = Color3.fromRGB(28,28,28), TextColor3 = Color3.fromRGB(245,245,245) }, H, 8, activeTheme.btnNeon, 1.2, true)
local CloseBtn = mk("TextButton", { Size = UDim2.new(0,32,0,32), Position = UDim2.new(1,-40,0,7), Text = "X", Font = Enum.Font.GothamBold, TextSize = 14, BackgroundColor3 = activeTheme.accent, TextColor3 = activeTheme.accentText }, H, 8, activeTheme.btnNeon, 1.2, true)

local function collapseToMini()
	tw(UIScale, 0.22, { Scale = 0.05 })
	task.wait(0.22)
	M.Visible, MiniBtn.Visible = false, true
end

local function expandFromMini()
	MiniBtn.Visible, M.Visible = false, true
	baseScale = computeScale()
	tw(UIScale, 0.28, { Scale = baseScale }, Enum.EasingStyle.Back)
end

local function toggleHub()
	if M.Visible then collapseToMini() else expandFromMini() end
end

bind(MinBtn.MouseButton1Click, collapseToMini)
bind(CloseBtn.MouseButton1Click, collapseToMini)
bind(MiniBtn.MouseButton1Click, expandFromMini)

bind(UserInputService.InputBegan, function(inp, gpe)
	if gpe then return end
	if inp.KeyCode == CONFIG.toggleKey then toggleHub() end
end)

bind(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"), function()
	baseScale = computeScale()
	if M.Visible then
		UIScale.Scale = baseScale
		task.defer(reclamp, M, UIScale)
	end
	task.defer(reclamp, MiniBtn)
end)

--=============================================================
-- Навигация
--=============================================================
local Sidebar = mk("Frame", { Size = UDim2.new(0,136,1,-58), Position = UDim2.new(0,10,0,52), BackgroundColor3 = Color3.fromRGB(15,15,15) }, M, 10, Color3.fromRGB(45,45,45))
mk("UIListLayout", { Padding = UDim.new(0,7), HorizontalAlignment = Enum.HorizontalAlignment.Center }, Sidebar)
mk("UIPadding", { PaddingTop = UDim.new(0,8) }, Sidebar)

local Content = mk("Frame", { Size = UDim2.new(1,-162,1,-58), Position = UDim2.new(0,152,0,52), BackgroundTransparency = 1 }, M)
local pages, navBtns, primaryButtons, currentTab = {}, {}, {}, 1

local function switchTab(idx)
	currentTab = idx
	for i, pg in ipairs(pages) do
		pg.Visible = (i == idx)
		if i == idx then pg.CanvasPosition = Vector2.zero end
	end
	for i, b in ipairs(navBtns) do
		local act = (i == idx)
		tw(b, 0.18, { BackgroundColor3 = act and activeTheme.accent or Color3.fromRGB(22,22,22) })
		b.TextColor3 = act and activeTheme.accentText or Color3.fromRGB(205,205,205)
	end
end

for i, name in ipairs({ "🎮 Все скрипты", "🛠️ Утилиты", "👤 Профиль" }) do
	local b = mk("TextButton", { Size = UDim2.new(1,-14,0,34), Text = name, Font = Enum.Font.GothamBold, TextSize = 11, BackgroundColor3 = (i == 1) and activeTheme.accent or Color3.fromRGB(22,22,22), TextColor3 = (i == 1) and activeTheme.accentText or Color3.fromRGB(205,205,205) }, Sidebar, 8, activeTheme.btnNeon, 1.2, true)
	table.insert(navBtns, b)
	local pg = mk("ScrollingFrame", { Size = UDim2.new(1,0,1,0), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = activeTheme.accent, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(0,0,0,0), Visible = (i == 1) }, Content)
	table.insert(pages, pg)
	bind(b.MouseButton1Click, function() switchTab(i) end)
end

--=============================================================
-- Статистика
--=============================================================
local saveFile = "CoolHub_SaveV2.json"
local Stats = {
	seconds = 0, runsTotal = 0, runsSfoth = 0, runsAftermath = 0,
	walkDist = 0, flyDist = 0, maxAirStreak = 0, maxIdleStreak = 0, maxHubPeers = 0,
	genRepairs = 0, maxSwordsLife = 0, maxSfothSurvive = 0, maxKillStreak = 0, hitboxMulti5 = 0,
	bestLbRank = 9999, gotFreeTool = false, nightOwl = false, friday13 = false,
	dualScript = false, holidayGuest = false, usedGojo = false, usedBigJoin = false,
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

local function saveStats()
	pcall(function()
		if writefile then writefile(saveFile, HttpService:JSONEncode(Stats)) end
	end)
end

local function applyTheme(key)
	local realKey = (key == "auto") and detectSeasonTheme() or key
	activeTheme = Themes[realKey] or Themes.default
	T.Text = activeTheme.title
	CloseBtn.BackgroundColor3, CloseBtn.TextColor3 = activeTheme.accent, activeTheme.accentText
	StrokeGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, activeTheme.stroke1),
		ColorSequenceKeypoint.new(0.38, activeTheme.stroke1),
		ColorSequenceKeypoint.new(0.5, activeTheme.stroke2),
		ColorSequenceKeypoint.new(0.62, activeTheme.stroke1),
		ColorSequenceKeypoint.new(1, activeTheme.stroke1)
	})
	for _, g in ipairs(innerFrameGrads) do
		if g and g.Parent then
			g.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, activeTheme.inner),
				ColorSequenceKeypoint.new(0.55, Color3.fromRGB(16,16,16)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(14,14,14))
			})
		end
	end
	for _, st in ipairs(allBtnStrokes) do if st and st.Parent then st.Color = activeTheme.btnNeon end end
	for _, st in ipairs(utilStrokes) do if st and st.Parent then st.Color = activeTheme.outline end end
	for _, pt in ipairs(dots) do pt.obj.BackgroundColor3 = activeTheme.particle end
	for _, pg in ipairs(pages) do pg.ScrollBarImageColor3 = activeTheme.accent end
	for _, btn in ipairs(primaryButtons) do
		if btn and btn.Parent then btn.BackgroundColor3, btn.TextColor3 = activeTheme.accent, activeTheme.accentText end
	end
	switchTab(currentTab)
end

themeModeIdx = math.clamp(Stats.themeIdx or 1, 1, #themeKeys)
applyTheme(themeKeys[themeModeIdx])

--=============================================================
-- Скрипты
--=============================================================
local scripts = {
	{ id = "sfoth", name = "Dark SFOTH", desc = "360° хитбокс, пресеты образов, авто-сбор", file = "DarkSFOTH.lua", placeIds = { 114899836055363, 487316, 1215581239 } },
	{ id = "aftermath", name = "Aftermath", desc = "ESP игроков и генераторов, авто-починка", file = "AFTERMATH.lua", placeIds = { 112900328111176, 13967662135, 14822302723, 100915453230971 } },
	{ id = "residence", name = "Residence Massacre", desc = "ESP аномалий и генераторов, авто-ремонт", file = "Residence.lua", placeIds = { 14437001043, 14896802601, 16667550979, 140260816701736, 14908286297, 124095328182831, 100255403764514 } }
}

local function isCurrentGame(item)
	for _, id in ipairs(item.placeIds or {}) do
		if game.PlaceId == id then return true end
	end
	return false
end

table.sort(scripts, function(a, b)
	local ha, hb = isCurrentGame(a), isCurrentGame(b)
	if ha ~= hb then return ha end
	return false
end)

--=============================================================
-- Модалка
--=============================================================
local ModalBg = mk("Frame", { Size = UDim2.new(1,0,1,0), BackgroundColor3 = Color3.new(0,0,0), BackgroundTransparency = 0.45, Visible = false, ZIndex = 20 }, M)
local Modal = mk("Frame", { Size = UDim2.new(0,315,0,148), Position = UDim2.new(0.5,0,0.5,0), AnchorPoint = Vector2.new(0.5,0.5), BackgroundColor3 = Color3.fromRGB(16,16,16), ZIndex = 21 }, ModalBg, 12, Color3.new(1,1,1), 1.6)
local mTitle = mk("TextLabel", { Size = UDim2.new(1,-24,0,30), Position = UDim2.new(0,12,0,10), BackgroundTransparency = 1, Text = "Запуск скрипта", TextColor3 = Color3.new(1,1,1), Font = Enum.Font.GothamBlack, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 22 }, Modal)
local mDesc = mk("TextLabel", { Size = UDim2.new(1,-24,0,46), Position = UDim2.new(0,12,0,42), BackgroundTransparency = 1, Text = "", TextColor3 = Color3.fromRGB(190,190,190), Font = Enum.Font.Gotham, TextSize = 11, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 22 }, Modal)
local btnYes = mk("TextButton", { Size = UDim2.new(0.45,0,0,34), Position = UDim2.new(0.04,0,1,-44), Text = "Запустить", Font = Enum.Font.GothamBold, TextSize = 12, BackgroundColor3 = activeTheme.accent, TextColor3 = activeTheme.accentText, ZIndex = 22 }, Modal, 8, activeTheme.btnNeon, 1.3, true)
local btnNo = mk("TextButton", { Size = UDim2.new(0.45,0,0,34), Position = UDim2.new(0.51,0,1,-44), Text = "Отмена", Font = Enum.Font.GothamBold, TextSize = 12, BackgroundColor3 = Color3.fromRGB(30,30,30), TextColor3 = Color3.new(1,1,1), ZIndex = 22 }, Modal, 8, activeTheme.btnNeon, 1.2, true)
table.insert(primaryButtons, btnYes)

local pendingAction, isLoading, sessionRan = nil, false, {}

local function closeModal()
	ModalBg.Visible = false
	pendingAction = nil
end

local function showConfirm(title, desc, yesText, cb)
	pendingAction = cb
	mTitle.Text, mDesc.Text, btnYes.Text = title, desc, yesText
	btnYes.BackgroundColor3, btnYes.TextColor3 = activeTheme.accent, activeTheme.accentText
	ModalBg.Visible = true
end

bind(btnNo.MouseButton1Click, closeModal)
bind(ModalBg.InputBegan, function(inp)
	if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
		closeModal()
	end
end)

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
mk("UIGridLayout", { CellSize = UDim2.new(0.485,0,0,126), CellPadding = UDim2.new(0.03,0,0,8) }, pages[1])
for _, item in ipairs(scripts) do
	local here = isCurrentGame(item)
	local card = mk("Frame", { BackgroundColor3 = Color3.new(1,1,1) }, pages[1], 10, here and Color3.new(1,1,1) or Color3.fromRGB(55,55,55), here and 2.2 or 1)
	if here then
		local hg = Instance.new("UIGradient", card)
		hg.Rotation = 45
		hg.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(72,72,78)),
			ColorSequenceKeypoint.new(0.55, Color3.fromRGB(22,22,25)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(16,16,18))
		})
	else
		addInnerGlow(card, activeTheme.inner)
	end
	local icon = mk("ImageLabel", { Size = UDim2.new(0,36,0,36), Position = UDim2.new(0,10,0,10), BackgroundColor3 = Color3.fromRGB(26,26,26), Image = "" }, card, 6, here and Color3.new(1,1,1) or Color3.fromRGB(65,65,65), here and 1.5 or 1)
	task.spawn(function()
		local pid = item.placeIds and item.placeIds[1]
		if not pid then return end
		local ok, info = pcall(function() return MarketplaceService:GetProductInfo(pid) end)
		if ok and info and info.IconImageAssetId and info.IconImageAssetId > 0 then
			icon.Image = "rbxassetid://" .. tostring(info.IconImageAssetId)
		else
			icon.Image = "rbxthumb://type=GameIcon&id=" .. tostring(pid) .. "&w=150&h=150"
		end
	end)
	mk("TextLabel", { Size = UDim2.new(1,-62,0,30), Position = UDim2.new(0,52,0,10), BackgroundTransparency = 1, Text = item.name .. (here and " [ЗДЕСЬ]" or ""), TextColor3 = Color3.new(1,1,1), Font = Enum.Font.GothamBlack, TextSize = 10.5, TextWrapped = true, TextTruncate = Enum.TextTruncate.AtEnd, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top }, card)
	mk("TextLabel", { Size = UDim2.new(1,-20,0,30), Position = UDim2.new(0,10,0,46), BackgroundTransparency = 1, Text = item.desc, TextColor3 = here and Color3.fromRGB(225,225,230) or Color3.fromRGB(165,165,165), Font = Enum.Font.Gotham, TextSize = 9, TextWrapped = true, TextTruncate = Enum.TextTruncate.AtEnd, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top }, card)
	local b = mk("TextButton", { Size = UDim2.new(1,-20,0,26), Position = UDim2.new(0,10,1,-32), Text = "Старт", Font = Enum.Font.GothamBold, TextSize = 10, BackgroundColor3 = activeTheme.accent, TextColor3 = activeTheme.accentText }, card, 7, activeTheme.btnNeon, 1.3, true)
	table.insert(primaryButtons, b)
	bind(b.MouseButton1Click, function()
		showConfirm("Запуск: " .. item.name, "Вы действительно хотите запустить этот скрипт?", "Запустить", function() launchScript(item) end)
	end)
end

--=============================================================
-- Утилиты
--=============================================================
mk("UIListLayout", { Padding = UDim.new(0,7) }, pages[2])
local function addUtilBtn(text, cb)
	local b = mk("TextButton", { Size = UDim2.new(1,-6,0,36), BackgroundColor3 = Color3.fromRGB(18,18,18), TextColor3 = Color3.new(1,1,1), Font = Enum.Font.GothamSemibold, TextSize = 10.5, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = text }, pages[2], 8, activeTheme.outline, 1.3)
	mk("UIPadding", { PaddingLeft = UDim.new(0,12), PaddingRight = UDim.new(0,12) }, b)
	local st = b:FindFirstChildOfClass("UIStroke")
	if st then table.insert(utilStrokes, st) end
	bind(b.MouseButton1Click, function()
		Stats.utilClicks += 1
		saveStats()
		cb(b)
	end)
	return b
end

addUtilBtn("Anti-AFK: " .. (Stats.antiAfk and "ВКЛ" or "ВЫКЛ"), function(b)
	Stats.antiAfk = not Stats.antiAfk
	b.Text = "Anti-AFK: " .. (Stats.antiAfk and "ВКЛ" or "ВЫКЛ")
	saveStats()
end)

local function themeLabelText()
	local k = themeKeys[themeModeIdx]
	if k == "auto" then return "Авто (" .. activeTheme.label .. ")" end
	return Themes[k].label
end

addUtilBtn("🎨 Тема оформления: " .. themeLabelText(), function(b)
	themeModeIdx = (themeModeIdx % #themeKeys) + 1
	Stats.themeIdx = themeModeIdx
	Stats.themeChanges += 1
	applyTheme(themeKeys[themeModeIdx])
	b.Text = "🎨 Тема оформления: " .. themeLabelText()
	saveStats()
end)

local fpsBoostOn = false
addUtilBtn("⚡ FPS Booster: ВЫКЛ", function(b)
	fpsBoostOn = not fpsBoostOn
	b.Text = "⚡ FPS Booster: " .. (fpsBoostOn and "ВКЛ" or "ВЫКЛ")
	Lighting.GlobalShadows = not fpsBoostOn
	for _, v in ipairs(Lighting:GetChildren()) do
		if v:IsA("PostEffect") then v.Enabled = not fpsBoostOn end
	end
	for _, d in ipairs(workspace:GetDescendants()) do
		if d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("Smoke") then d.Enabled = not fpsBoostOn end
	end
end)

addUtilBtn("🔓 Разблокировать камеру (Zoom 400)", function(b)
	LP.CameraMaxZoomDistance = 400
	LP.CameraMinZoomDistance = 0.5
	b.Text = "🔓 Камера разблокирована (Zoom 400)!"
end)

addUtilBtn("🧹 Очистить зависшие окна хаба", function(b)
	for _, nm in ipairs({ "CoolHub_SFOTH", "CoolHub_Aftermath", "CoolHub_Residence" }) do
		if guiParent:FindFirstChild(nm) then guiParent[nm]:Destroy() end
	end
	b.Text = "🧹 Окна скриптов очищены!"
end)

addUtilBtn("📡 Сигнал CoolHub: " .. (Stats.beacon and "ВКЛ" or "ВЫКЛ"), function(b)
	Stats.beacon = not Stats.beacon
	b.Text = "📡 Сигнал CoolHub: " .. (Stats.beacon and "ВКЛ" or "ВЫКЛ")
	saveStats()
	if Stats.beacon then
		local c = LP.Character
		local hrp = c and c:FindFirstChild("HumanoidRootPart")
		if hrp and not hrp:FindFirstChild("CoolHub_UserTag") then
			mk("BoolValue", { Name = "CoolHub_UserTag", Value = true }, hrp)
		end
	end
end)

addUtilBtn("🔄 Перезагрузить лаунчер (GitHub)", function(b)
	b.Text = "Обновление..."
	saveStats()
	task.spawn(function()
		local ok, code = pcall(function() return getRepoFile("Loader.lua") end)
		local fn = ok and type(code) == "string" and compile(code)
		if fn then
			SG:Destroy()
			fn()
			return
		end
		if b.Parent then
			b.Text = "Ошибка загрузки!"
			task.wait(1.5)
			if b.Parent then b.Text = "🔄 Перезагрузить лаунчер (GitHub)" end
		end
	end)
end)

addUtilBtn("🔁 Перезайти на сервер (Rejoin)", function()
	saveStats()
	TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LP)
end)

addUtilBtn("🌐 Сменить сервер (Server Hop)", function()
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

addUtilBtn("🔍 Умный дамп карты в буфер", function(b)
	Stats.dumpsMade += 1
	saveStats()
	local junk = { MeshPart = true, Part = true, WedgePart = true, TrussPart = true, UnionOperation = true, CornerWedgePart = true, Texture = true, Decal = true, Weld = true, WeldConstraint = true, Motor6D = true, Attachment = true, SpecialMesh = true, BlockMesh = true, CylinderMesh = true, Sound = true, PointLight = true, SpotLight = true, SurfaceLight = true, ParticleEmitter = true, Beam = true, Trail = true, Script = true, LocalScript = true, ModuleScript = true, TouchTransmitter = true }
	local trash = { "tree", "pine", "bush", "grass", "rock", "stone", "leaf", "leaves", "cloud", "fence", "plank", "wall", "roof", "pillar", "terrain", "foliage", "snow", "icicle", "cobweb" }
	local out = { "=== COOLHUB SMART DUMP (" .. game.PlaceId .. ") ===" }
	local function isTrash(n)
		local lw = string.lower(n)
		for _, w in ipairs(trash) do if string.find(lw, w, 1, true) then return true end end
		return false
	end
	local function scan(inst, dep, lim)
		if dep > lim then return end
		local seen = {}
		for _, ch in ipairs(inst:GetChildren()) do
			if not junk[ch.ClassName] and not isTrash(ch.Name) then
				seen[ch.Name] = (seen[ch.Name] or 0) + 1
				if seen[ch.Name] <= 3 then
					local extra = ch:IsA("ValueBase") and (" = " .. tostring(ch.Value)) or ""
					table.insert(out, string.rep("  ", dep) .. ch.Name .. " [" .. ch.ClassName .. "]" .. extra)
					if #ch:GetChildren() > 0 then scan(ch, dep + 1, lim) end
				elseif seen[ch.Name] == 4 then
					table.insert(out, string.rep("  ", dep) .. "... (и ещё копии: " .. ch.Name .. ")")
				end
			end
		end
	end
	table.insert(out, "\n--- WORKSPACE ---"); scan(workspace, 0, 3)
	table.insert(out, "\n--- REPLICATED STORAGE ---"); scan(ReplicatedStorage, 0, 3)
	table.insert(out, "\n--- PLAYER GUI ---")
	if LP:FindFirstChild("PlayerGui") then scan(LP.PlayerGui, 0, 3) end
	local res = table.concat(out, "\n")
	if setclipboard then
		setclipboard(res)
		b.Text = "✅ Умный дамп скопирован (" .. #out .. " строк)!"
	else
		print(res)
		b.Text = "✅ Дамп выведен в консоль F9!"
	end
end)

addUtilBtn("🗑️ Сбросить всю статистику", function()
	showConfirm("Сброс статистики", "Все достижения, время и настройки профиля будут обнулены. Продолжить?", "Сбросить", function()
		local frame = Stats.selectedFrame
		for k, v in pairs(Stats) do
			if type(v) == "number" then Stats[k] = 0 elseif type(v) == "boolean" then Stats[k] = false end
		end
		Stats.unlocked = {}
		Stats.antiAfk = true
		Stats.selectedFrame = frame
		Stats.bestLbRank = 9999
		saveStats()
		checkAchievements()
	end)
end)

addUtilBtn("❌ Выйти из хаба", function()
	saveStats()
	SG:Destroy()
end)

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
	{ key = "plat", name = "👑 АБСОЛЮТНАЯ ПЛАТИНА", desc = "Открыть все остальные достижения хаба", goal = 86, stat = "achCount" }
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

local function rankProgress(sec)
	local r = getRankInfo(sec)
	if r.max == math.huge then return 1 end
	return math.clamp((sec - r.min) / (r.max - r.min), 0, 1)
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

local function achProgress(a)
	if a.stat == "achCount" then return countUnlocked() / a.goal end
	local cur = getAchCur(a)
	if a.inv then
		if cur <= 0 or cur >= 9999 then return 0 end
		return math.clamp(a.goal / cur, 0, 1)
	end
	return math.clamp(cur / a.goal, 0, 1)
end

local function checkAchievements()
	local changed = false
	for _, a in ipairs(achList) do
		if not Stats.unlocked[a.key] then
			local cur = getAchCur(a)
			local done = a.inv and (cur <= a.goal and cur > 0 and cur < 9999) or (cur >= a.goal)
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
	if type(Stats[key]) == "number" then
		Stats[key] += (val or 1)
	elseif type(Stats[key]) == "boolean" then
		Stats[key] = true
	end
	checkAchievements()
end

_G.CoolHub_SetMax = function(key, val)
	if type(Stats[key]) == "number" and (val or 0) > Stats[key] then
		Stats[key] = val
		checkAchievements()
	end
end

--=============================================================
-- Профиль
--=============================================================
local ProfileFrames = {
	{ id = "default", name = "⚪ Стандарт", tag = "", c1 = Color3.fromRGB(240,240,240), c2 = Color3.fromRGB(130,130,130), thick = 2, check = function() return true end },
	{ id = "rookie", name = "🌱 Росток (15 мин)", tag = "[🌱 РОСТОК]", c1 = Color3.fromRGB(95,235,140), c2 = Color3.fromRGB(35,145,80), thick = 2.4, check = function() return Stats.unlocked.t15m == true end },
	{ id = "regular", name = "⚡ Постоялец (1 час)", tag = "[⚡ ПОСТОЯЛЕЦ]", c1 = Color3.fromRGB(80,210,255), c2 = Color3.fromRGB(30,115,220), thick = 2.6, check = function() return Stats.unlocked.t1h == true end },
	{ id = "veteran", name = "🔥 Ветеран (12 часов)", tag = "[🔥 ВЕТЕРАН]", c1 = Color3.fromRGB(255,155,45), c2 = Color3.fromRGB(215,50,35), thick = 2.8, sparks = true, check = function() return Stats.unlocked.t12h == true end },
	{ id = "master", name = "💎 Мастер (50 часов)", tag = "[💎 МАСТЕР]", c1 = Color3.fromRGB(195,90,255), c2 = Color3.fromRGB(95,45,210), thick = 3.0, sparks = true, check = function() return Stats.unlocked.t50h == true end },
	{ id = "frost", name = "❄️ Ледяной Кристалл", tag = "[❄️ МОРОЗ]", c1 = Color3.fromRGB(185,245,255), c2 = Color3.fromRGB(65,165,255), thick = 3.0, sparks = true, check = function() return Stats.unlocked.holiday == true end },
	{ id = "love", name = "💖 Амур", tag = "[💖 LOVE]", c1 = Color3.fromRGB(255,120,185), c2 = Color3.fromRGB(220,35,95), thick = 3.0, sparks = true, check = function() return Stats.unlocked.holiday == true end },
	{ id = "berserk", name = "🔥 Берсерк (10 киллов)", tag = "[🔥 БЕРСЕРК]", c1 = Color3.fromRGB(255,75,45), c2 = Color3.fromRGB(130,15,15), thick = 3.0, sparks = true, check = function() return Stats.unlocked.ks10 == true end },
	{ id = "spartan", name = "🛡️ Спартанец (15 мин)", tag = "[🛡️ СПАРТА]", c1 = Color3.fromRGB(255,205,75), c2 = Color3.fromRGB(165,105,25), thick = 2.8, check = function() return Stats.unlocked.spartan == true end },
	{ id = "hitbox", name = "🌀 Мастер Хитбокса", tag = "[🌀 ХИТБОКС]", c1 = Color3.fromRGB(55,245,215), c2 = Color3.fromRGB(125,65,255), thick = 3.0, sparks = true, check = function() return Stats.unlocked.hb5 == true end },
	{ id = "gen", name = "⚡ Генераторин (10 рем.)", tag = "[⚡ ТОК]", c1 = Color3.fromRGB(255,235,65), c2 = Color3.fromRGB(45,165,255), thick = 2.8, check = function() return Stats.unlocked.gen10 == true end },
	{ id = "eng", name = "🏭 Главный Энергетик", tag = "[🏭 ЭНЕРГИЯ]", c1 = Color3.fromRGB(70,255,165), c2 = Color3.fromRGB(20,145,95), thick = 3.0, sparks = true, check = function() return Stats.unlocked.gen100 == true end },
	{ id = "gojo", name = "🤞 Nah, I'd win (Годжо)", tag = "[🤞 БЕСКОНЕЧНОСТЬ]", c1 = Color3.fromRGB(125,240,255), c2 = Color3.fromRGB(40,85,255), thick = 3.2, sparks = true, fx = "gojo", check = function() return Stats.unlocked.nahwin == true or Stats.unlocked.gojo == true end },
	{ id = "bigjoin", name = "👑 BigJoinRU (Легенда)", tag = "[👑 BIGJOINRU]", c1 = Color3.fromRGB(255,225,85), c2 = Color3.fromRGB(255,50,75), thick = 3.4, sparks = true, check = function() return Stats.unlocked.bigjoin == true or LP.Name == "BigJoinRU" end },
	{ id = "hakari", name = "🎰 Джекпот Хакари", tag = "[🎰 777 JACKPOT]", c1 = Color3.fromRGB(45,255,125), c2 = Color3.fromRGB(255,215,50), thick = 3.2, sparks = true, fx = "hakari", check = function() return Stats.unlocked.ludoman == true end },
	{ id = "top3", name = "🥉 Подиум Лидерборда", tag = "[🥉 ТОП-3]", c1 = Color3.fromRGB(255,195,90), c2 = Color3.fromRGB(195,115,45), thick = 3.0, check = function() return Stats.unlocked.top3 == true end },
	{ id = "top1", name = "🥇 Король Лидерборда", tag = "[🥇 ТОП-1]", c1 = Color3.fromRGB(255,235,85), c2 = Color3.fromRGB(255,155,20), thick = 3.4, sparks = true, fx = "top1", check = function() return Stats.unlocked.top1 == true end },
	{ id = "chair", name = "👑 Абсолютный Стул", tag = "[👑 АБСОЛЮТНЫЙ СТУЛ]", c1 = Color3.fromRGB(255,230,75), c2 = Color3.fromRGB(255,120,25), thick = 3.4, sparks = true, check = function() return Stats.unlocked.chair == true end },
	{ id = "platinum", name = "💎 АБСОЛЮТНАЯ ПЛАТИНА", tag = "[💎 ПЛАТИНА]", c1 = Color3.fromRGB(220,250,255), c2 = Color3.fromRGB(255,210,115), thick = 3.5, sparks = true, fx = "platinum", check = function() return Stats.unlocked.plat == true end }
}

local function getFrameById(id)
	for _, fr in ipairs(ProfileFrames) do
		if fr.id == id then return fr end
	end
	return ProfileFrames[1]
end

mk("UIListLayout", { Padding = UDim.new(0,8) }, pages[3])
local PCard = mk("Frame", { Size = UDim2.new(1,-6,0,96), BackgroundColor3 = Color3.fromRGB(18,18,18) }, pages[3], 10, Color3.fromRGB(50,50,50))
local AvHolder = mk("Frame", { Size = UDim2.new(0,66,0,66), Position = UDim2.new(0,12,0.5,-33), BackgroundColor3 = Color3.fromRGB(28,28,28) }, PCard, 99, Color3.fromRGB(240,240,240), 2.4)
local avStroke = AvHolder:FindFirstChildOfClass("UIStroke")
local avGrad = mk("UIGradient", { Color = ColorSequence.new(Color3.fromRGB(240,240,240), Color3.fromRGB(130,130,130)) }, avStroke)
local SparkBox = mk("Frame", { Size = UDim2.new(1,22,1,22), Position = UDim2.new(0,-11,0,-11), BackgroundTransparency = 1, ZIndex = 4 }, AvHolder)
local AuraBox = mk("Frame", { Size = UDim2.new(1,26,1,26), Position = UDim2.new(0,-13,0,-13), BackgroundTransparency = 1, Visible = false, ZIndex = 1 }, AvHolder, 99)
local AuraStroke = mk("UIStroke", { Thickness = 2, Transparency = 0.15 }, AuraBox)
local AuraGrad = mk("UIGradient", { Rotation = 0, Color = ColorSequence.new(Color3.fromRGB(125,240,255), Color3.fromRGB(40,85,255)) }, AuraStroke)
mk("ImageLabel", { Size = UDim2.new(1,0,1,0), BackgroundTransparency = 1, Image = "rbxthumb://type=AvatarHeadShot&id=" .. LP.UserId .. "&w=150&h=150", ZIndex = 2 }, AvHolder, 99)

local FX = {
	gojo = {
		seq = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(125,240,255)),
			ColorSequenceKeypoint.new(0.5, Color3.fromRGB(40,85,255)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(125,240,255))
		}),
		spin = 260, ripple = 2.2, sparkRate = 0.3
	},
	hakari = {
		seq = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(45,255,125)),
			ColorSequenceKeypoint.new(0.33, Color3.fromRGB(255,215,50)),
			ColorSequenceKeypoint.new(0.66, Color3.fromRGB(255,255,255)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(45,255,125))
		}),
		spin = 720, labelEvery = 3, sparkRate = 0.24
	},
	top1 = {
		seq = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255,235,85)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255,155,20))
		}),
		spin = 40, pulse = true, sparkRate = 0.14
	},
	platinum = {
		seq = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255,90,90)),
			ColorSequenceKeypoint.new(0.2, Color3.fromRGB(255,215,120)),
			ColorSequenceKeypoint.new(0.4, Color3.fromRGB(140,255,160)),
			ColorSequenceKeypoint.new(0.6, Color3.fromRGB(140,220,255)),
			ColorSequenceKeypoint.new(0.8, Color3.fromRGB(220,160,255)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255,90,90))
		}),
		spin = 200, sparkRate = 0.12
	}
}

local fxSpawned = {}

local function spawnRipple()
	local r = mk("Frame", { Size = UDim2.new(1,0,1,0), Position = UDim2.new(0.5,0,0.5,0), AnchorPoint = Vector2.new(0.5,0.5), BackgroundTransparency = 1, ZIndex = 3 }, AvHolder, 99)
	table.insert(fxSpawned, r)
	local st = mk("UIStroke", { Thickness = 2, Color = Color3.fromRGB(150,240,255), Transparency = 0.1 }, r)
	tw(r, 0.9, { Size = UDim2.new(1.9,0,1.9,0) })
	tw(st, 0.9, { Transparency = 1 })
	Debris:AddItem(r, 1)
end

local function spawnJackpot()
	local l = mk("TextLabel", { Size = UDim2.new(1,0,0,14), Position = UDim2.new(0,0,1,2), BackgroundTransparency = 1, Text = "777", TextColor3 = Color3.fromRGB(255,215,70), Font = Enum.Font.GothamBlack, TextSize = 11, TextStrokeTransparency = 0.4, ZIndex = 6 }, AvHolder)
	table.insert(fxSpawned, l)
	tw(l, 0.7, { Position = UDim2.new(0,0,1,14), TextTransparency = 1 })
	Debris:AddItem(l, 0.8)
end

local nameLbl = mk("TextLabel", { Size = UDim2.new(1,-92,0,22), Position = UDim2.new(0,88,0,10), BackgroundTransparency = 1, Text = LP.DisplayName, TextColor3 = Color3.new(1,1,1), Font = Enum.Font.GothamBlack, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, PCard)
local rankLbl = mk("TextLabel", { Size = UDim2.new(1,-92,0,18), Position = UDim2.new(0,88,0,34), BackgroundTransparency = 1, Text = "🌱 Новичок | Ур. 1", TextColor3 = Color3.fromRGB(165,165,165), Font = Enum.Font.GothamBold, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left }, PCard)
local timeLbl = mk("TextLabel", { Size = UDim2.new(1,-92,0,16), Position = UDim2.new(0,88,0,54), BackgroundTransparency = 1, Text = "Время: 0ч 0м | Запусков: 0", TextColor3 = Color3.fromRGB(185,185,185), Font = Enum.Font.Gotham, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left }, PCard)
local barBg = mk("Frame", { Size = UDim2.new(1,-96,0,6), Position = UDim2.new(0,88,0,76), BackgroundColor3 = Color3.fromRGB(35,35,35), BorderSizePixel = 0 }, PCard, 99)
local barFill = mk("Frame", { Size = UDim2.new(0.02,0,1,0), BackgroundColor3 = activeTheme.accent, BorderSizePixel = 0 }, barBg, 99)

local curFrameObj = getFrameById(Stats.selectedFrame)
local function applyAvatarFrameUI()
	curFrameObj = getFrameById(Stats.selectedFrame)
	avStroke.Thickness = curFrameObj.thick
	avGrad.Color = ColorSequence.new(curFrameObj.c1, curFrameObj.c2)
	nameLbl.Text = (curFrameObj.tag ~= "" and (curFrameObj.tag .. " ") or "") .. LP.DisplayName
	SparkBox.Visible = (curFrameObj.sparks == true)
	local cfg = curFrameObj.fx and FX[curFrameObj.fx]
	AuraBox.Visible = cfg ~= nil
	if cfg then
		AuraGrad.Color = cfg.seq
		AuraGrad.Rotation = 0
		AuraStroke.Transparency = 0.15
		AuraStroke.Thickness = 2
		fxAcc = 0
	else
		for _, o in ipairs(fxSpawned) do if o.Parent then o:Destroy() end end
		table.clear(fxSpawned)
	end
end
applyAvatarFrameUI()

local btnRow = mk("Frame", { Size = UDim2.new(1,-6,0,32), BackgroundTransparency = 1 }, pages[3])
local bFramePick = mk("TextButton", { Size = UDim2.new(0.485,0,1,0), BackgroundColor3 = Color3.fromRGB(22,22,22), TextColor3 = Color3.new(1,1,1), Font = Enum.Font.GothamBold, TextSize = 11, Text = "🖼️ Рамки (" .. #ProfileFrames .. ")" }, btnRow, 8, activeTheme.btnNeon, 1.2, true)
local bLeaderboard = mk("TextButton", { Size = UDim2.new(0.485,0,1,0), Position = UDim2.new(0.515,0,0,0), BackgroundColor3 = activeTheme.accent, TextColor3 = activeTheme.accentText, Font = Enum.Font.GothamBold, TextSize = 11, Text = "🏆 Лидерборд" }, btnRow, 8, activeTheme.btnNeon, 1.2, true)
table.insert(primaryButtons, bLeaderboard)

local FrameOverlay = mk("Frame", { Size = UDim2.new(1,0,1,0), BackgroundColor3 = Color3.new(0,0,0), BackgroundTransparency = 0.4, Visible = false, ZIndex = 30 }, M)
local FrameWin = mk("Frame", { Size = UDim2.new(0,360,0,295), Position = UDim2.new(0.5,0,0.5,0), AnchorPoint = Vector2.new(0.5,0.5), BackgroundColor3 = Color3.fromRGB(14,14,14), ZIndex = 31 }, FrameOverlay, 12, Color3.new(1,1,1), 1.5)
mk("TextLabel", { Size = UDim2.new(1,-44,0,34), Position = UDim2.new(0,12,0,0), BackgroundTransparency = 1, Text = "🖼️ ВЫБОР РАМКИ АВАТАРКИ", TextColor3 = Color3.new(1,1,1), Font = Enum.Font.GothamBlack, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 32 }, FrameWin)
local frClose = mk("TextButton", { Size = UDim2.new(0,26,0,26), Position = UDim2.new(1,-32,0,4), Text = "X", Font = Enum.Font.GothamBold, TextSize = 12, BackgroundColor3 = Color3.fromRGB(240,240,240), TextColor3 = Color3.fromRGB(12,12,12), ZIndex = 32 }, FrameWin, 7)
bind(frClose.MouseButton1Click, function() FrameOverlay.Visible = false end)
local FrScroll = mk("ScrollingFrame", { Size = UDim2.new(1,-16,1,-42), Position = UDim2.new(0,8,0,38), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(0,0,0,0), ZIndex = 32 }, FrameWin)
mk("UIListLayout", { Padding = UDim.new(0,5) }, FrScroll)

bind(bFramePick.MouseButton1Click, function()
	for _, ch in ipairs(FrScroll:GetChildren()) do
		if ch:IsA("TextButton") then ch:Destroy() end
	end
	for _, fr in ipairs(ProfileFrames) do
		local ok = fr.check()
		local act = (Stats.selectedFrame == fr.id)
		local b = mk("TextButton", {
			Size = UDim2.new(1,-4,0,32),
			BackgroundColor3 = act and Color3.fromRGB(30,42,30) or Color3.fromRGB(20,20,20),
			TextColor3 = ok and Color3.new(1,1,1) or Color3.fromRGB(120,120,120),
			Font = Enum.Font.GothamBold, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 33,
			Text = "   " .. fr.name .. (act and " [ВЫБРАНО]" or (ok and "" or " [ЗАКРЫТО]"))
		}, FrScroll, 7, ok and fr.c1 or Color3.fromRGB(45,45,45), act and 1.8 or 1.2)
		bind(b.MouseButton1Click, function()
			if not ok then return end
			Stats.selectedFrame = fr.id
			applyAvatarFrameUI()
			saveStats()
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
mk("TextLabel", { Size = UDim2.new(1,-44,0,34), Position = UDim2.new(0,12,0,0), BackgroundTransparency = 1, Text = "🏆 ГЛОБАЛЬНЫЙ ЛИДЕРБОРД COOLHUB", TextColor3 = Color3.new(1,1,1), Font = Enum.Font.GothamBlack, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 32 }, LbWin)
local lbClose = mk("TextButton", { Size = UDim2.new(0,26,0,26), Position = UDim2.new(1,-32,0,4), Text = "X", Font = Enum.Font.GothamBold, TextSize = 12, BackgroundColor3 = Color3.fromRGB(240,240,240), TextColor3 = Color3.fromRGB(12,12,12), ZIndex = 32 }, LbWin, 7)
bind(lbClose.MouseButton1Click, function() LbOverlay.Visible = false end)
local LbScroll = mk("ScrollingFrame", { Size = UDim2.new(1,-16,1,-42), Position = UDim2.new(0,8,0,38), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(0,0,0,0), ZIndex = 32 }, LbWin)
mk("UIListLayout", { Padding = UDim.new(0,5) }, LbScroll)

local cloudReady, isFetchingLb, lastPayload = false, false, ""

local function httpGetJson(url)
	if REQUEST_FN then
		local ok, res = pcall(function() return REQUEST_FN({ Url = url, Method = "GET" }) end)
		if ok and res and res.Body and (not res.StatusCode or res.StatusCode < 400) then return res.Body end
	end
	local ok2, body = pcall(function() return game:HttpGet(url) end)
	if ok2 and type(body) == "string" and #body > 0 then return body end
	return nil
end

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
		checkAchievements()
		applyAvatarFrameUI()
		saveStats()
	end
	return true
end

local function syncFirebase()
	if not REQUEST_FN then return end
	if not cloudReady then restoreFromFirebase() end
	local rInfo, lvl = getRankInfo(Stats.seconds)
	local payload = HttpService:JSONEncode({
		userId = LP.UserId, name = LP.Name, rank = rInfo.name, lvl = lvl,
		seconds = math.floor(Stats.seconds), achs = countUnlocked(),
		frame = Stats.selectedFrame, fullStats = Stats, updatedAt = os.time()
	})
	if payload == lastPayload then return end
	local ok, res = pcall(function()
		return REQUEST_FN({
			Url = string.format("%s/users/%d.json", CONFIG.firebase, LP.UserId),
			Method = "PATCH",
			Headers = { ["Content-Type"] = "application/json" },
			Body = payload
		})
	end)
	if ok and res and (not res.StatusCode or res.StatusCode < 400) then
		cloudReady = true
		lastPayload = payload
	end
end

local function clearLb()
	for _, ch in ipairs(LbScroll:GetChildren()) do
		if ch:IsA("Frame") or ch:IsA("TextLabel") then ch:Destroy() end
	end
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
		syncFirebase()
		local raw = httpGetJson(CONFIG.firebase .. "/users.json")
		if not LbOverlay.Visible then isFetchingLb = false; return end
		if not raw then
			msgLb("Нет доступа к Firebase (проверьте DNS/VPN или правила базы Realtime Database).")
			isFetchingLb = false
			return
		end
		local dOk, map = pcall(function() return HttpService:JSONDecode(raw) end)
		if not dOk or type(map) ~= "table" then
			msgLb("Список игроков пуст.")
			isFetchingLb = false
			return
		end
		local list = {}
		for _, u in pairs(map) do
			if type(u) == "table" and u.name then table.insert(list, u) end
		end
		table.sort(list, function(a, b) return (a.seconds or 0) > (b.seconds or 0) end)
		for idx, u in ipairs(list) do
			if u.userId == LP.UserId and idx < Stats.bestLbRank then
				Stats.bestLbRank = idx
				checkAchievements()
				saveStats()
			end
		end
		clearLb()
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

--=============================================================
-- Список достижений
--=============================================================
local achHead = mk("TextLabel", { Size = UDim2.new(1,-6,0,22), BackgroundTransparency = 1, Text = "ДОСТИЖЕНИЯ (" .. countUnlocked() .. "/" .. #achList .. ")", TextColor3 = Color3.new(1,1,1), Font = Enum.Font.GothamBlack, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left }, pages[3])
local achCards = {}
for _, a in ipairs(achList) do
	local box = mk("Frame", { Size = UDim2.new(1,-6,0,46), BackgroundColor3 = Color3.fromRGB(18,18,18) }, pages[3], 8, Color3.fromRGB(45,45,45))
	local t1 = mk("TextLabel", { Size = UDim2.new(1,-70,0,18), Position = UDim2.new(0,10,0,5), BackgroundTransparency = 1, Text = a.name, TextColor3 = Color3.fromRGB(165,165,165), Font = Enum.Font.GothamBold, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, box)
	mk("TextLabel", { Size = UDim2.new(1,-70,0,16), Position = UDim2.new(0,10,0,24), BackgroundTransparency = 1, Text = a.desc, TextColor3 = Color3.fromRGB(130,130,130), Font = Enum.Font.Gotham, TextSize = 9, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, box)
	local st = mk("TextLabel", { Size = UDim2.new(0,56,0,20), Position = UDim2.new(1,-64,0.5,-10), BackgroundTransparency = 1, Text = "0%", TextColor3 = Color3.fromRGB(150,150,150), Font = Enum.Font.GothamBlack, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Right }, box)
	table.insert(achCards, { a = a, t1 = t1, st = st })
end

--=============================================================
-- Хоткеи оверлеев
--=============================================================
bind(UserInputService.InputBegan, function(inp, gpe)
	if gpe then return end
	if inp.KeyCode == Enum.KeyCode.Escape then
		if ModalBg.Visible then
			closeModal()
		elseif FrameOverlay.Visible then
			FrameOverlay.Visible = false
		elseif LbOverlay.Visible then
			LbOverlay.Visible = false
		end
	elseif inp.KeyCode == Enum.KeyCode.Return and ModalBg.Visible and not isLoading then
		btnYes:FireClick()
	end
end)

--=============================================================
-- Цикл
--=============================================================
bind(LP.Idled, function()
	if Stats.antiAfk then
		VirtualUser:CaptureController()
		VirtualUser:ClickButton2(Vector2.new())
	end
end)

local lastPos, airTime, idleTime, sfothAlive = nil, 0, 0, 0
local uiAcc, saveAcc, fbAcc, sparkAcc = 0, 0, 0, 0
local fxAcc = 0

task.spawn(function()
	restoreFromFirebase()
	syncFirebase()
end)

bind(RunService.Heartbeat, function(dt)
	local ok, err = pcall(function()
		Stats.seconds += dt
		uiAcc += dt; saveAcc += dt; fbAcc += dt; sparkAcc += dt
		StrokeGrad.Rotation = (StrokeGrad.Rotation + dt * 18) % 360
		avGrad.Rotation = (avGrad.Rotation + dt * 110) % 360

		local pulse = 0.45 + 0.22 * math.sin(Stats.seconds * 2.2)
		for _, st in ipairs(utilStrokes) do st.Transparency = pulse end

		local fx = curFrameObj.fx
		if fx then
			local cfg = FX[fx]
			AuraGrad.Rotation = (AuraGrad.Rotation + dt * cfg.spin) % 360
			if cfg.pulse then
				local p = 0.5 + 0.5 * math.sin(Stats.seconds * 4)
				AuraStroke.Transparency = 0.05 + 0.35 * (1 - p)
				AuraStroke.Thickness = 2 + 1.6 * p
			else
				AuraStroke.Transparency = 0.15 + 0.25 * (0.5 + 0.5 * math.sin(Stats.seconds * 2.4))
			end
			fxAcc += dt
			if cfg.ripple and fxAcc >= cfg.ripple then fxAcc = 0; spawnRipple() end
			if cfg.labelEvery and fxAcc >= cfg.labelEvery then fxAcc = 0; spawnJackpot() end
		end

		if SparkBox.Visible and fx and sparkAcc >= FX[fx].sparkRate then
			sparkAcc = 0
			local sp = mk("Frame", { Size = UDim2.new(0,4,0,4), Position = UDim2.new(math.random(),0,math.random(),0), BackgroundColor3 = (math.random(1,2) == 1) and curFrameObj.c1 or curFrameObj.c2, BorderSizePixel = 0, ZIndex = 5 }, SparkBox, 99)
			tw(sp, 0.55, { Position = UDim2.new(sp.Position.X.Scale, 0, sp.Position.Y.Scale - 0.28, 0), BackgroundTransparency = 1 })
			Debris:AddItem(sp, 0.6)
		end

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
				if d > 0.05 and d < 120 then
					idleTime = 0
					if hum.FloorMaterial == Enum.Material.Air then Stats.flyDist += d else Stats.walkDist += d end
				elseif d <= 0.05 then
					idleTime += dt
					_G.CoolHub_SetMax("maxIdleStreak", idleTime)
				end
			end
			lastPos = hrp.Position
			if hum.FloorMaterial == Enum.Material.Air then
				airTime += dt
				_G.CoolHub_SetMax("maxAirStreak", airTime)
			else
				airTime = 0
			end
			if sessionRan.sfoth then
				sfothAlive += dt
				_G.CoolHub_SetMax("maxSfothSurvive", sfothAlive)
			else
				sfothAlive = 0
			end
		else
			lastPos, airTime, sfothAlive = nil, 0, 0
		end

		if uiAcc >= 1 then
			uiAcc = 0
			checkAchievements()
			local rInfo, lvl = getRankInfo(Stats.seconds)
			rankLbl.Text = rInfo.name .. " | Ур. " .. lvl
			rankLbl.TextColor3 = rInfo.col
			timeLbl.Text = string.format("Время: %dч %dм | Запусков: %d", math.floor(Stats.seconds / 3600), math.floor((Stats.seconds % 3600) / 60), Stats.runsTotal)
			barFill.Size = UDim2.new(math.clamp(rankProgress(Stats.seconds), 0.02, 1), 0, 1, 0)
			barFill.BackgroundColor3 = rInfo.col
			achHead.Text = "ДОСТИЖЕНИЯ (" .. countUnlocked() .. "/" .. #achList .. ")"
			for _, item in ipairs(achCards) do
				local unl = Stats.unlocked[item.a.key] == true
				item.t1.TextColor3 = unl and Color3.fromRGB(255,215,70) or Color3.fromRGB(165,165,165)
				item.st.TextColor3 = unl and Color3.fromRGB(115,245,155) or Color3.fromRGB(150,150,150)
				item.st.Text = unl and "ГОТОВО" or (math.floor(achProgress(item.a) * 100) .. "%")
			end
		end

		if saveAcc >= 5 then
			saveAcc = 0
			saveStats()
		end

		if fbAcc >= CONFIG.syncInterval then
			fbAcc = 0
			task.spawn(syncFirebase)
		end
	end)
	if not ok then warn("[CoolHub] Heartbeat: " .. tostring(err)) end
end)
