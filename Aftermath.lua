--[[ AFTERMATH — ESP, авто-починка, анти-инфекция ]]
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")
local LP = Players.LocalPlayer

local C = { espPlayers = true, espGens = true, autoRepair = false, antivirus = true, showDist = true, repairRange = 28 }
local hl = {}

local function addStat(k, v)
	local f = getgenv().CoolHub_AddStat
	if f then pcall(f, k, v) end
end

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

local function makeHL(o, color, text)
	local r = rootOf(o)
	if not r or hl[o] then return end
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

local function repair(o)
	local done = false
	if not rootOf(o) then return false end
	for _, d in ipairs(o:GetDescendants()) do
		if d:IsA("ProximityPrompt") then
			pcall(function()
				local old = d.HoldDuration
				d.HoldDuration = 0
				if fireproximityprompt then fireproximityprompt(d) else d:InputHoldBegin(); d:InputHoldEnd() end
				d.HoldDuration = old
			end)
			done = true
		elseif d:IsA("ClickDetector") then
			pcall(function() if fireclickdetector then fireclickdetector(d) else d:FireServer() end end)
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

--==================== ГУИ ====================
local guiParent = (type(gethui) == "function" and gethui()) or CoreGui
if not pcall(function() return guiParent.Name end) then guiParent = LP:WaitForChild("PlayerGui") end
if guiParent:FindFirstChild("AftermathHub") then guiParent.AftermathHub:Destroy() end

local SG = Instance.new("ScreenGui", guiParent)
SG.Name = "AftermathHub"
SG.ResetOnSpawn = false
SG.DisplayOrder = 9000

local TOP_INSET, BOTTOM_GAP, WW, HH = 34, 96, 470, 300
local conns = {}
local function bind(sig, fn)
	local c = sig:Connect(fn)
	table.insert(conns, c)
	return c
end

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
bind(UserInputService.InputChanged, function(i)
	if not drag or i ~= dIn then return end
	local d = i.Position - dStart
	local x, y = clampPos(dragAbs.X + d.X, dragAbs.Y + d.Y)
	M.Position = UDim2.fromOffset(x, y)
end)
bind(UserInputService.InputEnded, function(i)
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
T.Text = "COOLHUB // AFTERMATH" T.TextColor3 = Color3.new(1, 1, 1) T.BackgroundTransparency = 1
T.TextXAlignment = Enum.TextXAlignment.Left T.Font = Enum.Font.GothamBlack T.TextSize = 14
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
	for j = 1, 3 do
		pgs[j].Visible = (j == idx)
		tabs[j].BackgroundColor3 = (j == idx) and Color3.fromRGB(245, 245, 245) or Color3.fromRGB(24, 24, 24)
		tabs[j].TextColor3 = (j == idx) and Color3.fromRGB(10, 10, 10) or Color3.fromRGB(215, 215, 215)
	end
end

for i, n in ipairs({ "Основное", "Авто", "Действия" }) do
	local tb = Instance.new("TextButton", Side) tb.Size = UDim2.new(1, 0, 0, 32) tb.Text = n tb.Font = Enum.Font.GothamBold tb.TextSize = 11
	Instance.new("UICorner", tb).CornerRadius = UDim.new(0, 7) tabs[i] = tb
	local sc = Instance.new("ScrollingFrame", Cont) sc.Size = UDim2.new(1, 0, 1, 0) sc.BackgroundTransparency = 1 sc.BorderSizePixel = 0
	sc.ScrollBarThickness = 3 sc.ScrollBarImageColor3 = Color3.fromRGB(245, 245, 245) sc.AutomaticCanvasSize = Enum.AutomaticSize.Y sc.CanvasSize = UDim2.new(0, 0, 0, 0)
	Instance.new("UIListLayout", sc).Padding = UDim.new(0, 5) Instance.new("UIPadding", sc).PaddingRight = UDim.new(0, 6)
	pgs[i] = sc bind(tb.MouseButton1Click, function() switch(i) end)
end
switch(1)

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

local bP = btn(pgs[1], "ESP игроков: ON", true)
local bG = btn(pgs[1], "ESP генераторов: ON", true)
local bD = btn(pgs[1], "Показывать дистанцию: ON", true)
local bA = btn(pgs[2], "Авто-починка рядом: OFF", false)
local bV = btn(pgs[2], "Анти-инфекция: ON", true)
local bR = btn(pgs[2], "Дистанция починки: 28", false)

bind(bP.MouseButton1Click, function() C.espPlayers = not C.espPlayers tog(bP, C.espPlayers, "ESP игроков") end)
bind(bG.MouseButton1Click, function() C.espGens = not C.espGens tog(bG, C.espGens, "ESP генераторов") end)
bind(bD.MouseButton1Click, function() C.showDist = not C.showDist tog(bD, C.showDist, "Показывать дистанцию") end)
bind(bA.MouseButton1Click, function() C.autoRepair = not C.autoRepair tog(bA, C.autoRepair, "Авто-починка рядом") end)
bind(bV.MouseButton1Click, function() C.antivirus = not C.antivirus tog(bV, C.antivirus, "Анти-инфекция") end)
bind(bR.MouseButton1Click, function()
	local seq = { 14, 28, 50, 90 }
	local idx = 1
	for i, v in ipairs(seq) do if v == C.repairRange then idx = i break end end
	C.repairRange = seq[idx % #seq + 1]
	bR.Text = "Дистанция починки: " .. C.repairRange
end)

section(pgs[3], "ГЕНЕРАТОРЫ")
local bFix = btn(pgs[3], "Починить всё рядом", true)
local bTp = btn(pgs[3], "Телепорт к ближайшему генератору", false)
local bClr = btn(pgs[3], "Убрать ESP", false)

bind(bFix.MouseButton1Click, function()
	local ch = LP.Character local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
	if not hrp then return end
	local n = 0
	for _, g in ipairs(genList()) do
		local r = rootOf(g)
		if r and (r.Position - hrp.Position).Magnitude <= C.repairRange and isBroken(g) then
			if repair(g) then n = n + 1 end
		end
	end
	status.Text = "Починено: " .. n
end)

bind(bTp.MouseButton1Click, function()
	local ch = LP.Character local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
	if not hrp then return end
	local best, bd
	for _, g in ipairs(genList()) do
		local r = rootOf(g)
		if r and isBroken(g) then
			local d = (r.Position - hrp.Position).Magnitude
			if not bd or d < bd then best, bd = r, d end
		end
	end
	if best then hrp.CFrame = best.CFrame * CFrame.new(0, 4, 0) status.Text = "ТП к генератору" else status.Text = "Генератор не найден" end
end)

bind(bClr.MouseButton1Click, function()
	for o in pairs(hl) do removeHL(o) end
	status.Text = "ESP очищен"
end)

--==================== Логика ====================
local function syncPlayers()
	if not C.espPlayers then
		for _, p in ipairs(Players:GetPlayers()) do if p ~= LP and hl[p] then removeHL(p) end end
		return
	end
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LP and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
			makeHL(p.Character, Color3.fromRGB(255, 90, 90), p.Name)
		end
	end
end

local function syncGens()
	local list = genList()
	if C.espGens then
		for _, g in ipairs(list) do
			local b = isBroken(g)
			makeHL(g, b and Color3.fromRGB(255, 190, 60) or Color3.fromRGB(110, 220, 140), b and "СЛОМАН" or "ОК")
		end
	else
		for _, g in ipairs(list) do if hl[g] then removeHL(g) end end
	end
end

local function distanceLoop()
	local ch = LP.Character local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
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

local lastInf = false
local function antivirus()
	if not C.antivirus then return end
	local ch = LP.Character
	if not ch then return end
	local inf = ch:GetAttribute("Infected") == true or ch:GetAttribute("IsInfected") == true or ch:FindFirstChild("Infected") ~= nil or ch:FindFirstChild("Virus") ~= nil
	if inf ~= lastInf then
		lastInf = inf
		if inf then
			status.Text = "Ты заражён!"
			for _, d in ipairs(ch:GetDescendants()) do
				if d:IsA("ProximityPrompt") or d:IsA("ClickDetector") then
					pcall(function() if fireproximityprompt then fireproximityprompt(d) else fireclickdetector(d) end end)
				end
			end
		else
			status.Text = "Чисто"
		end
	end
end

task.spawn(function()
	while SG.Parent do
		pcall(syncPlayers) pcall(syncGens) pcall(distanceLoop) pcall(antivirus)
		if C.autoRepair then
			local ch = LP.Character local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
			if hrp then
				for _, g in ipairs(genList()) do
					local r = rootOf(g)
					if r and isBroken(g) and (r.Position - hrp.Position).Magnitude <= 14 then pcall(repair, g) break end
				end
			end
		end
		task.wait(1)
	end
end)

bind(CB.MouseButton1Click, function()
	for _, c in ipairs(conns) do if c.Connected then pcall(function() c:Disconnect() end) end end
	SG:Destroy()
end)

local hidden = false
bind(UserInputService.InputBegan, function(i, gp)
	if gp then return end
	if i.KeyCode == Enum.KeyCode.RightShift then hidden = not hidden M.Visible = not hidden end
end)

status.Text = "Загружено • " .. tostring(#genList()) .. " ген."
