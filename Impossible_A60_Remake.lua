-- IMPOSSIBLE + A-60 (A-60 fixed 9s delay)
-- Remake by chu be te liet (merged, no-conflict)
-- A-60 WILL SPAWN every 9 seconds (pre-warning included)

if getgenv().IMPOSSIBLE_MERGED then return end
getgenv().IMPOSSIBLE_MERGED = true

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local StarterGui = game:GetService("StarterGui")
local Debris = game:GetService("Debris")

local LP = Players.LocalPlayer

-- notify helper
local function notify(t, m, d)
    pcall(function()
        StarterGui:SetCore("SendNotification", {
            Title = tostring(t),
            Text = tostring(m),
            Duration = d or 4
        })
    end)
end

notify("Impossible Remake", "Loading Impossible core...", 4)

-- load remote Impossible (best-effort, non-blocking)
task.spawn(function()
    local ok, err = pcall(function()
        loadstring(game:HttpGet(
            "https://raw.githubusercontent.com/lelele78/Securityproject/refs/heads/main/Impossible",
            true
        ))()
    end)
    if ok then
        notify("Impossible", "Impossible core loaded", 3)
        print("[IMPOSSIBLE] Core loaded")
    else
        notify("Impossible", "Failed to load Impossible core", 6)
        warn("[IMPOSSIBLE LOAD ERROR]", err)
    end
end)

-- A-60 config: fixed 9s delay
local A60 = {
    Enabled = true,
    URL = "https://raw.githubusercontent.com/Idk-lol2/a-60aa/refs/heads/main/---======%20a-60%20agresiv%20spawner%20======---.txt",
    WarningSound = "rbxassetid://78206015664727",
    MinDelay = 9,   -- fixed 9s
    MaxDelay = 9,   -- fixed 9s
    WarningTime = 4 -- seconds of pre-warning before spawn
}

-- returns true if any model looks like A-60
local function A60Exists()
    for _, m in ipairs(Workspace:GetDescendants()) do
        if m:IsA("Model") then
            local n = tostring(m.Name):lower()
            if n:find("a60") or n:find("a-60") then
                return true
            end
        end
    end
    return false
end

-- play warning sound (looped, cleaned up)
local function playWarning()
    pcall(function()
        local parent = Workspace
        -- try attach near player if possible
        if LP and LP.Character then
            local hrp = LP.Character:FindFirstChild("HumanoidRootPart") or LP.Character:FindFirstChild("Torso")
            if hrp then parent = hrp end
        end
        local s = Instance.new("Sound")
        s.Name = "A60_Warning"
        s.SoundId = A60.WarningSound
        s.Volume = 1.0
        s.Looped = true
        s.Parent = parent
        s:Play()
        Debris:AddItem(s, A60.WarningTime + 1)
    end)
end

-- spawn A-60 safely
local function spawnA60()
    if not A60.Enabled then return end
    if A60Exists() then
        print("[A-60] Skip spawn — already exists")
        return
    end

    -- play pre-warning
    playWarning()
    task.wait(A60.WarningTime)

    local ok, err = pcall(function()
        local body = game:HttpGet(A60.URL, true)
        if body and #body > 10 then
            local fn = loadstring(body)
            if fn then fn() end
        else
            error("A-60 URL returned empty/invalid body")
        end
    end)

    if ok then
        print("[A-60] Spawn attempted")
        -- small grace then attempt client-side patch if needed (non-invasive)
        task.wait(0.6)
        -- best-effort: search for newly spawned model and tag for client damage marker
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if obj and obj:IsA("Model") then
                local nm = tostring(obj.Name):lower()
                if nm:find("a60") or nm:find("a-60") then
                    -- attempt to add A60_Client_Damage NumberValue on parts
                    for _, part in ipairs(obj:GetDescendants()) do
                        if part:IsA("BasePart") then
                            local ok2 = pcall(function()
                                if not part:FindFirstChild("A60_Client_Damage") then
                                    local nv = Instance.new("NumberValue")
                                    nv.Name = "A60_Client_Damage"
                                    nv.Value = 130
                                    nv.Parent = part
                                end
                            end)
                        end
                    end
                    break
                end
            end
        end
    else
        warn("[A-60 spawn error] ", err)
    end
end

-- spawn loop (fixed 9s between spawns)
task.spawn(function()
    -- small initial wait so remote Impossible has time to init
    task.wait(2)

    math.randomseed(os.time() + tick())

    while A60.Enabled do
        local delayTime = math.random(A60.MinDelay, A60.MaxDelay)
        print("[A-60] Next spawn in", delayTime, "seconds")
        task.wait(delayTime)
        spawnA60()
    end
end)

notify("Impossible Remake", "Loaded (A-60 delay = 9s)", 4)
print("[SYSTEM] Merged script loaded. A-60 delay set to 9s.")
