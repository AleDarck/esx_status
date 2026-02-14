CreateThread(function()
    while not ESX.PlayerLoaded do
        Wait(100)
    end

    TriggerEvent('esx_status:registerStatus', 'hunger', 1000000, '#FFC107',
        function(status)
            return true
        end,
        function(status)
            status.remove(200)
        end
    )
end)