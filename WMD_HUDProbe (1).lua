--[[
    WMD HUD Probe (passive, no hooks)
    1) Dumps the FishingHUD structure right now
    2) Records elements that move horizontally inside FishingHUD
    3) Records Visible changes
    4) Records the time of your taps / clicks
    Output: WMD_Dump/HUD.txt (saved every 5 seconds) or the console.
    Run it, cast, play one minigame to the end, then wait 6 seconds.
]]

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local LP = Players.LocalPlayer
local PG = LP:WaitForChild("PlayerGui")
local HUD = PG:FindFirstChild("FishingHUD")

pcall(function() makefolder("WMD_Dump") end)
local log, MAX = {}, 3500
local t0 = os.clock()
local function L(s)
    if #log < MAX then log[#log + 1] = string.format("[%6.2f] %s", os.clock() - t0, s) end
end

if not HUD then
    print("[PROBE] FishingHUD not found in PlayerGui.")
    for _, g in ipairs(PG:GetChildren()) do print(" -", g.Name, g.ClassName) end
    return
end

local function d(o)
    local t = o.ClassName .. "  " .. o:GetFullName():gsub("^.-FishingHUD", "FishingHUD")
    if o:IsA("GuiObject") then
        t ..= string.format("  | pos(%d,%d) size(%d,%d) vis=%s",
            o.AbsolutePosition.X, o.AbsolutePosition.Y, o.AbsoluteSize.X, o.AbsoluteSize.Y, tostring(o.Visible))
    end
    if o:IsA("TextLabel") or o:IsA("TextButton") then t ..= "  | text=" .. tostring(o.Text) end
    return t
end

-- 1) structure
L("=== FishingHUD STRUCTURE (Enabled=" .. tostring(HUD.Enabled) .. ") ===")
local objs = {}
for _, o in ipairs(HUD:GetDescendants()) do
    if not (o:IsA("Sound") or o:IsA("UIPadding") or o:IsA("UICorner") or o:IsA("UIStroke") or o:IsA("UIGradient")) then
        L(d(o))
    end
    if o:IsA("GuiObject") then
        objs[o] = {x = nil, n = 0}
        o:GetPropertyChangedSignal("Visible"):Connect(function()
            L("VIS     " .. o.Name .. " -> " .. tostring(o.Visible))
        end)
    end
end
L("=== END OF STRUCTURE ===")

-- 2) horizontal movement
task.spawn(function()
    while task.wait(0.1) do
        for o, info in pairs(objs) do
            if o.Parent and o.Visible then
                local x = math.floor(o.AbsolutePosition.X + o.AbsoluteSize.X / 2)
                if info.x and math.abs(x - info.x) >= 3 and info.n < 50 then
                    info.n += 1
                    L(string.format("MOVE    %s  centerX %d -> %d  (width %d)", o.Name, info.x, x, o.AbsoluteSize.X))
                end
                info.x = x
            end
        end
    end
end)

-- 3) user input
UIS.InputBegan:Connect(function(i)
    local ty = tostring(i.UserInputType):gsub("Enum.UserInputType.", "")
    if ty == "Touch" or ty == "MouseButton1" or ty == "Keyboard" then
        L(string.format("INPUT   %s %s at(%d,%d)", ty, ty == "Keyboard" and tostring(i.KeyCode) or "", i.Position.X, i.Position.Y))
    end
end)

-- save
local function flush()
    local text = table.concat(log, "\n")
    local ok = writefile and pcall(writefile, "WMD_Dump/HUD.txt", text)
    if not ok then print(text) end
end
task.spawn(function() while task.wait(5) do flush() end end)
print("[PROBE] recording. Cast & play one minigame, wait 6 seconds, then take WMD_Dump/HUD.txt")
