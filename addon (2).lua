-- AutoJoin Brainrot Scanner (Lua)
-- Sistema 100% automático em Lua puro
-- Coloque na pasta autoexec do Solara ou Delta

local WEBHOOK_URL = "https://discordapp.com/api/webhooks/1428467229631971529/zvaM4MqYdoVoam4JjtQxzvwHjtGAiMSk5Z-IKnO8YS6Dx6aby9BJlvS_Y_QsXbsWe-wE"

-- Configurações
local SCAN_TIME = 15 -- Tempo para escanear cada servidor
local WAIT_AFTER_FIND = 15 -- Tempo de espera após encontrar brainrot raro
local GAME_ID = game.PlaceId
local SCRIPT_VERSION = "v3.0 - Full Lua Auto"

-- Estatísticas
local stats = {
    serversScanned = 0,
    raresFound = 0,
    startTime = os.time(),
    lastScan = 0
}

-- Serviços
local TeleportService = game:GetService("TeleportService")
local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local LocalPlayer = Players.LocalPlayer

-- Lista de brainrots SECRET
local secretBrainrots = {
    "La Vacca Saturno Saturnita", "Bisonte Giuppitere", "Karkerkar Kurkur", "Los Matteos",
    "Trenostruzzo Turbo 4000", "Sammyni Spyderini", "Torrtuginni Dragonfrutini", "Dul Dul Dul",
    "Blackhole Goat", "Chachechi", "Agarrini la Palini", "Los Spyderinis",
    "Fragola la la la", "Extinct Tralalero", "La Cucaracha", "Los Tralaleritos",
    "Guerriro Digitale", "La Karkerkar Combinasion", "Extinct Matteo", "Las Tralaleritas",
    "Job Job Job Sahur", "Las Vaquitas Saturnitas", "Graipuss Medussi", "Noo My Hotspot",
    "La Sahur Combinasion", "To to to Sahur", "Pot Hotspot", "Quesadilla Crocodila",
    "Chicleteira Bicicleteira", "Los Nooo My Hotspotsitos", "Los Chicleteiras", "67",
    "La Grande Combinasion", "Mariachi Corazoni", "Los Combinasionas", "Nuclearo Dinossauro",
    "Tacorita Bicicleta", "Las Sis", "Los Hotspotsitos", "Celularcini Viciosini",
    "La Extinct Grande", "Los Bros", "Tralaledon", "Esok Sekolah", "Los Tacoritas",
    "Ketupat Kepat", "Tictac Sahur", "La Supreme Combination", "Ketchuru and Masturu",
    "Garama and Madundung", "Spaghetti Tualetti", "Dragon Cannelloni"
}

-- Lista de brainrots GOD
local godBrainrots = {
    "Cocofanto Elefanto", "Antonio", "Girafa Celestre", "Gattatino Nyanino",
    "Chihuanini Taconini", "Tralalero Tralala", "Matteo", "Los Crocodillitos",
    "Tigroligre Frutonni", "Espresso Signora", "Odin Din Din Dun", "Unclito Samito",
    "Tipi Topi Taco", "Alessio", "Tralalita Tralala", "Tukanno Bananno",
    "Orcalero Orcala", "Extinct Ballerina", "Trenostruzzo Turbo 3000", "Urubini Flamenguini",
    "Capi Taco", "Gattito Tacoto", "Trippi Troppi Troppa Trippa", "Las Cappuchinas",
    "Ballerino Lololo", "Bulbito Bandito Traktorito", "Los Tungtungtungcitos", "Pakrahmatmamat",
    "Los Bombinitos", "Piccione Macchina", "Brr es Teh Patipum", "Bombardini Tortini",
    "Tractoro Dinosauro", "Los Orcalitos", "Crabbo Limonetta", "Cacasito Satalito",
    "Orcalita Orcala", "Tartaruga Cisterna", "Corn Corn Corn Sahur", "Dug Dug Dug",
    "Los Tipi Tacos", "Piccionetta Macchina", "Mastodontico Telepiedone", "Anpali Babel",
    "Belula Beluga"
}

-- Função para verificar se é brainrot raro
local function isSecretBrainrot(name)
    for _, brainrot in ipairs(secretBrainrots) do
        if name:lower() == brainrot:lower() then
            return true, "SECRET"
        end
    end
    return false
end

local function isGodBrainrot(name)
    for _, brainrot in ipairs(godBrainrots) do
        if name:lower() == brainrot:lower() then
            return true, "GOD"
        end
    end
    return false
end

-- Helpers HTTP
local function tryHttpRequest(method, url, body, headers)
    local attempts = {
        function() if syn and syn.request then return syn.request({Url = url, Method = method, Body = body, Headers = headers}) end end,
        function() if http_request then return http_request({Url = url, Method = method, Body = body, Headers = headers}) end end,
        function() if request then return request({Url = url, Method = method, Body = body, Headers = headers}) end end,
    }
    for _, fn in ipairs(attempts) do
        if type(fn) == "function" then
            local ok, res = pcall(fn)
            if ok and res then return true, res end
        end
    end
    return false, "Nenhuma API HTTP disponível"
end

local function jsonEscape(s)
    if s == nil then return "" end
    s = tostring(s)
    s = s:gsub("\\", "\\\\"):gsub('"', '\\"'):gsub("\n", "\\n"):gsub("\r", "\\r"):gsub("\t", "\\t")
    return s
end

local function sendWebhook(brainrotName, rarity, value, serverLinkPC, serverLinkMobile, instanceId)
    -- Pega informações do servidor
    local playerCount = #Players:GetPlayers()
    
    local embed = {
        title = "🚨 " .. rarity .. " BRAINROT ENCONTRADO! 🚨",
        description = "**Um brainrot raro foi detectado em um servidor público!**",
        color = (rarity == "SECRET" and 16711680 or 16776960),
        fields = {
            { name = "🧠 Brainrot", value = brainrotName, inline = false },
            { name = "⭐ Raridade", value = rarity, inline = true },
            { name = "💰 Valor/Tempo", value = value, inline = true },
            { name = "👥 Jogadores no Servidor", value = tostring(playerCount) .. " players", inline = true },
            { name = "🆔 Instance ID", value = "```" .. instanceId .. "```", inline = false },
            { name = "💻 Link PC", value = "[Clique aqui para entrar (PC)](" .. serverLinkPC .. ")", inline = false },
            { name = "📱 Link Mobile", value = "[Clique aqui para entrar (Mobile)](" .. serverLinkMobile .. ")", inline = false }
        },
        timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ", os.time()),
        footer = { text = "AutoJoin Scanner • Servidor Público" }
    }
    
    local fieldsJson = "["
    for i, f in ipairs(embed.fields) do
        fieldsJson = fieldsJson .. string.format(
            '{"name":"%s","value":"%s","inline":%s}',
            jsonEscape(f.name), jsonEscape(f.value), f.inline and "true" or "false"
        )
        if i < #embed.fields then fieldsJson = fieldsJson .. "," end
    end
    fieldsJson = fieldsJson .. "]"
    
    local payload = string.format(
        '{"username":"SK JOINER","embeds":[{"title":"%s","description":"%s","color":%d,"fields":%s,"timestamp":"%s","footer":{"text":"%s"}}]}',
        jsonEscape(embed.title), jsonEscape(embed.description), embed.color, fieldsJson,
        jsonEscape(embed.timestamp), jsonEscape(embed.footer.text)
    )
    
    local ok, res = tryHttpRequest("POST", WEBHOOK_URL, payload, {["Content-Type"] = "application/json"})
    if ok then
        warn("[WEBHOOK] ✅ Enviado para Discord!")
        warn("[WEBHOOK] 🆔 Instance ID: " .. instanceId)
        warn("[WEBHOOK] 👥 Players: " .. playerCount)
        warn("[WEBHOOK] 💻 Link PC: " .. serverLinkPC)
        warn("[WEBHOOK] 📱 Link Mobile: " .. serverLinkMobile)
        stats.raresFound = stats.raresFound + 1
        return true
    else
        warn("[WEBHOOK] ❌ Falha ao enviar: " .. tostring(res))
        return false
    end
end

-- Função para escanear plots
local function scanForRareBrainrots()
    local foundRare = false
    local rareBrainrots = {}
    
    local workspace = game:GetService("Workspace")
    
    -- Procura por plots
    local plotsFolders = {
        workspace:FindFirstChild("Plots"),
        workspace:FindFirstChild("plots"),
        workspace:FindFirstChild("Bases"),
        workspace:FindFirstChild("bases")
    }
    
    for _, plotsFolder in ipairs(plotsFolders) do
        if plotsFolder then
            for _, plot in pairs(plotsFolder:GetChildren()) do
                -- Procura BillboardGuis em cada plot
                for _, descendant in pairs(plot:GetDescendants()) do
                    if descendant:IsA("BillboardGui") then
                        -- Procura TextLabels dentro do GUI
                        for _, guiElement in pairs(descendant:GetDescendants()) do
                            if guiElement:IsA("TextLabel") then
                                local text = guiElement.Text:gsub("<[^>]+>", ""):gsub("^%s*(.-)%s*$", "%1")
                                
                                -- Verifica se é SECRET ou GOD
                                local isSecret, raritySecret = isSecretBrainrot(text)
                                local isGod, rarityGod = isGodBrainrot(text)
                                
                                if isSecret or isGod then
                                    local rarity = isSecret and raritySecret or rarityGod
                                    
                                    -- Tenta pegar o valor
                                    local petValue = "N/A"
                                    for _, nearby in pairs(guiElement.Parent:GetDescendants()) do
                                        if nearby:IsA("TextLabel") and nearby ~= guiElement then
                                            local nearbyText = nearby.Text:gsub("<[^>]+>", ""):gsub("^%s*(.-)%s*$", "%1")
                                            if nearbyText:match("%$[%d,%.]+") or nearbyText:match("[%d]+[mM]%s*[%d]+[sS]") or nearbyText:match("[%d,%.]+%s*[mM]") then
                                                petValue = nearbyText
                                                break
                                            end
                                        end
                                    end
                                    
                                    table.insert(rareBrainrots, {
                                        name = text,
                                        rarity = rarity,
                                        value = petValue
                                    })
                                    
                                    foundRare = true
                                    warn("[SCAN] " .. rarity .. " encontrado: " .. text .. " → " .. petValue)
                                end
                            end
                        end
                    end
                end
            end
        end
    end
    
    return foundRare, rareBrainrots
end

-- Função para pegar link do servidor atual e JobId
local function getCurrentServerInfo()
    warn("[INFO] Capturando informações do servidor...")
    
    -- Pega JobId (ID da instância do servidor)
    local jobId = game.JobId
    
    warn("[DEBUG] game.JobId: " .. tostring(jobId))
    warn("[DEBUG] Tipo: " .. type(jobId))
    warn("[DEBUG] Tamanho: " .. #tostring(jobId))
    
    -- Aguarda até JobId estar disponível (máximo 10 segundos)
    local attempts = 0
    while (not jobId or jobId == "" or jobId == "Test") and attempts < 10 do
        wait(1)
        attempts = attempts + 1
        jobId = game.JobId
        warn("[TENTATIVA " .. attempts .. "] JobId: " .. tostring(jobId))
    end
    
    -- Converte para string
    local finalJobId = tostring(jobId)
    
    -- Valida JobId
    if not jobId or finalJobId == "" or finalJobId == "nil" or finalJobId == "Test" then
        finalJobId = "Não disponível (servidor privado ou local)"
        warn("[AVISO] ⚠️ JobId não está disponível neste servidor")
    else
        warn("[SUCESSO] ✅ JobId capturado: " .. finalJobId)
    end
    
    -- Informações adicionais do servidor
    local placeId = game.PlaceId
    local players = #game.Players:GetPlayers()
    
    warn("[INFO] PlaceId: " .. placeId)
    warn("[INFO] Jogadores: " .. players)
    
    -- Monta links (PC e Mobile com MESMO formato)
    local serverLinkPC = string.format("https://www.roblox.com/games/%d", placeId)
    local serverLinkMobile = string.format("https://www.roblox.com/games/%d", placeId)
    
    if finalJobId ~= "Não disponível (servidor privado ou local)" then
        serverLinkPC = serverLinkPC .. "?jobId=" .. finalJobId
        serverLinkMobile = serverLinkMobile .. "?jobId=" .. finalJobId
        warn("[LINK PC] " .. serverLinkPC)
        warn("[LINK MOBILE] " .. serverLinkMobile)
    else
        warn("[LINK PC] " .. serverLinkPC .. " (sem JobId)")
        warn("[LINK MOBILE] " .. serverLinkMobile .. " (sem JobId)")
    end
    
    return serverLinkPC, serverLinkMobile, finalJobId
end

-- Função para teleportar para novo servidor
local function joinNewServer()
    warn("[AUTOJOIN] Procurando novo servidor...")
    
    pcall(function()
        TeleportService:Teleport(GAME_ID, LocalPlayer)
    end)
end

-- Função principal
local function mainLoop()
    warn("==========================================================")
    warn("[AUTOJOIN] 🚀 SERVIDOR #" .. (stats.serversScanned + 1))
    warn("==========================================================")
    
    -- Aguarda o jogo carregar
    if not game:IsLoaded() then
        warn("[LOAD] Aguardando jogo carregar...")
        game.Loaded:Wait()
    end
    
    warn("[LOAD] ✅ Jogo carregado!")
    warn("[WAIT] Aguardando 3 segundos para estabilizar...")
    wait(3)
    
    -- Captura Instance ID (JobId) do servidor
    warn("[INSTANCE] 📍 Capturando Instance ID do servidor público...")
    local serverLinkPC, serverLinkMobile, instanceId = getCurrentServerInfo()
    
    warn("==========================================================")
    warn("[INSTANCE] 🆔 Instance ID: " .. instanceId)
    warn("[LINK PC] 💻 " .. serverLinkPC)
    warn("[LINK MOBILE] 📱 " .. serverLinkMobile)
    warn("==========================================================")
    
    -- Atualiza stats
    stats.serversScanned = stats.serversScanned + 1
    
    -- Escaneia brainrots
    warn("[SCAN] 🔍 Escaneando por brainrots raros...")
    
    local startTime = tick()
    local foundRare, rareBrainrots = false, {}
    
    while tick() - startTime < SCAN_TIME do
        foundRare, rareBrainrots = scanForRareBrainrots()
        if foundRare then 
            warn("[SCAN] ✅ Brainrot raro detectado!")
            break 
        end
        wait(2)
    end
    
    -- Se encontrou
    if foundRare and #rareBrainrots > 0 then
        warn("[FOUND] 🎉 " .. #rareBrainrots .. " BRAINROT(S) RARO(S) ENCONTRADO(S)!")
        
        for i, brainrot in ipairs(rareBrainrots) do
            warn(string.format("[SEND] %d/%d: %s (%s) → %s", i, #rareBrainrots, brainrot.name, brainrot.rarity, brainrot.value))
            sendWebhook(brainrot.name, brainrot.rarity, brainrot.value, serverLinkPC, serverLinkMobile, instanceId)
            wait(2)
        end
        
        warn("[WAIT] ⏳ Aguardando " .. WAIT_AFTER_FIND .. "s antes de próximo servidor...")
        wait(WAIT_AFTER_FIND)
    else
        warn("[SCAN] ❌ Nenhum brainrot raro neste servidor.")
    end
    
    -- Próximo servidor
    warn("[NEXT] 🔄 Trocando para próximo servidor...")
    wait(2)
    joinNewServer()
end

-- Proteção contra erros e loop infinito
local function safeLoop()
    while true do
        local success, errorMsg = pcall(mainLoop)
        
        if not success then
            warn("[ERROR] ⚠️ Erro detectado: " .. tostring(errorMsg))
            warn("[ERROR] 🔄 Reiniciando em 10 segundos...")
            wait(10)
            
            -- Tenta ir para novo servidor mesmo com erro
            pcall(joinNewServer)
        end
        
        wait(1) -- Pequeno delay entre loops
    end
end

-- Inicia o sistema
warn("=" .. string.rep("=", 58) .. "=")
warn("[AUTOJOIN] 🤖 AutoJoin Brainrot Scanner " .. SCRIPT_VERSION)
warn("=" .. string.rep("=", 58) .. "=")
warn("[CONFIG] ⏱️  Tempo de scan: " .. SCAN_TIME .. "s")
warn("[CONFIG] ⏳ Espera após achar: " .. WAIT_AFTER_FIND .. "s")
warn("[CONFIG] 🎮 Game ID: " .. GAME_ID)
warn("[CONFIG] 👤 Player: " .. LocalPlayer.Name)
warn("=" .. string.rep("=", 58) .. "=")
warn("[INFO] 📋 Coloque este script na pasta autoexec para rodar automático!")
warn("[INFO] 🔄 O script vai trocar de servidor infinitamente")
warn("[INFO] ⏹️  Para parar: Feche o executor ou saia do jogo")
warn("=" .. string.rep("=", 58) .. "=")
warn("[AUTOJOIN] ⏱️  Iniciando em 5 segundos...")
wait(5)

-- Inicia o loop protegido
spawn(safeLoop)