--[[ CoolHub // Studlands FE  build: 2026-12-10-10.6 ]]

local BUILD = "2026-12-10-10.6"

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
Instance.new("UIListLayout", Side).Padding = UDim.new(0, 4)
local sPad = Instance.new("UIPadding", Side) sPad.PaddingTop = UDim.new(0, 6) sPad.PaddingLeft = UDim.new(0, 6) sPad.PaddingRight = UDim.new(0, 6)

local Cont = Instance.new("Frame", Body) Cont.Size = UDim2.new(1, -150, 1, -14) Cont.Position = UDim2.new(0, 142, 0, 7) Cont.BackgroundTransparency = 1
local TABS = { "ESP", "Фарм", "Бой", "Квесты", "Движение", "Телепорты" }
local tabs, pgs = {}, {}
local function switch(idx)
	for j = 1, #TABS do
		pgs[j].Visible = (j == idx)
		tabs[j].BackgroundColor3 = (j == idx) and Color3.fromRGB(245, 245, 245) or Color3.fromRGB(24, 24, 24)
		tabs[j].TextColor3 = (j == idx) and Color3.fromRGB(10, 10, 10) or Color3.fromRGB(215, 215, 215)
	end
end

for i, n in ipairs(TABS) do
	local tb = Instance.new("TextButton", Side) tb.Size = UDim2.new(1, 0, 0, 28) tb.Text = n tb.Font = Enum.Font.GothamBold tb.TextSize = 11
	Instance.new("UICorner", tb).CornerRadius = UDim.new(0, 7) tabs[i] = tb
	local sc = Instance.new("ScrollingFrame", Cont) sc.Size = UDim2.new(1, 0, 1, 0) sc.BackgroundTransparency = 1 sc.BorderSizePixel = 0
	sc.ScrollBarThickness = 3 sc.ScrollBarImageColor3 = Color3.fromRGB(245, 245, 245) sc.AutomaticCanvasSize = Enum.AutomaticSize.Y sc.CanvasSize = UDim2.new(0, 0, 0, 0)
	Instance.new("UIListLayout", sc).Padding = UDim.new(0, 5) Instance.new("UIPadding", sc).PaddingRight = UDim.new(0, 6)
	pgs[i] = sc bind(tb.MouseButton1Click, function() switch(i) end)
end
switch(1)

local function btn(p, t, w, h)
	local b = Instance.new("TextButton", p) b.Size = UDim2.new(1, 0, 0, h or 30) b.Text = t b.Font = Enum.Font.GothamSemibold b.TextSize = 11
	b.TextWrapped = true
	b.BackgroundColor3 = w and Color3.fromRGB(245, 245, 245) or Color3.fromRGB(24, 24, 24) b.TextColor3 = w and Color3.fromRGB(10, 10, 10) or Color3.fromRGB(240, 240, 240)
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)
	local st = Instance.new("UIStroke", b) st.Color = w and Color3.new(1, 1, 1) or Color3.fromRGB(65, 65, 65) st.Thickness = 1 return b
end
local function tog(b, s, t) b.Text = t .. (s and ": ON" or ": OFF") b.BackgroundColor3 = s and Color3.fromRGB(245, 245, 245) or Color3.fromRGB(24, 24, 24) b.TextColor3 = s and Color3.fromRGB(10, 10, 10) or Color3.fromRGB(240, 240, 240) end

local st = {
	enemies = false, resources = false, chests = false, npcs = false, portals = false, players = false,
	hitbox = false, hitboxScale = 3, hitTp = false, noCd = false, autoSwing = false, reach = false, reachRange = 60,
	autoChest = false, autoRes = false, autoFish = false, autoCoco = false, autoKill = false, autoBone = false,
	boneGoal = 10, hold = false,
	killFilter = {}, autoQuest = false,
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

--==================== Клик по GUI ====================
local VU = nil
local function vu()
	VU = VU or game:GetService("VirtualUser")
	return VU
end

local function clickBtn(b)
	if not b or not b.Visible then return end
	local fired = false
	pcall(function()
		if type(firesignal) == "function" then
			firesignal(b.MouseButton1Click)
			fired = true
		end
	end)
	if fired then return end
	pcall(function()
		local v = vu()
		v:CaptureController()
		v:ClickButton1(b.AbsolutePosition + b.AbsoluteSize / 2)
	end)
end

local function clickAt(pos)
	pcall(function()
		local v = vu()
		v:CaptureController()
		v:ClickButton1(pos)
	end)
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
	local hl = Instance.new("Highlight") hl.Name = "CH_ESP" hl.Adornee = o hl.FillColor = col hl.FillTransparency = 0.65
	hl.OutlineColor = col hl.OutlineTransparency = 0 hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	pcall(function() hl.Parent = o end)
	local bb = Instance.new("BillboardGui") bb.Name = "CH_Tag" bb.Size = UDim2.new(0, 150, 0, 20) bb.StudsOffset = Vector3.new(0, 2.4, 0)
	bb.AlwaysOnTop = true bb.MaxDistance = 3000
	local tl = Instance.new("TextLabel", bb) tl.Size = UDim2.new(1, 0, 1, 0) tl.BackgroundTransparency = 1 tl.Text = txt
	tl.TextScaled = true tl.Font = Enum.Font.GothamBold tl.TextColor3 = col tl.TextStrokeTransparency = 0.5
	pcall(function() bb.Parent = pt end)
	tagged[o] = { hl = hl, bb = bb, cat = cat }
end

local function gatherFolder(folder, cat, cap, labelFn)
	if not folder then return end
	local n = 0
	for _, inst in ipairs(folder:GetDescendants()) do
		if n >= cap then break end
		if inst:IsA("Model") or inst:IsA("BasePart") then
			local pt = partOf(inst)
			if pt then tagObj(inst, cat, labelFn(inst)) n += 1 end
		end
	end
end

local function espTick()
	local areas = workspace:FindFirstChild("Areas")
	if st.enemies and areas then
		for _, a in ipairs(areas:GetChildren()) do
			gatherFolder(a:FindFirstChild("Enemies"), "enemies", 40, function(i)
				local h = i:FindFirstChildOfClass("Humanoid")
				return i.Name .. " [" .. tostring(h and math.floor(h.Health) or "?") .. "]"
			end)
		end
	end
	if st.resources then
		local sp = workspace:FindFirstChild("ResourceSpawns")
		if sp then
			for _, a in ipairs(sp:GetChildren()) do
				if a.Name ~= "ALL CHESTS" then
					for _, r in ipairs(a:GetChildren()) do
						gatherFolder(r:FindFirstChild("CurrentResources"), "resources", 30, function(i) return i.Name end)
					end
				end
			end
		end
	end
	if st.chests then
		local sp = workspace:FindFirstChild("ResourceSpawns")
		gatherFolder(sp and sp:FindFirstChild("ALL CHESTS"), "chests", 20, function() return "Сундук" end)
	end
	if st.npcs then gatherFolder(workspace:FindFirstChild("NPCs"), "npcs", 25, function(i) return i.Name end) end
	if st.portals then
		local po = workspace:FindFirstChild("Portals")
		if po then for _, o in ipairs(po:GetChildren()) do
			local pt = o:FindFirstChild("Portal")
			if pt then tagObj(o, "portals", o.Name) end
		end end
	end
	if st.players then
		for _, pl in ipairs(P:GetPlayers()) do
			if pl ~= LP and pl.Character then
				local r = pl.Character:FindFirstChild("HumanoidRootPart")
				if r then tagObj(pl.Character, "players", pl.Name .. "  " .. math.floor(dist(r.Position)) .. "м") end
			end
		end
	end
	for o in pairs(tagged) do
		local ok = false
		if o.Parent then
			local cat = tagged[o].cat
			if st[cat] then ok = true end
			if ok and cat == "resources" then
				if not o:FindFirstAncestorWhichIsA("Folder") then ok = false end
			end
		end
		if not ok then clearTag(o) end
	end
end

--==================== Бой ====================
local CD_FIELDS = { "Cooldown", "Cooldown2", "Endlag", "ChargeTime", "ReloadTime" }
local HIT_CAP = 40
local DUMMY_WORDS = { "dummy", "maneken", "манекен", "target", "spiketest", "training", "тренир", "test", "tutorial", "обучен" }

local function isDummy(name)
	local n = string.lower(name)
	for _, w in ipairs(DUMMY_WORDS) do
		if string.find(n, w, 1, true) then return true end
	end
	return false
end

-- 2 = Bonezo, 1 = любой костяной враг, 0 = не то
local function boneScore(name)
	local n = string.lower(name)
	if string.find(n, "bonezo", 1, true) then return 2 end
	if string.find(n, "skelet", 1, true) then return 1 end
	if string.find(n, "скелет", 1, true) then return 1 end
	if string.find(n, "bone", 1, true) then return 1 end
	return 0
end

local function applyCd(tool, force)
	for _, f in ipairs(CD_FIELDS) do
		local v = tool:FindFirstChild(f)
		if v and v:IsA("NumberValue") then
			if not v:GetAttribute("CH_Base") then v:SetAttribute("CH_Base", v.Value) end
			local base = v:GetAttribute("CH_Base")
			v.Value = (st.noCd or force) and 0 or base
		end
	end
end

local function restoreCd(tool)
	if tool then pcall(applyCd, tool, false) end
end

local function hitboxOf(tool)
	if not tool then return nil end
	local hb = tool:FindFirstChild("HitBox") or tool:FindFirstChild("Hitbox") or tool:FindFirstChild("HitboxPart")
	if hb then return hb end
	for _, d in ipairs(tool:GetDescendants()) do
		if d:IsA("BasePart") and string.find(string.lower(d.Name), "hit", 1, true) then return d end
	end
	return nil
end

local function jointsOf(hb)
	local out = {}
	local function scan(root)
		if not root then return end
		for _, d in ipairs(root:GetDescendants()) do
			if (d:IsA("Weld") or d:IsA("Motor6D") or d:IsA("WeldConstraint"))
				and (d.Part0 == hb or d.Part1 == hb) then
				out[#out + 1] = d
			end
		end
	end
	scan(hb.Parent)
	scan(char())
	return out
end

local function detachHitbox(hb)
	if not hb or hb:GetAttribute("CH_Joint") then return 0 end
	local list = jointsOf(hb)
	hb:SetAttribute("CH_Anch", hb.Anchored)
	hb:SetAttribute("CH_Coll", hb.CanCollide)
	hb:SetAttribute("CH_JN", #list)
	for i, j in ipairs(list) do
		hb:SetAttribute("CH_JC" .. i, j.ClassName)
		hb:SetAttribute("CH_J0" .. i, j.Part0 and j.Part0.Name or "")
		hb:SetAttribute("CH_J1" .. i, j.Part1 and j.Part1.Name or "")
		if j:IsA("Weld") or j:IsA("Motor6D") then
			hb:SetAttribute("CH_J0C" .. i, j.C0)
			hb:SetAttribute("CH_J1C" .. i, j.C1)
		end
		j:Destroy()
	end
	hb:SetAttribute("CH_Joint", true)
	return #list
end

local function resolvePart(a, b, name)
	if not name or name == "" then return nil end
	return (a and a:FindFirstChild(name)) or (b and b:FindFirstChild(name, true))
end

local function releaseHitbox(hb)
	if not hb or not hb:GetAttribute("CH_Joint") then return end
	local n = hb:GetAttribute("CH_JN") or 0
	local parent, ch = hb.Parent, char()
	hb.Anchored = hb:GetAttribute("CH_Anch") or false
	if hb:GetAttribute("CH_Coll") ~= nil then hb.CanCollide = hb:GetAttribute("CH_Coll") end
	for i = 1, n do
		local cls = hb:GetAttribute("CH_JC" .. i)
		local p0 = resolvePart(parent, ch, hb:GetAttribute("CH_J0" .. i))
		local p1 = resolvePart(parent, ch, hb:GetAttribute("CH_J1" .. i))
		if cls and p0 and p1 then
			local j
			if cls == "Motor6D" then j = Instance.new("Motor6D")
			elseif cls == "WeldConstraint" then j = Instance.new("WeldConstraint")
			else j = Instance.new("Weld") end
			j.Part0 = p0
			j.Part1 = p1
			if j:IsA("Weld") or j:IsA("Motor6D") then
				j.C0 = hb:GetAttribute("CH_J0C" .. i) or CFrame.new()
				j.C1 = hb:GetAttribute("CH_J1C" .. i) or CFrame.new()
			end
			j.Parent = hb
		end
		for _, k in ipairs({ "CH_JC", "CH_J0", "CH_J1", "CH_J0C", "CH_J1C" }) do
			hb:SetAttribute(k .. i, nil)
		end
	end
	for _, k in ipairs({ "CH_JN", "CH_Joint", "CH_Anch", "CH_Coll" }) do
		hb:SetAttribute(k, nil)
	end
end

local function applyHitbox(tool)
	local hb = hitboxOf(tool)
	if not hb or not hb:IsA("BasePart") then return end
	if not hb:GetAttribute("CH_Base") then
		hb:SetAttribute("CH_Base", hb.Size)
		local w0 = hb:FindFirstChildOfClass("Weld")
		if w0 then w0:SetAttribute("CH_C0", w0.C0) end
	end
	local base = hb:GetAttribute("CH_Base")
	local w = hb:FindFirstChildOfClass("Weld")
	local c0 = w and w:GetAttribute("CH_C0")
	if not st.hitbox then
		hb.Size = base
		if not st.hitTp then
			releaseHitbox(hb)
			if w and c0 then w.C0 = c0 end
		end
		return
	end
	local s = math.clamp(st.hitboxScale, 1, 20)
	local crossF = math.min(HIT_CAP / math.max(math.max(base.X, base.Y), 0.1), s)
	local lenF = math.min(HIT_CAP / math.max(base.Z, 0.1), 1 + (s - 1) * 0.35)
	hb.Size = Vector3.new(base.X * crossF, base.Y * crossF, base.Z * lenF)
	if w and c0 and not st.hitTp then w.C0 = c0 * CFrame.new(0, 0, -(hb.Size.Z - base.Z) / 2) end
end

local hbWarned = false

-- выносит хитбокс из руки: рвутся ВСЕ суставы, где он участвует, иначе анкор тянет тело
local hbFlip = false
local function pushHitbox(tgt)
	local c = char()
	local t = c and c:FindFirstChildOfClass("Tool")
	local hb = t and hitboxOf(t)
	if not hb then
		if not hbWarned then hbWarned = true; notify("У оружия нет хитбокса") end
		return
	end
	local part = tgt and partOf(tgt)
	if not part then return end
	local n = detachHitbox(hb)
	if n == 0 and not hbWarned then
		hbWarned = true
		notify("Хитбокс не приварен — двигаю как есть")
	end
	hb.CanCollide = false
	hb.CanTouch = true
	hb.Anchored = true
	hbFlip = not hbFlip
	hb.CFrame = CFrame.new(part.Position + Vector3.new(0, hbFlip and 0.45 or -0.45, 0))
end

local function resetHitboxC0(tool)
	releaseHitbox(hitboxOf(tool))
end

local function applyCombat(tool)
	if not tool then return end
	pcall(applyCd, tool)
	pcall(applyHitbox, tool)
end

local function matchesFilter(name)
	if next(st.killFilter) == nil then return true end
	return st.killFilter[name] == true
end

local function enemyValid(m)
	if not m or not m.Parent then return nil end
	if m:GetAttribute("IsDummy") == true or m:GetAttribute("Dummy") == true then return nil end
	local h = m:FindFirstChildOfClass("Humanoid")
	if not h or h.Health <= 0 then return nil end
	if h.MaxHealth >= 1e8 then return nil end
	if isDummy(m.Name) then return nil end
	if isDummy(tostring(h.DisplayName)) then return nil end
	local node, d = m.Parent, 0
	while node and d < 3 do
		if isDummy(node.Name) then return nil end
		node = node.Parent
		d += 1
	end
	return h
end

local badEnemy = {}

local function nearestEnemy(maxR, boneMode, minScore)
	local areas = workspace:FindFirstChild("Areas")
	if not areas then return nil end
	local best, bd, bs = nil, maxR or st.reachRange, -1
	for _, a in ipairs(areas:GetChildren()) do
		local e = a:FindFirstChild("Enemies")
		if e then
			for _, m in ipairs(e:GetChildren()) do
				if not badEnemy[m] then
					local sc, pass = 0, false
					if boneMode then
						sc = boneScore(m.Name)
						pass = sc >= (minScore or 1)
					else
						pass = matchesFilter(m.Name)
					end
					if pass then
						local h = enemyValid(m)
						local p = partOf(m)
						if h and p then
							local d = dist(p.Position)
							if sc > bs or (sc == bs and d < bd) then best, bd, bs = p, d, sc end
						end
					end
				end
			end
		end
	end
	return best, bd
end

--==================== Захват цели ====================
local lockTarget, lockHits, lockHp, lockBack = nil, 0, nil, nil

local function pinTo(tgt, gap)
	local r = hrp()
	local part = tgt and partOf(tgt)
	if not r or not part then return end
	local dir = part.Position - r.Position
	if dir.Magnitude < 0.1 then dir = Vector3.new(0, 0, -1) end
	local py = r.Position.Y
	if math.abs(py - part.Position.Y) > 6 then py = part.Position.Y + 2 end
	local spot = part.Position - dir.Unit * (gap or 3)
	local pos = Vector3.new(spot.X, py, spot.Z)
	r.CFrame = CFrame.new(pos, Vector3.new(part.Position.X, py, part.Position.Z))
	r.AssemblyLinearVelocity = Vector3.zero
	r.AssemblyAngularVelocity = Vector3.zero
end

local function enterLock(tgt)
	if not tgt then return end
	local r = hrp()
	if not r then return end
	lockBack = r.CFrame
	lockTarget, lockHits, lockHp = tgt, 0, nil
	if not st.hitTp then pinTo(tgt) end
end

local function exitLock(keep)
	local back = lockBack
	lockTarget, lockHits, lockHp, lockBack = nil, 0, nil, nil
	if not keep and back and not st.hitTp then
		local r = hrp()
		if r then
			r.CFrame = back
			r.AssemblyLinearVelocity = Vector3.zero
		end
	end
end

--==================== Инструменты ====================
local CATS = {
	pick = { "pickaxe" },
	axe = { "axe", "hatchet" },
	shovel = { "shovel" },
	shears = { "scissors", "shears", "sickle" },
	rod = { "fishing rod" }
}

local TIER_PREFIX = {
	["rusty"] = 1, ["steel"] = 2, ["scarletsteel"] = 3, ["mystical"] = 4, ["eternium"] = 5,
	["scissors"] = 1, ["shears"] = 2, ["sickle"] = 3
}

local RES_KEYWORDS = {
	{ "golden coconut", "shears", 1 },
	{ "coconut", "shears", 1 },
	{ "eternium", "pick", 5 },
	{ "gravitite", "pick", 5 },
	{ "darktainium", "pick", 4 },
	{ "shroomium", "pick", 4 },
	{ "meteorite", "pick", 4 },
	{ "frosteel", "pick", 4 },
	{ "platinum", "pick", 3 },
	{ "gold", "pick", 3 },
	{ "amethyst", "pick", 3 },
	{ "malachite", "pick", 3 },
	{ "obsidian", "pick", 3 },
	{ "jade", "pick", 3 },
	{ "iron", "pick", 2 },
	{ "copper", "pick", 2 },
	{ "tin", "pick", 2 },
	{ "zinc", "pick", 2 },
	{ "sandstone", "pick", 2 },
	{ "coal", "pick", 1 },
	{ "basalt", "pick", 1 },
	{ "salt rock", "pick", 1 },
	{ "stone", "pick", 1 },
	{ "rock", "pick", 1 },
	{ "ore", "pick", 2 },
	{ "redwood", "axe", 2 },
	{ "spruce", "axe", 1 },
	{ "oak", "axe", 1 },
	{ "log", "axe", 1 },
	{ "stump", "axe", 1 },
	{ "sand", "shovel", 1 },
	{ "snow", "shovel", 1 },
	{ "flint", "shovel", 1 },
	{ "dirt", "shovel", 1 },
	{ "bush", "shears", 1 },
	{ "berry", "shears", 1 },
	{ "flower", "shears", 1 },
	{ "plant", "shears", 1 },
	{ "weed", "shears", 1 }
}

local function resRule(name)
	local n = string.lower(name)
	for _, r in ipairs(RES_KEYWORDS) do
		if string.find(n, r[1], 1, true) then return r[2], r[3] end
	end
end

local function toolTierOf(t)
	local n = string.lower(t.Name)
	for pref, tv in pairs(TIER_PREFIX) do
		if string.find(n, pref, 1, true) then return tv end
	end
	local v = t:FindFirstChild("Tier")
	if v and (v:IsA("NumberValue") or v:IsA("IntValue")) then return math.clamp(math.ceil(v.Value), 1, 5) end
	return 0
end

local function resTierOf(inst, def)
	local v = inst:FindFirstChild("Tier")
	if v and (v:IsA("NumberValue") or v:IsA("IntValue")) then return math.max(1, math.ceil(v.Value)) end
	local attr = inst:GetAttribute("Tier")
	if type(attr) == "number" then return math.max(1, math.ceil(attr)) end
	return def or 1
end

local function toolsOfCat(cat)
	local out, kws = {}, CATS[cat]
	if not kws then return out end
	local function scan(container)
		if not container then return end
		for _, t in ipairs(container:GetChildren()) do
			if t:IsA("Tool") then
				local n = string.lower(t.Name)
				for _, kw in ipairs(kws) do
					if string.find(n, kw, 1, true) then out[#out + 1] = t break end
				end
			end
		end
	end
	scan(char())
	scan(LP:FindFirstChild("Backpack"))
	return out
end

local function bestTool(cat, minTier)
	local best, bestT = nil, -1
	for _, t in ipairs(toolsOfCat(cat)) do
		local tv = toolTierOf(t)
		if tv >= (minTier or 1) and tv > bestT then best, bestT = t, tv end
	end
	return best
end

local function isGatherTool(t)
	local n = string.lower(t.Name)
	for _, kws in pairs(CATS) do
		for _, kw in ipairs(kws) do
			if string.find(n, kw, 1, true) then return true end
		end
	end
	return false
end

local function meleeTool()
	local c = char()
	local cur = c and c:FindFirstChildOfClass("Tool")
	local best, bs = nil, -1
	for _, cont in ipairs({ c, LP:FindFirstChild("Backpack") }) do
		if cont then
			for _, t in ipairs(cont:GetChildren()) do
				if t:IsA("Tool") and not isGatherTool(t) then
					local v = t:FindFirstChild("Tier")
					local s = (v and (v:IsA("NumberValue") or v:IsA("IntValue"))) and v.Value or 0
					if s > bs then best, bs = t, s end
				end
			end
		end
	end
	if best then return best end
	if cur and not isGatherTool(cur) then return cur end
	return bestTool("axe", 1) or cur
end

local function equipToolObj(t)
	if not t then return nil end
	local c = char()
	if not c then return nil end
	if t.Parent == c then return t end
	pcall(function() t.Parent = c end)
	task.wait(0.16)
	return c:FindFirstChild(t.Name) or t
end

local function findTool(sub)
	local c = char()
	if c then
		for _, t in ipairs(c:GetChildren()) do
			if t:IsA("Tool") and string.find(string.lower(t.Name), sub, 1, true) then return t end
		end
	end
	local bp = LP:FindFirstChild("Backpack")
	if bp then
		for _, t in ipairs(bp:GetChildren()) do
			if t:IsA("Tool") and string.find(string.lower(t.Name), sub, 1, true) then return t end
		end
	end
	return nil
end

local cocoWarned = false
local function activateShears()
	local t = equipToolObj(bestTool("shears", 1) or findTool("scissors"))
	if t then
		pcall(function() t:Activate() end)
		return true
	end
	return false
end

local badRes = {}
local function resBlocked(inst)
	return isDummy(inst.Name)
end

local function nearestRes(filter)
	local spawns = workspace:FindFirstChild("ResourceSpawns")
	if not spawns then return nil end
	local best, bestD, bestCat, bestTier = nil, math.huge, nil, nil
	for _, area in ipairs(spawns:GetChildren()) do
		if area.Name ~= "ALL CHESTS" then
			for _, region in ipairs(area:GetChildren()) do
				local cur = region:FindFirstChild("CurrentResources")
				if cur then
					for _, inst in ipairs(cur:GetDescendants()) do
						if (inst:IsA("Model") or inst:IsA("BasePart")) and not resBlocked(inst) then
							local part = partOf(inst)
							if part and not badRes[part]
								and (not filter or string.find(string.lower(inst.Name), filter, 1, true)) then
								local cat, def = resRule(inst.Name)
								if cat then
									local tier = resTierOf(inst, def)
									if bestTool(cat, tier) then
										local d = dist(part.Position)
										if d < bestD then best, bestD, bestCat, bestTier = part, d, cat, tier end
									end
								end
							end
						end
					end
				end
			end
		end
	end
	return best, bestD, bestCat, bestTier
end

local function nearestChest()
	local sp = workspace:FindFirstChild("ResourceSpawns")
	local chests = sp and sp:FindFirstChild("ALL CHESTS")
	if not chests then return nil end
	local best, bd = nil, math.huge
	for _, inst in ipairs(chests:GetDescendants()) do
		if inst:IsA("Model") or inst:IsA("BasePart") then
			local p = partOf(inst)
			if p then local d = dist(p.Position) if d < bd then best, bd = p, d end end
		end
	end
	return best
end

--==================== Движение ====================
local origLight, flyBV, flyBG
local function applyMovement()
	local h = hum()
	if h then
		h.WalkSpeed = st.spd and 42 or 16
		if st.fly then h.PlatformStand = true else h.PlatformStand = false end
	end
	if st.bright then
		origLight = origLight or { b = Light.Brightness, t = Light.ClockTime, a = Light.Ambient }
		Light.Brightness = 2 Light.ClockTime = 14 Light.Ambient = Color3.fromRGB(160, 160, 160)
	elseif origLight then
		Light.Brightness = origLight.b Light.ClockTime = origLight.t Light.Ambient = origLight.a
	end
end

local function setFly(on)
	local r, h = hrp(), hum()
	if on and r and h then
		h.PlatformStand = true
		flyBG = Instance.new("BodyGyro", r) flyBG.P = 9e4 flyBG.MaxTorque = Vector3.new(9e9, 9e9, 9e9) flyBG.CFrame = r.CFrame
		flyBV = Instance.new("BodyVelocity", r) flyBV.Velocity = Vector3.zero flyBV.MaxForce = Vector3.new(9e9, 9e9, 9e9)
	else
		if flyBV then flyBV:Destroy() flyBV = nil end
		if flyBG then flyBG:Destroy() flyBG = nil end
		if h then h.PlatformStand = false end
	end
end

--==================== Квесты ====================
local function offerQuest(name)
	local cr = RS:FindFirstChild("ClientRemotes")
	local q = cr and cr:FindFirstChild("Quests")
	local off = q and q:FindFirstChild("OfferQuest")
	if not off then return false end
	local ok = pcall(function() off:InvokeServer(name) end)
	if not ok then pcall(function() off:FireServer(name) end) end
	return true
end

local function questFolders()
	local root = RS:FindFirstChild("Quests")
	if not root then return {} end
	local out = {}
	local function push(parent, tag)
		if not parent then return end
		for _, f in ipairs(parent:GetChildren()) do
			if f:FindFirstChild("QuestType") then
				out[#out + 1] = { name = f.Name, qtype = f.QuestType.Value, group = tag }
			end
		end
	end
	push(root:FindFirstChild("Normal"), "обычный")
	push(root:FindFirstChild("Angler"), "рыбалка")
	local daily = root:FindFirstChild("Daily")
	if daily then
		push(daily:FindFirstChild("Easy"), "дейли")
		push(daily:FindFirstChild("Hard"), "дейли")
		push(daily:FindFirstChild("Diabolical"), "дейли")
	end
	return out
end

--==================== ВКЛАДКА 1: ESP ====================
local function espBtn(text, key)
	local b = btn(pgs[1], text .. ": OFF", false)
	bind(b.MouseButton1Click, function()
		st[key] = not st[key]
		tog(b, st[key], text)
		if not st[key] then clearCat(key) end
	end)
end
espBtn("Враги", "enemies")
espBtn("Ресурсы", "resources")
espBtn("Сундуки", "chests")
espBtn("НПС", "npcs")
espBtn("Порталы", "portals")
espBtn("Игроки", "players")

--==================== ВКЛАДКА 2: ФАРМ ====================
local farmHdr = Instance.new("TextLabel", pgs[2])
farmHdr.Size = UDim2.new(1, 0, 0, 16) farmHdr.BackgroundTransparency = 1 farmHdr.Text = "Кости (Bonezo и костяные враги)"
farmHdr.Font = Enum.Font.GothamBold farmHdr.TextSize = 10 farmHdr.TextColor3 = Color3.fromRGB(200, 150, 150) farmHdr.TextXAlignment = Enum.TextXAlignment.Left

local bBone = btn(pgs[2], "Фарм красных костей: OFF", true)

local goalRow = Instance.new("Frame", pgs[2])
goalRow.Size = UDim2.new(1, 0, 0, 30) goalRow.BackgroundColor3 = Color3.fromRGB(24, 24, 24)
Instance.new("UICorner", goalRow).CornerRadius = UDim.new(0, 7)
local goalSt = Instance.new("UIStroke", goalRow) goalSt.Color = Color3.fromRGB(65, 65, 65) goalSt.Thickness = 1

local bGoalMin = Instance.new("TextButton", goalRow)
bGoalMin.Size = UDim2.new(0, 44, 1, 0) bGoalMin.Text = "-1" bGoalMin.Font = Enum.Font.GothamBlack bGoalMin.TextSize = 11
bGoalMin.BackgroundColor3 = Color3.fromRGB(36, 36, 36) bGoalMin.TextColor3 = Color3.new(1, 1, 1)
Instance.new("UICorner", bGoalMin).CornerRadius = UDim.new(0, 7)

local goalBox = Instance.new("TextBox", goalRow)
goalBox.Size = UDim2.new(1, -100, 1, 0) goalBox.Position = UDim2.new(0, 46, 0, 0) goalBox.BackgroundTransparency = 1
goalBox.TextColor3 = Color3.fromRGB(245, 245, 245) goalBox.Font = Enum.Font.GothamBold goalBox.TextSize = 11
goalBox.Text = "цель: " .. st.boneGoal

local bGoalPlus = Instance.new("TextButton", goalRow)
bGoalPlus.Size = UDim2.new(0, 44, 1, 0) bGoalPlus.Position = UDim2.new(1, -44, 0, 0) bGoalPlus.Text = "+1" bGoalPlus.Font = Enum.Font.GothamBlack bGoalPlus.TextSize = 11
bGoalPlus.BackgroundColor3 = Color3.fromRGB(36, 36, 36) bGoalPlus.TextColor3 = Color3.new(1, 1, 1)
Instance.new("UICorner", bGoalPlus).CornerRadius = UDim.new(0, 7)

local boneLbl = Instance.new("TextLabel", pgs[2])
boneLbl.Size = UDim2.new(1, 0, 0, 16) boneLbl.BackgroundTransparency = 1
boneLbl.Text = "Кости: 0 / " .. st.boneGoal .. "   убито: 0"
boneLbl.Font = Enum.Font.GothamBold boneLbl.TextSize = 9 boneLbl.TextColor3 = Color3.fromRGB(200, 150, 150)
boneLbl.TextXAlignment = Enum.TextXAlignment.Left

local function paintGoal() goalBox.Text = "цель: " .. st.boneGoal end
bind(bGoalMin.MouseButton1Click, function() st.boneGoal = math.max(1, st.boneGoal - 1) paintGoal() end)
bind(bGoalPlus.MouseButton1Click, function() st.boneGoal = math.min(999, st.boneGoal + 1) paintGoal() end)
bind(goalBox.FocusLost, function()
	local n = tonumber((goalBox.Text:gsub("[^%d]", "")))
	if n then st.boneGoal = math.clamp(n, 1, 999) end
	paintGoal()
end)

-- Bone Meal тоже содержит "bone", поэтому исключаем его из счёта
local function boneCount()
	local n = 0
	local bp = LP:FindFirstChild("Backpack")
	local c = char()
	local inv = LP:FindFirstChild("Inventory") or LP:FindFirstChild("Items")
	for _, cont in ipairs({ bp, c, inv }) do
		if cont then
			for _, t in ipairs(cont:GetChildren()) do
				local nm = string.lower(t.Name)
				if string.find(nm, "bone", 1, true) and not string.find(nm, "meal", 1, true) then n += 1 end
			end
		end
	end
	return n
end

local function caveSpot()
	local areas = workspace:FindFirstChild("Areas")
	if not areas then return nil end
	local a = areas:FindFirstChild("Amethyst Caves")
	if not a then
		for _, x in ipairs(areas:GetChildren()) do
			if string.find(string.lower(x.Name), "amethyst", 1, true) then a = x break end
		end
	end
	if not a then return nil end
	local sp = a:FindFirstChild("Spawn")
	local p = sp and (sp:FindFirstChild("Spawn") or partOf(sp))
	if p and p:IsA("BasePart") then return p end
	return nil
end

local boneBase, boneKills = 0, 0

bind(bBone.MouseButton1Click, function()
	st.autoBone = not st.autoBone
	tog(bBone, st.autoBone, "Фарм красных костей")
	boneBase, boneKills = boneCount(), 0
	boneLbl.Text = "Кости: 0 / " .. st.boneGoal .. "   убито: 0"
	if st.autoBone then notify("Фарм костей: ищу Bonezo") end
end)

local farmHdr2 = Instance.new("TextLabel", pgs[2])
farmHdr2.Size = UDim2.new(1, 0, 0, 16) farmHdr2.BackgroundTransparency = 1 farmHdr2.Text = "Остальной фарм"
farmHdr2.Font = Enum.Font.GothamBold farmHdr2.TextSize = 10 farmHdr2.TextColor3 = Color3.fromRGB(170, 170, 170) farmHdr2.TextXAlignment = Enum.TextXAlignment.Left

local bChest = btn(pgs[2], "Авто-сундуки: OFF", false)
local bRes = btn(pgs[2], "Авто-ресурсы (по инструменту): OFF", false)
local bFish = btn(pgs[2], "Авто-рыбалка: OFF", false)
local bCoco = btn(pgs[2], "Авто-кокосы (ножницы): OFF", false)

bind(bChest.MouseButton1Click, function() st.autoChest = not st.autoChest tog(bChest, st.autoChest, "Авто-сундуки") end)
bind(bRes.MouseButton1Click, function() st.autoRes = not st.autoRes tog(bRes, st.autoRes, "Авто-ресурсы (по инструменту)") end)
bind(bFish.MouseButton1Click, function() st.autoFish = not st.autoFish tog(bFish, st.autoFish, "Авто-рыбалка") end)
bind(bCoco.MouseButton1Click, function() st.autoCoco = not st.autoCoco tog(bCoco, st.autoCoco, "Авто-кокосы (ножницы)") end)

local farmNote = Instance.new("TextLabel", pgs[2])
farmNote.Size = UDim2.new(1, 0, 0, 56) farmNote.BackgroundTransparency = 1
farmNote.Text = "Фарм костей сам ищет Bonezo, бьёт его и возвращается. Остальные фармы работают по кнопке и не мешают бою. Авто-рыбалка сама подходит к воде, забрасывает удочку и добивает миниигру."
farmNote.Font = Enum.Font.Gotham farmNote.TextSize = 9 farmNote.TextColor3 = Color3.fromRGB(150, 150, 150)
farmNote.TextWrapped = true farmNote.TextXAlignment = Enum.TextXAlignment.Left

--==================== ВКЛАДКА 3: БОЙ ====================
local bSwing = btn(pgs[3], "Авто-удар: OFF", true)
local bReach = btn(pgs[3], "Дальний удар: OFF", false)
local bHitTp = btn(pgs[3], "Хитбокс в цель: OFF", false)
local bCd = btn(pgs[3], "Убрать кулдаун: OFF", false)
local bHit = btn(pgs[3], "Хитбокс (визуал): OFF", false)
local bKill = btn(pgs[3], "Авто-килл: OFF", false)

local szRow = Instance.new("Frame", pgs[3])
szRow.Size = UDim2.new(1, 0, 0, 32) szRow.BackgroundColor3 = Color3.fromRGB(24, 24, 24)
Instance.new("UICorner", szRow).CornerRadius = UDim.new(0, 7)
local szSt = Instance.new("UIStroke", szRow) szSt.Color = Color3.fromRGB(65, 65, 65) szSt.Thickness = 1

local bMin = Instance.new("TextButton", szRow)
bMin.Size = UDim2.new(0, 44, 1, 0) bMin.Text = "-1" bMin.Font = Enum.Font.GothamBlack bMin.TextSize = 11
bMin.BackgroundColor3 = Color3.fromRGB(36, 36, 36) bMin.TextColor3 = Color3.new(1, 1, 1)
Instance.new("UICorner", bMin).CornerRadius = UDim.new(0, 7)

local szBox = Instance.new("TextBox", szRow)
szBox.Size = UDim2.new(1, -100, 1, 0) szBox.Position = UDim2.new(0, 46, 0, 0) szBox.BackgroundTransparency = 1
szBox.TextColor3 = Color3.fromRGB(245, 245, 245) szBox.Font = Enum.Font.GothamBold szBox.TextSize = 11
szBox.Text = "x" .. st.hitboxScale szBox.PlaceholderText = "1"

local bPlus = Instance.new("TextButton", szRow)
bPlus.Size = UDim2.new(0, 44, 1, 0) bPlus.Position = UDim2.new(1, -44, 0, 0) bPlus.Text = "+1" bPlus.Font = Enum.Font.GothamBlack bPlus.TextSize = 11
bPlus.BackgroundColor3 = Color3.fromRGB(36, 36, 36) bPlus.TextColor3 = Color3.new(1, 1, 1)
Instance.new("UICorner", bPlus).CornerRadius = UDim.new(0, 7)

local function reHitbox()
	local c = char()
	local t = c and c:FindFirstChildOfClass("Tool")
	if t then applyCombat(t) end
	szBox.Text = "x" .. st.hitboxScale
end

bind(bMin.MouseButton1Click, function() st.hitboxScale = math.max(1, st.hitboxScale - 1) reHitbox() end)
bind(bPlus.MouseButton1Click, function() st.hitboxScale = math.min(20, st.hitboxScale + 1) reHitbox() end)
bind(szBox.FocusLost, function()
	local n = tonumber((szBox.Text:gsub("[^%d%.]", "")))
	if n then st.hitboxScale = math.clamp(n, 1, 20) end
	reHitbox()
end)

bind(bSwing.MouseButton1Click, function() st.autoSwing = not st.autoSwing tog(bSwing, st.autoSwing, "Авто-удар") end)
bind(bReach.MouseButton1Click, function() st.reach = not st.reach tog(bReach, st.reach, "Дальний удар") end)
bind(bHitTp.MouseButton1Click, function()
	st.hitTp = not st.hitTp
	tog(bHitTp, st.hitTp, "Хитбокс в цель")
	hbWarned = false
	if not st.hitTp then
		local c = char()
		local t = c and c:FindFirstChildOfClass("Tool")
		if t then resetHitboxC0(t) end
	end
end)
bind(bCd.MouseButton1Click, function()
	st.noCd = not st.noCd tog(bCd, st.noCd, "Убрать кулдаун")
	local c = char()
	local t = c and c:FindFirstChildOfClass("Tool")
	if t then applyCd(t) end
end)
bind(bHit.MouseButton1Click, function() st.hitbox = not st.hitbox tog(bHit, st.hitbox, "Хитбокс (визуал)") reHitbox() end)
bind(bKill.MouseButton1Click, function() st.autoKill = not st.autoKill tog(bKill, st.autoKill, "Авто-килл") end)

local killHdr = Instance.new("TextLabel", pgs[3])
killHdr.Size = UDim2.new(1, 0, 0, 16) killHdr.BackgroundTransparency = 1 killHdr.Text = "Кого бить (пусто = всех, кроме манекенов)"
killHdr.Font = Enum.Font.GothamBold killHdr.TextSize = 10 killHdr.TextColor3 = Color3.fromRGB(170, 170, 170) killHdr.TextXAlignment = Enum.TextXAlignment.Left

local killList = Instance.new("Frame", pgs[3])
killList.Size = UDim2.new(1, 0, 0, 0) killList.AutomaticSize = Enum.AutomaticSize.Y killList.BackgroundTransparency = 1
Instance.new("UIListLayout", killList).Padding = UDim.new(0, 3)

local function buildKillList()
	for _, c in ipairs(killList:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
	local et = RS:FindFirstChild("EnemyTypes")
	if not et then return end
	local n = 0
	for _, e in ipairs(et:GetChildren()) do
		if n >= 60 then break end
		local b = btn(killList, e.Name .. (st.killFilter[e.Name] and " ✓" or ""), st.killFilter[e.Name] == true, 22)
		bind(b.MouseButton1Click, function()
			if st.killFilter[e.Name] then st.killFilter[e.Name] = nil else st.killFilter[e.Name] = true end
			local on = st.killFilter[e.Name] == true
			b.Text = e.Name .. (on and " ✓" or "")
			b.BackgroundColor3 = on and Color3.fromRGB(245, 245, 245) or Color3.fromRGB(24, 24, 24)
			b.TextColor3 = on and Color3.fromRGB(10, 10, 10) or Color3.fromRGB(240, 240, 240)
		end)
		n += 1
	end
end

local bKillRefresh = btn(pgs[3], "Обновить список врагов", false)
bind(bKillRefresh.MouseButton1Click, buildKillList)

--==================== ВКЛАДКА 4: КВЕСТЫ ====================
local bQuestRefresh = btn(pgs[4], "Обновить список квестов", true)
local bQuestAuto = btn(pgs[4], "Авто-принятие квестов: OFF", false)
bind(bQuestAuto.MouseButton1Click, function() st.autoQuest = not st.autoQuest tog(bQuestAuto, st.autoQuest, "Авто-принятие квестов") end)

local questList = Instance.new("Frame", pgs[4])
questList.Size = UDim2.new(1, 0, 0, 0) questList.AutomaticSize = Enum.AutomaticSize.Y questList.BackgroundTransparency = 1
Instance.new("UIListLayout", questList).Padding = UDim.new(0, 3)

local questTaken = {}

local function buildQuests()
	for _, c in ipairs(questList:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
	local list = questFolders()
	table.sort(list, function(a, b) return a.name < b.name end)
	local n = 0
	for _, q in ipairs(list) do
		if n >= 80 then break end
		local b = btn(questList, q.name .. "  [" .. q.group .. " / " .. q.qtype .. "]", questTaken[q.name] == true, 22)
		b.TextSize = 10
		bind(b.MouseButton1Click, function()
			if offerQuest(q.name) then
				questTaken[q.name] = true
				b.BackgroundColor3 = Color3.fromRGB(245, 245, 245)
				b.TextColor3 = Color3.fromRGB(10, 10, 10)
				notify("Квест: " .. q.name)
			else
				notify("Не удалось отправить квест")
			end
		end)
		n += 1
	end
end
bind(bQuestRefresh.MouseButton1Click, buildQuests)

--==================== ВКЛАДКА 5: ДВИЖЕНИЕ ====================
local bSpd = btn(pgs[5], "Скорость 42: OFF", true)
local bNoclip = btn(pgs[5], "Ноклип: OFF", false)
local bFly = btn(pgs[5], "Полёт: OFF", false)
local bVoid = btn(pgs[5], "Анти-пустота: OFF", false)
local bAfk = btn(pgs[5], "Анти-АФК: OFF", false)
local bBright = btn(pgs[5], "Яркая сцена: OFF", false)

bind(bSpd.MouseButton1Click, function() st.spd = not st.spd tog(bSpd, st.spd, "Скорость 42") applyMovement() end)
bind(bNoclip.MouseButton1Click, function() st.noclip = not st.noclip tog(bNoclip, st.noclip, "Ноклип") end)
bind(bFly.MouseButton1Click, function() st.fly = not st.fly tog(bFly, st.fly, "Полёт") setFly(st.fly) end)
bind(bVoid.MouseButton1Click, function()
	st.antiVoid = not st.antiVoid tog(bVoid, st.antiVoid, "Анти-пустота")
	if st.antiVoid then pcall(function() workspace.FallenPartsDestroyHeight = -500 end) end
end)
bind(bAfk.MouseButton1Click, function() st.antiAfk = not st.antiAfk tog(bAfk, st.antiAfk, "Анти-АФК") end)
bind(bBright.MouseButton1Click, function() st.bright = not st.bright tog(bBright, st.bright, "Яркая сцена") applyMovement() end)

--==================== ВКЛАДКА 6: ТЕЛЕПОРТЫ ====================
local bTpRefresh = btn(pgs[6], "Обновить точки", true)
local tpList = Instance.new("Frame", pgs[6])
tpList.Size = UDim2.new(1, 0, 0, 0) tpList.AutomaticSize = Enum.AutomaticSize.Y tpList.BackgroundTransparency = 1
Instance.new("UIListLayout", tpList).Padding = UDim.new(0, 3)

local function buildDests()
	for _, c in ipairs(tpList:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
	local list = {}
	local wp = workspace:FindFirstChild("TeleportWaypoints")
	if wp then for _, m in ipairs(wp:GetChildren()) do
		local p = m:FindFirstChild("TriggerPart")
		if p and p:IsA("BasePart") then list[#list + 1] = { n = m.Name, p = p.Position, k = "точка" } end
	end end
	local ar = workspace:FindFirstChild("Areas")
	if ar then for _, a in ipairs(ar:GetChildren()) do
		local sp = a:FindFirstChild("Spawn") and a.Spawn:FindFirstChild("Spawn")
		if sp and sp:IsA("BasePart") then list[#list + 1] = { n = a.Name, p = sp.Position, k = a:GetAttribute("CanWarp") and "зона" or "зона*" } end
	end end
	local po = workspace:FindFirstChild("Portals")
	if po then for _, o in ipairs(po:GetChildren()) do
		local pt = o:FindFirstChild("Portal")
		if pt and pt:IsA("BasePart") then list[#list + 1] = { n = o.Name, p = pt.Position, k = "портал" } end
	end end
	table.sort(list, function(a, b) return a.n < b.n end)
	for _, d in ipairs(list) do
		local b = btn(tpList, d.n .. "  [" .. d.k .. "]", false, 22)
		bind(b.MouseButton1Click, function() tp(d.p, d.n) end)
	end
end
bind(bTpRefresh.MouseButton1Click, buildDests)

--==================== Циклы ====================
bind(CB.MouseButton1Click, function()
	for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
	pcall(function() if flyBV then flyBV:Destroy() end end)
	pcall(function() if flyBG then flyBG:Destroy() end end)
	SG:Destroy()
end)

task.spawn(function()
	while SG.Parent do
		if st.enemies or st.resources or st.chests or st.npcs or st.portals or st.players then
			pcall(espTick)
			task.wait(0.7)
		else
			task.wait(0.4)
		end
	end
end)

task.spawn(function()
	while SG.Parent do
		local c = char()
		if c and st.noclip then
			for _, p in ipairs(c:GetDescendants()) do
				if p:IsA("BasePart") and p.CanCollide then p.CanCollide = false end
			end
		end
		if st.autoSwing and not st.hold then
			local t = c and c:FindFirstChildOfClass("Tool")
			if t then pcall(function() t:Activate() end) end
		end
		task.wait(0.2)
	end
end)

-- Бой: фиксация в цели, обнуление кд, возврат только после смерти
task.spawn(function()
	while SG.Parent do
		local on = (st.reach or st.autoKill or st.autoBone or st.hitTp) and not st.hold
		if on then
			if lockTarget then
				local h = enemyValid(lockTarget)
				if not h then
					if st.autoBone then boneKills += 1 end
					exitLock(st.autoBone)
				elseif lockHits >= 30 and lockHp and h.Health >= lockHp - 0.01 then
					badEnemy[lockTarget] = true
					local bad = lockTarget
					task.delay(12, function() badEnemy[bad] = nil end)
					exitLock(st.autoBone)
				else
					local changed = lockHp and h.Health < lockHp - 0.01
					lockHp = h.Health
					if st.hitTp then
						local part = partOf(lockTarget)
						local far = part and dist(part.Position) > 20
						if far or lockHits == 0 or (not changed and lockHits % 12 == 0) then
							pinTo(lockTarget, 12)
						end
						pushHitbox(lockTarget)
					else
						pinTo(lockTarget)
					end
					local t = meleeTool()
					local eq = t and equipToolObj(t)
					if eq then
						pcall(applyCd, eq, true)
						if st.hitTp then pcall(pushHitbox, lockTarget) end
						pcall(function() eq:Activate() end)
					end
					lockHits += 1
					addHubStat("kills")
				end
				task.wait(0.1)
			else
				local p
				if st.autoBone then
					p = nearestEnemy(3000, true, 2)
					if not p then p = nearestEnemy(3000, true, 1) end
					if not p then
						local cs = caveSpot()
						if cs and dist(cs.Position) > 45 then
							tp(cs.Position, nil)
							task.wait(2)
						else
							task.wait(1.2)
						end
					end
				else
					p = nearestEnemy(st.autoKill and 400 or (st.hitTp and math.huge or st.reachRange), false)
				end
				if p then
					enterLock(p.Parent)
					task.wait(0.12)
				elseif not st.autoBone then
					task.wait(0.5)
				end
			end
		else
			if lockTarget and not st.hold then exitLock(false) end
			if st.hitTp then
				local c = char()
				local t = c and c:FindFirstChildOfClass("Tool")
				local hb = t and hitboxOf(t)
				if hb then releaseHitbox(hb) end
			end
			task.wait(0.3)
		end
	end
end)

task.spawn(function()
	while SG.Parent do
		if st.autoBone then
			local got = math.max(0, boneCount() - boneBase)
			boneLbl.Text = "Кости: " .. got .. " / " .. st.boneGoal .. "   убито: " .. boneKills
			if got >= st.boneGoal then
				st.autoBone = false
				tog(bBone, false, "Фарм красных костей")
				notify("Готово: " .. got .. " костей за " .. boneKills .. " убийств")
			end
			task.wait(0.5)
		else
			task.wait(0.6)
		end
	end
end)

task.spawn(function()
	while SG.Parent do
		if st.autoChest and not st.hold then
			local ch = nearestChest()
			if ch then tp(ch.Position, nil) task.wait(1.3) else task.wait(2) end
		else
			task.wait(0.6)
		end
	end
end)

local resTarget, resHits, resCat, resTier = nil, 0, nil, nil
local noToolWarned = nil
task.spawn(function()
	while SG.Parent do
		if st.autoRes and not st.hold then
			if resTarget and not resTarget.Parent then
				resTarget, resHits, resCat, resTier = nil, 0, nil, nil
			end
			if resTarget and resHits >= 10 then
				badRes[resTarget] = true
				local banned = resTarget
				task.delay(45, function() badRes[banned] = nil end)
				resTarget, resHits, resCat, resTier = nil, 0, nil, nil
			end
			if not resTarget then
				local r, _, cat, tier = nearestRes(nil)
				if r then resTarget, resCat, resTier = r, cat, tier end
			end
			if resTarget and resTarget.Parent then
				noToolWarned = nil
				local tool = bestTool(resCat, resTier)
				if tool then
					equipToolObj(tool)
					local d = dist(resTarget.Position)
					if d > 12 then
						tp(resTarget.Position, nil)
						task.wait(0.6)
					else
						pcall(function() tool:Activate() end)
						resHits += 1
						task.wait(0.35)
					end
				else
					task.wait(0.5)
				end
			else
				if not noToolWarned then
					noToolWarned = true
					notify("Нет инструмента нужного типа/тира под ресурсы")
				end
				task.wait(1.5)
			end
		else
			resTarget, resHits = nil, 0
			noToolWarned = nil
			task.wait(0.6)
		end
	end
end)

--==================== Авто-рыбалка ====================
local fishWarned = false
local fishWater, fishWaterAt = nil, 0
local fishCast, fishCastAt = 0, 0
local fishDone, fishCaughtAt, fishIdle = {}, 0, 0

local function fishGui()
	local pg = LP:FindFirstChild("PlayerGui")
	local g = pg and pg:FindFirstChild("FishingGui")
	if g and g:IsA("ScreenGui") and g.Enabled then return g end
end

local function fishPond(g)
	local main = g and g:FindFirstChild("Main")
	return main and main:FindFirstChild("Pond")
end

local function fishHit(b)
	pcall(function()
		firesignal(b.MouseButton1Click)
		firesignal(b.MouseButton1Down)
		firesignal(b.MouseButton1Up)
	end)
end

local function waterSpot()
	local best, bd = nil, math.huge
	local root = workspace:FindFirstChild("Areas") or workspace
	for _, o in ipairs(root:GetDescendants()) do
		if o:IsA("BasePart") then
			local low = string.lower(o.Name)
			local isW = false
			pcall(function() isW = o.Material == Enum.Material.Water end)
			if isW or string.find(low, "water", 1, true) or string.find(low, "ocean", 1, true) then
				local d = dist(o.Position)
				if d < bd then best, bd = o, d end
			end
		end
	end
	return best, bd
end

local fishRes = RS:FindFirstChild("ClientRemotes")
fishRes = fishRes and fishRes:FindFirstChild("UI")
fishRes = fishRes and fishRes:FindFirstChild("FishResult")
if fishRes then
	fishRes.OnClientEvent:Connect(function() fishCaughtAt = os.clock() end)
end

task.spawn(function()
	while SG.Parent do
		if st.autoFish then
			local g = fishGui()
			if g then
				fishWarned = false
				fishCast = 1
				fishCastAt = os.clock()
				local pond = fishPond(g)
				local pick
				if pond then
					for _, f in ipairs(pond:GetChildren()) do
						if not fishDone[f] then
							local b = f:FindFirstChild("Button")
							local h = b and b:FindFirstChild("Hold")
							local n = h and h:FindFirstChild("Number")
							local num = n and tonumber(n.Text)
							if b and b.Visible and num and (not pick or num < pick.n) then
								pick = { b = b, n = num, f = f }
							end
						end
					end
				end
				if pick then
					fishIdle = 0
					local need = math.min(pick.n, 500)
					for i = 1, need do
						if not pick.f.Parent then break end
						fishHit(pick.b)
						if i % 25 == 0 then task.wait() end
					end
					for _ = 1, 6 do
						if not pick.f.Parent then break end
						fishHit(pick.b)
						task.wait(0.05)
					end
					fishDone[pick.f] = true
					task.wait(0.08)
				else
					fishIdle += 1
					if fishIdle > 25 then
						fishIdle = 0
						fishDone = {}
						local rod = bestTool("rod", 1) or findTool("fishing rod") or findTool("rod")
						if rod then
							local eq = equipToolObj(rod)
							if eq then pcall(function() eq:Activate() end) end
						end
						task.wait(0.6)
					else
						task.wait(0.1)
					end
				end
			elseif fishCaughtAt > 0 and os.clock() - fishCaughtAt < 1 then
				fishDone = {}
				task.wait(0.12)
			else
				fishIdle = 0
				fishDone = {}
				fishCast = 0
				local rod = bestTool("rod", 1) or findTool("fishing rod") or findTool("rod")
				if not rod then
					if not fishWarned then
						fishWarned = true
						notify("Нет удочки в рюкзаке")
					end
					task.wait(2)
				else
					if not fishWater or not fishWater.Parent or os.clock() - fishWaterAt > 20 then
						fishWater, fishWaterAt = waterSpot()
					end
					if fishWater and dist(fishWater.Position) > 30 then
						local top = fishWater.Position.Y + fishWater.Size.Y / 2
						tp(Vector3.new(fishWater.Position.X, top - 3, fishWater.Position.Z), nil)
						task.wait(1.4)
					else
						local eq = equipToolObj(rod)
						if eq then pcall(function() eq:Activate() end) end
						fishCast = 1
						fishCastAt = os.clock()
						task.wait(0.5)
					end
				end
			end
		else
			fishWarned = false
			fishWater = nil
			fishCast = 0
			fishDone = {}
			fishIdle = 0
			task.wait(0.5)
		end
	end
end)

task.spawn(function()
	while SG.Parent do
		if st.autoQuest then
			local list = questFolders()
			local done = false
			for _, q in ipairs(list) do
				if not questTaken[q.name] then
					if offerQuest(q.name) then
						questTaken[q.name] = true
						done = true
					end
					break
				end
			end
			task.wait(done and 1.5 or 3)
		else
			task.wait(0.8)
		end
	end
end)

task.spawn(function()
	while SG.Parent do
		if st.autoCoco and not st.hold then
			local target, d = nearestRes("coconut")
			if target then
				if d and d > 12 then
					tp(target.Position, nil)
					task.wait(0.8)
				elseif activateShears() then
					cocoWarned = false
					task.wait(0.7)
				elseif not cocoWarned then
					cocoWarned = true
					notify("Нужны ножницы в рюкзаке")
					task.wait(1)
				else
					task.wait(1)
				end
			else
				local sp = workspace:FindFirstChild("ResourceSpawns")
				local bay = sp and (sp:FindFirstChild("Coconut Bay") or sp:FindFirstChild("Coconuts"))
				local region = bay and (bay:FindFirstChild("SpawnRegion") or bay:FindFirstChildWhichIsA("BasePart", true))
				if region and region:IsA("BasePart") and dist(region.Position) > 25 then
					tp(region.Position, nil)
					task.wait(1.5)
				else
					task.wait(2)
				end
			end
		else
			task.wait(0.6)
		end
	end
end)

bind(LP.Idled, function()
	if st.antiAfk then
		pcall(function()
			local v = vu()
			v:CaptureController()
			v:ClickButton2(Vector2.new())
		end)
	end
end)

bind(LP.CharacterAdded, function(ch)
	task.wait(1)
	lockTarget, lockHits, lockHp, lockBack = nil, 0, nil, nil
	applyMovement()
	bind(ch.ChildAdded, function(c)
		if c:IsA("Tool") then
			task.wait(0.1)
			applyCombat(c)
		end
	end)
end)

local cc0 = char()
if cc0 then
	for _, c in ipairs(cc0:GetChildren()) do
		if c:IsA("Tool") then pcall(applyCombat, c) end
	end
end
