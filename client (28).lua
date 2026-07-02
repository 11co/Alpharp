local screen = Vector2(guiGetScreenSize())
local pdcase = {}

iem = createPed(268, 240.462890625, 112.908203125, 1003.21875, 270.60562133789)
setElementDimension(iem, 3)
setElementInterior(iem, 10)
setElementFrozen(iem, true)

jgk = createPed(282, 251.255859375, 67.810546875, 1003.640625, 89.257019042969)
setElementDimension(jgk, 325)
setElementInterior(jgk, 6)
setElementFrozen(jgk, true)

addEventHandler('onClientClick', root,
    function(button, state, absoluteX, absoluteY, worldX, worldY, worldZ, clickedElement)
        if not getPedOccupiedVehicle(localPlayer) then
            local x, y, z = getElementPosition(localPlayer)
            if getDistanceBetweenPoints3D(worldX, worldY, worldZ, x, y, z) <= 5 then
                if state == 'down' then
                    if clickedElement then
                        if clickedElement == iem or clickedElement == jgk then
                            if getElementData(localPlayer, 'faction') == 1 or getElementData(localPlayer, 'faction') == 4 then
                                exports.infobox:addBox('error', 'Bu arayuzu legaller kullanamaz.')
                                return false
                            end
                            triggerServerEvent('pdcase -> getInventory', localPlayer, localPlayer)
                        end
                    end
                end
            end
        end
    end
)

local function getActiveInventory()
    if pdcase.mode == 'destroyed' then
        return pdcase.destroyed or {}
    end

    return pdcase.inventory or {}
end

function togglePDCase(inventory, destroyed)
    inventory = inventory or pdcase.inventory or {}
    destroyed = destroyed or pdcase.destroyed or {}

    if #inventory > 0 or #destroyed > 0 then
        if not pdcase.toggle then
            addEventHandler('onClientRender', root, renderPDCase)
            pdcase.toggle = true
            pdcase.click = 0
            pdcase.inventory = inventory
            pdcase.destroyed = destroyed
            pdcase.mode = #inventory > 0 and 'case' or 'destroyed'

            pdcase.anim = {}
            pdcase.anim.tick = getTickCount()
            pdcase.anim.state = 'open'
        else
            pdcase.anim.tick = getTickCount()
            pdcase.anim.state = 'close'
        end
    else
        exports.infobox:addBox('error', 'Kasada veya imha gecmisinde silah bulunmuyor.')
    end
end
addEvent('pdcase -> send', true)
addEventHandler('pdcase -> send', root, togglePDCase)

local function drawHeaderButton(icon, bx, by, color, hoverColor, onClick)
    local hovered = isInBox(bx, by, 25, 25)
    dxDrawText(icon, bx, by, 0, 0, hovered and hoverColor or color, 1, fonts.FAL_big)

    if hovered and getKeyState('mouse1') and pdcase.click + 200 <= getTickCount() then
        pdcase.click = getTickCount()
        onClick()
    end
end

function renderPDCase()
    local duration = (getTickCount() - pdcase.anim.tick) / 500
    if pdcase.anim.state == 'open' then
        alpha = interpolateBetween(15, 0, 0, 240, 0, 0, duration, 'Linear')
    elseif pdcase.anim.state == 'close' then
        alpha = interpolateBetween(240, 0, 0, 15, 0, 0, duration, 'Linear')
        if duration > 1 then
            pdcase.toggle = false
            removeEventHandler('onClientRender', root, renderPDCase)
        end
    end

    local activeInventory = getActiveInventory()
    w, h = 850, math.min(130 + (#activeInventory * 45), 120 + (25 * 45))
    x, y = (screen.x - w) / 2, (screen.y - h) / 2

    roundedRectangle('index'..h, x, y, w, h, tocolor(15, 15, 15, alpha), 15)

    drawHeaderButton('', x + 25, y + 32, tocolor(30, 100, 150, alpha), tocolor(150, 30, 30, alpha), function()
        togglePDCase(pdcase.inventory, pdcase.destroyed)
    end)

    local title = pdcase.mode == 'destroyed' and 'imha edilen silahlar' or 'esya kasasi'
    local description = pdcase.mode == 'destroyed'
        and 'buradan son imha edilen silahlarinizi gorebilirsiniz.'
        or 'buradan polisin veya jandarmanin sizden aldigi esyalari geri alabilirsiniz.'

    dxDrawText(title, x + 65, y + 25, 0, 0, tocolor(30, 100, 150, alpha), 1, fonts.medium)
    dxDrawText(description, x + 65, y + 45, 0, 0, tocolor(150, 150, 150, alpha), 1, fonts.regular)

    if #pdcase.inventory > 0 and pdcase.mode == 'case' then
        drawHeaderButton('', x + w - 55, y + 32, tocolor(150, 150, 150, alpha), tocolor(150, 150, 35, alpha), function()
            togglePDCase(pdcase.inventory, pdcase.destroyed)
            triggerServerEvent('pdcase -> collect', localPlayer, localPlayer)
        end)
    end

    drawHeaderButton('', x + w - 95, y + 32, pdcase.mode == 'destroyed' and tocolor(150, 150, 35, alpha) or tocolor(150, 150, 150, alpha), tocolor(150, 150, 35, alpha), function()
        if #pdcase.destroyed > 0 then
            if pdcase.mode == 'destroyed' and #pdcase.inventory == 0 then
                exports.infobox:addBox('error', 'Kasada silah bulunmuyor.')
            else
                pdcase.mode = pdcase.mode == 'destroyed' and 'case' or 'destroyed'
            end
        else
            exports.infobox:addBox('error', 'Imha edilen silah gecmisi bulunmuyor.')
        end
    end)

    local lastColumn = pdcase.mode == 'destroyed' and 'ne zaman imha edildi?' or 'ne kadar daha kalacak?'
    dxDrawText('esya adi '..string.rep(' ', 85)..' alan kisi '..string.rep(' ', 30)..lastColumn, x + 45, y + 85, 0, 0, tocolor(150, 150, 150, alpha), 1, fonts.medium)
    dxDrawRectangle(x + 15, y + 120, w - 30, 1, tocolor(100, 100, 100, alpha))

    for index, value in ipairs(activeInventory) do
        local rowY = y + 100 + (index * 35)
        dxDrawText('>', x + 30, rowY, 0, 0, tocolor(30, 100, 150, alpha), 1, fonts.FAL)
        dxDrawText(exports['al_item']:getItemName(value.item, value.value), x + 70, rowY, 0, 0, tocolor(150, 150, 150, alpha), 1, fonts.regular)
        dxDrawText(value.police, x + 480, rowY, x + 480, 0, tocolor(150, 150, 150, alpha), 1, fonts.regular, 'center')

        if pdcase.mode == 'destroyed' then
            dxDrawText(formatTimestamp(value.destroyed_at), x + w - 25, rowY, x + w - 25, 0, tocolor(150, 150, 150, alpha), 1, fonts.regular, 'right')
        elseif value.retractable - getRealTime().timestamp < 0 then
            dxDrawText('Alinabilir', x + w - 125, rowY, x + w - 125, 0, tocolor(150, 150, 150, alpha), 1, fonts.regular, 'center')
        else
            dxDrawText(secondsToTimeDesc(value.retractable - getRealTime().timestamp), x + w - 25, rowY, x + w - 25, 0, tocolor(150, 150, 150, alpha), 1, fonts.regular, 'right')
        end
    end
end

function formatTimestamp(timestamp)
    local realTime = getRealTime(tonumber(timestamp) or 0)

    return string.format('%02d.%02d.%04d %02d:%02d', realTime.monthday, realTime.month + 1, realTime.year + 1900, realTime.hour, realTime.minute)
end

function secondsToTimeDesc(seconds)
    if seconds then
        local results = {}
        local sec = (seconds % 60)
        local min = math.floor((seconds % 3600) / 60)
        local hou = math.floor((seconds % 86400) / 3600)
        local day = math.floor(seconds / 86400)

        if day > 0 then table.insert(results, day .. (day == 1 and " gun" or " gun")) end
        if hou > 0 then table.insert(results, hou .. (hou == 1 and " saat" or " saat")) end
        if min > 0 then table.insert(results, min .. (min == 1 and " dakika" or " dakika")) end
        if sec > 0 then table.insert(results, sec .. (sec == 1 and " saniye" or " saniye")) end

        return string.reverse(table.concat(results, ", "):reverse():gsub(" ,", " dna ", 1))
    end
    return ""
end
