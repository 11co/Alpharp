local markers = {
    { 2458.34375, -2075.6318359375, 13.546875 },
}

local defaultServiceMarker = { 2442.1923828125, -2079.00390625, 13.546875 }

local MAX_HIT_DIST = 12
local hittingData

local repairing = false
local remainingSeconds = 0
local repairTimer

function getOnlineMechanicCount()
    local players = {}

    for _, player in ipairs(getElementsByType("player")) do
        if getElementData(player, "job") == MECHANIC_JOB_ID then
            table.insert(players, player)
        end
    end

    return players
end

addEventHandler('onClientResourceStart', resourceRoot, function()
    for _, data in ipairs(markers) do
        local x, y, z = unpack(data)
        local marker = createMarker(x, y, z - 2.1, 'cylinder', 3, 87, 101, 116, 75)

        addEventHandler('onClientMarkerHit', marker, function(hitElement, matchingDimension)
            if hittingData then
                return false
            end

            if hitElement == localPlayer and tonumber(localPlayer:getData('job')) == MECHANIC_JOB_ID then
                outputChatBox(">> Şimdi araçtan inin ve kaputa yaklaşın.", 225, 225, 225, true)
            end

            hitElement = hitElement.vehicle
            if matchingDimension and hitElement and hitElement.type == 'vehicle' then
                hittingData = {
                    vehicle = hitElement,
                    marker = source,
                    itself = false
                }
            end
        end)

        addEventHandler('onClientMarkerLeave', marker, function(leaveElement, matchingDimension)
            leaveElement = leaveElement.vehicle
            if matchingDimension and leaveElement and leaveElement.type == 'vehicle' then
                hittingData = nil
            end
        end)
    end

    local defaultServiceMarker = createMarker(defaultServiceMarker[1], defaultServiceMarker[2], defaultServiceMarker[3] - 2.1, 'cylinder', 3, 87, 101, 116, 75)

    addEventHandler('onClientMarkerHit', defaultServiceMarker, function(hitElement, matchingDimension)
        if hittingData then
            return false
        end

        hitSource = hitElement
        hitElement = hitElement.vehicle
        if matchingDimension and hitElement and hitElement.type == 'vehicle' then
            local mechanicCount = getOnlineMechanicCount()
            if #mechanicCount ~= 0 and hitSource == localPlayer then
                --outputChatBox('Sunucuda aktif mekanikçi var, ona gitmeniz gerekir.', 255, 0, 0)
                -- return false
            end

            if hitElement == localPlayer and tonumber(localPlayer:getData('job')) == MECHANIC_JOB_ID then
                outputChatBox(">> Şimdi araçtan inin ve kaputa yaklaşın.", 225, 225, 225, true)
            end
            
            hittingData = {
                vehicle = hitElement,
                marker = source,
                itself = true
            }
        end
    end)

    addEventHandler('onClientMarkerLeave', defaultServiceMarker, function(leaveElement, matchingDimension)
        leaveElement = leaveElement.vehicle
        if matchingDimension and leaveElement and leaveElement.type == 'vehicle' then
            hittingData = nil
        end
    end)
end)

setTimer(function()
    if not hittingData then
        return false
    end

    local itself = hittingData.itself
    local hitDistance = MAX_HIT_DIST

    if not itself then
        if tonumber(localPlayer:getData('job')) ~= MECHANIC_JOB_ID then
            return false
        end

        if localPlayer.vehicle then
            return false
        end
    else
        hitDistance = 8
    end

    local fontRegular = exports.fonts:getFont('Roboto', 11)

    local vehicle = hittingData.vehicle

    local remaining_service = tonumber(vehicle:getData('remaining_service')) or 0
    local x, y, z = getVehicleComponentPosition(vehicle, 'bonnet_dummy', 'world')


    if getVehicleType(vehicle) ~= 'Automobile' or not x or not y or not z then
        x, y, z = getElementPosition(vehicle)
    end

    if x and y and z then


        local distance = getDistanceBetweenPoints3D(x, y, z, localPlayer.position)

        if distance >= hitDistance then
            -- iprint(distance, hitDistance)
            return false
        end

        x, y = getScreenFromWorldPosition(x, y, z - 0.5)

        if remaining_service ~= 0 then
            dxDrawText('Aracın henüz servis zamanı gelmedi.', x + 1, y + 1, x + 1, y + 1, tocolor(15, 15, 15), 1, fontRegular, 'center', 'center')
            dxDrawText('Aracın henüz servis zamanı gelmedi.', x, y, x, y, tocolor(255, 255, 255), 1, fontRegular, 'center', 'center')
            return false
        end

        local serviceCost = getVehicleServiceCost(vehicle)
        if itself then
            serviceCost = serviceCost * 2
        end
        local hasMoney = exports.global:hasMoney(localPlayer, serviceCost)

        if not hasMoney then
            dxDrawText('Aracın servisini yapmak için yeterli paran yok.', x + 1, y + 1, x + 1, y + 1, tocolor(15, 15, 15), 1, fontRegular, 'center', 'center')
            dxDrawText('Aracın servisini yapmak için yeterli paran yok.', x, y, x, y, tocolor(255, 255, 255), 1, fontRegular, 'center', 'center')
            return false
        end

        local price = exports.global:formatMoney(serviceCost) .. ' TL'
        local buttonText = repairing and 'Bakım yapılıyor (' .. remainingSeconds .. ')' or 'Servisi Başlat (' .. price .. ')'

        local textWidth = dxGetTextWidth(buttonText, 1, fontRegular) + 30

        local button = drawButton(buttonText, x - textWidth / 2, y, textWidth, 30, color(87, 101, 116), color(222, 223, 224), fontRegular)

        vehicle:setFrozen(repairing)
        if button.clicked and not repairing then
            repairing = true
            if not itself then
                triggerServerEvent('mechanic.setState', resourceRoot, vehicle, 0, 1)
            end
            localPlayer:setFrozen(true)
            remainingSeconds = math.random(10, 15)
            repairTimer = setTimer(function()
                remainingSeconds = remainingSeconds - 1

                if remainingSeconds <= 0 then
                    remainingSeconds = 0
                    repairing = false
                    killTimer(repairTimer)
                    repairTimer = nil

                    local hasMoney = exports.global:hasMoney(localPlayer, serviceCost)
                    if not hasMoney then
                        outputChatBox('Aracın servisini yapmak için yeterli paran yok.', 255, 0, 0)
                        triggerServerEvent('mechanic.setState', resourceRoot, vehicle, 0, 0)
                        localPlayer:setFrozen(false)
                        return false
                    end

                    if not itself then
                        triggerServerEvent('mechanic.setState', resourceRoot, vehicle, 0, 0)
                    end
                    localPlayer:setFrozen(false)
                    triggerServerEvent('mechanic.repair', resourceRoot, localPlayer, vehicle, serviceCost)
                end
            end, 1000, 0)
        end
    end
end, 0, 0)

setTimer(function()
    local vehicle = getPedOccupiedVehicle(localPlayer)
    if vehicle then
        local vehicleController = getVehicleController(vehicle)
        if vehicleController == localPlayer then
            local vehicleFaction = tonumber(vehicle:getData('faction')) or 0
            local remaining_service = getElementData(vehicle, "remaining_service") or 1
            local owner = tonumber(vehicle:getData('owner')) or 0
            local job = tonumber(localPlayer:getData('job')) or 0

            if vehicleFaction == 1 or vehicleFaction == 2 or vehicleFaction == 3 or owner <= 0 or job > 0 then
                return false
            end

            if vehicle.model == 515 then
                return false
            end

            if remaining_service == 0 then
                outputChatBox(">> #ffffffAraç servis süreniz dolmuştur. Lütfen aracınızı mekaniğe bakıma götürün.", 255, 0, 0, true)
                triggerServerEvent("onServerVehicleEngineStateChange", localPlayer, vehicle, false)
            end
        end
    end
end, 1000 * 60 * 2, 0)