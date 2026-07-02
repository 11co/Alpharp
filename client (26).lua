function clearMemory() local oldGarbage = math.floor(collectgarbage("count")) collectgarbage() outputDebugString(string.lower(getResourceName(getThisResource())).." collected "..oldGarbage-math.floor(collectgarbage("count")).." of "..oldGarbage.."KB") end setTimer(clearMemory, 1800000, 0) addCommandHandler("lag", clearMemory)

local pay = {}
local pay_methods = {}
local added_cards = {}

local screen = Vector2(guiGetScreenSize())

function addPayBox(price, thenTrigger, argumants)
    if price and thenTrigger then
        if not pay.toggle then
            w, h = 510, 170
            x, y = 25, (screen.y-h)/2

            pay = {}
            pay_methods = {}
            added_cards = {}

            pay.price = tonumber(price)
            pay.trigger = thenTrigger
            pay.args = argumants

            pay.toggle = true
            pay.render = true
            pay.selected = 1
            pay.click = getTickCount()
            addEventHandler('onClientRender', root, renderPayBox)
            showChat(false)
            pay.anim_tick = getTickCount()
            pay.anim_type = 'open'
            -- table.insert(pay_methods, {
            --     type = 'cash',
            --     subject = 'Nakit',
            --     balance = formatMoney(getElementData(localPlayer, 'money') or 0),
            -- })

            table.insert(pay_methods, {
                type = 'bank',
                subject = 'Banka Kartı',
                balance = formatMoney(getElementData(localPlayer, 'bankmoney') or 0),
            })
            
            for index, item in ipairs(exports.al_item:getPlayerItems()) do
                if item.itemid == 746 then
                    if not added_cards[item.value] then
                        added_cards[item.value] = true
                        table.insert(pay_methods, {
                            type = item.value,
                            subject = 'Kredi Kartı ('..item.value..')',
                            balance = '? - ',
                        })

                        h = h + 50
                        y = (screen.y-h)/2

                    end
                end
            end
        end
    end
end
-- addEvent('addPayBox', true)
-- addEventHandler('addPayBox', root, addPayBox)


function renderPayBox()

    duration = ( getTickCount( ) - pay.anim_tick ) / 1000

    if pay.anim_type == 'open' then
        alpha = interpolateBetween( 0, 0, 0, 200, 0, 0, duration, 'Linear' )
    elseif pay.anim_type == 'close' then
        alpha = interpolateBetween( 200, 0, 0, 0, 0, 0, duration, 'Linear' )
        if duration > 1 then
            pay.toggle = false
            pay.render = false
            showChat(true)
            removeEventHandler('onClientRender', root, renderPayBox)
        end
    end

    lowAlpha = math.min(alpha,150)

    roundedRectangle('action_box', x, y, w, h, tocolor(25,25,25,alpha), 0, 'cross')

    dxDrawText(formatMoney(pay.price)..'₺', x+25, y+15, _, _, tocolor(175,136,217,alpha), 1, fonts.sansItalic)
    dxDrawText('Ödeme yönetimini seçtikten sonra sağdaki sepete tıkla!', x+25, y+55, _, _, tocolor(200,200,200,alpha), 1, fonts.regular_low)
    dxDrawRectangle(x, y+90, w, 0.8, tocolor(200,200,200,lowAlpha))

    
    if isInBox(x+w-50,y+40, 25, 25) then
        roundedRectangle('select_buy', x+w-60,y+30,40,40, tocolor(175,136,217,alpha), 15) 
        dxDrawText('', x+w-51,y+40, _, _, tocolor(0,0,0, alpha), 1, fonts.FAL)
        if getKeyState('mouse1') and pay.click+200 <= getTickCount() then
            pay.click = getTickCount()
            pay.anim_tick = getTickCount()
            pay.anim_type = 'close'

            if pay.trigger == 'tax -> pay' then
                triggerServerEvent('tax -> pay', localPlayer, localPlayer, pay.args[1], pay.args[2], pay.args[3], pay_methods[pay.selected].type)
            end

        end
    else
        roundedRectangle('select', x+w-60,y+30,40,40, tocolor(45,45,45,alpha), 15) 
        dxDrawText('', x+w-51,y+40, _, _, tocolor(175,136,217, alpha), 1, fonts.FAL)
    end

    local count = 0
    for index, value in ipairs(pay_methods) do
        if isInBox(x+25,y+110+(count*45),w-50,35) or pay.selected == index then

            if pay.selected == index then
                roundedRectangle('item_s', x+25,y+110+(count*45),w-50,35, tocolor(175,136,217,lowAlpha), 5) 
                dxDrawText(value.subject, x+35,y+115+(count*45),_,_, tocolor(0,0,0,alpha), 1, fonts.regular)
                dxDrawText(value.balance..'₺', x+w-35,y+116+(count*45),x+w-35,_, tocolor(0,0,0,alpha), 1, fonts.regular, 'right') 
            else
                if getKeyState('mouse1') and pay.click+200 <= getTickCount() then
                    pay.click = getTickCount()
                    pay.selected = index
                end
                roundedRectangle('item_s', x+25,y+110+(count*45),w-50,35, tocolor(175,136,217,alpha), 5) 
                dxDrawText(value.subject, x+35,y+115+(count*45),_,_, tocolor(0,0,0,alpha), 1, fonts.regular)
                dxDrawText(value.balance..'₺', x+w-35,y+116+(count*45),x+w-35,_, tocolor(0,0,0,alpha), 1, fonts.regular, 'right') 
            end
        else
            roundedRectangle('item', x+25,y+110+(count*45),w-50,35, tocolor(45,45,45,alpha), 5)
            dxDrawText(value.subject, x+35,y+115+(count*45),_,_, tocolor(200,200,200,alpha), 1, fonts.regular)
            dxDrawText(value.balance..'₺', x+w-35,y+116+(count*45),x+w-35,_, tocolor(200,200,200,alpha), 1, fonts.regular, 'right')
        end

        count = count + 1
    end

    local x = x - 50
    if isInBox(x+w-50,y+40, 25, 25) then
        roundedRectangle('select_buy', x+w-60,y+30,40,40, tocolor(175,136,217,alpha), 15) 
        dxDrawText('', x+w-46,y+40, _, _, tocolor(0,0,0, alpha), 1, fonts.FAL)
        if getKeyState('mouse1') and pay.click+200 <= getTickCount() then
            pay.click = getTickCount()
            pay.anim_tick = getTickCount()
            pay.anim_type = 'close'
        end
    else
        roundedRectangle('select', x+w-60,y+30,40,40, tocolor(45,45,45,alpha), 15) 
        dxDrawText('', x+w-46,y+40, _, _, tocolor(175,136,217, alpha), 1, fonts.FAL)
    end


end

-- addPayBox(1000, 'SA')