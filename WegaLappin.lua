-- BUILD: 2026-12-10-1.9 · coolhub-freaks
local P, CG, RS, Run, UIS, Tween = game:GetService("Players"), game:GetService("CoreGui"), game:GetService("ReplicatedStorage"), game:GetService("RunService"), game:GetService("UserInputService"), game:GetService("TweenService")
local SGui, Light = game:GetService("StarterGui"), game:GetService("Lighting")
local LP = P.LocalPlayer

local BUILD = "1.9"
local function log(t) print("[CoolHub] " .. tostring(t)) end
local function notify(t)
	pcall(function() SGui:SetCore("SendNotification", { Title = "Freaks", Text = tostring(t), Duration = 3 }) end)
end

local conns = {}
local function bind(s, f)
	local c = s:Connect(f)
	table.insert(conns, c)
	return c
end

local guiParent = (type(gethui) == "function" and gethui()) or CG
if not pcall(function() return guiParent.Name end) then guiParent = LP:WaitForChild("PlayerGui") end
if guiParent:FindFirstChild("CoolHub_Freaks") then guiParent.CoolHub_Freaks:Destroy() end

local SG = Instance.new("ScreenGui", guiParent)
SG.Name = "CoolHub_Freaks"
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
	local c = workspace.CurrentCamera
	if c then return c.ViewportSize end
	return Vector2.new(1280, 720)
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
	scObj.Scale = math.clamp(math.min((vp.X - 16) / 485, (vp.Y - TOP_INSET - BOTTOM_GAP) / 305), 0.55, 1)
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

local T = Instance.new("TextLabel", H) T.Size = UDim2.new(1, -90, 1, 0) T.Position = UDim2.new(0, 14, 0, 0) T.Text = "COOLHUB // FREAKS"
T.TextColor3 = Color3.new(1, 1, 1) T.BackgroundTransparency = 1 T.TextXAlignment = Enum.TextXAlignment.Left T.Font = Enum.Font.GothamBlack T.TextSize = 14
Instance.new("UIPadding", T).PaddingLeft = UDim.new(0, 4)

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
	b.BackgroundColor3 = w and Color3.fromRGB(245, 245, 245) or Color3.fromRGB(24, 24, 24) b.TextColor3 = w and Color3.fromRGB(10, 10, 10) or Color3.fromRGB(240, 240, 240)
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)
	local sb = Instance.new("UIStroke", b) sb.Color = w and Color3.new(1, 1, 1) or Color3.fromRGB(65, 65, 65) sb.Thickness = 1
	return b
end
local function tog(b, s, t)
	b.Text = t .. (s and ": ON" or ": OFF")
	b.BackgroundColor3 = s and Color3.fromRGB(245, 245, 245) or Color3.fromRGB(24, 24, 24)
	b.TextColor3 = s and Color3.fromRGB(10, 10, 10) or Color3.fromRGB(240, 240, 240)
end
local function head(p, t)
	local l = Instance.new("TextLabel", p) l.Size = UDim2.new(1, 0, 0, 18) l.BackgroundTransparency = 1 l.Text = t
	l.TextColor3 = Color3.fromRGB(200, 200, 200) l.Font = Enum.Font.GothamBlack l.TextSize = 10 l.TextXAlignment = Enum.TextXAlignment.Left
	return l
end

local st = {
	espFreaks = true, espDolls = false, espFinal = true, espTp = false, alert = false, alertRadius = 40,
	autoDoll = false, autoNext = false, autoObby = false, hardLaps = false,
	speed = 16, jump = 50, infJump = false, noclip = false, fly = false,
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
	local row = Instance.new("Frame", p) row.Size = UDim2.new(1, 0, 0, 32) row.BackgroundColor3 = Color3.fromRGB(24, 24, 24)
	Instance.new("UICorner", row).CornerRadius = UDim.new(0, 7)
	local rs2 = Instance.new("UIStroke", row) rs2.Color = Color3.fromRGB(65, 65, 65)
	local bMin = Instance.new("TextButton", row) bMin.Size = UDim2.new(0, 44, 1, 0) bMin.Text = "-" .. stepv
	bMin.Font = Enum.Font.GothamBlack bMin.TextSize = 11 bMin.BackgroundColor3 = Color3.fromRGB(36, 36, 36) bMin.TextColor3 = Color3.new(1, 1, 1)
	Instance.new("UICorner", bMin).CornerRadius = UDim.new(0, 7)
	local box = Instance.new("TextBox", row) box.Size = UDim2.new(1, -90, 1, 0) box.Position = UDim2.new(0, 46, 0, 0) box.BackgroundTransparency = 1
	box.TextColor3 = Color3.fromRGB(245, 245, 245) box.Font = Enum.Font.GothamBold box.TextSize = 11
	box.Text = tostring(st[key]) box.PlaceholderText = tostring(minv) .. " - " .. tostring(maxv)
	local bPl = Instance.new("TextButton", row) bPl.Size = UDim2.new(0, 44, 1, 0) bPl.Position = UDim2.new(1, -44, 0, 0) bPl.Text = "+" .. stepv
	bPl.Font = Enum.Font.GothamBlack bPl.TextSize = 11 bPl.BackgroundColor3 = Color3.fromRGB(245, 245, 245) bPl.TextColor3 = Color3.fromRGB(10, 10, 10)
	Instance.new("UICorner", bPl).CornerRadius = UDim.new(0, 7)
	local function setv(v)
		st[key] = math.clamp(math.floor(tonumber(v) or st[key]), minv, maxv)
		box.Text = tostring(st[key])
	end
	bind(bMin.MouseButton1Click, function() setv(st[key] - stepv) end)
	bind(bPl.MouseButton1Click, function() setv(st[key] + stepv) end)
	bind(box.FocusLost, function() setv(box.Text) end)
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
local function fire(remote, ...)
	if not remote then return false end
	local args = table.pack(...)
	return pcall(function() remote:FireServer(table.unpack(args, 1, args.n)) end)
end
local function gv() return RS:FindFirstChild("Game_Values") end
local function curLap()
	local g = gv()
	local l = g and g:FindFirstChild("Lap")
	return l and l.Value or 0
end
local function hidden(m)
	if m:GetAttribute("Hide") == true then return true end
	local c = m:FindFirstChild("Hide")
	return (c and c.Value == true) or false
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
		if text and e.label and e.label.Text ~= text then e.label.Text = text end
		return
	end
	pcall(function()
		local h = Instance.new("Highlight")
		h.FillColor, h.OutlineColor = col, col
		h.FillTransparency = 0.55
		h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		h.Parent = part
		local rec = { h = h }
		if text then
			local bb = Instance.new("BillboardGui")
			bb.Size = UDim2.new(0, 150, 0, 18)
			bb.StudsOffset = Vector3.new(0, 4, 0)
			bb.AlwaysOnTop = true
			bb.Parent = part
			local l = Instance.new("TextLabel", bb)
			l.Size = UDim2.new(1, 0, 1, 0) l.BackgroundTransparency = 1 l.Font = Enum.Font.Code
			l.TextSize = 11 l.TextColor3 = col l.TextStrokeTransparency = 0.3 l.Text = text
			rec.bb, rec.label = bb, l
		end
		espSet[part] = rec
	end)
end

-- ==== уроды ====
local FREAK_COL = {
	Wega = Color3.fromRGB(255, 120, 200),
	Rory = Color3.fromRGB(255, 80, 80),
	Maltigi = Color3.fromRGB(255, 190, 60),
	Retro = Color3.fromRGB(120, 255, 140),
	Urio = Color3.fromRGB(150, 130, 255),
	FoolishWega = Color3.fromRGB(255, 60, 255),
}
local function partOf(m)
	return m:FindFirstChild("Hitbox") or m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart")
end
local function freakParts()
	local out = {}
	for _, folderName in ipairs({ "Freaks", "Enemies" }) do
		local f = workspace:FindFirstChild(folderName)
		if f then
			for _, m in ipairs(f:GetChildren()) do
				if m:IsA("Model") then
					local part = partOf(m)
					if part then table.insert(out, { m = m, part = part }) end
				end
			end
		end
	end
	return out
end
local function nearestFreak()
	local best, bd = nil, math.huge
	for _, e in ipairs(freakParts()) do
		local d = dist(e.part.Position)
		if d < bd then best, bd = e, d end
	end
	return best, bd
end

-- ==== виги ====
local function vigParts()
	local out = {}
	local f = workspace:FindFirstChild("Dolls")
	if not f then return out end
	for _, m in ipairs(f:GetChildren()) do
		if m:IsA("Model") and m.Name ~= "FinalDoll" and not hidden(m) then
			local part = partOf(m)
			if part then table.insert(out, part) end
		end
	end
	return out
end
local function finalDollPart()
	local f = workspace:FindFirstChild("Dolls")
	local m = f and f:FindFirstChild("FinalDoll")
	if m and not hidden(m) then return partOf(m) end
	return nil
end
local function totalDollsUI()
	local pg = LP:FindFirstChild("PlayerGui")
	local d = pg and pg:FindFirstChild("Doll_Indicator")
	local t = d and d:FindFirstChild("TotalDolls")
	return t and t.Text or nil
end

-- ==== телепорты ====
local function seqs()
	local out = {}
	local e = RS:FindFirstChild("EscapeSequences")
	if not e then return out end
	for _, s in ipairs(e:GetChildren()) do table.insert(out, s) end
	table.sort(out, function(a, b) return a.Name < b.Name end)
	return out
end
local function gns()
	local map = workspace:FindFirstChild("Map")
	return map and map:FindFirstChild("GameNecessaryStuff")
end

-- ==== полёт ====
local flyBV, flyBG
local function setFly(on)
	local r, h = root(), hum()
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

-- ==== основной цикл ====
local lastAlert = 0
local flash = Instance.new("Frame", SG)
flash.Size = UDim2.new(1, 0, 1, 0)
flash.BackgroundColor3 = Color3.fromRGB(255, 40, 40)
flash.BackgroundTransparency = 1
flash.BorderSizePixel = 0
flash.ZIndex = 50

task.spawn(function()
	while SG.Parent do
		task.wait(0.2)
		local h = hum()
		if h then
			if h.WalkSpeed ~= st.speed then h.WalkSpeed = st.speed end
			if h.UseJumpPower then
				if h.JumpPower ~= st.jump then h.JumpPower = st.jump end
			elseif h.JumpHeight ~= st.jump / 7 then
				h.JumpHeight = st.jump / 7
			end
		end
		if st.noclip and char() then
			for _, p in ipairs(char():GetDescendants()) do
				if p:IsA("BasePart") and p.CanCollide then p.CanCollide = false end
			end
		end
		if st.fly and flyBV and flyBG then
			local cam = workspace.CurrentCamera
			flyBG.CFrame = cam.CFrame
			flyBV.Velocity = h and h.MoveDirection.Magnitude > 0 and cam.CFrame.LookVector * 60 or Vector3.zero
		end
		if st.alert then
			local f, d = nearestFreak()
			if f and d < st.alertRadius and os.clock() - lastAlert > 1.5 then
				lastAlert = os.clock()
				notify(f.m.Name .. " — " .. math.floor(d) .. " студов")
				flash.BackgroundTransparency = 0.7
				Tween:Create(flash, TweenInfo.new(0.45), { BackgroundTransparency = 1 }):Play()
			end
		end
		local vigs = vigParts()
		local holdLast = st.autoNext and #vigs == 0 and finalDollPart() ~= nil and portalPart() ~= nil
		if st.autoDoll and not holdLast then
			local best, bd = nil, math.huge
			for _, p in ipairs(vigs) do
				local d = dist(p.Position)
				if d < bd then best, bd = p, d end
			end
			if best then
				if bd > 6 then tp(best.Position) else
					local r = root()
					if r and firetouchinterest then pcall(function() firetouchinterest(r, best, 0) firetouchinterest(r, best, 1) end) end
					task.wait(0.3)
				end
			end
		end
		if st.autoObby then
			fire(RS:FindFirstChild("Remotes") and RS.Remotes:FindFirstChild("ObbyComplete"))
			local g = gv()
			local inU = g and g:FindFirstChild("In_Urio_Section")
			if inU and inU.Value then
				local lap = g:FindFirstChild("Lap")
				local seq = lap and RS:FindFirstChild("EscapeSequences") and RS.EscapeSequences:FindFirstChild("M" .. tostring(lap.Value))
				local up = seq and seq:FindFirstChild("UrioTeleport")
				if up then tp(up.Position) end
			end
			task.wait(1)
		end
	end
end)

-- ESP обновление
task.spawn(function()
	while SG.Parent do
		task.wait(0.8)
		local want = {}
		if st.espFreaks then
			for _, e in ipairs(freakParts()) do
				want[e.part] = { FREAK_COL[e.m.Name] or Color3.fromRGB(255, 90, 90), e.m.Name }
			end
		end
		if st.espDolls then
			for _, p in ipairs(vigParts()) do want[p] = { Color3.fromRGB(120, 230, 255), "виги" } end
		end
		if st.espFinal then
			local p = finalDollPart()
			if p then want[p] = { Color3.fromRGB(255, 230, 90), "ПОСЛЕДНИЙ" } end
		end
		if st.espTp then
			local g = gns()
			if g then
				for _, m in ipairs(g:GetChildren()) do
					local p = m:FindFirstChildWhichIsA("BasePart")
					if p then want[p] = { Color3.fromRGB(200, 200, 120), m.Name } end
				end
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

-- ==== ИНФО ====
local infoLbl
local function refreshInfo()
	if not infoLbl then return end
	local g = gv()
	if not g then infoLbl.Text = "нет Game_Values" return end
	local lap = g:FindFirstChild("Lap")
	local mode = g:FindFirstChild("Mode")
	local act = g:FindFirstChild("Game_Active")
	local inU = g:FindFirstChild("In_Urio_Section")
	infoLbl.Text = "Круг: " .. tostring(lap and lap.Value) .. " | режим: " .. tostring(mode and mode.Value) ..
		" | идёт: " .. tostring(act and act.Value) .. " | Urio: " .. tostring(inU and inU.Value) ..
		" | виги: " .. tostring(#vigParts()) .. " | финал: " .. tostring(finalDollPart() ~= nil) ..
		" | UI: " .. tostring(totalDollsUI())
end

-- ==== ВКЛАДКА 1: ESP ===
toggle(pgs[1], "Уроды", "espFreaks")
toggle(pgs[1], "виги", "espDolls")
toggle(pgs[1], "Последний виги", "espFinal")
toggle(pgs[1], "Точки карты", "espTp")
toggle(pgs[1], "Сигнал при сближении", "alert")
stepper(pgs[1], "Дистанция сигнала", "alertRadius", 10, 120, 5)

-- ==== ВКЛАДКА 2: КРУГИ ===
head(pgs[2], "ВЫБОР КРУГА")
for i = 1, 7 do
	local b = btn(pgs[2], "Круг " .. i, false)
	bind(b.MouseButton1Click, function()
		if st.hardLaps then
			fire(RS:FindFirstChild("Enable_Hard_Mode"), true)
			task.wait(0.2)
			log("РАЗРЫВ ЖОПЫ, Круг " .. i .. " -> " .. tostring(fire(RS:FindFirstChild("Remotes") and RS.Remotes:FindFirstChild("LapSelect"), i)))
		else
			log("Круг " .. i .. " -> " .. tostring(fire(RS:FindFirstChild("Remotes") and RS.Remotes:FindFirstChild("LapSelect"), i)))
		end
	end)
end
head(pgs[2], "РАЗРЫВ ЖОПЫ")
toggle(pgs[2], "Хард-режим", "hardLaps")
local bHard = btn(pgs[2], "Включить РАЗРЫВ ЖОПЫ", false)
bind(bHard.MouseButton1Click, function()
	log("Enable_Hard_Mode -> " .. tostring(fire(RS:FindFirstChild("Enable_Hard_Mode"), true)))
end)
local bNext = btn(pgs[2], "Следующий Круг", false)
bind(bNext.MouseButton1Click, function()
	local n = curLap() + 1
	log("LapSelect " .. n .. " -> " .. tostring(fire(RS:FindFirstChild("Remotes") and RS.Remotes:FindFirstChild("LapSelect"), n)))
end)
head(pgs[2], "АВТО")
toggle(pgs[2], "Авто-сбор вигов", "autoDoll")
toggle(pgs[2], "Авто-переход после вигов", "autoNext")
toggle(pgs[2], "Авто-проход секции Urio", "autoObby")
head(pgs[2], "ФИНИШ")
local bFin = btn(pgs[2], "Отметить Круг пройденным", false)
bind(bFin.MouseButton1Click, function()
	log("FinishedLap -> " .. tostring(fire(RS:FindFirstChild("FinishedLap"))))
end)

-- ==== ВКЛАДКА 3: ДВИЖЕНИЕ ===
stepper(pgs[3], "Скорость", "speed", 16, 300, 2)
stepper(pgs[3], "Прыжок", "jump", 50, 300, 5)
toggle(pgs[3], "Беск. прыжок", "infJump")
toggle(pgs[3], "Noclip", "noclip")
toggle(pgs[3], "Полёт", "fly", function(on)
	if on then setFly(true) elseif flyBV then setFly(false) end
end)

-- ==== ВКЛАДКА 4: ТП ===
head(pgs[4], "СЕКЦИИ")
for _, s in ipairs(seqs()) do
	local row = Instance.new("Frame", pgs[4]) row.Size = UDim2.new(1, 0, 0, 30) row.BackgroundTransparency = 1
	local l = Instance.new("TextLabel", row) l.Size = UDim2.new(0, 78, 1, 0) l.BackgroundTransparency = 1 l.Text = s.Name
	l.Font = Enum.Font.GothamBold l.TextSize = 10 l.TextColor3 = Color3.fromRGB(220, 220, 220) l.TextXAlignment = Enum.TextXAlignment.Left
	local bIn = Instance.new("TextButton", row) bIn.Size = UDim2.new(0, 70, 1, 0) bIn.Position = UDim2.new(0, 82, 0, 0) bIn.Text = "вход"
	bIn.Font = Enum.Font.GothamSemibold bIn.TextSize = 10 bIn.BackgroundColor3 = Color3.fromRGB(24, 24, 24) bIn.TextColor3 = Color3.fromRGB(240, 240, 240)
	Instance.new("UICorner", bIn).CornerRadius = UDim.new(0, 6)
	local bOut = Instance.new("TextButton", row) bOut.Size = UDim2.new(0, 70, 1, 0) bOut.Position = UDim2.new(1, -70, 0, 0) bOut.Text = "выход"
	bOut.Font = Enum.Font.GothamSemibold bOut.TextSize = 10 bOut.BackgroundColor3 = Color3.fromRGB(245, 245, 245) bOut.TextColor3 = Color3.fromRGB(10, 10, 10)
	Instance.new("UICorner", bOut).CornerRadius = UDim.new(0, 6)
	bind(bIn.MouseButton1Click, function()
		local p = s:FindFirstChild("Teleport")
		if p then tp(p.Position) log("тп " .. s.Name .. " вход") end
	end)
	bind(bOut.MouseButton1Click, function()
		local p = s:FindFirstChild("UrioTeleport")
		if p then tp(p.Position) log("тп " .. s.Name .. " выход") end
	end)
end
head(pgs[4], "ТОЧКИ КАРТЫ")
for _, name in ipairs({ "LapTeleport", "StartTeleporter", "RetroEndTP", "LapSelectionPosition", "PracticeDeathPosition", "LapCameraPosition", "PipeLocation" }) do
	local b = btn(pgs[4], name, false)
	bind(b.MouseButton1Click, function()
		local g = gns()
		local p = g and g:FindFirstChild(name)
		if p then tp(p.Position) log("тп " .. name) end
	end)
end
local bPortal = btn(pgs[4], "Портал Круга", false)
bind(bPortal.MouseButton1Click, function()
	local p = portalPart()
	if p then tp(p.Position) end
end)
local bSelect = btn(pgs[4], "К выбору Круга", false)
bind(bSelect.MouseButton1Click, function()
	local p = RS:FindFirstChild("LapSelection")
	if p then tp(p.Position) end
end)
local bHardPart = btn(pgs[4], "К плите РАЗРЫВА ЖОПЫ", false)
bind(bHardPart.MouseButton1Click, function()
	local p = RS:FindFirstChild("HardMode")
	if p then tp(p.Position) end
end)
local bFool = btn(pgs[4], "К FOOL", false)
bind(bFool.MouseButton1Click, function()
	local p = RS:FindFirstChild("FOOL")
	if p then tp(p.Position) end
end)

-- ==== ВКЛАДКА 5: ИНФО ===
infoLbl = Instance.new("TextLabel", pgs[5])
infoLbl.Size = UDim2.new(1, 0, 0, 56)
infoLbl.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
infoLbl.Font = Enum.Font.GothamMedium
infoLbl.TextSize = 10
infoLbl.TextWrapped = true
infoLbl.TextColor3 = Color3.fromRGB(160, 230, 180)
infoLbl.Text = "—"
task.spawn(function()
	while SG.Parent do
		refreshInfo()
		task.wait(0.5)
	end
end)
local bData = btn(pgs[5], "Запросить данные (Get_Data)", false)
bind(bData.MouseButton1Click, function()
	local gd = RS:FindFirstChild("Get_Data")
	if gd then
		local ok = pcall(function() gd:FireServer() end)
		log("Get_Data " .. tostring(ok))
	end
end)
local bRank = btn(pgs[5], "Ранг (GetRank)", false)
bind(bRank.MouseButton1Click, function()
	local g = RS:FindFirstChild("GetRank")
	if g then
		local ok, a, b2 = pcall(function() return g:Fire() end)
		log("GetRank " .. tostring(ok) .. " " .. tostring(a) .. " " .. tostring(b2))
	end
end)
local bProbe = btn(pgs[5], "Проба ремоутов", false)
bind(bProbe.MouseButton1Click, function()
	local rem = RS:FindFirstChild("Remotes")
	if not rem then log("нет Remotes") return end
	for _, n in ipairs({ "Teleport", "TeleportRemote", "ObbyComplete", "Entered_Urio", "ClientSentRemote" }) do
		local r = rem:FindFirstChild(n)
		if r then
			local ok = pcall(function() r:FireServer() end)
			log(n .. " пустой -> " .. tostring(ok))
		end
	end
end)

-- ==== ПОРТАЛ ====
local function portalPart()
	local map = workspace:FindFirstChild("Map")
	local lap = map and map:FindFirstChild("Lap")
	local lp = lap and lap:FindFirstChild("LapPortal") or workspace:FindFirstChild("LapPortal", true)
	if not lp then return nil end
	local hb = lp:FindFirstChild("HitBox")
	if hb and hb:IsA("BasePart") then return hb end
	return lp:FindFirstChildWhichIsA("BasePart", true)
end

-- ==== АВТО-ПЕРЕХОД ====
-- Триггер: обычные виги кончились, FinalDoll на карте, портал есть.
-- Финальный Круг (портала нет дольше 1 с): добираем FinalDoll, забег закрывается сам.
local FINAL_DEBOUNCE = 1.0
local lastSeenPortal, lastLap, cd, saidLast = 0, -1, 0, false

local function enterLap()
	local p, r = portalPart(), root()
	if not (p and r) then return false end
	pcall(function()
		r.CFrame = p.CFrame + Vector3.new(0, 2, 0)
		r.AssemblyLinearVelocity = Vector3.new(0, -80, 0)
	end)
	fire(RS:FindFirstChild("FinishedLap"))
	return true
end

local function grabPart(p)
	local r = root()
	if not (p and r) then return end
	pcall(function()
		r.CFrame = p.CFrame + Vector3.new(0, 1, 0)
		r.AssemblyLinearVelocity = Vector3.new()
	end)
end

task.spawn(function()
	while SG.Parent do
		task.wait(0.12)
		if not st.autoNext then
			saidLast = false
			continue
		end

		local lap = curLap()
		if lap ~= lastLap then
			lastLap = lap
			cd = tick() + 1.5
		end

		local p = portalPart()
		if p then lastSeenPortal = tick() end
		local fin = (tick() - lastSeenPortal) > FINAL_DEBOUNCE
		local vigs = vigParts()
		local final = finalDollPart()

		if fin then
			if not saidLast then
				saidLast = true
				notify("финальный Круг — добираю виги")
			end
			if #vigs > 0 then
				grabPart(vigs[1])
			elseif final then
				grabPart(final)
			elseif p then
				enterLap()
			end
		elseif tick() >= cd then
			if #vigs == 0 and final and p then
				enterLap()
			elseif #vigs == 0 and final and not p then
				grabPart(final)
			else
				saidLast = false
			end
		end
	end
end)

bind(CB.MouseButton1Click, function()
	for _, c in ipairs(conns) do if c.Connected then pcall(function() c:Disconnect() end) end end
	if flyBV then pcall(setFly, false) end
	SG:Destroy()
end)

print("[CoolHub] FREAKS build " .. BUILD .. " загружен")
