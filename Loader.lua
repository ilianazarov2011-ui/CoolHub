local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local MarketplaceService = game:GetService("MarketplaceService")
local UserInputService = game:GetService("UserInputService")

local LP = Players.LocalPlayer
local BASE = "https://".."raw.".."githubusercontent"..".com/ilianazarov2011-ui/CoolHub/main/"

local scripts = {
	{
		name = "Dark SFOTH (BigJoinRU & 75x)",
		desc = "Основной скрипт для режима SFOTH",
		file = "DarkSFOTH.lua",
		placeIds = { 0 }
	},
	{
		name = "AFTERMATH (Убежище и Ремонт)",
		desc = "Автоматизация убежища и ремонта",
		file = "Aftermath.lua",
		placeIds = { 0 }
	}
}

local guiParent = (type(gethui) == "function" and gethui()) or CoreGui
local okParent = pcall(function() return guiParent.Name end)
if not okParent then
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
M.Size = UDim2.new(0, 440, 0, 320)
M.Position = UDim2.new(0.5, 0, 0.5, 0)
M.AnchorPoint = Vector2.new(0.5, 0.5)
M.BackgroundColor3 = Color3.fromRGB(12, 12, 12)
Instance.new("UICorner", M).CornerRadius = UDim.new(0, 12)

local S = Instance.new("UIStroke", M)
S.Color = Color3.fromRGB(245, 245, 245)
S.Thickness = 1.5

local Grad = Instance.new("UIGradient", M)
Grad.Color = ColorSequence.new(Color3.fromRGB(26, 26, 26), Color3.fromRGB(8, 8, 8))
Grad.Rotation = 90

local H = Instance.new("Frame", M)
H.Size = UDim2.new(1, 0, 0, 42)
H.BackgroundColor3 = Color3.fromRGB(22, 22, 22)
H.BorderSizePixel = 0
Instance.new("UICorner", H).CornerRadius = UDim.new(0, 12)

local dragging, dragInput, dragStart, startPos
H.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPos = M.Position
		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				dragging = false
			end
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
T.Size = UDim2.new(1, -50, 1, 0)
T.Position = UDim2.new(0, 14, 0, 0)
T.Text = "COOLHUB // LAUNCHER"
T.TextColor3 = Color3.fromRGB(255, 255, 255)
T.BackgroundTransparency = 1
T.TextXAlignment = Enum.TextXAlignment.Left
T.Font = Enum.Font.GothamBlack
T.TextSize = 14

local CloseBtn = Instance.new("TextButton", H)
CloseBtn.Size = UDim2.new(0, 30, 0, 30)
CloseBtn.Position = UDim2.new(1, -36, 0, 6)
CloseBtn.Text = "X"
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 14
CloseBtn.BackgroundColor3 = Color3.fromRGB(245, 245, 245)
CloseBtn.TextColor3 = Color3.fromRGB(10, 10, 10)
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 8)
CloseBtn.MouseButton1Click:Connect(function() SG:Destroy() end)
local gameName = "Неизвестная игра"
pcall(function() gameName = MarketplaceService:GetProductInfo(game.PlaceId).Name end)

local InfoBox = Instance.new("Frame", M)
InfoBox.Size = UDim2.new(1, -28, 0, 38)
InfoBox.Position = UDim2.new(0, 14, 0, 50)
InfoBox.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
Instance.new("UICorner", InfoBox).CornerRadius = UDim.new(0, 8)
local infoStroke = Instance.new("UIStroke", InfoBox)
infoStroke.Color = Color3.fromRGB(50, 50, 50)
infoStroke.Thickness = 1

local Info = Instance.new("TextLabel", InfoBox)
Info.Size = UDim2.new(1, -16, 1, 0)
Info.Position = UDim2.new(0, 8, 0, 0)
Info.Text = string.format("Игрок: %s   |   Игра: %s   |   ID: %d", LP.Name, gameName, game.PlaceId)
Info.TextColor3 = Color3.fromRGB(200, 200, 200)
Info.BackgroundTransparency = 1
Info.Font = Enum.Font.GothamSemibold
Info.TextSize = 12
Info.TextTruncate = Enum.TextTruncate.AtEnd
Info.TextXAlignment = Enum.TextXAlignment.Left

local SectionTitle = Instance.new("TextLabel", M)
SectionTitle.Size = UDim2.new(1, -28, 0, 18)
SectionTitle.Position = UDim2.new(0, 14, 0, 96)
SectionTitle.Text = "ДОСТУПНЫЕ СКРИПТЫ:"
SectionTitle.TextColor3 = Color3.fromRGB(140, 140, 140)
SectionTitle.BackgroundTransparency = 1
SectionTitle.Font = Enum.Font.GothamBold
SectionTitle.TextSize = 11
SectionTitle.TextXAlignment = Enum.TextXAlignment.Left

local Scroll = Instance.new("ScrollingFrame", M)
Scroll.Size = UDim2.new(1, -28, 1, -168)
Scroll.Position = UDim2.new(0, 14, 0, 118)
Scroll.BackgroundTransparency = 1
Scroll.BorderSizePixel = 0
Scroll.ScrollBarThickness = 4
Scroll.ScrollBarImageColor3 = Color3.fromRGB(245, 245, 245)
Scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
Scroll.CanvasSize = UDim2.new(0, 0, 0, 0)

local Pad = Instance.new("UIPadding", Scroll)
Pad.PaddingTop = UDim.new(0, 2)
Pad.PaddingLeft = UDim.new(0, 1)
Pad.PaddingRight = UDim.new(0, 6)

local Lay = Instance.new("UIListLayout", Scroll)
Lay.Padding = UDim.new(0, 8)

local isLoading = false

local function runScript(item, titleLabel, subLabel)
	if isLoading then return end
	isLoading = true
	titleLabel.Text = "Загрузка скрипта..."
	subLabel.Text = "Подключение к GitHub: " .. item.file

	local ok, err = pcall(function()
		local code = game:HttpGet(BASE .. item.file)
		local fn, compileErr = loadstring(code)
		if not fn then error(compileErr) end
		fn()
	end)

	if ok then
		SG:Destroy()
	else
		titleLabel.Text = "Ошибка загрузки!"
		subLabel.Text = "Проверьте консоль (F9) для деталей"
		warn("[CoolHub] " .. tostring(err))
		task.wait(1.8)
		local isRec = table.find(item.placeIds, game.PlaceId) ~= nil
		titleLabel.Text = isRec and ("★ " .. item.name) or item.name
		subLabel.Text = string.format("Файл: %s  •  %s", item.file, item.desc)
		isLoading = false
	end
end

for _, item in ipairs(scripts) do
	local isRecommended = table.find(item.placeIds, game.PlaceId) ~= nil

	local card = Instance.new("TextButton", Scroll)
	card.Size = UDim2.new(1, 0, 0, 52)
	card.Text = ""
	card.BackgroundColor3 = isRecommended and Color3.fromRGB(245, 245, 245) or Color3.fromRGB(24, 24, 24)
	Instance.new("UICorner", card).CornerRadius = UDim.new(0, 8)

	local st = Instance.new("UIStroke", card)
	st.Color = isRecommended and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(70, 70, 70)
	st.Thickness = 1

	local titleLbl = Instance.new("TextLabel", card)
	titleLbl.Size = UDim2.new(1, -24, 0, 22)
	titleLbl.Position = UDim2.new(0, 12, 0, 6)
	titleLbl.Text = isRecommended and ("★ " .. item.name) or item.name
	titleLbl.Font = Enum.Font.GothamBold
	titleLbl.TextSize = 13
	titleLbl.TextColor3 = isRecommended and Color3.fromRGB(10, 10, 10) or Color3.fromRGB(245, 245, 245)
	titleLbl.BackgroundTransparency = 1
	titleLbl.TextXAlignment = Enum.TextXAlignment.Left

	local subLbl = Instance.new("TextLabel", card)
	subLbl.Size = UDim2.new(1, -24, 0, 16)
	subLbl.Position = UDim2.new(0, 12, 0, 28)
	subLbl.Text = string.format("Файл: %s  •  %s", item.file, item.desc)
	subLbl.Font = Enum.Font.Gotham
	subLbl.TextSize = 11
	subLbl.TextColor3 = isRecommended and Color3.fromRGB(60, 60, 60) or Color3.fromRGB(150, 150, 150)
	subLbl.BackgroundTransparency = 1
	subLbl.TextXAlignment = Enum.TextXAlignment.Left

	card.MouseButton1Click:Connect(function()
		runScript(item, titleLbl, subLbl)
	end)
end

local CopyBtn = Instance.new("TextButton", M)
CopyBtn.Size = UDim2.new(0.5, -18, 0, 32)
CopyBtn.Position = UDim2.new(0, 14, 1, -42)
CopyBtn.Text = "Скопировать PlaceId"
CopyBtn.Font = Enum.Font.GothamSemibold
CopyBtn.TextSize = 12
CopyBtn.BackgroundColor3 = Color3.fromRGB(24, 24, 24)
CopyBtn.TextColor3 = Color3.fromRGB(220, 220, 220)
Instance.new("UICorner", CopyBtn).CornerRadius = UDim.new(0, 8)
local cSt = Instance.new("UIStroke", CopyBtn)
cSt.Color = Color3.fromRGB(70, 70, 70)
cSt.Thickness = 1

CopyBtn.MouseButton1Click:Connect(function()
	if setclipboard then
		setclipboard(tostring(game.PlaceId))
		CopyBtn.Text = "ID скопирован!"
		task.wait(1.2)
		CopyBtn.Text = "Скопировать PlaceId"
	else
		CopyBtn.Text = "Буфер недоступен"
		task.wait(1.2)
		CopyBtn.Text = "Скопировать PlaceId"
	end
end)

local ReloadBtn = Instance.new("TextButton", M)
ReloadBtn.Size = UDim2.new(0.5, -18, 0, 32)
ReloadBtn.Position = UDim2.new(0.5, 4, 1, -42)
ReloadBtn.Text = "Перезагрузить лаунчер"
ReloadBtn.Font = Enum.Font.GothamSemibold
ReloadBtn.TextSize = 12
ReloadBtn.BackgroundColor3 = Color3.fromRGB(24, 24, 24)
ReloadBtn.TextColor3 = Color3.fromRGB(220, 220, 220)
Instance.new("UICorner", ReloadBtn).CornerRadius = UDim.new(0, 8)
local rSt = Instance.new("UIStroke", ReloadBtn)
rSt.Color = Color3.fromRGB(70, 70, 70)
rSt.Thickness = 1

ReloadBtn.MouseButton1Click:Connect(function()
	ReloadBtn.Text = "Обновление..."
	local ok, err = pcall(function()
		loadstring(game:HttpGet(BASE .. "Loader.lua"))()
	end)
	if not ok then
		ReloadBtn.Text = "Ошибка обновления"
		warn("[CoolHub] " .. tostring(err))
		task.wait(1.2)
		ReloadBtn.Text = "Перезагрузить лаунчер"
	end
end)
