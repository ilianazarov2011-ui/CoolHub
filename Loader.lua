local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local MarketplaceService = game:GetService("MarketplaceService")
local UserInputService = game:GetService("UserInputService")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local LP = Players.LocalPlayer
local BASE = "https://".."raw.".."githubusercontent"..".com/ilianazarov2011-ui/CoolHub/main/"

local scripts = {
	{ name = "Dark SFOTH", desc = "Образы BigJoinRU & 75x, бой и троллинг", file = "DarkSFOTH.lua", placeIds = { 114899836055363 } },
	{ name = "AFTERMATH", desc = "Автопилот убежища, ремонт, анти-инфекция", file = "Aftermath.lua", placeIds = { 112900328111176, 100915453230971 } },
	{ name = "Universal Troll", desc = "Полёт на джойстике, Noclip, флинг, Тыквусы", file = "Universal.lua", placeIds = { 0 } }
}

local guiParent = (type(gethui) == "function" and gethui()) or CoreGui
if not pcall(function() return guiParent.Name end) then guiParent = LP:WaitForChild("PlayerGui") end
if guiParent:FindFirstChild("CoolHub_Loader") then guiParent.CoolHub_Loader:Destroy() end

local SG = Instance.new("ScreenGui", guiParent)
SG.Name = "CoolHub_Loader"
SG.ResetOnSpawn = false

local function tw(obj, t, props, style)
	local info = TweenInfo.new(t, style or Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	local anim = TweenService:Create(obj, info, props)
	anim:Play()
	return anim
end

-- Плавающая кнопка вызова (когда окно свёрнуто)
local MiniBtn = Instance.new("TextButton", SG)
MiniBtn.Size = UDim2.new(0, 46, 0, 46)
MiniBtn.Position = UDim2.new(0, 14, 0.5, -23)
MiniBtn.Text = "CH"
MiniBtn.Font = Enum.Font.GothamBlack
MiniBtn.TextSize = 15
MiniBtn.BackgroundColor3 = Color3.fromRGB(14, 14, 14)
MiniBtn.TextColor3 = Color3.new(1, 1, 1)
MiniBtn.Visible = false
Instance.new("UICorner", MiniBtn).CornerRadius = UDim.new(1, 0)
local miniStroke = Instance.new("UIStroke", MiniBtn)
miniStroke.Color = Color3.fromRGB(245, 245, 245)
miniStroke.Thickness = 1.6

-- Главное окно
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

-- Переливающаяся рамка (живой градиент)
local S = Instance.new("UIStroke", M)
S.Color = Color3.new(1, 1, 1)
S.Thickness = 1.8
local StrokeGrad = Instance.new("UIGradient", S)
StrokeGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
	ColorSequenceKeypoint.new(0.5, Color3.fromRGB(55, 55, 55)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255))
})

-- Фоновые плавающие частицы
local BgParticles = Instance.new("Frame", M)
BgParticles.Size = UDim2.new(1, 0, 1, 0)
BgParticles.BackgroundTransparency = 1
BgParticles.ZIndex = 0
local dots = {}
for i = 1, 14 do
	local d = Instance.new("Frame", BgParticles)
	local sz = math.random(2, 4)
	d.Size = UDim2.new(0, sz, 0, sz)
	d.Position = UDim2.new(math.random(), 0, math.random(), 0)
	d.BackgroundColor3 = Color3.fromRGB(220, 220, 220)
	d.BackgroundTransparency = math.random(65, 88) / 100
	d.BorderSizePixel = 0
	Instance.new("UICorner", d).CornerRadius = UDim.new(1, 0)
	table.insert(dots, { obj = d, spd = math.random(8, 22) / 100 })
end
-- Шапка
local H = Instance.new("Frame", M)
H.Size = UDim2.new(1, 0, 0, 46)
H.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
H.BorderSizePixel = 0
Instance.new("UICorner", H).CornerRadius = UDim.new(0, 14)

local function makeDraggable(handle, target)
	local dragging, dragInput, dragStart, startPos
	handle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = target.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then dragging = false end
			end)
		end
	end)
	handle.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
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
T.Size = UDim2.new(1, -105, 1, 0)
T.Position = UDim2.new(0, 16, 0, 0)
T.Text = "COOLHUB // ULTIMATE LAUNCHER"
T.TextColor3 = Color3.fromRGB(255, 255, 255)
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
CloseBtn.BackgroundColor3 = Color3.fromRGB(245, 245, 245)
CloseBtn.TextColor3 = Color3.fromRGB(10, 10, 10)
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 8)

MinBtn.MouseButton1Click:Connect(function()
	local anim = tw(UIScale, 0.22, { Scale = baseScale * 0.7 }, Enum.EasingStyle.Back)
	anim.Completed:Connect(function()
		M.Visible = false
		MiniBtn.Visible = true
		MiniBtn.Size = UDim2.new(0, 10, 0, 10)
		tw(MiniBtn, 0.28, { Size = UDim2.new(0, 46, 0, 46) }, Enum.EasingStyle.Back)
	end)
end)

MiniBtn.MouseButton1Click:Connect(function()
	MiniBtn.Visible = false
	M.Visible = true
	UIScale.Scale = baseScale * 0.8
	tw(UIScale, 0.35, { Scale = baseScale }, Enum.EasingStyle.Back)
end)

CloseBtn.MouseButton1Click:Connect(function()
	local anim = tw(UIScale, 0.2, { Scale = 0.05 })
	anim.Completed:Connect(function() SG:Destroy() end)
end)

-- Левая боковая панель навигации
local Sidebar = Instance.new("Frame", M)
Sidebar.Size = UDim2.new(0, 145, 1, -62)
Sidebar.Position = UDim2.new(0, 12, 0, 54)
Sidebar.BackgroundColor3 = Color3.fromRGB(16, 16, 16)
Instance.new("UICorner", Sidebar).CornerRadius = UDim.new(0, 10)
local sbStroke = Instance.new("UIStroke", Sidebar)
sbStroke.Color = Color3.fromRGB(48, 48, 48)
sbStroke.Thickness = 1

local SideLay = Instance.new("UIListLayout", Sidebar)
SideLay.Padding = UDim.new(0, 6)
local SidePad = Instance.new("UIPadding", Sidebar)
SidePad.PaddingTop = UDim.new(0, 10)
SidePad.PaddingLeft = UDim.new(0, 8)
SidePad.PaddingRight = UDim.new(0, 8)

-- Правая рабочая область
local Content = Instance.new("Frame", M)
Content.Size = UDim2.new(1, -178, 1, -62)
Content.Position = UDim2.new(0, 166, 0, 54)
Content.BackgroundTransparency = 1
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
	pg.ScrollBarImageColor3 = Color3.fromRGB(245, 245, 245)
	pg.AutomaticCanvasSize = Enum.AutomaticSize.Y
	pg.CanvasSize = UDim2.new(0, 0, 0, 0)

	local pad = Instance.new("UIPadding", pg)
	pad.PaddingTop = UDim.new(0, 2)
	pad.PaddingLeft = UDim.new(0, 2)
	pad.PaddingRight = UDim.new(0, 6)

	pages[i] = pg
	tb.MouseButton1Click:Connect(function() switchTab(i) end)
end
switchTab(1)

-- === МОДАЛЬНОЕ ОКНО ПОДТВЕРЖДЕНИЯ ЗАПУСКА ===
local Overlay = Instance.new("Frame", M)
Overlay.Size = UDim2.new(1, 0, 1, 0)
Overlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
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
btnYes.BackgroundColor3 = Color3.fromRGB(245, 245, 245)
btnYes.TextColor3 = Color3.fromRGB(10, 10, 10)
btnYes.ZIndex = 22
Instance.new("UICorner", btnYes).CornerRadius = UDim.new(0, 8)
local pendingScript = nil
local isLoading = false

local function closeModal()
	local a = tw(mScale, 0.16, { Scale = 0.8 })
	tw(Overlay, 0.16, { BackgroundTransparency = 1 })
	a.Completed:Connect(function()
		Overlay.Visible = false
		pendingScript = nil
	end)
end

local function getGameIcon(placeIds)
	local id = placeIds and placeIds[1] or 0
	if id and id > 0 then
		return "rbxthumb://type=GameIcon&id=" .. tostring(id) .. "&w=150&h=150"
	end
	return "rbxthumb://type=AvatarHeadShot&id=" .. tostring(LP.UserId) .. "&w=150&h=150"
end

local function askConfirm(item)
	if isLoading then return end
	pendingScript = item
	mTitle.Text = item.name
	mDesc.Text = item.desc
	mIcon.Image = getGameIcon(item.placeIds)
	btnYes.Text = "ДА, ЗАПУСТИТЬ"
	Overlay.Visible = true
	mScale.Scale = 0.8
	tw(Overlay, 0.2, { BackgroundTransparency = 0.42 })
	tw(mScale, 0.28, { Scale = 1 }, Enum.EasingStyle.Back)
end

btnNo.MouseButton1Click:Connect(closeModal)

btnYes.MouseButton1Click:Connect(function()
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
		local out = tw(UIScale, 0.2, { Scale = 0.05 })
		out.Completed:Connect(function() SG:Destroy() end)
	else
		btnYes.Text = "ОШИБКА (СМ. F9)"
		warn("[CoolHub] " .. tostring(err))
		task.wait(1.4)
		isLoading = false
		closeModal()
	end
end)

-- === СЕТКА КАРТОЧЕК С ИКОНКАМИ ИГР ===
local grid = Instance.new("UIGridLayout", pages[1])
grid.CellSize = UDim2.new(0.485, 0, 0, 78)
grid.CellPadding = UDim2.new(0.03, 0, 0, 10)
grid.SortOrder = Enum.SortOrder.LayoutOrder

for idx, item in ipairs(scripts) do
	local isRec = table.find(item.placeIds, game.PlaceId) ~= nil

	local card = Instance.new("TextButton", pages[1])
	card.LayoutOrder = isRec and 0 or idx
	card.Text = ""
	card.BackgroundColor3 = isRec and Color3.fromRGB(245, 245, 245) or Color3.fromRGB(22, 22, 22)
	Instance.new("UICorner", card).CornerRadius = UDim.new(0, 10)

	local st = Instance.new("UIStroke", card)
	st.Color = isRec and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(65, 65, 65)
	st.Thickness = 1

	local ico = Instance.new("ImageLabel", card)
	ico.Size = UDim2.new(0, 52, 0, 52)
	ico.Position = UDim2.new(0, 10, 0.5, -26)
	ico.BackgroundColor3 = Color3.fromRGB(34, 34, 34)
	ico.Image = getGameIcon(item.placeIds)
	Instance.new("UICorner", ico).CornerRadius = UDim.new(0, 8)

	local tLbl = Instance.new("TextLabel", card)
	tLbl.Size = UDim2.new(1, -74, 0, 22)
	tLbl.Position = UDim2.new(0, 70, 0, 10)
	tLbl.Text = isRec and ("★ " .. item.name) or item.name
	tLbl.Font = Enum.Font.GothamBlack
	tLbl.TextSize = 12
	tLbl.TextColor3 = isRec and Color3.fromRGB(10, 10, 10) or Color3.fromRGB(245, 245, 245)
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
	sLbl.TextColor3 = isRec and Color3.fromRGB(55, 55, 55) or Color3.fromRGB(155, 155, 155)
	sLbl.BackgroundTransparency = 1
	sLbl.TextXAlignment = Enum.TextXAlignment.Left
	sLbl.TextYAlignment = Enum.TextYAlignment.Top

	card.MouseButton1Click:Connect(function() askConfirm(item) end)
end
-- === ВКЛАДКА 2: УТИЛИТЫ ===
local uLay = Instance.new("UIListLayout", pages[2])
uLay.Padding = UDim.new(0, 8)

local function utilBtn(txt, primary)
	local b = Instance.new("TextButton", pages[2])
	b.Size = UDim2.new(1, 0, 0, 38)
	b.Text = txt
	b.Font = Enum.Font.GothamBold
	b.TextSize = 12
	b.BackgroundColor3 = primary and Color3.fromRGB(245, 245, 245) or Color3.fromRGB(22, 22, 22)
	b.TextColor3 = primary and Color3.fromRGB(10, 10, 10) or Color3.fromRGB(240, 240, 240)
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
	local st = Instance.new("UIStroke", b)
	st.Color = primary and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(65, 65, 65)
	st.Thickness = 1
	return b
end

local bReload = utilBtn("🔄 Перезагрузить лаунчер (Обновить с GitHub)", true)
local bCopy = utilBtn("📋 Скопировать PlaceId (" .. tostring(game.PlaceId) .. ")", false)
local bRejoin = utilBtn("🚪 Перезайти на этот сервер (Rejoin)", false)
local bHop = utilBtn("🌐 Сменить сервер (Server Hop)", false)

bReload.MouseButton1Click:Connect(function()
	bReload.Text = "Обновление..."
	pcall(function() loadstring(game:HttpGet(BASE .. "Loader.lua"))() end)
end)

bCopy.MouseButton1Click:Connect(function()
	if setclipboard then
		setclipboard(tostring(game.PlaceId))
		bCopy.Text = "PlaceId скопирован!"
		task.wait(1.2)
		bCopy.Text = "📋 Скопировать PlaceId (" .. tostring(game.PlaceId) .. ")"
	end
end)

bRejoin.MouseButton1Click:Connect(function()
	bRejoin.Text = "Переподключение..."
	TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LP)
end)

bHop.MouseButton1Click:Connect(function()
	bHop.Text = "Поиск сервера..."
	local ok, data = pcall(function()
		return HttpService:JSONDecode(game:HttpGet("https://roblox.com" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=50"))
	end)
	if ok and data and data.data then
		for _, srv in ipairs(data.data) do
			if srv.id ~= game.JobId and srv.playing < srv.maxPlayers then
				TeleportService:TeleportToPlaceInstance(game.PlaceId, srv.id, LP)
				return
			end
		end
	end
	bHop.Text = "Другой сервер не найден"
	task.wait(1.5)
	bHop.Text = "🌐 Сменить сервер (Server Hop)"
end)

-- === ВКЛАДКА 3: ПРОФИЛЬ И СТАТИСТИКА ===
local pCard = Instance.new("Frame", pages[3])
pCard.Size = UDim2.new(1, 0, 0, 96)
pCard.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
Instance.new("UICorner", pCard).CornerRadius = UDim.new(0, 10)
local pSt = Instance.new("UIStroke", pCard)
pSt.Color = Color3.fromRGB(60, 60, 60)
pSt.Thickness = 1

local av = Instance.new("ImageLabel", pCard)
av.Size = UDim2.new(0, 72, 0, 72)
av.Position = UDim2.new(0, 12, 0, 12)
av.BackgroundColor3 = Color3.fromRGB(32, 32, 32)
Instance.new("UICorner", av).CornerRadius = UDim.new(1, 0)
pcall(function()
	av.Image = Players:GetUserThumbnailAsync(LP.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
end)

local gameName = "Неизвестная игра"
pcall(function() gameName = MarketplaceService:GetProductInfo(game.PlaceId).Name end)

local pInfo = Instance.new("TextLabel", pCard)
pInfo.Size = UDim2.new(1, -104, 1, -16)
pInfo.Position = UDim2.new(0, 96, 0, 8)
pInfo.BackgroundTransparency = 1
pInfo.TextColor3 = Color3.fromRGB(240, 240, 240)
pInfo.Font = Enum.Font.GothamSemibold
pInfo.TextSize = 12
pInfo.TextXAlignment = Enum.TextXAlignment.Left
pInfo.TextYAlignment = Enum.TextYAlignment.Top
pInfo.TextWrapped = true
pInfo.Text = string.format("Игрок: %s\nUserId: %d\nИгра: %s\nPlaceId: %d", LP.Name, LP.UserId, gameName, game.PlaceId)

local fpsLbl = Instance.new("TextLabel", pages[3])
fpsLbl.Size = UDim2.new(1, 0, 0, 34)
fpsLbl.Position = UDim2.new(0, 0, 0, 106)
fpsLbl.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
fpsLbl.TextColor3 = Color3.fromRGB(200, 200, 200)
fpsLbl.Font = Enum.Font.GothamBold
fpsLbl.TextSize = 12
fpsLbl.Text = "FPS: Расчёт..."
Instance.new("UICorner", fpsLbl).CornerRadius = UDim.new(0, 8)

-- === ЕДИНЫЙ ЦИКЛ АНИМАЦИЙ И FPS ===
local frames, fTimer = 0, 0
local animConn
animConn = RunService.RenderStepped:Connect(function(dt)
	if not SG.Parent then animConn:Disconnect() return end

	StrokeGrad.Rotation = (StrokeGrad.Rotation + dt * 65) % 360

	if M.Visible then
		for _, pt in ipairs(dots) do
			local ny = pt.obj.Position.Y.Scale - pt.spd * dt
			if ny < -0.05 then ny = 1.05 end
			pt.obj.Position = UDim2.new(pt.obj.Position.X.Scale, 0, ny, 0)
		end
	end

	frames = frames + 1
	fTimer = fTimer + dt
	if fTimer >= 0.5 then
		fpsLbl.Text = string.format("Текущий FPS: %d", math.floor(frames / fTimer))
		frames, fTimer = 0, 0
	end
end)
