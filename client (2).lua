local vehicles = {

    -- model, name
 
    { 596, "Fiat Egea Polis", 'egea_polis'},
    { 596, "Fiat Egea Trafik", 'egea_trafik'},
    { 596, "Fiat Egea Yunus", 'egea_yunus'},
    { 482, "Ford Courier Polis" , 'courier_polis'},
    { 597, "Toyota Corolla 1.4D" },
    { 601, "Toma" },
    { 427, "Zırhlı Taşıma Aracı" },
    { 490, "Ejder Yalçın" },
    { 609, "Zırhlı Ural" },
    { 525, "Çekici aracı" },
    { 523, "Motorsiklet" },
}

local selected_vehicle = 1
local roboto = exports.fonts:getFont('Roboto', 11)
local robotoB = exports.fonts:getFont('RobotoB', 12)
local write = exports.fonts:getFont('gotham_light', 21)
local awesome = exports.fonts:getFont('FontAwesome', 10)
local lastClick = 0
local menu = nil
local car

function toggleMenu()

    selected_vehicle = 1

    if (menu) then

        menu = nil
        removeEventHandler('onClientRender', root, renderCarMenu)
        setCameraTarget(localPlayer)
        destroyElement(car)
        setElementFrozen(localPlayer, false)
        setElementData(localPlayer, 'clearsc', 0)

    else

        setElementFrozen(localPlayer, true)
        setElementData(localPlayer, 'clearsc', 1)
        menu = true
        car = createVehicle(vehicles[1][1], 2315.19140625, 2431.64453125, -7.453125, 0, 0, 0)
        setElementData(car, "plate", "Polis")
        if vehicles[1][3] then setElementData(car, 'vehicle:texture', vehicles[1][3]) end
        addEventHandler('onClientRender', root, renderCarMenu)
        setCameraMatrix(2308.4541015625,2435.8349609375,-6.8531246185303,2389.5302734375,2377.4118652344,-10.516804695129)


    end

end

function renderCarMenu()

    if menu then

        dxDrawRectangle(35, 35, 300, 100, tocolor(0, 0, 0, 150))
        dxDrawRectangle(35, 135, 300, 25, tocolor(0, 0, 0, 255))
        dxDrawImage(35, 35, 300, 100, "display.png", 0, 0, 0)

        local count = 0
        for k, v in ipairs(vehicles) do
            count = count + 1

            if selected_vehicle == k then
                dxDrawRectangle(35, 135 + (count * 25), 300, 25, tocolor(200, 200, 200, 200))
                dxDrawText(v[2], 45, 137 + (count * 25), 0, 0, tocolor(0, 0, 0), 1, roboto)
            else

                if getKeyState("arrow_d") and lastClick + 200 <= getTickCount() then
                    lastClick = getTickCount()
                    if selected_vehicle < #vehicles then
                        selected_vehicle = selected_vehicle + 1
                    else
                        selected_vehicle = 1
                    end
                    setElementModel(car, vehicles[selected_vehicle][1])
                    if vehicles[selected_vehicle][3] then setElementData(car, 'vehicle:texture', vehicles[selected_vehicle][3]) end
                elseif getKeyState("arrow_u") and lastClick + 200 <= getTickCount() then
                    lastClick = getTickCount()
                    if selected_vehicle > 1 then
                        selected_vehicle = selected_vehicle - 1
                    else
                        selected_vehicle = #vehicles
                    end
                    setElementModel(car, vehicles[selected_vehicle][1])
                    if vehicles[selected_vehicle][3] then setElementData(car, 'vehicle:texture', vehicles[selected_vehicle][3]) end
                elseif getKeyState("backspace") and lastClick + 200 <= getTickCount() then
                    lastClick = getTickCount()
                    toggleMenu()
                elseif getKeyState("enter") and lastClick + 200 <= getTickCount() then
                    lastClick = getTickCount()
                    triggerServerEvent('getTogglePoliceCar', localPlayer, vehicles[selected_vehicle][1], vehicles[selected_vehicle][3])
                    toggleMenu()
                end

                if count % 2 == 0 then
                    dxDrawRectangle(35, 135 + (count * 25), 300, 25, tocolor(0, 0, 0, 150))
                else
                    dxDrawRectangle(35, 135 + (count * 25), 300, 25, tocolor(0, 0, 0, 200))
                end

                dxDrawText(v[2], 45, 137 + (count * 25), 0, 0, tocolor(200, 200, 200), 1, roboto)

            end

        end

        dxDrawText("Araçlar", 45, 137, 0, 0, tocolor(200, 200, 200), 1, roboto)
        dxDrawText(selected_vehicle .. " / " .. #vehicles, 295, 137, 0, 0, tocolor(200, 200, 200), 1, roboto)

        local animCount = #vehicles + 1
        dxDrawRectangle(35, 135 + (animCount * 25), 300, 25, tocolor(0, 0, 0, 225))
        dxDrawText("", 173, 134 + (animCount * 25), 300, 25, tocolor(200, 200, 200), 1, awesome)
        dxDrawText("", 173, 143 + (animCount * 25), 300, 25, tocolor(200, 200, 200), 1, awesome)

    end

end

local pdMarker = exports.marker:createCustomMarker(1601.0986328125, -1611.0107421875, 12.5296875, "cylinder", 1, 255, 255, 255, 55)
function MarkerHit (hitPlayer, matchingDimension)
    if hitPlayer == localPlayer then
        if getElementData(hitPlayer, 'faction') ~= 1 then
            exports.infobox:addBox('error', 'Bu arayüzü sadece polis birliğindekiler kullanabilir.')
            return false
        end
        toggleMenu()
    end
end
addEventHandler("onClientMarkerHit", pdMarker, MarkerHit)

local pdDefeatMarker = createMarker(2279.4189453125, 2474.146484375, 2.2734375, "cylinder", 5, 255, 255, 255, 55)
function MarkerHit (hitPlayer, matchingDimension)
    if hitPlayer == localPlayer then
        if getElementData(hitPlayer, 'faction') ~= 1 then
            exports.infobox:addBox('error', 'Bu arayüzü sadece polis birliğindekiler kullanabilir.')
            return false
        end
        triggerServerEvent('setPoliceCar', localPlayer)
    end
end
addEventHandler("onClientMarkerHit", pdDefeatMarker, MarkerHit)
