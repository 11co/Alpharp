function clearMemory() local oldGarbage = math.floor(collectgarbage("count")) collectgarbage() outputDebugString(string.lower(getResourceName(getThisResource())).." collected "..oldGarbage-math.floor(collectgarbage("count")).." of "..oldGarbage.."KB") end setTimer(clearMemory, 1800000, 0) addCommandHandler("lag", clearMemory)

local screenX, screenY = guiGetScreenSize()
local w, h = 400, 200
local x, y = (screenX - w) / 2, (screenY - h) / 2

local robotoB = exports.assets:getFont('RobotoB', 15)
local robotoL = exports.assets:getFont('RobotoL', 10)
local roboto = exports.assets:getFont('Roboto', 10)
local fontAwesome = exports.assets:getFont('FontAwesome', 13)
local fontAwesome11 = exports.assets:getFont('FontAwesome', 11)
local fontAwesome35 = exports.assets:getFont('FontAwesome', 35)

local ticketPrice = 1000
ped = createPed(172, 396.5, -2080, 7.8300905227661, 180)
setPedAnimation(ped, "GANGS", "leanIDLE", -1, true, false, false)
ped.frozen = true

addEventHandler("onClientRender", root, function()
    if shopRender then
        if getDistanceBetweenPoints3D(ped.position, localPlayer.position) > 3 then
            return startShop(false)
        end
        roundedRectangle(x, y, w, h, tocolor(10, 10, 10, 200))
        if isInBox(x + w - 25, y + 5, 20, 20) then
            dxDrawText("", x + w - 25, y + 5, x + w - 25 + 20, y + 5 + 20, tocolor(135, 70, 70), 1, fontAwesome, "center", "center")
        else
            dxDrawText("", x + w - 25, y + 5, x + w - 25 + 20, y + 5 + 20, tocolor(135, 50, 50), 1, fontAwesome, "center", "center")
        end
        roundedRectangle(x + (w / 2 - (w / 5) / 2), y + (h / 2) - (w / 5) / 2, w / 5, w / 5, tocolor(0, 0, 0, 255))

        dxDrawText(ticketPrice .. "₺", x + (w / 2 - (w / 5) / 2), (y + (h / 2) - (w / 5) / 2) - 10, x + (w / 2 - (w / 5) / 2) + (w / 5), (y + (h / 2) - (w / 5) / 2) + (w / 5), tocolor(180, 180, 180), 1, robotoL, "center", "top")
        dxDrawText("", x + (w / 2 - (w / 5) / 2), (y + (h / 2) - (w / 5) / 2), x + (w / 2 - (w / 5) / 2) + (w / 5), (y + (h / 2) - (w / 5) / 2) + (w / 5), tocolor(100, 100, 100), 1, fontAwesome35, "center", "center")
        dxDrawText('Buradan balon bileti alabilirsiniz.\nSatın almak için #c7c7c7enter#646464 tuşuna basınız', x + (w / 2 - (w / 5) / 2), (y + (h / 2) - (w / 5) / 2), x + (w / 2 - (w / 5) / 2) + (w / 5), (y + (h / 2) - (w / 5) / 2) + (w / 5) + 45, tocolor(100, 100, 100), 1, roboto, "center", "bottom", false, false, true, true)
        dxDrawText("Biletini Al.", x + 15, y + 10, 0, 0, tocolor(225, 225, 225), 1, robotoB)
    end
end)

function startShop (state)
    shopRender = state
end

addEventHandler("onClientClick", root, function(button, state, _, _, _, _, _, element)
    if not shopRender then
        if isElement(element) then
            if element == ped then
                if getDistanceBetweenPoints3D(ped.position, localPlayer.position) < 3 then
                    if button == "right" and state == "down" then
                        startShop(true)
                    end
                end
            end
        end
    else
        if isInBox(x + w - 25, y + 5, 20, 20) then
            if button == "left" and state == "down" then
                startShop(false)
            end
        end
    end
end)

addEventHandler("onClientKey", root, function(button, press)
    if shopRender then
        if button == "enter" and press then
            startShop(false)
            triggerServerEvent("alr_funfair >> giveTicket", localPlayer, localPlayer, ticketPrice)
        end
    end
end)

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

function balloonLoad()
    local balonTXD = engineLoadTXD("files/mods/balloon.txd")
    engineImportTXD(balonTXD, 1928)
    local balonDFF = engineLoadDFF("files/mods/balloon.dff", 1928)
    engineReplaceModel(balonDFF, 1928)
    local balonCOL = engineLoadCOL("files/mods/balloon.col")
    engineReplaceCOL(balonCOL, 1928)
end
addEventHandler("onClientResourceStart", getResourceRootElement(getThisResource()), balloonLoad)
addCommandHandler("reloadballoon", balloonLoad)

addCommandHandler("devmode",
        function()
            setDevelopmentMode(true)
        end
)