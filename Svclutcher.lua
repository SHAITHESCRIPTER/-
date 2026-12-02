--[[ 😭svclutcher · compact ]]
print("[svclutcher] start")
if getgenv().SVC_UNLOAD then pcall(getgenv().SVC_UNLOAD) end

local P = game:GetService("Players")
local RS = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local TCS = game:GetService("TextChatService")
local L = game:GetService("Lighting")
local SG = game:GetService("StarterGui")
local TS = game:GetService("TeleportService")
local HS = game:GetService("HttpService")
local SS = game:GetService("SoundService")
local VU = game:GetService("VirtualUser")
local LP = P.LocalPlayer
local PRE = ";"
local flySpd = 55
local run

local function N(c, t, p) local o = Instance.new(c) for k, v in pairs(t) do o[k] = v end if p then o.Parent = p end return o end
local function H() local c = LP.Character return c and c:FindFirstChildOfClass("Humanoid") end
local function R() local c = LP.Character return c and c:FindFirstChild("HumanoidRootPart") end
local function BP() return LP:FindFirstChildOfClass("Backpack") end
local function find(s)
    if not s then return end
    s = s:lower()
    for _, p in ipairs(P:GetPlayers()) do
        if p ~= LP and (p.Name:lower():sub(1, #s) == s or p.DisplayName:lower():sub(1, #s) == s) then return p end
    end
end

local conns = {}
local function T(c) conns[#conns + 1] = c return c end

local reg, cats = {}, { "move", "tp", "char", "vis", "util", "chat" }
local function C(cat, name, desc, fn, al)
    local e = { cat = cat, name = name, desc = desc, run = fn }
    reg[name] = e
    cats[cat] = cats[cat] or {}
    table.insert(cats[cat], name)
    for _, a in ipairs(al or {}) do reg[a] = e end
end

local ok, err = pcall(function()

    -- gui -------------------------------------------------------------
    local par
    pcall(function() par = gethui and gethui() end)
    if not par then pcall(function() par = game:GetService("CoreGui") end) end
    local gui = N("ScreenGui", { Name = "svc", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 999999 })
    if not (par and pcall(function() gui.Parent = par end)) then
        gui.Parent = LP:WaitForChild("PlayerGui", 10)
    end

    local A, B, TX, DM = Color3.fromRGB(214, 48, 235), Color3.fromRGB(255, 62, 165), Color3.fromRGB(238, 234, 248), Color3.fromRGB(150, 142, 168)

    local panel = N("Frame", { Size = UDim2.fromOffset(320, 380), Position = UDim2.new(0, 12, 0, 50), BackgroundColor3 = Color3.fromRGB(14, 12, 20), BackgroundTransparency = 0.05, BorderSizePixel = 0 }, gui)
    N("UICorner", { CornerRadius = UDim.new(0, 10) }, panel)
    N("UIStroke", { Color = A, Transparency = 0.4, Thickness = 1.4 }, panel)

    local head = N("Frame", { Size = UDim2.new(1, 0, 0, 38), BackgroundColor3 = Color3.fromRGB(24, 19, 34), BorderSizePixel = 0 }, panel)
    N("UICorner", { CornerRadius = UDim.new(0, 10) }, head)
    N("TextLabel", { Size = UDim2.new(1, -80, 1, 0), Position = UDim2.fromOffset(10, 0), BackgroundTransparency = 1, Text = "😭 svclutcher", Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = TX, TextXAlignment = Enum.TextXAlignment.Left }, head)
    local close = N("TextButton", { Size = UDim2.fromOffset(30, 26), Position = UDim2.new(1, -36, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5), BackgroundColor3 = Color3.fromRGB(34, 27, 48), BorderSizePixel = 0, Text = "✕", Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = B, AutoButtonColor = false }, head)
    N("UICorner", { CornerRadius = UDim.new(0, 6) }, close)

    local search = N("TextBox", { Size = UDim2.new(1, -16, 0, 30), Position = UDim2.fromOffset(8, 44), BackgroundColor3 = Color3.fromRGB(24, 19, 34), BorderSizePixel = 0, Font = Enum.Font.Code, TextSize = 12, TextColor3 = TX, PlaceholderText = "search...", PlaceholderColor3 = DM, Text = "", ClearTextOnFocus = false }, panel)
    N("UICorner", { CornerRadius = UDim.new(0, 6) }, search)
    N("UIPadding", { PaddingLeft = UDim.new(0, 8) }, search)

    local list = N("ScrollingFrame", { Size = UDim2.new(1, -16, 1, -172), Position = UDim2.fromOffset(8, 80), BackgroundTransparency = 1, BorderSizePixel = 0, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 3, ScrollBarImageColor3 = A }, panel)
    N("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }, list)

    local status = N("TextLabel", { Size = UDim2.new(1, -16, 0, 24), Position = UDim2.new(0, 8, 1, -60), BackgroundColor3 = Color3.fromRGB(24, 19, 34), BackgroundTransparency = 0.4, BorderSizePixel = 0, Font = Enum.Font.Code, TextSize = 11, TextColor3 = DM, Text = "ready", TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true }, panel)
    N("UICorner", { CornerRadius = UDim.new(0, 6) }, status)
    N("UIPadding", { PaddingLeft = UDim.new(0, 6) }, status)

    local input = N("TextBox", { Size = UDim2.new(1, -16, 0, 28), Position = UDim2.new(0, 8, 1, -32), BackgroundColor3 = Color3.fromRGB(24, 19, 34), BorderSizePixel = 0, Font = Enum.Font.Code, TextSize = 12, TextColor3 = TX, Text = "", ClearTextOnFocus = false, PlaceholderText = PRE .. "command...", PlaceholderColor3 = DM }, panel)
    N("UICorner", { CornerRadius = UDim.new(0, 6) }, input)
    N("UIPadding", { PaddingLeft = UDim.new(0, 8) }, input)

    local token = 0
    local function log(m, good)
        token += 1
        local mine = token
        status.Text = tostring(m)
        status.TextColor3 = good == true and Color3.fromRGB(120, 245, 170) or (good == false and Color3.fromRGB(255, 110, 140) or DM)
        task.delay(6, function() if token == mine then status.Text = "ready" status.TextColor3 = DM end end)
    end
    gui:SetAttribute("log", true)
    getgenv().SVC_LOG = log

    -- drag ------------------------------------------------------------
    local function drag(h, tgt)
        local held, o, f
        h.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then held, o, f = i, tgt.Position, i.Position end end)
        UIS.InputChanged:Connect(function(i) if not held or i ~= held then return end local d = i.Position - f tgt.Position = UDim2.new(o.X.Scale, o.X.Offset + d.X, o.Y.Scale, o.Y.Offset + d.Y) end)
        UIS.InputEnded:Connect(function(i) if held and i == held then held = nil end end)
    end
    drag(head, panel)

    local fab = N("TextButton", { Size = UDim2.fromOffset(44, 44), Position = UDim2.new(1, -58, 0.5, -22), BackgroundColor3 = Color3.fromRGB(24, 19, 34), BorderSizePixel = 0, Text = "😭", TextSize = 18, AutoButtonColor = false }, gui)
    N("UICorner", { CornerRadius = UDim.new(1, 0) }, fab)
    N("UIStroke", { Color = A, Transparency = 0.3, Thickness = 1.5 }, fab)
    close.MouseButton1Click:Connect(function() panel.Visible = false end)
    fab.MouseButton1Click:Connect(function() panel.Visible = not panel.Visible end)
    drag(fab, fab)

    -- move core ------------------------------------------------------
    local loop = {}
    local function stopLoop()
        if loop.c then loop.c:Disconnect() loop.c = nil end
        if loop.h and loop.h.Parent then pcall(function() loop.h.PlatformStand = false loop.h.AutoRotate = true end) end
        local was = loop.n
        loop.h, loop.r, loop.n = nil, nil, nil
        return was
    end
    local function startLoop(n, fn)
        stopLoop()
        local c = LP.Character
        local h = c and c:FindFirstChildOfClass("Humanoid")
        local r = c and c:FindFirstChild("HumanoidRootPart")
        if not (h and r) then return false end
        loop.h, loop.r, loop.n = h, r, n
        r.Anchored = false
        h.PlatformStand = true
        h.AutoRotate = false
        loop.c = T(RS.RenderStepped:Connect(function(dt)
            if not (loop.r and loop.r.Parent) then stopLoop() return end
            if not pcall(fn, dt, loop.r) then stopLoop() return end
            loop.r.AssemblyLinearVelocity = Vector3.zero
        end))
        return true
    end

    local ctrl
    local function refreshCtrl()
        pcall(function()
            local ps = LP:FindFirstChild("PlayerScripts")
            local pm = ps and ps:FindFirstChild("PlayerModule")
            if pm then ctrl = pm:GetControls() end
        end)
    end
    refreshCtrl()

    local function stickVec()
        local pg = LP:FindFirstChild("PlayerGui")
        local tg = pg and pg:FindFirstChild("TouchGui")
        local f = tg and tg:FindFirstChild("TouchControlFrame")
        local s = f and f:FindFirstChild("Thumbstick")
        local k = s and s:FindFirstChild("ThumbstickFrame")
        if not (s and k) then return nil end
        local rad = s.AbsoluteSize.X / 2
        if rad <= 0 then return nil end
        local off = (k.AbsolutePosition + k.AbsoluteSize / 2) - (s.AbsolutePosition + s.AbsoluteSize / 2)
        if off.Magnitude < 2 then return Vector3.zero end
        local v = off / rad
        if v.Magnitude > 1 then v = v.Unit end
        return Vector3.new(v.X, 0, -v.Y)
    end

    local function readMove()
        if ctrl then
            local ok2, v = pcall(function() return ctrl:GetMoveVector() end)
            if ok2 and typeof(v) == "Vector3" and v.Magnitude > 0.02 then return v end
        end
        local h = H()
        if h then
            local d = h.MoveDirection
            if d.Magnitude > 0.02 then
                local cam = workspace.CurrentCamera
                return Vector3.new(d:Dot(cam.CFrame.RightVector), 0, -d:Dot(cam.CFrame.LookVector))
            end
        end
        return stickVec() or Vector3.zero
    end

    local vert, asc = 0, 0
    local function vbtn(txt, y, col, set)
        local b = N("TextButton", { Size = UDim2.fromOffset(46, 46), Position = UDim2.new(1, -68, 1, y), AnchorPoint = Vector2.new(0, 1), BackgroundColor3 = Color3.fromRGB(24, 19, 34), BorderSizePixel = 0, Text = txt, Font = Enum.Font.GothamBold, TextSize = 15, TextColor3 = col, AutoButtonColor = false, Visible = false }, gui)
        N("UICorner", { CornerRadius = UDim.new(1, 0) }, b)
        N("UIStroke", { Color = col, Transparency = 0.4, Thickness = 1.3 }, b)
        if set then
            b.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.Touch then set(true) end end)
            b.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.Touch then set(false) end end)
        end
        return b
    end
    local dn = vbtn("▼", -150, TX, function(on) vert = on and -1 or 0 end)
    local st = vbtn("✕", -204, B, function(on) if on then stopLoop() dn.Visible = false st.Visible = false log("fly off") end end)
    T(UIS.JumpRequest:Connect(function() if loop.n == "fly" then asc = os.clock() + 0.3 end end))

    -- commands -------------------------------------------------------
    C("move", "fly", "toggle fly", function()
        if loop.n == "fly" then stopLoop() dn.Visible, st.Visible = false, false return "fly off" end
        refreshCtrl()
        local ok2 = startLoop("fly", function(dt, r)
            local cam = workspace.CurrentCamera
            local mv = readMove()
            local kx, kz = 0, 0
            if UIS:IsKeyDown(Enum.KeyCode.W) then kz += 1 end
            if UIS:IsKeyDown(Enum.KeyCode.S) then kz -= 1 end
            if UIS:IsKeyDown(Enum.KeyCode.A) then kx -= 1 end
            if UIS:IsKeyDown(Enum.KeyCode.D) then kx += 1 end
            local dir = cam.CFrame.LookVector * (-mv.Z + kz) + cam.CFrame.RightVector * (mv.X + kx)
            if UIS:IsKeyDown(Enum.KeyCode.Space) or os.clock() < asc then dir += Vector3.yAxis end
            dir += Vector3.yAxis * vert
            if dir.Magnitude > 1 then dir = dir.Unit end
            r.CFrame = CFrame.new(r.Position + dir * flySpd * dt) * cam.CFrame.Rotation
        end)
        if not ok2 then return "no character" end
        dn.Visible, st.Visible = true, true
        return "fly on"
    end, { "f" })

    C("move", "fs", "fly speed <n>", function(a) flySpd = tonumber(a[1]) or 55 return "speed " .. flySpd end)
    C("move", "fling", "fling yourself", function() local r = R() if not r then return "no char" end r.AssemblyAngularVelocity = Vector3.new(0, 60000, 0) r.AssemblyLinearVelocity = Vector3.new(0, 90, 0) return "flung" end)
    C("move", "launch", "launch <n>", function(a) local r = R() if not r then return "no char" end r.AssemblyLinearVelocity = Vector3.yAxis * (tonumber(a[1]) or 300) return "launched" end)
    C("move", "dash", "dash forward", function() local r = R() if not r then return "no char" end r.AssemblyLinearVelocity = workspace.CurrentCamera.CFrame.LookVector * 250 return "dashed" end)
    C("move", "up", "up <n>", function(a) local r = R() if not r then return "no char" end r.CFrame = r.CFrame + Vector3.yAxis * (tonumber(a[1]) or 10) return "up" end)
    C("move", "down", "down <n>", function(a) local r = R() if not r then return "no char" end r.CFrame = r.CFrame - Vector3.yAxis * (tonumber(a[1]) or 10) return "down" end)
    C("move", "unstuck", "pop up", function() local r = R() if not r then return "no char" end r.CFrame = r.CFrame + Vector3.yAxis * 8 return "unstuck" end)
    C("move", "void", "tp below world", function() local r = R() if not r then return "no char" end r.CFrame = CFrame.new(r.Position.X, -500, r.Position.Z) return "void" end)
    C("move", "skytp", "tp above world", function() local r = R() if not r then return "no char" end r.CFrame = CFrame.new(r.Position.X, 600, r.Position.Z) return "high" end)
    C("move", "ground", "snap to floor", function()
        local r = R() if not r then return "no char" end
        local rp = RaycastParams.new() rp.FilterDescendantsInstances = { LP.Character }
        local hit = workspace:Raycast(r.Position, Vector3.new(0, -2000, 0), rp)
        if not hit then return "no floor" end
        r.CFrame = CFrame.new(hit.Position + Vector3.new(0, 3, 0)) return "grounded"
    end)
    C("move", "roof", "snap to ceiling", function()
        local r = R() if not r then return "no char" end
        local rp = RaycastParams.new() rp.FilterDescendantsInstances = { LP.Character }
        local hit = workspace:Raycast(r.Position, Vector3.new(0, 2000, 0), rp)
        if not hit then return "no roof" end
        r.CFrame = CFrame.new(hit.Position - Vector3.new(0, 3, 0)) return "roof"
    end)
    C("move", "ice", "zero friction", function()
        local c = LP.Character if not c then return "no char" end
        for _, p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") then p.CustomPhysicalProperties = PhysicalProperties.new(0.7, 0, 0.5, 1, 1) end end
        return "ice"
    end)
    C("move", "noclip", "toggle noclip", function()
        if loop.nc then loop.nc:Disconnect() loop.nc = nil return "off" end
        loop.nc = T(RS.Stepped:Connect(function()
            local c = LP.Character if not c then return end
            for _, p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide = false end end
        end)) return "noclip on"
    end, { "nc" })
    C("move", "speed", "walkspeed <n>", function(a) local h = H() if h then h.WalkSpeed = tonumber(a[1]) or 16 end return "speed" end, { "ws" })
    C("move", "jump", "jump power <n>", function(a) local h = H() if h then h.UseJumpPower = true h.JumpPower = tonumber(a[1]) or 50 end return "jump" end, { "jp" })
    C("move", "gravity", "gravity <n>", function(a) workspace.Gravity = tonumber(a[1]) or 196.2 return "gravity" end)
    C("move", "nofall", "stop falling", function()
        if loop.nf then loop.nf:Disconnect() loop.nf = nil return "off" end
        loop.nf = T(RS.Heartbeat:Connect(function()
            local r = R() if not r then return end
            local v = r.AssemblyLinearVelocity
            if v.Y < 0 then r.AssemblyLinearVelocity = Vector3.new(v.X, 0, v.Z) end
        end)) return "nofall on"
    end)
    C("move", "infjump", "infinite jump", function()
        if loop.ij then loop.ij:Disconnect() loop.ij = nil return "off" end
        loop.ij = T(UIS.JumpRequest:Connect(function() local h = H() if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end end))
        return "infjump on"
    end, { "ij" })
    C("move", "hover", "lock height", function()
        if loop.n == "hover" then stopLoop() return "off" end
        local r0 = R() if not r0 then return "no char" end
        local y = r0.Position.Y
        return startLoop("hover", function(_, r) r.CFrame = CFrame.new(r.Position.X, y, r.Position.Z) * r.CFrame.Rotation end) and "hover on" or "no char"
    end)
    C("move", "spin", "spin", function()
        if loop.n == "spin" then stopLoop() return "off" end
        return startLoop("spin", function(dt, r) r.CFrame = r.CFrame * CFrame.Angles(0, math.rad(180) * dt, 0) end) and "spin on" or "no char"
    end)
    C("move", "follow", "follow <player>", function(a)
        local p = find(a[1]) if not p then return "not found" end
        if loop.n == "follow" then stopLoop() return "off" end
        return startLoop("follow", function(_, r)
            local t = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
            if t then r.CFrame = t.CFrame * CFrame.new(0, 0, 4) end
        end) and ("following " .. p.Name) or "no char"
    end)
    C("move", "orbit", "orbit <player>", function(a)
        local p = find(a[1]) if not p then return "not found" end
        if loop.n == "orbit" then stopLoop() return "off" end
        local ang = 0
        return startLoop("orbit", function(dt, r)
            local t = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
            if t then ang += dt * 1.6 r.CFrame = t.CFrame * CFrame.new(math.cos(ang) * 9, 2, math.sin(ang) * 9) end
        end) and ("orbiting " .. p.Name) or "no char"
    end)
    C("move", "stop", "stop movement", function() local w = stopLoop() dn.Visible, st.Visible = false, false return w and ("stopped " .. w) or "idle" end, { "sm" })
    C("move", "antiafk", "prevent idle kick", function()
        if loop.af then loop.af:Disconnect() loop.af = nil return "off" end
        loop.af = T(LP.Idled:Connect(function() VU:CaptureController() VU:ClickButton2(Vector2.zero) end))
        return "antiafk on"
    end)

    C("tp", "taptp", "tap world to tp", function()
        if loop.tp then loop.tp:Disconnect() loop.tp = nil return "off" end
        loop.tp = T(UIS.TouchTap:Connect(function(pos, busy)
            if busy then return end
            local cam = workspace.CurrentCamera
            local ray = cam:ViewportPointToRay(pos.X, pos.Y)
            local rp = RaycastParams.new() rp.FilterDescendantsInstances = { LP.Character }
            local hit = workspace:Raycast(ray.Origin, ray.Direction * 3000, rp)
            local r = R()
            if hit and r then r.CFrame = CFrame.new(hit.Position + Vector3.new(0, 3, 0)) end
        end)) return "taptp on"
    end)
    C("tp", "tp", "tp <player|x,y,z>", function(a)
        local r = R() if not r then return "no char" end
        local x, y, z = (a[1] or ""):match("^(-?[%d.]+),(-?[%d.]+),(-?[%d.]+)$")
        if x then r.CFrame = CFrame.new(tonumber(x), tonumber(y), tonumber(z)) return "tp'd" end
        local p = find(a[1]) if not p then return "not found" end
        local t = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
        if not t then return "no target" end
        r.CFrame = t.CFrame * CFrame.new(0, 0, 3.5) return "tp'd"
    end, { "to" })
    C("tp", "back", "return to last spot", function() local r = R() if not r or not loop.last then return "nothing" end r.CFrame = loop.last return "back" end)
    C("tp", "rtp", "random tp", function()
        local r = R() if not r then return "no char" end
        loop.last = r.CFrame
        local a = math.random() * math.pi * 2
        r.CFrame = r.CFrame + Vector3.new(math.cos(a) * 60, 25, math.sin(a) * 60) return "rtp"
    end)
    C("tp", "tpnearest", "tp to nearest", function()
        local r = R() if not r then return "no char" end
        local best, bd = nil, math.huge
        for _, p in ipairs(P:GetPlayers()) do
            local t = p ~= LP and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
            if t then local d = (t.Position - r.Position).Magnitude if d < bd then best, bd = t, d end end
        end
        if not best then return "nobody" end
        r.CFrame = best.CFrame * CFrame.new(0, 0, 3.5) return "nearest"
    end)
    C("tp", "bring", "bring <player>", function(a)
        local p = find(a[1]) if not p then return "not found" end
        local t = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
        local r = R() if not (t and r) then return "missing" end
        t.CFrame = r.CFrame * CFrame.new(0, 0, -3) return "brought"
    end)
    C("tp", "bringall", "bring everyone", function()
        local r = R() if not r then return "no char" end
        local n = 0
        for _, p in ipairs(P:GetPlayers()) do
            local t = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
            if p ~= LP and t then t.CFrame = r.CFrame * CFrame.new(math.random(-6, 6), 0, math.random(-6, 6)) n += 1 end
        end
        return "brought " .. n
    end, { "ba" })
    C("tp", "spectate", "spectate <player>", function(a)
        local p = find(a[1]) if not p then return "not found" end
        local h = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
        if not h then return "no humanoid" end
        workspace.CurrentCamera.CameraSubject = h return "spectating"
    end, { "spec" })
    C("tp", "unspectate", "stop spectating", function() local h = H() if h then workspace.CurrentCamera.CameraSubject = h end return "stopped" end)
    C("tp", "copypos", "copy position", function()
        local r = R() if not r then return "no char" end
        local s = ("%.1f,%.1f,%.1f"):format(r.Position.X, r.Position.Y, r.Position.Z)
        if setclipboard then pcall(setclipboard, s) end return s
    end)
    C("tp", "tppart", "tp to part <name>", function(a)
        local q = (a[1] or ""):lower() if q == "" then return "name?" end
        local r = R() if not r then return "no char" end
        local n = 0
        for _, d in ipairs(workspace:GetDescendants()) do
            if d:IsA("BasePart") and d.Name:lower():find(q, 1, true) then r.CFrame = d.CFrame + Vector3.yAxis * 3 return "tp'd" end
            n += 1 if n > 40000 then break end
        end
        return "no part"
    end)

    C("char", "god", "client god", function()
        if loop.gd then loop.gd:Disconnect() loop.gd = nil return "off" end
        loop.gd = T(RS.Heartbeat:Connect(function() local h = H() if h then h.MaxHealth = math.huge h.Health = math.huge end end))
        return "god on"
    end)
    C("char", "heal", "full heal", function() local h = H() if h then h.Health = h.MaxHealth end return "healed" end)
    C("char", "kill", "kill yourself", function() local h = H() if h then h.Health = 0 end return "killed" end)
    C("char", "health", "health <n>", function(a) local h = H() if h then h.Health = tonumber(a[1]) or h.MaxHealth end return "set" end)
    C("char", "invis", "toggle invisibility", function()
        local c = LP.Character if not c then return "no char" end
        local on = not (loop.iv or false) loop.iv = on
        for _, p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") or p:IsA("Decal") then p.LocalTransparencyModifier = on and 1 or 0 end end
        return on and "invisible" or "visible"
    end)
    C("char", "glass", "translucent body", function()
        local c = LP.Character if not c then return "no char" end
        local on = not (loop.gl or false) loop.gl = on
        for _, p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") then p.Transparency = on and 0.6 or 0 end end
        return on and "glass" or "solid"
    end)
    C("char", "neon", "neon body", function()
        local c = LP.Character if not c then return "no char" end
        local on = not (loop.ne or false) loop.ne = on
        for _, p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") then p.Material = on and Enum.Material.Neon or Enum.Material.Plastic end end
        return on and "neon" or "normal"
    end)
    C("char", "block", "anchor yourself", function()
        local c = LP.Character if not c then return "no char" end
        local on = not (loop.bk or false) loop.bk = on
        for _, p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") then p.Anchored = on end end
        return on and "blocked" or "free"
    end, { "anchor" })
    C("char", "size", "resize <n>", function(a) local c = LP.Character if not c then return "no char" end return pcall(function() c:ScaleTo(tonumber(a[1]) or 1) end) and "resized" or "r15 only" end)
    C("char", "headsize", "head size <n>", function(a)
        local c = LP.Character local hd = c and c:FindFirstChild("Head")
        if not hd then return "no head" end
        local n = tonumber(a[1]) or 2 hd.Size = Vector3.new(n, n, n) return "head"
    end)
    C("char", "color", "body color r,g,b", function(a)
        local r, g, b = (a[1] or "255,255,255"):match("(%d+),(%d+),(%d+)")
        if not r then return "r,g,b" end
        local c = LP.Character if not c then return "no char" end
        for _, p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") then p.Color = Color3.fromRGB(tonumber(r), tonumber(g), tonumber(b)) end end
        return "colored"
    end)
    C("char", "trail", "toggle trail", function()
        local r = R() if not r then return "no char" end
        local o = r:FindFirstChild("svt") if o then o:Destroy() return "off" end
        local f = N("Folder", { Name = "svt" }, r)
        local a0 = N("Attachment", { Position = Vector3.new(0, 1.5, 0) }, f)
        local a1 = N("Attachment", { Position = Vector3.new(0, -1.5, 0) }, f)
        N("Trail", { Attachment0 = a0, Attachment1 = a1, Color = ColorSequence.new(A, B), Lifetime = 0.35, FaceCamera = true }, f)
        return "trail on"
    end)
    C("char", "light", "flashlight", function()
        local r = R() if not r then return "no char" end
        local o = r:FindFirstChild("svl") if o then o:Destroy() return "off" end
        N("SpotLight", { Name = "svl", Range = 90, Brightness = 3, Angle = 70 }, r) return "on"
    end)
    C("char", "fire", "fire on you", function()
        local r = R() if not r then return "no char" end
        local o = r:FindFirstChild("svf") if o then o:Destroy() return "off" end
        N("Fire", { Name = "svf", Size = 8 }, r) return "on"
    end)
    C("char", "sit", "sit", function() local h = H() if h then h.Sit = true end return "sit" end)
    C("char", "stand", "stand", function() local h = H() if h then h.Sit = false h.Jump = true end return "stand" end)
    C("char", "dance", "dance", function()
        local c = LP.Character local an = c and c:FindFirstChild("Animate")
        local ev = an and an:FindFirstChild("playEmote")
        if ev then ev:Fire("dance") return "dance" end return "no emote"
    end)
    C("char", "btools", "btools (r6)", function()
        local bp = BP() if not bp then return "no pack" end
        for _, n in ipairs({ "Grab", "Clone", "Hammer" }) do local b = N("HopperBin", { BinType = Enum.BinType[n] }, bp) b.Name = n end
        return "btools"
    end)
    C("char", "cleartools", "clear backpack", function()
        local bp = BP() if not bp then return "no pack" end
        local n = 0
        for _, t in ipairs(bp:GetChildren()) do if t:IsA("Tool") or t:IsA("HopperBin") then t:Destroy() n += 1 end end
        return "removed " .. n
    end, { "rmtools" })

    C("vis", "esp", "player highlight", function()
        loop.es = not loop.es
        for _, p in ipairs(P:GetPlayers()) do
            local old = workspace.CurrentCamera:FindFirstChild(p.Name .. "_hl")
            if old then old:Destroy() end
            if loop.es and p ~= LP and p.Character then
                N("Highlight", { Name = p.Name .. "_hl", Adornee = p.Character, FillColor = B, OutlineColor = A, FillTransparency = 0.65 }, workspace.CurrentCamera)
            end
        end
        return loop.es and "esp on" or "esp off"
    end)
    C("vis", "fullbright", "toggle fullbright", function()
        if loop.fb then L.Brightness, L.ClockTime, L.Ambient = loop.fb[1], loop.fb[2], loop.fb[3] loop.fb = nil return "off" end
        loop.fb = { L.Brightness, L.ClockTime, L.Ambient }
        L.Brightness, L.ClockTime, L.Ambient = 3, 12, Color3.new(1, 1, 1) return "on"
    end, { "fb" })
    C("vis", "time", "time of day <n>", function(a) L.ClockTime = tonumber(a[1]) or 12 return "time" end)
    C("vis", "fog", "fog end <n>", function(a) L.FogEnd = tonumber(a[1]) or 1000 return "fog" end)
    C("vis", "nofog", "clear fog", function() L.FogEnd = 1e9 return "cleared" end)
    C("vis", "nv", "night vision", function()
        local o = L:FindFirstChild("svnv") if o then o:Destroy() return "off" end
        N("ColorCorrectionEffect", { Name = "svnv", Brightness = 0.15, Contrast = 0.2, TintColor = Color3.fromRGB(180, 255, 190) }, L) return "on"
    end)
    C("vis", "xray", "toggle xray", function()
        loop.xr = not loop.xr
        if loop.xr then
            loop.xc = {}
            for _, p in ipairs(workspace:GetDescendants()) do
                if p:IsA("BasePart") and p.Transparency < 0.9 then loop.xc[p] = p.Transparency p.Transparency = 0.75 end
            end
            return "xray on"
        end
        for p, t in pairs(loop.xc or {}) do if p.Parent then p.Transparency = t end end
        loop.xc = {} return "xray off"
    end)
    C("vis", "nosky", "remove sky", function()
        local s = L:FindFirstChildOfClass("Sky")
        if not s then return "no sky" end
        if loop.sk then loop.sk.Parent = L loop.sk = nil return "back" end
        loop.sk = s s.Parent = nil return "removed"
    end)
    C("vis", "nofx", "strip post fx", function()
        local n = 0
        for _, o in ipairs(L:GetChildren()) do if o:IsA("PostEffect") or o:IsA("Atmosphere") then o:Destroy() n += 1 end end
        return "removed " .. n
    end)
    C("vis", "blur", "blur <n>", function(a)
        local o = L:FindFirstChild("svblur") if o then o:Destroy() return "off" end
        N("BlurEffect", { Name = "svblur", Size = tonumber(a[1]) or 12 }, L) return "on"
    end)
    C("vis", "crosshair", "crosshair", function()
        local o = gui:FindFirstChild("svch") if o then o:Destroy() return "off" end
        local f = N("Frame", { Name = "svch", Size = UDim2.fromOffset(14, 2), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundColor3 = B, BorderSizePixel = 0 }, gui)
        N("Frame", { Size = UDim2.fromOffset(2, 14), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundColor3 = B, BorderSizePixel = 0 }, f)
        return "on"
    end, { "ch" })
    C("vis", "hideui", "toggle core ui", function()
        loop.hd = not loop.hd
        for _, e in ipairs(Enum.CoreGuiType:GetEnumItems()) do pcall(SG.SetCoreGuiEnabled, SG, e, not loop.hd) end
        return loop.hd and "hidden" or "shown"
    end, { "hud" })

    C("util", "players", "list players", function()
        local n = 0
        for _, p in ipairs(P:GetPlayers()) do if p ~= LP then log(p.Name .. " | " .. p.DisplayName) n += 1 end end
        return n .. " others"
    end)
    C("util", "whois", "info <player>", function(a)
        local p = find(a[1]) if not p then return "not found" end
        log(p.Name .. " | " .. p.DisplayName .. " | " .. p.UserId, true) return nil
    end)
    C("util", "stats", "performance", function()
        local ok2, mem = pcall(function() return game:GetService("Stats"):GetTotalMemoryUsageMb() end)
        log("mem " .. (ok2 and math.floor(mem) or "?") .. "mb", true) return nil
    end)
    C("util", "inspect", "inspect centre", function()
        local cam = workspace.CurrentCamera
        local v = cam.ViewportSize / 2
        local hit = workspace:Raycast(cam:ViewportPointToRay(v.X, v.Y).Origin, cam.CFrame.LookVector * 5000)
        if not hit then return "nothing" end
        log(hit.Instance:GetFullName(), true) return nil
    end)
    C("util", "run", "run lua <code>", function(a)
        local code = table.concat(a, " ")
        if code == "" then return "code?" end
        local fn = loadstring or load
        if not fn then return "no loadstring" end
        local ch, e = fn(code)
        if not ch then return tostring(e) end
        local ok2, r = pcall(ch) return ok2 and ("ok " .. tostring(r)) or tostring(r)
    end, { "exec" })
    C("util", "copyid", "copy job id", function() if setclipboard then pcall(setclipboard, game.JobId) end return game.JobId end)
    C("util", "jobid", "job id", function() return game.JobId end)
    C("util", "rejoin", "rejoin", function() task.spawn(function() pcall(TS.TeleportTo, TS, game.PlaceId, LP) end) return "rejoining" end, { "rj" })
    C("util", "reset", "respawn", function() local h = H() if h then h.Health = 0 end return "respawning" end)
    C("util", "ping", "ping", function()
        local ok2, v = pcall(function() return game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValueString() end)
        return ok2 and v or "?"
    end)
    C("util", "volume", "volume 0-1", function(a) SS.Volume = math.clamp(tonumber(a[1]) or 0.5, 0, 1) return "volume" end)
    C("util", "mute", "mute audio", function() SS.Volume = 0 return "muted" end)
    C("util", "autoclick", "autoclick", function()
        if loop.ac then loop.ac = false return "off" end
        loop.ac = true
        task.spawn(function()
            while loop.ac do
                local c = LP.Character local t = c and c:FindFirstChildOfClass("Tool")
                if t then pcall(function() t:Activate() end) end
                task.wait(0.1)
            end
        end) return "on"
    end, { "ac" })
    C("util", "hide", "hide <player>", function(a)
        local p = find(a[1]) if not p then return "not found" end
        if p.Character then for _, d in ipairs(p.Character:GetDescendants()) do if d:IsA("BasePart") then d.LocalTransparencyModifier = 1 end end end
        return "hid"
    end)
    C("util", "show", "show <player>", function(a)
        local p = find(a[1]) if not p then return "not found" end
        if p.Character then for _, d in ipairs(p.Character:GetDescendants()) do if d:IsA("BasePart") then d.LocalTransparencyModifier = 0 end end end
        return "showed"
    end)
    C("util", "notify", "notify <text>", function(a)
        local m = table.concat(a, " ")
        if m == "" then return "text?" end
        pcall(SG.SetCore, SG, "SendNotification", { Title = "😭svc", Text = m, Duration = 3 }) return "sent"
    end)
    C("util", "clear", "clear log", function() status.Text = "ready" status.TextColor3 = DM return nil end)
    C("util", "unload", "remove hub", function() task.spawn(function() getgenv().SVC_UNLOAD() end) return "bye" end)

    C("chat", "say", "say <text>", function(a)
        local m = table.concat(a, " ")
        if m == "" then return "text?" end
        local ch = TCS:FindFirstChild("TextChannels")
        local g = ch and ch:FindFirstChild("RBXGeneral")
        if g then pcall(function() g:SendAsync(m) end) return "sent" end
        return "no chat"
    end)
    C("chat", "tag", "chat tag", function() loop.tg = not (loop.tg ~= false) return loop.tg and "tag on" or "tag off" end)

    -- runner ---------------------------------------------------------
    run = function(text)
        text = text:gsub("^%s+", ""):gsub("^" .. PRE:gsub("%p", "%%%0"), "")
        if text == "" then return end
        local parts = {}
        for w in text:gmatch("%S+") do parts[#parts + 1] = w end
        local e = reg[(parts[1] or ""):lower()]
        if not e then return log("unknown: " .. (parts[1] or ""), false) end
        local args = {}
        for i = 2, #parts do args[#args + 1] = parts[i] end
        local ok2, out = pcall(e.run, args)
        if not ok2 then return log("✗ " .. tostring(out), false) end
        if type(out) == "string" then log(out, true) end
    end
    getgenv().SVC_RUN = run

    local function build(filter)
        for _, c in ipairs(list:GetChildren()) do if c:IsA("TextButton") or c:IsA("TextLabel") then c:Destroy() end end
        filter = (filter or ""):lower()
        for _, cat in ipairs(cats) do
            local names = cats[cat] or {}
            local shown = {}
            for _, n in ipairs(names) do
                local e = reg[n]
                if filter == "" or n:find(filter, 1, true) or e.desc:lower():find(filter, 1, true) then shown[#shown + 1] = n end
            end
            if #shown > 0 then
                N("TextLabel", { Size = UDim2.new(1, 0, 0, 14), BackgroundTransparency = 1, Text = cat:upper(), Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = A, TextXAlignment = Enum.TextXAlignment.Left }, list)
                for _, n in ipairs(shown) do
                    local e = reg[n]
                    local row = N("TextButton", { Size = UDim2.new(1, 0, 0, 32), BackgroundColor3 = Color3.fromRGB(24, 19, 34), BackgroundTransparency = 0.35, BorderSizePixel = 0, Text = "", AutoButtonColor = false }, list)
                    N("UICorner", { CornerRadius = UDim.new(0, 5) }, row)
                    N("TextLabel", { Size = UDim2.new(1, -12, 0, 14), Position = UDim2.fromOffset(7, 2), BackgroundTransparency = 1, Text = n, Font = Enum.Font.Code, TextSize = 12, TextColor3 = TX, TextXAlignment = Enum.TextXAlignment.Left }, row)
                    N("TextLabel", { Size = UDim2.new(1, -12, 0, 11), Position = UDim2.fromOffset(7, 17), BackgroundTransparency = 1, Text = e.desc, Font = Enum.Font.Code, TextSize = 10, TextColor3 = DM, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, row)
                    row.MouseButton1Click:Connect(function()
                        if e.desc:find("<") then input.Text = PRE .. n .. " " input:CaptureFocus() else run(n) end
                    end)
                end
            end
        end
    end
    search:GetPropertyChangedSignal("Text"):Connect(function() build(search.Text) end)
    input.FocusLost:Connect(function(enter) if enter then local t = input.Text input.Text = "" if t ~= "" then run(t) end end end)
    build("")

    -- chat commands --------------------------------------------------
    local cmds = {}
    local function rebuildCmds()
        for _, c in ipairs(cmds) do pcall(function() c:Destroy() end) end
        cmds = {}
        local host = TCS:FindFirstChild("TextChatCommands") or TCS
        for name, e in pairs(reg) do
            if e.name == name then
                local c = Instance.new("TextChatCommand")
                c.Name = "sv_" .. name
                c.PrimaryAlias = PRE .. name
                c.Triggered:Connect(function(msg)
                    local rest = (msg.Text or ""):gsub("^%S+%s*", "")
                    local args = {}
                    for w in rest:gmatch("%S+") do args[#args + 1] = w end
                    local ok2, out = pcall(e.run, args)
                    if not ok2 then log("✗ " .. tostring(out), false) elseif type(out) == "string" then log(out, true) end
                end)
                c.Parent = host
                cmds[#cmds + 1] = c
            end
        end
    end
    rebuildCmds()

    T(P.CharacterAdded:Connect(function()
        stopLoop()
        dn.Visible, st.Visible = false, false
        refreshCtrl()
    end))

    getgenv().SVC_UNLOAD = function()
        pcall(stopLoop)
        for _, c in ipairs(cmds) do pcall(function() c:Destroy() end) end
        for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
        pcall(function() gui:Destroy() end)
        getgenv().SVC_UNLOAD = nil
        getgenv().SVC_RUN = nil
    end

    log("loaded · " .. #P:GetPlayers() .. " players", true)
    print("[svclutcher] ready")
end)

if not ok then
    warn("[svclutcher] FAILED: " .. tostring(err))
    pcall(function()
        local pg = LP:FindFirstChild("PlayerGui") or LP:WaitForChild("PlayerGui")
        local f = Instance.new("TextLabel")
        f.Size = UDim2.fromOffset(340, 90)
        f.Position = UDim2.new(0, 10, 0, 10)
        f.BackgroundColor3 = Color3.new(0, 0, 0)
        f.TextColor3 = Color3.new(1, 0.4, 0.4)
        f.TextSize = 11
        f.Font = Enum.Font.Code
        f.TextWrapped = true
        f.Text = "svclutcher failed:\n" .. tostring(err)
        f.Parent = pg
    end)
end
