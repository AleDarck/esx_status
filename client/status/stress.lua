CreateThread(function()
    while not ESX.PlayerLoaded do
        Wait(100)
    end
    
    if Config.Stress.enabled then
        TriggerEvent('esx_status:registerStatus', 'stress', 0, '#9C27B0',
            function(status)
                return true -- Siempre visible en el HUD
            end,
            function(status)
                if Config.Stress.tickIncrease then
                    status.add(Config.Stress.tickIncrease)
                end
            end
        )
    end
end)