local screen = Vector2(guiGetScreenSize())
local notRoledPlayers = {
    anim = {},
    selected = {},
    list = {}
}

defaultList = {
    {false, 'Kişi /me ve /do emotelerini düzgün kullanabiliyor.'},
    {false, 'Kişi rol terimlerini biliyor.'},
    {false, 'Mikrofon ses kalitesi rol için uygun.'},
    {false, 'Kişi agresif ve rol dersini ihlal ediyor.'},
}

function toggleNotRoledPlayers()
    if (getElementData(localPlayer, 'adminlevel') > 0) or exports.global:isPlayerGameMaster(localPlayer) then
        if not notRoledPlayers.toggle then
            notRoledPlayers.toggle = true
            notRoledPlayers.menu = 'players'
            notRoledPlayers.anim.state = 'open'
            notRoledPlayers.anim.tick = getTickCount()
            notRoledPlayers.click = getTickCount()
            addEventHandler('onClientRender', root, renderNotRoledPlayers)
            showCursor(true)
            guiSetInputEnabled(true)
        else
            showCursor(false)
            guiSetInputEnabled(false)
            notRoledPlayers.anim.state = 'close'
            notRoledPlayers.anim.tick = getTickCount()
        end
    end
end
addCommandHandler('roldersi', toggleNotRoledPlayers)

addEvent('reloadGiveRole', true)
addEventHandler('reloadGiveRole', root, function(target)
    toggleNotRoledPlayers()
    notRoledPlayers.toggle = true
    notRoledPlayers.menu = 'selected_player'
    notRoledPlayers.player = target
    notRoledPlayers.anim.state = 'open'
    notRoledPlayers.anim.tick = getTickCount()
    notRoledPlayers.list = defaultList
end)

function renderNotRoledPlayers()

    local duration = ( getTickCount( ) - notRoledPlayers.anim.tick ) / 250
    if notRoledPlayers.anim.state == 'open' then
        alpha = interpolateBetween( 15, 0, 0, 240, 0, 0, duration, 'Linear' );
    elseif notRoledPlayers.anim.state == 'close' then
        alpha = interpolateBetween( 240, 0, 0, 15, 0, 0, duration, 'Linear' );
        if duration > 1 then
            notRoledPlayers.toggle = false
            removeEventHandler('onClientRender', root, renderNotRoledPlayers)
        end
    end

    if notRoledPlayers.menu == 'players' then

        local allPlayer = getElementsByType('player')
        w, h = 350, 100+(math.min(4, #allPlayer)*45)
        x, y = (screen.x - w)-30, (screen.y - h)/2

        roundedRectangle('main_give_role', x, y, w, h, tocolor(15, 15, 15, alpha), 25)
        if isInBox(x+25, y+35, 25, 25) then
            dxDrawText('', x+27, y+35, 0, 0, tocolor(150, 30, 30, alpha), 1, fonts.FAL_big)
            if getKeyState('mouse1') and notRoledPlayers.click+200 <= getTickCount() then
                notRoledPlayers.click = getTickCount()
                toggleNotRoledPlayers()
            end
        else
            dxDrawText('', x+25, y+35, 0, 0, tocolor(30, 100, 150, alpha), 1, fonts.FAL_big)
        end
        dxDrawText('Rol dersi almayanlar', x+65, y+25, 0, 0, tocolor(200, 200, 200, alpha), 1, fonts.medium_big)
        dxDrawText('Lütfen rol dersi verirken dikkatli olunuz.', x+65, y+50, 0, 0, tocolor(150, 150, 150, alpha), 1, fonts.regular)

        local y = y + 5
        local count = 0
        for index, player in ipairs(allPlayer) do
            if getElementData(player, 'loggedin') == 1 and tonumber(getElementData(player, 'roldersi')) ~= 1 then

                count = count + 1
                local text = getPlayerName(player):gsub('_',' ')..' ('..getElementData(player, 'playerid')..') ('..formatMoney(getElementData(player, 'hoursplayed') or 0)..' saat)'
                if isInBox(x+15, y+35+(count*43), w-30, 40) then
                    roundedRectangle('player_main_S', x+15, y+35+(count*43), w-30, 40, tocolor(30, 100, 150, alpha), 15)
                    dxDrawText(text, x+25, y+46+(count*43), _, _, tocolor(0, 0, 0, alpha), 1, fonts.regular)

                    if isInBox(x+w-50, y+45+(count*43), 25, 25) then
                        dxDrawText('', x+w-50, y+45+(count*43), _, _, tocolor(200, 200, 200, alpha), 1, fonts.FAL)
                        if getKeyState('mouse1') and notRoledPlayers.click+200 <= getTickCount() then
                            notRoledPlayers.click = getTickCount()
                            notRoledPlayers.menu = 'selected_player'
                            notRoledPlayers.player = player
                            notRoledPlayers.anim.state = 'open'
                            notRoledPlayers.anim.tick = getTickCount()
                            notRoledPlayers.list = defaultList
                        end
                    else
                        dxDrawText('', x+w-50, y+45+(count*43), _, _, tocolor(0, 0, 0, alpha), 1, fonts.FAL)
                    end
                else
                    roundedRectangle('player_main', x+15, y+35+(count*43), w-30, 40, tocolor(25, 25, 25, alpha), 15)
                    dxDrawText(text, x, y+46+(count*43), x+w, _, tocolor(200, 200, 200, alpha), 1, fonts.regular, 'center')
                end
            end
        end
    elseif notRoledPlayers.menu == 'selected_player' then

        w, h = 380, 280
        x, y = (screen.x - w)-25, (screen.y - h)/2

        roundedRectangle('selected_player', x, y, w, h, tocolor(15, 15, 15, alpha), 25)
        if isInBox(x+25, y+35, 25, 25) then
            dxDrawText('', x+25, y+35, 0, 0, tocolor(150, 30, 30, alpha), 1, fonts.FAL_big)
            if getKeyState('mouse1') and notRoledPlayers.click+200 <= getTickCount() then
                notRoledPlayers.click = getTickCount()
                notRoledPlayers.anim.state = 'open'
                notRoledPlayers.anim.tick = getTickCount()
                notRoledPlayers.menu = 'players'
                -- notRoledPlayers.player = nil
            end
        else
            dxDrawText('', x+25, y+35, 0, 0, tocolor(30, 100, 150, alpha), 1, fonts.FAL_big)
        end
        dxDrawText(getPlayerName(notRoledPlayers.player):gsub('_',' '), x+65, y+25, 0, 0, tocolor(200, 200, 200, alpha), 1, fonts.medium_big)
        dxDrawText('Detayları inceleyebilirsiniz.', x+65, y+50, 0, 0, tocolor(150, 150, 150, alpha), 1, fonts.regular)

        for index, value in ipairs(notRoledPlayers.list) do
            if isInBox(x+25, y+60+(index*30), 25, 25) then
                dxDrawText(value[1] and '' or '', x+25, y+60+(index*30), 0, 0, tocolor(100, 100, 100, alpha), 1, fonts.FAL)
                if getKeyState('mouse1') and notRoledPlayers.click+200 <= getTickCount() then
                    notRoledPlayers.click = getTickCount()
                    if index == 4 then
                        for i=1, 4 do
                            notRoledPlayers.list[i][1] = false
                        end
                    else
                        notRoledPlayers.list[4][1] = false
                    end
                    notRoledPlayers.list[index][1] = not notRoledPlayers.list[index][1]
                end
            else
                dxDrawText(value[1] and '' or '', x+25, y+60+(index*30), 0, 0, tocolor(150, 150, 150, alpha), 1, fonts.FAL)
            end
            dxDrawText(value[2], x+55, y+61+(index*30), 0, 0, tocolor(150, 150, 150, alpha), 1, fonts.regular)
        end

        local x = x - 20

        if isInBox(x+w-65, y+h-55, 25, 25) then
            dxDrawText('', x+w-65, y+h-55, 0, 0, tocolor(30, 100, 150, alpha), 1, fonts.FAL_big)
            if getKeyState('mouse1') and notRoledPlayers.click+200 <= getTickCount() then
                notRoledPlayers.click = getTickCount()
                count = 0
                for i=1, 4 do
                    if notRoledPlayers.list[i][1] then
                        count = count + 1
                    end
                end
                if count == 0 then
                    exports.infobox:addBox('error', 'Lütfen aşağıdan bir bölümü işaretleyiniz.')
                else
                    triggerServerEvent('giveRole -> addRole', localPlayer, localPlayer, notRoledPlayers.player, notRoledPlayers.list, count)
                    notRoledPlayers.anim.state = 'open'
                    notRoledPlayers.anim.tick = getTickCount()
                    notRoledPlayers.menu = 'players'
                end
            end
        else
            dxDrawText('', x+w-65, y+h-55, 0, 0, tocolor(150, 150, 150, alpha), 1, fonts.FAL_big)
        end

        local x = x - 75

        if isInBox(x+w-65, y+h-55, 25, 25) then
            dxDrawText('', x+w-65, y+h-55, 0, 0, tocolor(30, 100, 150, alpha), 1, fonts.FAL_big)
            if getKeyState('mouse1') and notRoledPlayers.click+200 <= getTickCount() then
                notRoledPlayers.click = getTickCount()
                triggerServerEvent('authority -> goto', localPlayer, localPlayer, 'goto', getElementData(notRoledPlayers.player, 'playerid'))
            end
        else
            dxDrawText('', x+w-65, y+h-55, 0, 0, tocolor(150, 150, 150, alpha), 1, fonts.FAL_big)
        end

        local x = x - 75

        if isInBox(x+w-65, y+h-55, 25, 25) then
            dxDrawText('', x+w-65, y+h-55, 0, 0, tocolor(30, 100, 150, alpha), 1, fonts.FAL_big)
            if getKeyState('mouse1') and notRoledPlayers.click+200 <= getTickCount() then
                notRoledPlayers.click = getTickCount()
                if not getElementData(localPlayer, "reconQuery") then
                    triggerServerEvent('authority -> recon', localPlayer, localPlayer, 'recon', getElementData(notRoledPlayers.player, 'playerid'))
                else
                    triggerServerEvent('authority -> recon', localPlayer, localPlayer, 'recon')
                end
            end
        else
            dxDrawText('', x+w-65, y+h-55, 0, 0, tocolor(150, 150, 150, alpha), 1, fonts.FAL_big)
        end

        local x = x - 75

        if isInBox(x+w-65, y+h-55, 25, 25) then
            dxDrawText('', x+w-65, y+h-55, 0, 0, tocolor(30, 100, 150, alpha), 1, fonts.FAL_big)
            if getKeyState('mouse1') and notRoledPlayers.click+200 <= getTickCount() then
                notRoledPlayers.click = getTickCount()
                triggerServerEvent('authority -> gethere', localPlayer, localPlayer, 'gethere', getElementData(notRoledPlayers.player, 'playerid'))
            end
        else
            dxDrawText('', x+w-65, y+h-55, 0, 0, tocolor(150, 150, 150, alpha), 1, fonts.FAL_big)
        end

    end

end

local feedbackTarget = nil
local click = 0

addEvent('role.takeFeedback', true)
addEventHandler('role.takeFeedback', root, function(target)
    feedbackTarget = target
end)

addEventHandler('onClientRender', root, function()
    if feedbackTarget then
        local starsCount = 5
        local boxSize = 64
        local starIcon = ''
        local startX = screen.x / 2 - (boxSize * starsCount) / 2
        local startY = screen.y - boxSize - 30

        dxDrawText(getPlayerName(feedbackTarget):gsub('_', ' ') .. ' isimli yetkiliye oy ver', startX, startY - 30, 0, 0, tocolor(255, 255, 255, 255), 1, fonts.regular, 'left', 'top', false, false, false, true)

        for i = 1, starsCount do
            local x, y = startX + (i - 1) * boxSize, startY

            local hover = isInBox(x, y, boxSize, boxSize)

            dxDrawRectangle(x, y, boxSize, boxSize, hover and tocolor(0, 0, 0, 190) or tocolor(0, 0, 0, 150))
            dxDrawText(starIcon, x, y, boxSize + x, boxSize + y, tocolor(241, 196, 155), 1, fonts.FAL, 'center', 'center')

            if hover then
                if getKeyState('mouse1') and click + 200 <= getTickCount() then
                    click = getTickCount()
                    triggerServerEvent('role.giveFeedback', resourceRoot, localPlayer, feedbackTarget, i)
                    feedbackTarget = nil
                end
            end
        end
    end
end)