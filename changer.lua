local screenX, screenY = guiGetScreenSize()
local w, h = 400, 600
local x, y = 25, (screenY - h) / 2
local oppenedChanger = false -- # changer açık mı?
local menuName = false
local lastClick = 0

function toggleChanger()
    if oppenedChanger then
        removeEventHandler('onClientRender', root, renderChanger)
        oppenedChanger = false
        showCursor(false)
        showChat(true)
        menuName = false
        triggerServerEvent("update.custom_hud", localPlayer, localPlayer)
    else
        lastClick = getTickCount() + 200
        addEventHandler('onClientRender', root, renderChanger)
        oppenedChanger = true
        showChat(false)
        showCursor(true)
        menuName = "main"
        w, h = 400, 600
        x, y = 25, (screenY - h) / 2
    end
end
-- bindKey('F1', 'down', toggleChanger)
-- addCommandHandler('arayüz', toggleChanger)

local robotoB = exports.assets:getFont('RobotoB', 15)
local robotoL = exports.assets:getFont('RobotoL', 10)
local roboto = exports.assets:getFont('Roboto', 10)
local fontAwesome = exports.assets:getFont('FontAwesome', 13)
local fontAwesome11 = exports.assets:getFont('FontAwesome', 11)
local fontAwesome15 = exports.assets:getFont('FontAwesome', 20)

function renderChanger()
    dxDrawRectangle(0, 0, screenX, screenY, tocolor(0, 0, 0, 200))
    if menuName == "main" then
        roundedRectangle(x, y, w, h, tocolor(10, 10, 10, 225))
        dxDrawText("Arayüzünü şekillendir.", x + 15, y + 10, 0, 0, tocolor(225, 225, 225), 1, robotoB)
        dxDrawText("Hoşgeldin, arayüzünü değiştirmek için güzel bir gün.", x + 15, y + 40, 0, 0, tocolor(225, 225, 225), 1, robotoL)
        dxDrawRectangle(x + 13, y + 70, w - 26, 1, tocolor(100, 100, 100))
        local count = 0
        for index, value in ipairs(queryTable) do
            count = count + 1
            if isInBox(x + 15, y + 35 + (count * 50), w - 40, 45) then
                roundedRectangle(x + 15, y + 35 + (count * 50), w - 30, 45, tocolor(35, 35, 35))
                if getKeyState("mouse1") and lastClick + 200 <= getTickCount() then
                    lastClick = getTickCount()
                    if value[5] == "close" then
                        toggleChanger()
                    else
                        menuName = value[5]

                        if menuName == "nametag-font" then
                            w, h = 450, 230
                            x, y = 25, (screenY - h) / 2
                        elseif menuName == "nametag-bar-color" then
                            w, h = 450, 185
                            x, y = 25, (screenY - h) / 2
                        elseif menuName == "hud" then
                            w, h = 450, 180
                            x, y = 25, (screenY - h) / 2
                        elseif menuName == "crosshair" then
                            w, h = 450, 180
                            x, y = 25, (screenY - h) / 2
                        elseif menuName == "graphics" then
                            toggleChanger()
                            executeCommandHandler("lkjsdhfklhsdjgkhdfjkgh")
                        else
                            w, h = 450, 125
                            x, y = 25, (screenY - h) / 2
                        end

                    end
                end
            else
                roundedRectangle(x + 15, y + 35 + (count * 50), w - 30, 45, tocolor(25, 25, 25))
            end

            if value[5] == "nametag-type" or value[5] == "nametag-font" then
                dxDrawText(value[1], x + 26, y + 45 + (count * 50), 35, 45, value[2], 1, fontAwesome)
            else
                dxDrawText(value[1], x + 25, y + 45 + (count * 50), 35, 45, value[2], 1, fontAwesome)
            end

            dxDrawText(value[3], x + 65, y + 40 + (count * 50), 35, 45, tocolor(200, 200, 200), 1, robotoL)
            dxDrawText(value[4], x + 65, y + 57 + (count * 50), 35, 45, tocolor(200, 200, 200), 1, roboto)
        end
    elseif #menuName > 0 then
        roundedRectangle(x, y, w, h, tocolor(10, 10, 10, 225))
        dxDrawText("Arayüzünü şekillendir.", x + 15, y + 10, 0, 0, tocolor(225, 225, 225), 1, robotoB)
        dxDrawText(choseTable[menuName]["name"], x + 15, y + 40, 0, 0, tocolor(225, 225, 225), 1, robotoL)
        dxDrawRectangle(x + 13, y + 70, w - 26, 1, tocolor(100, 100, 100))

        if isInBox(x + w - 40, y + 10, 30, 30) then
            roundedRectangle(x + w - 40, y + 10, 30, 30, tocolor(168, 50, 50, 240))
            dxDrawText("", x + w - 36, y + 14, 0, 0, tocolor(200, 200, 200), 1, fontAwesome)
            if getKeyState("mouse1") and lastClick + 200 <= getTickCount() then
                lastClick = getTickCount()
                menuName = "main"
                w, h = 400, 600
                x, y = 25, (screenY - h) / 2
            end
        else
            roundedRectangle(x + w - 40, y + 10, 30, 30, tocolor(35, 35, 35))
            dxDrawText("", x + w - 36, y + 14, 0, 0, tocolor(150, 150, 150), 1, fontAwesome)
        end

        if menuName == "crosshair" then
            roundedRectangle(x, y + 200, 175, 150, tocolor(10, 10, 10, 225))
            dxDrawText("Crosshair Önizlemesi", x + 15, y + 210, 0, 0, tocolor(225, 225, 225), 1, robotoL)
        end

        local count = 0
        local y = y + 83
        if choseTable[menuName] then
            for index, value in ipairs(choseTable[menuName]["articles"]) do
                count = count + 1

                if count > 3 then
                    count = 1
                    y = y + 50
                end

                if isInBox(x - 120 + (count * 135), y, 125, 30, 15) then
                    roundedCircleRectangle(x - 120 + (count * 135), y, 125, 30, 15, tocolor(35, 35, 35, 150))

                    if menuName == "crosshair" then
                        dxDrawImage(x + 75, (screenY - h) / 2 + 250, 100, 100, ":crosshair/crosshairs/" .. value[2] .. ".png", 0, 0, 0, tocolor(255, 255, 255))
                    end

                    if getKeyState("mouse1") and lastClick + 200 <= getTickCount() then
                        lastClick = getTickCount()
                        setElementData(localPlayer, choseTable[menuName]["data"], value[2])
                        if menuName == "crosshair" then
                            executeCommandHandler("cc", value[2])
                        end
                    end

                else
                    roundedCircleRectangle(x - 120 + (count * 135), y, 125, 30, 15, tocolor(35, 35, 35, 255))
                end

                if avaibleFonts[value[1]] then
                    if avaibleFonts[value[1]] == 1 then
                        dxDrawText(value[1], x - 115 + (count * 135), y + 6, 125, 30, tocolor(150, 150, 150), 1, value[1])
                    else
                        dxDrawText(value[1], x - 115 + (count * 135), y + 6, 125, 30, tocolor(150, 150, 150), 1, exports.assets:getFont(value[1], 10))
                    end
                else
                    dxDrawText(value[1], x - 115 + (count * 135), y + 6, 125, 30, tocolor(150, 150, 150), 1, roboto)
                end
            end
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

function isInBox(xS, yS, wS, hS)
    if (isCursorShowing()) then
        local cursorX, cursorY = getCursorPosition()
        cursorX, cursorY = cursorX * screenX, cursorY * screenY
        if (cursorX >= xS and cursorX <= xS + wS and cursorY >= yS and cursorY <= yS + hS) then
            return true
        else
            return false
        end
    end
end

function roundedCircleRectangle(x, y, width, height, radius, color, postGUI, subPixelPositioning)
    dxDrawRectangle(x + radius, y + radius, width - (radius * 2), height - (radius * 2), color, postGUI, subPixelPositioning)
    dxDrawCircle(x + radius, y + radius, radius, 180, 270, color, color, 16, 1, postGUI)
    dxDrawCircle(x + radius, (y + height) - radius, radius, 90, 180, color, color, 16, 1, postGUI)
    dxDrawCircle((x + width) - radius, (y + height) - radius, radius, 0, 90, color, color, 16, 1, postGUI)
    dxDrawCircle((x + width) - radius, y + radius, radius, 270, 360, color, color, 16, 1, postGUI)
    dxDrawRectangle(x, y + radius, radius, height - (radius * 2), color, postGUI, subPixelPositioning)
    dxDrawRectangle(x + radius, y + height - radius, width - (radius * 2), radius, color, postGUI, subPixelPositioning)
    dxDrawRectangle(x + width - radius, y + radius, radius, height - (radius * 2), color, postGUI, subPixelPositioning)
    dxDrawRectangle(x + radius, y, width - (radius * 2), radius, color, postGUI, subPixelPositioning)
end
