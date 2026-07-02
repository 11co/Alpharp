-- Temizlik ve hafıza yönetimi
function clearMemory()
    local oldGarbage = math.floor(collectgarbage("count"))
    collectgarbage()
    outputDebugString(string.lower(getResourceName(getThisResource())).." collected "..oldGarbage-math.floor(collectgarbage("count")).." of "..oldGarbage.."KB")
end
setTimer(clearMemory, 1800000, 0)
addCommandHandler("lag", clearMemory)

local sx, sy = guiGetScreenSize()
local width, height = 470, 450
local mainWindow, gridlist, stickerName, stickerPrice, closeButton, chooseButton, image
local myStickersGridlist

-- Etiket satın alma arayüzü
function buyIcons()
    if isElement(mainWindow) then destroyElement(mainWindow) end

    mainWindow = guiCreateWindow((sx - width) / 2, (sy - height) / 2, width, height, "Etiket satın alma arayüzü", false)
    guiCreateLabel(15, 35, width - 5, height - 5, 
        "Etiketi satın aldıktan sonra /etiketlerim yazıp aktif edebilirsiniz.\nSağ tarafta etiketin nasıl göründüğünü önizleyebilirsiniz.\nAldıktan sonra geri iade yapılmaz seçim yaparken dikkatli davranınız.", 
        false, mainWindow)

    gridlist = guiCreateGridList(5, 95, width - 5, height - 140, false, mainWindow)
    stickerName = guiGridListAddColumn(gridlist, "Etiketler", 0.94 / 2)
    stickerPrice = guiGridListAddColumn(gridlist, "Fiyat", 0.94 / 2)
    guiGridListSetSortingEnabled(gridlist, false)

    guiWindowSetMovable(mainWindow, false)
    guiWindowSetSizable(mainWindow, false)
    showCursor(true)
    reloadBuyIcons()

    closeButton = guiCreateButton(5, height - 35, (width - 25) / 2 - 5, 25, "Arayüzü Kapat", false, mainWindow)
    chooseButton = guiCreateButton(5 + (width - 25) / 2, height - 35, width - 5, 25, "Satın Al", false, mainWindow)
end
-- addCommandHandler('etiketal', buyIcons)

-- Etiketleri yükleme
function reloadBuyIcons()
    local customtable = getElementData(localPlayer, "custom_icons") or {}

    for i = 1, #icons do
        local name = icons[i]
        if name[2] then
            local row = guiGridListAddRow(gridlist)
            guiGridListSetItemText(gridlist, row, stickerName, name[1], false, true)
            guiGridListSetItemText(gridlist, row, stickerPrice, name[2] .. "₺", false, true)
            guiGridListSetItemData(gridlist, row, 1, i)

            for _, value in ipairs(customtable) do
                if value == i then
                    for col = 1, 2 do
                        guiGridListSetItemColor(gridlist, row, col, 0, 200, 0)
                    end
                    guiGridListSetItemText(gridlist, row, stickerPrice, "Alındı", false, true)
                end
            end
        end
    end
end

-- GUI tıklama olayları
addEventHandler("onClientGUIClick", resourceRoot, function(button)
    if source == closeButton then
        destroyElement(mainWindow)
        showCursor(false)
    elseif source == gridlist then
        if isElement(image) then destroyElement(image) end
        local row, _ = guiGridListGetSelectedItem(gridlist)
        if row ~= -1 then
            local iconId = tonumber(guiGridListGetItemData(gridlist, row, 1))
            image = guiCreateStaticImage(width - 60, 30, 45, 45, ":nametag/samp/stickers/s" .. iconId .. ".png", false, mainWindow)
        end
    elseif source == chooseButton then
        local row, _ = guiGridListGetSelectedItem(gridlist)
        if row ~= -1 then
            local name = guiGridListGetItemText(gridlist, row, 1)
            local priceText = guiGridListGetItemText(gridlist, row, 2)
            if priceText ~= "Alındı" then
                local price = tonumber(priceText:gsub("₺",""))
                local iconId = tonumber(guiGridListGetItemData(gridlist, row, 1))
                -- Server üzerinden güvenli satın alma
                triggerServerEvent('custom_sticker > updateDatabase', localPlayer, localPlayer, "save_stickers", price, iconId)
            else
                outputChatBox("[!]#F9F9F9 " .. name .. " adlı ürün zaten sizde mevcut /etiketlerim.", 255, 0, 0, true)
            end
        end
    end
end)

-- Kendi etiketlerini seçme arayüzü
local widthMy, heightMy = 470 / 2, 450 / 2
function myStickers()
    if isElement(mainWindow) then destroyElement(mainWindow) end

    mainWindow = guiCreateWindow(sx - widthMy - 5, (sy - heightMy) / 2, widthMy, heightMy, "Etiket Seçme Arayüzü", false)
    myStickersGridlist = guiCreateGridList(5, 25, widthMy, heightMy, false, mainWindow)
    stickerName = guiGridListAddColumn(myStickersGridlist, "Etkileşim", 0.85)
    guiGridListSetSortingEnabled(myStickersGridlist, false)

    guiWindowSetMovable(mainWindow, false)
    guiWindowSetSizable(mainWindow, false)
    showCursor(true)
    reloadMyStickers()
end
addCommandHandler('etiketlerim', myStickers)

-- Kendi etiketlerini yükleme
function reloadMyStickers()
    guiGridListClear(myStickersGridlist)
    local row = guiGridListAddRow(myStickersGridlist)
    guiGridListSetItemText(myStickersGridlist, row, stickerName, "Arayüzü sonlandır", false, true)
    row = guiGridListAddRow(myStickersGridlist)
    guiGridListSetItemText(myStickersGridlist, row, stickerName, "Etiketimi kaldır", false, true)

    local customtable = getElementData(localPlayer, "custom_icons") or {}
    for i = 1, #icons do
        local name = icons[i]
        local row = guiGridListAddRow(myStickersGridlist)
        for _, value in ipairs(customtable) do
            if value == row - 1 then
                guiGridListSetItemText(myStickersGridlist, row, stickerName, name[1], false, true)
                guiGridListSetItemData(myStickersGridlist, row, stickerName, i)

                if getElementData(localPlayer, 'selected_sticker') == i or getElementData(localPlayer, 'selected_donate_sticker') == i then
                    guiGridListSetItemColor(myStickersGridlist, row, 1, 0, 200, 0)
                else
                    guiGridListSetItemColor(myStickersGridlist, row, 1, 200, 0, 0)
                end
            end
        end
    end
end

-- Etkinlik: kendi etiket seçimi
addEventHandler("onClientGUIDoubleClick", resourceRoot, function()
    if source == myStickersGridlist then
        local row, _ = guiGridListGetSelectedItem(myStickersGridlist)
        if row == 0 then
            destroyElement(mainWindow)
            showCursor(false)
        elseif row == 1 then
            setElementData(localPlayer, 'selected_sticker', 0)
            setElementData(localPlayer, 'selected_donate_sticker', 0)
            reloadMyStickers()
            triggerServerEvent('custom_sticker > updateDatabase', localPlayer, localPlayer, "active_sticker")
        elseif row > 1 then
            local id = guiGridListGetItemData(myStickersGridlist, row, 1)
            local rowData = icons[id]
            if not rowData[2] then
                setElementData(localPlayer, 'selected_donate_sticker', id)
                triggerServerEvent('custom_sticker > updateDatabase', localPlayer, localPlayer, "active_donate_sticker")
            else
                setElementData(localPlayer, 'selected_sticker', id)
                triggerServerEvent('custom_sticker > updateDatabase', localPlayer, localPlayer, "active_sticker")
            end
            reloadMyStickers()
        end
    end
end)

-- Server’dan satın alma sonucu
addEvent('custom_sticker > purchaseSuccess', true)
addEventHandler('custom_sticker > purchaseSuccess', localPlayer, function(price)
    guiGridListClear(gridlist)
    reloadBuyIcons()
    outputChatBox("[!]#F9F9F9 Sticker satın alındı! Harcanan: " .. price .. "₺", 0, 255, 0, true)
end)

addEvent('custom_sticker > purchaseFailed', true)
addEventHandler('custom_sticker > purchaseFailed', localPlayer, function(price, balance)
    outputChatBox("[!]#F9F9F9 Yetersiz bakiye! Bu ürünü almak için " .. (price - balance) .. "₺ daha gerekli.", 255, 0, 0, true)
end)
