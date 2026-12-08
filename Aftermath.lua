--[[ CoolHub | AFTERMATH ]]

local P, RS, Run, UIS = game:GetService("Players"), game:GetService("ReplicatedStorage"), game:GetService("RunService"), game:GetService("UserInputService")
local CG, RF = game:GetService("CoreGui"), game:GetService("ReplicatedFirst")
local LP = P.LocalPlayer

print("[AF] старт")

local WHITE = Color3.fromRGB(245, 245, 245)
local INK = Color3.fromRGB(10, 10, 10)
local PANEL = Color3.fromRGB(24, 24, 24)
local GREY = Color3.fromRGB(160, 160, 160)
local EDGE = Color3.fromRGB(65, 65, 65)

local CFG = {
    approach = true, mode = "glide", range = 8, step = 4,
    settle = 0.22, gap = 0.35, jitter = 0.25,
    equip = true, returnBack = false, quiet = false,
}

local STATE = {
    autoRepair = false, barriers = true,
    esp = { gen = false, pipes = false, grid = false, valve = false, door = false, hammer = false, exit = false },
}

local presses = 0

local Events = RS:FindFirstChild("Events")
if not Events then Events = RS:WaitForChild("Events", 5) end
local GameConfig = RS:FindFirstChild("GameConfig")

local function remote(n)
    return Events and Events:FindFirstChild(n) or nil
end

local REP_GEN, REP_PIPE, REP_GRID = remote("RepairGenerator"), remote("RepairPipe"), remote("RepairPowergrid")

local function stat(k, v)
    local f = _G.CoolHub_AddStat
    if type(f) == "function" then pcall(f, k, v or 1) end
end

local function char() return LP.Character end
local function hrp()
    local c = char()
    return c and c:FindFirstChild("HumanoidRootPart")
end
local function hum()
    local c = char()
    return c and c:FindFirstChildOfClass("Humanoid")
end
local function dist(part)
    local b = hrp()
    if not (b and part) then return math.huge end
    return (b.Position - part.Position).Magnitude
end

-- ======================= поиск по карте =======================

local snap, snapAt = nil, 0

local function buildSnap()
    snap = {}
    for _, d in ipairs(workspace:GetDescendants()) do
        local l = snap[d.Name]
        if not l then
            l = {}
            snap[d.Name] = l
        end
        l[#l + 1] = d
    end
    snapAt = os.clock()
    return snap
end

local function getSnap(force)
    if force or not snap or os.clock() - snapAt > 1 then return buildSnap() end
    return snap
end

local function allNamed(name, force)
    local s = getSnap(force)
    return s[name] or {}
end

local function firstNamed(name, force)
    local l = allNamed(name, force)
    for _, d in ipairs(l) do
        if d.Parent then return d end
    end
    return nil
end

local function firstPart(name, needClick, force)
    for _, d in ipairs(allNamed(name, force)) do
        if d.Parent and d:IsA("BasePart") then
            if not needClick or d:FindFirstChildOfClass("ClickDetector") then return d end
        end
    end
    return nil
end

local function pipeList(force)
    local out = {}
    local f = firstNamed("Pipes", force)
    if f then
        for _, p in ipairs(f:GetChildren()) do
            if p:FindFirstChild("IsBroken") or p:FindFirstChild("BreakCount") then out[#out + 1] = p end
        end
    end
    if #out == 0 then
        for _, d in ipairs(workspace:GetDescendants()) do
            if d:FindFirstChild("IsBroken") and d:FindFirstChild("Hole") then out[#out + 1] = d end
        end
    end
    return out
end

local function genPart(force) return firstNamed("GenFixPart", force) end
local function gridPart(force) return firstNamed("FixGridPart", force) end
local function doorPart(force) return firstNamed("FixDoorPart", force) end
local function hammerPart(force) return firstPart("Hammer", true, force) end
local function valvePart(force) return firstPart("Valve", true, force) or firstPart("Valve", false, force) end
local function exitPart(force) return firstPart("EndTrigger", false, force) end

local conns = {}
local function bind(sig, fn)
    local c = sig:Connect(fn)
    table.insert(conns, c)
    return c
end

local function click(b, fn)
    b.Active = true
    local busy = false
    local function run()
        if busy then return end
        busy = true
        presses += 1
        local ok, err = pcall(fn)
        if not ok then
            warn("[AF] кнопка: " .. tostring(err))
            print("[AF] кнопка: " .. tostring(err))
        end
        task.delay(0.15, function() busy = false end)
    end
    b.MouseButton1Click:Connect(run)
    b.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            run()
        end
    end)
end

-- ======================= барьеры =======================

local function eachBarrier(cb)
    for _, p in ipairs(allNamed("KickBarrier")) do
        if p.Parent and p:IsA("BasePart") then cb(p) end
    end
    for _, p in ipairs(allNamed("Barrier")) do
        if p.Parent and p:IsA("BasePart") then cb(p) end
    end
end

local function applyBarriers()
    local off = STATE.barriers
    eachBarrier(function(p) p.CanTouch = not off end)
end

-- ======================= ESP =======================

local ESP_GROUPS = {
    { id = "gen", name = "Генератор", color = Color3.fromRGB(255, 95, 95),
      find = function()
          local p = genPart()
          return p and { p } or {}
      end },
    { id = "pipes", name = "Трубы", color = Color3.fromRGB(255, 170, 60),
      find = function() return pipeList() end },
    { id = "grid", name = "Электросеть", color = Color3.fromRGB(255, 235, 80),
      find = function()
          local p = gridPart()
          return p and { p } or {}
      end },
    { id = "valve", name = "Вентиль", color = Color3.fromRGB(90, 200, 255),
      find = function()
          local p = valvePart()
          return p and { p } or {}
      end },
    { id = "door", name = "Дверь", color = Color3.fromRGB(120, 255, 140),
      find = function()
          local p = doorPart()
          return p and { p } or {}
      end },
    { id = "hammer", name = "Молоток", color = WHITE,
      find = function()
          local p = hammerPart()
          return p and { p } or {}
      end },
    { id = "exit", name = "Выход", color = Color3.fromRGB(200, 140, 255),
      find = function()
          local p = exitPart()
          return p and { p } or {}
      end },
}

local espActive, espGroup = {}, {}

local function clearHL(inst)
    local h = espActive[inst]
    if h then pcall(function() h:Destroy() end) end
    espActive[inst] = nil
    espGroup[inst] = nil
end

local function syncESP()
    local wanted = {}
    for _, g in ipairs(ESP_GROUPS) do
        if STATE.esp[g.id] then
            for _, inst in ipairs(g.find()) do
                if inst and inst.Parent and (inst:IsA("BasePart") or inst:IsA("Model")) then
                    wanted[inst] = g
                end
            end
        end
    end
    for inst in pairs(espActive) do
        if not wanted[inst] or not inst.Parent then clearHL(inst) end
    end
    for inst, g in pairs(wanted) do
        if inst.Parent then
            local h = espActive[inst]
            if h and espGroup[inst] ~= g.id then
                clearHL(inst)
                h = nil
            end
            if not h then
                h = Instance.new("Highlight")
                h.Name = "CoolHubESP"
                h.Adornee = inst
                h.FillColor = g.color
                h.FillTransparency = CFG.quiet and 1 or 0.7
                h.OutlineColor = g.color
                h.OutlineTransparency = 0
                h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                h.Parent = inst
                espActive[inst] = h
                espGroup[inst] = g.id
            end
        end
    end
end

local espClock = 0
bind(Run.Heartbeat, function(dt)
    espClock += dt
    if espClock >= 0.5 then
        espClock = 0
        syncESP()
    end
end)

-- ======================= перемещение =======================

local function groundAt(pos)
    local pr = RaycastParams.new()
    pr.FilterType = Enum.RaycastFilterType.Exclude
    pr.FilterDescendantsInstances = { char() }
    local r = workspace:Raycast(pos + Vector3.new(0, 8, 0), Vector3.new(0, -30, 0), pr)
    if r then return r.Position end
    return pos
end

local function settleDown(limit)
    local body = hrp()
    local t = os.clock()
    while os.clock() - t < (limit or 0.9) do
        if not body or not body.Parent then break end
        if body.AssemblyLinearVelocity.Magnitude < 2.5 then break end
        Run.Heartbeat:Wait()
    end
    if body and body.Parent then body.AssemblyLinearVelocity = Vector3.zero end
end

local function spotNear(part, r)
    local body = hrp()
    if not body then return nil end
    local flat = body.Position - part.Position
    flat = Vector3.new(flat.X, 0, flat.Z)
    if flat.Magnitude < 0.1 then flat = Vector3.new(0, 0, 1) end
    return groundAt(part.Position + flat.Unit * r) + Vector3.new(0, 3, 0)
end

local function travelTo(target)
    local body, humanoid = hrp(), hum()
    if not (body and humanoid and target) then return false end
    if humanoid.Sit then humanoid.Sit = false end

    local dest = spotNear(target, CFG.range)
    if not dest then return false end
    local look = CFrame.lookAt(dest, Vector3.new(target.Position.X, dest.Y, target.Position.Z))

    if CFG.mode == "instant" then
        body.CFrame = look
        body.AssemblyLinearVelocity = Vector3.zero
        return true
    end

    if CFG.mode == "walk" then
        humanoid:MoveTo(dest)
        local t = os.clock()
        while os.clock() - t < 3 do
            Run.Heartbeat:Wait()
            if not body.Parent then return false end
            if (body.Position - dest).Magnitude < 4 then break end
        end
        return true
    end

    local guard = 0
    while guard < 500 do
        guard += 1
        if not body.Parent then return false end
        local delta = dest - body.Position
        if delta.Magnitude <= CFG.step then
            body.CFrame = look
            break
        end
        local np = body.Position + delta.Unit * CFG.step
        body.CFrame = CFrame.new(np, np + delta.Unit)
        body.AssemblyLinearVelocity = Vector3.zero
        Run.Heartbeat:Wait()
    end
    body.AssemblyLinearVelocity = Vector3.zero
    return true
end

local function ensureNear(part)
    if dist(part) <= CFG.range then return true end
    for _ = 1, 2 do
        travelTo(part)
        settleDown(0.6)
        if dist(part) <= CFG.range then return true end
    end
    local body = hrp()
    if body then
        local spot = spotNear(part, math.min(CFG.range, 6))
        if spot then
            body.CFrame = CFrame.new(spot)
            body.AssemblyLinearVelocity = Vector3.zero
            settleDown(0.5)
        end
    end
    return dist(part) <= CFG.range + 3
end

local function equipHammer()
    if not CFG.equip then return true end
    local c, humanoid = char(), hum()
    if not humanoid then return false end
    if c:FindFirstChild("Hammer") then return true end
    local bp = LP:FindFirstChild("Backpack")
    local tool = bp and bp:FindFirstChild("Hammer")
    if tool then pcall(function() humanoid:EquipTool(tool) end) end
    return true
end

-- ======================= очередь =======================

local queue, queueBusy = {}, false

local function enqueue(fn)
    if #queue >= 4 then return false end
    queue[#queue + 1] = fn
    return true
end

task.spawn(function()
    while true do
        task.wait(0.05)
        if not queueBusy and #queue > 0 then
            queueBusy = true
            local fn = table.remove(queue, 1)
            local ok, err = pcall(fn)
            if not ok then print("[AF] задание: " .. tostring(err)) end
            task.wait(CFG.gap + math.random() * CFG.jitter)
            queueBusy = false
        end
    end
end)

-- ======================= ремонт =======================

local lastFire = {}

local function cooled(k, s)
    local t = os.clock()
    if lastFire[k] and t - lastFire[k] < s then return false end
    lastFire[k] = t
    return true
end

local function fire(rem, obj)
    if not rem then
        print("[AF] нет ремоута")
        return false
    end
    local ok = pcall(function() rem:FireServer(obj) end)
    if not ok then pcall(function() rem:FireServer() end) end
    return true
end

local function job(rem, part, tag)
    return function()
        if not (part and part.Parent) then return end
        local body = hrp()
        if not body then return end
        local prev = body.CFrame
        local moved = false

        if CFG.approach and not CFG.quiet then
            moved = ensureNear(part)
        end

        equipHammer()
        task.wait(CFG.settle + math.random() * 0.12)

        if dist(part) > CFG.range then
            ensureNear(part)
            task.wait(0.15)
        end

        print("[AF] вызов, дистанция " .. math.floor(dist(part)))
        fire(rem, part)
        if tag then stat(tag, 1) end

        if moved and CFG.returnBack then
            task.wait(0.15)
            local b2 = hrp()
            if b2 then
                b2.CFrame = prev
                b2.AssemblyLinearVelocity = Vector3.zero
            end
        end
    end
end

local function generatorBroken()
    local g = firstNamed("Generator", true)
    if not g then return false end
    local on = g:FindFirstChild("IsOn")
    return on ~= nil and on.Value == false
end

local function repairGenerator()
    local part = genPart(true)
    if not part then print("[AF] генератор не найден"); return false end
    if not generatorBroken() then return false end
    if not cooled("gen", 1.6) then return false end
    return enqueue(job(REP_GEN, part, "af_gen"))
end

local function pipeBroken(pipe)
    local b = pipe:FindFirstChild("IsBroken")
    if b and b.Value then return true end
    local c = pipe:FindFirstChild("BreakCount")
    if c and c.Value > 0 then return true end
    return false
end

local function repairPipes()
    local list = pipeList(true)
    if #list == 0 then print("[AF] трубы не найдены"); return 0 end
    local n = 0
    for _, pipe in ipairs(list) do
        if pipeBroken(pipe) and cooled("pipe_" .. pipe.Name, 1.6) then
            local hole = pipe:FindFirstChild("Hole")
            local target = hole and hole:FindFirstChildWhichIsA("BasePart")
            target = target or pipe:FindFirstChildWhichIsA("BasePart")
            if target and enqueue(job(REP_PIPE, target, "af_pipe")) then n += 1 end
        end
    end
    return n
end

local function repairGrid()
    local part = gridPart(true)
    if not part then print("[AF] электросеть не найдена"); return false end
    if not cooled("grid", 1.8) then return false end
    return enqueue(job(REP_GRID, part, "af_grid"))
end

local function doorBroken()
    local d = firstNamed("NoMovingBack", true)
    if not d then return false end
    local b = d:FindFirstChild("IsBroken")
    return b ~= nil and b.Value == true
end

local function repairDoor()
    local part = doorPart(true)
    if not part then print("[AF] дверь не найдена"); return false end
    if not doorBroken() then return false end
    if not cooled("door", 1.8) then return false end
    return enqueue(function()
        ensureNear(part)
        equipHammer()
        task.wait(0.2)
        local cd = part:FindFirstChildOfClass("ClickDetector")
        if cd then pcall(function() fireclickdetector(cd) end) end
        fire(REP_PIPE, part)
        stat("af_door", 1)
    end)
end

local function hasHammer()
    local c = char()
    if c and c:FindFirstChild("Hammer") then return true end
    local bp = LP:FindFirstChild("Backpack")
    return bp ~= nil and bp:FindFirstChild("Hammer") ~= nil
end

local function pickHammer()
    if hasHammer() then return false end
    local h = hammerPart(true)
    if not h then print("[AF] молоток не найден"); return false end
    local cd = h:FindFirstChildOfClass("ClickDetector")
    if not cd then return false end
    enqueue(function()
        ensureNear(h)
        pcall(function() fireclickdetector(cd) end)
        stat("af_hammer", 1)
    end)
    return true
end

local function repairAll()
    repairGenerator()
    repairPipes()
    repairGrid()
    repairDoor()
end

local function tpTo(inst, up)
    local body = hrp()
    if not (body and inst) then return end
    local base = inst:IsA("BasePart") and inst or inst:FindFirstChildWhichIsA("BasePart")
    if not base then return end
    body.CFrame = CFrame.new(groundAt(base.Position) + Vector3.new(0, up or 3, 0))
    body.AssemblyLinearVelocity = Vector3.zero
end

local function tpToName(n, up)
    local i = firstPart(n, false, true)
    if i then tpTo(i, up) end
end

local AC_WORDS = {
    "anticheat", "anti_cheat", "anti-cheat", "antiexploit", "exploit",
    "guard", "protect", "secure", "validate", "check", "hack", "detect", "kick",
}

local function scanAC()
    local hits = {}
    for _, root in ipairs({ LP:FindFirstChild("PlayerScripts"), LP:FindFirstChild("PlayerGui"), RS, workspace, RF }) do
        if root then
            for _, d in ipairs(root:GetDescendants()) do
                if d:IsA("Script") or d:IsA("LocalScript") or d:IsA("ModuleScript") then
                    local low = d.Name:lower()
                    for _, w in ipairs(AC_WORDS) do
                        if string.find(low, w, 1, true) then
                            hits[#hits + 1] = d:GetFullName()
                            break
                        end
                    end
                end
            end
        end
    end
    return hits
end

local function diag()
    local names = { "Generator", "GenFixPart", "Pipes", "Pipe1", "Powergrid", "FixGridPart",
                    "Valve", "NoMovingBack", "FixDoorPart", "Hammer", "EndTrigger", "KickBarriers" }
    local out = {}
    for _, n in ipairs(names) do
        out[#out + 1] = n .. "=" .. #allNamed(n, true)
    end
    out[#out + 1] = "Events=" .. (Events and "да" or "нет")
    out[#out + 1] = "REP=" .. (REP_GEN and "1" or "0") .. (REP_PIPE and "1" or "0") .. (REP_GRID and "1" or "0")
    local s = table.concat(out, "  ")
    print("[AF] диагностика: " .. s)
    return s
end

-- ======================= интерфейс =======================

local SG, M

local okBuild, errBuild = pcall(function()

    for _, root in ipairs({ LP:FindFirstChild("PlayerGui"), CG }) do
        if root then
            for _, g in ipairs(root:GetChildren()) do
                if g:IsA("ScreenGui") and string.find(g.Name:lower(), "aftermath") then
                    pcall(function() g:Destroy() end)
                end
            end
        end
    end

    SG = Instance.new("ScreenGui")
    SG.Name = "CoolHub_AFTERMATH"
    SG.ResetOnSpawn = false
    SG.IgnoreGuiInset = false
    SG.DisplayOrder = 999999
    SG.Parent = LP:WaitForChild("PlayerGui")

    local TOP_INSET, BOTTOM_GAP = 34, 96

    M = Instance.new("Frame", SG)
    M.Size = UDim2.new(0, 485, 0, 305)
    M.Position = UDim2.new(0.5, 0, 0.5, 0)
    M.BackgroundColor3 = Color3.fromRGB(11, 11, 11)
    M.Active = true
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

    local S = Instance.new("UIStroke", M)
    S.Color = WHITE
    S.Thickness = 1.5

    local H = Instance.new("Frame", M)
    H.Size = UDim2.new(1, 0, 0, 40)
    H.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    H.BorderSizePixel = 0
    Instance.new("UICorner", H).CornerRadius = UDim.new(0, 12)

    local drag, dIn, dStart, dragAbs
    bind(H.InputBegan, function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            drag = true dStart = i.Position dragAbs = M.AbsolutePosition
        end
    end)
    bind(H.InputChanged, function(i)
        if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then dIn = i end
    end)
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
    T.Size = UDim2.new(1, -90, 1, 0)
    T.Position = UDim2.new(0, 14, 0, 0)
    T.Text = "COOLHUB // AFTERMATH"
    T.TextColor3 = Color3.new(1, 1, 1)
    T.BackgroundTransparency = 1
    T.TextXAlignment = Enum.TextXAlignment.Left
    T.Font = Enum.Font.GothamBlack
    T.TextSize = 14
    local tPad = Instance.new("UIPadding", T)
    tPad.PaddingLeft = UDim.new(0, 4)

    local MB = Instance.new("TextButton", H)
    MB.Size = UDim2.new(0, 28, 0, 28)
    MB.Position = UDim2.new(1, -68, 0, 6)
    MB.Text = "—"
    MB.Font = Enum.Font.GothamBold
    MB.TextSize = 13
    MB.BackgroundColor3 = WHITE
    MB.TextColor3 = INK
    Instance.new("UICorner", MB).CornerRadius = UDim.new(0, 7)

    local CB = Instance.new("TextButton", H)
    CB.Size = UDim2.new(0, 28, 0, 28)
    CB.Position = UDim2.new(1, -34, 0, 6)
    CB.Text = "X"
    CB.Font = Enum.Font.GothamBold
    CB.TextSize = 13
    CB.BackgroundColor3 = WHITE
    CB.TextColor3 = INK
    Instance.new("UICorner", CB).CornerRadius = UDim.new(0, 7)

    local Body = Instance.new("Frame", M)
    Body.Size = UDim2.new(1, 0, 1, -40)
    Body.Position = UDim2.new(0, 0, 0, 40)
    Body.BackgroundTransparency = 1

    local min = false
    click(MB, function()
        min = not min
        Body.Visible = not min
        M.Size = min and UDim2.new(0, 485, 0, 40) or UDim2.new(0, 485, 0, 305)
        MB.Text = min and "+" or "—"
        task.defer(reclamp)
    end)

    local Side = Instance.new("Frame", Body)
    Side.Size = UDim2.new(0, 128, 1, -14)
    Side.Position = UDim2.new(0, 8, 0, 7)
    Side.BackgroundColor3 = Color3.fromRGB(16, 16, 16)
    Instance.new("UICorner", Side).CornerRadius = UDim.new(0, 10)
    Instance.new("UIListLayout", Side).Padding = UDim.new(0, 5)
    local sPad = Instance.new("UIPadding", Side)
    sPad.PaddingTop = UDim.new(0, 7)
    sPad.PaddingLeft = UDim.new(0, 6)
    sPad.PaddingRight = UDim.new(0, 6)

    local Cont = Instance.new("Frame", Body)
    Cont.Size = UDim2.new(1, -150, 1, -14)
    Cont.Position = UDim2.new(0, 142, 0, 7)
    Cont.BackgroundTransparency = 1

    local tabs, pgs = {}, {}
    local function switch(idx)
        for j = 1, 5 do
            pgs[j].Visible = (j == idx)
            tabs[j].BackgroundColor3 = (j == idx) and WHITE or PANEL
            tabs[j].TextColor3 = (j == idx) and INK or Color3.fromRGB(215, 215, 215)
        end
    end

    for i, n in ipairs({ "ESP", "РЕМОНТ", "БАЙПАС", "ТП", "ИНФО" }) do
        local tb = Instance.new("TextButton", Side)
        tb.Size = UDim2.new(1, 0, 0, 32)
        tb.Text = n
        tb.Font = Enum.Font.GothamBold
        tb.TextSize = 11
        tb.BackgroundColor3 = PANEL
        tb.TextColor3 = Color3.fromRGB(215, 215, 215)
        tb.AutoButtonColor = false
        Instance.new("UICorner", tb).CornerRadius = UDim.new(0, 7)
        tabs[i] = tb

        local sc = Instance.new("ScrollingFrame", Cont)
        sc.Size = UDim2.new(1, 0, 1, 0)
        sc.BackgroundTransparency = 1
        sc.BorderSizePixel = 0
        sc.ScrollBarThickness = 3
        sc.ScrollBarImageColor3 = WHITE
        sc.AutomaticCanvasSize = Enum.AutomaticSize.Y
        sc.CanvasSize = UDim2.new(0, 0, 0, 0)
        sc.Visible = false
        Instance.new("UIListLayout", sc).Padding = UDim.new(0, 5)
        Instance.new("UIPadding", sc).PaddingRight = UDim.new(0, 6)
        pgs[i] = sc

        click(tb, function() switch(i) end)
    end
    switch(1)

    local function btn(p, t, w)
        local b = Instance.new("TextButton", p)
        b.Size = UDim2.new(1, 0, 0, 30)
        b.Text = t
        b.Font = Enum.Font.GothamSemibold
        b.TextSize = 11
        b.BackgroundColor3 = w and WHITE or PANEL
        b.TextColor3 = w and INK or Color3.fromRGB(240, 240, 240)
        b.AutoButtonColor = false
        Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)
        local st = Instance.new("UIStroke", b)
        st.Color = w and Color3.new(1, 1, 1) or EDGE
        st.Thickness = 1
        return b
    end

    local function tog(b, s, t)
        b.Text = t .. (s and ": ON" or ": OFF")
        b.BackgroundColor3 = s and WHITE or PANEL
        b.TextColor3 = s and INK or Color3.fromRGB(240, 240, 240)
    end

    for _, g in ipairs(ESP_GROUPS) do
        local b = btn(pgs[1], g.name .. ": OFF", false)
        click(b, function()
            STATE.esp[g.id] = not STATE.esp[g.id]
            tog(b, STATE.esp[g.id], g.name)
            syncESP()
            stat("af_esp", 1)
        end)
    end

    local bAuto = btn(pgs[2], "АВТО-РЕМОНТ: OFF", true)
    click(bAuto, function()
        STATE.autoRepair = not STATE.autoRepair
        tog(bAuto, STATE.autoRepair, "АВТО-РЕМОНТ")
        if STATE.autoRepair then stat("af_auto", 1) end
    end)

    local bAll = btn(pgs[2], "ПОЧИНИТЬ ВСЁ", false)
    click(bAll, function() repairAll() end)
    local bGen = btn(pgs[2], "Генератор", false)
    click(bGen, function() repairGenerator() end)
    local bPipe = btn(pgs[2], "Все трубы", false)
    click(bPipe, function() repairPipes() end)
    local bGrid = btn(pgs[2], "Электросеть", false)
    click(bGrid, function() repairGrid() end)
    local bDoor = btn(pgs[2], "Дверь", false)
    click(bDoor, function() repairDoor() end)
    local bHam = btn(pgs[2], "Взять молоток", false)
    click(bHam, function() pickHammer() end)

    local bBar = btn(pgs[3], "УБРАТЬ КИК-БАРЬЕРЫ: ON", true)
    click(bBar, function()
        STATE.barriers = not STATE.barriers
        tog(bBar, STATE.barriers, "УБРАТЬ КИК-БАРЬЕРЫ")
        applyBarriers()
    end)

    local bEquip = btn(pgs[3], "Экипировать молоток: ON", true)
    click(bEquip, function()
        CFG.equip = not CFG.equip
        tog(bEquip, CFG.equip, "Экипировать молоток")
    end)

    local bRet = btn(pgs[3], "Возврат после ремонта: OFF", false)
    click(bRet, function()
        CFG.returnBack = not CFG.returnBack
        tog(bRet, CFG.returnBack, "Возврат после ремонта")
    end)

    local bQuiet = btn(pgs[3], "Тихий режим: OFF", false)
    click(bQuiet, function()
        CFG.quiet = not CFG.quiet
        tog(bQuiet, CFG.quiet, "Тихий режим")
        syncESP()
    end)

    local modeHead = Instance.new("TextLabel", pgs[3])
    modeHead.Size = UDim2.new(1, 0, 0, 18)
    modeHead.BackgroundTransparency = 1
    modeHead.Text = "РЕЖИМ ПЕРЕМЕЩЕНИЯ"
    modeHead.TextColor3 = Color3.fromRGB(200, 200, 200)
    modeHead.Font = Enum.Font.GothamBlack
    modeHead.TextSize = 10
    modeHead.TextXAlignment = Enum.TextXAlignment.Left

    local modeRow = Instance.new("Frame", pgs[3])
    modeRow.Size = UDim2.new(1, 0, 0, 30)
    modeRow.BackgroundTransparency = 1
    local ml = Instance.new("UIListLayout", modeRow)
    ml.FillDirection = Enum.FillDirection.Horizontal
    ml.Padding = UDim.new(0, 4)

    local modeBtns = {}
    local function paintModes()
        for id, b in pairs(modeBtns) do
            b.BackgroundColor3 = CFG.mode == id and WHITE or PANEL
            b.TextColor3 = CFG.mode == id and INK or Color3.fromRGB(240, 240, 240)
        end
    end

    for _, m in ipairs({ { "walk", "ПЕШКОМ" }, { "glide", "СКОЛЬЖЕНИЕ" }, { "instant", "РЫВОК" } }) do
        local b = Instance.new("TextButton", modeRow)
        b.Size = UDim2.new(1 / 3, -3, 1, 0)
        b.Text = m[2]
        b.Font = Enum.Font.GothamBold
        b.TextSize = 9
        b.BackgroundColor3 = PANEL
        b.TextColor3 = Color3.fromRGB(240, 240, 240)
        b.AutoButtonColor = false
        Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)
        local st = Instance.new("UIStroke", b)
        st.Color = EDGE
        st.Thickness = 1
        modeBtns[m[1]] = b
        click(b, function()
            CFG.mode = m[1]
            paintModes()
        end)
    end
    paintModes()

    local function numRow(text, get, set, minV, maxV, step)
        local row = Instance.new("Frame", pgs[3])
        row.Size = UDim2.new(1, 0, 0, 32)
        row.BackgroundColor3 = PANEL
        Instance.new("UICorner", row).CornerRadius = UDim.new(0, 7)
        local st = Instance.new("UIStroke", row)
        st.Color = EDGE
        st.Thickness = 1

        local lab = Instance.new("TextLabel", row)
        lab.Size = UDim2.new(1, -104, 1, 0)
        lab.Position = UDim2.new(0, 10, 0, 0)
        lab.BackgroundTransparency = 1
        lab.TextColor3 = Color3.fromRGB(235, 235, 235)
        lab.Font = Enum.Font.GothamSemibold
        lab.TextSize = 10
        lab.TextXAlignment = Enum.TextXAlignment.Left
        lab.TextTruncate = Enum.TextTruncate.AtEnd

        local minus = Instance.new("TextButton", row)
        minus.Size = UDim2.new(0, 30, 1, -8)
        minus.Position = UDim2.new(1, -98, 0, 4)
        minus.Text = "-"
        minus.Font = Enum.Font.GothamBlack
        minus.TextSize = 12
        minus.BackgroundColor3 = Color3.fromRGB(36, 36, 36)
        minus.TextColor3 = Color3.new(1, 1, 1)
        minus.AutoButtonColor = false
        Instance.new("UICorner", minus).CornerRadius = UDim.new(0, 7)

        local val = Instance.new("TextBox", row)
        val.Size = UDim2.new(0, 40, 1, -8)
        val.Position = UDim2.new(1, -66, 0, 4)
        val.BackgroundTransparency = 1
        val.TextColor3 = WHITE
        val.Font = Enum.Font.GothamBold
        val.TextSize = 11
        val.Text = tostring(get())

        local plus = Instance.new("TextButton", row)
        plus.Size = UDim2.new(0, 30, 1, -8)
        plus.Position = UDim2.new(1, -32, 0, 4)
        plus.Text = "+"
        plus.Font = Enum.Font.GothamBlack
        plus.TextSize = 12
        plus.BackgroundColor3 = WHITE
        plus.TextColor3 = INK
        plus.AutoButtonColor = false
        Instance.new("UICorner", plus).CornerRadius = UDim.new(0, 7)

        local function paint()
            local v = get()
            local shown = v == math.floor(v) and tostring(math.floor(v)) or string.format("%.2f", v)
            lab.Text = text .. ": " .. shown
            val.Text = shown
        end

        click(minus, function()
            set(math.clamp(get() - step, minV, maxV))
            paint()
        end)
        click(plus, function()
            set(math.clamp(get() + step, minV, maxV))
            paint()
        end)
        bind(val.FocusLost, function()
            set(math.clamp(tonumber(val.Text) or get(), minV, maxV))
            paint()
        end)
        paint()
    end

    numRow("Дистанция", function() return CFG.range end, function(v) CFG.range = v end, 4, 20, 1)
    numRow("Шаг за кадр", function() return CFG.step end, function(v) CFG.step = v end, 2, 14, 1)
    numRow("Пауза", function() return CFG.gap end, function(v) CFG.gap = v end, 0.15, 1.5, 0.05)

    local bScan = btn(pgs[3], "СКАНЕР АНТИ-ЧИТА", true)
    local acOut = Instance.new("TextLabel", pgs[3])
    acOut.Size = UDim2.new(1, 0, 0, 0)
    acOut.AutomaticSize = Enum.AutomaticSize.Y
    acOut.BackgroundTransparency = 1
    acOut.Font = Enum.Font.Code
    acOut.TextSize = 9
    acOut.TextColor3 = GREY
    acOut.TextWrapped = true
    acOut.TextXAlignment = Enum.TextXAlignment.Left
    acOut.Text = ""

    click(bScan, function()
        local hits = scanAC()
        if #hits == 0 then
            acOut.Text = "По именам ничего. Проверки скорее в серверных скриптах."
            return
        end
        local shown = {}
        for i = 1, math.min(#hits, 6) do
            shown[#shown + 1] = hits[i]
        end
        acOut.Text = "Найдено " .. #hits .. ":\n" .. table.concat(shown, "\n")
    end)

    for _, t in ipairs({
        { "Молоток", "Hammer", 2 }, { "Вентиль", "Valve", 3 }, { "Генератор", "GenFixPart", 4 },
        { "Электросеть", "FixGridPart", 4 }, { "Дверь", "FixDoorPart", 3 }, { "Выход", "EndTrigger", 2 },
    }) do
        local b = btn(pgs[4], t[1], false)
        click(b, function() tpToName(t[2], t[3]) end)
    end

    local infoLabels = {}

    local function cfgValue(name)
        if not GameConfig then return "-" end
        local v = GameConfig:FindFirstChild(name)
        if not v then return "-" end
        return tostring(v.Value)
    end

    local function boolMark(name)
        if not GameConfig then return "-" end
        local v = GameConfig:FindFirstChild(name)
        if not v then return "-" end
        return v.Value and "ДА" or "нет"
    end

    local ROWS = {
        { "Нажатий", function() return tostring(presses) end },
        { "Найдено", function()
              return "г" .. #allNamed("GenFixPart") .. " т" .. #pipeList()
                  .. " э" .. #allNamed("FixGridPart") .. " м" .. #allNamed("Hammer")
          end },
        { "Время", function() return cfgValue("GameTime") end },
        { "Вода", function() return cfgValue("WaterLevel") end },
        { "Блэкаут", function() return boolMark("BlackoutActive") end },
        { "Кроволуние", function() return boolMark("IsBloodmoon") end },
        { "Концовка", function() return boolMark("GameEnding") end },
        { "Генератор", function()
              local g = firstNamed("Generator", true)
              if not g then return "нет" end
              local on = g:FindFirstChild("IsOn")
              if not on then return "нет IsOn" end
              return on.Value and "ВКЛ" or "СЛОМАН"
          end },
        { "Трубы", function()
              local l = pipeList(true)
              if #l == 0 then return "нет на карте" end
              local br = 0
              for _, p in ipairs(l) do
                  if pipeBroken(p) then br += 1 end
              end
              return br .. "/" .. #l
          end },
        { "Дверь", function()
              if not firstNamed("NoMovingBack", true) then return "нет" end
              return doorBroken() and "СЛОМАНА" or "цела"
          end },
        { "Молоток", function() return hasHammer() and "в руках" or (hammerPart() and "на карте" or "нет") end },
        { "Очередь", function() return tostring(#queue) end },
    }

    for i, row in ipairs(ROWS) do
        local line = Instance.new("TextLabel", pgs[5])
        line.Size = UDim2.new(1, 0, 0, 18)
        line.BackgroundTransparency = 1
        line.Font = Enum.Font.Code
        line.TextSize = 11
        line.TextColor3 = WHITE
        line.TextXAlignment = Enum.TextXAlignment.Left
        line.Text = row[1] .. ": -"
        infoLabels[i] = { line = line, get = row[2] }
    end

    local bDiag = btn(pgs[5], "ДИАГНОСТИКА КАРТЫ", true)
    local diagOut = Instance.new("TextLabel", pgs[5])
    diagOut.Size = UDim2.new(1, 0, 0, 0)
    diagOut.AutomaticSize = Enum.AutomaticSize.Y
    diagOut.BackgroundTransparency = 1
    diagOut.Font = Enum.Font.Code
    diagOut.TextSize = 9
    diagOut.TextColor3 = GREY
    diagOut.TextWrapped = true
    diagOut.TextXAlignment = Enum.TextXAlignment.Left
    diagOut.Text = ""
    click(bDiag, function() diagOut.Text = diag() end)

    task.spawn(function()
        while SG and SG.Parent do
            task.wait(0.35)
            for _, entry in ipairs(infoLabels) do
                local okv, v = pcall(entry.get)
                entry.line.Text = entry.line.Text:gsub(":.*$", "") .. ": " .. (okv and tostring(v) or "-")
            end
        end
    end)

    click(CB, function()
        for inst in pairs(espActive) do clearHL(inst) end
        STATE.autoRepair = false
        for _, cn in ipairs(conns) do
            if cn.Connected then pcall(function() cn:Disconnect() end) end
        end
        if SG then SG:Destroy() end
    end)

    bind(UIS.InputBegan, function(i, gp)
        if gp then return end
        if i.KeyCode == Enum.KeyCode.F2 then
            STATE.autoRepair = not STATE.autoRepair
            tog(bAuto, STATE.autoRepair, "АВТО-РЕМОНТ")
            print("[AF] F2 авто-ремонт: " .. tostring(STATE.autoRepair))
        elseif i.KeyCode == Enum.KeyCode.F3 then
            repairAll()
            print("[AF] F3 ремонт всего")
        end
    end)

    task.defer(reclamp)
    print("[AF] интерфейс собран")
end)

if not okBuild then
    print("[AF] ОШИБКА СБОРКИ: " .. tostring(errBuild))
    warn("[AF] ОШИБКА СБОРКИ: " .. tostring(errBuild))
end

task.spawn(function()
    while SG and SG.Parent do
        task.wait(CFG.quiet and 1.2 or 0.7)
        if STATE.autoRepair and #queue < 3 then
            repairGenerator()
            repairPipes()
            if GameConfig then
                local b = GameConfig:FindFirstChild("BlackoutActive")
                if not b or b.Value then repairGrid() end
            else
                repairGrid()
            end
            repairDoor()
            if not hasHammer() and cooled("hammer", 3) then pickHammer() end
        end
    end
end)

task.spawn(function()
    while SG and SG.Parent do
        task.wait(1.5)
        if STATE.barriers then applyBarriers() end
    end
end)

bind(LP.CharacterAdded, function()
    task.wait(1)
    applyBarriers()
end)

task.spawn(function()
    local fired = false
    while SG and SG.Parent and not fired do
        task.wait(0.5)
        local body = hrp()
        local e = exitPart()
        if body and e and (body.Position - e.Position).Magnitude < 12 then
            fired = true
            stat("af_exit", 1)
        end
    end
end)

applyBarriers()
print("[AF] готово")
