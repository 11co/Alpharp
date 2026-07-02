local officers = {}
local blips = {}

function refreshPeds(peds)
    for index, value in pairs(officers) do
        destroyElement(index)
    end
    officers = {}
    for index, value in pairs(peds) do
        jack = createPed(240, value['x'], value['y'], value['z'], value['rotation'])
        createBlip(value['x'], value['y'], 0, 41, 0, 255, 0, 0, 255, 0, 0)
        officers[jack] = true
        setElementData(jack, 'autopark.officer', true)
        setElementData(jack, 'autopark.id', value['id'])
        setElementFrozen(jack, true)
    end
end
addEvent('autopark -> refresh', true)
addEventHandler('autopark -> refresh', root, refreshPeds)

setTimer(
    function()
        local x, y, z = getElementPosition(localPlayer)
        for key, element in ipairs(getElementsWithinRange(x, y, z, 5, 'ped')) do
            if getElementData(element, 'autopark.officer') then
                local x, y, z = getElementPosition(element)
                local cx, cy, cz = getCameraMatrix()
                local elementDimension = getElementDimension(element)
                local dim = getElementDimension(localPlayer)
                if getDistanceBetweenPoints3D(cx, cy, cz, x, y, z) <= 20 and elementDimension == dim then
                    local px, py, pz = getScreenFromWorldPosition(x, y, z+1.2, 0.05)
                    if px and isLineOfSightClear(cx, cy, cz, x, y, z, true, false, false, true, true, false, false) then
                        text = 'Etkileşime geçmek için `h`'
                        dxDrawText(text, px + 11, py + 111, px, py, tocolor(0, 0, 0, 255), 1, fonts.medium, 'center', 'center', false, false)
                        dxDrawText(text, px + 10, py + 110, px, py, tocolor(255, 255, 255, 255), 1, fonts.medium, 'center', 'center', false, false)

                        if getElementData(localPlayer, 'adminlevel') > 0 then
                            local px, py, pz = getScreenFromWorldPosition(x, y, z, 0.05)
                            if px and isLineOfSightClear(cx, cy, cz, x, y, z, true, false, false, true, true, false, false) then
                                text = getElementData(element, 'autopark.id')
                                dxDrawText(text, px + 11, py + 111, px, py, tocolor(0, 0, 0, 255), 1, fonts.medium, 'center', 'center', false, false)
                                dxDrawText(text, px + 10, py + 110, px, py, tocolor(255, 255, 255, 255), 1, fonts.medium, 'center', 'center', false, false)
                            end
                        end
                    end
                end
            end
        end
    end, 0, 0
)

addEventHandler("onClientKey", root,
    function(button, press)
        if not isChatBoxInputActive() and not isConsoleActive() then
            if press then
                if button == 'h' then
                    local vehicle = getPedOccupiedVehicle(localPlayer)
                    local player_dimension, player_interior = getElementDimension(localPlayer), getElementInterior(localPlayer)
                    local player_x, player_y, player_z = getElementPosition(localPlayer)

                    for element, index in pairs(officers) do
                        if isElement(element) then
                            local element_x, element_y, element_z = getElementPosition(element)
                            local element_dimension, element_interior = getElementDimension(element), getElementInterior(element)
                            if element_dimension == player_dimension and player_interior == player_interior then
                                local distance = getDistanceBetweenPoints3D(element_x, element_y, element_z, player_x, player_y, player_z)
                                if distance < 5 then
                                    if vehicle then
                                        if getElementData(vehicle, 'handbrake') == 1 then
                                            triggerServerEvent('autopark -> server', localPlayer, localPlayer, 'send')
                                        else
                                            exports.infobox:addBox('error', 'Lütfen aracınızın el frenini kaldırınız.')
                                        end
                                    else
                                        if not getElementData(localPlayer, 'dead') or getElementData(localPlayer, 'dead') == 0 then
                                            triggerServerEvent('autopark -> server', localPlayer, localPlayer, 'get')
                                        end
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
    end
)


local render = {state='none'}
function toggleRender(vehicles)
    if render.state == 'none' then
        addEventHandler('onClientRender', root, renderWindow)
        addEventHandler('onClientKey', root, parkClick)
        render.state = 'open'
        render.tick = getTickCount()
        render.click = 0
        render.list = vehicles
        guiSetInputEnabled(true)
        showCursor(true)
        setElementFrozen(localPlayer, true)
        setElementData(localPlayer, 'mjolnir.park', true)
    else
        render.state = 'close'
        render.tick = getTickCount()
        setElementData(localPlayer, 'mjolnir.park', false)
    end
end
addEvent('autopark -> toggle', true)
addEventHandler('autopark -> toggle', root, toggleRender)

local screen = {guiGetScreenSize()}
local w, h = 400, 400
local x, y = (screen[1]-w)/2, (screen[2]-h)/2
local currentRow, maxShowing = 0, 9

function renderWindow()

    local duration = ( getTickCount( ) - render.tick ) / 200

    if render.state == 'open' then
        alpha = interpolateBetween( 15, 0, 0, 240, 0, 0, duration, 'Linear' )
    elseif render.state == 'close' then
        alpha = interpolateBetween( 240, 0, 0, 15, 0, 0, duration, 'Linear' )
        if duration >= 1 then
            removeEventHandler('onClientRender', root, renderWindow)
            removeEventHandler('onClientKey', root, parkClick)
            render.state = 'none'
            guiSetInputEnabled(false)
            showCursor(false)
            setElementFrozen(localPlayer, false)
        end
    end

    w, h = 350, 90+(math.min(10, #render.list)*44)
    x, y = (screen[1]-w)/2, (screen[2]-h)/2

    roundedRectangle('mainBackground'..y, x, y, w, h, tocolor(0,0,0,alpha), 5)
    local closeHovered = isInBox(x+w-82, y+29, 60, 29)
    if closeHovered then
        roundedRectangle('closeButtonBgHover', x+w-82, y+29, 60, 29, tocolor(150, 30, 30, alpha), 5)
        dxDrawText('Kapat', x+w-82, y+35, x+w-22, 0, tocolor(255, 255, 255, alpha), 1, fonts.regular, 'center')
        if getKeyState('mouse1') and render.click+200 <= getTickCount() then
            render.click = getTickCount()
            toggleRender()
        end
    else
        roundedRectangle('closeButtonBg', x+w-82, y+29, 60, 29, tocolor(15, 15, 15, alpha), 5)
        dxDrawText('Kapat', x+w-82, y+35, x+w-22, 0, tocolor(180, 180, 180, alpha), 1, fonts.regular, 'center')
    end
    dxDrawText('Otopark', x+25, y+25, 0, 0, tocolor(255, 255, 255, alpha), 1, fonts.medium)
    dxDrawText('Araçlarınız listelendi.', x+25, y+45, 0, 0, tocolor(150, 150, 150, alpha), 1, fonts.regular)

    local count = 0
    for index, value in ipairs(render.list) do
        if index > currentRow and count <= maxShowing then
            count = count + 1

            local vehicleState = "Dışarıda"

            if tonumber(value.deleted) > 0 then
                vehicleState = "Silinmiş"
            elseif value.impounded == 1 then
                vehicleState = "Bağlanmış"
            elseif tonumber(value.otopark or 0) > 0 then
                vehicleState = "Çekilmiş"
            elseif tonumber(value.secondHand or 0) > 0 then
                vehicleState = "Garajda"
            end
            
            roundedRectangle('value_main', x+15, y+35+(count*43), w-30, 40, tocolor(15, 15, 15, alpha), 5)
            local vehicleName = exports['al_description']:vehicleName(value['model'])..' ('..value['id']..')'..' ('..vehicleState..')'
            if isInBox(x+15, y+35+(count*43), w-30, 40) then
                roundedRectangle('value_main_s', x+15, y+35+(count*43), w-30, 40, tocolor(255, 255, 255, alpha), 1, true)
                dxDrawText(vehicleName, x+25, y+46+(count*43), _, _, tocolor(255, 255, 255, alpha), 1, fonts.regular)

                if isInBox(x+w-50, y+45+(count*43), 25, 25) then
                    dxDrawText('', x+w-50, y+45+(count*43), _, _, tocolor(200, 200, 200, alpha), 1, fonts.FAL)
                    if getKeyState('mouse1') and render.click+200 <= getTickCount() then
                        render.click = getTickCount()
                        if vehicleState == 'Garajda' or vehicleState == 'Dışarıda' or vehicleState == 'Silinmiş' or vehicleState == 'Bağlanmış' then
                            triggerServerEvent('autopark -> server', localPlayer, localPlayer, 'getVehicle', value['id'], vehicleState)
                            toggleRender()
                        else
                            exports.infobox:addBox('error', 'Bu araç otoparktan çıkartılamaz.')
                        end
                    end
                else
                    dxDrawText('', x+w-50, y+45+(count*43), _, _, tocolor(50, 50, 50, alpha), 1, fonts.FAL)
                end

            else
                dxDrawText(vehicleName, x, y+46+(count*43), x+w, _, tocolor(200, 200, 200, alpha), 1, fonts.regular, 'center')
            end
          
        end
    end

    createScrollBar(x + w - 10, y+80, 2, h-100, #render.list-1, maxShowing, currentRow, tocolor(76,76,76,alpha), tocolor(66, 135, 245, alpha))


end

function parkClick(button,state)
    if render.state ~= 'none' then 
        if button == 'mouse_wheel_down' or button == 'arrow_d' then
            if (currentRow + maxShowing) < #render.list-1 then
                currentRow = currentRow + 1
            end	
        elseif button == 'mouse_wheel_up' or button == 'arrow_u' then
            if currentRow >= 1 then
                currentRow = currentRow - 1
            end
        end
    end
end


triggerServerEvent('autopark -> server', localPlayer, localPlayer, 'getAllPeds')
