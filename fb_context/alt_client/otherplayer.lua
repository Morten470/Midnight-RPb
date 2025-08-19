local ECM = exports["fb_context"]

ECM:Register(function(screenPosition, hitSomething, worldPosition, hitEntity, normalDirection)
    if (not DoesEntityExist(hitEntity) or not IsPedAPlayer(hitEntity)) then
        return
    end

    RegisterNetEvent("targetServerId", function(entity)
        NetworkGetPlayerIndexFromPed(entity)
        GetPlayerServerId(targetPlayer)
    end)
    local targetPlayer = NetworkGetPlayerIndexFromPed(hitEntity)
    local targetServerId = GetPlayerServerId(targetPlayer)
    local targetPseudo = GetPlayerName(targetPlayer)

    local targetPlayerPlayerPed = NetworkGetPlayerIndexFromPed(PlayerPedId())
    local targetPseudoPlayerPed = GetPlayerName(targetPlayerPlayerPed)
    if (PlayerPedId() == hitEntity) then
        return
    end

    --[[if isInAnim then
        local Imitelanim = ECM:AddItem(0, "Imité l'animation ("..")")
        ECM:OnActivate(Imitelanim, function()
            local animDict, animName = GetEntityAnimation(hitEntity)
            TaskPlayAnim(PlayerPedId(), animDict, animName, 8.0, 1.0, -1, 0, 0, false, false, false)
            Notification("Erreur", "Fonctionnalité en développement...", 3500)
        end)
    end]]

    --[[local UseItemPlayer = ECM:AddSubmenu(0, "Utilisé un item")
    local UseItemPlayerMenotte = ECM:AddItem(UseItemPlayer, "x".. .." Menotte")
    local UseItemPlayerCiseaux = ECM:AddItem(UseItemPlayer, "x".. .." Ciseaux")
    ECM:OnActivate(UseItemPlayerMenotte, function()
        local coords = GetEntityCoords
        if (#(coords(hitEntity) - coords(cache.ped)) <= 2.0) then
            Notification("Erreur", "Fonctionnalité en développement...", 3500)
        else
            Notification("Erreur", "Trop loin...", 3500)
        end
    end)
    ECM:OnActivate(UseItemPlayerCiseaux, function()
        local coords = GetEntityCoords
        if (#(coords(hitEntity) - coords(cache.ped)) <= 2.0) then
            Notification("Erreur", "Fonctionnalité en développement...", 3500)
        else
            Notification("Erreur", "Trop loin...", 3500)
        end
    end)]]

    local SearchPlayer = ECM:AddItem(0, "Fouiller")
    ECM:OnActivate(SearchPlayer, function()
        local coords = GetEntityCoords
        if (#(coords(hitEntity) - coords(cache.ped)) <= 2.0) then
            exports.ox_inventory:openInventory('player', targetServerId)
            ExecuteCommand("me fouille l'individu")
        else
            Notification("Erreur", "Trop loin...", 3500)
        end
    end)

    --[[local GivePlayer = ECM:AddItem(0, "Donner des items")
    ECM:OnActivate(GivePlayer, function()
        local coords = GetEntityCoords
        if (#(coords(hitEntity) - coords(cache.ped)) <= 2.0) then

            Notification("Erreur", "Fonctionnalité en développement...", 3500)
        else
            Notification("Erreur", "Trop loin...", 3500)
        end
    end)]]


    local InteractCarry = ECM:AddSubmenu(0, "Porter")
    local Porte1 = ECM:AddItem(InteractCarry, "Porté sur le dos")
    ECM:OnActivate(Porte1, function()
        local coords = GetEntityCoords
        if (#(coords(hitEntity) - coords(cache.ped)) <= 2.0) then
            CarryPlayer(hitEntity)
        else
            Notification("Erreur", "Trop loin...", 3500)
        end
    end)
    local Porte2 = ECM:AddItem(InteractCarry, "Porté sur l'avant")
    ECM:OnActivate(Porte2, function()
        local coords = GetEntityCoords
        if (#(coords(hitEntity) - coords(cache.ped)) <= 2.0) then
            Notification("Erreur", "Options en développement...", 3500)
            CarryPlayer(hitEntity)
        else
            Notification("Erreur", "Trop loin...", 3500)
        end
    end)

    local Interact = ECM:AddSubmenu(0, "Interaction")
    local InteractHostage = ECM:AddItem(Interact, "Prendre en otage")
    ECM:OnActivate(InteractHostage, function()
        local coords = GetEntityCoords
        if (#(coords(hitEntity) - coords(cache.ped)) <= 2.0) then
            ExecuteCommand("hostage")
        else
            Notification("Erreur", "Trop loin...", 3500)
        end
    end)
    
    local Anim = ECM:AddSubmenu(0, "Animation")
    local AnimCheck = ECM:AddItem(Anim, "Faire un check")
    local AnimHug = ECM:AddItem(Anim, "Faire un câlin")
    ECM:OnActivate(AnimCheck, function()
        local coords = GetEntityCoords
        if (#(coords(hitEntity) - coords(cache.ped)) <= 2.0) then
            ExecuteCommand("e sbro")
        else
            Notification("Erreur", "Trop loin...", 3500)
        end
    end)
    ECM:OnActivate(AnimHug, function()
        local coords = GetEntityCoords
        if (#(coords(hitEntity) - coords(cache.ped)) <= 2.0) then
            ExecuteCommand("e shug")
        else
            Notification("Erreur", "Trop loin...", 3500)
        end
    end)

    local VoiceLevel1 = ECM:AddItem(0, "Suggérer une animation")
    ECM:OnActivate(VoiceLevel1, function()
        Citizen.Wait(500)
        local animMsg = exports["input"]:ShowSync("Animation a suggérer", false, 100, "small_text")
        if animMsg and animMsg ~= '' then
            TriggerServerEvent('ContextMenu:Player:Notify', targetServerId, nil, targetPseudoPlayerPed.." vous suggère de faire l'animation ~b~"..animMsg)
        else
            Notification(nil, "Vous devez écrire quelque chose.", 3500)
        end
    end)

    local VoiceLevel = ECM:AddSubmenu(0, "Suggérer un niveau de voix")
    local VoiceLevel1 = ECM:AddItem(VoiceLevel, "Chuchoté")
    ECM:OnActivate(VoiceLevel1, function()
        TriggerServerEvent('ContextMenu:Player:Notify', targetServerId, nil, targetPseudoPlayerPed.." vous suggère de ~y~chuchoté")
    end)
    local VoiceLevel2 = ECM:AddItem(VoiceLevel, "Parler")
    ECM:OnActivate(VoiceLevel2, function()
        TriggerServerEvent('ContextMenu:Player:Notify', targetServerId, nil, targetPseudoPlayerPed.." vous suggère de ~b~parler")
    end)
    local VoiceLevel3 = ECM:AddItem(VoiceLevel, "Crier")
    ECM:OnActivate(VoiceLevel3, function()
        TriggerServerEvent('ContextMenu:Player:Notify', targetServerId, nil, targetPseudoPlayerPed.." vous suggère de ~r~crier")
    end)

    local Report = ECM:AddSubmenu(0, "Report ("..targetServerId..")")
    local ReportReason1 = ECM:AddItem(Report, "HRP")
    local ReportReason2 = ECM:AddItem(Report, "Vocal HRP")
    local ReportReason3 = ECM:AddItem(Report, "Troll")
    local ReportReason4 = ECM:AddItem(Report, "Freekill")
    local ReportReason5 = ECM:AddItem(Report, "Chicken run")
    local ReportReason6 = ECM:AddItem(Report, "Free loot")
    local ReportReason7 = ECM:AddItem(Report, "Raison custom...")
    ECM:OnActivate(ReportReason1, function()
        ExecuteCommand("report ID Cible : "..targetServerId..", pseudo cible : "..targetPseudo.." | HRP")
    end)
    ECM:OnActivate(ReportReason2, function()
        ExecuteCommand("report ID Cible : "..targetServerId..", pseudo cible : "..targetPseudo.." | Vocal HRP")
    end)
    ECM:OnActivate(ReportReason3, function()
        ExecuteCommand("report ID Cible : "..targetServerId..", pseudo cible : "..targetPseudo.." | Troll")
    end)
    ECM:OnActivate(ReportReason4, function()
        ExecuteCommand("report ID Cible : "..targetServerId..", pseudo cible : "..targetPseudo.." | Freekill")
    end)
    ECM:OnActivate(ReportReason5, function()
        ExecuteCommand("report ID Cible : "..targetServerId..", pseudo cible : "..targetPseudo.." | Chicken run")
    end)
    ECM:OnActivate(ReportReason6, function()
        ExecuteCommand("report ID Cible : "..targetServerId..", pseudo cible : "..targetPseudo.." | Free loot")
    end)
    ECM:OnActivate(ReportReason7, function()
        Citizen.Wait(500)
        local CustomReason = exports["input"]:ShowSync('Raison du report sur le joueur '..targetPseudo..".", false, 100, "small_text")
        ExecuteCommand("reportc ID Cible : "..targetServerId..", pseudo cible : "..targetPseudo.." | "..CustomReason)
    end)

    local Debug = ECM:AddSubmenu(0, "Outils de debug")
    local DebugID = ECM:AddItem(Debug, "ID (temp) : "..targetServerId)
    local DebugPseudo = ECM:AddItem(Debug, targetPseudo)
    local DebugPED = ECM:AddItem(Debug, GetEntityArchetypeName(hitEntity))
    ECM:AddSeparator(Debug)
    local DebugTechnique = ECM:AddItem(Debug, "Fiche technique")
    ECM:OnActivate(DebugID, function()
        lib.setClipboard(targetServerId)
        Notification(targetServerId, "Copié dans le presse papier.", 3500)
    end)
    ECM:OnActivate(DebugPseudo, function()
        lib.setClipboard(targetPseudo)
        Notification(targetPseudo, "Copié dans le presse papier.", 3500)
    end)
    ECM:OnActivate(DebugPED, function()
        lib.setClipboard(GetEntityArchetypeName(hitEntity))
        Notification(GetEntityArchetypeName(hitEntity), "Copié dans le presse papier.", 3500)
    end)
    ECM:OnActivate(DebugTechnique, function()
        lib.setClipboard("Pseudo du joueur : "..targetPseudo..", ID du joueur (temp) : "..targetServerId..", PED du joueur : "..GetEntityArchetypeName(hitEntity))
        Notification("Pseudo du joueur : "..targetPseudo..", ID du joueur (temp) : "..targetServerId..", PED du joueur : "..GetEntityArchetypeName(hitEntity), "Copié dans le presse papier.", 3500)
    end)

    if ESX.PlayerData and ESX.PlayerData.group ~= 'user' then

        ECM:AddSeparator(0)

        local ped = hitEntity
        local playerAdmin = ECM:AddSubmenu(0, "(admin) Option")

        local playerAdminGizmo = ECM:AddItem(playerAdmin, "Revive")
        ECM:OnActivate(playerAdminGizmo, function()
            ExecuteCommand('revive '..' '..targetServerId)
        end)

        local playerAdminGizmo = ECM:AddItem(playerAdmin, "Heal")
        ECM:OnActivate(playerAdminGizmo, function()
            ExecuteCommand('heal '..' '..targetServerId)
        end)


local playerAdminArmourFull = ECM:AddItem(playerAdmin, "Gilet (full)")
ECM:OnActivate(playerAdminArmourFull, function()
    TriggerServerEvent("fb_context:setArmour", targetServerId, 100)
end)
        
local playerAdminArmourZero = ECM:AddItem(playerAdmin, "Gilet 0")
ECM:OnActivate(playerAdminArmourZero, function()
    TriggerServerEvent("fb_context:setArmour", targetServerId, 0)
end)

        local playerAdminArmour = ECM:AddItem(playerAdmin, "Gilet (valeur au choix)")
        ECM:OnActivate(playerAdminArmour, function()
            local armourLevel = exports["input"]:ShowSync('Chiffre entre 0 et 100 (0 = retrait du gilet et 100 gilet full)', false, 100, "small_text")
            ExecuteCommand('armour '..targetServerId.." "..armourLevel)
        end)

        local playerAdminBring = ECM:AddItem(playerAdmin, "Bring")
        ECM:OnActivate(playerAdminBring, function()
            ExecuteCommand('bring '..' '..targetServerId)
        end)

        local playerAdminGoto = ECM:AddItem(playerAdmin, "Goto")
        ECM:OnActivate(playerAdminGoto, function()
            ExecuteCommand('goto '..' '..targetServerId)
        end)

        local playerAdminKill = ECM:AddItem(playerAdmin, "Kill")
        ECM:OnActivate(playerAdminKill, function()
            ExecuteCommand('kill '..' '..targetServerId)
        end)


        local PlayerAdminMpStaff = ECM:AddItem(playerAdmin, "MP STAFF")
        ECM:OnActivate(PlayerAdminMpStaff, function()
            local MpStaff = exports["input"]:ShowSync('"Vient BDA" par exemple', false, 320., "small_text")
            if MpStaff and MpStaff ~= '' then
                Notification(nil, "Message correctement envoyé", 5000)
                TriggerServerEvent('ContextMenu:Player:Notify', targetServerId, "STAFF : "..targetPseudoPlayerPed, "MESSAGE REÇU : "..MpStaff)
            else
                Notification(nil, "Vous devez écrire quelque chose.", 3500)
            end
        end)

        local playerAdmintxAdmin = ECM:AddItem(playerAdmin, "Freeze")
        ECM:OnActivate(playerAdmintxAdmin, function()
            ExecuteCommand('freeze '..' '..targetServerId)
        end)

        local playerAdmintxAdmin = ECM:AddItem(playerAdmin, "Unfreeze")
        ECM:OnActivate(playerAdmintxAdmin, function()
            ExecuteCommand('unfreeze '..' '..targetServerId)
        end)

        local playerAdminKickPlayer = ECM:AddItem(playerAdmin, "Kick")
        ECM:OnActivate(playerAdminKickPlayer, function()
            Citizen.Wait(500)
            local KickRaison = exports["input"]:ShowSync('"HRP Vocale" par exemple', false, 320., "small_text")
            if KickRaison and KickRaison ~= '' then
                if Config.useFBUI then
                    exports['fb_ui']:displayRequest('Confirmation du kick', 'Êtes-vous sûr de vouloir kick le joueur '..targetPseudo..' pour la raison : "'..KickRaison..'" ?',
                    function()
                        ExecuteCommand("kicks "..targetServerId.." ".. KickRaison)
                        Notification(nil, "Kick avec la raison "..KickRaison.." correctement exécuté .", 5000)
                    end,
                    function()
                        Notification(nil, "Kick annulé.", 3500)
                    end)
                else
                    if KickRaison and KickRaison ~= '' then
                        Notification(nil, "Kick avec la raison "..KickRaison.." correctement exécuté .", 5000)
                        ExecuteCommand("kicks "..targetServerId.." ".. KickRaison)
                    else
                        Notification(nil, "Vous devez fournir une raison.", 3500)
                    end
                end
            else
                Notification(nil, "Vous devez fournir une raison.", 5000)
            end
        end)


        local playerAdmin = ECM:AddSubmenu(0, "(admin) Troll")
        local playerMe = ECM:AddItem(playerAdmin, "Faire un /me")
        ECM:OnActivate(playerMe, function()
            Citizen.Wait(500)
            local meArgs = exports["fb_ui"]:ShowInput('"mange son délicieux repas" par exemple', false, 100, "small_text")
            -- local meArgs = exports["fb_ui"]:ShowSync('"mange son délicieux repas" par exemple', false, 999, "text")
            if meArgs and meArgs ~= '' then
                TriggerServerEvent('ContextMenu:Player:Command', targetServerId, 'me ' .. meArgs)
            else
                Notification(nil, "Vous devez fournir un message.", 3500)
            end
        end)

        local playerEmote = ECM:AddItem(playerAdmin, "Faire un /e")
        ECM:OnActivate(playerEmote, function()
            Citizen.Wait(500)
            local emoteArgs = exports["input"]:ShowSync('"hump" par exemple', false, 100, "small_text")
            if emoteArgs and emoteArgs ~= '' then
                TriggerServerEvent('ContextMenu:Player:Command', targetServerId, 'e ' .. emoteArgs)
            else
                Notification(nil, "Vous devez écrire quelque chose.", 3500)
            end
        end)

        local playerEmote = ECM:AddItem(playerAdmin, "Annulé l'emote jouer")
        ECM:OnActivate(playerEmote, function()
            TriggerServerEvent('ContextMenu:Player:Command', targetServerId, "e c")
        end)

        local playerEmote = ECM:AddItem(playerAdmin, "Annulé la démarche jouer")
        ECM:OnActivate(playerEmote, function()
            TriggerServerEvent('ContextMenu:Player:Command', targetServerId, "w c")
        end)

        local playerEmote = ECM:AddItem(playerAdmin, "Faire une commande")
        ECM:OnActivate(playerEmote, function()
            Citizen.Wait(500)
            local commandArgs = exports["input"]:ShowSync('Commande à faire exécuter', false, 100, "small_text")
            TriggerServerEvent('ContextMenu:Player:Command', targetServerId, commandArgs)
        end)

        local playerExplosion = ECM:AddItem(playerAdmin, "Créer une explosion")
        ECM:OnActivate(playerExplosion, function()
            TriggerEvent('ContextMenu:Player:CreateExplosion', hitEntity, targetServerId)
        end)


        local playerAdminInfo = ECM:AddSubmenu(0, "(admin) Information")
        local playerAdminInfoIdentifiant = ECM:AddItem(playerAdminInfo, "Arrive...")
    end
end)

RegisterNetEvent('ContextMenu:Player:Command', function(command)
    ExecuteCommand(command)
end)

RegisterNetEvent('ContextMenu:Player:Notify', function(soustitre, msg)
    Notification(soustitre, msg, 5000)
end)

RegisterNetEvent('ContextMenu:Player:CreateExplosion', function(entity, serverId)
    local coords = GetEntityCoords(entity)
    AddExplosion(coords, 0, 10.0, true, false, 2.0)
end)