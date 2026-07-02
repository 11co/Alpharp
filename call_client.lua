
local sx, sy = guiGetScreenSize()

local function safeDrawSmoothRect(x, y, w, h, color, radius)
    if dxDrawSmoothRect then
        dxDrawSmoothRect(x, y, w, h, color, radius)
    else
        dxDrawRectangle(x, y, w, h, color)
    end
end

local function formatPhoneNumber(number)
    if not number then return "Bilinmeyen" end
    local str = tostring(number):gsub("%D", "") 
    
    if #str == 11 and str:sub(1,1) == "0" then
        return string.format("%s(%s) %s %s %s", str:sub(1,1), str:sub(2,4), str:sub(5,7), str:sub(8,9), str:sub(10,11))
    elseif #str == 10 then
        return string.format("(%s) %s %s %s", str:sub(1,3), str:sub(4,6), str:sub(7,8), str:sub(9,10))
    end
    return tostring(number)
end

local function cleanNum(n)
    if not n then return "" end
    local s = tostring(n):gsub("%D", "") 
    if #s == 12 and s:sub(1,2) == "90" then s = s:sub(3) end
    if #s == 11 and s:sub(1,1) == "0" then s = s:sub(2) end
    return s 
end

local function findContactName(contacts, number)
    if type(contacts) ~= "table" or not number then return nil end
    local cleanTarget = cleanNum(number)
    if cleanTarget == "" then return nil end
    for _, c in ipairs(contacts) do
        if cleanNum(c.contact_number) == cleanTarget then return c.contact_name end
    end
    return nil
end

function addCallToHistory(number, callType)
    if not myPhone then return end
    if type(myPhone.recentCalls) ~= "table" then myPhone.recentCalls = {} end
    
    if not number or number == "" or number == "nil" then return end
    
    local contactName = tostring(number)
    if type(myPhone.contacts) == "table" then
        for _, c in ipairs(myPhone.contacts) do
            if tostring(c.contact_number) == tostring(number) then
                contactName = c.contact_name
                break
            end
        end
    end
    
    local rTime = getRealTime()
    local timeStr = string.format("%02d:%02d", rTime.hour, rTime.minute)
    
    local typeDetail = "Gelen Arama"
    if callType == "outgoing" then typeDetail = "Giden Arama"
    elseif callType == "missed" then typeDetail = "Cevapsız Arama" end
    
    table.insert(myPhone.recentCalls, 1, {
        name = contactName,
        number = tostring(number),
        type = callType,
        detail = typeDetail,
        time = timeStr
    })
    
    if #myPhone.recentCalls > 50 then table.remove(myPhone.recentCalls, 51) end
    
    if myPhone.phoneNumber then
        triggerServerEvent("phone:saveCalls", localPlayer, myPhone.phoneNumber, myPhone.recentCalls)
    end
end

local function renderCallBanner(self)
    local phoneX = self.x
    local phoneY = self.y + self.animOffsetY
    
    local islandX = phoneX + (self.width / 2) - (self.islandBaseW / 2)
    local islandY = phoneY + 18
    local cornerRadius = self.islandBaseH / 2 
    safeDrawSmoothRect(islandX, islandY, self.islandBaseW, self.islandBaseH, tocolor(5, 5, 5, 255), cornerRadius)
    
    local camS = 12
    local camX = islandX + self.islandBaseW - camS - 10 
    local camY = islandY + (self.islandBaseH - camS) / 2
    safeDrawSmoothRect(camX, camY, camS, camS, tocolor(2, 2, 2, 255), camS / 2)
    safeDrawSmoothRect(camX + 3, camY + 3, camS - 6, camS - 6, tocolor(20, 30, 50, 180), (camS - 6) / 2)
    
    local dotS = 5 
    local dotX = camX - dotS - 6 
    local dotY = islandY + (self.islandBaseH - dotS) / 2
    local dotColor = self.callState == "active" and tocolor(46, 204, 113, 255) or tocolor(243, 156, 18, 255)
    
    safeDrawSmoothRect(dotX - 1, dotY - 1, dotS + 2, dotS + 2, tocolor(255, 255, 255, 20), (dotS + 2) / 2)
    safeDrawSmoothRect(dotX, dotY, dotS, dotS, dotColor, dotS / 2) 
    
    dxDrawText("", islandX + 12, islandY, islandX + self.islandBaseW, islandY + self.islandBaseH, tocolor(46, 204, 113, 200), 1, self.menuFonts.iconSmall, "left", "center")
    
    local scX = phoneX + 13
    local scY = phoneY + 7
    local scW = 254
    local diW, diH, diX, diY = scW, 50, scX, scY + 43 
    
    if fileExists("images/popup.png") then
        dxDrawImage(diX, diY, diW, diH, "images/popup.png")
    else
        safeDrawSmoothRect(diX, diY, diW, diH, tocolor(30, 30, 30, 240), 10)
    end
    
    local displayName = findContactName(self.contacts, self.callTargetNumber) or formatPhoneNumber(self.callTargetNumber)

    local statusText = "cep"
    if self.callState == "active" then
        local diff = getTickCount() - (self.callStartTime or getTickCount())
        statusText = string.format("%02d:%02d", math.floor(diff / 60000), math.floor((diff % 60000) / 1000))
    elseif self.callState == "outgoing" then statusText = "Aranıyor..."
    elseif self.callState == "incoming" then statusText = "Gelen Arama"
    else statusText = "Sonlandı" end
    
    local avS = 40
    local avX = diX + 4
    local avY = diY + 5.5
    safeDrawSmoothRect(avX, avY, avS, avS, tocolor(80, 90, 110, 255), avS/2)
    
    local function getInitials(name)
        if not name or tostring(name) == "" then return "?" end
        if tostring(name):match("^%d") then return "#" end
        local a, b = name:match("(%S+)%s*(%S*)")
        local init = (a and utf8.sub(a,1,1):upper() or "") .. (b and b ~= "" and utf8.sub(b,1,1):upper() or "")
        return init == "" and "?" or init
    end
    dxDrawText(getInitials(displayName), avX, avY, avX+avS, avY+avS, tocolor(255, 255, 255, 255), 1, self.menuFonts.sfBold, "center", "center")

    local btnS = 36
    local btnY = diY + 7
    local greenX = diX + diW - btnS - 10 
    local redX = greenX - btnS - 3
    
    dxDrawText(statusText, avX + avS + 8, diY - 9, diX + diW, diY + 45, tocolor(150, 150, 150, 255), 1, self.menuFonts.sfMedium, "left", "center")
    dxDrawText(displayName, avX + avS + 8, diY - 3, redX - 6, diY + 70, tocolor(255, 255, 255, 225), 1, self.menuFonts.sfBold8, "left", "center")   

    if self.callState == "incoming" then
        safeDrawSmoothRect(redX, btnY, btnS, btnS, tocolor(255, 59, 48, 200), btnS/2)
        dxDrawText("", redX, btnY, redX+btnS, btnY+btnS, tocolor(255, 255, 255, 200), 1, self.menuFonts.icon, "center", "center")
        safeDrawSmoothRect(greenX, btnY, btnS, btnS, tocolor(52, 199, 89, 200), btnS/2)
        dxDrawText("", greenX, btnY, greenX+btnS, btnY+btnS, tocolor(255, 255, 255, 200), 1, self.menuFonts.icon, "center", "center")
    else
        local singleRedX = diX + diW - btnS - 15
        safeDrawSmoothRect(singleRedX, btnY, btnS, btnS, tocolor(255, 59, 48, 200), btnS/2)
        dxDrawText("", singleRedX, btnY, singleRedX+btnS, btnY+btnS, tocolor(255, 255, 255, 200), 1, self.menuFonts.icon, "center", "center")
    end
end

local isDraggingAnswer = false
local answerSlideProgress = 0

function renderCallScreen(self, rtX, rtY)
    if self.wallpaperPath and fileExists(self.wallpaperPath) then
        dxDrawImage(0, 0, self.screenW, self.screenH, self.wallpaperPath)
        dxDrawRectangle(0, 0, self.screenW, self.screenH, tocolor(0, 0, 0, 180))
    else
        dxDrawRectangle(0, 0, self.screenW, self.screenH, tocolor(15, 20, 25, 255))
    end
    
    local foundName = findContactName(self.contacts, self.callTargetNumber)
    local formattedNum = formatPhoneNumber(self.callTargetNumber)
    
    local mainText = foundName or formattedNum
    local subText = ""
    
    if foundName then
        subText = formattedNum
    else
        subText = "Türkiye" 
    end

    if self.callState == "active" then
        local diff = getTickCount() - (self.callStartTime or getTickCount())
        local statusText = string.format("%02d:%02d", math.floor(diff / 60000), math.floor((diff % 60000) / 1000))
        dxDrawText(statusText, 0, 41, self.screenW, 180, tocolor(180, 180, 180, 255), 1, self.menuFonts.sfMedium, "center", "center")
        dxDrawText(mainText, 0, 105, self.screenW, 160, tocolor(255, 255, 255, 255), 1, self.menuFonts.sfBold28, "center", "center", true)
        
        if foundName then
            dxDrawText(subText, 0, 156, self.screenW, 150, tocolor(180, 180, 180, 255), 1, self.menuFonts.sfMedium, "center", "center")
        end
        
    else
        local callStatus = "cep"
        if self.callState == "outgoing" then callStatus = "Aranıyor..."
        elseif self.callState == "incoming" then callStatus = "Gelen Arama"
        elseif self.callState == "hangup" or self.callState == "offline" or self.callState == "busy" then callStatus = "Sonlandı" end

        local textWidth = dxGetTextWidth(callStatus, 1, self.menuFonts.sfMedium)
        local totalWidth = textWidth + 12 
        local startX = (self.screenW - totalWidth) / 2

        dxDrawText(callStatus, 0, 115, self.screenW, 105, tocolor(180, 180, 180, 255), 1, self.menuFonts.sfMedium, "center", "center")

        dxDrawText(mainText, 0, 105, self.screenW, 160, tocolor(255, 255, 255, 255), 1, self.menuFonts.sfBold28, "center", "center", true)
        
        if foundName then
            dxDrawText(subText, 0, 128, self.screenW, 180, tocolor(180, 180, 180, 255), 1, self.menuFonts.sfMedium, "center", "center")
        else
            dxDrawText(subText, 0, 128, self.screenW, 180, tocolor(150, 150, 150, 255), 1, self.menuFonts.sfMedium, "center", "center")
        end
    end

    if self.callState == "active" or self.callState == "outgoing" then
        local btnS = 65 
        local gapX = 20 
        local gapY = 25
        local startX = (self.screenW - (btnS * 3 + gapX * 2)) / 2
        local startY = self.screenH - 240
        
        safeDrawSmoothRect(startX, startY, btnS, btnS, tocolor(255, 255, 255, 40), btnS/2)
        dxDrawText("", startX, startY, startX+btnS, startY+btnS, tocolor(255,255,255,255), 1, self.menuFonts.iconBig, "center", "center")
        dxDrawText("Hapörlör", startX, startY+btnS+2, startX+btnS, startY+btnS+20, tocolor(255,255,255,200), 1, self.menuFonts.sfMedium, "center", "center")

        safeDrawSmoothRect(startX + btnS + gapX, startY, btnS, btnS, tocolor(255, 255, 255, 10), btnS/2)
        dxDrawText("", startX + btnS + gapX, startY, startX+btnS*2+gapX, startY+btnS, tocolor(255,255,255,100), 1, self.menuFonts.iconBig, "center", "center")
        dxDrawText("FaceTime", startX + btnS + gapX, startY+btnS+2, startX+btnS*2+gapX, startY+btnS+20, tocolor(255,255,255,100), 1, self.menuFonts.sfMedium, "center", "center")

        safeDrawSmoothRect(startX + (btnS*2) + (gapX*2), startY, btnS, btnS, tocolor(255, 255, 255, 40), btnS/2)
        dxDrawText("", startX + (btnS*2) + (gapX*2), startY, startX+btnS*3+gapX*2, startY+btnS, tocolor(255,255,255,255), 1, self.menuFonts.iconBig, "center", "center")
        dxDrawText("Sustur", startX + (btnS*2) + (gapX*2), startY+btnS+2, startX+btnS*3+gapX*2, startY+btnS+20, tocolor(255,255,255,200), 1, self.menuFonts.sfMedium, "center", "center")

        local startY2 = startY + btnS + gapY + 10
        
        safeDrawSmoothRect(startX, startY2, btnS, btnS, tocolor(255, 255, 255, 40), btnS/2)
        dxDrawText("💬", startX, startY2, startX+btnS, startY2+btnS, tocolor(255,255,255,255), 1, self.menuFonts.iconBig, "center", "center")
        dxDrawText("Rehber", startX, startY2+btnS+2, startX+btnS, startY2+btnS+20, tocolor(255,255,255,200), 1, self.menuFonts.sfMedium, "center", "center")

        local redX = startX + btnS + gapX
        local rHover = getMouseRT(rtX, rtY, redX, startY2, btnS, btnS)
        safeDrawSmoothRect(redX, startY2, btnS, btnS, rHover and tocolor(200, 50, 50, 255) or tocolor(255, 59, 48, 255), btnS/2)
        dxDrawText("", redX, startY2, redX+btnS, startY2+btnS, tocolor(255,255,255,255), 1, self.menuFonts.iconBig, "center", "center")

        safeDrawSmoothRect(startX + (btnS*2) + (gapX*2), startY2, btnS, btnS, tocolor(255, 255, 255, 40), btnS/2)
        dxDrawText("", startX + (btnS*2) + (gapX*2), startY2, startX+btnS*3+gapX*2, startY2+btnS, tocolor(255,255,255,255), 1, self.menuFonts.iconBig, "center", "center")
        dxDrawText("Klavye", startX + (btnS*2) + (gapX*2), startY2+btnS+2, startX+btnS*3+gapX*2, startY2+btnS+20, tocolor(255,255,255,200), 1, self.menuFonts.sfMedium, "center", "center")

    elseif self.callState == "incoming" then
        
        local decoS = 45
        local decoY = self.screenH - 220
        local leftDecoX = 40
        local rightDecoX = self.screenW - decoS - 40
        
        dxDrawText("", leftDecoX, decoY, leftDecoX+decoS, decoY+decoS, tocolor(255,255,255,255), 1, self.menuFonts.iconBig, "center", "center")
        dxDrawText("Sonra Hatırlat", leftDecoX - 10, decoY+decoS, leftDecoX+decoS+10, decoY+decoS+15, tocolor(255,255,255,200), 1, self.menuFonts.sfMedium, "center", "center")

        dxDrawText("", rightDecoX, decoY, rightDecoX+decoS, decoY+decoS, tocolor(255,255,255,255), 1, self.menuFonts.iconBig, "center", "center")
        dxDrawText("Mesaj", rightDecoX - 10, decoY+decoS, rightDecoX+decoS+10, decoY+decoS+15, tocolor(255,255,255,200), 1, self.menuFonts.sfMedium, "center", "center")

        local trackW, trackH = self.screenW - 50, 70
        local trackX, trackY = 25, self.screenH - trackH - 50
        local btnS = 58
        local maxDrag = trackW - btnS - 6

        if isDraggingAnswer then
            local targetProgress = (rtX - trackX - (btnS/2)) / maxDrag
            answerSlideProgress = math.max(0, math.min(1, targetProgress))
            
            if answerSlideProgress >= 0.95 then
                isDraggingAnswer = false
                answerSlideProgress = 0
                triggerServerEvent("phone:acceptCall", localPlayer)
                playSoundFrontEnd(1)
            end
        else
            if answerSlideProgress > 0 then
                answerSlideProgress = math.max(0, answerSlideProgress - 0.08)
            end
        end

        local currentBtnX = trackX + 3 + (answerSlideProgress * maxDrag)

        safeDrawSmoothRect(trackX, trackY, trackW, trackH, tocolor(255, 255, 255, 40), trackH/2)
        
        local textAlpha = math.max(0, 150 - (answerSlideProgress * 300))
        dxDrawText("slide to answer", trackX + btnS, trackY, trackX+trackW, trackY+trackH, tocolor(255,255,255, textAlpha), 1, self.menuFonts.sfMedium2, "center", "center")
        
        safeDrawSmoothRect(currentBtnX, trackY + 6, btnS, btnS, tocolor(255, 255, 255, 255), btnS/2)
        dxDrawText("", currentBtnX, trackY + 6, currentBtnX+btnS, trackY + 6+btnS, tocolor(52, 199, 89, 255), 1, self.menuFonts.iconBig, "center", "center")
        
    else
        local btnS = 65
        local btnY = self.screenH - 110
        local redX = (self.screenW - btnS) / 2
        local rHover = getMouseRT(rtX, rtY, redX, btnY, btnS, btnS)
        safeDrawSmoothRect(redX, btnY, btnS, btnS, rHover and tocolor(200, 50, 50, 255) or tocolor(255, 59, 48, 255), btnS/2)
        dxDrawText("", redX, btnY, redX+btnS, btnY+btnS, tocolor(255,255,255,255), 1, self.menuFonts.icon, "center", "center")
    end
end

function clickCallScreen(self, button, state, rtX, rtY)
    if self.callState == "incoming" then
        if state == "down" then
            local trackW, trackH = self.screenW - 50, 70
            local trackX, trackY = 25, self.screenH - trackH - 50
            local btnS = 58
            local maxDrag = trackW - btnS - 6
            local currentBtnX = trackX + 3 + (answerSlideProgress * maxDrag)
            
            if getMouseRT(rtX, rtY, currentBtnX - 10, trackY, btnS + 20, trackH) then
                isDraggingAnswer = true
            end
        elseif state == "up" then
            if isDraggingAnswer then
                isDraggingAnswer = false
                if answerSlideProgress > 0.85 then
                    triggerServerEvent("phone:acceptCall", localPlayer)
                    playSoundFrontEnd(1)
                end
                answerSlideProgress = 0
            end
        end
        
    elseif self.callState == "active" or self.callState == "outgoing" then
        if state ~= "down" then return end
        local btnS = 65
        local gapX = 20
        local gapY = 25
        local startX = (self.screenW - (btnS * 3 + gapX * 2)) / 2
        local startY2 = (self.screenH - 240) + btnS + gapY + 10
        local redX = startX + btnS + gapX

        if getMouseRT(rtX, rtY, redX, startY2, btnS, btnS) then 
            triggerServerEvent("phone:hangupCall", localPlayer) 
        end
    else
        if state ~= "down" then return end
        local btnS = 65
        local btnY = self.screenH - 110
        local redX = (self.screenW - btnS) / 2
        if getMouseRT(rtX, rtY, redX, btnY, btnS, btnS) then 
            triggerServerEvent("phone:hangupCall", localPlayer) 
        end
    end
end

function renderRecentCallsScreen(self, rtX, rtY)
    dxDrawRectangle(0, 0, self.screenW, self.screenH, tocolor(20, 20, 20, 255))
    
    dxDrawText("Son Aramalar", 15, 30, self.screenW, 70, tocolor(255, 255, 255, 255), 1, self.menuFonts.sfBold22, "left", "center")
    
    if not self.recentCalls or #self.recentCalls == 0 then
        dxDrawText("Arama geçmişi boş.", 0, 0, self.screenW, self.screenH, tocolor(150, 150, 150, 255), 1, self.menuFonts.sfMedium, "center", "center")
        return
    end

    local startY = 80
    local itemH = 60
    local scrollY = self.callsScroll or 0 
    
    for i, call in ipairs(self.recentCalls) do
        local drawY = startY + ((i - 1) * itemH) - scrollY
        
        if drawY > 20 and drawY < self.screenH then
            local displayName = findContactName(self.contacts, call.number) or formatPhoneNumber(call.number)
            
            local nameColor = tocolor(255, 255, 255, 255)
            local detailText = "Gelen Arama"
            
            if call.type == "missed" then
                nameColor = tocolor(255, 59, 48, 255) 
                detailText = "Cevapsız Arama"
            elseif call.type == "outgoing" then
                detailText = "Giden Arama"
            end
            
            local isHover = getMouseRT(rtX, rtY, 0, drawY, self.screenW, itemH)
            if isHover then
                dxDrawRectangle(0, drawY, self.screenW, itemH, tocolor(40, 40, 40, 255))
            end
            
            dxDrawText(displayName, 20, drawY + 10, self.screenW, drawY + 30, nameColor, 1, self.menuFonts.sfBold, "left", "center")
            dxDrawText(detailText, 20, drawY + 30, self.screenW, drawY + 50, tocolor(150, 150, 150, 255), 1, self.menuFonts.sfMedium, "left", "center")
            
            dxDrawText(call.time, 0, drawY + 10, self.screenW - 40, drawY + 50, tocolor(150, 150, 150, 255), 1, self.menuFonts.sfMedium, "right", "center")
            dxDrawText("", 0, drawY + 10, self.screenW - 15, drawY + 50, tocolor(10, 132, 255, 255), 1.2, self.menuFonts.iconSmall, "right", "center")
            
            dxDrawLine(20, drawY + itemH, self.screenW, drawY + itemH, tocolor(255, 255, 255, 15), 1)
        end
    end
end

function clickRecentCallsScreen(self, button, state, rtX, rtY)
    if state ~= "down" then return end
    
    local startY = 80
    local itemH = 60
    local scrollY = self.callsScroll or 0 
    
    if not self.recentCalls then return end
    
    for i, call in ipairs(self.recentCalls) do
        local drawY = startY + ((i - 1) * itemH) - scrollY
        
        if drawY > 20 and drawY < self.screenH then
            if getMouseRT(rtX, rtY, 0, drawY, self.screenW, itemH) then
                triggerServerEvent("phone:startCall", localPlayer, myPhone.phoneNumber, call.number)
                self:switchScreen("call")
                playSoundFrontEnd(1)
                break
            end
        end
    end
end

addEventHandler("onClientRender", root, function()
    if not myPhone then return end

    if myPhone.callState and myPhone.callState ~= "none" then
        if not myPhone.isOpen or myPhone.phoneAnimState == "call_popup" or myPhone.phoneAnimState == "popup_closing" then
            
            if not myPhone.isOpen and myPhone.phoneAnimState == "closed" then
                myPhone.phoneAnimState = "call_popup"
                myPhone.callPopupTick = getTickCount()
                showCursor(false)
            end
            
            if myPhone.phoneAnimState == "call_popup" then
                local progress = math.min((getTickCount() - (myPhone.callPopupTick or getTickCount())) / 400, 1)
                myPhone.animOffsetY = interpolateBetween(myPhone.height + 100, 0, 0, myPhone.height - 100, 0, 0, progress, "OutQuad")
                
            elseif myPhone.phoneAnimState == "popup_closing" then
                local progress = math.min((getTickCount() - (myPhone.callPopupTick or getTickCount())) / 400, 1)
                myPhone.animOffsetY = interpolateBetween(myPhone.height - 150, 0, 0, myPhone.height + 100, 0, 0, progress, "InQuad")
                if progress >= 1 then
                    myPhone.phoneAnimState = "closed"
                    myPhone.callState = "none"
                end
            end
            
            if myPhone.animOffsetY > 0 and myPhone.animOffsetY < myPhone.height + 50 then
                renderCallBanner(myPhone)
            end
        end
    end
end, false, "low-1")

addEventHandler("onClientClick", root, function(button, state, cx, cy)
    if button ~= "left" or state ~= "down" then return end
    if not myPhone or not myPhone.callState or myPhone.callState == "none" then return end
    
    if myPhone.isOpen then return end 
    if myPhone.phoneAnimState == "popup_closing" then return end

    local phoneX = myPhone.x
    local phoneY = myPhone.y + myPhone.animOffsetY
    local scX = phoneX + 13
    local scY = phoneY + 7
    local scW = myPhone.screenW
    
    local diW = scW - 12
    local diH = 75
    local diX = scX + 6
    local diY = scY + 40 
    
    local btnS = 36 
    local btnY = diY + 19
    
    if myPhone.callState == "incoming" then
        local greenX = diX + diW - btnS - 15
        local redX = greenX - btnS - 8
        
        if cx >= greenX and cx <= greenX + btnS and cy >= btnY and cy <= btnY + btnS then 
            triggerServerEvent("phone:acceptCall", localPlayer)
        elseif cx >= redX and cx <= redX + btnS and cy >= btnY and cy <= btnY + btnS then 
            triggerServerEvent("phone:hangupCall", localPlayer) 
        end
    else
        local singleRedX = diX + diW - btnS - 15
        if cx >= singleRedX and cx <= singleRedX + btnS and cy >= btnY and cy <= btnY + btnS then 
            triggerServerEvent("phone:hangupCall", localPlayer) 
        end
    end
end)

addEvent("phone:callEvent", true)
addEventHandler("phone:callEvent", root, function(state, targetNum)
    if not myPhone then return end
    myPhone.callState = state

    if targetNum and targetNum ~= "" then
        myPhone.callTargetNumber = targetNum
    end
    
    if state == "incoming" or state == "outgoing" then
        myPhone.callStartTime = 0
        myPhone.callDirection = state 
        myPhone.wasAnswered = false   
        isDraggingAnswer = false 
        answerSlideProgress = 0
        
        if state == "incoming" then 
            local ringtoneIndex = myPhone.callSoundIndex or 1
            local soundPath = "sounds/call" .. ringtoneIndex .. ".mp3"
            
            if fileExists(soundPath) then
                if isElement(myPhone.activeRingtone) then destroyElement(myPhone.activeRingtone) end
                myPhone.activeRingtone = playSound(soundPath, true)
            else
                playSoundFrontEnd(41)
            end
            
            if myPhone.isOpen then myPhone:switchScreen("call") end
        end
        
        if state == "outgoing" then 
            playSoundFrontEnd(13) 
            if myPhone.isOpen then myPhone:switchScreen("call") end
        end
        
    elseif state == "active" then
        if isElement(myPhone.activeRingtone) then destroyElement(myPhone.activeRingtone) end
        
        myPhone.callStartTime = getTickCount() 
        myPhone.wasAnswered = true 
        isDraggingAnswer = false
        answerSlideProgress = 0
        
    elseif state == "hangup" or state == "busy" or state == "offline" then
        if isElement(myPhone.activeRingtone) then destroyElement(myPhone.activeRingtone) end
        
        playSoundFrontEnd(2) 
        isDraggingAnswer = false
        answerSlideProgress = 0
        
        if myPhone.callTargetNumber then
            local finalType = "outgoing"
            if myPhone.callDirection == "incoming" then
                if myPhone.wasAnswered then
                    finalType = "incoming" 
                else
                    finalType = "missed"   
                end
            end
            
            local currentNum = "Bilinmeyen Numara"

            if myPhone.callContact and myPhone.callContact.number then
                currentNum = myPhone.callContact.number
            elseif myPhone.callTargetNumber and myPhone.callTargetNumber ~= "" then
                currentNum = myPhone.callTargetNumber
            end

            if currentNum ~= "Bilinmeyen Numara" then
                addCallToHistory(currentNum, finalType) 
            end
        end
        
        setTimer(function()
            if myPhone.callState == state then
                if myPhone.phoneAnimState == "call_popup" then
                    myPhone.phoneAnimState = "popup_closing"
                    myPhone.callPopupTick = getTickCount()
                    showCursor(false)
                else
                    myPhone.callState = "none"
                    if myPhone.isOpen and myPhone.currentScreen == "call" then
                        myPhone:switchScreen("home")
                    end
                end
                
                myPhone.callTargetNumber = nil
                myPhone.callContact = nil
            end
        end, 2000, 1)
    end
end)

addCommandHandler("testgelen", function()
    if myPhone then
        triggerEvent("phone:callEvent", localPlayer, "incoming", "0532 111 22 33")
        outputChatBox("[TELEFON TEST] Gelen arama başlatıldı!", 52, 199, 89)
    end
end)

addCommandHandler("testkapat", function()
    if myPhone then
        triggerEvent("phone:callEvent", localPlayer, "hangup")
        outputChatBox("[TELEFON TEST] Arama sonlandırıldı!", 255, 59, 48)
    end
end)

bindKey("m", "down", function()
    if myPhone and myPhone.isOpen then
        local currentState = isCursorShowing()
        showCursor(not currentState)
    end
end)



addEventHandler("onClientClick", root, function(button, state)
    if button ~= "left" or state ~= "down" then return end
    if not myPhone or not myPhone.isOpen then return end

    local rtX, rtY = myPhone:getMouseRT()
    if rtX == -1 or rtY == -1 then return end

    if myPhone.callState and myPhone.callState ~= "none" and myPhone.currentScreen ~= "call" then
        
        local islandW = myPhone.islandW or 120
        local islandH = myPhone.islandH or 35
        local islandX = (myPhone.screenW / 2) - (islandW / 2)
        local islandY = 10

        if rtX >= islandX and rtX <= islandX + islandW and rtY >= islandY and rtY <= islandY + islandH then
                playSound("sounds/click.mp3", false) 
        
            
            if myPhone.switchScreen then
                myPhone:switchScreen("call")
            else
                myPhone.currentScreen = "call"
            end
        end
    end
end)
