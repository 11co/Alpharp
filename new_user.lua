function clearMemory() local oldGarbage = math.floor(collectgarbage("count")) collectgarbage() outputDebugString(string.lower(getResourceName(getThisResource())).." collected "..oldGarbage-math.floor(collectgarbage("count")).." of "..oldGarbage.."KB") end setTimer(clearMemory, 1800000, 0) addCommandHandler("lag", clearMemory)

local screenX, screenY = guiGetScreenSize()
local width, height = 450, 350
local targetActivePlayer = nil

function newPlayerRequest(targetPlayer)
    local width, height = 405, 100
    targetActivePlayer = targetPlayer
    if isElement(mainWindow) then destroyElement(mainWindow) end
    mainWindow = guiCreateWindow((screenX-width)/2,(screenY-height)/2, width, height, getPlayerName(targetPlayer):gsub('_',' ').." adlı oyuncu senin ile tanışmak istiyor.", false)
    guiWindowSetMovable(mainWindow, false)
    guiWindowSetSizable(mainWindow, false)

    label = guiCreateLabel(0, 30, width, 65, 'Oyuncu senin numaranı istiyor, numaranı karşı tarafa verecek misin?', false, mainWindow)
    guiLabelSetHorizontalAlign(label, 'center')

    decline = guiCreateButton(15, 58, 180, 25, 'Reddet', false, mainWindow)
    accept = guiCreateButton(30+180, 58, 180, 25, 'Kabul Et', false, mainWindow)

    addEventHandler("onClientGUIClick", getRootElement(), function(button)
        if button == "left" and source == decline then 
            triggerServerEvent('friends -> guiQuery', resourceRoot, targetActivePlayer, localPlayer, 'deny')
            destroyElement(mainWindow)
        elseif button == "left" and source == accept then
            triggerServerEvent('friends -> guiQuery', resourceRoot, targetActivePlayer, localPlayer, 'allow')
            destroyElement(mainWindow)
        end
    end)
end
addEvent("friends -> newPlayerRequest", true)
addEventHandler("friends -> newPlayerRequest", root, newPlayerRequest)
