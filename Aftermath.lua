--[[ AFTERMATH — ESP, авто-починка, анти-инфекция ]]
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")
local LP = Players.LocalPlayer

local C = {
	espPlayers = true,
	espGens = true,
	autoRepair = false,
	antivirus = true,
	showDist = true,
	repairRange = 28,
}
local hl = {}

local function addStat(k, v)
	local f = getgenv().CoolHub_AddStat
	if f then pcall(f, k, v) end
end
local function setMax(k, v)
	local f = getgenv().CoolHub_SetMax
	if f then pcall(f, k, v) end
end

--==================== Поиск объектов ====================
local function isGen(o)
	if not o:IsA("Model") and not o:IsA("BasePart") then return false end
	if o:GetAttribute("IsBroken") ~= nil then return true end
	if o:GetAttribute("RepairPipe") ~= nil then return true end
	if o:FindFirstChild("RepairPipe") or o:FindFirstChild("Pipes") or o:FindFirstChild("RepairGenerator") then return true end
	local n = string.lower(o.Name)
	return string.find(n, "generator", 1, true) ~= nil or string.find(n, "генератор", 1, true) ~= nil
end

local function isBroken(o)
	local a = o:GetAttribute("IsBroken")
	if a ~= nil then return a == true end
	local r = o:GetAttribute("RepairPipe")
	if r ~= nil then return r == true end
	return true
end

local function rootOf(o)
	if o:IsA("BasePart") then return o end
	return o:FindFirstChild("HumanoidRootPart") or o.PrimaryPart or o:FindFirstChildWhichIsA("BasePart", true)
end

local function genList()
	local out = {}
	for _, d in ipairs(workspace:GetDescendants()) do
		if isGen(d) then table.insert(out, d) end
	end
	return out
end

--==================== ESP ====================
local function makeHL(o, color, text)
	local r = rootOf(o)
	if not r then return end
	if hl[o] then return end
	local h = Instance.new("Highlight")
	h.FillColor = color
	h.FillTransparency = 0.55
	h.OutlineColor = color
	h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	h.Adornee = o
	h.Parent = o

	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.new(0, 130, 0, 26)
	bb.StudsOffset = Vector3.new(0, 2.2, 0)
	bb.AlwaysOnTop = true
	bb.Name = "CoolHubESP"
	local t = Instance.new("TextLabel", bb)
	t.BackgroundTransparency = 1
	t.Size = UDim2.new(1, 0, 1, 0)
	t.Font = Enum.Font.GothamBold
	t.TextSize = 10
	t.TextColor3 = color
	t.TextStrokeTransparency = 0.5
	t.Text = text or o.Name
	bb.Parent = r

	hl[o] = { h = h, bb = bb }
end

local function removeHL(o)
	local d = hl[o]
	if d then
		pcall(function() d.h:Destroy() end)
		pcall(function() d.bb:Destroy() end)
		hl[o] = nil
	end
end

local function clearAll()
	for o in pairs(hl) do removeHL(o) end
end

--==================== Починка ====================
local function repair(o)
	local done = false
	local r = rootOf(o)
	if not r then return false end
	for _, d in ipairs(o:GetDescendants()) do
		if d:IsA("ProximityPrompt") then
			pcall(function()
				local old = d.HoldDuration
				d.HoldDuration = 0
				if fireproximityprompt then
					fireproximityprompt(d)
				else
					d:InputHoldBegin(); d:InputHoldEnd()
				end
				d.HoldDuration = old
			end)
			done = true
		elseif d:IsA("ClickDetector") then
			pcall(function()
				if fireclickdetector then fireclickdetector(d) else d:FireServer() end
			end)
			done = true
		end
	end
	if not done then
		pcall(function()
			local re = o:FindFirstChild("RepairPipe") or o:FindFirstChild("RepairGenerator")
			if re and re:IsA("RemoteEvent") then re:FireServer() end
		end)
	end
	if done then addStat("repairs", 1); addStat("genRepairs", 1) end
	return done
end

--==================== ГУИ (стиль SFOTH) ====================
local guiParent = (type(gethui) == "function" and gethui()) or CoreGui
if not pcall(function() return guiParent.Name end) then guiParent = LP:WaitForChild("PlayerGui") end
local old = guiParent:FindFirstChild("AftermathHub")
if old then old:Destroy() end

local SG = Instance.new("ScreenGui")
SG.Name = "AftermathHub"
SG.ResetOnSpawn = false
SG.DisplayOrder = 9000
SG.Parent = guiParent

local W, H, HEAD, NAV = 340, 320, 34, 92
local BG, SURF, SURF2, LINE, TXT, DIM = Color3.fromRGB(13,13,13), Color3.fromRGB(20,20,20), Color3.fromRGB(26,26,26), Color3.fromRGB(52,52,52), Color3.fromRGB(238,238,238), Color3.fromRGB(140,140,140)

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

local M = mk("Frame", { Size = UDim2.fromOffset(W, H), Position = UDim2.fromOffset(20, 80), BackgroundColor3 = BG, Active = true, ZIndex = 50 }, SG, 12, Color3.fromRGB(245,245,245), 1.5)
local ui = Instance.new("UIScale", M)
local function rescale()
	local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(400, 600)
	ui.Scale = math.clamp(math.min(vp.X / 380, vp.Y / 400), 0.72, 1)
end
rescale()

local Head = mk("Frame", { Size = UDim2.new(1, 0, 0, HEAD), BackgroundColor3 = SURF, BorderSizePixel = 0, ZIndex = 51 }, M, 12)
mk("Frame", { Size = UDim2.new(1, 0, 0, 12), Position = UDim2.new(0, 0, 0, HEAD - 12), BackgroundColor3 = SURF, BorderSizePixel = 0, ZIndex = 51 }, Head, 0)
mk("TextLabel", { Size = UDim2.new(1, -84, 1, 0), Position = UDim2.fromOffset(12, 0), BackgroundTransparency = 1, Text = "COOLHUB // AFTERMATH", Font = Enum.Font.GothamBlack, TextSize = 11, TextColor3 = Color3.new(1,1,1), TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 52 }, Head)

local MinBtn = mk("TextButton", { Size = UDim2.fromOffset(24, 24), Position = UDim2.new(1, -56, 0, 5), Text = "—", Font = Enum.Font.GothamBold, TextSize = 12, BackgroundColor3 = SURF2, TextColor3 = Color3.new(1,1,1), AutoButtonColor = false, ZIndex = 52 }, Head, 6)
local Close = mk("TextButton", { Size = UDim2.fromOffset(24, 24), Position = UDim2.new(1, -28, 0, 5), Text = "X", Font = Enum.Font.GothamBlack, TextSize = 12, BackgroundColor3 = Color3.fromRGB(245,245,245), TextColor3 = Color3.fromRGB(12,12,12), AutoButtonColor = false, ZIndex = 52 }, Head, 6)

local Body = mk("Frame", { Size = UDim2.new(1, 0, 1, -HEAD), Position = UDim2.fromOffset(0, HEAD), BackgroundTransparency = 1, ZIndex = 51 }, M)
local Nav = mk("Frame", { Size = UDim2.fromOffset(NAV, 1), Position = UDim2.new(0, 8, 0, 8), BackgroundTransparency = 1, ZIndex = 52 }, Body)
Nav.Size = UDim2.new(0, NAV, 1, -16)

local status = mk("TextLabel", { Size = UDim2.new(1, 0, 0, 22), BackgroundColor3 = SURF, TextColor3 = Color3.fromRGB(255,215,70), Font = Enum.Font.GothamBold, TextSize = 9.5, TextWrapped = true, TextTruncate = Enum.TextTruncate.AtEnd, Text = "Статус: готов", ZIndex = 52 }, Nav, 6)
local navLay = Instance.new("UIListLayout", Nav)
navLay.Padding = UDim.new(0, 5)
navLay.SortOrder = Enum.SortOrder.LayoutOrder
status.LayoutOrder = 1

local Pages = mk("Frame", { Size = UDim2.new(1, -NAV - 22, 1, -16), Position = UDim2.new(0, NAV + 14, 0, 8), BackgroundTransparency = 1, ZIndex = 52 }, Body)

local pageList = {}
local navBtns = {}

local function newPage(name)
	local sc = mk("ScrollingFrame", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = Color3.fromRGB(245,245,245), CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = #pageList == 0, ZIndex = 52 }, Pages)
	local lay = Instance.new("UIListLayout", sc)
	lay.Padding = UDim.new(0, 5)
	local pad = Instance.new("UIPadding", sc)
	pad.PaddingBottom = UDim.new(0, 8)
	table.insert(pageList, sc)

	local i = #pageList
	local nb = mk("TextButton", { Size = UDim2.new(1, 0, 0, 26), LayoutOrder = i + 1, Text = name, Font = Enum.Font.GothamBold, TextSize = 9.5, BackgroundColor3 = SURF, TextColor3 = DIM, AutoButtonColor = false, ZIndex = 53 }, Nav, 6, Color3.fromRGB(45,45,45), 1)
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
	mk("TextLabel", { Size = UDim2.new(1, 0, 0, 16), BackgroundTransparency = 1, Text = text, TextColor3 = DIM, Font = Enum.Font.GothamBlack, TextSize = 9, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 53 }, page)
end

local function addToggle(page, label, key, cb)
	local btn = mk("TextButton", { Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = SURF, TextColor3 = Color3.fromRGB(225,225,225), Font = Enum.Font.GothamBold, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = label .. ": ВЫКЛ", AutoButtonColor = false, ZIndex = 53 }, page, 8, Color3.fromRGB(50,50,50), 1)
	mk("UIPadding", btn).PaddingLeft = UDim.new(0, 10)
	local function paint()
		local on = C[key]
		btn.BackgroundColor3 = on and Color3.fromRGB(245,245,245) or SURF
		btn.TextColor3 = on and Color3.fromRGB(12,12,12) or Color3.fromRGB(225,225,225)
		btn:FindFirstChildOfClass("UIStroke").Color = on and Color3.new(1,1,1) or Color3.fromRGB(50,50,50)
		btn.Text = label .. (on and ": ВКЛ" or ": ВЫКЛ")
	end
	paint()
	btn.MouseButton1Click:Connect(function()
		C[key] = not C[key]
		press(btn)
		paint()
		if cb then cb(C[key]) end
	end)
end

local function addAction(page, label, cb)
	local btn = mk("TextButton", { Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = SURF2, TextColor3 = Color3.fromRGB(240,240,240), Font = Enum.Font.GothamSemibold, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = label, AutoButtonColor = false, ZIndex = 53 }, page, 8, Color3.fromRGB(58,58,58), 1)
	mk("UIPadding", btn).PaddingLeft = UDim.new(0, 10)
	btn.MouseButton1Click:Connect(function()
		press(btn)
		tw(btn, 0.1, { BackgroundColor3 = Color3.fromRGB(70,70,70) })
		task.delay(0.14, function() if btn.Parent then tw(btn, 0.16, { BackgroundColor3 = SURF2 }) end end)
		cb(btn)
	end)
end

--==================== Страницы ====================
local pMain = newPage("Основное")
addSection(pMain, "ESP")
addToggle(pMain, "ESP игроков", "espPlayers")
addToggle(pMain, "ESP генераторов", "espGens")
addToggle(pMain, "Показывать дистанцию", "showDist")

local pAuto = newPage("Авто")
addSection(pAuto, "АВТОМАТИКА")
addToggle(pAuto, "Авто-починка рядом", "autoRepair")
addToggle(pAuto, "Анти-инфекция", "antivirus")

local pAct = newPage("Действия")
addSection(pAct, "ГЕНЕРАТОРЫ")
addAction(pAct, "Починить всё рядом", function(btn)
	local ch = LP.Character
	local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
	if not hrp then return end
	local n = 0
	for _, g in ipairs(genList()) do
		local r = rootOf(g)
		if r and (r.Position - hrp.Position).Magnitude <= C.repairRange and isBroken(g) then
			if repair(g) then n += 1 end
		end
	end
	status.Text = "Починено: " .. n
end)
addAction(pAct, "Телепорт к ближайшему генератору", function()
	local ch = LP.Character
	local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
	if not hrp then return end
	local best, bd
	for _, g in ipairs(genList()) do
		local r = rootOf(g)
		if r and isBroken(g) then
			local d = (r.Position - hrp.Position).Magnitude
			if not bd or d < bd then best, bd = r, d end
		end
	end
	if best then
		hrp.CFrame = best.CFrame * CFrame.new(0, 4, 0)
		status.Text = "ТП к генератору"
	else
		status.Text = "Генератор не найден"
	end
end)
addAction(pAct, "Убрать ESP", function() clearAll(); status.Text = "ESP очищен" end)

--==================== Окно ====================
local minimized = false
local function setMin(v)
	minimized = v
	Body.Visible = not v
	M.Size = UDim2.fromOffset(W, v and HEAD or H)
	MinBtn.Text = v and "+" or "—"
end
MinBtn.MouseButton1Click:Connect(function() press(MinBtn); setMin(not minimized) end)
Close.MouseButton1Click:Connect(function() press(Close); SG:Destroy() end)

local drag, dIn, dStart, dragAbs
Head.InputBegan:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
		drag, dStart, dragAbs = true, i.Position, M.AbsolutePosition
	end
end)
Head.InputChanged:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then dIn = i end
end)
UserInputService.InputChanged:Connect(function(i)
	if not drag or i ~= dIn then return end
	local vp, sz = workspace.CurrentCamera.ViewportSize, M.AbsoluteSize
	local d = i.Position - dStart
	M.Position = UDim2.fromOffset(
		math.clamp(dragAbs.X + d.X, 0, math.max(0, vp.X - sz.X)),
		math.clamp(dragAbs.Y + d.Y, 0, math.max(0, vp.Y - sz.Y))
	)
end)
UserInputService.InputEnded:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then drag = false end
end)

local hidden = false
UserInputService.InputBegan:Connect(function(i, gp)
	if gp then return end
	if i.KeyCode == Enum.KeyCode.RightShift then
		hidden = not hidden
		M.Visible = not hidden
	end
end)

--==================== Логика ====================
local function nearestGen()
	local ch = LP.Character
	local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
	if not hrp then return nil end
	local best, bd
	for _, g in ipairs(genList()) do
		local r = rootOf(g)
		if r and isBroken(g) then
			local d = (r.Position - hrp.Position).Magnitude
			if not bd or d < bd then best, bd = g, d end
		end
	end
	return best, bd
end

local function syncPlayers()
	if not C.espPlayers then
		for _, p in ipairs(Players:GetPlayers()) do if p ~= LP and hl[p] then removeHL(p) end end
		return
	end
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LP and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
			makeHL(p.Character, Color3.fromRGB(255,90,90), p.Name)
		end
	end
end

local function syncGens()
	local list = genList()
	if C.espGens then
		for _, g in ipairs(list) do
			local broken = isBroken(g)
			makeHL(g, broken and Color3.fromRGB(255,190,60) or Color3.fromRGB(110,220,140), broken and "СЛОМАН" or "ОК")
		end
	else
		for _, g in ipairs(list) do if hl[g] then removeHL(g) end end
	end
end

local function distanceLoop()
	local ch = LP.Character
	local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
	if not hrp then return end
	for o, d in pairs(hl) do
		local r = rootOf(o)
		if r and d.bb then
			local dist = math.floor((r.Position - hrp.Position).Magnitude)
			if C.showDist and dist < 500 then
				d.bb.Enabled = true
				local lbl = d.bb:FindFirstChildOfClass("TextLabel")
				if lbl then lbl.Text = tostring(dist) .. "м" end
			else
				d.bb.Enabled = false
			end
		end
	end
end

local lastInfected = false
local function antivirusCheck()
	if not C.antivirus then return end
	local ch = LP.Character
	if not ch then return end
	local infected = ch:GetAttribute("Infected") == true
		or ch:GetAttribute("IsInfected") == true
		or (ch:FindFirstChild("Infected") ~= nil)
		or (ch:FindFirstChild("Virus") ~= nil)
	if infected ~= lastInfected then
		lastInfected = infected
		if infected then
			status.Text = "Ты заражён!"
			for _, d in ipairs(ch:GetDescendants()) do
				if d:IsA("ProximityPrompt") or d:IsA("ClickDetector") then
					pcall(function()
						if fireproximityprompt then fireproximityprompt(d) else fireclickdetector(d) end
					end)
				end
			end
		else
			status.Text = "Чисто"
		end
	end
end

task.spawn(function()
	while SG.Parent do
		pcall(syncPlayers)
		pcall(syncGens)
		pcall(distanceLoop)
		pcall(antivirusCheck)
		if C.autoRepair then
			local ch = LP.Character
			local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
			if hrp then
				for _, g in ipairs(genList()) do
					local r = rootOf(g)
					if r and isBroken(g) and (r.Position - hrp.Position).Magnitude <= 14 then
						pcall(repair, g)
						break
					end
				end
			end
		end
		task.wait(1)
	end
end)

status.Text = "Загружено • " .. tostring(#genList()) .. " ген."
