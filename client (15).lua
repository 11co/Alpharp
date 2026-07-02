setTimer(
    function()
        if isPedInVehicle(localPlayer) then
            local veh = getPedOccupiedVehicle(localPlayer)
            if (veh) then
                local seat = getPedOccupiedVehicleSeat(localPlayer)
                if (seat == 0) then

                    local health = getElementHealth(veh)
                    if (health <= 350) then
                        triggerServerEvent("onServerVehicleEngineStateChange", getRootElement(), veh, false)
                        setElementData(veh, "engine", false)
                        return
                    end

                    local model = getElementModel(veh)
                    local engine = getElementData(veh, "engine")
                    local fuel = getElementData(veh, "fuel") or 100
                    local engineState = getElementData(veh, 'engine.state') or 0
                    if engine == true then
                        if fuel >= 0 then
                            speedx, speedy, speedz = getElementVelocity ( veh )
                            actualspeed = (speedx^2 + speedy^2 + speedz^2)^(0.5) 
                            kmh = math.floor(actualspeed*180) 
                            loss = (kmh + (engineState*100)) / 15000
                            newFuel = fuel - loss
                            setElementData(veh, "fuel", newFuel)
                            if newFuel <= 0 then
                                triggerServerEvent("onServerVehicleEngineStateChange", getRootElement(), veh, false)
                                setElementData(veh, "engine", false)
                            end
                        end
                    end
                end
            end
        end
    end, 500, 0
)

for index, value in ipairs(FUEL_POSITIONS) do
    pickup = createPickup(value[1], value[2], value[3], 3, 1650)
    setElementData(pickup, "informationicon:information", "'E' tuşuna basılı tutarak benzin alabilirsin.")
end

details = {}

addEventHandler("onClientResourceStart", resourceRoot, 
    function()
        bindKey("e", "down", buyFuel)
        bindKey("e", "up", stopFuel)
    end
)

function buyFuel()
    if not details.buying then
        details.buying = true
        details.tick = getTickCount()
        addEventHandler('onClientRender', root, renderFuelBuying)
    end
end

function stopFuel()
    if details.buying then
        details.buying = nil
        removeEventHandler('onClientRender', root, renderFuelBuying)
    end
end

function renderFuelBuying()
    if details.tick+1000 <= getTickCount() then
        details.tick = getTickCount()
        local vehicle = getPedOccupiedVehicle(localPlayer)
        if vehicle then
            position = Vector3(getElementPosition(vehicle))
            for index, value in ipairs(FUEL_POSITIONS) do
                if getDistanceBetweenPoints3D(position.x, position.y, position.z, value[1], value[2], value[3]) < 10 then 
                    vehicle_engine = getElementData(vehicle, 'engine') or false
                    if not vehicle_engine then
                        fuel = getElementData(vehicle, 'fuel') or 0
                        max_fuel = getElementData(vehicle, 'fuel.state') or 0
                        if max_fuel == 0 then
                            max_fuel = 100
                        else
                            max_fuel = tonumber(max_fuel..'00')
                        end

                        money = getElementData(localPlayer, 'money') or 0
                        faction = getElementData(localPlayer, 'faction') or -1

                        if money >= FUEL_PRICE or ALLOWED_FACTIONS[faction] then
                            if fuel == max_fuel then
                                outputChatBox('>>#F9F9F9 Aracın deposu zaten dolu.', 255, 0, 0, true)
                            else
                                if not ALLOWED_FACTIONS[faction] then triggerServerEvent('tuning -> server', localPlayer, localPlayer, '', 0, FUEL_PRICE, vehicle) end
                                playSound('fuelling.mp3')
                                if fuel < max_fuel then
                                    setElementData(vehicle, 'fuel', fuel+ADDED_FUEL)
                                    if fuel+ADDED_FUEL > max_fuel then
                                        setElementData(vehicle, 'fuel', max_fuel)
                                    end
                                else
                                    setElementData(vehicle, 'fuel', max_fuel)
                                end
                            end
                        else
                            outputChatBox('>>#F9F9F9 Yeterince paranız bulunmamakta.', 255, 0, 0, true)
                        end
                    else
                        outputChatBox('>>#F9F9F9 Aracın motorunu durdurunuz bu şekilde benzin alamazsınız.', 255, 0, 0, true)
                    end
                end
            end
        end
    end
end