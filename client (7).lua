bindKey("x", "both",
        function(key, state)
            if getElementData(localPlayer, "restrain") == 1 then
                setElementData(localPlayer, "apontar", false)
                return
            end

            if not getPedOccupiedVehicle(localPlayer) then
                if getElementData(localPlayer, "treatments") then
                    return false
                end
                if state == "down" then
                    if getElementData(localPlayer, "apontar") == false then
                        setElementData(localPlayer, "apontar", true)
                        triggerServerEvent("onClientSyncVOZ", localPlayer)
                    end
                else
                    setElementData(localPlayer, "apontar", false)
                    triggerServerEvent("onClientSyncVOZparar", localPlayer)
                end
            end
        end
)
