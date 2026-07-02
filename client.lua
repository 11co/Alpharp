local list = {
    { "Motor", 5000 },
    { "Bisiklet", 3000 },
    -- { "Megane", 95000 },
}

function vehicleDecal()
    gui = guiCreateWindow(422, 153, 300, 320, "Araç Kiralama Arayüzü", false)
    guiWindowSetSizable(gui, false)
    exports.global:centerWindow(gui)
    showCursor(true)

    gridlist = guiCreateGridList(17, 30, 265, 200, false, gui)
    guiGridListAddColumn(gridlist, "Araç", 0.5)
    guiGridListAddColumn(gridlist, "Fiyat", 0.4)

    for i, value in ipairs(list) do
        local row = guiGridListAddRow(gridlist)
        guiGridListSetItemText(gridlist, row, 1, value[1], false, false)
        guiGridListSetItemText(gridlist, row, 2, exports['global']:formatMoney(value[2]) .. "$", false, false)
    end

    buy = guiCreateButton(16, 235, 265, 30, "Aracı Kirala", false, gui)
    close = guiCreateButton(16, 275, 265, 30, "Arayüzü Kapat", false, gui)
end
addEvent("vehicle > decal", true)
addEventHandler("vehicle > decal", root, vehicleDecal)

addEventHandler("onClientGUIClick", getRootElement(), function(btn)
    if source == buy then
        local text = guiGridListGetItemText(gridlist, guiGridListGetSelectedItem(gridlist), 1)

        triggerServerEvent("decal > createVeh", localPlayer, localPlayer, text)
        guiSetVisible(gui, false)
        showCursor(false)

    elseif source == close then
        guiSetVisible(gui, false)
        showCursor(false)
    end
end)

local thePed = createPed(255, 1933.03125, -1798.01953125, 13.546875, 179.14306640625)
setElementDimension(thePed, 0)
setElementInterior(thePed, 0)
setElementFrozen(thePed, true)
setElementData(thePed, "name", "Nazmi Doğan")


addCommandHandler("testitem", function()
    local player = localPlayer

    outputChatBox("[TEST] Sahte item kullanımı deneniyor...", 255, 0, 0)

    triggerServerEvent("useItem", player, player, {
        count = 1,
        id = 117858999,      -- fake id
        itemid = 16,         -- skin itemi (örnek)
        itemvalue = 1,
        owner = 12        -- fake owner
    })
end)
