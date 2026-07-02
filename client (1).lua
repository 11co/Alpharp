local alreadySend = { active = false, passive = false }
local afk = false
local lastClickTick = -5000

afkPlayers = {}

local function getNearestPlayers()
    return getElementsWithinRange(localPlayer.position, 30, 'player', localPlayer.interior, localPlayer.dimension)
end

addEvent('afk.sync.client', true)
addEventHandler('afk.sync.client', resourceRoot,
        function(player, status)
            if player == localPlayer then
                return
            end
            -- outputChatBox(player.name, status)
            if status then
                afkPlayers[player] = getTickCount()
            else
                afkPlayers[player] = nil
            end
        end
)

addEventHandler("onClientKey", root,
        function()
            if not isMTAWindowActive() then
                lastClickTick = getTickCount()
                if afk then
                    afk = false
                    if not alreadySend.passive then
                        alreadySend.passive = true
                        alreadySend.active = false
                        triggerServerEvent('afk.sync', resourceRoot, localPlayer, getNearestPlayers(), afk)
                    end
                end
            end
        end
)

setTimer(
        function()
            if not isMTAWindowActive() then
                local nowTick = getTickCount()
                if nowTick - lastClickTick >= 60000 then
                    if not afk then
                        afk = true
                        if not alreadySend.active then
                            alreadySend.passive = false
                            alreadySend.active = true
                            triggerServerEvent('afk.sync', resourceRoot, localPlayer, getNearestPlayers(), afk)
                        end
                    end
                end
            end
        end, 1000, 0
)

addEventHandler("onClientRestore", root,
        function()
            if not isMTAWindowActive() then
                lastClickTick = getTickCount()
                if afk then
                    afk = false
                    if not alreadySend.passive then
                        alreadySend.passive = true
                        alreadySend.active = false
                        triggerServerEvent('afk.sync', resourceRoot, localPlayer, getNearestPlayers(), afk)
                    end
                end
            end
        end
)

addEventHandler("onClientMinimize", root,
        function()
            if not isMTAWindowActive() then
                if not afk then
                    afk = true
                    if not alreadySend.active then
                        alreadySend.passive = false
                        alreadySend.active = true
                        triggerServerEvent('afk.sync', resourceRoot, localPlayer, getNearestPlayers(), afk)
                    end
                end
            end
        end
)

addEventHandler("onClientCursorMove", root,
        function()
            if not isMTAWindowActive() then
                lastClickTick = getTickCount()
                if afk then
                    afk = false
                    if not alreadySend.passive then
                        alreadySend.passive = true
                        alreadySend.active = false

                        triggerServerEvent('afk.sync', resourceRoot, localPlayer, getNearestPlayers(), afk)
                    end
                end
            end
        end
)

local seconds, minutes, hours = 0, 0, 0

function formatString(s)
    if s < 10 then
        return "0" .. tostring(s)
    end
    return tostring(s)
end