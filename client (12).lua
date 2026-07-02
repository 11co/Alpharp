function clearMemory() local oldGarbage = math.floor(collectgarbage("count")) collectgarbage() outputDebugString(string.lower(getResourceName(getThisResource())).." collected "..oldGarbage-math.floor(collectgarbage("count")).." of "..oldGarbage.."KB") end setTimer(clearMemory, 1800000, 0) addCommandHandler("lag", clearMemory)

local advertPed = createPed(198, 359.7666015625, 173.587890625, 1008.3893432617, 267)
setElementInterior(advertPed, 3)
setElementDimension(advertPed, 6)
setElementFrozen(advertPed, true)

local advert = {
    
    anim = {},
    
    history = {},

    selections = {
        {'', 'Kapat', 'close_window'},
        {'', 'Ticari', 'trading_window', 'Burada sadece araç, ev ve eşya satışı yapabilirsiniz.'},
        {'', 'Tanıtım', 'promation_window', 'Bu ekranda sadece birlik, işyeri ve benzeri tanıtımı yapılabilir.'},
        {'', 'Dark-Web', 'dark_window', 'Burada paylaştığınızda sadece yetkililer adınızı görebilir.'},
        {'', 'Geçmiş', 'history', 'Burada önceki tanıtımları ve ticari reklamları görebilirsiniz.'},
    },

    blockedAdverts = {
        "sik",
        "orospu",
        "babadolu",
        "roleplay",
        "inception",
        "ananı",
        "anneni",
        "bırak",
        "ibne",
        "Alern",
        "Pixel",
        "alpha",
        "Donate",
        "sunucu",
        "pala",
        "bug",
        "burak",
        "ip",
        "youtube",
        "discord",
        "admin",
        "rehber",
        "yetki",
        "bakiye",
        "yetkili",
    }
    
}

local function trimText(text)
    return tostring(text or ''):gsub('^%s*(.-)%s*$', '%1')
end

function clickPed(button, state, absX, absY, wx, wy, wz, element)
    if element and getElementType(element) == "ped" and state == "down" and element == advertPed then
        toggleAdvert()
    end
end
addEventHandler("onClientClick", getRootElement(), clickPed, true)

addCommandHandler('reklam',
    function(cmd)
        if (getElementData(localPlayer, 'vip') >= 1) then
            toggleAdvert()
        end
    end
)

function toggleAdvert()
    if not advert.toggle then
        advert.toggle = true
        advert.listWheel = 0
        triggerServerEvent('advert -> lastAdverts', localPlayer, localPlayer)
        advert.defaultText = 'Lütfen küfürlü içerik ve anlamsız şeyler paylaşmayınız.'
        advert.defaultVehicleText = 'Araç satıyor iseniz buraya araç idsini giriniz.'

        if not advert.advertBox then
            advert.advertBox = guiCreateEdit(-1000,-1000,0,0,advert.defaultText,false)
            guiEditSetMaxLength(advert.advertBox, 300)
            advert.vehicleBox = guiCreateEdit(-1000,-1000,0,0,advert.defaultVehicleText,false)
            guiEditSetMaxLength(advert.vehicleBox, 5)
            guiSetProperty(advert.vehicleBox, "ValidationString", "^[0-9]*$")
            advert.priceBox = guiCreateEdit(-1000,-1000,0,0,'Fiyat',false)
            guiEditSetMaxLength(advert.priceBox, 15)
            guiSetProperty(advert.priceBox, "ValidationString", "^[0-9]*$")
        else
            guiSetText(advert.advertBox, advert.defaultText)
            guiSetText(advert.vehicleBox, advert.defaultVehicleText)
            if advert.priceBox then
                guiSetText(advert.priceBox, 'Fiyat')
            else
                advert.priceBox = guiCreateEdit(-1000,-1000,0,0,'Fiyat',false)
                guiEditSetMaxLength(advert.priceBox, 15)
                guiSetProperty(advert.priceBox, "ValidationString", "^[0-9]*$")
            end
        end

        if not advert.titleBox then
            advert.titleBox = guiCreateEdit(-1000,-1000,0,0,'Lütfen reklam başlığınızı giriniz.',false)
            guiEditSetMaxLength(advert.titleBox, 34)
        else
            guiSetText(advert.titleBox, 'Lütfen reklam başlığınızı giriniz.')
        end

        advert.defaultTitleText = guiGetText(advert.titleBox)

        advert.state = 'select_category'
        advert.anim.state = 'open'
        advert.anim.tick = getTickCount()
        advert.click = getTickCount()
        addEventHandler('onClientRender', root, renderAdvert)
        addEventHandler('onClientKey', root, renderKey)
        showCursor(true)
        guiSetInputEnabled(true)
    else
        showCursor(false)
        guiSetInputEnabled(false)
        advert.anim.state = 'close'
        advert.anim.tick = getTickCount()
    end
end

addEvent('advert -> setlastAdverts', true)
addEventHandler('advert -> setlastAdverts', root,
    function(history)
        advert.history = history
    end
)

local screen = Vector2(guiGetScreenSize())

function renderAdvert()
    if advert.state == 'select_category' then

        local duration = ( getTickCount( ) - advert.anim.tick ) / 250
        if advert.anim.state == 'open' then
            alpha = interpolateBetween( 15, 0, 0, 240, 0, 0, duration, 'Linear' );
        elseif advert.anim.state == 'close' then
            alpha = interpolateBetween( 240, 0, 0, 15, 0, 0, duration, 'Linear' );
            if duration > 1 then
                advert.toggle = false
                removeEventHandler('onClientRender', root, renderAdvert)
                removeEventHandler('onClientKey', root, renderKey)
            end
        end

        w, h = 850, 200
		x, y = (screen.x-w)/2, (screen.y-h)/2	

        roundedRectangle('main_advert', x, y, w, h, tocolor(15, 15, 15, alpha), 35)

		for index, value in ipairs(advert.selections) do
            if isInBox(x-130+(index*160), y+23, 150, 150) then
                roundedRectangle('selections_select', x-130+(index*160), y+23, 150, 150, tocolor(35, 100, 150, alpha), 150)
                if getKeyState('mouse1') and advert.click+200 <= getTickCount() then
                    advert.click = getTickCount()
                    if value[3] == 'close_window' then
                        toggleAdvert()
                    else
                        advert.selection = index
                        advert.state = value[3]
                        advert.anim.state = 'open'
                        advert.anim.tick = getTickCount()
                    end
                end
            else
                roundedRectangle('selections', x-130+(index*160), y+23, 150, 150, tocolor(30, 30, 30, alpha), 150)
            end
            
            dxDrawText(value[1], x-111+(index*160), y+60, x+(index*160), _, tocolor(200,200,200,alpha), 1, fonts.FAL_ultra_big, 'center')
            dxDrawText(value[2], x-110+(index*160), y+115, x+(index*160), _, tocolor(200,200,200,alpha), 1, fonts.regular, 'center')
		end
		
    elseif advert.state == 'trading_window' or advert.state == 'promation_window' or advert.state == 'dark_window' then
        
        local duration = ( getTickCount( ) - advert.anim.tick ) / 250
        if advert.anim.state == 'open' then
            alpha = interpolateBetween( 15, 0, 0, 240, 0, 0, duration, 'Linear' );
        elseif advert.anim.state == 'close' then
            alpha = interpolateBetween( 240, 0, 0, 15, 0, 0, duration, 'Linear' );
            if duration > 1 then
                advert.toggle = false
                removeEventHandler('onClientRender', root, renderAdvert)
                removeEventHandler('onClientKey', root, renderKey)
            end
        end

        w, h = 550, 330
		x, y = (screen.x-w)/2, (screen.y-h)/2	

        roundedRectangle('advert_window', x, y, w, h, tocolor(15, 15, 15, alpha), 35)
        dxDrawText(advert.selections[advert.selection][1], x+25, y+30, 0, 0, tocolor(30, 100, 150, alpha), 1, fonts.FAL_big)
        dxDrawText(advert.selections[advert.selection][2], x+65, y+25, 0, 0, tocolor(30, 100, 150, alpha), 1, fonts.medium)
        dxDrawText(advert.selections[advert.selection][4], x+65, y+45, 0, 0, tocolor(150, 150, 150, alpha), 1, fonts.regular)

        if isInBox(x+w-55, y+30, 35, 35) then
            if getKeyState('mouse1') and advert.click+200 <= getTickCount() then
                advert.click = getTickCount()
                advert.state = 'select_category'
                advert.anim.state = 'open'
                advert.anim.tick = getTickCount()
            end
            dxDrawText('', x+w-45, y+30, 0, 0, tocolor(30, 100, 150, alpha), 1, fonts.FAL)
        else
            dxDrawText('', x+w-45, y+30, 0, 0, tocolor(200, 200, 200, alpha), 1, fonts.FAL)
        end

        if advert.state == 'trading_window' then
            if isInBox(x+25, y+80, w-50, h-300) then
                roundedRectangle('advert_title', x+25, y+80, w-50, h-300, tocolor(25, 25, 25, math.min(alpha, 255)), 0)
                roundedRectangle('advert_title_select', x+25, y+80, w-50,  h-300, tocolor(75,75,75, math.min(alpha, 230)), 0, true)
                if getKeyState('mouse1') and advert.click+200 <= getTickCount() then
                    advert.click = getTickCount()
                    guiBringToFront(advert.titleBox)
                    guiSetText(advert.titleBox, '')
                end
            else 
                roundedRectangle('advert_title', x+25, y+80, w-50, h-300, tocolor(25, 25, 25, math.min(alpha, 230)), 0)
            end

            local titleText = guiGetText(advert.titleBox)
            dxDrawText(titleText, x+30, y+80, x+25+w-50,   y+80+h-300, tocolor(125, 125, 125, alpha), 1, fonts.regular, 'left', 'center', false, true, true, false, false)    

            y  = y + 30
            if isInBox(x+25, y+85, w-50, h-180) then
                roundedRectangle('advert_editbox_select', x+25, y+85, w-50, h-180, tocolor(75,75,75, math.min(alpha, 230)), 0, true)
                roundedRectangle('advert_editbox', x+25, y+85, w-50, h-180, tocolor(25, 25, 25, math.min(alpha, 230)), 0)
                if getKeyState('mouse1') and advert.click+200 <= getTickCount() then
                    advert.click = getTickCount()
                    guiBringToFront(advert.advertBox)
                    guiSetText(advert.advertBox, '')
                end
            else
                roundedRectangle('advert_editbox', x+25, y+85, w-50, h-180, tocolor(25, 25, 25, math.min(alpha, 230)), 0)
            end

            local vehicleText = guiGetText(advert.vehicleBox)
            local priceText = guiGetText(advert.priceBox)
            local boxW = (w-55)/1.5
            local vehBoxX, vehBoxY = x+25, y+240
            local priceBoxX = vehBoxX + boxW + 5

            dxDrawText(vehicleText, vehBoxX+15, y+248, vehBoxX+boxW-15, 0, tocolor(125, 125, 125, alpha), 1, fonts.regular, 'left', 'top', false, true, true, false, false)

            if isInBox(vehBoxX, vehBoxY, boxW, 35) then
                roundedRectangle('advert_veh_box_select', vehBoxX, vehBoxY, boxW, 35, tocolor(75,75,75, math.min(alpha, 230)), 0, true)
                roundedRectangle('advert_veh_box', vehBoxX, vehBoxY, boxW, 35, tocolor(25, 25, 25, math.min(alpha, 230)), 0)
                if getKeyState('mouse1') and advert.click+200 <= getTickCount() then
                    advert.click = getTickCount()
                    guiBringToFront(advert.vehicleBox)
                    guiSetText(advert.vehicleBox, guiGetText(advert.vehicleBox) == advert.defaultVehicleText and '' or guiGetText(advert.vehicleBox))
                end
            else
                roundedRectangle('advert_veh_box', vehBoxX, vehBoxY, boxW, 35, tocolor(25, 25, 25, math.min(alpha, 230)), 0)
            end

            dxDrawText(priceText, priceBoxX+15, y+248, priceBoxX+boxW-15, 0, tocolor(125, 125, 125, alpha), 1, fonts.regular, 'left', 'top', false, true, true, false, false)
            if isInBox(priceBoxX, vehBoxY, boxW/2, 35) then
                roundedRectangle('advert_price_box_select', priceBoxX, vehBoxY, boxW/2, 35, tocolor(75,75,75, math.min(alpha, 230)), 0, true)
                roundedRectangle('advert_price_box', priceBoxX, vehBoxY, boxW/2, 35, tocolor(25, 25, 25, math.min(alpha, 230)), 0)
                if getKeyState('mouse1') and advert.click+200 <= getTickCount() then
                    advert.click = getTickCount()
                    guiBringToFront(advert.priceBox)
                    guiSetText(advert.priceBox, guiGetText(advert.priceBox) == 'Fiyat' and '' or guiGetText(advert.priceBox))
                end
            else
                roundedRectangle('advert_price_box', priceBoxX, vehBoxY, boxW/2, 35, tocolor(25, 25, 25, math.min(alpha, 230)), 0)
            end
        else
            if isInBox(x+25, y+85, w-50, h-130) then
                roundedRectangle('advert_editbox_select', x+25, y+85, w-50, h-140, tocolor(75,75,75, math.min(alpha, 230)), 0, true)
                roundedRectangle('advert_editbox', x+25, y+85, w-50, h-140, tocolor(25, 25, 25, math.min(alpha, 230)), 0)
                if getKeyState('mouse1') and advert.click+200 <= getTickCount() then
                    advert.click = getTickCount()
                    guiBringToFront(advert.advertBox)
                    guiSetText(advert.advertBox, '')
                end
            else
                roundedRectangle('advert_editbox', x+25, y+85, w-50, h-140, tocolor(25, 25, 25, math.min(alpha, 230)), 0)
            end
        end

        dxDrawText(advert.selections[advert.selection][1], x, y, x+w, y+h+30, tocolor(30, 100, 150, math.min(alpha, 25)), 1, fonts.FAL_ultra_big, 'center', 'center')

        
        local advertText = guiGetText(advert.advertBox)
        dxDrawText(advertText, x+45, y+105, x+w-50, 0, tocolor(125, 125, 125, alpha), 1, fonts.regular, 'left', 'top', false, true, true, false, false)    

        if isInBox(x+(w/2)-50, y+h-55, 100, 30) then
            dxDrawText('Reklamı Gönder', x, y+h-55, x+w, 30, tocolor(50, 50, 50, alpha), 1, fonts.regular, 'center')
            if getKeyState('mouse1') and advert.click+200 <= getTickCount() then
                advert.click = getTickCount()
                if advertText ~= advert.defaultText and advertText ~= '' and advertText ~= ' ' and #advertText > 10 then
                    local advertTitle = trimText(guiGetText(advert.titleBox))
                    if advert.state == 'trading_window' and (advertTitle == '' or advertTitle == advert.defaultTitleText) then
                        exports['infobox']:addBox('error', 'Reklam basligi girmelisiniz.')
                        return false
                    end

                    for index, value in ipairs(advert.blockedAdverts) do
                        if string.find(advertText, value) then
                            if value then
                                exports['infobox']:addBox('error', 'Verdiğin reklamda hatalı içeriklere rastlandı.')
                                return false
                            end
                            return
                        end
                    end
                    if advert.state == 'trading_window' then
                        triggerServerEvent('advert -> send', localPlayer, localPlayer, advert.state, advertText, guiGetText(advert.vehicleBox), advertTitle, guiGetText(advert.priceBox))
                    else
                        triggerServerEvent('advert -> send', localPlayer, localPlayer, advert.state, advertText, 0, advertTitle)
                    end
                    toggleAdvert()
                else
                    exports['infobox']:addBox('error', 'Lütfen reklam bölümünü detaylı bir hale getirin.')
                end
            end
        else
            dxDrawText('Reklamı Gönder', x, y+h-55, x+w, 30, tocolor(30, 100, 150, alpha), 1, fonts.regular, 'center')
        end
    elseif advert.state == 'history' then

        local duration = ( getTickCount( ) - advert.anim.tick ) / 250
        if advert.anim.state == 'open' then
            alpha = interpolateBetween( 15, 0, 0, 240, 0, 0, duration, 'Linear' );
        elseif advert.anim.state == 'close' then
            alpha = interpolateBetween( 240, 0, 0, 15, 0, 0, duration, 'Linear' );
        end

        w, h = 550, 600
		x, y = (screen.x-w)/2, (screen.y-h)/2	

        roundedRectangle('history_window', x, y, w, h, tocolor(15, 15, 15, alpha), 35)
        dxDrawText(advert.selections[advert.selection][1], x+25, y+30, 0, 0, tocolor(30, 100, 150, alpha), 1, fonts.FAL_big)
        dxDrawText(advert.selections[advert.selection][2], x+65, y+25, 0, 0, tocolor(30, 100, 150, alpha), 1, fonts.medium)
        dxDrawText(advert.selections[advert.selection][4], x+65, y+45, 0, 0, tocolor(150, 150, 150, alpha), 1, fonts.regular)

        
        dxDrawText('İçerik                                                                                       Reklam Veren', x+35, y+85, 0, 0, tocolor(150, 150, 150, alpha), 1, fonts.medium)
        dxDrawRectangle(x+15, y+120, w-30, 0.8, tocolor(150, 150, 150, alpha))

        local count = 0
		for index, value in ipairs(advert.history) do
			if index > advert.listWheel and count < 15 then
				count = count + 1
                selection = 0
                if value[2] == 'trading_window' then
                    selection = 2
                elseif value[2] == 'promation_window' then
                    selection = 3
                elseif value[2] == 'dark_window' then
                    selection = 4
                end
				dxDrawText(advert.selections[selection][1], x+25, y+105+(count*30), 35, 45, tocolor(150, 150, 150, alpha), 1, fonts.FAL)
				dxDrawText(value[3], x+55, y+106+(count*30), 35, 45, tocolor(150, 150, 150, alpha), 1, fonts.regular)
                dxDrawText(selection ~= 4 and value[4] or string.rep('*', #value[4]), x+w-75, y+106+(count*30), x+w-75, 45, tocolor(150, 150, 150, alpha), 1, fonts.regular, 'center')
            end
		end

		if #advert.history > 0 then
            createScrollBar(x+w-10, y+135, 3, h-170, #advert.history, 15, advert.listWheel, tocolor(75, 75, 75, alpha), tocolor(150, 150, 150, alpha))
        else
            dxDrawText('', x, y, x+w, y+h+55, tocolor(30, 100, 150, math.min(alpha, 25)), 1, fonts.FAL_ultra_big, 'center', 'center')
        end

        if isInBox(x+w-55, y+30, 35, 35) then
            if getKeyState('mouse1') and advert.click+200 <= getTickCount() then
                advert.click = getTickCount()
                advert.state = 'select_category'
                advert.anim.state = 'open'
                advert.anim.tick = getTickCount()
            end
            dxDrawText('', x+w-45, y+30, 0, 0, tocolor(30, 100, 150, alpha), 1, fonts.FAL)
        else
            dxDrawText('', x+w-45, y+30, 0, 0, tocolor(200, 200, 200, alpha), 1, fonts.FAL)
        end

    end
end

function renderKey(button,state)
    if button == 'mouse_wheel_down' or button == 'arrow_d' then
        if advert.listWheel + 15 < #advert.history then
            advert.listWheel = advert.listWheel + 1
        end	
    elseif button == 'mouse_wheel_up' or button == 'arrow_u' then
        if advert.listWheel >= 1 then
            advert.listWheel = advert.listWheel -1
        end
    end
end
