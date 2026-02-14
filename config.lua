Config = {}

Config.StatusMax      = 1000000
Config.TickTime       = 1000
Config.UpdateInterval = 30000
Config.Display        = false	-- Enable the esx_status bars (disable if you are using another HUD)

-- =====================================================
-- CONFIGURACIÓN DE PEE (ORINA)
-- =====================================================
Config.Pee = {
    enabled = true,
    -- Incremento por tick (cada 1 segundo)
    tickIncrease = 80,  -- Aumenta 50 cada segundo
    -- Incremento automático al beber (SIN importar qué item)
    autoDrinkIncrease = 10000,  -- Aumenta 10000 (1%) cada vez que beba CUALQUIER cosa
    -- Lista opcional de items especiales (OPCIONAL - puedes dejarla vacía)
    drinkIncrease = {
        -- Puedes agregar items específicos que den más/menos
        -- ['water'] = 15000,
    },
    -- Configuración del comando /pee
    minPercentToUse = 25,  -- Solo se puede usar cuando tenga >= 25%
    progressDuration = 8000,  -- 8 segundos
    decreaseMin = 250000,  -- Disminuye mínimo 10%
    decreaseMax = 500000,  -- Disminuye máximo 30%
    -- Auto-pee cuando llega a 90%
    autoForcePercent = 90,
    autoForceDuration = 10000,  -- 10 segundos de duración forzada
    -- Animación CORRECTA
    animation = {
        dict = "missfbi3ig_0",
        anim = "shit_loop_trev",
        flags = 1,
    },
}

-- =====================================================
-- CONFIGURACIÓN DE DEFECATE (DEFECAR)
-- =====================================================
Config.Defecate = {
    enabled = true,
    -- Incremento por tick (cada 1 segundo)
    tickIncrease = 80,  -- Aumenta 30 cada segundo
    -- Incremento automático al comer (SIN importar qué item)
    autoEatIncrease = 15000,  -- Aumenta 15000 (1.5%) cada vez que coma CUALQUIER cosa
    
    -- Lista opcional de items especiales (OPCIONAL - puedes dejarla vacía)
    eatIncrease = {
        -- Puedes agregar items específicos que den más/menos
        -- ['pizza'] = 30000,
    },
    -- Configuración del comando /defecate
    minPercentToUse = 25,  -- Solo se puede usar cuando tenga >= 25%
    progressDuration = 12000,  -- 12 segundos
    decreaseMin = 250000,  -- Disminuye mínimo 10%
    decreaseMax = 500000,  -- Disminuye máximo 30%
    -- Auto-defecate cuando llega a 90%
    autoForcePercent = 90,
    autoForceDuration = 15000,  -- 15 segundos de duración forzada
-- Animación CORRECTA (en cuclillas)
    animation = {
        dict = "missfbi3ig_0",
        anim = "shit_loop_trev",
        flags = 1,
    },
}

-- =====================================================
-- CONFIGURACIÓN DE STRESS (ESTRÉS)
-- =====================================================
Config.Stress = {
    enabled = true,
    -- Incremento por tick (cada 1 segundo)
    tickIncrease = 5,  -- Aumenta 5 cada segundo
    -- Incremento al disparar
    shootIncrease = 5000,  -- Aumenta 0.5% por disparo
    -- Items que reducen el estrés (MANTENER LISTA)
    relaxItems = {
        ['cigarette'] = 50000,
        ['joint'] = 80000,
        ['beer'] = 30000,
        ['whisky'] = 40000,
        ['vodka'] = 40000,
        ['tequila'] = 40000,
    },
    
    -- Reducción automática por items relajantes genéricos
    autoRelaxIncrease = 20000,  -- Por defecto reduce 20000 (2%)
    -- Efecto de temblor INTERMITENTE según %
    -- Efecto de temblor INTERMITENTE según %
    shakeEffect = {
        enabled = true,
        
        -- Nivel 1: 50-69% - Temblor leve
        level1 = {
            minPercent = 50,
            maxPercent = 69,
            shakeDuration = 60000,      -- Dura 1 minuto
            shakeInterval = 300000,     -- Cada 5 minutos
            intensity = 0.15,
        },
        
        -- Nivel 2: 70-89% - Temblor moderado
        level2 = {
            minPercent = 70,
            maxPercent = 89,
            shakeDuration = 120000,     -- Dura 2 minutos
            shakeInterval = 300000,     -- Cada 5 minutos
            intensity = 0.30,
        },
        
        -- Nivel 3: 90-99% - Temblor fuerte
        level3 = {
            minPercent = 90,
            maxPercent = 99,
            shakeDuration = 240000,     -- Dura 4 minutos
            shakeInterval = 420000,     -- Cada 7 minutos
            intensity = 0.50,
        },
        
        -- Nivel 4: 100% - Ataque de pánico con daño
        level4 = {
            minPercent = 100,
            maxPercent = 100,
            enabled = true,
            damageInterval = 5000,      -- Cada 5 segundos quita vida
            damageAmount = 5,           -- Quita 5 de vida cada tick
            shakeDuration = 999999,     -- Temblor constante
            intensity = 0.60,
        },
    },
}

--[[
-- En tu script de comida/bebida, cuando un jugador consuma algo, llama a estos eventos:

-- Cuando come CUALQUIER cosa
TriggerServerEvent('esx_status:defecate:eat', itemName)

-- Cuando bebe CUALQUIER cosa
TriggerServerEvent('esx_status:pee:drink', itemName)

-- Cuando consume algo relajante (cigarro, alcohol, etc)
TriggerServerEvent('esx_status:stress:relax', itemName)


]]