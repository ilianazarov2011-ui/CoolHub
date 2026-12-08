--[[ RESIDENCE MASSACRE — ESP, авто-режимы, стамина ]]
local P, CG, RS, Run, Lighting, UIS, VIM = game:GetService("Players"), game:GetService("CoreGui"), game:GetService("ReplicatedStorage"), game:GetService("RunService"), game:GetService("Lighting"), game:GetService("UserInputService"), game:GetService("VirtualInputManager")
local TweenService = game:GetService("TweenService")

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
	[14896802601] = "COOLHUB // RM (NIGHT 1: HOUSE)",
	[16667550979] = "COOLHUB // RM (NIGHT 2: FACTORY)",
	[140260816701736] = "COOLHUB // RM (NIGHT 3: CAMP)",
	[14908286297] = "COOLHUB // RM (PAYBACK)",
	[124095328182831] = "COOLHUB // RM (MANSION)",
	[100255403764514] = "COOLHUB // RM (THE BUNKER)"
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

local SG = Instance.new("ScreenGui")
SG.Name = "CoolHub_Residence"
SG.ResetOnSpawn = false
SG.DisplayOrder = 100
SG.Parent = guiParent

bind(SG.Destroying, function()
	releaseHeldKey()
	clearEsp()
	for _, c in ipairs(conns) do if c.Connected then pcall(function() c:Disconnect() end) end end
	table.clear(conns)
end)

--==================== Стиль ====================
local W, H, HEAD, NAV = 360, 400, 34, 96
local BG, SURF, SURF2, DIM = Color3.fromRGB(13,13,13), Color3.fromRGB(20,20,20), Color3.fromRGB(28,28,28), Color3.fromRGB(140,140,140)

local function mk(cls, props, parent, rad, col, thick)
	local o = Instance.new(cls)
	for k, v in pairs(props or {}) do o[k] = v end
	if rad then Instance.new("UICorner", o).CornerRadius = UDim.new(0, rad) end
	if col then
		local s = Instance.new("UIStroke", o)
		s.Color, s.Thickness = col, thick or 1
		s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	end
	if parent then o.Parent = parent end
	return o
end

local function tw(o, t, props, style, dir)
	local a = TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out), props)
	a:Play()
	return a
end

local function press(o)
	local base = o.Size
	tw(o, 0.07, { Size = UDim2.new(base.X.Scale * 0.97, base.X.Offset * 0.97, base.Y.Scale * 0.97, base.Y.Offset * 0.97) }, Enum.EasingStyle.Quad)
	task.delay(0.09, function() tw(o, 0.2, { Size = base }, Enum.EasingStyle.Back, Enum.EasingDirection.Out) end)
end

local Main = mk("Frame", { Size = UDim2.fromOffset(W, H), Position = UDim2.new(0.03, 0, 0.2, 0), BackgroundColor3 = BG, Active = true }, SG, 12, Color3.fromRGB(245,245,245), 1.5)

local scObj = Instance.new("UIScale", Main)
local cam = workspace.CurrentCamera
if cam and cam.ViewportSize.Y < 460 then scObj.Scale = math.clamp(cam.ViewportSize.Y / 400, 0.72, 1) end

local Head = mk("Frame", { Size = UDim2.new(1, 0, 0, HEAD), BackgroundColor3 = SURF, BorderSizePixel = 0 }, Main, 12)
mk("Frame", { Size = UDim2.new(1, 0, 0, 12), Position = UDim2.new(0, 0, 0, HEAD - 12), BackgroundColor3 = SURF, BorderSizePixel = 0 }, Head, 0)

local Title = mk("TextLabel", { Size = UDim2.new(1, -84, 1, 0), Position = UDim2.fromOffset(12, 0), BackgroundTransparency = 1, Text = placeNames[PID] or "COOLHUB // RESIDENCE MASSACRE", TextColor3 = Color3.new(1,1,1), Font = Enum.Font.GothamBlack, TextSize = 10.5, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, Head)

local MinBtn = mk("TextButton", { Size = UDim2.fromOffset(24, 24), Position = UDim2.new(1, -56, 0, 5), Text = "—", Font = Enum.Font.GothamBold, TextSize = 12, BackgroundColor3 = SURF2, TextColor3 = Color3.new(1,1,1), AutoButtonColor = false }, Head, 6)
local Close = mk("TextButton", { Size = UDim2.fromOffset(24, 24), Position = UDim2.new(1, -28, 0, 5), Text = "X", Font = Enum.Font.GothamBlack, TextSize = 12, BackgroundColor3 = Color3.fromRGB(245,245,245), TextColor3 = Color3.fromRGB(12,12,12), AutoButtonColor = false }, Head, 6)
bind(Close.MouseButton1Click, function() SG:Destroy() end)

local Body = mk("Frame", { Size = UDim2.new(1, 0, 1, -HEAD), Position = UDim2.fromOffset(0, HEAD), BackgroundTransparency = 1 }, Main)

local Nav = mk("Frame", { Size = UDim2.new(0, NAV, 1, -16), Position = UDim2.fromOffset(8, 8), BackgroundTransparency = 1 }, Body)
local Pages = mk("Frame", { Size = UDim2.new(1, -NAV - 22, 1, -16), Position = UDim2.new(0, NAV + 14, 0, 8), BackgroundTransparency = 1 }, Body)

local objLbl = mk("TextLabel", { Size = UDim2.new(1, 0, 0, 26), BackgroundColor3 = SURF, TextColor3 = Color3.fromRGB(255,215,70), Font = Enum.Font.GothamBold, TextSize = 9, TextWrapped = true, TextTruncate = Enum.TextTruncate.AtEnd, Text = "Статус: готов", LayoutOrder = 1 }, Nav, 6)
local navLay = Instance.new("UIListLayout", Nav)
navLay.Padding = UDim.new(0, 5)
navLay.SortOrder = Enum.SortOrder.LayoutOrder

local pageList, navBtns = {}, {}

local function newPage(name)
	local sc = mk("ScrollingFrame", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = Color3.fromRGB(245,245,245), CanvasSize = UDim2.new(0,0,0,0), AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = #pageList == 0 }, Pages)
	local lay = Instance.new("UIListLayout", sc)
	lay.Padding = UDim.new(0, 5)
	mk("UIPadding", sc).PaddingBottom = UDim.new(0, 6)
	table.insert(pageList, sc)

	local i = #pageList
	local nb = mk("TextButton", { Size = UDim2.new(1, 0, 0, 24), LayoutOrder = i + 1, Text = name, Font = Enum.Font.GothamBold, TextSize = 9, BackgroundColor3 = SURF, TextColor3 = DIM, AutoButtonColor = false }, Nav, 6, Color3.fromRGB(45,45,45), 1)
	table.insert(navBtns, nb)
	nb.MouseButton1Click:Connect(function()
		press(nb)
		for k, p in ipairs(pageList) do p.Visible = (k == i) end
		for k, b in ipairs(navBtns) do
			local on = k == i
			b.BackgroundColor3 = on and Color3.fromRGB(245,245,245) or SURF
			b.TextColor3 = on and Color3.fromRGB(12,12,12) or DIM
			b:FindFirstChildOfClass("UIStroke").Color = on and Color3.new(1,1,1) or Color3.fromRGB(45,45,45)
		end
	end)
	if i == 1 then
		nb.BackgroundColor3 = Color3.fromRGB(245,245,245)
		nb.TextColor3 = Color3.fromRGB(12,12,12)
		nb:FindFirstChildOfClass("UIStroke").Color = Color3.new(1,1,1)
	end
	return sc
end

local function addSection(page, text)
	mk("TextLabel", { Size = UDim2.new(1, 0, 0, 16), BackgroundTransparency = 1, Text = text, TextColor3 = DIM, Font = Enum.Font.GothamBlack, TextSize = 9, TextXAlignment = Enum.TextXAlignment.Left }, page)
end

local function addToggle(page, label, cb)
	local on = false
	local btn = mk("TextButton", { Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = SURF, TextColor3 = Color3.fromRGB(225,225,225), Font = Enum.Font.GothamBold, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = label .. ": ВЫКЛ", AutoButtonColor = false }, page, 8, Color3.fromRGB(50,50,50), 1)
	mk("UIPadding", btn).PaddingLeft = UDim.new(0, 10)
	bind(btn.MouseButton1Click, function()
		on = not on
		press(btn)
		btn.BackgroundColor3 = on and Color3.fromRGB(245,245,245) or SURF
		btn.TextColor3 = on and Color3.fromRGB(12,12,12) or Color3.fromRGB(225,225,225)
		btn:FindFirstChildOfClass("UIStroke").Color = on and Color3.new(1,1,1) or Color3.fromRGB(50,50,50)
		btn.Text = label .. (on and ": ВКЛ" or ": ВЫКЛ")
		cb(on)
	end)
	return btn
end

local function addAction(page, label, cb)
	local btn = mk("TextButton", { Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = SURF2, TextColor3 = Color3.fromRGB(240,240,240), Font = Enum.Font.GothamSemibold, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = label, AutoButtonColor = false }, page, 8, Color3.fromRGB(58,58,58), 1)
	mk("UIPadding", btn).PaddingLeft = UDim.new(0, 10)
	bind(btn.MouseButton1Click, function()
		press(btn)
		tw(btn, 0.1, { BackgroundColor3 = Color3.fromRGB(70,70,70) })
		task.delay(0.14, function() if btn.Parent then tw(btn, 0.16, { BackgroundColor3 = SURF2 }) end end)
		cb(btn)
	end)
	return btn
end

--==================== Утилиты ====================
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
	if cd and cd.MaxActivationDistance > 0 and fireclickdetector then
		pcall(fireclickdetector, cd)
		return true
	end
	local pp = obj:FindFirstChildWhichIsA("ProximityPrompt", true)
	if pp and pp.Enabled and fireproximityprompt then
		pcall(fireproximityprompt, pp)
		return true
	end
	return false
end

local function isTargetNode(obj)
	for _, d in ipairs(obj:GetDescendants()) do
		if (d:IsA("ParticleEmitter") or d:IsA("PointLight") or d:IsA("Sparkles") or d:IsA("Highlight")) and d.Enabled == true then
			return true
		end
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

-- === БЕСКОНЕЧНАЯ СТАМИНА И БАТАРЕЙКИ ===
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
						if cfgT then
							local dr = cfgT:FindFirstChild("DrainSpeed")
							if dr then dr.Value = 0 end
						end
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
		if (d:IsA("ParticleEmitter") or d:IsA("PointLight") or d:IsA("Sparkles") or d:IsA("Highlight")) and d.Enabled == true then
			return false
		end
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
					if t:IsA("Tool") and (string.find(t.Name, "Power", 1, true) or string.find(t.Name, "Cell", 1, true)) and not string.find(t.Name, "Empty", 1, true) then
						cell = t break
					end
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

--==================== Страницы по местам ====================
local pMain = newPage("Общее")
addSection(pMain, "ESP")
addToggle(pMain, "ESP аномалий и угроз", function(s) espAnomaly = s; if not s then clearEsp("anomaly") end end)
addToggle(pMain, "ESP предметов и укрытий", function(s) espObjects = s; if not s then clearEsp("objects") end end)

local lightSnap
addToggle(pMain, "Яркий свет (Fullbright)", function(s)
	fbOn = s
	if s then
		if not lightSnap then
			lightSnap = { b = Lighting.Brightness, c = Lighting.ClockTime, f = Lighting.FogEnd, s = Lighting.GlobalShadows }
		end
	elseif lightSnap then
		Lighting.Brightness, Lighting.ClockTime, Lighting.FogEnd, Lighting.GlobalShadows = lightSnap.b, lightSnap.c, lightSnap.f, lightSnap.s
	end
end)

if PID == 14896802601 or PID == 16667550979 or PID == 140260816701736 or PID == 124095328182831 or PID == 100255403764514 then
	addToggle(pMain, "Бесконечная стамина и батарейки", function(s)
		infStaminaLight = s
		if s then lastStamScan = 0; collectStamina() end
	end)
end

if PID == 14896802601 then
	local p = newPage("Ночь 1")
	addSection(p, "ДОМ")
	addToggle(p, "Авто-отгон Ларри светом", function(s) autoRepelLarryOn = s end)
	addToggle(p, "Авто-починка щитка", function(s) autoFixFuseN1 = s end)
	addAction(p, "ТП к Щитку / Генератору", function() tpToModel(workspace:FindFirstChild("FuseBox") or workspace:FindFirstChild("Generator")) end)
	addAction(p, "ТП в Шкаф", function() local c = workspace:FindFirstChild("Closets"); tpToModel(c and c:FindFirstChildWhichIsA("Model")) end)
elseif PID == 16667550979 then
	local p = newPage("Ночь 2")
	addSection(p, "ЗАВОД")
	addToggle(p, "Авто-отгон Ларри кнопкой", function(s) autoRepelLarryOn = s end)
	addToggle(p, "Авто-радио и ремонт вышки", function(s) autoN2PestRadio = s end)
	addToggle(p, "Авто-запитка энергии", function(s) autoN2Power = s end)
	addToggle(p, "Авто-сброс панелей давления", function(s) autoN2Pressure = s end)
	addAction(p, "ТП к Генератору / Радиовышке", function() tpToModel(workspace:FindFirstChild("Generator") or workspace:FindFirstChild("RadioTower")) end)
elseif PID == 140260816701736 then
	local p = newPage("Ночь 3")
	addSection(p, "ЛАГЕРЬ")
	addToggle(p, "Авто-уворот от прыжка", function(s) autoDodgeN3 = s end)
	addToggle(p, "Авто-прятки под кровать", function(s) autoHideN3 = s end)
	addToggle(p, "Экономный авто-выстрел", function(s) autoShootN3 = s end)
	addAction(p, "ТП в безопасную кабину", function()
		local c = workspace:FindFirstChild("Cabins")
		if c then for _, cab in ipairs(c:GetChildren()) do local u = cab:FindFirstChild("Unsafe"); if not u or u.Value == false then tpToModel(cab:FindFirstChild("Floor") or cab) return end end end
	end)
elseif PID == 14908286297 then
	local p = newPage("Payback")
	addSection(p, "PAYBACK")
	addToggle(p, "Авто-лампа, будильник и шкаф", function(s) autoPaybackRoom = s end)
	addToggle(p, "Авто-кровать и QTE", function(s) autoPaybackBed = s; if not s then releaseHeldKey() end end)
elseif PID == 124095328182831 then
	local p = newPage("Mansion")
	addSection(p, "MANSION")
	addAction(p, "ТП к Батарейкам / Вазу", function() tpToModel(workspace:FindFirstChild("BatteryCrate") or workspace:FindFirstChild("CandyBowl")) end)
	addAction(p, "ТП в Шкаф / Кровать", function() tpToModel(workspace:FindFirstChild("Closet") or workspace:FindFirstChild("Bed")) end)
elseif PID == 100255403764514 then
	local p = newPage("Бункер")
	addSection(p, "БУНКЕР")
	addToggle(p, "Авто-прочистка вентиляции", function(s) autoBunkerVent = s end)
	addAction(p, "ТП к Генератору / Вентиляции", function() tpToModel(workspace:FindFirstChild("Generator") or workspace:FindFirstChild("Ventilation")) end)
	addAction(p, "ТП к финальному Радио", function() tpToModel(workspace:FindFirstChild("Radio")) end)
end

--==================== Окно ====================
local minimized = false
bind(MinBtn.MouseButton1Click, function()
	minimized = not minimized
	Body.Visible = not minimized
	Main.Size = UDim2.fromOffset(W, minimized and HEAD or H)
	MinBtn.Text = minimized and "+" or "—"
end)

local drag, dIn, dStart, dragAbs
bind(Title.InputBegan, function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
		drag = true dStart = i.Position dragAbs = Main.AbsolutePosition
	end
end)
bind(Title.InputChanged, function(i) if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then dIn = i end end)
bind(UIS.InputChanged, function(i)
	if not drag or i ~= dIn then return end
	local vp, sz = workspace.CurrentCamera.ViewportSize, Main.AbsoluteSize
	local d = i.Position - dStart
	Main.Position = UDim2.fromOffset(
		math.clamp(dragAbs.X + d.X, 0, math.max(0, vp.X - sz.X)),
		math.clamp(dragAbs.Y + d.Y, 0, math.max(0, vp.Y - sz.Y))
	)
end)
bind(UIS.InputEnded, function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then drag = false end
end)

--==================== Цикл ====================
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
	if memObj and memObj.Value ~= "" then objLbl.Text = "Цель: " .. tostring(memObj.Value)
	elseif PID == 14908286297 then
		local sc = workspace:FindFirstChild("StarterCharacter")
		local san = sc and sc:FindFirstChild("Sanity")
		local lmp = workspace:FindFirstChild("Lamp")
		local ht = lmp and lmp:FindFirstChild("Heat")
		objLbl.Text = string.format("Рассудок: %d%% | Нагрев: %.1f/10", math.floor((san and san.Value or 100)), (ht and ht.Value or 0))
	elseif PID == 124095328182831 then
		local dm = workspace:FindFirstChild("DoorMonster")
		local pr = dm and dm:FindFirstChild("Progress")
		objLbl.Text = (pr and pr.Value > 0) and "ДВЕРЬ: ПЕСТ ЗА ДВЕРЬЮ" or "Дверь: чисто"
	end

	local root = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
	if root then
		for _, it in ipairs(espItems) do
			if it.txt and it.part and it.part.Parent then
				it.txt.Text = string.format("%s [%dm]", it.base, math.floor((it.part.Position - root.Position).Magnitude))
			end
		end
	end

	scanT += dt; if scanT < 1.1 then return end; scanT = 0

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
		local cabs = workspace:FindFirstChild("Cabs")
		local cabs2 = workspace:FindFirstChild("Cabins")
		if cabs2 then
			for _, cab in ipairs(cabs2:GetChildren()) do
				local u = cab:FindFirstChild("Unsafe")
				local bad = (u and u.Value == true) or cab:FindFirstChild("BrokenFusebox")
				markTarget(cab, "objects", bad and "КАБИНА (ОПАСНО)" or "КАБИНА (БЕЗОПАСНО)", bad and Color3.fromRGB(255, 65, 65) or Color3.fromRGB(70, 255, 130))
			end
		end
	end
end)
