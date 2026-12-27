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

-- Phantom Hub (Loader)
-- Load the published, immutable release commit before any fallback.
local HttpService = game:GetService("HttpService")
local repo = "lfZeld/Phantom-Hub-Testes"
local raw = "https://raw.githubusercontent.com/" .. repo .. "/"
local file = "/Phantom_Hub_Testes_Ofuscado.lua"
local fallback = "726b18fc76b446a379afd1d0dc50fbf3fab7d32f"
local fallbackVersion = 335

local function nonce()
    return HttpService:GenerateGUID(false)
end

local function resolveRelease()
    local ok, data = pcall(function()
        local response = game:HttpGet(raw .. "main/release.json?v=" .. nonce(), true)
        return HttpService:JSONDecode(response)
    end)
    if ok and type(data) == "table" then
        local version = type(data.version) == "string" and tonumber(data.version:match("^v(%d+)$"))
        local sha = data.commit
        if version and version >= fallbackVersion and type(sha) == "string" and #sha == 40 and sha:match("^[0-9a-fA-F]+$") then
            return sha, data.version
        end
    end
    return nil
end

local lastError
local ref, version = resolveRelease()
ref, version = ref or fallback, version or ("v" .. fallbackVersion)
for attempt = 1, 6 do
    if attempt == 3 then
        local refreshed, refreshedVersion = resolveRelease()
        if refreshed then ref, version = refreshed, refreshedVersion end
    elseif attempt == 5 and ref ~= fallback then
        warn("[Phantom Hub] Release indisponivel; usando a copia de recuperacao v" .. fallbackVersion)
        ref, version = fallback, "v" .. fallbackVersion
    end
    local ok, chunk = pcall(function()
        local source = game:HttpGet(raw .. ref .. file .. "?v=" .. nonce(), true)
        if type(source) ~= "string" or #source < 100 then error("invalid source") end
        local run, err = loadstring(source)
        if not run then error(err or "invalid source") end
        return run
    end)
    if ok then
        print("[Phantom Hub] Carregando " .. version .. " (" .. ref:sub(1, 8) .. ")")
        local ran, err = pcall(chunk)
        if ran then pcall(removerJanelaLegada) end
        if not ran then warn("[Phantom Hub] Falha de inicializacao: " .. tostring(err)) end
        return
    end
    lastError = chunk
    if attempt < 6 then task.wait(.4) end
end
warn("[Phantom Hub] Nao foi possivel carregar: " .. tostring(lastError))
