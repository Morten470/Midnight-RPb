XVehicleLockStatus = {
    None = 0,
    Unlocked = 1,
    Locked = 2,
    LockedForPlayer = 3,
    StickPlayerInside = 4,
    CanBeBrokenInto = 7,
    CanBeBrokenIntoPersist = 8,
    CannotBeTriedToEnter = 10,
}


-- ================= Anti Seat Shuffle (global) =================
-- Empêche le jeu de te rebasculer tout seul sur conducteur.
-- Zéro animation, zéro stutter, et ça s’applique partout.

local antiShuffleEnabled = true

-- Récupère le siège actuel du ped dans le véhicule
local function GetPedSeatIndex(ped, veh)
    if not DoesEntityExist(veh) then return -2 end
    local seats = GetVehicleModelNumberOfSeats(GetEntityModel(veh))
    for i = -1, (seats - 2) do
        if GetPedInVehicleSeat(veh, i) == ped then
            return i
        end
    end
    return -2
end

-- Boucle anti-shuffle
CreateThread(function()
    while true do
        local ped = PlayerPedId()

        if IsPedInAnyVehicle(ped, false) and antiShuffleEnabled then
            local veh = GetVehiclePedIsIn(ped, false)

            -- Flag 184 : empêche le seat shuffle automatique
            -- (on le remet à true souvent, certains scripts le reset)
            SetPedConfigFlag(ped, 184, true)

            -- Tâche 165 = shuffle (mouvement vers siège conducteur)
            if GetIsTaskActive(ped, 165) then
                -- on annule immédiatement l'anim, et on recolle le ped à SON siège
                local seat = GetPedSeatIndex(ped, veh)
                ClearPedTasksImmediately(ped)
                if seat ~= -2 then
                    SetPedIntoVehicle(ped, veh, seat)
                end
            end

            Wait(50) -- assez réactif sans spam CPU
        else
            Wait(300)
        end
    end
end)

-- (Optionnel) API simple pour activer/désactiver dynamiquement l’anti-shuffle depuis un autre script
exports('EnableAntiShuffle', function(state)
    antiShuffleEnabled = not not state
    local ped = PlayerPedId()
    if antiShuffleEnabled then
        SetPedConfigFlag(ped, 184, true)
    else
        SetPedConfigFlag(ped, 184, false)
    end
end)

-- (Optionnel) Commandes pour test rapide côté client
RegisterCommand('antishuffle_on', function()
    antiShuffleEnabled = true
    SetPedConfigFlag(PlayerPedId(), 184, true)
    print('[AntiShuffle] ON')
end, false)

RegisterCommand('antishuffle_off', function()
    antiShuffleEnabled = false
    SetPedConfigFlag(PlayerPedId(), 184, false)
    print('[AntiShuffle] OFF')
end, false)
-- ==============================================================


local ECM = exports["fb_context"]

ECM:Register(function(screenPosition, hitSomething, worldPosition, hitEntity, normalDirection)
	if (not DoesEntityExist(hitEntity) or not IsEntityAVehicle(hitEntity)) then
		return
	end


	local vehicle = hitEntity
	local coords = GetEntityCoords

	if not IsPedInAnyVehicle(GetPlayerPed(-1)) then
		if (GetNumberOfVehicleDoors(vehicle) > 2) then
			if GetVehicleDoorLockStatus(vehicle) ~= 2 then
				local vehicleTrunk1 = ECM:AddItem(0, "Ouvrir le coffre")
				ECM:OnActivate(vehicleTrunk1, function()
					if (#(coords(hitEntity) - coords(cache.ped)) <= 4.0) then
						if GetVehicleDoorLockStatus(vehicle) ~= 2 then
							ExecuteCommand("open_secondary_inventory")
							Notification(nil, "Coffre ouvert", 3500)
						else
							Notification("Erreur", "Véhicule fermer...", 3500)
						end
					else
						Notification("Erreur", "Trop loins...", 3500)
					end
				end)
			end
		else
			if (GetNumberOfVehicleDoors(vehicle) > 2) then
				local vehicleTrunk2 = ECM:AddItem(0, "Coffre verrouillé")
				ECM:OnActivate(vehicleTrunk2, function()
					if (#(coords(hitEntity) - coords(cache.ped)) <= 5.0) then
						if GetVehicleDoorLockStatus(vehicle) ~= 2 then
							ExecuteCommand("open_secondary_inventory")
							Notification(nil, "Coffre ouvert", 3500)
						else
							Notification("Erreur", "Véhicule fermer...", 3500)
						end
					else
						Notification("Erreur", "Trop loins...", 3500)
					end
				end)
			end
		end
	else
		if GetVehicleDoorLockStatus(vehicle) ~= 2 then
			local vehicleGlovebox1 = ECM:AddItem(0, "Ouvrir la boîte à gants")
			ECM:OnActivate(vehicleGlovebox1, function()
				if GetVehicleDoorLockStatus(vehicle) ~= 2 then
					ExecuteCommand("open_secondary_inventory")
					Notification(nil, "Boîte à gants ouverte", 3500)
				else
					Notification("Erreur", "Véhicule fermer...", 3500)
				end
			end)
		else
			local vehicleGlovebox2 = ECM:AddItem(0, "Boîte à gants fermer")
			ECM:OnActivate(vehicleGlovebox2, function()
				if GetVehicleDoorLockStatus(vehicle) ~= 2 then
					ExecuteCommand("open_secondary_inventory")
					Notification(nil, "Boîte à gants ouverte", 3500)
				else
					Notification("Erreur", "Véhicule fermer...", 3500)
				end
			end)
		end
	end
	
	-- =============== Seat Switch Simple =================

-- Helper pour changer de siège
local function SwitchSeat(veh, seat)
    local ped = PlayerPedId()
    if not veh or not DoesEntityExist(veh) then return end

    -- Vérifie si le siège est dispo
    local current = GetPedInVehicleSeat(veh, seat)
    if current ~= 0 and current ~= ped then
        return ESX.ShowNotification("~r~Ce siège est occupé.")
    end

    -- Déplace directement le joueur
    ClearPedTasksImmediately(ped)
    SetPedIntoVehicle(ped, veh, seat)

    -- Feedback simple
    local label =
        (seat == -1 and "Conducteur") or
        (seat == 0 and "Passager avant") or
        (seat == 1 and "Arrière gauche") or
        (seat == 2 and "Arrière droite") or
        tostring(seat)

    ESX.ShowNotification("~g~Vous êtes maintenant : ~w~"..label)
end

-- Exemple d’utilisation dans ton menu ECM
local seatMenu = ECM:AddSubmenu(0, "Changer de siège")

ECM:AddItem(seatMenu, "Conducteur", function() SwitchSeat(GetVehiclePedIsIn(PlayerPedId(), false), -1) end)
ECM:AddItem(seatMenu, "Passager avant", function() SwitchSeat(GetVehiclePedIsIn(PlayerPedId(), false), 0) end)
ECM:AddItem(seatMenu, "Arrière gauche", function() SwitchSeat(GetVehiclePedIsIn(PlayerPedId(), false), 1) end)
ECM:AddItem(seatMenu, "Arrière droite", function() SwitchSeat(GetVehiclePedIsIn(PlayerPedId(), false), 2) end)



		if not IsPedInAnyVehicle(GetPlayerPed(-1)) then
			local VehTraction = ECM:AddPageSubmenu(0, "Corde de traction")
		end

		if (GetNumberOfVehicleDoors(vehicle) > 2) then
			local distance = #(GetVector3(PlayerPedId()) - hitEntity)
			local submenuDoor, submenuDoorItem = ECM:AddSubmenu(0, "Gestion des portières")
			for i = 1, GetNumberOfVehicleDoors(vehicle), 1 do
				local itemDoor = ECM:AddItem(submenuDoor, "Porte " .. i)
				ECM:OnActivate(itemDoor, function()
					local door = i - 1
					if GetVehicleDoorLockStatus(vehicle) ~= 2 then
						if (GetVehicleDoorAngleRatio(vehicle, door) < 0.1) then
							SetVehicleDoorOpen(vehicle, door, false, false)
						else
							SetVehicleDoorShut(vehicle, door, false)
						end
					else
						Notification("Erreur", "Véhicule fermer...", 3500)
					end
				end)
			end
	    end
		
		local vehicleDebugHash = ECM:AddItem(0, "Mettre de la musique")
		ECM:OnActivate(vehicleDebugHash, function()
			if GetVehicleDoorLockStatus(vehicle) ~= 2 then
			    ExecuteCommand("pmms")
			else
				Notification("Erreur", "Véhicule fermer...", 3500)
			end
		end)

		local vehID = ECM:AddItem(0, "Vehicle ID : "..NetworkGetNetworkIdFromEntity(hitEntity))
		ECM:OnActivate(vehID, function()
			lib.setClipboard(NetworkGetNetworkIdFromEntity(hitEntity))
			Notification(NetworkGetNetworkIdFromEntity(hitEntity), "Copié dans le presse papier", 3500)
		end)

		if not IsPedInAnyVehicle(GetPlayerPed(-1)) then
			local vehicleDebugHash = ECM:AddItem(0, "Entrer dans le coffre")
			ECM:OnActivate(vehicleDebugHash, function()
				if GetVehicleDoorLockStatus(vehicle) ~= 2 then
					Notification(nil, "Option désactivée", 3500)
				else
					Notification("Erreur", "Véhicule fermer...", 3500)
				end
			end)
		end

		local vehicleDebug = ECM:AddSubmenu(0, "Outils de debug")
		local vehicleDebugHash = ECM:AddItem(vehicleDebug, GetEntityArchetypeName(vehicle))
		local vehicleDebugGetPos = ECM:AddItem(vehicleDebug, GetVector3(vehicle))
		local vehicleId = ECM:AddItem(vehicleDebug, GetEntityModel(vehicle))
		ECM:OnActivate(vehicleDebugGetPos, function()
			lib.setClipboard(GetVector3(vehicle))
			Notification(nil, "Copié dans le presse papier", 3500)
		end)
		ECM:OnActivate(vehicleDebugHash, function()
			lib.setClipboard(GetEntityArchetypeName(vehicle))
			Notification(GetEntityArchetypeName(vehicle), "Copié dans le presse papier", 3500)
		end)
		ECM:OnActivate(vehicleId, function()
			lib.setClipboard(GetEntityModel(vehicle))
			Notification(GetEntityModel(vehicle), "Copié dans le presse papier", 3500)
		end)

		if ESX.PlayerData and ESX.PlayerData.job.name == 'police' then
			ECM:AddSeparator(0)
	
			ESX.TriggerServerCallback('ContextMenu:Vehicle:GetInfosFromPlate', function(data)
				vehicleInfos = data
			end, GetVehicleNumberPlateText(vehicle))
	
			repeat Wait(0) until vehicleInfos ~= nil
	
			if (#(coords(hitEntity) - coords(cache.ped)) <= 5.0) then
				local SASPvehicleinfo = ECM:AddSubmenu(0, "(SASP) Information")
				local SASPvehicleinfoPlate = ECM:AddItem(SASPvehicleinfo, "Plaque : "..GetVehicleNumberPlateText(vehicle))
				ECM:OnActivate(SASPvehicleinfoPlate, function()
					lib.setClipboard(GetVehicleNumberPlateText(vehicle))
					Notification(GetVehicleNumberPlateText(vehicle), "Copié dans le presse papier", 3500)
				end)
				local SASPvehicleinfoProprio = ECM:AddItem(SASPvehicleinfo, "Propriétaire : "..vehicleInfos.owner_name)
				ECM:OnActivate(SASPvehicleinfoProprio, function()
					lib.setClipboard(vehicleInfos.owner_name)
					Notification(vehicleInfos.owner_name, "Copié dans le presse papier", 3500)
				end)
			end
			
		local SASPvehicleOption = ECM:AddSubmenu(0, "(SASP) Options")
		local SASPvehicleOptionBackup1 = ECM:AddItem(SASPvehicleOption, "Demande de renfort (niveau 1)")
		local SASPvehicleOptionBackup2 = ECM:AddItem(SASPvehicleOption, "Demande de renfort (niveau 2)")
		local SASPvehicleOptionBackup3 = ECM:AddItem(SASPvehicleOption, "Demande de renfort (niveau 3)")
		ECM:OnActivate(SASPvehicleOptionBackup1, function()
			local coords = GetEntityCoords
			if (#(coords(hitEntity) - coords(cache.ped)) <= 5.0) then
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
			else
				Notification("Erreur", "Trop loin...", 3500)
			end
		end)
		ECM:OnActivate(SASPvehicleOptionBackup2, function()
			local coords = GetEntityCoords
			if (#(coords(hitEntity) - coords(cache.ped)) <= 5.0) then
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
			else
				Notification("Erreur", "Trop loin...", 3500)
			end
		end)
		ECM:OnActivate(SASPvehicleOptionBackup3, function()
			local coords = GetEntityCoords
			if (#(coords(hitEntity) - coords(cache.ped)) <= 5.0) then
				if Config.useFBUI then
                    exports['fb_ui']:displayRequest('Confirmation de la demande de renfort', 'Êtes-vous sûr de vouloir faire une demande de renfort de niveau 3 ?',
                    function()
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
                    end,
                    function()
                        Notification(nil, "Demande de renfort (niveau 3) annulé.", 3500)
                    end)
            else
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
            end
			else
				Notification("Erreur", "Trop loin...", 3500)
			end
		end)
	end

	if ESX.PlayerData and ESX.PlayerData.group ~= 'user' then

		ECM:AddSeparator(0)

		local vehicle = hitEntity
		local vehicleAdmin = ECM:AddSubmenu(0, "(admin) Options")
		
		local vehicleAdminSuppr = ECM:AddItem(vehicleAdmin, "Supprimé")
		ECM:OnActivate(vehicleAdminSuppr, function()
			Notification("STAFF", "Véhicule supprimé avec succès.", 3500)
			local netId = NetworkGetNetworkIdFromEntity(vehicle)
			if not netId then
				DeleteEntity(vehicle)
			else
				TriggerServerEvent('ContextMenu:Vehicle:Delete', netId)
			end
		end)
		
		local vehicleAdminRepair = ECM:AddItem(vehicleAdmin, "Réparé")
		ECM:OnActivate(vehicleAdminRepair, function()
			Notification("STAFF", "Véhicule réparé avec succès.", 3500)
			local netId = NetworkGetNetworkIdFromEntity(vehicle)
			if not netId then
				SetVehicleFixed(vehicle)
				SetEntityHeading(vehicle, GetEntityHeading(vehicle))
			else
				TriggerServerEvent('ContextMenu:Vehicle:Repair', netId)
			end
		end)
		
		local vehicleAdminClear = ECM:AddItem(vehicleAdmin, "Nettoyer")
		ECM:OnActivate(vehicleAdminClear, function()
			Notification("STAFF", "Véhicule nettoyé avec succès.", 3500)
			local netId = NetworkGetNetworkIdFromEntity(vehicle)
			if not netId then
				SetVehicleDirtLevel(vehicle, 0.0)
			else
				TriggerServerEvent('ContextMenu:Vehicle:Wash', netId)
			end
		end)

		local vehicleAdminClear = ECM:AddItem(vehicleAdmin, "Salir")
		ECM:OnActivate(vehicleAdminClear, function()
			local netId = NetworkGetNetworkIdFromEntity(vehicle)
			if not netId then
				SetVehicleDirtLevel(vehicle, 15.0)
			else
				TriggerServerEvent('ContextMenu:Vehicle:Salir', netId)
			end
			Notification("STAFF", "Véhicule salie avec succès.", 3500)
		end)
		
		local vehicleAdminFreeze = ECM:AddItem(vehicleAdmin, "Freeze véhicule")
		ECM:OnActivate(vehicleAdminFreeze, function()
			Notification("STAFF", "Véhicule freeze avec succès.", 3500)
			local netId = NetworkGetNetworkIdFromEntity(vehicle)
			if not netId then
				FreezeEntityPosition(vehicle, true)
			else
				TriggerServerEvent('ContextMenu:Vehicle:Freeze', netId, true)
			end
		end)
		
		local vehicleAdminUnfreeze = ECM:AddItem(vehicleAdmin, "Unfreeze véhicule")
		ECM:OnActivate(vehicleAdminUnfreeze, function()
			Notification("STAFF", "Véhicule unfreeze avec succès.", 3500)
			local netId = NetworkGetNetworkIdFromEntity(vehicle)
			if not netId then
				FreezeEntityPosition(vehicle, false)
			else
				TriggerServerEvent('ContextMenu:Vehicle:Freeze', netId, false)
			end
		end)
		
		local vehicleAdminTp = ECM:AddItem(vehicleAdmin, "TP le véhicule sur sois")
		ECM:OnActivate(vehicleAdminTp, function()
			local netId = NetworkGetNetworkIdFromEntity(vehicle)
			ExecuteCommand("tpveh "..netId)
		end)


		local vehicleAdminReturn = ECM:AddItem(vehicleAdmin, "Retourner")
		ECM:OnActivate(vehicleAdminReturn, function()
			Notification("STAFF", "Véhicule retourné avec succès.", 3500)
			local netId = NetworkGetNetworkIdFromEntity(vehicle)
			if not netId then
				SetEntityHeading(vehicle, GetEntityHeading(vehicle))
			else
				TriggerServerEvent('ContextMenu:Vehicle:Return', netId)
			end
		end)

		local vehicleAdminReturn = ECM:AddItem(vehicleAdmin, "Give les clés")
		ECM:OnActivate(vehicleAdminReturn, function()
			Notification("STAFF", "Clés du véhicule correctement reçu.", 3500)
			local plate = GetVehicleNumberPlateText(vehicle)
            TriggerServerEvent('carkeys:server:givecarkey', plate, vehicle)
		end)


		if not IsPedInAnyVehicle(GetPlayerPed(-1)) then
			local vehicleAdminEnterForce = ECM:AddSubmenu(vehicleAdmin, "Entrer dans le véhicule de force")
			local vehicleAdminEnterForce1 = ECM:AddItem(vehicleAdminEnterForce, "Place 1")
			local vehicleAdminEnterForce2 = ECM:AddItem(vehicleAdminEnterForce, "Place 2")
			local vehicleAdminEnterForce3 = ECM:AddItem(vehicleAdminEnterForce, "Place 3")
			local vehicleAdminEnterForce4 = ECM:AddItem(vehicleAdminEnterForce, "Place 4")
			ECM:OnActivate(vehicleAdminEnterForce1, function()
				if not IsPedInAnyVehicle(GetPlayerPed(-1)) then
					SetPedIntoVehicle(GetPlayerPed(-1), vehicle, -1)
					Notification("STAFF", "Vous êtes entrer de force dans le véhicule.", 3500)
				else
					Notification("Erreur", "Action impossible...", 3500)
				end
			end)
			ECM:OnActivate(vehicleAdminEnterForce2, function()
				if not IsPedInAnyVehicle(GetPlayerPed(-1)) then
					SetPedIntoVehicle(GetPlayerPed(-1), vehicle, 0)
					Notification("STAFF", "Vous êtes entrer de force dans le véhicule.", 3500)
				else
					Notification("Erreur", "Action impossible...", 3500)
				end
			end)
			ECM:OnActivate(vehicleAdminEnterForce3, function()
				if not IsPedInAnyVehicle(GetPlayerPed(-1)) then
					SetPedIntoVehicle(GetPlayerPed(-1), vehicle, 1)
					Notification("Erreur", "Action impossible...", 3500)
					Notification("STAFF", "Vous êtes entrer de force dans le véhicule.", 3500)
				else
					Notification("Erreur", "Action impossible...", 3500)
				end
			end)
			ECM:OnActivate(vehicleAdminEnterForce4, function()
				if not IsPedInAnyVehicle(GetPlayerPed(-1)) then
					SetPedIntoVehicle(GetPlayerPed(-1), vehicle, 2)
					Notification("STAFF", "Vous êtes entrer de force dans le véhicule.", 3500)
				else
					Notification("Erreur", "Action impossible...", 3500)
				end
			end)
	    end

		

		local vehicleInfos = nil

		ESX.TriggerServerCallback('ContextMenu:Vehicle:GetInfosFromPlate', function(data)
			vehicleInfos = data
		end, GetVehicleNumberPlateText(vehicle))

		repeat Wait(0) until vehicleInfos ~= nil

		local vehicleAdminInfo = ECM:AddSubmenu(0, "(admin) Information")
		local vehicleAdminInfoPlate = ECM:AddItem(vehicleAdminInfo, "Plaque : "..GetVehicleNumberPlateText(vehicle))
		ECM:OnActivate(vehicleAdminInfoPlate, function()
			lib.setClipboard(GetVehicleNumberPlateText(vehicle))
			Notification(GetVehicleNumberPlateText(vehicle), "Copié dans le presse papier", 3500)
		end)

		local vehicleAdminInfoProprio = ECM:AddItem(vehicleAdminInfo, "Propriétaire : "..vehicleInfos.owner_name)
		ECM:OnActivate(vehicleAdminInfoProprio, function()
			lib.setClipboard(vehicleInfos.owner_name)
			Notification(vehicleInfos.owner_name, "Copié dans le presse papier", 3500)
		end)

		local vehicleAdminInfoProprioIdentifier = ECM:AddItem(vehicleAdminInfo, "Identifiant du propriétaire (cliquer)")
		ECM:OnActivate(vehicleAdminInfoProprioIdentifier, function()
			lib.setClipboard(vehicleInfos.owner_identifier)
			Notification(vehicleInfos.owner_identifier, "Copié dans le presse papier", 3500)
		end)

		local vehicleAdminInfoLockStatus = ECM:AddItem(vehicleAdminInfo, "Véhicule "..GetVehicleLockStatus(vehicle))
		ECM:OnActivate(vehicleAdminInfoLockStatus, function()
			exports["gflp10-carkeys"]:ToggleVehicleLock(vehicle)
			Notification(nil, "Vous avez "..GetVehicleLockStatus(vehicle).." le véhicule de force", 3500)
		end)

local vehicleAdminInfoEngineStatus = ECM:AddItem(vehicleAdminInfo, "Moteur "..GetVehicleMotorStatus(vehicle))
ECM:OnActivate(vehicleAdminInfoEngineStatus, function()
    local engineRunning = GetIsVehicleEngineRunning(vehicle)
    SetVehicleEngineOn(vehicle, not engineRunning, true, true)
    SetVehicleUndriveable(vehicle, false)
    ESX.ShowNotification("Vous avez "..(engineRunning and "~r~éteint" or "~g~allumé").." le moteur")
end)
	end
end)

RegisterNetEvent('ContextMenu:Vehicle:Repair', function(netId)
	local vehicle = NetworkGetEntityFromNetworkId(netId)
	if DoesEntityExist(vehicle) then
		SetVehicleFixed(vehicle)
		SetEntityHeading(vehicle, GetEntityHeading(vehicle))
	end
end)

RegisterNetEvent('ContextMenu:Vehicle:Return', function(netId)
	local vehicle = NetworkGetEntityFromNetworkId(netId)
	if DoesEntityExist(vehicle) then
		SetEntityHeading(vehicle, GetEntityHeading(vehicle))
	end
end)


RegisterNetEvent('ContextMenu:dropBmx', function()
	local entityBmx = "bmx"
	local coords = GetEntityCoords(PlayerPedId())
	local heading = GetEntityHeading(PlayerPedId())
	if not IsPedInAnyVehicle(GetPlayerPed(-1)) then
		CreateVehicle(entityBmx, coords, heading, true, false)
		SetPedIntoVehicle(GetPlayerPed(-1), vehicle, -1)
	else
		Notification("Erreur", "Action impossible...", 3500)
	end
end)

RegisterNetEvent('ContextMenu:dropBimx', function()
	local entityBmx = "bimx"
	local coords = GetEntityCoords(PlayerPedId())
	local heading = GetEntityHeading(PlayerPedId())
	if not IsPedInAnyVehicle(GetPlayerPed(-1)) then
		CreateVehicle(entityBmx, coords, heading, true, false)
		SetPedIntoVehicle(GetPlayerPed(-1), vehicle, -1)
	else
		Notification("Erreur", "Action impossible...", 3500)
	end
end)


RegisterNetEvent("ConntextMenu:Vehicle:gotoveh", function(ped, veh)
	if not IsPedInAnyVehicle(ped) then
		SetPedIntoVehicle(ped, veh, -1)
		Notification("STAFF", "Vous êtes entrer de force dans le véhicule.", 3500)
	else
		Notification("Erreur", "Action impossible...", 3500)
	end
end)