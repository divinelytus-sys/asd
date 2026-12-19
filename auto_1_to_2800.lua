--====================================================================
-- Auto 1 -> 2800 (Headless / Zero-UI)
-- Basado en Quantum Hub (quantum.lua) + Banana Cat (Banana premium no key .lua.txt)
-- Sin botones: detecta Team, Sea, Nivel, Estilo, Frutas, Raids y Misiones solo.
--====================================================================

getgenv().Auto1To2800Token = (getgenv().Auto1To2800Token or 0) + 1
local MY_TOKEN = getgenv().Auto1To2800Token
local function IsActive()
    return getgenv().Auto1To2800Token == MY_TOKEN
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
local PosY            = 16
local BringRadius     = 150
local FastAttackDelay = 0.25
local MAX_LEVEL       = 2800

--====================================================================
-- 0. FAST FLAGS Y OPTIMIZACION DE RENDIMIENTO
--====================================================================
task.spawn(function()
    -- Optimizacion ligera en tiempo de ejecucion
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

        -- Pasada inicial por lotes (no congela el juego)
        local n = 0
        for _, v in ipairs(Workspace:GetDescendants()) do
            LowGfx(v)
            n += 1
            if n % 400 == 0 then task.wait() end
        end
        -- Todo lo nuevo (mobs, efectos, mapa que carga por streaming)
        Workspace.DescendantAdded:Connect(LowGfx)

        if DISABLE_3D then
            pcall(function() RunService:Set3dRenderingEnabled(false) end)
        end
    end)
end

--====================================================================
-- 0.5 PANEL SUPERIOR EXPANDIBLE (clic para ver lo que hace y lo que va a hacer)
--====================================================================
local CurrentStatusText = "Iniciando automatizacion..."
local UnlockedSoru  = false
local UnlockedGeppo = false

-- Historial de acciones (se muestra en el panel expandido)
getgenv().StatusLog = {}

-- Errores a archivo (Auto2800_Errores_<cuenta>.txt) para poder depurar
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
    local expanded    = false

    -- Colores del texto enriquecido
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

    --------------------------------------------------------------
    -- Contenido del panel expandido
    --------------------------------------------------------------
    local function BuildBody()
        local data = LocalPlayer:FindFirstChild("Data")
        if not data then return "" end
        local lv    = data.Level.Value
        local beli  = data.Beli.Value
        local frags = data.Fragments.Value
        local sea   = Third_Sea and 3 or (Second_Sea and 2 or 1)
        local hasDragon = HasItem("Dragon Breath")
        local char = LocalPlayer.Character

        local out = {}
        local function add(s) table.insert(out, s) end

        -- AHORA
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

        -- PLAN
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

        -- FRUTAS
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

        -- ESTILOS DE COMBATE
        add(head("ESTILOS DE COMBATE"))
        add(col(C_DIM, "Maestria: ") .. col(C_TXT, esc(getgenv().MeleeProgress or "-")))
        add(col(C_DIM, "Compra: ") .. col(C_TXT, esc(getgenv().MeleeBuyInfo or "-")))
        if getgenv().LastMeleeBuy then
            add(col(C_DIM, "Ultimo intento: ") .. col(C_TXT, esc(getgenv().LastMeleeBuy)))
        end
        add(col(C_DIM, "Observation V2: ") .. col(C_TXT, esc(getgenv().Obs2Info or "-")))
        add("")

        -- PERSONAJE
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

        -- HISTORIAL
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

    --------------------------------------------------------------
    -- Construccion de la interfaz
    --------------------------------------------------------------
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

    -- Fila 1: titulo (izq), dinero (der), flecha
    local titleLabel = newLabel(UDim2.new(1, -222, 0, 20), UDim2.new(0, 12, 0, 6), Enum.Font.GothamBold, 13,
        Color3.fromRGB(255, 255, 255), Enum.TextXAlignment.Left, "SEA 1  •  Lv. 1 / " .. MAX_LEVEL .. " (0.0%)")
    local metaLabel = newLabel(UDim2.new(0, 184, 0, 20), UDim2.new(1, -210, 0, 6), Enum.Font.GothamSemibold, 12,
        Color3.fromRGB(170, 235, 255), Enum.TextXAlignment.Right, "$0  |  0 Frags")
    local arrowLabel = newLabel(UDim2.new(0, 18, 0, 20), UDim2.new(1, -26, 0, 6), Enum.Font.GothamBold, 12,
        Color3.fromRGB(255, 255, 255), Enum.TextXAlignment.Center, "▼")

    -- Fila 2: barra de progreso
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

    -- Fila 3: estado actual (izq) y habilidades activas (der)
    local statusLabel = newLabel(UDim2.new(1, -140, 0, 18), UDim2.new(0, 12, 0, 48), Enum.Font.Gotham, 12,
        Color3.fromRGB(220, 225, 240), Enum.TextXAlignment.Left, CurrentStatusText)
    local badgesLabel = newLabel(UDim2.new(0, 120, 0, 18), UDim2.new(1, -132, 0, 48), Enum.Font.GothamBold, 11,
        Color3.fromRGB(255, 215, 100), Enum.TextXAlignment.Right, "")

    -- Panel expandido (lista con scroll)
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

    -- Boton transparente sobre la cabecera: clic para expandir / contraer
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

    -- Animacion de colorines del borde y barra
    task.spawn(function()
        local rot = 0
        while sg.Parent do
            rot = (rot + 2) % 360
            strokeGrad.Rotation = rot
            fillGrad.Offset = Vector2.new(math.sin(os.clock() * 1.5) * 0.25, 0)
            task.wait(0.03)
        end
    end)

    -- Actualizacion de nivel, dinero, fragmentos y estado
    local n = 0
    while sg.Parent do
        n += 1
        pcall(function()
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
--   - No-EXP: se canjean automaticamente al entrar al juego.
--   - 2x EXP: NO se usan en Sea 1.
--             En Sea 2 se usa la mitad de la lista (uno cuando no haya 2x EXP activo).
--             En Sea 3 se usa la otra mitad.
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

-- Canje inmediato de codigos que NO son de EXP al entrar
task.spawn(function()
    task.wait(2)
    for _, code in ipairs(NON_EXP_CODES) do
        RedeemCode(code)
        task.wait(0.25)
    end
end)

-- Canje inteligente de codigos 2x EXP (mitad Sea 2, mitad Sea 3)
task.spawn(function()
    local half = math.floor(#EXP_CODES / 2)
    local sea2Idx = 1
    local sea3Idx = half + 1
    while task.wait(5) do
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

--====================================================================
-- LOG DE TELEPORTS / VIAJES  ->  TPLog_<cuenta>.txt
-- Registra origen, destino, distancia, tiempo estimado vs real, mision y estado.
-- getgenv().TPSummary() imprime/guarda el resumen por mision (tiempo total de viaje).
--====================================================================
local TP_LOG_FILE = "TPLog_" .. string.gsub(LocalPlayer.Name, "[^%w_%-]", "_") .. ".txt"
local TP_LOG_MIN  = 100          -- solo registra tweens de >= 100 studs (0 = todos)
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
            tostring(state):gsub("Enum.PlaybackState.", ""), tostring(CurrentStatusText), key, dist, est, real,
            V3(fromPos), V3(targetCFrame.Position), tostring(LocalPlayer.Data.Level.Value)))
        if state == Enum.PlaybackState.Completed then TPStat(key, dist, real) end
    end
    if hrp:FindFirstChild("BodyClip") then
        hrp.BodyClip:Destroy()
    end
end

local function HasTool(name)
    local char = LocalPlayer.Character
    return (char and char:FindFirstChild(name)) or LocalPlayer.Backpack:FindFirstChild(name)
end

local function EquipWeapon(preferredName)
    pcall(function()
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not hum then return end
        local equipped = char:FindFirstChildOfClass("Tool")
        if preferredName then
            if equipped and equipped.Name == preferredName then return end
            local tool = LocalPlayer.Backpack:FindFirstChild(preferredName)
            if tool then
                hum:EquipTool(tool)
                return
            end
        end
        if equipped and equipped.ToolTip == "Melee" then return end
        for _, v in ipairs(LocalPlayer.Backpack:GetChildren()) do
            if v:IsA("Tool") and v.ToolTip == "Melee" then
                hum:EquipTool(v)
                return
            end
        end
    end)
end

-- BringEnemies (radio 150, estilo Banana + Quantum: agrupa a un punto fijo sin mover al jugador)
local function IsTargetMobName(mobName, ms)
    if not mobName or not ms then return false end
    if string.find(mobName, "[Boss]", 1, true) and not string.find(ms, "Boss", 1, true) then
        return false
    end
    if mobName == ms then return true end
    return string.match(mobName, "^" .. ms:gsub("([%^%$%(%)%%%.%[%]%*%+%-%?])", "%%%1") .. "%s*%[Lv%.") ~= nil
end

-- Ventana de mision (UI nueva): PlayerGui.HUDRoot.Root.HUD.CoreSafeArea.QuestWindow
-- Devuelve el texto del titulo (ej. "Derrota a 8 Gorilas (0/8)") o nil si no hay mision.
-- No depende del idioma: solo busca el patron (n/m).
local function QuestWindowTitle()
    local ok, txt = pcall(function()
        local gui = LocalPlayer:FindFirstChild("PlayerGui")
        local qw = gui and gui:FindFirstChild("HUDRoot") and gui.HUDRoot:FindFirstChild("Root")
            and gui.HUDRoot.Root:FindFirstChild("HUD") and gui.HUDRoot.Root.HUD:FindFirstChild("CoreSafeArea")
            and gui.HUDRoot.Root.HUD.CoreSafeArea:FindFirstChild("QuestWindow")
        if not qw or qw.Visible == false then return nil end
        for _, v in ipairs(qw:GetDescendants()) do
            if v:IsA("TextLabel") and v.Visible and string.find(v.Text, "%(%d+/%d+%)") then
                return v.Text
            end
        end
        return nil
    end)
    return ok and txt or nil
end

local function HasQuestActive(nameMon)
    local title = QuestWindowTitle()
    getgenv().LastQuestTitle = title or "(sin ventana de mision)"
    if not title then
        getgenv().TakenQuestKey = nil
        return false
    end
    -- Hay ventana de mision = hay mision. Solo se rechaza si el script
    -- sabe que tomo OTRA distinta (ej. subio de nivel y toca la siguiente).
    local key = tostring(NameQuest) .. ":" .. tostring(QuestLv)
    local taken = getgenv().TakenQuestKey
    if taken and taken ~= key then return false end
    return true
end

local function QuantumBringEnemies(targetMob, anchorCF)
    pcall(function()
        if not targetMob or not targetMob:FindFirstChild("HumanoidRootPart") then return end
        local centerCF = anchorCF or targetMob.HumanoidRootPart.CFrame
        local count = 0
        for _, mob in ipairs(Workspace.Enemies:GetChildren()) do
            if mob.Name == targetMob.Name
               and not string.find(mob.Name, "[Boss]", 1, true)
               and mob:FindFirstChild("Humanoid") and mob.Humanoid.Health > 0
               and mob:FindFirstChild("HumanoidRootPart") then
                local mhrp = mob.HumanoidRootPart
                if (mhrp.Position - centerCF.Position).Magnitude <= BringRadius then
                    if not CollectionService:HasTag(mob, "QuantumBringTag") then
                        CollectionService:AddTag(mob, "QuantumBringTag")
                    end
                    local bp = mhrp:FindFirstChild("BringBodyPos")
                    if not bp then
                        bp = Instance.new("BodyPosition")
                        bp.Name = "BringBodyPos"
                        bp.MaxForce = Vector3.new(1000000, 1000000, 1000000)
                        bp.P = 8000
                        bp.D = 600
                        bp.Parent = mhrp
                    end
                    bp.Position = centerCF.Position
                    mhrp.CanCollide = false
                    mob.Humanoid.WalkSpeed = 0
                    mob.Humanoid.JumpPower = 0
                    count += 1
                end
            end
        end
        if count > 0 then
            pcall(function() sethiddenproperty(LocalPlayer, "SimulationRadius", math.huge) end)
        end
    end)
end

-- Quantum FastAttack (RE/RegisterAttack + RE/RegisterHit multi-target)
-- Ritmo de golpes que sube y baja: 0.2 -> 0.3 -> 0.4 -> 0.3 -> 0.2 -> ... (se repite)
local ATTACK_PATTERN = { 0.2, 0.3, 0.4, 0.3 }
local AttackIdx = 1
local ATTACK_INTERVAL = ATTACK_PATTERN[1]   -- segundos hasta el siguiente golpe
local LastAttackTick = 0
local function QuantumFastAttack(primaryMob)
    if tick() - LastAttackTick < ATTACK_INTERVAL then return end
    LastAttackTick = tick()
    AttackIdx = AttackIdx % #ATTACK_PATTERN + 1
    ATTACK_INTERVAL = ATTACK_PATTERN[AttackIdx]
    pcall(function()
        local char = LocalPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local tool = char and char:FindFirstChildOfClass("Tool")
        if not hrp or not tool then return end

        local net = ReplicatedStorage:FindFirstChild("Modules") and ReplicatedStorage.Modules:FindFirstChild("Net")
        if not net then return end
        local regAttack = net:FindFirstChild("RE/RegisterAttack")
        local regHit    = net:FindFirstChild("RE/RegisterHit")
        if not regAttack or not regHit then return end

        local hitTargets = {}
        local mainPart = nil
        for _, mob in ipairs(Workspace.Enemies:GetChildren()) do
            if mob:FindFirstChild("Humanoid") and mob.Humanoid.Health > 0 and mob:FindFirstChild("HumanoidRootPart") then
                local mhrp = mob.HumanoidRootPart
                if (mhrp.Position - hrp.Position).Magnitude <= 65 then
                    local part = mob:FindFirstChild("Head") or mhrp
                    table.insert(hitTargets, { mob, part })
                    if mob == primaryMob or not mainPart then
                        mainPart = part
                    end
                end
            end
        end

        if mainPart and #hitTargets > 0 and (tool.ToolTip == "Melee" or tool.ToolTip == "Sword") then
            regAttack:FireServer(FastAttackDelay)
            local token = tostring(LocalPlayer.UserId):sub(2, 4) .. tostring(coroutine.running()):sub(11, 15)
            regHit:FireServer(mainPart, hitTargets, nil, nil, token)
            pcall(function() tool:Activate() end)
        end
    end)
end

--====================================================================
-- 4. STATS, HAKI, MOVILIDAD Y AUTO GIRAR / ALMACENAR FRUTAS (QUANTUM)
--====================================================================
task.spawn(function()
    while task.wait(0.3) do
        pcall(function()
            local data = LocalPlayer:FindFirstChild("Data")
            if not data or not data.Points then return end
            local pts = data.Points.Value
            if pts <= 0 then return end

            -- 2 puntos a Melee por cada 1 a Defense, segun los puntos que haya
            local defPts = math.floor(pts / 3)
            local melPts = defPts * 2
            local rest   = pts - defPts * 3  -- sobran 0, 1 o 2
            if rest > 0 then
                local mel = data.Stats.Melee.Level.Value
                local def = data.Stats.Defense.Level.Value
                if def * 2 < mel then defPts += rest else melPts += rest end
            end

            if melPts > 0 then CommF_:InvokeServer("AddPoint", "Melee", melPts) end
            if defPts > 0 then CommF_:InvokeServer("AddPoint", "Defense", defPts) end
        end)
    end
end)

local function CoreAbilitiesUnlocked()
    local char = LocalPlayer.Character
    if not char then return false end
    return char:HasTag("Buso") and (UnlockedSoru or char:HasTag("Soru")) and (UnlockedGeppo or char:HasTag("Geppo"))
end

task.spawn(function()
    while task.wait(2) do
        pcall(function()
            local char = LocalPlayer.Character
            if not char then return end
            local beli = LocalPlayer.Data.Beli.Value
            local lv   = LocalPlayer.Data.Level.Value

            -- Prioridad estricta: 1. Buso Haki ($25k) -> 2. TP rapido / Soru ($100k) -> 3. Saltar 10 veces / Geppo ($10k)
            if not char:HasTag("Buso") then
                if beli >= 25000 then
                    pcall(function() CommF_:InvokeServer("BuyHaki", "Buso") end)
                end
            elseif not UnlockedSoru and not char:HasTag("Soru") then
                local ok, res = pcall(function() return CommF_:InvokeServer("BuyHaki", "Soru") end)
                if ok and (res == 0 or res == true or (type(res) == "string" and string.find(res:lower(), "already"))) then
                    UnlockedSoru = true
                elseif beli >= 100000 then
                    local ok2, res2 = pcall(function() return CommF_:InvokeServer("BuyHaki", "Soru") end)
                    if ok2 and res2 ~= false then UnlockedSoru = true end
                end
            elseif not UnlockedGeppo and not char:HasTag("Geppo") then
                local ok, res = pcall(function() return CommF_:InvokeServer("BuyHaki", "Geppo") end)
                if ok and (res == 0 or res == true or (type(res) == "string" and string.find(res:lower(), "already"))) then
                    UnlockedGeppo = true
                elseif beli >= 10000 then
                    local ok2, res2 = pcall(function() return CommF_:InvokeServer("BuyHaki", "Geppo") end)
                    if ok2 and res2 ~= false then UnlockedGeppo = true end
                end
            end

            -- Mantener Buso Haki activo (Quantum)
            if char:HasTag("Buso") and not char:FindFirstChild("HasBuso") then
                pcall(function() CommF_:InvokeServer("Buso") end)
                pcall(function() CommE_:FireServer("Buso", true) end)
            end
            -- Instinct / Observation (Lv 300 - $750,000)
            if lv >= 300 and beli >= 750000 then
                pcall(function() CommF_:InvokeServer("KenTalk", "Buy") end)
            end
            local hasObv = char:FindFirstChild("HasObv") or char:FindFirstChild("KenHaki")
            if hasObv and hasObv:IsA("BoolValue") and not hasObv.Value then
                pcall(function() CommE_:FireServer("Ken", true) end)
            end
        end)
    end
end)

-- Registro de rolls de fruta en archivo + espera de 2 horas entre rolls.
-- El archivo guarda "fecha hora | epoch | resultado"; al reiniciar el script se lee el
-- ultimo epoch, asi la espera de 2h sigue contando aunque salgas y vuelvas a entrar.
-- Un archivo por cuenta: asi cada cuenta lleva su propia espera de 2h
local FRUIT_LOG_FILE  = "FruitRollLog_" .. string.gsub(LocalPlayer.Name, "[^%w_%-]", "_") .. ".txt"
local FRUIT_ROLL_WAIT = 2 * 60 * 60  -- 2 horas en segundos

local function LoadLastFruitRoll()
    local last = 0
    pcall(function()
        if isfile and readfile and isfile(FRUIT_LOG_FILE) then
            for line in string.gmatch(readfile(FRUIT_LOG_FILE), "[^\r\n]+") do
                local epoch = tonumber(string.match(line, "|%s*(%d+)%s*|"))
                if epoch and epoch > last then last = epoch end
            end
        end
    end)
    return last
end

local function LogFruitRoll(result)
    local now = os.time()
    local line = string.format("%s | %d | %s\n", os.date("%Y-%m-%d %H:%M:%S", now), now, tostring(result))
    pcall(function()
        if not writefile then return end
        if appendfile and isfile and isfile(FRUIT_LOG_FILE) then
            appendfile(FRUIT_LOG_FILE, line)
        else
            writefile(FRUIT_LOG_FILE, line)
        end
    end)
end

getgenv().LastFruitRollTime = LoadLastFruitRoll()
getgenv().FruitRollWait = FRUIT_ROLL_WAIT
getgenv().FruitLogFile = FRUIT_LOG_FILE

-- Fruta aleatoria (Cousin/DLCBoxData, igual que Quantum). El servidor responde:
-- 1 = comprada, 2 = falta dinero, 3 = requiere Lv 50.
task.spawn(function()
    while task.wait(1) do
        pcall(function()
            local data = LocalPlayer:FindFirstChild("Data")
            local char = LocalPlayer.Character
            if not data or not char then return end
            local lv   = data.Level.Value
            local beli = data.Beli.Value
            if lv < 50 then return end
            -- El juego ahora usa RF/GachaNetworkRF (caja "ZiolesGacha"), ya no Cousin/DLCBoxData.
            -- Espera de 2h desde el ultimo roll registrado (persistente via archivo)
            local remaining = FRUIT_ROLL_WAIT - (os.time() - (getgenv().LastFruitRollTime or 0))
            if remaining > 0 then
                getgenv().LastFruitRoll = string.format("proximo roll en %dm", math.ceil(remaining / 60))
                return
            end
            if tick() - (getgenv().LastGachaTry or 0) < 30 then return end
            getgenv().LastGachaTry = tick()
            local net = ReplicatedStorage:WaitForChild("Modules"):WaitForChild("Net")
            local rf = net:FindFirstChild("RF/GachaNetworkRF")
            if not rf then
                getgenv().LastFruitRoll = "no existe RF/GachaNetworkRF"
                return
            end
            local chk = rf:InvokeServer({ SpokeNPC = "Blox Fruit Gacha", Context = "Check", BoxName = "ZiolesGacha" })
            if type(chk) ~= "table" then
                getgenv().LastFruitRoll = "Check=" .. tostring(chk)
                return
            end
            local cd = chk.Cooldown
            local cdOk = (not cd) or cd.RequirementMet ~= false
            getgenv().LastFruitRoll = "Gacha ok=" .. tostring(chk.RequirementsMet)
                .. " cd=" .. tostring(cdOk)
                .. " $=" .. tostring(chk.Price and chk.Price.Value)
            if chk.RequirementsMet == true and cdOk then
                local r1, r2 = rf:InvokeServer({ Context = "Purchase", BoxName = "ZiolesGacha" })
                -- Guardar hora del roll en el archivo e iniciar la espera de 2h
                getgenv().LastFruitRollTime = os.time()
                LogFruitRoll("Compra=" .. tostring(r1))
                getgenv().LastFruitRoll = "Compra=" .. tostring(r1)
                    .. " ok=" .. tostring(type(r2) == "table" and r2.RequirementsMet)
                SetStatus("Fruta: compra enviada")
                task.wait(1)
            end
        end)

        -- Cerrar ventana del Spinner si aparece (Quantum)
        pcall(function()
            local spinnerWindow = LocalPlayer.PlayerGui:FindFirstChild("SpinnerWindow")
            local closeBtn = spinnerWindow and spinnerWindow:FindFirstChild("AboveSpinner")
                and spinnerWindow.AboveSpinner:FindFirstChild("Navigation")
                and spinnerWindow.AboveSpinner.Navigation:FindFirstChild("CloseButton")
            if closeBtn and closeBtn.Visible then
                firesignal(closeBtn.Activated)
            end
        end)
    end
end)

-- Auto guardar frutas (bloque aparte: si falla la compra, esto sigue funcionando)
task.spawn(function()
    local storeCooldown = {}
    while task.wait(1) do
        pcall(function()
            -- No guardar mientras se usa una fruta para Trevor
            if tick() < (getgenv().HoldFruitUntil or 0) then return end
            local charModel = Workspace:FindFirstChild("Characters") and Workspace.Characters:FindFirstChild(LocalPlayer.Name)
            for _, container in ipairs({ LocalPlayer.Backpack, LocalPlayer.Character, charModel }) do
                if container then
                    for _, child in ipairs(container:GetChildren()) do
                        if child:IsA("Tool") and string.find(child.Name, "Fruit") then
                            local key = child:GetAttribute("OriginalName") or child.Name:match("^(.-)%-") or child.Name
                            if tick() - (storeCooldown[key] or 0) > 45 then
                                local ok, res = pcall(function()
                                    return CommF_:InvokeServer("StoreFruit", key, child)
                                end)
                                -- Reintento: si esta equipada, desequipar y probar con el nombre completo
                                if res ~= true and child.Parent ~= nil then
                                    pcall(function()
                                        local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
                                        if hum then hum:UnequipTools() end
                                    end)
                                    task.wait(0.2)
                                    ok, res = pcall(function()
                                        return CommF_:InvokeServer("StoreFruit", child.Name, child)
                                    end)
                                end
                                getgenv().LastStore = key .. " => " .. tostring(ok) .. "/" .. tostring(res)
                                task.wait(0.3)
                                if not child:IsDescendantOf(game) or child.Parent == nil or res == true then
                                    storeCooldown[key] = nil
                                else
                                    storeCooldown[key] = tick()
                                    SetStatus("No pude guardar " .. tostring(key) .. " (" .. tostring(res) .. ")")
                                end
                            end
                        end
                    end
                end
            end
        end)
    end
end)

--====================================================================
-- 5. TABLA DE MISIONES (LV 1 -> 2800)
--====================================================================

-- Misiones: nombres/niveles de Quantum (Data.lua), coordenadas de Banana cuando existen.
-- cq/cm = nil -> se buscan en vivo (EnemySpawns / Enemies).
local QUEST_DATA = {
    Sea1 = {
        { upper = 9, mon = "Team", quest = "Team", qlv = 1, cq = nil, cm = nil },
        { upper = 14, mon = "Monkey", quest = "JungleQuest", qlv = 1, cq = CFrame.new(-1598.08911, 35.5501175, 153.377838, 0, 0, 1, 0, 1, -0, -1, 0, 0), cm = CFrame.new(-1402.74609, 98.5633316, 90.6417007, 0.836947978, 0, 0.547282517, -0, 1, -0, -0.547282517, 0, 0.836947978) },
        { upper = 29, mon = "Gorilla", quest = "JungleQuest", qlv = 2, cq = CFrame.new(-1598.08911, 35.5501175, 153.377838, 0, 0, 1, 0, 1, -0, -1, 0, 0), cm = CFrame.new(-1267.89001, 66.2034225, -531.818115, -0.813996196, -5.25169774e-08, -0.580869019, -5.58769671e-08, 1, -1.21082593e-08, 0.580869019, 2.26011476e-08, -0.813996196) },
        { upper = 39, mon = "Pirate", quest = "BuggyQuest1", qlv = 1, cq = CFrame.new(-1141.07483, 4.10001802, 3831.5498, 0.965929627, -0, -0.258804798, 0, 1, -0, 0.258804798, 0, 0.965929627), cm = CFrame.new(-1311.44727, 4.77785587, 3878.10913, -0.266229719, 2.94305789e-08, -0.963909626, -1.10684184e-07, 1, 6.11032362e-08, 0.963909626, 1.22957047e-07, -0.266229719) },
        { upper = 59, mon = "Brute", quest = "BuggyQuest1", qlv = 2, cq = CFrame.new(-1141.07483, 4.10001802, 3831.5498, 0.965929627, -0, -0.258804798, 0, 1, -0, 0.258804798, 0, 0.965929627), cm = CFrame.new(-1349.54773, 4.77724838, 4440.31836, 0.905865192, -0.000296127051, -0.423566043, -1.13833148e-05, 0.999999762, -0.000723473262, 0.423566163, 0.000660190824, 0.905864954) },
        { upper = 74, mon = "Desert Bandit", quest = "DesertQuest", qlv = 1, cq = CFrame.new(894.488647, 5.14000702, 4392.43359, 0.819155693, -0, -0.573571265, 0, 1, -0, 0.573571265, 0, 0.819155693), cm = CFrame.new(1054.46924, 28.8281326, 4487.78516, 0.095742099, 9.99517002e-09, 0.995405734, 3.27853407e-08, 1, -1.31947298e-08, -0.995405734, 3.38979973e-08, 0.095742099) },
        { upper = 89, mon = "Desert Officer", quest = "DesertQuest", qlv = 2, cq = CFrame.new(894.488647, 5.14000702, 4392.43359, 0.819155693, -0, -0.573571265, 0, 1, -0, 0.573571265, 0, 0.819155693), cm = CFrame.new(1539.19324, 1.63675952, 4372.31982, 0.367986321, -7.58386349e-08, -0.929831564, -1.96705994e-08, 1, -8.93464929e-08, 0.929831564, 5.11685769e-08, 0.367986321) },
        { upper = 99, mon = "Snow Bandit", quest = "SnowQuest", qlv = 1, cq = CFrame.new(1389.74451, 86.6520844, -1298.90796, -0.342042685, 0, 0.939684391, 0, 1, 0, -0.939684391, 0, -0.342042685), cm = CFrame.new(1412.92346, 55.3503647, -1260.62036, -0.246266365, -0.0169920288, -0.969053388, 0.000432241941, 0.999844253, -0.0176417865, 0.969202161, -0.00476344163, -0.246220857) },
        { upper = 119, mon = "Snowman", quest = "SnowQuest", qlv = 2, cq = CFrame.new(1389.74451, 86.6520844, -1298.90796, -0.342042685, 0, 0.939684391, 0, 1, 0, -0.939684391, 0, -0.342042685), cm = CFrame.new(1376.86401, 97.2779999, -1396.93115, -0.986755967, 7.71178321e-08, -0.162211925, 7.71531674e-08, 1, 6.08143536e-09, 0.162211925, -6.51427134e-09, -0.986755967) },
        { upper = 149, mon = "Chief Petty Officer", quest = "MarineQuest2", qlv = 1, cq = CFrame.new(-5039.58643, 27.3500385, 4324.68018, 0, 0, -1, 0, 1, 0, 1, 0, 0), cm = CFrame.new(-4882.8623, 22.6520386, 4255.53516, 0.273695946, -5.40380647e-08, -0.96181643, 4.37720793e-08, 1, -4.37274998e-08, 0.96181643, -3.01326679e-08, 0.273695946) },
        { upper = 174, mon = "Sky Bandit", quest = "SkyQuest", qlv = 1, cq = CFrame.new(-4839.53027, 716.368591, -2619.44165, 0.866007268, 0, 0.500031412, 0, 1, 0, -0.500031412, 0, 0.866007268), cm = CFrame.new(-4959.51367, 365.39267, -2974.56812, 0.964867651, 7.74418396e-08, 0.262737453, -6.95931988e-08, 1, -3.91783708e-08, -0.262737453, 1.95171506e-08, 0.964867651) },
        { upper = 189, mon = "Dark Master", quest = "SkyQuest", qlv = 2, cq = CFrame.new(-4839.53027, 716.368591, -2619.44165, 0.866007268, 0, 0.500031412, 0, 1, 0, -0.500031412, 0, 0.866007268), cm = CFrame.new(-5079.98096, 376.477356, -2194.17139, 0.465965867, -3.69776352e-08, 0.884802461, 3.40249851e-09, 1, 4.00000886e-08, -0.884802461, -1.56281423e-08, 0.465965867) },
        { upper = 209, mon = "Prisoner", quest = "PrisonerQuest", qlv = 1, cq = CFrame.new(5308.93115, 1.65517521, 475.120514), cm = CFrame.new(5098.97, -0.32, 474.24) },
        { upper = 224, mon = "Dangerous Prisoner", quest = "PrisonerQuest", qlv = 2, cq = CFrame.new(5308.93115, 1.65517521, 475.120514), cm = CFrame.new(5654.56, 15.63, 866.30) },
        { upper = 249, mon = "Ruthless Prisoner", quest = "ImpelQuest", qlv = 1, cq = CFrame.new(5192, 3, 686), cm = CFrame.new(5192, 3, 686) },
        { upper = 274, mon = "Toga Warrior", quest = "ColosseumQuest", qlv = 1, cq = CFrame.new(-1576.11743, 7.38933945, -2983.30762, 0.576966345, 1.22114863e-09, 0.816767931, -3.58496594e-10, 1, -1.24185606e-09, -0.816767931, 4.2370063e-10, 0.576966345), cm = CFrame.new(-1779.97583, 44.6077499, -2736.35474, 0.984437346, 4.10396339e-08, 0.175734788, -3.62286876e-08, 1, -3.05844168e-08, -0.175734788, 2.3741821e-08, 0.984437346) },
        { upper = 299, mon = "Gladiator", quest = "ColosseumQuest", qlv = 2, cq = CFrame.new(-1576.11743, 7.38933945, -2983.30762, 0.576966345, 1.22114863e-09, 0.816767931, -3.58496594e-10, 1, -1.24185606e-09, -0.816767931, 4.2370063e-10, 0.576966345), cm = CFrame.new(-1274.75903, 58.1895943, -3188.16309, 0.464524001, 6.21005611e-08, 0.885560572, -4.80449414e-09, 1, -6.76054768e-08, -0.885560572, 2.71497012e-08, 0.464524001) },
        { upper = 324, mon = "Military Soldier", quest = "MagmaQuest", qlv = 1, cq = CFrame.new(-5316.55859, 12.2370615, 8517.2998, 0.588437557, -1.37880001e-08, -0.808542669, -2.10116209e-08, 1, -3.23446478e-08, 0.808542669, 3.60215964e-08, 0.588437557), cm = CFrame.new(-5363.01123, 41.5056877, 8548.47266, -0.578253984, -3.29503091e-10, 0.815856814, 9.11209668e-08, 1, 6.498761e-08, -0.815856814, 1.11920997e-07, -0.578253984) },
        { upper = 374, mon = "Military Spy", quest = "MagmaQuest", qlv = 2, cq = CFrame.new(-5316.55859, 12.2370615, 8517.2998, 0.588437557, -1.37880001e-08, -0.808542669, -2.10116209e-08, 1, -3.23446478e-08, 0.808542669, 3.60215964e-08, 0.588437557), cm = CFrame.new(-5787.99023, 120.864456, 8762.25293, -0.188358366, -1.84706277e-08, 0.982100308, -1.23782129e-07, 1, -4.93306951e-09, -0.982100308, -1.22495649e-07, -0.188358366) },
        { upper = 399, mon = "Fishman Warrior", quest = "FishmanQuest", qlv = 1, cq = CFrame.new(61122.5625, 18.4716396, 1568.16504, 0.893533468, 3.95251609e-09, 0.448996574, -2.34327455e-08, 1, 3.78297464e-08, -0.448996574, -4.43233645e-08, 0.893533468), cm = CFrame.new(60946.6094, 48.6735229, 1525.91687, -0.0817126185, 8.90751153e-08, 0.996655822, 2.00889794e-08, 1, -8.77269599e-08, -0.996655822, 1.28533992e-08, -0.0817126185) },
        { upper = 449, mon = "Fishman Commando", quest = "FishmanQuest", qlv = 2, cq = CFrame.new(61122.5625, 18.4716396, 1568.16504), cm = CFrame.new(60946.6094, 48.6735229, 1525.916871) },
        { upper = 474, mon = "God's Guard", quest = "SkyExp1Quest", qlv = 1, cq = CFrame.new(-4721.71436, 845.277161, -1954.20105), cm = CFrame.new(-4716.95703, 853.089722, -1933.925427) },
        { upper = 524, mon = "Shanda", quest = "SkyExp1Quest", qlv = 2, cq = CFrame.new(-7859.09814, 5544.19043, -381.476196, -0.422592998, 0, 0.906319618, 0, 1, 0, -0.906319618, 0, -0.422592998), cm = CFrame.new(-7904.57373, 5584.37646, -459.62973, 0.65171206, 5.11171692e-08, 0.758466363, -4.76232476e-09, 1, -6.33034247e-08, -0.758466363, 3.76435416e-08, 0.65171206) },
        { upper = 549, mon = "Royal Squad", quest = "SkyExp2Quest", qlv = 1, cq = CFrame.new(-7906.81592, 5634.6626, -1411.99194, 0, 0, -1, 0, 1, 0, 1, 0, 0), cm = CFrame.new(-7555.04199, 5606.90479, -1303.24744, -0.896107852, -9.6057462e-10, -0.443836004, -4.24974544e-09, 1, 6.41599973e-09, 0.443836004, 7.63560326e-09, -0.896107852) },
        { upper = 624, mon = "Royal Soldier", quest = "SkyExp2Quest", qlv = 2, cq = CFrame.new(-7906.81592, 5634.6626, -1411.99194, 0, 0, -1, 0, 1, 0, 1, 0, 0), cm = CFrame.new(-7837.31152, 5649.65186, -1791.08582, -0.716008604, 0.0104285581, -0.698013008, 5.02521061e-06, 0.99988848, 0.0149335321, 0.69809103, 0.0106890313, -0.715928733) },
        { upper = 649, mon = "Galley Pirate", quest = "FountainQuest", qlv = 1, cq = CFrame.new(5259.81982, 37.3500175, 4050.0293, 0.087131381, 0, 0.996196866, 0, 1, 0, -0.996196866, 0, 0.087131381), cm = CFrame.new(5569.80518, 38.5269432, 3849.01196, 0.896460414, 3.98027495e-08, 0.443124533, -1.34262139e-08, 1, -6.26611296e-08, -0.443124533, 5.02237434e-08, 0.896460414) },
        { upper = math.huge, mon = "Galley Captain", quest = "FountainQuest", qlv = 2, cq = CFrame.new(5259.81982, 37.3500175, 4050.0293, 0.087131381, 0, 0.996196866, 0, 1, 0, -0.996196866, 0, 0.087131381), cm = CFrame.new(5782.90186, 94.5326462, 4716.78174, 0.361808896, -1.24757526e-06, -0.932252586, 2.16989656e-06, 1, -4.96097414e-07, 0.932252586, -1.84339774e-06, 0.361808896) },
    },
    Sea2 = {
        { upper = 724, mon = "Raider", quest = "Area1Quest", qlv = 1, cq = CFrame.new(-429.543518, 71.7699966, 1836.18188, -0.22495985, 0, -0.974368095, 0, 1, 0, 0.974368095, 0, -0.22495985), cm = CFrame.new(-737.026123, 10.1748352, 2392.57959, 0.272128761, 0, -0.962260842, -0, 1, -0, 0.962260842, 0, 0.272128761) },
        { upper = 774, mon = "Mercenary", quest = "Area1Quest", qlv = 2, cq = CFrame.new(-429.543518, 71.7699966, 1836.18188, -0.22495985, 0, -0.974368095, 0, 1, 0, 0.974368095, 0, -0.22495985), cm = CFrame.new(-1022.21271, 72.9855194, 1891.39148, -0.990782857, 0, -0.135460541, 0, 1, 0, 0.135460541, 0, -0.990782857) },
        { upper = 799, mon = "Swan Pirate", quest = "Area2Quest", qlv = 1, cq = CFrame.new(638.43811, 71.769989, 918.282898, 0.139203906, 0, 0.99026376, 0, 1, 0, -0.99026376, 0, 0.139203906), cm = CFrame.new(976.467651, 111.174057, 1229.1084, 0.00852567982, -4.73897828e-08, -0.999963999, 1.12251888e-08, 1, -4.7295778e-08, 0.999963999, -1.08215579e-08, 0.00852567982) },
        { upper = 874, mon = "Factory Staff", quest = "Area2Quest", qlv = 2, cq = CFrame.new(638.43811, 71.769989, 918.282898, 0.139203906, 0, 0.99026376, 0, 1, 0, -0.99026376, 0, 0.139203906), cm = CFrame.new(336.74585, 73.1620483, -224.129272, 0.993632793, 3.40154607e-08, 0.112668738, -3.87658332e-08, 1, 3.99718729e-08, -0.112668738, -4.40850592e-08, 0.993632793) },
        { upper = 899, mon = "Marine Lieutenant", quest = "MarineQuest3", qlv = 1, cq = CFrame.new(-2440.79639, 71.7140732, -3216.06812, 0.866007268, 0, 0.500031412, 0, 1, 0, -0.500031412, 0, 0.866007268), cm = CFrame.new(-2842.69922, 72.9919434, -2901.90479, -0.762281299, 0, -0.64724648, 0, 1.00000012, 0, 0.64724648, 0, -0.762281299) },
        { upper = 949, mon = "Marine Captain", quest = "MarineQuest3", qlv = 2, cq = CFrame.new(-2440.79639, 71.7140732, -3216.06812, 0.866007268, 0, 0.500031412, 0, 1, 0, -0.500031412, 0, 0.866007268), cm = CFrame.new(-1814.70313, 72.9919434, -3208.86621, -0.900422215, 7.93464423e-08, -0.435017526, 3.68856199e-08, 1, 1.06050372e-07, 0.435017526, 7.94441988e-08, -0.900422215) },
        { upper = 974, mon = "Zombie", quest = "ZombieQuest", qlv = 1, cq = CFrame.new(-5497.06152, 47.5923004, -795.237061, -0.29242146, 0, -0.95628953, 0, 1, 0, 0.95628953, 0, -0.29242146), cm = CFrame.new(-5649.23438, 126.0578, -737.773743, 0.355238914, -8.10359282e-08, 0.934775114, 1.65461245e-08, 1, 8.04023372e-08, -0.934775114, -1.3095117e-08, 0.355238914) },
        { upper = 999, mon = "Vampire", quest = "ZombieQuest", qlv = 2, cq = CFrame.new(-5497.06152, 47.5923004, -795.237061, -0.29242146, 0, -0.95628953, 0, 1, 0, 0.95628953, 0, -0.29242146), cm = CFrame.new(-6030.32031, 0.4377408, -1313.5564, -0.856965423, 3.9138893e-08, -0.515373945, -1.12178942e-08, 1, 9.45958547e-08, 0.515373945, 8.68467822e-08, -0.856965423) },
        { upper = 1049, mon = "Snow Trooper", quest = "SnowMountainQuest", qlv = 1, cq = CFrame.new(609.858826, 400.119904, -5372.25928, -0.374604106, 0, 0.92718488, 0, 1, 0, -0.92718488, 0, -0.374604106), cm = CFrame.new(621.003418, 391.361053, -5335.43604, 0.481644779, 0, 0.876366913, 0, 1, 0, -0.876366913, 0, 0.481644779) },
        { upper = 1099, mon = "Winter Warrior", quest = "SnowMountainQuest", qlv = 2, cq = CFrame.new(609.858826, 400.119904, -5372.25928, -0.374604106, 0, 0.92718488, 0, 1, 0, -0.92718488, 0, -0.374604106), cm = CFrame.new(1295.62683, 429.447784, -5087.04492, -0.698032081, -8.28980049e-08, -0.71606636, -1.98835952e-08, 1, -9.63858184e-08, 0.71606636, -5.30424877e-08, -0.698032081) },
        { upper = 1124, mon = "Lab Subordinate", quest = "IceSideQuest", qlv = 1, cq = CFrame.new(-6064.06885, 15.2422857, -4902.97852, 0.453972578, -0, -0.891015649, 0, 1, -0, 0.891015649, 0, 0.453972578), cm = CFrame.new(-5769.2041, 37.9288292, -4468.38721, -0.569419742, -2.49055017e-08, 0.822046936, -6.96206541e-08, 1, -1.79282633e-08, -0.822046936, -6.74401548e-08, -0.569419742) },
        { upper = 1174, mon = "Horned Warrior", quest = "IceSideQuest", qlv = 2, cq = CFrame.new(-6064.06885, 15.2422857, -4902.97852, 0.453972578, -0, -0.891015649, 0, 1, -0, 0.891015649, 0, 0.453972578), cm = CFrame.new(-6401.27979, 15.9775667, -5948.24316, 0.388303697, 0, -0.921531856, 0, 1, 0, 0.921531856, 0, 0.388303697) },
        { upper = 1199, mon = "Magma Ninja", quest = "FireSideQuest", qlv = 1, cq = CFrame.new(-5428.03174, 15.0622921, -5299.43457, -0.882952213, 0, 0.469463557, 0, 1, 0, -0.469463557, 0, -0.882952213), cm = CFrame.new(-5466.06445, 57.6952019, -5837.42822, -0.988835871, 0, -0.149006829, 0, 1, 0, 0.149006829, 0, -0.988835871) },
        { upper = 1249, mon = "Lava Pirate", quest = "FireSideQuest", qlv = 2, cq = CFrame.new(-5431.09473, 15.9868021, -5296.53223, 0.831796765, 1.15322464e-07, -0.555080295, -1.10814341e-07, 1, 4.17010995e-08, 0.555080295, 2.68240168e-08, 0.831796765), cm = CFrame.new(-5169.71729, 34.1234779, -4669.73633, -0.196780294, 0, 0.98044765, 0, 1.00000012, -0, -0.98044765, 0, -0.196780294) },
        { upper = 1274, mon = "Ship Deckhand", quest = "ShipQuest1", qlv = 1, cq = CFrame.new(1037.80127, 125.092171, 32911.6016, -0.244533166, -0, -0.969640911, -0, 1.00000012, -0, 0.96964103, 0, -0.244533136), cm = CFrame.new(1163.80872, 138.288452, 33058.4258, -0.998580813, 5.49076979e-08, -0.0532564968, 5.57436763e-08, 1, -1.42118655e-08, 0.0532564968, -1.71604082e-08, -0.998580813) },
        { upper = 1299, mon = "Ship Engineer", quest = "ShipQuest1", qlv = 2, cq = CFrame.new(1037.80127, 125.092171, 32911.6016, -0.244533166, -0, -0.969640911, -0, 1.00000012, -0, 0.96964103, 0, -0.244533136), cm = CFrame.new(921.30249023438, 125.400390625, 32937.34375) },
        { upper = 1324, mon = "Ship Steward", quest = "ShipQuest2", qlv = 1, cq = CFrame.new(968.80957, 125.092171, 33244.125, -0.869560242, 1.51905191e-08, -0.493826836, 1.44108379e-08, 1, 5.38534195e-09, 0.493826836, -2.43357912e-09, -0.869560242), cm = CFrame.new(917.96057128906, 136.89932250977, 33343.4140625) },
        { upper = 1349, mon = "Ship Officer", quest = "ShipQuest2", qlv = 2, cq = CFrame.new(968.80957, 125.092171, 33244.125, -0.869560242, 1.51905191e-08, -0.493826836, 1.44108379e-08, 1, 5.38534195e-09, 0.493826836, -2.43357912e-09, -0.869560242), cm = CFrame.new(944.44964599609, 181.40081787109, 33278.9453125) },
        { upper = 1374, mon = "Arctic Warrior", quest = "FrostQuest", qlv = 1, cq = CFrame.new(5667.6582, 26.7997818, -6486.08984, -0.933587909, 0, -0.358349502, 0, 1, 0, 0.358349502, 0, -0.933587909), cm = CFrame.new(5878.23486, 81.3886948, -6136.35596, -0.451037169, 2.3908234e-07, 0.892505825, -1.08168464e-07, 1, -3.22542007e-07, -0.892505825, -2.4201924e-07, -0.451037169) },
        { upper = 1424, mon = "Snow Lurker", quest = "FrostQuest", qlv = 2, cq = CFrame.new(5667.6582, 26.7997818, -6486.08984, -0.933587909, 0, -0.358349502, 0, 1, 0, 0.358349502, 0, -0.933587909), cm = CFrame.new(5513.36865, 60.546711, -6809.94971, -0.958693981, -1.65617333e-08, 0.284439981, -4.07668654e-09, 1, 4.44854642e-08, -0.284439981, 4.14883701e-08, -0.958693981) },
        { upper = 1449, mon = "Sea Soldier", quest = "ForgottenQuest", qlv = 1, cq = CFrame.new(-3054.44458, 235.544281, -10142.8193, 0.990270376, -0, -0.13915664, 0, 1, -0, 0.13915664, 0, 0.990270376), cm = CFrame.new(-3115.78223, 63.8785706, -9808.38574, -0.913427353, 3.11199457e-08, 0.407000452, 7.79564235e-09, 1, -5.89660658e-08, -0.407000452, -5.06883708e-08, -0.913427353) },
        { upper = math.huge, mon = "Water Fighter", quest = "ForgottenQuest", qlv = 2, cq = CFrame.new(-3054.44458, 235.544281, -10142.8193, 0.990270376, -0, -0.13915664, 0, 1, -0, 0.13915664, 0, 0.990270376), cm = CFrame.new(-3212.99683, 263.809296, -10551.8799, 0.742111444, -5.59139615e-08, -0.670276582, 1.69155214e-08, 1, -6.46908234e-08, 0.670276582, 3.66697037e-08, 0.742111444) },
    },
    Sea3 = {
        { upper = 1524, mon = "Pirate Millionaire", quest = "PiratePortQuest", qlv = 1, cq = CFrame.new(-290.074677, 42.9034653, 5581.58984, 0.965929627, -0, -0.258804798, 0, 1, -0, 0.258804798, 0, 0.965929627), cm = CFrame.new(81.164993286133, 43.755737304688, 5724.7021484375) },
        { upper = 1574, mon = "Pistol Billionaire", quest = "PiratePortQuest", qlv = 2, cq = CFrame.new(-290.074677, 42.9034653, 5581.58984, 0.965929627, -0, -0.258804798, 0, 1, -0, 0.258804798, 0, 0.965929627), cm = CFrame.new(81.164993286133, 43.755737304688, 5724.7021484375) },
        { upper = 1599, mon = "Dragon Crew Warrior", quest = "DragonCrewQuest", qlv = 1, cq = CFrame.new(5832.83594, 51.6806107, -1101.51563, 0.898790359, -0, -0.438378751, 0, 1, -0, 0.438378751, 0, 0.898790359), cm = CFrame.new(6241.9951171875, 51.522083282471, -1243.9771728516) },
        { upper = 1624, mon = "Dragon Crew Archer", quest = "DragonCrewQuest", qlv = 2, cq = CFrame.new(5832.83594, 51.6806107, -1101.51563, 0.898790359, -0, -0.438378751, 0, 1, -0, 0.438378751, 0, 0.898790359), cm = CFrame.new(6488.9155273438, 383.38375854492, -110.66246032715) },
        { upper = 1649, mon = "Hydra Enforcer", quest = "VenomCrewQuest", qlv = 1, cq = CFrame.new(4620.62, 1002.30, 399.09), cm = CFrame.new(4620.62, 1002.30, 399.09) },
        { upper = 1699, mon = "Venomous Assailant", quest = "VenomCrewQuest", qlv = 2, cq = CFrame.new(4697.59, 1100.65, 946.40), cm = CFrame.new(4697.59, 1100.65, 946.40) },
        { upper = 1724, mon = "Marine Commodore", quest = "MarineTreeIsland", qlv = 1, cq = CFrame.new(2180.54126, 27.8156815, -6741.5498, -0.965929747, 0, 0.258804798, 0, 1, 0, -0.258804798, 0, -0.965929747), cm = CFrame.new(2490.0844726563, 190.4232635498, -7160.0502929688) },
        { upper = 1774, mon = "Marine Rear Admiral", quest = "MarineTreeIsland", qlv = 2, cq = CFrame.new(2180.54126, 27.8156815, -6741.5498, -0.965929747, 0, 0.258804798, 0, 1, 0, -0.258804798, 0, -0.965929747), cm = CFrame.new(3951.3903808594, 229.11549377441, -6912.81640625) },
        { upper = 1799, mon = "Fishman Raider", quest = "DeepForestIsland3", qlv = 1, cq = CFrame.new(-10581.6563, 330.872955, -8761.18652, -0.882952213, 0, 0.469463557, 0, 1, 0, -0.469463557, 0, -0.882952213), cm = CFrame.new(-10322.400390625, 390.94473266602, -8580.0908203125) },
        { upper = 1824, mon = "Fishman Captain", quest = "DeepForestIsland3", qlv = 2, cq = CFrame.new(-10581.6563, 330.872955, -8761.18652, -0.882952213, 0, 0.469463557, 0, 1, 0, -0.469463557, 0, -0.882952213), cm = CFrame.new(-11194.541992188, 442.02795410156, -8608.806640625) },
        { upper = 1849, mon = "Forest Pirate", quest = "DeepForestIsland", qlv = 1, cq = CFrame.new(-13234.04, 331.488495, -7625.40137, 0.707134247, -0, -0.707079291, 0, 1, -0, 0.707079291, 0, 0.707134247), cm = CFrame.new(-13225.809570313, 428.19387817383, -7753.1245117188) },
        { upper = 1899, mon = "Mythological Pirate", quest = "DeepForestIsland", qlv = 2, cq = CFrame.new(-13234.04, 331.488495, -7625.40137, 0.707134247, -0, -0.707079291, 0, 1, -0, 0.707079291, 0, 0.707134247), cm = CFrame.new(-13869.172851563, 564.95251464844, -7084.4135742188) },
        { upper = 1924, mon = "Jungle Pirate", quest = "DeepForestIsland2", qlv = 1, cq = CFrame.new(-12680.3818, 389.971039, -9902.01953, -0.0871315002, 0, 0.996196866, 0, 1, 0, -0.996196866, 0, -0.0871315002), cm = CFrame.new(-11982.221679688, 376.32522583008, -10451.415039063) },
        { upper = 1974, mon = "Musketeer Pirate", quest = "DeepForestIsland2", qlv = 2, cq = CFrame.new(-12680.3818, 389.971039, -9902.01953, -0.0871315002, 0, 0.996196866, 0, 1, 0, -0.996196866, 0, -0.0871315002), cm = CFrame.new(-13282.3046875, 496.23684692383, -9565.150390625) },
        { upper = 1999, mon = "Reborn Skeleton", quest = "HauntedQuest1", qlv = 1, cq = CFrame.new(-9480.8271484375, 142.13066101074, 5566.0712890625), cm = CFrame.new(-8817.880859375, 191.16761779785, 6298.6557617188) },
        { upper = 2024, mon = "Living Zombie", quest = "HauntedQuest1", qlv = 2, cq = CFrame.new(-9480.8271484375, 142.13066101074, 5566.0712890625), cm = CFrame.new(-10125.234375, 183.94705200195, 6242.013671875) },
        { upper = 2049, mon = "Demonic Soul", quest = "HauntedQuest2", qlv = 1, cq = CFrame.new(-9516.9931640625, 178.00651550293, 6078.4653320313), cm = CFrame.new(-9712.03125, 204.69589233398, 6193.322265625) },
        { upper = 2074, mon = "Posessed Mummy", quest = "HauntedQuest2", qlv = 2, cq = CFrame.new(-9516.9931640625, 178.00651550293, 6078.4653320313), cm = CFrame.new(-9545.7763671875, 69.619895935059, 6339.5615234375) },
        { upper = 2099, mon = "Peanut Scout", quest = "NutsIslandQuest", qlv = 1, cq = CFrame.new(-2104.17163, 38.1299706, -10194.418, 0.758814394, -1.38604395e-09, 0.651306927, 2.85280208e-08, 1, -3.1108879e-08, -0.651306927, 4.21863646e-08, 0.758814394), cm = CFrame.new(-2098.07544, 192.611862, -10248.8867, 0.983392298, -9.57031787e-08, 0.181492642, 8.7276355e-08, 1, 5.44169616e-08, -0.181492642, -3.76732068e-08, 0.983392298) },
        { upper = 2124, mon = "Peanut President", quest = "NutsIslandQuest", qlv = 2, cq = CFrame.new(-2104.17163, 38.1299706, -10194.418, 0.758814394, -1.38604395e-09, 0.651306927, 2.85280208e-08, 1, -3.1108879e-08, -0.651306927, 4.21863646e-08, 0.758814394), cm = CFrame.new(-1876.95959, 192.610947, -10542.2939, 0.0553516336, -2.83836812e-08, 0.998466909, -6.89634405e-10, 1, 2.84654931e-08, -0.998466909, -2.26418861e-09, 0.0553516336) },
        { upper = 2149, mon = "Ice Cream Chef", quest = "IceCreamIslandQuest", qlv = 1, cq = CFrame.new(-820.404358, 65.8453293, -10965.5654, 0.822534859, 5.24448502e-08, -0.568714678, -2.08336317e-08, 1, 6.20846663e-08, 0.568714678, -3.92184099e-08, 0.822534859), cm = CFrame.new(-821.614075, 208.39537, -10990.7617, -0.870096624, 3.18909272e-08, 0.492881238, -1.8357893e-08, 1, -9.71107568e-08, -0.492881238, -9.35439957e-08, -0.870096624) },
        { upper = 2199, mon = "Ice Cream Commander", quest = "IceCreamIslandQuest", qlv = 2, cq = CFrame.new(-819.376526, 67.4634171, -10967.2832), cm = CFrame.new(-610.11669921875, 208.26904296875, -11253.686523438) },
        { upper = 2224, mon = "Cookie Crafter", quest = "CakeQuest1", qlv = 1, cq = CFrame.new(-2020.6068115234375, 37.82400894165039, -12027.80859375), cm = CFrame.new(-2286.684326171875, 146.5656280517578, -12226.8818359375) },
        { upper = 2249, mon = "Cake Guard", quest = "CakeQuest1", qlv = 2, cq = CFrame.new(-2020.6068115234375, 37.82400894165039, -12027.80859375), cm = CFrame.new(-1817.9747314453125, 209.5632781982422, -12288.9228515625) },
        { upper = 2274, mon = "Baking Staff", quest = "CakeQuest2", qlv = 1, cq = CFrame.new(-1928.31763, 37.7296638, -12840.626), cm = CFrame.new(-1818.347900390625, 93.41275787353516, -12887.66015625) },
        { upper = 2299, mon = "Head Baker", quest = "CakeQuest2", qlv = 2, cq = CFrame.new(-1928.31763, 37.7296638, -12840.626), cm = CFrame.new(-2288.795166015625, 106.9419174194336, -12811.111328125) },
        { upper = 2324, mon = "Cocoa Warrior", quest = "ChocQuest1", qlv = 1, cq = CFrame.new(233.23, 29.88, -12201.23), cm = CFrame.new(-21.55, 80.57, -12352.39) },
        { upper = 2349, mon = "Chocolate Bar Battler", quest = "ChocQuest1", qlv = 2, cq = CFrame.new(233.23, 29.88, -12201.23), cm = CFrame.new(582.59, 77.19, -12463.16) },
        { upper = 2374, mon = "Sweet Thief", quest = "ChocQuest2", qlv = 1, cq = CFrame.new(150.51, 30.69, -12774.50), cm = CFrame.new(165.19, 76.06, -12600.84) },
        { upper = 2399, mon = "Candy Rebel", quest = "ChocQuest2", qlv = 2, cq = CFrame.new(150.51, 30.69, -12774.50), cm = CFrame.new(134.87, 77.25, -12876.55) },
        { upper = 2424, mon = "Candy Pirate", quest = "CandyQuest1", qlv = 1, cq = CFrame.new(-1150.04, 20.38, -14446.33), cm = CFrame.new(-1310.50, 26.02, -14562.40) },
        { upper = 2449, mon = "Snow Demon", quest = "CandyQuest1", qlv = 2, cq = nil, cm = nil },
        { upper = 2474, mon = "Isle Outlaw", quest = "TikiQuest1", qlv = 1, cq = CFrame.new(-16548.82, 55.61, -172.81), cm = CFrame.new(-16479.90, 226.61, -300.31) },
        { upper = 2499, mon = "Island Boy", quest = "TikiQuest1", qlv = 2, cq = CFrame.new(-16548.82, 55.61, -172.81), cm = CFrame.new(-16849.40, 192.87, -150.79) },
        { upper = 2524, mon = "Sun-kissed Warrior", quest = "TikiQuest2", qlv = 1, cq = CFrame.new(-16538, 55, 1049), cm = CFrame.new(-16347, 64, 984) },
        { upper = 2549, mon = "Isle Champion", quest = "TikiQuest2", qlv = 2, cq = CFrame.new(-16541.02, 57.31, 1051.46), cm = CFrame.new(-16602.10, 130.39, 1087.25) },
        { upper = 2574, mon = "Serpent Hunter", quest = "TikiQuest3", qlv = 1, cq = CFrame.new(-16679.48, 176.75, 1474.40), cm = CFrame.new(-16679.48, 176.75, 1474.40) },
        { upper = 2599, mon = "Skull Slayer", quest = "TikiQuest3", qlv = 2, cq = CFrame.new(-16759.59, 71.28, 1595.34), cm = CFrame.new(-16759.59, 71.28, 1595.34) },
        { upper = 2624, mon = "Reef Bandit", quest = "SubmergedQuest1", qlv = 1, cq = CFrame.new(10882.264, -2086.322, 10034.226), cm = CFrame.new(10736.62, -2087.84, 9338.49) },
        { upper = 2649, mon = "Coral Pirate", quest = "SubmergedQuest1", qlv = 2, cq = CFrame.new(10882.264, -2086.322, 10034.226), cm = CFrame.new(10965.10, -2158.88, 9177.26) },
        { upper = 2674, mon = "Sea Chanter", quest = "SubmergedQuest2", qlv = 1, cq = CFrame.new(10882.264, -2086.322, 10034.226), cm = CFrame.new(10621.03, -2087.84, 10102.03) },
        { upper = 2699, mon = "Ocean Prophet", quest = "SubmergedQuest2", qlv = 2, cq = CFrame.new(10882.264, -2086.322, 10034.226), cm = CFrame.new(11056.14, -2001.67, 10117.45) },
        { upper = 2724, mon = "High Disciple", quest = "SubmergedQuest3", qlv = 1, cq = CFrame.new(9636.52, -1992.20, 9609.53), cm = CFrame.new(9828.09, -1940.91, 9693.06) },
        { upper = math.huge, mon = "Grand Devotee", quest = "SubmergedQuest3", qlv = 2, cq = CFrame.new(9636.52, -1992.20, 9609.53), cm = CFrame.new(9557.58, -1928.04, 9859.18) },
    },
}

local SUBMERGED_MOBS = {
    ["Reef Bandit"] = true, ["Coral Pirate"] = true, ["Sea Chanter"] = true,
    ["Ocean Prophet"] = true, ["High Disciple"] = true, ["Grand Devotee"] = true,
}

-- Zonas de aproximacion (de Quantum): sirven para que carguen los spawns de la isla
local AREA_FALLBACK = {
    ["Hydra Enforcer"] = CFrame.new(5294, 1005, 391), ["Venomous Assailant"] = CFrame.new(5294, 1005, 391),
    ["Cocoa Warrior"] = CFrame.new(219, 127, -12604), ["Chocolate Bar Battler"] = CFrame.new(219, 127, -12604),
    ["Sweet Thief"] = CFrame.new(219, 127, -12604), ["Candy Rebel"] = CFrame.new(219, 127, -12604),
    ["Candy Pirate"] = CFrame.new(-1094, 64, -14519), ["Snow Demon"] = CFrame.new(-1094, 64, -14519),
    ["Isle Outlaw"] = CFrame.new(-16224, 9, 439), ["Island Boy"] = CFrame.new(-16224, 9, 439),
    ["Sun-kissed Warrior"] = CFrame.new(-16224, 9, 439), ["Isle Champion"] = CFrame.new(-16224, 9, 439),
    ["Serpent Hunter"] = CFrame.new(-16224, 9, 439), ["Skull Slayer"] = CFrame.new(-16224, 9, 439),
}

local function PickQuestEntry(list, Lv)
    for _, e in ipairs(list) do
        if Lv <= e.upper then return e end
    end
    return list[#list]
end

-- Datos de la mision desde el propio juego (ReplicatedStorage.Quests): Name = texto del titulo
local function GetQuestInfo(questName, tier)
    local ok, info = pcall(function()
        local mod = ReplicatedStorage:FindFirstChild("Quests")
        local Q = mod and require(mod)
        return Q and Q[questName] and Q[questName][tier]
    end)
    return (ok and type(info) == "table") and info or nil
end

-- Posicion del NPC de la mision segun el juego (GuideModule.Data.NPCList, igual que Quantum)
local function GetQuestNPCCFrame(questName, hintCF)
    local ok, cf = pcall(function()
        local mod = ReplicatedStorage:FindFirstChild("GuideModule")
        local GM = mod and require(mod)
        local list = GM and GM.Data and GM.Data.NPCList
        if type(list) ~= "table" then return nil end
        -- Puede haber VARIOS NPC con el mismo InternalQuestName (ej. cielo bajo y cielo alto):
        -- se juntan todos y se elige el mas cercano a la posicion esperada (hintCF).
        local cands = {}
        for k, v in pairs(list) do
            if type(v) == "table" and v.InternalQuestName
               and string.lower(tostring(v.InternalQuestName)) == string.lower(questName) then
                local c
                if typeof(k) == "Instance" then
                    if k:IsA("BasePart") then c = k.CFrame
                    elseif k:IsA("Model") then c = k:GetPivot() end
                elseif typeof(k) == "CFrame" then
                    c = k
                elseif typeof(k) == "Vector3" then
                    c = CFrame.new(k)
                end
                if not c then
                    local p = v.CFrame or v.Position
                    if typeof(p) == "CFrame" then c = p
                    elseif typeof(p) == "Vector3" then c = CFrame.new(p) end
                end
                if c then table.insert(cands, c) end
            end
        end
        if #cands == 0 then return nil end
        if not hintCF then return cands[1] end

        local best, bestD = nil, math.huge
        for _, c in ipairs(cands) do
            local d = (c.Position - hintCF.Position).Magnitude
            if d < bestD then best, bestD = c, d end
        end
        -- Si el NPC del juego esta a otra altura (>300 studs) que el NPC esperado, es el del otro
        -- piso (ej. NPC de abajo dando misiones de arriba): se descarta y se usan las coordenadas guardadas.
        if best and math.abs(best.Position.Y - hintCF.Position.Y) > 300 then
            local key = tostring(questName) .. tostring(math.floor(best.Position.Y))
            if getgenv().LastNPCReject ~= key then
                getgenv().LastNPCReject = key
                TPLog(string.format("QUESTNPC rechazado %s | juego=%s | esperado=%s | candidatos=%d",
                    tostring(questName), V3(best.Position), V3(hintCF.Position), #cands))
            end
            return nil
        end
        return best
    end)
    return ok and cf or nil
end

-- Busca en vivo la posicion de un mob (spawns del mapa o mob ya cargado); nearCF desempata entre varios spawns
local function FindMobCFrame(mon, nearCF)
    local best, bestD
    local spawns = Workspace:FindFirstChild("_WorldOrigin") and Workspace._WorldOrigin:FindFirstChild("EnemySpawns")
    if spawns then
        for _, sp in ipairs(spawns:GetChildren()) do
            if sp:IsA("BasePart") and IsTargetMobName(sp.Name, mon) then
                local d = nearCF and (sp.Position - nearCF.Position).Magnitude or 0
                if not best or d < bestD then best, bestD = sp.CFrame, d end
            end
        end
    end
    if best then return best end
    for _, mob in ipairs(Workspace.Enemies:GetChildren()) do
        if IsTargetMobName(mob.Name, mon) and mob:FindFirstChild("HumanoidRootPart") then
            return mob.HumanoidRootPart.CFrame
        end
    end
    return nil
end

-- Sin tp entre islas: todo se recorre volando (TweenSpeed = 180 studs/s).
-- Excepciones: Fishman Island (portal del juego) y Submerged Island (submarino).
--====================================================================
-- CIELO (Sea 1): romper nubes con los punos y subir/bajar con el portal del juego
-- Coordenadas tomadas del remote spy (CommF_ "requestEntrance"):
--   SKY_LOW  = zona de las nubes / Sky     SKY_HIGH = Sky2 (isla alta)
--====================================================================
local SKY_LOW        = Vector3.new(-4166.61, 1093.70, -347.16)
local SKY_HIGH       = Vector3.new(-6023.58, 5469.72, 2203.31)
local SKY_HIGH_MIN_Y = 4500
-- Mobs que viven arriba (si ya estas arriba, no bajar)
local UPPER_SKY_MOBS = { ["Shanda"] = true, ["Royal Squad"] = true, ["Royal Soldier"] = true }
-- Solo SkyExp1Quest (Shanda) necesita romper nubes para subir; Royal Squad/Soldier ya te agarran arriba
local SKY_CLIMB_MOBS = { ["Shanda"] = true }

-- Portal del juego: el servidor devuelve el Vector3 si lo acepta (sin tp instantaneo de CFrame)
local function SkyPortal(dest, label)
    local ok, res = pcall(function() return CommF_:InvokeServer("requestEntrance", dest) end)
    TPLog("PORTAL Sky | " .. label .. " | ok=" .. tostring(ok) .. " res=" .. tostring(res))
    if ok and typeof(res) == "Vector3" then
        task.wait(0.8)
        local h = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if h and (h.Position - res).Magnitude <= 300 then
            return true
        end
    end
    return false
end

-- Puntos exactos donde pararse para romper las nubes (capturados con save_pos.lua)
local CLOUD_SPOTS = {
    Vector3.new(-4178.24, 1092.53, -380.12),
    Vector3.new(-4191.88, 1092.53, -364.10),
    Vector3.new(-4187.53, 1092.53, -372.11),
    Vector3.new(-4202.27, 1092.53, -380.09),
    Vector3.new(-4214.35, 1092.53, -387.00),
    Vector3.new(-4214.73, 1092.53, -387.22),
}
local CLOUD_SPOT_RADIUS = 40   -- nubes a menos de X studs de cada punto se rompen desde ese punto
local CLOUD_MAX_CLICKS  = 1    -- un solo ataque por zona

-- Nubes de Workspace.Map.Sky cercanas a un punto, de la mas cercana a la mas lejana
local function GetCloudsNear(pos, done)
    local list = {}
    local map = Workspace:FindFirstChild("Map")
    local sky = map and map:FindFirstChild("Sky")
    if not sky then return list end
    for _, v in ipairs(sky:GetDescendants()) do
        if v:IsA("BasePart") and string.lower(v.Name) == "cloud" and not done[v]
           and (v.Position - pos).Magnitude <= CLOUD_SPOT_RADIUS then
            table.insert(list, v)
        end
    end
    table.sort(list, function(a, b)
        return (a.Position - pos).Magnitude < (b.Position - pos).Magnitude
    end)
    return list
end

local function CloudSnapshot(c) return { tr = c.Transparency, cc = c.CanCollide } end
local function CloudBroken(c, snap)
    if not c.Parent or not c:IsDescendantOf(Workspace) then return true end
    if c.Transparency - snap.tr >= 0.3 then return true end
    if snap.cc and not c.CanCollide then return true end
    return false
end

-- Golpe "real": el cliente del juego es quien dispara RegisterAttack/RegisterHit.
-- Miramos a la nube, apuntamos la camara y mandamos un clic izquierdo de verdad.
local VirtualInputManager = game:GetService("VirtualInputManager")
local CLOUD_STAND_DIST = 5       -- studs de distancia horizontal a la nube al golpear
local CLOUD_USE_REMOTE = false   -- true = ademas dispara el remote a mano (ya vimos que solo no funciona)

local function ClickCloud(cloud, combo)
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local cam = Workspace.CurrentCamera
    if not hrp or not cam or not cloud.Parent then return end

    -- Mirar hacia la nube (solo rotacion, sin moverse)
    local flat = Vector3.new(cloud.Position.X, hrp.Position.Y, cloud.Position.Z)
    if (flat - hrp.Position).Magnitude > 0.5 then
        hrp.CFrame = CFrame.lookAt(hrp.Position, flat)
    end
    -- Camara apuntando a la nube
    cam.CameraType = Enum.CameraType.Scriptable
    cam.CFrame = CFrame.lookAt(hrp.Position + Vector3.new(0, 4, 0) - hrp.CFrame.LookVector * 10, cloud.Position)

    local v, onScreen = cam:WorldToViewportPoint(cloud.Position)
    local x = onScreen and v.X or cam.ViewportSize.X / 2
    local y = onScreen and v.Y or cam.ViewportSize.Y / 2

    pcall(function()
        VirtualInputManager:SendMouseButtonEvent(x, y, 0, true, game, 0)
        task.wait(0.05)
        VirtualInputManager:SendMouseButtonEvent(x, y, 0, false, game, 0)
    end)
    pcall(function()
        local tool = char:FindFirstChildOfClass("Tool")
        if tool then tool:Activate() end
    end)

    if CLOUD_USE_REMOTE then
        pcall(function()
            local net = ReplicatedStorage.Modules.Net
            net["RE/RegisterAttack"]:FireServer(combo == 4 and 1 or 0.5, combo)
            net["RE/RegisterHit"]:FireServer(cloud)
        end)
    end
end

-- Se acerca a CLOUD_STAND_DIST studs de la nube antes de golpearla (cada vez que pasa a una nueva)
local function StandNear(cloud, base)
    local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not hrp or not cloud.Parent then return end
    local flatCloud = Vector3.new(cloud.Position.X, base.Y, cloud.Position.Z)
    local dir = flatCloud - base
    if dir.Magnitude > CLOUD_STAND_DIST then
        -- Vuelo (tween), sin tp
        TweenTo(CFrame.lookAt(flatCloud - dir.Unit * CLOUD_STAND_DIST, flatCloud))
        hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if hrp then
            local bv = hrp:FindFirstChild("BodyClip") or Instance.new("BodyVelocity")
            bv.Name = "BodyClip"
            bv.MaxForce = Vector3.new(1e9, 1e9, 1e9)
            bv.Velocity = Vector3.zero
            bv.Parent = hrp
        end
    end
end

local function RestoreCamera()
    pcall(function() Workspace.CurrentCamera.CameraType = Enum.CameraType.Custom end)
end

-- ¿Estamos en la zona del cielo normal (donde estan las nubes)?
local function InSkyZone()
    local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not hrp then return false end
    local p = hrp.Position
    local flat = Vector3.new(p.X - SKY_LOW.X, 0, p.Z - SKY_LOW.Z).Magnitude
    return flat < 800 and math.abs(p.Y - SKY_LOW.Y) < 300
end

local function GoUpperSkyInner()
    local t0 = tick()
    SetStatus("Subiendo al cielo (portal)...")
    if SkyPortal(SKY_HIGH, "subir directo") then return true end
    -- Quiza el portal de abajo funciona desde el suelo y nos deja junto a las nubes
    -- Si no estamos en la zona del cielo (ej. nos movieron/tp), ir con el portal del juego.
    -- Nunca volar desde lejos hasta las nubes (eso causaba el vuelo ultra rapido y el kick).
    if not InSkyZone() then
        if not SkyPortal(SKY_LOW, "ir a zona de nubes") and not InSkyZone() then
            SetStatus("Volando recto a la zona de nubes...")
            TweenTo(CFrame.new(SKY_LOW))
        end
        if not InSkyZone() then
            TPLog("CLOUD | no pude llegar a la zona de nubes")
            return false
        end
    end
    -- Si las nubes ya estan despejadas, el portal deja subir sin golpear nada
    if SkyPortal(SKY_HIGH, "despejado, subir sin golpear") then return true end

    local done = {}
    for round = 1, 4 do
        for si, spotPos in ipairs(CLOUD_SPOTS) do
            if not IsActive() or tick() - t0 > 180 then
                TPLog("CLOUD | tiempo agotado o script reiniciado")
                return false
            end
            SetStatus(string.format("Nubes: punto %d/%d (vuelta %d)", si, #CLOUD_SPOTS, round))
            if not InSkyZone() then
                TPLog("CLOUD | salimos de la zona del cielo; se aborta")
                return false
            end
            TweenTo(CFrame.new(spotPos))

            -- Quedarse quieto en el punto
            local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            local bv
            if hrp then
                bv = hrp:FindFirstChild("BodyClip") or Instance.new("BodyVelocity")
                bv.Name = "BodyClip"
                bv.MaxForce = Vector3.new(1e9, 1e9, 1e9)
                bv.Velocity = Vector3.zero
                bv.Parent = hrp
            end
            EquipWeapon("Combat")

            local clouds = GetCloudsNear(spotPos, done)
            TPLog(string.format("CLOUD | punto %d %s | nubes en radio=%d", si, V3(spotPos), #clouds))
            local success = false
            for _, cloud in ipairs(clouds) do
                StandNear(cloud, spotPos)
                local snap = CloudSnapshot(cloud)
                for i = 1, CLOUD_MAX_CLICKS do
                    if not IsActive() then break end
                    if CloudBroken(cloud, snap) then
                        done[cloud] = true
                        TPLog("CLOUD | rota tras " .. (i - 1) .. " clics")
                        break
                    end
                    ClickCloud(cloud, i % 4 + 1)
                    task.wait(ATTACK_INTERVAL)
                    if i % 6 == 0 and SkyPortal(SKY_HIGH, "reintento (punto " .. si .. ")") then
                        success = true
                        break
                    end
                end
                if success then break end
                break  -- solo una nube (un ataque) por zona
            end
            RestoreCamera()
            if bv and bv.Parent then bv:Destroy() end
            local hrpEnd = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            local bcEnd = hrpEnd and hrpEnd:FindFirstChild("BodyClip")
            if bcEnd then bcEnd:Destroy() end
            if success then return true end
            if SkyPortal(SKY_HIGH, "tras punto " .. si) then return true end
        end
    end
    TPLog("CLOUD | no se logro subir en " .. string.format("%.0f", tick() - t0) .. "s")
    return false
end

-- Mientras sube por las nubes se ignora guardar/recoger frutas (rompia el golpe)
local function GoUpperSky()
    local prevHold = getgenv().HoldFruitUntil
    getgenv().HoldFruitUntil = tick() + 600
    local ok, res = pcall(GoUpperSkyInner)
    getgenv().HoldFruitUntil = prevHold or 0
    return ok and res
end

local function EnsureIsland(e)
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp or not e then return end
    -- Cielo de Sea 1: Shanda / Royal Squad / Royal Soldier estan arriba; el resto abajo
    if First_Sea then
        local isUpper = hrp.Position.Y >= SKY_HIGH_MIN_Y
        if SKY_CLIMB_MOBS[e.mon] and not isUpper then
            StopTween()
            GoUpperSky()
            hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            if not hrp then return end
        elseif not UPPER_SKY_MOBS[e.mon] and isUpper then
            StopTween()
            SetStatus("Bajando del cielo (portal)...")
            SkyPortal(SKY_LOW, "bajar")
            hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            if not hrp then return end
        end
    end
    -- Fishman Island: unico lugar de Sea 1 que usa el portal del juego (ida y vuelta).
    if First_Sea then
        local inFishman   = hrp.Position.X > 50000
        local wantFishman = (e.mon == "Fishman Warrior" or e.mon == "Fishman Commando")
        if wantFishman ~= inFishman and tick() - (getgenv().LastPortalTry or 0) > 5 then
            getgenv().LastPortalTry = tick()
            StopTween()
            -- Coordenadas exactas capturadas del juego (remote spy)
            local entryPos = wantFishman and Vector3.new(3864.69, 6.74, -1926.21)
                                          or Vector3.new(61163.85, 11.68, 1819.78)
            local dest = wantFishman and Vector3.new(61163.85, 11.68, 1819.78)
                                      or Vector3.new(3864.69, 6.74, -1926.21)
            SetStatus(wantFishman and "Yendo al portal de agua (Fishman)..." or "Yendo al portal de salida (Fishman)...")
            if (hrp.Position - entryPos).Magnitude > 80 then
                TweenTo(CFrame.new(entryPos + Vector3.new(0, 10, 0)))
                task.wait(0.3)
            end
            SetStatus(wantFishman and "Entrando a Fishman Island..." or "Saliendo de Fishman Island...")
            local ok, res = pcall(function() return CommF_:InvokeServer("requestEntrance", dest) end)
            getgenv().LastPortal = tostring(ok) .. "/" .. tostring(res)
            TPLog("PORTAL Fishman | " .. (wantFishman and "entrar" or "salir") .. " | ok=" .. tostring(ok) .. " res=" .. tostring(res) .. " | from=" .. V3(hrp.Position))
            task.wait(0.8)
            local curHrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            if wantFishman and curHrp and curHrp.Position.X <= 50000 then
                pcall(function() CommF_:InvokeServer("requestEntrance", dest) end)
                task.wait(0.8)
            elseif not wantFishman and curHrp and curHrp.Position.X > 50000 then
                pcall(function() CommF_:InvokeServer("requestEntrance", dest) end)
                task.wait(0.8)
            end
        end
    end
    if Third_Sea and SUBMERGED_MOBS[e.mon] then
        if hrp.Position.Y > -500 then
            TweenTo(CFrame.new(-16269.1016, 29.5177539, 1372.3204))
            task.wait(0.5)
            TPLog("PORTAL Submerged | viaje en submarino | mob=" .. tostring(e.mon) .. " | from=" .. V3(hrp.Position))
            pcall(function()
                local net = ReplicatedStorage:WaitForChild("Modules"):WaitForChild("Net")
                for _ = 1, 2 do
                    net:WaitForChild("RF/SubmarineWorkerSpeak"):InvokeServer("TravelToSubmergedIsland")
                end
            end)
            task.wait(2)
        end
    end
end

function CheckLevel()
    local Lv = LocalPlayer.Data.Level.Value
    local e
    if First_Sea then
        if Lv <= 9 then
            if tostring(LocalPlayer.Team) == "Marines" then
                local npc = (Workspace:FindFirstChild("NPCs") and Workspace.NPCs:FindFirstChild("Marine Leader"))
                    or (ReplicatedStorage:FindFirstChild("NPCs") and ReplicatedStorage.NPCs:FindFirstChild("Marine Leader"))
                e = { mon = "Trainee", quest = "MarineQuest", qlv = 1,
                      cq = (npc and npc:FindFirstChild("HumanoidRootPart") and npc.HumanoidRootPart.CFrame) or CFrame.new(-2655.28, 30.57, 2113.72),
                      cm = CFrame.new(-2768.0, 24.5, 2140.0) }
            else
                e = { mon = "Bandit", quest = "BanditQuest1", qlv = 1,
                      cq = CFrame.new(1051.8, 14.5, 1557.7), cm = CFrame.new(1038.6, 41.3, 1576.5) }
            end
        else
            e = PickQuestEntry(QUEST_DATA.Sea1, Lv)
        end
    elseif Second_Sea then
        e = PickQuestEntry(QUEST_DATA.Sea2, Lv)
    elseif Third_Sea then
        e = PickQuestEntry(QUEST_DATA.Sea3, Lv)
    end
    if not e then return end

    -- NPC de la mision: lo que diga el juego; respaldo = coordenadas guardadas
    local cq = GetQuestNPCCFrame(e.quest, e.cq) or e.cq
    -- Mob: en Sea 1 (rework) manda el spawn real; en el resto, el dato guardado y si falta, el spawn real
    local cm = e.cm
    if First_Sea or not cm then
        cm = FindMobCFrame(e.mon, cm) or cm
    end
    if not cm then
        if SUBMERGED_MOBS[e.mon] then
            SetStatus("Viajando a Submerged Island...")
            EnsureIsland({ mon = e.mon, cq = CFrame.new(0, 0, 0) })
            return
        end
        cm = AREA_FALLBACK[e.mon]
        if not cm then
            SetStatus("No encuentro spawn de " .. e.mon)
            return
        end
        SetStatus("Yendo a la isla de " .. e.mon .. "...")
    end
    cq = cq or cm

    -- Titulo de la mision tal como lo muestra el juego (ej. "Bandits", "Mil. Soldier")
    local info = GetQuestInfo(e.quest, e.qlv)
    Ms, NameQuest, QuestLv = e.mon, e.quest, e.qlv
    -- Proximas misiones (para el panel expandido)
    do
        local list = First_Sea and QUEST_DATA.Sea1 or (Second_Sea and QUEST_DATA.Sea2 or QUEST_DATA.Sea3)
        local nxt = {}
        for i, q in ipairs(list) do
            if q.mon == e.mon and q.qlv == e.qlv then
                for j = i + 1, math.min(i + 2, #list) do
                    table.insert(nxt, list[j].mon .. " (Lv " .. tostring(list[j - 1].upper + 1) .. ")")
                end
                break
            end
        end
        getgenv().UpcomingQuests = table.concat(nxt, " > ")
    end
    NameMon = (info and info.Name) or e.mon
    CFrameQ, CFrameMon = cq, cm
    EnsureIsland({ mon = e.mon, cq = cq })
end

--====================================================================
-- 6. LOGICA DE PROGRESO AUTOMATICO (BANANA + QUANTUM):
--    - Sea 1: Combat hasta Lv 700 -> Ice Admiral -> Sea 2
--    - Sea 2: Combat hasta Lv 1200 -> 2 Raids -> Dragon Breath
--             -> Subir a Lv 1500 -> Bartilo + Trevor + Don Swan + rip_indra -> Sea 3
--    - Sea 3: Subir hasta Lv 2800
--====================================================================
--====================================================================
-- ESTILOS DE COMBATE (Sea 1, 2 y 3): comprarlos y subirlos a maestria 450
-- Lista y posiciones de los maestros tomadas de la config de Banana.
-- Compra: vuela (tween) hasta el NPC y llama al remote. Sin tp (solo portales del juego).
--====================================================================
local MELEE_TARGET = 450
local MELEE_BUY_COOLDOWN = 600   -- segundos entre intentos de compra del mismo estilo
local MELEES = {
    -- Sea 1
    { name = "Black Leg",       sea = 1, npc = Vector3.new(-1147.284, 4.752, 3816.326),   buy = { { "BuyBlackLeg" } },      beli = 150000 },
    { name = "Electro",         sea = 1, npc = Vector3.new(-4842.112, 717.670, -2623.149), buy = { { "BuyElectro" } },       beli = 500000 },
    { name = "Fishman Karate",  sea = 1, npc = Vector3.new(61122.652, 18.497, 1568.351),  buy = { { "BuyFishmanKarate" } }, beli = 750000, fishman = true },
    -- Sea 2
    { name = "Dragon Claw",     alt = { "Dragon Breath" }, sea = 2, npc = Vector3.new(699.029, 185.661, 654.895),
      buy = { { "BlackbeardReward", "DragonClaw", "1" }, { "BlackbeardReward", "DragonClaw", "2" } }, frags = 1500 },
    { name = "Superhuman",      sea = 2, npc = Vector3.new(1377.125, 246.542, -5189.951),  buy = { { "BuySuperhuman" } },    beli = 3000000,
      pre = { { "Black Leg", 300 }, { "Electro", 300 }, { "Fishman Karate", 300 } } },
    { name = "Sharkman Karate", sea = 2, npc = Vector3.new(-2599.622, 238.198, -10315.998), buy = { { "BuySharkmanKarate" } }, beli = 2500000, frags = 5000,
      pre = { { "Fishman Karate", 400 } } },
    { name = "Death Step",      sea = 2, npc = Vector3.new(6356.472, 296.100, -6762.771),  buy = { { "BuyDeathStep" } },     beli = 2500000, frags = 5000,
      pre = { { "Black Leg", 400 } } },
    -- Sea 3
    { name = "Electric Claw",   sea = 3, npc = Vector3.new(-10368.514, 331.788, -10134.120), buy = { { "BuyElectricClaw" } }, beli = 3000000, frags = 5000,
      pre = { { "Electro", 400 } } },
    { name = "Dragon Talon",    sea = 3, npc = Vector3.new(-9515.372, 142.130, 5535.089),  buy = { { "BuyDragonTalon" } },   beli = 3000000, frags = 5000,
      pre = { { "Dragon Claw", 400 } } },
    { name = "Godhuman",        sea = 3, npc = Vector3.new(-12463.870, 374.910, -7523.770), buy = { { "BuyGodhuman" } },     beli = 5000000, frags = 5000,
      pre = { { "Superhuman", 400 }, { "Death Step", 400 }, { "Sharkman Karate", 400 }, { "Electric Claw", 400 }, { "Dragon Talon", 400 } } },
    { name = "Sanguine Art",    sea = 3, npc = Vector3.new(-16548.800, 12.000, 412.300),   buy = { { "BuySanguineArt" } },   beli = 5000000, frags = 5000,
      pre = { { "Black Leg", 400 }, { "Electro", 400 }, { "Fishman Karate", 400 }, { "Dragon Claw", 400 } } },
}
-- Nombre real del NPC que vende cada estilo (hay que ir con el, si no la compra falla)
local MELEE_NPC = {
    ["Black Leg"] = "Dark Step Teacher",   ["Electro"] = "Mad Scientist",
    ["Fishman Karate"] = "Water Kung-fu Teacher", ["Dragon Claw"] = "Sabi",
    ["Superhuman"] = "Martial Arts Master", ["Sharkman Karate"] = "Sharkman Teacher",
    ["Death Step"] = "Phoeyu, the Reformed", ["Electric Claw"] = "Previous Hero",
    ["Dragon Talon"] = "Uzoth", ["Godhuman"] = "Ancient Monk", ["Sanguine Art"] = "Shafi",
}
local MeleeByName = {}
for _, m in ipairs(MELEES) do MeleeByName[m.name] = m end
local MeleeBuyNext = {}

local function FindMeleeTool(m)
    local names = { m.name }
    if m.alt then for _, a in ipairs(m.alt) do table.insert(names, a) end end
    local char = LocalPlayer.Character
    for _, n in ipairs(names) do
        local t = (char and char:FindFirstChild(n)) or LocalPlayer.Backpack:FindFirstChild(n)
        if t and t:IsA("Tool") then return t end
    end
    return nil
end

local MELEE_MASTERY_FILE = "MeleeMastery_" .. string.gsub(LocalPlayer.Name, "[^%w_%-]", "_") .. ".txt"
local MeleeMasteryMemory = {}
pcall(function()
    if isfile and isfile(MELEE_MASTERY_FILE) and readfile then
        for line in string.gmatch(readfile(MELEE_MASTERY_FILE), "[^\r\n]+") do
            local k, v = string.match(line, "^(.-)=(%d+)$")
            if k and v then MeleeMasteryMemory[k] = tonumber(v) end
        end
    end
end)

local function SaveMeleeMastery()
    pcall(function()
        if writefile then
            local lines = {}
            for k, v in pairs(MeleeMasteryMemory) do
                table.insert(lines, tostring(k) .. "=" .. tostring(v))
            end
            writefile(MELEE_MASTERY_FILE, table.concat(lines, "\n"))
        end
    end)
end

local function MeleeLevel(tool)
    if not tool then return 0 end
    local val = 0
    pcall(function()
        local lvObj = tool:FindFirstChild("Level") or tool:FindFirstChild("Mastery")
        if lvObj and lvObj.Value then
            val = tonumber(lvObj.Value) or 0
        elseif tool:GetAttribute("Level") then
            val = tonumber(tool:GetAttribute("Level")) or 0
        elseif tool:GetAttribute("Mastery") then
            val = tonumber(tool:GetAttribute("Mastery")) or 0
        end
    end)
    return val
end

local function GetCurrentOwnedMelee()
    for _, m in ipairs(MELEES) do
        local t = FindMeleeTool(m)
        if t then
            local lvl = MeleeLevel(t)
            if lvl > (MeleeMasteryMemory[m.name] or 0) then
                MeleeMasteryMemory[m.name] = lvl
                SaveMeleeMastery()
            end
            return m, t, math.max(lvl, MeleeMasteryMemory[m.name] or 0)
        end
    end
    return nil, nil, 0
end

local function GetSavedMastery(styleName)
    local def = MeleeByName[styleName]
    local t = def and FindMeleeTool(def)
    local cur = t and MeleeLevel(t) or 0
    local mem = MeleeMasteryMemory[styleName] or 0
    if cur > mem then
        MeleeMasteryMemory[styleName] = cur
        SaveMeleeMastery()
        return cur
    end
    return mem
end

-- Prioridad inicial: Combat si no hay estilo superior; si ya hay un estilo, entrenarlo hasta 450
local trainCache, trainAt = nil, 0
local function GetMeleeStyle()
    if tick() - trainAt > 2 then
        trainAt = tick()
        trainCache = nil
        local curM, curT, curLvl = GetCurrentOwnedMelee()
        local prog = {}
        for _, m in ipairs(MELEES) do
            local lvl = GetSavedMastery(m.name)
            if (curM and curM.name == m.name) or lvl > 0 then
                table.insert(prog, m.name .. " " .. lvl .. "/" .. MELEE_TARGET)
            end
        end
        if curT then
            trainCache = curT.Name
        end
        getgenv().MeleeProgress = (#prog > 0) and table.concat(prog, " | ") or "Combat (inicial)"
    end
    if trainCache then return trainCache end
    return (Second_Sea and HasTool("Dragon Breath")) and "Dragon Breath" or "Combat"
end

local function MeleePrereqsOk(m)
    if not m.pre then return true end
    for _, req in ipairs(m.pre) do
        if GetSavedMastery(req[1]) < req[2] then return false end
    end
    return true
end

local function GoBuyMelee(m)
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    StopTween()
    SetStatus("Comprando estilo: " .. m.name)
    TPLog("MELEE | yendo a comprar " .. m.name .. " | sea=" .. tostring(m.sea))
    getgenv().LastMeleeBuy = m.name .. " -> en camino"

    -- Cielo superior (Sea 1): bajar por la puerta antes de ir a cualquier lado
    if First_Sea and hrp.Position.Y >= SKY_HIGH_MIN_Y then
        SkyPortal(SKY_LOW, "bajar para comprar " .. m.name)
        hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if not hrp or hrp.Position.Y >= SKY_HIGH_MIN_Y then return end
    end

    -- Fishman Island: volar primero a la entrada del portal de agua y luego usar requestEntrance
    local fishDest = Vector3.new(61163.85, 11.68, 1819.78)
    local fishOut  = Vector3.new(3864.69, 6.74, -1926.21)
    local function UsePortal(entryPos, dest, expectInside)
        getgenv().LastPortalTry = tick()
        for attempt = 1, 3 do
            local h = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            if not h then return false end
            if (h.Position - entryPos).Magnitude > 80 then
                SetStatus("Yendo al portal de agua (" .. (expectInside and "entrada" or "salida") .. ")...")
                TweenTo(CFrame.new(entryPos + Vector3.new(0, 10, 0)))
                task.wait(0.3)
            end
            local ok, res = pcall(function() return CommF_:InvokeServer("requestEntrance", dest) end)
            TPLog("PORTAL Melee intento " .. attempt .. " | " .. m.name .. " | ok=" .. tostring(ok) .. " res=" .. tostring(res))
            task.wait(1)
            h = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            if h then
                local nowInside = h.Position.X > 50000
                if nowInside == expectInside then
                    return true
                end
            end
        end
        return false
    end
    local inFishman = hrp.Position.X > 50000
    if m.fishman and not inFishman then
        local entered = UsePortal(fishOut, fishDest, true)
        if not entered then
            TPLog("MELEE | " .. m.name .. " | no se pudo entrar por el portal de agua; abortando para no volar 60k studs")
            SetStatus("No se pudo entrar al portal de Fishman Island")
            return
        end
    end

    hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    -- Buscar al NPC real que vende el estilo
    local npcName = MELEE_NPC[m.name]
    local function FindNpcPart()
        local myHrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        local best, bestD = nil, math.huge
        for _, folder in ipairs({ Workspace:FindFirstChild("NPCs"), ReplicatedStorage:FindFirstChild("NPCs") }) do
            if folder then
                for _, n in ipairs(folder:GetChildren()) do
                    local loaded = n:GetAttribute("NPCLoaded")
                    local ready = (loaded == nil) or (loaded and n:GetAttribute("NPCReady"))
                    if n.Name == npcName and ready then
                        local part = n:FindFirstChild("HumanoidRootPart") or n.PrimaryPart or n:FindFirstChildWhichIsA("BasePart")
                        if part then
                            local d = myHrp and (part.Position - myHrp.Position).Magnitude or 0
                            if d < bestD then best, bestD = part, d end
                        end
                    end
                end
            end
        end
        if not best then
            -- Plan B (igual que Banana): pedirle el NPC al NPCManager del juego
            pcall(function()
                local mgr = require(ReplicatedStorage:WaitForChild("NPCManager", 2))
                local list = mgr.getNPCsByName(npcName)
                local inst = list and list[1] and list[1]._modelState and list[1]._modelState._instance
                if inst then
                    best = inst:FindFirstChild("HumanoidRootPart") or inst.PrimaryPart or inst:FindFirstChildWhichIsA("BasePart")
                end
            end)
        end
        return best
    end

    -- Volar a la zona del NPC (para que cargue) y luego pegarse a el; comprar solo si estamos cerca
    TweenTo(CFrame.new(m.npc + Vector3.new(0, 3, 4)))
    local bought = false
    for _ = 1, 8 do
        if not IsActive() then return end
        local part = FindNpcPart()
        local h = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        TPLog("MELEE | " .. m.name .. " | NPC " .. tostring(npcName) .. (part and (" a " .. string.format("%.0f", h and (h.Position - part.Position).Magnitude or -1) .. " studs") or " no encontrado"))
        if part and h then
            if (h.Position - part.Position).Magnitude > 8 then
                TweenTo(part.CFrame * CFrame.new(0, 4, 4))
                h = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            end
            if h and (h.Position - part.Position).Magnitude <= 10 then
                for _, args in ipairs(m.buy) do
                    local ok, res = pcall(function() return CommF_:InvokeServer(unpack(args)) end)
                    TPLog("MELEE | " .. m.name .. " | " .. tostring(args[1]) .. " ok=" .. tostring(ok) .. " res=" .. tostring(res))
                    task.wait(0.3)
                end
                bought = true
                break
            end
        end
        task.wait(0.5)
    end
    if not bought then
        TPLog("MELEE | " .. m.name .. " | no se encontro/alcanzo al NPC '" .. tostring(npcName) .. "'; no se compra")
    end

    if m.fishman then UsePortal(fishDest, fishOut, false) end
    getgenv().LastMeleeBuy = m.name .. " -> " .. tostring(FindMeleeTool(m) ~= nil)
end

-- Siguiente estilo del Sea actual que ya se puede comprar (nil si no hay)
-- Regla: si tienes Combat, busca el primer estilo superior que puedas pagar;
-- si ya tienes un estilo superior, NO cambia hasta que llegue a MELEE_TARGET (450)
local function NextBuyCandidate()
    local sea = First_Sea and 1 or (Second_Sea and 2 or 3)
    local data = LocalPlayer:FindFirstChild("Data")
    local beliV = data and data:FindFirstChild("Beli")
    local fragV = data and data:FindFirstChild("Fragments")
    local beli  = beliV and tonumber(beliV.Value) or nil
    local frags = fragV and tonumber(fragV.Value) or nil

    local curM, _, curLvl = GetCurrentOwnedMelee()
    if curM and curLvl < MELEE_TARGET then
        getgenv().MeleeBuyInfo = curM.name .. " entrenando (" .. curLvl .. "/" .. MELEE_TARGET .. ")"
        return nil
    end

    local info
    for _, m in ipairs(MELEES) do
        local savedLvl = GetSavedMastery(m.name)
        if m.sea == sea and not FindMeleeTool(m) and savedLvl < MELEE_TARGET then
            if tick() < (MeleeBuyNext[m.name] or 0) then
                info = info or (m.name .. ": esperando para reintentar")
            elseif beli and beli < (m.beli or 0) then
                info = info or (m.name .. ": falta beli (" .. beli .. "/" .. (m.beli or 0) .. ")")
            elseif frags and frags < (m.frags or 0) then
                info = info or (m.name .. ": faltan fragmentos (" .. frags .. "/" .. (m.frags or 0) .. ")")
            elseif not MeleePrereqsOk(m) then
                info = info or (m.name .. ": faltan estilos previos")
            else
                return m
            end
        end
    end
    getgenv().MeleeBuyInfo = info or "todos los estilos de este Sea en 450"
    return nil
end

-- Prioridad ALTA: si hay un estilo para comprar, se va a comprar antes de seguir farmeando
local function MaybeBuyMelees()
    local m = NextBuyCandidate()
    if not m then
        if tick() - (getgenv().LastMeleeInfoLog or 0) > 60 then
            getgenv().LastMeleeInfoLog = tick()
            TPLog("MELEE | sin compra: " .. tostring(getgenv().MeleeBuyInfo))
        end
        return false
    end
    MeleeBuyNext[m.name] = tick() + MELEE_BUY_COOLDOWN
    GoBuyMelee(m)
    return true
end

local FruitTries = setmetatable({}, { __mode = "k" })
local MAX_FRUIT_DIST = 12000  -- ~66 s de vuelo; mas lejos se ignora

local function IsSpawnedFruitObj(obj)
    if not obj then return false end
    local n = obj.Name
    if string.find(n, "Dealer") or string.find(n, "Tree") or string.find(n, "Spawner") then
        return false
    end
    if obj:IsA("Tool") then
        return obj.ToolTip == "Blox Fruit" or string.find(n, "Fruit", 1, true) ~= nil
    elseif obj:IsA("Model") then
        -- Frutas que spawnean naturalmente suelen ser Model ("Fruit " o "<Nombre> Fruit") con Handle/TouchInterest
        if n == "Fruit " or string.find(n, "Fruit", 1, true) then
            local part = obj:FindFirstChild("Handle") or obj:FindFirstChild("Fruit") or obj.PrimaryPart
            if part and part:IsA("BasePart") then
                return not obj:FindFirstChildOfClass("Humanoid")
            end
        end
    end
    return false
end

local function FindWorldFruit(hrp)
    local best, bestHandle, bestDist = nil, nil, math.huge
    local containers = { Workspace }
    local fruitsFolder = Workspace:FindFirstChild("Fruits")
    if fruitsFolder then table.insert(containers, fruitsFolder) end

    for _, container in ipairs(containers) do
        for _, child in ipairs(container:GetChildren()) do
            if IsSpawnedFruitObj(child) and (FruitTries[child] or 0) < 4 then
                local handle = child:FindFirstChild("Handle")
                    or child:FindFirstChild("Fruit")
                    or (child:IsA("Model") and child.PrimaryPart)
                    or child:FindFirstChildWhichIsA("BasePart")
                if handle and handle:IsA("BasePart") then
                    local d = (handle.Position - hrp.Position).Magnitude
                    if d < bestDist and d <= MAX_FRUIT_DIST then
                        best, bestHandle, bestDist = child, handle, d
                    end
                end
            end
        end
    end
    return best, bestHandle
end

-- Hay una fruta suelta esperando? (para interrumpir el farm)
local function FruitAvailable()
    if tick() < (getgenv().HoldFruitUntil or 0) then return false end
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return false end
    return FindWorldFruit(hrp) ~= nil
end

local function KillTargetMob(mob, requireQuestMon)
    if not mob or not mob:FindFirstChild("Humanoid") or not mob:FindFirstChild("HumanoidRootPart") then return end
    local anchorCF = mob.HumanoidRootPart.CFrame
    local hoverCF = anchorCF * CFrame.new(0, PosY, 0)
    TweenTo(hoverCF)

    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local bv = nil
    if hrp then
        bv = hrp:FindFirstChild("BodyClip") or Instance.new("BodyVelocity")
        bv.Name = "BodyClip"
        bv.MaxForce = Vector3.new(1e9, 1e9, 1e9)
        bv.Velocity = Vector3.new(0, 0, 0)
        bv.Parent = hrp
    end

    local nextFruitCheck = 0
    local nextEquip, nextBring = 0, 0
    while IsActive() and mob.Parent and mob.Humanoid.Health > 0
          and (not requireQuestMon or HasQuestActive(requireQuestMon))
          and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid")
          and LocalPlayer.Character.Humanoid.Health > 0 do
        task.wait()
        -- Prioridad: fruta suelta. Se sale del ataque; el bucle principal va por ella y luego vuelve al farm
        if tick() >= nextFruitCheck then
            nextFruitCheck = tick() + 0.5
            if FruitAvailable() or NextBuyCandidate() then break end
        end
        if tick() >= nextEquip then
            nextEquip = tick() + 0.5
            EquipWeapon(GetMeleeStyle())
        end
        local curHrp = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if curHrp then
            -- Solo corregir si se desvio; suave (lerp) en vez de forzar el CFrame cada frame
            if (curHrp.Position - hoverCF.Position).Magnitude > 3 then
                curHrp.CFrame = curHrp.CFrame:Lerp(hoverCF, 0.35)
            end
            curHrp.AssemblyLinearVelocity = Vector3.zero
        end
        if tick() >= nextBring then
            nextBring = tick() + 0.1
            QuantumBringEnemies(mob, anchorCF)
        end
        QuantumFastAttack(mob)
    end

    if bv and bv.Parent then
        bv:Destroy()
    end
end

-- Puzle Sea 1 -> Sea 2 (misma logica que Quantum):
-- Detective (llave) -> puerta de hielo -> Ice Admiral -> viajar
local function HandleSea1ToSea2()
    SetStatus("Desbloqueando Sea 2 (Detective / Ice Admiral)...")
    local progress = CommF_:InvokeServer("DressrosaQuestProgress")
    if type(progress) == "table" and progress.KilledIceBoss then
        SetStatus("Viajando a Sea 2...")
        CommF_:InvokeServer("TravelDressrosa")
        task.wait(3)
        return
    end

    local iceMap = Workspace:FindFirstChild("Map") and Workspace.Map:FindFirstChild("Ice")
    local door = iceMap and iceMap:FindFirstChild("Door")

    if door and door.CanCollide then
        -- Puerta cerrada: conseguir la llave y abrirla
        if not HasTool("Key") then
            SetStatus("Yendo con el Detective por la llave...")
            if LocalPlayer:DistanceFromCharacter(Vector3.new(4852, 6, 719)) < 5 then
                CommF_:InvokeServer("DressrosaQuestProgress", "Detective")
                task.wait(0.5)
            else
                TweenTo(CFrame.new(4852, 6, 719))
            end
        else
            SetStatus("Abriendo la puerta de hielo con la llave...")
            EquipWeapon("Key")
            if HasTool("Key") then
                TweenTo(door.CFrame)
            end
        end
    else
        -- Puerta abierta: matar al Ice Admiral
        local boss = nil
        for _, mob in ipairs(Workspace.Enemies:GetChildren()) do
            if string.find(mob.Name, "Ice Admiral", 1, true)
               and mob:FindFirstChild("Humanoid") and mob.Humanoid.Health > 0 then
                boss = mob
                break
            end
        end
        if boss then
            SetStatus("Matando al Ice Admiral...")
            KillTargetMob(boss)
        else
            SetStatus("Esperando al Ice Admiral...")
            TweenTo(door and door.CFrame or CFrame.new(1347.7, 37.4, -1325.1))
        end
    end
end

local function CheckInRaid()
    local locs = Workspace:FindFirstChild("_WorldOrigin") and Workspace._WorldOrigin:FindFirstChild("Locations")
    if not locs then return false end
    for _, loc in ipairs(locs:GetChildren()) do
        if string.find(loc.Name, "Island ") and LocalPlayer:DistanceFromCharacter(loc.Position) < 3000 then
            return true
        end
    end
    return false
end

local function GetLastRaidIsland()
    local locs = Workspace:FindFirstChild("_WorldOrigin") and Workspace._WorldOrigin:FindFirstChild("Locations")
    if not locs then return nil end
    local maxIdx, best = 0, nil
    for _, loc in ipairs(locs:GetChildren()) do
        if string.find(loc.Name, "Island ") and LocalPlayer:DistanceFromCharacter(loc.Position) < 3000 then
            local idx = tonumber((loc.Name:gsub("Island ", ""))) or 0
            if idx > maxIdx then
                maxIdx, best = idx, loc
            end
        end
    end
    return best
end

local function GetNearestRaidMob()
    local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not hrp then return nil end
    local best, bestDist = nil, math.huge
    for _, mob in ipairs(Workspace.Enemies:GetChildren()) do
        if mob:FindFirstChild("Humanoid") and mob.Humanoid.Health > 0 and mob:FindFirstChild("HumanoidRootPart") then
            local d = (mob.HumanoidRootPart.Position - hrp.Position).Magnitude
            if d < bestDist then
                bestDist, best = d, mob
            end
        end
    end
    return best
end

local function DoRaidStep()
    local raidBtn = nil
    pcall(function()
        raidBtn = Workspace.Map.CircleIsland.RaidSummon2.Button.Main
    end)
    local timerVisible = false
    pcall(function()
        timerVisible = LocalPlayer.PlayerGui.Main.TopHUDList.RaidTimer.Visible
    end)

    if timerVisible or CheckInRaid() then
        SetStatus("Haciendo Flame Raid (Frags: " .. tostring(LocalPlayer.Data.Fragments.Value) .. "/1500)")
        local mob = GetNearestRaidMob()
        if mob then
            KillTargetMob(mob)
        else
            local isl = GetLastRaidIsland()
            if isl then
                TweenTo(isl.CFrame * CFrame.new(0, 60, 0))
            end
        end
        return true
    end

    if HasTool("Special Microchip") then
        if raidBtn and raidBtn:FindFirstChild("ClickDetector") then
            fireclickdetector(raidBtn.ClickDetector)
            task.wait(1)
        else
            TweenTo(CFrame.new(-6438, 250, -4501))
        end
        return true
    end

    if LocalPlayer.Data.Beli.Value >= 100000 then
        CommF_:InvokeServer("RaidsNpc", "Check")
        CommF_:InvokeServer("RaidsNpc", "Select", "Flame")
        SetStatus("Comprando chip de Flame Raid...")
        task.wait(1)
        if HasTool("Special Microchip") then
            return true
        end
    end
    return false
end

local function HandleSea2ToSea3()
    SetStatus("Desbloqueando Sea 3 (Bartilo / Don Swan / rip_indra)...")
    local bartilo = CommF_:InvokeServer("BartiloQuestProgress", "Bartilo")
    if bartilo == 0 then
        local qText = QuestWindowTitle()
        if qText and getgenv().TakenQuestKey == "BartiloQuest:1" then
            local mob = Workspace.Enemies:FindFirstChild("Swan Pirate") or Workspace.Enemies:FindFirstChild("Swan Pirate [Lv. 775]")
            if mob then
                KillTargetMob(mob)
            else
                TweenTo(CFrame.new(932, 121, 1236))
            end
        else
            TweenTo(CFrame.new(-456.28, 73.02, 299.89))
            if qText then
                pcall(function() CommF_:InvokeServer("AbandonQuest") end)
                task.wait(0.3)
            end
            CommF_:InvokeServer("StartQuest", "BartiloQuest", 1)
            getgenv().TakenQuestKey = "BartiloQuest:1"
            task.wait(0.3)
        end
        return
    elseif bartilo == 1 then
        local jeremy = Workspace.Enemies:FindFirstChild("Jeremy") or Workspace.Enemies:FindFirstChild("Jeremy [Lv. 850] [Boss]")
        if jeremy then
            KillTargetMob(jeremy)
        else
            TweenTo(CFrame.new(2099.88, 448.93, 648.99))
        end
        return
    elseif bartilo == 2 then
        local plates = Workspace.Map.Dressrosa:FindFirstChild("BartiloPlates")
        if plates then
            for i = 1, 8 do
                local plate = plates:FindFirstChild("Plate" .. i)
                if plate then
                    TweenTo(plate.CFrame)
                    task.wait(0.25)
                end
            end
        end
        return
    end

    -- Bartilo == 3 -> Trevor + Don Swan + rip_indra
    if CommF_:InvokeServer("TalkTrevor", "1") ~= 0 then
        getgenv().HoldFruitUntil = tick() + 40
        local fruitForTrevor = nil
        local excludedHighValue = {
            "Magnet", "Kitsune", "Dragon", "Leopard", "Yeti",
            "Gas", "Dough", "Spirit", "T-Rex", "Mammoth",
            "Venom", "Control", "Portal", "Buddha", "Rumble"
        }
        local function IsSafeForTrevor(fruitName)
            for _, bad in ipairs(excludedHighValue) do
                if string.find(fruitName, bad, 1, true) then
                    return false
                end
            end
            return true
        end

        -- Prioridad: Quake primero, luego otras frutas $1M+ sin tocar alto valor
        local millionFruits = {
            "Quake-Quake", "Spider-Spider", "Love-Love", "Sound-Sound",
            "Phoenix-Phoenix", "Pain-Pain", "Gravity-Gravity", "Creation-Creation",
            "Blizzard-Blizzard", "Shadow-Shadow"
        }
        for _, v in ipairs(LocalPlayer.Backpack:GetChildren()) do
            if string.find(v.Name, "Fruit") and IsSafeForTrevor(v.Name) then
                fruitForTrevor = v
                break
            end
        end
        if not fruitForTrevor then
            for _, fName in ipairs(millionFruits) do
                local ok = pcall(function() CommF_:InvokeServer("LoadFruit", fName) end)
                if ok then
                    for _, v in ipairs(LocalPlayer.Backpack:GetChildren()) do
                        if string.find(v.Name, "Fruit") and IsSafeForTrevor(v.Name) then
                            fruitForTrevor = v
                            break
                        end
                    end
                    if fruitForTrevor then break end
                end
            end
        end
        if not fruitForTrevor then
            getgenv().HoldFruitUntil = 0
            SetStatus("Esperando fruta $1M+ para Trevor (farmeando)...")
            return false
        end
        TweenTo(CFrame.new(-339.79, 331.86, 643.83))
        LocalPlayer.Character.Humanoid:EquipTool(fruitForTrevor)
        task.wait(0.2)
        CommF_:InvokeServer("TalkTrevor", "1")
        CommF_:InvokeServer("TalkTrevor", "2")
        CommF_:InvokeServer("TalkTrevor", "3")
        getgenv().HoldFruitUntil = 0
        return true
    end

    local zCheck = CommF_:InvokeServer("ZQuestProgress", "Check")
    local zZou   = CommF_:InvokeServer("ZQuestProgress", "Zou")
    if zCheck == 1 and zZou == 0 then
        CommF_:InvokeServer("TravelZou")
        task.wait(3)
        return
    elseif not zCheck then
        local swan = Workspace.Enemies:FindFirstChild("Don Swan") or Workspace.Enemies:FindFirstChild("Don Swan [Lv. 1000] [Boss]")
        if swan then
            KillTargetMob(swan)
        else
            TweenTo(CFrame.new(2288.80, 15.18, 863.03))
        end
        return
    elseif zCheck == 0 then
        local indra = Workspace.Enemies:FindFirstChild("rip_indra")
        if indra then
            KillTargetMob(indra)
        else
            TweenTo(CFrame.new(-1926.78, 12.16, 1739.80))
            CommF_:InvokeServer("ZQuestProgress", "Begin")
        end
        return
    end
end

local function FarmCurrentQuest()
    CheckLevel()
    if not NameQuest or not CFrameQ or not CFrameMon or not NameMon then return end

    -- Estipular mision PRIMERO: no hacer nada hasta tener la mision activa
    if not HasQuestActive(NameMon) then
        if QuestWindowTitle() then
            pcall(function() CommF_:InvokeServer("AbandonQuest") end)
            task.wait(0.3)
        end

        SetStatus("Tomando mision: " .. tostring(NameQuest) .. "...")
        do
            local hrpQ = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            TPLog(string.format("QUEST %s(%s) mob=%s | lv=%s | NPC=%s | MOB=%s | NPC->MOB=%.0f studs | jugador->NPC=%.0f studs",
                tostring(NameQuest), tostring(QuestLv), tostring(Ms), tostring(LocalPlayer.Data.Level.Value),
                V3(CFrameQ.Position), V3(CFrameMon.Position), (CFrameQ.Position - CFrameMon.Position).Magnitude,
                hrpQ and (hrpQ.Position - CFrameQ.Position).Magnitude or -1))
        end
        TweenTo(CFrameQ)
        pcall(function() CommF_:InvokeServer("SetSpawnPoint") end)
        CommF_:InvokeServer("StartQuest", NameQuest, QuestLv)
        getgenv().TakenQuestKey = tostring(NameQuest) .. ":" .. tostring(QuestLv)
        task.wait(0.3)

        for _ = 1, 10 do
            if HasQuestActive(NameMon) then break end
            task.wait(0.1)
        end
        if not HasQuestActive(NameMon) then
            CommF_:InvokeServer("StartQuest", NameQuest, QuestLv)
            getgenv().TakenQuestKey = tostring(NameQuest) .. ":" .. tostring(QuestLv)
            task.wait(0.5)
            if not HasQuestActive(NameMon) then
                SetStatus("No detecto la mision: " .. tostring(NameQuest) .. " | titulo: " .. tostring(getgenv().LastQuestTitle))
                return
            end
        end
    end

    SetStatus("Farmeando " .. tostring(Ms) .. " (" .. tostring(NameQuest) .. ")")

    local found = nil
    for _, mob in ipairs(Workspace.Enemies:GetChildren()) do
        if IsTargetMobName(mob.Name, Ms) and mob:FindFirstChild("Humanoid") and mob.Humanoid.Health > 0 then
            found = mob
            break
        end
    end

    if found then
        SetStatus("Atacando " .. tostring(found.Name))
        KillTargetMob(found, NameMon)
    else
        local spawnCF = CFrameMon
        local spawnsFolder = Workspace:FindFirstChild("_WorldOrigin") and Workspace._WorldOrigin:FindFirstChild("EnemySpawns")
        if spawnsFolder then
            for _, sp in ipairs(spawnsFolder:GetChildren()) do
                if IsTargetMobName(sp.Name, Ms) and sp:IsA("BasePart") then
                    spawnCF = sp.CFrame
                    break
                end
            end
        end
        SetStatus("Esperando spawn de " .. tostring(Ms) .. "...")
        -- Flotar quieto arriba de la zona hasta que reaparezca el mob
        local waitCF = CFrame.new(spawnCF.Position + Vector3.new(0, 60, 0))
        local char = LocalPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if hrp then
            if (hrp.Position - waitCF.Position).Magnitude > 10 then
                TweenTo(waitCF)
            end
            hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            if hrp then
                local bv = hrp:FindFirstChild("BodyClip")
                if not bv then
                    bv = Instance.new("BodyVelocity")
                    bv.Name = "BodyClip"
                    bv.MaxForce = Vector3.new(1e9, 1e9, 1e9)
                    bv.Parent = hrp
                end
                bv.Velocity = Vector3.new(0, 0, 0)
                hrp.AssemblyLinearVelocity = Vector3.zero
            end
        end
    end
end

-- Recoger frutas que aparecen en el mapa (como AutoAfkJoinFruit de Quantum).
-- Las frutas sueltas son Tools directamente en Workspace. Se vuela hasta ellas,
-- se toca el Handle y el bloque "Auto guardar frutas" las guarda despues.
local function CollectSpawnedFruit()
    if tick() < (getgenv().HoldFruitUntil or 0) then return false end
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum or hum.Health <= 0 then return false end
    local fruit, handle = FindWorldFruit(hrp)
    if not fruit then return false end

    FruitTries[fruit] = (FruitTries[fruit] or 0) + 1
    -- Cielo (Sea 1): si el personaje y la fruta no estan en la misma zona (arriba/abajo),
    -- usar la puerta (portal) del juego primero. Nunca volar entre cielo superior y suelo.
    if First_Sea then
        local fruitUp = handle.Position.Y >= SKY_HIGH_MIN_Y
        if (hrp.Position.Y >= SKY_HIGH_MIN_Y) ~= fruitUp then
            StopTween()
            if fruitUp then
                SetStatus("Subiendo por nubes (fruta arriba)...")
                if not GoUpperSky() then return false end
            else
                SetStatus("Bajando por la puerta (fruta abajo)...")
                SkyPortal(SKY_LOW, "fruta " .. tostring(fruit.Name))
            end
            hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            if not hrp then return false end
            if (hrp.Position.Y >= SKY_HIGH_MIN_Y) ~= fruitUp then
                TPLog("FRUTA | no se pudo cambiar de zona; no vuelo entre zonas")
                return false
            end
        end
    end

    SetStatus("Recogiendo fruta: " .. tostring(fruit.Name))
    TweenTo(handle.CFrame)
    for _ = 1, 4 do
        if not fruit.Parent or not fruit:IsDescendantOf(Workspace) then break end
        pcall(function()
            if firetouchinterest then
                firetouchinterest(hrp, handle, 0)
                task.wait(0.1)
                firetouchinterest(hrp, handle, 1)
            end
        end)
        task.wait(0.3)
    end
    getgenv().LastFruitPick = tostring(fruit.Name) .. " -> " .. tostring(not fruit:IsDescendantOf(Workspace))
    return true
end

--====================================================================
-- OBSERVATION V2 (Sea 3, Floating Turtle) - puzzle del Citizen (como Banana/Quantum)
--   0: 50 Forest Pirates | 1: boss Captain Elephant | 2: ir al punto del Ken
--   3: Observation con 5000 de exp (entrenar con Marine Commodore) + Fruit Bowl
-- Todo volando con tween (sin tp). Si algo falla 3 veces se pausa 15 min.
--====================================================================
local Lighting = game:GetService("Lighting")
local OBS2_NPC       = Vector3.new(-12441.5908, 331.4884, -7676.1970)
local OBS2_STEP2     = Vector3.new(-12513.80, 336.167, -9872.91)
local OBS2_PIRATES   = Vector3.new(-13225.81, 428.19, -7753.12)
local OBS2_ELEPHANT  = Vector3.new(-13233, 332, -7626)
local OBS2_COMMODORE = Vector3.new(2490.08, 190.42, -7160.05)
local OBS2_MIN_LEVEL = 1800
local Obs2Fails, Obs2PausedUntil = 0, 0

local function Obs2Info(txt) getgenv().Obs2Info = txt end

local function Obs2FindEnemy(name)
    for _, mob in ipairs(Workspace.Enemies:GetChildren()) do
        if string.find(mob.Name, name, 1, true) and mob:FindFirstChild("Humanoid")
           and mob.Humanoid.Health > 0 and mob:FindFirstChild("HumanoidRootPart") then
            return mob
        end
    end
    return nil
end

local function Obs2Fly(pos, tol)
    local h = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if h and (h.Position - pos).Magnitude > (tol or 12) then
        TweenTo(CFrame.new(pos))
    end
end

-- Toma la mision del Citizen (si hay otra mision puesta, la abandona primero)
local function Obs2TakeQuest()
    local title = QuestWindowTitle()
    if title then
        pcall(function() CommF_:InvokeServer("AbandonQuest") end)
        task.wait(0.4)
    end
    Obs2Fly(OBS2_NPC, 8)
    pcall(function() CommF_:InvokeServer("StartQuest", "CitizenQuest", 1) end)
    task.wait(0.6)
    if not QuestWindowTitle() then
        Obs2Fails += 1
        if Obs2Fails >= 3 then
            Obs2PausedUntil = tick() + 900
            Obs2Fails = 0
            Obs2Info("no pude tomar la mision del Citizen; pausa 15 min")
        end
    else
        Obs2Fails = 0
    end
end

--====================================================================
-- 6B. OBSERVATION HAKI V1 (SABER QUEST LV 200+ + COMPRA EN SKY LV 300+)
--====================================================================
local function HasKenV1()
    local char = LocalPlayer.Character
    if char and (char:HasTag("Ken") or char:FindFirstChild("HasObv") or char:FindFirstChild("KenHaki")) then
        return true
    end
    local ok, st = pcall(function() return CommF_:InvokeServer("KenTalk", "Status") end)
    if ok and st ~= nil and tonumber(string.match(tostring(st), "%d+")) ~= nil then
        return true
    end
    return false
end

local function Obs1Step()
    if not First_Sea then return false end
    local data = LocalPlayer:FindFirstChild("Data")
    local lv   = data and data:FindFirstChild("Level") and data.Level.Value or 1
    local beli = data and data:FindFirstChild("Beli") and data.Beli.Value or 0
    if lv < 200 or HasKenV1() then return false end

    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return false end

    local jungleMap = Workspace:FindFirstChild("Map") and Workspace.Map:FindFirstChild("Jungle")
    local desertMap = Workspace:FindFirstChild("Map") and Workspace.Map:FindFirstChild("Desert")
    local finalPart = jungleMap and jungleMap:FindFirstChild("Final") and jungleMap.Final:FindFirstChild("Part")

    if finalPart and finalPart.CanCollide then
        -- Bajar del cielo si estamos arriba
        if hrp.Position.Y >= SKY_HIGH_MIN_Y then
            SkyPortal(SKY_LOW, "bajar para quest Haki de Vision")
        end

        local questPlates = jungleMap:FindFirstChild("QuestPlates")
        local door = questPlates and questPlates:FindFirstChild("Door")
        if door and door.CanCollide then
            SetStatus("Haki Vision V1: pisando placas de Jungle...")
            for _, plate in ipairs(questPlates:GetChildren()) do
                local btn = plate:FindFirstChild("Button")
                if btn and btn:FindFirstChild("TouchInterest") then
                    TweenTo(btn.CFrame)
                    task.wait(0.2)
                end
            end
            return true
        end

        local burnPart = desertMap and desertMap:FindFirstChild("Burn") and desertMap.Burn:FindFirstChild("Part")
        if burnPart and burnPart.CanCollide then
            if not HasTool("Torch") then
                SetStatus("Haki Vision V1: recogiendo antorcha en Jungle...")
                local torch = jungleMap:FindFirstChild("Torch")
                if torch then TweenTo(torch.CFrame) end
            else
                SetStatus("Haki Vision V1: quemando puerta en Desert...")
                EquipWeapon("Torch")
                TweenTo(CFrame.new(1115, 5, 4351))
                local fire = desertMap.Burn:FindFirstChild("Fire")
                local tObj = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Torch")
                if fire and tObj and tObj:FindFirstChild("Handle") and firetouchinterest then
                    firetouchinterest(tObj.Handle, fire, 0)
                    firetouchinterest(tObj.Handle, fire, 1)
                end
                task.wait(0.3)
            end
            return true
        end

        local okRS, prog = pcall(function() return CommF_:InvokeServer("ProQuestProgress", "RichSon") end)
        if not okRS then return false end

        if prog ~= 0 and prog ~= 1 then
            if not HasTool("Cup") then
                SetStatus("Haki Vision V1: recogiendo copa en Desert...")
                TweenTo(CFrame.new(1112, 5, 4365))
                local cupObj = desertMap and desertMap:FindFirstChild("Cup")
                if cupObj and firetouchinterest then
                    firetouchinterest(cupObj, hrp, 0)
                    firetouchinterest(cupObj, hrp, 1)
                end
                task.wait(0.3)
            else
                SetStatus("Haki Vision V1: llenando copa y hablando con SickMan...")
                EquipWeapon("Cup")
                local cupTool = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Cup")
                if cupTool then
                    pcall(function() CommF_:InvokeServer("ProQuestProgress", "FillCup", cupTool) end)
                    pcall(function() CommF_:InvokeServer("ProQuestProgress", "SickMan") end)
                end
                task.wait(0.3)
            end
            return true
        elseif prog == 0 then
            local mob = nil
            for _, e in ipairs(Workspace.Enemies:GetChildren()) do
                if string.find(e.Name, "Mob Leader", 1, true) and e:FindFirstChild("Humanoid") and e.Humanoid.Health > 0 then
                    mob = e
                    break
                end
            end
            if mob then
                SetStatus("Haki Vision V1: derrotando Mob Leader...")
                KillTargetMob(mob, nil)
                return true
            end
            return false
        elseif prog == 1 then
            if not HasTool("Relic") then
                SetStatus("Haki Vision V1: recogiendo Relic...")
                TweenTo(CFrame.new(-1404, 30, 5))
                pcall(function() CommF_:InvokeServer("ProQuestProgress", "RichSon") end)
                task.wait(0.3)
            else
                SetStatus("Haki Vision V1: abriendo puerta de Saber...")
                EquipWeapon("Relic")
                TweenTo(CFrame.new(-1405, 30, 5))
                task.wait(0.5)
            end
            return true
        end
    else
        -- Puerta abierta: derrotar Saber Expert si esta vivo, o comprar Ken V1 en Sky Lv 300+
        local saber = nil
        for _, e in ipairs(Workspace.Enemies:GetChildren()) do
            if string.find(e.Name, "Saber Expert", 1, true) and e:FindFirstChild("Humanoid") and e.Humanoid.Health > 0 then
                saber = e
                break
            end
        end
        if saber then
            SetStatus("Haki Vision V1: derrotando Saber Expert...")
            KillTargetMob(saber, nil)
            return true
        end
        if lv >= 300 and beli >= 750000 then
            SetStatus("Subiendo por nubes para comprar Haki de Vision V1...")
            if hrp.Position.Y < SKY_HIGH_MIN_Y then
                if not GoUpperSky() then
                    return false
                end
            end
            SetStatus("Comprando Haki de Vision V1 en Upper Skylands...")
            TweenTo(CFrame.new(-4607.82, 872.54, -1667.56))
            pcall(function() CommF_:InvokeServer("KenTalk", "Buy") end)
            task.wait(0.5)
            return true
        end
    end
    return false
end

-- Devuelve true si tomo el control este ciclo (el bucle principal no farmea normal)
local function Obs2Step()
    if tick() < Obs2PausedUntil then return false end
    local okP, prog = pcall(function() return CommF_:InvokeServer("CitizenQuestProgress", "Citizen") end)
    if not okP or type(prog) ~= "number" or prog < 0 or prog > 3 then
        Obs2Info("sin puzzle activo o ya completado (" .. tostring(prog) .. ")")
        return false
    end
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return false end
    StopTween()

    if prog == 0 then
        local title = QuestWindowTitle()
        if not (title and string.find(title, "/50%)")) then
            Obs2Info("Paso 1/4: tomando mision (50 Forest Pirates)")
            Obs2TakeQuest()
            return true
        end
        Obs2Info("Paso 1/4: matando Forest Pirates | " .. tostring(title))
        local mob = Obs2FindEnemy("Forest Pirate")
        if mob then
            KillTargetMob(mob, nil)
        else
            Obs2Fly(OBS2_PIRATES + Vector3.new(0, 60, 0), 15)
            task.wait(1)
        end
        return true

    elseif prog == 1 then
        local title = QuestWindowTitle()
        if not (title and string.find(title, "/1%)")) then
            Obs2Info("Paso 2/4: tomando mision (Captain Elephant)")
            Obs2TakeQuest()
            return true
        end
        Obs2Info("Paso 2/4: Captain Elephant | " .. tostring(title))
        local boss = Obs2FindEnemy("Captain Elephant")
        if boss then
            KillTargetMob(boss, nil)
        else
            Obs2Info("Paso 2/4: esperando que aparezca Captain Elephant")
            Obs2Fly(OBS2_ELEPHANT + Vector3.new(0, 60, 0), 15)
            task.wait(2)
        end
        return true

    elseif prog == 2 then
        Obs2Info("Paso 3/4: yendo al punto del Ken")
        Obs2Fly(OBS2_STEP2, 8)
        task.wait(1)
        return true

    else -- prog == 3
        local okS, st = pcall(function() return CommF_:InvokeServer("KenTalk", "Status") end)
        local exp = tonumber((string.gsub(tostring(st), "%D", ""))) or 0
        if exp >= 5000 then
            pcall(function() CommF_:InvokeServer("KenTalk2", "Start") end)
            local data = LocalPlayer:FindFirstChild("Data")
            local beli = data and data:FindFirstChild("Beli") and tonumber(data.Beli.Value) or 0
            local hasAll = HasTool("Fruit Bowl") or (HasTool("Pineapple") and HasTool("Apple") and HasTool("Banana"))
            if beli >= 5000000 and hasAll then
                Obs2Info("Paso 4/4: comprando Observation V2")
                pcall(function() CommF_:InvokeServer("CitizenQuestProgress", "Citizen") end)
                pcall(function() CommF_:InvokeServer("KenTalk2", "Buy") end)
                task.wait(1)
                return true
            elseif beli < 5000000 then
                Obs2Info("Paso 4/4: falta beli (" .. beli .. "/5000000), sigo farmeando")
                return false
            end
            Obs2Info("Paso 4/4: recogiendo frutas (Pineapple, Banana, Apple)")
            for _, spName in ipairs({ "PineappleSpawner", "BananaSpawner", "AppleSpawner" }) do
                local sp = Workspace:FindFirstChild(spName)
                local tool = sp and sp:FindFirstChildOfClass("Tool")
                local handle = tool and tool:FindFirstChild("Handle")
                if handle then
                    TweenTo(handle.CFrame)
                    pcall(function()
                        local h = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                        if h and firetouchinterest then
                            firetouchinterest(h, handle, 0)
                            task.wait(0.1)
                            firetouchinterest(h, handle, 1)
                        end
                    end)
                    task.wait(0.5)
                end
            end
            task.wait(1)
            return true
        end

        -- Entrenar Observation: activar Ken (E) y quedarse junto al Marine Commodore sin atacarlo
        Obs2Info("Paso 4/4: entrenando Observation " .. exp .. "/5000")
        local blur = Lighting:FindFirstChild("Blur")
        local obsOn = blur and blur.Enabled
        local boss = Obs2FindEnemy("Marine Commodore")
        if not obsOn then
            if boss then Obs2Fly((boss.HumanoidRootPart.CFrame * CFrame.new(0, 0, 50)).Position, 20) end
            pcall(function()
                VirtualInputManager:SendKeyEvent(true, "E", false, game)
                VirtualInputManager:SendKeyEvent(false, "E", false, game)
            end)
            task.wait(2)
        elseif not boss then
            Obs2Fly(OBS2_COMMODORE + Vector3.new(0, 60, 0), 15)
            task.wait(1)
        else
            TweenTo(boss.HumanoidRootPart.CFrame * CFrame.new(0, 0, 3))
            task.wait(0.2)
        end
        return true
    end
end

-- BUCLE PRINCIPAL SIN BOTONES
-- Prioridad: 1. Fruta spawneada (siempre) -> 2. Haki -> 3. Estilos de pelea (Combat no requiere 450) -> 4. Nivel / Sea
task.spawn(function()
    while IsActive() and task.wait(0.1) do
        local ok, err = pcall(function()
            DetectSea()
            -- 1. Recolectar frutas spawneadas o tiradas SIEMPRE activo
            if CollectSpawnedFruit() then return end

            local lv    = LocalPlayer.Data.Level.Value
            local frags = LocalPlayer.Data.Fragments.Value

            if First_Sea then
                -- 2. Haki de Vision V1 siempre principal
                if lv >= 200 and Obs1Step() then return end

                -- 3. Estilos de pelea apenas tengas dinero (si es Combat inicial) o maestria >= 450
                if CoreAbilitiesUnlocked() and MaybeBuyMelees() then return end

                -- 4. Progresion de Sea 1 -> Sea 2 / Farm de nivel
                if lv >= 700 then
                    HandleSea1ToSea2()
                else
                    FarmCurrentQuest()
                end
            elseif Second_Sea then
                -- Estilos de pelea apenas tengas dinero/frags y maestria lista
                if MaybeBuyMelees() then return end

                if lv >= 1200 and not HasTool("Dragon Breath") then
                    if frags >= 1500 then
                        SetStatus("Comprando Dragon Breath...")
                        CommF_:InvokeServer("BlackbeardReward", "DragonClaw", "1")
                        CommF_:InvokeServer("BlackbeardReward", "DragonClaw", "2")
                        task.wait(0.5)
                    else
                        if DoRaidStep() then
                            return
                        end
                    end
                end

                if lv >= 1500 and HasTool("Dragon Breath") then
                    if HandleSea2ToSea3() == false then
                        FarmCurrentQuest()
                    end
                else
                    FarmCurrentQuest()
                end
            elseif Third_Sea then
                if lv >= OBS2_MIN_LEVEL and Obs2Step() then return end
                if MaybeBuyMelees() then return end
                if lv < MAX_LEVEL then
                    FarmCurrentQuest()
                else
                    SetStatus("Nivel maximo 2800 alcanzado!")
                end
            end
        end)
        if not ok then
            SetStatus("ERR: " .. tostring(err))
        end
    end
end)
