local P,CG,Run,Lighting,TS=game:GetService("Players"),game:GetService("CoreGui"),game:GetService("RunService"),game:GetService("Lighting"),game:GetService("TweenService")
local LP=P.LocalPlayer

if CG:FindFirstChild("CoolHub_AM") then CG.CoolHub_AM:Destroy() end

local function clearKickBarriers()
	local kb=workspace:FindFirstChild("KickBarriers")
	if kb then
		for _,v in ipairs(kb:GetDescendants()) do
			if v:IsA("TouchTransmitter") then pcall(function() v:Destroy() end) end
		end
		pcall(function() kb:Destroy() end)
	end
end
clearKickBarriers()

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
	M.Size=min and UDim2.new(0,280,0,34) or UDim2.new(0,280,0,340)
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

for i,n in ipairs({"Убежище","Свет и Статус"}) do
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

local st={autoAction=false,fullbright=false,cleanScreen=false,softSprint=false,espObjects=false}

-- === ВКЛАДКА 1: УБЕЖИЩЕ И БЫСТРЫЙ ПРОЛЁТ (СКОРОСТЬ 70) ===
cat(pgs[1],"🔨 ДЕЙСТВИЯ И ПРОЛЁТ (СКОРОСТЬ 70)")
local bGrabHammer=btn(pgs[1],"Взять Молоток с пола (Дистанционно)",true)
local bAutoAct=btn(pgs[1],"Авто-починка / Доски / Вентиль вблизи: OFF",false)
local bFlyGen=btn(pgs[1],"Подлететь и починить Генератор (Ключ)",false)
local bFlyDoor=btn(pgs[1],"Подлететь и заколотить Дверь (Молоток)",false)
local bFlyValve=btn(pgs[1],"Подлететь и покрутить Вентиль (Вода)",false)
local bFlyGrid=btn(pgs[1],"Подлететь к Щитку (Powergrid)",false)
local bDelKB=btn(pgs[1],"Удалить KickBarriers (Анти-кик стенок)",false)

bDelKB.MouseButton1Click:Connect(function()
	clearKickBarriers()
	bDelKB.Text="KickBarriers удалены!"
	task.wait(1.5)
	bDelKB.Text="Удалить KickBarriers (Анти-кик стенок)"
end)

bGrabHammer.MouseButton1Click:Connect(function()
	local g=workspace:FindFirstChild("Game")
	local hm=g and g:FindFirstChild("Hammer")
	local cd=hm and hm:FindFirstChildOfClass("ClickDetector")
	if cd then
		pcall(function() fireclickdetector(cd) end)
		bGrabHammer.Text="Молоток подобран!"
	else
		bGrabHammer.Text="Молоток уже взят"
	end
	task.wait(1.5)
	bGrabHammer.Text="Взять Молоток с пола (Дистанционно)"
end)

bAutoAct.MouseButton1Click:Connect(function()
	st.autoAction=not st.autoAction
	tog(bAutoAct,st.autoAction,"Авто-действие вблизи")
end)

local function equipTool(name)
	local c=LP.Character
	local h=c and c:FindFirstChildOfClass("Humanoid")
	local bp=LP:FindFirstChild("Backpack")
	if not c or not h then return nil end
	local inHand=c:FindFirstChild(name)
	if inHand and inHand:IsA("Tool") then return inHand end
	local tl=bp and bp:FindFirstChild(name)
	if tl and tl:IsA("Tool") then h:EquipTool(tl) task.wait(0.08) return tl end
	return nil
end

local flyBusy=false
local function flyAndFix(targetObj,toolName)
	if flyBusy then return end
	clearKickBarriers()
	local tool=toolName and equipTool(toolName)

	local c=LP.Character
	local r=c and c:FindFirstChild("HumanoidRootPart")
	local h=c and c:FindFirstChildOfClass("Humanoid")
	if not r or not h or not targetObj then return end

	local posPart=targetObj:IsA("BasePart") and targetObj or (targetObj:IsA("Model") and (targetObj.PrimaryPart or targetObj:FindFirstChildWhichIsA("BasePart")))
	if not posPart then return end

	flyBusy=true
	-- Удерживаем персонажа в воздухе, чтобы он не упал в пустоту за стенами
	local bv=Instance.new("BodyVelocity",r)
	bv.Velocity=Vector3.zero
	bv.MaxForce=Vector3.new(9e9,9e9,9e9)

	local bg=Instance.new("BodyGyro",r)
	bg.P=9e4
	bg.MaxTorque=Vector3.new(9e9,9e9,9e9)
	bg.CFrame=r.CFrame

	local destPos=Vector3.new(posPart.Position.X,posPart.Position.Y+1.5,posPart.Position.Z)
	local dist=(destPos-r.Position).Magnitude
	local duration=math.clamp(dist/70,0.12,2.0)

	local noclipConn=Run.Stepped:Connect(function()
		if c then
			for _,v in ipairs(c:GetDescendants()) do
				if v:IsA("BasePart") then v.CanCollide=false end
			end
		end
	end)

	local tw=TS:Create(r,TweenInfo.new(duration,Enum.EasingStyle.Linear),{CFrame=CFrame.new(destPos)})
	tw:Play()
	tw.Completed:Wait()

	-- Сразу после подлёта чиним / заколачиваем / крутим вентиль
	for i=1,3 do
		if tool then pcall(function() tool:Activate() end) end
		for _,v in ipairs(targetObj:GetDescendants()) do
			if v:IsA("ClickDetector") then pcall(function() fireclickdetector(v) end) end
		end
		if targetObj:FindFirstChildOfClass("ClickDetector") then
			pcall(function() fireclickdetector(targetObj:FindFirstChildOfClass("ClickDetector")) end)
		end
		task.wait(0.12)
	end

	noclipConn:Disconnect()
	bv:Destroy()
	bg:Destroy()
	r.AssemblyLinearVelocity=Vector3.zero
	for _,v in ipairs(c:GetDescendants()) do
		if v:IsA("BasePart") then v.CanCollide=true end
	end
	flyBusy=false
end

bFlyGen.MouseButton1Click:Connect(function()
	local g=workspace:FindFirstChild("Game")
	task.spawn(function() flyAndFix(g and g:FindFirstChild("Generator") and g.Generator:FindFirstChild("GenFixPart"),"Wrench") end)
end)

bFlyDoor.MouseButton1Click:Connect(function()
	local g=workspace:FindFirstChild("Game")
	task.spawn(function() flyAndFix(g and g:FindFirstChild("NoMovingBack") and g.NoMovingBack:FindFirstChild("FixDoorPart"),"Hammer") end)
end)

bFlyValve.MouseButton1Click:Connect(function()
	local g=workspace:FindFirstChild("Game")
	task.spawn(function() flyAndFix(g and g:FindFirstChild("Valve") and g.Valve:FindFirstChild("Valve"),nil) end)
end)

bFlyGrid.MouseButton1Click:Connect(function()
	local g=workspace:FindFirstChild("Game")
	local pg=g and g:FindFirstChild("Powergrid") and g.Powergrid:FindFirstChild("Powergrid_Base")
	task.spawn(function() flyAndFix(pg,nil) end)
end)
-- === ВКЛАДКА 2: СВЕТ И МОНИТОР УБЕЖИЩА ===
cat(pgs[2],"💡 СВЕТ И ПОМОЩЬ")
local bBright=btn(pgs[2],"Яркий свет (Fullbright): OFF",true)
local bClean=btn(pgs[2],"Убрать затемнение от инфекции: OFF",false)
local bSprint=btn(pgs[2],"Мягкий бег (Поддержка Sprint): OFF",false)
local bEsp=btn(pgs[2],"Подсветить все объекты (Рамки + Метки): OFF",false)

cat(pgs[2],"📊 СТАТУС УБЕЖИЩА (LIVE)")
local lblGen=btn(pgs[2],"Генератор: Проверка...",false)
local lblDoor=btn(pgs[2],"Доски на двери: Проверка...",false)
local lblGrid=btn(pgs[2],"Электрощиток: Проверка...",false)
local lblPipes=btn(pgs[2],"Трубы и вода: Проверка...",false)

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
bSprint.MouseButton1Click:Connect(function() st.softSprint=not st.softSprint tog(bSprint,st.softSprint,"Мягкий бег (Поддержка Sprint)") end)

local function addMarker(obj,labelText,col)
	if not obj then return end
	local part=obj:IsA("BasePart") and obj or (obj:IsA("Model") and (obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart",true))) or obj:FindFirstChildWhichIsA("BasePart",true)
	if not part then return end

	local box=Instance.new("SelectionBox",part)
	box.Name="AM_SafeMark"
	box.Adornee=part
	box.Color3=col
	box.LineThickness=0.05

	local bg=Instance.new("BillboardGui",part)
	bg.Name="AM_SafeMark"
	bg.Adornee=part
	bg.Size=UDim2.new(0,110,0,26)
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
	st.espObjects=not st.espObjects tog(bEsp,st.espObjects,"Подсветить все объекты")
	local g=workspace:FindFirstChild("Game")
	if not g then return end
	for _,v in ipairs(g:GetDescendants()) do
		if v.Name=="AM_SafeMark" then v:Destroy() end
	end
	if st.espObjects then
		addMarker(g:FindFirstChild("Generator") and g.Generator:FindFirstChild("GenFixPart") or g:FindFirstChild("Generator"),"⚡ ГЕНЕРАТОР",Color3.fromRGB(255,225,50))
		addMarker(g:FindFirstChild("NoMovingBack") and g.NoMovingBack:FindFirstChild("FixDoorPart") or g:FindFirstChild("NoMovingBack"),"🚪 ДВЕРЬ (ДОСКИ)",Color3.fromRGB(255,140,40))
		addMarker(g:FindFirstChild("Valve") and g.Valve:FindFirstChild("Valve") or g:FindFirstChild("Valve"),"💧 ВЕНТИЛЬ (ВОДА)",Color3.fromRGB(80,200,255))
		addMarker(g:FindFirstChild("Powergrid") and g.Powergrid:FindFirstChild("Powergrid_Base") or g:FindFirstChild("Powergrid"),"🔌 ЩИТОК",Color3.fromRGB(180,120,255))
		addMarker(g:FindFirstChild("Hammer"),"🔨 МОЛОТОК",Color3.fromRGB(100,255,120))
	end
end)

-- === РАБОЧИЙ ЦИКЛ ===
local tickT=0
Run.Heartbeat:Connect(function(dt)
	local c=LP.Character
	local r=c and c:FindFirstChild("HumanoidRootPart")
	if not r then return end

	if st.cleanScreen then
		for _,fx in ipairs(Lighting:GetChildren()) do
			if fx:IsA("ColorCorrectionEffect") then fx.Enabled=false end
		end
	end

	if st.softSprint then
		local spr=LP:FindFirstChild("Sprint")
		if spr and spr.Value<85 then spr.Value=85 end
	end

	tickT=tickT+dt
	if tickT>=0.35 then
		tickT=0
		clearKickBarriers()

		local inf=LP:FindFirstChild("Infected")
		if inf then
			T.Text=string.format("AFTERMATH // ИНФЕКЦИЯ: %d%%",math.floor(inf.Value))
		end

		local g=workspace:FindFirstChild("Game")
		if g then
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

			local pipes=g:FindFirstChild("Pipes")
			if pipes then
				local brokenPipes=0
				for _,p in ipairs(pipes:GetChildren()) do
					local ib=p:FindFirstChild("IsBroken")
					if ib and ib.Value==true then brokenPipes=brokenPipes+1 end
				end
				lblPipes.Text=(brokenPipes>0) and ("⚠️ СЛОМАНО ТРУБ: "..brokenPipes) or "Трубы: Все целы"
				lblPipes.TextColor3=(brokenPipes>0) and Color3.fromRGB(255,80,80) or Color3.fromRGB(120,255,120)
			end

			if st.autoAction then
				local tl=c:FindFirstChildOfClass("Tool")

				local genPart=gen and gen:FindFirstChild("GenFixPart")
				if genPart and (genPart.Position-r.Position).Magnitude<=10 then
					if tl and tl.Name=="Wrench" then pcall(function() tl:Activate() end) end
				end

				local doorPart=nmb and nmb:FindFirstChild("FixDoorPart")
				if doorPart and (doorPart.Position-r.Position).Magnitude<=10 then
					if tl and tl.Name=="Hammer" then pcall(function() tl:Activate() end) end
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
