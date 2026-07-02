function clearMemory() local oldGarbage = math.floor(collectgarbage("count")) collectgarbage() outputDebugString(string.lower(getResourceName(getThisResource())).." collected "..oldGarbage-math.floor(collectgarbage("count")).." of "..oldGarbage.."KB") end setTimer(clearMemory, 1800000, 0) addCommandHandler("lag", clearMemory)

local screen = {guiGetScreenSize()}
local w, h = 200, 400
local x, y = (screen[1]-w)/2, (screen[2]-h)/2

local render = {
    state = 'none',
    list = {
        {'Tekrar Bağlan', 'reconnect', ''},
        {'Market', 'donate', ''},
        {'Araçlarım', 'vehicles', ''},
        {'Karakter', 'stats', ''},
        {'Ayarlar', 'settings', ''},
        {'Araç Modları', 'mods', ''},
        {'Discord', 'discord', '', {88, 101, 242}},
        {'Youtube', 'youtube', '', {219, 66, 66}},
    }
}

local discord = 'discord.gg/alpharoleplay'
local youtube = 'https://www.youtube.com/@AlphaMedya/videos'

function toggleHome()
    if render.state == 'none' then
        addEventHandler('onClientRender', root, renderWindow)
        render.state = 'open'
        render.tick = getTickCount()
        render.click = 0
    else
        render.state = 'close'
        render.tick = getTickCount()
    end
end
bindKey('F10', 'down', toggleHome)

function renderWindow()

    local duration = ( getTickCount( ) - render.tick ) / 200

    if render.state == 'open' then
        alpha = interpolateBetween( 15, 0, 0, 240, 0, 0, duration, 'Linear' )
    elseif render.state == 'close' then
        alpha = interpolateBetween( 240, 0, 0, 15, 0, 0, duration, 'Linear' )
        if duration >= 1 then
            removeEventHandler('onClientRender', root, renderWindow)
            render.state = 'none'
        end
    end

    roundedRectangle('mainBackground'..y, x, y, w, h, tocolor(15,15,15,alpha), 15)

    roundedRectangle('main_subject', x+15, y-20, w-30, 40, tocolor(30, 100, 150, alpha), 15)
    dxDrawText('Oyun Ayarları', x, y-10, x+w, _, tocolor(0, 0, 0, alpha), 1, fonts.regular, 'center')

    local count = 0
    local y = y - 40
    for index, value in ipairs(render.list) do
        count = count + 1
        if isInBox(x+15, y+35+(count*43), w-30, 40) then
            if value[4] then
                roundedRectangle('value_main_s_privacy'..value[4][1], x+15, y+35+(count*43), w-30, 40, tocolor(value[4][1], value[4][2], value[4][3], alpha), 15)
            else
                roundedRectangle('value_main_s', x+15, y+35+(count*43), w-30, 40, tocolor(150, 150, 150, alpha), 15)
            end
            dxDrawText(value[1], x, y+46+(count*43), x+w, _, tocolor(0, 0, 0, alpha), 1, fonts.regular, 'center')
            if getKeyState('mouse1') and render.click+200 <= getTickCount() then
                render.click = getTickCount()
                if value[2] == 'youtube' then
                    setClipboard(youtube)
                    exports.infobox:addBox('info', 'Başarıyla '..youtube..' adlı başlık kısaltması kopyalandı.')
                elseif value[2] == 'discord' then
                    setClipboard(discord)
                    exports.infobox:addBox('info', 'Başarıyla '..discord..' adlı başlık kısaltması kopyalandı.')
                elseif value[2] == 'reconnect' then
                    triggerServerEvent('redirectHome', localPlayer, localPlayer)
                elseif value[2] == 'donate' then
                    executeCommandHandler('market')
                elseif value[2] == 'vehicles' then
                    triggerServerEvent('home -> server', localPlayer, localPlayer, 'vehicles')
                elseif value[2] == 'stats' then
                    triggerServerEvent('home -> server', localPlayer, localPlayer, 'stats')
                elseif value[2] == 'mods' then
                    executeCommandHandler('mods')
                elseif value[2] == 'settings' then
                    executeCommandHandler('ayarlar')
                end
                toggleHome()
            end
        else
            roundedRectangle('value_main', x+15, y+35+(count*43), w-30, 40, tocolor(25, 25, 25, alpha), 15)
            dxDrawText(value[1], x+25, y+46+(count*43), x+w, _, tocolor(200, 200, 200, alpha), 1, fonts.regular)
            dxDrawText(value[3], x, y+45+(count*43), x+w-25, _, tocolor(200, 200, 200, alpha), 1, fonts.FAL, 'right')
        end
    end

end
