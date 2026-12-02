local P,CG,RS,Run,Lighting=game:GetService("Players"),game:GetService("CoreGui"),game:GetService("ReplicatedStorage"),game:GetService("RunService"),game:GetService("Lighting")
local LP=P.LocalPlayer

if CG:FindFirstChild("CoolHub_AM") then CG.CoolHub_AM:Destroy() end

local SG=Instance.new("ScreenGui",CG)
SG.Name="CoolHub_AM"

local M=Instance.new("Frame",SG)
M.Size=UDim2.new(0,275,0,330)
M.Position=UDim2.new(0.5,-137,0.17,0)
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
	M.Size=min and UDim2.new(0,275,0,34) or UDim2.new(0,275,0,330)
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

for i,n in ipairs({"Убежище","Ремонт и ТП","Движение"}) do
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

local st={espMonster=false,alarm=false,infStats=false,infLight=false,fullbright=false,autoRepair=false,spd=false,noclip=false,fly=false}

-- === ВКЛАДКА 1: УБЕЖИЩЕ И ЗАЩИТА ===
cat(pgs[1],"🛡️ ВЫЖИВАНИЕ И РАДАР")
local bEspM=btn(pgs[1],"ESP Мутанта (Workspace.Game): OFF",true)
local bAlarm=btn(pgs[1],"Тревога при приближении монстра: OFF",false)
local bStats=btn(pgs[1],"Бесконечные Кислород и Спринт: OFF",false)
local bLight=btn(pgs[1],"Бесконечный заряд фонарика: OFF",false)
local bBright=btn(pgs[1],"Яркий свет (Fullbright): OFF",false)

bEspM.MouseButton1Click:Connect(function()
	st.espMonster=not st.espMonster
	tog(bEspM,st.espMonster,"ESP Мутанта (Workspace.Game)")
	if not st.espMonster then
		for _,v in ipairs(workspace:GetDescendants()) do if v:IsA("Highlight") and v.Name=="AM_MonsterESP" then v:Destroy() end end
	end
end)

bAlarm.MouseButton1Click:Connect(function() st.alarm=not st.alarm tog(bAlarm,st.alarm,"Тревога при приближении монстра") end)
bStats.MouseButton1Click:Connect(function() st.infStats=not st.infStats tog(bStats,st.infStats,"Бесконечные Кислород и Спринт") end)

bLight.MouseButton1Click:Connect(function()
	st.infLight=not st.infLight
	tog(bLight,st.infLight,"Бесконечный заряд фонарика")
	local c=LP.Character
	if st.infLight and c then
		local ds=c:FindFirstChild("DrainSpeed") if ds then ds.Value=0 end
		local rc=c:FindFirstChild("RechargeCooldown") if rc then rc.Value=0 end
		local cs=c:FindFirstChild("ChargeSpeed") if cs then cs.Value=50 end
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

-- === ВКЛАДКА 2: МГНОВЕННЫЙ РЕМОНТ И ДВЕРИ ===
cat(pgs[2],"🔧 РЕМОНТ УБЕЖИЩА (REMOTES)")
local bRepGen=btn(pgs[2],"Починить Генератор (RepairGenerator)",true)
local bRepGrid=btn(pgs[2],"Починить Щиток (RepairPowergrid)",false)
local bRepPipe=btn(pgs[2],"Починить Трубу (RepairPipe)",false)
local bAutoRep=btn(pgs[2],"Авто-ремонт всего (Цикл): OFF",false)

cat(pgs[2],"🚪 УПРАВЛЕНИЕ ДВЕРЯМИ И ВЕНТИЛЕМ")
local bDoor=btn(pgs[2],"Открыть / Закрыть дверь убежища",false)
local bGridDoor=btn(pgs[2],"Открыть / Закрыть дверь щитка",false)
local bValve=btn(pgs[2],"Покрутить вентиль (Valve)",false)

local evFolder=RS:FindFirstChild("Events")
local function fireEv(name)
	local ev=evFolder and evFolder:FindFirstChild(name)
	if ev and ev:IsA("RemoteEvent") then pcall(function() ev:FireServer() end) end
end

bRepGen.MouseButton1Click:Connect(function() fireEv("RepairGenerator") end)
bRepGrid.MouseButton1Click:Connect(function() fireEv("RepairPowergrid") end)
bRepPipe.MouseButton1Click:Connect(function() fireEv("RepairPipe") end)
bAutoRep.MouseButton1Click:Connect(function() st.autoRepair=not st.autoRepair tog(bAutoRep,st.autoRepair,"Авто-ремонт всего (Цикл)") end)

bDoor.MouseButton1Click:Connect(function()
	local g=workspace:FindFirstChild("Game")
	local det=g and g:FindFirstChild("Door") and g.Door:FindFirstChild("Door") and g.Door.Door:FindFirstChild("Detector")
	if det and det:IsA("ClickDetector") then pcall(function() fireclickdetector(det) end) end
end)

bGridDoor.MouseButton1Click:Connect(function()
	local g=workspace:FindFirstChild("Game")
	local det=g and g:FindFirstChild("Powergrid") and g.Powergrid:FindFirstChild("Powergrid_Door") and g.Powergrid.Powergrid_Door:FindFirstChild("door")
	if det and det:IsA("ClickDetector") then pcall(function() fireclickdetector(det) end) end
end)

bValve.MouseButton1Click:Connect(function()
	local g=workspace:FindFirstChild("Game")
	local det=g and g:FindFirstChild("Valve") and g.Valve:FindFirstChild("Valve")
	if det and det:IsA("ClickDetector") then pcall(function() fireclickdetector(det) end) end
end)
-- === ВКЛАДКА 3: ДВИЖЕНИЕ И ТЕЛЕПОРТЫ ===
local bSpd=btn(pgs[3],"Быстрый бег (Скорость 25): OFF",true)
local bNoclip=btn(pgs[3],"Сквозь стены (Noclip): OFF",false)
local bFly=btn(pgs[3],"Полёт (Fly Джойстик): OFF",false)
local bTpDoor=btn(pgs[3],"ТП к двери убежища",false)
local bTpGrid=btn(pgs[3],"ТП к щитку (Powergrid)",false)
local bTpValve=btn(pgs[3],"ТП к вентилю (Valve)",false)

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
bTpGrid.MouseButton1Click:Connect(function() local g=workspace:FindFirstChild("Game") tpToObj(g and g:FindFirstChild("Powergrid")) end)
bTpValve.MouseButton1Click:Connect(function() local g=workspace:FindFirstChild("Game") tpToObj(g and g:FindFirstChild("Valve")) end)

-- === РАБОЧИЙ ЦИКЛ AFTERMATH ===
local espTimer,repTimer=0,0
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

	-- Удержание кислорода (Oxygen), стамины (Sprint) и заряда фонарика
	if st.infStats then
		local oxy=LP:FindFirstChild("Oxygen") if oxy then oxy.Value=100 end
		local spr=LP:FindFirstChild("Sprint") if spr then spr.Value=100 end
	end

	if st.infLight then
		local ds=c:FindFirstChild("DrainSpeed") if ds and ds.Value~=0 then ds.Value=0 end
		local rc=c:FindFirstChild("RechargeCooldown") if rc and rc.Value~=0 then rc.Value=0 end
	end

	-- Авто-ремонт генератора, щитка и трубы раз в 2 секунды
	if st.autoRepair then
		repTimer=repTimer+dt
		if repTimer>=2 then
			repTimer=0
			fireEv("RepairGenerator")
			fireEv("RepairPowergrid")
			fireEv("RepairPipe")
		end
	end

	-- Отслеживание монстра внутри Workspace.Game
	espTimer=espTimer+dt
	if espTimer>=0.4 then
		espTimer=0
		local g=workspace:FindFirstChild("Game")
		local minDist=math.huge
		if g then
			for _,m in ipairs(g:GetChildren()) do
				if m:IsA("Model") and m:FindFirstChildOfClass("Humanoid") then
					local mr=m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart")
					if mr then
						local d=(mr.Position-r.Position).Magnitude
						if d<minDist then minDist=d end
					end
					if st.espMonster and not m:FindFirstChild("AM_MonsterESP") then
						local hl=Instance.new("Highlight",m)
						hl.Name="AM_MonsterESP"
						hl.FillColor=Color3.fromRGB(255,30,30)
						hl.OutlineColor=Color3.new(1,1,1)
						hl.FillTransparency=0.35
					end
				end
			end
		end

		if st.alarm and minDist<45 then
			T.Text=string.format("⚠️ МУТАНТ РЯДОМ: %d м!",math.floor(minDist))
			T.TextColor3=Color3.fromRGB(255,75,75)
		else
			T.Text="COOLHUB // AFTERMATH"
			T.TextColor3=Color3.fromRGB(255,255,255)
		end
	end
end)
