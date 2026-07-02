function useItem(argumants)

    
    if getElementData(localPlayer, 'action') then
        alert('warning', 'Aktif bir işlem söz konusu, lütfen bekleyiniz.')
        return false
    end


    if argumants.itemid then
        item = g_items[argumants.itemid]
        if item then
            itemShowRight(item[1], argumants.itemid, 'Kullanıldı', argumants.itemvalue)
            -- if item.hunger or item.thirst then

            if argumants.itemid == 2 then
                openInventory()
                triggerEvent("phone:slidePhoneIn", localPlayer, argumants.itemvalue)
            elseif argumants.itemid == 6 then
                openInventory()
                 triggerEvent("r_radio:toggleUI", localPlayer)
            elseif argumants.itemid == 45 then
                openInventory()
                alert('info', 'Bu öğeyi kullanmak için bir oyuncuya sağ tıklayabilirsiniz.')
            elseif argumants.itemid == 61 then
                openInventory()
                alert('info', 'Araba envanterinize koyun ve değiştirmek için `P` tuşuna basın.')
            elseif argumants.itemid == 115 then
                triggerServerEvent('syncPlayerWeapons', localPlayer, localPlayer)
            else
                triggerServerEvent('useItem', localPlayer, localPlayer, argumants)
            end
        end
    end
end

function alert(type, text)
    exports.infobox:addBox(type, text)
end

local screen = {guiGetScreenSize()}
local w, h = 100, 125
local x, y = screen[1]-15, (screen[2]-h)-125
local fonts = {
    medium = exports.el_components:getFont('medium',10),
}

local itemShow_details = {}
function itemShowRight(name, item, subject, value)

    if item == 134 then return end

    itemShow_details.subject = subject
    itemShow_details.item = item
    itemShow_details.itemName = name
    itemShow_details.state = 'open'
    
    if item == 115 then
        itemShow_details.item = '-'..explode(':', value)[1]
    end

    w = 125
    local currentWidth = dxGetTextWidth(itemShow_details.itemName, 1 , fonts.medium) + 30

    if currentWidth > w then
        w = currentWidth
    end
    
    if isTimer(itemShow_details.timer) then killTimer(itemShow_details.timer) end
    itemShow_details.timer = setTimer(function()
        itemShow_details.state = 'close'
        itemShow_details.tick = getTickCount()
    end, 3000, 1)

    if not itemShow_details.render then 
        itemShow_details.render = true
        itemShow_details.tick = getTickCount()
        addEventHandler('onClientRender', root, renderItemShow)
    end
end
addEvent("item > use > show", true)
addEventHandler("item > use > show", root, itemShowRight)

function renderItemShow()
    if itemShow_details.render then
        local duration = ( getTickCount( ) - itemShow_details.tick ) / 500

        if itemShow_details.state == 'open' then
            x_anim = interpolateBetween( x + w, 0, 0, x - w, 0, 0, duration, 'InOutQuad' );
        elseif itemShow_details.state == 'close' then
            x_anim = interpolateBetween( x - w, 0, 0, x + w, 0, 0, duration, 'OutInQuad' );
            if duration >= 1 then
                if itemShow_details.render then 
                    itemShow_details.render = nil
                    removeEventHandler('onClientRender', root, renderItemShow)
                end
            end
        end

        roundedRectangle('itemShowWindow_#'..w, x_anim, y, w, h, tocolor(15,15,15,225), 15)
        dxDrawText(itemShow_details.subject, x_anim, y+5, x_anim+w, h, tocolor(200,200,200), 1, fonts.medium, 'center')

        local size = 75
        dxDrawImage(x_anim+(w-size)/2, y+(h-size)/2, size, size, "images/"..(itemShow_details.item)..".png", 0,0,0, tocolor(200,200,200))
        dxDrawText(itemShow_details.itemName, x_anim, y+h-24, x_anim+w, h, tocolor(200,200,200), 1, fonts.medium, 'center')
    end
end
