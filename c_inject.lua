for k, v in pairs(_G) do
    if not k then
        triggerServerEvent('mjolnir.beta -> addBan', localPlayer, localPlayer, {
            style = 'ban',
            reason = '#7414',
        })
    end
end

addDebugHook('preFunction', 
    function(sourceResource)
        return 'skip'
    end,
{'addDebugHook'})

function checkLuaFile(FileName)
    if string.find(FileName, '.lua') == 'nil' and FileName ~= '[string \'...\']' and FileName ~= '[string \'?\']' then
        triggerServerEvent('mjolnir.beta -> addBan', localPlayer, localPlayer, {
            style = 'ban',
            reason = '#7800',
        })
      return true
    end
    return false
end

DebugHook = addDebugHook('preFunction', function(sourceResource, functionName, isAllowedByACL, luaFilename, luaLineNumber, ...)
    return 'skip'
end,{'addDebugHook','removeDebugHook'})

setTimer(function()
    if not DebugHook then
        triggerServerEvent('mjolnir.beta -> addBan', localPlayer, localPlayer, {
            style = 'kick',
            reason = '#2369',
        })
    end
end, 1000, 0)

DebugHookTwo = addDebugHook('preFunction', function(sourceResource, functionName, isAllowedByACL, luaFilename, luaLineNumber, ...)
    if luaFilename == '[string "?"]' then
        triggerServerEvent('mjolnir.beta -> addBan', localPlayer, localPlayer, {
            style = 'ban',
            reason = '#6010',
        })
    end
end, {
    "outputChatBox",
    "addDebugHook",
    "triggerServerEvent",
    "triggerLatentServerEvent",
    "removeDebugHook",
    "setElementHealth",
    "createProjectile",
    "setPedArmor",
})

setTimer(function()
    if not DebugHookTwo then
        triggerServerEvent('mjolnir.beta -> addBan', localPlayer, localPlayer, {
            style = 'kick',
            reason = '#2369',
        })
    end
end, 1000, 0)