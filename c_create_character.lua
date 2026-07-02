createCharacter = {}

local editboxs = {
    [1] = {'', 'Ad Soyad', guiCreateEdit(-1000,-1000,0,0,'',false), 15},
    [2] = {'', 'Yaş', guiCreateEdit(-1000,-1000,0,0,'',false), 2, true},
    [3] = {'', 'Boy / cm', guiCreateEdit(-1000,-1000,0,0,'',false), 3, true},
    [4] = {'', 'Kilo / kg', guiCreateEdit(-1000,-1000,0,0,'',false), 2, true},
}

function toggleCreateCharacter()
    if not createCharacter.visible then
        showCursor(true)
        showChat(false)
        guiSetInputEnabled(true)
        addEventHandler('onClientRender', root, renderNewCharacter)
        setPlayerHudComponentVisible('all', false)
		setPlayerHudComponentVisible('crosshair', true)
        createCharacter.visible = true
        createCharacter.lastClick = getTickCount()
        createCharacter.gender = 0
        createCharacter.skin = 1
        for index, value in pairs(editboxs) do
            guiEditSetMaxLength(value[3], value[4])
        end

        setElementDimension(localPlayer, 0)
        setCameraMatrix(2808,-720.31677246094,28.848140716553,2819.3139648438,-631.45623779297,28.150144577026)
        createCharacter.ped = createPed(skins[createCharacter.gender][createCharacter.skin], 2807.2612304688, -714.3984375, 28.47499961853)
        setPedRotation(createCharacter.ped, 181)
    else
        createCharacter.state = 'close'
        createCharacter.tick = getTickCount()
    end
end
addEvent('account -> toggle new character', true)
addEventHandler('account -> toggle new character', root, toggleCreateCharacter)

local w = 450
local x, y = screen.x - w, (screen.y)/2 - 75

function renderNewCharacter()
    if createCharacter.show then
        local duration = ( getTickCount( ) - createCharacter.tick ) / 1000
        if createCharacter.state == 'open' then
            alpha = interpolateBetween( 15, 0, 0, 255, 0, 0, duration, 'Linear' );
        elseif createCharacter.state == 'close' then
            alpha = interpolateBetween( 255, 0, 0, 15, 0, 0, duration, 'Linear' );
            if duration > 1 then
                createCharacter.visible = nil
                removeEventHandler('onClientRender', root, renderNewCharacter)
                createCharacter.show = false
            end
        end

        dxDrawRectangle(x, 0, w, screen.y, tocolor(15, 15, 15, alpha))

        dxDrawText('Alpha evrenine hoşgeldiniz,', x + 30, y - 150, 0, 0, tocolor(225,225,225,alpha), 1, fonts.medium_14)
        dxDrawText('Bilgilerini doldur ve sol alttan karakterini oluştur.', x + 30, y - 115, 0, 0, tocolor(175,175,175,alpha), 1, fonts.regular_11)

        local x, y = x + 35, y + 25

        local counter = 0
        for index, value in pairs(editboxs) do
            local y = y + (counter * 55)
            local text = guiGetText(value[3])

            if text ~= '' then
                if value[5] then
                    if not tonumber(guiGetText(value[3])) then
                        guiSetText(value[3], string.gsub(text, "%a", ""))
                    end 
                end

                if index == 2 then -- age
                    text = 'Karakteriniz '.. text .. ' yaşında olacak.'
                elseif index == 3 then -- height
                    text = 'Karakterinizin boyu '.. text .. ' cm olacak.'  
                elseif index == 4 then -- height
                    text = 'Karakterinizin kilosu '.. text .. ' kg olacak.'  
                end
            end

            if isInBox(x - 5, y - 55, w - 70, 45) then
                roundedRectangle('editRounded-color', x - 5, y - 55, w - 70, 45, tocolor(25,25,25,alpha), 10)
                if getKeyState('mouse1') and createCharacter.lastClick+100 <= getTickCount() then
                    guiBringToFront(value[3])
                    guiSetText(value[3], '')
                    createCharacter.lastClick = getTickCount() + 100
                end
            else
                roundedRectangle('editRounded-color-back', x - 5, y - 55, w - 70, 45, tocolor(65,65,65,alpha), 10, true)
            end
                
            dxDrawText(value[1], x + 7, y - 43, 0, 0, tocolor(225,225,225,alpha), 1, fonts.FAL_11)
            dxDrawText(text == '' and value[2] or text, x, y - 41, x+w-75, 0, tocolor(225,225,225,alpha), 1, fonts.regular_11, 'center')
            
            counter = counter + 1
        end

        local x, y = x + 70,  y + 250

        if isInBox(x, y, 45, 45) and getKeyState('mouse1') and createCharacter.lastClick+100 <= getTickCount() then
            createCharacter.lastClick = getTickCount() + 100
            createCharacter.gender = 0
            createCharacter.skin = 1
            setElementModel(createCharacter.ped, skins[createCharacter.gender][createCharacter.skin])
        end

        if createCharacter.gender == 0 then
            roundedRectangle('genderRounded-color', x, y, 45, 45, tocolor(35, 100, 150, alpha), 10)
        else
            roundedRectangle('genderRounded', x, y, 45, 45, tocolor(35,35,35,alpha), 10, true)
        end

        dxDrawText('', x+14, y+12, 0, 0, tocolor(239, 240, 240, alpha), 1, fonts.FAL_11)
        dxDrawText('Erkek', x+55, y+12, 0, 0, tocolor(239, 240, 240, alpha), 1, fonts.medium_11)

        local x = x + 125

        if isInBox(x, y, 45, 45) and getKeyState('mouse1') and createCharacter.lastClick+100 <= getTickCount() then
            createCharacter.lastClick = getTickCount() + 100
            createCharacter.gender = 1
            createCharacter.skin = 1
            setElementModel(createCharacter.ped, skins[createCharacter.gender][createCharacter.skin])
        end

        if createCharacter.gender == 1 then
            roundedRectangle('genderRounded-color', x, y, 45, 45, tocolor(35, 100, 150, alpha), 10)
        else
            roundedRectangle('genderRounded', x, y, 45, 45, tocolor(35,35,35, alpha), 10, true)
        end

        dxDrawText('', x+16, y+12, 0, 0, tocolor(239, 240, 240, alpha), 1, fonts.FAL_11)
        dxDrawText('Kadın', x+55, y+12, 0, 0, tocolor(239, 240, 240, alpha), 1, fonts.medium_11)

        local w, h = 175, 50
        local x, y = 35, screen.y - h - 25

        if isInBox(x, y, 40, 40) then
            roundedRectangle('character_accept_button_open', x, y, 200, 40, tocolor(30, 100, 150, alpha), 15)
            dxDrawText('Yeni karakteri oluştur.', x+45, y+10, _, _, tocolor(200,200,200, alpha), 1, fonts.regular_11)
            if getKeyState('mouse1') and createCharacter.lastClick+200 <= getTickCount() then
                createCharacter.lastClick = getTickCount()

                character_name = guiGetText(editboxs[1][3])
                character_age = tonumber(guiGetText(editboxs[2][3]))
                character_height = tonumber(guiGetText(editboxs[3][3]))
                character_weight = tonumber(guiGetText(editboxs[4][3]))


                if character_name ~= '' and character_age and character_age ~= '' and character_height and character_height ~= '' and character_weight and character_weight ~= '' then 
                    local nameValid, checkNameError = checkCharacterName(character_name)
                    if not nameValid then
                        exports['infobox']:addBox('error', checkNameError)
                    else
                        if character_age < 16 or character_age > 80 then
                            exports['infobox']:addBox('error', 'Karakterinizin yaşı 16 üstü ve 80 altında olmak zorundadır.')
                        else
                            if character_height > 200 or character_height < 150 then
                                exports['infobox']:addBox('error', 'Karakterinizin boyu max 2.00 min 1.50 olmak zorundadır.')
                            else
                                if character_weight > 130 or character_weight < 45 then
                                    exports['infobox']:addBox('error', 'Karakterinizin kilosu max 130 kg min 45 kg olmak zorundadır.')
                                else
                                    triggerServerEvent('account -> newCharacter', localPlayer, localPlayer, {
                                        name = character_name,
                                        age = character_age,
                                        height = character_height,
                                        weight = character_weight,
                                        gender = createCharacter.gender,
                                        skin = skins[createCharacter.gender][createCharacter.skin],
                                    })
                                end
                            end
                        end
                    end
                end

            end
        else
            roundedRectangle('character_accept_button', x, y, 40, 40, tocolor(20,20,20, alpha), 15)
        end
        
        dxDrawText('', x+10, y+10, _, _, tocolor(200,200,200, alpha), 1, fonts.FAL_11)


        local x, y = (screen.x/2)-600, (screen.y/2) - 200

        if isInBox(x+170, y+200, 25, 25) then
            dxDrawText('', x+170, y+200, 0, 0, tocolor(35,100,150, alpha), 1, fonts.FAL_15)
            if getKeyState('mouse1') and createCharacter.lastClick+100 <= getTickCount() then
                createCharacter.lastClick = getTickCount() + 100
                if createCharacter.skin > 1 then
                    createCharacter.skin = createCharacter.skin - 1
                else
                    createCharacter.skin = #skins[createCharacter.gender]
                end
                setElementModel(createCharacter.ped, skins[createCharacter.gender][createCharacter.skin])
            end
        else
            dxDrawText('', x+170, y+200, 0, 0, tocolor(0, 0, 0, alpha), 1, fonts.FAL_15)
        end
        
        if isInBox(x+330, y+200, 25, 25) then
            dxDrawText('', x+330, y+200, 0, 0, tocolor(35,100,150, alpha), 1, fonts.FAL_15)
            if getKeyState('mouse1') and createCharacter.lastClick+100 <= getTickCount() then
                createCharacter.lastClick = getTickCount() + 100
                if createCharacter.skin < #skins[createCharacter.gender] then
                    createCharacter.skin = createCharacter.skin + 1
                else
                    createCharacter.skin = 1
                end
                setElementModel(createCharacter.ped, skins[createCharacter.gender][createCharacter.skin])
            end
        else
            dxDrawText('', x+330, y+200, 0, 0, tocolor(0, 0, 0, alpha), 1, fonts.FAL_15)
        end

    end

end