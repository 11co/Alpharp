function clearMemory() local oldGarbage = math.floor(collectgarbage("count")) collectgarbage() outputDebugString(string.lower(getResourceName(getThisResource())).." collected "..oldGarbage-math.floor(collectgarbage("count")).." of "..oldGarbage.."KB") end setTimer(clearMemory, 1800000, 0) addCommandHandler("lag", clearMemory)

local sx, sy = guiGetScreenSize()
local pg, pu = 450, 200
local x, y = (sx - pg) / 2, (sy - pu) / 2
local bg, bu = 100, 35
local bx, by = (sx - bg) / 2, (y + pu - bu) - 8

panelacik = nil
bindKey("e", "down", function()
    if getElementData(localPlayer, "adminjailed") then
        if not panelacik then
            panelacik = true
            addEventHandler("onClientRender", root, payBailRender)
            showCursor(true)
        else
            panelacik = nil
            removeEventHandler("onClientRender", root, payBailRender)
            showCursor(false)
        end
    end
end)

local robotoB = exports.assets:getFont('RobotoB', 15)
local robotoL = exports.assets:getFont('RobotoL', 10)
local roboto = exports.assets:getFont('Roboto', 11)

datam = {}

addEventHandler("onClientElementDataChange", root, function(key, old, new)
    if source == localPlayer then
        if not datam[localPlayer] then
            datam[localPlayer] = {}
        end
        if key == "jailtime" then
            if new then
                datam[localPlayer].jailtime = (new) or 0
                datam[localPlayer].jailprice = (new * 40000) or 0
            end
        elseif key == "unjailPoint" then
            if new then
                datam[localPlayer].unjailPoint = (new) or 0
            end
        end
    end
end)

function payBailRender()
    dxDrawRectangle(x, y, pg, pu, tocolor(10, 10, 10, 200))
    dxDrawRectangle(x - 5, y - 5, pg + 10, pu + 10, tocolor(10, 10, 10, 100))
    dxDrawImage(x + 90, y - 90, 260, 80, "image/alpha.png")
    dxDrawRectangle(x, y, pg, 2, tocolor(222, 222, 222, 222))

    if isMouseInPosition(bx, by, bg, bu) then
        dxDrawRectangle(bx, by, bg, bu, tocolor(50, 50, 50, 255))
    else
        dxDrawRectangle(bx, by, bg, bu, tocolor(0, 0, 0, 150))
    end
    dxDrawText("Kapat", bx, by, bx + bg, by + bu, tocolor(255, 255, 255, 255), 1, roboto, "center", "center")

    if isMouseInPosition(bx - 130, by, bg, bu) then
        dxDrawRectangle(bx - 130, by, bg, bu, tocolor(50, 50, 50, 255))
        dxDrawText("" .. exports.global:formatMoney(datam[localPlayer].jailprice) .. "₺", bx - 130, by, bx - 130 + bg, by + bu, tocolor(255, 255, 255, 255), 1, roboto, "center", "center")
    else
        dxDrawRectangle(bx - 130, by, bg, bu, tocolor(0, 0, 0, 150))
        dxDrawText("Kefalet Öde", bx - 130, by, bx - 130 + bg, by + bu, tocolor(255, 255, 255, 255), 1, roboto, "center", "center")
    end

    if isMouseInPosition(bx + 130, by, bg, bu) then
        dxDrawRectangle(bx + 130, by, bg, bu, tocolor(50, 50, 50, 255))
        dxDrawText("Hakkın:" .. (datam[localPlayer].unjailPoint or getElementData(localPlayer, "unjailPoint")) .. "", bx + 130, by, bx + 130 + bg, by + bu, tocolor(255, 255, 255, 255), 1, roboto, "center", "center")
    else
        dxDrawRectangle(bx + 130, by, bg, bu, tocolor(0, 0, 0, 150))
        dxDrawText("Hak Kullan", bx + 130, by, bx + 130 + bg, by + bu, tocolor(255, 255, 255, 255), 1, roboto, "center", "center")
    end

    dxDrawText("Merhaba jail arayüzüne hoşgeldin,", x, y, x + pg, y + pu - 125, tocolor(255, 255, 255, 220), 1, robotoB, "center", "center")
    dxDrawText("Jailden çıkmak için güzel bir gün;\nÇıkış yapmak için kefalet ödeyebilirsin\nYada\nHapis hakkını kullanabilirsin.", x, y, x + pg, y + pu, tocolor(255, 255, 255, 220), 1, robotoL, "center", "center")
end

addEventHandler("onClientClick", root, function(button, state, absoluteX, absoluteY, worldX, worldY, worldZ, element, clickedElement)
    if panelacik then
        if button == "left" and state == "up" then
            if isMouseInPosition(bx, by, bg, bu) then
                removeEventHandler("onClientRender", root, payBailRender)
                panelacik = nil
                showCursor(false)
            elseif isMouseInPosition(bx - 130, by, bg, bu) then
                removeEventHandler("onClientRender", root, payBailRender)
                triggerServerEvent("unjailBail", localPlayer, localPlayer)
                panelacik = nil
                showCursor(false)
            elseif isMouseInPosition(bx + 130, by, bg, bu) then
                removeEventHandler("onClientRender", root, payBailRender)
                triggerServerEvent("useRightBail", localPlayer, localPlayer)
                panelacik = nil
                showCursor(false)
            end
        end
    end
end)

function isMouseInPosition (x, y, width, height)
    if (not isCursorShowing()) then
        return false
    end
    local sx, sy = guiGetScreenSize()
    local cx, cy = getCursorPosition()
    local cx, cy = (cx * sx), (cy * sy)

    return ((cx >= x and cx <= x + width) and (cy >= y and cy <= y + height))
end