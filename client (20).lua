addEventHandler ('onClientResourceStart', resourceRoot,
    function ()
        setTimer(
            function() -- hunger
                if (getPlayerHunger(localPlayer) >= 1) then
                    setElementData(localPlayer, 'hunger', getPlayerHunger(localPlayer) - 1)
                end
            end, 150000, 0
        )   
        setTimer(
            function() -- thirst
                if (getPlayerThirst(localPlayer) >= 1) then
                    setElementData(localPlayer, 'thirst', getPlayerThirst(localPlayer) - 1)
                    changePlayerHealth()
                end
            end, 120000, 0
        )
    end
)

function changePlayerHealth()
    if (getPlayerHunger(localPlayer) <= 10) or (getPlayerThirst(localPlayer) <= 10) then
        triggerServerEvent('hunger -> emote', localPlayer, localPlayer, (getPlayerThirst(localPlayer) <= 10) and 'thirst' or 'hunger')
        triggerServerEvent('hunger -> setHealth', localPlayer, localPlayer, getElementHealth(localPlayer) - 3)
    elseif (getPlayerHunger(localPlayer) <= 5) or (getPlayerThirst(localPlayer) <= 5) then
        triggerServerEvent('hunger -> emote', localPlayer, localPlayer, (getPlayerThirst(localPlayer) <= 5) and 'thirst' or 'hunger')
        triggerServerEvent('hunger -> setHealth', localPlayer, localPlayer, getElementHealth(localPlayer) - 10)
    elseif (getPlayerHunger(localPlayer) >= 25) and (getPlayerThirst(localPlayer) >= 25) then
        triggerServerEvent('hunger -> setHealth', localPlayer, localPlayer, getElementHealth(localPlayer) + 5)
    end 
end

function getPlayerHunger(thePlayer)
    if getElementData(thePlayer, 'loggedin') == 1 then
        return getElementData(thePlayer, 'hunger') or 100
    else
        return -1
    end
end

function getPlayerThirst(thePlayer)
    if getElementData(thePlayer, 'loggedin') == 1 then
        return getElementData(thePlayer, 'thirst') or 100
    else
        return -1
    end
end