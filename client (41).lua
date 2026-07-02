local tuning = {
    anim = {},
    history = {},
    values = {
       {'', 0, 0, 'Kaporta Boyası', 'color',},
        {'', -4, 0, 'Performans & Motor', 'engine', 
            {
                {'STAGE0', 0, 0},
                {'STAGE1', 1, 1000000},
                {'STAGE2', 2, 2000000},
                {'STAGE3', 3, 4000000},
                {'STAGE4', 4, 6000000},
                {'STAGE5', 5, 8000000},
            },
            ['camera'] = { 'bonnet_dummy', 90, 15, 6, true },
        },
        {'', -2, 0, 'Benzin Depo Boyutu', 'fuel', 
            {
                {'Depo %100', 0, 0},
                {'Depo %150', 1, 1000000},
                {'Depo %200', 2, 2000000},
                {'Depo %300', 3, 3000000},
                {'Depo %400', 4, 4000000},
                {'Depo %500', 5, 5000000},
            },
            ['camera'] = { 'bonnet_dummy', 90, 15, 6, true },
        },
        {'', -2, 0, 'Görünüş', 'details',   
            {
                {'', 0,0, 'Ön Tampon', 14, ['camera'] = { 'bump_front_dummy', 130, 10, 6 }},
                {'', 0,0, 'Arka Tampon', 15, ['camera'] = { 'door_lf_dummy', -85, 3, 8 }},
                {'', 0,0, 'Kaput', 0},
                {'', -3,0, 'Egzoz', 13, ['camera'] = { 'door_lf_dummy', -85, 3, 8 }},
                {'', 0,0, 'Rüzgarlık', 2, ['camera'] = { 'boot_dummy', -65, 15, 8 }},
                {'', -2,0, 'Marşpiyel', 3, ['camera'] = { 'ug_wing_right', 65, 3, 4 }},
                {'', 2,0, 'Hava Deflektörü', 7},
            }
        },
        {'', -2, 0, 'Ekstralar', 'extras',
            {
                {'', 2,0, 'Neon', ['camera'] = {'chassis_dummy', 0, 3, 10}}, 
                {'', -1,0, 'Kelebek Kapı'},
                {'', 0,0, 'Havalı Korna'},
                {'', 0,0, 'Blow Off'},
                {'', 0,0, 'Fire Kit'},
                {'', -1,0, 'Nitro'},
                -- {'', 0,0, 'Hidrolik', 9},
            }
        },
        {'', -2, 0, 'Lastik', 'tires',
            {
                {'', 0,0, 'Çekiş'},
                {'', 0,0, 'Kurşun Geçirmez Lastikler', ['camera'] = {'wheel_rb_dummy', 60, 10, 4}},
                {'', 0,0, 'Air Ride'},
                {'', 0,0, 'Dönüş Açısı', ['camera'] = {'bump_front_dummy', 105, 5, 5, true}},
                {'', 0,0, 'Jantlar', ['camera'] = {'chassis_dummy', 0, 3, 10}}, 
            }
        },
        {'', -2, 0, 'Teker Ayarları', 'tires_settings', ['camera'] = {'chassis_dummy', 0, 3, 10}},
        {'', -2, 0, 'Süspansiyon Ayarları', 'suspansion_settings', ['camera'] = {'chassis_dummy', 0, 3, 10}}
    },

    active_car = false,
    category_selected = 0,
    tuning_selected = 0,
    car_name = '',
    savedVehicleColors = {['all'] = false, ['headlight'] = false},
    currentRow = 0,
    maxShowing = 7,
    select_tire_side = 'front',
    select_suspansion_side = 'front',
    select_tire_size = 0,
}

local cameraSettings = {}
local mouseTable = {
    ['speed'] = { 0, 0 },
    ['last'] = { 0, 0 },
    ['move'] = { 0, 0 }
}

local notify = {}
local cache_notifys = {}
local blockedUpgradeMessage = 'Artık buradan yükseltme yapamazsın AlphaEcu yazılımcıdan yapmalısın'

local function isBlockedMenuPurchase(value, category)
    if not value then
        return false
    end

    if category == 'engine' then
        return (value[2] or 0) >= 1 and (value[2] or 0) <= 5
    end

    return value[3] == 'blowoff' or value[3] == 'firekit'
end

local function isBlockedBuyDetails(details)
    if not details then
        return false
    end

    if details[2] == 'blowoff' or details[2] == 'firekit' then
        return true
    end

    return type(details[1]) == 'string' and string.find(details[1], 'STAGE') and (details[2] or 0) >= 1 and (details[2] or 0) <= 5
end

local availableWheelSizes = {
    ["front"] = {
        ["default"] = { 0x300, 0, 'Varsayılan', 'default'},
        ["verynarrow"] = { 0x100, 1, 'Ekstra Küçük', 'verynarrow'},
        ["narrow"] = { 0x200, 2, 'Dar', 'narrow'},
        ["wide"] = { 0x400, 4, 'Geniş', 'wide'},
        ["verywide"] = { 0x800, 5, 'Ekstra Geniş', 'verywide'},
    },
    ["rear"] = {
        ["default"] = { 0x300, 0, 'Varsayılan', 'default'},
        ["verynarrow"] = { 0x1000, 1, 'Ekstra Küçük', 'verynarrow'},
        ["narrow"] = { 0x2000, 2, 'Dar', 'narrow'},
        ["wide"] = { 0x4000, 4, 'Geniş', 'wide'},
        ["verywide"] = { 0x8000, 5, 'Ekstra Geniş', 'verywide'},
    }
}

function getVehicleWheelSize(vehicle, side)
    if vehicle and side then
        local flags = getVehicleHandling(vehicle)["handlingFlags"]

        for name, flag in pairs(availableWheelSizes[side]) do
            if isFlagSet(flags, flag[1]) then
                return flag
            end
        end

        return availableWheelSizes[side]['default']
    end
end

function isFlagSet(val, flag)
    return (bitAnd(val, flag) == flag)
end

function isTuningCameraInputEnabled()
    return tuning.toggle and tuning.active_car and tuning.state == 'visible'
end

addEventHandler('onClientPreRender', root, function(timeSlice)
    if isCursorShowing() then
        local cursorX, cursorY = getCursorPosition()
        mouseTable['speed'][1] = math.sqrt(math.pow((mouseTable['last'][1] - cursorX) / timeSlice, 2))
        mouseTable['speed'][2] = math.sqrt(math.pow((mouseTable['last'][2] - cursorY) / timeSlice, 2))

        mouseTable['last'][1] = cursorX
        mouseTable['last'][2] = cursorY
    end

    if tuning.toggle and tuning.active_car then
        local _, _, _, _, _, _, roll, fov = getCameraMatrix()
        local cameraZoomProgress = (getTickCount() - cameraSettings['zoomTick']) / 500
        local cameraZoomAnimation = interpolateBetween(fov, 0, 0, cameraSettings['zoom'], 0, 0, cameraZoomProgress, 'Linear')

        if cameraSettings['moveState'] == 'moveToElement' then
            local currentCameraX, currentCameraY, currentCameraZ, currentCameraRotX, currentCameraRotY, currentCameraRotZ = getCameraMatrix()
            local cameraProgress = (getTickCount() - cameraSettings['moveTick']) / 5000
            local cameraX, cameraY, cameraZ, componentX, componentY, componentZ = _getCameraPosition('component')
            local newCameraX, newCameraY, newCameraZ = interpolateBetween(currentCameraX, currentCameraY, currentCameraZ, cameraX, cameraY, cameraZ, cameraProgress, 'Linear')
            local newCameraRotX, newCameraRotY, newCameraRotZ = interpolateBetween(currentCameraRotX, currentCameraRotY, currentCameraRotZ, componentX, componentY, componentZ, cameraProgress, 'Linear')
            local newCameraZoom = interpolateBetween(fov, 0, 0, 60, 0, 0, cameraProgress, 'Linear')

            setCameraMatrix(newCameraX, newCameraY, newCameraZ, newCameraRotX, newCameraRotY, newCameraRotZ, roll, newCameraZoom)

            if cameraProgress > 0.5 then
                cameraSettings['moveState'] = 'freeMode'
                cameraSettings['zoom'] = 60
            end
        elseif cameraSettings['moveState'] == 'backToVehicle' then
            local currentCameraX, currentCameraY, currentCameraZ, currentCameraRotX, currentCameraRotY, currentCameraRotZ = getCameraMatrix()
            local cameraProgress = (getTickCount() - cameraSettings['moveTick']) / 5000
            local cameraX, cameraY, cameraZ, vehicleX, vehicleY, vehicleZ = _getCameraPosition('vehicle')
            local newCameraX, newCameraY, newCameraZ = interpolateBetween(currentCameraX, currentCameraY, currentCameraZ, cameraX, cameraY, cameraZ, cameraProgress, 'Linear')
            local newCameraRotX, newCameraRotY, newCameraRotZ = interpolateBetween(currentCameraRotX, currentCameraRotY, currentCameraRotZ, vehicleX, vehicleY, vehicleZ, cameraProgress, 'Linear')
            local newCameraZoom = interpolateBetween(fov, 0, 0, 60, 0, 0, cameraProgress, 'Linear')

            setCameraMatrix(newCameraX, newCameraY, newCameraZ, newCameraRotX, newCameraRotY, newCameraRotZ, roll, newCameraZoom)

            if cameraProgress > 0.5 then
                cameraSettings['moveState'] = 'freeMode'
                cameraSettings['zoom'] = 60
            end
        elseif cameraSettings['moveState'] == 'freeMode' then
            local cameraX, cameraY, cameraZ, elementX, elementY, elementZ = _getCameraPosition('both')

            setCameraMatrix(cameraX, cameraY, cameraZ, elementX, elementY, elementZ, roll, cameraZoomAnimation)
        end
    end
end)


addEventHandler('onClientCursorMove', root, function(cursorX, cursorY, absoluteX, absoluteY)
    if isTuningCameraInputEnabled() then
        if cameraSettings['freeModeActive'] then
            lastCursorX = mouseTable['move'][1]
            lastCursorY = mouseTable['move'][2]

            mouseTable['move'][1] = cursorX
            mouseTable['move'][2] = cursorY

            if cursorX > lastCursorX then
                cameraSettings['currentX'] = cameraSettings['currentX'] - (mouseTable['speed'][1] * 100)
            elseif cursorX < lastCursorX then
                cameraSettings['currentX'] = cameraSettings['currentX'] + (mouseTable['speed'][1] * 100)
            end

            if cursorY > lastCursorY then
                cameraSettings['currentZ'] = cameraSettings['currentZ'] + (mouseTable['speed'][2] * 50)
            elseif cursorY < lastCursorY then
                cameraSettings['currentZ'] = cameraSettings['currentZ'] - (mouseTable['speed'][2] * 50)
            end

            cameraSettings['currentY'] = cameraSettings['currentX']
            cameraSettings['currentZ'] = math.max(cameraSettings['minimumZ'], math.min(cameraSettings['maximumZ'], cameraSettings['currentZ']))
        end
    elseif cameraSettings and cameraSettings['freeModeActive'] then
        cameraSettings['freeModeActive'] = false
    end
end)


function _getCameraPosition(element)
    if element == 'component' then
        local componentX, componentY, componentZ = getVehicleComponentPosition(tuning.active_car, cameraSettings['viewingElement'])
        local elementX, elementY, elementZ = getPositionFromElementOffset(tuning.active_car, componentX, componentY, componentZ)
        local elementZ = elementZ + 0.2

        local cameraX = elementX + math.cos(cameraSettings['currentX']) * cameraSettings['distance']
        local cameraY = elementY + math.sin(cameraSettings['currentY']) * cameraSettings['distance']
        local cameraZ = elementZ + math.sin(cameraSettings['currentZ']) * cameraSettings['distance']

        return cameraX, cameraY, cameraZ, elementX, elementY, elementZ
    elseif element == 'vehicle' then
        local elementX, elementY, elementZ = getElementPosition(tuning.active_car)
        local elementZ = elementZ + 0.2

        local cameraX = elementX + math.cos(cameraSettings['currentX']) * cameraSettings['distance']
        local cameraY = elementY + math.sin(cameraSettings['currentY']) * cameraSettings['distance']
        local cameraZ = elementZ + math.sin(cameraSettings['currentZ']) * cameraSettings['distance']

        return cameraX, cameraY, cameraZ, elementX, elementY, elementZ
    elseif element == 'both' then
        if type(cameraSettings['viewingElement']) == 'string' then
            local componentX, componentY, componentZ = getVehicleComponentPosition(tuning.active_car, cameraSettings['viewingElement'])

            elementX, elementY, elementZ = getPositionFromElementOffset(tuning.active_car, componentX, componentY, componentZ)
        else
            elementX, elementY, elementZ = getElementPosition(tuning.active_car)
        end

        local elementZ = elementZ + 0.2

        local cameraX = elementX + math.cos(cameraSettings['currentX']) * cameraSettings['distance']
        local cameraY = elementY + math.sin(cameraSettings['currentY']) * cameraSettings['distance']
        local cameraZ = elementZ + math.sin(cameraSettings['currentZ']) * cameraSettings['distance']

        return cameraX, cameraY, cameraZ, elementX, elementY, elementZ
    end
end


local onlyModificatedVehicle = {
    [560] = true,
    [565] = true,
    [559] = true,
    [561] = true,
    [562] = true,
}

local onlyNotStageModificatedVehicle = {
    [562] = true,
    [560] = true,
    [565] = true,
}

donateVehicles = {
    [436] = true,
    [479] = true,
    [434] = true,
    [411] = true,
    [415] = true,
    [494] = true,
    [451] = true,
    [503] = true,
    [555] = true,
    [522] = true,
    [502] = true,
    [587] = true,
    [561] = true,
    [596] = true,
    [450] = true,
    [525] = true,
    [601] = true,
    [515] = true,
    [510] = true,
    [471] = true,
    [528] = true,
    [490] = true,
    [462] = true,
    [495] = true,
    [603] = true,
    [602] = true,
}

function toggleTuning()
    local vehicle = getPedOccupiedVehicle(localPlayer)
    if vehicle then
        if not tuning.toggle then
            tuning.anim.state = 'open'
            tuning.anim.tick = getTickCount()
            tuning.click = getTickCount()
            tuning.active_car = vehicle
            tuning.car_name = exports['al_description']:vehicleName(getElementModel(vehicle))
            tuning.toggle = true
            tuning.savedVehicleColors['all'] = {getVehicleColor(vehicle, true)}
            tuning.savedVehicleColors['headlight'] = {getVehicleHeadLightColor(vehicle)}
            tuning.state = 'visible'
            showCursor(true)
            showChat(false)
            setElementData(localPlayer, 'toggleInterface', true)
            setElementData(localPlayer, 'toggleHuds', true)
            addEventHandler('onClientRender', root, renderTuning)
            addEventHandler('onClientKey',root, onClientKey)
            local _, _, vehicleRotation = getElementRotation(vehicle)
            local cameraRotation = vehicleRotation + 60

            cameraSettings = {
                ['distance'] = 9,
                ['movingSpeed'] = 2,
                ['currentX'] = math.rad(cameraRotation),
                ['defaultX'] = math.rad(cameraRotation),
                ['currentY'] = math.rad(cameraRotation),
                ['currentZ'] = math.rad(15),
                ['maximumZ'] = math.rad(35),
                ['minimumZ'] = math.rad(0),
                ['freeModeActive'] = false,
                ['zoomTick'] = 0,
                ['zoom'] = 60
            }

            cameraSettings['moveState'] = 'freeMode'

        else
            showChat(true)
            showCursor(false)
            guiSetInputEnabled(false)
            tuning.anim.state = 'close'
            tuning.anim.tick = getTickCount()
            setElementData(localPlayer, 'toggleHuds', false)
            setElementData(localPlayer, 'toggleInterface', false)
        end
    end
end
addEvent('openTuningMenu', true)
addEventHandler('openTuningMenu', root, toggleTuning)

local screen = Vector2(guiGetScreenSize())
local w, h = 450, 520
local x, y = 50, (screen.y-h)/2
setCameraTarget(localPlayer)
function renderTuning()

    local duration = ( getTickCount( ) - tuning.anim.tick ) / 250
    if tuning.anim.state == 'open' then
        alpha = interpolateBetween( 15, 0, 0, 240, 0, 0, duration, 'Linear' );
    elseif tuning.anim.state == 'close' then
        alpha = interpolateBetween( 240, 0, 0, 15, 0, 0, duration, 'Linear' );
        if duration > 1 then
            tuning.toggle = false
            removeEventHandler('onClientRender', root, renderTuning)
            removeEventHandler('onClientKey',root, onClientKey)
            setCameraTarget(localPlayer)
            triggerServerEvent('resetTuningMarker', localPlayer, localPlayer)
            guiSetInputEnabled(false)
            showCursor(false)
            tuning.savedVehicleTireDetails = {}
        end
    end

    if tuning.state == 'visible' then
        roundedRectangle('main_tuning', x, y, w, h, tocolor(15, 15, 15, alpha), 10)
        -- dxDrawText(tuning.car_name, x+15, y+10, _, _, tocolor(200, 200, 200, alpha), 1, fonts.medium_big)
        dxDrawImage(x-50, y-40, 200, 75, 'title.png', -15,0,0, tocolor(255,255,255, alpha))
        roundedRectangle('bottom_background', x+10, y+h-55, w-20, 45, tocolor(25, 25, 25, alpha), 10)

                    
        if not isInBox(x-25, y, w+50, h+500) then
            if getKeyState('mouse1') and isCursorShowing() then
                cameraSettings['freeModeActive'] = true
            else
                cameraSettings['freeModeActive'] = false
            end
        else
            cameraSettings['freeModeActive'] = false
        end


        if tuning.category_selected == 0 then

            for index, value in ipairs(tuning.values) do
                if isInBox(x+25, y+(index*45), w-50, 40) or tuning.category_selected == index then
                    roundedRectangle('tuning_values_long_select', x+25, y+(index*45), w-50, 40, tocolor(35, 35, 35, alpha), 10)
                    if isInBox(x+25, y+(index*45), w-50, 40) and getKeyState('mouse1') and tuning.click+200 <= getTickCount() then
                        tuning.click = getTickCount()

                        if index == 2 then
                            if donateVehicles[getElementModel(tuning.active_car)] then
                                addBox('error', 'Bu araçta motor güncellemesi ve geliştirme mevcut değil.')
                                return
                            end
                        end

                        tuning.category_selected = index
                        tuning.tuning_selected = 0
                        setCameraAndComponentVisible(value['camera'])
                        
                        if value[5] == 'color' then
                            value[6] = {}
                            table.insert(value[6], {'Ana Renk', 1, 500000})
                            table.insert(value[6], {'İç Döşeme Rengi', 2, 200000})
                            table.insert(value[6], {'Farlar', 5, 400000})
                            createColorPicker(tuning.active_car, x+w+25, y, 250, 200, 'color1')
                            tuning.tuning_selected = 1
                        elseif value[5] == 'engine' then
                            tuning.selected_upgrade = getElementData(tuning.active_car, 'engine.state') or 0
                        elseif value[5] == 'fuel' then
                            tuning.selected_upgrade = getElementData(tuning.active_car, 'fuel.state') or 0
                        elseif value[5] == 'tires_settings' then
                            tuning.savedVehicleTireDetails = {
                                f_camber = getElementData(tuning.active_car, 'tuning.wheel.camber_front') or 0,
                                f_size = getElementData(tuning.active_car, 'tuning.wheel.size_front') or 0.75,
                                f_tires = getElementData(tuning.active_car, 'tuning.wheel.tire_size_front') or 1,
                                f_spacer = getElementData(tuning.active_car, 'tuning.wheel.spacer_front') or 0,

                                r_camber = getElementData(tuning.active_car, 'tuning.wheel.camber_rear') or 0,
                                r_size = getElementData(tuning.active_car, 'tuning.wheel.size_rear') or 0.75,
                                r_tires = getElementData(tuning.active_car, 'tuning.wheel.tire_size_rear') or 1,
                                r_spacer = getElementData(tuning.active_car, 'tuning.wheel.spacer_rear') or 0,
                            }
                            tuning.old_upgrade = {['front'] = getVehicleWheelSize(tuning.active_car, 'front'), ['rear'] = getVehicleWheelSize(tuning.active_car, 'rear')}
                        elseif value[5] == 'suspansion_settings' then
                            suspansion = getVehicleHandling(tuning.active_car)["suspensionFrontRearBias"]
                            tuning.old_upgrade = suspansion
                            tuning.suspansion = true
                        end
                    end
                else
                    roundedRectangle('tuning_values_long', x+25, y+(index*45), w-50, 40, tocolor(25, 25, 25, alpha), 5)
                end
                dxDrawText(value[1], x+37+value[2], y+(index*45)+10+value[3], _, _, tocolor(35, 100, 150, alpha), 1, fonts.FAL)
                dxDrawText(value[4], x+65, y+(index*45)+11, _, _, tocolor(200, 200, 200, alpha), 1, fonts.medium)
            end

            if isInBox(x+10, y+h-55, w-20, 45) then
                dxDrawText('Arayüzü kapatmak için buraya tıklayın.', x, y+h-43, x+w, _, tocolor(100, 100, 100, alpha), 1, fonts.regular, 'center')
                if getKeyState('mouse1') and tuning.click+200 <= getTickCount() then
                    tuning.click = getTickCount()
                    toggleTuning()
                end
            else
                dxDrawText('Arayüzü kapatmak için buraya tıklayın.', x, y+h-43, x+w, _, tocolor(200, 200, 200, alpha), 1, fonts.regular, 'center')
            end

        else
            
            for index, value in ipairs(tuning.values) do
                if isInBox(x+25, y+(index*45), 40, 40) or tuning.category_selected == index then
                    roundedRectangle('tuning_values_select', x+25, y+(index*45), 40, 40, tocolor(35, 35, 35, alpha), 10)
                    dxDrawText(value[1], x+37+value[2], y+(index*45)+10+value[3], _, _, tocolor(35, 100, 150, alpha), 1, fonts.FAL)
                else
                    roundedRectangle('tuning_values', x+25, y+(index*45), 40, 40, tocolor(25, 25, 25, alpha), 5)
                    dxDrawText(value[1], x+37+value[2], y+(index*45)+10+value[3], _, _, tocolor(100, 100, 100, alpha), 1, fonts.FAL)
                end
            end

            if isInBox(x+85, y+55, 200, 25) then
                dxDrawText('', x+85, y+55, _, _, tocolor(100,100,100, alpha), 1, fonts.FAL)
                dxDrawText(tuning.values[tuning.category_selected][4], x+110, y+55, _, _, tocolor(100,100,100, alpha), 1, fonts.medium)
                if getKeyState('mouse1') and tuning.click+200 <= getTickCount() then
                    tuning.click = getTickCount()
                    if not (tuning.category_selected == 1) and tuning.tuning_selected > 0 then
                        addBox('error', 'Buradan çıkmak istiyorsan ilk önce açık olan sekmeyi kapat.')
                    else
                        tuning.category_selected = 0
                        destroyColorPicker()
                        setVehicleColorsToDefault()
                        moveCameraToDefaultPosition()
                        if tuning.savedVehicleTireDetails then
    
                            if tuning.savedVehicleTireDetails.f_camber then
                                setElementData(tuning.active_car, 'tuning.wheel.camber_front',  tuning.savedVehicleTireDetails.f_camber)
                                setElementData(tuning.active_car, 'tuning.wheel.size_front',  tuning.savedVehicleTireDetails.f_size)
                                setElementData(tuning.active_car, 'tuning.wheel.tire_size_front',  tuning.savedVehicleTireDetails.f_tires)
                                setElementData(tuning.active_car, 'tuning.wheel.spacer_front',  tuning.savedVehicleTireDetails.f_spacer)
                            end
    
                            if tuning.savedVehicleTireDetails.r_camber then
                                setElementData(tuning.active_car, 'tuning.wheel.camber_rear',  tuning.savedVehicleTireDetails.r_camber)
                                setElementData(tuning.active_car, 'tuning.wheel.size_rear',  tuning.savedVehicleTireDetails.r_size)
                                setElementData(tuning.active_car, 'tuning.wheel.tire_size_rear',  tuning.savedVehicleTireDetails.r_tires)
                                setElementData(tuning.active_car, 'tuning.wheel.spacer_rear',  tuning.savedVehicleTireDetails.r_spacer)
                            end
    
                            if getElementData(tuning.active_car, 'tuning.wheel') == 0 then
                                if type(tuning.old_upgrade) == "table" then
                                    if tuning.old_upgrade['front'] and type(tuning.old_upgrade['front']) == "table" then
                                        triggerServerEvent("tuning -> WheelWidth", localPlayer, tuning.active_car, 'front', tuning.old_upgrade['front'][4])
                                    end
        
                                    if tuning.old_upgrade['rear'] then
                                        triggerServerEvent("tuning -> WheelWidth", localPlayer, tuning.active_car, 'rear', tuning.old_upgrade['rear'][4])
                                    end
                                end
                            end
                        end
                        if tuning.suspansion then
                            triggerServerEvent("tuning -> suspansion", localPlayer, tuning.active_car, tuning.old_upgrade)
                            tuning.suspansion = false
                        end
                    end
                end
            else
                dxDrawText('', x+85, y+55, _, _, tocolor(200, 200, 200, alpha), 1, fonts.FAL)
                dxDrawText(tuning.values[tuning.category_selected][4], x+110, y+55, _, _, tocolor(200, 200, 200, alpha), 1, fonts.medium)
            end

            if tuning.values[tuning.category_selected] then

                if tuning.values[tuning.category_selected][5] == 'suspansion_settings' then
                    
                    dxDrawText(tuning.values[tuning.category_selected][4], x, y+h-43, x+w, _, tocolor(200, 200, 200, alpha), 1, fonts.regular, 'center')
                    local y = y + 10
                    dxDrawText('Ön ve Arka Amortisörler', x+50, y+90, x+w, _, tocolor(100,100,100, alpha), 1, fonts.medium, 'center')

                    local amortisor_height = getVehicleHandling(tuning.active_car)["suspensionFrontRearBias"]

                    amortisorChanged = false

                    if amortisor_height ~= tuning.old_upgrade then
                        amortisorChanged = true
                    end

                    roundedRectangle('camber_settings', x+85, y+130, w-110, 35, tocolor(25,25,25, alpha), 15)
                    dxDrawText('amortisörler: '..amortisor_height..'°', x+48, y+137, x+w, 35, tocolor(200, 200, 200, alpha), 1, fonts.regular, 'center')

                    if isInBox(x+90, y+137, 25, 30) then
                        dxDrawText('', x+95, y+137, _, _, tocolor(100, 100, 100, alpha), 1, fonts.FAL)
                        if getKeyState('mouse1') and tuning.click+100 <= getTickCount() then
                            tuning.click = getTickCount()
                            if amortisor_height < 1 then
                                triggerServerEvent("tuning -> suspansion", localPlayer, tuning.active_car,  amortisor_height+0.05)
                            end 
                        end
                    else
                        dxDrawText('', x+95, y+137, _, _, tocolor(200, 200, 200, alpha), 1, fonts.FAL)
                    end

                    if isInBox(x+w-45, y+137, 25, 30) then
                        dxDrawText('', x+w-50, y+137, _, _, tocolor(100, 100, 100, alpha), 1, fonts.FAL)
                        if getKeyState('mouse1') and tuning.click+100 <= getTickCount() then
                            tuning.click = getTickCount()
                            if amortisor_height > 0.1 then
                                triggerServerEvent("tuning -> suspansion", localPlayer, tuning.active_car, amortisor_height-0.05)
                            end
                        end
                    else
                        dxDrawText('', x+w-50, y+137, _, _, tocolor(200, 200, 200, alpha), 1, fonts.FAL)
                    end


                    local y = y + 50

                    if amortisorChanged then
                        if isInBox(x+170, y+130, (w-110)/2-10, 35) then
                            roundedRectangle('save_tire_details_s', x+170, y+130, (w-110)/2-10, 35, tocolor(35,35,35, alpha), 15)
                            if getKeyState('mouse1') and tuning.click+100 <= getTickCount() then
                                tuning.click = getTickCount()
                                tuning.anim.tick = getTickCount()
                                tuning.state = 'buy'
                                tuning.buy_details = {'Süspansiyon Ayarları', 'suspansion', 80000}
                            end
                        else
                            roundedRectangle('save_tire_details', x+170, y+130, (w-110)/2-10, 35, tocolor(25,25,25, alpha), 15)
                        end
                        dxDrawText('uygula', x+225, y+137, _, _, tocolor(200, 200, 200, alpha), 1, fonts.regular)
                    end

                elseif tuning.values[tuning.category_selected][5] == 'tires_settings' then

                    dxDrawText(tuning.values[tuning.category_selected][4], x, y+h-43, x+w, _, tocolor(200, 200, 200, alpha), 1, fonts.regular, 'center')
                    wheels = getElementData(tuning.active_car, 'tuning.wheel') or 0

                    if wheels == 0 then
                        local y = y + 10

                        tireChanged = false

                        if tuning.select_tire_side == 'front' then
                            dxDrawText('Ön Tekerler', x+50, y+90, x+w, _, tocolor(100,100,100, alpha), 1, fonts.medium, 'center')
                            tires_size = getVehicleWheelSize(tuning.active_car, 'front')

                            if tuning.old_upgrade['front'][4] ~= tires_size[4] then
                                tireChanged = true
                            end

                        else
                            dxDrawText('Arka Tekerler', x+50, y+90, x+w, _, tocolor(100,100,100, alpha), 1, fonts.medium, 'center')
                            tires_size = getVehicleWheelSize(tuning.active_car, 'rear')

                            
                            if tuning.old_upgrade['rear'][4] ~= tires_size[4] then
                                tireChanged = true
                            end
                        end


                        roundedRectangle('camber_settings', x+85, y+130, w-110, 35, tocolor(25,25,25, alpha), 15)
                        dxDrawText('lastik kalınlığı: '..tires_size[3]..'', x+48, y+137, x+w, 35, tocolor(200, 200, 200, alpha), 1, fonts.regular, 'center')

                        if isInBox(x+90, y+137, 25, 30) then
                            dxDrawText('', x+95, y+137, _, _, tocolor(100, 100, 100, alpha), 1, fonts.FAL)
                            if getKeyState('mouse1') and tuning.click+200 <= getTickCount() then
                                tuning.click = getTickCount()
                                tire_size_type = tires_size[4]
                                if tire_size_type == "verynarrow" then
                                    tire_size_type = "default"
                                elseif tire_size_type == "narrow" then
                                    tire_size_type = "verynarrow"
                                elseif tire_size_type == "default" then
                                    tire_size_type = "narrow"
                                end
                                triggerServerEvent("tuning -> WheelWidth", localPlayer, tuning.active_car, tuning.select_tire_side, tire_size_type)                           
                            end
                        else
                            dxDrawText('', x+95, y+137, _, _, tocolor(200, 200, 200, alpha), 1, fonts.FAL)
                        end

                        if isInBox(x+w-45, y+137, 25, 30) then
                            dxDrawText('', x+w-50, y+137, _, _, tocolor(100, 100, 100, alpha), 1, fonts.FAL)
                            if getKeyState('mouse1') and tuning.click+200 <= getTickCount() then
                                tuning.click = getTickCount()
                                tire_size_type = tires_size[4]
                                if tire_size_type == "wide" then
                                    tire_size_type = "verywide"
                                elseif tire_size_type == "verywide" then
                                    tire_size_type = "default"
                                elseif tire_size_type == "default" then
                                    tire_size_type = "wide"
                                end
                                triggerServerEvent("tuning -> WheelWidth", localPlayer, tuning.active_car, tuning.select_tire_side, tire_size_type)
                            end
                        else
                            dxDrawText('', x+w-50, y+137, _, _, tocolor(200, 200, 200, alpha), 1, fonts.FAL)
                        end

                    else

                        local y = y + 10

                        if tuning.select_tire_side == 'front' then
                            camber_front = getElementData(tuning.active_car, 'tuning.wheel.camber_front') or 0
                            size_front = getElementData(tuning.active_car, 'tuning.wheel.size_front') or 0
                            tires_front = getElementData(tuning.active_car, 'tuning.wheel.tire_size_front') or 0
                            spacer_front = getElementData(tuning.active_car, 'tuning.wheel.spacer_front') or 0
                            dxDrawText('Ön Tekerler', x+50, y+90, x+w, _, tocolor(100,100,100, alpha), 1, fonts.medium, 'center')
                        else
                            camber_front = getElementData(tuning.active_car, 'tuning.wheel.camber_rear') or 0
                            size_front = getElementData(tuning.active_car, 'tuning.wheel.size_rear') or 0
                            tires_front = getElementData(tuning.active_car, 'tuning.wheel.tire_size_rear') or 0
                            spacer_front = getElementData(tuning.active_car, 'tuning.wheel.spacer_rear') or 0
                            dxDrawText('Arka Tekerler', x+50, y+90, x+w, _, tocolor(100,100,100, alpha), 1, fonts.medium, 'center')
                        end

                        roundedRectangle('camber_settings', x+85, y+130, w-110, 35, tocolor(25,25,25, alpha), 15)
                        dxDrawText('kamber '..camber_front..'°', x+48, y+137, x+w, 35, tocolor(200, 200, 200, alpha), 1, fonts.regular, 'center')

                        if isInBox(x+90, y+137, 25, 30) then
                            dxDrawText('', x+95, y+137, _, _, tocolor(100, 100, 100, alpha), 1, fonts.FAL)
                            if getKeyState('mouse1') and tuning.click+100 <= getTickCount() then
                                tuning.click = getTickCount()
                                if camber_front > -7 then
                                    if tuning.select_tire_side == 'front' then
                                        setElementData(tuning.active_car, 'tuning.wheel.camber_front', camber_front-1)
                                    else
                                        setElementData(tuning.active_car, 'tuning.wheel.camber_rear', camber_front-1)
                                    end
                                end
                            end
                        else
                            dxDrawText('', x+95, y+137, _, _, tocolor(200, 200, 200, alpha), 1, fonts.FAL)
                        end

                        if isInBox(x+w-45, y+137, 25, 30) then
                            dxDrawText('', x+w-50, y+137, _, _, tocolor(100, 100, 100, alpha), 1, fonts.FAL)
                            if getKeyState('mouse1') and tuning.click+100 <= getTickCount() then
                                tuning.click = getTickCount()
                                if camber_front < 18 then
                                    if tuning.select_tire_side == 'front' then
                                        setElementData(tuning.active_car, 'tuning.wheel.camber_front', camber_front+1)
                                    else
                                        setElementData(tuning.active_car, 'tuning.wheel.camber_rear', camber_front+1)
                                    end
                                end
                            end
                        else
                            dxDrawText('', x+w-50, y+137, _, _, tocolor(200, 200, 200, alpha), 1, fonts.FAL)
                        end

                        local y = y + 50

                        roundedRectangle('camber_settings', x+85, y+130, w-110, 35, tocolor(25,25,25, alpha), 15)
                        dxDrawText('büyüklük '..size_front..'', x+48, y+137, x+w, 35, tocolor(200, 200, 200, alpha), 1, fonts.regular, 'center')

                        if isInBox(x+90, y+137, 25, 30) then
                            dxDrawText('', x+95, y+137, _, _, tocolor(100, 100, 100, alpha), 1, fonts.FAL)
                            if getKeyState('mouse1') and tuning.click+100 <= getTickCount() then
                                tuning.click = getTickCount()
                                if size_front > 0.6 then
                                    if tuning.select_tire_side == 'front' then
                                        setElementData(tuning.active_car, 'tuning.wheel.size_front', size_front-0.01)
                                    else
                                        setElementData(tuning.active_car, 'tuning.wheel.size_rear', size_front-0.01)
                                    end
                                end
                            end
                        else
                            dxDrawText('', x+95, y+137, _, _, tocolor(200, 200, 200, alpha), 1, fonts.FAL)
                        end

                        if isInBox(x+w-45, y+137, 25, 30) then
                            dxDrawText('', x+w-50, y+137, _, _, tocolor(100, 100, 100, alpha), 1, fonts.FAL)
                            if getKeyState('mouse1') and tuning.click+100 <= getTickCount() then
                                tuning.click = getTickCount()
                                if size_front < 0.79 then
                                    if tuning.select_tire_side == 'front' then
                                        setElementData(tuning.active_car, 'tuning.wheel.size_front', size_front+0.01)
                                    else
                                        setElementData(tuning.active_car, 'tuning.wheel.size_rear', size_front+0.01)
                                    end
                                end
                            end
                        else
                            dxDrawText('', x+w-50, y+137, _, _, tocolor(200, 200, 200, alpha), 1, fonts.FAL)
                        end

                        local y = y + 50

                        roundedRectangle('camber_settings', x+85, y+130, w-110, 35, tocolor(25,25,25, alpha), 15)
                        dxDrawText('lastik kalınlığı '..tires_front..'', x+48, y+137, x+w, 35, tocolor(200, 200, 200, alpha), 1, fonts.regular, 'center')

                        if isInBox(x+90, y+137, 25, 30) then
                            dxDrawText('', x+95, y+137, _, _, tocolor(100, 100, 100, alpha), 1, fonts.FAL)
                            if getKeyState('mouse1') and tuning.click+100 <= getTickCount() then
                                tuning.click = getTickCount()
                                if tires_front > 0.5 then
                                    if tuning.select_tire_side == 'front' then
                                        setElementData(tuning.active_car, 'tuning.wheel.tire_size_front', tires_front-0.10)
                                    else
                                        setElementData(tuning.active_car, 'tuning.wheel.tire_size_rear', tires_front-0.10)
                                    end
                                end
                            end
                        else
                            dxDrawText('', x+95, y+137, _, _, tocolor(200, 200, 200, alpha), 1, fonts.FAL)
                        end

                        if isInBox(x+w-45, y+137, 25, 30) then
                            dxDrawText('', x+w-50, y+137, _, _, tocolor(100, 100, 100, alpha), 1, fonts.FAL)
                            if getKeyState('mouse1') and tuning.click+100 <= getTickCount() then
                                tuning.click = getTickCount()
                                if tires_front < 1.5 then
                                    if tuning.select_tire_side == 'front' then
                                        setElementData(tuning.active_car, 'tuning.wheel.tire_size_front', tires_front+0.10)
                                    else
                                        setElementData(tuning.active_car, 'tuning.wheel.tire_size_rear', tires_front+0.10)
                                    end
                                end
                            end
                        else
                            dxDrawText('', x+w-50, y+137, _, _, tocolor(200, 200, 200, alpha), 1, fonts.FAL)
                        end

                        local y = y + 50


                        roundedRectangle('camber_settings', x+85, y+130, w-110, 35, tocolor(25,25,25, alpha), 15)
                        dxDrawText('dışarı çıkıklık '..string.sub(math.deg(spacer_front),1,3)..'°', x+48, y+137, x+w, 35, tocolor(200, 200, 200, alpha), 1, fonts.regular, 'center')

                        if isInBox(x+90, y+137, 25, 30) then
                            dxDrawText('', x+95, y+137, _, _, tocolor(100, 100, 100, alpha), 1, fonts.FAL)
                            if getKeyState('mouse1') and tuning.click+100 <= getTickCount() then
                                tuning.click = getTickCount()
                                if spacer_front > -0.05 then
                                    if tuning.select_tire_side == 'front' then
                                        setElementData(tuning.active_car, 'tuning.wheel.spacer_front', spacer_front-0.01)
                                    else
                                        setElementData(tuning.active_car, 'tuning.wheel.spacer_rear', spacer_front-0.01)
                                    end
                                end
                            end
                        else
                            dxDrawText('', x+95, y+137, _, _, tocolor(200, 200, 200, alpha), 1, fonts.FAL)
                        end

                        if isInBox(x+w-45, y+137, 25, 30) then
                            dxDrawText('', x+w-50, y+137, _, _, tocolor(100, 100, 100, alpha), 1, fonts.FAL)
                            if getKeyState('mouse1') and tuning.click+100 <= getTickCount() then
                                tuning.click = getTickCount()
                                if spacer_front < 0.2 then
                                    if tuning.select_tire_side == 'front' then
                                        setElementData(tuning.active_car, 'tuning.wheel.spacer_front', spacer_front+0.01)
                                    else
                                        setElementData(tuning.active_car, 'tuning.wheel.spacer_rear', spacer_front+0.01)
                                    end
                                end
                            end
                        else
                            dxDrawText('', x+w-50, y+137, _, _, tocolor(200, 200, 200, alpha), 1, fonts.FAL)
                        end
                        
                        tireChanged = false
                        if tuning.select_tire_side == 'front' then
                            if tuning.savedVehicleTireDetails.f_camber ~= camber_front or tuning.savedVehicleTireDetails.f_size ~= size_front or tuning.savedVehicleTireDetails.f_spacer ~= spacer_front or tuning.savedVehicleTireDetails.f_tires ~= tires_front then
                                tireChanged = true
                            end
                        else 
                            if tuning.savedVehicleTireDetails.r_camber ~= camber_front or tuning.savedVehicleTireDetails.r_size ~= size_front or tuning.savedVehicleTireDetails.r_spacer ~= spacer_front or tuning.savedVehicleTireDetails.r_tires ~= tires_front then
                                tireChanged = true
                            end
                        end

                    end

                    local y = y + 280

                    if tireChanged then
                        if isInBox(x+170, y+130, (w-110)/2-10, 35) then
                            roundedRectangle('save_tire_details_s', x+170, y+130, (w-110)/2-10, 35, tocolor(35,35,35, alpha), 15)
                            if getKeyState('mouse1') and tuning.click+100 <= getTickCount() then
                                tuning.click = getTickCount()
                                tuning.anim.tick = getTickCount()
                                tuning.state = 'buy'
                                tuning.buy_details = {'Teker Ayarları', 'tires', 400000}
                            end
                        else
                            roundedRectangle('save_tire_details', x+170, y+130, (w-110)/2-10, 35, tocolor(25,25,25, alpha), 15)
                        end
                        dxDrawText('uygula', x+225, y+137, _, _, tocolor(200, 200, 200, alpha), 1, fonts.regular)
                    else
                                            
                        if isInBox(x+85, y+130, (w-110)/2-10, 35) then
                            roundedRectangle('camber_select_settings_s', x+85, y+130, (w-110)/2-10, 35, tocolor(35,35,35, alpha), 15)
                            if getKeyState('mouse1') and tuning.click+100 <= getTickCount() then
                                tuning.click = getTickCount()
                                tuning.select_tire_side = 'front'
                            end
                        else
                            roundedRectangle('camber_select_settings', x+85, y+130, (w-110)/2-10, 35, tocolor(25,25,25, alpha), 15)
                        end
                        dxDrawText('ön lastikler', x+130, y+137, _, _, tocolor(200, 200, 200, alpha), 1, fonts.regular)


                        if isInBox(x+85+(w-110)/2, y+130, (w-110)/2, 35) then
                            roundedRectangle('camber_select_settings_2_s', x+85+(w-110)/2, y+130, (w-110)/2, 35, tocolor(35,35,35, alpha), 15)
                            if getKeyState('mouse1') and tuning.click+100 <= getTickCount() then
                                tuning.click = getTickCount()
                                tuning.select_tire_side = 'rear'
                            end
                        else
                            roundedRectangle('camber_select_settings_2', x+85+(w-110)/2, y+130, (w-110)/2, 35, tocolor(25,25,25, alpha), 15)
                        end

                        dxDrawText('arka lastikler', x+130+(w-110)/2, y+137, _, _, tocolor(200, 200, 200, alpha), 1, fonts.regular)
                end

                elseif tuning.values[tuning.category_selected][5] == 'details' or tuning.values[tuning.category_selected][5] == 'extras' or tuning.values[tuning.category_selected][5] == 'tires' then 

                    if tuning.tuning_selected == 0 then
                        dxDrawText(tuning.values[tuning.category_selected][4], x, y+h-43, x+w, _, tocolor(200, 200, 200, alpha), 1, fonts.regular, 'center')
                        for index, value in ipairs(tuning.values[tuning.category_selected][6]) do
                            if isInBox(x+85, y+45+(index*45), w-110, 40) then
                                roundedRectangle('details_values', x+85, y+45+(index*45), w-110, 40, tocolor(35, 100, 150, alpha), 5)
                                dxDrawText(value[1], x+95+value[2], y+45+(index*45)+10+value[3], _, _, tocolor(35, 100, 150, alpha), 1, fonts.FAL)
                                dxDrawText(value[4], x+125, y+45+(index*45)+10, _, _, tocolor(35, 100, 150, alpha), 1, fonts.medium)
                                if getKeyState('mouse1') and tuning.click+200 <= getTickCount() then
                                    tuning.click = getTickCount()
                                    setCameraAndComponentVisible(value['camera'])
                                    tuning.currentRow = 0
                                    if not value[5] then
                                        value[6] = {}
                                        if value[4] == 'Neon' then
                                            table.insert(value[6], {'Orjinal', 1, 'neon', 0, 0})
                                            table.insert(value[6], {'Beyaz', 2, 'neon', 300000, 'white'})
                                            table.insert(value[6], {'Mavi', 3, 'neon', 300000, 'blue'})
                                            table.insert(value[6], {'Yeşil', 4, 'neon', 300000, 'green'})
                                            table.insert(value[6], {'Kırmızı', 5, 'neon', 300000, 'red'})
                                            table.insert(value[6], {'Pembe', 6, 'neon', 300000, 'pink'})
                                            table.insert(value[6], {'Sarı', 7, 'neon', 300000, 'yellow'})
                                            table.insert(value[6], {'Turuncu', 8, 'neon', 300000, 'orange'})
                                            table.insert(value[6], {'Açık Mavi', 9, 'neon', 300000, 'lightblue'})
                                            table.insert(value[6], {'RGB', 10, 'neon', 300000, 'rasta'})
                                            table.insert(value[6], {'Buz Mavisi', 11, 'neon', 300000, 'ice'})

                                            local currentNeon = getElementData(tuning.active_car, 'tuning.neon') or false

                                            if currentNeon == "white" then
                                                currentNeon = 2
                                            elseif currentNeon == "blue" then
                                                currentNeon = 3
                                            elseif currentNeon == "green" then
                                                currentNeon = 4
                                            elseif currentNeon == "red" then
                                                currentNeon = 5
                                            elseif currentNeon == "yellow" then
                                                currentNeon = 6
                                            elseif currentNeon == "pink" then
                                                currentNeon = 7
                                            elseif currentNeon == "orange" then
                                                currentNeon = 8
                                            elseif currentNeon == "lightblue" then
                                                currentNeon = 9
                                            elseif currentNeon == "rasta" then
                                                currentNeon = 10
                                            elseif currentNeon == "ice" then
                                                currentNeon = 11
                                            else
                                                currentNeon = 1
                                            end
   
                                            tuning.old_upgrade = currentNeon
                                            tuning.selected_upgrade = currentNeon or 1

                                        elseif value[4] == 'Çekiş' then
                                            table.insert(value[6], {'Önden Çekiş', 1, 'drivetype', 200000, 'fwd'})
                                            table.insert(value[6], {'Arkadan Çekiş', 2, 'drivetype', 200000, 'rwd'})
                                            table.insert(value[6], {'4x4 Tam Çekiş', 3, 'drivetype', 200000, 'awd'}) 

                                            if isComponentCompatible(tuning.active_car, { 'Automobile', 'Monster Truck', 'Quad' }) then
                                                local driveType = getVehicleHandling(tuning.active_car)['driveType']
                                                tuning.selected_upgrade = (driveType == 'fwd' and 1) or (driveType == 'awd' and 3) or (driveType == 'rwd' and 2)
                                            end
                                        elseif value[4] == 'Kurşun Geçirmez Lastikler' then
                                            table.insert(value[6], {'Geçirir', 1, 'damageproof', 0})
                                            table.insert(value[6], {'Kurşun Geçirmez', 2, 'damageproof', 300000, 1})
                                            tuning.selected_upgrade = getElementData(tuning.active_car, 'tuning.bulletProofTires') and 2 or 1
                                        elseif value[4] == 'Kelebek Kapı' then
                                            if isComponentCompatible(tuning.active_car, { 'Automobile', 'Monster Truck', 'Quad' }) then
                                                table.insert(value[6], {'Normal Kapı', 1, 'door', 0})
                                                table.insert(value[6], {'Kelebek Kapı', 2, 'door', 300000})
                                                tuning.selected_upgrade = getElementData(tuning.active_car, 'tuning.lsdDoor') and 2 or 1
                                                tuning.old_upgrade = getElementData(tuning.active_car, 'tuning.lsdDoor') and 2 or 1
                                            end
                                        elseif value[4] == 'Havalı Korna' then
                                            table.insert(value[6], {'Stok Korna', 1, 'horn', 0, 0})
                                            for id=2, 17 do
                                                table.insert(value[6], {'Havalı Korna '..id, id, 'horn', 150000})
                                            end
                                            tuning.selected_upgrade = 1
                                        elseif value[4] == 'Blow Off' then
                                            table.insert(value[6], {'Varsayılan', 1, 'blowoff', 0, 0})
                                            table.insert(value[6], {'Aktif', 2, 'blowoff', 2500000, 1})
                                            tuning.selected_upgrade = getElementData(tuning.active_car, 'tuning.blowOff') == 1 and 2 or 1
                                            tuning.old_upgrade = getElementData(tuning.active_car, 'tuning.blowOff')
                                        elseif value[4] == 'Fire Kit' then
                                            if als[getElementModel(tuning.active_car)] then
                                                table.insert(value[6], {'Varsayılan', 1, 'firekit', 0, 0})
                                                table.insert(value[6], {'Aktif', 2, 'firekit', 5000000, 1})
                                                tuning.selected_upgrade = getElementData(tuning.active_car, 'tuning.fireKit') == 1 and 2 or 1
                                                tuning.old_upgrade = getElementData(tuning.active_car, 'tuning.fireKit')
                                            else
                                                addBox('error', 'Bu araçta '..value[4]..' isimli bir geliştirme mevcut değil.')
                                            end
                                        elseif value[4] == 'Nitro' then
                                            table.insert(value[6], {'Varsayılan', 1, 'nitro', 0, 0})
                                            table.insert(value[6], {'%25', 2, 'nitro', 30000, 25})
                                            table.insert(value[6], {'%50', 3, 'nitro', 40000, 50})
                                            table.insert(value[6], {'%75', 4, 'nitro', 50000, 75})
                                            table.insert(value[6], {'%100', 5, 'nitro', 60000, 100})
                                        elseif value[4] == 'Air Ride' then
                                            if isComponentCompatible(tuning.active_car, { 'Automobile', 'Monster Truck', 'Quad' }) then
                                                table.insert(value[6], {'Varsayılan', 1, 'air-ride', 0, 0})
                                                table.insert(value[6], {'Aktif', 2, 'air-ride', 2500000, 1})
                                                tuning.selected_upgrade = (getElementData(tuning.active_car, 'tuning.airRide') and 2) or 1
                                            end
                                        elseif value[4] == 'Dönüş Açısı' then
                                            if isComponentCompatible(tuning.active_car, { 'Automobile' }) then
                                                local steeringLock = getVehicleHandling(tuning.active_car)['steeringLock']
                                                table.insert(value[6], {'Varsayılan', 1, 'steeringLock', 0, 25})
                                                table.insert(value[6], {'35°', 2, 'steeringLock', 150000, 35})
                                                table.insert(value[6], {'40°', 3, 'steeringLock', 150000, 40})
                                                table.insert(value[6], {'50°', 4, 'steeringLock', 150000, 50})
                                                table.insert(value[6], {'60°', 5, 'steeringLock', 150000, 60})
                                                tuning.selected_upgrade = (steeringLock == 30 and 1) or (steeringLock == 35 and 2) or (steeringLock == 40 and 3) or (steeringLock == 50 and 4) or (steeringLock == 60 and 5) or 1
                                            end
                                        elseif value[4] == 'Jantlar' then
                                            if isComponentCompatible(tuning.active_car, { 'Automobile', 'Monster Truck', 'Quad' }) then
                                                local steeringLock = getVehicleHandling(tuning.active_car)['steeringLock']
                                                table.insert(value[6], {'Varsayılan', 0, 'wheel', 0, 0})
                                                for id=1, 17 do
                                                    table.insert(value[6], {'Özel Jant '..id, id, 'wheel', 2000000})
                                                end
                                                tuning.selected_upgrade = getElementData(tuning.active_car, 'tuning.wheel') or 0
                                                setElementData(localPlayer, 'tuning_vehicle', tuning.active_car)
                                                setElementData(tuning.active_car, 'old_vehicle_wheel', tuning.selected_upgrade)
                                                tuning.old_upgrade = getElementData(tuning.active_car, 'tuning.wheel') or 0
                                            end
                                        end
                                        tuning.tuning_selected = index
                                    else
                                        if onlyModificatedVehicle[getElementModel(tuning.active_car)] then
                                            local compatibleUpgrades = getVehicleCompatibleUpgrades(tuning.active_car, value[5])
                                            compatibleOpticalUpgrades = compatibleUpgrades
                                            equippedTuning = getVehicleUpgradeOnSlot(tuning.active_car, value[5])
                                            value[6] = {}
                                            tuning.currentRow = 0
                                            if #compatibleOpticalUpgrades > 1 then
                                                tuning.tuning_selected = index

                                                table.insert(value[6], {'Orjinal', value[5], 0, 0})
                    
                                                for id, upgrade in pairs(compatibleOpticalUpgrades) do
                                                    table.insert(value[6], {value[4] .. ' ' .. id, id, upgrade, 5000})
                                                end
                                                tuning.old_upgrade = getVehicleUpgradeOnSlot(tuning.active_car, value[5])
                                                tuning.selected_upgrade = getVehicleUpgradeOnSlot(tuning.active_car, value[5])
                                            else
                                                addBox('error', 'Bu araçta '..value[4]..' isimli bir geliştirme mevcut değil.')
                                            end
                                        else
                                            addBox('error', 'Bu araçta '..value[4]..' isimli bir geliştirme mevcut değil.')
                                        end
                                    end
                                end
                            else
                                roundedRectangle('details_values', x+85, y+45+(index*45), w-110, 40, tocolor(25, 25, 25, alpha), 5)
                                dxDrawText(value[1], x+95+value[2], y+45+(index*45)+10+value[3], _, _, tocolor(100, 100, 100, alpha), 1, fonts.FAL)
                                dxDrawText(value[4], x+125, y+45+(index*45)+10, _, _, tocolor(200,200,200, alpha), 1, fonts.medium)
                            end
                        end
                        
                    else
                        dxDrawText(tuning.values[tuning.category_selected][4]..' / '..tuning.values[tuning.category_selected][6][tuning.tuning_selected][4], x, y+h-43, x+w, _, tocolor(200, 200, 200, alpha), 1, fonts.regular, 'center')
                        for index, value in ipairs(tuning.values[tuning.category_selected][6]) do
                            if tuning.tuning_selected == index or isInBox(x+85, y+45+(index*45), 40, 40) then 
                                roundedRectangle('details_values_little', x+85, y+45+(index*45), 40, 40, tocolor(25, 25, 25, alpha), 5)
                                dxDrawText(value[1], x+95+value[2], y+45+(index*45)+10+value[3], _, _, tocolor(35, 100, 150, alpha), 1, fonts.FAL)
                            else
                                roundedRectangle('details_values_little', x+85, y+45+(index*45), 40, 40, tocolor(25, 25, 25, alpha), 5)
                                dxDrawText(value[1], x+95+value[2], y+45+(index*45)+10+value[3], _, _, tocolor(100, 100, 100, alpha), 1, fonts.FAL)
                            end
                        end


                        if isInBox(x+140, y+100, 200, 25) then
                            dxDrawText('', x+140, y+100, _, _, tocolor(100,100,100, alpha), 1, fonts.FAL)
                            dxDrawText(tuning.values[tuning.category_selected][6][tuning.tuning_selected][4], x+165, y+100, _, _, tocolor(100,100,100, alpha), 1, fonts.medium)
                            if getKeyState('mouse1') and tuning.click+200 <= getTickCount() then
                                tuning.click = getTickCount()
                                tuning.tuning_selected = 0
                                moveCameraToDefaultPosition()
                                -- if compatibleOpticalUpgrades and tuning.selected_upgrade and tuning.selected_upgrade > 0 then
                                --     if compatibleOpticalUpgrades[tuning.selected_upgrade] then
                                --         removeVehicleUpgrade(tuning.active_car, compatibleOpticalUpgrades[tuning.selected_upgrade])
                                --     end
                                -- end
                                
                                setVehicleDoorOpenRatio(tuning.active_car, 2, 0, 500)
                                setVehicleDoorOpenRatio(tuning.active_car, 3, 0, 500)
                                if tuning.buy_details and tuning.buy_details[2] then
                                    if tuning.buy_details[2] == 'neon' then
                                        removeNeon(tuning.active_car, true)
                                    elseif tuning.buy_details[2] == 'door' then
                                        setVehicleDoorToLSD(tuning.active_car, tuning.old_upgrade == 2 and true or false)
                                    elseif tuning.buy_details[2] == 'wheel' then
                                        setElementData(tuning.active_car, 'tuning.wheel', tuning.old_upgrade)
                                    else
                                        if tuning.old_upgrade then

                                            if tuning.old_upgrade ~= 0 then
                                                addVehicleUpgrade(tuning.active_car, tuning.old_upgrade)
                                            else
                                                if compatibleOpticalUpgrades and tuning.selected_upgrade and tuning.selected_upgrade > 0 then
                                                    if compatibleOpticalUpgrades[tuning.selected_upgrade] then
                                                        removeVehicleUpgrade(tuning.active_car, compatibleOpticalUpgrades[tuning.selected_upgrade])
                                                    end
                                                end
                                            end

                                        end
                                    end
                                end

                            end
                        else
                            dxDrawText('', x+140, y+100, _, _, tocolor(200, 200, 200, alpha), 1, fonts.FAL)
                            dxDrawText(tuning.values[tuning.category_selected][6][tuning.tuning_selected][4], x+165, y+100, _, _, tocolor(200, 200, 200, alpha), 1, fonts.medium)
                        end
                
                    end

                    counter = 0
                    if tuning.tuning_selected > 0 then
                        if tuning.values[tuning.category_selected] and tuning.values[tuning.category_selected][6] and tuning.values[tuning.category_selected][6][tuning.tuning_selected][6] then
                            for index, value in ipairs(tuning.values[tuning.category_selected][6][tuning.tuning_selected][6]) do
                                if index > tuning.currentRow and counter < tuning.maxShowing then
                                    counter = counter + 1
                                    roundedRectangle('tuning_details_avaible_values', x+150, y+90+(counter*45), w-180, 40, tocolor(35, 35, 35, alpha), 5)

                                    if isInBox(x+160, y+90+(counter*45), w-180, 40) then
                                        dxDrawText(value[1], x+160, y+90+(counter*45)+10, _, _, tocolor(35, 100, 150, alpha), 1, fonts.medium)
                                        dxDrawText(tuning.selected_upgrade == value[2] and 'satın al' or formatMoney(value[4])..'₺', x, y+90+(counter*45)+10, x+w-40, _, tocolor(35, 100, 150, alpha), 1, fonts.medium, 'right')
                                        if getKeyState('mouse1') and tuning.click+200 <= getTickCount() then
                                            tuning.click = getTickCount()

                                            if isBlockedMenuPurchase(value) then
                                                addBox('error', blockedUpgradeMessage)
                                                return
                                            end

                                            if tuning.selected_upgrade == value[2] then
                                                tuning.anim.tick = getTickCount()
                                                tuning.state = 'buy'
                                                return
                                            end

                                            if value[3] == 'neon' then
                                                if value[4] == 0 then
                                                    removeNeon(tuning.active_car, true)
                                                else
                                                    addNeon(tuning.active_car, value[5], true)
                                                end
                                                
                                                tuning.buy_details = {value[1]..' Neon', 'neon', value[4], value[5]}
                                                tuning.selected_upgrade = value[2]
                                            elseif value[3] == 'drivetype' then
                                                tuning.selected_upgrade = value[2]
                                                tuning.buy_details = {value[1], 'drivetype', value[4], value[5]}
                                            elseif value[3] == 'damageproof' then
                                                tuning.selected_upgrade = value[2]
                                                tuning.buy_details = {value[1], 'damageproof', value[4], value[5]}
                                            elseif value[3] == 'door' then
                                                setVehicleDoorToLSD(tuning.active_car, value[2] == 2 and true or false)
                                                setVehicleDoorOpenRatio(tuning.active_car, 2, 1, 500)
                                                setVehicleDoorOpenRatio(tuning.active_car, 3, 1, 500)
                                                tuning.buy_details = {value[1], value[3], value[4], value[5]}
                                                tuning.selected_upgrade = value[2]
                                            elseif value[3] == 'horn' then
                                                if isElement(sound) then stopSound(sound) end
                                                sound = playSound('horns/'..value[2]..'.mp3')
                                                tuning.selected_upgrade = index
                                                tuning.buy_details = {value[1], value[3], value[4], value[2]}   
                                            elseif value[3] == 'air-ride' then
                                                tuning.selected_upgrade = index
                                                tuning.buy_details = {value[1], value[3], value[4], value[5]}   
                                            elseif value[3] == 'steeringLock' then
                                                tuning.selected_upgrade = index
                                                tuning.buy_details = {value[1], value[3], value[4], value[5]}   
                                            elseif value[3] == 'wheel' then
                                                tuning.selected_upgrade = value[2]
                                                setElementData(tuning.active_car, 'tuning.wheel', value[2])
                                                tuning.buy_details = {value[1], value[3], value[4], value[5]}
                                            elseif value[3] == 'blowoff' then
                                                tuning.selected_upgrade = value[2]
                                                tuning.buy_details = {value[1], value[3], value[4], value[5]}
                                            elseif value[3] == 'nitro' then
                                                tuning.selected_upgrade = value[2]
                                                tuning.buy_details = {value[1], value[3], value[4], value[5]}
                                            elseif value[3] == 'firekit' then
                                                tuning.selected_upgrade = value[2]
                                                tuning.buy_details = {value[1], value[3], value[4], value[5]}
                                            else
                                                if value[4] == 0 then
                                                    if tuning.selected_upgrade and tuning.selected_upgrade > 0 then
                                                        removeVehicleUpgrade(tuning.active_car, compatibleOpticalUpgrades[tuning.selected_upgrade])
                                                    end
                                                else
                                                    addVehicleUpgrade(tuning.active_car, value[3])
                                                end
                                                local selectedSlot = tuning.values[tuning.category_selected][6][tuning.tuning_selected][5]
                                                tuning.selected_upgrade = value[2]
                                                tuning.buy_details = {value[1], value[3], value[4], selectedSlot}
                                            end
                                        end
                                    else
                                        dxDrawText(value[1], x+160, y+90+(counter*45)+10, _, _, tocolor(200,200,200, alpha), 1, fonts.medium)
                                        dxDrawText(tuning.selected_upgrade == value[2] and 'satın al' or formatMoney(value[4])..'₺', x, y+90+(counter*45)+10, x+w-40, _, tocolor(200,200,200, alpha), 1, fonts.medium, 'right')
                                    end
                                end
                            end

                            createScrollBar(x + w - 15, y + 150, 2, h-240, #tuning.values[tuning.category_selected][6][tuning.tuning_selected][6], tuning.maxShowing, tuning.currentRow, tocolor(35,35,35, alpha), tocolor(35, 100, 150, alpha))

                        end
                    end
                    

                else

                    if tuning.values[tuning.category_selected][5] == 'color' then
                        vehicleColor = {getVehicleColor(tuning.active_car, true)}
                        vehicleHeadlightColor = {getVehicleHeadLightColor(tuning.active_car)}
                        colorChanged = false

                        if tuning.tuning_selected == 1 then
                            if tuning.savedVehicleColors['all'][1] ~= vehicleColor[1] or tuning.savedVehicleColors['all'][2] ~= vehicleColor[2] or tuning.savedVehicleColors['all'][3] ~= vehicleColor[3] then
                                colorChanged = true
                            end
                        elseif tuning.tuning_selected == 2 then
                            if tuning.savedVehicleColors['all'][4] ~= vehicleColor[4] or tuning.savedVehicleColors['all'][5] ~= vehicleColor[5] or tuning.savedVehicleColors['all'][6] ~= vehicleColor[6] then
                                colorChanged = true
                            end
                        elseif tuning.tuning_selected == 3 then
                            if tuning.savedVehicleColors['headlight'][1] ~= vehicleHeadlightColor[1] or tuning.savedVehicleColors['headlight'][2] ~= vehicleHeadlightColor[2] or tuning.savedVehicleColors['headlight'][3] ~= vehicleHeadlightColor[3] then
                                colorChanged = true
                            end
                        end

                        if colorChanged then
                            if isInBox(x+w-150, y-45, 150, 40) then
                                roundedRectangle('color_buy_select', x+w-150, y-45, 150, 40, tocolor(25,25,25, alpha), 5)
                                if getKeyState('mouse1') and tuning.click+200 <= getTickCount() then
                                    tuning.click = getTickCount()
                                    tuning.anim.tick = getTickCount()
                                    tuning.state = 'buy'
                                    tuning.buy_details = {'Renk', 'color', tuning.values[tuning.category_selected][6][tuning.tuning_selected][3]}
                                end
                            else
                                roundedRectangle('color_buy', x+w-150, y-45, 150, 40, tocolor(15,15,15, alpha), 5)
                            end
                            dxDrawText('Rengi Uygula', x+w-125, y-36, _, _, tocolor(vehicleColor[1],vehicleColor[2],vehicleColor[3], alpha), 1, fonts.medium)
                        end
                    end

                    dxDrawText(tuning.values[tuning.category_selected][4], x, y+h-43, x+w, _, tocolor(200, 200, 200, alpha), 1, fonts.regular, 'center')
                    for index, value in ipairs(tuning.values[tuning.category_selected][6]) do
                        if isInBox(x+85, y+45+(index*45), w-110, 40) then
                            roundedRectangle('tuning_details_values', x+85, y+45+(index*45), w-110, 40, tocolor(35, 35, 35, alpha), 5)
                            dxDrawText(value[1], x+95, y+45+(index*45)+10, _, _, tocolor(35, 100, 150, alpha), 1, fonts.medium)
                            dxDrawText(formatMoney(value[3])..'₺', x+95, y+45+(index*45)+10, x+w-35, _, tocolor(35, 100, 150, alpha), 1, fonts.medium, 'right')
                            if getKeyState('mouse1') and tuning.click+200 <= getTickCount() then
                                tuning.click = getTickCount()

                                if tuning.values[tuning.category_selected][5] == 'color' then
                                    tuning.tuning_selected = index
                                    setVehicleColorsToDefault()
                                    if value[2] == 5 then
                                        createColorPicker(tuning.active_car, x+w+25, y, 250, 200, 'headlight')
                                    else
                                        createColorPicker(tuning.active_car, x+w+25, y, 250, 200, 'color'..value[2])
                                    end
                                else
                                    tuning.click = getTickCount()
                                    if isBlockedMenuPurchase(value, tuning.values[tuning.category_selected][5]) then
                                        addBox('error', blockedUpgradeMessage)
                                        return
                                    end
                                    tuning.anim.tick = getTickCount()
                                    tuning.buy_details = value
                                    tuning.state = 'buy'
                                end
                            end
                        else
                            roundedRectangle('tuning_details_values', x+85, y+45+(index*45), w-110, 40, tocolor(25, 25, 25, alpha), 5)
                            dxDrawText(value[1], x+95, y+45+(index*45)+10, _, _, tocolor(200,200,200, alpha), 1, fonts.medium)
                            dxDrawText(tuning.selected_upgrade == value[2] and 'satın al' or formatMoney(value[3])..'₺', x+95, y+45+(index*45)+10, x+w-35, _, tocolor(200,200,200, alpha), 1, fonts.medium, 'right')
                        end
                    end
                end
            end

        end


    elseif tuning.state == 'buy' then

        if tuning.buy_details then
            dxDrawRectangle(0, 0, screen.x, screen.y, tocolor(0,0,0, alpha))
            dxDrawText('Bu '..string.lower(tuning.buy_details[1])..' geliştirmesini satın almak istiyor musunuz?\nBunun karşılığında '..formatMoney(tuning.buy_details[3])..'₺ ödeyeceksiniz.', 0, 0, screen.x, screen.y, tocolor(239, 240, 240, alpha), 1, fonts.medium, 'center', 'center')
            
            local x, y = (screen.x)/2-50, (screen.y/2)
            if isInBox(x-75, y+35, 85, 35) then
                dxDrawText('Onaylıyorum.', x-75, y+35, _, _, tocolor(150, 150, 150, alpha), 1, fonts.regular)
                if getKeyState('mouse1') and getTickCount() > tuning.click then
                    tuning.click = getTickCount() + 300
                    if isBlockedBuyDetails(tuning.buy_details) then
                        addBox('error', blockedUpgradeMessage)
                        tuning.state = 'visible'
                        tuning.anim.tick = getTickCount()
                        return
                    end
                    local money = getElementData(localPlayer, 'money') or 0
                    if money >= tuning.buy_details[3] then
                        triggerServerEvent('discord.sendMessage',
                        localPlayer,
                        "modifiye-log",
                        ':detective: `(Araç ID:'..(getElementData(tuning.active_car, 'dbid') or -1)..')` Başarıyla `'..getPlayerName(localPlayer):gsub('_',' ')..'` isimli oyuncu `'..tuning.buy_details[2]..'` kategorideki `'..tuning.buy_details[1]..'` isimli ürünü `'..formatMoney(tuning.buy_details[3])..'₺` vererek satın aldı.')

                        if tuning.buy_details[2] == 'color' then
                            tuning.savedVehicleColors['all'] = {getVehicleColor(tuning.active_car, true)}
                            tuning.savedVehicleColors['headlight'] = {getVehicleHeadLightColor(tuning.active_car)}
                            triggerServerEvent('tuning -> color', localPlayer, localPlayer, tuning.buy_details[3], tuning.active_car, tuning.savedVehicleColors['all'], tuning.savedVehicleColors['headlight'])
                            tuning.state = 'visible'
                            tuning.anim.tick = getTickCount()
                        elseif string.find(tuning.buy_details[1], 'STAGE') then
                            if not onlyNotStageModificatedVehicle[getElementModel(tuning.active_car)] then
                                triggerServerEvent('tuning -> server', localPlayer, localPlayer, 'stage', tuning.buy_details[2], tuning.buy_details[3], tuning.active_car)
                                tuning.selected_upgrade = tuning.buy_details[2]
                            else
                                addBox('error', 'Bu işlemi bu araca yapamazsınız.')
                            end
                        elseif string.find(tuning.buy_details[1], 'Depo') then
                            triggerServerEvent('tuning -> server', localPlayer, localPlayer, 'fuel', tuning.buy_details[2], tuning.buy_details[3], tuning.active_car)
                            tuning.selected_upgrade = tuning.buy_details[2]
                        elseif tuning.buy_details[2] == 'neon' then
                            triggerServerEvent('tuning -> server', localPlayer, localPlayer, 'takeMoney', _, tuning.buy_details[3], tuning.active_car)
                            saveNeon(tuning.active_car, tuning.buy_details[4], true)
                            tuning.tuning_selected = 0
                            tuning.selected_upgrade = tuning.buy_details[2]
                        elseif tuning.buy_details[2] == 'door' then
                            triggerServerEvent('tuning -> server', localPlayer, localPlayer, 'takeMoney', _, tuning.buy_details[3], tuning.active_car)
                            tuning.tuning_selected = 0
                            tuning.selected_upgrade = tuning.buy_details[2]
                        elseif tuning.buy_details[2] == 'horn' then
                            triggerServerEvent('tuning -> server', localPlayer, localPlayer, 'takeMoney', _, tuning.buy_details[3], tuning.active_car)
                            setElementData(tuning.active_car, 'tuning.horn', tuning.buy_details[4])
                            tuning.tuning_selected = 0
                            tuning.selected_upgrade = tuning.buy_details[2]
                        elseif tuning.buy_details[2] == 'drivetype' then
                            triggerServerEvent('tuning -> server', localPlayer, localPlayer, tuning.buy_details[2], tuning.buy_details[4], tuning.buy_details[3], tuning.active_car)
                            tuning.tuning_selected = 0
                        elseif tuning.buy_details[2] == 'damageproof' then
                            triggerServerEvent('tuning -> server', localPlayer, localPlayer, 'takeMoney', _, tuning.buy_details[3], tuning.active_car)
                            setElementData(tuning.active_car, 'tuning.bulletProofTires', tuning.buy_details[4])
                            tuning.tuning_selected = 0
                        elseif tuning.buy_details[2] == 'air-ride' then
                            triggerServerEvent('tuning -> server', localPlayer, localPlayer, 'takeMoney', _, tuning.buy_details[3], tuning.active_car)
                            setElementData(tuning.active_car, 'tuning.airRide', tuning.buy_details[4] == 1 and true or false)
                            tuning.tuning_selected = 0
                        elseif tuning.buy_details[2] == 'steeringLock' then
                            triggerServerEvent('tuning -> server', localPlayer, localPlayer, tuning.buy_details[2], tuning.buy_details[4], tuning.buy_details[3], tuning.active_car)
                            tuning.tuning_selected = 0
                        elseif tuning.buy_details[2] == 'wheel' then
                            triggerServerEvent('tuning -> server', localPlayer, localPlayer, 'takeMoney', _, tuning.buy_details[3], tuning.active_car)
                            tuning.old_upgrade = getElementData(tuning.active_car, 'tuning.wheel') or 0
                            tuning.tuning_selected = 0
                            
                            setElementData(localPlayer, 'tuning_vehicle', nil)
                            setElementData(tuning.active_car, 'old_vehicle_wheel', nil)

                        elseif tuning.buy_details[2] == 'blowoff' then
                            triggerServerEvent('tuning -> server', localPlayer, localPlayer, 'takeMoney', _, tuning.buy_details[3], tuning.active_car)
                            setElementData(tuning.active_car, 'tuning.blowOff', tuning.buy_details[4])
                            tuning.old_upgrade = getElementData(tuning.active_car, 'tuning.blowOff') or 0
                            tuning.tuning_selected = 0
                        elseif tuning.buy_details[2] == 'firekit' then
                            triggerServerEvent('tuning -> server', localPlayer, localPlayer, 'takeMoney', _, tuning.buy_details[3], tuning.active_car)
                            setElementData(tuning.active_car, 'tuning.fireKit', tuning.buy_details[4])
                            tuning.old_upgrade = getElementData(tuning.active_car, 'tuning.fireKit') or 0
                            tuning.tuning_selected = 0
                        elseif tuning.buy_details[2] == 'nitro' then
                            triggerServerEvent('tuning -> server', localPlayer, localPlayer, 'nitro', tuning.buy_details[4], tuning.buy_details[3], tuning.active_car)
                            tuning.tuning_selected = 0
                        elseif tuning.buy_details[2] == 'suspansion' then
                            triggerServerEvent('tuning -> server', localPlayer, localPlayer, 'takeMoney', _, tuning.buy_details[3], tuning.active_car)
                            suspansion = getVehicleHandling(tuning.active_car)["suspensionFrontRearBias"]
                            tuning.old_upgrade = suspansion
                            tuning.suspansion = false
                            tuning.tuning_selected = 0
                        elseif tuning.buy_details[2] == 'tires' then
                            triggerServerEvent('tuning -> server', localPlayer, localPlayer, 'takeMoney', _, tuning.buy_details[3], tuning.active_car)
                            tuning.savedVehicleTireDetails = {
                                f_camber = getElementData(tuning.active_car, 'tuning.wheel.camber_front') or 0,
                                f_size = getElementData(tuning.active_car, 'tuning.wheel.size_front') or 0.75,
                                f_tires = getElementData(tuning.active_car, 'tuning.wheel.tire_size_front') or 1,
                                f_spacer = getElementData(tuning.active_car, 'tuning.wheel.spacer_front') or 0,

                                r_camber = getElementData(tuning.active_car, 'tuning.wheel.camber_rear') or 0,
                                r_size = getElementData(tuning.active_car, 'tuning.wheel.size_rear') or 0.75,
                                r_tires = getElementData(tuning.active_car, 'tuning.wheel.tire_size_rear') or 1,
                                r_spacer = getElementData(tuning.active_car, 'tuning.wheel.spacer_rear') or 0,
                            }
                            tuning.old_upgrade = {['front'] = getVehicleWheelSize(tuning.active_car, 'front'), ['rear'] = getVehicleWheelSize(tuning.active_car, 'rear')}
                        elseif compatibleOpticalUpgrades then
                            if tuning.buy_details[2] == 0 then
                                triggerServerEvent('tuning -> server', localPlayer, localPlayer, 'upgrade', 'remove', tuning.buy_details[3], tuning.active_car, tuning.buy_details[4])
                            else
                                triggerServerEvent('tuning -> server', localPlayer, localPlayer, 'upgrade', 'add', tuning.buy_details[3], tuning.active_car, tuning.buy_details[2])
                            end
                            tuning.selected_upgrade = tuning.buy_details[2]
                            tuning.tuning_selected = 0
                        end
                        tuning.percent = 0
                        tuning.state = 'loading'
                        tuning.anim.tick = getTickCount()
                    else
                        addBox('error', 'Bu işlemi alacak kadar paranız yok.')
                    end
                end
            else
                dxDrawText('Onaylıyorum.', x-75, y+35, _, _, tocolor(239, 240, 240, alpha), 1, fonts.regular)
            end

            if isInBox(x+75, y+35, 90, 35) then
                dxDrawText('Reddediyorum.', x+75, y+35, _, _, tocolor(150, 150, 150, alpha), 1, fonts.regular)
                if getKeyState('mouse1') and getTickCount() > tuning.click then
                    tuning.click = getTickCount() + 300
                    tuning.state = 'visible'
                    tuning.anim.tick = getTickCount()
                end
            else
                dxDrawText('Reddediyorum.', x+75, y+35, _, _, tocolor(239, 240, 240, alpha), 1, fonts.regular)
            end
        else
            tuning.state = 'visible'
            tuning.anim.tick = getTickCount()
        end

    elseif tuning.state == 'loading' then

        dxDrawRectangle(0, 0, screen.x, screen.y, tocolor(0,0,0, alpha))
        dxDrawText('Geliştirme aracınıza ekleniyor..', 0, 0, screen.x, screen.y, tocolor(239, 240, 240, alpha), 1, fonts.medium, 'center', 'center')
        
        if tuning.percent == 100 then
            tuning.state = 'visible'
            tuning.anim.tick = getTickCount()
        elseif tuning.percent < 100 then
            tuning.percent = tuning.percent + 0.5
        end

        dxDrawText('%'..math.floor(tuning.percent), 0, 0, screen.x, screen.y+75, tocolor(239, 240, 240, alpha), 1, fonts.medium, 'center', 'center')
        
    end

    
    for index, value in ipairs(cache_notifys) do

        local y = (index*50) - 30

        if value.n_tick + value.n_show_time - getTickCount() < 0 then
            table.remove(cache_notifys, index)
        end

        roundedRectangle('loading_side', 15, y, value.n_weight, 45, tocolor(15,15,15,math.min(alpha,200), 5))
        -- dxDrawImage(25, y+12, 20, 20, 'files/loading.png', loginDetails.backgroundLoading,0,0, tocolor(255,255,255,alpha))
        dxDrawText(value.n_text, 25, y+12, _, _, tocolor(200, 200, 200), 1, fonts.medium)
    end

end

-- toggleTuning()

function onClientKey(button,state)
    if not isInBox(x-25, y, w+50, h+500) then
        if tuning.toggle and tuning.active_car then
            if button == 'mouse_wheel_up' then
                if isCursorShowing() and not isMTAWindowActive() then
                    cameraSettings['zoom'] = math.max(cameraSettings['zoom'] - 5, 15)
                    cameraSettings['zoomTick'] = getTickCount()
                end
            elseif button == 'mouse_wheel_down' then
                if isCursorShowing() and not isMTAWindowActive() then
                    cameraSettings['zoom'] = math.min(cameraSettings['zoom'] + 5, 120)
                    cameraSettings['zoomTick'] = getTickCount()
                end
            end
        end
    else
        if tuning.tuning_selected > 0 then
            if tuning.values[tuning.category_selected] and tuning.values[tuning.category_selected][6] and tuning.values[tuning.category_selected][6][tuning.tuning_selected][6] then
                if button == 'mouse_wheel_down' or button == 'arrow_d' then
                    if (tuning.currentRow + tuning.maxShowing) < #tuning.values[tuning.category_selected][6][tuning.tuning_selected][6] then
                        tuning.currentRow = tuning.currentRow + 1
                    end	
                elseif button == 'mouse_wheel_up' or button == 'arrow_u' then
                    if tuning.currentRow >= 1 then
                        tuning.currentRow = tuning.currentRow - 1
                    end
                end
            end
        end
    end
end

function isComponentCompatible(vehicle, vehicleType)
    if vehicle and vehicleType then
        if type(vehicleType) == 'string' then
            if getVehicleType(vehicle) == vehicleType then
                return true
            end
        elseif type(vehicleType) == 'table' then
            local typeFounded = false

            for _, modelType in pairs(vehicleType) do
                if modelType == getVehicleType(vehicle) then
                    typeFounded = true
                end
            end

            if typeFounded then
                return true
            end
        end
    end

    return false
end

function moveCameraToComponent(component, offsetX, offsetZ, zoom)
    if component then
        local _, _, vehicleRotation = getElementRotation(tuning.active_car)

        offsetX = offsetX or cameraSettings['defaultX']
        offsetZ = offsetZ or 15
        zoom = zoom or 9

        local cameraRotation = vehicleRotation + offsetX

        cameraSettings['moveState'] = 'moveToElement'
        cameraSettings['moveTick'] = getTickCount()
        cameraSettings['viewingElement'] = component
        cameraSettings['currentX'] = math.rad(cameraRotation)
        cameraSettings['currentY'] = math.rad(cameraRotation)
        cameraSettings['currentZ'] = math.rad(offsetZ)
        cameraSettings['distance'] = zoom
    end
end

function isValidComponent(vehicle, componentName)
    if vehicle and componentName then
        for component in pairs(getVehicleComponents(vehicle)) do
            if componentName == component then
                return true
            end
        end
    end
    return false
end

function setCameraAndComponentVisible(camera)
    if getVehicleType(tuning.active_car) == 'Automobile' then
        if camera then
            local cameraSetting = camera

            if isValidComponent(tuning.active_car, cameraSetting[1]) then
                moveCameraToComponent(cameraSetting[1], cameraSetting[2], cameraSetting[3], cameraSetting[4])
            end

            if cameraSetting[5] then
                setVehicleComponentVisible(tuning.active_car, cameraSetting[1], false)
            end
        end
    end
end

function getPositionFromElementOffset(element, offsetX, offsetY, offsetZ)
    local elementMatrix = getElementMatrix(element)
    local elementX = offsetX * elementMatrix[1][1] + offsetY * elementMatrix[2][1] + offsetZ * elementMatrix[3][1] + elementMatrix[4][1]
    local elementY = offsetX * elementMatrix[1][2] + offsetY * elementMatrix[2][2] + offsetZ * elementMatrix[3][2] + elementMatrix[4][2]
    local elementZ = offsetX * elementMatrix[1][3] + offsetY * elementMatrix[2][3] + offsetZ * elementMatrix[3][3] + elementMatrix[4][3]

    return elementX, elementY, elementZ
end

function moveCameraToDefaultPosition()
    cameraSettings['moveState'] = 'backToVehicle'
    cameraSettings['moveTick'] = getTickCount()
    cameraSettings['viewingElement'] = tuning.active_car

    cameraSettings['currentX'] = cameraSettings['defaultX']
    cameraSettings['currentY'] = cameraSettings['defaultX']
    cameraSettings['currentZ'] = math.rad(15)
    cameraSettings['distance'] = 9

    if tuning.active_car then
        for component in pairs(getVehicleComponents(tuning.active_car)) do
            setVehicleComponentVisible(tuning.active_car, component, true)
        end
    end
    if (getElementData(tuning.active_car, 'tuning.wheel') or 0) > 0 then
        setVehicleComponentVisible(tuning.active_car, 'wheel_lf_dummy', false)
        setVehicleComponentVisible(tuning.active_car, 'wheel_rf_dummy', false)
        setVehicleComponentVisible(tuning.active_car, 'wheel_lb_dummy', false)
        setVehicleComponentVisible(tuning.active_car, 'wheel_rb_dummy', false)
    end

end

function setVehicleColorsToDefault()
    local vehicleColor = tuning.savedVehicleColors['all']
    local vehicleLightColor = tuning.savedVehicleColors['headlight']

    setVehicleColor(tuning.active_car, vehicleColor[1], vehicleColor[2], vehicleColor[3], vehicleColor[4], vehicleColor[5], vehicleColor[6], vehicleColor[7], vehicleColor[8], vehicleColor[9])
    setVehicleHeadLightColor(tuning.active_car, vehicleLightColor[1], vehicleLightColor[2], vehicleLightColor[3])
end

addEventHandler("onClientVehicleDamage", root, function(_, _, _, _, _, _, tyre)
    if getElementData(source, "tuning.bulletProofTires") then
        if tyre == 0 or tyre == 1 or tyre == 2 or tyre == 3 then
            cancelEvent()
        end
    end
end)


function addBox(type, text)
    table.insert(cache_notifys, {
        n_type = type,
        n_text = text,
        n_show_time = #text * 100,
        n_weight = dxGetTextWidth(text, 1, fonts.medium)+20,
        n_tick = getTickCount(),
    })
end
addEvent('account -> infobox', true)
addEventHandler('account -> infobox', root, addBox)

-- function reloadStartModifications()
--     -- if thePlayer == getLocalPlayer() then
--         if tuning.old_upgrade then
--             if tuning.buy_details and tuning.buy_details[2] then
--                 if tuning.buy_details[2] == 'neon' then
--                     removeNeon(tuning.active_car, true)
--                 elseif tuning.buy_details[2] == 'door' then
--                     setVehicleDoorToLSD(tuning.active_car, tuning.old_upgrade == 2 and true or false)
--                 elseif tuning.buy_details[2] == 'wheel' then
--                     setElementData(tuning.active_car, 'tuning.wheel', tuning.old_upgrade)
--                 end
--             end
--         end
--     -- end
-- end
-- bindKey('7', 'down', reloadStartModifications)
-- addEvent('reloadStartModifications', true)
-- addEventHandler('reloadStartModifications', root, reloadStartModifications)

-- -- addEventHandler("onClientPlayerQuit", getRootElement(), function() if source == localPlayer then reloadStartModifications() end end)
