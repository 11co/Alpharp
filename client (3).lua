function clearMemory() local oldGarbage = math.floor(collectgarbage("count")) collectgarbage() outputDebugString(string.lower(getResourceName(getThisResource())).." collected "..oldGarbage-math.floor(collectgarbage("count")).." of "..oldGarbage.."KB") end setTimer(clearMemory, 1800000, 0) addCommandHandler("lag", clearMemory)

local font = "default-bold"
local barType = "rectangle"
local barR, barG, barB, barHex = 200, 50, 50, "#FF0000"
local showNametag = true

local badges = {}
local masks = {}

local avaibleFonts = {
    -- id, fontName, fontSize 
    [1] = { "Roboto", 10 },
    [2] = { "RobotoB", 9 },
    [3] = { "Bebas", 11 },
    [4] = { "BoldFont", 10 },
    [5] = { "OpenSans", 10 },
    [6] = { "RobotoL", 10 },
    [7] = { "TahomaBold", 10 },
    [8] = { "default-bold", false },
    [9] = { "default", false },
}

local avaibleColors = {
    ["red"] = { 200, 25, 25, "#DC1919" },
    ["blue"] = { 25, 200, 200, "#19C8C8" },
    ["yellow"] = { 200, 200, 0, "#C8C800" },
    ["green"] = { 0, 153, 0, "#009900" },
    ["orange"] = { 255, 128, 0, "#FF8000" },
    ["purple"] = { 102, 0, 204, "#6600CC" }
}


addEventHandler("onClientResourceStart", resourceRoot, function()
    reloadSettings()
    local nametagVisible = getElementData(localPlayer, "nametagVisible")
    showNametag = nametagVisible ~= false
    triggerServerEvent("nametag.requestInitialState", localPlayer)
    for key, value in pairs(exports['al_item']:getBadges()) do
        badges[value[1]] = { value[4][1], value[4][2], value[4][3], value[5] }
    end
    masks = exports['al_item']:getMasks()
end)

local reloadDatas = {
    ['toggleHuds'] = true,
    ['interface.nametagFont'] = true,
    ['interface.nametagBar'] = true,
    ['interface.nametagColor'] = true,
    ['account:username'] = true,
    ['showButtomHud'] = true,
    ['gameHoursPlayed'] = true,
    ['gameMinutePlayed'] = true,
    ['nametagVisible'] = true,
}

function scoreChangeTracker(theKey, oldValue, newValue)
    if (getElementType(source) == "player") then
        if theKey == "nametagVisible" then
            showNametag = newValue ~= false
            return
        end
        if reloadDatas[theKey] then
            reloadSettings()
        end
    end
end
addEventHandler("onClientElementDataChange", getLocalPlayer(), scoreChangeTracker)

addEvent("serverForceNametag", true)
addEventHandler("serverForceNametag", root, function(state)
    showNametag = state ~= false
end)

function reloadSettings()
    
    for key, value in pairs(exports['al_item']:getBadges()) do
        badges[value[1]] = { value[4][1], value[4][2], value[4][3], value[5] }
    end
    masks = exports['al_item']:getMasks()



    local newValue = getElementData(localPlayer, 'interface.nametagFont') or 9
    if avaibleFonts[newValue] then
        if avaibleFonts[newValue][2] then
            font = exports.assets:getFont(avaibleFonts[newValue][1], avaibleFonts[newValue][2])
        else
            font = avaibleFonts[newValue][1]
        end
    end

    barType = getElementData(localPlayer, 'interface.nametagBar') or "rectangle"

    local newValue = getElementData(localPlayer, 'interface.nametagColor')
    if not avaibleColors[newValue] then
        newValue = "red"
        setElementData(localPlayer, 'interface.nametagColor', "red")
    end

    barR, barG, barB, barHex =
        avaibleColors[newValue][1],
        avaibleColors[newValue][2],
        avaibleColors[newValue][3],
        avaibleColors[newValue][4]

    showIcons = getElementData(localPlayer, 'togIcons') or false
end

isAllowedBadge = {
    [122] = true,
    [123] = true,
    [124] = true,
    [125] = true,
    [135] = true,
    [136] = true,
    [158] = true,
    [168] = true,
    [144] = true,
    [145] = true,
    [146] = true,
    [147] = true,
    [148] = true,
    [149] = true,
    [150] = true,
    [121] = true,
    [137] = true,
    [138] = true,
    [139] = true,
}

function getPlayerIcons(player)
    icons = { }
    r, g, b = getBadgeColor(player)
    if not r then
        r, g, b = getPlayerNametagColor(player)
    end
    playerid = getElementData(player, 'playerid')
    name = getPlayerName(player):gsub("_", " ") .. " (" .. playerid .. ")"
    distance = distance or 0
    local tinted, masked = false, false
    local onVoice = getElementData(player, "onvoice")
    local badge = false

    if getElementData(player, "adminduty") == 1 and getElementData(player, 'hiddenadmin') ~= 1 then
        name = getElementData(player, "account:username") .. " (" .. playerid .. ")"
        table.insert(icons, "a" .. getElementData(player, "adminlevel") .. "_on")
    end

    if getElementData(player, "gmduty") == 1 and getElementData(player, 'hiddenadmin') ~= 1 then
        table.insert(icons, "a" .. getElementData(player, "adminlevel") .. "_on")
    end

    if (getElementData(player, "vip") or 0) > 0 then
        table.insert(icons, "vip" .. getElementData(player, "vip"))
    end

    local selected_sticker = getElementData(player, "selected_sticker") or 0
    if selected_sticker > 0 then
        table.insert(icons, "stickers/s" .. selected_sticker)
    end

    local selected_donate_sticker = getElementData(player, "selected_donate_sticker") or 0
    if selected_donate_sticker > 0 then
        table.insert(icons, "stickers/s" .. selected_donate_sticker)
    end

    if getElementData(player, "youtuber") == 1 then
        table.insert(icons, "youtuberEtiketi")
    end

    if getElementData(player, "writing") then
        table.insert(icons, "writing")
    end

    if getElementData(player, "dufflebagon") then
        table.insert(icons, "dufflebag")
    end

    if getElementData(player, "rp+") == 1 then
        table.insert(icons, "rp+")
    end

    if getElementData(player, "sr+") == 1 then
        table.insert(icons, "sr+")
    end

    if getElementData(player, "booster") == 1 then
        table.insert(icons, "booster")
    end

    if getElementData(player, "phoneMenu") then
        table.insert(icons, "phone")
    end

    if getElementData(player, "low_role_info") == 1 then
        table.insert(icons, "low_role_info")
    end

    if getElementData(player, "restrain") == 1 then
        table.insert(icons, "handcuffs")
    end

    if getElementData(localPlayer, 'togHoursIcons') then
        if getElementData(player, "hoursplayed") >= 8000 then
            table.insert(icons, "isimetiketleri43")
        elseif getElementData(player, "hoursplayed") >= 6000 then
            table.insert(icons, "isimetiketleri42")
        elseif getElementData(player, "hoursplayed") >= 4000 then
            table.insert(icons, "isimetiketleri30")
        elseif getElementData(player, "hoursplayed") >= 3000 then
            table.insert(icons, "isimetiketleri26")
        elseif getElementData(player, "hoursplayed") >= 2000 then
            table.insert(icons, "isimetiketleri25")
        elseif getElementData(player, "hoursplayed") >= 1000 then
            table.insert(icons, "isimetiketleri8")
        elseif getElementData(player, "hoursplayed") <= 50 then
            table.insert(icons, "isimetiketleri28")
        end
    end

    if (getElementData(player, "etiket") or 0) > 0 then
        table.insert(icons, 'isimetiketleri' .. getElementData(player, "etiket"))
    end

    local vehicle = getPedOccupiedVehicle(player)
    local windowsDown = vehicle and getElementData(vehicle, "window") == true

    if vehicle and not windowsDown and vehicle ~= getPedOccupiedVehicle(localPlayer) and getElementData(vehicle, "tinted") then
        local seat0 = getVehicleOccupant(vehicle, 0) == player
        local seat1 = getVehicleOccupant(vehicle, 1) == player

        if seat0 or seat1 then
            if distance > 1.4 then
                name = "Bilinmeyen Kisi (Cam Filmi) (" .. playerid .. ")"
                tinted = true
            end
        else
            name = "Bilinmeyen Kisi (Cam Filmi) (" .. playerid .. ")"
            tinted = true
        end

        local seat2 = getVehicleOccupant(vehicle, 2) == player
        local seat3 = getVehicleOccupant(vehicle, 3) == player

        if seat2 or seat3 then
            if distance > 1.4 then
                name = "Bilinmeyen Kisi (Cam Filmi) (" .. playerid .. ")"
                tinted = true
            end
        else
            name = "Bilinmeyen Kisi (Cam Filmi) (" .. playerid .. ")"
            tinted = true
        end
    end

    if windowsDown then
        table.insert(icons, 'window2')
    end

    for key, value in pairs(masks) do
        if getElementData(player, value[1]) then
            table.insert(icons, value[1])
            if value[4] then
                masked = true
            end
        end
    end

    if not tinted then

        if getElementData(player, "seatbelt") == true then
            table.insert(icons, 'seatbelt')
        end

        if getElementData(player, "smoking") == true then
            table.insert(icons, 'cigarette')
        end

        for k, v in pairs(badges) do
            local title = getElementData(player, k)
            if title then
                if isAllowedBadge[v[4]] then
                    table.insert(icons, 'bandana')
                    name = "Bilinmeyen Kisi (Bandana) (" .. playerid .. ")"
                elseif v[2] == 112 or v[2] == 64 then
                    table.insert(icons, 'police')
                    name = title .. "\n" .. name
                elseif v[5] == 56 then
                    table.insert(icons, 'mask')
                    name = "Bilinmeyen Kisi (Mask)"
                elseif v[5] == 26 then
                    table.insert(icons, 'gasmask')
                    name = "Bilinmeyen Kisi (Gaz Mask)"
                else
                    table.insert(icons, "badge" .. tostring(v[5] or 1))
                    name = title .. "\n" .. name
                    badge = true
                end
            end
        end

        if not tinted then
            if not forTopHUD then
                local health = getElementHealth(player)
                local tick = math.floor(getTickCount() / 1000) % 2
                if health <= 10 and tick == 0 then
                    table.insert(icons, 'bleeding')
                elseif (health <= 30) then
                    table.insert(icons, 'lowhp')
                end
            end

            if getPedArmor(player) > 50 then
                table.insert(icons, 'armour')
            end
        end

    end

    return icons, name, r, g, b, onVoice, badge
end

function renderNametag()
    if showNametag then
        for index, v in ipairs(getElementsByType("player")) do
            if isElementOnScreen(v) and getElementData(v, 'loggedin') == 1 then
                local x1, y1, z1 = getCameraMatrix()
                local x2, y2, z2 = getElementPosition(v)
                local vehicle = getPedOccupiedVehicle(v) or nil
                local collision, cx, cy, cz, element = processLineOfSight(x1, y1, z1, x2, y2, z2 + 1, true, true, true, true, false, false, true, false, vehicle)
                if not getElementData(v, "reconx") and not getElementData(v, "freecam:state") and not (getElementAlpha(v) < 255) then
                    local distance = getDistanceBetweenPoints3D(x1, y1, z1, x2, y2, z2)
                    if (not collision and distance <= 20) or (whereAim(v) and distance <= 250) then
                        local x, y, z = getElementPosition(v)
                        if not (isPedDucked(v)) then
                            z = z + 1
                        else
                            z = z + 0.5
                        end
                        local sx, sy = getScreenFromWorldPosition(x, y, z + 0.1)
                        if (sx and sy) then
                            local icons, name, r, g, b, onVoice, badge = getPlayerIcons(v)
                            local sx, sy = sx + 5, sy

                            local hpx, hpy, hpw, hph, height = sx - 57 / 2 - 7 + 8, sy - 10, 52, 8, 13

                            if barType == "rectangle" then
                                hpx, hpy, hpw, hph, height = sx - 57 / 2 - 7 + 8, sy + 5, 52, 8, 13
                                dxDrawRectangle(hpx - 1, hpy - 1, hpw + 2, hph + 2, tocolor(0, 0, 0, 255))
                                dxDrawRectangle(hpx - 1, hpy - 1, hpw + 2, hph + 2, tocolor(0, 0, 0, 255))
                                dxDrawRectangle(hpx - 0, hpy - 0, hpw + 0, hph + 0, tocolor(20, 20, 20, 255))
                                dxDrawRectangle(hpx + 1, hpy + 0.7, (50) * (getElementHealth(v) / 100), 6, tocolor(barR, barG, barB, 255))
                                if getPedArmor(v) > 0 then
                                    hpx, hpy, hpw, hph = sx - 57 / 2 - 7 + 8, sy + 17, 52, 8
                                    dxDrawRectangle(hpx - 1, hpy - 1, hpw + 2, hph + 2, tocolor(0, 0, 0, 255))
                                    dxDrawRectangle(hpx - 1, hpy - 1, hpw + 2, hph + 2, tocolor(0, 0, 0, 255))
                                    dxDrawRectangle(hpx - 0, hpy - 0, hpw + 0, hph + 0, tocolor(0, 0, 0, 255))
                                    dxDrawRectangle(hpx + 1, hpy + 1, (hpw - 2) * (getPedArmor(v) / 100), hph - 2, tocolor(200, 200, 200, 255))
                                end
                            elseif barType == "text" then
                                hpx, hpy, hpw, hph, height = sx - 57 / 2 - 7 + 8, sy + 5, 52, 8, 13
                                local sy = sy + 16
                                dxDrawText("HP: " .. math.floor(getElementHealth(v)) .. "%", sx + 1, sy + 1, sx + 1, sy + 1, tocolor(0, 0, 0), 1, font, "center", "bottom", false, false, false, true)
                                dxDrawText("#FFFFFFHP: " .. getVariableColor(math.floor(getElementHealth(v))) .. math.floor(getElementHealth(v)) .. "%", sx, sy, sx, sy, tocolor(255, 255, 255), 1, font, "center", "bottom", false, false, false, true)
                                if getPedArmor(v) > 0 then
                                    local sy = sy + 16
                                    height = height + 13
                                    dxDrawText("Zırh: " .. math.floor(getPedArmor(v)) .. "%", sx + 1, sy + 1, sx + 1, sy + 1, tocolor(0, 0, 0), 1, font, "center", "bottom", false, false, false, true)
                                    dxDrawText("#FFFFFFZırh: #777777" .. math.floor(getPedArmor(v)) .. "%", sx, sy, sx, sy, tocolor(255, 255, 255), 1, font, "center", "bottom", false, false, false, true)
                                end
                            end

                            local sx, sy = sx + 2, sy
                            dxDrawText(name, sx + 1, sy + 1, sx + 1, sy + 1, tocolor(0, 0, 0), 1, font, "center", "bottom", false, false, false)
                            dxDrawText(name, sx, sy, sx, sy, tocolor(r, g, b), 1, font, "center", "bottom", false, false, false)

                            if not showIcons then
                                local left = #icons * 13 + 1
                                local xpos = 0
                                for k, v in ipairs(icons) do
                                    dxDrawImage(hpx + (k * 27) - left, hpy + height, 25, 25, "samp/" .. v .. ".png", 0, 0, 0, tocolor(255, 255, 255, 235))
                                    xpos = xpos + 25
                                end
                            end

                            local isMinimized = afkPlayers[v]

                            if isMinimized then
                                local tickCountGap = getTickCount() - isMinimized
                            
                                -- Calculate time (hours, minutes, seconds)
                                local hours = math.floor(tickCountGap / 3600000)
                                local minutes = math.floor((tickCountGap % 3600000) / 60000)
                                local seconds = math.floor((tickCountGap % 60000) / 1000)
                            
                                -- Format time with leading zeros
                                local timeString = string.format("AFK (%02d:%02d:%02d)", hours, minutes, seconds)
                            
                                -- Adjust Y position based on badge presence
                                sy = sy - (badge and 35 or 15)
                            
                                -- Draw text once with optimized parameters
                                dxDrawText(timeString, sx + 1, sy, sx + 1, sy + 1, tocolor(0, 0, 0), 1, font, "center", "bottom", false, false, false)
                                dxDrawText(timeString, sx, sy, sx, sy, tocolor(200, 25, 25), 1, font, "center", "bottom", false, false, false)
                            end
                            

                            local deadPlayer = getElementData(v, "dead")

                            if deadPlayer == 1 then
                                if badge then
                                    sy = sy - 35
                                else
                                    sy = sy - 15
                                end
                                dxDrawText("[Baygın]", sx + 1, sy, sx + 1, sy + 1, tocolor(0, 0, 0), 1, font, "center", "bottom", false, false, false)
                                dxDrawText("[Baygın]", sx, sy, sx, sy, tocolor(200, 25, 25), 1, font, "center", "bottom", false, false, false)
                            end

                            local rkPlayer = getElementData(v, "rkOn")

                            if rkPlayer == 1 then
                                if badge then
                                   sy = sy - 35
                                else
                                   sy = sy - 15
                                end
                                dxDrawText("[RK]", sx + 1, sy, sx + 1, sy + 1, tocolor(0, 0, 0), 1, font, "center", "bottom", false, false, false)
                                dxDrawText("[RK]", sx, sy, sx, sy, tocolor(200, 200, 25), 1, font, "center", "bottom", false, false, false)
                           end

                            if getElementData(localPlayer, 'togNametagVoiceIcon') then
                                if onVoice then
                                    local voiceMode = getElementData(v, "currentVoice") or 1
                                    local hours = getElementData(v, 'hoursplayed')
                                    if voiceMode == 3 then
                                       return
                                    end
                                    
                                    if hours < 100 then
                                        r, g, b = 255, 255, 255
                                    elseif hours < 250 then
                                        r, g, b = 9, 142, 237
                                    elseif hours < 350 then
                                        r, g, b = 255, 48, 48
                                    elseif hours < 500 then
                                        r, g, b = 122, 103, 238
                                    elseif hours < 750 then
                                        r, g, b = 60, 179, 113
                                    elseif hours < 1000 then
                                        r, g, b = 255, 69, 0
                                    elseif hours < 1250 then
                                        r, g, b = 0, 245, 255
                                    elseif hours < 1500 then
                                        r, g, b = 139, 101, 139
                                    elseif hours < 1750 then
                                        r, g, b = 112, 128, 144
                                    elseif hours < 2000 then
                                        r, g, b = 74, 128, 72
                                    elseif hours < 2250 then
                                        r, g, b = 65, 105, 225
                                    elseif hours < 2500 then
                                        r, g, b = 255, 255, 0
                                    elseif hours < 2750 then
                                        r, g, b = 255, 105, 180
                                    elseif hours < 3000 then
                                        r, g, b = 128, 0, 0
                                    elseif hours < 100000 then
                                        r, g, b = 128, 0, 0
                                    end
                                    
                                    local iconPath = ":account/files/alphalogo.png"

                                    if badge then
                                        dxDrawImage(sx - 28, sy - 80, 50, 50, iconPath, 0, 0, 0, tocolor(r, g, b))
                                    else
                                        dxDrawImage(sx - 28, sy - 65, 50, 50, iconPath, 0, 0, 0, tocolor(r, g, b))
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
    end
end
--addEventHandler('onClientRender', root, renderNametag)
setTimer(renderNametag, 0, 0)

function whereAim(thePlayer)
    if not isElement(thePlayer) then return false end
    if getElementType(thePlayer) ~= "player" then return false end
    if not isElementStreamedIn(thePlayer) then return false end

    local target = getPedTarget(localPlayer)
    if not target or not isElement(target) then return false end

    return target == thePlayer and getPedControlState(localPlayer, "aim_weapon")
end

function getVariableColor(variable)
    if (variable) > 50 then
        return barHex
    elseif (variable) >= 30 and (variable) <= 50 then
        return "#f1c40f"
    elseif (variable) <= 29 then
        return "#ff0000"
    end
end


function getBadgeColor(player)
    for k, v in pairs(badges) do
        if getElementData(player, k) then
            return unpack(badges[k])
        end
    end
end

setTimer(
        function()
            for key, value in ipairs(getElementsByType("player"), root, true) do
                local rot = getPedCameraRotation(value)
                local x, y, z = getElementPosition(value)
                local sx, sy = getScreenFromWorldPosition(x, y, z)
                local sxx, syy = guiGetScreenSize()
                local vx = x + math.sin(math.rad(rot)) * 10
                local vy = y + math.cos(math.rad(rot)) * 10
                local _, _, vz = getWorldFromScreenPosition(sxx, syy, 1)
                if getElementData(value, "kafa") == 1 then

                else
                    setPedAimTarget(value, vx, vy, vz)
                    setPedLookAt(value, vx, vy, vz)
                end
            end
        end
, 90, 0)

function deneme ()
    if getElementData(getLocalPlayer(), "kafa") == 1 then
        setElementData(localPlayer, "kafa", 0, false)
        outputChatBox("#575757Alpha:#ffffff Kafa çevirme açıldı.", 0, 255, 0, true)
    else
        setElementData(getLocalPlayer(), "kafa", 1, false)
        outputChatBox("#575757Alpha:#ffffff Kafa çevirme kapatıldı.", 255, 0, 0, true)
    end
end
addCommandHandler("kafacevir", deneme)

local zaman = {}
addEventHandler("onClientMinimize", getRootElement(),
        function()
            local logged = getElementData(localPlayer, "account:loggedin")
            if (logged == true) then
                reloadSettings()
                setElementData(localPlayer, "hud:minimized", true, false)
                setElementData(localPlayer, "sayac:saniye", 0, false)
                setElementData(localPlayer, "sayac:dakika", 0, false)
                setElementData(localPlayer, "sayac:saat", 0, false)
                saniye = getElementData(localPlayer, "sayac:saniye")
                dakika = getElementData(localPlayer, "sayac:dakika")
                saat = getElementData(localPlayer, "sayac:saat")
                zaman[localPlayer] = setTimer(function()
                    saniye = math.floor(saniye) + 1
                    setElementData(localPlayer, "sayac:saniye", saniye, false)
                    if saniye >= 60 then
                        saniye = 0
                        setElementData(localPlayer, "sayac:saniye", 0, false)
                        dakika = math.floor(dakika) + 1
                        setElementData(localPlayer, "sayac:dakika", dakika, false)
                    end
                    if dakika >= 60 then
                        dakika = 0
                        setElementData(localPlayer, "sayac:dakika", 0, false)
                        saat = math.floor(saat) + 1
                        setElementData(localPlayer, "sayac:saat", saat, false)
                    end
                end, 1000, 0)
            end
        end
)

addEventHandler("onClientRestore", getRootElement(),
        function()
            local logged = getElementData(localPlayer, "account:loggedin")
            if (logged == true) then
                reloadSettings()
                setElementData(localPlayer, "hud:minimized", false, false)
                saniye = 0
                dakika = 0
                saat = 0
                setElementData(localPlayer, "sayac:saniye", 0, false)
                setElementData(localPlayer, "sayac:dakika", 0, false)
                setElementData(localPlayer, "sayac:saat", 0, false)
                if isTimer(zaman[localPlayer]) then
                    killTimer(zaman[localPlayer])
                end
            end
        end
)


-- setElementData(localPlayer, 'rkOn', 0)
