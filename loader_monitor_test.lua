-- Phantom Hub | Loader de testes
-- Remove apenas a janela legada, caso esteja aberta de uma execucao anterior.
pcall(function()
    local jogador = game:GetService("Players").LocalPlayer
    local pg = jogador and jogador:FindFirstChildOfClass("PlayerGui")
    local antiga = pg and pg:FindFirstChild("PhantomMonitorConsent")
    if antiga then antiga:Destroy() end
end)

local link = "https://raw.githubusercontent.com/lfZeld/Phantom-Hub-Testes/main/Phantom_Hub_Testes_Ofuscado.lua"
task.spawn(function()
    local carregou = false
    for tentativa = 1, 10 do
        local ok = pcall(function()
            loadstring(game:HttpGet(link .. "?v=" .. tostring(os.time()) .. tostring(tentativa), true))()
        end)
        if ok then
            carregou = true
            break
        end
        task.wait(2)
    end
    if not carregou then
        warn("Phantom Hub: não foi possível carregar. Tente executar novamente em alguns segundos.")
    end
end)
