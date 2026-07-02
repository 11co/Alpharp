function playerPressedKey(button, press)
    if (press) then
        if (button == 'space') or (button == 'x') then
            if not isChatBoxInputActive() and not isConsoleActive() then
                if getElementData(localPlayer, 'restrain') == 1 then
                    cancelEvent()
                    return
                end

                if getPedAnimation(localPlayer) then
                    cancelEvent()
                    triggerServerEvent('stopAnimation', localPlayer, localPlayer)
                end
            end
        end
    end
end
addEventHandler("onClientKey", root, playerPressedKey)

