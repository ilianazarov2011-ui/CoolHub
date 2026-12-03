local P,CG,RS,Run,Lighting,UIS=game:GetService("Players"),game:GetService("CoreGui"),game:GetService("ReplicatedStorage"),game:GetService("RunService"),game:GetService("Lighting"),game:GetService("UserInputService")
local LP=P.LocalPlayer

local guiParent=(type(gethui)=="function" and gethui()) or CG
if not pcall(function() return guiParent.Name end) then guiParent=LP:WaitForChild("PlayerGui") end
if guiParent:FindFirstChild("CoolHub_AM") then guiParent.CoolHub_AM:Destroy() end

local SG=Instance.new("ScreenGui",guiParent)
SG.Name="CoolHub_AM"
SG.ResetOnSpawn=false

local M=Instance.new("Frame",SG)
M.Size=UDim2.new(0,480,0,295)
M.Position=UDim2.new(0.5,0,0.52,0)
M.AnchorPoint=Vector2.new(0.5,0.5)
M.BackgroundColor3=Color3.fromRGB(11,11,11)
Instance.new("UICorner",M).CornerRadius=UDim.new(0,12)

local scObj=Instance.new("UIScale",M)
local cam=workspace.CurrentCamera
if cam and cam.ViewportSize.Y<420 then scObj.Scale=math.clamp(cam.ViewportSize.Y/360,0.75,1) end

local S=Instance.new("UIStroke",M) S.Color=Color3.fromRGB(245,245,245) S.Thickness=1.5
local H=Instance.new("Frame",M) H.Size=UDim2.new(1,0,0,40) H.BackgroundColor3=Color3.fromRGB(20,20,20) H.BorderSizePixel=0
Instance.new("UICorner",H).CornerRadius=UDim.new(0,12)

local drag,dIn,dStart,sPos
H.InputBegan:Connect(function(i)
	if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then
		drag=true dStart=i.Position sPos=M.Position
		i.Changed:Connect(function() if i.UserInputState==Enum.UserInputState.End then drag=false end end)
	end
end)
H.InputChanged:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch then dIn=i end end)
UIS.InputChanged:Connect(function(i) if i==dIn and drag then local d=i.Position-dStart M.Position=UDim2.new(sPos.X.Scale,sPos.X.Offset+d.X,sPos.Y.Scale,sPos.Y.Offset+d.Y) end end)

local T=Instance.new("TextLabel",H) T.Size=UDim2.new(1,-90,1,0) T.Position=UDim2.new(0,14,0,0) T.Text="COOLHUB // AFTERMATH+"
T.TextColor3=Color3.new(1,1,1) T.BackgroundTransparency=1 T.TextXAlignment=Enum.TextXAlignment.Left T.Font=Enum.Font.GothamBlack T.TextSize=14

local MB=Instance.new("TextButton",H) MB.Size=UDim2.new(0,28,0,28) MB.Position=UDim2.new(1,-68,0,6) MB.Text="—"
MB.Font=Enum.Font.GothamBold MB.TextSize=13 MB.BackgroundColor3=Color3.fromRGB(245,245,245) MB.TextColor3=Color3.fromRGB(10,10,10)
Instance.new("UICorner",MB).CornerRadius=UDim.new(0,7)

local CB=Instance.new("TextButton",H) CB.Size=UDim2.new(0,28,0,28) CB.Position=UDim2.new(1,-34,0,6) CB.Text="X"
CB.Font=Enum.Font.GothamBold CB.TextSize=13 CB.BackgroundColor3=Color3.fromRGB(245,245,245) CB.TextColor3=Color3.fromRGB(10,10,10)
Instance.new("UICorner",CB).CornerRadius=UDim.new(0,7)

local Body=Instance.new("Frame",M) Body.Size=UDim2.new(1,0,1,-40) Body.Position=UDim2.new(0,0,0,40) Body.BackgroundTransparency=1
local min=false
MB.MouseButton1Click:Connect(function() min=not min Body.Visible=not min M.Size=min and UDim2.new(0,480,0,40) or UDim2.new(0,480,0,295) MB.Text=min and "+" or "—" end)

local Side=Instance.new("Frame",Body) Side.Size=UDim2.new(0,128,1,-14) Side.Position=UDim2.new(0,8,0,7) Side.BackgroundColor3=Color3.fromRGB(16,16,16)
Instance.new("UICorner",Side).CornerRadius=UDim.new(0,10)
Instance.new("UIListLayout",Side).Padding=UDim.new(0,5)
local sPad=Instance.new("UIPadding",Side) sPad.PaddingTop=UDim.new(0,7) sPad.PaddingLeft=UDim.new(0,6) sPad.PaddingRight=UDim.new(0,6)

local Cont=Instance.new("Frame",Body) Cont.Size=UDim2.new(1,-150,1,-14) Cont.Position=UDim2.new(0,142,0,7) Cont.BackgroundTransparency=1
local tabs,pgs={},{}
local function switch(idx)
	for j=1,3 do
		pgs[j].Visible=(j==idx)
		tabs[j].BackgroundColor3=(j==idx) and Color3.fromRGB(245,245,245) or Color3.fromRGB(24,24,24)
		tabs[j].TextColor3=(j==idx) and Color3.fromRGB(10,10,10) or Color3.fromRGB(215,215,215)
	end
end

for i,n in ipairs({"Автопилот Базы","Защита и Свет","Монитор 0-6 AM"}) do
	local tb=Instance.new("TextButton",Side) tb.Size=UDim2.new(1,0,0,32) tb.Text=n tb.Font=Enum.Font.GothamBold tb.TextSize=11
	Instance.new("UICorner",tb).CornerRadius=UDim.new(0,7) tabs[i]=tb
	local sc=Instance.new("ScrollingFrame",Cont) sc.Size=UDim2.new(1,0,1,0) sc.BackgroundTransparency=1 sc.BorderSizePixel=0
	sc.ScrollBarThickness=3 sc.ScrollBarImageColor3=Color3.fromRGB(245,245,245) sc.AutomaticCanvasSize=Enum.AutomaticSize.Y sc.CanvasSize=UDim2.new(0,0,0,0)
	Instance.new("UIListLayout",sc).Padding=UDim.new(0,5) Instance.new("UIPadding",sc).PaddingRight=UDim.new(0,6)
	pgs[i]=sc tb.MouseButton1Click:Connect(function() switch(i) end)
end
switch(1)

local function btn(p,t,w)
	local b=Instance.new("TextButton",p) b.Size=UDim2.new(1,0,0,30) b.Text=t b.Font=Enum.Font.GothamSemibold b.TextSize=11
	b.BackgroundColor3=w and Color3.fromRGB(245,245,245) or Color3.fromRGB(24,24,24) b.TextColor3=w and Color3.fromRGB(10,10,10) or Color3.fromRGB(240,240,240)
	Instance.new("UICorner",b).CornerRadius=UDim.new(0,7)
	local st=Instance.new("UIStroke",b) st.Color=w and Color3.new(1,1,1) or Color3.fromRGB(65,65,65) st.Thickness=1 return b
end
local function tog(b,s,t) b.Text=t..(s and ": ON" or ": OFF") b.BackgroundColor3=s and Color3.fromRGB(245,245,245) or Color3.fromRGB(24,24,24) b.TextColor3=s and Color3.fromRGB(10,10,10) or Color3.fromRGB(240,240,240) end

local st={autoGen=false,autoPlanks=false,autoValve=false,antiFlicker=false,autoAction=false,noInfect=false,infLight=false,fullbright=false,softSprint=false,espAll=false}
-- === ВКЛАДКА 1: АВТОПИЛОТ БАЗЫ ===
local bAutoGen=btn(pgs[1],"Авто-починка Генератора (15 сек): OFF",true)
local bAutoPlanks=btn(pgs[1],"Авто-заколачивание двери (Доски): OFF",false)
local bAutoValve=btn(pgs[1],"Авто-откачка воды (Вентиль): OFF",false)
local bAntiFlicker=btn(pgs[1],"Сейф-режим в 3-5 AM (Дверь Ген.): OFF",false)
local bAutoAct=btn(pgs[1],"Авто-действие вблизи (Ключ/Молоток): OFF",false)
local bGrabHammer=btn(pgs[1],"Взять Молоток с пола (Дистанционно)",false)
local bTpGen=btn(pgs[1],"Телепорт к Генератору",false)
local bTpDoor=btn(pgs[1],"Телепорт к Двери с досками",false)

bAutoGen.MouseButton1Click:Connect(function() st.autoGen=not st.autoGen tog(bAutoGen,st.autoGen,"Авто-починка Генератора (15 сек)") end)
bAutoPlanks.MouseButton1Click:Connect(function() st.autoPlanks=not st.autoPlanks tog(bAutoPlanks,st.autoPlanks,"Авто-заколачивание двери (Доски)") end)
bAutoValve.MouseButton1Click:Connect(function() st.autoValve=not st.autoValve tog(bAutoValve,st.autoValve,"Авто-откачка воды (Вентиль)") end)
bAntiFlicker.MouseButton1Click:Connect(function() st.antiFlicker=not st.antiFlicker tog(bAntiFlicker,st.antiFlicker,"Сейф-режим в 3-5 AM (Дверь Ген.)") end)
bAutoAct.MouseButton1Click:Connect(function() st.autoAction=not st.autoAction tog(bAutoAct,st.autoAction,"Авто-действие вблизи (Ключ/Молоток)") end)

bGrabHammer.MouseButton1Click:Connect(function()
	local g=workspace:FindFirstChild("Game")
	local hm=g and g:FindFirstChild("Hammer")
	local cd=hm and hm:FindFirstChildOfClass("ClickDetector")
	if cd then pcall(function() fireclickdetector(cd) end) bGrabHammer.Text="Молоток подобран!"
	else bGrabHammer.Text="Молоток уже в инвентаре" end
	task.wait(1.4) bGrabHammer.Text="Взять Молоток с пола (Дистанционно)"
end)

local function tpToObj(obj)
	local r=LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
	if not r or not obj then return end
	local pt=obj:IsA("BasePart") and obj or obj:FindFirstChildWhichIsA("BasePart",true)
	if pt then r.CFrame=pt.CFrame+Vector3.new(0,3,0) end
end

bTpGen.MouseButton1Click:Connect(function() local g=workspace:FindFirstChild("Game") if g then tpToObj(g:FindFirstChild("Generator")) end end)
bTpDoor.MouseButton1Click:Connect(function() local g=workspace:FindFirstChild("Game") if g then tpToObj(g:FindFirstChild("NoMovingBack")) end end)

-- === ВКЛАДКА 2: ЗАЩИТА И СВЕТ ===
local bNoInf=btn(pgs[2],"Анти-Инфекция (Сброс + Свет ламп): OFF",true)
local bLight=btn(pgs[2],"Бесконечный фонарик (Без разряда): OFF",false)
local bBright=btn(pgs[2],"Яркий свет (Блэкаут 5 AM): OFF",false)
local bSprint=btn(pgs[2],"Мягкий спринт (Без кика): OFF",false)
local bEsp=btn(pgs[2],"Подсветить все точки (ESP): OFF",false)

pcall(function()
	if hookmetamethod and getnamecallmethod then
		local oldNamecall
		oldNamecall=hookmetamethod(game,"__namecall",function(self,...)
			local method=getnamecallmethod()
			if st.noInfect and (method=="FireServer" or method=="Fire") then
				local n=tostring(self.Name)
				if n=="GameEnd_NotGood" or n=="InfectionDeath" then return nil end
			end
			return oldNamecall(self,...)
		end)
	end
end)

bNoInf.MouseButton1Click:Connect(function()
	st.noInfect=not st.noInfect tog(bNoInf,st.noInfect,"Анти-Инфекция (Сброс + Свет ламп)")
	local infFolder=RS:FindFirstChild("InfectedParts")
	if infFolder then
		for _,p in ipairs(infFolder:GetDescendants()) do if p:IsA("BasePart") then p.CanTouch=not st.noInfect end end
	end
end)

bLight.MouseButton1Click:Connect(function() st.infLight=not st.infLight tog(bLight,st.infLight,"Бесконечный фонарик (Без разряда)") end)

local oldAmb,oldOut,oldBright=Lighting.Ambient,Lighting.OutdoorAmbient,Lighting.Brightness
bBright.MouseButton1Click:Connect(function()
	st.fullbright=not st.fullbright tog(bBright,st.fullbright,"Яркий свет (Блэкаут 5 AM)")
	if st.fullbright then
		Lighting.Ambient=Color3.new(1,1,1) Lighting.OutdoorAmbient=Color3.new(1,1,1) Lighting.Brightness=2 Lighting.FogEnd=100000
	else
		Lighting.Ambient=oldAmb Lighting.OutdoorAmbient=oldOut Lighting.Brightness=oldBright
	end
end)

bSprint.MouseButton1Click:Connect(function() st.softSprint=not st.softSprint tog(bSprint,st.softSprint,"Мягкий спринт (Без кика)") end)
local function addMarker(obj,labelText,col)
	if not obj then return end
	local part=obj:IsA("BasePart") and obj or (obj:IsA("Model") and (obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart",true))) or obj:FindFirstChildWhichIsA("BasePart",true)
	if not part or part:FindFirstChild("AM_SafeMark") then return end
	local box=Instance.new("SelectionBox",part) box.Name="AM_SafeMark" box.Adornee=part box.Color3=col box.LineThickness=0.05
	local bg=Instance.new("BillboardGui",part) bg.Name="AM_SafeMark" bg.Adornee=part bg.Size=UDim2.new(0,120,0,26) bg.AlwaysOnTop=true
	local tx=Instance.new("TextLabel",bg) tx.Size=UDim2.new(1,0,1,0) tx.BackgroundTransparency=1 tx.Text=labelText tx.TextColor3=col tx.TextStrokeTransparency=0.2 tx.Font=Enum.Font.GothamBlack tx.TextSize=11
end

bEsp.MouseButton1Click:Connect(function()
	st.espAll=not st.espAll tog(bEsp,st.espAll,"Подсветить все точки (ESP)")
	local g=workspace:FindFirstChild("Game") if not g then return end
	for _,v in ipairs(g:GetDescendants()) do if v.Name=="AM_SafeMark" then v:Destroy() end end
	if st.espAll then
		addMarker(g:FindFirstChild("Generator") and g.Generator:FindFirstChild("GenFixPart") or g:FindFirstChild("Generator"),"⚡ ГЕНЕРАТОР",Color3.fromRGB(255,225,50))
		addMarker(g:FindFirstChild("NoMovingBack") and g.NoMovingBack:FindFirstChild("FixDoorPart") or g:FindFirstChild("NoMovingBack"),"🚪 ДВЕРЬ (ДОСКИ)",Color3.fromRGB(255,140,40))
		addMarker(g:FindFirstChild("Valve") and g.Valve:FindFirstChild("Valve") or g:FindFirstChild("Valve"),"💧 ВЕНТИЛЬ (ВОДА)",Color3.fromRGB(80,200,255))
		addMarker(g:FindFirstChild("Door") and g.Door:FindFirstChild("Door"),"🛡️ ГЕРМОДВЕРЬ (3-5 AM)",Color3.fromRGB(120,255,140))
		addMarker(g:FindFirstChild("Hammer"),"🔨 МОЛОТОК",Color3.fromRGB(200,200,255))
	end
end)

-- === ВКЛАДКА 3: МОНИТОР 0-6 AM ===
local lblClock=btn(pgs[3],"Часы убежища: Расчёт до 6 AM...",true)
local lblWater=btn(pgs[3],"Уровень воды: Проверка...",false)
local lblEvent=btn(pgs[3],"Ивенты (3-5 AM / 5 AM): Спокойно",false)
local lblGen=btn(pgs[3],"Генератор: Проверка...",false)
local lblDoor=btn(pgs[3],"Доски от монстра: Проверка...",false)
local lblShelterDoor=btn(pgs[3],"Гермодверь генератора: Проверка...",false)

local function autoEquip(toolName)
	local c=LP.Character local h=c and c:FindFirstChildOfClass("Humanoid") local bp=LP:FindFirstChild("Backpack")
	if not c or not h then return nil end
	local inHand=c:FindFirstChild(toolName)
	if inHand and inHand:IsA("Tool") then return inHand end
	local tl=bp and bp:FindFirstChild(toolName)
	if tl and tl:IsA("Tool") then h:EquipTool(tl) return tl end
	return nil
end

local rsConn
rsConn=Run.RenderStepped:Connect(function()
	if not SG.Parent then rsConn:Disconnect() return end
	if st.noInfect then
		local inf=LP:FindFirstChild("Infected")
		if inf and inf.Value>0 then inf.Value=0 end
		for _,fx in ipairs(Lighting:GetChildren()) do if fx:IsA("ColorCorrectionEffect") or fx:IsA("BlurEffect") then fx.Enabled=false end end
	end
end)
local tickT=0
local hbConn
hbConn=Run.Heartbeat:Connect(function(dt)
	if not SG.Parent then hbConn:Disconnect() return end
	local c=LP.Character local r=c and c:FindFirstChild("HumanoidRootPart")
	if not r then return end

	if st.softSprint then
		local spr=LP:FindFirstChild("Sprint")
		if spr and spr.Value<85 then spr.Value=85 end
	end

	if st.infLight then
		local fl=(c and c:FindFirstChild("Flashlight")) or (LP:FindFirstChild("Backpack") and LP.Backpack:FindFirstChild("Flashlight"))
		local cfg=fl and fl:FindFirstChild("Settings")
		if cfg then
			if cfg:FindFirstChild("DrainSpeed") then cfg.DrainSpeed.Value=0 end
			if cfg:FindFirstChild("RechargeCooldown") then cfg.RechargeCooldown.Value=0 end
			if cfg:FindFirstChild("ChargeSpeed") then cfg.ChargeSpeed.Value=50 end
		end
	end

	tickT=tickT+dt
	if tickT>=0.35 then
		tickT=0
		local inf=LP:FindFirstChild("Infected")
		if inf then T.Text=string.format("AFTERMATH+ // ИНФЕКЦИЯ: %d%%",math.floor(inf.Value)) end

		local cfg=RS:FindFirstChild("GameConfig")
		local evFolder=RS:FindFirstChild("Events")
		local g=workspace:FindFirstChild("Game")
		local wl=0
		local flicker=false

		if cfg then
			local gt=cfg:FindFirstChild("GameTime") and cfg.GameTime.Value or 0
			wl=cfg:FindFirstChild("WaterLevel") and cfg.WaterLevel.Value or 0
			lblClock.Text=string.format("Время смены: %d сек (Цель: 6 AM)",math.floor(gt))
			lblWater.Text=string.format("Уровень воды: %d%%",math.floor(wl))
			lblWater.TextColor3=(wl>45) and Color3.fromRGB(255,110,110) or Color3.fromRGB(130,210,255)

			local evs={}
			if cfg:FindFirstChild("FlickerEvent") and cfg.FlickerEvent.Value then flicker=true table.insert(evs,"МИГАНИЕ (3-5 AM)") end
			if cfg:FindFirstChild("BlackoutActive") and cfg.BlackoutActive.Value then table.insert(evs,"БЛЭКАУТ (5 AM)") end
			if cfg:FindFirstChild("FogEvent") and cfg.FogEvent.Value then table.insert(evs,"ТУМАН") end
			lblEvent.Text=(#evs>0) and ("⚠️ "..table.concat(evs,", ")) or "Ивенты: Спокойно"
			lblEvent.TextColor3=(#evs>0) and Color3.fromRGB(255,90,90) or Color3.fromRGB(160,255,160)
		end

		if g then
			if st.noInfect then
				for _,obj in ipairs(g:GetChildren()) do if string.find(obj.Name,"Lamp") and obj:FindFirstChild("IsOn") then obj.IsOn.Value=true end end
			end

			-- 1. Генератор (ломается каждые 15 сек)
			local gen=g:FindFirstChild("Generator")
			local genOn=gen and gen:FindFirstChild("IsOn")
			if genOn then
				lblGen.Text=genOn.Value and "Генератор: РАБОТАЕТ" or "⚠️ ГЕНЕРАТОР СЛОМАН!"
				lblGen.TextColor3=genOn.Value and Color3.fromRGB(120,255,120) or Color3.fromRGB(255,80,80)
				if st.autoGen and not genOn.Value then
					local repEv=evFolder and evFolder:FindFirstChild("RepairGenerator")
					if repEv then pcall(function() repEv:FireServer() end) end
					local genPart=gen:FindFirstChild("GenFixPart") or gen:FindFirstChildWhichIsA("BasePart",true)
					if genPart then
						local tl=autoEquip("Wrench")
						if tl then
							local oldCF=r.CFrame
							r.CFrame=genPart.CFrame+Vector3.new(0,2,0)
							pcall(function() tl:Activate() end)
							local cd=gen:FindFirstChildWhichIsA("ClickDetector",true)
							if cd then pcall(function() fireclickdetector(cd) end) end
							task.wait(0.12)
							r.CFrame=oldCF
						end
					end
				end
			end

			-- 2. Дверь монстра и доски (NoMovingBack)
			local nmb=g:FindFirstChild("NoMovingBack")
			if nmb then
				local planksOn=0
				for _,ch in ipairs(nmb:GetChildren()) do if ch.Name=="Plank" and ch:FindFirstChild("IsOn") and ch.IsOn.Value==true then planksOn=planksOn+1 end end
				lblDoor.Text="Доски на двери: "..tostring(planksOn).." / 2"
				lblDoor.TextColor3=(planksOn==2) and Color3.fromRGB(120,255,120) or Color3.fromRGB(255,180,60)
				if st.autoPlanks and planksOn<2 then
					local doorPart=nmb:FindFirstChild("FixDoorPart") or nmb:FindFirstChildWhichIsA("BasePart",true)
					if doorPart then
						local tl=autoEquip("Hammer")
						if tl then
							local oldCF=r.CFrame
							r.CFrame=doorPart.CFrame+Vector3.new(0,2,0)
							pcall(function() tl:Activate() end)
							task.wait(0.12)
							r.CFrame=oldCF
						end
					end
				end
			end

			-- 3. Вентиль откачки воды (Valve)
			local valveModel=g:FindFirstChild("Valve")
			local valvePart=valveModel and valveModel:FindFirstChild("Valve")
			local valveCd=valvePart and valvePart:FindFirstChildOfClass("ClickDetector")
			if st.autoValve and wl>20 and valveCd then
				pcall(function() fireclickdetector(valveCd) end)
			end

			-- 4. Гермодверь к генератору (Ивент мигания 3-5 AM)
			local shDoor=g:FindFirstChild("Door") and g.Door:FindFirstChild("Door")
			local shStatus=shDoor and shDoor:FindFirstChild("Status")
			local shOpen=shStatus and shStatus:FindFirstChild("IsOpen")
			local shCd=shDoor and shDoor:FindFirstChild("Detector") and shDoor.Detector:FindFirstChildOfClass("ClickDetector")
			if shOpen then
				lblShelterDoor.Text=shOpen.Value and "Гермодверь: ОТКРЫТА" or "Гермодверь: ЗАКРЫТА"
				lblShelterDoor.TextColor3=shOpen.Value and Color3.fromRGB(255,200,90) or Color3.fromRGB(120,255,120)
				if st.antiFlicker and flicker then
					local genPart=gen and (gen:FindFirstChild("GenFixPart") or gen:FindFirstChildWhichIsA("BasePart",true))
					if genPart and (genPart.Position-r.Position).Magnitude>14 then
						r.CFrame=genPart.CFrame+Vector3.new(0,2,0)
					end
					if shOpen.Value and shCd then pcall(function() fireclickdetector(shCd) end) end
				end
			end

			-- 5. Ручное авто-действие вблизи (если автопилот выключен)
			if st.autoAction then
				local genPart=gen and gen:FindFirstChild("GenFixPart")
				if genPart and (genPart.Position-r.Position).Magnitude<=10 then local tl=autoEquip("Wrench") if tl then pcall(function() tl:Activate() end) end end
				local doorPart=nmb and nmb:FindFirstChild("FixDoorPart")
				if doorPart and (doorPart.Position-r.Position).Magnitude<=10 then local tl=autoEquip("Hammer") if tl then pcall(function() tl:Activate() end) end end
				if valvePart and valveCd and (valvePart.Position-r.Position).Magnitude<=10 then pcall(function() fireclickdetector(valveCd) end) end
			end
		end
	end
end)

CB.MouseButton1Click:Connect(function()
	Lighting.Ambient=oldAmb Lighting.OutdoorAmbient=oldOut Lighting.Brightness=oldBright
	local g=workspace:FindFirstChild("Game")
	if g then for _,v in ipairs(g:GetDescendants()) do if v.Name=="AM_SafeMark" then v:Destroy() end end end
	SG:Destroy()
end)
