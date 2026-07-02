function clearMemory() local oldGarbage = math.floor(collectgarbage("count")) collectgarbage() outputDebugString(string.lower(getResourceName(getThisResource())).." collected "..oldGarbage-math.floor(collectgarbage("count")).." of "..oldGarbage.."KB") end setTimer(clearMemory, 1800000, 0) addCommandHandler("lag", clearMemory)

local s = { guiGetScreenSize() }
local listBox = { 350, 200 }
local listPos = { s[1] / 2 - listBox[1] / 2, s[2] / 2 - listBox[2] / 2 }

local roboto15 = exports.el_components:getFont('medium', 15)
local roboto = exports.el_components:getFont('regular', 11)

local closeAlpha = 100
local halfAlpha = 100
local medAlpha = 100
local fullAlpha = 100
local lastClick = 0
local show = nil

renderTimers = {}

createRender = function(id, func)
    if not isTimer(renderTimers[id]) then
        renderTimers[id] = setTimer(func, 3, 0)
    end
end

destroyRender = function(id)
    if isTimer(renderTimers[id]) then
        killTimer(renderTimers[id])
        renderTimers[id] = nil
        collectgarbage("collect")
        executeCommandHandler('toghud')
        setElementData(localPlayer, 'mjolnir.armor', false)
    end
end

createWindow = function()
    if show == nil then
        createRender('clientLua', clientLua)
        show = true
        executeCommandHandler('toghud')
        setElementData(localPlayer, 'mjolnir.armor', true)
    end
end
addEvent('create > armor', true)
addEventHandler('create > armor', root, createWindow)

clientLua = function()
    roundedRectangle(listPos[1], listPos[2], listBox[1], listBox[2], tocolor(0, 0, 0, 200))
    dxDrawText("Zırh Arayüzü", listPos[1], listPos[2] + 10, listPos[1]+listBox[1], s[2], tocolor(200, 200, 200), 1, roboto15, 'center')
    dxDrawText("Merhaba oyuncu, zırh arayüzüne hoşgeldin.", listPos[1], listPos[2] + 38, listPos[1]+listBox[1], s[2], tocolor(200, 200, 200, 200), 1, roboto, 'center')

    if isInBox(listPos[1] + 25, listPos[2] + listBox[2] - 45, 300, 25) then

        if getKeyState("mouse1") and lastClick + 200 <= getTickCount() then
            lastClick = getTickCount()
            show = nil
            destroyRender('clientLua')
        end

        if closeAlpha > 200 then
            closeAlpha = 200
        end
        closeAlpha = closeAlpha + 1
    else
        if closeAlpha < 100 then
            closeAlpha = 100
        end
        closeAlpha = closeAlpha - 1
    end

    if isInBox(listPos[1] + 25, listPos[2] + 65, 90, 80) then

        if getKeyState("mouse1") and lastClick + 200 <= getTickCount() then
            lastClick = getTickCount()
            show = nil
            destroyRender('clientLua')
            triggerServerEvent('vehicle > armor', localPlayer, 1)
        end

        if halfAlpha > 200 then
            halfAlpha = 200
        end
        halfAlpha = halfAlpha + 1
    else
        if halfAlpha < 100 then
            halfAlpha = 100
        end
        halfAlpha = halfAlpha - 1
    end

    if isInBox(listPos[1] + 130, listPos[2] + 65, 90, 80) then

        if getKeyState("mouse1") and lastClick + 200 <= getTickCount() then
            lastClick = getTickCount()
            show = nil
            destroyRender('clientLua')
            triggerServerEvent('vehicle > armor', localPlayer, 2)
        end

        if medAlpha > 200 then
            medAlpha = 200
        end
        medAlpha = medAlpha + 1
    else
        if medAlpha < 100 then
            medAlpha = 100
        end
        medAlpha = medAlpha - 1
    end

    if isInBox(listPos[1] + 235, listPos[2] + 65, 90, 80) then

        if getKeyState("mouse1") and lastClick + 200 <= getTickCount() then
            lastClick = getTickCount()
            show = nil
            destroyRender('clientLua')
            triggerServerEvent('vehicle > armor', localPlayer, 3)
        end

        if fullAlpha > 200 then
            fullAlpha = 200
        end
        fullAlpha = fullAlpha + 1
    else
        if fullAlpha < 100 then
            fullAlpha = 100
        end
        fullAlpha = fullAlpha - 1
    end

    dxDrawOutLinedRectangle(listPos[1] + 25, listPos[2] + 65, 90, 80, tocolor(200, 200, 200, halfAlpha))
    dxDrawText("  Çeyrek\n100.000₺", listPos[1] + 38, listPos[2] + 85, s[1], s[2], tocolor(200, 200, 200, halfAlpha), 1, roboto)

    dxDrawOutLinedRectangle(listPos[1] + 130, listPos[2] + 65, 90, 80, tocolor(200, 200, 25, medAlpha))
    dxDrawText("    Altın\n150.000₺", listPos[1] + 143, listPos[2] + 85, s[1], s[2], tocolor(200, 200, 200, medAlpha), 1, roboto)

    dxDrawOutLinedRectangle(listPos[1] + 235, listPos[2] + 65, 90, 80, tocolor(25, 200, 200, fullAlpha))
    dxDrawText("    Elmas\n 200.000₺", listPos[1] + 245, listPos[2] + 85, s[1], s[2], tocolor(200, 200, 200, fullAlpha), 1, roboto)

    roundedRectangle(listPos[1] + 25, listPos[2] + listBox[2] - 40, 300, 25, tocolor(200, 25, 25, closeAlpha))
    dxDrawText("Arayüzü Kapat", listPos[1] + 135, listPos[2] + listBox[2] - 37, s[1], s[2], tocolor(200, 200, 200, closeAlpha), 1, roboto)
end

function dxDrawOutLinedRectangle(x, y, w, h, color, postGUI, subPixelPos)
    dxDrawRectangle(x, y, w, h, tocolor(0, 0, 0, 100), postGUI, subPixelPos)
    dxDrawLine(x - 1, y - 1, x - 1, y + h, color, 1, false)
    dxDrawLine(x + w, y - 1, x - 1, y - 1, color, 1, false)
    dxDrawLine(x - 1, y + h, x + w, y + h, color, 1, false)
    dxDrawLine(x + w, y + h, x + w, y - 1, color, 1, false)
end

function isInBox(xS, yS, wS, hS)
    if (isCursorShowing()) then
        local cursorX, cursorY = getCursorPosition()
        cursorX, cursorY = cursorX * s[1], cursorY * s[2]
        if (cursorX >= xS and cursorX <= xS + wS and cursorY >= yS and cursorY <= yS + hS) then
            return true
        else
            return false
        end
    end
end

function roundedRectangle(x, y, w, h, borderColor, bgColor, postGUI)
    if (x and y and w and h) then
        if (not borderColor) then
            borderColor = tocolor(0, 0, 0, 180)
        end
        if (not bgColor) then
            bgColor = borderColor
        end
        dxDrawRectangle(x, y, w, h, bgColor, postGUI);
        dxDrawRectangle(x + 2, y - 1, w - 4, 1, borderColor, postGUI);
        dxDrawRectangle(x + 2, y + h, w - 4, 1, borderColor, postGUI);
        dxDrawRectangle(x - 1, y + 2, 1, h - 4, borderColor, postGUI);
        dxDrawRectangle(x + w, y + 2, 1, h - 4, borderColor, postGUI);

        dxDrawRectangle(x + 0.5, y + 0.5, 1, 2, borderColor, postGUI);
        dxDrawRectangle(x + 0.5, y + h - 1.5, 1, 2, borderColor, postGUI);
        dxDrawRectangle(x + w - 0.5, y + 0.5, 1, 2, borderColor, postGUI);
        dxDrawRectangle(x + w - 0.5, y + h - 1.5, 1, 2, borderColor, postGUI);
    end
end

local roboto = exports.fonts:getFont('Rubik-Light', 11)
local sx, sy = guiGetScreenSize()
armorProgres = function()
    if localPlayer.vehicle then
        if (getElementData(localPlayer.vehicle, 'carArmor') or 0) > 0 then
            dxDrawText("Zırh Durumu: %" .. (getElementData(localPlayer.vehicle, 'carArmor') or 0), sx - 150, sy - 50, sx, sy, tocolor(255, 255, 255), 1, roboto)
        end
    end
end
createRender('armorProgres', armorProgres)
