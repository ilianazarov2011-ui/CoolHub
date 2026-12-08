--[[ RESIDENCE MASSACRE — ESP, авто-режимы, стамина ]]
local P, CG, RS, Run, Lighting, UIS, VIM = game:GetService("Players"), game:GetService("CoreGui"), game:GetService("ReplicatedStorage"), game:GetService("RunService"), game:GetService("Lighting"), game:GetService("UserInputService"), game:GetService("VirtualInputManager")

local LP = P.LocalPlayer
local PID = game.PlaceId
local guiParent = (type(gethui) == "function" and gethui()) or CG
if not pcall(function() return guiParent.Name end) then guiParent = LP:WaitForChild("PlayerGui") end
if guiParent:FindFirstChild("CoolHub_Residence") then guiParent.CoolHub_Residence:Destroy() end

local function addHubStat(key, val, isMax)
	local name = isMax and "CoolHub_SetMax" or "CoolHub_AddStat"
	local env = (type(getgenv) == "function" and getgenv()) or nil
	local fn = (env and env[name]) or _G[name]
	if type(fn) == "function" then pcall(fn, key, val) end
end

local placeNames = {
	[14437001043] = "COOLHUB // RM (LOBBY)",
	[14896802601] = "COOLHUB // RM (NIGHT 1)",
	[16667550979] = "COOLHUB // RM (NIGHT 2)",
	[140260816701736] = "COOLHUB // RM (NIGHT 3)",
	[14908286297] = "COOLHUB // RM (PAYBACK)",
	[124095328182831] = "COOLHUB // RM (MANSION)",
	[100255403764514] = "COOLHUB // RM (BUNKER)"
}

local conns, espItems = {}, {}
local function bind(sig, fn)
	local c = sig:Connect(fn)
	table.insert(conns, c)
	return c
end

local function clearEsp(tag)
	for i = #espItems, 1, -1 do
		local it = espItems[i]
		if not tag or it.tag == tag then
			if it.hl then pcall(function() it.hl:Destroy() end) end
			if it.bb then pcall(function() it.bb:Destroy() end) end
			table.remove(espItems, i)
		end
	end
end

local heldKey, heldAt = nil, 0
local function releaseHeldKey()
	if heldKey then
		pcall(function() VIM:SendKeyEvent(false, heldKey, false, game) end)
		heldKey, heldAt = nil, 0
	end
end

local SG = Instance.new("ScreenGui", guiParent)
SG.Name = "CoolHub_Residence"
SG.ResetOnSpawn = false
SG.DisplayOrder = 100

bind(SG.Destroying, function()
	releaseHeldKey()
	clearEsp()
	for _, c in ipairs(conns) do if c.Connected then pcall(function() c:Disconnect() end) end end
	table.clear(conns)
end)

local TOP_INSET, BOTTOM_GAP, WW, HH = 34, 96, 470, 340

local M = Instance.new("Frame", SG)
M.Size = UDim2.fromOffset(WW, HH)
M.Position = UDim2.new(0.5, 0, 0.5, 0)
M.BackgroundColor3 = Color3.fromRGB(11, 11, 11)
Instance.new("UICorner", M).CornerRadius = UDim.new(0, 12)
local scObj = Instance.new("UIScale", M)

local function vpSize()
	local cam = workspace.CurrentCamera
	return cam and cam.ViewportSize or Vector2.new(1280, 720)
end
local function clampPos(x, y)
	local vp, sz = vpSize(), M.AbsoluteSize
	return math.clamp(x, 8, math.max(8, vp.X - sz.X - 8)), math.clamp(y, TOP_INSET, math.max(TOP_INSET, vp.Y - sz.Y - 8))
end
local function reclamp()
	local p = M.AbsolutePosition
	local x, y = clampPos(p.X, p.Y)
	M.Position = UDim2.fromOffset(x, y)
end
local function computeScale()
	local vp = vpSize()
	scObj.Scale = math.clamp(math.min((vp.X - 16) / WW, (vp.Y - TOP_INSET - BOTTOM_GAP) / HH), 0.55, 1)
	task.defer(function() if M.Parent then reclamp() end end)
end
computeScale()
if workspace.CurrentCamera then bind(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"), computeScale) end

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
	local d = i.Position - dStart
	local x, y = clampPos(dragAbs.X + d.X, dragAbs.Y + d.Y)
	M.Position = UDim2.fromOffset(x, y)
end)
bind(UIS.InputEnded, function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then drag = false end
end)

task.spawn(function()
	task.wait(0.15)
	if not M.Parent then return end
	local vp, sz = vpSize(), M.AbsoluteSize
	M.Position = UDim2.fromOffset(math.max(8, (vp.X - sz.X) / 2), math.max(TOP_INSET, (vp.Y - sz.Y) / 2))
end)

local T = Instance.new("TextLabel", H)
T.Size = UDim2.new(1, -90, 1, 0) T.Position = UDim2.new(0, 14, 0, 0)
T.Text = placeNames[PID] or "COOLHUB // RESIDENCE MASSACRE" T.TextColor3 = Color3.new(1, 1, 1) T.BackgroundTransparency = 1
T.TextXAlignment = Enum.TextXAlignment.Left T.Font = Enum.Font.GothamBlack T.TextSize = 14 T.TextTruncate = Enum.TextTruncate.AtEnd
Instance.new("UIPadding", T).PaddingLeft = UDim.new(0, 4)

local MB = Instance.new("TextButton", H) MB.Size = UDim2.new(0, 28, 0, 28) MB.Position = UDim2.new(1, -68, 0, 6) MB.Text = "—"
MB.Font = Enum.Font.GothamBold MB.TextSize = 13 MB.BackgroundColor3 = Color3.fromRGB(245, 245, 245) MB.TextColor3 = Color3.fromRGB(10, 10, 10)
Instance.new("UICorner", MB).CornerRadius = UDim.new(0, 7)

local CB = Instance.new("TextButton", H) CB.Size = UDim2.new(0, 28, 0, 28) CB.Position = UDim2.new(1, -34, 0, 6) CB.Text = "X"
CB.Font = Enum.Font.GothamBold CB.TextSize = 13 CB.BackgroundColor3 = Color3.fromRGB(245, 245, 245) CB.TextColor3 = Color3.fromRGB(10, 10, 10)
Instance.new("UICorner", CB).CornerRadius = UDim.new(0, 7)

local Body = Instance.new("Frame", M) Body.Size = UDim2.new(1, 0, 1, -40) Body.Position = UDim2.new(0, 0, 0, 40) Body.BackgroundTransparency = 1
local min = false
bind(MB.MouseButton1Click, function()
	min = not min
	Body.Visible = not min
	M.Size = UDim2.fromOffset(WW, min and 40 or HH)
	MB.Text = min and "+" or "—"
end)

local Side = Instance.new("Frame", Body) Side.Size = UDim2.new(0, 128, 1, -30) Side.Position = UDim2.new(0, 8, 0, 7) Side.BackgroundColor3 = Color3.fromRGB(16, 16, 16)
Instance.new("UICorner", Side).CornerRadius = UDim.new(0, 10)
Instance.new("UIListLayout", Side).Padding = UDim.new(0, 5)
local sPad = Instance.new("UIPadding", Side) sPad.PaddingTop = UDim.new(0, 7) sPad.PaddingLeft = UDim.new(0, 6) sPad.PaddingRight = UDim.new(0, 6)

local Cont = Instance.new("Frame", Body) Cont.Size = UDim2.new(1, -150, 1, -30) Cont.Position = UDim2.new(0, 142, 0, 7) Cont.BackgroundTransparency = 1
local tabs, pgs = {}, {}
local function switch(idx)
	for j = #tabs, 1, -1 do
		pgs[j].Visible = (j == idx)
		tabs[j].BackgroundColor3 = (j == idx) and Color3.fromRGB(245, 245, 245) or Color3.fromRGB(24, 24, 24)
		tabs[j].TextColor3 = (j == idx) and Color3.fromRGB(10, 10, 10) or Color3.fromRGB(215, 215, 215)
	end
end

local function newTab(n)
	local tb = Instance.new("TextButton", Side) tb.Size = UDim2.new(1, 0, 0, 32) tb.Text = n tb.Font = Enum.Font.GothamBold tb.TextSize = 11
	Instance.new("UICorner", tb).CornerRadius = UDim.new(0, 7)
	local i = #tabs + 1
	tabs[i] = tb
	local sc = Instance.new("ScrollingFrame", Cont) sc.Size = UDim2.new(1, 0, 1, 0) sc.BackgroundTransparency = 1 sc.BorderSizePixel = 0
	sc.ScrollBarThickness = 3 sc.ScrollBarImageColor3 = Color3.fromRGB(245, 245, 245) sc.AutomaticCanvasSize = Enum.AutomaticSize.Y sc.CanvasSize = UDim2.new(0, 0, 0, 0)
	sc.Visible = false
	Instance.new("UIListLayout", sc).Padding = UDim.new(0, 5) Instance.new("UIPadding", sc).PaddingRight = UDim.new(0, 6)
	pgs[i] = sc
	bind(tb.MouseButton1Click, function() switch(i) end)
	return sc
end

local status = Instance.new("TextLabel", Body)
status.Size = UDim2.new(1, -16, 0, 18) status.Position = UDim2.new(0, 8, 1, -22)
status.BackgroundTransparency = 1 status.Text = "Статус: готов" status.TextColor3 = Color3.fromRGB(255, 215, 70)
status.Font = Enum.Font.GothamBold status.TextSize = 10 status.TextXAlignment = Enum.TextXAlignment.Left
status.TextTruncate = Enum.TextTruncate.AtEnd

local function btn(p, t, w)
	local b = Instance.new("TextButton", p) b.Size = UDim2.new(1, 0, 0, 30) b.Text = t b.Font = Enum.Font.GothamSemibold b.TextSize = 11
	b.BackgroundColor3 = w and Color3.fromRGB(245, 245, 245) or Color3.fromRGB(24, 24, 24) b.TextColor3 = w and Color3.fromRGB(10, 10, 10) or Color3.fromRGB(240, 240, 240)
	b.TextTruncate = Enum.TextTruncate.AtEnd
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)
	local st = Instance.new("UIStroke", b) st.Color = w and Color3.new(1, 1, 1) or Color3.fromRGB(65, 65, 65) st.Thickness = 1
	return b
end
local function tog(b, s, t)
	b.Text = t .. (s and ": ON" or ": OFF")
	b.BackgroundColor3 = s and Color3.fromRGB(245, 245, 245) or Color3.fromRGB(24, 24, 24)
	b.TextColor3 = s and Color3.fromRGB(10, 10, 10) or Color3.fromRGB(240, 240, 240)
	b:FindFirstChildOfClass("UIStroke").Color = s and Color3.new(1, 1, 1) or Color3.fromRGB(65, 65, 65)
end
local function section(p, t)
	local l = Instance.new("TextLabel", p) l.Size = UDim2.new(1, 0, 0, 18) l.BackgroundTransparency = 1 l.Text = t
	l.TextColor3 = Color3.fromRGB(140, 140, 140) l.Font = Enum.Font.GothamBlack l.TextSize = 9
	l.TextXAlignment = Enum.TextXAlignment.Left
	Instance.new("UIPadding", l).PaddingLeft = UDim.new(0, 2)
end

local function markTarget(target, tag, label, color)
	if not target or target:FindFirstChild("CH_ESP") then return end
	local hl = Instance.new("Highlight")
	hl.Name = "CH_ESP"
	hl.FillColor = color
	hl.OutlineColor = Color3.new(1, 1, 1)
	hl.FillTransparency = 0.55
	hl.Adornee = target
	hl.Parent = target
	local part = target:IsA("BasePart") and target or target:FindFirstChildWhichIsA("BasePart", true)
	local bb, txt
	if part then
		bb = Instance.new("BillboardGui", part)
		bb.Size = UDim2.new(0, 175, 0, 24)
		bb.AlwaysOnTop = true
		bb.StudsOffset = Vector3.new(0, 2.5, 0)
		txt = Instance.new("TextLabel", bb)
		txt.Size = UDim2.new(1, 0, 1, 0)
		txt.BackgroundTransparency = 1
		txt.TextColor3 = color
		txt.TextStrokeTransparency = 0.2
		txt.Font = Enum.Font.GothamBlack
		txt.TextSize = 11
		txt.Text = label
	end
	table.insert(espItems, { target = target, tag = tag, hl = hl, bb = bb, txt = txt, part = part, base = label })
end

local function tpToModel(model)
	local r = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
	local p = model and (model:IsA("BasePart") and model or model:FindFirstChildWhichIsA("BasePart", true))
	if r and p then r.CFrame = p.CFrame + Vector3.new(0, 3.5, 0) end
end

local function interactWith(obj)
	if not obj then return false end
	local cd = obj:FindFirstChildWhichIsA("ClickDetector", true)
	if cd and cd.MaxActivationDistance > 0 and fireclickdetector then pcall(fireclickdetector, cd) return true end
	local pp = obj:FindFirstChildWhichIsA("ProximityPrompt", true)
	if pp and pp.Enabled and fireproximityprompt then pcall(fireproximityprompt, pp) return true end
	return false
end

local function isTargetNode(obj)
	for _, d in ipairs(obj:GetDescendants()) do
		if (d:IsA("ParticleEmitter") or d:IsA("PointLight") or d:IsA("Sparkles") or d:IsA("Highlight")) and d.Enabled == true then return true end
		if d:IsA("SelectionBox") and d.Visible == true then return true end
		if d:IsA("Sound") and d.IsPlaying == true then return true end
	end
	return false
end

local lastSafeClick = 0
local function safeRepairObject(container)
	if not container or os.clock() - lastSafeClick < 1.2 then return false end
	local cds = {}
	for _, ch in ipairs(container:GetDescendants()) do
		if ch:IsA("ClickDetector") and ch.MaxActivationDistance > 0 then table.insert(cds, ch) end
	end
	if #cds == 1 then
		lastSafeClick = os.clock()
		if fireclickdetector then pcall(fireclickdetector, cds[1]) end
		return true
	end
	for _, cd in ipairs(cds) do
		if cd.Parent and isTargetNode(cd.Parent) then
			lastSafeClick = os.clock()
			if fireclickdetector then pcall(fireclickdetector, cd) end
			return true
		end
	end
	return false
end

local infStaminaLight = false
local staminaCache, lastStamScan, batteryT = {}, 0, 0

local function collectStamina()
	table.clear(staminaCache)
	for _, root in ipairs({ LP, LP.Character, LP:FindFirstChild("PlayerGui"), RS }) do
		if root then
			for _, d in ipairs(root:GetDescendants()) do
				if d:IsA("NumberValue") or d:IsA("IntValue") then
					local low = string.lower(d.Name)
					if string.find(low, "stamina", 1, true) or string.find(low, "sprint", 1, true) or string.find(low, "endurance", 1, true) then
						table.insert(staminaCache, { obj = d, cap = math.max(d.Value, 100) })
					end
				end
			end
		end
	end
end

local function maintainStaminaAndLight(dt)
	if not infStaminaLight then return end
	local char = LP.Character
	local bp = LP:FindFirstChild("Backpack")
	batteryT = batteryT + dt
	if batteryT >= 0.2 then
		batteryT = 0
		for _, cont in ipairs({ char, bp }) do
			if cont then
				for _, tool in ipairs(cont:GetChildren()) do
					if tool:IsA("Tool") then
						local bat = tool:FindFirstChild("Battery", true)
						if bat and bat:IsA("NumberValue") and bat.Value < 100 then bat.Value = 100 end
						local chg = tool:FindFirstChild("Charges", true)
						if chg and (chg:IsA("NumberValue") or chg:IsA("IntValue")) and chg.Value < 99 then chg.Value = 99 end
						local cfgT = tool:FindFirstChild("Settings")
						if cfgT then local dr = cfgT:FindFirstChild("DrainSpeed") if dr then dr.Value = 0 end end
					end
				end
			end
		end
	end
	if os.clock() - lastStamScan > 3 then
		lastStamScan = os.clock()
		collectStamina()
	end
	for _, e in ipairs(staminaCache) do
		if e.obj.Parent and e.obj.Value < e.cap then e.obj.Value = e.cap end
	end
end

local autoFixFuseN1, autoRepelLarryOn = false, false
local lastLarryTick, lastFuseStat = 0, 0

local function isLightOn(lt)
	for _, d in ipairs(lt:GetDescendants()) do
		if (d:IsA("PointLight") or d:IsA("SpotLight") or d:IsA("SurfaceLight")) and d.Enabled == true then return true end
	end
	return false
end

local function runNight1Logic()
	if PID ~= 14896802601 then return end
	if autoFixFuseN1 then
		local char = LP.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local bp = LP:FindFirstChild("Backpack")
		if char and hum and bp then
			local wrench = char:FindFirstChild("Wrench") or bp:FindFirstChild("Wrench")
			if not wrench then
				interactWith(workspace:FindFirstChild("WrenchGiver"))
			else
				if wrench.Parent ~= char then pcall(function() hum:EquipTool(wrench) end) end
				if safeRepairObject(workspace:FindFirstChild("FuseBox")) and os.clock() - lastFuseStat > 6 then
					lastFuseStat = os.clock()
					addHubStat("genRepairs", 1)
				end
			end
		end
	end
	if autoRepelLarryOn and os.clock() - lastLarryTick >= 1.4 then
		local larry = workspace:FindFirstChild("Mutant")
		local lPart = larry and (larry:FindFirstChild("HumanoidRootPart") or larry:FindFirstChildWhichIsA("BasePart", true))
		local lights = workspace:FindFirstChild("Lights")
		if lPart and lights then
			local bestCd, bestDist = nil, 32
			for _, lt in ipairs(lights:GetChildren()) do
				if not isLightOn(lt) then
					local sw = lt:FindFirstChild("Switch")
					local cd = sw and sw:FindFirstChildWhichIsA("ClickDetector", true)
					local p = (sw and sw:FindFirstChildWhichIsA("BasePart", true)) or lt:FindFirstChildWhichIsA("BasePart", true)
					if cd and cd.MaxActivationDistance > 0 and p then
						local d = (p.Position - lPart.Position).Magnitude
						if d < bestDist then bestDist, bestCd = d, cd end
					end
				end
			end
			if bestCd and fireclickdetector then lastLarryTick = os.clock(); pcall(fireclickdetector, bestCd) end
		end
	end
end

local autoN2Power, autoN2PestRadio, autoN2Pressure = false, false, false
local lastN2Power, lastN2Radio, lastN2Press = 0, 0, 0

local function isTowerFixed(tower)
	if not tower then return true end
	for _, d in ipairs(tower:GetDescendants()) do
		if (d:IsA("ParticleEmitter") or d:IsA("PointLight") or d:IsA("Sparkles") or d:IsA("Highlight")) and d.Enabled == true then return false end
	end
	return true
end

local function runNight2Logic()
	if PID ~= 16667550979 then return end
	if autoRepelLarryOn and os.clock() - lastLarryTick >= 1.4 then
		local mVal = RS:FindFirstChild("MutantVal")
		local larry = (mVal and mVal.Value and mVal.Value.Parent) and mVal.Value or workspace:FindFirstChild("Mutant")
		local lPart = larry and (larry:FindFirstChild("HumanoidRootPart") or larry:FindFirstChildWhichIsA("BasePart", true))
		local fl = workspace:FindFirstChild("Floodlights")
		if lPart and fl then
			local bestCd, bestDist = nil, 35
			for _, lt in ipairs(fl:GetChildren()) do
				local sw = lt:FindFirstChild("Switch")
				local cd = sw and sw:FindFirstChildWhichIsA("ClickDetector", true)
				local p = (sw and sw:FindFirstChildWhichIsA("BasePart", true)) or lt:FindFirstChildWhichIsA("BasePart", true)
				if cd and cd.MaxActivationDistance > 0 and p then
					local d = (p.Position - lPart.Position).Magnitude
					if d < bestDist then bestDist, bestCd = d, cd end
				end
			end
			if bestCd and fireclickdetector then lastLarryTick = os.clock(); pcall(fireclickdetector, bestCd) end
		end
	end
	if autoN2PestRadio then
		local tower = workspace:FindFirstChild("RadioTower")
		if tower and not isTowerFixed(tower) then
			safeRepairObject(tower)
		else
			local pestAtWires = false
			local grids = workspace:FindFirstChild("Grids")
			if grids then
				for _, g in ipairs(grids:GetChildren()) do
					local prog = g:FindFirstChild("Progress")
					local rat = g:FindFirstChild("Rat")
					local rp = rat and rat:FindFirstChildWhichIsA("BasePart", true)
					if (prog and prog.Value > 0) or (rp and rp.Transparency < 1) then pestAtWires = true break end
				end
			end
			if pestAtWires and os.clock() - lastN2Radio >= 1.5 then
				lastN2Radio = os.clock()
				interactWith(workspace:FindFirstChild("Radio"))
			end
		end
	end
	if autoN2Power and os.clock() - lastN2Power >= 0.7 then
		local char = LP.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local bp = LP:FindFirstChild("Backpack")
		if char and hum and bp then
			local cell = nil
			for _, cont in ipairs({ char, bp }) do
				for _, t in ipairs(cont:GetChildren()) do
					if t:IsA("Tool") and (string.find(t.Name, "Power", 1, true) or string.find(t.Name, "Cell", 1, true)) and not string.find(t.Name, "Empty", 1, true) then cell = t break end
				end
				if cell then break end
			end
			if not cell then
				for _, obj in ipairs(workspace:GetChildren()) do
					if obj.Name == "PowerCell" and interactWith(obj) then lastN2Power = os.clock() return end
				end
			else
				if cell.Parent ~= char then pcall(function() hum:EquipTool(cell) end) end
				if interactWith(workspace:FindFirstChild("Generator")) then lastN2Power = os.clock() end
			end
		end
	end
	if autoN2Pressure and os.clock() - lastN2Press >= 0.8 then
		local pp = workspace:FindFirstChild("PressurePanels")
		if pp then
			for _, pnl in ipairs(pp:GetChildren()) do
				local fl = pnl:FindFirstChild("Failing")
				if fl and fl.Value == true then
					for _, h in ipairs(pnl:GetChildren()) do
						if string.find(h.Name, "Handle", 1, true) and interactWith(h) then lastN2Press = os.clock() return end
					end
				end
			end
		end
	end
end

local autoDodgeN3, autoHideN3, autoShootN3 = false, false, false
local lastDashN3, lastHideN3, lastShotN3 = 0, 0, 0

local function instantSideStep(root, hPart)
	if os.clock() - lastDashN3 < 1.1 then return end
	lastDashN3 = os.clock()
	local flyDir = Vector3.new(root.Position.X - hPart.Position.X, 0, root.Position.Z - hPart.Position.Z).Unit
	local rightVec = flyDir:Cross(Vector3.yAxis).Unit
	local prefSide = ((root.Position - hPart.Position):Dot(rightVec) >= 0) and rightVec or -rightVec
	local params = RaycastParams.new()
	params.FilterDescendantsInstances = { LP.Character }
	params.FilterType = Enum.RaycastFilterType.Exclude
	local hit = workspace:Raycast(root.Position, prefSide * 6, params)
	local finalSide = hit and (-prefSide) or prefSide
	if not workspace:Raycast(root.Position, finalSide * 6, params) then
		root.CFrame = root.CFrame + (finalSide * 5.5)
	end
end

if PID == 140260816701736 then
	local rem = RS:FindFirstChild("Remotes")
	local hAtk = rem and rem:FindFirstChild("HeadAttack")
	if hAtk and hAtk:IsA("RemoteEvent") then
		bind(hAtk.OnClientEvent, function()
			if not autoDodgeN3 then return end
			local root = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
			local whVal = RS:FindFirstChild("WorkerHeadVal")
			local hObj = (whVal and whVal.Value and whVal.Value.Parent) and whVal.Value or workspace:FindFirstChild("Head")
			local hPart = hObj and (hObj:FindFirstChild("HumanoidRootPart") or hObj:FindFirstChildWhichIsA("BasePart", true))
			if root and hPart and (hPart.Position - root.Position).Magnitude < 22 then instantSideStep(root, hPart) end
		end)
	end
end

local function runNight3Logic()
	if PID ~= 140260816701736 then return end
	local char = LP.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local bp = LP:FindFirstChild("Backpack")
	if not root then return end
	local whVal = RS:FindFirstChild("WorkerHeadVal")
	local hObj = (whVal and whVal.Value and whVal.Value.Parent) and whVal.Value or workspace:FindFirstChild("Head")
	local hPart = hObj and (hObj:FindFirstChild("HumanoidRootPart") or hObj:FindFirstChildWhichIsA("BasePart", true))
	if autoDodgeN3 and hPart and hPart.Transparency < 1 and (hPart.Position - root.Position).Magnitude < 20 then
		local vel = hPart.AssemblyLinearVelocity
		if Vector3.new(vel.X, 0, vel.Z).Magnitude > 6 then instantSideStep(root, hPart) end
	end
	if autoShootN3 and hum and bp and hPart and hPart.Transparency < 1 and (hPart.Position - root.Position).Magnitude < 22 and os.clock() - lastShotN3 >= 3.5 then
		local sg = char:FindFirstChild("Shotgun") or bp:FindFirstChild("Shotgun")
		local ammo = sg and sg:FindFirstChild("Ammo")
		if sg and ammo and ammo.Value > 0 then
			lastShotN3 = os.clock()
			if sg.Parent ~= char then pcall(function() hum:EquipTool(sg) end) end
			root.CFrame = CFrame.lookAt(root.Position, Vector3.new(hPart.Position.X, root.Position.Y, hPart.Position.Z))
			pcall(function() sg:Activate() end)
		end
	end
	if autoHideN3 and os.clock() - lastHideN3 >= 1.2 then
		local cabins = workspace:FindFirstChild("Cabins")
		local danger = false
		if cabins then
			for _, cab in ipairs(cabins:GetChildren()) do
				local fl = cab:FindFirstChild("Floor") or cab:FindFirstChildWhichIsA("BasePart", true)
				local un = cab:FindFirstChild("Unsafe")
				if fl and (fl.Position - root.Position).Magnitude < 25 and un and un.Value == true then danger = true break end
			end
		end
		if danger and cabins then
			for _, cab in ipairs(cabins:GetChildren()) do
				for _, ch in ipairs(cab:GetChildren()) do
					if ch.Name == "Bed" then
						local p = ch:FindFirstChildWhichIsA("BasePart", true)
						if p and (p.Position - root.Position).Magnitude < 22 and interactWith(ch) then lastHideN3 = os.clock() return end
					end
				end
			end
		end
	end
end

local autoPaybackRoom, autoPaybackBed = false, false
local lastPbRoom = 0
local ignorePbClick = { Lamp = true, Radio = true, Bed = true, MomDoor = true, BedroomDoor = true, FrontDoor = true, LockedDoor = true, StorageDoor = true }

local function runPaybackLogic()
	if PID ~= 14908286297 then return end
	if autoPaybackRoom and os.clock() - lastPbRoom >= 1.2 then
		lastPbRoom = os.clock()
		local lamp = workspace:FindFirstChild("Lamp")
		local heat = lamp and lamp:FindFirstChild("Heat")
		if heat and heat.Value >= 8.5 then interactWith(lamp) end
		for _, cd in ipairs(workspace:GetDescendants()) do
			if cd:IsA("ClickDetector") and cd.MaxActivationDistance > 0 then
				local pm = cd:FindFirstAncestorOfClass("Model")
				local nm = pm and pm.Name or cd.Parent.Name
				if not ignorePbClick[nm] and not string.find(nm, "Teddy", 1, true) then
					for _, s in ipairs((pm or cd.Parent):GetDescendants()) do
						if s:IsA("Sound") and s.IsPlaying and fireclickdetector then pcall(fireclickdetector, cd) break end
					end
				end
			end
		end
		interactWith(workspace:FindFirstChild("Closet"))
	end
	if autoPaybackBed then
		local bed = workspace:FindFirstChild("Bed")
		local pest = workspace:FindFirstChild("Pest")
		if not bed then return end
		local hid = bed:FindFirstChild("Hidden")
		local isHid = hid and hid.Value == true
		local bp = bed:FindFirstChildWhichIsA("BasePart", true)
		local pp = pest and pest:FindFirstChildWhichIsA("BasePart", true)
		local atk = (bp and pp and (pp.Position - bp.Position).Magnitude < 28 and pp.Transparency < 1)
		if atk and not isHid then
			interactWith(bed:FindFirstChild("Detectors") or bed)
		elseif isHid then
			local pg = LP:FindFirstChild("PlayerGui")
			local tKey = nil
			if pg then
				for _, g in ipairs(pg:GetDescendants()) do
					if (g:IsA("TextLabel") or g:IsA("TextButton")) and g.Visible and g.AbsoluteSize.X > 10 then
						local tx = string.upper((g.Text or ""):gsub("%s", ""))
						if #tx == 1 and tx:match("^[A-Z]$") then
							local k = Enum.KeyCode[tx]
							if k then tKey = k break end
						elseif g:IsA("TextButton") and (tx:find("HOLD", 1, true) or tx:find("BREATH", 1, true)) then
							local pos = g.AbsolutePosition + g.AbsoluteSize / 2
							pcall(function() VIM:SendMouseButtonEvent(pos.X, pos.Y, 0, true, game, 0) end)
						end
					end
				end
			end
			if tKey ~= heldKey then
				releaseHeldKey()
				if tKey then
					heldKey, heldAt = tKey, os.clock()
					pcall(function() VIM:SendKeyEvent(true, heldKey, false, game) end)
				end
			elseif heldKey and os.clock() - heldAt > 8 then
				releaseHeldKey()
			end
			if not atk then releaseHeldKey(); interactWith(bed:FindFirstChild("Detectors") or bed) end
		else
			releaseHeldKey()
		end
	end
end

local autoBunkerVent = false
local espAnomaly, espObjects, fbOn = false, false, false

local pMain = newTab("Общее")
section(pMain, "ESP")
local bAn = btn(pMain, "ESP аномалий и угроз: OFF", true)
bind(bAn.MouseButton1Click, function() espAnomaly = not espAnomaly tog(bAn, espAnomaly, "ESP аномалий и угроз") if not espAnomaly then clearEsp("anomaly") end end)
local bOb = btn(pMain, "ESP предметов и укрытий: OFF", true)
bind(bOb.MouseButton1Click, function() espObjects = not espObjects tog(bOb, espObjects, "ESP предметов и укрытий") if not espObjects then clearEsp("objects") end end)

local lightSnap
local bFb = btn(pMain, "Яркий свет (Fullbright): OFF", false)
bind(bFb.MouseButton1Click, function()
	fbOn = not fbOn tog(bFb, fbOn, "Яркий свет (Fullbright)")
	if fbOn then
		if not lightSnap then lightSnap = { b = Lighting.Brightness, c = Lighting.ClockTime, f = Lighting.FogEnd, s = Lighting.GlobalShadows } end
	elseif lightSnap then
		Lighting.Brightness, Lighting.ClockTime, Lighting.FogEnd, Lighting.GlobalShadows = lightSnap.b, lightSnap.c, lightSnap.f, lightSnap.s
	end
end)

if PID == 14896802601 or PID == 16667550979 or PID == 140260816701736 or PID == 124095328182831 or PID == 100255403764514 then
	local bInf = btn(pMain, "Бесконечная стамина и батарейки: OFF", false)
	bind(bInf.MouseButton1Click, function()
		infStaminaLight = not infStaminaLight
		tog(bInf, infStaminaLight, "Бесконечная стамина и батарейки")
		if infStaminaLight then lastStamScan = 0; collectStamina() end
	end)
end

if PID == 14896802601 then
	local p = newTab("Ночь 1")
	section(p, "ДОМ")
	local b1 = btn(p, "Авто-отгон Ларри светом: OFF", false)
	bind(b1.MouseButton1Click, function() autoRepelLarryOn = not autoRepelLarryOn tog(b1, autoRepelLarryOn, "Авто-отгон Ларри светом") end)
	local b2 = btn(p, "Авто-починка щитка: OFF", false)
	bind(b2.MouseButton1Click, function() autoFixFuseN1 = not autoFixFuseN1 tog(b2, autoFixFuseN1, "Авто-починка щитка") end)
	local b3 = btn(p, "ТП к Щитку / Генератору", true)
	bind(b3.MouseButton1Click, function() tpToModel(workspace:FindFirstChild("FuseBox") or workspace:FindFirstChild("Generator")) end)
	local b4 = btn(p, "ТП в Шкаф", false)
	bind(b4.MouseButton1Click, function() local c = workspace:FindFirstChild("Closets") tpToModel(c and c:FindFirstChildWhichIsA("Model")) end)
elseif PID == 16667550979 then
	local p = newTab("Ночь 2")
	section(p, "ЗАВОД")
	local b1 = btn(p, "Авто-отгон Ларри кнопкой: OFF", false)
	bind(b1.MouseButton1Click, function() autoRepelLarryOn = not autoRepelLarryOn tog(b1, autoRepelLarryOn, "Авто-отгон Ларри кнопкой") end)
	local b2 = btn(p, "Авто-радио и ремонт вышки: OFF", false)
	bind(b2.MouseButton1Click, function() autoN2PestRadio = not autoN2PestRadio tog(b2, autoN2PestRadio, "Авто-радио и ремонт вышки") end)
	local b3 = btn(p, "Авто-запитка энергии: OFF", false)
	bind(b3.MouseButton1Click, function() autoN2Power = not autoN2Power tog(b3, autoN2Power, "Авто-запитка энергии") end)
	local b4 = btn(p, "Авто-сброс панелей: OFF", false)
	bind(b4.MouseButton1Click, function() autoN2Pressure = not autoN2Pressure tog(b4, autoN2Pressure, "Авто-сброс панелей") end)
	local b5 = btn(p, "ТП к Генератору / Вышке", true)
	bind(b5.MouseButton1Click, function() tpToModel(workspace:FindFirstChild("Generator") or workspace:FindFirstChild("RadioTower")) end)
elseif PID == 140260816701736 then
	local p = newTab("Ночь 3")
	section(p, "ЛАГЕРЬ")
	local b1 = btn(p, "Авто-уворот от прыжка: OFF", false)
	bind(b1.MouseButton1Click, function() autoDodgeN3 = not autoDodgeN3 tog(b1, autoDodgeN3, "Авто-уворот от прыжка") end)
	local b2 = btn(p, "Авто-прятки под кровать: OFF", false)
	bind(b2.MouseButton1Click, function() autoHideN3 = not autoHideN3 tog(b2, autoHideN3, "Авто-прятки под кровать") end)
	local b3 = btn(p, "Экономный авто-выстрел: OFF", false)
	bind(b3.MouseButton1Click, function() autoShootN3 = not autoShootN3 tog(b3, autoShootN3, "Экономный авто-выстрел") end)
	local b4 = btn(p, "ТП в безопасную кабину", true)
	bind(b4.MouseButton1Click, function()
		local c = workspace:FindFirstChild("Cabins")
		if c then for _, cab in ipairs(c:GetChildren()) do local u = cab:FindFirstChild("Unsafe") if not u or u.Value == false then tpToModel(cab:FindFirstChild("Floor") or cab) return end end end
	end)
elseif PID == 14908286297 then
	local p = newTab("Payback")
	section(p, "PAYBACK")
	local b1 = btn(p, "Авто-лампа, будильник и шкаф: OFF", false)
	bind(b1.MouseButton1Click, function() autoPaybackRoom = not autoPaybackRoom tog(b1, autoPaybackRoom, "Авто-лампа, будильник и шкаф") end)
	local b2 = btn(p, "Авто-кровать и QTE: OFF", false)
	bind(b2.MouseButton1Click, function() autoPaybackBed = not autoPaybackBed tog(b2, autoPaybackBed, "Авто-кровать и QTE") if not autoPaybackBed then releaseHeldKey() end end)
elseif PID == 124095328182831 then
	local p = newTab("Mansion")
	section(p, "MANSION")
	local b1 = btn(p, "ТП к Батарейкам / Вазу", true)
	bind(b1.MouseButton1Click, function() tpToModel(workspace:FindFirstChild("BatteryCrate") or workspace:FindFirstChild("CandyBowl")) end)
	local b2 = btn(p, "ТП в Шкаф / Кровать", false)
	bind(b2.MouseButton1Click, function() tpToModel(workspace:FindFirstChild("Closet") or workspace:FindFirstChild("Bed")) end)
elseif PID == 100255403764514 then
	local p = newTab("Бункер")
	section(p, "БУНКЕР")
	local b1 = btn(p, "Авто-прочистка вентиляции: OFF", false)
	bind(b1.MouseButton1Click, function() autoBunkerVent = not autoBunkerVent tog(b1, autoBunkerVent, "Авто-прочистка вентиляции") end)
	local b2 = btn(p, "ТП к Генератору / Вентиляции", true)
	bind(b2.MouseButton1Click, function() tpToModel(workspace:FindFirstChild("Generator") or workspace:FindFirstChild("Ventilation")) end)
	local b3 = btn(p, "ТП к финальному Радио", false)
	bind(b3.MouseButton1Click, function() tpToModel(workspace:FindFirstChild("Radio")) end)
end

switch(1)

local ignoreNpc = { Worker = true, Worker1 = true, Worker2 = true, Skeleton = true, Mom = true, StarterCharacter = true, Kid = true }
local scanT = 0

bind(Run.Heartbeat, function(dt)
	if fbOn then Lighting.Brightness, Lighting.ClockTime, Lighting.FogEnd, Lighting.GlobalShadows = 2.5, 14, 100000, false end
	maintainStaminaAndLight(dt)
	runNight1Logic()
	runNight2Logic()
	runNight3Logic()
	runPaybackLogic()

	if PID == 100255403764514 and autoBunkerVent then
		local vent = workspace:FindFirstChild("Ventilation")
		local deb = vent and vent:FindFirstChild("Debris")
		if deb and #deb:GetChildren() > 0 then interactWith(vent) end
	end

	local memObj = RS:FindFirstChild("MemoryObjective")
	if memObj and memObj.Value ~= "" then status.Text = "Цель: " .. tostring(memObj.Value)
	elseif PID == 14908286297 then
		local sc = workspace:FindFirstChild("StarterCharacter")
		local san = sc and sc:FindFirstChild("Sanity")
		local lmp = workspace:FindFirstChild("Lamp")
		local ht = lmp and lmp:FindFirstChild("Heat")
		status.Text = string.format("Рассудок: %d%% | Нагрев: %.1f/10", math.floor((san and san.Value or 100)), (ht and ht.Value or 0))
	elseif PID == 124095328182831 then
		local dm = workspace:FindFirstChild("DoorMonster")
		local pr = dm and dm:FindFirstChild("Progress")
		status.Text = (pr and pr.Value > 0) and "ДВЕРЬ: ПЕСТ ЗА ДВЕРЬЮ" or "Дверь: чисто"
	end

	local root = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
	if root then
		for _, it in ipairs(espItems) do
			if it.txt and it.part and it.part.Parent then
				it.txt.Text = string.format("%s [%dm]", it.base, math.floor((it.part.Position - root.Position).Magnitude))
			end
		end
	end

	scanT = scanT + dt
	if scanT < 1.1 then return end
	scanT = 0

	if espAnomaly then
		for _, vName in ipairs({ "MutantVal", "StalkerVal", "WorkerHeadVal" }) do
			local ov = RS:FindFirstChild(vName)
			if ov and ov.Value then markTarget(ov.Value, "anomaly", string.upper(ov.Value.Name), Color3.fromRGB(255, 50, 50)) end
		end
		for _, mName in ipairs({ "Mutant", "Pest", "Trench1", "Trench2", "Head", "DoorMonster", "BunkerRat" }) do
			local m = workspace:FindFirstChild(mName)
			if m then markTarget(m, "anomaly", string.upper(mName), Color3.fromRGB(255, 55, 55)) end
		end
		for _, obj in ipairs(workspace:GetChildren()) do
			if obj:IsA("Model") and not P:GetPlayerFromCharacter(obj) and not ignoreNpc[obj.Name] and not string.find(obj.Name, "ViewModel", 1, true) then
				if obj:FindFirstChildOfClass("Humanoid") then markTarget(obj, "anomaly", string.upper(obj.Name), Color3.fromRGB(255, 65, 65)) end
			end
		end
	end

	if espObjects then
		for _, nm in ipairs({ "Generator", "FuseBox", "PowerCell", "WrenchGiver", "BloxyColaGiver", "RadioTower", "Radio", "BatteryCrate", "CandyBowl", "Ventilation" }) do
			for _, ch in ipairs(workspace:GetChildren()) do if ch.Name == nm then markTarget(ch, "objects", string.upper(nm), Color3.fromRGB(75, 240, 145)) end end
		end
		local fc = workspace:FindFirstChild("FakeCandyBag")
		if fc then markTarget(fc, "objects", "ЛОВУШКА", Color3.fromRGB(255, 60, 60)) end
		for _, fName in ipairs({ "JerryCans", "JerryCans2" }) do
			local jc = workspace:FindFirstChild(fName)
			if jc then for _, c in ipairs(jc:GetChildren()) do markTarget(c, "objects", "КАНИСТРА", Color3.fromRGB(255, 195, 55)) end end
		end
		local ap = workspace:FindFirstChild("AmmoPiles")
		if ap then for _, p in ipairs(ap:GetChildren()) do if p:FindFirstChild("Shells") then markTarget(p, "objects", "ПАТРОНЫ", Color3.fromRGB(255, 165, 65)) end end end
		local cabs = workspace:FindFirstChild("Cabins")
		if cabs then
			for _, cab in ipairs(cabs:GetChildren()) do
				local u = cab:FindFirstChild("Unsafe")
				local bad = (u and u.Value == true) or cab:FindFirstChild("BrokenFusebox")
				markTarget(cab, "objects", bad and "КАБИНА (ОПАСНО)" or "КАБИНА (БЕЗОПАСНО)", bad and Color3.fromRGB(255, 65, 65) or Color3.fromRGB(70, 255, 130))
			end
		end
	end
end)

bind(CB.MouseButton1Click, function()
	for _, c in ipairs(conns) do if c.Connected then pcall(function() c:Disconnect() end) end end
	SG:Destroy()
end)
