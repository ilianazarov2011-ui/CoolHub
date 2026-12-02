local P,CG,Run,Lighting=game:GetService("Players"),game:GetService("CoreGui"),game:GetService("RunService"),game:GetService("Lighting")
local LP=P.LocalPlayer

if CG:FindFirstChild("CoolHub_AM") then CG.CoolHub_AM:Destroy() end

local SG=Instance.new("ScreenGui",CG)
SG.Name="CoolHub_AM"

local M=Instance.new("Frame",SG)
M.Size=UDim2.new(0,275,0,305)
M.Position=UDim2.new(0.5,-137,0.18,0)
M.BackgroundColor3=Color3.fromRGB(12,12,12)
M.Active=true
M.Draggable=true
Instance.new("UICorner",M).CornerRadius=UDim.new(0,9)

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
Instance.new("UICorner",H).CornerRadius=UDim.new(0,9)

local T=Instance.new("TextLabel",H)
T.Size=UDim2.new(1,-36,1,0)
T.Position=UDim2.new(0,10,0,0)
T.Text="COOLHUB // AFTERMATH"
T.TextColor3=Color3.fromRGB(255,255,255)
T.BackgroundTransparency=1
T.TextXAlignment=Enum.TextXAlignment.Left
T.Font=Enum.Font.GothamBlack
T.TextSize=11

local MB=Instance.new("TextButton",H)
MB.Size=UDim2.new(0,26,0,26)
MB.Position=UDim2.new(1,-30,0,4)
MB.Text="—"
MB.Font=Enum.Font.GothamBold
MB.TextSize=12
MB.BackgroundColor3=Color3.fromRGB(245,245,245)
MB.TextColor3=Color3.fromRGB(10,10,10)
Instance.new("UICorner",MB).CornerRadius=UDim.new(0,6)

local B=Instance.new("Frame",M)
B.Size=UDim2.new(1,0,1,-34)
B.Position=UDim2.new(0,0,0,34)
B.BackgroundTransparency=1

local min=false
MB.MouseButton1Click:Connect(function()
	min=not min
	B.Visible=not min
	M.Size=min and UDim2.new(0,275,0,34) or UDim2.new(0,275,0,305)
	MB.Text=min and "+" or "—"
end)

local tabs,pgs={},{}
local function switchTab(idx)
	for j=1,2 do
		pgs[j].Visible=(j==idx)
		tabs[j].BackgroundColor3=(j==idx) and Color3.fromRGB(245,245,245) or Color3.fromRGB(26,26,26)
		tabs[j].TextColor3=(j==idx) and Color3.fromRGB(10,10,10) or Color3.fromRGB(210,210,210)
	end
end

for i,n in ipairs({"Визуал и Свет","Авто-помощь"}) do
	local tb=Instance.new("TextButton",B)
	tb.Size=UDim2.new(0.46,0,0,26)
	tb.Position=UDim2.new(0.03+(i-1)*0.48,0,0,6)
	tb.Text=n
	tb.Font=Enum.Font.GothamBold
	tb.TextSize=10
	Instance.new("UICorner",tb).CornerRadius=UDim.new(0,6)

	local sc=Instance.new("ScrollingFrame",B)
	sc.Size=UDim2.new(0.94,0,1,-42)
	sc.Position=UDim2.new(0.03,0,0,38)
	sc.BackgroundTransparency=1
	sc.BorderSizePixel=0
	sc.ScrollBarThickness=3
	sc.ScrollBarImageColor3=Color3.fromRGB(245,245,245)
	sc.AutomaticCanvasSize=Enum.AutomaticSize.Y
	sc.CanvasSize=UDim2.new(0,0,0,0)

	local pad=Instance.new("UIPadding",sc)
	pad.PaddingTop=UDim.new(0,2)
	pad.PaddingBottom=UDim.new(0,6)
	pad.PaddingRight=UDim.new(0,6)

	local lay=Instance.new("UIListLayout",sc)
	lay.Padding=UDim.new(0,5)
	pgs[i]=sc

	tabs[i]=tb
	tb.MouseButton1Click:Connect(function() switchTab(i) end)
end
switchTab(1)

local function btn(p,t,white)
	local b=Instance.new("TextButton",p)
	b.Size=UDim2.new(1,0,0,29)
	b.Text=t
	b.Font=Enum.Font.GothamSemibold
	b.TextSize=10
	b.BackgroundColor3=white and Color3.fromRGB(245,245,245) or Color3.fromRGB(24,24,24)
	b.TextColor3=white and Color3.fromRGB(10,10,10) or Color3.fromRGB(240,240,240)
	Instance.new("UICorner",b).CornerRadius=UDim.new(0,6)
	local st=Instance.new("UIStroke",b)
	st.Color=white and Color3.fromRGB(255,255,255) or Color3.fromRGB(68,68,68)
	st.Thickness=1
	return b
end

local function tog(b,s,t)
	b.Text=t..(s and ": ON" or ": OFF")
	b.BackgroundColor3=s and Color3.fromRGB(245,245,245) or Color3.fromRGB(24,24,24)
	b.TextColor3=s and Color3.fromRGB(10,10,10) or Color3.fromRGB(240,240,240)
end

local st={espItems=false,fullbright=false,cleanScreen=false,nearClick=false,autoTool=false}

-- === ВКЛАДКА 1: БЕЗОПАСНЫЙ ВИЗУАЛ ===
local bBright=btn(pgs[1],"Яркий свет (Fullbright): OFF",true)
local bClean=btn(pgs[1],"Убрать затемнение от инфекции: OFF",false)
local bEspI=btn(pgs[1],"ESP Молотка и объектов: OFF",false)

local oldAmb,oldOut,oldBright=Lighting.Ambient,Lighting.OutdoorAmbient,Lighting.Brightness
bBright.MouseButton1Click:Connect(function()
	st.fullbright=not st.fullbright tog(bBright,st.fullbright,"Яркий свет (Fullbright)")
	if st.fullbright then
		Lighting.Ambient=Color3.new(1,1,1) Lighting.OutdoorAmbient=Color3.new(1,1,1) Lighting.Brightness=2 Lighting.FogEnd=100000
	else
		Lighting.Ambient=oldAmb Lighting.OutdoorAmbient=oldOut Lighting.Brightness=oldBright
	end
end)

bClean.MouseButton1Click:Connect(function() st.cleanScreen=not st.cleanScreen tog(bClean,st.cleanScreen,"Убрать затемнение от инфекции") end)

bEspI.MouseButton1Click:Connect(function()
	st.espItems=not st.espItems tog(bEspI,st.espItems,"ESP Молотка и объектов")
	if not st.espItems then
		for _,v in ipairs(workspace:GetDescendants()) do if v:IsA("Highlight") and v.Name=="AM_ItemESP" then v:Destroy() end end
	end
end)

-- === ВКЛАДКА 2: ЛЕГИТИМНЫЙ АВТО-БЕГ И АВТО-КЛИК ===
local bNear=btn(pgs[2],"Авто-нажатие вблизи (Дверь/Вентиль): OFF",true)
local bTool=btn(pgs[2],"Авто-удар тулом в руке (Молоток/Ключ): OFF",false)
local bWalkDoor=btn(pgs[2],"Авто-бег к двери убежища",false)
local bWalkGen=btn(pgs[2],"Авто-бег к щитку / генератору",false)
local bWalkValve=btn(pgs[2],"Авто-бег к вентилю (Слив воды)",false)

bNear.MouseButton1Click:Connect(function() st.nearClick=not st.nearClick tog(bNear,st.nearClick,"Авто-нажатие вблизи") end)
bTool.MouseButton1Click:Connect(function() st.autoTool=not st.autoTool tog(bTool,st.autoTool,"Авто-удар тулом в руке") end)

local function walkToObj(targetObj,toolKws)
	local c=LP.Character
	local h=c and c:FindFirstChildOfClass("Humanoid")
	local bp=LP:FindFirstChild("Backpack")
	if not h or not targetObj then return end

	if toolKws and bp then
		for _,tl in ipairs(bp:GetChildren()) do
			if tl:IsA("Tool") then
				for _,kw in ipairs(toolKws) do
					if string.find(string.lower(tl.Name),kw) then h:EquipTool(tl) break end
				end
			end
		end
	end

	local posPart=targetObj:IsA("BasePart") and targetObj or (targetObj:IsA("Model") and (targetObj.PrimaryPart or targetObj:FindFirstChildWhichIsA("BasePart")))
	if posPart then
		h:MoveTo(posPart.Position)
	end
end

bWalkDoor.MouseButton1Click:Connect(function()
	local g=workspace:FindFirstChild("Game")
	walkToObj(g and g:FindFirstChild("Door"),{"hammer","молоток"})
end)

bWalkGen.MouseButton1Click:Connect(function()
	local g=workspace:FindFirstChild("Game")
	walkToObj(g and (g:FindFirstChild("Powergrid") or g:FindFirstChild("Generator")),{"wrench","ключ"})
end)

bWalkValve.MouseButton1Click:Connect(function()
	local g=workspace:FindFirstChild("Game")
	walkToObj(g and g:FindFirstChild("Valve"),nil)
end)

local timer=0
Run.Heartbeat:Connect(function(dt)
	local c=LP.Character
	local r=c and c:FindFirstChild("HumanoidRootPart")
	if not r then return end

	if st.cleanScreen then
		for _,fx in ipairs(Lighting:GetChildren()) do
			if fx:IsA("ColorCorrectionEffect") then fx.Enabled=false end
		end
	end

	if st.autoTool then
		local tl=c:FindFirstChildOfClass("Tool")
		if tl then pcall(function() tl:Activate() end) end
	end

	timer=timer+dt
	if timer>=0.35 then
		timer=0

		local inf=LP:FindFirstChild("Infected")
		if inf then
			T.Text=string.format("AFTERMATH // ИНФЕКЦИЯ: %d%%",math.floor(inf.Value))
		end

		if st.nearClick then
			for _,v in ipairs(workspace:GetDescendants()) do
				if v:IsA("ClickDetector") and v.Parent and v.Parent:IsA("BasePart") then
					if (v.Parent.Position-r.Position).Magnitude<=9 then
						pcall(function() fireclickdetector(v) end)
					end
				end
			end
		end

		local g=workspace:FindFirstChild("Game")
		if g and st.espItems then
			for _,obj in ipairs(g:GetChildren()) do
				if not obj:FindFirstChildOfClass("Humanoid") and not obj:FindFirstChild("AM_ItemESP") then
					local hl=Instance.new("Highlight",obj)
					hl.Name="AM_ItemESP"
					hl.FillColor=Color3.fromRGB(255,220,60)
					hl.FillTransparency=0.65
				end
			end
		end
	end
end)
