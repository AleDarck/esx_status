CreateThread(function()
    while not ESX.PlayerLoaded do
        Wait(100)
    end

    TriggerEvent('esx_status:registerStatus', 'thirst', 1000000, '#03A9F4',
        function(status)
            return true
        end,
        function(status)
            status.remove(200)
        end
    )
end)