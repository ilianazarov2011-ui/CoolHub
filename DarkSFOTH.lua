local P,CG=game:GetService("Players"),game:GetService("CoreGui")
local LP=P.LocalPlayer

if CG:FindFirstChild("SFOTH_BW2") then CG.SFOTH_BW2:Destroy() end
if workspace:FindFirstChild("BM75") then workspace.BM75:Destroy() end
if workspace:FindFirstChild("FloweyRing") then workspace.FloweyRing:Destroy() end

local SG=Instance.new("ScreenGui",CG)
SG.Name="SFOTH_BW2"

local M=Instance.new("Frame",SG)
M.Size=UDim2.new(0,260,0,300)
M.Position=UDim2.new(0.5,-130,0.18,0)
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
T.Text="DARK SFOTH // BigJoinRU"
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
	M.Size=min and UDim2.new(0,260,0,34) or UDim2.new(0,260,0,300)
	MB.Text=min and "+" or "—"
end)

local tabs,pgs={},{}
local function switchTab(idx)
	for j=1,4 do
		pgs[j].Visible=(j==idx)
		tabs[j].BackgroundColor3=(j==idx) and Color3.fromRGB(245,245,245) or Color3.fromRGB(26,26,26)
		tabs[j].TextColor3=(j==idx) and Color3.fromRGB(10,10,10) or Color3.fromRGB(210,210,210)
	end
end

for i,n in ipairs({"Босс","Бой","Тролл","Тулы"}) do
	local tb=Instance.new("TextButton",B)
	tb.Size=UDim2.new(0.225,0,0,26)
	tb.Position=UDim2.new(0.03+(i-1)*0.24,0,0,6)
	tb.Text=n
	tb.Font=Enum.Font.GothamBold
	tb.TextSize=11
	Instance.new("UICorner",tb).CornerRadius=UDim.new(0,6)

	if i<4 then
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
		pad.PaddingBottom=UDim.new(0,4)
		pad.PaddingLeft=UDim.new(0,1)
		pad.PaddingRight=UDim.new(0,6)

		local lay=Instance.new("UIListLayout",sc)
		lay.Padding=UDim.new(0,5)
		lay.SortOrder=Enum.SortOrder.LayoutOrder
		pgs[i]=sc
	else
		local p=Instance.new("Frame",B)
		p.Size=UDim2.new(0.94,0,1,-42)
		p.Position=UDim2.new(0.03,0,0,38)
		p.BackgroundTransparency=1
		pgs[i]=p
	end

	tabs[i]=tb
	tb.MouseButton1Click:Connect(function() switchTab(i) end)
end
switchTab(1)

local function btn(p,t,y,white)
	local b=Instance.new("TextButton",p)
	b.Size=UDim2.new(1,0,0,29)
	b.Position=UDim2.new(0,0,0,y or 0)
	b.Text=t
	b.Font=Enum.Font.GothamSemibold
	b.TextSize=11
	b.BackgroundColor3=white and Color3.fromRGB(245,245,245) or Color3.fromRGB(26,26,26)
	b.TextColor3=white and Color3.fromRGB(10,10,10) or Color3.fromRGB(245,245,245)
	Instance.new("UICorner",b).CornerRadius=UDim.new(0,6)
	local st=Instance.new("UIStroke",b)
	st.Color=white and Color3.fromRGB(255,255,255) or Color3.fromRGB(75,75,75)
	st.Thickness=1
	return b
end

local function tog(b,s,t)
	b.Text=t..(s and ": ON" or ": OFF")
	b.BackgroundColor3=s and Color3.fromRGB(245,245,245) or Color3.fromRGB(26,26,26)
	b.TextColor3=s and Color3.fromRGB(10,10,10) or Color3.fromRGB(245,245,245)
end

_G.SBW={pgs=pgs,btn=btn,tog=tog,st={spd=false,god=false,farm=false,sw=false,av=false,orb=false,spn=false,pmp=false,grabPlr=false,sitHead=false}}
local P=game:GetService("Players")
local LP=P.LocalPlayer
local UI=_G.SBW

local snd=Instance.new("Sound",workspace)
snd.Name="BM75"
snd.SoundId="rbxassetid://1845554017"
snd.Looped=true
snd.Volume=1.2

local bMe=UI.btn(UI.pgs[1],"Стать BigJoinRU: OFF",0,true)
local bBoss=UI.btn(UI.pgs[1],"Стать 75x75x75x2: OFF",0,false)
local bGod=UI.btn(UI.pgs[1],"Бессмертие (GodMode): OFF",0,false)
local bMus=UI.btn(UI.pgs[1],"Музыка: Вкл / Выкл",0,false)
local bSpd=UI.btn(UI.pgs[1],"Скорость 25: OFF",0,false)

bMus.MouseButton1Click:Connect(function() if snd.IsPlaying then snd:Stop() else snd:Play() end end)
bSpd.MouseButton1Click:Connect(function()
	UI.st.spd=not UI.st.spd
	UI.tog(bSpd,UI.st.spd,"Скорость 25")
	local h=LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
	if h and not UI.st.spd then h.WalkSpeed=UI.defaultSpeed or 16 end
end)

UI.floweyPellets={}
UI.floweyMode=false
UI.defaultSpeed=16
local activeMorph=nil

local function clearEffects(c,r)
	UI.floweyMode=false
	for _,p in ipairs(UI.floweyPellets) do if p and p.seat then p.seat:Destroy() end end
	UI.floweyPellets={}
	if workspace:FindFirstChild("FloweyRing") then workspace.FloweyRing:Destroy() end
	for _,v in ipairs(c:GetChildren()) do
		if v:IsA("Accessory") or v:IsA("Shirt") or v:IsA("Pants") or v:IsA("BodyColors") or v.Name=="HL" then v:Destroy() end
	end
	for _,v in ipairs(r:GetChildren()) do
		if v.Name=="TR" or v.Name=="KS" or v.Name=="KS2" or v.Name=="FL_Light" or v.Name=="A0" or v.Name=="A1" then v:Destroy() end
	end
end

local function loadSkin(userId,c)
	local ok,d=pcall(function() return P:CreateHumanoidModelFromUserId(userId) end)
	if ok and d then
		for _,v in ipairs(d:GetChildren()) do
			if v:IsA("Shirt") or v:IsA("Pants") or v:IsA("BodyColors") then v:Clone().Parent=c
			elseif v:IsA("Accessory") then
				local a=v:Clone() a.Parent=c
				local hd=a:FindFirstChild("Handle")
				local at=hd and hd:FindFirstChildOfClass("Attachment")
				if at then
					for _,pt in ipairs(c:GetChildren()) do
						local ta=pt:FindFirstChild(at.Name)
						if ta then hd.CFrame=pt.CFrame*ta.CFrame*at.CFrame:Inverse() local w=Instance.new("WeldConstraint",hd) w.Part0=hd w.Part1=pt break end
					end
				end
			elseif v:IsA("BasePart") then local mp=c:FindFirstChild(v.Name) if mp then mp.Color=v.Color end end
		end
		d:Destroy()
	end
end

local function resetToSelf()
	local c=LP.Character
	local h=c and c:FindFirstChildOfClass("Humanoid")
	local r=c and c:FindFirstChild("HumanoidRootPart")
	activeMorph=nil
	UI.tog(bMe,false,"Стать BigJoinRU")
	UI.tog(bBoss,false,"Стать 75x75x75x2")
	UI.st.spd=false
	UI.tog(bSpd,false,"Скорость 25")
	snd:Stop()
	if not c or not h or not r then return end
	clearEffects(c,r)
	h.WalkSpeed=UI.defaultSpeed or 16
	h.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.Viewer
	loadSkin(LP.UserId,c)
end

local function makeChair(parent)
	local seat=Instance.new("Part",parent)
	seat.Size=Vector3.new(1.4,0.2,1.4)
	seat.Color=Color3.fromRGB(165,110,55)
	seat.Material=Enum.Material.WoodPlanks
	seat.CanCollide=false
	seat.Anchored=true

	local back=Instance.new("Part",seat)
	back.Size=Vector3.new(1.4,1.5,0.2)
	back.Color=seat.Color
	back.Material=seat.Material
	back.CanCollide=false
	back.Anchored=true

	local legs={}
	for i=1,4 do
		local lg=Instance.new("Part",seat)
		lg.Size=Vector3.new(0.2,1.1,0.2)
		lg.Color=Color3.fromRGB(125,80,40)
		lg.Material=seat.Material
		lg.CanCollide=false
		lg.Anchored=true
		legs[i]=lg
	end
	return {seat=seat,back=back,legs=legs}
end

bMe.MouseButton1Click:Connect(function()
	if activeMorph=="me" then resetToSelf() return end
	local c=LP.Character
	local h=c and c:FindFirstChildOfClass("Humanoid")
	local r=c and c:FindFirstChild("HumanoidRootPart")
	if not c or not h or not r then return end

	if not activeMorph then UI.defaultSpeed=h.WalkSpeed end
	activeMorph="me"
	UI.tog(bMe,true,"Стать BigJoinRU")
	UI.tog(bBoss,false,"Стать 75x75x75x2")

	clearEffects(c,r)
	UI.st.spd=true UI.tog(bSpd,true,"Скорость 25")
	h.WalkSpeed=25 h.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None
	snd.SoundId="rbxassetid://1845554017" snd:Play()
	local ok,myId=pcall(function() return P:GetUserIdFromNameAsync("BigJoinRU") end)
	if ok and myId then loadSkin(myId,c) end

	local hl=Instance.new("Highlight",c) hl.Name="HL" hl.FillColor=Color3.fromRGB(255,215,0) hl.OutlineColor=Color3.fromRGB(80,255,90) hl.FillTransparency=0.72
	local a0=Instance.new("Attachment",r) a0.Name="A0" a0.Position=Vector3.new(0,1.8,0)
	local a1=Instance.new("Attachment",r) a1.Name="A1" a1.Position=Vector3.new(0,-1.8,0)
	local tr=Instance.new("Trail",r) tr.Name="TR" tr.Attachment0=a0 tr.Attachment1=a1 tr.Color=ColorSequence.new(Color3.fromRGB(255,230,40),Color3.fromRGB(50,255,80)) tr.Lifetime=0.7 tr.LightEmission=1

	local pe1=Instance.new("ParticleEmitter",r) pe1.Name="KS" pe1.Texture="rbxasset://textures/particles/sparkles_main.dds"
	pe1.Color=ColorSequence.new(Color3.fromRGB(255,235,50),Color3.fromRGB(255,170,0))
	pe1.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,0.6),NumberSequenceKeypoint.new(1,0)})
	pe1.Rate=28 pe1.Lifetime=NumberRange.new(0.8,1.3) pe1.Speed=NumberRange.new(2,5) pe1.SpreadAngle=Vector2.new(180,180) pe1.LightEmission=1

	local pe2=Instance.new("ParticleEmitter",r) pe2.Name="KS2" pe2.Texture="rbxasset://textures/particles/fire_main.dds"
	pe2.Color=ColorSequence.new(Color3.fromRGB(60,255,90),Color3.fromRGB(20,120,30))
	pe2.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,1.1),NumberSequenceKeypoint.new(1,0)})
	pe2.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0.4),NumberSequenceKeypoint.new(1,1)})
	pe2.Rate=20 pe2.Lifetime=NumberRange.new(0.6,1.1) pe2.Speed=NumberRange.new(2,4) pe2.EmissionDirection=Enum.NormalId.Top pe2.LightEmission=0.8

	local lt=Instance.new("PointLight",r) lt.Name="FL_Light" lt.Color=Color3.fromRGB(255,225,60) lt.Range=16 lt.Brightness=2.5

	local folder=Instance.new("Folder",workspace) folder.Name="FloweyRing"
	for i=1,6 do
		table.insert(UI.floweyPellets,makeChair(folder))
	end
	UI.floweyMode=true
end)

bBoss.MouseButton1Click:Connect(function()
	if activeMorph=="boss" then resetToSelf() return end
	local c=LP.Character
	local h=c and c:FindFirstChildOfClass("Humanoid")
	local r=c and c:FindFirstChild("HumanoidRootPart")
	if not c or not h or not r then return end

	if not activeMorph then UI.defaultSpeed=h.WalkSpeed end
	activeMorph="boss"
	UI.tog(bBoss,true,"Стать 75x75x75x2")
	UI.tog(bMe,false,"Стать BigJoinRU")

	clearEffects(c,r)
	UI.st.spd=true UI.tog(bSpd,true,"Скорость 25")
	h.WalkSpeed=25 h.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None
	snd.SoundId="rbxassetid://1837779548" snd:Play()
	loadSkin(9758228155,c)
	local hl=Instance.new("Highlight",c) hl.Name="HL" hl.FillColor=Color3.fromRGB(220,0,0) hl.FillTransparency=0.7
	local a0=Instance.new("Attachment",r) a0.Name="A0" a0.Position=Vector3.new(0,1.5,0)
	local a1=Instance.new("Attachment",r) a1.Name="A1" a1.Position=Vector3.new(0,-1.5,0)
	local tr=Instance.new("Trail",r) tr.Name="TR" tr.Attachment0=a0 tr.Attachment1=a1 tr.Color=ColorSequence.new(Color3.new(1,0,0),Color3.new(0,0,0)) tr.Lifetime=0.6
	local pe=Instance.new("ParticleEmitter",r) pe.Name="KS" pe.Color=ColorSequence.new(Color3.new(1,0,0),Color3.new(0,0,0)) pe.Size=NumberSequence.new(1.5,0) pe.Rate=18 pe.Lifetime=NumberRange.new(0.6,1) pe.Speed=NumberRange.new(2,4)
end)

bGod.MouseButton1Click:Connect(function()
	UI.st.god=not UI.st.god
	UI.tog(bGod,UI.st.god,"Бессмертие (GodMode)")
	local c=LP.Character
	local h=c and c:FindFirstChildOfClass("Humanoid")
	if UI.st.god and h then
		h:SetStateEnabled(Enum.HumanoidStateType.Dead,false) h.BreakJointsOnDeath=false h.MaxHealth=999999 h.Health=999999
		for _,pt in ipairs(c:GetDescendants()) do if pt:IsA("BasePart") then pt.CanTouch=false end end
	elseif c and h then
		h:SetStateEnabled(Enum.HumanoidStateType.Dead,true) h.MaxHealth=100 h.Health=100
		for _,pt in ipairs(c:GetDescendants()) do if pt:IsA("BasePart") then pt.CanTouch=true end end
	end
end)
local LP=game:GetService("Players").LocalPlayer
local UI=_G.SBW

local bFarm=UI.btn(UI.pgs[2],"Автофарм убийств: OFF",0,true)
local bGrab=UI.btn(UI.pgs[2],"Собрать все мечи с карты",0,false)
local bSw=UI.btn(UI.pgs[2],"Авто-удар: OFF",0,false)
local bAv=UI.btn(UI.pgs[2],"Анти-падение: OFF",0,false)

bFarm.MouseButton1Click:Connect(function() UI.st.farm=not UI.st.farm UI.tog(bFarm,UI.st.farm,"Автофарм убийств") end)
bSw.MouseButton1Click:Connect(function() UI.st.sw=not UI.st.sw UI.tog(bSw,UI.st.sw,"Авто-удар") end)
bAv.MouseButton1Click:Connect(function() UI.st.av=not UI.st.av UI.tog(bAv,UI.st.av,"Анти-падение") end)

bGrab.MouseButton1Click:Connect(function()
	local c=LP.Character
	local r=c and c:FindFirstChild("HumanoidRootPart")
	local bp=LP:FindFirstChild("Backpack")
	if not r then return end
	for _,v in ipairs(workspace:GetDescendants()) do
		if v:IsA("TouchTransmitter") and v.Parent then pcall(function() firetouchinterest(r,v.Parent,0) firetouchinterest(r,v.Parent,1) end)
		elseif v:IsA("ClickDetector") then pcall(function() fireclickdetector(v) end) end
	end
	if bp then
		for _,s in ipairs({game:GetService("ReplicatedStorage"),game:GetService("Lighting")}) do
			for _,i in ipairs(s:GetDescendants()) do if i:IsA("Tool") and not bp:FindFirstChild(i.Name) then pcall(function() i:Clone().Parent=bp end) end end
		end
	end
end)
local P=game:GetService("Players")
local LP=P.LocalPlayer
local UI=_G.SBW

local nb=Instance.new("TextBox",UI.pgs[3])
nb.Size=UDim2.new(1,0,0,26)
nb.PlaceholderText="Ник игрока (пусто = ближайший)"
nb.Text=""
nb.BackgroundColor3=Color3.fromRGB(26,26,26)
nb.TextColor3=Color3.new(1,1,1)
nb.TextSize=11
Instance.new("UICorner",nb).CornerRadius=UDim.new(0,6)

UI.getT=function()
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

local bCarry=UI.btn(UI.pgs[3],"Взять игрока в руку: OFF",0,true)
local bSit=UI.btn(UI.pgs[3],"Сесть на голову: OFF",0,false)
local bFling=UI.btn(UI.pgs[3],"Швырнуть игрока",0,false)
local bPmp=UI.btn(UI.pgs[3],"Тыквусы с неба: OFF",0,false)
local bExp=UI.btn(UI.pgs[3],"Взорвать игроков",0,false)
local bTp=UI.btn(UI.pgs[3],"ТП за спину",0,false)
local bOrb=UI.btn(UI.pgs[3],"Орбита: OFF",0,false)
local bSpn=UI.btn(UI.pgs[3],"Юла: OFF",0,false)

UI.grabbedTarget=nil
UI.releasePlayer=function()
	if UI.grabbedTarget and UI.grabbedTarget.Character then
		local tHum=UI.grabbedTarget.Character:FindFirstChildOfClass("Humanoid")
		if tHum then tHum.PlatformStand=false end
		for _,pt in ipairs(UI.grabbedTarget.Character:GetDescendants()) do if pt:IsA("BasePart") then pt.CanCollide=true end end
	end
	UI.grabbedTarget=nil
	UI.st.grabPlr=false
	UI.tog(bCarry,false,"Взять игрока в руку")
end

bCarry.MouseButton1Click:Connect(function()
	if UI.st.grabPlr then UI.releasePlayer()
	else local t=UI.getT() if t then UI.grabbedTarget=t UI.st.grabPlr=true UI.tog(bCarry,true,"Взять игрока в руку") end end
end)

bSit.MouseButton1Click:Connect(function()
	UI.st.sitHead=not UI.st.sitHead
	UI.tog(bSit,UI.st.sitHead,"Сесть на голову")
	local h=LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
	if h and not UI.st.sitHead then h.Sit=false end
end)

bFling.MouseButton1Click:Connect(function()
	local t=UI.getT()
	local c=LP.Character
	local r=c and c:FindFirstChild("HumanoidRootPart")
	local tr=t and t.Character and t.Character:FindFirstChild("HumanoidRootPart")
	if not r or not tr then return end
	local oldCF=r.CFrame
	local bv=Instance.new("BodyAngularVelocity",r)
	bv.AngularVelocity=Vector3.new(0,9999,0)
	bv.MaxTorque=Vector3.new(0,math.huge,0)
	for i=1,12 do
		if tr and tr.Parent then
			r.CFrame=tr.CFrame
			r.AssemblyLinearVelocity=Vector3.new(0,120,0)
		end
		task.wait(0.03)
	end
	bv:Destroy()
	r.AssemblyLinearVelocity=Vector3.zero
	r.AssemblyAngularVelocity=Vector3.zero
	r.CFrame=oldCF
end)

bPmp.MouseButton1Click:Connect(function() UI.st.pmp=not UI.st.pmp UI.tog(bPmp,UI.st.pmp,"Тыквусы с неба") end)
bOrb.MouseButton1Click:Connect(function() UI.st.orb=not UI.st.orb UI.tog(bOrb,UI.st.orb,"Орбита") end)
bSpn.MouseButton1Click:Connect(function() UI.st.spn=not UI.st.spn UI.tog(bSpn,UI.st.spn,"Юла") end)
bTp.MouseButton1Click:Connect(function() local t=UI.getT() if t and t.Character and LP.Character then LP.Character.HumanoidRootPart.CFrame=t.Character.HumanoidRootPart.CFrame*CFrame.new(0,0,3) end end)

bExp.MouseButton1Click:Connect(function()
	local q=string.lower(nb.Text)
	local my=LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
	local old=my and my.CFrame
	for _,pl in ipairs(P:GetPlayers()) do
		local r=pl~=LP and pl.Character and pl.Character:FindFirstChild("HumanoidRootPart")
		if r and (q=="" or string.find(string.lower(pl.Name),q)) then
			local e=Instance.new("Explosion",workspace) e.Position=r.Position e.BlastRadius=10
			if my then my.CFrame=r.CFrame my.AssemblyLinearVelocity=Vector3.new(0,150,0) task.wait(0.05) end
		end
	end
	if my and old then my.AssemblyLinearVelocity=Vector3.zero my.CFrame=old end
end)
local P,RS,LG,SP=game:GetService("Players"),game:GetService("ReplicatedStorage"),game:GetService("Lighting"),game:GetService("StarterPack")
local LP=P.LocalPlayer
local UI=_G.SBW

local idBox=Instance.new("TextBox",UI.pgs[4])
idBox.Size=UDim2.new(0.62,0,0,28)
idBox.Position=UDim2.new(0,0,0,2)
idBox.PlaceholderText="ID тула (напр. 168141301)"
idBox.Text=""
idBox.BackgroundColor3=Color3.fromRGB(26,26,26)
idBox.TextColor3=Color3.new(1,1,1)
idBox.TextSize=11
Instance.new("UICorner",idBox).CornerRadius=UDim.new(0,6)

local getIdBtn=UI.btn(UI.pgs[4],"Взять ID",2,true)
getIdBtn.Size=UDim2.new(0.35,0,0,28)
getIdBtn.Position=UDim2.new(0.65,0,0,2)

local function giveToolById(id)
	local bp=LP:FindFirstChild("Backpack")
	if not id or not bp then return end
	pcall(function()
		for _,o in ipairs(game:GetObjects("rbxassetid://"..tostring(id))) do
			if o:IsA("Tool") then o.Parent=bp
			else for _,s in ipairs(o:GetDescendants()) do if s:IsA("Tool") then s.Parent=bp end end end
		end
	end)
end

getIdBtn.MouseButton1Click:Connect(function() local id=string.match(idBox.Text,"%d+") if id then giveToolById(id) end end)

local scanBtn=UI.btn(UI.pgs[4],"🔄 Найти тулы в игре + Каталог",34,false)
scanBtn.Size=UDim2.new(1,0,0,26)

local scroll=Instance.new("ScrollingFrame",UI.pgs[4])
scroll.Size=UDim2.new(1,0,1,-66)
scroll.Position=UDim2.new(0,0,0,64)
scroll.BackgroundColor3=Color3.fromRGB(18,18,18)
scroll.BorderSizePixel=0
scroll.ScrollBarThickness=4
scroll.ScrollBarImageColor3=Color3.fromRGB(245,245,245)
Instance.new("UICorner",scroll).CornerRadius=UDim.new(0,6)

local lay=Instance.new("UIListLayout",scroll)
lay.Padding=UDim.new(0,3)

local presets={{n="Darkheart (Каталог)",id=168141301},{n="Venomshank (Каталог)",id=108158379},{n="Icedagger (Каталог)",id=83704165},{n="Windforce (Каталог)",id=77443461},{n="Illumina (Каталог)",id=16641274}}

local function addRow(label,cb)
	local b=Instance.new("TextButton",scroll)
	b.Size=UDim2.new(1,-6,0,25)
	b.Text="  ⚔️ "..label
	b.TextXAlignment=Enum.TextXAlignment.Left
	b.Font=Enum.Font.GothamSemibold
	b.TextSize=11
	b.BackgroundColor3=Color3.fromRGB(30,30,30)
	b.TextColor3=Color3.new(1,1,1)
	Instance.new("UICorner",b).CornerRadius=UDim.new(0,5)
	b.MouseButton1Click:Connect(cb)
end

local function scanTools()
	for _,c in ipairs(scroll:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
	local seen={}
	local places={RS,LG,SP,workspace}
	for _,pl in ipairs(P:GetPlayers()) do
		if pl:FindFirstChild("Backpack") then table.insert(places,pl.Backpack) end
		if pl.Character then table.insert(places,pl.Character) end
	end
	for _,place in ipairs(places) do
		for _,item in ipairs(place:GetDescendants()) do
			if item:IsA("Tool") and not seen[item.Name] then
				seen[item.Name]=true
				addRow(item.Name.." [Игра]",function()
					local bp=LP:FindFirstChild("Backpack")
					if bp then pcall(function() item:Clone().Parent=bp end) end
				end)
			end
		end
	end
	for _,pr in ipairs(presets) do addRow(pr.n,function() giveToolById(pr.id) end) end
	scroll.CanvasSize=UDim2.new(0,0,0,lay.AbsoluteContentSize.Y+6)
end
scanBtn.MouseButton1Click:Connect(scanTools)
scanTools()
local Run,DB=game:GetService("RunService"),game:GetService("Debris")
local LP=game:GetService("Players").LocalPlayer
local UI=_G.SBW

local legOff={Vector3.new(-0.55,-0.65,-0.55),Vector3.new(0.55,-0.65,-0.55),Vector3.new(-0.55,-0.65,0.55),Vector3.new(0.55,-0.65,0.55)}
local ang,pelAng,pt,sp,pc=0,0,0,nil,0

Run.Heartbeat:Connect(function(dt)
	local c=LP.Character
	local r=c and c:FindFirstChild("HumanoidRootPart")
	local h=c and c:FindFirstChildOfClass("Humanoid")
	if not r or not h then return end

	if UI.floweyMode and #UI.floweyPellets>0 then
		pelAng=pelAng+dt*3
		for i,ch in ipairs(UI.floweyPellets) do
			if ch and ch.seat and ch.seat.Parent then
				local a=pelAng+(i*(math.pi*2/6))
				local bob=math.sin(pelAng*2+i)*0.45
				local pos=r.Position+Vector3.new(math.cos(a)*4.6,bob,math.sin(a)*4.6)
				local baseCF=CFrame.new(pos,r.Position)*CFrame.Angles(math.sin(pelAng+i)*0.2,pelAng*1.5,math.cos(pelAng+i)*0.2)
				ch.seat.CFrame=baseCF
				ch.back.CFrame=baseCF*CFrame.new(0,0.85,0.6)
				for idx,lg in ipairs(ch.legs) do
					lg.CFrame=baseCF*CFrame.new(legOff[idx])
				end
			end
		end
	end

	if UI.st.god then
		h:SetStateEnabled(Enum.HumanoidStateType.Dead,false)
		h.BreakJointsOnDeath=false
		if h.Health<h.MaxHealth then h.Health=h.MaxHealth end
	end

	if UI.st.sitHead then
		local t=UI.getT()
		local tHead=t and t.Character and t.Character:FindFirstChild("Head")
		if tHead then
			h.Sit=true
			r.AssemblyLinearVelocity=Vector3.zero
			r.CFrame=tHead.CFrame*CFrame.new(0,1.6,0)
		end
	end

	if UI.st.grabPlr then
		local tChar=UI.grabbedTarget and UI.grabbedTarget.Character
		local tHrp=tChar and tChar:FindFirstChild("HumanoidRootPart")
		local tHum=tChar and tChar:FindFirstChildOfClass("Humanoid")
		if not tChar or not tHrp or not tHum or tHum.Health<=0 then
			UI.releasePlayer()
		else
			tHum.PlatformStand=true
			for _,part in ipairs(tChar:GetDescendants()) do if part:IsA("BasePart") then part.CanCollide=false end end
			local hand=c:FindFirstChild("Right Arm") or c:FindFirstChild("RightHand") or r
			tHrp.AssemblyLinearVelocity=Vector3.zero
			tHrp.AssemblyAngularVelocity=Vector3.zero
			tHrp.CFrame=hand.CFrame*CFrame.new(0,-1.5,-1.2)*CFrame.Angles(math.rad(90),0,0)
		end
	end

	if UI.st.spd and h.WalkSpeed<25 then h.WalkSpeed=25 end

	if UI.st.pmp then
		pt=pt+dt
		if pt>=0.35 and pc<15 then
			pt=0 pc=pc+1
			local t=UI.getT()
			local pos=(t and t.Character and t.Character:FindFirstChild("HumanoidRootPart") and t.Character.HumanoidRootPart.Position) or r.Position
			local cf=CFrame.new(pos+Vector3.new(math.random(-20,20),40,math.random(-20,20)))
			local p=Instance.new("Part",workspace) p.Size=Vector3.new(2.6,2.6,2.6) p.Color=Color3.new(0,0,0) p.Material=Enum.Material.SmoothPlastic p.CFrame=cf
			local m=Instance.new("SpecialMesh",p) m.MeshType=Enum.MeshType.FileMesh m.MeshId="rbxassetid://1158007" m.Scale=Vector3.new(2.3,2.3,2.3) m.VertexColor=Vector3.new(0,0,0)
			local core=Instance.new("Part",p) core.Size=Vector3.new(1.75,1.75,1.75) core.Shape=Enum.PartType.Ball core.Color=Color3.fromRGB(0,255,60) core.Material=Enum.Material.Neon core.CanCollide=false core.Massless=true core.CFrame=cf
			local w=Instance.new("WeldConstraint",core) w.Part0=p w.Part1=core
			local lt=Instance.new("PointLight",core) lt.Color=Color3.fromRGB(0,255,60) lt.Range=10 lt.Brightness=2
			DB:AddItem(p,4) task.delay(4,function() pc=math.max(0,pc-1) end)
		end
	end

	if UI.st.farm then
		local t=UI.getT()
		if t and t.Character and t.Character:FindFirstChild("HumanoidRootPart") then
			r.Velocity=Vector3.zero r.CFrame=t.Character.HumanoidRootPart.CFrame*CFrame.new(0,0,2.4)
			local tl=c:FindFirstChildOfClass("Tool") or LP.Backpack:FindFirstChildOfClass("Tool")
			if tl then if tl.Parent~=c then h:EquipTool(tl) end tl:Activate() end
		end
	elseif UI.st.sw then local tl=c:FindFirstChildOfClass("Tool") if tl then tl:Activate() end end

	if UI.st.av then
		if h.FloorMaterial~=Enum.Material.Air and r.Position.Y>-20 then sp=r.CFrame
		elseif r.Position.Y<-45 and sp then r.Velocity=Vector3.zero r.CFrame=sp+Vector3.new(0,4,0) end
	end

	if UI.st.orb then
		local t=UI.getT()
		if t and t.Character and t.Character:FindFirstChild("HumanoidRootPart") then
			ang=ang+dt*7 r.CFrame=CFrame.new(t.Character.HumanoidRootPart.Position+Vector3.new(math.cos(ang)*5,0,math.sin(ang)*5),t.Character.HumanoidRootPart.Position)
		end
	end

	if UI.st.spn then r.CFrame=r.CFrame*CFrame.Angles(0,math.rad(40),0) end
end)
