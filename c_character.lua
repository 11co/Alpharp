local character = {
    selectedChar = 1,
    smoothCameraSeconds = 5000,
    maxCharacter = 2
}

function toggleSelectCharacterMenu(chars)
    if not character.visible then
        character.chars = chars
        character.visible = true
        character.lastClick = getTickCount() + 100
        character.accountName = getElementData(localPlayer, 'account:username')
        character.state = 'open'
        character.tick = getTickCount()
        character.clicable = true
        addEventHandler('onClientRender', root, renderSelectCharacter)
        createPlayerPed()
        showCursor(true)
    else
        fadeCamera(false, 0.5)
        if character.showPed then destroyElement(character.showPed) end
        character.clicable = false
        character.state = 'close'
        character.tick = getTickCount()
    end
end

function characterQuery(chars)
    if #chars > 0 then
        toggleSelectCharacterMenu(chars)
    else
        toggleCreateCharacter()
        fadeCamera(true, 1)
        createCharacter.show = true
        createCharacter.state = 'open'
        createCharacter.tick = getTickCount()
    end
end
addEvent('account -> select character', true)
addEventHandler('account -> select character', root, characterQuery)

local timer = false
function createPlayerPed()
    if not isTimer(timer) then 
        if character.showPed then destroyElement(character.showPed) end
        myCharacters = character.chars

        local vx, vy, vz = tonumber(myCharacters[character.selectedChar]['x']), tonumber(myCharacters[character.selectedChar]['y']), tonumber(myCharacters[character.selectedChar]['z'])
        local nx, ny, nz = 1136.44140625, -1322.74609375, 53.816101074219
        
        if myCharacters[character.selectedChar]['interior_id'] > 0 then
            nx, ny, nz = vx, vy, vz
        end

        smoothMoveCamera(nx-3, ny+5, nz+2, nx+50, ny-70, nz-20, vx-3, vy+5, vz+2, vx+50, vy-70, vz-20, character.smoothCameraSeconds)
        pedName = myCharacters[character.selectedChar]['charactername']:gsub('_',' ')
        pedMoney = exports.global:formatMoney(myCharacters[character.selectedChar]['money'])
        pedHours = myCharacters[character.selectedChar]['hoursplayed']

        character.showPed = createPed(myCharacters[character.selectedChar]['skin'], vx, vy, vz)
        setElementFrozen(character.showPed, true)
        setElementData(character.showPed, 'name', pedName)

        setElementDimension(localPlayer, myCharacters[character.selectedChar]['dimension_id'])
        setElementInterior(localPlayer, myCharacters[character.selectedChar]['interior_id'])
        setElementDimension(character.showPed, myCharacters[character.selectedChar]['dimension_id'])
        setElementInterior(character.showPed, myCharacters[character.selectedChar]['interior_id'])
        setPedAnimation(character.showPed, 'ped', 'XPRESSscratch', -1, true, false, false)
        timer = setTimer(function() end, character.smoothCameraSeconds, 1)
        fadeCamera(true, 0.5)
    end
end

function renderSelectCharacter()

    local duration = ( getTickCount( ) - character.tick ) / 1000
    if character.state == 'open' then
        alpha = interpolateBetween( 15, 0, 0, 255, 0, 0, duration, 'Linear' );
    elseif character.state == 'close' then
        alpha = interpolateBetween( 255, 0, 0, 15, 0, 0, duration, 'Linear' );
        if duration > 1 then
            character.visible = false
            removeEventHandler('onClientRender', root, renderSelectCharacter)
			character.chars = {}
            if character.newCharacter then
                toggleCreateCharacter()
                fadeCamera(true, 1)
                createCharacter.show = true
                createCharacter.state = 'open'
                createCharacter.tick = getTickCount()
            end
        end
    end

    for index, v in ipairs(getElementsByType('ped')) do
        local x1, y1, z1 = getCameraMatrix(localPlayer)
        local x2, y2, z2 = getElementPosition(v)
        if getDistanceBetweenPoints3D(x1, y1, z1, x2, y2, z2) <= 15 then
            if isElement(v) and isElementOnScreen(v) then
                local x, y, z = getPedBonePosition(v, 5)
                if x and y and z then
                    local sx, sy = getScreenFromWorldPosition(x, y, z + 0.3)
                    local name = getElementData(v, 'name')
                    if (name and sx and sy) then
                        local sx = sx+5

                        dxDrawText(name, sx+1, sy+1, sx+1, sy+1, tocolor(0,0,0,alpha), 1, fonts.regular_11, 'center', 'bottom', false, false, false)
                        dxDrawText(name, sx, sy, sx, sy, tocolor(255,255,255,alpha), 1, fonts.regular_11, 'center', 'bottom', false, false, false)
                    end
                end
            end
        end
    end

    dxDrawRectangle(0, 0, screen.x, screen.y, tocolor(0,0,0,math.min(alpha, 120)))
    dxDrawImage(0, 0, screen.x, screen.y, 'files/blur.png', 0,0,0, tocolor(0,0,0,math.min(alpha, 150)))

    if #character.chars < character.maxCharacter then
        local w, h = 175, 50
        local x, y = 35, 35
                
        if isInBox(x, y, 40, 40) then
            roundedRectangle('new_char_button_select', x, y, 200, 40, tocolor(30, 100, 150, alpha), 15)
            dxDrawText('Yeni karakter oluştur.', x+45, y+10, _, _, tocolor(200,200,200, alpha), 1, fonts.regular_11)
            if getKeyState('mouse1') and character.lastClick+200 <= getTickCount() then
                character.lastClick = getTickCount()
                if not isTimer(timer) then 
                    character.newCharacter = true
                    toggleSelectCharacterMenu()
                end
            end
        else
            roundedRectangle('new_char_button', x, y, 40, 40, tocolor(20,20,20, alpha), 15)
        end
        
        dxDrawText('', x+10, y+10, _, _, tocolor(200,200,200, alpha), 1, fonts.FAL_11)
    end

    dxDrawText('Merhaba;', 45, screen.y-115, _, _, tocolor(200,200,200,alpha), 1, fonts.medium_13)
    dxDrawText('Diğer karakterlerine geçmek istiyorsan yön tuşlarını kullanabilirsin.\nAyrıca karakterine giriş yapmak için `enter` tuşuna basmalısın.\nBeklenmedik bir hatayla karışalırsan discord üzerinden bildirmeyi unutmayın.', 45, screen.y-90, _, _, tocolor(150,150,150,alpha), 1, fonts.regular_11)

    createDxCircle(screen.x-45, 45, 45, 45, tocolor(10, 10, 10, alpha), 230, 360, 2)
    createDxCircle(screen.x-45, 45, 45, 45, tocolor(35, 100, 150, alpha), 0, pedHours/50000 * 360, 2)

    dxDrawText(formatMoney(pedHours), screen.x-45, 32, screen.x-45, _, tocolor(200,200,200,alpha), 1, fonts.medium_13, 'center')
    
    dxDrawText(pedName, screen.x-80-dxGetTextWidth(pedName, 1, fonts.medium_13), 23, _, _, tocolor(200,200,200,alpha), 1, fonts.medium_13)
    dxDrawText(pedMoney..'₺',screen.x-80-dxGetTextWidth(pedMoney..'₺', 1, fonts.regular_11), 46, _, _, tocolor(200,200,200,alpha), 1, fonts.regular_11)

    
    if character.clicable then
        if getKeyState('arrow_r') and character.lastClick+character.smoothCameraSeconds <= getTickCount() then
            character.lastClick = getTickCount()
            if #character.chars > 1 then 
                if character.selectedChar < #character.chars then
                    character.selectedChar = character.selectedChar + 1
                end
                createPlayerPed()
            end
        elseif getKeyState('arrow_l') and character.lastClick+character.smoothCameraSeconds <= getTickCount() then
            character.lastClick = getTickCount()
            if #character.chars > 1 then 
                if character.selectedChar > 1 then
                    character.selectedChar = character.selectedChar - 1
                end
                createPlayerPed()
            end
        elseif getKeyState('enter') and character.lastClick+200 <= getTickCount() then
            character.lastClick = getTickCount()
            if not isTimer(timer) then 
                triggerServerEvent('account -> spawn character', localPlayer, localPlayer, character.chars[character.selectedChar]['id'])
                -- character.chars = {}
                toggleSelectCharacterMenu()
            end
        end
    end
end 

addEvent('account -> spawn character', true)
addEventHandler('account -> spawn character', getLocalPlayer(),
	function()
        clearChat()
        showChat(true)
        guiSetInputEnabled(false)
        showCursor(false)
        fadeCamera(true, 0.5)
        outputChatBox('>>#FFFFFF Şuanda `'..getPlayerName(localPlayer):gsub('_',' ')..'` adlı karakterde oynuyorsunuz.', 255, 194, 15,true)
        outputChatBox('>>#FFFFFF Sunucumuza hoş geldiniz.', 255, 194, 15,true)
	end
)
