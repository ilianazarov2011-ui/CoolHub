local P,CG,RS,Run,Lighting=game:GetService("Players"),game:GetService("CoreGui"),game:GetService("ReplicatedStorage"),game:GetService("RunService"),game:GetService("Lighting")
local LP=P.LocalPlayer

if CG:FindFirstChild("CoolHub_AM") then CG.CoolHub_AM:Destroy() end

local SG=Instance.new("ScreenGui",CG)
SG.Name="CoolHub_AM"

local M=Instance.new("Frame",SG)
M.Size=UDim2.new(0,280,0,340)
M.Position=UDim2.new(0.5,-140,0.16,0)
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
T.TextSize=12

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
	M.Size=min and UDim2.new(0,280,0,34) or UDim2.new(0,280,0,340)
	MB.Text=min and "+" or "—"
end)

local tabs,pgs={},{}
local function switchTab(idx)
	for j=1,3 do
		pgs[j].Visible=(j==idx)
		tabs[j].BackgroundColor3=(j==idx) and Color3.fromRGB(245,245,245) or Color3.fromRGB(26,26,26)
		tabs[j].TextColor3=(j==idx) and Color3.fromRGB(10,10,10) or Color3.fromRGB(210,210,210)
	end
end

for i,n in ipairs({"Автопилот","Защита","Движение"}) do
	local tb=Instance.new("TextButton",B)
	tb.Size=UDim2.new(0.305,0,0,26)
	tb.Position=UDim2.new(0.03+(i-1)*0.318,0,0,6)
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

local st={autoDoor=false,autoGen=false,autoValve=false,antiInfect=false,espMonster=false,infStats=false,infLight=false,fullbright=false,spd=false,noclip=false,fly=false}
local busy=false

-- === ВКЛАДКА 1: АВТОПИЛОТ УБЕЖИЩА ===
cat(pgs[1],"🔨 СТАРТ И ПОЛНЫЙ АВТОМАТ")
local bTakeHammer=btn(pgs[1],"Взять Молоток с пола (Старт игры)",true)
local bHideGen=btn(pgs[1],"Спрятаться в генераторной + закрыть дверь",false)
local bAutoDoor=btn(pgs[1],"Авто-доски на дверь (раз в 1 сек): OFF",false)
local bAutoGen=btn(pgs[1],"Авто-починка генератора (15 сек): OFF",false)
local bAutoValve=btn(pgs[1],"Авто-слив воды (крутить вентиль): OFF",false)

cat(pgs[1],"⚡ РУЧНЫЕ ДЕЙСТВИЯ В 1 КЛИК")
local bNowDoor=btn(pgs[1],"Заколотить дверь сейчас",false)
local bNowGen=btn(pgs[1],"Починить генератор сейчас (Ключом)",false)
local bNowValve=btn(pgs[1],"Слить воду сейчас (Вентиль)",false)

local function equipByKw(keywords)
	local c=LP.Character
	local h=c and c:FindFirstChildOfClass("Humanoid")
	local bp=LP:FindFirstChild("Backpack")
	if not c or not h then return nil end
	for _,tl in ipairs(c:GetChildren()) do
		if tl:IsA("Tool") then
			for _,kw in ipairs(keywords) do if string.find(string.lower(tl.Name),kw) then return tl end end
		end
	end
	if bp then
		for _,tl in ipairs(bp:GetChildren()) do
			if tl:IsA("Tool") then
				for _,kw in ipairs(keywords) do
					if string.find(string.lower(tl.Name),kw) then h:EquipTool(tl) task.wait(0.08) return tl end
				end
			end
		end
	end
	return nil
end

local evFolder=RS:FindFirstChild("Events")
local function doTask(targetObj,toolKws,remoteName)
	if busy then return end
	local r=LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
	if not r then return end
	busy=true
	local oldCF=r.CFrame
	local tl=toolKws and equipByKw(toolKws)
	if targetObj then
		local posPart=targetObj:IsA("BasePart") and targetObj or (targetObj:IsA("Model") and (targetObj.PrimaryPart or targetObj:FindFirstChildWhichIsA("BasePart")))
		if posPart then
			r.CFrame=posPart.CFrame*CFrame.new(0,1.5,2.2)
			task.wait(0.12)
		end
		if tl then pcall(function() tl:Activate() end) end
		for _,v in ipairs(targetObj:GetDescendants()) do
			if v:IsA("ClickDetector") then pcall(function() fireclickdetector(v) end)
			elseif v:IsA("ProximityPrompt") then pcall(function() fireproximityprompt(v) end) end
		end
	end
	if remoteName and evFolder and evFolder:FindFirstChild(remoteName) then
		pcall(function() evFolder[remoteName]:FireServer() end)
	end
	task.wait(0.15)
	r.CFrame=oldCF
	busy=false
end

-- Подобрать молоток с пола в начале игры
bTakeHammer.MouseButton1Click:Connect(function()
	local r=LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
	local bp=LP:FindFirstChild("Backpack")
	if not r or not bp then return end
	for _,obj in ipairs(workspace:GetDescendants()) do
		local n=string.lower(obj.Name)
		if string.find(n,"hammer") or string.find(n,"молоток") then
			if obj:IsA("Tool") then pcall(function() obj.Parent=bp end)
			elseif obj:IsA("ClickDetector") then pcall(function() fireclickdetector(obj) end)
			elseif obj:IsA("ProximityPrompt") then pcall(function() fireproximityprompt(obj) end)
			elseif obj:IsA("TouchTransmitter") and obj.Parent then pcall(function() firetouchinterest(r,obj.Parent,0) firetouchinterest(r,obj.Parent,1) end) end
		end
	end
end)

-- Спрятаться в комнате с генератором (для 3-5 утра и 6 утра) и закрыть дверь щитка/комнаты
bHideGen.MouseButton1Click:Connect(function()
	local r=LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
	local g=workspace:FindFirstChild("Game")
	if not r or not g then return end
	local gen=g:FindFirstChild("Generator") or g:FindFirstChild("Powergrid")
	if gen then
		local p=gen:IsA("BasePart") and gen or (gen:IsA("Model") and (gen.PrimaryPart or gen:FindFirstChildWhichIsA("BasePart")))
		if p then r.CFrame=p.CFrame*CFrame.new(0,2,2) end
	end
	local pgDoor=g:FindFirstChild("Powergrid") and g.Powergrid:FindFirstChild("Powergrid_Door") and g.Powergrid.Powergrid_Door:FindFirstChild("door")
	if pgDoor and pgDoor:IsA("ClickDetector") then pcall(function() fireclickdetector(pgDoor) end) end
end)

bAutoDoor.MouseButton1Click:Connect(function() st.autoDoor=not st.autoDoor tog(bAutoDoor,st.autoDoor,"Авто-доски на дверь (1 сек)") end)
bAutoGen.MouseButton1Click:Connect(function() st.autoGen=not st.autoGen tog(bAutoGen,st.autoGen,"Авто-починка генератора (15 сек)") end)
bAutoValve.MouseButton1Click:Connect(function() st.autoValve=not st.autoValve tog(bAutoValve,st.autoValve,"Авто-слив воды (вентиль)") end)

bNowDoor.MouseButton1Click:Connect(function() local g=workspace:FindFirstChild("Game") doTask(g and g:FindFirstChild("Door"),{"hammer","молоток"},nil) end)
bNowGen.MouseButton1Click:Connect(function() local g=workspace:FindFirstChild("Game") doTask(g and (g:FindFirstChild("Generator") or g:FindFirstChild("Powergrid")),{"wrench","ключ"},"RepairGenerator") end)
bNowValve.MouseButton1Click:Connect(function() local g=workspace:FindFirstChild("Game") doTask(g and g:FindFirstChild("Valve"),nil,"RepairPipe") end)
-- === ВКЛАДКА 2: ЗАЩИТА ОТ ИНФЕКЦИИ И РАДАР ===
cat(pgs[2],"☣️ ИММУНИТЕТ И ВИДИМОСТЬ")
local bAntiInf=btn(pgs[2],"Анти-Инфекция (Не заражаться в темноте): OFF",true)
local bEspM=btn(pgs[2],"ESP Мутанта за дверью: OFF",false)
local bStats=btn(pgs[2],"Бесконечные Кислород и Спринт: OFF",false)
local bLight=btn(pgs[2],"Бесконечный заряд фонарика: OFF",false)
local bBright=btn(pgs[2],"Яркий свет (Убрать темноту): OFF",false)

bAntiInf.MouseButton1Click:Connect(function() st.antiInfect=not st.antiInfect tog(bAntiInf,st.antiInfect,"Анти-Инфекция (Иммунитет)") end)
bStats.MouseButton1Click:Connect(function() st.infStats=not st.infStats tog(bStats,st.infStats,"Бесконечные Кислород и Спринт") end)
bLight.MouseButton1Click:Connect(function() st.infLight=not st.infLight tog(bLight,st.infLight,"Бесконечный заряд фонарика") end)

bEspM.MouseButton1Click:Connect(function()
	st.espMonster=not st.espMonster tog(bEspM,st.espMonster,"ESP Мутанта за дверью")
	if not st.espMonster then
		for _,v in ipairs(workspace:GetDescendants()) do if v:IsA("Highlight") and v.Name=="AM_MonsterESP" then v:Destroy() end end
	end
end)

local oldAmb,oldOut,oldBright=Lighting.Ambient,Lighting.OutdoorAmbient,Lighting.Brightness
bBright.MouseButton1Click:Connect(function()
	st.fullbright=not st.fullbright tog(bBright,st.fullbright,"Яркий свет (Убрать темноту)")
	if st.fullbright then
		Lighting.Ambient=Color3.new(1,1,1) Lighting.OutdoorAmbient=Color3.new(1,1,1) Lighting.Brightness=2 Lighting.FogEnd=100000
	else
		Lighting.Ambient=oldAmb Lighting.OutdoorAmbient=oldOut Lighting.Brightness=oldBright
	end
end)

-- === ВКЛАДКА 3: ДВИЖЕНИЕ И ТЕЛЕПОРТЫ ===
local bSpd=btn(pgs[3],"Быстрый бег (Скорость 25): OFF",true)
local bNoclip=btn(pgs[3],"Сквозь стены (Noclip): OFF",false)
local bFly=btn(pgs[3],"Полёт (Fly Джойстик): OFF",false)
local bTpDoor=btn(pgs[3],"ТП к двери убежища",false)
local bTpValve=btn(pgs[3],"ТП к вентилю (Слив воды)",false)

bSpd.MouseButton1Click:Connect(function()
	st.spd=not st.spd tog(bSpd,st.spd,"Быстрый бег (Скорость 25)")
	local h=LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
	if h and not st.spd then h.WalkSpeed=16 end
end)

bNoclip.MouseButton1Click:Connect(function()
	st.noclip=not st.noclip tog(bNoclip,st.noclip,"Сквозь стены (Noclip)")
	if not st.noclip and LP.Character then
		for _,v in ipairs(LP.Character:GetDescendants()) do if v:IsA("BasePart") then v.CanCollide=true end end
	end
end)

local flyBV,flyBG
bFly.MouseButton1Click:Connect(function()
	st.fly=not st.fly tog(bFly,st.fly,"Полёт (Fly Джойстик)")
	local c=LP.Character local r=c and c:FindFirstChild("HumanoidRootPart") local h=c and c:FindFirstChildOfClass("Humanoid")
	if st.fly and r and h then
		h.PlatformStand=true
		flyBG=Instance.new("BodyGyro",r) flyBG.P=9e4 flyBG.MaxTorque=Vector3.new(9e9,9e9,9e9) flyBG.CFrame=r.CFrame
		flyBV=Instance.new("BodyVelocity",r) flyBV.Velocity=Vector3.zero flyBV.MaxForce=Vector3.new(9e9,9e9,9e9)
	else
		if flyBV then flyBV:Destroy() flyBV=nil end
		if flyBG then flyBG:Destroy() flyBG=nil end
		if h then h.PlatformStand=false end
	end
end)

local function tpToObj(obj)
	local r=LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
	if not r or not obj then return end
	if obj:IsA("BasePart") then r.CFrame=obj.CFrame+Vector3.new(0,3,0)
	elseif obj:IsA("Model") then
		local p=obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")
		if p then r.CFrame=p.CFrame+Vector3.new(0,3,0) end
	end
end

bTpDoor.MouseButton1Click:Connect(function() local g=workspace:FindFirstChild("Game") tpToObj(g and g:FindFirstChild("Door")) end)
bTpValve.MouseButton1Click:Connect(function() local g=workspace:FindFirstChild("Game") tpToObj(g and g:FindFirstChild("Valve")) end)

-- === ЕДИНЫЙ ЦИКЛ ВЫЖИВАНИЯ AFTERMATH ===
local doorT,genT,valveT,espT=0,0,0,0
Run.Heartbeat:Connect(function(dt)
	local c=LP.Character local r=c and c:FindFirstChild("HumanoidRootPart") local h=c and c:FindFirstChildOfClass("Humanoid")
	if not r or not h then return end

	if st.spd and h.WalkSpeed<25 then h.WalkSpeed=25 end
	if st.noclip then for _,v in ipairs(c:GetDescendants()) do if v:IsA("BasePart") then v.CanCollide=false end end end

	if st.fly and flyBV and flyBG then
		local cam=workspace.CurrentCamera
		flyBG.CFrame=cam.CFrame
		flyBV.Velocity=(h.MoveDirection.Magnitude>0) and (cam.CFrame.LookVector*42) or Vector3.zero
	end

	-- Защита от инфекции (обнуляем Infected и убираем затемнение экрана)
	if st.antiInfect then
		local inf=LP:FindFirstChild("Infected")
		if inf and inf.Value>0 then inf.Value=0 end
		for _,fx in ipairs(Lighting:GetChildren()) do
			if fx:IsA("ColorCorrectionEffect") and string.find(string.lower(fx.Name),"infect") then
				fx.Enabled=false
			end
		end
	end

	if st.infStats then
		local oxy=LP:FindFirstChild("Oxygen") if oxy then oxy.Value=100 end
		local spr=LP:FindFirstChild("Sprint") if spr then spr.Value=100 end
	end

	if st.infLight then
		local ds=c:FindFirstChild("DrainSpeed") if ds then ds.Value=0 end
		local rc=c:FindFirstChild("RechargeCooldown") if rc then rc.Value=0 end
		local ch=c:FindFirstChild("Charge") if ch then ch.Value=100 end
	end

	-- 1. Проверка и заколачивание двери каждую 1 секунду
	if st.autoDoor then
		doorT=doorT+dt
		if doorT>=1.0 then
			doorT=0
			local g=workspace:FindFirstChild("Game")
			task.spawn(function() doTask(g and g:FindFirstChild("Door"),{"hammer","молоток"},nil) end)
		end
	end

	-- 2. Починка генератора каждые 14 секунд (чуть быстрее цикла поломки в 15 сек)
	if st.autoGen then
		genT=genT+dt
		if genT>=14.0 then
			genT=0
			local g=workspace:FindFirstChild("Game")
			task.spawn(function() doTask(g and (g:FindFirstChild("Generator") or g:FindFirstChild("Powergrid")),{"wrench","ключ"},"RepairGenerator") end)
		end
	end

	-- 3. Прокрутка вентиля каждые 8 секунд для слива воды
	if st.autoValve then
		valveT=valveT+dt
		if valveT>=8.0 then
			valveT=0
			local g=workspace:FindFirstChild("Game")
			task.spawn(function() doTask(g and g:FindFirstChild("Valve"),nil,"RepairPipe") end)
		end
	end

	-- Показ уровня инфекции в шапке и ESP мутанта
	espT=espT+dt
	if espT>=0.5 then
		espT=0
		local inf=LP:FindFirstChild("Infected")
		if inf then
			T.Text=string.format("AFTERMATH // ИНФЕКЦИЯ: %d%%",math.floor(inf.Value))
		end
		local g=workspace:FindFirstChild("Game")
		if g and st.espMonster then
			for _,m in ipairs(g:GetDescendants()) do
				if m:IsA("Model") and m:FindFirstChildOfClass("Humanoid") and not P:GetPlayerFromCharacter(m) and not m:FindFirstChild("AM_MonsterESP") then
					local hl=Instance.new("Highlight",m) hl.Name="AM_MonsterESP" hl.FillColor=Color3.fromRGB(255,30,30) hl.OutlineColor=Color3.new(1,1,1) hl.FillTransparency=0.35
				end
			end
		end
	end
end)
