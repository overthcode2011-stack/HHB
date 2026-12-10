do
    local oldState = getgenv and getgenv().__HH_STATE
    if oldState then
        pcall(function()
            for _, c in ipairs(oldState.connections or {}) do
                pcall(function() c:Disconnect() end)
            end
            for _, t in ipairs(oldState.threads or {}) do
                pcall(task.cancel, t)
            end
            for _, g in ipairs(oldState.screenGuis or {}) do
                pcall(function() g:Destroy() end)
            end
        end)
        if getgenv then getgenv().__HH_STATE = nil end
        task.wait(0.3)
    end
end

getgenv().__HH_STATE = {
    connections = {},
    threads = {},
    screenGuis = {},
    startedAt = tick(),
}

local ConnectionRegistry = {}
local F = {}
local CFG = {}

function F.trackConn(key, conn)
    if not conn then return conn end
    if key then
        if ConnectionRegistry[key] then
            pcall(function() ConnectionRegistry[key]:Disconnect() end)
        end
        ConnectionRegistry[key] = conn
    end
    local list = getgenv().__HH_STATE.connections
    local n = #list
    if n > 80 then
        local alive = {}
        for i = 1, n do
            local c = list[i]
            if c then
                local ok, connected = pcall(function() return c.Connected end)
                if ok and connected then
                    alive[#alive + 1] = c
                end
            end
        end
        getgenv().__HH_STATE.connections = alive
        list = alive
    end
    table.insert(list, conn)
    return conn
end

function F.dropConn(key)
    if ConnectionRegistry[key] then
        pcall(function() ConnectionRegistry[key]:Disconnect() end)
        ConnectionRegistry[key] = nil
    end
end

function F.trackThread(t)
    if t then
        local list = getgenv().__HH_STATE.threads
        if #list > 40 then
            local alive = {}
            for i = 1, #list do
                local th = list[i]
                if th then
                    local ok, status = pcall(function() return coroutine.status(th) end)
                    if ok and status ~= "dead" then
                        alive[#alive + 1] = th
                    end
                end
            end
            getgenv().__HH_STATE.threads = alive
            list = alive
        end
        table.insert(list, t)
    end
    return t
end

function F.trackGui(g)
    if g then
        table.insert(getgenv().__HH_STATE.screenGuis, g)
    end
    return g
end


local success, API = pcall(function()
    return loadstring(game:HttpGet("https://raw.githubusercontent.com/overthcode2011-stack/HHB/refs/heads/main/API"))()
end)
if not success or not API then
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = "Error",
            Text = "API failed.",
        })
    end)
    return
end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LocalPlayer = Players.LocalPlayer
-- Touch devices (phones/tablets). KeyboardEnabled alone is unreliable on some Android builds.
local isMobile = UserInputService.TouchEnabled
    and (not UserInputService.KeyboardEnabled or UserInputService.PreferredInput == Enum.PreferredInput.Touch)
API.Config.SupportedGames = {142823291}
if API.Config.KeySystem then
    API.Config.KeySystem.Enabled = false
end
local HAS = {
    RegisterControl   = type(API.RegisterControl) == "function",
    SyncUIControls    = type(API.SyncUIControls) == "function",
    Notify            = type(API.Notify) == "function",
    SetTheme          = type(API.SetTheme) == "function",
    GetTheme          = type(API.GetTheme) == "function",
    CreateImageCard   = type(API.CreateImageCard) == "function",
}

local LocalControlRegistry = {}

function F.registerControl(tbl, key, ctrl)
    if not tbl or not key or not ctrl then return end
    LocalControlRegistry[tbl] = LocalControlRegistry[tbl] or {}
    LocalControlRegistry[tbl][key] = ctrl
    if HAS.RegisterControl then
        pcall(API.RegisterControl, API, tbl, key, ctrl)
    end
end

function F.syncUIControls()
    if HAS.SyncUIControls then
        pcall(API.SyncUIControls, API)
        return
    end
    for tbl, keys in pairs(LocalControlRegistry) do
        for key, ctrl in pairs(keys) do
            local val = tbl[key]
            if val ~= nil then
                if ctrl.SetState then
                    pcall(function() ctrl:SetState(val, true) end)
                elseif ctrl.SetValue then
                    pcall(function() ctrl:SetValue(val) end)
                end
            end
        end
    end
end

function F.notify(msg, dur)
    if HAS.Notify then
        API:Notify(msg, dur)
    end
end

function F.getCurrentTheme()
    if HAS.GetTheme then
        local ok, t = pcall(function() return API:GetTheme() end)
        if ok and t then return t end
    end
    return "Green"
end

function F.setTheme(name)
    if not HAS.SetTheme then return end
    pcall(function() API:SetTheme(name) end)
end

local ICONS = {
    Home = "131878842124084",
    Aim  = "119272570124806",
    Vis  = "13321848320",
    Plr  = "16485180075",
    Mov  = "112623004490927",
    Misc = "109962716823639",
    Avt  = "116651535114885",
    Farm = "74133076168703",
}

local EMOTES = {
    { name = "Take the L",       id = "74430100028293" },
    { name = "Fly",              id = "77529400769588" },
    { name = "Zombie Walk",      id = "81931167118728" },
    { name = "Jamal Brasil",     id = "83796130837213" },
    { name = "Headless Korblox", id = "84323682148776" },
    { name = "Insane Bug",       id = "86036950557685" },
    { name = "Kick",             id = "92249489340640" },
    { name = "Mini Box",         id = "113994067684875" },
    { name = "Gamgam Style",     id = "129764254213842" },
}

local MUSIC_TRACKS = {
    { name = "Companion",         id = "98012717802240" },
    { name = "Her Boyfriend",     id = "105828916140935" },
    { name = "I Stalk Ur Socials", id = "96622114113241" },
    { name = "EYUHH!",            id = "16190782181" },
    { name = "Low Cortisol",      id = "110919391228823" },
}

local CUSTOM_ANIMS = {
    idle  = { id = "rbxassetid://130192584268621", priority = Enum.AnimationPriority.Action  },
    walk  = { id = "rbxassetid://81802706102899",  priority = Enum.AnimationPriority.Action2 },
    run   = { id = "rbxassetid://79725699626716",  priority = Enum.AnimationPriority.Action3 },
    fall  = { id = "rbxassetid://10921159222",     priority = Enum.AnimationPriority.Action3 },
    climb = { id = "rbxassetid://132811676666245", priority = Enum.AnimationPriority.Action4 },
    jump  = { id = "rbxassetid://10921160088",     priority = Enum.AnimationPriority.Action4 },
}

local MINI_BOX_ANIM_ID = "rbxassetid://89158965064756"

local AimbotSettings = {
    MM2LockOn = false, MM2Smooth = 8, MM2Range = 500, MM2Target = "Head",
    TriggerBot = false, TriggerRange = 150, AutoFire = false, WallCheck = true,
    FOVCircle = false, FOVRadius = 120, WallBullets = false,
    KillAura = false, KillAuraRange = 22,
}
local VisualSettings = {
    MM2ESP = false, OGESP = false, NameTags = false,
    GunESP = false, Beam = false, SelfESP = false,
}
local MiscSettings = {
    InfJump = false, AntiAFK = false, AutoTpGun = false,
    SilentAim = false, MusicCompanion = false, AntiVoid = false,
    KnifeDodge = true,
    SelectedMusic = "Companion",
}
local MovementSettings = {
    Noclip = false, God = false, Fly = false, WalkSpeed = 16, JumpPower = 50,
    FlySpeed = 25, AntiFling = false, Fling = false, TPAll = false,
    FlingTarget = false, FlingDuration = 3, FlingDistance = 500,
}
local AvatarSettings = { Korblox = false, AnimPack = false }
local FarmSettings = { AutoFarm = false, CoinCooldown = 1.5, UltraOpt = true, FarmSpeed = 18, NearBoost = 1.2 }

local BEAM = {
    CLEAR = Color3.fromRGB(0, 255, 100),
    WALL  = Color3.fromRGB(255, 50, 50),
    INNO  = Color3.fromRGB(255, 130, 0),
}

local AntiVoidSettings = { Threshold = -30, SafeY = 10 }

CFG.WALL_GRACE_TIME = 0.2
local TargetVisibility = {}
local MurdererCache = { plr = nil, time = 0 }
local VisCache = {}
CFG.VIS_TTL = 0.05
CFG.MURDERER_TTL = 0.4
CFG.FARM_GOAL = 50
CFG.FARM_TOUCH_RADIUS = 22
CFG.FARM_ARRIVE_DIST = 5
CFG.FARM_DANGER_DIST = 20
CFG.FARM_GROUND_OFFSET = -1.2
CFG.FARM_TOUCH_COOLDOWN = 0.3
CFG.FARM_FALLBACK_TIMEOUT = 20
CFG.FARM_FALLBACK_COOLDOWN = 8
CFG.FARM_STUCK_TIME = 3.2
CFG.FARM_STUCK_DIST = 2.2
CFG.FARM_NEAR_RADIUS = 14
CFG.FARM_COLLECT_SPEED_RESET_TIME = 0.45
CFG.FARM_FLY_SPEED = 18
CFG.FARM_NEAR_BOOST = 1.2
CFG.FARM_BLACKLIST_TIME = 5
CFG.FARM_TARGET_TIMEOUT = 9
CFG.FARM_UNSTICK_MAX = 1
CFG.AUTO_KILL_COOLDOWN = 2
CFG.ANTI_FOCUS_RADIUS = 45
CFG.ANTI_FOCUS_DURATION = 5
CFG.KNIFE_DODGE_MIN_DIST = 12
CFG.KNIFE_DODGE_OFFSET = 20
CFG.KNIFE_DODGE_COOLDOWN = 0.4
CFG.YARHM_SHOOT_OFFSET = 2.8

CFG.SAFE_ZONE_CF = CFrame.new(
    70.8001633, 586.636047, 6841.95312,
    -0.999991059, 0.000338302139, -0.00421423512,
    1.66770542e-10, 0.996793389, 0.0800185874,
    0.00422779191, 0.0800178722, -0.996784449
)

function F.getFarmSpeed()
    local s = FarmSettings.FarmSpeed
    if type(s) == "number" and s >= 5 then
        return math.clamp(s, 5, 60)
    end
    return CFG.FARM_FLY_SPEED
end

function F.getNearBoost()
    local b = FarmSettings.NearBoost
    if type(b) == "number" and b >= 1 then
        return math.clamp(b, 1, 2)
    end
    return CFG.FARM_NEAR_BOOST
end

local S = {
    noclipConn = nil, godConn = nil, antiAFKConn = nil,
    flyConn = nil, flyBV = nil, flyBG = nil,
    mm2Conn = nil, triggerBotConn = nil, autoFireConn = nil,
    autoKillConn = nil, antiVoidConn = nil, lastSafeCFrame = nil,
    autoTpGunThread = nil, flingTask = nil, tpAllTask = nil,
    nameTagUpdater = nil, mm2PeriodicThread = nil, gunESPThread = nil,
    fovConn = nil, fovGui = nil, fovFrame = nil,
    flingTargetThread = nil, flingTargetRunning = false,
    flingOriginalCFrame = nil, flingOriginalPosition = nil,
    flingWasFlingOn = false,
    antiFlingConnections = {}, antiFlingActive = false,
    flingRunning = false, tpAllRunning = false, killAllRunning = false,
    musicSound = nil,
    currentEmoteTrack = nil,
    miniBoxTrack = nil,
    animPriorityConn = nil,
    korbloxPart = nil,
    mobileFlyVec = Vector3.zero, mobileFlyDragging = false,
    beamData = { segments = {}, updateConn = nil, lastTick = 0 },
    coinCollecting = false, coinConnection = nil, coinGyro = nil,
    roundActive = false, bagProgress = {}, totalCoins = 0,
    coinStatusSetter = nil, coinCountSetter = nil,
    roleCache = {},
    heroWatcher = { active = false, thread = nil, originalSheriffName = nil },
    gunESP = { active = false, highlights = {}, billboards = {}, trackedGun = nil },
    hitboxExpander = { active = false, savedSizes = {}, size = Vector3.new(40, 40, 40) },
    fadeConn = nil, tpEvent = nil,
    silentAimHookInstalled = false, hookNamecall = nil, getNamecall = nil,
    lastMobileShot = 0,
    spectating = false, spectateTarget = nil, spectateDefaultSubject = nil,
    lastCollectTime = 0,
    lastCamUpdate = 0,
    autoKillAll = false, killAllTask = nil,
    killAuraConn = nil,
    ultraOptActive = false,
    savedLighting = nil,
    savedLightingEffects = nil,
    savedFarmStates = nil,
    farmTargetCoin = nil,
    farmTouchedCoins = {},
    farmBlacklist = {},
    farmWalkBV = nil,
    farmLastCollectAt = 0,
    farmStartedAt = 0,
    farmLastFallbackAt = 0,
    farmStuckPos = nil,
    farmStuckAt = 0,
    farmUnstickAttempts = 0,
    farmLastCollectSpeedAt = 0,
    farmTargetStartedAt = 0,
    lastGyroUpdate = 0,
    lastKnifeDodge = 0,
    fadeReceivedAt = 0,
    roundStartedAt = 0,
    rerolling = false,
}

local UI = {}

function F.getHRP()
    local c = LocalPlayer.Character
    return c and c:FindFirstChild("HumanoidRootPart")
end
function F.getHumanoid()
    local c = LocalPlayer.Character
    return c and c:FindFirstChildOfClass("Humanoid")
end

function F.markRoundStarted()
    if S.roundStartedAt == 0 or (tick() - S.roundStartedAt) > 15 then
        S.roundStartedAt = tick()
    end
end

function F.isCoinValid(coin)
    if not coin or not coin.Parent then return false end
    if coin:GetAttribute("Collected") then return false end
    return coin:FindFirstChildWhichIsA("TouchTransmitter") ~= nil
end

function F.isCoinBlacklisted(coin)
    local t = S.farmBlacklist[coin]
    if not t then return false end
    if tick() - t > CFG.FARM_BLACKLIST_TIME then
        S.farmBlacklist[coin] = nil
        return false
    end
    return true
end

function F.blacklistCoin(coin)
    if coin then S.farmBlacklist[coin] = tick() end
end

function F.tryDodgeKnife(p1, p2)
    if not MiscSettings.KnifeDodge then return end
    if typeof(p1) ~= "Vector3" or typeof(p2) ~= "Vector3" then return end

    local now = tick()
    if now - S.lastKnifeDodge < CFG.KNIFE_DODGE_COOLDOWN then return end

    local myHRP = F.getHRP()
    if not myHRP then return end
    local myPos = myHRP.Position

    if (p1 - myPos).Magnitude < 8 then return end

    local dir = p2 - p1
    local len = dir.Magnitude
    if len < 5 then return end
    local unit = dir.Unit

    local toMe = myPos - p1
    local proj = toMe:Dot(unit)
    if proj < -10 or proj > len + 30 then return end

    local closest = p1 + unit * math.clamp(proj, 0, len)
    if (myPos - closest).Magnitude > CFG.KNIFE_DODGE_MIN_DIST then return end
    if math.abs(closest.Y - myPos.Y) > 10 then return end

    local perp = unit:Cross(Vector3.yAxis)
    if perp.Magnitude < 0.1 then perp = unit:Cross(Vector3.xAxis) end
    perp = Vector3.new(perp.X, 0, perp.Z)
    if perp.Magnitude < 0.1 then return end
    perp = perp.Unit

    local sideSign = 1
    if (myPos - closest):Dot(perp) < 0 then sideSign = -1 end

    local dodgePos = Vector3.new(
        myPos.X + perp.X * sideSign * CFG.KNIFE_DODGE_OFFSET,
        myPos.Y + 3,
        myPos.Z + perp.Z * sideSign * CFG.KNIFE_DODGE_OFFSET
    )

    myHRP.CFrame = CFrame.new(dodgePos)
    myHRP.Velocity = Vector3.zero
    myHRP.RotVelocity = Vector3.zero

    S.lastKnifeDodge = now

    if S.coinCollecting then
        if S.farmWalkBV then S.farmWalkBV.Velocity = Vector3.zero end
        S.farmTargetCoin = nil
        S.farmStuckPos = nil
        S.farmStuckAt = 0
    end

    F.notify("Knife dodged", 1)
end

function F.setupKnifeDodgeHook()
    -- Path A: WeaponService.GunFired (beam / throw path used on some maps)
    pcall(function()
        local cs = ReplicatedStorage:FindFirstChild("ClientServices")
        local ws = cs and cs:FindFirstChild("WeaponService")
        local gunFired = ws and ws:FindFirstChild("GunFired")
        if gunFired and (gunFired:IsA("RemoteEvent") or gunFired:IsA("BindableEvent")) then
            F.trackConn("knife_dodge", gunFired.OnClientEvent:Connect(function(a, b, c, d)
                local p1, p2 = b, c
                if typeof(a) == "Vector3" and typeof(b) == "Vector3" then
                    p1, p2 = a, b
                end
                if typeof(p1) == "Vector3" and typeof(p2) == "Vector3" then
                    task.spawn(F.tryDodgeKnife, p1, p2)
                end
            end))
        end
    end)

    -- Path B: watch workspace for thrown knife projectiles (often Attachment / BasePart named *Knife*)
    F.trackConn("knife_dodge_ws", workspace.ChildAdded:Connect(function(obj)
        if not MiscSettings.KnifeDodge then return end
        local n = (obj.Name or ""):lower()
        local isThrow = n:find("throw", 1, true) or n:find("knife", 1, true) or n:find("projectile", 1, true)
        if not isThrow then return end

        task.spawn(function()
            local start = tick()
            local lastPos = nil
            while tick() - start < 2.5 and obj and obj.Parent do
                local pos = nil
                if obj:IsA("BasePart") then
                    pos = obj.Position
                elseif obj:IsA("Model") and obj.PrimaryPart then
                    pos = obj.PrimaryPart.Position
                elseif obj:IsA("Attachment") then
                    pos = obj.WorldPosition
                else
                    local p = obj:FindFirstChildWhichIsA("BasePart", true)
                    if p then pos = p.Position end
                end
                if pos then
                    if lastPos and (pos - lastPos).Magnitude > 0.5 then
                        F.tryDodgeKnife(lastPos, pos)
                    end
                    lastPos = pos
                end
                task.wait(0.03)
            end
        end)
    end))

    -- Path C: CollectionService tag if present
    pcall(function()
        local CS = game:GetService("CollectionService")
        for _, tag in ipairs({ "ThrowingKnife", "ThrownKnife", "KnifeProjectile" }) do
            for _, obj in ipairs(CS:GetTagged(tag)) do
                -- already in world; Heartbeat path covers new ones via GetInstanceAddedSignal
            end
            F.trackConn("knife_dodge_tag_" .. tag, CS:GetInstanceAddedSignal(tag):Connect(function(obj)
                if not MiscSettings.KnifeDodge then return end
                task.spawn(function()
                    local start = tick()
                    local lastPos = nil
                    while tick() - start < 2.5 and obj and obj.Parent do
                        local p = obj:IsA("BasePart") and obj
                            or obj:FindFirstChildWhichIsA("BasePart", true)
                        if p then
                            if lastPos then F.tryDodgeKnife(lastPos, p.Position) end
                            lastPos = p.Position
                        end
                        task.wait(0.03)
                    end
                end)
            end))
        end
    end)
end

function F.isGunTool(t)
    if not t or not t:IsA("Tool") then return false end
    if t:FindFirstChild("Shoot") then return true end
    if t:FindFirstChild("Shoot", true) then return true end
    local name = t.Name:lower()
    return name:find("gun", 1, true) ~= nil
        or name:find("pistol", 1, true) ~= nil
        or name:find("revolver", 1, true) ~= nil
        or name:find("sheriff", 1, true) ~= nil
end

function F.findGunEquipped()
    local char = LocalPlayer.Character
    if not char then return nil end
    for _, t in ipairs(char:GetChildren()) do
        if t:IsA("Tool") and F.isGunTool(t) then
            return t
        end
    end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then
        local eq = hum:FindFirstChildWhichIsA("Tool")
        if eq and F.isGunTool(eq) then
            return eq
        end
    end
    return nil
end

function F.findGunInBackpack()
    local bp = LocalPlayer:FindFirstChildOfClass("Backpack")
    if not bp then return nil end
    for _, t in ipairs(bp:GetChildren()) do
        if t:IsA("Tool") and F.isGunTool(t) then
            return t
        end
    end
    return nil
end

function F.waitForGunAttachment(timeout)
    local deadline = tick() + (timeout or 1.2)
    while tick() < deadline do
        local char = LocalPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local att = hrp and hrp:FindFirstChild("GunRaycastAttachment")
        if att and att:IsA("Attachment") then
            return att
        end
        task.wait(0.05)
    end
    return nil
end

function F.ensureGunReady(fast)
    local char = LocalPlayer.Character
    if not char then return nil, "no character" end

    local equipped = F.findGunEquipped()
    if equipped and equipped.Parent == char then
        if not fast then
            F.waitForGunAttachment(0.35)
        end
        return equipped, "already in rig"
    end

    local inBag = F.findGunInBackpack()
    if not inBag then
        return nil, "no gun in rig or backpack"
    end

    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return nil, "no humanoid" end

    pcall(function()
        if inBag.Parent ~= char then
            inBag.Parent = char
        end
    end)
    pcall(function() hum:EquipTool(inBag) end)

    if fast then
        local eq = F.findGunEquipped()
        if eq and eq.Parent == char then
            return eq, "equipped fast"
        end
        task.wait(0.08)
        eq = F.findGunEquipped()
        if eq and eq.Parent == char then
            return eq, "equipped fast"
        end
        return nil, "equip timeout"
    end

    local deadline = tick() + 1.2
    while tick() < deadline do
        local eq = F.findGunEquipped()
        if eq and eq.Parent == char then
            F.waitForGunAttachment(0.5)
            return eq, "equipped from backpack"
        end
        task.wait(0.05)
    end
    return nil, "equip timeout"
end

local UNC = {
    hookmetamethod = type(hookmetamethod) == "function",
    getnamecallmethod = type(getnamecallmethod) == "function",
    getconnections = type(getconnections) == "function",
    hookfunction = type(hookfunction) == "function",
    firetouchinterest = type(firetouchinterest) == "function",
}

function F.isGunRelatedRemote(remote)
    if not remote then return false end
    if not (remote:IsA("RemoteEvent") or remote:IsA("RemoteFunction") or remote:IsA("BindableEvent")) then
        return false
    end
    local parent = remote.Parent
    if not parent then return false end
    if parent:IsA("Tool") and F.isGunTool(parent) then return true end
    if parent.Parent and parent.Parent:IsA("Tool") and F.isGunTool(parent.Parent) then return true end
    return false
end

function F.isGunShootRemote(remote)
    if not remote then return false end
    if not (remote:IsA("RemoteEvent") or remote:IsA("RemoteFunction") or remote:IsA("BindableEvent")) then
        return false
    end
    local n = remote.Name:lower()
    if n:find("shoot", 1, true) or n:find("fire", 1, true) then return true end
    return F.isGunRelatedRemote(remote)
end

function F.collectShootChannels(gun)
    local channels = {}
    if not gun then return channels end
    local function push(obj, kind)
        if obj then table.insert(channels, { obj = obj, kind = kind }) end
    end
    for _, child in ipairs(gun:GetChildren()) do
        local n = child.Name:lower()
        if n == "shoot" or n == "fire" or n == "gunshoot" then
            if child:IsA("RemoteEvent") then push(child, "RemoteEvent")
            elseif child:IsA("BindableEvent") then push(child, "BindableEvent")
            elseif child:IsA("RemoteFunction") then push(child, "RemoteFunction") end
        end
    end
    for _, desc in ipairs(gun:GetDescendants()) do
        if desc ~= gun then
            local n = desc.Name:lower()
            local parentName = desc.Parent and desc.Parent.Name:lower() or ""
            if n:find("shoot", 1, true) or (n == "fire" and parentName:find("event")) then
                if desc:IsA("RemoteEvent") then push(desc, "RemoteEvent")
                elseif desc:IsA("BindableEvent") then push(desc, "BindableEvent")
                elseif desc:IsA("RemoteFunction") then push(desc, "RemoteFunction") end
            end
        end
    end
    local seen, unique = {}, {}
    for _, ch in ipairs(channels) do
        if not seen[ch.obj] then
            seen[ch.obj] = true
            unique[#unique + 1] = ch
        end
    end
    return unique
end

function F.getGunRaycastOriginCF()
    local char = LocalPlayer.Character
    if not char then return nil end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return nil end
    local att = hrp:FindFirstChild("GunRaycastAttachment")
    if att and att:IsA("Attachment") then
        return att.WorldCFrame
    end
    local hand = char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm")
    if hand then return hand.CFrame end
    return hrp.CFrame
end

-- Forced aim used by WeaponService hooks (Madium-safe silent aim)
S.forceAimCF = nil
S.forceAimUntil = 0
S.weaponServiceHooked = false
S.weaponServiceMod = nil

function F.setForceAim(targetCF, duration)
    if typeof(targetCF) == "Vector3" then
        targetCF = CFrame.new(targetCF)
    end
    if typeof(targetCF) ~= "CFrame" then return end
    S.forceAimCF = targetCF
    S.forceAimUntil = tick() + (duration or 0.2)
end

function F.getForceAim()
    if S.forceAimCF and tick() <= S.forceAimUntil then
        return S.forceAimCF
    end
    return nil
end

function F.setupWeaponServiceAimHook()
    if S.weaponServiceHooked then return true end
    local ok, mod = pcall(function()
        local cs = ReplicatedStorage:WaitForChild("ClientServices", 3)
        if not cs then return nil end
        local ws = cs:FindFirstChild("WeaponService")
        if not ws then return nil end
        return require(ws)
    end)
    if not ok or type(mod) ~= "table" then
        return false
    end
    S.weaponServiceMod = mod

    local function wrapAimMethod(methodName)
        local original = mod[methodName]
        if type(original) ~= "function" then return end

        -- CRITICAL: hookfunction replaces the function in-place.
        -- Must call the *returned* old fn, never `original` (that is the hook → stack overflow).
        local hooked = false
        if type(hookfunction) == "function" then
            local okHook = pcall(function()
                local old
                old = hookfunction(original, function(self, ...)
                    local forced = F.getForceAim()
                    if forced then
                        return forced
                    end
                    return old(self, ...)
                end)
                hooked = true
            end)
            if not okHook then hooked = false end
        end

        if not hooked then
            -- Table replace: GunClient does WeaponService:GetMouseTargetCFrame()
            mod[methodName] = function(self, ...)
                local forced = F.getForceAim()
                if forced then
                    return forced
                end
                return original(self, ...)
            end
        end
    end

    -- Only hook the method GunClient uses for PC/mouse shots.
    -- Do NOT also hook GetTargetPosition with a bad hookfunction (causes recursion chains).
    wrapAimMethod("GetMouseTargetCFrame")
    S.weaponServiceHooked = true
    return true
end

-- Install as soon as possible
task.spawn(function()
    for _ = 1, 10 do
        if F.setupWeaponServiceAimHook() then break end
        task.wait(0.5)
    end
end)

function F.fireGunChannels(gun, originCF, targetCF)
    if not gun or not targetCF then return false, "bad args" end

    local target = targetCF
    if typeof(target) == "Vector3" then
        target = CFrame.new(target)
    elseif typeof(target) ~= "CFrame" then
        return false, "bad target"
    end

    -- forceAim FIRST so WeaponService / Activate path aims correctly
    F.setupWeaponServiceAimHook()
    F.setForceAim(target, 0.4)

    local origin = originCF
    if typeof(origin) ~= "CFrame" then
        origin = F.getGunRaycastOriginCF()
    end
    if typeof(origin) ~= "CFrame" then
        local hrp = F.getHRP()
        origin = hrp and hrp.CFrame or CFrame.new()
    end

    local shoot = gun:FindFirstChild("Shoot") or gun:FindFirstChild("Shoot", true)

    -- PC vanilla path benefits from Activate; mobile relies on FireServer
    if not isMobile then
        pcall(function() gun:Activate() end)
    end

    if shoot then
        if shoot:IsA("RemoteEvent") then
            local ok = pcall(function() shoot:FireServer(origin, target) end)
            if ok then return true, "FireServer" end
        elseif shoot:IsA("BindableEvent") then
            local ok = pcall(function() shoot:Fire(origin, target) end)
            if ok then return true, "Bindable" end
        end
    end

    pcall(function() gun:Activate() end)
    return true, "forceAim+activate"
end

function F.spectatePlayer(plr)
    if not plr or not plr.Character then return end
    local theirHum = plr.Character:FindFirstChildOfClass("Humanoid")
    if not theirHum then return end
    if not S.spectating then
        local cam = workspace.CurrentCamera
        S.spectateDefaultSubject = cam and cam.CameraSubject or nil
    end
    local cam = workspace.CurrentCamera
    if cam then
        cam.CameraSubject = theirHum
        cam.CameraType = Enum.CameraType.Custom
    end
    S.spectating = true
    S.spectateTarget = plr
end

function F.stopSpectating()
    local cam = workspace.CurrentCamera
    if cam then
        local myHum = F.getHumanoid()
        if myHum then
            cam.CameraSubject = myHum
        elseif S.spectateDefaultSubject then
            cam.CameraSubject = S.spectateDefaultSubject
        else
            cam.CameraSubject = nil
        end
        cam.CameraType = Enum.CameraType.Custom
    end
    S.spectating = false
    S.spectateTarget = nil
    S.spectateDefaultSubject = nil
end

local GunShootBindable = nil
local GunShootLastArgs = nil
local GunShootHandlerHooked = false

function F.hookGunShootEvent(bindable)
    if not bindable or not bindable:IsA("BindableEvent") then return end
    if GunShootHandlerHooked and GunShootBindable == bindable then return end
    if type(getconnections) ~= "function" or type(hookfunction) ~= "function" then return end

    GunShootBindable = bindable
    getgenv().HH_GunShootBindable = bindable
    GunShootHandlerHooked = false

    for _, conn in ipairs(getconnections(bindable.Event)) do
        if conn.Function then
            local old
            old = hookfunction(conn.Function, function(...)
                local args = table.pack(...)
                GunShootLastArgs = args

                if MiscSettings.SilentAim then
                    local murderer = F.getMurdererCached()
                    if F.isTargetSafe(murderer) then
                        local targetPart = F.getMM2TargetPart(murderer.Character)
                        if targetPart then
                            local newTargetCF = F.predictAim(targetPart)
                            if newTargetCF then
                                for i = 2, math.min(5, args.n) do
                                    if typeof(args[i]) == "CFrame" then
                                        args[i] = newTargetCF
                                        break
                                    end
                                end
                            end
                        end
                    end
                end

                return old(table.unpack(args, 1, args.n))
            end)
            GunShootHandlerHooked = true
            break
        end
    end
end

function F.scanForGunShoot()
    local char = LocalPlayer.Character
    if not char then return end
    for _, tool in ipairs(char:GetChildren()) do
        if tool:IsA("Tool") and F.isGunTool(tool) then
            local ev = tool:FindFirstChild("Shoot")
            if ev and ev:IsA("BindableEvent") then
                F.hookGunShootEvent(ev)
                return
            end
        end
    end
end

-- Scan BindableEvent Shoot on PC and mobile (PC GunClient often uses Bindable)
F.trackThread(task.spawn(function()
    while true do
        task.wait(0.4)
        F.scanForGunShoot()
    end
end))

function F.findGunDrop()
    for _, obj in ipairs(workspace:GetChildren()) do
        if obj:IsA("BasePart") and obj.Name:lower():find("gundrop") then return obj end
        if obj:IsA("Model") then
            local found = obj:FindFirstChild("GunDrop", true)
            if found and found:IsA("BasePart") then return found end
        end
    end
    local gd = workspace:FindFirstChild("GunDrop", true)
    if gd and gd:IsA("BasePart") then return gd end
    return nil
end

function F.hasTool(parent, toolName)
    if not parent then return false end
    for _, child in ipairs(parent:GetChildren()) do
        if child:IsA("Tool") then
            local name = child.Name:lower()
            if name == toolName:lower() or name:find(toolName:lower(), 1, true) then return true end
        end
    end
    return false
end

function F.getRoleFromCache(plr)
    local info = S.roleCache[plr.Name]
    if info and info.Role then return info.Role end
    return nil
end

function F.isLocalSheriffOrHero()
    local cached = F.getRoleFromCache(LocalPlayer)
    if cached == "Sheriff" or cached == "Hero" then return true end
    if F.findGunEquipped() or F.findGunInBackpack() then return true end
    return false
end

function F.isKnifeTool(t)
    if not t or not t:IsA("Tool") then return false end
    local n = t.Name:lower()
    if n:find("knife", 1, true) or n:find("blade", 1, true) or n:find("dagger", 1, true) then
        return true
    end
    -- MM2 knife often has Events/KnifeStabbed or similar
    if t:FindFirstChild("Events") or t:FindFirstChild("KnifeStabbed", true) then
        return true
    end
    return false
end

function F.playerHasKnife(plr)
    if not plr then return false end
    local char = plr.Character
    local bp = plr:FindFirstChildOfClass("Backpack")
    if char then
        for _, c in ipairs(char:GetChildren()) do
            if F.isKnifeTool(c) then return true end
        end
    end
    if bp then
        for _, c in ipairs(bp:GetChildren()) do
            if F.isKnifeTool(c) then return true end
        end
    end
    return false
end

function F.isPlrMurderer(plr)
    if not plr then return false end
    if plr == LocalPlayer then return false end
    if not plr.Parent then return false end
    local cached = F.getRoleFromCache(plr)
    if cached == "Murderer" then return true end
    return F.playerHasKnife(plr)
end

function F.isTargetSafe(plr)
    if not plr then return false end
    if plr == LocalPlayer then return false end
    if not plr.Character then return false end
    local hum = plr.Character:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then return false end
    if not F.isPlrMurderer(plr) then return false end
    return true
end

function F.getMM2Role(plr)
    if plr == LocalPlayer then return "Innocent" end
    local cached = F.getRoleFromCache(plr)
    if cached then
        if cached == "Hero" then return "Hero" end
        if cached == "Sheriff" then return "Sheriff" end
        if cached == "Murderer" then return "Murderer" end
    end
    local char = plr.Character
    local bp = plr:FindFirstChildOfClass("Backpack")
    if F.hasTool(char, "Knife") or F.hasTool(bp, "Knife") then return "Murderer" end
    if F.hasTool(char, "Gun") or F.hasTool(bp, "Gun") then
        local sheriffAlive = false
        for _, info in pairs(S.roleCache) do
            if info.Role == "Sheriff" then
                if not info.Dead then sheriffAlive = true end
                break
            end
        end
        if sheriffAlive then return "Sheriff" end
        return "Hero"
    end
    return "Innocent"
end

function F.getMurderer()
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and F.getRoleFromCache(plr) == "Murderer" then
            return plr
        end
    end
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and F.playerHasKnife(plr) then
            return plr
        end
    end
    return nil
end

function F.getMurdererCached()
    local now = tick()
    local cached = MurdererCache.plr
    if cached and cached.Parent and cached.Character and (now - MurdererCache.time) < CFG.MURDERER_TTL then
        return cached
    end
    local fresh = F.getMurderer()
    MurdererCache.plr = fresh
    MurdererCache.time = now
    return fresh
end

function F.getSheriff()
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            if F.getRoleFromCache(plr) == "Sheriff" then return plr end
        end
    end
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            if F.getRoleFromCache(plr) == "Hero" then return plr end
        end
    end
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            local char = plr.Character
            local bp = plr:FindFirstChild("Backpack")
            if (char and char:FindFirstChild("Gun")) or (bp and bp:FindFirstChild("Gun")) then
                return plr
            end
        end
    end
    return nil
end

function F.getHero()
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            if F.getRoleFromCache(plr) == "Hero" then return plr end
        end
    end
    return nil
end

function F.isLocalMurderer()
    local cached = F.getRoleFromCache(LocalPlayer)
    if cached == "Murderer" then return true end
    local char = LocalPlayer.Character
    local bp = LocalPlayer:FindFirstChild("Backpack")
    if (char and char:FindFirstChild("Knife")) or (bp and bp:FindFirstChild("Knife")) then return true end
    return false
end

function F.getMM2TargetPart(character)
    if not character then return nil end
    local mode = AimbotSettings.MM2Target
    if mode == "Head" then
        return character:FindFirstChild("Head")
    elseif mode == "Torso" then
        return character:FindFirstChild("UpperTorso")
            or character:FindFirstChild("Torso")
            or character:FindFirstChild("HumanoidRootPart")
    else
        return character:FindFirstChild("HumanoidRootPart")
    end
end

function F.predictAim(targetPart)
    if not targetPart then return nil end
    local ok, ping = pcall(function() return LocalPlayer:GetNetworkPing() end)
    if not ok or not ping or ping <= 0 then ping = 0.05 end
    local vel = targetPart.AssemblyLinearVelocity
    return CFrame.new(targetPart.Position + vel * (ping * 1.15))
end

function F.getPredictedPosition(plr, shootOffset)
    if not plr or not plr.Character then return nil end
    local torso = plr.Character:FindFirstChild("UpperTorso") or plr.Character:FindFirstChild("HumanoidRootPart")
    local hum = plr.Character:FindFirstChildOfClass("Humanoid")
    if not torso or not hum then return nil end
    local offset = shootOffset or CFG.YARHM_SHOOT_OFFSET
    local vel = torso.AssemblyLinearVelocity
    local moveDir = hum.MoveDirection
    return torso.Position
        + ((vel * Vector3.new(0.75, 0.5, 0.75)) * (offset / 15))
        + moveDir * offset
end

function F.getCharacterFromPart(part)
    if not part then return nil end
    local current = part
    while current and current ~= workspace do
        if current:IsA("Model") then
            local plr = Players:GetPlayerFromCharacter(current)
            if plr then return plr end
        end
        current = current.Parent
    end
    return nil
end

function F.classifyPathHit(originPos, targetPos, targetChar)
    local dir = targetPos - originPos
    local dist = dir.Magnitude
    if dist < 0.5 then return "clear", nil end
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    local ignore = { workspace.CurrentCamera }
    if LocalPlayer.Character then table.insert(ignore, LocalPlayer.Character) end
    params.FilterDescendantsInstances = ignore
    params.IgnoreWater = true
    local result = workspace:Raycast(originPos, dir.Unit * (dist + 1), params)
    if not result then return "clear", nil end
    if targetChar and (result.Instance:IsDescendantOf(targetChar) or result.Instance == targetChar) then
        return "target", nil
    end
    local hitPlr = F.getCharacterFromPart(result.Instance)
    if hitPlr and hitPlr ~= LocalPlayer then
        local role = F.getMM2Role(hitPlr)
        if role ~= "Murderer" then return "innocent", hitPlr end
        return "clear", nil
    end
    return "wall", nil
end

function F.applyGracePeriod(plr, isCurrentlyVisible)
    if not plr then return isCurrentlyVisible end
    local now = tick()
    local tv = TargetVisibility[plr]
    if not tv then
        tv = { wasHidden = false, visibleSince = nil }
        TargetVisibility[plr] = tv
    end
    if isCurrentlyVisible then
        if tv.wasHidden then
            if not tv.visibleSince then tv.visibleSince = now end
            if (now - tv.visibleSince) >= CFG.WALL_GRACE_TIME then
                tv.wasHidden = false
                tv.visibleSince = nil
                return true
            end
            return false
        end
        return true
    else
        tv.wasHidden = true
        tv.visibleSince = nil
        return false
    end
end

function F.isVisibleForShot(originPos, targetPos, targetChar, targetPlr)
    local hitType = F.classifyPathHit(originPos, targetPos, targetChar)
    if hitType == "innocent" then
        if targetPlr then
            local tv = TargetVisibility[targetPlr]
            if tv then
                tv.wasHidden = true
                tv.visibleSince = nil
            end
        end
        return false
    end
    if not AimbotSettings.WallCheck then return true end
    if hitType == "wall" then return F.applyGracePeriod(targetPlr, false) end
    return F.applyGracePeriod(targetPlr, true)
end

function F.isVisible(originPos, targetPos, targetChar)
    local dir = targetPos - originPos
    local dist = dir.Magnitude
    if dist < 0.5 then return true end
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    local ignore = { workspace.CurrentCamera }
    if LocalPlayer.Character then table.insert(ignore, LocalPlayer.Character) end
    params.FilterDescendantsInstances = ignore
    params.IgnoreWater = true
    local result = workspace:Raycast(originPos, dir.Unit * (dist + 1), params)
    if not result then return true end
    if targetChar and (result.Instance:IsDescendantOf(targetChar) or result.Instance == targetChar) then
        return true
    end
    return false
end

function F.buildBeamPath(fromPos, toPos, targetChar)
    local waypoints = { fromPos }
    local current = fromPos
    local iterations = 0
    while iterations < 14 do
        iterations = iterations + 1
        local diff = toPos - current
        local dist = diff.Magnitude
        if dist < 1 then break end
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        local ignore = { workspace.CurrentCamera }
        if LocalPlayer.Character then table.insert(ignore, LocalPlayer.Character) end
        params.FilterDescendantsInstances = ignore
        params.IgnoreWater = true
        local result = workspace:Raycast(current, diff, params)
        if not result then
            table.insert(waypoints, toPos)
            break
        end
        if targetChar and (result.Instance:IsDescendantOf(targetChar) or result.Instance == targetChar) then
            table.insert(waypoints, toPos)
            break
        end
        local hitPlr = F.getCharacterFromPart(result.Instance)
        if hitPlr and hitPlr ~= LocalPlayer then
            local role = F.getMM2Role(hitPlr)
            if role == "Murderer" then
                table.insert(waypoints, toPos)
                break
            end
        end
        local hitPos = result.Position
        local normal = result.Normal
        local travel = hitPos - current
        local travelMag = travel.Magnitude
        if travelMag < 0.1 then
            table.insert(waypoints, toPos)
            break
        end
        local perp = normal:Cross(Vector3.yAxis)
        if perp.Magnitude < 0.01 then perp = normal:Cross(Vector3.xAxis) end
        perp = perp.Unit
        local offset = 3
        local sideA = hitPos + perp * offset
        local sideB = hitPos - perp * offset
        local distA = (sideA - toPos).Magnitude
        local distB = (sideB - toPos).Magnitude
        local chosen
        if distA < distB then
            chosen = sideA + travel.Unit * 0.5
        else
            chosen = sideB + travel.Unit * 0.5
        end
        local newPoint = chosen
        if (newPoint - current).Magnitude < 0.5 then
            newPoint = current + travel.Unit * 1
        end
        table.insert(waypoints, newPoint)
        current = newPoint
    end
    if (waypoints[#waypoints] - toPos).Magnitude > 1 then
        table.insert(waypoints, toPos)
    end
    return waypoints
end

function F.getGunRaycastOrigin()
    local char = LocalPlayer.Character
    if not char then return nil end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return nil end
    local att = hrp:FindFirstChild("GunRaycastAttachment") or F.waitForGunAttachment(0.5)
    if att and att:IsA("Attachment") then
        return att.WorldCFrame
    end
    local hand = char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm")
    if hand then return hand.CFrame end
    return hrp.CFrame
end

function F.getWallbangOrigin(targetChar, targetPart)
    local aimPart = targetPart
        or (targetChar and (targetChar:FindFirstChild("Head")
            or targetChar:FindFirstChild("HumanoidRootPart")))
    if not aimPart then return nil end
    local pos = aimPart.Position
    local myHRP = F.getHRP()
    local from = myHRP and myHRP.Position or pos
    local dir = (pos - from)
    if dir.Magnitude < 0.1 then
        dir = Vector3.new(0, 0, -1)
    else
        dir = dir.Unit
    end
    -- Very close to target so server ray is basically point-blank past walls
    return CFrame.new(pos - dir * 0.85 + Vector3.new(0, 0.2, 0), pos)
end

function F.getCloseKillOrigin(targetChar, targetPart)
    local aimPart = targetPart
        or (targetChar and (targetChar:FindFirstChild("Head")
            or targetChar:FindFirstChild("HumanoidRootPart")))
    if not aimPart then return nil end
    local pos = aimPart.Position
    local myHRP = F.getHRP()
    local from = myHRP and myHRP.Position or (workspace.CurrentCamera and workspace.CurrentCamera.CFrame.Position) or pos
    local dir = pos - from
    if dir.Magnitude < 0.1 then
        dir = Vector3.new(0, 0, -1)
    else
        dir = dir.Unit
    end
    local originPos = pos - dir * 2.4 + Vector3.new(0, 0.25, 0)
    if F.classifyPathHit(originPos, pos, targetChar) == "innocent" then
        return nil
    end
    return CFrame.new(originPos)
end

function F.pathBlockedTo(targetChar, targetPart)
    local origin = F.getGunRaycastOrigin()
    if not origin or not targetPart then return false end
    local hitType = F.classifyPathHit(origin.Position, targetPart.Position, targetChar)
    return hitType == "wall" or hitType == "innocent"
end

function F.fireGunShootRemote(gun, originCF, targetCF)
    if not gun or not originCF or not targetCF then return false, "bad args" end
    -- Unified multi-path (handles string-first, CFrame, Vector3, Bindable, etc.)
    return F.fireGunChannels(gun, originCF, targetCF)
end

function F.buildTargetCF(targetPlr, targetPart)
    if targetPart then
        local pred = F.predictAim(targetPart)
        if pred then return pred end
        return CFrame.new(targetPart.Position)
    end
    local pos = F.getPredictedPosition(targetPlr, CFG.YARHM_SHOOT_OFFSET)
    if pos then return CFrame.new(pos) end
    local hrp = targetPlr.Character and targetPlr.Character:FindFirstChild("HumanoidRootPart")
    if hrp then return CFrame.new(hrp.Position) end
    return nil
end

function F.prepareGun()
    local char = LocalPlayer.Character
    if not char then return nil, "no character" end
    local gun, how = F.ensureGunReady()
    if not gun then return nil, "gun: " .. tostring(how) end
    if gun.Parent ~= char then
        pcall(function() gun.Parent = char end)
        task.wait(0.08)
        if gun.Parent ~= char then return nil, "gun not in rig" end
    end
    return gun, how
end

function F.happyhubShoot(originCF, targetCF, gun)
    local char = LocalPlayer.Character
    if not char then return false end
    gun = gun or F.findGunEquipped() or F.ensureGunReady(true)
    if not gun or gun.Parent ~= char then return false end
    if not targetCF then return false end
    -- Prefer caller origin (wallbang) over real gun attachment
    local origin = originCF
    if typeof(origin) ~= "CFrame" then
        origin = F.getGunRaycastOriginCF()
    end
    local ok = F.fireGunChannels(gun, origin, targetCF)
    return ok and true or false
end

-- Fast path: gun already in character (for Auto Fire / Silent Aim)
function F.happyhubFireAtFast(targetPlr, targetPart)
    if not targetPlr or not targetPlr.Character then return false end
    local char = LocalPlayer.Character
    if not char then return false end

    local gun = F.findGunEquipped()
    if not gun then
        gun = F.ensureGunReady(true)
    end
    if not gun or gun.Parent ~= char then return false end

    local originCF = F.getGunRaycastOriginCF()
    if not originCF then return false end

    local targetCF
    if targetPart then
        targetCF = F.predictAim(targetPart) or CFrame.new(targetPart.Position)
    else
        local hrp = targetPlr.Character:FindFirstChild("HumanoidRootPart")
        if not hrp then return false end
        targetCF = CFrame.new(hrp.Position)
    end
    return F.happyhubShoot(originCF, targetCF, gun)
end

function F.happyhubFireAt(targetPlr, targetPart)
    if not targetPlr or not targetPlr.Character then return false end
    local char = LocalPlayer.Character
    if not char then return false end

    local gun = F.findGunEquipped()
    if gun and gun.Parent == char then
        return F.happyhubFireAtFast(targetPlr, targetPart)
    end

    gun = F.ensureGunReady(true)
    if not gun or gun.Parent ~= char then return false end
    F.waitForGunAttachment(0.25)

    return F.happyhubFireAtFast(targetPlr, targetPart)
end

function F.happyhubInstakill(targetPlr, allowDuringFarm)
    if not allowDuringFarm and F.shouldWaitForCoins() then return false end
    if not targetPlr or not targetPlr.Character then return false end
    local char = LocalPlayer.Character
    if not char then return false end
    local gun = F.findGunEquipped() or F.ensureGunReady(true)
    if not gun or gun.Parent ~= char then return false end

    local targetPart = F.getMM2TargetPart(targetPlr.Character)
        or targetPlr.Character:FindFirstChild("Head")
        or targetPlr.Character:FindFirstChild("HumanoidRootPart")
    if not targetPart then return false end

    local targetCF = F.predictAim(targetPart) or CFrame.new(targetPart.Position)
    local pos = targetPart.Position

    -- Force WeaponService aim hard
    F.setupWeaponServiceAimHook()
    F.setForceAim(targetCF, 0.45)

    -- Temporarily move GunRaycastAttachment next to the target (helps client paths)
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local att = hrp and hrp:FindFirstChild("GunRaycastAttachment")
    local oldAttCF = nil
    if att and att:IsA("Attachment") then
        oldAttCF = att.CFrame
        local myPos = hrp.Position
        local dir = (pos - myPos)
        if dir.Magnitude < 0.1 then dir = Vector3.new(0, 0, -1) else dir = dir.Unit end
        local worldOrigin = pos - dir * 0.9 + Vector3.new(0, 0.15, 0)
        pcall(function()
            att.WorldCFrame = CFrame.new(worldOrigin, pos)
        end)
    end

    local myHRP = F.getHRP()
    local from = myHRP and myHRP.Position or pos
    local dir = (pos - from)
    if dir.Magnitude < 0.1 then dir = Vector3.new(0, 0, -1) else dir = dir.Unit end

    -- Multiple wallbang origins: point-blank + slight offsets
    local origins = {
        CFrame.new(pos - dir * 0.7 + Vector3.new(0, 0.15, 0), pos),
        CFrame.new(pos - dir * 1.2 + Vector3.new(0, 0.25, 0), pos),
        CFrame.new(pos + Vector3.new(0, 0.5, 0), pos), -- above head
        F.getWallbangOrigin(targetPlr.Character, targetPart),
    }

    local anyOk = false
    for _, originCF in ipairs(origins) do
        if typeof(originCF) == "CFrame" then
            local ok = F.fireGunChannels(gun, originCF, targetCF)
            if ok then anyOk = true end
        end
    end

    -- Also Activate for vanilla path (forceAim already set)
    pcall(function() gun:Activate() end)

    -- Restore attachment
    if att and oldAttCF then
        pcall(function() att.CFrame = oldAttCF end)
    end

    return anyOk
end

function F.shootAt(targetPlr, targetPart, wallbang)
    if wallbang then
        return F.happyhubInstakill(targetPlr)
    end
    return F.happyhubFireAt(targetPlr, targetPart)
end

function F.yarhmFireAt(targetPlr, targetPart)
    return F.happyhubFireAt(targetPlr, targetPart)
end

function F.yarhmInstakill(targetPlr)
    return F.happyhubInstakill(targetPlr)
end

function F.autoKillShot(targetPlr)
    return F.happyhubInstakill(targetPlr)
end

function F.mobileForceShoot()
    -- Mobile GunClient ignores Tool.Activated (uses TouchTapInWorld only).
    -- Always shoot via direct FireServer + forceAim.
    local murderer = F.getMurderer()
    if not murderer or not murderer.Character then
        F.notify("No murderer", 1.5)
        return false
    end
    local hum = murderer.Character:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then
        F.notify("Murderer dead", 1.5)
        return false
    end

    local gun = F.findGunEquipped() or F.ensureGunReady(true)
    if not gun then
        F.notify("No gun", 1.5)
        return false
    end

    local targetPart = F.getMM2TargetPart(murderer.Character)
    local targetCF = targetPart and (F.predictAim(targetPart) or CFrame.new(targetPart.Position))
        or CFrame.new(murderer.Character.HumanoidRootPart.Position)

    -- Force WeaponService aim for any client path that still runs
    F.setupWeaponServiceAimHook()
    F.setForceAim(targetCF, 0.35)

    local origin = F.getGunRaycastOriginCF()
    local ok = F.happyhubShoot(origin, targetCF, gun)
    if ok then
        F.notify("Shot " .. (murderer.DisplayName or murderer.Name), 1.2)
        return true
    end
    F.notify("Fire failed", 2)
    return false
end

function F.clearBeamPool(pool)
    for _, seg in ipairs(pool.segments) do
        if seg.beam and seg.beam.Parent then seg.beam:Destroy() end
        if seg.att0 and seg.att0.Parent then seg.att0:Destroy() end
        if seg.att1 and seg.att1.Parent then seg.att1:Destroy() end
        if seg.startPart and seg.startPart.Parent then seg.startPart:Destroy() end
        if seg.endPart and seg.endPart.Parent then seg.endPart:Destroy() end
    end
    pool.segments = {}
end

function F.createBeamSegment()
    local startPart = Instance.new("Part")
    startPart.Name = "HH_BeamSegStart"
    startPart.Size = Vector3.new(0.1, 0.1, 0.1)
    startPart.Transparency = 1
    startPart.CanCollide = false
    startPart.Anchored = true
    startPart.Massless = true
    startPart.Parent = workspace

    local endPart = Instance.new("Part")
    endPart.Name = "HH_BeamSegEnd"
    endPart.Size = Vector3.new(0.1, 0.1, 0.1)
    endPart.Transparency = 1
    endPart.CanCollide = false
    endPart.Anchored = true
    endPart.Massless = true
    endPart.Parent = workspace

    local att0 = Instance.new("Attachment")
    att0.Parent = startPart
    local att1 = Instance.new("Attachment")
    att1.Parent = endPart

    local beam = Instance.new("Beam")
    beam.Attachment0 = att0
    beam.Attachment1 = att1
    beam.FaceCamera = true
    beam.Width0 = 0.15
    beam.Width1 = 0.15
    beam.Color = ColorSequence.new(BEAM.CLEAR)
    beam.Transparency = NumberSequence.new(0.2)
    beam.LightEmission = 1
    beam.Parent = startPart

    return { beam = beam, att0 = att0, att1 = att1, startPart = startPart, endPart = endPart }
end

function F.ensureSegments(pool, count)
    while #pool.segments < count do
        table.insert(pool.segments, F.createBeamSegment())
    end
    while #pool.segments > count do
        local seg = table.remove(pool.segments)
        if seg.beam then seg.beam:Destroy() end
        if seg.att0 then seg.att0:Destroy() end
        if seg.att1 then seg.att1:Destroy() end
        if seg.startPart then seg.startPart:Destroy() end
        if seg.endPart then seg.endPart:Destroy() end
    end
end

function F.renderBeamPath(pool, waypoints, color)
    local needed = #waypoints - 1
    if needed < 1 then
        F.ensureSegments(pool, 0)
        return
    end
    F.ensureSegments(pool, needed)
    for i = 1, needed do
        local seg = pool.segments[i]
        local a = waypoints[i]
        local b = waypoints[i + 1]
        seg.startPart.CFrame = CFrame.new(a)
        seg.endPart.CFrame = CFrame.new(b)
        seg.beam.Width0 = 0.15
        seg.beam.Width1 = 0.15
        seg.beam.Color = ColorSequence.new(color)
        seg.beam.Transparency = NumberSequence.new(0.2)
    end
end

function F.updateBeam()
    if VisualSettings.Beam then
        local myHRP = F.getHRP()
        local murderer = F.getMurdererCached()
        if myHRP and F.isTargetSafe(murderer) then
            local targetPart = F.getMM2TargetPart(murderer.Character)
            if targetPart then
                local waypoints = F.buildBeamPath(myHRP.Position, targetPart.Position, murderer.Character)
                local hitType = F.classifyPathHit(myHRP.Position, targetPart.Position, murderer.Character)
                local color
                if hitType == "clear" or hitType == "target" then
                    color = BEAM.CLEAR
                elseif hitType == "innocent" then
                    color = BEAM.INNO
                else
                    color = BEAM.WALL
                end
                F.renderBeamPath(S.beamData, waypoints, color)
            else
                F.clearBeamPool(S.beamData)
            end
        else
            F.clearBeamPool(S.beamData)
        end
    elseif #S.beamData.segments > 0 then
        F.clearBeamPool(S.beamData)
    end
end

function F.ensureBeamConn()
    F.dropConn("beam")
    F.trackConn("beam", RunService.Heartbeat:Connect(function()
        local now = tick()
        if now - S.beamData.lastTick < 0.08 then return end
        S.beamData.lastTick = now
        F.updateBeam()
    end))
end

function F.stopBeamIfIdle()
    if VisualSettings.Beam then return end
    F.dropConn("beam")
    F.clearBeamPool(S.beamData)
end

function F.refreshBeam()
    if ConnectionRegistry["beam"] then
        S.beamData.lastTick = 0
        F.updateBeam()
    end
end

function F.startAntiVoid()
    F.dropConn("antivoid")
    F.trackConn("antivoid", RunService.Heartbeat:Connect(function()
        if not MiscSettings.AntiVoid then return end
        local hrp = F.getHRP()
        if not hrp then
            S.lastSafeCFrame = nil
            return
        end
        local pos = hrp.Position
        if pos.Y >= AntiVoidSettings.SafeY then
            S.lastSafeCFrame = hrp.CFrame
        elseif pos.Y <= AntiVoidSettings.Threshold and S.lastSafeCFrame then
            hrp.CFrame = S.lastSafeCFrame
            hrp.Velocity = Vector3.zero
            hrp.RotVelocity = Vector3.zero
        end
    end))
end

function F.stopAntiVoid()
    F.dropConn("antivoid")
    S.lastSafeCFrame = nil
end

function F.playEmote(emoteName, emoteId)
    local char = LocalPlayer.Character
    if not char then F.notify("No character") return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    local animator = hum:FindFirstChildOfClass("Animator")
    if not animator then return end
    if S.currentEmoteTrack then
        pcall(function() S.currentEmoteTrack:Stop(0.1) end)
        S.currentEmoteTrack = nil
    end
    local anim = Instance.new("Animation")
    anim.AnimationId = "rbxassetid://" .. emoteId
    local ok, track = pcall(function() return animator:LoadAnimation(anim) end)
    if ok and track then
        track.Priority = Enum.AnimationPriority.Action
        track.Looped = true
        track:Play(0.1)
        S.currentEmoteTrack = track
        F.notify("Emote: " .. emoteName, 1.5)
    else
        F.notify("Failed: " .. emoteName, 2)
    end
end

function F.playMiniBoxAnimation()
    local char = LocalPlayer.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    local animator = hum:FindFirstChildOfClass("Animator")
    if not animator then return end

    if S.miniBoxTrack then
        pcall(function() S.miniBoxTrack:Stop(0.1) end)
        S.miniBoxTrack = nil
    end

    local anim = Instance.new("Animation")
    anim.AnimationId = MINI_BOX_ANIM_ID
    local ok, track = pcall(function() return animator:LoadAnimation(anim) end)
    if ok and track then
        track.Priority = Enum.AnimationPriority.Action4
        track.Looped = true
        track:Play(0.1)
        S.miniBoxTrack = track
    end
end

function F.stopMiniBoxAnimation()
    if S.miniBoxTrack then
        pcall(function() S.miniBoxTrack:Stop(0.1) end)
        S.miniBoxTrack = nil
    end
end

function F.playMusic()
    if not MiscSettings.MusicCompanion then return end
    if S.musicSound then
        S.musicSound:Stop()
        S.musicSound:Destroy()
        S.musicSound = nil
    end
    local selected = MUSIC_TRACKS[1]
    for _, track in ipairs(MUSIC_TRACKS) do
        if track.name == MiscSettings.SelectedMusic then
            selected = track
            break
        end
    end
    S.musicSound = Instance.new("Sound")
    S.musicSound.SoundId = "rbxassetid://" .. selected.id
    S.musicSound.Volume = 10
    S.musicSound.Looped = true
    S.musicSound.Parent = game:GetService("SoundService")
    S.musicSound:Play()
    F.notify("Playing: " .. selected.name)
end

function F.stopMusic()
    if S.musicSound then
        S.musicSound:Stop()
        S.musicSound:Destroy()
        S.musicSound = nil
    end
end

-- Madium (and some other executors) corrupt __namecall so that methods like
-- GetNetworkPing / GetPlayerFromCharacter get called on the Shoot RemoteEvent.
-- Detect that and NEVER install a namecall silent-aim hook there.
local function F_isUnstableNamecallExecutor()
    local name = ""
    pcall(function()
        if identifyexecutor then name = tostring(identifyexecutor()) end
    end)
    name = string.lower(name or "")
    -- Corrupts game.__namecall (methods end up on RemoteEvent Shoot)
    if name:find("madium", 1, true) or name:find("medium", 1, true)
        or name:find("delta", 1, true) or name:find("codex", 1, true)
        or name:find("fluxus", 1, true) or name:find("hydrogen", 1, true) then
        return true
    end
    if isMobile then return true end
    if type(hookmetamethod) ~= "function" then return true end
    return false
end

S.useNamecallSilentAim = not F_isUnstableNamecallExecutor()

pcall(function()
    if not S.useNamecallSilentAim then
        S.silentAimHookInstalled = false
        return
    end
    if type(hookmetamethod) ~= "function" or type(getnamecallmethod) ~= "function" then
        return
    end

    local oldNamecall
    local checkcaller = type(checkcaller) == "function" and checkcaller or function() return false end

    local function hookFn(self, ...)
        local method = getnamecallmethod()
        -- Forward everything except the one Shoot FireServer we care about
        if method ~= "FireServer" then
            return oldNamecall(self, ...)
        end
        if typeof(self) ~= "Instance" or not self:IsA("RemoteEvent") then
            return oldNamecall(self, ...)
        end

        local rName = (self.Name and self.Name:lower()) or ""
        if rName ~= "shoot" and not rName:find("shoot", 1, true) then
            return oldNamecall(self, ...)
        end

        -- Only rewrite when Silent Aim is on and this is a real client shot
        if not MiscSettings.SilentAim or checkcaller() then
            return oldNamecall(self, ...)
        end
        if F.shouldWaitForCoins() then
            return oldNamecall(self, ...)
        end

        local murderer = F.getMurdererCached()
        if not F.isTargetSafe(murderer) then
            return oldNamecall(self, ...)
        end
        local targetPart = F.getMM2TargetPart(murderer.Character)
        if not targetPart then
            return oldNamecall(self, ...)
        end

        local myHRP = F.getHRP()
        local originPos = (myHRP and myHRP.Position)
            or (workspace.CurrentCamera and workspace.CurrentCamera.CFrame.Position)
        -- Respect Wall Check for classic silent aim (toggle off to ignore walls)
        if originPos and AimbotSettings.WallCheck then
            if not F.isVisibleForShot(originPos, targetPart.Position, murderer.Character, murderer) then
                return oldNamecall(self, ...)
            end
        end

        local newTarget = F.predictAim(targetPart) or CFrame.new(targetPart.Position)
        if not newTarget then
            return oldNamecall(self, ...)
        end

        -- Keep forceAim in sync so WeaponService path also tracks target
        F.setForceAim(newTarget, 0.35)

        local args = table.pack(...)
        -- Flexible rewrite: find first CFrame/Vector3 that looks like target and replace
        local replaced = false
        if args.n >= 2 then
            -- Common: FireServer(originCF, targetCF)
            if typeof(args[1]) == "CFrame" and typeof(args[2]) == "CFrame" then
                args[2] = newTarget
                replaced = true
            elseif typeof(args[1]) == "CFrame" and typeof(args[2]) == "Vector3" then
                args[2] = newTarget.Position
                replaced = true
            elseif typeof(args[1]) == "Vector3" and typeof(args[2]) == "Vector3" then
                args[2] = newTarget.Position
                replaced = true
            elseif typeof(args[1]) == "Vector3" and typeof(args[2]) == "CFrame" then
                args[2] = newTarget
                replaced = true
            end
        end
        if not replaced and args.n >= 1 then
            -- Single-arg variants
            if typeof(args[1]) == "CFrame" then
                args[1] = newTarget
                replaced = true
            elseif typeof(args[1]) == "Vector3" then
                args[1] = newTarget.Position
                replaced = true
            end
        end
        if not replaced then
            return oldNamecall(self, ...)
        end
        return oldNamecall(self, table.unpack(args, 1, args.n))
    end

    if type(newcclosure) == "function" then
        oldNamecall = hookmetamethod(game, "__namecall", newcclosure(hookFn))
    else
        oldNamecall = hookmetamethod(game, "__namecall", hookFn)
    end
    S.silentAimHookInstalled = true
    S.hookNamecall = hookmetamethod
    S.getNamecall = getnamecallmethod
end)

-- PC Silent Aim path
function F.silentAimFirePC(murderer, targetPart)
    if not murderer or not targetPart then return false end
    local char = LocalPlayer.Character
    if not char then return false end

    local gun = F.findGunEquipped()
    if not gun then
        gun = F.ensureGunReady(true)
    end
    if not gun or gun.Parent ~= char then return false end

    -- Keep Bindable handler hooked
    F.scanForGunShoot()

    local targetCF = F.predictAim(targetPart) or CFrame.new(targetPart.Position)
    local originCF = F.getGunRaycastOriginCF()
    if not originCF then
        local hrp = char:FindFirstChild("HumanoidRootPart")
        originCF = hrp and hrp.CFrame or CFrame.new(targetPart.Position)
    end

    -- 1) forceAim FIRST
    F.setupWeaponServiceAimHook()
    F.setForceAim(targetCF, 0.5)

    -- 2) Activate (WeaponService uses forceAim)
    pcall(function() gun:Activate() end)

    -- 3) Fire every shoot channel we can find
    local shoot = gun:FindFirstChild("Shoot") or gun:FindFirstChild("Shoot", true)
    if shoot and shoot:IsA("RemoteEvent") then
        pcall(function() shoot:FireServer(originCF, targetCF) end)
    elseif shoot and shoot:IsA("BindableEvent") then
        pcall(function() shoot:Fire(originCF, targetCF) end)
        -- Also try connections path args rewrite already hooked
        pcall(function() shoot:Fire(originCF, targetCF) end)
    end
    F.fireGunChannels(gun, originCF, targetCF)
    return true
end

-- Mobile Silent Aim path
function F.silentAimFireMobile(murderer, targetPart)
    if not murderer or not targetPart then return false end
    return F.happyhubFireAtFast(murderer, targetPart)
end

-- CRITICAL: do NOT block on gameProcessed (gp).
-- On PC, clicking with a Tool equipped is often gameProcessed=true,
-- which was swallowing Silent Aim entirely.
F.trackConn("silent_click", UserInputService.InputBegan:Connect(function(input, gp)
    if not MiscSettings.SilentAim then return end
    local isClick = input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch
    if not isClick then return end
    if F.shouldWaitForCoins() then return end

    local murderer = F.getMurderer()
    if not murderer or not murderer.Character then return end
    local hum = murderer.Character:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then return end
    local targetPart = F.getMM2TargetPart(murderer.Character)
    if not targetPart then return end

    -- forceAim immediately on input thread (before Activate processes)
    local targetCF = F.predictAim(targetPart) or CFrame.new(targetPart.Position)
    F.setupWeaponServiceAimHook()
    F.setForceAim(targetCF, 0.5)

    F.trackThread(task.spawn(function()
        if isMobile then
            F.silentAimFireMobile(murderer, targetPart)
        else
            F.silentAimFirePC(murderer, targetPart)
        end
    end))
end))

-- Continuous forceAim while Silent Aim is on (so ANY vanilla shot tracks Murderer)
F.dropConn("silent_forceaim")
F.trackConn("silent_forceaim", RunService.RenderStepped:Connect(function()
    if not MiscSettings.SilentAim then return end
    if F.shouldWaitForCoins() then return end
    local murderer = F.getMurdererCached()
    if not F.isTargetSafe(murderer) then return end
    local targetPart = F.getMM2TargetPart(murderer.Character)
    if not targetPart then return end
    local targetCF = F.predictAim(targetPart) or CFrame.new(targetPart.Position)
    F.setForceAim(targetCF, 0.12)
end))

function F.equipKnife()
    local char = LocalPlayer.Character
    if not char then return false end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return false end
    for _, tool in ipairs(char:GetChildren()) do
        if tool:IsA("Tool") and tool.Name:lower():find("knife", 1, true) then
            return true
        end
    end
    local bp = LocalPlayer:FindFirstChildOfClass("Backpack")
    if bp then
        for _, tool in ipairs(bp:GetChildren()) do
            if tool:IsA("Tool") and tool.Name:lower():find("knife", 1, true) then
                pcall(function() hum:EquipTool(tool) end)
                task.wait(0.3)
                return true
            end
        end
    end
    return false
end

function F.getLocalKnife()
    local char = LocalPlayer.Character
    if not char then return nil end
    for _, tool in ipairs(char:GetChildren()) do
        if tool:IsA("Tool") and tool.Name:lower():find("knife", 1, true) then
            return tool
        end
    end
    return nil
end

function F.getTpEvent()
    if S.tpEvent and S.tpEvent.Parent then return S.tpEvent end
    local remotes = ReplicatedStorage:FindFirstChild("Remotes")
    if not remotes then return nil end
    local gameplay = remotes:FindFirstChild("Gameplay")
    if not gameplay then return nil end
    S.tpEvent = gameplay:FindFirstChild("TeleportToPart")
    return S.tpEvent
end

function F.fireTeleportToPart(sourcePart, destinationPart)
    -- This map rejects Instance/Vector3 on TeleportToPart. String-only, minimal.
    local ev = F.getTpEvent()
    if not ev then return false end
    local srcName = (typeof(sourcePart) == "Instance" and sourcePart.Name) or (type(sourcePart) == "string" and sourcePart) or nil
    local dstName = (typeof(destinationPart) == "Instance" and destinationPart.Name) or (type(destinationPart) == "string" and destinationPart) or nil
    if not srcName and not dstName then return false end
    local ok = false
    if srcName and dstName and pcall(function() ev:FireServer(srcName, dstName) end) then ok = true end
    if dstName and pcall(function() ev:FireServer(dstName) end) then ok = true end
    if srcName and pcall(function() ev:FireServer(srcName) end) then ok = true end
    return ok
end

function F.teleportToPlayer(targetPlr)
    if not targetPlr then return false end
    local theirHRP = targetPlr.Character and targetPlr.Character:FindFirstChild("HumanoidRootPart")
    local myHRP = F.getHRP()
    if not myHRP or not theirHRP then return false end
    myHRP.CFrame = theirHRP.CFrame + Vector3.new(0, 1, 0)
    return true
end

function F.bringGunToPlayer()
    local gun = F.findGunDrop()
    if not gun then return false, "no gun" end
    local hrp = F.getHRP()
    if not hrp then return false, "no hrp" end

    -- Local only — never touch TeleportToPart for gun (causes type spam)
    local moved = false
    local ok = pcall(function()
        if gun:IsA("Model") then
            gun:PivotTo(hrp.CFrame)
        elseif gun:IsA("BasePart") then
            gun.CFrame = hrp.CFrame
            pcall(function()
                gun.AssemblyLinearVelocity = Vector3.zero
                gun.AssemblyAngularVelocity = Vector3.zero
            end)
            pcall(function()
                gun.Velocity = Vector3.zero
                gun.RotVelocity = Vector3.zero
            end)
        else
            local handle = gun:FindFirstChild("Handle") or gun:FindFirstChildWhichIsA("BasePart")
            if handle then
                handle.CFrame = hrp.CFrame
                pcall(function()
                    handle.AssemblyLinearVelocity = Vector3.zero
                    handle.AssemblyAngularVelocity = Vector3.zero
                end)
            end
        end
    end)
    if ok then moved = true end
    return moved, moved and "local" or "failed"
end

local ESP_COLORS = {
    MM2 = {
        Murderer = Color3.fromRGB(255, 0, 0),
        Sheriff  = Color3.fromRGB(0, 132, 255),
        Hero     = Color3.fromRGB(255, 200, 0),
        Innocent = Color3.fromRGB(56, 255, 112),
    },
    OG = Color3.fromRGB(255, 255, 255),
    Gun = Color3.fromRGB(255, 200, 0),
}

local ESP = {
    active = { MM2 = false, OG = false, NameTag = false, Self = false },
    highlights = { MM2 = {}, OG = {}, Self = nil },
    nameTags = {},
}

function F.clearHighlights(plr)
    if ESP.highlights.MM2[plr] then ESP.highlights.MM2[plr]:Destroy(); ESP.highlights.MM2[plr] = nil end
    if ESP.highlights.OG[plr] then ESP.highlights.OG[plr]:Destroy(); ESP.highlights.OG[plr] = nil end
    if ESP.nameTags[plr] then
        if ESP.nameTags[plr].bb and ESP.nameTags[plr].bb.Parent then ESP.nameTags[plr].bb:Destroy() end
        ESP.nameTags[plr] = nil
    end
end

function F.clearGunESP()
    for _, h in pairs(S.gunESP.highlights) do
        if h and h.Parent then h:Destroy() end
    end
    for _, bb in pairs(S.gunESP.billboards) do
        if bb and bb.Parent then bb:Destroy() end
    end
    S.gunESP.highlights = {}
    S.gunESP.billboards = {}
    S.gunESP.trackedGun = nil
end

function F.purgeMemoryCaches(full)
    pcall(function()
        for k in pairs(TargetVisibility) do TargetVisibility[k] = nil end
        for k in pairs(VisCache) do VisCache[k] = nil end
        if full then
            MurdererCache.plr = nil
            MurdererCache.time = 0
            for k in pairs(S.roleCache) do S.roleCache[k] = nil end
            for k in pairs(S.bagProgress) do S.bagProgress[k] = nil end
        end
        if S.farmTouchedCoins then
            for coin in pairs(S.farmTouchedCoins) do
                if not coin or not coin.Parent then S.farmTouchedCoins[coin] = nil end
            end
        end
        if S.farmBlacklist then
            for coin in pairs(S.farmBlacklist) do
                if not coin or not coin.Parent then S.farmBlacklist[coin] = nil end
            end
        end
        if ESP and ESP.highlights then
            for plr in pairs(ESP.highlights.MM2) do
                if not plr or not plr.Parent then
                    pcall(function() if ESP.highlights.MM2[plr] then ESP.highlights.MM2[plr]:Destroy() end end)
                    ESP.highlights.MM2[plr] = nil
                end
            end
            for plr in pairs(ESP.highlights.OG) do
                if not plr or not plr.Parent then
                    pcall(function() if ESP.highlights.OG[plr] then ESP.highlights.OG[plr]:Destroy() end end)
                    ESP.highlights.OG[plr] = nil
                end
            end
        end
        if ESP and ESP.nameTags then
            for plr in pairs(ESP.nameTags) do
                if not plr or not plr.Parent then
                    pcall(function()
                        if ESP.nameTags[plr] and ESP.nameTags[plr].bb then ESP.nameTags[plr].bb:Destroy() end
                    end)
                    ESP.nameTags[plr] = nil
                end
            end
        end
        if not VisualSettings.Beam and S.beamData and #S.beamData.segments > 0 then
            F.clearBeamPool(S.beamData)
        end
        if full then
            F.clearGunESP()
            if S.beamData then F.clearBeamPool(S.beamData) end
        end
    end)
end

function F.applyGunESP()
    if not VisualSettings.GunESP then
        F.clearGunESP()
        return
    end
    local gun = F.findGunDrop()
    if not gun then
        F.clearGunESP()
        return
    end
    if S.gunESP.trackedGun ~= gun then
        F.clearGunESP()
        S.gunESP.trackedGun = gun
    end
    if not S.gunESP.highlights[gun] then
        local h = Instance.new("Highlight")
        h.Name = "HH_GunESP"
        h.FillColor = ESP_COLORS.Gun
        h.FillTransparency = 0.3
        h.OutlineTransparency = 1
        h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        h.Parent = gun
        S.gunESP.highlights[gun] = h
    end
    if not S.gunESP.billboards[gun] then
        local bb = Instance.new("BillboardGui")
        bb.Name = "HH_GunTag"
        bb.Size = UDim2.new(0, 160, 0, 24)
        bb.StudsOffset = Vector3.new(0, 3, 0)
        bb.AlwaysOnTop = true
        bb.Adornee = gun
        bb.Parent = gun
        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, 0, 1, 0)
        lbl.BackgroundTransparency = 1
        lbl.Text = "Gun Dropped here!"
        lbl.TextColor3 = ESP_COLORS.Gun
        lbl.FontFace = Font.fromEnum(Enum.Font.Code)
        lbl.TextSize = 13
        lbl.TextStrokeTransparency = 1
        lbl.Parent = bb
        S.gunESP.billboards[gun] = bb
    end
end

function F.applyESP(plr)
    if plr == LocalPlayer then return end
    local char = plr.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then
        F.clearHighlights(plr)
        return
    end

    if ESP.active.MM2 then
        local role = F.getMM2Role(plr)
        local color = ESP_COLORS.MM2[role] or ESP_COLORS.MM2.Innocent
        if not ESP.highlights.MM2[plr] then
            local h = Instance.new("Highlight")
            h.Name = "HH_MM2"
            h.FillColor = color
            h.FillTransparency = 0.2
            h.OutlineTransparency = 1
            h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            h.Parent = char
            ESP.highlights.MM2[plr] = h
        else
            ESP.highlights.MM2[plr].FillColor = color
        end
    elseif ESP.highlights.MM2[plr] then
        ESP.highlights.MM2[plr]:Destroy()
        ESP.highlights.MM2[plr] = nil
    end

    if ESP.active.OG then
        if not ESP.highlights.OG[plr] then
            local h = Instance.new("Highlight")
            h.Name = "HH_OG"
            h.FillColor = ESP_COLORS.OG
            h.FillTransparency = 0.5
            h.OutlineTransparency = 1
            h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            h.Parent = char
            ESP.highlights.OG[plr] = h
        end
    elseif ESP.highlights.OG[plr] then
        ESP.highlights.OG[plr]:Destroy()
        ESP.highlights.OG[plr] = nil
    end

    if ESP.active.NameTag then
        if not ESP.nameTags[plr] then
            local hrp = char:FindFirstChild("HumanoidRootPart")
            if hrp then
                local bb = Instance.new("BillboardGui")
                bb.Name = "HH_NameTag"
                bb.Size = UDim2.new(0, 140, 0, 32)
                bb.StudsOffset = Vector3.new(0, 3.5, 0)
                bb.AlwaysOnTop = true
                bb.Adornee = hrp
                bb.Parent = hrp
                local lbl = Instance.new("TextLabel")
                lbl.Size = UDim2.new(1, 0, 1, 1)
                lbl.BackgroundTransparency = 1
                lbl.TextColor3 = Color3.new(1, 1, 1)
                lbl.FontFace = Font.fromEnum(Enum.Font.Code)
                lbl.TextSize = 13
                lbl.TextStrokeTransparency = 1
                lbl.Parent = bb
                ESP.nameTags[plr] = { bb = bb, lbl = lbl }
            end
        end
    elseif ESP.nameTags[plr] then
        ESP.nameTags[plr].bb:Destroy()
        ESP.nameTags[plr] = nil
    end
end

function F.applySelfESP()
    local char = LocalPlayer.Character
    if not VisualSettings.SelfESP or not char then
        if ESP.highlights.Self then
            pcall(function() ESP.highlights.Self:Destroy() end)
            ESP.highlights.Self = nil
        end
        return
    end
    if ESP.highlights.Self and ESP.highlights.Self.Parent == char then return end
    if ESP.highlights.Self then
        pcall(function() ESP.highlights.Self:Destroy() end)
        ESP.highlights.Self = nil
    end
    local h = Instance.new("Highlight")
    h.Name = "HH_Self"
    h.FillColor = Color3.fromRGB(0, 220, 130)
    h.FillTransparency = 0.55
    h.OutlineColor = Color3.fromRGB(0, 255, 160)
    h.OutlineTransparency = 0.2
    h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    h.Parent = char
    ESP.highlights.Self = h
end

function F.refreshAllESP()
    F.applySelfESP()
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            if not plr.Character then F.clearHighlights(plr) else F.applyESP(plr) end
        end
    end
    F.applyGunESP()
end

function F.startNameTagUpdater()
    F.dropConn("nametag")
    F.trackConn("nametag", RunService.Heartbeat:Connect(function()
        if not ESP.active.NameTag then return end
        local myHRP = F.getHRP()
        if not myHRP then return end
        for plr, data in pairs(ESP.nameTags) do
            if plr.Character and data.lbl then
                local theirHRP = plr.Character:FindFirstChild("HumanoidRootPart")
                local role = F.getMM2Role(plr)
                local label
                local color
                if role == "Murderer" then
                    label = "Murderer · " .. plr.DisplayName
                    color = ESP_COLORS.MM2.Murderer
                elseif role == "Sheriff" then
                    label = "Sheriff · " .. plr.DisplayName
                    color = ESP_COLORS.MM2.Sheriff
                elseif role == "Hero" then
                    label = "Hero · " .. plr.DisplayName
                    color = ESP_COLORS.MM2.Hero
                else
                    label = plr.DisplayName
                    color = Color3.fromRGB(255, 255, 255)
                end
                if theirHRP then
                    local dist = math.floor((myHRP.Position - theirHRP.Position).Magnitude)
                    data.lbl.Text = label .. "\n" .. dist .. "m"
                else
                    data.lbl.Text = label
                end
                data.lbl.TextColor3 = color
            end
        end
    end))
end

function F.stopNameTagUpdater()
    F.dropConn("nametag")
end

function F.getFadeEvent()
    local remotes = ReplicatedStorage:FindFirstChild("Remotes")
    if not remotes then return nil end
    local gameplay = remotes:FindFirstChild("Gameplay")
    if not gameplay then return nil end
    return gameplay:FindFirstChild("Fade")
end

function F.findGunHolder()
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            local char = plr.Character
            local bp = plr:FindFirstChildOfClass("Backpack")
            if (char and char:FindFirstChild("Gun")) or (bp and bp:FindFirstChild("Gun")) then
                return plr
            end
        end
    end
    return nil
end

function F.isSheriffDead()
    for username, info in pairs(S.roleCache) do
        if info.Role == "Sheriff" and info.Dead then
            return true, username
        end
    end
    return false, nil
end

function F.clearHeroFlags()
    for username, info in pairs(S.roleCache) do
        if info.Role == "Hero" then
            info.Role = "Innocent"
            info.IsHero = false
        end
    end
end

function F.stopHeroWatcher()
    S.heroWatcher.active = false
    if S.heroWatcher.thread then
        pcall(task.cancel, S.heroWatcher.thread)
        S.heroWatcher.thread = nil
    end
end

function F.startHeroWatcher()
    if S.heroWatcher.active then return end
    S.heroWatcher.active = true
    S.heroWatcher.thread = F.trackThread(task.spawn(function()
        while S.heroWatcher.active do
            task.wait(0.4)
            if not S.heroWatcher.active then break end
            local sheriffDead, sheriffName = F.isSheriffDead()
            if sheriffDead then
                local holder = F.findGunHolder()
                if holder then
                    local currentInfo = S.roleCache[holder.Name]
                    if currentInfo then
                        if currentInfo.Role == "Sheriff" then
                            task.wait(0.3)
                        else
                            currentInfo.Role = "Hero"
                            currentInfo.IsHero = true
                            S.heroWatcher.originalSheriffName = sheriffName
                            if holder.Character then
                                F.clearHighlights(holder)
                                F.applyESP(holder)
                            end
                            S.heroWatcher.active = false
                            break
                        end
                    else
                        S.roleCache[holder.Name] = {
                            UserId = holder.UserId,
                            Role = "Hero",
                            Dead = false,
                            IsHero = true,
                        }
                        if holder.Character then
                            F.clearHighlights(holder)
                            F.applyESP(holder)
                        end
                        S.heroWatcher.originalSheriffName = sheriffName
                        S.heroWatcher.active = false
                        break
                    end
                end
            end
        end
        S.heroWatcher.thread = nil
    end))
end

function F.onRoundBegin()
    F.clearHeroFlags()
    F.stopHeroWatcher()
    task.delay(1.5, function()
        if S.roundActive then F.startHeroWatcher() end
    end)
end

function F.onRoundEnd()
    F.stopHeroWatcher()
    S.heroWatcher.originalSheriffName = nil
    F.clearHeroFlags()
    F.clearGunESP()
    F.clearBeamPool(S.beamData)
end

function F.updateRoleCache(data)
    if type(data) ~= "table" then return end
    for username, info in pairs(data) do
        if type(info) == "table" and info.Role then
            S.roleCache[username] = {
                UserId = info.UserId,
                Role   = info.Role,
                Dead   = info.Dead or false,
                Perk   = info.Perk,
                Knife  = info.Knife,
                Gun    = info.Gun,
                XP     = info.XP,
                Killed = info.Killed or false,
            }
            if info.Role == "Sheriff" and info.Dead then
                task.defer(function()
                    if S.heroWatcher.active == false then F.startHeroWatcher() end
                end)
            end
        end
    end
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            if plr.Character then
                F.clearHighlights(plr)
                F.applyESP(plr)
            else
                F.clearHighlights(plr)
            end
        end
    end
    F.refreshBeam()
end

function F.hookFadeEvent()
    if S.fadeConn then S.fadeConn:Disconnect(); S.fadeConn = nil end
    local ev = F.getFadeEvent()
    if not ev then return end
    S.fadeConn = ev.OnClientEvent:Connect(function(...)
        S.fadeReceivedAt = tick()
        F.updateRoleCache(...)
    end)
end

F.hookFadeEvent()

F.trackThread(task.spawn(function()
    while true do
        task.wait(3)
        if not S.fadeConn or not F.getFadeEvent() then F.hookFadeEvent() end
    end
end))

for _, plr in ipairs(Players:GetPlayers()) do
    if plr ~= LocalPlayer then
        plr.CharacterAdded:Connect(function()
            task.wait(0.3); F.clearHighlights(plr); F.applyESP(plr)
        end)
        plr.CharacterRemoving:Connect(function() F.clearHighlights(plr) end)
    end
end
Players.PlayerAdded:Connect(function(plr)
    plr.CharacterAdded:Connect(function()
        task.wait(0.3); F.clearHighlights(plr); F.applyESP(plr)
    end)
end)
Players.PlayerRemoving:Connect(function(plr)
    F.clearHighlights(plr)
    S.roleCache[plr.Name] = nil
    TargetVisibility[plr] = nil
    VisCache[plr] = nil
    if S.gunESP and S.gunESP.highlights then
    end
end)

function F.applyKorblox()
    local char = LocalPlayer.Character; if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid"); if not hum then return end
    local function buildKorblox(ru)
        local existing = char:FindFirstChild("HH_KorbloxMesh")
        if existing then existing:Destroy() end
        local newPart = Instance.new("Part")
        newPart.Name = "HH_KorbloxMesh"
        newPart.Size = Vector3.new(1, 2, 1)
        newPart.Transparency = 0
        newPart.CanCollide = false
        newPart.Massless = true
        newPart.Anchored = false
        newPart.Color = Color3.new(1, 1, 1)
        newPart.CFrame = ru.CFrame
        newPart.Parent = char
        local mesh = Instance.new("SpecialMesh")
        mesh.MeshType = Enum.MeshType.FileMesh
        mesh.MeshId = "rbxassetid://902942096"
        mesh.TextureId = "rbxassetid://902843398"
        mesh.Scale = Vector3.new(1, 1, 1)
        mesh.Parent = newPart
        local weld = Instance.new("WeldConstraint")
        weld.Part0 = newPart
        weld.Part1 = ru
        weld.Parent = newPart
        S.korbloxPart = newPart
    end
    if hum.RigType == Enum.HumanoidRigType.R15 then
        local rf = char:FindFirstChild("RightFoot")
        local rl = char:FindFirstChild("RightLowerLeg")
        local ru = char:FindFirstChild("RightUpperLeg")
        if ru and rl and rf then
            rf.Transparency = 1
            rl.Transparency = 1
            ru.Transparency = 1
            buildKorblox(ru)
        end
    else
        local rightLeg = char:FindFirstChild("Right Leg")
        if rightLeg then
            for _, v in ipairs(char:GetChildren()) do
                if v:IsA("CharacterMesh") and v.BodyPart == Enum.BodyPart.RightLeg then v:Destroy() end
            end
            local mesh = rightLeg:FindFirstChildOfClass("SpecialMesh")
            if not mesh then mesh = Instance.new("SpecialMesh"); mesh.Parent = rightLeg end
            rightLeg.Color = Color3.fromRGB(64, 64, 64)
            rightLeg.Transparency = 0
            mesh.MeshType = Enum.MeshType.FileMesh
            mesh.MeshId = "rbxassetid://101851696"
            mesh.TextureId = "rbxassetid://101851254"
            mesh.Scale = Vector3.new(1, 1, 1)
        end
    end
end

function F.removeKorblox()
    local char = LocalPlayer.Character; if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid"); if not hum then return end
    if S.korbloxPart and S.korbloxPart.Parent then S.korbloxPart:Destroy() end
    S.korbloxPart = nil
    if hum.RigType == Enum.HumanoidRigType.R15 then
        local rf = char:FindFirstChild("RightFoot")
        local rl = char:FindFirstChild("RightLowerLeg")
        local ru = char:FindFirstChild("RightUpperLeg")
        if rf then rf.Transparency = 0 end
        if rl then rl.Transparency = 0 end
        if ru then
            ru.Transparency = 0
            local mesh = ru:FindFirstChild("HH_KorbloxMesh")
            if mesh then mesh:Destroy() end
        end
    else
        local rightLeg = char:FindFirstChild("Right Leg")
        if rightLeg then
            local mesh = rightLeg:FindFirstChildOfClass("SpecialMesh")
            if mesh then mesh:Destroy() end
            rightLeg.Color = Color3.fromRGB(163, 162, 165)
        end
    end
end

function F.applyAnimPack()
    local char = LocalPlayer.Character; if not char then return end
    local animate = char:FindFirstChild("Animate")
    if not animate then return end
    local function replaceFolder(folderName, newId)
        local folder = animate:FindFirstChild(folderName)
        if not folder then return end
        for _, child in ipairs(folder:GetChildren()) do
            if child:IsA("Animation") then child.AnimationId = newId end
        end
    end
    replaceFolder("idle",  CUSTOM_ANIMS.idle.id)
    replaceFolder("walk",  CUSTOM_ANIMS.walk.id)
    replaceFolder("run",   CUSTOM_ANIMS.run.id)
    replaceFolder("fall",  CUSTOM_ANIMS.fall.id)
    replaceFolder("climb", CUSTOM_ANIMS.climb.id)
    replaceFolder("jump",  CUSTOM_ANIMS.jump.id)
    animate.Disabled = true
    task.wait(0.05)
    animate.Disabled = false
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    local animator = hum:FindFirstChildOfClass("Animator")
    if not animator then return end
    local function getPriorityForId(id)
        if not id then return nil end
        if id == CUSTOM_ANIMS.idle.id  then return CUSTOM_ANIMS.idle.priority end
        if id == CUSTOM_ANIMS.walk.id  then return CUSTOM_ANIMS.walk.priority end
        if id == CUSTOM_ANIMS.run.id   then return CUSTOM_ANIMS.run.priority end
        if id == CUSTOM_ANIMS.fall.id  then return CUSTOM_ANIMS.fall.priority end
        if id == CUSTOM_ANIMS.climb.id then return CUSTOM_ANIMS.climb.priority end
        if id == CUSTOM_ANIMS.jump.id  then return CUSTOM_ANIMS.jump.priority end
        return nil
    end
    task.wait(0.5)
    for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
        local id = track.Animation and track.Animation.AnimationId
        local prio = getPriorityForId(id)
        if prio then pcall(function() track.Priority = prio end) end
    end
    if S.animPriorityConn then S.animPriorityConn:Disconnect(); S.animPriorityConn = nil end
    S.animPriorityConn = animator.AnimationPlayed:Connect(function(track)
        local id = track.Animation and track.Animation.AnimationId
        local prio = getPriorityForId(id)
        if prio then pcall(function() track.Priority = prio end) end
    end)
end

function F.getCoinContainer()
    local maps = {
        "ResearchFacility", "House2", "Mansion2", "Hotel", "MilBase", "Bank2",
        "BioLab", "Factory", "Workplace", "PoliceStation", "Office3",
        "Hospital3", "Town", "Town2", "Mansion", "House"
    }
    for _, mapName in ipairs(maps) do
        local map = workspace:FindFirstChild(mapName)
        if map then
            local c = map:FindFirstChild("CoinContainer", true)
            if c then return c end
        end
    end
    local c = workspace:FindFirstChild("CoinContainer", true)
    if c then return c end
    for _, child in ipairs(workspace:GetChildren()) do
        if child:IsA("Model") and (child.Name:find("Map") or child.Name:find("map")) then
            local c2 = child:FindFirstChild("CoinContainer", true)
            if c2 then return c2 end
        end
    end
    return nil
end

local FAST_FLAGS = {
    ["DFIntTaskSchedulerTargetFps"]            = "9999",
    ["FFlagTaskSchedulerLimitTargetFpsTo2402"] = "false",
    ["DFIntRenderThrottleMaxFps"]              = "9999",
    ["FFlagDebugDisableShadows"]               = "true",
    ["FIntRenderShadowIntensity"]              = "0",
    ["FFlagAdServiceEnabled"]                  = "false",
    ["DFIntMinimumFrameTime"]                  = "1",
    ["FFlagDisablePostFx"]                     = "true",
    ["FFlagRenderCheckThreading"]              = "true",
    ["DFIntConnectionMTimesBeforeChain"]       = "1",
    ["DFIntSchedulerWaitTime"]                 = "1",
}

function F.applyFastFlags()
    if type(setfflag) ~= "function" then return end
    for flag, val in pairs(FAST_FLAGS) do
        pcall(setfflag, flag, val)
    end
end

function F.enableUltraOptimization()
    if S.ultraOptActive then return end
    S.ultraOptActive = true
    F.applyFastFlags()

    local lighting = game:GetService("Lighting")
    S.savedLighting = { GlobalShadows = lighting.GlobalShadows, FogEnd = lighting.FogEnd }
    lighting.GlobalShadows = false
    lighting.FogEnd = 5000

    S.savedLightingEffects = {}
    for _, v in ipairs(lighting:GetChildren()) do
        if v:IsA("PostEffect") or v:IsA("Atmosphere") or v:IsA("Sky") then
            S.savedLightingEffects[v] = v.Enabled
            pcall(function() v.Enabled = false end)
        end
    end

    pcall(function()
        workspace.Terrain.WaterWaveSize = 0
        workspace.Terrain.WaterWaveSpeed = 0
        workspace.Terrain.WaterReflectance = 0
        workspace.Terrain.WaterTransparency = 1
    end)
end

function F.disableUltraOptimization()
    if not S.ultraOptActive then return end
    S.ultraOptActive = false

    if S.savedLighting then
        local lighting = game:GetService("Lighting")
        for k, v in pairs(S.savedLighting) do
            pcall(function() lighting[k] = v end)
        end
        S.savedLighting = nil
    end

    if S.savedLightingEffects then
        for obj, enabled in pairs(S.savedLightingEffects) do
            if obj and obj.Parent then
                pcall(function() obj.Enabled = enabled end)
            end
        end
        S.savedLightingEffects = nil
    end
end

function F.getHelperRefs(name)
    if name == "AntiAFK"   then return UI.afkRef,       MiscSettings,     "AntiAFK"   end
    if name == "AntiFling" then return UI.antiFlingRef, MovementSettings, "AntiFling" end
    if name == "AntiVoid"  then return UI.antiVoidRef,  MiscSettings,     "AntiVoid"  end
    if name == "Noclip"    then return UI.noclipRef,    MovementSettings, "Noclip"    end
    return nil, nil, nil
end

function F.ensureHelper(name)
    local ref, tbl, key = F.getHelperRefs(name)
    if not ref or not tbl or not key then return end
    S.savedFarmStates = S.savedFarmStates or {}
    if S.savedFarmStates[name] == nil then
        S.savedFarmStates[name] = { orig = tbl[key], forced = false }
    end
    local st = S.savedFarmStates[name]
    if not tbl[key] then
        tbl[key] = true
        st.forced = true
        if ref.SetState then
            pcall(function() ref:SetState(true) end)
        end
    end
end

function F.restoreHelper(name)
    local ref, tbl, key = F.getHelperRefs(name)
    if not ref or not tbl or not key then return end
    S.savedFarmStates = S.savedFarmStates or {}
    local st = S.savedFarmStates[name]
    if not st or not st.forced then
        S.savedFarmStates[name] = nil
        return
    end
    if tbl[key] ~= st.orig then
        tbl[key] = st.orig
        if ref.SetState then
            pcall(function() ref:SetState(st.orig) end)
        end
    end
    S.savedFarmStates[name] = nil
end

function F.ensureFarmHelpers()
    F.ensureHelper("AntiAFK")
    F.ensureHelper("AntiFling")
    F.ensureHelper("AntiVoid")
end

function F.restoreFarmHelpers()
    F.restoreHelper("AntiAFK")
    F.restoreHelper("AntiFling")
    F.restoreHelper("AntiVoid")
end

function F.ensureFarmNoclip()
    if not S.roundActive then return end
    F.ensureHelper("Noclip")
end

function F.restoreFarmNoclip()
    F.restoreHelper("Noclip")
end

function F.getAllCoins()
    local cc = F.getCoinContainer()
    if not cc then return {} end
    local coins = {}
    for _, child in ipairs(cc:GetChildren()) do
        local part
        if child:IsA("BasePart") then
            part = child
        elseif child:IsA("Model") then
            part = child.PrimaryPart or child:FindFirstChildWhichIsA("BasePart")
        end
        if part and part:IsA("BasePart") then
            table.insert(coins, part)
        end
    end
    return coins
end

function F.attachFarmGyro()
    local hrp = F.getHRP()
    if not hrp then return end
    if S.coinGyro then S.coinGyro:Destroy() end
    S.coinGyro = Instance.new("BodyGyro")
    S.coinGyro.MaxTorque = Vector3.new(1e6, 1e6, 1e6)
    S.coinGyro.P = 1e5
    S.coinGyro.D = 500
    S.coinGyro.CFrame = CFrame.new(hrp.Position)
    S.coinGyro.Parent = hrp
    S.lastGyroUpdate = tick()
end

function F.ensureFarmBodyMovers()
    local hrp = F.getHRP()
    if not hrp then return end
    local hum = F.getHumanoid()
    if hum and not hum.PlatformStand then hum.PlatformStand = true end
    if not S.farmWalkBV or not S.farmWalkBV.Parent then
        S.farmWalkBV = Instance.new("BodyVelocity")
        S.farmWalkBV.MaxForce = Vector3.new(1e5, 1e5, 1e5)
        S.farmWalkBV.P = 500
        S.farmWalkBV.Parent = hrp
    end
end

function F.stopFarmBodyMovers()
    if S.farmWalkBV then
        S.farmWalkBV.Velocity = Vector3.zero
        S.farmWalkBV:Destroy()
        S.farmWalkBV = nil
    end
    local hum = F.getHumanoid()
    if hum then hum.PlatformStand = false end
    local hrp = F.getHRP()
    if hrp and hrp.Position.Y < -50 then
        hrp.CFrame = hrp.CFrame + Vector3.new(0, 60, 0)
    end
end

function F.stopCoinCollector()
    S.coinCollecting = false
    if S.coinConnection then
        pcall(function() S.coinConnection:Disconnect() end)
        S.coinConnection = nil
    end
    F.dropConn("farm")
    if S.coinGyro then
        pcall(function() S.coinGyro:Destroy() end)
        S.coinGyro = nil
    end
    F.stopFarmBodyMovers()
    F.disableUltraOptimization()
    S.farmTargetCoin = nil
    S.farmTouchedCoins = {}
    S.farmBlacklist = {}
    S.farmLastCollectAt = 0
    S.farmStartedAt = 0
    S.farmLastFallbackAt = 0
    S.farmStuckPos = nil
    S.farmStuckAt = 0
    S.farmUnstickAttempts = 0
    S.farmLastCollectSpeedAt = 0
    S.farmTargetStartedAt = 0
    S.lastGyroUpdate = 0
    if S.coinStatusSetter then S.coinStatusSetter("Idle") end
    F.stopMiniBoxAnimation()
    local hrp = F.getHRP()
    if hrp then
        hrp.Velocity = Vector3.zero
        hrp.RotVelocity = Vector3.zero
    end
end

function F.startCoinCollector()
    if S.totalCoins >= CFG.FARM_GOAL then return end
    if not F.getCoinContainer() then return end
    if not F.getHRP() then return end

    if S.coinConnection or S.coinCollecting then
        F.stopCoinCollector()
    end

    S.coinCollecting = true
    S.farmTargetCoin = nil
    S.farmTouchedCoins = {}
    S.farmBlacklist = {}
    S.farmStartedAt = tick()
    S.farmLastCollectAt = tick()
    S.farmLastFallbackAt = tick()
    S.farmStuckPos = nil
    S.farmStuckAt = 0
    S.farmUnstickAttempts = 0
    S.farmLastCollectSpeedAt = 0
    S.farmTargetStartedAt = 0
    if S.coinStatusSetter then
        S.coinStatusSetter(F.isLocalMurderer() and "Murderer · farming..." or "Searching target...")
    end
    F.playMiniBoxAnimation()
    F.ensureFarmHelpers()
    F.ensureFarmNoclip()
    if FarmSettings.UltraOpt then F.enableUltraOptimization() end
    F.attachFarmGyro()
    F.ensureFarmBodyMovers()

    S.coinConnection = F.trackConn("farm", RunService.Heartbeat:Connect(function()
        if not S.coinCollecting then return end
        if not S.roundActive then F.stopCoinCollector() return end
        if S.totalCoins >= CFG.FARM_GOAL then
            if S.coinStatusSetter then S.coinStatusSetter("Goal reached") end
            F.stopCoinCollector()
            if F.isLocalMurderer() then
                if not S.killAllRunning and tick() - S.roundStartedAt >= CFG.AUTO_KILL_COOLDOWN then
                    S.killAllRunning = true
                    if S.coinStatusSetter then S.coinStatusSetter("Murderer · killing...") end
                    F.notify("Goal reached · killing everyone", 2)
                    task.spawn(function()
                        local startTime = tick()
                        while S.killAllRunning and S.roundActive and tick() - startTime < 6 do
                            F.serverKillAllTick()
                            task.wait(0.03)
                        end
                        S.killAllRunning = false
                    end)
                end
            elseif not S.rerolling then
                if not F.isLocalSheriffOrHero() then
                    S.rerolling = true
                    task.delay(0.5, function()
                        local hum = F.getHumanoid()
                        if hum and hum.Health > 0 then
                            hum.Health = 0
                        end
                        task.delay(3, function() S.rerolling = false end)
                    end)
                end
            end
            return
        end

        local hrp = F.getHRP()
        if not hrp then return end

        local now = tick()
        local myPos = hrp.Position
        local coins = F.getAllCoins()

        if S.coinGyro and S.coinGyro.Parent then
            if now - S.lastGyroUpdate > 0.15 then
                S.coinGyro.CFrame = CFrame.new(myPos)
                S.lastGyroUpdate = now
            end
        elseif not S.coinGyro then
            F.attachFarmGyro()
        end

        if not S.farmWalkBV or not S.farmWalkBV.Parent then
            F.ensureFarmBodyMovers()
            if not S.farmWalkBV then return end
        end

        for _, coin in ipairs(coins) do
            if coin and coin.Parent then
                if (coin.Position - myPos).Magnitude <= CFG.FARM_TOUCH_RADIUS then
                    local lastTouch = S.farmTouchedCoins[coin]
                    if not lastTouch or now - lastTouch > CFG.FARM_TOUCH_COOLDOWN then
                        S.farmTouchedCoins[coin] = now
                        task.spawn(function()
                            pcall(firetouchinterest, hrp, coin, 0)
                            task.wait(0.02)
                            if coin and coin.Parent then
                                pcall(firetouchinterest, hrp, coin, 1)
                            end
                        end)
                    end
                end
            end
        end
        local touchCount = 0
        for coin, t in pairs(S.farmTouchedCoins) do
            if now - t > 5 or not coin or not coin.Parent then
                S.farmTouchedCoins[coin] = nil
            else
                touchCount = touchCount + 1
            end
        end
        if touchCount > 40 then
            S.farmTouchedCoins = {}
        end
        local blCount = 0
        for coin, t in pairs(S.farmBlacklist) do
            if now - t > CFG.FARM_BLACKLIST_TIME + 2 or not coin or not coin.Parent then
                S.farmBlacklist[coin] = nil
            else
                blCount = blCount + 1
            end
        end
        if blCount > 30 then
            S.farmBlacklist = {}
        end

        local localIsMurderer = F.isLocalMurderer()
        local murderer = F.getMurdererCached()
        local mHRP = (not localIsMurderer) and murderer and murderer.Character and murderer.Character:FindFirstChild("HumanoidRootPart")
        local distToMurderer = mHRP and (myPos - mHRP.Position).Magnitude or math.huge

        local antiFocusActive = (now - S.fadeReceivedAt) < CFG.ANTI_FOCUS_DURATION
        local effectiveDanger = antiFocusActive and CFG.ANTI_FOCUS_RADIUS or CFG.FARM_DANGER_DIST
        if mHRP and distToMurderer < effectiveDanger then
            local awayDir = Vector3.new(myPos.X - mHRP.Position.X, 0, myPos.Z - mHRP.Position.Z)
            if awayDir.Magnitude < 0.1 then awayDir = Vector3.new(1, 0, 0) end
            awayDir = awayDir.Unit
            local speedMul = antiFocusActive and 2.5 or 2
            S.farmWalkBV.Velocity = awayDir * F.getFarmSpeed() * speedMul + Vector3.new(0, 4, 0)
            if S.coinStatusSetter then
                S.coinStatusSetter(antiFocusActive and "ANTI-FOCUS · evading" or "DANGER · evading")
            end
            return
        end

        if S.farmTargetCoin and (now - S.farmTargetStartedAt) > CFG.FARM_TARGET_TIMEOUT then
            F.blacklistCoin(S.farmTargetCoin)
            S.farmTargetCoin = nil
            S.farmTargetStartedAt = 0
            S.farmUnstickAttempts = 0
            if S.coinStatusSetter then S.coinStatusSetter("Target timeout · new route") end
        end

        if not S.farmTargetCoin or not S.farmTargetCoin.Parent or not F.isCoinValid(S.farmTargetCoin) then
            S.farmTargetCoin = nil
            local candidates = {}
            for _, coin in ipairs(coins) do
                if F.isCoinValid(coin) and not F.isCoinBlacklisted(coin) then
                    table.insert(candidates, { coin = coin, dist = (coin.Position - myPos).Magnitude })
                end
            end
            table.sort(candidates, function(a, b) return a.dist < b.dist end)
            local bestCoin = candidates[1] and candidates[1].coin or nil
            if not bestCoin then
                local bestDist = math.huge
                for _, coin in ipairs(coins) do
                    if F.isCoinValid(coin) then
                        local d = (coin.Position - myPos).Magnitude
                        if d < bestDist then
                            bestDist = d
                            bestCoin = coin
                        end
                    end
                end
            elseif candidates[2] and candidates[1].dist < 4 and candidates[2].dist < 18 then
                bestCoin = candidates[2].coin
            end
            S.farmTargetCoin = bestCoin
            S.farmTargetStartedAt = tick()
            S.farmStuckPos = nil
            S.farmStuckAt = 0
            S.farmUnstickAttempts = 0
        end

        local target = S.farmTargetCoin
        if not target then
            S.farmWalkBV.Velocity = Vector3.zero
            if S.coinStatusSetter then S.coinStatusSetter("No valid coins · waiting") end
            return
        end

        local distToTarget = (target.Position - myPos).Magnitude
        local targetPos = target.Position + Vector3.new(0, CFG.FARM_GROUND_OFFSET, 0)
        local delta = targetPos - myPos
        local horiz = Vector3.new(delta.X, 0, delta.Z)
        local hDist = horiz.Magnitude

        if distToTarget < CFG.FARM_ARRIVE_DIST then
            S.farmWalkBV.Velocity = Vector3.new(delta.X, delta.Y, delta.Z) * 4
            S.farmStuckPos = myPos
            S.farmStuckAt = now
        else
            local baseSpeed = F.getFarmSpeed()
            local justCollected = (now - S.farmLastCollectSpeedAt) < CFG.FARM_COLLECT_SPEED_RESET_TIME
            if not justCollected and distToTarget < CFG.FARM_NEAR_RADIUS then
                baseSpeed = baseSpeed * F.getNearBoost()
            end

            if hDist > 0.5 then
                local speed = math.min(baseSpeed, math.max(hDist * 4, baseSpeed * 0.75))
                S.farmWalkBV.Velocity = horiz.Unit * speed + Vector3.new(0, math.clamp(delta.Y * 2, -8, 8), 0)
            else
                S.farmWalkBV.Velocity = Vector3.new(0, math.clamp(delta.Y * 2, -8, 8), 0)
            end
        end

        if distToTarget < CFG.FARM_TOUCH_RADIUS then
            S.farmStuckPos = myPos
            S.farmStuckAt = now
        elseif not S.farmStuckPos then
            S.farmStuckPos = myPos
            S.farmStuckAt = now
        elseif (myPos - S.farmStuckPos).Magnitude > CFG.FARM_STUCK_DIST then
            S.farmStuckPos = myPos
            S.farmStuckAt = now
            S.farmUnstickAttempts = 0
        elseif now - S.farmStuckAt > CFG.FARM_STUCK_TIME then
            S.farmUnstickAttempts = (S.farmUnstickAttempts or 0) + 1
            local angle = math.rad((S.farmUnstickAttempts * 120) % 360)
            local side = Vector3.new(math.cos(angle), 0, math.sin(angle))
            if S.farmWalkBV then
                S.farmWalkBV.Velocity = side * F.getFarmSpeed() * 1.15 + Vector3.new(0, 6, 0)
            end
            S.farmStuckPos = myPos
            S.farmStuckAt = now
            if S.farmUnstickAttempts >= CFG.FARM_UNSTICK_MAX then
                F.blacklistCoin(S.farmTargetCoin)
                S.farmTargetCoin = nil
                S.farmUnstickAttempts = 0
                S.farmTargetStartedAt = 0
                if S.coinStatusSetter then S.coinStatusSetter("Stuck · next coin") end
            else
                if S.coinStatusSetter then S.coinStatusSetter("Unsticking...") end
            end
        end

        local timeSinceCollect = now - math.max(S.farmStartedAt, S.lastCollectTime)
        if timeSinceCollect > CFG.FARM_FALLBACK_TIMEOUT
            and now - S.farmLastFallbackAt > CFG.FARM_FALLBACK_COOLDOWN
            and (localIsMurderer or not mHRP or distToMurderer > 30) then
            S.farmLastFallbackAt = now
            local tpCoin = nil
            local bestDist = math.huge

            for _, c in ipairs(coins) do
                if F.isCoinValid(c) and not F.isCoinBlacklisted(c) then
                    if localIsMurderer or not mHRP or (c.Position - mHRP.Position).Magnitude > 30 then
                        local d = (c.Position - hrp.Position).Magnitude
                        if d > 12 and d < bestDist then
                            bestDist = d
                            tpCoin = c
                        end
                    end
                end
            end

            if tpCoin and bestDist > 35 then
                S.farmTargetCoin = tpCoin
                S.farmTargetStartedAt = tick()
                F.fireTeleportToPart(hrp, tpCoin)
                S.farmStuckPos = nil
                S.farmStuckAt = 0
                if S.coinStatusSetter then
                    S.coinStatusSetter("Fallback TP")
                end
            end
        end

        if S.coinStatusSetter then
            local prefix = localIsMurderer and "Murderer · " or ""
            S.coinStatusSetter(prefix .. "Moving to target · " .. #coins .. " coins")
        end
    end))
end

function F.shouldWaitForCoins()
    if not FarmSettings.AutoFarm then return false end
    if not S.roundActive then return false end
    if S.totalCoins >= CFG.FARM_GOAL then return false end
    return true
end

function F.goToSafeZone()
    local hrp = F.getHRP()
    if not hrp then return false end
    pcall(function()
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.AssemblyAngularVelocity = Vector3.zero
        hrp.CFrame = CFG.SAFE_ZONE_CF
    end)
    return true
end

function F.getFlingTargetByName(name)
    if not name then return nil end
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and (plr.Name == name or plr.DisplayName == name) then
            return plr
        end
    end
    return nil
end

function F.yarhmFling(targetPlr)
    if not targetPlr or not targetPlr.Character then return false, "no target character" end
    if targetPlr == LocalPlayer then return false, "cannot fling self" end

    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local root = hum and hum.RootPart
    if not (char and hum and root) then return false, "no local character" end

    local tChar = targetPlr.Character
    local tHum = tChar:FindFirstChildOfClass("Humanoid")
    local tRoot = tHum and tHum.RootPart
    local tHead = tChar:FindFirstChild("Head")
    local tAccessory = tChar:FindFirstChildOfClass("Accessory")
    local tHandle = tAccessory and tAccessory:FindFirstChild("Handle")

    if not tChar:FindFirstChildWhichIsA("BasePart") then return false, "target has no parts" end

    local oldFPDH = workspace.FallenPartsDestroyHeight
    local oldPos = root.CFrame
    workspace.FallenPartsDestroyHeight = 0/0

    local oldCamSubject = workspace.CurrentCamera.CameraSubject
    if tHead then
        workspace.CurrentCamera.CameraSubject = tHead
    elseif tHandle then
        workspace.CurrentCamera.CameraSubject = tHandle
    elseif tHum then
        workspace.CurrentCamera.CameraSubject = tHum
    end

    local function FPos(basePart, posOffset, angOffset)
        local newCF = CFrame.new(basePart.Position) * posOffset * angOffset
        root.CFrame = newCF
        pcall(function() char:PivotTo(newCF) end)
        root.Velocity = Vector3.new(9e7, 9e8, 9e7)
        root.RotVelocity = Vector3.new(9e8, 9e8, 9e8)
    end

    local function SFBasePart(basePart)
        local deadline = tick() + 2
        local angle = 0
        repeat
            if not (root and tHum) then break end
            if basePart.Velocity.Magnitude < 50 then
                angle = angle + 100
                FPos(basePart, CFrame.new(0, 1.5, 0) + tHum.MoveDirection * basePart.Velocity.Magnitude / 1.25, CFrame.Angles(math.rad(angle), 0, 0))
                task.wait()
                FPos(basePart, CFrame.new(0, -1.5, 0) + tHum.MoveDirection * basePart.Velocity.Magnitude / 1.25, CFrame.Angles(math.rad(angle), 0, 0))
                task.wait()
                FPos(basePart, CFrame.new(2.25, 1.5, -2.25) + tHum.MoveDirection * basePart.Velocity.Magnitude / 1.25, CFrame.Angles(math.rad(angle), 0, 0))
                task.wait()
                FPos(basePart, CFrame.new(-2.25, -1.5, 2.25) + tHum.MoveDirection * basePart.Velocity.Magnitude / 1.25, CFrame.Angles(math.rad(angle), 0, 0))
                task.wait()
                FPos(basePart, CFrame.new(0, 1.5, 0) + tHum.MoveDirection, CFrame.Angles(math.rad(angle), 0, 0))
                task.wait()
                FPos(basePart, CFrame.new(0, -1.5, 0) + tHum.MoveDirection, CFrame.Angles(math.rad(angle), 0, 0))
                task.wait()
            else
                FPos(basePart, CFrame.new(0, 1.5, tHum.WalkSpeed), CFrame.Angles(math.rad(90), 0, 0))
                task.wait()
                FPos(basePart, CFrame.new(0, -1.5, -tHum.WalkSpeed), CFrame.Angles(0, 0, 0))
                task.wait()
                FPos(basePart, CFrame.new(0, 1.5, tHum.WalkSpeed), CFrame.Angles(math.rad(90), 0, 0))
                task.wait()
                FPos(basePart, CFrame.new(0, 1.5, tRoot.Velocity.Magnitude / 1.25), CFrame.Angles(math.rad(90), 0, 0))
                task.wait()
                FPos(basePart, CFrame.new(0, -1.5, -tRoot.Velocity.Magnitude / 1.25), CFrame.Angles(0, 0, 0))
                task.wait()
                FPos(basePart, CFrame.new(0, 1.5, tRoot.Velocity.Magnitude / 1.25), CFrame.Angles(math.rad(90), 0, 0))
                task.wait()
                FPos(basePart, CFrame.new(0, -1.5, 0), CFrame.Angles(math.rad(90), 0, 0))
                task.wait()
                FPos(basePart, CFrame.new(0, -1.5, 0), CFrame.Angles(0, 0, 0))
                task.wait()
                FPos(basePart, CFrame.new(0, -1.5, 0), CFrame.Angles(math.rad(-90), 0, 0))
                task.wait()
                FPos(basePart, CFrame.new(0, -1.5, 0), CFrame.Angles(0, 0, 0))
                task.wait()
            end
        until basePart.Velocity.Magnitude > 500
            or basePart.Parent ~= tChar
            or targetPlr.Parent ~= Players
            or targetPlr.Character ~= tChar
            or tHum.Sit
            or hum.Health <= 0
            or tick() > deadline
    end

    local bv = Instance.new("BodyVelocity")
    bv.Parent = root
    bv.Velocity = Vector3.new(9e8, 9e8, 9e8)
    bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)

    hum:SetStateEnabled(Enum.HumanoidStateType.Seated, false)

    local baseToUse
    if tRoot and tHead then
        if (tRoot.CFrame.Position - tHead.CFrame.Position).Magnitude > 5 then
            baseToUse = tHead
        else
            baseToUse = tRoot
        end
    elseif tRoot then
        baseToUse = tRoot
    elseif tHead then
        baseToUse = tHead
    elseif tHandle then
        baseToUse = tHandle
    end

    local success = false
    if baseToUse then
        SFBasePart(baseToUse)
        success = true
    end

    bv:Destroy()
    hum:SetStateEnabled(Enum.HumanoidStateType.Seated, true)
    workspace.CurrentCamera.CameraSubject = oldCamSubject

    local recoverStart = tick()
    repeat
        local h = F.getHRP()
        if h then
            h.CFrame = oldPos * CFrame.new(0, 0.5, 0)
            h.Velocity = Vector3.zero
            h.RotVelocity = Vector3.zero
        end
        if hum then pcall(function() hum:ChangeState(Enum.HumanoidStateType.GettingUp) end) end
        task.wait()
    until not F.getHRP() or (F.getHRP().Position - oldPos.Position).Magnitude < 25 or tick() > recoverStart + 3

    workspace.FallenPartsDestroyHeight = oldFPDH

    return success
end

function F.startFlingTarget(targetPlr)
    if not targetPlr then F.notify("No target selected") return end
    if targetPlr == LocalPlayer then F.notify("Cannot fling yourself") return end
    if S.flingTargetRunning then return end
    if not F.getHRP() then F.notify("No character") return end

    S.flingTargetRunning = true
    F.notify("Flinging " .. targetPlr.DisplayName)

    S.flingTargetThread = task.spawn(function()
        local ok = F.yarhmFling(targetPlr)
        S.flingTargetRunning = false
        S.flingTargetThread = nil
        if ok then
            F.notify(targetPlr.DisplayName .. " FLINGED!")
        else
            F.notify(targetPlr.DisplayName .. " not flinged")
        end
    end)
end

function F.attachFlyBodyMovers()
    local hrp = F.getHRP(); local hum = F.getHumanoid()
    if not hrp or not hum then return end
    hum.PlatformStand = true
    if S.flyBV then S.flyBV:Destroy() end
    if S.flyBG then S.flyBG:Destroy() end
    S.flyBV = Instance.new("BodyVelocity")
    S.flyBV.Velocity = Vector3.zero
    S.flyBV.MaxForce = Vector3.new(1e5, 1e5, 1e5)
    S.flyBV.Parent = hrp
    S.flyBG = Instance.new("BodyGyro")
    S.flyBG.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
    S.flyBG.P = 1e4
    S.flyBG.CFrame = hrp.CFrame
    S.flyBG.Parent = hrp
end

function F.detachFlyBodyMovers()
    if S.flyBV then S.flyBV:Destroy(); S.flyBV = nil end
    if S.flyBG then S.flyBG:Destroy(); S.flyBG = nil end
    local hum = F.getHumanoid()
    if hum then hum.PlatformStand = false end
end

function F.getFlyInput()
    local mv = Vector3.zero
    local cam = workspace.CurrentCamera
    if isMobile then
        local hum = F.getHumanoid()
        if hum then
            local md = hum.MoveDirection
            if md.Magnitude > 0.1 then mv = md * Vector3.new(1, 0, 1) end
        end
        if S.mobileFlyDragging and S.mobileFlyVec.Magnitude > 0.1 then
            mv = S.mobileFlyVec
        end
        return mv
    end
    local cf = cam.CFrame
    if UserInputService:IsKeyDown(Enum.KeyCode.W) then mv = mv + cf.LookVector end
    if UserInputService:IsKeyDown(Enum.KeyCode.S) then mv = mv - cf.LookVector end
    if UserInputService:IsKeyDown(Enum.KeyCode.A) then mv = mv - cf.RightVector end
    if UserInputService:IsKeyDown(Enum.KeyCode.D) then mv = mv + cf.RightVector end
    if UserInputService:IsKeyDown(Enum.KeyCode.Space) then mv = mv + Vector3.yAxis end
    if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then mv = mv - Vector3.yAxis end
    if mv.Magnitude < 0.01 then
        local hum2 = F.getHumanoid()
        if hum2 then
            local md = hum2.MoveDirection
            if md.Magnitude > 0.1 then mv = md * Vector3.new(1, 0, 1) end
        end
    end
    return mv
end

function F.startFly()
    F.dropConn("fly")
    F.attachFlyBodyMovers()
    F.trackConn("fly", RunService.Heartbeat:Connect(function()
        if not MovementSettings.Fly then return end
        local h = F.getHRP()
        if not h then return end
        if not S.flyBV or not S.flyBV.Parent then F.attachFlyBodyMovers() end
        if not S.flyBV or not S.flyBG then return end
        local mv = F.getFlyInput()
        S.flyBV.Velocity = mv.Magnitude > 0 and mv.Unit * MovementSettings.FlySpeed or Vector3.zero
        S.flyBG.CFrame = workspace.CurrentCamera.CFrame
    end))
end

function F.stopFly()
    F.dropConn("fly")
    F.detachFlyBodyMovers()
end

function F.startFOVCircle()
    F.dropConn("fov")
    if not S.fovGui then
        S.fovGui = Instance.new("ScreenGui")
        S.fovGui.Name = "HH_FOV"
        S.fovGui.ResetOnSpawn = false
        S.fovGui.IgnoreGuiInset = true
        pcall(function() S.fovGui.Parent = game:GetService("CoreGui") end)
        if not S.fovGui.Parent then S.fovGui.Parent = LocalPlayer:WaitForChild("PlayerGui") end
        F.trackGui(S.fovGui)
        S.fovFrame = Instance.new("Frame")
        S.fovFrame.Name = "FOVCircle"
        S.fovFrame.BackgroundTransparency = 1
        S.fovFrame.AnchorPoint = Vector2.new(0.5, 0.5)
        S.fovFrame.Size = UDim2.new(0, 200, 0, 200)
        S.fovFrame.Parent = S.fovGui
        local stroke = Instance.new("UIStroke")
        stroke.Name = "CircleStroke"
        stroke.Thickness = 2
        stroke.Color = Color3.fromRGB(255, 255, 255)
        stroke.Transparency = 0.3
        stroke.Parent = S.fovFrame
        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(1, 0)
        corner.Parent = S.fovFrame
    end
    S.fovGui.Enabled = true
    F.trackConn("fov", RunService.RenderStepped:Connect(function()
        if not AimbotSettings.FOVCircle then return end
        if not S.fovFrame then return end
        local radius = AimbotSettings.FOVRadius
        S.fovFrame.Size = UDim2.new(0, radius * 2, 0, radius * 2)
        if isMobile then
            local inset = game:GetService("GuiService"):GetGuiInset()
            local vp = workspace.CurrentCamera.ViewportSize
            local cx = vp.X / 2
            local cy = (vp.Y / 2) + (inset.Y / 2)
            S.fovFrame.Position = UDim2.new(0, cx, 0, cy)
        else
            S.fovFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
        end
    end))
end

function F.stopFOVCircle()
    F.dropConn("fov")
    if S.fovGui then S.fovGui.Enabled = false end
end

function F.startMobileFlyDrag()
    if not isMobile then return end
    local dragActive = false
    local dragStart = nil
    UserInputService.TouchStarted:Connect(function(input, gp)
        if gp then return end
        if not MovementSettings.Fly then return end
        dragActive = true
        dragStart = input.Position
        S.mobileFlyDragging = true
    end)
    UserInputService.TouchMoved:Connect(function(input, gp)
        if gp then return end
        if not dragActive then return end
        if not MovementSettings.Fly then return end
        local delta = input.Position - dragStart
        local cam = workspace.CurrentCamera
        local fwd = cam.CFrame.LookVector * (-delta.Y * 0.05)
        local right = cam.CFrame.RightVector * (delta.X * 0.05)
        S.mobileFlyVec = fwd + right
    end)
    UserInputService.TouchEnded:Connect(function()
        dragActive = false
        S.mobileFlyDragging = false
        S.mobileFlyVec = Vector3.zero
    end)
end

window = nil
do
    local ok, err = pcall(function()
        window = API:CreateWindow("Happy Hub", "MM2 · Keyless · by replicatedman")
    end)
    if not ok or not window then
        warn("[HappyHub] CreateWindow failed: " .. tostring(err))
        return
    end
end

function F.buildUI()
homeTab      = window:CreateTab("Home", ICONS.Home)
playersTab   = window:CreateTab("Players", ICONS.Plr)
espTab       = window:CreateTab("Visuals", ICONS.Vis)
movementTab  = window:CreateTab("Movement", ICONS.Mov)
aimbotTab    = window:CreateTab("Combat", ICONS.Aim)
avatarTab    = window:CreateTab("Avatar", ICONS.Avt)
farmTab      = window:CreateTab("Farm", ICONS.Farm)
miscTab      = window:CreateTab("Misc", ICONS.Misc)

window:CreateImageCard(homeTab, {
    Image = "rbxthumb://type=Asset&id=" .. game.PlaceId .. "&w=420&h=420",
    Title = "Murder mistery 2",
    Subtitle = "by Nikilis",
    Description = "Murder Mistery · replicatedman · v11.7 API · Open Source proyect",
    Height = 150,
    ImageWidth = 130,
    OnClick = function()
        API:Notify("Actual game", 2)
    end,
})

window:CreateLabel(homeTab, "Music")
UI.musicTrackDropdown = window:CreateDropdown(homeTab, "Track", {
    "Companion",
    "Her Boyfriend",
    "I Stalk Ur Socials",
    "EYUHH!",
    "Low Cortisol",
}, "Companion", function(v)
    MiscSettings.SelectedMusic = v
    if MiscSettings.MusicCompanion then
        F.playMusic()
    end
end)

UI.musicToggleRef = window:CreateToggle(homeTab, "Play Music", false, function(v)
    MiscSettings.MusicCompanion = v
    if v then
        F.playMusic()
    else
        F.stopMusic()
        F.notify("Music stopped")
    end
end)
F.registerControl(MiscSettings, "MusicCompanion", UI.musicToggleRef)

window:CreateLabel(homeTab, "Creators")
window:CreateParagraph(homeTab, "@replicatedman · Developer · Hub Creator")
window:CreateParagraph(homeTab, "@odecode · Hexagonal Client · Farm Engine")

window:CreateLabel(homeTab, "Features")
window:CreateParagraph(homeTab, "Players · ESP · Movement · Aimbot · Avatar · Farm · Misc · Configs")

window:CreateLabel(playersTab, "Teleport")
UI.tpAllToggleRef = window:CreateToggle(playersTab, "TP All", false, function(v)
    MovementSettings.TPAll = v
    if v then
        S.tpAllRunning = true
        S.tpAllTask = task.spawn(function()
            while S.tpAllRunning do
                for _, plr in ipairs(Players:GetPlayers()) do
                    if not S.tpAllRunning then break end
                    if plr ~= LocalPlayer then
                        F.teleportToPlayer(plr)
                        task.wait(0.1)
                    end
                end
                task.wait(0.1)
            end
        end)
    else
        S.tpAllRunning = false
        if S.tpAllTask then task.cancel(S.tpAllTask); S.tpAllTask = nil end
    end
end)
F.registerControl(MovementSettings, "TPAll", UI.tpAllToggleRef)

window:CreateLabel(playersTab, "Role Teleport")
_G.__HH_TpTarget = "Murder"
window:CreateDropdown(playersTab, "Target", { "Murder", "Sheriff", "Hero" }, "Murder", function(v)
    _G.__HH_TpTarget = v
end)

window:CreateButton(playersTab, "Teleport", function()
    local target = _G.__HH_TpTarget
    local plr
    if target == "Sheriff" then plr = F.getSheriff()
    elseif target == "Hero" then plr = F.getHero()
    else plr = F.getMurderer() end
    if F.teleportToPlayer(plr) then
        F.notify("Teleported to " .. target)
    else
        F.notify("No " .. target .. " found")
    end
end)

window:CreateLabel(playersTab, "Fling / Spectate")
_G.__HH_FlingTarget = "Murderer"

flingDropdownRef = window:CreateDropdown(
    playersTab,
    "Fling Target",
    { "Murderer", "Sheriff", "All Players" },
    "Murderer",
    function(v)
        if type(v) == "string" and v ~= "" then
            _G.__HH_FlingTarget = v
        end
    end,
    "Murderer, Sheriff, or every other player"
)

function F.resolveSelectedPlayer()
    local sel = _G.__HH_FlingTarget
    if flingDropdownRef and type(flingDropdownRef.GetValue) == "function" then
        local ok, v = pcall(function() return flingDropdownRef:GetValue() end)
        if ok and type(v) == "string" and v ~= "" then sel = v end
    end
    if type(sel) ~= "string" or sel == "" then sel = "Murderer" end
    _G.__HH_FlingTarget = sel
    if sel == "Murderer" or sel == "Murder" then return F.getMurderer() end
    if sel == "Sheriff" then return F.getSheriff() end
    if sel == "All Players" then return nil end
    return F.getFlingTargetByName(sel)
end

function F.resolveFlingTargets()
    local sel = _G.__HH_FlingTarget
    if flingDropdownRef and type(flingDropdownRef.GetValue) == "function" then
        local ok, v = pcall(function() return flingDropdownRef:GetValue() end)
        if ok and type(v) == "string" and v ~= "" then sel = v end
    end
    if type(sel) ~= "string" or sel == "" then sel = "Murderer" end
    _G.__HH_FlingTarget = sel
    if sel == "All Players" then
        local list = {}
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer then list[#list + 1] = plr end
        end
        return list
    end
    local one = F.resolveSelectedPlayer()
    if one then return { one } end
    return {}
end

window:CreateButton(playersTab, "Fling", function()
    local targets = F.resolveFlingTargets()
    if #targets == 0 then F.notify("Target not found") return end
    for _, plr in ipairs(targets) do
        F.startFlingTarget(plr)
        if #targets > 1 then task.wait(0.35) end
    end
end, "Fling target")

window:CreateButton(playersTab, "Spectate", function()
    local plr = F.resolveSelectedPlayer()
    if not plr then F.notify("Target not found") return end
    F.spectatePlayer(plr)
    F.notify("Spectating " .. plr.DisplayName, 2)
end, "Spectate target")

window:CreateButton(playersTab, "Stop", function()
    F.stopSpectating()
    S.flingTargetRunning = false
    if S.flingTargetThread then
        pcall(task.cancel, S.flingTargetThread)
        S.flingTargetThread = nil
    end
    F.notify("Stopped", 1.5)
end)

window:CreateLabel(playersTab, "Server")
window:CreateButton(playersTab, "Rejoin", function()
    pcall(function()
        game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
    end)
end)
window:CreateButton(playersTab, "Server Hop", function()
    pcall(function()
        local data = game:GetService("HttpService"):JSONDecode(
            game:HttpGet("https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100")
        )
        if data and data.data then
            for _, s in ipairs(data.data) do
                if s.id ~= game.JobId and s.playing < s.maxPlayers then
                    game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, s.id, LocalPlayer)
                    return
                end
            end
        end
    end)
end)

window:CreateLabel(espTab, "ESP")
UI.mm2ESPToggleRef = window:CreateToggle(espTab, "Roles", false, function(v)
    ESP.active.MM2 = v
    VisualSettings.MM2ESP = v
    F.refreshAllESP()
    if v then
        if not ConnectionRegistry["rolesesp"] then
            local lastEspTick = 0
            F.trackConn("rolesesp", RunService.Heartbeat:Connect(function()
                local now = tick()
                if now - lastEspTick < 0.4 then return end
                lastEspTick = now
                if ESP.active.MM2 or VisualSettings.GunESP then
                    if ESP.active.MM2 then F.refreshAllESP() end
                    if VisualSettings.GunESP then F.applyGunESP() end
                end
            end))
        end
    else
        F.dropConn("rolesesp")
    end
end)
F.registerControl(VisualSettings, "MM2ESP", UI.mm2ESPToggleRef)

UI.ogESPToggleRef = window:CreateToggle(espTab, "Neutral", false, function(v)
    ESP.active.OG = v
    VisualSettings.OGESP = v
    F.refreshAllESP()
end)
F.registerControl(VisualSettings, "OGESP", UI.ogESPToggleRef)

UI.selfESPToggleRef = window:CreateToggle(espTab, "Self", false, function(v)
    VisualSettings.SelfESP = v
    ESP.active.Self = v
    F.applySelfESP()
end, "Highlight yourself")
F.registerControl(VisualSettings, "SelfESP", UI.selfESPToggleRef)

window:CreateLabel(espTab, "Additional")
UI.nameTagToggleRef = window:CreateToggle(espTab, "Nametag", false, function(v)
    ESP.active.NameTag = v
    VisualSettings.NameTags = v
    F.refreshAllESP()
    if v then F.startNameTagUpdater() else F.stopNameTagUpdater() end
end)
F.registerControl(VisualSettings, "NameTags", UI.nameTagToggleRef)

UI.gunESPToggleRef = window:CreateToggle(espTab, "Gun", false, function(v)
    VisualSettings.GunESP = v
    F.applyGunESP()
    if v then
        if not ConnectionRegistry["gunesp"] then
            local lastGunEsp = 0
            F.trackConn("gunesp", RunService.Heartbeat:Connect(function()
                local now = tick()
                if now - lastGunEsp < 0.5 then return end
                lastGunEsp = now
                if VisualSettings.GunESP then F.applyGunESP() end
            end))
        end
    else
        F.dropConn("gunesp")
        F.clearGunESP()
    end
end)
F.registerControl(VisualSettings, "GunESP", UI.gunESPToggleRef)

window:CreateLabel(espTab, "Beam")
UI.beamToggleRef = window:CreateToggle(espTab, "Beam", false, function(v)
    VisualSettings.Beam = v
    if v then F.ensureBeamConn() end
    F.stopBeamIfIdle()
end)
F.registerControl(VisualSettings, "Beam", UI.beamToggleRef)

window:CreateLabel(espTab, "Spectate")
window:CreateParagraph(espTab, "Players tab → select target → Spectate / Stop")

window:CreateLabel(movementTab, "Fly")
UI.flyToggleRef = window:CreateToggle(movementTab, "Fly", false, function(v)
    MovementSettings.Fly = v
    if v then F.startFly() else F.stopFly() end
end)
F.registerControl(MovementSettings, "Fly", UI.flyToggleRef)

UI.flySpeedRef = window:CreateSlider(movementTab, "Fly Speed", 5, 200, 40, function(v) MovementSettings.FlySpeed = v end)
F.registerControl(MovementSettings, "FlySpeed", UI.flySpeedRef)

window:CreateLabel(movementTab, "Speed")
UI.walkSpeedRef = window:CreateSlider(movementTab, "Walk Speed", 4, 150, 16, function(v)
    MovementSettings.WalkSpeed = v
    local hum = F.getHumanoid()
    if hum then hum.WalkSpeed = v end
end)
F.registerControl(MovementSettings, "WalkSpeed", UI.walkSpeedRef)

UI.jumpPowerRef = window:CreateSlider(movementTab, "Jump Power", 10, 200, 50, function(v)
    MovementSettings.JumpPower = v
    local hum = F.getHumanoid()
    if hum then hum.JumpPower = v; hum.UseJumpPower = true end
end)
F.registerControl(MovementSettings, "JumpPower", UI.jumpPowerRef)

window:CreateLabel(movementTab, "Modifications")
UI.noclipRef = window:CreateToggle(movementTab, "Noclip", false, function(v)
    MovementSettings.Noclip = v
    if v then
        F.trackConn("noclip", RunService.Stepped:Connect(function()
            local c = LocalPlayer.Character
            if c then
                for _, p in ipairs(c:GetDescendants()) do
                    if p:IsA("BasePart") then p.CanCollide = false end
                end
            end
        end))
    else
        F.dropConn("noclip")
        local c = LocalPlayer.Character
        if c then
            for _, p in ipairs(c:GetDescendants()) do
                if p:IsA("BasePart") then p.CanCollide = true end
            end
        end
    end
end)
F.registerControl(MovementSettings, "Noclip", UI.noclipRef)

UI.godRef = window:CreateToggle(movementTab, "God Mode", false, function(v)
    MovementSettings.God = v
    if v then
        F.trackConn("god", RunService.Heartbeat:Connect(function()
            local hum = F.getHumanoid()
            if hum then hum.Health = hum.MaxHealth end
        end))
    else
        F.dropConn("god")
    end
end)
F.registerControl(MovementSettings, "God", UI.godRef)

UI.antiVoidRef = window:CreateToggle(movementTab, "Anti-Void", false, function(v)
    MiscSettings.AntiVoid = v
    if v then F.startAntiVoid() else F.stopAntiVoid() end
end)
F.registerControl(MiscSettings, "AntiVoid", UI.antiVoidRef)

UI.ijRef = window:CreateToggle(movementTab, "Infinite Jump", false, function(v)
    MiscSettings.InfJump = v
end)
F.registerControl(MiscSettings, "InfJump", UI.ijRef)

F.trackConn("jump", UserInputService.JumpRequest:Connect(function()
    if MiscSettings.InfJump then
        local hum = F.getHumanoid()
        if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end))

UI.afkRef = window:CreateToggle(movementTab, "Anti-AFK", false, function(v)
    MiscSettings.AntiAFK = v
    if v then
        local vu = game:GetService("VirtualUser")
        F.trackConn("antiafk", LocalPlayer.Idled:Connect(function()
            vu:Button2Down(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
            task.wait(1)
            vu:Button2Up(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
        end))
    else
        F.dropConn("antiafk")
    end
end)
F.registerControl(MiscSettings, "AntiAFK", UI.afkRef)

UI.antiFlingRef = window:CreateToggle(movementTab, "Anti-Fling", false, function(v)
    MovementSettings.AntiFling = v
    if v then
        S.antiFlingActive = true
        local function disableHRPCollision(plr)
            if plr == LocalPlayer then return end
            local char = plr.Character; if not char then return end
            local hrp = char:FindFirstChild("HumanoidRootPart")
            if hrp then hrp.CanCollide = false end
        end
        for _, plr in ipairs(Players:GetPlayers()) do disableHRPCollision(plr) end
        local conn = Players.PlayerAdded:Connect(function(plr)
            if plr == LocalPlayer then return end
            plr.CharacterAdded:Connect(function(char)
                task.wait(0.1)
                if S.antiFlingActive then
                    local hrp = char:FindFirstChild("HumanoidRootPart")
                    if hrp then hrp.CanCollide = false end
                end
            end)
        end)
        table.insert(S.antiFlingConnections, conn)
    else
        S.antiFlingActive = false
        local function enableHRPCollision(plr)
            if plr == LocalPlayer then return end
            local char = plr.Character; if not char then return end
            local hrp = char:FindFirstChild("HumanoidRootPart")
            if hrp then hrp.CanCollide = true end
        end
        for _, plr in ipairs(Players:GetPlayers()) do enableHRPCollision(plr) end
        for _, c in ipairs(S.antiFlingConnections) do c:Disconnect() end
        S.antiFlingConnections = {}
    end
end)
F.registerControl(MovementSettings, "AntiFling", UI.antiFlingRef)

window:CreateLabel(movementTab, "Emotes")
do
    local emoteNames = {}
    local emoteByName = {}
    for _, emote in ipairs(EMOTES) do
        emoteNames[#emoteNames + 1] = emote.name
        emoteByName[emote.name] = emote.id
    end
    MiscSettings.SelectedEmote = MiscSettings.SelectedEmote or emoteNames[1]
    window:CreateDropdown(movementTab, "Emote", emoteNames, MiscSettings.SelectedEmote, function(v)
        MiscSettings.SelectedEmote = v
    end, "Pick an emote")
    UI.emoteToggleRef = window:CreateToggle(movementTab, "Play Emote", false, function(v)
        if v then
            local name = MiscSettings.SelectedEmote
            local id = emoteByName[name]
            if name and id then
                F.playEmote(name, id)
            end
        else
            if S.currentEmoteTrack then
                pcall(function() S.currentEmoteTrack:Stop(0.1) end)
                S.currentEmoteTrack = nil
            end
        end
    end, "Play emote")
end

window:CreateLabel(movementTab, "Reset")
window:CreateButton(movementTab, "Autokill", function()
    local hum = F.getHumanoid()
    if hum then hum.Health = 0 end
end)

window:CreateLabel(movementTab, "Fling")
UI.flingToggleRef = window:CreateToggle(movementTab, "Fling", false, function(v)
    MovementSettings.Fling = v
    if v then
        if S.flingRunning then return end
        S.flingRunning = true
        S.flingTask = task.spawn(function()
            while S.flingRunning do
                task.wait()
                local character = LocalPlayer.Character
                local hrp = character and character:FindFirstChild("HumanoidRootPart")
                if hrp then
                    local velo = hrp.Velocity
                    hrp.Velocity = velo * 10000 + Vector3.new(0, 10000, 0)
                    RunService.RenderStepped:Wait()
                    hrp.Velocity = velo
                    RunService.Stepped:Wait()
                end
            end
            S.flingTask = nil
        end)
    else
        S.flingRunning = false
        if S.flingTask then task.cancel(S.flingTask); S.flingTask = nil end
        local hrp = F.getHRP()
        if hrp then hrp.Velocity = Vector3.zero end
    end
end)
F.registerControl(MovementSettings, "Fling", UI.flingToggleRef)

window:CreateLabel(aimbotTab, "Aimbot")
UI.mm2LockRef = window:CreateToggle(aimbotTab, "Aimbot", false, function(v)
    AimbotSettings.MM2LockOn = v
    if v then
        F.trackConn("aimbot", RunService.RenderStepped:Connect(function()
            if not AimbotSettings.MM2LockOn then return end
            local murderer = F.getMurdererCached()
            if not F.isTargetSafe(murderer) then return end
            local targetPart = F.getMM2TargetPart(murderer.Character)
            local myHRP = F.getHRP()
            if not targetPart or not myHRP then return end
            local dist = (myHRP.Position - targetPart.Position).Magnitude
            if dist > AimbotSettings.MM2Range then return end
            if not F.isVisibleForShot(myHRP.Position, targetPart.Position, murderer.Character, murderer) then return end
            if AimbotSettings.FOVCircle then
                local cam = workspace.CurrentCamera
                if cam then
                    local sp, on = cam:WorldToViewportPoint(targetPart.Position)
                    if on then
                        local center = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
                        if (Vector2.new(sp.X, sp.Y) - center).Magnitude > AimbotSettings.FOVRadius then return end
                    end
                end
            end
            local camera = workspace.CurrentCamera
            local targetCF = CFrame.new(camera.CFrame.Position, targetPart.Position)
            local alpha = math.clamp(1 / AimbotSettings.MM2Smooth, 0.02, 1)
            camera.CFrame = camera.CFrame:Lerp(targetCF, alpha)
        end))
    else
        F.dropConn("aimbot")
    end
end)
F.registerControl(AimbotSettings, "MM2LockOn", UI.mm2LockRef)

UI.mm2SmoothRef = window:CreateSlider(aimbotTab, "Smoothness", 1, 30, 8, function(v) AimbotSettings.MM2Smooth = v end)
F.registerControl(AimbotSettings, "MM2Smooth", UI.mm2SmoothRef)

UI.mm2RangeRef = window:CreateSlider(aimbotTab, "Distance", 50, 1000, 500, function(v) AimbotSettings.MM2Range = v end)
F.registerControl(AimbotSettings, "MM2Range", UI.mm2RangeRef)

UI.mm2TargetRef = window:CreateDropdown(aimbotTab, "Target Bone", { "Head", "Torso", "Small Avatar" }, "Head", function(v)
    AimbotSettings.MM2Target = v
end)
F.registerControl(AimbotSettings, "MM2Target", UI.mm2TargetRef)

UI.fovToggleRef = window:CreateToggle(aimbotTab, "FOV Circle", false, function(v)
    AimbotSettings.FOVCircle = v
    if v then F.startFOVCircle() else F.stopFOVCircle() end
end)
F.registerControl(AimbotSettings, "FOVCircle", UI.fovToggleRef)

UI.fovRadiusRef = window:CreateSlider(aimbotTab, "FOV Radius", 40, 500, 120, function(v) AimbotSettings.FOVRadius = v end)
F.registerControl(AimbotSettings, "FOVRadius", UI.fovRadiusRef)

window:CreateLabel(aimbotTab, "Trigger Bot")
UI.triggerRef = window:CreateToggle(aimbotTab, "Trigger Bot", false, function(v)
    AimbotSettings.TriggerBot = v
    if v then
        local lastShot = 0
        F.trackConn("triggerbot", RunService.RenderStepped:Connect(function()
            if not AimbotSettings.TriggerBot then return end
            if F.shouldWaitForCoins() then return end
            local murderer = F.getMurdererCached()
            if not F.isTargetSafe(murderer) then return end
            local targetPart = F.getMM2TargetPart(murderer.Character)
            if not targetPart then return end
            local myHRP = F.getHRP()
            if not myHRP then return end
            if not F.findGunEquipped() and not F.findGunInBackpack() then return end
            local dist = (myHRP.Position - targetPart.Position).Magnitude
            if dist > AimbotSettings.TriggerRange then return end
            if not F.isVisibleForShot(myHRP.Position, targetPart.Position, murderer.Character, murderer) then return end
            if not isMobile then
                local cam = workspace.CurrentCamera
                local sp, on = cam:WorldToViewportPoint(targetPart.Position)
                if not on then return end
                local mouse = UserInputService:GetMouseLocation()
                if (Vector2.new(sp.X, sp.Y) - mouse).Magnitude >= 12 then return end
            end
            local now = tick()
            if now - lastShot < 0.08 then return end
            lastShot = now
            F.yarhmFireAt(murderer, targetPart)
        end))
    else
        F.dropConn("triggerbot")
    end
end)
F.registerControl(AimbotSettings, "TriggerBot", UI.triggerRef)

UI.triggerRangeRef = window:CreateSlider(aimbotTab, "Trigger Range", 20, 400, 150, function(v) AimbotSettings.TriggerRange = v end)
F.registerControl(AimbotSettings, "TriggerRange", UI.triggerRangeRef)

window:CreateLabel(aimbotTab, "AutoShoot")
UI.autoFireRef = window:CreateToggle(aimbotTab, "Auto Fire", false, function(v)
    AimbotSettings.AutoFire = v
    if v then
        local lastShot = 0
        local lastEquipTry = 0
        task.spawn(function()
            F.ensureGunReady(true)
            F.waitForGunAttachment(0.35)
        end)
        F.trackConn("autofire", RunService.Heartbeat:Connect(function()
            if not AimbotSettings.AutoFire then return end
            -- Role combat locked while farm is still collecting
            if F.shouldWaitForCoins() then return end

            local gun = F.findGunEquipped()
            if not gun then
                local nowE = tick()
                if nowE - lastEquipTry > 0.5 then
                    lastEquipTry = nowE
                    task.spawn(function() F.ensureGunReady(true) end)
                end
                return
            end

            local murderer = F.getMurderer() -- fresh scan, not only cache
            if not murderer or not murderer.Character then return end
            local hum = murderer.Character:FindFirstChildOfClass("Humanoid")
            if not hum or hum.Health <= 0 then return end

            local targetPart = F.getMM2TargetPart(murderer.Character)
            if not targetPart then return end

            local myHRP = F.getHRP()
            if not myHRP then return end

            if AimbotSettings.WallCheck then
                if not F.isVisibleForShot(myHRP.Position, targetPart.Position, murderer.Character, murderer) then
                    return
                end
            end

            local now = tick()
            if now - lastShot < 0.12 then return end
            lastShot = now
            F.happyhubFireAtFast(murderer, targetPart)
        end))
        F.notify("Auto Fire ON", 1.5)
    else
        F.dropConn("autofire")
        F.notify("Auto Fire OFF", 1)
    end
end, "Auto shoot Murderer")
F.registerControl(AimbotSettings, "AutoFire", UI.autoFireRef)

window:CreateLabel(aimbotTab, "Sheriff / Hero")
UI.wallBulletsRef = window:CreateToggle(aimbotTab, "Wall Bullets", false, function(v)
    AimbotSettings.WallBullets = v
    if v then
        local lastShot = 0
        local lastEquipTry = 0
        F.trackConn("wallbullets", RunService.Heartbeat:Connect(function()
            if not AimbotSettings.WallBullets then return end
            -- Role combat locked while farm is still collecting
            if F.shouldWaitForCoins() then return end

            local hasGun = F.findGunEquipped() or F.findGunInBackpack()
            if not hasGun then return end

            if not F.findGunEquipped() then
                local nowE = tick()
                if nowE - lastEquipTry > 0.5 then
                    lastEquipTry = nowE
                    task.spawn(function() F.ensureGunReady(true) end)
                end
                return
            end

            local murderer = F.getMurderer()
            if not murderer or not murderer.Character then return end
            local hum = murderer.Character:FindFirstChildOfClass("Humanoid")
            if not hum or hum.Health <= 0 then return end

            local targetPart = F.getMM2TargetPart(murderer.Character)
            if not targetPart then return end

            local now = tick()
            if now - lastShot < 0.11 then return end
            lastShot = now

            -- Wallbang origin → bullets through walls → insta Murderer
            F.happyhubInstakill(murderer)
        end))
        F.notify("Wall Bullets ON", 1.5)
    else
        F.dropConn("wallbullets")
        F.notify("Wall Bullets OFF", 1)
    end
end, "Bullets go through walls · insta Murderer")
F.registerControl(AimbotSettings, "WallBullets", UI.wallBulletsRef)

UI.wallCheckRef = window:CreateToggle(aimbotTab, "Wall Check", true, function(v)
    AimbotSettings.WallCheck = v
end)
F.registerControl(AimbotSettings, "WallCheck", UI.wallCheckRef)

window:CreateLabel(aimbotTab, "Murderer OP")

function F.findKnifeRemotes()
    local knife = F.getLocalKnife()
    if not knife then
        F.equipKnife()
        task.wait(0.12)
        knife = F.getLocalKnife()
    end
    if not knife then return nil end

    local events = knife:FindFirstChild("Events")
        or knife:FindFirstChild("RemoteEvents")
        or knife:FindFirstChild("Remotes")
        or knife

    local handle = knife:FindFirstChild("Handle")
    local function findEv(...)
        if not events then return nil end
        for i = 1, select("#", ...) do
            local name = select(i, ...)
            local ev = events:FindFirstChild(name)
            if ev and (ev:IsA("RemoteEvent") or ev:IsA("RemoteFunction") or ev:IsA("BindableEvent")) then
                return ev
            end
        end
        -- deep search by name fragment
        for _, d in ipairs(events:GetDescendants()) do
            if d:IsA("RemoteEvent") or d:IsA("BindableEvent") then
                local n = d.Name:lower()
                for i = 1, select("#", ...) do
                    local want = tostring(select(i, ...)):lower()
                    if n == want or n:find(want, 1, true) then
                        return d
                    end
                end
            end
        end
        return nil
    end

    return {
        tool = knife,
        handle = handle,
        events = events,
        stab = findEv("KnifeStabbed", "Stab", "KnifeHit", "StabKnife", "Hit"),
        touch = findEv("HandleTouched", "Touched", "KnifeTouched", "Touch"),
        throw = findEv("Throw", "ThrowKnife", "KnifeThrow", "Thrown", "Throwing"),
    }
end

-- Knife remotes on this map are picky: NEVER spam Instance as arg1.
-- Legitimate client mostly does FireServer() / FireServer(true) after Activate.
function F.safeKnifeFire(remote, mode)
    if not remote then return false end
    local ok = false
    if remote:IsA("RemoteEvent") then
        if mode == "empty" or mode == nil then
            if pcall(function() remote:FireServer() end) then ok = true end
        elseif mode == "true" then
            if pcall(function() remote:FireServer(true) end) then ok = true end
        elseif mode == "false" then
            if pcall(function() remote:FireServer(false) end) then ok = true end
        elseif type(mode) == "string" then
            if pcall(function() remote:FireServer(mode) end) then ok = true end
        elseif typeof(mode) == "Vector3" then
            if pcall(function() remote:FireServer(mode) end) then ok = true end
            if pcall(function() remote:FireServer(CFrame.new(mode)) end) then ok = true end
        elseif typeof(mode) == "CFrame" then
            if pcall(function() remote:FireServer(mode) end) then ok = true end
            if pcall(function() remote:FireServer(mode.Position) end) then ok = true end
        end
        -- NEVER FireServer(Instance) — causes "expects a string, but Instance was passed"
    elseif remote:IsA("BindableEvent") then
        pcall(function() remote:Fire() end)
        ok = true
    end
    return ok
end

function F.serverKillAllTick(rangeLimit)
    if F.shouldWaitForCoins() then return false end
    local k = F.findKnifeRemotes()
    if not k or not k.tool then return false end

    local knife, handle, stabEv, touchEv = k.tool, k.handle, k.stab, k.touch

    if knife.Parent ~= LocalPlayer.Character then
        local hum = F.getHumanoid()
        if hum then pcall(function() hum:EquipTool(knife) end) end
        task.wait(0.05)
        k = F.findKnifeRemotes() or k
        knife, handle, stabEv, touchEv = k.tool, k.handle, k.stab, k.touch
        if not knife then return false end
    end

    -- Stab path only (no throw): Activate + empty FireServer
    pcall(function() knife:Activate() end)
    F.safeKnifeFire(stabEv, "empty")
    F.safeKnifeFire(stabEv, "true")
    F.safeKnifeFire(touchEv, "empty")

    local myHRP = F.getHRP()
    local myPos = myHRP and myHRP.Position
    local canTouch = type(firetouchinterest) == "function"
    local maxDist = (type(rangeLimit) == "number" and rangeLimit > 0) and rangeLimit or nil

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            local hum = plr.Character:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health > 0 then
                local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
                local head = plr.Character:FindFirstChild("Head")
                local torso = plr.Character:FindFirstChild("Torso") or plr.Character:FindFirstChild("UpperTorso")

                local inRange = true
                if maxDist and myPos and hrp then
                    if (hrp.Position - myPos).Magnitude > maxDist then
                        inRange = false
                    end
                end

                if inRange then
                    -- Touch simulation only (no bad remote args)
                    if canTouch and handle then
                        for _, part in ipairs({hrp, head, torso}) do
                            if part then
                                pcall(firetouchinterest, handle, part, 0)
                                pcall(firetouchinterest, handle, part, 1)
                                pcall(firetouchinterest, part, handle, 0)
                                pcall(firetouchinterest, part, handle, 1)
                            end
                        end
                    end
                end
            end
        end
    end
    return true
end

-- Throw knife toward a world position (safe signatures only)
function F.throwKnifeAt(worldPos)
    if typeof(worldPos) ~= "Vector3" then return false end
    local k = F.findKnifeRemotes()
    if not k or not k.tool then return false end

    if k.tool.Parent ~= LocalPlayer.Character then
        local hum = F.getHumanoid()
        if hum then pcall(function() hum:EquipTool(k.tool) end) end
        task.wait(0.05)
        k = F.findKnifeRemotes() or k
    end
    if not k or not k.tool then return false end

    local myHRP = F.getHRP()
    if not myHRP then return false end

    -- Face the target so Activate() throw uses correct look vector
    pcall(function()
        myHRP.CFrame = CFrame.lookAt(myHRP.Position, Vector3.new(worldPos.X, myHRP.Position.Y, worldPos.Z))
    end)

    if k.throw then
        F.safeKnifeFire(k.throw, worldPos)
        F.safeKnifeFire(k.throw, CFrame.new(worldPos))
        F.safeKnifeFire(k.throw, "empty")
    end

    -- MM2 often throws on Activate when target is far; only Activate, no Instance args
    pcall(function() k.tool:Activate() end)
    F.safeKnifeFire(k.stab, "empty")
    return true
end

function F.killAuraTick()
    if not AimbotSettings.KillAura then return end
    if not F.isLocalMurderer() then return end
    if F.shouldWaitForCoins() then return end
    F.serverKillAllTick(AimbotSettings.KillAuraRange or 22)
end

function F.startKillAura()
    if S.killAuraConn then return end
    S.killAuraConn = F.trackConn("kill_aura", RunService.Heartbeat:Connect(function()
        if not AimbotSettings.KillAura then return end
        F.killAuraTick()
    end))
end

function F.stopKillAura()
    F.dropConn("kill_aura")
    S.killAuraConn = nil
end

window:CreateButton(aimbotTab, "Kill Everyone", function()
    if F.shouldWaitForCoins() then
        F.notify("Farm coins first (" .. tostring(S.totalCoins) .. "/" .. tostring(CFG.FARM_GOAL) .. ")", 3)
        return
    end
    local hasKnife = F.getLocalKnife() ~= nil
    if not hasKnife then
        F.equipKnife()
        task.wait(0.2)
        hasKnife = F.getLocalKnife() ~= nil
    end
    if not F.isLocalMurderer() and not hasKnife then
        F.notify("You are not the Murderer")
        return
    end
    if S.killAllRunning then F.notify("Already running") return end
    if tick() - S.roundStartedAt < CFG.AUTO_KILL_COOLDOWN and S.roundStartedAt > 0 then
        F.notify("Wait " .. string.format("%.1f", CFG.AUTO_KILL_COOLDOWN - (tick() - S.roundStartedAt)) .. "s", 2)
        return
    end
    S.killAllRunning = true
    F.notify("Killing everyone")

    task.spawn(function()
        local startTime = tick()
        while S.killAllRunning and tick() - startTime < 6 do
            F.serverKillAllTick()
            task.wait(0.04)
        end
        S.killAllRunning = false
        F.notify("Done")
    end)
end)

UI.autoKillAllRef = window:CreateToggle(aimbotTab, "Auto Kill All", false, function(v)
    S.autoKillAll = v
    if v then
        if S.killAllTask then return end
        S.killAllTask = task.spawn(function()
            while S.autoKillAll do
                if S.roundActive and F.isLocalMurderer() and tick() - S.roundStartedAt >= CFG.AUTO_KILL_COOLDOWN then
                    if not F.shouldWaitForCoins() then
                        F.serverKillAllTick()
                    end
                end
                task.wait(0.05)
            end
            S.killAllTask = nil
        end)
        F.notify("Enabled")
    else
        if S.killAllTask then pcall(task.cancel, S.killAllTask); S.killAllTask = nil end
        F.notify("Disabled")
    end
end)
F.registerControl(AimbotSettings, "AutoKillAll", UI.autoKillAllRef)

window:CreateLabel(aimbotTab, "Kill Aura")
UI.killAuraRef = window:CreateToggle(aimbotTab, "Kill Aura", false, function(v)
    AimbotSettings.KillAura = v
    if v then
        F.startKillAura()
        F.notify("Kill Aura ON", 1.5)
    else
        F.stopKillAura()
        F.notify("Kill Aura OFF", 1.5)
    end
end, "Stabs nearby players while standing (Murderer only)")
F.registerControl(AimbotSettings, "KillAura", UI.killAuraRef)

UI.killAuraRangeRef = window:CreateSlider(aimbotTab, "Aura Range", 8, 40, 22, function(v)
    AimbotSettings.KillAuraRange = v
end)
F.registerControl(AimbotSettings, "KillAuraRange", UI.killAuraRangeRef)

window:CreateLabel(avatarTab, "Avatar")

UI.korbloxRef = window:CreateToggle(avatarTab, "Korblox", false, function(v)
    AvatarSettings.Korblox = v
    if v then F.applyKorblox() else F.removeKorblox() end
end)
F.registerControl(AvatarSettings, "Korblox", UI.korbloxRef)

window:CreateLabel(avatarTab, "Anims")
UI.animPackRef = window:CreateToggle(avatarTab, "Custom Anims", false, function(v)
    AvatarSettings.AnimPack = v
    if v then
        F.applyAnimPack()
        F.notify("Anim pack applied")
    else
        F.notify("Rejoin to restore anims", 3)
    end
end)
F.registerControl(AvatarSettings, "AnimPack", UI.animPackRef)

function F.reapplyActiveFeatures()
    if AimbotSettings.MM2LockOn then
        local tmp = AimbotSettings.MM2LockOn
        AimbotSettings.MM2LockOn = false
        task.wait(0.02)
        AimbotSettings.MM2LockOn = tmp
        if UI.mm2LockRef and UI.mm2LockRef.SetState then
            pcall(function() UI.mm2LockRef:SetState(false, true) end)
            task.wait(0.02)
            pcall(function() UI.mm2LockRef:SetState(true, true) end)
        end
    end
    if AimbotSettings.TriggerBot then
        if UI.triggerRef and UI.triggerRef.SetState then
            pcall(function() UI.triggerRef:SetState(false, true) end)
            task.wait(0.02)
            pcall(function() UI.triggerRef:SetState(true, true) end)
        end
    end
    if AimbotSettings.AutoFire then
        if UI.autoFireRef and UI.autoFireRef.SetState then
            pcall(function() UI.autoFireRef:SetState(false, true) end)
            task.wait(0.02)
            pcall(function() UI.autoFireRef:SetState(true, true) end)
        end
    end
    if AimbotSettings.WallBullets then
        if UI.wallBulletsRef and UI.wallBulletsRef.SetState then
            pcall(function() UI.wallBulletsRef:SetState(false, true) end)
            task.wait(0.02)
            pcall(function() UI.wallBulletsRef:SetState(true, true) end)
        end
    end
    if MovementSettings.Noclip then
        if UI.noclipRef and UI.noclipRef.SetState then
            pcall(function() UI.noclipRef:SetState(false, true) end)
            task.wait(0.02)
            pcall(function() UI.noclipRef:SetState(true, true) end)
        end
    end
    if MovementSettings.God then
        if UI.godRef and UI.godRef.SetState then
            pcall(function() UI.godRef:SetState(false, true) end)
            task.wait(0.02)
            pcall(function() UI.godRef:SetState(true, true) end)
        end
    end
    if MiscSettings.AntiAFK then
        if UI.afkRef and UI.afkRef.SetState then
            pcall(function() UI.afkRef:SetState(false, true) end)
            task.wait(0.02)
            pcall(function() UI.afkRef:SetState(true, true) end)
        end
    end
    if MiscSettings.AntiVoid then
        if UI.antiVoidRef and UI.antiVoidRef.SetState then
            pcall(function() UI.antiVoidRef:SetState(false, true) end)
            task.wait(0.02)
            pcall(function() UI.antiVoidRef:SetState(true, true) end)
        end
    end
    if MovementSettings.Fly then
        if UI.flyToggleRef and UI.flyToggleRef.SetState then
            pcall(function() UI.flyToggleRef:SetState(false, true) end)
            task.wait(0.05)
            pcall(function() UI.flyToggleRef:SetState(true, true) end)
        end
    end
    if VisualSettings.Beam then
        if UI.beamToggleRef and UI.beamToggleRef.SetState then
            pcall(function() UI.beamToggleRef:SetState(false, true) end)
            task.wait(0.02)
            pcall(function() UI.beamToggleRef:SetState(true, true) end)
        end
    end
    if VisualSettings.NameTags then
        if UI.nameTagToggleRef and UI.nameTagToggleRef.SetState then
            pcall(function() UI.nameTagToggleRef:SetState(false, true) end)
            task.wait(0.02)
            pcall(function() UI.nameTagToggleRef:SetState(true, true) end)
        end
    end
    if VisualSettings.GunESP then
        if UI.gunESPToggleRef and UI.gunESPToggleRef.SetState then
            pcall(function() UI.gunESPToggleRef:SetState(false, true) end)
            task.wait(0.02)
            pcall(function() UI.gunESPToggleRef:SetState(true, true) end)
        end
    end
    if VisualSettings.MM2ESP then
        if UI.mm2ESPToggleRef and UI.mm2ESPToggleRef.SetState then
            pcall(function() UI.mm2ESPToggleRef:SetState(false, true) end)
            task.wait(0.02)
            pcall(function() UI.mm2ESPToggleRef:SetState(true, true) end)
        end
    end
    if AimbotSettings.FOVCircle then
        if UI.fovToggleRef and UI.fovToggleRef.SetState then
            pcall(function() UI.fovToggleRef:SetState(false, true) end)
            task.wait(0.02)
            pcall(function() UI.fovToggleRef:SetState(true, true) end)
        end
    end
end

LocalPlayer.CharacterAdded:Connect(function()
    MurdererCache.plr = nil
    MurdererCache.time = 0
    for k in pairs(TargetVisibility) do TargetVisibility[k] = nil end
    for k in pairs(VisCache) do VisCache[k] = nil end
    S.korbloxPart = nil
    S.lastSafeCFrame = nil
    S.currentEmoteTrack = nil
    S.miniBoxTrack = nil
    S.flingOriginalCFrame = nil
    S.flingOriginalPosition = nil
    S.flingTargetRunning = false
    S.killAllRunning = false
    S.flingRunning = false
    S.spectating = false
    S.spectateTarget = nil
    S.spectateDefaultSubject = nil
    S.lastCollectTime = 0
    S.lastCamUpdate = 0
    S.autoKillAll = S.autoKillAll or false
    S.farmTargetCoin = nil
    pcall(F.purgeMemoryCaches, false)
    S.farmTouchedCoins = {}
    S.farmBlacklist = {}
    S.farmWalkBV = nil
    S.farmLastCollectAt = 0
    S.farmStartedAt = 0
    S.farmLastFallbackAt = 0
    S.farmStuckPos = nil
    S.farmStuckAt = 0
    S.farmLastCollectSpeedAt = 0
    S.farmTargetStartedAt = 0
    S.lastGyroUpdate = 0
    S.rerolling = false
    if S.killAllTask then pcall(task.cancel, S.killAllTask); S.killAllTask = nil end
    if S.animPriorityConn then S.animPriorityConn:Disconnect(); S.animPriorityConn = nil end
    if S.flingTargetThread then pcall(task.cancel, S.flingTargetThread); S.flingTargetThread = nil end
    if S.flingTask then pcall(task.cancel, S.flingTask); S.flingTask = nil end
    F.stopFarmBodyMovers()
    F.clearBeamPool(S.beamData)
    task.wait(0.6)
    if isMobile then F.scanForGunShoot() end
    if MovementSettings.Fly then F.attachFlyBodyMovers() end
    if AvatarSettings.Korblox then pcall(F.applyKorblox) end
    if AvatarSettings.AnimPack then pcall(F.applyAnimPack) end
    if FarmSettings.AutoFarm and S.roundActive then
        task.wait(0.5)
        if not S.coinCollecting then F.startCoinCollector() end
    end
    task.wait(0.2)
    F.reapplyActiveFeatures()
    ESP.highlights.Self = nil
    F.applySelfESP()
end)

window:CreateLabel(farmTab, "Coin Farm")

UI.autoFarmRef = window:CreateToggle(farmTab, "Auto Farm", false, function(v)
    FarmSettings.AutoFarm = v
    if v then
        F.ensureFarmHelpers()
        F.ensureFarmNoclip()
        if S.roundActive and not S.coinCollecting then F.startCoinCollector() end
    else
        F.stopCoinCollector()
        F.restoreFarmNoclip()
        F.restoreFarmHelpers()
    end
end)
F.registerControl(FarmSettings, "AutoFarm", UI.autoFarmRef)

UI.farmSpeedRef = window:CreateSlider(farmTab, "Farm Speed", 8, 40, 18, function(v)
    FarmSettings.FarmSpeed = v
end)
F.registerControl(FarmSettings, "FarmSpeed", UI.farmSpeedRef)

window:CreateParagraph(farmTab, "Farm speed is separate from Fly · fewer teleports")

window:CreateLabel(farmTab, "Stats")

function F.bindFarmStatsAndRound(farmTab)
local coinCountFrame = window:CreateParagraph(farmTab, "0")
local coinCountLabel = coinCountFrame:FindFirstChildOfClass("TextLabel")
local statusFrame = window:CreateParagraph(farmTab, "Idle")
local statusLabel = statusFrame:FindFirstChildOfClass("TextLabel")

S.coinCountSetter = function(n)
    if coinCountLabel then coinCountLabel.Text = "" .. tostring(n) end
end
S.coinStatusSetter = function(txt)
    if statusLabel then statusLabel.Text = "" .. txt end
end

local remotes = ReplicatedStorage:FindFirstChild("Remotes")
local gameplay = remotes and remotes:FindFirstChild("Gameplay")
local coinsStartedEvent = gameplay and gameplay:FindFirstChild("CoinsStarted")
local coinCollectedEvent = gameplay and gameplay:FindFirstChild("CoinCollected")
local roundEndFadeEvent = gameplay and gameplay:FindFirstChild("RoundEndFade")
local roundStartEvent = gameplay and gameplay:FindFirstChild("RoundStart")

if coinsStartedEvent then
    coinsStartedEvent.OnClientEvent:Connect(function(data)
        F.markRoundStarted()
        F.stopCoinCollector()
        S.bagProgress = {}
        if type(data) == "table" and data.Coin then
            if data.Coin.CollectionLimit then
                CFG.FARM_GOAL = data.Coin.CollectionLimit
            end
        end
        S.totalCoins = 0
        S.farmTargetCoin = nil
        S.farmBlacklist = {}
        S.farmTouchedCoins = {}
        S.farmLastCollectSpeedAt = 0
        if S.coinCountSetter then S.coinCountSetter(0) end
        S.roundActive = true
        if FarmSettings.AutoFarm then
            F.ensureFarmNoclip()
            F.startCoinCollector()
        end
    end)
end

if coinCollectedEvent then
    coinCollectedEvent.OnClientEvent:Connect(function(bagName, currentCoins)
        S.lastCollectTime = tick()
        S.farmLastCollectAt = tick()
        S.farmLastCollectSpeedAt = tick()

        S.farmTargetCoin = nil
        S.farmTargetStartedAt = 0
        S.farmStuckPos = nil
        S.farmStuckAt = 0

        if type(bagName) == "string" and type(currentCoins) == "number" then
            S.bagProgress[bagName] = currentCoins
        end
        S.totalCoins = 0
        for _, v in pairs(S.bagProgress) do
            if type(v) == "number" then
                S.totalCoins = S.totalCoins + v
            end
        end
        if S.coinCountSetter then S.coinCountSetter(S.totalCoins) end
    end)
end

if roundStartEvent then
    roundStartEvent.OnClientEvent:Connect(function()
        F.markRoundStarted()
        F.stopCoinCollector()
        S.bagProgress = {}
        S.totalCoins = 0
        S.farmTargetCoin = nil
        S.farmBlacklist = {}
        S.farmTouchedCoins = {}
        S.farmLastCollectSpeedAt = 0
        S.rerolling = false
        S.killAllRunning = false
        S.roundActive = true
        if S.coinCountSetter then S.coinCountSetter(0) end
        pcall(function()
            for k in pairs(TargetVisibility) do TargetVisibility[k] = nil end
            for k in pairs(VisCache) do VisCache[k] = nil end
        end)
        task.wait(0.1)
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character then F.applyESP(plr) end
        end
        F.refreshBeam()
        F.onRoundBegin()
        if FarmSettings.AutoFarm then
            F.ensureFarmNoclip()
            task.wait(0.5)
            F.startCoinCollector()
        end
        task.wait(0.3)
        F.reapplyActiveFeatures()
    end)
end

if roundEndFadeEvent then
    roundEndFadeEvent.OnClientEvent:Connect(function()
        S.roundActive = false
        S.roundStartedAt = 0
        S.fadeReceivedAt = 0
        S.roleCache = {}
        S.rerolling = false
        F.stopCoinCollector()
        F.onRoundEnd()
        if FarmSettings.AutoFarm then
            F.restoreFarmNoclip()
        end
        task.wait(0.05)
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer then F.clearHighlights(plr) end
        end
        F.purgeMemoryCaches(true)
    end)
end

F.trackThread(task.spawn(function()
    while true do
        task.wait(0.5)
        if FarmSettings.AutoFarm and S.roundActive and not S.coinCollecting and S.totalCoins < CFG.FARM_GOAL then
            F.startCoinCollector()
        end
    end
end))

F.trackThread(task.spawn(function()
    while true do
        task.wait(45)
        pcall(F.purgeMemoryCaches, false)
        local list = getgenv().__HH_STATE and getgenv().__HH_STATE.connections
        if list and #list > 60 then
            local alive = {}
            for i = 1, #list do
                local c = list[i]
                if c then
                    local ok, connected = pcall(function() return c.Connected end)
                    if ok and connected then alive[#alive + 1] = c end
                end
            end
            getgenv().__HH_STATE.connections = alive
        end
    end
end))
end
F.bindFarmStatsAndRound(farmTab)

window:CreateLabel(miscTab, "Vote Dupe")
_G.__HH_VotePad = "Pad 1"
S.voteDupeRunning = false

function F.getVoteDetector(padName)
    local lobby = workspace:FindFirstChild("RegularLobby")
    local pads = lobby and lobby:FindFirstChild("VotePads")
    if not pads then return nil end
    local map = {
        ["Pad 1"] = "Detector1",
        ["Pad 2"] = "Detector2",
        ["Pad 3"] = "Detector3",
    }
    local key = map[padName] or "Detector1"
    local det = pads:FindFirstChild(key)
    if det and det:IsA("BasePart") then return det end
    return nil
end

function F.tpToVotePad(padName, det)
    det = det or F.getVoteDetector(padName)
    local hrp = F.getHRP()
    if not det or not hrp then return false end
    hrp.CFrame = det.CFrame + Vector3.new(0, 3, 0)
    return true
end

function F.runVoteDupe(padName, times)
    if S.voteDupeRunning then
        F.notify("Already running")
        return
    end
    times = times or 10
    local det = F.getVoteDetector(padName)
    if not det then
        F.notify("Pads not found")
        return
    end
    local hrp = F.getHRP()
    if not hrp then
        F.notify("No character")
        return
    end
    local originalCF = hrp.CFrame
    local padCF = det.CFrame + Vector3.new(0, 3, 0)
    S.voteDupeRunning = true
    F.notify("Vote dupe x" .. tostring(times), 1.5)
    F.trackThread(task.spawn(function()
        for _ = 1, times do
            if not S.voteDupeRunning then break end
            local root = F.getHRP()
            if not root then
                LocalPlayer.CharacterAdded:Wait()
                task.wait(0.1)
                root = F.getHRP()
            end
            if not root then break end
            root.CFrame = padCF
            task.wait(0.05)
            local hum = F.getHumanoid()
            if hum and hum.Health > 0 then
                hum.Health = 0
            end
            local added = LocalPlayer.CharacterAdded:Wait()
            local newRoot = added and added:WaitForChild("HumanoidRootPart", 2)
            if not newRoot then
                task.wait(0.15)
                newRoot = F.getHRP()
            end
            if newRoot then
                newRoot.CFrame = padCF
            end
            task.wait(0.18)
        end
        local finalHRP = F.getHRP()
        if finalHRP and originalCF then
            finalHRP.CFrame = originalCF
        end
        S.voteDupeRunning = false
        F.notify("Vote dupe done", 1.5)
    end))
end

window:CreateDropdown(miscTab, "Vote Pad", { "Pad 1", "Pad 2", "Pad 3" }, "Pad 1", function(v)
    _G.__HH_VotePad = v
end, "Pad to vote")

window:CreateButton(miscTab, "Dupe Votes x10", function()
    F.runVoteDupe(_G.__HH_VotePad or "Pad 1", 10)
end, "TP > die > TP")

window:CreateButton(miscTab, "Stop Vote Dupe", function()
    S.voteDupeRunning = false
    F.notify("Stopping")
end)

window:CreateLabel(miscTab, "Gun")
window:CreateButton(miscTab, "Pick up Gun", function()
    local ok, reason = F.bringGunToPlayer()
    if ok then F.notify("Gun incoming")
    else F.notify("Failed: " .. tostring(reason)) end
end)

UI.autoTpGunRef = window:CreateToggle(miscTab, "Auto Gun", false, function(v)
    MiscSettings.AutoTpGun = v
    if v then
        if S.autoTpGunThread then return end
        S.autoTpGunThread = task.spawn(function()
            while MiscSettings.AutoTpGun do
                task.wait(0.5)
                if not MiscSettings.AutoTpGun then break end
                F.bringGunToPlayer()
            end
            S.autoTpGunThread = nil
        end)
    else
        if S.autoTpGunThread then task.cancel(S.autoTpGunThread); S.autoTpGunThread = nil end
    end
end)
F.registerControl(MiscSettings, "AutoTpGun", UI.autoTpGunRef)

window:CreateLabel(miscTab, "Silent Aim")
UI.silentRef = window:CreateToggle(miscTab, "Silent Aim", false, function(v)
    MiscSettings.SilentAim = v
    if v then
        if S.silentAimHookInstalled then
            F.notify("Silent Aim ON (hook)", 1.5)
        else
            F.notify("Silent Aim ON (direct · Madium safe)", 2)
        end
    end
end, "Redirects shots to Murderer")
F.registerControl(MiscSettings, "SilentAim", UI.silentRef)

window:CreateLabel(miscTab, "Knife Dodge")
UI.knifeDodgeRef = window:CreateToggle(miscTab, "Dodge Thrown Knives", true, function(v)
    MiscSettings.KnifeDodge = v
    if v then
        if not ConnectionRegistry["knife_dodge"] then F.setupKnifeDodgeHook() end
    else
        F.dropConn("knife_dodge")
    end
end)
F.registerControl(MiscSettings, "KnifeDodge", UI.knifeDodgeRef)

F.setupKnifeDodgeHook()


function F.toggleESPAll()
    local anyOn = VisualSettings.MM2ESP or VisualSettings.NameTags or VisualSettings.GunESP or VisualSettings.Beam
    local newState = not anyOn

    VisualSettings.MM2ESP   = newState
    VisualSettings.NameTags = newState
    VisualSettings.GunESP   = newState
    VisualSettings.Beam     = newState
    VisualSettings.OGESP    = false

    ESP.active.MM2     = newState
    ESP.active.NameTag = newState
    ESP.active.OG      = false

    F.refreshAllESP()
    F.applyGunESP()

    if newState then
        if not ConnectionRegistry["nametag"] then F.startNameTagUpdater() end
        F.ensureBeamConn()
    else
        F.stopNameTagUpdater()
        F.stopBeamIfIdle()
        F.clearGunESP()
        F.clearBeamPool(S.beamData)
    end

    if UI.mm2ESPToggleRef and UI.mm2ESPToggleRef.SetState then pcall(function() UI.mm2ESPToggleRef:SetState(newState, true) end) end
    if UI.nameTagToggleRef and UI.nameTagToggleRef.SetState then pcall(function() UI.nameTagToggleRef:SetState(newState, true) end) end
    if UI.gunESPToggleRef and UI.gunESPToggleRef.SetState then pcall(function() UI.gunESPToggleRef:SetState(newState, true) end) end
    if UI.beamToggleRef and UI.beamToggleRef.SetState then pcall(function() UI.beamToggleRef:SetState(newState, true) end) end
    if UI.ogESPToggleRef and UI.ogESPToggleRef.SetState then pcall(function() UI.ogESPToggleRef:SetState(false, true) end) end

    for plr, h in pairs(ESP.highlights.OG) do
        if h and h.Parent then h:Destroy() end
        ESP.highlights.OG[plr] = nil
    end

    F.notify("ESP " .. (newState and "ON" or "OFF"), 2)
end

function F.setupMobileButtons()
    if not isMobile then return end
    if not window then return end

    -- 100% API mobile buttons (max 3).
    -- Feature = exact CreateToggle / CreateButton label so GetControl syncs state.
    pcall(function()
        if type(window.ClearMobileButtons) == "function" then
            window:ClearMobileButtons()
        end
    end)

    if type(window.AddMobileButton) ~= "function" then
        F.notify("API sin AddMobileButton", 3)
        return
    end

    -- 1) SHOOT → not a toggle, action only
    pcall(function()
        window:AddMobileButton({
            Feature = "Shoot Murderer", -- if a button control exists
            OnClick = function()
                task.spawn(F.mobileForceShoot)
            end,
            Tooltip = "Shoot Murderer",
        })
    end)

    -- 2) Auto Fire (syncs with Combat → Auto Fire toggle)
    pcall(function()
        window:AddMobileButton({
            Feature = "Auto Fire",
            Tooltip = "Auto Fire",
        })
    end)

    -- 3) Silent Aim OR Roles ESP (pick Silent Aim for combat phones)
    pcall(function()
        window:AddMobileButton({
            Feature = "Silent Aim",
            Tooltip = "Silent Aim",
        })
    end)

    F.notify("Mobile buttons (API) ready", 2)
end

F.setupMobileButtons()
F.startMobileFlyDrag()

F.trackConn("hotkeys", UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if isMobile then return end
    if UserInputService:GetFocusedTextBox() then return end
    if input.KeyCode == Enum.KeyCode.T then
        if UI.mm2LockRef then UI.mm2LockRef.SetState(not UI.mm2LockRef.GetState()) end
    elseif input.KeyCode == Enum.KeyCode.O then
        if UI.mm2ESPToggleRef then UI.mm2ESPToggleRef.SetState(not UI.mm2ESPToggleRef.GetState()) end
    elseif input.KeyCode == Enum.KeyCode.B then
        if UI.autoFireRef then UI.autoFireRef.SetState(not UI.autoFireRef.GetState()) end
    elseif input.KeyCode == Enum.KeyCode.V then
        task.spawn(F.mobileForceShoot)
    end
end))

function F.snapshotSettings()
    return {
        Aimbot = {
            MM2LockOn   = AimbotSettings.MM2LockOn,
            MM2Smooth   = AimbotSettings.MM2Smooth,
            MM2Range    = AimbotSettings.MM2Range,
            MM2Target   = AimbotSettings.MM2Target,
            TriggerBot  = AimbotSettings.TriggerBot,
            TriggerRange= AimbotSettings.TriggerRange,
            AutoFire    = AimbotSettings.AutoFire,
            WallBullets = AimbotSettings.WallBullets,
            WallCheck   = AimbotSettings.WallCheck,
            FOVCircle   = AimbotSettings.FOVCircle,
            FOVRadius   = AimbotSettings.FOVRadius,
            KillAura    = AimbotSettings.KillAura,
            KillAuraRange = AimbotSettings.KillAuraRange,
        },
        Visual = {
            MM2ESP   = VisualSettings.MM2ESP,
            OGESP    = VisualSettings.OGESP,
            NameTags = VisualSettings.NameTags,
            GunESP   = VisualSettings.GunESP,
            Beam     = VisualSettings.Beam,
        },
        Misc = {
            InfJump        = MiscSettings.InfJump,
            AntiAFK        = MiscSettings.AntiAFK,
            AntiVoid       = MiscSettings.AntiVoid,
            AutoTpGun      = MiscSettings.AutoTpGun,
            SilentAim      = MiscSettings.SilentAim,
            MusicCompanion = MiscSettings.MusicCompanion,
            KnifeDodge     = MiscSettings.KnifeDodge,
            SelectedMusic  = MiscSettings.SelectedMusic,
        },
        Movement = {
            Noclip       = MovementSettings.Noclip,
            God          = MovementSettings.God,
            Fly          = MovementSettings.Fly,
            WalkSpeed    = MovementSettings.WalkSpeed,
            JumpPower    = MovementSettings.JumpPower,
            FlySpeed     = MovementSettings.FlySpeed,
            AntiFling    = MovementSettings.AntiFling,
            Fling        = MovementSettings.Fling,
            TPAll        = MovementSettings.TPAll,
            FlingTarget  = MovementSettings.FlingTarget,
            FlingDuration= MovementSettings.FlingDuration,
            FlingDistance= MovementSettings.FlingDistance,
        },
        Avatar = {
            Korblox   = AvatarSettings.Korblox,
            AnimPack  = AvatarSettings.AnimPack,
        },
        Farm = {
            AutoFarm = FarmSettings.AutoFarm,
            FarmSpeed = FarmSettings.FarmSpeed,
            NearBoost = FarmSettings.NearBoost,
        },
        AntiVoid = {
            Threshold = AntiVoidSettings.Threshold,
            SafeY = AntiVoidSettings.SafeY,
        },
        Theme = F.getCurrentTheme(),
    }
end

function F.applyConfig(data)
    if not data then return end
    if data.Aimbot then
        for k, v in pairs(data.Aimbot) do AimbotSettings[k] = v end
        -- legacy config key
        if data.Aimbot.AutoKillMurderer ~= nil and data.Aimbot.WallBullets == nil then
            AimbotSettings.WallBullets = data.Aimbot.AutoKillMurderer
        end
    end
    if data.Visual then
        for k, v in pairs(data.Visual) do VisualSettings[k] = v end
    end
    if data.Misc then
        for k, v in pairs(data.Misc) do MiscSettings[k] = v end
    end
    if data.Movement then
        for k, v in pairs(data.Movement) do MovementSettings[k] = v end
    end
    if data.Avatar then
        for k, v in pairs(data.Avatar) do AvatarSettings[k] = v end
    end
    if data.Farm then
        if data.Farm.AutoFarm ~= nil then FarmSettings.AutoFarm = data.Farm.AutoFarm end
        if data.Farm.FarmSpeed ~= nil then FarmSettings.FarmSpeed = data.Farm.FarmSpeed end
        if data.Farm.NearBoost ~= nil then FarmSettings.NearBoost = data.Farm.NearBoost end
    end
    if data.AntiVoid then
        for k, v in pairs(data.AntiVoid) do AntiVoidSettings[k] = v end
    end
    if data.Theme and data.Theme ~= F.getCurrentTheme() then F.setTheme(data.Theme) end
    if MiscSettings.KnifeDodge then
        if not ConnectionRegistry["knife_dodge"] then F.setupKnifeDodgeHook() end
    else
        F.dropConn("knife_dodge")
    end
    F.reapplyActiveFeatures()
    local hum = F.getHumanoid()
    if hum then
        hum.WalkSpeed = MovementSettings.WalkSpeed
        hum.JumpPower = MovementSettings.JumpPower
        hum.UseJumpPower = true
    end
    if AvatarSettings.Korblox then pcall(F.applyKorblox) else pcall(F.removeKorblox) end
    if AvatarSettings.AnimPack then pcall(F.applyAnimPack) end
    if FarmSettings.AutoFarm then
        F.ensureFarmHelpers()
        F.ensureFarmNoclip()
        if S.roundActive and not S.coinCollecting then F.startCoinCollector() end
    else
        F.stopCoinCollector()
        F.restoreFarmNoclip()
        F.restoreFarmHelpers()
    end
    if MiscSettings.MusicCompanion then F.playMusic() else F.stopMusic() end
    F.syncUIControls()
    if window.UpdateThemeButtons then window:UpdateThemeButtons() end
end

window:SetConfigSnapshot(F.snapshotSettings)
window:SetConfigApply(F.applyConfig)
window:BuildConfigPage()

pcall(function() F.setTheme("Green") end)
if window.UpdateThemeButtons then pcall(function() window:UpdateThemeButtons() end) end

task.delay(2, function()
    if isMobile then
        F.notify("Mobile loaded", 4)
    else
        F.notify("PC loaded", 4)
    end
end)

F.notify("Hello again "..LocalPlayer.DisplayName, 3)
end
F.buildUI()
