addEventHandler('onClientResourceStop', root,
    function(stoppedRes)
        if stoppedRes and getThisResource() ~= stoppedRes then
            triggerServerEvent('al_mjolnir -> checkReource', localPlayer, getResourceName(stoppedRes))
        end
    end
)