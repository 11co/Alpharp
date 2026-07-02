---------------------------------------
-- GUVENLI KAMU CLIENT
---------------------------------------

local jail = {}
local publicMarker = nil
local backCheckTimer = nil

local w, h = 250, 45
local x, y = (screen.x - w) / 2, 45

local function stopBackCheck()
    if isTimer(backCheckTimer) then
        killTimer(backCheckTimer)
    end
    backCheckTimer = nil
end

local function checkPublicJailBounds()
    if not jail.active then
        stopBackCheck()
        return
    end

    local px, py, pz = getElementPosition(localPlayer)
    if getDistanceBetweenPoints3D(1911.14, -1400.51, 14.57, px, py, pz) > 65 then
        triggerServerEvent("publicServer.back", localPlayer)
    end
end

local function startBackCheck()
    stopBackCheck()
    backCheckTimer = setTimer(checkPublicJailBounds, 1000, 0)
    checkPublicJailBounds()
end

function renderCounter()
    if not jail.active then return end

    local lastJail = getElementData(localPlayer, "public.jail") or 0

    roundedRectangle("background", x, y, w, h, tocolor(35, 35, 35, 225), 0, "cross")
    dxDrawText(lastJail.." adet kaldi", 0, y + 10, screen.x, _, tocolor(200, 35, 35, 225), 1, fonts.medium_14, "center")
    dxDrawText("Checkpointleri gecerek cezani tamamlayabilirsin.", 0, y + 61, screen.x, _, tocolor(255, 255, 255, 255), 1, fonts.medium_12, "center")
end

addEvent("publicClientStart", true)
addEventHandler("publicClientStart", root, function()
    if jail.active then return end

    jail.active = true
    setElementData(localPlayer, "toggleHuds", true)
    addEventHandler("onClientRender", root, renderCounter)
    startBackCheck()
end)

addEvent("publicClientStop", true)
addEventHandler("publicClientStop", root, function()
    jail.active = false
    setElementData(localPlayer, "toggleHuds", false)
    removeEventHandler("onClientRender", root, renderCounter)
    stopBackCheck()
end)

addEvent("publicClientCreateMarker", true)
addEventHandler("publicClientCreateMarker", root, function(x, y, z)
    if isElement(publicMarker) then
        destroyElement(publicMarker)
    end

    publicMarker = createMarker(x, y, z - 1, "checkpoint", 2, 255, 0, 0, 255)
    setElementInterior(publicMarker, getElementInterior(localPlayer))
    setElementDimension(publicMarker, getElementDimension(localPlayer))

    addEventHandler("onClientMarkerHit", publicMarker, function(hitPlayer)
        if hitPlayer ~= localPlayer then return end

        destroyElement(publicMarker)
        publicMarker = nil

        triggerServerEvent("publicMarkerHit", localPlayer)
    end)
end)

---------------------------------------
-- MARKER SAHIBI DEGILSE GORUNMEZ
---------------------------------------

local function updatePublicMarkerVisibility(marker)
    if not isElement(marker) or getElementType(marker) ~= "marker" then return end

    local owner = getElementData(marker, "public.owner")
    if owner then
        setElementAlpha(marker, owner == localPlayer and 255 or 0)
    end
end

addEventHandler("onClientElementDataChange", root, function(dataName)
    if dataName == "public.owner" then
        updatePublicMarkerVisibility(source)
    end
end)

addEventHandler("onClientElementStreamIn", root, function()
    updatePublicMarkerVisibility(source)
end)

addEventHandler("onClientResourceStart", resourceRoot, function()
    for _, marker in ipairs(getElementsByType("marker")) do
        updatePublicMarkerVisibility(marker)
    end

    triggerServerEvent("publicClientReady", localPlayer)
end)

---------------------------------------
-- INPUT BLOCK
---------------------------------------

local blockedKeys = {
    w = true, a = true, s = true, d = true,
    space = true, lshift = true,
    t = true, b = true, m = true, u = true, g = true,
    tab = true, mouse_wheel_down = true, mouse_wheel_up = true,
}

addEventHandler("onClientKey", root, function(key, press)
    if press and (getElementData(localPlayer, "public.jail") or 0) > 0 then
        if not blockedKeys[key] then cancelEvent() end
    end
end)

---------------------------------------
-- DAMAGE BLOCK
---------------------------------------

addEventHandler("onClientPlayerDamage", localPlayer, function()
    if (getElementData(localPlayer, "public.jail") or 0) > 0 then
        cancelEvent()
    end
end)
