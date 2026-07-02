function clearMemory() local oldGarbage = math.floor(collectgarbage("count")) collectgarbage() outputDebugString(string.lower(getResourceName(getThisResource())).." collected "..oldGarbage-math.floor(collectgarbage("count")).." of "..oldGarbage.."KB") end setTimer(clearMemory, 1800000, 0) addCommandHandler("lag", clearMemory)

local pvpTimer = 0
local pvpMode = "-1"

ALLOWED_FACTIONS = {
    [1] = true,
    [2] = true,
    [4] = true,
}

function onPlayerFire(weapon)
    if source == localPlayer then
        local faction = getElementData(localPlayer, 'faction') or -1
        if not ALLOWED_FACTIONS[faction] then
            if pvpTimer == 0 then
                pvpTimer = 200
                addEventHandler('onClientRender', root, renderPvpTimer)
                setElementData(source, 'police -> gsr', weapon or 0)
                triggerServerEvent('pvp -> changeDetails', source, source, "add")
            else
                pvpTimer = pvpTimer + 1
                pvpMode = "+1"
            end
        end
    end
end
addEventHandler("onClientPlayerWeaponFire", root, onPlayerFire)

local screenX, screenY = guiGetScreenSize()
local lastTick = 0
local lastY = 0

function renderPvpTimer()
    if pvpTimer > 0 then
        lastTick = lastTick + 1
        lastY = lastY + 0.15
        if lastTick > 100 then
            pvpTimer = pvpTimer - 1
            lastTick = 0
            lastY = 0
            pvpMode = "-1"
        end
        dxDrawBorderedText(pvpTimer,screenX,screenY-65,screenX-10,1,tocolor(200,200,200),1, fonts.sansItalic, "right")
    else
        removeEventHandler('onClientRender', root, renderPvpTimer)
        triggerServerEvent('pvp -> changeDetails', localPlayer, localPlayer, "delete")
    end
end

function dxDrawBorderedText(text, left, top, right, bottom, color, scale, font, alignX, alignY, clip, wordBreak,postGUI) 
    dxDrawText(text, left+1, top+1, right+1, bottom+1, tocolor(0,0,0), scale, font, alignX, alignY, clip, wordBreak, postGUI) 
    dxDrawText(text, left, top, right, bottom, color, scale, font, alignX, alignY, clip, wordBreak, postGUI) 
end

setElementData(localPlayer, 'police -> gsr', 0)