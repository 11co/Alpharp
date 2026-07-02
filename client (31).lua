addEventHandler('onClientClick', root, 
    function(button, state, absoluteX, absoluteY, worldX, worldY, worldZ, clickedElement)
        if not getPedOccupiedVehicle(localPlayer) then
            local x, y, z = getElementPosition(localPlayer)
            if getDistanceBetweenPoints3D(worldX, worldY, worldZ, x, y, z) <= 5 then
                if state == 'down' then
                    if clickedElement then
                        if getElementData(clickedElement, 'privacy_carshop') then
                            toggleCarshopDetails(clickedElement)
                        end
                    end
                end
            end
        end
    end
)

skins = {
    23, 26, 27, 29, 30, 32, 34, 35,
}

local carshop_name = guiCreateEdit(-1000,-1000,0,0,'Aktif Gate',false)
guiEditSetMaxLength(carshop_name, 15)
local gate_password = guiCreateEdit(-1000,-1000,0,0,'Gate Şifresi',false)
guiEditSetMaxLength(gate_password, 15)

screen = Vector2(guiGetScreenSize())
local w, h = 450, 400
local x, y = (screen.x - w)/2, (screen.y - h)/2
local carshop = {}

function toggleCarshopDetails(ped)
    if not carshop.toggle then
        if ped then
            addEventHandler('onClientRender', root, renderCarshop)
            carshop.toggle = true
            carshop.click = 0
            carshop.ped = ped
            carshop.myID = getElementData(localPlayer, 'dbid')
            carshop.anim = {}
            carshop.anim.tick = getTickCount()
            carshop.anim.state = 'open'
            carshop.selected_skin = 1
            showCursor(true)
            guiSetInputEnabled(true)
            carshop.name = getElementData(ped, 'carshop_name') or ''

            carshop.retractable = tonumber(getElementData(ped, 'retractable'))
            if carshop.retractable - getRealTime().timestamp < 0 then
                setElementData(ped, 'owner', -1)
                setElementData(ped, 'carshop_name', 'BOS')
                triggerServerEvent('privacy_carshop -> save', localPlayer, localPlayer, getElementData(carshop.ped, 'dbid'), 'time_out')
            end
            
            if getElementData(ped, 'owner') == -1 then
                carshop.type = 'rentable'
                carshop.price = tonumber(getElementData(ped, 'price'))
            else
                carshop.type = 'info'
                carshop.id = tonumber(getElementData(ped, 'dbid'))
                carshop.owner = tonumber(getElementData(ped, 'owner'))
                carshop.owner_name = exports.cache:getCharacterName(carshop.owner):gsub('_',' ') or "Sahibi yok"
            end
            
        end
    else
        carshop.anim.tick = getTickCount()
        carshop.anim.state = 'close'
    end
end

function renderCarshop()
    local duration = ( getTickCount( ) - carshop.anim.tick ) / 500
    if carshop.anim.state == 'open' then
        alpha = interpolateBetween( 15, 0, 0, 240, 0, 0, duration, 'Linear' );
    elseif carshop.anim.state == 'close' then
        alpha = interpolateBetween( 240, 0, 0, 15, 0, 0, duration, 'Linear' );
        if duration > 1 then
            guiSetInputEnabled(false)
            showCursor(false)
            carshop.toggle = false
            removeEventHandler('onClientRender', root, renderCarshop)
        end
    end

    roundedRectangle('index', x, y, w, h, tocolor(15, 15, 15, alpha), 15)
    
    if carshop.type == 'rentable' then
        if isInBox(x+170, y+150, 150, 150) then
            dxDrawText('', x, y, x+w, y+h+70, tocolor(150, 30, 30, alpha), 1, fonts.FAL_ultra_big, 'center', 'center')
            if getKeyState('mouse1') and carshop.click+200 <= getTickCount() then
                carshop.click = getTickCount()
                toggleCarshopDetails()
            end
        else
            dxDrawText('', x, y, x+w, y+h+70, tocolor(30, 100, 150, alpha), 1, fonts.FAL_ultra_big, 'center', 'center')
        end

        dxDrawText('Kiralık Gate', x, y+30, x+w, _, tocolor(200, 200, 200, alpha), 1, fonts.medium_big, 'center')
        dxDrawText('bu gateyi kiralamanın ücreti '..carshop.price..'₺ oyun bakiyesidir.', x, y+63, x+w, _, tocolor(200, 200, 200, alpha), 1, fonts.regular, 'center')
        dxDrawText('gateyi kiraladığınızda 30 günlük kira hakkınız bulunacaktır.', x, y+90, x+w, _, tocolor(200, 200, 200, alpha), 1, fonts.regular, 'center')
        dxDrawText('Sınırsız satın almak için ticket açınız.', x, y+115, x+w, _, tocolor(200, 200, 200, alpha), 1, fonts.regular, 'center')
        dxDrawText('arayüzü kapatmak için mavi gate tıklayın.', x, y+140, x+w, _, tocolor(200, 200, 200, alpha), 1, fonts.regular, 'center')
        if isInBox(x+15, y+h-60, w-30, 40) then
            roundedRectangle('rent_carshop_l', x+15, y+h-60, w-30, 40, tocolor(30, 100, 150, alpha), 15)
            dxDrawText('gateyi kirala', x, y+h-50, x+w, _, tocolor(0, 0, 0, alpha), 1, fonts.regular, 'center')
            if getKeyState('mouse1') and carshop.click+200 <= getTickCount() then
                carshop.click = getTickCount()
                if getElementData(localPlayer, 'account:bakiye') >= carshop.price then
                    triggerServerEvent('privacy_carshop -> rent', localPlayer, localPlayer, getElementData(carshop.ped, 'dbid'), carshop.price)
                    toggleCarshopDetails()
                else
                    exports.infobox:addBox('error', 'Bu alanı almak için yeterli derecede OOC bakiyeniz mevcut değil.')
                end
            end
        else
            roundedRectangle('rent_carshop', x+15, y+h-60, w-30, 40, tocolor(35, 35, 35, alpha), 15)
            dxDrawText('gateyi kirala', x, y+h-50, x+w, _, tocolor(200, 200, 200, alpha), 1, fonts.regular, 'center')
        end
    elseif carshop.type == 'info' then
        dxDrawText(carshop.name..' (#'..carshop.id..')', x, y+30, x+w, _, tocolor(200, 200, 200, alpha), 1, fonts.medium_big, 'center')
        dxDrawText('bu gate, '..carshop.owner_name..' adlı kişiye ait.', x, y+63, x+w, _, tocolor(200, 200, 200, alpha), 1, fonts.regular, 'center')
        dxDrawText(''..secondsToTimeDesc(carshop.retractable - getRealTime().timestamp) , x, y+90, x+w, _, tocolor(200, 200, 200, alpha), 1, fonts.medium, 'center')
        dxDrawText('', x, y, x+w, y+h+30, tocolor(30, 100, 150, alpha), 1, fonts.FAL_ultra_big, 'center', 'center')
        if isInBox(x+15, y+h-60, w-30, 40) then
            roundedRectangle('rent_carshop_l', x+15, y+h-60, w-30, 40, tocolor(30, 100, 150, alpha), 15)
            dxDrawText('arayüzü kapat', x, y+h-50, x+w, _, tocolor(0, 0, 0, alpha), 1, fonts.regular, 'center')
            if getKeyState('mouse1') and carshop.click+200 <= getTickCount() then
                carshop.click = getTickCount()
                toggleCarshopDetails()
            end
        else
            roundedRectangle('rent_carshop', x+15, y+h-60, w-30, 40, tocolor(35, 35, 35, alpha), 15)
            dxDrawText('arayüzü kapat', x, y+h-50, x+w, _, tocolor(200, 200, 200, alpha), 1, fonts.regular, 'center')
        end


        if carshop.owner == carshop.myID then
            if isInBox(x+w-45, y+30, 25, 25) then
                dxDrawText('', x+w-45, y+30, _, _, tocolor(150, 30, 30, alpha), 1, fonts.FAL)
                if getKeyState('mouse1') and carshop.click+200 <= getTickCount() then
                    carshop.click = getTickCount()
                    carshop.type = 'settings'
                    guiSetText(carshop_name, carshop.name)
                end
            else
                dxDrawText('', x+w-45, y+30, _, _, tocolor(150, 150, 150, alpha), 1, fonts.FAL)
            end
        end
    elseif carshop.type == 'settings' then
        if isInBox(x+w-45, y+30, 25, 25) then
            dxDrawText('', x+w-45, y+30, _, _, tocolor(150, 30, 30, alpha), 1, fonts.FAL)
            if getKeyState('mouse1') and carshop.click+200 <= getTickCount() then
                carshop.click = getTickCount()
                carshop.type = 'info'
            end
        else
            dxDrawText('', x+w-45, y+30, _, _, tocolor(150, 150, 150, alpha), 1, fonts.FAL)
        end

        if isInBox(x+25, y+32, 25, 25) then
            dxDrawText('', x+29, y+32, 0, 0, tocolor(150, 30, 30, alpha), 1, fonts.FAL_big)
            if getKeyState('mouse1') and carshop.click+200 <= getTickCount() then
                carshop.click = getTickCount()
                togglePDCase(pdcase.inventory)
            end
        else
            dxDrawText('', x+25, y+32, 0, 0, tocolor(30, 100, 150, alpha), 1, fonts.FAL_big)
        end
        dxDrawText('Gate ayarları', x+65, y+25, 0, 0, tocolor(30, 100, 150, alpha), 1, fonts.medium)
        dxDrawText('Gate adını ve detaylarını geliştirin.', x+65, y+45, 0, 0, tocolor(150, 150, 150, alpha), 1, fonts.regular)

        dxDrawText('Gate bir ad verin:', x+25, y+90, 0, 0, tocolor(150, 150, 150, alpha), 1, fonts.medium)
        if isInBox(x+15, y+120, w-70, 40) then
            roundedRectangle('editbox_s', x+15, y+120, w-30, 40, tocolor(25, 25, 25, alpha), 5)
            if getKeyState('mouse1') and carshop.click+200 <= getTickCount() then
                carshop.click = getTickCount()
                guiBringToFront(carshop_name)
                guiSetText(carshop_name, '')
            end
        else
            roundedRectangle('editbox', x+15, y+120, w-30, 40, tocolor(35, 35, 35, alpha), 5)
        end

        local carshopText = guiGetText(carshop_name)

        if isInBox(x+w-45, y+130, 25, 25) then
            dxDrawText('', x+w-45, y+130, 0, 0, tocolor(30, 100, 150, alpha), 1, fonts.FAL)
            if getKeyState('mouse1') and carshop.click+200 <= getTickCount() then
                carshop.click = getTickCount()
                triggerServerEvent('privacy_carshop -> save', localPlayer, localPlayer, getElementData(carshop.ped, 'dbid'), 'name', carshopText)
                toggleCarshopDetails()
            end
        else
            dxDrawText('', x+w-45, y+130, 0, 0, tocolor(150, 150, 150, alpha), 1, fonts.FAL)
        end

        dxDrawText(carshopText == '' and 'Bir şeyler giriniz?' or carshopText, x+25, y+130, 0, 0, tocolor(150, 150, 150, alpha), 1, fonts.regular)

        local y = y + 100

        dxDrawText('Gate şifrenizi belirleyin:', x+25, y+90, 0, 0, tocolor(150, 150, 150, alpha), 1, fonts.medium)
        if isInBox(x+15, y+120, w-70, 40) then
            roundedRectangle('editbox_s', x+15, y+120, w-30, 40, tocolor(25, 25, 25, alpha), 5)
            if getKeyState('mouse1') and carshop.click+200 <= getTickCount() then
                carshop.click = getTickCount()
                guiBringToFront(gate_password)
                guiSetText(gate_password, '')
            end
        else
            roundedRectangle('editbox', x+15, y+120, w-30, 40, tocolor(35, 35, 35, alpha), 5)
        end

        local gateText = guiGetText(gate_password)

        if isInBox(x+w-45, y+130, 25, 25) then
            dxDrawText('', x+w-45, y+130, 0, 0, tocolor(30, 100, 150, alpha), 1, fonts.FAL)
            if getKeyState('mouse1') and carshop.click+200 <= getTickCount() then
                carshop.click = getTickCount()
                triggerServerEvent('privacy_carshop -> save', localPlayer, localPlayer, getElementData(carshop.ped, 'dbid'), 'gate', gateText)
                toggleCarshopDetails()
            end
        else
            dxDrawText('', x+w-45, y+130, 0, 0, tocolor(150, 150, 150, alpha), 1, fonts.FAL)
        end

        dxDrawText(gateText == '' and 'Bir şeyler giriniz?' or gateText, x+25, y+130, 0, 0, tocolor(150, 150, 150, alpha), 1, fonts.regular)

        local y = y + 100

        dxDrawText('Karakterinizin görünüşünü değiştirin:', x+25, y+90, 0, 0, tocolor(150, 150, 150, alpha), 1, fonts.medium)


        roundedRectangle('editbox', x+15, y+120, w-30, 40, tocolor(35, 35, 35, alpha), 5)

        dxDrawText(getElementModel(carshop.ped), x, y+130, x+w, 0, tocolor(150, 150, 150, alpha), 1, fonts.regular, 'center')

        if isInBox(x+180, y+130, 25, 25) then
            dxDrawText('', x-72, y+130, x+w, 0, tocolor(100, 100, 100, alpha), 1, fonts.FAL, 'center')
            if getKeyState('mouse1') and carshop.click+200 <= getTickCount() then
                carshop.click = getTickCount()
                if carshop.selected_skin > 1 then
                    carshop.selected_skin = carshop.selected_skin - 1
                else
                    carshop.selected_skin = #skins
                end
                triggerServerEvent('privacy_carshop -> save', localPlayer, localPlayer, getElementData(carshop.ped, 'dbid'), 'skin', skins[carshop.selected_skin])
            end
        else
            dxDrawText('', x-72, y+130, x+w, 0, tocolor(150, 150, 150, alpha), 1, fonts.FAL, 'center')
        end

        
        if isInBox(x+250, y+130, 25, 25) then
            dxDrawText('', x+74, y+130, x+w, 0, tocolor(100, 100, 100, alpha), 1, fonts.FAL, 'center')
            if getKeyState('mouse1') and carshop.click+200 <= getTickCount() then
                carshop.click = getTickCount()
                if carshop.selected_skin <#skins then
                    carshop.selected_skin = carshop.selected_skin + 1
                else
                    carshop.selected_skin = 1
                end
                triggerServerEvent('privacy_carshop -> save', localPlayer, localPlayer, getElementData(carshop.ped, 'dbid'), 'skin', skins[carshop.selected_skin])
            end
        else
            dxDrawText('', x+74, y+130, x+w, 0, tocolor(150, 150, 150, alpha), 1, fonts.FAL, 'center')
        end


    end

end

function secondsToTimeDesc( seconds )
	if seconds then
		local results = {}
		local sec = ( seconds %60 )
		local min = math.floor ( ( seconds % 3600 ) /60 )
		local hou = math.floor ( ( seconds % 86400 ) /3600 )
		local day = math.floor ( seconds /86400 )
		
		if day > 0 then table.insert( results, day .. ( day == 1 and " gün" or " gün" ) ) end
		if hou > 0 then table.insert( results, hou .. ( hou == 1 and " saat" or " saat" ) ) end
		if min > 0 then table.insert( results, min .. ( min == 1 and " dakika" or " dakika" ) ) end
		if sec > 0 then table.insert( results, sec .. ( sec == 1 and " saniye" or " saniye" ) ) end
		
		return string.reverse ( table.concat ( results, ", " ):reverse():gsub(" ,", " ", 1 ) )
	end
	return ""
end

toggleCarshopDetails()