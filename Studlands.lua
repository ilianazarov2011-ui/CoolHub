--[[ Studlands.lua — CoolHub · FE
     BUILD: 2026-12-09 · studlands-base
     Карта: workspace.Areas / TeleportWaypoints / ResourceSpawns ]]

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
	for j = 1, 4 do
		pgs[j].Visible = (j == idx)
		tabs[j].BackgroundColor3 = (j == idx) and Color3.fromRGB(245, 245, 245) or Color3.fromRGB(24, 24, 24)
		tabs[j].TextColor3 = (j == idx) and Color3.fromRGB(10, 10, 10) or Color3.fromRGB(215, 215, 215)
	end
end

for i, n in ipairs({ "ESP", "Фарм и Бой", "Движение", "Телепорты" }) do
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
	local st = Instance.new("UIStroke", b) st.Color = w and Color3.new(1, 1, 1) or Color3.fromRGB(65, 65, 65) st.Thickness = 1 return b
end
local function tog(b, s, t) b.Text = t .. (s and ": ON" or ": OFF") b.BackgroundColor3 = s and Color3.fromRGB(245, 245, 245) or Color3.fromRGB(24, 24, 24) b.TextColor3 = s and Color3.fromRGB(10, 10, 10) or Color3.fromRGB(240, 240, 240) end

local st = {
	enemies = true, resources = true, chests = true, npcs = false, portals = true, players = true,
	hitbox = false, hitboxScale = 3, noCd = false, autoSwing = false,
	autoChest = false, autoRes = false, autoFish = false,
	spd = false, noclip = false, fly = false, antiVoid = false, antiAfk = false, bright = false
}

local COL = {
	enemies = Color3.fromRGB(255, 92, 92), resources = Color3.fromRGB(120, 220, 255), chests = Color3.fromRGB(255, 205, 70),
	npcs = Color3.fromRGB(150, 255, 160), portals = Color3.fromRGB(200, 130, 255), players = Color3.new(1, 1, 1)
}

local function char() local c = LP.Character if c and c.Parent then return c end end
local function hrp() local c = char() return c and c:FindFirstChild("HumanoidRootPart") end
local function hum() local c = char() return c and c:FindFirstChildOfClass("Humanoid") end
local function dist(p) local r = hrp() if not r then return math.huge end return (r.Position - p).Magnitude end

local function tp(pos, label)
	local r, h = hrp(), hum()
	if not r then return end
	r.CFrame = CFrame.new(pos + Vector3.new(0, 4, 0))
	if h then pcall(function() h:ChangeState(Enum.HumanoidStateType.Freefall) end) end
	addHubStat("teleports")
	if label then notify("Телепорт: " .. label) end
end

--==================== ESP ====================
local tagged = {}
local function clearTag(o)
	local d = tagged[o]
	if not d then return end
	pcall(function() if d.hl then d.hl:Destroy() end end)
	pcall(function() if d.bb then d.bb:Destroy() end end)
	tagged[o] = nil
end
local function clearCat(cat)
	for o, d in pairs(tagged) do if d.cat == cat then clearTag(o) end end
end
local function partOf(o)
	if o:IsA("BasePart") then return o end
	if o:IsA("Model") then return o.PrimaryPart or o:FindFirstChildWhichIsA("BasePart") end
end

local function tagObj(o, cat, txt)
	if tagged[o] then tagged[o].bb.TextLabel.Text = txt return end
	local pt = partOf(o)
	if not pt then return end
	local col = COL[cat] or Color3.new(1, 1, 1)
	local hl = Instance.new("Highlight")
	hl.Adornee = o hl.FillColor = col hl.FillTransparency = 0.65 hl.OutlineColor = col hl.OutlineTransparency = 0
	hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	pcall(function() hl.Parent = o end)
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.new(0, 150, 0, 22) bb.StudsOffset = Vector3.new(0, 2.4, 0) bb.AlwaysOnTop = true bb.MaxDistance = 3000
	local tl = Instance.new("TextLabel", bb)
	tl.Size = UDim2.new(1, 0, 1, 0) tl.BackgroundTransparency = 1 tl.Text = txt tl.TextScaled = true
	tl.Font = Enum.Font.GothamBold tl.TextColor3 = col tl.TextStrokeTransparency = 0.5
	pcall(function() bb.Parent = pt end)
	tagged[o] = { hl = hl, bb = bb, cat = cat }
end

local function gather(folder, out, cap, cat, labelFn)
	if not folder or not folder.Parent then return end
	local n = 0
	for _, inst in ipairs(folder:GetDescendants()) do
		if n >= cap then break end
		if inst:IsA("Model") or inst:IsA("BasePart") then
			local pt = partOf(inst)
			if pt then
				local d = dist(pt.Position)
				if d <= 4000 then out[#out + 1] = { obj = inst, cat = cat, d = d, l = labelFn(inst) } n += 1 end
			end
		end
	end
end

local function refreshEsp()
	local list = {}
	if st.enemies then
		local areas = workspace:FindFirstChild("Areas")
		if areas then for _, a in ipairs(areas:GetChildren()) do
			local e = a:FindFirstChild("Enemies")
			if e then gather(e, list, 40, "enemies", function(i)
				local h = i:FindFirstChildOfClass("Humanoid")
				return i.Name .. " [" .. tostring(h and math.floor(h.Health) or "?") .. "]"
			end) end
		end end
	end
	if st.resources then
		local s = workspace:FindFirstChild("ResourceSpawns")
		if s then for _, a in ipairs(s:GetChildren()) do
			if a.Name ~= "ALL CHESTS" then for _, r in ipairs(a:GetChildren()) do
				local c = r:FindFirstChild("CurrentResources")
				if c then gather(c, list, 60, "resources", function(i) return i.Name end) end
			end end
		end end
	end
	if st.chests then
		local s = workspace:FindFirstChild("ResourceSpawns")
		local c = s and s:FindFirstChild("ALL CHESTS")
		if c then gather(c, list, 40, "chests", function() return "Сундук" end) end
	end
	if st.npcs then gather(workspace:FindFirstChild("NPCs"), list, 25, "npcs", function(i) return i.Name end) end
	if st.portals then
		local p = workspace:FindFirstChild("Portals")
		if p then for _, o in ipairs(p:GetChildren()) do
			local pt = o:FindFirstChild("Portal")
			if pt then list[#list + 1] = { obj = o, cat = "portals", d = dist(pt.Position), l = o.Name } end
		end end
	end
	if st.players then
		for _, pl in ipairs(P:GetPlayers()) do
			if pl ~= LP and pl.Character then
				local r = pl.Character:FindFirstChild("HumanoidRootPart")
				if r then list[#list + 1] = { obj = pl.Character, cat = "players", d = dist(r.Position), l = pl.Name } end
			end
		end
	end
	table.sort(list, function(a, b) return a.d < b.d end)
	local seen = {}
	for _, it in ipairs(list) do
		seen[it.obj] = true
		pcall(tagObj, it.obj, it.cat, it.l .. "  " .. math.floor(it.d) .. "м")
	end
	for o in pairs(tagged) do if not seen[o] or not o.Parent then clearTag(o) end end
end

-- === ВКЛАДКА 1: ESP ===
local eB, rB, cB, nB, pB, plB = {}, {}, {}, {}, {}, {}
local function espBtn(parent, text, key)
	local b = btn(parent, text .. ": ON", true)
	bind(b.MouseButton1Click, function()
		st[key] = not st[key]
		tog(b, st[key], text)
		if not st[key] then clearCat(key) end
	end)
	return b
end
espBtn(pgs[1], "Враги", "enemies")
espBtn(pgs[1], "Ресурсы", "resources")
espBtn(pgs[1], "Сундуки", "chests")
espBtn(pgs[1], "НПС", "npcs")
espBtn(pgs[1], "Порталы", "portals")
espBtn(pgs[1], "Игроки", "players")

-- === ВКЛАДКА 2: ФАРМ И БОЙ ===
local bSwing = btn(pgs[2], "Авто-удар: OFF", true)
local bCd = btn(pgs[2], "Убрать кулдаун: OFF", false)
local bHit = btn(pgs[2], "Хитбокс меча: OFF", false)
local bChest = btn(pgs[2], "Авто-сундуки: OFF", false)
local bRes = btn(pgs[2], "Авто-ресурсы: OFF", false)
local bFish = btn(pgs[2], "Авто-рыбалка [тест]: OFF", false)

local szRow = Instance.new("Frame", pgs[2])
szRow.Size = UDim2.new(1, 0, 0, 32) szRow.BackgroundColor3 = Color3.fromRGB(24, 24, 24)
Instance.new("UICorner", szRow).CornerRadius = UDim.new(0, 7)
local szSt = Instance.new("UIStroke", szRow) szSt.Color = Color3.fromRGB(65, 65, 65) szSt.Thickness = 1

local bMin = Instance.new("TextButton", szRow)
bMin.Size = UDim2.new(0, 44, 1, 0) bMin.Text = "-1" bMin.Font = Enum.Font.GothamBlack bMin.TextSize = 11
bMin.BackgroundColor3 = Color3.fromRGB(36, 36, 36) bMin.TextColor3 = Color3.new(1, 1, 1)
Instance.new("UICorner", bMin).CornerRadius = UDim.new(0, 7)

local szBox = Instance.new("TextBox", szRow)
szBox.Size = UDim2.new(1, -142, 1, 0) szBox.Position = UDim2.new(0, 46, 0, 0) szBox.BackgroundTransparency = 1
szBox.TextColor3 = Color3.fromRGB(245, 245, 245) szBox.Font = Enum.Font.GothamBold szBox.TextSize = 11
szBox.Text = "x" .. st.hitboxScale szBox.PlaceholderText = "1 - 10"

local bMax = Instance.new("TextButton", szRow)
bMax.Size = UDim2.new(0, 44, 1, 0) bMax.Position = UDim2.new(1, -92, 0, 0) bMax.Text = "x10" bMax.Font = Enum.Font.GothamBlack bMax.TextSize = 11
bMax.BackgroundColor3 = Color3.fromRGB(45, 45, 45) bMax.TextColor3 = Color3.fromRGB(255, 215, 70)
Instance.new("UICorner", bMax).CornerRadius = UDim.new(0, 7)

local bPls = Instance.new("TextButton", szRow)
bPls.Size = UDim2.new(0, 44, 1, 0) bPls.Position = UDim2.new(1, -44, 0, 0) bPls.Text = "+1" bPls.Font = Enum.Font.GothamBlack bPls.TextSize = 11
bPls.BackgroundColor3 = Color3.fromRGB(245, 245, 245) bPls.TextColor3 = Color3.fromRGB(10, 10, 10)
Instance.new("UICorner", bPls).CornerRadius = UDim.new(0, 7)

local function setScale(v)
	st.hitboxScale = math.clamp(math.floor(tonumber(v) or st.hitboxScale), 1, 10)
	szBox.Text = "x" .. st.hitboxScale
end
bind(bMin.MouseButton1Click, function() setScale(st.hitboxScale - 1) end)
bind(bPls.MouseButton1Click, function() setScale(st.hitboxScale + 1) end)
bind(bMax.MouseButton1Click, function() setScale(10) end)
bind(szBox.FocusLost, function() setScale((szBox.Text:gsub("x", ""))) end)

bind(bSwing.MouseButton1Click, function() st.autoSwing = not st.autoSwing tog(bSwing, st.autoSwing, "Авто-удар") end)
bind(bChest.MouseButton1Click, function() st.autoChest = not st.autoChest tog(bChest, st.autoChest, "Авто-сундуки") end)
bind(bRes.MouseButton1Click, function() st.autoRes = not st.autoRes tog(bRes, st.autoRes, "Авто-ресурсы") end)
bind(bFish.MouseButton1Click, function() st.autoFish = not st.autoFish tog(bFish, st.autoFish, "Авто-рыбалка [тест]") end)

local hbBase, cdBase = setmetatable({}, { __mode = "k" }), setmetatable({}, { __mode = "k" })
local CD_FIELDS = { "Cooldown", "Cooldown2", "Endlag", "ChargeTime", "ReloadTime" }

local function hitboxOf(t) return t:FindFirstChild("HitBox") or t:FindFirstChild("Hitbox") or t:FindFirstChild("HitboxPart") end

local function applyHit(t)
	local hb = hitboxOf(t)
	if not hb or not hb:IsA("BasePart") then return end
	if not hbBase[hb] then hbBase[hb] = hb.Size end
	pcall(function()
		hb.Size = hbBase[hb] * st.hitboxScale
		hb.CanCollide = false hb.CanTouch = true hb.Transparency = 0.85
	end)
end

local function restoreHit(t)
	local hb = hitboxOf(t)
	if not hb then return end
	if hbBase[hb] then pcall(function() hb.Size = hbBase[hb] end) hbBase[hb] = nil end
end

local function applyCd(t)
	local store = cdBase[t]
	if not store then store = {} cdBase[t] = store end
	for _, f in ipairs(CD_FIELDS) do
		local v = t:FindFirstChild(f)
		if v and v:IsA("ValueBase") and type(v.Value) == "number" then
			if store[f] == nil then store[f] = v.Value end
			pcall(function() v.Value = 0 end)
		end
	end
end

local function restoreCd(t)
	local store = cdBase[t]
	if not store then return end
	for f, v in pairs(store) do
		local o = t:FindFirstChild(f)
		if o and o:IsA("ValueBase") then pcall(function() o.Value = v end) end
	end
	cdBase[t] = nil
end

bind(bCd.MouseButton1Click, function()
	st.noCd = not st.noCd tog(bCd, st.noCd, "Убрать кулдаун")
	local c = char() local t = c and c:FindFirstChildOfClass("Tool")
	if t then if st.noCd then applyCd(t) else restoreCd(t) end end
end)

bind(bHit.MouseButton1Click, function()
	st.hitbox = not st.hitbox tog(bHit, st.hitbox, "Хитбокс меча")
	local c = char() local t = c and c:FindFirstChildOfClass("Tool")
	if t then if st.hitbox then applyHit(t) else restoreHit(t) end end
end)

-- === ВКЛАДКА 3: ДВИЖЕНИЕ ===
local bSpd = btn(pgs[3], "Скорость 40: OFF", true)
local bNc = btn(pgs[3], "Сквозь стены: OFF", false)
local bFly = btn(pgs[3], "Полёт: OFF", false)
local bVoid = btn(pgs[3], "Защита от пустоты: OFF", false)
local bAfk = btn(pgs[3], "Анти-АФК: OFF", false)
local bLight = btn(pgs[3], "Яркая сцена: OFF", false)

local origLight = nil
local flyBV, flyBG

bind(bSpd.MouseButton1Click, function()
	st.spd = not st.spd tog(bSpd, st.spd, "Скорость 40")
	local h = hum() if h and not st.spd then h.WalkSpeed = 16 end
end)
bind(bNc.MouseButton1Click, function()
	st.noclip = not st.noclip tog(bNc, st.noclip, "Сквозь стены")
	if not st.noclip and char() then for _, v in ipairs(char():GetDescendants()) do if v:IsA("BasePart") then v.CanCollide = true end end end
end)
bind(bVoid.MouseButton1Click, function()
	st.antiVoid = not st.antiVoid tog(bVoid, st.antiVoid, "Защита от пустоты")
	if st.antiVoid then pcall(function() workspace.FallenPartsDestroyHeight = -500 end) end
end)
bind(bAfk.MouseButton1Click, function() st.antiAfk = not st.antiAfk tog(bAfk, st.antiAfk, "Анти-АФК") end)
bind(bLight.MouseButton1Click, function()
	st.bright = not st.bright tog(bLight, st.bright, "Яркая сцена")
	if st.bright then
		origLight = origLight or { b = Light.Brightness, t = Light.ClockTime, a = Light.Ambient }
		Light.Brightness = 2 Light.ClockTime = 14 Light.Ambient = Color3.fromRGB(160, 160, 160)
	elseif origLight then
		Light.Brightness = origLight.b Light.ClockTime = origLight.t Light.Ambient = origLight.a
	end
end)
bind(bFly.MouseButton1Click, function()
	st.fly = not st.fly tog(bFly, st.fly, "Полёт")
	local c = char() local r = c and c:FindFirstChild("HumanoidRootPart") local h = c and c:FindFirstChildOfClass("Humanoid")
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

-- === ВКЛАДКА 4: ТЕЛЕПОРТЫ ===
local tpBtn = btn(pgs[4], "Обновить список точек", true)
local tpList = Instance.new("Frame", pgs[4])
tpList.Size = UDim2.new(1, 0, 0, 0)
tpList.AutomaticSize = Enum.AutomaticSize.Y
tpList.BackgroundTransparency = 1
Instance.new("UIListLayout", tpList).Padding = UDim.new(0, 4)

local function buildDests()
	local list = {}
	local wp = workspace:FindFirstChild("TeleportWaypoints")
	if wp then for _, m in ipairs(wp:GetChildren()) do
		local p = m:FindFirstChild("TriggerPart")
		if p and p:IsA("BasePart") then list[#list + 1] = { n = m.Name, p = p.Position, k = "точка" } end
	end end
	local ar = workspace:FindFirstChild("Areas")
	if ar then for _, a in ipairs(ar:GetChildren()) do
		local sm = a:FindFirstChild("Spawn")
		local sp = sm and sm:FindFirstChild("Spawn")
		if sp and sp:IsA("BasePart") then list[#list + 1] = { n = a.Name, p = sp.Position, k = a:GetAttribute("CanWarp") and "зона" or "зона*" } end
	end end
	local po = workspace:FindFirstChild("Portals")
	if po then for _, o in ipairs(po:GetChildren()) do
		local p = o:FindFirstChild("Portal")
		if p and p:IsA("BasePart") then list[#list + 1] = { n = o.Name, p = p.Position, k = "портал" } end
	end end
	table.sort(list, function(a, b) return a.n < b.n end)
	return list
end

local function rebuildDests()
	for _, c in ipairs(tpList:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
	local d = buildDests()
	if #d == 0 then
		local l = Instance.new("TextLabel", tpList)
		l.Size = UDim2.new(1, 0, 0, 20) l.BackgroundTransparency = 1 l.Text = "Точки не найдены"
		l.Font = Enum.Font.Gotham l.TextSize = 10 l.TextColor3 = Color3.fromRGB(150, 155, 165) l.TextXAlignment = Enum.TextXAlignment.Left
		return
	end
	for _, e in ipairs(d) do
		local b = Instance.new("TextButton", tpList)
		b.Size = UDim2.new(1, 0, 0, 26) b.BackgroundColor3 = Color3.fromRGB(20, 20, 20) b.Text = ""
		Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
		local l = Instance.new("TextLabel", b)
		l.Size = UDim2.new(1, -60, 1, 0) l.Position = UDim2.new(0, 8, 0, 0) l.BackgroundTransparency = 1
		l.Text = e.n l.Font = Enum.Font.GothamBold l.TextSize = 10 l.TextColor3 = Color3.fromRGB(235, 235, 235)
		l.TextXAlignment = Enum.TextXAlignment.Left l.TextTruncate = Enum.TextTruncate.AtEnd
		local k = Instance.new("TextLabel", b)
		k.Size = UDim2.new(0, 52, 1, 0) k.Position = UDim2.new(1, -56, 0, 0) k.BackgroundTransparency = 1
		k.Text = e.k k.Font = Enum.Font.Gotham k.TextSize = 9 k.TextColor3 = Color3.fromRGB(130, 136, 146)
		k.TextXAlignment = Enum.TextXAlignment.Right
		bind(b.MouseButton1Click, function() tp(e.p, e.n) end)
	end
end
bind(tpBtn.MouseButton1Click, rebuildDests)
rebuildDests()

--==================== ЛОГИКА ====================
local lastSafe = CFrame.new(0, 35, 0)
local espT, farmT, fishT = 0, 0, 0

local function nearest(folder)
	local best, bd = nil, math.huge
	if not folder then return nil end
	for _, i in ipairs(folder:GetDescendants()) do
		if i:IsA("Model") or i:IsA("BasePart") then
			local p = partOf(i)
			if p then local d = dist(p.Position) if d < bd then best, bd = p, d end end
		end
	end
	return best, bd
end

local function nearestChest()
	local s = workspace:FindFirstChild("ResourceSpawns")
	return nearest(s and s:FindFirstChild("ALL CHESTS"))
end

local function nearestRes()
	local s = workspace:FindFirstChild("ResourceSpawns")
	if not s then return nil end
	local best, bd = nil, math.huge
	for _, a in ipairs(s:GetChildren()) do
		if a.Name ~= "ALL CHESTS" then for _, r in ipairs(a:GetChildren()) do
			local c = r:FindFirstChild("CurrentResources")
			if c then local p, d = nearest(c) if p and d < bd then best, bd = p, d end end
		end end
	end
	return best, bd
end

local function activate()
	local c = char() if not c then return end
	local t = c:FindFirstChildOfClass("Tool")
	if not t then
		local bp = LP:FindFirstChild("Backpack")
		local bt = bp and bp:FindFirstChildOfClass("Tool")
		if bt then local h = hum() if h then pcall(function() bt.Parent = c end) end t = bt end
	end
	if t then pcall(function() t:Activate() end) end
end

local remotes = RS:FindFirstChild("ClientRemotes")
local catchFish = remotes and remotes:FindFirstChild("Character") and remotes.Character:FindFirstChild("CatchFish")

local hbConn
hbConn = bind(Run.Heartbeat, function(dt)
	if not SG.Parent then hbConn:Disconnect() return end
	local c, r, h = char(), hrp(), hum()
	if not r or not h then return end

	if h.FloorMaterial ~= Enum.Material.Air and r.Position.Y > 0 then lastSafe = r.CFrame end
	if st.antiVoid and r.Position.Y < -20 then
		r.AssemblyLinearVelocity = Vector3.zero
		r.AssemblyAngularVelocity = Vector3.zero
		r.CFrame = lastSafe + Vector3.new(0, 4, 0)
	end

	if st.spd and h.WalkSpeed < 40 then h.WalkSpeed = 40 end
	if st.noclip then for _, v in ipairs(c:GetDescendants()) do if v:IsA("BasePart") then v.CanCollide = false end end end
	if st.fly and flyBV and flyBG then
		local cam = workspace.CurrentCamera flyBG.CFrame = cam.CFrame
		flyBV.Velocity = (h.MoveDirection.Magnitude > 0) and (cam.CFrame.LookVector * 55) or Vector3.zero
	end

	for _, t in ipairs(c:GetChildren()) do
		if t:IsA("Tool") then
			if st.autoSwing then pcall(function() t:Activate() end) end
			if st.hitbox then applyHit(t) end
			if st.noCd then applyCd(t) end
		end
	end

	espT = espT + dt
	if espT >= 0.4 then
		espT = 0
		if st.enemies or st.resources or st.chests or st.npcs or st.portals or st.players then pcall(refreshEsp) end
	end

	farmT = farmT + dt
	if farmT >= 1.2 then
		farmT = 0
		if st.autoChest then
			local ch = nearestChest()
			if ch then tp(ch.Position, nil) end
		elseif st.autoRes then
			local rs, d = nearestRes()
			if rs then
				if d and d > 12 then tp(rs.Position, nil) else activate() end
			end
		end
	end

	fishT = fishT + dt
	if fishT >= 1.2 then
		fishT = 0
		if st.autoFish and catchFish then pcall(function() catchFish:FireServer() end) end
	end
end)

bind(P.LocalPlayer.Idled, function()
	if st.antiAfk then
		pcall(function()
			local vu = game:GetService("VirtualUser")
			vu:CaptureController()
			vu:ClickButton2(Vector2.new())
		end)
	end
end)

bind(LP.CharacterAdded, function(ch)
	table.clear(hbBase)
	task.wait(1)
	local h = ch:FindFirstChildOfClass("Humanoid")
	if h then h.WalkSpeed = st.spd and 40 or 16 end
	bind(ch.ChildAdded, function(o) if o:IsA("Tool") then task.wait(0.1) if st.hitbox then applyHit(o) end if st.noCd then applyCd(o) end end end)
	bind(ch.ChildRemoved, function(o) if o:IsA("Tool") then restoreHit(o) restoreCd(o) end end)
end)

bind(CB.MouseButton1Click, function()
	for _, cn in ipairs(conns) do if cn.Connected then pcall(function() cn:Disconnect() end) end end
	for o in pairs(tagged) do clearTag(o) end
	if flyBV then flyBV:Destroy() end
	if flyBG then flyBG:Destroy() end
	if origLight then Light.Brightness = origLight.b Light.ClockTime = origLight.t Light.Ambient = origLight.a end
	SG:Destroy()
end)

print("[CoolHub] Studlands · build studlands-base загружен")
