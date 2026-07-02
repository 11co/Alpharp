
ModernX = {
    scrollY = 0,
    targetScrollY = 0,
    minScroll = 0,
    lastClick = 0,
    dataLoaded = false,
    
    isComposeActive = false,
    captionText = "",
    nextPostTime = 0,
    posts = {}
}
ModernX.__index = ModernX

function ModernX:new()
    local instance = setmetatable({}, self)
    
    instance.searchEdit = guiCreateEdit(-10000, -10000, 0, 0, "", false)
    guiSetAlpha(instance.searchEdit, 0)
    guiSetProperty(instance.searchEdit, "AlwaysOnTop", "True")
    
    addEvent("x_app:receivePosts", true)
    addEventHandler("x_app:receivePosts", root, function(serverPosts)
        instance.posts = serverPosts or {}
        instance.dataLoaded = true
    end)
    
    return instance
end

function ModernX:formatNumber(n)
    if not n then return "0" end
    if n >= 1000000 then return string.format("%.1fM", n/1000000)
    elseif n >= 1000 then return string.format("%.1fK", n/1000)
    else return tostring(n):reverse():gsub("%d%d%d", "%1."):reverse():gsub("^%.", "") end
end

function ModernX:isClicked(x, y, w, h, rtX, rtY)
    if rtX and rtY and rtX >= x and rtX <= x + w and rtY >= y and rtY <= y + h then
        if getKeyState("mouse1") and getTickCount() - self.lastClick > 300 then
            self.lastClick = getTickCount() 
            return true
        end
    end 
    return false
end

function ModernX:drawTimeline(phone, rtX, rtY, w, h)
    local startY = 118
    local currentY = startY + self.scrollY
    local textMarginX = 58 
    
    local composeH = 110
    if currentY + composeH > startY and currentY < h then
        dxDrawSmoothRect(10, currentY + 5, w - 20, composeH - 10, tocolor(20, 22, 25, 255), 12)
        dxDrawSmoothRect(18, currentY + 15, 30, 30, tocolor(35, 38, 42, 255), 15)
        dxDrawText("", 18, currentY + 15, 48, currentY + 45, tocolor(150, 150, 150, 255), 1, phone.menuFonts.icon, "center", "center")

        local isCapActive = self.isComposeActive
        local inputW = w - 80
        local capCursor = (isCapActive and (getTickCount() % 1000 < 500)) and "|" or ""
        local dispCap = self.captionText == "" and not isCapActive and "Neler oluyor?" or self.captionText
        local capColor = self.captionText == "" and not isCapActive and tocolor(113, 118, 123, 255) or tocolor(247, 249, 249, 255)
        
        local drawCapText = dispCap
        if utf8 then
            if utf8.len(drawCapText) > 35 and isCapActive then drawCapText = "..." .. utf8.sub(drawCapText, -32) end
        else
            if string.len(drawCapText) > 35 and isCapActive then drawCapText = "..." .. string.sub(drawCapText, -32) end
        end

        dxDrawSmoothRect(55, currentY + 15, 185, 30, tocolor(18,18,18,150), 8)
        dxDrawText(drawCapText .. capCursor, textMarginX + 5, currentY + 15, textMarginX + inputW, currentY + 45, capColor, 1, phone.menuFonts.sfMedium2, "left", "center", true)
        
        if self:isClicked(textMarginX, currentY + 10, inputW, 40, rtX, rtY) then 
            self.isComposeActive = true 
            guiSetPosition(self.searchEdit, phone.x + textMarginX, phone.y + phone.animOffsetY + currentY + 10, false)
            guiBringToFront(self.searchEdit)
        end

        local pBtnW, pBtnH = 135, 26
        local pBtnX = 18 
        local pBtnY = currentY + 66
        local pBtnHover = rtX >= pBtnX and rtX <= pBtnX + pBtnW and rtY >= pBtnY and rtY <= pBtnY + pBtnH
        
        dxDrawSmoothRect(pBtnX, pBtnY, pBtnW, pBtnH, pBtnHover and tocolor(29, 161, 242, 40) or tocolor(29, 161, 242, 15), pBtnH/2)
        dxDrawText("", pBtnX + 13, pBtnY + 1, pBtnX + 20, pBtnY + pBtnH, tocolor(29, 161, 242, 255), 1, phone.menuFonts.icon, "left", "center")
        dxDrawText("Numaramı Ekle", pBtnX + 22, pBtnY, pBtnX + pBtnW, pBtnY + pBtnH, tocolor(29, 161, 242, 255), 1, phone.menuFonts.sfMedium, "center", "center")
        
        if pBtnHover and self:isClicked(pBtnX, pBtnY, pBtnW, pBtnH, rtX, rtY) then
            local activeNumber = myPhone.phoneNumber or "Bilinmiyor"
            if activeNumber == "Bilinmiyor" and myPhone and myPhone.number then activeNumber = tostring(myPhone.number) end
            
            if not string.find(self.captionText, activeNumber) then
                if self.captionText == "" then
                    self.captionText = "İletişim: " .. activeNumber
                else
                    self.captionText = self.captionText .. "\nİletişim: " .. activeNumber
                end
                if fileExists("sounds/click.mp3") then playSound("sounds/click.mp3") end
            end
        end

        local btnW, btnH = 70, 24
        local btnX = w - 25 - btnW
        local btnY = currentY + 67
        
        local currentTime = getRealTime().timestamp
        local isOnCooldown = (self.nextPostTime > currentTime)
        
        local btnHover = not isOnCooldown and rtX >= btnX and rtX <= btnX + btnW and rtY >= btnY and rtY <= btnY + btnH
        local btnColor, btnText
        
        if isOnCooldown then
            local remaining = self.nextPostTime - currentTime
            local m = math.floor(remaining / 60)
            local s = remaining % 60
            btnText = string.format("%02d:%02d", m, s)
            btnColor = tocolor(29, 161, 242, 50) 
        else
            btnText = "Gönder"
            btnColor = (self.captionText ~= "") and (btnHover and tocolor(26, 140, 216, 255) or tocolor(29, 161, 242, 255)) or tocolor(29, 161, 242, 100)
        end
        
        dxDrawSmoothRect(btnX, btnY, btnW, btnH, btnColor, btnH/2)
        dxDrawText(btnText, btnX, btnY, btnX + btnW, btnY + btnH, tocolor(255, 255, 255, (self.captionText ~= "" and not isOnCooldown) and 255 or 120), 1, phone.menuFonts.sfBold8, "center", "center")
        
        if btnHover and not isOnCooldown and self.captionText ~= "" and self:isClicked(btnX, btnY, btnW, btnH, rtX, rtY) then
            local pName = getPlayerName(localPlayer):gsub("_", " ")
            local uName = getPlayerName(localPlayer):gsub("_", ""):lower()
            triggerServerEvent("x_app:addPost", localPlayer, pName, uName, "", self.captionText)
            
            self.captionText = ""
            self.isComposeActive = false
            self.targetScrollY = 0 
            self.nextPostTime = currentTime + 600 
            guiSetPosition(self.searchEdit, -10000, -10000, false)
        end
    end
    currentY = currentY + composeH
    
    for i, post in ipairs(self.posts) do
        local safeText = post.caption or ""
        
        local lines = 0
        local segments = split(safeText, "\n")
        if #segments == 0 and safeText ~= "" then segments = {safeText} end
        
        for _, str in ipairs(segments) do
            local len = utf8 and utf8.len(str) or string.len(str)
            if len == 0 then
                lines = lines + 1
            else
                lines = lines + math.ceil(len / 38)
            end
        end
        
        if string.sub(safeText, -1) == "\n" then lines = lines + 1 end
        if lines < 1 then lines = 1 end
        
        local textDrawHeight = lines * 18 
        local pHeight = 40 + textDrawHeight + 40 
        
        if currentY + pHeight > startY and currentY < h + 20 then
            dxDrawSmoothRect(10, currentY + 5, w - 20, pHeight - 10, tocolor(20, 22, 25, 255), 12)
            
            dxDrawSmoothRect(18, currentY + 15, 30, 30, tocolor(35, 38, 42, 255), 15)
            dxDrawText(post.avatar or "", 18, currentY + 15, 48, currentY + 45, tocolor(200, 200, 200, 255), 1, phone.menuFonts.icon, "center", "center")
            
            local dispName = post.displayName or post.username or "Bilinmeyen"
            local userTag = post.handle or post.username or "kullanici"
            
            local nameW = dxGetTextWidth(tostring(dispName), 0.65, phone.menuFonts.sfBold) or 0
            dxDrawText(dispName, textMarginX, currentY + 16, w - 15, currentY + 30, tocolor(247, 249, 249, 255), 1, phone.menuFonts.sfBold8, "left", "top")
            dxDrawText("@" .. userTag .. "", textMarginX + nameW + 6, currentY + 16, w - 15, currentY + 30, tocolor(113, 118, 123, 255), 1, phone.menuFonts.sfMedium, "left", "top")
            
            dxDrawText(safeText, textMarginX, currentY + 38, w - 20, currentY + 38 + textDrawHeight, tocolor(231, 233, 234, 255), 1, phone.menuFonts.sfMedium, "left", "top", false, true, false)
            
            local actionY = currentY + 38 + textDrawHeight + 6
            local isLiked = post.likedBy and post.likedBy[getPlayerSerial()]
            local heartColor = isLiked and tocolor(249, 24, 128, 255) or tocolor(113, 118, 123, 255)
            
            dxDrawText("", textMarginX, actionY, textMarginX + 20, actionY + 20, heartColor, 1, phone.menuFonts.icon, "left", "center")
            dxDrawText(self:formatNumber(tonumber(post.likes) or 0), textMarginX + 20, actionY, textMarginX + 80, actionY + 20, heartColor, 1, phone.menuFonts.sfMedium, "left", "center")
            
            if actionY > startY and self:isClicked(textMarginX - 5, actionY - 5, 60, 30, rtX, rtY) then
                triggerServerEvent("x_app:toggleLike", localPlayer, post.id, getPlayerSerial())
            end
        end
        currentY = currentY + pHeight
    end
    
    if self:isClicked(0, startY, w, h, rtX, rtY) then
        if not (rtX >= 10 and rtX <= w - 10 and rtY >= startY + self.scrollY + 5 and rtY <= startY + self.scrollY + composeH) then 
            self.isComposeActive = false 
            guiSetPosition(self.searchEdit, -10000, -10000, false)
        end
    end
    
    return currentY - self.scrollY
end

function ModernX:render(phone, rtX, rtY)
    if not self.dataLoaded then
        triggerServerEvent("x_app:requestPosts", localPlayer)
        self.dataLoaded = true
    end

    local w, h = phone.screenW, phone.screenH

    dxDrawRectangle(0, 0, w, h, tocolor(0, 0, 0, 255))
    self.scrollY = self.scrollY + (self.targetScrollY - self.scrollY) * 0.15
    
    local finalY = self:drawTimeline(phone, rtX, rtY, w, h)
    
    self.minScroll = math.min(0, -(finalY - (h - 110) + 50))
    if self.targetScrollY < self.minScroll then self.targetScrollY = self.minScroll end
    if self.targetScrollY > 0 then self.targetScrollY = 0 end
    
    local headerH = 110
    dxDrawRectangle(0, 0, w, headerH, tocolor(0, 0, 0, 255)) 
    
    
    dxDrawImage(120, 45, 25, 25, "images/x.png")
    local halfW = w / 2
    dxDrawText("Sana Özel", 0, 75, halfW, 110, tocolor(247, 249, 249, 255), 1, phone.menuFonts.sfBold10, "center", "center")
    dxDrawRectangle((halfW/2) - 30, 106, 60, 4, tocolor(29, 161, 242, 255)) 
    
    
    dxDrawRectangle(0, 109, w, 1, tocolor(47, 51, 54, 255))
end

local App = ModernX:new()

function renderModernInstagram(phone, rtX, rtY)
    if App then App:render(phone, rtX, rtY) end
end

addEventHandler("onClientCharacter", root, function(char)
    if getKeyState("lctrl") or getKeyState("rctrl") then return end
    if not myPhone or not myPhone.isOpen or (myPhone.currentScreen ~= "instagram" and myPhone.currentScreen ~= "twitter") then return end
    
    if App.isComposeActive then
        App.captionText = App.captionText .. char
    end
end)

addEventHandler("onClientKey", root, function(button, press)
    if not myPhone or not myPhone.isOpen or (myPhone.currentScreen ~= "instagram" and myPhone.currentScreen ~= "twitter") then return end
    
    if press then
        if App.isComposeActive then
            cancelEvent() 
            
            if button == "backspace" then
                if utf8 then
                    if utf8.len(App.captionText) > 0 then App.captionText = utf8.sub(App.captionText, 1, -2) end
                else
                    if #App.captionText > 0 then App.captionText = string.sub(App.captionText, 1, -2) end
                end
                return
            elseif button == "v" and (getKeyState("lctrl") or getKeyState("rctrl")) then
                local cbText = getClipboard()
                if cbText then 
                    App.captionText = App.captionText .. cbText 
                end
                return
            elseif button == "enter" or button == "num_enter" then
                App.isComposeActive = false
                guiSetPosition(App.searchEdit, -10000, -10000, false)
                
                guiSetInputEnabled(false) 
                return
            end
        end

        if button == "mouse_wheel_up" then 
            App.targetScrollY = math.min(0, App.targetScrollY + 80)
        elseif button == "mouse_wheel_down" then 
            App.targetScrollY = math.max(App.minScroll, App.targetScrollY - 80) 
        end
    end
end)