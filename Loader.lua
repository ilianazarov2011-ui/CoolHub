local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local MarketplaceService = game:GetService("MarketplaceService")
local UserInputService = game:GetService("UserInputService")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local VirtualUser = game:GetService("VirtualUser")

local LP = Players.LocalPlayer
local BASE = "https://".."raw.".."githubusercontent"..".com/ilianazarov2011-ui/CoolHub/main/"

-- ВСТАВЬ СЮДА СВОЮ ССЫЛКУ ИЗ FIREBASE REALTIME DATABASE (без слэша на конце):
local FIREBASE_URL = "https://firebaseio.com"

local scripts = {
	{ id = "sfoth", name = "Dark SFOTH", desc = "Образы BigJoinRU & 75x, бой, хитбокс и сбор мечей", file = "DarkSFOTH.lua", placeIds = { 114899836055363 } },
	{ id = "aftermath", name = "AFTERMATH", desc = "Автопилот убежища, ремонт, анти-инфекция", file = "Aftermath.lua", placeIds = { 112900328111176, 100915453230971 } }
}

local guiParent = (type(gethui) == "function" and gethui()) or CoreGui
if not pcall(function() return guiParent.Name end) then guiParent = LP:WaitForChild("PlayerGui") end
if guiParent:FindFirstChild("CoolHub_Loader") then guiParent.CoolHub_Loader:Destroy() end

local SG = Instance.new("ScreenGui", guiParent)
SG.Name = "CoolHub_Loader"
SG.ResetOnSpawn = false
SG.IgnoreGuiInset = true

local function tw(obj, t, props, style)
	local info = TweenInfo.new(t, style or Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	local anim = TweenService:Create(obj, info, props)
	anim:Play()
	return anim
end

-- === ИСПРАВЛЕННОЕ ВСПЛЫВАЮЩЕЕ УВЕДОМЛЕНИЕ (ИСЧЕЗАЕТ ЧЕРЕЗ 3 СЕК) ===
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
tHead.Size = UDim2.new(1, -20, 0, 20) tHead.Position = UDim2.new(0, 10, 0, 6)
tHead.BackgroundTransparency = 1 tHead.Text = "🏆 ДОСТИЖЕНИЕ ОТКРЫТО!"
tHead.TextColor3 = Color3.fromRGB(255, 215, 70) tHead.Font = Enum.Font.GothamBlack tHead.TextSize = 11
tHead.TextXAlignment = Enum.TextXAlignment.Left tHead.ZIndex = 101

local tBody = Instance.new("TextLabel", Toast)
tBody.Size = UDim2.new(1, -20, 0, 26) tBody.Position = UDim2.new(0, 10, 0, 26)
tBody.BackgroundTransparency = 1 tBody.TextColor3 = Color3.new(1, 1, 1)
tBody.Font = Enum.Font.GothamBold tBody.TextSize = 12 tBody.TextXAlignment = Enum.TextXAlignment.Left
tBody.TextTruncate = Enum.TextTruncate.AtEnd tBody.ZIndex = 101

local toastQueue, showingToast = {}, false
local function showAchievementToast(title)
	table.insert(toastQueue, title)
	if showingToast then return end
	showingToast = true
	task.spawn(function()
		while #toastQueue > 0 do
			local nextTitle = table.remove(toastQueue, 1)
			tBody.Text = nextTitle
			Toast.Position = UDim2.new(0.5, 0, 0, -90)
			Toast.Visible = true
			pcall(function()
				local s = Instance.new("Sound", SG)
				s.SoundId = "rbxassetid://4590662766" s.Volume = 0.8 s:Play()
				game:GetService("Debris"):AddItem(s, 2)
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

-- Плавающая кнопка вызова (когда окно свёрнуто)
local MiniBtn = Instance.new("TextButton", SG)
MiniBtn.Size = UDim2.new(0, 46, 0, 46) MiniBtn.Position = UDim2.new(0, 14, 0.5, -23)
MiniBtn.Text = "CH" MiniBtn.Font = Enum.Font.GothamBlack MiniBtn.TextSize = 15
MiniBtn.BackgroundColor3 = Color3.fromRGB(14, 14, 14) MiniBtn.TextColor3 = Color3.new(1, 1, 1)
MiniBtn.Visible = false
Instance.new("UICorner", MiniBtn).CornerRadius = UDim.new(1, 0)
local miniStroke = Instance.new("UIStroke", MiniBtn) miniStroke.Color = Color3.fromRGB(245, 245, 245) miniStroke.Thickness = 1.6

local M = Instance.new("Frame", SG)
M.Size = UDim2.new(0, 560, 0, 380)
M.Position = UDim2.new(0.5, 0, 0.5, 0)
M.AnchorPoint = Vector2.new(0.5, 0.5)
M.BackgroundColor3 = Color3.fromRGB(11, 11, 11)
M.ClipsDescendants = true
Instance.new("UICorner", M).CornerRadius = UDim.new(0, 14)

local baseScale = 1
local cam = workspace.CurrentCamera
if cam and cam.ViewportSize.X < 620 then baseScale = math.clamp(cam.ViewportSize.X / 620, 0.72, 1) end

local UIScale = Instance.new("UIScale", M)
UIScale.Scale = baseScale * 0.82
tw(UIScale, 0.45, { Scale = baseScale }, Enum.EasingStyle.Back)

local S = Instance.new("UIStroke", M) S.Color = Color3.new(1, 1, 1) S.Thickness = 1.8
local StrokeGrad = Instance.new("UIGradient", S)
StrokeGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
	ColorSequenceKeypoint.new(0.5, Color3.fromRGB(55, 55, 55)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255))
})

local BgParticles = Instance.new("Frame", M)
BgParticles.Size = UDim2.new(1, 0, 1, 0) BgParticles.BackgroundTransparency = 1 BgParticles.ZIndex = 0
local dots = {}
for i = 1, 14 do
	local d = Instance.new("Frame", BgParticles)
	local sz = math.random(2, 4)
	d.Size = UDim2.new(0, sz, 0, sz) d.Position = UDim2.new(math.random(), 0, math.random(), 0)
	d.BackgroundColor3 = Color3.fromRGB(220, 220, 220) d.BackgroundTransparency = math.random(65, 88) / 100
	d.BorderSizePixel = 0 Instance.new("UICorner", d).CornerRadius = UDim.new(1, 0)
	table.insert(dots, { obj = d, spd = math.random(8, 22) / 100 })
end

local H = Instance.new("Frame", M)
H.Size = UDim2.new(1, 0, 0, 46) H.BackgroundColor3 = Color3.fromRGB(20, 20, 20) H.BorderSizePixel = 0
Instance.new("UICorner", H).CornerRadius = UDim.new(0, 14)

local function makeDraggable(handle, target)
	local dragging, dragInput, dragStart, startPos
	handle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true dragStart = input.Position startPos = target.Position
			input.Changed:Connect(function() if input.UserInputState == Enum.UserInputState.End then dragging = false end end)
		end
	end)
	handle.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then dragInput = input end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if input == dragInput and dragging then
			local delta = input.Position - dragStart
			target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		end
	end)
end
makeDraggable(H, M)
makeDraggable(MiniBtn, MiniBtn)

local T = Instance.new("TextLabel", H)
T.Size = UDim2.new(1, -105, 1, 0) T.Position = UDim2.new(0, 16, 0, 0)
T.Text = "COOLHUB // ULTIMATE LAUNCHER" T.TextColor3 = Color3.new(1, 1, 1)
T.BackgroundTransparency = 1 T.TextXAlignment = Enum.TextXAlignment.Left T.Font = Enum.Font.GothamBlack T.TextSize = 15

local MinBtn = Instance.new("TextButton", H)
MinBtn.Size = UDim2.new(0, 32, 0, 32) MinBtn.Position = UDim2.new(1, -78, 0, 7)
MinBtn.Text = "—" MinBtn.Font = Enum.Font.GothamBold MinBtn.TextSize = 14
MinBtn.BackgroundColor3 = Color3.fromRGB(35, 35, 35) MinBtn.TextColor3 = Color3.fromRGB(245, 245, 245)
Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(0, 8)

local CloseBtn = Instance.new("TextButton", H)
CloseBtn.Size = UDim2.new(0, 32, 0, 32) CloseBtn.Position = UDim2.new(1, -40, 0, 7)
CloseBtn.Text = "X" CloseBtn.Font = Enum.Font.GothamBold CloseBtn.TextSize = 14
CloseBtn.BackgroundColor3 = Color3.fromRGB(245, 245, 245) CloseBtn.TextColor3 = Color3.fromRGB(10, 10, 10)
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 8)

local function collapseToMini()
	if not M.Visible then return end
	tw(UIScale, 0.22, { Scale = baseScale * 0.7 }, Enum.EasingStyle.Back)
	task.wait(0.22)
	M.Visible = false
	MiniBtn.Visible = true
	MiniBtn.Size = UDim2.new(0, 10, 0, 10)
	tw(MiniBtn, 0.28, { Size = UDim2.new(0, 46, 0, 46) }, Enum.EasingStyle.Back)
end

MinBtn.MouseButton1Click:Connect(function() task.spawn(collapseToMini) end)
MiniBtn.MouseButton1Click:Connect(function()
	MiniBtn.Visible = false
	M.Visible = true
	UIScale.Scale = baseScale * 0.8
	tw(UIScale, 0.35, { Scale = baseScale }, Enum.EasingStyle.Back)
end)
CloseBtn.MouseButton1Click:Connect(function()
	tw(UIScale, 0.2, { Scale = 0.05 })
	task.wait(0.2)
	SG:Destroy()
end)

local Sidebar = Instance.new("Frame", M)
Sidebar.Size = UDim2.new(0, 145, 1, -62) Sidebar.Position = UDim2.new(0, 12, 0, 54)
Sidebar.BackgroundColor3 = Color3.fromRGB(16, 16, 16)
Instance.new("UICorner", Sidebar).CornerRadius = UDim.new(0, 10)
Instance.new("UIStroke", Sidebar).Color = Color3.fromRGB(48, 48, 48)
Instance.new("UIListLayout", Sidebar).Padding = UDim.new(0, 6)
local SidePad = Instance.new("UIPadding", Sidebar) SidePad.PaddingTop = UDim.new(0, 10) SidePad.PaddingLeft = UDim.new(0, 8) SidePad.PaddingRight = UDim.new(0, 8)

local Content = Instance.new("Frame", M)
Content.Size = UDim2.new(1, -178, 1, -62) Content.Position = UDim2.new(0, 166, 0, 54) Content.BackgroundTransparency = 1

local tabs, pages = {}, {}
local function switchTab(idx)
	for j = 1, 3 do
		pages[j].Visible = (j == idx)
		tw(tabs[j], 0.22, {
			BackgroundColor3 = (j == idx) and Color3.fromRGB(245, 245, 245) or Color3.fromRGB(24, 24, 24),
			TextColor3 = (j == idx) and Color3.fromRGB(10, 10, 10) or Color3.fromRGB(215, 215, 215)
		})
	end
end

for i, title in ipairs({"Все скрипты", "Утилиты", "Профиль"}) do
	local tb = Instance.new("TextButton", Sidebar)
	tb.Size = UDim2.new(1, 0, 0, 36) tb.Text = title tb.Font = Enum.Font.GothamBold tb.TextSize = 12
	Instance.new("UICorner", tb).CornerRadius = UDim.new(0, 8) tabs[i] = tb

	local pg = Instance.new("ScrollingFrame", Content)
	pg.Size = UDim2.new(1, 0, 1, 0) pg.BackgroundTransparency = 1 pg.BorderSizePixel = 0
	pg.ScrollBarThickness = 4 pg.ScrollBarImageColor3 = Color3.fromRGB(245, 245, 245)
	pg.AutomaticCanvasSize = Enum.AutomaticSize.Y pg.CanvasSize = UDim2.new(0, 0, 0, 0)
	local pad = Instance.new("UIPadding", pg) pad.PaddingTop = UDim.new(0, 2) pad.PaddingLeft = UDim.new(0, 2) pad.PaddingRight = UDim.new(0, 6)
	pages[i] = pg tb.MouseButton1Click:Connect(function() switchTab(i) end)
end
switchTab(1)

-- === СИСТЕМА СТАТИСТИКИ И МГНОВЕННЫХ ДОСТИЖЕНИЙ ===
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
	gotFreeTool = false,
	nightOwl = false,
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
	{ key = "am10", name = "☣️ Выживший в бункере", desc = "Запустить AFTERMATH 10 раз", goal = 10, cur = function() return Stats.runsAftermath end },
	{ key = "peer1", name = "🤝 Ты мой враг или друг?", desc = "Встретить игрока с активным хабом", goal = 1, cur = function() return Stats.maxHubPeers end },
	{ key = "party10", name = "🎉 Вечеринка", desc = "Встретить 10 игроков с хабом в одной игре", goal = 10, cur = function() return Stats.maxHubPeers end },
	{ key = "walk1m", name = "🏃 Я не могу остановиться", desc = "Пройти пешком 1 000 000 студов", goal = 1000000, cur = function() return math.floor(Stats.walkDist) end },
	{ key = "air10h", name = "🕊️ Повелитель небес", desc = "Пробыть в воздухе 10 часов подряд", goal = 36000, cur = function() return math.floor(Stats.maxAirStreak) end },
	{ key = "fly1t", name = "✈️ Любитель полётов", desc = "Пролететь 1 000 000 000 000 студов", goal = 1e12, cur = function() return math.floor(Stats.flyDist) end },
	{ key = "jump1k", name = "🐇 Кузнечик", desc = "Совершить 1 000 прыжков", goal = 1000, cur = function() return Stats.jumps end },
	{ key = "night", name = "🦉 Ночной дозор", desc = "Запустить хаб с 03:00 до 05:00 ночи", goal = 1, cur = function() return Stats.nightOwl and 1 or 0 end },
	{ key = "idle30", name = "🗿 Каменная статуя", desc = "Простоять неподвижно 30 минут подряд", goal = 1800, cur = function() return math.floor(Stats.maxIdleStreak) end },
	{ key = "chair", name = "🪑 Абсолютный Стул", desc = "Накопить 99 999 часов в хабе", goal = CHAIR_SEC, cur = function() return math.floor(Stats.seconds) end }
}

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

local Overlay = Instance.new("Frame", M)
Overlay.Size = UDim2.new(1, 0, 1, 0) Overlay.BackgroundColor3 = Color3.new(0, 0, 0)
Overlay.BackgroundTransparency = 1 Overlay.Visible = false Overlay.ZIndex = 20

local Modal = Instance.new("Frame", Overlay)
Modal.Size = UDim2.new(0, 340, 0, 195) Modal.Position = UDim2.new(0.5, 0, 0.5, 0)
Modal.AnchorPoint = Vector2.new(0.5, 0.5) Modal.BackgroundColor3 = Color3.fromRGB(18, 18, 18) Modal.ZIndex = 21
Instance.new("UICorner", Modal).CornerRadius = UDim.new(0, 12)
local mStroke = Instance.new("UIStroke", Modal) mStroke.Color = Color3.fromRGB(245, 245, 245) mStroke.Thickness = 1.5
local mScale = Instance.new("UIScale", Modal) mScale.Scale = 0.8

local mIcon = Instance.new("ImageLabel", Modal)
mIcon.Size = UDim2.new(0, 56, 0, 56) mIcon.Position = UDim2.new(0, 16, 0, 16)
mIcon.BackgroundColor3 = Color3.fromRGB(30, 30, 30) mIcon.ZIndex = 22
Instance.new("UICorner", mIcon).CornerRadius = UDim.new(0, 10)

local mTitle = Instance.new("TextLabel", Modal)
mTitle.Size = UDim2.new(1, -92, 0, 24) mTitle.Position = UDim2.new(0, 82, 0, 16)
mTitle.BackgroundTransparency = 1 mTitle.TextColor3 = Color3.new(1, 1, 1)
mTitle.Font = Enum.Font.GothamBlack mTitle.TextSize = 14 mTitle.TextXAlignment = Enum.TextXAlignment.Left mTitle.ZIndex = 22

local mAsk = Instance.new("TextLabel", Modal)
mAsk.Size = UDim2.new(1, -92, 0, 36) mAsk.Position = UDim2.new(0, 82, 0, 40)
mAsk.BackgroundTransparency = 1 mAsk.TextColor3 = Color3.fromRGB(185, 185, 185)
mAsk.Font = Enum.Font.Gotham mAsk.TextSize = 11 mAsk.TextWrapped = true mAsk.TextXAlignment = Enum.TextXAlignment.Left
mAsk.Text = "Вы точно хотите запустить этот скрипт?" mAsk.ZIndex = 22

local mDesc = Instance.new("TextLabel", Modal)
mDesc.Size = UDim2.new(1, -32, 0, 36) mDesc.Position = UDim2.new(0, 16, 0, 84)
mDesc.BackgroundTransparency = 1 mDesc.TextColor3 = Color3.fromRGB(150, 150, 150)
mDesc.Font = Enum.Font.Gotham mDesc.TextSize = 11 mDesc.TextWrapped = true mDesc.TextXAlignment = Enum.TextXAlignment.Left mDesc.ZIndex = 22

local btnNo = Instance.new("TextButton", Modal)
btnNo.Size = UDim2.new(0.44, 0, 0, 36) btnNo.Position = UDim2.new(0.04, 0, 1, -48)
btnNo.Text = "НЕТ (ОТМЕНА)" btnNo.Font = Enum.Font.GothamBold btnNo.TextSize = 11
btnNo.BackgroundColor3 = Color3.fromRGB(32, 32, 32) btnNo.TextColor3 = Color3.fromRGB(235, 235, 235) btnNo.ZIndex = 22
Instance.new("UICorner", btnNo).CornerRadius = UDim.new(0, 8)

local btnYes = Instance.new("TextButton", Modal)
btnYes.Size = UDim2.new(0.44, 0, 0, 36) btnYes.Position = UDim2.new(0.52, 0, 1, -48)
btnYes.Text = "ДА, ЗАПУСТИТЬ" btnYes.Font = Enum.Font.GothamBlack btnYes.TextSize = 11
btnYes.BackgroundColor3 = Color3.fromRGB(245, 245, 245) btnYes.TextColor3 = Color3.fromRGB(10, 10, 10) btnYes.ZIndex = 22
Instance.new("UICorner", btnYes).CornerRadius = UDim.new(0, 8)

local pendingScript, isLoading, iconCache = nil, false, {}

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
	pendingScript = item mTitle.Text = item.name mDesc.Text = item.desc
	applyGameIcon(mIcon, item.placeIds)
	btnYes.Text = "ДА, ЗАПУСТИТЬ" Overlay.Visible = true mScale.Scale = 0.8
	tw(Overlay, 0.2, { BackgroundTransparency = 0.42 })
	tw(mScale, 0.28, { Scale = 1 }, Enum.EasingStyle.Back)
end

btnNo.MouseButton1Click:Connect(function() task.spawn(closeModal) end)

btnYes.MouseButton1Click:Connect(function()
	if not pendingScript or isLoading then return end
	local item = pendingScript
	isLoading = true btnYes.Text = "ЗАГРУЗКА..."

	local ok, err = pcall(function()
		local code = game:HttpGet(BASE .. item.file)
		local fn, cErr = loadstring(code)
		if not fn then error(cErr) end
		fn()
	end)

	if ok then
		Stats.runsTotal = Stats.runsTotal + 1
		if item.id == "sfoth" then Stats.runsSfoth = Stats.runsSfoth + 1 end
		if item.id == "aftermath" then Stats.runsAftermath = Stats.runsAftermath + 1 end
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

local grid = Instance.new("UIGridLayout", pages[1])
grid.CellSize = UDim2.new(0.485, 0, 0, 78) grid.CellPadding = UDim2.new(0.03, 0, 0, 10) grid.SortOrder = Enum.SortOrder.LayoutOrder

for idx, item in ipairs(scripts) do
	local isRec = table.find(item.placeIds, game.PlaceId) ~= nil
	local card = Instance.new("TextButton", pages[1])
	card.LayoutOrder = isRec and 0 or idx card.Text = ""
	card.BackgroundColor3 = isRec and Color3.fromRGB(245, 245, 245) or Color3.fromRGB(22, 22, 22)
	Instance.new("UICorner", card).CornerRadius = UDim.new(0, 10)
	local st = Instance.new("UIStroke", card) st.Color = isRec and Color3.new(1, 1, 1) or Color3.fromRGB(65, 65, 65)

	local ico = Instance.new("ImageLabel", card)
	ico.Size = UDim2.new(0, 52, 0, 52) ico.Position = UDim2.new(0, 10, 0.5, -26)
	ico.BackgroundColor3 = Color3.fromRGB(34, 34, 34) applyGameIcon(ico, item.placeIds)
	Instance.new("UICorner", ico).CornerRadius = UDim.new(0, 8)

	local tLbl = Instance.new("TextLabel", card)
	tLbl.Size = UDim2.new(1, -74, 0, 22) tLbl.Position = UDim2.new(0, 70, 0, 10)
	tLbl.Text = isRec and ("★ " .. item.name) or item.name tLbl.Font = Enum.Font.GothamBlack tLbl.TextSize = 12
	tLbl.TextColor3 = isRec and Color3.fromRGB(10, 10, 10) or Color3.fromRGB(245, 245, 245)
	tLbl.BackgroundTransparency = 1 tLbl.TextXAlignment = Enum.TextXAlignment.Left tLbl.TextTruncate = Enum.TextTruncate.AtEnd

	local sLbl = Instance.new("TextLabel", card)
	sLbl.Size = UDim2.new(1, -74, 0, 34) sLbl.Position = UDim2.new(0, 70, 0, 34)
	sLbl.Text = item.desc sLbl.Font = Enum.Font.Gotham sLbl.TextSize = 10 sLbl.TextWrapped = true
	sLbl.TextColor3 = isRec and Color3.fromRGB(55, 55, 55) or Color3.fromRGB(155, 155, 155)
	sLbl.BackgroundTransparency = 1 sLbl.TextXAlignment = Enum.TextXAlignment.Left sLbl.TextYAlignment = Enum.TextYAlignment.Top

	card.MouseButton1Click:Connect(function() askConfirm(item) end)
end

-- === ВКЛАДКА 2: УТИЛИТЫ ===
local uLay = Instance.new("UIListLayout", pages[2]) uLay.Padding = UDim.new(0, 8)

local function utilBtn(txt, primary)
	local b = Instance.new("TextButton", pages[2])
	b.Size = UDim2.new(1, 0, 0, 36) b.Text = txt b.Font = Enum.Font.GothamBold b.TextSize = 11
	b.BackgroundColor3 = primary and Color3.fromRGB(245, 245, 245) or Color3.fromRGB(22, 22, 22)
	b.TextColor3 = primary and Color3.fromRGB(10, 10, 10) or Color3.fromRGB(240, 240, 240)
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
	local st = Instance.new("UIStroke", b) st.Color = primary and Color3.new(1, 1, 1) or Color3.fromRGB(65, 65, 65)
	return b
end

local antiAfkOn = true
local bAfk = utilBtn("🛡️ Anti-AFK (Не кикает за АФК): ВКЛ", true)
local bBeacon = utilBtn("📡 Подать сигнал CoolHub игрокам рядом", false)
local bReload = utilBtn("🔄 Перезагрузить лаунчер (Обновить с GitHub)", false)
local bCopy = utilBtn("📋 Скопировать PlaceId (" .. tostring(game.PlaceId) .. ")", false)
local bRejoin = utilBtn("🚪 Перезайти на этот сервер (Rejoin)", false)
local bHop = utilBtn("🌐 Сменить сервер (Server Hop)", false)

LP.Idled:Connect(function()
	if antiAfkOn then pcall(function() VirtualUser:CaptureController() VirtualUser:ClickButton2(Vector2.new()) end) end
end)

bAfk.MouseButton1Click:Connect(function()
	antiAfkOn = not antiAfkOn
	bAfk.Text = antiAfkOn and "🛡️ Anti-AFK (Не кикает за АФК): ВКЛ" or "🛡️ Anti-AFK (Не кикает за АФК): ВЫКЛ"
end)

bBeacon.MouseButton1Click:Connect(function()
	local r = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
	if r then
		local mark = Instance.new("Sound", r) mark.Name = "BM75" mark.Volume = 0
		bBeacon.Text = "Сигнал CoolHub активен!" task.wait(1.5)
		bBeacon.Text = "📡 Подать сигнал CoolHub игрокам рядом"
	end
end)

bReload.MouseButton1Click:Connect(function()
	bReload.Text = "Обновление..."
	pcall(function() loadstring(game:HttpGet(BASE .. "Loader.lua"))() end)
end)

bCopy.MouseButton1Click:Connect(function()
	if setclipboard then
		setclipboard(tostring(game.PlaceId))
		bCopy.Text = "PlaceId скопирован!" task.wait(1.2)
		bCopy.Text = "📋 Скопировать PlaceId (" .. tostring(game.PlaceId) .. ")"
	end
end)

bRejoin.MouseButton1Click:Connect(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LP) end)

bHop.MouseButton1Click:Connect(function()
	bHop.Text = "Поиск сервера..."
	local ok, data = pcall(function()
		return HttpService:JSONDecode(game:HttpGet("https://roblox.com" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=50"))
	end)
	if ok and data and data.data then
		for _, srv in ipairs(data.data) do
			if srv.id ~= game.JobId and srv.playing < srv.maxPlayers then
				TeleportService:TeleportToPlaceInstance(game.PlaceId, srv.id, LP) return
			end
		end
	end
	bHop.Text = "Другой сервер не найден" task.wait(1.5) bHop.Text = "🌐 Сменить сервер (Server Hop)"
end)

-- === ВКЛАДКА 3: ПРОФИЛЬ, РЕЙТИНГ, ЛИДЕРБОРД И ДОСТИЖЕНИЯ ===
local pLay = Instance.new("UIListLayout", pages[3]) pLay.Padding = UDim.new(0, 8) pLay.SortOrder = Enum.SortOrder.LayoutOrder

local pCard = Instance.new("Frame", pages[3])
pCard.LayoutOrder = 1 pCard.Size = UDim2.new(1, 0, 0, 82) pCard.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
Instance.new("UICorner", pCard).CornerRadius = UDim.new(0, 10)
Instance.new("UIStroke", pCard).Color = Color3.fromRGB(60, 60, 60)

local av = Instance.new("ImageLabel", pCard)
av.Size = UDim2.new(0, 60, 0, 60) av.Position = UDim2.new(0, 11, 0, 11) av.BackgroundColor3 = Color3.fromRGB(32, 32, 32)
Instance.new("UICorner", av).CornerRadius = UDim.new(1, 0)
pcall(function() av.Image = Players:GetUserThumbnailAsync(LP.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150) end)

local gameName = "Неизвестная игра"
pcall(function() gameName = MarketplaceService:GetProductInfo(game.PlaceId).Name end)

local pInfo = Instance.new("TextLabel", pCard)
pInfo.Size = UDim2.new(1, -86, 1, -14) pInfo.Position = UDim2.new(0, 80, 0, 7) pInfo.BackgroundTransparency = 1
pInfo.TextColor3 = Color3.fromRGB(240, 240, 240) pInfo.Font = Enum.Font.GothamSemibold pInfo.TextSize = 11
pInfo.TextXAlignment = Enum.TextXAlignment.Left pInfo.TextYAlignment = Enum.TextYAlignment.Top pInfo.TextWrapped = true
pInfo.Text = string.format("Игрок: %s\nИгра: %s\nPlaceId: %d", LP.Name, gameName, game.PlaceId)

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
barFill.Size = UDim2.new(0, 0, 1, 0) barFill.BackgroundColor3 = Color3.fromRGB(245, 245, 245)
Instance.new("UICorner", barFill).CornerRadius = UDim.new(1, 0)

local nextRankLbl = Instance.new("TextLabel", rCard)
nextRankLbl.Size = UDim2.new(1, -24, 0, 16) nextRankLbl.Position = UDim2.new(0, 12, 0, 69) nextRankLbl.BackgroundTransparency = 1
nextRankLbl.TextColor3 = Color3.fromRGB(130, 130, 130) nextRankLbl.Font = Enum.Font.Gotham nextRankLbl.TextSize = 10 nextRankLbl.TextXAlignment = Enum.TextXAlignment.Left

-- Кнопка глобального лидерборда в Профиле
local bLeaderboard = Instance.new("TextButton", pages[3])
bLeaderboard.LayoutOrder = 3 bLeaderboard.Size = UDim2.new(1, 0, 0, 36)
bLeaderboard.Text = "🌍 Глобальный Лидерборд пользователей CoolHub"
bLeaderboard.Font = Enum.Font.GothamBlack bLeaderboard.TextSize = 11
bLeaderboard.BackgroundColor3 = Color3.fromRGB(245, 245, 245) bLeaderboard.TextColor3 = Color3.fromRGB(10, 10, 10)
Instance.new("UICorner", bLeaderboard).CornerRadius = UDim.new(0, 8)

-- === МОДАЛЬНОЕ ОКНО ГЛОБАЛЬНОГО ЛИДЕРБОРДА (FIREBASE) ===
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
LbHead.BackgroundTransparency = 1 LbHead.Text = "🌍 ТОП ИГРОКОВ COOLHUB (ОНЛАЙН)"
LbHead.TextColor3 = Color3.new(1, 1, 1) LbHead.Font = Enum.Font.GothamBlack LbHead.TextSize = 13
LbHead.TextXAlignment = Enum.TextXAlignment.Left LbHead.ZIndex = 32

local LbClose = Instance.new("TextButton", LbBox)
LbClose.Size = UDim2.new(0, 28, 0, 28) LbClose.Position = UDim2.new(1, -34, 0, 6)
LbClose.Text = "X" LbClose.Font = Enum.Font.GothamBold LbClose.TextSize = 12
LbClose.BackgroundColor3 = Color3.fromRGB(245, 245, 245) LbClose.TextColor3 = Color3.fromRGB(10, 10, 10) LbClose.ZIndex = 32
Instance.new("UICorner", LbClose).CornerRadius = UDim.new(0, 7)
LbClose.MouseButton1Click:Connect(function() LbOverlay.Visible = false end)

local LbScroll = Instance.new("ScrollingFrame", LbBox)
LbScroll.Size = UDim2.new(1, -24, 1, -48) LbScroll.Position = UDim2.new(0, 12, 0, 42)
LbScroll.BackgroundColor3 = Color3.fromRGB(22, 22, 22) LbScroll.BorderSizePixel = 0
LbScroll.ScrollBarThickness = 4 LbScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y LbScroll.CanvasSize = UDim2.new(0, 0, 0, 0) LbScroll.ZIndex = 32
Instance.new("UICorner", LbScroll).CornerRadius = UDim.new(0, 8)
Instance.new("UIListLayout", LbScroll).Padding = UDim.new(0, 5)
local lbPad = Instance.new("UIPadding", LbScroll) lbPad.PaddingTop = UDim.new(0, 6) lbPad.PaddingLeft = UDim.new(0, 6) lbPad.PaddingRight = UDim.new(0, 6)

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

local function countUnlocked()
	local c = 0
	for _, a in ipairs(achList) do if Stats.unlocked[a.key] then c = c + 1 end end
	return c
end

local reqFunc = (syn and syn.request) or http_request or request or (http and http.request)
local function syncFirebase()
	if string.find(FIREBASE_URL, "ТВОЙ%-ПРОЕКТ") or not reqFunc then return end
	local rInfo, lvl = getRankInfo(Stats.seconds)
	local payload = HttpService:JSONEncode({
		name = LP.Name, userId = LP.UserId, seconds = math.floor(Stats.seconds),
		lvl = lvl, rank = rInfo.name, achs = countUnlocked()
	})
	pcall(function()
		reqFunc({
			Url = FIREBASE_URL .. "/leaderboard/" .. tostring(LP.UserId) .. ".json",
			Method = "PUT", Headers = { ["Content-Type"] = "application/json" }, Body = payload
		})
	end)
end

bLeaderboard.MouseButton1Click:Connect(function()
	LbOverlay.Visible = true
	for _, ch in ipairs(LbScroll:GetChildren()) do if ch:IsA("Frame") or ch:IsA("TextLabel") then ch:Destroy() end end
	local statusLbl = Instance.new("TextLabel", LbScroll)
	statusLbl.Size = UDim2.new(1, 0, 0, 30) statusLbl.BackgroundTransparency = 1 statusLbl.TextColor3 = Color3.new(1, 1, 1)
	statusLbl.Font = Enum.Font.GothamBold statusLbl.TextSize = 12 statusLbl.Text = "Загрузка глобального топа..." statusLbl.ZIndex = 33

	task.spawn(function()
		syncFirebase()
		local list = {}
		if not string.find(FIREBASE_URL, "ТВОЙ%-ПРОЕКТ") then
			local ok, raw = pcall(function() return game:HttpGet(FIREBASE_URL .. "/leaderboard.json") end)
			if ok and raw and raw ~= "null" then
				local decoded = HttpService:JSONDecode(raw)
				if type(decoded) == "table" then
					for _, entry in pairs(decoded) do if type(entry) == "table" and entry.name then table.insert(list, entry) end end
				end
			end
		end
		if #list == 0 then
			local rInfo, lvl = getRankInfo(Stats.seconds)
			table.insert(list, { name = LP.Name .. " (Вы)", userId = LP.UserId, seconds = math.floor(Stats.seconds), lvl = lvl, rank = rInfo.name, achs = countUnlocked() })
		end
		table.sort(list, function(a, b) return (a.seconds or 0) > (b.seconds or 0) end)
		statusLbl:Destroy()

		for pos, u in ipairs(list) do
			if pos > 30 then break end
			local row = Instance.new("Frame", LbScroll)
			row.Size = UDim2.new(1, 0, 0, 42) row.BackgroundColor3 = (u.userId == LP.UserId) and Color3.fromRGB(36, 34, 24) or Color3.fromRGB(28, 28, 28)
			row.ZIndex = 33 Instance.new("UICorner", row).CornerRadius = UDim.new(0, 7)

			local img = Instance.new("ImageLabel", row)
			img.Size = UDim2.new(0, 32, 0, 32) img.Position = UDim2.new(0, 6, 0, 5) img.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
			img.Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(u.userId or 1) .. "&w=150&h=150" img.ZIndex = 34
			Instance.new("UICorner", img).CornerRadius = UDim.new(1, 0)

			local txt = Instance.new("TextLabel", row)
			txt.Size = UDim2.new(1, -48, 1, 0) txt.Position = UDim2.new(0, 44, 0, 0) txt.BackgroundTransparency = 1
			txt.TextColor3 = Color3.new(1, 1, 1) txt.Font = Enum.Font.GothamSemibold txt.TextSize = 11
			txt.TextXAlignment = Enum.TextXAlignment.Left txt.ZIndex = 34
			local hrs = math.floor((u.seconds or 0) / 3600)
			local mins = math.floor(((u.seconds or 0) % 3600) / 60)
			txt.Text = string.format("#%d  %s | %s (Ур.%d) | %dч %dм | 🏆 %d/13", pos, tostring(u.name), tostring(u.rank or "Новичок"), u.lvl or 1, hrs, mins, u.achs or 0)
		end
	end)
end)
-- Отрисовка списка достижений в Профиле
local achHeader = Instance.new("TextLabel", pages[3])
achHeader.LayoutOrder = 4 achHeader.Size = UDim2.new(1, 0, 0, 26)
achHeader.BackgroundColor3 = Color3.fromRGB(28, 28, 28) achHeader.TextColor3 = Color3.fromRGB(255, 215, 70)
achHeader.Font = Enum.Font.GothamBlack achHeader.TextSize = 11 achHeader.TextXAlignment = Enum.TextXAlignment.Left
Instance.new("UICorner", achHeader).CornerRadius = UDim.new(0, 7)

local achCards = {}
for i, a in ipairs(achList) do
	local box = Instance.new("Frame", pages[3])
	box.LayoutOrder = 4 + i box.Size = UDim2.new(1, 0, 0, 46) box.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
	Instance.new("UICorner", box).CornerRadius = UDim.new(0, 8)
	local st = Instance.new("UIStroke", box) st.Color = Color3.fromRGB(50, 50, 50)
	local t1 = Instance.new("TextLabel", box) t1.Size = UDim2.new(1, -16, 0, 18) t1.Position = UDim2.new(0, 8, 0, 4) t1.BackgroundTransparency = 1 t1.Font = Enum.Font.GothamBold t1.TextSize = 11 t1.TextXAlignment = Enum.TextXAlignment.Left
	local t2 = Instance.new("TextLabel", box) t2.Size = UDim2.new(1, -16, 0, 16) t2.Position = UDim2.new(0, 8, 0, 24) t2.BackgroundTransparency = 1 t2.Font = Enum.Font.Gotham t2.TextSize = 10 t2.TextXAlignment = Enum.TextXAlignment.Left t2.TextColor3 = Color3.fromRGB(145, 145, 145)
	achCards[a.key] = { box = box, st = st, t1 = t1, t2 = t2, data = a }
end

local function refreshProfileUI()
	local curRank, lvl = getRankInfo(Stats.seconds)
	rankTitle.Text = string.format("%s  [Ур. %d]", curRank.name, lvl)
	rankTitle.TextColor3 = curRank.col barFill.BackgroundColor3 = curRank.col
	local hrs, mins, secs = math.floor(Stats.seconds / 3600), math.floor((Stats.seconds % 3600) / 60), math.floor(Stats.seconds % 60)
	timeStats.Text = string.format("Время в CoolHub: %d ч %d мин %d сек", hrs, mins, secs)
	if curRank.max < math.huge then
		local pct = math.clamp((Stats.seconds - curRank.min) / (curRank.max - curRank.min), 0.03, 1)
		tw(barFill, 0.25, { Size = UDim2.new(pct, 0, 1, 0) })
		local leftMin = math.ceil((curRank.max - Stats.seconds) / 60)
		nextRankLbl.Text = (leftMin > 120) and string.format("До следующего звания: ~%d ч", math.ceil(leftMin / 60)) or string.format("До следующего звания: ~%d мин", leftMin)
	else
		barFill.Size = UDim2.new(1, 0, 1, 0) nextRankLbl.Text = "Абсолютный титул достигнут: СТУЛ!"
	end
	for _, item in pairs(achCards) do
		local isDone = Stats.unlocked[item.data.key] == true
		item.box.BackgroundColor3 = isDone and Color3.fromRGB(32, 30, 22) or Color3.fromRGB(18, 18, 18)
		item.st.Color = isDone and Color3.fromRGB(255, 215, 70) or Color3.fromRGB(50, 50, 50)
		item.t1.Text = (isDone and "✅ " or "🔒 ") .. item.data.name
		item.t1.TextColor3 = isDone and Color3.fromRGB(255, 220, 80) or Color3.fromRGB(220, 220, 220)
		item.t2.Text = isDone and (item.data.desc .. " [ВЫПОЛНЕНО]") or string.format("%s (%s / %s)", item.data.desc, tostring(math.min(item.data.cur(), item.data.goal)), tostring(item.data.goal))
	end
	achHeader.Text = string.format("  🏆 ДОСТИЖЕНИЯ (%d / %d)", countUnlocked(), #achList)
end

-- Мгновенные триггеры (прыжки + получение тулов со стендов в Dark SFOTH)
local function checkFreeTool(tool)
	if game.PlaceId == 114899836055363 and tool:IsA("Tool") and tool.Name ~= "ClassicSword" then
		Stats.gotFreeTool = true
		checkAchievements()
	end
end

local function hookChar(c)
	if not c then return end
	local hum = c:WaitForChild("Humanoid", 5)
	if hum then hum.Jumping:Connect(function(act) if act then Stats.jumps = Stats.jumps + 1 checkAchievements() end end) end
	c.ChildAdded:Connect(checkFreeTool)
end
if LP.Character then task.spawn(hookChar, LP.Character) end
LP.CharacterAdded:Connect(hookChar)
if LP:FindFirstChild("Backpack") then LP.Backpack.ChildAdded:Connect(checkFreeTool) end

checkAchievements()
refreshProfileUI()
task.spawn(syncFirebase)

-- Главный цикл
local lastPos, airStreak, idleStreak, saveT, uiT, peerT, fbT = nil, 0, 0, 0, 0, 0, 0
local mainConn
mainConn = RunService.RenderStepped:Connect(function(dt)
	if not SG.Parent then mainConn:Disconnect() return end
	StrokeGrad.Rotation = (StrokeGrad.Rotation + dt * 65) % 360
	if M.Visible then
		for _, pt in ipairs(dots) do
			local ny = pt.obj.Position.Y.Scale - pt.spd * dt
			if ny < -0.05 then ny = 1.05 end
			pt.obj.Position = UDim2.new(pt.obj.Position.X.Scale, 0, ny, 0)
		end
	end
	Stats.seconds = Stats.seconds + dt
	local c = LP.Character local r = c and c:FindFirstChild("HumanoidRootPart") local h = c and c:FindFirstChildOfClass("Humanoid")
	if r and h then
		local pos = r.Position
		if lastPos then
			local dist = (pos - lastPos).Magnitude
			if dist < 250 then
				if h.FloorMaterial == Enum.Material.Air or h.PlatformStand then
					Stats.flyDist = Stats.flyDist + dist airStreak = airStreak + dt
					if airStreak > Stats.maxAirStreak then Stats.maxAirStreak = airStreak end
				else
					Stats.walkDist = Stats.walkDist + dist airStreak = 0
				end
			end
			if dist < 0.05 then
				idleStreak = idleStreak + dt
				if idleStreak > Stats.maxIdleStreak then Stats.maxIdleStreak = idleStreak end
			else idleStreak = 0 end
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
	uiT = uiT + dt
	if uiT >= 1 then uiT = 0 checkAchievements() if M.Visible and pages[3].Visible then refreshProfileUI() end end
	saveT = saveT + dt
	if saveT >= 6 then saveT = 0 saveStats() end
	fbT = fbT + dt
	if fbT >= 45 then fbT = 0 task.spawn(syncFirebase) end
end)
