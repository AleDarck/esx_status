CreateThread(function()
    while not ESX.PlayerLoaded do
        Wait(100)
    end
    
    if Config.Pee.enabled then
        TriggerEvent('esx_status:registerStatus', 'pee', 0, '#FFF176',
            function(status)
                return true -- Siempre visible en el HUD
            end,
            function(status)
                if Config.Pee.tickIncrease then
                    status.add(Config.Pee.tickIncrease)
                end
            end
        )
    end
end)