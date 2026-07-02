function clearMemory() local oldGarbage = math.floor(collectgarbage("count")) collectgarbage() outputDebugString(string.lower(getResourceName(getThisResource())).." collected "..oldGarbage-math.floor(collectgarbage("count")).." of "..oldGarbage.."KB") end setTimer(clearMemory, 1800000, 0) addCommandHandler("lag", clearMemory)

local screen = {guiGetScreenSize()}
local x, y = 0, 0
local screenSource	= dxCreateScreenSource(screen[1], screen[2])

local carshops_cars = {}

local ped = createPed(240, 1764.6822509766, -1357.9248046875, 13.890842437744, 90)
setElementInterior(ped, 0)
setElementDimension(ped, 0)
setElementFrozen(ped, true)

addEventHandler('onClientClick', root, function(b, s, _, _, _, _, _, elem)
    if b == 'right' and s == 'down' and elem == ped then
        triggerServerEvent('carshop -> server', localPlayer, 'getVehicles')
    end
end)


addEvent('carshop -> client', true)
addEventHandler('carshop -> client', root,
    function(table)
        carshops_cars = table 
        toggleCarshop()
    end
)

local carshop = {
    menu_state = 'none',

    selected_color = 1,
    colors = {
        {200,200,200},
        {200,0,0},
        {0,200,0},
        {200,200,0},
        {0,0,0},
    },

    spawn = {x=324.375, y=2521.396484375, z=16.808149337769},
    infoboxText = '',
}

function toggleCarshop() 
    if carshop.menu_state ~= 'open' then
        setElementFrozen(localPlayer, true)
        setElementVelocity(localPlayer, 0, 0, 0)
        carshop.menu_state = 'open'
        carshop.menu = 'show_cars'
        carshop.tick = getTickCount()
        carshop.lastClick = 0
        carshop.selected_vehicle = 1
        showCursor(true)
        showChat(false)
        setElementData(localPlayer, 'toggleHuds', true)
        addEventHandler('onClientRender', root, renderCarshop)
        refreshCar()
        if not carshop.shader then carshop.shader = dxCreateShader("vignette.fx") end
    else
        carshop.lastClick = getTickCount()
        carshop.menu_state = 'close'
        carshop.tick = getTickCount()
    end
end

function refreshCar()
    if isElement(carshop.car) then destroyElement(carshop.car) end
    carshop.car = createVehicle(carshops_cars[carshop.selected_vehicle].vehicle_gta_id, carshop.spawn.x, carshop.spawn.y, carshop.spawn.z)
    setVehicleColor(carshop.car, unpack(carshop.colors[1]))
    carshop.selected_color = 1
    setElementFrozen(carshop.car, true)
    setCameraMatrix(carshop.spawn.x+4, carshop.spawn.y+8, carshop.spawn.z+2, carshop.spawn.x-45, carshop.spawn.y-70, carshop.spawn.z-15)
end

function renderCarshop()

    local duration = ( getTickCount( ) - carshop.tick ) / 200

    if carshop.menu_state == 'open' then
        alpha = interpolateBetween( 15, 0, 0, 240, 0, 0, duration, 'Linear' )
	elseif carshop.menu_state == 'close' then
		alpha = interpolateBetween( 240, 0, 0, 15, 0, 0, duration, 'Linear' );
		if duration >= 1 then
            setElementFrozen(localPlayer, false)
            showCursor(false)
            setElementData(localPlayer, 'toggleHuds', false)
            removeEventHandler('onClientRender', root, renderCarshop)
            if isElement(carshop.car) then destroyElement(carshop.car) end
            setCameraTarget(localPlayer)
            showChat(true)
            triggerServerEvent('carshop -> server', localPlayer, 'setPos')
		end
    end

    dxUpdateScreenSource(screenSource)
    dxSetShaderValue(carshop.shader, "ScreenSource", screenSource)
    dxSetShaderValue(carshop.shader, "radius", 6)
    dxSetShaderValue(carshop.shader, "darkness", 1)
    dxDrawImage(0, 0, screen[1], screen[2], carshop.shader)

    dxDrawRectangle(0, 0, screen[1], 55, tocolor(15,15,15, alpha))
    dxDrawText('', 15, 17, _, _, tocolor(200,200,200,alpha), 1, fonts.FAL)
    dxDrawText('Araç Galerisi', 50, 18, _, _, tocolor(200,200,200,alpha), 1, fonts.medium)

    if isInBox(screen[1]-35, 17, 25, 25) or getKeyState('backspace') then
        dxDrawText('', screen[1]-35, 17, _, _, tocolor(200,200,200,math.min(alpha,95)), 1, fonts.FAL)
        if (getKeyState('mouse1') or getKeyState('backspace')) and carshop.lastClick+200 <= getTickCount() then
            carshop.lastClick = getTickCount()
            carshop.menu_state = 'close'
            carshop.tick = getTickCount()
        end
    else
        dxDrawText('', screen[1]-35, 17, _, _, tocolor(200,200,200,alpha), 1, fonts.FAL)
    end

    roundedRectangle('vehiclename_bacground', 15,75,35,35,5, tocolor(15,15,15,alpha))
    dxDrawText('', 23, 82, _, _, tocolor(200,200,200,alpha), 1, fonts.FAL)


    if not privacyVehicle[carshops_cars[carshop.selected_vehicle].vehicle_gta_id] then
        vehicleStock = (carshops_cars[carshop.selected_vehicle].vehicle_stock == 0 and 'elimizde yok' or carshops_cars[carshop.selected_vehicle].vehicle_stock)
    else 
        vehicleStock = 'Sınırsız'
    end

    dxDrawText(carshops_cars[carshop.selected_vehicle].vehicle_name..' (stok: '..vehicleStock..')', 60, 82, _, _, tocolor(200,200,200,alpha), 1, fonts.medium)

    dxDrawText(formatMoney(carshops_cars[carshop.selected_vehicle].vehicle_price)..'₺', screen[1], 82, screen[1]-25, _, tocolor(200,200,200,alpha), 1, fonts.medium, 'right')

    dxDrawText('Hız', 20, 135, _, _, tocolor(200,200,200,alpha), 1, fonts.medium)
    dxDrawText('', 50, 133, _, _, tocolor(200,200,200,alpha), 1, fonts.FAL)
    dxDrawRectangle(20, 165, 200, 3, tocolor(100,100,100,alpha))
    dxDrawRectangle(20, 165, carshops_cars[carshop.selected_vehicle].vehicle_speed/2, 3, tocolor(200,200,55,alpha))
    dxDrawText(carshops_cars[carshop.selected_vehicle].vehicle_speed..' km/h', 145, 135, _, _, tocolor(200,200,200,alpha), 1, fonts.medium)

    local y = y + 55

    dxDrawText('Devirlenme', 20, y+135, _, _, tocolor(200,200,200,alpha), 1, fonts.medium)
    dxDrawText('', 110, y+133, _, _, tocolor(200,200,200,alpha), 1, fonts.FAL)
    dxDrawRectangle(20, y+165, 200, 3, tocolor(100,100,100,alpha))
    dxDrawRectangle(20, y+165, carshops_cars[carshop.selected_vehicle].vehicle_acceleration*2, 3, tocolor(200,200,55,alpha))
    dxDrawText(carshops_cars[carshop.selected_vehicle].vehicle_acceleration..' m/c', 165, y+135, _, _, tocolor(200,200,200,alpha), 1, fonts.medium)

    local y = y + 55

    dxDrawText('Fren', 20, y+135, _, _, tocolor(200,200,200,alpha), 1, fonts.medium)
    dxDrawText('', 60, y+133, _, _, tocolor(200,200,200,alpha), 1, fonts.FAL)
    dxDrawRectangle(20, y+165, 200, 3, tocolor(100,100,100,alpha))
    dxDrawRectangle(20, y+165, carshops_cars[carshop.selected_vehicle].vehicle_brake*2, 3, tocolor(200,200,55,alpha))
    dxDrawText(carshops_cars[carshop.selected_vehicle].vehicle_brake..' cm', 170, y+135, _, _, tocolor(200,200,200,alpha), 1, fonts.medium)

    local y = y + 55

    dxDrawText('Renk', 20, y+135, _, _, tocolor(200,200,200,alpha), 1, fonts.medium)
    dxDrawText('', 60, y+133, _, _, tocolor(200,200,200,alpha), 1, fonts.FAL)

    for index, value in ipairs(carshop.colors) do 
        if isInBox(-40+(index*45), y+165, 40, 35) then
            roundedRectangle('vehicle_color'..index, -18+(index*40), y+167, 35, 35, 35, tocolor(25,25,25))
            if getKeyState('mouse1') and carshop.lastClick+200 <= getTickCount() then
                carshop.lastClick = getTickCount()
                setVehicleColor(carshop.car, unpack(value))
                carshop.selected_color = index
            end
        else
            roundedRectangle('vehicle_color'..index, -18+(index*40), y+167, 35, 35, 35, tocolor(0,0,0))
        end
        roundedRectangle('vehicle_color'..index, -20+(index*40), y+165, 35, 35, 35, tocolor(unpack(value)))
    end

    if isInBox(0, screen[2]-75, 150, 150) or getKeyState('enter') then
        dxDrawText('Aracı Satın Al', 20, 0, screen[1], screen[2]-25, tocolor(100,100,100,alpha), 1, fonts.medium, 'left', 'bottom')
        if (getKeyState('mouse1') or getKeyState('enter')) and carshop.lastClick+200 <= getTickCount() then
            carshop.lastClick = getTickCount()
            if vehicleStock == 'Sınırsız' or carshops_cars[carshop.selected_vehicle].vehicle_stock > 0 then
                if getElementData(localPlayer, 'money') >= carshops_cars[carshop.selected_vehicle].vehicle_price then
                    triggerServerEvent(
                        'carshop -> server',
                        localPlayer,
                        'buyVehicle',
                        carshops_cars[carshop.selected_vehicle].vehicle_gta_id,
                        unpack(carshop.colors[carshop.selected_color])
                    )                    
                else
                    addBox('Bu aracı almak için yeterli derecede paranızın olduğunu sanmıyorum!')
                end
            else
                addBox('Almak istediğiniz aracın elimizde stoğu yok!')
            end
        end
    else
        dxDrawText('Aracı Satın Al', 20, 0, screen[1], screen[2]-25, tocolor(200,200,200,alpha), 1, fonts.medium, 'left', 'bottom')
    end

    if isInBox(screen[1]/2-50, 17, 25, 25) or getKeyState('arrow_l') then
        dxDrawText('', -50, 17, screen[1], _, tocolor(100,100,100,alpha), 1, fonts.FAL, 'center')
        if (getKeyState('mouse1') or getKeyState('arrow_l')) and carshop.lastClick+200 <= getTickCount() then
            carshop.lastClick = getTickCount()
            if carshop.selected_vehicle > 1 then
                carshop.selected_vehicle = carshop.selected_vehicle - 1
            else
                carshop.selected_vehicle = 1
            end
            refreshCar()
        end
    else
        dxDrawText('', -50, 17, screen[1], _, tocolor(200,200,200,alpha), 1, fonts.FAL, 'center')
    end

    if isInBox(screen[1]/2+15, 17, 25, 25) or getKeyState('arrow_r') then
        dxDrawText('', 50, 17, screen[1], _, tocolor(100,100,100,alpha), 1, fonts.FAL, 'center')
        if (getKeyState('mouse1') or getKeyState('arrow_r')) and carshop.lastClick+200 <= getTickCount() then
            carshop.lastClick = getTickCount()
            if carshop.selected_vehicle < #carshops_cars then
                carshop.selected_vehicle = carshop.selected_vehicle + 1
            else
                carshop.selected_vehicle = #carshops_cars
            end
            refreshCar()
        end
    else
        dxDrawText('', 50, 17, screen[1], _, tocolor(200,200,200,alpha), 1, fonts.FAL, 'center')
    end

    if carshops_cars[carshop.selected_vehicle-3] then
        dxDrawText(carshops_cars[carshop.selected_vehicle-3].vehicle_name, 0, -105, screen[1]-15, screen[2], tocolor(100,100,100,alpha), 1, fonts.medium, 'right', 'center')
    end

    if carshops_cars[carshop.selected_vehicle-2] then
        dxDrawText(carshops_cars[carshop.selected_vehicle-2].vehicle_name, 0, -70, screen[1]-15, screen[2], tocolor(100,100,100,alpha), 1, fonts.medium, 'right', 'center')
    end

    if carshops_cars[carshop.selected_vehicle-1] then
        dxDrawText(carshops_cars[carshop.selected_vehicle-1].vehicle_name, 0, -35, screen[1]-15, screen[2], tocolor(100,100,100,alpha), 1, fonts.medium, 'right', 'center')
    end

    dxDrawText(carshops_cars[carshop.selected_vehicle].vehicle_name, 0, 0, screen[1]-15, screen[2], tocolor(200,200,200,alpha), 1, fonts.medium, 'right', 'center')

    if carshops_cars[carshop.selected_vehicle+1] then
        dxDrawText(carshops_cars[carshop.selected_vehicle+1].vehicle_name, 0, 35, screen[1]-15, screen[2], tocolor(100,100,100,alpha), 1, fonts.medium, 'right', 'center')
    end

    if carshops_cars[carshop.selected_vehicle+2] then
        dxDrawText(carshops_cars[carshop.selected_vehicle+2].vehicle_name, 0, 70, screen[1]-15, screen[2], tocolor(100,100,100,alpha), 1, fonts.medium, 'right', 'center')
    end

    if carshops_cars[carshop.selected_vehicle+3] then
        dxDrawText(carshops_cars[carshop.selected_vehicle+3].vehicle_name, 0, 105, screen[1]-15, screen[2], tocolor(100,100,100,alpha), 1, fonts.medium, 'right', 'center')
    end

    if carshop.infoboxText ~= '' then
        dxDrawText(carshop.infoboxText, 0, 75, screen[1], _, tocolor(200,200,200,alpha), 1, fonts.medium, 'center')
    end
end

function addBox(text)
    local showtime = #text * 100
    carshop.infoboxText = text
    setTimer(function() carshop.infoboxText = '' end, showtime, 1)
end
addEvent('carshop -> addBox', true)
addEventHandler('carshop -> addBox', root, addBox)