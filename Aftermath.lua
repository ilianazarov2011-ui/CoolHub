--[[ CoolHub | AFTERMATH
     Карта:
       Generator.GenFixPart + IsOn          -> RepairGenerator
       Pipes.PipeN.Hole + IsBroken          -> RepairPipe
       Powergrid.Powergrid_Base.FixGridPart -> RepairPowergrid
       NoMovingBack.FixDoorPart + IsBroken  -> RepairPipe (дверь)
       Hammer.ClickDetector                 -> подбор
     Обход: скольжение с лимитом студов за кадр, ожидание приземления,
     экипировка молотка, очередь с джиттером, повтор подхода при откате. ]]

local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local WS = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local ReplicatedFirst = game:GetService("ReplicatedFirst")

local LP = Players.LocalPlayer

local WHITE = Color3.fromRGB(255, 255, 255)
local BLACK = Color3.fromRGB(0, 0, 0)
local GREY = Color3.fromRGB(150, 150, 150)

local CFG = {
    approach = true,
    mode = "glide",
    range = 8,
    step = 4,
    settle = 0.22,
    gap = 0.35,
    jitter = 0.25,
    equip = true,
    returnBack = false,
    quiet = false,
}

local STATE = {
    autoRepair = false,
    esp = { gen = false, pipes = false, grid = false, valve = false, door = false, hammer = false, exit = false },
}

local Events = RS:FindFirstChild("Events")
if not Events then Events = RS:WaitForChild("Events", 5) end
local GameConfig = RS:FindFirstChild("GameConfig")

local function remote(name)
    if not Events then return nil end
    return Events:FindFirstChild(name)
end

local REP_GEN = remote("RepairGenerator")
local REP_PIPE = remote("RepairPipe")
local REP_GRID = remote("RepairPowergrid")

local function stat(key, amount)
    local f = _G.CoolHub_AddStat
    if type(f) == "function" then pcall(f, key, amount or 1) end
end

local function camera()
    return WS.CurrentCamera
end

local function ws(name)
    return WS:FindFirstChild(name)
end

local function char()
    return LP.Character
end

local function hrp()
    local ch = char()
    return ch and ch:FindFirstChild("HumanoidRootPart")
end

local function hum()
    local ch = char()
    return ch and ch:FindFirstChildOfClass("Humanoid")
end

-- ======================= ESP =======================

local ESP_GROUPS = {
    { id = "gen", name = "Генератор", color = Color3.fromRGB(255, 95, 95),
      find = function()
          local g = ws("Generator")
          local p = g and g:FindFirstChild("GenFixPart")
          return p and { p } or {}
      end },
    { id = "pipes", name = "Трубы", color = Color3.fromRGB(255, 170, 60),
      find = function()
          local f = ws("Pipes")
          if not f then return {} end
          local t = {}
          for _, p in ipairs(f:GetChildren()) do t[#t + 1] = p end
          return t
      end },
    { id = "grid", name = "Электросеть", color = Color3.fromRGB(255, 235, 80),
      find = function()
          local p = ws("Powergrid")
          local b = p and p:FindFirstChild("Powergrid_Base")
          local f = b and b:FindFirstChild("FixGridPart")
          return f and { f } or {}
      end },
    { id = "valve", name = "Вентиль", color = Color3.fromRGB(90, 200, 255),
      find = function()
          local v = ws("Valve")
          local m = v and v:FindFirstChild("Valve")
          return m and { m } or {}
      end },
    { id = "door", name = "Дверь", color = Color3.fromRGB(120, 255, 140),
      find = function()
          local d = ws("NoMovingBack")
          local p = d and d:FindFirstChild("FixDoorPart")
          return p and { p } or {}
      end },
    { id = "hammer", name = "Молоток", color = WHITE,
      find = function()
          local h = ws("Hammer")
          return h and { h } or {}
      end },
    { id = "exit", name = "Выход", color = Color3.fromRGB(200, 140, 255),
      find = function()
          local e = ws("EndTrigger")
          return e and { e } or {}
      end },
}

local espActive = {}
local espGroup = {}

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
        if not wanted[inst] or not inst.Parent then
            clearHL(inst)
        end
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
RunService.Heartbeat:Connect(function(dt)
    espClock += dt
    if espClock >= 0.4 then
        espClock = 0
        syncESP()
    end
end)

-- ======================= перемещение =======================

local function groundAt(pos)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = { char() }
    local r = WS:Raycast(pos + Vector3.new(0, 8, 0), Vector3.new(0, -30, 0), params)
    if r then
        return r.Position
    end
    return pos
end

local function faceSpot(dest, target)
    return CFrame.lookAt(dest, Vector3.new(target.Position.X, dest.Y, target.Position.Z))
end

local function settleDown(limit)
    local body = hrp()
    local t = os.clock()
    local max = limit or 0.9
    while os.clock() - t < max do
        if not body or not body.Parent then break end
        if body.AssemblyLinearVelocity.Magnitude < 2.5 then break end
        RunService.Heartbeat:Wait()
    end
    if body and body.Parent then
        body.AssemblyLinearVelocity = Vector3.zero
    end
end

local function travelTo(target)
    local body = hrp()
    local humanoid = hum()
    if not (body and humanoid and target) then return false end
    if humanoid.Sit then humanoid.Sit = false end

    local flat = body.Position - target.Position
    flat = Vector3.new(flat.X, 0, flat.Z)
    if flat.Magnitude < 0.1 then flat = Vector3.new(0, 0, 1) end
    local dir = flat.Unit
    local dest = groundAt(target.Position + dir * CFG.range) + Vector3.new(0, 3, 0)

    if CFG.mode == "instant" then
        body.CFrame = faceSpot(dest, target)
        body.AssemblyLinearVelocity = Vector3.zero
        return true
    end

    if CFG.mode == "walk" then
        humanoid:MoveTo(dest)
        local t = os.clock()
        while os.clock() - t < 3 do
            RunService.Heartbeat:Wait()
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
            body.CFrame = faceSpot(dest, target)
            break
        end
        local nextPos = body.Position + delta.Unit * CFG.step
        body.CFrame = CFrame.new(nextPos, nextPos + delta.Unit)
        body.AssemblyLinearVelocity = Vector3.zero
        RunService.Heartbeat:Wait()
    end
    body.AssemblyLinearVelocity = Vector3.zero
    return true
end

local function equipHammer()
    if not CFG.equip then return true end
    local ch = char()
    local humanoid = hum()
    if not humanoid then return false end
    if ch:FindFirstChild("Hammer") then return true end
    local bp = LP:FindFirstChild("Backpack")
    local tool = bp and bp:FindFirstChild("Hammer")
    if tool then
        pcall(function() humanoid:EquipTool(tool) end)
    end
    return true
end

-- ======================= очередь =======================

local queue = {}
local queueBusy = false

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
            pcall(fn)
            task.wait(CFG.gap + math.random() * CFG.jitter)
            queueBusy = false
        end
    end
end)

-- ======================= ремонт =======================

local lastFire = {}

local function cooled(key, sec)
    local t = os.clock()
    if lastFire[key] and t - lastFire[key] < sec then return false end
    lastFire[key] = t
    return true
end

local function fire(rem, obj)
    if not rem then return false end
    local ok = pcall(function() rem:FireServer(obj) end)
    if not ok then
        pcall(function() rem:FireServer() end)
    end
    return true
end

local function job(rem, part, tag)
    return function()
        if not (part and part.Parent) then return end
        local body = hrp()
        if not body then return end

        local prev = body.CFrame
        local moved = false

        local function needMove()
            local b = hrp()
            return b and (b.Position - part.Position).Magnitude > CFG.range * 1.1
        end

        if CFG.approach and not CFG.quiet and needMove() then
            moved = travelTo(part)
            settleDown()
        end

        equipHammer()
        task.wait(CFG.settle + math.random() * 0.12)

        if needMove() then
            travelTo(part)
            settleDown()
        end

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
    local g = ws("Generator")
    if not g then return false end
    local on = g:FindFirstChild("IsOn")
    return on ~= nil and on.Value == false
end

local function repairGenerator()
    local g = ws("Generator")
    local part = g and g:FindFirstChild("GenFixPart")
    if not part or not generatorBroken() then return false end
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
    local f = ws("Pipes")
    if not f then return 0 end
    local n = 0
    for _, pipe in ipairs(f:GetChildren()) do
        if pipeBroken(pipe) and cooled("pipe_" .. pipe.Name, 1.6) then
            local hole = pipe:FindFirstChild("Hole")
            local target = hole and hole:FindFirstChildWhichIsA("BasePart")
            target = target or pipe:FindFirstChildWhichIsA("BasePart")
            if target and enqueue(job(REP_PIPE, target, "af_pipe")) then
                n += 1
            end
        end
    end
    return n
end

local function repairGrid()
    local p = ws("Powergrid")
    local b = p and p:FindFirstChild("Powergrid_Base")
    local part = b and b:FindFirstChild("FixGridPart")
    if not part then return false end
    if not cooled("grid", 1.8) then return false end
    return enqueue(job(REP_GRID, part, "af_grid"))
end

local function doorBroken()
    local d = ws("NoMovingBack")
    local b = d and d:FindFirstChild("IsBroken")
    return b ~= nil and b.Value == true
end

local function repairDoor()
    local d = ws("NoMovingBack")
    local part = d and d:FindFirstChild("FixDoorPart")
    if not part or not doorBroken() then return false end
    if not cooled("door", 1.8) then return false end
    local cd = part:FindFirstChildOfClass("ClickDetector")
    if cd then pcall(function() fireclickdetector(cd) end) end
    return enqueue(job(REP_PIPE, part, "af_door"))
end

local function hasHammer()
    local ch = char()
    if ch and ch:FindFirstChild("Hammer") then return true end
    local bp = LP:FindFirstChild("Backpack")
    if bp and bp:FindFirstChild("Hammer") then return true end
    return false
end

local function pickHammer()
    if hasHammer() then return false end
    local h = ws("Hammer")
    local cd = h and h:FindFirstChildOfClass("ClickDetector")
    if not cd then return false end
    enqueue(function()
        local b = hrp()
        if not b then return end
        if (b.Position - h.Position).Magnitude > 7 then
            travelTo(h)
            settleDown()
        end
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

-- ======================= ТП =======================

local function tpTo(inst, up)
    local body = hrp()
    if not (body and inst) then return end
    local base = inst:IsA("BasePart") and inst or inst:FindFirstChildWhichIsA("BasePart")
    if not base then return end
    local spot = groundAt(base.Position) + Vector3.new(0, up or 3, 0)
    body.CFrame = CFrame.new(spot)
    body.AssemblyLinearVelocity = Vector3.zero
end

local function tpToName(name, up)
    local inst = ws(name)
    if inst then tpTo(inst, up) end
end

-- ======================= сканер =======================

local AC_WORDS = {
    "anticheat", "anti_cheat", "anti-cheat", "antiexploit", "exploit",
    "guard", "protect", "secure", "validate", "check", "hack", "detect", "kick",
}

local function scanAC()
    local hits = {}
    local roots = { LP:FindFirstChild("PlayerScripts"), LP:FindFirstChild("PlayerGui"), RS, WS, ReplicatedFirst }
    for _, root in ipairs(roots) do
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

-- ======================= интерфейс =======================

local function mk(class, props, parent)
    local o = Instance.new(class)
    for k, v in pairs(props) do
        o[k] = v
    end
    if parent then o.Parent = parent end
    return o
end

local SG = Instance.new("ScreenGui")
SG.Name = "CoolHubAftermath"
SG.ResetOnSpawn = false
SG.IgnoreGuiInset = true
SG.DisplayOrder = 9998
SG.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
pcall(function() SG.Parent = CoreGui end)
if not SG.Parent then
    SG.Parent = LP:WaitForChild("PlayerGui")
end

local W, H = 300, 336
local vp = camera().ViewportSize

local main = mk("Frame", {
    Name = "Main",
    Size = UDim2.fromOffset(W, H),
    Position = UDim2.fromOffset(math.max(6, (vp.X - W) / 2), math.max(6, (vp.Y - H) / 2)),
    BackgroundColor3 = BLACK,
    BorderSizePixel = 0,
}, SG)
mk("UIStroke", { Thickness = 1, Color = WHITE, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, main)

local head = mk("Frame", {
    Name = "Head",
    Size = UDim2.new(1, 0, 0, 26),
    BackgroundColor3 = BLACK,
    BorderSizePixel = 0,
}, main)
mk("Frame", { Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 1, -1), BackgroundColor3 = WHITE, BorderSizePixel = 0 }, head)

mk("TextLabel", {
    Size = UDim2.new(1, -66, 1, 0),
    Position = UDim2.fromOffset(8, 0),
    BackgroundTransparency = 1,
    Font = Enum.Font.Code,
    TextSize = 13,
    TextColor3 = WHITE,
    TextXAlignment = Enum.TextXAlignment.Left,
    Text = "AFTERMATH",
}, head)

local body = mk("Frame", {
    Name = "Body",
    Size = UDim2.new(1, 0, 1, -26),
    Position = UDim2.fromOffset(0, 26),
    BackgroundTransparency = 1,
}, main)

local side = mk("Frame", {
    Size = UDim2.new(0, 74, 1, 0),
    BackgroundColor3 = BLACK,
    BorderSizePixel = 0,
}, body)
mk("Frame", { Size = UDim2.new(0, 1, 1, 0), Position = UDim2.new(1, -1, 0, 0), BackgroundColor3 = WHITE, BorderSizePixel = 0 }, side)

local content = mk("Frame", {
    Size = UDim2.new(1, -74, 1, 0),
    Position = UDim2.fromOffset(74, 0),
    BackgroundColor3 = BLACK,
    BorderSizePixel = 0,
    ClipsDescendants = true,
}, body)

local function clamp()
    local v = camera().ViewportSize
    local w = main.AbsoluteSize.X
    local h = main.AbsoluteSize.Y
    local x = math.clamp(main.Position.X.Offset, 0, math.max(0, v.X - w))
    local y = math.clamp(main.Position.Y.Offset, 0, math.max(0, v.Y - h))
    main.Position = UDim2.fromOffset(x, y)
end

local dragging, dragStart, startPos

head.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = main.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
                clamp()
            end
        end)
    end
end)

UIS.InputChanged:Connect(function(input)
    if not dragging then return end
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        local d = input.Position - dragStart
        main.Position = UDim2.fromOffset(startPos.X.Offset + d.X, startPos.Y.Offset + d.Y)
    end
end)

local collapsed = false

local collapseBtn = mk("TextButton", {
    Size = UDim2.fromOffset(26, 26),
    Position = UDim2.new(1, -52, 0, 0),
    BackgroundColor3 = BLACK,
    BorderSizePixel = 0,
    Font = Enum.Font.Code,
    TextSize = 14,
    TextColor3 = WHITE,
    Text = "-",
    AutoButtonColor = false,
}, head)
mk("UIStroke", { Thickness = 1, Color = WHITE }, collapseBtn)

collapseBtn.MouseButton1Click:Connect(function()
    collapsed = not collapsed
    body.Visible = not collapsed
    main.Size = collapsed and UDim2.fromOffset(W, 26) or UDim2.fromOffset(W, H)
    clamp()
end)

local closeBtn = mk("TextButton", {
    Size = UDim2.fromOffset(26, 26),
    Position = UDim2.new(1, -26, 0, 0),
    BackgroundColor3 = WHITE,
    BorderSizePixel = 0,
    Font = Enum.Font.Code,
    TextSize = 14,
    TextColor3 = BLACK,
    Text = "X",
    AutoButtonColor = false,
}, head)

local pages = {}
local tabBtns = {}

local function makePage()
    local p = mk("ScrollingFrame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = BLACK,
        BorderSizePixel = 0,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = WHITE,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Visible = false,
    }, content)
    mk("UIPadding", {
        PaddingLeft = UDim2.fromOffset(7),
        PaddingRight = UDim2.fromOffset(5),
        PaddingTop = UDim2.fromOffset(7),
        PaddingBottom = UDim2.fromOffset(7),
    }, p)
    mk("UIListLayout", { Padding = UDim2.fromOffset(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, p)
    return p
end

local function showTab(id)
    for tid, p in pairs(pages) do
        p.Visible = (tid == id)
    end
    for tid, b in pairs(tabBtns) do
        if tid == id then
            b.BackgroundColor3 = WHITE
            b.TextColor3 = BLACK
        else
            b.BackgroundColor3 = BLACK
            b.TextColor3 = WHITE
        end
    end
end

local TABS = {
    { id = "esp", name = "ESP" },
    { id = "fix", name = "РЕМОНТ" },
    { id = "byp", name = "БАЙПАС" },
    { id = "tp", name = "ТП" },
    { id = "info", name = "ИНФО" },
}

-- вкладки строим первыми и каждую отдельно
for i, t in ipairs(TABS) do
    pcall(function()
        local b = mk("TextButton", {
            Size = UDim2.new(1, -8, 0, 26),
            Position = UDim2.fromOffset(4, 6 + (i - 1) * 29),
            BackgroundColor3 = BLACK,
            BorderSizePixel = 0,
            Font = Enum.Font.GothamBold,
            TextSize = 10,
            TextColor3 = WHITE,
            Text = t.name,
            AutoButtonColor = false,
        }, side)
        mk("UIStroke", { Thickness = 1, Color = WHITE }, b)
        tabBtns[t.id] = b
        b.MouseButton1Click:Connect(function() showTab(t.id) end)
    end)
end

for _, t in ipairs(TABS) do
    pcall(function() pages[t.id] = makePage() end)
end

-- строки
local function switchRow(parent, text, get, set, order)
    local btn = mk("TextButton", {
        Size = UDim2.new(1, -2, 0, 25),
        BackgroundColor3 = BLACK,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
        LayoutOrder = order,
    }, parent)
    mk("UIStroke", { Thickness = 1, Color = WHITE }, btn)
    local lab = mk("TextLabel", {
        Size = UDim2.new(1, -34, 1, 0),
        Position = UDim2.fromOffset(7, 0),
        BackgroundTransparency = 1,
        Font = Enum.Font.Gotham,
        TextSize = 11,
        TextColor3 = WHITE,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = text,
    }, btn)
    local box = mk("Frame", {
        Size = UDim2.fromOffset(13, 13),
        Position = UDim2.new(1, -22, 0.5, -6),
        BackgroundColor3 = BLACK,
        BorderSizePixel = 0,
    }, btn)
    mk("UIStroke", { Thickness = 1, Color = WHITE }, box)

    local function paint()
        local on = get()
        btn.BackgroundColor3 = on and WHITE or BLACK
        lab.TextColor3 = on and BLACK or WHITE
        box.BackgroundColor3 = on and BLACK or BLACK
        box.BackgroundTransparency = on and 0 or 1
    end

    btn.MouseButton1Click:Connect(function()
        set(not get())
        paint()
    end)
    paint()
    return paint
end

local function actionBtn(parent, text, cb, order)
    local b = mk("TextButton", {
        Size = UDim2.new(1, -2, 0, 27),
        BackgroundColor3 = WHITE,
        BorderSizePixel = 0,
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        TextColor3 = BLACK,
        Text = text,
        AutoButtonColor = false,
        LayoutOrder = order,
    }, parent)
    b.MouseButton1Click:Connect(function() pcall(cb) end)
    return b
end

local function numRow(parent, text, get, set, min, max, step, order)
    local row = mk("Frame", {
        Size = UDim2.new(1, -2, 0, 25),
        BackgroundColor3 = BLACK,
        BorderSizePixel = 0,
        LayoutOrder = order,
    }, parent)
    mk("UIStroke", { Thickness = 1, Color = WHITE }, row)

    local lab = mk("TextLabel", {
        Size = UDim2.new(1, -70, 1, 0),
        Position = UDim2.fromOffset(7, 0),
        BackgroundTransparency = 1,
        Font = Enum.Font.Gotham,
        TextSize = 11,
        TextColor3 = WHITE,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = text,
    }, row)

    local minus = mk("TextButton", {
        Size = UDim2.fromOffset(20, 19),
        Position = UDim2.new(1, -48, 0.5, -9),
        BackgroundColor3 = WHITE,
        BorderSizePixel = 0,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextColor3 = BLACK,
        Text = "-",
        AutoButtonColor = false,
    }, row)

    local plus = mk("TextButton", {
        Size = UDim2.fromOffset(20, 19),
        Position = UDim2.new(1, -24, 0.5, -9),
        BackgroundColor3 = WHITE,
        BorderSizePixel = 0,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextColor3 = BLACK,
        Text = "+",
        AutoButtonColor = false,
    }, row)

    local function paint()
        local v = get()
        local shown = v == math.floor(v) and tostring(math.floor(v)) or string.format("%.2f", v)
        lab.Text = text .. ": " .. shown
    end

    minus.MouseButton1Click:Connect(function()
        set(math.clamp(get() - step, min, max))
        paint()
    end)
    plus.MouseButton1Click:Connect(function()
        set(math.clamp(get() + step, min, max))
        paint()
    end)

    paint()
    return paint
end

-- ESP
pcall(function()
    for i, g in ipairs(ESP_GROUPS) do
        switchRow(
            pages.esp,
            g.name,
            function() return STATE.esp[g.id] end,
            function(v)
                STATE.esp[g.id] = v
                syncESP()
                stat("af_esp", 1)
            end,
            i
        )
    end
end)

-- РЕМОНТ
pcall(function()
    switchRow(
        pages.fix,
        "АВТО-РЕМОНТ",
        function() return STATE.autoRepair end,
        function(v)
            STATE.autoRepair = v
            if v then stat("af_auto", 1) end
        end,
        1
    )
    actionBtn(pages.fix, "ПОЧИНИТЬ ВСЁ", repairAll, 2)
    actionBtn(pages.fix, "Генератор", repairGenerator, 3)
    actionBtn(pages.fix, "Все трубы", repairPipes, 4)
    actionBtn(pages.fix, "Электросеть", repairGrid, 5)
    actionBtn(pages.fix, "Дверь", repairDoor, 6)
    actionBtn(pages.fix, "Взять молоток", pickHammer, 7)
end)

-- БАЙПАС
pcall(function()
    switchRow(pages.byp, "Экипировать молоток", function() return CFG.equip end, function(v) CFG.equip = v end, 1)
    switchRow(pages.byp, "Возврат после ремонта", function() return CFG.returnBack end, function(v) CFG.returnBack = v end, 2)
    switchRow(pages.byp, "Тихий режим", function() return CFG.quiet end, function(v)
        CFG.quiet = v
        syncESP()
    end, 3)

    mk("TextLabel", {
        Size = UDim2.new(1, -2, 0, 15),
        BackgroundTransparency = 1,
        Font = Enum.Font.Code,
        TextSize = 10,
        TextColor3 = GREY,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = "РЕЖИМ ПЕРЕМЕЩЕНИЯ",
        LayoutOrder = 4,
    }, pages.byp)

    local modeRow = mk("Frame", {
        Size = UDim2.new(1, -2, 0, 26),
        BackgroundTransparency = 1,
        LayoutOrder = 5,
    }, pages.byp)
    mk("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim2.fromOffset(3, 0) }, modeRow)

    local modeBtns = {}
    local MODES = { { "walk", "ПЕШКОМ" }, { "glide", "СКОЛЬЖЕНИЕ" }, { "instant", "РЫВОК" } }

    local function paintModes()
        for id, b in pairs(modeBtns) do
            b.BackgroundColor3 = CFG.mode == id and WHITE or BLACK
            b.TextColor3 = CFG.mode == id and BLACK or WHITE
        end
    end

    for _, m in ipairs(MODES) do
        local b = mk("TextButton", {
            Size = UDim2.new(1 / 3, -2, 1, 0),
            BackgroundColor3 = BLACK,
            BorderSizePixel = 0,
            Font = Enum.Font.GothamBold,
            TextSize = 8,
            TextColor3 = WHITE,
            Text = m[2],
            AutoButtonColor = false,
        }, modeRow)
        mk("UIStroke", { Thickness = 1, Color = WHITE }, b)
        modeBtns[m[1]] = b
        b.MouseButton1Click:Connect(function()
            CFG.mode = m[1]
            paintModes()
        end)
    end
    paintModes()

    numRow(pages.byp, "Дистанция", function() return CFG.range end, function(v) CFG.range = v end, 4, 20, 1, 6)
    numRow(pages.byp, "Шаг за кадр", function() return CFG.step end, function(v) CFG.step = v end, 2, 14, 1, 7)
    numRow(pages.byp, "Пауза", function() return CFG.gap end, function(v) CFG.gap = v end, 0.15, 1.5, 0.05, 8)

    actionBtn(pages.byp, "СКАНЕР АНТИ-ЧИТА", function()
        local hits = scanAC()
        local out = pages.byp:FindFirstChild("ACOut")
        if not out then return end
        if #hits == 0 then
            out.Text = "По именам ничего. Проверки скорее в серверных скриптах."
            return
        end
        local shown = {}
        for i = 1, math.min(#hits, 6) do
            shown[#shown + 1] = hits[i]
        end
        out.Text = "Найдено " .. #hits .. ":\n" .. table.concat(shown, "\n")
    end, 9)

    mk("TextLabel", {
        Name = "ACOut",
        Size = UDim2.new(1, -2, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        Font = Enum.Font.Code,
        TextSize = 9,
        TextColor3 = GREY,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = "",
        LayoutOrder = 10,
    }, pages.byp)
end)

-- ТП
pcall(function()
    actionBtn(pages.tp, "Молоток", function() tpToName("Hammer", 2) end, 1)
    actionBtn(pages.tp, "Вентиль", function() tpToName("Valve", 3) end, 2)
    actionBtn(pages.tp, "Генератор", function() tpToName("Generator", 4) end, 3)
    actionBtn(pages.tp, "Электросеть", function() tpToName("Powergrid", 4) end, 4)
    actionBtn(pages.tp, "Дверь", function() tpToName("NoMovingBack", 3) end, 5)
    actionBtn(pages.tp, "Выход", function() tpToName("EndTrigger", 2) end, 6)
end)

-- ИНФО
local infoLabels = {}

pcall(function()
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
        { "Время", function() return cfgValue("GameTime") end },
        { "Вода", function() return cfgValue("WaterLevel") end },
        { "Блэкаут", function() return boolMark("BlackoutActive") end },
        { "Кроволуние", function() return boolMark("IsBloodmoon") end },
        { "Рост", function() return boolMark("IsGrowth") end },
        { "Потоп", function() return boolMark("IsBetterFlooding") end },
        { "Концовка", function() return boolMark("GameEnding") end },
        { "Генератор", function()
              local g = ws("Generator")
              local on = g and g:FindFirstChild("IsOn")
              if not on then return "-" end
              return on.Value and "ВКЛ" or "СЛОМАН"
          end },
        { "Трубы", function()
              local f = ws("Pipes")
              if not f then return "-" end
              local broken, total = 0, 0
              for _, p in ipairs(f:GetChildren()) do
                  total += 1
                  if pipeBroken(p) then broken += 1 end
              end
              return broken .. "/" .. total
          end },
        { "Дверь", function()
              local d = ws("NoMovingBack")
              if not d then return "-" end
              return doorBroken() and "СЛОМАНА" or "цела"
          end },
        { "Вентиль", function()
              local v = ws("Valve")
              local m = v and v:FindFirstChild("Valve")
              local cd = m and m:FindFirstChild("Cd")
              if not cd then return "-" end
              return tostring(cd.Value)
          end },
        { "Молоток", function() return hasHammer() and "в руках" or "на карте" end },
        { "Очередь", function() return tostring(#queue) end },
    }

    for i, row in ipairs(ROWS) do
        local line = mk("TextLabel", {
            Size = UDim2.new(1, -2, 0, 17),
            BackgroundTransparency = 1,
            Font = Enum.Font.Code,
            TextSize = 11,
            TextColor3 = WHITE,
            TextXAlignment = Enum.TextXAlignment.Left,
            Text = row[1] .. ": -",
            LayoutOrder = i,
        }, pages.info)
        infoLabels[i] = { line = line, get = row[2] }
    end
end)

task.spawn(function()
    while SG.Parent do
        task.wait(0.35)
        for _, entry in ipairs(infoLabels) do
            local ok, val = pcall(entry.get)
            entry.line.Text = entry.line.Text:gsub(":.*$", "") .. ": " .. (ok and tostring(val) or "-")
        end
    end
end)

task.spawn(function()
    while SG.Parent do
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
    local fired = false
    while SG.Parent and not fired do
        task.wait(0.5)
        local body = hrp()
        local e = ws("EndTrigger")
        if body and e and (body.Position - e.Position).Magnitude < 12 then
            fired = true
            stat("af_exit", 1)
        end
    end
end)

closeBtn.MouseButton1Click:Connect(function()
    for inst in pairs(espActive) do
        clearHL(inst)
    end
    STATE.autoRepair = false
    SG:Destroy()
end)

clamp()
showTab("esp")
