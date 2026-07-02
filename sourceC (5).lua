function clearMemory() local oldGarbage = math.floor(collectgarbage("count")) collectgarbage() outputDebugString(string.lower(getResourceName(getThisResource())).." collected "..oldGarbage-math.floor(collectgarbage("count")).." of "..oldGarbage.."KB") end setTimer(clearMemory, 1800000, 0) addCommandHandler("lag", clearMemory)

keys = {
    [1] = "assets/image/1.png",
    [2] = "assets/image/2.png",
    [3] = "assets/image/3.png",
    [4] = "assets/image/4.png",
    [5] = "assets/image/5.png",
    [6] = "assets/image/6.png",
}

function startZar ()
    if not isTimer(tkmTimer) then
        local count = 0
        tkmTimer = Timer(function()
            count = count + 1
            if count <= 6 then
                triggerServerEvent("zarSystem:sendToServer", localPlayer, keys[count])
            else
                --triggerServerEvent("zarSystem:sendToServer", localPlayer, keys[math.random(1, 6)], true)
                local randomNumber = math.random(1, 6)
                triggerServerEvent("zarSystem:sendToServer", localPlayer, keys[randomNumber], true)
                exports.chat:sendLocalDoAction(localPlayer, "şahısın attığı zarda gelen sayı " .. keys[randomNumber]:gsub("assets/image/", ""):gsub(".png", "") .. " olarak görülebilir")
            end
        end, 500, 7)
    end
end

TKMS = {}
timers = {}

addEvent("zarSystem:sendToClient", true)
addEventHandler("zarSystem:sendToClient", root, function(file, alpha)

    TKMS[source] = { file, getTickCount(), source, alpha }
    if timers[source] and isTimer(timers[source]) then
        killTimer(timers[source])
    end
    timers[source] = setTimer(function(source)
        TKMS[source] = nil
        timers[source] = nil
    end, 2000, 1, source)
end)
local sw, sh = guiGetScreenSize()
addEventHandler("onClientRender", root, function()
    local now = getTickCount()
    for pl, t in pairs(TKMS) do
        if t[3] and isElement(t[3]) then
            local x, y, z = getElementPosition(t[3])
            local x2, y2, z2 = getElementPosition(getCamera())
            local yakinlas = getDistanceBetweenPoints3D(x, y, z, x2, y2, z2)
            if yakinlas < 70 then
                local sx, sy = getScreenFromWorldPosition(x, y, z + 1.2, 0.06)
                if sx and sy then
                    dxDrawImage(sx - 64 / 2, sy - 64, 64, 64, t[1], math.sin(now / 400) * 20, 0, 0, tocolor(255, 255, 255, t[4]))
                end
            end
        end
    end
end)

addEvent("zarSystem:sendToClientStart", true)
addEventHandler("zarSystem:sendToClientStart", root, function()
    startZar()
end)




-- cards_win