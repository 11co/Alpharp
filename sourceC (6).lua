function clearMemory() local oldGarbage = math.floor(collectgarbage("count")) collectgarbage() outputDebugString(string.lower(getResourceName(getThisResource())).." collected "..oldGarbage-math.floor(collectgarbage("count")).." of "..oldGarbage.."KB") end setTimer(clearMemory, 1800000, 0) addCommandHandler("lag", clearMemory)

local screenX, screenY = guiGetScreenSize()

fonts = {}
function getFont(fontName, size)
    if not fonts[fontName .. "_" .. size] then
        fonts[fontName .. "_" .. size] = {}
        fonts[fontName .. "_" .. size] = exports.assets:getFont(fontName, size)
        return fonts[fontName .. "_" .. size]
    else
        return fonts[fontName .. "_" .. size]
    end
    return "default-bold-small"
end

animTable = {
    loadList = {
        { src = "files/anims/beach_1.ifp", blockName = "beach_1" },
        { src = "files/anims/cop_ambient.ifp", blockName = "cop_ambient" },
        { src = "files/anims/fat.ifp", blockName = "fat" },
        { src = "files/anims/cop_ambient_1.ifp", blockName = "cop_ambient_1" },
        { src = "files/anims/int_house.ifp", blockName = "int_house" },
        { src = "files/anims/beach_2.ifp", blockName = "beach_2" },
        { src = "files/anims/md_chase.ifp", blockName = "md_chase" },
        { src = "files/anims/paulnmac.ifp", blockName = "paulnmac" },
        { src = "files/anims/beach.ifp", blockName = "beach" },
        { src = "files/anims/rapping.ifp", blockName = "rapping" },
        { src = "files/anims/gangs.ifp", blockName = "gangs" },
        { src = "files/anims/uzan.ifp", blockName = "uzan" },
        { src = "files/anims/Silahtutus.ifp", blockName = "Silahtutus" },
        { src = "files/anims/silahtut.ifp", blockName = "silahtut" },
        { src = "files/anims/silahomuza.ifp", blockName = "silahomuza" },
        { src = "files/anims/duvarotur.ifp", blockName = "duvarotur" },
        { src = "files/anims/dealer.ifp", blockName = "dealer" },
        { src = "files/anims/bacakbacakustune.ifp", blockName = "bacakbacakustune" },
        { src = "files/anims/aimtut.ifp", blockName = "aimtut" },
        { src = "files/anims/sex.ifp", blockName = "sex" },
        { src = "files/anims/newAnims.ifp", blockName = "newAnims" },
        { src = "files/anims/abdominal.ifp", blockName = "abdominal" },
        { src = "files/anims/flexao.ifp", blockName = "flexao" },
        { src = "files/anims/breakdance1.ifp", blockName = "breakdance1" },
        { src = "files/anims/shalat.ifp", blockName = "shalat" },
        { src = "files/anims/d5.ifp", blockName = "d5" },
        { src = "files/anims/d4.ifp", blockName = "d4" },
        { src = "files/anims/d3.ifp", blockName = "d3" },
        { src = "files/anims/d2.ifp", blockName = "d2" },
        { src = "files/anims/otur.ifp", blockName = "otur" },
        { src = "files/anims/barfiks.ifp", blockName = "barfiks" },
        { src = "files/anims/Silah.ifp", blockName = "Silah" },
        { src = "files/anims/anim.ifp", blockName = "anim" },
        { src = "files/anims/cop_ambient_1_2.ifp", blockName = "cop_ambient_1_2" },
        { src = "files/anims/rifle.ifp", blockName = "rifle" },
        { src = "files/anims/ped_4.ifp", blockName = "ped_4" },
    },
    animList = {
        [1] = {
            name = "Dans Animasyonları",
            icon = "",
            list = {
                { blockName = "d2", anim = "dance1", name = "TikTok Dansı 1" },
                { blockName = "d2", anim = "dance2", name = "TikTok Dansı 2" },
                { blockName = "d2", anim = "dance3", name = "TikTok Dansı 3" },
                { blockName = "d2", anim = "dance4", name = "TikTok Dansı 4" },
                { blockName = "d2", anim = "dance5", name = "TikTok Dansı 5" },
                { blockName = "d2", anim = "dance6", name = "TikTok Dansı 6" },
                { blockName = "d2", anim = "dance7", name = "TikTok Dansı 7" },
                { blockName = "d2", anim = "dance8", name = "TikTok Dansı 8" },
                { blockName = "d3", anim = "dance3", name = "Hip Hop Dans 1" },
                { blockName = "d4", anim = "dance1", name = "Hip Hop Dans 2" },
                { blockName = "d4", anim = "dance2", name = "Hip Hop Dans 3" },
                { blockName = "d5", anim = "dance1", name = "Fornite Dans" },
                { blockName = "breakdance1", anim = "break_D", name = "Break Dans" },
                { blockName = "newAnims", anim = "dance1", name = "Ey ey makarina" },
                { blockName = "newAnims", anim = "dance2", name = "Şopar Dansı" },
                { blockName = "newAnims", anim = "dance3", name = "Maykıl Ceksın Dans" },
                { blockName = "newAnims", anim = "dance4", name = "Gay Dans" },
                { blockName = "newAnims", anim = "dance5", name = "Sexi Dans" },
                { blockName = "newAnims", anim = "dance6", name = "Barzo Dansı" },
                { blockName = "newAnims", anim = "dance7", name = "Barzo Dansı 2" },
                { blockName = "newAnims", anim = "dance8", name = "Çek Tulumbayı" },
                { blockName = "rapping", anim = "RAP_A_Loop", name = "Rap 1" },
                { blockName = "rapping", anim = "RAP_C_Loop", name = "Rap 2" },
            },
        },
        [2] = {
            name = "Kişisel Animasyonlar",
            icon = "",
            list = {
                { blockName = "barfiks", anim = "TURNIK1", name = "Barfiks" },
                { blockName = "otur", anim = "WEAPON_crouch", name = "Keko Oturuşu" },
                { blockName = "shalat", anim = "loro", name = "Namaz Kıl" },
                { blockName = "abdominal", anim = "abdominal", name = "Mekik Çek" },
                { blockName = "beach_1", anim = "Lay_Bac_Loop", name = "Plaj Uzan" },
                { blockName = "beach_1", anim = "ParkSit_M_Loop", name = "Kamp Ateşi Otur" },
                { blockName = "beach_1", anim = "ParkSit_W_Loop", name = "Mekik Çek 2" },
                { blockName = "cop_ambient_1", anim = "Coplook_loop", name = "Seni Dinliyorum Abi" },
                { blockName = "cop_ambient_1", anim = "Coplook_nod", name = "Rolexine Bak" },
                { blockName = "cop_ambient_1", anim = "Copbrowse_in", name = "Diz üstü çök ve uğraş" },
                { blockName = "int_house", anim = "LOU_loop", name = "Kaputa Otur" },
                { blockName = "beach_2", anim = "ParkSit_W_Loop", name = "Omuzuna Sarıl" },
                { blockName = "md_chase", anim = "MD_HANG_Loop", name = "Demirlere Asıl" },
                { blockName = "bacakbacakustune", anim = "SEAT_down", name = "Bacak Bacak Üstüne At" },
                { blockName = "gangs", anim = "hndshkaa", name = "Kapak Yap" },
                { blockName = "gangs", anim = "hndshkaa", name = "Kapak Yap 2" },
                { blockName = "gangs", anim = "hndshkba", name = "Gang Selam" },
                { blockName = "gangs", anim = "shake_carK", name = "Tekme At" },
                { blockName = "gangs", anim = "shake_carSH", name = "Kapıya Omuz At" },
            },
        },
        [3] = {
            name = "Duruş Animasyonları",
            icon = "",
            list = {
                { blockName = "ped_4", anim = "gang_gunstand", name = "Silah Tut 3" },
                { blockName = "ped_4", anim = "IDLE_taxi", name = "Taksi Çağır" },
                { blockName = "ped_4", anim = "phone_talk", name = "Telefonla Konuş" },

                { blockName = "rifle", anim = "RIFLE_fire", name = "Silah Tut 2" },
                { blockName = "cop_ambient_1_2", anim = "Coplook_in", name = "Kollarını Aç" },
                { blockName = "fat", anim = "IDLE_tired", name = "Domal ve Bekle" },
                { blockName = "paulnmac", anim = "Piss_in", name = "Etrafa bak ve işe" },
                { blockName = "beach", anim = "Bather", name = "Arabanın Üzerine Uzan" },
                { blockName = "gangs", anim = "DEALER_DEAL", name = "Parayı ver lan Or*sbu" },
                { blockName = "gangs", anim = "leanIDLE", name = "Araca Yaslan" },
                { blockName = "aimtut", anim = "python_crouchfire", name = "Silah Tut" },
                { blockName = "anim", anim = "continencia", name = "Asker Selamı" },
                { blockName = "Silah", anim = "colt45_fire_2hands", name = "Şekilli Silah Tut" },
                { blockName = "cop_ambient", anim = "Coplook_Loop", name = "Kolları Bağla ve Bekle" },
                { blockName = "cop_ambient", anim = "Coplook_think", name = "Kafayla Onayla" },
                { blockName = "uzan", anim = "bather", name = "Uzan 1" },
                { blockName = "uzan", anim = "ParkSit_W_loop", name = "Uzan 2" },
                { blockName = "uzan", anim = "ParkSit_M_loop", name = "Kamp Ateşi 2" },
                { blockName = "uzan", anim = "Lay_Bac_Loop", name = "Uzan 3" },
                { blockName = "uzan", anim = "SitnWait_loop_W", name = "Uzan 4" },
                { blockName = "Silahtutus", anim = "gsign5LH", name = "Silah Tutuş" },
                { blockName = "silahtut", anim = "prst_loopa", name = "Belinde Silah Tut" },
                { blockName = "silahomuza", anim = "Coplook_in", name = "Omuzunda Silah Tut" },
                { blockName = "duvarotur", anim = "bather", name = "Duvara Yaslan" },
                { blockName = "duvarotur", anim = "ParkSit_M_loop", name = "Duvarının Üstüne Otur" },
                { blockName = "duvarotur", anim = "SitnWait_loop_W", name = "Duvara Yaslan" },
                { blockName = "dealer", anim = "DEALER_IDLE", name = "Abiyi Golla" },
            },
        },
        [4] = {
            name = "+18 Animasyonlar",
            icon = "",
            list = {
                { blockName = "paulnmac", anim = "Piss_loop", name = "Dalgayı Sapla" },
                { blockName = "paulnmac", anim = "Piss_Out", name = "Dalgayı Kapat" },
                { blockName = "sex", anim = "SEX_1to2_P", name = "Erkek 1" },
                { blockName = "sex", anim = "SEX_1_Cum_P", name = "Erkek 2" },
                { blockName = "sex", anim = "SEX_1_Fail_P", name = "Erkek 3" },
                { blockName = "sex", anim = "SEX_1_P", name = "Erkek 4" },
                { blockName = "sex", anim = "SEX_2to3_P", name = "Erkek 5" },
                { blockName = "sex", anim = "SEX_2_Fail_P", name = "Erkek 6" },
                { blockName = "sex", anim = "SEX_2_P", name = "Erkek 7" },
                { blockName = "sex", anim = "SEX_3_Fail_P", name = "Erkek 8" },
                { blockName = "sex", anim = "SEX_3_P", name = "Erkek 9" },
                { blockName = "sex", anim = "SEX_1to2_W", name = "Kadın 1" },
                { blockName = "sex", anim = "SEX_1_Cum_W", name = "Kadın 2" },
                { blockName = "sex", anim = "SEX_1_Fail_W", name = "Kadın 3" },
                { blockName = "sex", anim = "SEX_1_W", name = "Kadın 4" },
                { blockName = "sex", anim = "SEX_2to3_W", name = "Kadın 5" },
                { blockName = "sex", anim = "SEX_2_Fail_W", name = "Kadın 6" },
                { blockName = "sex", anim = "SEX_2_W", name = "Kadın 7" },
                { blockName = "sex", anim = "SEX_3_Fail_W", name = "Kadın  8" },
                { blockName = "beach_1", anim = "bather", name = "Kadın 9" },
            },
        },
        [5] = {
            name = "Yürüyüş Stilleri",
            icon = "",
            walk = true,
            list = {
                { number = 121, name = "Şekilli Yürü" },
                { number = 122, name = "Topal Yürü" },
                { number = 124, name = "Cesur Yürü" },
                { number = 126, name = "Sarhoş Yürü" },
                { number = 128, name = "Efendi Yürü" },
                { number = 57, name = "Emniyet Yürü" },
                { number = 61, name = "Koruma Yürüyüşü" },
                { number = 129, name = "Kız Yürüşüyü" },
                { number = 133, name = "Fahişe Yürüyüşü" },
                { number = 0, name = "Normal Yürüyüş" },

            },
        },
    }
}

local cacheAnim = {}
addEventHandler("onClientResourceStart", resourceRoot, function()
    local tick = getTickCount()
    local ifpCount = 0
    Async:iterate(1, #animTable.loadList, function(i)
        if not cacheAnim[animTable.loadList[i].src] then
            cacheAnim[animTable.loadList[i].src] = engineLoadIFP(animTable.loadList[i].src, animTable.loadList[i].blockName)
            ifpCount = ifpCount + 1
        end
    end);
    print(ifpCount .. " Adet IFP Başarıyla yüklendi.")
end)

local lastClick = 0

local selectCategory = 1
local selectAnimation = 1
local cateGoryState = false

local maxRow = 10
local scrollNum = 0

function renderAnimation ()
    w, h = 300, 30
    x, y = 20, 40
    dxDrawImage(x, y, w, 100, "files/display.png")
    dxDrawRectangle(x, y + 100, w, h, tocolor(0, 0, 0, 255))
    if not cateGoryState then
        dxDrawText("", x - 60, y + 100, x + w, y + 100 + h, tocolor(200, 200, 200, 180), 1, getFont("Fontawesome", 10), "center", "center")
        dxDrawText("Animasyonlar", x + 10, y + 100, x + w, y + 100 + h, tocolor(200, 200, 200, 180), 1, getFont("RobotoB", 10), "left", "center")
        dxDrawText("(" .. selectCategory .. "/" .. #animTable.animList .. ")", x + 10, y + 100, x + w - 10, y + 100 + h, tocolor(200, 200, 200, 180), 1, getFont("RobotoB", 8), "right", "center")
    else
        dxDrawText(animTable.animList[selectCategory].icon, x + 15 + dxGetTextWidth(animTable.animList[selectCategory].name, 1, getFont("RobotoB", 10)), y + 100, x + w, y + 100 + h, tocolor(200, 200, 200, 180), 1, getFont("Fontawesome", 10), "left", "center")
        dxDrawText(animTable.animList[selectCategory].name, x + 10, y + 100, x + w, y + 100 + h, tocolor(200, 200, 200, 180), 1, getFont("RobotoB", 10), "left", "center")
        dxDrawText("(" .. selectAnimation .. "/" .. #animTable.animList[selectCategory].list .. ")", x + 10, y + 100, x + w, y + 100 + h, tocolor(200, 200, 200, 180), 1, getFont("RobotoB", 10), "right", "center")
    end
    y = y + 100
    if not cateGoryState then
        if getKeyState("arrow_d") and lastClick + 200 <= getTickCount() then
            lastClick = getTickCount()
            playSounder("menu")
            if selectCategory < #animTable.animList then
                selectCategory = selectCategory + 1
            else
                selectCategory = 1
            end
        elseif getKeyState("arrow_u") and lastClick + 200 <= getTickCount() then
            lastClick = getTickCount()
            playSounder("menu")
            if selectCategory > 1 then
                selectCategory = selectCategory - 1
            else
                selectCategory = #animTable.animList
            end
        elseif getKeyState("enter") and lastClick + 200 <= getTickCount() then
            lastClick = getTickCount()
            playSounder("enter")
            cateGoryState = true
        elseif getKeyState("backspace") and lastClick + 200 <= getTickCount() then
            lastClick = getTickCount()
            playSounder("enter")
            renderAnim = nil
            removeEventHandler("onClientRender", root, renderAnimation)
            toggleAllControls(true)
            showChat(true)
        end

        for key, value in ipairs(animTable.animList) do
            y = y + 30
            if selectCategory == key then
                if key % 2 == 0 then
                    dxDrawRectangle(x, y, w, h, tocolor(200, 200, 200, 150))
                else
                    dxDrawRectangle(x, y, w, h, tocolor(200, 200, 200, 200))
                end
                dxDrawText(value.icon, x + 5, y, x + w, y + h, tocolor(20, 20, 20), 1, getFont("Fontawesome", 10), "left", "center")
                dxDrawText(value.name, x + 30, y, x + w, y + h, tocolor(20, 20, 20), 1, getFont("Roboto", 10), "left", "center")
            else
                if key % 2 == 0 then
                    dxDrawRectangle(x, y, w, h, tocolor(0, 0, 0, 150))
                else
                    dxDrawRectangle(x, y, w, h, tocolor(0, 0, 0, 200))
                end
                dxDrawText(value.icon, x + 5, y, x + w, y + h, tocolor(200, 200, 200), 1, getFont("Fontawesome", 10), "left", "center")
                dxDrawText(value.name, x + 30, y, x + w, y + h, tocolor(200, 200, 200), 1, getFont("Roboto", 10), "left", "center")
            end
        end
    else

        if getKeyState("backspace") and lastClick + 200 <= getTickCount() then
            lastClick = getTickCount()
            playSounder("menu")
            cateGoryState = false
            selectCategory = 1
            selectAnimation = 1
            scrollNum = 0
        end
        local animRow = 0
        local animRow2 = 0
        if getKeyState("arrow_d") and lastClick + 200 <= getTickCount() then
            lastClick = getTickCount()

            if selectAnimation < maxRow then
                playSounder("menu")
                if selectAnimation < #animTable.animList[selectCategory].list then
                    selectAnimation = selectAnimation + 1
                else
                    selectAnimation = 1
                end
            else
                playSounder("menu")
                if scrollNum < #animTable.animList[selectCategory].list - maxRow then
                    scrollNum = scrollNum + 1
                    selectAnimation = selectAnimation + 1
                else
                    scrollNum = 0
                    selectAnimation = 1
                end
            end
        elseif getKeyState("arrow_u") and lastClick + 200 <= getTickCount() then
            lastClick = getTickCount()
            playSounder("menu")
            if selectAnimation > 1 then
                selectAnimation = selectAnimation - 1
                if scrollNum > 0 then
                    scrollNum = scrollNum - 1
                end
            else
                scrollNum = #animTable.animList[selectCategory].list - maxRow
                selectAnimation = #animTable.animList[selectCategory].list
            end
        end

        for key, value in ipairs(animTable.animList[selectCategory].list) do
            animRow2 = animRow2 + 1
            if (key > scrollNum and animRow < maxRow) then
                animRow = animRow + 1
                y = y + 30
                if selectAnimation == key then
                    if key % 2 == 0 then
                        dxDrawRectangle(x, y, w, h, tocolor(200, 200, 200, 150))
                    else
                        dxDrawRectangle(x, y, w, h, tocolor(200, 200, 200, 200))
                    end
                    dxDrawText(value.name, x + 5, y, x + w, y + h, tocolor(20, 20, 20), 1, getFont("Roboto", 10), "left", "center")
                    if getKeyState("enter") and lastClick + 200 <= getTickCount() then
                        lastClick = getTickCount()
                        if getElementData(localPlayer, "restrain") == 1 then
                            exports.infobox:addBox("error", "Kelepceliyken animasyon kullanamazsin.")
                        elseif not animTable.animList[selectCategory].walk then
                            triggerServerEvent(
                                "alrAnim >> setAnimation",
                                localPlayer,
                                value.blockName,
                                value.anim
                            )
                        else
                            triggerServerEvent(
                                "alrAnim >> setWalk",
                                localPlayer,
                                value.number
                            )
                        end                        

                    end
                else
                    if key % 2 == 0 then
                        dxDrawRectangle(x, y, w, h, tocolor(0, 0, 0, 150))
                    else
                        dxDrawRectangle(x, y, w, h, tocolor(0, 0, 0, 200))
                    end
                    dxDrawText(value.name, x + 5, y, x + w, y + h, tocolor(200, 200, 200), 1, getFont("Roboto", 10), "left", "center")
                end
            end
        end
    end

    dxDrawRectangle(x, y + 30, w, h, tocolor(0, 0, 0, 255))
    dxDrawText("", x, y + 30, x + w, y + 30 + h, tocolor(200, 200, 200), 1, getFont("Fontawesome", 10), "center", "top")
    dxDrawText("", x, y + 30, x + w, y + 30 + h, tocolor(200, 200, 200), 1, getFont("Fontawesome", 10), "center", "bottom")
end

bindKey("F4", "down", function()
    if not renderAnim then
        renderAnim = true
        addEventHandler("onClientRender", root, renderAnimation)
        toggleAllControls(false)
        showChat(false)
    else
        renderAnim = nil
        removeEventHandler("onClientRender", root, renderAnimation)
        toggleAllControls(true)
        showChat(true)
    end
end)

local bugedWalkingStlye = {[127] = true,}

addEvent("alrAnim >> setAnimation", true)
addEventHandler("alrAnim >> setAnimation", root, function(player, block, anim)
    if getElementData(player, "restrain") == 1 then return end

    if not bugedWalkingStlye[getPedWalkingStyle(player)] then
        setPedAnimation(player, block, anim, -1, true, false, false, true)
    else
        --exports.infobox:addBox('error', 'Bu yürüyüş stilinde animasyon yapamazsınız.')
    end
end)

addEvent("alrAnim >> playAnimation", true)
addEventHandler("alrAnim >> playAnimation", root, function(player, block, anim)
    if not isElement(player) then return end
    if getElementData(player, "restrain") == 1 then return end

    if not bugedWalkingStlye[getPedWalkingStyle(player)] then
        setPedAnimation(player, block, anim, -1, true, false, false, true)
    end
end)


function playSounder(tax)
    if tax == "menu" then
        playSound(':tuning/files/sounds/menunavigate.mp3')
    elseif tax == "enter" then
        playSound(':tuning/files/sounds/menuenter.mp3')
    elseif tax == "backspace" then
        playSound(':tuning/files/sounds/menuback.mp3')
    end
end

function roundedRectangle(x, y, w, h, borderColor, bgColor, postGUI)
    if (x and y and w and h) then
        if (not borderColor) then
            borderColor = tocolor(0, 0, 0, 180)
        end
        if (not bgColor) then
            bgColor = borderColor
        end
        dxDrawRectangle(x, y, w, h, bgColor, postGUI);
        dxDrawRectangle(x + 2, y - 1, w - 4, 1, borderColor, postGUI);
        dxDrawRectangle(x + 2, y + h, w - 4, 1, borderColor, postGUI);
        dxDrawRectangle(x - 1, y + 2, 1, h - 4, borderColor, postGUI);
        dxDrawRectangle(x + w, y + 2, 1, h - 4, borderColor, postGUI);

        dxDrawRectangle(x + 0.5, y + 0.5, 1, 2, borderColor, postGUI);
        dxDrawRectangle(x + 0.5, y + h - 1.5, 1, 2, borderColor, postGUI);
        dxDrawRectangle(x + w - 0.5, y + 0.5, 1, 2, borderColor, postGUI);
        dxDrawRectangle(x + w - 0.5, y + h - 1.5, 1, 2, borderColor, postGUI);
    end
end

function isInBox(xS, yS, wS, hS)
    if (isCursorShowing()) then
        local cursorX, cursorY = getCursorPosition()
        cursorX, cursorY = cursorX * screenX, cursorY * screenY
        if (cursorX >= xS and cursorX <= xS + wS and cursorY >= yS and cursorY <= yS + hS) then
            return true
        else
            return false
        end
    end
end
