local urls = {
    "https://cdn.jsdelivr.net/gh/hetorsoares23-create/painel-das-fofas@main/painel_das_fofas.lua",
    "https://raw.githubusercontent.com/hetorsoares23-create/painel-das-fofas/main/painel_das_fofas.lua",
}

local src
for _, u in ipairs(urls) do
    local ok, body = pcall(function() return game:HttpGet(u) end)
    if ok and type(body) == "string" and #body > 100 then
        src = body
        break
    end
end

if not src then
    warn("[Painel das Fofas] falha ao baixar")
    return
end

local fn, err = loadstring(src)
if not fn then
    warn("[Painel das Fofas] erro de sintaxe: " .. tostring(err))
    return
end

pcall(fn)
