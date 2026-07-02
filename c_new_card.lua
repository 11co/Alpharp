function clearMemory() local oldGarbage = math.floor(collectgarbage("count")) collectgarbage() outputDebugString(string.lower(getResourceName(getThisResource())).." collected "..oldGarbage-math.floor(collectgarbage("count")).." of "..oldGarbage.."KB") end setTimer(clearMemory, 1800000, 0) addCommandHandler("lag", clearMemory)

local createCreditCardPed = createPed(163, 359.712890625, 173.560546875, 1008.3893432617, 271.70977783203)
setElementFrozen(createCreditCardPed, true)
setElementData(createCreditCardPed, 'name', 'bank -> card -> ped')
setElementInterior(createCreditCardPed, 3)
setElementDimension(createCreditCardPed, 7)
addEventHandler('onClientPedDamage', createCreditCardPed, cancelEvent)

local creditCardMenu = {
	state = 'none',
}

local screen = {guiGetScreenSize()}

function toggleCreditCardMenu()
	if creditCardMenu.state == 'none' then
        creditCardMenu.state = 'open'
		creditCardMenu.menu = 'select_menu'
        creditCardMenu.tick = getTickCount()
        creditCardMenu.lastClick = getTickCount() + 100
		creditCardMenu.currentRow, creditCardMenu.maxShowing = 0, 5
		triggerServerEvent('bank -> getCards', localPlayer, localPlayer)
        showCursor(true)
		addEventHandler('onClientRender', root, renderCreditCardMenu)
		setElementData(localPlayer, 'toggleHuds', true)
		setElementData(localPlayer, 'inTransactions', true)
	else
        creditCardMenu.state = 'close'
		creditCardMenu.tick = getTickCount()
	end
end

addEvent('bank -> setCards', true)
addEventHandler('bank -> setCards', root, 
    function(atmCardDatas)
        creditCardMenu.cards = atmCardDatas
        table.sort(creditCardMenu.cards, function(a,b)
            return a.card_money > b.card_money
        end)
    end
)

local bankMenuSelections = {
	{'', 'Para Çek', 'take_bank_money', true},
	{'', 'Kartlarım', 'get_cards'},
	{'', 'Yeni Kart', 'new_card'},
}

function renderCreditCardMenu()

	local duration = ( getTickCount( ) - creditCardMenu.tick ) / 200

	if creditCardMenu.state == 'open' then
		alpha = interpolateBetween( 15, 0, 0, 240, 0, 0, duration, 'Linear' );
	elseif creditCardMenu.state == 'close' then
		alpha = interpolateBetween( 240, 0, 0, 15, 0, 0, duration, 'Linear' );
		if duration >= 1 then
			removeEventHandler('onClientRender', root, renderCreditCardMenu)
			creditCardMenu.state = 'none'
			showCursor(false)
			setElementData(localPlayer, 'toggleHuds', false)
			setElementData(localPlayer, 'inTransactions', false)
		end
	end

	if creditCardMenu.menu == 'select_menu' then

		w, h = 750, 320
		x, y = (screen[1]-w)/2, (screen[2]-h)/2	

		roundedRectangle('bankMenuBackground', x, y, w, h, 15, tocolor(15,15,15,alpha))
		
        dxDrawText('Banka', x+15, y+15, _, _, tocolor(200,200,200,alpha), 1, fonts.roboto_big)
        dxDrawText('Aşağıdan hangi bölümde işlem yapacağınızı seçin.', x+15, y+55, _, _, tocolor(200,200,200,alpha), 1, fonts.regular)

		if isInBox(x+w-30, y+15, 25, 25) then
			dxDrawText('X', x+w-30, y+15, _, _, tocolor(150,50,50,alpha), 1, fonts.FAD)
			if getKeyState('mouse1') and creditCardMenu.lastClick+200 <= getTickCount() then
				creditCardMenu.lastClick = getTickCount()
				toggleCreditCardMenu()
			end
		else
			dxDrawText('X', x+w-30, y+15, _, _, tocolor(200,200,200,alpha), 1, fonts.FAD)
		end

		selectTypeBackground = bringBackTheSvgOrCreateNewOne('selectTypeBackground', 150, 150, 150, tocolor(255,255,255))

		local y = y - 15
		local counter = 0
		for index, value in ipairs(bankMenuSelections) do
			counter = counter + 1
			if isInBox(x-105+(counter*200), y+125, 150, 150) then
				dxDrawImage(x-105+(counter*200), y+125, 150, 150, selectTypeBackground, 0,0,0, tocolor(25,25,25,alpha))
				if getKeyState('mouse1') and creditCardMenu.lastClick+200 <= getTickCount() then
					creditCardMenu.lastClick = getTickCount()
					creditCardMenu.menu = value[3]
					creditCardMenu.tick = getTickCount()

					if value[4] then
						pin_editbox = guiCreateEdit(-1000,-1000,0,0,'',false)
						guiBringToFront(pin_editbox)
						guiSetInputEnabled(true)
						guiEditSetMaxLength(pin_editbox, 10)
						guiSetProperty(pin_editbox, "ValidationString", "^[0-9]*$")
					end

				end
			else
				dxDrawImage(x-105+(counter*200), y+125, 150, 150, selectTypeBackground, 0,0,0, tocolor(35,35,35,alpha))
			end

			dxDrawText(value[1], x-30+(counter*200), y+165, x-30+(counter*200), _, tocolor(200,200,200,alpha), 1, fonts.FAL_ultra_big, 'center')
			dxDrawText(value[2], x-29+(counter*200), y+210, x-29+(counter*200), _, tocolor(200,200,200,alpha), 1, fonts.regular, 'center')
		end
		
	elseif creditCardMenu.menu == 'take_bank_money' then

		w, h = 500, 180
        x, y = (screen[1]-w)/2, (screen[2]-h)/2

		local bankMoney = getElementData(localPlayer, 'bankmoney')

        roundedRectangle('selectionMenuBackground', x, y, w, h, 15, tocolor(15,15,15,math.min(alpha,180)))
        roundedRectangle('selectionMenuSubject', x, y, w, 90, 15, tocolor(15,15,15,alpha))

        if isInBox(x+w-30, y+15, 25, 25) then
            dxDrawText('X', x+w-30, y+15, _, _, tocolor(150,50,50,alpha), 1, fonts.FAD)
            if getKeyState('mouse1') and creditCardMenu.lastClick+200 <= getTickCount() then
                creditCardMenu.lastClick = getTickCount()
                destroyElement(pin_editbox)
                guiSetInputEnabled(false)
                creditCardMenu.menu = 'select_menu'
                creditCardMenu.tick = getTickCount()
            end
        else
            dxDrawText('X', x+w-30, y+15, _, _, tocolor(200,200,200,alpha), 1, fonts.FAD)
        end
        
        dxDrawText('Para Çek', x+15, y+15, _, _, tocolor(200,200,200,alpha), 1, fonts.roboto_big)
        dxDrawText('Banka hesabınızda toplam '..formatMoney(bankMoney)..'₺ mevcut.', x+15, y+55, _, _, tocolor(200,200,200,alpha), 1, fonts.regular)

        if isInBox(x+15, y+100, w-100, 65) then
            roundedRectangle('selectionMenuEditbox', x+15, y+100, w-30, 65, 15, tocolor(15,15,15,math.min(alpha,180)))
        else
            roundedRectangle('selectionMenuEditbox', x+15, y+100, w-30, 65, 15, tocolor(15,15,15,alpha))
        end

        if isElement(pin_editbox) then
            guiBringToFront(pin_editbox)
            local editbox_text = guiGetText(pin_editbox)
            dxDrawText(editbox_text == '' and 'Miktar' or formatMoney(editbox_text) .. '₺', x+35, y+118, _, _, tocolor(200,200,200,alpha), 1, fonts.regular_med)

            if isInBox(x+w-55, y+118, 25, 25) then
                dxDrawText('', x+w-55, y+118, _, _, tocolor(50,150,150,math.min(alpha,180)), 1, fonts.FAL_big)
                if getKeyState('mouse1') and creditCardMenu.lastClick+200 <= getTickCount() then
                    creditCardMenu.lastClick = getTickCount()
                    destroyElement(pin_editbox)
                    guiSetInputEnabled(false)
					triggerServerEvent('atm -> server', localPlayer, localPlayer, 'take_bank_money', false, editbox_text)
                    creditCardMenu.menu = 'select_menu'
                    creditCardMenu.tick = getTickCount()
                end
            else
                dxDrawText('', x+w-55, y+118, _, _, tocolor(200,200,200,alpha), 1, fonts.FAL_big)
            end
        end

	elseif creditCardMenu.menu == 'get_cards' then

		w, h = 500, math.min(95+(#creditCardMenu.cards*100), 90+(creditCardMenu.maxShowing*90))
        x, y = (screen[1]-w)/2, (screen[2]-h)/2

        roundedRectangle('creditCardMenuBackground'..h, x, y, w, h, 15, tocolor(15,15,15,math.min(alpha,180)))
        roundedRectangle('creditCardMenuSubject', x, y, w, 90, 15, tocolor(15,15,15,alpha))

		if isInBox(x+w-30, y+15, 25, 25) then
			dxDrawText('X', x+w-30, y+15, _, _, tocolor(150,50,50,alpha), 1, fonts.FAD)
			if getKeyState('mouse1') and creditCardMenu.lastClick+200 <= getTickCount() then
				creditCardMenu.lastClick = getTickCount()
				creditCardMenu.menu = 'select_menu'
				creditCardMenu.tick = getTickCount()
			end
		else
			dxDrawText('X', x+w-30, y+15, _, _, tocolor(200,200,200,alpha), 1, fonts.FAD)
		end

        dxDrawText('Kayıp Kart', x+15, y+15, _, _, tocolor(200,200,200,alpha), 1, fonts.roboto_big)
        dxDrawText('Aşağıdan kaybettiğiniz kartı tekrardan çıkartabilirsiniz.', x+15, y+55, _, _, tocolor(200,200,200,alpha), 1, fonts.regular)

        for index, value in ipairs(creditCardMenu.cards) do
            if isInBox(x+15, y+(index*95), w-30, 90) then
                roundedRectangle('atmCardsRows', x+15, y+(index*95), w-30, 90, 15, tocolor(50,150,150,math.min(alpha,100)))
				if getKeyState('mouse1') and creditCardMenu.lastClick+200 <= getTickCount() then
					creditCardMenu.lastClick = getTickCount()
					if exports.global:hasMoney(localPlayer, atmCardMoney) then
						triggerServerEvent('atm -> server', localPlayer, localPlayer, 'add_card', value.card_number, value.card_number)
					else
						exports.infobox:addBox('info', 'Üzerinizde '..exports.global:formatMoney(atmCardMoney)..'₺ para bulunmuyor.')
					end
				end
            else
                roundedRectangle('atmCardsRows', x+15, y+(index*95), w-30, 90, 15, tocolor(15,15,15,alpha))
            end

            dxDrawText(value.card_name, x+35, y+12+(index*95), _, _, tocolor(200,200,200,alpha), 1, fonts.medium)
            dxDrawText(value.card_number .. ' (PIN: '..value.card_pin..')', x+35, y+33+(index*95), _, _, tocolor(200,200,200,alpha), 1, fonts.regular)
            dxDrawText('İçerisinde '..formatMoney(value.card_money)..'₺ bulunuyor.', x+35, y+55+(index*95), _, _, tocolor(200,200,200,alpha), 1, fonts.regular)
            dxDrawText('', x+w-55, y+30+(index*95), _, _, tocolor(200,200,200,alpha), 1, fonts.FAL_big)
        end

	elseif creditCardMenu.menu == 'new_card' then

		w, h = 550, 310
		x, y = (screen[1]-w)/2, (screen[2]-h)/2	

		roundedRectangle('creditCardRequestMenuBackground', x, y, w, h, 15, tocolor(15,15,15,alpha))

		dxDrawText('Başvuru', x+15, y+15, _, _, tocolor(200,200,200,alpha), 1, fonts.roboto_big)

		if isInBox(x+w-30, y+15, 25, 25) then
			dxDrawText('X', x+w-30, y+15, _, _, tocolor(150,50,50,alpha), 1, fonts.FAD)
			if getKeyState('mouse1') and creditCardMenu.lastClick+200 <= getTickCount() then
				creditCardMenu.lastClick = getTickCount()
				creditCardMenu.menu = 'select_menu'
				creditCardMenu.tick = getTickCount()
			end
		else
			dxDrawText('X', x+w-30, y+15, _, _, tocolor(200,200,200,alpha), 1, fonts.FAD)
		end

		dxDrawText([[
			1.) Kart çıkartmak ücretlidir.
			2.) Öncelikle hesabınızın bir yükleme limiti yoktur.
			3.) Kartınız çalınırsa sorumluluğu bankamıza ait değildir.
			4.) Kartınız şifresini dilediğiniz gibi sistemimiz üzerinde değiştirebilirsiniz.
			5.) Asla bir banka personeli şifrenizi sormaz.
			6.) Lütfen kredi kartınızı arkadaşınıza veya başka birine vermeyin.
			7.) Kart şifrelerinizin kolayca bulunulması bankamıza ait bir sorun değildir.
			8.) İşlemleriniz 7/24 sistemimize kayıt edilmektedir.
			9.) Telefon üzerinden yaptığınız transferler ek olarak ücretlendirilmektedir.
			10.) Her işlemde işlem başına ücret kesilmektedir.
			]], x+15, y+55, _, _, tocolor(200,200,200,alpha), 1, fonts.regular)

		if isInBox(x+15, y+h-48, w-30, 35) then
			roundedRectangle('creditCardAcceptButtonBackground', x+15, y+h-48, w-30, 35, 15, tocolor(50,150,50,math.min(alpha,100)))
			if getKeyState('mouse1') and creditCardMenu.lastClick+200 <= getTickCount() then
				creditCardMenu.lastClick = getTickCount()
				if exports.global:hasMoney(localPlayer, atmCardMoney) then
					triggerServerEvent('atm -> newCreditCard', localPlayer, localPlayer)
				else
					exports.infobox:addBox('info', 'Üzerinizde '..exports.global:formatMoney(atmCardMoney)..'₺ para bulunmuyor.')
				end
			end
		else
			roundedRectangle('creditCardAcceptButtonBackground', x+15, y+h-48, w-30, 35, 15, tocolor(45,45,45,alpha))
		end

		dxDrawText('Başvuruyu Tamamla.', x, y+h-41, x+w, _, tocolor(200,200,200,alpha), 1, fonts.regular, 'center')
	end
end
