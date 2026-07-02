local screen = {guiGetScreenSize()}
local atmMenu = {
	state = 'none',

    menuDetails = {
        -- icon, name, trigger, selection_name, selection_limit, selection_text_guard, selection format.
        {'', 'Para Yatır', 'give_bank', 'Miktar', 10, true, '₺'},
        {'', 'Para Çek', 'take_bank', 'Miktar', 10, true, '₺'},
        {'', 'Kayıtlar', 'history'},
        {'', 'Şifre Değiştir', 'change_pin', 'yeni şifre girin.', 10, true},
        {'', 'Kart Adı Değiştir', 'change_name', 'Yeni kart adını girin.', 20, false},
        {'', 'Kartı Kapat', 'delete_Card', 'Kartı silmek için evet yazınız.', 4, false},
    },

    selection = {},
}

function toggleAtmMenu()
	if atmMenu.state == 'none' then
        atmMenu.state = 'open'
        atmMenu.menu = 'select_cards'
        atmMenu.tick = getTickCount()
        atmMenu.lastClick = getTickCount() + 100
        atmMenu.cards = {}
        atmMenu.currentRow, atmMenu.maxShowing = 0, 8
        triggerServerEvent('atm -> getCards', localPlayer, localPlayer)
        showCursor(false)
        setElementData(localPlayer, 'toggleHuds', true)
		setElementData(localPlayer, 'inTransactions', true)
        addEventHandler('onClientRender', root, renderAtmMenu)
        addEventHandler('onClientKey', root, onClientScroll)
	else
        atmMenu.state = 'close'
		atmMenu.tick = getTickCount()
	end
end

addEvent('atm -> setCards', true)
addEventHandler('atm -> setCards', root, 
    function(atmCardDatas, atmCardslogDatas)
        atmMenu.cards = atmCardDatas
        atmMenu.cardsLogs = atmCardslogDatas

        table.sort(atmMenu.cards, function(a,b)
            return a.card_money > b.card_money
        end)

        if #atmMenu.cards < 1 then
            atmMenu.state = 'close'
            atmMenu.tick = getTickCount()
            exports.infobox:addBox('info', 'Envanterinizde kredi kartı bulunamadığı için arayüz kapatıldı.')
        end
    end
)

function renderAtmMenu()

	local duration = ( getTickCount( ) - atmMenu.tick ) / 200

	if atmMenu.state == 'open' then
		alpha = interpolateBetween( 15, 0, 0, 240, 0, 0, duration, 'Linear' );
	elseif atmMenu.state == 'close' then
		alpha = interpolateBetween( 240, 0, 0, 15, 0, 0, duration, 'Linear' );
		if duration >= 1 then
            removeEventHandler('onClientRender', root, renderAtmMenu)
            removeEventHandler('onClientKey', root, onClientScroll)
            atmMenu.state = 'none'
            showCursor(false)
            setElementData(localPlayer, 'toggleHuds', false)
            setElementData(localPlayer, 'inTransactions', false)
		end
	end

    if atmMenu.menu == 'select_cards' then
        w, h = 500, math.min(95+(#atmMenu.cards*100), 90+(atmMenu.maxShowing*90))
        x, y = (screen[1]-w)/2, (screen[2]-h)/2

        roundedRectangle('atmMenuBackground'..h, x, y, w, h, 15, tocolor(15,15,15,math.min(alpha,180)))
        roundedRectangle('atmMenuSubject', x, y, w, 90, 15, tocolor(15,15,15,alpha))

        dxDrawText('Kartlarım', x+15, y+15, _, _, tocolor(200,200,200,alpha), 1, fonts.roboto_big)
        dxDrawText('Aşağıdan hangi kart üzerinde işlem yapacağınızı seçin.', x+15, y+55, _, _, tocolor(200,200,200,alpha), 1, fonts.regular)

        for index, value in ipairs(atmMenu.cards) do
            if isInBox(x+15, y+(index*95), w-30, 90) then
                roundedRectangle('atmCardsRows', x+15, y+(index*95), w-30, 90, 15, tocolor(50,150,150,math.min(alpha,100)))
                if getKeyState('mouse1') and atmMenu.lastClick+200 <= getTickCount() then
                    atmMenu.lastClick = getTickCount()
                    atmMenu.selected_card = index
                    atmMenu.menu = 'insert_pin'
                    atmMenu.tick = getTickCount()

                    pin_editbox = guiCreateEdit(-1000,-1000,0,0,'',false)
                    guiEditSetMaxLength(pin_editbox, 10)
                    guiSetProperty(pin_editbox, "ValidationString", "^[0-9]*$")
                    guiBringToFront(pin_editbox)
                    guiSetInputEnabled(true)
                end
            else
                roundedRectangle('atmCardsRows', x+15, y+(index*95), w-30, 90, 15, tocolor(15,15,15,alpha))
            end

            dxDrawText(value.card_name, x+35, y+12+(index*95), _, _, tocolor(200,200,200,alpha), 1, fonts.medium)
            dxDrawText(value.card_number, x+35, y+33+(index*95), _, _, tocolor(200,200,200,alpha), 1, fonts.regular)
            dxDrawText('İçerisinde '..formatMoney(value.card_money)..'₺ bulunuyor.', x+35, y+55+(index*95), _, _, tocolor(200,200,200,alpha), 1, fonts.regular)
            dxDrawText('', x+w-55, y+30+(index*95), _, _, tocolor(200,200,200,alpha), 1, fonts.FAL_big)
        end

        if isInBox(x+w-30, y+15, 25, 25) then
            dxDrawText('X', x+w-30, y+15, _, _, tocolor(150,50,50,alpha), 1, fonts.FAD)
            if getKeyState('mouse1') and atmMenu.lastClick+200 <= getTickCount() then
                atmMenu.lastClick = getTickCount()
                toggleAtmMenu()
            end
        else
            dxDrawText('X', x+w-30, y+15, _, _, tocolor(200,200,200,alpha), 1, fonts.FAD)
        end

    elseif atmMenu.menu == 'insert_pin' then

        w, h = 350, 90
        x, y = (screen[1]-w)/2, (screen[2]-h)/2

        roundedRectangle('atmPinMenuBackground', x, y, w, h, 15, tocolor(15,15,15,alpha))

        if isInBox(x+w-30, y+15, 25, 25) then
            dxDrawText('X', x+w-30, y+15, _, _, tocolor(150,50,50,alpha), 1, fonts.FAD)
            if getKeyState('mouse1') and atmMenu.lastClick+200 <= getTickCount() then
                atmMenu.lastClick = getTickCount()
                atmMenu.menu = 'select_cards'
                atmMenu.tick = getTickCount()
                destroyElement(pin_editbox)
                guiSetInputEnabled(false)
            end
        else
            dxDrawText('X', x+w-30, y+15, _, _, tocolor(200,200,200,alpha), 1, fonts.FAD)
        end

        if isElement(pin_editbox) then
            guiBringToFront(pin_editbox)
            local editbox_text = guiGetText(pin_editbox)
            dxDrawText(editbox_text == '' and atmMenu.cards[atmMenu.selected_card].card_name or string.rep('*', #editbox_text), x+15, y+15, _, _, tocolor(200,200,200,alpha), 1, fonts.roboto_big)
            dxDrawText('Lütfen kartınızın şifrenizi tuşlayın.', x+15, y+55, _, _, tocolor(200,200,200,alpha), 1, fonts.regular)

            if atmMenu.cards[atmMenu.selected_card].card_pin == tonumber(editbox_text) then
                destroyElement(pin_editbox)
                guiSetInputEnabled(false)
                atmMenu.menu = 'bank_menu'
                atmMenu.tick = getTickCount()
            end
        end

    elseif atmMenu.menu == 'bank_menu' then

        if atmMenu.cards[atmMenu.selected_card] then
            w, h = 500, 300
            x, y = (screen[1]-w)/2, (screen[2]-h)/2

            roundedRectangle('bankMenuBackground', x, y, w, h, 15, tocolor(15,15,15,math.min(alpha,180)))
            roundedRectangle('bankMenuSubject', x, y, w, 90, 15, tocolor(15,15,15,alpha))

            if isInBox(x+w-30, y+15, 25, 25) then
                dxDrawText('X', x+w-30, y+15, _, _, tocolor(150,50,50,alpha), 1, fonts.FAD)
                if getKeyState('mouse1') and atmMenu.lastClick+200 <= getTickCount() then
                    atmMenu.lastClick = getTickCount()
                    atmMenu.menu = 'select_cards'
                    atmMenu.tick = getTickCount()
                end
            else
                dxDrawText('X', x+w-30, y+15, _, _, tocolor(200,200,200,alpha), 1, fonts.FAD)
            end
            
            dxDrawText(atmMenu.cards[atmMenu.selected_card].card_name, x+15, y+15, _, _, tocolor(200,200,200,alpha), 1, fonts.roboto_big)
            dxDrawText('Kredi kartınızın toplam bakiyesi '..formatMoney(atmMenu.cards[atmMenu.selected_card].card_money)..'₺', x+15, y+55, _, _, tocolor(200,200,200,alpha), 1, fonts.regular)

            local counter = 0
            for index, value in ipairs(atmMenu.menuDetails) do
                counter = counter + 1

                if counter > 3 then
                    y = y + 95
                    counter = 1 
                end

                if isInBox(x-145+(counter*160), y+100, 150, 85) then 
                    roundedRectangle('bankMenuSubjects', x-145+(counter*160), y+100, 150, 85, 5, tocolor(50,150,150,math.min(alpha,100)))
                    if getKeyState('mouse1') and atmMenu.lastClick+200 <= getTickCount() then
                        atmMenu.lastClick = getTickCount()
                        atmMenu.menu = value[3]
                        if value[4] then
                            atmMenu.selection.name = value[2]
                            atmMenu.selection.editbox = value[4]
                            atmMenu.selection.format = value[3] ~= 'change_pin' and value[6] or false
                            atmMenu.selection.text_format = value[7]

                            if value[2] then
                                pin_editbox = guiCreateEdit(-1000,-1000,0,0,'',false)
                                guiBringToFront(pin_editbox)
                                guiSetInputEnabled(true)
                                guiEditSetMaxLength(pin_editbox, value[5])
                                if value[6] then
                                    guiSetProperty(pin_editbox, "ValidationString", "^[0-9]*$")
                                end
                            end
                        end
                        atmMenu.tick = getTickCount()
                    end
                else
                    roundedRectangle('bankMenuSubjects', x-145+(counter*160), y+100, 150, 85, 5, tocolor(15,15,15,alpha))
                end
                dxDrawText(value[1], x-145+(counter*160), y+115, x-145+(counter*160)+150, _, tocolor(200,200,200,alpha), 1, fonts.FAL_big, 'center')
                dxDrawText(value[2], x-145+(counter*160), y+155, x-145+(counter*160)+150, _, tocolor(200,200,200,alpha), 1, fonts.regular, 'center')
            end
        end
        
    elseif atmMenu.menu == 'history' then

        w, h = 1000, 450
        x, y = (screen[1]-w)/2, (screen[2]-h)/2

        roundedRectangle('historyMenuBackground', x, y, w, h, 15, tocolor(15,15,15,math.min(alpha,180)))
        roundedRectangle('historyMenuSubject', x, y, w, 90, 15, tocolor(15,15,15,alpha))

        if isInBox(x+w-30, y+15, 25, 25) then
            dxDrawText('X', x+w-30, y+15, _, _, tocolor(150,50,50,alpha), 1, fonts.FAD)
            if getKeyState('mouse1') and atmMenu.lastClick+200 <= getTickCount() then
                atmMenu.lastClick = getTickCount()
                atmMenu.menu = 'bank_menu'
                atmMenu.tick = getTickCount()
            end
        else
            dxDrawText('X', x+w-30, y+15, _, _, tocolor(200,200,200,alpha), 1, fonts.FAD)
        end
        
        dxDrawText('Hesap Geçmişi', x+15, y+15, _, _, tocolor(200,200,200,alpha), 1, fonts.roboto_big)
        dxDrawText('Kredi kartınızda olup bitenleri merak edenleri için.', x+15, y+55, _, _, tocolor(200,200,200,alpha), 1, fonts.regular)

        roundedRectangle('bankMenuHistoryBackground', x+15, y+100, w-30, 325, 15, tocolor(15,15,15,alpha))

        counter = 0
        atmMenu.allCounter = 0

        for index, value in ipairs(atmMenu.cardsLogs) do 
            atmMenu.allCounter = atmMenu.allCounter + 1
            if index > atmMenu.currentRow and counter < atmMenu.maxShowing then
                counter = counter + 1
                dxDrawRectangle(x+15, y+105+(counter*35), w-30, 1, tocolor(200,200,200,math.min(alpha,25)))
                dxDrawText(value.type, x+60, y+113+(counter*35), x+60, _, tocolor(200,200,200,alpha), 1, fonts.regular, 'center')
                dxDrawText(value.description, x+133, y+113+(counter*35), _, _, tocolor(200,200,200,alpha), 1, fonts.regular)
                dxDrawText(value.date, x, y+113+(counter*35), x+w-35, _, tocolor(200,200,200,alpha), 1, fonts.regular, 'right')
            end
        end

        if counter == 0 then
            dxDrawText('', x, y, x+w, y+h, tocolor(85,85,85,alpha), 1, fonts.FAL_ultra_big2, 'center', 'center')
            dxDrawText('Burada hiç geçmiş işleme rastlayamadık.', x, y+150, x+w, y+h, tocolor(85,85,85,alpha), 1, fonts.regular, 'center', 'center')
        else
            dxDrawText('İşlem               Detaylı İçerik                                                                                                                                                                   İşlem Tarihi', x+35, y+110, _, _, tocolor(200,200,200,alpha), 1, fonts.medium)
            createScrollBar(x + w - 12, y + 130, 2, 290, atmMenu.allCounter, atmMenu.maxShowing, atmMenu.currentRow, tocolor(76,76,76,alpha), tocolor(150,150,150,alpha))
        end

    else

        w, h = 500, 180
        x, y = (screen[1]-w)/2, (screen[2]-h)/2

        roundedRectangle('selectionMenuBackground', x, y, w, h, 15, tocolor(15,15,15,math.min(alpha,180)))
        roundedRectangle('selectionMenuSubject', x, y, w, 90, 15, tocolor(15,15,15,alpha))

        if isInBox(x+w-30, y+15, 25, 25) then
            dxDrawText('X', x+w-30, y+15, _, _, tocolor(150,50,50,alpha), 1, fonts.FAD)
            if getKeyState('mouse1') and atmMenu.lastClick+200 <= getTickCount() then
                atmMenu.lastClick = getTickCount()
                destroyElement(pin_editbox)
                guiSetInputEnabled(false)
                atmMenu.menu = 'bank_menu'
                atmMenu.tick = getTickCount()
            end
        else
            dxDrawText('X', x+w-30, y+15, _, _, tocolor(200,200,200,alpha), 1, fonts.FAD)
        end
        
        dxDrawText(atmMenu.selection.name, x+15, y+15, _, _, tocolor(200,200,200,alpha), 1, fonts.roboto_big)
        dxDrawText('Kredi kartınızın toplam bakiyesi '..formatMoney(atmMenu.cards[atmMenu.selected_card].card_money)..'₺', x+15, y+55, _, _, tocolor(200,200,200,alpha), 1, fonts.regular)

        if isInBox(x+15, y+100, w-100, 65) then
            roundedRectangle('selectionMenuEditbox', x+15, y+100, w-30, 65, 15, tocolor(15,15,15,math.min(alpha,180)))
        else
            roundedRectangle('selectionMenuEditbox', x+15, y+100, w-30, 65, 15, tocolor(15,15,15,alpha))
        end

        if isElement(pin_editbox) then
            guiBringToFront(pin_editbox)
            local editbox_text = guiGetText(pin_editbox)
            dxDrawText(editbox_text == '' and atmMenu.selection.editbox or atmMenu.selection.format and formatMoney(editbox_text) .. atmMenu.selection.text_format or editbox_text, x+35, y+118, _, _, tocolor(200,200,200,alpha), 1, fonts.regular_med)

            if isInBox(x+w-55, y+118, 25, 25) then
                dxDrawText('', x+w-55, y+118, _, _, tocolor(50,150,150,math.min(alpha,180)), 1, fonts.FAL_big)
                if getKeyState('mouse1') and atmMenu.lastClick+200 <= getTickCount() then
                    atmMenu.lastClick = getTickCount()
                    destroyElement(pin_editbox)
                    guiSetInputEnabled(false)
                    triggerServerEvent('atm -> server', localPlayer, localPlayer, atmMenu.menu, atmMenu.cards[atmMenu.selected_card].card_number, editbox_text)
                    atmMenu.menu = 'bank_menu'
                    atmMenu.tick = getTickCount()
                end
            else
                dxDrawText('', x+w-55, y+118, _, _, tocolor(200,200,200,alpha), 1, fonts.FAL_big)
            end
        end

    end
end

function onClientScroll(button,state)
    if button == 'mouse_wheel_down' or button == 'arrow_d' or button == 'mouse_wheel_up' or button == 'arrow_u' then
        if button == 'mouse_wheel_down' or button == 'arrow_d' then
            if (atmMenu.currentRow + atmMenu.maxShowing) < atmMenu.allCounter then
                atmMenu.currentRow = atmMenu.currentRow +1
            end	
        elseif button == 'mouse_wheel_up' or button == 'arrow_u' then
            if atmMenu.currentRow >= 1 then
                atmMenu.currentRow = atmMenu.currentRow -1
            end
        end
    end
end
