local P,CG,MS=game:GetService("Players"),game:GetService("CoreGui"),game:GetService("MarketplaceService")
local LP=P.LocalPlayer
local BASE="https://".."raw.".."githubusercontent"..".com/ilianazarov2011-ui/CoolHub/main/"

-- Список скриптов в хабе (новые игры добавляются сюда одной строкой)
local scripts={
	{name="Dark SFOTH (BigJoinRU & 75x)",file="DarkSFOTH.lua",primary=true}
}

if CG:FindFirstChild("CoolHub_Loader") then CG.CoolHub_Loader:Destroy() end

local SG=Instance.new("ScreenGui",CG)
SG.Name="CoolHub_Loader"

local M=Instance.new("Frame",SG)
M.Size=UDim2.new(0,275,0,265)
M.Position=UDim2.new(0.5,-137,0.22,0)
M.BackgroundColor3=Color3.fromRGB(12,12,12)
M.Active=true
M.Draggable=true
Instance.new("UICorner",M).CornerRadius=UDim.new(0,10)

local S=Instance.new("UIStroke",M)
S.Color=Color3.fromRGB(245,245,245)
S.Thickness=1.5

local Grad=Instance.new("UIGradient",M)
Grad.Color=ColorSequence.new(Color3.fromRGB(26,26,26),Color3.fromRGB(8,8,8))
Grad.Rotation=90

local H=Instance.new("Frame",M)
H.Size=UDim2.new(1,0,0,34)
H.BackgroundColor3=Color3.fromRGB(22,22,22)
H.BorderSizePixel=0
Instance.new("UICorner",H).CornerRadius=UDim.new(0,10)

local T=Instance.new("TextLabel",H)
T.Size=UDim2.new(1,-36,1,0)
T.Position=UDim2.new(0,10,0,0)
T.Text="COOLHUB // LAUNCHER"
T.TextColor3=Color3.fromRGB(255,255,255)
T.BackgroundTransparency=1
T.TextXAlignment=Enum.TextXAlignment.Left
T.Font=Enum.Font.GothamBlack
T.TextSize=12

local CloseBtn=Instance.new("TextButton",H)
CloseBtn.Size=UDim2.new(0,26,0,26)
CloseBtn.Position=UDim2.new(1,-30,0,4)
CloseBtn.Text="X"
CloseBtn.Font=Enum.Font.GothamBold
CloseBtn.TextSize=12
CloseBtn.BackgroundColor3=Color3.fromRGB(245,245,245)
CloseBtn.TextColor3=Color3.fromRGB(10,10,10)
Instance.new("UICorner",CloseBtn).CornerRadius=UDim.new(0,6)
CloseBtn.MouseButton1Click:Connect(function() SG:Destroy() end)

-- Информация об игроке и текущей игре
local gameName="Неизвестная игра"
pcall(function() gameName=MS:GetProductInfo(game.PlaceId).Name end)

local Info=Instance.new("TextLabel",M)
Info.Size=UDim2.new(0.92,0,0,34)
Info.Position=UDim2.new(0.04,0,0,38)
Info.Text="Игрок: "..LP.Name.." | Игра: "..gameName
Info.TextColor3=Color3.fromRGB(185,185,185)
Info.BackgroundTransparency=1
Info.Font=Enum.Font.GothamSemibold
Info.TextSize=11
Info.TextWrapped=true
Info.TextXAlignment=Enum.TextXAlignment.Left

-- Прокручиваемый список всех скриптов хаба
local Scroll=Instance.new("ScrollingFrame",M)
Scroll.Size=UDim2.new(0.92,0,1,-118)
Scroll.Position=UDim2.new(0.04,0,0,76)
Scroll.BackgroundTransparency=1
Scroll.BorderSizePixel=0
Scroll.ScrollBarThickness=3
Scroll.ScrollBarImageColor3=Color3.fromRGB(245,245,245)
Scroll.AutomaticCanvasSize=Enum.AutomaticSize.Y
Scroll.CanvasSize=UDim2.new(0,0,0,0)

local Pad=Instance.new("UIPadding",Scroll)
Pad.PaddingTop=UDim.new(0,2)
Pad.PaddingLeft=UDim.new(0,1)
Pad.PaddingRight=UDim.new(0,5)

local Lay=Instance.new("UIListLayout",Scroll)
Lay.Padding=UDim.new(0,6)

local function runScript(fileName,btn)
	btn.Text="Загрузка..."
	local ok,err=pcall(function()
		loadstring(game:HttpGet(BASE..fileName))()
	end)
	if ok then
		SG:Destroy()
	else
		btn.Text="Ошибка загрузки!"
		warn("[CoolHub] "..tostring(err))
		task.wait(1.5)
		btn.Text="Повторить запуск"
	end
end

for _,item in ipairs(scripts) do
	local b=Instance.new("TextButton",Scroll)
	b.Size=UDim2.new(1,0,0,32)
	b.Text=item.name
	b.Font=Enum.Font.GothamBold
	b.TextSize=11
	b.BackgroundColor3=item.primary and Color3.fromRGB(245,245,245) or Color3.fromRGB(26,26,26)
	b.TextColor3=item.primary and Color3.fromRGB(10,10,10) or Color3.fromRGB(245,245,245)
	Instance.new("UICorner",b).CornerRadius=UDim.new(0,6)
	local st=Instance.new("UIStroke",b)
	st.Color=item.primary and Color3.fromRGB(255,255,255) or Color3.fromRGB(75,75,75)
	st.Thickness=1
	b.MouseButton1Click:Connect(function() runScript(item.file,b) end)
end

-- Нижняя кнопка копирования PlaceId
local CopyBtn=Instance.new("TextButton",M)
CopyBtn.Size=UDim2.new(0.92,0,0,28)
CopyBtn.Position=UDim2.new(0.04,0,1,-34)
CopyBtn.Text="Скопировать PlaceId ("..tostring(game.PlaceId)..")"
CopyBtn.Font=Enum.Font.GothamSemibold
CopyBtn.TextSize=11
CopyBtn.BackgroundColor3=Color3.fromRGB(24,24,24)
CopyBtn.TextColor3=Color3.fromRGB(220,220,220)
Instance.new("UICorner",CopyBtn).CornerRadius=UDim.new(0,6)
local cSt=Instance.new("UIStroke",CopyBtn)
cSt.Color=Color3.fromRGB(75,75,75)
cSt.Thickness=1

CopyBtn.MouseButton1Click:Connect(function()
	if setclipboard then
		setclipboard(tostring(game.PlaceId))
		CopyBtn.Text="Скопировано!"
		task.wait(1.2)
		CopyBtn.Text="Скопировать PlaceId ("..tostring(game.PlaceId)..")"
	end
end)
