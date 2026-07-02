local account = {}
local cache_notifys = {}
local rememberedLoginPlaceholder = '********'

local function getSavedAccountSetting(name, fallback)
    local ok, value = pcall(function()
        return exports.al_xml:getLoadXml(name)
    end)

    if ok and value ~= nil then
        return value
    end

    return fallback or ''
end

local function waitForLoginSettings(attempt)
    attempt = attempt or 1

    local ok = pcall(function()
        return exports.al_xml:getLoadXml('account_music')
    end)

    if ok then
        if not getElementData(localPlayer, 'account:loggedin') then
            toggleLogin()
        end
        return
    end

    if attempt < 20 then
        setTimer(waitForLoginSettings, 250, 1, attempt + 1)
    elseif not getElementData(localPlayer, 'account:loggedin') then
        toggleLogin()
    end
end

addEventHandler('onClientResourceStart', resourceRoot, 
    function()
        clearChat()
        
        setFarClipDistance(5000)
        setFogDistance(0)
        setSunSize(0)
        
        waitForLoginSettings()
    end
)

function toggleLogin()
    if not account.show then
        setPlayerHudComponentVisible('all', false)
		setPlayerHudComponentVisible('crosshair', true)

        fadeCamera(false)
        showCursor(true)
        showChat(false)
        guiSetInputEnabled(true)

        account.show = true
        account.click = 0
        account.pass_show = false

        account.anim = {}
        account.state = 'welcome'
        account.active_editing = 'none'
        account.active_editing_tick = 0

        account.editbox = {}
        account.editbox.name = guiCreateEdit(-1000,-1000,0,0,'',false)
        guiEditSetMaxLength(account.editbox.name, 20)    
        account.editbox.pass = guiCreateEdit(-1000,-1000,0,0,'',false)
        guiEditSetMaxLength(account.editbox.pass, 20)
        account.editbox.email = guiCreateEdit(-1000,-1000,0,0,'',false)
        guiEditSetMaxLength(account.editbox.pass, 20)
        account.editbox.promo = guiCreateEdit(-1000,-1000,0,0,'',false)
        guiEditSetMaxLength(account.editbox.promo, 20)

        username = getSavedAccountSetting('account_remember_name', '')
        if username ~= '' then 
            guiSetText(account.editbox.name, username)
        end
        pass = getSavedAccountSetting('account_remember_pass', '')
        account.rememberToken = getSavedAccountSetting('account_remember_token', '')
        if account.rememberToken == '' then
            account.rememberToken = getSavedAccountSetting('account_token', '')
        end
        if pass ~= '' then
            guiSetText(account.editbox.pass, pass)
            account.rememberToken = ''
        elseif account.rememberToken ~= '' then
            guiSetText(account.editbox.pass, rememberedLoginPlaceholder)
        end

        addEventHandler("onClientRender", root, renderLogin)

        music = getSavedAccountSetting('account_music', 'on')
        fragment = getSavedAccountSetting('account_fragment', 'on')
        -- fragment = 'on'
        if fragment == 'on' then
            account.anim.duration = 2000
            account.music = playSound('files/icanfixthat.mp3', true)
            account.musicState = true

            if music == 'off' then
                setSoundPaused(account.music, true)
                account.musicState = false
            end

            account.musicName = 'I CAN FIX THAT'
            setSoundVolume(account.music, 1)

            account.welcomeText = 'Merhaba, yakışıklı'
            setTimer(function()
                account.anim.tick = getTickCount()
                account.anim.state = 'open'
                setTimer(function()
                    account.anim.tick = getTickCount()
                    account.anim.state = 'close'
                    setTimer(function()
                        account.welcomeText = 'Büyüleyicisin,'
                        account.anim.tick = getTickCount()
                        account.anim.state = 'open'
                        setTimer(function()
                            account.anim.tick = getTickCount()
                            account.anim.state = 'close'
                            setTimer(function()
                                account.welcomeText = 'Yalnız görünüyorsun?'
                                account.anim.tick = getTickCount()
                                account.anim.state = 'open'
                                setTimer(function()
                                    account.anim.tick = getTickCount()
                                    account.anim.state = 'close'
                                    setTimer(function()
                                        account.welcomeText = 'Bunu düzeltebilirim.'
                                        account.anim.tick = getTickCount()
                                        account.anim.state = 'open'
                                        setTimer(function()
                                            account.anim.tick = getTickCount()
                                            account.anim.state = 'close'
                                            setTimer(function()
                                                account.state = 'login'
                                                account.anim.tick = getTickCount()
                                                account.anim.state = 'open'
                                            end, 5000, 1)
                                        end, 5000, 1) 
                                    end, 1000, 1)
                                end, 1500, 1) 
                            end, 3700, 1)
                        end, 2700, 1)
                    end, 6300, 1)
                end, 2700, 1)
            end, 2700, 1)
        else
            account.anim.duration = 2000
            account.state = 'login'
            account.anim.tick = getTickCount()
            account.anim.state = 'open'

            account.music = playSound('files/music.mp3', true)
            account.musicState = true

            if music == 'off' then
                setSoundPaused(account.music, true)
                account.musicState = false
            end

            account.musicName = string.lower('Kejo Beats - Pusu')
            setSoundVolume(account.music, 1)
        end
    else
        setSoundPaused(account.music, true)
        account.anim.tick = getTickCount()
        account.anim.state = 'close'
        account.anim.duration = 2000
    end
end
addEvent('account -> toggle login', true)
addEventHandler('account -> toggle login', root, toggleLogin)

local w, h = 250, 250
local x, y = 50, (screen.y-h)/2 - 100

function renderLogin()

    if not account.show then return end
    local duration = ( getTickCount( ) - account.anim.tick ) / account.anim.duration

    if account.state == 'welcome' then
        if account.anim.state == 'open' then
            alpha = interpolateBetween( 0, 0, 0, 255, 0, 0, duration, 'Linear' );
        elseif account.anim.state == 'close' then
            alpha = interpolateBetween( 255, 0, 0, 0, 0, 0, duration, 'Linear' );
        end

        local lowAlpha = math.min(alpha, 100)
        local mediumAlpha = math.min(alpha, 200)
        
        dxDrawText(account.welcomeText, 0,0,screen.x,screen.y,tocolor(200,200,200,alpha), 1, fonts.IMedium_15, 'center', 'center')
    elseif account.state == 'login' or account.state == 'register' or account.state == 'settings' then

        if account.anim.state == 'open' then
            alpha = interpolateBetween( 0, 0, 0, 255, 0, 0, duration, 'Linear' );
            logo_x = interpolateBetween( screen.x+100, 0, 0, screen.x-400/2, 0, 0, duration, 'OutQuad' );
            x = interpolateBetween( -250, 0, 0, 100, 0, 0, duration, 'OutQuad' );
        elseif account.anim.state == 'close' then
            alpha = interpolateBetween( 255, 0, 0, 0, 0, 0, duration, 'Linear' );
            logo_x = interpolateBetween( screen.x-400/2, 0, 0, screen.x+100, 0, 0, duration, 'OutQuad' );
            x = interpolateBetween( 100, 0, 0, -250, 0, 0, duration, 'OutQuad' );
            if duration > 2 then
                removeEventHandler("onClientRender", root, renderLogin)
                if getElementData(localPlayer, 'account:banlock') then
                    return
                end
                chars = getElementData(localPlayer, 'account:characters') or {}
                characterQuery(chars)
            end
        end

        local lowAlpha = math.min(alpha, 100)
        local mediumAlpha = math.min(alpha, 200)
            
        dxDrawImage(0, 0, screen.x, screen.y, 'files/background.png', 0,0,0, tocolor(200,200,200,lowAlpha))

        roundedRectangle('login_icon', x, y, 50, 50, tocolor(100,100,150,alpha), 10)

        if account.state == 'register' then
            y = (screen.y-h)/2 - 200
            dxDrawText('', x+10, y+12, _, _, tocolor(200,200,200,alpha), 1, fonts.FAL_15)
            dxDrawText('Kayıt Olma Arayüzü', x+65, y+12, _, _, tocolor(200,200,200,alpha), 1, fonts.IMedium_15)
        elseif account.state == 'login' then
            y = (screen.y-h)/2 - 100
            dxDrawText('', x+13, y+12, _, _, tocolor(200,200,200,alpha), 1, fonts.FAL_15)
            dxDrawText('Giriş Arayüzü', x+65, y+12, _, _, tocolor(200,200,200,alpha), 1, fonts.IMedium_15)
        elseif account.state == 'settings' then
            dxDrawText('', x+12, y+12, _, _, tocolor(200,200,200,alpha), 1, fonts.FAL_15)
            dxDrawText('Giriş Ekranı Ayarları', x+65, y+12, _, _, tocolor(200,200,200,alpha), 1, fonts.IMedium_15)

            dxDrawText('', x, y+75, _, _, tocolor(100,100,150,alpha), 1, fonts.FAL_11)
            dxDrawText('Bu bölümden giriş ekranındaki görünüşleri ve ayarları değiştirebilirsiniz.', x+30, y+77, _, _, tocolor(150,150,150,alpha), 1, fonts.IRegular_11)

            dxDrawText('', x+18, y+141, _, _, tocolor(100,100,150,alpha), 1, fonts.FAL_15)
            roundedRectangle('settings_background', x, y+125, 350, 60, tocolor(50, 50, 50, alpha), 0, 'line')
            if fragment == 'on' then
                dxDrawImage(x, y+125, 350, 60, 'files/line.png', 0,0,0, tocolor(35,35,100,alpha))
            end
            if isInBox(x, y+125, 350, 60) then
                if getKeyState('mouse1') and account.click+100 <= getTickCount() then
                    account.click = getTickCount() + 100
                    playSound('files/hover.mp3')
                    exports.al_xml:saveLoadXml('account_fragment', fragment == 'on' and 'off' or 'on')
                    fragment = fragment == 'on' and 'off' or 'on'
                end
            end
            dxDrawText('|', x+60, y+146, _, _, tocolor(100,100,100,alpha), 1, fonts.IRegular_11)
            dxDrawText('Giriş Fragmanı', x+75, y+146, _, _, tocolor(100,100,100,alpha), 1, fonts.IRegular_11)

            local y = y + 80

            dxDrawText('', x+18, y+141, _, _, tocolor(100,100,150,alpha), 1, fonts.FAL_15)
            roundedRectangle('settings_background', x, y+125, 350, 60, tocolor(50, 50, 50, alpha), 0, 'line')
            if account.musicState then
                dxDrawImage(x, y+125, 350, 60, 'files/line.png', 0,0,0, tocolor(35,35,100,alpha))
            end
            if isInBox(x, y+125, 350, 60) then
                if getKeyState('mouse1') and account.click+100 <= getTickCount() then
                    account.click = getTickCount() + 100
                    playSound('files/hover.mp3')
                    setSoundPaused(account.music, account.musicState)
                    exports.al_xml:saveLoadXml('account_music', account.musicState and 'off' or 'on')
                    if account.musicState then
                        account.musicState = false 
                    else
                        account.musicState = true
                    end
                end
            end
            dxDrawText('|', x+60, y+146, _, _, tocolor(100,100,100,alpha), 1, fonts.IRegular_11)
            dxDrawText('Giriş Müziği', x+75, y+146, _, _, tocolor(100,100,100,alpha), 1, fonts.IRegular_11)

            local y = y + 80

            dxDrawRectangle(x+43, y+190, 65, 0.7, tocolor(200,200,250,alpha))
            if isInBox(x+15, y+145, 100, 35) then
                dxDrawText('', x+15, y+145, _, _, tocolor(150,150,150,alpha), 1, fonts.FAL_11)
                dxDrawText('Geri Dön', x+44, y+145, _, _, tocolor(150,150,150,alpha), 1, fonts.IRegular_11)

                if getKeyState('mouse1') and account.click+100 <= getTickCount() then
                    account.click = getTickCount() + 100
                    account.state = 'login'
                    playSound('files/hover.mp3')
                    -- account.anim.tick = getTickCount()
                end
            else
                dxDrawText('', x+15, y+145, _, _, tocolor(50,50,50,alpha), 1, fonts.FAL_11)
                dxDrawText('Geri Dön', x+44, y+145, _, _, tocolor(50,50,50,alpha), 1, fonts.IRegular_11)
            end
        end
        

        if account.state == 'login' or account.state == 'register' then
            dxDrawText('', x, y+75, _, _, tocolor(100,100,150,alpha), 1, fonts.FAL_11)
            dxDrawText('Gizliliğiniz bizim önceliğimizdir.', x+30, y+77, _, _, tocolor(150,150,150,alpha), 1, fonts.IRegular_11)

            dxDrawText('', x+15, y+142, _, _, tocolor(100,100,150,alpha), 1, fonts.FAL_15)

            renderText = guiGetText(account.editbox.name)
            if account.active_editing == 'name' then
                account.active_editing_tick = account.active_editing_tick + 3
                if account.active_editing_tick >= 425 then
                    account.active_editing_tick = 0
                elseif account.active_editing_tick >= 250 then
                    renderText = renderText .. '|'
                end
                roundedRectangle('editbox_background_s', x, y+125, 350, 60, tocolor(50, 50, 50, alpha), 10, 'dash')
            else
                roundedRectangle('editbox_background', x, y+125, 350, 60, tocolor(50, 50, 50, alpha), 10, 'line')
            end

            dxDrawText(#renderText == 0 and 'kullanıcı adı' or renderText, x+75, y+146, _, _, tocolor(100,100,100,alpha), 1, fonts.IRegular_11)
            dxDrawText('|', x+60, y+146, _, _, tocolor(100,100,100,alpha), 1, fonts.IRegular_11)

            if isInBox(x, y+125, 350, 60) and getKeyState('mouse1') and account.click+100 <= getTickCount() then
                account.click = getTickCount() + 100
                account.active_editing = 'name'
                guiBringToFront(account.editbox.name)
                guiSetText(account.editbox.name, '')
                playSound('files/hover.mp3')
            end
        
            local y = y + 85

            dxDrawText('', x+20, y+141, _, _, tocolor(100,100,150,alpha), 1, fonts.FAL_15)

            renderText = guiGetText(account.editbox.pass)
            if account.active_editing == 'pass' then
                roundedRectangle('editbox_background_s', x, y+125, 350, 60, tocolor(50, 50, 50, alpha), 10, 'dash')
            else
                roundedRectangle('editbox_background', x, y+125, 350, 60, tocolor(50, 50, 50, alpha), 10, 'line')
            end

            if account.pass_show then
                dxDrawText(#renderText == 0 and 'şifre' or renderText, x+75, y+145, _, _, tocolor(100,100,100,alpha), 1, fonts.IRegular_11)
            else
                dxDrawText(#renderText == 0 and string.rep('*', 5) or string.rep('*', #renderText), x+75, y+148, _, _, tocolor(100,100,100,alpha), 1, fonts.IRegular_11)
            end
            dxDrawText('|', x+60, y+146, _, _, tocolor(100,100,100,alpha), 1, fonts.IRegular_11)
            
            if isInBox(x+310, y+145, 25, 25) then
                dxDrawText(account.pass_show and '' or '', x+310, y+145, _, _, tocolor(200,200,200,alpha), 1, fonts.FAL_11)
                if getKeyState('mouse1') and account.click+100 <= getTickCount() then
                    account.click = getTickCount() + 100
                    account.pass_show = not account.pass_show
                end
            else
                dxDrawText(account.pass_show and '' or '', x+310, y+145, _, _, tocolor(100,100,100,alpha), 1, fonts.FAL_11)
            end

            if isInBox(x, y+125, 300, 60) and getKeyState('mouse1') and account.click+100 <= getTickCount() then
                account.click = getTickCount() + 100
                account.active_editing = 'pass'
                guiBringToFront(account.editbox.pass)
                guiSetText(account.editbox.pass, '')
                account.rememberToken = ''
                playSound('files/hover.mp3')
            end
        
            if account.state == 'register' then
                y = y + 85

                dxDrawText('', x+19, y+141, _, _, tocolor(100,100,150,alpha), 1, fonts.FAL_15)

                renderText = guiGetText(account.editbox.email)
                if account.active_editing == 'email' then
                    account.active_editing_tick = account.active_editing_tick + 3
                    if account.active_editing_tick >= 425 then
                        account.active_editing_tick = 0
                    elseif account.active_editing_tick >= 250 then
                        renderText = renderText .. '|'
                    end
                    roundedRectangle('editbox_background_s', x, y+125, 350, 60, tocolor(50, 50, 50, alpha), 10, 'dash')
                else
                    roundedRectangle('editbox_background', x, y+125, 350, 60, tocolor(50, 50, 50, alpha), 10, 'line')
                end

                dxDrawText(#renderText == 0 and 'email' or renderText, x+75, y+145, _, _, tocolor(100,100,100,alpha), 1, fonts.IRegular_11)
                dxDrawText('|', x+60, y+146, _, _, tocolor(100,100,100,alpha), 1, fonts.IRegular_11)
            
                if isInBox(x, y+125, 300, 60) and getKeyState('mouse1') and account.click+100 <= getTickCount() then
                    account.click = getTickCount() + 100
                    account.active_editing = 'email'
                    guiBringToFront(account.editbox.email)
                    guiSetText(account.editbox.email, '')
                    playSound('files/hover.mp3')
                end

                y = y + 85

                dxDrawText('', x+19, y+141, _, _, tocolor(100,100,150,alpha), 1, fonts.FAL_15)

                renderText = guiGetText(account.editbox.promo)
                if account.active_editing == 'promo' then
                    account.active_editing_tick = account.active_editing_tick + 3
                    if account.active_editing_tick >= 425 then
                        account.active_editing_tick = 0
                    elseif account.active_editing_tick >= 250 then
                        renderText = renderText .. '|'
                    end
                    roundedRectangle('editbox_background_s', x, y+125, 350, 60, tocolor(50, 50, 50, alpha), 10, 'dash')
                else
                    roundedRectangle('editbox_background', x, y+125, 350, 60, tocolor(50, 50, 50, alpha), 10, 'line')
                end

                dxDrawText(#renderText == 0 and 'promo (varsa)' or renderText, x+75, y+145, _, _, tocolor(100,100,100,alpha), 1, fonts.IRegular_11)
                dxDrawText('|', x+60, y+146, _, _, tocolor(100,100,100,alpha), 1, fonts.IRegular_11)
            
                if isInBox(x, y+125, 300, 60) and getKeyState('mouse1') and account.click+100 <= getTickCount() then
                    account.click = getTickCount() + 100
                    account.active_editing = 'promo'
                    guiBringToFront(account.editbox.promo)
                    guiSetText(account.editbox.promo, '')
                    playSound('files/hover.mp3')
                end

            end

            local y = y + 75
            dxDrawRectangle(x, y+190, 350, 0.7, tocolor(50,50,50,alpha))

            if account.state == 'register' then
                dxDrawRectangle(x+40, y+190, 65, 0.7, tocolor(200,200,250,alpha))
                if isInBox(x+15, y+145, 25, 35) then
                    dxDrawText('', x+15, y+145, _, _, tocolor(150,150,150,alpha), 1, fonts.FAL_11)
                    if getKeyState('mouse1') and account.click+100 <= getTickCount() then
                        account.click = getTickCount() + 100
                        account.state = 'login'
                        playSound('files/hover.mp3')
                        account.anim.tick = getTickCount()
                        account.anim.duration = 2000
                    end
                else
                    dxDrawText('', x+15, y+145, _, _, tocolor(50,50,50,alpha), 1, fonts.FAL_11)
                end
                dxDrawText('Kayıt ol', x+45, y+145, _, _, tocolor(100,100,150,alpha), 1, fonts.IRegular_11)

                
                local x = x + 75

                if isInBox(x+45, y+145, 100, 35) then
                    dxDrawText('Ayarlar', x+45, y+145, _, _, tocolor(150,150,150,alpha), 1, fonts.IRegular_11)
                    if getKeyState('mouse1') and account.click+100 <= getTickCount() then
                        account.click = getTickCount() + 100
                        account.state = 'settings'
                        playSound('files/hover.mp3')
                        account.anim.tick = getTickCount()
                        account.anim.duration = 2000
                    end
                else
                    dxDrawText('Ayarlar', x+45, y+145, _, _, tocolor(50,50,50,alpha), 1, fonts.IRegular_11)
                end

            elseif account.state == 'login' then
                dxDrawRectangle(x, y+190, 40, 0.7, tocolor(200,200,250,alpha))
                dxDrawText('', x+15, y+145, _, _, tocolor(100,100,150,alpha), 1, fonts.FAL_11)
                if isInBox(x+45, y+145, 70, 35) then
                    dxDrawText('Kayıt ol', x+45, y+145, _, _, tocolor(150,150,150,alpha), 1, fonts.IRegular_11)
                    if getKeyState('mouse1') and account.click+100 <= getTickCount() then
                        account.click = getTickCount() + 100
                        account.state = 'register'
                        playSound('files/hover.mp3')
                        account.anim.tick = getTickCount()
                        account.anim.duration = 2000
                    end
                else
                    dxDrawText('Kayıt ol', x+45, y+145, _, _, tocolor(50,50,50,alpha), 1, fonts.IRegular_11)
                end

                local x = x + 75

                if isInBox(x+45, y+145, 100, 35) then
                    dxDrawText('Ayarlar', x+45, y+145, _, _, tocolor(150,150,150,alpha), 1, fonts.IRegular_11)
                    if getKeyState('mouse1') and account.click+100 <= getTickCount() then
                        account.click = getTickCount() + 100
                        account.state = 'settings'
                        playSound('files/hover.mp3')
                        account.anim.tick = getTickCount()
                        account.anim.duration = 2000
                    end
                else
                    dxDrawText('Ayarlar', x+45, y+145, _, _, tocolor(50,50,50,alpha), 1, fonts.IRegular_11)
                end
            end

            if isInBox(x+256, y+144, 75, 35) then
                dxDrawText('', x+256, y+144, _, _, tocolor(150,150,150,alpha), 1, fonts.FAL_11)
                dxDrawText('Hesap?', x+280, y+145, _, _, tocolor(150,150,150,alpha), 1, fonts.IRegular_11)
                if getKeyState('mouse1') and account.click+100 <= getTickCount() then
                    account.click = getTickCount() + 100
                    playSound('files/hover.mp3')
                    triggerServerEvent('account -> server', localPlayer, localPlayer, 'getMyAccount')
                end
            else
                dxDrawText('', x+256, y+144, _, _, tocolor(50,50,50,alpha), 1, fonts.FAL_11)
                dxDrawText('Hesap?', x+280, y+145, _, _, tocolor(50,50,50,alpha), 1, fonts.IRegular_11)
            end
            

            local y = y + 95

            if isInBox(x, y+125, 350, 60) then
                roundedRectangle('login_back_s', x, y+125, 350, 60, tocolor(100, 100, 150, alpha), 10)
                dxDrawText('devam et', x-10, y+134, x+350, _, tocolor(0,0,0,alpha), 1, fonts.SansItalic_25, 'center')
                -- roundedRectangle('login_back_dash_s', x, y+125, 350, 60, tocolor(200,200,200, alpha), 10, 'dash')

                if getKeyState('mouse1') and account.click+100 <= getTickCount() then
                    account.click = getTickCount() + 100
                    playSound('files/hover.mp3')
                    if account.state == 'register' then
                        reservedNameText = guiGetText(account.editbox.name)
                        local err, reason = isUsernameValid(reservedNameText)
                        if not err then
                            addBox(reason)
                        else
                            reservedPassText = guiGetText(account.editbox.pass)
                            local err, reason = isPasswordValid(reservedPassText)
                            if not err then
                                addBox(reason)
                            else
                                reservedEmailText = guiGetText(account.editbox.email)
                                local err, reason = isEmailValid(reservedEmailText)
                                if not err then
                                    addBox(reason)
                                else
                                    reservedPromoText = guiGetText(account.editbox.promo)
                                    triggerServerEvent('account -> server', localPlayer, localPlayer, 'register', {
                                        username = reservedNameText,
                                        password = reservedPassText,
                                        email = reservedEmailText,
                                        referance = reservedPromoText,
                                    })
                                end
                            end
                        end
                    else
                        reservedNameText = guiGetText(account.editbox.name)
                        local err, reason = isUsernameValid(reservedNameText)
                        if not err then
                            addBox(reason)
                        else
                            reservedPassText = guiGetText(account.editbox.pass)
                            if account.rememberToken ~= '' and reservedPassText == rememberedLoginPlaceholder then
                                exports.al_xml:saveLoadXml('account_remember_name', reservedNameText)
                                triggerServerEvent('account -> server', localPlayer, localPlayer, 'tokenLogin', {
                                    username = reservedNameText,
                                    token = account.rememberToken,
                                    rememberMe = true,
                                })
                            else
                                local err, reason = isPasswordValid(reservedPassText)
                                if not err then
                                    addBox(reason)
                                else
                                    exports.al_xml:saveLoadXml('account_remember_name', reservedNameText)
                                    triggerServerEvent('account -> server', localPlayer, localPlayer, 'login', {
                                        username = reservedNameText,
                                        password = reservedPassText,
                                        rememberMe = true,
                                    })
                                end
                            end
                        end
                    end
                end

            else
                roundedRectangle('login_back', x, y+125, 350, 60, tocolor(15,15,15, alpha), 10)
                dxDrawText('devam et', x-10, y+134, x+350, _, tocolor(100, 100, 150,alpha), 1, fonts.SansItalic_25, 'center')
                roundedRectangle('login_back_dash', x, y+125, 350, 60, tocolor(100, 100, 150, alpha), 10, 'dash')
            end

            
            local fftMul = 0
            if isElement(account.music) then
                local FFT = getSoundFFTData(account.music, 2048, 0)
                
                
                for i = 5, 340 do -- Data starts from index 0
                    dxDrawRectangle(x-2+i, y+126, 1, math.sqrt ( FFT[i] ) * 125, tocolor(100,100,150,lowAlpha))
                end

                dxDrawImage(logo_x, (screen.y-831/2)/2, 845/2, 831/2, 'files/alphalogo.png', 0,0,0, tocolor(255,255,255,205 * FFT[3]))
            end

            dxDrawText('#646464Aktif olarak #FFFFFF'..#getElementsByType('player')..'#646464 oyuncu rol yapıyor!', 0, 0, screen.x, screen.y-25, tocolor(50,50,50,alpha), 1, fonts.IRegular_11, 'center', 'bottom', false, false, false, true)
            dxDrawText('#FFFFFFAlpha Roleplay © 2025. #646464Tüm hakları saklıdır.', 0, 0, screen.x, screen.y-50, tocolor(50,50,50,alpha), 1, fonts.IRegular_11, 'center', 'bottom', false, false, false, true)

        end

        if getKeyState('mouse1') and account.click+100 <= getTickCount() then
            account.click = getTickCount() + 100
            account.active_editing = 'none'
        end

        for index, value in ipairs(cache_notifys) do
            local x = screen.x - 25
            local y = (index*40) - 15
    
            if value.n_tick + value.n_show_time - getTickCount() < 0 then
                table.remove(cache_notifys, index)
            end
    
            roundedRectangle('loading_side', x-value.n_weight, y, value.n_weight, 35, tocolor(15,15,15,mediumAlpha), 0, 'none')
            roundedRectangle('editbox_bar_line',x-value.n_weight, y, value.n_weight, 35, tocolor(45,45,45,mediumAlpha), 0, 'line')
            dxDrawImage(x-value.n_weight, y, value.n_weight, 35, 'files/line.png', 0,0,0, tocolor(35,35,100,lowAlpha))
    
            dxDrawText(value.n_text, x+10-value.n_weight, y+7, _, _, tocolor(200, 200, 200, mediumAlpha), 1, fonts.IMedium_10)
        end
    
    end


end

function addBox(text)
    table.insert(cache_notifys, {
        n_text = text,
        n_show_time = #text * 100,
        n_weight = dxGetTextWidth(text, 1, fonts.IMedium_10)+20,
        n_tick = getTickCount(),
    })
end


function serverInfobox(error, text)
    addBox(text)
end
addEvent('account -> infobox', true)
addEventHandler('account -> infobox', root, serverInfobox)

function saveRememberToken(username, token)
   -- outputDebugString('[account] remember token received for ' .. tostring(username), 3)
    exports.al_xml:saveLoadXml('account_remember_name', username or '')
    exports.al_xml:saveLoadXml('account_remember_token', token or '')
    exports.al_xml:saveLoadXml('account_token', token or '')
    exports.al_xml:clearRememberedPassword()
    account.rememberToken = token or ''
end
addEvent('account -> remember token', true)
addEventHandler('account -> remember token', root, saveRememberToken)

function clearRememberedPassword()
   -- outputDebugString('[account] clearing remembered password', 3)
    exports.al_xml:clearRememberedPassword()
end
addEvent('account -> clear remembered password', true)
addEventHandler('account -> clear remembered password', root, clearRememberedPassword)

function clearRememberToken()
    exports.al_xml:saveLoadXml('account_remember_token', '')
    exports.al_xml:saveLoadXml('account_token', '')
    account.rememberToken = ''
end
addEvent('account -> clear remember token', true)
addEventHandler('account -> clear remember token', root, clearRememberToken)
