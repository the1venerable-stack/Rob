-- Blox Fruits Hub v2.1 (Redz-style) — чистый main.lua без обёртки loadstring
local Players = game:GetService("Players")
local VirtualUser = game:GetService("VirtualUser")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")

local lp = Players.LocalPlayer

-- Таблица состояния переключателей и параметров
local S = {
    AutoFarm = false, AutoLevel = false, AutoQuest = false, AutoBounty = false,
    BossFarm = false, FruitSniper = false, Magnet = false,
    FastAttack = false, AutoRaid = false, SeaEvents = false,
    ESP = false, Fly = false, Noclip = false, AntiAFK = true,
    Range = 90, Delay = 0.15, FruitRange = 500, FlySpeed = 65, WalkSpeed = 16,
}

local Running = true
local espList = {}
local flyConn = nil
local noclipConn = nil

local function log(msg)
    warn("[Hub] " .. tostring(msg))
end

-- Безопасное получение Humanoid и HumanoidRootPart
local function getChar()
    local c = lp.Character
    if not c then return nil, nil end
    local hum = c:FindFirstChildOfClass("Humanoid")
    local hrp = c:FindFirstChild("HumanoidRootPart")
    if not hum or not hrp then return nil, nil end
    return hum, hrp
end

-- Автоматическая экипировка оружия ближнего боя или любого Tool
local function equipWeapon()
    local c = lp.Character
    if not c then return false end
    local hum = c:FindFirstChildOfClass("Humanoid")
    local bp = lp:FindFirstChild("Backpack")
    if not hum or not bp then return false end
    for _, t in ipairs(bp:GetChildren()) do
        if t:IsA("Tool") then
            local n = t.Name:lower()
            if n:find("sword") or n:find("cutlass") or n:find("saber")
            or n:find("blade") or n:find("trident") or n:find("anchor") then
                hum:EquipTool(t)
                return true
            end
        end
    end
    for _, t in ipairs(bp:GetChildren()) do
        if t:IsA("Tool") then
            hum:EquipTool(t)
            return true
        end
    end
    return false
end

-- Активация ProximityPrompt совместимая с мобильными инжекторами
local function firePrompt(prompt)
    pcall(function()
        prompt:InputHoldBegin()
        task.wait(0.08)
        prompt:InputHoldEnd()
    end)
end

-- Симуляция клика через VirtualUser
local function clickAttack()
    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton1(Vector2.new(0.5, 0.5))
    end)
end

-- Построение интерфейса в стиле Redz
local function buildGUI()
    local ok, cg = pcall(function() return game:GetService("CoreGui") end)
    local parent = (ok and cg) or lp:WaitForChild("PlayerGui")

    local gui = Instance.new("ScreenGui")
    gui.Name = "BloxHubV21"
    gui.ResetOnSpawn = false
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.Parent = parent

    local PURPLE = Color3.fromRGB(138, 92, 245)
    local BG = Color3.fromRGB(16, 15, 22)
    local BG2 = Color3.fromRGB(24, 22, 34)
    local FG = Color3.fromRGB(232, 230, 240)

    local main = Instance.new("Frame")
    main.Size = UDim2.new(0, 540, 0, 390)
    main.Position = UDim2.new(0.5, -270, 0.5, -195)
    main.BackgroundColor3 = BG
    main.BorderSizePixel = 0
    main.Parent = gui
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = main
    local stroke = Instance.new("UIStroke")
    stroke.Color = PURPLE
    stroke.Transparency = 0.6
    stroke.Thickness = 1
    stroke.Parent = main

    local header = Instance.new("Frame")
    header.Size = UDim2.new(1, 0, 0, 42)
    header.BackgroundColor3 = BG2
    header.BorderSizePixel = 0
    header.Parent = main
    local hc = Instance.new("UICorner")
    hc.CornerRadius = UDim.new(0, 10)
    hc.Parent = header

    local logo = Instance.new("TextLabel")
    logo.Size = UDim2.new(0, 160, 1, 0)
    logo.Position = UDim2.new(0, 16, 0, 0)
    logo.BackgroundTransparency = 1
    logo.Text = "BLOX HUB"
    logo.TextColor3 = PURPLE
    logo.Font = Enum.Font.GothamBlack
    logo.TextSize = 17
    logo.TextXAlignment = Enum.TextXAlignment.Left
    logo.Parent = header

    local ver = Instance.new("TextLabel")
    ver.Size = UDim2.new(0, 140, 1, 0)
    ver.Position = UDim2.new(0, 145, 0, 0)
    ver.BackgroundTransparency = 1
    ver.Text = "v2.1 mobile"
    ver.TextColor3 = Color3.fromRGB(120, 115, 140)
    ver.Font = Enum.Font.Gotham
    ver.TextSize = 11
    ver.TextXAlignment = Enum.TextXAlignment.Left
    ver.Parent = header

    local close = Instance.new("TextButton")
    close.Size = UDim2.new(0, 42, 1, 0)
    close.Position = UDim2.new(1, -42, 0, 0)
    close.BackgroundTransparency = 1
    close.Text = "x"
    close.TextColor3 = FG
    close.Font = Enum.Font.GothamBold
    close.TextSize = 20
    close.Parent = header
    close.MouseButton1Click:Connect(function()
        gui:Destroy()
        Running = false
        if flyConn then flyConn:Disconnect() flyConn = nil end
        if noclipConn then noclipConn:Disconnect() noclipConn = nil end
    end)

    local sidebar = Instance.new("Frame")
    sidebar.Size = UDim2.new(0, 130, 1, -42)
    sidebar.Position = UDim2.new(0, 0, 0, 42)
    sidebar.BackgroundColor3 = BG2
    sidebar.BorderSizePixel = 0
    sidebar.Parent = main

    local content = Instance.new("Frame")
    content.Size = UDim2.new(1, -130, 1, -42)
    content.Position = UDim2.new(0, 130, 0, 42)
    content.BackgroundColor3 = BG
    content.BorderSizePixel = 0
    content.Parent = main

    -- Перетаскивание окна мышью и пальцем
    local drag, dStart, sPos = false, nil, nil
    header.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            drag, dStart, sPos = true, i.Position, main.Position
        end
    end)
    header.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            drag = false
        end
    end)
    UserInputService.InputChanged:Connect(function(i)
        if drag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - dStart
            main.Position = UDim2.new(sPos.X.Scale, sPos.X.Offset + d.X, sPos.Y.Scale, sPos.Y.Offset + d.Y)
        end
    end)

    local tabNames = {"Farm", "Combat", "Fruit", "TP", "Misc"}
    local pages = {}
    local curTab = nil
    local tabButtons = {}

    local function selectTab(n)
        if curTab and pages[curTab] then pages[curTab].Visible = false end
        curTab = n
        if pages[n] then pages[n].Visible = true end
    end

    for i, name in ipairs(tabNames) do
        local tb = Instance.new("TextButton")
        tb.Size = UDim2.new(1, -12, 0, 34)
        tb.Position = UDim2.new(0, 6, 0, (i - 1) * 38 + 8)
        tb.BackgroundColor3 = BG
        tb.BorderSizePixel = 0
        tb.Text = name
        tb.TextColor3 = FG
        tb.Font = Enum.Font.GothamMedium
        tb.TextSize = 13
        tb.TextXAlignment = Enum.TextXAlignment.Left
        tb.Parent = sidebar
        local tbc = Instance.new("UICorner")
        tbc.CornerRadius = UDim.new(0, 6)
        tbc.Parent = tb
        tabButtons[name] = tb
        tb.MouseButton1Click:Connect(function()
            selectTab(name)
            for _, btn in pairs(tabButtons) do
                btn.BackgroundColor3 = BG
            end
            tb.BackgroundColor3 = PURPLE
        end)

        local page = Instance.new("ScrollingFrame")
        page.Size = UDim2.new(1, -16, 1, -16)
        page.Position = UDim2.new(0, 8, 0, 8)
        page.BackgroundTransparency = 1
        page.BorderSizePixel = 0
        page.ScrollBarThickness = 3
        page.ScrollBarImageColor3 = PURPLE
        page.CanvasSize = UDim2.new(0, 0, 0, 0)
        page.AutomaticCanvasSize = Enum.AutomaticSize.Y
        page.Parent = content
        page.Visible = false
        pages[name] = page

        local lay = Instance.new("UIListLayout")
        lay.Padding = UDim.new(0, 6)
        lay.SortOrder = Enum.SortOrder.LayoutOrder
        lay.Parent = page
    end

    local order = 0
    local function addToggle(page, label, key, cb)
        order = order + 1
        local row = Instance.new("Frame")
        row.Size = UDim2.new(1, -8, 0, 36)
        row.BackgroundColor3 = BG2
        row.BorderSizePixel = 0
        row.LayoutOrder = order
        row.Parent = page
        local rc = Instance.new("UICorner")
        rc.CornerRadius = UDim.new(0, 6)
        rc.Parent = row

        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, -70, 1, 0)
        lbl.Position = UDim2.new(0, 12, 0, 0)
        lbl.BackgroundTransparency = 1
        lbl.Text = label
        lbl.TextColor3 = FG
        lbl.Font = Enum.Font.Gotham
        lbl.TextSize = 13
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.Parent = row

        local sw = Instance.new("TextButton")
        sw.Size = UDim2.new(0, 46, 0, 22)
        sw.Position = UDim2.new(1, -56, 0.5, -11)
        sw.BackgroundColor3 = S[key] and PURPLE or Color3.fromRGB(50, 47, 66)
        sw.BorderSizePixel = 0
        sw.Text = ""
        sw.Parent = row
        local swc = Instance.new("UICorner")
        swc.CornerRadius = UDim.new(1, 0)
        swc.Parent = sw

        local knob = Instance.new("Frame")
        knob.Size = UDim2.new(0, 18, 0, 18)
        knob.Position = S[key] and UDim2.new(1, -20, 0.5, -9) or UDim2.new(0, 2, 0.5, -9)
        knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        knob.BorderSizePixel = 0
        knob.Parent = sw
        local kc = Instance.new("UICorner")
        kc.CornerRadius = UDim.new(1, 0)
        kc.Parent = knob

        sw.MouseButton1Click:Connect(function()
            S[key] = not S[key]
            TweenService:Create(sw, TweenInfo.new(0.15), {
                BackgroundColor3 = S[key] and PURPLE or Color3.fromRGB(50, 47, 66)
            }):Play()
            TweenService:Create(knob, TweenInfo.new(0.15), {
                Position = S[key] and UDim2.new(1, -20, 0.5, -9) or UDim2.new(0, 2, 0.5, -9)
            }):Play()
            if cb then pcall(cb, S[key]) end
        end)
    end

    local function addSlider(page, label, key, minV, maxV, step)
        order = order + 1
        local row = Instance.new("Frame")
        row.Size = UDim2.new(1, -8, 0, 54)
        row.BackgroundColor3 = BG2
        row.BorderSizePixel = 0
        row.LayoutOrder = order
        row.Parent = page
        local rc = Instance.new("UICorner")
        rc.CornerRadius = UDim.new(0, 6)
        rc.Parent = row

        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, -20, 0, 22)
        lbl.Position = UDim2.new(0, 12, 0, 2)
        lbl.BackgroundTransparency = 1
        lbl.Text = label .. ": " .. tostring(S[key])
        lbl.TextColor3 = FG
        lbl.Font = Enum.Font.Gotham
        lbl.TextSize = 13
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.Parent = row

        local bar = Instance.new("Frame")
        bar.Size = UDim2.new(1, -24, 0, 8)
        bar.Position = UDim2.new(0, 12, 0, 32)
        bar.BackgroundColor3 = Color3.fromRGB(40, 38, 52)
        bar.BorderSizePixel = 0
        bar.Parent = row
        local bc = Instance.new("UICorner")
        bc.CornerRadius = UDim.new(1, 0)
        bc.Parent = bar

        local fill = Instance.new("Frame")
        fill.Size = UDim2.new(math.clamp((S[key] - minV) / (maxV - minV), 0, 1), 0, 1, 0)
        fill.BackgroundColor3 = PURPLE
        fill.BorderSizePixel = 0
        fill.Parent = bar
        local fc = Instance.new("UICorner")
        fc.CornerRadius = UDim.new(1, 0)
        fc.Parent = fill

        local function setFromX(x)
            local rel = math.clamp((x - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)
            local val = minV + (maxV - minV) * rel
            val = math.floor(val / step + 0.5) * step
            S[key] = val
            lbl.Text = label .. ": " .. tostring(val)
            fill.Size = UDim2.new(rel, 0, 1, 0)
        end

        bar.InputBegan:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1
            or i.UserInputType == Enum.UserInputType.Touch then
                setFromX(i.Position.X)
                local conn
                conn = UserInputService.InputChanged:Connect(function(m)
                    if m.UserInputType == Enum.UserInputType.MouseMovement
                    or m.UserInputType == Enum.UserInputType.Touch then
                        setFromX(m.Position.X)
                    end
                end)
                UserInputService.InputEnded:Connect(function(e)
                    if e.UserInputType == Enum.UserInputType.MouseButton1
                    or e.UserInputType == Enum.UserInputType.Touch then
                        if conn then conn:Disconnect() end
                    end
                end)
            end
        end)
    end

    local function addButton(page, label, cb)
        order = order + 1
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1, -8, 0, 32)
        btn.BackgroundColor3 = BG2
        btn.BorderSizePixel = 0
        btn.Text = "  " .. label
        btn.TextColor3 = FG
        btn.Font = Enum.Font.Gotham
        btn.TextSize = 13
        btn.TextXAlignment = Enum.TextXAlignment.Left
        btn.LayoutOrder = order
        btn.Parent = page
        local bc = Instance.new("UICorner")
        bc.CornerRadius = UDim.new(0, 6)
        bc.Parent = btn
        btn.MouseButton1Click:Connect(function() pcall(cb) end)
    end

    -- Вкладка Farm
    addToggle(pages["Farm"], "Auto Farm", "AutoFarm")
    addToggle(pages["Farm"], "Auto Level", "AutoLevel")
    addToggle(pages["Farm"], "Auto Quest", "AutoQuest")
    addToggle(pages["Farm"], "Auto Bounty", "AutoBounty")
    addToggle(pages["Farm"], "Boss Farm", "BossFarm")
    addSlider(pages["Farm"], "Farm Range", "Range", 30, 250, 5)
    addSlider(pages["Farm"], "Attack Delay", "Delay", 0.05, 0.60, 0.05)

    -- Вкладка Combat
    addToggle(pages["Combat"], "Fast Attack", "FastAttack")
    addToggle(pages["Combat"], "Auto Raid", "AutoRaid")
    addToggle(pages["Combat"], "Sea Events", "SeaEvents")

    -- Вкладка Fruit
    addToggle(pages["Fruit"], "Fruit Sniper", "FruitSniper")
    addToggle(pages["Fruit"], "Magnet (Fruits)", "Magnet")
    addSlider(pages["Fruit"], "Fruit Range", "FruitRange", 100, 1500, 50)

    -- Вкладка TP
    local tpList = {
        {"Starter Island", Vector3.new(1078, 16, 1430)},
        {"Marine Fortress", Vector3.new(-5150, 30, 4050)},
        {"Skylands", Vector3.new(-4700, 850, -1450)},
        {"Underwater City", Vector3.new(-1960, -2800, -5930)},
        {"Ice Castle", Vector3.new(1200, 60, 6800)},
        {"Colosseum", Vector3.new(-1650, 35, -1000)},
        {"Cursed Ship", Vector3.new(915, 30, 14200)},
    }
    for _, p in ipairs(tpList) do
        addButton(pages["TP"], p[1], function()
            local _, hrp = getChar()
            if hrp then hrp.CFrame = CFrame.new(p[2]) end
        end)
    end

    -- Вкладка Misc
    addToggle(pages["Misc"], "ESP", "ESP")
    addToggle(pages["Misc"], "Fly (WASD/Space/Ctrl)", "Fly", function(state)
        if flyConn then flyConn:Disconnect() flyConn = nil end
        if state then
            flyConn = RunService.Heartbeat:Connect(function()
                local c = lp.Character
                if not c then return end
                local r = c:FindFirstChild("HumanoidRootPart")
                local hum = c:FindFirstChildOfClass("Humanoid")
                if not r then return end
                local dir = Vector3.new()
                if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += workspace.CurrentCamera.CFrame.LookVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= workspace.CurrentCamera.CFrame.LookVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= workspace.CurrentCamera.CFrame.RightVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir += workspace.CurrentCamera.CFrame.RightVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.new(0, 1, 0) end
                if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.new(0, 1, 0) end
                if UserInputService.TouchEnabled and hum and hum.MoveDirection.Magnitude > 0 then
                    dir += hum.MoveDirection
                end
                if dir.Magnitude > 0 then
                    r.Velocity = dir.Unit * S.FlySpeed
                else
                    r.Velocity = Vector3.new(0, 0, 0)
                end
            end)
        else
            local _, hrp = getChar()
            if hrp then hrp.Velocity = Vector3.new(0, 0, 0) end
        end
    end)
    addToggle(pages["Misc"], "Noclip", "Noclip")
    addToggle(pages["Misc"], "Anti AFK", "AntiAFK")
    addSlider(pages["Misc"], "Walk Speed", "WalkSpeed", 16, 200, 4)

    tabButtons["Farm"].BackgroundColor3 = PURPLE
    selectTab("Farm")
    return gui
end

local guiOk, guiErr = pcall(buildGUI)
if not guiOk then
    log("GUI error: " .. tostring(guiErr))
else
    log("GUI ok")
end

-- Процесс Anti AFK по событию Idled
lp.Idled:Connect(function()
    if S.AntiAFK then
        pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new(0, 0))
        end)
    end
end)

-- Цикл WalkSpeed
task.spawn(function()
    while Running do
        pcall(function()
            local hum = getChar()
            if hum and hum.WalkSpeed ~= S.WalkSpeed then
                hum.WalkSpeed = S.WalkSpeed
            end
        end)
        task.wait(0.5)
    end
end)

-- Цикл Noclip
task.spawn(function()
    while Running do
        pcall(function()
            if S.Noclip then
                local c = lp.Character
                if c then
                    for _, v in ipairs(c:GetDescendants()) do
                        if v:IsA("BasePart") then v.CanCollide = false end
                    end
                end
            end
        end)
        task.wait(0.15)
    end
end)

-- Основной цикл Auto Farm / Level / Bounty / Boss
task.spawn(function()
    while Running do
        pcall(function()
            if S.AutoFarm or S.AutoLevel or S.AutoBounty or S.BossFarm then
                local _, hrp = getChar()
                if hrp then
                    local container = Workspace:FindFirstChild("Enemies")
                    if S.BossFarm then
                        container = Workspace:FindFirstChild("Bosses") or container
                    end
                    if container then
                        local best, bd = nil, S.Range
                        for _, e in ipairs(container:GetChildren()) do
                            local hum = e:FindFirstChildOfClass("Humanoid")
                            local root = e:FindFirstChild("HumanoidRootPart")
                            if hum and root and hum.Health > 0 then
                                local d = (hrp.Position - root.Position).Magnitude
                                if d < bd then
                                    best, bd = e, d
                                end
                            end
                        end
                        if best then
                            local root = best:FindFirstChild("HumanoidRootPart")
                            if root then
                                equipWeapon()
                                hrp.CFrame = CFrame.new(root.Position + Vector3.new(0, 4, 0), root.Position)
                                task.wait(0.05)
                                clickAttack()
                            end
                        end
                    end
                end
            end
        end)
        task.wait(S.Delay)
    end
end)

-- Цикл Fast Attack
task.spawn(function()
    while Running do
        pcall(function()
            if S.FastAttack then
                local _, hrp = getChar()
                if hrp then clickAttack() end
            end
        end)
        task.wait(0.04)
    end
end)

-- Цикл Fruit Sniper / Magnet
task.spawn(function()
    while Running do
        pcall(function()
            if S.FruitSniper or S.Magnet then
                local _, hrp = getChar()
                if hrp then
                    local fruits = Workspace:FindFirstChild("Fruits")
                    if fruits then
                        for _, f in ipairs(fruits:GetChildren()) do
                            local h = f:FindFirstChild("Handle")
                            if h then
                                local d = (hrp.Position - h.Position).Magnitude
                                if d <= S.FruitRange then
                                    if S.FruitSniper then
                                        hrp.CFrame = CFrame.new(h.Position)
                                        task.wait(0.08)
                                    end
                                    local pr = h:FindFirstChildWhichIsA("ProximityPrompt", true)
                                    if pr then firePrompt(pr) end
                                    task.wait(0.2)
                                    break
                                end
                            end
                        end
                    end
                end
            end
        end)
        task.wait(0.4)
    end
end)

-- Цикл Auto Quest
task.spawn(function()
    while Running do
        pcall(function()
            if S.AutoQuest then
                local _, hrp = getChar()
                if hrp then
                    local npcs = Workspace:FindFirstChild("NPCS") or Workspace:FindFirstChild("NPCs")
                    if npcs then
                        for _, n in ipairs(npcs:GetChildren()) do
                            local pr = n:FindFirstChildWhichIsA("ProximityPrompt", true)
                            local root = n:FindFirstChild("HumanoidRootPart")
                            if pr and root then
                                hrp.CFrame = CFrame.new(root.Position + Vector3.new(0, 3, 0))
                                task.wait(0.08)
                                firePrompt(pr)
                                task.wait(0.25)
                            end
                        end
                    end
                end
            end
        end)
        task.wait(3)
    end
end)

-- Цикл Sea Events
task.spawn(function()
    while Running do
        pcall(function()
            if S.SeaEvents then
                local _, hrp = getChar()
                if hrp then
                    local beasts = Workspace:FindFirstChild("SeaBeasts")
                    if beasts then
                        for _, b in ipairs(beasts:GetChildren()) do
                            local hum = b:FindFirstChildOfClass("Humanoid")
                            local root = b:FindFirstChild("HumanoidRootPart")
                            if hum and root and hum.Health > 0 then
                                hrp.CFrame = CFrame.new(root.Position + Vector3.new(0, 8, 0))
                                clickAttack()
                                break
                            end
                        end
                    end
                end
            end
        end)
        task.wait(0.5)
    end
end)

-- Цикл Auto Raid
task.spawn(function()
    while Running do
        pcall(function()
            if S.AutoRaid then
                local _, hrp = getChar()
                if hrp then
                    local raids = Workspace:FindFirstChild("Raids")
                    if raids then
                        for _, r in ipairs(raids:GetChildren()) do
                            local pr = r:FindFirstChildWhichIsA("ProximityPrompt", true)
                            if pr then firePrompt(pr) end
                        end
                    end
                end
            end
        end)
        task.wait(3)
    end
end)

-- Цикл ESP
task.spawn(function()
    while Running do
        pcall(function()
            for _, b in pairs(espList) do
                if b and b.Parent then b:Destroy() end
            end
            espList = {}
            if S.ESP then
                local en = Workspace:FindFirstChild("Enemies")
                if en then
                    for _, e in ipairs(en:GetChildren()) do
                        local root = e:FindFirstChild("HumanoidRootPart")
                        local hum = e:FindFirstChildOfClass("Humanoid")
                        if root and hum then
                            local bg = Instance.new("BillboardGui")
                            bg.Adornee = root
                            bg.Size = UDim2.new(0, 110, 0, 26)
                            bg.StudsOffset = Vector3.new(0, 3, 0)
                            bg.AlwaysOnTop = true
                            bg.Parent = root
                            local lbl = Instance.new("TextLabel")
                            lbl.Size = UDim2.new(1, 0, 1, 0)
                            lbl.BackgroundTransparency = 1
                            lbl.Text = e.Name .. " [" .. math.floor(hum.Health) .. "]"
                            lbl.TextColor3 = Color3.new(1, 0.25, 0.25)
                            lbl.TextStrokeTransparency = 0
                            lbl.Font = Enum.Font.GothamBold
                            lbl.TextSize = 12
                            lbl.Parent = bg
                            table.insert(espList, bg)
                        end
                    end
                end
            end
        end)
        task.wait(1)
    end
end)

log("loaded — v2.1 ready")
