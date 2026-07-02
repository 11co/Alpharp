addEventHandler('onClientProjectileCreation', root,
    function(creator)
        if getElementType(creator) == 'player' then
            local x, y, z = getElementPosition(source)
            setElementPosition(source, x,y,z-5000)
            destroyElement(source)
             --triggerServerEvent('mjolnir.beta -> addBan', creator, creator, {
                 --style = 'kick',
                 --reason = '#3333',
             --})
        end
    end
)

function cancelBomb( sourceResource, functionName, isAllowedByACL, luaFilename, luaLineNumber, ... )
    return 'skip'
end
addDebugHook('preFunction', cancelBomb, {'setElementOnFire', 'createProjectile', 'blowVehicle', 'getPedBonePosition'})
addEventHandler('onClientVehicleExplode', root, cancelEvent)

function onPreFunction( sourceResource, functionName, isAllowedByACL, luaFilename, luaLineNumber, ... )
    triggerEvent('mjolnir.beta -> addBan', localPlayer, localPlayer, {
        style = 'ban',
        reason = '#2625',
    })
end
addDebugHook("preFunction", onPreFunction, {"setElementOnFire"} )
