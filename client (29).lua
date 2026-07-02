function clearMemory() local oldGarbage = math.floor(collectgarbage("count")) collectgarbage() outputDebugString(string.lower(getResourceName(getThisResource())).." collected "..oldGarbage-math.floor(collectgarbage("count")).." of "..oldGarbage.."KB") end setTimer(clearMemory, 1800000, 0) addCommandHandler("lag", clearMemory)

local menuToggleCooldown = 0
local MENU_TOGGLE_DELAY = 900 -- ms (750 animasyona uygun)

local screen = Vector2(guiGetScreenSize())
local w, h = 150, -50
local x, y = (screen.x-w)/2, (screen.y-h)/2
local menu = {
    show = false,
    category = 'main',
    click = 0,
    defaultText = 'Lütfen sorununuzu kısa ve anlaşılabilir detaylar ile anlatın.',
    getTick = 0,
    time = 1,
}
local datas = {}
local settings = {
    selected_category = 1,
    currentRow = 0,
    maxShowing = 8,
    rows = {}
}

-- radar
local lastCursorPos = false
local mapDifferencePos = false
local mapMovedPos = false
local lastDifferencePos = false
local mapIsMoving = false
local bigmapZoom = 0.9
local now_time = 0
local radar = {
    currentRow = 0,
    maxShowing = 15,
}

local minimapPosX, minimapPosY = x+270, y-350
local minimapWidth, minimapHeight = 900, 540

local donate = {
    selected_category = 1,
    currentRow = 0,
    maxShowing = 6,
    rows = {},
    selected_item = 'none',
    allowed_stickers = {},
    allowed_animations = {},
    buyable_animations = {},
}

function toggleMenu()
    if getTickCount() - menuToggleCooldown < MENU_TOGGLE_DELAY then
        return
    end
    menuToggleCooldown = getTickCount()
    local logged = getElementData(localPlayer, "loggedin")
    if not (logged == 1) then return end 
    if not menu.show then
        menu.show = true
        menu.click = getTickCount()
        menu.anims = {}
        menu.anims.tick = getTickCount()
        menu.anims.main_tick = getTickCount()
        menu.anims.type = 'open'
        menu.anims.main_type = 'open'
        menu.anims.duration = 750
        reloadPlayerDetails()
        -- showCursor(true)
        guiSetInputEnabled(true)
        setProtectedElementData('toggleHuds', true)
        addEventHandler('onClientRender', root, renderMenu)
        if not menu.reportBox then
            menu.reportBox = guiCreateEdit(-1000,-1000,0,0,'',false)
            guiEditSetMaxLength(menu.reportBox, 300)
        else
            guiSetText(menu.reportBox, '')
        end
        guiBringToFront(menu.reportBox)
        showCursor(true)
        showChat(false)
        donate.allowed_stickers = getElementData(localPlayer, 'custom_icons') or {}
        donate.allowed_animations = getElementData(localPlayer, 'custom_animations') or {}
        donate.allowed_animations['none'] = true
        donate.buyable_animations = exports['al_anims']:getCustomAnimations()
        -- donate.buyable_animations = {}
        triggerServerEvent('menu.donate.refresh', localPlayer, localPlayer)
    else
        -- showCursor(false)
        menu.anims.tick = getTickCount()
        menu.anims.type = 'close'
        menu.anims.main_type = 'close'
        menu.anims.main_tick = getTickCount()
        menu.anims.duration = 250
        guiSetInputEnabled(false)
        showCursor(false)
        showChat(true)
    end
end
bindKey('F1', 'down', toggleMenu)

addCommandHandler('market', 
    function()
        toggleMenu()
        menu.category = 'donate'
    end
)

addCommandHandler('ayarlar', 
    function()
        toggleMenu()
        menu.category = 'settings'
    end
)

addCommandHandler('hud',
    function()
        if not menu.show then
            toggleMenu()
        end
        menu.category = 'settings'
        settings.selected_category = 3
    end
)

addCommandHandler('animpanel', 
    function()
        toggleMenu()
        menu.category = 'settings'
        settings.selected_category = 8
    end
)

bindKey('F2', 'down',
    function()
        toggleMenu()
        menu.category = 'report'
    end
)

addEvent('menu.donate.refresh', true)
addEventHandler('menu.donate.refresh', root, 
    function(argumant, weight)
        balance = 0
        for index, value in pairs(argumant) do
            price = value.ucret:gsub(' TL', '')
            balance = balance + tonumber(price)
        end
        donate.total_buyed_balance = balance
        donate.total_buyed_table = argumant
        menu.total_weights = weight or 0
    end
)

addEvent('account.balance.refresh', true)
addEventHandler('account.balance.refresh', root, 
    function(thePlayer, balance)
        -- outputChatBox(balance)
        -- setElementData(thePlayer, 'account:balance', balance, true)
    end
)

addEventHandler('onClientElementDataChange', getLocalPlayer(), 
    function (theKey, oldValue, newValue)
        if (getElementType(source) == 'player') then
            if (datas[theKey]) then
                reloadPlayerDetails()
            elseif theKey == 'gpsDestination' then
                if newValue then
                    radar.selectionData = {
                        x = newValue[1],
                        y = newValue[2],
                    }
                else
                    radar.selectionData = {}
                end
            end
        end
    end
)

minimapTexture = dxCreateTexture( 'images/map.png')
if minimapTexture then
    dxSetTextureEdge(minimapTexture, 'border', tocolor(0,0,0,5))
end

function reloadPlayerDetails()
    datas['loggedin'] = true
    datas['money'] = formatMoney(getElementData(localPlayer, 'money') or 0)
    datas['playerid'] = getElementData(localPlayer, 'playerid') or -1
    datas['name'] = getPlayerName(localPlayer):gsub('_',' ')
    datas['gameMinutePlayed'] = getElementData(localPlayer, 'gameMinutePlayed') or 0
    datas['gameHoursPlayed'] = getElementData(localPlayer, 'gameHoursPlayed') or 0
    datas['account:bakiye'] = formatMoney(getElementData(localPlayer, 'account:bakiye') or 0)
    datas['account:total:bakiye'] = formatMoney(getElementData(localPlayer, 'account:total:bakiye') or 0)
    datas['vip'] = getElementData(localPlayer, 'vip') or 0
end
reloadPlayerDetails()

local vipColors = {
    [0] = {10,10,10}, 
    [1] = {100,100,50}, 
    [2] = {100,100,100}, 
    [3] = {100,100,10}, 
    [4] = {10,100,100}, 
}

function renderMenu()

    local duration = ( getTickCount( ) - menu.anims.tick ) / menu.anims.duration

    if menu.anims.type == 'open' then
        alpha = interpolateBetween( 15, 0, 0, 240, 0, 0, duration, 'Linear' )
    elseif menu.anims.type == 'close' then
        alpha = interpolateBetween( 240, 0, 0, 15, 0, 0, duration, 'Linear' )
    end

    local duration = ( getTickCount( ) - menu.anims.main_tick ) / menu.anims.duration

    if menu.anims.main_type == 'open' then
        main_alpha = interpolateBetween( 15, 0, 0, 240, 0, 0, duration, 'Linear' )
    elseif menu.anims.main_type == 'close' then
        main_alpha = interpolateBetween( 240, 0, 0, 15, 0, 0, duration, 'Linear' )
        if duration >= 1 then
            removeEventHandler('onClientRender', root, renderMenu)
            menu.show = false
            setProtectedElementData('toggleHuds', false)
            triggerServerEvent('update.custom_hud', localPlayer, localPlayer)
        end
    end
    
    local mainLowAlpha = math.min(main_alpha, 225)
    local lowAlpha = math.min(alpha, 225)

    dxDrawRectangle(0, 0, screen.x, screen.y, tocolor(0,0,0,200))
    
    local x, y = x - 200, y+160
    if menu.category == 'map' then

        x = x + 50
        if isInBox(x-300, y-420, 170, 50) then
            dxDrawText('', x-295, y-412, _, _, tocolor(150,150,150,alpha), 1, fonts.FAL_big)
            dxDrawText('Ana Menü', x-270, y-420, _, _, tocolor(150,150,150,alpha), 1, fonts.sansItalic)
            if getKeyState('mouse1') and menu.click+500 <= getTickCount() then
                menu.click = getTickCount()
                menu.anims.tick = getTickCount()
                menu.anims.type = 'close'
                menu.anims.duration = 500
                setTimer(function()
                    menu.anims.tick = getTickCount()
                    menu.anims.type = 'open'
                    menu.category = 'main'
                end, menu.anims.duration, 1)
            end
        else
            dxDrawText('', x-295, y-412, _, _, tocolor(255,255,255,alpha), 1, fonts.FAL_big)
            dxDrawText('Ana Menü', x-269, y-419, 0, 0, tocolor(vipColors[datas['vip']][1], vipColors[datas['vip']][2], vipColors[datas['vip']][3], alpha), 1, fonts.sansItalic)
            dxDrawText('Ana Menü', x-270, y-420, _, _, tocolor(255,255,255,alpha), 1, fonts.sansItalic)
        end

        -- blip
        if now_time <= getTickCount() then
            now_time = getTickCount()+30
            calculateBlipRadar() 
            movedpos_zoneName = getZoneName(mapPlayerPosX, mapPlayerPosY, 0, false)
        end

        radar.all_count = 0
        radar.rows = Map_blips_radar

        local counter = 0
        for k, value in pairs(Map_blips_radar) do
            if value["blip_name"] then
                if not noBlipRadar[value['blip']] then
                    radar.all_count = radar.all_count + 1
                    if radar.all_count > radar.currentRow and counter < radar.maxShowing then
                        local text_width = dxGetTextWidth(value["blip_name"], 1, fonts.regular)
                        roundedRectangle('blip'..text_width, x-150-text_width, y-350+(counter*30), text_width+35, 25, tocolor(100, 100, 100, alpha), 0, true)
                        if isInBox(x-150-text_width, y-350+(counter*30), text_width+35, 25) then
                            dxDrawImage(x-150-text_width, y-350+(counter*30), text_width+35, 25, 'images/background.png', 0,0,0, tocolor(vipColors[datas['vip']][1], vipColors[datas['vip']][2], vipColors[datas['vip']][3], alpha))
                            if getKeyState('mouse1') and menu.click+500 <= getTickCount() then
                                menu.click = getTickCount()
                                findBestWay(value["blip_x"], value["blip_y"])
                                exports.infobox:addBox('info',value["blip_name"].." isimli yer işaretlendi.")
                            end
                        else
                            dxDrawImage(x-150-text_width, y-350+(counter*30), text_width+35, 25, 'images/background.png', 0,0,0, tocolor(100, 100, 100, alpha))
                        end

                        dxDrawImage(x-143, y-350+(counter*30), 25, 25, 'images/blips/' .. value['blip']..'.png', 0,0,0, tocolor(100, 100, 100, alpha))
                        dxDrawText(value["blip_name"], x, y-350+(counter*30), x-145, 25, tocolor(200,200,200,lowAlpha), 1, fonts.regular, 'right')
                        counter = counter + 1
                    end
                end
            end
        end
        createScrollBar(x-108, y-350, 2, 440, radar.all_count, radar.maxShowing, radar.currentRow, tocolor(76,76,76,alpha), tocolor(vipColors[datas['vip']][1], vipColors[datas['vip']][2], vipColors[datas['vip']][3], alpha))


    else
        
        roundedRectangle('left_background', x-285, y-340, 165, 310, tocolor(150,150,150,mainLowAlpha), 0, true)
        dxDrawImage(x-285, y-340, 165, 310, 'images/background.png', 0,0,0, tocolor(100, 100, 100, main_alpha))

        roundedRectangle('bottom_background', x-285, y-15, 165, 105, tocolor(150,150,150,mainLowAlpha), 0, true)
        dxDrawImage(x-285, y-15, 165, 105, 'images/background.png', 0,0,0, tocolor(vipColors[datas['vip']][1], vipColors[datas['vip']][2], vipColors[datas['vip']][3], main_alpha))
        dxDrawText('', x-247, y-5, 0, 0, tocolor(200,200,200,mainLowAlpha), 1, fonts.FAL_very_ultra_big)
        dxDrawText(datas['vip'], x-212, y+20, 0, 0, tocolor(200,200,200,mainLowAlpha), 1, fonts.medium_very_big)

        if isInBox(x-270, y-330, 150, 35) then
            dxDrawText('', x-270, y-325, 0, 0, tocolor(200,200,200,mainLowAlpha), 1, fonts.FAL)
            dxDrawText('Ana Menu', x-235, y-325, 0, 0, tocolor(200,200,200,mainLowAlpha), 1, fonts.sansItalicLow)
            dxDrawText('', x-150, y-325, 0, 0, tocolor(200,200,200,mainLowAlpha), 1, fonts.FAL)
            if getKeyState('mouse1') and menu.click+500 <= getTickCount() then
                menu.click = getTickCount()
                menu.anims.tick = getTickCount()
                menu.anims.type = 'close'
                menu.anims.duration = 500
                setTimer(function()
                    menu.anims.tick = getTickCount()
                    menu.anims.type = 'open'
                    menu.category = 'main'
                end, menu.anims.duration, 1)
            end
        else
            dxDrawText('', x-270, y-325, 0, 0, tocolor(200,200,200,main_alpha), 1, fonts.FAL)
            dxDrawText('Ana Menu', x-240, y-325, 0, 0, tocolor(200,200,200,main_alpha), 1, fonts.sansItalicLow)
            dxDrawText('', x-150, y-325, 0, 0, tocolor(200,200,200,main_alpha), 1, fonts.FAL)
        end

        local y = y + 50

        if isInBox(x-270, y-330, 150, 35) then
            dxDrawText('', x-270, y-325, 0, 0, tocolor(200,200,200,mainLowAlpha), 1, fonts.FAL)
            dxDrawText('Ayarlar', x-232, y-325, 0, 0, tocolor(200,200,200,mainLowAlpha), 1, fonts.sansItalicLow)
            dxDrawText('', x-150, y-325, 0, 0, tocolor(200,200,200,mainLowAlpha), 1, fonts.FAL)
            if getKeyState('mouse1') and menu.click+500 <= getTickCount() then
                menu.click = getTickCount()
                menu.anims.tick = getTickCount()
                menu.anims.type = 'close'
                menu.anims.duration = 500
                setTimer(function()
                    menu.anims.tick = getTickCount()
                    menu.anims.type = 'open'
                    menu.category = 'settings'
                end, menu.anims.duration, 1)
            end
        else
            dxDrawText('', x-270, y-325, 0, 0, tocolor(200,200,200,main_alpha), 1, fonts.FAL)
            dxDrawText('Ayarlar', x-235, y-325, 0, 0, tocolor(200,200,200,main_alpha), 1, fonts.sansItalicLow)
            dxDrawText('', x-150, y-325, 0, 0, tocolor(200,200,200,main_alpha), 1, fonts.FAL)
        end
            
        local y = y + 50

        if isInBox(x-270, y-330, 150, 35) then
            dxDrawText('', x-270, y-325, 0, 0, tocolor(200,200,200,mainLowAlpha), 1, fonts.FAL)
            dxDrawText('Harita', x-232, y-325, 0, 0, tocolor(200,200,200,mainLowAlpha), 1, fonts.sansItalicLow)
            dxDrawText('', x-150, y-325, 0, 0, tocolor(200,200,200,mainLowAlpha), 1, fonts.FAL)
            if getKeyState('mouse1') and menu.click+500 <= getTickCount() then
                menu.click = getTickCount()
                menu.anims.tick = getTickCount()
                menu.anims.type = 'close'
                menu.anims.duration = 500
                setTimer(function()
                    menu.anims.tick = getTickCount()
                    menu.anims.type = 'open'
                    menu.category = 'map'
                end, menu.anims.duration, 1)
            end
        else
            dxDrawText('', x-270, y-325, 0, 0, tocolor(200,200,200,main_alpha), 1, fonts.FAL)
            dxDrawText('Harita', x-235, y-325, 0, 0, tocolor(200,200,200,main_alpha), 1, fonts.sansItalicLow)
            dxDrawText('', x-150, y-325, 0, 0, tocolor(200,200,200,main_alpha), 1, fonts.FAL)
        end

        local y = y + 50

        if isInBox(x-270, y-330, 150, 35) then
            dxDrawText('', x-270, y-325, 0, 0, tocolor(200,200,200,mainLowAlpha), 1, fonts.FAL)
            dxDrawText('Raporla', x-232, y-325, 0, 0, tocolor(200,200,200,mainLowAlpha), 1, fonts.sansItalicLow)
            dxDrawText('', x-150, y-325, 0, 0, tocolor(200,200,200,mainLowAlpha), 1, fonts.FAL)
            if getKeyState('mouse1') and menu.click+500 <= getTickCount() then
                menu.click = getTickCount()
                menu.anims.tick = getTickCount()
                menu.anims.type = 'close'
                menu.anims.duration = 500
                setTimer(function()
                    menu.anims.tick = getTickCount()
                    menu.anims.type = 'open'
                    menu.category = 'report'
                end, menu.anims.duration, 1)
                guiSetInputEnabled(true)
                if not menu.reportBox then
                    menu.reportBox = guiCreateEdit(-1000,-1000,0,0,'',false)
                    guiEditSetMaxLength(menu.reportBox, 300)
                else
                    guiSetText(menu.reportBox, '')
                end
                guiBringToFront(menu.reportBox)
            end
        else
            dxDrawText('', x-270, y-325, 0, 0, tocolor(200,200,200,main_alpha), 1, fonts.FAL)
            dxDrawText('Raporla', x-235, y-325, 0, 0, tocolor(200,200,200,main_alpha), 1, fonts.sansItalicLow)
            dxDrawText('', x-150, y-325, 0, 0, tocolor(200,200,200,main_alpha), 1, fonts.FAL)
        end
        
        local y = y + 50

        if isInBox(x-270, y-330, 150, 35) then
            dxDrawText('', x-270, y-325, 0, 0, tocolor(200,200,200,mainLowAlpha), 1, fonts.FAL)
            dxDrawText('Market', x-230, y-325, 0, 0, tocolor(200,200,200,mainLowAlpha), 1, fonts.sansItalicLow)
            dxDrawText('', x-150, y-325, 0, 0, tocolor(200,200,200,mainLowAlpha), 1, fonts.FAL)
            if getKeyState('mouse1') and menu.click+500 <= getTickCount() then
                menu.click = getTickCount()
                menu.anims.tick = getTickCount()
                menu.anims.type = 'close'
                menu.anims.duration = 500
                setTimer(function()
                    menu.anims.tick = getTickCount()
                    menu.anims.type = 'open'
                    menu.category = 'donate'
                end, menu.anims.duration, 1)
            end
        else
            dxDrawText('', x-270, y-325, 0, 0, tocolor(200,200,200,main_alpha), 1, fonts.FAL)
            dxDrawText('Market', x-235, y-325, 0, 0, tocolor(200,200,200,main_alpha), 1, fonts.sansItalicLow)
            dxDrawText('', x-150, y-325, 0, 0, tocolor(200,200,200,main_alpha), 1, fonts.FAL)
        end
        
        local y = y + 50

        if isInBox(x-270, y-330, 150, 35) then
            dxDrawText('', x-270, y-325, 0, 0, tocolor(200,200,200,mainLowAlpha), 1, fonts.FAL)
            dxDrawText('Çıkış Yap', x-235, y-325, 0, 0, tocolor(200,200,200,mainLowAlpha), 1, fonts.sansItalicLow)
            dxDrawText('', x-150, y-325, 0, 0, tocolor(200,200,200,mainLowAlpha), 1, fonts.FAL)
            if getKeyState('mouse1') and menu.click+500 <= getTickCount() then
                menu.click = getTickCount()
                menu.anims.tick = getTickCount()
                menu.anims.type = 'close'
                menu.anims.duration = 500
                toggleMenu()
            end
        else
            dxDrawText('', x-270, y-325, 0, 0, tocolor(200,200,200,main_alpha), 1, fonts.FAL)
            dxDrawText('Çıkış Yap', x-237, y-325, 0, 0, tocolor(200,200,200,main_alpha), 1, fonts.sansItalicLow)
            dxDrawText('', x-150, y-325, 0, 0, tocolor(200,200,200,main_alpha), 1, fonts.FAL)
        end

        dxDrawImage(x-310, y-710, 100, 100, 'images/logo.png', 0,0,0, tocolor(200,200,200,main_alpha))
        dxDrawText('ALPHA V4', x-210, y-680, _, _, tocolor(200,200,200,main_alpha), 1, fonts.robotoBold)
        dxDrawText('ROLEPLAY', x-210, y-660, _, _, tocolor(200,200,200,main_alpha), 1, fonts.regular)


    end
        
    y = y + 250

    if menu.category == 'main' then

        local x, y = x+170, y - 5*50-120

        roundedRectangle('top_background', x-250, y-340, 200, 80, tocolor(150,150,150,lowAlpha), 0, true)
        dxDrawImage(x-250, y-340, 200, 80, 'images/background.png', 0,0,0, tocolor(100, 100, 100, alpha))
        dxDrawText('karakter', x-155, y-325, x-150, 0, tocolor(200,200,200,alpha), 1, fonts.regular, 'center')
        dxDrawText(datas['name']..'('..datas['playerid']..')', x-155, y-298, x-150, 0, tocolor(200,200,200,alpha), 1, fonts.robotoBold, 'center')
    
        local x = x + 210
        roundedRectangle('top_background', x-250, y-340, 200, 80, tocolor(150,150,150,lowAlpha))
        dxDrawImage(x-250, y-340, 200, 80, 'images/background.png', 0,0,0, tocolor(100, 100, 100, alpha))
        dxDrawText('cüzdan', x-155, y-325, x-150, 0, tocolor(200,200,200,alpha), 1, fonts.regular, 'center')
        dxDrawText(datas['money']..'₺', x-155, y-298, x-150, 0, tocolor(200,200,200,alpha), 1, fonts.robotoBold, 'center')
    
        local x = x + 210
        roundedRectangle('top_background', x-250, y-340, 200, 80, tocolor(150,150,150,lowAlpha))
        dxDrawImage(x-250, y-340, 200, 80, 'images/background.png', 0,0,0, tocolor(100, 100, 100, alpha))
        dxDrawText('oyuncular', x-155, y-325, x-150, 0, tocolor(200,200,200,alpha), 1, fonts.regular, 'center')
        dxDrawText(#getElementsByType('player')..'/500', x-155, y-298, x-150, 0, tocolor(200,200,200,alpha), 1, fonts.robotoBold, 'center')
    
        local x = x + 210
        roundedRectangle('top_background', x-250, y-340, 200, 80, tocolor(150,150,150,lowAlpha))
        dxDrawImage(x-250, y-340, 200, 80, 'images/background.png', 0,0,0, tocolor(100, 100, 100, alpha))
        dxDrawText('aktif süre', x-155, y-325, x-150, 0, tocolor(200,200,200,alpha), 1, fonts.regular, 'center')
        dxDrawText(secondsToMinutes(datas['gameHoursPlayed'])..':'..datas['gameMinutePlayed'], x-155, y-298, x-150, 0, tocolor(200,200,200,alpha), 1, fonts.robotoBold, 'center')
    
    
        local x, y = x-(4*200)-50, y + 125

        roundedRectangle('main.discord', x-50, y-350, 300, 170, tocolor(100, 100, 100, alpha), 0, true)
        dxDrawImage(x-50, y-350, 300, 170, 'images/background.png', 0,0,0, tocolor(100, 100, 100, alpha))
        dxDrawText('', x-30, y-330, 0, 0, tocolor(200,200,200,lowAlpha), 1, fonts.FAL_ultra_big)
        dxDrawText('Bağlantılar', x+25, y-320, 0, 0, tocolor(200,200,200,lowAlpha), 1, fonts.medium_big)
        dxDrawText('Discord > .gg/alpharoleplay', x-25, y-265, 0, 0, tocolor(200,200,200,lowAlpha), 1, fonts.regular)
        dxDrawText('Youtube > Alpha Medya', x-25, y-245, 0, 0, tocolor(200,200,200,lowAlpha), 1, fonts.regular)
        dxDrawText('Site > mtaalpharoleplay.com', x-25, y-225, 0, 0, tocolor(200,200,200,lowAlpha), 1, fonts.regular)

        roundedRectangle('main.shop', x-50, y-160, 300, 250, tocolor(100, 100, 100, alpha), 0, true)
        if isInBox(x-50, y-160, 300, 250) then
            dxDrawImage(x-50, y-160, 300, 250, 'images/background.png', 0,0,0, tocolor(35, 100, 35, lowAlpha))
            if getKeyState('mouse1') and menu.click+500 <= getTickCount() then
                menu.click = getTickCount()
                menu.anims.tick = getTickCount()
                menu.anims.type = 'close'
                menu.anims.duration = 500
                setTimer(function()
                    menu.anims.tick = getTickCount()
                    menu.anims.type = 'open'
                    menu.category = 'donate'
                    donate.currentRow = 0
                    donate.maxShowing = 8
                    donate.selected_item = 'none'
                    donate.selected_category = 1
                    if donate.selected_category == 1 then
                        donate.maxShowing = 6
                    end
                end, menu.anims.duration, 1)
            end
        else
            dxDrawImage(x-50, y-160, 300, 250, 'images/background.png', 0,0,0, tocolor(100, 100, 100, alpha))
        end
        dxDrawText('', x-30, y-140, 0, 0, tocolor(200,200,200,lowAlpha), 1, fonts.FAL_ultra_big)
        dxDrawText('Market', x+25, y-130, 0, 0, tocolor(200,200,200,lowAlpha), 1, fonts.medium_big)
        dxDrawText('Alışveriş için sitemizden bakiye\nyüklemesi yapabilirsiniz.', x-25, y-75, 0, 0, tocolor(200,200,200,lowAlpha), 1, fonts.regular)
        dxDrawText(''..datas['account:bakiye']..'₺', x+220, y+18, x+220, 0, tocolor(200,200,200,lowAlpha), 1, fonts.medium_very_big, 'right')
        dxDrawText('', x-30, y-10, 0, 0, tocolor(200,200,200,math.min(alpha, 50)), 1, fonts.FAL_very_ultra_big)

        minimapPosX, minimapPosY = x+270, y-350
        minimapZoom = 0.9
        minimapWidth, minimapHeight = 300, 440
        playerPosX, playerPosY, playerPosZ = getElementPosition(localPlayer)
        playerArrowSize = 25 * minimapZoom
        playerArrowHalfSize = playerArrowSize / 2 
        minimapCenterX = minimapPosX + minimapWidth / 2
        minimapCenterY = minimapPosY + minimapHeight / 2
        _, _, playerRotation = getElementRotation(localPlayer)

        roundedRectangle('main.character', x+270, y-350, 300, 440, tocolor(100, 100, 100, alpha), 0, true)

        if isInBox(minimapPosX, minimapPosY, minimapWidth, minimapHeight) then
            dxDrawImageSection(minimapPosX, minimapPosY, minimapWidth, minimapHeight, remapTheSecondWay(playerPosX) - minimapWidth / minimapZoom / 2, remapTheFirstWay(playerPosY) - minimapHeight / minimapZoom / 2, minimapWidth / minimapZoom, minimapHeight / minimapZoom, minimapTexture, 0,0,0, tocolor(100,100,100,alpha))
            dxDrawImage(x+270, y-350, 300, 440, 'images/background.png', 0,0,0, tocolor(100, 35, 35,alpha))
            dxDrawImage(minimapCenterX - playerArrowHalfSize, minimapCenterY - playerArrowHalfSize, playerArrowSize, playerArrowSize, 'images/arrow.png', math.abs(360 - playerRotation),0,0,tocolor(255,255,255,alpha))
            if getKeyState('mouse1') and menu.click+500 <= getTickCount() then
                menu.click = getTickCount()
                menu.anims.tick = getTickCount()
                menu.anims.type = 'close'
                menu.anims.duration = 500
                setTimer(function()
                    menu.anims.tick = getTickCount()
                    menu.anims.type = 'open'
                    menu.category = 'map'
                end, menu.anims.duration, 1)
            end
        else
            dxDrawImageSection(minimapPosX, minimapPosY, minimapWidth, minimapHeight, remapTheSecondWay(playerPosX) - minimapWidth / minimapZoom / 2, remapTheFirstWay(playerPosY) - minimapHeight / minimapZoom / 2, minimapWidth / minimapZoom, minimapHeight / minimapZoom, minimapTexture, 0,0,0, tocolor(100,100,100,lowAlpha))
            dxDrawImage(x+270, y-350, 300, 440, 'images/background.png', 0,0,0, tocolor(100,100,100,alpha))
            dxDrawImage(minimapCenterX - playerArrowHalfSize, minimapCenterY - playerArrowHalfSize, playerArrowSize, playerArrowSize, 'images/arrow.png', math.abs(360 - playerRotation),0,0,tocolor(100,100,100,alpha))
        end

        dxDrawText('', x+290, y-330, 0, 0, tocolor(200,200,200,lowAlpha), 1, fonts.FAL_ultra_big)

        roundedRectangle('main.cash', x+590, y-350, 300, 220, tocolor(100, 100, 100, alpha), 0, true)
        if isInBox(x+590, y-350, 300, 220) then
            dxDrawImage(x+590, y-350, 300, 220, 'images/background.png', 0,0,0, tocolor(35, 100, 100, lowAlpha))
            dxDrawText('', x+610, y-330, 0, 0, tocolor(200,200,200,lowAlpha), 1, fonts.FAL_ultra_big)
        else
            dxDrawImage(x+590, y-350, 300, 220, 'images/background.png', 0,0,0, tocolor(100, 100, 100, alpha))
            dxDrawText('', x+610, y-330, 0, 0, tocolor(200,200,200,lowAlpha), 1, fonts.FAL_ultra_big)
        end

        dxDrawText('Birliğim', x+675, y-330, 0, 0, tocolor(200,200,200,lowAlpha), 1, fonts.medium_big)
        dxDrawText('Serbest birlik', x+675, y-305, 0, 0, tocolor(200,200,200,lowAlpha), 1, fonts.regular)

        dxDrawText('', x+825, y-225, 0, 0, tocolor(200,200,200,math.min(alpha, 50)), 1, fonts.FAL_very_ultra_big)
        dxDrawText('Yakında...', x+610, y-190, x+610, 0, tocolor(200,200,200,lowAlpha), 1, fonts.medium_very_big, 'left')
        dxDrawText('Birliğe buradan girebilirsin.\nBirliksiz yaşayamazsın.', x+610, y-260, 0, 0, tocolor(200,200,200,lowAlpha), 1, fonts.regular)

        roundedRectangle('main.inventory', x+590, y-120, 300, 210, tocolor(100, 100, 100, alpha), 0, true)
        if isInBox(x+590, y-120, 300, 210) then
            dxDrawImage(x+590, y-120, 300, 210, 'images/background.png', 0,0,0, tocolor(15, 15, 15, alpha))
        else
            dxDrawImage(x+590, y-120, 300, 210, 'images/background.png', 0,0,0, tocolor(100, 100, 100, alpha))
        end
        dxDrawText('', x+610, y-100, 0, 0, tocolor(200,200,200,lowAlpha), 1, fonts.FAL_ultra_big)

        dxDrawText('Envanter', x+660, y-87, 0, 0, tocolor(200,200,200,lowAlpha), 1, fonts.medium_big)
        dxDrawText('', x+790, y, 0, 0, tocolor(200,200,200,math.min(alpha, 50)), 1, fonts.FAL_very_ultra_big)

        dxDrawText('Envanterinize ulaşmanın hızlı yolu.', x+610, y-35, 0, 0, tocolor(200,200,200,lowAlpha), 1, fonts.regular)
        if menu.total_weights then
            -- dxDrawText(menu.total_weights..'', x+610, y+30, x+610, 0, tocolor(200,200,200,lowAlpha), 1, fonts.medium_very_big, 'left')
            dxDrawText('Yakında...', x+610, y+30, x+610, 0, tocolor(200,200,200,lowAlpha), 1, fonts.medium_very_big, 'left')
        end
    elseif menu.category == 'settings' then


        local x, y = x, y - 100
        roundedRectangle('upper_background', x-100, y-590, 900, 80, tocolor(150,150,150,lowAlpha), 0, true)
        dxDrawImage(x-100, y-590, 900, 80, 'images/background.png', 0,0,0, tocolor(100, 100, 100, alpha))
        dxDrawText('Oyun Ayarları', x-84, y-584, _, _, tocolor(vipColors[datas['vip']][1], vipColors[datas['vip']][2], vipColors[datas['vip']][3], alpha), 1, fonts.sansItalic)
        dxDrawText('Oyun Ayarları', x-85, y-585, _, _, tocolor(255,255,255,lowAlpha), 1, fonts.sansItalic)
        dxDrawText('İstediğiniz ayarlarınızı kendi dilediğiniz gibi değiştirebilirsiniz.', x-85, y-545, _, _, tocolor(255,255,255,lowAlpha), 1, fonts.sansItalicLow)

        local x = x - 110
        for i=1, #settings_category do
            if isInBox(x-100+(i*110), y-490, 100, 35) then
                if getKeyState('mouse1') and menu.click+500 <= getTickCount() then
                    menu.click = getTickCount()
                    menu.anims.tick = getTickCount()
                    menu.anims.type = 'close'
                    menu.anims.duration = 500
                    setTimer(function()
                        menu.anims.tick = getTickCount()
                        menu.anims.type = 'open'
                        settings.selected_category = i
                    end, menu.anims.duration, 1)
                    settings.currentRow = 0
                end
            end
            if settings.selected_category == i then
                dxDrawImage(x-100+(i*110), y-489, 100, 35, 'images/background.png', 0,0,0, tocolor(vipColors[datas['vip']][1], vipColors[datas['vip']][2], vipColors[datas['vip']][3], alpha))
            else
                dxDrawImage(x-100+(i*110), y-489, 100, 35, 'images/background.png', 0,0,0, tocolor(100, 100, 100, alpha))
            end
            roundedRectangle('settings_main_background', x-100+(i*110), y-490, 100, 35, tocolor(150,150,150,lowAlpha), 0, true)
            dxDrawText(settings_category[i], x-50+(i*110), y-485, x-50+(i*110), 35, tocolor(200,200,200,alpha), 1, fonts.regular, 'center')
        end

        local y = y + 155
        local counter = 0
        if settings.selected_category == 1 then -- game
            settings.rows = game_settings
            for index, value in ipairs(game_settings) do
                if index > settings.currentRow and counter < settings.maxShowing then
                    roundedRectangle('main.settings.background', x+10, y-590+(counter*50), 900, 40, tocolor(150,150,150,lowAlpha), 0, true)
                    if isInBox(x+10, y-590+(counter*50), 900, 40) then
                        dxDrawImage(x+10, y-590+(counter*50), 900, 40, 'images/background.png', 0,0,0, tocolor(100, 100, 100, alpha))
                        if getKeyState('mouse1') and menu.click+200 <= getTickCount() then
                            menu.click = getTickCount()
                            value[2] = value[2] == 'deactive' and 'active' or 'deactive'
                            loadstring(value[3])()
                            saveLoadXml(value[4], value[2])
                        end
                    else
                        if value[2] == 'active' then
                            dxDrawImage(x+10, y-590+(counter*50), 900, 40, 'images/background.png', 0,0,0, tocolor(25, 100, 25, alpha))
                        else
                            dxDrawImage(x+10, y-590+(counter*50), 900, 40, 'images/background.png', 0,0,0, tocolor(100, 25, 25, alpha))
                        end
                    end
                    dxDrawText(value[1], x+20, y-583+(counter*50), _, _, tocolor(200,200,200,alpha), 1, fonts.regular)
                    dxDrawText(value[2] == 'active' and '' or '', x+880, y-580+(counter*50), _, _, tocolor(200,200,200,alpha), 1, fonts.FAL)
                    counter = counter + 1
                end
            end
            createScrollBar(x+920, y-583, 2, 380, #game_settings, settings.maxShowing, settings.currentRow, tocolor(76,76,76,alpha), tocolor(vipColors[datas['vip']][1], vipColors[datas['vip']][2], vipColors[datas['vip']][3], alpha))

        elseif settings.selected_category == 2 then -- nametag


            roundedRectangle('main.nametag.showroom', x+470, y-590, 400, 310, tocolor(150,150,150,lowAlpha), 0, true)
            dxDrawText('Önizleme', x+489, y-574, _, _, tocolor(vipColors[datas['vip']][1], vipColors[datas['vip']][2], vipColors[datas['vip']][3], alpha), 1, fonts.sansItalic)
            dxDrawText('Önizleme', x+490, y-575, _, _, tocolor(255,255,255,lowAlpha), 1, fonts.sansItalic)

            metaSettings.nametag_font = tonumber(metaSettings.nametag_font)
            font = nametag_fonts[metaSettings.nametag_font][1]
            name = getPlayerName(localPlayer):gsub('_',' ')..' ('..getElementData(localPlayer, 'playerid')..')'

            local hpx, hpy, hpw, hph, height = x+637, y-430, 52, 6, 13
            if metaSettings.nametag_bar == 'rectangle' then
                dxDrawRectangle(hpx-1, hpy-1, hpw+2, hph+2, tocolor(0,0,0,alpha))
                dxDrawRectangle(hpx-1, hpy-1, hpw+2, hph+2, tocolor(0,0,0,alpha))
                dxDrawRectangle(hpx-0, hpy-0, hpw+0, hph+0, tocolor(15, 15, 15,alpha))
                dxDrawRectangle(hpx+1, hpy+0.7, (50)*(getElementHealth(localPlayer)/100), hph, tocolor(healthColors[metaSettings.nametag_color][1], healthColors[metaSettings.nametag_color][2], healthColors[metaSettings.nametag_color][3],alpha))
            elseif metaSettings.nametag_bar == 'text' then
                name = name..'\nHP: '..healthColors[metaSettings.nametag_color][4]..'%100'
            end

            if font == 'default' or font == 'default-bold' then 
                dxDrawText(name, x+665, y-460, x+665, y-480, tocolor(200,200,200,alpha), 1, font, 'center', 'top', false, false, false, true)
            else
                dxDrawText(name, x+665, y-460, x+665, y-480, tocolor(200,200,200,alpha), 1, exports.el_assets:getFont(font,13), 'center', 'top', false, false, false, true)
            end

            local y = y - 5
   
            dxDrawText('Etiket Türü', x+24, y-584, _, _, tocolor(vipColors[datas['vip']][1], vipColors[datas['vip']][2], vipColors[datas['vip']][3], alpha), 1, fonts.sansItalic)
            dxDrawText('Etiket Türü', x+25, y-585, _, _, tocolor(255,255,255,lowAlpha), 1, fonts.sansItalic)
            dxDrawText('İsminizin yazı veya barlı görüntüsünü değiştirebilirsiniz.', x+25, y-550, _, _, tocolor(150,150,150,lowAlpha), 1, fonts.sansItalicLow)

            local y = y + 30

            if metaSettings.nametag_bar == 'rectangle' then
                dxDrawImage(x+25, y-540, 100, 35, 'images/background.png', 0,0,0, tocolor(25, 100, 25, alpha))
            else
                dxDrawImage(x+25, y-540, 100, 35, 'images/background.png', 0,0,0, tocolor(100, 25, 25, alpha))
            end
            roundedRectangle('settings_main_background', x+25, y-540, 100, 35, tocolor(150,150,150,lowAlpha), 0, true)
            if isInBox(x+25, y-540, 100, 35) then
                if getKeyState('mouse1') and menu.click+200 <= getTickCount() then
                    menu.click = getTickCount()
                    metaSettings.nametag_bar = 'rectangle'
                    setElementData(localPlayer, 'interface.nametagBar', metaSettings.nametag_bar)
                    saveLoadXml('nametag_bar', metaSettings.nametag_bar)
                end
            end
            dxDrawText('Bar', x+75, y-535, x+75, 35, tocolor(200,200,200,alpha), 1, fonts.regular, 'center')

            local x = x + 110

            if metaSettings.nametag_bar == 'text' then
                dxDrawImage(x+25, y-540, 100, 35, 'images/background.png', 0,0,0, tocolor(25, 100, 25, alpha))
            else
                dxDrawImage(x+25, y-540, 100, 35, 'images/background.png', 0,0,0, tocolor(100, 25, 25, alpha))
            end
            roundedRectangle('settings_main_background', x+25, y-540, 100, 35, tocolor(150,150,150,lowAlpha), 0, true)
            if isInBox(x+25, y-540, 100, 35) then
                if getKeyState('mouse1') and menu.click+200 <= getTickCount() then
                    menu.click = getTickCount()
                    metaSettings.nametag_bar = 'text'
                    setElementData(localPlayer, 'interface.nametagBar', metaSettings.nametag_bar)
                    saveLoadXml('nametag_bar', metaSettings.nametag_bar)
                end
            end
            dxDrawText('Yazı', x+75, y-535, x+75, 35, tocolor(200,200,200,alpha), 1, fonts.regular, 'center')

            local x = x + 110

            if metaSettings.nametag_bar == 'none' then
                dxDrawImage(x+25, y-540, 100, 35, 'images/background.png', 0,0,0, tocolor(25, 100, 25, alpha))
            else
                dxDrawImage(x+25, y-540, 100, 35, 'images/background.png', 0,0,0, tocolor(100, 25, 25, alpha))
            end
            roundedRectangle('settings_main_background', x+25, y-540, 100, 35, tocolor(150,150,150,lowAlpha), 0, true)
            if isInBox(x+25, y-540, 100, 35) then
                if getKeyState('mouse1') and menu.click+200 <= getTickCount() then
                    menu.click = getTickCount()
                    metaSettings.nametag_bar = 'none'
                    setElementData(localPlayer, 'interface.nametagBar', metaSettings.nametag_bar)
                    saveLoadXml('nametag_bar', metaSettings.nametag_bar)
                end
            end
            dxDrawText('Boş', x+75, y-535, x+75, 35, tocolor(200,200,200,alpha), 1, fonts.regular, 'center')

            local x, y = x - 220, y + 100

            dxDrawText('Yazı Stili ('..metaSettings.nametag_font..'/'..#nametag_fonts..')', x+24, y-584, _, _, tocolor(vipColors[datas['vip']][1], vipColors[datas['vip']][2], vipColors[datas['vip']][3], alpha), 1, fonts.sansItalic)
            dxDrawText('Yazı Stili ('..metaSettings.nametag_font..'/'..#nametag_fonts..')', x+25, y-585, _, _, tocolor(255,255,255,lowAlpha), 1, fonts.sansItalic)
            dxDrawText('İsimlerin yazı fontunu kendi ekranınıza göre ayarlayın.', x+25, y-550, _, _, tocolor(150,150,150,lowAlpha), 1, fonts.sansItalicLow)

            dxDrawImage(x+25, y-510, 250, 35, 'images/background.png', 0,0,0, tocolor(100, 100, 25, alpha))
            roundedRectangle('settings_nametag_font_background', x+25, y-510, 250, 35, tocolor(150,150,150,lowAlpha), 0, true)
            dxDrawText(nametag_fonts[metaSettings.nametag_font][1], x+145, y-505, x+145, 35, tocolor(200,200,200,alpha), 1, fonts.regular, 'center')

            if isInBox(x+25, y-503, 25, 25) then
                dxDrawText('', x+35, y-503, _, _, tocolor(100,100,100,alpha), 1, fonts.FAL)
                if getKeyState('mouse1') and menu.click+200 <= getTickCount() then
                    menu.click = getTickCount()
                    if metaSettings.nametag_font > 1 then
                        metaSettings.nametag_font = metaSettings.nametag_font - 1
                    else
                        metaSettings.nametag_font = #nametag_fonts
                    end
                    setElementData(localPlayer, 'interface.nametagFont', metaSettings.nametag_font)
                    saveLoadXml('nametag_font', metaSettings.nametag_font)
                end
            else
                dxDrawText('', x+35, y-503, _, _, tocolor(200,200,200,alpha), 1, fonts.FAL)
            end

            local x = x + 220
            if isInBox(x+25, y-503, 25, 25) then
                dxDrawText('', x+35, y-503, _, _, tocolor(100,100,100,alpha), 1, fonts.FAL)
                if getKeyState('mouse1') and menu.click+200 <= getTickCount() then
                    menu.click = getTickCount()
                    if metaSettings.nametag_font < #nametag_fonts then
                        metaSettings.nametag_font = metaSettings.nametag_font + 1
                    else
                        metaSettings.nametag_font = 1
                    end
                    setElementData(localPlayer, 'interface.nametagFont', metaSettings.nametag_font)
                    saveLoadXml('nametag_font', metaSettings.nametag_font)
                end
            else
                dxDrawText('', x+35, y-503, _, _, tocolor(200,200,200,alpha), 1, fonts.FAL)
            end


            local x, y = x - 220, y + 135

            dxDrawText('Etiket Rengi', x+24, y-584, _, _, tocolor(vipColors[datas['vip']][1], vipColors[datas['vip']][2], vipColors[datas['vip']][3], alpha), 1, fonts.sansItalic)
            dxDrawText('Etiket Rengi', x+25, y-585, _, _, tocolor(255,255,255,lowAlpha), 1, fonts.sansItalic)
            dxDrawText('İsimlerin can göstergesinin rengini değiştirir.', x+25, y-550, _, _, tocolor(150,150,150,lowAlpha), 1, fonts.sansItalicLow)

            local x, y = x + 15, y - 20
            local counter = 0
            for index, value in ipairs(nametag_colors) do
                counter = counter + 1

                -- if counter > 4 then
                --     x = x + 110
                --     y = y + 50
                --     counter = 0
                -- end

                if isInBox(x-100+(counter*110), y-490, 100, 35) then
                    if getKeyState('mouse1') and menu.click+200 <= getTickCount() then
                        menu.click = getTickCount()
                        metaSettings.nametag_color = value[2] 
                        setElementData(localPlayer, 'interface.nametagColor', metaSettings.nametag_color)
                        saveLoadXml('nametag_color', metaSettings.nametag_color)
                    end
                end
                if metaSettings.nametag_color == value[2] then
                    roundedRectangle('settings_main_background_s', x-100+(counter*110), y-490, 100, 35, tocolor(150,150,150,lowAlpha), 15, true)
                else
                    dxDrawImage(x-100+(counter*110), y-490, 100, 35, 'images/background.png', 0,0,0, tocolor(value[3][1],value[3][2],value[3][3], alpha))
                    roundedRectangle('settings_main_background', x-100+(counter*110), y-490, 100, 35, tocolor(150,150,150,lowAlpha), 0, true)
                end
                dxDrawText(value[1], x-50+(counter*110), y-485, x-50+(counter*110), 35, tocolor(200,200,200,alpha), 1, fonts.regular, 'center')
            end


            
        elseif settings.selected_category == 3 then -- hud
            settings.rows = huds
            metaSettings.interface_hud = tonumber(metaSettings.interface_hud)
            for index, value in ipairs(huds) do
                if index > settings.currentRow and counter < settings.maxShowing then
                    roundedRectangle('main.hud.background', x+10, y-590+(counter*50), 400, 40, tocolor(150,150,150,lowAlpha), 0, true)
                    if isInBox(x+10, y-590+(counter*50), 400, 40) then
                        dxDrawImage(x+10, y-590+(counter*50), 400, 40, 'images/background.png', 0,0,0, tocolor(100, 100, 100, alpha))
                        if getKeyState('mouse1') and menu.click+200 <= getTickCount() then
                            menu.click = getTickCount()
                            metaSettings.interface_hud = value[2]
                            setElementData(localPlayer, 'interface.hud', value[2])
                            saveLoadXml('interface_hud', metaSettings.interface_hud)
                        end
                    else
                        if value[2] == metaSettings.interface_hud then
                            dxDrawImage(x+10, y-590+(counter*50), 400, 40, 'images/background.png', 0,0,0, tocolor(25, 100, 25, alpha))
                        else
                            dxDrawImage(x+10, y-590+(counter*50), 400, 40, 'images/background.png', 0,0,0, tocolor(100, 25, 25, alpha))
                        end
                    end
                    dxDrawText(value[2] == metaSettings.interface_hud and '' or '', x+380, y-580+(counter*50), _, _, tocolor(200,200,200,alpha), 1, fonts.FAL)
                    dxDrawText(value[1], x+20, y-583+(counter*50), _, _, tocolor(200,200,200,alpha), 1, fonts.regular)
                    counter = counter + 1
                end
            end
            roundedRectangle('main.hud.showroom', x+430, y-590, 400, 375, tocolor(150,150,150,lowAlpha), 0, true)
            dxDrawText('Önizleme', x+450, y-574, _, _, tocolor(vipColors[datas['vip']][1], vipColors[datas['vip']][2], vipColors[datas['vip']][3], alpha), 1, fonts.sansItalic)
            dxDrawText('Önizleme', x+450, y-575, _, _, tocolor(255,255,255,lowAlpha), 1, fonts.sansItalic)
            if metaSettings.interface_hud == 1 then
                dxDrawImage(x+450, y-500, 350, 200, 'images/huds/'..metaSettings.interface_hud..'.png', 0,0,0, tocolor(255, 255, 255, alpha))
            elseif metaSettings.interface_hud == 2 then
                dxDrawImage(x+450, y-500, 350, 200, 'images/huds/'..metaSettings.interface_hud..'.png', 0,0,0, tocolor(255, 255, 255, alpha))
            elseif metaSettings.interface_hud == 3 then
                dxDrawImage(x+450, y-450, 350, 130, 'images/huds/'..metaSettings.interface_hud..'.png', 0,0,0, tocolor(255, 255, 255, alpha))
            elseif metaSettings.interface_hud == 4 then
                dxDrawImage(x+450, y-410, 350, 30, 'images/huds/'..metaSettings.interface_hud..'.png', 0,0,0, tocolor(255, 255, 255, alpha))
            elseif metaSettings.interface_hud == 5 then
                dxDrawImage(x+450, y-470, 350, 160, 'images/huds/'..metaSettings.interface_hud..'.png', 0,0,0, tocolor(255, 255, 255, alpha))
            elseif metaSettings.interface_hud == 6 then
                dxDrawImage(x+450, y-470, 350, 160, 'images/huds/'..metaSettings.interface_hud..'.png', 0,0,0, tocolor(255, 255, 255, alpha))
            elseif metaSettings.interface_hud == 7 then
                dxDrawImage(x+450, y-470, 350, 160, 'images/huds/'..metaSettings.interface_hud..'.png', 0,0,0, tocolor(255, 255, 255, alpha))
            elseif metaSettings.interface_hud == 8 then
                dxDrawImage(x+450, y-470, 350, 160, 'images/huds/'..metaSettings.interface_hud..'.png', 0,0,0, tocolor(255, 255, 255, alpha))
            end

        elseif settings.selected_category == 4 then -- radar
            settings.rows = radars
            metaSettings.interface_radar = tonumber(metaSettings.interface_radar)
            for index, value in ipairs(radars) do
                if index > settings.currentRow and counter < settings.maxShowing then
                    roundedRectangle('main.hud.background', x+10, y-590+(counter*50), 400, 40, tocolor(150,150,150,lowAlpha), 0, true)
                    if isInBox(x+10, y-590+(counter*50), 400, 40) then
                        dxDrawImage(x+10, y-590+(counter*50), 400, 40, 'images/background.png', 0,0,0, tocolor(100, 100, 100, alpha))
                        if getKeyState('mouse1') and menu.click+200 <= getTickCount() then
                            menu.click = getTickCount()
                            metaSettings.interface_radar = value[2]
                            setElementData(localPlayer, 'interface.radar', value[2])
                            saveLoadXml('interface_radar', metaSettings.interface_radar)
                        end
                    else
                        if value[2] == metaSettings.interface_radar then
                            dxDrawImage(x+10, y-590+(counter*50), 400, 40, 'images/background.png', 0,0,0, tocolor(25, 100, 25, alpha))
                        else
                            dxDrawImage(x+10, y-590+(counter*50), 400, 40, 'images/background.png', 0,0,0, tocolor(100, 25, 25, alpha))
                        end
                    end
                    dxDrawText(value[2] == metaSettings.interface_radar and '' or '', x+380, y-580+(counter*50), _, _, tocolor(200,200,200,alpha), 1, fonts.FAL)
                    dxDrawText(value[1], x+20, y-583+(counter*50), _, _, tocolor(200,200,200,alpha), 1, fonts.regular)
                    counter = counter + 1
                end
            end
            roundedRectangle('main.hud.showroom', x+430, y-590, 400, 375, tocolor(150,150,150,lowAlpha), 0, true)
            dxDrawText('Önizleme', x+450, y-574, _, _, tocolor(vipColors[datas['vip']][1], vipColors[datas['vip']][2], vipColors[datas['vip']][3], alpha), 1, fonts.sansItalic)
            dxDrawText('Önizleme', x+450, y-575, _, _, tocolor(255,255,255,lowAlpha), 1, fonts.sansItalic)
            if metaSettings.interface_radar == 1 then
                dxDrawImage(x+450, y-500, 350, 250, 'images/radars/'..metaSettings.interface_radar..'.png', 0,0,0, tocolor(255, 255, 255, alpha))
            elseif metaSettings.interface_radar == 2 then
                dxDrawImage(x+450, y-500, 350, 250, 'images/radars/'..metaSettings.interface_radar..'.png', 0,0,0, tocolor(255, 255, 255, alpha))
            elseif metaSettings.interface_radar == 3 then
                dxDrawImage(x+450, y-500, 350, 250, 'images/radars/'..metaSettings.interface_radar..'.png', 0,0,0, tocolor(255, 255, 255, alpha))
            end
        elseif settings.selected_category == 5 then -- guns
            settings.rows = guns
            metaSettings.interface_weapon = tonumber(metaSettings.interface_weapon)
            for index, value in ipairs(guns) do
                if index > settings.currentRow and counter < settings.maxShowing then
                    roundedRectangle('main.hud.background', x+10, y-590+(counter*50), 400, 40, tocolor(150,150,150,lowAlpha), 0, true)
                    if isInBox(x+10, y-590+(counter*50), 400, 40) then
                        dxDrawImage(x+10, y-590+(counter*50), 400, 40, 'images/background.png', 0,0,0, tocolor(100, 100, 100, alpha))
                        if getKeyState('mouse1') and menu.click+200 <= getTickCount() then
                            menu.click = getTickCount()
                            metaSettings.interface_weapon = value[2]
                            setElementData(localPlayer, 'interface.weapon', value[2])
                            saveLoadXml('interface_weapon', metaSettings.interface_weapon)
                        end
                    else
                        if value[2] == metaSettings.interface_weapon then
                            dxDrawImage(x+10, y-590+(counter*50), 400, 40, 'images/background.png', 0,0,0, tocolor(25, 100, 25, alpha))
                        else
                            dxDrawImage(x+10, y-590+(counter*50), 400, 40, 'images/background.png', 0,0,0, tocolor(100, 25, 25, alpha))
                        end
                    end
                    dxDrawText(value[2] == metaSettings.interface_weapon and '' or '', x+380, y-580+(counter*50), _, _, tocolor(200,200,200,alpha), 1, fonts.FAL)
                    dxDrawText(value[1], x+20, y-583+(counter*50), _, _, tocolor(200,200,200,alpha), 1, fonts.regular)
                    counter = counter + 1
                end
            end
            roundedRectangle('main.hud.showroom', x+430, y-590, 400, 375, tocolor(150,150,150,lowAlpha), 0, true)
            dxDrawText('Önizleme', x+450, y-574, _, _, tocolor(vipColors[datas['vip']][1], vipColors[datas['vip']][2], vipColors[datas['vip']][3], alpha), 1, fonts.sansItalic)
            dxDrawText('Önizleme', x+450, y-575, _, _, tocolor(255,255,255,lowAlpha), 1, fonts.sansItalic)
            if metaSettings.interface_weapon == 1 then
                dxDrawImage(x+560, y-460, 125, 125, 'images/weapons/'..metaSettings.interface_weapon..'.png', 0,0,0, tocolor(255, 255, 255, alpha))
            elseif metaSettings.interface_weapon == 2 then
                dxDrawImage(x+560, y-460, 125, 125, 'images/weapons/'..metaSettings.interface_weapon..'.png', 0,0,0, tocolor(255, 255, 255, alpha))
            elseif metaSettings.interface_weapon == 3 then
                dxDrawImage(x+560, y-460, 125, 125, 'images/weapons/'..metaSettings.interface_weapon..'.png', 0,0,0, tocolor(255, 255, 255, alpha))
            end
        elseif settings.selected_category == 6 then -- guns
            settings.rows = guns
            metaSettings.interface_scoreboard = tonumber(metaSettings.interface_scoreboard)
            for index, value in ipairs(scoreboards) do
                if index > settings.currentRow and counter < settings.maxShowing then
                    roundedRectangle('main.hud.background', x+10, y-590+(counter*50), 400, 40, tocolor(150,150,150,lowAlpha), 0, true)
                    if isInBox(x+10, y-590+(counter*50), 400, 40) then
                        dxDrawImage(x+10, y-590+(counter*50), 400, 40, 'images/background.png', 0,0,0, tocolor(100, 100, 100, alpha))
                        if getKeyState('mouse1') and menu.click+200 <= getTickCount() then
                            menu.click = getTickCount()
                            metaSettings.interface_scoreboard = value[2]
                            setElementData(localPlayer, 'interface.scoreboard', value[2])
                            saveLoadXml('interface_scoreboard', metaSettings.interface_scoreboard)
                        end
                    else
                        if value[2] == metaSettings.interface_scoreboard then
                            dxDrawImage(x+10, y-590+(counter*50), 400, 40, 'images/background.png', 0,0,0, tocolor(25, 100, 25, alpha))
                        else
                            dxDrawImage(x+10, y-590+(counter*50), 400, 40, 'images/background.png', 0,0,0, tocolor(100, 25, 25, alpha))
                        end
                    end
                    dxDrawText(value[2] == metaSettings.interface_scoreboard and '' or '', x+380, y-580+(counter*50), _, _, tocolor(200,200,200,alpha), 1, fonts.FAL)
                    dxDrawText(value[1], x+20, y-583+(counter*50), _, _, tocolor(200,200,200,alpha), 1, fonts.regular)
                    counter = counter + 1
                end
            end
            roundedRectangle('main.hud.showroom', x+430, y-590, 400, 375, tocolor(150,150,150,lowAlpha), 0, true)
            dxDrawText('Önizleme', x+450, y-574, _, _, tocolor(vipColors[datas['vip']][1], vipColors[datas['vip']][2], vipColors[datas['vip']][3], alpha), 1, fonts.sansItalic)
            dxDrawText('Önizleme', x+450, y-575, _, _, tocolor(255,255,255,lowAlpha), 1, fonts.sansItalic)
            if metaSettings.interface_scoreboard == 1 then
                dxDrawImage(x+500, y-520, 250, 280, 'images/scoreboards/'..metaSettings.interface_scoreboard..'.png', 0,0,0, tocolor(255, 255, 255, alpha))
            elseif metaSettings.interface_scoreboard == 2 then
                dxDrawImage(x+455, y-480, 350, 150, 'images/scoreboards/'..metaSettings.interface_scoreboard..'.png', 0,0,0, tocolor(255, 255, 255, alpha))
            end
        elseif settings.selected_category == 7 then -- crosshairs
            settings.rows = crosshairs
            metaSettings.interface_crosshair = tonumber(metaSettings.interface_crosshair)
            for index, value in ipairs(crosshairs) do
                if index > settings.currentRow and counter < settings.maxShowing then
                    roundedRectangle('main.hud.background', x+10, y-590+(counter*50), 400, 40, tocolor(150,150,150,lowAlpha), 0, true)
                    if isInBox(x+10, y-590+(counter*50), 400, 40) then
                        dxDrawImage(x+10, y-590+(counter*50), 400, 40, 'images/background.png', 0,0,0, tocolor(100, 100, 100, alpha))
                        if getKeyState('mouse1') and menu.click+200 <= getTickCount() then
                            menu.click = getTickCount()
                            metaSettings.interface_crosshair = value[2]
                            setElementData(localPlayer, 'interface.crosshair', value[2])
                            executeCommandHandler('cc', value[2])
                            saveLoadXml('interface_crosshair', metaSettings.interface_crosshair)
                        end
                    else
                        if value[2] == metaSettings.interface_crosshair then
                            dxDrawImage(x+10, y-590+(counter*50), 400, 40, 'images/background.png', 0,0,0, tocolor(25, 100, 25, alpha))
                        else
                            dxDrawImage(x+10, y-590+(counter*50), 400, 40, 'images/background.png', 0,0,0, tocolor(100, 25, 25, alpha))
                        end
                    end
                    dxDrawText(value[2] == metaSettings.interface_crosshair and '' or '', x+380, y-580+(counter*50), _, _, tocolor(200,200,200,alpha), 1, fonts.FAL)
                    dxDrawText(value[1], x+20, y-583+(counter*50), _, _, tocolor(200,200,200,alpha), 1, fonts.regular)
                    counter = counter + 1
                end
            end
            roundedRectangle('main.hud.showroom', x+430, y-590, 400, 375, tocolor(150,150,150,lowAlpha), 0, true)
            dxDrawText('Önizleme', x+450, y-574, _, _, tocolor(vipColors[datas['vip']][1], vipColors[datas['vip']][2], vipColors[datas['vip']][3], alpha), 1, fonts.sansItalic)
            dxDrawText('Önizleme', x+450, y-575, _, _, tocolor(255,255,255,lowAlpha), 1, fonts.sansItalic)
            
            dxDrawImage(x+730, y-320, 75, 75, ':crosshair/crosshairs/'..metaSettings.interface_crosshair..'.png', 0,0,0, tocolor(255, 255, 255, alpha))

        elseif settings.selected_category == 8 then -- animations

            settings.all_count = 0
            settings.rows = donate.allowed_animations
            anims_list = donate.buyable_animations
            using_animation = getElementData(localPlayer, 'custom_using') or false

            for index, value in pairs(settings.rows) do
                if (index == 'none') or (anims_list[index] and anims_list[index][2] == true and anims_list[index].disabled == 0) then
                    settings.all_count = settings.all_count + 1
                    if settings.all_count > settings.currentRow and counter < settings.maxShowing then
                        roundedRectangle('main.donate.background', x+10, y-590+(counter*50), 900, 40, tocolor(150,150,150,lowAlpha), 0, true)

                        if isInBox(x+10, y-590+(counter*50), 900, 40) then
                            dxDrawImage(x+10, y-590+(counter*50), 900, 40, 'images/background.png', 0,0,0, tocolor(125, 125, 125, alpha))
                            if getKeyState('mouse1') and menu.click+3000 <= getTickCount() then
                                menu.click = getTickCount()
                                if getElementData(localPlayer, 'restrain') == 1 then
                                    exports.infobox:addBox('error', 'Kelepceliyken animasyon kullanamazsin.')
                                elseif index == 'none' then
                                    setElementData(localPlayer, 'custom_using', nil)
                                else
                                    setElementData(localPlayer, 'custom_using', index)
                                end
                            end
                        else
                            if using_animation == index then
                                dxDrawImage(x+10, y-590+(counter*50), 900, 40, 'images/background.png', 0,0,0, tocolor(25, 100, 25, alpha))
                            else
                                dxDrawImage(x+10, y-590+(counter*50), 900, 40, 'images/background.png', 0,0,0, tocolor(100, 25, 25, alpha))
                            end
                        end

                        if index == 'none' then
                            dxDrawText('Animasyonu kaldır', x+20, y-583+(counter*50), _, _, tocolor(255,255,255,alpha), 1, fonts.regular)
                        else
                            dxDrawText(anims_list[index].name..'', x+20, y-583+(counter*50), _, _, tocolor(255,255,255,alpha), 1, fonts.regular)
                            dxDrawText(using_animation == index and '' or '', x+900, y-580+(counter*50), x+900, _, tocolor(150,150,150,alpha), 1, fonts.FAL, 'right')
                        end
                        counter = counter + 1
                    end
                end
            end
            createScrollBar(x+918, y-583, 2, 380, settings.all_count, settings.maxShowing, settings.currentRow, tocolor(76,76,76,alpha), tocolor(vipColors[datas['vip']][1], vipColors[datas['vip']][2], vipColors[datas['vip']][3], alpha))

        end

    elseif menu.category == 'map' then


        local x, y = x-370, y-350

        minimapPosX, minimapPosY = x+270, y-350
        minimapWidth, minimapHeight = 900, 540
        playerPosX, playerPosY, playerPosZ = getElementPosition(localPlayer)
        playerArrowSize = 25 * bigmapZoom
        playerArrowHalfSize = playerArrowSize / 2 
        minimapCenterX = minimapPosX + minimapWidth / 2
        minimapCenterY = minimapPosY + minimapHeight / 2
        _, _, playerRotation = getElementRotation(localPlayer)


        roundedRectangle('main.map', x+270, y-350, minimapWidth, minimapHeight, tocolor(100, 100, 100, alpha), 0, true)

        cursorX, cursorY = getHudCursorPos()
        if cursorX and cursorY then
            cursorX, cursorY = cursorX * screen.x, cursorY * screen.y

            
            if getKeyState('mouse1') and cursorX>= minimapPosX and cursorX<= minimapPosX+minimapWidth and cursorY>= minimapPosY and cursorY<= minimapPosY+minimapHeight then
                if not lastCursorPos then
                    lastCursorPos = {cursorX, cursorY}
                end
                
                if not mapDifferencePos then
                    mapDifferencePos = {0, 0}
                end
                
                if not lastDifferencePos then
                    if not mapMovedPos then
                        lastDifferencePos = {0, 0}
                    else
                        lastDifferencePos = {mapMovedPos[1], mapMovedPos[2]}
                    end
                end
                
                mapDifferencePos = {mapDifferencePos[1] + cursorX - lastCursorPos[1], mapDifferencePos[2] + cursorY - lastCursorPos[2]}
                
                if not mapMovedPos then
                    if math.abs(mapDifferencePos[1]) >= 3 or math.abs(mapDifferencePos[2]) >= 3 then
                        mapMovedPos = {lastDifferencePos[1] - mapDifferencePos[1] / bigmapZoom, lastDifferencePos[2] + mapDifferencePos[2] / bigmapZoom}
                        mapIsMoving = true
                    end
                elseif mapDifferencePos[1] ~= 0 or mapDifferencePos[2] ~= 0 then
                    mapMovedPos = {lastDifferencePos[1] - mapDifferencePos[1] / bigmapZoom, lastDifferencePos[2] + mapDifferencePos[2] / bigmapZoom}
                    mapIsMoving = true
                end
    
                lastCursorPos = {cursorX, cursorY}
            else
                if mapMovedPos then
                    lastDifferencePos = {mapMovedPos[1], mapMovedPos[2]}
                end
                
                lastCursorPos = false
                mapDifferencePos = false
            end
        end

        mapPlayerPosX, mapPlayerPosY = lastMapPosX, lastMapPosY
                
        if mapMovedPos then
            mapPlayerPosX = mapPlayerPosX + mapMovedPos[1]
            mapPlayerPosY = mapPlayerPosY + mapMovedPos[2]
        else
            mapPlayerPosX, mapPlayerPosY = playerPosX, playerPosY
            lastMapPosX, lastMapPosY = mapPlayerPosX, mapPlayerPosY
        end

        dxDrawImage(x+270, y-350, minimapWidth, minimapHeight, 'images/background.png', 0,0,0, tocolor(100,100,100,lowAlpha))

        dxDrawImageSection(minimapPosX, minimapPosY, minimapWidth, minimapHeight, remapTheSecondWay(mapPlayerPosX) - minimapWidth / bigmapZoom / 2, remapTheFirstWay(mapPlayerPosY) - minimapHeight / bigmapZoom / 2, minimapWidth / bigmapZoom, minimapHeight / bigmapZoom, minimapTexture, 0,0,0, tocolor(100,100,100,alpha))


        crossWeight, crossHeight = 256, 256
        dxDrawImage((screen.x - crossWeight)/2+125, (screen.y - crossHeight)/2+5, crossWeight, crossHeight, 'images/cross.png', 0,0,0,tocolor(255,255,255,lowAlpha))


        local blip_hoover = nil
        local blip_count = 0

        for k, value in pairs(Map_blips_radar) do
            local size = (18 / (4 - bigmapZoom) + 3) * 2.25
            local map_x,map_y =  value['blip_x'], value['blip_y']
    
            map_x =  minimapCenterX + (remapTheFirstWay(mapPlayerPosX) - remapTheFirstWay(map_x)) * bigmapZoom
            map_y =  minimapCenterY - (remapTheFirstWay(mapPlayerPosY) - remapTheFirstWay(map_y)) * bigmapZoom
    
            local blip_x = math.max(minimapPosX,math.min(minimapPosX + minimapWidth,map_x))
            local blip_y =  math.max(minimapPosY,math.min(minimapPosY + minimapHeight,map_y))
            
            if value[4] == 'arrow' then
                dxDrawImage(blip_x - size/2, blip_y - size/2, size, size, 'images/arrow.png', math.abs(360 - playerRotation), 0,0, tocolor(255,255,255,alpha))
            else
                dxDrawImage(blip_x - size/2, blip_y - size/2, size, size, 'images/blips/' .. value['blip']..'.png',0,0,0, tocolor(255,255,255,alpha))
                if not noBlipRadar[value['blip']] then
                    blip_count = blip_count + 1
                    -- roundedRectangle('blip'..value["blip_name"], minimapPosX+minimapWidth-45-text_width, minimapPosY+15+(blip_count*30), text_width+30, 25, tocolor(100, 100, 100, alpha), 0, true)
                end

            end


            if isCursorShowing() then
                if value["blip_name"] then
                    local text_width = dxGetTextWidth(value["blip_name"], 1, fonts.regular)
                    width,height = (25/ (4 - bigmapZoom) + 3) * 2.25,(25 / (4 - bigmapZoom) + 3) * 2.25
                    if cursorX > blip_x - width/2 and cursorX < blip_x - width/2+width and cursorY >  blip_y - height/2 and cursorY <  blip_y - height/2+height and value["blip_name"] and value["blip_name"] ~= 'İşaretlenmiş alan' then
                        roundedRectangle('blip'..value["blip_name"], blip_x-text_width/2, blip_y+10, text_width+6, 25, tocolor(0,0,0,alpha), 5)
                        dxDrawText(value["blip_name"], blip_x-text_width/2+3, blip_y+11, _, _, tocolor(200,200,200,alpha), 1, fonts.regular)
                    end	
                end
            end


        end

        dxDrawText(movedpos_zoneName, x+295, y-330, 0, 0, tocolor(vipColors[datas['vip']][1], vipColors[datas['vip']][2], vipColors[datas['vip']][3], alpha), 1, fonts.sansItalic)
        dxDrawText(movedpos_zoneName, x+297, y-332, 0, 0, tocolor(255,255,255,lowAlpha), 1, fonts.sansItalic)

        if mapMovedPos then
            if getKeyState('space') then
                mapMovedPos = false
                lastDifferencePos = false
                setCursorPosition(screen.x/2,screen.y/2)
            end
            -- dxDrawText('Haritayı eski haline çevirmek için `boşluk`', 159, y+201, screen.x, screen.y, tocolor(vipColors[datas['vip']][1], vipColors[datas['vip']][2], vipColors[datas['vip']][3], alpha), 1, fonts.sansItalic, 'center')
            -- dxDrawText('Haritayı eski haline çevirmek için `boşluk`', 160, y+200, screen.x, screen.y, tocolor(255,255,255,lowAlpha), 1, fonts.sansItalic, 'center')
        end

        zoneX = mapPlayerPosX
        zoneY = mapPlayerPosY

        if getKeyState('mouse2') and menu.click+200 <= getTickCount() then
            menu.click = getTickCount()
            if radar.selectionData and radar.selectionData.x and radar.selectionData.y then
                if getDistanceBetweenPoints3D(radar.selectionData.x, radar.selectionData.y, 0, zoneX, zoneY, 0) < 25 then
                    radar.selectionData = {}
                    setElementData(localPlayer, 'gpsDestination', nil)
                else
                    findBestWay(zoneX, zoneY)
                    radar.selectionData = {
                        x = zoneX,
                        y = zoneY,
                    }
                end 
            else
                radar.selectionData = {
                    x = zoneX,
                    y = zoneY,
                } 
                findBestWay(zoneX, zoneY)
            end
            exports.infobox:addBox('info', 'İşaretleme yapıldı.')
        end


    elseif menu.category == 'report' then
        

        roundedRectangle('upper_background', x-100, y-590, 900, 80, tocolor(150,150,150,lowAlpha), 0, true)
        dxDrawImage(x-100, y-590, 900, 80, 'images/background.png', 0,0,0, tocolor(100, 100, 100, alpha))

        dxDrawText('Oyuncu Raporlama', x-84, y-584, _, _, tocolor(vipColors[datas['vip']][1], vipColors[datas['vip']][2], vipColors[datas['vip']][3], alpha), 1, fonts.sansItalic)
        dxDrawText('Oyuncu Raporlama', x-85, y-585, _, _, tocolor(255,255,255,lowAlpha), 1, fonts.sansItalic)

        dxDrawText('Lütfen sorununuzu detaylıca anlatınız, kısa olan raporlar kabul edilmeyecektir.', x-85, y-545, _, _, tocolor(255,255,255,lowAlpha), 1, fonts.sansItalicLow)

        local y = y + 100
        roundedRectangle('home_background', x-100, y-590, 900, 330, tocolor(150,150,150,lowAlpha), 0, true)
        if isInBox(x-100, y-590, 900, 250) then
            if getKeyState('mouse1') and menu.click+200 <= getTickCount() then
                menu.click = getTickCount()
                guiBringToFront(menu.reportBox)
                guiSetText(menu.reportBox, '')
                menu.editBoxActive = true
            end
        end
        dxDrawImage(x-100, y-590, 900, 330, 'images/background.png', 0,0,0, tocolor(100, 100, 100, alpha))

        
        caretIndex = guiEditGetCaretIndex(menu.reportBox)
        writeText = guiGetText(menu.reportBox)
        renderText = ''
        specter = ''
        command = ''
        writingCommand = ''

        if isInBox(x-100, y-320, 900, 60) then
            dxDrawImage(x-100, y-320, 900, 60, 'images/background.png', 0,0,0, tocolor(vipColors[datas['vip']][1], vipColors[datas['vip']][2], vipColors[datas['vip']][3], alpha))

            if getKeyState('mouse1') and menu.click+200 <= getTickCount() then
                menu.click = getTickCount()
                if writeText ~= menu.defaultText and writeText ~= '' and writeText ~= ' ' and #writeText > 5 then
                    if not isTimer(menu.timers) then 
                        menu.timers = setTimer(function() end, 1000 * 60 * menu.time, 1)
                        triggerServerEvent('clientSendReport', localPlayer, localPlayer, writeText) 
                        toggleMenu()
                    else
                        exports['infobox']:addBox('error', 'Sadece '..(menu.time)..' dakikada bir rapor gönderebilirsiniz.')
                    end
                else
                    exports['infobox']:addBox('error', 'Lütfen rapor bölümünü detaylı bir hale getirin.')
                end
            end


        else
            dxDrawImage(x-100, y-320, 900, 60, 'images/background.png', 0,0,0, tocolor(100, 100, 100, alpha))
        end
        roundedRectangle('send_background', x-100, y-320, 900, 60, tocolor(150,150,150,lowAlpha), 0, true)
        dxDrawText('Gönder', 95, y-310, screen.x, screen.y, tocolor(255,255,255,lowAlpha), 1, fonts.sansItalic, 'center')

        menu.getTick = menu.getTick + 5
        if menu.getTick >= 370 then
            menu.getTick = 0
            specter = ''
        elseif menu.getTick >= 200 then
            specter = '|'
        end 
    
        for i=1, #writeText do
            local txt = utf8.sub(writeText, i, i)
            renderText = renderText..txt
            if i == caretIndex then
                renderText = renderText..' '..specter
            end
        end


        
        dxDrawText(renderText, x-90, y-580, 1400, 330, tocolor(200,200,200, alpha), 1, fonts.regular, 'left', 'top', false, true, true, false, false)

    elseif menu.category == 'donate_history' then

        local x, y = x, y - 100
        roundedRectangle('upper_background', x-100, y-590, 900, 80, tocolor(150,150,150,lowAlpha), 0, true)
        dxDrawImage(x-100, y-590, 900, 80, 'images/background.png', 0,0,0, tocolor(100, 100, 100, alpha))
        dxDrawText('Market Geçmişi', x-84, y-584, _, _, tocolor(vipColors[datas['vip']][1], vipColors[datas['vip']][2], vipColors[datas['vip']][3], alpha), 1, fonts.sansItalic)
        dxDrawText('Market Geçmişi', x-85, y-585, _, _, tocolor(255,255,255,lowAlpha), 1, fonts.sansItalic)
        dxDrawText('Şimdiye kadar '..datas['account:total:bakiye']..'₺ bakiye yüklemişsiniz ve '..formatMoney(donate.total_buyed_balance)..'₺ alışveriş yapmışsınız.', x-85, y-545, _, _, tocolor(255,255,255,lowAlpha), 1, fonts.sansItalicLow)

        if isInBox(x+750, y-574, 35, 35) then
            dxDrawText('', x+760, y-564, _, _, tocolor(150,150,150,lowAlpha), 1, fonts.FAL_big)
            if getKeyState('mouse1') and menu.click+500 <= getTickCount() then
                menu.click = getTickCount()
                menu.anims.tick = getTickCount()
                menu.anims.type = 'close'
                menu.anims.duration = 500
                setTimer(function()
                    menu.anims.tick = getTickCount()
                    menu.anims.type = 'open'
                    menu.category = 'donate'
                    donate.currentRow = 0
                    donate.maxShowing = 8
                    donate.selected_item = 'none'
                    if donate.selected_category == 1 then
                        donate.maxShowing = 6
                    end
                end, menu.anims.duration, 1)
            end
        else
            dxDrawText('', x+760, y-564, _, _, tocolor(255,255,255,lowAlpha), 1, fonts.FAL_big)
        end

        local x = x - 110
        local y = y + 100
        counter = 0
        donate.all_count = 0
        donate.rows = donate.total_buyed_table
        for index, value in ipairs(donate.total_buyed_table) do
            donate.all_count = donate.all_count + 1
            if donate.all_count > donate.currentRow and counter < donate.maxShowing then
                roundedRectangle('main.donate.background', x+10, y-590+(counter*70), 900, 60, tocolor(150,150,150,lowAlpha), 0, true)
                if isInBox(x+10, y-590+(counter*70), 900, 60) then
                    dxDrawImage(x+10, y-590+(counter*70), 900, 60, 'images/background.png', 0,0,0, tocolor(vipColors[datas['vip']][1], vipColors[datas['vip']][2], vipColors[datas['vip']][3], alpha))
                else
                    dxDrawImage(x+10, y-590+(counter*70), 900, 60, 'images/background.png', 0,0,0, tocolor(25, 25, 25, alpha))
                end
                dxDrawText(value.alinanUrun, x+20, y-583+(counter*70), _, _, tocolor(255,255,255,alpha), 1, fonts.regular)
                dxDrawText(value.tarih, x+20, y-560+(counter*70), _, _, tocolor(150,150,150,alpha), 1, fonts.sansItalicLow)
                dxDrawText(value.ucret, x+900, y-580+(counter*70), x+900, _, tocolor(150,150,150,alpha), 1, fonts.sansItalic, 'right')
                counter = counter + 1
            end
        end
        createScrollBar(x+918, y-583, 2, 450, donate.all_count, donate.maxShowing, donate.currentRow, tocolor(76,76,76,alpha), tocolor(vipColors[datas['vip']][1], vipColors[datas['vip']][2], vipColors[datas['vip']][3], alpha))


    elseif menu.category == 'donate' then


        local x, y = x, y - 100
        roundedRectangle('upper_background', x-100, y-590, 900, 80, tocolor(150,150,150,lowAlpha), 0, true)
        dxDrawImage(x-100, y-590, 900, 80, 'images/background.png', 0,0,0, tocolor(100, 100, 100, alpha))
        dxDrawText('Market '..datas['account:bakiye']..'₺', x-84, y-584, _, _, tocolor(vipColors[datas['vip']][1], vipColors[datas['vip']][2], vipColors[datas['vip']][3], alpha), 1, fonts.sansItalic)
        dxDrawText('Market '..datas['account:bakiye']..'₺', x-85, y-585, _, _, tocolor(255,255,255,lowAlpha), 1, fonts.sansItalic)
        dxDrawText('Market alışverişlerinizi yeni bir görünüm ile daha detaylandırdık ve basitleştirdik.', x-85, y-545, _, _, tocolor(255,255,255,lowAlpha), 1, fonts.sansItalicLow)

        if isInBox(x+740, y-574, 35, 35) then
            dxDrawText('', x+750, y-564, _, _, tocolor(150,150,150,lowAlpha), 1, fonts.FAL_big)
            if getKeyState('mouse1') and menu.click+500 <= getTickCount() then
                menu.click = getTickCount()
                menu.anims.tick = getTickCount()
                menu.anims.type = 'close'
                menu.anims.duration = 500
                setTimer(function()
                    menu.anims.tick = getTickCount()
                    menu.anims.type = 'open'
                    menu.category = 'donate_history'
                    donate.currentRow = 0
                    donate.maxShowing = 7
                end, menu.anims.duration, 1)
            end
        else
            dxDrawText('', x+750, y-564, _, _, tocolor(255,255,255,lowAlpha), 1, fonts.FAL_big)
        end

        local x = x - 110
        for i=1, #donate_category do
            if isInBox(x-100+(i*110), y-490, 100, 35) then
                if getKeyState('mouse1') and menu.click+500 <= getTickCount() then
                    menu.click = getTickCount()
                    menu.anims.tick = getTickCount()
                    menu.anims.type = 'close'
                    menu.anims.duration = 500
                    setTimer(function()
                        menu.anims.tick = getTickCount()
                        menu.anims.type = 'open'
                        donate.selected_category = i
                        donate.currentRow = 0
                        donate.maxShowing = 8
                        donate.selected_item = 'none'
                        if i == 1 then
                            donate.maxShowing = 6
                        end
                    end, menu.anims.duration, 1)
                end
            end
            if donate.selected_category == i then
                dxDrawImage(x-100+(i*110), y-489, 100, 35, 'images/background.png', 0,0,0, tocolor(vipColors[datas['vip']][1], vipColors[datas['vip']][2], vipColors[datas['vip']][3], alpha))
            else
                dxDrawImage(x-100+(i*110), y-489, 100, 35, 'images/background.png', 0,0,0, tocolor(100, 100, 100, alpha))
            end
            roundedRectangle('settings_main_background', x-100+(i*110), y-490, 100, 35, tocolor(150,150,150,lowAlpha), 0, true)
            dxDrawText(donate_category[i], x-50+(i*110), y-485, x-50+(i*110), 35, tocolor(200,200,200,alpha), 1, fonts.regular, 'center')
        end

        local counter = 0
        local y = y + 155
            
        if donate.selected_category == 1 then

            donate.rows = personel_features
            for index, value in ipairs(personel_features) do
                if index > donate.currentRow and counter < donate.maxShowing then
                    roundedRectangle('main.donate.background', x+10, y-590+(counter*70), 900, 60, tocolor(150,150,150,lowAlpha), 0, true)
                    if isInBox(x+10, y-590+(counter*70), 900, 60) then
                        dxDrawImage(x+10, y-590+(counter*70), 900, 60, 'images/background.png', 0,0,0, tocolor(vipColors[datas['vip']][1], vipColors[datas['vip']][2], vipColors[datas['vip']][3], alpha))
                        if getKeyState('mouse1') and menu.click+200 <= getTickCount() then
                            menu.click = getTickCount()
                            menu.anims.tick = getTickCount()
                            menu.anims.type = 'close'
                            menu.anims.main_type = 'close'
                            menu.anims.main_tick = getTickCount()
                            menu.anims.duration = 250

                            donate.buy_question = {
                                category = donate.selected_category,
                                name = value[1],
                                price = value[3],
                                trigger = value[4],
                            }

                            if value[4] == 'removeWeaponBan' then
                                triggerServerEvent('menu.donate.getWeaponBanPrice', localPlayer, localPlayer)
                                return
                            end

                            setTimer(function()
                            
                                donate.anims = {}
                                donate.anims.tick = getTickCount()
                                donate.anims.type = 'open'
                                donate.anims.duration = 250
                                addEventHandler('onClientRender', root, buyDonateMenu)
                                guiSetText(menu.reportBox, '')
                            end, menu.anims.duration, 1)

                        end
                    else
                        dxDrawImage(x+10, y-590+(counter*70), 900, 60, 'images/background.png', 0,0,0, tocolor(25, 25, 25, alpha))
                    end
                    dxDrawText(value[1], x+20, y-583+(counter*70), _, _, tocolor(255,255,255,alpha), 1, fonts.regular)
                    dxDrawText(value[2], x+20, y-560+(counter*70), _, _, tocolor(150,150,150,alpha), 1, fonts.sansItalicLow)
                    dxDrawText(value[3]..'₺', x+900, y-580+(counter*70), x+900, _, tocolor(150,150,150,alpha), 1, fonts.sansItalic, 'right')
                    counter = counter + 1
                end
            end
            createScrollBar(x+920, y-583, 2, 380, #personel_features, donate.maxShowing, donate.currentRow, tocolor(76,76,76,alpha), tocolor(vipColors[datas['vip']][1], vipColors[datas['vip']][2], vipColors[datas['vip']][3], alpha))

        elseif donate.selected_category == 2 or donate.selected_category == 3 or donate.selected_category == 4 or donate.selected_category == 5 or donate.selected_category == 7 or donate.selected_category == 8 or donate.selected_category == 9 then

            if donate.selected_category == 2 then
                donate.rows = donate_vehicles
                donate.images_directory = 'vehicles'
                donate.selected_gta_id = 4
                donate.selected_balance = 3
            elseif donate.selected_category == 3 then
                donate.rows = donate_skins
                donate.images_directory = 'skins'
                donate.selected_gta_id = 2
                donate.selected_balance = 3
            elseif donate.selected_category == 4 then
                donate.rows = donate_weapons
                donate.images_directory = 'weapons'
                donate.selected_gta_id = 2
                donate.selected_balance = 3
            elseif donate.selected_category == 5 then
                donate.rows = donate_bandanas
                donate.images_directory = 'bandana'
                donate.selected_gta_id = 3
                donate.selected_balance = 2
            elseif donate.selected_category == 7 then
                donate.rows = donate_headlights
                donate.images_directory = 'headlights'
                donate.selected_gta_id = 3
                donate.selected_balance = 2
            elseif donate.selected_category == 8 then
                donate.rows = donate_icons

                for index, value in ipairs(donate.rows) do
                    for sticker_index, sticker_value in ipairs(donate.allowed_stickers) do
                        if value[3] == sticker_value then
                            value[2] = '0'
                            value[4] = true
                        end
                    end
                end

                donate.images_directory = 'icons'
                donate.selected_gta_id = 3
                donate.selected_balance = 2
            elseif donate.selected_category == 9 then
                donate.rows = customVehiclePlates
                donate.images_directory = 'plates'
                donate.selected_gta_id = 3
                donate.selected_balance = 2
            end


            for index, value in ipairs(donate.rows) do
                if index > donate.currentRow and counter < donate.maxShowing then
                    roundedRectangle('main.hud.background', x+10, y-590+(counter*50), 400, 40, tocolor(150,150,150,lowAlpha), 0, true)
                    if isInBox(x+10, y-590+(counter*50), 400, 40) then
                        if donate.selected_category == 8 then
                            dxDrawImage(x+10, y-590+(counter*50), 400, 40, 'images/background.png', 0,0,0, tocolor(125, 125, 125, alpha))
                        else
                            dxDrawImage(x+10, y-590+(counter*50), 400, 40, 'images/background.png', 0,0,0, tocolor(vipColors[datas['vip']][1], vipColors[datas['vip']][2], vipColors[datas['vip']][3], alpha))
                        end
                        donate.selected_item = value[donate.selected_gta_id]
                        if getKeyState('mouse1') and menu.click+200 <= getTickCount() then
                            menu.click = getTickCount()
                            menu.anims.tick = getTickCount()
                            menu.anims.type = 'close'
                            menu.anims.main_type = 'close'
                            menu.anims.main_tick = getTickCount()
                            menu.anims.duration = 250

                            donate.buy_question = {
                                category = donate.selected_category,
                                name = value[1],
                                price = value[donate.selected_balance],
                                item = donate.selected_item,
                            }

                            setTimer(function()
                            
                                donate.anims = {}
                                donate.anims.tick = getTickCount()
                                donate.anims.type = 'open'
                                donate.anims.duration = 250
                                addEventHandler('onClientRender', root, buyDonateMenu)
                                guiSetText(menu.reportBox, '')
                            end, menu.anims.duration, 1)

                        end
                    else
                        if donate.selected_category == 8 then
                            if value[4] == false then
                                dxDrawImage(x+10, y-590+(counter*50), 400, 60, 'images/background.png', 0,0,0, tocolor(100, 25, 25, alpha))
                            else
                                dxDrawImage(x+10, y-590+(counter*50), 400, 60, 'images/background.png', 0,0,0, tocolor(25, 100, 25, alpha))
                            end
                        else
                            dxDrawImage(x+10, y-590+(counter*50), 400, 60, 'images/background.png', 0,0,0, tocolor(25, 25, 25, alpha))
                        end
                    end
                    dxDrawText(value[1]..'', x+20, y-583+(counter*50), _, _, tocolor(255,255,255,alpha), 1, fonts.regular)
                    dxDrawText(value[donate.selected_balance]..'₺', x+400, y-590+(counter*50), x+400, _, tocolor(150,150,150,alpha), 1, fonts.sansItalic, 'right')
                    counter = counter + 1
                end
            end
            roundedRectangle('main.hud.showroom', x+430, y-590, 400, 375, tocolor(150,150,150,lowAlpha), 0, true)
            dxDrawText('Önizleme', x+450, y-574, _, _, tocolor(vipColors[datas['vip']][1], vipColors[datas['vip']][2], vipColors[datas['vip']][3], alpha), 1, fonts.sansItalic)
            dxDrawText('Önizleme', x+450, y-575, _, _, tocolor(255,255,255,lowAlpha), 1, fonts.sansItalic)
            
            if donate.selected_category == 2 then -- vehicle
                dxDrawImage(x+450, y-530, 360, 300, 'assets/'..donate.images_directory..'/'..donate.selected_item..'.png', 0,0,0, tocolor(150, 150, 150, alpha))
            elseif donate.selected_category == 3 then -- skin
                dxDrawImage(x+490, y-530, 280, 300, 'assets/'..donate.images_directory..'/'..donate.selected_item..'.png', 0,0,0, tocolor(150, 150, 150, alpha))
            elseif donate.selected_category == 4 then -- weapon
                dxDrawImage(x+490, y-530, 280, 300, 'assets/'..donate.images_directory..'/'..donate.selected_item..'.png', 0,0,0, tocolor(150, 150, 150, alpha))
            elseif donate.selected_category == 5 then -- bandana
                dxDrawImage(x+490, y-530, 280, 300, 'assets/'..donate.images_directory..'/'..donate.selected_item..'.png', 0,0,0, tocolor(150, 150, 150, alpha))
            elseif donate.selected_category == 7 then -- headlight
                dxDrawImage(x+490, y-530, 280, 300, 'assets/'..donate.images_directory..'/'..donate.selected_item..'.png', 0,0,0, tocolor(150, 150, 150, alpha))
            elseif donate.selected_category == 8 then -- icons
                if donate.selected_item == 'none' then
                    dxDrawImage(x+490, y-530, 280, 300, 'assets/weapons/none.png', 0,0,0, tocolor(150, 150, 150, alpha))
                else
                    dxDrawImage(x+550, y-470, 150, 150, ':nametag/samp/stickers/s'..donate.selected_item..'.png', 0,0,0, tocolor(150, 150, 150, alpha))
                end
            elseif donate.selected_category == 9 then -- plates
                if donate.selected_item[1] then
                    dxDrawImage(x+490, y-400, 280, 50, ':al_plate/assets/'..donate.selected_item[1]..'.png', 0,0,0, tocolor(150, 150, 150, alpha))
                end
            end

            createScrollBar(x+418, y-583, 2, 380, #donate.rows, donate.maxShowing, donate.currentRow, tocolor(76,76,76,alpha), tocolor(vipColors[datas['vip']][1], vipColors[datas['vip']][2], vipColors[datas['vip']][3], alpha))

        elseif donate.selected_category == 6 then 

                donate.all_count = 0
                donate.rows = donate.buyable_animations


                for index, value in pairs(donate.rows) do
                    if value.price > 0 and value.engine == 1 then
                        donate.all_count = donate.all_count + 1
                        if donate.all_count > donate.currentRow and counter < donate.maxShowing then
                            roundedRectangle('main.donate.background', x+10, y-590+(counter*50), 900, 40, tocolor(150,150,150,lowAlpha), 0, true)
                            if isInBox(x+10, y-590+(counter*50), 900, 40) then
                                dxDrawImage(x+10, y-590+(counter*50), 900, 40, 'images/background.png', 0,0,0, tocolor(125, 125, 125, alpha))
                                if getKeyState('mouse1') and menu.click+200 <= getTickCount() then
                                    menu.click = getTickCount()
                                    menu.anims.tick = getTickCount()
                                    menu.anims.type = 'close'
                                    menu.anims.main_type = 'close'
                                    menu.anims.main_tick = getTickCount()
                                    menu.anims.duration = 250
        
                                    donate.buy_question = {
                                        category = donate.selected_category,
                                        name = value.name,
                                        price = value.price,
                                        item = index,
                                    }
        
                                    setTimer(function()
                                    
                                        donate.anims = {}
                                        donate.anims.tick = getTickCount()
                                        donate.anims.type = 'open'
                                        donate.anims.duration = 250
                                        addEventHandler('onClientRender', root, buyDonateMenu)
                                        guiSetText(menu.reportBox, '')
                                    end, menu.anims.duration, 1)
        
                                end
                            else
                                if donate.allowed_animations[index] then
                                    dxDrawImage(x+10, y-590+(counter*50), 900, 60, 'images/background.png', 0,0,0, tocolor(25, 100, 25, alpha))
                                else
                                    dxDrawImage(x+10, y-590+(counter*50), 900, 60, 'images/background.png', 0,0,0, tocolor(100, 25, 25, alpha))
                                end
                            end

                            dxDrawText(value.name..'', x+20, y-583+(counter*50), _, _, tocolor(255,255,255,alpha), 1, fonts.regular)
                            dxDrawText(value.price..'₺', x+900, y-590+(counter*50), x+900, _, tocolor(150,150,150,alpha), 1, fonts.sansItalic, 'right')
                            counter = counter + 1
                        end
                    end
                end
                createScrollBar(x+918, y-583, 2, 380, donate.all_count, donate.maxShowing, donate.currentRow, tocolor(76,76,76,alpha), tocolor(vipColors[datas['vip']][1], vipColors[datas['vip']][2], vipColors[datas['vip']][3], alpha))

                
        elseif donate.selected_category == 10 then -- offers

            roundedRectangle('main.donate.offer.background', x+10, y-590, 900, 450, tocolor(150,150,150,lowAlpha), 0, true)
            dxDrawImage(x+15, y-585, 890, 440, 'assets/offer.jpg', 0,0,0, tocolor(255,255,255,alpha))


        end

    end

end


function buyDonateMenu()

    local duration = ( getTickCount( ) - donate.anims.tick ) / donate.anims.duration

    if donate.anims.type == 'open' then
        alpha = interpolateBetween( 15, 0, 0, 240, 0, 0, duration, 'Linear' )
    elseif donate.anims.type == 'close' then
        alpha = interpolateBetween( 240, 0, 0, 15, 0, 0, duration, 'Linear' )
        if duration > 1 then
            if donate.anims.render then
                removeEventHandler('onClientRender', root, buyDonateMenu)
            end
        end
    end

    local lowAlpha = math.min(alpha, 225)
    local donateY = -75

    if not donate.buy then 
        dxDrawRectangle(0, 0, screen.x, screen.y, tocolor(0,0,0,lowAlpha))

        dxDrawText('satın alım onaylaması;', 0, donateY-18, screen.x, screen.y, tocolor(255,255,255,lowAlpha), 1, fonts.medium_very_big, 'center', 'center')
        -- dxDrawText('Satın alım onaylaması;', 1, donateY+1, screen.x, screen.y, tocolor(100,25,25,lowAlpha), 1, fonts.sansItalic, 'center', 'center')
        
        dxDrawText(donate.buy_question['name']..' adlı ürünü '..donate.buy_question['price']..'₺`ye alacaksın.', 1, donateY+56, screen.x, screen.y, tocolor(100,25,25,lowAlpha), 1, fonts.regular, 'center', 'center')
        dxDrawText(donate.buy_question['name']..' adlı ürünü '..donate.buy_question['price']..'₺`ye alacaksın.', 0, donateY+55, screen.x, screen.y, tocolor(255,255,255,lowAlpha), 1, fonts.regular, 'center', 'center')

        dxDrawText('Bu bileşeni satın almak istediğine emin misin?', 0, donateY+130, screen.x, screen.y, tocolor(255,255,255,lowAlpha), 1, fonts.sansItalicLow, 'center', 'center')

        
        dxDrawText('Kabul ediyorsanız `onaylıyorum` yazıp `enter`a tıklayın.', 1, donateY+160, screen.x, screen.y-24, tocolor(25,100,25,lowAlpha), 1, fonts.sansItalicLow, 'center', 'bottom')
        dxDrawText('Kabul ediyorsanız `onaylıyorum` yazıp `enter`a tıklayın.', 0, donateY+160, screen.x, screen.y-25, tocolor(255,255,255,lowAlpha), 1, fonts.sansItalicLow, 'center', 'bottom')

        dxDrawText('Çıkmak istiyorsanız `reddediyorum` yazıp `enter`a tıklayın..', 1, donateY+160, screen.x, screen.y-49, tocolor(100, 25, 25,lowAlpha), 1, fonts.sansItalicLow, 'center', 'bottom')
        dxDrawText('Çıkmak istiyorsanız `reddediyorum` yazıp `enter`a tıklayın..', 0, donateY+160, screen.x, screen.y-50, tocolor(255,255,255,lowAlpha), 1, fonts.sansItalicLow, 'center', 'bottom')


        local donateY = donateY - 500
        guiBringToFront(menu.reportBox)
        guiSetInputEnabled(true)
        caretIndex = guiEditGetCaretIndex(menu.reportBox)
        writeText = guiGetText(menu.reportBox)

        if #writeText > 0 then
            
            if string.lower(writeText) == 'onaylıyorum' then
                dxDrawText(writeText, 1, donateY-17, screen.x, screen.y, tocolor(25,255,25,lowAlpha), 1, fonts.medium_very_big, 'center', 'center')
            elseif string.lower(writeText) == 'reddediyorum' then
                dxDrawText(writeText, 1, donateY-17, screen.x, screen.y, tocolor(255,25,25,lowAlpha), 1, fonts.medium_very_big, 'center', 'center')
            end

            dxDrawText(writeText, 0, donateY-18, screen.x, screen.y, tocolor(255,255,255,lowAlpha), 1, fonts.medium_very_big, 'center', 'center')

        end

        if getKeyState('enter') and menu.click+1000 <= getTickCount() then
            menu.click = getTickCount()
            if string.lower(writeText) == 'onaylıyorum' then
                                
                donate.anims = {}
                donate.anims.tick = getTickCount()
                donate.anims.type = 'close'
                donate.anims.duration = 250
                
                if donate.buy_question.trigger == 'changeName' or donate.buy_question.trigger == 'changeUsername' or donate.buy_question.trigger == 'vehiclePlate' or donate.buy_question.trigger == 'craftPowder' or donate.buy_question.trigger == 'phoneNumber' or donate.buy_question.trigger == 'vip1' or donate.buy_question.trigger == 'vip2' or donate.buy_question.trigger == 'vip3' or donate.buy_question.trigger == 'vip4' then
                    donate.buy = {}
                    if donate.buy_question.trigger == 'changeName' then
                       donate.buy.name = 'karakter adını değiştir;'
                    elseif donate.buy_question.trigger == 'changeUsername' then
                        donate.buy.name = 'kullanıcı adını değiştir;'
                    elseif donate.buy_question.trigger == 'vehiclePlate' then
                        donate.buy.name = 'araç plakasını değiştir;'
                    elseif donate.buy_question.trigger == 'craftPowder' then
                        donate.buy.name = 'kaç tane ustalık tozu alacağını gir;'
                    elseif donate.buy_question.trigger == 'phoneNumber' then
                        donate.buy.name = 'kendine özel telefon numaranı oluştur;'
                    elseif donate.buy_question.trigger == 'vip1' or donate.buy_question.trigger == 'vip2' or donate.buy_question.trigger == 'vip3' or donate.buy_question.trigger == 'vip4' then
                        donate.buy.name = 'kaç günlük '..donate.buy_question.trigger..' alacağınızı giriniz;'
                    end

                    guiSetText(menu.reportBox, '')
                    donate.buy.anims = {}
                    donate.buy.anims.tick = getTickCount()
                    donate.buy.anims.type = 'open'
                    donate.buy.anims.duration = 250
                else
                    triggerServerEvent('menu.donate.buy', localPlayer, localPlayer, donate.buy_question)
                    donate.anims = {}
                    donate.anims.tick = getTickCount()
                    donate.anims.type = 'close'
                    donate.anims.duration = 250
                    donate.anims.render = 'close'
                    toggleMenu()      
                end

            elseif string.lower(writeText) == 'reddediyorum' then
                donate.anims = {}
                donate.anims.tick = getTickCount()
                donate.anims.type = 'close'
                donate.anims.duration = 250
                donate.anims.render = 'close'
                toggleMenu()      
            end
        end
    else

        
        local duration = ( getTickCount( ) - donate.buy.anims.tick ) / donate.buy.anims.duration

        if donate.buy.anims.type == 'open' then
            alpha = interpolateBetween( 15, 0, 0, 240, 0, 0, duration, 'Linear' )
        elseif donate.buy.anims.type == 'close' then
            alpha = interpolateBetween( 240, 0, 0, 15, 0, 0, duration, 'Linear' )
        end

        guiBringToFront(menu.reportBox)
        guiSetInputEnabled(true)
        caretIndex = guiEditGetCaretIndex(menu.reportBox)
        writeText = guiGetText(menu.reportBox)

        local lowAlpha = math.min(alpha, 225)
        dxDrawRectangle(0, 0, screen.x, screen.y, tocolor(0,0,0,lowAlpha))
        dxDrawText(donate.buy.name, 0, donateY-18, screen.x, screen.y, tocolor(255,255,255,lowAlpha), 1, fonts.medium_very_big, 'center', 'center')
        
        if donate.buy_question.trigger == 'changeName' then
            dxDrawText('Karakter adınız '..writeText..' olarak değişecek', 1, donateY+56, screen.x, screen.y, tocolor(100,25,25,lowAlpha), 1, fonts.regular, 'center', 'center')
            dxDrawText('Karakter adınız '..writeText..' olarak değişecek', 0, donateY+55, screen.x, screen.y, tocolor(255,255,255,lowAlpha), 1, fonts.regular, 'center', 'center')

            dxDrawText('Bu seçtiğiniz isim bir daha değiştirelemez tekrar satın alınması gerekir istediğine emin misin?', 0, donateY+130, screen.x, screen.y, tocolor(255,255,255,lowAlpha), 1, fonts.sansItalicLow, 'center', 'center')

            dxDrawText('İsminizi yazıp yazıp `enter`a tıklayın.', 1, donateY+160, screen.x, screen.y-24, tocolor(25,100,25,lowAlpha), 1, fonts.sansItalicLow, 'center', 'bottom')
            dxDrawText('İsminizi yazıp yazıp `enter`a tıklayın.', 0, donateY+160, screen.x, screen.y-25, tocolor(255,255,255,lowAlpha), 1, fonts.sansItalicLow, 'center', 'bottom')

            if getKeyState('enter') and menu.click+1000 <= getTickCount() then
                menu.click = getTickCount()
                if #writeText < 6 then
                    exports.infobox:addBox('error', 'Girilen isim en az 6 karakterden oluşmalıdır!')
                    return
                elseif #writeText > 20 then
                    exports.infobox:addBox('error', 'Girilen isim en fazla 20 karakterden oluşmalıdır!')
                    return
                end

                donate.buy_question.triggerValue = writeText
                triggerServerEvent('menu.donate.buy', localPlayer, localPlayer, donate.buy_question)
                closeDonateBuy('close.editbox')
            end

        elseif donate.buy_question.trigger == 'changeUsername' then

            dxDrawText('Kullanıcı adınız '..writeText..' olarak değişecek', 1, donateY+56, screen.x, screen.y, tocolor(100,25,25,lowAlpha), 1, fonts.regular, 'center', 'center')
            dxDrawText('Kullanıcı adınız '..writeText..' olarak değişecek', 0, donateY+55, screen.x, screen.y, tocolor(255,255,255,lowAlpha), 1, fonts.regular, 'center', 'center')
            dxDrawText('Bu seçtiğiniz kullanıcı adı bir daha değiştirelemez tekrar satın alınması gerekir istediğine emin misin?', 0, donateY+130, screen.x, screen.y, tocolor(255,255,255,lowAlpha), 1, fonts.sansItalicLow, 'center', 'center')
            dxDrawText('Kullanıcı adınızı yazıp yazıp `enter`a tıklayın.', 1, donateY+160, screen.x, screen.y-24, tocolor(25,100,25,lowAlpha), 1, fonts.sansItalicLow, 'center', 'bottom')
            dxDrawText('Kullanıcı adınızı yazıp yazıp `enter`a tıklayın.', 0, donateY+160, screen.x, screen.y-25, tocolor(255,255,255,lowAlpha), 1, fonts.sansItalicLow, 'center', 'bottom')


            if getKeyState('enter') and menu.click+1000 <= getTickCount() then
                menu.click = getTickCount()
                if #writeText < 3 then
                    exports.infobox:addBox('error', 'Girilen kullanıcı adı en az 3 karakterden oluşmalıdır!')
                    return
                elseif #writeText > 20 then
                    exports.infobox:addBox('error', 'Girilen kullanıcı en fazla 20 karakterden oluşmalıdır!')
                    return
                elseif (string.find(writeText, ';', 0)) or (string.find(writeText, '"', 0)) or (string.find(writeText, '@', 0)) or (string.find(writeText, ',', 0)) or (string.find(writeText, ' ', 0)) then
                    exports.infobox:addBox('error', 'Kullanıcı adında ;,@.` veya boşluk bulunamaz.')
                    return
                end

                donate.buy_question.triggerValue = writeText
                triggerServerEvent('menu.donate.buy', localPlayer, localPlayer, donate.buy_question)
                closeDonateBuy('close.editbox')
            end
            
        elseif donate.buy_question.trigger == 'craftPowder' then

            writeText = string.gsub(writeText, "[^0-9]", "")
            dxDrawText(''..writeText..' adet mi almak istiyorsunuz?', 1, donateY+56, screen.x, screen.y, tocolor(100,25,25,lowAlpha), 1, fonts.regular, 'center', 'center')
            dxDrawText(''..writeText..' adet mi almak istiyorsunuz?', 0, donateY+55, screen.x, screen.y, tocolor(255,255,255,lowAlpha), 1, fonts.regular, 'center', 'center')

            if writeText ~= '' then
                writeText = tonumber(writeText)
                if writeText > 0 then
                    powderPrice = donate.buy_question.price * writeText
                    powderPrice = math.ceil(powderPrice)
                    dxDrawText('Toplam '..powderPrice..'₺`ye maal olacak.', 0, donateY+130, screen.x, screen.y, tocolor(255,255,255,lowAlpha), 1, fonts.sansItalicLow, 'center', 'center')
                end
            end

            dxDrawText('Almak istediğiniz adeti yazıp yazıp `enter`a tıklayın.', 1, donateY+160, screen.x, screen.y-24, tocolor(25,100,25,lowAlpha), 1, fonts.sansItalicLow, 'center', 'bottom')
            dxDrawText('Almak istediğiniz adeti yazıp yazıp `enter`a tıklayın.', 0, donateY+160, screen.x, screen.y-25, tocolor(255,255,255,lowAlpha), 1, fonts.sansItalicLow, 'center', 'bottom')

        
            if getKeyState('enter') and menu.click+1000 <= getTickCount() then
                menu.click = getTickCount()

                if writeText < 1 or writeText > 500 then
                    exports.infobox:addBox('error', 'Lütfen 500 adetten az 1 adetten fazla giriniz.')
                    closeDonateBuy('close.editbox')
                    return
                end

                donate.buy_question.triggerValue = writeText
                donate.buy_question.price = powderPrice
                triggerServerEvent('menu.donate.buy', localPlayer, localPlayer, donate.buy_question)
                closeDonateBuy('close.editbox')
            end

        elseif donate.buy_question.trigger == 'phoneNumber' then

            writeText = string.gsub(writeText, "[^0-9]", "")
            dxDrawText('TR+90'..writeText..'', 1, donateY+56, screen.x, screen.y, tocolor(100,25,25,lowAlpha), 1, fonts.regular, 'center', 'center')
            dxDrawText('TR+90'..writeText..'', 0, donateY+55, screen.x, screen.y, tocolor(255,255,255,lowAlpha), 1, fonts.regular, 'center', 'center')

            if writeText ~= '' then
                -- writeText = tonumber(writeText)
                if #writeText == 10 then
                    dxDrawText('Toplam '..donate.buy_question.price..'₺`ye maal olacak.', 0, donateY+130, screen.x, screen.y, tocolor(255,255,255,lowAlpha), 1, fonts.sansItalicLow, 'center', 'center')
                else
                    dxDrawText('10 haneli olması gerekmektedir, numaranızın başında otomatik olarak 0 olacaktır.', 0, donateY+130, screen.x, screen.y, tocolor(255,255,255,lowAlpha), 1, fonts.sansItalicLow, 'center', 'center')
                end
            end

            dxDrawText('Almak istediğiniz numarayı girin `enter`a tıklayın.', 1, donateY+160, screen.x, screen.y-44, tocolor(25,100,25,lowAlpha), 1, fonts.sansItalicLow, 'center', 'bottom')
            dxDrawText('Almak istediğiniz numarayı girin `enter`a tıklayın.', 0, donateY+160, screen.x, screen.y-45, tocolor(255,255,255,lowAlpha), 1, fonts.sansItalicLow, 'center', 'bottom')

        
            if getKeyState('enter') and menu.click+1000 <= getTickCount() then
                menu.click = getTickCount()
                if #writeText == 10 then
                    triggerServerEvent('phone -> create', localPlayer, localPlayer, donate.buy_question, writeText)
                    closeDonateBuy('close.editbox')
                else
                    exports.infobox:addBox('error', 'Girilen numara en az 10 haneli olması gerekmektedir.')
                end
            end


        elseif donate.buy_question.trigger == 'vehiclePlate' then

            dxDrawText('Araç plakanız '..writeText..' olarak değişecek', 1, donateY+56, screen.x, screen.y, tocolor(100,25,25,lowAlpha), 1, fonts.regular, 'center', 'center')
            dxDrawText('Araç plakanız '..writeText..' olarak değişecek', 0, donateY+55, screen.x, screen.y, tocolor(255,255,255,lowAlpha), 1, fonts.regular, 'center', 'center')
            dxDrawText('Bu seçtiğiniz plaka bir daha değiştirelemez tekrar satın alınması gerekir istediğine emin misin?', 0, donateY+130, screen.x, screen.y, tocolor(255,255,255,lowAlpha), 1, fonts.sansItalicLow, 'center', 'center')
            dxDrawText('Araç plakanızı yazıp yazıp `enter`a tıklayın.', 1, donateY+160, screen.x, screen.y-24, tocolor(25,100,25,lowAlpha), 1, fonts.sansItalicLow, 'center', 'bottom')
            dxDrawText('Araç plakanızı yazıp yazıp `enter`a tıklayın.', 0, donateY+160, screen.x, screen.y-25, tocolor(255,255,255,lowAlpha), 1, fonts.sansItalicLow, 'center', 'bottom')

            if getKeyState('enter') and menu.click+1000 <= getTickCount() then
                menu.click = getTickCount()

                if #writeText < 3 then
                    exports.infobox:addBox('error', 'Girilen plaka en az 3 karakterden oluşmalıdır!')
                    return
                elseif #writeText > 11 then
                    exports.infobox:addBox('error', 'Girilen plaka en fazla 11 karakterden oluşmalıdır!')
                    return
                elseif (writeText == '') then
                    exports.infobox:addBox('error', 'Plakada bir şeyler yazmak zorunda.')
                    return
                end

                donate.buy_question.triggerValue = writeText
                triggerServerEvent('menu.donate.buy', localPlayer, localPlayer, donate.buy_question)
                closeDonateBuy('close.editbox')
            end
            
        elseif donate.buy_question.trigger == 'vip1' or donate.buy_question.trigger == 'vip2' or donate.buy_question.trigger == 'vip3' or donate.buy_question.trigger == 'vip4' then

            writeText = string.gsub(writeText, "[^0-9]", "")
            dxDrawText('Bu vip seviyesinde '..writeText..' gün almak mı istiyorsunuz?', 1, donateY+56, screen.x, screen.y, tocolor(100,25,25,lowAlpha), 1, fonts.regular, 'center', 'center')
            dxDrawText('Bu vip seviyesinde '..writeText..' gün almak mı istiyorsunuz?', 0, donateY+55, screen.x, screen.y, tocolor(255,255,255,lowAlpha), 1, fonts.regular, 'center', 'center')

            if writeText ~= '' then
                writeText = tonumber(writeText)
                if writeText > 0 then
                    if donate.buy_question.trigger == 'vip1' then
                        vipPrice = donate.buy_question.price / 30 * writeText
                    elseif donate.buy_question.trigger == 'vip2' then
                        vipPrice = donate.buy_question.price / 30 * writeText
                    elseif donate.buy_question.trigger == 'vip3' then
                        vipPrice = donate.buy_question.price / 30 * writeText
                    elseif donate.buy_question.trigger == 'vip4' then
                        vipPrice = donate.buy_question.price / 30 * writeText
                    end

                    vipPrice = math.ceil(vipPrice)
                    dxDrawText('Bu seviyedeki vip size '..vipPrice..'₺`ye maal olacak.', 0, donateY+130, screen.x, screen.y, tocolor(255,255,255,lowAlpha), 1, fonts.sansItalicLow, 'center', 'center')
                end
            end

            dxDrawText('Almak istediğiniz günü yazıp yazıp `enter`a tıklayın.', 1, donateY+160, screen.x, screen.y-24, tocolor(25,100,25,lowAlpha), 1, fonts.sansItalicLow, 'center', 'bottom')
            dxDrawText('Almak istediğiniz günü yazıp yazıp `enter`a tıklayın.', 0, donateY+160, screen.x, screen.y-25, tocolor(255,255,255,lowAlpha), 1, fonts.sansItalicLow, 'center', 'bottom')

            
            if getKeyState('enter') and menu.click+1000 <= getTickCount() then
                menu.click = getTickCount()

                if writeText <= 9 or writeText >= 31 then
                    exports.infobox:addBox('error', 'Lütfen 30 günden az 10 günden fazla gün seçiniz.')
                    return
                end

                if (getElementData(localPlayer, 'vip') or 0) >= 1 then
                    exports.infobox:addBox('error', 'Aktif olarak zaten vip seviyeniz bulunmakta.')
                    closeDonateBuy('close.editbox')
                    return
                end


                donate.buy_question.triggerValue = writeText
                donate.buy_question.price = vipPrice
                triggerServerEvent('menu.donate.buy', localPlayer, localPlayer, donate.buy_question)
                closeDonateBuy('close.editbox')
            end


        end

        local x, y = 310, 430 
        if isInBox(x-300, y-420, 170, 50) then
            dxDrawText('', x-295, y-412, _, _, tocolor(150,150,150,alpha), 1, fonts.FAL_big)
            dxDrawText('Market', x-270, y-420, _, _, tocolor(150,150,150,alpha), 1, fonts.sansItalic)
            if getKeyState('mouse1') and menu.click+500 <= getTickCount() then
                menu.click = getTickCount()
                closeDonateBuy('close.editbox')
            end
        else
            dxDrawText('', x-295, y-412, _, _, tocolor(255,255,255,alpha), 1, fonts.FAL_big)
            dxDrawText('Market', x-269, y-419, 0, 0, tocolor(vipColors[datas['vip']][1], vipColors[datas['vip']][2], vipColors[datas['vip']][3], alpha), 1, fonts.sansItalic)
            dxDrawText('Market', x-270, y-420, _, _, tocolor(255,255,255,alpha), 1, fonts.sansItalic)
        end


    end

end


function closeDonateBuy(argumant)
    if argumant == 'close.editbox' then
        donate.buy.anims.tick = getTickCount()
        donate.buy.anims.type = 'close'
        donate.buy.anims.duration = 250

        setTimer(function()

            donate.anims.tick = getTickCount()
            donate.anims.type = 'close'
            donate.anims.duration = 250

            setTimer(function()
                donate.buy = nil
                donate.anims.render = 'close'
                toggleMenu()
            end, donate.anims.duration, 1)

        end, donate.buy.anims.duration, 1)
        
    end
end
addEvent('menu.donate.buy', true)
addEventHandler('menu.donate.buy', root, closeDonateBuy)

addEvent('menu.donate.weaponBanPrice', true)
addEventHandler('menu.donate.weaponBanPrice', root, function(price)
    if not donate.buy_question or donate.buy_question.trigger ~= 'removeWeaponBan' then
        return
    end

    if not price then
        donate.buy_question = nil
        return
    end

    donate.buy_question.price = price
    setTimer(function()
        donate.anims = {}
        donate.anims.tick = getTickCount()
        donate.anims.type = 'open'
        donate.anims.duration = 250
        addEventHandler('onClientRender', root, buyDonateMenu)
        guiSetText(menu.reportBox, '')
    end, menu.anims.duration or 250, 1)
end)


function calculateBlipRadar()
    Map_blips_radar = {}

    if radar.selectionData and radar.selectionData.x and radar.selectionData.y then
        Map_blips_radar[1] = {}
        Map_blips_radar[1]['blip'] = 12
        Map_blips_radar[1]['blip_name'] = 'İşaretlenmiş alan'
        Map_blips_radar[1]['blip_x'] = radar.selectionData.x
        Map_blips_radar[1]['blip_y'] = radar.selectionData.y 
    end

    for k,value in ipairs(getElementsByType('blip')) do
        local blip_x,blip_y,_ = getElementPosition(value)
        Map_blips_radar[k + 1] = {}
        Map_blips_radar[k + 1]['blip'] = getBlipIcon(value)
        Map_blips_radar[k + 1]['blip_name'] = blipNameByID[getBlipIcon(value)] or ' '
        Map_blips_radar[k + 1]['blip_x'] = blip_x
        Map_blips_radar[k + 1]['blip_y'] = blip_y
    end
    Map_blips_radar['player'] = {'',localPlayer,0,'arrow',64,64,255,255,255} 
    local blip_x,blip_y,_ = getElementPosition(localPlayer)
    Map_blips_radar['player']['blip_x'] = blip_x
    Map_blips_radar['player']['blip_y'] = blip_y
    Map_blips_timer = nil
end

addEventHandler('onClientKey', getRootElement(),
    function (key, pressDown)
        if key == 'F11' and pressDown then
            if getElementData(localPlayer, 'togRadarMenu') then
                toggleMenu()
                menu.category = 'map'
                cancelEvent()
            end
        elseif menu.category == 'map' then
            if isInBox(minimapPosX, minimapPosY, minimapWidth, minimapHeight) then
                if key == 'mouse_wheel_up' then
                    if bigmapZoom + 0.1 <= 3 then
                        bigmapZoom = bigmapZoom + 0.1
                    end
                elseif key == 'mouse_wheel_down' then
                    if bigmapZoom - 0.1 >= 0.15 then
                        bigmapZoom = bigmapZoom - 0.1
                    end  
                end
            else
                if key == 'mouse_wheel_down' or key == 'arrow_d' or key == 'mouse_wheel_up' or key == 'arrow_u' then
                    local allCounter = radar.all_count
                    if key == 'mouse_wheel_down' or key == 'arrow_d' then
                        if (radar.currentRow + radar.maxShowing) < allCounter then
                            radar.currentRow = radar.currentRow +1
                        end	
                    elseif key == 'mouse_wheel_up' or key == 'arrow_u' then
                        if radar.currentRow >= 1 then
                            radar.currentRow = radar.currentRow -1
                        end
                    end
                end
            end
        elseif menu.category == 'settings' then
            if key == 'mouse_wheel_down' or key == 'arrow_d' or key == 'mouse_wheel_up' or key == 'arrow_u' then
                local allCounter = #settings.rows
                if settings.selected_category == 8 then
                    allCounter = settings.all_count
                end
                if key == 'mouse_wheel_down' or key == 'arrow_d' then
                    if (settings.currentRow + settings.maxShowing) < allCounter then
                        settings.currentRow = settings.currentRow +1
                    end	
                elseif key == 'mouse_wheel_up' or key == 'arrow_u' then
                    if settings.currentRow >= 1 then
                        settings.currentRow = settings.currentRow -1
                    end
                end
            end
        elseif menu.category == 'donate' or menu.category == 'donate_history' then
            if key == 'mouse_wheel_down' or key == 'arrow_d' or key == 'mouse_wheel_up' or key == 'arrow_u' then
                local allCounter = #donate.rows
                if donate.selected_category == 6 then
                    allCounter = donate.all_count
                end
                if key == 'mouse_wheel_down' or key == 'arrow_d' then
                    if (donate.currentRow + donate.maxShowing) < allCounter then
                        donate.currentRow = donate.currentRow +1
                    end	
                elseif key == 'mouse_wheel_up' or key == 'arrow_u' then
                    if donate.currentRow >= 1 then
                        donate.currentRow = donate.currentRow -1
                    end
                end
            end
        end
    end
)

function findBestWay(locationX, locationY)
    local vehicle = getPedOccupiedVehicle(localPlayer)
    if vehicle then
        local occupants = getVehicleOccupants(vehicle) or {}
        for seat, occupant in pairs(occupants) do
            setElementData(occupant, 'gpsDestination', {locationX, locationY})
        end
    else
        setElementData(localPlayer, 'gpsDestination', {locationX, locationY})
    end
end

