local screenX, screenY = guiGetScreenSize()
local x, y = screenX / 2 - 150, 150
local shopID = 1
local itemsTable = items[shopID]
local basket = {}
local itemWidth = 250
local itemHeight = 130
local horizontalGap = 20
local verticalGap = 20

local visibleItems = math.floor((screenY - y) / (itemHeight + verticalGap))
local numRows = math.ceil(#itemsTable.items / 3)
local maxScroll = math.max(0, numRows - visibleItems)
local scrollPosition = 0
local lastClick = 0
local shopVisible = false


function explode(div, str)
    if (div == '') then
        return false
    end
    local pos, arr = 0, {}
    for st, sp in function()
        return string.find(str, div, pos, true)
    end do
        table.insert(arr, string.sub(str, pos, st - 1))
        pos = sp + 1 
    end
    table.insert(arr, string.sub(str, pos))
    return arr
end

function getItemImg(itemID, itemValue)
    if itemID == 16 then
        -- return ':account/img/' .. ('%03d'):format(itemValue) .. '.png'
        return ':al_item/images/16.png'
    elseif itemID == 115 then
        local itemValueExploded = explode(':', itemValue)
        return ':al_item/images/-' .. itemValueExploded[1] .. '.png'
    elseif itemID == 147 then
        if (itemValue and itemValue ~= 1) then
            return ':al_item/images/147b.png'
        else
            return ':al_item/images/147.png'
        end
    else
        return ':al_item/images/' .. itemID .. '.png'
    end
end
function clickPed(button, state, absX, absY, wx, wy, wz, element)
    if element and getElementType(element) == "ped" and state == "down" and getElementData(element, "shop") and not shopVisible then
        local x, y, z = getElementPosition(getLocalPlayer())
        if getDistanceBetweenPoints3D(x, y, z, wx, wy, wz) <= 5 then
            if not getPedOccupiedVehicle(localPlayer) then
                shopID = tonumber(getElementData(element, "type") or -1)
                setElementData(localPlayer, "shopType", shopID, true)
                itemsTable = items[shopID]
                basket = {}
                lastClick = getTickCount() + 300
                toggleShop()
            else
                outputChatBox("[!]#F9F9F9 Alışveriş yapmak için araçtan inmelisin.", 255, 0, 0, true)
            end
        end
    end
end
addEventHandler("onClientClick", getRootElement(), clickPed, true)

function toggleShop()
    if not shopVisible then
        shopVisible = true 
        addEventHandler('onClientRender', root, renderShop)
        addEventHandler('onClientKey', root, renderKey)
        setElementData(localPlayer, 'mjolnir.shop', itemsTable)
        setElementFrozen(localPlayer, true)
        showChat(false)
        showCursor(true)
    else
        shopVisible = false
        removeEventHandler('onClientRender', root, renderShop)
        removeEventHandler('onClientKey', root, renderKey)
        setElementFrozen(localPlayer, false)
        setElementData(localPlayer, 'mjolnir.shop', false)
        setElementData(localPlayer, "shopType", false, true)
        showChat(true)
        showCursor(false)
    end
end

function renderShop()

    dxDrawRectangle(0, 0, screenX, screenY, tocolor(35, 35, 35, 250))
    dxDrawText(itemsTable.name, 150, 70, 0, 0, tocolor(255, 255, 255, 210), 1, fonts.sfboldBig)
    dxDrawText('', 100, 40, 0, 0, tocolor(255, 255, 255, 10), 1, fonts.lightAweBig)

    if isInBox(screenX - 75, 40, 35, 35) then
        dxDrawText('', screenX - 75, 40, 0, 0, tocolor(255, 255, 255, 55), 1, fonts.lightAwe2)
        if getKeyState('mouse1') and getTickCount() > lastClick then
            toggleShop()
            lastClick = getTickCount() + 300
        end
    else
        dxDrawText('', screenX - 75, 40, 0, 0, tocolor(255, 255, 255, 125), 1, fonts.lightAwe2)
    end

    for row = 1 + scrollPosition, math.min(numRows, visibleItems + scrollPosition) do
        for col = 1, 3 do
            local index = (row - 1) * 3 + col
            if index > #itemsTable.items then
                break
            end

            local xPos = x + (itemWidth + horizontalGap) * (col - 1)
            local yPos = y + (itemHeight + verticalGap) * (row - 1 - scrollPosition)

            roundedRectangle('item', xPos, yPos, itemWidth, itemHeight, tocolor(200, 200, 200, 5), 5, false)
            roundedRectangle('item-line', xPos, yPos, itemWidth, itemHeight, tocolor(150, 150, 150, 80), 5, true)
            dxDrawText(itemsTable.items[index].name, xPos + 20, yPos - 40, xPos + (itemWidth / 2) - 10, yPos + itemHeight, tocolor(255, 255, 255, 255), 1, fonts.sfbold13, 'left', 'center', false, true)
            dxDrawImage(xPos + 155, yPos + 25, 75, 75, getItemImg(itemsTable.items[index].itemid, itemsTable.items[index].valueid), 0,0,0, tocolor(255, 255, 255, 255))

            if isInBox(xPos + 15, yPos + 80, 70, 40) then
                roundedRectangle('button', xPos + 15, yPos + 80, 70, 40, tocolor(73, 171, 99, 255), 8)
                roundedRectangle('button-line', xPos + 15, yPos + 80, 70, 40, tocolor(73, 171, 99, 100), 8, true)
                if getKeyState('mouse1') and getTickCount() > lastClick then
                    local state = false
                    for i, value in ipairs(basket) do
                        if tonumber(value.itemid) == tonumber(itemsTable.items[index].itemid) and tonumber(value.valueid) == tonumber(itemsTable.items[index].valueid) then
                            value.count = value.count + 1
                            state = true
                        end
                    end
                    if not state then
                        basket_default_item_count = 1
                        if itemsTable.items[index].count then
                            basket_default_item_count = itemsTable.items[index].count
                        end
                        table.insert(basket, {itemid=itemsTable.items[index].itemid, name=itemsTable.items[index].name, count=basket_default_item_count, price=itemsTable.items[index].money, value=itemsTable.items[index].valueid})
                    end
                    lastClick = getTickCount() + 300
                end
            else
                roundedRectangle('button', xPos + 15, yPos + 80, 70, 40, tocolor(73, 171, 99, 100), 8)
                roundedRectangle('button-line', xPos + 15, yPos + 80, 70, 40, tocolor(73, 171, 99, 255), 8, true)
            end
            dxDrawText(formatMoney(itemsTable.items[index].money)..'₺', xPos + 15, yPos + 80, (xPos + 15) + 70, (yPos + 80) + 40, tocolor(38, 235, 90, 255), 1, fonts.roboto, 'center', 'center')
        end
    end

    local basketX = 65
    local basketY = y + 95
    local basketW, basketH = 300, 45
    local totalPrice = 0

    --basket

    dxDrawText('', basketX, basketY, 0, 0, tocolor(255, 255, 255, 150), 1, fonts.lightAwe2)
    dxDrawText('Sepetin', basketX + 60, basketY + 10, 0, 0, tocolor(255, 255, 255, 150), 1, fonts.sfbold)
    
    basketY = basketY + 60  -- Yeni başlangıç y değeri
    for index, value in ipairs(basket) do
        local price = value.count*value.price 
        if isInBox(basketX, basketY, basketW, basketH) then
            roundedRectangle('basket', basketX, basketY, basketW, basketH, tocolor(200, 200, 200, 10), 5, false)
            roundedRectangle('basket-line', basketX, basketY, basketW, basketH, tocolor(150, 150, 150, 50), 5, true)
            dxDrawText(value.name.. ' x '..value.count, basketX, basketY, basketX + basketW, basketY + basketH, tocolor(255, 255, 255), 1, fonts.roboto, 'center', 'center', false, true)
            
            if isInBox(basketX + 15, basketY + 10, 25, 25) then
                roundedRectangle('button--', basketX + 15, basketY + 10, 25, 25, tocolor(176, 77, 77, 255), 5)
                roundedRectangle('button-line--', basketX + 15, basketY + 10, 25, 25, tocolor(220, 77, 77, 255), 5, true)
                dxDrawText('-', basketX + 24.5, basketY + 14, (basketX + 15) + 25, (basketY + 10) + 25, tocolor(255, 53, 53, 255), 1, fonts.sfbold9)
                if getKeyState('mouse1') and getTickCount() > lastClick then
                    if value.count > 1 then
                        value.count = value.count - 1
                    else
                        table.remove(basket, index)
                    end
                    lastClick = getTickCount() + 300
                end
            else
                roundedRectangle('button--', basketX + 15, basketY + 10, 25, 25, tocolor(176, 77, 77, 100), 5)
                roundedRectangle('button-line--', basketX + 15, basketY + 10, 25, 25, tocolor(176, 77, 77, 255), 5, true)
                dxDrawText('-', basketX + 24.5, basketY + 14, (basketX + 15) + 25, (basketY + 10) + 25, tocolor(255, 53, 53, 255), 1, fonts.sfbold9)
            end
            if isInBox(basketX + 15 + 245, basketY + 10, 25, 25) then
                roundedRectangle('button-+', basketX + 15 + 245, basketY + 10, 25, 25, tocolor(73, 171, 99, 255), 5)
                roundedRectangle('button-line-+', basketX + 15 + 245, basketY + 10, 25, 25, tocolor(73, 171, 99, 100), 5, true)
                if getKeyState('mouse1') and getTickCount() > lastClick then
                    value.count = value.count + 1
                    lastClick = getTickCount() + 300
                end
            else
                roundedRectangle('button-+', basketX + 15 + 245, basketY + 10, 25, 25, tocolor(73, 171, 99, 100), 5)
                roundedRectangle('button-line-+', basketX + 15 + 245, basketY + 10, 25, 25, tocolor(73, 171, 99, 255), 5, true)
            end
            dxDrawText('+', basketX + 23.5 + 245, basketY + 14, (basketX + 15) + 25, (basketY + 10) + 25, tocolor(38, 235, 90, 255), 1, fonts.sfbold9)
        else
            roundedRectangle('basket', basketX, basketY, basketW, basketH, tocolor(200, 200, 200, 5), 5, false)
            roundedRectangle('basket-line', basketX, basketY, basketW, basketH, tocolor(150, 150, 150, 30), 5, true)
            dxDrawText(value.name, basketX + 20, basketY, basketX + basketW, basketY + basketH, tocolor(255, 255, 255), 1, fonts.roboto, 'left', 'center', false, true)
            dxDrawText(value.count..'x - '..formatMoney(price)..'₺', basketX - 20, basketY, basketX + basketW - 10, basketY + basketH, tocolor(255, 255, 255), 1, fonts.roboto, 'right', 'center', false, true)
        end
        totalPrice = totalPrice + price
        basketY = basketY + basketH + 5 
    end

    if #basket > 0 then
        local basketY = basketY + 35
        dxDrawRectangle(basketX + 50, basketY, basketW - 100, 1, tocolor(255, 255, 255, 20))
        dxDrawText('TOPLAM', basketX + 50, basketY - 25, basketW, basketH, tocolor(255, 255, 255), 1, fonts.roboto)
        dxDrawText(formatMoney(totalPrice)..'₺', basketX + 50, basketY - 25, (basketX + 50) + basketW - 100, 1, tocolor(255, 255, 255), 1, fonts.roboto, 'right')
        if isInBox(basketX + 50, basketY + 20, 100, 50) then
            roundedRectangle('button-b', basketX + 50, basketY + 20, 100, 50, tocolor(73, 171, 99, 90), 8)
            roundedRectangle('button-b-line', basketX + 50, basketY + 20, 100, 50, tocolor(73, 171, 99, 19), 8, true)
            if getKeyState('mouse1') and getTickCount() > lastClick then
                
				totalMoney = 0
				for _, value in ipairs(basket) do
					totalMoney = totalMoney + (value.price * value.count)
                end
				
				if exports.global:hasMoney(localPlayer, totalMoney) then
					for _, value in ipairs(basket) do
						triggerServerEvent(getResourceName(getThisResource()) .. 'shop.giveItem', localPlayer, localPlayer, value.itemid, value.value, value.count, value.price)					
					end
				else
					exports.infobox:addBox('error', 'Bu market listesini alabilmek için yeterri derecede paranız yok.')
				end
					
                basket = {}
                lastClick = getTickCount() + 300
            end
        else
            roundedRectangle('button-b', basketX + 50, basketY + 20, 100, 50, tocolor(73, 171, 99, 50), 8)
            roundedRectangle('button-b-line', basketX + 50, basketY + 20, 100, 50, tocolor(73, 171, 99, 255), 8, true)
        end
        dxDrawText('Sepeti onayla', basketX + 50, basketY + 20, (basketX + 50) + 100, (basketY + 20) + 50, tocolor(94, 255, 137), 1, fonts.roboto, 'center', 'center')
        
        if isInBox(basketX + 160, basketY + 20, 100, 50) then
            roundedRectangle('button-b-c', basketX + 160, basketY + 20, 100, 50, tocolor(200, 200, 200, 40), 8)
            roundedRectangle('button-b-line-c', basketX + 160, basketY + 20, 100, 50, tocolor(150, 150, 150, 5), 8, true)
            if getKeyState('mouse1') and getTickCount() > lastClick then
                basket = {}
                lastClick = getTickCount() + 300
            end
        else
            roundedRectangle('button-b-c', basketX + 160, basketY + 20, 100, 50, tocolor(200, 200, 200, 5), 8)
            roundedRectangle('button-b-line-c', basketX + 160, basketY + 20, 100, 50, tocolor(150, 150, 150, 40), 8, true)
        end
        dxDrawText('Sepeti boşalt', basketX + 160, basketY + 20, (basketX + 160) + 100, (basketY + 20) + 50, tocolor(255, 255, 255, 100), 1, fonts.roboto, 'center', 'center')
    else
        dxDrawText('Sepetiniz boş', basketX + 10, basketY + 20, basketW, basketH, tocolor(255, 255, 255), 1, fonts.medium13)
    end

end


function renderKey(key, state)
    if state and (key == 'mouse_wheel_up' or key == 'mouse_wheel_down') then
        if key == 'mouse_wheel_up' and scrollPosition > 0 then
            scrollPosition = scrollPosition - 1
        elseif key == 'mouse_wheel_down' and scrollPosition < maxScroll then
            scrollPosition = scrollPosition + 1
        end
    end
end

addEventHandler("onClientPedDamage", getRootElement(),
    function()
        cancelEvent()
    end
)

addEventHandler("onClientPlayerStealthKill", getRootElement(),
    function()
        if getElementType(source) == "ped" then
            cancelEvent()
        end
    end
)