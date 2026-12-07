local P, CG, RS, Run, Lighting, UIS = game:GetService("Players"), game:GetService("CoreGui"), game:GetService("ReplicatedStorage"), game:GetService("RunService"), game:GetService("Lighting"), game:GetService("UserInputService")
local LP = P.LocalPlayer

local function addHubStat(key, val, isMax)
	local name = isMax and "CoolHub_SetMax" or "CoolHub_AddStat"
	local env = (type(getgenv) == "function" and getgenv()) or nil
	local fn = (env and env[name]) or _G[name]
	if type(fn) == "function" then pcall(fn, key, val) end
end

local conns = {}
local function bind(sig, fn)
	local c = sig:Connect(fn)
	table.insert(conns, c)
	return c
end

local guiParent = (type(gethui) == "function" and gethui()) or CG
if not pcall(function() return guiParent.Name end) then guiParent = LP:WaitForChild("PlayerGui") end
if guiParent:FindFirstChild("CoolHub_AM") then guiParent.CoolHub_AM:Destroy() end

local SG = Instance.new("ScreenGui", guiParent)
SG.Name = "CoolHub_AM"
SG.ResetOnSpawn = false

local M = Instance.new("Frame", SG)
M.Size = UDim2.new(0, 485, 0, 305)
M.Position = UDim2.new(0.5, 0, 0.52, 0)
M.AnchorPoint = Vector2.new(0.5, 0.5)
M.BackgroundColor3 = Color3.fromRGB(11, 11, 11)
Instance.new("UICorner", M).CornerRadius = UDim.new(0, 12)

local scObj = Instance.new("UIScale", M)
local cam = workspace.CurrentCamera
if cam and cam.ViewportSize.Y < 420 then scObj.Scale = math.clamp(cam.ViewportSize.Y / 360, 0.75, 1) end

local S = Instance.new("UIStroke", M) S.Color = Color3.fromRGB(245, 245, 245) S.Thickness = 1.5
local H = Instance.new("Frame", M) H.Size = UDim2.new(1, 0, 0, 40) H.BackgroundColor3 = Color3.fromRGB(20, 20, 20) H.BorderSizePixel = 0
Instance.new("UICorner", H).CornerRadius = UDim.new(0, 12)

local drag, dIn, dStart, dragAbs
bind(H.InputBegan, function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
		drag = true dStart = i.Position dragAbs = M.AbsolutePosition
	end
end)
bind(H.InputChanged, function(i) if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then dIn = i end end)
bind(UIS.InputChanged, function(i)
	if not drag or i ~= dIn then return end
	local vp, sz = workspace.CurrentCamera.ViewportSize, M.AbsoluteSize
	local d = i.Position - dStart
	M.Position = UDim2.fromOffset(
		math.clamp(dragAbs.X + d.X, 0, math.max(0, vp.X - sz.X)),
		math.clamp(dragAbs.Y + d.Y, 0, math.max(0, vp.Y - sz.Y))
	)
end)
bind(UIS.InputEnded, function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then drag = false end
end)

local T = Instance.new("TextLabel", H) T.Size = UDim2.new(1, -90, 1, 0) T.Position = UDim2.new(0, 14, 0, 0) T.Text = "COOLHUB // AFTERMATH v4 (SAFE)"
T.TextColor3 = Color3.new(1, 1, 1) T.BackgroundTransparency = 1 T.TextXAlignment = Enum.TextXAlignment.Left T.Font = Enum.Font.GothamBlack T.TextSize = 14

local MB = Instance.new("TextButton", H) MB.Size = UDim2.new(0, 28, 0, 28) MB.Position = UDim2.new(1, -68, 0, 6) MB.Text = "—"
MB.Font = Enum.Font.GothamBold MB.TextSize = 13 MB.BackgroundColor3 = Color3.fromRGB(245, 245, 245) MB.TextColor3 = Color3.fromRGB(10, 10, 10)
Instance.new("UICorner", MB).CornerRadius = UDim.new(0, 7)

local CB = Instance.new("TextButton", H) CB.Size = UDim2.new(0, 28, 0, 28) CB.Position = UDim2.new(1, -34, 0, 6) CB.Text = "X"
CB.Font = Enum.Font.GothamBold CB.TextSize = 13 CB.BackgroundColor3 = Color3.fromRGB(245, 245, 245) CB.TextColor3 = Color3.fromRGB(10, 10, 10)
Instance.new("UICorner", CB).CornerRadius = UDim.new(0, 7)

local Body = Instance.new("Frame", M) Body.Size = UDim2.new(1, 0, 1, -40) Body.Position = UDim2.new(0, 0, 0, 40) Body.BackgroundTransparency = 1
local min = false
bind(MB.MouseButton1Click, function() min = not min Body.Visible = not min M.Size = min and UDim2.new(0, 485, 0, 40) or UDim2.new(0, 485, 0, 305) MB.Text = min and "+" or "—" end)

local Side = Instance.new("Frame", Body) Side.Size = UDim2.new(0, 128, 1, -14) Side.Position = UDim2.new(0, 8, 0, 7) Side.BackgroundColor3 = Color3.fromRGB(16, 16, 16)
Instance.new("UICorner", Side).CornerRadius = UDim.new(0, 10)
Instance.new("UIListLayout", Side).Padding = UDim.new(0, 5)
local sPad = Instance.new("UIPadding", Side) sPad.PaddingTop = UDim.new(0, 7) sPad.PaddingLeft = UDim.new(0, 6) sPad.PaddingRight = UDim.new(0, 6)

local Cont = Instance.new("Frame", Body) Cont.Size = UDim2.new(1, -150, 1, -14) Cont.Position = UDim2.new(0, 142, 0, 7) Cont.BackgroundTransparency = 1
local tabs, pgs = {}, {}
local function switch(idx)
	for j = 1, 3 do
		pgs[j].Visible = (j == idx)
		tabs[j].BackgroundColor3 = (j == idx) and Color3.fromRGB(245, 245, 245) or Color3.fromRGB(24, 24, 24)
		tabs[j].TextColor3 = (j == idx) and Color3.fromRGB(10, 10, 10) or Color3.fromRGB(215, 215, 215)
	end
end

for i, n in ipairs({ "Автопилот Базы", "Защита и Свет", "Монитор 0-6 AM" }) do
	local tb = Instance.new("TextButton", Side) tb.Size = UDim2.new(1, 0, 0, 32) tb.Text = n tb.Font = Enum.Font.GothamBold tb.TextSize = 11
	tb.TextTruncate = Enum.TextTruncate.AtEnd
	Instance.new("UICorner", tb).CornerRadius = UDim.new(0, 7) tabs[i] = tb
	local sc = Instance.new("ScrollingFrame", Cont) sc.Size = UDim2.new(1, 0, 1, 0) sc.BackgroundTransparency = 1 sc.BorderSizePixel = 0
	sc.ScrollBarThickness = 3 sc.ScrollBarImageColor3 = Color3.fromRGB(245, 245, 245) sc.AutomaticCanvasSize = Enum.AutomaticSize.Y sc.CanvasSize = UDim2.new(0, 0, 0, 0)
	Instance.new("UIListLayout", sc).Padding = UDim.new(0, 5) Instance.new("UIPadding", sc).PaddingRight = UDim.new(0, 6)
	pgs[i] = sc bind(tb.MouseButton1Click, function() switch(i) end)
end
switch(1)

local function btn(p, t, w)
	local b = Instance.new("TextButton", p) b.Size = UDim2.new(1, 0, 0, 30) b.Text = t b.Font = Enum.Font.GothamSemibold b.TextSize = 11
	b.TextTruncate = Enum.TextTruncate.AtEnd
	b.BackgroundColor3 = w and Color3.fromRGB(245, 245, 245) or Color3.fromRGB(24, 24, 24) b.TextColor3 = w and Color3.fromRGB(10, 10, 10) or Color3.fromRGB(240, 240, 240)
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)
	local st = Instance.new("UIStroke", b) st.Color = w and Color3.new(1, 1, 1) or Color3.fromRGB(65, 65, 65) st.Thickness = 1
	Instance.new("UIPadding", b).PaddingLeft = UDim.new(0, 10)
	return b
end
local function tog(b, s, t) b.Text = t .. (s and ": ON" or ": OFF") b.BackgroundColor3 = s and Color3.fromRGB(245, 245, 245) or Color3.fromRGB(24, 24, 24) b.TextColor3 = s and Color3.fromRGB(10, 10, 10) or Color3.fromRGB(240, 240, 240) end

local st = { fullAuto = false, megaHitbox = false, autoGen = false, autoGrid = false, autoPlanks = false, autoPipes = false, autoValve = false, antiFlicker = false, noInfect = false, noKick = false, infLight = false, fullbright = false, softSprint = false, espAll = false }

local bFullAuto = btn(pgs[1], "🚀 ПОЛНЫЙ АВТОПИЛОТ БАЗЫ (ВСЁ): OFF", true)
local bAutoGen = btn(pgs[1], "Авто-Генератор (Event + Ключ): OFF", false)
local bAutoGrid = btn(pgs[1], "Авто-Электросеть (Powergrid): OFF", false)
local bAutoPlanks = btn(pgs[1], "Авто-доски на двери (Молоток): OFF", false)
local bAutoPipes = btn(pgs[1], "Авто-ремонт труб (Протечки): OFF", false)
local bAutoValve = btn(pgs[1], "Авто-вентиль откачки воды: OFF", false)
local bAntiFlicker = btn(pgs[1], "Авто-закрытие двери в 3-5 AM: OFF", false)
local bMaxClick = btn(pgs[1], "Дальность всех Click/Prompt (2048 ст.): OFF", false)
local bGrabTools = btn(pgs[1], "Собрать все инструменты с карты (Tools)", false)

local function boostInteractables(root, enable)
	if not root then return end
	for _, obj in ipairs(root:GetDescendants()) do
		if obj:IsA("ClickDetector") then
			obj.MaxActivationDistance = enable and 2048 or 12
		elseif obj:IsA("ProximityPrompt") then
			obj.MaxActivationDistance = enable and 2048 or 10
			if enable then obj.HoldDuration = 0 end
		end
	end
end

bind(bFullAuto.MouseButton1Click, function()
	st.fullAuto = not st.fullAuto
	tog(bFullAuto, st.fullAuto, "🚀 ПОЛНЫЙ АВТОПИЛОТ БАЗЫ (ВСЁ)")
	st.autoGen = st.fullAuto tog(bAutoGen, st.autoGen, "Авто-Генератор (Event + Ключ)")
	st.autoGrid = st.fullAuto tog(bAutoGrid, st.autoGrid, "Авто-Электросеть (Powergrid)")
	st.autoPlanks = st.fullAuto tog(bAutoPlanks, st.autoPlanks, "Авто-доски на двери (Молоток)")
	st.autoPipes = st.fullAuto tog(bAutoPipes, st.autoPipes, "Авто-ремонт труб (Протечки)")
	st.autoValve = st.fullAuto tog(bAutoValve, st.autoValve, "Авто-вентиль откачки воды")
	st.antiFlicker = st.fullAuto tog(bAntiFlicker, st.antiFlicker, "Авто-закрытие двери в 3-5 AM")
	st.megaHitbox = st.fullAuto tog(bMaxClick, st.megaHitbox, "Дальность всех Click/Prompt (2048 ст.)")
	boostInteractables(workspace:FindFirstChild("Game"), st.megaHitbox)
end)

bind(bAutoGen.MouseButton1Click, function() st.autoGen = not st.autoGen tog(bAutoGen, st.autoGen, "Авто-Генератор (Event + Ключ)") end)
bind(bAutoGrid.MouseButton1Click, function() st.autoGrid = not st.autoGrid tog(bAutoGrid, st.autoGrid, "Авто-Электросеть (Powergrid)") end)
bind(bAutoPlanks.MouseButton1Click, function() st.autoPlanks = not st.autoPlanks tog(bAutoPlanks, st.autoPlanks, "Авто-доски на двери (Молоток)") end)
bind(bAutoPipes.MouseButton1Click, function() st.autoPipes = not st.autoPipes tog(bAutoPipes, st.autoPipes, "Авто-ремонт труб (Протечки)") end)
bind(bAutoValve.MouseButton1Click, function() st.autoValve = not st.autoValve tog(bAutoValve, st.autoValve, "Авто-вентиль откачки воды") end)
bind(bAntiFlicker.MouseButton1Click, function() st.antiFlicker = not st.antiFlicker tog(bAntiFlicker, st.antiFlicker, "Авто-закрытие двери в 3-5 AM") end)

bind(bMaxClick.MouseButton1Click, function()
	st.megaHitbox = not st.megaHitbox
	tog(bMaxClick, st.megaHitbox, "Дальность всех Click/Prompt (2048 ст.)")
	boostInteractables(workspace:FindFirstChild("Game"), st.megaHitbox)
end)

bind(bGrabTools.MouseButton1Click, function()
	local g = workspace:FindFirstChild("Game")
	local cnt = 0
	if g then
		for _, obj in ipairs(g:GetChildren()) do
			if obj.Name == "Tools" or obj.Name == "Hammer" or obj.Name == "Wrench" or obj.Name == "Flashlight" then
				boostInteractables(obj, true)
				for _, v in ipairs(obj:GetDescendants()) do
					if v:IsA("ClickDetector") then pcall(function() fireclickdetector(v) end) cnt = cnt + 1
					elseif v:IsA("ProximityPrompt") and fireproximityprompt then pcall(function() fireproximityprompt(v) end) cnt = cnt + 1 end
				end
			end
		end
	end
	bGrabTools.Text = (cnt > 0) and "Инструменты собраны!" or "Инструменты уже взяты"
	task.wait(1.3)
	if bGrabTools.Parent then bGrabTools.Text = "Собрать все инструменты с карты (Tools)" end
end)

local bNoInf = btn(pgs[2], "Анти-Инфекция (Убрать триггеры + Свет): OFF", true)
local bNoKick = btn(pgs[2], "Отключить KickBarriers (Анти-Кик): OFF", false)
local bLight = btn(pgs[2], "Бесконечный фонарик (Без разряда): OFF", false)
local bBright = btn(pgs[2], "Яркий свет (Блэкаут 5 AM): OFF", false)
local bSprint = btn(pgs[2], "Мягкий спринт (Event + Выносливость): OFF", false)
local bEsp = btn(pgs[2], "Подсветить все точки (ESP): OFF", false)

local oldNamecall, hookedNc = nil, false
pcall(function()
	if hookmetamethod and getnamecallmethod then
		oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
			if self == LP and getnamecallmethod() == "Kick" then return nil end
			return oldNamecall(self, ...)
		end)
		hookedNc = true
	end
end)

local infNames = {}
local infFolder = RS:FindFirstChild("InfectedParts")
if infFolder then
	for _, ch in ipairs(infFolder:GetDescendants()) do infNames[ch.Name] = true end
end

local infCache, infCacheT = {}, 0
local function refreshInfCache()
	table.clear(infCache)
	local g = workspace:FindFirstChild("Game")
	if not g then return end
	for _, obj in ipairs(g:GetDescendants()) do
		if obj:IsA("BasePart") and not P:GetPlayerFromCharacter(obj.Parent) then
			local n = obj.Name
			local pn = obj.Parent and obj.Parent.Name or ""
			if infNames[n] or infNames[pn] or n == "Puddle" or pn == "Puddle" or string.find(n, "Infect") or string.find(pn, "Infect") or string.find(pn, "ToxicFlower") then
				table.insert(infCache, obj)
			end
		end
	end
end

local function applyInfection(disable)
	if #infCache == 0 then refreshInfCache() end
	for _, p in ipairs(infCache) do if p.Parent then p.CanTouch = not disable end end
end

bind(bNoInf.MouseButton1Click, function()
	st.noInfect = not st.noInfect
	tog(bNoInf, st.noInfect, "Анти-Инфекция (Убрать триггеры + Свет)")
	applyInfection(st.noInfect)
end)

bind(bNoKick.MouseButton1Click, function()
	st.noKick = not st.noKick
	tog(bNoKick, st.noKick, "Отключить KickBarriers (Анти-Кик)")
	local kb = workspace:FindFirstChild("KickBarriers")
	if kb then
		for _, p in ipairs(kb:GetDescendants()) do
			if p:IsA("BasePart") then p.CanTouch = not st.noKick p.CanCollide = not st.noKick end
		end
	end
end)

bind(bLight.MouseButton1Click, function() st.infLight = not st.infLight tog(bLight, st.infLight, "Бесконечный фонарик (Без разряда)") end)

local lightSnap
bind(bBright.MouseButton1Click, function()
	st.fullbright = not st.fullbright tog(bBright, st.fullbright, "Яркий свет (Блэкаут 5 AM)")
	if st.fullbright then
		if not lightSnap then
			lightSnap = { a = Lighting.Ambient, o = Lighting.OutdoorAmbient, b = Lighting.Brightness, f = Lighting.FogEnd }
		end
		Lighting.Ambient = Color3.new(1, 1, 1) Lighting.OutdoorAmbient = Color3.new(1, 1, 1) Lighting.Brightness = 2 Lighting.FogEnd = 100000
	elseif lightSnap then
		Lighting.Ambient, Lighting.OutdoorAmbient, Lighting.Brightness, Lighting.FogEnd = lightSnap.a, lightSnap.o, lightSnap.b, lightSnap.f
	end
end)

bind(bSprint.MouseButton1Click, function()
	st.softSprint = not st.softSprint
	tog(bSprint, st.softSprint, "Мягкий спринт (Event + Выносливость)")
	local evs = RS:FindFirstChild("Events")
	local spEv = evs and evs:FindFirstChild("SprintToggle")
	if spEv then pcall(function() spEv:FireServer(st.softSprint) end) end
end)

local function addMarker(obj, labelText, col)
	if not obj then return end
	local part = obj:IsA("BasePart") and obj or (obj:IsA("Model") and (obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart", true))) or obj:FindFirstChildWhichIsA("BasePart", true)
	if not part or part:FindFirstChild("AM_SafeMark") then return end
	local box = Instance.new("SelectionBox", part) box.Name = "AM_SafeMark" box.Adornee = part box.Color3 = col box.LineThickness = 0.05
	local bg = Instance.new("BillboardGui", part) bg.Name = "AM_SafeMark" bg.Adornee = part bg.Size = UDim2.new(0, 120, 0, 26) bg.AlwaysOnTop = true
	local tx = Instance.new("TextLabel", bg) tx.Size = UDim2.new(1, 0, 1, 0) tx.BackgroundTransparency = 1 tx.Text = labelText tx.TextColor3 = col tx.TextStrokeTransparency = 0.2 tx.Font = Enum.Font.GothamBlack tx.TextSize = 11
end

bind(bEsp.MouseButton1Click, function()
	st.espAll = not st.espAll tog(bEsp, st.espAll, "Подсветить все точки (ESP)")
	local g = workspace:FindFirstChild("Game") if not g then return end
	for _, v in ipairs(g:GetDescendants()) do if v.Name == "AM_SafeMark" then v:Destroy() end end
	if st.espAll then
		addMarker(g:FindFirstChild("Generator"), "⚡ ГЕНЕРАТОР", Color3.fromRGB(255, 225, 50))
		addMarker(g:FindFirstChild("Powergrid"), "🔌 ЭЛЕКТРОСЕТЬ", Color3.fromRGB(255, 190, 60))
		addMarker(g:FindFirstChild("NoMovingBack"), "🚪 ДВЕРЬ (ДОСКИ)", Color3.fromRGB(255, 140, 40))
		addMarker(g:FindFirstChild("Valve"), "💧 ВЕНТИЛЬ (ВОДА)", Color3.fromRGB(80, 200, 255))
		addMarker(g:FindFirstChild("Door") and g.Door:FindFirstChild("Door"), "🛡️ ГЕРМОДВЕРЬ (3-5 AM)", Color3.fromRGB(120, 255, 140))
		addMarker(g:FindFirstChild("Closet"), "🧥 ШКАФ (УКРЫТИЕ)", Color3.fromRGB(140, 220, 255))
		addMarker(g:FindFirstChild("Closet_Broken"), "🧥 ШКАФ СЛОМАН", Color3.fromRGB(255, 110, 110))
		local pipes = g:FindFirstChild("Pipes")
		if pipes then
			for _, pipe in ipairs(pipes:GetChildren()) do
				local br = pipe:FindFirstChild("IsBroken")
				if br and br.Value == true then addMarker(pipe, "🔧 ТРУБА (ПРОТЕЧКА)", Color3.fromRGB(255, 90, 90)) end
			end
		end
		for _, obj in ipairs(g:GetChildren()) do
			if obj.Name == "Tools" then addMarker(obj, "🔨 ИНСТРУМЕНТЫ", Color3.fromRGB(200, 200, 255)) end
		end
	end
end)

local lblClock = btn(pgs[3], "Часы убежища: Расчёт до 6 AM...", true)
local lblWater = btn(pgs[3], "Уровень воды: Проверка...", false)
local lblEvent = btn(pgs[3], "Ивенты (3-5 AM / 5 AM): Спокойно", false)
local lblGen = btn(pgs[3], "Генератор: Проверка...", false)
local lblDoor = btn(pgs[3], "Доски от монстра: Проверка...", false)
local lblShelterDoor = btn(pgs[3], "Гермодверь генератора: Проверка...", false)

local function autoEquip(toolName)
	local c = LP.Character local h = c and c:FindFirstChildOfClass("Humanoid") local bp = LP:FindFirstChild("Backpack")
	if not c or not h then return nil end
	local inHand = c:FindFirstChild(toolName)
	if inHand and inHand:IsA("Tool") then return inHand end
	local tl = bp and bp:FindFirstChild(toolName)
	if tl and tl:IsA("Tool") then h:EquipTool(tl) return tl end
	return nil
end

local function safeInteract(targetObj, toolName, remoteEv, rPos, maxDist)
	if not targetObj then return end
	local pt = targetObj:IsA("BasePart") and targetObj
		or targetObj:FindFirstChild("GenFixPart")
		or targetObj:FindFirstChild("FixDoorPart")
		or targetObj:FindFirstChild("Powergrid_Base")
		or targetObj:FindFirstChild("Valve")
		or targetObj:FindFirstChildWhichIsA("BasePart", true)

	local dist = (pt and rPos) and (pt.Position - rPos).Magnitude or 999
	if maxDist and dist > maxDist then return end

	if toolName and dist <= 16 then autoEquip(toolName) end
	if remoteEv then pcall(function() remoteEv:FireServer() end) end
	for _, obj in ipairs(targetObj:GetDescendants()) do
		if obj:IsA("ClickDetector") then
			obj.MaxActivationDistance = 2048
			pcall(function() fireclickdetector(obj) end)
		elseif obj:IsA("ProximityPrompt") then
			obj.MaxActivationDistance = 2048
			obj.HoldDuration = 0
			if fireproximityprompt then pcall(function() fireproximityprompt(obj) end) end
		end
	end
end

local function hasActivePrompt(obj)
	if not obj then return false end
	for _, v in ipairs(obj:GetDescendants()) do
		if v:IsA("ProximityPrompt") and v.Enabled then return true end
		if v:IsA("ClickDetector") and v.MaxActivationDistance > 0 then return true end
	end
	return false
end

local function isBrokenNode(obj, onName, brokenName)
	if not obj then return false end
	local b = brokenName and obj:FindFirstChild(brokenName, true)
	if b and b:IsA("BoolValue") then return b.Value == true end
	local on = onName and obj:FindFirstChild(onName, true)
	if on and on:IsA("BoolValue") then return on.Value == false end
	return hasActivePrompt(obj)
end

local tickT, infScanT, wasGenBroken = 0, 0, false
local hbConn
hbConn = bind(Run.Heartbeat, function(dt)
	if not SG.Parent then hbConn:Disconnect() return end
	local ok, err = pcall(function()
		local c = LP.Character local r = c and c:FindFirstChild("HumanoidRootPart")
		if not r then return end

		if st.softSprint then
			local spr = LP:FindFirstChild("Sprint")
			if spr and spr.Value < 85 then spr.Value = 85 end
		end

		if st.infLight then
			local fl = (c and c:FindFirstChild("Flashlight")) or (LP:FindFirstChild("Backpack") and LP.Backpack:FindFirstChild("Flashlight"))
			local cfgF = fl and fl:FindFirstChild("Settings")
			if cfgF then
				if cfgF:FindFirstChild("DrainSpeed") then cfgF.DrainSpeed.Value = 0 end
				if cfgF:FindFirstChild("RechargeCooldown") then cfgF.RechargeCooldown.Value = 0 end
				if cfgF:FindFirstChild("ChargeSpeed") then cfgF.ChargeSpeed.Value = 50 end
			end
		end

		infScanT = infScanT + dt
		if st.noInfect and infScanT >= 1.5 then
			infScanT = 0
			if os.clock() - infCacheT > 4 then infCacheT = os.clock(); refreshInfCache() end
			applyInfection(true)
		end

		tickT = tickT + dt
		if tickT < 0.4 then return end
		tickT = 0

		local inf = LP:FindFirstChild("Infected")
		if inf then T.Text = string.format("AFTERMATH v4 (SAFE) // ИНФЕКЦИЯ: %d%%", math.floor(inf.Value)) end

		local cfg = RS:FindFirstChild("GameConfig")
		local evFolder = RS:FindFirstChild("Events")
		local g = workspace:FindFirstChild("Game")
		local wl, flicker = 0, false

		if cfg then
			local gt = cfg:FindFirstChild("GameTime") and cfg.GameTime.Value or 0
			wl = cfg:FindFirstChild("WaterLevel") and cfg.WaterLevel.Value or 0
			lblClock.Text = string.format("Время смены: %d сек (Цель: 6 AM)", math.floor(gt))
			lblWater.Text = string.format("Уровень воды: %d%%", math.floor(wl))
			lblWater.TextColor3 = (wl > 45) and Color3.fromRGB(255, 110, 110) or Color3.fromRGB(130, 210, 255)

			local evs = {}
			if cfg:FindFirstChild("FlickerEvent") and cfg.FlickerEvent.Value then flicker = true table.insert(evs, "МИГАНИЕ (3-5 AM)") end
			if cfg:FindFirstChild("BlackoutActive") and cfg.BlackoutActive.Value then table.insert(evs, "БЛЭКАУТ (5 AM)") end
			if cfg:FindFirstChild("FogEvent") and cfg.FogEvent.Value then table.insert(evs, "ТУМАН") end
			if cfg:FindFirstChild("IsBloodmoon") and cfg.IsBloodmoon.Value then table.insert(evs, "КРОВАВАЯ ЛУНА") end
			if cfg:FindFirstChild("IsPurgatory") and cfg.IsPurgatory.Value then table.insert(evs, "ЧИСТИЛИЩЕ") end
			if cfg:FindFirstChild("IsGrowth") and cfg.IsGrowth.Value then table.insert(evs, "РОСТ") end
			lblEvent.Text = (#evs > 0) and ("⚠️ " .. table.concat(evs, ", ")) or "Ивенты: Спокойно"
			lblEvent.TextColor3 = (#evs > 0) and Color3.fromRGB(255, 90, 90) or Color3.fromRGB(160, 255, 160)
		end

		if not g then return end

		if st.megaHitbox then boostInteractables(g, true) end
		if st.noInfect then
			for _, obj in ipairs(g:GetChildren()) do
				if string.find(obj.Name, "Lamp") and obj:FindFirstChild("IsOn") then obj.IsOn.Value = true end
			end
		end

		local gen = g:FindFirstChild("Generator")
		local genBroken = isBrokenNode(gen, "IsOn", "IsBroken")
		if gen then
			if genBroken then
				wasGenBroken = true
			elseif wasGenBroken and not genBroken then
				wasGenBroken = false
				addHubStat("genRepairs", 1)
			end
			lblGen.Text = genBroken and "⚠️ ГЕНЕРАТОР СЛОМАН!" or "Генератор: РАБОТАЕТ"
			lblGen.TextColor3 = genBroken and Color3.fromRGB(255, 80, 80) or Color3.fromRGB(120, 255, 120)
			if st.autoGen and genBroken then
				local repGenEv = evFolder and evFolder:FindFirstChild("RepairGenerator")
				safeInteract(gen, "Wrench", repGenEv, r.Position, nil)
			end
		end

		if st.autoGrid then
			local pg = g:FindFirstChild("Powergrid")
			local pgBase = pg and (pg:FindFirstChild("Powergrid_Base", true) or pg)
			local pgBroken = isBrokenNode(pgBase, "IsOn", "IsBroken")
			if pgBase and pgBroken then
				local repGridEv = evFolder and evFolder:FindFirstChild("RepairPowergrid")
				safeInteract(pgBase, "Wrench", repGridEv, r.Position, nil)
			end
		end

		local nmb = g:FindFirstChild("NoMovingBack")
		if nmb then
			local doorModel = nmb:FindFirstChild("Door")
			local doorBroken = doorModel and doorModel:FindFirstChild("IsBroken")
			if doorBroken and doorBroken:IsA("BoolValue") then
				lblDoor.Text = doorBroken.Value and "Дверь: СЛОМАНА" or "Дверь: ЦЕЛА"
				lblDoor.TextColor3 = doorBroken.Value and Color3.fromRGB(255, 120, 60) or Color3.fromRGB(120, 255, 120)
				if st.autoPlanks and doorBroken.Value then
					safeInteract(nmb, "Hammer", nil, r.Position, nil)
				end
			else
				local planksOn = 0
				for _, ch in ipairs(nmb:GetChildren()) do
					if ch.Name == "Plank" and ch:FindFirstChild("IsOn") and ch.IsOn.Value == true then planksOn = planksOn + 1 end
				end
				lblDoor.Text = "Доски на двери: " .. tostring(planksOn) .. " / 2"
				lblDoor.TextColor3 = (planksOn == 2) and Color3.fromRGB(120, 255, 120) or Color3.fromRGB(255, 180, 60)
				if st.autoPlanks and planksOn < 2 then safeInteract(nmb, "Hammer", nil, r.Position, nil) end
			end
		end

		if st.autoPipes then
			local pipes = g:FindFirstChild("Pipes")
			if pipes then
				for _, pipe in ipairs(pipes:GetChildren()) do
					local br = pipe:FindFirstChild("IsBroken")
					if br and br.Value == true then
						local rep = evFolder and evFolder:FindFirstChild("RepairPipe")
						if rep then pcall(function() rep:FireServer(pipe) end) end
						safeInteract(pipe, nil, nil, r.Position, nil)
						break
					end
				end
			end
		end

		local valveModel = g:FindFirstChild("Valve")
		if st.autoValve and wl > 25 and valveModel then
			safeInteract(valveModel, nil, nil, r.Position, nil)
		end

		local shDoor = g:FindFirstChild("Door") and g.Door:FindFirstChild("Door")
		local shStatus = shDoor and shDoor:FindFirstChild("Status")
		local shOpen = shStatus and shStatus:FindFirstChild("IsOpen")
		if shOpen then
			lblShelterDoor.Text = shOpen.Value and "Гермодверь: ОТКРЫТА" or "Гермодверь: ЗАКРЫТА"
			lblShelterDoor.TextColor3 = shOpen.Value and Color3.fromRGB(255, 200, 90) or Color3.fromRGB(120, 255, 120)
			if st.antiFlicker and flicker and shOpen.Value then
				safeInteract(shDoor, nil, nil, r.Position, nil)
			end
		end
	end)
	if not ok then warn("[CoolHub AM] " .. tostring(err)) end
end)

bind(CB.MouseButton1Click, function()
	for _, cn in ipairs(conns) do if cn.Connected then pcall(function() cn:Disconnect() end) end end
	if hookedNc and hookmetamethod and oldNamecall then pcall(function() hookmetamethod(game, "__namecall", oldNamecall) end) end
	if lightSnap then
		Lighting.Ambient, Lighting.OutdoorAmbient, Lighting.Brightness, Lighting.FogEnd = lightSnap.a, lightSnap.o, lightSnap.b, lightSnap.f
	end
	local g = workspace:FindFirstChild("Game")
	if g then for _, v in ipairs(g:GetDescendants()) do if v.Name == "AM_SafeMark" then v:Destroy() end end end
	SG:Destroy()
end)
print("[CoolHub] AFTERMATH v4 (SAFE) загружен!")
