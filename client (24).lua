local NOT_ALLOWED_RADIO_CHANNELS = {
	[1] = true,
	["1"] = true,
	[0] = true,
	["0"] = true,
}

addEventHandler('onClientKey', root, 
    function(character, press)
        if press then
            if getElementData(localPlayer, 'loggedin') == 1 then
                if (getElementData(localPlayer, "currentVoice") or 1) == 3 then
                    if character == 'z' then
                        RADIO_FREQUENCY = getElementData(localPlayer, 'radiofrequency') or -1
                        HAS_RADIO = exports['al_item']:getItemValue(6)
                        if not NOT_ALLOWED_RADIO_CHANNELS[HAS_RADIO] then
                            if HAS_RADIO then
                                HAS_RADIO = tonumber(HAS_RADIO)
                                if RADIO_FREQUENCY and RADIO_FREQUENCY ~= -1 then
                                    triggerServerEvent('al_my_radio -> playSound', localPlayer, localPlayer, HAS_RADIO)
                                else
                                    outputChatBox('>>#F9F9F9 Bu kanal içinde konuşma yapamazsın, lütfen /tuneradio yapıp değiştirin.', 255, 0, 0, true)
                                end
                            else
                                outputChatBox('>>#F9F9F9 Kullanmak için lütfen en yakın marketten telsiz satın alın.', 255, 0, 0, true)
                            end
                        else
                            outputChatBox('>>#F9F9F9 Bu kanal içinde konuşma yapamazsın, lütfen /tuneradio yapıp değiştirin.', 255, 0, 0, true)
                        end
                    end
                end
            end
        end
    end
)


local menu = {
    show = true,
    click = getTickCount(),
}
local screen = Vector2(guiGetScreenSize())
local w, h = 35, 45
local x, y = (screen.x-w)+5, (screen.y-h)-65

local open_w, open_h = 200, 45
local open_x, open_y = (screen.x-open_w)+5, (screen.y-open_h)-65

addEventHandler('onClientRender', root, 
    function()
        if (getElementData(localPlayer, "currentVoice") or 1) == 3 then
            if not menu.show then
                if isInBox(x,y,w,h) then
                    roundedRectangle('radio_menu_select', x,y,w,h, tocolor(25,25,25, 200), 5)
                    dxDrawText('', x+7,y+9,_,_, tocolor(200,200,200), 1, fonts.FAL_big)

                    if getKeyState('mouse1') and menu.click+100 <= getTickCount() then
                        menu.click = getTickCount()
                        menu.show = true
                    end

                else
                    roundedRectangle('radio_menu', x,y,w,h, tocolor(15,15,15, 200), 5)
                    dxDrawText('', x+6,y+9,_,_, tocolor(100,100,100), 1, fonts.FAL_big)
                end
            else
                local RADIO_FREQUENCY = getElementData(localPlayer, 'radiofrequency') or false
                if isInBox(open_x,open_y,open_w,open_h) then
                    roundedRectangle('radio_menu_open_select', open_x,open_y,open_w,open_h, tocolor(25,25,25, 200), 5)
                    dxDrawText('', open_x+5,open_y+9,_,_, tocolor(200,200,200), 1, fonts.FAL_big)
                    if getKeyState('mouse1') and menu.click+100 <= getTickCount() then
                        menu.click = getTickCount()
                        menu.show = false
                    end
                else
                    roundedRectangle('radio_menu_open', open_x,open_y,open_w,open_h, tocolor(15,15,15, 200), 5)
                    dxDrawText('', open_x+5,open_y+9,_,_, tocolor(100,100,100), 1, fonts.FAL_big)
                end

                if RADIO_FREQUENCY then
                    dxDrawText('Telsiz: '..RADIO_FREQUENCY, open_x+35,open_y+3,_,_, tocolor(100,100,100), 1, fonts.sansItalic)
                else
                    dxDrawText('Telsizin yok.', open_x+35,open_y+3,_,_, tocolor(100,100,100), 1, fonts.sansItalic)
                end
            end
        end
    end
)

addEvent('al_my_radio -> playSound', true)
addEventHandler('al_my_radio -> playSound', root, function()
    local x, y, z = getElementPosition(source)
    setSoundVolume(playSound3D('sounds/radio.mp3', x, y, z), 0.1)
end)

-- setElementData(localPlayer, 'radiofrequency', false)