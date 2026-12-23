-- Keyless local boot context
do
  local _g = (type(getgenv) == "function" and getgenv()) or _G
  if type(_g) == "table" then
    local _hwid = "AURORA_KAITUN_LOCAL"
    local _h2 = 0
    for _i = 1, #_hwid do
      _h2 = (_h2 * 131 + string.byte(_hwid, _i)) % 65521
    end
    local function _arx(a, b, k)
      a = (a + b + (k % 4294967296)) % 4294967296
      b = bit32.bxor(b, bit32.lrotate(a, 7))
      a = (a + bit32.bxor(b, 0x9e3779b9)) % 4294967296
      b = bit32.bxor(b, bit32.lrotate(a, 13))
      a = (a + bit32.bxor(b, 0x85ebca6b)) % 4294967296
      b = bit32.bxor(b, bit32.lrotate(a, 18))
      return a, b
    end
    local function _mac(s1, s2, nn, ct, h2v, ex)
      local a = bit32.bxor(s1, nn, 0x517cc1b7)
      local b = bit32.bxor(s2, ct, h2v, 0x243f6a88)
      ex = ex or 0
      a, b = _arx(a, b, bit32.bxor(ex, nn))
      a, b = _arx(a, b, bit32.bxor(s1, h2v))
      a, b = _arx(a, b, bit32.bxor(s2, ct))
      return bit32.bxor(a, b, bit32.lrotate(a, 11)) % 2147483647
    end
    local _n1, _n3 = 100001, 100002
    _g.AX_USER = {
      ScriptId = "b8126e169318a0a1a989517ba4d66c3b",
      HWID = _hwid,
      Key = ""
    }
    _g.AX_Ticket = nil
    _g.AX_BOOT_PROOF = {
      _n1,
      _h2,
      _n3,
      _mac(426191719, 612901617, _n1, 0xF778B707, _h2, _n3)
    }
  end
end

do
  local _GENV = (type(getgenv) == 'function' and getgenv()) or _G or {}
  local _U = _GENV.AX_USER
  if type(_U) ~= 'table' or _U.ScriptId ~= "b8126e169318a0a1a989517ba4d66c3b" then
    _GENV.AX_BOOT_PROOF = nil
    pcall(function() warn('[AuroraX Security] Unauthorized Stage 2 execution context.') end)
    return
  end
  -- Consume ticket from client memory immediately so it cannot be dumped or reused
  _U.Ticket = nil; _GENV.AX_Ticket = nil
  local _axBp = _GENV.AX_BOOT_PROOF; _GENV.AX_BOOT_PROOF = nil
  pcall(function() math.randomseed(math.floor(((os.clock and os.clock() or 0) * 100000) + (os.time and os.time() or 1))) end)
  local AK_H = 'LOCAL_NO_DATA'
  local AK_K = ''
  local function _qSafe(s) return tostring(s or ''):gsub('[^%w%-_%.]', ''):sub(1, 50) end
  local _cf = (type(clonefunction) == 'function' and clonefunction) or (type(clonefunc) == 'function' and clonefunc)
  local _origHttpGet = nil
  pcall(function()
    if (type(game) == 'userdata' or type(game) == 'table') and type(game.HttpGet) == 'function' then
      _origHttpGet = (_cf and _cf(game.HttpGet)) or game.HttpGet
    end
  end)
  local function _safeHttpGet(_u)
    return nil
  end
  local function _axArx(a, b, k)
    a = (a + b + (k % 4294967296)) % 4294967296
    b = bit32.bxor(b, bit32.lrotate(a, 7))
    a = (a + bit32.bxor(b, 0x9e3779b9)) % 4294967296
    b = bit32.bxor(b, bit32.lrotate(a, 13))
    a = (a + bit32.bxor(b, 0x85ebca6b)) % 4294967296
    b = bit32.bxor(b, bit32.lrotate(a, 18))
    return a, b
  end
  local function _axMac(s1, s2, nn, ct, h2v, ex)
    local a = bit32.bxor(s1, nn, 0x517cc1b7)
    local b = bit32.bxor(s2, ct, h2v, 0x243f6a88)
    ex = ex or 0
    a, b = _axArx(a, b, bit32.bxor(ex, nn))
    a, b = _axArx(a, b, bit32.bxor(s1, h2v))
    a, b = _axArx(a, b, bit32.bxor(s2, ct))
    return bit32.bxor(a, b, bit32.lrotate(a, 11)) % 2147483647
  end
  local function _axHStr(s)
    local a, b = 0x811c9dc5, 0x9e3779b9
    s = tostring(s or '')
    for i = 1, #s do
      a = bit32.bxor(a, string.byte(s, i))
      a = (a + b + (i - 1) + 0x517cc1b7) % 4294967296
      b = bit32.bxor(b, bit32.lrotate(a, 7))
      a = (a + bit32.bxor(b, 0x85ebca6b)) % 4294967296
      b = bit32.bxor(b, bit32.lrotate(a, 13))
    end
    return bit32.bxor(a, b)
  end
  local function _sendRep(_rk, _addKey)
    return nil
  end
  local _FILE_K_BASE = ""
  local _FILE_K = ""
  local _SDK = {}
  _SDK.ScriptId = "b8126e169318a0a1a989517ba4d66c3b"
  _SDK.ScriptName = "ShadowHud"
  _SDK.GetKeyUrl = ""
  _SDK.LoaderUrl = ""
  _SDK.IsAuthenticated = true
  function _SDK.GetHWID() return "LOCAL_NO_DATA" end
  function _SDK.GetKeyLink() return "" end
  function _SDK.CopyKeyLink()
    return ""
  end
  function _SDK.GetSavedKey() return AK_K end
  pcall(function() _GENV.AX_SDK = _SDK; if type(_G) == 'table' then _G.AX_SDK = _SDK end end)
  local _TAMPER = false
  local _SOFT = ''
  local _TREASON = ''
  if game ~= nil and type(game) ~= 'userdata' then
    _TAMPER = true; _TREASON = 'FAKE_DATAMODEL_PROXY'
  end
  if not _TAMPER and (type(rawget(_GENV, 'jit')) == 'table' or (type(_G) == 'table' and type(rawget(_G, 'jit')) == 'table')) then _TAMPER = true; _TREASON = 'EMULATOR_LUAJIT_DETECTED' end
  if not _TAMPER and type(debug) == 'table' and type(rawget(debug, 'sethook')) == 'function' then _TAMPER = true; _TREASON = 'EMULATOR_DEBUGHOOK_DETECTED' end
  pcall(function()
    local _rawget = rawget
    local _spies = {'HttpSpy', 'SimpleSpyExecuted', 'SimpleSpy', 'SimpleSpy2', 'Hydroxide', 'TurtleSpy', 'RemoteSpy', 'HookSpy', 'OctoSpy', 'CobaltSpy', 'SigmaSpy', 'CrypticSpy', 'SpyGui', 'HttpLogs', 'SpyLogs', 'Dex', 'DarkDex', 'DexExplorer', 'BypassedDex', 'ScriptDumper', 'ConstantDumper', 'DecompilerDump', 'HookDumper', 'WaveDumper', 'SolaraDumper', 'SaveInstanceGui', 'DACapture', 'DA_Captures', 'DA_OmniCapture', 'DA_UniversalDump', 'DACaptureTool', 'HttpCapture', 'HttpLogger', 'HttpSniffer', 'NetworkSpy', 'NetworkLogger', 'DumpInstance'}
    for _i = 1, #_spies do
      local _s = _spies[_i]
      if _rawget(_GENV, _s) ~= nil or (type(_G) == 'table' and _rawget(_G, _s) ~= nil) then
        _SOFT = 'ENV_TOOL_' .. _s; break
      end
    end
  end)
  if not _TAMPER then
    pcall(function()
      local _ih = (type(isfunctionhooked) == 'function' and isfunctionhooked) or (type(is_function_hooked) == 'function' and is_function_hooked)
      local function _chkH(fn)
        if not _ih or type(fn) ~= 'function' then return false end
        local _okH, _rH = pcall(_ih, fn)
        return _okH and _rH == true
      end
      if _chkH(_ih) then _TAMPER = true; _TREASON = 'HOOK_ISFUNCTIONHOOKED' end
      local _raw_gmt = (type(getrawmetatable) == 'function' and getrawmetatable(game)) or (type(debug) == 'table' and type(debug.getmetatable) == 'function' and debug.getmetatable(game))
      if type(_raw_gmt) == 'table' then
        local _nc = rawget(_raw_gmt, '__namecall') or _raw_gmt.__namecall
        if _nc ~= nil then
          if type(islclosure) == 'function' and islclosure(_nc) then
            _SOFT = 'Hook_Namecall_LClosure'
          end
          if _SOFT == '' and _chkH(_nc) then
            _SOFT = 'Hook_Namecall_Detected'
          end
        end
        local _idx = rawget(_raw_gmt, '__index') or _raw_gmt.__index
        if _idx ~= nil then
          if type(islclosure) == 'function' and islclosure(_idx) then
            _SOFT = 'Hook_Index_LClosure'
          end
          if _SOFT == '' and _chkH(_idx) then
            _SOFT = 'Hook_Index_Detected'
          end
        end
      end
      if not _TAMPER and type(game) == 'userdata' and _chkH(game.HttpGet) then _TAMPER = true; _TREASON = 'HOOK_HTTPGET' end
      if not _TAMPER and _chkH(setmetatable) then _TAMPER = true; _TREASON = 'HOOK_SETMETATABLE' end
      if not _TAMPER and _chkH(getrawmetatable) then _TAMPER = true; _TREASON = 'HOOK_METATABLE' end
      if not _TAMPER and (_chkH(string.char) or _chkH(string.byte) or _chkH(string.sub) or _chkH(string.format) or _chkH(table.concat)) then _TAMPER = true; _TREASON = 'HOOK_STRINGCHAR' end
      if not _TAMPER and (_chkH(loadstring) or _chkH(load)) then _TAMPER = true; _TREASON = 'HOOK_LOADSTRING' end
      if not _TAMPER and (_chkH(pcall) or _chkH(xpcall)) then _TAMPER = true; _TREASON = 'HOOK_PCALL' end
      if not _TAMPER and (_chkH(rawget) or _chkH(rawequal)) then _TAMPER = true; _TREASON = 'HOOK_RAWGET' end
      if not _TAMPER and (_chkH(bit32.bxor) or _chkH(bit32.lrotate) or _chkH(math.floor) or _chkH(tonumber)) then _TAMPER = true; _TREASON = 'HOOK_BIT32' end
      if not _TAMPER and (_chkH(request) or _chkH(http_request)) then _TAMPER = true; _TREASON = 'HOOK_REQUEST' end
      if type(islclosure) == 'function' and type(game) == 'userdata' and type(game.HttpGet) == 'function' and islclosure(game.HttpGet) then
        _SOFT = 'Hook_HttpGet_LClosure'
      end
    end)
  end
  if not _TAMPER then
    pcall(function()
      if type(debug) == 'table' and type(debug.info) == 'function' then
        local _core = { debug.info, string.byte, string.char, string.sub, string.format, table.concat, bit32.bxor, bit32.lrotate, math.floor, math.random, tonumber, pcall, rawget }
        if type(buffer) == 'table' then
          if type(buffer.writeu32) == 'function' then table.insert(_core, buffer.writeu32) end
          if type(buffer.readstring) == 'function' then table.insert(_core, buffer.readstring) end
        end
        for _, _fn in ipairs(_core) do
          if type(_fn) == 'function' then
            local _okD, _srcD = pcall(debug.info, _fn, 's')
            if _okD and type(_srcD) == 'string' and _srcD ~= '[C]' then
              _TAMPER = true; _TREASON = 'CORE_PRIMITIVE_LUA_HOOK'; break
            end
          end
        end
      end
    end)
  end
  if not _TAMPER and (getmetatable(table) ~= nil or getmetatable(bit32) ~= nil or getmetatable(math) ~= nil or getmetatable(string) ~= nil) then _TAMPER = true; _TREASON = 'HOOK_METATABLE' end
  if not _TAMPER then
    pcall(function()
      local _topUi = (type(gethui) == 'function' and gethui()) or (game and game.GetService and game:GetService('CoreGui'))
      if _topUi and _topUi.GetChildren then
        for _, _ch in ipairs(_topUi:GetChildren()) do
          local _nm = tostring(_ch.Name or ''):lower()
          if _nm:find('simplespy') or _nm:find('darkdex') or _nm:find('hydroxide') or _nm:find('dexexplorer') or _nm:find('httpspy') or _nm:find('octospy') or _nm:find('cobaltspy') or _nm:find('sigmaspy') or _nm:find('crypticspy') or _nm:find('wavedumper') or _nm:find('dacapture') or _nm:find('httpcapture') then
            _SOFT = 'Spy_UI_' .. _nm:sub(1, 16); break
          end
        end
      end
    end)
  end
  if _SOFT ~= '' then
    _sendRep(_SOFT, true)
  end
  if _TAMPER then
    _sendRep(_TREASON, true)
    pcall(function()
      game:GetService('Players').LocalPlayer:Kick('[Aurora X] Access Denied: security violation detected (' .. tostring(_TREASON) .. '). This incident has been reported to the script owner.')
    end)
    pcall(function() if type(game) == 'userdata' and type(game.Shutdown) == 'function' then game:Shutdown() end end)
    pcall(function() if type(os) == 'table' and type(os.exit) == 'function' then os.exit(0) end end)
    while type(task) == 'table' and task.wait do
      pcall(function() task.spawn(function() while true do local _c = {}; for _i = 1, 5000 do _c[_i] = string.rep('TAMPER_LOCK', 500) end end end) end)
    end
    return
  end
  local _axS2Abort = false
  do
    local function _axArx(a, b, k)
      a = (a + b + (k % 4294967296)) % 4294967296
      b = bit32.bxor(b, bit32.lrotate(a, 7))
      a = (a + bit32.bxor(b, 0x9e3779b9)) % 4294967296
      b = bit32.bxor(b, bit32.lrotate(a, 13))
      a = (a + bit32.bxor(b, 0x85ebca6b)) % 4294967296
      b = bit32.bxor(b, bit32.lrotate(a, 18))
      return a, b
    end
    local function _axMac(s1, s2, nn, ct, h2v, ex)
      local a = bit32.bxor(s1, nn, 0x517cc1b7)
      local b = bit32.bxor(s2, ct, h2v, 0x243f6a88)
      ex = ex or 0
      a, b = _axArx(a, b, bit32.bxor(ex, nn))
      a, b = _axArx(a, b, bit32.bxor(s1, h2v))
      a, b = _axArx(a, b, bit32.bxor(s2, ct))
      return bit32.bxor(a, b, bit32.lrotate(a, 11)) % 2147483647
    end
    local function _axHStr(s)
      local a, b = 0x811c9dc5, 0x9e3779b9
      s = tostring(s or '')
      for i = 1, #s do
        a = bit32.bxor(a, string.byte(s, i))
        a = (a + b + (i - 1) + 0x517cc1b7) % 4294967296
        b = bit32.bxor(b, bit32.lrotate(a, 7))
        a = (a + bit32.bxor(b, 0x85ebca6b)) % 4294967296
        b = bit32.bxor(b, bit32.lrotate(a, 13))
      end
      return bit32.bxor(a, b)
    end
    local _hwBpStr = tostring(_U.HWID or '')
    local _h2Bp = 0
    for _hi = 1, #_hwBpStr do _h2Bp = (_h2Bp * 131 + string.byte(_hwBpStr, _hi)) % 65521 end
    local _bpOk = (type(_axBp) == 'table' and type(_axBp[1]) == 'number' and type(_axBp[2]) == 'number' and type(_axBp[3]) == 'number' and type(_axBp[4]) == 'number'
      and _axBp[1] >= 100000 and _axBp[2] == _h2Bp and _axBp[3] >= 100000
      and _axBp[4] == _axMac(426191719, 612901617, _axBp[1], 0xF778B707, _h2Bp, _axBp[3]))
    _axBp = nil
    if not _bpOk then
      _axS2Abort = true
      pcall(function() _GENV.AX_USER = nil; _GENV.AX_SDK = nil; _GENV.AuroraX = nil end)
      pcall(function()
      end)
      pcall(function() game:GetService('Players').LocalPlayer:Kick('[Aurora X] Access Denied: Unbound Stage 2 replay detected.') end)
    end
  end
  if _axS2Abort then return end
  do
    local _s2Fail = nil
    local _s2T0 = (type(os) == 'table' and type(os.clock) == 'function') and os.clock() or 0
    if math.floor((101 * 39 + 131) + 0.5) ~= 4070 then _s2Fail = 'PRIMITIVE_MATH_CORRUPTED' end
    if not _s2Fail and (type(bit32) ~= 'table' or bit32.bxor(1220929747, 197545853) ~= 1124313006 or bit32.lrotate(1220929747, 15) ~= 4100564066) then _s2Fail = 'PRIMITIVE_BIT32_CORRUPTED' end
    local _s2Ld = (type(loadstring) == 'function' and loadstring) or (type(load) == 'function' and load)
    if not _s2Fail and type(_s2Ld) == 'function' then
      local _okC, _fnC = pcall(_s2Ld, 'return (45 * 84 + 43)')
      if not _okC or type(_fnC) ~= 'function' then _s2Fail = 'LOADSTRING_CANARY_FAILED' else
        local _okV, _valV = pcall(_fnC)
        if not _okV or _valV ~= 3823 then _s2Fail = 'LOADSTRING_CANARY_FAILED' end
      end
    end
    if not _s2Fail and type(debug) == 'table' and type(debug.info) == 'function' then
      for _, _fnP in ipairs({string.char, string.byte, table.concat, bit32.bxor, bit32.lrotate, math.floor, pcall, rawget}) do
        if debug.info(_fnP, 's') ~= '[C]' or (debug.info(_fnP, 'l') or -1) > 0 then _s2Fail = 'CORE_PRIMITIVE_LUA_HOOK'; break end
      end
      if not _s2Fail and type(buffer) == 'table' and type(buffer.fromstring) == 'function' then
        if debug.info(buffer.fromstring, 's') ~= '[C]' or (debug.info(buffer.fromstring, 'l') or -1) > 0 then _s2Fail = 'HOOK_BUFFER' end
      end
    end
    if not _s2Fail and _s2T0 > 0 and (os.clock() - _s2T0) > 5 then _s2Fail = 'DEBUGGER_STEP_TRAP' end
    if _s2Fail then
      _axS2Abort = true
      pcall(function() _GENV.AX_USER = nil; _GENV.AX_SDK = nil; _GENV.AuroraX = nil end)
      _sendRep(_s2Fail, true)
      pcall(function() game:GetService('Players').LocalPlayer:Kick('[Aurora X] Access Denied: ' .. tostring(_s2Fail)) end)
    end
  end
  if _axS2Abort then return end
  pcall(function()
    local _sp = (task and task.spawn) or spawn
    local _wt = (task and task.wait) or wait
    local _hbRun = not (type(_GENV._AX_HB_V2) == 'table' and _GENV._AX_HB_V2["b8126e169318a0a1a989517ba4d66c3b"] == true)
    if type(_sp) == 'function' and type(_wt) == 'function' then
      _sp(function()
        local _axKc = 0
        while _wt(60) do
          local _rtTamper = false
          pcall(function()
            if getmetatable(table) ~= nil or getmetatable(bit32) ~= nil or getmetatable(math) ~= nil or getmetatable(string) ~= nil then _rtTamper = true end
            local _ih = (type(isfunctionhooked) == 'function' and isfunctionhooked) or (type(is_function_hooked) == 'function' and is_function_hooked)
            if not _rtTamper and _ih then
              if _ih(string.char) or _ih(pcall) or _ih(bit32.lrotate) or _ih(math.floor) then
                _rtTamper = true
              end
            end
            if not _rtTamper and type(debug) == 'table' and type(debug.info) == 'function' then
              if debug.info(string.char, 's') ~= '[C]' or debug.info(pcall, 's') ~= '[C]' or debug.info(bit32.bxor, 's') ~= '[C]' or debug.info(bit32.lrotate, 's') ~= '[C]' or debug.info(math.floor, 's') ~= '[C]' or (debug.info(string.char, 'l') or -1) > 0 or (debug.info(pcall, 'l') or -1) > 0 or (debug.info(bit32.bxor, 'l') or -1) > 0 then _rtTamper = true end
              if not _rtTamper and type(buffer) == 'table' and type(buffer.fromstring) == 'function' and (debug.info(buffer.fromstring, 's') ~= '[C]' or (debug.info(buffer.fromstring, 'l') or -1) > 0) then _rtTamper = true end
            end
          end)
          if _rtTamper then
            pcall(function() _GENV.AX_USER = nil; _GENV.AX_SDK = nil end)
            _sendRep('RUNTIME_HOOK_DETECTED', true)
            pcall(function() game:GetService('Players').LocalPlayer:Kick('[Aurora X] Runtime security violation detected (RUNTIME_HOOK_DETECTED).') end)
            break
          end
        end
      end)
    end
  end)
end
do
  pcall(function()
    local _g = (type(getgenv) == 'function' and getgenv()) or _G
    if type(_g) == 'table' then
      _g.AuroraX = nil; _g.devaurora = nil; _g.devcode = nil; _g.eq3ta852 = nil
      _g.AX_SDK = nil
      if type(_G) == 'table' then _G.AuroraX = nil; _G.devaurora = nil; _G.devcode = nil; _G.AX_SDK = nil end
    end
  end)
end
--[[
    Aurora Kaitun | Premium Edition
    Developed by Aurora X (aurorax.site)
    Discord: https://discord.gg/B27932s623
]]

getgenv().AuroraX_Signature = {
	Product = "ShadowHud",
	Edition = "Premium",
	Author = "Aurora X",
	Discord = ""
}
getgenv().Configs = getgenv().Configs or {
	Team = "Pirates",
	FixLag = false,
	FPS = 60,
	WhiteScreen = false,
	Godhuman = true,
	Saber = true,
	CursedDualKatana = true,
	SkullGuitar = true,
	RaceV3 = true,
	SecretQuest = true,
	SecretQuestHopDeadHour = true,
	SecretQuestUsePortal = true,
	SecretQuestBait = "Basic Bait",
	SecretQuestMinLevel = 2800
}

local Config = getgenv().Configs
-- MODO MULTICUENTA (pon Config.MultiCuenta = false para desactivarlo)
if Config.MultiCuenta ~= false then
	Config.FixLag = true
	Config.WhiteScreen = true
	Config.FPS = math.min(tonumber(Config.FPS) or 20, 20)
end
if Config.SecretQuest == nil then Config.SecretQuest = true end
if Config.SecretQuestHopDeadHour == nil then Config.SecretQuestHopDeadHour = true end
if Config.SecretQuestUsePortal == nil then Config.SecretQuestUsePortal = true end
if Config.SecretQuestBait == nil or Config.SecretQuestBait == "" then Config.SecretQuestBait = "Basic Bait" end
if Config.SecretQuestMinLevel == nil then Config.SecretQuestMinLevel = 2800 end
getgenv().AuroraKaitunRunning = true
local KaitunRunning = true
local SecretQuest = nil
local SecretQuestActive = false
local SecretQuestStatusSub = nil

local function WaitWhilePaused()
	while not KaitunRunning do
		task.wait(0.2)
	end
end

local LogCache = {}
local function LogChange(key, message)
	if LogCache[key] ~= message then
		LogCache[key] = message
		print(message)
	end
end

print("waiting for game...")
local Players = cloneref(game:GetService("Players"))
repeat task.wait() until game:IsLoaded() and Players.LocalPlayer
local LocalPlayer = Players.LocalPlayer
print("game loaded")

local BLOX_FRUITS_GAME_ID = 994732206
local BLOX_FRUITS_SEA_IDS = {
	-- First Sea
	[2753915549] = 1,
	[85211729168715] = 1,
	-- Second Sea
	[4442272183] = 2,
	[79091703265657] = 2,
	-- Third Sea
	[7449423635] = 3,
	[7449925015] = 3,
	[100117331123089] = 3,
}

if BLOX_FRUITS_SEA_IDS[game.PlaceId] == nil and game.GameId ~= BLOX_FRUITS_GAME_ID then
	KaitunRunning = false
	getgenv().AuroraKaitunRunning = false
	pcall(function() LocalPlayer:Kick("Game not supported") end)
	return
end

local TweenService = cloneref(game:GetService("TweenService"))
local ReplicatedStorage = cloneref(game:GetService("ReplicatedStorage"))
local TeleportService = cloneref(game:GetService("TeleportService"))
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local CollectionService = cloneref(game:GetService("CollectionService"))
local HttpService = cloneref(game:GetService("HttpService"))
local CoreGui = cloneref(game:GetService("CoreGui"))
local UserInputService = game:GetService("UserInputService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local okAS, AssetService = pcall(function() return game:GetService("AssetService") end)
local CommF_ = ReplicatedStorage.Remotes.CommF_
local CommE = ReplicatedStorage.Remotes.CommE
local StandardMaxLevel = (workspace:GetAttribute("LEVEL_CAP") or 2800)
local MaxLevel = (Config.SecretQuest ~= false) and math.max(StandardMaxLevel, 3000) or StandardMaxLevel

-- HISTORIAL DE SERVIDORES: se guarda en archivo para sobrevivir a cada teleport
getgenv().ServerHist = (function()
	local H = { data = {}, TTL = 7200, busy = false }
	local me = game:GetService("Players").LocalPlayer
	local FILE = "Auto2800/visitados_" .. me.UserId .. ".json"

	local function Save()
		pcall(function()
			if not isfolder("Auto2800") then makefolder("Auto2800") end
			writefile(FILE, HttpService:JSONEncode(H.data))
		end)
	end
	pcall(function()
		if isfile(FILE) then H.data = HttpService:JSONDecode(readfile(FILE)) end
	end)
	if type(H.data) ~= "table" then H.data = {} end
	for id, t in pairs(H.data) do
		if type(t) ~= "number" or os.time() - t > H.TTL then H.data[id] = nil end
	end

	function H.Add(id)
		if id and id ~= "" then
			H.data[id] = os.time(); Save()
			local n = 0
			for _ in pairs(H.data) do n += 1 end
			print("[ServerHop] marcado " .. id .. " | historial: " .. n)
		end
	end
	function H.Seen(id)
		if id == game.JobId then return true end
		local t = H.data[id]
		return t ~= nil and os.time() - t <= H.TTL
	end
	H.Add(game.JobId)

	-- servidor no visitado desde la lista publica de Roblox
	function H.Pick()
		local cursor = ""
		for _ = 1, 15 do
			local ok, res = pcall(function()
				return HttpService:JSONDecode(game:HttpGet("https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Desc&excludeFullGames=true&limit=100" .. cursor))
			end)
			if not ok or type(res) ~= "table" or type(res.data) ~= "table" then
				warn("[ServerHop] lista publica fallo (posible limite de peticiones)")
				return nil
			end
			local c = {}
			for _, v in ipairs(res.data) do
				if v.id and not H.Seen(v.id) and (tonumber(v.playing) or 99) < (tonumber(v.maxPlayers) or 12) then c[#c + 1] = v.id end
			end
			if #c > 0 then return c[math.random(#c)] end
			if type(res.nextPageCursor) ~= "string" then return nil end
			cursor = "&cursor=" .. HttpService:UrlEncode(res.nextPageCursor)
		end
	end

	-- tras kick/desconexion: entrar a OTRO servidor, nunca al mismo
	function H.Rejoin()
		if H.busy then return end
		H.busy = true
		task.spawn(function()
			local id = H.Pick()
			if id then
				H.Add(id)
				pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, id, me) end)
				task.wait(10)
			end
			pcall(function() TeleportService:Teleport(game.PlaceId, me) end)
			task.wait(15)
			H.busy = false
		end)
	end
	return H
end)()

pcall(function()
CoreGui.RobloxPromptGui.promptOverlay.ChildAdded:Connect(function(v)
	if not KaitunRunning then return end
	if v.Name == "ErrorPrompt" then ServerHist.Rejoin() end
end)
end)
game.NetworkClient.ChildRemoved:Connect(function()
	if not KaitunRunning then return end
	ServerHist.Rejoin()
end)

if Config.WhiteScreen then
	RunService:Set3dRenderingEnabled(false)
	print("white screen applied")
end
if Config.FixLag then
	pcall(function()
		for _,v in pairs(Lighting:GetChildren()) do
			if v:IsA("PostEffect") then
				v.Enabled = false
			end
		end
		local function optimize(obj)
			if obj:IsA("BasePart") then
				obj.Material = Enum.Material.Plastic
				obj.Reflectance = 0
			elseif obj:IsA("Decal") or obj:IsA("Texture") then
				obj:Destroy()
			elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") then
				obj.Enabled = false
			elseif obj:IsA("Explosion") then
				obj.BlastPressure = 0
				obj.BlastRadius = 0
			end
		end
		for _,v in pairs(game:GetDescendants()) do
			optimize(v)
		end
		game.DescendantAdded:Connect(optimize)
		Lighting.GlobalShadows = false
		Lighting.FogEnd = 9e9
		Lighting.Brightness = 0
		Lighting.EnvironmentDiffuseScale = 0
		Lighting.EnvironmentSpecularScale = 0
		settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
		for _, v in workspace.Map:GetDescendants() do
			if v:IsA('BasePart') and v.Transparency ~= 1 and not v:HasTag("M1HitRegistry") and not string.find(v.Name, "Rope", 1, true) and not string.find(v.Name, "Bell", 1, true) and not string.find(v.Name, "Lever", 1, true) then
				v.Transparency = 1
			end
		end
	end)
	print("lag fix applied")
end

if Config.FPS then
	setfpscap(Config.FPS)
	print("fps cap set to " .. Config.FPS)
end

print("waiting for team...")

if not LocalPlayer.Team then
	repeat task.wait()
		CommF_:InvokeServer("SetTeam", Config.Team)
	until LocalPlayer.Team
end
print("waiting for character...")
repeat task.wait(0.1) until LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid") and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
print("character ready")

print("team selected")

task.wait(2.5)

pcall(function() require(ReplicatedStorage.Util.CameraShaker):Stop() end)

print("camera shaker disabled")

print("initializing...")

local Character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
LocalPlayer.CharacterAdded:Connect(function(v)
	Character = v
	print("character respawned")
end)

pcall(function()
	LocalPlayer.PlayerGui.ChildAdded:Connect(function(child)
		if child.Name == "SpinnerWindow" then
			child:Destroy()
		end
	end)
	workspace.ChildAdded:Connect(function(df)
		if df:IsA('Tool') and not df.Name:find("Fruit") and df.Name ~= "Treasure Map" and df.Name ~= "Grappling Hook" and df.Name ~= "Adventurer's Hat" then
			df:Destroy()
		end
	end)
end)

task.spawn(function()
	while true do
		if KaitunRunning and not SecretQuestActive then
			local hrp = Character and Character:FindFirstChild("HumanoidRootPart")
			if hrp and not hrp:FindFirstChild("fixvelo") then
				local bv = Instance.new("BodyVelocity")
				bv.Name = "fixvelo"
				bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
				bv.Velocity = Vector3.new(0, 0, 0)
				bv.P = 1000
				bv.Parent = hrp
			end
		else
			local hrp = Character and Character:FindFirstChild("HumanoidRootPart")
			if hrp and hrp:FindFirstChild("fixvelo") then
				hrp.fixvelo:Destroy()
			end
		end
		task.wait(0.5)
	end
end)

RunService.Stepped:Connect(function()
	if KaitunRunning and not SecretQuestActive and Character ~= nil then
		for _, child in Character:GetDescendants() do
			if child:IsA("BasePart") and child.CanCollide == true then
				child.CanCollide = false
			end
		end
	end
end)

local tw, conn
local function StopTween()
	if tw then
		LogChange("tween_stop", "tween: stopped")
		pcall(function() tw:Cancel() end)
		tw = nil
	end
	if conn then
		conn:Disconnect()
		conn = nil
	end
	local r = Character and Character:FindFirstChild("Root")
	if r then
		r:Destroy()
	end
end


local UI = {}
local SessionStart = os.time()

do
	local BASE_URL   = ""
	local APP_TITLE  = "ShadowHud"
	local DISCORD_INVITE = "https://discord.gg/B27932s623"
	local DISCORD_LABEL  = "discord.gg/B27932s623"
	local exRequest  = nil
	local _, exHttpGet = pcall(function() return nil end)
	local HAS_EDITABLE = false
	local HAS_CONTENT_OBJ = false

	local C_BG       = Color3.fromRGB(5, 7, 12)
	local C_SIDE     = Color3.fromRGB(12, 15, 24)
	local C_CARD     = Color3.fromRGB(12, 16, 26)
	local C_CARD2    = Color3.fromRGB(18, 23, 36)
	local C_INPUT    = Color3.fromRGB(9, 12, 20)
	local C_ROW_PLAY = Color3.fromRGB(22, 28, 48)
	local C_LINE     = Color3.fromRGB(28, 34, 50)
	local C_LINE2    = Color3.fromRGB(46, 56, 82)
	local C_TXT      = Color3.fromRGB(238, 241, 248)
	local C_MUTED    = Color3.fromRGB(152, 162, 182)
	local C_DIM      = Color3.fromRGB(124, 134, 158)
	local C_ACC      = Color3.fromRGB(124, 140, 255)
	local C_ACC_SOFT = Color3.fromRGB(205, 212, 255)
	local C_DARK     = Color3.fromRGB(8, 10, 18)
	local C_GREEN    = Color3.fromRGB(56, 217, 150)
	local C_RED      = Color3.fromRGB(255, 92, 108)
	local C_GOLD     = Color3.fromRGB(245, 183, 61)
	local C_AQUA     = Color3.fromRGB(70, 220, 190)
	local C_PURPLE   = Color3.fromRGB(156, 124, 255)
	local C_DISCORD  = Color3.fromRGB(88, 101, 242)

	UI.Colors = {
		BG = C_BG, SIDE = C_SIDE, CARD = C_CARD, CARD2 = C_CARD2,
		TXT = C_TXT, MUTED = C_MUTED, DIM = C_DIM, ACC = C_ACC,
		ACC_SOFT = C_ACC_SOFT, GREEN = C_GREEN, RED = C_RED,
		GOLD = C_GOLD, AQUA = C_AQUA, PURPLE = C_PURPLE, LINE = C_LINE,
	}

	local function mk(class, props, children)
		local inst = Instance.new(class)
		for k, v in pairs(props or {}) do
			if k ~= "Parent" then inst[k] = v end
		end
		if children then
			for _, c in ipairs(children) do c.Parent = inst end
		end
		if props and props.Parent then inst.Parent = props.Parent end
		return inst
	end

	local function label(props)
		local t = {}
		for k, v in pairs(props) do t[k] = v end
		t.BackgroundTransparency = t.BackgroundTransparency or 1
		t.Font = t.Font or Enum.Font.Gotham
		t.TextColor3 = t.TextColor3 or C_TXT
		t.TextSize = t.TextSize or 12
		t.TextXAlignment = t.TextXAlignment or Enum.TextXAlignment.Left
		t.TextYAlignment = t.TextYAlignment or Enum.TextYAlignment.Center
		t.TextTruncate = t.TextTruncate or Enum.TextTruncate.AtEnd
		if t.ClipsDescendants == nil then t.ClipsDescendants = true end
		return mk("TextLabel", t)
	end

	local function round(inst, r)
		return mk("UICorner", { CornerRadius = UDim.new(0, r or 10), Parent = inst })
	end

	local function stroke(inst, color, thickness, transparency)
		return mk("UIStroke", {
			Color = color or C_LINE,
			Thickness = thickness or 1,
			Transparency = transparency or 0,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Parent = inst,
		})
	end

	local B64_DEC = {}
	do
		local chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
		for i = 1, #chars do
			B64_DEC[string.byte(chars, i)] = i - 1
		end
	end

	local function base64Decode(b64)
		if type(b64) ~= "string" or #b64 == 0 then return "" end
		local out = table.create(math.floor(#b64 * 0.75) + 4)
		local n = 0
		local i = 1
		local len = #b64
		while i <= len - 3 do
			local c1 = B64_DEC[string.byte(b64, i)]
			local c2 = B64_DEC[string.byte(b64, i + 1)]
			local b3, b4 = string.byte(b64, i + 2, i + 3)
			if c1 and c2 then
				local c3 = B64_DEC[b3] or 0
				local c4 = B64_DEC[b4] or 0
				local triple = c1 * 262144 + c2 * 4096 + c3 * 64 + c4
				local r1 = math.floor(triple / 65536) % 256
				local r2 = math.floor(triple / 256) % 256
				local r3 = triple % 256
				n = n + 1
				if b3 == 61 then
					out[n] = string.char(r1)
				elseif b4 == 61 then
					out[n] = string.char(r1, r2)
				else
					out[n] = string.char(r1, r2, r3)
				end
			end
			i = i + 4
		end
		return table.concat(out)
	end

	local STAR_PNG_B64 = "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"
	local STAR_RGBA48_B64 = "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABinexYWaf4/wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAGqg5D1WqPf/Y6L5/2if9PwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAFmn+P9jovn/Y6L5/2af+f9rm/i/AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAWaf4/2Oi+f9jovn/Zp/5/2+X+P9vl/j/a5PnYAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABaoPH/Y6L5/2Oi+f9smvj/b5f4/2+X+P9vl/j/b5f4/2qg5D0AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAFqh879jovn/Y6L5/2ya+P9vl/j/b5f4/2+X+P9vl/j/b5f4/2+X+P8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAZp7plWCk+f9jovn/Zp/5/2+X+P9vl/j/b5f4/2+X+P9vl/j/b5f4/2+X+P9vlvLrAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABMk9lAYKT5/2Oi+f9mn/n/b5f4/2+X+P9vl/j/b5f4/2+X+P9vl/j/b5f4/2+X+P9vl/j/cY3uvwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABWqPdAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABjovn/Y6L5/2ya+P9vl/j/b5f4/2+X+P9vl/j/b5f4/2+X+P9vl/j/b5f4/2+X+P9vl/j/b5f4/2+W9sgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAjojragAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABVq/b/Vqj3/1Wo9f9hj8oYAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAGCk+f9jovn/b5f4/2+X+P9vl/j/b5f4/2+X+P9vl/j/b5f4/2+X+P9vl/j/b5f4/2+X+P9vl/j/b5f4/2+X+P+KkO6HAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAIuO94iOivj/jor4/wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABNk9ZKVqj3/1ao9/9WqPf/Vqj3/1mX4FgAAAAAAAAAAAAAAAAAAAAAYKD1/2Oi+f9vl/j/b5f4/2+X+P9vl/j/b5f4/2+X+P9vl/j/b5f4/2+X+P9vl/j/b5f4/2+X+P9vl/j/b5f4/3KV+P98jfb/fI32QAAAAAAAAAAAAAAAAAAAAACNjPK+jor4/46K+P+Oivj/jI3v1QAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAVqj3/1ao9/9WqPf/Vqj3/1ao9/9WqPf/YKLrhWmAvwljoPTXY6L5/2+X+P9vl/j/b5f4/2+X+P9vl/j/b5f4/2+X+P9vl/j/b5f4/2+X+P9vl/j/b5f4/2+X+P9vl/j/dpL3/3yN9v98jfb/jor4/2mAvwmHfckXjovz/o6K+P+Oivj/jor4/46K+P+Oivj/h33JFwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAW6by/Fao9/9WqPf/Vqj3/1ao9/9WqPf/YKT5/2Oi+f9jovn/b5f4/2+X+P9vl/j/b5f4/2+X+P9vl/j/b5f4/2+X+P9vl/j/b5f4/2+X+P9vl/j/b5f4/2+X+P92kvf/fI32/3yN9v+Oivj/jor4/46K+P+Oivj/jor4/46K+P+Oivj/jor4/46K+P+Oivj/AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAaqDkPVao9/9WqPf/Vqj3/1ao9/9gpPn/Y6L5/2Oi+f9vl/j/b5f4/2+X+P9vl/j/b5f4/2+X+P9vl/j/b5f4/2+X+P9vl/j/b5f4/2+X+P9vl/j/b5f4/3mQ9/98jfb/gYz3/46K+P+Oivj/jor4/46K+P+Oivj/jor4/46K+P+Oivj/jor4/46K+P+NjPK+AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAFal8/9WqPf/Vqj3/2Oi+f9jovn/Y6L5/2+X+P9vl/j/b5f4/2+X+P9vl/j/b5f4/2+X+P9vl/j/b5f4/2+X+P9vl/j/b5f4/2+X+P9vl/j/eZD3/3yN9v+BjPf/jor4/46K+P+Oivj/jor4/46K+P+Oivj/jor4/46K+P+Oivj/jor4/46K+P8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAFKS1VhWqPf/Y6L5/2Oi+f9jovn/b5f4/2+X+P9vl/j/b5f4/2+X+P9vl/j/b5f4/2+X+P9vl/j/b5f4/2+X+P9vl/j/b5f4/2+X+P98jfb/fI32/4WM9/+Oivj/jor4/46K+P+Oivj/jor4/46K+P+Oivj/jor4/46K+P+Oivj/jor4/46K+P8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABgpPn/Y6L5/2af+f9vl/j/b5f4/2+X+P9vl/j/b5f4/2+X+P9vl/j/b5f4/2+X+P9vl/j/b5f4/2+X+P9vl/j/b5f4/3yN9v98jfb/iov4/46K+P+Oivj/jor4/46K+P+Oivj/jor4/46K+P+Oivj/jor4/46K+P+Oivj/jor4/42I8ZYAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABhn/D8aZ35/2+X+P9vl/j/b5f4/2+X+P9vl/j/b5f4/2+X+P9vl/j/b5f4/2+X+P9vl/j/b5f4/2+X+P9vl/j/fI32/3yN9v+Ki/j/jor4/46K+P+Oivj/jor4/46K+P+Oivj/jor4/46K+P+Oivj/jor4/46K+P+Oivj/jor4/wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABgneZ9b5f4/2+X+P9vl/j/b5f4/2+X+P9vl/j/b5f4/2+X+P9vl/j/b5f4/2+X+P9vl/j/b5f4/2+X+P95kPf/fI32/4GM9/+Oivj/jor4/46K+P+Oivj/jor4/46K+P+Oivj/jor4/46K+P+Oivj/jor4/46K+P+Oivj/jor4/wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAb5f4/2+X+P9vl/j/b5f4/2+X+P9vl/j/b5f4/2+X+P9vl/j/b5f4/2+X+P9vl/j/b5f4/3mQ9/98jfb/iov4/46K+P+Oivj/jor4/46K+P+Oivj/jor4/46K+P+Oivj/jor4/46K+P+Oivj/jor4/46K+P+Oivj/jYrt1QAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABtlvPXb5f4/2+X+P9vl/j/b5f4/2+X+P9vl/j/ZIXc/2+X+P9vl/j/b5f4/2+X+P9vl/j/eZD3/3yN9v+FjPf/jor4/46K+P+Oivj/jor4/46K+P+Oivj/jor4/46K+P+OjPr/h4Xu/46K+P+Oivj/jor4/46K+P+Oivj/jor4/4d9yRcAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAGif9Pxvl/j/b5f4/2+X+P9vl/j/b5f4/2+X+P9vl/j/OEx8/woNFP9rhN7/cpX4/2+X+P95kPf/fI32/4qL+P+Oivj/jor4/46K+P+Oivj/jor4/46K+P+Oivj/joz6/z4+bf8HCQ7/joz6/46K+P+Oivj/jor4/46K+P+Oivj/jor4/46K+P+KdddAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABpgL8JbJr4/2+X+P9vl/j/b5f4/2+X+P9vl/j/b5f4/2+X+P9vl/j/b5f4/wcJDv8HCQ7/Cg0U/3KB3f98jfb/jor4/46K+P+Oivj/jor4/46K+P+Oivj/jor4/46K+P8dIDb/BwkO/wcJDv8aGy//jor4/46K+P+Oivj/jor4/46K+P+Oivj/jor4/46K+P+Oivj/jon1QwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAG+S2Cxvl/j/b5f4/2+X+P9vl/j/b5f4/2+X+P9vl/j/b5f4/2+X+P9vl/j/b5f4/wcJDv8HCQ7/fZH5/3yN9v+Oivj/jor4/46K+P+Oivj/jor4/46K+P+Oivj/jor4/46K+P+OjPr/GRwv/wcJDv91dc7/jor4/46K+P+Oivj/jor4/46K+P+Oivj/jor4/46K+P+Oivj/mon5/6OH9dYAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAb5f4QG+X+P9vl/j/b5f4/2+X+P9vl/j/b5f4/2+X+P9vl/j/b5f4/2+X+P9vl/j/b5f4/1JdoP95kPf/fI32/46K+P+Oivj/jor4/46K+P+Oivj/jor4/46K+P+Oivj/jor4/46K+P+Oivj/jor4/36B4v+OjPr/jor4/46K+P+Oivj/jor4/46K+P+Oivj/jor4/46K+P+gifr/poj6/6aI+v+hhfX/AAAAAAAAAAAAAAAAAAAAAAAAAABjovlAb5f4/2+X+P9vl/j/b5f4/2+X+P9vl/j/b5f4/2+X+P9vl/j/b5f4/2+X+P9vl/j/dpL3/3yN9v98jfb/jor4/46K+P+Oivj/jor4/46K+P+Oivj/jor4/46K+P+Oivj/jor4/46K+P+Oivj/jor4/46K+P+Oivj/jor4/46K+P+Oivj/jor4/46K+P+Oivj/jor4/6aI+v+miPr/poj6/6aI+v+miPr/poj6/wAAAAAAAAAAAAAAAAAAAAAAAAAAZp7xrG+X+P9vl/j/b5f4/2+X+P9vl/j/b5f4/2+X+P9vl/j/b5f4/2+X+P95kPf/fI32/3yN9v+Oivj/jor4/46K+P+Oivj/jor4/46K+P+Oivj/jor4/46K+P+Oivj/jor4/46K+P+Oivj/jor4/46K+P+Oivj/jor4/46K+P+Oivj/jor4/46K+P+Oivj/poj6/6aI+v+miPr/poj6/6aI+v+miPr/inXXQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABtm+59b5f4/2+X+P9vl/j/b5f4/2+X+P9vl/j/b5f4/3mQ9/98jfb/gYz3/46K+P+Oivj/jor4/46K+P+Oivj/jor4/46K+P+Oivj/jor4/46K+P+Oivj/jor4/46K+P+Oivj/jor4/46K+P+Oivj/jor4/46K+P+Oivj/jor4/46K+P+miPr/poj6/6aI+v+miPr/o4fxsAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABzk/XIb5f4/2+X+P9vl/j/dpL3/3yN9v+FjPf/jor4/46K+P+Oivj/jor4/46K+P+Oivj/jor4/2Gi+P83vfj/N734/za++P+Oivj/jor4/46K+P+Oivj/jor4/46K+P+Oivj/jor4/46K+P+Oivj/jor4/6aI+v+miPr/poj6/5SI7HAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAHWR9Ih2kvf/fI32/4qL+P+Oivj/jor4/46K+P+Oivj/jor4/46K+P+Oivj/jor4/46K+P83vfj/N734/3iY+f+Oivj/jor4/46K+P+Oivj/jor4/46K+P+Oivj/jor4/46K+P+Oivj/poj6/5+D8f+HfckXAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABpgL8JfI32/46K+P+Oivj/jor4/46K+P+Oivj/jor4/46K+P+Oivj/jor4/46K+P9tn/r/Nr74/46K+P+Oivj/jor4/46K+P+Oivj/jor4/46K+P+Oivj/jor4/46K+P+miPr/nojz8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAiY35/46K+P+Oivj/jor4/46K+P+Oivj/jor4/46K+P+Oivj/jor4/46K+P+Oivj/f5f7/46K+P+Oivj/jor4/46K+P+Oivj/jor4/46K+P+Oivj/jor4/6CJ+v+miPr/h33JFwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAf4nqV46K+P+Oivj/jor4/46K+P+Oivj/jor4/46K+P+Oivj/jor4/46K+P+Oivj/jor4/46K+P+Oivj/jor4/46K+P+Oivj/jor4/46K+P+Oivj/poj6/6aI+v+miPr/AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAI6K+P+Oivj/jor4/46K+P+Oivj/jor4/46K+P+Oivj/jor4/46K+P+Oivj/jor4/46K+P+Oivj/jor4/46K+P+Oivj/jor4/46K+P+miPr/poj6/6aI+v+Xh/KWAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAIiM9NaOivj/jor4/46K+P+Oivj/jor4/46K+P+Oivj/jor4/46K+P+Oivj/jor4/46K+P+Oivj/jor4/46K+P+Oivj/lIr5/6aI+v+miPr/poj6/6aI+v8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAGmAvwmOivj/jor4/46K+P+Oivj/jor4/46K+P+Oivj/jor4/46K+P+NifPWjIPUMI6K+P+Oivj/jor4/46K+P+Uivn/poj6/6aI+v+miPr/poj6/6CJ+v8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACOivj/jor4/46K+P+Oivj/jor4/46K+P+Oivj/jor4/5F85EAAAAAAAAAAAAAAAACZhPH/jor4/5SK+f+miPr/poj6/6aI+v+miPr/poj6/4583VcAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACNiPGWjor4/46K+P+Oivj/jor4/46K+P+Oivj/AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAlX7klqaI+v+miPr/poj6/6aI+v+miPr/poj6/wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAjor4/46K+P+Oivj/jor4/4+F8b8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAId9yRemiPr/poj6/6aI+v+miPr/nIPu1gAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAjor4/46K+P+Oivj/AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAApIf08KaI+v+miPr/AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAinXXQI6K+L8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAId9yRemiPr/AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA"
	local STAR_SCAN20x24_B64 = "BQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMY6L5BQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMY6L5Zp/5b5f4BQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMYKT5Zp/5b5f4b5f4ICtHBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMY6L5b5f4b5f4b5f4b5f4BQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMLVeARITBBQcMBQcMBQcMY6L5b5f4b5f4b5f4b5f4b5f4cpX4BQcMBQcMBQcMjoz6BQcMBQcMBQcMBQcMBQcMVqj3Vqj3NFiAY6L5b5f4b5f4b5f4b5f4b5f4b5f4fI32NjZejYryjor4jor4BQcMBQcMBQcMBQcMBQcMVqj3Vqj3Y6L5b5f4b5f4b5f4b5f4b5f4b5f4fI32jor4jor4jor4jor4jor4BQcMBQcMBQcMBQcMBQcMS4XHY6L5b5f4b5f4b5f4b5f4b5f4b5f4fI32jor4jor4jor4jor4jor4BQcMBQcMBQcMBQcMBQcMBQcMBQcMb5f4b5f4b5f4b5f4b5f4b5f4fI32jor4jor4jor4jor4jor4jor4BQcMBQcMBQcMBQcMBQcMBQcMBQcMb5f4b5f4b5f4b5f4b5f4dpL3iov4jor4jor4jor4jor4jor4jor4BQcMBQcMBQcMBQcMBQcMBQcMbJr4b5f4b5f4b5f4VGSqcpX4gYz3jor4jor4jor4HB0yjor4jor4jor4cGSvBQcMBQcMBQcMBQcMbJr4b5f4b5f4b5f4b5f4BwkOfI32jor4jor4jor4jor4BwkOjor4jor4jor4jor4T0d6BQcMBQcMTni+b5f4b5f4b5f4b5f4b5f4fI32jor4jor4jor4jor4jor4jor4jor4jor4jor4poj6poj6BQcMBQcMBQcMHSxAb5f4b5f4b5f4fI32jor4jor4jor4jor4jor4jor4jor4jor4jor4poj6poj6BQcMBQcMBQcMBQcMBQcMBQcMJixMfI32jor4jor4jor4jor4N734jor4jor4jor4jor4poj6BQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMiY35jor4jor4jor4jor4f5f7jor4jor4jor4mon5ERIdBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMjor4jor4jor4jor4jor4jor4jor4lIr5poj6BQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMjor4jor4jor4jor4Hh4yjor4jor4poj6poj6BQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMjor4jor4jor4BQcMBQcMBQcMpoj6poj6BggOBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMjor4BQcMBQcMBQcMBQcMBQcMpoj6BQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcMBQcM"

	local PET_SENTADA_B64 = "iVBORw0KGgoAAAANSUhEUgAAAYAAAAGACAMAAACTGUWNAAAACXBIWXMAAAAAAAAAAQCEeRdzAAADAFBMVEUAAAABAAEBAQECAQICAgIDAQMEAgQHAwYKBQkPCQ4VDhUaEx0eEhYfFyAhHCcjGiclISwnHisnJDAoGyUqJDEqJzMtKzcvIi4yGBoyKzcyMDwzMz41Mj47KDQ7MT08N0I9HCBGM0FHIShHJCRHKzdKP0xNKShSLztTOVJUSFZVLytbN0FfNzFfQldfUl9mPTZqTGJqW2xsQTlxRzxzVm5zYnZ3TEF7Xnd+Ukd/aYOAUj6Ba3GHWkiHcYyIW1uJW0WLdn2OepWRYkuRhIuVgp2XX2qXj52YalKciqaef3uhclahiqGij6yjlamkaXOkeoOnlbKojIypelupem+pe16robSsnLmvgGCvnbewob2yhXG1mJe1psK1p8G1rbO2iGi3cny3iWe4iGe5p8G9ko6+g4u/tcnBkm7Et7rGpq/Gs87Jw8jQkJfQsbXSdoPUv9XUyszXnaPcrK/f0tLivr7lgpHto6vuurvuzcrv2dbyjZz24tr76OD98On9/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f39/f0A/wCdVpsZAAABAHRSTlP///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////8AU/cHJQAAEABJREFUeJycvfd3ZMedL/atcFP37QA0GnkGmJxIakhqSIoUpbPUU1g97drr52Of9bN9/KP/Jfs47ZPf7h6v/VZvV9JbBUpLSsscQHI4A8wMZpBTo9Hp5lt1y1W3u4HuRjdm7HtITKdPfSt+U33rWwjD6Aeh7qtEvhEJnPXjoQ9O/2ft0oRAZ/+6jzYIBcWQyP+Sdh269UHiWfDdP6oKqgQEHHB/DUSHTi9KnABxInC7DYmQn6svB1ogjhG9+PRHEoJw+lIVwDu/P4WnZ7QAseM3NAGOLBQlZzS598HtuiWdEqjsvQQMHD1Dz3Uborq7WwEsexCZJAlQ2gnPUkqCULfV6tG54JqRRINkBoo6eZsAZVxNug6+XdjgDBqsiuj8lU035YTjrPs9IWkBp/HDByBBlAkBJpmkITG9ZujpQAnKNnz0TPNPdldaF5TDic55HADlJiYG8vCpig8rLul8nM0nYOJaHDGNaFAMGRftb05Ap/qw3V6sul/PjtngUAhqYYApJQapx+1J+pQ2qP7TmQkxsosU3AZEvuxCLlS/4GfCA9XzEeeBeY5Q54j7USx0NZ4CSD9+6AAkGU12Ac9dnQFohsYYP1rdy2Lz9kadchja4AG8meK1yyWbucwwg8YjP6ujWbyMUHeOHD9DipMjBSiB+Xnb8hqGaTvbD6AgFq7/JyAd+uIsuCzApIwkpLg4lYAX0DG/8eiwyMavrRwp+uJp+JRv5IvRkWbMTWeg6VKoV/cj0DEmsU+eBS951/Ubv6/rmey5CBpAwr0dFwlNQxD1o4YNAE5Qvhw2w+RRMKdPRFHLLdzK7ZTvzPr3n4n9YkGKRhgIPQjtjB0wSufstXrhwp2POU2eYQUlel6HAIDVDZLJtTKHdKG41XzhtuQDCYya873tF4TOlmrJUWvpuRnIUb3GCtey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"
	local PET_DORMIDA_B64 = "iVBORw0KGgoAAAANSUhEUgAAAYAAAAGACAMAAACTGUWNAAAACXBIWXMAAAAAAAAAAQCEeRdzAAADAFBMVEUAAAABAQEBAQECAQECAQECAQICAgIDAQIDAgIEAgMEAwMGAwUJBQgMBwsRChAWDxcbFBwfGCMiHCcjISwnHyopJDAtJzMvLTkyLToyMT4zLDg0M0E0M0E1M0E2NkM6NkE8KTY9MTw/O0VFMj1FQEpIO0lMRU9TS1ZWNUFaQ1tbUV1iVmJlPkhpTWpqW3JqXmZxZW9zSldzVnR2Yn12bHd6X31+aYZ+cX1/U2KBZ4aDbouEeY2JWmmJeYCLd5SMZnWMhJGNc46SfpuTgJ6TipaWhqKZf4+ah6OaiKabkJ2cX2udjaudjqmecXiim6OjlK+kmbOnlbGnmraoeYGoiZCraXSrm7asobuwdX2wpsC0psO1gom1q8S5l5m6ssW7pre8bnu9foXAsc/AvNHDj5bGp6XJdYLLtcTMr6zNzt3Ovr3PjJPUnqLXurbeq63fysnhf43jl57lycTotLXr2dbwpar039f1wsL2jJr208755dz9uLr+7eP++vT/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8uf/8ucA/wDyvwWnAAABAHRSTlP///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////8AU/cHJQAAEABJREFUeJzsvXmTJMd14PnCjzgzIzOrKuvqqurq+0B3o3ERIEgQosghJY20a7a2ZiOTdj/Z7l+j0WpmbDSr0XBNBCmCB0CCIAGy0UDf1V1dZ1ZVZuWdcbmHx7pH5Fld3WiMZMKuCWFAdVVm/OL5+fw9d4/nmgZfXV/mRb7sBPxrv76qgC/5+qoCvuTrqwr4kq+vKuBLvr6qgC/5+qoCvuTrqwr4kq9/TRVAiUCM/zM9DIl/nuf8C1XAcyYXiafc+M/CR5H8obNnPvGZHyP1o3/DUxL0LD7R1CPE5I0ke/A/rTo/nxdPT9s4L552l/yQyrtYevMTt30ej4T6Ii7nIOy1afx0Pvv9iUco3lKPH8g/kuFJ/snKSeWDgZBP2YBXnxDerwDxT+xQE/yRR42q/Pjv+3z6jPQrNJmBIa+arzaZPTQoSYH6aUDH8Fn1ya+Tbq7ckxUxTMKAn5A/TGhfdPYx9dQnJhtw6acDHvGsbwyzNnjQiAcjmCsyfacuqyDlldS0Eo4WxmT5PG/FiGG20dinaNTyVQPys1uPe7ZAo6Id3TDWc1D86ur+3D+2KBt81W9FaV5Qxo+nYywp8oNEVp92mOQ22jRUX4wqSmRVdJz8rDukHxjByRJL9uqyBoY3IRiXD8fzg3spwvWqUw4Ey+pGoD5P4Ag0WeLP3TGGtT9OiOHfSDWggfo97tkia79CJWxYisNcyg/w2v3T4En9kZbUoMAH3bvfBwY3j9DsoySPQXCysO8Z4aBaJ7X5CBxWBRo8Vv2uUbC+/jcwAgc8ylqyyFp1lqLsFzR6PI1i0DpThYeRGWVtf1jfzzcIU6mu2LNu6BcDDCRP9kXZfl+fYrVPLX/Qno/W7DgviMjyM0ql0iCtM+z9xGZpmxvjxQQ/LDQ0LEL5v+WVv7N+6Z2uOaPXDrMu8IT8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"
	local PET_SENTADA_SCAN18_B64 = "AQEBAQEBAQEBAQEBAQEBAwICAQIEAAACJyEoMio0GhYcBwMFHxQaAAAAAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAwICAAAAckNOhVNim4+qtaLAnpKumnWJc0JNAAAABAMDAQEBAQEBAQEBAQEBAQEBAQEBAQEBAgEBAAABWzlFvI+mtqnFsqO9s6O+x7LPXE5cAAAABAQEAQEBAQEBAQEBAQEBAQEBAQEBAgICAAAAGBQYeWiBk4SfrZu3o5KupJSxnIijkoObCgkLAAAAAgICAQEBAQEBAQEBAQEBAQEBAwIDAAAAKSQrpI+smIWhinKLeE9im3+RgVpsc1hyDAoNAAAAAgICAQEBAQEBAQEBAQEBAQEBAAAABAMDTERQnoumoIeaiGh9nXyI/ejel3J+eV13KiMtAAAAAgICAQEBAQEBAQEBAQEBAgICAgIDAAAAdGd7oIinj3mVpoqh5L697tjRuJqjlH2bWUdaAAAAAgICAQEBAQEBAQEBAQEBAAAAAAAAAAAAHhkfRTlHTDtNZFpsu6Gmh3aANiY5PTA/Ew4TAAAAAgECAQEBAQEBAQEBAAAACwoNJCIqIR8nAgIDAAAADw8ULy86UlRcNjM/FBUcAAAAAAAAAQEBAQEBAQEBAQEBAQECAAAAGhkfFxYcExIWJSIsAAAASkVMSUNPHhsnJiAsWEVOBQQEAQEBAgICAQEBAQEBAQEBAQEBAQEBAAAAAAAAAAAAFhMZBgUMn4aCeWdvHRsnKSgzZ0pUHRESAAAAAAAAAgEBAQEBAQEBAQEBAQEBAgICAAAAAAAAAAABHBUf0bq0RD9ILi87MjE8LS46JiAqTi8pKxsXAAAAAgICAQEBAQEBAgEBAAAAEg0LJBgVAAAAlYOEuKWkHh4qMzM9KCYyJiUyQ0BMb1xhgVVFDwkIAAAAAgIBAQEBAgICAAAAFg4NcEY6dk5CoXl0aVpfIyMyIyMwk4mQi3V7xK+uvZiPaz0wGhAPAAAAAgICAQEBAgICAAAAFgwMlmhRtodmfE86elJFcGRoWU5X2Ly4u5yUooaF5dfTLxQTAQEBAQEBAQEBAQEBAgICAAAAIRMRqnlcs4VkoXVbe007gFFAXzEpn4OC18/OLyIlurzCLiwyAQECAQEBAQEBAQEBAQEBAQIBAAAAbks8x5Nwm2xVWDEuSyooIA0NLikrhISMHxokHBUgJiIqBwYHAAAAAQEBAQEBAQEBAgEBAAAABQMDSDAnPCQgEwkKAAAAAAAAAAAAFhAaGhUeAwECAAAAAAAAAQEBAQEB"
	local PET_DORMIDA_SCAN18_B64 = "AQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAgECAQEBAgEBAQEBAQEBAQEBAQEBAAAAAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAwMDAAAAAAEBAAABAQEBAgICAQEBAAAAAwMDAwICAQEBAQEBAQEBAQEBAQEBAQEBAQEBAgICAAAAAAAAQSYvajxFAAAAAQAAAgICAwMDRj9BExERAAAAAgICAQEBAQEBAQEBAQEBAwIDAAAAHxogfXKJjnWMpneJXlZnCgkKAAAAQjw+Ih8gAQEBAQEBAQEBAQEBAQEBAQEBAQEBAAAADQwPn5Gts6XDraG+pZ26sKLBhXqQIyAmBAQEAAAAAQECAgICAgECAAAAAAAAAQEBAQEBBwQGPTA9qZu4ppm1no2pmHuRnYqknYuplYSgDgsPAAAAAAAAAAAAAAAABwYHBQQGAAAAAQEBKxkfpmx9rqK8i3aUlXmT3bm1o36Lh3SRWUZcCwcKFxQaHxwkEQ8TAgECEQ8THxwkAAAAAgICAAAAJR0jm4yqqYaW5MbC9+LY1bG0RkBSGxwmJyQuOjlHNzdGNDJAOzc/BgUGIh4mAAAAAQECAAAAJyQqh3SQnIOYvZGU3sbAjn+HQj1JQDtHIyEtKis4JCMxQT5LKycvEw8XDw0RAAAAAQECAAAAJB8li3eUbFRvnWpz3ra1xaqp6cvGblthDxAdZVtkv7CuwrGvfnd8Ih4lAAAAAgICAQEBAQEBAAAAFhIWDAgLDAcIUjY5qnd6XEhHExAVJiMxzKCl/9DK2L7Cm52pRT9KBAIEAQEBAQEBAQEBAQEBAAAAAAAAAAAAAAAAAAAAAAAADwwSWVVigF9lZT9BKh8kFBUbFBAWAAAAAQEBAQEBAQEBAQEBAgICAgECAgECBAMDBAMDAgICCQgIDg0OAAAAAAAAAAAAAAAAAAAAAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAAAAAAAABAMDBQQEAwMDAgICAgICAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAgICAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEB"
	local PET_FRAME_SIZE = 64
	local PET_FRAME_COUNT = 36
	local PET_COLS = 6
	local DRAGON_SHEET_B64 = "iVBORw0KGgoAAAANSUhEUgAAAkAAAABACAMAAADF2zgtAAAACXBIWXMAAAAAAAAAAQCEeRdzAAADAFBMVEUAAAABAQECAQEDAQEEAQIFQiMFdT4HtngIAQgIAwIIBlYMnk4PWS8QhkUSAhQVAQIWNh0ZBxQZJhMZ/s0aHiIbCwMgAyckARomAgIm9cMqt1IrtJYtllkuNhgvKVMxA0oxBR0x3rM1AyA2EAQ3BDc4AgQ6c0JFAylFSD1IBnlJLQxMBwdNDExRRx5W/ONaDwhbDR5cBU9eDr9kQg9mFwNpsVZsBi1wC4lyLFF1CBB6Jwd6Xz16inl9B1t9LRd/KQOLFAOLYBOMORCNhUqQEdyTEjOXGbCXPQWaDXmf1lyhhiCjIAmkpoStTw62IUq2Kw23Fo63ojy6ZyPCIu7FOBLHoR/MTyHNdSnQVAfXzUjaI7XdMzPfPgXiLoDigTDmWQ7oW0fwaRXwkELxxzXyNvj0eV71/JP2SNP2kBD2ujL4ehz4oEn4tI/5Ypz5oBj5r3T6n8v6t4P75mz8sCP8tFv8yEz80jb83Df94b396Zf96kL9/J79/d3++1b+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X/+/X8A/wB7DFBeAAABAHRSTlP///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////8AU/cHJQAAEABJREFUeNpsu1mTHNmVJnZ89+u7R3hsGZEZuSITS6FQC4pLFZs1ZA/baLQe656e0Txpexg9yPRz9CSzfpBJD3qQxmY03aLYLXLIbrKatQOFApBYcouMyIzFY/F9d9cJoNhkj4REYsnM7y7nnvOd7/O4QQGJ/umHlpKV+I//azA9AGcamMY71eDB7u7pqTJrHATn/OyfoHjrgovI/+djr6cBuKvz5pH8dAIfTi+n/Ew/6ByvZiT6//8wl+QP5t5pGpBEzqzRLi/txt2zubNK3+odD8H+z2bjm1Ce/OP/MgtqiRIC35BVoVra7rY6vYSjnU/tKc/ch9MhuOsdmhHv/g7Rp3FN/IGWXw+jtmoJMhCAjJNpEJJgajGTGXuz+dUsBe+d5vHZq/mzbjt9Spa/m18PQdoXFk/swEwtxWDkksUx8GMROXKzGCS1owuYDcV36UfDeuo5EJkFuP+416VVJy/4xl46HG7XjQBYNsb5Y6bQQCqsxBuFW9JxfpMZhJPe/tNwjcezcv9JtPd3RvPTYmY6Am8FskhAVlhHpq0wdprUagxb3DOYQ+vtY9uT7TQiseoLf4BvHNRd+zGJDdyTWVpKe44ryAzREKTLCdefTtJ3+JdObH9AH0/5FJxX87MMjoOfyetPkVOh6aouidcj0hGZC9AyWrvjyfTzt79rHdt3YKin6WE4/eb7a1zM9o5Oi5wkdKQRleJ8JmIjlld83QZFVjvbW9eD7fcvB0/vGc/m7Siyjj5t2L+f89Vn1rBxPdD1Xo2n6w4T6WnTzRyZGN1o6llvjaaXhxN/GC5v7UZzK0r/AE9nu3eEh6/+zcf4eWMP7NFEBpgtwdTNG6Mx9DdfnMofHEt5OvgODcPWGu/wHWaJa82Y6OCPg//A7h7C4MLWdluWrGYaVB6XBxlkTHtrIB61x+Pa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"
	local DRAGON_SCAN_FRAMES = { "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" }
	local DISCORD_PNG_B64 = "iVBORw0KGgoAAAANSUhEUgAAAEAAAABACAYAAACqaXHeAAACh0lEQVR42u1aLXTCMBDG4XA4HA6Jw+HqcLi6ujkcsg6Hw+FwdTgcrq5usq6uDleXJeP21lc6lrskXcrue+8U5bu7L/+XDAYMBoPBYDAYDAbDFoQQQ2lLaRtpgQHPCjgWitP3pOfSttKu0irxjZu0EYFvBP/9QgXcysfcl6Sn0mJpuXiOuCW5WcNGjW+2v3Dm4HvyF4mr7n0W+iilpdIKjW8L+LZE8KtYll12dR9ROR8aMLllwl9kTidLmJF9x8ZV8s1Z2VeoGMcuBDiI/uBgO/lJY233HZXV5bFnrW+3F8DYr3ooQGVlLtDYkfmM2IYARY8FKEyTD0T/sTIR4PQCApxMBLi9gAA30vYYTnxUqJNcApYb8OSWeJYUAfbEpWfTwhUil1L1bdTCExGX5D1FgJTgKLQ0oa6e8KwJcaWUYy8WVw3eRIPnosFzIcQ3xAiwIDiILC2raw2ekBDfAiNARHAw1+CdafDMLPGgG6juYPeCAuwwAiSeDwHKRJhgBMgcTYInG4ESGyjDCPBue9+NnFiXDjZo7xgBqOf/qq0LQ9fH1PnLNjHhqqykxoYRwEZ5egeWGvCklng+0aUAXoIFYAH+Vx3goS7gehksO0yG4gu1DF4pNXhY7hJHZfQKuAPiXcUVI4C6Czhia2/SprX/hxBwadjSCXCNaucA7E7wSC2LBYSyeNI8eor7SxK1f4/h9zMMs7pd4LcYEp627ACxiRfC4I1SvTiyQ3Zr8wuJxzhi5HCJhc23AuJ+QXrQEKIQDh4pwLAqNBJXMbp7N1QT4kY9zhr4Xj8pfbtN/IcWeWscnZMO/J4bZ45IEJ7huXgup57PjDvwNQZfU36SymAwGAwGg8FgkPEBi+n+PEXxOjoAAAAASUVORK5CYII="

	local BF_ICONS_DATA = {
		["Dark Step"] = { slug = "dark_step", b64 = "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" },
		["Electric"] = { slug = "electric", b64 = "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" },
		["Water Kung Fu"] = { slug = "water_kung_fu", b64 = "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" },
		["Dragon Breath"] = { slug = "dragon_breath", b64 = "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" },
		["Superhuman"] = { slug = "superhuman", b64 = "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" },
		["Death Step"] = { slug = "death_step", b64 = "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" },
		["Sharkman Karate"] = { slug = "sharkman_karate", b64 = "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" },
		["Electric Claw"] = { slug = "electric_claw", b64 = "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" },
		["Dragon Talon"] = { slug = "dragon_talon", b64 = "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" },
		["Godhuman"] = { slug = "godhuman", b64 = "iVBORw0KGgoAAAANSUhEUgAAACwAAAAsCAYAAAAehFoBAAAUKElEQVR42u2ZaVQVV7bHz8Wh45Dl+FTUJigNDu3YamJERCWgIgREAxIaEJ4yhElymcIgUdQgQgNOgLaCRBBaRBqnKEMAhQaBgEBAQMYwBi4gd0qNu3ddMS8rwX79qT91rfXjFFV1qv61zz5771OXkP9u/6GN47hfswYJ4lkuC6nE/Sqe56s4gCIGIJdl+SKOgwI8Xojk8SON9Yyk/kcAvhQAniAlSPGIpP85cHQVPdowCHxXmXSo8xXw0hKOh3yGhUKGpgppSlnIMEw+3udrRIys/LWe/0+wDsez2xB9modtKFCP55TbaEr6EXQnfaxojpvO0hICICUMzxCKpYhitGkTcD1GZQ2KfSFnb8UEXK4OsT12L2GKpgk5dbUsiGmN/gr6EhyhI9BD+dTWgZVUE1A24T3gZ1iOefP8CYjmvyt4BWKM1jPieTACRY+xUtJiBb2xNtB25gsonugP2eQgNJwgwKSK0EpEScE0fCnd6MT7Z4iGp5LMdgSyxFs2ff2JVjLfnrMJLIoFqNDvqoz7GhpN9aXZOj7QHEmgPVYtNDxO5OF7UlSQn6cmiEZLT8Lnb32tgdvw7wj+E7IHBX+EGAK0GtBDZRbKljjnpoLAr5iHOp8N3VI36n3iswO4TEKzMA0ftPTFINjOXW7yirznCWorA5VE0xmW7Yl5NmPD6bZZm860Qd+NA5KaqJOQRT6BXHJgoOkuaS6/MZGQCcLjRWIfb8HKahRFbX79fA6fz+1CtN8m+I9jgpcLb4fDY4Q32Jb+qEq8YefB2qWmKcWiVWEvrwRt/Ixvjds48szZBqQxS1kO5gjXPXymDJmmsZcnS8UwaWXQyMz1Ab2zNwb9MHNzeOdcvchOvvumeLg+Xgxl+g5QbaQvHRolddW1Ii0tLZHw/DNnzgiCN6HgN2INESNEX5hP4wkWnJ3wHPt7jmWMcYgNBkaUxlPWBPWRuQ5AVoSNiFad6ox2IInQEbwXan3tQB6nLaNgJT7I4sq9nigybzeItAM4ouHNL9sdWb/eIu4fC/QimmZuOtHeVRbjJm+67gYNrp9Bh49gDEJRzOSBwV5RX3+3SC6Xr8dJbfwLsb8UHDSOYLiB4Fuyc1lGaYw31G9qkxwQLXWjJ2h7sHN2xFeJ1pzq8LDWTJQ0Jh2iy8X+IL38R4waep0SEK8wj2oiGjYo2JcTrPzOMldq88HLJYt2xLRusc/8B9VyfoPsRfQxKDf2gwbLP2O/d9Ao08cmnA7ya7G/FJz1W8E8my/MUunoyAzsbCTnQNf2yOksstgdJ9BRINoBr2ZsjqzIuGTvNtyY7KSsCggA+saO5xKwX2Yg7ibznPAaX55oewJZin1m46jMPQyHfeNzpegyMBpuwVY7nVBU+QTCYOwOgIHFypHmP0Db2UN03fFLPKM0Ap75iOXBUOBXgit+IxhYppBnaNLd3T9RqWR1dzomf0PmHgDBWijkp23m4udXbleHQZeDHVSbBgPTbtbb9tRs7tboTqLuDhO1xdwELW+eLHaGWRtCXpk5Xak+kVD1COheV0VfvQO0BImh0f9z6MuyAsl9XahxtYDnLsehP8p36JlnNifvsgJesgPFGo0juOo3glkM4jTNk/DUlmlbDkankIUuaC0xTxZachG3eiIBhiwxbtrQ9SedQXLFNvMZ/O/C9z06yCJXIMv9OJFg3fe8YJrWASqzRHkDRykM+RLoYQdOMfhnuq/YSdnzxAWjjh4/UmEM/eGf8dWed6Aj7CTOhzjlYDWe69qJcd9QAEdc4O2CKR6KJFKaOJ8sXOwYmuuvb3/zAVlwSB6T+PACPng/MKNHWeWQdb8UjNLvlh5dYnypgqgfAbVV3ixZ5sETDS9A2EeF1Xfw+mi5QnYVs14A7tshNgCcNbamEgV8fDe3LqSgoCB6eHj4S2jwSkSuKAfLPwfo2IVid70WTAu8XTBNYZrFJHDjcRu5kt3wYcC5nEvH4gvPCWIx1rryjFwsRIN+BgzRLzPWmsXW7RffryAabmhZd5ikYc5dfzz4GK9JoGhpKrZnewYHQ6Nu1KYc9Lz2rTgsO+NSal2M+paITrLQDcgMfYi5XnMHOgOSoN49Rd5f9iVApzHFwd5fCd42rmCO4QtZmiMtHQPkRUvPmsxHT4/RAFYY5o5gmPNAAT79A1J755P3Eg0dzxVeyOhIcAjI/A7D149zNgaM3sstz8drkmmGuo3tjZCE6txZqw9LyZzDQBa4gEjTRb7TIb1KbSWGPS1veFfngNzGJ7kEWgNvQeexmK76G+hGNSYo2BwFG6E7fDTmEjuR6vHisFDEvM7prCrMHORZOIRiXREcLvAtq2w4Wts66NXap/BolUDU+eScp24+gY3x12824/k0VtF3H9s7UZeyKsm7tqroItIRcwJkkT2sMIn5cYt92kuyxI3StQiuv3S7IQ6aTt2BntjwkZqI2zCUKjzHlGVgj0osz+5FTauQp+MJFiovoQCZgBdqYmuH7WGW5zwQf4Zjg/Bm6Ie8I7Ye9wpfZB07m1zXWHruibQjo4YaqS8EGPymXQqPlm5ylKGrYEz25sdAq3oA0XQFp9CiSi290IHZG4+NvLs2cLA27/QNaUtqBvTHfKmo9MHRYU2AVezHSLEdWTiWfb8dT3DJ2MnfIRqILeKCHBUyDRKIhYkDBvvPULBfTlHR4+qGhkJ5TUiF7Hlwq7wl4QVwj58+rodHk5ea80TLDy3sA1O1XDhT54wfiIYTTF3hTRm5pDbr7D41SNQxXE49DHdSLnzd11p5FyThAdxz99uK3mdomM7V6Bq/Q9cQ8oNA4XiCnyNTkSnI7xEbxA35HAlFtwgUrNsjB1+P4Aslm+1S+tZZXu033mMw1NRY2wAtfi+gK+S76486CtXUd2KoC+EQnsw3gav3+r8ztL/642RNO3be+wHSrbaJbRMwg64xvdQ+3H4/prv+1kMYiTwlq3BJ5WTNG4HvmYbWnYjZUDRmxILxBNchS5BpyCLkE8QLi3cf5ARD0YFCiPI4XfSAvGMAZLEY1PXOS1dvOSTLKR2qhuZTddAV9TQysaJcbS4KXoQWVvfBjLcHzqQ0v4hOrq/R23dy8IMD0d1WPpl1a82jOvXsrtR1Pk9JGGzKzIYWl5PwzDIKgJrJg2IezcBkhRJrG+D+pYXfR2Yhgu/sQ7wRXyRMSVP+KNjW8EhKDZlnCQs2n5auNb82qLnB7qdbeX3V0BNTBv3ni2wC0pvJnI/AzPNur4HjzQG1RVZc+PWWF3qW4cPeEbn15h4ZzRq6ga/IgiAgxA5CAhyy+rsrL0G3mzmUmV1UtGV8CsqnMyiGniZXKkRYEKkCwniCqxCDsUp/PmIiuANwrB9HU6dRrHN5bXvwjLUhI0TDnSc6XtwK8wSJgan1q+zc0goYelB8KXR3D1niyxJ1D/CKzGu19rvZ7RiY3JX8uLPq3TXu7ILNfrJ9HikvjZ2utWy2vvDSPjQnszHvWBTTluQHTQ5BUG4RA416FvBkmVhaGbAdRq4QnDMEfXncSffdWO7ehPzPmPjPOaXyCxT7RU4Vf2L+yk8lQoFOtHDCvOcKGvoRshdVqRXA1n7j7H+ub+LctXgcXWH6YdiwP3Z4jVkkWtIR1HVPKSZoe/FkiTu/dPeFoXWWyb3R5+PTFQw4Q1fgMegOChjpyjk02p27uTLD0hZxHEjX9IAqw2k8wCyKhfK3CTYYq/IX4MJxC3IUxbo/Lq6+PHGFeFQIS0JWm7Y2+KfCp3UFMiUImS3VIyj6BZntgi8SyC/WC5Jvtb0s8YzIadezjhgmC7CKW4jnFmJfdWynW4KZx4NSkFX4jHbnHRvtrvG+fuHE+fcMLpdr7U68K1psMrTfK/Ei1JuGQqVhxOhAyWGsP8rf5hLbEYvXyxJYhytj97hbLUmr9L27iIZgVR+YorOfvlNBCwkiTchodv7535NZB2GClg+vhpXdnPcDf1LfGqrA1QatpuWGqw9vdv7WMPka06iBrTZXXmbeL72J/byB60NjDNpdfzASTKYb4SR1AzUdX9nsTX6tq81jK2Ag3kZaezxS3pbiClBa+jbBwkp5PyaNzcI6raah3d/p+MMsvYPR1XN1TzZPWuUrzS0qEYqbyzIOrjt5RdaSWUeEVQavSgxjyYFoOGMM9kURXjBnle1PuXXwd+wjFFFnkCBcaftSFIdCwNzlRMHfyCwzmLbOb3ie7vGOmbpnXs7ZFtnMdaabSWoS/gL9uX/GlP3sbVFi51h02EvxvJaQno/FP0k9frn46n7Pc8nnM2uy8Fg4q6T+auSU1kRm7Qe1ZT64jvMC0ZLXCKJFy47ygnBs6eKqhrvY5yJQyligqZOYfIQE5I9xVgiT/np2yQ1E3Q77uaF/R9cuMYiqRJ//Xlp97LORyuBYRta2F0Dyj/EE56tcgWcNEFOcnToymrV6UtkcMcKAzYOHBUJqDmsZgHO6e7z7yDRrXB0HsD9b9g1CXax5FKZqWnB3ipXZQqlJM4podLFw5CzL0Ljk52PlAKcdxVEVZMER4aU5lcvNPAKrdD/9/lFprxu0xbhBX4IVO/zcHKR1P7wtcRxG/BFXFL0Og/b7WMdiKlYcEMrM3KfPr09Z5YVL+MM/Wfg+qFqgG/yKaKDIpd4qRNpo7SUYRRa58FmPSjMFF6Ap+UWeoxNQ7FWG4bBGhvPYnjH1uF1FZlvAhOX40ljNae0I6fSIKEktqxlwwmu2gCx7O7RdDezJO1wII3E94wmGX0BjdvueY9i/YuUWIJfT+uLY0rTFut59Wz+NzYtIa0twDCssI7PNQbTCn52wKpBShTph7bdwH3f+To/gOn+hgEnkeUjGWyZhPX0ZLRvTMQIxNm7hlWSmkxBV8OUOw7wPQntbu/qEGsUEFHftuO7r3lBh9jWUm2Zww+VmQNfXjCeY515vQgsMS4OSUuA9YLSwpPrbwJiCtIik6ovRN19cDI0vyybvmGMcDu81cb9Xgg/l1XTEDFqXu/2g9IEwwXimP4mSd6WwlPQqcEphwkV19w+dC0usvqWlf7Rv3pbTg8jAzOXWo8WtgBFDYibrfnZE5QotUT7QceJzaA4+0V/sdw+Gkwb+pYVxUghCsfYAluUoYR/w78traff+ml0BZyZpWnGb9oWXXX00HKypF9xr4ZVZOXmJNRWV1o5xmYvk5R2JMBB3G5pOfzPa+hCjStOZuiGICbqQ9Xcr31tPVhmHtlzOHriwdIu4L+txTYRqCTac7wLSIk8YOXMUukNC4YXlVWg6eGG4o+ZjkHVXv1XwmFiorKyE48ePg1wuFyzOZmZlg4Kim43tE16uMwzNre4DO2vvC3lRaS3pBnbnGpw8T1djt+DBge7zpSWFaQU3jxZIm25ksu25acA3fZWa35F08mrB38Rn8+67hd2/5xF2P9MvMv9r7LMbV+t7QZqztfC2r0n8hWjf4ABx7EHfVCMz96veGhudSVYJzY0rmEWHFTaJRAIzZswAkUgENE2DjY0NEDUR193bA+VN3aPFdW0+9W2yU6XPe/5i7ZnydJ1hcC8up0IaOiQxc3RjJJNWn5AuW6/Xk5VTchPaLiXCYPIXvKr4B5O88lFHV/9rkVfSij7pHoXleEyd4UDNMqhoF1l8+AmZ76NAgMzzyiFzPctFc43I3RIKxhPMCOKEzcXFRbgAfHx8ICoqSrUfExMjnMLwyQGSjQJ24evtN7EJefykRuaM53TjkrK/IjMcYfrmyPZ5K0zbw+JyzkJnlDs0n/bgeOV65E9YNq6Uytg/MLRsEfDUAgxvEzyCE3aSOY5AdHxhkranCjXtAA5JnrLYjNwvY0Z/IxhdoVFQVFZWphIoYG1trWo1NTVBoVBNQJ7HJyJK3Lcsq2y2SL/zSKg3Njb0gcH7u91KiQaWjYsClB/s2JOb9bjoc6ix94Y2d8G6S3AEtTFqaCDzWZqZhcemp+cPkBla5umq0KglZkRLPRTIKNFGK2v7PJiy2ITcK1XW/3aZT9PxgqJDhw79LHjy5MkwceJECA0NVVleGAFcmGKIBsHKj3CFbCUIb2rvPaq9J75ZsJLachfKNuzJnd6a86F8/60Arj3tC5DlWnAsbEc+xJFcjcL/gCzCvrO8I59NmaLlUKP6wrRUzKNYCnlG3vOS4/+VkxeakOxiZfxvP1UBfCiVSkFLSwvs7e1h6tSpYGlpCevWrVNNQGETJuSbsIchpFOmUO49ca3uwvwNrsNEXUgYR9mkzHyhXsB0ynzKMnJbvO4TnMYHsY/AAcRcSP0cS+1BDzNsHgHTRetsB4iGkHz8OOG78tRV4qZ5uuEVmAEHF637lOTVsBvGE0wyMjLiZ86cqRJGURSkp6erXgCr/p9DHmYtYFUeAUzm3UJ9TM9fLjO/lrTGwKsi6X7HKUEsTSmtsNLDmgTMsJAywyExGftIbSR8JBc+lqMP78Zrt+Y1gvWkJfsYlYW1fEBNyxPTtAustkjI/8g1K2X5NgfyuFpKxhWck5NDcPi/gbHN3d1dZeU37vBGNA4nh+8AMpkiOCTh+RZdq+gVxjZhH3TKYCZOpA84VrGL5bmPEUHo7rEa20gFzxphUhLEbh8cVezaeCChhCx2wNJSjBWf8JXUU1X5iXTESp298SeXbXMjD6sYMs7HQPbnH0fQwvFvJmBvb69KsBDyfpFcULIqXl9E1g/LpevzS2pn9Awx2J8Xvm1MxGvUkbVjv1foYzcVLKfYjnfbWtoGpoIYMsOJ4CqFkMWu/4cGHl/kSUTLg8hKPTdSWAvj/8YhiEaxb/Y/RDGC8EbcZ35Va/Bob6B49ge0VgWKrMPrvsOjRWNfkL5FcoWfw5Ay4VPTWL1dhS8jJJjyupbBnvt5FVBU2sHlPWmBvJImJr+0uRGJx/0P80tbSM7TRpKXV05GRvj//i75H9v+CabVw2ZooZhKAAAAAElFTkSuQmCC" },
		["Sanguine Art"] = { slug = "sanguine_art", b64 = "iVBORw0KGgoAAAANSUhEUgAAACwAAAAsCAYAAAAehFoBAAAR7UlEQVR42u1ZaVRUV7a+xWCDQgSKML8qkGYMIIqAYWyqwHaISTRGTXiKEselTI0MDxkWojZEbYy6otF2fMQhanQ5RkUbEX1K4KFAGCSF4ALFiGgYQ1Xdu993roWLjsR+/eO9X33X+uqeuvfcc767z7f3PudcjvvX8f908DwvQqPRcIODg5xarX4H/5OBIq1Wew24Pgw3cL0MdctQTwSulbFr7B6rg/Jr0F2/gfbLent7LxPRdx0dHd1Pnz79CeUq4ADur0Q9T+AVJ4YRCbNKeOgVBEF47drQdYZfX2MvysrDOxrC0DNDz7W3t4+tr6+POXLkSENwcDDn5+fHJSQk3Nq3b99f+vv7ZazeGwkzy7KGrl27JklOTpYUFBRI+vr6JLgmefLkCYfGua6uLq6hocGgs7NzIv7HXr58ecuZM2e+vHTp0o7z58/nlJeX//vjx48Duru7zdGJPmCgOxvCilxbWxv37Nmz4KKioiNTpkx5ZmxsTCdOnNiA56LNzc0JNETcuXPnT62trRzaMmCcmNFeO4ass2bNGgn+MnAgpodreujEoKamRnbq1Km8mJiYag8PDzIyMnrVwRB8fHwoLi6uv7a2Ng+dSEDUFDBm7UICHp9//vkxd3d3Yfgzq1evvgODhLI2QVqjp6enPXv2bHllZaVpXV0d9ybC77CbGzduZGQN5HK5PoiKD8Cyix4+fLjJ2dl5OEHWilpfX1+zYMECVXFx8brGxkYFrOsxMDBgA6IW6IjhLYxALnuZ4UQNDQ3ZOAvjxo3TYnSqvL29f5o3bx7hvyYjI4OuXLmSgT6HCL/zGmFc/BO7CUty6Jy7cOEChwemYCj9z5079x+3b9/eAevdZJ0YGBjwsASzlICh/QXPTdRpnUnBEvqzxf9/w3/T58+fxxYWFlYdPHhw78WLF9NBJHXWrFmdjDSzJjtDu6UVFRXTY2Nj1VFRUUJiYqKwePHijurqagumZcg1+TXCuPH1kPlv3br156amponA+xiWwtOnT8evW7fuB5y/Zh1IJBItwCzFrETbtm27jkgRhGcdQfj3wDjACZDjmgs6tETbY4DfwQdWgswDSOOnsWPHvpJHfn5+S3x8PO/o6EiHDx/Wenl5EaT1mY7TkdcI9/T0XH3x4gWH4WM3KTs7+zYaD/j222+vwzKbfX19qaSk5DsdYbEjDB9FR0e3LF26tBkjcB6Nv4PG3UHUg4GFJzWvdtGS1nFQ0NrzRFJEh+2w8n6cP4PD3gSxQUitD6NGy5YtI4m+Hi1eEquROznShvyNrE1uYEBdMlJYO3fy5Mk/65zpF3YuKyvbk56ertqzZ8+PjGBubu4vo0ePFi3r4OAg4AVT0KADwMh5o40JgC8wEVadgOvOgJtW4BUDT7rm9nc8mz/YPzC7tromZ/fu3TezsrJ6V65cSeijD8Q1TJnGEj1htJ6+aJC5M9/r7H7+wqy/t694JAv/DE8VI9yoUaNEfSqVSkKMFIYchr01C0VDwwgp3AbRSMjJBecAEGV4F+VJIOr7vONpyq1NRRWbZ63s+9JjNu30/IjWzVv6nBoexQhEb7U+bg85dfLb9Qs+ja6zlsnENg0ADxMTjRuMMtfTh2qrqjzUvb0XXiOMmEq64hAh3nGck+Dq6s7KgvkoIzLEmd0LCgn+GVY/i2dOQ2dlLS0th0A6EmRDBwUhGGSnNuw9WxY3YSqtlHhSulkQpVuFCmttwtWzxrjQ1bQvVKjD9P02zoYYKcvGpvsf7Nr91TdhoSF9RqMMaRT6GW9pKzTU1EZoBwbPvka4tLSUli9fXr1p06ZrsLDoTOMDJpDC3ZUsUPY2NSUphsxUai7cqao4+uDBg6RDhw6VIAk0IpJkaon+0K9VTyGBoi7sO1oba+ROCZb+2v0fJPKprlOFZJtQypBHaudaetPdwiMXQdRaq+Z9Ud8VZeOhjNnb1+N88NCBtE8WRVf5hwRS1b27U/sHB86MlOl+QGbjXvR0eyqjImnJopgfY2MWahV2TlonDlFBFxEYzKUWhAQiwEGPo8Np6ChoQNC+D6eKoOpHX8R4htEK+yDNjdQd9EVkLCtTtoOCks0DhNQZCweopeerm7uOlWxbmtpxIDGv5f7xq9/09w8qeJ4kcFKutb2Ve9Tepvek47ESUjVHjigeyelK2Bsi63wEjxdD3JlTp4vFqABYWEopXBHRnZOT899Indtxfybgr1VrpgOz1VrNbPyfUbntaOU0U2cqTt3G7/8khZaZjKc0WQQlO4RRvE0QtR4p6d25IEW91MiL4swmUbzJBEocO4ny5q/gn5VWb+wltZGaaJSg5TkYY2hucn0kwqUsBiOemsDaxtCkAfL5wuPHjx/A/KIQs6rleFgJ+AETUCcCdd9H+Y+MqGZQPQ/nxQdj0rpWuoWTau0BIUU6mdLtwynDIYIWW/rR8YWZdHJRNkWP9aZMp0htuixCSJYrhCRZhDbe1E/Ilimp/kLJd9RPkl71gKRPM2jAiAMjhrUS3cyITVhMQd4KBCx0sAV+j2sTQTIMZKegPIMR7WxuL3iqamMWn01qISsz4ENh6/QlVDo3m7ItginLTkEZ1rCuUzhdjttEiQ6hlCwPp2T7l0hyeIl1tkoBzqnO9X+PqKwptV51n6trahQnP7xGe/1NhI2AscDbICUHQTecfViowrUg4A/AH0mjnQksPJWzjd+8IIFokJb3NrbvjLXzp68XpPE7IpbQKusgyrJX0hqLIFofNJ92TF9BcdKAlxKxD/87pNmG01oHJZ9s6y+UrdrY2dzWat7Q3DQ0l3gjYWPADLAGZIAL4AX4AcGAAg1ME15KYTo97T+U9GE00cOejObzNy/HmHjS1VUF/Ha/uZRuE0yZciUlWATQrhkrKXfSbEq0CqZU+whKsQsXMUQ41T5MRLZDKL/F6z26V17xsaquQSSs4d9MeDRgriMsB1wBlsX8gRCk2EhGdrCxY/ulr47e2fJpYvfh5II2NBy/PSGnM0nfng5MmC7kWo6nTDNPWgP9JtiE0P4PEyhpnOIV0VS8SJ7Xh5TASEO7WXiRPLxIoXOUJlvqT2ePHP+iQ9XyTxG20RF2A3yQXgOAMNIAWmFZ3uQ5lOY9jZoqa0vRaF77sau359r50FlDF+GmTSCVOQbRCSMnWmE7iQqC5tDeqato0RgfSrYOoQQ4Y4bHDMoP/ITirYNFCxfYhFGhLJLyZJHaZNNJtGfjllJ1eyeH+M7BSP88YZ2FQ+EAESA478SynK4lskAqWrD2SV7Ip5pkiSNlm3gJzXYR9MBeQSpHBd2FpTYp5tHdjXvoYs4e2h6dRvmT51OKaxQdRcTIGD+T1oBwml0YbXCMpCyMRJZ9lJBgGkgbVqZ0PKlstNARLv1HGv5tSRAfpSYhkjS04vzuwx0pfjNp55wEdUV8XutmHyU12oVSPbRbYR9I5bb+lGo6nrKtAind/T3aplhGBxaupZOr8mln5FJabRtEqZBEGqSQgciRhgiSDcLJSOWpsxfx1NHvrSaeA278b5zOarjTIRb6AUF9JCg1SMP0/d1tez+a33/YczJf/sGCfiq9c32LYhrfYBtI9yx86Sjksc/MGaT8Kc4uQHS8lSa+tNzcj+KsJ1OKJSIIsl+mbQRIKkE2XMRa/EdU4eOVc4meUZiGhH9I+HfAWyysAQ6AM+Cpmzq+i4wWAkl8WDsjtueAtQ+12UUIdSZ+tNXCmTYY2dL3zmF0YawHJY2RUZq5M31hIqNdUhc6YeYmIl/qRrkmjojH0K48VLRu2rCokQ5JrbEK4ZcHIZG29E7nX0piRMLXh8VhRlgK2OlWDmxSPp5NH+GxASD8yU2/meqLLuHUgk4e2IbRZqmHkGskox1WPrRN6kUbjB1pq9STVIjF7XIFPXSIRF0F1YNkBbJejrk35Vr4IGkoRIxI+EHPGwlfHbYPoK/Tsb1Oxy6QwzvAxB7i3wXh4MdpBffybTzosb2Sb7UKpRyz8ZRr7ktJVn6IAr6UASmkWPrSFmM5LOxBdywD6B7mE/fhWC0yBZ12CqPtBk6UhJCWOIzwK0lEYGrSgazKVhy/Qbge+JhlMV1kGKMj/raOsDvgPSAIgZiceJFGvWRfRvovt0a7CSrHUOG2y1QqkjhTAku9jujUQYlwBeshvC23Gk+HDeRU6hhMzZhmshE5OS6MthqOTDjZfDIlv4dk9GRwAhz8NwnTMAwAlcA6nRTe0mmZea07EsfM+rV59fsU07VbTewFgM7YetJRMydKgU7TLKBha384UTCtkWGuYB9KBw3GUamLklrxQs2IDvmWPpRn5iEmDVESyHIMGfYKId4sgNYvin/eXdlkpyM8YlgTAC3/8iBMcAjzCIJVfwbW92HZDjhiyud+Ze+B74s5B6qzDeC3wPGyjeS0wmqSiHxktwJzL9ps5Um5o+XIZFEgNY1ypD60Fs54wMKddpuMo0TLlyEtEQ7HsAbhUCQsU/Jx5gG0MzO/8kVdK8e/IXG8sjDIwoiEuoi2vMBIo0i38etG9Q+nbFbMZFrkVQj452196GtjGRWC4PoxSB5W/pQp9aN7TpOpBNZON/cQsc7CjdZbelAmokYORmKtU6Q4CdphFUJ7keG2QEJ5FpCCLEKTCOKXj57e2t3S8cbUPESWkaPKykq2Sqa+nl4BhDXHz5+jB0866qjp4acFkTP4eotA/qFMqWmTRWkfOU4Vjtp70mZuLK2RB9IqRIobY7xI5RJF5YgK54zd6JihnG47h1KVq5JOwtmS8WJrZXBWWwVlWYfTDqepVAg5YN6s/XLackFVd39Cc33TmwljFiaS7erqIlOs4dhqg71AdHQ0cQYGmuY2Nseh/7pz5uyJC1JvOm/hRSctPWn/KAf6XCKl/VbutEY6gTKxJNpp6EqX3afRfQy7Chq9h+xXaRkohrW7NphijvWiXBt/2iifQuvsFMKWcZHaLItJmgXuYdRxrvwv12+UcdW1dQZvml5qmGbZwfYKGNnU1FTaunWrWGZnJpFB7SD1DvRu7qqtjik5XPSfD06eO5w3a756H2dP5e5ThUwTLzG8ZRraUr65C6kw7CxdN0A+jZjk1NsFUpM8hNbbTeJzrX01Wy1DtIXSYMqQjqctbkq6fa3sr/3Perh7NdXck86nejrC10ZahDYyRlivkW5356VldTs8AwMD7LaAyY8AXf+CsXCFeJgF9JsbGjadNfWiSvcp2lOIEHs5azovn0CHTOTi8EMGQouDUouJEd/spNRWWwXycXpOlDHWhza7TqHiuam9VVv23qUb1Z+xlQZLx2zXlG316ja2i14jDOvuYowWL178aqOE7f7o6+uLWmYHVq9M5xqdfL4ERhGvfauztWV6qSyEbjqFC3WyMCq38KMq+2Cqd1ZSoaGNsJ4zpWIDF7pp6kOnIaMrDgF0LHPTD/eKzv719s07n1RV3JWX373LXb1xgzt9+rQe1o+Szs5OtkUr0W1sv74ZCD7vYklNLi4ubAlPbEuKbX+yPbWKigqRMNPzUNgDfgRhMxI0eq0tqqAyTyUVjwsWVFjqMNTZBlOjQ5jwuVsolcakPLq2YdPfivMKys4UFJRqa2pi6WUGYztOomNlZmYyGvpSqZSztrbmMMJcfn4+21AXt4JHIsydOHFil5mZmUiMWfPYsWPE9oTxlvSrxMJCHYsefn2Y/nULasOHcVnlW+086bFD1GCbrYJXOU9Rlxp70f6ktEfUPfB2R38/V6VScZU1NRycl1P39XODvX0GGFkmKz3dRvrwQ5KUlDREmBuR8JUrV7icnJzvSHesXr2a5syZI5aZQw4jrBVjMy9EI5lwXX19HD1qH783MaGrRCKnO6PdqcjClW75T6O2lgcfP+98yqlUKsPa2lpJ9b27bIPEQOC1Eo16UALjiJ8lrl69KklJSZFAfiJYmX2+EMOaRsONtKH96gMLKuwackDoSSTMQt4wwhrdOR4dc1qNWp899+LFC5eaXV/tvpSV/bdLO3d+01dTo+zh1dwACa992MFyS8RIH4P+rp7ua9JvfkVib6Mrs1kZI96IsuZXkhB05yYQLua1muuw+I2Bvv7vYPcz7HMWcK5f3X8Ow8k2aEowj77OEsCrT2cCL2Lokxj6vYa6RUAy0yyTwRCXEQn/6/g/Ov4Hoim3jSgMJ+MAAAAASUVORK5CYII=" },
		["Cursed Dual Katana"] = { slug = "cursed_dual_katana", b64 = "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" },
		["Skull Guitar"] = { slug = "skull_guitar", b64 = "iVBORw0KGgoAAAANSUhEUgAAACwAAAAsCAYAAAAehFoBAAAKKElEQVR42u1YCZAU1Rn+u193V3fPtD09M+k5djLHbmZnZ2rZw112N+xV7C4UeJRyBFxSGDCwQOFCKEEsQIgXkcOKcRUVXYwUl8VlFeAGiSQibIUoImJiwGgqGqkyKQmVGCmY7vnz9+zigUmlKjUcZfmm3tR0z5vp733v+///ew/gm/b1bhzwPL1z14gAK0y3ZwaMuytb03sgV/H7j23vi8dQNs3Vos93dWAd6CDkL1msq6is41+ulYewbs8Za/iaTTlI1W82JBlKiyJXCb2MF0vjUVAYdy3UTDnVtGw7+l44ahm7X7Nqp05BkKVaQ3WD16UJVwNeUZUY6BU1kXhrxweBvqNovnDE4p/bgcbelzB943UfgCLGB9eBu9LMCl5RBlJvMbSMe+v6F17F8sffyrI52zCWbD8LEJxt+gLfDgeLnOE8cPwVxcvCIRP0cFnMH6/4XXDbaxjbdTwb71xjq+3LzsuiNE7g2cDEOAfpZ1q/MmAdKDIPGlTddPzGx/egseLFrHflvvNDxs1G0JJ3hAMmiDwn5Zn9DOzlBOyQRIwJjOeDBIZzG8Br3gOBnQcxvvdI1t+z6XzJ+j0oB0ObQVZA1w2Wx/rVbHKZmkBkkV59kgSZaBQg2vBEx/3PYO3zpyzoXp9t6FyKEG59meYVHpDqBRlcocZTYaDu5kQ3CIpnNSx5HNtfPWWFFu625K716PWX7TeD5YLP8OYlw3EMvszw5YOaB6AqIqVTNgHksl+VdkzPqr3Hc5Gdp6zSiSsRyr7/Oo1xuWkMxwThymj2olwrKxIoqjzPaH0AUxOesquef8cOPXkQg+nGE4KZiigi70xNGJjgpQXKc4PtK0+iK4/uEjW3Qp9jI9KVN56FBZvs2m3v2pEDvznn27sfi1IVG/zxFEiCKP6Xkl3o2OdAZAIwUQBecAKbc8onyz+NvjL9PlBkaSiMmn2mZsU2hF0v26Ej72Bi8w4MrtuIASO0KBqMUwLhWCEBc4Mg+Iv/jYilkIcA9WucpXdu5ifAc6RZIk0pKvcl6z8q7e3HwEN9VuLu3bnwnduRl9Uf6/5As2kG+eLiJAwsUCGsFL3cugaG7gVZVAZcFc9dmLsEkv6GEC7+KDB31vsw/qbjRiy2EjTtOhqpeSiDiZVT/zJs2hqM/uyQJS/ead28fCNCsv0xVSa5OF6G/ivfC+T7BkTKOFmUpdG05NfmfStjtwiKdpAT1QPgDWO0/XqEiZ3omj4D5d51CI+uQbFt9PswtOl0bfdmTN/Wa5uLNlr1T/XjqM6pp8Ht9+oeDQSRiYUzqcyZOb28gachHPtjYPIchGHXn6bvptPXJwRRQ+AUpISV42U9B4KWAy1gw+qVWXPndtvXsw/dq3ejb/nWXOLRvdi+djcWL+pBtyRMoZIMkqKSaoWCBRdP2R2IwWshXIUsXocQr8mBP4VQWolC1TCEVNriGxptKVOB4AsgtLRjaNpMhNvmIUz9ERbfvsuuWfJKLr7gl3Zy0csYq295G2S9xWt4QBQG2Pg8hXEFiH5eAEFwokbcQt2iWzbjpBxM6rRK1j5p+44dRdi6BZNziPmGBgSXD5vGTsLuvjdxxMNbMXP7/nwPLXjOity1HcGtPc18fogUhUUnID8PsgKlL8fSMcdTMdGkiD4NvIjMF8iZw4htVUJYtggr9+5CdgcxOnMGghTALYdP4OEs4qP9J3H8qkM4ZBrp+e5Hcql9b+QSk2/9FALBhkw8AcqlqLncQBoD0L2LjbJyAqlbUmkGTV8xkjFESCRxxFoCVE6SqKzGqmlzMD7uVtzS/yEe+zvisydPY+cjmxDGzkJ+/qps2zMbENIVG6LEsgoX59wCNKo8vJNPIRruC3UMJw3HLampCd3VTeRXgwiRBFbNIjnwGvY8sxVf+hti5pa5WPnAWrzj8Hv4h/OI9218EaFmEkJRey66YGGOMsk/iIk6p8gU2tlwOtV+imiACeNfb9lMTFVV56BjBMptrTj+p6sp+NIYaBtB2gzjg71bsf8U4qEPEVsWLkdXxzicsWUHQnM7Rm6YTJOtQmjqzNbd93MaL82j7qygUFDEiqIwVVVBNMxVJAcbSsr/aTa2IwSD2H/mDFb8YAoKQ+vy8pi2YCn2bO/Hl94+g29+gjh5aQ/S1pJ2u27kQiQnVxRdo2faysguW1LkMfkSfkFyhWKY/KjoZApq36N+DsLhc8U33ECAizDZORlblixBqK0lwBKa8Qx2r3gClzyxGfv6j6MezaAyczay26ajp7GFAOuoeIMWCDQJUV48KOGCbdn5L5Y5TtLWe8wIARMs8PgxPmYCgY4ga27E4Nib6T7ku4vp6FVNdMawQBEKq5Yjv+J+TM7oQvAatszJyID1UKU0YCClcQUKNjkvYXr7jvOXUjjyChg+Ci7ZUn0hBN3AUGsbcqOoHI+8DuWKSvIGpQjRYpTqKSC7uzG4Zg3Cvj70v30cS+cvQigus1ROQgnY7YM+roAHIm7ju3I49q5kFH0CoC6DZOLPrCKD+sL5OW5WV55NJlIeDlF1ixHTUyej3j0T6+fNRRhaQyzKKPJqfmLp+XdiY++6HMQTlotXbQXkh/NQ+ULq1xNb66sfiVpZsw0hyrEe1SqbMxNT99xDeTRNLNHyg0DAOdSIWb62hhguwY1/OoErD+7HRA2xLOrkMyhX+8JYcddim8o4ks7uVXjHM4ussMbcFd+qJOosiFEGCFE6kjUUNJ+j4XyA5YuGY3oE6pyISl0DuocRyHAUw83D0WhvQ6im39U1otTagUIqfRZ85mkyyet0v1cLhRz7LBQQsRLcIPhLkBP19+liN0XdSQJsC54oghJAjifAIOalIevEpKKjVl2P8qiRVPEqUGhpQqV9OLpDRVSuFRtEz6dgFJ1NTqEik6x5LOj1gMQVUBK0FXdcehu5noiUl4j2k/ikW5wKZ4HsRY1zkSyI7epqrFi6FIWSDIFnyJelbaO+4TyfSFqU+mzaylu0pSf76QRqMhtoGJ0Fb/F0r1t1ZFz40izAIA3RxNrEpFtzEIidg+JMVgiGbUe/viWLMbBsaY5GZJkvlANpgPXgQ+R5730QpQzJIpE6QlF8TNQiqJolxLh/vHNSyQMIBfY9wCSOG6j48eSzma7ZCOMnomcuObNQGMHwothMuh1ai54qAhaLUcl1/YL6/Xpr81FIpw4zVb5bNXQFnPMzkf0WRPevqftpv5+vS4U/rRs8sAO30mXWVp1UhqQPgel9gEQzX6CcDLyCzBN4T/Ya99GoMflZcl+qOV/cWKpfqGyX7tDBeaCDgQm8JMmM9mBc/pCMZ8qHgrP7cMc+phsTBosjP6ikC5DY4Cf+4ip6iU+aaJ+hqI4ZItQUhrw6hLn9Z6CsIwvlo5Dp5l8p57r/x/bhsp875akVHX6kwA/FcMbZqiOXGoHM7e0bXO0re5z/H0/4SdW8IH9LkNQdJIteUXLPINmELgjoKsT8Tfu/278B/IVEfx+EY8YAAAAASUVORK5CYII=" },
		["Yama"] = { slug = "yama", b64 = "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" },
		["Tushita"] = { slug = "tushita", b64 = "iVBORw0KGgoAAAANSUhEUgAAACwAAAAsCAYAAAAehFoBAAAFnElEQVR42u1Za2wUVRQ+M3NnMzO74z5mso9u087sut1u7QPSVhsgRUERlUeEqAUiKOGhQREDLi/FtECDpU3LIy0Ri6YppY2CxoKkEIwUFNCSEjVp+qM+mhAxkmJKpN3ubq/3zq6EH/41O4nczeTemfnz3W++c75z7gLcH/+T4XV72Eg4H2wOGwBHHjDkZ+LBKaoLnC5Hea7mO8ew8Ej6OWs6pAhZGHKBVWbZGZWl/UNDnTgrCw5RilnEI9MBliQbEgSJ4tv1bV8vvj3ak9A1aAOWA14QOdNJwWl30LkiumXzBMY43nF0Pyb3b9JNEObNAZhhaDyxDAWlBzR+aumUwes3h/FvI9dx8ZSyH6hSWI4xS+DdxcDxJKR4d2HD7uZPcGdP/8TazQ1Jr8f5qGyzGO9NowOXS0Uh3U+XldHaOtxzpW/ipTfqMess7tA0D/A8oNTGzJHZmHA4DLquCxUVFQOTODb5zeXzSW9OaBgYQeEtCMyD1NAucD6fDzy+rNa+/mskznBse/UOzDLwnCTyIEhWBIxJ0q/b7UaKogDHcctaDrdRsONdJ05hUVbrqXHQYEt5hTkI5lRVpbNeVVU1QsAmBn+6jvVg6JIWCIKmaeaRAgUiiqIBSg+Hvr45egvfieP4wsVLR8m7kB4MgOywm8okEOI58Hjd9ecuXDaksHvPXmyzu1bYbPa0FO7JepnkmegVWSxGXl3S2NRgBFl3Ty/252R/8PicJ4g1S5wRjCyTWcDpjIDCeQHwedWS2S9s/+v0d7cSF/uHcXZ4+jW6l7RBmEa3Rm5ChMKyadMGGs9gvKpxMD61sioOYmBKOnGZwyAYjmX0nCzGKiCweKZ+3nr8Mn7ryO/j+c+2YlG0vp6dnZsCaxZuiWZRKD8EslOu235kCNd23Ribt5JUYVzp+8QbgOzDHM5AdYs4lrfQuptTV2/ZeRDvOYXHn4r2YsWXcxF4CeyyBBaeNQe3bq+HL8wP0OWTz6z/KNHc88fEiuozmAks+1ngQRVTMcaZJc6Q1+cBJDqK5i9a8ue+L3HyxbqBZLhk7ihw/hK/V6X1IjJFMnA6FU5RJHrjKZr56q/tX/yC1zUNTvgfq6Pdw9OiJIDVauUzWYGz6YsmfRSJREgTaRMLigqvNpyZxK8dGhovn7cOgzXyit1u4Mwo2H9MwRiylTBMQMlZZd0d3X14w+EbYyVLj2GWRTU+nx/cqpK5GoFlWSBFzANkGXap7gU5mt5B1g/6sj2dF/uH8EgMj61YvxeDJdhK8wDHGoabsQgzmMrVcg4tXbYkRrLtpZVrNuL5i8vGPv5sHx4cuhI/ebodu31KW14kCIIgZNx2OdrJyjZlY3tbF365qmR8/eoZ8cTYNnx7ZEN8Z/VyrDjhrCg5QNPDVDYZNweGQ7SB1PmCgmlfnT2xEff31iZjw9MTgxf8uKwka8Al301b5qhteZ635BcU0+Xag01R/P3Vk7FTH1bGe9pmTS5fteYO8IJxJkaEm1l2qR5JL4ZkWaa3z9fsrhmnLU5dfQPu6jyK586ZHdMD2g0OsYtMwTApwnnJKtLl4h3Vu5IE7GR9QzN2Kf6a0vKHu2fOmn2HlF7lsihl9sSRSIB+Xr64qBAIuwuj0WiCgE2+V0cqLwZtDeZFaCdMTSEkW20gWoTMBhkByUsisVVJXFC9c9dECmwTlu3qtnQHbJrjUOMYLi2DBZs2bUqBbWzGhPat4aIiCOUFuZTpMUxGZUABEM2SLw40wja8veNdA+zephZSyLDvkG4COB5xzL3+nNHai7UQMDw47NB4tL3W6HIPtBygLXlNjhYE3oLMczSTopiexnFATGD/j9da8afH92AC8bBd9YCWl88StzPbnyXUUg0JP6Q40bHcXNd5hEAzlYP9a9CxhGXVDR6fl8wKmEsG98d/N/4Gy2+mKAig92wAAAAASUVORK5CYII=" },
		["Saber"] = { slug = "saber", b64 = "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" },
		["Rengoku"] = { slug = "rengoku", b64 = "iVBORw0KGgoAAAANSUhEUgAAACwAAAAsCAYAAAAehFoBAAAFHklEQVR42u1YbWiVZRi+nq/X95Pz2bt5Ntzs4ObUc9zQeWS2DT82OpOIlkwyWx+kq5hgFEQFRT/USOyH/RAkjK0fCxT6QIooYgTSHylDkIoiqH4YWooaosSe7uc9my6IfjX3QD7nPC+H8/x47vd+rvu6rvsBbo//5+DmwYAGDjbsSGV9wMKjR5azdxf5/o+R5blVzFVYBDzaE2V02Q/HG2zOLBgHl6rUD1zakYv/zAqsLQSOhaEyxsA50oCTB756OpvXW4CDJtt+JiXsQ4LrCxVEaAXeXO8F+u58/HURWABB9Sc4sy1eKZQEE/yxBwG9K/CvFHy1st4V0zCxCrVM0EQ9sHwJw6Un8/V6IzACl3DruXKa3iyBrfkqeiom1wFfjsSx7gpT403JixCgCQnMpoApEqGSM8fhEeXpHcI5HSnpebUouTWRsloGFSEXbcDDvVLpkYX1lynLHQh9QjSX9vEtT9R3OfHtxdG4Thc5f6LZVF8QqOk1a3DASRhAcrsgBZwaikLdB4wx4RA+PCG5RZSbQIFLwVwfZQqy6oe6PxOeot8LWOAnq3zG+VgiZmq6kHb1Et8OhtHFiLHSwjCEch3L1ExQIfkeCkBPq+BX78tl9Gpg+7SSKQuLjBIoVaEC/Lwtm9IlV75eTFaEZYzAjAAIkL9lAdiJftfT3cDHZMrgB55VQlYLRkpOE5TNsW7f0z2p1Hf0OwNF0kucYJurkbzGqS9WqciGU9GFhsBpj40cc4KCTRRGhkYZU9MIbClJObU1nZ+iIhs02SbcKl6TZGv4VhrZpepfSUp2YTSf122++3ydWVSUWUKJPXzLDCPAdA4xze8Hw0BvAsaJZ43fNZhlNuGWJ1pFcbUAn3eHod7gOJOdtBCm0ga3dpkE83EMMQAT9yuuh1z5gyfEHWnfhx8G8945sL+RqIECHftSYO96z9NbM+lzXeTGQLJrxIFZA4Fasc94hKeo09Wjmeh6zGV1cZSGE/pWyC4TQnhKKcSNTRB+aDzCwDLOr+2O83oA2CkIBk4USTXfykuOKymcYh5HusvxsTAV9ZBjXEue9uJILqvLku9rrUmGvAma2fOW+1mPmMBDS4DK3tFOfeCBxqm+DM5VZaAHVDjuui4ymQwxGL0Zm0HNHARsNvI8j9MxC3MJw/6JLQ2JqtAELYrEUg9VWz/VnyzSV8bk1L2rGs83S+rWTTvG5dyLGLUn1KVKKmhx49j/zSqmqaMZ3nLPF/rYQq0n8vqN3RW9VBmScOmtvLnn2+Y6sb1SLnzoKL7J9xQda07OFk+TbyUF76h0waXqr65p+uDsmc/0oWe6zw51YLKQC3amPXbjumHORzmNlv272vV7+zeSucZgmF9M8ab4LK7lRq26KiVs6O08euXMhD74bN+5TFxoN9ZhFspvzWi7M0JTvRh+aduS85ua8Q1tvhs8MVWESC78VC4poL72zNtnTx/Xr73w+G/FHCrVzQPwAl/evAO7RWygXC+5m6XxTjZbp2nPEzNI7li9CpW1a7CitOzwryfH9JFXhi7T392O45iuQc2X5PKajeXraP9rZLxPUfEdIiOzmruuHFwXv//LyQl95MBzV9ub/YHWUil5Ty7mV3QT6qSg9xB9/UFTp4Dfu1rk5PXJUf3tW5s1pDfcvKQNDY0FVbtIsMCAJVHLsAcqeoR46qfjr27QH73cqftT2AcEtFi7Q7DnGtQMQfgM06b+i71dK/aUljYN31UpU4GFdt2A3h7/8fgLLTLa4fMm/j4AAAAASUVORK5CYII=" },
		["Warrior Helmet"] = { slug = "warrior_helmet", b64 = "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" },
		["Valkyrie Helm"] = { slug = "valkyrie_helm", b64 = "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" },
		["Human"] = { slug = "human", b64 = "iVBORw0KGgoAAAANSUhEUgAAACwAAAAsCAYAAAAehFoBAAAKPklEQVR42u1ZaVSTVxr+viRkgbDvAoYlYQ1LCGsgJGyBJBB2SCAgi2gFBFTWgrK5gbIUFQUBy1JBR8SlCiJiwQW7oY621ml11Ok4Pdr2jO2Z+TF/Mvd+SWzkaGs9ozLn9J4T7pqb5773eZ/73guC/JH+zxIORVE8DsXDDywvbbA4FLe4Df+ctiWR1MAcbHSNWst8c1vLfHLtramGSxK0GpCvm6HjpSFJe5HUUVCY5sif3CdoottQTdVUWRJg1TB0tQnIVHfUdh9XIzN1nzjExmvfRs5K5aJw+KVhXYAE5qlRtJCtJb65sLy9lJ1als0UaJNQ5GBzaKWejhLskrAxVAOY76r2W5UqoLEFHGv33jr/4uYNQWI9MkJ4fwuv0o1upKeixZJQBgxw/2Z+lSdD16mvMajA392IhsMTEH0qDj+yI7TayoxCWjIWVgMe3BpcJhXSmAeagkoSI2iesI3lYmLW38QteZHkvS0OY4Br8pkZxRluCUEsM/vTXVHtNEuy/qGd/JoUAc1vSUkbQeV0bnRDi/4m3gZYLpS5Cj4bFfdsyGKKf1kYil8KdHhqtXSRXfDHH4gHzY0peOVClISVCe3DwGFiqkmftxYzwFybjEPGO8K7rx6OPR4dtMybqIVHKCQCBfZlxjoEnO2ObP98VDK5Nt0lSel4bwG0yttRohaCzPQJxwa3hLQuVgAyEUVGWkKLYRmohMFXJxL/XCp3TXorllZrb1MRq+jq4bhpdTP8w/EyM2te5yPjsoxow81huTvLfORG+kTQbkr/bkZ6m7GcqqMCjb5J6+LIJDxyY0zy+aokpzTYoEXAacF8tIVf3VToUXJlWNT9Ub/waGclu2x4G68e9p3vi55uKPTO01SXN+FoGGRnWx3T+1Oyezy2qYOS0wgK44Vj70W2S6OsSfPD4sYPd4c1ZEtoehPdMR1wTFdt8DbA6UOqhRPekO4q6SCNWs77ZkJ2y8wQ/0x7tsQh+nRX5A4rM23ExV6fOHtA1B7NsWTBvvVZbslfHku4qatDUO0W+ib4i8N+rbM6oHHugHBSLWHAwlA5MJkrkrkIt5d6Z/TWBxUlR9oGqr/rxzSyeTiT8SjIy8j+jRwmKnHAFPbCQOx0e4XPRgAT6a4LjicREJyKy5il+5r40q3FLAwsUUt5uBjposidibSvSzKc01QLxb9mh1PuoYWJNnp/KvVuWrRtBGy5NCQaoVlSqOpleTJ0qPVFgWI9HRRzxII0Jz9gaQ4sT/cIjg5v43co/QFHeN10wCwV7m/p9vBc2j0bc22Ss52uxT9mpHd93IxN1eNSBDb0a2MpTVQyggFuWedb01rBKYPlLWtZRZ+Oxs0TCcjrjzjBFmI/s7nIq2xuIHYCO81i7Lnfz0lvsl2NrVTejwIlAaDtmBQSjgjbGgq8W8/1iqaUOm3u8HA65a6TrYHpa9Fj6BgaU0IsyGejkvmqXLcs7PAoYCZN749u9Xc3o6nGo78MVvK5PNu95NFsxhU7K6oBrAMLf9RQ4FmoaQQI/JXBw6AGypRGcIOSiXiicrtpft9OS+9YGJPxFsYkausGtrzrXb+SUH9rK02L4bE51IDd4mYPxLQVp7umwvqm1Z5Z147EXyOoFBE4KkFjF/GqkxT9fWKgSjxfS4ahntbT+icjkllwja+G5RVxjnxwQ+Y1FLJX0210TNSUWBwrr0l1in4nxTFhYAu/yhrEFbraeOTbs2m3iqRO6eqxXs4mpky6gdHzDqlfvf1am1Pwe2qDU5PCrTh5CQzRdzNpD091RZzkehs7dW/ivPfFeOJFPR2laXrrg7N8mcYGQ9tDC4GDUV50KgLeMhsKvFK5LGP74e2hlbBNLrbjP5mXP5EJbTkSvnXo3dOJNy4PxYyznPWtalez8nPi6T4qZcK9SLKwjpVJTqzz/eLG+5PxM/cnkxauH4nbNz8kHLgxFnflRGf4XpolFrsgQq7NstJMF38QTpLPdEfXaHAefdYIKArkjTCyIwzblXWZriG7qwNilbGybcTtk0kfXz0cM/v5IUnr/LBw94OplE8vD4nb+uoDV4BAylxTTp9rjRC2ufmqZEZETb5XUEyIuX5xpicvwN0QHKtMr5p8j8i1MufkErmboDKX6eXhaIhdLtvKfcvq1rBWa861+BSrynMX5iUyBNj4Ct/gvGRnW6WmKw2QEmXvkhBm450RY6/T18iRnO0RVK7Lcvd/ITXUAbmrg6HR1mJPYVu5X7aYa+UPru4+IIRc+GFOqvjxglTxeFaqeHAmWfHF0bj/gBvG7ZEWfltsyDLPxkIv0d7aQLmjrf7ThxQQ3OO43hZOgA4JnZW+Vad2R+zeXxdYN7yNu+Ncb+TQJwdjpi4OCM+OtYd2J4bbBICxdgObgzbsr+esD/Q0Zbz0LQImhg3F8HhnZNuTS+mK60diH28rYa+vXukRVpjGkOyqDiw93xfV+3g27T7s/35Opji9J+JIVZ5HmO0ypcVWSOjM9zcHxx9s5ibkxDmwa1azWCskdkEFac4C4ISR2XF07gqJA6cecHusldf7w1z6v3+8mP5zTjyDs/hkfZnwEZOF8XZ+78NzUkW6iMZRBi8mREAJTkUOM6Iq111cns1MKJW7FPbUcVrmh8SX700m/214a3Abg2aA5ifRXU/uCm8F3P+0udR7U0WOG2fufeGu871RrRcORLfP9EY3/2knr7hprY8vnBsc3c4PzqT8tG9jYIMq+tN62XgByw30KMjCqHDhr5NShZv90wc90q9919yEAl+A8v5yMuH0zTHJtcuDoqnjHfyhJ5czFTX5nrLFISUABQMjYCSEDOundof13xqXPKDqkJCXfnhRDYJijpztiTz2cDpVsefdgJIXjdehEADvDQzkMbaiwzv5H9w6Fv/Vic7QgRiejSe8lcA02y881dvA7VF9BVqOBJySBHaTCHKsDjsmusJHbhyJvUPVJr48YE3BX5noGPkD4Oc3HyYojraHfgA8Pb96pbuodpWH+N2V7gV9DZw9FwdEl+6cSvzp3kTSo9GWkD3+7qbLFs832sJr6WvkNTEdtFFrCyrleb8JOB30eFamGNzCbfzdt2vVwjBZ2rGe/c79Mynf/3hBpvjXxxmKn+czsBx+/g6sv3Ao5sp4R1hjWxk7OjPGgR8ftjwxW0LPkIvtE+NCl/uCEJQBKHKvo8J3zdcfJt0EC1uY6Io4vrc2oK6xyEsOX4zG2vhDP83LFWDxFy1NyPhXek9WX+Wxk8rTzLw8xz0J8LCiqdCrGjjb6iwJPUjEtTbp2eQfuHcjJxE4lWx7KTsHONia5lJ27dS+iM7Z/ujey4PC00fawgY7yr3jGgvZ61nOhsvby33Wg9vK+MKo+DpQmH9+OR53d2+Nf6OlqZILr3wTgaB/a2uA0xBfxol5Pha6+tRnHZ9MwkHdJ5sYkv63/xOBUodFUSAUBBMSYEgI6xrbhkV3BNUHrwwZCWpaaeTYWxycQ/WOgWoAJSyp/zrBRS+GA+vPa/8jvc30XyHI9D/VWBwgAAAAAElFTkSuQmCC" },
		["Rabbit"] = { slug = "rabbit", b64 = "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" },
		["Shark"] = { slug = "shark", b64 = "iVBORw0KGgoAAAANSUhEUgAAACwAAAAsCAYAAAAehFoBAAAObElEQVR42u1ZCVRTVxp+2RMgJIQEgoR9kSWsCSRAgGwsCTthC4u2CCougIpaRBHRCAhYQFwQZBNUFFkUBUXApbi008XWpdPpWHVsXepsHadzOjNnMveGPE1btWJnzpmeM/ecl3fffS/3/fdfvv/770OQ/7dfSMNgZo5fRMNin4mKx2Fx8BoHDnh+2SL+q+vD6AUDggCJMDg8DqMTEwiIhfdNjPAIg0Z+0XrwqOjwBwf+CwbxsAsPwwX/bDPrBcS/QCE6YSkkBNlXGZIy0aZcrQix8vBxNZsTwGVy3B1oxjgc9unDuBnBcAYr+c8pHIv5/uRkIg7xdjWziAqew1+U4iLr1IhFPq50xNqCTJtoixq4P5k+dmdM9dEf38l88vhcxoPfn8949OV46u0PD8dP79sUstHB2pg14zIYRBlqPXdHqXD9ewdiTlzoVLYsTXcJgNoBCyJABb2GZvXmAye5gO24o1Sw6tRuefPUvui6QzWhixeluIanRtgx2iqC8m+Ppd79oC/2PU0hb35MqLUgnG/pKhNYuYr5bBcx35K35k1u9r0z6TfD/FmucE4gvOaPF9TaO2Opf9Is810RG8bhsZkU6g/ej52tZhEvF5rpewfjDvzlUtY3NSsDcwvVLp77NSLl1D5F86IUJ5+eqrADN4eTP85NdJYbkV88f0qEPf9AdXgp7O9eLyz9+pxa+/6h2I/83Rkm6DM2bGPc1kL/pUMNsmqV3NZ7VkIDcXUC8z2YtLwkp7CyPO/Mo9tl5XUr/XM6KkOWHdoWtvbmcNK1nqrQFlMT4tN1EghYEuz4uTEYPA9zC9hn0QmYTwaSL/A9GG7uDlTq78YzntweS/kHWGQQ6tbuDqa0O6dSb0x3KSfzk52SRpojGhUh1l56n5+d0GijGhOQvCRn2dH68AV3T6ddrS7mrTOEMXDAoERUchv/z0bSzgd5MxzhNfDT6kdTqQ9JRDyyMsd93v2JVO3VftVNeysSFIQAn2mrCNl5fTDxDp06s3gPRxpzV5kwTR+Us3MNCF3gQOEHGXhb2g2EqDFYGBZCFOyH+Vs4P5hMPznUKHsLXgf5MB3vT2Z8UF3kmwivtxb6lX85rvrXZ8dTHwR6MszgGITBawNx755olg3DawIeQyEScAjXmYZ7bdQg4Ge0VzLfc96VA3GnYN+YgkecbUzNwT2d3EYkDHK6JbqrdoVvypo3fcLh4EizvO36YELXrw4qq42NiMjq+R4Z98bTtJ+PJGn76yXNJhTdtDAIdzw8q/57IJdhhcxgNO61oQ3VHpmIwXx8NPm8hyPVPDXSgT/dpTgyuity15o3PXXaW5vrndazNVRjy6Ygwb5W5Pmxtsl/vpitvXVS1bm9JCBCZ2onGuOLsdTH1wcStL89kay91BN7XOTHsptrZ2IEAvG74zvkx0lE3eug1WavXTSDwVZV6L+guTRIowhhO013xxzLjnHwFnqzSF0acYUdm4QAuOvge5g7wWdbNgSVPphS36ku9l8QzrO0RdcOfxanuki+PJP+4PORZO2nw0na+5Np35bleyuLMt2S/3olR1u51C9X77v42bqBLiAAPhK7NwszP+xPGYgJneO/ryJo6/EmyY6CNHe7BYmOYcCfSwRchs3BbfJ6c1MMMtGq6AXYfKi+RBAY5M3Ez1gJi+pLJ7S/m5nl4TrJznvjqX+7MZigvTee/q+0SBu3oQbJsbvjGX9y4hgZzcTQK/gwxuDEdaYzz3dEty1UuUhO7ZZ1OXJMLaSBbJuCdA8lwxSHASbd7zfXzGpenEPYng3CwuFGWc/oTrmG70FH6ksCVfbWVBaafAxS8VP/TI2w9fnoSPyvvppI0x6sDm1Nktp6fnNRrU2Q2IYZxs5PygzTe1me1/x3umLbZYFsF3trU6Orh5XHrFhGT192uE5aWzLfQw37jWsDMx+dTb9TucQrq6dKXHikNqSwrkSQi06HchIDPgGJj86CwT4s6s2hxLsfHE76Kkpozrw9lv4IZFCFgf5e7M36GxgzKg7Zv1VcdqAqRLNpiR/7/b6EWpCpWtH/gYy0/NA2caWFGREBi8EvSHLmlS/yjmmvDM0/vE2UdXS7pDgn1jEKjXgDkvY9hgPgiwLPq9/gAmxXa+NCWdafDKjOhvox7ajGRMTBmkr4gWwvFlq/escLHRElp/ZEbmrfLK6AY3HhHMGZ1pg22K8p5idKA604sA+yFatprWDe+nyvuRc6Y5rt5xiZGbAzBGZEMgmHvhZjTichaEgH+5hzbgyn3VFJWEEju2JqV2S7KH8zoroLSNTjhjWB61/K5CDd01FK3LMobVzDX16Uxc2G/am26F2VS3kSGwsSoWNz2Bq8/qUAKUwAni6uLg6MBem7TC8sDlXBno3hSSC7kdAXl8znxmuW++XBPs0IIU91Jo9WF3JVvVVhmV+cVH1zrj16AsRO6ujuiOaiLHfZTwUejojHQn/FQ3+e3p/Yb8PCm8aG2/Afns06tGtdYKzIz4LZtSUsH3VLlhkeOVgTvn50d1RvgKe5g97kOpMCKqq6fTrrXYgiaDpeku6Wc30gfn/lEm9ljIjtBbLj3swYZ2b7JmHV2XblcZrJs3gTejGZLxRW6M0kGV7XrAhc9U5n1LFYsSPSVyPc1rhWoNIU8hWtG4NXNr0lmKfHax0JGG6UjAOhG/RjujdaMEiYyTZl70RbdAebQXhK+IGVsmJDLW2bS4UykDQ6S/O834Dj1wZTzor8mDrsJhFxRPT5F7Yty/yCWsqDiuVCK8/6VbwiwAW0LRsEq7YW8iIvdiuOifkWdvC5bo1oDUjV+SjIE4B4/fXSjcCX2YaQVLrAK3P7asEC4D65tpYEC9QVe6slRT6uNE7NSmHQzeHEPjqVQEmSWgtP7IxsMsiyeOhQLyufdDc6KkXVIOv888nlbG3TWn7F3o2idYtV9nLAwm6CoOPpQR1oj0x8Vo1gsSCq8YaADxcB+G0DyGQeW5b5JoX6s93gOMeCTN1ZFlIA+wD+itYv9F4E+xsL/Jee2iWt694iygNZ1PpVEULXxAFWrjIhx5VthkHOd6smUqUsz1tj6j/UlwSU6DVIft5kkJaC6Mfqfc8HIEwFKH+C92wIXleQ5hYCuLIjSEAmAq4ZMTvGSQr4SCv63wM10qpHZzM6mt4KEPZtC12/Ntc3h0RAMK8i9FO/kQRYON4aTb8fIWBane9QXr01mvIV4KtkvdBErEEaQ/swFcNzcbZ71KGasJJjTfLat3K5ks+OJ13cuU5QpSf5Du/3xR8FJepT0w41Re5bku4ewAL4DojQTrDYThMKFvM8fv6jRiTM+KBCZO3w5LJamxXj5Nu+KagOaEB7Zm/klMjPco6Br+F+uGrgLLj1C/3ixXwmbdvKgLTRXREDR+pEtRsX+2XBR0AW7QMFrWMg19x8rr0pnUGjYK/sj+r1dDazHWyQNQJrJPywvvwJ8j6zIvs5FOyt0bTHA9vFh1UyjuOdU+laoCktKDy/3rcpuIRjSSHqZcTpK2KddVgMCqZ8oeec5ZkebwCKeQnAIH3zMl5+stQ6eEW2e3x1EW8xqGCsx1vk9Ufflrfy3OmsK72xfaf3yPOAkjz1guJnRTJRorJhkU/uk8s52oI0l9jKJT7qr4GWbwwmam+PqrS/PpZ0I1/lytMnCp1VWGYk/JsJDp4AYU5e2h9zkkkn6fAMwNt+tjmZ1KkJL1UEMykRwRxaz1ZRS1m+z7ySeXMzRpojGzwcTZHZEJ8fZT20mphqU5x6MJnxrZczlZQosQu5NhD/ESThgLhoQY330NuFrmNmcqG1xZVeZRHA1n/uLRe0hQfMeM7ClLnqveUhm2BfU8hTA83uPLM3ore9UlQOsea9gwkTEj6La+iOr7Xxg9cHkMiXybk/qf4OFIy7Z6CJgjlSJ+n6DXCP351OhcR7lS5171NsuTWqap/ujtPVaMly50B1tK3/RJvyoKeTqa4EohrhEbXSSRzsa6GrjEECKgXlVBeKva8tLIWE01ceGB0qHG+S9twcjPvEnK4jWYDwUI1uDKnufnEySTvUGLEHjuXEOgU8PJs5qlbYi+B1+SKfKEBkjhRleWQYZsBnnNg++tPh5E9A4sCi2v2pDcQf13H60npTga8AQBgNHZ9ojRyabI08o3+GrE/Hw4/PpWuBljS6Re2IHAREvh/26VQc+fqQagxA2QrUy/Q7mrpATZTYiIA73X97NT9P4M1yeFleeCWB48Uc/mBDxA5njpHN9tWBFd++m/MdeEkA+hwwMfNqf+KXD6YytBnRdsFGFAJyezTlQwHXXMcFwngW7IUpbkFoxOP0pB225Wq3xFsnUx8BqCxt2RC8vLlUsLhbE1qRm+gcEuDJsLKzMqbMSmh0A2N+nJNssjWqDWiyOyaU44PepxljkcEGeTdEjHPtikE4VpDmmrJ5GX+RXkDi8+YFmGs60hyx57NjSZ9vK/ZLPt+prK1dyQtJibC12LzMLwFuIIKYuJAg5jjPaufneXtbcNfRnE4mywSWgKQrT/75Yqb2ck/MJNCGEdUIi7vUEz8JfFcGqgUsIOsIhYxHjCk4YAm6WaLULuRgTWjjvfG0B+fao/qBFdgquR2nr1ayeLpbsfGDQ7EdQ43yGkBF4+znmBi/UnZ7yb6ELlAqCrxF5zsUDR/3x02D80RFgV+WFZOkm9THlcE80Szt/mI05defDifeuDaQcAlg9fS1o/HXwfkKgMAzoIK4twy4gqudCbJyHldauoCbBeaIz1I6il3tTK3wOMyPNiRfe1MbbaDsp9BNid8jfGh2g83FjkaWBlr6l7zBjSrOdlPUFPurL/fG1k53K8vkAktTw03w53kiTPM/S9iXxib22eR68z13i8ndkW7s62ZOQssmmJCefnoAAuqExP6XPufovxRhXvZxxlAQw0RguJP0v/2FCTPzNen/HwZ/Ke3fC9Fi/Fxrp6kAAAAASUVORK5CYII=" },
		["Angel"] = { slug = "angel", b64 = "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" },
		["Cyborg"] = { slug = "cyborg", b64 = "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" },
		["Ghoul"] = { slug = "ghoul", b64 = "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" },
		["Draco"] = { slug = "draco", b64 = "iVBORw0KGgoAAAANSUhEUgAAACwAAAAsCAYAAAAehFoBAAASgElEQVR42u1ZeXCT95l+ddixOcqRNCmhmzRpA4EGsBdfK1tSdUbnSLIcXxQDaYBQIMCYAEvABF+1LKk6qzOfruqszkqyVMmSK8lH8VVMIECSbneTHum2mXTbTGc3vbQ/m+7sdt1Ou9Nu0z/6zTz+NKOZT4/f732f53m/D+Bvx1/bga9YOUlYW8Cqfq7Cqj0MAUcvBKJxvFDavvIdsYIAOBxuFT4kwpXLf3FS+oPg0hz+mGdgd1fGSIdMwgMibjPxr6/CuBXC0MbbgY96BqFoaTx6zUnxZVzHQdbbDHQmB7h8EZHD4+K5fB5wOewV0Ol0IBAIHwJf3L0fbWvlQDLuw49jbCi5hZ5pN/P2lIvxD3HXs+sRwOXUgNulBQxzEqxWB0GtUeEqKj+EG4DD3zujKoLd6cH5dYfAo+6Ba27WN3Im0jeiynp5WL73csrIJoUULZVWzQtgUZ+EwZFB2LB5A6GysvLDqTSxcg1Ur90AH78f8FpZL4xp6NVpHdMT19OOFFwiat7K0CJEx+3MV7I2xnNenZRgGmKBRqOpYLFYK9f4UIgvN8nQiLzCp2qDgKZjzaxf4ELoT+mp2xA2ov4moT63FjHKfFS+qy7uuwxCxhb8X7yHt23/BLRKBbh2waNgVB4El6GP6DZegYSBDWMm7oEZGy04jVFTeaf0YFjDgIyZzSk6RXfHrfxThnPboK2Nj5NIOECoqPz/4fnfH+8Rbpe0EMZTTpiyNdejKp5xm0+Dx3IGbzFcrbBbhiBh5IJH1lw3YeHeyegZX4lpWZA0cNfMuKm3bidEfdMTFkiGZYTqNRvvXf7PIdNEIhEqiASorCBCdXU1VFVVEauq70eMK4nPinfiY7YLMOOgfvXVEP8Dv4be71aQwWodBItlgGg0DBFNxmEwX6mFpEXw2pST68tb6HDNI9qD8P2U93Rl1H4MKtZsQFTxfzphHJpmoVQKx9qegMFT1A1BrQCiRglEI/0wlhyBmI4K4zaedtrJDmUNzS8gfHHCQnWHjPz6oIEHI7J+uNr/UrVTvR8ZTM+nim7x6yFV8+aQbC9MuwRzpcCRZxOWDqhavxHZIuFPd0IisRJaW9sIp7oeB8MV7tCtsHi2ZCG/sJTs6rmbO/TspFMQGDcz7ZMOHkTk9T3BwTrSnFuaWQxLygltg0N5kXafoZ8LbrkEwvruR/M24bRrYO8jk3ba116NiL874z0wH1Gyl4n+eQZwTUU1nD3VS9T2CwBTdJyc8tPLCWNNoGhifSkytPfquLF5rGSjj5Rs1PSEpWV2zExLZzDmy+MWSm/BzojFNfWptLHZENOz6+IGDkQVZKZ/qKF52sOan3QxprKm5qmEpu5BEb8FBFwS7rHHtv2pHVGN02r19+U83ZDEWlUhZeOgf7SuKypvWdbc4YKNOx5TkXpQNZ8pOVk+11ADBBTkv18Mc54Kjj7xcM5C31pycAxFOzufNVFPF82U24te/tI1N+ebc17eu3ljw2zRQtrvs16AoP0SnsUT/ZYx/cEDDdQKlodr2Y22bALQK15anvaPZW3ipYCMDDE1k1u009/NWcgur7IZsk4RZC111OtR7sKdiRMVbnnTjqCSchZJmyZnY8rydpYFVTyE/qF588UdH/eNNH7OMdrEDujo3deDgrcWA/x/Mw62r/XpjwCVycX9nwiPyAZX4B6h4DKYlBhVNm5Mals6S17Ra67hPYe9A7W8SYfo3byNfzAob4KMqeXkpIv99ZiB4fWMNnalnV0QMgghpGNAzMQBj4K7Q32+rjEo23t8xiMqzbiFXXkLs7Pk4LsSmhZxUrv3o4shwQchbP/nkp7DwOfzV/SSSMADflnl/tAQBp0yAgIUrOQ2NBRvLARbX08byN6QrG5nQt0smwuLPwipanciddiWsXJsY7rGS2kDCXyylt3WyzUXU1rWhYye041d2rsuOEqjzfr4b0WVtVMpfUt6TNfsTarr55GK/OO4iS5B6MwaSA1LIbEybBTno+ZW4HA4hN/o/R9XYz6fjmMwSDB6/OH1s4GumwHFHnvC0CRJ6Rs/eT0sfj9rpHwd4VzSyv10SEf7tF9NhrynVXo7LH77upd7KGZqevhWbv/GqIUMcYz6lTHbQfNobz2YrpAeRHLIKjlopkkn/QcZLb0vNko6H9fUKiLK3c9Neztnik4pvHiqh8AgPwV8Vh2QG7fhyWQ6bN36iT+sZl00QEQO9QZVDecjWhIUbJyBcTNj1nflccK8m/1Ozi5+JGMVIDMQHR2zin+a1DAfDo+SYcbHxEouqi2hJ+8Iqxr3Z8zc1219u8FvOw5Bx0nI2KVQ8HYfGLdyByKqlsaImvQyGuKrqDg3Cg4xRPRt4FeJKAGdqEZ7qREGhgcILdSW38SB39Ee69ZtQl9U4PdxPw4O5SFBykK1I8Ckk3sDtcbhGTvr6aKZapp0cKBoY708H5b+eBxjbInqGx7Ju5jvTDtZjrBsV31wZO8B3+CePdM2RmrSSruJDXHuixhRf1ufhxginrLXP3Sn0P7wbEi4Lq5vWDfpERWyVpYLG6aC/MXdTJSvb2jPPrJ14PIpoDTtxP3P/PJbh0qlA7lcjR8z74e5yBlSwtIYHsNIjxTcgveiupaH0lZGEFX9ceRoW64HxeVrHsF2RHzbnJ//yxkPx+If3rl1ysV+bd7H/6ebUenPzFe203Mu3hgKPXMJHQ3lCGodwmjGSHnJN7TrdApj9viU9XT3UNMnp33dt5NqVsDVV/dsXFF/MaNrOZWMaKFDUr/CFE+sWk3YYjUCZjNXpMwcyDtEoWsecc+cr/XMBMb5GoqJOCT+IZ+cDOjz0aKddyeqaIApJ9+0FBG9lzE2woxbZC3ZefPIydJvpDrLyEi+MG5nQ87BcWZtrCBKaV9z9tey0yYWDyFdCLR/1ach7/bIkcU72/GLAaFj1sN970aA+6MFD/Nbed+ppkP8++H3DmHAdBhnV3ZDXN3YWbCxxpN6NqCBuIOMYV/OSpVm7WRbWFsDaMLDKAuoswYm2jJaZ64FWosxLdJkE12Pen0qbyb7phzMWddAzUfjWuqmaTc/O26mLY6bGFWTDv6RCavgZt7CF037xJeLLv7bJSfFNB/kPFLytUJYSyZElLXPTLk5b86Gn/vS4POPwu6aWmIjqXk1YbTeQFJdOzjnby2jHz8W1FI7Cr62f1acJYFXKSVFNcxPotuH9jfBt5MGCjuuboYZj/j96xGJImelABqix6Z9ku+Pm8m2rKnlNDqPXvPyvoe091DJznVf89FHEBjT/o7rXlnjk+iOPZTBRNUljJNG8KT1rAdyZt4Vp6xpY84tFaWx7puGl5rg/IvncAirCacsAhi3SzrnnPwfBvufEiAJu5oz0+YDGpoirGe6oloKTDiFNahP30lqGyoK5qZP3Y6Kym5FlzRseBYiOiF45SzK3bjQO+emZnNmjgthM4qUj8aU9a/MR4Rvx/V12+Lqvdh8QPDLjEnwdMnZDkgyX0G5Yqbo4r6ZMlHU7pE9MOkTkSdcHW/rL+yqPnPiGPSePL5aJqz6FwgG1fOAAstp5GIy65Un66b8kp+inpWjnl06d3DbE3HrocdmvLwfoBbZmDe0bFr0Cn4R1XWcQQCLrq8y6FbBrZkhiLkOQUDOgLCKDWk9RZ010jZPWNlZ1OcqJHlrMxZGKWpugzF790fsww1C21C9ZExHfhW569MRffP6glfQvhBo+3HGQFurUY6AViVbTdioleFMulEUBZmVY5gglTGQzyAViMRVdCRjEovxYj3ZN8qCGafw9pxH0p7WNcGUgzU+4+bfSqgb0XKpw/n9QXyxkCOWinkcqta6pKElNe1mf6Vgo+1P6ciKpXDHDaQAUMJYhYi2QxRUScE5TEd3R7SzaCJfLRhbPLNuwXen7Jzb1yOt76LCbNAoFYCwmrBWrQGNSk30qbiQsnV+GdnuQMnBzKIBQYPGdcWNTQdCmr3ISCjWWR/HgaQMkKR1L8akZb98d53VMgo2TIHHHCacGdODRc57yKYSfsYva5Ci4buALP/Kgp/3I9SvFRNmJvNaUPjvRTdbMtzbWDV6rhnnHKVWeZQM3IKH0/tmsqM8HegJT/r2gc+jwCOs7mGd8gpOr7oKcQPloaJHmItrmRtiGsY1+0tP4ZJq2oHlkBPWUgFp6jPTXum3JuwClNQ4mxa8jJ9f97MUCa8KTPKzxKsXT+EunzsB2MWdtIyBPZXF+DNRLe0y0vJd6LrfnPd32IIjDaC9uOOZvKfNP46xbnlHatyuwcZ1GYvw5fBo899NOVt/kvN0PjMbPwxTBQ2xlFetJmzXHidYVUdRDzcqig6aM2Ml03N22u0Jt2hbzECDtJVZ8MhqN0+5WOsXgsJ3kZztTZlocMPLzCx5GN8Pa7vwQXUHXLnahxscGsDFNTxwXiU9HlWTNcg8LifUlM9HFc36BV/r1KSNu+QabPniONY2gJRmzt2/6wmHggRZr7TPO1KrRtmbl/U9vzUXOA7pMSUulfwdFc64j0DWc5R/Mywoo2BdjGjqdmeslJJbxqAFVNw1PiXdZOrbu6XoaAMEDYqW+aKDCSj31i9E2spJPXMU5V3kmCqiUqmEvkun8C9dOAFBWQ2g5NeC+pE0FxBWIVmDuJ5BDQw8frpkbR5xDdU9gGSu2iPfUzMblW65FReW46qdn/WZXwSr8ljFmQtncecuX1hNeCI6CGn/5YeQabCQ0M8WMI4oa6SfSeoEBntfYzUm7yREUZDJBw5B2r0P0O72L4iABN1GKLraz9+OSMvRkV11Rk0vIBD7h5VwuV+Gt5pk+GTMCfGwCbJjDiiMR3FBrwXUaDlw2ZVgV3aC33joYxO25tlJF9X/ekz6qxt+/q8zFvGxgJwGZ184sYzVbidtE+L4AtZyAIGMa98DqC0WU4aGi2msYxHrbwG08uxBlTo9Ge6qRYCSR9KDNuG7GRsfpgIdsBjkzs/5WK+5DYfAoe0BJtogSCQKsDh8EIqleKGoDS9t68a1t7eDSCTCM9hSIpvXUeHUnYWQrW/9jQDre28mxeVbIdHP70Zbf3En2lrOaOpk2j4WOBTS37/LcZk7qzyOYRjTkg4kNU1fjWpIGjQYmUlHyxuvRvk/zGLd2JipHaIGAYqL+6fRQtmXx8gw7eE8uRgW/zqLCb8U1TLgjwviOFwYOwop7+lNNzzUH74Z5ZWXid5FynMr1lq+HZeWCy5WPu9gbFkdLzdsXnm63t1Kr3Bb5cuPmzQxHfNcXNny5FKou1y0cbYjE9iewSR5BMi5e5ZRg7T4OzkTeeuUpwNQEL+4FO8uB+R1n75/8zqorsLjKyqqVuIhnoCDNWurYc269cvAVVavIWx+4MH7Ehgf4lbeiZuRrvK0g5+z99d0oAA28GqQ8727MeGvbiU6ysjih1brsM4MGq0Jt2yzPvV+mLBQroVGnnoirmqCSQdvKWkQdq04F9aRj+pFm8d8L0I6cB4WPPwFlJWfi1v2gX2E++RSRFJGW8qpgb5jIB8+QyRTGfceG6ythKHhftBpVTi1Sg5WzfNg0x1HpsT5yGKw7QdvJLrKKVV9/5STW0DRNYS26mNIAH52M972q8WQaHQV4UQ0AmPxGG4CVS5j6wzMeLgLQdmuUyhPHEGh/Qayy5NjVjpkHPxEwddKinmuQDYigxuRTjeKmdaY/djy8BBmfby3Jp3MnHzgCJg1Z/FUFmfl+mvXbgS73Y3LR03g1F3amMdoUmTzV1DfL92Ki8tLfuFPkorawJ1EZ3kZ8x76y0jfS6jCv74elnxhFWGJWAB8HhuGTz66/CzMV3LSv4V2LmZaz9kz6ZC+5VTUUoshCUzHu7+s7dveajdeAp99ECYwWi8KRDcjxnZIWLsBydcIIvIfyn7pBq/lBDBYbNy9FzVrgcMV4Tq426H3MGPTJNaUvhMTlO/GJWUUon654BO/572645W7qY4y2qZ/nLdSDqBg9NryHUOuSv+9U9BK3wRx52mY8rFnUuam9gRa2XNOyTvaPvY2r7YbMtjBL6etB+gm3SXQqc5DxlDLmvXS3w/p9n80bX8excyGz6D1qexSilhJ+8FlkoT/tebguOwWQJsMCvfcoTshXvnbCUn5bmJfOTxSM1TEKNM3wqLyrIf9nTuJNnTmJsaNvyMPEyqq71Wa30x0YQpwy5o+G1BRnjZd3LW94Gx7Z9x/ZJPuKgWCumb/fHJfvc0wAiZ1P6DMsRXdsg+SjsMMBIgb2eung93vpyz71BmsB63vAuJ/PSBZfh22fAjFEnwicAln0x+FcRutM20hR68HBbeXQsJ/jYw2S0s20ecRUf2Mi92Xc++vQPjb68a/2PGfwwHnp4pC0CIAAAAASUVORK5CYII=" },
	}

	local ICONS_PNG_B64 = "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"
	local ICONS_INDEX = {
		main = 0,
		swords = 1,
		discord = 2,
		target = 3,
		play = 4,
		stop = 5,
		pause = 5,
		crown = 6,
		check = 7,
		eye = 8,
		minus = 9,
		bolt = 10,
	}
	local ICONS_ALPHA_B64 = {
		["main"] = "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAGDv/////3AAAO//////7wAAAAAAAAAAAO////////8AAP///////wAAAAAAAAAAAP////////8AAP///////wAAAAAAAAAAAP////////8AAP///////wAAAAAAAAAAAP////////8AAP///////wAAAAAAAAAAAP////////8AAP///////wAAAAAAAAAAAHD//////58AAP///////wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAO////////8AAP///////wAAAAAAAAAAAP////////8AAP///////wAAAAAAAAAAAP////////8AAP///////wAAAAAAAAAAAP////////8AAP///////wAAAAAAAAAAAP////////8AAP///////wAAAAAAAAAAAO////////8AAP///////wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA",
		["swords"] = "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAADAAAAAAAAAAAAAAAAAAACAAAAAAAAAAMP//YAAAAAAAAAAAAABg//8wAAAAAAAAAP///wAAAAAAAAAAAGD//2AAAAAAAAAAAGD//2AAAAAAAAAAAP///wAAAAAAAAAAAAAAYP//YAAAAABg//9gAAAAAAAAAAAAAAAAAP///wAAAGD//2AAAAAAAAAAAAAAAAAAAGD//2AAAP///wAAAAAAAAAAAAAAAAAAAAAAYP////9gAAAAAAAAAAAAAAAAAAAAAAAAAP///2AAAAAAAAAAAAAAAAAAAAAQQAAAAP///2AAAABAEAAAAAAAAAAAAACv/59g//9gYP//YP//rwAAAAAAAAAAAAAQz////2AAAP/////PEAAAAAAAAAAAAAAAEP///wAAAGD//98QAAAAAAAAAAAAAABQ///f/58AAP//3///UAAAAAAAAAAAADDv/2AQz/9AQP/PEP//7wAAAAAAAAAAAO//7wAAEL8QEK8QAFDv/zAAAAAAAAAA7+8wAAAAAAAAAAAAAAAAMP/vAAAAAAAAzzAAAAAAAAAAAAAAAAAAAO/PAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA",
		["discord"] = "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQEBAIAAAAAAgQEBAAAAAAAAAAAAAAACA////7wAAAADv////gAAAAAAAAAAAAK///////////////////0AAAAAAAAAA3//////////////////////fAAAAAAAA////////////////////////AAAAAAAA////////////////////////AAAAAAAAv////wAAAP///3AAAL////+/AAAAAAAAj////wAAAP///xAAAID///+PAAAAAAAAgP///wAAAP///0AAAJ////+AAAAAAAAAQP////////////////////9AAAAAAAAAEP////////////////////8QAAAAAAAAAP///////////////////78AAAAAAAAAADDf/////xAAAID/////3wAAAAAAAAAAAAAAMEBAMAAAAAAwQEAwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA",
		["target"] = "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACAgAAAAAAAAAAAAAAAAAAAAAAAAAAAAED//wAAAAAAAAAAAAAAAAAAAAAAAAAAAED//wAAAAAAAAAAAAAAAAAAAAAAAAAAYN///69gAAAAAAAAAAAAAAAAAAAAAFDf////////3wAAAAAAAAAAAAAAAAAAAP///+///////58AAAAAAAAAAAAAAABQ/+9QAACfnwAAUP//UAAAAAAAAAAAAADf/1AAAAAAAAAAAP//3wAAAAAAAAAAAGD//wAAAAAAAAAAAJ///wAAAAAAAABAQN//7wAAAO///yAAAEDv/0BAQAAAAID//////58AAP///4AAAP///////wAAAID//////58AAP///4AAAP///////wAAAAAAAK///wAAACCAgAAAACD//wAAAAAAAAAAAGD//wAAAAAAAAAAAJ///wAAAAAAAAAAAADf/1AAAAAAAAAAAP//3wAAAAAAAAAAAAAAn///n0D//yCf//+fAAAAAAAAAAAAAAAAAP///+///////58AAAAAAAAAAAAAAAAAAFDf////////3wAAAAAAAAAAAAAAAAAAAAAAAED//wAAAAAAAAAAAAAAAAAAAAAAAAAAAED//wAAAAAAAAAAAAAAAAAAAAAAAAAAAED//wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA",
		["play"] = "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP+/MAAAAAAAAAAAAAAAAAAAAAAAAAAAAP///yAAAAAAAAAAAAAAAAAAAAAAAAAAAP///++AEAAAAAAAAAAAAAAAAAAAAAAAAP///////99QAAAAAAAAAAAAAAAAAAAAAP//////////vwAAAAAAAAAAAAAAAAAAAP///////////68gAAAAAAAAAAAAAAAAAP///////////////4AQAAAAAAAAAAAAAP/////////////////fYAAAAAAAAAAAAP/////////////////fYAAAAAAAAAAAAP//////////////jwAAAAAAAAAAAAAAAP///////////68gAAAAAAAAAAAAAAAAAP//////////vwAAAAAAAAAAAAAAAAAAAP//////7wAAAAAAAAAAAAAAAAAAAAAAAP///++AEAAAAAAAAAAAAAAAAAAAAAAAAP///yAAAAAAAAAAAAAAAAAAAAAAAAAAAEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA",
		["stop"] = "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEBAQAAAABBAQBAAAAAAAAAAAAAAAAAAAP///wAAAM///78AAAAAAAAAAAAAAAAAAP///wAAAP////8AAAAAAAAAAAAAAAAAAP///wAAAP////8AAAAAAAAAAAAAAAAAAP///wAAAP////8AAAAAAAAAAAAAAAAAAP///wAAAP////8AAAAAAAAAAAAAAAAAAP///wAAAP////8AAAAAAAAAAAAAAAAAAP///wAAAP////8AAAAAAAAAAAAAAAAAAP///wAAAP////8AAAAAAAAAAAAAAAAAAP///wAAAP////8AAAAAAAAAAAAAAAAAAP///wAAAP////8AAAAAAAAAAAAAAAAAAP///wAAAP////8AAAAAAAAAAAAAAAAAAP///wAAAM///78AAAAAAAAAAAAAAAAAAEBAQAAAABBAQBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA",
		["crown"] = "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACPjwAAAAAAAAAAAAAAAAAAAAAAAAAAAGD//wAAAAAAAAAAAAAAAAAAAAAAAAAAAN///wAAAAAAAAAAAAAAAAAAgP+fAAAAAP///78AAAAAn/+AAAAAAAAAgP//nwAAMP+/v/8wAACf//+AAAAAAAAAUP///wAAn/9gYP+fAGD///9QAAAAAAAAEP/v///P/3AAAP//z///7/8QAAAAAAAAAP+/YP///xAAAO////9gv/8AAAAAAAAAAP/vQP///0BAQK///59A778AAAAAAAAAAP///////////////////4AAAAAAAAAAAP///////////////////3AAAAAAAAAAAP///////////////////zAAAAAAAAAAAP///////////////////wAAAAAAAAAAAP///////////////////wAAAAAAAAAAAFCAgICAgICAgICAgICAgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA",
		["check"] = "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABg70AAAAAAAAAAAAAAAAAAAAAAAAAAAO///78AAAAAAAAAAAAAAAAAAAAAAAAAEP///zAAAAAAAAAAAAAAAAAAAAAAAAAAv////wAAAAAAAAAAAABAIAAAAAAAAHD///+fAAAAAAAAAAAAAM//7wAAAAAAAP///68AAAAAAAAAAAAAAP///zAAAAAAMP///xAAAAAAAAAAAAAAADDv///vMBDP///vMAAAAAAAAAAAAAAAAABA////77////9gAAAAAAAAAAAAAAAAAAAAYP///////3AAAAAAAAAAAAAAAAAAAAAAAGD/////vwAAAAAAAAAAAAAAAAAAAAAAAABg///PEAAAAAAAAAAAAAAAAAAAAAAAAAAAYL8gAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA",
		["eye"] = "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAMP///////////68wAAAAAAAAAAAAABCP/////7+Pj8//////jwAAAAAAAAAAAM///99wICCAgAAgcP///xAAAAAAAAAAgP/PIAAAIP////8gAAAgz/+AAAAAAAAAgM8QAAAAgP////+AAAAAEP+AAAAAAAAAgM8QAAAAgP////+AAAAAEP+AAAAAAAAAUP//7wAAAP///2AAAGDv/+9QAAAAAAAAAM///99wICCAgAAgcP///xAAAAAAAAAAABCP/////7+Pj8//////jwAAAAAAAAAAAAAAACBwv////++/cAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA",
		["minus"] = "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABCvv7+/v7+/v7+/v7+/rwAAAAAAAAAAAED//////////////////wAAAAAAAAAAAED//////////////////wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA",
		["bolt"] = "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAHAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAQP+vAAAAAAAAAAAAAAAAAAAAAAAAAACv//+fAAAAAAAAAAAAAAAAAAAAAAAAAFD///9wAAAAAAAAAAAAAAAAAAAAAAAAAO////9AAAAAAAAAAAAAAAAAAAAAAAAAcP///98AAAAAAAAAAAAAAAAAAAAAAAAw/////68AAAAAAAAAAAAAAAAAAAAAAADP/+/f/4AAAAAAAAAAAAAAAAAAAAAAAP///yD//yAAAAAAAAAAAAAAAAAAAAAAEP///////98gAAAAAAAAAAAAAAAAAAAAQP////////+AAAAAAAAAAAAAAAAAAAAAAEBAQP///98AAAAAAAAAAAAAAAAAAAAAAAAAAP///4AAAAAAAAAAAAAAAAAAAAAAAAAAAP///yAAAAAAAAAAAAAAAAAAAAAAAAAAAP///wAAAAAAAAAAAAAAAAAAAAAAAAAAQP//3wAAAAAAAAAAAAAAAAAAAAAAAAAAcP//cAAAAAAAAAAAAAAAAAAAAAAAAAAAv/+fAAAAAAAAAAAAAAAAAAAAAAAAAAAAr/9AAAAAAAAAAAAAAAAAAAAAAAAAAAAAEEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA",
	}

	local STAR_CUSTOM_ASSET = nil
	local DRAGON_CUSTOM_ASSET = nil
	local PET_SENTADA_ASSET = nil
	local PET_DORMIDA_ASSET = nil
	local DISCORD_CUSTOM_ASSET = nil
	local BF_ICON_ASSETS = {}
	local ICONS_CUSTOM_ASSET = nil

	pcall(function()
		local wf = type(writefile) == "function" and writefile or nil
		local gca = type(getcustomasset) == "function" and getcustomasset or nil
		if wf and gca then
			if #STAR_PNG_B64 > 100 then
				local rawStar = base64Decode(STAR_PNG_B64)
				if #rawStar > 100 then
					wf("aurora_star_v4.png", rawStar)
					STAR_CUSTOM_ASSET = gca("aurora_star_v4.png")
				end
			end
			if #DRAGON_SHEET_B64 > 100 then
				local rawDrg = base64Decode(DRAGON_SHEET_B64)
				if #rawDrg > 100 then
					wf("aurora_dragon_v4.png", rawDrg)
					DRAGON_CUSTOM_ASSET = gca("aurora_dragon_v4.png")
				end
			end
			if #DISCORD_PNG_B64 > 80 then
				local rawDc = base64Decode(DISCORD_PNG_B64)
				if #rawDc > 80 then
					wf("aurora_discord_v6.png", rawDc)
					DISCORD_CUSTOM_ASSET = gca("aurora_discord_v6.png")
				end
			end
			if #PET_SENTADA_B64 > 100 then
				local rawS = base64Decode(PET_SENTADA_B64)
				if #rawS > 100 then
					wf("aurora_pet_sentada_v6.png", rawS)
					PET_SENTADA_ASSET = gca("aurora_pet_sentada_v6.png")
				end
			end
			if #PET_DORMIDA_B64 > 100 then
				local rawD = base64Decode(PET_DORMIDA_B64)
				if #rawD > 100 then
					wf("aurora_pet_dormida_v6.png", rawD)
					PET_DORMIDA_ASSET = gca("aurora_pet_dormida_v6.png")
				end
			end
			for bfKey, info in pairs(BF_ICONS_DATA) do
				if type(info) == "table" and type(info.b64) == "string" and #info.b64 > 40 then
					local rawBf = base64Decode(info.b64)
					if #rawBf > 40 then
						local fname = "aurora_bf_v5_" .. tostring(info.slug) .. ".png"
						wf(fname, rawBf)
						BF_ICON_ASSETS[bfKey] = gca(fname)
					end
				end
			end
			if #ICONS_PNG_B64 > 100 then
				local rawIcons = base64Decode(ICONS_PNG_B64)
				if #rawIcons > 100 then
					wf("aurora_icons_v4.png", rawIcons)
					ICONS_CUSTOM_ASSET = gca("aurora_icons_v4.png")
				end
			end
		end
	end)

	local function probeEditableImage()
		if not okAS or not AssetService then return end
		local ok = pcall(function()
			local hasBuf = type(buffer) == "table" and type(buffer.create) == "function"
			local img = AssetService:CreateEditableImage({ Size = Vector2.new(2, 2) })
			if not img then error("nil img") end
			if hasBuf then
				local b = buffer.create(16)
				buffer.fill(b, 0, 255)
				img:WritePixelsBuffer(Vector2.zero, Vector2.new(2, 2), b)
			else
				local arr = table.create(16, 1)
				img:WritePixels(Vector2.zero, Vector2.new(2, 2), arr)
			end
			local c = Content and Content.fromObject and Content.fromObject(img)
			if not c then error("no Content.fromObject") end
			HAS_CONTENT_OBJ = true
			pcall(function() img:Destroy() end)
		end)
		HAS_EDITABLE = ok and HAS_CONTENT_OBJ
	end
	probeEditableImage()

	local function makeEditableFromPixels(w, h, rawBytes, isRgba)
		if not HAS_EDITABLE or (w * h) > 4096 then return nil end
		local expected = w * h * (isRgba and 4 or 3)
		if type(rawBytes) ~= "string" or #rawBytes < expected then return nil end
		local ok, img = pcall(function()
			return AssetService:CreateEditableImage({ Size = Vector2.new(w, h) })
		end)
		if not ok or not img then return nil end
		local okW = pcall(function()
			local totalPixels = w * h
			if type(buffer) == "table" and type(buffer.create) == "function" then
				local b = buffer.create(totalPixels * 4)
				if isRgba then
					for p = 0, expected - 1 do
						buffer.writeu8(b, p, string.byte(rawBytes, p + 1))
					end
				else
					for p = 0, totalPixels - 1 do
						local s = p * 3 + 1
						local d = p * 4
						local r, g, bl = string.byte(rawBytes, s, s + 2)
						buffer.writeu8(b, d, r)
						buffer.writeu8(b, d + 1, g)
						buffer.writeu8(b, d + 2, bl)
						buffer.writeu8(b, d + 3, 255)
					end
				end
				img:WritePixelsBuffer(Vector2.zero, Vector2.new(w, h), b)
			else
				local arr = table.create(totalPixels * 4, 1)
				if isRgba then
					for p = 1, expected do
						arr[p] = string.byte(rawBytes, p) / 255
					end
				else
					for p = 0, totalPixels - 1 do
						local s = p * 3 + 1
						local d = p * 4
						local r, g, bl = string.byte(rawBytes, s, s + 2)
						arr[d + 1] = r / 255
						arr[d + 2] = g / 255
						arr[d + 3] = bl / 255
						arr[d + 4] = 1
					end
				end
				img:WritePixels(Vector2.zero, Vector2.new(w, h), arr)
			end
		end)
		if not okW then
			pcall(function() img:Destroy() end)
			return nil
		end
		return img
	end

	local function makeEditableAlphaIcon(w, h, alphaBytes)
		if not HAS_EDITABLE or type(alphaBytes) ~= "string" or #alphaBytes < (w * h) or (w * h) > 4096 then
			return nil
		end
		local ok, img = pcall(function()
			return AssetService:CreateEditableImage({ Size = Vector2.new(w, h) })
		end)
		if not ok or not img then return nil end
		local okW = pcall(function()
			local totalPixels = w * h
			if type(buffer) == "table" and type(buffer.create) == "function" then
				local b = buffer.create(totalPixels * 4)
				buffer.fill(b, 0, 255)
				for p = 0, totalPixels - 1 do
					buffer.writeu8(b, p * 4 + 3, string.byte(alphaBytes, p + 1))
				end
				img:WritePixelsBuffer(Vector2.zero, Vector2.new(w, h), b)
			else
				local arr = table.create(totalPixels * 4, 1)
				for p = 0, totalPixels - 1 do
					arr[p * 4 + 4] = string.byte(alphaBytes, p + 1) / 255
				end
				img:WritePixels(Vector2.zero, Vector2.new(w, h), arr)
			end
		end)
		if not okW then
			pcall(function() img:Destroy() end)
			return nil
		end
		return img
	end

	local API_ICONS = {}
	local ICON_REFS = {}
	local PINNED_HD = {}

	if HAS_EDITABLE then
		for icoName, b64A in pairs(ICONS_ALPHA_B64) do
			local ed = makeEditableAlphaIcon(24, 24, base64Decode(b64A))
			if ed then
				API_ICONS[icoName] = ed
				PINNED_HD["__local_ico_" .. icoName] = ed
			end
		end
		API_ICONS["pause"] = API_ICONS["stop"]
	end

	local function clearChildrenOfClass(inst, keepName)
		local list = inst:GetChildren()
		for i = #list, 1, -1 do
			local ch = list[i]
			if not (ch.Name == keepName or ch:IsA("UICorner") or ch:IsA("UIStroke") or ch:IsA("UIPadding")) then
				ch:Destroy()
			end
		end
	end

	local function renderIconFallback(holder, name, color)
		clearChildrenOfClass(holder)
		local z = holder.ZIndex or 1
		if name == "main" then
			for _, pos in ipairs({ {0.14, 0.14}, {0.54, 0.14}, {0.14, 0.54}, {0.54, 0.54} }) do
				local box = mk("Frame", {
					Position = UDim2.fromScale(pos[1], pos[2]),
					Size = UDim2.fromScale(0.32, 0.32),
					BackgroundColor3 = color,
					BorderSizePixel = 0,
					ZIndex = z,
					Parent = holder,
				})
				round(box, 2)
			end
		elseif name == "swords" then
			for _, rot in ipairs({ 45, -45 }) do
				local blade = mk("Frame", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromScale(0.84, 0.14),
					Rotation = rot,
					BackgroundColor3 = color,
					BorderSizePixel = 0,
					ZIndex = z,
					Parent = holder,
				})
				round(blade, 2)
			end
			for _, guard in ipairs({ {0.28, 0.72, -45}, {0.72, 0.72, 45} }) do
				local g = mk("Frame", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(guard[1], guard[2]),
					Size = UDim2.fromScale(0.34, 0.12),
					Rotation = guard[3],
					BackgroundColor3 = color,
					BorderSizePixel = 0,
					ZIndex = z + 1,
					Parent = holder,
				})
				round(g, 2)
			end
		elseif name == "discord" then
			local body = mk("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.52),
				Size = UDim2.fromScale(0.82, 0.62),
				BackgroundColor3 = color,
				BorderSizePixel = 0,
				ZIndex = z,
				Parent = holder,
			})
			round(body, 5)
			for _, ex in ipairs({ 0.34, 0.66 }) do
				local eye = mk("Frame", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(ex, 0.50),
					Size = UDim2.fromScale(0.16, 0.16),
					BackgroundColor3 = C_SIDE,
					BorderSizePixel = 0,
					ZIndex = z + 1,
					Parent = holder,
				})
				round(eye, 99)
			end
		elseif name == "target" then
			local ring = mk("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(0.68, 0.68),
				BackgroundTransparency = 1,
				ZIndex = z,
				Parent = holder,
			})
			round(ring, 99)
			stroke(ring, color, 1.5, 0)
			local vLine = mk("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(0.14, 0.92),
				BackgroundColor3 = color,
				BorderSizePixel = 0,
				ZIndex = z,
				Parent = holder,
			})
			round(vLine, 2)
			local hLine = mk("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(0.92, 0.14),
				BackgroundColor3 = color,
				BorderSizePixel = 0,
				ZIndex = z,
				Parent = holder,
			})
			round(hLine, 2)
		elseif name == "crown" then
			local base = mk("Frame", {
				AnchorPoint = Vector2.new(0.5, 1),
				Position = UDim2.fromScale(0.5, 0.84),
				Size = UDim2.fromScale(0.76, 0.22),
				BackgroundColor3 = color,
				BorderSizePixel = 0,
				ZIndex = z,
				Parent = holder,
			})
			round(base, 2)
			for _, pk in ipairs({ {0.22, 0.52, -18}, {0.5, 0.44, 0}, {0.78, 0.52, 18} }) do
				local p = mk("Frame", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(pk[1], pk[2]),
					Size = UDim2.fromScale(0.20, 0.44),
					Rotation = pk[3],
					BackgroundColor3 = color,
					BorderSizePixel = 0,
					ZIndex = z,
					Parent = holder,
				})
				round(p, 2)
			end
		elseif name == "play" then
			local clip = mk("Frame", {
				Position = UDim2.fromScale(0.22, 0.14),
				Size = UDim2.fromScale(0.68, 0.72),
				BackgroundTransparency = 1,
				ClipsDescendants = true,
				ZIndex = z,
				Parent = holder,
			})
			mk("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0, 0.5),
				Size = UDim2.fromScale(0.95, 0.95),
				Rotation = 45,
				BackgroundColor3 = color,
				BorderSizePixel = 0,
				ZIndex = z,
				Parent = clip,
			})
		elseif name == "pause" or name == "stop" then
			for _, xs in ipairs({ 0.22, 0.58 }) do
				local bar = mk("Frame", {
					Position = UDim2.fromScale(xs, 0.18),
					Size = UDim2.fromScale(0.20, 0.64),
					BackgroundColor3 = color,
					BorderSizePixel = 0,
					ZIndex = z,
					Parent = holder,
				})
				round(bar, 2)
			end
		elseif name == "minus" then
			local h = mk("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(0.64, 0.14),
				BackgroundColor3 = color,
				BorderSizePixel = 0,
				ZIndex = z,
				Parent = holder,
			})
			round(h, 2)
		elseif name == "check" then
			local s1 = mk("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.32, 0.58),
				Size = UDim2.fromScale(0.32, 0.15),
				Rotation = 45,
				BackgroundColor3 = color,
				BorderSizePixel = 0,
				ZIndex = z,
				Parent = holder,
			})
			round(s1, 2)
			local s2 = mk("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.62, 0.46),
				Size = UDim2.fromScale(0.56, 0.15),
				Rotation = -45,
				BackgroundColor3 = color,
				BorderSizePixel = 0,
				ZIndex = z,
				Parent = holder,
			})
			round(s2, 2)
		elseif name == "eye" then
			local outer = mk("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(0.78, 0.50),
				BackgroundTransparency = 1,
				ZIndex = z,
				Parent = holder,
			})
			round(outer, 99)
			stroke(outer, color, 1.4, 0)
			local pupil = mk("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(0.28, 0.28),
				BackgroundColor3 = color,
				BorderSizePixel = 0,
				ZIndex = z,
				Parent = holder,
			})
			round(pupil, 99)
		else
			local s1 = mk("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.45, 0.36),
				Size = UDim2.fromScale(0.54, 0.16),
				Rotation = -55,
				BackgroundColor3 = color,
				BorderSizePixel = 0,
				ZIndex = z,
				Parent = holder,
			})
			round(s1, 2)
			local s2 = mk("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.55, 0.64),
				Size = UDim2.fromScale(0.54, 0.16),
				Rotation = -55,
				BackgroundColor3 = color,
				BorderSizePixel = 0,
				ZIndex = z,
				Parent = holder,
			})
			round(s2, 2)
		end
	end

	local function drawVectorIcon(holder, name, color)
		if not holder then return end
		color = color or C_TXT
		ICON_REFS[holder] = { name = name, color = color }
		local sheetIdx = ICONS_INDEX[name]
		if ICONS_CUSTOM_ASSET and sheetIdx ~= nil then
			local imgLbl = holder:FindFirstChild("__SheetIcon")
			if not (imgLbl and imgLbl:IsA("ImageLabel")) then
				clearChildrenOfClass(holder)
				imgLbl = mk("ImageLabel", {
					Name = "__SheetIcon",
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = 1,
					ScaleType = Enum.ScaleType.Stretch,
					Image = ICONS_CUSTOM_ASSET,
					ImageRectSize = Vector2.new(32, 32),
					ZIndex = holder.ZIndex or 1,
					Parent = holder,
				})
			end
			imgLbl.ImageRectOffset = Vector2.new(sheetIdx * 32, 0)
			imgLbl.ImageColor3 = color
			return
		end
		local apiEd = API_ICONS[name]
		if apiEd and HAS_CONTENT_OBJ then
			local imgLbl = holder:FindFirstChild("__ApiIcon")
			if imgLbl and imgLbl:IsA("ImageLabel") then
				pcall(function() imgLbl.ImageContent = Content.fromObject(apiEd) end)
				imgLbl.ImageColor3 = color
				return
			end
			clearChildrenOfClass(holder)
			local lbl = mk("ImageLabel", {
				Name = "__ApiIcon",
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				ScaleType = Enum.ScaleType.Fit,
				ImageColor3 = color,
				ZIndex = holder.ZIndex or 1,
				Parent = holder,
			})
			if pcall(function() lbl.ImageContent = Content.fromObject(apiEd) end) then
				return
			end
		end
		renderIconFallback(holder, name, color)
	end
	UI.drawVectorIcon = drawVectorIcon

	local RACE_ICON_ALIASES = {
		Human = "Human",
		Mink = "Rabbit",
		Rabbit = "Rabbit",
		Fishman = "Shark",
		Shark = "Shark",
		Skypiean = "Angel",
		Angel = "Angel",
		Cyborg = "Cyborg",
		Ghoul = "Ghoul",
		Draco = "Draco",
	}
	UI.resolveRaceIcon = function(raceName)
		local rn = tostring(raceName or "Human"):gsub("%s+", "")
		return RACE_ICON_ALIASES[rn] or "Human"
	end

	local function applyBfIcon(holder, bfKey, fallbackVec, fallbackColor, transparency)
		if not holder then return end
		local asset = bfKey and BF_ICON_ASSETS[bfKey] or nil
		if asset and asset ~= "" then
			clearChildrenOfClass(holder, "__BfImg")
			local img = holder:FindFirstChild("__BfImg")
			if not img then
				img = mk("ImageLabel", {
					Name = "__BfImg",
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = 1,
					ScaleType = Enum.ScaleType.Fit,
					Image = asset,
					ImageRectSize = Vector2.new(0, 0),
					ImageRectOffset = Vector2.new(0, 0),
					ZIndex = holder.ZIndex or 5,
					Parent = holder,
				})
			else
				img.Image = asset
				img.ImageRectSize = Vector2.new(0, 0)
				img.ImageRectOffset = Vector2.new(0, 0)
			end
			img.ImageTransparency = transparency or 0
			img.Visible = true
			return
		end
		drawVectorIcon(holder, fallbackVec or "swords", fallbackColor or C_TXT)
	end
	UI.applyBfIcon = applyBfIcon

	local function createArtSlot(parent, props)
		local box = mk("Frame", {
			Position = props.Position or UDim2.new(),
			Size = props.Size or UDim2.fromOffset(24, 24),
			AnchorPoint = props.AnchorPoint or Vector2.new(),
			BackgroundColor3 = C_CARD2,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			ZIndex = props.ZIndex or 1,
			Parent = parent,
		})
		round(box, props.Radius or 6)
		local fallback = mk("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = C_ACC,
			BorderSizePixel = 0,
			Parent = box,
		})
		round(fallback, props.Radius or 6)
		mk("UIGradient", {
			Rotation = 135,
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, C_AQUA),
				ColorSequenceKeypoint.new(0.5, C_ACC),
				ColorSequenceKeypoint.new(1, C_PURPLE),
			}),
			Parent = fallback,
		})
		local scanHolder = mk("Frame", {
			Name = "Scan",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Visible = false,
			ZIndex = props.ZIndex or 1,
			Parent = box,
		})
		local hdImg = mk("ImageLabel", {
			Name = "Hd",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			ScaleType = props.ScaleType or Enum.ScaleType.Crop,
			Visible = false,
			ZIndex = (props.ZIndex or 1) + 1,
			Parent = box,
		})
		if props.CornerHd then round(hdImg, props.Radius or 6) end
		return {
			box = box,
			fallback = fallback,
			scanHolder = scanHolder,
			scanGrads = nil,
			scanRows = 0,
			hdImg = hdImg,
		}
	end

	local function applyScanPixelsToSlot(slot, rgbBytes, sw, sh)
		if not slot or type(rgbBytes) ~= "string" then return end
		sw = sw or 20
		sh = sh or 26
		if #rgbBytes < sw * sh * 3 then return end
		if not slot.scanGrads or slot.scanRows ~= sh then
			clearChildrenOfClass(slot.scanHolder)
			slot.scanGrads = table.create(sh)
			slot.scanRows = sh
			local rowH = 1 / sh
			for y = 0, sh - 1 do
				local line = mk("Frame", {
					Position = UDim2.fromScale(0, y * rowH),
					Size = UDim2.fromScale(1, rowH + 0.004),
					BackgroundColor3 = Color3.new(1, 1, 1),
					BorderSizePixel = 0,
					ZIndex = slot.scanHolder.ZIndex,
					Parent = slot.scanHolder,
				})
				slot.scanGrads[y + 1] = mk("UIGradient", { Parent = line })
			end
		end
		local denom = math.max(1, sw - 1)
		for y = 0, sh - 1 do
			local kps = table.create(sw)
			local rowOff = y * sw * 3
			for x = 0, sw - 1 do
				local p = rowOff + x * 3 + 1
				local r, g, b = string.byte(rgbBytes, p, p + 2)
				kps[x + 1] = ColorSequenceKeypoint.new(x / denom, Color3.fromRGB(r, g, b))
			end
			slot.scanGrads[y + 1].Color = ColorSequence.new(kps)
		end
		slot.scanHolder.Visible = true
		slot.fallback.Visible = false
	end

	local function applyHdToSlot(slot, edImg)
		if not slot or not edImg or not HAS_CONTENT_OBJ then return false end
		local ok = pcall(function()
			slot.hdImg.ImageContent = Content.fromObject(edImg)
		end)
		if ok then
			slot.hdImg.Visible = true
			slot.scanHolder.Visible = false
			slot.fallback.Visible = false
			return true
		end
		return false
	end

	local function applyProceduralTexToSlot(slot, texKey, texObj)
		if not slot or not slot.box or not slot.box.Parent or type(texObj) ~= "table" then return end
		local rawScan = type(texObj.scan) == "string" and base64Decode(texObj.scan) or ""
		local sw, sh = tonumber(texObj.sw) or 20, tonumber(texObj.sh) or 16
		local edImg = nil
		if HAS_EDITABLE and type(texObj.rgb) == "string" and #texObj.rgb > 64 then
			local rawRgb = base64Decode(texObj.rgb)
			edImg = makeEditableFromPixels(tonumber(texObj.w) or 48, tonumber(texObj.h) or 32, rawRgb, false)
			if edImg then PINNED_HD["__skin_" .. tostring(texKey)] = edImg end
		end
		if edImg and applyHdToSlot(slot, edImg) then
			slot.scanHolder.Visible = false
		elseif #rawScan >= sw * sh * 3 then
			applyScanPixelsToSlot(slot, rawScan, sw, sh)
		end
	end

	local function httpGetRaw(url)
		return nil
	end

	local function applyStarMascotToSlot(slot)
		if not slot or not slot.box then return end
		slot.box.BackgroundTransparency = 1
		slot.fallback.BackgroundTransparency = 1
		if STAR_CUSTOM_ASSET then
			local ok = pcall(function()
				slot.hdImg.Image = STAR_CUSTOM_ASSET
			end)
			if ok and slot.hdImg.Image ~= "" then
				slot.hdImg.ScaleType = Enum.ScaleType.Fit
				slot.hdImg.Visible = true
				slot.scanHolder.Visible = false
				slot.fallback.Visible = false
				return
			end
		end
		if HAS_EDITABLE and #STAR_RGBA48_B64 > 100 then
			local rawRgba = base64Decode(STAR_RGBA48_B64)
			local ed = makeEditableFromPixels(48, 48, rawRgba, true)
			if ed then
				PINNED_HD["__star_nocircle__"] = ed
				slot.hdImg.ScaleType = Enum.ScaleType.Fit
				if applyHdToSlot(slot, ed) then
					slot.scanHolder.Visible = false
					return
				end
			end
		end
		if #STAR_SCAN20x24_B64 > 100 then
			applyScanPixelsToSlot(slot, base64Decode(STAR_SCAN20x24_B64), 20, 24)
		end
	end

	local function loadPanelCrestInto(crestSlots, skinMap)
		task.spawn(function()
			local body = httpGetRaw(BASE_URL .. "/api/ui/skin?v=22") or httpGetRaw(BASE_URL .. "/api/art/panel?v=22")
			if not body then return end
			local ok, data = pcall(function() return HttpService:JSONDecode(body) end)
			if not ok or type(data) ~= "table" or not data.ok then return end
			for _, slot in ipairs(crestSlots or {}) do
				if slot and slot.box and slot.box.Parent then
					applyStarMascotToSlot(slot)
				end
			end
			local skin = type(data.skin) == "table" and data.skin or nil
			if skin and type(skinMap) == "table" then
				if skin.canvasBg and skinMap.canvasBg then
					applyProceduralTexToSlot(skinMap.canvasBg, "canvasBg", skin.canvasBg)
				end
				if skin.dockBg and skinMap.dockBg then
					applyProceduralTexToSlot(skinMap.dockBg, "dockBg", skin.dockBg)
				end
				if skin.tabActive and type(skinMap.tabActiveList) == "table" then
					for idx, tSlot in ipairs(skinMap.tabActiveList) do
						applyProceduralTexToSlot(tSlot, "tabActive_" .. tostring(idx), skin.tabActive)
					end
				end
			end
		end)
	end

	for _, root in ipairs({ CoreGui, LocalPlayer:FindFirstChild("PlayerGui"), (type(gethui) == "function" and gethui() or nil) }) do
		if root then
			pcall(function()
				for _, old in ipairs(root:GetChildren()) do
					if old.Name == "KaitunUIKrita" or old.Name == "AuroraKaitunUI" then
						old:Destroy()
					end
				end
			end)
		end
	end

	UI.skinSlots = { tabActiveList = {} }
	UI.activeTab = "main"

	-- Usa el primer contenedor donde el ejecutor SI deja crear la interfaz
	local parentGui
	do
		local function canUse(get)
			local ok, g = pcall(function()
				local root = get()
				if not root then return nil end
				local probe = Instance.new("ScreenGui")
				probe.Parent = root
				probe:Destroy()
				return root
			end)
			return ok and g or nil
		end
		parentGui = canUse(function() return type(gethui) == "function" and gethui() or nil end)
			or canUse(function() return CoreGui end)
			or LocalPlayer:WaitForChild("PlayerGui")
	end

	local ScreenGui = mk("ScreenGui", {
		Name = "AuroraKaitunUI",
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		IgnoreGuiInset = true,
		Parent = parentGui,
	})
	UI.gui = ScreenGui

	local WIN_W = 510
	local WIN_H = 336
	local SIDE_W = 148
	local BAR_H = 50
	local HDR_H = 36

	local main = mk("Frame", {
		Name = "MainWindow",
		Size = UDim2.fromOffset(WIN_W, WIN_H),
		Position = UDim2.new(0.5, -math.floor(WIN_W / 2), 0, 26),
		BackgroundColor3 = C_BG,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Parent = ScreenGui,
	})
	round(main, 16)
	stroke(main, C_LINE2, 1.2, 0.2)
	UI.main = main

	do
		local uiScale = mk("UIScale", { Scale = 1, Parent = main })
		local function syncScale()
			local v = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
			local sx = (v.X - 20) / WIN_W
			local sy = (v.Y - 28) / WIN_H
			uiScale.Scale = math.clamp(math.min(sx, sy, 1.08), 0.78, 1.08)
		end
		syncScale()
		if workspace.CurrentCamera then
			workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(syncScale)
		end
	end

	local titleBar = mk("Frame", {
		Name = "TitleBar",
		Size = UDim2.new(1, 0, 0, HDR_H),
		BackgroundColor3 = C_BG,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 3,
		Parent = main,
	})

	UI.hdrLogo = createArtSlot(titleBar, {
		Position = UDim2.fromOffset(8, 5),
		Size = UDim2.fromOffset(26, 26),
		Radius = 0,
		CornerHd = false,
		ZIndex = 4,
	})
	UI.hdrLogo.box.BackgroundTransparency = 1
	applyStarMascotToSlot(UI.hdrLogo)

	UI.hdrTitle = label({
		Position = UDim2.fromOffset(39, 4),
		Size = UDim2.new(1, -104, 0, 16),
		RichText = true,
		Text = 'ShadowHud <font color="#5B6170">•</font> <font color="#F5B73D">Premium</font>',
		Font = Enum.Font.GothamBold,
		TextSize = 13,
		TextColor3 = C_TXT,
		ZIndex = 4,
		Parent = titleBar,
	})

	UI.timeLabel = label({
		Position = UDim2.fromOffset(39, 20),
		Size = UDim2.new(1, -104, 0, 13),
		Text = "by @aliinax • 00:00:00",
		Font = Enum.Font.GothamMedium,
		TextSize = 10,
		TextColor3 = C_DIM,
		ZIndex = 4,
		Parent = titleBar,
	})

	local function headerActionBtn(xRight, iconName, bg, tint)
		local b = mk("TextButton", {
			Position = UDim2.new(1, xRight, 0, 7),
			Size = UDim2.fromOffset(22, 22),
			BackgroundColor3 = bg or C_CARD2,
			Text = "",
			AutoButtonColor = false,
			ZIndex = 4,
			Parent = titleBar,
		})
		round(b, 6)
		stroke(b, C_LINE, 1, 0.15)
		local ic = mk("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(12, 12),
			BackgroundTransparency = 1,
			ZIndex = 5,
			Parent = b,
		})
		drawVectorIcon(ic, iconName, tint or C_MUTED)
		return b, ic
	end

	UI.btnRender, UI.btnRenderIcon = headerActionBtn(-51, "eye", C_CARD2, Config.WhiteScreen and C_ACC or C_MUTED)
	UI.btnMin = headerActionBtn(-26, "minus", C_CARD2, C_MUTED)

	do
		local dragging, dragInput, dragStart, startPos
		titleBar.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				dragStart = input.Position
				startPos = main.Position
				input.Changed:Connect(function()
					if input.UserInputState == Enum.UserInputState.End then
						dragging = false
					end
				end)
			end
		end)
		titleBar.InputChanged:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
				dragInput = input
			end
		end)
		UserInputService.InputChanged:Connect(function(input)
			if input == dragInput and dragging then
				local d = input.Position - dragStart
				main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
			end
		end)
	end

	local bodyArea = mk("Frame", {
		Position = UDim2.fromOffset(6, HDR_H),
		Size = UDim2.new(1, -12, 1, -(HDR_H + BAR_H + 8)),
		BackgroundTransparency = 1,
		ZIndex = 2,
		Parent = main,
	})

	local sidebar = mk("Frame", {
		Name = "Sidebar",
		Size = UDim2.new(0, SIDE_W, 1, 0),
		BackgroundColor3 = C_SIDE,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 2,
		Parent = bodyArea,
	})
	round(sidebar, 11)
	stroke(sidebar, C_LINE, 1, 0.1)

	UI.skinSlots.dockBg = createArtSlot(sidebar, {
		Position = UDim2.new(),
		Size = UDim2.fromScale(1, 1),
		Radius = 11,
		CornerHd = true,
		ScaleType = Enum.ScaleType.Stretch,
		ZIndex = 1,
	})
	UI.skinSlots.dockBg.box.BackgroundTransparency = 1
	UI.skinSlots.dockBg.fallback.Visible = false

	local function createNavTabPill(parent, pos, sz, labelTxt, iconName, isActive)
		local b = mk("TextButton", {
			Position = pos,
			Size = sz,
			BackgroundColor3 = isActive and C_ROW_PLAY or C_SIDE,
			BackgroundTransparency = isActive and 0.1 or 0.45,
			Text = "",
			AutoButtonColor = false,
			ClipsDescendants = true,
			ZIndex = 3,
			Parent = parent,
		})
		round(b, 7)
		local st = stroke(b, isActive and C_ACC or C_LINE, 1, isActive and 0.35 or 0.45)

		local bgSkin = createArtSlot(b, {
			Position = UDim2.new(),
			Size = UDim2.fromScale(1, 1),
			Radius = 7,
			CornerHd = true,
			ScaleType = Enum.ScaleType.Stretch,
			ZIndex = 2,
		})
		bgSkin.box.BackgroundTransparency = 1
		bgSkin.fallback.Visible = false
		bgSkin.box.Visible = isActive
		UI.skinSlots.tabActiveList[#UI.skinSlots.tabActiveList + 1] = bgSkin

		local badge = mk("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 5, 0.5, 0),
			Size = UDim2.fromOffset(18, 18),
			BackgroundColor3 = isActive and C_ACC or C_CARD2,
			BackgroundTransparency = isActive and 0.65 or 0.15,
			ZIndex = 4,
			Parent = b,
		})
		round(badge, 5)
		local badgeSt = stroke(badge, isActive and C_ACC_SOFT or C_LINE, 1, isActive and 0.45 or 0.5)
		local ic = mk("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(12, 12),
			BackgroundTransparency = 1,
			ZIndex = 5,
			Parent = badge,
		})
		drawVectorIcon(ic, iconName, isActive and C_ACC_SOFT or C_MUTED)

		local lbl = label({
			Position = UDim2.fromOffset(28, 0),
			Size = UDim2.new(1, -30, 1, 0),
			Text = labelTxt,
			Font = isActive and Enum.Font.GothamBold or Enum.Font.GothamMedium,
			TextSize = 11,
			TextColor3 = isActive and C_TXT or C_MUTED,
			ZIndex = 5,
			Parent = b,
		})
		return {
			btn = b,
			stroke = st,
			skin = bgSkin,
			badge = badge,
			badgeStroke = badgeSt,
			icon = ic,
			iconName = iconName,
			label = lbl,
		}
	end

	UI.tabMain  = createNavTabPill(sidebar, UDim2.fromOffset(6, 6),  UDim2.new(1, -12, 0, 28), "Main",  "main",   true)
	UI.tabItems = createNavTabPill(sidebar, UDim2.fromOffset(6, 38), UDim2.new(1, -12, 0, 28), "Items", "swords", false)

	mk("Frame", {
		Position = UDim2.fromOffset(8, 72),
		Size = UDim2.new(1, -16, 0, 1),
		BackgroundColor3 = C_LINE,
		BorderSizePixel = 0,
		ZIndex = 3,
		Parent = sidebar,
	})

	local function createSidebarStat(yPos, kText, vColor)
		local row = mk("Frame", {
			Position = UDim2.fromOffset(6, yPos),
			Size = UDim2.new(1, -12, 0, 36),
			BackgroundColor3 = C_CARD2,
			BackgroundTransparency = 0.22,
			ZIndex = 3,
			Parent = sidebar,
		})
		round(row, 8)
		stroke(row, C_LINE, 1, 0.35)
		label({
			Position = UDim2.fromOffset(9, 4),
			Size = UDim2.new(1, -18, 0, 12),
			Text = kText,
			Font = Enum.Font.GothamMedium,
			TextSize = 9,
			TextColor3 = C_DIM,
			ZIndex = 4,
			Parent = row,
		})
		local val = label({
			Position = UDim2.fromOffset(9, 17),
			Size = UDim2.new(1, -17, 0, 15),
			Text = "--",
			Font = Enum.Font.GothamBold,
			TextSize = 11,
			TextColor3 = vColor or C_TXT,
			ZIndex = 4,
			Parent = row,
		})
		return val
	end

	UI.statBeli   = createSidebarStat(78,  "Beli",      C_GREEN)
	UI.statFrags  = createSidebarStat(118, "Fragments", C_PURPLE)
	UI.statRace   = createSidebarStat(158, "Race",      C_AQUA)
	UI.statWeapon = createSidebarStat(198, "Weapon",    C_TXT)

	local canvas = mk("Frame", {
		Name = "MainCanvas",
		Position = UDim2.fromOffset(SIDE_W + 5, 0),
		Size = UDim2.new(1, -(SIDE_W + 5), 1, 0),
		BackgroundColor3 = C_CARD,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 2,
		Parent = bodyArea,
	})
	round(canvas, 11)
	stroke(canvas, C_LINE, 1, 0.1)

	UI.skinSlots.canvasBg = createArtSlot(canvas, {
		Position = UDim2.new(),
		Size = UDim2.fromScale(1, 1),
		Radius = 11,
		CornerHd = true,
		ScaleType = Enum.ScaleType.Stretch,
		ZIndex = 1,
	})
	UI.skinSlots.canvasBg.box.BackgroundTransparency = 1
	UI.skinSlots.canvasBg.fallback.Visible = false

	local overviewPane = mk("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 3,
		Parent = canvas,
	})
	UI.overviewPane = overviewPane

	local levelCard = mk("Frame", {
		Position = UDim2.fromOffset(8, 8),
		Size = UDim2.new(1, -16, 0, 68),
		BackgroundColor3 = C_CARD2,
		BackgroundTransparency = 0.12,
		ZIndex = 4,
		Parent = overviewPane,
	})
	round(levelCard, 9)
	stroke(levelCard, C_LINE2, 1, 0.25)

	UI.dragonSlot = createArtSlot(levelCard, {
		Position = UDim2.fromOffset(7, 6),
		Size = UDim2.fromOffset(56, 56),
		Radius = 10,
		CornerHd = true,
		ScaleType = Enum.ScaleType.Stretch,
		ZIndex = 5,
	})
	stroke(UI.dragonSlot.box, C_GOLD, 1, 0.35)

	do
		local dragonRawFrames = {}
		local dragonEdFrames = {}
		for i = 1, #DRAGON_SCAN_FRAMES do
			local raw = base64Decode(DRAGON_SCAN_FRAMES[i])
			dragonRawFrames[i] = raw
			if HAS_EDITABLE and #raw >= (18 * 18 * 3) then
				local ed = makeEditableFromPixels(18, 18, raw, false)
				if ed then
					dragonEdFrames[i] = ed
					PINNED_HD["__dragon_f_" .. tostring(i)] = ed
				end
			end
		end
		local sheetReady = false
		if DRAGON_CUSTOM_ASSET and DRAGON_CUSTOM_ASSET ~= "" then
			local ok = pcall(function()
				UI.dragonSlot.hdImg.Image = DRAGON_CUSTOM_ASSET
				UI.dragonSlot.hdImg.ScaleType = Enum.ScaleType.Stretch
				UI.dragonSlot.hdImg.ImageRectSize = Vector2.new(64, 64)
				UI.dragonSlot.hdImg.ImageRectOffset = Vector2.new(0, 0)
				UI.dragonSlot.hdImg.Visible = true
				UI.dragonSlot.scanHolder.Visible = false
				UI.dragonSlot.fallback.Visible = false
			end)
			sheetReady = ok and UI.dragonSlot.hdImg.Image ~= ""
		end
		if not sheetReady then
			if dragonEdFrames[1] and applyHdToSlot(UI.dragonSlot, dragonEdFrames[1]) then
				UI.dragonSlot.scanHolder.Visible = false
			elseif dragonRawFrames[1] then
				applyScanPixelsToSlot(UI.dragonSlot, dragonRawFrames[1], 18, 18)
			end
		end
		task.spawn(function()
			local fIdx = 1
			local totalF = math.max(1, #DRAGON_SCAN_FRAMES)
			while task.wait(0.11) do
				if main.Visible and UI.overviewPane.Visible then
					fIdx = (fIdx % totalF) + 1
					if sheetReady then
						UI.dragonSlot.hdImg.ImageRectOffset = Vector2.new((fIdx - 1) * 64, 0)
					elseif dragonEdFrames[fIdx] then
						applyHdToSlot(UI.dragonSlot, dragonEdFrames[fIdx])
					elseif dragonRawFrames[fIdx] then
						applyScanPixelsToSlot(UI.dragonSlot, dragonRawFrames[fIdx], 18, 18)
					end
				end
			end
		end)
	end

	UI.lvHeader = label({
		Position = UDim2.fromOffset(70, 9),
		Size = UDim2.new(1, -134, 0, 16),
		Text = "Level 1 / " .. tostring(MaxLevel),
		Font = Enum.Font.GothamBold,
		TextSize = 13,
		TextColor3 = C_TXT,
		ZIndex = 5,
		Parent = levelCard,
	})

	UI.lvPctPill = label({
		Position = UDim2.new(1, -64, 0, 9),
		Size = UDim2.fromOffset(54, 16),
		Text = "0.0%",
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		TextColor3 = C_ACC_SOFT,
		TextXAlignment = Enum.TextXAlignment.Right,
		ZIndex = 5,
		Parent = levelCard,
	})

	UI.lvSub = label({
		Position = UDim2.fromOffset(70, 27),
		Size = UDim2.new(1, -80, 0, 13),
		Text = "First Sea • Cap " .. tostring(MaxLevel),
		Font = Enum.Font.GothamMedium,
		TextSize = 10,
		TextColor3 = C_MUTED,
		ZIndex = 5,
		Parent = levelCard,
	})

	local lvBarTrack = mk("Frame", {
		Position = UDim2.fromOffset(70, 47),
		Size = UDim2.new(1, -80, 0, 8),
		BackgroundColor3 = C_INPUT,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 5,
		Parent = levelCard,
	})
	round(lvBarTrack, 99)
	stroke(lvBarTrack, C_LINE, 1, 0.4)

	UI.lvBarFill = mk("Frame", {
		Size = UDim2.fromScale(0, 1),
		BackgroundColor3 = C_ACC,
		BorderSizePixel = 0,
		ZIndex = 6,
		Parent = lvBarTrack,
	})
	round(UI.lvBarFill, 99)
	mk("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(104, 118, 246)),
			ColorSequenceKeypoint.new(0.6, Color3.fromRGB(152, 164, 255)),
			ColorSequenceKeypoint.new(1, C_AQUA),
		}),
		Parent = UI.lvBarFill,
	})

	local taskCard = mk("Frame", {
		Position = UDim2.fromOffset(8, 82),
		Size = UDim2.new(1, -16, 0, 56),
		BackgroundColor3 = C_CARD2,
		BackgroundTransparency = 0.12,
		ZIndex = 4,
		Parent = overviewPane,
	})
	round(taskCard, 9)
	UI.taskCardStroke = stroke(taskCard, C_LINE2, 1, 0.25)

	UI.petSlot = createArtSlot(taskCard, {
		Position = UDim2.fromOffset(6, 5),
		Size = UDim2.fromOffset(46, 46),
		Radius = 8,
		CornerHd = true,
		ScaleType = Enum.ScaleType.Fit,
		ZIndex = 5,
	})
	UI.petSlot.box.BackgroundColor3 = C_INPUT
	UI.petSlot.box.BackgroundTransparency = 0.22
	UI.petSlot.box.ClipsDescendants = true
	UI.petSlot.hdImg.AnchorPoint = Vector2.new(0.5, 0.5)
	UI.petSlot.hdImg.Position = UDim2.fromScale(0.5, 0.5)
	UI.petStroke = stroke(UI.petSlot.box, C_ACC_SOFT, 1, 0.4)

	do
		local sentadaRaw = base64Decode(PET_SENTADA_SCAN18_B64)
		local dormidaRaw = base64Decode(PET_DORMIDA_SCAN18_B64)
		local sentadaEd = HAS_EDITABLE and makeEditableFromPixels(18, 18, sentadaRaw, false) or nil
		local dormidaEd = HAS_EDITABLE and makeEditableFromPixels(18, 18, dormidaRaw, false) or nil
		if sentadaEd then PINNED_HD["__pet_sentada_fb"] = sentadaEd end
		if dormidaEd then PINNED_HD["__pet_dormida_fb"] = dormidaEd end

		local petOutImg = mk("ImageLabel", {
			Name = "PetTransitionOut",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			ScaleType = Enum.ScaleType.Fit,
			ImageRectSize = Vector2.new(PET_FRAME_SIZE, PET_FRAME_SIZE),
			ImageTransparency = 1,
			Visible = false,
			ZIndex = 7,
			Parent = UI.petSlot.box,
		})
		round(petOutImg, 8)

		local petSheetReady = false
		if PET_SENTADA_ASSET and PET_SENTADA_ASSET ~= "" and PET_DORMIDA_ASSET and PET_DORMIDA_ASSET ~= "" then
			local ok = pcall(function()
				UI.petSlot.hdImg.Image = KaitunRunning and PET_SENTADA_ASSET or PET_DORMIDA_ASSET
				UI.petSlot.hdImg.ScaleType = Enum.ScaleType.Fit
				UI.petSlot.hdImg.ImageRectSize = Vector2.new(PET_FRAME_SIZE, PET_FRAME_SIZE)
				UI.petSlot.hdImg.ImageRectOffset = Vector2.new(0, 0)
				UI.petSlot.hdImg.ImageTransparency = 0
				UI.petSlot.hdImg.Visible = true
				UI.petSlot.scanHolder.Visible = false
				UI.petSlot.fallback.Visible = false
			end)
			petSheetReady = ok and UI.petSlot.hdImg.Image ~= ""
		end

		local petFrameIdx = 1
		local petTransGen = 0
		local lastPetRunning = nil
		local function renderPetFrame(running, animate)
			if UI.petStroke then
				UI.petStroke.Color = running and C_ACC_SOFT or C_GOLD
				UI.petStroke.Transparency = running and 0.35 or 0.45
			end
			if petSheetReady then
				local prevAsset = UI.petSlot.hdImg.Image
				local prevOffset = UI.petSlot.hdImg.ImageRectOffset
				local nextAsset = running and PET_SENTADA_ASSET or PET_DORMIDA_ASSET
				local col = (petFrameIdx - 1) % PET_COLS
				local row = math.floor((petFrameIdx - 1) / PET_COLS)
				local nextOffset = Vector2.new(col * PET_FRAME_SIZE, row * PET_FRAME_SIZE)
				if animate and prevAsset ~= "" and prevAsset ~= nextAsset then
					petTransGen = petTransGen + 1
					local gen = petTransGen
					petOutImg.Image = prevAsset
					petOutImg.ImageRectOffset = prevOffset
					petOutImg.ImageTransparency = 0
					petOutImg.Size = UDim2.fromScale(1, 1)
					petOutImg.Position = UDim2.fromScale(0.5, 0.5)
					petOutImg.Visible = true

					UI.petSlot.hdImg.Image = nextAsset
					UI.petSlot.hdImg.ImageRectOffset = nextOffset
					UI.petSlot.hdImg.ImageTransparency = 1
					UI.petSlot.hdImg.Size = UDim2.fromScale(0.84, 0.84)
					UI.petSlot.hdImg.Position = UDim2.new(0.5, 0, 0.5, running and 4 or -4)

					TweenService:Create(petOutImg, TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
						ImageTransparency = 1,
						Size = UDim2.fromScale(0.82, 0.82),
						Position = UDim2.new(0.5, 0, 0.5, running and -4 or 4),
					}):Play()
					TweenService:Create(UI.petSlot.hdImg, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
						ImageTransparency = 0,
						Size = UDim2.fromScale(1, 1),
						Position = UDim2.fromScale(0.5, 0.5),
					}):Play()
					task.delay(0.26, function()
						if petTransGen == gen and petOutImg and petOutImg.Parent then
							petOutImg.Visible = false
						end
					end)
				else
					UI.petSlot.hdImg.Image = nextAsset
					UI.petSlot.hdImg.ImageRectOffset = nextOffset
					UI.petSlot.hdImg.ImageTransparency = 0
					UI.petSlot.hdImg.Size = UDim2.fromScale(1, 1)
					UI.petSlot.hdImg.Position = UDim2.fromScale(0.5, 0.5)
				end
			else
				local ed = running and sentadaEd or dormidaEd
				local raw = running and sentadaRaw or dormidaRaw
				if ed and applyHdToSlot(UI.petSlot, ed) then
					UI.petSlot.scanHolder.Visible = false
				elseif raw and #raw >= (18 * 18 * 3) then
					applyScanPixelsToSlot(UI.petSlot, raw, 18, 18)
				end
			end
			lastPetRunning = running
		end
		UI.setPetState = function(running)
			local animate = (lastPetRunning ~= nil and lastPetRunning ~= running)
			petFrameIdx = 1
			renderPetFrame(running, animate)
		end
		renderPetFrame(KaitunRunning, false)

		task.spawn(function()
			while task.wait(0.11) do
				if main.Visible and UI.overviewPane.Visible then
					petFrameIdx = (petFrameIdx % PET_FRAME_COUNT) + 1
					if petSheetReady then
						local col = (petFrameIdx - 1) % PET_COLS
						local row = math.floor((petFrameIdx - 1) / PET_COLS)
						UI.petSlot.hdImg.Image = KaitunRunning and PET_SENTADA_ASSET or PET_DORMIDA_ASSET
						UI.petSlot.hdImg.ImageRectOffset = Vector2.new(col * PET_FRAME_SIZE, row * PET_FRAME_SIZE)
					end
				end
			end
		end)
	end

	UI.taskPhasePill = mk("Frame", {
		Position = UDim2.fromOffset(58, 9),
		Size = UDim2.fromOffset(62, 14),
		BackgroundColor3 = C_ROW_PLAY,
		ZIndex = 5,
		Parent = taskCard,
	})
	round(UI.taskPhasePill, 4)
	UI.taskPhaseStroke = stroke(UI.taskPhasePill, C_ACC, 1, 0.45)
	UI.taskPhaseLbl = label({
		Size = UDim2.fromScale(1, 1),
		Text = "ACTIVE",
		Font = Enum.Font.GothamBold,
		TextSize = 8,
		TextColor3 = C_ACC_SOFT,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 6,
		Parent = UI.taskPhasePill,
	})

	UI.taskHeadline = label({
		Position = UDim2.fromOffset(125, 8),
		Size = UDim2.new(1, -133, 0, 16),
		Text = "Initializing...",
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		TextColor3 = C_TXT,
		ZIndex = 5,
		Parent = taskCard,
	})

	UI.taskSubline = label({
		Position = UDim2.fromOffset(58, 28),
		Size = UDim2.new(1, -66, 0, 14),
		Text = "Auto Farm Active",
		Font = Enum.Font.GothamMedium,
		TextSize = 10,
		TextColor3 = C_MUTED,
		ZIndex = 5,
		Parent = taskCard,
	})

	local pulseTrack = mk("Frame", {
		Position = UDim2.new(0, 58, 1, -6),
		Size = UDim2.new(1, -66, 0, 2),
		BackgroundColor3 = C_INPUT,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 5,
		Parent = taskCard,
	})
	round(pulseTrack, 99)
	UI.pulseBar = mk("Frame", {
		Size = UDim2.fromScale(0.35, 1),
		BackgroundColor3 = C_ACC,
		BorderSizePixel = 0,
		ZIndex = 6,
		Parent = pulseTrack,
	})
	round(UI.pulseBar, 99)

	local milestoneContainer = mk("Frame", {
		Position = UDim2.fromOffset(8, 144),
		Size = UDim2.new(1, -16, 1, -150),
		BackgroundTransparency = 1,
		ZIndex = 4,
		Parent = overviewPane,
	})

	local function createMilestoneRow(idx, iconName, bfKey)
		local h = 28
		local row = mk("Frame", {
			Position = UDim2.fromOffset(0, (idx - 1) * (h + 3)),
			Size = UDim2.new(1, 0, 0, h),
			BackgroundColor3 = C_CARD2,
			BackgroundTransparency = 0.22,
			ZIndex = 4,
			Parent = milestoneContainer,
		})
		round(row, 6)
		local st = stroke(row, C_LINE, 1, 0.3)

		local icoBox = mk("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 6, 0.5, 0),
			Size = UDim2.fromOffset(20, 20),
			BackgroundColor3 = C_INPUT,
			ZIndex = 5,
			Parent = row,
		})
		round(icoBox, 5)
		local icoHolder = mk("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(16, 16),
			BackgroundTransparency = 1,
			ZIndex = 6,
			Parent = icoBox,
		})
		applyBfIcon(icoHolder, bfKey, iconName, C_ACC_SOFT, 0)

		local nameLbl = label({
			Position = UDim2.fromOffset(30, 0),
			Size = UDim2.new(0.54, -30, 1, 0),
			Text = "--",
			Font = Enum.Font.GothamBold,
			TextSize = 11,
			TextColor3 = C_TXT,
			ZIndex = 5,
			Parent = row,
		})

		local statLbl = label({
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -78, 0.5, 0),
			Size = UDim2.fromOffset(64, 16),
			Text = "--",
			Font = Enum.Font.GothamBold,
			TextSize = 10,
			TextColor3 = C_MUTED,
			TextXAlignment = Enum.TextXAlignment.Right,
			ZIndex = 5,
			Parent = row,
		})

		local barBg = mk("Frame", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -8, 0.5, 0),
			Size = UDim2.fromOffset(62, 6),
			BackgroundColor3 = C_INPUT,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			ZIndex = 5,
			Parent = row,
		})
		round(barBg, 99)
		local barFill = mk("Frame", {
			Size = UDim2.fromScale(0, 1),
			BackgroundColor3 = C_ACC,
			BorderSizePixel = 0,
			ZIndex = 6,
			Parent = barBg,
		})
		round(barFill, 99)

		return { row = row, stroke = st, icon = icoHolder, iconName = iconName, usesBfIcon = (bfKey ~= nil), name = nameLbl, stat = statLbl, fill = barFill }
	end

	UI.msRow1 = createMilestoneRow(1, "bolt", "Dark Step")
	UI.msRow2 = createMilestoneRow(2, "crown", nil)
	UI.msRow3 = createMilestoneRow(3, "target", "Human")

	local arsenalPane = mk("ScrollingFrame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = C_LINE2,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
		Visible = false,
		ZIndex = 3,
		Parent = canvas,
	})
	mk("UIPadding", {
		PaddingTop = UDim.new(0, 6),
		PaddingLeft = UDim.new(0, 6),
		PaddingRight = UDim.new(0, 8),
		PaddingBottom = UDim.new(0, 6),
		Parent = arsenalPane,
	})
	mk("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder, Parent = arsenalPane })
	UI.arsenalPane = arsenalPane

	local ARSENAL_SPECS = {
		{ key = "Godhuman",       title = "Godhuman",           sub = "Fighting Style • 350", max = 350, kind = "melee", bfIcon = "Godhuman" },
		{ key = "DragonTalon",    title = "Dragon Talon",       sub = "Fighting Style • 400", max = 400, kind = "melee", bfIcon = "Dragon Talon" },
		{ key = "ElectricClaw",   title = "Electric Claw",      sub = "Fighting Style • 400", max = 400, kind = "melee", bfIcon = "Electric Claw" },
		{ key = "SharkmanKarate", title = "Sharkman Karate",    sub = "Fighting Style • 400", max = 400, kind = "melee", bfIcon = "Sharkman Karate" },
		{ key = "DeathStep",      title = "Death Step",         sub = "Fighting Style • 400", max = 400, kind = "melee", bfIcon = "Death Step" },
		{ key = "Superhuman",     title = "Superhuman",         sub = "Fighting Style • 400", max = 400, kind = "melee", bfIcon = "Superhuman" },
		{ key = "DragonClaw",     title = "Dragon Claw",        sub = "Fighting Style • 400", max = 400, kind = "melee", bfIcon = "Dragon Breath" },
		{ key = "FishmanKarate",  title = "Water Kung Fu",      sub = "Fighting Style • 400", max = 400, kind = "melee", bfIcon = "Water Kung Fu" },
		{ key = "Electro",        title = "Electric",           sub = "Fighting Style • 400", max = 400, kind = "melee", bfIcon = "Electric" },
		{ key = "BlackLeg",       title = "Dark Step",          sub = "Fighting Style • 400", max = 400, kind = "melee", bfIcon = "Dark Step" },
		{ key = "SanguineArt",    title = "Sanguine Art",       sub = "Fighting Style • 400", max = 400, kind = "melee", bfIcon = "Sanguine Art" },
		{ key = "CDK",            title = "Cursed Dual Katana", sub = "Mythical Sword",       max = 1,   kind = "item",  item = "Cursed Dual Katana", aliases = { "Cursed Dual Katana" }, bfIcon = "Cursed Dual Katana" },
		{ key = "SkullGuitar",    title = "Soul Guitar",        sub = "Mythical Gun",         max = 1,   kind = "item",  item = "Skull Guitar",       aliases = { "Skull Guitar", "Soul Guitar" }, bfIcon = "Skull Guitar" },
		{ key = "Yama",           title = "Yama",               sub = "Legendary Sword",      max = 1,   kind = "item",  item = "Yama",               aliases = { "Yama" }, bfIcon = "Yama" },
		{ key = "Tushita",        title = "Tushita",            sub = "Legendary Sword",      max = 1,   kind = "item",  item = "Tushita",            aliases = { "Tushita" }, bfIcon = "Tushita" },
		{ key = "Saber",          title = "Saber",              sub = "Legendary Sword",      max = 1,   kind = "item",  item = "Saber",              aliases = { "Saber", "Saber V2" }, bfIcon = "Saber" },
		{ key = "Rengoku",        title = "Rengoku",            sub = "Legendary Sword",      max = 1,   kind = "item",  item = "Rengoku",            aliases = { "Rengoku" }, bfIcon = "Rengoku" },
		{ key = "WarriorHelmet",  title = "Warrior Helmet",     sub = "Bartilo Accessory",    max = 1,   kind = "item",  item = "Warrior Helmet",     aliases = { "Warrior Helmet" }, bfIcon = "Warrior Helmet" },
		{ key = "ValkyrieHelm",   title = "Valkyrie Helm",      sub = "rip_indra Accessory",  max = 1,   kind = "item",  item = "Valkyrie Helm",      aliases = { "Valkyrie Helm" }, bfIcon = "Valkyrie Helm" },
	}

	UI.arsenalRows = {}
	for orderIdx, sp in ipairs(ARSENAL_SPECS) do
		local r = mk("Frame", {
			LayoutOrder = orderIdx,
			Size = UDim2.new(1, 0, 0, 38),
			BackgroundColor3 = C_CARD2,
			BackgroundTransparency = 0.15,
			ZIndex = 4,
			Parent = arsenalPane,
		})
		round(r, 8)
		local st = stroke(r, C_LINE, 1, 0.3)

		local badge = mk("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 7, 0.5, 0),
			Size = UDim2.fromOffset(28, 28),
			BackgroundColor3 = C_INPUT,
			ZIndex = 5,
			Parent = r,
		})
		round(badge, 7)
		local badgeSt = stroke(badge, C_LINE, 1, 0.35)
		local ic = mk("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(24, 24),
			BackgroundTransparency = 1,
			ZIndex = 6,
			Parent = badge,
		})
		applyBfIcon(ic, sp.bfIcon, sp.kind == "melee" and "bolt" or "swords", C_DIM, 0.3)

		local tLbl = label({
			Position = UDim2.fromOffset(41, 4),
			Size = UDim2.new(1, -128, 0, 15),
			Text = sp.title,
			Font = Enum.Font.GothamBold,
			TextSize = 11,
			TextColor3 = C_TXT,
			ZIndex = 5,
			Parent = r,
		})
		local sLbl = label({
			Position = UDim2.fromOffset(41, 19),
			Size = UDim2.new(1, -128, 0, 13),
			Text = sp.sub,
			Font = Enum.Font.Gotham,
			TextSize = 9,
			TextColor3 = C_DIM,
			ZIndex = 5,
			Parent = r,
		})

		local pill = mk("Frame", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -7, 0.5, 0),
			Size = UDim2.fromOffset(74, 20),
			BackgroundColor3 = C_INPUT,
			ZIndex = 5,
			Parent = r,
		})
		round(pill, 6)
		local pillSt = stroke(pill, C_LINE, 1, 0.4)
		local pillTxt = label({
			Size = UDim2.fromScale(1, 1),
			Text = "LOCKED",
			Font = Enum.Font.GothamBold,
			TextSize = 9,
			TextColor3 = C_DIM,
			TextXAlignment = Enum.TextXAlignment.Center,
			ZIndex = 6,
			Parent = pill,
		})

		UI.arsenalRows[sp.key] = {
			spec = sp,
			row = r,
			stroke = st,
			badge = badge,
			badgeStroke = badgeSt,
			icon = ic,
			title = tLbl,
			sub = sLbl,
			pill = pill,
			pillStroke = pillSt,
			pillTxt = pillTxt,
		}
	end

	local function switchTab(tabName)
		UI.activeTab = tabName
		local isMain = (tabName == "main")
		UI.overviewPane.Visible = isMain
		UI.arsenalPane.Visible = not isMain

		local function applyTabStyle(meta, active)
			meta.btn.BackgroundColor3 = active and C_ROW_PLAY or C_SIDE
			meta.btn.BackgroundTransparency = active and 0.1 or 0.45
			meta.stroke.Color = active and C_ACC or C_LINE
			meta.stroke.Transparency = active and 0.35 or 0.45
			meta.skin.box.Visible = active
			meta.badge.BackgroundColor3 = active and C_ACC or C_CARD2
			meta.badge.BackgroundTransparency = active and 0.65 or 0.15
			meta.badgeStroke.Color = active and C_ACC_SOFT or C_LINE
			meta.label.Font = active and Enum.Font.GothamBold or Enum.Font.GothamMedium
			meta.label.TextColor3 = active and C_TXT or C_MUTED
			drawVectorIcon(meta.icon, meta.iconName, active and C_ACC_SOFT or C_MUTED)
		end
		applyTabStyle(UI.tabMain, isMain)
		applyTabStyle(UI.tabItems, not isMain)
	end

	UI.tabMain.btn.MouseButton1Click:Connect(function() switchTab("main") end)
	UI.tabItems.btn.MouseButton1Click:Connect(function() switchTab("items") end)

	local controlBar = mk("Frame", {
		Name = "ControlBar",
		Position = UDim2.new(0, 6, 1, -(BAR_H + 4)),
		Size = UDim2.new(1, -12, 0, BAR_H),
		BackgroundColor3 = C_SIDE,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 4,
		Parent = main,
	})
	round(controlBar, 10)
	stroke(controlBar, C_LINE, 1, 0.1)

	UI.btnDiscord = mk("TextButton", {
		Position = UDim2.fromOffset(6, 5),
		Size = UDim2.new(1, -152, 1, -10),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 5,
		Parent = controlBar,
	})

	local dcBadge = mk("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 4, 0.5, 0),
		Size = UDim2.fromOffset(30, 30),
		BackgroundColor3 = C_DISCORD,
		BackgroundTransparency = 0,
		ZIndex = 6,
		Parent = UI.btnDiscord,
	})
	round(dcBadge, 8)

	local dcIcon = mk("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(19, 19),
		BackgroundTransparency = 1,
		ZIndex = 7,
		Parent = dcBadge,
	})
	if DISCORD_CUSTOM_ASSET and DISCORD_CUSTOM_ASSET ~= "" then
		UI.dcLogoImg = mk("ImageLabel", {
			Name = "DiscordClyde",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			ScaleType = Enum.ScaleType.Fit,
			Image = DISCORD_CUSTOM_ASSET,
			ZIndex = 7,
			Parent = dcIcon,
		})
	else
		drawVectorIcon(dcIcon, "discord", Color3.fromRGB(255, 255, 255))
	end

	UI.barDiscordTitle = label({
		Position = UDim2.fromOffset(42, 3),
		Size = UDim2.new(1, -46, 0, 16),
		Text = "Aurora X Community",
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		TextColor3 = C_TXT,
		ZIndex = 6,
		Parent = UI.btnDiscord,
	})

	UI.barDiscordSub = label({
		Position = UDim2.fromOffset(42, 19),
		Size = UDim2.new(1, -46, 0, 14),
		Text = DISCORD_LABEL,
		Font = Enum.Font.GothamMedium,
		TextSize = 10,
		TextColor3 = C_ACC_SOFT,
		ZIndex = 6,
		Parent = UI.btnDiscord,
	})

	UI.btnDiscord.MouseButton1Click:Connect(function()
		pcall(function()
			local cb = setclipboard or toclipboard or set_clipboard
			if type(cb) == "function" then
				cb(DISCORD_INVITE)
			end
		end)
		UI.barDiscordSub.Text = "Copied Discord Link!"
		UI.barDiscordSub.TextColor3 = C_GREEN
		task.delay(1.5, function()
			if UI.barDiscordSub and UI.barDiscordSub.Parent then
				UI.barDiscordSub.Text = DISCORD_LABEL
				UI.barDiscordSub.TextColor3 = C_ACC_SOFT
			end
		end)
	end)

	UI.btnStop = mk("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -8, 0.5, 0),
		Size = UDim2.fromOffset(130, 32),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		Text = "",
		AutoButtonColor = false,
		ZIndex = 5,
		Parent = controlBar,
	})
	round(UI.btnStop, 8)
	UI.btnStopStroke = stroke(UI.btnStop, Color3.fromRGB(58, 68, 96), 1, 0.2)
	UI.btnStopGrad = mk("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(34, 41, 60)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(22, 27, 41)),
		}),
		Parent = UI.btnStop,
	})
	local btnStopRow = mk("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 6,
		Parent = UI.btnStop,
	})
	mk("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 7),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = btnStopRow,
	})

	UI.btnStopIcon = mk("Frame", {
		LayoutOrder = 1,
		Size = UDim2.fromOffset(11, 11),
		BackgroundTransparency = 1,
		ZIndex = 7,
		Parent = btnStopRow,
	})
	drawVectorIcon(UI.btnStopIcon, "pause", Color3.fromRGB(248, 113, 113))

	UI.btnStopLbl = label({
		LayoutOrder = 2,
		Size = UDim2.fromOffset(82, 16),
		Text = "Pause ShadowHud",
		Font = Enum.Font.GothamBold,
		TextSize = 11,
		TextColor3 = C_TXT,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 7,
		Parent = btnStopRow,
	})

	UI.bubble = mk("TextButton", {
		Name = "ToggleBubble",
		Size = UDim2.fromOffset(46, 46),
		Position = UDim2.new(0, 16, 1, -66),
		BackgroundColor3 = C_CARD,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 10,
		Parent = ScreenGui,
	})
	round(UI.bubble, 14)
	local bubbleStroke = stroke(UI.bubble, C_ACC, 1.6, 0.15)
	mk("UIGradient", {
		Rotation = 45,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, C_AQUA),
			ColorSequenceKeypoint.new(0.5, C_ACC),
			ColorSequenceKeypoint.new(1, C_PURPLE),
		}),
		Parent = bubbleStroke,
	})
	UI.bubbleArt = createArtSlot(UI.bubble, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(34, 34),
		Radius = 0,
		CornerHd = false,
		ZIndex = 11,
	})
	UI.bubbleArt.box.BackgroundTransparency = 1
	applyStarMascotToSlot(UI.bubbleArt)

	do
		local bDrag, bInput, bStart, bPos, moved = false, nil, nil, nil, false
		UI.bubble.InputBegan:Connect(function(inp)
			if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
				bDrag = true
				moved = false
				bStart = inp.Position
				bPos = UI.bubble.Position
				inp.Changed:Connect(function()
					if inp.UserInputState == Enum.UserInputState.End then
						bDrag = false
					end
				end)
			end
		end)
		UI.bubble.InputChanged:Connect(function(inp)
			if inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch then
				bInput = inp
			end
		end)
		UserInputService.InputChanged:Connect(function(inp)
			if inp == bInput and bDrag then
				local d = inp.Position - bStart
				if d.Magnitude > 6 then moved = true end
				UI.bubble.Position = UDim2.new(bPos.X.Scale, bPos.X.Offset + d.X, bPos.Y.Scale, bPos.Y.Offset + d.Y)
			end
		end)
		UI.bubble.MouseButton1Click:Connect(function()
			if moved then return end
			main.Visible = not main.Visible
		end)
	end

	UI.btnMin.MouseButton1Click:Connect(function()
		main.Visible = false
	end)

	local whiteScreenState = Config.WhiteScreen and true or false
	UI.btnRender.MouseButton1Click:Connect(function()
		whiteScreenState = not whiteScreenState
		pcall(function() RunService:Set3dRenderingEnabled(not whiteScreenState) end)
		drawVectorIcon(UI.btnRenderIcon, "eye", whiteScreenState and C_ACC or C_MUTED)
	end)

	loadPanelCrestInto({ UI.hdrLogo, UI.bubbleArt }, UI.skinSlots)

	local function titleCase(str)
		return (tostring(str or ""):gsub("(%a)([%w_']*)", function(a, b)
			return string.upper(a) .. string.lower(b)
		end))
	end

	local PHASE_META = {
		["farm"]        = { badge = "FARMING",     icon = "target", color = C_ACC,    sub = "Auto Farm Level" },
		["farm level"]  = { badge = "FARMING",     icon = "target", color = C_ACC,    sub = "Auto Farm Level" },
		["quest"]       = { badge = "FARMING",     icon = "target", color = C_ACC,    sub = "Auto Farm Level" },
		["combat"]      = { badge = "BOSS",        icon = "swords", color = C_GOLD,   sub = "Fighting Boss" },
		["material"]    = { badge = "MATERIAL",    icon = "bolt",   color = C_AQUA,   sub = "Farming Drops" },
		["bone farm"]   = { badge = "BONES",       icon = "target", color = C_PURPLE, sub = "Haunted Castle" },
		["cake farm"]   = { badge = "CAKE PRINCE", icon = "crown",  color = C_GOLD,   sub = "Farming Katakuri" },
		["raid"]        = { badge = "RAID",        icon = "bolt",   color = C_PURPLE, sub = "Auto Dungeon" },
		["soul guitar"] = { badge = "SOUL GUITAR", icon = "swords", color = C_AQUA,   sub = "Soul Guitar Quest" },
		["cdk"]         = { badge = "CDK",         icon = "swords", color = C_GOLD,   sub = "Cursed Dual Katana" },
		["saber"]       = { badge = "SABER",       icon = "swords", color = C_ACC,    sub = "Saber Boss Quest" },
		["yama"]        = { badge = "YAMA",        icon = "swords", color = C_RED,    sub = "Sealed Katana" },
		["tushita"]     = { badge = "TUSHITA",     icon = "swords", color = C_AQUA,   sub = "Holy Torch Quest" },
		["godhuman"]    = { badge = "MASTERY",     icon = "bolt",   color = C_GOLD,   sub = "Fighting Styles" },
		["bartilo"]     = { badge = "BARTILO",     icon = "crown",  color = C_ACC,    sub = "Colosseum Quest" },
		["race v2"]     = { badge = "RACE V2",     icon = "bolt",   color = C_GREEN,  sub = "Flower Quest" },
		["race v3"]     = { badge = "RACE V3",     icon = "bolt",   color = C_GREEN,  sub = "Arowe Trial" },
		["sea 2"]       = { badge = "SECOND SEA",  icon = "crown",  color = C_AQUA,   sub = "Ice Admiral Quest" },
		["sea 3"]       = { badge = "THIRD SEA",   icon = "crown",  color = C_PURPLE, sub = "rip_indra Quest" },
		["chalice"]     = { badge = "CHALICE",     icon = "crown",  color = C_GOLD,   sub = "Boss Summon" },
		["secret"]      = { badge = "SECRETS",     icon = "crown",  color = C_GOLD,   sub = "First Sea Secrets" },
	}

	local lastRawStatus = ""
	function SetStatus(text)
		local raw = string.lower(tostring(text or ""))
		if lastRawStatus ~= raw then
			lastRawStatus = raw
			print("ui: " .. raw)
		end
		if not KaitunRunning then return end

		local cat, detail = raw:match("^([^|]+)|%s*(.+)$")
		cat = cat and cat:gsub("^%s+", ""):gsub("%s+$", "") or "farm"
		detail = detail and detail:gsub("^%s+", ""):gsub("%s+$", "") or raw
		detail = detail:gsub("%s*|%s*lv%s*%d+.*$", "")
		if detail:find("accepting ") then
			detail = detail:gsub("accepting%s+", "Farming ")
		end

		local meta = PHASE_META[cat] or { badge = string.upper(cat), icon = "target", color = C_ACC, sub = "Auto Farm Active" }
		UI.taskPhaseLbl.Text = meta.badge
		UI.taskPhaseLbl.TextColor3 = meta.color
		UI.taskPhaseStroke.Color = meta.color
		if UI.petStroke then
			UI.petStroke.Color = meta.color
		end

		UI.taskHeadline.Text = titleCase(detail)
		if cat == "secret" and type(SecretQuestStatusSub) == "string" and SecretQuestStatusSub ~= "" then
			UI.taskSubline.Text = SecretQuestStatusSub
		else
			UI.taskSubline.Text = meta.sub
		end
	end

	local function setKaitunState(running)
		KaitunRunning = running
		getgenv().AuroraKaitunRunning = running
		if UI.setPetState then
			UI.setPetState(running)
		end
		if not running then
			StopTween()
			if SecretQuest and SecretQuest.Pause then
				pcall(SecretQuest.Pause)
			end
			local liveChar = (LocalPlayer and LocalPlayer.Character) or Character
			local hrp = liveChar and liveChar:FindFirstChild("HumanoidRootPart")
			local fv = hrp and hrp:FindFirstChild("fixvelo")
			if fv then
				fv:Destroy()
			end
			UI.btnStop.Size = UDim2.fromOffset(124, 30)
			TweenService:Create(UI.btnStop, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
				Size = UDim2.fromOffset(130, 32),
			}):Play()
			UI.btnStopGrad.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(36, 198, 118)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(16, 146, 84)),
			})
			UI.btnStopStroke.Color = Color3.fromRGB(92, 232, 160)
			UI.btnStopStroke.Transparency = 0.25
			UI.btnStopLbl.Text = "Start ShadowHud"
			UI.btnStopLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
			drawVectorIcon(UI.btnStopIcon, "play", Color3.fromRGB(255, 255, 255))

			UI.taskPhaseLbl.Text = "PAUSED"
			UI.taskPhaseLbl.TextColor3 = C_GOLD
			UI.taskPhaseStroke.Color = C_GOLD
			UI.taskHeadline.Text = "ShadowHud Paused"
			UI.taskSubline.Text = "Standby"
		else
			UI.btnStop.Size = UDim2.fromOffset(124, 30)
			TweenService:Create(UI.btnStop, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
				Size = UDim2.fromOffset(130, 32),
			}):Play()
			UI.btnStopGrad.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(34, 41, 60)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(22, 27, 41)),
			})
			UI.btnStopStroke.Color = Color3.fromRGB(58, 68, 96)
			UI.btnStopStroke.Transparency = 0.2
			UI.btnStopLbl.Text = "Pause ShadowHud"
			UI.btnStopLbl.TextColor3 = C_TXT
			drawVectorIcon(UI.btnStopIcon, "pause", Color3.fromRGB(248, 113, 113))
			SetStatus(lastRawStatus ~= "" and lastRawStatus or "farm | Auto Farm Level")
		end
	end

	UI.btnStop.MouseButton1Click:Connect(function()
		setKaitunState(not KaitunRunning)
	end)

	task.spawn(function()
		local dir = 1
		local pos = 0
		while task.wait(0.03) do
			if KaitunRunning and main.Visible and UI.overviewPane.Visible then
				pos = pos + (0.025 * dir)
				if pos >= 0.65 then pos = 0.65; dir = -1
				elseif pos <= 0 then pos = 0; dir = 1 end
				UI.pulseBar.Position = UDim2.fromScale(pos, 0)
				UI.pulseBar.BackgroundColor3 = C_ACC
			else
				UI.pulseBar.BackgroundColor3 = C_DIM
			end
		end
	end)
end

pcall(function()
	assert(getrawmetatable)
	local grm = getrawmetatable(game)
	setreadonly(grm, false)
	local old = grm.__namecall
	grm.__namecall = newcclosure(function(self, ...)
		local args = {...}
		local name = tostring(args[1])
		for _, remote in ipairs({"TeleportDetect", "CHECKER_1", "CHECKER", "GUI_CHECK", "OneMoreTime", "checkingSPEED", "BANREMOTE", "PERMAIDBAN", "KICKREMOTE", "BR_KICKPC", "BR_KICKMOBILE"}) do
			if name == remote then
				return
			end
		end
		return old(self, ...)
	end)
end)

print("anti anticheat initialized")

local function getLiveChar()
	local c = LocalPlayer and LocalPlayer.Character or nil
	if c and c.Parent then
		Character = c
		return c
	end
	if Character and Character.Parent then
		return Character
	end
	return c or Character
end

local function eachLocalTool(fn)
	if not LocalPlayer then return end
	local containers = {
		LocalPlayer:FindFirstChildOfClass("Backpack") or LocalPlayer:FindFirstChild("Backpack"),
		getLiveChar(),
		LocalPlayer:FindFirstChild("StarterGear"),
	}
	for i = 1, 3 do
		local container = containers[i]
		if container then
			for _, tool in ipairs(container:GetChildren()) do
				if tool:IsA("Tool") then
					if fn(tool, container) == true then
						return true
					end
				end
			end
		end
	end
	return false
end

local MELEE_ALIAS_SET = {
	combat = true, blackleg = true, darkstep = true, electro = true, electric = true,
	fishmankarate = true, waterkungfu = true, dragonclaw = true, dragonbreath = true,
	superhuman = true, deathstep = true, sharkmankarate = true, electricclaw = true,
	dragontalon = true, godhuman = true, sanguineart = true,
}

local function EquipTool(v)
	if not KaitunRunning then return end
	local liveChar = getLiveChar()
	local hum = liveChar and liveChar:FindFirstChildOfClass("Humanoid")
	local bp = LocalPlayer:FindFirstChildOfClass("Backpack") or LocalPlayer:FindFirstChild("Backpack")
	local t = bp and bp:FindFirstChild(v)
	if hum and t then
		hum:EquipTool(t)
	end
end

local lastBusoTryTick = 0
local function EnsureBusoHaki(liveChar)
	if not liveChar or liveChar:FindFirstChild("HasBuso") then return end
	local now = tick()
	if (now - lastBusoTryTick) < 8 then return end
	lastBusoTryTick = now
	task.spawn(function()
		pcall(function() CommF_:InvokeServer("Buso") end)
	end)
end

local function EquipWeapon(wType)
	if not KaitunRunning then return end
	if not wType then wType = "Melee" end
	local liveChar = getLiveChar()
	local hum = liveChar and liveChar:FindFirstChildOfClass("Humanoid")
	if not liveChar or not hum then return end
	EnsureBusoHaki(liveChar)

	local equipped = liveChar:FindFirstChildOfClass("Tool")
	if equipped then
		local eqTip = tostring(equipped.ToolTip or "")
		local eqName = tostring(equipped:GetAttribute("OriginalName") or equipped.Name):lower():gsub("[%s_%-]+", "")
		if eqTip == wType or (wType == "Melee" and MELEE_ALIAS_SET[eqName] == true) then
			return
		end
	end

	local bp = LocalPlayer:FindFirstChildOfClass("Backpack") or LocalPlayer:FindFirstChild("Backpack")
	if not bp then return end
	local matched, swordFallback = nil, nil
	for _, v in ipairs(bp:GetChildren()) do
		if v:IsA("Tool") then
			if v.ToolTip == wType then
				matched = v
				break
			elseif wType == "Melee" then
				local rawName = tostring(v:GetAttribute("OriginalName") or v.Name):lower():gsub("[%s_%-]+", "")
				if MELEE_ALIAS_SET[rawName] then
					matched = v
					break
				elseif not swordFallback and v.ToolTip == "Sword" then
					swordFallback = v
				end
			end
		end
	end
	matched = matched or swordFallback
	if matched then
		hum:EquipTool(matched)
	end
end

local AuroraInv = {
	cache = {},
	norm = {},
	materials = {},
	lastPull = 0,
	lastIrsScan = 0,
	aliases = {
		["Black Leg"] = { "Black Leg", "Dark Step", "BlackLeg" },
		["Dark Step"] = { "Dark Step", "Black Leg", "BlackLeg" },
		["Electro"] = { "Electro", "Electric" },
		["Electric"] = { "Electric", "Electro" },
		["Fishman Karate"] = { "Fishman Karate", "Water Kung Fu" },
		["Water Kung Fu"] = { "Water Kung Fu", "Fishman Karate" },
		["Dragon Breath"] = { "Dragon Breath", "Dragon Claw" },
		["Dragon Claw"] = { "Dragon Claw", "Dragon Breath" },
		["Godhuman"] = { "Godhuman", "God Human" },
		["Skull Guitar"] = { "Skull Guitar", "Soul Guitar" },
		["Soul Guitar"] = { "Soul Guitar", "Skull Guitar" },
		["Cursed Dual Katana"] = { "Cursed Dual Katana", "CDK" },
		["Saber"] = { "Saber", "Saber V2" },
		["Sanguine Art"] = { "Sanguine Art" },
	},
}
local ServerInventoryCache = AuroraInv.cache
local ServerMaterialCache = AuroraInv.materials

do
	local function normKey(s)
		local clean = tostring(s or ""):gsub("%s*%b[]", ""):gsub("%s*%b()", "")
		local out = clean:lower():gsub("[%s_%-%(%)%[%]]+", "")
		return out
	end
	AuroraInv.normKey = normKey

	function AuroraInv.record(rawName, mastery, count, itemType)
		if not rawName or rawName == "" then return end
		local nm = tostring(rawName)
		local mas = tonumber(mastery) or 0
		local cnt = tonumber(count) or 1
		local prev = AuroraInv.cache[nm]
		local entry = {
			owned = true,
			mastery = math.max(mas, prev and prev.mastery or 0),
			count = math.max(cnt, prev and prev.count or 1),
			type = tostring(itemType or (prev and prev.type) or ""),
		}
		AuroraInv.cache[nm] = entry
		AuroraInv.norm[normKey(nm)] = entry
	end

	function AuroraInv.getEntry(nameOrAliases)
		local list = type(nameOrAliases) == "table" and nameOrAliases or (AuroraInv.aliases[nameOrAliases] or { nameOrAliases })
		for _, nm in ipairs(list) do
			local direct = AuroraInv.cache[nm]
			if direct and direct.owned then return direct end
			local byNorm = AuroraInv.norm[normKey(nm)]
			if byNorm and byNorm.owned then return byNorm end
		end
		return nil
	end

	function AuroraInv.scanLocal()
		pcall(function()
			eachLocalTool(function(tool)
				local lvObj = tool:FindFirstChild("Level")
				local mlv = (lvObj and tonumber(lvObj.Value)) or tonumber(tool:GetAttribute("Level")) or tonumber(tool:GetAttribute("Mastery")) or 0
				local tp = tostring(tool.ToolTip or "")
				AuroraInv.record(tool.Name, mlv, 1, tp)
				for _, attrKey in ipairs({ "OriginalName", "ItemName", "DisplayName", "WeaponName" }) do
					local orig = tool:GetAttribute(attrKey)
					if orig and orig ~= "" then
						AuroraInv.record(tostring(orig), mlv, 1, tp)
					end
				end
			end)
		end)
	end

	function AuroraInv.ingest(inv)
		if type(inv) ~= "table" then return end
		for k, v in pairs(inv) do
			if type(v) == "table" then
				local nm = v.Name or v.ItemName or v.StorageKey or v.WeaponName or (type(k) == "string" and k or nil)
				if nm then
					local mas = tonumber(v.Mastery) or tonumber(v.Level) or 0
					local cnt = tonumber(v.Count) or tonumber(v.Value) or 1
					AuroraInv.record(tostring(nm), mas, cnt, v.Type or v.Category or "")
					if v.Type == "Material" or v.Count then
						ServerMaterialCache[tostring(nm)] = cnt
					end
				elseif k == "Swords" or k == "Guns" or k == "Accessories" or k == "Wear" or k == "Melee" then
					AuroraInv.ingest(v)
				end
			elseif type(k) == "string" and (v == true or (type(v) == "number" and v > 0)) then
				AuroraInv.record(k, type(v) == "number" and v or 0, 1, "")
			end
		end
	end

	function AuroraInv.scanIRS(force)
		local now = tick()
		if not force and (now - AuroraInv.lastIrsScan) < 1.5 then
			return
		end
		AuroraInv.lastIrsScan = now
		pcall(function()
			if not IRS or not KEYS or not MATCH then return end
			for kName, keyConst in pairs(KEYS) do
				if keyConst ~= nil then
					local okD, data = pcall(function() return IRS:GetItems(keyConst) end)
					if okD and type(data) == "table" then
						local isMas = (keyConst == KEYS.MASTERY) or tostring(kName):upper():find("MASTERY") ~= nil
						for k, v in pairs(data) do
							local itemId = type(v) == "table" and (v.ItemId or v.Id or k) or k
							local qtyOrVal = type(v) == "table" and tonumber(v.Value or v.Quantity or v.Mastery or 1) or tonumber(v) or (v == true and 1 or 0)
							if qtyOrVal and qtyOrVal > 0 and itemId ~= nil then
								local okM, m = pcall(MATCH, itemId)
								local item = okM and ((m and m._ok) or m) or nil
								if item and item.Display then
									local c = tostring(item.Display.Category or "")
									local sk = item.Index and item.Index.StorageKey
									local dn = item.Display.Name
									local mas = isMas and qtyOrVal or 0
									if sk then AuroraInv.record(sk, mas, qtyOrVal, c) end
									if dn then AuroraInv.record(dn, mas, qtyOrVal, c) end
								elseif type(itemId) == "string" then
									AuroraInv.record(itemId, isMas and qtyOrVal or 0, qtyOrVal, "")
								end
							end
						end
					end
				end
			end
		end)
	end
end

local function RefreshServerInventory(force)
	AuroraInv.scanLocal()
	AuroraInv.scanIRS(force)
	local now = tick()
	if not force and (now - AuroraInv.lastPull) < 3 then
		return
	end
	AuroraInv.lastPull = now
	pcall(function() AuroraInv.ingest(CommF_:InvokeServer("getInventory")) end)
	pcall(function() AuroraInv.ingest(CommF_:InvokeServer("getInventoryWeapons")) end)
end

local function HasItem(name)
	local aliases = AuroraInv.aliases[name] or { name }
	local normSet = {}
	for _, nm in ipairs(aliases) do
		normSet[AuroraInv.normKey(nm)] = true
	end
	return eachLocalTool(function(tool)
		if normSet[AuroraInv.normKey(tool.Name)] then return true end
		for _, attrKey in ipairs({ "OriginalName", "ItemName", "DisplayName", "WeaponName" }) do
			local av = tool:GetAttribute(attrKey)
			if av and normSet[AuroraInv.normKey(av)] then return true end
		end
		return false
	end)
end

local function CheckItem(Name)
	AuroraInv.scanLocal()
	if HasItem(Name) then
		AuroraInv.record(Name, 0, 1, "")
		return true
	end
	if AuroraInv.getEntry(Name) then
		return true
	end
	AuroraInv.scanIRS(false)
	return AuroraInv.getEntry(Name) ~= nil
end

local World = {}
do
	local cachedRealmMod = nil
	World.GetSeaNumber = function()
		local byPlace = BLOX_FRUITS_SEA_IDS[game.PlaceId]
		if byPlace then
			return byPlace
		end
		local ok, seaStr = pcall(function()
			if not cachedRealmMod then
				local util = ReplicatedStorage:FindFirstChild("Util")
				local realm = util and util:FindFirstChild("Realm")
				if realm then
					cachedRealmMod = require(realm)
				end
			end
			if cachedRealmMod and type(cachedRealmMod.getCurrentSeaAsync) == "function" then
				return cachedRealmMod.getCurrentSeaAsync()
			end
		end)
		if ok then
			if seaStr == "Sea1" then return 1
			elseif seaStr == "Sea2" then return 2
			elseif seaStr == "Sea3" then return 3 end
		end
		return 0
	end
end
World.Sea1 = function()
	return World.GetSeaNumber() == 1
end
World.Sea2 = function()
	return World.GetSeaNumber() == 2
end
World.Sea3 = function()
	return World.GetSeaNumber() == 3
end

local LastTravel = 0

local function RunTween(v, high)
	if not KaitunRunning then return nil end
	local liveChar = getLiveChar()
	while not liveChar or not liveChar.PrimaryPart or not liveChar:FindFirstChildOfClass("Humanoid") do
		if not KaitunRunning then return nil end
		LogChange("tween_wait", "tween: waiting for character")
		task.wait()
		liveChar = getLiveChar()
	end
	local rootPart = liveChar:FindFirstChild("HumanoidRootPart") or liveChar.PrimaryPart
	if not rootPart then
		LogChange("tween_root", "tween: root missing")
		return
	end
	if typeof(v) == "CFrame" then
		v = v.Position
	end
	local hum = liveChar:FindFirstChildOfClass("Humanoid")
	if hum then hum.Sit = false end
	local targetCFrame = typeof(v) == "Vector3" and CFrame.new(v) or v
	local pos = targetCFrame.Position + Vector3.new(0, high or 0, 0)
	local rot = rootPart.CFrame - rootPart.Position
	local finalCFrame = CFrame.new(pos) * rot
	local distance = (rootPart.Position - finalCFrame.Position).Magnitude
	local speed
	if distance < 250 then
		speed = 285
	elseif distance < 500 then
		speed = 260
	elseif distance < 1000 then
		speed = 240
	else
		speed = 200
	end
	local travelTime = distance / speed
	if distance >= 1000 then
		LogChange("long_tween", "tween: long travel")
	end
	tw = TweenService:Create(rootPart, TweenInfo.new(travelTime, Enum.EasingStyle.Linear, Enum.EasingDirection.Out), { CFrame = finalCFrame })
	tw:Play()
	return tw
end

local function BreakClouds()
	if not KaitunRunning then return end
	if workspace.Map:FindFirstChild("Sky") then
		for _, v in workspace.Map.Sky:GetChildren() do
			if v:IsA("MeshPart") and v.Name == "cloud" and (Vector3.new(-4208.15869140625, 1089.8868408203125, -373.052490234375) - v.Position).Magnitude < 50 and not v:GetAttribute("Broken") then
				EquipWeapon()
				Character.HumanoidRootPart:PivotTo(v.CFrame)
				task.wait(0.25)
				ReplicatedStorage.Modules.Net["RE/RegisterAttack"]:FireServer(0.4)
				ReplicatedStorage.Modules.Net["RE/RegisterHit"]:FireServer(v)
				task.wait(0.5)
			end
		end
	end
end

local function SmartTween(t)
	if not KaitunRunning then return end
	if World.Sea3() then
		if not CheckItem("Valkyrie Helm") then
			LogChange("entrance_block", "travel: missing valkyrie helm")
			return
		end
	end
	if typeof(t) == "CFrame" then
		t = t.Position
	end
	local liveChar = getLiveChar()
	while not liveChar or not liveChar.PrimaryPart or not (liveChar:FindFirstChildOfClass("Humanoid") or liveChar:FindFirstChild("Humanoid")) do
		if not KaitunRunning then return end
		task.wait()
		liveChar = getLiveChar()
	end
	local _is
	if World.Sea3() then
		_is = {
			{ Vector3.new(-5027.0302734375, 316.5475769042969, -3206.70361328125), Vector3.new(5650.94775390625, 1017.2747802734375, -350.37918090820312) },
			{ Vector3.new(5650.94775390625, 1017.2747802734375, -350.37918090820312), Vector3.new(-5027.0302734375, 316.5475769042969, -3206.70361328125) },
			{ Vector3.new(-12463.6025390625, 378.32705688476562, -7566.0830078125), Vector3.new(-5060.41162109375, 316.5475769042969, -3193.224853515625) },
			{ Vector3.new(-5060.41162109375, 318.50201416015625, -3193.224853515625), Vector3.new(-12463.6025390625, 376.3725280761719, -7566.0830078125) },
		}
	elseif World.Sea2() then
		_is = {
			{ Vector3.new(-390, 332, 673), Vector3.new(-390, 332, 673) },
			{ Vector3.new(2285, 15, 905), Vector3.new(2285, 15, 905) },
			{ Vector3.new(923, 126, 32852), Vector3.new(923, 126, 32852) },
			{ Vector3.new(-6509, 83, -133), Vector3.new(-6509, 83, -133) },
		}
	elseif World.Sea1() then
		_is = {
			{ Vector3.new(61163.8515625, 11.6796875, 1819.7841796875), Vector3.new(4050.31103515625, -1.6880035400390625, -1814.1240234375) },
			{ Vector3.new(3864.8515625, 6.6796875, -1926.7841796875), Vector3.new(61170.046875, -2, 1952.833984375) },
			{ Vector3.new(-4166.60986328125, 1093.697998046875, -347.16226196289062), Vector3.new(-6020.27734375, 5469.15625, 2209.776123046875) },
		}
	else
		return
	end

	local min = nil
	local pos = 1
	for i, v in ipairs(_is) do
		local distanceToTarget = (t - v[1]).Magnitude
		if min == nil then
			min = distanceToTarget
		else
			if distanceToTarget < min then
				min = distanceToTarget
				pos = i
			end
		end
	end
	local dist = LocalPlayer:DistanceFromCharacter(t)
	local disttotp = LocalPlayer:DistanceFromCharacter(_is[pos][2])
	if (min + disttotp) < dist and (tick() - LastTravel) >= 1 then
		LastTravel = tick()
		print("travel: using entrance")
		tw = RunTween(_is[pos][2])
		if tw then
			tw.Completed:Wait()
		end
		if not KaitunRunning then return end
		task.wait(0.25)
		print("travel: requesting entrance")
		task.wait(0.25)
		if not CollectionService:HasTag(LocalPlayer, "Teleporting") then
			CommF_:InvokeServer("requestEntrance", _is[pos][1])
		end
		repeat task.wait() until not KaitunRunning or (LocalPlayer:DistanceFromCharacter(_is[pos][1]) < LocalPlayer:DistanceFromCharacter(_is[pos][2]))
		print("travel: entrance reached")
		task.wait(0.25)
	end
end

local function Tween(v, speed, high)
	if not KaitunRunning then
		return {
			Completed = {
				Wait = function() task.wait(0.1) end,
				Connect = function(_, fn) return { Disconnect = function() end } end
			},
			Cancel = function() end,
			PlaybackState = Enum.PlaybackState.Cancelled
		}
	end
	local liveChar = getLiveChar()
	while not liveChar or not liveChar.PrimaryPart or not liveChar:FindFirstChildOfClass("Humanoid") do
		if not KaitunRunning then break end
		task.wait()
		liveChar = getLiveChar()
	end
	SmartTween(v)
	return RunTween(v, high) or {
		Completed = {
			Wait = function() task.wait(0.1) end,
			Connect = function(_, fn) return { Disconnect = function() end } end
		},
		Cancel = function() end,
		PlaybackState = Enum.PlaybackState.Cancelled
	}
end

local function WaitForAliveCharacter()
	while true do
		WaitWhilePaused()
		local character = LocalPlayer.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if character and humanoid and humanoid.Health > 0 and root then
			return character, humanoid, root
		end
		task.wait(0.1)
	end
end

local function TweenWithRespawnRetry(target, speed, high)
	if not KaitunRunning then return false end
	while KaitunRunning do
		local currentCharacter = LocalPlayer.Character
		local currentHumanoid = currentCharacter and currentCharacter:FindFirstChildOfClass("Humanoid")
		local currentRoot = currentCharacter and currentCharacter:FindFirstChild("HumanoidRootPart")
		if not currentCharacter or not currentHumanoid or currentHumanoid.Health <= 0 or not currentRoot then
			LogChange("respawn_wait", "tween: waiting for respawn")
		end
		local startCharacter, humanoid, root = WaitForAliveCharacter()
		if not KaitunRunning then return false end
		LogChange("respawn_wait", "tween: character ready")
		local died = false
		local activeTween = nil

		local diedConnection = humanoid.Died:Connect(function()
			died = true
			if activeTween then
				pcall(function()
					activeTween:Cancel()
				end)
			end
		end)

		local ok, tweenOrError = pcall(function()
			return Tween(target, speed, high)
		end)

		if ok and tweenOrError then
			activeTween = tweenOrError

			local finished = false
			local playbackState = nil
			local completedConnection = activeTween.Completed:Connect(function(state)
				playbackState = state
				finished = true
			end)

			local currentState = activeTween.PlaybackState
			if currentState == Enum.PlaybackState.Completed or currentState == Enum.PlaybackState.Cancelled then
				playbackState = currentState
				finished = true
			end

			if died or not KaitunRunning then
				pcall(function()
					activeTween:Cancel()
				end)
			end

			while not finished and KaitunRunning do
				task.wait(0.05)
			end

			completedConnection:Disconnect()
			diedConnection:Disconnect()

			if not KaitunRunning then
				return false
			end

			local currentCharacter = LocalPlayer.Character
			local stillSameCharacter = currentCharacter == startCharacter
				and humanoid.Parent ~= nil
				and humanoid.Health > 0
				and root.Parent ~= nil
				and not died

			if not stillSameCharacter then
				print("tween: retry after respawn")
				task.wait(0.1)
			elseif playbackState == Enum.PlaybackState.Completed then
				LogChange("tween_result", "tween: complete")
				return true
			else
				LogChange("tween_result", "tween: cancelled")
				return false
			end
		else
			diedConnection:Disconnect()
			local characterChanged = LocalPlayer.Character ~= startCharacter
			if died or characterChanged or humanoid.Health <= 0 or not root.Parent then
				task.wait(0.1)
			else
				if not ok then
					warn("tween retry failed: " .. tostring(tweenOrError))
				end
				return false
			end
		end
	end
	return false
end

task.spawn(function()
	while true do
		if KaitunRunning then
			pcall(function()
				local char = LocalPlayer.Character
				if char and char.PrimaryPart and char:FindFirstChildOfClass("Humanoid") and char.Humanoid.Health > 0 then
					CommE:FireServer("Dodge", nil, 30, true, workspace:GetServerTimeNow())
				end
			end)
		end
		task.wait(2.5)
	end
end)

task.spawn(function()
	while task.wait(0.5) do
		if KaitunRunning and not SecretQuestActive and not (SecretQuest and SecretQuest.ShouldRun()) then
			for _, v in LocalPlayer.PlayerGui:GetDescendants() do
				if v:IsA("TextLabel") and v.Text:find("Confront the prisoner") then
					local BonusMomentsRemoteFunction = ReplicatedStorage.Remotes.BonusMomentsRemoteFunction
					BonusMomentsRemoteFunction:InvokeServer("Escape from Alcatraz", "Provoke", "Puncher")
					BonusMomentsRemoteFunction:InvokeServer("Escape from Alcatraz", "Provoke", "Digger")
					BonusMomentsRemoteFunction:InvokeServer("Escape from Alcatraz", "Provoke", "Raft")
					local success, controllerModule = pcall(require, ReplicatedStorage.Controllers.BonusMomentsController)
					if success and type(controllerModule) == "table" and rawget(controllerModule, "GetLoadedMoments") then
						local loadedMoments = controllerModule:GetLoadedMoments()
						for momentName, momentInstance in pairs(loadedMoments) do
							if type(momentInstance) == "table" then
								if type(momentInstance.Trove and momentInstance.Trove.Clean) == "function" then
									pcall(function() momentInstance.Trove:Clean() end)
								end
								if type(momentInstance._MainMaid and momentInstance._MainMaid.DoCleaning) == "function" then
									pcall(function() momentInstance._MainMaid:DoCleaning() end)
								end
								if type(momentInstance._Maid and momentInstance._Maid.DoCleaning) == "function" then
									pcall(function() momentInstance._Maid:DoCleaning() end)
								end
							end
							loadedMoments[momentName] = nil
						end
					end
				end
			end
		end
	end
end)

local function TeleportSeabeast(c5)
	local a = Vector3.new(0, c5:FindFirstChild("HumanoidRootPart").Position.Y, 0)
	local ab = Vector3.new(0, workspace.Map["WaterBase-Plane"].Position.Y, 0)
	if (a - ab).Magnitude <= 175 then
		Tween(c5.HumanoidRootPart.CFrame * CFrame.new(0, 300, 50), 280).Completed:Wait()
	else
		Tween(CFrame.new(c5.HumanoidRootPart.Position.X,workspace.Map["WaterBase-Plane"].Position.Y + 200,c5.HumanoidRootPart.Position.Z),280).Completed:Wait()
	end
end

local function CheckPirateBoat()
	for _, v in workspace.Enemies:GetChildren() do
		if table.find({"PirateBasic","PirateBrigade"}, v.Name) and v:FindFirstChild("Health") and v.Health.Value > 0 then
			return v
		end
	end
end

local function CheckSeabeast()
	if not workspace:FindFirstChild("SeaBeasts") then
		return
	end
	for _, v in workspace.SeaBeasts:GetChildren() do
		if v.Name == "SeaBeast1" then
			if v.Health.Value >= 34500 then
				return v
			end
		end
	end
	return false
end

local function CheckBoat()
	for _, v in workspace.Boats:GetChildren() do
		if v:IsA("Model") then
			if v:FindFirstChild("Owner") and tostring(v.Owner.Value) == LocalPlayer.Name and v.Humanoid.Value > 0 and v:FindFirstChild("Engine") then
				if LocalPlayer:DistanceFromCharacter(v.Engine.CFrame.Position) <= 1750 then
					return v
				end
			end
		end
	end
	return false
end

local function GetElite()
	for _, v in {"Diablo", "Deandre", "Urban", "Tyrant of the Skies"} do
		local e = ReplicatedStorage:FindFirstChild(v) or workspace.Enemies:FindFirstChild(v)
		if e and e:FindFirstChild("Humanoid") then
			if e.Humanoid.Health > 0 then
				return e
			end
		end
	end
	return false
end

local r, id
local cachedNetSeed = nil
for _, v in {ReplicatedStorage.Util, ReplicatedStorage.Common, ReplicatedStorage.Remotes, ReplicatedStorage.Assets, ReplicatedStorage.FX} do
	for _, n in v:GetChildren() do
		if n:IsA("RemoteEvent") and n:GetAttribute("Id") then
			r, id = n, n:GetAttribute("Id")
		end
	end
	v.ChildAdded:Connect(function(n)
		if n:IsA("RemoteEvent") and n:GetAttribute("Id") then
			r, id = n, n:GetAttribute("Id")
		end
	end)
end

task.spawn(function()
	while true do
		pcall(function()
			local net = ReplicatedStorage:FindFirstChild("Modules") and ReplicatedStorage.Modules:FindFirstChild("Net")
			local seedFn = net and net:FindFirstChild("seed")
			if seedFn and seedFn:IsA("RemoteFunction") then
				cachedNetSeed = seedFn:InvokeServer()
			end
		end)
		task.wait(2.5)
	end
end)

local AuroraCombat = {
	bring = { active = false, mobName = nil, anchor = nil, cframe = nil, targets = {}, updatedAt = 0 },
	badTargets = setmetatable({}, { __mode = "k" }),
	activeTarget = nil,
	combatActiveUntil = 0,
	lastAttackTick = 0,
	lastSanjiVTick = 0,
}

do
	local zeroVec = Vector3.new(0, 0, 0)
	local holdForce = Vector3.new(math.huge, math.huge, math.huge)
	local collisionCleared = setmetatable({}, { __mode = "k" })

	function AuroraCombat.isEnemyValid(npc, ignoreSkip)
		if not npc or typeof(npc) ~= "Instance" or not npc.Parent then return false end
		if not ignoreSkip then
			local skipUntil = AuroraCombat.badTargets[npc]
			if skipUntil and skipUntil > tick() then
				return false
			end
		end
		if npc:GetAttribute("Die") == true then return false end
		local hum = npc:FindFirstChildOfClass("Humanoid") or npc:FindFirstChild("Humanoid")
		local hrp = npc:FindFirstChild("HumanoidRootPart") or npc.PrimaryPart
		if not hum or not hrp or hum.Health <= 0 then return false end
		local okSt, st = pcall(function() return hum:GetState() end)
		if okSt and st == Enum.HumanoidStateType.Dead then return false end
		local pos = hrp.Position
		if pos.Y <= -400 then return false end
		local torso = npc:FindFirstChild("UpperTorso") or npc:FindFirstChild("Torso")
		local head = npc:FindFirstChild("Head")
		if not torso and not head then return false end
		if torso and torso.Transparency >= 0.99 and (not head or head.Transparency >= 0.99) then
			return false
		end
		if head and head.Transparency >= 0.99 and not torso then
			return false
		end
		return true
	end

	function AuroraCombat.getHitPart(npc, hrp)
		return npc:FindFirstChild("UpperTorso")
			or npc:FindFirstChild("Torso")
			or npc:FindFirstChild("Head")
			or hrp
	end

	local function ensureNoCollide(npc, hrp)
		local checkPart = npc:FindFirstChild("UpperTorso") or npc:FindFirstChild("Torso") or npc:FindFirstChild("Head")
		if collisionCleared[npc] and not hrp.CanCollide and (not checkPart or not checkPart.CanCollide) then
			return
		end
		collisionCleared[npc] = true
		for _, d in ipairs(npc:GetDescendants()) do
			if d:IsA("BasePart") then
				d.CanCollide = false
				if d ~= hrp then
					d.Massless = true
				end
			end
		end
	end

	function AuroraCombat.freezeNpc(npc, targetCF)
		if not npc or not npc.Parent then return end
		local hrp = npc:FindFirstChild("HumanoidRootPart") or npc.PrimaryPart
		local hum = npc:FindFirstChildOfClass("Humanoid")
		if not hrp or not hum or hum.Health <= 0 then return end
		pcall(function()
			hum.WalkSpeed = 0
			hum.JumpPower = 0
			if hum.UseJumpPower == false then
				hum.JumpHeight = 0
			end
			hum.AutoRotate = false
			if hum.Sit then hum.Sit = false end
			if hum.PlatformStand then hum.PlatformStand = false end
			local st = hum:GetState()
			if st == Enum.HumanoidStateType.Ragdoll or st == Enum.HumanoidStateType.FallingDown or st == Enum.HumanoidStateType.GettingUp then
				hum:ChangeState(Enum.HumanoidStateType.Physics)
			end
		end)
		if not isnetworkowner or isnetworkowner(hrp) then
			pcall(function()
				ensureNoCollide(npc, hrp)
				for _, ch in ipairs(hrp:GetChildren()) do
					if (ch:IsA("BodyVelocity") or ch:IsA("BodyForce") or ch:IsA("BodyPosition") or ch:IsA("LinearVelocity") or ch:IsA("AlignPosition") or ch:IsA("VectorForce") or ch:IsA("AngularVelocity")) and ch.Name ~= "AuroraHold" then
						ch:Destroy()
					end
				end
				local hold = hrp:FindFirstChild("AuroraHold")
				if not hold then
					hold = Instance.new("BodyVelocity")
					hold.Name = "AuroraHold"
					hold.MaxForce = holdForce
					hold.P = 12500
					hold.Velocity = zeroVec
					hold.Parent = hrp
				else
					hold.MaxForce = holdForce
					hold.Velocity = zeroVec
				end
				hrp.Velocity = zeroVec
				hrp.RotVelocity = zeroVec
				hrp.AssemblyLinearVelocity = zeroVec
				hrp.AssemblyAngularVelocity = zeroVec
				if targetCF then
					hrp.CFrame = targetCF
				end
			end)
		end
	end

	local lastSimTick = 0
	function AuroraCombat.antiStun()
		if not KaitunRunning then return end
		local liveChar = getLiveChar()
		if not liveChar then return end
		local now = tick()
		if (now - lastSimTick) >= 0.35 then
			lastSimTick = now
			pcall(sethiddenproperty, LocalPlayer, "SimulationRadius", math.huge)
		end
		pcall(function()
			local stunVal = liveChar:FindFirstChild("Stun")
			if stunVal and tonumber(stunVal.Value) and stunVal.Value > 0 then
				stunVal.Value = 0
			end
			local hum = liveChar:FindFirstChildOfClass("Humanoid")
			if hum and hum.Health > 0 then
				if hum.PlatformStand then hum.PlatformStand = false end
				if hum.Sit and not hum.SeatPart then
					hum.Sit = false
				end
				local st = hum:GetState()
				if st == Enum.HumanoidStateType.Ragdoll or st == Enum.HumanoidStateType.FallingDown then
					hum:ChangeState(Enum.HumanoidStateType.GettingUp)
				end
			end
			local hrp = liveChar:FindFirstChild("HumanoidRootPart")
			if hrp then
				for _, bv in ipairs(hrp:GetChildren()) do
					if (bv:IsA("BodyVelocity") or bv:IsA("BodyPosition") or bv:IsA("BodyForce") or bv:IsA("LinearVelocity")) and bv.Name ~= "fixvelo" and bv.Name ~= "BodyVelocity" and bv.Name ~= "FloatForce" then
						bv:Destroy()
					end
				end
			end
		end)
	end

	local function lockBroughtMobs()
		local st = AuroraCombat.bring
		if st.active and st.cframe and (tick() - st.updatedAt) <= 0.65 then
			for _, npc in ipairs(st.targets) do
				if npc and npc.Parent then
					AuroraCombat.freezeNpc(npc, st.cframe)
				end
			end
		elseif st.active then
			st.active = false
			st.targets = {}
			st.anchor = nil
		end
	end

	local regAttackRemote, regHitRemote = nil, nil
	local function getNetRemotes()
		if regAttackRemote and regAttackRemote.Parent and regHitRemote and regHitRemote.Parent then
			return regAttackRemote, regHitRemote
		end
		local mods = ReplicatedStorage:FindFirstChild("Modules")
		local net = mods and mods:FindFirstChild("Net")
		if net then
			regAttackRemote = net:FindFirstChild("RE/RegisterAttack")
			regHitRemote = net:FindFirstChild("RE/RegisterHit")
		end
		return regAttackRemote, regHitRemote
	end

	local function fireNetHit(partsList)
		local regAtk, regHit = getNetRemotes()
		local head = partsList[1][1]:FindFirstChild("Head") or partsList[1][2]
		if regAtk and regHit then
			pcall(function()
				regAtk:FireServer(0)
				regHit:FireServer(head, partsList, {})
			end)
		end
		if r and id and cachedNetSeed then
			pcall(function()
				cloneref(r):FireServer(
					string.gsub("RE/RegisterHit", ".", function(c)
						return string.char(bit32.bxor(string.byte(c), math.floor(workspace:GetServerTimeNow() / 10 % 10) + 1))
					end),
					bit32.bxor(id + 909090, cachedNetSeed * 2),
					head,
					partsList
				)
			end)
		end
	end

	function AuroraCombat.swing(preferTarget)
		if not KaitunRunning then return end
		local now = tick()
		if (now - AuroraCombat.lastAttackTick) < 0.025 then return end

		local char = getLiveChar()
		if not char then return end
		local tool = char:FindFirstChildOfClass("Tool")
		if not tool then return end
		local tt = tostring(tool.ToolTip or "")
		local rn = tostring(tool:GetAttribute("OriginalName") or tool.Name):lower():gsub("[%s_%-]+", "")
		local isCombatTool = (tt == "Melee" or tt == "Sword" or MELEE_ALIAS_SET[rn] == true or rn == "saber" or rn == "yama" or rn == "tushita" or rn == "rengoku" or rn == "curseddualkatana")
		if not isCombatTool then return end

		local parts = {}
		local added = {}
		local function tryPush(v)
			if not v or added[v] or v == char then return end
			if not AuroraCombat.isEnemyValid(v) then return end
			local hrp = v:FindFirstChild("HumanoidRootPart") or v.PrimaryPart
			if hrp and LocalPlayer:DistanceFromCharacter(hrp.Position) <= 55 then
				added[v] = true
				parts[#parts + 1] = { v, AuroraCombat.getHitPart(v, hrp) }
			end
		end

		if preferTarget then
			tryPush(preferTarget)
		end
		for _, v in ipairs(workspace.Enemies:GetChildren()) do
			if #parts >= 8 then break end
			tryPush(v)
		end
		if #parts == 0 then return end

		AuroraCombat.lastAttackTick = now

		local lvObj = tool:FindFirstChild("Level")
		local toolLv = tonumber(lvObj and lvObj.Value) or 0
		if ((tool.Name == "Black Leg" and toolLv >= 150) or (tool.Name == "Death Step" and toolLv >= 400)) and (now - AuroraCombat.lastSanjiVTick) >= 10 then
			local pg = LocalPlayer:FindFirstChild("PlayerGui")
			local pgMain = pg and pg:FindFirstChild("Main")
			local skillsGui = pgMain and pgMain:FindFirstChild("Skills")
			local skillBtn = skillsGui and skillsGui:FindFirstChild(tool.Name)
			if skillBtn and skillBtn:FindFirstChild("V") and skillBtn.V:FindFirstChild("Cooldown") and skillBtn.V.Cooldown.AbsoluteSize.X <= 0 then
				AuroraCombat.lastSanjiVTick = now
				task.spawn(function()
					VirtualInputManager:SendKeyEvent(true, "V", false, game)
					task.wait(0.05)
					VirtualInputManager:SendKeyEvent(false, "V", false, game)
				end)
			end
		end

		fireNetHit(parts)
	end

	function AuroraCombat.hitTarget(target)
		if not KaitunRunning or not target or not target.Parent then return end
		local now = tick()
		if (now - AuroraCombat.lastAttackTick) < 0.03 then return end
		local root = target:FindFirstChild("HumanoidRootPart") or target.PrimaryPart
		if not root then return end
		AuroraCombat.lastAttackTick = now
		local parts = { { target, AuroraCombat.getHitPart(target, root) } }
		for _, v in ipairs(workspace.Enemies:GetChildren()) do
			if #parts >= 8 then break end
			if v ~= target and v.Parent then
				local hum = v:FindFirstChildOfClass("Humanoid")
				local hrp = v:FindFirstChild("HumanoidRootPart") or v.PrimaryPart
				if hum and hum.Health > 0 and hrp and LocalPlayer:DistanceFromCharacter(hrp.Position) <= 55 then
					parts[#parts + 1] = { v, AuroraCombat.getHitPart(v, hrp) }
				end
			end
		end
		fireNetHit(parts)
	end

	RunService.Stepped:Connect(function()
		if not KaitunRunning then return end
		lockBroughtMobs()
	end)

	RunService.Heartbeat:Connect(function()
		if not KaitunRunning then
			AuroraCombat.bring.active = false
			AuroraCombat.combatActiveUntil = 0
			return
		end
		AuroraCombat.antiStun()
		lockBroughtMobs()
		if tick() <= AuroraCombat.combatActiveUntil then
			AuroraCombat.swing(AuroraCombat.activeTarget)
		end
	end)
end

local function Attack(preferTarget)
	if not KaitunRunning then return end
	AuroraCombat.antiStun()
	if AuroraCombat.bring.active then
		AuroraCombat.bring.updatedAt = tick()
	end
	if preferTarget then
		AuroraCombat.activeTarget = preferTarget
	end
	AuroraCombat.combatActiveUntil = tick() + 0.30
	AuroraCombat.swing(preferTarget or AuroraCombat.activeTarget)
end

local function IfTableHaveIndex(k)
	for _ in k do
		return true
	end
end
LastServersDataPulled = 0
CachedServers = {}
local function GetServers()
	if os.time() - LastServersDataPulled < 60 and IfTableHaveIndex(CachedServers) then
		return CachedServers
	end
	local sb = ReplicatedStorage:WaitForChild("__ServerBrowser", 10)
	if not sb then return {} end
	-- junta hasta 100 paginas del navegador, en tandas de 10 a la vez
	local all, fresh = {}, 0
	for first = 1, 96, 5 do
		local pending = 5
		for page = first, first + 4 do
			task.spawn(function()
				local ok, list = pcall(function() return sb:InvokeServer(page) end)
				if ok and type(list) == "table" then
					for id, info in pairs(list) do
						if not all[id] and type(info) == "table" and tonumber(info.Count) then
							all[id] = info
							if not ServerHist.Seen(id) then fresh += 1 end
						end
					end
				end
				pending -= 1
			end)
		end
		local t0 = os.clock()
		while pending > 0 and os.clock() - t0 < 6 do task.wait(0.1) end
		if fresh >= 40 then break end
	end
	if IfTableHaveIndex(all) then
		LastServersDataPulled = os.time()
		CachedServers = all
	end
	return all
end

local function HopLowServer()
	if not KaitunRunning then return end
	local low = {}
	for i, v in GetServers() or {} do
		if v.Count <= 5 and not ServerHist.Seen(i) then low[#low + 1] = i end
	end
	local id = (#low > 0 and low[math.random(#low)]) or ServerHist.Pick()
	if not id then return end
	ServerHist.Add(id)
	return ReplicatedStorage.__ServerBrowser:InvokeServer("teleport", id)
end

local Hop
task.spawn(function()
	while true do
		if KaitunRunning then
			GetServers()
		end
		task.wait(180)
	end
end)

Hop = function(k, W)
	if not KaitunRunning then return end
	local c = {}
	for id, d in GetServers() or {} do
		if not ServerHist.Seen(id) and (not k or d.Count < k) and (not W or d.Region == W) then
			c[#c + 1] = id
		end
	end
	local id = (#c > 0 and c[math.random(#c)]) or ServerHist.Pick()
	if not id then return end
	ServerHist.Add(id)
	ReplicatedStorage:WaitForChild("__ServerBrowser"):InvokeServer("teleport", id)
end

local BringMob = function(mobName, anchorModel)
	local liveChar = getLiveChar()
	if not KaitunRunning or not liveChar or not liveChar.PrimaryPart then
		return nil
	end
	pcall(sethiddenproperty, LocalPlayer, "SimulationRadius", math.huge)
	local myPos = liveChar.PrimaryPart.Position
	local curSt = AuroraCombat.bring

	local anchor = nil
	if anchorModel and typeof(anchorModel) == "Instance" and AuroraCombat.isEnemyValid(anchorModel) then
		local aHrpCheck = anchorModel:FindFirstChild("HumanoidRootPart") or anchorModel.PrimaryPart
		if aHrpCheck and (aHrpCheck.Position - myPos).Magnitude <= 220 then
			anchor = anchorModel
		end
	end
	if not anchor then
		local bestDist = 220
		for _, x in ipairs(workspace.Enemies:GetChildren()) do
			if (not mobName or x.Name == mobName) and AuroraCombat.isEnemyValid(x) then
				local hrp = x:FindFirstChild("HumanoidRootPart") or x.PrimaryPart
				if hrp then
					local d = (hrp.Position - myPos).Magnitude
					if d < bestDist then
						bestDist = d
						anchor = x
					end
				end
			end
		end
	end
	if not anchor then
		curSt.active = false
		return nil
	end

	local aHrp = anchor:FindFirstChild("HumanoidRootPart") or anchor.PrimaryPart
	if not aHrp then return nil end

	local targetMobName = mobName or anchor.Name
	local keepFixed = false
	if curSt.active and curSt.cframe and curSt.mobName == targetMobName then
		local oldPos = curSt.cframe.Position
		if (oldPos - myPos).Magnitude <= 65 then
			if (aHrp.Position - oldPos).Magnitude <= 190 then
				keepFixed = true
			else
				for _, tMob in ipairs(curSt.targets) do
					if AuroraCombat.isEnemyValid(tMob) then
						local tHrp = tMob:FindFirstChild("HumanoidRootPart") or tMob.PrimaryPart
						if tHrp and (tHrp.Position - oldPos).Magnitude <= 50 then
							keepFixed = true
							break
						end
					end
				end
			end
		end
	end

	local lockedCF = keepFixed and curSt.cframe or CFrame.new(aHrp.Position)
	local aPos = lockedCF.Position
	local isBoss = tostring(anchor.Name):find("Boss") ~= nil or anchor:GetAttribute("IsBoss") == true
	local candidates = {}
	if isBoss then
		candidates[1] = { model = anchor, dist = 0, owned = (not isnetworkowner or isnetworkowner(aHrp)) and 0 or 1 }
	else
		for _, x in ipairs(workspace.Enemies:GetChildren()) do
			if (not mobName or x.Name == mobName) and AuroraCombat.isEnemyValid(x) then
				local hrp = x:FindFirstChild("HumanoidRootPart") or x.PrimaryPart
				if hrp then
					local dAnchor = (hrp.Position - aPos).Magnitude
					local dPlayer = (hrp.Position - myPos).Magnitude
					if dAnchor <= 185 and dPlayer <= 220 then
						local ownRank = (not isnetworkowner or isnetworkowner(hrp)) and 0 or 1
						candidates[#candidates + 1] = { model = x, dist = dAnchor, owned = ownRank }
					end
				end
			end
		end
		table.sort(candidates, function(a, b)
			if a.owned ~= b.owned then return a.owned < b.owned end
			return a.dist < b.dist
		end)
	end

	local lockedList = {}
	for i = 1, math.min(8, #candidates) do
		local m = candidates[i].model
		lockedList[i] = m
		AuroraCombat.freezeNpc(m, lockedCF)
	end
	curSt.active = true
	curSt.mobName = targetMobName
	curSt.anchor = anchor
	curSt.cframe = lockedCF
	curSt.targets = lockedList
	curSt.updatedAt = tick()
	return aPos
end

local function WaitUntilNoBusy()
	pcall(function()
		task.wait(0.1)
		if Character.Busy.Value then
			repeat
				task.wait(0.1)
			until not Character.Busy.Value or not KaitunRunning
		end
	end)
end

local function AutoSkill()
	if not KaitunRunning then return end
	for _, v in LocalPlayer.Backpack:GetChildren() do
		if v.ToolTip == "Melee" or v.ToolTip == "Sword" or v.ToolTip == "Blox Fruit" or v.ToolTip == "Gun" then
			Character.Humanoid:EquipTool(v)
			VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.Z, false, game)
			VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.Z, false, game)
			WaitUntilNoBusy()
			VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.X, false, game)
			VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.X, false, game)
			WaitUntilNoBusy()
			VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.C, false, game)
			VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.C, false, game)
			break
		end
	end
end

local function Seabeast()
	if not KaitunRunning then return end
	if not CheckSeabeast() and not CheckPirateBoat() then
		if not CheckBoat() then
			if (Vector3.new(-12.7291985, 10.3120461, 2955.1543) - Character.HumanoidRootPart.Position).Magnitude > 8 then
				Tween(CFrame.new(-12.7291985, 10.3120461, 2955.1543), 280).Completed:Wait()
				CommF_:InvokeServer("BuyBoat", "PirateBrigade")
			else
				CommF_:InvokeServer("BuyBoat", "PirateBrigade")
			end
		else
			if (CheckBoat().VehicleSeat.Position - Vector3.new(28.4108, 1.2327, 3679.99)).Magnitude > 50 then
				CheckBoat().VehicleSeat.CFrame = CFrame.new(28.4108 + 20, 1.2327 + 10, 3679.99 + 20)
			else
				if not Character.Humanoid.Sit then
					if (CheckBoat().VehicleSeat.Position - Character.HumanoidRootPart.Position).Magnitude > 50 then
						Tween(CheckBoat().VehicleSeat.CFrame, 280).Completed:Wait()
					else
						Character.HumanoidRootPart.CFrame = CheckBoat().VehicleSeat.CFrame
					end
				end
			end
		end
	elseif CheckPirateBoat() then
		local v = CheckPirateBoat()
		repeat
			task.wait()
			Tween(v.Engine.CFrame * CFrame.new(0, -20, 0), 250).Completed:Wait()
			AutoSkill()
		until not KaitunRunning or not v or not v.Parent or v.Health.Value <= 0 or not CheckPirateBoat()
	elseif CheckSeabeast() then
		local v = CheckSeabeast()
		repeat
			task.wait()
			TeleportSeabeast(v)
			AutoSkill()
		until not KaitunRunning or not v or not v.Parent or v.Health.Value <= 0 or not CheckSeabeast()
	end
end

function AuroraCombat.engage(v, opts)
	opts = opts or {}
	if not AuroraCombat.isEnemyValid(v) then return end
	local hum = v:FindFirstChildOfClass("Humanoid") or v:FindFirstChild("Humanoid")
	if not hum then return end
	local lastHp = hum.Health
	local lastDmgTick = tick()
	local startFight = tick()
	local timeout = opts.timeout or 90
	local hoverY = opts.hoverHeight or 14
	local allowBring = (opts.bring ~= false)
	repeat
		task.wait()
		if not KaitunRunning or not AuroraCombat.isEnemyValid(v, true) then
			break
		end
		local liveChar = getLiveChar()
		local myHum = liveChar and liveChar:FindFirstChildOfClass("Humanoid")
		if not liveChar or not myHum or myHum.Health <= 0 then
			break
		end
		if opts.onStep and opts.onStep() == false then
			break
		end
		local vHrp = v:FindFirstChild("HumanoidRootPart") or v.PrimaryPart
		if not vHrp then break end
		local vPos = vHrp.Position
		if opts.onApproach and opts.onApproach(vPos) == false then
			break
		end
		local dist = LocalPlayer:DistanceFromCharacter(vPos)
		if dist <= 45 then
			if tw then pcall(function() tw:Cancel() end) tw = nil end
			local lockPos = allowBring and (BringMob(v.Name, v) or vPos) or vPos
			local myHrp = liveChar:FindFirstChild("HumanoidRootPart") or liveChar.PrimaryPart
			if myHrp then
				myHrp.CFrame = CFrame.new(lockPos + Vector3.new(0, hoverY, 0))
			end
			EquipWeapon()
			Attack(v)
			if hum.Health < lastHp then
				lastHp = hum.Health
				lastDmgTick = tick()
			elseif (tick() - lastDmgTick) >= 5.5 then
				AuroraCombat.badTargets[v] = tick() + 6
				break
			end
		else
			Tween(vPos + Vector3.new(0, hoverY, 0), 350)
			lastDmgTick = tick()
		end
	until (tick() - startFight) >= timeout
	AuroraCombat.bring.active = false
	AuroraCombat.combatActiveUntil = 0
end

local function KillMonster(_v)
	if not KaitunRunning then return end
	LogChange("combat_target", "combat: defeating " .. string.lower(tostring(_v)))
	SetStatus("combat | defeating " .. string.lower(tostring(_v)))
	while not (Character and Character:FindFirstChildOfClass("Humanoid")) do
		if not KaitunRunning then return end
		task.wait()
	end
	if Character.Humanoid.Health > 0 then
		for _, v2 in {workspace.Enemies, ReplicatedStorage} do
			for _, v in v2:GetChildren() do
				if v.Name:find(_v) and AuroraCombat.isEnemyValid(v) then
					AuroraCombat.engage(v)
					break
				end
			end
		end
	end
end

local lastTakeQuest = 0
local QuestController, GetQuest, GetQuestData, GetQuestPosition

GetQuestPosition = function(targetQuestName)
	local qName = targetQuestName or (GetQuest() and GetQuest().NameQuest)
	if not qName then return nil end
	local nearestPos = nil
	local shortestdist = math.huge
	for _, v in require(ReplicatedStorage.GuideModule).Data.NPCList do
		if typeof(v) == "table" and v.Position then
			for _, x in v do
				if x == qName then
					local distance = LocalPlayer:DistanceFromCharacter(v.Position)
					if distance < shortestdist then
						shortestdist = distance
						nearestPos = v.Position
					end
				end
			end
		end
	end
	return nearestPos
end

local function TakeQuest()
	if not KaitunRunning then return end
	local q = GetQuest()
	if not q or not q.NameQuest or not q.ID then return end
	local hasActive = GetQuestData()
	if hasActive and QuestController:MatchesQuest(q.NameQuest) then
		return
	end
	if (tick() - lastTakeQuest) < 0.4 then
		return
	end
	lastTakeQuest = tick()
	local questPos = GetQuestPosition(q.NameQuest)
	if not questPos then
		Hop()
		return
	end
	if hasActive and not QuestController:MatchesQuest(q.NameQuest) then
		pcall(function() CommF_:InvokeServer("AbandonQuest") end)
		QuestController:Reset()
		task.wait(0.15)
	end
	AuroraCombat.bring.active = false
	AuroraCombat.combatActiveUntil = 0
	if TweenWithRespawnRetry(questPos, 350) then
		task.wait(0.2)
		if LocalPlayer:DistanceFromCharacter(questPos) <= 18 then
			SetStatus("farm | " .. string.lower(tostring(q.NameMonster or "target")))
			QuestController.LastStartTick = tick()
			QuestController.LastAcceptedQuestName = tostring(q.NameQuest or "")
			pcall(function()
				CommF_:InvokeServer("StartQuest", q.NameQuest, q.ID)
			end)
			local waitUntil = tick() + 0.75
			while KaitunRunning and tick() < waitUntil do
				local qg = QuestController.getQuestGui()
				if qg and qg.Visible then
					QuestController.SawGuiVisible = true
				end
				if QuestController.CurrentQuest ~= "" or (qg and qg.Visible) then
					break
				end
				task.wait(0.05)
			end
			QuestController:SyncFromGame()
			local qg = QuestController.getQuestGui()
			if qg and qg.Visible then
				QuestController.SawGuiVisible = true
				if QuestController.CurrentQuest == "" then
					QuestController.CurrentQuest = tostring(q.NameMonster or "")
					QuestController.CurrentQuestName = tostring(q.NameQuest or "")
				end
			end
		end
	end
	lastTakeQuest = tick()
end

local MobsCakePrince = {
	"Cookie Crafter",
	"Cake Guard",
	"Baking Staff",
	"Head Baker",
}
local CakePrinceBosses = {
	"Dough King",
	"Cake Prince",
}
local function GetCakePrince()
	for _, v in {workspace.Enemies, ReplicatedStorage} do
		for _, v2 in v:GetChildren() do
			if table.find(CakePrinceBosses, v2.Name) and v2:FindFirstChild("Humanoid") and v2:FindFirstChild("HumanoidRootPart") and v2.Humanoid.Health > 0 then
				return v2
			end
		end
	end
end

QuestController = {
	CurrentQuest = "",
	CurrentQuestName = "",
	LastAcceptedQuestName = "",
	LastStartTick = 0,
	SawGuiVisible = false,
	CachedQuestData = require(ReplicatedStorage.Quests),
	QuestConnection = nil,
	HookedGuis = setmetatable({}, { __mode = "k" }),
}
QuestController.getQuestGui = function()
	local pg = LocalPlayer and LocalPlayer:FindFirstChild("PlayerGui")
	local pgMain = pg and pg:FindFirstChild("Main")
	local qGui = pgMain and pgMain:FindFirstChild("Quest")
	if qGui then
		if qGui.Visible and QuestController.CurrentQuest ~= "" then
			QuestController.SawGuiVisible = true
		end
		if not QuestController.HookedGuis[qGui] then
			QuestController.HookedGuis[qGui] = true
			pcall(function()
				qGui:GetPropertyChangedSignal("Visible"):Connect(function()
					if qGui.Visible then
						QuestController.SawGuiVisible = true
					elseif QuestController.SawGuiVisible then
						QuestController.LastStartTick = 0
						lastTakeQuest = 0
						QuestController:Reset()
					end
				end)
			end)
		end
	end
	return qGui
end
QuestController.MatchesQuest = function(self, targetQuestName)
	if not targetQuestName or targetQuestName == "" then return true end
	if self.CurrentQuestName == targetQuestName or self.LastAcceptedQuestName == targetQuestName then
		return true
	end
	if self.CurrentQuest ~= "" and type(self.CachedQuestData) == "table" then
		local grp = self.CachedQuestData[targetQuestName]
		if type(grp) == "table" then
			for _, ct in pairs(grp) do
				if type(ct) == "table" and type(ct.Task) == "table" and ct.Task[self.CurrentQuest] ~= nil then
					return true
				end
			end
		end
	end
	return false
end
QuestController.Set = function(self, data)
	local picked = nil
	if type(data) == "table" and type(data.Progress) == "table" then
		for i, _ in pairs(data.Progress) do
			picked = tostring(i)
			break
		end
	end
	if not picked or picked == "" then
		self:Reset()
		return
	end
	self.CurrentQuest = picked
	self.CurrentQuestName = tostring(data.InternalQuestName or self.LastAcceptedQuestName or "")
	self.LastStartTick = tick()
	local qGui = self.getQuestGui()
	self.SawGuiVisible = (qGui ~= nil and qGui.Visible == true)
end
QuestController.Reset = function(self)
	self.CurrentQuest = ""
	self.CurrentQuestName = ""
	self.LastAcceptedQuestName = ""
	self.SawGuiVisible = false
end

QuestController.SyncFromGame = function(self)
	local qGui = self.getQuestGui()
	if qGui and qGui.Visible then
		self.SawGuiVisible = true
	elseif qGui and not qGui.Visible and self.SawGuiVisible then
		self:Reset()
		return false
	end
	if self.CurrentQuest ~= "" then return true end
	if qGui and not qGui.Visible then
		return false
	end
	local matchedMob, matchedQuest = nil, nil
	pcall(function()
		local gm = require(ReplicatedStorage.GuideModule).Data
		if gm and gm.QuestData and gm.QuestData.Task then
			for mobK, cnt in pairs(gm.QuestData.Task) do
				if type(mobK) == "string" and (tonumber(cnt) or 0) > 0 then
					matchedMob = mobK
					break
				end
			end
		end
	end)
	pcall(function()
		if qGui and qGui.Visible then
			local container = qGui:FindFirstChild("Container")
			local qTitleWrap = container and container:FindFirstChild("QuestTitle")
			local qt = qTitleWrap and qTitleWrap:FindFirstChild("Title")
			local titleText = qt and tostring(qt.Text or "") or ""
			if titleText ~= "" then
				local okQ, q = pcall(function() return GetQuest and GetQuest() end)
				if not okQ then q = nil end
				local lowerTitle = titleText:lower()
				if q and q.NameMonster and lowerTitle:find(tostring(q.NameMonster):lower(), 1, true) then
					matchedMob = q.NameMonster
					matchedQuest = q.NameQuest
				elseif type(self.CachedQuestData) == "table" then
					for rnq, group in pairs(self.CachedQuestData) do
						if type(group) == "table" then
							for _, ct in pairs(group) do
								if type(ct) == "table" and type(ct.Task) == "table" then
									for mName, _ in pairs(ct.Task) do
										local ms = tostring(mName)
										if lowerTitle:find(ms:lower(), 1, true) then
											matchedMob = ms
											matchedQuest = rnq
											break
										end
									end
								end
								if matchedMob then break end
							end
						end
						if matchedMob then break end
					end
				end
				if not matchedMob and q and q.NameMonster then
					matchedMob = q.NameMonster
					matchedQuest = q.NameQuest
				end
			end
		end
	end)
	if matchedMob and matchedMob ~= "" then
		self.CurrentQuest = matchedMob
		if matchedQuest and matchedQuest ~= "" then
			self.CurrentQuestName = matchedQuest
		end
		return true
	end
	return false
end

QuestController.QuestConnection = ReplicatedStorage.Remotes.QuestUpdate.OnClientEvent:Connect(function(a2, a3)
	if a2 and typeof(a2) == "table" then
		QuestController:Set(a2)
		return
	end
	QuestController.LastStartTick = 0
	lastTakeQuest = 0
	QuestController:Reset()
end)

GetQuestData = function()
	local qGui = QuestController.getQuestGui()
	if qGui and qGui.Visible then
		QuestController.SawGuiVisible = true
	elseif qGui and not qGui.Visible and QuestController.SawGuiVisible then
		QuestController:Reset()
		return false
	end
	if QuestController.CurrentQuest == "" then
		QuestController:SyncFromGame()
	end
	return QuestController.CurrentQuest ~= ""
end

local function GetLastQuest()
	local data = require(ReplicatedStorage.GuideModule).Data
	if data and data.QuestData and data.QuestData.Task then
		for i, _ in data.QuestData.Task do
			return i
		end
	end
end

local function GetBestQuest()
	local bestLevelReq = -1
	local bestRnq, bestTaskName, bestRidq = nil, nil, nil
	for rnq, v in QuestController.CachedQuestData do
		if table.find({ "BartiloQuest", "Trainees", "MarineQuest", "CitizenQuest", }, tostring(rnq)) then
			continue
		end
		for ridq, ct in v do
			if ct.LevelReq < 0 or LocalPlayer.Data.Level.Value < ct.LevelReq then
				continue
			end
			for O, taskValue in ct.Task do
				if taskValue > 1 and ct.LevelReq > bestLevelReq then
					bestLevelReq = ct.LevelReq
					bestRnq = rnq
					bestTaskName = tostring(O)
					bestRidq = ridq
				end
			end
		end
	end
	if not bestRnq then
		return
	end
	return bestLevelReq, bestRnq, bestTaskName, bestRidq
end

GetQuest = function()
	local Level = LocalPlayer.Data.Level.Value
	local msn, nq, idq
	local min = 0
	if Level >= 275 and Level < 300 then
		nq, msn, idq = "ColosseumQuest", "Togga Warrior", 1
	elseif Level >= 1450 and World.Sea2() then
		nq, msn, idq = "ForgottenQuest", "Water Fighter", 2
	elseif Level >= 700 and World.Sea1() then
		nq, msn, idq = "FountainQuest", "Galley Captain", 2
	else
		min, nq, msn, idq = GetBestQuest()
	end
	local q = {}
	if Level >= 10 and not GetQuestData() and GetLastQuest() == msn then
		for rnq, v in QuestController.CachedQuestData do
			for _, N in v do
				for x, _ in N.Task do
					if tostring(x) == msn then
						for iq, v2 in v do
							for n, ct in v2.Task do
								if n ~= msn and ct > 1 then
									q.NameMonster = v2.LevelReq <= Level and tostring(n) or msn
									q.NameQuest = v2.LevelReq <= Level and rnq or nq
									q.ID = v2.LevelReq <= Level and iq or idq
									return q
								end
							end
						end
					end
				end
			end
		end
	end
	q.NameMonster = msn
	q.NameQuest = nq
	q.ID = idq
	return q
end

local function TakeQuestCake(b)
	if not KaitunRunning then return end
	if not GetQuestData() then
		local r = require(ReplicatedStorage.Quests)
		local t = { r.CakeQuest1, r.CakeQuest2 }
		local qn, id, lvrq
		for c, v in t do
			if typeof(v) == "table" then
				for i, v2 in v do
					if v2.Name == b then
						id = i
						qn = "CakeQuest" .. c
						lvrq = v2.LevelReq
					end
				end
			end
		end
		local p
		for _, v in require(ReplicatedStorage.GuideModule).Data.NPCList do
			if typeof(v) == "table" then
				for _, x in v do
					if x == qn then
						if LocalPlayer.Data.Level.Value >= lvrq then
							p = v.Position
						else
							return
						end
					end
				end
			end
		end
		if p and TweenWithRespawnRetry(p, 350) and LocalPlayer:DistanceFromCharacter(p) < 5 then
			task.wait(1)
			CommF_:InvokeServer("StartQuest", tostring(qn), id)
			task.wait(0.5)
		end
	end
end

local function TakeQuestBone(b)
	if not KaitunRunning then return end
	if not GetQuestData() then
		local r = require(ReplicatedStorage.Quests)
		local t = { r.HauntedQuest1, r.HauntedQuest2 }
		local qn, id, lvrq
		for c, v in t do
			if typeof(v) == "table" then
				for i, v2 in v do
					if v2.Name == b then
						id = i
						qn = "HauntedQuest" .. c
						lvrq = v2.LevelReq
					end
				end
			end
		end
		local p
		for _, v in require(ReplicatedStorage.GuideModule).Data.NPCList do
			if typeof(v) == "table" then
				for _, x in v do
					if x == qn then
						if LocalPlayer.Data.Level.Value >= lvrq then
							p = v.Position
						else
							return
						end
					end
				end
			end
		end
		if p and TweenWithRespawnRetry(p, 350) and LocalPlayer:DistanceFromCharacter(p) < 5 then
			task.wait(1)
			CommF_:InvokeServer("StartQuest", tostring(qn), id)
			task.wait(0.5)
		end
	end
end

local function GetMonsterName()
	if QuestController.CurrentQuest == "" then
		QuestController:SyncFromGame()
	end
	local _v = {}
	for _, v in workspace.Enemies:GetChildren() do
		local h = v:FindFirstChildOfClass("Humanoid")
		if not table.find(_v, v.Name) and v:IsA("Model") and v.Name ~= "PirateBasic" and not v.Name:find("Brigade") and not v.Name:find("FishBoat") and h and h.Health > 0 and (v:FindFirstChild("HumanoidRootPart") or v.PrimaryPart) then
			table.insert(_v, v.Name)
		end
	end
	for _, v in _v do
		local name = v:gsub(" %pLv%. ?%d+%p", "")
		if QuestController.CurrentQuest == name then
			return name
		end
	end
	return false
end

local function LoadItem(v, t)
	CommF_:InvokeServer("LoadItem", v, { t })
end

local function GetMaterial(name)
	if ServerMaterialCache[name] and ServerMaterialCache[name] > 0 then
		return ServerMaterialCache[name]
	end
	local ok, val = pcall(function()
		if not IRS or not KEYS or not MATCH then return 0 end
		local data = IRS:GetItems(KEYS.QUANTITY)
		for _, v in data do
			local m = MATCH(v.ItemId)
			local item = (m and m._ok) or m
			if item and item.Display and item.Display.Category == "Material" and (item.Index.StorageKey == name or item.Display.Name == name) then
				return tonumber(v.Value) or 0
			end
		end
		return 0
	end)
	return ok and val or 0
end

local function BringSG(v)
	if not KaitunRunning then return end
	while not (Character and Character.PrimaryPart) do
		if not KaitunRunning then return end
		task.wait()
	end
	local targets = {}
	for _, x in workspace.Enemies:GetChildren() do
		if x:FindFirstChild("HumanoidRootPart") and x:FindFirstChild("Humanoid") and x.Humanoid.Health > 0 and (not v or x.Name == v) then
			targets[#targets + 1] = x
			if #targets == 6 then
				break
			end
		end
	end
	if #targets == 0 then
		return
	end
	local t = targets[1].HumanoidRootPart.CFrame
	for _, x in targets do
		sethiddenproperty(x.HumanoidRootPart, "NetworkOwnershipRule", Enum.NetworkOwnership.Manual)
		x.HumanoidRootPart.CFrame = t
	end
end

local function GetSG()
	if not KaitunRunning then return end
	local check = CommF_:InvokeServer("GuitarPuzzleProgress", "Check")
	if not check then
		if Lighting.Sky.MoonTextureId == "http://www.roblox.com/asset/?id=9709149431" and (Lighting.ClockTime > 16 or Lighting.ClockTime < 5) then
			SetStatus("soul guitar | gravestone ritual")
			if LocalPlayer:DistanceFromCharacter(Vector3.new(-8654, 140, 6167)) > 50 then
				Tween(CFrame.new(-8654, 140, 6167), 350).Completed:Wait()
			end
			CommF_:InvokeServer("gravestoneEvent", 2)
			CommF_:InvokeServer("gravestoneEvent", 2, true)
		else
			SetStatus("soul guitar | waiting for full moon")
		end
	elseif check.Swamp == false then
		SetStatus("soul guitar | clearing living zombies")
		if (function() local b = 0 for _, v in workspace.Enemies:GetChildren() do if v.Name == "Living Zombie" and v.Humanoid and v.Humanoid.Health > 0 then
						b = b + 1
					end
				end
				return b
			end)() == 6
		then
			repeat
				for _, v in workspace.Enemies:GetChildren() do
					if v.Name == "Living Zombie" and v.Humanoid and v.Humanoid.Health > 0 then
						repeat
							task.wait()
							if not KaitunRunning or not v or not v.PrimaryPart or not v:FindFirstChild("Humanoid") or v.Humanoid.Health <= 0 then
								break
							end
							Tween(v.PrimaryPart.CFrame * CFrame.new(0, 15, 10), 350)
							if LocalPlayer:DistanceFromCharacter(v.PrimaryPart.CFrame.Position) <= 220 then
								Tween(v.PrimaryPart.CFrame * CFrame.new(0, 15, 10), math.huge)
								if LocalPlayer:DistanceFromCharacter(v.PrimaryPart.CFrame.Position) <= 40 then
									BringSG(v.Name)
									EquipWeapon()
									Attack()
								end
							end
						until not KaitunRunning or not v or not v.PrimaryPart or not v:FindFirstChild("Humanoid") or v.Humanoid.Health <= 0
					end
				end
			until not KaitunRunning
				or CommF_:InvokeServer("GuitarPuzzleProgress", "Check").Swamp
				or (function()
						local b = 0
						for _, v in workspace.Enemies:GetChildren() do
							if v.Name == "Living Zombie" and v.PrimaryPart and v:FindFirstChild("Humanoid") and v.Humanoid.Health > 0 then
								b = b + 1
							end
						end
						return b
					end)() == 0
		end
	elseif check.Gravestones == false then
		SetStatus("soul guitar | solving gravestones")
		CommF_:InvokeServer("GuitarPuzzleProgress", "Gravestones")
	elseif check.Ghost == false then
		SetStatus("soul guitar | ghost trial")
		CommF_:InvokeServer("GuitarPuzzleProgress", "Ghost")
	elseif check.Trophies == false then
		SetStatus("soul guitar | trophy puzzle")
		CommF_:InvokeServer("GuitarPuzzleProgress", "Trophies")
	elseif check.Pipes == false then
		SetStatus("soul guitar | pipe puzzle")
		CommF_:InvokeServer("GuitarPuzzleProgress", "Pipes")
	elseif check.CraftedOnce == false then
		if LocalPlayer.Data.Fragments.Value >= 5000 and GetMaterial("Bones") >= 500 and GetMaterial("Ectoplasm") >= 250 then
			SetStatus("soul guitar | crafting weapon")
			CommF_:InvokeServer("soulGuitarBuy")
		else
			SetStatus("soul guitar | farming materials")
		end
	end
end

local CheckMonster

local function UnlockSecondSea()
	if not KaitunRunning then return end
	local travel = CommF_:InvokeServer("TravelDressrosa")
	if travel:find("Cannot") then
		local data = CommF_:InvokeServer("DressrosaQuestProgress")
		if not data.UsedKey then
			if not data.TalkedDetective then
				SetStatus("sea 2 | talking to detective")
				CommF_:InvokeServer("DressrosaQuestProgress", "Detective")
			elseif LocalPlayer.Backpack:FindFirstChild("Key") then
				Character.Humanoid:EquipTool(LocalPlayer.Backpack["Key"])
			end
			CommF_:InvokeServer("DressrosaQuestProgress", "UseKey")
		elseif not data.KilledIceBoss then
			SetStatus("sea 2 | defeating ice admiral")
			if CheckMonster("Ice Admiral") then
				KillMonster("Ice Admiral")
			else
				Tween(CFrame.new(1328, 43, -1346), 300)
			end
		else
			CommF_:InvokeServer("TravelDressrosa")
		end
	end
end

local function GetFruitValue(_v)
	local data = IRS:GetItems(KEYS.QUANTITY)
	for _, v in data do
		local item = MATCH(v.ItemId)._ok
		if item.Display.Category == "Blox Fruit" and item.Quality.MoneyPrice >= _v then
			return item.Index.StorageKey
		end
	end
	return nil
end

local function GetFruitId(g)
	local ok = string.match(g, "((%u)[^%-]+)$")
	return ok .. "Fruit"
end

local zQuestProRemote = ReplicatedStorage.Remotes:FindFirstChild("RefreshZQuestPro")
if World.Sea2() and zQuestProRemote then
	zQuestProRemote.OnClientEvent:Connect(function(a)
		if a == "promptDialogue" then
			HopLowServer()
		end
	end)
end

local GetFruits

local function UnlockThirdSea()
	if not KaitunRunning then return end
	local check = CommF_:InvokeServer("ZQuestProgress", "Check")
	if CommF_:InvokeServer("GetUnlockables").FlamingoAccess then
		if check == 0 then
			SetStatus("sea 3 | defeating rip indra")
			CommF_:InvokeServer("TravelZou")
			if LocalPlayer:DistanceFromCharacter(Vector3.new(0, 0, 0)) < 20000 then
				CommF_:InvokeServer("ZQuestProgress", "Begin")
			end
			if CheckMonster("rip_indra") then
				KillMonster("rip_indra")
			else
				LocalPlayer:Kick("Rejoin to fix blox kid")
			end
		elseif check == 1 then
			SetStatus("sea 3 | entering third sea")
			CommF_:InvokeServer("TravelZou")
		else
			if CheckMonster("Don Swan") then
				SetStatus("sea 3 | defeating don swan")
				KillMonster("Don Swan")
				SWAN_KILLED = true
				CommF_:InvokeServer("ZQuestProgress", "Begin")
			else
				if LocalPlayer:DistanceFromCharacter(Vector3.new(2288, 15, 863)) > 15 then
					Tween(CFrame.new(2288, 15, 863), 350).Completed:Wait()
					return true
				end
			end
		end
	else
		SetStatus("sea 3 | unlocking trevor access")
		local talk = CommF_:InvokeServer("TalkTrevor", "1")
		if talk then
			if talk == 1 or talk ~= 2 then
				local df = GetFruitValue(1000000)
				if df then
					if talk == 1 then
						CommF_:InvokeServer("TalkTrevor", "2")
						task.wait(0.75)
					end
					PAUSE_AUTO_STORE = true
					CommF_:InvokeServer("LoadFruit", df)
					EquipTool(GetFruitId(df))
					CommF_:InvokeServer("TalkTrevor", "1")
					CommF_:InvokeServer("TalkTrevor", "2")
					CommF_:InvokeServer("TalkTrevor", "3")
					PAUSE_AUTO_STORE = false
				else
					local df = GetFruits()
					if df then
						pcall(function()
							Tween(df:GetPivot(), 350).Completed:Wait()
						end)
					end
					Hop()
					task.wait(5)
				end
			end
		end
	end
end

GetFruits = function()
	for _, v in workspace:GetChildren() do
		if string.find(v.Name, "Fruit") and (v:IsA("Tool") or v:IsA("Model")) and (v.Name ~= "Fruit ") then
			return v
		end
	end
	return nil
end

task.spawn(function()
	while true do
		if KaitunRunning and not PAUSE_AUTO_STORE then
			pcall(function()
				local gg = {}
				for _, _v in {LocalPlayer.Backpack, LocalPlayer.Character} do
					if _v then
						for _, v in _v:GetChildren() do
							if v.Name:find("Fruit") and v:IsA("Tool") then
								local ori = v:GetAttribute("OriginalName") or v.Name
								if not CheckItem(v.Name) and not CheckItem(ori) then
									table.insert(gg, { tool = v, ori = ori })
								end
							end
						end
					end
				end
				if #gg > 0 then
					local sf = {}
					local inv = CommF_:InvokeServer("getInventoryFruits")
					if type(inv) == "table" then
						for _, _v in inv do
							if type(_v) == "table" and _v.Name then
								sf[_v.Name] = true
							end
						end
					end
					for _, v in gg do
						if not sf[v.ori] then
							CommF_:InvokeServer("StoreFruit", v.ori, v.tool)
							sf[v.ori] = true
						end
					end
				end
			end)
			CommF_:InvokeServer("Cousin", "DLCBoxData")
		end
		task.wait(1)
	end
end)

local materialMon, materialPos
local function GetMaterialMon(material)
	if not Character or not Character.PrimaryPart then
		return
	end
	if World.Sea1() then
		if material == "Angel Wings" then
			materialMon = { "Shanda", "Royal Squad", "Royal Soldier", "Wysper", "Thunder God" }
			materialPos = CFrame.new(-4698, 845, -1912)
		elseif material == "Leather + Scrap Metal" then
			materialMon = { "Brute", "Pirate" }
			materialPos = CFrame.new(-1145, 15, 4350)
		elseif material == "Magma Ore" then
			materialMon = { "Military Soldier", "Military Spy", "Magma Admiral" }
			materialPos = CFrame.new(-5815, 84, 8820)
		elseif material == "Fish Tail" then
			materialMon = { "Fishman Warrior", "Fishman Commando", "Fishman Lord" }
			materialPos = CFrame.new(61123, 19, 1569)
		end
	elseif World.Sea2() then
		if material == "Leather + Scrap Metal" then
			materialMon = { "Marine Captain" }
			materialPos = CFrame.new(-2010.5059814453125, 73.00115966796875, -3326.620849609375)
		elseif material == "Magma Ore" then
			materialMon = { "Magma Ninja", "Lava Pirate" }
			materialPos = CFrame.new(-5428, 78, -5959)
		elseif material == "Ectoplasm" then
			materialMon = { "Ship Deckhand", "Ship Engineer", "Ship Steward", "Ship Officer" }
			materialPos = CFrame.new(911.35827636719, 125.95812988281, 33159.5390625)
		elseif material == "Mystic Droplet" then
			materialMon = { "Water Fighter" }
			materialPos = CFrame.new(-3385, 239, -10542)
		elseif material == "Radioactive Material" then
			materialMon = { "Factory Staff" }
			materialPos = CFrame.new(295, 73, -56)
		elseif material == "Vampire Fang" then
			materialMon = { "Vampire" }
			materialPos = CFrame.new(-6033, 7, -1317)
		end
	elseif World.Sea3() then
		if material == "Leather + Scrap Metal" then
			materialMon = { "Jungle Pirate", "Forest Pirate" }
			materialPos = CFrame.new(-11975.78515625, 331.7734069824219, -10620.0302734375)
		elseif material == "Fish Tail" then
			materialMon = { "Fishman Raider", "Fishman Captain" }
			materialPos = CFrame.new(-10993, 332, -8940)
		elseif material == "Conjured Cocoa" then
			materialMon = { "Chocolate Bar Battler", "Cocoa Warrior" }
			materialPos = CFrame.new(620, 78, -12581.369140625)
		elseif material == "Dragon Scale" then
			materialMon = { "Dragon Crew Warrior", "Dragon Crew Archer" }
			materialPos = CFrame.new(6594, 383, 139)
		elseif material == "Gunpowder" then
			materialMon = { "Pistol Billionaire" }
			materialPos = CFrame.new(-469, 74, 5904)
		elseif material == "Mini Tusk" then
			materialMon = { "Mythological Pirate" }
			materialPos = CFrame.new(-13545, 470, -6917)
		end
	end
end

local function FarmMaterial(material)
	if not KaitunRunning then return end
	GetMaterialMon(material)
	local mob = nil
	local min = math.huge
	for _, v in workspace.Enemies:GetChildren() do
		if v.PrimaryPart and v:FindFirstChild("Humanoid") and v.Humanoid.Health > 0 and table.find(materialMon, v.Name) then
			local dist = LocalPlayer:DistanceFromCharacter(v.PrimaryPart.Position)
			if dist < min then
				min = dist
				mob = v
			end
		end
	end
	if mob and mob.PrimaryPart and mob.Humanoid and mob.Humanoid.Health > 0 then
		SetStatus("material | farming " .. string.lower(tostring(material)))
		repeat
			task.wait()
			EquipWeapon()
			Tween(mob.PrimaryPart.CFrame * CFrame.new(0, 20, 10), 350)
			if LocalPlayer:DistanceFromCharacter(mob.PrimaryPart.CFrame.Position) <= 200 then
				Tween(mob.PrimaryPart.CFrame * CFrame.new(0, 20, 10), math.huge)
				if LocalPlayer:DistanceFromCharacter(mob.PrimaryPart.CFrame.Position) <= 45 then
					BringMob(mob.Name)
					Attack()
				end
			end
		until not KaitunRunning or not mob or not mob.PrimaryPart or not mob:FindFirstChild("Humanoid") or mob.Humanoid.Health <= 0
	else
		SetStatus("material | waiting for " .. string.lower(tostring(material)))
		Tween(materialPos, 350).Completed:Wait()
	end
end

local function GetRaceGrade()
	local data = LocalPlayer and LocalPlayer:FindFirstChild("Data")
	local race = data and data:FindFirstChild("Race")
	local bp = LocalPlayer and LocalPlayer:FindFirstChild("Backpack")
	local liveChar = getLiveChar()
	local function hasRaceTool(tName)
		return (bp and bp:FindFirstChild(tName)) or (liveChar and liveChar:FindFirstChild(tName))
	end
	if hasRaceTool("Awakening") then
		return "V4"
	elseif hasRaceTool("Last Resort") or hasRaceTool("Agility") or hasRaceTool("Water Body") or hasRaceTool("Heavenly Blood") or hasRaceTool("Heightened Senses") or hasRaceTool("Energy Core") or hasRaceTool("Primordial Reign") or hasRaceTool("Primordial Storm") then
		return "V3"
	elseif race and race:FindFirstChild("Evolved") then
		return "V2"
	else
		return "V1"
	end
end

BindedMeleeNPCNames = {}
local function MeleeNPCPosition(a, b, c)
	for i, v in {a, b, c} do
		if v and World["Sea" .. i]() then
			return v
		end
	end
	return nil
end

BindedMeleeNPCNames.BlackLeg = MeleeNPCPosition(Vector3.new(-985, 14, 3988), Vector3.new(-4754, 35, -4849), Vector3.new(-5045, 372, -3178))
BindedMeleeNPCNames.Electro = MeleeNPCPosition(Vector3.new(-5384, 14, -2149), Vector3.new(-4864, 35, -4765), Vector3.new(-4994, 315, -3201))
BindedMeleeNPCNames.FishmanKarate = MeleeNPCPosition(Vector3.new(61585, 19, 987), Vector3.new(-4957, 35, -4668), Vector3.new(-5022, 372, -3187))
BindedMeleeNPCNames.SharkmanKarate = MeleeNPCPosition(nil, Vector3.new(-2602, 239, -10317), Vector3.new(-4974, 315, -3221))
BindedMeleeNPCNames.DeathStep = MeleeNPCPosition(nil, Vector3.new(6356, 296, -6763), Vector3.new(-4997, 315, -3220))
BindedMeleeNPCNames.Superhuman = MeleeNPCPosition(nil, Vector3.new(1379, 247, -5190), Vector3.new(-5004, 372, -3194))
BindedMeleeNPCNames.DragonClaw = MeleeNPCPosition(nil, Vector3.new(702, 187, 653), Vector3.new(-4980, 372, -3205))
BindedMeleeNPCNames.ElectricClaw = MeleeNPCPosition(nil, nil, Vector3.new(-10371, 331, -10131))
BindedMeleeNPCNames.DragonTalon = MeleeNPCPosition(nil, nil, Vector3.new(5661, 1210, 863))
BindedMeleeNPCNames.Godhuman = MeleeNPCPosition(nil, nil, Vector3.new(-13774, 333, -9879))

local function TweenToMeleeBuyer(name)
	local p = BindedMeleeNPCNames[name]
	if p then
		return TweenWithRespawnRetry(p, 300)
	end
	return false
end

local function DoRaceV2()
	if not KaitunRunning then return end
	if not World.Sea2() then
		SetStatus("race v2 | traveling to second sea")
		while KaitunRunning do
			CommF_:InvokeServer("TravelDressrosa")
			task.wait(5)
		end
	end
	if not LocalPlayer.Data.Race:FindFirstChild("Evolved") then
		local check = CommF_:InvokeServer("Alchemist", "1")
		if check == 0 then
			SetStatus("race v2 | talking to alchemist")
			CommF_:InvokeServer("Alchemist", "2")
		elseif check == 1 then
			if not LocalPlayer.Backpack:FindFirstChild("Flower 1") and not Character:FindFirstChild("Flower 1") then
				SetStatus("race v2 | collecting red flower")
				Tween(workspace.Flower1.CFrame, 350)
				firetouchinterest(workspace.Flower1, Character.HumanoidRootPart, 1)
				firetouchinterest(workspace.Flower1, Character.HumanoidRootPart, 0)
			elseif not LocalPlayer.Backpack:FindFirstChild("Flower 2") and not Character:FindFirstChild("Flower 2") then
				SetStatus("race v2 | collecting blue flower")
				Tween(workspace.Flower2.CFrame, 350)
				firetouchinterest(workspace.Flower2, Character.HumanoidRootPart, 1)
				firetouchinterest(workspace.Flower2, Character.HumanoidRootPart, 0)
			elseif not LocalPlayer.Backpack:FindFirstChild("Flower 3") and not Character:FindFirstChild("Flower 3") then
				if workspace.Enemies:FindFirstChild("Zombie") then
					SetStatus("race v2 | farming yellow flower")
					for _, v in workspace.Enemies:GetChildren() do
						if v.Name == "Zombie" then
							repeat
								task.wait()
								if not KaitunRunning or not v or not v.PrimaryPart or not v:FindFirstChild("Humanoid") or v.Humanoid.Health <= 0 then
									break
								end
								Tween(v.PrimaryPart.CFrame * CFrame.new(0, 15, 10), 350)
								if LocalPlayer:DistanceFromCharacter(v.PrimaryPart.Position) <= 200 then
									Tween(v.PrimaryPart.CFrame * CFrame.new(0, 15, 10), math.huge)
									EquipWeapon()
									BringMob(v.Name)
									Attack()
								end
							until not KaitunRunning
								or LocalPlayer.Backpack:FindFirstChild("Flower 3")
								or not v
								or not v.PrimaryPart
								or not v:FindFirstChild("Humanoid")
								or v.Humanoid.Health <= 0
						end
					end
				else
					SetStatus("race v2 | waiting for zombies")
					Tween(CFrame.new(-5685, 48, -853), 350).Completed:Wait()
				end
			end
		elseif check == 2 then
			SetStatus("race v2 | evolving race")
			CommF_:InvokeServer("Alchemist", "3")
		end
	end
end

CheckMonster = function(name)
	return workspace.Enemies:FindFirstChild(name) or ReplicatedStorage:FindFirstChild(name)
end

MinkQuestStage = 0
HumanQuestStage = 0
local function DoRaceV3()
	if not KaitunRunning then return end
	if not World.Sea2() then
		SetStatus("race v3 | traveling to second sea")
		while KaitunRunning do
			CommF_:InvokeServer("TravelDressrosa")
			task.wait(5)
		end
	end
	local race = LocalPlayer.Data.Race.Value
	local check = CommF_:InvokeServer("Wenlocktoad", "1")
	if check == 0 then
		SetStatus("race v3 | starting trial")
		CommF_:InvokeServer("Wenlocktoad", "2")
	elseif check == 1 then
		if race == "Human" then
			if HumanQuestStage == 0 then
				SetStatus("race v3 | defeating jeremy")
				if CheckMonster("Jeremy") then
					KillMonster("Jeremy")
					HumanQuestStage = 1
				else
					Tween(CFrame.new(2333.209228515625, 449.2427062988281, 699.5128784179688), 300).Completed:Wait()
				end
			elseif HumanQuestStage == 1 then
				SetStatus("race v3 | defeating diamond")
				if CheckMonster("Diamond") then
					KillMonster("Diamond")
					HumanQuestStage = 2
				else
					Tween(CFrame.new(-1713.5589599609375, 198.99554443359375, -104.31584167480469), 300).Completed:Wait()
				end
			elseif HumanQuestStage == 2 then
				SetStatus("race v3 | defeating orbitus")
				if CheckMonster("Orbitus") then
					KillMonster("Orbitus")
					HumanQuestStage = 3
				else
					Tween(CFrame.new(-2148.7568359375, 73.27831268310547, -4304.4130859375), 300).Completed:Wait()
				end
			elseif HumanQuestStage == 3 then
				SetStatus("race v3 | unlocking ability")
				CommF_:InvokeServer("Wenlocktoad", "3")
			end
		elseif race == "Rabbit" then
			for _, v in workspace.ChestModels:GetChildren() do
				if not KaitunRunning then break end
				if MinkQuestStage < 30 then
					SetStatus("race v3 | chest " .. tostring(MinkQuestStage + 1) .. " / 30")
					Tween(v.WorldPivot.Position, 350).Completed:Wait()
					MinkQuestStage = MinkQuestStage + 1
				elseif MinkQuestStage >= 30 then
					SetStatus("race v3 | unlocking ability")
					CommF_:InvokeServer("Wenlocktoad", "3")
				end
			end
		elseif race == "Fishman" then
			SetStatus("race v3 | hunting sea beast")
			repeat
				Seabeast()
				task.wait(1)
				CommF_:InvokeServer("Wenlocktoad", "3")
			until not KaitunRunning or GetRaceGrade() == "V3" or not string.find(race, "Fish")
		end
	elseif check == 2 then
		SetStatus("race v3 | unlocking ability")
		CommF_:InvokeServer("Wenlocktoad", "3")
	end
end

local Travel = {
	Sea1 = function()
		if not World.Sea1() then
			while KaitunRunning do
				CommF_:InvokeServer("TravelMain")
				task.wait(10)
			end
		end
	end,
	Sea2 = function()
		if not World.Sea2() then
			while KaitunRunning do
				CommF_:InvokeServer("TravelDressrosa")
				task.wait(10)
			end
		end
	end,
	Sea3 = function()
		if not World.Sea3() then
			while KaitunRunning do
				CommF_:InvokeServer("TravelZou")
				task.wait(10)
			end
		end
	end
}

local function GetGodHuman()
	if not KaitunRunning then return end
	local check = CommF_:InvokeServer("BuyGodhuman", true)
	if check ~= 0 and check ~= 1 then
		for i, v in {"Dragon Scale", "Fish Tail", "Mystic Droplet", "Magma Ore"} do
			local max = ((i % 2) > 0) and 10 or 20
			if GetMaterial(v) < max then
				if (i == 1 or i == 2) and not World.Sea3() then
					Travel.Sea3()
				elseif (i == 3 or i == 4) and not World.Sea2() then
					Travel.Sea2()
				end
				repeat
					FarmMaterial(v)
					task.wait(0.2)
				until not KaitunRunning or GetMaterial(v) >= max
			end
		end
		SetStatus("godhuman | unlocking style")
		Travel.Sea3()
		TweenToMeleeBuyer("Godhuman")
		CommF_:InvokeServer("BuyGodhuman", true)
		CommF_:InvokeServer("BuyGodhuman")
	else
		SetStatus("godhuman | unlocking style")
		Travel.Sea3()
		TweenToMeleeBuyer("Godhuman")
		CommF_:InvokeServer("BuyGodhuman")
	end
end

local function GetSaber()
	if not KaitunRunning then return end
	Travel.Sea1()
	CommF_:InvokeServer("AbandonQuest")
	local data = CommF_:InvokeServer("ProQuestProgress")
	if data.UsedRelic == false then
		SetStatus("saber | jungle puzzle")
		while KaitunRunning and not (workspace.Map:FindFirstChild("Jungle") and workspace.Map.Jungle:FindFirstChild("QuestPlates") and workspace.Map.Jungle.QuestPlates:FindFirstChild("Door")) do
			task.wait()
			Tween(CFrame.new(-1254.25439453125, 18.39460563659668, 342.31976318359375), 350)
		end
		if not KaitunRunning then return end
		if workspace.Map.Jungle.QuestPlates.Door.Transparency == 0 then
			SetStatus("saber | activating jungle plates")
			for _, v in workspace.Map.Jungle.QuestPlates:GetChildren() do
				if v:IsA("Model") and string.find(v.Name, "Plate") then
					firetouchinterest(v.Button, Character.HumanoidRootPart, 1)
					firetouchinterest(v.Button, Character.HumanoidRootPart, 0)
				end
			end
		else
			if data.UsedTorch == false then
				SetStatus("saber | burning desert door")
				if LocalPlayer.Backpack:FindFirstChild("Torch") or Character:FindFirstChild("Torch") then
					CommF_:InvokeServer("ProQuestProgress", "DestroyTorch")
				else
					CommF_:InvokeServer("ProQuestProgress", "GetTorch")
				end
			else
				if data.UsedCup then
					if data.TalkedSon and data.KilledMob then
						SetStatus("saber | placing ancient relic")
						if not data.UsedRelic then
							CommF_:InvokeServer("ProQuestProgress", "RichSon")
							if not Character:FindFirstChild("Relic") then
								Character.Humanoid:EquipTool(LocalPlayer.Backpack:FindFirstChild("Relic"))
							end
							CommF_:InvokeServer("ProQuestProgress", "PlaceRelic")
						end
					elseif data.TalkedSon == false then
						SetStatus("saber | talking to rich son")
						CommF_:InvokeServer("ProQuestProgress", "RichSon")
					elseif data.KilledMob == false then
						SetStatus("saber | defeating mob leader")
						if CheckMonster("Mob Leader") then
							KillMonster("Mob Leader")
						end
					end
				else
					SetStatus("saber | filling water cup")
					CommF_:InvokeServer("ProQuestProgress", "GetCup")
					if not Character:FindFirstChild("Cup") then
						Character.Humanoid:EquipTool(LocalPlayer.Backpack:FindFirstChild("Cup"))
					end
					CommF_:InvokeServer("ProQuestProgress", "FillCup", Character.Cup)
					CommF_:InvokeServer("ProQuestProgress", "SickMan")
				end
			end
		end
	else
		SetStatus("saber | defeating saber expert")
		if CheckMonster("Saber Expert") then
			KillMonster("Saber Expert")
		else
			Tween( ReplicatedStorage.FortBuilderReplicatedSpawnPositionsFolder["Saber Expert"].CFrame * CFrame.new(0, 25, 0), 350 )
		end
	end
end

local function DoBartiloQuest()
	if not KaitunRunning then return end
	if not World.Sea2() then
		SetStatus("bartilo | traveling to second sea")
		while KaitunRunning do
			CommF_:InvokeServer("TravelDressrosa")
			task.wait(7.5)
		end
	end
	local function CheckKilledBanit()
		return CommF_:InvokeServer("BartiloQuestProgress").KilledBandits
	end
	local data = CommF_:InvokeServer("BartiloQuestProgress", "Bartilo")
	if CheckKilledBanit() == false then
		SetStatus("bartilo | defeating 50 swan pirates")
		repeat
			if QuestController.CurrentQuestName ~= "BartiloQuest" then
				CommF_:InvokeServer("StartQuest", "BartiloQuest", 1)
			end
			if workspace.Enemies:FindFirstChild("Swan Pirate") then
				for _, v in workspace.Enemies:GetChildren() do
					if v.Name == "Swan Pirate" and v:FindFirstChildOfClass("Humanoid") and v.Humanoid.Health > 0 and v.PrimaryPart then
						repeat
							task.wait()
							if not KaitunRunning or not v or not v.PrimaryPart or not v:FindFirstChildOfClass("Humanoid") or v.Humanoid.Health <= 0 then
								break
							end
							Tween(v.PrimaryPart.Position + Vector3.new(0, 20, 10), 350)
							if LocalPlayer:DistanceFromCharacter(v.PrimaryPart.Position) <= 200 then
								Tween(v.PrimaryPart.Position + Vector3.new(0, 20, 10), math.huge)
								EquipWeapon()
								BringMob(v.Name)
								Attack()
							end
						until not KaitunRunning or not v or not v.PrimaryPart or v.Humanoid.Health <= 0
					end
				end
			else
				Tween(CFrame.new(932.624451, 156.106079, 1180.27466), 350).Completed:Wait()
			end
		until not KaitunRunning or CheckKilledBanit()
	elseif data == 1 then
		SetStatus("bartilo | defeating jeremy")
		if CheckMonster("Jeremy") then
			KillMonster("Jeremy")
		else
			Tween(Vector3.new(2129, 469, 779), 300).Completed:Wait()
		end
	elseif data == 2 then
		for i = 1, 8 do
			if not KaitunRunning then break end
			SetStatus("bartilo | colosseum rune " .. tostring(i) .. " / 8")
			firetouchinterest(workspace.Map.Dressrosa.BartiloPlates["Plate" .. i], Character.PrimaryPart, 0)
			task.wait(0.1)
			firetouchinterest(workspace.Map.Dressrosa.BartiloPlates["Plate" .. i], Character.PrimaryPart, 1)
		end
	end
end

local function CheckDataLevel()
	local lv = LocalPlayer.Data.Level.Value
	if lv < 10 then return 1
	elseif lv < 70 then return 2
	elseif lv < 120 then return 3
	else return 4 end
end

local function FarmLevelLogic()
	if not KaitunRunning then return end
	local levelData = CheckDataLevel()
	if levelData == 2 then
		SetStatus("farm | shanda")
		local foundMob = false
		for _, v in {workspace.Enemies, ReplicatedStorage} do
			for _, v2 in v:GetChildren() do
				if v2:IsA("Model") and v2.Name == "Shanda" and AuroraCombat.isEnemyValid(v2) then
					foundMob = true
					AuroraCombat.engage(v2, { hoverHeight = 14 })
					if not CheckMonster("Shanda") then break end
				end
			end
			if foundMob then break end
		end
		if not foundMob then
			local n = ReplicatedStorage.FortBuilderReplicatedSpawnPositionsFolder:FindFirstChild("Shanda")
			if n then Tween(n:GetPivot().Position + Vector3.new(0, 25, 0), 350).Completed:Wait() end
		end
	elseif levelData == 3 then
		SetStatus("farm | god's guard")
		local foundMob = false
		for _, v in {workspace.Enemies, ReplicatedStorage} do
			for _, v2 in v:GetChildren() do
				if v2:IsA("Model") and v2.Name == "God's Guard" and AuroraCombat.isEnemyValid(v2) then
					foundMob = true
					AuroraCombat.engage(v2, { hoverHeight = 14 })
					if not CheckMonster("God's Guard") then break end
				end
			end
			if foundMob then break end
		end
		if not foundMob then
			local n = ReplicatedStorage.FortBuilderReplicatedSpawnPositionsFolder:FindFirstChild("God's Guard")
			if n then Tween(n:GetPivot().Position + Vector3.new(0, 25, 0), 350).Completed:Wait() end
		end
	elseif levelData == 4 or levelData == 1 then
		local qNow = GetQuest()
		if not GetQuestData() or (qNow and qNow.NameQuest and not QuestController:MatchesQuest(qNow.NameQuest)) then
			TakeQuest()
		end
		local monName = GetMonsterName()
		if monName and GetQuestData() then
			SetStatus("farm | " .. string.lower(tostring(monName)))
			local nearestMob, nearestDist = nil, math.huge
			for _, v in ipairs(workspace.Enemies:GetChildren()) do
				local cleanName = tostring(v.Name):gsub(" %pLv%. ?%d+%p", "")
				if cleanName == monName and AuroraCombat.isEnemyValid(v) then
					local hrp = v:FindFirstChild("HumanoidRootPart") or v.PrimaryPart
					if hrp then
						local d = LocalPlayer:DistanceFromCharacter(hrp.Position)
						if d < nearestDist then
							nearestDist = d
							nearestMob = v
						end
					end
				end
			end
			if nearestMob then
				local v = nearestMob
				AuroraCombat.engage(v, {
					hoverHeight = 14,
					onStep = function()
						if not GetQuestData() then
							return false
						end
						local qCur = GetQuest()
						if qCur and qCur.NameQuest and not QuestController:MatchesQuest(qCur.NameQuest) then
							return false
						end
						if tostring(v.Name):gsub(" %pLv%. ?%d+%p", "") ~= GetMonsterName() then
							return false
						end
						return true
					end,
				})
				return
			end
		end

		local q = GetQuest()
		local fallbackTarget = (QuestController.CurrentQuest ~= "" and QuestController.CurrentQuest) or (q and q.NameMonster) or ""
		SetStatus("farm | " .. string.lower(fallbackTarget ~= "" and fallbackTarget or "quest target"))
		if not GetQuestData() then
			TakeQuest()
			if not GetQuestData() then
				task.wait(0.25)
				return
			end
		end
		for _, folder in ipairs({
			ReplicatedStorage:FindFirstChild("FortBuilderReplicatedSpawnPositionsFolder"),
			workspace:FindFirstChild("_WorldOrigin") and workspace._WorldOrigin:FindFirstChild("EnemySpawns"),
		}) do
			if folder then
				for _, v2 in ipairs(folder:GetChildren()) do
					local cleanSpawn = tostring(v2.Name):gsub(" %pLv%. ?%d+%p", "")
					if not v2.Name:find("Boss") and fallbackTarget ~= "" and (cleanSpawn == fallbackTarget or v2.Name == fallbackTarget) then
						repeat
							task.wait(0.1)
							if not GetQuestData() then
								TakeQuest()
								return
							end
							Tween(v2:GetPivot().Position + Vector3.new(0, 25, 0), 350)
						until not KaitunRunning or GetMonsterName()
						break
					end
				end
			end
		end
		task.wait(0.2)
	end
end

boneNPCs = { "Reborn Skeleton", "Living Zombie", "Demonic Soul", "Posessed Mummy" }
local function FarmBoneLogic()
	if not KaitunRunning then return end
	local mob = nil
	local min = math.huge
	for _, v in workspace.Enemies:GetChildren() do
		if table.find(boneNPCs, v.Name) and AuroraCombat.isEnemyValid(v) then
			local hrp = v:FindFirstChild("HumanoidRootPart") or v.PrimaryPart
			if hrp then
				local dist = LocalPlayer:DistanceFromCharacter(hrp.Position)
				if dist < min then
					min = dist
					mob = v
				end
			end
		end
	end
	if mob then
		SetStatus("bone farm | " .. string.lower(mob.Name))
		TakeQuestBone(mob.Name)
		AuroraCombat.engage(mob, { hoverHeight = 14 })
	else
		SetStatus("bone farm | haunted castle")
		Tween(CFrame.new(-9515, 164, 5786), 350).Completed:Wait()
	end
end

local function FarmKataLogic()
	if not KaitunRunning then return end
	Travel.Sea3()
	if LocalPlayer:DistanceFromCharacter(Vector3.new(-2132, 70, -12319)) >= 1200 and not GetCakePrince() then
		Tween(CFrame.new(-2251, 146, -12196), 350).Completed:Wait()
	end
	if GetCakePrince() then
		SetStatus("cake farm | defeating cake prince")
		local Target = GetCakePrince()
		AuroraCombat.engage(Target, {
			bring = false,
			hoverHeight = 16,
			onApproach = function(tPos)
				if not GetCakePrince() then return false end
				if LocalPlayer:DistanceFromCharacter(tPos) >= 1200 then
					StopTween()
					Tween(workspace.Map.CakeLoaf.BigMirror.Main.CFrame, 350).Completed:Wait()
					task.wait(0.75)
				end
				return true
			end,
		})
	else
		local mob = nil
		local min = math.huge
		for _, v in workspace.Enemies:GetChildren() do
			if AuroraCombat.isEnemyValid(v) then
				local hrp = v:FindFirstChild("HumanoidRootPart") or v.PrimaryPart
				if hrp then
					local dist = LocalPlayer:DistanceFromCharacter(hrp.Position)
					if dist < min then
						min = dist
						mob = v
					end
				end
			end
		end
		if mob and table.find(MobsCakePrince, mob.Name) then
			SetStatus("cake farm | " .. string.lower(mob.Name))
			TakeQuestCake(mob.Name)
			AuroraCombat.engage(mob, { hoverHeight = 14 })
		end
	end
end

local function GetCDKLogic()
	if not KaitunRunning then return end
	Travel.Sea3()
	if CommF_:InvokeServer("CDKQuest", "OpenDoor") == "can" then
		CommF_:InvokeServer("CDKQuest", "OpenDoor", true)
	end
	local q = CommF_:InvokeServer("CDKQuest", "Progress")
	if q.Evil == 0 or q.Evil == -3 then
		SetStatus("cdk | evil trial: mythological pirates")
		CommF_:InvokeServer("CDKQuest", "StartTrial", "Evil")
		if workspace.Enemies:FindFirstChild("Mythological Pirate") then
			repeat
				task.wait()
				Tween( workspace.Enemies:FindFirstChild("Mythological Pirate").HumanoidRootPart.CFrame * CFrame.new(5, 0, 0), 350 )
			until not KaitunRunning
				or (CommF_:InvokeServer("CDKQuest", "Progress").Evil ~= -3 and GetMaterial("Alucard Fragment") == 1)
		else
			Tween(Vector3.new(-13239, 520, -6813), 350).Completed:Wait()
		end
	elseif q.Evil == 1 or q.Evil == -4 then
		SetStatus("cdk | evil trial: haze enemies")
		CommF_:InvokeServer("CDKQuest", "StartTrial", "Evil")
		if LocalPlayer:FindFirstChild("QuestHaze") then
			for _, v in LocalPlayer.QuestHaze:GetChildren() do
				if not KaitunRunning then break end
				if v.Value > 0 then
					SetStatus("cdk | haze target: " .. string.lower(v.Name))
					repeat
						task.wait()
						if LocalPlayer:DistanceFromCharacter( ReplicatedStorage.FortBuilderReplicatedSpawnPositionsFolder[v.Name].CFrame.Position ) >= 600 then
							Tween(ReplicatedStorage.FortBuilderReplicatedSpawnPositionsFolder[v.Name].CFrame, 350).Completed:Wait()
						end
						for _, v2 in workspace.Enemies:GetChildren() do
							if v2.Name == v.Name and v2:FindFirstChild("HumanoidRootPart") and v2:FindFirstChild("Humanoid") and v2.Humanoid.Health > 0 then
								repeat
									task.wait()
									Tween(v2.HumanoidRootPart.Position + Vector3.new(0, 25, 10), 350)
									if LocalPlayer:DistanceFromCharacter(v2.HumanoidRootPart.Position) <= 40 then
										BringMob(v2.Name)
										EquipWeapon()
										Attack()
									end
								until not KaitunRunning or not v2.Humanoid or not v2.HumanoidRootPart or v2.Humanoid.Health <= 0 or not v2
								break
							end
						end
					until not KaitunRunning or not v or v.Value == 0 or not LocalPlayer:FindFirstChild("QuestHaze")
				end
			end
		end
	elseif q.Evil == 2 or q.Evil == -5 then
		SetStatus("cdk | evil trial: hell dimension")
		CommF_:InvokeServer("CDKQuest", "StartTrial", "Evil")
		if workspace.Enemies:FindFirstChild("Soul Reaper") or workspace.Map:FindFirstChild("HellDimension") then
			if workspace.Enemies:FindFirstChild("Soul Reaper") and not workspace.Map:FindFirstChild("HellDimension") then
				repeat
					Tween(workspace.Enemies:FindFirstChild("Soul Reaper").HumanoidRootPart.CFrame, 350).Completed:Wait()
					task.wait()
				until not KaitunRunning or workspace.Map:FindFirstChild("HellDimension")
			end
			if tw then tw:Cancel() end
			task.wait(1)
			for i = 1, 3 do
				if not KaitunRunning then break end
				SetStatus("cdk | hell torch " .. tostring(i) .. " / 3")
				Tween(workspace.Map.HellDimension["Torch" .. i].CFrame, 350).Completed:Wait()
				fireproximityprompt(workspace.Map.HellDimension["Torch" .. i].ProximityPrompt)
				repeat task.wait() until not KaitunRunning or #workspace.Enemies:GetChildren() > 0
				for _, v in workspace.Enemies:GetChildren() do
					if LocalPlayer:DistanceFromCharacter(v.HumanoidRootPart.CFrame.Position) <= 300 and v.HumanoidRootPart and v.Humanoid and v.Humanoid.Health > 0 then
						repeat
							task.wait()
							Tween(v.HumanoidRootPart.CFrame * CFrame.new(0, 25, 10), 350)
							if LocalPlayer:DistanceFromCharacter(v.HumanoidRootPart.Position) <= 210 then
								Tween(v.HumanoidRootPart.CFrame * CFrame.new(0, 25, 10), math.huge)
								if LocalPlayer:DistanceFromCharacter(v.HumanoidRootPart.Position) <= 40 then
									BringMob(v.Name)
									EquipWeapon()
									Attack()
								end
							end
						until not KaitunRunning or not v or not v:FindFirstChild("Humanoid") or v.Humanoid.Health <= 0 or not v:FindFirstChild("HumanoidRootPart")
					end
				end
			end
		else
			repeat
				task.wait()
				local mob = nil
				local min = math.huge
				for _, v in workspace.Enemies:GetChildren() do
					if v:FindFirstChild("HumanoidRootPart") and v:FindFirstChild("Humanoid") and v.Humanoid.Health > 0 and table.find(boneNPCs, v.Name) then
						local dist = LocalPlayer:DistanceFromCharacter(v.HumanoidRootPart.Position)
						if dist < min then
							min = dist
							mob = v
						end
					end
				end
				if mob and mob.HumanoidRootPart and mob.Humanoid and mob.Humanoid.Health > 0 then
					repeat
						task.wait()
						Tween(mob.HumanoidRootPart.CFrame * CFrame.new(0, 15, 5), 350)
						if LocalPlayer:DistanceFromCharacter(mob.HumanoidRootPart.Position) <= 210 then
							Tween(mob.HumanoidRootPart.CFrame * CFrame.new(0, 15, 5), math.huge)
							if LocalPlayer:DistanceFromCharacter(mob.HumanoidRootPart.Position) <= 30 then
								BringMob(mob.Name)
								EquipWeapon()
								Attack()
							end
						end
					until not KaitunRunning or not mob or not mob:FindFirstChild("Humanoid") or mob.Humanoid.Health <= 0 or not mob:FindFirstChild("HumanoidRootPart")
				else
					Tween(CFrame.new(-9515, 164, 5786), 350).Completed:Wait()
				end
			until not KaitunRunning or LocalPlayer.Backpack:FindFirstChild("Hallow Essence") or CheckMonster("Soul Reaper")
			if LocalPlayer.Backpack:FindFirstChild("Hallow Essence") then
				EquipTool("Hallow Essence")
				if Character:FindFirstChild("Hallow Essence") then
					firetouchinterest(Character.HumanoidRootPart, workspace.Map["Haunted Castle"].Summoner.Detection, 1)
					firetouchinterest(Character.HumanoidRootPart, workspace.Map["Haunted Castle"].Summoner.Detection, 0)
				end
			end
		end
	elseif q.Good == 0 or q.Good == -3 then
		SetStatus("cdk | good trial: luxury boats")
		CommF_:InvokeServer("CDKQuest", "StartTrial", "Good")
		for _, x in {CFrame.new(-9550, 21, 4690), CFrame.new(-6120, 16, -2250), CFrame.new(-9530, 7, -8370)} do
			if not KaitunRunning then break end
			repeat
				LocalPlayer.Character.HumanoidRootPart.CFrame = x
				task.wait()
			until not KaitunRunning or (workspace.NPCs:FindFirstChildWhichIsA("Model") and workspace.NPCs:FindFirstChildWhichIsA("Model").Name:find("Boat"))
			for _, n in workspace.NPCs:GetChildren() do
				if n.Name:find("Boat") then
					CommF_:InvokeServer("CDKQuest", "BoatQuest", n)
				end
			end
		end
	elseif q.Good == 1 or q.Good == -4 then
		SetStatus("cdk | good trial: sea castle")
		CommF_:InvokeServer("CDKQuest", "StartTrial", "Good")
		Tween(CFrame.new(6148.4116210938, 294.38687133789, -6741.1166992188), 350)
	elseif q.Good == 2 or q.Good == -5 then
		SetStatus("cdk | good trial: heavenly dimension")
		CommF_:InvokeServer("CDKQuest", "StartTrial", "Good")
		if workspace.Map:FindFirstChild("HeavenlyDimension") ~= nil and workspace.Map:FindFirstChild("Heavenly Dimension") then
			if workspace.Map.HeavenlyDimension.Exit.Color ~= Color3.fromRGB(0, 0, 0) then
				firetouchinterest( workspace.Map.HeavenlyDimension.Exit.Touchinterest, LocalPlayer.Character.HumanoidRootPart, 0 )
			else
				for i = 1, 3 do
					if not KaitunRunning then break end
					SetStatus("cdk | heaven torch " .. tostring(i) .. " / 3")
					repeat
						task.wait()
						local e = workspace.Enemies:FindFirstChildWhichIsA("Model", true)
						if e and (e.Name:find("Cursed Skeleton") or e.Name:find("Heaven")) then
							KillMonster(e.Name)
						else
							if workspace.Map.HeavenlyDimension["Torch" .. i].ProximityPrompt.Enabled then
								Tween(workspace.Map.HeavenlyDimension["Torch" .. i].CFrame, 350).Completed:Wait()
								fireproximityprompt(workspace.Map.HeavenlyDimension["Torch" .. i].ProximityPrompt)
							end
						end
					until not KaitunRunning
						or not workspace.Map.HeavenlyDimension["Torch" .. i].ProximityPrompt.Enabled
						or workspace.Map.HeavenlyDimension.Exit.Color ~= Color3.fromRGB(0, 0, 0)
						or Character.Humanoid.Health <= 0
					StopTween()
				end
			end
		else
			if CheckMonster("Cake Queen") then
				KillMonster("Cake Queen")
				StopTween()
			else
				HopLowServer()
			end
		end
	end
end

CheckedMelee = false
MeleeData = {
	BlackLeg = 0,
	Electro = 0,
	FishmanKarate = 0,
	SharkmanKarate = 0,
	DeathStep = 0,
	DragonClaw = 0,
	Superhuman = 0,
	ElectricClaw = 0,
	DragonTalon = 0,
	Godhuman = 0,
	GodHuman = 0,
	SanguineArt = 0,
}

MeleePrices = {
	BlackLeg = { Price = { Beli = 150000 }, Id = "BlackLeg", NextLevelRequirement = 400 },
	Electro = { Price = { Beli = 500000 }, Id = "Electro", NextLevelRequirement = 400 },
	FishmanKarate = { Price = { Beli = 750000 }, NextLevelRequirement = 400 },
	DragonClaw = { Price = { Fragments = 1500 }, NextLevelRequirement = 400 },
	Superhuman = { Price = { Beli = 3000000 }, NextLevelRequirement = 400 },
	DeathStep = { Price = { Beli = 2500000, Fragments = 5000 }, NextLevelRequirement = 400 },
	SharkmanKarate = { Price = { Beli = 2500000, Fragments = 5000 }, NextLevelRequirement = 400 },
	ElectricClaw = { Price = { Beli = 2500000, Fragments = 5000 }, NextLevelRequirement = 400 },
	DragonTalon = { Price = { Beli = 2500000, Fragments = 5000 }, NextLevelRequirement = 400 },
	Godhuman = { Price = { Beli = 5000000, Fragments = 5000 }, NextLevelRequirement = 350 },
}

MeleeOwned = {}
Name2Name = {
	["Water Kung Fu"] = "FishmanKarate",
	["WaterKungFu"] = "FishmanKarate",
	["Fishman Karate"] = "FishmanKarate",
	["FishmanKarate"] = "FishmanKarate",
	["Electric"] = "Electro",
	["Electro"] = "Electro",
	["Dark Step"] = "BlackLeg",
	["DarkStep"] = "BlackLeg",
	["Black Leg"] = "BlackLeg",
	["BlackLeg"] = "BlackLeg",
	["Dragon Breath"] = "DragonClaw",
	["DragonBreath"] = "DragonClaw",
	["Dragon Claw"] = "DragonClaw",
	["DragonClaw"] = "DragonClaw",
	["Superhuman"] = "Superhuman",
	["Death Step"] = "DeathStep",
	["DeathStep"] = "DeathStep",
	["Sharkman Karate"] = "SharkmanKarate",
	["SharkmanKarate"] = "SharkmanKarate",
	["Electric Claw"] = "ElectricClaw",
	["ElectricClaw"] = "ElectricClaw",
	["Dragon Talon"] = "DragonTalon",
	["DragonTalon"] = "DragonTalon",
	["Godhuman"] = "Godhuman",
	["God Human"] = "Godhuman",
	["GodHuman"] = "Godhuman",
	["Sanguine Art"] = "SanguineArt",
	["SanguineArt"] = "SanguineArt",
}
local function recordMeleeMastery(rawName, lv)
	if not rawName or rawName == "" then return end
	local s = tostring(rawName):gsub("%s*%b[]", ""):gsub("%s*%b()", "")
	local key = Name2Name[s] or Name2Name[s:gsub("%s+", "")] or s:gsub("%s+", "")
	local numLv = tonumber(lv) or 0
	if MeleeData[key] ~= nil then
		MeleeOwned[key] = true
		if numLv > (MeleeData[key] or 0) then
			MeleeData[key] = numLv
		end
		if key == "Godhuman" or key == "GodHuman" then
			MeleeOwned.Godhuman = true
			MeleeData.Godhuman = math.max(numLv, MeleeData.Godhuman or 0)
			MeleeData.GodHuman = MeleeData.Godhuman
		end
	end
end

local lastMeleeDataCheck = 0
local function CheckMeleeMastery()
	pcall(function()
		eachLocalTool(function(tool)
			local lvObj = tool:FindFirstChild("Level")
			local lv = (lvObj and tonumber(lvObj.Value)) or tonumber(tool:GetAttribute("Level")) or tonumber(tool:GetAttribute("Mastery")) or 0
			recordMeleeMastery(tool.Name, lv)
			for _, attrKey in ipairs({ "OriginalName", "ItemName", "DisplayName", "WeaponName" }) do
				local av = tool:GetAttribute(attrKey)
				if av and av ~= "" then
					recordMeleeMastery(av, lv)
				end
			end
		end)
		for invName, entry in pairs(AuroraInv.cache) do
			if entry and entry.owned then
				recordMeleeMastery(invName, entry.mastery or 0)
			end
		end
	end)
	local now = tick()
	if (now - lastMeleeDataCheck) < 5 then
		return
	end
	lastMeleeDataCheck = now
	local success = pcall(function()
		if not IRS or not KEYS or not MATCH then return end
		local data = KEYS.MASTERY and IRS:GetItems(KEYS.MASTERY)
		if type(data) ~= "table" then return end
		for k, v in pairs(data) do
			local itemId = type(v) == "table" and (v.ItemId or v.Id or k) or k
			local valNum = type(v) == "table" and tonumber(v.Value or v.Mastery or v.Level or 0) or tonumber(v) or 0
			local okM, matched = pcall(MATCH, itemId)
			local item = okM and ((matched and matched._ok) or matched) or nil
			if item and item.Index and item.Display then
				recordMeleeMastery(item.Index.StorageKey, valNum)
				recordMeleeMastery(item.Display.Name, valNum)
			elseif type(itemId) == "string" then
				recordMeleeMastery(itemId, valNum)
			end
		end
	end)
	if success then
		CheckedMelee = true
	end
end

local CheckCanDungeon, AutoDungeon

local GetMeleeLogics = {
	SharkmanKarate = function()
		if not World.Sea2() then
			while KaitunRunning do
				CommF_:InvokeServer("TravelDressrosa")
				task.wait(10)
			end
		end
		local check = CommF_:InvokeServer("BuySharkmanKarate", true)
		if (not HasItem("Water Key")) and check ~= 0 and check ~= 1 and typeof(check) == "string" then
			if CheckMonster("Tide Keeper") then
				KillMonster("Tide Keeper")
			else
				HopLowServer()
				task.wait(5)
			end
		else
			TweenToMeleeBuyer("SharkmanKarate")
			CommF_:InvokeServer("BuySharkmanKarate", true)
			CommF_:InvokeServer("BuySharkmanKarate")
		end
	end,
	DeathStep = function()
		if not World.Sea2() then
			while KaitunRunning do
				CommF_:InvokeServer("TravelDressrosa")
				task.wait(10)
			end
		end
		local check = CommF_:InvokeServer("OpenLibrary")
		if not HasItem("Library Key") and not check then
			if CheckMonster("Awakened Ice Admiral") then
				KillMonster("Awakened Ice Admiral")
			else
				HopLowServer()
				task.wait(5)
			end
		elseif HasItem("Library Key") then
			CommF_:InvokeServer("OpenLibrary")
		elseif check == true then
			TweenToMeleeBuyer("DeathStep")
			CommF_:InvokeServer("BuyDeathStep")
		end
	end,
	ElectricClaw = function()
		Travel.Sea3()
		TweenToMeleeBuyer("ElectricClaw")
		CommF_:InvokeServer("BuyElectricClaw", "Start")
		Tween(CFrame.new(-12550, 336, -7510), 350).Completed:Wait()
		task.wait(0.5)
		TweenToMeleeBuyer("ElectricClaw")
		CommF_:InvokeServer("BuyElectricClaw")
	end,
	DragonTalon = function()
		Travel.Sea3()
		repeat
			task.wait()
			FarmBoneLogic()
			if GetMaterial("Bones") >= 50 then
				CommF_:InvokeServer("Bones", "Buy", 1, 1)
			end
		until not KaitunRunning or HasItem("Fire Essence")
		TweenToMeleeBuyer("DragonTalon")
		CommF_:InvokeServer("BuyDragonTalon", true)
		CommF_:InvokeServer("BuyDragonTalon")
	end,
}

local function CheckYama()
	return CommF_:InvokeServer("EliteHunter", "Progress") or 0
end

local function MeleeKaitunLogic()
	if not KaitunRunning then return end
	if Character then
		local beli = LocalPlayer.Data.Beli.Value
		if not CollectionService:HasTag(Character, "Buso") and (beli >= 25000) then
			CommF_:InvokeServer("BuyHaki", "Buso")
		end
		if not CollectionService:HasTag(Character, "Geppo") and (beli >= 10000) then
			CommF_:InvokeServer("BuyHaki", "Geppo")
		end
		if not CollectionService:HasTag(Character, "Soru") and (beli >= 100000) then
			CommF_:InvokeServer("BuyHaki", "Soru")
		end
	else
		return
	end
	if not CheckedMelee then
		CheckMeleeMastery()
	end
	for _, v in {"BlackLeg", "Electro", "FishmanKarate"} do
		local realName = v:gsub("(%l)(%u)", "%1 %2")
		if (MeleeData[v] or 0) < 400 then
			if (MeleeData[v] or 0) == 0 and LocalPlayer.Data.Beli.Value < MeleePrices[v].Price.Beli then
				return
			end
			if v == "Electro" and SecretQuest then
				if not MeleeOwned.Electro and not HasItem("Electro") and not HasItem("Electric") then
					local done = SecretQuest.ElectroDone()
					if done == nil then
						SetStatus("electric | cargando progreso de mision")
						task.wait(1)
						return true
					elseif done == false then
						SecretQuest.ElectroStep()
						return true
					end
				end
				if SecretQuest.ElectroRunning then SecretQuest.Pause() end
				if World.Sea1() and not HasItem("Electro") and not HasItem("Electric")
					and tick() >= (ElectroBuyBlocked or 0) then
					SetStatus("electric | comprando estilo")
					if TweenToMeleeBuyer("Electro") then
						task.wait(1)
						local result = CommF_:InvokeServer("BuyElectro")
						print("[ElectroBuy] resultado=", result)
						task.wait(2)
						if HasItem("Electro") or HasItem("Electric") then
							ElectroBuyTries = 0
						else
							ElectroBuyTries = (ElectroBuyTries or 0) + 1
							if ElectroBuyTries >= 5 then
								ElectroBuyTries = 0
								ElectroBuyBlocked = tick() + 60
								SecretQuest.ResetElectro()
							end
						end
					end
					return true
				end
			end
			if not HasItem(realName) then
				if not TweenToMeleeBuyer(v) then return end
				task.wait(0.5)
				CommF_:InvokeServer("Buy" .. v)
			end
			return
		end
	end

	if not World.Sea1() then
		for _, v in {"DragonClaw", "Superhuman", "DeathStep", "SharkmanKarate"} do
			local realName = v:gsub("(%l)(%u)", "%1 %2")
			if (MeleeData[v] or 0) < 400 then
				local hasEnoughEco = (
					(MeleePrices[v].Price.Beli == nil) or (LocalPlayer.Data.Beli.Value >= MeleePrices[v].Price.Beli)
				) and (
					(MeleePrices[v].Price.Fragments == nil) or (LocalPlayer.Data.Fragments.Value >= MeleePrices[v].Price.Fragments)
				)
				if (MeleeData[v] or 0) == 0 and hasEnoughEco then
					if v ~= "DragonClaw" and v ~= "Superhuman" then
						GetMeleeLogics[v]()
						return true
					else
						TweenToMeleeBuyer(v)
						if v == "Superhuman" then
							CommF_:InvokeServer("Buy" .. v)
						else
							CommF_:InvokeServer("BlackbeardReward", "DragonClaw", "2")
						end
					end
				elseif (MeleeData[v] or 0) == 0 and (MeleePrices[v].Price.Fragments and (LocalPlayer.Data.Fragments.Value < MeleePrices[v].Price.Fragments)) and CheckCanDungeon() then
					if (not World.Sea1()) and LocalPlayer.Data.Level.Value >= 1250 then
						AutoDungeon()
					end
				elseif (MeleeData[v] or 0) > 0 and not HasItem(realName) then
					if not TweenToMeleeBuyer(v) then break end
					if v == "DragonClaw" then
						CommF_:InvokeServer("BlackbeardReward", "DragonClaw", "2")
					else
						CommF_:InvokeServer("Buy" .. v)
					end
				end
				return
			end
		end
		for _, v in {"ElectricClaw", "DragonTalon", "Godhuman"} do
			local realName = v:gsub("(%l)(%u)", "%1 %2")
			if (MeleeData[v] or 0) < 400 then
				local hasEnoughEco = (
					(MeleePrices[v].Price.Beli == nil) or (LocalPlayer.Data.Beli.Value >= MeleePrices[v].Price.Beli)
				) and (
					(MeleePrices[v].Price.Fragments == nil) or (LocalPlayer.Data.Fragments.Value >= MeleePrices[v].Price.Fragments)
				)
				if (MeleeData[v] or 0) == 0 and hasEnoughEco then
					if v == "Godhuman" then
						GetGodHuman()
					else
						GetMeleeLogics[v]()
					end
					return true
				elseif (MeleeData[v] or 0) == 0 and (MeleePrices[v].Price.Fragments and (LocalPlayer.Data.Fragments.Value < MeleePrices[v].Price.Fragments)) and CheckCanDungeon() then
					if (not World.Sea1()) and LocalPlayer.Data.Level.Value >= 1250 then
						AutoDungeon()
					end
				elseif (MeleeData[v] or 0) > 0 and not Character:FindFirstChild(realName) and not LocalPlayer.Backpack:FindFirstChild(realName) then
					if not TweenToMeleeBuyer(v) then break end
					CommF_:InvokeServer("Buy" .. v)
				end
				return
			end
		end
	end
end

KEYS = require(ReplicatedStorage.ItemReplicationService.KEYS)
IRS = require(ReplicatedStorage.ItemReplicationService)
MATCH = require(ReplicatedStorage.ItemConfig.Storage).match
local function GetUseableFruit()
	local data = IRS:GetItems(KEYS.QUANTITY)
	for _, v in data do
		local item = MATCH(v.ItemId)._ok
		if item.Display.Category == "Blox Fruit" and item.Quality.MoneyPrice < 1000000 then
			return item.Index.StorageKey
		end
	end
end

CheckCanDungeon = function()
	local res = CommF_:InvokeServer("RaidsNpc", "Select", "Dark")
	if HasItem("Special Microchip") then
		return true
	elseif GetUseableFruit() then
		return true
	elseif LocalPlayer.Data.Beli.Value >= 100000 and ((type(res) == "number" and res == 1) or (type(res) == "string" and not res:find("wait"))) then
		return true
	end
end

local RaidController = { isRaiding = false }
RaidController.RaidState_Connection = nil
if World.Sea2() or World.Sea3() then
	if ReplicatedStorage.Remotes:FindFirstChild("Raids") then
		while not RaidController.RaidState_Connection do
			RaidController.RaidState_Connection = ReplicatedStorage.Remotes.Raids.OnClientEvent:Connect(function(a)
				if a == "StartTimer" then
					RaidController.isRaiding = true
				else
					RaidController.isRaiding = false
				end
			end)
			task.wait(0.5)
		end
	end
end

AutoDungeon = function()
	if not KaitunRunning then return end
	local res = CommF_:InvokeServer("RaidsNpc", "Select", "Dark")
	while not Character or not Character.PrimaryPart do
		if not KaitunRunning then return end
		task.wait()
	end
	if not RaidController.isRaiding then
		if not (LocalPlayer.Backpack:FindFirstChild("Special Microchip") or Character:FindFirstChild("Special Microchip")) then
			SetStatus("raid | purchasing microchip")
			if LocalPlayer.Data.Beli.Value >= 100000 and ((type(res) == "number" and res == 1) or (type(res) == "string" and not res:find("wait"))) then
				CommF_:InvokeServer("RaidsNpc", "Select", "Dark")
			else
				PAUSE_AUTO_STORE = true
				CommF_:InvokeServer("LoadFruit", GetUseableFruit())
				task.wait(0.5)
				CommF_:InvokeServer("RaidsNpc", "Select", "Dark")
				PAUSE_AUTO_STORE = false
			end
		end
		if World.Sea2() then
			SetStatus("raid | starting dark raid")
			local clickDetector = workspace.Map.CircleIsland.RaidSummon2:FindFirstChildWhichIsA("ClickDetector", true)
			if clickDetector then pcall(fireclickdetector, clickDetector) end
		elseif World.Sea3() then
			SetStatus("raid | starting dark raid")
			Tween(Vector3.new(-5018, 315, -2828), 300).Completed:Wait()
			task.wait(1)
			local clickDetector = workspace.Map["Boat Castle"].RaidSummon2:FindFirstChildWhichIsA("ClickDetector", true)
			if clickDetector then pcall(fireclickdetector, clickDetector) end
		end
		local startWait = tick()
		repeat
			SetStatus("raid | teleporting to dungeon")
			StopTween()
			task.wait(0.25)
		until not KaitunRunning or RaidController.isRaiding or (tick() - startWait) >= 30
		task.wait(0.5)
		while KaitunRunning and RaidController.isRaiding do
			SetStatus("raid | clearing dungeon wave")
			for _, v in workspace.Enemies:GetChildren() do
				if v.PrimaryPart and v:FindFirstChildOfClass("Humanoid") and v:FindFirstChildOfClass("Humanoid").Health > 0 and LocalPlayer:DistanceFromCharacter(v.PrimaryPart.Position) <= 2000 then
					repeat
						task.wait()
						pcall(sethiddenproperty, LocalPlayer, "SimulationRadius", math.huge)
						pcall(function()
							Tween(v.PrimaryPart.Position + Vector3.new(0, 28, 15), 350)
							if LocalPlayer:DistanceFromCharacter(v.PrimaryPart.Position) <= 200 then
								Tween(v.PrimaryPart.Position + Vector3.new(0, 28, 15), math.huge)
								if LocalPlayer:DistanceFromCharacter(v.PrimaryPart.Position) <= 50 then
									EquipWeapon()
									Attack()
								end
							end
						end)
					until not KaitunRunning
						or not v
						or not v.PrimaryPart
						or not v:FindFirstChildOfClass("Humanoid")
						or v:FindFirstChildOfClass("Humanoid").Health == 0
					break
				end
			end
			local found = false
			for i = 5, 1, -1 do
				for _, z in workspace["_WorldOrigin"].Locations:GetChildren() do
					if z.Name == ("Island " .. i) and LocalPlayer:DistanceFromCharacter( workspace["_WorldOrigin"].Locations["Island " .. i]:GetPivot().Position ) <= 6000 then
						SetStatus("raid | advancing to island " .. tostring(i))
						found = true
						Tween( workspace["_WorldOrigin"].Locations["Island " .. i]:GetPivot() * CFrame.new(100, 70, 100), 350 )
						task.wait(0.5)
						break
					end
				end
				if found then break end
			end
			task.wait()
		end
	end
	task.wait(5)
end

local function GetYama()
	if not KaitunRunning then return end
	SetStatus("yama | pulling sealed katana")
	repeat
		fireclickdetector(workspace.Map.Waterfall.SealedKatana.Hitbox.ClickDetector)
		task.wait(0.5)
	until not KaitunRunning or LocalPlayer.Backpack:FindFirstChild("Yama")
end

local function GetTushita()
	if not KaitunRunning then return end
	if not workspace.Map.Turtle:FindFirstChild("TushitaGate") then
		SetStatus("tushita | defeating longma")
		if CheckMonster("Longma") then
			KillMonster("Longma")
		end
	elseif (function() for _, v in {workspace.Enemies, ReplicatedStorage} do for _, v2 in v:GetChildren() do if v2:IsA("Model") and v2:FindFirstChild("Humanoid") and v2.Humanoid.Health > 0 and v2.Name:find("indra") then
						return true
					end
				end
			end
		end)()
	then
		if not Character:FindFirstChild("Holy Torch") and not LocalPlayer.Backpack:FindFirstChild("Holy Torch") then
			SetStatus("tushita | collecting holy torch")
			Tween(workspace.Map.Waterfall.SecretRoom.Room.Door.Door.Hitbox.CFrame, 350).Completed:Wait()
			task.wait(1)
		else
			for i = 1, 5, 1 do
				if not KaitunRunning then break end
				SetStatus("tushita | lighting torch " .. tostring(i) .. " / 5")
				EquipTool("Holy Torch")
				Tween(workspace.Map.Turtle.QuestTorches["Torch" .. tostring(i)].Particles.Main.Enabled, 350).Completed:Wait()
			end
		end
	end
end

local function GetTitle(titleName)
	local ok, a = pcall(function() return CommF_:InvokeServer("getTitles") or {} end)
	if not ok or type(a) ~= "table" then return false end
	for _, v in a do
		if v.InternalName == titleName and v.Name ~= "(LOCKED)" then
			return true
		end
	end
	return false
end

SWAN_KILLED = false
if GetTitle("Heavenly Devil") then
	SWAN_KILLED = true
end
local function GetSwanKilled()
	return SWAN_KILLED
end

SecretQuest = (function()
	local F = {}
	local VirtualUser = cloneref(game:GetService("VirtualUser"))
	local GuiService = cloneref(game:GetService("GuiService"))
	local localPlayer = LocalPlayer
	local CommF = CommF_

	local _getgc = getgc or function() return {} end
	local _islclosure = islclosure or function() return false end
	local _getupvalues = getupvalues or (debug and debug.getupvalues) or function() return {} end
	local _getconnections = getconnections or function() return {} end

	local SQ = {}
	local Settings = {
		["Auto Secret Quest"] = false,
		["Select Weapon"] = "Melee",
		["Select Team"] = (Config.Team == "Pirates") and "Pirates" or "Marines",
		["Tween Speed"] = 200,
		["Use Portal Fruit Teleport"] = Config.SecretQuestUsePortal == true,
		["Hidden Hop Dead Hour"] = Config.SecretQuestHopDeadHour ~= false,
		["Select Bait"] = Config.SecretQuestBait or "Basic Bait",
		["Anti AFK"] = true,
		["Auto Turn On Buso"] = true,
		["Auto Turn On Observation"] = true,
		["Auto Turn On V3"] = true,
		["Auto Turn On V4"] = true,
	}
	local Runtime = {
		Version = "1.0.0-Kaitun",
		Enabled = false,
		Mode = "IDLE",
		Step = "Idle",
		Status = "Ready",
		CurrentTween = nil,
		TweenGoal = nil,
		LastMeaningfulProgress = tick(),
		LastSoftRecovery = 0,
		LastSignature = "",
		FinaleLastRequest = 0,
		XMark = { treeSince = nil, hits = 0, lastHit = 0 },
		PortalRetryAfter = 0,
		HopInProgress = false,
		AutoExecQueuedJob = nil,
		LastAwakenedSituation = nil,
		LastNeededBossHoldLog = nil,
	}
	local tbl3 = { LastCall = 0 }
	local TweenManager = { PauseUntil = 0 }
	local MOVE_PROXY_NAME = "SecretQuest_OptimizedTweenPart"
	local MoveState = {
		Tween = nil,
		Goal = nil,
		Proxy = nil,
		Active = false,
		Hold = false,
		HoldCFrame = nil,
		HoldWasAnchored = nil,
		Token = 0,
		Root = nil,
	}
	local HiddenEvent = {
		progress = {},
		checked = 0,
		current = nil,
		step = "Idle",
		handlers = {},
		skipped = {},
		lastNotify = {},
	}
	SQ.HiddenEvent = HiddenEvent
	SQ.Runtime = Runtime
	SQ.Settings = Settings

	function F.isSQRunning()
		return KaitunRunning and Settings["Auto Secret Quest"] and SecretQuestActive
	end

	function F.getQueueOnTeleport()
		local g = (type(getgenv) == "function" and getgenv()) or _G
		return (g and rawget(g, "queue_on_teleport"))
			or (syn and syn.queue_on_teleport)
			or queueonteleport
			or (fluxus and fluxus.queue_on_teleport)
	end

	function F.getReloadUrl()
		local g = (type(getgenv) == "function" and getgenv()) or _G
		local u = Config.ScriptUrl or (g and rawget(g, "AuroraKaitunUrl")) or ""
		return type(u) == "string" and u or ""
	end

	function F.QueueHiddenReload()
		local url = F.getReloadUrl()
		if url == "" then return false end
		if Runtime.AutoExecQueuedJob == tostring(game.JobId) then return true end
		local queue = F.getQueueOnTeleport()
		if type(queue) ~= "function" then return false end
		local loader = "task.spawn(function() "
			.. "repeat task.wait(0.5) until game:IsLoaded(); "
			.. "local ok, err = pcall(function() "
			.. "local source = game:HttpGet(" .. string.format("%q", url) .. "); "
			.. "local fn, compileError = loadstring(source); "
			.. "if not fn then error(compileError or 'Unable to compile') end; "
			.. "fn() end); "
			.. "if not ok then warn('[AuroraKaitun] Reload failed: ' .. tostring(err)) end; "
			.. "end)"
		local ok = pcall(queue, loader)
		if ok then
			Runtime.AutoExecQueuedJob = tostring(game.JobId)
		end
		return ok
	end

	function F.QuestLog(scope, text)
		LogChange("sq_" .. tostring(scope), string.format("[SecretQuest/%s] %s", tostring(scope), tostring(text)))
	end

	function F.QuestNotify(title, text)
		print(string.format("[SecretQuest][%s] %s", tostring(title or "Info"), tostring(text or "")))
	end

	function F.FormatMagnetTime(seconds)
		seconds = math.max(0, math.floor(tonumber(seconds) or 0))
		return string.format("%02d:%02d", math.floor(seconds / 60), seconds % 60)
	end

	function F.HiddenNotify(arg, key)
		key = key or arg
		if os.clock() - (HiddenEvent.lastNotify[key] or 0) < 20 then return end
		HiddenEvent.lastNotify[key] = os.clock()
		F.QuestNotify("Hidden", arg)
	end

	function F.SetHiddenStep(step)
		if step ~= HiddenEvent.step then
			local stepShape = tostring(step):gsub("%d+", "#")
			if stepShape ~= HiddenEvent.stepShape then
				HiddenEvent.stepShape = stepShape
				F.QuestLog("Step", step)
			end
		end
		HiddenEvent.step = step
		Runtime.Status = tostring(step or "Working")
		if Runtime.Mode == "SECRET" and (not Runtime.Step or Runtime.Step == "Idle" or Runtime.Step == "XMark") then
			Runtime.Step = "Task"
		end
	end

	function F.getCharacter()
		local c = localPlayer.Character or localPlayer.CharacterAdded:Wait()
		local hrp = c:FindFirstChild("HumanoidRootPart") or c:WaitForChild("HumanoidRootPart")
		local hum = c:FindFirstChildOfClass("Humanoid") or c:WaitForChild("Humanoid")
		return c, hrp, hum
	end

	function F.getTweenProxy()
		local p = workspace:FindFirstChild(MOVE_PROXY_NAME)
		if p and p:IsA("BasePart") then
			MoveState.Proxy = p
			return p
		end
		p = Instance.new("Part")
		p.Name = MOVE_PROXY_NAME
		p.Size = Vector3.one
		p.Anchored = true
		p.CanCollide = false
		p.CanTouch = false
		p.CanQuery = false
		p.CastShadow = false
		p.Massless = true
		p.Transparency = 1
		p.Parent = workspace
		MoveState.Proxy = p
		return p
	end

	F.HiddenDescendantCache = setmetatable({}, { __mode = "k" })
	function F.HiddenGetDescendantsCached(root, copyArray)
		if not root then return {} end
		local entry = F.HiddenDescendantCache[root]
		if not entry then
			entry = { dirty = true, items = {} }
			F.HiddenDescendantCache[root] = entry
			pcall(function() root.DescendantAdded:Connect(function() entry.dirty = true end) end)
			pcall(function() root.DescendantRemoving:Connect(function() entry.dirty = true end) end)
		end
		if entry.dirty then
			local ok, descendants = pcall(root.GetDescendants, root)
			entry.items = ok and descendants or {}
			entry.dirty = false
		end
		return copyArray and table.clone(entry.items) or entry.items
	end

	function F.addFloatForce(hrp)
		if not hrp then return end
		local force = hrp:FindFirstChild("FloatForce")
		local wantedForce = Vector3.new(100000, 100000, 100000)
		if not force then
			force = Instance.new("BodyVelocity")
			force.Name = "FloatForce"
			force.Velocity = Vector3.zero
			force.MaxForce = wantedForce
			force.P = 10000
			force.Parent = hrp
		else
			if force.Velocity.Magnitude > 0.01 then force.Velocity = Vector3.zero end
			if force.MaxForce ~= wantedForce then force.MaxForce = wantedForce end
		end
	end

	function F.removeFloatForce()
		local c = localPlayer.Character
		local hrp = c and c:FindFirstChild("HumanoidRootPart")
		if hrp then
			local force = hrp:FindFirstChild("FloatForce")
			if force then pcall(function() force:Destroy() end) end
			pcall(function()
				hrp.AssemblyLinearVelocity = Vector3.zero
				hrp.AssemblyAngularVelocity = Vector3.zero
			end)
		end
	end

	F.NoclipCharacter = nil
	F.NoclipDescendantConnection = nil
	F.NoclipLastScan = 0
	F.NoclipOriginalCollision = setmetatable({}, { __mode = "k" })

	function F.disableNoclipPart(part)
		if not part or not part:IsA("BasePart") then return end
		if F.NoclipOriginalCollision[part] == nil then
			F.NoclipOriginalCollision[part] = part.CanCollide
		end
		if part.CanCollide then
			part.CanCollide = false
		end
	end

	function F.clearCharacterNoclip()
		if F.NoclipDescendantConnection then
			pcall(function() F.NoclipDescendantConnection:Disconnect() end)
			F.NoclipDescendantConnection = nil
		end
		for part, original in pairs(F.NoclipOriginalCollision) do
			if part and part.Parent and original ~= nil then
				pcall(function() part.CanCollide = original end)
			end
		end
		table.clear(F.NoclipOriginalCollision)
		F.NoclipCharacter = nil
		F.NoclipLastScan = 0
	end
	SQ.clearCharacterNoclip = F.clearCharacterNoclip

	function F.setCharacterNoclip(character)
		if not character then return end
		if F.NoclipCharacter ~= character then
			F.clearCharacterNoclip()
			F.NoclipCharacter = character
			F.NoclipLastScan = 0
			F.NoclipDescendantConnection = character.DescendantAdded:Connect(function(part)
				task.defer(F.disableNoclipPart, part)
			end)
		end
		local now = os.clock()
		if now - F.NoclipLastScan < 0.75 then return end
		F.NoclipLastScan = now
		for _, part in ipairs(character:GetDescendants()) do
			F.disableNoclipPart(part)
		end
	end

	function F.stopMove(keepForce)
		MoveState.Token += 1
		local twm = MoveState.Tween
		local holdRoot = MoveState.Root
		local wasHolding = MoveState.Hold
		local previousAnchored = MoveState.HoldWasAnchored

		if wasHolding and holdRoot and holdRoot.Parent then
			pcall(function()
				holdRoot.Anchored = previousAnchored == true
				holdRoot.AssemblyLinearVelocity = Vector3.zero
				holdRoot.AssemblyAngularVelocity = Vector3.zero
			end)
		end

		MoveState.Tween = nil
		Runtime.CurrentTween = nil
		Runtime.TweenGoal = nil
		MoveState.Active = false
		MoveState.Hold = false
		MoveState.HoldCFrame = nil
		MoveState.HoldWasAnchored = nil
		MoveState.Root = nil

		if twm then
			pcall(function()
				twm:Cancel()
				twm:Destroy()
			end)
		end
		if not keepForce then
			F.removeFloatForce()
		end
	end

	function F.cancelTween()
		F.stopMove(false)
	end
	TweenManager.CancelTweenOnly = F.cancelTween
	TweenManager.CancelCurrent = F.cancelTween

	function F.beginPositionHold(cf)
		F.stopMove(true)
		local c, hrp, hum = F.getCharacter()
		if not hrp or not hum or hum.Health <= 0 then
			F.removeFloatForce()
			return false
		end
		MoveState.Token += 1
		MoveState.Active = true
		MoveState.Hold = true
		MoveState.HoldCFrame = cf or hrp.CFrame
		MoveState.HoldWasAnchored = hrp.Anchored
		MoveState.Root = hrp

		F.setCharacterNoclip(c)
		hrp.AssemblyLinearVelocity = Vector3.zero
		hrp.AssemblyAngularVelocity = Vector3.zero
		hrp.CFrame = MoveState.HoldCFrame
		hrp.Anchored = true
		return true
	end

	function F.releasePositionHold()
		if MoveState.Hold then
			F.stopMove(false)
		end
	end

	RunService.Stepped:Connect(function()
		if not MoveState.Active then
			if F.isSQRunning() then
				local c = localPlayer.Character
				if c and not HiddenEvent.walking then
					F.setCharacterNoclip(c)
				end
			end
			return
		end
		local c = localPlayer.Character
		local hrp = c and c:FindFirstChild("HumanoidRootPart")
		local hum = c and c:FindFirstChildOfClass("Humanoid")
		if not F.isSQRunning() or not hrp or not hum or hum.Health <= 0 or (MoveState.Root and MoveState.Root ~= hrp) then
			F.stopMove(false)
			return
		end
		F.setCharacterNoclip(c)
		if hrp.AssemblyLinearVelocity.Magnitude > 0.01 then hrp.AssemblyLinearVelocity = Vector3.zero end
		if hrp.AssemblyAngularVelocity.Magnitude > 0.01 then hrp.AssemblyAngularVelocity = Vector3.zero end
		if MoveState.Hold and MoveState.HoldCFrame then
			if not hrp.Anchored then hrp.Anchored = true end
			hrp.CFrame = MoveState.HoldCFrame
		elseif MoveState.Proxy and MoveState.Proxy.Parent then
			F.addFloatForce(hrp)
			hrp.CFrame = MoveState.Proxy.CFrame
		end
	end)

	F.PORTAL_SEA1_POINTS = {
		Colosseum = Vector3.new(-2143.4133, 152.07433, -3025.5461),
		Desert = Vector3.new(1330.683, 103.55368, 4489.306),
		Fountain = Vector3.new(5420.3364, 431.04068, 4396.387),
		Jungle = Vector3.new(-1340.2195, 136.02054, -101.374214),
		["Marine Fortress"] = Vector3.new(-5180.2383, 281.34344, 4383.0317),
		["Middle Town"] = Vector3.new(-703.1675, 9.5518875, 1575.1864),
		["Pirate Village"] = Vector3.new(-807.6621, 27.802052, 4119.3013),
		Prison = Vector3.new(5270.5693, 163.50847, 844.7282),
		Sky = Vector3.new(-4808.769, 721.32635, -2668.8179),
		Snow = Vector3.new(1394.464, 39.044888, -1321.639),
		["Starter Island"] = Vector3.new(1038.2997, 112.136505, 1287.8345),
		["Starter Marine"] = Vector3.new(-3096.5193, 231.44356, 2087.5193),
		Underwater = Vector3.new(61147.977, 20.57084, 1366.0984),
		["Upper Sky"] = Vector3.new(-7950.0366, 5815.6846, -1968.3374),
		Volcano = Vector3.new(-5513.9785, 64.494316, 8577.4),
	}

	function F.getPortalTool()
		local c = localPlayer.Character
		local bp = localPlayer:FindFirstChild("Backpack")
		return (c and c:FindFirstChild("Portal-Portal")) or (bp and bp:FindFirstChild("Portal-Portal"))
	end

	function F.isPortalFruitReady()
		local data = localPlayer:FindFirstChild("Data")
		local devilFruit = data and data:FindFirstChild("DevilFruit")
		if not devilFruit or devilFruit.Value ~= "Portal-Portal" then return false end
		local tool = F.getPortalTool()
		if not tool then return false end
		local level = tool:FindFirstChild("Level")
		if level and tonumber(level.Value) and tonumber(level.Value) <= 200 then return false end
		local character = localPlayer.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if humanoid and tool.Parent ~= character then
			pcall(function() humanoid:EquipTool(tool) end)
			return false
		end
		local main = localPlayer.PlayerGui:FindFirstChild("Main")
		local skills = main and main:FindFirstChild("Skills")
		local fruitSkills = skills and skills:FindFirstChild("Portal-Portal")
		local cSkill = fruitSkills and fruitSkills:FindFirstChild("C")
		if not cSkill or not cSkill:IsA("Frame") then return false end
		local title = cSkill:FindFirstChild("Title")
		local cooldown = cSkill:FindFirstChild("Cooldown")
		if not title or not title:IsA("TextLabel") or title.TextColor3 ~= Color3.new(1, 1, 1) then return false end
		if cooldown and cooldown:IsA("GuiObject") then
			local sz = cooldown.Size
			if sz ~= UDim2.new(0, 0, 1, -1) and sz ~= UDim2.new(1, 0, 1, -1) then
				return false
			end
		end
		return true
	end

	function F.activatePortalGateway(destination)
		local tool = F.getPortalTool()
		local character = localPlayer.Character
		local hrp = character and character:FindFirstChild("HumanoidRootPart")
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if not tool or not humanoid or not hrp then return false end
		F.beginPositionHold(hrp.CFrame)
		if tool.Parent ~= character then
			pcall(function() humanoid:EquipTool(tool) end)
			task.wait(0.15)
		end
		local main = localPlayer.PlayerGui:FindFirstChild("Main")
		local gateway = main and main:FindFirstChild("Gateway")
		if not gateway then F.releasePositionHold(); return false end

		pcall(function()
			VirtualInputManager:SendKeyEvent(true, "C", false, game)
			task.wait(0.03)
			VirtualInputManager:SendKeyEvent(false, "C", false, game)
		end)
		local deadline = tick() + 3
		while not gateway.Visible and tick() < deadline do task.wait(0.05) end
		if not gateway.Visible then F.releasePositionHold(); return false end

		local mainContent = gateway:FindFirstChild("MainContent")
		local scrolling = mainContent and mainContent:FindFirstChild("ScrollingFrame")
		local button = scrolling and scrolling:FindFirstChild(tostring(destination))
		if not button or not button:IsA("GuiButton") then F.releasePositionHold(); return false end

		local fired = false
		if type(_getconnections) == "function" then
			for _, connection in pairs(_getconnections(button.MouseButton1Click)) do
				if connection.Function then
					local ok = pcall(connection.Function)
					fired = fired or ok
				end
			end
		end
		if not fired and type(firesignal) == "function" then
			fired = pcall(firesignal, button.MouseButton1Click)
		end
		if not fired then F.releasePositionHold(); return false end

		local waitStart = tick()
		while tick() - waitStart < 2.25 do
			if CollectionService:HasTag(localPlayer, "Teleporting") then break end
			local curRoot = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
			if not curRoot or curRoot ~= MoveState.Root then break end
			task.wait(0.03)
		end
		F.releasePositionHold()
		return true
	end

	function F.portalFruitTravel(goal, distance)
		if not Settings["Use Portal Fruit Teleport"] or distance < 3000 then return false end
		if tick() < (Runtime.PortalRetryAfter or 0) then return false end
		if not F.isPortalFruitReady() then return false end
		local bestName, bestPoint, bestDistance
		for name, point in pairs(F.PORTAL_SEA1_POINTS) do
			local d = (goal.Position - point).Magnitude
			if d <= 3000 and (not bestDistance or d < bestDistance) then
				bestName, bestPoint, bestDistance = name, point, d
			end
		end
		if not bestName then return false end
		F.cancelTween()
		if not F.activatePortalGateway(bestName) then
			Runtime.PortalRetryAfter = tick() + 3
			return false
		end
		local deadline = tick() + 5
		while tick() < deadline do
			task.wait(0.15)
			local hrp = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
			if hrp and (hrp.Position - bestPoint).Magnitude < 500 then
				hrp.AssemblyLinearVelocity = Vector3.zero
				hrp.AssemblyAngularVelocity = Vector3.zero
				return true
			end
		end
		Runtime.PortalRetryAfter = tick() + 4
		return false
	end

	function F.startProxyTween(goal, speed)
		local c, hrp, hum = F.getCharacter()
		if not hrp or not hum or hum.Health <= 0 then return false end
		local dist = (hrp.Position - goal.Position).Magnitude
		if dist <= 5 then
			F.stopMove(true)
			hrp.CFrame = goal
			hrp.AssemblyLinearVelocity = Vector3.zero
			hrp.AssemblyAngularVelocity = Vector3.zero
			F.removeFloatForce()
			return true
		end
		if MoveState.Active and not MoveState.Hold and MoveState.Goal and MoveState.Tween
			and (MoveState.Goal.Position - goal.Position).Magnitude < 3 then
			return true
		end
		F.stopMove(true)
		local proxy = F.getTweenProxy()
		proxy.CFrame = hrp.CFrame
		local token = MoveState.Token + 1
		MoveState.Token = token
		MoveState.Active = true
		MoveState.Hold = false
		MoveState.HoldCFrame = nil
		MoveState.Goal = goal
		MoveState.Root = hrp

		F.addFloatForce(hrp)
		F.setCharacterNoclip(c)

		local actualSpeed = math.clamp(tonumber(speed) or 200, 30, 220)
		local duration = math.max(dist / actualSpeed, 0.05)
		local twm = TweenService:Create(proxy, TweenInfo.new(duration, Enum.EasingStyle.Linear, Enum.EasingDirection.Out), { CFrame = goal })
		MoveState.Tween = twm
		Runtime.CurrentTween = twm
		Runtime.TweenGoal = goal
		tbl3.LastCall = tick()

		twm.Completed:Connect(function(playback)
			if MoveState.Token ~= token or MoveState.Tween ~= twm then return end
			local root = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
			if root and playback == Enum.PlaybackState.Completed then
				root.CFrame = goal
				root.AssemblyLinearVelocity = Vector3.zero
				root.AssemblyAngularVelocity = Vector3.zero
			end
			MoveState.Tween = nil
			Runtime.CurrentTween = nil
			Runtime.TweenGoal = nil
			MoveState.Active = false
			MoveState.Goal = nil
			MoveState.Root = nil
			F.removeFloatForce()
			pcall(function() twm:Destroy() end)
		end)
		twm:Play()
		return true
	end

	function F.ToTarget(goal, speed)
		if typeof(goal) ~= "CFrame" then return false end
		if Runtime.HopInProgress or not F.isSQRunning() then return false end
		if tick() < (TweenManager.PauseUntil or 0) then return false end
		local _, hrp, hum = F.getCharacter()
		if not hrp or not hum or hum.Health <= 0 then return false end
		if hum.Sit then hum.Sit = false; task.wait() end
		local rawDist = (hrp.Position - goal.Position).Magnitude
		if F.portalFruitTravel(goal, rawDist) then return true end
		local hereUnder = hrp.Position.X > 30000
		local goalUnder = goal.Position.X > 30000
		if goalUnder and not hereUnder then
			local stand = Vector3.new(4050, 6, -1815)
			if (hrp.Position - stand).Magnitude <= 12 then
				F.cancelTween()
				pcall(function() CommF:InvokeServer("requestEntrance", Vector3.new(61163.85, 11.6796875, 1819.7842)) end)
				task.wait(1)
				return true
			end
			goal = CFrame.new(stand)
		elseif hereUnder and not goalUnder then
			local stand = Vector3.new(61170, 1, 1952)
			if (hrp.Position - stand).Magnitude <= 12 then
				F.cancelTween()
				pcall(function() CommF:InvokeServer("requestEntrance", Vector3.new(3864.6885, 6.74402, -1926.2141)) end)
				task.wait(1)
				return true
			end
			goal = CFrame.new(stand)
		end
		return F.startProxyTween(goal, speed)
	end

	task.spawn(function()
		while true do
			if F.isSQRunning() and World.Sea1() then
				pcall(function()
					local map = workspace:FindFirstChild("Map")
					local water = map and map:FindFirstChild("WaterBase-Plane")
					if water and water:IsA("BasePart") then
						Runtime.WaterWalkOriginalSize = Runtime.WaterWalkOriginalSize or water.Size
						local targetSize = Vector3.new(1000, 112, 1000)
						if water.Size ~= targetSize then water.Size = targetSize end
					end
				end)
			end
			task.wait(0.35)
		end
	end)

	-- Equipment, Inventory & Combat
	function F.NameWeapon(kind, returnTool)
		local activeFruit = ""
		if kind == "Blox Fruit" then pcall(function() activeFruit = tostring(localPlayer.Data.DevilFruit.Value) end) end
		local function normalizeToolName(value)
			return string.lower((tostring(value or ""):gsub("[%s%-]+", "")))
		end
		local function matches(tool)
			if not tool:IsA("Tool") then return false end
			if kind ~= "Blox Fruit" then return tool.ToolTip == kind end
			if tool:FindFirstChild("EatRemote") then return false end
			if tool.ToolTip == "Blox Fruit" then return true end
			local toolName = normalizeToolName(tool.Name)
			local fruitName = normalizeToolName(activeFruit)
			return activeFruit ~= "" and (toolName == fruitName or fruitName:sub(1, #toolName) == toolName or toolName:sub(1, #fruitName) == fruitName)
		end
		local function scan(container)
			if not container then return nil end
			for _, tool in ipairs(container:GetChildren()) do
				if matches(tool) then return tool end
			end
		end
		local tool = scan(localPlayer.Character) or scan(localPlayer:FindFirstChild("Backpack"))
		if tool then return returnTool and tool or tool.Name end
		return nil
	end

	function F.sqEquipTool(tool)
		if not tool then return nil end
		local c, _, hum = F.getCharacter()
		if tool.Parent ~= c then
			pcall(hum.EquipTool, hum, tool)
			task.wait(0.12)
		end
		return tool
	end

	F.ItemConfigMod = nil
	pcall(function() F.ItemConfigMod = require(ReplicatedStorage:FindFirstChild("ItemConfig")) end)

	function F.resolveItemCfg(itemId)
		local ok2, cfg = pcall(function()
			if F.ItemConfigMod and type(F.ItemConfigMod.match) == "function" then
				local res = F.ItemConfigMod.match(itemId)
				if type(res) == "table" and type(res.unwrap) == "function" then return res:unwrap() end
				if type(res) == "table" and res._ok then return res._ok end
				return res
			elseif MATCH then
				local res = MATCH(itemId)
				if type(res) == "table" then
					if type(res.unwrap) == "function" then return res:unwrap() end
					if res._ok then return res._ok end
					return res
				end
			end
		end)
		return ok2 and cfg or nil
	end

	function F.GetInventoryItems()
		local out = {}
		if IRS and KEYS then
			local ok = pcall(function()
				for _, it in IRS:GetItems(KEYS.QUANTITY) do
					if it.Value and it.Value > 0 then
						local cfg = F.resolveItemCfg(it.ItemId)
						if cfg and cfg.Display then
							local cat = cfg.Display.Category
							local storage = cfg.Index and cfg.Index.StorageKey
							local name = cat == "Blox Fruit" and (storage or cfg.Display.Name or ("ItemId_" .. it.ItemId)) or (cfg.Display.Name or storage or ("ItemId_" .. it.ItemId))
							local mastery = IRS:ReadItem(KEYS.MASTERY, it.ItemId, it.NetworkedUID) or 0
							local price = (cfg.Quality and tonumber(cfg.Quality.MoneyPrice)) or 0
							table.insert(out, {
								Name = name,
								Type = cat,
								Count = it.Value,
								Mastery = mastery,
								ItemId = it.ItemId,
								UID = it.NetworkedUID,
								Price = price,
							})
						end
					end
				end
			end)
			if ok then return out end
		end
		for _, container in ipairs({ localPlayer:FindFirstChild("Backpack"), localPlayer.Character }) do
			if container then
				for _, tool in ipairs(container:GetChildren()) do
					if tool:IsA("Tool") then
						table.insert(out, { Name = tool.Name, Type = tool.ToolTip, Count = 1, Price = 0 })
					end
				end
			end
		end
		return out
	end

	function F.TakeFruitInventory()
		local cheap, any = {}, {}
		for _, it in ipairs(F.GetInventoryItems()) do
			if it.Type == "Blox Fruit" then
				local p = tonumber(it.Price) or 0
				if p > 0 and p < 1000000 then
					table.insert(cheap, it)
				else
					table.insert(any, it)
				end
			end
		end
		if #cheap > 0 then
			table.sort(cheap, function(a, b) return (a.Price or 0) < (b.Price or 0) end)
			return cheap[1].Name
		end
		if #any > 0 then
			table.sort(any, function(a, b) return (a.Price or 0) < (b.Price or 0) end)
			-- Only eat fruits below 1M unless unknown price (0) and cheap fallback not present
			if (any[1].Price or 0) < 1000000 then
				return any[1].Name
			end
		end
		return nil
	end

	function F.SizePart(model)
		local root = model and model:FindFirstChild("HumanoidRootPart")
		if root then
			pcall(function()
				root.CanCollide = false
				root.Size = Vector3.new(28, 28, 28)
				root.Transparency = 1
			end)
		end
	end

	function F.UsedualFlock()
		local wanted = Settings["Select Weapon"] == "Sword" and "Sword" or "Melee"
		local tool = F.NameWeapon(wanted, true)
		if not tool then
			for _, it in ipairs(F.GetInventoryItems()) do
				if it.Type == wanted then
					pcall(function() CommF:InvokeServer("LoadItem", it.Name) end)
					task.wait(0.25)
					tool = F.NameWeapon(wanted, true)
					if tool then break end
				end
			end
		end
		return F.sqEquipTool(tool)
	end


	pcall(function() F.SQ_Net = require(ReplicatedStorage.Modules.Net) end)
	pcall(function()
		F.SQ_RegisterAttack = ReplicatedStorage.Modules.Net:FindFirstChild("RE/RegisterAttack")
		F.SQ_RegisterHit = F.SQ_Net and F.SQ_Net:RemoteEvent("RegisterHit", true)
	end)

	function F.SQ_ClickM1(target)
		local tool = F.UsedualFlock()
		if tool then pcall(function() tool:Activate() end) end
		if target and target.Parent then
			AuroraCombat.hitTarget(target)
			local root = target:FindFirstChild("HumanoidRootPart")
			if root and F.SQ_RegisterAttack and F.SQ_RegisterHit then
				pcall(function() F.SQ_RegisterAttack:FireServer(0.3) end)
				pcall(function() F.SQ_RegisterHit:FireServer(root, { { target, root } }) end)
			end
		elseif type(mouse1click) == "function" then
			pcall(mouse1click)
		end
	end

	function F.DetectRod()
		local c = localPlayer.Character
		local rodData = c and c:FindFirstChild("FishingRodData", true)
		if rodData then return rodData.Parent end
		local bp = localPlayer:FindFirstChild("Backpack")
		if bp then
			for _, tool in ipairs(bp:GetChildren()) do
				if tool:FindFirstChild("FishingRodData") then return tool end
			end
		end
	end

	F.FishingRequest = ReplicatedStorage:FindFirstChild("FishReplicated") and ReplicatedStorage.FishReplicated:FindFirstChild("FishingRequest")

	pcall(function() F.FishingRemote = F.SQ_Net and F.SQ_Net:RemoteEvent("FishingRemote", true) end)
	F.fishingListenerInstalled = false
	function F.RunFishingCycle()
		local _, hrp = F.getCharacter()
		local rod = F.DetectRod()
		if not rod or not F.FishingRequest then return end
		if rod.Parent == localPlayer:FindFirstChild("Backpack") then F.sqEquipTool(rod); task.wait(0.4); return end
		local state = rod:GetAttribute("ServerState")
		if not F.fishingListenerInstalled and F.FishingRemote then
			F.fishingListenerInstalled = true
			F.FishingRemote.OnClientEvent:Connect(function(plr, action)
				if plr == localPlayer and action == "SpawnFishOnBob" and F.isSQRunning() then
					task.spawn(function()
						task.wait(0.2)
						pcall(function() F.FishingRequest:InvokeServer("Catching", true, { fastBite = true }) end)
						task.wait(1.7)
						pcall(function() F.FishingRequest:InvokeServer("Catch", 1, 1, 1) end)
						pcall(function() F.FishingRequest:InvokeServer("Catch", 1, 0, 1) end)
					end)
				end
			end)
		end
		if not state or state == "ReeledIn" then
			pcall(function() F.FishingRequest:InvokeServer("StartCasting") end)
			task.wait(0.35)
			local water = HiddenEvent.fishWater or (hrp.Position + hrp.CFrame.LookVector * 60)
			pcall(function() F.FishingRequest:InvokeServer("CastLineAtLocation", water, 98, true) end)
		elseif state == "Biting" then
			pcall(function() F.FishingRequest:InvokeServer("Catching", true, { fastBite = true }) end)
		end
	end

	F.ActionHandlers = setmetatable({}, { __mode = "k" })
	function F.FindActionHandler(scriptName, constant)
		local c = localPlayer.Character
		local scriptObj = c and c:FindFirstChild(scriptName)
		if not scriptObj then return nil end
		if F.ActionHandlers[scriptObj] then return F.ActionHandlers[scriptObj] end
		for _, fn in ipairs(_getgc(false)) do
			if type(fn) == "function" and _islclosure(fn) then
				local ok, env = pcall(getfenv, fn)
				if ok and type(env) == "table" and rawget(env, "script") == scriptObj then
					local ok2, constants = pcall(debug.getconstants, fn)
					if ok2 then
						for _, v in ipairs(constants) do
							if v == constant then F.ActionHandlers[scriptObj] = fn; return fn end
						end
					end
				end
			end
		end
	end

	function F.PressGameAction(action, scriptName, constant)
		local fn = F.FindActionHandler(scriptName, constant)
		if not fn then return false end
		return pcall(fn, action, Enum.UserInputState.Begin, {
			UserInputState = Enum.UserInputState.Begin,
			UserInputType = Enum.UserInputType.Keyboard,
			KeyCode = Enum.KeyCode.Unknown
		})
	end

	function F.HasBusoOn()
		local c = localPlayer.Character
		if not c then return false end
		return c:FindFirstChild("HasBuso") ~= nil or c:FindFirstChild("_BusoLayer1", true) ~= nil
	end

	function F.ObservationOn()
		local blur = Lighting:FindFirstChild("Blur")
		return blur and blur.Enabled or false
	end

	function F.TurnOnV3()
		local c = localPlayer.Character
		local transformed = c and c:FindFirstChild("RaceTransformed")
		if transformed and transformed.Value then return end
		if CommE then pcall(function() CommE:FireServer("ActivateAbility") end) end
	end

	function F.TurnOnV4()
		local c = localPlayer.Character
		local energy = c and c:FindFirstChild("RaceEnergy")
		local transformed = c and c:FindFirstChild("RaceTransformed")
		if not energy or energy.Value < 1 or not transformed or transformed.Value then return end
		local bp = localPlayer:FindFirstChild("Backpack")
		local awakening = (c and c:FindFirstChild("Awakening")) or (bp and bp:FindFirstChild("Awakening"))
		if awakening and awakening:FindFirstChild("RemoteFunction") then
			pcall(function() awakening.RemoteFunction:InvokeServer(true) end)
		end
	end

	localPlayer.Idled:Connect(function()
		if not KaitunRunning then return end
		pcall(function()
			VirtualUser:CaptureController()
			VirtualUser:ClickButton2(Vector2.zero)
		end)
	end)

	-- Modules & Quest Helpers
	local HiddenModules = setmetatable({}, {
		__index = function(arg, arg2)
			local handlers = {
				Controller = function() return require(ReplicatedStorage.Controllers.BonusMomentsController) end,
				Guide = function() return require(ReplicatedStorage.BonusMomentsGuide) end,
				Map = function() return require(ReplicatedStorage.Definitions.Map) end,
				NpcList = function() return require(ReplicatedStorage.NPCManager.NPCList) end,
				Dialogues = function() return require(ReplicatedStorage.DialoguesList) end,
				RegisterAttack = function() return ReplicatedStorage.Modules.Net:WaitForChild("RE/RegisterAttack") end,
				RegisterHit = function() return require(ReplicatedStorage.Modules.Net):RemoteEvent("RegisterHit", true) end,
			}
			local ok, res = pcall(function() return handlers[arg2] and handlers[arg2]() end)
			local v6 = ok and res or nil
			if v6 then rawset(arg, arg2, v6) end
			return v6
		end
	})

	local HiddenQuests
	function F.IsSecretProgressComplete(value)
		return value == true or (type(value) == "table" and value.Completed == true)
	end

	function F.NormalizeSecretProgressName(value)
		return tostring(value or ""):lower():gsub("[^%w]", "")
	end

	function F.SecretQuestAutoSCProgressSea()
		return World.GetSeaNumber()
	end

	function F.GetHiddenProgress(force)
		local now = os.clock()
		local sea = F.SecretQuestAutoSCProgressSea()
		HiddenEvent.progressScanBySea = HiddenEvent.progressScanBySea or {}
		local scanned = HiddenEvent.progressScanBySea[sea] == true
		local minRetry = (HiddenEvent.progressLastAttempt and now - HiddenEvent.progressLastAttempt < 2.5) or false
		local refresh = false
		if not scanned then
			refresh = not minRetry and (not HiddenEvent.progressLastAttempt or now - HiddenEvent.progressLastAttempt >= 12)
		elseif force == true or (tonumber(HiddenEvent.checked) or 0) <= 0 then
			refresh = not minRetry
		elseif sea == 1 and (not HiddenEvent.progressLastSuccess or now - HiddenEvent.progressLastSuccess >= 15) then
			refresh = not minRetry
		elseif (HiddenEvent.progressLastError or "") ~= "" and now - (HiddenEvent.progressLastAttempt or 0) >= 15 then
			refresh = true
		end
		if refresh then
			HiddenEvent.checked = now
			HiddenEvent.progressLastAttempt = now
			local ok, result = pcall(function()
				return ReplicatedStorage.Modules.Net["RF/RequestBonusMomentReplication"]:InvokeServer({ Type = "GetMomentProgress" })
			end)
			if ok and type(result) == "table" and type(result.Data) == "table" then
				local previous = type(HiddenEvent.progress) == "table" and HiddenEvent.progress or {}
				local normalized = {}
				for k, value in pairs(result.Data) do
					local done = F.IsSecretProgressComplete(value) or F.IsSecretProgressComplete(previous[k])
					normalized[k] = done
					if done and not F.IsSecretProgressComplete(previous[k]) and tostring(k):sub(1, 5) == "Sea1/" then
						F.HiddenNotify((tostring(k):match("([^/]+)$") or tostring(k)) .. " completed", "done" .. tostring(k))
					end
				end
				for k, value in pairs(previous) do
					if F.IsSecretProgressComplete(value) then normalized[k] = true end
				end
				HiddenEvent.progress = normalized
				HiddenEvent.progressVersion = (HiddenEvent.progressVersion or 0) + 1
				HiddenEvent.progressScanBySea[sea] = true
				HiddenEvent.progressLastError = nil
				HiddenEvent.progressLastSuccess = now
			else
				HiddenEvent.progressLastError = ok and "No progress data" or tostring(result)
			end
		end
		return HiddenEvent.progress or {}
	end

	F.cachedSecretProgressTable, F.cachedSecretProgressVersion, F.cachedSecretProgressDone = nil, -1, 0
	function F.CountSecretDone(progress)
		progress = type(progress) == "table" and progress or {}
		local version = tonumber(HiddenEvent.progressVersion) or 0
		if progress == F.cachedSecretProgressTable and version == F.cachedSecretProgressVersion then
			return F.cachedSecretProgressDone
		end
		local completedNames = {}
		for progressKey, value in pairs(progress) do
			if F.IsSecretProgressComplete(value) then
				local keyText = tostring(progressKey)
				if keyText:sub(1, 5) == "Sea1/" then
					local leaf = keyText:match("([^/]+)$") or keyText
					completedNames[F.NormalizeSecretProgressName(leaf)] = true
				end
			end
		end
		local n, seen = 0, {}
		for _, quest in ipairs(HiddenQuests or {}) do
			if type(quest) == "table" and type(quest.Name) == "string" and quest.Name ~= "" then
				local normalizedName = F.NormalizeSecretProgressName(quest.Name)
				if not seen[normalizedName] then
					seen[normalizedName] = true
					local key = "Sea1/" .. tostring(quest.Island or "") .. "/" .. quest.Name
					if F.IsSecretProgressComplete(progress[key]) or completedNames[normalizedName] then
						n += 1
					end
				end
			end
		end
		F.cachedSecretProgressTable = progress
		F.cachedSecretProgressVersion = version
		F.cachedSecretProgressDone = math.min(n, 39)
		return F.cachedSecretProgressDone
	end

	function F.GetHiddenIsland(arg)
		HiddenEvent.islands = HiddenEvent.islands or {}
		if HiddenEvent.islands[arg] == nil then
			local m = HiddenModules.Map
			local v6 = m and m.findCurrentMap and m.findCurrentMap()
			local islands = v6 and v6.Islands or {}
			for _, island in pairs(islands) do
				if island.Index and island.Index.Key == arg then
					HiddenEvent.islands[arg] = island
				end
			end
		end
		return HiddenEvent.islands[arg]
	end

	function F.GetHiddenMoment(arg)
		local ctrl = HiddenModules.Controller
		if not ctrl or not ctrl.GetLoadedMoments then return nil end
		local ok, moments = pcall(function() return ctrl:GetLoadedMoments() end)
		return ok and type(moments) == "table" and moments[arg] or nil
	end

	function F.GetHiddenQuestDefinition(name)
		for _, quest in ipairs(HiddenQuests or {}) do
			if quest.Name == name then return quest end
		end
		return nil
	end

	function F.IsHiddenTaskLockValid(progress)
		local name = HiddenEvent.taskLock
		if not name then return false end
		local quest = F.GetHiddenQuestDefinition(name)
		if not quest then
			HiddenEvent.taskLock = nil; HiddenEvent.taskLockSince = nil; return false
		end
		local key = "Sea1/" .. quest.Island .. "/" .. quest.Name
		if progress and progress[key] == true then
			HiddenEvent.taskLock = nil; HiddenEvent.taskLockSince = nil; return false
		end
		local moment = F.GetHiddenMoment(name)
		if moment and moment.Active ~= false then
			HiddenEvent.taskLockSince = HiddenEvent.taskLockSince or tick()
			return true
		end
		if tick() - (HiddenEvent.taskLockSince or tick()) <= 15 then
			return true
		end
		HiddenEvent.taskLock = nil; HiddenEvent.taskLockSince = nil
		return false
	end

	function F.LockHiddenTask(name)
		if name and HiddenEvent.taskLock ~= name then
			HiddenEvent.taskLock = name
			HiddenEvent.taskLockSince = tick()
		end
	end

	function F.UnlockHiddenTask(name)
		if HiddenEvent.taskLock == name then
			HiddenEvent.taskLock = nil
			HiddenEvent.taskLockSince = nil
		end
	end

	function F.HiddenRelease()
		local anchored = HiddenEvent.anchored
		if anchored and anchored.Parent then
			pcall(function() anchored.Anchored = false end)
		end
		HiddenEvent.anchored = nil
	end

	function F.HiddenMove(arg)
		F.HiddenRelease()
		if F.isSQRunning() then
			F.ToTarget(arg)
		end
	end

	function F.HiddenGoTo(arg, arg2)
		if localPlayer:DistanceFromCharacter(arg) <= (arg2 or 8) then return true end
		F.HiddenMove(CFrame.new(arg))
		return false
	end

	function F.HiddenGoToIsland(arg)
		local v6 = F.GetHiddenIsland(arg)
		if not v6 then return false end
		F.SetHiddenStep("Travel to " .. arg)
		local position = (v6.TeleportPoints and v6.TeleportPoints[1] and v6.TeleportPoints[1].Position) or (v6.World and v6.World.Position)
		if not position then return false end
		local bestDist = nil
		local locs = workspace:FindFirstChild("_WorldOrigin") and workspace._WorldOrigin:FindFirstChild("Locations")
		if locs and v6.Reference and v6.World then
			for _, child in ipairs(locs:GetChildren()) do
				if child.Name == v6.Reference.Location then
					local magnitude = (child.Position - v6.World.Position).Magnitude
					if not bestDist or magnitude < bestDist then
						position = child.Position
						bestDist = magnitude
					end
				end
			end
		end
		return F.HiddenGoTo(position + Vector3.new(0, 30, 0), 150)
	end

	function F.HiddenHold(arg)
		local humanoidRootPart = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
		if not humanoidRootPart then return end
		if (humanoidRootPart.Position - arg.Position).Magnitude > 3 then
			F.HiddenMove(arg)
			return
		end
		if HiddenEvent.anchored ~= humanoidRootPart then
			humanoidRootPart.AssemblyLinearVelocity = Vector3.zero
			humanoidRootPart.Anchored = true
			HiddenEvent.anchored = humanoidRootPart
		end
		HiddenEvent.holdTime = tick()
	end

	function F.HiddenSettle(arg, arg2)
		if not F.HiddenGoTo(arg, arg2) then
			HiddenEvent.arrived = nil
			return false
		end
		F.HiddenHold(CFrame.new(arg))
		HiddenEvent.arrived = HiddenEvent.arrived or tick()
		if not CollectionService:HasTag(localPlayer, "Teleporting") then
			HiddenEvent.teleportTag = nil
		else
			HiddenEvent.teleportTag = HiddenEvent.teleportTag or tick()
		end
		local flag = tick() - HiddenEvent.arrived > 1.5
		if flag then
			flag = not HiddenEvent.teleportTag or (tick() - HiddenEvent.teleportTag > 6)
		end
		return flag
	end

	-- Dialogue
	F.HiddenDialoguePriority = {
		"not this time", "help hasan", "return the hat", "you're welcome",
		"hand over", "claim", "reward", "i'll get it", "accept",
		"let's go", "start", "yes", "sure", "okay", "go on",
		"continue", "so go get it back",
	}

	function F.PickHiddenDialogue(arg)
		local okDC, DialogueController = pcall(require, ReplicatedStorage.DialogueController)
		if not okDC or not DialogueController or not DialogueController.Active then return false end
		local ok, result = pcall(DialogueController.getActiveDialogue)
		local page = ok and result and result._pageStack and result._pageStack[#result._pageStack]
		if not page then return false end
		local options2 = page._options or {}
		if #options2 == 0 then
			pcall(DialogueController.advance)
			return false
		end
		arg = arg or {}
		for _, v7 in ipairs(arg) do
			for _, v8 in ipairs(options2) do
				local txt = string.lower(type(v8._text) == "table" and table.concat(v8._text, " ") or tostring(v8._text))
				if string.find(txt, string.lower(v7), 1, true) then
					pcall(DialogueController.select, v8)
					return true
				end
			end
		end
		return false
	end

	function F.AutoHiddenDialogue()
		if tick() < (HiddenEvent.talking or 0) then
			HiddenEvent.strayDialogue = nil
			return
		end
		if F.PickHiddenDialogue(F.HiddenDialoguePriority) then
			HiddenEvent.strayDialogue = nil
			return
		end
		local okDC, DialogueController = pcall(require, ReplicatedStorage.DialogueController)
		if not okDC or not DialogueController then return end
		local ok, result = pcall(DialogueController.getActiveDialogue)
		local page = DialogueController.Active and ok and result and result._pageStack and result._pageStack[#result._pageStack]
		if page and #(page._options or {}) > 0 and tick() > (HiddenEvent.dialogueBusy or 0) then
			HiddenEvent.strayDialogue = HiddenEvent.strayDialogue or tick()
			if tick() - HiddenEvent.strayDialogue > 1.5 then
				HiddenEvent.strayDialogue = nil
				pcall(DialogueController.close)
			end
		else
			HiddenEvent.strayDialogue = nil
		end
	end

	task.spawn(function()
		while true do
			if F.isSQRunning() then
				pcall(F.AutoHiddenDialogue)
				task.wait(0.4)
			else
				task.wait(0.5)
			end
		end
	end)

	function F.RunHiddenDialogue(arg, arg2)
		local okDC, DialogueController = pcall(require, ReplicatedStorage.DialogueController)
		if not okDC or not DialogueController then return false end
		local now = tick()
		HiddenEvent.dialogueBusy = tick() + (arg2 or 12) + 2
		local flag = false
		while true do
			task.wait(0.3)
			HiddenEvent.stallGrace = tick() + 20
			if F.PickHiddenDialogue(arg) then flag = true end
			if (flag and not DialogueController.Active) or tick() - now > (arg2 or 12) or not F.isSQRunning() then
				break
			end
		end
		if flag and DialogueController.Active then
			task.wait(1)
			pcall(DialogueController.close)
		end
		return flag
	end

	function F.GetHiddenDialogueKey(arg)
		local npcList = HiddenModules.NpcList
		local v6 = npcList and npcList.List and npcList.List[arg]
		local tbl9 = {}
		local function fn(arg2, arg3)
			if type(arg2) ~= "function" or tbl9[arg2] or arg3 > 3 then return nil end
			tbl9[arg2] = true
			local ok, result = pcall(debug.getconstants, arg2)
			for _, v8 in ipairs(ok and result or {}) do
				if type(v8) == "string" and HiddenModules.Dialogues and rawget(HiddenModules.Dialogues, v8) ~= nil then
					return v8
				end
			end
			local ok2, result2 = pcall(debug.getupvalues, arg2)
			for _, v9 in pairs(ok2 and result2 or {}) do
				local flag = fn(v9, arg3 + 1) or (type(v9) == "table" and fn(rawget(v9, "original"), arg3 + 1))
				if flag then return flag end
			end
		end
		return fn(v6 and v6.DialogueCallback, 0)
	end

	function F.TalkHiddenQuestNpc(arg, arg2)
		pcall(function()
			local v6 = HiddenModules.NpcList.List[arg].DialogueCallback()
			if type(v6) == "table" and type(v6.Get) == "function" then v6:Get() end
		end)
		task.wait(0.6)
		local v6 = F.GetHiddenDialogueKey(arg)
		if v6 and HiddenModules.Guide then pcall(HiddenModules.Guide.interactQuestGiver, v6) end
		return F.RunHiddenDialogue(arg2, 10)
	end

	function F.TalkHiddenNpc(arg, arg2)
		local okDC, DialogueController = pcall(require, ReplicatedStorage.DialogueController)
		if not okDC or not DialogueController then return false end
		HiddenEvent.talking = tick() + 25
		local function fn()
			local v6 = DialogueController.getActiveDialogue()
			return v6 and v6._pageStack and v6._pageStack[#v6._pageStack]
		end
		pcall(DialogueController.close)
		task.wait(0.3)
		pcall(function() task.spawn(pcall, DialogueController.start, HiddenModules.NpcList.List[arg].DialogueCallback()) end)
		local now = tick()
		local n = 0
		while tick() - now < 20 and n < #arg2 and F.isSQRunning() do
			task.wait(0.4)
			local v6 = fn()
			if v6 then
				local options2 = v6._options or {}
				if #options2 == 0 then
					pcall(DialogueController.advance)
				else
					local chosen = nil
					for _, v8 in ipairs(options2) do
						if table.concat(v8._text or {}, " ") == arg2[n + 1] then
							chosen = v8
						end
					end
					if chosen then
						n += 1
						pcall(DialogueController.select, chosen)
						task.wait(1)
					end
				end
			end
		end
		task.wait(1)
		pcall(DialogueController.close)
		return n == #arg2
	end

	-- Enemy, Weapon, & Hit helpers
	function F.IsHiddenEnemyMine(arg)
		local attribute = arg:GetAttribute("LocalEnemy")
		if attribute and attribute ~= localPlayer.Name then return false end
		local num = tonumber(arg:GetAttribute("BossEngagedWith"))
		if num and num ~= localPlayer.UserId and not arg:GetAttribute("BossIndicatorAwakened") then return false end
		return true
	end

	function F.IsHiddenTarget(arg)
		local humanoid = arg and arg.Parent and arg:FindFirstChildWhichIsA("Humanoid")
		return humanoid ~= nil and humanoid.Health > 0 and arg:FindFirstChild("HumanoidRootPart") ~= nil and F.IsHiddenEnemyMine(arg)
	end

	function F.FindHiddenEnemy(arg, arg2, arg3)
		local bestDist, best = math.huge, nil
		for _, child in ipairs(workspace.Enemies:GetChildren()) do
			if table.find(arg, child.Name) and F.IsHiddenTarget(child) and (child:GetPivot().Position - arg2).Magnitude <= arg3 then
				local d = localPlayer:DistanceFromCharacter(child:GetPivot().Position)
				if d < bestDist then bestDist = d; best = child end
			end
		end
		return best
	end

	function F.FindHiddenEnemyMatch(arg, arg2, arg3)
		local bestDist, best = math.huge, nil
		for _, child in ipairs(workspace.Enemies:GetChildren()) do
			if F.IsHiddenTarget(child) and (child:GetPivot().Position - arg2).Magnitude <= arg3 then
				for _, v7 in ipairs(arg) do
					if string.find(child.Name, v7, 1, true) then
						local d = localPlayer:DistanceFromCharacter(child:GetPivot().Position)
						if d < bestDist then bestDist = d; best = child end
						break
					end
				end
			end
		end
		return best
	end

	function F.EquipHiddenWeapon(arg, allowAutoBuy)
		local character = localPlayer.Character
		local v6 = F.NameWeapon(arg, true)
		if arg == "Blox Fruit" then
			local deadline = os.clock() + 0.45
			while not v6 and os.clock() < deadline do
				task.wait(0.08)
				v6 = F.NameWeapon(arg, true)
			end
		else
			if not v6 and os.clock() - (HiddenEvent.loadedWeapon or 0) > 5 then
				HiddenEvent.loadedWeapon = os.clock()
				for _, v7 in ipairs(F.GetInventoryItems()) do
					if v7.Type == arg then
						pcall(function() CommF:InvokeServer("LoadItem", v7.Name) end)
						task.wait(0.5)
						v6 = F.NameWeapon(arg, true)
						break
					end
				end
			end
		end

		if not v6 and arg == "Sword" and allowAutoBuy ~= false and os.clock() - (HiddenEvent.boughtSword or 0) > 30 then
			HiddenEvent.boughtSword = os.clock()
			pcall(function() CommF:InvokeServer("BuyItem", "Katana") end)
			task.wait(0.8)
			for _, v7 in ipairs(F.GetInventoryItems()) do
				if v7.Type == "Sword" then
					pcall(function() CommF:InvokeServer("LoadItem", v7.Name) end)
					task.wait(0.4)
					break
				end
			end
			v6 = F.NameWeapon(arg, true)
		end

		if not v6 and arg == "Gun" and allowAutoBuy ~= false and os.clock() - (HiddenEvent.boughtGun or 0) > 30 then
			HiddenEvent.boughtGun = os.clock()
			F.QuestNotify("Hidden", "Buying Slingshot for quest")
			pcall(function() CommF:InvokeServer("BuyItem", "Slingshot") end)
			task.wait(1)
			for _, v7 in ipairs(F.GetInventoryItems()) do
				if v7.Type == "Gun" then
					pcall(function() CommF:InvokeServer("LoadItem", v7.Name) end)
					task.wait(0.5)
					break
				end
			end
			v6 = F.NameWeapon(arg, true)
		end

		if v6 and character and v6.Parent ~= character then
			local humanoid = character:FindFirstChildOfClass("Humanoid")
			if humanoid then pcall(function() humanoid:EquipTool(v6) end) end
		end
		return v6
	end

	F.HiddenDodge = { untilTime = 0, target = nil, animations = {}, connection = nil, watching = false }
	function F.IsHiddenDodging() return F.HiddenDodge.target ~= nil and tick() < F.HiddenDodge.untilTime end
	function F.TriggerHiddenDodge(c)
		if F.HiddenDodge.target then
			F.HiddenDodge.untilTime = math.max(F.HiddenDodge.untilTime, tick() + math.clamp(c, 0.3, 8))
		end
	end

	function F.IsHiddenBoss(arg)
		if arg:GetAttribute("BossIndicatorAwakened") then return true end
		for _, v7 in ipairs(HiddenQuests or {}) do
			if v7.BossNames and table.find(v7.BossNames, arg.Name) then return true end
		end
		return false
	end

	function F.OnHiddenEnemyAnimation(track)
		if track.Looped then return end
		local animationId = track.Animation and track.Animation.AnimationId or ""
		local now = tick()
		local record = F.HiddenDodge.animations[animationId]
		if not record or now - record.since > 20 then
			record = { count = 0, since = now }
			F.HiddenDodge.animations[animationId] = record
		end
		record.count += 1
		if record.count > 4 then return end
		task.wait(0.05)
		if track.IsPlaying and track.Length >= 0.9 then
			F.TriggerHiddenDodge(track.Length / math.max(track.Speed, 0.1) + 0.3)
		end
	end

	function F.OnHiddenEnemySkill(object)
		if not F.HiddenDodge.target then return end
		if not object:IsA("BodyGyro") and not object:IsA("BodyPosition") and not string.find(object.Name, "KiBlast", 1, true) then
			return
		end
		local model = object.Parent
		while model and model.Parent ~= workspace.Enemies do model = model.Parent end
		local root = model and model:FindFirstChild("HumanoidRootPart")
		if not root then return end
		if model ~= F.HiddenDodge.target and localPlayer:DistanceFromCharacter(root.Position) > 70 then return end
		local startedAt = tick()
		F.TriggerHiddenDodge(1)
		while object.Parent and F.HiddenDodge.target and tick() - startedAt < 8 do
			F.TriggerHiddenDodge(0.5)
			task.wait(0.2)
		end
	end

	function F.StopHiddenDodge()
		if F.HiddenDodge.connection then
			pcall(function() F.HiddenDodge.connection:Disconnect() end)
			F.HiddenDodge.connection = nil
		end
		table.clear(F.HiddenDodge.animations)
		F.HiddenDodge.target = nil
		F.HiddenDodge.untilTime = 0
	end

	function F.WatchHiddenEnemy(target)
		if F.HiddenDodge.target == target then return end
		F.StopHiddenDodge()
		F.HiddenDodge.target = target
		local humanoid = target:FindFirstChildOfClass("Humanoid")
		if humanoid then humanoid = humanoid:FindFirstChildOfClass("Animator") or humanoid end
		if humanoid then F.HiddenDodge.connection = humanoid.AnimationPlayed:Connect(F.OnHiddenEnemyAnimation) end
		if not F.HiddenDodge.watching then
			F.HiddenDodge.watching = true
			workspace.Enemies.DescendantAdded:Connect(F.OnHiddenEnemySkill)
		end
	end

	function F.GetHiddenFarmCFrame(character)
		local root = character.HumanoidRootPart
		local height = HiddenEvent.farmHeight or 20
		if F.IsHiddenDodging() then
			height = height + (F.IsHiddenBoss(character) and 40 or 25)
		end
		return root.CFrame * CFrame.new(7, height, 0)
	end

	function F.KillHiddenEnemy(fighting)
		local now = tick()
		local isBoss = F.IsHiddenBoss(fighting)
		local maxSec = isBoss and 180 or 45
		HiddenEvent.fighting = fighting
		F.WatchHiddenEnemy(fighting)
		while F.isSQRunning() and F.IsHiddenTarget(fighting) and tick() - now <= maxSec do
			if not fighting:FindFirstChild("HumanoidRootPart") then break end
			F.SizePart(fighting)
			F.UsedualFlock()
			F.HiddenMove(F.GetHiddenFarmCFrame(fighting))
			F.SQ_ClickM1(fighting)
			task.wait()
		end
		HiddenEvent.fighting = nil
		F.StopHiddenDodge()
	end

	function F.ListenHiddenMoment(arg, arg2)
		return ReplicatedStorage.Remotes.BonusMomentsRemoteEvent.OnClientEvent:Connect(function(arg3, arg4, ...)
			if arg3 == arg then arg2(arg4, ...) end
		end)
	end

	function F.GetHiddenState(arg, arg2)
		HiddenEvent.states = HiddenEvent.states or {}
		local tbl9 = HiddenEvent.states[arg]
		if not tbl9 then
			tbl9 = {}
			HiddenEvent.states[arg] = tbl9
			F.ListenHiddenMoment(arg, function(arg3, ...)
				local packed = table.pack(...)
				arg2(tbl9, arg3, table.unpack(packed, 1, packed.n))
			end)
		end
		return tbl9
	end

	function F.HitHiddenPart(arg)
		if not arg or not arg.Parent then return end
		if localPlayer:DistanceFromCharacter(arg.Position) > 12 then
			F.HiddenMove(arg.CFrame * CFrame.new(0, 0, 6))
			return
		end
		local hrp = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
		if hrp then F.HiddenHold(hrp.CFrame) end
		local tool = F.EquipHiddenWeapon("Melee")
		if os.clock() - (HiddenEvent.lastHit or 0) >= 0.4 then
			HiddenEvent.lastHit = os.clock()
			if tool then pcall(function() tool:Activate() end) end
			pcall(function() HiddenModules.RegisterAttack:FireServer(0.3) end)
			pcall(function() HiddenModules.RegisterHit:FireServer(arg) end)
		end
	end

	function F.AttackHiddenSpot(arg)
		if not arg or not arg.Parent then return end
		if localPlayer:DistanceFromCharacter(arg.Position) > 10 then
			F.HiddenMove(arg.CFrame * CFrame.new(0, 4, 4))
			return
		end
		F.HiddenHold(arg.CFrame * CFrame.new(0, 4, 4))
		local tool = F.EquipHiddenWeapon("Melee")
		if os.clock() - (HiddenEvent.lastHit or 0) >= 0.4 then
			HiddenEvent.lastHit = os.clock()
			if tool then pcall(function() tool:Activate() end) end
			pcall(function() HiddenModules.RegisterAttack:FireServer(0.3) end)
			pcall(function() HiddenModules.RegisterHit:FireServer(arg) end)
		end
	end

	function F.HitHiddenTriggers(arg, arg2)
		local bestDist, bestPart = nil, nil
		for _, v8 in ipairs(arg or {}) do
			if v8 then
				local descendants = F.HiddenGetDescendantsCached(v8, true)
				table.insert(descendants, v8)
				for _, descendant in ipairs(descendants) do
					if descendant:IsA("BasePart") and descendant:HasTag("M1HitRegistry") and (arg2 or descendant.Transparency < 1) then
						local d = localPlayer:DistanceFromCharacter(descendant.Position)
						if not bestDist or d < bestDist then
							bestDist = d; bestPart = descendant
						end
					end
				end
			end
		end
		if bestPart then F.HitHiddenPart(bestPart); return true end
		return false
	end

	function F.FindTaggedPartNear(arg, arg2)
		for _, v6 in ipairs(CollectionService:GetTagged("M1HitRegistry")) do
			if (v6.Position - arg).Magnitude <= arg2 then return v6 end
		end
	end

	function F.FindTaggedPartIn(arg)
		if not arg then return nil end
		local bestDist, best = nil, nil
		for _, v8 in ipairs(CollectionService:GetTagged("M1HitRegistry")) do
			if v8:IsDescendantOf(arg) then
				local d = localPlayer:DistanceFromCharacter(v8.Position)
				if not bestDist or d < bestDist then bestDist = d; best = v8 end
			end
		end
		return best
	end

	function F.GetPrisonLocation(arg)
		local prison = workspace.Map:FindFirstChild("Prison")
		local locs = prison and prison:FindFirstChild("BonusMoment_Locations", true)
		local item = locs and locs:FindFirstChild(arg, true)
		return item and item:GetPivot().Position
	end

	function F.FindHiddenPromptNear(arg, arg2, arg3)
		local bestDist, best = nil, nil
		for _, v11 in ipairs(arg or {}) do
			if v11 then
				for _, descendant in ipairs(F.HiddenGetDescendantsCached(v11)) do
					if descendant:IsA("ProximityPrompt") and descendant.Enabled then
						local parent = descendant.Parent
						local wp = parent and ((parent:IsA("Attachment") and parent.WorldPosition) or (parent:IsA("BasePart") and parent.Position) or (parent:IsA("Model") and parent:GetPivot().Position))
						local mag = wp and (wp - arg2).Magnitude
						if mag and mag <= arg3 and (not bestDist or mag < bestDist) then
							bestDist = mag; best = descendant
						end
					end
				end
			end
		end
		return best
	end

	function F.HoldHiddenPrompt(arg)
		if not pcall(function()
			arg:InputHoldBegin()
			task.wait(arg.HoldDuration + 0.35)
			arg:InputHoldEnd()
		end) and type(fireproximityprompt) == "function" then
			pcall(fireproximityprompt, arg, arg.HoldDuration + 0.35)
		end
	end

	function F.GetNpcPosition(arg)
		local npcs = workspace:FindFirstChild("NPCs")
		local repNpcs = ReplicatedStorage:FindFirstChild("NPCs")
		local v6 = (npcs and npcs:FindFirstChild(arg)) or (repNpcs and repNpcs:FindFirstChild(arg))
		if v6 then return v6:GetPivot().Position end
		local okM, npcMgr = pcall(require, ReplicatedStorage:FindFirstChild("NPCManager"))
		local v7 = okM and npcMgr and npcMgr.getNPCsByName and npcMgr.getNPCsByName(arg)[1]
		local instance = v7 and v7._modelState and v7._modelState._instance
		return instance and instance:GetPivot().Position
	end

	function F.FindHiddenNpc(arg, arg2)
		for _, folder in ipairs({ workspace:FindFirstChild("NPCs"), ReplicatedStorage:FindFirstChild("NPCs") }) do
			if folder then
				for _, child in ipairs(folder:GetChildren()) do
					if child:IsA("Model") and (child:GetPivot().Position - arg).Magnitude <= arg2 then
						return child
					end
				end
			end
		end
	end

	function F.SecretQuestSendMobileTouchTap(x, y, holdDuration)
		if not VirtualInputManager or type(VirtualInputManager.SendTouchEvent) ~= "function" then
			return false
		end
		local ok1 = pcall(function() VirtualInputManager:SendTouchEvent(0, Enum.UserInputState.Begin.Value, x, y) end)
		if not ok1 then return false end
		task.wait(math.max(0.01, tonumber(holdDuration) or 0.04))
		local ok2 = pcall(function() VirtualInputManager:SendTouchEvent(0, Enum.UserInputState.End.Value, x, y) end)
		return ok2
	end

	-- Materials & Fishing (Chef's Kiss)
	F.HiddenMaterialMobs = {
		["Yeti Fur"] = { mobs = { "Snow Bandit", "Snowman" }, center = Vector3.new(1350, 60, -1300) },
		Leather = { mobs = { "Brute", "Pirate" }, center = Vector3.new(-1436, 28, 4357) },
		["Scrap Metal"] = { mobs = { "Brute", "Pirate" }, center = Vector3.new(-1436, 28, 4357) },
		["Magma Ore"] = { mobs = { "Military Soldier", "Military Spy" }, center = Vector3.new(-5300, 20, 8500) },
		["Angel Wings"] = { mobs = { "Shanda" }, center = Vector3.new(-7783, 5576, -519) },
		["Fish Tail"] = { mobs = { "Fishman Warrior", "Fishman Commando" }, center = Vector3.new(61000, 23, 1300) },
	}

	function F.CountHiddenMaterial(arg)
		local n = 0
		for _, v9 in ipairs(F.GetInventoryItems() or {}) do
			if tostring(v9.Name) == arg then
				n = tonumber(v9.Count) or tonumber(v9.Amount) or 1
			end
		end
		return n
	end

	function F.FarmHiddenMaterial(arg, arg2)
		local v6 = F.HiddenMaterialMobs[arg]
		if not v6 then return end
		arg2 = arg2 or 1
		local now, now2, str2 = tick(), tick(), "Farm " .. arg
		while F.isSQRunning() do
			local center = v6.center
			if arg == "Angel Wings" then
				pcall(function()
					local spawnFolder = ReplicatedStorage:FindFirstChild("FortBuilderReplicatedSpawnPositionsFolder")
					local marker = spawnFolder and spawnFolder:FindFirstChild("Shanda")
					if marker then center = marker:GetPivot().Position end
				end)
			end
			local v7 = F.FindHiddenEnemy(v6.mobs, center, 1500)
			if not v7 then
				F.HiddenGoTo(center, 120)
				str2 = "Look for " .. v6.mobs[1] .. " to farm " .. arg
				task.wait(0.2)
			else
				str2 = "Farm " .. arg .. " from " .. v7.Name
				HiddenEvent.stallGrace = tick() + 20
				F.SizePart(v7)
				F.UsedualFlock()
				F.HiddenMove(F.GetHiddenFarmCFrame(v7))
				F.SQ_ClickM1(v7)
				task.wait()
			end
			if tick() - now2 > 4 then
				now2 = tick()
				if F.CountHiddenMaterial(arg) >= arg2 then break end
			end
			if tick() - now > 45 then break end
		end
		return str2
	end

	function F.FindHiddenWaterSpot()
		local hrp = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
		if not hrp then return end
		local okW, GetWaterHeightAtLocation = pcall(require, ReplicatedStorage.Util.GetWaterHeightAtLocation)
		if not okW or type(GetWaterHeightAtLocation) ~= "function" then return end
		local raycastParams = RaycastParams.new()
		raycastParams.FilterType = Enum.RaycastFilterType.Exclude
		raycastParams.FilterDescendantsInstances = { localPlayer.Character, workspace.Characters, workspace.Enemies }
		local function fn(arg)
			local ok, res = pcall(GetWaterHeightAtLocation, arg)
			return ok and tonumber(res)
		end
		local function fn2(arg, arg2)
			local hit = workspace:Raycast(Vector3.new(arg.X, arg2 + 200, arg.Z), Vector3.new(0, -500, 0), raycastParams)
			return hit and hit.Position or nil
		end
		for i_ = 15, 400, 15 do
			for i_2 = 0, 11 do
				local rad = math.rad(i_2 * 30)
				local vec = Vector3.new(math.cos(rad), 0, math.sin(rad))
				local n = hrp.Position + vec * i_
				local v7 = fn(n)
				if v7 then
					local v8 = fn2(n, v7)
					if v8 and v8.Y >= v7 - 1 then
						local n3 = n + vec * 14
						local v9 = fn(n3)
						local v10 = v9 and fn2(n3, v9)
						if v9 and (not v10 or v10.Y < v9 - 2) then
							return Vector3.new(v8.X, v8.Y + 3, v8.Z), Vector3.new(n3.X, v9, n3.Z)
						end
					end
				end
			end
		end
	end

	function F.TalkFishermanDialogue(arg, arg2, arg3)
		local okDC, DialogueController = pcall(require, ReplicatedStorage.DialogueController)
		if not okDC or not DialogueController then return false end
		HiddenEvent.dialogueBusy = tick() + (arg3 or 20) + 4
		pcall(DialogueController.close)
		task.wait(0.4)
		local fisherman = HiddenModules.NpcList and HiddenModules.NpcList.List and HiddenModules.NpcList.List.Fisherman
		if not fisherman then return false end
		local ok, result = pcall(fisherman.DialogueCallback)
		if not ok or not result then return false end
		task.spawn(pcall, DialogueController.start, result)
		local now, n = tick(), 1
		while F.isSQRunning() do
			task.wait(0.4)
			local ok2, result2 = pcall(DialogueController.getActiveDialogue)
			local page = ok2 and result2 and result2._pageStack and result2._pageStack[#result2._pageStack]
			if page then
				local options2 = page._options or {}
				if #options2 == 0 then
					pcall(DialogueController.advance)
				else
					local chosen = nil
					for _, v7 in ipairs(options2) do
						local v8 = string.lower(type(v7._text) == "table" and table.concat(v7._text, " ") or tostring(v7._text))
						for _, v10 in ipairs(arg or {}) do
							if not chosen and string.find(v8, string.lower(v10), 1, true) then chosen = v7 end
						end
					end
					pcall(DialogueController.select, chosen or options2[1])
					n += 1
				end
			end
			if (arg2 and arg2()) or n > 6 or tick() - now > (arg3 or 15) then break end
		end
		task.wait(0.5)
		pcall(DialogueController.close)
		return (arg2 and arg2()) or true
	end

	function F.GoToFisherman()
		local npcs = workspace:FindFirstChild("NPCs")
		local fisherman = npcs and npcs:FindFirstChild("Fisherman")
		local pos = fisherman and fisherman:GetPivot().Position or Vector3.new(1065, 6, -1083)
		if localPlayer:DistanceFromCharacter(pos) <= 12 then return true end
		return F.HiddenSettle(pos + Vector3.new(0, 1.5, 4), 10)
	end

	function F.CountFishingBait(arg)
		for _, v7 in ipairs(F.GetInventoryItems() or {}) do
			if tostring(v7.Name) == arg then
				return tonumber(v7.Count) or tonumber(v7.Amount) or 1
			end
		end
		return 0
	end

	function F.BuyHiddenFishingGear(arg)
		local selectBait = arg or Settings["Select Bait"] or "Basic Bait"
		if F.DetectRod() and F.CountFishingBait(selectBait) > 0 then return true end
		if not F.GoToFisherman() then return false end
		if tick() - (HiddenEvent.rodAsked or 0) < 20 then return F.DetectRod() ~= nil end
		HiddenEvent.rodAsked = tick()
		if not F.DetectRod() then
			F.TalkFishermanDialogue({ "Thanks" }, function() return F.DetectRod() ~= nil end, 15)
		end
		if F.DetectRod() and F.CountFishingBait(selectBait) <= 0 then
			local prev = F.CountFishingBait(selectBait)
			F.TalkFishermanDialogue({ "Bait", selectBait, "Craft", "Buy", "Confirm", "Yes" }, function() return F.CountFishingBait(selectBait) > prev end, 20)
		end
		return F.DetectRod() ~= nil
	end

	function F.RunHiddenFishing()
		if not F.DetectRod() then
			if not F.BuyHiddenFishingGear() then return "Get a Fishing Rod from the Fisherman" end
			F.DetectRod()
		end
		local selectBait = Settings["Select Bait"] or "Basic Bait"
		local fishingData = localPlayer.Data:FindFirstChild("FishingData")
		local selectedBait = fishingData and fishingData:GetAttribute("SelectedBait")
		if not selectedBait or selectedBait == "None" then
			if F.CountFishingBait(selectBait) > 0 then
				pcall(function() CommF:InvokeServer("LoadItem", selectBait, { "Usables" }) end)
				task.wait(0.5)
			elseif not F.BuyHiddenFishingGear(selectBait) then
				return "Buy fishing bait from Fisherman"
			end
		end
		if HiddenEvent.fishSpot and tick() - (HiddenEvent.fishSpotAt or 0) > 120 then
			HiddenEvent.fishSpot = nil
		end
		if not HiddenEvent.fishSpot then
			HiddenEvent.fishSpot, HiddenEvent.fishWater = F.FindHiddenWaterSpot()
			HiddenEvent.fishSpotAt = tick()
		end
		local fishSpot2 = HiddenEvent.fishSpot
		if not fishSpot2 then return "Looking for shore to fish" end
		if localPlayer:DistanceFromCharacter(fishSpot2) > 10 then
			F.HiddenMove(CFrame.new(fishSpot2, HiddenEvent.fishWater or fishSpot2 + Vector3.new(0, 0, 5)))
			return "Go to shore to fish"
		end
		F.HiddenHold(CFrame.new(fishSpot2, HiddenEvent.fishWater or fishSpot2 + Vector3.new(0, 0, 5)))
		pcall(F.RunFishingCycle)
		task.wait(0.4)
		return "Fishing for Chef's Kiss"
	end

	function F.GetHiddenFishCount()
		local tbl9, n = {}, 0
		local fishRep = ReplicatedStorage:FindFirstChild("FishReplicated")
		local fishData = fishRep and fishRep:FindFirstChild("FishData")
		if not fishData then return 0 end
		for _, child in ipairs(fishData:GetChildren()) do tbl9[child.Name] = true end
		for _, v9 in ipairs(F.GetInventoryItems() or {}) do
			if tbl9[tostring(v9.Name)] then n += tonumber(v9.Count) or 1 end
		end
		return n
	end

	function F.PrepareHiddenChef(arg)
		if arg["Sea1/Pirate Village/Chef's Kiss"] == true then return end
		if F.CountHiddenMaterial("Yeti Fur") < 1 then
			HiddenEvent.current = "Chef's Kiss"
			HiddenEvent.prepUntil = tick() + 60
			F.SetHiddenStep(F.FarmHiddenMaterial("Yeti Fur", 1) or "Farm Yeti Fur for Chef's Kiss")
			return true
		end
		if F.GetHiddenFishCount() < 1 then
			HiddenEvent.current = "Chef's Kiss"
			HiddenEvent.prepUntil = tick() + 60
			F.SetHiddenStep(F.RunHiddenFishing() or "Fishing for Chef's Kiss")
			return true
		end
		HiddenEvent.prepUntil = nil
	end

	function F.GatherChefIngredients()
		local text = HiddenEvent.chefMissing and HiddenEvent.chefMissing.text or ""
		local low = string.lower(text)
		for k in pairs(F.HiddenMaterialMobs) do
			if string.find(text, k, 1, true) and F.CountHiddenMaterial(k) < 1 then
				local v7 = F.FarmHiddenMaterial(k)
				if v7 then return v7 end
			end
		end
		local needFish = string.find(low, "fish", 1, true) ~= nil
		if not needFish then
			local fishRep = ReplicatedStorage:FindFirstChild("FishReplicated")
			local fishData = fishRep and fishRep:FindFirstChild("FishData")
			if fishData then
				for _, child in ipairs(fishData:GetChildren()) do
					if string.find(text, child.Name, 1, true) then needFish = true; break end
				end
			end
		end
		if needFish then
			local v7 = F.RunHiddenFishing()
			if v7 then return v7 end
		end
		if string.find(low, "material", 1, true) or string.find(low, "ingredient", 1, true) then
			for k in pairs(F.HiddenMaterialMobs) do
				if F.CountHiddenMaterial(k) > 0 then return end
			end
			local v7 = F.FarmHiddenMaterial("Yeti Fur", 1)
			if v7 then return v7 end
		end
	end

	-- Fruit & Gun & Skill helpers for Statues / Bells
	function F.FaceHiddenTarget(arg)
		local hrp = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
		if not hrp then return end
		hrp.CFrame = CFrame.lookAt(hrp.Position, Vector3.new(arg.X, hrp.Position.Y, arg.Z))
		if workspace.CurrentCamera then
			workspace.CurrentCamera.CFrame = CFrame.lookAt(hrp.Position + Vector3.new(0, 2, 0), arg)
		end
	end

	function F.GetHiddenFruitM1()
		local v6 = F.NameWeapon("Blox Fruit")
		local c = localPlayer.Character
		local bp = localPlayer:FindFirstChild("Backpack")
		if v6 then v6 = (c and c:FindFirstChild(v6)) or (bp and bp:FindFirstChild(v6)) end
		return v6
	end

	function F.FindHiddenFruitTool()
		for _, container in ipairs({ localPlayer:FindFirstChild("Backpack"), localPlayer.Character }) do
			if container then
				for _, child in ipairs(container:GetChildren()) do
					if child:IsA("Tool") and child:FindFirstChild("EatRemote") then return child end
				end
			end
		end
	end

	function F.EnsureHiddenFruit(arg)
		if F.GetHiddenFruitM1() then return true end
		if localPlayer.Data.DevilFruit.Value ~= "" then
			return false, "your eaten fruit has no M1 attack"
		end
		local v6 = F.FindHiddenFruitTool()
		local prevPause = PAUSE_AUTO_STORE
		PAUSE_AUTO_STORE = true
		local okRes, errRes = pcall(function()
			if not v6 then
				local v7 = F.TakeFruitInventory()
				if not v7 then return false, "no fodder Blox Fruit (<1M) in inventory" end
				CommF:InvokeServer("LoadFruit", v7)
				local now = tick()
				while tick() - now <= 4 do
					task.wait(0.3)
					v6 = F.FindHiddenFruitTool()
					if v6 then break end
				end
				if not v6 then return false, "could not load Blox Fruit" end
			end
			local hum = localPlayer.Character and localPlayer.Character:FindFirstChildOfClass("Humanoid")
			if hum then pcall(function() hum:EquipTool(v6) end) end
			task.wait(0.4)
			local eatRemote = v6:FindFirstChild("EatRemote")
			if eatRemote then pcall(function() eatRemote:InvokeServer("Eat") end) end
			local now = tick()
			while tick() - now <= 4 do
				task.wait(0.3)
				if localPlayer.Data.DevilFruit.Value ~= "" then break end
			end
			return localPlayer.Data.DevilFruit.Value ~= ""
		end)
		PAUSE_AUTO_STORE = prevPause
		if not okRes or errRes == false or localPlayer.Data.DevilFruit.Value == "" then
			return false, type(errRes) == "string" and errRes or "could not eat Blox Fruit"
		end
		task.wait(1.5)
		if not F.GetHiddenFruitM1() then return false, "eaten fruit has no M1 tool" end
		return true
	end

	function F.UseHiddenSkillAt(arg, fastMode)
		local fruitTool = F.EquipHiddenWeapon("Blox Fruit", false)
		if not fruitTool then return false, "no_fruit_tool" end
		local fruitName = ""
		pcall(function() fruitName = tostring(localPlayer.Data.DevilFruit.Value) end)
		if fruitName == "" then return false, "no_eaten_fruit" end
		local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
		local mainGui = playerGui and playerGui:FindFirstChild("Main")
		local skillsRoot = mainGui and mainGui:FindFirstChild("Skills")
		local skills = skillsRoot and skillsRoot:FindFirstChild(fruitName)
		if skillsRoot and not skills then
			local function norm(val) return string.lower((tostring(val or ""):gsub("[%s%-]+", ""))) end
			local activeKey = norm(fruitName)
			for _, candidate in ipairs(skillsRoot:GetChildren()) do
				local key = norm(candidate.Name)
				if key == activeKey or key:sub(1, #activeKey) == activeKey or activeKey:sub(1, #key) == key then
					skills = candidate; break
				end
			end
		end
		local chosenKey, hasControls = nil, false
		for _, k in ipairs({ "Z", "X", "C", "V" }) do
			local btn = skills and skills:FindFirstChild(k)
			if btn then
				hasControls = true
				local title = btn:FindFirstChild("Title")
				local cooldown = btn:FindFirstChild("Cooldown")
				if (not title or not title:IsA("TextLabel") or title.TextColor3.R > 0.9) and (not cooldown or cooldown.Size.X.Scale <= 0) then
					chosenKey = k; break
				end
			end
		end
		if not chosenKey and not hasControls then
			HiddenEvent.skillIndex = (HiddenEvent.skillIndex or 0) % 4 + 1
			chosenKey = ({ "Z", "X", "C", "V" })[HiddenEvent.skillIndex]
		end
		if not chosenKey then task.wait(fastMode and 0.12 or 0.5); return true end
		F.FaceHiddenTarget(arg.Position)
		pcall(function() VirtualInputManager:SendKeyEvent(true, chosenKey, false, game) end)
		task.wait(0.1)
		pcall(function() VirtualInputManager:SendKeyEvent(false, chosenKey, false, game) end)
		task.wait(fastMode and 0.12 or 1.5)
		return true
	end

	function F.ShootHiddenGunAt(arg, allowAutoBuy, fastMode)
		local Gun = F.EquipHiddenWeapon("Gun", allowAutoBuy)
		if not Gun then return false end
		F.FaceHiddenTarget(arg.Position)
		task.wait(fastMode and 0.015 or 0.1)
		local camera = workspace.CurrentCamera
		if not camera then return false end
		local point = camera:WorldToViewportPoint(arg.Position)
		local shootGun
		pcall(function() shootGun = _getupvalues(require(ReplicatedStorage.Controllers.CombatController).Attack)[9] end)
		local shotSent = false
		if type(shootGun) == "function" and debug.info(shootGun, "n") == "shootGun" and Gun.Parent == localPlayer.Character then
			local guiInset = GuiService:GetGuiInset()
			shotSent = pcall(shootGun, Gun, {
				UserInputType = Enum.UserInputType.Touch,
				Position = Vector3.new(point.X - guiInset.X, point.Y - guiInset.Y, 0),
			})
		end
		if not shotSent then
			if not pcall(function() Gun:Activate() end) then return false end
		end
		task.wait(fastMode and 0.12 or 1.2)
		return true
	end

	-- Special Quest Implementations
	function F.HoistHiddenFlag(arg, arg2)
		local hrp = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
		if not hrp then return end
		local tbl9, flag = {}, false
		local connFlag = F.ListenHiddenMoment("Fortress Flagpole", function(arg3, arg4, arg5, arg6)
			if arg3 == "Shell" and typeof(arg4) == "Vector3" then
				table.insert(tbl9, { position = arg4, time = tick() + (arg5 or 1.4), radius = arg6 or 9 })
			elseif arg3 == "Completed" then
				flag = true
			end
		end)
		arg:FireServer("Hoist")
		local now, v7 = tick(), arg2
		while F.isSQRunning() and not flag and tick() - now < 100 and hrp.Parent do
			task.wait(0.05)
			local danger = false
			for _, v8 in ipairs(tbl9) do
				local vec = Vector3.new(v7.X - v8.position.X, 0, v7.Z - v8.position.Z)
				if tick() < (v8.time + 0.5) and vec.Magnitude < (v8.radius + 4) then
					danger = true; break
				end
			end
			if danger then
				local bestClearance = nil
				for i_ = 0, 330, 30 do
					for _, rad in ipairs({ 2, 7, 12, 15 }) do
						local n = arg2 + Vector3.new(math.cos(math.rad(i_)) * rad, 0, math.sin(math.rad(i_)) * rad)
						local minClear = math.huge
						for _, v13 in ipairs(tbl9) do
							if tick() < (v13.time + 0.5) then
								minClear = math.min(minClear, Vector3.new(n.X - v13.position.X, 0, n.Z - v13.position.Z).Magnitude - v13.radius)
							end
						end
						if not bestClearance or minClear > bestClearance then bestClearance = minClear; v7 = n end
					end
				end
			end
			if (hrp.Position - v7).Magnitude > 1.5 then hrp.CFrame = CFrame.new(v7) end
			hrp.AssemblyLinearVelocity = Vector3.zero
			for i_ = #tbl9, 1, -1 do
				if tbl9[i_].time + 1.5 < tick() then table.remove(tbl9, i_) end
			end
		end
		pcall(function() connFlag:Disconnect() end)
		HiddenEvent.checked = 0
	end

	function F.RunHiddenTempleIntel(arg)
		local v6 = F.GetHiddenState("Temple Intel", function(arg2, arg3, arg4, arg5)
			if arg3 == "Reveal" then
				arg2.revealed = tick(); arg2.solved = arg5 == true
			elseif arg3 == "Storm" then
				arg2.storm = arg4 == true
			elseif arg3 == "Clear" or arg3 == "Dropped" then
				arg2.storm = false; arg2.solved = false; arg2.carrying = false
			end
		end)
		if not rawget(arg, "HiddenGuard") then
			local fireServer = arg.FireServer
			arg.HiddenGuard = true
			arg.FireServer = function(arg2, arg3, ...)
				if arg3 == "Struck" then return end
				return fireServer(arg2, arg3, ...)
			end
		end
		if v6.carrying or v6.storm then
			local v7 = F.GetNpcPosition("Sky Quest Giver 2")
			if v7 and F.HiddenSettle(v7 + Vector3.new(0, 1.5, 4), 10) then
				F.TalkHiddenNpc("Sky Quest Giver 2", { "The old temple", "Hand over the Intel" })
				HiddenEvent.checked = 0; v6.carrying = false
			end
			return "Bring Intel back"
		end
		if not v6.revealed or tick() - v6.revealed > 6 then
			if F.HiddenSettle(Vector3.new(-7389.5, 5599, 339) + Vector3.new(0, 6, 0), 10) then
				if tick() - HiddenEvent.arrived > 9 then
					HiddenEvent.arrived = nil
					local v7 = F.GetNpcPosition("Sky Quest Giver 2")
					local now = tick()
					while F.isSQRunning() and tick() - now < 60 do
						task.wait(0.3)
						if v7 and F.HiddenSettle(v7 + Vector3.new(0, 1.5, 4), 10) then
							F.TalkHiddenNpc("Sky Quest Giver 2", { "The old temple", "I'll get it" })
							return "Accept Temple Intel"
						end
					end
					return "Accept Temple Intel"
				end
			end
			return "Enter old temple"
		end
		if not F.HiddenSettle(Vector3.new(-7389.5, 5599, 339) + Vector3.new(0, 6, 0), 10) then
			HiddenEvent.stallGrace = tick() + 5
			return "Return to old temple"
		end
		if not v6.solved then
			arg:FireServer("Solved"); task.wait(2); return "Turn temple coils"
		end
		if arg:InvokeServer("TakeIntel") == true then
			v6.carrying = true
		end
		return "Take Intel"
	end

	function F.RunHiddenLookout(arg)
		local response = arg:InvokeServer("StartAttempt")
		if type(response) ~= "table" or type(response.Token) ~= "string" or type(response.Manifest) ~= "table" then
			return "Captain not ready", true
		end
		while F.isSQRunning() do
			F.SetHiddenStep("Lookout round " .. tostring(response.Round) .. "/4")
			local now, response2 = tick(), nil
			while F.isSQRunning() do
				local res = arg:InvokeServer("ObservationFinished", response.Token)
				if type(res) ~= "table" then response2 = nil; break end
				if res.Ready == false then
					task.wait(math.clamp(tonumber(res.RetryAfter) or 1, 0.2, 5))
					if tick() - now > 120 then break end
				else
					response2 = res; break
				end
			end
			if not response2 then
				pcall(function() arg:InvokeServer("AbortAttempt", response.Token) end)
				return "Lookout failed, retrying", true
			end
			local n = 0
			for _, v6 in ipairs(response.Manifest) do
				if v6.Boat == response2.TargetBoat and v6.FlagColor == response2.TargetFlagColor then n += 1 end
			end
			local response3 = arg:InvokeServer("SubmitAnswer", response.Token, n)
			if type(response3) ~= "table" then return "Lookout rejected", true end
			if response3.Correct ~= true then
				if type(response3.FinaleToken) == "string" then arg:InvokeServer("FinishFinale", response3.FinaleToken) end
				return "Lookout miscount, retrying"
			end
			if type(response3.NextRound) == "table" and type(response3.NextRound.Token) == "string" then
				response = response3.NextRound; task.wait(1.25)
			else
				if type(response3.FinaleToken) == "string" then arg:InvokeServer("FinishFinale", response3.FinaleToken) end
				if HiddenModules.Guide then pcall(HiddenModules.Guide.interactQuestGiver, "TravelDressrosa") end
				HiddenEvent.checked = 0
				return "Lookout duty complete"
			end
		end
		return "Lookout stopped"
	end

	function F.BuildHiddenSnowman(arg)
		if not F.HiddenSettle(Vector3.new(1300, 60, -1450), 40) then return "Go to Frozen Village" end
		local tbl9, flag = {}, false
		local Snowman = F.ListenHiddenMoment("Snowman", function(arg2, arg3)
			if arg2 == "Setup" and type(arg3) == "table" then
				for k, v6 in pairs(arg3) do tbl9[k] = v6 end
			elseif arg2 == "Alive" then
				flag = true
			end
		end)
		arg:FireServer("Init"); task.wait(3)
		if not next(tbl9) then Snowman:Disconnect(); return "Waiting for snow piles", true end
		local hrp = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
		local snowmanBallRemote = ReplicatedStorage.Remotes:FindFirstChild("SnowmanBallRemote")
		local snowmanStackRemote = ReplicatedStorage.Remotes:FindFirstChild("SnowmanStackRemote")
		if not hrp or not snowmanBallRemote or not snowmanStackRemote then Snowman:Disconnect(); return "Waiting for snowman remotes", true end
		local tbl10, tbl11 = {}, {}
		HiddenEvent.snowSequence = (HiddenEvent.snowSequence or 0) + 1000
		local function fn()
			HiddenEvent.snowSequence = HiddenEvent.snowSequence + 1
			local tbl12 = {}
			for _, v7 in ipairs(tbl10) do table.insert(tbl12, { i = v7.i, c = v7.c, d = v7.d }) end
			snowmanBallRemote:FireServer(HiddenEvent.snowSequence, tbl12)
		end
		local function fn2(arg2)
			local now = tick(); HiddenEvent.arrived = nil
			while F.isSQRunning() and tick() - now < 60 do
				task.wait(0.1); fn()
				if F.HiddenSettle(arg2, 8) then return true end
			end
		end
		local n, cframe = 0, nil
		for k, v6 in pairs(tbl9) do
			if not F.isSQRunning() or not fn2(v6.Position + Vector3.new(0, 3, 0)) then break end
			F.SetHiddenStep("Roll snowball " .. (n + 1) .. "/3")
			arg:FireServer("GrabSnowball", k); n += 1
			local tbl12 = { i = n, c = hrp.CFrame, d = 5 }
			table.insert(tbl10, tbl12)
			local lv = hrp.CFrame.LookVector * Vector3.new(1, 0, 1)
			local dir = lv.Magnitude < 0.1 and Vector3.new(0, 0, -1) or lv.Unit
			for i_ = 3.5, 315, 3.5 do
				task.wait(0.066)
				tbl12.d = math.clamp(i_ / 300, 0, 1) * 10 + 5
				tbl12.c = CFrame.new(hrp.Position + dir * (tbl12.d / 2 + 2.5))
				fn()
			end
			if not cframe then
				cframe = CFrame.new(tbl12.c.Position - Vector3.new(0, tbl12.d / 2, 0))
			else
				F.SetHiddenStep("Stack snowball " .. n .. "/3")
				fn2(cframe.Position + Vector3.new(0, 3, 12))
				tbl12.c = CFrame.new(cframe.Position + Vector3.new(0, 7.5, 0))
				fn(); task.wait(0.2)
				table.insert(tbl11, 15)
				if #tbl11 == 1 then table.insert(tbl11, 15) end
				tbl10 = {}; fn()
				snowmanStackRemote:FireServer(tbl11, cframe)
			end
			task.wait(1)
		end
		local now = tick()
		while not flag and tick() - now <= 8 and F.isSQRunning() do task.wait(0.5) end
		Snowman:Disconnect()
		if flag then
			task.wait(2); arg:FireServer("Finished"); HiddenEvent.checked = 0
			return "Snowman built"
		end
		tbl10 = {}; fn()
		return "Snowman retrying", true
	end

	function F.PlayHiddenBellTune(arg, arg2)
		for i_, note in ipairs(arg.notes) do
			local str2 = tostring(note)
			local n = arg.start + (i_ - 1) * arg.beat
			if workspace:GetServerTimeNow() <= n + arg.good then
				if str2 == "Fruit" and not F.GetHiddenFruitM1() then pcall(F.EnsureHiddenFruit, "Echoes Through the Clouds") end
				local v7 = F.EquipHiddenWeapon(str2 == "Fruit" and "Blox Fruit" or str2)
				while F.isSQRunning() do
					task.wait()
					if v7 and v7.Parent ~= localPlayer.Character and localPlayer.Character then
						local hum = localPlayer.Character:FindFirstChildOfClass("Humanoid")
						if hum then pcall(hum.EquipTool, hum, v7) end
					end
					if workspace:GetServerTimeNow() >= n - 0.08 then break end
				end
				F.FaceHiddenTarget(arg2.Position)
				if str2 == "Gun" and v7 then
					local v8 = workspace.CurrentCamera:WorldToViewportPoint(arg2.Position)
					local v9
					pcall(function() v9 = _getupvalues(require(ReplicatedStorage.Controllers.CombatController).Attack)[9] end)
					if type(v9) == "function" and v7.Parent == localPlayer.Character then
						local guiInset = GuiService:GetGuiInset()
						pcall(v9, v7, { UserInputType = Enum.UserInputType.Touch, Position = Vector3.new(v8.X - guiInset.X, v8.Y - guiInset.Y, 0) })
					else
						if not F.SecretQuestSendMobileTouchTap(v8.X, v8.Y, 0.035) then pcall(function() v7:Activate() end) end
					end
				elseif str2 == "Fruit" and v7 then
					pcall(function() VirtualInputManager:SendKeyEvent(true, "Z", false, game) end)
					pcall(function() VirtualInputManager:SendKeyEvent(false, "Z", false, game) end)
				end
				if str2 ~= "Gun" then
					pcall(function() HiddenModules.RegisterAttack:FireServer(0.3) end)
					pcall(function() HiddenModules.RegisterHit:FireServer(arg2) end)
				end
			end
		end
		HiddenEvent.bellQuiet = tick() + 6
		task.wait(1)
	end

	-- Cannons & Marine Fortress Raid
	function F.ListHiddenRaidShips(arg)
		local tbl9 = {}
		local function scan(container)
			if not container then return end
			for _, child in ipairs(container:GetChildren()) do
				if child:IsA("Model") and child ~= workspace:FindFirstChild("Map") then
					local nm = string.lower(child.Name)
					if string.find(nm, "brigade", 1, true) or string.find(nm, "ship", 1, true) or string.find(nm, "galleon", 1, true) then
						local ok, pos = pcall(function() return child:GetPivot().Position end)
						if ok and (pos - arg).Magnitude < 3000 then
							table.insert(tbl9, { model = child, pos = pos, dist = (pos - arg).Magnitude })
						end
					end
				end
			end
		end
		scan(workspace.Enemies); scan(workspace); scan(workspace:FindFirstChild("Map"))
		table.sort(tbl9, function(a, b) return a.dist < b.dist end)
		return tbl9
	end

	function F.ListenHiddenRaidChat()
		if HiddenEvent.raidChat then return end
		local tbl9 = {}
		for _, d in ipairs(ReplicatedStorage:GetDescendants()) do
			if (d:IsA("RemoteEvent") or d:IsA("UnreliableRemoteEvent")) and string.find(d.Name, "Chat", 1, true) then
				table.insert(tbl9, d)
			end
		end
		if #tbl9 == 0 then return end
		HiddenEvent.raidChat = true
		local function fn(...)
			local str2 = ""
			for _, arg in ipairs({ ... }) do
				if type(arg) == "string" then str2 ..= " " .. arg
				elseif type(arg) == "table" then
					for _, v in pairs(arg) do if type(v) == "string" then str2 ..= " " .. v end end
				end
			end
			str2 = string.lower(str2)
			if string.find(str2, "pirate sails", 1, true) or string.find(str2, "fleet will be", 1, true) or string.find(str2, "lookouts have spotted", 1, true) then
				HiddenEvent.raidWarn = tick()
			end
		end
		for _, v6 in ipairs(tbl9) do v6.OnClientEvent:Connect(fn) end
	end

	function F.GetCannonAimState(arg)
		if HiddenEvent.cannonState and HiddenEvent.cannonState.seat == arg then return HiddenEvent.cannonState end
		if tick() - (HiddenEvent.cannonScanAt or 0) < 3 then return nil end
		HiddenEvent.cannonScanAt = tick()
		for _, v6 in pairs(_getgc(true)) do
			if type(v6) == "table" and rawget(v6, "targetYaw") ~= nil and rawget(v6, "seat") == arg then
				HiddenEvent.cannonState = v6; return v6
			end
		end
	end

	function F.SetCannonAim(arg, arg2)
		local center, position = arg.center, arg.seat.Position
		local vector = Vector3.new(arg2.X - center.X, 0, arg2.Z - center.Z)
		if vector.Magnitude < 40 then return end
		local vector2 = Vector3.new(arg2.X - position.X, 0, arg2.Z - position.Z)
		local restForward = vector2.Magnitude <= 0.01 and arg.restForward or vector2.Unit
		local n = math.clamp(arg2.Y - position.Y, -300, 60)
		local n3 = position + restForward * math.clamp(vector2.Magnitude, 8, 700) + Vector3.new(0, n, 0)
		local targetYaw = (math.atan2(vector.Unit.X, vector.Unit.Z) - math.atan2(arg.restForward.X, arg.restForward.Z) + math.pi) % (2 * math.pi) - math.pi
		local n4 = math.max(Vector3.new(n3.X - position.X, 0, n3.Z - position.Z).Magnitude, 8) / 180
		local targetPitch = math.clamp(math.atan2((n3.Y - position.Y + 2.25 + 0.5 * workspace.Gravity * n4 * n4) / n4, 180), 0, 1.1344640137963142)
		arg.targetYaw = targetYaw; arg.targetPitch = targetPitch; arg.yaw = targetYaw; arg.pitch = targetPitch; arg.yawVel = 0
		local parent = arg.model or (arg.seat and arg.seat.Parent)
		local aimRemote = ReplicatedStorage:FindFirstChild("Remotes") and ReplicatedStorage.Remotes:FindFirstChild("MarineBusterAim")
		if parent and aimRemote and tick() - (HiddenEvent.cannonRelay or 0) > 0.05 then
			HiddenEvent.cannonRelay = tick()
			pcall(function() aimRemote:FireServer(parent, targetYaw, targetPitch) end)
		end
	end

	function F.AimHiddenCannon(cannonTarget)
		local mb = workspace.Map:FindFirstChild("MarineBase")
		local locs = mb and mb:FindFirstChild("BonusMoment_Locations")
		local humanoid = localPlayer.Character and localPlayer.Character:FindFirstChildOfClass("Humanoid")
		local seatPart = humanoid and humanoid.SeatPart
		if not seatPart or not seatPart.Parent or seatPart.Parent.Name ~= "MarineBusterCannon" then
			local bestDist, bestSeat = nil, nil
			for _, loc in ipairs(locs and locs:GetChildren() or {}) do
				local seat = loc.Name == "MarineBusterCannon" and loc:FindFirstChild("Seat")
				if seat and (not seat.Occupant or seat.Occupant.Parent == localPlayer.Character) then
					local mag = (seat.Position - cannonTarget).Magnitude
					if not bestDist or mag < bestDist then bestDist = mag; bestSeat = seat end
				end
			end
			if not bestSeat then return false end
			if localPlayer:DistanceFromCharacter(bestSeat.Position) > 10 then
				F.HiddenMove(bestSeat.CFrame * CFrame.new(0, 4, 0))
				return true
			end
			F.HiddenRelease(); F.cancelTween()
			local hrp = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
			if hrp then hrp.CFrame = bestSeat.CFrame * CFrame.new(0, 2, 0) end
			task.wait(0.2); pcall(function() bestSeat:Sit(humanoid) end); task.wait(0.6)
			HiddenEvent.cannonState = nil
			seatPart = bestSeat
		end
		local st = F.GetCannonAimState(seatPart)
		if not st then return false end
		pcall(F.SetCannonAim, st, cannonTarget)
		task.wait(0.2)
		return true
	end

	function F.FireHiddenCannon(arg)
		local mb = workspace.Map:FindFirstChild("MarineBase")
		local locs = mb and mb:FindFirstChild("BonusMoment_Locations")
		local bestDist, bestSeat = nil, nil
		for _, loc in ipairs(locs and locs:GetChildren() or {}) do
			local seat = loc.Name == "MarineBusterCannon" and loc:FindFirstChild("Seat")
			if seat and (not seat.Occupant or seat.Occupant.Parent == localPlayer.Character) then
				local mag = (seat.Position - arg).Magnitude
				if not bestDist or mag < bestDist then bestDist = mag; bestSeat = seat end
			end
		end
		if not bestSeat then return false end
		local humanoid = localPlayer.Character and localPlayer.Character:FindFirstChildOfClass("Humanoid")
		if not humanoid then return false end
		if humanoid.SeatPart ~= bestSeat then
			if localPlayer:DistanceFromCharacter(bestSeat.Position) > 8 then
				F.HiddenMove(bestSeat.CFrame * CFrame.new(0, 3, 0))
				return true
			end
			F.HiddenRelease(); F.cancelTween()
			local hrp = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
			if hrp then hrp.CFrame = bestSeat.CFrame * CFrame.new(0, 2, 0) end
			task.wait(0.2); pcall(function() bestSeat:Sit(humanoid) end); task.wait(0.5)
		end
		local cam = workspace.CurrentCamera
		if not cam then return false end
		cam.CFrame = CFrame.lookAt(bestSeat.Position + Vector3.new(0, 12, 0) + (bestSeat.Position - arg).Unit * 10, arg)
		task.wait(0.1)
		local v9, v10 = cam:WorldToViewportPoint(arg)
		if not v10 then return false end
		if not F.SecretQuestSendMobileTouchTap(v9.X, v9.Y, 0.05) then return false end
		task.wait(0.6)
		return true
	end

	function F.ShootHiddenCannon(arg)
		local hum = localPlayer.Character and localPlayer.Character:FindFirstChildOfClass("Humanoid")
		local seat = hum and hum.SeatPart
		if not seat or not seat.Parent or seat.Parent.Name ~= "MarineBusterCannon" then return false end
		if tick() - (HiddenEvent.cannonShot or 0) < 1.2 then return true end
		local cam = workspace.CurrentCamera
		if not cam then return false end
		local v6, v7 = cam:WorldToViewportPoint(arg)
		if not v7 then
			cam.CFrame = CFrame.lookAt(seat.Position + Vector3.new(0, 10, 0) + (seat.Position - arg).Unit * 8, arg)
			task.wait(0.12); v6, v7 = cam:WorldToViewportPoint(arg)
		end
		if not v7 or not F.SecretQuestSendMobileTouchTap(v6.X, v6.Y, 0.06) then return false end
		HiddenEvent.cannonShot = tick()
		return true
	end

	function F.LeaveHiddenCannon()
		local hum = localPlayer.Character and localPlayer.Character:FindFirstChildOfClass("Humanoid")
		if hum and hum.SeatPart and hum.SeatPart.Parent and hum.SeatPart.Parent.Name == "MarineBusterCannon" then
			hum.Sit = false; hum.Jump = true
		end
	end

	function F.RunMagmaOreCave()
		local magmaCave = workspace.Map:FindFirstChild("MagmaCave")
		local hrp = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
		if not magmaCave or not hrp then return end
		local locs = magmaCave:FindFirstChild("BonusMoment_Locations")
		local first = locs and locs:FindFirstChildWhichIsA("BasePart")
		if not first or (hrp.Position - first.Position).Magnitude > 1500 then return end
		for _, child in ipairs(workspace.Enemies:GetChildren()) do
			if child.Name == "Magma Drill" and F.IsHiddenTarget(child) then
				F.KillHiddenEnemy(child)
				HiddenEvent.checked = 0
				return "Destroy the Magma Drill"
			end
		end
	end

	function F.FindAwakenedBoss(arg, arg2)
		for _, child in ipairs(workspace.Enemies:GetChildren()) do
			if child:GetAttribute("BossIndicatorAwakened") and F.IsHiddenTarget(child) then
				local pos = child:GetPivot().Position
				local okName = not arg2
				if arg2 then
					for _, nm in ipairs(arg2) do
						if string.find(child.Name, nm, 1, true) then okName = true; break end
					end
				end
				if okName and (not arg or (pos - arg).Magnitude < 3000) then return child end
			end
		end
	end

	function F.GetChargedClouds()
		return F.GetHiddenState("Electric Fighting Teacher", function(arg, arg2, arg3, arg4)
			if arg2 == "Charge" and typeof(arg3) == "Instance" then
				arg[arg3] = arg[arg3] or {}
				if typeof(arg4) == "Instance" and not table.find(arg[arg3], arg4) then table.insert(arg[arg3], arg4) end
			elseif arg2 == "Split" and typeof(arg3) == "Instance" and type(arg4) == "table" then
				arg[arg3] = arg[arg3] or {}
				for _, v6 in ipairs(arg4) do table.insert(arg[arg3], v6) end
			elseif arg2 == "Break" and typeof(arg3) == "Instance" then
				arg[arg3] = nil
			end
		end)
	end

	-- Raid / Awakened Boss Hour Logic
	function F.GetHiddenRaidHint()
		if not HiddenEvent.hint or tick() - HiddenEvent.hint.time > 20 then
			local ok, result = pcall(function()
				return ReplicatedStorage.Modules.Net["RF/RequestNextRaidHint"]:InvokeServer()
			end)
			HiddenEvent.hint = { time = tick(), data = ok and type(result) == "table" and result or {} }
			if HiddenEvent.hint.data.Island and tonumber(HiddenEvent.hint.data.Seconds) then
				HiddenEvent.expectedBoss = {
					key = os.date("!%Y%m%d%H", os.time() + tonumber(HiddenEvent.hint.data.Seconds) + 5),
					hint = HiddenEvent.hint.data,
				}
			end
		end
		local expectedBoss = HiddenEvent.expectedBoss
		if not HiddenEvent.hint.data.Island and expectedBoss and expectedBoss.key == os.date("!%Y%m%d%H") and os.date("!*t").min < 8 then
			return { Island = expectedBoss.hint.Island, Boss = expectedBoss.hint.Boss, State = "Triggered", Seconds = 0 }
		end
		return HiddenEvent.hint.data
	end

	function F.IsHiddenBossHinted(arg, arg2, arg3)
		if not arg or not arg.Island then return false end
		if table.find(arg3, arg.Boss) then return true end
		for _, v6 in ipairs(HiddenQuests or {}) do
			if v6.BossNames and table.find(v6.BossNames, arg.Boss) then return false end
		end
		return arg.Island == arg2
	end

	function F.GetHiddenBossHour()
		local v6 = os.date("!%Y%m%d%H")
		if not HiddenEvent.bossHour or HiddenEvent.bossHour.key ~= v6 then
			HiddenEvent.bossHour = { key = v6, checked = {}, active = nil }
			local expectedBoss = HiddenEvent.expectedBoss
			if expectedBoss and expectedBoss.key == v6 then
				for _, v7 in ipairs(HiddenQuests or {}) do
					if v7.BossNames and not F.IsHiddenBossHinted(expectedBoss.hint, v7.HintIsland, v7.BossNames) then
						HiddenEvent.bossHour.checked[v7.Name] = true
					end
				end
			end
		end
		return HiddenEvent.bossHour
	end

	function F.HopHiddenServer(reason)
		if Runtime.HopInProgress then return true end
		Runtime.HopInProgress = true
		F.SetHiddenStep(reason or "Hopping public server")
		F.cancelTween(); pcall(F.HiddenRelease)
		HiddenEvent.fighting = nil; HiddenEvent.arrived = nil; HiddenEvent.islandArrived = nil; HiddenEvent.waitingSince = nil
		Runtime.TweenGoal = nil
		F.QueueHiddenReload()
		HiddenEvent.hopped = HiddenEvent.hopped or {}
		_G.JumpHistory = _G.JumpHistory or {}
		local startJobId = game.JobId
		local function SeenServer(id) return ServerHist.Seen(id) or HiddenEvent.hopped[id] == true end
		local function RememberServer(id)
			HiddenEvent.hopped[id] = true
			table.insert(_G.JumpHistory, id)
			ServerHist.Add(id)
			if #_G.JumpHistory > 100 then table.remove(_G.JumpHistory, 1) end
		end
		local function GetPublicServers(cursor)
			local url = "https://games.roblox.com/v1/games/" .. tostring(game.PlaceId) .. "/servers/Public?sortOrder=Desc&excludeFullGames=true&limit=100"
			if cursor and cursor ~= "" then url ..= "&cursor=" .. HttpService:UrlEncode(cursor) end
			local ok, result = pcall(function() return HttpService:JSONDecode(game:HttpGet(url)) end)
			return (ok and type(result) == "table" and type(result.data) == "table") and result or nil
		end
		local function FindPublicServer(data)
			for _, server in ipairs(data or {}) do
				if type(server) == "table" and server.id then
					local id = tostring(server.id)
					if id ~= tostring(startJobId) and not SeenServer(id) and (tonumber(server.playing) or 0) < (tonumber(server.maxPlayers) or 12) then
						return id
					end
				end
			end
		end
		local function PickNextPublicServer()
			local page = GetPublicServers()
			if not page then return nil end
			local id = FindPublicServer(page.data)
			if id then return id end
			local cursor = page.nextPageCursor
			for _ = 1, 15 do
				if not cursor then break end
				page = GetPublicServers(cursor)
				if not page then break end
				id = FindPublicServer(page.data)
				if id then return id end
				cursor = page.nextPageCursor
			end
		end
		task.spawn(function()
			local attempts = 0
			while Runtime.HopInProgress and game.JobId == startJobId and attempts < 8 do
				attempts += 1
				local targetId = PickNextPublicServer()
				if not targetId then
					HiddenEvent.hopped = {}; _G.JumpHistory = {}
					targetId = PickNextPublicServer()
				end
				if not targetId then task.wait(1.5); continue end
				RememberServer(targetId)
				pcall(function()
					local sb = ReplicatedStorage:FindFirstChild("__ServerBrowser")
					if sb then sb:InvokeServer("teleport", targetId) else TeleportService:TeleportToPlaceInstance(game.PlaceId, targetId, localPlayer) end
				end)
				local deadline = os.clock() + 4
				while Runtime.HopInProgress and game.JobId == startJobId and os.clock() < deadline do task.wait(0.1) end
				if game.JobId ~= startJobId then Runtime.HopInProgress = false; return end
				task.wait(0.75)
			end
			if game.JobId == startJobId then Runtime.HopInProgress = false end
		end)
		return true
	end

	function F.RunChefsKiss(arg)
		if HiddenEvent.chefMissing and tick() - HiddenEvent.chefMissing.time < 300 then
			local v6 = F.GatherChefIngredients()
			if v6 then return v6 end
			HiddenEvent.chefMissing = nil; HiddenEvent.cooked = 0
		end
		local pirate = workspace.Map:FindFirstChild("Pirate")
		local cauldron = pirate and pirate:FindFirstChild("Cauldron_Moment")
		if cauldron then cauldron = cauldron:FindFirstChild("Cauldron") or cauldron:FindFirstChildWhichIsA("BasePart", true) end
		if not cauldron or tick() - (HiddenEvent.cooked or 0) <= 15 then return end
		if not F.HiddenSettle(cauldron:GetPivot().Position + Vector3.new(0, 3, 6), 10) then return "Go to tavern cauldron" end
		HiddenEvent.cooked = tick()
		local response = arg:InvokeServer("OpenCauldron")
		if type(response) ~= "table" then return "Waiting for cauldron" end
		local missing = {}
		for _, slot in ipairs(response.Slots or {}) do
			if not (response.Placed and response.Placed[slot]) then
				local inserted = false
				for k, v8 in pairs((response.Owned and response.Owned[slot]) or {}) do
					if v8 > 0 then
						local r2 = arg:InvokeServer("Insert", k)
						if type(r2) == "table" then inserted = true; response = r2; break end
					end
				end
				if not inserted then
					table.insert(missing, tostring(response.Examples and response.Examples[slot] and response.Examples[slot][1] or slot))
				end
			end
		end
		if #missing > 0 then
			arg:FireServer("CloseCauldron")
			HiddenEvent.chefMissing = { time = tick(), text = "Chef's Kiss needs " .. table.concat(missing, ", "), needs = response.Slots }
			return HiddenEvent.chefMissing.text, true
		end
		local r2 = arg:InvokeServer("Cook")
		arg:FireServer("CloseCauldron")
		HiddenEvent.awakened = HiddenEvent.awakened or {}
		if r2 == "Cooked" then HiddenEvent.awakened["Chef's Kiss"] = tick() end
		return "Cook Chef's recipe"
	end

	function F.CreateBossQuest(arg, active, arg2, arg3, arg4, arg5)
		return {
			Island = arg,
			Name = active,
			HintIsland = arg2,
			BossNames = arg3,
			RetryDelay = 300,
			Precheck = function(arg6)
				local v6 = F.GetHiddenBossHour()
				if F.IsHiddenBossHinted(arg6, arg2, arg3) or v6.active == active or tick() - ((HiddenEvent.announced or {})[active] or 0) < 400 then
					return true
				end
				if v6.active then return false, "awakened boss is on " .. tostring(v6.active) end
				return false, "waiting for XX:50 boss hint"
			end,
			Run = function(arg6)
				local v6 = F.GetHiddenIsland(arg)
				local position = (v6 and v6.World and v6.World.Position) or (localPlayer.Character and localPlayer.Character:GetPivot().Position) or Vector3.zero
				HiddenEvent.awakened = HiddenEvent.awakened or {}
				local v7 = F.FindAwakenedBoss(position, arg3)
				if v7 then
					F.GetHiddenBossHour().active = active
					HiddenEvent.bossFight = { quest = active, time = tick() }
					F.KillHiddenEnemy(v7)
					HiddenEvent.checked = 0
					return "Defeat awakened " .. v7.Name
				end
				local v8 = F.GetHiddenBossHour()
				local v9 = F.GetHiddenRaidHint()
				local v10 = F.IsHiddenBossHinted(v9, arg2, arg3)
				if arg6.Active and not v10 and os.date("!*t").min >= 12 then
					v8.checked[active] = true; v8.active = nil
					return arg3[1] .. " window passed", true
				end
				if arg6.Active then
					v8.active = active
					if arg4 then
						local v11, v12 = arg4(arg6)
						if v11 then return v11, v12 end
					end
					return "Waiting for " .. arg3[1] .. " to awaken"
				end
				if v8.active == active then v8.active = nil end
				if v10 then
					local num = tonumber(v9.Seconds)
					if arg5 and (v9.State == "Triggered" or (num or math.huge) <= 0) then
						local v11, v12 = arg5(arg6)
						if v11 then return v11, v12 end
					end
					return arg3[1] .. " stirs in ~" .. (num and F.FormatMagnetTime(num) or "soon"), (num or 0) > 180
				end
				v8.checked[active] = true
				return "No awakened " .. arg3[1], true
			end,
		}
	end

	function F.ElectroTalk(options)
		local ok, err = pcall(function()
			local controller = require(ReplicatedStorage.DialogueController)
			pcall(controller.close)
			task.wait(0.3)
			local dialogue = HiddenModules.NpcList.List["Mad Scientist"].DialogueCallback()
			task.spawn(pcall, controller.start, dialogue)
			if not F.RunHiddenDialogue(options, 12) then
				-- muestra los botones disponibles para depurar
				local active = controller.getActiveDialogue()
				local page = active and active._pageStack and active._pageStack[#active._pageStack]
				for _, option in ipairs(page and page._options or {}) do
					local text = type(option._text) == "table" and table.concat(option._text, " ") or tostring(option._text)
					print("[ElectroQuest] boton:", text)
				end
				pcall(controller.close)
			end
		end)
		if not ok then warn("[ElectroQuest] dialogo:", err) end
	end

	-- Define all 39 First Sea Secret Quests inside nested scopes
	do
		local tbl9 = {}
		tbl9[1] = F.CreateBossQuest("Jungle", "Banana Tree", "Jungle", { "Gorilla King" }, function()
			local v6 = F.GetHiddenState("Banana Tree", function(arg, arg2, arg3)
				if arg2 == "Availability" then arg.tree = typeof(arg3) == "Instance" and arg3 or nil
				elseif arg2 == "Reset" or arg2 == "Finale" then arg.tree = nil end
			end)
			local jungle = workspace.Map:FindFirstChild("Jungle")
			if F.HitHiddenTriggers({ (v6.tree and v6.tree.Parent and v6.tree) or (jungle and jungle:FindFirstChild("BananaTrees")) }) then
				return "Shake banana tree"
			end
		end)

		tbl9[2] = F.CreateBossQuest("Frozen Village", "Frozen Defense", "Frozen Village", { "Yeti" }, function()
			local ice = workspace.Map:FindFirstChild("Ice")
			local locs = ice and ice:FindFirstChild("BonusMoment_Locations")
			if locs then
				local bestDist, bestPart = nil, nil
				for _, d in ipairs(F.HiddenGetDescendantsCached(locs)) do
					local attr = d:GetAttribute("FrozenDefenseRockPresent")
					local part = (d:IsA("BasePart") and d) or (d:IsA("Model") and (d.PrimaryPart or d:FindFirstChildWhichIsA("BasePart", true)))
					if attr ~= nil and attr ~= false and part then
						local dist = localPlayer:DistanceFromCharacter(part.Position)
						if not bestDist or dist < bestDist then bestDist = dist; bestPart = part end
					end
				end
				if bestPart then F.AttackHiddenSpot(bestPart); return "Break cursed ice rocks" end
				if F.HitHiddenTriggers({ locs }) then return "Break cursed ice rocks" end
			end
			local bf = HiddenEvent.bossFight
			if bf and bf.quest == "Frozen Defense" and tick() - bf.time < 240 then
				local isl = F.GetHiddenIsland("Frozen Village")
				local pos = isl and isl.World and isl.World.Position
				local npcs = workspace:FindFirstChild("NPCs")
				if npcs and pos then
					for _, child in ipairs(npcs:GetChildren()) do
						if string.find(string.lower(child.Name), "villager", 1, true) and (child:GetPivot().Position - pos).Magnitude < 900 then
							if not F.HiddenSettle(child:GetPivot().Position + Vector3.new(0, 2, 4), 8) then return "Go to " .. child.Name end
							F.TalkHiddenQuestNpc(child.Name, { "Yeti", "thank", "reward", "done" })
							HiddenEvent.bossFight = nil
							return "Report Yeti to " .. child.Name
						end
					end
				end
			end
		end)

		tbl9[3] = F.CreateBossQuest("Magma Village", "One Last Eruption", "Magma Village", { "Magma Admiral", "Magma General" }, function(arg)
			local v7 = F.GetHiddenState("One Last Eruption", function(arg2, arg3, spots)
				if arg3 == "Setup" and type(spots) == "table" then arg2.spots = spots; arg2.destroyed = {}
				elseif arg3 == "Destroyed" and arg2.destroyed then arg2.destroyed[spots] = true end
			end)
			if not v7.spots then
				if tick() - (v7.asked or 0) > 5 then v7.asked = tick(); arg:FireServer("Init") end
				return "Waiting for lava fissures"
			end
			local bestDist, bestSpot = nil, nil
			for k, spot in pairs(v7.spots) do
				if not v7.destroyed[k] then
					local d = localPlayer:DistanceFromCharacter(spot.Position)
					if not bestDist or d < bestDist then bestDist = d; bestSpot = spot end
				end
			end
			if not bestSpot then return end
			if bestDist > 10 then F.HiddenMove(bestSpot * CFrame.new(0, 4, 3)); return "Go to lava fissure" end
			local magma = workspace.Map:FindFirstChild("Magma")
			local locs = magma and magma:FindFirstChild("BonusMoment_Locations")
			local bestFDist, bestFPart = nil, nil
			for _, loc in ipairs(locs and locs:GetChildren() or {}) do
				if loc.Name == "Volcano Fissure" and loc:IsA("BasePart") then
					local m = (loc.Position - bestSpot.Position).Magnitude
					if not bestFDist or m < bestFDist then bestFDist = m; bestFPart = loc end
				end
			end
			F.HiddenHold(bestSpot * CFrame.new(0, 4, 3))
			F.EquipHiddenWeapon("Melee")
			pcall(function() HiddenModules.RegisterAttack:FireServer(0.3) end)
			local md, mm = nil, nil
			for _, child in ipairs(workspace:GetChildren()) do
				if child.Name == "MagmaFissure" and child:IsA("Model") then
					local ok, piv = pcall(child.GetPivot, child)
					local d = ok and (piv.Position - bestSpot.Position).Magnitude
					if d and (not md or d < md) then md = d; mm = child end
				end
			end
			if mm and md < 25 then
				local hitAny = false
				for _, d in ipairs(F.HiddenGetDescendantsCached(mm)) do
					if d:IsA("BasePart") then pcall(function() HiddenModules.RegisterHit:FireServer(d) end); hitAny = true end
				end
				if not hitAny then pcall(function() HiddenModules.RegisterHit:FireServer(mm) end) end
			elseif bestFPart then
				pcall(function() HiddenModules.RegisterHit:FireServer(bestFPart) end)
			end
			pcall(F.SQ_ClickM1)
			task.wait(0.35)
			return "Break lava fissures"
		end)

		tbl9[4] = F.CreateBossQuest("Fountain", "Fountain Wire Repair", "Fountain City", { "Cyborg" }, function()
			local wo = workspace:FindFirstChild("_WorldOrigin")
			if F.HitHiddenTriggers({ wo and wo:FindFirstChild("FountainWireNodes") }, true) then
				return "Repair sparking wires"
			end
		end)

		tbl9[5] = F.CreateBossQuest("Marine Fortress", "Fortress Under Fire", "Marine Fortress", { "Vice Admiral" }, function()
			local mb = workspace.Map:FindFirstChild("MarineBase")
			local locs = mb and mb:FindFirstChild("BonusMoment_Locations")
			local mainBase = locs and locs:FindFirstChild("MainBase")
			if not mainBase then return end
			local maxY, bestPart = nil, nil
			for _, d in ipairs(F.HiddenGetDescendantsCached(mainBase)) do
				if d:IsA("BasePart") and d.Transparency < 1 and (d:HasTag("M1HitRegistry") or d.Name:find("Target")) then
					if not maxY or d.Position.Y > maxY then maxY = d.Position.Y; bestPart = d end
				end
			end
			local bb, sz = mainBase:GetBoundingBox()
			if F.FireHiddenCannon((bestPart and bestPart.Position) or (bb.Position + Vector3.new(0, sz.Y / 4, 0))) then
				return "Shell fortress with cannon"
			end
		end)

		tbl9[6] = F.CreateBossQuest("SkyArea2", "The Tyrant Awakens", "Upper Skylands", { "Wysper", "Sky Warlord", "Tyrant" }, function()
			local sky2 = workspace.Map:FindFirstChild("SkyArea2")
			if F.HitHiddenTriggers({ sky2 and sky2:FindFirstChild("TyrantClouds"), sky2 and sky2:FindFirstChild("BonusMoment_Locations") }) then
				return "Break dark clouds"
			end
		end)

		tbl9[7] = F.CreateBossQuest("SkyArea2", "Echoes Through the Clouds", "Upper Skylands", { "Thunder God", "Lightning God" }, function()
			local v9 = F.GetHiddenState("Echoes Through the Clouds", function(arg, arg2, arg3, arg4, arg5, _, arg7)
				if arg2 == "Listen" and type(arg3) == "table" and type(arg4) == "number" and type(arg5) == "number" then
					arg.round = { notes = arg3, start = arg4, beat = arg5, good = tonumber(arg7) or 0.7 }
					arg.listen = tick()
				elseif arg2 == "Finale" or arg2 == "Witness" or arg2 == "SetActive" then
					arg.round = nil
				end
			end)
			local sky2 = workspace.Map:FindFirstChild("SkyArea2")
			local goldenBell = sky2 and sky2:FindFirstChild("Golden Bell")
			if goldenBell then goldenBell = goldenBell:FindFirstChild("Bell", true) or goldenBell:FindFirstChildWhichIsA("BasePart", true) end
			if not goldenBell then return end
			if not F.HiddenSettle(goldenBell.Position + Vector3.new(0, 2, 7), 10) then return "Go to Golden Bell" end
			local round = v9.round
			if round and workspace:GetServerTimeNow() < (round.start + #round.notes * round.beat) then
				v9.round = nil
				F.PlayHiddenBellTune(round, goldenBell)
				return "Play bell tune"
			end
			if tick() < (HiddenEvent.bellQuiet or 0) or tick() - (v9.listen or 0) < 12 then return "Listen to bell" end
			F.EquipHiddenWeapon("Melee")
			pcall(function() HiddenModules.RegisterAttack:FireServer(0.3) end)
			pcall(function() HiddenModules.RegisterHit:FireServer(goldenBell) end)
			task.wait(1)
			return "Ring Golden Bell"
		end)

		tbl9[8] = F.CreateBossQuest("Underwater City", "Pearl of the Deep", "Underwater City", { "Fishman Lord" }, function(arg)
			if not HiddenEvent.clamListener then
				HiddenEvent.clamListener = F.ListenHiddenMoment("Pearl of the Deep", function(arg2, arg3)
					if arg2 == "ClamRespawned" and HiddenEvent.openedClams then HiddenEvent.openedClams[arg3] = nil
					elseif arg2 == "SetActive" or arg2 == "Loaded" then HiddenEvent.openedClams = {} end
				end)
			end
			HiddenEvent.openedClams = HiddenEvent.openedClams or {}
			if os.date("!*t").min >= 45 then return "Saving clams for XX:00 window", true end
			local pos = localPlayer.Character and localPlayer.Character:GetPivot().Position or Vector3.zero
			for _, child in ipairs(workspace.Enemies:GetChildren()) do
				if F.IsHiddenTarget(child) and string.find(child.Name, "Mimic") and (child:GetPivot().Position - pos).Magnitude < 300 then
					F.KillHiddenEnemy(child); return "Defeat mimic clam"
				end
			end
			local bestDist, bestClam = nil, nil
			for _, v11 in ipairs(CollectionService:GetTagged("PearlClam")) do
				local part = v11:IsA("BasePart") and v11 or v11:FindFirstChildWhichIsA("BasePart", true)
				if part and v11:IsDescendantOf(workspace) and not HiddenEvent.openedClams[v11] then
					local d = localPlayer:DistanceFromCharacter(part.Position)
					if not bestDist or d < bestDist then bestDist = d; bestClam = v11 end
				end
			end
			if not bestClam then
				local boss = FindHiddenBoss({ "Fishman Lord" }, pos)
				if boss then F.KillHiddenEnemy(boss); return "Defeat Fishman Lord" end
				return "Waiting for clams", true
			end
			local part = bestClam:IsA("BasePart") and bestClam or bestClam:FindFirstChildWhichIsA("BasePart", true)
			if part and F.HiddenSettle(part.CFrame * Vector3.new(0, 0, -3.5) + Vector3.new(0, 2, 0), 9) then
				local response = arg:InvokeServer("OpenClam", bestClam)
				HiddenEvent.openedClams[bestClam] = tick()
				HiddenEvent.arrived = nil
				if response == "Black" then
					task.wait(1.5)
					for _ = 1, 5 do
						if arg:InvokeServer("ClaimPearl") == true then
							HiddenEvent.awakened["Pearl of the Deep"] = tick(); break
						end
						task.wait(1)
					end
				end
			end
			return "Search clams for black pearl"
		end)

		tbl9[9] = F.CreateBossQuest("Pirate Village", "Chef's Kiss", "Pirate Village", { "Chef" }, F.RunChefsKiss, F.RunChefsKiss)

		tbl9[10] = F.CreateBossQuest("Prison", "Lever Jailbreak", "Prison", { "Warden" }, function(arg)
			local prison = workspace.Map:FindFirstChild("Prison")
			local locs = prison and prison:FindFirstChild("BonusMoment_Locations", true)
			local levers = locs and locs:FindFirstChild("Levers")
			if not levers then return end
			local tbl10 = {}
			for _, child in ipairs(levers:GetChildren()) do
				local lever = child:FindFirstChild("Lever")
				if lever then table.insert(tbl10, lever) end
			end
			if #tbl10 == 0 then return end
			table.sort(tbl10, function(a, b)
				return math.abs(a.Position.X - b.Position.X) <= 0.001 and (a.Position.Z < b.Position.Z) or (a.Position.X < b.Position.X)
			end)
			local lp = HiddenEvent.leverPuzzle or { known = {}, pulled = 0, wrong = {} }
			HiddenEvent.leverPuzzle = lp
			local nextIdx
			if lp.pulled < #lp.known then
				nextIdx = lp.known[lp.pulled + 1]
			else
				local order = { 2, 3, 4, 1 }
				for i_ = 1, #tbl10 do if not table.find(order, i_) then table.insert(order, i_) end end
				local cand = order[#lp.known + 1]
				if cand and cand <= #tbl10 and not table.find(lp.known, cand) and not lp.wrong[(#lp.known + 1) .. ":" .. cand] then
					nextIdx = cand
				else
					for _, i_ in ipairs(order) do
						if i_ <= #tbl10 and not table.find(lp.known, i_) and not lp.wrong[(#lp.known + 1) .. ":" .. i_] then
							nextIdx = i_; break
						end
					end
				end
			end
			if not nextIdx then HiddenEvent.leverPuzzle = nil; return end
			local center = Vector3.zero
			for _, v12 in ipairs(tbl10) do center += v12.Position / #tbl10 end
			HiddenEvent.stallGrace = tick() + 5
			if F.HiddenSettle(center + Vector3.new(0, 3, 8), 12) then
				local response = arg:InvokeServer("Pull", nextIdx)
				local res = type(response) == "table" and response.Result or response
				if res == "Accepted" then
					if lp.pulled == #lp.known then table.insert(lp.known, nextIdx) end
					lp.pulled += 1
				elseif res == "Solved" then
					HiddenEvent.leverPuzzle = nil
				elseif res == "Reset" then
					if lp.pulled == #lp.known then lp.wrong[(#lp.known + 1) .. ":" .. nextIdx] = true end
					lp.pulled = 0
				end
				task.wait(0.4)
			end
			return "Solve lever puzzle (" .. #lp.known .. "/" .. #tbl10 .. ")"
		end)

		tbl9[11] = {
			Island = "Prison",
			Name = "Escape from Alcatraz",
			Run = function(arg)
				local prisoners = (arg.MiscData and type(arg.MiscData.Prisoners) == "table") and arg.MiscData.Prisoners or {}
				local pKey = HiddenEvent.prisonerKey
				local pVal = pKey and prisoners[pKey]
				if not pVal or typeof(pVal.Model) ~= "Instance" or not pVal.Model.Parent then
					local bestD = nil; pKey = nil; pVal = nil
					for k, pr in pairs(prisoners) do
						local model = pr.Model
						if typeof(model) == "Instance" and model.Parent then
							local d = localPlayer:DistanceFromCharacter(model:GetPivot().Position)
							if not bestD or d < bestD then bestD = d; pKey = k; pVal = pr end
						end
					end
					HiddenEvent.prisonerKey = pKey
				end
				if not pVal then return "Waiting for prisoners", true end
				local model = pVal.Model
				if HiddenEvent.provoked == model and tick() - (HiddenEvent.provokedAt or 0) > 25 then
					HiddenEvent.provoked = nil
				end
				if HiddenEvent.provoked ~= model then
					local n = model:GetPivot() * CFrame.new(0, 1.5, 6)
					if localPlayer:DistanceFromCharacter(model:GetPivot().Position) > 12 then
						F.HiddenMove(n)
					else
						F.HiddenHold(n)
						HiddenEvent.provokeTry = HiddenEvent.provokeTry or {}
						if tick() - (HiddenEvent.provokeTry[pKey] or 0) > 1.5 then
							HiddenEvent.provokeTry[pKey] = tick()
							pcall(function() arg:InvokeServer("Provoke", pKey) end)
							HiddenEvent.provoked = model; HiddenEvent.provokedAt = tick()
						end
					end
					return "Confront prisoner " .. tostring(pKey)
				end
				HiddenEvent.stallGrace = tick() + 5
				local hrp = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
				if hrp then
					F.HitHiddenPart(hrp)
					if model:FindFirstChildOfClass("Humanoid") then
						F.SizePart(model); F.UsedualFlock()
						F.HiddenMove(F.GetHiddenFarmCFrame(model))
						F.SQ_ClickM1(model)
					end
				end
				return "Catch prisoner " .. tostring(pKey)
			end,
		}

		tbl9[12] = {
			Island = "Prison",
			Name = "Don Megalo",
			Run = function(arg)
				local v11 = F.GetHiddenState("Don Megalo", function(arg2, arg3, stage)
					if arg3 == "Stage" then arg2.stage = stage
					elseif arg3 == "GateUnlocked" then arg2.gateOpen = true end
				end)
				if tick() - (v11.initialized or 0) > 30 then
					v11.initialized = tick(); arg:FireServer("Init"); task.wait(1)
				end
				local enemy = F.FindHiddenEnemyMatch({ "Megalo Guard", "Bouncer" }, Vector3.new(5277, 5, 743), 900)
				if enemy then F.KillHiddenEnemy(enemy); return "Defeat " .. enemy.Name end
				local SharkCape = F.GetPrisonLocation("SharkCape")
				if SharkCape and v11.gateOpen then
					if F.HiddenSettle(SharkCape + Vector3.new(0, 1.5, 3), 8) then
						arg:FireServer("BouncerReady")
						local pr = F.FindHiddenPromptNear({ workspace.Map:FindFirstChild("Prison"), workspace:FindFirstChild("_WorldOrigin") }, SharkCape, 25)
						if pr then F.HoldHiddenPrompt(pr) end
						if arg:InvokeServer("TakeCape") == true then
							arg:InvokeServer("ClaimCape"); HiddenEvent.checked = 0
						end
						task.wait(1)
					end
					return "Steal Don Megalo's coat"
				end
				local MegaloGate = F.GetPrisonLocation("MegaloGate")
				if MegaloGate and not v11.gateOpen then
					local Key = F.GetPrisonLocation("Key")
					if Key and not v11.hasKey then
						if F.HiddenSettle(Key + Vector3.new(0, 3, 3), 8) then
							v11.hasKey = arg:InvokeServer("TakeKey") == true; task.wait(1)
						end
						return "Find cell key"
					end
					if F.HiddenSettle(MegaloGate + Vector3.new(0, 3, 4), 8) then
						v11.gateOpen = arg:InvokeServer("Unlock") == true; task.wait(1)
					end
					return "Unlock tower gate"
				end
				return "Waiting for Don Megalo", true
			end,
		}

		tbl9[13] = {
			Island = "Magma Village",
			Name = "Magma Ore Extraction",
			RetryDelay = 600,
			NoMoment = F.RunMagmaOreCave,
			Run = function(arg)
				local v11 = F.RunMagmaOreCave()
				if v11 then return v11 end
				local ann = HiddenEvent.announced and HiddenEvent.announced["Magma Ore Extraction"]
				if not arg.Active and not (ann and tick() - ann < 900) then
					return "Waiting for Magma drilling", true
				end
				local magma = workspace.Map:FindFirstChild("Magma")
				local elev = magma and magma:FindFirstChild("BackArea") and magma.BackArea:FindFirstChild("Elevator")
				local part = elev and elev:FindFirstChild("Part")
				if not part then return "Waiting for mine elevator", true end
				local hrp = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
				if hrp and F.HiddenGoTo(part.Position + Vector3.new(0, 4, 0), 6) then
					F.HiddenHold(CFrame.new(part.Position + Vector3.new(0, 4, 0)))
					if type(firetouchinterest) == "function" then
						pcall(firetouchinterest, hrp, part, 0); task.wait(0.2); pcall(firetouchinterest, hrp, part, 1)
					end
					task.wait(3)
				end
				return "Take mine elevator"
			end,
		}

		tbl9[14] = { Island = "Frozen Village", Name = "Snowman", Run = F.BuildHiddenSnowman }

		tbl9[15] = {
			Island = "Marine Fortress",
			Name = "Battle Plans",
			RetryDelay = 300,
			Run = function(arg)
				F.ListenHiddenRaidChat()
				local v11 = F.GetHiddenState("Battle Plans", function(arg2, arg3)
					if arg3 == "RaidStart" then arg2.raid = tick(); arg2.failed = nil
					elseif arg3 == "Failed" then arg2.raid = nil; arg2.failed = tick() end
				end)
				local mb = workspace.Map:FindFirstChild("MarineBase")
				if not mb then return "Waiting for Marine Fortress", true end
				local pos = mb:GetPivot().Position
				local locs = mb:FindFirstChild("BonusMoment_Locations")
				local sp = locs and locs:FindFirstChild("PirateShip_Spawn")
				local spawnPos = (sp and sp.Position) or pos
				local ships = F.ListHiddenRaidShips(spawnPos)
				local bp = (HiddenEvent.announced or {})["Battle Plans"]
				local raidWarn = (HiddenEvent.raidWarn and tick() - HiddenEvent.raidWarn < 900) or (bp and tick() - bp < 900)
				local raid = v11.raid and tick() - v11.raid < 900
				if not arg.Active and not raid and not raidWarn and #ships == 0 then
					F.LeaveHiddenCannon(); return "Waiting for pirate fleet raid", true
				end
				HiddenEvent.stallGrace = tick() + 60
				local s1 = ships[1]
				if s1 and s1.model.Parent then
					if not F.AimHiddenCannon(s1.pos) then return "Boarding fortress cannon" end
					if F.ShootHiddenCannon(s1.pos) then return "Shelling " .. s1.model.Name .. " (" .. #ships .. " left)" end
					return "Aiming cannon"
				end
				if F.AimHiddenCannon(spawnPos + Vector3.new(0, 20, 0)) then return "Waiting on cannon" end
				return "Go to fortress cannon"
			end,
		}

		tbl9[16] = {
			Island = "Colosseum",
			Name = "Crowd Favorite",
			RetryDelay = 600,
			Run = function()
				local v11 = F.GetHiddenState("Crowd Favorite", function(arg, arg2, target, fill)
					if arg2 == "ShowTarget" then arg.target = target
					elseif arg2 == "Hit" then arg.fill = fill
					elseif arg2 == "SetActive" then arg.active = target == true end
				end)
				local target = v11.target or workspace:FindFirstChild("Ring")
				local bestPart = nil
				if target and target.Parent then
					for _, d in ipairs(F.HiddenGetDescendantsCached(target)) do
						if d:IsA("BasePart") and d:HasTag("M1HitRegistry") then bestPart = d; break end
					end
				end
				if not bestPart then return "Waiting for Colosseum target", true end
				F.HitHiddenPart(bestPart)
				if v11.active then return "Crowd show " .. math.floor((tonumber(v11.fill) or 0) * 100) .. "%" end
				return "Hit ring to start show"
			end,
		}

		tbl9[17] = { Island = "SkyArea2", Name = "Temple Intel", Run = F.RunHiddenTempleIntel }

		tbl9[18] = {
			Island = "Pirate Village",
			Name = "Tavern Brawl",
			RetryDelay = 600,
			Run = function(arg)
				local v11 = F.GetHiddenState("Tavern Brawl", function(arg2, arg3, arg4)
					if arg3 == "SetAvailable" then arg2.available = arg4 == true
					elseif arg3 == "BreachStart" then arg2.stage = "breach"
					elseif arg3 == "DoorsBurst" then arg2.stage = "inside"
					elseif arg3 == "FightStart" then arg2.stage = "fight"
					elseif arg3 == "GangUpStart" then arg2.stage = "gang"
					elseif arg3 == "BrawlersDefeated" then arg2.stage = "defeated"
					elseif arg3 == "ResetProgress" then arg2.stage = nil; arg2.sent = {} end
				end)
				local pirate = workspace.Map:FindFirstChild("Pirate")
				local tav = pirate and pirate:FindFirstChild("TavernNEW", true)
				local door = tav and tav:FindFirstChild("TavernDoor", true)
				local position = (door and door:GetPivot().Position) or Vector3.new(-1121, 14, 4121)
				if v11.stage == "defeated" then
					local owner = workspace.Terrain:FindFirstChild("Tavern Owner")
					if F.HiddenSettle((owner and (owner:GetPivot() * CFrame.new(0, 0, -4)).Position) or position, 6) then
						arg:FireServer("ClaimReward"); arg:FireServer("ExitTavern"); HiddenEvent.checked = 0; task.wait(1.5)
					end
					return "Claim tavern brew"
				end
				v11.sent = v11.sent or {}
				if v11.stage and not v11.sent[v11.stage] then
					v11.sent[v11.stage] = true
					if v11.stage == "gang" then arg:FireServer("BeginGangUp")
					elseif v11.stage == "fight" or v11.stage == "inside" then arg:FireServer("BeginFight")
					elseif v11.stage == "breach" then arg:FireServer("TakeBreachSpot"); task.wait(0.6); arg:FireServer("DoorsKicked") end
					task.wait(1)
					return "Tavern stage: " .. v11.stage
				end
				for _, child in ipairs(workspace.Enemies:GetChildren()) do
					if F.IsHiddenTarget(child) and (child:GetPivot().Position - position).Magnitude < 120 and string.find(child.Name, "Tavern") then
						F.KillHiddenEnemy(child); return "Beat tavern punks"
					end
				end
				if v11.stage == "gang" or v11.stage == "fight" or v11.stage == "inside" or v11.stage == "breach" then
					if tick() - (v11.resent or 0) > 15 then v11.resent = tick(); v11.sent[v11.stage] = nil end
					return "Waiting for brawlers"
				end
				if not v11.available and not arg.Active then return "Waiting for tavern brawl", true end
				if F.HiddenSettle(position + Vector3.new(0, 3, 6), 10) then arg:FireServer("Breach"); task.wait(2) end
				return "Breach tavern door"
			end,
		}

		tbl9[19] = {
			Island = "Fountain",
			Name = "Sewer Gangs",
			RetryDelay = 600,
			Precheck = function()
				local ct = Lighting.ClockTime
				if ct >= 18 or ct < 6 then return true end
				return false, "waiting for night time"
			end,
			Run = function(arg)
				local v11 = F.GetHiddenState("Sewer Gangs", function(arg2, arg3, arg4)
					if arg3 == "TreasureReady" and typeof(arg4) == "CFrame" then arg2.chest = arg4.Position end
				end)
				if v11.chest then
					if F.HiddenSettle(v11.chest + Vector3.new(0, 3, 0), 5) then
						if arg:InvokeServer("ClaimTreasure") == true then v11.chest = nil; HiddenEvent.checked = 0 end
						task.wait(1)
					end
					return "Claim gang treasure"
				end
				local sewerSystem = workspace.Map:FindFirstChild("SewerSystem")
				local curPivot = localPlayer.Character and localPlayer.Character:GetPivot().Position or Vector3.zero
				if sewerSystem and (localPlayer:GetAttribute("CurrentLocation") == "Sewers" or curPivot.Y < -300) then
					for _, child in ipairs(workspace.Enemies:GetChildren()) do
						if F.IsHiddenTarget(child) and (child:GetPivot().Position - curPivot).Magnitude < 700 then
							F.KillHiddenEnemy(child); return "Fight sewer gang"
						end
					end
					if F.HitHiddenTriggers({ sewerSystem:FindFirstChild("BreakableWalls", true) }) then return "Break sewer walls" end
					local rooms = sewerSystem:FindFirstChild("SewerEnemyRooms", true)
					local rc = rooms and rooms:GetChildren() or {}
					HiddenEvent.sewerRoom = (HiddenEvent.sewerRoom or 0) % math.max(#rc, 1) + 1
					local room = rc[HiddenEvent.sewerRoom]
					if room then F.HiddenGoTo(room:GetPivot().Position + Vector3.new(0, 5, 0), 20); task.wait(2) end
					return "Search sewers"
				end
				local fnt = workspace.Map:FindFirstChild("Fountain")
				local cranes = fnt and fnt:FindFirstChild("Cranes")
				local prompt = cranes and cranes:FindFirstChild("SewerEntrancePrompt", true)
				local craneBonus = cranes and cranes:FindFirstChild("CraneBonus")
				local ent = fnt and fnt:FindFirstChild("SewerEntrance")
				if craneBonus and ent and craneBonus:GetAttribute("SewerEntranceLifted") then
					F.HiddenMove(CFrame.new(ent.Position + Vector3.new(0, 1, 0)))
					local hrp = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
					if hrp and type(firetouchinterest) == "function" then
						pcall(firetouchinterest, hrp, ent, 0); pcall(firetouchinterest, hrp, ent, 1)
					end
					task.wait(8); return "Drop into sewers"
				end
				if prompt and prompt.Enabled then
					if F.HiddenSettle(prompt.Parent.WorldPosition + Vector3.new(0, 3, 0), 6) then
						F.HoldHiddenPrompt(prompt)
						local now = tick()
						while not (craneBonus and craneBonus:GetAttribute("SewerEntranceLifted")) and tick() - now <= 5 do task.wait(0.3) end
						task.wait(2.6)
					end
					return "Lift sewer crane"
				end
				return "Sewers only open at night", true
			end,
		}

		tbl9[20] = {
			Island = "Jungle",
			Name = "The Thieving Monkey",
			RetryDelay = 600,
			Run = function(arg)
				local v11 = F.GetHiddenState("The Thieving Monkey", function(arg2, arg3, fp, arg4)
					if arg3 == "Footprints" then arg2.footprints = type(fp) == "table" and fp or nil
					elseif arg3 == "HatState" then arg2.ownsHat = fp == true; if arg2.ownsHat then arg2.pickup = nil end
					elseif arg3 == "HatDropped" then
						arg2.pickup = (typeof(fp) == "CFrame" and fp.Position) or (typeof(fp) == "Vector3" and fp) or (typeof(arg4) == "CFrame" and arg4.Position) or (typeof(arg4) == "Vector3" and arg4) or nil
						arg2.dropped = tick()
					elseif arg3 == "ClearHatPickup" then arg2.pickup = nil
					elseif arg3 == "MonkeyFalling" then arg2.monkey = typeof(fp) == "Instance" and fp or arg2.monkey; arg2.landed = tick()
					elseif arg3 == "MonkeyLanded" then arg2.landed = tick()
					elseif arg3 == "MonkeyRetreat" or arg3 == "MonkeyDefeated" then arg2.landed = nil end
				end)
				if not v11.landed and not v11.pickup and tick() - (v11.initialized or 0) > 30 then
					v11.initialized = tick(); arg:FireServer("Initialize"); task.wait(1)
				end
				local bp = localPlayer:FindFirstChild("Backpack")
				local ch = localPlayer.Character
				if v11.ownsHat or (bp and bp:FindFirstChild("Adventurer's Hat")) or (ch and ch:FindFirstChild("Adventurer's Hat")) then
					v11.pickup = nil
					if F.HiddenSettle((F.GetNpcPosition("Adventurer") or Vector3.new(-1680, 48, 175)) + Vector3.new(0, 1.5, 4), 8) then
						arg:FireServer("ReturnHat"); task.wait(1)
						if not arg.Completed then pcall(F.TalkHiddenNpc, "Adventurer", { "Return the hat", "You're welcome." }) end
						HiddenEvent.checked = 0; task.wait(1.5)
					end
					return "Return Adventurer's Hat"
				end
				local wo = workspace:FindFirstChild("_WorldOrigin")
				local hat = wo and wo:FindFirstChild("Adventurer's Hat")
				local handle = hat and hat:FindFirstChild("Handle")
				if handle then v11.pickup = v11.pickup or handle.Position end
				if v11.pickup then
					local position = (handle and handle.Position) or v11.pickup
					if F.HiddenGoTo(position + Vector3.new(0, 2, 0), 8) then
						F.HiddenHold(CFrame.new(position + Vector3.new(0, 2, 0)))
						local pr = handle and handle:FindFirstChildOfClass("ProximityPrompt")
						if pr and pr.Enabled and type(fireproximityprompt) == "function" then
							pcall(fireproximityprompt, pr)
						else
							arg:FireServer("ClaimHat")
						end
						task.wait(1)
					end
					if not hat and tick() - (v11.dropped or 0) > 20 then v11.pickup = nil end
					return "Pick up Adventurer's Hat"
				end
				local monkey = nil
				for _, child in ipairs(workspace.Enemies:GetChildren()) do
					if child.Name == "Monkey" and child:GetAttribute("LocalEnemy") == localPlayer.Name then monkey = child; break end
				end
				local hrp = monkey and monkey:FindFirstChild("HumanoidRootPart")
				if hrp and v11.landed then
					HiddenEvent.stallGrace = tick() + 5
					if F.HiddenGoTo(hrp.Position + Vector3.new(0, 2, 4), 12) then
						F.HiddenHold(hrp.CFrame * CFrame.new(0, 2, 4))
						F.EquipHiddenWeapon("Melee")
						if os.clock() - (HiddenEvent.lastHit or 0) >= 0.4 then
							HiddenEvent.lastHit = os.clock()
							pcall(function() HiddenModules.RegisterAttack:FireServer(0.3) end)
							pcall(function() HiddenModules.RegisterHit:FireServer(hrp, { { monkey, hrp } }) end)
						end
					end
					return "Catch thieving monkey"
				end
				if not v11.footprints then return "Waiting for thieving monkey", true end
				local vec, n = Vector3.zero, 0
				for _, fp in pairs(v11.footprints) do
					if typeof(fp) == "CFrame" then vec += fp.Position; n += 1 end
				end
				local position = (n > 0 and vec / n) or (ch and ch:GetPivot().Position) or Vector3.zero
				local bestD, bestTree = nil, nil
				for _, tree in ipairs(CollectionService:GetTagged("ValidMonkeyTree")) do
					local m = (tree:GetPivot().Position - position).Magnitude
					if not bestD or m < bestD then bestD = m; bestTree = tree end
				end
				local bestLeaf = nil
				for _, d in ipairs(bestTree and F.HiddenGetDescendantsCached(bestTree) or {}) do
					if d.Name == "Leaves" and d:IsA("BasePart") and d:HasTag("M1HitRegistry") then
						if not bestLeaf or (d.Position - position).Magnitude < (bestLeaf.Position - position).Magnitude then bestLeaf = d end
					end
				end
				if bestLeaf then
					if F.HiddenGoTo(bestLeaf.Position + Vector3.new(0, 0, 6), 10) then
						F.HiddenHold(CFrame.new(bestLeaf.Position + Vector3.new(0, 0, 6)))
						F.HitHiddenPart(bestLeaf)
					end
					return "Shake monkey tree"
				end
				if bestTree and F.HitHiddenTriggers({ bestTree }) then return "Shake monkey tree" end
				return "Follow monkey footprints", true
			end,
		}

		tbl9[21] = {
			Island = "Underwater City",
			Name = "Fishman Karate",
			Run = function(arg)
				if arg:InvokeServer("Initialize") == true then
					arg:InvokeServer("Complete"); HiddenEvent.checked = 0; task.wait(2)
					return "Fishman Karate light complete"
				end
				return "Waiting for sealed door", true
			end,
		}

		tbl9[22] = {
			Island = "Underwater City",
			Name = "Beyond the Bubble",
			Run = function(arg)
				local enemy = F.FindHiddenEnemy({ "Evil Wraith" }, Vector3.new(61696, 532, -1420), 400)
				if enemy then F.KillHiddenEnemy(enemy); return "Defeat Evil Wraith" end
				local chest = CollectionService:GetTagged("CursedChest")[1]
				if chest then
					local part = chest:IsA("BasePart") and chest or chest:FindFirstChildWhichIsA("BasePart", true)
					if part and F.HiddenSettle(part.Position + Vector3.new(0, 3, 0), 9) then
						arg:InvokeServer("OpenChest"); HiddenEvent.checked = 0; task.wait(2)
					end
					return "Open cursed chest"
				end
				F.HiddenGoTo(Vector3.new(61696, 532, -1420), 30)
				return "Ride bubble to cavern", localPlayer:DistanceFromCharacter(Vector3.new(61696, 532, -1420)) < 40
			end,
		}

		tbl9[23] = {
			Island = "Magma Village",
			Name = "Evil Slimes",
			Run = function()
				local magma = workspace.Map:FindFirstChild("Magma")
				local locs = magma and magma:FindFirstChild("BonusMoment_Locations")
				local geyser = locs and locs:FindFirstChild("SlimeGeyser")
				if not geyser then return "Waiting for slime geyser", true end
				local pos = geyser:GetPivot().Position
				for _, child in ipairs(workspace.Enemies:GetChildren()) do
					if string.find(child.Name, "Slime") and F.IsHiddenTarget(child) and (child:GetPivot().Position - pos).Magnitude < 400 then
						F.KillHiddenEnemy(child); return "Defeat Evil Slimes"
					end
				end
				local parts = {}
				for _, d in ipairs(F.HiddenGetDescendantsCached(geyser)) do
					if d:IsA("BasePart") and d:HasTag("M1HitRegistry") then table.insert(parts, d) end
				end
				if #parts == 0 then return "Waiting for slime geyser", true end
				table.sort(parts, function(a, b) return localPlayer:DistanceFromCharacter(a.Position) < localPlayer:DistanceFromCharacter(b.Position) end)
				F.HitHiddenPart(parts[1])
				return "Smash slime geyser"
			end,
		}

		tbl9[24] = {
			Island = "Sky",
			Name = "Unexpected Guest",
			RetryDelay = 600,
			Run = function(arg)
				local v11 = F.GetHiddenState("Unexpected Guest", function(arg2, arg3)
					if arg3 == "Cleared" then arg2.cleared = true
					elseif arg3 == "VaultGuards" or arg3 == "ArchOpen" then arg2.guards = true
					elseif arg3 == "AmbushCleared" then arg2.ambushCleared = true
					elseif arg3 == "VaultOpened" then arg2.vaultOpened = true
					elseif arg3 == "DoorSealed" or arg3 == "Occupants" then
						arg2.cleared = nil; arg2.guards = nil; arg2.ambushCleared = nil; arg2.vaultOpened = nil
					end
				end)
				local sky = workspace.Map:FindFirstChild("Sky")
				local skyCastle = sky and sky:FindFirstChild("SkyCastle")
				if not skyCastle or not arg.Active then return "Waiting for Sky Castle guests", true end
				local skyInterior = skyCastle:FindFirstChild("SkyInterior")
				local vault = skyInterior and skyInterior:FindFirstChild("Vault")
				if v11.vaultOpened then
					local avc = workspace:FindFirstChild("AngelicVaultChest")
					local pos = (avc and avc:GetPivot().Position) or (vault and vault:GetPivot().Position)
					if pos and F.HiddenSettle(pos + Vector3.new(0, 3, 5), 10) then
						arg:InvokeServer("TakeChest"); HiddenEvent.checked = 0; task.wait(1.5)
					end
					return "Take vault treasure"
				end
				local pos = skyCastle:GetPivot().Position
				for _, child in ipairs(workspace.Enemies:GetChildren()) do
					if F.IsHiddenTarget(child) and (child:GetPivot().Position - pos).Magnitude < 350 then
						F.KillHiddenEnemy(child); return "Clear castle intruders"
					end
				end
				if v11.code and v11.ambushCleared and vault then
					if F.HiddenSettle(vault:GetPivot().Position + Vector3.new(0, 3, 6), 12) then
						arg:InvokeServer("VaultCodes"); arg:InvokeServer("TryCode", v11.code); task.wait(1.5)
					end
					return "Open Angelic Vault"
				end
				local letter = skyInterior and skyInterior:FindFirstChild("Letter")
				if letter and not v11.code then
					if F.HiddenSettle(letter.Position + Vector3.new(0, 3, 3), 8) then
						local resp = arg:InvokeServer("ReadLetter")
						v11.code = type(resp) == "string" and resp or nil; task.wait(1)
					end
					return "Read crumpled letter"
				end
				if v11.code and not v11.guards then
					arg:FireServer("CutsceneDone"); arg:FireServer("GuardsOut"); task.wait(2)
					return "Wait for vault guards"
				end
				local secretDoor = skyCastle:FindFirstChild("SecretDoor")
				if secretDoor and v11.cleared then
					local bestV, bestP = 0, nil
					for _, d in ipairs(F.HiddenGetDescendantsCached(secretDoor)) do
						if d:IsA("BasePart") then
							local vol = d.Size.X * d.Size.Y * d.Size.Z
							if vol > bestV then bestV = vol; bestP = d end
						end
					end
					if bestP and F.HiddenSettle(bestP.Position + Vector3.new(0, 0, 4), 10) then
						arg:FireServer("BreakDoor"); task.wait(1.5)
					end
					return "Break secret door"
				end
				F.HiddenGoTo(pos + Vector3.new(0, 20, 0), 60)
				return "Search castle", true
			end,
		}

		tbl9[25] = {
			Island = "Sky",
			Name = "The Clown's Jewels",
			RetryDelay = 600,
			Run = function(arg)
				local v11 = F.GetHiddenState("The Clown's Jewels", function(arg2, arg3, arg4, arg5)
					if arg3 == "CloudStruck" then arg2.chest = typeof(arg5) == "CFrame" and arg5.Position or nil; arg2.provoked = nil; arg2.ready = nil
					elseif arg3 == "Restore" then arg2.chest = typeof(arg4) == "CFrame" and arg4.Position or arg2.chest
					elseif arg3 == "ChestReady" then arg2.ready = typeof(arg4) == "CFrame" and arg4.Position or nil
					elseif arg3 == "Reset" or arg3 == "Setup" then arg2.chest = nil; arg2.ready = nil; arg2.provoked = nil end
				end)
				if v11.ready then
					if F.HiddenGoTo(v11.ready + Vector3.new(0, 3, 0), 4) then
						arg:FireServer("Collect"); v11.ready = nil; HiddenEvent.checked = 0; task.wait(1)
					end
					return "Collect Skylands treasure"
				end
				for _, v12 in ipairs(CollectionService:GetTagged("ClownJewelsGuard")) do
					if v12:GetAttribute("LocalEnemy") == localPlayer.Name and F.IsHiddenTarget(v12) then
						F.KillHiddenEnemy(v12); return "Defeat Sky Bandits"
					end
				end
				if v11.chest and localPlayer:DistanceFromCharacter(v11.chest) <= 25 then
					if workspace:FindFirstChild("ClownJewelsLockedChest") or workspace:FindFirstChild("ClownJewelsChest") then
						v11.missing = nil
					else
						v11.missing = v11.missing or tick()
						if tick() - v11.missing > 8 then v11.chest = nil; v11.missing = nil; v11.provoked = nil end
					end
				end
				if v11.chest then
					if F.HiddenSettle(v11.chest + Vector3.new(0, 3, 6), 12) and tick() - (v11.provoked or 0) > 15 then
						v11.provoked = tick(); arg:FireServer("Provoke"); task.wait(1); arg:FireServer("BeginFight")
					end
					return "Claim chained chest"
				end
				if not arg.Active then return "Treasure clouds quiet", true end
				local wo = workspace:FindFirstChild("_WorldOrigin")
				local pp = wo and wo:FindFirstChild("PersistentParts")
				local v12 = F.FindTaggedPartIn(pp and pp:FindFirstChild("ClownJewelsClouds"))
				if v12 then F.HitHiddenPart(v12); return "Break treasure cloud" end
				return "Waiting for treasure cloud", true
			end,
		}

		tbl9[26] = {
			Island = "Sky",
			Name = "Electric Fighting Teacher",
			Run = function()
				local v11 = F.GetChargedClouds()
				local electro = HiddenEvent.electro
				if not electro or tick() - electro.time > 5 then
					electro = { time = tick(), state = CommF:InvokeServer("ElectroQuestState") }
					HiddenEvent.electro = electro
				end
				local vector = F.GetNpcPosition("Mad Scientist") or Vector3.new(-4628.9, 12, -355.7)
				if electro.state == 6 then
					print("[ElectroQuest] compra=", CommF:InvokeServer("BuyElectro"))
					HiddenEvent.electroDelivered = true
					HiddenEvent.electro = nil; HiddenEvent.checked = 0
					return "Buy Electric"
				end
				if electro.state == 3 or electro.state == 4 then
					if F.HiddenSettle(vector + Vector3.new(0, 1.5, 4), 8) then
						F.ElectroTalk({ "hand it over" })
						local state = CommF:InvokeServer("ElectroQuestState")
						if state == 3 or state == 4 then
							CommF:InvokeServer("DeliverLightningBolt")
							state = CommF:InvokeServer("ElectroQuestState")
						end
						print("[ElectroQuest] estado tras entregar=", state)
						if state ~= 3 and state ~= 4 then
							print("[ElectroQuest] compra=", CommF:InvokeServer("BuyElectro"))
							HiddenEvent.electroDelivered = true
						end
						HiddenEvent.electro = nil; HiddenEvent.checked = 0; task.wait(1.5)
					end
					return "Deliver Lightning Bolt"
				end
				if electro.state ~= 1 and electro.state ~= 2 then
					if F.HiddenSettle(vector + Vector3.new(0, 1.5, 4), 8) then
						F.ElectroTalk({ "get you one" })
						print("[ElectroQuest] estado antes=", electro.state, "despues=", CommF:InvokeServer("ElectroQuestState"))
						HiddenEvent.electro = nil; task.wait(1)
					end
					return "Accept Electro quest"
				end
				for k, v12 in pairs(v11) do
					local hit = nil
					for _, v13 in ipairs(v12) do
						if v13.Parent and v13:HasTag("M1HitRegistry") then hit = v13; break end
					end
					hit = hit or (k.Parent and k:HasTag("M1HitRegistry") and k)
					if hit then
						F.HitHiddenPart(hit); HiddenEvent.electro.time = tick() - 4
						return "Strike storm cloud"
					end
					v11[k] = nil
				end
				F.HiddenGoTo(Vector3.new(-5025, 820, -640), 200)
				return "Find charged storm cloud", true
			end,
		}

		tbl9[27] = {
			Island = "Fountain",
			Name = "Fountain Pipe Repair",
			Run = function(arg)
				local st = arg.MiscData and arg.MiscData._fountainPipeRepairState
				local wo = workspace:FindFirstChild("_WorldOrigin")
				local nodes = wo and wo:FindFirstChild("FountainPipeNodes")
				if not st or not nodes or not st.pipes then return "Waiting for fountain pipes", true end
				if not st.fullyRepaired then
					for _, child in ipairs(nodes:GetChildren()) do
						local attr = child:GetAttribute("FountainPipeRepairId")
						local pipe = attr and st.pipes[attr]
						if pipe and pipe.currentSteps ~= 0 then
							F.HitHiddenPart(child)
							return "Rotate pipe (" .. st.repairedCount .. "/" .. st.totalPipes .. ")"
						end
					end
					return "Waiting for water flow", true
				end
				local seat = st.boat and st.boat:FindFirstChild("FakeVehicleSeat")
				if seat and F.HiddenSettle(seat.Position + Vector3.new(0, 3, 0), 5) then
					arg:InvokeServer("TurnIn"); HiddenEvent.checked = 0; task.wait(3)
				end
				return "Launch stuck ship"
			end,
		}

		tbl9[28] = {
			Island = "Colosseum",
			Name = "King's Apprentice",
			Run = function(arg)
				local vector = F.GetNpcPosition("Colosseum Emperor") or Vector3.new(-1846.5, 90, -3333.6)
				local arena = workspace:FindFirstChild("King's Apprentice")
				if arg.Progress == 1 then
					if F.HiddenSettle(vector + Vector3.new(0, 1.5, 4), 8) then
						arg:FireServer("Report"); task.wait(1.5); HiddenEvent.checked = 0
					end
					return "Report to Emperor"
				end
				local hb = arena and arena:FindFirstChild("StartMatchHitbox")
				local enemy = hb and F.FindHiddenEnemy({ "Gladiator", "Upgraded Gladiator", "Supreme Gladiator" }, hb.Position, 250)
				if enemy then F.KillHiddenEnemy(enemy); return "Defeat gladiators" end
				if not arg.Active then
					if F.HiddenSettle(vector + Vector3.new(0, 1.5, 4), 8) then arg:FireServer("Interact"); task.wait(1.5) end
					return "Accept Emperor challenge"
				end
				if hb and F.HiddenSettle(hb.Position + Vector3.new(0, 3, 0), 6) and tick() - (HiddenEvent.matchStarted or 0) > 20 then
					HiddenEvent.matchStarted = tick(); arg:FireServer("StartMatch")
				end
				return "Enter Colosseum arena"
			end,
		}

		tbl9[29] = {
			Island = "Colosseum",
			Name = "Legendary Creator Statues",
			RetryDelay = 1800,
			Precheck = function()
				if not F.GetHiddenFruitM1() then
					local ok, msg = F.EnsureHiddenFruit("Legendary Creator Statues")
					if not ok then return false, msg or "needs a Blox Fruit for Fruit statue" end
				end
				return true
			end,
			Run = function()
				local colo = workspace.Map:FindFirstChild("Colosseum")
				local podiums = colo and colo:FindFirstChild("PodiumModels")
				if not podiums then return "Waiting for statues", true end
				local v11 = F.GetHiddenState("Legendary Creator Statues", function(arg, arg2, arg3)
					if typeof(arg3) == "Instance" then arg3 = arg3.Name end
					if arg2 == "PodiumLit" then arg[arg3] = true
					elseif arg2 == "PodiumHit" then arg.seen = arg.seen or {}; arg.seen[arg3] = (arg.seen[arg3] or 0) + 1
					elseif arg2 == "PodiumWrong" or arg2 == "Loaded" or arg2 == "Completed" then
						for _, k in ipairs({ "Melee", "Sword", "Fruit", "Gun" }) do arg[k] = nil end
						arg.seen = nil; arg.tries = nil
					end
				end)
				for _, k in ipairs({ "Sword", "Fruit", "Melee", "Gun" }) do
					local m = podiums:FindFirstChild(k)
					local box = m and m:FindFirstChild("PodiumTouchBox")
					if box and not v11[k] then
						if localPlayer:DistanceFromCharacter(box.Position) > 12 then
							F.HiddenMove(box.CFrame * CFrame.new(0, 3, 9))
						else
							if not F.HiddenSettle((box.CFrame * CFrame.new(0, 3, 6)).Position, 10) then return "Go to " .. k .. " statue" end
							if k == "Fruit" then
								if not F.GetHiddenFruitM1() then F.EnsureHiddenFruit("Fruit statue") end
								if not F.GetHiddenFruitM1() or not F.EquipHiddenWeapon("Blox Fruit") then
									HiddenEvent.skipped["Legendary Creator Statues"] = tick() + 1800
									return "Need Blox Fruit for Fruit statue", true
								end
								F.UseHiddenSkillAt(box)
							elseif k == "Gun" then
								if not F.ShootHiddenGunAt(box) then return "Getting gun for statue" end
							else
								if not F.EquipHiddenWeapon(k) then return "Need " .. k .. " weapon", true end
								if os.clock() - (HiddenEvent.lastHit or 0) >= 0.6 then
									HiddenEvent.lastHit = os.clock()
									pcall(function() HiddenModules.RegisterAttack:FireServer(0.3) end)
									pcall(function() HiddenModules.RegisterHit:FireServer(box) end)
									v11.tries = v11.tries or {}
									v11.tries[k] = (v11.tries[k] or 0) + 1
									if v11.tries[k] >= 10 and not (v11.seen and v11.seen[k]) then v11[k] = true end
								end
							end
						end
						return "Power " .. k .. " statue"
					end
				end
				HiddenEvent.checked = 0
				return "Waiting for statues", true
			end,
		}

		tbl9[30] = {
			Island = "Marine Fortress",
			Name = "Fortress Flagpole",
			Run = function(arg)
				local v11 = F.GetHiddenState("Fortress Flagpole", function(arg2, arg3, arg4, arg5, _, arg7)
					if arg3 == "Setup" then
						arg2.flag = typeof(arg4) == "CFrame" and arg4.Position or arg2.flag
						arg2.rope = typeof(arg5) == "CFrame" and arg5.Position or arg2.rope
						arg2.hasRope = arg7 == true; arg2.time = tick()
					elseif arg3 == "Started" then arg2.rope = typeof(arg4) == "CFrame" and arg4.Position or arg2.rope
					elseif arg3 == "RopeTaken" then arg2.hasRope = true end
				end)
				if not v11.time or tick() - v11.time > 20 then
					v11.time = tick(); arg:FireServer("Init"); task.wait(1.5); return "Check flagpole"
				end
				if v11.hasRope and v11.flag then
					if F.HiddenSettle(v11.flag + Vector3.new(0, 3, 0), 3) then
						F.SetHiddenStep("Raise flag and dodge"); F.HoistHiddenFlag(arg, v11.flag + Vector3.new(0, 3, 0)); v11.time = nil
					end
					return "Raise flag"
				end
				if not arg.Active or not v11.rope then
					local Parlus = F.GetNpcPosition("Parlus")
					if Parlus and F.HiddenSettle(Parlus + Vector3.new(0, 1.5, 3), 8) then arg:FireServer("Start"); task.wait(1.5) end
					return "Talk to Parlus"
				end
				if F.HiddenSettle(v11.rope + Vector3.new(0, 3, 0), 6) then
					arg:FireServer("TakeRope"); task.wait(1.5); v11.time = nil
				end
				return "Take hidden rope"
			end,
		}

		tbl9[31] = {
			Island = "Frozen Village",
			Name = "Breaking the Ice",
			Run = function()
				local iceberg = workspace:FindFirstChild("Iceberg")
				local rock = iceberg and iceberg:FindFirstChild("IceRock")
				if not rock then return "Waiting for ice block", true end
				F.HitHiddenPart(rock)
				return "Break ice around Ability Teacher"
			end,
		}

		tbl9[32] = {
			Island = "Middle Town",
			Name = "Early Access",
			RetryDelay = 600,
			Run = function(arg)
				local ea = HiddenEvent.earlyAccess
				if not ea or tick() - ea.time > 8 then
					ea = { time = tick(), available = arg:InvokeServer("IsAvailable") == true, stage = arg:InvokeServer("GetState") }
					HiddenEvent.earlyAccess = ea
				end
				local n = tonumber(ea.stage) or 0
				local function fn(arg2, ...)
					if not F.HiddenSettle(arg2, 8) then return end
					for _, cmd in ipairs({ ... }) do
						local _, s2 = arg:InvokeServer(cmd)
						if type(s2) == "number" then ea.stage = s2 end
						task.wait(0.5)
					end
					ea.time = 0
				end
				local npcs = workspace:FindFirstChild("NPCs")
				local fan = npcs and npcs:FindFirstChild("robotmega superfan")
				local fanPos = (fan and fan:GetPivot().Position + Vector3.new(0, 1.5, 3)) or Vector3.new(-1044.5, 26, 1683)
				if n == 0 then
					if not ea.available then return "DevBros not visiting now", true end
					fn(fanPos, "InteractQuestGiver", "AcceptQuest"); return "Talk to robotmega superfan"
				elseif n == 1 then
					local wo = workspace:FindFirstChild("_WorldOrigin")
					local assets = wo and wo:FindFirstChild("EarlyAccessBonusMomentAssets")
					local spot = assets and assets:FindFirstChild("KeySpot")
					fn((spot and spot.Position + Vector3.new(0, 3, 0)) or Vector3.new(-1052, 13, 1781), "CollectKey")
					return "Find Rear Door Key"
				elseif n == 2 then
					fn(Vector3.new(-1091.8, 14, 1806), "InteractMansionDoor"); return "Open rear door"
				elseif n == 3 then
					HiddenEvent.infiltration = HiddenEvent.infiltration or tick()
					if tick() - HiddenEvent.infiltration > 9 then
						HiddenEvent.infiltration = nil
						local piv = localPlayer.Character and localPlayer.Character:GetPivot().Position
						if piv then fn(piv, "FinishInfiltration") end
					end
					return "Sneak into dev room"
				elseif n == 4 then
					fn(fanPos, "InteractQuestGiver", "ClaimReward"); HiddenEvent.checked = 0; return "Report to superfan"
				end
				return "Waiting for Early Access", true
			end,
		}

		tbl9[33] = {
			Island = "Middle Town",
			Name = "Lookout",
			RetryDelay = 1200,
			Run = function(arg)
				local lookout = HiddenEvent.lookout
				if not lookout or tick() - lookout.time > 10 then
					local resp = arg:InvokeServer("GetProgress")
					lookout = { time = tick(), progress = type(resp) == "table" and resp or nil }
					HiddenEvent.lookout = lookout
				end
				local progress = lookout.progress
				if not progress then return "Waiting for Experienced Captain", true end
				local npcs = workspace:FindFirstChild("NPCs")
				local cap = npcs and npcs:FindFirstChild("Experienced Captain")
				if progress.Unlocked then
					if cap and F.HiddenSettle(cap:GetPivot().Position + Vector3.new(0, 1.5, 4), 10) then
						HiddenEvent.lookout = nil; return F.RunHiddenLookout(arg)
					end
					return "Go to Experienced Captain"
				end
				if (progress.SecondsRemaining or 0) > 0 then
					local n = progress.SecondsRemaining - (tick() - lookout.time)
					if n > 300 then
						HiddenEvent.retryOverride = HiddenEvent.retryOverride or {}
						HiddenEvent.retryOverride.Lookout = n - 60
					end
					return "Captain cooldown (" .. FormatMagnetTime(math.max(0, n)) .. ")", n > 300
				end
				if cap and F.HiddenSettle(cap:GetPivot().Position + Vector3.new(0, 1.5, 4), 10) then
					arg:InvokeServer("AdvanceIntroduction"); HiddenEvent.lookout = nil; task.wait(1)
				end
				return "Talk to Captain (" .. tostring(progress.IntroVisits or 0) .. "/3)"
			end,
		}

		tbl9[34] = {
			Island = "Middle Town",
			Name = "X Marks The Spot",
			Run = function(moment)
				Runtime.Mode = "SECRET"; Runtime.Step = "XMark"
				if not moment then Runtime.XMark.treeSince = nil; return "Waiting for X Marks The Spot", true end
				local state = moment.MiscData and moment.MiscData._xMarksTheSpotState
				if not state then
					if tick() - (Runtime.XMark.initAt or 0) > 2 then
						Runtime.XMark.initAt = tick(); pcall(function() moment:FireServer("Initialize") end)
					end
					return "Initialize treasure map"
				end
				local stage = tostring(state.stage or "Tree")
				Runtime.Step = stage
				if stage == "Tree" then
					local map = workspace:FindFirstChild("Map")
					local town = map and map:FindFirstChild("Town")
					local tree = town and town:FindFirstChild("Tree")
					if not tree then Runtime.XMark.treeSince = nil; return "Waiting for Middle Town tree", true end
					local best, bestD = nil, nil
					local _, hrp = F.getCharacter()
					for _, p in ipairs(CollectionService:GetTagged("M1HitRegistry")) do
						if p:IsA("BasePart") and p:IsDescendantOf(tree) then
							local d = (p.Position - hrp.Position).Magnitude
							if not bestD or d < bestD then best = p; bestD = d end
						end
					end
					if not best then
						Runtime.XMark.treeSince = Runtime.XMark.treeSince or tick()
						if tick() - Runtime.XMark.treeSince >= 6 then
							Runtime.XMark.treeSince = nil
							F.HopHiddenServer("XMark tree unavailable")
						end
						return "Scanning XMark tree", false
					end
					Runtime.XMark.treeSince = nil
					if localPlayer:DistanceFromCharacter(best.Position) > 11 then
						F.HiddenMove(best.CFrame * CFrame.new(0, 0, 6)); return "Go to XMark tree"
					end
					F.HiddenHold(hrp.CFrame); F.EquipHiddenWeapon("Melee")
					if os.clock() - Runtime.XMark.lastHit >= 0.35 then
						Runtime.XMark.lastHit = os.clock(); Runtime.XMark.hits += 1
						pcall(function() HiddenModules.RegisterAttack:FireServer(0.3) end)
						pcall(function() HiddenModules.RegisterHit:FireServer(best) end)
						local melee = F.NameWeapon("Melee", true); if melee then pcall(function() melee:Activate() end) end
						if Runtime.XMark.hits >= 10 then
							Runtime.XMark.hits = 0; pcall(function() moment:FireServer("Initialize") end)
						end
					end
					return "Shake tree for Treasure Map"
				end
				Runtime.XMark.hits = 0
				if stage == "Pickup" then
					if state.pickupCFrame and F.HiddenSettle(state.pickupCFrame.Position + Vector3.new(0, 2, 0), 6) then
						pcall(function() moment:FireServer("PickupMap") end); task.wait(0.4)
					end
					return "Pick up Treasure Map"
				elseif stage == "Map" then
					if state.mapPieceCFrame and F.HiddenSettle(state.mapPieceCFrame.Position + Vector3.new(0, 2, 0), 6) then
						pcall(function() moment:FireServer("CollectCheckpoint") end); task.wait(0.35)
					end
					return "Collect map piece #" .. tostring((state.checkpointIndex or 0) + 1)
				elseif stage == "Dig" then
					if state.targetCFrame then
						local wo = workspace:FindFirstChild("_WorldOrigin")
						local pp = wo and wo:FindFirstChild("PersistentParts")
						local t = (pp and pp:FindFirstChild("X Marks The Spot"))
						t = (t and t:IsA("BasePart") and t) or F.FindTaggedPartNear(state.targetCFrame.Position, 10)
						if t then F.HitHiddenPart(t) else F.HiddenGoTo(state.targetCFrame.Position + Vector3.new(0, 3, 5), 6) end
						return "Dig at X (" .. tostring(state.hits or 0) .. "/3)"
					end
					return "Waiting for dig spot"
				elseif stage == "Chest" then
					local wo = workspace:FindFirstChild("_WorldOrigin")
					local pp = wo and wo:FindFirstChild("PersistentParts")
					local chest = pp and pp:FindFirstChild("Buried Treasure")
					local prompt = chest and chest:FindFirstChildWhichIsA("ProximityPrompt", true)
					if prompt and F.HiddenSettle(prompt.Parent.Position + Vector3.new(0, 2, 3), 6) then
						pcall(fireproximityprompt, prompt); task.wait(0.5)
					end
					return "Open Buried Treasure"
				elseif stage == "Enemies" then
					local pos = state.targetCFrame and state.targetCFrame.Position or (localPlayer.Character and localPlayer.Character:GetPivot().Position) or Vector3.zero
					local enemy = F.FindHiddenEnemy({ "Desert Skeleton" }, pos, 300)
					if enemy then F.KillHiddenEnemy(enemy) end
					return "Defeat treasure guards"
				elseif stage == "Completing" then
					HiddenEvent.checked = 0
					return "Completing X Marks The Spot"
				end
				return "XMark: " .. stage
			end,
		}

		tbl9[35] = {
			Island = "Pirate Village",
			Name = "Windmill Maintenance",
			Run = function()
				local pirate = workspace.Map:FindFirstChild("Pirate")
				local rig = pirate and pirate:FindFirstChild("WindmillRig")
				rig = rig and rig:FindFirstChild("Windmill_rig")
				if not rig then return "Waiting for windmill", true end
				if not F.EquipHiddenWeapon("Sword") then return "Need sword to cut ropes", true end
				if not HiddenEvent.windmill then
					HiddenEvent.windmill = { cut = {} }
					HiddenEvent.windmill.connection = F.ListenHiddenMoment("Windmill Maintenance", function(arg, arg2)
						if arg == "RopeCut" then HiddenEvent.windmill.cut[arg2] = true end
					end)
				end
				for i_ = 1, 5 do
					local rope = rig:FindFirstChild("Rope" .. i_ .. "A")
					if rope and not HiddenEvent.windmill.cut["Rope" .. i_] and rope.Transparency < 1 then
						if localPlayer:DistanceFromCharacter(rope.Position) > 12 then
							F.HiddenMove(rope.CFrame * CFrame.new(0, 0, 5))
						elseif os.clock() - (HiddenEvent.lastHit or 0) >= 0.6 then
							HiddenEvent.lastHit = os.clock()
							pcall(function() HiddenModules.RegisterAttack:FireServer(0.3) end)
							pcall(function() HiddenModules.RegisterHit:FireServer(rope) end)
						end
						return "Cut windmill rope " .. i_ .. "/5"
					end
				end
				return "Waiting for windmill", true
			end,
		}

		tbl9[36] = {
			Island = "Jungle",
			Name = "Zipline Repair",
			Run = function(arg)
				local zipline = HiddenEvent.zipline
				if not zipline or tick() - zipline.time > 30 then
					local connZip
					connZip = F.ListenHiddenMoment("Zipline Repair", function(arg2, arg3, _, _, _, arg7, arg8)
						if arg2 == "Setup" and typeof(arg3) == "CFrame" then
							HiddenEvent.zipline = { time = tick(), pickup = arg3.Position, target = arg7, source = arg8 }
							connZip:Disconnect()
						end
					end)
					arg:FireServer("Initialize"); task.wait(2)
					if connZip.Connected then connZip:Disconnect() end
					return "Locate grappling hook"
				end
				local ch = localPlayer.Character
				local bp = localPlayer:FindFirstChild("Backpack")
				local hook = (ch and ch:FindFirstChild("Grappling Hook")) or (bp and bp:FindFirstChild("Grappling Hook"))
				if not hook then
					if F.HiddenSettle(zipline.pickup + Vector3.new(0, 2, 0), 6) then
						arg:FireServer("PickupTool"); task.wait(1.5)
					end
					return "Pick up grappling hook"
				end
				if F.HiddenSettle(zipline.source + Vector3.new(0, 4, 0), 6) and ch then
					local hum = ch:FindFirstChildOfClass("Humanoid")
					if hook.Parent ~= ch and hum then pcall(hum.EquipTool, hum, hook); task.wait(0.5) end
					local hrp = ch:FindFirstChild("HumanoidRootPart")
					if hrp then
						local v11 = require(ReplicatedStorage.Util.Trajectory).getArcAim(hrp.Position, zipline.target)
						arg:InvokeServer("Throw", "Grappling Hook", v11)
						HiddenEvent.checked = 0; task.wait(2)
					end
				end
				return "Throw zipline hook"
			end,
		}

		tbl9[37] = {
			Island = "Desert",
			Name = "Archaeologist's Tablet",
			Run = function()
				local tab = workspace:FindFirstChild("Archaeologist's Tablet")
				local pillars = tab and tab:FindFirstChild("Pillars")
				if not pillars then return "Waiting for tablet", true end
				for _, child in ipairs(pillars:GetChildren()) do
					local attr = child:GetAttribute("NumHits") or 0
					if attr < 3 then
						local layer = child:FindFirstChild("SandLayer" .. (attr + 1)) or child:FindFirstChild("SandLayer3")
						if layer then F.HitHiddenPart(layer) end
						return "Clear sand " .. child.Name .. " (" .. attr .. "/3)"
					end
				end
				return "Waiting for completion", true
			end,
		}

		tbl9[38] = {
			Island = "Desert",
			Name = "Rescue Hasan",
			RetryDelay = 600,
			Run = function(arg)
				local npcs = workspace:FindFirstChild("NPCs")
				local hasan = npcs and npcs:FindFirstChild("Hasan")
				local position = (hasan and hasan:GetPivot().Position) or Vector3.new(1308, 23, 4492)
				if (arg.Progress or 0) >= 1 then
					if hasan and F.HiddenSettle(position + Vector3.new(0, 1.5, 4), 10) then
						arg:FireServer("Interact"); HiddenEvent.checked = 0; task.wait(1.5)
					end
					return "Talk to Hasan"
				end
				local enemy = F.FindHiddenEnemy({ "Desert Skeleton" }, Vector3.new(1300, 15, 4460), 250)
				if enemy then
					HiddenEvent.farmHeight = 25; F.KillHiddenEnemy(enemy); HiddenEvent.farmHeight = nil
					HiddenEvent.hasanTries = 0; return "Kill Desert Skeleton"
				end
				local rh = workspace:FindFirstChild("Rescue Hasan")
				local trig = rh and rh:FindFirstChild("CutsceneTrigger")
				if not trig then return "Waiting for pyramid scene", true end
				if tick() - (HiddenEvent.hasanHelped or 0) < 90 then
					HiddenEvent.stallGrace = tick() + 20; return "Waiting for skeletons"
				end
				local tries = HiddenEvent.hasanTries or 0
				if tries >= 2 and tries < 4 and hasan then
					if F.HiddenSettle(position + Vector3.new(0, 1.5, 4), 10) then
						arg:FireServer("Interact"); HiddenEvent.checked = 0; HiddenEvent.hasanTries = tries + 1; task.wait(1.5)
					end
					return "Talk to Hasan"
				end
				if tries >= 4 then
					HiddenEvent.hasanTries = 0; HiddenEvent.skipped["Rescue Hasan"] = tick() + 600; HiddenEvent.current = nil
					return "Hasan intro failed, retry later", true
				end
				if not HiddenEvent.hasanEntering then
					if not F.HiddenSettle(trig.Position + Vector3.new(0, 5, 38), 8) then return "Go to pyramid" end
					F.HiddenRelease(); F.cancelTween(); task.wait(1.5)
					HiddenEvent.hasanEntering = tick()
					local hrp = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
					if hrp then hrp.CFrame = CFrame.new(trig.Position + Vector3.new(0, 4, 0)) end
				end
				HiddenEvent.stallGrace = tick() + 30
				local okH = F.RunHiddenDialogue({ "Help Hasan" }, 14)
				HiddenEvent.hasanEntering = nil
				if okH then HiddenEvent.hasanHelped = tick(); HiddenEvent.hasanTries = 0; return "Help Hasan" end
				HiddenEvent.hasanTries = tries + 1
				return "Enter pyramid again"
			end,
		}

		tbl9[39] = {
			Island = "Desert",
			Name = "Prickly Harvest",
			Requires = "Sea1/Desert/Rescue Hasan",
			RetryDelay = 900,
			Run = function(arg)
				local npcs = workspace:FindFirstChild("NPCs")
				local merchant = npcs and npcs:FindFirstChild("Desert Merchant")
				local flag = arg:InvokeServer("TurnInReady") == true
				if flag or not HiddenEvent.cactusStarted then
					if merchant and F.HiddenSettle(merchant:GetPivot().Position + Vector3.new(0, 1.5, 4), 10) then
						local resp = arg:InvokeServer("Interact")
						HiddenEvent.cactusStarted = resp == "StartQuest" or resp == "InProgress"
						if resp == "Unavailable" then return "Cacti not blooming", true end
					end
					return flag and "Turn in Cactus Petals" or "Talk to Desert Merchant"
				end
				local desert = workspace.Map:FindFirstChild("Desert")
				local cacti = desert and desert:FindFirstChild("Cacti")
				if not cacti then return "Waiting for cacti", true end
				local bestD, bestT = math.huge, nil
				for _, child in ipairs(cacti:GetChildren()) do
					local trunk = child:FindFirstChild("Trunk")
					if trunk and trunk:HasTag("M1HitRegistry") then
						local d = localPlayer:DistanceFromCharacter(trunk.Position)
						if d < bestD then bestD = d; bestT = trunk end
					end
				end
				if bestT then F.HitHiddenPart(bestT); return "Harvest cactus" end
				return "Waiting for cacti", true
			end,
		}

		HiddenQuests = tbl9
	end

	-- Scheduler, Announcements, Finale, & Main Step
	F.HiddenAnnouncements = {
		{ "pirate sails", "Battle Plans" }, { "drilling", "Magma Ore Extraction" },
		{ "bananas", "Banana Tree" }, { "curious smell", "Chef's Kiss" },
		{ "rumbling echoes", "One Last Eruption" }, { "dark energy", "Frozen Defense" },
		{ "alarm has sounded", "Fortress Under Fire" }, { "bell shimmers", "Echoes Through the Clouds" },
		{ "skyland castle", "Unexpected Guest" }, { "sewer", "Sewer Gangs" },
		{ "clouds", "The Clown's Jewels" }, { "cell", "Lever Jailbreak" },
		{ "tavern", "Tavern Brawl" }, { "snow heavily", "Snowman" },
		{ "stands are filling", "Crowd Favorite" }, { "crowd wants a show", "Crowd Favorite" },
		{ "storm brews", "The Tyrant Awakens" }, { "invaded skylands", "Unexpected Guest" },
		{ "water is stirring", "Pearl of the Deep" }, { "fishman lord has risen", "Pearl of the Deep" },
		{ "junkyard", "Fountain Wire Repair" }, { "magnetized", "Fountain Wire Repair" },
		{ "military weaponry", "Fortress Under Fire" }, { "loud drilling", "Magma Ore Extraction" },
		{ "overflowing with bananas", "Banana Tree" }, { "fleet will be", "Battle Plans" },
		{ "lookouts have spotted", "Battle Plans" }, { "roar of excitement", "Crowd Favorite" },
		{ "light of a full moon", "Sewer Gangs" }, { "secret cloud", "The Clown's Jewels" },
		{ "skylands castle", "Unexpected Guest" },
	}
	F.HiddenAnnounceDriven = {}
	for _, v6 in ipairs(F.HiddenAnnouncements) do F.HiddenAnnounceDriven[v6[2]] = true end

	F.HiddenRemoteChecks = {
		["Crowd Favorite"] = function() return workspace:FindFirstChild("Ring") ~= nil end,
		["Archaeologist's Tablet"] = function() return workspace:FindFirstChild("Archaeologist's Tablet") ~= nil end,
		["Breaking the Ice"] = function() local ib = workspace:FindFirstChild("Iceberg"); return ib ~= nil and ib:FindFirstChild("IceRock") ~= nil end,
		["Rescue Hasan"] = function() local rh = workspace:FindFirstChild("Rescue Hasan"); return rh ~= nil and rh:FindFirstChild("CutsceneTrigger") ~= nil end,
		["Battle Plans"] = function() local v6 = F.GetHiddenIsland("Marine Fortress"); return v6 ~= nil and v6.World ~= nil and #F.ListHiddenRaidShips(v6.World.Position) > 0 end,
	}
	for _, v6 in ipairs(HiddenQuests) do
		if v6.BossNames and not F.HiddenRemoteChecks[v6.Name] then
			local bNames = v6.BossNames
			F.HiddenRemoteChecks[v6.Name] = function() return F.FindAwakenedBoss(nil, bNames) ~= nil end
		end
	end

	F.HiddenPresenceQuests = {
		["Battle Plans"] = "Marine Fortress", ["Magma Ore Extraction"] = "Magma Village",
		["Crowd Favorite"] = "Colosseum", ["Unexpected Guest"] = "Sky",
		["The Clown's Jewels"] = "Sky", Snowman = "Frozen Village",
		["Prickly Harvest"] = "Desert", ["The Thieving Monkey"] = "Jungle",
		["Tavern Brawl"] = "Pirate Village", ["Sewer Gangs"] = "Fountain",
	}

	function F.SaveHiddenSkip()
		if type(writefile) ~= "function" then return end
		local tbl9 = { skips = {} }
		for k, v6 in pairs(HiddenEvent.skipped) do
			if type(k) == "string" and not k:find("^Reward:") and v6 > tick() then
				tbl9.skips[k] = os.time() + math.floor(v6 - tick())
			end
		end
		pcall(function()
			if type(isfolder) == "function" and type(makefolder) == "function" and not isfolder("Quest Hub") then
				makefolder("Quest Hub")
			end
			writefile("Quest Hub/hidden_skip.json", HttpService:JSONEncode(tbl9))
		end)
	end

	function F.LoadHiddenSkip()
		if HiddenEvent.skipLoaded then return end
		HiddenEvent.skipLoaded = true
		pcall(function()
			if type(isfile) == "function" and isfile("Quest Hub/hidden_skip.json") then
				local data = HttpService:JSONDecode(readfile("Quest Hub/hidden_skip.json"))
				if type(data) == "table" then
					for k, skip in pairs(data.skips or {}) do
						local n = skip - os.time()
						if n > 0 and not HiddenEvent.skipped[k] then HiddenEvent.skipped[k] = tick() + n end
					end
				end
			end
		end)
	end

	function F.WatchHiddenAnnouncements()
		if HiddenEvent.watching then return end
		HiddenEvent.watching = true
		HiddenEvent.momentEvent = {}
		local function onText(txt)
			local low = string.lower(tostring(txt))
			for _, v7 in ipairs(F.HiddenAnnouncements) do
				if string.find(low, v7[1], 1, true) then
					HiddenEvent.announced = HiddenEvent.announced or {}
					HiddenEvent.announced[v7[2]] = tick()
					HiddenEvent.skipped[v7[2]] = nil
				end
			end
		end
		local bmr = ReplicatedStorage.Remotes:FindFirstChild("BonusMomentsRemoteEvent")
		if bmr then
			bmr.OnClientEvent:Connect(function(arg, sub)
				HiddenEvent.momentEvent[tostring(arg)] = tick()
				if sub == "Completed" or sub == "Finale" or sub == "Witness" or sub == "Loaded" then
					HiddenEvent.checked = 0
				end
			end)
		end
		task.spawn(function()
			local notifs = localPlayer:FindFirstChild("PlayerGui") and localPlayer.PlayerGui:WaitForChild("Notifications", 10)
			if notifs then
				notifs.DescendantAdded:Connect(function(d)
					if d:IsA("TextLabel") then task.wait(0.1); onText(d.Text) end
				end)
			end
		end)
		pcall(function()
			game:GetService("TextChatService").MessageReceived:Connect(function(arg)
				if not arg.TextSource then onText(arg.Text) end
			end)
		end)
	end

	function F.ClaimHiddenReward()
		local guide = HiddenModules.Guide
		if not guide or type(guide.getRewardTracker) ~= "function" then return false end
		local v6 = guide.getRewardTracker()
		local target = v6 and v6.Options and v6.Options.Target
		HiddenEvent.rewardSeen = HiddenEvent.rewardSeen or {}
		if typeof(target) == "Vector3" then
			HiddenEvent.rewardSeen[tostring(target)] = { position = target, time = tick() }
		end
		local rewardLock = HiddenEvent.rewardLock
		local v7 = rewardLock and HiddenEvent.rewardSeen[tostring(rewardLock)]
		if not v7 or tick() - v7.time > 8 or tick() < (HiddenEvent.skipped["Reward:" .. tostring(rewardLock)] or 0) then
			local bestD = nil; rewardLock = nil
			for k, v9 in pairs(HiddenEvent.rewardSeen) do
				if tick() - v9.time <= 8 and tick() >= (HiddenEvent.skipped["Reward:" .. k] or 0) then
					local d = localPlayer:DistanceFromCharacter(v9.position)
					if not bestD or d < bestD then rewardLock = v9.position; bestD = d end
				end
			end
			HiddenEvent.rewardLock = rewardLock
		end
		if typeof(rewardLock) ~= "Vector3" then return false end
		local v8 = F.FindHiddenNpc(rewardLock, 15)
		HiddenEvent.current = "Claim Reward"
		F.SetHiddenStep("Claim reward from " .. (v8 and v8.Name or "NPC"))
		if not v8 then F.HiddenGoTo(rewardLock + Vector3.new(0, 5, 0), 20); return true end
		if F.HiddenSettle(rewardLock + Vector3.new(0, 1.5, 4), 10) then
			HiddenEvent.dialogueBusy = tick() + 12
			pcall(function()
				local cb = HiddenModules.NpcList.List[v8.Name].DialogueCallback()
				if type(cb) == "table" and type(cb.Get) == "function" then cb:Get() end
			end)
			task.wait(1)
			local v9 = guide.getRewardTracker()
			local v10 = F.GetHiddenDialogueKey(v8.Name)
			if v10 and v9 and v9.Options and v9.Options.Target == rewardLock then
				pcall(guide.interactQuestGiver, v10)
			end
			HiddenEvent.checked = 0
			HiddenEvent.rewardSeen[tostring(rewardLock)] = nil
			HiddenEvent.rewardLock = nil
			local stillPending = false
			for _ = 1, 8 do
				task.wait(0.5)
				local v11 = guide.getRewardTracker()
				if v11 and v11.Options and v11.Options.Target == rewardLock then stillPending = true end
			end
			if stillPending then HiddenEvent.skipped["Reward:" .. tostring(rewardLock)] = tick() + 300 end
		end
		return true
	end

	function F.FindNeededAwakenedQuest(progress, hint)
		if type(hint) ~= "table" or not hint.Boss or not hint.Island then return nil end
		for _, quest in ipairs(HiddenQuests or {}) do
			local key = "Sea1/" .. quest.Island .. "/" .. quest.Name
			if progress[key] ~= true and quest.BossNames and F.IsHiddenBossHinted(hint, quest.HintIsland or quest.Island, quest.BossNames) then
				return quest
			end
		end
	end

	function F.TryNeededAwakenedHold(progress)
		if F.IsHiddenTaskLockValid(progress) then return false end
		local min = os.date("!*t").min
		if min < 50 or min > 58 then HiddenEvent.neededBossHold = nil; return false end
		local hint = F.GetHiddenRaidHint()
		local quest = F.FindNeededAwakenedQuest(progress, hint)
		if not quest then HiddenEvent.neededBossHold = nil; return false end
		if F.FindAwakenedBoss(nil, quest.BossNames) then
			HiddenEvent.neededBossHold = nil; HiddenEvent.deadHourIdleSince = nil; return false
		end
		HiddenEvent.neededBossHold = quest.Name
		HiddenEvent.deadHourIdleSince = nil; HiddenEvent.hopAt = nil
		HiddenEvent.current = quest.Name; HiddenEvent.currentIsland = quest.Island
		Runtime.Mode = "BOSS HOLD"; Runtime.Step = quest.Name
		F.SetHiddenStep("Wait " .. tostring(hint.Boss or "boss") .. " " .. math.max(0, math.floor(tonumber(hint.Seconds) or 0)) .. "s")
		if F.HiddenGoToIsland(quest.Island) then
			local island = F.GetHiddenIsland(quest.Island)
			local world = island and island.World
			if world then F.HiddenHold(world.CFrame * CFrame.new(0, 30, 0)) end
		end
		return true
	end

	local BonusMomentRF = ReplicatedStorage.Remotes:FindFirstChild("BonusMomentsRemoteFunction")
	local EarlyAccessProxy = {}
	function EarlyAccessProxy:InvokeServer(...)
		return BonusMomentRF and BonusMomentRF:InvokeServer("Early Access", ...)
	end

	function F.TryEarlyAccessP0(progress)
		local eaQuest = nil
		for _, q in ipairs(HiddenQuests or {}) do if q.Name == "Early Access" then eaQuest = q; break end end
		if not eaQuest or progress["Sea1/Middle Town/Early Access"] == true then return false end
		HiddenEvent.earlyAccess = HiddenEvent.earlyAccess or { time = 0 }
		local cache = HiddenEvent.earlyAccess
		if tick() - (cache.time or 0) > 3 then
			cache.time = tick()
			local ok1, avail = pcall(function() return EarlyAccessProxy:InvokeServer("IsAvailable") end)
			local ok2, stg = pcall(function() return EarlyAccessProxy:InvokeServer("GetState") end)
			if ok1 then cache.available = avail == true end
			if ok2 and tonumber(stg) then cache.stage = tonumber(stg) end
		end
		local stage = tonumber(cache.stage) or 0
		if not cache.available and stage <= 0 then return false end
		HiddenEvent.current = "Early Access"; HiddenEvent.currentIsland = "Middle Town"
		Runtime.Mode = "SECRET"; Runtime.Step = "Early Access"
		local text = eaQuest.Run(EarlyAccessProxy)
		F.SetHiddenStep(text or "Early Access")
		return true
	end

	local WorldTeleporterRF
	pcall(function() WorldTeleporterRF = require(ReplicatedStorage.Modules.Net):RemoteFunction("WorldTeleporter") end)

	function F.RunFinale()
		Runtime.Mode = "FINALE"; Runtime.Step = "The Finale"
		HiddenEvent.current = "The Finale"
		F.SetHiddenStep("Complete World Teleporter map")
		local data = localPlayer:FindFirstChild("Data")
		local level = data and data:FindFirstChild("Level")
		if localPlayer:GetAttribute("CompletedMap") == true or (level and level.Value >= 3000) then
			Runtime.Mode = "COMPLETE"; Runtime.Step = "40/40"
			F.SetHiddenStep("Level 3000 Complete")
			return true
		end
		local tp = CollectionService:GetTagged("WORLD_TELEPORTER")[1]
		if not tp then F.HiddenGoToIsland("Middle Town"); return true end
		local anchor = tp:FindFirstChild("Smokes") or tp:FindFirstChildWhichIsA("BasePart", true)
		if anchor and localPlayer:DistanceFromCharacter(anchor.Position) > 20 then
			F.HiddenMove(CFrame.new(anchor.Position + Vector3.new(0, 3, 0)))
			F.SetHiddenStep("Go to Finale gateway")
			return true
		end
		if localPlayer:GetAttribute("UnlockedGateways") ~= true then
			F.SetHiddenStep("Waiting for UnlockedGateways")
			return true
		end
		if WorldTeleporterRF and tick() - Runtime.FinaleLastRequest > 3 then
			Runtime.FinaleLastRequest = tick()
			F.SetHiddenStep("Sending CompleteMap")
			pcall(function() WorldTeleporterRF:InvokeServer({ Type = "GetLocations" }) end)
			local ok, res = pcall(function() return WorldTeleporterRF:InvokeServer({ Type = "CompleteMap" }) end)
			if ok and type(res) == "table" and res.ErrMessage then
				F.SetHiddenStep("Finale: " .. tostring(res.ErrMessage))
			end
			HiddenEvent.checked = 0
		end
		return true
	end

	function F.NearestHiddenSpawn(arg)
		local wo = workspace:FindFirstChild("_WorldOrigin")
		local ps = wo and wo:FindFirstChild("PlayerSpawns")
		local bestD, bestP = nil, nil
		if ps then
			for _, v11 in ipairs(F.HiddenGetDescendantsCached(ps)) do
				if v11:IsA("BasePart") then
					local m = (v11.Position - arg).Magnitude
					if not bestD or m < bestD then bestD = m; bestP = v11 end
				end
			end
		end
		return bestP and (bestP.Position + Vector3.new(0, 4, 0)), bestD
	end

	function F.PickHiddenParkSpot(arg)
		local tbl9 = {}
		for _, v6 in ipairs(HiddenQuests) do
			local island = F.HiddenPresenceQuests[v6.Name] and v6.Island
			if island and arg["Sea1/" .. v6.Island .. "/" .. v6.Name] ~= true and (not v6.Requires or arg[v6.Requires] == true) and not table.find(tbl9, island) then
				table.insert(tbl9, island)
			end
		end
		local park = HiddenEvent.park
		if park and (not table.find(tbl9, park.island) or tick() - park.since > 900) then
			local n = (table.find(tbl9, park.island) or 0) % math.max(#tbl9, 1) + 1
			park = tbl9[n] and { island = tbl9[n], since = tick() } or nil
		elseif not park and #tbl9 > 0 then
			park = { island = tbl9[1], since = tick() }
		end
		HiddenEvent.park = park
		if park then
			local v6 = F.GetHiddenIsland(park.island)
			if v6 and v6.World then
				local v7, v8 = F.NearestHiddenSpawn(v6.World.Position)
				if v7 and v8 < 2500 then return v7 end
				if v6.TeleportPoints and v6.TeleportPoints[1] then return v6.TeleportPoints[1].Position + Vector3.new(0, 4, 0) end
			end
		end
		local chPos = localPlayer.Character and localPlayer.Character:GetPivot().Position or Vector3.new(-826, 30, 1613)
		return F.NearestHiddenSpawn(chPos) or Vector3.new(-826, 30, 1613)
	end

	function F.HiddenRetryDelay(arg)
		local ov = HiddenEvent.retryOverride and HiddenEvent.retryOverride[arg.Name]
		if ov then HiddenEvent.retryOverride[arg.Name] = nil; return math.max(ov, 120) end
		local rd = arg.RetryDelay or 420
		return F.HiddenAnnounceDriven[arg.Name] and math.max(rd, 3600) or rd
	end

	function F.AutoHiddenEvent()
		F.WatchHiddenAnnouncements()
		F.LoadHiddenSkip()
		local progress = F.GetHiddenProgress()
		local done = F.CountSecretDone(progress)
		if done >= 39 then
			return F.RunFinale()
		end
		if F.TryEarlyAccessP0(progress) then return end
		if F.TryNeededAwakenedHold(progress) then return end

		Runtime.Mode = "SECRET"; Runtime.Step = "Task"
		F.IsHiddenTaskLockValid(progress)
		if tick() - (HiddenEvent.remoteSweep or 0) >= 5 then
			HiddenEvent.remoteSweep = tick(); HiddenEvent.remoteSeen = HiddenEvent.remoteSeen or {}
			for _, v6 in ipairs(HiddenQuests) do
				local fn = F.HiddenRemoteChecks[v6.Name]
				if fn and progress["Sea1/" .. v6.Island .. "/" .. v6.Name] ~= true then
					local ok, res = pcall(fn)
					if ok and res then
						if not HiddenEvent.remoteSeen[v6.Name] then
							HiddenEvent.remoteSeen[v6.Name] = true; HiddenEvent.skipped[v6.Name] = nil
							HiddenEvent.announced = HiddenEvent.announced or {}; HiddenEvent.announced[v6.Name] = tick()
						end
					else
						HiddenEvent.remoteSeen[v6.Name] = nil
					end
				end
			end
		end
		if F.ClaimHiddenReward() then HiddenEvent.deadHourIdleSince = nil; return end

		local v7 = F.GetHiddenRaidHint()
		local flag = v7.State == "Arming" or v7.State == "Armed" or v7.State == "Triggered" or (tonumber(v7.Seconds) or math.huge) < 300
		local flag2 = v7.State ~= "Triggered" and (tonumber(v7.Seconds) or 0) > 180
		local tbl9, tbl10, tbl11 = {}, {}, {}
		for k, v8 in pairs(progress) do
			local m = v8 == true and string.match(k, "^Sea1/([^/]+)/")
			if m then tbl11[m] = (tbl11[m] or 0) + 1 end
		end
		for _, v8 in ipairs(HiddenQuests) do
			local active = F.GetHiddenMoment(v8.Name)
			local locked = HiddenEvent.taskLock == v8.Name
			if locked then
				tbl10[v8] = -10; HiddenEvent.skipped[v8.Name] = nil
			elseif v8.Name == "Rescue Hasan" and active and tick() - (HiddenEvent.hasanHelped or 0) < 150 then
				tbl10[v8] = -2; HiddenEvent.skipped[v8.Name] = nil
			else
				local hi = v8.HintIsland
				if hi then
					local a = active and active.Active and not F.GetHiddenBossHour().checked[v8.Name]
					hi = a or (flag and not flag2 and F.IsHiddenBossHinted(v7, v8.HintIsland, v8.BossNames))
				end
				if hi then
					tbl10[v8] = -1; HiddenEvent.skipped[v8.Name] = nil
				elseif tick() - ((HiddenEvent.announced or {})[v8.Name] or 0) < 600 then
					tbl10[v8] = -0.5
				elseif v8.Name == HiddenEvent.current then
					tbl10[v8] = 0
				else
					local isl = F.GetHiddenIsland(v8.Island)
					local d = (isl and isl.World and localPlayer:DistanceFromCharacter(isl.World.Position)) or 1000000
					if v8.Island == HiddenEvent.currentIsland then d *= 0.0001 end
					tbl10[v8] = 1 + math.max(d - (tbl11[v8.Island] or 0) * 4000, 0)
				end
			end
			table.insert(tbl9, v8)
		end
		table.sort(tbl9, function(a, b) return tbl10[a] < tbl10[b] end)

		HiddenEvent.waiting = HiddenEvent.waiting or {}
		local left = 0
		for _, v8 in ipairs(tbl9) do
			local key = "Sea1/" .. v8.Island .. "/" .. v8.Name
			if progress[key] ~= true then left += 1 end
			local ready = progress[key] ~= true
				and (not v8.Requires or progress[v8.Requires] == true)
				and tick() >= (HiddenEvent.skipped[v8.Name] or 0)
				and not (tick() < (HiddenEvent.prepUntil or 0) and tbl10[v8] >= 1)
			if ready then
				local v9 = F.GetHiddenMoment(v8.Name)
				local rc = F.HiddenRemoteChecks[v8.Name]
				local skipRemote = rc and F.HiddenPresenceQuests[v8.Name] and not v8.HintIsland and not v9 and tick() - ((HiddenEvent.announced or {})[v8.Name] or 0) > 900
				if skipRemote and v8.Name == "Rescue Hasan" and tick() - (HiddenEvent.hasanHelped or 0) < 150 then skipRemote = false end
				local okPre, reason = true, nil
				if skipRemote then
					local ok, res = pcall(rc)
					if ok and not res then okPre = false; reason = "not up yet" end
				end
				if okPre and v8.Precheck and (not v9 or (v8.HintIsland and not v9.Active)) then
					okPre, reason = v8.Precheck(v7)
				end
				if not okPre then
					HiddenEvent.waiting[v8.Name] = reason
					HiddenEvent.skipped[v8.Name] = tick() + 30
					continue
				end
				if v9 and v9.Active ~= false then F.LockHiddenTask(v8.Name) end
				if HiddenEvent.current ~= v8.Name then
					HiddenEvent.current = v8.Name; HiddenEvent.currentIsland = v8.Island
					HiddenEvent.waitingSince = nil; HiddenEvent.arrived = nil; HiddenEvent.islandArrived = nil
				end
				HiddenEvent.idleSince = nil; HiddenEvent.deadHourIdleSince = nil
				if not v9 and v8.BossNames then
					for _, child in ipairs(workspace.Enemies:GetChildren()) do
						if child:GetAttribute("BossIndicatorAwakened") and F.IsHiddenTarget(child) then
							for _, bName in ipairs(v8.BossNames) do
								if string.find(child.Name, bName, 1, true) and localPlayer:DistanceFromCharacter(child:GetPivot().Position) < 2500 then
									F.SetHiddenStep("Defeat " .. child.Name); F.KillHiddenEnemy(child); HiddenEvent.checked = 0; return
								end
							end
						end
					end
				end
				if not v9 and v8.NoMoment then
					local res = v8.NoMoment()
					if res then F.SetHiddenStep(res); return end
				end
				if not v9 then
					if F.HiddenGoToIsland(v8.Island) then
						HiddenEvent.islandArrived = HiddenEvent.islandArrived or tick()
						if tick() - HiddenEvent.islandArrived > 8 then
							HiddenEvent.islandArrived = nil
							if v8.HintIsland then F.GetHiddenBossHour().checked[v8.Name] = true end
							HiddenEvent.skipped[v8.Name] = math.max(HiddenEvent.skipped[v8.Name] or 0, tick() + F.HiddenRetryDelay(v8))
							F.SaveHiddenSkip()
							HiddenEvent.waiting[v8.Name] = "not active on " .. v8.Island
							F.UnlockHiddenTask(v8.Name); HiddenEvent.current = nil
						end
					else
						HiddenEvent.islandArrived = nil
					end
					return
				end
				HiddenEvent.islandArrived = nil
				local resStep, isWaiting = v8.Run(v9)
				F.SetHiddenStep(resStep or "Working")
				if v9 and v9.Active ~= false and not isWaiting then F.LockHiddenTask(v8.Name) end
				if isWaiting then
					HiddenEvent.waitingSince = HiddenEvent.waitingSince or tick()
					local ann = HiddenEvent.announced and HiddenEvent.announced[v8.Name]
					local limit = (ann and tick() - ann < 420) and (v9 and v9.Active and 420 or 60) or 6
					if tick() - HiddenEvent.waitingSince > limit then
						HiddenEvent.waiting[v8.Name] = resStep
						HiddenEvent.skipped[v8.Name] = math.max(HiddenEvent.skipped[v8.Name] or 0, tick() + F.HiddenRetryDelay(v8))
						F.SaveHiddenSkip(); F.UnlockHiddenTask(v8.Name); HiddenEvent.current = nil
					end
				else
					HiddenEvent.waiting[v8.Name] = nil; HiddenEvent.waitingSince = nil
				end
				return
			end
		end

		HiddenEvent.current = nil
		if left == 0 then
			F.SetHiddenStep("39/39 secrets done; triggering Finale")
			return
		end
		if F.PrepareHiddenChef(progress) then return end
		HiddenEvent.idleSince = HiddenEvent.idleSince or tick()
		local min = os.date("!*t").min
		local deadHour = Settings["Hidden Hop Dead Hour"] ~= false and min >= 50 and min <= 58
		local neededHint = F.FindNeededAwakenedQuest(progress, v7)
		if neededHint then HiddenEvent.deadHourIdleSince = nil; HiddenEvent.hopAt = nil end
		if deadHour and not neededHint and not F.IsHiddenTaskLockValid(progress) then
			HiddenEvent.deadHourIdleSince = HiddenEvent.deadHourIdleSince or tick()
			if tick() - HiddenEvent.deadHourIdleSince >= 10 and tick() - (HiddenEvent.hopAt or 0) >= 10 then
				HiddenEvent.hopAt = tick(); HiddenEvent.deadHourIdleSince = nil
				if F.HopHiddenServer("Dead-hour server hop") then return end
			end
		else
			HiddenEvent.deadHourIdleSince = nil
		end
		local park = HiddenEvent.park
		if Settings["Hidden Hop Dead Hour"] ~= false and park and tick() - HiddenEvent.idleSince > 1200 and min >= 5 and min < 45 and tick() - (HiddenEvent.hopAt or 0) > 1200 then
			HiddenEvent.hopAt = tick()
			if F.HopHiddenServer("Idle 20m server hop") then return end
		end
		if localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart") then
			local spot = F.PickHiddenParkSpot(progress)
			HiddenEvent.idlePark = spot
			if F.HiddenGoTo(spot, 60) then F.HiddenHold(CFrame.new(spot)) end
		end
		F.SetHiddenStep("Waiting (" .. left .. " left)")
	end

	function F.waitingStep(step)
		step = string.lower(tostring(step or ""))
		return step:find("waiting", 1, true) or step:find("stirs", 1, true) or step:find("cooldown", 1, true) or step:find("xx:", 1, true) or step:find("saving", 1, true) or step:find("not up", 1, true) or step:find("wait ", 1, true)
	end

	function F.CheckHiddenStall()
		local progress = F.GetHiddenProgress()
		local done = F.CountSecretDone(progress)
		local sig = table.concat({ tostring(done), tostring(HiddenEvent.current), tostring(HiddenEvent.step), tostring(Runtime.Step) }, "|")
		if sig ~= Runtime.LastSignature then
			Runtime.LastSignature = sig; Runtime.LastMeaningfulProgress = tick(); Runtime.LastSoftRecovery = tick(); return
		end
		if F.waitingStep(HiddenEvent.step) then Runtime.LastMeaningfulProgress = tick(); Runtime.LastSoftRecovery = tick(); return end
		local idle = tick() - Runtime.LastMeaningfulProgress
		if idle >= 60 and tick() - Runtime.LastSoftRecovery >= 60 then
			Runtime.LastSoftRecovery = tick()
			HiddenEvent.arrived = nil; HiddenEvent.islandArrived = nil; HiddenEvent.waitingSince = nil
			pcall(F.HiddenRelease); F.cancelTween()
		end
		if idle >= 600 then
			Runtime.LastMeaningfulProgress = tick()
			F.HopHiddenServer("10m stuck recovery hop")
		end
	end

	task.spawn(function()
		while task.wait(1) do
			if F.isSQRunning() then
				if Settings["Auto Turn On Buso"] and not F.HasBusoOn() then pcall(function() CommF:InvokeServer("Buso") end) end
				if Settings["Auto Turn On Observation"] and not F.ObservationOn() then pcall(function() F.PressGameAction("BoundActionKen", "Observation", "KenDisabled") end) end
				if Settings["Auto Turn On V3"] then pcall(F.TurnOnV3) end
				if Settings["Auto Turn On V4"] then pcall(F.TurnOnV4) end
			end
		end
	end)

	function SQ.IsAllDone()
		local data = localPlayer:FindFirstChild("Data")
		local level = data and data:FindFirstChild("Level")
		local lv = level and tonumber(level.Value) or 1
		if localPlayer:GetAttribute("CompletedMap") == true or lv >= 3000 then
			return true
		end
		return false
	end

	function SQ.ShouldRun()
		if Config.SecretQuest == false then return false end
		if SQ.IsAllDone() then return false end
		local data = localPlayer:FindFirstChild("Data")
		local level = data and data:FindFirstChild("Level")
		local lv = level and tonumber(level.Value) or 1
		local minLv = tonumber(Config.SecretQuestMinLevel) or 2800
		return lv >= minLv
	end

	function SQ.GetSummary()
		local done = F.CountSecretDone(HiddenEvent.progress)
		if SQ.IsAllDone() then return 40, 40 end
		return math.min(done, 39), 40
	end

	function SQ.Pause()
		SQ.ElectroRunning = false
		SecretQuestActive = false
		Settings["Auto Secret Quest"] = false
		Runtime.Enabled = false
		pcall(F.cancelTween)
		pcall(F.HiddenRelease)
		pcall(F.clearCharacterNoclip)
		pcall(F.LeaveHiddenCannon)
		pcall(F.StopHiddenDodge)
		HiddenEvent.current = nil
		Runtime.Mode = "IDLE"
	end

	function SQ.Step()
		if not KaitunRunning or not SQ.ShouldRun() then
			SQ.Pause()
			return false
		end
		Settings["Select Team"] = (Config.Team == "Pirates") and "Pirates" or "Marines"
		Settings["Use Portal Fruit Teleport"] = Config.SecretQuestUsePortal == true
		Settings["Hidden Hop Dead Hour"] = Config.SecretQuestHopDeadHour ~= false
		Settings["Select Bait"] = Config.SecretQuestBait or "Basic Bait"

		if not World.Sea1() then
			if SecretQuestActive then SQ.Pause() end
			StopTween()
			SecretQuestStatusSub = "Traveling to First Sea (Secrets)"
			SetStatus("secret | traveling to first sea")
			F.QueueHiddenReload()
			Travel.Sea1()
			return true
		end

		if not SecretQuestActive then
			StopTween()
			AuroraCombat.bring.active = false
			AuroraCombat.combatActiveUntil = 0
			Runtime.LastMeaningfulProgress = tick()
		end

		SecretQuestActive = true
		Settings["Auto Secret Quest"] = true
		Runtime.Enabled = true

		local ok, err = pcall(F.AutoHiddenEvent)
		if not ok then
			Runtime.Status = "ERROR: " .. tostring(err):sub(1, 120)
			warn("[SecretQuest]", err)
		end
		pcall(F.CheckHiddenStall)
		if HiddenEvent.anchored and tick() - (HiddenEvent.holdTime or 0) > 0.7 then
			pcall(F.HiddenRelease)
		end

		local done, total = SQ.GetSummary()
		SecretQuestStatusSub = string.format("First Sea Secrets • %d / %d", done, total)
		local qName = tostring(HiddenEvent.current or (done >= 39 and "The Finale" or "Scanning Secrets"))
		local qStep = tostring(HiddenEvent.step or Runtime.Status or "Working")
		SetStatus("secret | " .. qName .. ": " .. qStep)
		task.wait(0.35)
		return true
	end

	-- true = hecha, false = pendiente, nil = progreso aun sin cargar
	function SQ.ResetElectro()
		HiddenEvent.electroDelivered = nil
	end

	function SQ.ElectroDone()
		if HiddenEvent.electroDelivered then return true end
		local progress = F.GetHiddenProgress()
		if F.IsSecretProgressComplete(progress["Sea1/Sky/Electric Fighting Teacher"]) then
			return true
		end
		if HiddenEvent.progressLastSuccess then return false end
		SQ.electroWait = SQ.electroWait or tick()
		if tick() - SQ.electroWait > 30 then return false end
		return nil
	end

	function SQ.ElectroStep()
		if not World.Sea1() then
			StopTween()
			SetStatus("electric | viajando a first sea")
			F.QueueHiddenReload()
			Travel.Sea1()
			return
		end
		local quest = F.GetHiddenQuestDefinition("Electric Fighting Teacher")
		if not quest then return end

		if not SecretQuestActive then
			StopTween()
			AuroraCombat.bring.active = false
			AuroraCombat.combatActiveUntil = 0
		end
		SQ.ElectroRunning = true
		SecretQuestActive = true
		Settings["Auto Secret Quest"] = true
		Settings["Select Team"] = (Config.Team == "Pirates") and "Pirates" or "Marines"
		Settings["Use Portal Fruit Teleport"] = false
		Runtime.Enabled = true

		local ok, result = pcall(quest.Run)
		if ok then
			SetStatus("electric | " .. tostring(result or "mision"))
		else
			warn("[ElectroQuest]", result)
		end
		if HiddenEvent.anchored and tick() - (HiddenEvent.holdTime or 0) > 0.7 then
			pcall(F.HiddenRelease)
		end
		task.wait(0.35)
	end

	return SQ
end)()

do
	local function fmtCompact(n)
		n = tonumber(n) or 0
		if n >= 1e9 then return string.format("%.2fB", n / 1e9)
		elseif n >= 1e6 then return string.format("%.2fM", n / 1e6)
		elseif n >= 1e3 then return string.format("%.1fK", n / 1e3)
		end
		return tostring(math.floor(n))
	end

	local function updateMilestoneRow(mRow, nameText, statText, frac, color)
		mRow.name.Text = nameText
		mRow.stat.Text = statText
		mRow.stat.TextColor3 = color
		if not mRow.usesBfIcon then
			UI.drawVectorIcon(mRow.icon, mRow.iconName, color)
		end
		mRow.fill.BackgroundColor3 = color
		mRow.fill.Size = UDim2.fromScale(math.clamp(frac or 0, 0, 1), 1)
	end

	task.spawn(function()
		RefreshServerInventory(true)
		CheckMeleeMastery()
		while task.wait(2.5) do
			pcall(RefreshServerInventory, true)
			pcall(CheckMeleeMastery)
		end
	end)

	task.spawn(function()
		local C = UI.Colors
		local RACE_TEXT_COLORS = {
			human    = Color3.fromRGB(235, 75, 85),
			angel    = Color3.fromRGB(255, 208, 64),
			skypiean = Color3.fromRGB(255, 208, 64),
			shark    = Color3.fromRGB(64, 156, 255),
			fishman  = Color3.fromRGB(64, 156, 255),
			rabbit   = Color3.fromRGB(56, 217, 130),
			mink     = Color3.fromRGB(56, 217, 130),
			ghoul    = Color3.fromRGB(255, 0, 0),
			cyborg   = C.AQUA,
			draco    = Color3.fromRGB(255, 136, 48),
		}
		local function renderTelemetry()
			local seaLabel = "First Sea"
			pcall(function()
				seaLabel = World.Sea3() and "Third Sea" or (World.Sea2() and "Second Sea" or "First Sea")
			end)
			local lv = 1
			pcall(function()
				local elapsed = os.time() - SessionStart
				local eh = math.floor(elapsed / 3600)
				local em = math.floor((elapsed % 3600) / 60)
				local es = elapsed % 60
				UI.timeLabel.Text = string.format("by @aliinax • %02d:%02d:%02d", eh, em, es)

				StandardMaxLevel = (workspace:GetAttribute("LEVEL_CAP") or StandardMaxLevel or 2800)
				MaxLevel = (Config.SecretQuest ~= false) and math.max(StandardMaxLevel, 3000) or StandardMaxLevel
				local data = LocalPlayer and LocalPlayer:FindFirstChild("Data")
				lv = data and data:FindFirstChild("Level") and data.Level.Value or 1
				local pct = math.clamp(lv / math.max(1, MaxLevel), 0, 1)

				UI.lvHeader.Text = string.format("Level %d / %d", lv, MaxLevel)
				UI.lvPctPill.Text = string.format("%.1f%%", pct * 100)
				UI.lvSub.Text = string.format("%s • Max %d", seaLabel, MaxLevel)
				TweenService:Create(UI.lvBarFill, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					Size = UDim2.fromScale(pct, 1)
				}):Play()
			end)

			local raceName = "Human"
			local raceGrade = "V1"
			pcall(function()
				local data = LocalPlayer and LocalPlayer:FindFirstChild("Data")
				local beli = data and data:FindFirstChild("Beli") and data.Beli.Value or 0
				local frags = data and data:FindFirstChild("Fragments") and data.Fragments.Value or 0
				raceName = data and data:FindFirstChild("Race") and data.Race.Value or "Human"
				raceGrade = GetRaceGrade()

				UI.statBeli.Text = "$ " .. fmtCompact(beli)
				UI.statFrags.Text = "ƒ " .. fmtCompact(frags)
				local raceKey = tostring(raceName or "Human"):lower():gsub("%s+", "")
				UI.statRace.Text = tostring(raceName) .. " " .. tostring(raceGrade)
				UI.statRace.TextColor3 = RACE_TEXT_COLORS[raceKey] or C.AQUA

				local liveChar = getLiveChar()
				local eqTool = liveChar and liveChar:FindFirstChildOfClass("Tool")
				if UI.statWeapon then
					if eqTool then
						local lvObj = eqTool:FindFirstChild("Level")
						local mlv = lvObj and lvObj.Value or 0
						local tName = tostring(eqTool:GetAttribute("OriginalName") or eqTool.Name)
						UI.statWeapon.Text = tName .. (mlv > 0 and (" • " .. mlv) or "")
					else
						UI.statWeapon.Text = "None"
					end
				end
			end)

			pcall(function()
				AuroraInv.scanLocal()
				AuroraInv.scanIRS(false)
				CheckMeleeMastery()

				local styleOrder = {
					{ k = "BlackLeg",       n = "Dark Step",       bf = "Dark Step",       req = 400 },
					{ k = "Electro",        n = "Electric",        bf = "Electric",        req = 400 },
					{ k = "FishmanKarate",  n = "Water Kung Fu",   bf = "Water Kung Fu",   req = 400 },
					{ k = "DragonClaw",     n = "Dragon Claw",     bf = "Dragon Breath",   req = 400 },
					{ k = "Superhuman",     n = "Superhuman",      bf = "Superhuman",      req = 400 },
					{ k = "DeathStep",      n = "Death Step",      bf = "Death Step",      req = 400 },
					{ k = "SharkmanKarate", n = "Sharkman Karate", bf = "Sharkman Karate", req = 400 },
					{ k = "ElectricClaw",   n = "Electric Claw",   bf = "Electric Claw",   req = 400 },
					{ k = "DragonTalon",    n = "Dragon Talon",    bf = "Dragon Talon",    req = 400 },
					{ k = "Godhuman",       n = "Godhuman",        bf = "Godhuman",        req = 350 },
				}
				local activeStyle = styleOrder[#styleOrder]
				for _, st in ipairs(styleOrder) do
					local m = MeleeData[st.k] or 0
					if m < st.req then
						activeStyle = st
						break
					end
				end
				local curM = MeleeData[activeStyle.k] or 0
				local mDone = curM >= activeStyle.req
				updateMilestoneRow(
					UI.msRow1,
					activeStyle.n,
					string.format("%d / %d", curM, activeStyle.req),
					curM / activeStyle.req,
					mDone and C.GREEN or (curM > 0 and C.ACC or C.DIM)
				)
				UI.applyBfIcon(UI.msRow1.icon, activeStyle.bf, "bolt", mDone and C.GREEN or C.ACC_SOFT, 0)

				local secretMinLv = tonumber(Config.SecretQuestMinLevel) or 2800
				if SecretQuest and Config.SecretQuest ~= false and (SecretQuestActive or lv >= secretMinLv) then
					local sDone, sTotal = SecretQuest.GetSummary()
					local sComplete = SecretQuest.IsAllDone()
					if sComplete then
						updateMilestoneRow(
							UI.msRow2,
							"Max Level Cap",
							lv >= MaxLevel and "MAXED" or string.format("Lv. %d / %d", lv, MaxLevel),
							lv / math.max(1, MaxLevel),
							C.GREEN
						)
					else
						updateMilestoneRow(
							UI.msRow2,
							"Secret Quests",
							string.format("%d / %d", sDone, sTotal),
							sDone / math.max(1, sTotal),
							sDone >= sTotal and C.GREEN or C.GOLD
						)
					end
				elseif seaLabel == "First Sea" then
					updateMilestoneRow(
						UI.msRow2,
						"Second Sea Unlock",
						lv >= 700 and "READY" or string.format("Lv. %d / 700", lv),
						lv / 700,
						lv >= 700 and C.GREEN or C.GOLD
					)
				elseif seaLabel == "Second Sea" then
					updateMilestoneRow(
						UI.msRow2,
						"Third Sea Unlock",
						lv >= 1500 and "READY" or string.format("Lv. %d / 1500", lv),
						lv / 1500,
						lv >= 1500 and C.GREEN or C.GOLD
					)
				else
					updateMilestoneRow(
						UI.msRow2,
						"Max Level Cap",
						lv >= MaxLevel and "MAXED" or string.format("Lv. %d / %d", lv, MaxLevel),
						lv / math.max(1, MaxLevel),
						lv >= MaxLevel and C.GREEN or C.GOLD
					)
				end

				local r3 = (raceGrade == "V3" or raceGrade == "V4")
				local r2 = (raceGrade == "V2")
				updateMilestoneRow(
					UI.msRow3,
					tostring(raceName) .. " Awakening",
					r3 and "V3 MAX" or (r2 and "V2 / V3" or "V1 / V3"),
					r3 and 1 or (r2 and 0.66 or 0.33),
					r3 and C.GREEN or (r2 and C.AQUA or C.DIM)
				)
				UI.applyBfIcon(UI.msRow3.icon, UI.resolveRaceIcon(raceName), "target", r3 and C.GREEN or C.AQUA, 0)
			end)

			AuroraInv.scanLocal()
			AuroraInv.scanIRS(false)
			for _, rMeta in pairs(UI.arsenalRows) do
				pcall(function()
					local sp = rMeta.spec
					if sp.kind == "melee" then
						local mas = MeleeData[sp.key] or 0
						local hasStyle = MeleeOwned[sp.key] == true or mas > 0 or HasItem(sp.title)
						local done = mas >= sp.max
						local active = hasStyle and not done
						rMeta.pillTxt.Text = done and "MAXED" or (active and (tostring(mas) .. "/" .. tostring(sp.max)) or "LOCKED")
						local col = done and C.GREEN or (active and C.ACC or C.DIM)
						rMeta.pillTxt.TextColor3 = col
						rMeta.pillStroke.Color = done and C.GREEN or (active and C.ACC or C.LINE)
						if rMeta.badgeStroke then
							rMeta.badgeStroke.Color = done and C.GREEN or (active and C.ACC or C.LINE)
						end
						UI.applyBfIcon(rMeta.icon, sp.bfIcon, "bolt", col, (done or active) and 0 or 0.32)
					else
						local keys = sp.aliases or sp.item
						local owned = CheckItem(sp.item)
						if not owned and sp.aliases then
							for _, al in ipairs(sp.aliases) do
								if CheckItem(al) then owned = true; break end
							end
						end
						local invEntry = AuroraInv.getEntry(keys)
						local itemMas = invEntry and invEntry.mastery or 0
						if owned and itemMas > 0 then
							rMeta.pillTxt.Text = "OWNED • " .. tostring(itemMas)
						else
							rMeta.pillTxt.Text = owned and "OWNED" or "LOCKED"
						end
						local col = owned and C.GREEN or C.DIM
						rMeta.pillTxt.TextColor3 = col
						rMeta.pillStroke.Color = owned and C.GREEN or C.LINE
						if rMeta.badgeStroke then
							rMeta.badgeStroke.Color = owned and C.GREEN or C.LINE
						end
						UI.applyBfIcon(rMeta.icon, sp.bfIcon, "swords", col, owned and 0 or 0.32)
					end
				end)
			end
		end
		renderTelemetry()
		while task.wait(0.8) do
			renderTelemetry()
		end
	end)
end

task.spawn(function()
	for _, v in {"BANEXPLOIT", "NOMOREHACKS", "WildDares", "BossBuild", "GetPranked", "EARN_FRUITS", "Sub2UncleKizaru", "FIGHT4FRUIT", "TRIPLEABUSE", "SEATROLLIN", "24NOADMIN", "ADMIN_TROLL", "NEWTROLL", "SECRET_ADMIN", "staffbattle", "NOEXPLOIT", "NOOB2ADMIN", "CODESLIDE", "fruitconcepts"} do
		ReplicatedStorage.Remotes.Redeem:InvokeServer(v)
	end
end)

task.spawn(function()
	local lastBlockedPts = -1
	local nextBlockedCheck = 0
	while task.wait(0.15) do
		if KaitunRunning and LocalPlayer.Data.Points.Value > 0 then
			local ptsNow = LocalPlayer.Data.Points.Value
			if ptsNow ~= lastBlockedPts or tick() >= nextBlockedCheck then
				local lv = LocalPlayer.Data.Level.Value
				local Melee = LocalPlayer.Data.Stats.Melee.Level.Value
				local Defense = LocalPlayer.Data.Stats.Defense.Level.Value
				local pts0 = LocalPlayer.Data.Points.Value
				if (lv * 2) > Melee then
					pcall(function() CommF_:InvokeServer("AddPoint", "Melee", (lv * 2) - Melee) end)
				end
				local pts1 = LocalPlayer.Data.Points.Value
				if pts1 > 0 then
					if pts1 == pts0 and Melee >= StandardMaxLevel then
						pcall(function() CommF_:InvokeServer("AddPoint", "Defense", pts1) end)
					elseif lv > Defense then
						pcall(function() CommF_:InvokeServer("AddPoint", "Defense", lv - Defense) end)
					end
				end
				local pts2 = LocalPlayer.Data.Points.Value
				if pts2 > 0 and pts2 == pts1 and Melee >= StandardMaxLevel and Defense >= StandardMaxLevel then
					pcall(function() CommF_:InvokeServer("AddPoint", "Sword", pts2) end)
				end
				local ptsAfter = LocalPlayer.Data.Points.Value
				if ptsAfter > 0 and ptsAfter == pts0 then
					lastBlockedPts = ptsAfter
					nextBlockedCheck = tick() + 5
				else
					lastBlockedPts = -1
				end
			end
		else
			lastBlockedPts = -1
		end
	end
end)

CAN_SPAWN_CAKE_PRINCE = true
task.spawn(function()
	while World.Sea3() do
		if KaitunRunning then
			if CAN_SPAWN_CAKE_PRINCE then
				CommF_:InvokeServer("CakePrinceSpawner")
			end
			if GetMaterial("Bones") >= 50 then
				CommF_:InvokeServer("Bones", "Buy", 1, 1)
			end
		end
		task.wait(0.5)
	end
end)

print("initialized")
task.spawn(function()
	print("main loop started")
	while task.wait() do
		WaitWhilePaused()
		local okLoop, errLoop = xpcall(function()
			local hasUrgentSea3Boss = World.Sea3() and (
				HasItem("Sweet Chalice")
				or HasItem("God's Chalice")
				or (function()
					for _, v in {workspace.Enemies, ReplicatedStorage} do
						for _, v2 in v:GetChildren() do
							if v2.Name:find("indra") or v2.Name:find("Dough King") then
								return true
							end
						end
					end
					return false
				end)()
			)

			if SecretQuest and SecretQuest.ShouldRun() and not hasUrgentSea3Boss then
				SecretQuest.Step()
				return
			elseif SecretQuest and SecretQuestActive and not SecretQuest.ElectroRunning then
				SecretQuest.Pause()
			end

			if MeleeKaitunLogic() then
				return
			end
		if Config.CursedDualKatana and (function() local b = 0 for _, i in ipairs({"Tushita", "Yama"}) do if CheckItem(i) then
						LoadItem(i, "Sword")
						for _, v in {LocalPlayer.Backpack, Character} do
							local tool = v and v:FindFirstChild(i)
							if tool and tool.ToolTip == "Sword" and tool.Level.Value >= 350 then
								b = b + 1
							end
						end
					end
				end
				return b
			end)() == 2
			and LocalPlayer.Data.Level.Value >= 2200
		then
			GetCDKLogic()
		elseif Config.Saber and LocalPlayer.Data.Level.Value >= 200 and not CheckItem("Saber") then
			GetSaber()
		elseif World.Sea3() and ( (HasItem("Sweet Chalice") or HasItem("God's Chalice")) or (function() for _, v in {workspace.Enemies, ReplicatedStorage} do for _, v2 in v:GetChildren() do if v2.Name:find("indra") or v2.Name:find("Dough King") then
								return true
							end
						end
					end
					return false
				end)()
			)
		then
			if (function() for _, v in {workspace.Enemies, ReplicatedStorage} do for _, v2 in v:GetChildren() do if v2.Name:find("indra") or v2.Name:find("Dough King") then
								return true
							end
						end
					end
					return false
				end)()
			then
				for _, v in {workspace.Enemies, ReplicatedStorage} do
					for _, v2 in v:GetChildren() do
						if (v2.Name:find("indra") or v2.Name:find("Dough King")) and v2:FindFirstChildOfClass("Humanoid") then
							KillMonster(v2.Name)
							break
						end
					end
				end
			elseif HasItem("Sweet Chalice") then
				local msg = CommF_:InvokeServer("CakePrinceSpawner")
				if type(msg) == "string" and msg:find("defeat") then
					pcall(FarmKataLogic)
				end
			elseif HasItem("God's Chalice") then
				if (function() local b = 0 pcall(function() for _, v in workspace.Map["Boat Castle"].Summoner:GetChildren() do if v:IsA("Part") and v.Name == "Part" then
									if v.Color ~= Color3.fromRGB(99, 95, 98) then
										b = b + 1
									end
								end
							end
						end)
						return b
					end)() == 3
				then
					if not Character:FindFirstChild("God's Chalice") then
						SetStatus("chalice | summoning true boss")
						EquipTool("God's Chalice")
					end
					pcall(firetouchinterest, workspace.Map["Boat Castle"].Summoner.Detection, Character.PrimaryPart)
				else
					if GetMaterial("Conjured Cocoa") >= 10 then
						CommF_:InvokeServer("SweetChaliceNpc")
					else
						pcall(FarmMaterial, "Conjured Cocoa")
					end
				end
			end
		elseif LocalPlayer.Data.Level.Value >= 850 and not CheckItem("Warrior Helmet") then
			DoBartiloQuest()
		elseif Config.RaceV3 and LocalPlayer.Data.Level.Value >= 850 and LocalPlayer.Data.Beli.Value >= 500000 and GetRaceGrade() == "V1" and CheckItem("Warrior Helmet") then
			DoRaceV2()
		elseif Config.RaceV3 and (LocalPlayer.Data.Level.Value >= 1000) and (LocalPlayer.Data.Beli.Value >= 2000000) and GetRaceGrade() == "V2" and GetSwanKilled() then
			DoRaceV3()
		elseif Config.CursedDualKatana and World.Sea3() and GetElite() then
			pcall(function()
				for _, v2 in {workspace.Enemies, ReplicatedStorage} do
					for _, v in v2:GetChildren() do
						if v:IsA("Model") and v:GetAttribute("Level") and v:FindFirstChild("Humanoid") and v.Humanoid.Health > 0 then
							if table.find({"Tyrant of the Skies", "Diablo", "Urban", "Deandre"}, v.Name) then
								if QuestController.CurrentQuest:find(v.Name) then
									return KillMonster(v.Name)
								else
									CommF_:InvokeServer("EliteHunter")
								end
							end
						end
					end
				end
			end)
		elseif Config.SkullGuitar and LocalPlayer.Data.Level.Value >= 2300 then
			GetSG()
		elseif Config.CursedDualKatana and CheckYama() >= 30 and not CheckItem("Yama") then
			GetYama()
		elseif Config.CursedDualKatana and World.Sea3() and not CheckItem("Tushita") and CheckMonster("rip_indra") then
			GetTushita()
		elseif LocalPlayer.Data.Level.Value >= 700 and World.Sea1() then
			UnlockSecondSea()
		elseif LocalPlayer.Data.Level.Value >= 1500 and World.Sea2() then
			UnlockThirdSea()
		elseif World.Sea2() and CheckMonster("Darkbeard") then
			KillMonster("Darkbeard")
		else
			if World.Sea2() then
				if HasItem("Hidden Key") and not CheckItem("Rengoku") then
					EquipTool("Hidden Key")
					Tween(CFrame.new(6571, 298, -6967), 300).Completed:Wait()
					task.wait(1)
				elseif HasItem("Library Key") and workspace.Map.IceCastle.Hall.LibraryDoor.PhoeyuDoor.Transparency == 0 then
					CommF_:InvokeServer("OpenLibrary")
					task.wait(1)
				elseif HasItem("Water Key") and CommF_:InvokeServer("BuySharkmanKarate", true):find("lost") then
					if TweenToMeleeBuyer("SharkmanKarate") then
						CommF_:InvokeServer("BuySharkmanKarate", true)
						CommF_:InvokeServer("BuySharkmanKarate")
					end
				end
			elseif World.Sea3() then
				if HasItem("Fire Essence") and CommF_:InvokeServer("BuyDragonTalon", true):find("your") then
					if TweenToMeleeBuyer("DragonTalon") then
						CommF_:InvokeServer("BuyDragonTalon", true)
						CommF_:InvokeServer("BuyDragonTalon")
					end
				end
			end
			if LocalPlayer.Data.Level.Value >= StandardMaxLevel then
				pcall(FarmKataLogic)
			else
				pcall(FarmLevelLogic)
			end
		end
		end, function(e) return tostring(e) end)
		if not okLoop then
			LogChange("main_loop_err", "loop err: " .. tostring(errLoop))
			task.wait(0.4)
		end
	end
end)

-- CODIGOS 2x EXP (igual que auto_1_to_2800: mismo pool y mismo archivo de estado)
task.spawn(function()
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LocalPlayer = game:GetService("Players").LocalPlayer
local CFG = {
    EXP_SEA1_CODES = 3, EXP_SEA1_LEVEL = 450, EXP_SEA3_RESERVE = 0,
    EXP_CODE_MINUTES = 15, EXP_REDEEM_ALL_AT_ONCE = false,
}
pcall(function() if not isfolder("Auto2800") then makefolder("Auto2800") end end)
local EXP_STATE_FILE = "Auto2800/Exp2x_" .. string.gsub(LocalPlayer.Name, "[^%w_%-]", "_") .. ".txt"

local EXP_CODES = {
    "Sub2Fer999", "KittGaming", "Enyu_is_Pro", "Magicbus", "JCWK", "Starcodeheo",
    "Bluxxy", "BLUXXY", "SUB2GAMERROBOT_EXP1", "Sub2NoobMaster123",
    "Sub2Daigrock", "Axiore", "TantaiGaming", "StrawHatMaine",
    "Sub2OfficialNoobie", "TheGreatAce", "Sub2CaptainMaui",
    "DEVSCOOKING", "LUCKYDAY", "EASTEREXP"
}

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
        return ReplicatedStorage.Remotes.CommF_:InvokeServer("EnterCode", code)
    end)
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
    while KaitunRunning and task.wait(5) do
        pcall(function()
            local total, usedCount = #EXP_CODES, 0
            for _ in pairs(ExpUsed) do usedCount += 1 end
            local allowed
            if World.Sea1() then
                local lv = LocalPlayer.Data.Level.Value
                allowed = (lv >= CFG.EXP_SEA1_LEVEL) and CFG.EXP_SEA1_CODES or 0
            elseif World.Sea2() then allowed = total - CFG.EXP_SEA3_RESERVE
            else allowed = total end
            if usedCount >= allowed then return end

            if CFG.EXP_REDEEM_ALL_AT_ONCE or World.Sea3() then   -- en Sea 3 se gastan todos los que sobren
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
end)

-- AUTO HOP: si dos cuentas tuyas caen en el mismo server, una se cambia
task.spawn(function()
    pcall(function() if not isfolder("Auto2800") then makefolder("Auto2800") end end)
    local FILE = "Auto2800/MisCuentas.txt"
    local EXTRA = {}  -- opcional: nombres fijos extra, ej. { "Usuario1" }
    local Players = game:GetService("Players")
    local me = Players.LocalPlayer

    -- Deteccion: cada cuenta se anota en MisCuentas.txt y se lee ese archivo
    local function Register()
        pcall(function()
            local txt = (isfile(FILE) and readfile(FILE)) or ""
            if not ("\n" .. txt):find("\n" .. me.Name .. "\n", 1, true) then
                if txt ~= "" and txt:sub(-1) ~= "\n" then txt = txt .. "\n" end
                writefile(FILE, txt .. me.Name .. "\n")
            end
        end)
    end

    local function Mine()
        Register()
        local set = { [string.lower(me.Name)] = true }
        for _, n in ipairs(EXTRA) do set[string.lower(n)] = true end
        pcall(function()
            for n in string.gmatch(readfile(FILE), "[%w_]+") do set[string.lower(n)] = true end
        end)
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
        return id and not ServerHist.Seen(id) and (not tried[id] or tick() - tried[id] > 600)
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
        ServerHist.Add(jobId)
        failed, failMsg = false, nil
        ClearError()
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
        ClearError()
        task.wait((failMsg and string.find(failMsg, "IsTeleporting")) and 15 or 3)
        return false
    end

    local function TryList(cands, how)
        Shuffle(cands)   -- al azar: los mas vacios suelen estar cerrandose y fallan
        for i = 1, math.min(#cands, 6) do
            if not KaitunRunning or not MustLeave() then return true end
            if Go(cands[i], how) then return true end
        end
        return false
    end

    local function Hop()
        -- 1) Navegador de servidores del juego
        local sb = game:GetService("ReplicatedStorage"):FindFirstChild("__ServerBrowser")
        if sb then
            local cands, seen = {}, {}
            local got = 0
            for i = 1, 30 do
                local page = i == 1 and 1 or math.random(2, 100)
                local list = Timed(5, function() return sb:InvokeServer(page) end)
                if type(list) == "table" then
                    for k, info in pairs(list) do
                        got += 1
                        local id = EntryId(k, info)
                        local n = type(info) == "table" and tonumber(info.Count)
                        if Usable(id) and not seen[id] and n and n >= 1 and n <= 11 then
                            seen[id] = true
                            cands[#cands + 1] = id
                        end
                    end
                end
                if #cands >= 40 then break end
            end
            if TryList(cands, "navegador") then return end
        else
        end

        -- 2) Respaldo: lista publica de Roblox (hasta 3 paginas)
        local cands, total, cursor = {}, 0, ""
        for _ = 1, 10 do
            local body = Timed(10, function()
                return game:HttpGet("https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Desc&excludeFullGames=true&limit=100" .. cursor)
            end)
            local okJ, data = pcall(function() return game:GetService("HttpService"):JSONDecode(body) end)
            if not (okJ and type(data) == "table" and type(data.data) == "table") then
                break
            end
            for _, sv in ipairs(data.data) do
                total += 1
                if Usable(sv.id) and (sv.playing or 99) < (sv.maxPlayers or 12) then
                    cands[#cands + 1] = sv.id
                end
            end
            if #cands >= 40 or type(data.nextPageCursor) ~= "string" then break end
            cursor = "&cursor=" .. data.nextPageCursor
        end
        if TryList(cands, "roblox") then return end
        task.wait(30)
    end

    local HopStart = tick()
    local lastLog = 0
    while KaitunRunning do
        Register()
        local leave = MustLeave()
        if tick() - lastLog > 60 then
            lastLog = tick()
            local names = {}
            for n in pairs(Mine()) do names[#names + 1] = n end
            table.sort(names)
            local here = {}
            for _, p in ipairs(Players:GetPlayers()) do
                if table.find(names, string.lower(p.Name)) then here[#here + 1] = p.Name end
            end
        end
        -- Margen anti-crash: no saltar recien llegado (el cliente aun carga) ni a la vez que las otras cuentas
        if leave then
            local HOP_GRACE = 12   -- segundos minimos en el servidor antes de poder saltar
            if tick() - HopStart < HOP_GRACE or not game:IsLoaded() or not (me.Character and me.Character:FindFirstChild("HumanoidRootPart")) then
                leave = false
            else
                task.wait(math.random(1, 3))   -- escalonar: cada cuenta salta en un momento distinto
                leave = KaitunRunning and MustLeave()
            end
        end
        if leave then Hop() end
        task.wait(2)
    end
end)
