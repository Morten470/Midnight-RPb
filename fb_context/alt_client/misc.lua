local weathers = {
    "Clear",
    "Extrasunny",
    "Clouds",
    "Overcast",
    "Rain",
    "Clearing",
    "Thunder",
    "Smog",
    "Foggy",
    "Xmas",
    "Halloween",
    "Snowlight",
    "Blizzard"
}

local times = {
    { "Matin", 8 },
    { "Midi", 12 },
    { "Milieu d'après midi", 15 },
    { "Début de soirée", 18 },
    { "Nuit", 22 },
}

ESX = exports["es_extended"]:getSharedObject()

local ECM = exports["fb_context"]

ECM:Register(function(screenPosition, hitSomething, worldPosition, hitEntity, normalDirection)
    if (DoesEntityExist(hitEntity) and not IsEntityAVehicle(hitEntity) and not IsEntityAPed(hitEntity) and not IsEntityAnObject(hitEntity)) then
        -- Menu options existant
    end

    if ESX.PlayerData and ESX.PlayerData.group ~= 'user' then
        if (DoesEntityExist(hitEntity) and not IsEntityAVehicle(hitEntity) and not IsEntityAPed(hitEntity) and not IsEntityAnObject(hitEntity)) then
            local admin1 = ECM:AddSubmenu(0, "(admin)")

            -- Nouvelle fonctionnalité Voir IDs
            local itemShowIDs = ECM:AddItem(admin1, "Voir IDs proches")
            ECM:OnActivate(itemShowIDs, function()
                local showIDs = not (LocalPlayer.state.showingIDs or false)
                LocalPlayer.state:set('showingIDs', showIDs, true)
                
                if showIDs then
                    ESX.ShowNotification("Affichage des IDs activé", 'success')
                    CreateThread(function()
                        while LocalPlayer.state.showingIDs do
                            local playerCoords = GetEntityCoords(PlayerPedId())
                            
                            -- Afficher votre ID
                            local myID = GetPlayerServerId(PlayerId())
                            local myName = GetPlayerName(PlayerId())
                            local myText = ("MOI: ID %d | %s"):format(myID, myName)
                            local myOnScreen, myX, myY = GetScreenCoordFromWorldCoord(playerCoords.x, playerCoords.y, playerCoords.z + 1.2)
                            
                            if myOnScreen then
                                SetTextScale(0.5, 0.5)
                                SetTextFont(6)
                                SetTextColour(255, 255, 255, 255)
                                SetTextOutline()
                                SetTextEntry("STRING")
                                SetTextCentre(1)
                                AddTextComponentString(myText)
                                DrawText(myX, myY)
                            end
                            
                            -- Afficher les autres joueurs
                            for _, player in ipairs(GetActivePlayers()) do
                                if player ~= PlayerId() then
                                    local targetPed = GetPlayerPed(player)
                                    local targetCoords = GetEntityCoords(targetPed)
                                    local distance = #(playerCoords - targetCoords)
                                    
                                    if distance < 250.0 then
                                        local serverId = GetPlayerServerId(player)
                                        local name = GetPlayerName(player)
                                        local text = ("ID: %d | %s"):format(serverId, name)
                                        local onScreen, x, y = GetScreenCoordFromWorldCoord(targetCoords.x, targetCoords.y, targetCoords.z + 1.0)
                                        
                                        if onScreen then
                                            SetTextScale(0.5, 0.5)
                                            SetTextFont(6)
                                            SetTextColour(255, 255, 255, 255)
                                            SetTextOutline()
                                            SetTextEntry("STRING")
                                            SetTextCentre(1)
                                            AddTextComponentString(text)
                                            DrawText(x, y)
                                        end
                                    end
                                end
                            end
                            Wait(0)
                        end
                    end)
                else
                    ESX.ShowNotification("Affichage des IDs désactivé", 'info')
                end
            end)

            -- Commandes existantes
            local itemTeleport = ECM:AddItem(admin1, "Se TP")
            local itemVehicle = ECM:AddItem(admin1, "Créer un véhicule")
            local itemPed = ECM:AddItem(admin1, "Créer un PNJ")
            local itemtxAdmin = ECM:AddItem(admin1, "txAdmin")
            local itemCreateExplosion = ECM:AddItem(admin1, "Créer une explosion")

            local adminRevive = ECM:AddSubmenu(admin1, "Revive")
            local adminReviveAll = ECM:AddItem(adminRevive, "Revive ALL")
            local adminRevive10 = ECM:AddItem(adminRevive, "Revive 10 mètre")
            local adminRevive50 = ECM:AddItem(adminRevive, "Revive 50 mètre")
            local adminRevive100 = ECM:AddItem(adminRevive, "Revive 100 mètre")
            local adminRevive150 = ECM:AddItem(adminRevive, "Revive 150 mètre")
            local adminRevive300 = ECM:AddItem(adminRevive, "Revive 300 mètre")

            local adminHeal = ECM:AddSubmenu(admin1, "Heal")
            local adminHealAll = ECM:AddItem(adminHeal, "Heal ALL")
            local adminHeal10 = ECM:AddItem(adminHeal, "Heal 10 mètre")
            local adminHeal100 = ECM:AddItem(adminHeal, "Heal 100 mètre")
            local adminHeal300 = ECM:AddItem(adminHeal, "Revive 300 mètre")

            ECM:OnActivate(itemTeleport, function()
                SetEntityCoords(PlayerPedId(), worldPosition)
            end)

            ECM:OnActivate(itemCreateExplosion, function()
                AddExplosion(worldPosition, 0, 10.0, true, false, 2.0)
            end)

            ECM:OnActivate(itemtxAdmin, function()
                ExecuteCommand("tx")
            end)

            ECM:OnActivate(itemVehicle, function()
                Citizen.Wait(500)
                local VehHash = exports["input"]:OpenInputDialog('"argento"', false, 320., "small_text")
                if not IsModelInCdimage(VehHash) then return end
                RequestModel(VehHash)
                while not HasModelLoaded(VehHash) do
                    Wait(0)
                end
                local MyPed = PlayerPedId()
                local Vehicle = CreateVehicle(VehHash, worldPosition, GetEntityHeading(MyPed), true, false)
                SetModelAsNoLongerNeeded(VehHash)
            end)

            ECM:OnActivate(itemPed, function()
                Citizen.Wait(500)
                local modelHash = exports["input"]:ShowSync('https://docs.fivem.net/docs/game-references/ped-models/', false, 320., "small_text")
                Citizen.Wait(500)
                local MyPed = PlayerPedId()
                local heading = exports["input"]:ShowSync('Votre heading : '..GetEntityHeading(MyPed), false, 320., "small_text")
                TriggerServerEvent("ContextMenu:Misc:CreatePed", modelHash, worldPosition, heading)
            end)

            -- Commandes revive/heal
            ECM:OnActivate(adminReviveAll, function() ExecuteCommand("reviveall") end)
            ECM:OnActivate(adminRevive10, function() ExecuteCommand("revivearea 10") end)
            ECM:OnActivate(adminRevive50, function() ExecuteCommand("revivearea 50") end)
            ECM:OnActivate(adminRevive100, function() ExecuteCommand("revivearea 100") end)
            ECM:OnActivate(adminRevive150, function() ExecuteCommand("revivearea 150") end)
            ECM:OnActivate(adminRevive300, function() ExecuteCommand("revivearea 300") end)

            ECM:OnActivate(adminHealAll, function() ExecuteCommand("healarea 500000000") end)
            ECM:OnActivate(adminHeal10, function() ExecuteCommand("healarea 10") end)
            ECM:OnActivate(adminHeal100, function() ExecuteCommand("healarea 100") end)
            ECM:OnActivate(adminHeal300, function() ExecuteCommand("healarea 300") end)
        end

        if (not hitSomething) then
            local submenuTemps = ECM:AddItem(0, "(admin) Easytime")
            ECM:OnActivate(submenuTemps, function()
                ExecuteCommand("easytime")
            end)
        end

        if (not hitSomething) then
            local submenuWeather = ECM:AddSubmenu(0, "(admin) Changer la météo")
            for i = 1, #weathers, 1 do
                local itemWeather = ECM:AddItem(submenuWeather, weathers[i])
                ECM:OnActivate(itemWeather, function()
                    Notification("STAFF", "Cette option est désactivée.", 3500)
                end)
            end
    
            local submenuTime = ECM:AddSubmenu(0, "(admin) Changer l'heure")
            for i = 1, #times, 1 do
                local itemTime = ECM:AddItem(submenuTime, times[i][1])
                ECM:OnActivate(itemTime, function()
                    Notification("STAFF", "Cette option est désactivée.", 3500)
                end)
            end
        end
    end
end)