local hornVehicle = {}

function customHorn()
    local vehicle = getPedOccupiedVehicle(localPlayer)
    triggerServerEvent("playHornSound", localPlayer, vehicle)
end

function customHornOn ( key, keyState )
    if ( keyState == "down" ) then
        local vehicle = getPedOccupiedVehicle(localPlayer)
        if getPedOccupiedVehicleSeat(localPlayer) == 0 then
            triggerServerEvent("playHornSound", localPlayer, vehicle)
        end
    end
end

function customHornOff ( key, keyState )
    if ( keyState == "up" ) then
        local vehicle = getPedOccupiedVehicle(localPlayer)
        if getPedOccupiedVehicleSeat(localPlayer) == 0 then
            triggerServerEvent("playHornSound", localPlayer, vehicle)
        end
    end
end

function hornKey(state)
    if state then -- eğer ki true ise yeni oluşturacak.
        if not getKeyBoundToFunction(customHornOn) then
            bindKey("h", "down", customHornOn)
            bindKey("h", "up", customHornOff)
            toggleControl('horn', false)
        end
    else
        if getKeyBoundToFunction(customHornOn) then
            toggleControl( 'horn', true ) 
            unbindKey("h", "down", customHornOn)
            unbindKey("h", "up", customHornOff)
        end
    end
end
 
addEventHandler("onClientVehicleEnter", getRootElement(),function(thePlayer, seat)
    if localPlayer == thePlayer then
        if tonumber(getElementData(source, "tuning.horn") or 0) >= 1 then
            hornKey(true)
        end
    end
end)

addEventHandler("onClientResourceStart", resourceRoot, function()
    local vehicle = getPedOccupiedVehicle(localPlayer)
    if vehicle then
        if tonumber(getElementData(vehicle, "tuning.horn") or 0) >= 1 then
            hornKey(true)
        end
    end
end)

addEventHandler("onClientVehicleExit", getRootElement(), function(thePlayer, seat)
    if localPlayer == thePlayer then
        hornKey(false)
    end
end)

function playHornSoundClient(soundPath)
    if not (hornVehicle[source]) then
        local x,y,z = getElementPosition(source)
        hornVehicle[source] = playSound3D(soundPath, x, y, z, true)
        setElementInterior(hornVehicle[source], getElementInterior(source))
        setElementDimension(hornVehicle[source], getElementDimension(source))
        attachElements(hornVehicle[source], source)
        setSoundMinDistance(hornVehicle[source], 1)
        setSoundMaxDistance(hornVehicle[source], 25)
    elseif (hornVehicle[source]) then
        stopSound(hornVehicle[source])
        hornVehicle[source] = nil
    end
end
addEvent("playHornSoundClient", true)
addEventHandler ( "playHornSoundClient", getRootElement(), playHornSoundClient )