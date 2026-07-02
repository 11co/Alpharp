local soundMenu = {
	state = 'none',
    soundState = false,
    soundVolume = false,
    volume = 1,
    position = -0.5,
    lastURL = '',
}

local screen = {guiGetScreenSize()}

guiSetInputEnabled(false)

function toggleSoundMenu()
    if soundMenu.state == 'none' then
        soundMenu.state = 'open'
        soundMenu.tick = getTickCount()
        soundMenu.lastClick = getTickCount() + 100
		addEventHandler('onClientRender', root, renderSoundMenu)
        showCursor(true)
        url_editbox = guiCreateEdit(-1000,-1000,0,0,soundMenu.lastURL,false)
        guiSetInputEnabled(true)
        guiEditSetMaxLength(url_editbox, 500)
    else
        showCursor(false)
        guiSetInputEnabled(false)
        soundMenu.state = 'close'
		soundMenu.tick = getTickCount()
    end
end
addCommandHandler('ses', toggleSoundMenu)

addEvent('sound -> client', true)
addEventHandler('sound -> client', root, 
    function(subject)
        if subject == 'delete' then
            soundMenu.soundState = false
        end
    end
)

local fonts = {
	InterMedium = exports.el_components:getFont('Inter-SemiBold', 15),
    InterRegular = exports.el_components:getFont('Inter-Regular', 10),
	FAD = exports.el_components:getFont('FAD', 11),
	FAL = exports.el_components:getFont('FAL', 10),
}

function renderSoundMenu()
    local duration = ( getTickCount( ) - soundMenu.tick ) / 200

	if soundMenu.state == 'open' then
		alpha = interpolateBetween( 15, 0, 0, 240, 0, 0, duration, 'Linear' );
	elseif soundMenu.state == 'close' then
		alpha = interpolateBetween( 240, 0, 0, 15, 0, 0, duration, 'Linear' );
		if duration >= 1 then
			removeEventHandler('onClientRender', root, renderSoundMenu)
			soundMenu.state = 'none'
		end
	end

    w, h = 400, 125
    x, y = (screen[1]-w)/2, (screen[2]-h)-15

    roundedRectangle('soundMenuBackground', x, y, w, h, 15, tocolor(15,15,15,alpha))
    dxDrawText('Ses Kutusu', x+15, y+15, _, _, tocolor(200,200,200,alpha), 1, fonts.InterMedium)
    dxDrawText('Aşağıdan hangi bölümde işlem yapacağınızı seçin.', x+15, y+45, _, _, tocolor(200,200,200,alpha), 1, fonts.InterRegular)

    if isInBox(x+w-30, y+15, 25, 25) then
        dxDrawText('X', x+w-30, y+15, _, _, tocolor(150,50,50,alpha), 1, fonts.FAD)
        if getKeyState('mouse1') and soundMenu.lastClick+200 <= getTickCount() then
            soundMenu.lastClick = getTickCount()
            toggleSoundMenu()
        end
    else
        dxDrawText('X', x+w-30, y+15, _, _, tocolor(200,200,200,alpha), 1, fonts.FAD)
    end
 
    -- if isInBox(x+w-35, y+45, 25, 25) then
    --     dxDrawText(soundMenu.soundVolume and '' or '', x+w-35, y+45, _, _, tocolor(100,100,100,alpha), 1, fonts.FAL)
    --     if getKeyState('mouse1') and soundMenu.lastClick+200 <= getTickCount() then
    --         soundMenu.lastClick = getTickCount()
    --         soundMenu.soundVolume = not soundMenu.soundVolume
    --         triggerServerEvent ('sound -> server', localPlayer, localPlayer, 'sound', false, soundMenu.soundVolume)
    --     end
    -- else
    --     dxDrawText(soundMenu.soundVolume and '' or '', x+w-35, y+45, _, _, tocolor(200,200,200,alpha), 1, fonts.FAL)
    -- end

    if isInBox(x+w-110, y+15, 25, 25) then
        dxDrawText('', x+w-110, y+15, _, _, tocolor(100,100,100,alpha), 1, fonts.FAL)
        if getKeyState('mouse1') and soundMenu.lastClick+200 <= getTickCount() then
            soundMenu.lastClick = getTickCount()
            if soundMenu.position > -0.8 then
                soundMenu.position = soundMenu.position - 0.1
            else
                soundMenu.position = -0.15
            end
            triggerServerEvent ('sound -> server', localPlayer, localPlayer, 'position', false, soundMenu.position)
        end
    else
        dxDrawText('', x+w-110, y+15, _, _, tocolor(200,200,200,alpha), 1, fonts.FAL)
    end


    if isInBox(x+w-85, y+15, 25, 25) then
        dxDrawText('', x+w-85, y+15, _, _, tocolor(100,100,100,alpha), 1, fonts.FAL)
        if getKeyState('mouse1') and soundMenu.lastClick+200 <= getTickCount() then
            soundMenu.lastClick = getTickCount()
            if soundMenu.volume < 1 then
                soundMenu.volume = soundMenu.volume + 0.1
            end
            triggerServerEvent ('sound -> server', localPlayer, localPlayer, 'sound', false, soundMenu.volume)
        end
    else
        dxDrawText('', x+w-85, y+15, _, _, tocolor(200,200,200,alpha), 1, fonts.FAL)
    end

    if isInBox(x+w-60, y+15, 25, 25) then
        dxDrawText('', x+w-60, y+15, _, _, tocolor(100,100,100,alpha), 1, fonts.FAL)
        if getKeyState('mouse1') and soundMenu.lastClick+200 <= getTickCount() then
            soundMenu.lastClick = getTickCount()
            if soundMenu.volume > 0.1 then
                soundMenu.volume = soundMenu.volume - 0.1
            end
            triggerServerEvent ('sound -> server', localPlayer, localPlayer, 'sound', false, soundMenu.volume)
        end
    else
        dxDrawText('', x+w-60, y+15, _, _, tocolor(200,200,200,alpha), 1, fonts.FAL)
    end


    if isInBox(x+10, y+h-50, w-105, 40) then
        roundedRectangle('urlEditBox', x+10, y+h-50, w-20, 40, 15, tocolor(45,45,45,alpha))
        if getKeyState('mouse1') and soundMenu.lastClick+200 <= getTickCount() then
            soundMenu.lastClick = getTickCount()
            guiBringToFront(url_editbox)
        end
    else
        roundedRectangle('urlEditBox', x+10, y+h-50, w-20, 40, 15, tocolor(35,35,35,alpha))
    end

    if isElement(url_editbox) then
        local editbox_text = guiGetText(url_editbox)
        dxDrawText(editbox_text == '' and 'Çevirilmiş olan şarkı urlsini yapıştırın.' or editbox_text, x+20, y+h-40, x+w-105, y+h, tocolor(200,200,200,alpha), 1, fonts.InterRegular, 'left', 'top', true)
    
        if #editbox_text > 1 or soundMenu.soundState then
            if isInBox(x+w-90, y+h-45, 75, 30) then
                roundedRectangle('button', x+w-90, y+h-45, 75, 30, 10, soundMenu.soundState and tocolor(75,35,35,alpha) or tocolor(35,75,35,alpha))
                if getKeyState('mouse1') and soundMenu.lastClick+200 <= getTickCount() then
                    soundMenu.lastClick = getTickCount()
                    triggerServerEvent ('sound -> server', localPlayer, localPlayer, soundMenu.soundState and 'delete' or 'create', editbox_text, soundMenu.soundVolume)
                    soundMenu.soundState = not soundMenu.soundState
                    soundMenu.lastURL = editbox_text
                end
            else
                roundedRectangle('button', x+w-90, y+h-45, 75, 30, 10, tocolor(15,15,15,alpha))
            end
                
            dxDrawText(soundMenu.soundState and '' or '', x+w-53, y+h-39, x+w-53, _, tocolor(200,200,200,alpha), 1, fonts.FAL, 'center')
        end
    end
end

local createdSounds = {}

function createSoundObject(element)
    if not createdSounds[element] then
        url_data = getElementData(element, 'url')
        positions = Vector3(getElementPosition(element))
        createdSounds[element] = {}
        createdSounds[element]['sound'] = playSound3D(url_data, positions.x, positions.y, positions.z, true)
        createdSounds[element]['creator'] = getElementData(element, 'creator')
        setSoundVolume(createdSounds[element]['sound'], not getElementData(element, 'volume') and 1 or 0.1)
        setSoundMinDistance(createdSounds[element]['sound'], 15)
        setSoundMaxDistance(createdSounds[element]['sound'], 20)

        if getElementData(element, 'type') == 'vehicle' then
            attachElements(createdSounds[element]['sound'], element)
        --     if getElementData(getElementData(element, 'type.vehicle'), 'window') then
        --         setSoundEffectEnabled(createdSounds[element]['sound'], 'reverb', false)
        --     else
        --         setSoundEffectEnabled(createdSounds[element]['sound'], 'reverb', true)
        --     end
        end
    end
end

function removeSoundObject(element)
    if createdSounds[element] then
        stopSound(createdSounds[element]['sound'])
        createdSounds[element] = nil
    end
end

addEventHandler('onClientElementDataChange', resourceRoot, 
    function(theKey, oldValue, newValue)
        if getElementType(source) == 'object' then
            objectModel = getElementModel(source)
            if objectModel == settings.soundBoxObject or objectModel == settings.soundBoxVehicleObject then
                if (theKey == 'volume') then
                    if createdSounds[source] then
                        setSoundVolume(createdSounds[source]['sound'], newValue)
                    end
                end
            end
		end
    end
)

addEventHandler('onClientElementStreamIn', resourceRoot, 
    function()
        if getElementType(source) == 'object' then
            objectModel = getElementModel(source)
            if objectModel == settings.soundBoxObject or objectModel == settings.soundBoxVehicleObject then
                createSoundObject(source)
            end
        end
    end
)

addEventHandler('onClientElementStreamOut', resourceRoot, 
    function()
        if getElementType(source) == 'object' then
            objectModel = getElementModel(source)
            if objectModel == settings.soundBoxObject or objectModel == settings.soundBoxVehicleObject then
                removeSoundObject(source)
            end
        end
    end
)

addEventHandler('onClientElementDestroy', resourceRoot, 
    function()
        if getElementType(source) == 'object' then
            objectModel = getElementModel(source)
            if objectModel == settings.soundBoxObject or objectModel == settings.soundBoxVehicleObject then
                removeSoundObject(source)
            end
        end
    end
)

-- function renderSoundInformation()
--     local x, y, z = getElementPosition(localPlayer)
--     local elements = getElementsWithinRange(x, y, z, 10, 'object')
--     if #elements > 0 then
--         for index, value in ipairs(elements) do
--             objectModel = getElementModel(value)
--             if objectModel == settings.soundBoxObject or objectModel == settings.soundBoxVehicleObject then
--                 x, y, z = getElementPosition(value)
--                 sx, sy = getScreenFromWorldPosition(x, y, z + 0.1)
--                 if ( sx and sy ) then
--                     if createdSounds[value] and createdSounds[value]['creator'] then
--                         text = 'Oluşturan: '..createdSounds[value]['creator']
--                         dxDrawText(text, sx+1, sy+1, sx+1, sy+1, tocolor(0, 0, 0, 255), 1, fonts.InterRegular, 'center', 'center')
--                         dxDrawText(text, sx, sy, sx, sy, tocolor(255, 255, 255, 255), 1, fonts.InterRegular, 'center', 'center')
--                     end
--                 end
--             end
--         end
--     end
-- end
-- setTimer(renderSoundInformation, 0, 0)