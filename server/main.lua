---@param src number
---@param xPlayer table
AddEventHandler('esx:playerLoaded', function(src, xPlayer)
	local status = MySQL.scalar.await('SELECT `status` FROM `users` WHERE `identifier` = ? LIMIT 1', { xPlayer.getIdentifier() })

	status = status and json.decode(status) or {}
	xPlayer.set('status', status)

	TriggerClientEvent('esx_status:load', xPlayer.source, status)
end)

---@param src number
---@param reason string
AddEventHandler('esx:playerDropped', function(src, reason)
	local xPlayer = ESX.GetPlayerFromId(src)
	if not xPlayer then
		return
	end

	local status = xPlayer.get('status') or {}
	MySQL.update('UPDATE users SET status = ? WHERE identifier = ?', { json.encode(status), xPlayer.getIdentifier() })
end)

---@param src number
---@param statusName string
---@param cb function|table
AddEventHandler('esx_status:getStatus', function(src, statusName, cb)
	local xPlayer = ESX.GetPlayerFromId(src)
	if not xPlayer then
		return
	end

	local status = xPlayer.get('status') or {}
	for i = 1, #status do
		if status[i].name == statusName then
			return cb(status[i])
		end
	end
end)

---@param status table
RegisterNetEvent('esx_status:update', function(status)
	local xPlayer = ESX.GetPlayerFromId(source)
	if not xPlayer then
		return
	end

	xPlayer.set('status', status)
end)

exports("GetStatus", function(id)
    return ESX.Players[id] or {}
end)

-- =====================================================
-- EVENTOS PARA PEE (ORINA)
-- =====================================================

-- Incrementar pee al beber agua (AUTOMÁTICO O ESPECÍFICO)
RegisterNetEvent('esx_status:pee:drink', function(itemName)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return end
    
    local increaseAmount = Config.Pee.autoDrinkIncrease  -- Valor por defecto
    
    -- Si el item está en la lista específica, usar ese valor
    if Config.Pee.drinkIncrease[itemName] then
        increaseAmount = Config.Pee.drinkIncrease[itemName]
    end
    
    TriggerClientEvent('esx_status:add', xPlayer.source, 'pee', increaseAmount)
end)

-- =====================================================
-- EVENTOS PARA DEFECATE (DEFECAR)
-- =====================================================

-- Incrementar defecate al comer (AUTOMÁTICO O ESPECÍFICO)
RegisterNetEvent('esx_status:defecate:eat', function(itemName)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return end
    
    local increaseAmount = Config.Defecate.autoEatIncrease  -- Valor por defecto
    
    -- Si el item está en la lista específica, usar ese valor
    if Config.Defecate.eatIncrease[itemName] then
        increaseAmount = Config.Defecate.eatIncrease[itemName]
    end
    
    TriggerClientEvent('esx_status:add', xPlayer.source, 'defecate', increaseAmount)
end)

-- =====================================================
-- EVENTOS PARA STRESS (ESTRÉS)
-- =====================================================

-- Incrementar stress al disparar
RegisterNetEvent('esx_status:stress:shoot', function()
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return end
    
    if Config.Stress.shootIncrease then
        TriggerClientEvent('esx_status:add', xPlayer.source, 'stress', Config.Stress.shootIncrease)
    end
end)

-- Reducir stress al consumir item relajante (AUTOMÁTICO O ESPECÍFICO)
RegisterNetEvent('esx_status:stress:relax', function(itemName)
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return end
    
    local decreaseAmount = Config.Stress.autoRelaxIncrease  -- Valor por defecto
    
    -- Si el item está en la lista específica, usar ese valor
    if Config.Stress.relaxItems[itemName] then
        decreaseAmount = Config.Stress.relaxItems[itemName]
    end
    
    TriggerClientEvent('esx_status:remove', xPlayer.source, 'stress', decreaseAmount)
end)

-- =====================================================
-- COMANDOS ADMIN - CONTROL DE STATS
-- =====================================================

-- Comando: /setstatus [id] [status] [valor]
ESX.RegisterCommand('setstatus', 'admin', function(xPlayer, args, showError)
    local targetId = tonumber(args.id)
    local statusName = args.status
    local value = tonumber(args.value)
    
    if not targetId or not statusName or not value then
        xPlayer.showNotification('Uso: /setstatus [id] [status] [valor]', 'error')
        return
    end
    
    local xTarget = ESX.GetPlayerFromId(targetId)
    
    if not xTarget then
        xPlayer.showNotification('Jugador no encontrado', 'error')
        return
    end
    
    -- Asegurar que el valor esté en rango
    if value < 0 then value = 0 end
    if value > Config.StatusMax then value = Config.StatusMax end
    
    TriggerClientEvent('esx_status:set', xTarget.source, statusName, value)
    xPlayer.showNotification('Status ' .. statusName .. ' del jugador ' .. xTarget.getName() .. ' establecido a ' .. value, 'success')
    xTarget.showNotification('Tu ' .. statusName .. ' ha sido modificado por un administrador', 'info')
    
end, true, {help = 'Establecer status de un jugador', validate = true, arguments = {
    {name = 'id', help = 'ID del jugador', type = 'number'},
    {name = 'status', help = 'Nombre del status (hunger, thirst, pee, defecate, stress)', type = 'string'},
    {name = 'value', help = 'Valor (0-1000000)', type = 'number'}
}})

-- Comando: /addstatus [id] [status] [valor]
ESX.RegisterCommand('addstatus', 'admin', function(xPlayer, args, showError)
    local targetId = tonumber(args.id)
    local statusName = args.status
    local value = tonumber(args.value)
    
    if not targetId or not statusName or not value then
        xPlayer.showNotification('Uso: /addstatus [id] [status] [valor]', 'error')
        return
    end
    
    local xTarget = ESX.GetPlayerFromId(targetId)
    
    if not xTarget then
        xPlayer.showNotification('Jugador no encontrado', 'error')
        return
    end
    
    TriggerClientEvent('esx_status:add', xTarget.source, statusName, value)
    xPlayer.showNotification('Añadido ' .. value .. ' de ' .. statusName .. ' al jugador ' .. xTarget.getName(), 'success')
    
end, true, {help = 'Añadir status a un jugador', validate = true, arguments = {
    {name = 'id', help = 'ID del jugador', type = 'number'},
    {name = 'status', help = 'Nombre del status', type = 'string'},
    {name = 'value', help = 'Valor a añadir', type = 'number'}
}})

-- Comando: /removestatus [id] [status] [valor]
ESX.RegisterCommand('removestatus', 'admin', function(xPlayer, args, showError)
    local targetId = tonumber(args.id)
    local statusName = args.status
    local value = tonumber(args.value)
    
    if not targetId or not statusName or not value then
        xPlayer.showNotification('Uso: /removestatus [id] [status] [valor]', 'error')
        return
    end
    
    local xTarget = ESX.GetPlayerFromId(targetId)
    
    if not xTarget then
        xPlayer.showNotification('Jugador no encontrado', 'error')
        return
    end
    
    TriggerClientEvent('esx_status:remove', xTarget.source, statusName, value)
    xPlayer.showNotification('Removido ' .. value .. ' de ' .. statusName .. ' del jugador ' .. xTarget.getName(), 'success')
    
end, true, {help = 'Remover status de un jugador', validate = true, arguments = {
    {name = 'id', help = 'ID del jugador', type = 'number'},
    {name = 'status', help = 'Nombre del status', type = 'string'},
    {name = 'value', help = 'Valor a remover', type = 'number'}
}})

-- Comando: /getstatus [id]
ESX.RegisterCommand('getstatus', 'admin', function(xPlayer, args, showError)
    local targetId = tonumber(args.id)
    
    if not targetId then
        xPlayer.showNotification('Uso: /getstatus [id]', 'error')
        return
    end
    
    local xTarget = ESX.GetPlayerFromId(targetId)
    
    if not xTarget then
        xPlayer.showNotification('Jugador no encontrado', 'error')
        return
    end
    
    local status = xTarget.get('status') or {}
    
    xPlayer.showNotification('Status de ' .. xTarget.getName() .. ':', 'info')
    
    for i = 1, #status do
        local percent = math.floor((status[i].val / Config.StatusMax) * 100)
        xPlayer.showNotification('' .. status[i].name .. ': ' .. status[i].val .. ' (' .. percent .. '%)', 'info')
    end
    
end, true, {help = 'Ver status de un jugador', validate = true, arguments = {
    {name = 'id', help = 'ID del jugador', type = 'number'}
}})

-- Comando: /restartstats [id]
ESX.RegisterCommand('restartstats', 'admin', function(xPlayer, args, showError)
    local targetId = tonumber(args.id)
    
    if not targetId then
        xPlayer.showNotification('Uso: /restartstats [id]', 'error')
        return
    end
    
    local xTarget = ESX.GetPlayerFromId(targetId)
    
    if not xTarget then
        xPlayer.showNotification('Jugador no encontrado', 'error')
        return
    end
    
    -- Resetear todos los stats
    TriggerClientEvent('esx_status:set', xTarget.source, 'pee', 0)
    TriggerClientEvent('esx_status:set', xTarget.source, 'defecate', 0)
    TriggerClientEvent('esx_status:set', xTarget.source, 'stress', 0)
    TriggerClientEvent('esx_status:set', xTarget.source, 'hunger', Config.StatusMax)
    TriggerClientEvent('esx_status:set', xTarget.source, 'thirst', Config.StatusMax)
    
    xPlayer.showNotification('Stats de ' .. xTarget.getName() .. ' reseteados correctamente', 'success')
    xTarget.showNotification('Tus stats han sido reseteados por un administrador', 'info')
    
end, true, {help = 'Resetear todos los stats de un jugador', validate = true, arguments = {
    {name = 'id', help = 'ID del jugador', type = 'number'}
}})

-- Comando: /fixstats [id]
ESX.RegisterCommand('fixstats', 'admin', function(xPlayer, args, showError)
    local targetId = tonumber(args.id)
    
    if not targetId then
        xPlayer.showNotification('Uso: /fixstats [id]', 'error')
        return
    end
    
    local xTarget = ESX.GetPlayerFromId(targetId)
    
    if not xTarget then
        xPlayer.showNotification('Jugador no encontrado', 'error')
        return
    end
    
    -- Recargar status
    local status = xTarget.get('status') or {}
    TriggerClientEvent('esx_status:load', xTarget.source, status)
    
    xPlayer.showNotification('Stats de ' .. xTarget.getName() .. ' recargados', 'success')
    xTarget.showNotification('Tus stats han sido recargados', 'info')
    
end, true, {help = 'Recargar stats de un jugador (fix bug muerte)', validate = true, arguments = {
    {name = 'id', help = 'ID del jugador', type = 'number'}
}})

print('^2[esx_status]^7 Sistema extendido cargado (Pee, Defecate, Stress)')