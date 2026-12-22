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

--====================================================================
-- CARPETA PROPIA: todos los archivos del script viven en workspace/Auto2800/
-- (si el ejecutor no soporta carpetas, usa la raiz como antes)
--====================================================================
local A2800 = { Dir = "Auto2800" }
pcall(function()
    if makefolder and isfolder then
        if not isfolder(A2800.Dir) then makefolder(A2800.Dir) end
        if not isfolder(A2800.Dir) then A2800.Dir = nil end
    else
        A2800.Dir = nil
    end
end)
function A2800.Path(name)
    return A2800.Dir and (A2800.Dir .. "/" .. name) or name
end
-- Mueve los archivos viejos de la raiz a la carpeta (una sola vez, sin pisar los nuevos).
-- Asi no se pierde la espera de 2 h del roll, el estado de raids, los tiempos, etc.
function A2800.Migrate(new)
    pcall(function()
        if not (A2800.Dir and isfile and readfile and writefile) then return end
        local name = string.match(new, "[^/]+$")
        if isfile(name) and not isfile(new) then
            writefile(new, readfile(name))
            if delfile then delfile(name) end
        end
    end)
end

-- Desconectar las conexiones de la ejecucion anterior
for _, c in ipairs(getgenv().Auto2800Conns or {}) do pcall(function() c:Disconnect() end) end
getgenv().Auto2800Conns = {}
function A2800.Track(conn)
    table.insert(getgenv().Auto2800Conns, conn)
    return conn
end

-- InvokeServer con limite de tiempo: si el servidor no responde, no deja el script trabado para siempre
function A2800.Invoke(remote, timeout, ...)
    local args = table.pack(...)
    local done, ok, res = false, false, nil
    task.spawn(function()
        ok, res = pcall(function() return remote:InvokeServer(table.unpack(args, 1, args.n)) end)
        done = true
    end)
    local t0 = tick()
    while not done and tick() - t0 < timeout do task.wait(0.1) end
    if not done then return false, "timeout" end
    return ok, res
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
    task.spawn(pcall, function()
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

--====================================================================
-- REGISTRO DE REMOTES (para saber cual dispara el "Security kick")
-- Guarda las ultimas llamadas del script en Auto2800/Remotes_<cuenta>.txt (con la posicion).
-- Tras un kick, la ULTIMA linea de ese archivo es la sospechosa.
-- No usa hooks: solo anota las llamadas que hace este mismo script.
--====================================================================
do
    local lp = game:GetService("Players").LocalPlayer
    local file = A2800.Path("Remotes_" .. string.gsub(lp.Name, "[^%w_%-]", "_") .. ".txt")
    local ring, seen = {}, {}
    local function fmt(v, depth)
        if type(v) == "table" and (depth or 0) < 1 then
            local t = {}
            for k, x in pairs(v) do t[#t + 1] = tostring(k) .. "=" .. fmt(x, 1) end
            return "{" .. table.concat(t, ",") .. "}"
        end
        return tostring(v)
    end
    function A2800.RLog(name, method, ...)
        if getgenv().LOGS ~= true then return end   -- apagado: no formatea ni escribe
        local args = table.pack(...)
        pcall(function()
            local parts = {}
            for i = 1, args.n do parts[i] = fmt(args[i]) end
            local call = name .. ":" .. method .. "(" .. table.concat(parts, ", ") .. ")"
            -- misma llamada repetida en menos de 60 s: no se anota (para no llenar el archivo)
            if seen[call] and os.time() - seen[call] < 60 then return end
            seen[call] = os.time()
            local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
            local pos = hrp and string.format("(%d,%d,%d)", hrp.Position.X, hrp.Position.Y, hrp.Position.Z) or "?"
            ring[#ring + 1] = os.date("%H:%M:%S") .. " | " .. call .. " | pos=" .. pos
            if #ring > 60 then table.remove(ring, 1) end
            if writefile then writefile(file, table.concat(ring, "\n") .. "\n") end
        end)
    end
    function A2800.Wrap(remote, name)
        return {
            Real = remote,
            InvokeServer = function(_, ...)
                A2800.RLog(name, "InvokeServer", ...)
                local args = table.pack(...)
                local out
                task.spawn(function()
                    out = table.pack(pcall(function() return remote:InvokeServer(table.unpack(args, 1, args.n)) end))
                end)
                local t0 = tick()
                while not out and tick() - t0 < 15 do task.wait() end
                if not out then error("timeout " .. name .. " " .. tostring(args[1]), 0) end
                if not out[1] then error(out[2], 0) end
                return table.unpack(out, 2, out.n)
            end,
            FireServer   = function(_, ...) A2800.RLog(name, "FireServer", ...)   return remote:FireServer(...) end,
        }
    end
end

local CommF_ = A2800.Wrap(ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("CommF_"), "CommF_")
local CommE_ = A2800.Wrap(ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("CommE"), "CommE")

-- Configuracion interna automatica
local TweenSpeedMin   = 150
local TweenSpeedMax   = 170
local TweenSpeed      = 170
local PosY            = 18    -- altura sobre el mob (Quantum: 18, limitado a 5-25)
local BringRadius     = 250   -- radio de bring (Quantum: 250)
local ATTACK_PATTERN = { 0.4, 0.3, 0.5 }
local attackPatternIndex = 1
local MAX_LEVEL       = 2800

-- ORBITA: al atacar, el personaje da vueltas lentas alrededor del mob (y de los que trae el bring)
-- en vez de quedarse quieto encima. El radio varia suavemente entre MIN y MAX.
local ORBIT_ENABLED       = true
local ORBIT_RADIUS_MIN    = 10    -- studs
local ORBIT_RADIUS_MAX    = 20    -- studs
local ORBIT_SPEED         = 1     -- rad/s (~6.3 s por vuelta completa); mas bajo = mas lento
local ORBIT_RADIUS_PERIOD = 12    -- s que tarda el radio en ir de MIN a MAX y volver

--====================================================================
-- AJUSTES DEL MODO RAPIDO A SEA 3 (lo unico que normalmente tocas)
--====================================================================
local CFG = {
    -- true  = NO hace raid de fragmentos ni compra Dragon: sigue farmeando y viaja a Sea 3 al llegar a Lv 1500
    -- false = hace la Flame Raid (logica nueva) hasta juntar 1500 frags y compra Dragon antes de Sea 3
    SKIP_FRAGMENTS = true,

    -- Codigos 2x EXP: un solo pool para todos los Seas (ya no se parte por mitades)
    EXP_SEA1_CODES = 3,    -- cuantos codigos gastar en Sea 1 (0 = guardarlos para Sea 2)
    EXP_SEA1_LEVEL = 450,  -- desde que nivel gastarlos en Sea 1
    EXP_SEA3_RESERVE = 0,  -- cuantos codigos dejar para Sea 3 (0 = gastar todo en Sea 2 primero)
    EXP_CODE_MINUTES = 15, -- duracion que se asume por codigo si el juego no deja ver el 2x
    EXP_REDEEM_ALL_AT_ONCE = false, -- true = canjea todos seguidos (solo si en tu juego el tiempo se ACUMULA)

    RAID_NAME = "Flame",

    -- Igual que Yeo Hub (Xeno). false = logica anterior del farm
    XENO_ATTACK = true,   -- cada frame, rango 5000
    XENO_BRING  = true,   -- mobs alrededor de ti

    -- Velocidad de vuelo (studs/s): dentro de una isla y entre islas
    SPEEDS = { 170 },       -- velocidad de vuelo fija
}

-- El boton de la UI guarda su estado en un archivo (el script se reinicia al cambiar de Sea)
local RAID_FILE = A2800.Path("RaidToggle_" .. string.gsub(LocalPlayer.Name, "[^%w_%-]", "_") .. ".txt")
A2800.Migrate(RAID_FILE)
pcall(function()
    if isfile and readfile and isfile(RAID_FILE) then
        local v = string.match(readfile(RAID_FILE), "[01]")
        if v then CFG.SKIP_FRAGMENTS = (v == "0") end   -- archivo: 1 = raids activadas, 0 = apagadas
    end
end)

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
local LOW_GFX    = false   -- false = desactiva todo este bloque
local DISABLE_3D = getgenv().DISABLE_3D == true   -- se cambia desde el loader: true = pantalla sin 3D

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

-- Funciona aunque LOW_GFX sea false; con false vuelve a activar el 3D
pcall(function() RunService:Set3dRenderingEnabled(not DISABLE_3D) end)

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
        A2800.Track(Workspace.DescendantAdded:Connect(LowGfx))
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
local ERR_FILE = A2800.Path("Auto2800_Errores_" .. string.gsub(LocalPlayer.Name, "[^%w_%-]", "_") .. ".txt")
A2800.Migrate(ERR_FILE)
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
        if os.time() < (getgenv().Exp2xEpoch or 0) then
            return true   -- temporizador propio del ultimo codigo canjeado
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

    local vpX, vpY = 1000, 700
    pcall(function()
        local vp = Workspace.CurrentCamera.ViewportSize
        vpX, vpY = vp.X, vp.Y
    end)
    local CARD_W      = math.clamp(vpX - 24, 380, 590)
    local CX          = 84   -- el contenido empieza a la derecha del logo
    local COLLAPSED_H = 110
    local PANEL_H     = math.clamp(vpY - 200, 220, 340)
    local expanded    = false

    -- Colores del texto enriquecido
    local C_HEAD = "rgb(168,120,225)"   -- violeta apagado
    local C_OK   = "rgb(120,215,170)"
    local C_NOW  = "rgb(226,62,96)"     -- carmesi
    local C_DIM  = "rgb(118,108,138)"
    local C_TXT  = "rgb(214,206,228)"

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
        local hasDragon = HasItem("Dragon Breath") or HasItem("Dragon Claw")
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
            { CFG.SKIP_FRAGMENTS and "Sea 2: raids apagadas (sin Dragon)" or "Sea 2: Flame Raid (1500 frags) y comprar Dragon Breath",         sea > 2 or hasDragon or CFG.SKIP_FRAGMENTS },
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

    local IRON = Color3.fromRGB(104, 96, 120)

    -- Tarjeta: esquinas casi rectas, metal oscuro
    local card = Instance.new("Frame")
    card.Size = UDim2.new(0, CARD_W, 0, COLLAPSED_H)
    card.Position = UDim2.new(0.5, -CARD_W / 2, 0, 10)
    card.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    card.BackgroundTransparency = 0.03
    card.BorderSizePixel = 0
    card.ClipsDescendants = true
    card.Parent = sg

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 3)
    corner.Parent = card

    local bgGrad = Instance.new("UIGradient")
    bgGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(20, 15, 26)),
        ColorSequenceKeypoint.new(0.6, Color3.fromRGB(8, 6, 12)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(2, 2, 5))
    })
    bgGrad.Rotation = 90
    bgGrad.Parent = card

    local stroke = Instance.new("UIStroke")
    stroke.Thickness = 2.5
    stroke.Parent = card

    local strokeGrad = Instance.new("UIGradient")
    strokeGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0.0, Color3.fromRGB(100, 92, 116)),
        ColorSequenceKeypoint.new(0.3, Color3.fromRGB(12, 9, 16)),
        ColorSequenceKeypoint.new(0.55, Color3.fromRGB(165, 26, 58)),
        ColorSequenceKeypoint.new(0.8, Color3.fromRGB(12, 9, 16)),
        ColorSequenceKeypoint.new(1.0, Color3.fromRGB(100, 92, 116))
    })
    strokeGrad.Parent = stroke

    -- Humo sombrio (detras de todo el contenido): bolas grandes y casi transparentes que suben y se disuelven
    local smoke = Instance.new("Frame")
    smoke.Size = UDim2.new(1, 0, 1, 0)
    smoke.BackgroundTransparency = 1
    smoke.BorderSizePixel = 0
    smoke.ClipsDescendants = true
    smoke.Active = false
    smoke.Parent = card

    local SMOKE_COLORS = {
        Color3.fromRGB(92, 84, 110), Color3.fromRGB(60, 42, 96),
        Color3.fromRGB(74, 70, 84), Color3.fromRGB(120, 30, 56),
    }
    local puffs = {}
    for i = 1, 12 do
        local f = Instance.new("Frame")
        f.AnchorPoint = Vector2.new(0.5, 0.5)
        f.BorderSizePixel = 0
        f.BackgroundColor3 = SMOKE_COLORS[(i % #SMOKE_COLORS) + 1]
        f.BackgroundTransparency = 1
        f.Active = false
        f.Parent = smoke
        local c = Instance.new("UICorner")
        c.CornerRadius = UDim.new(1, 0)
        c.Parent = f
        puffs[i] = { f = f }
    end
    local function ResetPuff(pf, now, stagger)
        pf.life = 3.5 + math.random() * 3
        pf.born = stagger and (now - math.random() * pf.life) or now
        pf.x0 = math.random()
        pf.drift = 0.03 + math.random() * 0.06
        pf.ph = math.random() * 6.28
        pf.s0 = 26 + math.random() * 20
        pf.s1 = 90 + math.random() * 70
        pf.y0 = 1.15
        pf.y1 = -0.1 + math.random() * 0.3
        pf.base = 0.78 + math.random() * 0.1   -- transparencia en el punto mas visible
    end
    for _, pf in ipairs(puffs) do ResetPuff(pf, os.clock(), true) end

    -- Placa interior y esquineros de metal
    local plate = Instance.new("Frame")
    plate.Position = UDim2.new(0, 4, 0, 4)
    plate.Size = UDim2.new(1, -8, 1, -8)
    plate.BackgroundTransparency = 1
    plate.BorderSizePixel = 0
    plate.Active = false
    plate.Parent = card
    local plateStroke = Instance.new("UIStroke")
    plateStroke.Thickness = 1
    plateStroke.Color = Color3.fromRGB(96, 22, 42)
    plateStroke.Transparency = 0.45
    plateStroke.Parent = plate

    local function Bracket(ax, ay)
        local h = Instance.new("Frame")
        h.AnchorPoint = Vector2.new(ax, ay)
        h.Position = UDim2.new(ax, ax == 0 and 4 or -4, ay, ay == 0 and 4 or -4)
        h.Size = UDim2.new(0, 12, 0, 2)
        h.BackgroundColor3 = IRON
        h.BorderSizePixel = 0
        h.Active = false
        h.Parent = card
        local v = h:Clone()
        v.Size = UDim2.new(0, 2, 0, 12)
        v.Parent = card
    end
    Bracket(0, 0) Bracket(1, 0) Bracket(0, 1) Bracket(1, 1)

    -- Logo: emblema de sombra violeta neon (columna izquierda de la cabecera)
    local logoDiv = Instance.new("Frame")
    logoDiv.Position = UDim2.new(0, CX - 8, 0, 12)
    logoDiv.Size = UDim2.new(0, 1, 0, COLLAPSED_H - 24)
    logoDiv.BackgroundColor3 = Color3.fromRGB(110, 24, 46)
    logoDiv.BackgroundTransparency = 0.3
    logoDiv.BorderSizePixel = 0
    logoDiv.Active = false
    logoDiv.Parent = card

    local logoPos = UDim2.new(0, 10, 0, math.floor((COLLAPSED_H - 64) / 2))
    local logo = Instance.new("ImageLabel")
    logo.Position = logoPos
    logo.Size = UDim2.new(0, 64, 0, 64)
    logo.BackgroundTransparency = 1
    logo.BorderSizePixel = 0
    logo.Image = "rbxassetid://123154369436442"
    logo.ScaleType = Enum.ScaleType.Fit
    logo.ZIndex = 2
    logo.Parent = card

    -- Si el logo no carga en 8 s (por ejemplo si ese ID es un Decal y no la imagen), se muestra una "S"
    local logoFallback = Instance.new("TextLabel")
    logoFallback.Position = logoPos
    logoFallback.Size = UDim2.new(0, 64, 0, 64)
    logoFallback.BackgroundTransparency = 1
    logoFallback.Font = Enum.Font.GothamBlack
    logoFallback.TextSize = 44
    logoFallback.TextColor3 = Color3.fromRGB(150, 80, 255)
    logoFallback.Text = "S"
    logoFallback.Visible = false
    logoFallback.Parent = card
    task.spawn(function()
        local t0 = tick()
        while IsActive() and not logo.IsLoaded and tick() - t0 < 8 do task.wait(0.25) end
        if not logo.IsLoaded then
            logo.Visible = false
            logoFallback.Visible = true
        end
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

    -- Fila 1: titulo (izq), dinero/frags (der), flecha
    local titleLabel = newLabel(UDim2.new(1, -(CX + 238), 0, 24), UDim2.new(0, CX, 0, 6), Enum.Font.GothamBlack, 16,
        Color3.fromRGB(226, 216, 236), Enum.TextXAlignment.Left, "SEA 1  •  LV 1/" .. MAX_LEVEL)
    local titleGlow = Instance.new("UIStroke")
    titleGlow.Color = Color3.fromRGB(150, 24, 54)
    titleGlow.Thickness = 1
    titleGlow.Transparency = 0.5
    titleGlow.Parent = titleLabel
    local metaLabel = newLabel(UDim2.new(0, 196, 0, 24), UDim2.new(1, -232, 0, 6), Enum.Font.GothamSemibold, 13,
        Color3.fromRGB(170, 140, 205), Enum.TextXAlignment.Right, "$0  |  0 Frags")
    local arrowLabel = newLabel(UDim2.new(0, 22, 0, 24), UDim2.new(1, -30, 0, 6), Enum.Font.GothamBold, 14,
        Color3.fromRGB(190, 180, 205), Enum.TextXAlignment.Center, "▼")

    -- Fila 2: barra de progreso segmentada
    local barBg = Instance.new("Frame")
    barBg.Size = UDim2.new(1, -(CX + 14), 0, 14)
    barBg.Position = UDim2.new(0, CX, 0, 34)
    barBg.BackgroundColor3 = Color3.fromRGB(10, 8, 14)
    barBg.BorderSizePixel = 0
    barBg.ClipsDescendants = true
    barBg.Parent = card
    local barCorner = Instance.new("UICorner")
    barCorner.CornerRadius = UDim.new(0, 2)
    barCorner.Parent = barBg
    local barStroke = Instance.new("UIStroke")
    barStroke.Thickness = 1
    barStroke.Color = Color3.fromRGB(70, 20, 38)
    barStroke.Parent = barBg

    local barFill = Instance.new("Frame")
    barFill.Size = UDim2.new(0.02, 0, 1, 0)
    barFill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    barFill.BorderSizePixel = 0
    barFill.Parent = barBg
    local fillCorner = Instance.new("UICorner")
    fillCorner.CornerRadius = UDim.new(0, 2)
    fillCorner.Parent = barFill
    local fillGrad = Instance.new("UIGradient")
    fillGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0.0, Color3.fromRGB(70, 12, 30)),
        ColorSequenceKeypoint.new(0.4, Color3.fromRGB(160, 26, 58)),
        ColorSequenceKeypoint.new(0.75, Color3.fromRGB(118, 44, 170)),
        ColorSequenceKeypoint.new(1.0, Color3.fromRGB(190, 70, 120))
    })
    fillGrad.Parent = barFill
    for i = 1, 19 do
        local sgm = Instance.new("Frame")
        sgm.Size = UDim2.new(0, 2, 1, 0)
        sgm.Position = UDim2.new(i / 20, -1, 0, 0)
        sgm.BackgroundColor3 = Color3.fromRGB(4, 3, 7)
        sgm.BorderSizePixel = 0
        sgm.ZIndex = 3
        sgm.Parent = barBg
    end

    -- Fila 3: estado actual
    local statusLabel = newLabel(UDim2.new(1, -(CX + 14), 0, 20), UDim2.new(0, CX, 0, 53), Enum.Font.Gotham, 13,
        Color3.fromRGB(198, 190, 214), Enum.TextXAlignment.Left, CurrentStatusText)

    -- Fila 4: boton de raids (roto) + habilidades activas
    local raidBtn = Instance.new("TextButton")
    raidBtn.Size = UDim2.new(0, 176, 0, 24)
    raidBtn.Position = UDim2.new(0, CX, 0, 77)
    raidBtn.Font = Enum.Font.GothamBlack
    raidBtn.TextSize = 12
    raidBtn.AutoButtonColor = false
    raidBtn.ClipsDescendants = true
    raidBtn.BorderSizePixel = 0
    raidBtn.ZIndex = 10
    raidBtn.Parent = card
    local raidCorner = Instance.new("UICorner")
    raidCorner.CornerRadius = UDim.new(0, 2)
    raidCorner.Parent = raidBtn

    -- Esquinas rotas: cuadrados girados 45 grados del color del fondo que muerden dos esquinas
    local function Chip(xs, ys)
        local c = Instance.new("Frame")
        c.AnchorPoint = Vector2.new(0.5, 0.5)
        c.Position = UDim2.new(xs, 0, ys, 0)
        c.Size = UDim2.new(0, 13, 0, 13)
        c.Rotation = 45
        c.BackgroundColor3 = Color3.fromRGB(4, 3, 7)
        c.BorderSizePixel = 0
        c.Active = false
        c.ZIndex = 12
        c.Parent = raidBtn
    end
    Chip(1, 0)
    Chip(0, 1)

    -- Grietas: hueco negro + brillo que parpadea (el brillo cambia de color segun el estado)
    local crackGlow = {}
    local function Seg(x1, y1, x2, y2, thick, color, z, transp)
        local dx, dy = x2 - x1, y2 - y1
        local f = Instance.new("Frame")
        f.AnchorPoint = Vector2.new(0.5, 0.5)
        f.Position = UDim2.new(0, (x1 + x2) / 2, 0, (y1 + y2) / 2)
        f.Size = UDim2.new(0, math.sqrt(dx * dx + dy * dy) + 1, 0, thick)
        f.Rotation = math.deg(math.atan2(dy, dx))
        f.BackgroundColor3 = color
        f.BackgroundTransparency = transp or 0
        f.BorderSizePixel = 0
        f.Active = false
        f.ZIndex = z
        f.Parent = raidBtn
        return f
    end
    local function Crack(pts)
        for i = 1, #pts - 1 do
            local a, b = pts[i], pts[i + 1]
            Seg(a[1], a[2], b[1], b[2], 3, Color3.fromRGB(2, 1, 4), 13)
            table.insert(crackGlow, Seg(a[1] + 1, a[2], b[1] + 1, b[2], 1, Color3.fromRGB(170, 90, 255), 14, 0.4))
        end
    end
    Crack({ { 96, -1 }, { 103, 6 }, { 97, 12 }, { 105, 18 }, { 99, 25 } })
    Crack({ { 150, 25 }, { 146, 18 }, { 152, 13 }, { 147, 8 } })
    Crack({ { 36, -1 }, { 40, 5 }, { 35, 9 } })

    local function RefreshRaidBtn()
        local on = not CFG.SKIP_FRAGMENTS
        raidBtn.Text = on and "RAIDS: ACTIVADAS" or "RAIDS: APAGADAS"
        raidBtn.BackgroundColor3 = on and Color3.fromRGB(32, 14, 52) or Color3.fromRGB(46, 10, 16)
        raidBtn.TextColor3 = on and Color3.fromRGB(212, 188, 255) or Color3.fromRGB(240, 140, 156)
        local glow = on and Color3.fromRGB(170, 90, 255) or Color3.fromRGB(255, 48, 84)
        for _, g in ipairs(crackGlow) do g.BackgroundColor3 = glow end
    end
    RefreshRaidBtn()
    raidBtn.Activated:Connect(function()
        CFG.SKIP_FRAGMENTS = not CFG.SKIP_FRAGMENTS
        pcall(function()
            if writefile then writefile(RAID_FILE, CFG.SKIP_FRAGMENTS and "0" or "1") end
        end)
        RefreshRaidBtn()
        SetStatus(CFG.SKIP_FRAGMENTS and "Raids APAGADAS: farmea directo a Sea 3"
            or "Raids ACTIVADAS: Flame Raid hasta 1500 frags y Dragon")
    end)

    local badgesLabel = newLabel(UDim2.new(1, -(CX + 196), 0, 24), UDim2.new(0, CX + 182, 0, 77), Enum.Font.GothamBold, 12,
        Color3.fromRGB(226, 62, 96), Enum.TextXAlignment.Right, "")

    -- Panel expandido (lista con scroll) y separador
    local sep = Instance.new("Frame")
    sep.Position = UDim2.new(0, 14, 0, COLLAPSED_H)
    sep.Size = UDim2.new(1, -28, 0, 1)
    sep.BackgroundColor3 = Color3.fromRGB(110, 24, 46)
    sep.BorderSizePixel = 0
    sep.Parent = card

    local scroll = Instance.new("ScrollingFrame")
    scroll.Position = UDim2.new(0, 14, 0, COLLAPSED_H + 7)
    scroll.Size = UDim2.new(1, -28, 0, PANEL_H - 16)
    scroll.BackgroundTransparency = 1
    scroll.BorderSizePixel = 0
    scroll.ScrollBarThickness = 5
    scroll.ScrollBarImageColor3 = Color3.fromRGB(140, 30, 60)
    scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    scroll.ScrollingDirection = Enum.ScrollingDirection.Y
    scroll.Parent = card

    local bodyLabel = Instance.new("TextLabel")
    bodyLabel.Size = UDim2.new(1, -10, 0, 0)
    bodyLabel.AutomaticSize = Enum.AutomaticSize.Y
    bodyLabel.BackgroundTransparency = 1
    bodyLabel.Font = Enum.Font.Gotham
    bodyLabel.TextSize = 13
    bodyLabel.LineHeight = 1.15
    bodyLabel.RichText = true
    bodyLabel.TextWrapped = true
    bodyLabel.TextXAlignment = Enum.TextXAlignment.Left
    bodyLabel.TextYAlignment = Enum.TextYAlignment.Top
    bodyLabel.TextColor3 = Color3.fromRGB(214, 206, 228)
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

    -- Animaciones: apagadas por defecto (getgenv().PANEL_FX = true para verlas)
    if getgenv().PANEL_FX ~= true then smoke:Destroy() end
    task.spawn(function()
        if getgenv().PANEL_FX ~= true then return end
        local rot = 0
        while sg.Parent and IsActive() do
            local now = os.clock()
            rot = (rot + 1.5) % 360
            strokeGrad.Rotation = rot
            fillGrad.Offset = Vector2.new(math.sin(now * 1.2) * 0.25, 0)
            titleGlow.Transparency = 0.55 + math.sin(now * 2) * 0.2
            logo.ImageTransparency = 0.03 + 0.14 * (0.5 + 0.5 * math.sin(now * 1.8))
            for i, g in ipairs(crackGlow) do
                g.BackgroundTransparency = 0.3 + 0.4 * (0.5 + 0.5 * math.sin(now * 2.6 + i * 1.7))
            end
            for _, pf in ipairs(puffs) do
                local t = (now - pf.born) / pf.life
                if t >= 1 then
                    ResetPuff(pf, now, false)
                    t = 0
                end
                local s = pf.s0 + (pf.s1 - pf.s0) * t
                pf.f.Size = UDim2.fromOffset(s, s)
                pf.f.Position = UDim2.new(pf.x0 + math.sin(now * 0.7 + pf.ph) * pf.drift, 0, pf.y0 + (pf.y1 - pf.y0) * t, 0)
                pf.f.BackgroundTransparency = 1 - (1 - pf.base) * math.sin(t * math.pi)
            end
            task.wait(0.03)
        end
    end)

    -- Actualizacion de nivel, dinero, fragmentos y estado
    local n = 0
    while sg.Parent and IsActive() do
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

                titleLabel.Text = string.format("%s  •  LV %d/%d  •  %.1f%%", seaName, lv, MAX_LEVEL, lv / MAX_LEVEL * 100)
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
        task.wait(1.5)
    end
end)

-- (El canje de codigos 2x EXP esta mas abajo, despues de TPLog)

--====================================================================
-- 3. UTILIDADES QUANTUM: ANTI-AFK, NOCLIP, TWEEN, BRING, FAST ATTACK
--====================================================================
A2800.Track(LocalPlayer.Idled:Connect(function()
    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new())
    end)
end))

local noclipParts, noclipChar, noclipT = {}, nil, 0
A2800.Track(RunService.Stepped:Connect(function()
    pcall(function()
        local char = LocalPlayer.Character
        if not char then return end
        local root = char:FindFirstChild("HumanoidRootPart")
        if not root or not root:FindFirstChild("BodyClip") then return end
        -- En el suelo (GroundMode) se pausa el noclip para poder pisar de verdad
        if getgenv().GroundMode and getgenv().GroundChar == char then return end
        if char ~= noclipChar or tick() - noclipT > 1 then
            noclipChar, noclipT = char, tick()
            noclipParts = {}
            for _, v in ipairs(char:GetDescendants()) do
                if v:IsA("BasePart") then noclipParts[#noclipParts + 1] = v end
            end
        end
        for i = 1, #noclipParts do
            local v = noclipParts[i]
            if v.CanCollide then v.CanCollide = false end
        end
    end)
end))

-- Camara estable: los mobs pegados al personaje ya no la acercan (Invisicam los vuelve transparentes)
-- y si algo la deja en Scriptable o apuntando a otro lado, se corrige sola.
task.spawn(function()
    while IsActive() and task.wait(0.5) do
        pcall(function()
            if LocalPlayer.DevCameraOcclusionMode ~= Enum.DevCameraOcclusionMode.Invisicam then
                LocalPlayer.DevCameraOcclusionMode = Enum.DevCameraOcclusionMode.Invisicam
            end
            local cam = Workspace.CurrentCamera
            local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
            if not cam or not hum or hum.Health <= 0 then return end
            if cam.CameraType ~= Enum.CameraType.Custom then cam.CameraType = Enum.CameraType.Custom end
            if cam.CameraSubject ~= hum then cam.CameraSubject = hum end
        end)
    end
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
local TP_LOG_FILE = A2800.Path("TPLog_" .. string.gsub(LocalPlayer.Name, "[^%w_%-]", "_") .. ".txt")
A2800.Migrate(TP_LOG_FILE)
local TP_LOG_MIN  = 100          -- solo registra tweens de >= 100 studs (0 = todos)
local TPStats     = {}

local function TPLog(msg)
    pcall(function()
        if not writefile then return end
        local m = tostring(msg)
        -- sin LOGS solo se guardan latidos (mem/fps) y desconexiones
        if getgenv().LOGS ~= true and not (m:find("^LATIDO") or m:find("^DESCONEXION")) then return end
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

--====================================================================
-- 2b. CODIGOS 2x EXP (pool unico) + REGISTRO DE TIEMPOS POR SEA
--====================================================================
local SAFE_NAME = string.gsub(LocalPlayer.Name, "[^%w_%-]", "_")
local EXP_STATE_FILE = A2800.Path("Exp2x_" .. SAFE_NAME .. ".txt")
A2800.Migrate(EXP_STATE_FILE)
local ExpUsed = {}

pcall(function()
    if isfile and readfile and isfile(EXP_STATE_FILE) then
        for line in string.gmatch(readfile(EXP_STATE_FILE), "[^\n]+") do
            local k, v = string.match(line, "^(%w+)=(.+)$")
            if k == "untilT" then getgenv().Exp2xEpoch = tonumber(v) or 0
            elseif k == "used" then ExpUsed[v] = true end
        end
    end
end)

local function SaveExpState()
    pcall(function()
        if not writefile then return end
        local lines = { "untilT=" .. tostring(getgenv().Exp2xEpoch or 0) }
        for code in pairs(ExpUsed) do table.insert(lines, "used=" .. code) end
        writefile(EXP_STATE_FILE, table.concat(lines, "\n") .. "\n")
    end)
end

local function RedeemExpCode(code)
    local ok, res = pcall(function()
        local redeem = ReplicatedStorage.Remotes:FindFirstChild("Redeem")
        if redeem then return redeem:InvokeServer(code) end
        return CommF_:InvokeServer("EnterCode", code)
    end)
    TPLog("2xEXP | codigo " .. code .. " | ok=" .. tostring(ok) .. " | respuesta=" .. tostring(res))
    if not ok or res == false then return false end
    if type(res) == "string" then
        local s = string.lower(res)
        for _, bad in ipairs({ "invalid", "already", "expired", "sorry", "wrong", "error", "not valid" }) do
            if string.find(s, bad, 1, true) then return false end
        end
    end
    return true
end

task.spawn(function()
    while IsActive() and task.wait(5) do
        pcall(function()
            DetectSea()
            local total, usedCount = #EXP_CODES, 0
            for _ in pairs(ExpUsed) do usedCount += 1 end
            local allowed
            if First_Sea then
                local lv = LocalPlayer.Data.Level.Value
                allowed = (lv >= CFG.EXP_SEA1_LEVEL) and CFG.EXP_SEA1_CODES or 0
            elseif Second_Sea then allowed = total - CFG.EXP_SEA3_RESERVE
            else allowed = total end
            if usedCount >= allowed then return end

            if CFG.EXP_REDEEM_ALL_AT_ONCE or Third_Sea then   -- en Sea 3 se gastan todos los que sobren
                for _, code in ipairs(EXP_CODES) do
                    if usedCount >= allowed then break end
                    if not ExpUsed[code] then
                        ExpUsed[code] = true
                        usedCount += 1
                        if RedeemExpCode(code) then
                            getgenv().Exp2xEpoch = math.max(os.time(), getgenv().Exp2xEpoch or 0) + CFG.EXP_CODE_MINUTES * 60
                        end
                        SaveExpState()
                        task.wait(0.5)
                    end
                end
                return
            end

            if HasDoubleXP() then return end   -- todavia hay 2x activo: no gastar otro codigo
            for _, code in ipairs(EXP_CODES) do
                if not ExpUsed[code] then
                    ExpUsed[code] = true
                    if RedeemExpCode(code) then
                        getgenv().Exp2xEpoch = os.time() + CFG.EXP_CODE_MINUTES * 60
                    end
                    SaveExpState()
                    break
                end
            end
        end)
    end
end)

-- Tiempos por hito (TiempoSeas_<cuenta>.txt): para saber si cumples 4 h Sea 1 / 5-8 h Sea 2 / <16 h total
local TIME_FILE = A2800.Path("TiempoSeas_" .. SAFE_NAME .. ".txt")
A2800.Migrate(TIME_FILE)
local StartEpoch
pcall(function()
    if isfile and readfile and isfile(TIME_FILE) then
        StartEpoch = tonumber(string.match(readfile(TIME_FILE), "START=(%d+)"))
    end
    if not StartEpoch then
        StartEpoch = os.time()
        if writefile then writefile(TIME_FILE, "START=" .. StartEpoch .. "\n") end
    end
end)
StartEpoch = StartEpoch or os.time()

local MilestoneDone = {}
local function Milestone(tag)
    if MilestoneDone[tag] then return end
    MilestoneDone[tag] = true
    pcall(function()
        if not (writefile and readfile and isfile) then return end
        local txt = isfile(TIME_FILE) and readfile(TIME_FILE) or ""
        if string.find(txt, tag, 1, true) then return end
        local el = os.time() - StartEpoch
        writefile(TIME_FILE, txt .. string.format("[+%02d:%02d:%02d] %s\n", el // 3600, (el % 3600) // 60, el % 60, tag))
    end)
end

-- Al reaparecer: cortar cualquier vuelo viejo, releer la mision de inmediato y soltar bloqueos de raid
A2800.Track(LocalPlayer.CharacterAdded:Connect(function()
    pcall(function()
        if ActiveTween then
            ActiveTween:Cancel()
            ActiveTween = nil
        end
        getgenv().QuestCacheT = 0
        getgenv().RaidBusyUntil = 0
        getgenv().RaidStartWaitUntil = 0
        SetStatus("Reaparecio: volviendo al farm...")
    end)
end))

local SpeedIdx = 0
A2800.Portals = {
    [1] = { Vector3.new(-7894.62, 5545.49, -380.25), Vector3.new(-4607.82, 872.54, -1667.56),
            Vector3.new(61163.85, 11.76, 1819.78), Vector3.new(3876.28, 35.11, -1939.32) },
    [2] = { Vector3.new(-288.46, 306.13, 598), Vector3.new(2284.91, 15.15, 905.48),
            Vector3.new(923.21, 126.98, 32852.83), Vector3.new(-6508.56, 89.03, -132.84) },
    [3] = { Vector3.new(-5058, 314, -3170), Vector3.new(-12463, 374, -7550),
            Vector3.new(5670, 1020, -340), Vector3.new(28286, 14897, 103) },
}
A2800.PortalT = 0

-- Como Quantum: si un portal queda mas cerca del destino que tu, lo usa antes de volar
function A2800.Shortcut(hrp, goal)
    if tick() - A2800.PortalT < 5 then return end
    local best, bestD = nil, (goal - hrp.Position).Magnitude
    for _, p in ipairs(A2800.Portals[DetectSea()] or {}) do
        -- al cielo alto se sube volando: ningun portal de subida
        local sube = DetectSea() == 1 and p.Y >= 2200 and hrp.Position.Y < 2200
        local d = sube and math.huge or (p - goal).Magnitude
        if d < bestD then best, bestD = p, d end
    end
    if not best or (hrp.Position - best).Magnitude <= 300 then return end
    A2800.PortalT = tick()
    TPLog("PORTAL Quantum -> " .. V3(best))
    pcall(function() CommF_:InvokeServer("requestEntrance", best) end)
    task.wait(0.1)
    if hrp.Parent then hrp.CFrame = hrp.CFrame + Vector3.new(0, 20, 0) end
    task.wait(0.5)
end

local function TweenTo(targetCFrame)
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hrp then return end
    getgenv().GroundMode = false   -- volar = noclip activo otra vez
    if hum and hum.Sit then hum.Sit = false end
    if ActiveTween then
        pcall(function() ActiveTween:Cancel() end)
        ActiveTween = nil
    end
    A2800.Shortcut(hrp, targetCFrame.Position)
    if not hrp.Parent then return end
    local dist = (hrp.Position - targetCFrame.Position).Magnitude
    if dist < 1 then return end
    if not hrp:FindFirstChild("BodyClip") then
        local bv = Instance.new("BodyVelocity")
        bv.Name = "BodyClip"
        bv.MaxForce = Vector3.new(1e9, 1e9, 1e9)
        bv.Velocity = Vector3.new(0, 0, 0)
        bv.Parent = hrp
    end
    SpeedIdx = SpeedIdx % #CFG.SPEEDS + 1
    local speed = CFG.SPEEDS[SpeedIdx]
    local est = dist / speed
    local fromPos = hrp.Position
    local startCF = hrp.CFrame
    local t0 = tick()
    -- Movimiento de Quantum: CFrame:Lerp cuadro a cuadro
    local move = { stop = false }
    function move:Cancel() self.stop = true end
    ActiveTween = move
    local state = Enum.PlaybackState.Cancelled
    local travelled, last = 0, tick()
    local deadline = t0 + est + 2
    while not move.stop and tick() < deadline do
        local cur = LocalPlayer.Character
        local curHum = cur and cur:FindFirstChildOfClass("Humanoid")
        if cur ~= char or not curHum or curHum.Health <= 0 or not hrp.Parent then break end
        local now = tick()
        travelled += speed * (now - last)
        last = now
        local alpha = math.clamp(travelled / dist, 0, 1)
        hrp.CFrame = startCF:Lerp(targetCFrame, alpha)
        if alpha >= 1 or (targetCFrame.Position - hrp.Position).Magnitude <= 10 then
            hrp.CFrame = targetCFrame
            state = Enum.PlaybackState.Completed
            break
        end
        task.wait()
    end
    if dist >= TP_LOG_MIN then
        local real = tick() - t0
        local key = tostring(NameQuest or "?") .. " / " .. tostring(Ms or "?")
        TPLog(string.format("TWEEN %s | %s | quest=%s | dist=%.0f | est=%.1fs | real=%.1fs | %s -> %s | lv=%s",
            tostring(state):gsub("Enum.PlaybackState.", ""), tostring(CurrentStatusText), key, dist, est, real,
            V3(fromPos), V3(targetCFrame.Position), tostring(LocalPlayer.Data.Level.Value)))
        if state == Enum.PlaybackState.Completed then TPStat(key, dist, real) end
    end
    if hrp.Parent and hrp:FindFirstChild("BodyClip") then
        hrp.BodyClip:Destroy()
    end
end

-- Aterrizar: baja hasta tocar el suelo, quita el BodyClip y pausa el noclip.
-- Devuelve true si quedo en el suelo. Si no hay suelo debajo (vacio/agua) no hace nada.
local function IsGrounded()
    return getgenv().GroundMode == true and getgenv().GroundChar == LocalPlayer.Character
end

local function LandOnGround(maxDrop)
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum or hum.Health <= 0 then return false end
    if IsGrounded() then return true end
    maxDrop = maxDrop or 60
    local ex = { char }
    for _, n in ipairs({ "Enemies", "NPCs" }) do
        local f = Workspace:FindFirstChild(n)
        if f then ex[#ex + 1] = f end
    end
    local rp = RaycastParams.new()
    rp.FilterType = Enum.RaycastFilterType.Exclude
    rp.IgnoreWater = true
    local hit
    for _ = 1, 6 do
        rp.FilterDescendantsInstances = ex
        hit = Workspace:Raycast(hrp.Position, Vector3.new(0, -maxDrop, 0), rp)
        if not hit then break end
        if hit.Instance.CanCollide then break end
        ex[#ex + 1] = hit.Instance   -- atravesable (sin colision): seguir buscando suelo
        hit = nil
    end
    if not hit then
        TPLog("SUELO | no hay suelo a <" .. maxDrop .. " studs bajo " .. V3(hrp.Position) .. " -> sigue volando")
        return false
    end
    local stand = hit.Position + Vector3.new(0, hum.HipHeight + hrp.Size.Y / 2 + 0.3, 0)
    if (hrp.Position - stand).Magnitude > 1.5 then
        TweenTo(CFrame.new(stand) * (hrp.CFrame - hrp.CFrame.Position))
    end
    local h2 = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not h2 or LocalPlayer.Character ~= char then return false end
    local bc = h2:FindFirstChild("BodyClip")
    if bc then bc:Destroy() end
    getgenv().GroundMode, getgenv().GroundChar = true, char
    h2.AssemblyLinearVelocity = Vector3.zero
    local t0 = tick()
    while IsActive() and tick() - t0 < 1.5 and hum.FloorMaterial == Enum.Material.Air do
        task.wait(0.05)
    end
    TPLog("SUELO | aterrizo en " .. V3(h2.Position) .. " | piso=" .. tostring(hum.FloorMaterial))
    return true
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
        -- Busca el texto "(n/m)" de la mision; si ya esta completa (n >= m) cuenta como SIN mision
        local function scan(root)
            for _, v in ipairs(root:GetDescendants()) do
                if v:IsA("TextLabel") and v.Visible then
                    local n, m = string.match(v.Text, "%((%d+)/(%d+)%)")
                    if n then
                        if tonumber(n) >= tonumber(m) then return nil end
                        return v.Text
                    end
                end
            end
            return nil
        end
        -- UI nueva
        local qw = gui and gui:FindFirstChild("HUDRoot") and gui.HUDRoot:FindFirstChild("Root")
            and gui.HUDRoot.Root:FindFirstChild("HUD") and gui.HUDRoot.Root.HUD:FindFirstChild("CoreSafeArea")
            and gui.HUDRoot.Root.HUD.CoreSafeArea:FindFirstChild("QuestWindow")
        if qw and qw.Visible ~= false then
            local r = scan(qw)
            if r then return r end
        end
        -- UI clasica
        local mq = gui and gui:FindFirstChild("Main") and gui.Main:FindFirstChild("Quest")
        if mq and mq.Visible then
            return scan(mq)
        end
        return nil
    end)
    return ok and txt or nil
end

-- Mision ACTIVA de verdad: debe verse en la interfaz Y ser la que el script tomo para este nivel/mob.
-- Ya no se confia en la clave local sin ventana: si no hay mision visible, se vuelve a tomar.
-- (Si el script se reinicia con una mision ajena abierta, se abandona y se retoma la correcta.)
local function HasQuestActive(nameMon)
    local key = tostring(NameQuest) .. ":" .. tostring(QuestLv)
    if tick() - (getgenv().QuestCacheT or 0) < 0.3 and getgenv().QuestCacheKey == key then
        return getgenv().QuestCacheVal
    end
    local title = QuestWindowTitle()
    getgenv().LastQuestTitle = title or "(sin mision activa)"
    local val = (title ~= nil) and (getgenv().TakenQuestKey == key)
    getgenv().QuestCacheT, getgenv().QuestCacheKey, getgenv().QuestCacheVal = tick(), key, val
    return val
end

-- Bring estilo Quantum: mobs del mismo nombre cerca (<= BringRadius del objetivo y de ti) reciben
-- el tag QuantumBringTag (1 por ciclo, max 2 traidos + el objetivo = 3) y un BodyPosition hacia la posicion del objetivo.
local BringCache = {}
local lastBringTick, lastSimTick = 0, 0

local BRING_SPEED = 90   -- studs/s al acercar mobs; mas bajo = mas suave
local function QuantumBringEnemies(targetMob)
    pcall(function()
        local char = LocalPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local tHrp = targetMob and (targetMob:FindFirstChild("HumanoidRootPart") or targetMob.PrimaryPart)
        if not hrp or not tHrp then return end
        local now = tick()
        if now - lastBringTick < 0.25 then return end
        lastBringTick = now
        local simR = math.clamp(BringRadius + 50, 100, 500)
        if now - lastSimTick > 3 then
            lastSimTick = now
            pcall(function()
                sethiddenproperty(LocalPlayer, "SimulationRadius", simR)
                sethiddenproperty(LocalPlayer, "MaxSimulationRadius", simR)
            end)
        end
        -- El punto de reunion solo cambia si el objetivo se aleja: evita que los mobs tiemblen
        local old = BringCache[targetMob.Name]
        if not old or (old.Position - tHrp.Position).Magnitude > 12 then
            BringCache[targetMob.Name] = tHrp.CFrame
        end

        -- Maximo 3 agrupados: el objetivo + 2 traidos
        local brought = 0
        for _, m in ipairs(CollectionService:GetTagged("QuantumBringTag")) do
            local h = m:FindFirstChildOfClass("Humanoid")
            if not m.Parent or not h or h.Health <= 0 or m == targetMob or m.Name ~= targetMob.Name then
                pcall(function() m:RemoveTag("QuantumBringTag") end)
            else
                brought += 1
            end
        end
        if brought >= 2 then return end

        local added = 0
        for _, m in ipairs(Workspace.Enemies:GetChildren()) do
            if m ~= targetMob and m.Name == targetMob.Name and not m:HasTag("QuantumBringTag")
               and not Players:GetPlayerFromCharacter(m) then
                local mr = m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart
                local mh = m:FindFirstChildOfClass("Humanoid")
                if mr and mh and mh.Health > 0 then
                    if (mr.Position - tHrp.Position).Magnitude <= BringRadius
                       and (mr.Position - hrp.Position).Magnitude <= BringRadius then
                        m:AddTag("QuantumBringTag")
                        added += 1
                        if added >= 1 then return end   -- de uno en uno
                    end
                end
            end
        end
    end)
end

A2800.Track(CollectionService:GetInstanceAddedSignal("QuantumBringTag"):Connect(function(m)
    task.spawn(function()
        local mr = m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart
        local mh = m:FindFirstChildOfClass("Humanoid")
        if not mr or not mh then
            pcall(function() m:RemoveTag("QuantumBringTag") end)
            return
        end
        local name = m.Name
        local bp = mr:FindFirstChild("BringBodyPos")
        if not bp then
            bp = Instance.new("BodyPosition")
            bp.Name = "BringBodyPos"
            bp.MaxForce = Vector3.new(1000000, 1000000, 1000000)
            bp.P = 6000
            bp.D = 900
            bp.Position = mr.Position
            bp.Parent = mr
        end
        local untilT = tick() + 25
        local far = 0
        local origCC = {}
        local point, lastT = mr.Position, tick()   -- punto guia que avanza poco a poco
        while IsActive() and m.Parent and mr.Parent and mh.Health > 0
              and m:HasTag("QuantumBringTag") and tick() < untilT do
            local myHrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            local cache = BringCache[name]
            if myHrp and cache then
                if (myHrp.Position - mr.Position).Magnitude <= BringRadius + 50 then
                    for _, part in ipairs(m:GetChildren()) do
                        if part:IsA("BasePart") then
                            if origCC[part] == nil then origCC[part] = part.CanCollide end
                            part.CanCollide = false
                        end
                    end
                    mr.AssemblyAngularVelocity = Vector3.zero
                    local now = tick()
                    local delta = cache.Position - point
                    local dist = delta.Magnitude
                    if dist > 0.1 then
                        -- frena al llegar (ultimos 15 studs)
                        local speed = BRING_SPEED * math.clamp(dist / 15, 0.25, 1)
                        point += delta.Unit * math.min(dist, speed * math.min(now - lastT, 0.1))
                    end
                    lastT = now
                    -- si el mob se atora, el guia no se le adelanta demasiado
                    local lead = point - mr.Position
                    if lead.Magnitude > 16 then point = mr.Position + lead.Unit * 16 end
                    bp.Position = point
                    far = 0
                else
                    far += 1
                end
            else
                far += 1
            end
            if far > 15 then break end
            task.wait(0.04)
        end
        pcall(function() if bp then bp:Destroy() end end)
        pcall(function() m:RemoveTag("QuantumBringTag") end)
        -- Al soltarlo se devuelve la colision original: sin esto el mob atraviesa el piso y cae al vacio
        pcall(function()
            for part, cc in pairs(origCC) do
                if part.Parent then part.CanCollide = cc end
            end
        end)
    end)
end))

local AttackTarget, AttackTargetTick = nil, 0

-- ==================== YEO HUB (XENO CEL) ====================
-- Va dentro de una funcion para no pasar el limite de variables locales
A2800.Yeo = function()
--[[
    YEO HUB - EDICIÓN OPTIMIZADA PARA XENO
    Fix: No Fog integrado, Bring Mobs como módulo "mob" SIN botón flotante.
    UI: Solo botón flotante 👾 arrastrable para ocultar/mostrar menú.
    Añadido: Follow (versión independiente con botón "tp") en pestaña Combat.
]]

-- ==================== FALLBACKS EXECUTOR ====================
getrawmetatable = getrawmetatable or (debug and debug.getmetatable) or function() return nil end
setreadonly = setreadonly or function() end
newcclosure = newcclosure or function(f) return f end
getnamecallmethod = getnamecallmethod or function() return "" end
unpack = unpack or table.unpack

-- ==================== SERVICIOS ====================
local players = game:GetService("Players")
local replicatedStorage = game:GetService("ReplicatedStorage")
local userInputService = game:GetService("UserInputService")
local runService = game:GetService("RunService")
local tweenService = game:GetService("TweenService")
local workspace = game:GetService("Workspace")
local lighting = game:GetService("Lighting")
local CoreGui = game:GetService("CoreGui")
local lp = players.LocalPlayer

-- Fix para Xeno: Prioriza PlayerGui directamente si CoreGui falla
local parentGui = lp:WaitForChild("PlayerGui")
pcall(function()
    if gethui then
        parentGui = gethui()
    elseif CoreGui:FindFirstChild("RobloxGui") then
        parentGui = CoreGui
    end
end)

-- ==================== VARIABLES Y ESTADOS ====================
local FastAttackEnabled = false
local FastAttackRange = 5000
local FireRate = 0
local lastFire = 0
local FastAttackConnection = nil

local Net = replicatedStorage:WaitForChild("Modules"):WaitForChild("Net")
local RegisterHit = Net:WaitForChild("RE/RegisterHit")
local RegisterAttack = Net:WaitForChild("RE/RegisterAttack")

local speedEnabled = false
local currentSpeed = 120
local superJumpEnabled = false
local infJumpEnabled = false

local noclipEnabled = false
local v4AutoEnabled = false
local V4Connection = nil

local stretchedResEnabled = false
local stretchedResConn = nil
local originalFOV = 70

local noFogEnabled = false
local noFogConn = nil

local ESPEnabled = false
local ESPObjects = {}
local espUpdateConnection = nil

-- Follow (versión independiente)
local followActive = false
local followThread = nil
local followTarget = nil
local followButton = nil
local DISTANCE = 48
local CHANGE_INTERVAL = 0.3

-- ==================== FAST ATTACK ====================
local function StartFastAttack()
    if FastAttackConnection then FastAttackConnection:Disconnect() end

    FastAttackConnection = runService.RenderStepped:Connect(function()
        if not IsActive() then return end
        local farming = CFG.XENO_ATTACK and AttackTarget and tick() - AttackTargetTick < 0.2
        if not FastAttackEnabled and not farming then return end

        if FireRate > 0 and (tick() - lastFire) < FireRate then return end
        lastFire = tick()

        pcall(function()
            local myChar = lp.Character
            local myHRP = myChar and myChar:FindFirstChild("HumanoidRootPart")
            if not myHRP then return end

            local targets = {}

            for _, player in pairs(FastAttackEnabled and players:GetPlayers() or {}) do
                if player ~= lp and player.Character then
                    local hum = player.Character:FindFirstChild("Humanoid")
                    local hrp = player.Character:FindFirstChild("HumanoidRootPart")
                    if hum and hrp and hum.Health > 0 and (hrp.Position - myHRP.Position).Magnitude <= FastAttackRange then
                        table.insert(targets, player.Character)
                    end
                end
            end

            local enemies = workspace:FindFirstChild("Enemies")
            if enemies then
                for _, npc in pairs(enemies:GetChildren()) do
                    local hum = npc:FindFirstChild("Humanoid")
                    local hrp = npc:FindFirstChild("HumanoidRootPart")
                    if hum and hrp and hum.Health > 0 and (hrp.Position - myHRP.Position).Magnitude <= FastAttackRange then
                        table.insert(targets, npc)
                    end
                end
            end

            if #targets == 0 then return end

            local allTargets = {}
            for _, char in pairs(targets) do
                local head = char:FindFirstChild("Head")
                if head then
                    table.insert(allTargets, {char, head})
                end
            end

            if #allTargets == 0 then return end

            RegisterAttack:FireServer(0)
            RegisterHit:FireServer(allTargets[1][2], allTargets)

            local commF = replicatedStorage:FindFirstChild("Remotes") and replicatedStorage.Remotes:FindFirstChild("CommF_")
            if commF then
                pcall(function()
                    commF:InvokeServer("CombatLog", allTargets[1][1])
                end)
            end
        end)
    end)
end

local function StopFastAttack()
    if FastAttackConnection then
        FastAttackConnection:Disconnect()
        FastAttackConnection = nil
    end
end

-- ==================== BRING MOBS (módulo "mob" SIN botón flotante) ====================
local BringMobsEnabled = false
local trackedMobs = {}
local MAX_PURSUE_DISTANCE = 400
local NPC_OFFSET          = 5
local RETURN_INSTA        = true

local function saveMobState(mob)
    if trackedMobs[mob] then return end
    local hum = mob:FindFirstChildOfClass("Humanoid")
    local root = mob:FindFirstChild("HumanoidRootPart")
    if not hum or not root then return end

    trackedMobs[mob] = {
        origin = mob:GetPivot(),
        hum = hum,
        root = root,
        origSpeed = hum.WalkSpeed,
        origJump = hum.JumpPower,
    }
end

local function restoreMobState(mob)
    local data = trackedMobs[mob]
    if not data then return end

    pcall(function()
        local bv = data.root:FindFirstChild("BodyVelocity")
        if bv then bv:Destroy() end

        if data.hum and data.hum.Parent then
            data.hum.WalkSpeed = data.origSpeed or 16
            data.hum.JumpPower = data.origJump or 50
        end

        if data.root and data.root.Parent then
            data.root.CanCollide = true
        end

        if mob.Parent and data.origin then
            mob:PivotTo(data.origin)
        end
    end)

    trackedMobs[mob] = nil
end

local function BringEnemy(targetMob)
    if not BringMobsEnabled then return end

    local myChar = lp.Character
    local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
    local myHum  = myChar and myChar:FindFirstChildOfClass("Humanoid")
    if not myRoot or not myHum or myHum.Health <= 0 then return end

    pcall(function()
        if sethiddenproperty then
            sethiddenproperty(lp, "SimulationRadius", math.huge)
        end
    end)

    local myPos = myRoot.Position
    local myCFrame = myRoot.CFrame

    if not targetMob then
        local closest, closestDist = nil, math.huge
        local enemiesFolder = workspace:FindFirstChild("Enemies")
        if not enemiesFolder then return end
        for _, enemy in ipairs(enemiesFolder:GetChildren()) do
            local hum = enemy:FindFirstChildOfClass("Humanoid")
            local root = enemy:FindFirstChild("HumanoidRootPart")
            if hum and root and hum.Health > 0 then
                local d = (root.Position - myPos).Magnitude
                if d < closestDist and d <= MAX_PURSUE_DISTANCE then
                    closestDist = d
                    closest = enemy
                end
            end
        end
        targetMob = closest
    end

    local processList = {}
    if targetMob then
        local enemiesFolder = workspace:FindFirstChild("Enemies")
        if enemiesFolder then
            for _, enemy in ipairs(enemiesFolder:GetChildren()) do
                if enemy.Name == targetMob.Name then
                    table.insert(processList, enemy)
                end
            end
        end
    end

    for mob, _ in pairs(trackedMobs) do
        if not mob.Parent then
            trackedMobs[mob] = nil
        end
    end

    local index = 0
    for _, mob in ipairs(processList) do
        local hum  = mob:FindFirstChildOfClass("Humanoid")
        local root = mob:FindFirstChild("HumanoidRootPart")
        if not hum or not root or hum.Health <= 0 then
            if trackedMobs[mob] then trackedMobs[mob] = nil end
            continue
        end

        local distanceToMe = (root.Position - myPos).Magnitude
        local isTracked = trackedMobs[mob] ~= nil

        if distanceToMe <= MAX_PURSUE_DISTANCE then
            if not isTracked then
                saveMobState(mob)
            end

            pcall(function()
                local bv = root:FindFirstChild("BodyVelocity")
                if bv then bv:Destroy() end

                local angle = (index * (math.pi * 2 / math.max(#processList, 1)))
                local offsetX = math.cos(angle) * NPC_OFFSET
                local offsetZ = math.sin(angle) * NPC_OFFSET
                index = index + 1

                local targetPos = myCFrame * CFrame.new(offsetX, 0, offsetZ)
                mob:PivotTo(CFrame.new(targetPos.Position, myPos))

                root.CanCollide = false
                root.AssemblyLinearVelocity = Vector3.zero
                root.AssemblyAngularVelocity = Vector3.zero
                hum.WalkSpeed = 0
                hum.JumpPower = 0
            end)
        else
            if isTracked then
                if RETURN_INSTA then
                    local data = trackedMobs[mob]
                    pcall(function()
                        mob:PivotTo(data.origin)
                    end)
                    task.wait()
                    restoreMobState(mob)
                else
                    local data = trackedMobs[mob]
                    local bv = root:FindFirstChild("BodyVelocity")
                    if not bv then
                        bv = Instance.new("BodyVelocity")
                        bv.Name = "BodyVelocity"
                        bv.MaxForce = Vector3.new(1e9, 1e9, 1e9)
                        bv.Parent = root
                    end
                    local backDir = (data.origin.Position - root.Position)
                    if backDir.Magnitude > 3 then
                        bv.Velocity = backDir.Unit * 40
                    else
                        restoreMobState(mob)
                    end
                end
            end
        end
    end

    local inProcess = {}
    for _, m in ipairs(processList) do inProcess[m] = true end

    for mob, data in pairs(trackedMobs) do
        if mob.Parent and not inProcess[mob] then
            local root = data.root
            local hum = data.hum
            if not root or not root.Parent or not hum or hum.Health <= 0 then
                trackedMobs[mob] = nil
                continue
            end

            local distanceToMe = (root.Position - myPos).Magnitude

            if distanceToMe > MAX_PURSUE_DISTANCE or not BringMobsEnabled then
                if RETURN_INSTA then
                    pcall(function()
                        mob:PivotTo(data.origin)
                    end)
                    task.wait()
                    restoreMobState(mob)
                else
                    local bv = root:FindFirstChild("BodyVelocity")
                    if not bv then
                        bv = Instance.new("BodyVelocity")
                        bv.Name = "BodyVelocity"
                        bv.MaxForce = Vector3.new(1e9, 1e9, 1e9)
                        bv.Parent = root
                    end
                    local backDir = (data.origin.Position - root.Position)
                    if backDir.Magnitude > 3 then
                        bv.Velocity = backDir.Unit * 40
                    else
                        restoreMobState(mob)
                    end
                end
            end
        end
    end
end

local function recallAllMobs()
    for mob, data in pairs(trackedMobs) do
        if mob.Parent and data.root and data.root.Parent then
            pcall(function()
                mob:PivotTo(data.origin)
            end)
            task.wait()
            restoreMobState(mob)
        else
            trackedMobs[mob] = nil
        end
    end
end

-- Toggle SIN botón flotante
local function toggleBringMob(state)
    BringMobsEnabled = state
    if not state then
        recallAllMobs()
    end
    return state
end

-- Loop principal
task.spawn(function()
    while IsActive() and task.wait(0.1) do
        if BringMobsEnabled then
            pcall(function()
                BringEnemy(nil)
            end)
        end
    end
end)

-- ==================== AUTO V4 ====================
local function StartV4Auto()
    if V4Connection then V4Connection:Disconnect() end
    V4Connection = runService.Heartbeat:Connect(function()
        if not v4AutoEnabled then
            if V4Connection then
                V4Connection:Disconnect()
                V4Connection = nil
            end
            return
        end
        pcall(function()
            local char = lp.Character
            if char and char:FindFirstChild("Awakening") then
                char.Awakening.RemoteFunction:InvokeServer(true)
            elseif lp.Backpack:FindFirstChild("Awakening") then
                lp.Backpack.Awakening.RemoteFunction:InvokeServer(true)
            end
        end)
    end)
end

-- ==================== ANTI LAVA XENO ====================
local AntiLavaEnabled = false
local antiLavaConn = nil

local function applyAntiLava()
    if antiLavaConn then antiLavaConn:Disconnect() end

    antiLavaConn = runService.Stepped:Connect(function()
        if not AntiLavaEnabled then return end
        local char = lp.Character
        if not char then return end

        for _, v in pairs(char:GetDescendants()) do
            if v:IsA("BasePart") then
                if v.Name ~= "HumanoidRootPart"
                   and v.Name ~= "Torso"
                   and v.Name ~= "UpperTorso" then
                    v.CanTouch = false
                end
            end
        end
    end)
end

local function stopAntiLava()
    if antiLavaConn then antiLavaConn:Disconnect(); antiLavaConn = nil end
    local char = lp.Character
    if char then
        for _, v in pairs(char:GetDescendants()) do
            if v:IsA("BasePart") then
                v.CanTouch = true
            end
        end
    end
end

local function toggleAntiLava(state)
    AntiLavaEnabled = state
    if AntiLavaEnabled then
        applyAntiLava()
    else
        stopAntiLava()
    end
end

-- ==================== DELETE SHIP XENO ====================
local ShipNames = {"CursedShip", "Cursed Ship", "Ship", "CursedShipModel"}
local ExteriorNames = {"Wall", "Floor", "Ceiling", "Base", "Hull", "Window", "DoorFrame"}

local function deleteShipStructure()
    local deletedCount = 0

    task.spawn(function()
        for _, obj in pairs(workspace:GetDescendants()) do
            for _, shipName in pairs(ShipNames) do
                if obj.Name:find(shipName) and (obj:IsA("Model") or obj:IsA("Folder")) then

                    for _, child in pairs(obj:GetDescendants()) do
                        if child:IsA("BasePart") then
                            if child.Parent and not child.Parent:FindFirstChild("Humanoid") then
                                local isExterior = false
                                for _, ext in pairs(ExteriorNames) do
                                    if child.Name:find(ext) then
                                        isExterior = true
                                        break
                                    end
                                end
                                if not isExterior then
                                    child:Destroy()
                                    deletedCount = deletedCount + 1
                                end
                            end
                        end
                    end
                end
            end
        end
        print("🚢 Barco: " .. deletedCount .. " partes eliminadas.")
    end)
end

-- ==================== VISUALES ====================
local function toggleStretchedRes(state)
    stretchedResEnabled = state
    local cam = workspace.CurrentCamera
    if not cam then return end

    if state then
        originalFOV = cam.FieldOfView
        stretchedResConn = runService.RenderStepped:Connect(function()
            cam.FieldOfView = 120
        end)
    else
        if stretchedResConn then
            stretchedResConn:Disconnect()
            stretchedResConn = nil
        end
        cam.FieldOfView = originalFOV
    end
end

local function applyFullDayFog()
    pcall(function()
        lighting.ClockTime = 14
        lighting.Brightness = 2.2
        lighting.GlobalShadows = true
        lighting.Ambient = Color3.fromRGB(170,170,170)
        lighting.OutdoorAmbient = Color3.fromRGB(170,170,170)
        lighting.ColorShift_Bottom = Color3.fromRGB(0,0,0)
        lighting.ColorShift_Top = Color3.fromRGB(0,0,0)
        lighting.ExposureCompensation = 0.2
        lighting.GeographicLatitude = 41.733
        lighting.FogStart = 999999999
        lighting.FogEnd = 999999999

        if lighting:FindFirstChild("Atmosphere") then
            local atm = lighting.Atmosphere
            atm.Density = 0
            atm.Offset = 0
            atm.Haze = 0
            atm.Glare = 0
        end

        for _, v in pairs(lighting:GetDescendants()) do
            if v:IsA("Atmosphere") then
                v.Density = 0
                v.Haze = 0
            elseif v:IsA("BloomEffect")
                or v:IsA("BlurEffect")
                or v:IsA("SunRaysEffect")
                or v:IsA("DepthOfFieldEffect")
                or v:IsA("ColorCorrectionEffect") then
                v.Enabled = false
            end
        end
    end)
end

local function restoreLighting()
    pcall(function()
        lighting.ClockTime = 12
        lighting.Brightness = 1
        lighting.Ambient = Color3.fromRGB(127,127,127)
        lighting.OutdoorAmbient = Color3.fromRGB(127,127,127)
        lighting.ExposureCompensation = 0
        lighting.FogStart = 0
        lighting.FogEnd = 100000

        if lighting:FindFirstChild("Atmosphere") then
            local atm = lighting.Atmosphere
            atm.Density = 0.3
            atm.Haze = 2
        end

        for _, v in pairs(lighting:GetDescendants()) do
            if v:IsA("BloomEffect")
                or v:IsA("BlurEffect")
                or v:IsA("SunRaysEffect")
                or v:IsA("DepthOfFieldEffect")
                or v:IsA("ColorCorrectionEffect") then
                v.Enabled = true
            end
        end
    end)
end

local function toggleNoFog(state)
    noFogEnabled = state

    if state then
        applyFullDayFog()
        if noFogConn then noFogConn:Disconnect() end
        noFogConn = runService.RenderStepped:Connect(function()
            if noFogEnabled then
                applyFullDayFog()
            end
        end)
    else
        if noFogConn then
            noFogConn:Disconnect()
            noFogConn = nil
        end
        restoreLighting()
    end
end


StartFastAttack()
v4AutoEnabled = true
StartV4Auto()
toggleNoFog(true)
toggleAntiLava(true)

-- puente para el auto farm
A2800.Bring = function(mob)
    BringMobsEnabled = true
    BringEnemy(mob)
end
A2800.Origin = function(mob)
    local data = trackedMobs[mob]
    return data and data.origin.Position
end
end
task.spawn(A2800.Yeo)

-- Fast attack copiado del metodo de Quantum (quantum.lua):
--  * RegisterAttack (RE) + RegisterHit via require(Modules.Net):RemoteEvent("RegisterHit", true)
--  * hasta 2 objetivos (10 con Buddha) a <= 50 studs, ordenados por cercania
--  * parte golpeada al azar (brazos) y animacion de golpe rapida
local ATK_BODY_PARTS = { "RightLowerArm", "RightUpperArm", "LeftLowerArm", "LeftUpperArm", "RightHand", "LeftHand" }
local ATK_RANGE = 50
local ATK_TOOLTIPS = { Melee = true, Sword = true, ["Blox Fruit"] = true }
local AtkNetModule, AtkRegHit, AtkRegAttack, AtkCombatUtil

local function AtkLoadRemotes()
    local modules = ReplicatedStorage:FindFirstChild("Modules")
    local net = modules and modules:FindFirstChild("Net")
    if not net then return end
    if not AtkRegAttack then AtkRegAttack = net:FindFirstChild("RE/RegisterAttack") end
    if not AtkRegHit then
        pcall(function()
            AtkNetModule = AtkNetModule or require(net)
            AtkRegHit = AtkNetModule:RemoteEvent("RegisterHit", true)
        end)
        if not AtkRegHit then AtkRegHit = net:FindFirstChild("RE/RegisterHit") end
    end
    if not AtkCombatUtil and modules then
        pcall(function()
            local cu = modules:FindFirstChild("CombatUtil")
            if cu then AtkCombatUtil = require(cu) end
        end)
    end
end

-- Limpieza de versiones anteriores: si quedaron conexiones vivas en el executor (frenaban o
-- reemplazaban animaciones), se desconectan y se paran sus animaciones.
for _, key in ipairs({ "NoAttackAnimConn", "LooseCharConn" }) do
    local conn = getgenv()[key]
    if conn then
        pcall(function() conn:Disconnect() end)
        getgenv()[key] = nil
    end
end
pcall(function()
    local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    local animator = hum and hum:FindFirstChildOfClass("Animator")
    if animator then
        for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
            if track.Priority == Enum.AnimationPriority.Movement then track:Stop(0) end
        end
    end
end)

-- Diagnostico de ataque: dice por que NO se pego (max 1 linea cada 10 s por motivo)
local AtkWarnT = {}
local function AtkWhy(key, msg)
    if tick() - (AtkWarnT[key] or 0) < 10 then return end
    AtkWarnT[key] = tick()
    local h = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    TPLog("ATAQUE | " .. msg .. " | pos=" .. (h and V3(h.Position) or "?") .. " | suelo=" .. tostring(getgenv().GroundMode))
end

local function QuantumFastAttack(primaryMob, attackInterval)
    pcall(function()
        local char = LocalPlayer.Character
        local hrp = char and (char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart)
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local tool = char and char:FindFirstChildOfClass("Tool")
        if not hrp then return end
        if not tool then AtkWhy("notool", "sin arma equipada") return end
        if not ATK_TOOLTIPS[tool.ToolTip] then AtkWhy("tip", "arma con ToolTip no valido: " .. tostring(tool.Name) .. "/" .. tostring(tool.ToolTip)) return end

        AtkLoadRemotes()

        -- Objetivos: vivos, <= 50 studs, mas cercanos primero (max 2; 10 con Buddha)
        local maxHits = hrp:FindFirstChild("Buddha") and 10 or 2
        local cands = {}
        local part = ATK_BODY_PARTS[math.random(#ATK_BODY_PARTS)]
        for _, mob in ipairs(Workspace.Enemies:GetChildren()) do
            local mh = mob:FindFirstChild("Humanoid")
            local mr = mob:FindFirstChild("HumanoidRootPart") or mob.PrimaryPart
            if mr and mh and mh.Health > 0 and not mob:GetAttribute("IsBoat") then
                local d = (mr.Position - hrp.Position).Magnitude
                if d <= ATK_RANGE then
                    table.insert(cands, { mob, mob:FindFirstChild(part) or mr, d })
                end
            end
        end
        table.sort(cands, function(x, y)
            -- el objetivo actual va primero si esta en rango
            if x[1] == primaryMob then return true end
            if y[1] == primaryMob then return false end
            return x[3] < y[3]
        end)
        local hitTargets = {}
        for i = 1, math.min(#cands, maxHits) do
            table.insert(hitTargets, { cands[i][1], cands[i][2] })
        end

        if #hitTargets == 0 then
            AtkWhy("notarget", "ningun mob vivo a <= " .. ATK_RANGE .. " studs (mob objetivo: " .. tostring(primaryMob and primaryMob.Name) .. ")")
        end
        if #hitTargets > 0 then
            if AtkRegAttack and AtkRegHit then
                AtkRegAttack:FireServer(attackInterval)
                local token = tostring(LocalPlayer.UserId):sub(2, 4) .. tostring(coroutine.running()):sub(11, 15)
                AtkRegHit:FireServer(hitTargets[1][2], hitTargets, nil, nil, token)
            elseif tick() - (getgenv().LastAtkWarn or 0) > 30 then
                getgenv().LastAtkWarn = tick()
                TPLog("ATAQUE | faltan remotes: RegisterAttack=" .. tostring(AtkRegAttack ~= nil) .. " RegisterHit=" .. tostring(AtkRegHit ~= nil))
            end
        end
    end)
end

task.spawn(function()
    while IsActive() do
        local attackInterval = ATTACK_PATTERN[attackPatternIndex]
        attackPatternIndex = attackPatternIndex % #ATTACK_PATTERN + 1
        task.wait(attackInterval)
        -- solo pega si el farm marco un objetivo hace un instante
        if not CFG.XENO_ATTACK and AttackTarget and tick() - AttackTargetTick < 0.2 then
            QuantumFastAttack(AttackTarget, attackInterval)
        end
    end
end)

--====================================================================
-- 4. STATS, HAKI, MOVILIDAD Y AUTO GIRAR / ALMACENAR FRUTAS (QUANTUM)
--====================================================================
local LastPointLevel = nil
task.spawn(function()
    while IsActive() and task.wait(1) do
        pcall(function()
            local data = LocalPlayer:FindFirstChild("Data")
            if not data or not data.Points or not data:FindFirstChild("Level") then return end
            -- Puntos: solo al subir de nivel (y una vez al iniciar el script), nunca en bucle
            local curLv = data.Level.Value
            if curLv == LastPointLevel then return end
            LastPointLevel = curLv
            task.wait(1)   -- dejar que el servidor actualice los puntos del nivel nuevo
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
    while IsActive() and task.wait(2) do
        pcall(function()
            local char = LocalPlayer.Character
            if not char then return end
            local beli = LocalPlayer.Data.Beli.Value
            local lv   = LocalPlayer.Data.Level.Value

            -- Prioridad estricta: 1. Buso Haki ($25k) -> 2. TP rapido / Soru ($100k) -> 3. Saltar 10 veces / Geppo ($10k)
            -- Anti-spam: maximo un intento de compra cada 20 s, y solo si alcanza el dinero
            local canTryHaki = tick() - (getgenv().LastHakiTry or 0) > 20
            if canTryHaki then getgenv().LastHakiTry = tick() end
            if not canTryHaki then
                -- sin compras en este ciclo
            elseif not char:HasTag("Buso") then
                if beli >= 25000 then
                    pcall(function() CommF_:InvokeServer("BuyHaki", "Buso") end)
                end
            elseif not UnlockedSoru and not char:HasTag("Soru") and beli >= 100000 then
                local ok, res = pcall(function() return CommF_:InvokeServer("BuyHaki", "Soru") end)
                if ok and (res == 0 or res == true or (type(res) == "string" and string.find(res:lower(), "already"))) then
                    UnlockedSoru = true
                elseif beli >= 100000 then
                    local ok2, res2 = pcall(function() return CommF_:InvokeServer("BuyHaki", "Soru") end)
                    if ok2 and res2 ~= false then UnlockedSoru = true end
                end
            elseif not UnlockedGeppo and not char:HasTag("Geppo") and beli >= 10000 then
                local ok, res = pcall(function() return CommF_:InvokeServer("BuyHaki", "Geppo") end)
                if ok and (res == 0 or res == true or (type(res) == "string" and string.find(res:lower(), "already"))) then
                    UnlockedGeppo = true
                elseif beli >= 10000 then
                    local ok2, res2 = pcall(function() return CommF_:InvokeServer("BuyHaki", "Geppo") end)
                    if ok2 and res2 ~= false then UnlockedGeppo = true end
                end
            end

            -- Mantener Buso Haki activo (Quantum)
            if char:HasTag("Buso") and not char:FindFirstChild("HasBuso") and tick() - (getgenv().LastBusoTry or 0) > 15 then
                getgenv().LastBusoTry = tick()
                pcall(function() CommF_:InvokeServer("Buso") end)
                pcall(function() CommE_:FireServer("Buso", true) end)
            end
            local hasObv = char:FindFirstChild("HasObv") or char:FindFirstChild("KenHaki")
            if hasObv and hasObv:IsA("BoolValue") and not hasObv.Value and tick() - (getgenv().LastKenTry or 0) > 15 then
                getgenv().LastKenTry = tick()
                pcall(function() CommE_:FireServer("Ken", true) end)
            end
        end)
    end
end)

-- Registro de rolls de fruta en archivo + espera de 2 horas entre rolls.
-- El archivo guarda "fecha hora | epoch | resultado"; al reiniciar el script se lee el
-- ultimo epoch, asi la espera de 2h sigue contando aunque salgas y vuelvas a entrar.
-- Un archivo por cuenta: asi cada cuenta lleva su propia espera de 2h
local FRUIT_LOG_FILE  = A2800.Path("FruitRollLog_" .. string.gsub(LocalPlayer.Name, "[^%w_%-]", "_") .. ".txt")
A2800.Migrate(FRUIT_LOG_FILE)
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

-- Fruta aleatoria (RF/GachaNetworkRF, caja "ZiolesGacha").
-- Un solo intento cada 2h: la hora se guarda ANTES de llamar al remote, asi no se repite
-- aunque el servidor no conteste, falle la compra o cambies de servidor.
task.spawn(function()
    local result = "-"
    while IsActive() and task.wait(1) do
        pcall(function()
            local data = LocalPlayer:FindFirstChild("Data")
            if not data or not LocalPlayer.Character or data.Level.Value < 50 then return end

            local remaining = FRUIT_ROLL_WAIT - (os.time() - (getgenv().LastFruitRollTime or 0))
            if remaining > 0 then
                getgenv().LastFruitRoll = string.format("proximo en %dh %02dm | %s",
                    math.floor(remaining / 3600), math.floor(remaining % 3600 / 60), result)
                return
            end

            local mods = ReplicatedStorage:FindFirstChild("Modules")
            local net = mods and mods:FindFirstChild("Net")
            local rf = net and net:FindFirstChild("RF/GachaNetworkRF")
            if not rf then
                getgenv().LastFruitRoll = "no existe RF/GachaNetworkRF"
                return
            end

            getgenv().LastFruitRollTime = os.time()
            LogFruitRoll("Intento")
            result = "esperando respuesta"

            -- hilo aparte: si InvokeServer se cuelga, este bucle sigue vivo
            task.spawn(function()
                local ok, err = pcall(function()
                    A2800.RLog("GachaNetworkRF", "InvokeServer", { SpokeNPC = "Blox Fruit Gacha", Context = "Check", BoxName = "ZiolesGacha" })
                    local chk = rf:InvokeServer({ SpokeNPC = "Blox Fruit Gacha", Context = "Check", BoxName = "ZiolesGacha" })
                    if type(chk) ~= "table" then
                        result = "Check=" .. tostring(chk)
                        return
                    end
                    local cd = chk.Cooldown
                    if chk.RequirementsMet ~= true or (cd and cd.RequirementMet == false) then
                        result = "no se pudo (dinero o cooldown)"
                        return
                    end
                    A2800.RLog("GachaNetworkRF", "InvokeServer", { Context = "Purchase", BoxName = "ZiolesGacha" })
                    local r1 = rf:InvokeServer({ Context = "Purchase", BoxName = "ZiolesGacha" })
                    result = "Compra=" .. tostring(r1)
                    SetStatus("Fruta: compra enviada")
                end)
                if not ok then result = "error: " .. tostring(err) end
                TPLog("FRUTA | " .. result)
            end)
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

-- Sea 3: gacha del Death King (50 huesos por giro, por remoto, sin ir al NPC)
task.spawn(function()
    while IsActive() and task.wait(10) do
        pcall(function()
            if not Third_Sea then return end
            local bones, _, left = CommF_:InvokeServer("Bones", "Check")
            if (tonumber(bones) or 0) >= 50 and (tonumber(left) or 1) > 0 then
                local res = CommF_:InvokeServer("Bones", "Buy", 1, 1)
                TPLog("GACHA HUESOS | huesos=" .. tostring(bones) .. " | respuesta=" .. tostring(res))
            end
        end)
    end
end)

-- Auto guardar frutas (bloque aparte: si falla la compra, esto sigue funcionando)
task.spawn(function()
    local storeCooldown = {}
    while IsActive() and task.wait(1) do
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
                                TPLog("GUARDAR FRUTA | " .. getgenv().LastStore .. " | estado=" .. tostring(CurrentStatusText))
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

-- DIAGNOSTICO: registra el mensaje de desconexion/kick y, cada 20 s, lo que estaba haciendo.
-- Si te saca del juego, abre TPLog_<cuenta>.txt: las ultimas lineas dicen que pasaba justo antes.
task.spawn(function()
    local function Ctx()
        local h = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        return string.format("estado=%s | pos=%s | tienda=%s | ruleta=%s",
            tostring(CurrentStatusText), h and V3(h.Position) or "?",
            tostring(getgenv().LastStore), tostring(getgenv().LastFruitRoll))
    end
    pcall(function()
        game:GetService("GuiService").ErrorMessageChanged:Connect(function(msg)
            if msg and msg ~= "" then TPLog("DESCONEXION | mensaje=" .. tostring(msg) .. " | " .. Ctx()) end
        end)
    end)
    pcall(function()
        LocalPlayer.OnTeleport:Connect(function(st)
            TPLog("TELEPORT | estado=" .. tostring(st) .. " | " .. Ctx())
        end)
    end)
    while IsActive() and task.wait(20) do
        local mem, fps = "?", "?"
        pcall(function() mem = string.format("%dMB", game:GetService("Stats"):GetTotalMemoryUsageMb()) end)
        pcall(function() fps = string.format("%d", workspace:GetRealPhysicsFPS()) end)
        TPLog("LATIDO | mem=" .. mem .. " fps=" .. fps .. " | " .. Ctx())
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
        { upper = 14, mon = "Monkey", quest = "JungleQuest", qlv = 1, cq = CFrame.new(-1679.76, 48.74, 175.64), cm = CFrame.new(-1402.74609, 98.5633316, 90.6417007, 0.836947978, 0, 0.547282517, -0, 1, -0, -0.547282517, 0, 0.836947978) },
        { upper = 29, mon = "Gorilla", quest = "JungleQuest", qlv = 2, cq = CFrame.new(-1679.76, 48.74, 175.64), cm = CFrame.new(-1267.89001, 66.2034225, -531.818115, -0.813996196, -5.25169774e-08, -0.580869019, -5.58769671e-08, 1, -1.21082593e-08, 0.580869019, 2.26011476e-08, -0.813996196) },
        { upper = 39, mon = "Pirate", quest = "BuggyQuest1", qlv = 1, cq = CFrame.new(-1151.59, 16.62, 3863.12), cm = CFrame.new(-1311.44727, 4.77785587, 3878.10913, -0.266229719, 2.94305789e-08, -0.963909626, -1.10684184e-07, 1, 6.11032362e-08, 0.963909626, 1.22957047e-07, -0.266229719) },
        { upper = 59, mon = "Brute", quest = "BuggyQuest1", qlv = 2, cq = CFrame.new(-1151.59, 16.62, 3863.12), cm = CFrame.new(-1349.54773, 4.77724838, 4440.31836, 0.905865192, -0.000296127051, -0.423566043, -1.13833148e-05, 0.999999762, -0.000723473262, 0.423566163, 0.000660190824, 0.905864954) },
        { upper = 74, mon = "Desert Bandit", quest = "DesertQuest", qlv = 1, cq = CFrame.new(920.72, 4.91, 4203.28), cm = CFrame.new(1054.46924, 28.8281326, 4487.78516, 0.095742099, 9.99517002e-09, 0.995405734, 3.27853407e-08, 1, -1.31947298e-08, -0.995405734, 3.38979973e-08, 0.095742099) },
        { upper = 89, mon = "Desert Officer", quest = "DesertQuest", qlv = 2, cq = CFrame.new(920.72, 4.91, 4203.28), cm = CFrame.new(1539.19324, 1.63675952, 4372.31982, 0.367986321, -7.58386349e-08, -0.929831564, -1.96705994e-08, 1, -8.93464929e-08, 0.929831564, 5.11685769e-08, 0.367986321) },
        { upper = 99, mon = "Snow Bandit", quest = "SnowQuest", qlv = 1, cq = CFrame.new(1400.56, 77.39, -1311.29), cm = CFrame.new(1412.92346, 55.3503647, -1260.62036, -0.246266365, -0.0169920288, -0.969053388, 0.000432241941, 0.999844253, -0.0176417865, 0.969202161, -0.00476344163, -0.246220857) },
        { upper = 119, mon = "Snowman", quest = "SnowQuest", qlv = 2, cq = CFrame.new(1400.56, 77.39, -1311.29), cm = CFrame.new(1376.86401, 97.2779999, -1396.93115, -0.986755967, 7.71178321e-08, -0.162211925, 7.71531674e-08, 1, 6.08143536e-09, 0.162211925, -6.51427134e-09, -0.986755967) },
        { upper = 149, mon = "Chief Petty Officer", quest = "MarineQuest2", qlv = 1, cq = CFrame.new(-4699.33, 4.74, 4227.64), cm = CFrame.new(-4882.8623, 22.6520386, 4255.53516, 0.273695946, -5.40380647e-08, -0.96181643, 4.37720793e-08, 1, -4.37274998e-08, 0.96181643, -3.01326679e-08, 0.273695946) },
        { upper = 174, mon = "Sky Bandit", quest = "SkyQuest", qlv = 1, cq = CFrame.new(-5406.29, 410.11, -694.04), cm = CFrame.new(-4959.51367, 365.39267, -2974.56812, 0.964867651, 7.74418396e-08, 0.262737453, -6.95931988e-08, 1, -3.91783708e-08, -0.262737453, 1.95171506e-08, 0.964867651) },
        { upper = 189, mon = "Dark Master", quest = "SkyQuest", qlv = 2, cq = CFrame.new(-5406.29, 410.11, -694.04), cm = CFrame.new(-5079.98096, 376.477356, -2194.17139, 0.465965867, -3.69776352e-08, 0.884802461, 3.40249851e-09, 1, 4.00000886e-08, -0.884802461, -1.56281423e-08, 0.465965867) },
        { upper = 209, mon = "Prisoner", quest = "PrisonerQuest", qlv = 1, cq = CFrame.new(5208.34, 18.87, 736.59), cm = CFrame.new(5098.97, -0.32, 474.24) },
        { upper = 224, mon = "Dangerous Prisoner", quest = "PrisonerQuest", qlv = 2, cq = CFrame.new(5208.34, 18.87, 736.59), cm = CFrame.new(5654.56, 15.63, 866.30) },
        { upper = 249, mon = "Ruthless Prisoner", quest = "ImpelQuest", qlv = 1, cq = CFrame.new(5320.67, 18.89, 856.28), cm = CFrame.new(5192, 3, 686) },
        { upper = 274, mon = "Toga Warrior", quest = "ColosseumQuest", qlv = 1, cq = CFrame.new(-1342.26, 11.15, -2928.58), cm = CFrame.new(-1779.97583, 44.6077499, -2736.35474, 0.984437346, 4.10396339e-08, 0.175734788, -3.62286876e-08, 1, -3.05844168e-08, -0.175734788, 2.3741821e-08, 0.984437346) },
        { upper = 299, mon = "Gladiator", quest = "ColosseumQuest", qlv = 2, cq = CFrame.new(-1342.26, 11.15, -2928.58), cm = CFrame.new(-1274.75903, 58.1895943, -3188.16309, 0.464524001, 6.21005611e-08, 0.885560572, -4.80449414e-09, 1, -6.76054768e-08, -0.885560572, 2.71497012e-08, 0.464524001) },
        { upper = 324, mon = "Military Soldier", quest = "MagmaQuest", qlv = 1, cq = CFrame.new(-5308.87, 17.03, 8482.70), cm = CFrame.new(-5363.01123, 41.5056877, 8548.47266, -0.578253984, -3.29503091e-10, 0.815856814, 9.11209668e-08, 1, 6.498761e-08, -0.815856814, 1.11920997e-07, -0.578253984) },
        { upper = 374, mon = "Military Spy", quest = "MagmaQuest", qlv = 2, cq = CFrame.new(-5308.87, 17.03, 8482.70), cm = CFrame.new(-5787.99023, 120.864456, 8762.25293, -0.188358366, -1.84706277e-08, 0.982100308, -1.23782129e-07, 1, -4.93306951e-09, -0.982100308, -1.22495649e-07, -0.188358366) },
        { upper = 399, mon = "Fishman Warrior", quest = "FishmanQuest", qlv = 1, cq = CFrame.new(61122.5625, 18.4716396, 1568.16504, 0.893533468, 3.95251609e-09, 0.448996574, -2.34327455e-08, 1, 3.78297464e-08, -0.448996574, -4.43233645e-08, 0.893533468), cm = CFrame.new(60946.6094, 48.6735229, 1525.91687, -0.0817126185, 8.90751153e-08, 0.996655822, 2.00889794e-08, 1, -8.77269599e-08, -0.996655822, 1.28533992e-08, -0.0817126185) },
        { upper = 449, mon = "Fishman Commando", quest = "FishmanQuest", qlv = 2, cq = CFrame.new(61122.5625, 18.4716396, 1568.16504), cm = CFrame.new(60946.6094, 48.6735229, 1525.916871) },
        { upper = 474, mon = "God's Guard", quest = "SkyExp1Quest", qlv = 1, cq = CFrame.new(-4721.71436, 845.277161, -1954.20105), cm = CFrame.new(-4716.95703, 853.089722, -1933.925427) },
        { upper = 524, mon = "Shanda", quest = "SkyExp1Quest", qlv = 2, cq = CFrame.new(-7859.09814, 5544.19043, -381.476196, -0.422592998, 0, 0.906319618, 0, 1, 0, -0.906319618, 0, -0.422592998), cm = CFrame.new(-7904.57373, 5584.37646, -459.62973, 0.65171206, 5.11171692e-08, 0.758466363, -4.76232476e-09, 1, -6.33034247e-08, -0.758466363, 3.76435416e-08, 0.65171206) },
        -- Sky Quest Giver 2 (Royal Squad / Royal Soldier): antes cq = CFrame.new(-7906.81592, 5634.6626, -1411.99194)
        { upper = 549, mon = "Royal Squad", quest = "SkyExp2Quest", qlv = 1, cq = CFrame.new(-7033.10, 5590.57, 1353.11), cm = CFrame.new(-7555.04199, 5606.90479, -1303.24744, -0.896107852, -9.6057462e-10, -0.443836004, -4.24974544e-09, 1, 6.41599973e-09, 0.443836004, 7.63560326e-09, -0.896107852) },
        { upper = 624, mon = "Royal Soldier", quest = "SkyExp2Quest", qlv = 2, cq = CFrame.new(-7033.10, 5590.57, 1353.11), cm = CFrame.new(-7837.31152, 5649.65186, -1791.08582, -0.716008604, 0.0104285581, -0.698013008, 5.02521061e-06, 0.99988848, 0.0149335321, 0.69809103, 0.0106890313, -0.715928733) },
        { upper = 649, mon = "Galley Pirate", quest = "FountainQuest", qlv = 1, cq = CFrame.new(5263.49, 74.91, 4087.62), cm = CFrame.new(5569.80518, 38.5269432, 3849.01196, 0.896460414, 3.98027495e-08, 0.443124533, -1.34262139e-08, 1, -6.26611296e-08, -0.443124533, 5.02237434e-08, 0.896460414) },
        { upper = math.huge, mon = "Galley Captain", quest = "FountainQuest", qlv = 2, cq = CFrame.new(5263.49, 74.91, 4087.62), cm = CFrame.new(5782.90186, 94.5326462, 4716.78174, 0.361808896, -1.24757526e-06, -0.932252586, 2.16989656e-06, 1, -4.96097414e-07, 0.932252586, -1.84339774e-06, 0.361808896) },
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
        { upper = 1124, mon = "Lab Subordinate", quest = "IceSideQuest", qlv = 1, cq = CFrame.new(-6231.27, 80.93, -4851.32), cm = CFrame.new(-5769.2041, 37.9288292, -4468.38721, -0.569419742, -2.49055017e-08, 0.822046936, -6.96206541e-08, 1, -1.79282633e-08, -0.822046936, -6.74401548e-08, -0.569419742) },
        { upper = 1174, mon = "Horned Warrior", quest = "IceSideQuest", qlv = 2, cq = CFrame.new(-6231.27, 80.93, -4851.32), cm = CFrame.new(-6401.27979, 15.9775667, -5948.24316, 0.388303697, 0, -0.921531856, 0, 1, 0, 0.921531856, 0, 0.388303697) },
        { upper = 1199, mon = "Magma Ninja", quest = "FireSideQuest", qlv = 1, cq = CFrame.new(-5403.37, 28.28, -5371.70), cm = CFrame.new(-5466.06445, 57.6952019, -5837.42822, -0.988835871, 0, -0.149006829, 0, 1, 0, 0.149006829, 0, -0.988835871) },
        { upper = 1249, mon = "Lava Pirate", quest = "FireSideQuest", qlv = 2, cq = CFrame.new(-5403.37, 28.28, -5371.70), cm = CFrame.new(-5169.71729, 34.1234779, -4669.73633, -0.196780294, 0, 0.98044765, 0, 1.00000012, -0, -0.98044765, 0, -0.196780294) },
        { upper = 1274, mon = "Ship Deckhand", quest = "ShipQuest1", qlv = 1, cq = CFrame.new(1040.56, 124.94, 32909.11), cm = CFrame.new(1163.80872, 138.288452, 33058.4258, -0.998580813, 5.49076979e-08, -0.0532564968, 5.57436763e-08, 1, -1.42118655e-08, 0.0532564968, -1.71604082e-08, -0.998580813) },
        { upper = 1299, mon = "Ship Engineer", quest = "ShipQuest1", qlv = 2, cq = CFrame.new(1040.56, 124.94, 32909.11), cm = CFrame.new(921.30249023438, 125.400390625, 32937.34375) },
        { upper = 1324, mon = "Ship Steward", quest = "ShipQuest2", qlv = 1, cq = CFrame.new(974.08, 124.94, 33253.62), cm = CFrame.new(917.96057128906, 136.89932250977, 33343.4140625) },
        { upper = 1349, mon = "Ship Officer", quest = "ShipQuest2", qlv = 2, cq = CFrame.new(974.08, 124.94, 33253.62), cm = CFrame.new(944.44964599609, 181.40081787109, 33278.9453125) },
        { upper = 1374, mon = "Arctic Warrior", quest = "FrostQuest", qlv = 1, cq = CFrame.new(5667.6582, 26.7997818, -6486.08984, -0.933587909, 0, -0.358349502, 0, 1, 0, 0.358349502, 0, -0.933587909), cm = CFrame.new(5878.23486, 81.3886948, -6136.35596, -0.451037169, 2.3908234e-07, 0.892505825, -1.08168464e-07, 1, -3.22542007e-07, -0.892505825, -2.4201924e-07, -0.451037169) },
        { upper = 1424, mon = "Snow Lurker", quest = "FrostQuest", qlv = 2, cq = CFrame.new(5667.6582, 26.7997818, -6486.08984, -0.933587909, 0, -0.358349502, 0, 1, 0, 0.358349502, 0, -0.933587909), cm = CFrame.new(5513.36865, 60.546711, -6809.94971, -0.958693981, -1.65617333e-08, 0.284439981, -4.07668654e-09, 1, 4.44854642e-08, -0.284439981, 4.14883701e-08, -0.958693981) },
        { upper = 1449, mon = "Sea Soldier", quest = "ForgottenQuest", qlv = 1, cq = CFrame.new(-3054.44458, 235.544281, -10142.8193, 0.990270376, -0, -0.13915664, 0, 1, -0, 0.13915664, 0, 0.990270376), cm = CFrame.new(-3115.78223, 63.8785706, -9808.38574, -0.913427353, 3.11199457e-08, 0.407000452, 7.79564235e-09, 1, -5.89660658e-08, -0.407000452, -5.06883708e-08, -0.913427353) },
        { upper = math.huge, mon = "Water Fighter", quest = "ForgottenQuest", qlv = 2, cq = CFrame.new(-3054.44458, 235.544281, -10142.8193, 0.990270376, -0, -0.13915664, 0, 1, -0, 0.13915664, 0, 0.990270376), cm = CFrame.new(-3212.99683, 263.809296, -10551.8799, 0.742111444, -5.59139615e-08, -0.670276582, 1.69155214e-08, 1, -6.46908234e-08, 0.670276582, 3.66697037e-08, 0.742111444) },
    },
    Sea3 = {
        { upper = 1524, mon = "Pirate Millionaire", quest = "PiratePortQuest", qlv = 1, cq = CFrame.new(-450.11, 107.68, 5950.73), cm = CFrame.new(81.164993286133, 43.755737304688, 5724.7021484375) },
        { upper = 1574, mon = "Pistol Billionaire", quest = "PiratePortQuest", qlv = 2, cq = CFrame.new(-450.11, 107.68, 5950.73), cm = CFrame.new(81.164993286133, 43.755737304688, 5724.7021484375) },
        { upper = 1599, mon = "Dragon Crew Warrior", quest = "DragonCrewQuest", qlv = 1, cq = CFrame.new(6735.11, 126.99, -711.10), cm = CFrame.new(6241.9951171875, 51.522083282471, -1243.9771728516) },
        { upper = 1624, mon = "Dragon Crew Archer", quest = "DragonCrewQuest", qlv = 2, cq = CFrame.new(6735.11, 126.99, -711.10), cm = CFrame.new(6488.9155273438, 383.38375854492, -110.66246032715) },
        { upper = 1649, mon = "Hydra Enforcer", quest = "VenomCrewQuest", qlv = 1, cq = CFrame.new(5214.34, 1003.47, 759.51), cm = CFrame.new(4620.62, 1002.30, 399.09) },
        { upper = 1699, mon = "Venomous Assailant", quest = "VenomCrewQuest", qlv = 2, cq = CFrame.new(5214.34, 1003.47, 759.51), cm = CFrame.new(4697.59, 1100.65, 946.40) },
        { upper = 1724, mon = "Marine Commodore", quest = "MarineTreeIsland", qlv = 1, cq = CFrame.new(2485.73, 73.35, -6788.62), cm = CFrame.new(2490.0844726563, 190.4232635498, -7160.0502929688) },
        { upper = 1774, mon = "Marine Rear Admiral", quest = "MarineTreeIsland", qlv = 2, cq = CFrame.new(2485.73, 73.35, -6788.62), cm = CFrame.new(3951.3903808594, 229.11549377441, -6912.81640625) },
        { upper = 1799, mon = "Fishman Raider", quest = "DeepForestIsland3", qlv = 1, cq = CFrame.new(-10581.6563, 330.872955, -8761.18652, -0.882952213, 0, 0.469463557, 0, 1, 0, -0.469463557, 0, -0.882952213), cm = CFrame.new(-10322.400390625, 390.94473266602, -8580.0908203125) },
        { upper = 1824, mon = "Fishman Captain", quest = "DeepForestIsland3", qlv = 2, cq = CFrame.new(-10581.6563, 330.872955, -8761.18652, -0.882952213, 0, 0.469463557, 0, 1, 0, -0.469463557, 0, -0.882952213), cm = CFrame.new(-11194.541992188, 442.02795410156, -8608.806640625) },
        { upper = 1849, mon = "Forest Pirate", quest = "DeepForestIsland", qlv = 1, cq = CFrame.new(-13234.04, 331.488495, -7625.40137, 0.707134247, -0, -0.707079291, 0, 1, -0, 0.707079291, 0, 0.707134247), cm = CFrame.new(-13225.809570313, 428.19387817383, -7753.1245117188) },
        { upper = 1899, mon = "Mythological Pirate", quest = "DeepForestIsland", qlv = 2, cq = CFrame.new(-13234.04, 331.488495, -7625.40137, 0.707134247, -0, -0.707079291, 0, 1, -0, 0.707079291, 0, 0.707134247), cm = CFrame.new(-13869.172851563, 564.95251464844, -7084.4135742188) },
        { upper = 1924, mon = "Jungle Pirate", quest = "DeepForestIsland2", qlv = 1, cq = CFrame.new(-12680.3818, 389.971039, -9902.01953, -0.0871315002, 0, 0.996196866, 0, 1, 0, -0.996196866, 0, -0.0871315002), cm = CFrame.new(-11982.221679688, 376.32522583008, -10451.415039063) },
        { upper = 1974, mon = "Musketeer Pirate", quest = "DeepForestIsland2", qlv = 2, cq = CFrame.new(-12680.3818, 389.971039, -9902.01953, -0.0871315002, 0, 0.996196866, 0, 1, 0, -0.996196866, 0, -0.0871315002), cm = CFrame.new(-13282.3046875, 496.23684692383, -9565.150390625) },
        { upper = 1999, mon = "Reborn Skeleton", quest = "HauntedQuest1", qlv = 1, cq = CFrame.new(-9479.22, 141.21, 5566.09), cm = CFrame.new(-8817.880859375, 191.16761779785, 6298.6557617188) },
        { upper = 2024, mon = "Living Zombie", quest = "HauntedQuest1", qlv = 2, cq = CFrame.new(-9479.22, 141.21, 5566.09), cm = CFrame.new(-10125.234375, 183.94705200195, 6242.013671875) },
        { upper = 2049, mon = "Demonic Soul", quest = "HauntedQuest2", qlv = 1, cq = CFrame.new(-9516.99, 172.02, 6078.46), cm = CFrame.new(-9712.03125, 204.69589233398, 6193.322265625) },
        { upper = 2074, mon = "Posessed Mummy", quest = "HauntedQuest2", qlv = 2, cq = CFrame.new(-9516.99, 172.02, 6078.46), cm = CFrame.new(-9545.7763671875, 69.619895935059, 6339.5615234375) },
        { upper = 2099, mon = "Peanut Scout", quest = "NutsIslandQuest", qlv = 1, cq = CFrame.new(-2105.53, 37.25, -10195.51), cm = CFrame.new(-2098.07544, 192.611862, -10248.8867, 0.983392298, -9.57031787e-08, 0.181492642, 8.7276355e-08, 1, 5.44169616e-08, -0.181492642, -3.76732068e-08, 0.983392298) },
        { upper = 2124, mon = "Peanut President", quest = "NutsIslandQuest", qlv = 2, cq = CFrame.new(-2105.53, 37.25, -10195.51), cm = CFrame.new(-1876.95959, 192.610947, -10542.2939, 0.0553516336, -2.83836812e-08, 0.998466909, -6.89634405e-10, 1, 2.84654931e-08, -0.998466909, -2.26418861e-09, 0.0553516336) },
        { upper = 2149, mon = "Ice Cream Chef", quest = "IceCreamIslandQuest", qlv = 1, cq = CFrame.new(-819.38, 64.93, -10967.28), cm = CFrame.new(-821.614075, 208.39537, -10990.7617, -0.870096624, 3.18909272e-08, 0.492881238, -1.8357893e-08, 1, -9.71107568e-08, -0.492881238, -9.35439957e-08, -0.870096624) },
        { upper = 2199, mon = "Ice Cream Commander", quest = "IceCreamIslandQuest", qlv = 2, cq = CFrame.new(-819.38, 64.93, -10967.28), cm = CFrame.new(-610.11669921875, 208.26904296875, -11253.686523438) },
        { upper = 2224, mon = "Cookie Crafter", quest = "CakeQuest1", qlv = 1, cq = CFrame.new(-2022.30, 36.93, -12030.98), cm = CFrame.new(-2286.684326171875, 146.5656280517578, -12226.8818359375) },
        { upper = 2249, mon = "Cake Guard", quest = "CakeQuest1", qlv = 2, cq = CFrame.new(-2022.30, 36.93, -12030.98), cm = CFrame.new(-1817.9747314453125, 209.5632781982422, -12288.9228515625) },
        { upper = 2274, mon = "Baking Staff", quest = "CakeQuest2", qlv = 1, cq = CFrame.new(-1928.32, 37.73, -12840.63), cm = CFrame.new(-1818.347900390625, 93.41275787353516, -12887.66015625) },
        { upper = 2299, mon = "Head Baker", quest = "CakeQuest2", qlv = 2, cq = CFrame.new(-1928.32, 37.73, -12840.63), cm = CFrame.new(-2288.795166015625, 106.9419174194336, -12811.111328125) },
        { upper = 2324, mon = "Cocoa Warrior", quest = "ChocQuest1", qlv = 1, cq = CFrame.new(231.75, 23.90, -12200.29), cm = CFrame.new(-21.55, 80.57, -12352.39) },
        { upper = 2349, mon = "Chocolate Bar Battler", quest = "ChocQuest1", qlv = 2, cq = CFrame.new(231.75, 23.90, -12200.29), cm = CFrame.new(582.59, 77.19, -12463.16) },
        { upper = 2374, mon = "Sweet Thief", quest = "ChocQuest2", qlv = 1, cq = CFrame.new(151.20, 23.89, -12774.62), cm = CFrame.new(165.19, 76.06, -12600.84) },
        { upper = 2399, mon = "Candy Rebel", quest = "ChocQuest2", qlv = 2, cq = CFrame.new(151.20, 23.89, -12774.62), cm = CFrame.new(134.87, 77.25, -12876.55) },
        { upper = 2424, mon = "Candy Pirate", quest = "CandyQuest1", qlv = 1, cq = CFrame.new(-1164.50, 59.27, -14492.62), cm = CFrame.new(-1310.50, 26.02, -14562.40) },
        { upper = 2449, mon = "Snow Demon", quest = "CandyQuest1", qlv = 2, cq = CFrame.new(-1164.50, 59.27, -14492.62), cm = nil },
        { upper = 2474, mon = "Isle Outlaw", quest = "TikiQuest1", qlv = 1, cq = CFrame.new(-16548.82, 55.61, -172.81), cm = CFrame.new(-16479.90, 226.61, -300.31) },
        { upper = 2499, mon = "Island Boy", quest = "TikiQuest1", qlv = 2, cq = CFrame.new(-16548.82, 55.61, -172.81), cm = CFrame.new(-16849.40, 192.87, -150.79) },
        { upper = 2524, mon = "Sun-kissed Warrior", quest = "TikiQuest2", qlv = 1, cq = CFrame.new(-16541.02, 54.77, 1051.46), cm = CFrame.new(-16347, 64, 984) },
        { upper = 2549, mon = "Isle Champion", quest = "TikiQuest2", qlv = 2, cq = CFrame.new(-16541.02, 54.77, 1051.46), cm = CFrame.new(-16602.10, 130.39, 1087.25) },
        { upper = 2574, mon = "Serpent Hunter", quest = "TikiQuest3", qlv = 1, cq = CFrame.new(-16665.19, 104.60, 1579.69), cm = CFrame.new(-16679.48, 176.75, 1474.40) },
        { upper = 2599, mon = "Skull Slayer", quest = "TikiQuest3", qlv = 2, cq = CFrame.new(-16665.19, 104.60, 1579.69), cm = CFrame.new(-16759.59, 71.28, 1595.34) },
        { upper = 2624, mon = "Reef Bandit", quest = "SubmergedQuest1", qlv = 1, cq = CFrame.new(10780.64, -2088.41, 9260.45), cm = CFrame.new(10736.62, -2087.84, 9338.49) },
        { upper = 2649, mon = "Coral Pirate", quest = "SubmergedQuest1", qlv = 2, cq = CFrame.new(10780.64, -2088.41, 9260.45), cm = CFrame.new(10965.10, -2158.88, 9177.26) },
        { upper = 2674, mon = "Sea Chanter", quest = "SubmergedQuest2", qlv = 1, cq = CFrame.new(10883.60, -2086.89, 10034.02), cm = CFrame.new(10621.03, -2087.84, 10102.03) },
        { upper = 2699, mon = "Ocean Prophet", quest = "SubmergedQuest2", qlv = 2, cq = CFrame.new(10883.60, -2086.89, 10034.02), cm = CFrame.new(11056.14, -2001.67, 10117.45) },
        { upper = 2724, mon = "High Disciple", quest = "SubmergedQuest3", qlv = 1, cq = CFrame.new(9637.29, -1993.14, 9616.30), cm = CFrame.new(9828.09, -1940.91, 9693.06) },
        { upper = math.huge, mon = "Grand Devotee", quest = "SubmergedQuest3", qlv = 2, cq = CFrame.new(9637.29, -1993.14, 9616.30), cm = CFrame.new(9557.58, -1928.04, 9859.18) },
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
        if best and (math.abs(best.Position.Y - hintCF.Position.Y) > 300
           or (best.Position - hintCF.Position).Magnitude > 1000) then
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

-- NPC de mision buscado en el mapa por su NOMBRE EXACTO (Workspace.NPCs, luego ReplicatedStorage.NPCs,
-- y como ultimo recurso cualquier descendiente de Workspace). Si hay varios con ese nombre se queda con
-- el mas cercano a hintCF; minY descarta los del piso de abajo (ej. cielo alto: Y >= SKY_HIGH_MIN_Y).
local QUEST_NPC_NAME = {
    SkyExp2Quest = "Sky Quest Giver 2",   -- Royal Squad / Royal Soldier
}
local function NPCModelCFrame(m)
    if m:IsA("BasePart") then return m.CFrame end
    if m:IsA("Model") then
        local r = m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart
        if r then return r.CFrame end
        local ok, pv = pcall(function() return m:GetPivot() end)
        if ok then return pv end
    end
    return nil
end

local function FindQuestNPCByName(questName, hintCF, minY)
    local npcName = QUEST_NPC_NAME[questName]
    if not npcName then return nil end
    local cands = {}
    local function consider(inst)
        local c = NPCModelCFrame(inst)
        if c and (not minY or c.Position.Y >= minY) then table.insert(cands, c) end
    end
    for _, root in ipairs({ Workspace:FindFirstChild("NPCs"), ReplicatedStorage:FindFirstChild("NPCs") }) do
        if root then
            for _, ch in ipairs(root:GetChildren()) do
                if ch.Name == npcName then consider(ch) end
            end
        end
    end
    if #cands == 0 then
        -- ultimo recurso: buscar el nombre exacto en todo el Workspace
        for _, d in ipairs(Workspace:GetDescendants()) do
            if d.Name == npcName and (d:IsA("Model") or d:IsA("BasePart")) then consider(d) end
        end
    end
    if #cands == 0 then return nil end
    local best, bestD = cands[1], math.huge
    if hintCF then
        for _, c in ipairs(cands) do
            local d = (c.Position - hintCF.Position).Magnitude
            if d < bestD then best, bestD = c, d end
        end
    end
    local key = tostring(questName) .. V3(best.Position)
    if getgenv().LastNPCByName ~= key then
        getgenv().LastNPCByName = key
        TPLog(string.format("QUESTNPC por nombre | %s | %s | candidatos=%d", npcName, V3(best.Position), #cands))
    end
    return best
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
-- CIELO (Sea 1): subir/bajar con el portal del juego (remote requestEntrance), sin romper nubes
-- Coordenadas tomadas del remote spy (CommF_ "requestEntrance"):
--   SKY_LOW  = zona de las nubes / Sky     SKY_HIGH = Sky2 (isla alta)
--====================================================================
local SKY_LOW        = Vector3.new(-4166.61, 1093.70, -347.16)
local SKY_HIGH       = Vector3.new(-6023.58, 5469.72, 2203.31)
-- Puerta/portal de BAJADA en Upper Skylands (posicion capturada en el juego)
local SKY_DOWN_DOOR  = Vector3.new(-6021.53, 5469.23, 2214.81)
-- Lugar EXACTO de farmeo de la mision de Royal Soldier (cielo alto): se va ahi y se espera ahi
local SKY_FARM_SPOT  = Vector3.new(-7031.87, 5598.53, 964.99)
local SKY_FARM_SPOTS = { ["Royal Soldier"] = SKY_FARM_SPOT }
local SKY_HIGH_MIN_Y = 2200  -- Upper Skylands esta muy por encima de las nubes (Y~1092)
-- Mobs que viven arriba (si ya estas arriba, no bajar)
local UPPER_SKY_MOBS = { ["Shanda"] = true, ["Royal Squad"] = true, ["Royal Soldier"] = true }
-- Zona de farmeo del cielo alto: mobs/posiciones fuera de este radio (horizontal) o altura se ignoran,
-- asi no persigue mobs caidos al vacio ni se aleja del spawn. Ajusta si tu zona es mas grande.
local SKY_ZONE_RADIUS = 400
local SKY_ZONE_DY     = 80
-- Royal Soldier: si al esperar esta a mas de esto del centro de los spawns, primero vuela alli y luego se queda quieto
local SKY_HOLD_RADIUS = 120
-- Royal Soldier: radio alrededor del NPC de la mision en el que se considera "ya esta ahi" (se queda quieto)
local SKY_NPC_HOLD_RADIUS = 30
-- Solo mobs de Upper Skylands necesitan subir por el portal
local SKY_CLIMB_MOBS = { ["Shanda"] = true, ["Royal Squad"] = true, ["Royal Soldier"] = true }

-- SkyPortal: igual que el de Fishman. Cerca de la entrada se fuerza el remote requestEntrance(dest)
-- y se espera a que cambie la altura. Si falla 3 veces, se desactiva 60 s y quien llama usa su respaldo
-- (bajar = vuelo recto de respaldo; subir = se reintenta, ya no se rompen nubes).
local SkyPortalOffUntil = 0
local function SkyPortal(dest, label, entryPos)
    if tick() < SkyPortalOffUntil then return false end
    local goingUp = dest.Y >= SKY_HIGH_MIN_Y
    for attempt = 1, 3 do
        if not IsActive() then return false end
        local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if not hrp then return false end
        if (hrp.Position.Y >= SKY_HIGH_MIN_Y) == goingUp then return true end  -- ya estamos en el destino
        if (hrp.Position - entryPos).Magnitude > (goingUp and 40 or 4) then
            SetStatus("Cielo: yendo a la entrada (" .. tostring(label) .. ")...")
            TweenTo(CFrame.new(entryPos))
            task.wait(0.3)
        end
        if not goingUp then
            -- Bajar: meterse DENTRO de la puerta (cruzarla) probando pequenos desplazamientos
            for _, off in ipairs({ Vector3.new(0, 0, 0), Vector3.new(3, 0, 0), Vector3.new(-3, 0, 0),
                                   Vector3.new(0, 0, 3), Vector3.new(0, 0, -3), Vector3.new(0, -3, 0),
                                   Vector3.new(0, 3, 0), Vector3.new(6, 0, 6) }) do
                local h = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                if not h or h.Position.Y < SKY_HIGH_MIN_Y then break end
                TweenTo(CFrame.new(entryPos + off))
                task.wait(0.4)
            end
            local h2 = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            if h2 and h2.Position.Y < SKY_HIGH_MIN_Y then return true end
        end
        SetStatus("Cielo: remote requestEntrance (" .. tostring(label) .. ") " .. attempt .. "/3")
        local ok, res = pcall(function() return CommF_:InvokeServer("requestEntrance", dest) end)
        TPLog("PORTAL Sky intento " .. attempt .. " | " .. tostring(label) .. " | ok=" .. tostring(ok) .. " res=" .. tostring(res))
        local t0 = tick()
        while IsActive() and tick() - t0 < 4 do
            local h = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            if h and (h.Position.Y >= SKY_HIGH_MIN_Y) == goingUp then return true end
            task.wait(0.2)
        end
    end
    if not goingUp then SkyPortalOffUntil = tick() + 60 end  -- al bajar hay respaldo (vuelo recto); al subir se reintenta
    TPLog("PORTAL Sky fallo 3 veces | " .. tostring(label))
    return false
end

-- Bajar del cielo alto: portal primero, vuelo recto como respaldo
local function SkyDescend()
    if SkyPortal(SKY_LOW, "bajar", SKY_DOWN_DOOR) then return end
    TweenTo(CFrame.new(SKY_LOW))
end

-- Entrada del portal del cielo (punto desde donde se fuerza el remote requestEntrance).
-- Ya NO se rompen nubes ni se hacen clics sobre ellas: se usa solo el portal y, si falla, vuelo directo.
local SKY_PORTAL_ENTRY = Vector3.new(-4178.24, 1092.53, -380.12)

local function IsInUpperSky()
    local h = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    return h ~= nil and h.Position.Y >= SKY_HIGH_MIN_Y
end

-- Respaldo: si el portal falla, vuela directo a la zona alta
local function FlyDirectToUpperSky()
    SetStatus("Cielo: volando directo a la zona alta...")
    TPLog("SKY | respaldo: vuelo directo a Upper Skylands")
    pcall(function() TweenTo(CFrame.new(SKY_HIGH)) end)
    return IsInUpperSky()
end

-- ¿Estamos en la zona del cielo normal (donde estan las nubes)?
local function InSkyZone()
    local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not hrp then return false end
    local p = hrp.Position
    local flat = Vector3.new(p.X - SKY_LOW.X, 0, p.Z - SKY_LOW.Z).Magnitude
    return flat < 800 and math.abs(p.Y - SKY_LOW.Y) < 300
end

local GetMeleeStyle

local function GoUpperSkyInner()
    if IsInUpperSky() then
        TPLog("SKY | ya estabamos arriba en Upper Skylands")
        return true
    end
    -- Siempre volando, sin portal
    SetStatus("Subiendo a Upper Skylands volando...")
    local t0 = tick()
    while IsActive() and tick() - t0 < 60 do
        TPLog("SKY | subiendo con vuelo directo (sin portal)")
        if FlyDirectToUpperSky() then
            SetStatus("Ya subimos a Upper Skylands (vuelo directo)!")
            return true
        end
        task.wait(1)
    end
    return IsInUpperSky()
end

-- Mientras sube al cielo se ignora guardar/recoger frutas
local function GoUpperSky()
    local prevHold = getgenv().HoldFruitUntil
    getgenv().HoldFruitUntil = tick() + 600
    local ok, res = pcall(GoUpperSkyInner)
    getgenv().HoldFruitUntil = prevHold or 0
    return ok and res
end

local function WaitForZoneChange(checkFn, timeoutSec)
    local deadline = tick() + (timeoutSec or 3)
    while IsActive() and tick() < deadline do
        local h = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if h and checkFn(h.Position) then
            return true
        end
        task.wait(0.2)
    end
    return false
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
            SetStatus("Bajando recto de Upper Skylands...")
            SkyDescend()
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
            local entryPos = wantFishman and Vector3.new(4049.87, -4.15, -1818.27)
                                          or Vector3.new(61163.85, 11.68, 1819.78)
            local dest = wantFishman and Vector3.new(61163.85, 11.68, 1819.78)
                                      or Vector3.new(3864.69, 6.74, -1926.21)
            SetStatus(wantFishman and "Yendo al portal de agua (Fishman)..." or "Yendo al portal de salida (Fishman)...")
            if (hrp.Position - entryPos).Magnitude > 5 then
                TweenTo(CFrame.new(entryPos))
                task.wait(0.3)
            end
            SetStatus(wantFishman and "Entrando a Fishman Island..." or "Saliendo de Fishman Island...")
            for attempt = 1, 3 do
                -- meterse DENTRO del portal (cruzarlo), no quedarse cerca
                for _, off in ipairs({ Vector3.new(0, 0, 0), Vector3.new(4, 0, 0), Vector3.new(-4, 0, 0),
                                       Vector3.new(0, 0, 4), Vector3.new(0, 0, -4), Vector3.new(0, -3, 0), Vector3.new(0, 0, 0),
                                       -- un poco mas adentro, en la direccion en que se llega al portal
                                       wantFishman and Vector3.new(9, 0, 5) or Vector3.new(0, 0, 0),
                                       wantFishman and Vector3.new(17, 0, 10) or Vector3.new(0, 0, 0) }) do
                    local h = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                    if not h or (h.Position.X > 50000) == wantFishman then break end
                    TweenTo(CFrame.new(entryPos + off))
                    task.wait(0.3)
                end
                local nowHrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                if nowHrp and (nowHrp.Position.X > 50000) == wantFishman then break end
                local ok, res = pcall(function() return CommF_:InvokeServer("requestEntrance", dest) end)
                getgenv().LastPortal = tostring(ok) .. "/" .. tostring(res)
                TPLog("PORTAL Fishman intento " .. attempt .. " | " .. (wantFishman and "entrar" or "salir") .. " | ok=" .. tostring(ok) .. " res=" .. tostring(res) .. " | from=" .. V3(hrp.Position))
                local arrived = WaitForZoneChange(function(pos)
                    return (pos.X > 50000) == wantFishman
                end, 3)
                if arrived then break end
            end
        end
        -- Si el portal no funciono, NO volar directo: se reintenta en la siguiente vuelta
        local h = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if not h or (h.Position.X > 50000) ~= wantFishman then
            SetStatus("Esperando portal Fishman: " .. tostring(getgenv().LastPortal))
            task.wait(1)
            return
        end
    end
    -- Submerged Island: primero se entra con el NPC del submarino (remote), y SOLO cuando ya
    -- estamos adentro se va con el NPC de la mision (eso lo hace FarmCurrentQuest).
    if Third_Sea and SUBMERGED_MOBS[e.mon] then
        if hrp.Position.Y > -500 then
            StopTween()
            SetStatus("Submerged: yendo con el NPC del submarino...")
            local subSpot = Vector3.new(-16269.41, 23.98, 1371.66)
            -- Si el juego tiene cargado al NPC, ir hasta el
            pcall(function()
                for _, folder in ipairs({ Workspace:FindFirstChild("NPCs"), ReplicatedStorage:FindFirstChild("NPCs") }) do
                    if folder then
                        for _, n in ipairs(folder:GetChildren()) do
                            if string.find(string.lower(n.Name), "submarine", 1, true) then
                                local part = n:FindFirstChild("HumanoidRootPart") or n.PrimaryPart or n:FindFirstChildWhichIsA("BasePart")
                                if part and part.Position.Y > -500 then subSpot = part.Position end
                            end
                        end
                    end
                end
            end)
            for attempt = 1, 3 do
                if not IsActive() then return end
                hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                if not hrp then return end
                if hrp.Position.Y <= -500 then break end
                if (hrp.Position - subSpot).Magnitude > 15 then
                    TweenTo(CFrame.new(subSpot + Vector3.new(0, 3, 0)))
                    task.wait(0.5)
                end
                TPLog("PORTAL Submerged | intento " .. attempt .. " | remote TravelToSubmergedIsland | mob=" .. tostring(e.mon) .. " | from=" .. V3(hrp.Position))
                SetStatus("Submerged: viajando en submarino (intento " .. attempt .. "/3)...")
                pcall(function()
                    local net = ReplicatedStorage:WaitForChild("Modules"):WaitForChild("Net")
                    for _ = 1, 2 do
                        A2800.Invoke(net:WaitForChild("RF/SubmarineWorkerSpeak", 8), 8, "TravelToSubmergedIsland")
                    end
                end)
                if WaitForZoneChange(function(pos) return pos.Y <= -500 end, 12) then break end
            end
        end
    end
end

function CheckLevel()
    local Lv = LocalPlayer.Data.Level.Value
    local e
    if First_Sea then
        if Lv <= 9 then
            if tostring(LocalPlayer.Team) == "Marines" then
                local npc = Workspace:FindFirstChild("NPCs") and Workspace.NPCs:FindFirstChild("Marine Leader")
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
    -- 1) por nombre exacto en el mapa  2) lo que diga el juego (GuideModule)  3) coordenadas guardadas
    local cq = FindQuestNPCByName(e.quest, e.cq, UPPER_SKY_MOBS[e.mon] and SKY_HIGH_MIN_Y or nil)
            or GetQuestNPCCFrame(e.quest, e.cq) or e.cq
    -- Mob: en Sea 1 (rework) manda el spawn real; en el resto, el dato guardado y si falta, el spawn real
    local cm = e.cm
    if First_Sea or not cm then
        cm = FindMobCFrame(e.mon, cm) or cm
    end
    if SKY_FARM_SPOTS[e.mon] then cm = CFrame.new(SKY_FARM_SPOTS[e.mon]) end   -- lugar exacto de farmeo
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
    { name = "Black Leg",       sea = 1, npc = Vector3.new(-990.73, 26.03, 4025.69),
      npcs = { Vector3.new(-990.73, 26.03, 4025.69), Vector3.new(-1147.284, 4.752, 3816.326) },
      buy = { { "BuyBlackLeg" } }, beli = 150000 },
    { name = "Electro",         sea = 1, npc = Vector3.new(-4628.89, 12.13, -355.72),
      npcs = { Vector3.new(-4628.89, 12.13, -355.72), Vector3.new(-4842.112, 717.670, -2623.149) },
      buy = { { "BuyElectro" } }, beli = 500000 },
    { name = "Fishman Karate",  sea = 1, npc = Vector3.new(61715.23, 53.00, 871.93),
      npcs = { Vector3.new(61715.23, 53.00, 871.93), Vector3.new(61122.652, 18.497, 1568.351) },
      buy = { { "BuyFishmanKarate" } }, beli = 750000, fishman = true },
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
    { name = "Electric Claw",   sea = 3, npc = Vector3.new(-10371.47, 330.76, -10131.42), npcs = { Vector3.new(-10371.47, 330.76, -10131.42), Vector3.new(-10368.514, 331.788, -10134.120) }, buy = { { "BuyElectricClaw" } }, beli = 3000000, frags = 5000,
      pre = { { "Electro", 400 } } },
    { name = "Dragon Talon",    sea = 3, npc = Vector3.new(5661.90, 1210.88, 863.18), npcs = { Vector3.new(5661.90, 1210.88, 863.18), Vector3.new(-9515.372, 142.130, 5535.089) }, buy = { { "BuyDragonTalon" } },   beli = 3000000, frags = 5000,
      pre = { { "Dragon Claw", 400 } } },
    { name = "Godhuman",        sea = 3, npc = Vector3.new(-13774.09, 333.73, -9879.91), npcs = { Vector3.new(-13774.09, 333.73, -9879.91), Vector3.new(-12463.870, 374.910, -7523.770) }, buy = { { "BuyGodhuman" } },     beli = 5000000, frags = 5000,
      pre = { { "Superhuman", 400 }, { "Death Step", 400 }, { "Sharkman Karate", 400 }, { "Electric Claw", 400 }, { "Dragon Talon", 400 } } },
    { name = "Sanguine Art",    sea = 3, npc = Vector3.new(-16515.07, 22.81, -188.57), npcs = { Vector3.new(-16515.07, 22.81, -188.57), Vector3.new(-16548.800, 12.000, 412.300) }, buy = { { "BuySanguineArt" } },   beli = 5000000, frags = 5000,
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

local MELEE_MASTERY_FILE = A2800.Path("MeleeMastery_" .. string.gsub(LocalPlayer.Name, "[^%w_%-]", "_") .. ".txt")
A2800.Migrate(MELEE_MASTERY_FILE)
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
GetMeleeStyle = function()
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

    -- Cielo superior (Sea 1): bajar volando recto (portal con respaldo de vuelo recto)
    if First_Sea and hrp.Position.Y >= SKY_HIGH_MIN_Y then
        SetStatus("Bajando recto para comprar " .. m.name)
        SkyDescend()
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
    for _, spot in ipairs(m.npcs or { m.npc }) do
        TweenTo(CFrame.new(spot + Vector3.new(0, 3, 4)))
        for _ = 1, 4 do
            if FindNpcPart() then break end
            task.wait(0.5)
        end
        if FindNpcPart() then break end
    end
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


--====================================================================
-- ESENCIA DE FUEGO -> UZOTH (Sea 3)
-- Apenas haya "Fire Essence" (Tool o inventario), vuela con Uzoth y se la entrega.
--====================================================================
local function FindFireEssence(force)
    for _, c in ipairs({ LocalPlayer.Character, LocalPlayer.Backpack }) do
        if c then
            for _, t in ipairs(c:GetChildren()) do
                if t:IsA("Tool") and string.find(string.lower(t.Name), "fire essence", 1, true) then
                    return t
                end
            end
        end
    end
    -- Respaldo: inventario del juego (anti-spam: maximo 1 consulta cada 15 s, salvo force)
    if not force and tick() - (getgenv().EssInvT or 0) < 15 then return getgenv().EssInvVal end
    getgenv().EssInvT, getgenv().EssInvVal = tick(), false
    local ok, inv = pcall(function() return CommF_:InvokeServer("getInventory") end)
    if ok and type(inv) == "table" then
        for _, it in pairs(inv) do
            if type(it) == "table" and tostring(it.Name) == "Fire Essence" and (tonumber(it.Count) or 1) > 0 then
                getgenv().EssInvVal = true
                return true
            end
        end
    end
    return nil
end

local function FindUzoth()
    local myHrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    local best, bestD = nil, math.huge
    for _, folder in ipairs({ Workspace:FindFirstChild("NPCs"), ReplicatedStorage:FindFirstChild("NPCs") }) do
        if folder then
            for _, n in ipairs(folder:GetChildren()) do
                if n.Name == "Uzoth" then
                    local part = n:FindFirstChild("HumanoidRootPart") or n.PrimaryPart or n:FindFirstChildWhichIsA("BasePart")
                    if part then
                        local d = myHrp and (part.Position - myHrp.Position).Magnitude or 0
                        if d < bestD then best, bestD = part, d end
                    end
                end
            end
        end
    end
    return best
end

local function GiveFireEssence()
    if not Third_Sea then return false end
    if tick() < (getgenv().EssenceNext or 0) then return false end
    local item = FindFireEssence()
    if not item then return false end

    getgenv().EssenceNext = tick() + 20   -- reintento cada 20 s si no se acepta
    StopTween()
    SetStatus("Tengo Fire Essence: yendo con Uzoth...")
    TPLog("ESENCIA | Fire Essence detectada, yendo con Uzoth")

    -- Volar a las posiciones conocidas de Uzoth hasta que cargue el NPC
    local def = MeleeByName["Dragon Talon"]
    local part = FindUzoth()
    if not part then
        for _, spot in ipairs((def and def.npcs) or { Vector3.new(5661.90, 1210.88, 863.18) }) do
            TweenTo(CFrame.new(spot + Vector3.new(0, 3, 4)))
            for _ = 1, 6 do
                part = FindUzoth()
                if part then break end
                task.wait(0.5)
            end
            if part then break end
        end
    end
    if not part then
        TPLog("ESENCIA | no se encontro a Uzoth")
        SetStatus("No encuentro a Uzoth, reintento pronto")
        return true
    end

    local h = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if h and (h.Position - part.Position).Magnitude > 8 then
        TweenTo(part.CFrame * CFrame.new(0, 4, 4))
        h = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    end
    if not h or (h.Position - part.Position).Magnitude > 12 then return true end

    -- Equipar la esencia si es Tool (algunos NPC la piden en la mano)
    if typeof(item) == "Instance" then
        pcall(function()
            local hum = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
            if hum then hum:EquipTool(item) end
        end)
        task.wait(0.3)
    end

    SetStatus("Entregando Fire Essence a Uzoth...")
    for _, args in ipairs({ { "BuyDragonTalon", true }, { "BuyDragonTalon" } }) do
        local ok, res = pcall(function() return CommF_:InvokeServer(unpack(args)) end)
        TPLog("ESENCIA | " .. tostring(args[1]) .. " " .. tostring(args[2]) .. " ok=" .. tostring(ok) .. " res=" .. tostring(res))
        task.wait(0.5)
        if not FindFireEssence(true) then break end
    end

    if not FindFireEssence(true) then
        SetStatus("Fire Essence entregada a Uzoth")
        TPLog("ESENCIA | entregada")
        getgenv().EssenceNext = tick() + 5
    else
        SetStatus("Uzoth no la acepto (ver TPLog), reintento en 20 s")
    end
    return true
end

-- Siguiente estilo del Sea actual que ya se puede comprar (nil si no hay)
-- Regla: si tienes Combat, busca el primer estilo superior que puedas pagar;
-- si ya tienes un estilo superior, NO cambia hasta que llegue a MELEE_TARGET (450)
local function NextBuyCandidate()
    local sea = First_Sea and 1 or (Second_Sea and 2 or 3)
    local data = LocalPlayer:FindFirstChild("Data")
    local beliV = data and data:FindFirstChild("Beli")
    local fragV = data and data:FindFirstChild("Fragments")
    -- Si el dato todavia no cargo, usar 0 evita que el script intente "comprar"
    -- solo por tratar un valor desconocido como suficiente.
    local beli = beliV and tonumber(beliV.Value) or 0
    local frags = fragV and tonumber(fragV.Value) or 0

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
    if string.find(n, "Dealer") or string.find(n, "Tree") or string.find(n, "Spawner")
       or string.find(n, "Statue") or string.match(n, "^Fruit%d+$") then
        return false
    end
    if obj:IsA("Tool") then
        return obj.ToolTip == "Blox Fruit" or string.find(n, "Fruit", 1, true) ~= nil
    elseif obj:IsA("Model") then
        -- Frutas reales spawneadas ("Fruit " o "<Nombre> Fruit") tienen Handle/Fruit con TouchInterest; estatuas como Fruit1 no
        if n == "Fruit " or string.find(n, " Fruit", 1, true) then
            local part = obj:FindFirstChild("Handle") or obj:FindFirstChild("Fruit")
            if part and part:IsA("BasePart") and (part:FindFirstChild("TouchInterest") or part:FindFirstChildOfClass("TouchTransmitter")) then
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
                    local skipUpper = First_Sea and handle.Position.Y >= SKY_HIGH_MIN_Y and hrp.Position.Y < SKY_HIGH_MIN_Y
                    if not skipUpper then
                        local d = (handle.Position - hrp.Position).Magnitude
                        if d < bestDist and d <= MAX_FRUIT_DIST then
                            best, bestHandle, bestDist = child, handle, d
                        end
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

-- Raid en curso: temporizador visible o atributo IslandRaiding (como Banana / Quantum)
getgenv().RaidIgnore = getgenv().RaidIgnore or setmetatable({}, { __mode = "k" })
local function InRaidNow()
    local vis = false
    pcall(function() vis = LocalPlayer.PlayerGui.Main.TopHUDList.RaidTimer.Visible end)
    return (vis or LocalPlayer:GetAttribute("IslandRaiding")) and true or false
end

local OrbitAngle, OrbitLastT = 0, tick()
local STUCK_TIME = 8   -- segundos sin bajarle vida antes de cambiar de enemigo

local function KillTargetMob(mob, requireQuestMon, raidMode, zoneCheck)
    if not mob or not mob:FindFirstChild("Humanoid") or not mob:FindFirstChild("HumanoidRootPart") then return end
    OrbitLastT = tick()
    getgenv().GroundMode = false   -- hay mob: a volar de nuevo

    -- Posicion de farmeo: orbitando alrededor del mob (radio ORBIT_RADIUS_MIN..MAX) a la altura PosY (5-25).
    -- Con ORBIT_ENABLED = false vuelve a quedarse quieto encima (Quantum: +0.5 en Z).
    local function FarmCF(m)
        local r = m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart
        if not r then return nil end
        local h = math.clamp(PosY, 5, 25)
        if CFG.XENO_BRING then
            local base = (A2800.Origin and A2800.Origin(m)) or r.Position
            return CFrame.new(base + Vector3.new(0, h, 0.5))
        end
        if not ORBIT_ENABLED then
            return CFrame.new(r.Position + Vector3.new(0, h, 0.5))
        end
        local breathe = 0.5 + 0.5 * math.sin(tick() * 2 * math.pi / ORBIT_RADIUS_PERIOD)
        local rad = ORBIT_RADIUS_MIN + (ORBIT_RADIUS_MAX - ORBIT_RADIUS_MIN) * breathe
        local pos = r.Position + Vector3.new(math.cos(OrbitAngle) * rad, h, math.sin(OrbitAngle) * rad)
        -- mirando hacia el mob (solo en horizontal, el personaje no se inclina)
        return CFrame.lookAt(pos, Vector3.new(r.Position.X, pos.Y, r.Position.Z))
    end

    local goal = FarmCF(mob)
    if goal then TweenTo(goal) end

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

    local nextFruitCheck, nextEquip = 0, 0
    local lastHp, lastHpChange, nextRaidCheck = mob.Humanoid.Health, tick(), 0
    EquipWeapon(GetMeleeStyle())
    while IsActive() and mob.Parent and mob.Humanoid.Health > 0
          and (not requireQuestMon or HasQuestActive(requireQuestMon))
          and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid")
          and LocalPlayer.Character.Humanoid.Health > 0 do
        local dt = task.wait()
        -- Prioridad: fruta suelta o compra lista (solo si las habilidades base estan listas en Sea 1)
        if raidMode then
            -- En raid nada interrumpe: ni frutas ni compras. Se refresca el bloqueo en cada vuelta.
            getgenv().RaidBusyUntil = tick() + 15
            if tick() >= nextRaidCheck then
                nextRaidCheck = tick() + 1
                if not InRaidNow() then break end
            end
        end
        -- Si no le baja la vida (no se puede atacar), se deja un rato y se va por otro
        local hp = mob.Humanoid.Health
        if hp < lastHp then
            lastHp, lastHpChange = hp, tick()
        elseif tick() - lastHpChange > (raidMode and 6 or STUCK_TIME) then
            getgenv().RaidIgnore[mob] = tick() + 20
            TPLog("ATAQUE | sin dano, cambiando de objetivo: " .. tostring(mob.Name))
            break
        end
        if not raidMode and tick() >= nextFruitCheck then
            nextFruitCheck = tick() + 0.5
            local canBuy = (not First_Sea or CoreAbilitiesUnlocked()) and NextBuyCandidate() ~= nil
            if (FruitAvailable() or canBuy) and tick() >= (getgenv().RaidBusyUntil or 0) then break end
        end
        -- Correa de zona: si el mob se sale/cae fuera de la zona, se abandona (no se le sigue)
        if zoneCheck then
            local zr = mob:FindFirstChild("HumanoidRootPart")
            if not zr or not zoneCheck(zr.Position) then
                TPLog("ZONA | mob fuera de zona, se abandona: " .. tostring(mob.Name))
                break
            end
        end
        if tick() >= nextEquip then
            nextEquip = tick() + 0.5
            EquipWeapon(GetMeleeStyle())
        end
        -- Seguir al mob encima (suave, sin snaps)
        local curHrp = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if ORBIT_ENABLED then
            local nowO = tick()
            OrbitAngle = (OrbitAngle + ORBIT_SPEED * math.min(nowO - OrbitLastT, 0.2)) % (2 * math.pi)
            OrbitLastT = nowO
        end
        goal = FarmCF(mob)
        if curHrp and goal then
            if (curHrp.Position - goal.Position).Magnitude > 3 then
                local delta = goal.Position - curHrp.Position
                local step = math.min(delta.Magnitude * 0.35, 170 * math.min(dt, 0.1))   -- tope de 170 studs/s
                curHrp.CFrame = goal.Rotation + (curHrp.Position + delta.Unit * step)
            end
            curHrp.AssemblyLinearVelocity = Vector3.zero
        end
        if CFG.XENO_BRING and A2800.Bring then A2800.Bring(mob) else QuantumBringEnemies(mob) end
        AttackTarget, AttackTargetTick = mob, tick()
    end

    -- Seguir flotando al matar: sin el BodyClip el personaje se cae (noclip) hasta el siguiente mob
    if bv and bv.Parent then
        bv.Velocity = Vector3.zero
    end
end

-- Puzle Sea 1 -> Sea 2 (paso a paso):
--   Paso 1/4: Salir de Fishman / cielo si hace falta y hablar con Military Detective (Key)
--   Paso 2/4: Ir a Frozen Village (Ice Door) con la llave equipada y abrir la puerta
--   Paso 3/4: Derrotar al Ice Admiral
--   Paso 4/4: Viajar a Second Sea (TravelDressrosa)
local function HandleSea1ToSea2()
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    -- Asegurar que estamos en el mapa principal (no en Fishman ni Upper Skylands)
    if hrp.Position.X > 50000 then
        SetStatus("Sea 2 [0/4]: Saliendo de Fishman Island...")
        local exitEntry = Vector3.new(61163.85, 11.68, 1819.78)
        local exitDest  = Vector3.new(3864.69, 6.74, -1926.21)
        if (hrp.Position - exitEntry).Magnitude > 80 then
            TweenTo(CFrame.new(exitEntry + Vector3.new(0, 10, 0)))
        end
        pcall(function() CommF_:InvokeServer("requestEntrance", exitDest) end)
        task.wait(1)
        return
    elseif hrp.Position.Y >= SKY_HIGH_MIN_Y then
        SetStatus("Sea 2 [0/4]: Bajando de Upper Skylands...")
        SkyDescend()
        return
    end

    local okP, progress = pcall(function() return CommF_:InvokeServer("DressrosaQuestProgress") end)
    if not okP or type(progress) ~= "table" then
        SetStatus("Sea 2: esperando respuesta de DressrosaQuestProgress...")
        task.wait(0.5)
        return
    end

    -- Paso 4/4: Boss derrotado -> viajar a Sea 2
    if progress.KilledIceBoss then
        SetStatus("Sea 2 [4/4]: Viajando a Second Sea...")
        TPLog("SEA2 | Paso 4/4: invocando TravelDressrosa")
        pcall(function() CommF_:InvokeServer("TravelDressrosa") end)
        task.wait(3)
        return
    end

    local iceMap = Workspace:FindFirstChild("Map") and Workspace.Map:FindFirstChild("Ice")
    local door   = iceMap and iceMap:FindFirstChild("Door")
    local doorCF = (door and door.CFrame) or CFrame.new(1347.7, 37.4, -1325.1)
    local keyUsed = progress.UsedKey == true or (door ~= nil and not door.CanCollide)

    if not keyUsed then
        if not HasTool("Key") then
            -- Paso 1/4: Conseguir la llave con Military Detective (Prision)
            local detPos = Vector3.new(4875.63, 9.22, 715.18)
            local npc = (Workspace:FindFirstChild("NPCs") and Workspace.NPCs:FindFirstChild("Military Detective"))
                     or (ReplicatedStorage:FindFirstChild("NPCs") and ReplicatedStorage.NPCs:FindFirstChild("Military Detective"))
            local detCF = (npc and npc:FindFirstChild("HumanoidRootPart") and npc.HumanoidRootPart.CFrame) or CFrame.new(detPos)
            SetStatus("Sea 2 [1/4]: Yendo con Military Detective por la llave...")
            if (hrp.Position - detCF.Position).Magnitude > 15 then
                TweenTo(detCF * CFrame.new(0, 3, 4))
                task.wait(0.2)
            end
            SetStatus("Sea 2 [1/4]: Pidiendo llave al Detective...")
            local okD, resD = pcall(function() return CommF_:InvokeServer("DressrosaQuestProgress", "Detective") end)
            TPLog("SEA2 | Paso 1/4 Detective ok=" .. tostring(okD) .. " res=" .. tostring(resD) .. " hasKey=" .. tostring(HasTool("Key")))
            task.wait(0.5)
        else
            -- Paso 2/4: Ir a la puerta de hielo en Frozen Village y abrirla con la llave equipada
            SetStatus("Sea 2 [2/4]: Yendo a la puerta de hielo con la llave...")
            EquipWeapon("Key")
            TweenTo(doorCF * CFrame.new(0, 2, 0))
            task.wait(0.2)
            EquipWeapon("Key")
            local keyTool = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Key")
            if door and keyTool and firetouchinterest then
                pcall(function()
                    local h = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                    if h then
                        firetouchinterest(h, door, 0)
                        task.wait(0.1)
                        firetouchinterest(h, door, 1)
                    end
                    if keyTool:FindFirstChild("Handle") then
                        firetouchinterest(keyTool.Handle, door, 0)
                        task.wait(0.1)
                        firetouchinterest(keyTool.Handle, door, 1)
                    end
                end)
            end
            TPLog("SEA2 | Paso 2/4 abriendo puerta | UsedKey=" .. tostring(progress.UsedKey))
            task.wait(0.5)
        end
        return
    end

    -- Paso 3/4: Puerta abierta -> ir a Ice Island y derrotar al Ice Admiral
    local boss = nil
    for _, mob in ipairs(Workspace.Enemies:GetChildren()) do
        if string.find(mob.Name, "Ice Admiral", 1, true)
           and mob:FindFirstChild("Humanoid") and mob.Humanoid.Health > 0 then
            boss = mob
            break
        end
    end
    if boss then
        SetStatus("Sea 2 [3/4]: Derrotando a Ice Admiral...")
        KillTargetMob(boss)
    else
        SetStatus("Sea 2 [3/4]: Esperando a Ice Admiral en Frozen Village...")
        if (hrp.Position - doorCF.Position).Magnitude > 60 then
            TweenTo(doorCF * CFrame.new(0, 20, 0))
        end
        task.wait(0.5)
    end
end

-- AUTO RAID: dentro de la raid usa la logica de Quantum (ir entre islas y matar NPCs);
-- el chip y el boton siguen como estaban antes.

-- Quantum: GetRaidIslands -> la isla de MAYOR numero (5 -> 1) a menos de 3500 studs
local function GetRaidIslands()
    local origin = Workspace:FindFirstChild("_WorldOrigin")
    local locs = origin and origin:FindFirstChild("Locations")
    local char = LocalPlayer.Character
    local root = char and (char.PrimaryPart or char:FindFirstChild("HumanoidRootPart"))
    if not locs or not root then return nil end
    for i = 5, 1, -1 do
        local name = "Island " .. i
        for _, child in ipairs(locs:GetChildren()) do
            if child.Name == name and child:IsA("Part") and (root.Position - child.Position).Magnitude < 3500 then
                return child
            end
        end
    end
    return nil
end

-- Estilo del Dragon: el juego lo puede llamar "Dragon Breath" o "Dragon Claw"
local function HasDragonStyle()
    if HasTool("Dragon Breath") or HasTool("Dragon Claw") then return true end
    local def = MeleeByName["Dragon Claw"]
    return def ~= nil and FindMeleeTool(def) ~= nil
end

local function NearestRaidMob(maxDist)
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return nil end
    local best, bestD = nil, math.huge
    for _, m in ipairs(Workspace.Enemies:GetChildren()) do
        local h = m:FindFirstChild("Humanoid")
        local r = m:FindFirstChild("HumanoidRootPart")
        local ign = getgenv().RaidIgnore[m]
        if h and r and h.Health > 0 and not (ign and ign > tick()) then
            local d = (r.Position - hrp.Position).Magnitude
            if d <= maxDist and d < bestD then best, bestD = m, d end
        end
    end
    return best
end

-- Flotar quieto (sin esto el personaje atraviesa la isla por el noclip)
local function RaidHover()
    local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if hrp and not hrp:FindFirstChild("BodyClip") then
        local bv = Instance.new("BodyVelocity")
        bv.Name = "BodyClip"
        bv.MaxForce = Vector3.new(1e9, 1e9, 1e9)
        bv.Velocity = Vector3.zero
        bv.Parent = hrp
    end
end

-- Pelea completa de la raid (logica de Banana: mob mas cercano <500; si no hay, ir a la ultima isla +60)
-- Es un bucle bloqueante: mientras dure la raid NO entra nada mas (ni frutas ni compras de estilos).
local function RunRaid()
    local started, idleSince = tick(), nil
    while IsActive() and InRaidNow() and tick() - started < 900 do
        getgenv().RaidBusyUntil = tick() + 15
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not hum or hum.Health <= 0 then break end
        SetStatus(string.format("Flame Raid en curso (Frags: %s)", tostring(LocalPlayer.Data.Fragments.Value)))
        local mob = NearestRaidMob(500)
        if mob then
            idleSince = nil
            KillTargetMob(mob, nil, true)
        else
            local island = GetRaidIslands()
            if island then
                local hrp = char:FindFirstChild("HumanoidRootPart")
                local goal = island.Position + Vector3.new(0, 60, 0)
                if hrp and (hrp.Position - goal).Magnitude > 15 then
                    TweenTo(CFrame.new(goal))
                end
                RaidHover()
            end
            idleSince = idleSince or tick()
            if tick() - idleSince > 40 then
                TPLog("RAID | 40 s sin mobs ni isla: salgo del bucle de raid")
                break
            end
            task.wait(0.2)
        end
    end
    getgenv().RaidBusyUntil = tick() + 3
end

local function RaidButtonPart()
    local ok, btn = pcall(function() return Workspace.Map.CircleIsland.RaidSummon2.Button.Main end)
    if ok and btn and btn:FindFirstChild("ClickDetector") then return btn end
    return nil
end

local function BuyRaidChip(goToScientist)
    if goToScientist then
        local scientist = Vector3.new(-6561.38, 309.29, -4749.14)
        pcall(function()
            for _, folder in ipairs({ Workspace:FindFirstChild("NPCs"), ReplicatedStorage:FindFirstChild("NPCs") }) do
                local n = folder and folder:FindFirstChild("Mysterious Scientist")
                local part = n and (n:FindFirstChild("HumanoidRootPart") or n.PrimaryPart or n:FindFirstChildWhichIsA("BasePart"))
                if part then scientist = part.Position break end
            end
        end)
        local h = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if h and (h.Position - scientist).Magnitude > 20 then
            SetStatus("Flame Raid: yendo con Mysterious Scientist...")
            TweenTo(CFrame.new(scientist + Vector3.new(0, 3, 4)))
        end
    end
    local okC, resC = A2800.Invoke(CommF_, 8, "RaidsNpc", "Check")
    local okS, resS = A2800.Invoke(CommF_, 8, "RaidsNpc", "Select", CFG.RAID_NAME)
    TPLog("RAID | compra chip " .. (goToScientist and "(cerca del NPC)" or "(desde lejos)")
        .. " | check=" .. tostring(resC) .. " select=" .. tostring(resS))
    task.wait(1)
    return HasTool("Special Microchip") and true or false
end

-- Devuelve true si "se hizo algo de raid" este ciclo (el bucle principal no hace nada mas)
local function DoRaidStep()
    if InRaidNow() then
        RunRaid()
        return true
    end

    -- Boton recien presionado: dar unos segundos a que arranque
    if tick() < (getgenv().RaidStartWaitUntil or 0) then
        getgenv().RaidBusyUntil = tick() + 3
        SetStatus("Flame Raid: esperando que arranque...")
        task.wait(0.5)
        return true
    end

    -- Con chip: activar la raid (desde cualquier lugar; si no arranca, ir al boton)
    if HasTool("Special Microchip") then
        getgenv().RaidBusyUntil = tick() + 12
        local btn = RaidButtonPart()
        if btn then
            if (getgenv().RaidFarPress or 0) < 2 then
                SetStatus("Flame Raid: activando la raid desde aqui...")
                pcall(fireclickdetector, btn.ClickDetector)
                local t0 = tick()
                repeat task.wait(0.25) until InRaidNow() or tick() - t0 > 4
                if InRaidNow() then
                    TPLog("RAID | iniciada desde lejos")
                    StopTween()
                    getgenv().RaidFarPress = 0
                    return true
                end
                getgenv().RaidFarPress = (getgenv().RaidFarPress or 0) + 1
                TPLog("RAID | el boton no arranco desde lejos (fallo " .. getgenv().RaidFarPress .. ")")
            end
            SetStatus("Flame Raid: yendo al boton...")
            TweenTo(btn.CFrame * CFrame.new(0, 4, 8))
            pcall(fireclickdetector, btn.ClickDetector)
            getgenv().RaidStartWaitUntil = tick() + 10
            TPLog("RAID | boton presionado de cerca")
        else
            -- El boton no esta cargado (streaming): acercarse a la zona
            SetStatus("Flame Raid: yendo a la zona del boton...")
            TweenTo(CFrame.new(-6438, 250, -4501))
        end
        return true
    end

    -- Sin chip: comprarlo desde cualquier lugar; si falla 2 veces, ir con el NPC
    if LocalPlayer.Data.Beli.Value >= 100000 and tick() >= (getgenv().RaidChipTry or 0) then
        getgenv().RaidChipTry = tick() + 4
        SetStatus("Comprando chip de Flame Raid...")
        if BuyRaidChip(false) then
            getgenv().RaidChipFails = 0
            return true
        end
        getgenv().RaidChipFails = (getgenv().RaidChipFails or 0) + 1
        if getgenv().RaidChipFails >= 2 then
            if BuyRaidChip(true) then
                getgenv().RaidChipFails = 0
                return true
            end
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
            TweenTo(CFrame.new(-461.53, 72.35, 300.31))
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
            -- si tras la combinacion sigue en el mismo paso, cuenta como fallo; a los 3, reset
            task.wait(2)
            if CommF_:InvokeServer("BartiloQuestProgress", "Bartilo") == 2 then
                getgenv().PlateFails = (getgenv().PlateFails or 0) + 1
                SetStatus("Placas: fallo " .. getgenv().PlateFails .. "/3")
                if getgenv().PlateFails >= 3 then
                    getgenv().PlateFails = 0
                    local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
                    if hum then hum.Health = 0 end
                    task.wait(8)
                end
            else
                getgenv().PlateFails = 0
            end
        end
        return
    end

    -- Bartilo == 3 -> Trevor + Don Swan + rip_indra
    if CommF_:InvokeServer("TalkTrevor", "1") ~= 0 then
        if tick() < (getgenv().TrevorNext or 0) then return false end   -- seguir farmeando
        getgenv().HoldFruitUntil = tick() + 40
        local fruitForTrevor = nil

        -- Solo frutas $1M+ de esta lista (Quake primero)
        local millionFruits = {
            "Quake-Quake", "Spider-Spider", "Love-Love", "Sound-Sound",
            "Phoenix-Phoenix", "Pain-Pain", "Gravity-Gravity", "Creation-Creation",
            "Blizzard-Blizzard", "Shadow-Shadow"
        }
        local function FindInBackpack(fName)
            local short = string.match(fName, "^[^%-]+")
            for _, v in ipairs(LocalPlayer.Backpack:GetChildren()) do
                if v:GetAttribute("OriginalName") == fName or v.Name == short .. " Fruit" or v.Name == fName then
                    return v
                end
            end
            return nil
        end
        for _, fName in ipairs(millionFruits) do
            fruitForTrevor = FindInBackpack(fName)
            if fruitForTrevor then break end
        end
        if not fruitForTrevor then
            for _, fName in ipairs(millionFruits) do
                pcall(function() CommF_:InvokeServer("LoadFruit", fName) end)
                task.wait(0.5)
                fruitForTrevor = FindInBackpack(fName)
                if fruitForTrevor then break end
            end
        end
        if not fruitForTrevor then
            getgenv().HoldFruitUntil = 0
            getgenv().TrevorNext = tick() + 120
            SetStatus("Esperando fruta $1M+ para Trevor (farmeando)...")
            return false
        end
        TweenTo(CFrame.new(-337.48, 331.13, 643.45))
        LocalPlayer.Character.Humanoid:EquipTool(fruitForTrevor)
        task.wait(0.2)
        CommF_:InvokeServer("TalkTrevor", "1")
        CommF_:InvokeServer("TalkTrevor", "2")
        CommF_:InvokeServer("TalkTrevor", "3")
        getgenv().HoldFruitUntil = 0
        getgenv().TrevorNext = tick() + 60   -- si no la acepto, no entrar en bucle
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
            -- reset del personaje cuando rip_indra muera
            local h = indra:FindFirstChildOfClass("Humanoid")
            if h and getgenv().IndraHum ~= h then
                getgenv().IndraHum = h
                h.Died:Connect(function()
                    task.wait(3)
                    local me = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
                    if me and IsActive() then me.Health = 0 end
                end)
            end
            KillTargetMob(indra)
        else
            TweenTo(CFrame.new(-1928.50, 12.17, 1738.34))
            CommF_:InvokeServer("ZQuestProgress", "Begin")
        end
        return
    end
end

-- InvokeServer con limite de tiempo: si el servidor no contesta, el script ya no se queda congelado
local function InvokeT(timeout, ...)
    local args = table.pack(...)
    local done, ok, res = false, false, nil
    task.spawn(function()
        ok, res = pcall(function() return CommF_:InvokeServer(table.unpack(args, 1, args.n)) end)
        done = true
    end)
    local t0 = tick()
    while not done and tick() - t0 < timeout do task.wait(0.05) end
    if not done then
        TPLog("TIMEOUT | el servidor no contesto a " .. tostring(args[1]) .. " en " .. timeout .. " s | estado=" .. tostring(CurrentStatusText))
        return false, "timeout"
    end
    return ok, res
end

local function FarmCurrentQuest()
    CheckLevel()
    if not NameQuest or not CFrameQ or not CFrameMon or not NameMon then return end

    -- Submerged: si aun no entramos (submarino fallo), no volar 12k studs hacia abajo; se reintenta en el siguiente ciclo
    if Third_Sea and SUBMERGED_MOBS[Ms] then
        local h = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if h and h.Position.Y > -500 then
            SetStatus("Submerged: aun no entro, reintentando submarino...")
            return
        end
    end

    -- Estipular mision PRIMERO: no hacer nada hasta tener la mision activa
    local justTookQuest = false
    if not HasQuestActive(NameMon) then
        justTookQuest = true
        if QuestWindowTitle() then
            InvokeT(5, "AbandonQuest")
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
        local npcPos = CFrameQ.Position + Vector3.new(0, 3, 0)
        for _ = 1, 3 do
            TweenTo(CFrame.new(npcPos))
            local h = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            if h and (h.Position - CFrameQ.Position).Magnitude <= 15 then break end
            task.wait(0.2)
        end
        LandOnGround(40)   -- pisar el suelo junto al NPC antes de pedir la mision
        task.wait(0.3)
        InvokeT(5, "SetSpawnPoint")
        local okQ, resQ = InvokeT(8, "StartQuest", NameQuest, QuestLv)
        TPLog("STARTQUEST " .. tostring(NameQuest) .. ":" .. tostring(QuestLv) .. " ok=" .. tostring(okQ) .. " res=" .. tostring(resQ))
        getgenv().TakenQuestKey = tostring(NameQuest) .. ":" .. tostring(QuestLv)
        getgenv().QuestCacheT = 0
        task.wait(0.3)

        -- Verificar que la mision aparezca de verdad (hasta 3 s)
        for _ = 1, 30 do
            getgenv().QuestCacheT = 0
            if HasQuestActive(NameMon) then break end
            task.wait(0.1)
        end
        if not HasQuestActive(NameMon) then
            InvokeT(8, "StartQuest", NameQuest, QuestLv)
            getgenv().TakenQuestKey = tostring(NameQuest) .. ":" .. tostring(QuestLv)
            getgenv().QuestCacheT = 0
            task.wait(1)
            getgenv().QuestCacheT = 0
            if not HasQuestActive(NameMon) then
                SetStatus("No detecto la mision: " .. tostring(NameQuest) .. " | titulo: " .. tostring(getgenv().LastQuestTitle))
                return
            end
        end
    end

    SetStatus("Farmeando " .. tostring(Ms) .. " (" .. tostring(NameQuest) .. ")")
    if justTookQuest then
        -- Mision recien tomada en el suelo: soltar el modo suelo y ir directo a los mobs (como antes)
        getgenv().GroundMode = false
        getgenv().MobAnchor, getgenv().SearchState = nil, nil   -- mision nueva: buscar los mobs de nuevo
        TPLog("MISION | tomada, buscando los mobs de " .. tostring(Ms))
    end

    -- Zona de farmeo (solo mobs del cielo alto): centro de los spawns del mob (o su posicion base)
    local zoneLimited = UPPER_SKY_MOBS[Ms] == true
    local spawnCenter = CFrameMon.Position
    do
        local center, n = Vector3.zero, 0
        local sf = Workspace:FindFirstChild("_WorldOrigin") and Workspace._WorldOrigin:FindFirstChild("EnemySpawns")
        if sf then
            for _, sp in ipairs(sf:GetChildren()) do
                if sp:IsA("BasePart") and IsTargetMobName(sp.Name, Ms)
                   and (sp.Position - CFrameMon.Position).Magnitude <= 600 then
                    center += sp.Position
                    n += 1
                end
            end
        end
        if n > 0 then spawnCenter = center / n end
        if SKY_FARM_SPOTS[Ms] then spawnCenter = SKY_FARM_SPOTS[Ms] end   -- lugar exacto de farmeo
    end
    local function InZone(pos)
        local dx, dz = pos.X - spawnCenter.X, pos.Z - spawnCenter.Z
        return math.sqrt(dx * dx + dz * dz) <= SKY_ZONE_RADIUS and math.abs(pos.Y - spawnCenter.Y) <= SKY_ZONE_DY
    end
    local zoneCheck = zoneLimited and InZone or nil

    local function PickQuestMob()
        local best, bestScore = nil, math.huge
        local myHrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        for _, mob in ipairs(Workspace.Enemies:GetChildren()) do
            local h = mob:FindFirstChild("Humanoid")
            local r = mob:FindFirstChild("HumanoidRootPart")
            if h and r and h.Health > 0 and IsTargetMobName(mob.Name, Ms)
               and (not zoneCheck or zoneCheck(r.Position)) then
                local d = myHrp and (r.Position - myHrp.Position).Magnitude or 0
                -- Priorizar el mas cercano; a distancia similar, rematar al que tenga menos vida
                local score = d + (h.Health / math.max(h.MaxHealth, 1)) * 20
                -- Los marcados como "sin dano" solo se eligen si no queda otro
                if (getgenv().RaidIgnore[mob] or 0) > tick() then score += 1e9 end
                if score < bestScore then
                    bestScore, best = score, mob
                end
            end
        end
        return best
    end

    local found = PickQuestMob()
    if found then
        SetStatus("Atacando " .. tostring(found.Name))
        KillTargetMob(found, NameMon, nil, zoneCheck)
        local k = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if k then
            getgenv().LastKill = { mob = Ms, pos = k.Position }
            getgenv().MobAnchor = { key = tostring(NameQuest) .. ":" .. tostring(QuestLv) .. ":" .. tostring(Ms), pos = k.Position }
        end
        return
    end

    -- Sin mobs vivos: esperar el respawn en el CENTRO de sus spawns, a la altura de farmeo (PosY),
    -- asi el primero que aparece ya queda a rango de golpe y no hay que bajar a atacarlo.
    local spawnPos = spawnCenter
    do
        -- Estado informativo: cuantos mobs vivos hay en total / dentro de la zona y a que distancia del centro estas
        local alive, inZ = 0, 0
        for _, mob in ipairs(Workspace.Enemies:GetChildren()) do
            local h, r = mob:FindFirstChild("Humanoid"), mob:FindFirstChild("HumanoidRootPart")
            if h and r and h.Health > 0 and IsTargetMobName(mob.Name, Ms) then
                alive += 1
                if InZone(r.Position) then inZ += 1 end
            end
        end
        local me = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        local ref = spawnCenter
        local dC = me and math.floor((Vector3.new(me.Position.X, 0, me.Position.Z) - Vector3.new(ref.X, 0, ref.Z)).Magnitude) or -1
        SetStatus(string.format("Esperando spawn de %s... (vivos: %d, en zona: %d, a %d studs del punto de espera)", tostring(Ms), alive, inZ, dC))
    end
    local waitCF = CFrame.new(spawnPos + Vector3.new(0, math.clamp(PosY, 5, 25), 0))
    -- Royal Soldier (cielo): espera junto al NPC que da la mision y se queda quieto ahi
    local holdStill = (Ms == "Royal Soldier")
    if holdStill then
        -- Espera en el lugar exacto de farmeo (si hay); si no, junto al NPC de la mision
        if SKY_FARM_SPOTS[Ms] then
            waitCF = CFrame.new(SKY_FARM_SPOTS[Ms])
        elseif CFrameQ then
            waitCF = CFrame.new(CFrameQ.Position + Vector3.new(0, 3, 0))
        end
    end
    local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    -- BUSQUEDA: sin mobs detectados todavia en esta mision se recorren los puntos de spawn conocidos
    -- hasta ver uno. Al detectarlo y matarlo se guarda ese lugar (MobAnchor) y ya no se mueve de ahi
    -- hasta la siguiente mision. (Royal Soldier espera junto al NPC, como antes.)
    local questKey = tostring(NameQuest) .. ":" .. tostring(QuestLv) .. ":" .. tostring(Ms)
    local anchor = nil
    if not holdStill and getgenv().MobAnchor and getgenv().MobAnchor.key == questKey then
        anchor = getgenv().MobAnchor.pos
        waitCF = CFrame.new(anchor)
    end
    local searching = (not holdStill) and anchor == nil
    if searching then
        local pts = { spawnCenter }
        local sf2 = Workspace:FindFirstChild("_WorldOrigin") and Workspace._WorldOrigin:FindFirstChild("EnemySpawns")
        if sf2 then
            for _, sp in ipairs(sf2:GetChildren()) do
                if sp:IsA("BasePart") and IsTargetMobName(sp.Name, Ms)
                   and (sp.Position - CFrameMon.Position).Magnitude <= 600 then
                    local dup = false
                    for _, q in ipairs(pts) do
                        if (Vector3.new(q.X, 0, q.Z) - Vector3.new(sp.Position.X, 0, sp.Position.Z)).Magnitude < 40 then dup = true break end
                    end
                    if not dup then pts[#pts + 1] = sp.Position end
                end
            end
        end
        local st = getgenv().SearchState
        if not st or st.key ~= questKey then
            st = { key = questKey, idx = 1 }
            getgenv().SearchState = st
        end
        if st.idx > #pts then st.idx = 1 end
        local tgt = pts[st.idx]
        local dxs, dzs = hrp.Position.X - tgt.X, hrp.Position.Z - tgt.Z
        if math.sqrt(dxs * dxs + dzs * dzs) < 30 then
            if st.arrived == st.idx then
                -- ya se escaneo este punto sin ver mobs: siguiente
                st.idx = st.idx % #pts + 1
                st.arrived = nil
                tgt = pts[st.idx]
            else
                st.arrived = st.idx
            end
        end
        waitCF = CFrame.new(tgt + Vector3.new(0, math.clamp(PosY, 5, 25), 0))
        SetStatus(string.format("Buscando %s (punto %d/%d)...", tostring(Ms), st.idx, #pts))
    end

    -- ¿Quedan mobs vivos a la vista? Entonces NO se baja: sigue volando hasta que no quede ninguno
    local mobsNear = false
    do
        local me0 = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        for _, mob in ipairs(Workspace.Enemies:GetChildren()) do
            local h, r = mob:FindFirstChild("Humanoid"), mob:FindFirstChild("HumanoidRootPart")
            if me0 and h and r and h.Health > 0 and IsTargetMobName(mob.Name, Ms)
               and (r.Position - me0.Position).Magnitude < 250 then
                mobsNear = true
                break
            end
        end
    end
    local needMove
    if IsGrounded() and not mobsNear then
        -- Ya esta en el suelo esperando: solo se mueve si esta lejos del punto de espera (en horizontal)
        local dx, dz = hrp.Position.X - waitCF.Position.X, hrp.Position.Z - waitCF.Position.Z
        needMove = math.sqrt(dx * dx + dz * dz) > (holdStill and SKY_NPC_HOLD_RADIUS or 15)
    elseif holdStill then
        -- Solo se queda quieto si YA esta cerca del NPC de la mision; si no, va una vez hasta el
        local dx, dz = hrp.Position.X - waitCF.Position.X, hrp.Position.Z - waitCF.Position.Z
        local near = math.sqrt(dx * dx + dz * dz) <= SKY_NPC_HOLD_RADIUS
                     and math.abs(hrp.Position.Y - waitCF.Position.Y) <= 30
        needMove = not near
        if needMove then TPLog("ESPERA | Royal Soldier: yendo al NPC de la mision a esperar") end
    else
        needMove = (hrp.Position - waitCF.Position).Magnitude > 10
    end
    if needMove then
        TweenTo(waitCF)
    end
    hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    -- Sin mobs a la vista: bajar y esperar en el suelo. Con mobs: seguir flotando.
    local landed = (not mobsNear) and anchor ~= nil and LandOnGround(60)
    hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    local holdCF = hrp.CFrame
    if not landed then
        local bv = hrp:FindFirstChild("BodyClip")
        if not bv then
            bv = Instance.new("BodyVelocity")
            bv.Name = "BodyClip"
            bv.MaxForce = Vector3.new(1e9, 1e9, 1e9)
            bv.Parent = hrp
        end
        bv.Velocity = Vector3.zero
        hrp.AssemblyLinearVelocity = Vector3.zero
    end

    -- Espera activa (cada frame, sin pasar por el bucle principal). Cada 2 s se devuelve el control
    -- para que frutas, compras y cambios de nivel/mision se atiendan igual que antes.
    local untilT, nextCheck = tick() + 2, 0
    while IsActive() and tick() < untilT do
        task.wait()
        if holdStill then
            -- Clavado en su sitio mientras no haya mobs
            local hh = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            -- Solo corrige si se desplazo de verdad (evita escribir el CFrame en cada frame)
            if hh then
                if (hh.Position - holdCF.Position).Magnitude > 3 then
                    hh.CFrame = holdCF
                end
                hh.AssemblyLinearVelocity = Vector3.zero
            end
        end
        local m = PickQuestMob()
        if m then
            SetStatus("Atacando " .. tostring(m.Name))
            KillTargetMob(m, NameMon, nil, zoneCheck)
            local k = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            if k then
            getgenv().LastKill = { mob = Ms, pos = k.Position }
            getgenv().MobAnchor = { key = tostring(NameQuest) .. ":" .. tostring(QuestLv) .. ":" .. tostring(Ms), pos = k.Position }
        end
            return
        end
        if tick() >= nextCheck then
            nextCheck = tick() + 0.5
            local canBuy = (not First_Sea or CoreAbilitiesUnlocked()) and NextBuyCandidate() ~= nil
            if (FruitAvailable() or canBuy) and tick() >= (getgenv().RaidBusyUntil or 0) then return end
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
    -- Fishman Island (Sea 1): siempre usar el portal de agua para cruzar entre mainland y Fishman
    if First_Sea then
        local inFishman      = hrp.Position.X > 50000
        local fruitInFishman = handle.Position.X > 50000
        if inFishman ~= fruitInFishman then
            StopTween()
            local entryPos = fruitInFishman and Vector3.new(3864.69, 6.74, -1926.21)
                                            or Vector3.new(61163.85, 11.68, 1819.78)
            local dest     = fruitInFishman and Vector3.new(61163.85, 11.68, 1819.78)
                                            or Vector3.new(3864.69, 6.74, -1926.21)
            SetStatus(fruitInFishman and "Yendo al portal de agua (fruta en Fishman)..." or "Yendo al portal de salida (fruta afuera)...")
            if (hrp.Position - entryPos).Magnitude > 80 then
                TweenTo(CFrame.new(entryPos + Vector3.new(0, 10, 0)))
                task.wait(0.3)
            end
            for _ = 1, 3 do
                pcall(function() CommF_:InvokeServer("requestEntrance", dest) end)
                task.wait(1)
                hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                if hrp and (hrp.Position.X > 50000) == fruitInFishman then break end
            end
            if not hrp or (hrp.Position.X > 50000) ~= fruitInFishman then
                TPLog("FRUTA | no se pudo cruzar el portal de Fishman; no vuelo manualmente")
                return false
            end
        end
    end

    -- Cielo (Sea 1): no subir a Upper Skylands por frutas si no estamos ya arriba
    if First_Sea then
        local fruitUp = handle.Position.Y >= SKY_HIGH_MIN_Y
        local playerUp = hrp.Position.Y >= SKY_HIGH_MIN_Y
        if fruitUp ~= playerUp then return false end   -- no cruzar el cielo por una fruta
        if playerUp ~= fruitUp then
            if fruitUp then
                -- Ignorar frutas de Upper Skylands mientras no tengamos mision arriba
                FruitTries[fruit] = 4
                TPLog("FRUTA | ignorada en Upper Skylands (sin mision arriba): " .. tostring(fruit.Name))
                return false
            else
                StopTween()
                SetStatus("Bajando recto (fruta abajo)...")
                SkyDescend()
                hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                if not hrp or hrp.Position.Y >= SKY_HIGH_MIN_Y then
                    TPLog("FRUTA | no se pudo bajar de Upper Skylands")
                    return false
                end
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

-- BUCLE PRINCIPAL SIN BOTONES
-- Prioridad: 1. Fruta spawneada (siempre) -> 2. Haki -> 3. Estilos de pelea (Combat no requiere 450) -> 4. Nivel / Sea
task.spawn(function()
    while IsActive() and task.wait(0.1) do
        local ok, err = pcall(function()
            DetectSea()
            local ch = LocalPlayer.Character
            local hm = ch and ch:FindFirstChildOfClass("Humanoid")
            if not hm or not ch:FindFirstChild("HumanoidRootPart") or hm.Health <= 0 then
                SetStatus("Reapareciendo...")
                return
            end
            -- 1. Recolectar frutas spawneadas o tiradas SIEMPRE activo
            if tick() >= (getgenv().RaidBusyUntil or 0) and CollectSpawnedFruit() then return end

            local lv    = LocalPlayer.Data.Level.Value
            local frags = LocalPlayer.Data.Fragments.Value

            -- Hitos de tiempo (TiempoSeas_<cuenta>.txt)
            Milestone(First_Sea and "Sea 1 (en curso)" or (Second_Sea and "Llego a Sea 2" or "Llego a Sea 3"))
            for _, mark in ipairs({ 700, 1200, 1500, 2000, 2500, MAX_LEVEL }) do
                if lv >= mark then Milestone("Lv " .. mark) end
            end

            if First_Sea then
                -- 2. Estilos de pelea apenas tengas dinero (si es Combat inicial) o maestria >= 450
                if CoreAbilitiesUnlocked() and MaybeBuyMelees() then return end

                -- 3. Progresion de Sea 1 -> Sea 2 / Farm de nivel
                if lv >= 700 then
                    HandleSea1ToSea2()
                else
                    FarmCurrentQuest()
                end
            elseif Second_Sea then
                -- SKIP_FRAGMENTS: sin raid ni Dragon; se farmea directo hasta Lv 1500 y a Sea 3
                local wantRaid = (not CFG.SKIP_FRAGMENTS) and not HasDragonStyle()

                -- Raid en curso: prioridad absoluta (no se interrumpe por frutas ni compras de estilos)
                if wantRaid and (InRaidNow() or (frags < 1500 and tick() < (getgenv().RaidBusyUntil or 0))) then
                    if DoRaidStep() then return end
                end

                -- Estilos de pelea apenas tengas dinero/frags y maestria lista
                if MaybeBuyMelees() then return end

                if lv >= 1200 and wantRaid then
                    if frags >= 1500 then
                        -- El Dragon se compra yendo con Sabi (GoBuyMelee vuela al NPC antes de comprar)
                        if tick() >= (getgenv().DragonBuyNext or 0) then
                            getgenv().DragonBuyNext = tick() + 30
                            SetStatus("Yendo con Sabi para comprar el Dragon...")
                            GoBuyMelee(MeleeByName["Dragon Claw"])
                            return
                        end
                    else
                        if DoRaidStep() then
                            return
                        end
                    end
                end

                if lv >= 1500 and (CFG.SKIP_FRAGMENTS or HasDragonStyle()) then
                    if HandleSea2ToSea3() == false then
                        FarmCurrentQuest()
                    end
                else
                    FarmCurrentQuest()
                end
            elseif Third_Sea then
                if GiveFireEssence() then return end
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

-- AUTO HOP: si dos cuentas tuyas caen en el mismo server, una se cambia
task.spawn(function()
    -- Cuentas que estan corriendo AHORITA en este aparato: cada cuenta escribe su propio archivo
    -- (CuentaActiva_<nombre>.txt) con la hora cada 10 s; solo cuentan los que se actualizaron hace < 40 s.
    -- Asi no se acumulan cuentas viejas y no hay choques al escribir (cada cuenta, su archivo).
    local PREFIX, FRESH = "CuentaActiva_", 40
    local FILE = A2800.Path("MisCuentas.txt")   -- respaldo si el ejecutor no tiene listfiles
    local EXTRA = {}  -- opcional: nombres fijos extra, ej. { "Usuario1" }
    local Players = game:GetService("Players")
    local me = Players.LocalPlayer

    local function Register()
        pcall(function() writefile(A2800.Path(PREFIX .. me.Name .. ".txt"), tostring(os.time())) end)
        if not listfiles then
            pcall(function()
                local old = isfile(FILE) and readfile(FILE) or ""
                if not string.find(old, me.Name, 1, true) then writefile(FILE, old .. me.Name .. "\n") end
            end)
        end
    end

    local function Mine()
        local set = { [string.lower(me.Name)] = true }
        for _, n in ipairs(EXTRA) do set[string.lower(n)] = true end
        local listed = false
        if listfiles then
            for _, dir in ipairs({ A2800.Dir or "", "." }) do
                local ok, files = pcall(listfiles, dir)
                if ok and type(files) == "table" then
                    listed = true
                    for _, path in ipairs(files) do
                        local name = string.match(path, PREFIX .. "([%w_]+)%.txt$")
                        if name then
                            pcall(function()
                                local t = tonumber(readfile(path))
                                if t and math.abs(os.time() - t) <= FRESH then set[string.lower(name)] = true end
                            end)
                        end
                    end
                    break
                end
            end
        end
        if not listed then
            pcall(function()
                if isfile(FILE) then
                    for n in string.gmatch(readfile(FILE), "[%w_]+") do set[string.lower(n)] = true end
                end
            end)
        end
        return set
    end

    -- solo se va la cuenta que va despues en orden alfabetico; la otra se queda
    local function MustLeave()
        local set, myName = Mine(), string.lower(me.Name)
        for _, p in ipairs(Players:GetPlayers()) do
            local n = string.lower(p.Name)
            if p ~= me and set[n] and n < myName then return true end
        end
        return false
    end

    -- Id de servidor de una entrada del navegador de servidores (la clave o info.JobId)
    local function EntryId(k, info)
        if type(k) == "string" and #k > 8 then return k end
        if type(info) == "table" then return info.JobId or info.jobId or info.id or info.Id end
        return nil
    end

    local function Shuffle(t)
        for i = #t, 2, -1 do
            local j = math.random(i)
            t[i], t[j] = t[j], t[i]
        end
        return t
    end

    -- Servidores ya intentados: se recuerdan entre rondas para no insistir en uno lleno o muerto
    local tried = {}   -- [jobId] = hora del intento
    local failed, failMsg = false, nil

    pcall(function()
        game:GetService("TeleportService").TeleportInitFailed:Connect(function(plr, result, msg)
            if plr ~= me then return end
            failed, failMsg = true, tostring(result) .. " " .. tostring(msg)
        end)
    end)

    local function ClearError()
        pcall(function() game:GetService("GuiService"):ClearError() end)
    end

    local function Usable(id)
        return id and id ~= game.JobId and (not tried[id] or tick() - tried[id] > 600)
    end

    -- Ejecuta una llamada que puede colgarse (InvokeServer / HttpGet) con limite de tiempo
    local function Timed(limit, fn)
        local done, ok, res = false, false, nil
        task.spawn(function()
            ok, res = pcall(fn)
            done = true
        end)
        local t0 = tick()
        while not done and tick() - t0 < limit do task.wait(0.1) end
        if done and ok then return res end
        return nil
    end

    local function Go(jobId, how)
        tried[jobId] = tick()
        failed, failMsg = false, nil
        ClearError()
        TPLog("HOP | " .. how .. " -> servidor " .. tostring(jobId))
        task.spawn(function()   -- en otro hilo: si el juego no responde, no se traba el hop
            local ok, err = pcall(function()
                if how == "navegador" then
                    game:GetService("ReplicatedStorage").__ServerBrowser:InvokeServer("teleport", jobId)
                else
                    game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, jobId, me)
                end
            end)
            if not ok then failed, failMsg = true, tostring(err) end
        end)
        local t0 = tick()
        while not failed and tick() - t0 < 20 do task.wait(0.25) end
        -- si seguimos aqui, fallo: limpiar el aviso y dar tiempo a que Roblox libere el teleport
        TPLog("HOP | fallo: " .. (failMsg or "sin respuesta en 20 s"))
        ClearError()
        task.wait((failMsg and string.find(failMsg, "IsTeleporting")) and 15 or 3)
        return false
    end

    local function TryList(cands, how)
        Shuffle(cands)   -- al azar: los mas vacios suelen estar cerrandose y fallan
        for i = 1, math.min(#cands, 6) do
            if not IsActive() or not MustLeave() then return true end
            if Go(cands[i], how) then return true end
        end
        return false
    end

    local function Hop()
        -- 1) Navegador de servidores del juego
        local sb = game:GetService("ReplicatedStorage"):FindFirstChild("__ServerBrowser")
        if sb then
            local cands, seen = {}, {}
            for _ = 1, 6 do
                local page = math.random(1, 40)
                local list = Timed(5, function() return sb:InvokeServer(page) end)
                if type(list) == "table" then
                    for k, info in pairs(list) do
                        local id = EntryId(k, info)
                        local n = type(info) == "table" and tonumber(info.Count)
                        if Usable(id) and not seen[id] and n and n >= 1 and n <= 9 then
                            seen[id] = true
                            cands[#cands + 1] = id
                        end
                    end
                end
                if #cands >= 15 then break end
            end
            TPLog("HOP | navegador: " .. #cands .. " candidatos")
            if TryList(cands, "navegador") then return end
        else
            TPLog("HOP | no existe __ServerBrowser")
        end

        -- 2) Respaldo: lista publica de Roblox
        local body = Timed(10, function()
            return game:HttpGet("https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Desc&excludeFullGames=true&limit=100")
        end)
        local okJ, data = pcall(function() return game:GetService("HttpService"):JSONDecode(body) end)
        if okJ and type(data) == "table" and type(data.data) == "table" then
            local cands = {}
            for _, sv in ipairs(data.data) do
                if Usable(sv.id) and (sv.playing or 99) <= (sv.maxPlayers or 12) - 2 then
                    cands[#cands + 1] = sv.id
                end
            end
            if TryList(cands, "roblox") then return end
        else
            TPLog("HOP | respaldo: la lista de Roblox no respondio")
        end
        TPLog("HOP | ningun servidor funciono; reintento en 30 s")
        task.wait(30)
    end

    local HopStart = tick()
    local lastLog = 0
    while IsActive() do
        Register()
        local leave = MustLeave()
        if tick() - lastLog > 60 then
            lastLog = tick()
            local names = {}
            for n in pairs(Mine()) do names[#names + 1] = n end
            table.sort(names)
            TPLog("HOP | yo=" .. me.Name .. " | cuentas activas aqui: " .. table.concat(names, ", ") .. " | debo irme=" .. tostring(leave))
        end
        -- Margen anti-crash: no saltar recien llegado (el cliente aun carga) ni a la vez que las otras cuentas
        if leave then
            local HOP_GRACE = 90   -- segundos minimos en el servidor antes de poder saltar
            if tick() - HopStart < HOP_GRACE or not game:IsLoaded() or not (me.Character and me.Character:FindFirstChild("HumanoidRootPart")) then
                leave = false
            else
                task.wait(math.random(5, 25))   -- escalonar: cada cuenta salta en un momento distinto
                leave = IsActive() and MustLeave()
            end
        end
        if leave then Hop() end
        task.wait(10)
    end
end)

-- PRISION: si aparece el texto flotante, habla con el prisionero; si no lo detecta, lo intenta cada 15 s
task.spawn(function()
    local RS = game:GetService("ReplicatedStorage")
    local gui = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
    local remote, last = nil, 0

    local function SeeText()
        for _, root in ipairs({ gui, workspace:FindFirstChild("Enemies"), workspace:FindFirstChild("NPCs") }) do
            for _, d in ipairs(root:GetDescendants()) do
                if (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Visible and string.find(string.lower(d.Text), "escap", 1, true) then
                    -- ignora el panel del propio script y textos ocultos
                    local layer = d:FindFirstAncestorWhichIsA("LayerCollector")
                    if layer and layer.Enabled and not string.find(d.Text, "Objetivo", 1, true) then return d.Text end
                end
            end
        end
    end

    while IsActive() and task.wait(1) do
        if tostring(Ms):find("Prisoner") then
            local ok, text = pcall(SeeText)
            local seen = ok and text
            if (seen and tick() - last > 3) or tick() - last > 15 then
                last = tick()
                remote = remote or RS:FindFirstChild("BonusMomentsRemoteFunction", true)
                if remote then
                    local sent, res = pcall(function()
                        return remote:InvokeServer("Escape from Alcatraz", "Provoke", "Raft")
                    end)
                    print("[Prision] hablar:", sent, res, seen or "(sin texto)")
                end
            end
        end
    end
end)

-- DIALOGOS: si sale la ventana de texto, da clic para continuar
task.spawn(function()
    local vim = game:GetService("VirtualInputManager")
    while IsActive() and task.wait(0.6) do
        pcall(function()
            local main = game:GetService("Players").LocalPlayer.PlayerGui:FindFirstChild("Main")
            local dialog = main and main:FindFirstChild("Dialogue")
            if dialog and dialog.Visible then
                local v = workspace.CurrentCamera.ViewportSize
                local x, y = v.X / 2, v.Y * 0.75
                -- si hay opciones, clic siempre en la PRIMERA (la de mas arriba)
                local first
                for _, d in ipairs(dialog:GetDescendants()) do
                    if (d:IsA("TextButton") or d:IsA("ImageButton")) and d.AbsoluteSize.X > 0 then
                        local shown, o = true, d
                        while o and o:IsA("GuiObject") do
                            if not o.Visible then shown = false break end
                            o = o.Parent
                        end
                        -- ignora botones que cubren toda la pantalla (solo sirven para continuar)
                        if shown and d.AbsoluteSize.Y < v.Y * 0.4
                           and (not first or d.AbsolutePosition.Y < first.AbsolutePosition.Y) then
                            first = d
                        end
                    end
                end
                if first then
                    local inset = game:GetService("GuiService"):GetGuiInset()
                    x = first.AbsolutePosition.X + first.AbsoluteSize.X / 2
                    y = first.AbsolutePosition.Y + first.AbsoluteSize.Y / 2 + inset.Y
                end
                vim:SendMouseButtonEvent(x, y, 0, true, game, 0)
                task.wait(0.05)
                vim:SendMouseButtonEvent(x, y, 0, false, game, 0)
            end
        end)
    end
end)
