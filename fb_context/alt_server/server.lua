RegisterNetEvent('ContextMenu:Player:Notify', function(target, soustitre, msg)
    TriggerClientEvent('ContextMenu:Player:Notify', target, soustitre, msg)
end)

RegisterNetEvent('ContextMenu:Misc:CreatePed', function(modelHash, worldPosition, heading)
    CreatePed(nil, modelHash, worldPosition, heading, true)
end)

RegisterNetEvent('ContextMenu:Player:Command', function(target, command)
    local _src = source
    local xPlayer = ESX.GetPlayerFromId(_src)
    if xPlayer and xPlayer.group ~= 'user' then
        TriggerClientEvent('ContextMenu:Player:Command', target, command)
    end
end)

RegisterServerEvent('ContextMenu:Vehicle:Delete')
AddEventHandler('ContextMenu:Vehicle:Delete', function(netId)
    local vehicle = NetworkGetEntityFromNetworkId(netId)
    if DoesEntityExist(vehicle) then
        DeleteEntity(vehicle)
    end
end)

RegisterServerEvent('ContextMenu:Vehicle:Repair')
AddEventHandler('ContextMenu:Vehicle:Repair', function(netId)
    local vehicle = NetworkGetEntityFromNetworkId(netId)
    if DoesEntityExist(vehicle) then
        TriggerClientEvent('ContextMenu:Vehicle:Repair', NetworkGetEntityOwner(vehicle), netId)
    end
end)

RegisterServerEvent('ContextMenu:Vehicle:Wash')
AddEventHandler('ContextMenu:Vehicle:Wash', function(netId)
    local vehicle = NetworkGetEntityFromNetworkId(netId)
    if DoesEntityExist(vehicle) then
        SetVehicleDirtLevel(vehicle, 0.0)
    end
end)

RegisterServerEvent('ContextMenu:Vehicle:Salir')
AddEventHandler('ContextMenu:Vehicle:Salir', function(netId, Chiffre)
    local vehicle = NetworkGetEntityFromNetworkId(netId)
    if DoesEntityExist(vehicle) then
        SetVehicleDirtLevel(vehicle, 15.0)
    end
end)

RegisterServerEvent('ContextMenu:Vehicle:Freeze')
AddEventHandler('ContextMenu:Vehicle:Freeze', function(netId, freeze)
    local vehicle = NetworkGetEntityFromNetworkId(netId)
    if DoesEntityExist(vehicle) then
        FreezeEntityPosition(vehicle, freeze)
    end
end)

RegisterServerEvent('ContextMenu:Vehicle:Gizmo')
AddEventHandler('ContextMenu:Vehicle:Gizmo', function(netId, gizmo)
    local vehicle = NetworkGetEntityFromNetworkId(netId)
    if DoesEntityExist(vehicle) then
        local entityCoords = vector3(gizmo.position.x, gizmo.position.y, gizmo.position.z)
        local entityRotation = vector3(gizmo.rotation.x, gizmo.rotation.y, gizmo.rotation.z)
        SetEntityCoords(vehicle, entityCoords)
        SetEntityRotation(vehicle, entityRotation)
    end
end)

RegisterServerEvent('ContextMenu:Vehicle:Return')
AddEventHandler('ContextMenu:Vehicle:Return', function(netId)
    local vehicle = NetworkGetEntityFromNetworkId(netId)
    if DoesEntityExist(vehicle) then
        TriggerClientEvent('ContextMenu:Vehicle:Return', NetworkGetEntityOwner(vehicle), netId)
    end
end)

RegisterServerEvent('ContextMenu:Vehicle:TpAir500')
AddEventHandler('ContextMenu:Vehicle:TpAir500', function(netId)
    local vehicle = NetworkGetEntityFromNetworkId(netId)
    local c = GetEntityCoords(vehicle)
	SetEntityCoords(vehicle, c.x, c.y, 500.0)
end)
RegisterServerEvent('ContextMenu:Vehicle:TpAir1000')
AddEventHandler('ContextMenu:Vehicle:TpAir1000', function(netId)
    local vehicle = NetworkGetEntityFromNetworkId(netId)
    local c = GetEntityCoords(vehicle)
	SetEntityCoords(vehicle, c.x, c.y, 1000.0)
end)
RegisterServerEvent('ContextMenu:Vehicle:TpAir1500')
AddEventHandler('ContextMenu:Vehicle:TpAir1500', function(netId)
    local vehicle = NetworkGetEntityFromNetworkId(netId)
    local c = GetEntityCoords(vehicle)
	SetEntityCoords(vehicle, c.x, c.y, 1500.0)
end)

ESX.RegisterServerCallback('ContextMenu:Vehicle:GetInfosFromPlate', function(source, cb, plate)
    local data = {
        owner_name = 'Aucun propriétaire',
        owner_identifier = 'Aucun propriétaire'
    }
    if plate then
        local owner = MySQL.scalar.await('SELECT `owner` FROM `owned_vehicles` WHERE `plate` = ? LIMIT 1', {plate})
        if owner then
            data.owner_identifier = owner
        end

        local user = MySQL.single.await('SELECT `firstname`, `lastname` FROM `users` WHERE `identifier` = ? LIMIT 1', {data.owner_identifier})
        if user then
            data.owner_name = user.firstname .. ' ' .. user.lastname
        end
    end
    cb(data)
end)


RegisterServerEvent('ContextMenu:Vehicle:SetEntityCoords')
AddEventHandler('ContextMenu:Vehicle:SetEntityCoords', function(source, netId)
    local vehicle = NetworkGetEntityFromNetworkId(netId)
    local player = source
    local ped = GetPlayerPed(player)
    local GetPedPos = GetEntityCoords(ped)
    print(ped)
    print(GetPedPos)
    if DoesEntityExist(vehicle) then
        SetEntityCoords(vehicle, GetPedPos)
    end
end)

lib.addCommand('kicks', {
    help = 'Kick un joueur',
    params = {
        {
            name = 'target',
            type = 'playerId',
            help = 'ID',
        },
        {
            name = 'kickraison',
            type = 'longString',
            help = 'Raison du kick',
        },
    },
    restricted = 'group.admin'
}, function(source, args, raw)
    DropPlayer(args.target, args.kickraison)
end)

lib.addCommand('kick', {
    help = 'Kick un joueur',
    params = {
        {
            name = 'target',
            type = 'playerId',
            help = 'ID',
        },
        {
            name = 'pseudo',
            type = 'longString',
            help = 'Votre pseudo',
        },
        {
            name = 'kickraison',
            type = 'longString',
            help = 'Raison du kick',
        },
    },
    restricted = 'group.admin'
}, function(source, args, raw)
    DropPlayer(args.target, "STAFF : "..args.pseudo.." "..args.kickraison)
end)

lib.addCommand('mp', {
    help = 'Envoyez un message STAFF a un joueur',
    params = {
        {
            name = 'playerId',
            type = 'number',
            help = 'Player ID',
            optional = false,
        },
        {
            name = 'message',
            type = 'longString',
            help = 'Message',
            optional = false,
        },
    },
    restricted = 'group.admin'
}, function(source, args, raw)
    TriggerEvent('ContextMenu:Player:Notify', args.playerId, "STAFF : "..GetPlayerName(source), "MESSAGE REÇU : "..args.message)
end)

lib.addCommand('gotoveh', {
    help = 'TP un véhicule sur soit. Nécéssite une ID',
    params = {
        {
            name = 'netId',
            type = 'number',
            help = 'NetID',
            optional = false,
        },
    },
    restricted = 'group.admin'
}, function(source, args, raw)
    TriggerClientEvent("ConntextMenu:Vehicle:gotoveh", source, args.netId)
end)

lib.addCommand('tpveh', {
    help = 'TP un véhicule sur soit. Nécéssite une ID',
    params = {
        {
            name = 'netId',
            type = 'number',
            help = 'NetID',
            optional = false,
        },
    },
    restricted = 'group.admin'
}, function(source, args, raw)
    TriggerEvent("ContextMenu:Vehicle:SetEntityCoords", source, args.netId)
end)

lib.addCommand('searchitems', {
	help = 'Rechercher un item',
	params = {
		{ name = 'pattern', type = 'string', help = 'Pattern of name or label item' },
	},
	restricted = 'group.admin',
}, function(source, args)
	local ox_inventory = exports.ox_inventory
	local allitems = ox_inventory:Items()
	local table = {}
	local maxWeight = 0
	for name, item in pairs(allitems) do
		if name and item and (
			args.pattern:lower() == 'item' and 
			(not string.find(name:lower(), ('weapon_'):lower()) and 
			 not string.find(name:lower(), ('ammo-'):lower()) and 
			 not string.find(name:lower(), ('at_'):lower()))
			) or 
			string.find(name:lower(), args.pattern:lower()) or 
			string.find(item.label:lower(), args.pattern:lower()) 
		then
			table[#table+1] = {name, 500000}
			maxWeight = maxWeight + (item.weight * 500000)
		end
	end
	local stash = ox_inventory:CreateTemporaryStash({
		label = 'Item patter: ' .. args.pattern,
		slots = #table,
		maxWeight = maxWeight,
		items = table
	})
	TriggerClientEvent('ox_inventory:openInventory', source, 'stash', stash)
end)



lib.addCommand('trash', {
	help = 'Poubelle',
	params = {},
	restricted = 'group.admin',
}, function(source, args)
	local ox_inventory = exports.ox_inventory
	local stash = ox_inventory:CreateTemporaryStash({
		label = 'Poubelle',
		slots = 1000000,
		maxWeight = 1000000 * 1000000,
		items = {}
	})
	TriggerClientEvent('ox_inventory:openInventory', source, 'stash', stash)
end)

local carrying = {}
local carried = {}

RegisterServerEvent("carryPeople:sync")
AddEventHandler("carryPeople:sync", function(targetSrc)
	local source = source
	local sourcePed = GetPlayerPed(source)
   	local sourceCoords = GetEntityCoords(sourcePed)
	local targetPed = GetPlayerPed(targetSrc)
    local targetCoords = GetEntityCoords(targetPed)
	if #(sourceCoords - targetCoords) <= 3.0 then 
		TriggerClientEvent("carryPeople:syncTarget", targetSrc, source)
		carrying[source] = targetSrc
		carried[targetSrc] = source
	end
end)

RegisterServerEvent("carryPeople:stop")
AddEventHandler("carryPeople:stop", function(targetSrc)
	local source = source

	if carrying[source] then
		TriggerClientEvent("carryPeople:cl_stop", targetSrc)
		carrying[source] = nil
		carried[targetSrc] = nil
	elseif carried[source] then
		TriggerClientEvent("carryPeople:cl_stop", carried[source])
		carrying[carried[source]] = nil
		carried[source] = nil
	end
end)

AddEventHandler('playerDropped', function(reason)
	local source = source
	
	if carrying[source] then
		TriggerClientEvent("carryPeople:cl_stop", carrying[source])
		carried[carrying[source]] = nil
		carrying[source] = nil
	end

	if carried[source] then
		TriggerClientEvent("carryPeople:cl_stop", carried[source])
		carrying[carried[source]] = nil
		carried[source] = nil
	end
end)