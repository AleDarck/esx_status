CreateThread(function()
    while not ESX.PlayerLoaded do
        Wait(100)
    end
    
    if Config.Defecate.enabled then
        TriggerEvent('esx_status:registerStatus', 'defecate', 0, '#795548',
            function(status)
                return true -- Siempre visible en el HUD
            end,
            function(status)
                if Config.Defecate.tickIncrease then
                    status.add(Config.Defecate.tickIncrease)
                end
            end
        )
    end
end)