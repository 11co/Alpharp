function getVehicleRPM(vehicle)
    local vehicleRPM = 0
    if (vehicle) then
        if (getVehicleEngineState(vehicle) == true) then
            if getVehicleCurrentGear(vehicle) > 0 then
                vehicleRPM = math.floor(((getElementSpeed(vehicle, 'km/h') / getVehicleCurrentGear(vehicle)) * 160) + 0.5)
                if (vehicleRPM < 650) then
                    vehicleRPM = math.random(650, 750)
                elseif (vehicleRPM >= 9000) then
                    vehicleRPM = math.random(9000, 9900)
                end
            else
                vehicleRPM = math.floor((getElementSpeed(vehicle, 'km/h') * 160) + 0.5)
                if (vehicleRPM < 650) then
                    vehicleRPM = math.random(650, 750)
                elseif (vehicleRPM >= 9000) then
                    vehicleRPM = math.random(9000, 9900)
                end
            end
        else
            vehicleRPM = 0
        end

        return tonumber(vehicleRPM)
    else
        return 0
    end
end

function getElementSpeed(theElement, unit)
    assert(isElement(theElement), 'Bad argument 1 @ getElementSpeed (element expected, got ' .. type(theElement) .. ')')
    local elementType = getElementType(theElement)
    assert(elementType == 'player' or elementType == 'ped' or elementType == 'object' or elementType == 'vehicle' or elementType == 'projectile', 'Invalid element type @ getElementSpeed (player/ped/object/vehicle/projectile expected, got ' .. elementType .. ')')
    assert((unit == nil or type(unit) == 'string' or type(unit) == 'number') and (unit == nil or (tonumber(unit) and (tonumber(unit) == 0 or tonumber(unit) == 1 or tonumber(unit) == 2)) or unit == 'm/s' or unit == 'km/h' or unit == 'mph'), 'Bad argument 2 @ getElementSpeed (invalid speed unit)')
    unit = unit == nil and 0 or ((not tonumber(unit)) and unit or tonumber(unit))
    local mult = (unit == 0 or unit == 'm/s') and 50 or ((unit == 1 or unit == 'km/h') and 180 or 111.84681456)
    return (Vector3(getElementVelocity(theElement)) * mult).length
end


als = {
    [400] = {  -- rotasyon ayarlandıktan sonra ayarlanacak
		  {-0.3, -2.45, -0.35},
        {0.5, -2.45, -0.35},
    },
    [401] = { 
		{0.45, -2.3, -0.30},
        {-0.45, -2.3, -0.30},
    },
    [404] = { 
		{-0.5, -2.45, -0.35},
    },
    [405] = { 
		{-0.585, -2.65, -0.30},
    },
    [410] = { 
		{0.45, -2.20, -0.35},
    },
    [411] = { 
		{0.58, -2.3, -0.47},
        {0.68, -2.3, -0.47},
        {-0.58, -2.3, -0.47},
        {-0.68, -2.3, -0.47},
    },
    [415] = { 
		{0.5, -2.45, -0.35},
    },
    [418] = { 
		{-0.6, -2.7, -0.5},
    },
    [420] = { 
		{0.65, -2.45, -0.5},
    },
    [421] = { 
		{0.7, -2.8, -0.45},
        {-0.7, -2.8, -0.45},
    },
    [422] = {  -- bu araçta tuning çalışmadığı için yapılmadı
		  {0.5, -2.45, -0.35},
    },
    [429] = { 
		{0.7, -2.45, -0.35},
        {-0.7, -2.45, -0.35},
    },
    [434] = { 
		{0.23, -2.5, 0.2},
        {0.13, -2.5, 0.2},
        {-0.23, -2.5, 0.2},
        {-0.13, -2.5, 0.2},
    },
    [436] = {
		  {0.62, -2.6, 0.1},
		  {0.7, -2.6, 0.1},
    },
    [439] = { 
		  {-0.63, -2.5, -0.5},
    },

    [445] = { 
		  {0.58, -2.6, -0.26},
        {-0.58, -2.6, -0.26},
    },

    [451] = { 
		{0.4, -2.6, -0.3},
        {-0.4, -2.6, -0.3},
    },

    [458] = { 
		  {0.6, -2.7, -0.35},
    },

    [470] = { 
		  {0.6, -2.25, -0.5},
    },
    [477] = { 
		  {-0.53, -2.55, -0.58},
        {-0.63, -2.55, -0.58},
    },

    [480] = { 
		  {0.52, -2.15, -0.35},
        {-0.52, -2.15, -0.35},
    },

    [494] = { 
		    {0.62, -2.35, -0.28},
        {0.77, -2.35, -0.28},
        {-0.62, -2.35, -0.28},
        {-0.77, -2.35, -0.28},
    },

    [495] = { 
		{0.25, -2.4, -0.3},
        {-0.25, -2.4, -0.3},
    },
    [496] = { 
		{-0.65, -2.45, -0.15},
    },
    [502] = { 
		{0.55, -2.45, -0.28},
        {-0.55, -2.45, -0.28},
    },
    [503] = { 
		{0.08, -2.4, -0.3},
        {-0.08, -2.4, -0.3},
    },
    [516] = { 
		{0.45, -2.6, -0.4},
    },

    [526] = { 
		{0.65, -2.8, -0.3},
        {-0.65, -2.8, -0.3},
    },
    [527] = { 
		{-0.48, -2.45, -0.35},
    },
    [529] = { 
		{0.6, -2.35, -0.45},
    },
    [533] = { 
		{0.55, -2.4, -0.3},
        {0.65, -2.4, -0.3},
        {-0.55, -2.4, -0.3},
        {-0.65, -2.4, -0.3},
    },
    [540] = { 
		{0.55, -2.8, -0.3},
        {0.7, -2.8, -0.3},
        {-0.55, -2.8, -0.3},
        {-0.7, -2.8, -0.3},
    },
    [541] = { 
		{0, -2.8, -0.3},
    },
    [546] = { 
		{0, -2.4, -0.5},
        {0.15, -2.4, -0.5},
        {-0.15, -2.4, -0.5},
    },
    [547] = { 
		{0.65, -2.60, -0.35},
        {0.75, -2.60, -0.35},
    },
    [550] = { 
		{0.53, -2.9, -0.4},
        {0.65, -2.9, -0.4},
        {-0.53, -2.9, -0.4},
        {-0.65, -2.9, -0.4},
    },
    [551] = { 
		{0.53, -2.45, -0.25},
        {0.65, -2.45, -0.25},
        {-0.53, -2.45, -0.25},
        {-0.65, -2.45, -0.25},
    },
    [555] = { 
		{0.1, -2.35, -0.4},
        {0.25, -2.35, -0.4},
        {-0.1, -2.35, -0.4},
        {-0.25, -2.35, -0.4},
    },
    [558] = { 
		{0.3, -2.75, -0.5},
        {0.4, -2.75, -0.5},
        {-0.3, -2.75, -0.5},
        {-0.4, -2.75, -0.5},
    },
    [560] = { 
		{0.5, -2.45, -0.35},
		{-0.5, -2.45, -0.35},
    },
    [561] = { 
		{0.5, -2.6, -0.35},
        {-0.5, -2.6, -0.35},
    },
    [567] = { 
		{0.85, -2.9, -0.7},
        {-0.85, -2.9, -0.7},
    },
    [579] = { 
		{0.55, -2.3, -0.2},
        {0.45, -2.3, -0.2},
        {-0.55, -2.3, -0.2},
        {-0.45, -2.3, -0.2},
    },
    [585] = { 
		{0.51, -2.6, -0.38},
        {0.61, -2.6, -0.38},
        {-0.51, -2.6, -0.38},
        {-0.61, -2.6, -0.38},
    },
    [587] = { 
		{0.62, -2.45, -0.54},
        {-0.62, -2.45, -0.54},
    },
    [602] = { 
		{0.05, -2.55, -0.4},
        {-0.05, -2.55, -0.4},
    },
    [603] = { 
		{0.4, -2.45, -0.3},
        {-0.4, -2.45, -0.3},
    },
}

sound = false
popcorn = false
effects = {}
bindKey('w', 'up',    
    function()
        local vehicle = getPedOccupiedVehicle(localPlayer)
        if vehicle then
            local blow = getElementData(vehicle, 'tuning.blowOff') or 0
            local fireKit = getElementData(vehicle, 'tuning.fireKit') or 0
            local engine = getElementData(vehicle, 'engine.state') or 0

            rpm = getVehicleRPM(vehicle) or 0
            random = math.random(1,5)
            
            if rpm > 5000 then
                if blow == 1 then
                    sound = playSound('sounds/turbo1.wav')
                    setSoundVolume(sound, 0.1)
                end

                if random == 1 then
                    if fireKit == 1 then
                        triggerServerEvent('blow -> server', localPlayer, vehicle, 'high')
                    end
                end
            elseif rpm > 2000 or rpm < 5000 then
                if random == 1 then
                    if fireKit == 1 then
                        triggerServerEvent('blow -> server', localPlayer, vehicle, 'low')
                    end
                end
            end

        end
    end
)

addEventHandler("onClientPreRender", root, function()

    for ef, offset in pairs(effects) do 
        if offset['vehicle'] and isElement(offset['vehicle']) then
            local rx, ry, rz = getElementRotation(offset['vehicle'])
            if isElement(ef) then 
                local ox, oy, oz = getPositionFromElementOffset(offset['vehicle'], offset[1], offset[2], offset[3])
                setElementPosition(ef, ox, oy, oz)
                setElementRotation(ef, offset[4]-rx, offset[5]-ry, offset[6]-rz)
            end
        end
    end 

end)


function blowTriggerClient(vehicle, state)
    local engine = getElementData(vehicle, 'engine.state') or 0
    local x, y, z = getElementPosition(vehicle)
    local model = getElementModel(vehicle)
    if state == 'high' then 
        for _, offset in ipairs((als[model] or {})) do
            local ef = createEffect("gunflash", x, y, z, 0, 0, 0) 
            setEffectSpeed(ef, 0.7) 
            setEffectDensity(ef, 2)
            effects[ef] = {offset[1], offset[2], offset[3], 90, 0, 180, ['vehicle'] = vehicle}
            setTimer(function() effects[ef] = nil end, 2000, 1)
            if (engine >= 4) or donateVehicles[model] then
                popcorn = playSound3D('sounds/als'..math.random(3)..'.wav', x, y, z)
                setElementInterior(popcorn, getElementInterior(source))
                setElementDimension(popcorn, getElementDimension(source))
                attachElements(popcorn, vehicle)
                setSoundMinDistance(popcorn, 1)
                setSoundMaxDistance(popcorn, 25)
            end
        end
    else
        for _, offset in ipairs((als[model] or {})) do
            local ef = createEffect("gunflash", x, y, z, 0, 0, 0) 
            setEffectSpeed(ef, 0.2) 
            setEffectDensity(ef, 1)
            effects[ef] = {offset[1], offset[2], offset[3], 90, 0, 180, ['vehicle'] = vehicle} 
            setTimer(function() effects[ef] = nil end, 2000, 1)
        end 
    end
end
addEvent("blow -> client", true)
addEventHandler("blow -> client", getRootElement(), blowTriggerClient)