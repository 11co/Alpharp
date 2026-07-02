TopTenUI = {}
TopTenUI.__index = TopTenUI

local function formatMoney(amount)
    if not amount then return "0" end
    local num = tonumber(amount) or 0
    local formatted = string.format("%.0f", num)
    while true do
        local k
        formatted, k = string.gsub(formatted, "^(-?%d+)(%d%d%d)", '%1.%2')
        if (k == 0) then break end
    end
    return formatted
end

function TopTenUI:new()
    local instance = setmetatable({}, TopTenUI)
    instance.visible = false
    instance.screenW, instance.screenH = guiGetScreenSize()
    instance.dataLoaded = false
    instance.animState = "closed"
    instance.animStart = 0
    instance.alpha = 0
    
    instance.w, instance.h = 1100, 780 
    instance.x, instance.y = (instance.screenW - instance.w) / 2, (instance.screenH - instance.h) / 2
    instance.baseY = instance.y 
    
    instance.rt = dxCreateRenderTarget(instance.w, instance.h, true)
    
    instance.fontTitle = exports.gold_library:getFont("sf-bold", 18) or "default-bold"
    instance.fontHeader = exports.gold_library:getFont("sf-bold", 10) or "default-bold"
    instance.fontHeader2 = exports.gold_library:getFont("sf-medium", 10) or "default-bold"
    instance.fontNormal = exports.gold_library:getFont("sf-medium", 9) or "default"
    instance.icon2 = exports.gold_library:getFont("FontAwesome", 14) or "default"

    instance.renderFunc = function() instance:render() end
    instance.clickFunc = function(button, state, cx, cy) instance:onClick(button, state, cx, cy) end
    
    addEvent("gold_top10:receiveData", true)
    addEventHandler("gold_top10:receiveData", root, function(...) instance:receiveData(...) end)
    
    addCommandHandler("top10", function() instance:toggle() end)
    return instance
end

function TopTenUI:toggle()
    if self.animState == "opening" or self.animState == "closing" then return end 
    if not self.visible then
        self.visible = true
        self.animState = "opening"
        self.animStart = getTickCount()
        self.dataLoaded = false
        triggerServerEvent("gold_top10:requestData", localPlayer)
        addEventHandler("onClientRender", root, self.renderFunc)
        addEventHandler("onClientClick", root, self.clickFunc)
        showCursor(true)
    else
        self.animState = "closing"
        self.animStart = getTickCount()
        showCursor(false)
    end
end

function TopTenUI:receiveData(moneyData, playtimeData, activeSessionData, topBakiyeData)
    local function processData(sourceData, suffix, isMoney)
        local tbl = {}
        for i, row in ipairs(sourceData or {}) do
            local valStr = isMoney and ("₺" .. formatMoney(tonumber(row.value) or 0)) or (tostring(row.value) .. " " .. suffix)
            table.insert(tbl, {
                name = string.gsub(row.charactername or "Bilinmiyor", "_", " "),
                val = valStr
            })
        end
        return tbl
    end
    self.dataMoney = processData(moneyData, "", true)
    self.dataPlaytime = processData(playtimeData, "Saat", false)
    self.dataActiveSession = processData(activeSessionData, "Dk", false)
    self.dataTopBakiye = processData(topBakiyeData, "", true)
    self.dataLoaded = true
    self:buildRenderTarget()
end

function TopTenUI:onClick(button, state, cx, cy)
    if button == "left" and state == "down" and self.visible and self.animState == "open" then
        local closeX, closeY, closeW, closeH = self.x + self.w - 50, self.y + 20, 30, 30
        if cx >= closeX and cx <= closeX + closeW and cy >= closeY and cy <= closeY + closeH then
            self:toggle()
        end
    end
end

function TopTenUI:buildRenderTarget()
    if not self.rt then return end
    dxSetRenderTarget(self.rt, true)
    dxSetBlendMode("blend") 

    local cWhite = tocolor(255, 255, 255, 255)
    local cLightGray = tocolor(220, 220, 220, 255)
    local cGray = tocolor(150, 150, 150, 255)
    local cDarkGray = tocolor(90, 90, 90, 255)
    local cGreen = tocolor(46, 204, 113, 255) 
    local cAccent = tocolor(212, 175, 55, 255)
    local cGold, cSilver, cBronze = tocolor(255, 215, 0, 255), tocolor(192, 192, 192, 255), tocolor(205, 127, 50, 255)

    dxDrawText("SUNUCU İSTATİSTİKLERİ", 0, 10, self.w, 40, cWhite, 1, self.fontTitle, "center", "center")
   -- dxDrawText("En iyiler tablosu", 0, 40, self.w, 65, cDarkGray, 1, self.fontNormal, "center", "center")

    local function drawQuadrant(colX, pY, title, icon, data, isMoney)
        dxDrawText(title, colX, pY - 20, colX + 490, pY - 5, cWhite, 1, self.fontHeader, "center", "center")
        local highlightCol = isMoney and cGreen or cAccent

        if data[2] then
            local x, y, cw, ch = colX + 25, pY + 20, 140, 65
            rectangle(x, y, cw, ch, tocolor(35, 35, 38, 255), {0.2, 0.2, 0.2, 0.2})
            dxDrawRectangle(x + 10, y, cw - 20, 2, cSilver)
            dxDrawText("2.", x, y + 8, x+cw, y+ch, cSilver, 1, self.fontHeader, "center", "top")
            dxDrawText(data[2].name, x+5, y+28, x+cw-5, y+ch, cLightGray, 1, self.fontNormal, "center", "top", true)
            dxDrawText(data[2].val, x+5, y+45, x+cw-5, y+ch, highlightCol, 1, self.fontNormal, "center", "top", true)
        end
        if data[1] then
            local x, y, cw, ch = colX + 175, pY, 150, 85
            rectangle(x, y, cw, ch, tocolor(40, 38, 28, 255), {0.2, 0.2, 0.2, 0.2}) 
            dxDrawRectangle(x + 10, y, cw - 20, 3, cGold)
            dxDrawText("", x, y + 8, x+cw, y+ch, cGold, 1, self.icon2, "center", "top")
            dxDrawText(data[1].name, x+5, y+35, x+cw-5, y+ch, cWhite, 1, self.fontHeader2, "center", "top", true)
            dxDrawText(data[1].val, x+5, y+55, x+cw-5, y+ch, highlightCol, 1, self.fontHeader2, "center", "top", true)
        end
        if data[3] then
            local x, y, cw, ch = colX + 335, pY + 20, 140, 65
            rectangle(x, y, cw, ch, tocolor(38, 32, 28, 255), {0.2, 0.2, 0.2, 0.2})
            dxDrawRectangle(x + 10, y, cw - 20, 2, cBronze)
            dxDrawText("3.", x, y + 8, x+cw, y+ch, cBronze, 1, self.fontHeader, "center", "top")
            dxDrawText(data[3].name, x+5, y+28, x+cw-5, y+ch, cLightGray, 1, self.fontNormal, "center", "top", true)
            dxDrawText(data[3].val, x+5, y+45, x+cw-5, y+ch, highlightCol, 1, self.fontNormal, "center", "top", true)
        end

        local startY_Base = pY + 100
        for i = 4, 10 do
            local rowY = startY_Base + ((i - 4) * 28)
            local rowColor = (i % 2 == 0) and tocolor(30, 30, 33, 255) or tocolor(22, 22, 24, 255)
            rectangle(colX + 25, rowY, 450, 24, rowColor, {0.4, 0.4, 0.4, 0.4})
            if data and data[i] then
                dxDrawText(i .. ".", colX + 35, rowY, colX + 55, rowY + 24, cGray, 1, self.fontHeader2, "left", "center")
                dxDrawText(data[i].name, colX + 65, rowY, colX + 250, rowY + 24, cLightGray, 1, self.fontNormal, "left", "center", true)
                dxDrawText(data[i].val, colX + 250, rowY, colX + 465, rowY + 24, highlightCol, 1, self.fontNormal, "right", "center")
            else
                dxDrawText("-", colX + 25, rowY, colX + 475, rowY + 24, tocolor(70, 70, 70, 255), 1, self.fontNormal, "center", "center")
            end
        end
    end

    drawQuadrant(40, 105, " EN ZENGİNLER", "", self.dataMoney, true)
    drawQuadrant(570, 105, " ANLIK EN AKTİFLER", "", self.dataActiveSession, false) 
    drawQuadrant(40, 425, "  EN ÇOK OYNAYANLAR", "", self.dataPlaytime, false)
    drawQuadrant(570, 425, "  EN ÇOK YÜKLEYENLER", "", self.dataTopBakiye, true)
    
    dxSetRenderTarget() 
end

function TopTenUI:render()
    local now = getTickCount()
    if self.animState == "opening" then
        local progress = (now - self.animStart) / 450 
        self.alpha = interpolateBetween(0, 0, 0, 1, 0, 0, progress, "OutQuad")
        self.y = interpolateBetween(self.screenH + 100, 0, 0, self.baseY, 0, 0, progress, "OutBack") 
        if progress >= 1 then self.animState = "open" end
    elseif self.animState == "closing" then
        local progress = (now - self.animStart) / 350 
        self.alpha = interpolateBetween(1, 0, 0, 0, 0, 0, progress, "InQuad")
        self.y = interpolateBetween(self.baseY, 0, 0, self.screenH + 100, 0, 0, progress, "InBack")
        if progress >= 1 then
            self.animState = "closed"
            self.visible = false
            removeEventHandler("onClientRender", root, self.renderFunc)
            removeEventHandler("onClientClick", root, self.clickFunc)
            return
        end
    end

    local globalAlpha = 255 * self.alpha

    rectangle(self.x, self.y, self.w, self.h, tocolor(15, 15, 17, 250 * self.alpha), {0.02, 0.02, 0.02, 0.02})
    
    if self.dataLoaded and self.rt then
        dxDrawImage(self.x, self.y, self.w, self.h, self.rt, 0, 0, 0, tocolor(255, 255, 255, globalAlpha))
    else
        dxDrawText("Veriler sunucudan çekiliyor...", self.x, self.y, self.x + self.w, self.y + self.h, tocolor(150, 150, 150, globalAlpha), 1, self.fontTitle, "center", "center")
    end
    
    local cX, cY = getCursorPosition()
    cX, cY = (cX or 0) * self.screenW, (cY or 0) * self.screenH
    local closeColor = (cX >= self.x + self.w - 50 and cX <= self.x + self.w - 20 and cY >= self.y + 20 and cY <= self.y + 50) and tocolor(255, 50, 50, globalAlpha) or tocolor(100, 100, 100, globalAlpha)
    dxDrawText("✕", self.x + self.w - 50, self.y + 20, self.x + self.w - 20, self.y + 50, closeColor, 1, self.fontTitle, "center", "center")
end

local uiInstance = TopTenUI:new()