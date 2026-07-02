local spamDiscord = {}
function refreshGameDetails()
    serial = getPlayerSerial(localPlayer)
    if not spamDiscord[localPlayer] then
        name = getPlayerName(localPlayer):gsub('_',' ')
        local hours = tonumber(getElementData(localPlayer, 'hoursplayed')) or 0
        if hours < 15 then
            if getPedArmor(localPlayer) ~= 0 then
                spamDiscord[localPlayer] = true
                triggerServerEvent('discord.sendMessage', localPlayer,
                    'Mjolnir',
                    ':jigsaw: ['..serial..'] serial numaralı, kişi '..name..' adında ve **Armor** tespit edildi lütfen kontrol edin.'
                )
            end
            if getElementHealth(localPlayer) > 100 then
                spamDiscord[localPlayer] = true
                triggerServerEvent('discord.sendMessage', localPlayer,
                    'Mjolnir',
                    ':jigsaw: ['..serial..'] serial numaralı, kişi '..name..' adında ve **Yüksek Can** tespit edildi lütfen kontrol edin.'
                )
            end
        end
    end

    if doesPedHaveJetPack (localPlayer) then
        triggerServerEvent('mjolnir.beta -> addBan', localPlayer, localPlayer, {
            style = 'kick',
            reason = '#8383',
        })
    end

    --if getPedMoveState(localPlayer) ~= 'fall' and (Vector3(getElementVelocity(localPlayer)) * 50).length > 35 then
        --triggerServerEvent('mjolnir.beta -> addBan', localPlayer, localPlayer, {
            --style = 'kick',
            --reason = '#7676',
        --})
    --end

    -- local accountID = getElementData(localPlayer, 'account:id') or 0
    -- local username = string.lower(getElementData(localPlayer, 'account:username')) or false
    -- if username and accountID ~= 0 then
    --     if getElementData(localPlayer, 'loggedin') == 1 then
    --         for index, player in ipairs(getElementsByType'player') do
    --             if player ~= localPlayer then
    --                 local targetAccountID = getElementData(player, 'account:id') or 0
    --                 local targetUsername = string.lower(getElementData(player, 'account:username') or '')
    --                 if targetAccountID == accountID or targetUsername == username then
    --                     -- triggerServerEvent('mjolnir.beta -> addBan', localPlayer, localPlayer, {
    --                     --     style = 'kick',
    --                     --     reason = 'MultiAccount',
    --                     -- })
    --                     -- triggerServerEvent('mjolnir.beta -> addBan', player, player, {
    --                     --     style = 'kick',
    --                     --     reason = '#1234',
    --                     -- })
    --                 end
    --             end
    --         end
    --     end
    -- end


end
setTimer(refreshGameDetails, 1000, 0)

-- addCommandHandler('3131', function()
--     setElementData(localPlayer, 'account:username', 'Denetim')
--     setElementData(localPlayer, 'account:id', 1)
-- end)