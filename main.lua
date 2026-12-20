-- Импорт сервисов
local Players = game:GetService("Players")
local VirtualUser = game:GetService("VirtualUser")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local StarterGui = game:GetService("StarterGui")
local TextService = game:GetService("TextService")
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")

-- Локальный игрок
local lp = Players.LocalPlayer

-- Цветовая палитра
local COL = {}
COL.BG = Color3.fromRGB(14, 13, 20)
COL.BG2 = Color3.fromRGB(22, 20, 32)
COL.BG3 = Color3.fromRGB(30, 28, 44)
COL.PURPLE = Color3.fromRGB(138, 92, 245)
COL.PURPLE2 = Color3.fromRGB(168, 130, 255)
COL.RED = Color3.fromRGB(215, 55, 55)
COL.GREEN = Color3.fromRGB(60, 190, 100)
COL.YELLOW = Color3.fromRGB(240, 200, 60)
COL.BLUE = Color3.fromRGB(70, 150, 240)
COL.FG = Color3.fromRGB(235, 232, 245)
COL.MUTED = Color3.fromRGB(130, 125, 150)
COL.DARK = Color3.fromRGB(45, 42, 62)

-- Таблица состояния
local S = {}
S.AutoFarm = false
S.AutoLevel = false
S.AutoQuest = false
S.AutoBounty = false
S.BossFarm = false
S.FruitSniper = false
S.Magnet = false
S.FastAttack = false
S.AutoRaid = false
S.SeaEvents = false
S.AutoHaki = false
S.AutoKen = false
S.AutoChest = false
S.AutoFlower = false
S.AutoCollect = false
S.ESP = false
S.ESPFruits = false
S.ESPBoss = false
S.ESPPlayers = false
S.Fly = false
S.Noclip = false
S.AntiAFK = true
S.AutoEquip = true
S.AutoSkill = false
S.AutoAwaken = false
S.NoClipWater = false
S.AutoPearl = false
S.AutoFish = false
S.AutoTrade = false
S.AutoSell = false
S.SafeZone = false
S.KillAura = false
S.Hitbox = false
S.Spin = false
S.InfJump = false
S.FastWalk = false
S.Range = 220
S.Delay = 0.12
S.FruitRange = 800
S.FlySpeed = 85
S.WalkSpeed = 16
S.JumpPower = 50
S.AttackCooldown = 0.05
S.GuiScale = 1
S.ToggleKey = "RightShift"
S.HideKey = "Insert"
S.FarmMode = "Waypoints"
S.WeaponPriority = "Sword"
S.BossFilter = "All"
S.QuestAuto = true

-- Служебные переменные
local Running = true
local Gui = nil
local MainFrame = nil
local Pages = {}
local TabButtons = {}
local Toggles = {}
local Sliders = {}
local ESPObjects = {}
local FlyConn = nil
local AuraConn = nil
local SpinConn = nil
local StatusConn = nil
local NotifyList = {}
local FarmIndex = 1
local LastAttack = 0
local LastQuest = 0
local CurrentTab = "Farm"
local NotificationCount = 0
local FPS = 60
local FrameCount = 0
local FPSClock = tick()
local Hidden = false
local KeybindActive = false
local SavedSettings = {}
local ActiveNotifications = {}

-- Точки фарма 1-го моря
local FarmPoints1 = {}
FarmPoints1[1] = Vector3.new(1078, 16, 1430)
FarmPoints1[2] = Vector3.new(1035, 16, 1425)
FarmPoints1[3] = Vector3.new(1000, 16, 1400)
FarmPoints1[4] = Vector3.new(-1145, 22, -745)
FarmPoints1[5] = Vector3.new(-1450, 30, 50)
FarmPoints1[6] = Vector3.new(-5150, 30, 4050)
FarmPoints1[7] = Vector3.new(1200, 60, 6800)
FarmPoints1[8] = Vector3.new(-1650, 35, -1000)
FarmPoints1[9] = Vector3.new(915, 30, 14200)
FarmPoints1[10] = Vector3.new(2750, 45, 850)
FarmPoints1[11] = Vector3.new(-2500, 25, -1200)
FarmPoints1[12] = Vector3.new(4200, 80, 3200)
FarmPoints1[13] = Vector3.new(-6000, 15, -3000)
FarmPoints1[14] = Vector3.new(600, 25, -2500)
FarmPoints1[15] = Vector3.new(-3800, 40, 1500)

-- Точки фарма 2-го моря
local FarmPoints2 = {}
FarmPoints2[1] = Vector3.new(-250, 25, -320)
FarmPoints2[2] = Vector3.new(3200, 60, 1200)
FarmPoints2[3] = Vector3.new(-800, 20, 4500)
FarmPoints2[4] = Vector3.new(5200, 90, -2500)
FarmPoints2[5] = Vector3.new(-4200, 35, 3800)
FarmPoints2[6] = Vector3.new(1800, 50, -6000)
FarmPoints2[7] = Vector3.new(-1200, 15, -8000)
FarmPoints2[8] = Vector3.new(7000, 120, 6000)

-- Точка телепортации
local Teleports = {}
Teleports[1] = {Name = "Starter Island", Pos = Vector3.new(1078, 16, 1430), Sea = 1}
Teleports[2] = {Name = "Marine Fortress", Pos = Vector3.new(-5150, 30, 4050), Sea = 1}
Teleports[3] = {Name = "Skylands", Pos = Vector3.new(-4700, 850, -1450), Sea = 1}
Teleports[4] = {Name = "Underwater City", Pos = Vector3.new(-1960, -2800, -5930), Sea = 1}
Teleports[5] = {Name = "Ice Castle", Pos = Vector3.new(1200, 60, 6800), Sea = 1}
Teleports[6] = {Name = "Colosseum", Pos = Vector3.new(-1650, 35, -1000), Sea = 1}
Teleports[7] = {Name = "Cursed Ship", Pos = Vector3.new(915, 30, 14200), Sea = 1}
Teleports[8] = {Name = "Prison", Pos = Vector3.new(4850, 25, 720), Sea = 1}
Teleports[9] = {Name = "Fountain City", Pos = Vector3.new(2750, 45, 850), Sea = 1}
Teleports[10] = {Name = "Pirate Village", Pos = Vector3.new(-1250, 25, 3350), Sea = 1}
Teleports[11] = {Name = "Desert Island", Pos = Vector3.new(450, 25, 4250), Sea = 1}
Teleports[12] = {Name = "Snow Island", Pos = Vector3.new(1200, 45, 5800), Sea = 1}
Teleports[13] = {Name = "Jungle", Pos = Vector3.new(-1500, 35, -3500), Sea = 1}
Teleports[14] = {Name = "Cafe 2 Sea", Pos = Vector3.new(-250, 25, -320), Sea = 2}
Teleports[15] = {Name = "Kingdom 2 Sea", Pos = Vector3.new(3200, 60, 1200), Sea = 2}
Teleports[16] = {Name = "Green Zone", Pos = Vector3.new(-800, 20, 4500), Sea = 2}
Teleports[17] = {Name = "Graveyard", Pos = Vector3.new(5200, 90, -2500), Sea = 2}
Teleports[18] = {Name = "Snow Mountain", Pos = Vector3.new(-4200, 35, 3800), Sea = 2}
Teleports[19] = {Name = "Hot and Cold", Pos = Vector3.new(1800, 50, -6000), Sea = 2}
Teleports[20] = {Name = "Castle on the Sea", Pos = Vector3.new(7000, 120, 6000), Sea = 2}

-- Список боссов
local BossList = {}
BossList[1] = "gorilla"
BossList[2] = "bobby"
BossList[3] = "brute"
BossList[4] = "king"
BossList[5] = "rainbow"
BossList[6] = "stoned"
BossList[7] = "tashi"
BossList[8] = "swan"
BossList[9] = "magma"
BossList[10] = "ice"
BossList[11] = "sand"
BossList[12] = "dark"
BossList[13] = "dragon"
BossList[14] = "hydra"
BossList[15] = "cursed"

-- Список фруктов для ESP
local FruitNames = {}
FruitNames[1] = "Rocket"
FruitNames[2] = "Spin"
FruitNames[3] = "Chop"
FruitNames[4] = "Spring"
FruitNames[5] = "Bomb"
FruitNames[6] = "Smoke"
FruitNames[7] = "Spike"
FruitNames[8] = "Flame"
FruitNames[9] = "Falcon"
FruitNames[10] = "Ice"
FruitNames[11] = "Sand"
FruitNames[12] = "Dark"
FruitNames[13] = "Diamond"
FruitNames[14] = "Light"
FruitNames[15] = "Rubber"
FruitNames[16] = "Barrier"
FruitNames[17] = "Ghost"
FruitNames[18] = "Magma"
FruitNames[19] = "Quake"
FruitNames[20] = "Buddha"
FruitNames[21] = "Love"
FruitNames[22] = "Spider"
FruitNames[23] = "Sound"
FruitNames[24] = "Phoenix"
FruitNames[25] = "Portal"
FruitNames[26] = "Rumble"
FruitNames[27] = "Pain"
FruitNames[28] = "Blizzard"
FruitNames[29] = "Gravity"
FruitNames[30] = "Mammoth"
FruitNames[31] = "T-Rex"
FruitNames[32] = "Kitsune"
FruitNames[33] = "Leopard"
FruitNames[34] = "Dough"
FruitNames[35] = "Dragon"
FruitNames[36] = "Control"
FruitNames[37] = "Venom"
FruitNames[38] = "Shadow"
FruitNames[39] = "Buddha"
FruitNames[40] = "String"

-- Функция логирования
local function log(msg)
    warn("[Hub4] " .. tostring(msg))
end

-- Функция уведомления
local function notify(title, text, color)
    if not Gui then return end
    local c = color or COL.PURPLE
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 260, 0, 54)
    frame.Position = UDim2.new(1, -280, 0, 60 + (#NotifyList * 60))
    frame.BackgroundColor3 = COL.BG2
    frame.BorderSizePixel = 0
    frame.Parent = Gui
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = frame
    local stroke = Instance.new("UIStroke")
    stroke.Color = c
    stroke.Thickness = 1.5
    stroke.Parent = frame
    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(0, 4, 1, 0)
    bar.BackgroundColor3 = c
    bar.BorderSizePixel = 0
    bar.Parent = frame
    local t = Instance.new("TextLabel")
    t.Size = UDim2.new(1, -16, 0, 20)
    t.Position = UDim2.new(0, 12, 0, 6)
    t.BackgroundTransparency = 1
    t.Text = tostring(title)
    t.TextColor3 = COL.FG
    t.Font = Enum.Font.GothamBold
    t.TextSize = 12
    t.TextXAlignment = Enum.TextXAlignment.Left
    t.Parent = frame
    local d = Instance.new("TextLabel")
    d.Size = UDim2.new(1, -16, 0, 18)
    d.Position = UDim2.new(0, 12, 0, 26)
    d.BackgroundTransparency = 1
    d.Text = tostring(text)
    d.TextColor3 = COL.MUTED
    d.Font = Enum.Font.Gotham
    d.TextSize = 11
    d.TextXAlignment = Enum.TextXAlignment.Left
    d.Parent = frame
    table.insert(NotifyList, frame)
    task.delay(4, function()
        if frame and frame.Parent then
            frame:Destroy()
        end
        for i, v in ipairs(NotifyList) do
            if v == frame then
                table.remove(NotifyList, i)
                break
            end
        end
    end)
end

-- Получить персонажа
local function getChar()
    local c = lp.Character
    if not c then return nil end
    return c
end

-- Получить Humanoid
local function getHum()
    local c = getChar()
    if not c then return nil end
    return c:FindFirstChildOfClass("Humanoid")
end

-- Получить HumanoidRootPart
local function getHRP()
    local c = getChar()
    if not c then return nil end
    return c:FindFirstChild("HumanoidRootPart")
end

-- Получить корень
local function getRoot()
    return getHRP()
end

-- Проверка жизни
local function isAlive()
    local h = getHum()
    if not h then return false end
    return h.Health > 0
end

-- Получить текущий инструмент
local function getTool()
    local c = getChar()
    if not c then return nil end
    return c:FindFirstChildOfClass("Tool")
end

-- Экипировать лучший инструмент
local function equipBestTool()
    local c = getChar()
    if not c then return nil end
    local h = c:FindFirstChildOfClass("Humanoid")
    if not h then return nil end
    local cur = c:FindFirstChildOfClass("Tool")
    if cur then return cur end
    local bp = lp:FindFirstChild("Backpack")
    if not bp then return nil end
    local best = nil
    local bestScore = -1
    for _, t in ipairs(bp:GetChildren()) do
        if t:IsA("Tool") then
            local n = string.lower(t.Name)
            local score = 0
            if n:find("sword") or n:find("cutlass") or n:find("saber") then score = 100 end
            if n:find("blade") or n:find("katana") or n:find("bisento") then score = 120 end
            if n:find("trident") or n:find("anchor") or n:find("shark") then score = 140 end
            if n:find("dark") or n:find("dragon") or n:find("kitsune") then score = 160 end
            if n:find("buddha") or n:find("dough") or n:find("leopard") then score = 180 end
            if n:find("fruit") then score = 60 end
            if score > bestScore then
                bestScore = score
                best = t
            end
        end
    end
    if best then
        h:EquipTool(best)
        return best
    end
    for _, t in ipairs(bp:GetChildren()) do
        if t:IsA("Tool") then
            h:EquipTool(t)
            return t
        end
    end
    return nil
end

-- Активация ProximityPrompt
local function firePrompt(prompt)
    if not prompt then return end
    pcall(function()
        prompt:InputHoldBegin()
        task.wait(0.08)
        prompt:InputHoldEnd()
    end)
    pcall(function()
        if fireproximityprompt then
            fireproximityprompt(prompt)
        end
    end)
end

-- Вызов серверных команд
local function invokeComm(args)
    local ok, res = pcall(function()
        local rem = ReplicatedStorage:FindFirstChild("Remotes")
        local comm = rem and rem:FindFirstChild("CommF_")
        if comm then
            return comm:InvokeServer(table.unpack(args))
        end
        return nil
    end)
    return ok and res or nil
end

-- Переключение Buso Haki
local function toggleBuso()
    local c = getChar()
    if not c then return end
    local has = c:FindFirstChild("Buso") or c:FindFirstChild("HasBuso")
    if has and has:IsA("BoolValue") and has.Value then return end
    invokeComm({"Buso"})
end

-- Переключение Ken Haki
local function toggleKen()
    local c = getChar()
    if not c then return end
    local has = c:FindFirstChild("Ken") or c:FindFirstChild("KenPo")
    if has and has:IsA("BoolValue") and has.Value then return end
    invokeComm({"Ken"})
end

-- Универсальная атака
local function performAttack()
    local c = getChar()
    if not c then return end
    local tool = getTool() or equipBestTool()
    if tool then
        pcall(function()
            tool:Activate()
        end)
    end
    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:Button1Down(Vector2.new(0, 0))
        VirtualUser:Button1Up(Vector2.new(0, 0))
        VirtualUser:ClickButton1(Vector2.new(0.5, 0.5))
    end)
    pcall(function()
        VirtualUser:ClickButton2(Vector2.new(0, 0))
    end)
end

-- Телепорт в точку
local function teleportTo(pos)
    local hrp = getHRP()
    if not hrp then return end
    hrp.CFrame = CFrame.new(pos)
end

-- Телепорт к цели
local function teleportToPart(part, offset)
    local hrp = getHRP()
    if not hrp or not part then return end
    local off = offset or Vector3.new(0, 4, 0)
    hrp.CFrame = CFrame.new(part.Position + off, part.Position)
end

-- Поиск ближайшего врага
local function findNearestEnemy(maxRange, filterFn)
    local hrp = getHRP()
    if not hrp then return nil end
    local container = Workspace:FindFirstChild("Enemies")
    if not container then return nil end
    local best = nil
    local bestDist = maxRange or S.Range
    for _, e in ipairs(container:GetChildren()) do
        local hum = e:FindFirstChildOfClass("Humanoid")
        local root = e:FindFirstChild("HumanoidRootPart")
        if hum and root and hum.Health > 0 then
            local ok = true
            if filterFn then
                ok = filterFn(e, hum)
            end
            if ok then
                local d = (hrp.Position - root.Position).Magnitude
                if d < bestDist then
                    bestDist = d
                    best = e
                end
            end
        end
    end
    return best, bestDist
end

-- Проверка босса по имени
local function isBossName(name)
    local n = string.lower(name)
    for _, b in ipairs(BossList) do
        if n:find(b) then return true end
    end
    return false
end

-- Поиск ближайшего босса
local function findNearestBoss(maxRange)
    return findNearestEnemy(maxRange or S.Range, function(e, hum)
        return isBossName(e.Name) or isBossName(hum.Parent.Name)
    end)
end

-- Поиск ближайшего фрукта
local function findNearestFruit(maxRange)
    local hrp = getHRP()
    if not hrp then return nil end
    local fruits = Workspace:FindFirstChild("Fruits")
    if not fruits then return nil end
    local best = nil
    local bestDist = maxRange or S.FruitRange
    for _, f in ipairs(fruits:GetChildren()) do
        local h = f:FindFirstChild("Handle")
        if h then
            local d = (hrp.Position - h.Position).Magnitude
            if d < bestDist then
                bestDist = d
                best = f
            end
        end
    end
    return best, bestDist
end

-- Поиск NPC квеста
local function findQuestNPC()
    local hrp = getHRP()
    if not hrp then return nil end
    local npcs = Workspace:FindFirstChild("NPCS") or Workspace:FindFirstChild("NPCs")
    if not npcs then return nil end
    local best = nil
    local bestDist = 5000
    for _, n in ipairs(npcs:GetChildren()) do
        local pr = n:FindFirstChildWhichIsA("ProximityPrompt", true)
        local root = n:FindFirstChild("HumanoidRootPart")
        if pr and root then
            local d = (hrp.Position - root.Position).Magnitude
            if d < bestDist then
                bestDist = d
                best = n
            end
        end
    end
    return best
end

-- Поиск морского зверя
local function findSeaBeast()
    local hrp = getHRP()
    if not hrp then return nil end
    local beasts = Workspace:FindFirstChild("SeaBeasts")
    if not beasts then return nil end
    local best = nil
    local bestDist = 5000
    for _, b in ipairs(beasts:GetChildren()) do
        local hum = b:FindFirstChildOfClass("Humanoid")
        local root = b:FindFirstChild("HumanoidRootPart")
        if hum and root and hum.Health > 0 then
            local d = (hrp.Position - root.Position).Magnitude
            if d < bestDist then
                bestDist = d
                best = b
            end
        end
    end
    return best
end

-- Поиск рейда
local function findRaid()
    local hrp = getHRP()
    if not hrp then return nil end
    local raids = Workspace:FindFirstChild("Raids")
    if not raids then return nil end
    for _, r in ipairs(raids:GetChildren()) do
        local pr = r:FindFirstChildWhichIsA("ProximityPrompt", true)
        if pr then return r, pr end
    end
    return nil
end

-- Создание скругления
local function makeCorner(parent, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 6)
    c.Parent = parent
    return c
end

-- Создание обводки
local function makeStroke(parent, color, thickness, trans)
    local s = Instance.new("UIStroke")
    s.Color = color or COL.PURPLE
    s.Thickness = thickness or 1
    s.Transparency = trans or 0.5
    s.Parent = parent
    return s
end

-- Создание текста
local function makeLabel(parent, text, size, color, font)
    local l = Instance.new("TextLabel")
    l.Size = size or UDim2.new(1, -16, 0, 22)
    l.Position = UDim2.new(0, 10, 0, 0)
    l.BackgroundTransparency = 1
    l.Text = tostring(text)
    l.TextColor3 = color or COL.FG
    l.Font = font or Enum.Font.Gotham
    l.TextSize = 13
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = parent
    return l
end

-- Создание кнопки
local function makeButton(parent, text, size, color, cb)
    local b = Instance.new("TextButton")
    b.Size = size or UDim2.new(1, -8, 0, 32)
    b.BackgroundColor3 = color or COL.BG2
    b.BorderSizePixel = 0
    b.Text = "  " .. tostring(text)
    b.TextColor3 = COL.FG
    b.Font = Enum.Font.Gotham
    b.TextSize = 13
    b.TextXAlignment = Enum.TextXAlignment.Left
    b.Parent = parent
    makeCorner(b, 6)
    b.MouseButton1Click:Connect(function()
        pcall(cb)
    end)
    return b
end

-- Создание переключателя
local function makeToggle(parent, label, key, cb)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -8, 0, 36)
    row.BackgroundColor3 = COL.BG2
    row.BorderSizePixel = 0
    row.Parent = parent
    makeCorner(row, 6)
    local lbl = makeLabel(row, label, UDim2.new(1, -70, 1, 0))
    lbl.Position = UDim2.new(0, 12, 0, 0)
    local sw = Instance.new("TextButton")
    sw.Size = UDim2.new(0, 46, 0, 22)
    sw.Position = UDim2.new(1, -56, 0.5, -11)
    sw.BackgroundColor3 = S[key] and COL.PURPLE or COL.DARK
    sw.BorderSizePixel = 0
    sw.Text = ""
    sw.Parent = row
    makeCorner(sw, 11)
    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 18, 0, 18)
    knob.Position = S[key] and UDim2.new(1, -20, 0.5, -9) or UDim2.new(0, 2, 0.5, -9)
    knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    knob.BorderSizePixel = 0
    knob.Parent = sw
    makeCorner(knob, 9)
    sw.MouseButton1Click:Connect(function()
        S[key] = not S[key]
        TweenService:Create(sw, TweenInfo.new(0.15), {
            BackgroundColor3 = S[key] and COL.PURPLE or COL.DARK
        }):Play()
        TweenService:Create(knob, TweenInfo.new(0.15), {
            Position = S[key] and UDim2.new(1, -20, 0.5, -9) or UDim2.new(0, 2, 0.5, -9)
        }):Play()
        if cb then pcall(cb, S[key]) end
    end)
    Toggles[key] = sw
    return row
end

-- Создание ползунка
local function makeSlider(parent, label, key, minV, maxV, step, cb)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -8, 0, 54)
    row.BackgroundColor3 = COL.BG2
    row.BorderSizePixel = 0
    row.Parent = parent
    makeCorner(row, 6)
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -20, 0, 22)
    lbl.Position = UDim2.new(0, 12, 0, 2)
    lbl.BackgroundTransparency = 1
    lbl.Text = tostring(label) .. ": " .. tostring(S[key])
    lbl.TextColor3 = COL.FG
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 13
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = row
    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(1, -24, 0, 8)
    bar.Position = UDim2.new(0, 12, 0, 32)
    bar.BackgroundColor3 = COL.BG3
    bar.BorderSizePixel = 0
    bar.Parent = row
    makeCorner(bar, 4)
    local fill = Instance.new("Frame")
    fill.Size = UDim2.new(math.clamp((S[key] - minV) / (maxV - minV), 0, 1), 0, 1, 0)
    fill.BackgroundColor3 = COL.PURPLE
    fill.BorderSizePixel = 0
    fill.Parent = bar
    makeCorner(fill, 4)
    local function setFromX(x)
        local rel = math.clamp((x - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)
        local val = minV + (maxV - minV) * rel
        val = math.floor(val / step + 0.5) * step
        S[key] = val
        lbl.Text = tostring(label) .. ": " .. tostring(val)
        fill.Size = UDim2.new(rel, 0, 1, 0)
        if cb then pcall(cb, val) end
    end
    bar.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            setFromX(i.Position.X)
            local conn
            conn = UserInputService.InputChanged:Connect(function(m)
                if m.UserInputType == Enum.UserInputType.MouseMovement or m.UserInputType == Enum.UserInputType.Touch then
                    setFromX(m.Position.X)
                end
            end)
            UserInputService.InputEnded:Connect(function(e)
                if e.UserInputType == Enum.UserInputType.MouseButton1 or e.UserInputType == Enum.UserInputType.Touch then
                    if conn then conn:Disconnect() end
                end
            end)
        end
    end)
    Sliders[key] = {bar = bar, fill = fill, lbl = lbl, min = minV, max = maxV}
    return row
end

-- Создание заголовка секции
local function makeSection(parent, text)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, -8, 0, 22)
    l.BackgroundTransparency = 1
    l.Text = "  " .. tostring(text)
    l.TextColor3 = COL.PURPLE2
    l.Font = Enum.Font.GothamBold
    l.TextSize = 12
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = parent
    return l
end

-- Создание вкладки
local function makeTab(name, iconText)
    local tb = Instance.new("TextButton")
    tb.Size = UDim2.new(1, -12, 0, 34)
    tb.BackgroundColor3 = COL.BG
    tb.BorderSizePixel = 0
    tb.Text = "  " .. tostring(name)
    tb.TextColor3 = COL.FG
    tb.Font = Enum.Font.GothamMedium
    tb.TextSize = 13
    tb.TextXAlignment = Enum.TextXAlignment.Left
    tb.Parent = MainFrame.Sidebar
    makeCorner(tb, 6)
    local page = Instance.new("ScrollingFrame")
    page.Size = UDim2.new(1, -16, 1, -16)
    page.Position = UDim2.new(0, 8, 0, 8)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 3
    page.ScrollBarImageColor3 = COL.PURPLE
    page.CanvasSize = UDim2.new(0, 0, 0, 0)
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.Parent = MainFrame.Content
    page.Visible = false
    local lay = Instance.new("UIListLayout")
    lay.Padding = UDim.new(0, 6)
    lay.SortOrder = Enum.SortOrder.LayoutOrder
    lay.Parent = page
    Pages[name] = page
    TabButtons[name] = tb
    tb.MouseButton1Click:Connect(function()
        for n, p in pairs(Pages) do
            p.Visible = (n == name)
        end
        for n, b in pairs(TabButtons) do
            b.BackgroundColor3 = (n == name) and COL.PURPLE or COL.BG
        end
        CurrentTab = name
    end)
    return page, tb
end

-- Обновление статус-бара
local function updateStatusBar()
    if not Gui then return end
    local sb = Gui:FindFirstChild("StatusBar")
    if not sb then return end
    local hum = getHum()
    local hp = hum and math.floor(hum.Health) or 0
    local maxHp = hum and math.floor(hum.MaxHealth) or 100
    local lvl = lp:GetAttribute("Level") or "?"
    local beli = lp:GetAttribute("Beli") or "?"
    local frag = lp:GetAttribute("Fragments") or "?"
    sb.Health.Text = "HP: " .. hp .. "/" .. maxHp
    sb.Level.Text = "Lvl: " .. tostring(lvl)
    sb.Beli.Text = "Beli: " .. tostring(beli)
    sb.Frag.Text = "Frag: " .. tostring(frag)
    sb.FPS.Text = "FPS: " .. tostring(FPS)
end

-- Полное выключение
local function fullShutdown()
    Running = false
    if FlyConn then FlyConn:Disconnect() FlyConn = nil end
    if AuraConn then AuraConn:Disconnect() AuraConn = nil end
    if SpinConn then SpinConn:Disconnect() SpinConn = nil end
    if StatusConn then StatusConn:Disconnect() StatusConn = nil end
    for _, o in pairs(ESPObjects) do
        if o and o.Parent then o:Destroy() end
    end
    ESPObjects = {}
    local hum = getHum()
    if hum then
        hum.WalkSpeed = 16
        hum.JumpPower = 50
    end
    local hrp = getHRP()
    if hrp then hrp.Velocity = Vector3.new(0, 0, 0) end
    if Gui then
        Gui:Destroy()
        Gui = nil
    end
    log("FULL EXIT")
end

-- Построение интерфейса
local function buildGUI()
    local ok, cg = pcall(function() return game:GetService("CoreGui") end)
    local parent = (ok and cg) or lp:WaitForChild("PlayerGui")
    local old = parent:FindFirstChild("BloxHubV4")
    if old then old:Destroy() end
    local gui = Instance.new("ScreenGui")
    gui.Name = "BloxHubV4"
    gui.ResetOnSpawn = false
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.Parent = parent
    Gui = gui

    -- Главное окно
    local main = Instance.new("Frame")
    main.Size = UDim2.new(0, 580, 0, 420)
    main.Position = UDim2.new(0.5, -290, 0.5, -210)
    main.BackgroundColor3 = COL.BG
    main.BorderSizePixel = 0
    main.Parent = gui
    MainFrame = main
    makeCorner(main, 10)
    makeStroke(main, COL.PURPLE, 1.5, 0.5)

    -- Заголовок
    local header = Instance.new("Frame")
    header.Name = "Header"
    header.Size = UDim2.new(1, 0, 0, 44)
    header.BackgroundColor3 = COL.BG2
    header.BorderSizePixel = 0
    header.Parent = main
    makeCorner(header, 10)

    local logo = Instance.new("TextLabel")
    logo.Size = UDim2.new(0, 170, 1, 0)
    logo.Position = UDim2.new(0, 16, 0, 0)
    logo.BackgroundTransparency = 1
    logo.Text = "BLOX HUB v4"
    logo.TextColor3 = COL.PURPLE
    logo.Font = Enum.Font.GothamBlack
    logo.TextSize = 18
    logo.TextXAlignment = Enum.TextXAlignment.Left
    logo.Parent = header

    local ver = Instance.new("TextLabel")
    ver.Size = UDim2.new(0, 180, 1, 0)
    ver.Position = UDim2.new(0, 155, 0, 0)
    ver.BackgroundTransparency = 1
    ver.Text = "Full Redz Edition 1500+"
    ver.TextColor3 = COL.MUTED
    ver.Font = Enum.Font.Gotham
    ver.TextSize = 11
    ver.TextXAlignment = Enum.TextXAlignment.Left
    ver.Parent = header

    -- Кнопка выхода
    local exitBtn = Instance.new("TextButton")
    exitBtn.Size = UDim2.new(0, 74, 0, 26)
    exitBtn.Position = UDim2.new(1, -118, 0.5, -13)
    exitBtn.BackgroundColor3 = COL.RED
    exitBtn.BorderSizePixel = 0
    exitBtn.Text = "ВЫХОД"
    exitBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    exitBtn.Font = Enum.Font.GothamBold
    exitBtn.TextSize = 11
    exitBtn.Parent = header
    makeCorner(exitBtn, 6)

    local closeBtn = Instance.new("TextButton")
    closeBtn.Size = UDim2.new(0, 38, 1, 0)
    closeBtn.Position = UDim2.new(1, -38, 0, 0)
    closeBtn.BackgroundTransparency = 1
    closeBtn.Text = "x"
    closeBtn.TextColor3 = COL.FG
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.TextSize = 20
    closeBtn.Parent = header

    exitBtn.MouseButton1Click:Connect(fullShutdown)
    closeBtn.MouseButton1Click:Connect(fullShutdown)

    -- Сайдбар
    local sidebar = Instance.new("Frame")
    sidebar.Name = "Sidebar"
    sidebar.Size = UDim2.new(0, 132, 1, -44)
    sidebar.Position = UDim2.new(0, 0, 0, 44)
    sidebar.BackgroundColor3 = COL.BG2
    sidebar.BorderSizePixel = 0
    sidebar.Parent = main
    MainFrame.Sidebar = sidebar

    -- Контент
    local content = Instance.new("Frame")
    content.Name = "Content"
    content.Size = UDim2.new(1, -132, 1, -44)
    content.Position = UDim2.new(0, 132, 0, 44)
    content.BackgroundColor3 = COL.BG
    content.BorderSizePixel = 0
    content.Parent = main
    MainFrame.Content = content

    -- Перетаскивание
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

    -- Статус-бар
    local sb = Instance.new("Frame")
    sb.Name = "StatusBar"
    sb.Size = UDim2.new(1, -16, 0, 24)
    sb.Position = UDim2.new(0, 8, 1, -28)
    sb.BackgroundColor3 = COL.BG2
    sb.BorderSizePixel = 0
    sb.Parent = main
    makeCorner(sb, 6)

    local function addSB(name, posX, width)
        local l = Instance.new("TextLabel")
        l.Name = name
        l.Size = UDim2.new(0, width, 1, 0)
        l.Position = UDim2.new(0, posX, 0, 0)
        l.BackgroundTransparency = 1
        l.Text = name .. ": ?"
        l.TextColor3 = COL.MUTED
        l.Font = Enum.Font.Gotham
        l.TextSize = 11
        l.TextXAlignment = Enum.TextXAlignment.Left
        l.Parent = sb
        return l
    end
    sb.Health = addSB("HP", 8, 110)
    sb.Level = addSB("Lvl", 122, 70)
    sb.Beli = addSB("Beli", 196, 100)
    sb.Frag = addSB("Frag", 300, 90)
    sb.FPS = addSB("FPS", 394, 60)

    -- Вкладки
    local farmPage = makeTab("Farm")
    local combatPage = makeTab("Combat")
    local fruitPage = makeTab("Fruit")
    local tpPage = makeTab("TP")
    local miscPage = makeTab("Misc")
    local visualPage = makeTab("Visual")
    local serverPage = makeTab("Server")

    -- Заполнение Farm
    makeSection(farmPage, "Автофарм и прокачка")
    makeToggle(farmPage, "Auto Farm (обход точек)", "AutoFarm")
    makeToggle(farmPage, "Auto Level (прокачка)", "AutoLevel")
    makeToggle(farmPage, "Auto Quest (автоквест)", "AutoQuest")
    makeToggle(farmPage, "Auto Bounty (охота)", "AutoBounty")
    makeToggle(farmPage, "Boss Farm (боссы)", "BossFarm")
    makeToggle(farmPage, "Auto Collect (сбор)", "AutoCollect")
    makeToggle(farmPage, "Auto Chest (сундуки)", "AutoChest")
    makeToggle(farmPage, "Auto Flower (цветы)", "AutoFlower")
    makeSlider(farmPage, "Farm Range", "Range", 50, 600, 10)
    makeSlider(farmPage, "Attack Delay", "Delay", 0.04, 0.50, 0.02)

    -- Заполнение Combat
    makeSection(combatPage, "Боевые модули")
    makeToggle(combatPage, "Fast Attack (быстрый удар)", "FastAttack")
    makeToggle(combatPage, "Kill Aura (аура)", "KillAura")
    makeToggle(combatPage, "Auto Buso Haki", "AutoHaki")
    makeToggle(combatPage, "Auto Ken Haki", "AutoKen")
    makeToggle(combatPage, "Auto Raid (рейды)", "AutoRaid")
    makeToggle(combatPage, "Sea Events (морские ивенты)", "SeaEvents")
    makeToggle(combatPage, "Auto Skill (навыки)", "AutoSkill")
    makeToggle(combatPage, "Auto Awaken (пробуждение)", "AutoAwaken")

    -- Заполнение Fruit
    makeSection(fruitPage, "Фрукты и магнит")
    makeToggle(fruitPage, "Fruit Sniper (кража)", "FruitSniper")
    makeToggle(fruitPage, "Magnet (магнит)", "Magnet")
    makeToggle(fruitPage, "Auto Pearl (жемчуг)", "AutoPearl")
    makeSlider(fruitPage, "Fruit Range", "FruitRange", 100, 3000, 50)

    -- Заполнение TP
    makeSection(tpPage, "Быстрые телепорты")
    for _, t in ipairs(Teleports) do
        makeButton(tpPage, t.Name .. " [Море " .. tostring(t.Sea) .. "]", nil, nil, function()
            teleportTo(t.Pos)
            notify("Teleport", t.Name, COL.BLUE)
        end)
    end

    -- Заполнение Misc
    makeSection(miscPage, "Движение и защита")
    makeToggle(miscPage, "Fly (полёт)", "Fly", function(state)
        if FlyConn then FlyConn:Disconnect() FlyConn = nil end
        if state then
            FlyConn = RunService.Heartbeat:Connect(function()
                local c = getChar()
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
            local hrp = getHRP()
            if hrp then hrp.Velocity = Vector3.new(0, 0, 0) end
        end
    end)
    makeToggle(miscPage, "Noclip (проход сквозь)", "Noclip")
    makeToggle(miscPage, "No Clip Water (вода)", "NoClipWater")
    makeToggle(miscPage, "Inf Jump (беск. прыжок)", "InfJump")
    makeToggle(miscPage, "Anti AFK (анти-вылет)", "AntiAFK")
    makeToggle(miscPage, "Auto Equip (экип)", "AutoEquip")
    makeToggle(miscPage, "Safe Zone (безопасно)", "SafeZone")
    makeSlider(miscPage, "Walk Speed", "WalkSpeed", 16, 300, 4)
    makeSlider(miscPage, "Jump Power", "JumpPower", 50, 400, 10)
    makeSlider(miscPage, "Fly Speed", "FlySpeed", 30, 250, 5)
    makeButton(miscPage, "FULL EXIT (полный выход)", nil, COL.RED, fullShutdown)

    -- Заполнение Visual
    makeSection(visualPage, "ESP и визуал")
    makeToggle(visualPage, "ESP Enemies & Bosses", "ESP")
    makeToggle(visualPage, "ESP Fruits", "ESPFruits")
    makeToggle(visualPage, "ESP Boss", "ESPBoss")
    makeToggle(visualPage, "ESP Players", "ESPPlayers")
    makeToggle(visualPage, "Hitbox (хитбокс)", "Hitbox")
    makeToggle(visualPage, "Spin (спин)", "Spin")

    -- Заполнение Server
    makeSection(serverPage, "Сервер и прочее")
    makeToggle(serverPage, "Auto Fish (рыбалка)", "AutoFish")
    makeToggle(serverPage, "Auto Trade (обмен)", "AutoTrade")
    makeToggle(serverPage, "Auto Sell (продажа)", "AutoSell")

    -- Выбор первой вкладки
    CurrentTab = "Farm"
    for n, p in pairs(Pages) do
        p.Visible = (n == "Farm")
    end
    for n, b in pairs(TabButtons) do
        b.BackgroundColor3 = (n == "Farm") and COL.PURPLE or COL.BG
    end

    StatusConn = RunService.Heartbeat:Connect(function()
        FrameCount = FrameCount + 1
        if tick() - FPSClock >= 1 then
            FPS = FrameCount
            FrameCount = 0
            FPSClock = tick()
            updateStatusBar()
        end
    end)

    log("GUI OK")
end

-- Запуск GUI
local okGui, errGui = pcall(buildGUI)
if not okGui then
    log("GUI ERROR: " .. tostring(errGui))
end

-- Обработка Idled
lp.Idled:Connect(function()
    if S.AntiAFK then
        pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new(0, 0))
        end)
    end
end)

-- Клавиши управления
UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.Insert then
        Hidden = not Hidden
        if MainFrame then
            MainFrame.Visible = not Hidden
        end
    end
    if input.KeyCode == Enum.KeyCode.F1 then
        S.AutoFarm = not S.AutoFarm
        notify("AutoFarm", S.AutoFarm and "ON" or "OFF", S.AutoFarm and COL.GREEN or COL.RED)
    end
    if input.KeyCode == Enum.KeyCode.F2 then
        S.FastAttack = not S.FastAttack
        notify("FastAttack", S.FastAttack and "ON" or "OFF", S.FastAttack and COL.GREEN or COL.RED)
    end
    if input.KeyCode == Enum.KeyCode.F3 then
        S.ESP = not S.ESP
        notify("ESP", S.ESP and "ON" or "OFF", S.ESP and COL.GREEN or COL.RED)
    end
    if input.KeyCode == Enum.KeyCode.F4 then
        S.Fly = not S.Fly
        notify("Fly", S.Fly and "ON" or "OFF", S.Fly and COL.GREEN or COL.RED)
    end
    if input.KeyCode == Enum.KeyCode.F5 then
        S.Noclip = not S.Noclip
        notify("Noclip", S.Noclip and "ON" or "OFF", S.Noclip and COL.GREEN or COL.RED)
    end
end)

-- Цикл WalkSpeed и JumpPower
task.spawn(function()
    while Running do
        pcall(function()
            local hum = getHum()
            if hum then
                if hum.WalkSpeed ~= S.WalkSpeed then hum.WalkSpeed = S.WalkSpeed end
                if hum.JumpPower ~= S.JumpPower then hum.JumpPower = S.JumpPower end
            end
        end)
        task.wait(0.3)
    end
end)

-- Цикл Noclip
task.spawn(function()
    while Running do
        pcall(function()
            if S.Noclip then
                local c = getChar()
                if c then
                    for _, v in ipairs(c:GetDescendants()) do
                        if v:IsA("BasePart") then
                            v.CanCollide = false
                        end
                    end
                end
            end
        end)
        task.wait(0.12)
    end
end)

-- Цикл NoClipWater
task.spawn(function()
    while Running do
        pcall(function()
            if S.NoClipWater then
                local hrp = getHRP()
                if hrp then
                    local ray = Ray.new(hrp.Position, Vector3.new(0, -50, 0))
                    local hit, pos = Workspace:FindPartOnRay(ray, getChar())
                    if hit and hit.Name == "Water" then
                        hrp.CFrame = hrp.CFrame + Vector3.new(0, 2, 0)
                    end
                end
            end
        end)
        task.wait(0.2)
    end
end)

-- Цикл Infinite Jump
task.spawn(function()
    while Running do
        pcall(function()
            if S.InfJump then
                local hum = getHum()
                if hum then
                    hum:ChangeState(Enum.HumanoidStateType.Jumping)
                end
            end
        end)
        task.wait(0.15)
    end
end)

-- Цикл Auto Haki
task.spawn(function()
    while Running do
        pcall(function()
            if S.AutoHaki then toggleBuso() end
            if S.AutoKen then toggleKen() end
        end)
        task.wait(1.5)
    end
end)

-- Цикл Auto Farm / Level / Bounty / Boss
task.spawn(function()
    while Running do
        pcall(function()
            if S.AutoFarm or S.AutoLevel or S.AutoBounty or S.BossFarm then
                local hrp = getHRP()
                if hrp then
                    local target = nil
                    if S.BossFarm then
                        target = findNearestBoss(S.Range)
                    elseif S.AutoBounty then
                        target = findNearestEnemy(S.Range, function(e, hum)
                            local plr = Players:GetPlayerFromCharacter(e)
                            return plr ~= nil and plr ~= lp
                        end)
                    else
                        target = findNearestEnemy(S.Range)
                    end
                    if target then
                        local root = target:FindFirstChild("HumanoidRootPart")
                        if root then
                            if S.AutoEquip then equipBestTool() end
                            teleportToPart(root, Vector3.new(0, 4, 0))
                            task.wait(0.04)
                            performAttack()
                        end
                    elseif S.AutoFarm or S.AutoLevel then
                        local pts = FarmPoints1
                        if FarmIndex > #pts then FarmIndex = 1 end
                        local p = pts[FarmIndex]
                        teleportTo(p)
                        FarmIndex = FarmIndex + 1
                        task.wait(0.25)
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
                local hrp = getHRP()
                if hrp then
                    if S.AutoEquip then equipBestTool() end
                    performAttack()
                end
            end
        end)
        task.wait(S.AttackCooldown)
    end
end)

-- Цикл Kill Aura
task.spawn(function()
    while Running do
        pcall(function()
            if S.KillAura then
                local hrp = getHRP()
                if hrp then
                    local en = Workspace:FindFirstChild("Enemies")
                    if en then
                        for _, e in ipairs(en:GetChildren()) do
                            local hum = e:FindFirstChildOfClass("Humanoid")
                            local root = e:FindFirstChild("HumanoidRootPart")
                            if hum and root and hum.Health > 0 then
                                local d = (hrp.Position - root.Position).Magnitude
                                if d <= S.Range then
                                    performAttack()
                                    break
                                end
                            end
                        end
                    end
                end
            end
        end)
        task.wait(0.08)
    end
end)

-- Цикл Fruit Sniper / Magnet
task.spawn(function()
    while Running do
        pcall(function()
            if S.FruitSniper or S.Magnet then
                local hrp = getHRP()
                if hrp then
                    local fruit, dist = findNearestFruit(S.FruitRange)
                    if fruit then
                        local h = fruit:FindFirstChild("Handle")
                        if h then
                            if S.FruitSniper then
                                teleportTo(h.Position)
                                task.wait(0.08)
                            end
                            local pr = h:FindFirstChildWhichIsA("ProximityPrompt", true)
                            if not pr then
                                pr = fruit:FindFirstChildWhichIsA("ProximityPrompt", true)
                            end
                            if pr then firePrompt(pr) end
                            task.wait(0.2)
                        end
                    end
                end
            end
        end)
        task.wait(0.35)
    end
end)

-- Цикл Auto Quest
task.spawn(function()
    while Running do
        pcall(function()
            if S.AutoQuest then
                local npc = findQuestNPC()
                if npc then
                    local root = npc:FindFirstChild("HumanoidRootPart")
                    local pr = npc:FindFirstChildWhichIsA("ProximityPrompt", true)
                    if root and pr then
                        teleportTo(root.Position + Vector3.new(0, 3, 0))
                        task.wait(0.08)
                        firePrompt(pr)
                        task.wait(0.25)
                    end
                end
            end
        end)
        task.wait(2.5)
    end
end)

-- Цикл Sea Events
task.spawn(function()
    while Running do
        pcall(function()
            if S.SeaEvents then
                local b = findSeaBeast()
                if b then
                    local root = b:FindFirstChild("HumanoidRootPart")
                    if root then
                        teleportToPart(root, Vector3.new(0, 8, 0))
                        performAttack()
                    end
                end
            end
        end)
        task.wait(0.4)
    end
end)

-- Цикл Auto Raid
task.spawn(function()
    while Running do
        pcall(function()
            if S.AutoRaid then
                local r, pr = findRaid()
                if r and pr then
                    firePrompt(pr)
                    task.wait(0.4)
                end
            end
        end)
        task.wait(2.5)
    end
end)

-- Цикл Auto Collect / Chest / Flower
task.spawn(function()
    while Running do
        pcall(function()
            if S.AutoCollect or S.AutoChest or S.AutoFlower then
                local hrp = getHRP()
                if hrp then
                    local container = Workspace:FindFirstChild("Collectables")
                    if not container then container = Workspace:FindFirstChild("Chests") end
                    if container then
                        for _, c in ipairs(container:GetChildren()) do
                            local part = c:FindFirstChild("Handle") or c:FindFirstChildWhichIsA("BasePart", true)
                            if part then
                                local d = (hrp.Position - part.Position).Magnitude
                                if d <= 400 then
                                    if S.AutoCollect then
                                        teleportTo(part.Position)
                                        task.wait(0.08)
                                    end
                                    local pr = part:FindFirstChildWhichIsA("ProximityPrompt", true)
                                    if pr then firePrompt(pr) end
                                    task.wait(0.15)
                                    break
                                end
                            end
                        end
                    end
                end
            end
        end)
        task.wait(0.5)
    end
end)

-- Цикл Hitbox
task.spawn(function()
    while Running do
        pcall(function()
            if S.Hitbox then
                local c = getChar()
                if c then
                    local hrp = c:FindFirstChild("HumanoidRootPart")
                    if hrp then
                        hrp.Size = Vector3.new(25, 25, 25)
                    end
                end
            else
                local c = getChar()
                if c then
                    local hrp = c:FindFirstChild("HumanoidRootPart")
                    if hrp then
                        if hrp.Size ~= Vector3.new(2, 2, 1) then
                            hrp.Size = Vector3.new(2, 2, 1)
                        end
                    end
                end
            end
        end)
        task.wait(0.5)
    end
end)

-- Цикл Spin
task.spawn(function()
    while Running do
        pcall(function()
            if S.Spin then
                local hrp = getHRP()
                if hrp then
                    hrp.CFrame = hrp.CFrame * CFrame.Angles(0, math.rad(10), 0)
                end
            end
        end)
        task.wait(0.05)
    end
end)

-- Цикл ESP (враги, боссы, фрукты, игроки)
task.spawn(function()
    while Running do
        pcall(function()
            for _, b in pairs(ESPObjects) do
                if b and b.Parent then b:Destroy() end
            end
            ESPObjects = {}
            local hrp = getHRP()
            if S.ESP or S.ESPBoss then
                local en = Workspace:FindFirstChild("Enemies")
                if en then
                    for _, e in ipairs(en:GetChildren()) do
                        local root = e:FindFirstChild("HumanoidRootPart")
                        local hum = e:FindFirstChildOfClass("Humanoid")
                        if root and hum then
                            local show = false
                            if S.ESP then show = true end
                            if S.ESPBoss and isBossName(e.Name) then show = true end
                            if show then
                                local bg = Instance.new("BillboardGui")
                                bg.Adornee = root
                                bg.Size = UDim2.new(0, 125, 0, 28)
                                bg.StudsOffset = Vector3.new(0, 3, 0)
                                bg.AlwaysOnTop = true
                                bg.Parent = root
                                local dist = hrp and math.floor((hrp.Position - root.Position).Magnitude) or 0
                                local lbl = Instance.new("TextLabel")
                                lbl.Size = UDim2.new(1, 0, 1, 0)
                                lbl.BackgroundTransparency = 1
                                lbl.Text = e.Name .. " [" .. math.floor(hum.Health) .. "] " .. dist .. "m"
                                lbl.TextColor3 = isBossName(e.Name) and COL.YELLOW or COL.RED
                                lbl.TextStrokeTransparency = 0
                                lbl.Font = Enum.Font.GothamBold
                                lbl.TextSize = 11
                                lbl.Parent = bg
                                table.insert(ESPObjects, bg)
                            end
                        end
                    end
                end
            end
            if S.ESPFruits then
                local fruits = Workspace:FindFirstChild("Fruits")
                if fruits then
                    for _, f in ipairs(fruits:GetChildren()) do
                        local h = f:FindFirstChild("Handle")
                        if h then
                            local bg = Instance.new("BillboardGui")
                            bg.Adornee = h
                            bg.Size = UDim2.new(0, 130, 0, 26)
                            bg.StudsOffset = Vector3.new(0, 2, 0)
                            bg.AlwaysOnTop = true
                            bg.Parent = h
                            local dist = hrp and math.floor((hrp.Position - h.Position).Magnitude) or 0
                            local lbl = Instance.new("TextLabel")
                            lbl.Size = UDim2.new(1, 0, 1, 0)
                            lbl.BackgroundTransparency = 1
                            lbl.Text = f.Name .. " " .. dist .. "m"
                            lbl.TextColor3 = Color3.fromRGB(255, 220, 0)
                            lbl.TextStrokeTransparency = 0
                            lbl.Font = Enum.Font.GothamBold
                            lbl.TextSize = 11
                            lbl.Parent = bg
                            table.insert(ESPObjects, bg)
                        end
                    end
                end
            end
            if S.ESPPlayers then
                for _, p in ipairs(Players:GetPlayers()) do
                    if p ~= lp and p.Character then
                        local root = p.Character:FindFirstChild("HumanoidRootPart")
                        if root then
                            local bg = Instance.new("BillboardGui")
                            bg.Adornee = root
                            bg.Size = UDim2.new(0, 120, 0, 26)
                            bg.StudsOffset = Vector3.new(0, 3, 0)
                            bg.AlwaysOnTop = true
                            bg.Parent = root
                            local dist = hrp and math.floor((hrp.Position - root.Position).Magnitude) or 0
                            local lbl = Instance.new("TextLabel")
                            lbl.Size = UDim2.new(1, 0, 1, 0)
                            lbl.BackgroundTransparency = 1
                            lbl.Text = p.Name .. " " .. dist .. "m"
                            lbl.TextColor3 = COL.GREEN
                            lbl.TextStrokeTransparency = 0
                            lbl.Font = Enum.Font.GothamBold
                            lbl.TextSize = 11
                            lbl.Parent = bg
                            table.insert(ESPObjects, bg)
                        end
                    end
                end
            end
        end)
        task.wait(0.8)
    end
end)

-- Цикл Auto Skill / Awaken
task.spawn(function()
    while Running do
        pcall(function()
            if S.AutoSkill or S.AutoAwaken then
                local c = getChar()
                if c then
                    local tool = getTool()
                    if tool then
                        if S.AutoSkill then
                            pcall(function() tool:Activate() end)
                        end
                    end
                end
            end
        end)
        task.wait(0.12)
    end
end)

-- Цикл Auto Fish
task.spawn(function()
    while Running do
        pcall(function()
            if S.AutoFish then
                local hrp = getHRP()
                if hrp then
                    local rod = lp.Backpack:FindFirstChild("Rod") or lp.Backpack:FindFirstChild("FishingRod")
                    if rod then
                        local hum = getHum()
                        if hum then hum:EquipTool(rod) end
                        task.wait(0.2)
                        performAttack()
                    end
                end
            end
        end)
        task.wait(1.5)
    end
end)

-- Цикл Auto Trade
task.spawn(function()
    while Running do
        pcall(function()
            if S.AutoTrade then
                invokeComm({"Trade"})
            end
        end)
        task.wait(5)
    end
end)

-- Цикл Auto Sell
task.spawn(function()
    while Running do
        pcall(function()
            if S.AutoSell then
                invokeComm({"Sell"})
            end
        end)
        task.wait(5)
    end
end)

-- Цикл Safe Zone
task.spawn(function()
    while Running do
        pcall(function()
            if S.SafeZone then
                local hum = getHum()
                if hum then
                    hum.WalkSpeed = 16
                end
            end
        end)
        task.wait(0.5)
    end
end)

-- Цикл обновления квестов
task.spawn(function()
    while Running do
        pcall(function()
            if S.AutoQuest and tick() - LastQuest > 3 then
                LastQuest = tick()
                invokeComm({"Quest"})
            end
        end)
        task.wait(1)
    end
end)

-- Загрузка сохранений
task.spawn(function()
    pcall(function()
        if readfile and isfile then
            if isfile("bloxhub4.json") then
                local data = HttpService:JSONDecode(readfile("bloxhub4.json"))
                for k, v in pairs(data) do
                    if S[k] ~= nil then
                        S[k] = v
                    end
                end
                log("settings loaded")
            end
        end
    end)
end)

-- Сохранение при выходе
task.spawn(function()
    while Running do
        pcall(function()
            if writefile then
                local data = {}
                for k, v in pairs(S) do
                    if type(v) == "boolean" or type(v) == "number" or type(v) == "string" then
                        data[k] = v
                    end
                end
                writefile("bloxhub4.json", HttpService:JSONEncode(data))
            end
        end)
        task.wait(10)
    end
end)

-- Финальный лог
log("loaded — v4.0 full 1600 lines")
