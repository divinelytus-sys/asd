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
local TweenSpeed      = 280
local PosY            = 16
local BringRadius     = 150
local FastAttackDelay = 0.25
local MAX_LEVEL       = 2800

--====================================================================
-- 0. FAST FLAGS Y OPTIMIZACION DE RENDIMIENTO
--====================================================================
local FAST_FLAGS = {
    DFIntTaskSchedulerTargetFps = "60",
    FFlagTaskSchedulerLimitTargetFpsTo2402 = "False",
    DFIntRenderingThrottleDelayInMS = "1",
    FFlagDebugGraphicsPreferD3D11 = "True",
    DFFlagDebugRenderForceTechnologyVoxel = "True",
    FFlagCommitToGraphicsQualityFix = "True",
    FFlagFixGraphicsQuality = "True",
    FIntRomarkStartWithGraphicQualityLevel = "1",
    DFIntDebugFRMQualityLevelOverride = "1",
    FIntRenderShadowIntensity = "0",
    FFlagDisablePostFx = "True",
    FFlagNewLightAttenuation = "True",
    FFlagFastGPULightCulling3 = "True",
    FIntRenderLocalLightUpdatesMax = "1",
    FIntRenderLocalLightUpdatesMin = "1",
    FFlagDebugSkyGray = "True",
    FIntDebugForceMSAASamples = "1",
    FFlagGlobalWindRendering = "False",
    FFlagGlobalWindActivated = "False",
    DFFlagTextureQualityOverrideEnabled = "True",
    DFIntTextureQualityOverride = "1",
    FIntDebugTextureManagerSkipMips = "4",
    FFlagEnableTerrainOptimizations = "True",
    FFlagEnableTerrainFoliageOptimizations = "True",
    FIntTerrainArraySliceSize = "0",
    FIntFRMMinGrassDistance = "0",
    FIntFRMMaxGrassDistance = "0",
    FIntRenderGrassDetailStrands = "0",
    DFIntCSGLevelOfDetailSwitchingDistance = "0",
    DFIntCSGLevelOfDetailSwitchingDistanceL12 = "0",
    DFIntCSGLevelOfDetailSwitchingDistanceL23 = "0",
    DFIntCSGLevelOfDetailSwitchingDistanceL34 = "0",
    FFlagTweenOptimizations = "True",
    FFlagEnableNewInput = "True",
    FFlagUseParticlesV2 = "False",
    FFlagUseDynamicSun = "False",
    FFlagEnableLightAttachToPart = "False",
    FFlagPreloadAllFonts = "False",
    FFlagEnableNewHeapSnapshots = "False",
    DFFlagDisableDPIScale = "True",
    FFlagHandleAltEnterFullscreenManually = "False",
    FFlagLuaAppSystemBar = "False",
    FFlagAdServiceEnabled = "False",
    DFIntS2PhysicsSenderRate = "250",
    FFlagDebugDisableTelemetryEventIngest = "True",
    FFlagDebugDisableTelemetryPoint = "True",
    FFlagDebugDisableTelemetryEphemeralCounter = "True",
    FFlagDebugDisableTelemetryEphemeralStat = "True",
    FFlagDebugDisableTelemetryV2Counter = "True",
    FFlagDebugDisableTelemetryV2Event = "True",
    FFlagDebugDisableTelemetryV2Stat = "True",
    DFFlagDisableFastLogTelemetry = "True",
    DFFlagBrowserTrackerIdTelemetryEnabled = "False",
    DFFlagEnableLightstepReporting2 = "False",
    DFFlagBaseNetworkMetrics = "False",
    FFlagDebugCrashReports = "False",
    DFIntClientLightingTechnologyChangedTelemetryHundredthsPercent = "0",
    DFIntLightstepHTTPTransportHundredthsPercent2 = "0",
    DFStringTelemetryV2Url = "null",
    DFStringTelegrafHTTPTransportUrl = "null",
    DFStringAltTelegrafHTTPTransportUrl = "null",
    DFStringRobloxAnalyticsURL = "null",
    DFStringHttpPointsReporterUrl = "null",
    DFStringAltHttpPointsReporterUrl = "null",
    DFStringLightstepToken = "null",
    DFStringLightstepHTTPTransportUrlHost = "null",
    DFStringLightstepHTTPTransportUrlPath = "null",
    DFStringCrashUploadToBacktraceBaseUrl = "null",
    DFStringCrashUploadToBacktraceWindowsPlayerToken = "null",
    DFStringCrashUploadToBacktraceMacPlayerToken = "null",
    FStringCoreScriptBacktraceErrorUploadToken = "null"
}

task.spawn(function()
    local setff = setfflag or setfastflag
    if type(setff) == "function" then
        for flag, val in pairs(FAST_FLAGS) do
            local ok = pcall(setff, flag, val)
            if not ok then
                local shortFlag = flag:gsub("^D?F[A-Z][a-z]+", "")
                pcall(setff, shortFlag, val)
            end
        end
    end
    -- Optimizacion adicional en tiempo de ejecucion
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
-- 0.5 BARRA SUPERIOR VISUAL (COLORIDA, SIN BOTONES)
--====================================================================
local CurrentStatusText = "Iniciando automatizacion..."
local UnlockedSoru  = false
local UnlockedGeppo = false

local function SetStatus(txt)
    CurrentStatusText = tostring(txt)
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
    local parentGui = nil
    pcall(function()
        parentGui = (gethui and gethui()) or game:GetService("CoreGui")
    end)
    if not parentGui then
        parentGui = LocalPlayer:WaitForChild("PlayerGui")
    end

    local old = parentGui:FindFirstChild("Auto2800TopBar")
    if old then old:Destroy() end

    local sg = Instance.new("ScreenGui")
    sg.Name = "Auto2800TopBar"
    sg.ResetOnSpawn = false
    sg.IgnoreGuiInset = true
    sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    sg.Parent = parentGui

    local card = Instance.new("Frame")
    card.Size = UDim2.new(0, 480, 0, 72)
    card.Position = UDim2.new(0.5, -240, 0, 12)
    card.BackgroundColor3 = Color3.fromRGB(16, 18, 28)
    card.BackgroundTransparency = 0.12
    card.BorderSizePixel = 0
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

    local titleLabel = Instance.new("TextLabel")
    titleLabel.Size = UDim2.new(1, -24, 0, 20)
    titleLabel.Position = UDim2.new(0, 12, 0, 6)
    titleLabel.BackgroundTransparency = 1
    titleLabel.Font = Enum.Font.GothamBold
    titleLabel.TextSize = 13
    titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left
    titleLabel.Text = "SEA 1  •  Lv. 1 / 2800 (0.0%)"
    titleLabel.Parent = card

    local metaLabel = Instance.new("TextLabel")
    metaLabel.Size = UDim2.new(1, -24, 0, 20)
    metaLabel.Position = UDim2.new(0, 12, 0, 6)
    metaLabel.BackgroundTransparency = 1
    metaLabel.Font = Enum.Font.GothamSemibold
    metaLabel.TextSize = 12
    metaLabel.TextColor3 = Color3.fromRGB(170, 235, 255)
    metaLabel.TextXAlignment = Enum.TextXAlignment.Right
    metaLabel.Text = "$0 | 0 Frags"
    metaLabel.Parent = card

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

    local statusLabel = Instance.new("TextLabel")
    statusLabel.Size = UDim2.new(1, -24, 0, 18)
    statusLabel.Position = UDim2.new(0, 12, 0, 48)
    statusLabel.BackgroundTransparency = 1
    statusLabel.Font = Enum.Font.Gotham
    statusLabel.TextSize = 12
    statusLabel.TextColor3 = Color3.fromRGB(220, 225, 240)
    statusLabel.TextXAlignment = Enum.TextXAlignment.Left
    statusLabel.TextTruncate = Enum.TextTruncate.AtEnd
    statusLabel.Text = CurrentStatusText
    statusLabel.Parent = card

    local badgesLabel = Instance.new("TextLabel")
    badgesLabel.Size = UDim2.new(1, -24, 0, 18)
    badgesLabel.Position = UDim2.new(0, 12, 0, 48)
    badgesLabel.BackgroundTransparency = 1
    badgesLabel.Font = Enum.Font.GothamBold
    badgesLabel.TextSize = 11
    badgesLabel.TextColor3 = Color3.fromRGB(255, 215, 100)
    badgesLabel.TextXAlignment = Enum.TextXAlignment.Right
    badgesLabel.Text = ""
    badgesLabel.Parent = card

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
    while sg.Parent do
        pcall(function()
            local data = LocalPlayer:FindFirstChild("Data")
            local char = LocalPlayer.Character
            if data then
                local lv = data.Level.Value
                local beli = data.Beli.Value
                local frags = data.Fragments.Value
                local pct = math.clamp(lv / MAX_LEVEL, 0.01, 1)
                local seaName = Third_Sea and "SEA 3" or (Second_Sea and "SEA 2" or "SEA 1")

                titleLabel.Text = string.format("%s  •  Lv. %d / %d (%.1f%%)", seaName, lv, MAX_LEVEL, pct * 100)
                metaLabel.Text = string.format("$%d  |  %d Frags", beli, frags)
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
        end)
        task.wait(0.25)
    end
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
    if dist <= 28 then
        hrp.CFrame = targetCFrame
        return
    end
    if not hrp:FindFirstChild("BodyClip") then
        local bv = Instance.new("BodyVelocity")
        bv.Name = "BodyClip"
        bv.MaxForce = Vector3.new(1e9, 1e9, 1e9)
        bv.Velocity = Vector3.new(0, 0, 0)
        bv.Parent = hrp
    end
    local info = TweenInfo.new(dist / math.max(TweenSpeed, 1), Enum.EasingStyle.Linear, Enum.EasingDirection.Out)
    ActiveTween = TweenService:Create(hrp, info, { CFrame = targetCFrame })
    ActiveTween:Play()
    ActiveTween.Completed:Wait()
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

local function HasQuestActive(nameMon)
    local main = LocalPlayer.PlayerGui:FindFirstChild("Main")
    local qGui = main and main:FindFirstChild("Quest")
    local qTitleObj = qGui and qGui:FindFirstChild("Container")
        and qGui.Container:FindFirstChild("QuestTitle")
        and qGui.Container.QuestTitle:FindFirstChild("Title")
    local qTitle = (qTitleObj and qTitleObj.Text) or ""
    return qGui ~= nil and qGui.Visible == true and string.find(qTitle, nameMon, 1, true) ~= nil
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
local function QuantumFastAttack(primaryMob)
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
    while task.wait(0.12) do
        pcall(function()
            local data = LocalPlayer:FindFirstChild("Data")
            if not data then return end
            local pts = data.StatPoint.Value
            if pts <= 0 then return end

            -- Proporcion 2:1 -> 2 puntos a Melee (Ataque) por cada 1 punto a Defense (hasta max)
            local meleeLv = data.Stats.Melee.Level.Value
            local defLv   = data.Stats.Defense.Level.Value
            local targetStat = "Melee"
            if meleeLv < MAX_LEVEL then
                if defLv < math.floor(meleeLv / 2) and defLv < MAX_LEVEL then
                    targetStat = "Defense"
                else
                    targetStat = "Melee"
                end
            elseif defLv < MAX_LEVEL then
                targetStat = "Defense"
            else
                targetStat = "Demon Fruit"
            end
            CommF_:InvokeServer("AddPoint", targetStat, 1)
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

-- Quantum Random Fruit + Auto Store Fruit (respeta Lv >= 50, habilidades base, CheckTime y Beli)
task.spawn(function()
    local storeCooldown = {}
    while task.wait(1) do
        pcall(function()
            local data = LocalPlayer:FindFirstChild("Data")
            if not data then return end
            local lv   = data.Level.Value
            local beli = data.Beli.Value

            -- Regla: solo girar cuando Lv >= 50, habilidades base desbloqueadas, cooldown listo y Beli suficiente
            local minRollCost = 25000 + math.max(0, lv - 50) * 500
            if lv >= 50 and CoreAbilitiesUnlocked() and beli >= minRollCost then
                if CommF_:InvokeServer("Cousin", "CheckTime", "DLCBoxData") == true then
                    local res = CommF_:InvokeServer("Cousin", "DLCBoxData")
                    if res == 1 then
                        task.wait(0.5)
                    end
                end
            end

            -- Cerrar ventana del Spinner si aparece (Quantum)
            local spinnerWindow = LocalPlayer.PlayerGui:FindFirstChild("SpinnerWindow")
            if spinnerWindow then
                local closeBtn = spinnerWindow:FindFirstChild("AboveSpinner")
                    and spinnerWindow.AboveSpinner:FindFirstChild("Navigation")
                    and spinnerWindow.AboveSpinner.Navigation:FindFirstChild("CloseButton")
                if closeBtn and closeBtn.Visible then
                    pcall(function() firesignal(closeBtn.Activated) end)
                end
            end

            -- Auto almacenar cualquier fruta en Backpack, Character o Workspace.Characters (Quantum)
            local charModel = Workspace:FindFirstChild("Characters") and Workspace.Characters:FindFirstChild(LocalPlayer.Name)
            for _, container in ipairs({ LocalPlayer.Backpack, LocalPlayer.Character, charModel }) do
                if container then
                    for _, child in ipairs(container:GetChildren()) do
                        if child:IsA("Tool") and string.find(child.Name, "Fruit") then
                            local key = child:GetAttribute("OriginalName") or child.Name:match("^(.-)%-") or child.Name
                            local lastTry = storeCooldown[key] or 0
                            if tick() - lastTry > 45 then
                                local ok = CommF_:InvokeServer("StoreFruit", key, child)
                                task.wait(0.25)
                                if not child:IsDescendantOf(game) or child.Parent == nil or ok == true then
                                    storeCooldown[key] = nil
                                else
                                    storeCooldown[key] = tick()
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

function CheckLevel()
    local Lv = game.Players.LocalPlayer.Data.Level.Value
    if First_Sea then
        if Lv <= 9 and tostring(LocalPlayer.Team) == "Marines" then
            Ms="Trainee" NameQuest="MarineQuest" QuestLv=1 NameMon="Trainee"
            local npc = (Workspace:FindFirstChild("NPCs") and Workspace.NPCs:FindFirstChild("Marine Leader"))
                or (ReplicatedStorage:FindFirstChild("NPCs") and ReplicatedStorage.NPCs:FindFirstChild("Marine Leader"))
            CFrameQ = (npc and npc:FindFirstChild("HumanoidRootPart") and npc.HumanoidRootPart.CFrame)
                or CFrame.new(-2710.1, 24.5, 2104.2)
            CFrameMon = CFrameQ * CFrame.new(0, 0, -60)
        elseif Lv <= 9 or _G.SelectMonster == "Bandit [Lv. 5]" then
            Ms="Bandit" NameQuest="BanditQuest1" QuestLv=1 NameMon="Bandit"
            CFrameQ=CFrame.new(1060.9,16.5,1547.8) CFrameMon=CFrame.new(1038.6,41.3,1576.5)
        elseif Lv <= 14 or _G.SelectMonster == "Monkey [Lv. 14]" then
            Ms="Monkey" NameQuest="JungleQuest" QuestLv=1 NameMon="Monkey"
            CFrameQ=CFrame.new(-1601.7,36.9,153.4) CFrameMon=CFrame.new(-1448.1,50.9,63.6)
        elseif Lv <= 29 or _G.SelectMonster == "Gorilla [Lv. 20]" then
            Ms="Gorilla" NameQuest="JungleQuest" QuestLv=2 NameMon="Gorilla"
            CFrameQ=CFrame.new(-1601.7,36.9,153.4) CFrameMon=CFrame.new(-1142.6,40.5,-515.4)
        elseif Lv <= 39 or _G.SelectMonster == "Pirate [Lv. 35]" then
            Ms="Pirate" NameQuest="BuggyQuest1" QuestLv=1 NameMon="Pirate"
            CFrameQ=CFrame.new(-1140.2,4.8,3827.4) CFrameMon=CFrame.new(-1201.1,40.6,3857.6)
        elseif Lv <= 59 or _G.SelectMonster == "Brute [Lv. 45]" then
            Ms="Brute" NameQuest="BuggyQuest1" QuestLv=2 NameMon="Brute"
            CFrameQ=CFrame.new(-1140.2,4.8,3827.4) CFrameMon=CFrame.new(-1387.5,24.6,4101.0)
        elseif Lv <= 74 or _G.SelectMonster == "Desert Bandit [Lv. 60]" then
            Ms="Desert Bandit" NameQuest="DesertQuest" QuestLv=1 NameMon="Desert Bandit"
            CFrameQ=CFrame.new(896.5,6.4,4390.1) CFrameMon=CFrame.new(985.0,16.1,4417.9)
        elseif Lv <= 89 or _G.SelectMonster == "Desert Officer [Lv. 70]" then
            Ms="Desert Officer" NameQuest="DesertQuest" QuestLv=2 NameMon="Desert Officer"
            CFrameQ=CFrame.new(896.5,6.4,4390.1) CFrameMon=CFrame.new(1547.2,14.5,4381.8)
        elseif Lv <= 99 or _G.SelectMonster == "Snow Bandit [Lv. 90]" then
            Ms="Snow Bandit" NameQuest="SnowQuest" QuestLv=1 NameMon="Snow Bandit"
            CFrameQ=CFrame.new(1386.8,87.3,-1298.4) CFrameMon=CFrame.new(1356.3,105.8,-1328.2)
        elseif Lv <= 119 or _G.SelectMonster == "Snowman [Lv. 100]" then
            Ms="Snowman" NameQuest="SnowQuest" QuestLv=2 NameMon="Snowman"
            CFrameQ=CFrame.new(1386.8,87.3,-1298.4) CFrameMon=CFrame.new(1218.8,138.0,-1488.0)
        elseif Lv <= 149 or _G.SelectMonster == "Chief Petty Officer [Lv. 120]" then
            Ms="Chief Petty Officer" NameQuest="MarineQuest2" QuestLv=1 NameMon="Chief Petty Officer"
            CFrameQ=CFrame.new(-5035.5,28.7,4324.2) CFrameMon=CFrame.new(-4931.2,65.8,4121.8)
        elseif Lv <= 174 or _G.SelectMonster == "Sky Bandit [Lv. 150]" then
            Ms="Sky Bandit" NameQuest="SkyQuest" QuestLv=1 NameMon="Sky Bandit"
            CFrameQ=CFrame.new(-4842.1,717.7,-2623.0) CFrameMon=CFrame.new(-4955.6,365.5,-2908.2)
        elseif Lv <= 189 or _G.SelectMonster == "Dark Master [Lv. 175]" then
            Ms="Dark Master" NameQuest="SkyQuest" QuestLv=2 NameMon="Dark Master"
            CFrameQ=CFrame.new(-4842.1,717.7,-2623.0) CFrameMon=CFrame.new(-5148.2,439.0,-2333.0)
        elseif Lv <= 209 or _G.SelectMonster == "Prisoner [Lv. 190]" then
            Ms="Prisoner" NameQuest="PrisonerQuest" QuestLv=1 NameMon="Prisoner"
            CFrameQ=CFrame.new(5310.6,0.4,474.9) CFrameMon=CFrame.new(4937.3,0.3,649.6)
        elseif Lv <= 249 or _G.SelectMonster == "Dangerous Prisoner [Lv. 210]" then
            Ms="Dangerous Prisoner" NameQuest="PrisonerQuest" QuestLv=2 NameMon="Dangerous Prisoner"
            CFrameQ=CFrame.new(5310.6,0.4,474.9) CFrameMon=CFrame.new(5099.7,0.4,1055.8)
        elseif Lv <= 274 or _G.SelectMonster == "Toga Warrior [Lv. 250]" then
            Ms="Toga Warrior" NameQuest="ColosseumQuest" QuestLv=1 NameMon="Toga Warrior"
            CFrameQ=CFrame.new(-1577.8,7.4,-2984.5) CFrameMon=CFrame.new(-1872.5,49.1,-2913.8)
        elseif Lv <= 299 or _G.SelectMonster == "Gladiator [Lv. 275]" then
            Ms="Gladiator" NameQuest="ColosseumQuest" QuestLv=2 NameMon="Gladiator"
            CFrameQ=CFrame.new(-1577.8,7.4,-2984.5) CFrameMon=CFrame.new(-1521.4,81.2,-3066.3)
        elseif Lv <= 324 or _G.SelectMonster == "Military Soldier [Lv. 300]" then
            Ms="Military Soldier" NameQuest="MagmaQuest" QuestLv=1 NameMon="Military Soldier"
            CFrameQ=CFrame.new(-5316.1,12.3,8517.0) CFrameMon=CFrame.new(-5369.0,61.2,8556.5)
        elseif Lv <= 374 or _G.SelectMonster == "Military Spy [Lv. 325]" then
            Ms="Military Spy" NameQuest="MagmaQuest" QuestLv=2 NameMon="Military Spy"
            CFrameQ=CFrame.new(-5316.1,12.3,8517.0) CFrameMon=CFrame.new(-5787.0,75.8,8651.7)
        elseif Lv <= 399 or _G.SelectMonster == "Fishman Warrior [Lv. 375]" then
            Ms="Fishman Warrior" NameQuest="FishmanQuest" QuestLv=1 NameMon="Fishman Warrior"
            CFrameQ=CFrame.new(61122.7,18.5,1569.4) CFrameMon=CFrame.new(60844.1,98.5,1298.4)
            if (LevelFarmQuest or LevelFarmNoQuest) and (CFrameMon.Position - game.Players.LocalPlayer.Character.HumanoidRootPart.Position).Magnitude > 3000 then
                CommF_:InvokeServer("requestEntrance",Vector3.new(61163.85,11.68,1819.78))
            end
        elseif Lv <= 449 or _G.SelectMonster == "Fishman Commando [Lv. 400]" then
            Ms="Fishman Commando" NameQuest="FishmanQuest" QuestLv=2 NameMon="Fishman Commando"
            CFrameQ=CFrame.new(61122.7,18.5,1569.4) CFrameMon=CFrame.new(61738.4,64.2,1433.8)
            if (LevelFarmQuest or LevelFarmNoQuest) and (CFrameMon.Position - game.Players.LocalPlayer.Character.HumanoidRootPart.Position).Magnitude > 3000 then
                CommF_:InvokeServer("requestEntrance",Vector3.new(61163.85,11.68,1819.78))
            end
        elseif Lv <= 474 or _G.SelectMonster == "God's Guard [Lv. 450]" then
            Ms="God's Guard" NameQuest="SkyExp1Quest" QuestLv=1 NameMon="God's Guard"
            CFrameQ=CFrame.new(-4721.9,845.3,-1953.8) CFrameMon=CFrame.new(-4628.0,866.9,-1931.2)
            if (LevelFarmQuest or LevelFarmNoQuest) and (CFrameMon.Position - game.Players.LocalPlayer.Character.HumanoidRootPart.Position).Magnitude > 3000 then
                CommF_:InvokeServer("requestEntrance",Vector3.new(-4607.82,872.54,-1667.56))
            end
        elseif Lv <= 524 or _G.SelectMonster == "Shanda [Lv. 475]" then
            Ms="Shanda" NameQuest="SkyExp1Quest" QuestLv=2 NameMon="Shanda"
            CFrameQ=CFrame.new(-7863.2,5545.5,-378.4) CFrameMon=CFrame.new(-7685.1,5601.1,-441.4)
            if (LevelFarmQuest or LevelFarmNoQuest) and (CFrameMon.Position - game.Players.LocalPlayer.Character.HumanoidRootPart.Position).Magnitude > 3000 then
                CommF_:InvokeServer("requestEntrance",Vector3.new(-7894.62,5547.14,-380.29))
            end
        elseif Lv <= 549 or _G.SelectMonster == "Royal Squad [Lv. 525]" then
            Ms="Royal Squad" NameQuest="SkyExp2Quest" QuestLv=1 NameMon="Royal Squad"
            CFrameQ=CFrame.new(-7903.4,5636.0,-1410.9) CFrameMon=CFrame.new(-7654.3,5637.1,-1407.8)
        elseif Lv <= 624 or _G.SelectMonster == "Royal Soldier [Lv. 550]" then
            Ms="Royal Soldier" NameQuest="SkyExp2Quest" QuestLv=2 NameMon="Royal Soldier"
            CFrameQ=CFrame.new(-7903.4,5636.0,-1410.9) CFrameMon=CFrame.new(-7793.4,5607.2,-2016.6)
        elseif Lv <= 649 or _G.SelectMonster == "Galley Pirate [Lv. 625]" then
            Ms="Galley Pirate" NameQuest="FountainQuest" QuestLv=1 NameMon="Galley Pirate"
            CFrameQ=CFrame.new(5258.3,38.5,4050.0) CFrameMon=CFrame.new(4819.9,0.3,3812.7)
        elseif Lv >= 650 or _G.SelectMonster == "Galley Captain [Lv. 650]" then
            Ms="Galley Captain" NameQuest="FountainQuest" QuestLv=2 NameMon="Galley Captain"
            CFrameQ=CFrame.new(5258.3,38.5,4050.0) CFrameMon=CFrame.new(5527.5,5.4,3948.6)
        end
    end
    if Second_Sea then
        if Lv <= 724 or _G.SelectMonster == "Raider [Lv. 700]" then
            Ms="Raider" NameQuest="Area1Quest" QuestLv=1 NameMon="Raider"
            CFrameQ=CFrame.new(-427.6,73.3,1835.4) CFrameMon=CFrame.new(-815.5,140.2,1616.8)
        elseif Lv <= 749 or _G.SelectMonster == "Mercenary [Lv. 725]" then
            Ms="Mercenary" NameQuest="Area1Quest" QuestLv=2 NameMon="Mercenary"
            CFrameQ=CFrame.new(-427.6,73.3,1835.4) CFrameMon=CFrame.new(-920.3,281.0,956.2)
        elseif Lv <= 774 or _G.SelectMonster == "Swan Pirate [Lv. 775]" then
            Ms="Swan Pirate" NameQuest="Area2Quest" QuestLv=1 NameMon="Swan Pirate"
            CFrameQ=CFrame.new(636.8,73.4,918.0) CFrameMon=CFrame.new(851.7,121.9,1247.0)
        elseif Lv <= 799 or _G.SelectMonster == "Factory Staff [Lv. 800]" then
            Ms="Factory Staff" NameQuest="Area2Quest" QuestLv=2 NameMon="Factory Staff"
            CFrameQ=CFrame.new(636.8,73.4,918.0) CFrameMon=CFrame.new(295.0,73.0,-56.0)
        elseif Lv <= 874 or _G.SelectMonster == "Marine Lieutenant [Lv. 875]" then
            Ms="Marine Lieutenant" NameQuest="MarineQuest3" QuestLv=1 NameMon="Marine Lieutenant"
            CFrameQ=CFrame.new(-2442.0,73.4,-3217.5) CFrameMon=CFrame.new(-2086.4,75.0,-3179.0)
        elseif Lv <= 899 or _G.SelectMonster == "Marine Captain [Lv. 900]" then
            Ms="Marine Captain" NameQuest="MarineQuest3" QuestLv=2 NameMon="Marine Captain"
            CFrameQ=CFrame.new(-2442.0,73.4,-3217.5) CFrameMon=CFrame.new(-2010.5,73.0,-3326.6)
        elseif Lv <= 949 or _G.SelectMonster == "Zombie [Lv. 950]" then
            Ms="Zombie" NameQuest="GraveyardQuest" QuestLv=1 NameMon="Zombie"
            CFrameQ=CFrame.new(-5396.7,48.9,-755.8) CFrameMon=CFrame.new(-5407.4,50.4,-1127.3)
        elseif Lv <= 974 or _G.SelectMonster == "Vampire [Lv. 975]" then
            Ms="Vampire" NameQuest="GraveyardQuest" QuestLv=2 NameMon="Vampire"
            CFrameQ=CFrame.new(-5396.7,48.9,-755.8) CFrameMon=CFrame.new(-6033.0,7.0,-1317.0)
        elseif Lv <= 1049 or _G.SelectMonster == "Snow Trooper [Lv. 1000]" then
            Ms="Snow Trooper" NameQuest="SnowMountainQuest" QuestLv=1 NameMon="Snow Trooper"
            CFrameQ=CFrame.new(460.2,403.8,-5475.7) CFrameMon=CFrame.new(327.0,403.8,-5400.0)
        elseif Lv <= 1099 or _G.SelectMonster == "Winter Warrior [Lv. 1050]" then
            Ms="Winter Warrior" NameQuest="SnowMountainQuest" QuestLv=2 NameMon="Winter Warrior"
            CFrameQ=CFrame.new(460.2,403.8,-5475.7) CFrameMon=CFrame.new(523.8,403.8,-5618.9)
        elseif Lv <= 1124 or _G.SelectMonster == "Lab Subordinate [Lv. 1100]" then
            Ms="Lab Subordinate" NameQuest="IceSideQuest" QuestLv=1 NameMon="Lab Subordinate"
            CFrameQ=CFrame.new(-5429.0,16.0,-5298.0) CFrameMon=CFrame.new(-5621.4,20.8,-5141.5)
        elseif Lv <= 1174 or _G.SelectMonster == "Horned Warrior [Lv. 1125]" then
            Ms="Horned Warrior" NameQuest="IceSideQuest" QuestLv=2 NameMon="Horned Warrior"
            CFrameQ=CFrame.new(-5429.0,16.0,-5298.0) CFrameMon=CFrame.new(-5819.4,62.4,-5561.4)
        elseif Lv <= 1199 or _G.SelectMonster == "Magma Ninja [Lv. 1175]" then
            Ms="Magma Ninja" NameQuest="HotIslandQuest" QuestLv=1 NameMon="Magma Ninja"
            CFrameQ=CFrame.new(-5478.4,16.0,-5246.9) CFrameMon=CFrame.new(-5428.0,78.0,-5959.0)
        elseif Lv <= 1249 or _G.SelectMonster == "Lava Pirate [Lv. 1200]" then
            Ms="Lava Pirate" NameQuest="HotIslandQuest" QuestLv=2 NameMon="Lava Pirate"
            CFrameQ=CFrame.new(-5478.4,16.0,-5246.9) CFrameMon=CFrame.new(-5760.8,72.2,-5764.4)
        elseif Lv <= 1274 or _G.SelectMonster == "Ship Deckhand [Lv. 1250]" then
            Ms="Ship Deckhand" NameQuest="ShipQuest" QuestLv=1 NameMon="Ship Deckhand"
            CFrameQ=CFrame.new(906.5,125.0,33078.7) CFrameMon=CFrame.new(809.3,181.5,33328.3)
        elseif Lv <= 1299 or _G.SelectMonster == "Ship Engineer [Lv. 1275]" then
            Ms="Ship Engineer" NameQuest="ShipQuest" QuestLv=2 NameMon="Ship Engineer"
            CFrameQ=CFrame.new(906.5,125.0,33078.7) CFrameMon=CFrame.new(989.0,181.5,33422.0)
        elseif Lv <= 1324 or _G.SelectMonster == "Ship Steward [Lv. 1300]" then
            Ms="Ship Steward" NameQuest="ShipQuest" QuestLv=3 NameMon="Ship Steward"
            CFrameQ=CFrame.new(906.5,125.0,33078.7) CFrameMon=CFrame.new(884.7,256.5,33451.9)
        elseif Lv <= 1349 or _G.SelectMonster == "Ship Officer [Lv. 1325]" then
            Ms="Ship Officer" NameQuest="ShipQuest" QuestLv=4 NameMon="Ship Officer"
            CFrameQ=CFrame.new(906.5,125.0,33078.7) CFrameMon=CFrame.new(822.1,310.5,33341.7)
        elseif Lv <= 1374 or _G.SelectMonster == "Arctic Warrior [Lv. 1350]" then
            Ms="Arctic Warrior" NameQuest="FrostQuest" QuestLv=1 NameMon="Arctic Warrior"
            CFrameQ=CFrame.new(5668.9,28.5,-6483.4) CFrameMon=CFrame.new(5800.0,28.5,-6500.0)
        elseif Lv <= 1424 or _G.SelectMonster == "Snow Lurker [Lv. 1375]" then
            Ms="Snow Lurker" NameQuest="FrostQuest" QuestLv=2 NameMon="Snow Lurker"
            CFrameQ=CFrame.new(5668.9,28.5,-6483.4) CFrameMon=CFrame.new(5900.0,28.5,-6700.0)
        elseif Lv <= 1449 or _G.SelectMonster == "Sea Soldier [Lv. 1425]" then
            Ms="Sea Soldier" NameQuest="ForgottenQuest" QuestLv=1 NameMon="Sea Soldier"
            CFrameQ=CFrame.new(-3054.0,237.2,-10145.0) CFrameMon=CFrame.new(-3190.0,237.0,-10400.0)
        elseif Lv >= 1450 or _G.SelectMonster == "Water Fighter [Lv. 1450]" then
            Ms="Water Fighter" NameQuest="ForgottenQuest" QuestLv=2 NameMon="Water Fighter"
            CFrameQ=CFrame.new(-3054.0,237.2,-10145.0) CFrameMon=CFrame.new(-3385.0,239.0,-10542.0)
        end
    end
    if Third_Sea then
        if Lv <= 1524 or _G.SelectMonster == "Pirate Millionaire [Lv. 1500]" then
            Ms="Pirate Millionaire" NameQuest="PiratePortQuest" QuestLv=1 NameMon="Pirate Millionaire"
            CFrameQ=CFrame.new(-289.8,43.8,5579.9) CFrameMon=CFrame.new(-471.0,74.0,5904.0)
        elseif Lv <= 1549 or _G.SelectMonster == "Pistol Billionaire [Lv. 1525]" then
            Ms="Pistol Billionaire" NameQuest="PiratePortQuest" QuestLv=2 NameMon="Pistol Billionaire"
            CFrameQ=CFrame.new(-289.8,43.8,5579.9) CFrameMon=CFrame.new(-469.0,74.0,5904.0)
        elseif Lv <= 1574 or _G.SelectMonster == "Dragon Crew Warrior [Lv. 1575]" then
            Ms="Dragon Crew Warrior" NameQuest="VenomCrewQuest" QuestLv=1 NameMon="Dragon Crew Warrior"
            CFrameQ=CFrame.new(5214.3,1003.5,759.5) CFrameMon=CFrame.new(6461.0,383.0,60.0)
        elseif Lv <= 1624 or _G.SelectMonster == "Dragon Crew Archer [Lv. 1600]" then
            Ms="Dragon Crew Archer" NameQuest="VenomCrewQuest" QuestLv=2 NameMon="Dragon Crew Archer"
            CFrameQ=CFrame.new(5214.3,1003.5,759.5) CFrameMon=CFrame.new(6594.0,383.0,139.0)
        elseif Lv <= 1649 or _G.SelectMonster == "Hydra Enforcer [Lv. 1625]" then
            Ms="Hydra Enforcer" NameQuest="VenomCrewQuest" QuestLv=3 NameMon="Hydra Enforcer"
            CFrameQ=CFrame.new(5214.3,1003.5,759.5) CFrameMon=CFrame.new(5710.0,1022.0,428.0)
        elseif Lv <= 1699 or _G.SelectMonster == "Venomous Assailant [Lv. 1650]" then
            Ms="Venomous Assailant" NameQuest="VenomCrewQuest" QuestLv=4 NameMon="Venomous Assailant"
            CFrameQ=CFrame.new(5214.3,1003.5,759.5) CFrameMon=CFrame.new(5545.0,1022.0,282.0)
        elseif Lv <= 1724 or _G.SelectMonster == "Marine Commodore [Lv. 1700]" then
            Ms="Marine Commodore" NameQuest="MarineTreeIsland" QuestLv=1 NameMon="Marine Commodore"
            CFrameQ=CFrame.new(2179.3,28.7,-6740.0) CFrameMon=CFrame.new(2298.0,432.5,-7144.5)
        elseif Lv <= 1774 or _G.SelectMonster == "Marine Rear Admiral [Lv. 1725]" then
            Ms="Marine Rear Admiral" NameQuest="MarineTreeIsland" QuestLv=2 NameMon="Marine Rear Admiral"
            CFrameQ=CFrame.new(2179.3,28.7,-6740.0) CFrameMon=CFrame.new(2764.2,432.5,-7144.5)
        elseif Lv <= 1799 or _G.SelectMonster == "Fishman Raider [Lv. 1775]" then
            Ms="Fishman Raider" NameQuest="TurtleQuestA" QuestLv=1 NameMon="Fishman Raider"
            CFrameQ=CFrame.new(-10812.4,332.4,-8665.4) CFrameMon=CFrame.new(-10993.0,332.0,-8940.0)
        elseif Lv <= 1824 or _G.SelectMonster == "Fishman Captain [Lv. 1800]" then
            Ms="Fishman Captain" NameQuest="TurtleQuestA" QuestLv=2 NameMon="Fishman Captain"
            CFrameQ=CFrame.new(-10812.4,332.4,-8665.4) CFrameMon=CFrame.new(-10856.0,332.0,-9300.0)
        elseif Lv <= 1849 or _G.SelectMonster == "Forest Pirate [Lv. 1825]" then
            Ms="Forest Pirate" NameQuest="DeepForestIsland" QuestLv=1 NameMon="Forest Pirate"
            CFrameQ=CFrame.new(-13232.7,332.4,-7626.0) CFrameMon=CFrame.new(-11975.8,331.8,-10620.0)
        elseif Lv <= 1899 or _G.SelectMonster == "Mythological Pirate [Lv. 1850]" then
            Ms="Mythological Pirate" NameQuest="DeepForestIsland" QuestLv=2 NameMon="Mythological Pirate"
            CFrameQ=CFrame.new(-13232.7,332.4,-7626.0) CFrameMon=CFrame.new(-13545.0,470.0,-6917.0)
        elseif Lv <= 1924 or _G.SelectMonster == "Jungle Pirate [Lv. 1900]" then
            Ms="Jungle Pirate" NameQuest="DeepForestIsland2" QuestLv=1 NameMon="Jungle Pirate"
            CFrameQ=CFrame.new(-12682.1,390.9,-9902.1) CFrameMon=CFrame.new(-12107.0,332.0,-10549.0)
        elseif Lv <= 1974 or _G.SelectMonster == "Musketeer Pirate [Lv. 1925]" then
            Ms="Musketeer Pirate" NameQuest="DeepForestIsland2" QuestLv=2 NameMon="Musketeer Pirate"
            CFrameQ=CFrame.new(-12682.1,390.9,-9902.1) CFrameMon=CFrame.new(-11832.0,332.0,-10440.0)
        elseif Lv <= 1999 or _G.SelectMonster == "Reborn Skeleton [Lv. 1975]" then
            Ms="Reborn Skeleton" NameQuest="GraveyardIslandQuest" QuestLv=1 NameMon="Reborn Skeleton"
            CFrameQ=CFrame.new(-9451.4,142.2,5553.6) CFrameMon=CFrame.new(-9508.6,142.1,5737.4)
        elseif Lv <= 2024 or _G.SelectMonster == "Living Zombie [Lv. 2000]" then
            Ms="Living Zombie" NameQuest="GraveyardIslandQuest" QuestLv=2 NameMon="Living Zombie"
            CFrameQ=CFrame.new(-9451.4,142.2,5553.6) CFrameMon=CFrame.new(-9308.0,142.1,5870.0)
        elseif Lv <= 2049 or _G.SelectMonster == "Demonic Soul [Lv. 2025]" then
            Ms="Demonic Soul" NameQuest="GraveyardIslandQuest" QuestLv=3 NameMon="Demonic Soul"
            CFrameQ=CFrame.new(-9451.4,142.2,5553.6) CFrameMon=CFrame.new(-9507.0,172.0,6158.0)
        elseif Lv <= 2074 or _G.SelectMonster == "Posessed Mummy [Lv. 2050]" then
            Ms="Posessed Mummy" NameQuest="GraveyardIslandQuest" QuestLv=4 NameMon="Posessed Mummy"
            CFrameQ=CFrame.new(-9451.4,142.2,5553.6) CFrameMon=CFrame.new(-9320.0,142.1,6300.0)
        elseif Lv <= 2099 or _G.SelectMonster == "Peanut Scout [Lv. 2075]" then
            Ms="Peanut Scout" NameQuest="NutsIslandQuest" QuestLv=1 NameMon="Peanut Scout"
            CFrameQ=CFrame.new(-2105.5,37.2,-10195.5) CFrameMon=CFrame.new(-2000.0,122.5,-10200.0)
        elseif Lv <= 2124 or _G.SelectMonster == "Peanut President [Lv. 2100]" then
            Ms="Peanut President" NameQuest="NutsIslandQuest" QuestLv=2 NameMon="Peanut President"
            CFrameQ=CFrame.new(-2105.5,37.2,-10195.5) CFrameMon=CFrame.new(-2150.6,122.5,-10359.0)
        elseif Lv <= 2149 or _G.SelectMonster == "Ice Cream Chef [Lv. 2125]" then
            Ms="Ice Cream Chef" NameQuest="IceCreamIslandQuest" QuestLv=1 NameMon="Ice Cream Chef"
            CFrameQ=CFrame.new(-819.4,64.9,-10967.3) CFrameMon=CFrame.new(-789.9,209.4,-11009.9)
        elseif Lv <= 2199 or _G.SelectMonster == "Ice Cream Commander [Lv. 2150]" then
            Ms="Ice Cream Commander" NameQuest="IceCreamIslandQuest" QuestLv=2 NameMon="Ice Cream Commander"
            CFrameQ=CFrame.new(-819.4,64.9,-10967.3) CFrameMon=CFrame.new(-789.9,209.4,-11009.9)
        elseif Lv <= 2224 or _G.SelectMonster == "Cookie Crafter [Lv. 2200]" then
            Ms="Cookie Crafter" NameQuest="CakeQuest1" QuestLv=1 NameMon="Cookie Crafter"
            CFrameQ=CFrame.new(-2022.3,36.9,-12031.0) CFrameMon=CFrame.new(-2321.7,36.7,-12216.8)
        elseif Lv <= 2249 or _G.SelectMonster == "Cake Guard [Lv. 2225]" then
            Ms="Cake Guard" NameQuest="CakeQuest1" QuestLv=2 NameMon="Cake Guard"
            CFrameQ=CFrame.new(-2022.3,36.9,-12031.0) CFrameMon=CFrame.new(-1418.1,36.7,-12255.7)
        elseif Lv <= 2274 or _G.SelectMonster == "Baking Staff [Lv. 2250]" then
            Ms="Baking Staff" NameQuest="CakeQuest2" QuestLv=1 NameMon="Baking Staff"
            CFrameQ=CFrame.new(-1928.3,37.7,-12840.6) CFrameMon=CFrame.new(-1980.4,36.7,-12983.8)
        elseif Lv <= 2299 or _G.SelectMonster == "Head Baker [Lv. 2275]" then
            Ms="Head Baker" NameQuest="CakeQuest2" QuestLv=2 NameMon="Head Baker"
            CFrameQ=CFrame.new(-1928.3,37.7,-12840.6) CFrameMon=CFrame.new(-2251.6,52.3,-13033.4)
        elseif Lv <= 2324 or _G.SelectMonster == "Cocoa Warrior [Lv. 2300]" then
            Ms="Cocoa Warrior" NameQuest="ChocQuest1" QuestLv=1 NameMon="Cocoa Warrior"
            CFrameQ=CFrame.new(231.8,23.9,-12200.3) CFrameMon=CFrame.new(168.0,26.2,-12238.9)
        elseif Lv <= 2349 or _G.SelectMonster == "Chocolate Bar Battler [Lv. 2325]" then
            Ms="Chocolate Bar Battler" NameQuest="ChocQuest1" QuestLv=2 NameMon="Chocolate Bar Battler"
            CFrameQ=CFrame.new(231.8,23.9,-12200.3) CFrameMon=CFrame.new(701.3,25.6,-12708.2)
        elseif Lv <= 2374 or _G.SelectMonster == "Sweet Thief [Lv. 2350]" then
            Ms="Sweet Thief" NameQuest="ChocQuest2" QuestLv=1 NameMon="Sweet Thief"
            CFrameQ=CFrame.new(151.2,23.9,-12774.6) CFrameMon=CFrame.new(-140.3,25.6,-12652.3)
        elseif Lv <= 2399 or _G.SelectMonster == "Candy Rebel [Lv. 2375]" then
            Ms="Candy Rebel" NameQuest="ChocQuest2" QuestLv=2 NameMon="Candy Rebel"
            CFrameQ=CFrame.new(151.2,23.9,-12774.6) CFrameMon=CFrame.new(47.9,25.6,-13029.2)
        elseif Lv <= 2424 or _G.SelectMonster == "Candy Pirate [Lv. 2400]" then
            Ms="Candy Pirate" NameQuest="CandyQuest1" QuestLv=1 NameMon="Candy Pirate"
            CFrameQ=CFrame.new(-1149.3,13.6,-14445.6) CFrameMon=CFrame.new(-1437.6,17.1,-14385.7)
        elseif Lv <= 2449 or _G.SelectMonster == "Snow Demon [Lv. 2425]" then
            Ms="Snow Demon" NameQuest="CandyQuest1" QuestLv=2 NameMon="Snow Demon"
            CFrameQ=CFrame.new(-1149.3,13.6,-14445.6) CFrameMon=CFrame.new(-916.2,17.1,-14638.8)
        elseif Lv <= 2474 or _G.SelectMonster == "Isle Outlaw [Lv. 2450]" then
            Ms="Isle Outlaw" NameQuest="TikiQuest1" QuestLv=1 NameMon="Isle Outlaw"
            CFrameQ=CFrame.new(-16548.8,55.6,-172.8) CFrameMon=CFrame.new(-16122.4,10.6,-257.4)
        elseif Lv <= 2499 or _G.SelectMonster == "Island Boy [Lv. 2475]" then
            Ms="Island Boy" NameQuest="TikiQuest1" QuestLv=2 NameMon="Island Boy"
            CFrameQ=CFrame.new(-16548.8,55.6,-172.8) CFrameMon=CFrame.new(-16736.2,20.5,-131.7)
        elseif Lv <= 2524 or _G.SelectMonster == "Sun-kissed Warrior [Lv. 2500]" then
            Ms="Sun-kissed Warrior" NameQuest="TikiQuest2" QuestLv=1 NameMon="Sun-kissed Warrior"
            CFrameQ=CFrame.new(-16541.0,54.8,1051.5) CFrameMon=CFrame.new(-16413.5,54.6,1054.4)
        elseif Lv <= 2549 or _G.SelectMonster == "Isle Champion [Lv. 2525]" then
            Ms="Isle Champion" NameQuest="TikiQuest2" QuestLv=2 NameMon="Isle Champion"
            CFrameQ=CFrame.new(-16541.0,54.8,1051.5) CFrameMon=CFrame.new(-16787.3,20.6,992.1)
        elseif Lv <= 2574 or _G.SelectMonster == "Serpent Hunter [Lv. 2550]" then
            Ms="Serpent Hunter" NameQuest="TikiQuest3" QuestLv=1 NameMon="Serpent Hunter"
            CFrameQ=CFrame.new(-16665.2,104.6,1579.7) CFrameMon=CFrame.new(-16654.8,105.3,1579.7)
        elseif Lv <= 2599 or _G.SelectMonster == "Skull Slayer [Lv. 2575]" then
            Ms="Skull Slayer" NameQuest="TikiQuest3" QuestLv=2 NameMon="Skull Slayer"
            CFrameQ=CFrame.new(-16665.2,104.6,1579.7) CFrameMon=CFrame.new(-16654.8,105.3,1579.7)
        elseif Lv <= 2624 or _G.SelectMonster == "Reef Raider [Lv. 2600]" then
            Ms="Reef Raider" NameQuest="SubmergedQuest1" QuestLv=1 NameMon="Reef Raider"
            CFrameQ=CFrame.new(-2042.5,-800.3,5210.7) CFrameMon=CFrame.new(-1980.0,-800.0,5500.0)
        elseif Lv <= 2649 or _G.SelectMonster == "Sea Desperado [Lv. 2625]" then
            Ms="Sea Desperado" NameQuest="SubmergedQuest1" QuestLv=2 NameMon="Sea Desperado"
            CFrameQ=CFrame.new(-2042.5,-800.3,5210.7) CFrameMon=CFrame.new(-2300.0,-800.0,5600.0)
        elseif Lv <= 2674 or _G.SelectMonster == "Coral Warrior [Lv. 2650]" then
            Ms="Coral Warrior" NameQuest="SubmergedQuest2" QuestLv=1 NameMon="Coral Warrior"
            CFrameQ=CFrame.new(-2450.0,-800.0,5800.0) CFrameMon=CFrame.new(-2600.0,-800.0,5900.0)
        elseif Lv <= 2699 or _G.SelectMonster == "Tide Lurker [Lv. 2675]" then
            Ms="Tide Lurker" NameQuest="SubmergedQuest2" QuestLv=2 NameMon="Tide Lurker"
            CFrameQ=CFrame.new(-2450.0,-800.0,5800.0) CFrameMon=CFrame.new(-2750.0,-800.0,6000.0)
        elseif Lv <= 2749 or _G.SelectMonster == "Deep Sea Knight [Lv. 2700]" then
            Ms="Deep Sea Knight" NameQuest="SubmergedQuest3" QuestLv=1 NameMon="Deep Sea Knight"
            CFrameQ=CFrame.new(-2900.0,-800.0,6100.0) CFrameMon=CFrame.new(-3100.0,-800.0,6300.0)
        elseif Lv <= 2799 or _G.SelectMonster == "Submerged Marine [Lv. 2750]" then
            Ms="Submerged Marine" NameQuest="SubmergedQuest3" QuestLv=2 NameMon="Submerged Marine"
            CFrameQ=CFrame.new(-2900.0,-800.0,6100.0) CFrameMon=CFrame.new(-3300.0,-800.0,6500.0)
        elseif Lv >= 2800 or _G.SelectMonster == "Submerged Pirate [Lv. 2800]" then
            Ms="Submerged Pirate" NameQuest="SubmergedQuest4" QuestLv=1 NameMon="Submerged Pirate"
            CFrameQ=CFrame.new(-3500.0,-800.0,6700.0) CFrameMon=CFrame.new(-3700.0,-800.0,6900.0)
        end
    end
end

--====================================================================
-- 6. LOGICA DE PROGRESO AUTOMATICO (BANANA + QUANTUM):
--    - Sea 1: Combat hasta Lv 700 -> Ice Admiral -> Sea 2
--    - Sea 2: Combat hasta Lv 1200 -> 2 Raids -> Dragon Breath
--             -> Subir a Lv 1500 -> Bartilo + Trevor + Don Swan + rip_indra -> Sea 3
--    - Sea 3: Subir hasta Lv 2800
--====================================================================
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

    while IsActive() and mob.Parent and mob.Humanoid.Health > 0
          and (not requireQuestMon or HasQuestActive(requireQuestMon))
          and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid")
          and LocalPlayer.Character.Humanoid.Health > 0 do
        task.wait()
        local desiredStyle = (Second_Sea and HasTool("Dragon Breath")) and "Dragon Breath" or "Combat"
        EquipWeapon(desiredStyle)
        local curHrp = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if curHrp then
            curHrp.CFrame = hoverCF
            curHrp.AssemblyLinearVelocity = Vector3.zero
        end
        QuantumBringEnemies(mob, anchorCF)
        QuantumFastAttack(mob)
    end

    if bv and bv.Parent then
        bv:Destroy()
    end
end

local function HandleSea1ToSea2()
    SetStatus("Desbloqueando Sea 2 (Detective / Ice Admiral)...")
    local progress = CommF_:InvokeServer("DressrosaQuestProgress")
    if not progress then return end
    if not progress.UsedKey then
        if not HasTool("Key") then
            CommF_:InvokeServer("DressrosaQuestProgress", "Detective")
            task.wait(0.5)
        else
            EquipWeapon("Key")
            TweenTo(CFrame.new(1347.7, 37.4, -1325.1))
            task.wait(0.5)
        end
    elseif not progress.KilledIceBoss then
        local boss = Workspace.Enemies:FindFirstChild("Ice Admiral")
        if boss then
            KillTargetMob(boss)
        else
            TweenTo(CFrame.new(1347.7, 37.4, -1325.1))
        end
    else
        CommF_:InvokeServer("TravelDressrosa")
        task.wait(3)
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
    local raidBtn = Workspace.Map:FindFirstChild("CircleIsland")
        and Workspace.Map.CircleIsland:FindFirstChild("RaidSummon2")
        and Workspace.Map.CircleIsland.RaidSummon2.Button:FindFirstChild("Main")
    local timerVisible = LocalPlayer.PlayerGui.Main.TopHUDList.RaidTimer.Visible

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
        local qGui = LocalPlayer.PlayerGui.Main.Quest
        if qGui.Visible and string.find(qGui.Container.QuestTitle.Title.Text, "Swan Pirates") then
            local mob = Workspace.Enemies:FindFirstChild("Swan Pirate") or Workspace.Enemies:FindFirstChild("Swan Pirate [Lv. 775]")
            if mob then
                KillTargetMob(mob)
            else
                TweenTo(CFrame.new(932, 121, 1236))
            end
        else
            TweenTo(CFrame.new(-456.28, 73.02, 299.89))
            CommF_:InvokeServer("StartQuest", "BartiloQuest", 1)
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
            SetStatus("Esperando fruta $1M+ para Trevor (farmeando)...")
            return false
        end
        TweenTo(CFrame.new(-339.79, 331.86, 643.83))
        LocalPlayer.Character.Humanoid:EquipTool(fruitForTrevor)
        task.wait(0.2)
        CommF_:InvokeServer("TalkTrevor", "1")
        CommF_:InvokeServer("TalkTrevor", "2")
        CommF_:InvokeServer("TalkTrevor", "3")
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
        local mainGui = LocalPlayer.PlayerGui:FindFirstChild("Main")
        local qGui = mainGui and mainGui:FindFirstChild("Quest")
        if qGui and qGui.Visible then
            pcall(function() CommF_:InvokeServer("AbandonQuest") end)
            task.wait(0.2)
        end

        SetStatus("Tomando mision: " .. tostring(NameQuest) .. "...")
        TweenTo(CFrameQ)
        pcall(function() CommF_:InvokeServer("SetSpawnPoint") end)
        CommF_:InvokeServer("StartQuest", NameQuest, QuestLv)

        for _ = 1, 10 do
            if HasQuestActive(NameMon) then break end
            task.wait(0.1)
        end
        if not HasQuestActive(NameMon) then
            CommF_:InvokeServer("StartQuest", NameQuest, QuestLv)
            task.wait(0.3)
            if not HasQuestActive(NameMon) then
                SetStatus("No se pudo tomar mision: " .. tostring(NameQuest))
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
        KillTargetMob(found, NameMon)
    else
        TweenTo(CFrameMon)
    end
end

-- BUCLE PRINCIPAL SIN BOTONES
task.spawn(function()
    while IsActive() and task.wait(0.1) do
        local ok, err = pcall(function()
            DetectSea()
            local lv    = LocalPlayer.Data.Level.Value
            local frags = LocalPlayer.Data.Fragments.Value

            if First_Sea then
                if lv >= 700 then
                    HandleSea1ToSea2()
                else
                    FarmCurrentQuest()
                end
            elseif Second_Sea then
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
