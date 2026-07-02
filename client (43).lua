addEventHandler('onClientResourceStop', root,
    function(stoppedRes)
        if stoppedRes and getThisResource() ~= stoppedRes then
            triggerServerEvent('al_mjolnir -> checkReource', localPlayer, getResourceName(stoppedRes))
        end
    end
)

addEventHandler('onClientElementDataChange', localPlayer, function(key, old, new)

    if not protectedDataKeys[key] then
        return
    end


    triggerServerEvent('onClientChangedProtectedData', resourceRoot, key, new)
end)

---------------------------------------------------------------------------------------


local MAX_SOUNDS = 20          
local FRAME_LIMIT = 8        
local MICRO_COOLDOWN = 35        
local FPS_LIMIT = 20            
local SOUND_LIFETIME = 900      
local OVERRIDE_LIMIT = 8       


local activeSounds = 0
local frameCount = 0
local lastSoundTick = {}
local overrideHistory = {}

addEventHandler("onClientPreRender", root, function()
    frameCount = 0
end)


function safeCreateSound(path, x, y, z, maxDist, volume, srcPlayer)

    if getFPSLimit() <= FPS_LIMIT then return end

    if frameCount >= FRAME_LIMIT then return end

    if activeSounds >= MAX_SOUNDS then return end

    local now = getTickCount()
    if srcPlayer then
        if lastSoundTick[srcPlayer] and now - lastSoundTick[srcPlayer] < MICRO_COOLDOWN then
            return
        end
        lastSoundTick[srcPlayer] = now
    end


    local s
    if x and y and z then
        s = playSound3D(path, x, y, z)
    else
        s = playSound(path)
    end

    if not s then return end

    activeSounds = activeSounds + 1
    frameCount = frameCount + 1

    if maxDist then setSoundMaxDistance(s, maxDist) end
    if volume then setSoundVolume(s, volume) end

    setTimer(function(sound)
        if isElement(sound) then
            destroyElement(sound)
        end
        activeSounds = math.max(0, activeSounds - 1)
    end, SOUND_LIFETIME, 1, s)

    return s
end


-- OVERRIDE playSound + playSound3D

local originalPlaySound = playSound
local originalPlaySound3D = playSound3D

local function overrideLimiter()
    local now = getTickCount()

    for i = #overrideHistory, 1, -1 do
        if now - overrideHistory[i] > 2000 then
            table.remove(overrideHistory, i)
        end
    end

    if #overrideHistory >= OVERRIDE_LIMIT then
        return false
    end

    table.insert(overrideHistory, now)
    return true
end

function playSound(path, looped)
    if not overrideLimiter() then return false end
    return safeCreateSound(path, nil, nil, nil, nil, 1, localPlayer)
end

function playSound3D(path, x, y, z, looped)
    if not overrideLimiter() then return false end
    return safeCreateSound(path, x, y, z, 120, 1, localPlayer)
end


addEventHandler("onClientPlayerWeaponFire", root, function(weapon, ammo, ammoInClip, hx, hy, hz)
    safeCreateSound("components/weap/fire.wav", hx, hy, hz, 120, 1, source)
end)


local soundSpamCount = 0
local lastSoundTick = 0

local _playSound = playSound
function playSound(path, looped)
    triggerServerEvent("soundAbuseDetect", localPlayer)
    return _playSound(path, looped)
end

local _playSound3D = playSound3D
function playSound3D(path, x, y, z, looped)
    triggerServerEvent("soundAbuseDetect", localPlayer)
    return _playSound3D(path, x, y, z, looped)
end

-- Silah sesi
addEventHandler("onClientPlayerWeaponFire", root, function()
    triggerServerEvent("soundAbuseDetect", localPlayer)
end)



local soundCount = 0

function safePlaySound(path)
    soundCount = soundCount + 1

    if soundCount > 5 then
        outputDebugString("Sound spam blocked!", 1)
        return
    end

    playSound(path)
end

setTimer(function()
    local player = localPlayer

    local admin = getElementData(player, "adminlevel") or 0
    local gmDuty = getElementData(player, "gmduty") or 0
    local cctv = getElementData(player, "mdc:cctv") or false

    if admin > 0 or gmDuty == 1 or cctv then 
        return 
    end

    local dead = getElementData(player, "dead")

    if dead and dead ~= 0 then
        return
    end

    if getElementInterior(player) ~= 0 then return end
    if getElementDimension(player) ~= 0 then return end

    local x, y, z = getElementPosition(player)
    local vehicle = getPedOccupiedVehicle(player)

    if isElementInWater(player) then
        if z < -50 then
            triggerServerEvent("antiCheat:deepwater", player, z)
        end
        return
    end

    if z < -10 then
        triggerServerEvent("antiCheat:underground", player, z)
        return
    end

    local groundZ = getGroundPosition(x, y, z)

    if groundZ then
        local diff = z - groundZ

        if diff > 15 and not vehicle then
            triggerServerEvent("antiCheat:air", player, z, groundZ, diff)
        end
    end

end, 8000, 0)

local lastReport = 0

local function isOnFire()
    if isElementOnFire then
        return isElementOnFire(localPlayer)
    end
    return isElementOnFire(localPlayer)
end

local function setFire(state)
    if setElementOnFire then
        setElementOnFire(localPlayer, state)
    else
        setElementOnFire(localPlayer, state)
    end
end

local function report()
    local t = getTickCount()
    if t - lastReport < 3000 then return end
    lastReport = t
    triggerServerEvent("fireAC:reportBurn", localPlayer)
end

addEvent("fireAC:forceExtinguish", true)
addEventHandler("fireAC:forceExtinguish", root, function()
    setFire(false)
end)

addEventHandler("onClientPlayerDamage", localPlayer, function(attacker, weapon)
    if weapon == 37 or weapon == 18 or isOnFire() then
        cancelEvent()
        setFire(false)
        report()
    end
end)

setTimer(function()
    if isOnFire() then
        setFire(false)
        report()
    end
end, 250, 0)

