alinanHasarlar = {}
verilenHasarlar = {}

local serverTime = getRealTime()

function hasarlarWindow()
    if pencere then
        showCursor(false)
        destroyElement(pencere)
        pencere = nil
        return
    end
    showCursor(true)
    pencere = guiCreateWindow(380, 172, 611, 464, "Alpha Roleplay - Gelişmiş Hasarlar Arayüzü", false)
    guiWindowSetSizable(pencere, false)
    exports.global:centerWindow(pencere)

    lab1 = guiCreateLabel(16, 27, 521, 19, "Verilen Hasarlar:", false, pencere)

    verilengrid = guiCreateGridList(0.01, 0.11, 1, 0.35, true, pencere)
    guiGridListAddColumn(verilengrid, "Kişi", 0.2)
    guiGridListAddColumn(verilengrid, "Verilen Hasar", 0.2)
    guiGridListAddColumn(verilengrid, "Silah", 0.15)
    guiGridListAddColumn(verilengrid, "Bölge", 0.15)
    guiGridListAddColumn(verilengrid, "Tarih", 0.2)

    for i, v in ipairs(verilenHasarlar) do
        guiGridListAddRow(verilengrid, v.kisi, v.verilen, v.silah, v.bolge, v.tarih)
    end

    lab2 = guiCreateLabel(16, 220, 511, 19, "Alınan Hasarlar:", false, pencere)

    alinangrid = guiCreateGridList(0.01, 0.52, 1, 0.35, true, pencere)
    guiGridListAddColumn(alinangrid, "Kişi", 0.2)
    guiGridListAddColumn(alinangrid, "Alınan Hasar", 0.2)
    guiGridListAddColumn(alinangrid, "Silah", 0.15)
    guiGridListAddColumn(alinangrid, "Bölge", 0.15)
    guiGridListAddColumn(alinangrid, "Tarih", 0.2)

    for i, v in ipairs(alinanHasarlar) do
        guiGridListAddRow(alinangrid, v.kisi, v.verilen, v.silah, v.bolge, v.tarih)
    end

    kapat = guiCreateButton(0.01, 0.9, 1, 0.1, "Arayüzü Kapat", true, pencere)
    addEventHandler("onClientGUIClick", root, tikla)
end
addCommandHandler("hasarlar", hasarlarWindow)

function tikla()
    if source == kapat then
        removeEventHandler("onClientGUIClick", root, tikla)
        destroyElement(pencere)
        pencere = nil
        showCursor(false)
    end
end

bodyParts = {
    "nil",
    "nil",
    "Gövde",
    "Kalça",
    "Sol Kol",
    "Sağ Kol",
    "Sol Bacak",
    "Sağ Bacak",
    "Kafa"
}

weapons = {
    [0] = { name = "Yumruk" },
    [1] = { name = "Muşta" },
    [2] = { name = "Golf Sopası" },
    [3] = { name = "Cop" },
    [4] = { name = "Bıçak" },
    [5] = { name = "Sopa" },
    [6] = { name = "Kürek" },
    [7] = { name = "Istaka" },
    [8] = { name = "Katana" },
    [9] = { name = "Testere" },
    [22] = { name = "Colt-45" },
    [23] = { name = "Susturucu Tabanca" },
    [24] = { name = "Deagle" },
    [25] = { name = "Pompalı Tüfek" },
    [26] = { name = "Tüfek" },
    [27] = { name = "Askeri Pompalı Tüfek" },
    [28] = { name = "Uzi" },
    [29] = { name = "MP5" },
    [32] = { name = "Tec-9" },
    [30] = { name = "AK-47" },
    [31] = { name = "M4" },
    [33] = { name = "Fişekli Tüfek" },
    [34] = { name = "Sniper" },
    [35] = { name = "Roketatar" },
    [36] = { name = "Isı Görüşlü Roketatar" },
    [37] = { name = "Ateş Püskürtücü" },
    [38] = { name = "Minigun" },
    [54] = { name = "Dünya Hasarı" },
}

addEventHandler("onClientResourceStart", resourceRoot, function()
    triggerServerEvent("time.request", localPlayer)

    setTimer(function()
        triggerServerEvent("time.request", resourceRoot, localPlayer)
    end, 1000 * 30, 0)
end)

addEvent("time.response", true)
addEventHandler("time.response", localPlayer, function(time)
    serverTime = time
end)

addEventHandler("onClientPlayerDamage", root, function(attacker, weapon, bodypart, loss)

    if weapon == 59 and bodypart == 3 then
        triggerServerEvent('mjolnir.beta -> addBan', attacker, attacker, {
            style = 'ban',
            reason = '#7777',
        })
        return
    end

    local time = serverTime
    local hours = time.hour
    local minutes = time.minute
    local seconds = time.second
    local monthday = time.monthday
    local month = time.month
    local year = time.year
    local scs = string.format("%04d-%02d-%02d %02d:%02d:%02d", year + 1900, month + 1, monthday, hours, minutes, seconds)

    if attacker == false and source == getLocalPlayer() then
        table.insert(alinanHasarlar, { kisi = getPlayerName(source) or "Bilinmeyen Kişi", verilen = math.floor(loss) or "0", silah = weapons[weapon].name or "0", bolge = bodyParts[bodypart] or "0", tarih = scs })
        return
    end

    if attacker == getLocalPlayer() then
        table.insert(verilenHasarlar, { kisi = getPlayerName(source) or "Bilinmeyen Kişi", verilen = math.floor(loss) or "0", silah = weapons[weapon].name or "0", bolge = bodyParts[bodypart] or "0", tarih = scs })
    end

    if source == getLocalPlayer() then
        table.insert(alinanHasarlar, { kisi = getPlayerName(attacker) or "Bilinmeyen Kişi", verilen = math.floor(loss) or "0", silah = weapons[weapon].name or "0", bolge = bodyParts[bodypart] or "0", tarih = scs })
    end

end)