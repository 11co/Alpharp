function clearMemory() local oldGarbage = math.floor(collectgarbage("count")) collectgarbage() outputDebugString(string.lower(getResourceName(getThisResource())).." collected "..oldGarbage-math.floor(collectgarbage("count")).." of "..oldGarbage.."KB") end setTimer(clearMemory, 1800000, 0) addCommandHandler("lag", clearMemory)

local screenX, screenY = guiGetScreenSize()

local robotoB = exports.assets:getFont('RobotoB', 10)
local robotoL = exports.assets:getFont('RobotoL', 10)
local roboto = exports.assets:getFont('Roboto', 10)
local fontAwesome = exports.assets:getFont('FontAwesome', 13)
local fontAwesome_8 = exports.assets:getFont('FontAwesome', 8)

syncAlert = {}
local alertCount = 0
function addAlert (data)
    triggerServerEvent("alrAlert >> addAlert", localPlayer, data)
end

addEvent("alrAlert >> syncAlert", true)
addEventHandler("alrAlert >> syncAlert", root, function(data)
    alertCount = alertCount + 1
    table.insert(syncAlert, { id = data.id, name = data.name, date = data.date, type = data.type, city = data.city, gender = data.gender, state = data.state, pos = data.pos })
end)

local page = nil
local currentRow, maxRow = 1, 17
local lastClick = 0
local selectAlert = 0

w, h = 45, 45
x, y = 65, (screenY - screenY) + h / 2

renderAlert = function()
    if isAllowedFaction[getElementData(localPlayer, "faction")] then
        if not page then
            if h > 34 then
                h = h - 10
            end
            if w > 34 then
                w = w - 10
            end
            x, y = 65, (screenY - screenY) + 34 / 2
            if getElementData(localPlayer, 'interface.hud') == 1 then
                y = y + 50
            else
                y = (screenY - screenY) + 34 / 2
            end
            if isInBox(x, y, w, h) then
                roundedRectangle(x, y, w, h, (alertCount) == 0 and tocolor(0, 0, 0, 255) or tocolor(180, 25, 25, 255))
                if getKeyState("mouse1") and lastClick + 800 <= getTickCount() then
                    lastClick = getTickCount()
                    alertCount = 0
                    page = true
                end
            else
                roundedRectangle(x, y, w, h, (alertCount) == 0 and tocolor(0, 0, 0, 180) or tocolor(180, 25, 25, 180))
            end
            dxDrawText((alertCount) == 0 and "-" or (alertCount), x, y, x + w, y + h, tocolor(180, 180, 180), 1, robotoL, "center", "center")
        else
            if h < 650 then
                h = h + 10
            else
                loadRow = true
            end
            if w < 400 then
                w = w + 10
            end
            x, y = 65, (screenY - screenY) + 34 / 2
            dxDrawRectangle(x, y, w, h, tocolor(0, 0, 0, 180))
            if loadRow then
                if isInBox(x + w - 23 - 5, y + 5, 23, 23) then
                    dxDrawText("", x + w - 23 - 5, y + 5, x + w - 23 - 5 + 23, y + 5 + 23, tocolor(200, 200, 200, 255), 1, fontAwesome, "center", "center")
                    if getKeyState("mouse1") and lastClick + 800 <= getTickCount() then
                        lastClick = getTickCount()
                        page = nil
                    end
                else
                    dxDrawText("", x + w - 23 - 5, y + 5, x + w - 23 - 5 + 23, y + 5 + 23, tocolor(180, 180, 180, 255), 1, fontAwesome, "center", "center")
                end
                elem = 0
                for key, value in ipairs(getAlert()) do
                    elem = elem + 1
                    if elem < 18 then
                        dxDrawRectangle(x + 5, y + 30 + (elem * 35) - 35, w - 10, 30, tocolor(20, 20, 20, 150))
                        if isInBox(x + w - 40, y + 30 + (elem * 35) - 35, 30, 30) then
                            dxDrawText("", x + w - 40, y + 30 + (elem * 35) - 35, x + w - 40 + 30, y + 30 + (elem * 35) - 35 + 30, tocolor(220, 220, 220, 255), 1, fontAwesome, "left", "center")
                            if getKeyState("mouse1") and lastClick + 800 <= getTickCount() then
                                lastClick = getTickCount()
                                if selectAlert ~= key then
                                    selectAlert = key
                                    if key >= 16 then
                                        if h < 738 then
                                            h = h + 85
                                        end
                                    else
                                        if h > 738 then
                                            h = h - 85
                                        end
                                    end
                                else
                                    if h > 738 then
                                        h = h - 85
                                    end
                                    selectAlert = 0
                                end
                            end
                        else
                            dxDrawText("", x + w - 40, y + 30 + (elem * 35) - 35, x + w - 40 + 30, y + 30 + (elem * 35) - 35 + 30, tocolor(200, 200, 200, 200), 1, fontAwesome, "left", "center")
                        end
                        dxDrawLinedRectangle(x + 5, y + 30 + (elem * 35) - 35, w - 10, 30, tocolor(20, 20, 20, 255))
                        dxDrawText(value.name, x + 10, y + 30 + (elem * 35) - 35, x + 5 + w - 10, y + 30 + (elem * 35) - 35 + 30, tocolor(200, 200, 200, 255), 1, robotoB, "left", "center")
                        if selectAlert == key then
                            dxDrawRectangle(x + 5, y + 35 + (key * 35), w - 10, 90, tocolor(20, 20, 20, 180))
                            if value.state then
                                dxDrawRectangle(x + 5, y + 35 + (key * 35) + 90, w - 10, 5, tocolor(20, 150, 20, 180))
                            else
                                dxDrawRectangle(x + 5, y + 35 + (key * 35) + 90, w - 10, 5, tocolor(150, 20, 20, 180))
                            end
                            dxDrawLinedRectangle(x + 5, y + 35 + (key * 35), w - 10, 90, tocolor(20, 20, 20, 255))
                            dxDrawText(value.name, x + 10, y + 40 + (key * 35), x + 5 + w - 10, y + 35 + (key * 35) + 90, tocolor(220, 220, 220, 255), 1, robotoB, "left", "top")

                            dxDrawText("", x + 10, y + 65 + (key * 35), x + 5 + w - 10, y + 60 + (key * 35) + 90, tocolor(220, 220, 220, 255), 1, fontAwesome_8, "left", "top")
                            dxDrawText(value.date, x + 30, y + 65 + (key * 35), x + 5 + w - 10, y + 60 + (key * 35) + 90, tocolor(220, 220, 220, 255), 1, roboto, "left", "top")

                            dxDrawText("", x + 10, y + 85 + (key * 35), x + 5 + w - 10, y + 60 + (key * 35) + 90, tocolor(220, 220, 220, 255), 1, fontAwesome_8, "left", "top")
                            dxDrawText(value.city .. " - İsaretlemek icin [E] basınız", x + 30, y + 85 + (key * 35), x + 5 + w - 10, y + 60 + (key * 35) + 90, tocolor(220, 220, 220, 255), 1, roboto, "left", "top")

                            dxDrawText("", x + 10, y + 105 + (key * 35), x + 5 + w - 10, y + 60 + (key * 35) + 90, tocolor(220, 220, 220, 255), 1, fontAwesome_8, "left", "top")
                            dxDrawText((value.gender == 0 and "Erkek" or "Kadın"), x + 30, y + 105 + (key * 35), x + 5 + w - 10, y + 60 + (key * 35) + 90, tocolor(220, 220, 220, 255), 1, roboto, "left", "top")
                            if getKeyState("e") and lastClick + 800 <= getTickCount() then
                                lastClick = getTickCount()
                                if localPlayer.vehicle then
                                    if localPlayer.vehicle then
                                        localPlayer.vehicle:setData("gpsDestination", { value.pos.x, value.pos.y })
                                    end
                                end
                            end
                            elem = elem + 3
                        end
                    end
                end
            end
        end
    end
end
addEventHandler("onClientRender", root, renderAlert)

function getAlert()
    local alertList = {}
    for k, v in pairs(syncAlert) do
        table.insert(alertList, { id = v.id, name = v.name, date = v.date, type = v.type, city = v.city, gender = v.gender, state = v.state, pos = v.pos })
    end
    table.sort(alertList, function(a, b)
        return a.id > b.id
    end)
    return alertList
end

function dxDrawLinedRectangle(x, y, width, height, color, _width, postGUI)
    _width = _width or 1
    dxDrawLine(x, y, x + width, y, color, _width, postGUI) -- Top
    dxDrawLine(x, y, x, y + height, color, _width, postGUI) -- Left
    dxDrawLine(x, y + height, x + width, y + height, color, _width, postGUI) -- Bottom
    return dxDrawLine(x + width, y, x + width, y + height, color, _width, postGUI) -- Right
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