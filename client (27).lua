local screenX, screenY = guiGetScreenSize()
local thePed = createPed(240, 359.9658203125, 173.6044921875, 1008.3893432617, 270)
setElementData(thePed, 'name', 'Vergi Dairesi')
setElementDimension(thePed, 536)
setElementInterior(thePed, 3)
setElementFrozen(thePed, true)
-- setPedAnimation(thePed, 'FOOD', 'FF_Sit_Look', -1, true, false, false)
addEventHandler('onClientPedDamage', thePed, cancelEvent)

local taxPayMenu = {
	menu = 'none',
	lastClick = 0,
}

local payConfirmWindow = {
	lastClick = 0,
}

function renderTaxPayMenu()

	if taxPayMenu.menu == 'vehicle' or taxPayMenu.menu == 'interior' then

		local duration = ( getTickCount( ) - taxPayMenu.tick ) / 200

		if taxPayMenu.state == 'open' then
			alpha = interpolateBetween( 15, 0, 0, 240, 0, 0, duration, 'Linear' );
		elseif taxPayMenu.state == 'close' then
			alpha = interpolateBetween( 240, 0, 0, 15, 0, 0, duration, 'Linear' );
			if duration >= 1 then
				taxPayMenu.menu = 'none'
				removeEventHandler('onClientRender', root, renderTaxPayMenu)
				removeEventHandler('onClientKey', root, renderScrollMenu)
			end
		end

		roundedRectangle('payWindow'..#taxPayMenu.taxElements, x, y, w, h, 15, tocolor(15,15,15,alpha))

		if isInBox(x+87, y+15, 75, 25) then
			if getKeyState('mouse1') and taxPayMenu.lastClick+200 <= getTickCount() then
				taxPayMenu.lastClick = getTickCount()
				taxPayMenu.menu = 'vehicle'
				setGridlist(taxPayMenu.menu)
			end
		elseif isInBox(x+15, y+15, 75, 25) then
			if getKeyState('mouse1') and taxPayMenu.lastClick+200 <= getTickCount() then
				taxPayMenu.lastClick = getTickCount()
				taxPayMenu.menu = 'interior'
				setGridlist(taxPayMenu.menu)
			end
		end

		if taxPayMenu.menu == 'vehicle' then
			dxDrawText('Araçlar', x+105, y+15, _, _, tocolor(35,100,150,alpha), 1, fonts.medium)
			dxDrawText('Mülkler', x+15, y+15, _, _, tocolor(200,200,200,alpha), 1, fonts.medium)
		else
			dxDrawText('Araçlar', x+105, y+15, _, _, tocolor(200,200,200,alpha), 1, fonts.medium)
			dxDrawText('Mülkler', x+15, y+15, _, _, tocolor(35,100,150,alpha), 1, fonts.medium)
		end

		dxDrawText('-', x+90, y+15, _, _, tocolor(200,200,200,alpha), 1, fonts.medium)

		dxDrawText('Mülk vergisi için mülklere Araç vergisi için araçlar yazısına tıklayınız.', x+15, y+45, _, _, tocolor(200,200,200,alpha), 1, fonts.regular)

		roundedRectangle('payTaxElements', x+15, y+75, w-30, h-90, 5, tocolor(35,35,35,alpha))
		roundedRectangle('payTaxElementsSubject', x+15, y+75, w-30, 40, 5, tocolor(25,25,25,alpha))

		dxDrawText('   Vergi Bölümü                                                                         Vergi', x+18, y+85, _, _, tocolor(150,150,150,alpha), 1, fonts.medium_med)

		local counter = 0
		for index, taxElement in ipairs(taxPayMenu.taxElements) do 
			if index > taxPayMenu.currentRow and counter < taxPayMenu.maxShowing then
				counter = counter + 1
				dxDrawRectangle(x+15, y+80+(counter*35), w-30, 0.5, tocolor(200,200,200,math.min(alpha,100)))
				if isInBox(x+15, y+88+(counter*35), w-30, 35) then
					dxDrawText(taxElement.name..' (#'..taxElement.id..')', x+25, y+88+(counter*35), _, _, tocolor(35,100,150,alpha), 1, fonts.regular)
					dxDrawText(formatMoney(taxElement.price)..'₺', x, y+88+(counter*35), x+w-35, _, tocolor(35,100,150,alpha), 1, fonts.regular, 'right')
					if getKeyState('mouse1') and taxPayMenu.lastClick+200 <= getTickCount() then
						taxPayMenu.lastClick = getTickCount()
						if exports.global:hasMoney(localPlayer, taxElement.price) then
							taxPayMenu.tick = getTickCount()
							taxPayMenu.state = 'close'
							taxPayMenu.menu = 'confirm' 
							payConfirmWindow.tick = getTickCount()
							payConfirmWindow.state = 'open'

							payConfirmWindow.id = taxElement.id
							payConfirmWindow.type = taxElement.type
							payConfirmWindow.name = taxElement.name
							payConfirmWindow.taxPrice = taxElement.price

							w, h = 450, 125
							x, y = (screenX-w)/2, (screenY-h)/2
						else
							exports.infobox:addBox('info', 'Bu vergi borcunu ödeyecek kadar üstünüzde nakit bulunmuyor.')
						end
					end
				else
					dxDrawText(taxElement.name..' (#'..taxElement.id..')', x+25, y+88+(counter*35), _, _, tocolor(200,200,200,alpha), 1, fonts.regular)
					dxDrawText(formatMoney(taxElement.price)..'₺', x, y+88+(counter*35), x+w-35, _, tocolor(200,200,200,alpha), 1, fonts.regular, 'right')
				end
			end
		end

		createScrollBar(x + w - 10, y + 110, 2, h-130, #taxPayMenu.taxElements, taxPayMenu.maxShowing, taxPayMenu.currentRow, tocolor(76,76,76,alpha), tocolor(150,150,150,alpha))

		if isInBox(x+w-30, y+15, 25, 25) then
			dxDrawText('X', x+w-30, y+15, _, _, tocolor(150,50,50,alpha), 1, fonts.FAD)
			if getKeyState('mouse1') and taxPayMenu.lastClick+200 <= getTickCount() then
				taxPayMenu.lastClick = getTickCount()
				togglePayWindow()
			end
		else
			dxDrawText('X', x+w-30, y+15, _, _, tocolor(200,200,200,alpha), 1, fonts.FAD)
		end

	else
		
		local duration = ( getTickCount( ) - payConfirmWindow.tick ) / 200

		if payConfirmWindow.state == 'open' then
			alpha = interpolateBetween( 15, 0, 0, 240, 0, 0, duration, 'Linear' );
		elseif payConfirmWindow.state == 'close' then
			alpha = interpolateBetween( 240, 0, 0, 15, 0, 0, duration, 'Linear' );
			if duration >= 1 then
				payConfirmWindow.menu = 'none'
				taxPayMenu.tick = getTickCount()
				taxPayMenu.state = 'open'
				taxPayMenu.menu = 'vehicle'
				setGridlist(taxPayMenu.menu)
			end
		end
	
		roundedRectangle('payConfirmWindow', x, y, w, h, 15, tocolor(15,15,15,alpha))

		if isInBox(x+w-30, y+15, 25, 25) then
			dxDrawText('X', x+w-30, y+15, _, _, tocolor(150,50,50,alpha), 1, fonts.FAD)
			if getKeyState('mouse1') and taxPayMenu.lastClick+200 <= getTickCount() then
				taxPayMenu.lastClick = getTickCount()
				payConfirmWindow.tick = getTickCount()
				payConfirmWindow.state = 'close'
			end
		else
			dxDrawText('X', x+w-30, y+15, _, _, tocolor(200,200,200,alpha), 1, fonts.FAD)
		end

		dxDrawText(payConfirmWindow.name..' (#'..payConfirmWindow.id..')', x+15, y+15, _, _, tocolor(200,200,200,alpha), 1, fonts.medium)
		dxDrawText('Bu '..(payConfirmWindow.type == 'vehicle' and 'aracın' or 'mülkün')..' toplam '..formatMoney(payConfirmWindow.taxPrice)..'₺ borcunu ödeyeceksiniz.', x+15, y+46, _, _, tocolor(200,200,200,alpha), 1, fonts.regular)

		if isInBox(x+15, y+h-50, w-30, 35) then
			roundedRectangle('payConfirmButton', x+15, y+h-50, w-30, 35, 15, tocolor(35,100,150,alpha))
			dxDrawText('vergi borcunu öde.', x, y+h-43, x+w, _, tocolor(0,0,0,alpha), 1, fonts.regular, 'center')
			if getKeyState('mouse1') and taxPayMenu.lastClick+200 <= getTickCount() then
				taxPayMenu.lastClick = getTickCount()
				payConfirmWindow.tick = getTickCount()
				payConfirmWindow.state = 'close'
				triggerServerEvent('tax -> pay', localPlayer, localPlayer, payConfirmWindow.name, payConfirmWindow.type, payConfirmWindow.id)
			end
		else
			roundedRectangle('payConfirmButton', x+15, y+h-50, w-30, 35, 15, tocolor(35,35,35,alpha))
			dxDrawText('vergi borcunu öde.', x, y+h-43, x+w, _, tocolor(200,200,200,alpha), 1, fonts.regular, 'center')
		end

	end
end

function togglePayWindow()
	if taxPayMenu.menu == 'none' then
		taxPayMenu.tick = getTickCount()
		taxPayMenu.lastClick = getTickCount() + 100
		taxPayMenu.state = 'open'
		taxPayMenu.menu = 'vehicle'
		taxPayMenu.currentRow, taxPayMenu.maxShowing = 0, 15
		setGridlist(taxPayMenu.menu)

		addEventHandler('onClientRender', root, renderTaxPayMenu)
		addEventHandler('onClientKey', root, renderScrollMenu)
	else
		taxPayMenu.tick = getTickCount()
		taxPayMenu.state = 'close'
	end
end

function setGridlist(state)
	taxPayMenu.taxElements = {}
	local dbid = tonumber(getElementData(localPlayer, 'dbid') or 0)
	if state == 'vehicle' then
		local playerFaction = tonumber(getElementData(localPlayer, 'faction'))
        for i, v in ipairs(getElementsByType('vehicle')) do
            local faction = tonumber(getElementData(v, 'faction'))
            if isElement(v) and tonumber(getElementData(v, 'owner') or -1) == dbid or (playerFaction ~= -1) and (playerFaction == faction) then
                local taxPrice = tonumber(getElementData(v, 'tax')) or 0
				if taxPrice > 0 then
					model = getElementModel(v)
                    table.insert(taxPayMenu.taxElements, 
						{
							id = getElementData(v, 'dbid'),
							name = exports['al_description']:vehicleName(model) or getVehicleNameFromModel(model),
							price = taxPrice,
							type = 'vehicle',
						}
					)
                end
            end
        end
	elseif state == 'interior' then
		for key, v in ipairs(getElementsByType('pickup')) do
            if getElementData(v, 'wherePickup') == 'outside' and getElementData(v, 'owner') == dbid then
				local taxPrice = tonumber(getElementData(v, 'tax')) or 0
				if taxPrice > 0 then
					table.insert(taxPayMenu.taxElements, 
						{
							id = getElementData(v, 'dbid'),
							name = getElementData(v, 'name'),
							price = taxPrice,
							type = 'interior',
						}
					)
				end
            end
        end
	end
	
	w, h = 500, math.min(132+(#taxPayMenu.taxElements*35), 132+(taxPayMenu.maxShowing*35))
	x, y = (screenX-w)/2, (screenY-h)/2
end

function renderScrollMenu(button, state)
    if button == 'mouse_wheel_down' or button == 'arrow_d' or button == 'mouse_wheel_up' or button == 'arrow_u' then
        local selectedGridlist = taxPayMenu.taxElements
        if selectedGridlist then
            local allCounter = #selectedGridlist
            if button == 'mouse_wheel_down' or button == 'arrow_d' then
                if (taxPayMenu.currentRow + taxPayMenu.maxShowing) < allCounter then
                    taxPayMenu.currentRow = taxPayMenu.currentRow +1
                end	
            elseif button == 'mouse_wheel_up' or button == 'arrow_u' then
                if taxPayMenu.currentRow >= 1 then
                    taxPayMenu.currentRow = taxPayMenu.currentRow -1
                end
            end
        end
    end
end

function addMinute(thePlayer)
    if getElementData(thePlayer, 'loggedin') == 1 then
        setElementData(thePlayer, 'minuteplayed', (getElementData(thePlayer, 'minuteplayed') or 0)+1)
		setElementData(thePlayer, 'gameMinutePlayed', (getElementData(thePlayer, 'gameMinutePlayed') or 0)+1)

		if (exports.global:isPlayerAdmin(thePlayer) and (getElementData(thePlayer, 'adminduty') == 1)) or exports.global:isPlayerGameMaster(thePlayer) and getElementData(thePlayer, 'account:gmduty') then
			setElementData(thePlayer, 'adminMinuteActive', (getElementData(thePlayer, 'adminMinuteActive') or 0)+1)
			
			if getElementData(thePlayer, 'adminMinuteActive') > 59 then
				setElementData(thePlayer, 'adminMinuteActive', 0)
				setElementData(thePlayer, 'adminHoursActive', (getElementData(thePlayer, 'adminHoursActive') or 0)+1)
			end
		end

		if getElementData(thePlayer, 'gameMinutePlayed') > 59 then
			setElementData(thePlayer, 'gameMinutePlayed', 0)
			setElementData(thePlayer, 'gameHoursPlayed', (getElementData(thePlayer, 'gameHoursPlayed') or 0)+1)
			--triggerServerEvent('payHoursPlayer', thePlayer, thePlayer)
		end

        if getElementData(thePlayer, 'minuteplayed') > 59 then
			triggerServerEvent('paydayPlayer', thePlayer, thePlayer, md5(getElementData(thePlayer, 'minuteplayed')))
            setElementData(thePlayer, 'minuteplayed', 0)
            -- setElementData(thePlayer, 'hoursplayed', (getElementData(thePlayer, 'hoursplayed') or 0)+1)
        end



    end
end
setTimer(addMinute, 1000*60, 0, getLocalPlayer())
