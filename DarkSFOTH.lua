local P,CG,RS,Run,UIS=game:GetService("Players"),game:GetService("CoreGui"),game:GetService("ReplicatedStorage"),game:GetService("RunService"),game:GetService("UserInputService")
local LP=P.LocalPlayer

local guiParent=(type(gethui)=="function" and gethui()) or CG
if not pcall(function() return guiParent.Name end) then guiParent=LP:WaitForChild("PlayerGui") end
if guiParent:FindFirstChild("CoolHub_SFOTH_FE") then guiParent.CoolHub_SFOTH_FE:Destroy() end
if workspace:FindFirstChild("BM75") then workspace.BM75:Destroy() end
if workspace:FindFirstChild("FloweyRing") then workspace.FloweyRing:Destroy() end

local SG=Instance.new("ScreenGui",guiParent)
SG.Name="CoolHub_SFOTH_FE"
SG.ResetOnSpawn=false
SG.IgnoreGuiInset=false

local M=Instance.new("Frame",SG)
M.Size=UDim2.new(0,480,0,285)
M.Position=UDim2.new(0.5,0,0.54,0)
M.AnchorPoint=Vector2.new(0.5,0.5)
M.BackgroundColor3=Color3.fromRGB(11,11,11)
Instance.new("UICorner",M).CornerRadius=UDim.new(0,12)

local scObj=Instance.new("UIScale",M)
local cam=workspace.CurrentCamera
if cam and cam.ViewportSize.Y<420 then
	scObj.Scale=math.clamp(cam.ViewportSize.Y/360,0.75,1)
end

local S=Instance.new("UIStroke",M)
S.Color=Color3.fromRGB(245,245,245)
S.Thickness=1.5

local H=Instance.new("Frame",M)
H.Size=UDim2.new(1,0,0,40)
H.BackgroundColor3=Color3.fromRGB(20,20,20)
H.BorderSizePixel=0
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

local T=Instance.new("TextLabel",H)
T.Size=UDim2.new(1,-90,1,0)
T.Position=UDim2.new(0,14,0,0)
T.Text="COOLHUB // DARK SFOTH"
T.TextColor3=Color3.new(1,1,1)
T.BackgroundTransparency=1
T.TextXAlignment=Enum.TextXAlignment.Left
T.Font=Enum.Font.GothamBlack
T.TextSize=14

local MB=Instance.new("TextButton",H)
MB.Size=UDim2.new(0,28,0,28)
MB.Position=UDim2.new(1,-68,0,6)
MB.Text="—"
MB.Font=Enum.Font.GothamBold
MB.TextSize=13
MB.BackgroundColor3=Color3.fromRGB(245,245,245)
MB.TextColor3=Color3.fromRGB(10,10,10)
Instance.new("UICorner",MB).CornerRadius=UDim.new(0,7)

local CB=Instance.new("TextButton",H)
CB.Size=UDim2.new(0,28,0,28)
CB.Position=UDim2.new(1,-34,0,6)
CB.Text="X"
CB.Font=Enum.Font.GothamBold
CB.TextSize=13
CB.BackgroundColor3=Color3.fromRGB(245,245,245)
CB.TextColor3=Color3.fromRGB(10,10,10)
Instance.new("UICorner",CB).CornerRadius=UDim.new(0,7)
CB.MouseButton1Click:Connect(function() SG:Destroy() end)

local Body=Instance.new("Frame",M)
Body.Size=UDim2.new(1,0,1,-40)
Body.Position=UDim2.new(0,0,0,40)
Body.BackgroundTransparency=1

local min=false
MB.MouseButton1Click:Connect(function()
	min=not min Body.Visible=not min
	M.Size=min and UDim2.new(0,480,0,40) or UDim2.new(0,480,0,285)
	MB.Text=min and "+" or "—"
end)

local Side=Instance.new("Frame",Body)
Side.Size=UDim2.new(0,128,1,-14)
Side.Position=UDim2.new(0,8,0,7)
Side.BackgroundColor3=Color3.fromRGB(16,16,16)
Instance.new("UICorner",Side).CornerRadius=UDim.new(0,10)
local sLay=Instance.new("UIListLayout",Side) sLay.Padding=UDim.new(0,5)
local sPad=Instance.new("UIPadding",Side) sPad.PaddingTop=UDim.new(0,7) sPad.PaddingLeft=UDim.new(0,6) sPad.PaddingRight=UDim.new(0,6)

local Cont=Instance.new("Frame",Body)
Cont.Size=UDim2.new(1,-150,1,-14)
Cont.Position=UDim2.new(0,142,0,7)
Cont.BackgroundTransparency=1

local tabs,pgs={},{}
local function switch(idx)
	for j=1,4 do
		pgs[j].Visible=(j==idx)
		tabs[j].BackgroundColor3=(j==idx) and Color3.fromRGB(245,245,245) or Color3.fromRGB(24,24,24)
		tabs[j].TextColor3=(j==idx) and Color3.fromRGB(10,10,10) or Color3.fromRGB(215,215,215)
	end
end

for i,n in ipairs({"Бой и Сервер","Троллинг","Тулы (Идеал)","Морфы и Бег"}) do
	local tb=Instance.new("TextButton",Side)
	tb.Size=UDim2.new(1,0,0,32)
	tb.Text=n
	tb.Font=Enum.Font.GothamBold
	tb.TextSize=11
	Instance.new("UICorner",tb).CornerRadius=UDim.new(0,7)
	tabs[i]=tb

	local sc=Instance.new("ScrollingFrame",Cont)
	sc.Size=UDim2.new(1,0,1,0)
	sc.BackgroundTransparency=1
	sc.BorderSizePixel=0
	sc.ScrollBarThickness=3
	sc.ScrollBarImageColor3=Color3.fromRGB(245,245,245)
	sc.AutomaticCanvasSize=Enum.AutomaticSize.Y
	sc.CanvasSize=UDim2.new(0,0,0,0)
	local lay=Instance.new("UIListLayout",sc) lay.Padding=UDim.new(0,5)
	local pad=Instance.new("UIPadding",sc) pad.PaddingRight=UDim.new(0,6)
	pgs[i]=sc
	tb.MouseButton1Click:Connect(function() switch(i) end)
end
switch(1)

local function btn(p,t,w)
	local b=Instance.new("TextButton",p)
	b.Size=UDim2.new(1,0,0,30)
	b.Text=t
	b.Font=Enum.Font.GothamSemibold
	b.TextSize=11
	b.BackgroundColor3=w and Color3.fromRGB(245,245,245) or Color3.fromRGB(24,24,24)
	b.TextColor3=w and Color3.fromRGB(10,10,10) or Color3.fromRGB(240,240,240)
	Instance.new("UICorner",b).CornerRadius=UDim.new(0,7)
	local st=Instance.new("UIStroke",b) st.Color=w and Color3.new(1,1,1) or Color3.fromRGB(65,65,65) st.Thickness=1
	return b
end

local function tog(b,s,t)
	b.Text=t..(s and ": ON" or ": OFF")
	b.BackgroundColor3=s and Color3.fromRGB(245,245,245) or Color3.fromRGB(24,24,24)
	b.TextColor3=s and Color3.fromRGB(10,10,10) or Color3.fromRGB(240,240,240)
end

local st={invis=false,slip=false,parry=false,reach=false,reachSize=14,autoSwing=false,autoAbility=false,aimLock=false,grabPlr=false,sitHead=false,orbit=false,spin=false,spd=false,noclip=false,fly=false}

local bInvis=btn(pgs[1],"Серверная невидимость: OFF",true)
local bParry=btn(pgs[1],"Авто-Парирование (Parry): OFF",false)
local bSlip=btn(pgs[1],"Спам скольжения (WaterSlip): OFF",false)
local bOver=btn(pgs[1],"Скрыть / Показать ник над головой",false)

bInvis.MouseButton1Click:Connect(function()
	st.invis=not st.invis tog(bInvis,st.invis,"Серверная невидимость")
	local vw=workspace:FindFirstChild("VOIDWANDERER")
	local ev=vw and vw:FindFirstChild("WindforceStand") and vw.WindforceStand:FindFirstChild("VoidWanderer") and vw.WindforceStand.VoidWanderer:FindFirstChild("InvisibilityEvent")
	if ev then pcall(function() ev:FireServer(st.invis) end) end
end)

bParry.MouseButton1Click:Connect(function() st.parry=not st.parry tog(bParry,st.parry,"Авто-Парирование (Parry)") end)
bSlip.MouseButton1Click:Connect(function() st.slip=not st.slip tog(bSlip,st.slip,"Спам скольжения (WaterSlip)") end)
bOver.MouseButton1Click:Connect(function() local ev=RS:FindFirstChild("ToggleOverheadEvent") if ev then pcall(function() ev:FireServer() end) end end)
-- === ВКЛАДКА 2: ТРОЛЛИНГ ===
local nb=Instance.new("TextBox",pgs[2])
nb.Size=UDim2.new(1,0,0,28)
nb.PlaceholderText="Ник игрока (пусто = ближайший)"
nb.Text=""
nb.BackgroundColor3=Color3.fromRGB(24,24,24)
nb.TextColor3=Color3.new(1,1,1)
nb.TextSize=11
Instance.new("UICorner",nb).CornerRadius=UDim.new(0,7)

local function getT()
	local q=string.lower(nb.Text)
	local my=LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
	local best,dist=nil,math.huge
	for _,pl in ipairs(P:GetPlayers()) do
		local r=pl~=LP and pl.Character and pl.Character:FindFirstChild("HumanoidRootPart")
		local h=pl.Character and pl.Character:FindFirstChildOfClass("Humanoid")
		if r and h and h.Health>0 then
			if q~="" and (string.find(string.lower(pl.Name),q) or string.find(string.lower(pl.DisplayName),q)) then return pl
			elseif q=="" and my then local d=(r.Position-my.Position).Magnitude if d<dist then dist=d best=pl end end
		end
	end
	return best
end

local bFling=btn(pgs[2],"Выбросить игрока за карту (Fling)",true)
local bSit=btn(pgs[2],"Сесть на голову игроку: OFF",false)
local bOrbit=btn(pgs[2],"Орбита вокруг игрока: OFF",false)
local bSpin=btn(pgs[2],"Бешеная юла: OFF",false)
local bTp=btn(pgs[2],"Телепорт за спину",false)

bFling.MouseButton1Click:Connect(function()
	local t=getT() local r=LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
	local tr=t and t.Character and t.Character:FindFirstChild("HumanoidRootPart")
	if not r or not tr then return end
	local oldCF=r.CFrame
	local bv=Instance.new("BodyAngularVelocity",r) bv.AngularVelocity=Vector3.new(0,9999,0) bv.MaxTorque=Vector3.new(0,math.huge,0)
	for i=1,14 do if tr and tr.Parent then r.CFrame=tr.CFrame r.AssemblyLinearVelocity=Vector3.new(0,140,0) end task.wait(0.03) end
	bv:Destroy() r.AssemblyLinearVelocity=Vector3.zero r.AssemblyAngularVelocity=Vector3.zero r.CFrame=oldCF
end)

bSit.MouseButton1Click:Connect(function()
	st.sitHead=not st.sitHead tog(bSit,st.sitHead,"Сесть на голову игроку")
	local h=LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
	if h and not st.sitHead then h.Sit=false end
end)

bOrbit.MouseButton1Click:Connect(function() st.orbit=not st.orbit tog(bOrbit,st.orbit,"Орбита вокруг игрока") end)
bSpin.MouseButton1Click:Connect(function() st.spin=not st.spin tog(bSpin,st.spin,"Бешеная юла") end)
bTp.MouseButton1Click:Connect(function() local t=getT() if t and t.Character and LP.Character then LP.Character.HumanoidRootPart.CFrame=t.Character.HumanoidRootPart.CFrame*CFrame.new(0,0,3) end end)

-- === ВКЛАДКА 3: ТУЛЫ (ИДЕАЛ) ===
local bGrabAll=btn(pgs[3],"Собрать ВСЕ мечи и вещи со стендов",true)
local bCarry=btn(pgs[3],"Взять игрока в правую руку: OFF",false)
local bReach=btn(pgs[3],"Радиус удара меча (Reach): OFF",false)
local bReachSz=btn(pgs[3],"Размер Reach: 14 (Оптимально)",false)
local bSwing=btn(pgs[3],"Авто-удар / Авто-стрельба: OFF",false)
local bAbil=btn(pgs[3],"Авто-способность (UseAbility): OFF",false)
local bAim=btn(pgs[3],"Авто-наводка на врага (Lock-On): OFF",false)
local bEquipAll=btn(pgs[3],"Взять в руки ВСЕ тулы сразу (Фан)",false)
local bDropAll=btn(pgs[3],"Выкинуть все тулы из рук",false)

local grabbedPlr=nil
local function releasePlr()
	if grabbedPlr and grabbedPlr.Character then
		local th=grabbedPlr.Character:FindFirstChildOfClass("Humanoid")
		if th then th.PlatformStand=false end
		for _,pt in ipairs(grabbedPlr.Character:GetDescendants()) do if pt:IsA("BasePart") then pt.CanCollide=true end end
	end
	grabbedPlr=nil st.grabPlr=false tog(bCarry,false,"Взять игрока в правую руку")
end

bCarry.MouseButton1Click:Connect(function()
	if st.grabPlr then releasePlr()
	else local t=getT() if t then grabbedPlr=t st.grabPlr=true tog(bCarry,true,"Взять игрока в правую руку") end end
end)

bGrabAll.MouseButton1Click:Connect(function()
	local r=LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
	if not r then return end
	for _,v in ipairs(workspace:GetDescendants()) do
		if v:IsA("TouchTransmitter") and v.Parent then
			pcall(function() firetouchinterest(r,v.Parent,0) firetouchinterest(r,v.Parent,1) end)
		elseif v:IsA("ClickDetector") then
			pcall(function() fireclickdetector(v) end)
		end
	end
	bGrabAll.Text="Все вещи собраны!"
	task.wait(1.2)
	bGrabAll.Text="Собрать ВСЕ мечи и вещи со стендов"
end)

local rSizes={10,14,20,30}
local rIdx=2
bReachSz.MouseButton1Click:Connect(function()
	rIdx=(rIdx%#rSizes)+1
	st.reachSize=rSizes[rIdx]
	bReachSz.Text="Размер Reach: "..tostring(st.reachSize)
end)

bReach.MouseButton1Click:Connect(function() st.reach=not st.reach tog(bReach,st.reach,"Радиус удара меча (Reach)") end)
bSwing.MouseButton1Click:Connect(function() st.autoSwing=not st.autoSwing tog(bSwing,st.autoSwing,"Авто-удар / Авто-стрельба") end)
bAbil.MouseButton1Click:Connect(function() st.autoAbility=not st.autoAbility tog(bAbil,st.autoAbility,"Авто-способность (UseAbility)") end)
bAim.MouseButton1Click:Connect(function() st.aimLock=not st.aimLock tog(bAim,st.aimLock,"Авто-наводка на врага (Lock-On)") end)

bEquipAll.MouseButton1Click:Connect(function()
	local c=LP.Character local bp=LP:FindFirstChild("Backpack")
	if not c or not bp then return end
	for _,tl in ipairs(bp:GetChildren()) do if tl:IsA("Tool") then tl.Parent=c end end
end)

bDropAll.MouseButton1Click:Connect(function()
	local c=LP.Character
	if not c then return end
	for _,tl in ipairs(c:GetChildren()) do if tl:IsA("Tool") then tl.Parent=workspace end end
end)
-- === ВКЛАДКА 4: МОРФЫ И ДВИЖЕНИЕ ===
local snd=Instance.new("Sound",workspace) snd.Name="BM75" snd.SoundId="rbxassetid://1845554017" snd.Looped=true snd.Volume=1.2
local bMe=btn(pgs[4],"Стать BigJoinRU (Стулья + Искры): OFF",true)
local bBoss=btn(pgs[4],"Стать 75x75x75x2: OFF",false)
local bMus=btn(pgs[4],"Музыка образа: Вкл / Выкл",false)
local bSpd=btn(pgs[4],"Скорость бега 42: OFF",false)
local bNoclip=btn(pgs[4],"Сквозь стены (Noclip): OFF",false)
local bFly=btn(pgs[4],"Полёт (Fly Джойстик): OFF",false)

bMus.MouseButton1Click:Connect(function() if snd.IsPlaying then snd:Stop() else snd:Play() end end)
bSpd.MouseButton1Click:Connect(function()
	st.spd=not st.spd tog(bSpd,st.spd,"Скорость бега 42")
	local h=LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
	if h and not st.spd then h.WalkSpeed=16 end
end)
bNoclip.MouseButton1Click:Connect(function()
	st.noclip=not st.noclip tog(bNoclip,st.noclip,"Сквозь стены (Noclip)")
	if not st.noclip and LP.Character then for _,v in ipairs(LP.Character:GetDescendants()) do if v:IsA("BasePart") then v.CanCollide=true end end end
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

local pellets,floweyMode,activeMorph={},false,nil
local function clearFx(c,r)
	floweyMode=false
	for _,p in ipairs(pellets) do if p and p.seat then p.seat:Destroy() end end
	pellets={} if workspace:FindFirstChild("FloweyRing") then workspace.FloweyRing:Destroy() end
	for _,v in ipairs(c:GetChildren()) do if v:IsA("Accessory") or v:IsA("Shirt") or v:IsA("Pants") or v:IsA("BodyColors") or v.Name=="HL" then v:Destroy() end end
	for _,v in ipairs(r:GetChildren()) do if v.Name=="KS" then v:Destroy() end end
end

local function loadSkin(userId,c)
	local ok,d=pcall(function() return P:CreateHumanoidModelFromUserId(userId) end)
	if ok and d then
		for _,v in ipairs(d:GetChildren()) do
			if v:IsA("Shirt") or v:IsA("Pants") or v:IsA("BodyColors") then v:Clone().Parent=c
			elseif v:IsA("Accessory") then
				local a=v:Clone() a.Parent=c local hd=a:FindFirstChild("Handle") local at=hd and hd:FindFirstChildOfClass("Attachment")
				if at then for _,pt in ipairs(c:GetChildren()) do local ta=pt:FindFirstChild(at.Name) if ta then hd.CFrame=pt.CFrame*ta.CFrame*at.CFrame:Inverse() local w=Instance.new("WeldConstraint",hd) w.Part0=hd w.Part1=pt break end end end
			elseif v:IsA("BasePart") then local mp=c:FindFirstChild(v.Name) if mp then mp.Color=v.Color end end
		end
		d:Destroy()
	end
end

local function resetMorph()
	local c=LP.Character local h=c and c:FindFirstChildOfClass("Humanoid") local r=c and c:FindFirstChild("HumanoidRootPart")
	activeMorph=nil tog(bMe,false,"Стать BigJoinRU (Стулья + Искры)") tog(bBoss,false,"Стать 75x75x75x2") snd:Stop()
	if c and h and r then clearFx(c,r) loadSkin(LP.UserId,c) end
end

local function makeChair(parent)
	local seat=Instance.new("Part",parent) seat.Size=Vector3.new(1.4,0.2,1.4) seat.Color=Color3.fromRGB(165,110,55) seat.Material=Enum.Material.WoodPlanks seat.CanCollide=false seat.Anchored=true
	local back=Instance.new("Part",seat) back.Size=Vector3.new(1.4,1.5,0.2) back.Color=seat.Color back.Material=seat.Material back.CanCollide=false back.Anchored=true
	local legs={} for i=1,4 do local lg=Instance.new("Part",seat) lg.Size=Vector3.new(0.2,1.1,0.2) lg.Color=Color3.fromRGB(125,80,40) lg.Material=seat.Material lg.CanCollide=false lg.Anchored=true legs[i]=lg end
	return {seat=seat,back=back,legs=legs}
end

bMe.MouseButton1Click:Connect(function()
	if activeMorph=="me" then resetMorph() return end
	local c=LP.Character local h=c and c:FindFirstChildOfClass("Humanoid") local r=c and c:FindFirstChild("HumanoidRootPart")
	if not c or not h or not r then return end
	activeMorph="me" tog(bMe,true,"Стать BigJoinRU (Стулья + Искры)") tog(bBoss,false,"Стать 75x75x75x2") clearFx(c,r)
	snd.SoundId="rbxassetid://1845554017" snd:Play()
	local ok,myId=pcall(function() return P:GetUserIdFromNameAsync("BigJoinRU") end)
	if ok and myId then loadSkin(myId,c) end
	local hl=Instance.new("Highlight",c) hl.Name="HL" hl.FillColor=Color3.fromRGB(255,215,0) hl.OutlineColor=Color3.fromRGB(80,255,90) hl.FillTransparency=0.72
	local pe=Instance.new("ParticleEmitter",r) pe.Name="KS" pe.Texture="rbxasset://textures/particles/sparkles_main.dds" pe.Color=ColorSequence.new(Color3.fromRGB(255,235,50),Color3.fromRGB(60,255,90)) pe.Size=NumberSequence.new(0.6,0) pe.Rate=25 pe.Lifetime=NumberRange.new(0.8,1.2) pe.Speed=NumberRange.new(2,5) pe.SpreadAngle=Vector2.new(180,180)
	local folder=Instance.new("Folder",workspace) folder.Name="FloweyRing"
	for i=1,6 do table.insert(pellets,makeChair(folder)) end
	floweyMode=true
end)

bBoss.MouseButton1Click:Connect(function()
	if activeMorph=="boss" then resetMorph() return end
	local c=LP.Character local h=c and c:FindFirstChildOfClass("Humanoid") local r=c and c:FindFirstChild("HumanoidRootPart")
	if not c or not h or not r then return end
	activeMorph="boss" tog(bBoss,true,"Стать 75x75x75x2") tog(bMe,false,"Стать BigJoinRU (Стулья + Искры)") clearFx(c,r)
	snd.SoundId="rbxassetid://1837779548" snd:Play() loadSkin(9758228155,c)
	local hl=Instance.new("Highlight",c) hl.Name="HL" hl.FillColor=Color3.fromRGB(220,0,0) hl.FillTransparency=0.7
	local pe=Instance.new("ParticleEmitter",r) pe.Name="KS" pe.Color=ColorSequence.new(Color3.new(1,0,0),Color3.new(0,0,0)) pe.Size=NumberSequence.new(1.5,0) pe.Rate=18 pe.Lifetime=NumberRange.new(0.6,1) pe.Speed=NumberRange.new(2,4)
end)

-- === РАБОЧИЙ ЦИКЛ ===
local legOff={Vector3.new(-0.55,-0.65,-0.55),Vector3.new(0.55,-0.65,-0.55),Vector3.new(-0.55,-0.65,0.55),Vector3.new(0.55,-0.65,0.55)}
local ang,pelAng,evT=0,0,0

Run.Heartbeat:Connect(function(dt)
	local c=LP.Character local r=c and c:FindFirstChild("HumanoidRootPart") local h=c and c:FindFirstChildOfClass("Humanoid")
	if not r or not h then return end

	if st.spd and h.WalkSpeed<42 then h.WalkSpeed=42 end
	if st.noclip then for _,v in ipairs(c:GetDescendants()) do if v:IsA("BasePart") then v.CanCollide=false end end end
	if st.fly and flyBV and flyBG then
		local cam=workspace.CurrentCamera flyBG.CFrame=cam.CFrame
		flyBV.Velocity=(h.MoveDirection.Magnitude>0) and (cam.CFrame.LookVector*55) or Vector3.zero
	end

	for _,tl in ipairs(c:GetChildren()) do
		if tl:IsA("Tool") then
			if st.autoSwing then pcall(function() tl:Activate() end) end
			if st.reach then
				local hd=tl:FindFirstChild("Handle")
				if hd then hd.Size=Vector3.new(st.reachSize,st.reachSize,st.reachSize) hd.Massless=true end
			end
		end
	end

	if st.aimLock then
		local t=getT() local tr=t and t.Character and t.Character:FindFirstChild("HumanoidRootPart")
		if tr then r.CFrame=CFrame.new(r.Position,Vector3.new(tr.Position.X,r.Position.Y,tr.Position.Z)) end
	end

	if st.grabPlr then
		local tChar=grabbedPlr and grabbedPlr.Character local tHrp=tChar and tChar:FindFirstChild("HumanoidRootPart") local tHum=tChar and tChar:FindFirstChildOfClass("Humanoid")
		if not tChar or not tHrp or not tHum or tHum.Health<=0 then releasePlr()
		else
			tHum.PlatformStand=true
			for _,pt in ipairs(tChar:GetDescendants()) do if pt:IsA("BasePart") then pt.CanCollide=false end end
			local hand=c:FindFirstChild("Right Arm") or c:FindFirstChild("RightHand") or r
			tHrp.AssemblyLinearVelocity=Vector3.zero tHrp.CFrame=hand.CFrame*CFrame.new(0,-1.5,-1.2)*CFrame.Angles(math.rad(90),0,0)
		end
	end

	evT=evT+dt
	if evT>=0.25 then
		evT=0
		if st.parry then local ev=RS:FindFirstChild("ParryEvent") if ev then pcall(function() ev:FireServer() end) end end
		if st.slip then local ev=RS:FindFirstChild("WaterSlipEvent") if ev then pcall(function() ev:FireServer() end) end end
		if st.autoAbility then local ev=RS:FindFirstChild("UseAbility") if ev then pcall(function() ev:FireServer() end) end end
	end

	if st.sitHead then
		local t=getT() local hd=t and t.Character and t.Character:FindFirstChild("Head")
		if hd then h.Sit=true r.AssemblyLinearVelocity=Vector3.zero r.CFrame=hd.CFrame*CFrame.new(0,1.6,0) end
	end

	if st.orbit then
		local t=getT() local tr=t and t.Character and t.Character:FindFirstChild("HumanoidRootPart")
		if tr then ang=ang+dt*7 r.CFrame=CFrame.new(tr.Position+Vector3.new(math.cos(ang)*5,0,math.sin(ang)*5),tr.Position) end
	end

	if st.spin then r.CFrame=r.CFrame*CFrame.Angles(0,math.rad(42),0) end

	if floweyMode and #pellets>0 then
		pelAng=pelAng+dt*3
		for i,ch in ipairs(pellets) do
			if ch and ch.seat and ch.seat.Parent then
				local a=pelAng+(i*(math.pi*2/6)) local bob=math.sin(pelAng*2+i)*0.45
				local pos=r.Position+Vector3.new(math.cos(a)*4.6,bob,math.sin(a)*4.6)
				local baseCF=CFrame.new(pos,r.Position)*CFrame.Angles(math.sin(pelAng+i)*0.2,pelAng*1.5,math.cos(pelAng+i)*0.2)
				ch.seat.CFrame=baseCF ch.back.CFrame=baseCF*CFrame.new(0,0.85,0.6)
				for idx,lg in ipairs(ch.legs) do lg.CFrame=baseCF*CFrame.new(legOff[idx]) end
			end
		end
	end
end)
