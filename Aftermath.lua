local P,CG,RS,Run,Lighting=game:GetService("Players"),game:GetService("CoreGui"),game:GetService("ReplicatedStorage"),game:GetService("RunService"),game:GetService("Lighting")
local LP=P.LocalPlayer

if CG:FindFirstChild("CoolHub_AM") then CG.CoolHub_AM:Destroy() end

local SG=Instance.new("ScreenGui",CG)
SG.Name="CoolHub_AM"

local M=Instance.new("Frame",SG)
M.Size=UDim2.new(0,285,0,340)
M.Position=UDim2.new(0.5,-142,0.16,0)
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
	M.Size=min and UDim2.new(0,285,0,34) or UDim2.new(0,285,0,340)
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

for i,n in ipairs({"Защита и Читы","Монитор Игры"}) do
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

local function cat(p,text)
	local l=Instance.new("TextLabel",p)
	l.Size=UDim2.new(1,0,0,22)
	l.Text="  "..text
	l.Font=Enum.Font.GothamBlack
	l.TextSize=10
	l.TextColor3=Color3.fromRGB(255,255,255)
	l.BackgroundColor3=Color3.fromRGB(38,38,38)
	l.TextXAlignment=Enum.TextXAlignment.Left
	Instance.new("UICorner",l).CornerRadius=UDim.new(0,5)
	return l
end

local function btn(p,t,white)
	local b=Instance.new("TextButton",p)
	b.Size=UDim2.new(1,0,0,28)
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

local st={noInfect=false,autoAction=false,infLight=false,fullbright=false,softSprint=false,espAll=false}

pcall(function()
	if hookmetamethod and getnamecallmethod then
		local oldNamecall
		oldNamecall=hookmetamethod(game,"__namecall",function(self,...)
			local method=getnamecallmethod()
			if st.noInfect and (method=="FireServer" or method=="Fire") then
				local n=tostring(self.Name)
				if n=="GameEnd_NotGood" or n=="InfectionDeath" then
					return nil
				end
			end
			return oldNamecall(self,...)
		end)
	end
end)

cat(pgs[1],"☣️ ЗАЩИТА И ИНСТРУМЕНТЫ")
local bGrabHammer=btn(pgs[1],"Взять Молоток с пола (Дистанционно)",true)
local bNoInf=btn(pgs[1],"Анти-Инфекция (Сброс + Свет ламп): OFF",false)
local bAutoAct=btn(pgs[1],"Авто-починка / Доски / Вентиль вблизи: OFF",false)
local bLight=btn(pgs[1],"Бесконечный фонарик (Без разряда): OFF",false)
local bBright=btn(pgs[1],"Яркий свет (Fullbright): OFF",false)
local bSprint=btn(pgs[1],"Мягкий спринт (Без кика скорости): OFF",false)
local bEsp=btn(pgs[1],"Подсветить все точки (Рамки + Метки): OFF",false)

bGrabHammer.MouseButton1Click:Connect(function()
	local g=workspace:FindFirstChild("Game")
	local hm=g and g:FindFirstChild("Hammer")
	local cd=hm and hm:FindFirstChildOfClass("ClickDetector")
	if cd then
		pcall(function() fireclickdetector(cd) end)
		bGrabHammer.Text="Молоток подобран!"
	else
		bGrabHammer.Text="Молоток уже в инвентаре"
	end
	task.wait(1.5)
	bGrabHammer.Text="Взять Молоток с пола (Дистанционно)"
end)

bNoInf.MouseButton1Click:Connect(function()
	st.noInfect=not st.noInfect
	tog(bNoInf,st.noInfect,"Анти-Инфекция (Сброс + Лампы)")
end)

bAutoAct.MouseButton1Click:Connect(function() st.autoAction=not st.autoAction tog(bAutoAct,st.autoAction,"Авто-действие вблизи") end)

bLight.MouseButton1Click:Connect(function()
	st.infLight=not st.infLight
	tog(bLight,st.infLight,"Бесконечный фонарик")
	local c=LP.Character
	local fl=c and c:FindFirstChild("Flashlight")
	local cfg=fl and fl:FindFirstChild("Settings")
	if cfg then
		if cfg:FindFirstChild("DrainSpeed") then cfg.DrainSpeed.Value=st.infLight and 0 or 2 end
		if cfg:FindFirstChild("RechargeCooldown") then cfg.RechargeCooldown.Value=st.infLight and 0 or 3 end
		if cfg:FindFirstChild("ChargeSpeed") then cfg.ChargeSpeed.Value=st.infLight and 50 or 1 end
	end
end)

local oldAmb,oldOut,oldBright=Lighting.Ambient,Lighting.OutdoorAmbient,Lighting.Brightness
bBright.MouseButton1Click:Connect(function()
	st.fullbright=not st.fullbright tog(bBright,st.fullbright,"Яркий свет (Fullbright)")
	if st.fullbright then
		Lighting.Ambient=Color3.new(1,1,1) Lighting.OutdoorAmbient=Color3.new(1,1,1) Lighting.Brightness=2 Lighting.FogEnd=100000
	else
		Lighting.Ambient=oldAmb Lighting.OutdoorAmbient=oldOut Lighting.Brightness=oldBright
	end
end)

bSprint.MouseButton1Click:Connect(function() st.softSprint=not st.softSprint tog(bSprint,st.softSprint,"Мягкий спринт") end)
local function addMarker(obj,labelText,col)
	if not obj then return end
	local part=obj:IsA("BasePart") and obj or (obj:IsA("Model") and (obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart",true))) or obj:FindFirstChildWhichIsA("BasePart",true)
	if not part or part:FindFirstChild("AM_SafeMark") then return end

	local box=Instance.new("SelectionBox",part)
	box.Name="AM_SafeMark"
	box.Adornee=part
	box.Color3=col
	box.LineThickness=0.05

	local bg=Instance.new("BillboardGui",part)
	bg.Name="AM_SafeMark"
	bg.Adornee=part
	bg.Size=UDim2.new(0,120,0,26)
	bg.AlwaysOnTop=true

	local tx=Instance.new("TextLabel",bg)
	tx.Size=UDim2.new(1,0,1,0)
	tx.BackgroundTransparency=1
	tx.Text=labelText
	tx.TextColor3=col
	tx.TextStrokeTransparency=0.2
	tx.Font=Enum.Font.GothamBlack
	tx.TextSize=11
end

bEsp.MouseButton1Click:Connect(function()
	st.espAll=not st.espAll tog(bEsp,st.espAll,"Подсветить все точки")
	local g=workspace:FindFirstChild("Game")
	if not g then return end
	for _,v in ipairs(g:GetDescendants()) do
		if v.Name=="AM_SafeMark" then v:Destroy() end
	end
	if st.espAll then
		addMarker(g:FindFirstChild("Generator") and g.Generator:FindFirstChild("GenFixPart") or g:FindFirstChild("Generator"),"⚡ ГЕНЕРАТОР",Color3.fromRGB(255,225,50))
		addMarker(g:FindFirstChild("NoMovingBack") and g.NoMovingBack:FindFirstChild("FixDoorPart") or g:FindFirstChild("NoMovingBack"),"🚪 ДВЕРЬ (ДОСКИ)",Color3.fromRGB(255,140,40))
		addMarker(g:FindFirstChild("Valve") and g.Valve:FindFirstChild("Valve") or g:FindFirstChild("Valve"),"💧 ВЕНТИЛЬ (ВОДА)",Color3.fromRGB(80,200,255))
		addMarker(g:FindFirstChild("Powergrid") and g.Powergrid:FindFirstChild("Powergrid_Base") and g.Powergrid.Powergrid_Base:FindFirstChild("FixGridPart"),"🔌 ЩИТОК",Color3.fromRGB(180,120,255))
		addMarker(g:FindFirstChild("Hammer"),"🔨 МОЛОТОК",Color3.fromRGB(100,255,120))
	end
end)

-- === ВКЛАДКА 2: ЖИВОЙ МОНИТОР УБЕЖИЩА ===
cat(pgs[2],"📊 ВРЕМЯ, ВОДА И СОБЫТИЯ")
local lblTime=btn(pgs[2],"Время и Вода: Проверка...",false)
local lblEvent=btn(pgs[2],"События: Проверка...",false)
local lblGen=btn(pgs[2],"Генератор: Проверка...",false)
local lblDoor=btn(pgs[2],"Доски на двери: Проверка...",false)
local lblGrid=btn(pgs[2],"Электрощиток: Проверка...",false)

local function autoEquip(toolName)
	local c=LP.Character
	local h=c and c:FindFirstChildOfClass("Humanoid")
	local bp=LP:FindFirstChild("Backpack")
	if not c or not h then return nil end
	local inHand=c:FindFirstChild(toolName)
	if inHand and inHand:IsA("Tool") then return inHand end
	local tl=bp and bp:FindFirstChild(toolName)
	if tl and tl:IsA("Tool") then h:EquipTool(tl) return tl end
	return nil
end

-- === МГНОВЕННЫЙ КАДРОВЫЙ ЦИКЛ ДЛЯ БЛОКИРОВКИ ИНФЕКЦИИ ===
Run.RenderStepped:Connect(function()
	if st.noInfect then
		local inf=LP:FindFirstChild("Infected")
		if inf and inf.Value>0 then inf.Value=0 end

		for _,fx in ipairs(Lighting:GetChildren()) do
			if fx:IsA("ColorCorrectionEffect") or fx:IsA("BlurEffect") then
				fx.Enabled=false
			end
		end
	end
end)

-- === ОСНОВНОЙ РАБОЧИЙ ЦИКЛ ===
local tickT=0
Run.Heartbeat:Connect(function(dt)
	local c=LP.Character
	local r=c and c:FindFirstChild("HumanoidRootPart")
	if not r then return end

	if st.softSprint then
		local spr=LP:FindFirstChild("Sprint")
		if spr and spr.Value<85 then spr.Value=85 end
	end

	tickT=tickT+dt
	if tickT>=0.35 then
		tickT=0

		local inf=LP:FindFirstChild("Infected")
		if inf then
			T.Text=string.format("AFTERMATH // ИНФЕКЦИЯ: %d%%",math.floor(inf.Value))
		end

		local cfg=RS:FindFirstChild("GameConfig")
		if cfg then
			local gt=cfg:FindFirstChild("GameTime") and cfg.GameTime.Value or 0
			local wl=cfg:FindFirstChild("WaterLevel") and cfg.WaterLevel.Value or 0
			lblTime.Text=string.format("Время: %d сек | Вода: %d%%",math.floor(gt),math.floor(wl))

			local evs={}
			if cfg:FindFirstChild("BlackoutActive") and cfg.BlackoutActive.Value then table.insert(evs,"БЛЭКАУТ") end
			if cfg:FindFirstChild("FlickerEvent") and cfg.FlickerEvent.Value then table.insert(evs,"МИГАНИЕ") end
			if cfg:FindFirstChild("FogEvent") and cfg.FogEvent.Value then table.insert(evs,"ТУМАН") end
			lblEvent.Text=(#evs>0) and ("⚠️ "..table.concat(evs,", ")) or "События: Спокойно"
			lblEvent.TextColor3=(#evs>0) and Color3.fromRGB(255,90,90) or Color3.fromRGB(160,255,160)
		end

		local g=workspace:FindFirstChild("Game")
		if g then
			if st.noInfect then
				for _,obj in ipairs(g:GetChildren()) do
					if string.find(obj.Name,"Lamp") and obj:FindFirstChild("IsOn") then
						obj.IsOn.Value=true
					end
				end
			end

			local gen=g:FindFirstChild("Generator")
			local genOn=gen and gen:FindFirstChild("IsOn")
			if genOn then
				lblGen.Text=genOn.Value and "Генератор: РАБОТАЕТ" or "⚠️ ГЕНЕРАТОР СЛОМАН!"
				lblGen.TextColor3=genOn.Value and Color3.fromRGB(120,255,120) or Color3.fromRGB(255,80,80)
			end

			local nmb=g:FindFirstChild("NoMovingBack")
			if nmb then
				local planksOn=0
				for _,ch in ipairs(nmb:GetChildren()) do
					if ch.Name=="Plank" and ch:FindFirstChild("IsOn") and ch.IsOn.Value==true then
						planksOn=planksOn+1
					end
				end
				lblDoor.Text="Доски на двери: "..tostring(planksOn).." / 2"
				lblDoor.TextColor3=(planksOn==2) and Color3.fromRGB(120,255,120) or Color3.fromRGB(255,180,60)
			end

			local pgBase=g:FindFirstChild("Powergrid") and g.Powergrid:FindFirstChild("Powergrid_Base")
			local pgBroken=pgBase and pgBase:FindFirstChild("IsBroken")
			if pgBroken then
				lblGrid.Text=pgBroken.Value and "⚠️ ЩИТОК СЛОМАН!" or "Электрощиток: В норме"
				lblGrid.TextColor3=pgBroken.Value and Color3.fromRGB(255,80,80) or Color3.fromRGB(120,255,120)
			end

			if st.autoAction then
				local genPart=gen and gen:FindFirstChild("GenFixPart")
				if genPart and (genPart.Position-r.Position).Magnitude<=10 then
					local tl=autoEquip("Wrench")
					if tl then pcall(function() tl:Activate() end) end
				end

				local doorPart=nmb and nmb:FindFirstChild("FixDoorPart")
				if doorPart and (doorPart.Position-r.Position).Magnitude<=10 then
					local tl=autoEquip("Hammer")
					if tl then pcall(function() tl:Activate() end) end
				end

				local fixGridPart=pgBase and pgBase:FindFirstChild("FixGridPart")
				if fixGridPart and (fixGridPart.Position-r.Position).Magnitude<=10 then
					local tl=autoEquip("Wrench")
					if tl then pcall(function() tl:Activate() end) end
				end

				local valvePart=g:FindFirstChild("Valve") and g.Valve:FindFirstChild("Valve")
				local valveCd=valvePart and valvePart:FindFirstChildOfClass("ClickDetector")
				if valvePart and valveCd and (valvePart.Position-r.Position).Magnitude<=10 then
					pcall(function() fireclickdetector(valveCd) end)
				end
			end
		end
	end
end)
