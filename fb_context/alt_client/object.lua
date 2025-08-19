local ECM = exports["fb_context"]

ECM:Register(function(screenPosition, hitSomething, worldPosition, hitEntity, normalDirection)
	if (not DoesEntityExist(hitEntity) or not IsEntityAnObject(hitEntity)) then
        return
    end

    local object = hitEntity

    local propsDebug = ECM:AddSubmenu(0, "Outils de debug")
    local propsDebugHash = ECM:AddItem(propsDebug, GetEntityArchetypeName(object))
    local propsDebugGetPos = ECM:AddItem(propsDebug, GetVector3(object))
    ECM:OnActivate(propsDebugGetPos, function()
        lib.setClipboard(""..GetVector3(object))
        Notification(""..GetVector3(object), "Copier dans le presse papier.", 3500)
    end)
    ECM:OnActivate(propsDebugHash, function()
        lib.setClipboard(GetEntityArchetypeName(object))
        Notification(GetEntityArchetypeName(object), "Copier dans le presse papier.", 3500)
    end)
end)