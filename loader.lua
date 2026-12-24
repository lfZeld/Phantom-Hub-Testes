-- Phantom Hub | Testes (loader sem registro)
local function removerJanelaLegada()
    local p = game:GetService("Players").LocalPlayer
    local pg = p and p:FindFirstChildOfClass("PlayerGui")
    if not pg then return end
    for _, child in ipairs(pg:GetChildren()) do
        if child.Name == "PhantomMonitorConsent" then child:Destroy() end
    end
end

pcall(removerJanelaLegada)
task.spawn(function()
    -- Limpeza limitada de janelas atrasadas de uma execucao antiga.
    for _ = 1, 20 do
        pcall(removerJanelaLegada)
        task.wait(0.5)
    end
end)

local link = "https://raw.githubusercontent.com/lfZeld/Phantom-Hub-Testes/main/Phantom_Hub_Testes_Ofuscado.lua"
for tentativa = 1, 10 do
    local ok, err = pcall(function()
        local source = game:HttpGet(link .. "?v=" .. tostring(os.time()) .. tostring(tentativa), true)
        local fn, compileError = loadstring(source)
        if not fn then error(compileError) end
        fn()
    end)
    if ok then
        pcall(removerJanelaLegada)
        return
    end
    warn("[Phantom Hub Testes] " .. tostring(err))
    task.wait(2)
end
warn("Phantom Hub: nao foi possivel carregar.")
