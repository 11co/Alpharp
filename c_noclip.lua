
SPEED_LAST_X, SPEED_LAST_Y, SPEED_LAST_Z = 0,0,0
SPEED_LAST_DIM, SPEED_LAST_INT = 0,0 
lastTime, check = 0, 0;

-- setTimer(function() check = 0 end, 1000, 0)
-- function detectAirBrake()
--     if getElementData(localPlayer, 'adminlevel') == 0 then
--         if not localPlayer.vehicle then
--             local position, dim, int = Vector3(getElementPosition(localPlayer)), getElementDimension(localPlayer), getElementInterior(localPlayer)
--             local fSpeedRatio = getDistanceBetweenPoints3D(SPEED_LAST_X, SPEED_LAST_Y, SPEED_LAST_Z, position.x, position.y, position.z)
--             if position then
--                 position = tonumber(position)
--                 -- if position > 0 then
--                     if getTickCount() > lastTime then
--                         lastTime = getTickCount() + 300
--                         SPEED_LAST_X, SPEED_LAST_Y, SPEED_LAST_Z, SPEED_LAST_DIM, SPEED_LAST_INT = position.x, position.y, position.z, dim, int
--                         if fSpeedRatio > 10 then
--                             if SPEED_LAST_DIM == dim and SPEED_LAST_INT == int then
--                                 check = check + 1
--                                 if check > 3 then
--                                     triggerServerEvent('mjolnir.beta -> addBan', localPlayer, localPlayer, {
--                                         style = 'kick',
--                                         reason = 'Noclip',
--                                     })
--                                 end
--                             end
--                         end
--                     end
--                 -- end
--             else
--                 iprint('hile')
--             end
--         end
--     end
-- end
-- addEventHandler("onClientPreRender", root, detectAirBrake)