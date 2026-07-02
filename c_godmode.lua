local health = getElementHealth(localPlayer)

-- addEventHandler('onClientPlayerDamage', localPlayer, 
--     function(attacker, weapon, bodypart)
--         setTimer(function()
--             if getElementData(localPlayer, 'dead') == 0 then
--                 newHealth = getElementHealth(localPlayer)
--                 if (newHealth == health) and newHealth > 0 then 
--                     triggerServerEvent('mjolnir.beta -> addBan', localPlayer, localPlayer, {
--                         style = 'kick',
--                         reason = 'GodMode',
--                     })
--                 end
--                 health = newHealth
--             end
--         end, 10, 1)
--     end
-- )
