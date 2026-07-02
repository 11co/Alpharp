allowedFactions = {[1]=true, [4]=true,}

function getElementInteractions(element)
    interactions = {}
    local type = getElementType(element)
    local model = getElementModel(element)
    
    if getElementData(localPlayer, 'toggleInterface', true) then
        return false
    end

    if type == 'player' then
        restrain = getElementData(element, 'restrain') or 0

        if allowedFactions[getElementData(localPlayer, 'faction') or -1] then
            table.insert(interactions, {'GSR Kontrolü', '', 12, 12,
                function() 
                    triggerServerEvent('police -> getPlayerGun', localPlayer, localPlayer, element)
                end
            })
        end

        table.insert(interactions, {'Üstara', '', 12, 12,
            function() 
                triggerServerEvent('police -> getPlayerInventory', localPlayer, localPlayer, element)
            end
        })

        table.insert(interactions, {'Tanış', '', 12, 12,
            function() 
                triggerServerEvent('friends -> newPlayer', localPlayer, localPlayer, element)
            end
        })

        if restrain == 0 then
            table.insert(interactions, {'Kelepçele', '', 12, 12,
                function() 
                    triggerServerEvent('cuffCommandPlayer', localPlayer, localPlayer, 'kelepce', getElementData(element, 'playerid'))
                end
            })
        elseif restrain == 1 then
            table.insert(interactions, {'Kelepçeyi Çıkart', '', 13, 12,
            function() 
                triggerServerEvent('unCuffCommandPlayer', localPlayer, localPlayer, 'kelepce', getElementData(element, 'playerid'))
            end
        })
        end

    elseif type  == 'vehicle' then

        table.insert(interactions, {'Kapı Kontrolü', '', 12, 12,
            function() 
                exports['vehicle-system']:openVehicleDoorGUI(element)
            end
        })

        table.insert(interactions, {'Envanter', '', 14, 12,
            function() 
                triggerEvent('openVehicleMenu', localPlayer, localPlayer)
            end
        })

    elseif type  == 'object' then

        if model == exports.trash:getOppenedTrashCan() or model == exports.trash:getClosedTrashCan() then

            table.insert(interactions, {'Çöp Kutusunu Karıştır', '', 14, 12,
                function() 
                    exports.trash:openTrashBox(localPlayer, element)
                end
            })

            if getElementData(localPlayer, 'adminlevel') >= 8 then
                table.insert(interactions, {'Çöp Kutusunu Yenile', '', 14, 12,
                    function() 
                        exports.trash:restoreTrashBox(localPlayer, element)
                    end
                })
            end

        elseif  getElementModel(element) == 2942 then

            table.insert(interactions, {'Şifreni Tuşla', '', 12, 13,
                function() 
                    exports.al_bank:toggleAtmMenu()
                end
            })

        end

    elseif type  == 'ped' then

        local allowedPeds = {
            ['Vergi Dairesi'] = true,
            ['Richard Robertson'] = true,
            ['Carl Robert'] = true,
            ['Murat Boran'] = true,
            ['Noel Baba'] = true,
            ['Nazmi Doğan'] = true,
            ['Burak Yıldızeli'] = true,
            ['Easter'] = true,
            ['Lester'] = true,
        }

        local name = getElementData(element, 'name')

        if name == 'İllegal Pazar' then
            table.insert(interactions, {'Pazarı Aç', '', 10, 12,
                function() 
                    triggerEvent('al_illegal -> openMenu', localPlayer)
                end})
            table.insert(interactions, {'Paraları Topla', '', 14, 12,
                function() 
                    triggerServerEvent('al_illegal > server', localPlayer, localPlayer, 'takeVendorMoney')
                end})
        elseif name == 'Miner' then
            table.insert(interactions, {'Demirleri Sat', '', 10, 12,
            function() 
                triggerServerEvent('takeMinerMoney', localPlayer, localPlayer)
            end})
        elseif name == 'Telefon Satıcısı' then
            table.insert(interactions, {'Telefon Al', '', 10, 12, 
                 function() 
                    triggerEvent("phone:openMarket", localPlayer) 
                end
            })
        elseif name == 'Altın Tüccarı' then
            table.insert(interactions, {'Arayüzü Aç', '', 10, 12, 
                 function() 
                    triggerEvent("goldjob:openPanel", localPlayer) 
                end
            })
        elseif name == 'Lojistik Ahmet' then
            table.insert(interactions, {'Arayüzü Aç', '', 10, 12, 
                 function() 
                    triggerServerEvent("trucker:requestNPCPanel", localPlayer) 
                end
            })
        elseif name == 'Çiçekçi' then
            table.insert(interactions, {'Arayüzü Aç', '', 10, 12, 
                 function() 
                    triggerEvent("cicekci:openPanel", localPlayer) 
                end
            })
        elseif name == 'bank -> card -> ped' then
            table.insert(interactions, {'İletişime Geç', '', 10, 12,
                function() 
                    exports.al_bank:toggleCreditCardMenu()
                end
            })
        end

        if allowedPeds[name] then
            table.insert(interactions, {'Konuş', '', 10, 12,
                function() 
                    if name == 'Vergi Dairesi' then
                        exports.al_payday:togglePayWindow()
                    elseif name == 'Richard Robertson' then
                        triggerServerEvent('market:silah:panel:server', localPlayer, localPlayer)
                    elseif name == 'Carl Robert' then
                        triggerEvent('ammoNation', localPlayer)
                    elseif name == 'Murat Boran' then
                        triggerServerEvent('secondHand > open', localPlayer, localPlayer)
                    elseif name == 'Noel Baba' then
                        triggerEvent('lottery > ticket', localPlayer)
                    elseif name == 'Nazmi Doğan' then
                        triggerEvent('vehicle > decal', localPlayer)
                    elseif name == 'Easter' then
                        triggerServerEvent('easterEgg -> collectPrize', localPlayer, localPlayer, element)
                    elseif name == 'Lester' then
                        triggerEvent('robbery -> toggle', localPlayer)
                    end
                end
            })
        end
    end

    table.insert(interactions, {'Arayüzü Kapat', '', 17, 13,
        function() 
            closeInteraction()
        end
    })

    return interactions
end