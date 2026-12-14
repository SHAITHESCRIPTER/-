--[[
	svclutcher hub dogshit — Slap Battles
	aura + tween farm + badge goblin
	aura logic swapped to the N0NE remote-fire method, plus slapple/antivoid/sfx from it
]]
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CoreGui = game:GetService("CoreGui")

local localplayer = Players.LocalPlayer

local Rayfield = loadstring(game:HttpGet("https://sirius.menu/rayfield"))()

local Window = Rayfield:CreateWindow({
	Name = "svclutcher hub dogshit",
	LoadingTitle = "loading dogshit",
	LoadingSubtitle = "please stand by",
	Theme = "Green",
	DisableRayfieldPrompts = true,
	DisableBuildWarnings = true,
	ConfigurationSaving = { Enabled = false },
	KeySystem = false,
})

local mainmenu = Window:CreateTab("Main", 4483362458)
local gloveTab = Window:CreateTab("Glove shit", 4483362458)
local worldTab = Window:CreateTab("World shit", 4483362458)
local badgeTab = Window:CreateTab("Badges", 4483362458)
local debugTab = Window:CreateTab("Debug shit", 4483362458)

local antihit = false
local slapaura = false
local antifall = nil
local farming = false
local lobbyY = 300

local auraRange = 15.5
local slapCooldown = 0.62
local nextSlap = 0
local lastSlapped = {}
local hitboxExtend = false
local hitboxScale = 2.6

local farmTweenTime = 0.2
local farmTween
local autoBadge = false

local autoSlapple = false
local slappleInterval = 0.3
local antivoidSize = 2048
local antivoidDepth = -10
local uiSounds = true

--== ui sounds ==--
local soundHost = (gethui and gethui()) or CoreGui
local soundFolder = Instance.new("Folder")
soundFolder.Name = "svc_ui_sounds"
soundFolder.Parent = soundHost

local function sfx(id)
	local s = Instance.new("Sound", soundFolder)
	s.SoundId = "rbxassetid://" .. id
	s.Volume = 0.6
	return s
end

local clickSfx, onSfx, offSfx = sfx(6895079853), sfx(4590662766), sfx(4590657391)

local function playSfx(s)
	if not uiSounds or not s then return end
	pcall(function() s:Play() end)
end

local function toggleSfx(v)
	playSfx(clickSfx)
	playSfx(v and onSfx or offSfx)
end

--== helpers ==--
local firetouch = firetouchinterest or FireTouchInterest
local function fireTouch(a, b)
	if not a or not b then return end
	pcall(function() a.Touched:Fire(b) end)
	if firetouch then
		pcall(firetouch, a, b, 0)
		pcall(firetouch, a, b, 1)
	end
end

local function getRoot(plr)
	local char = plr.Character
	if not char then return nil end
	local hrp = char:FindFirstChild("HumanoidRootPart")
	local hum = char:FindFirstChildOfClass("Humanoid")
	if not hrp or not hum or hum.Health <= 0 then return nil end
	if char:FindFirstChildOfClass("ForceField") then return nil end
	return hrp
end

local function inArena(hrp)
	local flag = hrp.Parent and hrp.Parent:FindFirstChild("isInArena")
	if flag then return flag.Value end
	return true
end

local function getSources()
	local char = localplayer.Character
	local tool = char and char:FindFirstChildOfClass("Tool")
	if not tool then return {} end
	local list = {}
	for _, name in ipairs({"Glove", "Hitbox", "Handle"}) do
		local p = tool:FindFirstChild(name, true)
		if p and p:IsA("BasePart") and not table.find(list, p) then
			list[#list + 1] = p
		end
	end
	for _, d in ipairs(tool:GetDescendants()) do
		if d:IsA("BasePart") and string.find(string.lower(d.Name), "glove")
			and not table.find(list, d) then
			list[#list + 1] = d
		end
	end
	return list
end

local function getGloveHitbox()
	local char = localplayer.Character
	if not char then return nil end
	local tool = char:FindFirstChildOfClass("Tool")
	if not tool then return nil end
	local hb = tool:FindFirstChild("Hitbox", true)
	if hb and hb:IsA("BasePart") then return hb end
	local glove = tool:FindFirstChild("Glove", true)
	if glove and glove:IsA("BasePart") then return glove end
	return nil
end

local function makeParams()
	local p = OverlapParams.new()
	local ok = pcall(function() p.FilterType = Enum.RaycastFilterType.Exclude end)
	if not ok then pcall(function() p.FilterType = Enum.RaycastFilterType.Blacklist end) end
	p.FilterDescendantsInstances = {localplayer.Character}
	return p
end

local function inLobby(hrp)
	if hrp.Position.Y >= lobbyY then return true end
	local parts = workspace:GetPartBoundsInRadius(hrp.Position, 15, makeParams())
	for _, p in ipairs(parts) do
		if string.find(string.lower(p.Name), "lobby") then return true end
	end
	return false
end

local function bodyParts(hrp)
	local body = hrp.Parent
	local parts = { hrp }
	local torso = body:FindFirstChild("UpperTorso") or body:FindFirstChild("Torso")
	if torso then parts[#parts + 1] = torso end
	local head = body:FindFirstChild("Head")
	if head then parts[#parts + 1] = head end
	local arm = body:FindFirstChild("RightUpperArm") or body:FindFirstChild("Right Arm")
	if arm then parts[#parts + 1] = arm end
	return parts
end

-- glove-parts-into-target slap, still used by the farm as the physical fallback
local function slapTarget(hrp)
	local sources = getSources()
	if #sources == 0 then return end
	local parts = bodyParts(hrp)
	for _, src in ipairs(sources) do
		src.CanTouch = true
		local old = src.CFrame
		src.CFrame = hrp.CFrame
		for _, p in ipairs(parts) do
			fireTouch(src, p)
		end
		src.CFrame = old
	end
end

--== N0NE slap remote ==--
local function findSlapRemote()
	for _, v in ipairs(ReplicatedStorage:GetChildren()) do
		if v:IsA("RemoteEvent") and (string.find(v.Name, "Hit") or v.Name == "b") then
			return v
		end
	end
	return nil
end

local function tweenHRP(hrp, goal, dur)
	if farmTween then farmTween:Cancel() end
	farmTween = TweenService:Create(
		hrp,
		TweenInfo.new(dur, Enum.EasingStyle.Linear, Enum.EasingDirection.Out),
		{ CFrame = goal }
	)
	farmTween:Play()
	farmTween.Completed:Wait()
end
--

--== hitbox extend ==--
local origHitboxes = {}

local function applyHitbox(hb)
	if not hb or origHitboxes[hb] then return end
	origHitboxes[hb] = {
		size = hb.Size,
		massless = hb.Massless,
		cancollide = hb.CanCollide,
		cantouch = hb.CanTouch,
		trans = hb.Transparency,
	}
	hb.CanCollide = false
	hb.Massless = true
	hb.CanTouch = true
	hb.Transparency = 1
	hb.Size = hb.Size * hitboxScale
end

local function pruneHitboxes(keep)
	for hb, d in pairs(origHitboxes) do
		if hb ~= keep then
			if hb and hb.Parent then
				hb.Size = d.size
				hb.Massless = d.massless
				hb.CanCollide = d.cancollide
				hb.CanTouch = d.cantouch
				hb.Transparency = d.trans
			end
			origHitboxes[hb] = nil
		end
	end
end

local function restoreHitboxes()
	pruneHitboxes(nil)
end

task.spawn(function()
	while true do
		if hitboxExtend then
			local hb = getGloveHitbox()
			pruneHitboxes(hb)
			if hb then
				if not origHitboxes[hb] then applyHitbox(hb) end
				hb.CanTouch = true
			end
		elseif next(origHitboxes) then
			restoreHitboxes()
		end
		task.wait(0.3)
	end
end)
--

--== main menu ==--
mainmenu:CreateSection("What even is this")
mainmenu:CreateLabel("A living monument to Slap Battles' anti-cheat, which is held together with tape and vibes.")
mainmenu:CreateLabel("shit script by svclutcher. aura guts by N0NE.")
mainmenu:CreateLabel("Rewrapped this beta for a fourth time because the last UI looked like a 2016 free model.")
mainmenu:CreateSection("Ground rules")
mainmenu:CreateParagraph({
	Title = "Read before crying",
	Content = "Aura and farm do absolutely nothing in the lobby. Slaps only count inside the arena. That is the game's design, not my bug.",
})
mainmenu:CreateSection("Pleasing noises")
mainmenu:CreateToggle({
	Name = "UI sounds",
	CurrentValue = true,
	Flag = "uisounds",
	Callback = function(v) uiSounds = v end,
})

--== glove ==--
gloveTab:CreateSection("Slapping people who had it coming")
gloveTab:CreateToggle({
	Name = "Slap aura",
	CurrentValue = false,
	Flag = "aura",
	Callback = function(v)
		slapaura = v
		toggleSfx(v)
		if v then nextSlap = 0 end
		Rayfield:Notify({
			Title = "Aura",
			Content = v and "on. everyone nearby is now your problem." or "off. enjoy the peace.",
			Duration = 4,
		})
	end,
})
gloveTab:CreateSlider({
	Name = "Aura range",
	Range = { 5, 100 },
	Increment = 0.5,
	Suffix = " studs",
	CurrentValue = 15.5,
	Flag = "aurarange",
	Callback = function(v) auraRange = v end,
})
gloveTab:CreateSlider({
	Name = "Aura cooldown",
	Range = { 0.3, 1.5 },
	Increment = 0.01,
	Suffix = " s",
	CurrentValue = 0.62,
	Flag = "auracooldown",
	Callback = function(v) slapCooldown = v end,
})
gloveTab:CreateLabel("Base cooldown gets jittered by +-15% every slap, the same way the N0NE aura rolls 0.65-0.95.")
gloveTab:CreateSection("Compensation")
gloveTab:CreateToggle({
	Name = "Hitbox extend",
	CurrentValue = false,
	Flag = "hitbox",
	Callback = function(v)
		hitboxExtend = v
		toggleSfx(v)
		if not v then restoreHitboxes() end
	end,
})
gloveTab:CreateSlider({
	Name = "Hitbox scale",
	Range = { 1, 10 },
	Increment = 0.1,
	Suffix = "x",
	CurrentValue = 2.6,
	Flag = "hitboxscale",
	Callback = function(v)
		hitboxScale = v
		if hitboxExtend then
			restoreHitboxes()
			local hb = getGloveHitbox()
			if hb then applyHitbox(hb) end
		end
	end,
})
gloveTab:CreateSection("You, specifically")
gloveTab:CreateToggle({
	Name = "Anti knockback",
	CurrentValue = false,
	Flag = "antihit",
	Callback = function(v)
		antihit = v
		toggleSfx(v)
	end,
})
gloveTab:CreateToggle({
	Name = "Hide nametag",
	CurrentValue = false,
	Flag = "nametag",
	Callback = function(v)
		toggleSfx(v)
		local character = localplayer.Character
		if not character then return end
		local head = character:FindFirstChild("Head")
		local nametag = head and head:FindFirstChild("Nametag")
		local labels = nametag and nametag:FindFirstChild("Labels")
		local top = labels and labels:FindFirstChild("TopLabel")
		if not top then return end
		if v then
			top.Text = "Hidden by svclutcher hub dogshit nice try mf"
		else
			top.Text = character.Name
		end
	end,
})

--== world ==--
worldTab:CreateSection("Movement crimes")
worldTab:CreateToggle({
	Name = "Tween slap farm",
	CurrentValue = false,
	Flag = "farm",
	Callback = function(v)
		farming = v
		toggleSfx(v)
		if not v and farmTween then farmTween:Cancel() end
		Rayfield:Notify({
			Title = "Farm",
			Content = v and "on. you are now a caffeinated Roomba." or "off. standing still again.",
			Duration = 4,
		})
	end,
})
worldTab:CreateSlider({
	Name = "Farm tween time",
	Range = { 0.05, 1 },
	Increment = 0.05,
	Suffix = " s",
	CurrentValue = 0.2,
	Flag = "tweentime",
	Callback = function(v) farmTweenTime = v end,
})
worldTab:CreateLabel("Lower tween time = more unhinged. Higher = looks like you know what you're doing.")
worldTab:CreateSection("Slapple shit")
worldTab:CreateToggle({
	Name = "Auto slapple",
	CurrentValue = false,
	Flag = "autoslapple",
	Callback = function(v)
		autoSlapple = v
		toggleSfx(v)
		Rayfield:Notify({
			Title = "Slapple",
			Content = v and "on. slapples are being kidnapped to your feet." or "off. they roam free.",
			Duration = 4,
		})
	end,
})
worldTab:CreateSlider({
	Name = "Slapple interval",
	Range = { 0.1, 1 },
	Increment = 0.05,
	Suffix = " s",
	CurrentValue = 0.3,
	Flag = "slappleinterval",
	Callback = function(v) slappleInterval = v end,
})
worldTab:CreateLabel("Yanks every slapple in the Arena onto your root and fires touch. Park yourself in the arena first.")
worldTab:CreateSection("Not dying")
worldTab:CreateToggle({
	Name = "Anti void",
	CurrentValue = false,
	Flag = "antivoid",
	Callback = function(v)
		toggleSfx(v)
		if v then
			local part = Instance.new("Part")
			part.Name = "svc_antivoid"
			part.Anchored = true
			part.CanCollide = true
			part.Material = Enum.Material.ForceField
			part.Transparency = 0.85
			part.Size = Vector3.new(antivoidSize, 2, antivoidSize)
			part.CFrame = CFrame.new(Vector3.new(0, antivoidDepth, 0))
			part.Parent = workspace
			antifall = part
		elseif antifall then
			antifall:Destroy()
			antifall = nil
		end
	end,
})
worldTab:CreateSlider({
	Name = "Anti void size",
	Range = { 200, 4096 },
	Increment = 32,
	Suffix = " studs",
	CurrentValue = 2048,
	Flag = "antivoidsize",
	Callback = function(v)
		antivoidSize = v
		if antifall then antifall.Size = Vector3.new(antivoidSize, 2, antivoidSize) end
	end,
})
worldTab:CreateSlider({
	Name = "Anti void depth",
	Range = { -60, 0 },
	Increment = 1,
	Suffix = " studs",
	CurrentValue = -10,
	Flag = "antivoiddepth",
	Callback = function(v)
		antivoidDepth = v
		if antifall then antifall.CFrame = CFrame.new(Vector3.new(0, antivoidDepth, 0)) end
	end,
})
worldTab:CreateSlider({
	Name = "Lobby Y threshold",
	Range = { 0, 1000 },
	Increment = 10,
	CurrentValue = 300,
	Flag = "lobbyy",
	Callback = function(v) lobbyY = v end,
})
worldTab:CreateLabel("Bump this if the farm keeps dragging you back to the lobby like a clingy ex.")

--== badges ==--
local badgeParts = {}
local badgeIndex = 0

local function scanBadges()
	local seen, out = {}, {}
	for _, d in ipairs(workspace:GetDescendants()) do
		if d:IsA("ClickDetector") or d:IsA("ProximityPrompt") then
			local p = d.Parent
			if p and p:IsA("BasePart") and not seen[p] then
				seen[p] = true
				out[#out + 1] = p
			end
		end
	end
	badgeParts = out
	badgeIndex = 0
	return #out
end

local function goToBadge(p)
	local hrp = localplayer.Character and localplayer.Character:FindFirstChild("HumanoidRootPart")
	if not hrp or not p then return end
	tweenHRP(hrp, CFrame.new(p.Position + Vector3.new(0, 4, 0)), farmTweenTime)
	hrp.AssemblyLinearVelocity = Vector3.zero
end

local function fireBadgeThings()
	local n = 0
	for _, p in ipairs(badgeParts) do
		for _, d in ipairs(p:GetChildren()) do
			if d:IsA("ClickDetector") and fireclickdetector then
				pcall(fireclickdetector, d)
				n += 1
			elseif d:IsA("ProximityPrompt") and fireproximityprompt then
				pcall(fireproximityprompt, d)
				n += 1
			end
		end
	end
	Rayfield:Notify({
		Title = "Badges",
		Content = "Fired " .. n .. " interactions. If it's 0, nothing was found.",
		Duration = 5,
	})
end

local function fireBadgeRemotes()
	local n = 0
	for _, d in ipairs(ReplicatedStorage:GetDescendants()) do
		if (d:IsA("RemoteEvent") or d:IsA("RemoteFunction"))
			and string.find(string.lower(d.Name), "badge") then
			pcall(function() d:FireServer() end)
			pcall(function() d:FireServer(localplayer) end)
			n += 1
		end
	end
	Rayfield:Notify({
		Title = "Badges",
		Content = "Poked " .. n .. " badge remotes.",
		Duration = 5,
	})
end

badgeTab:CreateSection("Badge goblin mode")
badgeTab:CreateParagraph({
	Title = "How this works",
	Content = "Scans the map for click and prompt givers, then walks you onto them. Badges are handed out by the server, so loiter for a second. Touch-triggered ones (Ice and friends) have no prompt, so stand on those manually.",
})
badgeTab:CreateButton({
	Name = "Scan for badge parts",
	Callback = function()
		playSfx(clickSfx)
		local n = scanBadges()
		Rayfield:Notify({
			Title = "Badges",
			Content = "Found " .. n .. " things to click. " .. (n == 0 and "The map hates us today." or "Let's go."),
			Duration = 5,
		})
	end,
})
badgeTab:CreateButton({
	Name = "TP to next badge",
	Callback = function()
		playSfx(clickSfx)
		if #badgeParts == 0 then scanBadges() end
		if #badgeParts == 0 then
			Rayfield:Notify({ Title = "Badges", Content = "Nothing found. Run the scan first, genius.", Duration = 4 })
			return
		end
		badgeIndex = (badgeIndex % #badgeParts) + 1
		local p = badgeParts[badgeIndex]
		Rayfield:Notify({ Title = "Badges", Content = "Off to " .. p.Name .. " (" .. badgeIndex .. "/" .. #badgeParts .. ")", Duration = 3 })
		goToBadge(p)
	end,
})
badgeTab:CreateButton({
	Name = "Fire all click detectors",
	Callback = function()
		playSfx(clickSfx)
		if #badgeParts == 0 then scanBadges() end
		fireBadgeThings()
	end,
})
badgeTab:CreateButton({
	Name = "Fire badge remotes",
	Callback = function()
		playSfx(clickSfx)
		fireBadgeRemotes()
	end,
})
badgeTab:CreateToggle({
	Name = "Auto visit every badge",
	CurrentValue = false,
	Flag = "autobadge",
	Callback = function(v)
		autoBadge = v
		toggleSfx(v)
	end,
})
badgeTab:CreateLabel("Auto mode walks the whole list with a 2 second dwell. Touch grass speedrun.")

task.spawn(function()
	while true do
		if autoBadge then
			if #badgeParts == 0 then scanBadges() end
			if #badgeParts > 0 then
				badgeIndex = (badgeIndex % #badgeParts) + 1
				local p = badgeParts[badgeIndex]
				if p and p.Parent then
					goToBadge(p)
					fireBadgeThings()
					task.wait(2)
				end
			else
				task.wait(1)
			end
		else
			task.wait(0.3)
		end
	end
end)

--== debug ==--
debugTab:CreateSection("For when it breaks and you blame me")
debugTab:CreateButton({
	Name = "Print my position",
	Callback = function()
		playSfx(clickSfx)
		local hrp = localplayer.Character and localplayer.Character:FindFirstChild("HumanoidRootPart")
		print(hrp and hrp.CFrame or "no character, nice")
	end,
})
debugTab:CreateButton({
	Name = "List glove parts",
	Callback = function()
		playSfx(clickSfx)
		local char = localplayer.Character
		local tool = char and char:FindFirstChildOfClass("Tool")
		if not tool then
			Rayfield:Notify({ Title = "Debug", Content = "You aren't even holding a glove.", Duration = 3 })
			return
		end
		for _, d in ipairs(tool:GetDescendants()) do
			if d:IsA("BasePart") then print(d.Name, d.ClassName) end
		end
	end,
})
debugTab:CreateButton({
	Name = "List slap remotes",
	Callback = function()
		playSfx(clickSfx)
		local found = 0
		for _, v in ipairs(ReplicatedStorage:GetChildren()) do
			if v:IsA("RemoteEvent") and (string.find(v.Name, "Hit") or v.Name == "b") then
				print("remote:", v.Name)
				found += 1
			end
		end
		Rayfield:Notify({
			Title = "Debug",
			Content = "Matching remotes: " .. found .. ". Aura does nothing with 0.",
			Duration = 4,
		})
	end,
})
debugTab:CreateInput({
	Name = "Message",
	CurrentValue = "",
	PlaceholderText = "type shit here",
	RemoveTextAfterFocusLost = false,
	Callback = function(t) print(t) end,
})
--

RunService.Heartbeat:Connect(function()
	local character = localplayer.Character
	local rootpart = character and character:FindFirstChild("HumanoidRootPart")
	if not rootpart then return end

	local rag = character:FindFirstChild("Ragdolled")
	local ragdolled = rag and rag.Value or false

	if antihit then
		if ragdolled then
			rootpart.Anchored = true
			rootpart.AssemblyLinearVelocity = Vector3.zero
		else
			rootpart.Anchored = false
		end
	end
end)

-- slap aura: N0NE method — grab the hit remote, face the target, activate the glove, fire the remote
task.spawn(function()
	while true do
		if slapaura then
			local char = localplayer.Character
			local hrp = char and char:FindFirstChild("HumanoidRootPart")
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			local tool = char and char:FindFirstChildOfClass("Tool")
			local meLobby = char and char:FindFirstChild("InLobby")
			local now = os.clock()

			if hrp and hum and hum.Health > 0 and tool and now >= nextSlap
				and not (meLobby and meLobby.Value) then
				local remote = findSlapRemote()
				if remote then
					local best, bestDist
					for _, plr in ipairs(Players:GetPlayers()) do
						if plr ~= localplayer and plr.Character then
							local th = plr.Character:FindFirstChild("HumanoidRootPart")
							local tm = plr.Character:FindFirstChildOfClass("Humanoid")
							local il = plr.Character:FindFirstChild("InLobby")
							local rg = plr.Character:FindFirstChild("Ragdolled")
							if th and tm and tm.Health > 0
								and not (il and il.Value)
								and not (rg and rg.Value) then
								local d = (hrp.Position - th.Position).Magnitude
								if d <= auraRange and (not bestDist or d < bestDist) then
									best, bestDist = th, d
								end
							end
						end
					end

					if best then
						nextSlap = now + slapCooldown * (math.random(90, 115) / 100)
						lastSlapped[best.Parent] = now
						pcall(function()
							hrp.CFrame = CFrame.lookAt(hrp.Position, Vector3.new(best.Position.X, hrp.Position.Y, best.Position.Z))
							tool:Activate()
						end)
						task.wait(0.04)
						pcall(function() remote:FireServer(best) end)
					end
				end
			end
			task.wait(0.06)
		else
			nextSlap = 0
			task.wait(0.2)
		end
	end
end)

-- auto slapple: drag every slapple onto the root and fire touch
local function findSlapples()
	local arena = workspace:FindFirstChild("Arena")
	if arena then
		local f = arena:FindFirstChild("Slapples", true)
		if f then return f end
	end
	return workspace:FindFirstChild("Slapples", true)
end

task.spawn(function()
	while true do
		if autoSlapple then
			pcall(function()
				local char = localplayer.Character
				local hrp = char and char:FindFirstChild("HumanoidRootPart")
				local folder = findSlapples()
				if hrp and folder then
					local cf = hrp.CFrame * CFrame.new(0, 1.5, 0)
					for _, p in ipairs(folder:GetDescendants()) do
						if p:IsA("BasePart") and p.Transparency < 1 then
							p.CanCollide = false
							p.CFrame = cf
							fireTouch(hrp, p)
						end
					end
				end
			end)
			task.wait(slappleInterval)
		else
			task.wait(0.25)
		end
	end
end)

-- tween slap farm
task.spawn(function()
	while true do
		if farming then
			local char = localplayer.Character
			local hrp = char and char:FindFirstChild("HumanoidRootPart")
			if hrp then
				local best, bestDist
				for _, plr in ipairs(Players:GetPlayers()) do
					if plr ~= localplayer then
						local oHrp = getRoot(plr)
						if oHrp and inArena(oHrp) and not inLobby(oHrp) then
							local d = (oHrp.Position - hrp.Position).Magnitude
							if not bestDist or d < bestDist then
								best, bestDist = oHrp, d
							end
						end
					end
				end

				if best and best.Parent then
					tweenHRP(hrp, best.CFrame * CFrame.new(0, 0, 3), farmTweenTime)
					if best.Parent and best.Parent:FindFirstChildOfClass("Humanoid") then
						hrp.AssemblyLinearVelocity = Vector3.zero
						slapTarget(best)
					end
				end
			end
			task.wait(0.05)
		else
			task.wait(0.25)
		end
	end
end)

Rayfield:Notify({
	Title = "svclutcher hub dogshit",
	Content = "Loaded. enjoy the dogshit mothafucking dickslapper.",
	Duration = 7,
})
