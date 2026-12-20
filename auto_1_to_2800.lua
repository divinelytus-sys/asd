--====================================================================
-- Auto 1 -> 2800 (Headless / Zero-UI)
-- Basado en Quantum Hub (quantum.lua) + Banana Cat (Banana premium no key .lua.txt)
-- Detecta Team, Sea, Nivel, Estilo, Frutas, Raids y Misiones solo + toggle Dragon Breath.
--====================================================================

getgenv().Auto1To2800Token = (getgenv().Auto1To2800Token or 0) + 1
local MY_TOKEN = getgenv().Auto1To2800Token
local function IsActive()
    return getgenv().Auto1To2800Token == MY_TOKEN
end

if getgenv().DragonBreathEnabled == nil then
    getgenv().DragonBreathEnabled = true
end
local function IsDragonBreathEnabled()
    return getgenv().DragonBreathEnabled == true
end

repeat task.wait() until game:IsLoaded() and game.Players.LocalPlayer:FindFirstChild("DataLoaded")

local Players           = game:GetService("Players")
local LocalPlayer       = Players.LocalPlayer
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService        = game:GetService("RunService")
local Workspace         = game:GetService("Workspace")
local TweenService      = game:GetService("TweenService")
local VirtualUser       = game:GetService("VirtualUser")
local CollectionService = game:GetService("CollectionService")

-- Auto-seleccion de equipo (siempre Marines, con fallback SetTeam si no existe firesignal)
getgenv().Team = "Marines"
if LocalPlayer.PlayerGui:FindFirstChild("Main (minimal)") then
    local started = tick()
    pcall(function()
        ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("CommF_"):InvokeServer("SetTeam", "Marines")
    end)
    local minGui = LocalPlayer.PlayerGui:FindFirstChild("Main (minimal)")
    if minGui then
        local container = minGui:FindFirstChild("ChooseTeam") and minGui.ChooseTeam:FindFirstChild("Container")
        local teamFrame = container and container:FindFirstChild("Marines")
        local teamBtn = teamFrame and teamFrame:FindFirstChild("Frame") and teamFrame.Frame:FindFirstChild("TextButton")
        if teamBtn and firesignal then
            repeat
                task.wait(0.2)
                pcall(function() firesignal(teamBtn.Activated) end)
            until not LocalPlayer.PlayerGui:FindFirstChild("Main (minimal)") or (tick() - started > 6)
        end
    end
end

repeat task.wait() until LocalPlayer.PlayerGui:FindFirstChild("Main")
repeat task.wait() until LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")

local CommF_ = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("CommF_")
local CommE_ = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("CommE")

-- Configuracion interna automatica
local TweenSpeedMin   = 150
local TweenSpeedMax   = 180
local TweenSpeed      = 165   -- vuelo recto siempre entre 150 y 180 studs/s
local PosY            = 18    -- altura sobre el mob (Quantum: 18, limitado a 5-25)
local BringRadius     = 250   -- radio de bring (Quantum: 250)
local FastAttackDelay = 0
local MAX_LEVEL       = 2800

--====================================================================
-- 0. FAST FLAGS Y OPTIMIZACION DE RENDIMIENTO
--====================================================================
task.spawn(function()
    pcall(function()
        settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
    end)
    pcall(function()
        local lighting = game:GetService("Lighting")
        lighting.GlobalShadows = false
        lighting.FogEnd = 9e9
        for _, v in ipairs(lighting:GetChildren()) do
            if v:IsA("PostEffect") or v:IsA("BloomEffect") or v:IsA("BlurEffect")
               or v:IsA("SunRaysEffect") or v:IsA("ColorCorrectionEffect") or v:IsA("DepthOfFieldEffect") then
                v.Enabled = false
            end
        end
    end)
    pcall(function()
        local terrain = Workspace:FindFirstChildOfClass("Terrain")
        if terrain then
            terrain.WaterWaveSize = 0
            terrain.WaterWaveSpeed = 0
            terrain.WaterReflectance = 0
            terrain.WaterTransparency = 0
        end
    end)
end)

--====================================================================
-- 0.1 GRAFICOS AL MINIMO (sin texturas, materiales planos, sin particulas/sombras/ropa)
--====================================================================
local LOW_GFX    = true    -- false = desactiva todo este bloque
local DISABLE_3D = false   -- true = NO dibuja el mundo 3D (pantalla negra, maximo FPS; el panel sigue visible)

local KILL_CLASSES = { Decal = true, Texture = true, SurfaceAppearance = true,
    Shirt = true, Pants = true, ShirtGraphic = true, Accessory = true }
local OFF_CLASSES  = { ParticleEmitter = true, Trail = true, Beam = true, Smoke = true,
    Fire = true, Sparkles = true, PointLight = true, SpotLight = true, SurfaceLight = true }

local function LowGfx(v)
    pcall(function()
        if KILL_CLASSES[v.ClassName] then
            v:Destroy()
        elseif OFF_CLASSES[v.ClassName] then
            v.Enabled = false
        elseif v:IsA("Explosion") then
            v.Visible = false
        elseif v:IsA("BasePart") and not v:IsA("Terrain") then
            v.Material = Enum.Material.SmoothPlastic
            v.Reflectance = 0
            v.CastShadow = false
            if v:IsA("MeshPart") then v.TextureID = "" end
        end
    end)
end

if LOW_GFX then
    task.spawn(function()
        local lighting = game:GetService("Lighting")
        pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end)
        pcall(function() settings().Rendering.MeshPartDetailLevel = Enum.MeshPartDetailLevel.Level04 end)
        pcall(function() sethiddenproperty(lighting, "Technology", Enum.Technology.Legacy) end)
        pcall(function()
            lighting.GlobalShadows = false
            lighting.FogEnd = 9e9
            lighting.Brightness = 1
            lighting.EnvironmentDiffuseScale = 0
            lighting.EnvironmentSpecularScale = 0
        end)
        pcall(function()
            local terrain = Workspace:FindFirstChildOfClass("Terrain")
            if terrain then
                terrain.WaterWaveSize, terrain.WaterWaveSpeed = 0, 0
                terrain.WaterReflectance, terrain.WaterTransparency = 0, 0
                pcall(function() sethiddenproperty(terrain, "Decoration", false) end)
            end
        end)
        for _, v in ipairs(lighting:GetChildren()) do
            pcall(function()
                if v:IsA("PostEffect") then v.Enabled = false
                elseif v:IsA("Atmosphere") then v.Density = 0; v.Haze = 0
                elseif v:IsA("Clouds") then v.Enabled = false end
            end)
        end

        local n = 0
        for _, v in ipairs(Workspace:GetDescendants()) do
            LowGfx(v)
            n += 1
            if n % 400 == 0 then task.wait() end
        end
        Workspace.DescendantAdded:Connect(LowGfx)

        if DISABLE_3D then
            pcall(function() RunService:Set3dRenderingEnabled(false) end)
        end
    end)
end

--====================================================================
-- 0.5 PANEL SUPERIOR EXPANDIBLE + BOTON ROJO DRAGON BREATH
--====================================================================
local CurrentStatusText = "Iniciando automatizacion..."
local UnlockedSoru  = false
local UnlockedGeppo = false

getgenv().StatusLog = {}

local ERR_FILE = "Auto2800_Errores_" .. string.gsub(LocalPlayer.Name, "[^%w_%-]", "_") .. ".txt"
local function LogError(msg)
    pcall(function()
        if not writefile then return end
        local line = os.date("%Y-%m-%d %H:%M:%S") .. " | " .. tostring(msg) .. "\n"
        if appendfile and isfile and isfile(ERR_FILE) then
            appendfile(ERR_FILE, line)
        else
            writefile(ERR_FILE, line)
        end
    end)
end

local function SetStatus(txt)
    txt = tostring(txt)
    CurrentStatusText = txt
    if string.sub(txt, 1, 3) == "ERR" then LogError(txt) end
    local log = getgenv().StatusLog
    if log[#log] and log[#log].text == txt then return end
    table.insert(log, { time = os.date("%H:%M:%S"), text = txt })
    if #log > 14 then table.remove(log, 1) end
end

local function HasDoubleXP()
    local ok, res = pcall(function()
        local gui = LocalPlayer:FindFirstChild("PlayerGui")
        local main = gui and gui:FindFirstChild("Main")
        local expBoost = main and (main:FindFirstChild("DoubleXP") or main:FindFirstChild("ExpBoost"))
        if expBoost and expBoost.Visible then
            return true
        end
        local data = LocalPlayer:FindFirstChild("Data")
        local d = data and data:FindFirstChild("DoubleXP")
        if d and tonumber(d.Value) and tonumber(d.Value) > 0 then
            return true
        end
        return false
    end)
    return ok and res
end

task.spawn(function()
  local uiOk, uiErr = pcall(function()
    local parentGui = nil
    pcall(function()
        parentGui = (gethui and gethui()) or game:GetService("CoreGui")
    end)
    if not parentGui then
        parentGui = LocalPlayer:WaitForChild("PlayerGui")
    end

    local old = parentGui:FindFirstChild("Auto2800TopBar")
    if old then old:Destroy() end

    local CARD_W      = 480
    local COLLAPSED_H = 72
    local PANEL_H     = 270
    local BTN_W       = 78
    local BTN_GAP     = 6
    local expanded    = false

    local C_HEAD = "rgb(90,200,255)"
    local C_OK   = "rgb(120,255,180)"
    local C_NOW  = "rgb(255,215,100)"
    local C_DIM  = "rgb(150,155,175)"
    local C_TXT  = "rgb(225,228,242)"

    local function esc(s)
        s = tostring(s)
        s = s:gsub("&", "&amp;")
        s = s:gsub("<", "&lt;")
        s = s:gsub(">", "&gt;")
        return s
    end
    local function col(c, s) return '<font color="' .. c .. '">' .. s .. '</font>' end
    local function head(t) return '<font color="' .. C_HEAD .. '"><b>' .. t .. '</b></font>' end
    local function fmt(n)
        local s = tostring(math.floor(tonumber(n) or 0))
        local r = s:reverse():gsub("(%d%d%d)", "%1,"):reverse()
        r = r:gsub("^,", "")
        return r
    end
    local function fmtTime(sec)
        sec = math.max(0, math.floor(sec))
        return string.format("%02d:%02d:%02d", math.floor(sec / 3600), math.floor(sec % 3600 / 60), sec % 60)
    end
    local function HasItem(name)
        local char = LocalPlayer.Character
        return ((char and char:FindFirstChild(name)) or LocalPlayer.Backpack:FindFirstChild(name)) and true or false
    end

    local function BuildBody()
        local data = LocalPlayer:FindFirstChild("Data")
        if not data then return "" end
        local lv    = data.Level.Value
        local beli  = data.Beli.Value
        local frags = data.Fragments.Value
        local sea   = Third_Sea and 3 or (Second_Sea and 2 or 1)
        local hasDragon = HasItem("Dragon Breath") or HasItem("Dragon Claw")
        local char = LocalPlayer.Character

        local out = {}
        local function add(s) table.insert(out, s) end

        add(head("▶ AHORA"))
        add(col(C_TXT, esc(CurrentStatusText)))
        if getgenv().LastQuestTitle then
            add(col(C_DIM, "Mision: ") .. col(C_TXT, esc(getgenv().LastQuestTitle)))
        end
        if Ms then
            add(col(C_DIM, "Objetivo: ") .. col(C_TXT, esc(Ms) .. "  (" .. esc(NameQuest) .. ")"))
        end
        if getgenv().UpcomingQuests and getgenv().UpcomingQuests ~= "" then
            add(col(C_DIM, "Siguientes: ") .. col(C_TXT, esc(getgenv().UpcomingQuests)))
        end
        add("")

        add(head("PLAN HASTA LV " .. MAX_LEVEL))
        local steps = {
            { "Sea 1: farmear hasta Lv 700",                                   sea > 1 or lv >= 700 },
            { "Sea 1: Detective, llave, Ice Admiral y viajar a Sea 2",          sea > 1 },
            { "Sea 2: farmear hasta Lv 1200",                                   sea > 2 or lv >= 1200 },
            { "Sea 2: Flame Raid (1500 frags) y comprar Dragon Breath",         sea > 2 or hasDragon },
            { "Sea 2: subir a Lv 1500",                                         sea > 2 or lv >= 1500 },
            { "Sea 2: Bartilo, Trevor (fruta $1M+), Don Swan, rip_indra y Sea 3", sea > 2 },
            { "Sea 3: farmear hasta Lv " .. MAX_LEVEL,                          lv >= MAX_LEVEL },
        }
        local currentMarked = false
        for _, st in ipairs(steps) do
            if st[2] then
                add(col(C_OK, "✔ " .. esc(st[1])))
            elseif not currentMarked then
                currentMarked = true
                add(col(C_NOW, "▶ " .. esc(st[1])))
            else
                add(col(C_DIM, "○ " .. esc(st[1])))
            end
        end
        add("")

        add(head("🍎 FRUTAS"))
        local last = getgenv().LastFruitRollTime or 0
        local wait = getgenv().FruitRollWait or 7200
        add(col(C_DIM, "Ultimo roll: ") .. col(C_TXT, last > 0 and os.date("%Y-%m-%d %H:%M:%S", last) or "ninguno"))
        if lv < 50 then
            add(col(C_DIM, "Proximo roll: ") .. col(C_TXT, "requiere Lv 50"))
        else
            local remaining = wait - (os.time() - last)
            if remaining > 0 then
                add(col(C_DIM, "Proximo roll: ") .. col(C_TXT, os.date("%H:%M:%S", last + wait) .. "  (en " .. fmtTime(remaining) .. ")"))
            else
                add(col(C_DIM, "Proximo roll: ") .. col(C_OK, "listo, se hace en cuanto haya dinero"))
            end
        end
        add(col(C_DIM, "Estado roll: ") .. col(C_TXT, esc(getgenv().LastFruitRoll or "-")))
        add(col(C_DIM, "Ultimo guardado: ") .. col(C_TXT, esc(getgenv().LastStore or "-")))
        if getgenv().LastFruitPick then
            add(col(C_DIM, "Ultima recogida: ") .. col(C_TXT, esc(getgenv().LastFruitPick)))
        end
        add(col(C_DIM, "Registro: ") .. col(C_TXT, esc(getgenv().FruitLogFile or "-")))
        add("")

        add(head("ESTILOS DE COMBATE"))
        add(col(C_DIM, "Dragon Breath: ") .. col(IsDragonBreathEnabled() and C_OK or C_NOW, IsDragonBreathEnabled() and "ACTIVADO" or "DESACTIVADO"))
        add(col(C_DIM, "Maestria: ") .. col(C_TXT, esc(getgenv().MeleeProgress or "-")))
        add(col(C_DIM, "Compra: ") .. col(C_TXT, esc(getgenv().MeleeBuyInfo or "-")))
        if getgenv().LastMeleeBuy then
            add(col(C_DIM, "Ultimo intento: ") .. col(C_TXT, esc(getgenv().LastMeleeBuy)))
        end
        add("")

        add(head("PERSONAJE"))
        add(col(C_DIM, "Dinero: ") .. col(C_TXT, "$" .. fmt(beli) .. "   ") .. col(C_DIM, "Fragmentos: ") .. col(C_TXT, fmt(frags)))
        local buso  = char and char:HasTag("Buso")
        local soru  = UnlockedSoru or (char and char:HasTag("Soru"))
        local geppo = UnlockedGeppo or (char and char:HasTag("Geppo"))
        local function mark(ok, label, price)
            return col(ok and C_OK or C_DIM, (ok and "✔ " or "○ ") .. label .. (ok and "" or (" (" .. price .. ")")))
        end
        add(mark(buso, "Buso", "$25k") .. "   " .. mark(soru, "Soru", "$100k") .. "   " .. mark(geppo, "Geppo", "$10k"))
        add(col(lv >= 300 and beli >= 750000 and C_OK or C_DIM, "Observation: Lv 300 + $750,000 (se compra solo)"))
        add(col(C_DIM, "2x EXP: ") .. col(HasDoubleXP() and C_OK or C_TXT, HasDoubleXP() and "activo" or "inactivo"))
        add(col(C_DIM, "Stats: ") .. col(C_TXT, "2 Melee : 1 Defense"))
        add("")

        add(head("HISTORIAL"))
        local log = getgenv().StatusLog or {}
        if #log == 0 then
            add(col(C_DIM, "(vacio)"))
        else
            for i = #log, math.max(1, #log - 9), -1 do
                add(col(C_DIM, log[i].time .. "  ") .. col(C_TXT, esc(log[i].text)))
            end
        end

        return table.concat(out, "\n")
    end

    local sg = Instance.new("ScreenGui")
    sg.Name = "Auto2800TopBar"
    sg.ResetOnSpawn = false
    sg.IgnoreGuiInset = true
    sg.DisplayOrder = 100
    sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    sg.Parent = parentGui

    local card = Instance.new("Frame")
    card.Size = UDim2.new(0, CARD_W, 0, COLLAPSED_H)
    card.Position = UDim2.new(0.5, -CARD_W / 2, 0, 12)
    card.BackgroundColor3 = Color3.fromRGB(16, 18, 28)
    card.BackgroundTransparency = 0.08
    card.BorderSizePixel = 0
    card.ClipsDescendants = true
    card.Parent = sg

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 14)
    corner.Parent = card

    local stroke = Instance.new("UIStroke")
    stroke.Thickness = 2
    stroke.Parent = card

    local strokeGrad = Instance.new("UIGradient")
    strokeGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0.0, Color3.fromRGB(255, 85, 160)),
        ColorSequenceKeypoint.new(0.33, Color3.fromRGB(90, 200, 255)),
        ColorSequenceKeypoint.new(0.66, Color3.fromRGB(120, 255, 180)),
        ColorSequenceKeypoint.new(1.0, Color3.fromRGB(255, 85, 160))
    })
    strokeGrad.Parent = stroke

    -- Boton rojo pequeno pegado a la derecha del UI para Dragon Breath
    local dragonBtn = Instance.new("TextButton")
    dragonBtn.Name = "DragonBreathToggle"
    dragonBtn.Size = UDim2.new(0, BTN_W, 0, 34)
    dragonBtn.Position = UDim2.new(0.5, CARD_W / 2 + BTN_GAP, 0, 12)
    dragonBtn.BackgroundColor3 = Color3.fromRGB(190, 32, 48)
    dragonBtn.BorderSizePixel = 0
    dragonBtn.Font = Enum.Font.GothamBold
    dragonBtn.TextSize = 11
    dragonBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    dragonBtn.ZIndex = 10
    dragonBtn.Parent = sg

    local dragonCorner = Instance.new("UICorner")
    dragonCorner.CornerRadius = UDim.new(0, 10)
    dragonCorner.Parent = dragonBtn

    local dragonStroke = Instance.new("UIStroke")
    dragonStroke.Thickness = 1.5
    dragonStroke.Color = Color3.fromRGB(255, 110, 125)
    dragonStroke.Parent = dragonBtn

    local function RefreshDragonBtn()
        local enabled = IsDragonBreathEnabled()
        dragonBtn.Text = enabled and "DB: ON" or "DB: OFF"
        dragonBtn.BackgroundColor3 = enabled and Color3.fromRGB(195, 32, 48) or Color3.fromRGB(95, 22, 30)
        dragonStroke.Color = enabled and Color3.fromRGB(255, 120, 135) or Color3.fromRGB(145, 55, 65)
    end
    RefreshDragonBtn()

    dragonBtn.Activated:Connect(function()
        getgenv().DragonBreathEnabled = not IsDragonBreathEnabled()
        RefreshDragonBtn()
        SetStatus("Dragon Breath " .. (IsDragonBreathEnabled() and "ACTIVADO" or "DESACTIVADO"))
    end)

    local function newLabel(size, pos, font, textSize, color, align, text)
        local l = Instance.new("TextLabel")
        l.Size = size
        l.Position = pos
        l.BackgroundTransparency = 1
        l.Font = font
        l.TextSize = textSize
        l.TextColor3 = color
        l.TextXAlignment = align
        l.TextTruncate = Enum.TextTruncate.AtEnd
        l.Text = text
        l.Parent = card
        return l
    end

    local titleLabel = newLabel(UDim2.new(1, -222, 0, 20), UDim2.new(0, 12, 0, 6), Enum.Font.GothamBold, 13,
        Color3.fromRGB(255, 255, 255), Enum.TextXAlignment.Left, "SEA 1  •  Lv. 1 / " .. MAX_LEVEL .. " (0.0%)")
    local metaLabel = newLabel(UDim2.new(0, 184, 0, 20), UDim2.new(1, -210, 0, 6), Enum.Font.GothamSemibold, 12,
        Color3.fromRGB(170, 235, 255), Enum.TextXAlignment.Right, "$0  |  0 Frags")
    local arrowLabel = newLabel(UDim2.new(0, 18, 0, 20), UDim2.new(1, -26, 0, 6), Enum.Font.GothamBold, 12,
        Color3.fromRGB(255, 255, 255), Enum.TextXAlignment.Center, "▼")

    local barBg = Instance.new("Frame")
    barBg.Size = UDim2.new(1, -24, 0, 14)
    barBg.Position = UDim2.new(0, 12, 0, 29)
    barBg.BackgroundColor3 = Color3.fromRGB(32, 36, 52)
    barBg.BorderSizePixel = 0
    barBg.ClipsDescendants = true
    barBg.Parent = card

    local barCorner = Instance.new("UICorner")
    barCorner.CornerRadius = UDim.new(1, 0)
    barCorner.Parent = barBg

    local barFill = Instance.new("Frame")
    barFill.Size = UDim2.new(0.02, 0, 1, 0)
    barFill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    barFill.BorderSizePixel = 0
    barFill.Parent = barBg

    local fillCorner = Instance.new("UICorner")
    fillCorner.CornerRadius = UDim.new(1, 0)
    fillCorner.Parent = barFill

    local fillGrad = Instance.new("UIGradient")
    fillGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0.0, Color3.fromRGB(255, 95, 109)),
        ColorSequenceKeypoint.new(0.25, Color3.fromRGB(255, 195, 113)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(72, 239, 175)),
        ColorSequenceKeypoint.new(0.75, Color3.fromRGB(70, 195, 255)),
        ColorSequenceKeypoint.new(1.0, Color3.fromRGB(190, 110, 255))
    })
    fillGrad.Parent = barFill

    local statusLabel = newLabel(UDim2.new(1, -140, 0, 18), UDim2.new(0, 12, 0, 48), Enum.Font.Gotham, 12,
        Color3.fromRGB(220, 225, 240), Enum.TextXAlignment.Left, CurrentStatusText)
    local badgesLabel = newLabel(UDim2.new(0, 120, 0, 18), UDim2.new(1, -132, 0, 48), Enum.Font.GothamBold, 11,
        Color3.fromRGB(255, 215, 100), Enum.TextXAlignment.Right, "")

    local scroll = Instance.new("ScrollingFrame")
    scroll.Position = UDim2.new(0, 12, 0, COLLAPSED_H + 8)
    scroll.Size = UDim2.new(1, -24, 0, PANEL_H - 16)
    scroll.BackgroundTransparency = 1
    scroll.BorderSizePixel = 0
    scroll.ScrollBarThickness = 4
    scroll.ScrollBarImageColor3 = Color3.fromRGB(90, 200, 255)
    scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    scroll.ScrollingDirection = Enum.ScrollingDirection.Y
    scroll.Parent = card

    local bodyLabel = Instance.new("TextLabel")
    bodyLabel.Size = UDim2.new(1, -10, 0, 0)
    bodyLabel.AutomaticSize = Enum.AutomaticSize.Y
    bodyLabel.BackgroundTransparency = 1
    bodyLabel.Font = Enum.Font.Gotham
    bodyLabel.TextSize = 12
    bodyLabel.LineHeight = 1.15
    bodyLabel.RichText = true
    bodyLabel.TextWrapped = true
    bodyLabel.TextXAlignment = Enum.TextXAlignment.Left
    bodyLabel.TextYAlignment = Enum.TextYAlignment.Top
    bodyLabel.TextColor3 = Color3.fromRGB(225, 228, 242)
    bodyLabel.Text = ""
    bodyLabel.Parent = scroll

    local headerBtn = Instance.new("TextButton")
    headerBtn.Size = UDim2.new(1, 0, 0, COLLAPSED_H)
    headerBtn.BackgroundTransparency = 1
    headerBtn.Text = ""
    headerBtn.AutoButtonColor = false
    headerBtn.ZIndex = 5
    headerBtn.Parent = card

    headerBtn.Activated:Connect(function()
        expanded = not expanded
        arrowLabel.Text = expanded and "▲" or "▼"
        if expanded then
            pcall(function() bodyLabel.Text = BuildBody() end)
        end
        TweenService:Create(card, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            Size = UDim2.new(0, CARD_W, 0, expanded and (COLLAPSED_H + PANEL_H) or COLLAPSED_H)
        }):Play()
    end)

    task.spawn(function()
        local rot = 0
        while sg.Parent and IsActive() do
            rot = (rot + 2) % 360
            strokeGrad.Rotation = rot
            fillGrad.Offset = Vector2.new(math.sin(os.clock() * 1.5) * 0.25, 0)
            task.wait(0.03)
        end
    end)

    local n = 0
    while sg.Parent and IsActive() do
        n += 1
        pcall(function()
            RefreshDragonBtn()
            local data = LocalPlayer:FindFirstChild("Data")
            local char = LocalPlayer.Character
            if data then
                local lv = data.Level.Value
                local beli = data.Beli.Value
                local frags = data.Fragments.Value
                local pct = math.clamp(lv / MAX_LEVEL, 0.01, 1)
                local seaName = Third_Sea and "SEA 3" or (Second_Sea and "SEA 2" or "SEA 1")

                titleLabel.Text = string.format("%s  •  Lv. %d / %d (%.1f%%)", seaName, lv, MAX_LEVEL, lv / MAX_LEVEL * 100)
                metaLabel.Text = string.format("$%s  |  %s Frags", fmt(beli), fmt(frags))
                TweenService:Create(barFill, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                    Size = UDim2.new(pct, 0, 1, 0)
                }):Play()

                local tags = {}
                if char then
                    if char:HasTag("Buso") then table.insert(tags, "Buso") end
                    if UnlockedSoru or char:HasTag("Soru") then table.insert(tags, "Soru") end
                    if UnlockedGeppo or char:HasTag("Geppo") then table.insert(tags, "Geppo") end
                end
                if HasDoubleXP() then table.insert(tags, "2xEXP") end
                badgesLabel.Text = table.concat(tags, " • ")
            end
            statusLabel.Text = "⚡ " .. CurrentStatusText
            if expanded and n % 2 == 0 then
                bodyLabel.Text = BuildBody()
            end
        end)
        task.wait(0.25)
    end
  end)
  if not uiOk then LogError('ERR panel: ' .. tostring(uiErr)) end
end)

--====================================================================
-- 1. DETECCION DE SEA (Banana / Quantum PlaceIds)
--====================================================================
First_Sea  = false
Second_Sea = false
Third_Sea  = false

local function DetectSea()
    local pid = game.PlaceId
    if pid == 2753915549 then
        First_Sea, Second_Sea, Third_Sea = true, false, false
        return "first"
    elseif pid == 4442272183 then
        First_Sea, Second_Sea, Third_Sea = false, true, false
        return "second"
    elseif pid == 7449423635 then
        First_Sea, Second_Sea, Third_Sea = false, false, true
        return "third"
    end
    local locs = Workspace:FindFirstChild("_WorldOrigin") and Workspace._WorldOrigin:FindFirstChild("Locations")
    if locs then
        if locs:FindFirstChild("Kingdom of Rose") or locs:FindFirstChild("Forgotten Island") then
            First_Sea, Second_Sea, Third_Sea = false, true, false
            return "second"
        elseif locs:FindFirstChild("Port Town") or locs:FindFirstChild("Floating Turtle") or locs:FindFirstChild("Tiki Outpost") then
            First_Sea, Second_Sea, Third_Sea = false, false, true
            return "third"
        end
    end
    First_Sea, Second_Sea, Third_Sea = true, false, false
    return "first"
end
DetectSea()

--====================================================================
-- 2. CODIGOS AUTOMATICOS (Banana REDEEM_CODES)
--====================================================================
local NON_EXP_CODES = {
    "kittgaming", "Sub2UncleKizaru", "SUB2GAMERROBOT_RESET1", "StatsRefund",
    "Fudd10", "fudd10_v2", "BIGNEWS", "THEGREATESTGAME", "chandler",
    "ADMIN_TROLL", "SEATROLLIN", "24NOADMIN", "NEWTROLL", "SECRET_ADMIN",
    "staffbattle", "NOEXPLOIT", "NOOB2ADMIN", "CODESLIDE", "fruitconcepts",
    "BANEXPLOIT", "NOMOREHACKS", "WildDares", "BossBuild", "GetPranked",
    "EARN_FRUITS", "FIGHT4FRUIT", "TRIPLEABUSE"
}

local EXP_CODES = {
    "Sub2Fer999", "Enyu_is_Pro", "Magicbus", "JCWK", "Starcodeheo",
    "Bluxxy", "BLUXXY", "SUB2GAMERROBOT_EXP1", "Sub2NoobMaster123",
    "Sub2Daigrock", "Axiore", "TantaiGaming", "StrawHatMaine",
    "Sub2OfficialNoobie", "TheGreatAce", "Sub2CaptainMaui",
    "DEVSCOOKING", "LUCKYDAY", "EASTEREXP"
}

local function RedeemCode(code)
    pcall(function()
        local redeem = ReplicatedStorage.Remotes:FindFirstChild("Redeem")
        if redeem then
            redeem:InvokeServer(code)
        else
            CommF_:InvokeServer("EnterCode", code)
        end
    end)
end

task.spawn(function()
    task.wait(2)
    for _, code in ipairs(NON_EXP_CODES) do
        RedeemCode(code)
        task.wait(0.25)
    end
end)

task.spawn(function()
    local half = math.floor(#EXP_CODES / 2)
    local sea2Idx = 1
    local sea3Idx = half + 1
    while IsActive() and task.wait(5) do
        pcall(function()
            DetectSea()
            if First_Sea then return end
            if HasDoubleXP() then return end
            if Second_Sea and sea2Idx <= half then
                RedeemCode(EXP_CODES[sea2Idx])
                sea2Idx += 1
            elseif Third_Sea and sea3Idx <= #EXP_CODES then
                RedeemCode(EXP_CODES[sea3Idx])
                sea3Idx += 1
            end
        end)
    end
end)

--====================================================================
-- 3. UTILIDADES QUANTUM: ANTI-AFK, NOCLIP, TWEEN, BRING, FAST ATTACK
--====================================================================
LocalPlayer.Idled:Connect(function()
    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new())
    end)
end)

RunService.Stepped:Connect(function()
    pcall(function()
        local char = LocalPlayer.Character
        if not char then return end
        for _, v in ipairs(char:GetDescendants()) do
            if v:IsA("BasePart") then
                v.CanCollide = false
            end
        end
    end)
end)

local ActiveTween = nil
local function StopTween()
    if ActiveTween then
        pcall(function() ActiveTween:Cancel() end)
        ActiveTween = nil
    end
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if hrp and hrp:FindFirstChild("BodyClip") then
        hrp.BodyClip:Destroy()
    end
end

local TP_LOG_FILE = "TPLog_" .. string.gsub(LocalPlayer.Name, "[^%w_%-]", "_") .. ".txt"
local TP_LOG_MIN  = 100
local TPStats     = {}

local function TPLog(msg)
    pcall(function()
        if not writefile then return end
        local line = os.date("%H:%M:%S") .. " | " .. tostring(msg) .. "\n"
        if appendfile and isfile and isfile(TP_LOG_FILE) then
            appendfile(TP_LOG_FILE, line)
        else
            writefile(TP_LOG_FILE, line)
        end
    end)
end

local function TPStat(key, dist, secs)
    local s = TPStats[key]
    if not s then
        s = { n = 0, dist = 0, secs = 0, maxSecs = 0 }
        TPStats[key] = s
    end
    s.n += 1
    s.dist += dist
    s.secs += secs
    if secs > s.maxSecs then s.maxSecs = secs end
end

getgenv().TPSummary = function()
    local rows = {}
    for k, s in pairs(TPStats) do table.insert(rows, { k = k, s = s }) end
    table.sort(rows, function(a, b) return a.s.secs > b.s.secs end)
    TPLog("===== RESUMEN (ordenado por tiempo total de viaje) =====")
    for _, r in ipairs(rows) do
        local line = string.format("%s | viajes=%d | dist=%.0f | tiempo=%.1fs | max=%.1fs | prom=%.1fs",
            r.k, r.s.n, r.s.dist, r.s.secs, r.s.maxSecs, r.s.secs / r.s.n)
        print(line)
        TPLog(line)
    end
end

local function V3(v) return string.format("(%.0f,%.0f,%.0f)", v.X, v.Y, v.Z) end

local function TweenTo(targetCFrame)
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hrp then return end
    if hum and hum.Sit then hum.Sit = false end
    if ActiveTween then
        pcall(function() ActiveTween:Cancel() end)
        ActiveTween = nil
    end
    local dist = (hrp.Position - targetCFrame.Position).Magnitude
    if dist < 1 then return end
    if not hrp:FindFirstChild("BodyClip") then
        local bv = Instance.new("BodyVelocity")
        bv.Name = "BodyClip"
        bv.MaxForce = Vector3.new(1e9, 1e9, 1e9)
        bv.Velocity = Vector3.new(0, 0, 0)
        bv.Parent = hrp
    end
    local speed = math.clamp(TweenSpeed, TweenSpeedMin, TweenSpeedMax)
    local est = dist / speed
    local info = TweenInfo.new(est, Enum.EasingStyle.Linear, Enum.EasingDirection.Out)
    local fromPos = hrp.Position
    local t0 = tick()
    local tw = TweenService:Create(hrp, info, { CFrame = targetCFrame })
    ActiveTween = tw
    tw:Play()
    local state = tw.Completed:Wait()
    if dist >= TP_LOG_MIN then
        local real = tick() - t0
        local key = tostring(NameQuest or "?") .. " / " .. tostring(Ms or "?")
        TPLog(string.format("TWEEN %s | %s | quest=%s | dist=%.0f | est=%.1fs | real=%.1fs | %s -> %s | lv=%s",
            tostring(state):gsub("Enum.PlaybackState.", ""), tostring(CurrentStatusText), key,
