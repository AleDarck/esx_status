local OriginalStatus, Status, isPaused = {}, {}, false
local isDoingPee = false
local isDoingDefecate = false
local isForcedPee = false
local isForcedDefecate = false

-- Variables para control de stress shake
local lastStressPercent = 0
local nextShakeTime = 0
local isShaking = false

function GetStatusData(minimal)
	local status = {}

	for i=1, #Status, 1 do
		if minimal then
			table.insert(status, {
				name    = Status[i].name,
				val     = Status[i].val,
				percent = (Status[i].val / Config.StatusMax) * 100
			})
		else
			table.insert(status, {
				name    = Status[i].name,
				val     = Status[i].val,
				color   = Status[i].color,
				visible = Status[i].visible(Status[i]),
				percent = (Status[i].val / Config.StatusMax) * 100
			})
		end
	end

	return status
end

-- Fix para muerte - mantener status funcionando
RegisterNetEvent('esx_ambulance:revive')
AddEventHandler('esx_ambulance:revive', function()
    -- Forzar actualización de status
    Wait(1000)
    TriggerEvent('esx_status:load', OriginalStatus)
end)

-- Prevenir congelamiento al morir
AddEventHandler('gameEventTriggered', function(name, args)
    if name == 'CEventNetworkEntityDamage' then
        local victim = args[1]
        if victim == PlayerPedId() and IsEntityDead(victim) then
            -- NO detener los threads de status
        end
    end
end)

AddEventHandler('esx_status:registerStatus', function(name, default, color, visible, tickCallback)
	local status = CreateStatus(name, default, color, visible, tickCallback)
	
	for i=1, #OriginalStatus, 1 do
		if status.name == OriginalStatus[i].name then
			status.set(OriginalStatus[i].val)
		end
	end

	table.insert(Status, status)
end)

AddEventHandler('esx_status:unregisterStatus', function(name)
	for k,v in ipairs(Status) do
		if v.name == name then
			table.remove(Status, k)
			break
		end
	end
end)

RegisterNetEvent('esx:onPlayerLogout')
AddEventHandler('esx:onPlayerLogout', function()
	ESX.PlayerLoaded = false
	Status = {}
	if Config.Display then
		SendNUIMessage({
			update = true,
			status = Status
		})
	end
end)

RegisterNetEvent('esx_status:load')
AddEventHandler('esx_status:load', function(status)
	OriginalStatus = status
	ESX.PlayerLoaded = true
	TriggerEvent('esx_status:loaded')

	if Config.Display then TriggerEvent('esx_status:setDisplay', 0.5) end

	CreateThread(function()
		local data = {}
		while ESX.PlayerLoaded do
			for i=1, #Status do
				Status[i].onTick()
				table.insert(data, {
					name = Status[i].name,
					val = Status[i].val,
					percent = (Status[i].val / Config.StatusMax) * 100
				})
			end

			if Config.Display then
				local fullData = data
				for i=1, #data, 1 do
					fullData[i].color = Status[i].color
					fullData[i].visible = Status[i].visible(Status[i])
				end
				SendNUIMessage({
					update = true,
					status = fullData
				})
			end

			TriggerEvent('esx_status:onTick', data)
			table.wipe(data)
			Wait(Config.TickTime)
		end
	end)
end)

RegisterNetEvent('esx_status:set')
AddEventHandler('esx_status:set', function(name, val)
	for i=1, #Status, 1 do
		if Status[i].name == name then
			Status[i].set(val)
			break
		end
	end
	if Config.Display then
		SendNUIMessage({
			update = true,
			status = GetStatusData()
		})
	end
end)

RegisterNetEvent('esx_status:add')
AddEventHandler('esx_status:add', function(name, val)
	for i=1, #Status, 1 do
		if Status[i].name == name then
			Status[i].add(val)
			break
		end
	end
	if Config.Display then
		SendNUIMessage({
			update = true,
			status = GetStatusData()
		})
	end
end)

RegisterNetEvent('esx_status:remove')
AddEventHandler('esx_status:remove', function(name, val)
	for i=1, #Status, 1 do
		if Status[i].name == name then
			Status[i].remove(val)
			break
		end
	end
		if Config.Display then
		SendNUIMessage({
			update = true,
			status = GetStatusData()
		})
	end
end)

AddEventHandler('esx_status:getStatus', function(name, cb)
	for i=1, #Status, 1 do
		if Status[i].name == name then
			cb(Status[i])
			return
		end
	end
end)

AddEventHandler('esx_status:getAllStatus', function(cb)
	cb(Status)
end)

AddEventHandler('esx_status:setDisplay', function(val)
	SendNUIMessage({
		setDisplay = true,
		display    = val
	})
end)

-- Pause menu disable hud display
if Config.Display then
	AddEventHandler('esx:pauseMenuActive', function(state)
		if state then
			isPaused = true
			TriggerEvent('esx_status:setDisplay', 0.0)
			return
		end
		isPaused = false
		TriggerEvent('esx_status:setDisplay', 0.5)
	end)

	-- Loading screen off event
	AddEventHandler('esx:loadingScreenOff', function()
		if not isPaused then
			TriggerEvent('esx_status:setDisplay', 0.3)
		end
	end)
end

-- Update server
CreateThread(function()
	while true do
		Wait(Config.UpdateInterval)
		if ESX.PlayerLoaded then TriggerServerEvent('esx_status:update', GetStatusData(true)) end
	end
end)

-- =====================================================
-- FUNCIÓN AUXILIAR PARA PEE
-- =====================================================
function DoPee(isForced)
    if isDoingPee then return end
    
    isDoingPee = true
    local playerPed = PlayerPedId()
    
    -- Cargar animación
    RequestAnimDict(Config.Pee.animation.dict)
    while not HasAnimDictLoaded(Config.Pee.animation.dict) do
        Wait(100)
    end
    
    local duration = isForced and Config.Pee.autoForceDuration or Config.Pee.progressDuration
    local label = isForced and 'No aguantas más...' or 'Orinando...'
    
    -- Iniciar progress bar
    exports['AX_ProgressBar']:Progress({
        duration = duration,
        label = label,
        useWhileDead = false,
        canCancel = not isForced,  -- No se puede cancelar si es forzado
        controlDisables = {
            disableMovement = true,
            disableCarMovement = true,
            disableMouse = false,
            disableCombat = true,
        },
        animation = {
            animDict = Config.Pee.animation.dict,
            anim = Config.Pee.animation.anim,
            flags = Config.Pee.animation.flags,
        },
    }, function(cancelled)
        isDoingPee = false
        isForcedPee = false
        
        if not cancelled then
            -- Calcular reducción aleatoria
            local decreaseAmount = math.random(Config.Pee.decreaseMin, Config.Pee.decreaseMax)
            TriggerEvent('esx_status:remove', 'pee', decreaseAmount)
            
            local percent = math.floor((decreaseAmount / Config.StatusMax) * 100)
            ESX.ShowNotification('Te sientes aliviado (-' .. percent .. '%)', 'success')
        else
            ESX.ShowNotification('Acción cancelada', 'error')
        end
        
        -- Limpiar animación
        ClearPedTasks(playerPed)
    end)
end

-- =====================================================
-- COMANDO /PEE (ORINAR)
-- =====================================================
RegisterCommand('pee', function()
    if not Config.Pee.enabled then
        ESX.ShowNotification('Esta funcionalidad está desactivada', 'error')
        return
    end
    
    if isDoingPee or isForcedPee then
        ESX.ShowNotification('Ya estás orinando', 'warning')
        return
    end
    
    -- Obtener valor actual de pee
    TriggerEvent('esx_status:getStatus', 'pee', function(status)
        local currentPercent = (status.val / Config.StatusMax) * 100
        
        if currentPercent < Config.Pee.minPercentToUse then
            ESX.ShowNotification('No necesitas orinar aún (mínimo ' .. Config.Pee.minPercentToUse .. '%)', 'error')
            return
        end
        
        DoPee(false)
    end)
end, false)

-- =====================================================
-- FUNCIÓN AUXILIAR PARA DEFECATE
-- =====================================================
function DoDefecate(isForced)
    if isDoingDefecate then return end
    
    isDoingDefecate = true
    local playerPed = PlayerPedId()
    
    -- Cargar animación
    RequestAnimDict(Config.Defecate.animation.dict)
    while not HasAnimDictLoaded(Config.Defecate.animation.dict) do
        Wait(100)
    end
    
    local duration = isForced and Config.Defecate.autoForceDuration or Config.Defecate.progressDuration
    local label = isForced and 'No aguantas más...' or 'En el baño...'
    
    -- Iniciar progress bar
    exports['AX_ProgressBar']:Progress({
        duration = duration,
        label = label,
        useWhileDead = false,
        canCancel = not isForced,
        controlDisables = {
            disableMovement = true,
            disableCarMovement = true,
            disableMouse = false,
            disableCombat = true,
        },
        animation = {
            animDict = Config.Defecate.animation.dict,
            anim = Config.Defecate.animation.anim,
            flags = Config.Defecate.animation.flags,
        },
    }, function(cancelled)
        isDoingDefecate = false
        isForcedDefecate = false
        
        if not cancelled then
            local decreaseAmount = math.random(Config.Defecate.decreaseMin, Config.Defecate.decreaseMax)
            TriggerEvent('esx_status:remove', 'defecate', decreaseAmount)
            
            local percent = math.floor((decreaseAmount / Config.StatusMax) * 100)
            ESX.ShowNotification('Te sientes mucho mejor (-' .. percent .. '%)', 'success')
        else
            ESX.ShowNotification('Acción cancelada', 'error')
        end
        
        ClearPedTasks(playerPed)
    end)
end

-- =====================================================
-- COMANDO /DEFECATE (DEFECAR)
-- =====================================================
RegisterCommand('defecate', function()
    if not Config.Defecate.enabled then
        ESX.ShowNotification('Esta funcionalidad está desactivada', 'error')
        return
    end
    
    if isDoingDefecate or isForcedDefecate then
        ESX.ShowNotification('Ya estás en el baño', 'warning')
        return
    end
    
    -- Obtener valor actual de defecate
    TriggerEvent('esx_status:getStatus', 'defecate', function(status)
        local currentPercent = (status.val / Config.StatusMax) * 100
        
        if currentPercent < Config.Defecate.minPercentToUse then
            ESX.ShowNotification('No necesitas ir al baño aún (mínimo ' .. Config.Defecate.minPercentToUse .. '%)', 'error')
            return
        end
        
        DoDefecate(false)
    end)
end, false)

-- =====================================================
-- AUTO-PEE AL 90%
-- =====================================================
if Config.Pee and Config.Pee.enabled then
    CreateThread(function()
        while true do
            Wait(2000)
            
            if ESX.PlayerLoaded and not isDoingPee and not isForcedPee then
                TriggerEvent('esx_status:getStatus', 'pee', function(status)
                    if status then
                        local currentPercent = (status.val / Config.StatusMax) * 100
                        
                        if currentPercent >= Config.Pee.autoForcePercent then
                            isForcedPee = true
                            ESX.ShowNotification('¡No puedes aguantar más! Necesitas orinar AHORA', 'error')
                            Wait(1000)
                            DoPee(true)
                        end
                    end
                end)
            end
        end
    end)
end

-- =====================================================
-- AUTO-DEFECATE AL 90%
-- =====================================================
if Config.Defecate and Config.Defecate.enabled then
    CreateThread(function()
        while true do
            Wait(2000)
            
            if ESX.PlayerLoaded and not isDoingDefecate and not isForcedDefecate then
                TriggerEvent('esx_status:getStatus', 'defecate', function(status)
                    if status then
                        local currentPercent = (status.val / Config.StatusMax) * 100
                        
                        if currentPercent >= Config.Defecate.autoForcePercent then
                            isForcedDefecate = true
                            ESX.ShowNotification('¡No puedes aguantar más! Necesitas ir al baño AHORA', 'error')
                            Wait(1000)
                            DoDefecate(true)
                        end
                    end
                end)
            end
        end
    end)
end

-- =====================================================
-- SISTEMA DE STRESS - EFECTO DE TEMBLOR INTERMITENTE
-- =====================================================
if Config.Stress and Config.Stress.enabled and Config.Stress.shakeEffect.enabled then
    CreateThread(function()
        while true do
            Wait(1000)
            
            if ESX.PlayerLoaded then
                TriggerEvent('esx_status:getStatus', 'stress', function(status)
                    if status then
                        local currentPercent = (status.val / Config.StatusMax) * 100
                        local currentTime = GetGameTimer()
                        local shakeConfig = nil
                        
                        -- Determinar nivel de stress
                        if currentPercent >= 100 then
                            -- Nivel 4: 100% - Daño constante
                            shakeConfig = Config.Stress.shakeEffect.level4
                            
                            if not isShaking then
                                isShaking = true
                                ShakeGameplayCam('SMALL_EXPLOSION_SHAKE', shakeConfig.intensity)
                            end
                            
                        elseif currentPercent >= Config.Stress.shakeEffect.level3.minPercent then
                            shakeConfig = Config.Stress.shakeEffect.level3
                        elseif currentPercent >= Config.Stress.shakeEffect.level2.minPercent then
                            shakeConfig = Config.Stress.shakeEffect.level2
                        elseif currentPercent >= Config.Stress.shakeEffect.level1.minPercent then
                            shakeConfig = Config.Stress.shakeEffect.level1
                        end
                        
                        if shakeConfig and currentPercent < 100 then
                            -- Aplicar temblor según intervalo
                            if currentTime >= nextShakeTime and not isShaking then
                                isShaking = true
                                ShakeGameplayCam('SMALL_EXPLOSION_SHAKE', shakeConfig.intensity)
                                
                                CreateThread(function()
                                    Wait(shakeConfig.shakeDuration)
                                    StopGameplayCamShaking(true)
                                    isShaking = false
                                    nextShakeTime = GetGameTimer() + shakeConfig.shakeInterval
                                end)
                            end
                        elseif currentPercent < 50 then
                            -- Sin stress suficiente, detener temblor
                            if isShaking then
                                StopGameplayCamShaking(true)
                                isShaking = false
                            end
                            nextShakeTime = 0
                        end
                        
                        lastStressPercent = currentPercent
                    end
                end)
            else
                if isShaking then
                    StopGameplayCamShaking(true)
                    isShaking = false
                end
                Wait(5000)
            end
        end
    end)
    
    -- Thread para daño por stress al 100%
    CreateThread(function()
        while true do
            Wait(5000)
            
            if ESX.PlayerLoaded then
                TriggerEvent('esx_status:getStatus', 'stress', function(status)
                    if status then
                        local currentPercent = (status.val / Config.StatusMax) * 100
                        
                        if currentPercent >= 100 and Config.Stress.shakeEffect.level4.enabled then
                            local playerPed = PlayerPedId()
                            local currentHealth = GetEntityHealth(playerPed)
                            local damage = Config.Stress.shakeEffect.level4.damageAmount
                            
                            SetEntityHealth(playerPed, currentHealth - damage)
                            ESX.ShowNotification('Estás sufriendo un ataque de pánico... (-' .. damage .. ' HP)', 'error')
                        end
                    end
                end)
            end
        end
    end)
end