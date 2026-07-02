function clearMemory() local oldGarbage = math.floor(collectgarbage("count")) collectgarbage() outputDebugString(string.lower(getResourceName(getThisResource())).." collected "..oldGarbage-math.floor(collectgarbage("count")).." of "..oldGarbage.."KB") end setTimer(clearMemory, 1800000, 0) addCommandHandler("lag", clearMemory)

local sx, sy = guiGetScreenSize()
local time
local timer
local defaultTime = 60
local render = false

function wastedTime(responseTime)
	if not render then 
		render = true
		addEventHandler('onClientRender', root, renderDeadTime)
		time = responseTime and responseTime or defaultTime
	 end
	if not isTimer(timer) then
		timer = setTimer(function()
			time = time - 1

			if time < 1 then
				time = 0
				render = false
				triggerServerEvent('revive',localPlayer,localPlayer)
				removeEventHandler('onClientRender', root, renderDeadTime)
			end

		end, 1000, time)

	end
end
addEvent('wastedTime',true)
addEventHandler('wastedTime', root, wastedTime)

addEvent('wastedTimeDestory',true)
addEventHandler('wastedTimeDestory',localPlayer,
	function()
		if isTimer(timer) then time = 0 return end
    end
)

local medium = exports['el_components']:getFont('medium', 15)
local regular = exports['el_components']:getFont('regular', 15)

function renderDeadTime()
    if time > 0 then
		dxDrawRectangle(0, 0, sx, sy, tocolor(0,0,0,180))
		local text = 'Karakteriniz bayıldı, biraz sonra tekrardan ayaklanacaksınız.'

		dxDrawText(text, 1, 1, sx+1, sy+1, tocolor(0,0,0), 1, medium, 'center', 'center')
        dxDrawText(text, 0, 0, sx, sy, tocolor(255,255,255), 1, medium, 'center', 'center')

		local text = secondsToMinutes(time)
		dxDrawText(text, 1, 1, sx+1, sy+67, tocolor(0,0,0), 1, regular, 'center', 'center')
        dxDrawText(text, 0, 0, sx, sy+66, tocolor(255,255,255), 1, regular, 'center', 'center')
    else
		render = false
        removeEventHandler('onClientRender', root, renderDeadTime)
        killTimer(timer)
    end
end

function noDamageOnDeath(attacker, weapon, bodypart)
	if getElementData(source, 'dead') == 1 then
		cancelEvent()
	end
end
addEventHandler('onClientPlayerDamage', getLocalPlayer(), noDamageOnDeath)

function secondsToMinutes(seconds)
	return string.format('%02d:%02d', math.floor(seconds / 60), seconds - math.floor(seconds / 60) * 60)
end

local blockedCharacters = {
	['t'] = true,
	['b'] = true,
	['m'] = true,
	['u'] = true,
	['g'] = true,
	['tab'] = true,
	['F2'] = true,
	['F3'] = true,
	['F1'] = true,
}

addEventHandler('onClientKey', root, 
    function(character, press)
        if press then
			if getElementData(localPlayer, 'dead') == 1 then
				if not blockedCharacters[character] then
					cancelEvent()
				end
            end
        end
    end
)
