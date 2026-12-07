--[[ AFTERMATH — ESP, авто-починка, анти-инфекция ]]
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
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

--==================== ГУИ ====================
local old = (gethui and gethui() or game:GetService("CoreGui")):FindFirstChild("AftermathHub")
if old then old:Destroy() end

local SG = Instance.new("ScreenGui")
SG.Name = "AftermathHub"
SG.ResetOnSpawn = false
SG.DisplayOrder = 9000
SG.Parent = gethui and gethui() or game:GetService("CoreGui")

local function mk(cls, props, parent, rad, col)
	local o = Instance.new(cls)
	for k, v in pairs(props or {}) do o[k] = v end
	if rad then Instance.new("UICorner", o).CornerRadius = UDim.new(0, rad) end
	if col then
		local s = Instance.new("UIStroke", o)
		s.Color, s.Thickness, s.ApplyStrokeMode = col, 1, Enum.ApplyStrokeMode.Border
	end
	if parent then o.Parent = parent end
	return o
end

local M = mk("Frame", { Size = UDim2.fromOffset(238, 292), Position = UDim2.fromOffset(20, 90), BackgroundColor3 = Color3.fromRGB(12,12,12), ZIndex = 50 }, SG, 10)
local ui = Instance.new("UIScale", M)
local function rescale()
	local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(400, 600)
	ui.Scale = math.clamp(math.min(vp.X / 400, vp.Y / 520), 0.7, 1)
end
rescale()

mk("Frame", { Size = UDim2.new(1, 0, 0, 26), BackgroundColor3 = Color3.fromRGB(18,18,18), ZIndex = 51 }, M, 0)
mk("TextLabel", { Size = UDim2.new(1, -60, 1, 0), Position = UDim2.new(0, 8, 0, 0), BackgroundTransparency = 1, Text = "AFTERMATH", Font = Enum.Font.GothamBlack, TextSize = 12, TextColor3 = Color3.fromRGB(120,235,140), TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 52 }, M)
local minB = mk("TextButton", { Size = UDim2.fromOffset(22, 22), Position = UDim2.new(1, -24, 0, 2), Text = "—", Font = Enum.Font.GothamBold, TextSize = 12, BackgroundColor3 = Color3.fromRGB(28,28,28), TextColor3 = Color3.new(1,1,1), AutoButtonColor = false, ZIndex = 52 }, M, 5)

local list = mk("ScrollingFrame", { Size = UDim2.new(1, -12, 0, 148), Position = UDim2.new(0, 6, 0, 32), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2, CanvasSize = UDim2.new(0,0,0,0), ZIndex = 51 }, M)
local lay = Instance.new("UIListLayout", list)
lay.Padding = UDim.new(0, 5)
local function updCanvas() list.CanvasSize = UDim2.new(0, 0, 0, lay.AbsoluteContentSize.Y + 6) end
lay:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(updCanvas)

local function toggle(label, key)
	local row = mk("TextButton", { Size = UDim2.new(1, 0, 0, 26), BackgroundColor3 = Color3.fromRGB(20,20,20), AutoButtonColor = false, Text = "", ZIndex = 52 }, list, 6)
	local l = mk("TextLabel", { Size = UDim2.new(1, -46, 1, 0), Position = UDim2.new(0, 8, 0, 0), BackgroundTransparency = 1, Text = label, Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = Color3.fromRGB(200,200,200), TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 53 }, row)
	local box = mk("Frame", { Size = UDim2.fromOffset(30, 16), Position = UDim2.new(1, -38, 0.5, -8), BackgroundColor3 = Color3.fromRGB(40,40,40), ZIndex = 53 }, row, 8)
	local dot = mk("Frame", { Size = UDim2.fromOffset(12, 12), Position = UDim2.fromOffset(2, 2), BackgroundColor3 = Color3.fromRGB(90,90,90), ZIndex = 54 }, box, 6)
	local function paint()
		local on = C[key]
		dot.BackgroundColor3 = on and Color3.fromRGB(120,235,140) or Color3.fromRGB(90,90,90)
		TweenService:Create(dot, TweenInfo.new(0.15), { Position = on and UDim2.fromOffset(16, 2) or UDim2.fromOffset(2, 2) }):Play()
		l.TextColor3 = on and Color3.new(1,1,1) or Color3.fromRGB(150,150,150)
	end
	paint()
	row.MouseButton1Click:Connect(function() C[key] = not C[key]; paint() end)
end

toggle("ESP игроков", "espPlayers")
toggle("ESP генераторов", "espGens")
toggle("Авто-починка", "autoRepair")
toggle("Анти-инфекция", "antivirus")
toggle("Показывать дистанцию", "showDist")

local info = mk("TextLabel", { Size = UDim2.new(1, -12, 0, 18), Position = UDim2.new(0, 6, 0, 184), BackgroundTransparency = 1, Text = "", Font = Enum.Font.Gotham, TextSize = 9, TextColor3 = Color3.fromRGB(140,140,140), TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 51 }, M)

local repairBtn = mk("TextButton", { Size = UDim2.new(1, -12, 0, 26), Position = UDim2.new(0, 6, 0, 206), Text = "Починить всё рядом", Font = Enum.Font.GothamBold, TextSize = 10, BackgroundColor3 = Color3.fromRGB(30,60,36), TextColor3 = Color3.fromRGB(150,255,170), AutoButtonColor = false, ZIndex = 52 }, M, 6)
local tpBtn = mk("TextButton", { Size = UDim2.new(1, -12, 0, 26), Position = UDim2.new(0, 6, 0, 238), Text = "Телепорт к ближайшему генератору", Font = Enum.Font.GothamBold, TextSize = 10, BackgroundColor3 = Color3.fromRGB(24,24,30), TextColor3 = Color3.fromRGB(180,200,255), AutoButtonColor = false, ZIndex = 52 }, M, 6)
mk("TextLabel", { Size = UDim2.new(1, -12, 0, 16), Position = UDim2.new(0, 6, 1, -20), BackgroundTransparency = 1, Text = "RightShift — свернуть", Font = Enum.Font.Gotham, TextSize = 8, TextColor3 = Color3.fromRGB(90,90,90), TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 51 }, M)

-- драг
local drag, ds, sp
M.InputBegan:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
		if i.Position.Y - M.AbsolutePosition.Y > 26 then return end
		drag, ds, sp = true, i.Position, M.AbsolutePosition
	end
end)
UserInputService.InputChanged:Connect(function(i)
	if not drag then return end
	if i.UserInputType ~= Enum.UserInputType.MouseMovement and i.UserInputType ~= Enum.UserInputType.Touch then return end
	local d = i.Position - ds
	M.Position = UDim2.fromOffset(sp.X + d.X, sp.Y + d.Y)
end)
UserInputService.InputEnded:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then drag = false end
end)

local mini = false
minB.MouseButton1Click:Connect(function() mini = not mini; M.Visible = not mini end)
UserInputService.InputBegan:Connect(function(i, gp)
	if gp then return end
	if i.KeyCode == Enum.KeyCode.RightShift then mini = not mini; M.Visible = not mini end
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

repairBtn.MouseButton1Click:Connect(function()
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
	info.Text = "Починено: " .. n
end)

tpBtn.MouseButton1Click:Connect(function()
	local g = nearestGen()
	local ch = LP.Character
	local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
	local r = g and rootOf(g)
	if hrp and r then
		hrp.CFrame = r.CFrame * CFrame.new(0, 4, 0)
		info.Text = "ТП к генератору"
	else
		info.Text = "Генератор не найден"
	end
end)

-- ESP игроков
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

-- анти-инфекция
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
			info.Text = "Ты заражён!"
			for _, d in ipairs(ch:GetDescendants()) do
				if d:IsA("ProximityPrompt") or d:IsA("ClickDetector") then
					pcall(function()
						if fireproximityprompt then fireproximityprompt(d) else fireclickdetector(d) end
					end)
				end
			end
		else
			info.Text = "Чисто"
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

info.Text = "Загружено • " .. tostring(#genList()) .. " ген."
