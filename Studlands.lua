--[[ CoolHub // Studlands FE  build: 2026-12-10-10.8 ]]

local BUILD = "2026-12-10-10.8"

local P, CG, RS, Run, UIS = game:GetService("Players"), game:GetService("CoreGui"), game:GetService("ReplicatedStorage"), game:GetService("RunService"), game:GetService("UserInputService")
local SGui, Light, Tween = game:GetService("StarterGui"), game:GetService("Lighting"), game:GetService("TweenService")
local LP = P.LocalPlayer

local function addHubStat(key, val, isMax)
	local fn = (type(getgenv) == "function" and getgenv().CoolHub_AddStat) or _G.CoolHub_AddStat
	if type(fn) == "function" then pcall(fn, key, val, isMax) end
end

local function notify(txt)
	pcall(function() SGui:SetCore("SendNotification", { Title = "Studlands", Text = tostring(txt), Duration = 3 }) end)
end

notify("Studlands " .. BUILD)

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
M.Size = UDim2.new(0, 560, 0, 345)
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
	local minY, maxY = TOP_INSET, math.max(TOP_INSET, vp.Y - sz.Y - BOTTOM_GAP)
	M.Position = UDim2.new(0, math.clamp(x, minX, maxX), 0, math.clamp(y, minY, maxY))
end

local function fitScale()
	local vp = vpSize()
	scObj.Scale = math.clamp(math.min(vp.X / 600, vp.Y / 470), 0.55, 1)
end
fitScale()
bind(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"), fitScale)
clampPos(M.Position.X.Offset, M.Position.Y.Offset)

local Title = Instance.new("Frame", M)
Title.Size = UDim2.new(1, 0, 0, 30)
Title.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
Title.BorderSizePixel = 0
Instance.new("UICorner", Title).CornerRadius = UDim.new(0, 12)

local Txt = Instance.new("TextLabel", Title)
Txt.BackgroundTransparency = 1
Txt.Size = UDim2.new(1, -60, 1, 0)
Txt.Position = UDim2.new(0, 10, 0, 0)
Txt.Font = Enum.Font.Code
Txt.TextSize = 13
Txt.TextXAlignment = Enum.TextXAlignment.Left
Txt.TextColor3 = Color3.fromRGB(120, 220, 150)
Txt.Text = "CoolHub // Studlands  " .. BUILD

local Min = Instance.new("TextButton", Title)
Min.Size = UDim2.new(0, 24, 0, 20)
Min.Position = UDim2.new(1, -52, 0, 5)
Min.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
Min.TextColor3 = Color3.fromRGB(220, 220, 220)
Min.Font = Enum.Font.Code
Min.TextSize = 12
Min.Text = "-"
Instance.new("UICorner", Min).CornerRadius = UDim.new(0, 6)

local Cls = Instance.new("TextButton", Title)
Cls.Size = UDim2.new(0, 24, 0, 20)
Cls.Position = UDim2.new(1, -26, 0, 5)
Cls.BackgroundColor3 = Color3.fromRGB(40, 20, 20)
Cls.TextColor3 = Color3.fromRGB(240, 140, 140)
Cls.Font = Enum.Font.Code
Cls.TextSize = 12
Cls.Text = "x"
Instance.new("UICorner", Cls).CornerRadius = UDim.new(0, 6)
Cls.MouseButton1Click:Connect(function() SG:Destroy() end)

local dragging, dragStart, startPos = false, nil, nil
Title.InputBegan:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = i.Position
		startPos = M.Position
	end
end)
UIS.InputChanged:Connect(function(i)
	if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
		local d = i.Position - dragStart
		clampPos(startPos.X.Offset + d.X, startPos.Y.Offset + d.Y)
	end
end)
UIS.InputEnded:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = false end
end)

local TabBar = Instance.new("Frame", M)
TabBar.Size = UDim2.new(1, -16, 0, 24)
TabBar.Position = UDim2.new(0, 8, 0, 34)
TabBar.BackgroundTransparency = 1
local tl = Instance.new("UIListLayout", TabBar)
tl.FillDirection = Enum.FillDirection.Horizontal
tl.Padding = UDim.new(0, 4)
tl.SortOrder = Enum.SortOrder.LayoutOrder

local Pages = Instance.new("Frame", M)
Pages.Size = UDim2.new(1, -16, 1, -100)
Pages.Position = UDim2.new(0, 8, 0, 62)
Pages.BackgroundTransparency = 1

local LogFrame = Instance.new("ScrollingFrame", M)
LogFrame.Size = UDim2.new(1, -16, 0, 30)
LogFrame.Position = UDim2.new(0, 8, 1, -38)
LogFrame.BackgroundColor3 = Color3.fromRGB(8, 8, 8)
LogFrame.BorderSizePixel = 0
LogFrame.ScrollBarThickness = 3
LogFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
LogFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
Instance.new("UICorner", LogFrame).CornerRadius = UDim.new(0, 6)
local ll = Instance.new("UIListLayout", LogFrame)
ll.Padding = UDim.new(0, 1)
local lp = Instance.new("UIPadding", LogFrame)
lp.PaddingLeft = UDim.new(0, 4)
lp.PaddingTop = UDim.new(0, 2)

local function log(txt)
	print("[CoolHub] " .. tostring(txt))
	local l = Instance.new("TextLabel", LogFrame)
	l.BackgroundTransparency = 1
	l.Size = UDim2.new(1, -6, 0, 12)
	l.Font = Enum.Font.Code
	l.TextSize = 10
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.TextColor3 = Color3.fromRGB(150, 200, 160)
	l.Text = tostring(txt)
	task.delay(12, function() if l.Parent then l:Destroy() end end)
	LogFrame.CanvasPosition = Vector2.new(0, 1e6)
end

local pages, tabs, curTab = {}, {}, nil

local function mkTab(name)
	local b = Instance.new("TextButton", TabBar)
	b.Size = UDim2.new(0, 74, 0, 24)
	b.BackgroundColor3 = Color3.fromRGB(22, 22, 22)
	b.TextColor3 = Color3.fromRGB(190, 190, 190)
	b.Font = Enum.Font.Code
	b.TextSize = 11
	b.Text = name
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)

	local p = Instance.new("ScrollingFrame", Pages)
	p.Size = UDim2.new(1, 0, 1, 0)
	p.BackgroundTransparency = 1
	p.BorderSizePixel = 0
	p.ScrollBarThickness = 3
	p.CanvasSize = UDim2.new(0, 0, 0, 0)
	p.AutomaticCanvasSize = Enum.AutomaticSize.Y
	p.Visible = false
	local pl = Instance.new("UIListLayout", p)
	pl.Padding = UDim.new(0, 4)
	local pp = Instance.new("UIPadding", p)
	pp.PaddingLeft = UDim.new(0, 2)
	pp.PaddingRight = UDim.new(0, 4)

	table.insert(pages, p)
	table.insert(tabs, b)

	b.MouseButton1Click:Connect(function()
		for i, pg in ipairs(pages) do
			pg.Visible = (pg == p)
			tabs[i].BackgroundColor3 = (pg == p) and Color3.fromRGB(30, 70, 45) or Color3.fromRGB(22, 22, 22)
		end
		curTab = p
	end)

	return p
end

local function mkButton(page, text, cb, col)
	local b = Instance.new("TextButton", page)
	b.Size = UDim2.new(1, 0, 0, 22)
	b.BackgroundColor3 = col or Color3.fromRGB(24, 24, 24)
	b.TextColor3 = Color3.fromRGB(215, 215, 215)
	b.Font = Enum.Font.Code
	b.TextSize = 11
	b.Text = text
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 5)
	b.MouseButton1Click:Connect(function()
		local ok, err = pcall(cb)
		if not ok then log("err: " .. tostring(err)) end
	end)
	return b
end

local st = {
	espPlayers = false, espEnemies = false, espRes = false, espChests = false, espNpcs = false, espWaypoints = false,
	autoFarm = false, autoCoco = false, autoBones = false, chestOnly = false,
	autoAttack = false, hitTp = false, useHitbox = true, noDummies = true, bestWeapon = false, radius = 40, cooldown = 0.35,
	autoFish = false, autoReel = true,
	autoQuest = false, autoDungeon = false, rareAlerts = false,
	autoEat = false, eatAt = 45,
	speed = 16, jump = 50, infJump = false, noclip = false,
}

local function mkToggle(page, text, key, cb)
	local b = mkButton(page, text .. ": OFF", function()
		st[key] = not st[key]
		b.Text = text .. ": " .. (st[key] and "ON" or "OFF")
		b.BackgroundColor3 = st[key] and Color3.fromRGB(30, 70, 45) or Color3.fromRGB(24, 24, 24)
		if cb then pcall(cb, st[key]) end
	end)
	return b
end

local function mkSlider(page, text, key, min, max, step, apply)
	local wrap = Instance.new("Frame", page)
	wrap.Size = UDim2.new(1, 0, 0, 34)
	wrap.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
	Instance.new("UICorner", wrap).CornerRadius = UDim.new(0, 5)
	local lbl = Instance.new("TextLabel", wrap)
	lbl.BackgroundTransparency = 1
	lbl.Size = UDim2.new(1, -10, 0, 14)
	lbl.Position = UDim2.new(0, 6, 0, 1)
	lbl.Font = Enum.Font.Code
	lbl.TextSize = 10
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextColor3 = Color3.fromRGB(200, 200, 200)
	lbl.Text = text .. ": " .. tostring(st[key])
	local bar = Instance.new("TextButton", wrap)
	bar.Size = UDim2.new(1, -12, 0, 10)
	bar.Position = UDim2.new(0, 6, 0, 18)
	bar.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
	bar.Text = ""
	Instance.new("UICorner", bar).CornerRadius = UDim.new(0, 5)
	local fill = Instance.new("Frame", bar)
	fill.Size = UDim2.new((st[key] - min) / (max - min), 0, 1, 0)
	fill.BackgroundColor3 = Color3.fromRGB(80, 170, 110)
	Instance.new("UICorner", fill).CornerRadius = UDim.new(0, 5)

	local down = false
	local function setFromX(x)
		local rel = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
		local v = math.floor((min + rel * (max - min)) / step + 0.5) * step
		st[key] = v
		fill.Size = UDim2.new(rel, 0, 1, 0)
		lbl.Text = text .. ": " .. tostring(v)
		if apply then pcall(apply, v) end
	end
	bar.MouseButton1Down:Connect(function()
		down = true
		setFromX(UIS:GetMouseLocation().X)
	end)
	UIS.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then down = false end
	end)
	UIS.InputChanged:Connect(function(i)
		if down and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			setFromX(i.Position.X)
		end
	end)
	return wrap
end

local function mkLabel(page, text)
	local l = Instance.new("TextLabel", page)
	l.BackgroundTransparency = 1
	l.Size = UDim2.new(1, 0, 0, 16)
	l.Font = Enum.Font.Code
	l.TextSize = 10
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.TextColor3 = Color3.fromRGB(140, 140, 140)
	l.Text = text
	return l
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

-- ==== ESP с диффами ====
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
local function espClear()
	for p in pairs(espSet) do espRemove(p) end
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
local function resParts(chestOnly)
	local out = {}
	local spawns = workspace:FindFirstChild("ResourceSpawns")
	if not spawns then return out end
	for _, area in ipairs(spawns:GetChildren()) do
		if not chestOnly or area.Name == "ALL CHESTS" then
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
	end
	return out
end
task.spawn(function()
	while SG.Parent do
		task.wait(1)
		if st.autoFarm or st.autoCoco or st.autoBones or st.espRes or st.espChests or st.autoQuest then
			resCache = resParts(false)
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
local function nearestRes(filter)
	return nearestFrom(resCache, filter)
end

-- ==== оружие ====
local function weaponScore(t)
	local d = t:FindFirstChild("Damage")
	if d and d:IsA("ValueBase") then return d.Value end
	return 0
end
local function bestWeapon()
	local c = char()
	if c and c:FindFirstChildOfClass("Tool") and weaponScore(c:FindFirstChildOfClass("Tool")) > 0 then
		return c:FindFirstChildOfClass("Tool")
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
				table.insert(res, { p0 = d.Part0, p1 = d.Part1, c0 = d.C0, c1 = d.C1, parent = d.Parent, cls = d.ClassName })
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
		local inst
		for _, d in ipairs(j.parent:GetDescendants()) do
			if d:IsA("JointInstance") and d.Part0 == j.p0 and d.Part1 == j.p1 then inst = d break end
		end
		if inst then pcall(function() inst:Destroy() end) end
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
			if j.p0 and j.p1 then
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

-- ==== ресурсы/инструменты ====
local function bestTool(cat)
	local names = { "Scarletsteel Pickaxe", "Eternium Pickaxe", "Mystical Pickaxe", "Radiant Pickaxe", "Steel Pickaxe", "Rusty Pickaxe" }
	if cat == "wood" then names = { "Eternium Axe", "Mystical Axe", "Radiant Axe", "Steel Axe", "Rusty Hatchet" } end
	if cat == "scissors" then names = { "Jolly Scissors", "Scissors" } end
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

-- ==== еда ====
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
local fishTarget = nil

local function digits(s)
	local d = tostring(s):gsub("%D", "")
	local n = tonumber(d)
	if n and n > 0 then return n end
	return nil
end
local function fishGui()
	local pg = LP:FindFirstChild("PlayerGui")
	return pg and pg:FindFirstChild("FishingGui")
end
local function fishList()
	local fg = fishGui()
	if not fg then return {} end
	local out = {}
	for _, d in ipairs(fg:GetDescendants()) do
		if (d:IsA("TextButton") or d:IsA("ImageButton")) and d.Name ~= "Background" and d.Name ~= "Skip" then
			local n
			for _, t in ipairs(d:GetDescendants()) do
				if t:IsA("TextLabel") or t:IsA("TextButton") then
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
			if n then table.insert(out, { b = d, n = math.clamp(n, 1, 500) }) end
		end
	end
	table.sort(out, function(a, b) return a.n < b.n end)
	return out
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
local function goFishArea(areaName, fishName)
	local area = FISH_TYPES and FISH_TYPES:FindFirstChild(areaName)
	if not area then notify("нет водоёма " .. areaName) return end
	local rod = rodFor((area:FindFirstChild("RequiredRodType") or {}).Value)
	if rod then equip(rod) log("род: " .. rod.Name) else log("нет удочки для " .. areaName) end
	local wp = waypoint(areaName)
	if wp then tp(wp.Position) log("тп -> " .. areaName) else log("нет вейпоинта: " .. areaName) end
	fishTarget = fishName
	st.autoFish = true
	notify("рыбачу: " .. areaName)
end
local function goFish(fishName)
	local area = fishArea(fishName)
	if not area then notify("не знаю такую рыбу: " .. tostring(fishName)) return end
	goFishArea(area.Name, fishName)
end

task.spawn(function()
	local emptyChecks, bgWas = 0, false
	while SG.Parent do
		task.wait(0.12)
		if not st.autoFish then bgWas = false continue end
		local fg = fishGui()
		if not fg then bgWas = false task.wait(0.3) continue end
		local bg = fg:FindFirstChild("Background")
		if bg and bg.Visible and not bgWas then clickBtn(bg) end
		bgWas = bg and bg.Visible or false
		local list = fishList()
		if #list == 0 then
			emptyChecks += 1
			if emptyChecks > 8 then
				local sk = fg:FindFirstChild("Skip")
				if st.autoReel and sk and sk.Visible then clickBtn(sk) end
			end
			task.wait(0.25)
			continue
		end
		emptyChecks = 0
		local pick = list[1]
		for i = 1, pick.n do
			if not pick.b.Parent or not st.autoFish then break end
			pcall(function() firesignal(pick.b.MouseButton1Click) end)
			if i % 20 == 0 then task.wait() end
		end
		local t0 = os.clock()
		while pick.b.Parent and os.clock() - t0 < 0.5 do task.wait() end
		if pick.b.Parent then
			for _ = 1, 2 do
				pcall(function() firesignal(pick.b.MouseButton1Click) end)
				task.wait(0.04)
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

-- ==== авто-данж ====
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
		for _, m in ipairs(dungeons) do
			if dungeonOn[m] and not anyRunning() then
				local ok, miss = hasRequired(m)
				if ok then startDungeon(m) else log("нет ключа: " .. tostring(miss)) end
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
			if st.jump ~= 50 or h.JumpPower ~= st.jump then
				if h.UseJumpPower then
					if h.JumpPower ~= st.jump then h.JumpPower = st.jump end
				elseif h.JumpHeight ~= st.jump / 7 then
					h.JumpHeight = st.jump / 7
				end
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

-- ESP обновление раз в секунду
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

-- прыжок / noclip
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

-- ==== вкладки ====
local pgEsp = mkTab("ESP")
mkToggle(pgEsp, "Игроки", "espPlayers")
mkToggle(pgEsp, "Враги", "espEnemies")
mkToggle(pgEsp, "Ресурсы", "espRes")
mkToggle(pgEsp, "Сундуки", "espChests")
mkToggle(pgEsp, "НПС", "espNpcs")
mkToggle(pgEsp, "Вейпоинты", "espWaypoints")

local pgFarm = mkTab("Фарм")
mkToggle(pgFarm, "Авто-фарм", "autoFarm")
mkToggle(pgFarm, "Только сундуки", "chestOnly")
mkToggle(pgFarm, "Авто-кокосы", "autoCoco")
mkToggle(pgFarm, "Авто-кости", "autoBones")
mkToggle(pgFarm, "Авто-еда", "autoEat")
mkSlider(pgFarm, "Порог HP, %", "eatAt", 10, 90, 5)
mkButton(pgFarm, "Сбросить чёрный список", function() badRes = {} log("список сброшен") end)

local pgFight = mkTab("Бой")
mkToggle(pgFight, "Авто-удар", "autoAttack")
mkToggle(pgFight, "Хитбокс в цель", "hitTp")
mkToggle(pgFight, "Двигать хитбокс", "useHitbox")
mkToggle(pgFight, "Лучшее оружие", "bestWeapon")
mkToggle(pgFight, "Игнор манекенов", "noDummies")
mkSlider(pgFight, "Радиус", "radius", 10, 200, 5)
mkSlider(pgFight, "Кулдаун", "cooldown", 0.1, 2, 0.05)

local pgFish = mkTab("Рыбалка")
mkToggle(pgFish, "Авто-рыбалка", "autoFish")
mkToggle(pgFish, "Авто-подсечка", "autoReel")
mkButton(pgFish, "Погода", function()
	local w = weatherNow()
	log("дождь: " .. tostring(w.rain) .. " | затмение: " .. tostring(w.eclipse) .. " | звездопад: " .. tostring(w.starfall))
end)
mkButton(pgFish, "Индекс рыб в консоль", function()
	if not FISH_TYPES then log("нет WaterTypes") return end
	for _, area in ipairs(FISH_TYPES:GetChildren()) do
		local f = area:FindFirstChild("Fish")
		if f then
			local names = {}
			for _, fish in ipairs(f:GetChildren()) do
				local tag = ""
				if fish:GetAttribute("RainOnly") or fish:FindFirstChild("RainOnly") then tag = " [дождь]" end
				if fish:GetAttribute("EclipseOnly") or fish:FindFirstChild("EclipseOnly") then tag = " [затмение]" end
				local cc = ITEMS and ITEMS:FindFirstChild(fish.Name) and ITEMS[fish.Name]:FindFirstChild("CatchClicks")
				table.insert(names, fish.Name .. tag .. (cc and (" x" .. cc.Value) or ""))
			end
			log(area.Name .. ": " .. table.concat(names, ", "))
		end
	end
end)
mkLabel(pgFish, "водоёмы:")
for _, area in ipairs(FISH_TYPES and FISH_TYPES:GetChildren() or {}) do
	local rod = area:FindFirstChild("RequiredRodType")
	mkButton(pgFish, area.Name .. "  [" .. (rod and rod.Value or "?") .. "]", function() goFishArea(area.Name) end)
end

local pgQuest = mkTab("Квесты")
local function qremote(name)
	local q = RS:FindFirstChild("Quests")
	return q and q:FindFirstChild(name)
end
mkToggle(pgQuest, "Авто-квест", "autoQuest")
mkButton(pgQuest, "Показать все квесты", function() firesig(qremote("RevealQuests")) end)
mkButton(pgQuest, "Реролл дейликов", function() firesig(qremote("RerollDailyQuests")) end)
mkButton(pgQuest, "Выбрать дейлики заново", function()
	for _, slot in ipairs({ "Easy1", "Easy2", "Easy3", "Hard1", "Hard2", "Diabolical1" }) do
		firesig(qremote("SelectDailyQuest"), slot)
	end
end)

local pgDung = mkTab("Данжи")
mkToggle(pgDung, "Авто-вход", "autoDungeon")
mkButton(pgDung, "Статус зон", function()
	local areas = workspace:FindFirstChild("Areas")
	for _, a in ipairs(areas and areas:GetChildren() or {}) do
		local r = a:FindFirstChild("Running")
		local b = a:FindFirstChild("BossSpawned")
		if r or b then
			log(a.Name .. " run=" .. tostring(r and r.Value) .. " boss=" .. tostring(b and b.Value))
		end
	end
end)
mkLabel(pgDung, "подземелья:")
for _, m in ipairs(dungeons) do
	local btn = mkButton(pgDung, m.Name .. ": OFF", function()
		dungeonOn[m] = not dungeonOn[m]
		btn.Text = m.Name .. ": " .. (dungeonOn[m] and "ON" or "OFF")
		btn.BackgroundColor3 = dungeonOn[m] and Color3.fromRGB(30, 70, 45) or Color3.fromRGB(24, 24, 24)
	end)
end
mkToggle(pgDung, "Алерты редких спавнов", "rareAlerts")

local pgMove = mkTab("Движение")
mkSlider(pgMove, "Скорость", "speed", 16, 200, 2)
mkSlider(pgMove, "Прыжок", "jump", 50, 300, 5)
mkToggle(pgMove, "Беск. прыжок", "infJump")
mkToggle(pgMove, "Noclip", "noclip")
mkButton(pgMove, "Сброс скорости", function()
	st.speed, st.jump = 16, 50
	local h = hum()
	if h then h.WalkSpeed = 16 if h.UseJumpPower then h.JumpPower = 50 end end
end)

local pgTp = mkTab("ТП")
local function tpList(folder, title)
	mkLabel(pgTp, title)
	for _, m in ipairs(folder and folder:GetChildren() or {}) do
		local part = m:FindFirstChild("TriggerPart") or m:FindFirstChildWhichIsA("BasePart")
		if part then mkButton(pgTp, m.Name, function() tp(part.Position) log("тп: " .. m.Name) end) end
	end
end
tpList(workspace:FindFirstChild("TeleportWaypoints"), "вейпоинты")
mkLabel(pgTp, "нпс")
local npcsF = workspace:FindFirstChild("NPCs")
for _, n in ipairs(npcsF and npcsF:GetChildren() or {}) do
	local part = n:FindFirstChild("HumanoidRootPart") or n:FindFirstChildWhichIsA("BasePart")
	if part then mkButton(pgTp, n.Name, function() tp(part.Position) log("тп к " .. n.Name) end) end
end

tabs[1].MouseButton1Click:Fire()
log("готов, " .. BUILD)
