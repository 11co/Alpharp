function clearMemory() local oldGarbage = math.floor(collectgarbage("count")) collectgarbage() outputDebugString(string.lower(getResourceName(getThisResource())).." collected "..oldGarbage-math.floor(collectgarbage("count")).." of "..oldGarbage.."KB") end setTimer(clearMemory, 1800000, 0) addCommandHandler("lag", clearMemory)

local sx, sy = guiGetScreenSize()
local skin = nil
local lastClick = 0

local Johnson = createPed(135, 683.8203125, -1780.61328125, 14.1015625, 360)
setElementDimension(Johnson, 0)
setElementInterior(Johnson, 0)
setElementFrozen(Johnson, true)
addEventHandler("onClientClick", root, function(b, s, _, _, _, _, _, elem)
    if (b == "right" and s == "down" and elem and getElementType(elem) == "ped" and elem == Johnson) then
        startres()
    end
end)

local awesome = exports["fonts"]:getFont('FontAwesome', 11)
local roboto = exports["fonts"]:getFont('Roboto', 11)
local selected_skin = 1

local erkekSkin = {
    { 1, 0 },
    { 2, 0 },
	{ 5, 0 },
    { 7, 0 },
    { 8, 0 },
    { 14, 0 },
    { 15, 0 },
    { 16, 0 },
    { 17, 0 },
    { 18, 0 },
    { 19, 0 },
    { 20, 0 },
    { 21, 0 },
    { 22, 0 },
    { 23, 0 },
    { 24, 0 },
    { 25, 0 },
    { 26, 0 },
    { 27, 0 },
    { 28, 0 },
    { 29, 0 },
    { 30, 0 },
    { 32, 0 },
    { 33, 0 },
    { 34, 0 },
    { 35, 0 },
    { 36, 0 },
    { 37, 0 },
    { 42, 0 },
    { 43, 0 },
    { 44, 0 },
    { 46, 0 },
    { 47, 0 },
    { 48, 0 },
    { 49, 0 },
    { 50, 0 },
    { 51, 0 },
    { 52, 0 },
    { 57, 0 },
    { 58, 0 },
    { 59, 0 },
    { 60, 0 },
    { 61, 0 },
    { 62, 0 },
    { 65, 0 },
    { 66, 0 },
    { 67, 0 },
    { 68, 0 },
    { 70, 0 },
    { 72, 0 },
    { 73, 0 },
    { 78, 0 },
    { 79, 0 },
    { 81, 0 },
    { 82, 0 },
    { 83, 0 },
    { 84, 0 },
    { 94, 0 },
    { 95, 0 },
    { 96, 0 },
    { 97, 0 },
    { 98, 0 },
    { 99, 0 },
    { 100, 0 },
    { 101, 0 },
    { 102, 0 },
    { 103, 0 },
    { 105, 0 },
    { 106, 0 },
    { 107, 0 },  
    { 108, 0 },  
    { 109, 0 },  
    { 110, 0 },  
    { 111, 0 },  
    { 112, 0 },  
    { 113, 0 },  
    { 114, 0 },     
    { 115, 0 },  
    { 116, 0 },  
    { 117, 0 },  
    { 118, 0 },  
    { 119, 0 },  
    { 120, 0 },   
    { 121, 0 },
    { 122, 0 },
    { 123, 0 },
    { 124, 0 },
    { 126, 0 },
    { 128, 0 },
    { 133, 0 },
    { 135, 0 },
    { 142, 0 },
    { 143, 0 },
    { 146, 0 },
    { 147, 0 },
    { 153, 0 },  
    { 154, 0 },
    { 156, 0 },
    { 158, 0 },
    { 159, 0 },
    { 160, 0 },
    { 161, 0 },
    { 165, 0 },
    { 166, 0 },
    { 170, 0 },
    { 171, 0 },
    { 173, 0 },
    { 175, 0 },
    { 176, 0 },
    { 177, 0 },
    { 180, 0 },
    { 181, 0 },
    { 183, 0 },
    { 184, 0 },
    { 185, 0 },
    { 186, 0 },
    { 187, 0 },
    { 188, 0 },
    { 189, 0 },
    { 198, 0 },
    { 199, 0 },
    { 206, 0 },
    { 213, 0 },
    { 217, 0 },
    { 221, 0 },
    { 222, 0 },
    { 223, 0 },
    { 227, 0 },
    { 228, 0 },
    { 229, 0 },
    { 234, 0 },
    { 240, 0 },
    { 241, 0 },
    { 242, 0 },
    { 247, 0 },
    { 248, 0 },
    { 249, 0 },
    { 250, 0 },
    { 261, 0 },
	
}

local kizSkin = {
    { 9, 1 },
    { 11, 1 },
    { 12, 1 },
    { 13, 1 },
    { 31, 1 },
    { 40, 1 },
    { 41, 1 },  
    { 54, 1 },
    { 55, 1 },
    { 63, 1 },
    { 64, 1 }, 
    { 69, 1 },
    { 75, 1 },
    { 76, 1 },
    { 77, 1 },
    { 85, 1 },
    { 86, 1 },
    { 87, 1 },
    { 88, 1 },
    { 90, 1 },
    { 91, 1 },   
    { 92, 1 },   
    { 93, 1 }, 
    { 138, 1 },
    { 139, 1 },
    { 140, 1 },
    { 141, 1 },
    { 145, 1 },
    { 148, 1 },
    { 150, 1 },
    { 169, 1 },
    { 172, 1 },
    { 178, 1 },
    { 195, 1 },
    { 226, 1 },
    { 237, 1 },
    { 243, 1 },
    { 246, 1 },
    { 251, 1 },
    { 256, 1 },
    { 257, 1 },
}

local Timercik
local allTable
setElementData(localPlayer, "clearsc", 0)
function startres()
    addEventHandler('onClientRender', root, clientSkinShop)
    selected_skin = 1

    if (getElementData(localPlayer, "gender") or 0) == 1 then
        allTable = kizSkin
    else
        allTable = erkekSkin
    end

    skin = createPed(allTable[1][1], 682.5263671875, -1773.775390625, 14.1015625)
    setElementInterior(skin, 0)
    setElementDimension(skin, 0)
    setCameraMatrix(677.7421875, -1776.3544921875, 14.1015625, 679.7080078125, -1775.2236328125, 14.1015625)
    showCursor(true)
    setElementData(localPlayer, "clearsc", 1)

    Timercik = Timer(function()
        if isElement(skin) then
            rx, ry, rz = getElementRotation(skin)
            setElementRotation(skin, rx, ry, rz + 1)
        end
    end, 0, 0)
    setElementData(localPlayer, 'mjolnir.skin', true)
end

setCameraTarget(localPlayer, localPlayer)
function closeSkinShop()
    removeEventHandler('onClientRender', root, clientSkinShop)
    destroyElement(skin)
    selected_skin = 1
    setCameraTarget(localPlayer, localPlayer)
    setElementPosition(localPlayer, 684.2783203125, -1778.3828125, 14.1015625)
    setElementRotation(localPlayer, 343, 0, 0)
    showCursor(false)
    setElementData(localPlayer, "clearsc", 0)
    if isTimer(Timercik) then
        killTimer(Timercik)
    end
    setElementData(localPlayer, 'mjolnir.skin', false)
end
addEvent('skinshop > menu > close', true)
addEventHandler('skinshop > menu > close', root, closeSkinShop)

function clientSkinShop()

    local text = "Beğendiğiniz kıyafeti almak için 'enter' geri gelmek için 'backspace' diğer kıyafete geçmek için sağ sol tuşlarını kullanabilirsiniz. "
    local textWidth = dxGetTextWidth(text, 1, roboto)
    roundedRectangle((sx - textWidth) / 2 - 10, sy - 75, textWidth + 25, 25, tocolor(24, 24, 24, 170), tocolor(24, 24, 24, 170))
    dxDrawText(text, (sx - textWidth) / 2 + 2, sy - 73, textWidth + 25, 25, tocolor(200, 200, 200), 1, roboto)

    local text = "Kıyafetlerin fiyatı aynıdır 500₺"
    local textWidth = dxGetTextWidth(text, 1, roboto)
    roundedRectangle((sx - textWidth) / 2 - 10, sy - 45, textWidth + 25, 25, tocolor(24, 24, 24, 170), tocolor(24, 24, 24, 170))
    dxDrawText(text, (sx - textWidth) / 2 + 2, sy - 43, textWidth + 25, 25, tocolor(200, 200, 200), 1, roboto)

    if getKeyState("backspace") and lastClick + 200 <= getTickCount() then
        lastClick = getTickCount()
        closeSkinShop()
    end

    if getKeyState("enter") and lastClick + 200 <= getTickCount() then
        lastClick = getTickCount()
        local skinID = allTable[selected_skin][1]
    
        triggerServerEvent("skin > buy", localPlayer, skinID)
    
        setTimer(closeSkinShop, 300, 1)
    end
    

    if getKeyState("arrow_r") and lastClick + 200 <= getTickCount() then
        lastClick = getTickCount()

        if selected_skin < #allTable then
            selected_skin = selected_skin + 1
        else
            selected_skin = 1
        end
        setElementModel(skin, allTable[selected_skin][1])
    end

    if getKeyState("arrow_l") and lastClick + 200 <= getTickCount() then
        lastClick = getTickCount()

        if selected_skin > 1 then
            selected_skin = selected_skin - 1
        else
            selected_skin = #allTable
        end
        setElementModel(skin, allTable[selected_skin][1])
    end


end

function isInBox(xS, yS, wS, hS)
    if (isCursorShowing()) then
        local cursorX, cursorY = getCursorPosition()
        local sX, sY = guiGetScreenSize()
        cursorX, cursorY = cursorX * sX, cursorY * sY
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


