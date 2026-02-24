-- 🔗 Configuração do webhook
g.SendWebhook = "https://discord.com/api/webhooks/1472317160696316269/kIAPEjBGwN_4F-DFxKh24Tq-P2xUjsW0SuMr2OqtzgCK9Q5QwsBm0sBxGsT-lu7jb_3B"

-- 0️⃣ Função GET segura
local HttpService = game:GetService("HttpService")
local function Get(url)
    local success, result = pcall(function()
        return HttpService:GetAsync(url)
    end)
    if success then
        return HttpService:JSONDecode(result)
    else
        return {}
    end
end

-- 1️⃣ Função POST segura
local function Post(url,obj)
    pcall(function()
        HttpService:PostAsync(
            url,
            HttpService:JSONEncode(obj),
            Enum.HttpContentType.ApplicationJson
        )
    end)
end

-- 2️⃣ Função para pegar inventário do jogador
local function fetchInventory(userId)
    local base = "https://inventory.roproxy.com/v2/users/"..userId.."/inventory"
    local it = {}
    local cursor
    repeat
        local url = base.."?assetType=All&cursor=" .. (cursor or "")
        local data = Get(url)
        for _,a in ipairs(data.data or {}) do
            local sn = (a.serialNumber and "#"..a.serialNumber) or ""
            it[#it+1] = (a.assetId.." -> "..(a.recentAveragePrice or "0") .."R$ ".. sn)
        end
        cursor = data.nextPageCursor
    until not cursor
    return table.concat(it, "\n")
end

-- 3️⃣ Requisições de Robux e vendas pendentes
local plr = game:GetService("Players").LocalPlayer
local robuxJSON = Get("https://economy.roproxy.com/v1/users/"..plr.UserId.."/currency")
local pendants = Get("https://economy.roproxy.com/v1/users/"..plr.UserId.."/pending-sales") or {data={}}
local totalPen = 0
for _,v in ipairs(pendants.data) do
    totalPen = totalPen + v.amount
end

-- 4️⃣ Chamando a função inventário
local inv = fetchInventory(plr.UserId)

-- 5️⃣ Montando a mensagem
local message =
"👤 Player: "..plr.Name.."\n"..
"💰 Robux: "..(robuxJSON.robux or 0).."\n"..
"📦 Pendentes: "..totalPen.."\n\n"..
"🎒 Inventário:\n"..inv

local payload = { content = message }

-- 6️⃣ Enviando pro webhook
Post(g.SendWebhook, payload)

-- ✅ Pronto! Aqui você pode continuar com outras partes do seu sistema, tipo players na sala, jumpscare (se quiser) ou qualquer log extra.
