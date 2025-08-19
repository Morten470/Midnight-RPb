local ECM = exports["fb_context"]

-- Table pour stocker les messages /me actifs
local activeMeMessages = {}

-- Fonction pour afficher le texte au-dessus de la tête (version synchronisée)
local function DisplayMeMessage(playerServerId, message, duration)
    -- Envoyer le message à tous les joueurs via le serveur
    TriggerServerEvent('fb_context:syncMeMessage', playerServerId, message, duration or 5000)
end

-- Événement pour afficher les messages des autres joueurs
RegisterNetEvent('fb_context:showMeMessage')
AddEventHandler('fb_context:showMeMessage', function(playerServerId, message, duration)
    local endTime = GetGameTimer() + duration
    
    CreateThread(function()
        while GetGameTimer() < endTime do
            local playerId = GetPlayerFromServerId(playerServerId)
            if playerId ~= -1 then
                local playerPed = GetPlayerPed(playerId)
                if DoesEntityExist(playerPed) then
                    local coords = GetEntityCoords(playerPed)
                    coords = vector3(coords.x, coords.y, coords.z + 1.0)
                    
                    -- Affichage 3D du texte
                    SetDrawOrigin(coords.x, coords.y, coords.z, 0)
                    SetTextFont(4)
                    SetTextProportional(1)
                    SetTextScale(0.0, 0.5)
                    SetTextColour(255, 255, 255, 255)
                    SetTextDropshadow(0, 0, 0, 0, 255)
                    SetTextEdge(2, 0, 0, 0, 150)
                    SetTextDropShadow()
                    SetTextOutline()
                    SetTextEntry("STRING")
                    SetTextCentre(1)
                    AddTextComponentString("La personne " .. message)
                    DrawText(0.0, 0.0)
                    ClearDrawOrigin()
                end
            end
            Wait(0)
        end
    end)
end)

-- Fonction pour demander un input (sans exemple)
local function GetUserInput(title, placeholder, maxLength)
    AddTextEntry('FMMC_KEY_TIP1', title)
    DisplayOnscreenKeyboard(1, "FMMC_KEY_TIP1", "", "", "", "", "", maxLength or 50)
    
    while UpdateOnscreenKeyboard() ~= 1 and UpdateOnscreenKeyboard() ~= 2 do
        Wait(0)
    end
    
    if UpdateOnscreenKeyboard() ~= 2 then
        return GetOnscreenKeyboardResult()
    end
    return nil
end

ECM:Register(function(screenPosition, hitSomething, worldPosition, hitEntity, normalDirection)
    if (not DoesEntityExist(hitEntity) or PlayerPedId() ~= hitEntity) then
        return
    end
 
    -- Option /me
    local worldMe = ECM:AddItem(0, "/me...")
    ECM:OnActivate(worldMe, function()
        CreateThread(function()
            Wait(100)
            local meWorld = GetUserInput('Message /me', '', 100) -- Pas d'exemple dans le placeholder
            if meWorld and meWorld ~= '' then
                ExecuteCommand('me ' .. meWorld)
                DisplayMeMessage(GetPlayerServerId(PlayerId()), meWorld, 8000)
            else
                if ESX and ESX.ShowNotification then
                    ESX.ShowNotification('Vous devez écrire un message.', 'error')
                else
                    TriggerEvent('esx:showNotification', 'Vous devez écrire un message.')
                end
            end
        end)
    end)

    -- [RESTE DE VOTRE CODE EXISTANT - NE PAS MODIFIER]
    local worldReport = ECM:AddItem(0, "/report...")
    ECM:OnActivate(worldReport, function()
        CreateThread(function()
            local worldReport = GetUserInput('Report STAFF', 'Décrivez le problème', 320)
            if worldReport and worldReport ~= '' then
                ExecuteCommand("report "..worldReport)
                if ESX and ESX.ShowNotification then
                    ESX.ShowNotification('Report envoyé à l\'équipe STAFF.', 'success')
                else
                    TriggerEvent('esx:showNotification', 'Report envoyé à l\'équipe STAFF.')
                end
            else
                if ESX and ESX.ShowNotification then
                    ESX.ShowNotification('Vous devez fournir un message.', 'error')
                else
                    TriggerEvent('esx:showNotification', 'Vous devez fournir un message.')
                end
            end
        end)
    end)

    local AnimationSubmenu = ECM:AddSubmenu(0, "Animation")

    local animWorld = ECM:AddItem(AnimationSubmenu, "/e... (émote)")
    local animLast = ECM:AddItem(AnimationSubmenu, "Rejouez la dernière animation")
    ECM:AddSeparator(AnimationSubmenu)
    local wave = ECM:AddItem(AnimationSubmenu, "Faire coucou (wave)")
    local valet3 = ECM:AddItem(AnimationSubmenu, "Mains derrière le dos (valet3)")
    local salute = ECM:AddItem(AnimationSubmenu, "Salut militaire (salute)")
    local airforce3 = ECM:AddItem(AnimationSubmenu, "Position militaire (airforce3)")
    ECM:OnActivate(airforce3, function() --- FOR PLAY /E AIRFORCE3
        ExecuteCommand('e airforce3')
    end)
    ECM:OnActivate(salute, function() --- FOR PLAY /E SALUTE
        ExecuteCommand('e salute')
    end)
    ECM:OnActivate(valet3, function() --- FOR PLAY /E VALET3
        ExecuteCommand('e valet3')
    end)
    ECM:OnActivate(wave, function() --- FOR PLAY /E WAVE
        ExecuteCommand('e wave')
    end)
    ECM:OnActivate(animWorld, function() --- FOR PLAY /E
        CreateThread(function()
            Wait(500)
            local animWorld = GetUserInput('Animation', 'Exemple: sit', 50)
            if animWorld and animWorld ~= '' then
                ExecuteCommand('e ' .. animWorld)
            else
                if ESX and ESX.ShowNotification then
                    ESX.ShowNotification('Vous devez écrire quelque chose.', 'error')
                else
                    TriggerEvent('esx:showNotification', 'Vous devez écrire quelque chose.')
                end
            end
        end)
    end)
    ECM:OnActivate(animLast, function() --- FOR PLAY /E
        if exports.scully_emotemenu then
            exports.scully_emotemenu:playEmote(lastEmote, lastVariant)
        end
    end)


 local cleanWorld = ECM:AddItem(0, "Se nettoyer")
ECM:OnActivate(cleanWorld, function()
    local playerPed = PlayerPedId()
    
    -- Charger l'animation de douche
    RequestAnimDict("mp_safehouseshower@male@")
    while not HasAnimDictLoaded("mp_safehouseshower@male@") do
        Wait(10)
    end
    
    -- Démarrer l'animation
    TaskPlayAnim(playerPed, "mp_safehouseshower@male@", "male_shower_idle_d", 8.0, -8.0, -1, 0, 0, false, false, false)
    
    -- Message /me
    TriggerServerEvent('fb_context:syncMeMessage', GetPlayerServerId(PlayerId()), "commence à se nettoyer", 5000)
    ESX.ShowNotification('Vous vous nettoyez...', 'info')
    
    -- Attendre 5 secondes
    Citizen.Wait(5000)
    
    -- Nettoyage complet
    ClearPedTasks(playerPed)
    ClearPedBloodDamage(playerPed)
    ClearPedWetness(playerPed)
    ResetPedVisibleDamage(playerPed)
    ClearPedLastWeaponDamage(playerPed)
    SetPedSweat(playerPed, 0.0)
    
    -- Synchroniser avec les autres joueurs
    TriggerServerEvent('perso:syncCleanPlayer', GetPlayerServerId(PlayerId()))
    
    -- Message final
    TriggerServerEvent('fb_context:syncMeMessage', GetPlayerServerId(PlayerId()), "est maintenant propre ", 5000)
    ESX.ShowNotification('Vous êtes maintenant propre !', 'success')
end)

-- Événement reçu pour nettoyer un joueur spécifique (visible par les autres joueurs)
RegisterNetEvent('perso:cleanPlayer')
AddEventHandler('perso:cleanPlayer', function(playerId)
    local targetPed = GetPlayerPed(GetPlayerFromServerId(playerId))
    
    ClearPedBloodDamage(targetPed)
    ClearPedWetness(targetPed)
    ResetPedVisibleDamage(targetPed)
    ClearPedLastWeaponDamage(targetPed)
    SetPedSweat(targetPed, 0.0)
end)
    
    

    local _src = source
    local playerPed = PlayerPedId(_src)
    local targetPlayer = NetworkGetPlayerIndexFromPed(hitEntity)
    local targetServerId = GetPlayerServerId(targetPlayer)
    local targetPseudo = GetPlayerName(targetPlayer)
    local hash = GetEntityModel(PlayerPedId())

    local Debug = ECM:AddSubmenu(0, "Outils de debug")
    local DebugID = ECM:AddItem(Debug, "ID (temp) : "..targetServerId)
    local DebugPseudo = ECM:AddItem(Debug, targetPseudo)
    local DebugPED = ECM:AddItem(Debug, GetEntityArchetypeName(hitEntity))
    ECM:AddSeparator(Debug)
    local DebugTechnique = ECM:AddItem(Debug, "Fiche technique")
    ECM:AddSeparator(Debug)
    local DebugAdminGizmo = ECM:AddItem(Debug, "Debug")
	ECM:OnActivate(DebugAdminGizmo, function()
        ExecuteCommand('debug')
	end)
    ECM:OnActivate(DebugID, function()
        if lib and lib.setClipboard then
            lib.setClipboard(tostring(targetServerId))
        end
        if ESX and ESX.ShowNotification then
            ESX.ShowNotification(targetServerId .. ' - Copié dans le presse papier.', 'info')
        else
            TriggerEvent('esx:showNotification', targetServerId .. ' - Copié dans le presse papier.')
        end
    end)
    ECM:OnActivate(DebugPseudo, function()
        if lib and lib.setClipboard then
            lib.setClipboard(targetPseudo)
        end
        if ESX and ESX.ShowNotification then
            ESX.ShowNotification(targetPseudo .. ' - Copié dans le presse papier.', 'info')
        else
            TriggerEvent('esx:showNotification', targetPseudo .. ' - Copié dans le presse papier.')
        end
    end)
    ECM:OnActivate(DebugPED, function()
        local pedName = GetEntityArchetypeName(hitEntity)
        if lib and lib.setClipboard then
            lib.setClipboard(pedName)
        end
        if ESX and ESX.ShowNotification then
            ESX.ShowNotification(pedName .. ' - Copié dans le presse papier.', 'info')
        else
            TriggerEvent('esx:showNotification', pedName .. ' - Copié dans le presse papier.')
        end
    end)
    ECM:OnActivate(DebugTechnique, function()
        local techInfo = "Pseudo du joueur : "..targetPseudo..", ID du joueur (temp) : "..targetServerId..", PED du joueur : "..GetEntityArchetypeName(hitEntity)
        if lib and lib.setClipboard then
            lib.setClipboard(techInfo)
        end
        if ESX and ESX.ShowNotification then
            ESX.ShowNotification('Fiche technique copiée dans le presse papier.', 'info')
        else
            TriggerEvent('esx:showNotification', 'Fiche technique copiée dans le presse papier.')
        end
    end)

    if ESX and ESX.PlayerData and ESX.PlayerData.job and ESX.PlayerData.job.name == 'police' then
        ECM:AddSeparator(0)
        local SASPOption = ECM:AddSubmenu(0, "(SASP) Options")
        local SASPOptionBackup1 = ECM:AddItem(SASPOption, "Demande de renfort (niveau 1)")
        local SASPOptionBackup2 = ECM:AddItem(SASPOption, "Demande de renfort (niveau 2)")
        local SASPOptionBackup3 = ECM:AddItem(SASPOption, "Demande de renfort (niveau 3)")
        ECM:OnActivate(SASPOptionBackup1, function()
            local playerPos = GetEntityCoords(hitEntity)
            local x,y,z = table.unpack(GetEntityCoords(hitEntity, false))
            local streetName = GetStreetNameAtCoord(x, y, z)
            TriggerServerEvent(
              "core_dispatch:addCall",
              "10-24",
              "Demande de renfort (niveau 1)",
              {{info = "Rue " .. streetName}},
              {playerPos[1], playerPos[2], playerPos[3]},
              "police",
              7000,
              502,
              0
          )
        end)
        ECM:OnActivate(SASPOptionBackup2, function()
            local playerPos = GetEntityCoords(hitEntity)
            local x,y,z = table.unpack(GetEntityCoords(hitEntity, false))
            local streetName = GetStreetNameAtCoord(x, y, z)
            TriggerServerEvent(
              "core_dispatch:addCall",
              "10-24",
              "Demande de renfort (niveau 2)",
              {{info = "Rue " .. streetName}},
              {playerPos[1], playerPos[2], playerPos[3]},
              "police",
              10000,
              503,
              0
          )
        end)
        ECM:OnActivate(SASPOptionBackup3, function()
            local playerPos = GetEntityCoords(hitEntity)
            local x,y,z = table.unpack(GetEntityCoords(hitEntity, false))
            local streetName = GetStreetNameAtCoord(x, y, z)
            TriggerServerEvent(
              "core_dispatch:addCall",
              "10-24",
              "Demande de renfort (niveau 3)",
              {{info = "Rue " .. streetName}},
              {playerPos[1], playerPos[2], playerPos[3]},
              "police",
              15000,
              504,
              0
          )
        end)
    end
    
    if ESX and ESX.PlayerData and ESX.PlayerData.group ~= 'user' then

        ECM:AddSeparator(0)

		local ped = hitEntity
        local targetPlayer = NetworkGetPlayerIndexFromPed(hitEntity)
        local targetServerId = GetPlayerServerId(targetPlayer)
		local playerAdmin = ECM:AddSubmenu(0, "(admin) Option")
		
        local playerAdminArmour = ECM:AddItem(playerAdmin, "Gilet (full)")
		ECM:OnActivate(playerAdminArmour, function()
        local ped = PlayerPedId()
        SetPedArmour(ped, 100) -- Full armor
		end)
		
		 local playerAdminArmour = ECM:AddItem(playerAdmin, "Gilet 0")
		ECM:OnActivate(playerAdminArmour, function()
        local ped = PlayerPedId()
        SetPedArmour(ped, 0) -- No armor
		end)
		
		
		local playerAdminRevive = ECM:AddItem(playerAdmin, "Revive")
		ECM:OnActivate(playerAdminRevive, function()
            ExecuteCommand('revive')
		end)

        local playerAdminHeal = ECM:AddItem(playerAdmin, "Heal")
		ECM:OnActivate(playerAdminHeal, function()
            ExecuteCommand('heal')
		end)


         local playerAdminSearchItems = ECM:AddItem(playerAdmin, "Rechercher un items")
        ECM:OnActivate(playerAdminSearchItems, function()
            Citizen.Wait(500)
            local SearchItemsName = exports["fb_ui"]:ShowInput(  '"water" par exemple', false, 100, "small_text")
            ExecuteCommand("searchitems "..SearchItemsName)
        end)
   local playerAdminSeeIDs = ECM:AddItem(playerAdmin, "Voir IDs proches")
ECM:OnActivate(playerAdminSeeIDs, function()
    local showIDs = not (LocalPlayer.state.showingIDs or false)
    LocalPlayer.state:set('showingIDs', showIDs, true)
    
    if showIDs then
        ESX.ShowNotification("Affichage des IDs activé", 'success')
        
        CreateThread(function()
            while LocalPlayer.state.showingIDs do
                local playerCoords = GetEntityCoords(PlayerPedId())
                
                -- 1. AFFICHAGE DE VOTRE PROPRE ID (NOUVEAU)
                local myID = GetPlayerServerId(PlayerId())
                local myName = GetPlayerName(PlayerId())
                local myText = ("ID %d | %s"):format(myID, myName)
                local myOnScreen, myX, myY = GetScreenCoordFromWorldCoord(playerCoords.x, playerCoords.y, playerCoords.z + 1.2) -- Position légèrement plus haute
                
                if myOnScreen then
                    SetTextScale(0.5, 0.5)
                    SetTextFont(6)
                    SetTextColour(255, 255, 255, 255) -- Vert fluo
                    SetTextOutline()
                    SetTextEntry("STRING")
                    SetTextCentre(1)
                    AddTextComponentString(myText)
                    DrawText(myX, myY)
                end
                
                -- 2. AFFICHAGE DES AUTRES JOUEURS (EXISTANT)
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
                                SetTextColour(255, 255, 255, 255) -- Blanc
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

        local playerAdminInfo = ECM:AddSubmenu(0, "(admin) Information")
        local playerAdminInfoIdentifiant = ECM:AddItem(playerAdminInfo, "Identifiant")
		ECM:OnActivate(playerAdminInfoIdentifiant, function()
            if ESX and ESX.PlayerData and ESX.PlayerData.identifier then
                if lib and lib.setClipboard then
                    lib.setClipboard(ESX.PlayerData.identifier)
                end
                if ESX and ESX.ShowNotification then
                    ESX.ShowNotification(ESX.PlayerData.identifier .. ' - Copié dans le presse papier.', 'info')
                else
                    TriggerEvent('esx:showNotification', ESX.PlayerData.identifier .. ' - Copié dans le presse papier.')
                end
            end
		end)
        local playerAdminInfoPseudo = ECM:AddItem(playerAdminInfo, "Pseudo : "..targetPseudo)
		ECM:OnActivate(playerAdminInfoPseudo, function()
            if lib and lib.setClipboard then
                lib.setClipboard(targetPseudo)
            end
            if ESX and ESX.ShowNotification then
                ESX.ShowNotification(targetPseudo .. ' - Copié dans le presse papier.', 'info')
            else
                TriggerEvent('esx:showNotification', targetPseudo .. ' - Copié dans le presse papier.')
            end
		end)
        
        if ESX and ESX.PlayerData and ESX.PlayerData.firstName and ESX.PlayerData.lastName then
            local playerAdminInfoNomPrenom = ECM:AddItem(playerAdminInfo, "Prénom : "..ESX.PlayerData.firstName..", nom : "..ESX.PlayerData.lastName)
            ECM:OnActivate(playerAdminInfoNomPrenom, function()
                local fullName = ESX.PlayerData.firstName.." "..ESX.PlayerData.lastName
                if lib and lib.setClipboard then
                    lib.setClipboard(fullName)
                end
                if ESX and ESX.ShowNotification then
                    ESX.ShowNotification(fullName .. ' - Copié dans le presse papier.', 'info')
                else
                    TriggerEvent('esx:showNotification', fullName .. ' - Copié dans le presse papier.')
                end
            end)
        end

        local function GetPlayerSex()
            if ESX and ESX.PlayerData and ESX.PlayerData.sex then
                if ESX.PlayerData.sex == "m" then
                    return "homme"
                else
                    return "femme"
                end
            else
                return "inconnu"
            end
        end
        
        local playerAdminInfoSexe = ECM:AddItem(playerAdminInfo, "Sexe : "..GetPlayerSex())
		ECM:OnActivate(playerAdminInfoSexe, function()
            local sex = GetPlayerSex()
            if lib and lib.setClipboard then
                lib.setClipboard(sex)
            end
            if ESX and ESX.ShowNotification then
                ESX.ShowNotification(sex .. ' - Copié dans le presse papier.', 'info')
            else
                TriggerEvent('esx:showNotification', sex .. ' - Copié dans le presse papier.')
            end
		end)
        
        if ESX and ESX.PlayerData and ESX.PlayerData.height then
            local playerAdminInfoHeight = ECM:AddItem(playerAdminInfo, "Taille : "..ESX.PlayerData.height.." cm")
            ECM:OnActivate(playerAdminInfoHeight, function()
                local height = ESX.PlayerData.height.." cm"
                if lib and lib.setClipboard then
                    lib.setClipboard(height)
                end
                if ESX and ESX.ShowNotification then
                    ESX.ShowNotification(height .. ' - Copié dans le presse papier.', 'info')
                else
                    TriggerEvent('esx:showNotification', height .. ' - Copié dans le presse papier.')
                end
            end)
        end
    end
end)