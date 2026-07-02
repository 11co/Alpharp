-- okarosa
localPlayer = getLocalPlayer()
local debugGateDistance = false

function clickOnGate(button, state, absX, absY, wx, wy, wz, element)
    if (element) and (getElementType(element) == "object") and (button == "left") and (state == "down") then
        local isGate = getElementData(element, "gate")
        if isGate then
            if (canPlayerReachGate(element, localPlayer, debugGateDistance)) then
                triggerServerEvent("gate:trigger", element)
            end
        end
    end
end
addEventHandler("onClientClick", getRootElement(), clickOnGate, true)

addCommandHandler("gate", function(cmd, ...)
    local password = table.concat({...}, " ")

    -- En yakın gate'i bul
    local px, py, pz = getElementPosition(localPlayer)
    local nearestGate = nil
    local nearestDist = 10 -- kapıya yaklaşma sınırı

    for _, gate in ipairs(getElementsByType("object")) do
        if getElementData(gate, "gate") then
            local gx, gy, gz = getElementPosition(gate)
            local dist = getDistanceBetweenPoints3D(px, py, pz, gx, gy, gz)
            if dist < nearestDist then
                nearestGate = gate
                nearestDist = dist
            end
        end
    end

    if not nearestGate then
        outputChatBox("Yakınında bir gate yok.", 255, 0, 0)
        return
    end

    triggerServerEvent("gate:trigger", nearestGate, password)
end)

function canPlayerReachGate(theGate, thePlayer, printDistance)
    if thePlayer and isElement(thePlayer) and theGate and isElement(theGate) then
        if getElementDimension(thePlayer) ~= getElementDimension(theGate) or getElementInterior(thePlayer) ~= getElementInterior(theGate) then
            return false
        end

        local distance = getGateTriggerDistance(theGate, thePlayer)
        if distance > 0 then
            local x, y, z = getElementPosition(thePlayer)
            local wx, wy, wz = getElementPosition(theGate)
            if printDistance then
                outputChatBox("realDistance=" .. tostring(math.ceil(getDistanceBetweenPoints3D(x, y, z, wx, wy, wz))) .. " triggerDistance=" .. tostring(distance))
            end
            --outputDebugString("realDistance="..tostring(getDistanceBetweenPoints3D(x, y, z, wx, wy, wz)).." triggerDistance="..tostring(distance))
            if (getDistanceBetweenPoints3D(x, y, z, wx, wy, wz) <= distance) then
                return true
            end
        else
            --outputDebugString("triggerDistance is 0")
        end
    end
    return false
end

function getGateTriggerDistance(theGate, thePlayer)
    local isGate = getElementData(theGate, "gate")
    if isGate == true then
        if thePlayer and isElement(thePlayer) and isPedInVehicle(thePlayer) then
            local customTriggerDistance = getElementData(theGate, "gate:triggerDistanceVehicle")
            if customTriggerDistance then
                customTriggerDistance = tonumber(customTriggerDistance) or 20
                return customTriggerDistance
            end
            return 20
        else
            local customTriggerDistance = getElementData(theGate, "gate:triggerDistance")
            if customTriggerDistance then
                customTriggerDistance = tonumber(customTriggerDistance) or 5
                return customTriggerDistance
            end
            return 5
        end
    end
    return 0
end

function godebug(cmd)
    if debugGateDistance then
        outputChatBox("Hiding gate distance.")
    else
        outputChatBox("Click a gate to get the distance.")
    end
    debugGateDistance = not debugGateDistance
end
addCommandHandler("showgatedistance", godebug)
