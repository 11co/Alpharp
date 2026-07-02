local train = {}
addEvent('al_train > startMission', true)
addEventHandler('al_train > startMission', root, 
    function()
        local vehicle = getPedOccupiedVehicle(localPlayer)
        if vehicle then
            vehicle_model = getElementModel(vehicle)
            if vehicle_model == config.train_model then
                if getElementData(localPlayer, 'train_active') then
                    if getPedOccupiedVehicleSeat(localPlayer) == 0 then
                        setElementData(localPlayer, 'train_load', true)
                        train.createdMarkers = {}
                        train.activeMarker = 0
                        updateRoute()
                        addEventHandler('onClientMarkerHit', resourceRoot, routeMarkersHit)
                        exports.infobox:addBox('info', 'Başarıyla yük alındı, emniyet kemerinizi takın.')
                    end
                end
            end
        end
    end
)

function updateRoute()
    train.activeMarker = train.activeMarker + 1
    for index, value in ipairs(config.route) do
        if index == train.activeMarker then
            if not value[4] then
                marker = createMarker(value[1], value[2], value[3], 'checkpoint', 7, 255,0,0, 255)
                table.insert(train.createdMarkers, {marker, 'normal'})
            elseif value[4] then
                marker = createMarker(value[1], value[2], value[3], 'checkpoint', 7, 0,255,0, 255)
                table.insert(train.createdMarkers, {marker, 'finish'})
            end
        end
    end
end

function routeMarkersHit(hitPlayer, matchingDimension)
    if hitPlayer == localPlayer then
        hitVehicle = getPedOccupiedVehicle(localPlayer)
        if hitVehicle then
            hitVehicleModel = getElementModel(hitVehicle)
            if hitVehicleModel == config.train_model then
                for index, value in ipairs(train.createdMarkers) do
                    if source == value[1] then
                        if value[2] == 'normal' then
                            destroyElement(source)
                            table.remove(train.createdMarkers, index)
                            updateRoute()
                            triggerServerEvent('al_train > train', localPlayer, localPlayer, 'routeMoney')
                        elseif value[2] == 'finish' then
                            destroyElement(source)
                            table.remove(train.createdMarkers, index)
                            triggerServerEvent('al_train > train', localPlayer, localPlayer, 'finishMoney')
                            setElementData(localPlayer, 'train_load', true)
                            train.createdMarkers = {}
                            train.activeMarker = 0
                            updateRoute()
                            exports.infobox:addBox('info', 'Başarıyla yük alındı, emniyet kemerinizi takın.')
                        end
                    end
                end
            end
        end
    end
end

function cancelJob()
    for index, value in ipairs(train.createdMarkers) do
        if isElement(value[1]) then
            destroyElement(value[1])
        end
    end
    setElementData(localPlayer, 'train_load', nil)
    removeEventHandler('onClientMarkerHit', resourceRoot, routeMarkersHit)
    triggerServerEvent("al_train > exitVehicle", localPlayer, localPlayer)
end

addEventHandler('onClientVehicleStartEnter', getRootElement(), 
    function(thePlayer, seat, door)
        if thePlayer == localPlayer and seat ~= 0 then
            local vehicleModel = getElementModel(source)
            if vehicleModel == config.train_model then
                cancelEvent()
            end
        end
    end
)

addEventHandler('onClientVehicleStartExit', getRootElement(), 
    function(thePlayer, seat)
        if thePlayer == localPlayer then
            local vehicleModel = getElementModel(source)
            if vehicleModel == config.train_model then
                cancelJob()
            end
        end
    end
)

setElementData(localPlayer, 'train_active', nil)