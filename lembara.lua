--// Player dan Services
local player = game.Players.LocalPlayer
local HttpService = game:GetService("HttpService")

-- Koordinat tujuan
local targetPos = Vector3.new(-302, 1092, -408)

-- Webhook kamu
local WEBHOOK_URL = "https://discord.com/api/webhooks/xxxxxx" -- ⚠️ ganti webhook kamu

-- Fungsi kirim data leaderboard
local function sendStats(action)
    local stats = {}
    local ls = player:FindFirstChild("leaderstats")
    if ls then
        for _, stat in ipairs(ls:GetChildren()) do
            stats[stat.Name] = stat.Value
        end
    end

    local payload = {
        username = "Stat Tracker",
        embeds = {{
            title = "📊 Player Stats",
            description = player.Name.." melakukan **"..action.."**",
            color = 3066993,
            fields = {},
            footer = {
                text = "Game: "..game.PlaceId
            },
            timestamp = DateTime.now():ToIsoDate()
        }}
    }

    for k, v in pairs(stats) do
        table.insert(payload.embeds[1].fields, {
            name = k,
            value = tostring(v),
            inline = true
        })
    end

    local jsonData = HttpService:JSONEncode(payload)

    local success, err = pcall(function()
        request({
            Url = WEBHOOK_URL,
            Method = "POST",
            Headers = {["Content-Type"] = "application/json"},
            Body = jsonData
        })
    end)

    if success then
        print("✅ Stats terkirim ke Discord.")
    else
        warn("⚠️ Gagal kirim stats:", err)
    end
end

-- Fungsi utama: teleport + kirim stats + mati
local function runCycle()
    local char = player.Character or player.CharacterAdded:Wait()
    local hrp = char:WaitForChild("HumanoidRootPart")

    -- teleport
    hrp.CFrame = CFrame.new(targetPos)
    print("Teleported to:", targetPos)

    -- kirim stats
    sendStats("teleport + mati")

    -- matiin karakter
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.Health = 0
        print("💀 Karakter dimatiin")
    end
end

-- Loop tiap 5 detik
while true do
    runCycle()
    task.wait(0.1)
end