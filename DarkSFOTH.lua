local P, CG, RS, Run, UIS = game:GetService("Players"), game:GetService("CoreGui"), game:GetService("ReplicatedStorage"), game:GetService("RunService"), game:GetService("UserInputService")
local LP = P.LocalPlayer

local function addHubStat(key, val, isMax)
	local fn = (type(getgenv) == "function" and getgenv().CoolHub_AddStat) or _G.CoolHub_AddStat
	if type(fn) == "function" then pcall(fn, key, val, isMax) end
end

local guiParent = (type(gethui) == "function" and gethui()) or CG
if not pcall(function() return guiParent.Name end) then guiParent = LP:WaitForChild("PlayerGui") end
if guiParent:FindFirstChild("CoolHub_SFOTH_FE") then guiParent.CoolHub_SFOTH_FE:Destroy() end
if workspace:FindFirstChild("BM75") then workspace.BM75:Destroy() end
if workspace:FindFirstChild("FloweyRing") then workspace.FloweyRing:Destroy() end

local SG = Instance.new("ScreenGui", guiParent)
SG.Name = "CoolHub_SFOTH_FE"
SG.ResetOnSpawn = false
SG.IgnoreGuiInset = false

local M = Instance.new("Frame", SG)
M.Size = UDim2.new(0, 485, 0, 305)
M.Position = UDim2.new(0.5, 0, 0.54, 0)
M.AnchorPoint = Vector2.new(0.5, 0.5)
M.BackgroundColor3 = Color3.fromRGB(11, 11, 11)
Instance.new("UICorner", M).CornerRadius = UDim.new(0, 12)

local scObj = Instance.new("UIScale", M)
local cam = workspace.CurrentCamera
if cam and cam.ViewportSize.Y < 420 then scObj.Scale = math.clamp(cam.ViewportSize.Y / 360, 0.75, 1) end

local S = Instance.new("UIStroke", M) S.Color = Color3.fromRGB(245, 245, 245) S.Thickness = 1.5
local H = Instance.new("Frame", M) H.Size = UDim2.new(1, 0, 0, 40) H.BackgroundColor3 = Color3.fromRGB(20, 20, 20) H.BorderSizePixel = 0
Instance.new("UICorner", H).CornerRadius = UDim.new(0, 12)

local drag, dIn, dStart, sPos
H.InputBegan:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
		drag = true dStart = i.Position sPos = M.Position
		i.Changed:Connect(function() if i.UserInputState == Enum.UserInputState.End then drag = false end end)
	end
end)
H.InputChanged:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then dIn = i end end)
UIS.InputChanged:Connect(function(i) if i == dIn and drag then local d = i.Position - dStart M.Position = UDim2.new(sPos.X.Scale, sPos.X.Offset + d.X, sPos.Y.Scale, sPos.Y.Offset + d.Y) end end)

local T = Instance.new("TextLabel", H) T.Size = UDim2.new(1, -90, 1, 0) T.Position = UDim2.new(0, 14, 0, 0) T.Text = "COOLHUB // DARK SFOTH v2"
T.TextColor3 = Color3.new(1, 1, 1) T.BackgroundTransparency = 1 T.TextXAlignment = Enum.TextXAlignment.Left T.Font = Enum.Font.GothamBlack T.TextSize = 14

local MB = Instance.new("TextButton", H) MB.Size = UDim2.new(0, 28, 0, 28) MB.Position = UDim2.new(1, -68, 0, 6) MB.Text = "—"
MB.Font = Enum.Font.GothamBold MB.TextSize = 13 MB.BackgroundColor3 = Color3.fromRGB(245, 245, 245) MB.TextColor3 = Color3.fromRGB(10, 10, 10)
Instance.new("UICorner", MB).CornerRadius = UDim.new(0, 7)

local CB = Instance.new("TextButton", H) CB.Size = UDim2.new(0, 28, 0, 28) CB.Position = UDim2.new(1, -34, 0, 6) CB.Text = "X"
CB.Font = Enum.Font.GothamBold CB.TextSize = 13 CB.BackgroundColor3 = Color3.fromRGB(245, 245, 245) CB.TextColor3 = Color3.fromRGB(10, 10, 10)
Instance.new("UICorner", CB).CornerRadius = UDim.new(0, 7)

local Body = Instance.new("Frame", M) Body.Size = UDim2.new(1, 0, 1, -40) Body.Position = UDim2.new(0, 0, 0, 40) Body.BackgroundTransparency = 1
local min = false
MB.MouseButton1Click:Connect(function() min = not min Body.Visible = not min M.Size = min and UDim2.new(0, 485, 0, 40) or UDim2.new(0, 485, 0, 305) MB.Text = min and "+" or "—" end)

local Side = Instance.new("Frame", Body) Side.Size = UDim2.new(0, 128, 1, -14) Side.Position = UDim2.new(0, 8, 0, 7) Side.BackgroundColor3 = Color3.fromRGB(16, 16, 16)
Instance.new("UICorner", Side).CornerRadius = UDim.new(0, 10)
Instance.new("UIListLayout", Side).Padding = UDim.new(0, 5)
local sPad = Instance.new("UIPadding", Side) sPad.PaddingTop = UDim.new(0, 7) sPad.PaddingLeft = UDim.new(0, 6) sPad.PaddingRight = UDim.new(0, 6)

local Cont = Instance.new("Frame", Body) Cont.Size = UDim2.new(1, -150, 1, -14) Cont.Position = UDim2.new(0, 142, 0, 7) Cont.BackgroundTransparency = 1
local tabs, pgs = {}, {}
local function switch(idx)
	for j = 1, 4 do
		pgs[j].Visible = (j == idx)
		tabs[j].BackgroundColor3 = (j == idx) and Color3.fromRGB(245, 245, 245) or Color3.fromRGB(24, 24, 24)
		tabs[j].TextColor3 = (j == idx) and Color3.fromRGB(10, 10, 10) or Color3.fromRGB(215, 215, 215)
	end
end

for i, n in ipairs({ "Бой и Защита", "Троллинг", "Мечи и Хитбокс", "Морфы и Бег" }) do
	local tb = Instance.new("TextButton", Side) tb.Size = UDim2.new(1, 0, 0, 32) tb.Text = n tb.Font = Enum.Font.GothamBold tb.TextSize = 11
	Instance.new("UICorner", tb).CornerRadius = UDim.new(0, 7) tabs[i] = tb
	local sc = Instance.new("ScrollingFrame", Cont) sc.Size = UDim2.new(1, 0, 1, 0) sc.BackgroundTransparency = 1 sc.BorderSizePixel = 0
	sc.ScrollBarThickness = 3 sc.ScrollBarImageColor3 = Color3.fromRGB(245, 245, 245) sc.AutomaticCanvasSize = Enum.AutomaticSize.Y sc.CanvasSize = UDim2.new(0, 0, 0, 0)
	Instance.new("UIListLayout", sc).Padding = UDim.new(0, 5) Instance.new("UIPadding", sc).PaddingRight = UDim.new(0, 6)
	pgs[i] = sc tb.MouseButton1Click:Connect(function() switch(i) end)
end
switch(1)

local function btn(p, t, w)
	local b = Instance.new("TextButton", p) b.Size = UDim2.new(1, 0, 0, 30) b.Text = t b.Font = Enum.Font.GothamSemibold b.TextSize = 11
	b.BackgroundColor3 = w and Color3.fromRGB(245, 245, 245) or Color3.fromRGB(24, 24, 24) b.TextColor3 = w and Color3.fromRGB(10, 10, 10) or Color3.fromRGB(240, 240, 240)
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)
	local st = Instance.new("UIStroke", b) st.Color = w and Color3.new(1, 1, 1) or Color3.fromRGB(65, 65, 65) st.Thickness = 1 return b
end
local function tog(b, s, t) b.Text = t .. (s and ": ON" or ": OFF") b.BackgroundColor3 = s and Color3.fromRGB(245, 245, 245) or Color3.fromRGB(24, 24, 24) b.TextColor3 = s and Color3.fromRGB(10, 10, 10) or Color3.fromRGB(240, 240, 240) end

local st = { invis = false, slip = false, parry = false, antiDP = false, antiWall = false, antiVoid = false, autoHeal = false, reach = false, reachSize = 18, reachVis = true, autoSwing = false, autoAbility = false, aimLock = false, grabPlr = false, sitHead = false, orbit = false, spin = false, spd = false, noclip = false, fly = false }

-- === ВКЛАДКА 1: БОЙ И ЗАЩИТА ===
local bInvis = btn(pgs[1], "Серверная невидимость: OFF", true)
local bParry = btn(pgs[1], "Авто-Парирование (Parry): OFF", false)
local bHeal = btn(pgs[1], "Мгновенный хил (HealPad)", false)
local bAutoHeal = btn(pgs[1], "Авто-хил при HP < 45%: OFF", false)
local bDP = btn(pgs[1], "Защита от плит смерти (DeathPlates): OFF", false)
local bWall = btn(pgs[1], "Убрать барьеры (CoColisNoClipWall): OFF", false)
local bVoid = btn(pgs[1], "Защита от пустоты (Anti-Void): OFF", false)
local bSlip = btn(pgs[1], "Спам скольжения (WaterSlip): OFF", false)
local bOver = btn(pgs[1], "Скрыть / Показать ник над головой", false)

local function triggerHealPad()
	local r = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
	if not r then return end
	for _, obj in ipairs(workspace:GetDescendants()) do
		if obj.Name == "HealPad" then
			local pt = obj:IsA("BasePart") and obj or obj:FindFirstChildWhichIsA("BasePart")
			if pt then
				if firetouchinterest then
					pcall(function() firetouchinterest(r, pt, 0) firetouchinterest(r, pt, 1) end)
				else
					local old = r.CFrame r.CFrame = pt.CFrame + Vector3.new(0, 3, 0) task.wait(0.15) r.CFrame = old
				end
				break
			end
		end
	end
end

bInvis.MouseButton1Click:Connect(function()
	st.invis = not st.invis tog(bInvis, st.invis, "Серверная невидимость")
	local vw = workspace:FindFirstChild("VOIDWANDERER")
	local ev = vw and vw:FindFirstChild("WindforceStand") and vw.WindforceStand:FindFirstChild("VoidWanderer") and vw.WindforceStand.VoidWanderer:FindFirstChild("InvisibilityEvent")
	if ev then pcall(function() ev:FireServer(st.invis) end) end
end)

bParry.MouseButton1Click:Connect(function() st.parry = not st.parry tog(bParry, st.parry, "Авто-Парирование (Parry)") end)
bHeal.MouseButton1Click:Connect(function() task.spawn(triggerHealPad) end)
bAutoHeal.MouseButton1Click:Connect(function() st.autoHeal = not st.autoHeal tog(bAutoHeal, st.autoHeal, "Авто-хил при HP < 45%") end)
bSlip.MouseButton1Click:Connect(function() st.slip = not st.slip tog(bSlip, st.slip, "Спам скольжения (WaterSlip)") end)
bOver.MouseButton1Click:Connect(function() local ev = RS:FindFirstChild("ToggleOverheadEvent") if ev then pcall(function() ev:FireServer() end) end end)

bDP.MouseButton1Click:Connect(function()
	st.antiDP = not st.antiDP tog(bDP, st.antiDP, "Защита от плит смерти (DeathPlates)")
	local dp = workspace:FindFirstChild("DeathPlates")
	if dp then for _, p in ipairs(dp:GetDescendants()) do if p:IsA("BasePart") then p.CanTouch = not st.antiDP end end end
end)

bWall.MouseButton1Click:Connect(function()
	st.antiWall = not st.antiWall tog(bWall, st.antiWall, "Убрать барьеры (CoColisNoClipWall)")
	local cw = workspace:FindFirstChild("CoColisNoClipWall")
	if cw then for _, p in ipairs(cw:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide = not st.antiWall end end end
end)

bVoid.MouseButton1Click:Connect(function() st.antiVoid = not st.antiVoid tog(bVoid, st.antiVoid, "Защита от пустоты (Anti-Void)") end)
-- === ВКЛАДКА 2: ТРОЛЛИНГ ===
local nb = Instance.new("TextBox", pgs[2])
nb.Size = UDim2.new(1, 0, 0, 28) nb.PlaceholderText = "Ник игрока (пусто = ближайший)" nb.Text = ""
nb.BackgroundColor3 = Color3.fromRGB(24, 24, 24) nb.TextColor3 = Color3.new(1, 1, 1) nb.TextSize = 11
Instance.new("UICorner", nb).CornerRadius = UDim.new(0, 7)

local function getT()
	local q = string.lower(nb.Text)
	local my = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
	local best, dist = nil, math.huge
	for _, pl in ipairs(P:GetPlayers()) do
		local r = pl ~= LP and pl.Character and pl.Character:FindFirstChild("HumanoidRootPart")
		local h = pl.Character and pl.Character:FindFirstChildOfClass("Humanoid")
		if r and h and h.Health > 0 then
			if q ~= "" and (string.find(string.lower(pl.Name), q) or string.find(string.lower(pl.DisplayName), q)) then return pl
			elseif q == "" and my then local d = (r.Position - my.Position).Magnitude if d < dist then dist = d best = pl end end
		end
	end
	return best
end

local bFling = btn(pgs[2], "Выбросить игрока за карту (Fling)", true)
local bSit = btn(pgs[2], "Сесть на голову игроку: OFF", false)
local bOrbit = btn(pgs[2], "Орбита вокруг игрока: OFF", false)
local bSpin = btn(pgs[2], "Бешеная юла: OFF", false)
local bTp = btn(pgs[2], "Телепорт за спину", false)

bFling.MouseButton1Click:Connect(function()
	local t = getT() local r = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
	local tr = t and t.Character and t.Character:FindFirstChild("HumanoidRootPart")
	if not r or not tr then return end
	local oldCF = r.CFrame
	local bv = Instance.new("BodyAngularVelocity", r) bv.AngularVelocity = Vector3.new(0, 9999, 0) bv.MaxTorque = Vector3.new(0, math.huge, 0)
	for i = 1, 14 do if tr and tr.Parent then r.CFrame = tr.CFrame r.AssemblyLinearVelocity = Vector3.new(0, 140, 0) end task.wait(0.03) end
	bv:Destroy() r.AssemblyLinearVelocity = Vector3.zero r.AssemblyAngularVelocity = Vector3.zero r.CFrame = oldCF
end)

bSit.MouseButton1Click:Connect(function()
	st.sitHead = not st.sitHead tog(bSit, st.sitHead, "Сесть на голову игроку")
	local h = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
	if h and not st.sitHead then h.Sit = false end
end)
bOrbit.MouseButton1Click:Connect(function() st.orbit = not st.orbit tog(bOrbit, st.orbit, "Орбита вокруг игрока") end)
bSpin.MouseButton1Click:Connect(function() st.spin = not st.spin tog(bSpin, st.spin, "Бешеная юла") end)
bTp.MouseButton1Click:Connect(function() local t = getT() if t and t.Character and LP.Character then LP.Character.HumanoidRootPart.CFrame = t.Character.HumanoidRootPart.CFrame * CFrame.new(0, 0, 3) end end)

-- === ВКЛАДКА 3: МЕЧИ И ХИТБОКС ===
local bReach = btn(pgs[3], "Хитбокс меча (Reach): OFF", true)
local bReachVis = btn(pgs[3], "Подсветка хитбокса: ON", false)

local szRow = Instance.new("Frame", pgs[3])
szRow.Size = UDim2.new(1, 0, 0, 30) szRow.BackgroundColor3 = Color3.fromRGB(24, 24, 24)
Instance.new("UICorner", szRow).CornerRadius = UDim.new(0, 7)
local szSt = Instance.new("UIStroke", szRow) szSt.Color = Color3.fromRGB(65, 65, 65) szSt.Thickness = 1

local bMin = Instance.new("TextButton", szRow)
bMin.Size = UDim2.new(0, 38, 1, 0) bMin.Text = "-2" bMin.Font = Enum.Font.GothamBlack bMin.TextSize = 11
bMin.BackgroundColor3 = Color3.fromRGB(36, 36, 36) bMin.TextColor3 = Color3.new(1, 1, 1)
Instance.new("UICorner", bMin).CornerRadius = UDim.new(0, 7)

local szLbl = Instance.new("TextLabel", szRow)
szLbl.Size = UDim2.new(1, -80, 1, 0) szLbl.Position = UDim2.new(0, 40, 0, 0) szLbl.BackgroundTransparency = 1
szLbl.TextColor3 = Color3.fromRGB(245, 245, 245) szLbl.Font = Enum.Font.GothamBold szLbl.TextSize = 11
szLbl.Text = "Размер хитбокса: " .. st.reachSize

local bPls = Instance.new("TextButton", szRow)
bPls.Size = UDim2.new(0, 38, 1, 0) bPls.Position = UDim2.new(1, -38, 0, 0) bPls.Text = "+2" bPls.Font = Enum.Font.GothamBlack bPls.TextSize = 11
bPls.BackgroundColor3 = Color3.fromRGB(245, 245, 245) bPls.TextColor3 = Color3.fromRGB(10, 10, 10)
Instance.new("UICorner", bPls).CornerRadius = UDim.new(0, 7)

local bGrabAll = btn(pgs[3], "Собрать ВСЕ мечи и вещи со стендов", false)
local bCarry = btn(pgs[3], "Взять игрока в правую руку: OFF", false)
local bSwing = btn(pgs[3], "Авто-удар / Авто-стрельба: OFF", false)
local bAbil = btn(pgs[3], "Авто-способность (UseAbility): OFF", false)
local bAim = btn(pgs[3], "Авто-наводка на врага (Lock-On): OFF", false)
local bEquipAll = btn(pgs[3], "Взять в руки ВСЕ тулы сразу (Фан)", false)
local bDropAll = btn(pgs[3], "Выкинуть все тулы из рук", false)

local origSizes = {}
local function restoreTools()
	for hd, sz in pairs(origSizes) do
		if hd and hd.Parent then
			hd.Size = sz hd.Massless = false
			local sb = hd:FindFirstChild("CH_Box") if sb then sb:Destroy() end
		end
	end
end

bReach.MouseButton1Click:Connect(function()
	st.reach = not st.reach tog(bReach, st.reach, "Хитбокс меча (Reach)")
	if not st.reach then restoreTools() end
end)

bReachVis.MouseButton1Click:Connect(function()
	st.reachVis = not st.reachVis tog(bReachVis, st.reachVis, "Подсветка хитбокса")
	if not st.reachVis then
		for hd, _ in pairs(origSizes) do
			if hd and hd.Parent and hd:FindFirstChild("CH_Box") then hd.CH_Box:Destroy() end
		end
	end
end)

bMin.MouseButton1Click:Connect(function() st.reachSize = math.clamp(st.reachSize - 2, 4, 65) szLbl.Text = "Размер хитбокса: " .. st.reachSize end)
bPls.MouseButton1Click:Connect(function() st.reachSize = math.clamp(st.reachSize + 2, 4, 65) szLbl.Text = "Размер хитбокса: " .. st.reachSize end)

local grabbedPlr = nil
local function releasePlr()
	if grabbedPlr and grabbedPlr.Character then
		local th = grabbedPlr.Character:FindFirstChildOfClass("Humanoid") if th then th.PlatformStand = false end
		for _, pt in ipairs(grabbedPlr.Character:GetDescendants()) do if pt:IsA("BasePart") then pt.CanCollide = true end end
	end
	grabbedPlr = nil st.grabPlr = false tog(bCarry, false, "Взять игрока в правую руку")
end

bCarry.MouseButton1Click:Connect(function()
	if st.grabPlr then releasePlr()
	else local t = getT() if t then grabbedPlr = t st.grabPlr = true tog(bCarry, true, "Взять игрока в правую руку") end end
end)

bGrabAll.MouseButton1Click:Connect(function()
	local r = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") if not r then return end
	for _, v in ipairs(workspace:GetDescendants()) do
		if v:IsA("TouchTransmitter") and v.Parent then pcall(function() firetouchinterest(r, v.Parent, 0) firetouchinterest(r, v.Parent, 1) end)
		elseif v:IsA("ClickDetector") then pcall(function() fireclickdetector(v) end) end
	end
	bGrabAll.Text = "Все вещи собраны!" task.wait(1.2) bGrabAll.Text = "Собрать ВСЕ мечи и вещи со стендов"
end)

bSwing.MouseButton1Click:Connect(function() st.autoSwing = not st.autoSwing tog(bSwing, st.autoSwing, "Авто-удар / Авто-стрельба") end)
bAbil.MouseButton1Click:Connect(function() st.autoAbility = not st.autoAbility tog(bAbil, st.autoAbility, "Авто-способность (UseAbility)") end)
bAim.MouseButton1Click:Connect(function() st.aimLock = not st.aimLock tog(bAim, st.aimLock, "Авто-наводка на врага (Lock-On)") end)

bEquipAll.MouseButton1Click:Connect(function()
	local c = LP.Character local bp = LP:FindFirstChild("Backpack") if not c or not bp then return end
	for _, tl in ipairs(bp:GetChildren()) do if tl:IsA("Tool") then tl.Parent = c end end
end)

bDropAll.MouseButton1Click:Connect(function()
	local c = LP.Character if not c then return end
	for _, tl in ipairs(c:GetChildren()) do if tl:IsA("Tool") then tl.Parent = workspace end end
end)

-- Точечный сбор всех 17 реальных мечей и предметов из дампа
local rareItems = {
	{ name = "Illumina", stand = "IlluminaStand" },
	{ name = "Darkheart", stand = "DarkheartStand" },
	{ name = "Windforce", stand = "WindforceStand" },
	{ name = "VoidWanderer", stand = "VOIDWANDERER" },
	{ name = "NightFall", stand = "NightFallStand" },
	{ name = "Firebrand", stand = "FirebrandStand" },
	{ name = "WaterBrand", stand = "WaterBrandStand" },
	{ name = "StaticSpark", stand = "StaticSparkStand" },
	{ name = "Ice Dagger", stand = "Ice Dagger" },
	{ name = "IceDing Sword", stand = "IceDing Sword" },
	{ name = "Eerie Pumpkin Sword", stand = "Earie Pumpkin Stand" },
	{ name = "Healing Edge", stand = "Stand" },
	{ name = "Grass Dagger", stand = "Grass Dagger  Stand" },
	{ name = "Rusty Sword", stand = "Rusty Sword Stand" },
	{ name = "JetBoots", stand = "JetbootStand" },
	{ name = "ShieldSphere", stand = "ShieldSphereStand" },
	{ name = "MedKit", stand = "MedKitStand" }
}

for _, entry in ipairs(rareItems) do
	local gb = btn(pgs[3], "Забрать: " .. entry.name, false)
	gb.MouseButton1Click:Connect(function()
		local r = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") if not r then return end
		local targetPart, clickDet = nil, nil
		for _, o in ipairs(workspace:GetDescendants()) do
			if o.Name == entry.name or o.Name == entry.stand then
				local cd = o:FindFirstChildWhichIsA("ClickDetector", true)
				if cd then clickDet = cd end
				local pt = o:IsA("BasePart") and o or o:FindFirstChild("Handle") or o:FindFirstChildWhichIsA("BasePart", true)
				if pt then targetPart = pt end
				if o:IsA("Tool") and targetPart then break end
			end
		end
		if clickDet and fireclickdetector then
			pcall(function() fireclickdetector(clickDet) end)
			gb.Text = "Взято: " .. entry.name task.wait(1) gb.Text = "Забрать: " .. entry.name
		elseif targetPart then
			if firetouchinterest then
				pcall(function() firetouchinterest(r, targetPart, 0) firetouchinterest(r, targetPart, 1) end)
				gb.Text = "Подобрано: " .. entry.name task.wait(1) gb.Text = "Забрать: " .. entry.name
			else
				local old = r.CFrame gb.Text = "Телепорт к " .. entry.name .. "..."
				r.CFrame = targetPart.CFrame + Vector3.new(0, 2, 0) task.wait(0.18) r.CFrame = old
				gb.Text = "Забрать: " .. entry.name
			end
		else
			gb.Text = "Нет на карте: " .. entry.name task.wait(1) gb.Text = "Забрать: " .. entry.name
end
end)
end
-- === ВКЛАДКА 4: МОРФЫ И ДВИЖЕНИЕ ===
local snd = Instance.new("Sound", workspace) snd.Name = "BM75" snd.SoundId = "rbxassetid://1845554017" snd.Looped = true snd.Volume = 1.2
local bMe = btn(pgs[4], "Стать BigJoinRU (Стулья + Искры): OFF", true)
local bBoss = btn(pgs[4], "Стать 75x75x75x2: OFF", false)
local bMus = btn(pgs[4], "Музыка образа: Вкл / Выкл", false)
local bSpd = btn(pgs[4], "Скорость бега 42: OFF", false)
local bNoclip = btn(pgs[4], "Сквозь стены (Noclip): OFF", false)
local bFly = btn(pgs[4], "Полёт (Fly Джойстик): OFF", false)

bMus.MouseButton1Click:Connect(function() if snd.IsPlaying then snd:Stop() else snd:Play() end end)
bSpd.MouseButton1Click:Connect(function()
	st.spd = not st.spd tog(bSpd, st.spd, "Скорость бега 42")
	local h = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid") if h and not st.spd then h.WalkSpeed = 16 end
end)
bNoclip.MouseButton1Click:Connect(function()
	st.noclip = not st.noclip tog(bNoclip, st.noclip, "Сквозь стены (Noclip)")
	if not st.noclip and LP.Character then for _, v in ipairs(LP.Character:GetDescendants()) do if v:IsA("BasePart") then v.CanCollide = true end end end
end)

local flyBV, flyBG
bFly.MouseButton1Click:Connect(function()
	st.fly = not st.fly tog(bFly, st.fly, "Полёт (Fly Джойстик)")
	local c = LP.Character local r = c and c:FindFirstChild("HumanoidRootPart") local h = c and c:FindFirstChildOfClass("Humanoid")
	if st.fly and r and h then
		h.PlatformStand = true
		flyBG = Instance.new("BodyGyro", r) flyBG.P = 9e4 flyBG.MaxTorque = Vector3.new(9e9, 9e9, 9e9) flyBG.CFrame = r.CFrame
		flyBV = Instance.new("BodyVelocity", r) flyBV.Velocity = Vector3.zero flyBV.MaxForce = Vector3.new(9e9, 9e9, 9e9)
	else
		if flyBV then flyBV:Destroy() flyBV = nil end
		if flyBG then flyBG:Destroy() flyBG = nil end
		if h then h.PlatformStand = false end
	end
end)

local pellets, floweyMode, activeMorph = {}, false, nil
local function clearFx(c, r)
	floweyMode = false
	for _, p in ipairs(pellets) do if p and p.seat then p.seat:Destroy() end end
	pellets = {} if workspace:FindFirstChild("FloweyRing") then workspace.FloweyRing:Destroy() end
	for _, v in ipairs(c:GetChildren()) do if v:IsA("Accessory") or v:IsA("Shirt") or v:IsA("Pants") or v:IsA("BodyColors") or v.Name == "HL" then v:Destroy() end end
	for _, v in ipairs(r:GetChildren()) do if v.Name == "KS" then v:Destroy() end end
end

local function loadSkin(userId, c)
	local ok, d = pcall(function() return P:CreateHumanoidModelFromUserId(userId) end)
	if ok and d then
		for _, v in ipairs(d:GetChildren()) do
			if v:IsA("Shirt") or v:IsA("Pants") or v:IsA("BodyColors") then v:Clone().Parent = c
			elseif v:IsA("Accessory") then
				local a = v:Clone() a.Parent = c local hd = a:FindFirstChild("Handle") local at = hd and hd:FindFirstChildOfClass("Attachment")
				if at then for _, pt in ipairs(c:GetChildren()) do local ta = pt:FindFirstChild(at.Name) if ta then hd.CFrame = pt.CFrame * ta.CFrame * at.CFrame:Inverse() local w = Instance.new("WeldConstraint", hd) w.Part0 = hd w.Part1 = pt break end end end
			elseif v:IsA("BasePart") then local mp = c:FindFirstChild(v.Name) if mp then mp.Color = v.Color end end
		end
		d:Destroy()
	end
end

local function resetMorph()
	local c = LP.Character local h = c and c:FindFirstChildOfClass("Humanoid") local r = c and c:FindFirstChild("HumanoidRootPart")
	activeMorph = nil tog(bMe, false, "Стать BigJoinRU (Стулья + Искры)") tog(bBoss, false, "Стать 75x75x75x2") snd:Stop()
	if c and h and r then clearFx(c, r) loadSkin(LP.UserId, c) end
end

local function makeChair(parent)
	local seat = Instance.new("Part", parent) seat.Size = Vector3.new(1.4, 0.2, 1.4) seat.Color = Color3.fromRGB(165, 110, 55) seat.Material = Enum.Material.WoodPlanks seat.CanCollide = false seat.Anchored = true
	local back = Instance.new("Part", seat) back.Size = Vector3.new(1.4, 1.5, 0.2) back.Color = seat.Color back.Material = seat.Material back.CanCollide = false back.Anchored = true
	local legs = {} for i = 1, 4 do local lg = Instance.new("Part", seat) lg.Size = Vector3.new(0.2, 1.1, 0.2) lg.Color = Color3.fromRGB(125, 80, 40) lg.Material = seat.Material lg.CanCollide = false lg.Anchored = true legs[i] = lg end
	return { seat = seat, back = back, legs = legs }
end

bMe.MouseButton1Click:Connect(function()
	if activeMorph == "me" then resetMorph() return end
	local c = LP.Character local h = c and c:FindFirstChildOfClass("Humanoid") local r = c and c:FindFirstChild("HumanoidRootPart")
	if not c or not h or not r then return end
	activeMorph = "me" tog(bMe, true, "Стать BigJoinRU (Стулья + Искры)") tog(bBoss, false, "Стать 75x75x75x2") clearFx(c, r)
	snd.SoundId = "rbxassetid://1845554017" snd:Play()
	local ok, myId = pcall(function() return P:GetUserIdFromNameAsync("BigJoinRU") end)
	if ok and myId then loadSkin(myId, c) end
	local hl = Instance.new("Highlight", c) hl.Name = "HL" hl.FillColor = Color3.fromRGB(255, 215, 0) hl.OutlineColor = Color3.fromRGB(80, 255, 90) hl.FillTransparency = 0.72
	local pe = Instance.new("ParticleEmitter", r) pe.Name = "KS" pe.Texture = "rbxasset://textures/particles/sparkles_main.dds" pe.Color = ColorSequence.new(Color3.fromRGB(255, 235, 50), Color3.fromRGB(60, 255, 90)) pe.Size = NumberSequence.new(0.6, 0) pe.Rate = 25 pe.Lifetime = NumberRange.new(0.8, 1.2) pe.Speed = NumberRange.new(2, 5) pe.SpreadAngle = Vector2.new(180, 180)
	local folder = Instance.new("Folder", workspace) folder.Name = "FloweyRing"
	for i = 1, 6 do table.insert(pellets, makeChair(folder)) end
	floweyMode = true
end)

bBoss.MouseButton1Click:Connect(function()
	if activeMorph == "boss" then resetMorph() return end
	local c = LP.Character local h = c and c:FindFirstChildOfClass("Humanoid") local r = c and c:FindFirstChild("HumanoidRootPart")
	if not c or not h or not r then return end
	activeMorph = "boss" tog(bBoss, true, "Стать 75x75x75x2") tog(bMe, false, "Стать BigJoinRU (Стулья + Искры)") clearFx(c, r)
	snd.SoundId = "rbxassetid://1837779548" snd:Play() loadSkin(9758228155, c)
	local hl = Instance.new("Highlight", c) hl.Name = "HL" hl.FillColor = Color3.fromRGB(220, 0, 0) hl.FillTransparency = 0.7
	local pe = Instance.new("ParticleEmitter", r) pe.Name = "KS" pe.Color = ColorSequence.new(Color3.new(1, 0, 0), Color3.new(0, 0, 0)) pe.Size = NumberSequence.new(1.5, 0) pe.Rate = 18 pe.Lifetime = NumberRange.new(0.6, 1) pe.Speed = NumberRange.new(2, 4)
end)

-- === ТРЕКЕР ДОСТИЖЕНИЙ COOLHUB (БЕРСЕРК И МАСТЕР ХИТБОКСА) ===
local killStreak, recentHits, lastHpMap = 0, {}, {}
LP.CharacterAdded:Connect(function() killStreak = 0 end)

local function registerHit(targetPlr)
	local now = tick()
	recentHits[targetPlr.UserId] = now
	local count = 0
	for uid, t in pairs(recentHits) do
		if now - t <= 3 then count = count + 1 else recentHits[uid] = nil end
	end
	if count >= 5 then addHubStat("hitboxMulti5", 1, true) end
end

local legOff = { Vector3.new(-0.55, -0.65, -0.55), Vector3.new(0.55, -0.65, -0.55), Vector3.new(-0.55, -0.65, 0.55), Vector3.new(0.55, -0.65, 0.55) }
local ang, pelAng, evT, healCd = 0, 0, 0, 0

local hbConn
hbConn = Run.Heartbeat:Connect(function(dt)
	if not SG.Parent then hbConn:Disconnect() return end
	local c = LP.Character local r = c and c:FindFirstChild("HumanoidRootPart") local h = c and c:FindFirstChildOfClass("Humanoid")
	if not r or not h then return end

	if st.antiVoid and r.Position.Y < -45 then r.AssemblyLinearVelocity = Vector3.zero r.CFrame = CFrame.new(0, 25, 0) end
	if st.spd and h.WalkSpeed < 42 then h.WalkSpeed = 42 end
	if st.noclip then for _, v in ipairs(c:GetDescendants()) do if v:IsA("BasePart") then v.CanCollide = false end end end
	if st.fly and flyBV and flyBG then
		local cam = workspace.CurrentCamera flyBG.CFrame = cam.CFrame
		flyBV.Velocity = (h.MoveDirection.Magnitude > 0) and (cam.CFrame.LookVector * 55) or Vector3.zero
	end

	healCd = math.max(0, healCd - dt)
	if st.autoHeal and h.Health > 0 and h.Health < (h.MaxHealth * 0.45) and healCd == 0 then
		healCd = 1.2
		task.spawn(triggerHealPad)
	end

	-- Отслеживание урона и убийств рядом для достижений CoolHub
	for _, pl in ipairs(P:GetPlayers()) do
		if pl ~= LP and pl.Character then
			local th = pl.Character:FindFirstChildOfClass("Humanoid")
			local tr = pl.Character:FindFirstChild("HumanoidRootPart")
			if th and tr then
				local prev = lastHpMap[pl.UserId] or th.Health
				if th.Health < prev and (tr.Position - r.Position).Magnitude <= (st.reachSize + 14) then
					registerHit(pl)
					if prev > 0 and th.Health <= 0 then
						killStreak = killStreak + 1
						addHubStat("maxKillStreak", killStreak, true)
					end
				end
				lastHpMap[pl.UserId] = th.Health
			end
		end
	end

	for _, tl in ipairs(c:GetChildren()) do
		if tl:IsA("Tool") then
			if st.autoSwing then pcall(function() tl:Activate() end) end
			if st.reach then
				local hd = tl:FindFirstChild("Handle")
				if hd and hd:IsA("BasePart") then
					if not origSizes[hd] then origSizes[hd] = hd.Size end
					hd.Size = Vector3.new(st.reachSize, st.reachSize, st.reachSize) hd.Massless = true
					local sb = hd:FindFirstChild("CH_Box")
					if st.reachVis then
						if not sb then
							sb = Instance.new("SelectionBox", hd) sb.Name = "CH_Box" sb.Adornee = hd
							sb.Color3 = Color3.new(1, 1, 1) sb.LineThickness = 0.04 sb.SurfaceTransparency = 0.85 sb.SurfaceColor3 = Color3.new(1, 1, 1)
						end
					elseif sb then sb:Destroy() end
				end
			end
		end
	end

	if st.aimLock then
		local t = getT() local tr = t and t.Character and t.Character:FindFirstChild("HumanoidRootPart")
		if tr then r.CFrame = CFrame.new(r.Position, Vector3.new(tr.Position.X, r.Position.Y, tr.Position.Z)) end
	end

	if st.grabPlr then
		local tChar = grabbedPlr and grabbedPlr.Character local tHrp = tChar and tChar:FindFirstChild("HumanoidRootPart") local tHum = tChar and tChar:FindFirstChildOfClass("Humanoid")
		if not tChar or not tHrp or not tHum or tHum.Health <= 0 then releasePlr()
		else
			tHum.PlatformStand = true
for _, pt in ipairs(tChar:GetDescendants()) do if pt:IsA("BasePart") then pt.CanCollide = false end end
local hand = c:FindFirstChild("Right Arm") or c:FindFirstChild("RightHand") or r
tHrp.AssemblyLinearVelocity = Vector3.zero tHrp.CFrame = hand.CFrame * CFrame.new(0, -1.5, -1.2) * CFrame.Angles(math.rad(90), 0, 0)
end
end
evT = evT + dt
if evT >= 0.25 then
evT = 0
if st.parry then local ev = RS:FindFirstChild("ParryEvent") if ev then pcall(function() ev:FireServer() end) end end
if st.slip then local ev = RS:FindFirstChild("WaterSlipEvent") if ev then pcall(function() ev:FireServer() end) end end
if st.autoAbility then local ev = RS:FindFirstChild("UseAbility") if ev then pcall(function() ev:FireServer() end) end end
end
if st.sitHead then
local t = getT() local hd = t and t.Character and t.Character:FindFirstChild("Head")
if hd then h.Sit = true r.AssemblyLinearVelocity = Vector3.zero r.CFrame = hd.CFrame * CFrame.new(0, 1.6, 0) end
end
if st.orbit then
local t = getT() local tr = t and t.Character and t.Character:FindFirstChild("HumanoidRootPart")
if tr then ang = ang + dt * 7 r.CFrame = CFrame.new(tr.Position + Vector3.new(math.cos(ang) * 5, 0, math.sin(ang) * 5), tr.Position) end
end
if st.spin then r.CFrame = r.CFrame * CFrame.Angles(0, math.rad(42), 0) end
if floweyMode and #pellets > 0 then
pelAng = pelAng + dt * 3 for i, ch in ipairs(pellets) do if ch and ch.seat and ch.seat.Parent then local a = pelAng + (i * (math.pi * 2 / 6)) local bob = math.sin(pelAng * 2 + i) * 0.45
local pos = r.Position + Vector3.new(math.cos(a) * 4.6, bob, math.sin(a) * 4.6)
local baseCF = CFrame.new(pos, r.Position) * CFrame.Angles(math.sin(pelAng + i) * 0.2, pelAng * 1.5, math.cos(pelAng + i) * 0.2) ch.seat.CFrame = baseCF ch.back.CFrame = baseCF * CFrame.new(0, 0.85, 0.6) for idx, lg in ipairs(ch.legs) do lg.CFrame = baseCF * CFrame.new(legOff[idx]) end
end end
end
end)
CB.MouseButton1Click:Connect(function()
restoreTools()
if snd then snd:Destroy() end
if workspace:FindFirstChild("FloweyRing") then workspace.FloweyRing:Destroy() end
SG:Destroy()
end)
print("[CoolHub] Dark SFOTH v2 загружен!")
