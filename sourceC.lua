local sx, sy = guiGetScreenSize()
Roboto11 = dxCreateFont("assets/fonts/Roboto-Regular.ttf", 11, false, "antialiased")

cache = {
    entry_colshape = nil,
    entry_colshape_id = nil,
}

texts = ""
addEvent(getResourceName(getThisResource()) .. ">>" .. "house>>robber", true)
addEventHandler(getResourceName(getThisResource()) .. ">>" .. "house>>robber", root,
        function(player, state)
            if state == "house" then
                local robberID = cache.entry_colshape_id or false
                if robberID then
                    triggerServerEvent("house.robber.start", localPlayer, robberID)
                    local random_numbers = math.random(1, 3)
                    if random_numbers == 1 or random_numbers == 2 then
                        if exports['al_item']:hasItem(629, 1) then
                            blackGround('true')
                            x, y, z, int, dim = unpack(Config.settings.house_pos[robberID].house_pos)
                            setElementPosition(localPlayer, x, y, z)
                            setElementInterior(localPlayer, int)
                            setElementDimension(localPlayer, dim)
                            addEventHandler('onClientRender', root, renderSound)
                            robber_state = false
                            setPedAnimation(localPlayer)

                            robberState = true
                        else
                            outputChatBox('[!]#ffffff Güzel denemeydi :)', 255, 0, 0, true)
                            setPedAnimation(localPlayer)
                        end
                    else
                        triggerServerEvent('house.robber.removeItem', localPlayer, localPlayer)
                        outputChatBox('[!]#ffffff Maymuncuk kırıldı.', 255, 0, 0, true)
                        setPedAnimation(localPlayer)
                    end
                else
                    outputChatBox("[!]#ffffff Eve giriş yapılamadı. Lütfen bir ÜYK üyesine bildiriniz.", 255, 0, 0, true)
                end
            elseif state == "item" then
                local robberID = cache.entry_colshape_id or false
                if robberID then
                    triggerServerEvent('house.robber.giveItem', localPlayer, robberID)
                    robber_state = false
                    setPedAnimation(localPlayer)
                end
            elseif state == 'exit' then
                local robberID = cache.entry_colshape_id or false
                if robberID then
                    triggerServerEvent("house.robber.stop", localPlayer)
                    Timer(function()
                        blackGround('true')
                    end, 1500, 1)
                    x, y, z, int, dim = unpack(Config.settings.house_pos[robberID].entry_pos)
                    setElementPosition(localPlayer, x, y, z)
                    setElementInterior(localPlayer, 0)
                    setElementDimension(localPlayer, 0)
                    removeRobber()
                    robber_remove = nil
                    robberState = nil
                else
                    outputChatBox("[!]#ffffff Evden çıkış yapılamadı. Lütfen bir ÜYK üyesine bildiriniz.", 255, 0, 0, true)
                end
            end
        end
)

size = 0
renderSound = function()
    if localPlayer.interior <= 0 then
        removeEventHandler('onClientRender', root, renderSound)
        return
    end
    if robber_state then
        size = 0
        return
    end
    w, h = 300, 40
    x, y, w, h = sx / 2 - w / 2, sy - 120, w, h
    dxDrawRectangle(x, y, w, h, tocolor(0, 0, 0, 100))
    x, y, w, h = x + 4, y + 4, w - 8, h - 8
    dxDrawRectangle(x, y, w, h, tocolor(0, 0, 0, 100))
    dxDrawRectangle(x, y, w, 30, tocolor(0, 0, 0, 100))
    local speedms, speedkmh, speedmph = getElementSpeed(localPlayer), getElementSpeed(localPlayer, 1), getElementSpeed(localPlayer, 2)
    local roundedSpeedkmh = math.floor(speedkmh) == speedkmh and speedkmh or string.format(speedkmh, "%.1f")
    local speedoText = math.floor(roundedSpeedkmh)
    if tonumber(speedoText) > 3 then
        if size < 292 then
            size = size + 1
        elseif size > 291 then
            outputChatBox('[!]#ffffff Ev sahibi uyandı. Polise ihbar verdi.', 255, 0, 0, true)
            local robberID = cache.entry_colshape_id or false
            peds[robberID]:setAnimation("FOOD", "FF_Sit_Look")
            triggerServerEvent('house.robber.alert', localPlayer, localPlayer, robberID)
            removeEventHandler('onClientRender', root, renderSound)
            robber_remove = true

            x, y, z = unpack(Config.settings.house_pos[robberID].ped_pos)
            random_sound = math.random(1, #Config.settings.sounds)

            outputChatBox('Ev sahibi bağırarak : ' .. Config.settings.sounds[random_sound][2], 255, 255, 255, true)
            sound = playSound3D('assets/sounds/' .. random_sound .. '.mp3', x, y, z)

            sound.interior = localPlayer.interior
            sound.dimension = localPlayer.dimension

        end
    else
        if size > 0 then
            size = size - 1
        end
    end
    sizes = math.floor(size / 2.92)
    if sizes >= 90 then
        rr, gg, bb = 214, 56, 56
    elseif sizes >= 80 then
        rr, gg, bb = 212, 78, 78
    elseif sizes >= 70 then
        rr, gg, bb = 214, 94, 94
    elseif sizes >= 60 then
        rr, gg, bb = 219, 114, 114
    elseif sizes >= 50 then
        rr, gg, bb = 224, 130, 130
    elseif sizes >= 40 then
        rr, gg, bb = 232, 151, 151
    elseif sizes >= 30 then
        rr, gg, bb = 235, 176, 176
    elseif sizes >= 20 then
        rr, gg, bb = 237, 202, 202
    elseif sizes >= 10 then
        rr, gg, bb = 240, 221, 221
    elseif sizes >= 0 then
        rr, gg, bb = 237, 237, 237
    end
    dxDrawRectangle(x, y, size, 30, tocolor(rr, gg, bb, 70))
    dxDrawText('Ayak Sesi: %' .. sizes, x, y, x + w, y + 30, tocolor(255, 255, 255), 1, Roboto11, "center", "center")
end
addEventHandler('onClientRender', root, renderSound)

addEventHandler("onClientColShapeHit", getResourceRootElement(getThisResource()),
        function(element, matchingDimension)
            if (element == localPlayer) then
                if source:getData("house.robber") then
                    if source:getData("house.robber.ID") > 0 then
                        if localPlayer.interior <= 0 then
                            if source:getData("house.robber.state") == "entry" then
                                if exports['al_item']:hasItem(629, 1) then
                                    if isTimer(delayTimer) then
                                        exports.infobox:addBox('info', 'Bu evi soymak için 50 saniye beklemelisin.')
                                        return
                                    end
                                    cache = {
                                        entry_colshape = source,
                                        entry_colshape_id = tonumber(source:getData("house.robber.ID"))
                                    }
                                    texts = "Eve Girmek İçin [E] basınız."
                                    addEventHandler("onClientRender", root, renderText)
                                    robber_state = true
                                end
                            end
                        elseif localPlayer.interior > 0 then
                            if source:getData("house.robber.state") == "exit" then
                                if robberState then
                                    delayTimer = Timer(function()
                                    end, 500 * 60 * 2, 1)
                                    cache = {
                                        entry_colshape = source,
                                        entry_colshape_id = tonumber(source:getData("house.robber.ID"))
                                    }
                                    texts = "Çıkmak için [E] basınız."
                                    addEventHandler("onClientRender", root, renderText)
                                    robber_state = true
                                end
                            end
                        end
                    end
                end
            end
        end
)

addEventHandler("onClientColShapeLeave", getResourceRootElement(getThisResource()),
        function(element, matchingDimension)
            if (element == localPlayer) then
                if source:getData("house.robber") then
                    if source:getData("house.robber.ID") > 0 then
                        if localPlayer.interior <= 0 then
                            if source:getData("house.robber.state") == "entry" then
                                removeEventHandler("onClientRender", root, renderText)
                                texts = ""
                                robber_state = false
                            end
                        elseif localPlayer.interior > 0 then
                            if source:getData("house.robber.state") == "exit" then
                                removeEventHandler("onClientRender", root, renderText)
                                texts = ""
                                robber_state = false
                            end
                        end
                    end
                end
            end
        end
)

local sx, sy = guiGetScreenSize()
Roboto11 = dxCreateFont("assets/fonts/Roboto-Regular.ttf", 11, false, "antialiased")
Roboto12 = dxCreateFont("assets/fonts/Roboto-Regular.ttf", 15, false, "antialiased")

lastClick = 0

renderText = function()
    w, h = 300, 40
    x, y, w, h = sx / 2 - w / 2, sy - 120, w, h
    dxDrawRectangle(x, y, w, h, tocolor(0, 0, 0, 100))
    x, y, w, h = x + 4, y + 4, w - 8, h - 8
    dxDrawRectangle(x, y, w, h, tocolor(0, 0, 0, 100))
    dxDrawRectangle(x, y, w, 30, tocolor(0, 0, 0, 100))
    dxDrawText(texts, x, y, x + w, y + 30, tocolor(255, 255, 255), 1, Roboto11, "center", "center")
    if getKeyState("e") and lastClick + 200 <= getTickCount() then
        lastClick = getTickCount()
        if texts == "Eve Girmek İçin [E] basınız." then
            if exports['al_item']:hasItem(629, 1) then
                local robberID = cache.entry_colshape_id or false
                local requiredPlayer = 0
                local factionID = 0

                if robberID >= 1 and robberID <= 4 then
                    requiredPlayer = 3
                    factionID = 1
                elseif robberID >= 5 and robberID <= 6 then
                    requiredPlayer = 3
                    factionID = 4
                end

                local player = 5
                for index, value in ipairs(getElementsByType("player")) do
                    if getElementData(value, 'faction') == factionID then
                        if getElementData(value, "duty") > 0 then
                            player = player + 1
                        end
                    end
                end

                if player < requiredPlayer then
                    if robberID >= 1 and robberID <= 4 then
                        outputChatBox("[!]#ffffffEv soygunu yapmak için en az " .. requiredPlayer .. " polis olması gerekli.", 0, 255, 255, true)
                    elseif robberID >= 5 and robberID <= 6 then
                        outputChatBox("[!]#ffffffEv soygunu yapmak için en az " .. requiredPlayer .. " jandarma olması gerekli.", 0, 255, 255, true)
                    end
                    return false
                end

                startMinigame("chopping",
                        {
                            ["color"] = tocolor(76, 76, 76, 220),
                            ["text"] = "Eve Giriliyor.",
                            ["state"] = "house",
                            ["successEvent"] = getResourceName(getThisResource()) .. ">>" .. "house>>robber"
                        }
                )
                setPedAnimation(localPlayer, "BD_FIRE", "wash_up")
            else
                outputChatBox('[!]#ffffff Güzel denemeydi ;) ', 255, 0, 0, true)
                removeEventHandler("onClientRender", root, renderText)
                texts = ""
            end
        elseif texts == "Çıkmak için [E] basınız." then
            startMinigame("chopping",
                    {
                        ["color"] = tocolor(76, 76, 76, 220),
                        ["text"] = "Evden Çıkış Yapılıyor.",
                        ["state"] = "exit",
                        ["successEvent"] = getResourceName(getThisResource()) .. ">>" .. "house>>robber"
                    }
            )
        end
        removeEventHandler("onClientRender", root, renderText)
        texts = ""
    end
end

addEventHandler('onClientRender', root, function()
    local robberID = cache.entry_colshape_id or false
    if robber_remove then
        return
    end
    if robberID then
        if robberState then
            for key, value in ipairs(Config.settings.house_pos[robberID].robber_pos) do
                x, y, z, text, state = unpack(value)
                local x2, y2, z2 = getCameraMatrix()
                local distance = 10
                local height = 1
                if (isLineOfSightClear(x, y, z + 2, x2, y2, z2)) then
                    local sx, sy = getScreenFromWorldPosition(x, y, z + height)
                    if (sx) and (sy) then
                        local distanceBetweenPoints = getDistanceBetweenPoints3D(x, y, z, x2, y2, z2)
                        if (distanceBetweenPoints < distance) then
                            sy = sy + 60
                            if state then
                                dxDrawText(text .. ' [E]', sx, sy, sx, sy, tocolor(0, 0, 0, 255), 1 - distanceBetweenPoints / distance, Roboto12, "center", "center", true, true, true, true)
                                dxDrawText(text .. ' #71cb71[E]', sx + 2, sy + 2, sx, sy, tocolor(250, 250, 250, 255), 1 - distanceBetweenPoints / distance, Roboto12, "center", "center", true, true, true, true)
                                if getDistanceBetweenPoints3D(x, y, z, x2, y2, z2) < 4 then
                                    if getKeyState("e") and lastClick + 200 <= getTickCount() then
                                        lastClick = getTickCount()
                                        Config.settings.house_pos[robberID].robber_pos[key][5] = false
                                        robber_state = true
                                        startMinigame("chopping",
                                                {
                                                    ["color"] = tocolor(93, 182, 229, 220),
                                                    ["text"] = text .. ' aranıyor.',
                                                    ["state"] = "item",
                                                    ["successEvent"] = getResourceName(getThisResource()) .. ">>" .. "house>>robber"
                                                }
                                        )
                                        setPedAnimation(localPlayer, "BD_FIRE", "wash_up")
                                    end
                                end
                            else
                                dxDrawText('[Boş]', sx, sy, sx, sy, tocolor(0, 0, 0, 255), 1 - distanceBetweenPoints / distance, Roboto12, "center", "center", true, true, true, true)
                                dxDrawText('#c25050[Boş]', sx + 2, sy + 2, sx, sy, tocolor(255, 255, 255, 255), 1 - distanceBetweenPoints / distance, Roboto12, "center", "center", true, true, true, true)
                            end
                        end
                    end
                end
            end
        end
    end
end)

peds = {}
removeRobber = function()
    for key, value in ipairs(peds) do
        if isElement(value) then
            value:destroy()
        end
    end
    pedLoad()
    for key, value in pairs(Config.settings.house_pos[cache.entry_colshape_id].robber_pos) do
        if not value[5] then
            value[5] = true
        end
    end
    cache = {
        entry_colshape = nil,
        entry_colshape_id = nil,
    }
    texts = ""
    size = 0
    robber_state = false
end

pedLoad = function()
    for key, data in ipairs(Config.settings.house_pos) do
        peds[key] = createPed(data.ped_pos[9], data.ped_pos[1], data.ped_pos[2], data.ped_pos[3], data.ped_pos[4])
        setElementDimension(peds[key], data.ped_pos[6])
        setElementInterior(peds[key], data.ped_pos[5])
        setPedAnimation(peds[key], data.ped_pos[7], data.ped_pos[8], -1, true, false, false)
        setElementFrozen(peds[key], true)
    end
end
addEventHandler('onClientResourceStart', resourceRoot, pedLoad)

function getElementSpeed(theElement, unit)
    assert(isElement(theElement), "Bad argument 1 @ getElementSpeed (element expected, got " .. type(theElement) .. ")")
    local elementType = getElementType(theElement)
    assert(elementType == "player" or elementType == "ped" or elementType == "object" or elementType == "vehicle" or elementType == "projectile", "Invalid element type @ getElementSpeed (player/ped/object/vehicle/projectile expected, got " .. elementType .. ")")
    assert((unit == nil or type(unit) == "string" or type(unit) == "number") and (unit == nil or (tonumber(unit) and (tonumber(unit) == 0 or tonumber(unit) == 1 or tonumber(unit) == 2)) or unit == "m/s" or unit == "km/h" or unit == "mph"), "Bad argument 2 @ getElementSpeed (invalid speed unit)")
    unit = unit == nil and 0 or ((not tonumber(unit)) and unit or tonumber(unit))
    local mult = (unit == 0 or unit == "m/s") and 50 or ((unit == 1 or unit == "km/h") and 180 or 111.84681456)
    return (Vector3(getElementVelocity(theElement)) * mult).length
end

startAnimation = "InOutQuad"
startAnimationTime = 250

blackGround = function(state)
    if state == 'true' then
        chopAnimTick = getTickCount()
        addEventHandler('onClientRender', root, black)
    else
        chopAnimTick = getTickCount()
        removeEventHandler('onClientRender', root, black)
    end
end

black = function()
    local nowTick = getTickCount()
    local elapsedTime = nowTick - chopAnimTick
    local duration = 5 * 1000
    local progress = elapsedTime / duration
    local alph = interpolateBetween(
            255, 0, 0,
            0, 0, 0,
            progress, startAnimation
    )
    dxDrawRectangle(0, 0, 9999, 9999, tocolor(0, 0, 0, alph))
    if alph <= 1 then
        blackGround()
    end
end 
