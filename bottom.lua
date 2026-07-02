Labels = {

    screen = Vector2(guiGetScreenSize()),


    index = function(self)
        framesPerSecond = 0
        framesDeltaTime = 0
        lastRenderTick = false 
        label = GuiLabel(0,0,self.screen.x,15,'',false) 
        label:setAlpha(0.5)

        fps_label = GuiLabel(0,0,self.screen.x,15,'',false) 
        fps_label:setAlpha(0.5)

    end,
}

instance = new(Labels)
instance:index()

local showButtomHud = true
local showToggleHud = false
local minuteplayed = getElementData(localPlayer, 'gameMinutePlayed') or 0
local hoursplayed = getElementData(localPlayer, 'gameHoursPlayed') or 0
local account = getElementData(localPlayer, 'account:username') or -1
local currentVoiceMode = 1
local serverTime = getRealTime();

addEvent("sendServerTime", true)
addEventHandler("sendServerTime", root, function(time)
    serverTime = time
    serverTime.year = serverTime.year + 1900;
    serverTime.month = serverTime.month + 1;
    serverTime.hour = serverTime.hour
    serverTime.minute = serverTime.minute
    serverTime.second = serverTime.second    
    refreshDetails()
end)

setTimer(function()
    triggerServerEvent("requestServerTime", localPlayer, localPlayer)
end, 1000 * 10, 0)
triggerServerEvent("requestServerTime", localPlayer, localPlayer)

date = function()
    x = serverTime
    if (x.monthday < 10) then 
        monthday = '0'..x.monthday;
    else 
        monthday = x.monthday;
    end

    if (x.month < 10) then 
        month = '0'..x.month;
    else 
        month = x.month;
    end 

    if (x.minute < 10) then 
        minute = '0'..x.minute;
    else 
        minute = x.minute;
    end 

    if (x.hour < 10) then 
        hour = '0'..x.hour;
    else 
        hour = x.hour;
    end 

    return tostring(monthday..'/'..month..'/'..x.year..' - '..hour..':'..minute..':'..x.second)
end

local allowedDatas = {
    ['account:username'] = true,
    ['playerid'] = true,
    ['showButtomHud'] = true,
    ['gameHoursPlayed'] = true,
    ['gameMinutePlayed'] = true,
    ['toggleHuds'] = true,
    ['togFPSMenu'] = true,
}

function scoreChangeTracker(theKey, oldValue, newValue)
    if (getElementType(source) == 'player') then
		if allowedDatas[theKey] then
			refreshDetails()
        end
    end
end
addEventHandler('onClientElementDataChange', getLocalPlayer(), scoreChangeTracker)

showFPSMenu = false

function refreshDetails()
    if getElementData(localPlayer, 'account:loggedin') then
        account = getElementData(localPlayer, 'account:username') or ''
        minuteplayed = getElementData(localPlayer, 'gameMinutePlayed') or 0
        hoursplayed = getElementData(localPlayer, 'gameHoursPlayed') or 0
        account = getElementData(localPlayer, 'account:username') or -1
        id = getElementData(localPlayer, 'playerid') or -1

        if getElementData(localPlayer, 'toggleHuds') then
            showButtomHud = false
        end
        
        showFPSMenu = getElementData(localPlayer, 'togFPSMenu')

        if not getElementData(localPlayer, 'toggleHuds') then
            showButtomHud = true
        else
            showButtomHud = false
            showFPSMenu = false
        end
        

    else
        showButtomHud = false
    end
end

addEventHandler('onClientResourceStart', getResourceRootElement(),
    function ()
        refreshDetails()
    end
)

serverTime = 0

maxFPS = 0
lowFPS = 0

setTimer( 
    function () 
        if showButtomHud and account ~= -1 then
            local currentTick = getTickCount() 
            lastRenderTick = lastRenderTick or currentTick 
            framesDeltaTime = framesDeltaTime + (currentTick - lastRenderTick) 
            lastRenderTick = currentTick 
            framesPerSecond = framesPerSecond + 1
            if framesDeltaTime >= 1000 then 

                label:setText('[Oturum: '..hoursplayed..'saat / '..minuteplayed..'dk] - ['.. date(serverTime)..'] - ['..account..' - '..id..']')
                label:setSize(instance.screen.x - guiLabelGetTextExtent(label) + 5,14,false)
                label:setPosition((instance.screen.x - guiLabelGetTextExtent(label))/2, instance.screen.y - 15, false)


                if showFPSMenu then
                    framesPerSecond = tonumber(framesPerSecond)
                    if framesPerSecond > maxFPS then
                        maxFPS = framesPerSecond
                    end

                    if framesPerSecond < lowFPS then
                        lowFPS = framesPerSecond
                    elseif lowFPS == 0 then
                        lowFPS = framesPerSecond-20
                    end

                    fps_label:setText(
                    '[En Düşük ' .. lowFPS .. ' FPS] - ' ..
                    '[Anlık ' .. framesPerSecond .. ' FPS] - ' ..
                    '[Maks ' .. maxFPS .. ' FPS] - ' ..
                    '[' .. math.floor(getPlayerPing(localPlayer) / 2) .. 'ms]'
                    )

                    fps_label:setSize(instance.screen.x - guiLabelGetTextExtent(fps_label) + 5,14,false)
                    fps_label:setPosition((instance.screen.x - guiLabelGetTextExtent(fps_label))/2, instance.screen.y - 32, false)
                else
                    fps_label:setText('')
                end
                
                framesDeltaTime = framesDeltaTime - 1000 
                framesPerSecond = 0 
            end
        else
            label:setText('')
            fps_label:setText('')
        end
    end 
,0,0) 

addEventHandler("onClientElementDataChange", getLocalPlayer(), 
    function (theKey, oldValue, newValue)
		if (getElementType(source) == "player") then
            if getElementData(localPlayer, 'loggedin') == 1 then   
                if (theKey == "money") then
                    if not oldValue then oldValue = 0 end
                    money = newValue
                    sendTable = {
                        {"Finans", true},
                        {"Cüzdanınızda "..exports.global:formatMoney(newValue-oldValue).."₺ işlem yapıldı."},
                        {"Toplam "..exports.global:formatMoney(money).."₺ paranız mevcut."},
                    }
                    triggerServerEvent('getPlayerBalance', localPlayer, localPlayer)
                    triggerEvent("stats -> send", localPlayer, sendTable)
                elseif (theKey == "bankmoney") then
                    if not oldValue then oldValue = 0 end
                    bankmoney = newValue
                    sendTable = {
                        {"Banka", true},
                        {"Hesabınıza "..exports.global:formatMoney(newValue-oldValue).."₺ işlem yapıldı."},
                        {"Banka hesabınızda toplam "..exports.global:formatMoney(newValue).."₺ paranız mevcut."},
                    }
                    triggerEvent("stats -> send", localPlayer, sendTable)
                elseif (theKey == "account:bakiye") then
                    if not oldValue then oldValue = 0 end
                    sendTable = {
                        {"Bakiye Güncellemesi", true},
                        {"OOC Bakiyenize "..exports.global:formatMoney(newValue-oldValue).."₺ işlem yapıldı."},
                        {"Toplam hesabınızda "..exports.global:formatMoney(newValue).."₺ OOC bakiye mevcut."},
                    }
                    triggerServerEvent('getPlayerBalance', localPlayer, localPlayer)
                    triggerEvent("stats -> send", localPlayer, sendTable)
                elseif (theKey == "interface.hud") then
                    refreshDetails()
                end
            end
		end
    end
)

