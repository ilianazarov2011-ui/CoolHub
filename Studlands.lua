-- BUILD: 2026-12-10-10.13 · studlands-dark-panel
local P, CG, RS, Run, UIS = game:GetService("Players"), game:GetService("CoreGui"), game:GetService("ReplicatedStorage"), game:GetService("RunService"), game:GetService("UserInputService")
local SGui, Light = game:GetService("StarterGui"), game:GetService("Lighting")
local LP = P.LocalPlayer

local BUILD = "2026-12-10-10.13"
local VIM, VU
pcall(function() VIM = game:GetService("VirtualInputManager") end)
pcall(function() VU = game:GetService("VirtualUser") end)
if VU then pcall(function() VU:CaptureController() end) end

local function addHubStat(key, val, isMax)
	local fn = (type(getgenv) == "function" and getgenv().CoolHub_AddStat) or _G.CoolHub_AddStat
	if type(fn) == "function" then pcall(fn, key, val, isMax) end
end

local function notify(txt)
	pcall(function() SGui:SetCore("SendNotification", { Title = "Studlands", Text = tostring(txt), Duration = 3 }) end)
end

local function log(txt) print("[CoolHub] " .. tostring(txt)) end

local conns = {}
local function bind(sig, fn)
	local c = sig:Connect(fn)
	table.insert(conns, c)
	return c
end

local guiParent = (type(gethui) == "function" and gethui()) or CG
if not pcall(function() return guiParent.Name end) then guiParent = LP:WaitForChild("PlayerGui") end
if guiParent:FindFirstChild("CoolHub_Studlands_FE") then guiParent.CoolHub_Studlands_FE:Destroy() end

local SG = Instance.new("ScreenGui", guiParent)
SG.Name = "CoolHub_Studlands_FE"
SG.ResetOnSpawn = false
SG.IgnoreGuiInset = false

local TOP_INSET, BOTTOM_GAP = 34, 96

local M = Instance.new("Frame", SG)
M.Size = UDim2.new(0, 485, 0, 305)
M.AnchorPoint = Vector2.new(0, 0)
M.Position = UDim2.new(0.5, 0, 0.5, 0)
M.BackgroundColor3 = Color3.fromRGB(11, 11, 11)
Instance.new("UICorner", M).CornerRadius = UDim.new(0, 12)

local scObj = Instance.new("UIScale", M)

local function vpSize()
	local cam = workspace.CurrentCamera
	if cam then return cam.ViewportSize end
	return Vector2.new(1280, 720)
end

local function clampPos(x, y)
	local vp, sz = vpSize(), M.AbsoluteSize
	local minX, maxX = 8, math.max(8, vp.X - sz.X - 8)
	local minY, maxY = TOP_INSET, math.max(TOP_INSET, vp.Y - sz.Y - 8)
	return math.clamp(x, minX, maxX), math.clamp(y, minY, maxY)
end

local function reclamp()
	local p = M.AbsolutePosition
	local x, y = clampPos(p.X, p.Y)
	M.Position = UDim2.fromOffset(x, y)
end

local function computeScale()
	local vp = vpSize()
	local sx = (vp.X - 16) / 485
	local sy = (vp.Y - TOP_INSET - BOTTOM_GAP) / 305
	scObj.Scale = math.clamp(math.min(sx, sy), 0.55, 1)
	task.defer(function() if M.Parent then reclamp() end end)
end
computeScale()
if workspace.CurrentCamera then
	bind(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"), computeScale)
end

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

local T = Instance.new("TextLabel", H) T.Size = UDim2.new(1, -90, 1, 0) T.Position = UDim2.new(0, 14, 0, 0) T.Text = "COOLHUB // STUDLANDS"
T.TextColor3 = Color3.new(1, 1, 1) T.BackgroundTransparency = 1 T.TextXAlignment = Enum.TextXAlignment.Left T.Font = Enum.Font.GothamBlack T.TextSize = 14
local tPad = Instance.new("UIPadding", T) tPad.PaddingLeft = UDim.new(0, 4)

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
	for j = 1, #pgs do
		pgs[j].Visible = (j == idx)
		tabs[j].BackgroundColor3 = (j == idx) and Color3.fromRGB(245, 245, 245) or Color3.fromRGB(24, 24, 24)
		tabs[j].TextColor3 = (j == idx) and Color3.fromRGB(10, 10, 10) or Color3.fromRGB(215, 215, 215)
	end
end

for i, n in ipairs({ "ESP", "Фарм", "Бой", "Квесты", "Движение", "Телепорты" }) do
	local tb = Instance.new("TextButton", Side) tb.Size = UDim2.new(1, 0, 0, 32) tb.Text = n tb.Font = Enum.Font.GothamBold tb.TextSize = 11
	Instance.new("UICorner", tb).CornerRadius = UDim.new(0, 7) tabs[i] = tb
	local sc = Instance.new("ScrollingFrame", Cont) sc.Size = UDim2.new(1, 0, 1, 0) sc.BackgroundTransparency = 1 sc.BorderSizePixel = 0
	sc.ScrollBarThickness = 3 sc.ScrollBarImageColor3 = Color3.fromRGB(245, 245, 245) sc.AutomaticCanvasSize = Enum.AutomaticSize.Y sc.CanvasSize = UDim2.new(0, 0, 0, 0)
	Instance.new("UIListLayout", sc).Padding = UDim.new(0, 5) Instance.new("UIPadding", sc).PaddingRight = UDim.new(0, 6)
	pgs[i] = sc bind(tb.MouseButton1Click, function() switch(i) end)
end
switch(1)

local function btn(p, t, w)
	local b = Instance.new("TextButton", p) b.Size = UDim2.new(1, 0, 0, 30) b.Text = t b.Font = Enum.Font.GothamSemibold b.TextSize = 11
	b.BackgroundColor3 = w and Color3.fromRGB(245, 245, 245) or Color3.fromRGB(24, 24, 24) b.TextColor3 = w and Color3.fromRGB(10, 10, 10) or Color3.fromRGB(240, 240, 240)
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)
	local sb = Instance.new("UIStroke", b) sb.Color = w and Color3.new(1, 1, 1) or Color3.fromRGB(65, 65, 65) sb.Thickness = 1 return b
end
local function tog(b, s, t) b.Text = t .. (s and ": ON" or ": OFF") b.BackgroundColor3 = s and Color3.fromRGB(245, 245, 245) or Color3.fromRGB(24, 24, 24) b.TextColor3 = s and Color3.fromRGB(10, 10, 10) or Color3.fromRGB(240, 240, 240) end
local function head(p, t)
	local l = Instance.new("TextLabel", p) l.Size = UDim2.new(1, 0, 0, 18) l.BackgroundTransparency = 1 l.Text = t
	l.TextColor3 = Color3.fromRGB(200, 200, 200) l.Font = Enum.Font.GothamBlack l.TextSize = 10 l.TextXAlignment = Enum.TextXAlignment.Left return l
end

local st = {
	espPlayers = false, espEnemies = false, espRes = false, espChests = false, espNpcs = false, espWaypoints = false, rareAlerts = false,
	autoFarm = false, autoCoco = false, autoBones = false, chestOnly = false, autoEat = false, eatAt = 45, autoFish = false, autoReel = true,
	autoAttack = false, hitTp = false, useHitbox = true, noDummies = true, bestWeapon = false, radius = 40, cooldown = 0.35,
	autoQuest = false, autoDungeon = false,
	speed = 16, jump = 50, infJump = false, noclip = false,
}

local function toggle(p, t, key, cb)
	local b = btn(p, t .. ": OFF", false)
	bind(b.MouseButton1Click, function()
		st[key] = not st[key]
		tog(b, st[key], t)
		if cb then pcall(cb, st[key]) end
	end)
	return b
end

local function stepper(p, text, key, minv, maxv, stepv)
	head(p, text)
	local row = Instance.new("Frame", p)
	row.Size = UDim2.new(1, 0, 0, 32) row.BackgroundColor3 = Color3.fromRGB(24, 24, 24)
	Instance.new("UICorner", row).CornerRadius = UDim.new(0, 7)
	local rst = Instance.new("UIStroke", row) rst.Color = Color3.fromRGB(65, 65, 65) rst.Thickness = 1

	local bMin = Instance.new("TextButton", row)
	bMin.Size = UDim2.new(0, 44, 1, 0) bMin.Text = "-" .. tostring(stepv) bMin.Font = Enum.Font.GothamBlack bMin.TextSize = 11
	bMin.BackgroundColor3 = Color3.fromRGB(36, 36, 36) bMin.TextColor3 = Color3.new(1, 1, 1)
	Instance.new("UICorner", bMin).CornerRadius = UDim.new(0, 7)

	local box = Instance.new("TextBox", row)
	box.Size = UDim2.new(1, -90, 1, 0) box.Position = UDim2.new(0, 46, 0, 0) box.BackgroundTransparency = 1
	box.TextColor3 = Color3.fromRGB(245, 245, 245) box.Font = Enum.Font.GothamBold box.TextSize = 11
	box.Text = tostring(st[key]) box.PlaceholderText = tostring(minv) .. " - " .. tostring(maxv)

	local bPls = Instance.new("TextButton", row)
	bPls.Size = UDim2.new(0, 44, 1, 0) bPls.Position = UDim2.new(1, -44, 0, 0) bPls.Text = "+" .. tostring(stepv) bPls.Font = Enum.Font.GothamBlack bPls.TextSize = 11
	bPls.BackgroundColor3 = Color3.fromRGB(245, 245, 245) bPls.TextColor3 = Color3.fromRGB(10, 10, 10)
	Instance.new("UICorner", bPls).CornerRadius = UDim.new(0, 7)

	local function setv(v)
		st[key] = math.clamp(math.floor(tonumber(v) or st[key]), minv, maxv)
		box.Text = tostring(st[key])
	end
	bind(bMin.MouseButton1Click, function() setv(st[key] - stepv) end)
	bind(bPls.MouseButton1Click, function() setv(st[key] + stepv) end)
	bind(box.FocusLost, function() setv(box.Text) end)
	return row
end

-- ==== база ====
local function char() return LP.Character end
local function root()
	local c = char()
	return c and c:FindFirstChild("HumanoidRootPart")
end
local function hum()
	local c = char()
	return c and c:FindFirstChildOfClass("Humanoid")
end
local function dist(a)
	local r = root()
	if not r then return math.huge end
	return (r.Position - a).Magnitude
end
local function tp(pos)
	local r = root()
	if r then r.CFrame = CFrame.new(pos + Vector3.new(0, 3, 0)) end
end
local function firesig(sig, ...)
	if sig then pcall(firesignal, sig, ...) end
end
local function clickBtn(b)
	if not b then return end
	pcall(function() firesignal(b.MouseButton1Click) end)
	pcall(function() firesignal(b.MouseButton1Down) end)
	pcall(function() firesignal(b.MouseButton1Up) end)
end
local function bp() return LP:FindFirstChild("Backpack") end
local function findTool(pat)
	local c = char()
	local t = c and c:FindFirstChildOfClass("Tool")
	if t and t.Name:lower():find(pat:lower(), 1, true) then return t end
	local b = bp()
	if b then
		for _, i in ipairs(b:GetChildren()) do
			if i:IsA("Tool") and i.Name:lower():find(pat:lower(), 1, true) then return i end
		end
	end
	return nil
end
local function equip(tool)
	if not tool then return false end
	local h = hum()
	if h then return pcall(function() h:EquipTool(tool) end) end
	return false
end
local function isDummy(inst)
	local n = inst.Name:lower()
	if n:find("dummy") or n:find("манекен") then return true end
	if inst:GetAttribute("IsDummy") or inst:GetAttribute("Dummy") then return true end
	local p = inst.Parent
	if p and p.Name:lower():find("dummy") then return true end
	return false
end

-- ==== ESP ====
local espSet = {}
local function espRemove(part)
	local e = espSet[part]
	if e then
		pcall(function() e.h:Destroy() end)
		pcall(function() e.bb:Destroy() end)
		espSet[part] = nil
	end
end
local function espAdd(part, col, text)
	local e = espSet[part]
	if e then
		if e.col ~= col then
			e.col = col
			e.h.FillColor, e.h.OutlineColor = col, col
			if e.label then e.label.TextColor3 = col end
		end
		if text and e.label and e.label.Text ~= text then e.label.Text = text end
		return
	end
	local ok = pcall(function()
		local h = Instance.new("Highlight")
		h.FillColor, h.OutlineColor = col, col
		h.FillTransparency = 0.65
		h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		h.Parent = part
		local rec = { h = h, col = col }
		if text then
			local bb = Instance.new("BillboardGui")
			bb.Size = UDim2.new(0, 150, 0, 18)
			bb.StudsOffset = Vector3.new(0, 3.5, 0)
			bb.AlwaysOnTop = true
			bb.Parent = part
			local lbl = Instance.new("TextLabel", bb)
			lbl.Size = UDim2.new(1, 0, 1, 0)
			lbl.BackgroundTransparency = 1
			lbl.Font = Enum.Font.Code
			lbl.TextSize = 10
			lbl.TextColor3 = col
			lbl.TextStrokeTransparency = 0.4
			lbl.Text = text
			rec.bb, rec.label = bb, lbl
		end
		espSet[part] = rec
	end)
	if not ok then return end
end

-- ==== кэши ====
local enemyCache, resCache = {}, {}
local function areaEnemies()
	local out = {}
	local areas = workspace:FindFirstChild("Areas")
	if not areas then return out end
	for _, a in ipairs(areas:GetDescendants()) do
		if a.Parent and a.Parent.Name == "Enemies" and a:IsA("Model") then
			local h = a:FindFirstChildOfClass("Humanoid")
			if h and h.Health > 0 and a:FindFirstChild("HumanoidRootPart") and (not st.noDummies or not isDummy(a)) then
				table.insert(out, a)
			end
		end
	end
	return out
end
task.spawn(function()
	while SG.Parent do
		task.wait(0.5)
		if st.autoAttack or st.espEnemies or st.autoQuest then enemyCache = areaEnemies() end
	end
end)

local badRes = {}
local function resParts()
	local out = {}
	local spawns = workspace:FindFirstChild("ResourceSpawns")
	if not spawns then return out end
	for _, area in ipairs(spawns:GetChildren()) do
		for _, reg in ipairs(area:GetChildren()) do
			local cur = reg:FindFirstChild("CurrentResources")
			if cur then
				for _, r in ipairs(cur:GetChildren()) do
					local part = r:IsA("BasePart") and r or r:FindFirstChildWhichIsA("BasePart")
					if part and not badRes[r] then table.insert(out, part) end
				end
			end
		end
	end
	return out
end
task.spawn(function()
	while SG.Parent do
		task.wait(1)
		if st.autoFarm or st.autoCoco or st.autoBones or st.espRes or st.espChests or st.autoQuest then
			resCache = resParts()
		end
	end
end)

local function nearestFrom(list, filter)
	local best, bd = nil, math.huge
	for _, p in ipairs(list) do
		if p.Parent and (not filter or p.Name:lower():find(filter, 1, true)) then
			local d = dist(p.Position)
			if d < bd then best, bd = p, d end
		end
	end
	return best, bd
end
local function nearestRes(filter) return nearestFrom(resCache, filter) end

-- ==== оружие ====
local function weaponScore(t)
	local d = t:FindFirstChild("Damage")
	if d and d:IsA("ValueBase") then return d.Value end
	return 0
end
local function bestWeapon()
	local c = char()
	if c then
		local cur = c:FindFirstChildOfClass("Tool")
		if cur and weaponScore(cur) > 0 then return cur end
	end
	local best, bs = nil, 0
	local b = bp()
	if b then
		for _, i in ipairs(b:GetChildren()) do
			if i:IsA("Tool") then
				local s = weaponScore(i)
				if s > bs then best, bs = i, s end
			end
		end
	end
	return best
end

-- ==== хитбокс ====
local CH = { hb = nil, tool = nil, joints = nil }
local function jointsTo(hb)
	local res, seen = {}, {}
	local function scan(r)
		if not r or seen[r] then return end
		seen[r] = true
		for _, d in ipairs(r:GetDescendants()) do
			if d:IsA("JointInstance") and (d.Part0 == hb or d.Part1 == hb) then
				table.insert(res, { p0 = d.Part0, p1 = d.Part1, c0 = d.C0, c1 = d.C1, parent = d.Parent, cls = d.ClassName, inst = d })
			end
		end
	end
	scan(hb.Parent)
	scan(char())
	return res
end
local function findHitbox(tool)
	if not tool then return nil end
	local direct = tool:FindFirstChild("HitBox") or tool:FindFirstChild("Hitbox")
	if direct and direct:IsA("BasePart") then return direct end
	for _, d in ipairs(tool:GetDescendants()) do
		if d:IsA("BasePart") and d.Name:lower():find("hitbox", 1, true) then return d end
	end
	local handle = tool:FindFirstChild("Handle")
	for _, d in ipairs(tool:GetChildren()) do
		if d:IsA("BasePart") and d ~= handle then return d end
	end
	return nil
end
local function attachHitbox(tool)
	if not tool or CH.hb then return end
	local hb = findHitbox(tool)
	if not hb then log("у оружия нет хитбокса: " .. tool.Name) return end
	CH.hb, CH.tool = hb, tool
	CH.joints = jointsTo(hb)
	for _, j in ipairs(CH.joints) do
		if j.inst and j.inst.Parent then pcall(function() j.inst:Destroy() end) end
	end
	hb.Anchored = true
	hb.CanCollide = false
	hb.Massless = true
end
local function releaseHitbox()
	if not CH.hb then return end
	local hb = CH.hb
	pcall(function() hb.Anchored = false end)
	for _, j in ipairs(CH.joints or {}) do
		pcall(function()
			if j.p0 and j.p1 and j.parent then
				local n = Instance.new(j.cls)
				n.Part0, n.Part1, n.C0, n.C1 = j.p0, j.p1, j.c0, j.c1
				n.Parent = j.parent
			end
		end)
	end
	CH.hb, CH.tool, CH.joints = nil, nil, nil
end
local function pushHitbox(pos)
	if CH.hb then pcall(function() CH.hb.CFrame = CFrame.new(pos) end) end
end

-- ==== инструменты ====
local function bestTool(cat)
	local names = { "Scarletsteel Pickaxe", "Eternium Pickaxe", "Mystical Pickaxe", "Radiant Pickaxe", "Steel Pickaxe", "Rusty Pickaxe" }
	if cat == "wood" then names = { "Eternium Axe", "Mystical Axe", "Radiant Axe", "Steel Axe", "Rusty Hatchet" } end
	for _, n in ipairs(names) do
		local t = findTool(n)
		if t then return t end
	end
	return nil
end
local function resCat(name)
	local n = name:lower()
	if n:find("log") or n:find("tree") or n:find("wood") then return "wood" end
	return "ore"
end
local function activateTool(t)
	if not t then return false end
	if t.Parent ~= char() then
		if not equip(t) then return false end
		task.wait(0.12)
	end
	return pcall(function() t:Activate() end)
end

local function edible()
	local b = bp()
	if b then
		for _, i in ipairs(b:GetChildren()) do
			if i:IsA("Tool") then
				local it = i:FindFirstChild("ItemType")
				if it and it.Value == "Consumable" then
					local heal = i:FindFirstChild("Strength") or i:FindFirstChild("HealAmount")
					if heal and heal.Value > 0 then return i end
				end
			end
		end
	end
	return nil
end

-- ==== рыбалка ====
local FISH_TYPES = RS:FindFirstChild("WaterTypes")
local ITEMS = RS:FindFirstChild("Items")
local fishStatusLbl
local fishResults = 0
local fishMethod
local capturedArgs
local cfRemote
local hookDone = false

local function fstat(t)
	if fishStatusLbl and fishStatusLbl.Parent then fishStatusLbl.Text = "рыбалка: " .. t end
end

local function digits(s)
	local d = tostring(s):gsub("%D", "")
	local n = tonumber(d)
	if n and n > 0 then return n end
	return nil
end

local function fishRoot()
	local pg = LP:FindFirstChild("PlayerGui")
	if not pg then return nil end
	local direct = pg:FindFirstChild("FishingGui")
	if direct then return direct end
	for _, g in ipairs(pg:GetChildren()) do
		if g:IsA("ScreenGui") and g.Name:lower():find("fish", 1, true) then return g end
	end
	for _, g in ipairs(pg:GetChildren()) do
		if g:IsA("ScreenGui") and g:FindFirstChild("Background") then return g end
	end
	return nil
end

local function fishButtons(fg)
	local out = {}
	for _, d in ipairs(fg:GetDescendants()) do
		if (d:IsA("TextButton") or d:IsA("ImageButton")) and d.Name ~= "Background" and d.Name ~= "Skip" then
			local n
			for _, t in ipairs(d:GetDescendants()) do
				if t:IsA("TextLabel") or t:IsA("TextButton") or t:IsA("TextBox") then
					n = digits(t.Text)
					if n then break end
				end
			end
			if not n then n = digits(d.Name) end
			if not n and ITEMS then
				local it = ITEMS:FindFirstChild(d.Name)
				local cc = it and it:FindFirstChild("CatchClicks")
				if cc then n = cc.Value end
			end
			table.insert(out, { b = d, n = math.clamp(n or 1, 1, 500) })
		end
	end
	table.sort(out, function(a, b) return a.n < b.n end)
	return out
end

local function overHub(p)
	local ap, asz = M.AbsolutePosition, M.AbsoluteSize
	return p.X >= ap.X and p.X <= ap.X + asz.X and p.Y >= ap.Y and p.Y <= ap.Y + asz.Y
end

local function hookCatch()
	if hookDone then return end
	hookDone = true
	local fre = RS:FindFirstChild("ClientRemotes")
	local ch = fre and fre:FindFirstChild("Character")
	cfRemote = ch and ch:FindFirstChild("CatchFish")
	if not cfRemote then return end
	local ok = pcall(function()
		local old
		old = hookfunction(cfRemote.FireServer, newcclosure(function(self, ...)
			capturedArgs = { ... }
			return old(self, ...)
		end))
	end)
	if ok then log("хук CatchFish: стоит") else log("хук CatchFish: не встал") end
end
hookCatch()

local function oneClick(b, method)
	if not b or not b.Parent then return end
	local p = b.AbsolutePosition + b.AbsoluteSize / 2
	if method == "vu" then
		if VU then pcall(function() VU:ClickButton1(p) end) end
	elseif method == "sig" then
		pcall(function() firesignal(b.MouseButton1Click) end)
		pcall(function() firesignal(b.MouseButton1Down) end)
		pcall(function() firesignal(b.MouseButton1Up) end)
	elseif method == "sig2" then
		pcall(function() firesignal(b.MouseButton1Click) end)
		for _, c in ipairs(b:GetDescendants()) do
			if c:IsA("GuiButton") then pcall(function() firesignal(c.MouseButton1Click) end) end
		end
	elseif method == "vim" then
		if VIM then
			local hide = overHub(p)
			if hide then M.Visible = false end
			pcall(function() VIM:SendMouseButtonEvent(p.X, p.Y, 0, true, game, 1) end)
			pcall(function() VIM:SendMouseButtonEvent(p.X, p.Y, 0, false, game, 1) end)
			if hide then M.Visible = true end
		end
	elseif method == "direct" then
		if cfRemote and capturedArgs then pcall(function() cfRemote:FireServer(unpack(capturedArgs)) end) end
	end
end

local function clickN(b, n, method)
	for i = 1, n do
		if not b.Parent then break end
		oneClick(b, method)
		if i % 15 == 0 then task.wait() end
	end
end

local function calibrate(fg)
	local list = fishButtons(fg)
	if #list == 0 then return nil end
	local b = list[1].b
	for _, m in ipairs({ "sig", "sig2", "vu", "vim" }) do
		if not b.Parent then break end
		local before = fishResults
		oneClick(b, m)
		task.wait(0.3)
		if fishResults > before then
			log("калибровка: рабочий метод " .. m)
			if capturedArgs then log("CatchFish получил аргументов: " .. #capturedArgs) end
			return m
		end
	end
	return nil
end

local function fishArea(name)
	if not FISH_TYPES then return nil end
	for _, area in ipairs(FISH_TYPES:GetChildren()) do
		local f = area:FindFirstChild("Fish")
		if f and f:FindFirstChild(name) then return area end
	end
	return nil
end
local function weatherNow()
	local w = { rain = false, eclipse = false, starfall = false }
	local es = workspace:FindFirstChild("EventStuff")
	local rp = es and es:FindFirstChild("RainDropPart")
	if rp and rp.Parent and rp.Transparency < 1 then w.rain = true end
	local ss = RS:FindFirstChild("ServerSettings")
	local ev = ss and ss:FindFirstChild("CurrentEvent")
	if ev then
		local v = tostring(ev.Value):lower()
		if v:find("eclipse") then w.eclipse = true end
		if v:find("star") then w.starfall = true end
	end
	if Light:FindFirstChild("Eclipse") then w.eclipse = true end
	return w
end
local function waypoint(name)
	local w = workspace:FindFirstChild("TeleportWaypoints")
	local m = w and w:FindFirstChild(name)
	return m and m:FindFirstChild("TriggerPart")
end
local function rodFor(rodType)
	if rodType == "Lava" then return findTool("Blazing Fishing Rod") end
	for _, n in ipairs({ "Golden Fishing Rod", "Festive Fishing Rod", "Rapid Fishing Rod", "Carbon Fishing Rod", "Bamboo Fishing Rod", "Wooden Fishing Rod", "Fiberglass Fishing Rod" }) do
		local t = findTool(n)
		if t then return t end
	end
	return nil
end
local function goFishArea(areaName)
	local area = FISH_TYPES and FISH_TYPES:FindFirstChild(areaName)
	if not area then notify("нет водоёма " .. areaName) return end
	local rod = rodFor((area:FindFirstChild("RequiredRodType") or {}).Value)
	if rod then equip(rod) log("род: " .. rod.Name) else log("нет удочки для " .. areaName) end
	local wp = waypoint(areaName)
	if wp then tp(wp.Position) log("тп -> " .. areaName) else log("нет вейпоинта: " .. areaName) end
	st.autoFish = true
	notify("рыбачу: " .. areaName)
end
local function goFish(fishName)
	local area = fishArea(fishName)
	if not area then notify("не знаю такую рыбу: " .. tostring(fishName)) return end
	goFishArea(area.Name)
end

do
	local fre = RS:FindFirstChild("ClientRemotes")
	local uif = fre and fre:FindFirstChild("UI")
	local fr = uif and uif:FindFirstChild("FishResult")
	if fr then
		bind(fr.OnClientEvent, function(v)
			fishResults += 1
			log("FishResult: " .. tostring(v) .. " (#" .. fishResults .. ")")
		end)
	end
end

task.spawn(function()
	local empty, bgWas, lastCal, calFails = 0, false, 0, 0
	while SG.Parent do
		task.wait(0.1)
		if not st.autoFish then
			bgWas = false
			empty = 0
			calFails = 0
			fstat("выкл")
			task.wait(0.4)
			continue
		end
		local fg = fishRoot()
		if not fg then
			bgWas = false
			fstat("окно не найдено")
			task.wait(0.3)
			continue
		end
		local bg = fg:FindFirstChild("Background")
		if bg and bg.Visible and not bgWas then clickBtn(bg) end
		bgWas = bg and bg.Visible or false
		local list = fishButtons(fg)
		fstat("рыб: " .. #list .. " | сервер: " .. fishResults .. " | метод: " .. tostring(fishMethod or "?"))

		if not fishMethod and #list > 0 and os.clock() - lastCal > 2 then
			lastCal = os.clock()
			fstat("калибровка...")
			local m = calibrate(fg)
			if m then
				fishMethod = m
				calFails = 0
			else
				calFails += 1
				if calFails >= 3 then
					log("калибровка не нашла способ — клик не доходит до рыбы")
					calFails = 0
				end
			end
			task.wait(0.2)
			continue
		end

		if #list == 0 then
			empty += 1
			if empty > 6 then
				local sk = fg:FindFirstChild("Skip")
				if st.autoReel and sk and sk.Visible then clickBtn(sk) end
			end
			task.wait(0.2)
			continue
		end
		empty = 0
		if fishMethod then
			local pick = list[1]
			fstat("метод " .. fishMethod .. ": " .. pick.b.Name .. " x" .. pick.n)
			clickN(pick.b, pick.n, fishMethod)
			local t0 = os.clock()
			while pick.b.Parent and os.clock() - t0 < 0.4 do task.wait() end
			if pick.b.Parent then
				fstat("не ушла, перекалибровка")
				fishMethod = nil
			end
		end
		task.wait(0.05)
	end
end)

-- ==== авто-квест ====
local function trackedQuest()
	local pg = LP:FindFirstChild("PlayerGui")
	local ui = pg and pg:FindFirstChild("MainUI")
	local hud = ui and ui:FindFirstChild("HUD")
	local holder = hud and hud:FindFirstChild("TrackingQuest")
	local val = holder and holder:FindFirstChild("TrackingQuest")
	return val and val.Value
end
local function questNeed(q)
	local req = q and q:FindFirstChild("Requirements")
	local prog = q and q:FindFirstChild("Progress")
	if not req then return nil end
	for _, r in ipairs(req:GetChildren()) do
		local amount, have = 0, 0
		for _, v in ipairs(r:GetDescendants()) do
			if v:IsA("IntValue") or v:IsA("NumberValue") then amount = v.Value break end
		end
		if prog then
			local p = prog:FindFirstChild(r.Name)
			if p then
				for _, v in ipairs(p:GetDescendants()) do
					if v:IsA("IntValue") or v:IsA("NumberValue") then have = v.Value break end
				end
			end
		end
		if amount > 0 and have < amount then return r.Name, amount - have end
	end
	return nil
end
local function enemyByName(name)
	for _, e in ipairs(enemyCache) do
		if e.Parent and e.Name:lower():find(name:lower(), 1, true) then return e end
	end
	return nil
end

task.spawn(function()
	local lastNeed
	while SG.Parent do
		task.wait(1.5)
		if not st.autoQuest then continue end
		local q = trackedQuest()
		if not q then log("квест не отслеживается") continue end
		local need, left = questNeed(q)
		if not need then
			log("квест выполнен: " .. q.Name)
			st.autoQuest = false
			continue
		end
		if need ~= lastNeed then
			log("шаг: " .. need .. " x" .. tostring(left))
			lastNeed = need
		end
		local qt = q:FindFirstChild("QuestType")
		qt = qt and qt.Value or ""
		if qt == "CatchFish" or fishArea(need) then
			if not st.autoFish then goFish(need) end
		else
			local e = enemyByName(need)
			if e then
				st.autoAttack = true
				local hrp = e:FindFirstChild("HumanoidRootPart")
				if hrp and dist(hrp.Position) > 15 then tp(hrp.Position) end
			else
				local r = nearestRes(need:lower())
				if r then
					st.autoFarm = true
					if dist(r.Position) > 10 then tp(r.Position) end
				else
					log("не нашёл цель: " .. need)
				end
			end
		end
	end
end)

-- ==== данжи ====
local dungeons = {}
do
	local portals = workspace:FindFirstChild("Portals")
	for _, m in ipairs(portals and portals:GetChildren() or {}) do
		if m:FindFirstChild("CooldownTime") then table.insert(dungeons, m) end
	end
end
local dungeonOn = {}
local function anyRunning()
	local areas = workspace:FindFirstChild("Areas")
	if not areas then return false end
	for _, a in ipairs(areas:GetChildren()) do
		local r = a:FindFirstChild("Running")
		if r and r.Value then return true end
	end
	return false
end
local function hasRequired(m)
	local ri = m:FindFirstChild("RequiredItems")
	if not ri then return true end
	local c, b = char(), bp()
	for _, v in ipairs(ri:GetChildren()) do
		local nm = v.Name
		local ok = (c and c:FindFirstChild(nm)) or (b and b:FindFirstChild(nm))
		if not ok then return false, nm end
	end
	return true
end
local function startDungeon(m)
	local re = RS:FindFirstChild("ClientRemotes")
	local dg = re and re:FindFirstChild("Dungeons")
	local sd = dg and dg:FindFirstChild("StartDungeon")
	if not sd then log("нет StartDungeon") return end
	firesig(sd, m)
	task.wait(0.3)
	firesig(sd, m.Name)
	log("попытка входа: " .. m.Name)
end
task.spawn(function()
	while SG.Parent do
		task.wait(6)
		if st.autoDungeon then
			for _, m in ipairs(dungeons) do
				if dungeonOn[m] and not anyRunning() then
					local ok, miss = hasRequired(m)
					if ok then startDungeon(m) else log("нет ключа: " .. tostring(miss)) end
				end
			end
		end
	end
end)

-- ==== редкие спавны ====
local RARE = { ["Meteorite"] = true, ["FallenStarHolder"] = true, ["Deep Dark"] = true, ["ALL CHESTS"] = true }
local rareSeen = {}
task.spawn(function()
	while SG.Parent do
		task.wait(1.2)
		if not st.rareAlerts then continue end
		local spawns = workspace:FindFirstChild("ResourceSpawns")
		if not spawns then continue end
		for _, area in ipairs(spawns:GetChildren()) do
			if RARE[area.Name] then
				local n = 0
				for _, reg in ipairs(area:GetChildren()) do
					local cur = reg:FindFirstChild("CurrentResources")
					if cur then n += #cur:GetChildren() end
				end
				local prev = rareSeen[area.Name] or 0
				if n > prev then
					notify("спавн: " .. area.Name)
					log("спавн: " .. area.Name .. " (" .. n .. ")")
				end
				rareSeen[area.Name] = n
			end
		end
	end
end)

-- ==== бой и фарм ====
local lockTarget, atkAt = nil, 0
local function nearestEnemy()
	local best, bd = nil, st.radius
	for _, e in ipairs(enemyCache) do
		local hrp = e.Parent and e:FindFirstChild("HumanoidRootPart")
		if hrp then
			local d = dist(hrp.Position)
			if d < bd then best, bd = e, d end
		end
	end
	return best
end

task.spawn(function()
	while SG.Parent do
		task.wait(0.05)
		local h = hum()
		if h then
			if h.WalkSpeed ~= st.speed then h.WalkSpeed = st.speed end
			if h.UseJumpPower then
				if h.JumpPower ~= st.jump then h.JumpPower = st.jump end
			elseif h.JumpHeight ~= st.jump / 7 then
				h.JumpHeight = st.jump / 7
			end
			if st.autoEat and h.Health / h.MaxHealth * 100 < st.eatAt then
				local f = edible()
				if f then
					activateTool(f)
					task.wait(1.2)
				end
			end
		end

		if st.autoAttack then
			local c = char()
			local tool = c and c:FindFirstChildOfClass("Tool")
			if st.bestWeapon and (not tool or weaponScore(tool) == 0) then
				local bw = bestWeapon()
				if bw then equip(bw) tool = bw end
			end
			if tool and weaponScore(tool) > 0 then
				local tgt = lockTarget
				if not tgt or not tgt.Parent then
					tgt = nearestEnemy()
					lockTarget = tgt
				end
				local hrp = tgt and tgt:FindFirstChild("HumanoidRootPart")
				local th = tgt and tgt:FindFirstChildOfClass("Humanoid")
				if hrp and th and th.Health > 0 then
					if st.hitTp then
						local d = dist(hrp.Position)
						if d > 11 then
							local r = root()
							if r then
								local dir = (hrp.Position - r.Position).Unit
								r.CFrame = CFrame.new(hrp.Position - dir * 9 + Vector3.new(0, 2, 0))
							end
						end
					end
					if st.useHitbox then
						if CH.tool ~= tool then
							releaseHitbox()
							attachHitbox(tool)
						end
						if CH.hb then pushHitbox(hrp.Position) end
					end
					if os.clock() >= atkAt then
						atkAt = os.clock() + st.cooldown
						pcall(function() tool:Activate() end)
					end
				else
					releaseHitbox()
					lockTarget = nil
				end
			end
		elseif CH.hb then
			releaseHitbox()
			lockTarget = nil
		end

		if st.autoFarm then
			local r, d = nearestRes(st.chestOnly and "chest" or nil)
			if r then
				if d > 10 then tp(r.Position) else
					local t = st.chestOnly and (findTool("pickaxe") or findTool("axe")) or bestTool(resCat(r.Name))
					if activateTool(t) then task.wait(0.3) end
				end
			end
		end
		if st.autoCoco then
			local r, d = nearestRes("coconut")
			if r then
				if d > 10 then tp(r.Position) elseif activateTool(findTool("scissors")) then task.wait(0.45) end
			end
		end
		if st.autoBones then
			local r, d = nearestRes("bone")
			if r then
				if d > 10 then tp(r.Position) elseif activateTool(findTool("pickaxe")) then task.wait(0.35) end
			end
		end
	end
end)

task.spawn(function()
	while SG.Parent do
		task.wait(1)
		local want = {}
		if st.espEnemies then
			for _, e in ipairs(enemyCache) do
				local hrp = e.Parent and e:FindFirstChild("HumanoidRootPart")
				if hrp then want[hrp] = { Color3.fromRGB(255, 90, 90), e.Name } end
			end
		end
		if st.espRes then
			for _, p in ipairs(resCache) do want[p] = { Color3.fromRGB(90, 200, 255), nil } end
		end
		if st.espChests then
			local sp = workspace:FindFirstChild("ResourceSpawns")
			local ch = sp and sp:FindFirstChild("ALL CHESTS")
			if ch then
				for _, reg in ipairs(ch:GetChildren()) do
					local cur = reg:FindFirstChild("CurrentResources")
					if cur then
						for _, r in ipairs(cur:GetChildren()) do
							local p = r:IsA("BasePart") and r or r:FindFirstChildWhichIsA("BasePart")
							if p then want[p] = { Color3.fromRGB(255, 215, 60), "сундук" } end
						end
					end
				end
			end
		end
		if st.espPlayers then
			for _, pl in ipairs(P:GetPlayers()) do
				local hrp = pl ~= LP and pl.Character and pl.Character:FindFirstChild("HumanoidRootPart")
				if hrp then want[hrp] = { Color3.fromRGB(120, 255, 140), pl.Name } end
			end
		end
		if st.espNpcs then
			local np = workspace:FindFirstChild("NPCs")
			for _, n in ipairs(np and np:GetChildren() or {}) do
				local p = n:FindFirstChild("Head") or n:FindFirstChildWhichIsA("BasePart")
				if p then want[p] = { Color3.fromRGB(200, 160, 255), n.Name } end
			end
		end
		if st.espWaypoints then
			local tw = workspace:FindFirstChild("TeleportWaypoints")
			for _, w in ipairs(tw and tw:GetChildren() or {}) do
				local p = w:FindFirstChild("TriggerPart")
				if p then want[p] = { Color3.fromRGB(255, 140, 255), w.Name } end
			end
		end
		for part, d in pairs(want) do espAdd(part, d[1], d[2]) end
		for part in pairs(espSet) do
			if not want[part] or not part.Parent then espRemove(part) end
		end
	end
end)

bind(UIS.JumpRequest, function()
	if st.infJump then
		local h = hum()
		if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
	end
end)
task.spawn(function()
	while SG.Parent do
		task.wait(0.2)
		if st.noclip then
			local c = char()
			if c then
				for _, p in ipairs(c:GetDescendants()) do
					if p:IsA("BasePart") and p.CanCollide then p.CanCollide = false end
				end
			end
		end
	end
end)

-- === ВКЛАДКА 1: ESP ===
toggle(pgs[1], "Игроки", "espPlayers")
toggle(pgs[1], "Враги", "espEnemies")
toggle(pgs[1], "Ресурсы", "espRes")
toggle(pgs[1], "Сундуки", "espChests")
toggle(pgs[1], "НПС", "espNpcs")
toggle(pgs[1], "Вейпоинты", "espWaypoints")
toggle(pgs[1], "Алерты спавнов", "rareAlerts")

-- === ВКЛАДКА 2: ФАРМ ===
toggle(pgs[2], "Авто-фарм", "autoFarm")
toggle(pgs[2], "Авто-кокосы", "autoCoco")
toggle(pgs[2], "Авто-кости", "autoBones")
toggle(pgs[2], "Авто-рыбалка", "autoFish")
toggle(pgs[2], "Авто-подсечка", "autoReel")
fishStatusLbl = Instance.new("TextLabel", pgs[2])
fishStatusLbl.Size = UDim2.new(1, 0, 0, 16)
fishStatusLbl.BackgroundTransparency = 1
fishStatusLbl.Font = Enum.Font.GothamMedium
fishStatusLbl.TextSize = 10
fishStatusLbl.TextXAlignment = Enum.TextXAlignment.Left
fishStatusLbl.TextColor3 = Color3.fromRGB(150, 220, 170)
fishStatusLbl.Text = "рыбалка: выкл"
head(pgs[2], "ВОДОЁМЫ")
for _, area in ipairs(FISH_TYPES and FISH_TYPES:GetChildren() or {}) do
	local rod = area:FindFirstChild("RequiredRodType")
	local b = btn(pgs[2], area.Name .. "  [" .. (rod and rod.Value or "?") .. "]", false)
	bind(b.MouseButton1Click, function() goFishArea(area.Name) end)
end
toggle(pgs[2], "Только сундуки", "chestOnly")
toggle(pgs[2], "Авто-еда", "autoEat")
stepper(pgs[2], "Порог HP, %", "eatAt", 10, 90, 5)
local bRecal = btn(pgs[2], "Сбросить метод (перекалибровка)", false)
bind(bRecal.MouseButton1Click, function()
	fishMethod = nil
	log("метод сброшен")
end)
local bArgs = btn(pgs[2], "Что шлёт CatchFish", false)
bind(bArgs.MouseButton1Click, function()
	if not capturedArgs then log("пока ничего не поймано") return end
	log("аргументов: " .. #capturedArgs)
	for i, v in ipairs(capturedArgs) do
		log("  " .. i .. ": " .. typeof(v) .. " = " .. tostring(v))
	end
end)
local bProbe = btn(pgs[2], "Пробник окна рыбалки", false)
bind(bProbe.MouseButton1Click, function()
	local fg = fishRoot()
	if not fg then log("окно рыбалки не найдено") return end
	log("окно: " .. fg:GetFullName())
	local c = 0
	for _, d in ipairs(fg:GetDescendants()) do
		if d:IsA("GuiButton") or d:IsA("TextLabel") then
			c += 1
			if c <= 40 then
				local txt = (d:IsA("TextLabel") and (" text=" .. d.Text)) or ""
				log("  " .. d.ClassName .. " " .. d.Name .. " vis=" .. tostring(d.Visible) .. txt)
			end
		end
	end
	log("всего узлов: " .. c)
end)
local bW = btn(pgs[2], "Погода", false)
bind(bW.MouseButton1Click, function()
	local w = weatherNow()
	log("дождь: " .. tostring(w.rain) .. " | затмение: " .. tostring(w.eclipse) .. " | звездопад: " .. tostring(w.starfall))
end)
local bBl = btn(pgs[2], "Сбросить чёрный список", false)
bind(bBl.MouseButton1Click, function() badRes = {} log("список сброшен") end)

-- === ВКЛАДКА 3: БОЙ ===
toggle(pgs[3], "Авто-удар", "autoAttack")
toggle(pgs[3], "Хитбокс в цель", "hitTp")
toggle(pgs[3], "Двигать хитбокс", "useHitbox")
toggle(pgs[3], "Игнор манекенов", "noDummies")
toggle(pgs[3], "Лучшее оружие", "bestWeapon")
stepper(pgs[3], "Радиус", "radius", 10, 200, 5)
stepper(pgs[3], "Кулдаун", "cooldown", 0.1, 2, 0.05)

-- === ВКЛАДКА 4: КВЕСТЫ ===
local bRev = btn(pgs[4], "Показать все квесты", true)
bind(bRev.MouseButton1Click, function() firesig(RS.Quests and RS.Quests:FindFirstChild("RevealQuests")) end)
local bRer = btn(pgs[4], "Реролл дейликов", false)
bind(bRer.MouseButton1Click, function() firesig(RS.Quests and RS.Quests:FindFirstChild("RerollDailyQuests")) end)
local bSel = btn(pgs[4], "Выбрать дейлики заново", false)
bind(bSel.MouseButton1Click, function()
	local f = RS.Quests and RS.Quests:FindFirstChild("SelectDailyQuest")
	for _, slot in ipairs({ "Easy1", "Easy2", "Easy3", "Hard1", "Hard2", "Diabolical1" }) do
		firesig(f, slot)
	end
end)
toggle(pgs[4], "Авто-квест", "autoQuest")

-- === ВКЛАДКА 5: ДВИЖЕНИЕ ===
stepper(pgs[5], "Скорость", "speed", 16, 200, 2)
stepper(pgs[5], "Прыжок", "jump", 50, 300, 5)
toggle(pgs[5], "Беск. прыжок", "infJump")
toggle(pgs[5], "Noclip", "noclip")
local bRs = btn(pgs[5], "Сброс скорости", false)
bind(bRs.MouseButton1Click, function()
	st.speed, st.jump = 16, 50
	local h = hum()
	if h then h.WalkSpeed = 16 if h.UseJumpPower then h.JumpPower = 50 end end
end)

-- === ВКЛАДКА 6: ТЕЛЕПОРТЫ ===
local function tpList(folder, title)
	head(pgs[6], title)
	for _, m in ipairs(folder and folder:GetChildren() or {}) do
		local part = m:FindFirstChild("TriggerPart") or m:FindFirstChildWhichIsA("BasePart")
		if part then
			local b = btn(pgs[6], m.Name, false)
			bind(b.MouseButton1Click, function() tp(part.Position) log("тп: " .. m.Name) end)
		end
	end
end
tpList(workspace:FindFirstChild("TeleportWaypoints"), "ВЕЙПОИНТЫ")
head(pgs[6], "НПС")
local npcsF = workspace:FindFirstChild("NPCs")
for _, n in ipairs(npcsF and npcsF:GetChildren() or {}) do
	local part = n:FindFirstChild("HumanoidRootPart") or n:FindFirstChildWhichIsA("BasePart")
	if part then
		local b = btn(pgs[6], n.Name, false)
		bind(b.MouseButton1Click, function() tp(part.Position) log("тп к " .. n.Name) end)
	end
end
head(pgs[6], "ПОДЗЕМЕЛЬЯ")
toggle(pgs[6], "Авто-вход", "autoDungeon")
local bStat = btn(pgs[6], "Статус зон", false)
bind(bStat.MouseButton1Click, function()
	local areas = workspace:FindFirstChild("Areas")
	for _, a in ipairs(areas and areas:GetChildren() or {}) do
		local r = a:FindFirstChild("Running")
		local b = a:FindFirstChild("BossSpawned")
		if r or b then log(a.Name .. " run=" .. tostring(r and r.Value) .. " boss=" .. tostring(b and b.Value)) end
	end
end)
for _, m in ipairs(dungeons) do
	local b = btn(pgs[6], m.Name .. ": OFF", false)
	bind(b.MouseButton1Click, function()
		dungeonOn[m] = not dungeonOn[m]
		tog(b, dungeonOn[m], m.Name)
	end)
end

bind(CB.MouseButton1Click, function()
	for _, cn in ipairs(conns) do if cn.Connected then pcall(function() cn:Disconnect() end) end end
	if CH.hb then pcall(releaseHitbox) end
	SG:Destroy()
end)

print("[CoolHub] STUDLANDS · build " .. BUILD .. " загружен")
