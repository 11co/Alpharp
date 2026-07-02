function clearMemory() local oldGarbage = math.floor(collectgarbage("count")) collectgarbage() outputDebugString(string.lower(getResourceName(getThisResource())).." collected "..oldGarbage-math.floor(collectgarbage("count")).." of "..oldGarbage.."KB") end setTimer(clearMemory, 1800000, 0) addCommandHandler("lag", clearMemory)

local screenX, screenY = guiGetScreenSize()
local width, height = 450, 350
local targetActivePlayer = nil

function findPlayerInventory(targetPlayer)
    local width, height = 405, 100
    targetActivePlayer = targetPlayer
    if isElement(mainWindow) then destroyElement(mainWindow) end
    mainWindow = guiCreateWindow((screenX-width)/2,(screenY-height)/2, width, height, getPlayerName(targetPlayer):gsub('_',' ').." adlı oyuncu eşyalarını görmek istiyor?", false)
    guiWindowSetMovable(mainWindow, false)
    guiWindowSetSizable(mainWindow, false)

    label = guiCreateLabel(18, 30, 500, 65, 'İşlem sonucu envanterini görecek kabul ediyor musun?', false, mainWindow)

    decline = guiCreateButton(15, 58, 180, 25, 'Reddet', false, mainWindow)
    accept = guiCreateButton(30+180, 58, 180, 25, 'Kabul Et', false, mainWindow)

    addEventHandler("onClientGUIClick", getRootElement(), function(button)
        if button == "left" and source == decline then 
            triggerServerEvent('police -> notifyDecline', resourceRoot, targetActivePlayer, localPlayer) -- REDDETME EVENTİ TETİKLENİYOR
            destroyElement(mainWindow)
        elseif button == "left" and source == accept then
            triggerServerEvent('police -> findPlayerInventory', resourceRoot, targetActivePlayer, localPlayer)
            destroyElement(mainWindow)
        end
    end)
end
addEvent("findPlayerInventory:triggerGUI", true)
addEventHandler("findPlayerInventory:triggerGUI", root, findPlayerInventory)

local notValueShow = {
    [746] = 'Kredi Kartı',
}

function playerInventory(targetPlayer,playeritems)
    if isElement(mainWindow) then destroyElement(mainWindow) end
    mainWindow = guiCreateWindow((screenX-width)/2,(screenY-height)/2, width, height, getPlayerName(targetPlayer):gsub('_',' ').." adlı oyuncunun "..(exports.global:formatMoney(getElementData(targetPlayer, 'money') or 0)).."₺ parası var", false)
    guiWindowSetMovable(mainWindow, false)
    guiWindowSetSizable(mainWindow, false)

    playerInventory = guiCreateGridList(5, 25, width-5, 280, false, mainWindow)

    pInvColName = guiGridListAddColumn(playerInventory, "Eşyaları", 0.65)
    pInvColValue = guiGridListAddColumn(playerInventory, "", 0.25)


    Items = {}

    for index, row in ipairs(playeritems) do

        tableIndex = false
        for index, table in ipairs(Items) do
            if (table.itemid == row.itemid) and (table.itemvalue == row.value) then
                tableIndex = index
            end
        end

        if not tableIndex then
            if row.itemid > 0 then
                table.insert(Items, {id=tonumber(row.id), itemid=tonumber(row.itemid), itemvalue=row.value, owner=tonumber(row.owner), count=1})
            end
        else
            Items[tableIndex].count = Items[tableIndex].count + 1
        end

    end

    for index, item in ipairs(Items) do 

        local row = guiGridListAddRow(playerInventory)
        local itemCount = item.count
        local itemValue = item.itemvalue
        local itemName = exports['al_item']:getItemName(item.itemid, itemValue)
        
        if notValueShow[item.itemid] then
            itemName = notValueShow[item.itemid]
        end

        if itemCount > 1 then
            itemName = '(x'..itemCount..') '..itemName
        end

        guiGridListSetItemText(playerInventory, row, pInvColName, itemName, false, true)
        guiGridListSetItemData(playerInventory, row, pInvColName, item.itemid, false, true)
        guiGridListSetItemText(playerInventory, row, pInvColValue, "", false, true)
        guiGridListSetItemData(playerInventory, row, pInvColValue, itemValue, false, true)
    end

    closeButton = guiCreateButton(10, height-35, width-5, 25, "Arayüzü Kapat", false, mainWindow)

    addEventHandler("onClientGUIClick", getRootElement(), function(button)
        if button == "left" and source == closeButton then 
            destroyElement(mainWindow)
        end
    end)
end
addEvent("playerInventory:triggerGUI", true)
addEventHandler("playerInventory:triggerGUI", root, playerInventory)