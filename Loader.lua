local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local MarketplaceService = game:GetService("MarketplaceService")
local UserInputService = game:GetService("UserInputService")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LP = Players.LocalPlayer
local BASE = "https://".."raw.".."githubusercontent"..".com/ilianazarov2011-ui/CoolHub/main/"

local scripts = {
	{
		name = "Dark SFOTH",
		desc = "Образы BigJoinRU & 75x, бой и троллинг",
		file = "DarkSFOTH.lua",
		placeIds = { 114899836055363 }
	},
	{
		name = "AFTERMATH",
		desc = "Автопилот убежища, ремонт, анти-инфекция",
		file = "Aftermath.lua",
		placeIds = { 112900328111176, 100915453230971 }
	},
	{
		name = "Universal Troll",
		desc = "Полёт на джойстике, Noclip, флинг, Тыквусы",
		file = "Universal.lua",
		placeIds = { 0 }
	}
}

local guiParent = (type(gethui) == "function" and gethui()) or CoreGui
if not pcall(function() return guiParent.Name end) then
	guiParent = LP:WaitForChild("PlayerGui")
end
if guiParent:FindFirstChild("CoolHub_Loader") then
	guiParent.CoolHub_Loader:Destroy()
end

local SG = Instance.new("ScreenGui")
SG.Name = "CoolHub_Loader"
SG.ResetOnSpawn = false
SG.Parent = guiParent

local M = Instance.new("Frame", SG)
M.Size = UDim2.new(0, 560, 0, 380)
M.Position = UDim2.new(0.5, 0, 0.5, 0)
M.AnchorPoint = Vector2.new(0.5, 0.5)
M.BackgroundColor3 = Color3.fromRGB(11, 11, 11)
Instance.new("UICorner", M).CornerRadius = UDim.new(0, 14)

local UIScale = Instance.new("UIScale", M)
local cam = workspace.CurrentCamera
if cam and cam.ViewportSize.X < 620 then
	UIScale.Scale = math.clamp(cam.ViewportSize.X / 620, 0.72, 1)
end

local S = Instance.new("UIStroke", M)
S.Color = Color3.fromRGB(245, 245, 245)
S.Thickness = 1.6

local Grad = Instance.new("UIGradient", M)
Grad.Color = ColorSequence.new(Color3.fromRGB(24, 24, 24), Color3.fromRGB(8, 8, 8))
Grad.Rotation = 90

-- Шапка
local H = Instance.new("Frame", M)
H.Size = UDim2.new(1, 0, 0, 46)
H.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
H.BorderSizePixel = 0
Instance.new("UICorner", H).CornerRadius = UDim.new(0, 14)

local dragging, dragInput, dragStart, startPos
H.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPos = M.Position
		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then dragging = false end
		end)
	end
end)
H.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
		dragInput = input
	end
end)
UserInputService.InputChanged:Connect(function(input)
	if input == dragInput and dragging then
		local delta = input.Position - dragStart
		M.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
	end
end)

local T = Instance.new("TextLabel", H)
T.Size = UDim2.new(1, -60, 1, 0)
T.Position = UDim2.new(0, 16, 0, 0)
T.Text = "COOLHUB // ULTIMATE LAUNCHER"
T.TextColor3 = Color3.fromRGB(255, 255, 255)
T.BackgroundTransparency = 1
T.TextXAlignment = Enum.TextXAlignment.Left
T.Font = Enum.Font.GothamBlack
T.TextSize = 15

local CloseBtn = Instance.new("TextButton", H)
CloseBtn.Size = UDim2.new(0, 32, 0, 32)
CloseBtn.Position = UDim2.new(1, -40, 0, 7)
CloseBtn.Text = "X"
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 14
CloseBtn.BackgroundColor3 = Color3.fromRGB(245, 245, 245)
CloseBtn.TextColor3 = Color3.fromRGB(10, 10, 10)
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 8)
CloseBtn.MouseButton1Click:Connect(function() SG:Destroy() end)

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
		tabs[j].BackgroundColor3 = (j == idx) and Color3.fromRGB(245, 245, 245) or Color3.fromRGB(24, 24, 24)
		tabs[j].TextColor3 = (j == idx) and Color3.fromRGB(10, 10, 10) or Color3.fromRGB(215, 215, 215)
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

-- === ВКЛАДКА 1: ВСЕ СКРИПТЫ (СЕТКА 2 КОЛОНКИ) ===
local grid = Instance.new("UIGridLayout", pages[1])
grid.CellSize = UDim2.new(0.485, 0, 0, 74)
grid.CellPadding = UDim2.new(0.03, 0, 0, 10)
grid.SortOrder = Enum.SortOrder.LayoutOrder

local isLoading = false
local function runScript(item, titleLbl, subLbl)
	if isLoading then return end
	isLoading = true
	titleLbl.Text = "Загрузка..."
	subLbl.Text = item.file

	local ok, err = pcall(function()
		local code = game:HttpGet(BASE .. item.file)
		local fn, cErr = loadstring(code)
		if not fn then error(cErr) end
		fn()
	end)

	if ok then
		SG:Destroy()
	else
		titleLbl.Text = "Ошибка!"
		subLbl.Text = "См. консоль F9"
		warn("[CoolHub] " .. tostring(err))
		task.wait(1.6)
		local isRec = table.find(item.placeIds, game.PlaceId) ~= nil
		titleLbl.Text = isRec and ("★ " .. item.name) or item.name
		subLbl.Text = item.desc
		isLoading = false
	end
end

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

	local tLbl = Instance.new("TextLabel", card)
	tLbl.Size = UDim2.new(1, -16, 0, 24)
	tLbl.Position = UDim2.new(0, 10, 0, 8)
	tLbl.Text = isRec and ("★ " .. item.name) or item.name
	tLbl.Font = Enum.Font.GothamBlack
	tLbl.TextSize = 13
	tLbl.TextColor3 = isRec and Color3.fromRGB(10, 10, 10) or Color3.fromRGB(245, 245, 245)
	tLbl.BackgroundTransparency = 1
	tLbl.TextXAlignment = Enum.TextXAlignment.Left

	local sLbl = Instance.new("TextLabel", card)
	sLbl.Size = UDim2.new(1, -16, 0, 32)
	sLbl.Position = UDim2.new(0, 10, 0, 34)
	sLbl.Text = item.desc
	sLbl.Font = Enum.Font.GothaGotham
	sLbl.TextSize = 11
	sLbl.TextWrapped = true
	sLbl.TextColor3 = isRec and Color3.fromRGB(55, 55, 55) or Color3.fromRGB(155, 155, 155)
	sLbl.BackgroundTransparency = 1
	sLbl.TextXAlignment = Enum.TextXAlignment.Left
	sLbl.TextYAlignment = Enum.TextYAlignment.Top

	card.MouseButton1Click:Connect(function() runScript(item, tLbl, sLbl) end)
end

-- === ФУНКЦИЯ ВСТРОЕННОГО ДАМПЕРА ОБЪЕКТОВ ===
local function openObjectDumper()
	if guiParent:FindFirstChild("CoolHub_Dumper") then
		guiParent.CoolHub_Dumper:Destroy()
	end

	local DSG = Instance.new("ScreenGui", guiParent)
	DSG.Name = "CoolHub_Dumper"
	DSG.ResetOnSpawn = false

	local Main = Instance.new("Frame", DSG)
	Main.Size = UDim2.new(0, 480, 0, 340)
	Main.Position = UDim2.new(0.5, 0, 0.5, 0)
	Main.AnchorPoint = Vector2.new(0.5, 0.5)
	Main.BackgroundColor3 = Color3.fromRGB(14, 14, 14)
	Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 12)
	local Stroke = Instance.new("UIStroke", Main)
	Stroke.Color = Color3.fromRGB(240, 240, 240)
	Stroke.Thickness = 1.4

	if cam and cam.ViewportSize.X < 540 then
		local sc = Instance.new("UIScale", Main)
		sc.Scale = math.clamp(cam.ViewportSize.X / 540, 0.72, 1)
	end

	local Top = Instance.new("Frame", Main)
	Top.Size = UDim2.new(1, 0, 0, 40)
	Top.BackgroundColor3 = Color3.fromRGB(22, 22, 22)
	Instance.new("UICorner", Top).CornerRadius = UDim.new(0, 12)

	local dDrag, dInput, dStart, dPos
	Top.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dDrag = true
			dStart = input.Position
			dPos = Main.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then dDrag = false end
			end)
		end
	end)
	Top.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dInput = input
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if input == dInput and dDrag then
			local delta = input.Position - dStart
			Main.Position = UDim2.new(dPos.X.Scale, dPos.X.Offset + delta.X, dPos.Y.Scale, dPos.Y.Offset + delta.Y)
		end
	end)

	local Title = Instance.new("TextLabel", Top)
	Title.Size = UDim2.new(1, -50, 1, 0)
	Title.Position = UDim2.new(0, 14, 0, 0)
	Title.Text = "COOLHUB // OBJECT DUMPER"
	Title.TextColor3 = Color3.fromRGB(255, 255, 255)
	Title.BackgroundTransparency = 1
	Title.TextXAlignment = Enum.TextXAlignment.Left
	Title.Font = Enum.Font.GothamBlack
	Title.TextSize = 14

	local Close = Instance.new("TextButton", Top)
	Close.Size = UDim2.new(0, 28, 0, 28)
	Close.Position = UDim2.new(1, -34, 0, 6)
	Close.Text = "X"
	Close.Font = Enum.Font.GothamBold
	Close.TextSize = 13
	Close.BackgroundColor3 = Color3.fromRGB(240, 240, 240)
	Close.TextColor3 = Color3.fromRGB(10, 10, 10)
	Instance.new("UICorner", Close).CornerRadius = UDim.new(0, 6)
	Close.MouseButton1Click:Connect(function() DSG:Destroy() end)

	local SearchBox = Instance.new("TextBox", Main)
	SearchBox.Size = UDim2.new(1, -24, 0, 32)
	SearchBox.Position = UDim2.new(0, 12, 0, 48)
	SearchBox.PlaceholderText = "Поиск по названию или классу (Remote, Door, Sword)..."
	SearchBox.Text = ""
	SearchBox.BackgroundColor3 = Color3.fromRGB(24, 24, 24)
	SearchBox.TextColor3 = Color3.fromRGB(255, 255, 255)
	SearchBox.PlaceholderColor3 = Color3.fromRGB(130, 130, 130)
	SearchBox.Font = Enum.Font.Gotham
	SearchBox.TextSize = 12
	SearchBox.ClearTextOnFocus = false
	Instance.new("UICorner", SearchBox).CornerRadius = UDim.new(0, 8)

	local Scroll = Instance.new("ScrollingFrame", Main)
	Scroll.Size = UDim2.new(1, -24, 1, -138)
	Scroll.Position = UDim2.new(0, 12, 0, 88)
	Scroll.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
	Scroll.BorderSizePixel = 0
	Scroll.ScrollBarThickness = 4
	Scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	Scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
	Instance.new("UICorner", Scroll).CornerRadius = UDim.new(0, 8)

	local ListLay = Instance.new("UIListLayout", Scroll)
	ListLay.Padding = UDim.new(0, 4)
	local Pad = Instance.new("UIPadding", Scroll)
	Pad.PaddingTop = UDim.new(0, 6)
	Pad.PaddingLeft = UDim.new(0, 6)
	Pad.PaddingRight = UDim.new(0, 6)

	local Bot = Instance.new("Frame", Main)
	Bot.Size = UDim2.new(1, -24, 0, 36)
	Bot.Position = UDim2.new(0, 12, 1, -44)
	Bot.BackgroundTransparency = 1

	local function makeBtn(txt, posScale, sizeScale, primary)
		local b = Instance.new("TextButton", Bot)
		b.Size = UDim2.new(sizeScale, -4, 1, 0)
		b.Position = UDim2.new(posScale, 2, 0, 0)
		b.Text = txt
		b.Font = Enum.Font.GothamBold
		b.TextSize = 11
		b.BackgroundColor3 = primary and Color3.fromRGB(245, 245, 245) or Color3.fromRGB(26, 26, 26)
		b.TextColor3 = primary and Color3.fromRGB(10, 10, 10) or Color3.fromRGB(240, 240, 240)
		Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
		return b
	end

	local BtnScanAll = makeBtn("Сканировать всё", 0, 0.33, true)
	local BtnRemotes = makeBtn("Только Remotes", 0.33, 0.33, false)
	local BtnCopyAll = makeBtn("Копировать дамп", 0.66, 0.34, false)

	local dumpedLines = {}

	local function renderList(filterText)
		for _, child in ipairs(Scroll:GetChildren()) do
			if child:IsA("TextButton") then child:Destroy() end
		end
		local q = string.lower(filterText or "")
		local shown = 0
		for _, entry in ipairs(dumpedLines) do
			if q == "" or string.find(string.lower(entry.full), q, 1, true) then
				shown = shown + 1
				if shown > 150 then break end
				local item = Instance.new("TextButton", Scroll)
				item.Size = UDim2.new(1, 0, 0, 28)
				item.BackgroundColor3 = Color3.fromRGB(26, 26, 26)
				item.Text = "  [" .. entry.class .. "] " .. entry.path
				item.TextColor3 = Color3.fromRGB(230, 230, 230)
				item.Font = Enum.Font.Code
				item.TextSize = 11
				item.TextXAlignment = Enum.TextXAlignment.Left
				item.TextTruncate = Enum.TextTruncate.AtEnd
				Instance.new("UICorner", item).CornerRadius = UDim.new(0, 6)

				item.MouseButton1Click:Connect(function()
					if setclipboard then
						setclipboard(entry.path)
						local old = item.Text
						item.Text = "  Скопировано в буфер!"
						item.TextColor3 = Color3.fromRGB(120, 255, 140)
						task.wait(0.8)
						if item.Parent then
							item.Text = old
							item.TextColor3 = Color3.fromRGB(230, 230, 230)
						end
					end
				end)
			end
		end
	end

	local interestingClasses = {
		RemoteEvent = true,
		RemoteFunction = true,
		BindableEvent = true,
		Tool = true,
		ProximityPrompt = true,
		ClickDetector = true,
		Model = true,
		Folder = true,
		IntValue = true,
		NumberValue = true,
		BoolValue = true,
		StringValue = true
	}

	local function scan(onlyRemotes)
		dumpedLines = {}
		local targets = { workspace, ReplicatedStorage, LP:FindFirstChild("Backpack"), LP:FindFirstChild("PlayerGui") }
		for _, root in ipairs(targets) do
			if root then
				for _, obj in ipairs(root:GetDescendants()) do
					local cls = obj.ClassName
					local match = onlyRemotes and (cls == "RemoteEvent" or cls == "RemoteFunction") or interestingClasses[cls]
					if match then
						local path = "game." .. obj:GetFullName()
						table.insert(dumpedLines, {
							class = cls,
							path = path,
							full = "[" .. cls .. "] " .. path
						})
					end
				end
			end
		end
		renderList(SearchBox.Text)
	end

	BtnScanAll.MouseButton1Click:Connect(function()
		BtnScanAll.Text = "Сканирую..."
		task.wait(0.05)
		scan(false)
		BtnScanAll.Text = "Найдено: " .. #dumpedLines
	end)
	BtnRemotes.MouseButton1Click:Connect(function()
		BtnRemotes.Text = "Поиск..."
		task.wait(0.05)
		scan(true)
		BtnRemotes.Text = "Remotes: " .. #dumpedLines
	end)

	BtnCopyAll.MouseButton1Click:Connect(function()
		if setclipboard and #dumpedLines > 0 then
			local out = {}
			for _, v in ipairs(dumpedLines) do
				table.insert(out, v.full)
			end
			setclipboard(table.concat(out, "\n"))
			BtnCopyAll.Text = "Скопировано!"
			task.wait(1.2)
			BtnCopyAll.Text = "Копировать дамп"
		end
	end)

	SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
		renderList(SearchBox.Text)
	end)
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

local bDumper = utilBtn("🔍 Открыть Object Dumper (Поиск объектов)", true)
local bReload = utilBtn("🔄 Перезагрузить лаунчер (Обновить с GitHub)", false)
local bCopy = utilBtn("📋 Скопировать PlaceId (" .. tostring(game.PlaceId) .. ")", false)
local bRejoin = utilBtn("🚪 Перезайти на этот сервер (Rejoin)", false)
local bHop = utilBtn("🌐 Сменить сервер (Server Hop)", false)

bDumper.MouseButton1Click:Connect(function()
	openObjectDumper()
end)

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

local frames, fTimer = 0, 0
RunService.RenderStepped:Connect(function(dt)
	if not SG.Parent then return end
	frames = frames + 1
	fTimer = fTimer + dt
	if fTimer >= 0.5 then
		fpsLbl.Text = string.format("Текущий FPS: %d", math.floor(frames / fTimer))
		frames, fTimer = 0, 0
	end
end)
