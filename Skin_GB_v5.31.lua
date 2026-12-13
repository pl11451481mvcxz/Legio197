local TweenService = game:GetService("TweenService")

local CONFIG = {
	Title = "Script Loader",
	Version = "v3.3",
	Width = 460,
	Height = 360,
	Background = "https://cdn.jsdelivr.net/gh/fningna51-stack/-@8b556c121fa2a589098a2a5bc89df5693592b93f/1351575.jpg?format=jpg",
	Notify = true,
	Host = "auto",
}

local SOURCE = [==[
--!native
VERSION = "v5.31"
function New(className, props, parent)
	local inst = Instance.new(className)
	for k, v in props or {} do
		inst[k] = v
	end
	if parent then
		inst.Parent = parent
	end
	return inst
end
-- Frame-rate limiter used by the polling loops. The table is captured once:
-- this runs tens of times a second and every getgenv() call was an environment
-- lookup per use.
__thrT = getgenv()._thrT or {}
getgenv()._thrT = __thrT
getgenv()._canRun = function(key, interval)
	local n = tick()
	local l = __thrT[key]
	if not l or n - l >= interval then
		__thrT[key] = n
		return true
	end
	return false
end




function othLane()
	local env = nil
	if type(getgenv) == "function" then
		local ok, resolved = pcall(getgenv)
		if ok and type(resolved) == "table" then
			env = resolved
		end
	end
	local api = env and env.oth or nil
	if type(api) ~= "table" then
		local ok, resolved = pcall(function()
			return oth
		end)
		if ok and type(resolved) == "table" then
			api = resolved
		end
	end
	if type(api) == "table" and type(api.hook) == "function" and type(api.unhook) == "function" then
		return api
	end
	return nil
end

function hideStackFn(fn)
	if type(fn) == "function" and type(sethiddenstack) == "function" then
		pcall(sethiddenstack, fn, true)
	end
	return fn
end

function invalidateCache(inst)
	if inst and type(cache) == "table" and type(cache.invalidate) == "function" then
		pcall(cache.invalidate, inst)
	end
end

-- oth.hook: C-closure targets only, Luau-closure callback only (volt.rs/docs/oth/hook).
-- Luau-closure targets and executors without oth fall back to hookfunction.
function isCClosureAny(fn)
	if type(iscclosure) ~= "function" then
		return nil
	end
	local ok, res = pcall(iscclosure, fn)
	if ok and type(res) == "boolean" then
		return res
	end
	return nil
end

function hookAny(target, callback)
	if type(target) ~= "function" or type(callback) ~= "function" then
		return nil, nil
	end
	local api = othLane()
	if api and isCClosureAny(target) ~= false and isCClosureAny(callback) ~= true then
		local ok, original = pcall(api.hook, target, hideStackFn(callback))
		if ok and type(original) == "function" then
			return original, "oth"
		end
	end
	if type(hookfunction) ~= "function" then
		return nil, nil
	end
	local wrapped = callback
	if type(newcclosure) == "function" then
		local ok, cc = pcall(newcclosure, callback)
		if ok and type(cc) == "function" then
			wrapped = cc
		end
	end
	hideStackFn(wrapped)
	local ok, original = pcall(hookfunction, target, wrapped)
	if ok and type(original) == "function" then
		return original, "hookfunction"
	end
	return nil, nil
end



function unhookAny(target)
	if type(target) ~= "function" then
		return false
	end
	local api = othLane()
	if api then
		local ok, res = pcall(api.unhook, target)
		if ok and res == true then
			return true
		end
	end
	if type(restorefunction) == "function" then
		return pcall(restorefunction, target)
	end
	return false
end

-- UD GUI host: gethui() (CoreGui.RobloxGui) when the executor provides it,
-- PlayerGui otherwise. gethui() may return nil - never parent to nil.
function getGuiHost()
	local host = nil
	if type(gethui) == "function" then
		local ok, h = pcall(gethui)
		if ok and h then
			host = h
		end
	end
	if not host and type(getgenv) == "function" then
		local ok, env = pcall(getgenv)
		local gh = ok and type(env) == "table" and env.gethui or nil
		if type(gh) == "function" then
			local ok2, h = pcall(gh)
			if ok2 and h then
				host = h
			end
		end
	end
	if host then
		return host
	end
	local lp = game:GetService("Players").LocalPlayer
	if not lp then
		return nil
	end
	return lp:FindFirstChildOfClass("PlayerGui") or lp:WaitForChild("PlayerGui", 5)
end
SkinHubExecutor, SkinHubCapabilities  = nil
do
	local __execName = "Unknown"
	local ok1, name1 = pcall(function()
		if identifyexecutor then
			return identifyexecutor()
		end
		return nil
	end)
	if ok1 and type(name1) == "string" and name1 ~= "" then
		__execName = name1
	end
	local capabilities = { hookmetamethod = false, hookfunction = false, oth = false, getconnections = false, getupvalues = false,
		getnilinstances = false, drawing = false, request = false, isMobile = false, cloneref = false, gethui = false,
		setfpscap = false, checkcaller = false, getnamecallmethod = false, setfflag = false
	}
	pcall(function()
		local UIS = game:GetService("UserInputService")
		capabilities.isMobile = UIS.TouchEnabled and not UIS.KeyboardEnabled
	end)
	local function probe(key, ...)
		for i = 1, select("#", ...) do
			local g = select(i, ...)
			if type(g) == "function" or type(g) == "table" then
				capabilities[key] = true
				return
			end
		end
	end
	probe("hookmetamethod", hookmetamethod)
	probe("hookfunction", hookfunction, hookfunc)
	probe("oth", oth, othLane())
	probe("getconnections", getconnections)
	probe("getupvalues", getupvalues)
	probe("getnilinstances", getnilinstances)
	probe("drawing", Drawing)
	probe("request", request)
	probe("cloneref", cloneref)
	probe("gethui", gethui)
	probe("setfpscap", setfpscap, setfpslimit)
	probe("checkcaller", checkcaller)
	probe("getnamecallmethod", getnamecallmethod)
	probe("setfflag", setfflag, set_fflag, setfastflag)
	local lower = string.lower(__execName or "unknown")
	local isArceus = lower:find("arceus", 1, true)
	local isCodex = lower:find("codex", 1, true)
	local isFluxus = lower:find("fluxus", 1, true)
	local isSolara = lower:find("solara", 1, true)
	local isXeno = lower:find("xeno", 1, true)
	local isWave = lower:find("wave", 1, true)
	if isArceus or isCodex then
		capabilities.hookmetamethod = false
	end
	if isCodex or isFluxus then
		capabilities.getconnections = false
	end
	if isSolara or isXeno or isWave then
		capabilities.hookmetamethod = true
		capabilities.getconnections = true
		capabilities.getupvalues = true
		capabilities.getnilinstances = true
		capabilities.drawing = true
	end
	SkinHubExecutor = __execName
	SkinHubCapabilities = capabilities
	print(string.format("[SkinHub] \u{6267}\u{884C}\u{5668}: %s | \u{624B}\u{673A}\u{7AEF}: %s | Hook: %s | OTH: %s | Drawing: %s | Connections: %s", __execName, tostring(capabilities.isMobile), tostring(capabilities.hookmetamethod), tostring(capabilities.oth), tostring(capabilities.drawing), tostring(capabilities.getconnections)))
end
pcall(function()
	if type(run_on_actor) == "function" and type(getactors) == "function" then
		local actors = getactors()
		if actors and actors[1] then
			run_on_actor(actors[1], '    local Path\n\n    for _, Conn in getconnections(game.ChildAdded) do\n        local Func = Conn.Function\n        if not Func then continue end\n\n        Path = debug.info(Func, "s")\n        break\n    end\n\n    for _, Thread in getreg() do\n        if typeof(Thread) ~= "thread" then continue end\n\n        local Source = debug.info(Thread, 1, "s")\n        if not (Source and Source == Path) then continue end\n\n        coroutine.close(Thread)\n    end\n\n    local Hook = function() end\n    local Oth = nil\n    if type(getgenv) == "function" then\n        local ok, env = pcall(getgenv)\n        if ok and type(env) == "table" and type(env.oth) == "table" then Oth = env.oth end\n    end\n    local function Kill(F)\n        if Oth and type(Oth.hook) == "function" then\n            local ok, original = pcall(Oth.hook, F, Hook)\n            if ok and type(original) == "function" then return end\n        end\n        if type(hookfunction) == "function" then pcall(hookfunction, F, Hook) end\n    end\n    for _, Func in getgc(true) do\n        if typeof(Func) ~= "function" then continue end\n\n        local Source = debug.info(Func, "s")\n        if not (Source and Source == Path) then continue end\n\n        Kill(Func)\n    end\n')
		end
	end
end)
pcall(function()
	local TargetSeen = {}
	local TargetNames = {}
	local function MarkTarget(Script)
		if typeof(Script) ~= "Instance" then return end
		local Id = Script:GetDebugId()
		if not TargetSeen[Id] then
			TargetSeen[Id] = true
			table.insert(TargetNames, Script:GetFullName())
			table.insert(TargetNames, Script.Name)
		end
	end
	local TCS = game:GetService("TextChatService")
	-- Hash-script name rotates per session (observed: 6beedfef..., edf4b03e..., 64188a98...);
	-- content verified unchanged 2026-12-06. Find by shape, not hardcoded name.
	local TcsScript = nil
	do
		local deadline = os.clock() + 5
		while not TcsScript and os.clock() < deadline do
			for _, child in TCS:GetChildren() do
				if child:IsA("Script") and #child.Name == 32 and child.Name:match("^%x+$") then
					local srcLen = nil
					pcall(function()
						srcLen = #child.Source
					end)
					if srcLen == 0 then
						TcsScript = child
						break
					end
				end
			end
			if not TcsScript then
				task.wait(0.1)
			end
		end
	end
	MarkTarget(TcsScript)
	if TcsScript and typeof(TcsScript.Disabled) == "boolean" then
		TcsScript.Disabled = true
	end
	local FunnelEvent = game:GetService("ReplicatedStorage"):WaitForChild("Remotes"):WaitForChild("JoinMatchFunnel", 5)
	local function EnvScript(Func)
		if typeof(Func) ~= "function" then return nil end
		local ok, env = pcall(getfenv, Func)
		if not ok then return nil end
		return rawget(env, "script")
	end
	if FunnelEvent and type(getconnections) == "function" then
		for _, Conn in getconnections(FunnelEvent.OnClientEvent) do
			if Conn.Thread and type(getscriptfromthread) == "function" then
				MarkTarget(getscriptfromthread(Conn.Thread))
			end
			MarkTarget(EnvScript(Conn.Function))
		end
	end
	local function SourceMatch(Source)
		if type(Source) ~= "string" then return false end
		for _, Name in TargetNames do
			if Source == Name then return true end
		end
		return false
	end
	local function IsTarget(Script, Source)
		if typeof(Script) == "Instance" and TargetSeen[Script:GetDebugId()] ~= nil then return true end
		return SourceMatch(Source)
	end
	if type(getreg) == "function" then
		for _, Thread in getreg() do
			if typeof(Thread) ~= "thread" then continue end
			local s = nil
			if type(getscriptfromthread) == "function" then s = getscriptfromthread(Thread) end
			if IsTarget(s, debug.info(Thread, 1, "s")) then pcall(coroutine.close, Thread) end
		end
	end
	if type(getallthreads) == "function" then
		for k, v in ipairs(getallthreads()) do
			local a = newcclosure(function()
				local s = getscriptfromthread(v)
				if IsTarget(s, debug.info(v, 1, "s")) then pcall(coroutine.close, v) end
			end)
			a()
		end
	end
	if type(getgc) == "function" then
		local TargetHook = function() end
		for _, Func in getgc(true) do
			if typeof(Func) ~= "function" then continue end
			if IsTarget(EnvScript(Func), debug.info(Func, "s")) then hookAny(Func, TargetHook) end
		end
	end
end)
tick_ = os.clock
mathFloor = math.floor
mathCeil = math.ceil
mathAbs = math.abs
mathMin = math.min
mathMax = math.max
mathHuge = math.huge
mathSqrt = math.sqrt
mathRad = math.rad
mathClamp = math.clamp
v3new = Vector3.new
v2new = Vector2.new
c3rgb = Color3.fromRGB
cfNew = CFrame.new
strFormat = string.format
cloneref = (function()
	local Native = cloneref
	if not Native then
		return function(Object)
			return Object
		end
	end
	local Cache = setmetatable({}, { __mode = "v" })
	return function(Object)
		if not Object then
			return nil
		end
		local Id = Object:GetDebugId()
		local Cached = Cache[Id]
		if Cached then
			return Cached
		end
		local Cloned = Native(Object)
		Cache[Id] = Cloned
		return Cloned
	end
end)()
compareInstances = (function()
	local Native = compareinstances
	local RawDebugId = game.GetDebugId
	local function fallback(a, b)
		if not a or not b then
			return a == b
		end
		local okA, idA = pcall(RawDebugId, a)
		local okB, idB = pcall(RawDebugId, b)
		if okA and okB then
			return idA == idB
		end
		return a == b
	end
	if type(Native) ~= "function" then
		return fallback
	end
	return function(a, b)
		if not a or not b then
			return fallback(a, b)
		end
		local ok, same = pcall(Native, a, b)
		if ok and type(same) == "boolean" then
			return same
		end
		return fallback(a, b)
	end
end)()
L = {}
L._unloadHandlers = {}
L.othApi = othLane
L.hookFn = hookAny
L.unhookFn = unhookAny


L.Unloaded = false
L.genv = type(getgenv) == "function" and getgenv() or _G
L.sharedState = L.genv.SkinHub or {}
L.genv.SkinHub = L.sharedState
L.SHARED_TYPES = { TranslateText = "function", SkinHubCleanupAll = "function", SkinHubLoaded = "boolean",
	SkinHubDisableHighlights = "boolean", SkinHubSyncToggles = "function", SkinHubInstance = "table",
	gethui = "function", _canRun = "function", _thrT = "table" }
function L.sharedSet(name, value)
	local expected = L.SHARED_TYPES[name]
	if expected and type(value) ~= expected then
		return false
	end
	L.sharedState[name] = value
	L.genv[name] = value
	return true
end
function L.sharedGet(name, expected)
	local value = L.sharedState[name]
	if value == nil then
		value = L.genv[name]
	end
	expected = expected or L.SHARED_TYPES[name]
	if expected and type(value) ~= expected then
		return nil
	end
	return value
end
function L.sharedClear(name)
	L.sharedState[name] = nil
	L.genv[name] = nil
end
pcall(function()
	local hadPrev = false
	if getgenv().SkinHubCleanupAll then
		getgenv().SkinHubCleanupAll()
		getgenv().SkinHubCleanupAll = nil
		hadPrev = true
	end
	local prev = getgenv().SkinHubInstance
	if prev then
		hadPrev = true
		if prev.ScreenGui then
			pcall(function()
				prev.ScreenGui:Destroy()
			end)
		end
		if type(prev.Unload) == "function" then
			pcall(function()
				prev:Unload()
			end)
		end
		if type(prev.Destroy) == "function" then
			pcall(function()
				prev:Destroy()
			end)
		end
	end
	local lp = game:GetService("Players").LocalPlayer
	local lpplayerGuiPart = lp and lp:FindFirstChild("PlayerGui")
	local cg = game:GetService("CoreGui")
	local cgVal = cg
	if cg then
		cgVal = cg:FindFirstChildOfClass("ScreenGui")
	end
	local function isOurs(name)
		if type(name) ~= "string" then
			return false
		end
		for _, prefix in { "SkinHub", "BulletDisplay_", "BoxerUI", "HandMortarTimer_", "OneClick", "NewFlightUI", "OriginalFlightUI", "PingDisplay", "碰UI" } do
			if name:sub(1, #prefix) == prefix then
				return true
			end
		end
		return false
	end
	local removedGui = false
	for _, host in { lpplayerGuiPart, cg, cgVal, getGuiHost() } do
		if host then
			for _, inst in host:GetChildren() do
				if isOurs(inst.Name) then
					pcall(function()
						inst:Destroy()
					end)
					removedGui = true
				end
			end
		end
	end
	getgenv().SkinHubInstance = nil
	if hadPrev or removedGui then
		cloneref(game:GetService("StarterGui")):SetCore("SendNotification", { Title = "Skin HUB",
			Text = "\u{5DF2}\u{68C0}\u{6D4B}\u{5230}\u{91CD}\u{590D}\u{6267}\u{884C}, \u{65E7}\u{7EBF}\u{7A0B}\u{4E0E}\u{5B9E}\u{4F8B}\u{5DF2}\u{5F3A}\u{5236}\u{6E05}\u{7406}",
			Duration = 3
		})
	end
end)
L.sharedSet("SkinHubLoaded", true)
__SkinHubLoadStart = tick_()
HttpService = cloneref(game:GetService("HttpService"))
TeleportService = cloneref(game:GetService("TeleportService"))
local function fetchSource(urls)
	local req = type(request) == "function" and request or (type(http_request) == "function" and http_request or nil)
	for _, url in ipairs(urls) do
		local body
		if type(game.HttpGet) == "function" then
			local ok, res = pcall(game.HttpGet, game, url)
			if ok and type(res) == "string" and #res > 1 then body = res end
		end
		if not body and req then
			local ok, res = pcall(req, { Url = url, Method = "GET" })
			if ok and type(res) == "table" and type(res.Body) == "string" and #res.Body > 1 then body = res.Body end
		end
		if body then return body end
	end
	return nil
end
local _libSrc = fetchSource({
	"https://raw.githubusercontent.com/deividcomsono/Obsidian/main/Library.lua",
	"https://cdn.jsdelivr.net/gh/deividcomsono/Obsidian@main/Library.lua",
	"https://raw.githack.com/deividcomsono/Obsidian/main/Library.lua",
})
Library = loadstring(_libSrc)()
L.sharedSet("SkinHubInstance", Library)
local _themeSrc = fetchSource({
	"https://raw.githubusercontent.com/deividcomsono/Obsidian/main/addons/ThemeManager.lua",
	"https://cdn.jsdelivr.net/gh/deividcomsono/Obsidian@main/addons/ThemeManager.lua",
	"https://raw.githack.com/deividcomsono/Obsidian/main/addons/ThemeManager.lua",
})
ThemeManager = loadstring(_themeSrc)()
local _saveSrc = fetchSource({
	"https://raw.githubusercontent.com/deividcomsono/Obsidian/main/addons/SaveManager.lua",
	"https://cdn.jsdelivr.net/gh/deividcomsono/Obsidian@main/addons/SaveManager.lua",
	"https://raw.githack.com/deividcomsono/Obsidian/main/addons/SaveManager.lua",
})
SaveManager = loadstring(_saveSrc)()
Options = Library.Options
Toggles = Library.Toggles

function FeatureSlider(Group, FeatureId, Idx, Info)
	local Feature = Toggles[FeatureId]
	local Target = Group
	if Feature and Feature.AddSettings then
		local Ok, Settings = pcall(Feature.AddSettings, Feature)
		if Ok and Settings then
			Target = Settings
		end
	end
	return Target:AddSlider(Idx, Info)
end
L._trackedConns = {}
function L.track(conn)
	if conn then
		L._trackedConns[#L._trackedConns + 1] = conn
	end
	return conn
end
L._trackedThreads = {}
function L.spawn(fn, ...)
	hideStackFn(fn)
	local thread = task.spawn(fn, ...)
	L._trackedThreads[#L._trackedThreads + 1] = thread
	return thread
end
L._instanceSet = setmetatable({}, { __mode = "k" })
-- Class index alongside the flat set. ClassName is immutable for an instance's
-- lifetime, so this index can never go stale the way a name index would; a
-- lookup for ProximityPrompt visits the prompts instead of every part in the
-- map. Both structures are fed from the same place, so they cannot disagree.
L._byClass = setmetatable({}, { __mode = "k" })
function indexInstance(inst)
	L._instanceSet[inst] = true
	local className = inst.ClassName
	local bucket = L._byClass[className]
	if not bucket then
		bucket = setmetatable({}, { __mode = "k" })
		L._byClass[className] = bucket
	end
	bucket[inst] = true
end
function unindexInstance(inst)
	L._instanceSet[inst] = nil
	local bucket = L._byClass[inst.ClassName]
	if bucket then
		bucket[inst] = nil
	end
end
for _, inst in workspace:GetDescendants() do
	indexInstance(inst)
end
L.track(workspace.DescendantAdded:Connect(function(inst)
	if inst then
		indexInstance(inst)
	end
end))
L.track(workspace.DescendantRemoving:Connect(function(inst)
	if inst then
		unindexInstance(inst)
	end
end))
function L.getInstanceSet()
	return L._instanceSet
end
-- Instances whose ClassName is exactly `className`. Callers still test their own
-- filters; this only narrows the walk. Returns a shared table: never mutate it.
function L.getInstancesOfClass(className)
	return L._byClass[className]
end
function L.getStateManager()
	if L._stateManager then
		return L._stateManager
	end
	if type(filtergc) ~= "function" then
		return nil
	end
	local ok, manager = pcall(function()
		return filtergc("table", { Keys = { "LandTester", "SpeedController" } }, true)
	end)
	if ok and manager and manager.Character == game:GetService("Players").LocalPlayer.Character then
		L._stateManager = manager
	end
	return L._stateManager
end
function L.clearBrokenLegsState(char)
	local userStates = char and char:FindFirstChild("UserStates")
	if not userStates then
		local mine = workspace:FindFirstChild("Players")
		mine = mine and mine:FindFirstChild(game:GetService("Players").LocalPlayer.Name)
		userStates = mine and mine:FindFirstChild("UserStates")
	end
	local broken = userStates and userStates:FindFirstChild("BrokenLegs")
	if broken then
		pcall(function()
			if broken.Value then broken.Value = false end
			if broken:GetAttribute("Impaled") then broken:SetAttribute("Impaled", false) end
		end)
	end
	local manager = L.getStateManager()
	if manager then
		pcall(function() manager:RemoveState("BrokenLegs") end)
		pcall(function() manager:RemoveStatesWithTag("Legs") end)
	end
end
L._flightStates = {}
L.flightMode = nil
function L.setFlightMode(mode, enabled)
	if not enabled then
		if mode == "WarpFly" then
			pcall(L.warpFly.stop)
		else
			local state = L._flightStates[mode]
			if state and type(state.stopFly) == "function" then
				pcall(state.stopFly, state)
			end
		end
		if L.flightMode == mode then
			L.flightMode = nil
		end
		return
	end
	L.claimFlight(mode)
	L.flightMode = mode
	if mode == "FlyOriginal" then
		L.FlyOriginal()
	elseif mode == "FlyNew" then
		L.FlyNew()
	elseif mode == "FlyAnimation" then
		L.FlyAnimation()
	elseif mode == "WarpFly" then
		L.warpFly.start()
	end
end
function L.claimFlight(id)
	L._activeFlight = id
	for key, state in L._flightStates do
		if key ~= id and state and state.isFlying then
			if type(state.stopFly) == "function" then
				pcall(state.stopFly, state)
			else
				state.isFlying = false
			end
		end
	end
	if id ~= "WarpFly" and L.warpFly and L.warpFly.enabled then
		pcall(L.warpFly.stop)
	end
end
function L.raycastZombiePart(origin, zombie, maxRange)
	if not origin or not zombie or not zombie.Parent then
		return nil
	end
	local part = zombie:FindFirstChild("HumanoidRootPart") or zombie:FindFirstChild("Torso")
		or zombie:FindFirstChild("UpperTorso") or zombie:FindFirstChild("Head")
	if not part then
		return nil
	end
	local delta = part.Position - origin
	local dist = delta.Magnitude
	if dist <= 0 or dist > maxRange then
		return nil
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local ignore = {}
	local myChar = game:GetService("Players").LocalPlayer.Character
	if myChar then
		ignore[#ignore + 1] = myChar
	end
	for _, pl in game:GetService("Players"):GetPlayers() do
		if pl.Character and pl.Character ~= myChar then
			ignore[#ignore + 1] = pl.Character
		end
	end
	local zombieFolder = workspace:FindFirstChild("Zombies")
	if zombieFolder then
		for _, model in zombieFolder:GetDescendants() do
			if model:IsA("Model") and model ~= zombie then
				ignore[#ignore + 1] = model
			end
		end
	end
	local cameraFolder = workspace:FindFirstChild("Camera")
	if cameraFolder then
		for _, model in cameraFolder:GetDescendants() do
			if model:IsA("Model") and model.Name == "m_Zombie" and model ~= zombie then
				ignore[#ignore + 1] = model
			end
		end
	end
	params.FilterDescendantsInstances = ignore
	local result = workspace:Raycast(origin, delta.Unit * dist, params)
	local hit = result and result.Instance
	if hit and hit:IsA("BasePart") and hit:IsDescendantOf(zombie) then
		return hit
	end
	return nil
end
function L.getWallCheckSamplePositions(part, aimPosOverride, axisScale, minOffset, maxOffset)
	if not part or not part.Parent then
		return {}
	end
	axisScale = axisScale or 0.35
	minOffset = minOffset or 0.4
	maxOffset = maxOffset or 2.75
	local basePos = aimPosOverride or part.Position
	local cf = part.CFrame
	local partSize = part.Size or v3new(1, 1, 1)
	local function axisOffset(comp)
		local scaled = comp * axisScale
		if scaled < minOffset then scaled = minOffset end
		if scaled > maxOffset then scaled = maxOffset end
		return scaled
	end
	local xOff, yOff, zOff = axisOffset(partSize.X), axisOffset(partSize.Y), axisOffset(partSize.Z)
	local offsets = { v3new(0, 0, 0), v3new(0, yOff, 0), v3new(0, -yOff, 0), v3new(xOff, 0, 0), v3new(-xOff, 0, 0),
		v3new(0, 0, zOff), v3new(0, 0, -zOff) }
	local samples = {}
	for _, offset in offsets do
		samples[#samples + 1] = basePos + cf:VectorToWorldSpace(offset)
	end
	return samples
end
function L.hasLineOfSightToPoint(origin, targetPos, targetModel)
	local offsets = { v3new(0, 0, 0), v3new(0.5, 0.5, 0.5), v3new(-0.5, 0.5, -0.5), v3new(0.5, -0.5, 0.5),
		v3new(-0.5, -0.5, -0.5), v3new(0.8, 0, 0), v3new(-0.8, 0, 0), v3new(0, 0.8, 0), v3new(0, -0.8, 0)
	}
	local blocked, total = 0, #offsets
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local ignore = {}
	for _, pl in game:GetService("Players"):GetPlayers() do
		if pl.Character then
			ignore[#ignore + 1] = pl.Character
		end
	end
	if targetModel then
		ignore[#ignore + 1] = targetModel
	end
	params.FilterDescendantsInstances = ignore
	for _, off in offsets do
		local ray = workspace:Raycast(origin, targetPos + off - origin, params)
		local hit = ray and ray.Instance
		if hit and hit:IsA("BasePart") and hit.CanCollide then
			blocked += 1
		end
	end
	return blocked > total / 2
end
function L.raycastIterative(origin, targetPos, ignore, predicate, maxSteps)
	if not origin or not targetPos then
		return nil
	end
	local delta = targetPos - origin
	local dist = delta.Magnitude
	if dist <= 0 then
		return nil
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local filter = {}
	for i = 1, #ignore do
		filter[i] = ignore[i]
	end
	params.FilterDescendantsInstances = filter
	local unit, remaining, originPos = delta.Unit, dist, origin
	for _ = 1, (maxSteps or 16) do
		local ok, result = pcall(function()
			return workspace:Raycast(originPos, unit * remaining, params)
		end)
		if not ok or not result or not result.Instance then
			return nil
		end
		local hit = result.Instance
		local action = predicate and predicate(hit, result) or "block"
		if action == "block" then
			return hit
		end
		if action ~= "skip" then
			return nil
		end
		filter[#filter + 1] = hit
		local advance = result.Position + unit * 0.25
		if (advance - origin).Magnitude >= dist - 0.0001 then
			return nil
		end
		originPos = advance
		remaining = (targetPos - originPos).Magnitude
	end
	return nil
end




L.NamecallHooks = {}
L.NamecallStack = {}
L.IndexHooks = {}
L.IndexStack = {}


-- Metamethods on game are C closures: prefer oth.hook on the raw metamethod
-- function (volt.rs/docs/oth/hook), fall back to hookmetamethod when oth is
-- absent or the metamethod cannot be resolved/hooked through oth.
function L.metaHookAvailable()
	return othLane() ~= nil or type(hookmetamethod) == "function"
end
local function metaMmFn(obj, field)
	if type(getrawmetatable) ~= "function" then
		return nil
	end
	local ok, mt = pcall(getrawmetatable, obj)
	if not ok or type(mt) ~= "table" then
		return nil
	end
	local mm = rawget(mt, field)
	if type(mm) ~= "function" then
		return nil
	end
	return mm
end
local function metaHookAny(obj, field, wrapper)
	local api = othLane()
	if api then
		local mm = metaMmFn(obj, field)
		if mm and isCClosureAny(wrapper) ~= true then
			local ok, previous = pcall(api.hook, mm, hideStackFn(wrapper))
			if ok and type(previous) == "function" then
				return previous, "oth", mm
			end
		end
	end
	if type(hookmetamethod) == "function" then
		local wrapped = wrapper
		if type(newcclosure) == "function" then
			local ok, cc = pcall(newcclosure, wrapper)
			if ok and type(cc) == "function" then
				wrapped = cc
			end
		end
		local ok, previous = pcall(hookmetamethod, obj, field, hideStackFn(wrapped))
		if ok and typeof(previous) == "function" then
			return previous, "hookmetamethod", nil
		end
	end
	return nil, nil, nil
end
local function metaUnhookAny(obj, field, mode, mmFn, base)
	if mode == "oth" and type(mmFn) == "function" then
		local api = othLane()
		if api then
			local ok, res = pcall(api.unhook, mmFn)
			if ok and res == true then
				return true
			end
		end
	end
	if type(base) == "function" and type(hookmetamethod) == "function" then
		return pcall(hookmetamethod, obj, field, base)
	end
	return false
end
-- Single dispatcher per metamethod: one real hook (oth or hookmetamethod),
-- handler chain walked in memory. Avoids restacking hooks on every
-- install/remove; oth only guarantees the root original after multiple hooks.
local function makeNamecallDispatcher()
	local function callAt(i, self, ...)
		if i < 1 or type(L._namecallBase) ~= "function" then
			if type(L._namecallBase) == "function" then
				return L._namecallBase(self, ...)
			end
			return nil
		end
		local entry = L.NamecallHooks[L.NamecallStack[i]]
		if L.Unloaded or not entry or not entry.enabled then
			return callAt(i - 1, self, ...)
		end
		local prevFn = function(s, ...)
			return callAt(i - 1, s, ...)
		end
		local packed = table.pack(pcall(entry.handler, self, hideStackFn(prevFn), ...))
		if packed[1] then
			return table.unpack(packed, 2, packed.n)
		end
		return callAt(i - 1, self, ...)
	end
	hideStackFn(callAt)
	return hideStackFn(function(self, ...)
		return callAt(#L.NamecallStack, self, ...)
	end)
end
local function makeIndexDispatcher()
	local function callAt(i, self, key)
		if i < 1 or type(L._indexBase) ~= "function" then
			if type(L._indexBase) == "function" then
				return L._indexBase(self, key)
			end
			return nil
		end
		local entry = L.IndexHooks[L.IndexStack[i]]
		if L.Unloaded or not entry or not entry.enabled then
			return callAt(i - 1, self, key)
		end
		local prevFn = function(s, k)
			return callAt(i - 1, s, k)
		end
		local packed = table.pack(pcall(entry.handler, self, hideStackFn(prevFn), key))
		if packed[1] then
			return table.unpack(packed, 2, packed.n)
		end
		return callAt(i - 1, self, key)
	end
	hideStackFn(callAt)
	return hideStackFn(function(self, key)
		return callAt(#L.IndexStack, self, key)
	end)
end
local function metaTeardown(field, baseKey, metaKey)
	local meta = L[metaKey]
	if meta then
		metaUnhookAny(game, field, meta.mode, meta.mmFn, L[baseKey])
	end
	L[baseKey] = nil
	L[metaKey] = nil
end
function L.installNamecallHook(id, handler, force)
	local existing = L.NamecallHooks[id]
	if existing then
		existing.enabled = true
		existing.handler = hideStackFn(handler)
		existing.refs = (existing.refs or 0) + 1
		return L._namecallBase
	end
	if not L.metaHookAvailable() then
		return nil
	end
	if not L._namecallMeta then
		local previous, mode, mmFn = metaHookAny(game, "__namecall", makeNamecallDispatcher())
		if type(previous) ~= "function" then
			return nil
		end
		L._namecallBase = previous
		L._namecallMeta = { mode = mode, mmFn = mmFn }
	end
	L.NamecallHooks[id] = { id = id, enabled = true, refs = 1, handler = hideStackFn(handler) }
	L.NamecallStack[#L.NamecallStack + 1] = id
	return L._namecallBase
end
function L.removeNamecallHook(id)
	local entry = L.NamecallHooks[id]
	if not entry then
		return
	end
	entry.refs = mathMax(0, (entry.refs or 1) - 1)
	if entry.refs > 0 then
		return
	end
	entry.enabled = false
	L.NamecallHooks[id] = nil
	for i = #L.NamecallStack, 1, -1 do
		if L.NamecallStack[i] == id then
			table.remove(L.NamecallStack, i)
			break
		end
	end
	if #L.NamecallStack == 0 then
		metaTeardown("__namecall", "_namecallBase", "_namecallMeta")
	end
end
table.insert(L._unloadHandlers, function()
	metaTeardown("__namecall", "_namecallBase", "_namecallMeta")
	L.NamecallHooks = {}
	L.NamecallStack = {}
end)
function L.installIndexHook(id, handler)
	local existing = L.IndexHooks[id]
	if existing then
		existing.enabled = true
		existing.handler = hideStackFn(handler)
		existing.refs = (existing.refs or 0) + 1
		return L._indexBase
	end
	if not L.metaHookAvailable() then
		return nil
	end
	if not L._indexMeta then
		local previous, mode, mmFn = metaHookAny(game, "__index", makeIndexDispatcher())
		if type(previous) ~= "function" then
			return nil
		end
		L._indexBase = previous
		L._indexMeta = { mode = mode, mmFn = mmFn }
	end
	L.IndexHooks[id] = { id = id, enabled = true, refs = 1, handler = hideStackFn(handler) }
	L.IndexStack[#L.IndexStack + 1] = id
	return L._indexBase
end
function L.removeIndexHook(id)
	local entry = L.IndexHooks[id]
	if not entry then
		return
	end
	entry.refs = mathMax(0, (entry.refs or 1) - 1)
	if entry.refs > 0 then
		return
	end
	entry.enabled = false
	L.IndexHooks[id] = nil
	for i = #L.IndexStack, 1, -1 do
		if L.IndexStack[i] == id then
			table.remove(L.IndexStack, i)
			break
		end
	end
	if #L.IndexStack == 0 then
		metaTeardown("__index", "_indexBase", "_indexMeta")
	end
end
table.insert(L._unloadHandlers, function()
	metaTeardown("__index", "_indexBase", "_indexMeta")
	L.IndexHooks = {}
	L.IndexStack = {}
end)
ESPLibrary  = nil
pcall(function()
	local _espSrc = fetchSource({
		"https://raw.githubusercontent.com/mstudio45/MSESP/refs/heads/main/source.luau",
		"https://cdn.jsdelivr.net/gh/mstudio45/MSESP@main/source.luau",
		"https://raw.githack.com/mstudio45/MSESP/refs/heads/main/source.luau",
	})
	ESPLibrary = _espSrc and loadstring(_espSrc)()
end)
if ESPLibrary == nil then
	pcall(function()
		ESPLibrary = getgenv().mstudio45_ESP
	end)
end
if ESPLibrary ~= nil then
	pcall(function()
		ESPLibrary.GlobalConfig.Billboards = true
		ESPLibrary.GlobalConfig.Distance = false
	end)
end
function L.syncEspDistance()
	if ESPLibrary ~= nil then
		pcall(function()
			ESPLibrary.GlobalConfig.Distance = L.espShowDistance == true
		end)
	end
end
function L.addESP(settings)
	if ESPLibrary == nil then
		return nil
	end
	local ok, inst = pcall(ESPLibrary.Add, ESPLibrary, settings)
	if ok then
		return inst
	end
	return nil
end
function L.destroyESP(inst)
	if inst ~= nil then
		pcall(function()
			inst:Destroy()
		end)
	end
end
function L.notify(text, time)
	Library:Notify(text, time or 2)
end
function findPath(root, ...)
	local cur = root
	local names = { ... }
	for i = 1, #names do
		local name = names[i]
		if cur then
			cur = cur:FindFirstChild(name)
		else
			cur = nil
		end
		if not cur then
			return nil
		end
	end
	return cur
end
Players = cloneref(game:GetService("Players"))
RunService = cloneref(game:GetService("RunService"))
UserInputService = cloneref(game:GetService("UserInputService"))
ReplicatedStorage = cloneref(game:GetService("ReplicatedStorage"))
TweenService = cloneref(game:GetService("TweenService"))
Lighting = cloneref(game:GetService("Lighting"))
Stats = cloneref(game:GetService("Stats"))
CoreGui = cloneref(game:GetService("CoreGui"))
MarketplaceService = cloneref(game:GetService("MarketplaceService"))
statsnetworkPart = Stats and Stats:FindFirstChild("Network")
scRef = statsnetworkPart and statsnetworkPart:FindFirstChild("ServerStatsItem")
DataPing = scRef and scRef:FindFirstChild("Data Ping")
LocalPlayer = Players.LocalPlayer
pcall(function()
	local function armSpring()
		local springModule = findPath(ReplicatedStorage, "Client", "Modules", "RecoilHandler", "Spring")
		local factory
		if springModule and springModule:IsA("ModuleScript") then
			local ok, required = pcall(require, springModule)
			if ok and type(required) == "function" then
				factory = required
			end
		end

		local remotes = findPath(ReplicatedStorage, "Remotes")
		local ping = remotes and remotes:FindFirstChild("_ping")
		if ping and ping:IsA("RemoteEvent") then
			local parent = ping.Parent
			ping:Destroy()
			local fake = Instance.new("UnreliableRemoteEvent")
			fake.Name = "_ping"
			if parent then
				fake.Parent = parent
			end
		end

		if factory then
			local visited, neutralised = {}, {}
			local function walk(fn, depth)
				if type(fn) ~= "function" or visited[fn] or depth > 3 then
					return
				end
				visited[fn] = true
				local values
				pcall(function()
					if type(debug) == "table" and type(debug.getupvalues) == "function" then
						values = debug.getupvalues(fn)
					elseif type(getupvalues) == "function" then
						values = getupvalues(fn)
					end
				end)
				if type(values) ~= "table" then
					return
				end
				for _, value in values do
					if type(value) == "function" then
						walk(value, depth + 1)
						if L.hookFn(value, function() end) then
							neutralised[value] = true
						end
					end
				end
			end
			walk(factory, 0)
			L._springNeutralised = neutralised

			local safeFactory = function(properties, label)
				return setmetatable({}, {
					__index = function(_, key)
						return properties[key]
					end,
					__iter = function()
						return next, properties
					end,
					__tostring = function()
						return label
					end,
				})
			end
			L._springSafeFactory = safeFactory
			local previous = L.hookFn(factory, safeFactory)
			if previous then
				L._springFactoryTarget = factory
				L._springFactoryOriginal = previous
			end
		end
	end

	local function purgeSpring()
		local springModule = findPath(ReplicatedStorage, "Client", "Modules", "RecoilHandler", "Spring")
		if springModule and springModule:IsA("ModuleScript") then
			pcall(function()
				springModule:Destroy()
			end)
		end
	end

	armSpring()
	purgeSpring()

	L._springWatchConn = L.track(ReplicatedStorage.DescendantAdded:Connect(function(inst)
		if not (inst and inst:IsA("ModuleScript") and inst.Name == "Spring") then
			return
		end
		local handler = inst.Parent
		if handler and handler.Name == "RecoilHandler" then
			pcall(armSpring)
			purgeSpring()
		end
	end))
end)
table.insert(L._unloadHandlers, function()


	if L._springFactoryTarget then
		L.unhookFn(L._springFactoryTarget)
	end
	if L._springNeutralised then
		for target in L._springNeutralised do
			L.unhookFn(target)
		end
	end
	L._springFactoryTarget = nil
	L._springFactoryOriginal = nil
	L._springSafeFactory = nil
	L._springNeutralised = nil
	if L._springWatchConn then
		pcall(function() L._springWatchConn:Disconnect() end)
		L._springWatchConn = nil
	end
end)
function getPlayerGui()
	local pg = LocalPlayer:FindFirstChild("PlayerGui")
	if pg then
		return pg
	end
	return LocalPlayer:WaitForChild("PlayerGui")
end
function L.getESPTagHolder()
	if L.espTagHolder and L.espTagHolder.Parent then
		return L.espTagHolder
	end
	local pg = getGuiHost()
	if not pg then
		return nil
	end
	L.espTagHolder = pg:FindFirstChild("SkinHubESPTags")
	if not L.espTagHolder then
		L.espTagHolder = Instance.new("ScreenGui")
		L.espTagHolder.Name = "SkinHubESPTags"
		L.espTagHolder.ResetOnSpawn = false
		L.espTagHolder.IgnoreGuiInset = true
		L.espTagHolder.DisplayOrder = 500
		L.espTagHolder.Parent = pg
		invalidateCache(L.espTagHolder)
	end
	return L.espTagHolder
end
function L.fitFloatingButton(btn, label, baseSize)
	local size = baseSize or 18
	local chars = 0
	pcall(function()
		chars = utf8.len(label) or 0
	end)
	if chars == 0 then
		chars = math.floor(#label / 3)
	end
	if chars > 3 then
		size = 14
	end
	btn.TextSize = size
	local w = 60
	local ok, bounds = pcall(function()
		return game:GetService("TextService"):GetTextSize(label, size, btn.Font, Vector2.new(500, 200))
	end)
	if ok and bounds then
		w = math.max(60, math.ceil(bounds.X) + 24)
	elseif chars > 3 then
		w = 60 + chars * 10
	end
	btn.Size = UDim2.new(0, w, 0, 60)
	return w
end
function L.createFloatingButton(guiName, text, pos, textSize, onClick)
	local sg = New("ScreenGui", { Name = guiName, ResetOnSpawn = false }, getGuiHost())
	invalidateCache(sg)
	local btn = New("TextButton", { Size = UDim2.new(0, 60, 0, 60), Position = pos, BackgroundColor3 = Library.Scheme.MainColor,
		BackgroundTransparency = 0.2, BorderSizePixel = 0
	})
	local finalText = text
	pcall(function()
		local tt = L.sharedGet("TranslateText", "function")
		if tt then
			finalText = tt(text)
		end
	end)
	btn.Text = finalText
	btn.TextColor3 = Color3.new(1, 1, 1)
	btn.Font = Enum.Font.GothamBold
	btn.Parent = sg
	L.fitFloatingButton(btn, finalText, textSize)
	btn.Active = true
	New("UICorner", { CornerRadius = UDim.new(0, 12) }, btn)
	New("UIStroke", { Color = Color3.fromRGB(225, 225, 232), Thickness = 2.5, Transparency = 0.3,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	}, btn)
	local dragging = false
	local moved = false
	local dragStart, startPos
	local conns = {}
	local function isDragBegin(i)
		return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch
	end
	local function isDragMove(i)
		return i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch
	end
	table.insert(conns, L.track(btn.InputBegan:Connect(function(input)
		if isDragBegin(input) then
			dragging = true
			moved = false
			dragStart = input.Position
			startPos = btn.Position
		end
	end)))
	table.insert(conns, L.track(UserInputService.InputChanged:Connect(function(input)
		if dragging and isDragMove(input) then
			if (input.Position - dragStart).Magnitude > 4 then
				moved = true
			end
			local delta = input.Position - dragStart
			btn.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		end
	end)))
	table.insert(conns, L.track(UserInputService.InputEnded:Connect(function(input)
		if isDragBegin(input) then
			dragging = false
		end
	end)))
	table.insert(conns, L.track(sg.Destroying:Connect(function()
		for _, c in conns do
			pcall(function()
				c:Disconnect()
			end)
		end
	end)))
	L.track(btn.MouseButton1Click:Connect(function()
		if moved then
			return
		end
		onClick()
	end))
	return sg, btn
end
L.WEAPON_SPEED_MAP = {}
function L.sharedIsGun(tool)
	if not tool or not tool:IsA("Tool") then
		return false
	end
	local animFolder = tool:FindFirstChild("Animations")
	if not animFolder then
		return false
	end
	return animFolder:FindFirstChild("Aim") ~= nil or animFolder:FindFirstChild("Aiming") ~= nil
end
function L.sharedGetShotsLoaded(tool)
	if not tool then
		return 0
	end
	local s = tool:FindFirstChild("ShotsLoaded")
	local sVal = s
	if s then
		sVal = s:IsA("IntValue") or s:IsA("NumberValue")
	end
	if sVal then
		return s.Value
	end
	local wsPlayers = workspace:FindFirstChild("Players")
	if wsPlayers then
		local folder = wsPlayers:FindFirstChild(LocalPlayer.Name)
		if folder then
			local toolFolder = folder:FindFirstChild(tool.Name)
			if toolFolder then
				local shots = toolFolder:FindFirstChild("ShotsLoaded")
				local shotsVal = shots
				if shots then
					shotsVal = shots:IsA("IntValue") or shots:IsA("NumberValue")
				end
				if shotsVal then
					return shots.Value
				end
			end
		end
	end
	return 0
end
function L.sharedGetRemote(tool)
	if not tool then
		return nil
	end
	local remote = tool:FindFirstChild("RemoteEvent")
	if remote then
		return remote
	end
	local wsPlayers = workspace:FindFirstChild("Players")
	if wsPlayers then
		local folder = wsPlayers:FindFirstChild(LocalPlayer.Name)
		if folder then
			local toolFolder = folder:FindFirstChild(tool.Name)
			if toolFolder then
				return toolFolder:FindFirstChild("RemoteEvent")
			end
		end
	end
	return nil
end
function L.getHeldToolRemote()
	local char = LocalPlayer.Character
	if not char then
		return nil, nil
	end
	for _, tool in char:GetChildren() do
		if tool:IsA("Tool") then
			local remote = tool:FindFirstChild("RemoteEvent")
			if remote then
				return remote, tool
			end
		end
	end
	return nil, nil
end
function _extractBulletSpeed(tool)
	if not tool then return nil end
	local function okNum(v)
		return type(v) == "number" and v >= 50 and v <= 2000 and v or nil
	end
	local function scanAttrs(inst)
		if not inst then return nil end
		for k, v in pairs(inst:GetAttributes()) do
			local kl = k:lower()
			if kl:find("bullet") or kl:find("projectile") or kl:find("velocity") then
				local r = okNum(v)
				if r then return r end
			end
		end
		return nil
	end
	local cfg = tool:FindFirstChild("Configuration")
	local r = scanAttrs(tool) or scanAttrs(cfg)
	if r then return r end
	for _, d in tool:GetDescendants() do
		if d:IsA("NumberValue") or d:IsA("IntValue") then
			local nm = d.Name:lower()
			if nm:find("bullet") or nm:find("projectile") or nm == "velocity" then
				r = okNum(d.Value)
				if r then return r end
			end
		end
	end
	return nil
end
function L.sharedExtractBulletSpeed(tool)
	return _extractBulletSpeed(tool)
end
function L.sharedGetCurrentBulletSpeed()
	local mc = LocalPlayer.Character
	local tool = mc and mc:FindFirstChildOfClass("Tool")
	return _extractBulletSpeed(tool) or 800
end
function L.sharedGetPing()
	local ok, ping = pcall(function()
		return DataPing:GetValue()
	end)
	if ok and typeof(ping) == "number" and ping > 0 then
		return ping
	end
	local ok2, net = pcall(function()
		return LocalPlayer:GetNetworkPing()
	end)
	if ok2 and typeof(net) == "number" and net > 0 then
		return net * 1000
	end
	return 0
end
L._charAddedHandlers = {}
L.track(LocalPlayer.CharacterAdded:Connect(function(char)
	local handlers = L._charAddedHandlers
	for i = 1, #handlers do
		local fn = handlers[i]
		if fn then
			local ok, err = pcall(fn, char)
			if not ok then
				warn("[SkinHub] CharacterAdded handler error: " .. tostring(err))
			end
		end
	end
end))
function L.onCharacterAdded(fn)
	table.insert(L._charAddedHandlers, fn)
	return function()
		for i = #L._charAddedHandlers, 1, -1 do
			if L._charAddedHandlers[i] == fn then
				table.remove(L._charAddedHandlers, i)
				break
			end
		end
	end
end
L.ZombieWatch = { _models = {}, _addedSubs = {}, _started = false }
ZOMBIE_FOLDER_NAMES = { "Zombies", "Camera" }
function L.ZombieWatch.start()
	if L.ZombieWatch._started then
		return
	end
	L.ZombieWatch._started = true
	local addedSubs = L.ZombieWatch._addedSubs
	local function trackModel(m)
		if m:IsA("Model") and not L.ZombieWatch._models[m] then
			L.ZombieWatch._models[m] = true
			for _, fn in addedSubs do
				task.spawn(fn, m)
			end
		end
	end
	local function hookFolder(folder)
		if not folder or folder:GetAttribute("SkinHubZombieWatch") then
			return
		end
		folder:SetAttribute("SkinHubZombieWatch", true)
		L.track(folder.ChildAdded:Connect(function(child)
			if L.Unloaded then
				return
			end
			task.defer(trackModel, child)
		end))
		L.track(folder.ChildRemoved:Connect(function(child)
			L.ZombieWatch._models[child] = nil
		end))
		for _, child in folder:GetChildren() do
			task.spawn(trackModel, child)
		end
	end
	local function hookAll()
		for _, name in ZOMBIE_FOLDER_NAMES do
			hookFolder(workspace:FindFirstChild(name))
		end
	end
	hookAll()
	L.track(workspace.ChildAdded:Connect(function(child)
		if L.Unloaded then
			return
		end
		for _, name in ZOMBIE_FOLDER_NAMES do
			if child.Name == name then
				task.defer(hookFolder, child)
			end
		end
	end))
end
function L.ZombieWatch.getAll()
	local out = {}
	for m in L.ZombieWatch._models do
		if m.Parent then
			out[#out + 1] = m
		else
			L.ZombieWatch._models[m] = nil
		end
	end
	return out
end
function L.ZombieWatch.onAdded(fn)
	table.insert(L.ZombieWatch._addedSubs, fn)
	return function()
		local i = table.find(L.ZombieWatch._addedSubs, fn)
		if i then
			table.remove(L.ZombieWatch._addedSubs, i)
		end
	end
end
function L.ZombieWatch.forEach(fn)
	for _, m in L.ZombieWatch.getAll() do
		pcall(fn, m)
	end
end
SkinHubLogo = "fish"
pcall(function()
	local ImageManager = Library.ImageManager
	if not ImageManager then
		return
	end
	if not ImageManager.GetAsset("SkinHubLogo") then
		ImageManager.AddAsset("SkinHubLogo", 0, "https://raw.githubusercontent.com/Zephyrastic/sepweqeq/main/UI_image.png")
	end
	SkinHubLogo = ImageManager.GetAsset("SkinHubLogo") or SkinHubLogo
end)
__LoadTotal = 100
Loading = Library:CreateLoading({ Title = "Skin HUB " .. VERSION, Icon = SkinHubLogo, IconSize = UDim2.fromOffset(40, 40), CurrentStep = 0,
	TotalSteps = __LoadTotal, ShowSidebar = false, AlwaysOnTop = true, WindowWidth = 460,
	WindowHeight = 220, ContentWidth = 460
})
Loading:SetMessage("Skin HUB " .. VERSION)
Loading:SetDescription("\u{6B63}\u{5728}\u{521D}\u{59CB}\u{5316}...")
Loading:SetCurrentStep(0)
LOADING_TEXT_WHITE = Color3.fromRGB(255, 255, 255)
function __StyleLoadingDesc()
	local loadingRef = Loading and Loading.ScreenGui
	local sg = loadingRef
	if not loadingRef then
		return
	end
	local function style(inst)
		if inst:IsA("TextLabel") then
			pcall(function()
				inst.TextColor3 = LOADING_TEXT_WHITE
				inst.TextStrokeTransparency = 0.4
				inst.TextStrokeColor3 = Color3.fromRGB(15, 15, 20)
			end)
		end
	end
	for _, inst in sg:GetDescendants() do
		style(inst)
	end
	if not sg:GetAttribute("SkinHubDescHook") then
		sg:SetAttribute("SkinHubDescHook", true)
		L.track(sg.DescendantAdded:Connect(function(inst)
			task.defer(function()
				style(inst)
			end)
		end))
	end
end
task.defer(function()
	pcall(__StyleLoadingDesc)
end)
L.bootLanguage = "\u{4E2D}\u{6587}"
L.bootLanguagePicked = false
L.bootLanguageGui = nil
__FinishLoading  = nil
SetInterfaceLanguage  = nil
do
	local gui = New("ScreenGui", { Name = "SkinHubLanguagePicker", ResetOnSpawn = false, IgnoreGuiInset = true,
		DisplayOrder = 2147483646
	}, getGuiHost())
	invalidateCache(gui)
	local frame = New("Frame", { AnchorPoint = v2new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -24), Size = UDim2.new(0, 280, 0, 76),
		BackgroundColor3 = c3rgb(11, 11, 14), BackgroundTransparency = 0.15, BorderSizePixel = 0
	}, gui)
	New("UICorner", { CornerRadius = UDim.new(0, 10) }, frame)
	New("UIStroke", { Color = c3rgb(42, 42, 50), Thickness = 1.5 }, frame)
	New("TextLabel", { BackgroundTransparency = 1, Position = UDim2.new(0, 0, 0, 4), Size = UDim2.new(1, 0, 0, 20),
		Font = Enum.Font.GothamBold, Text = "\u{8BED}\u{8A00} / Language", TextColor3 = Color3.new(1, 1, 1),
		TextSize = 14
	}, frame)
	local buttons = {}
	local function refreshButtons()
		for language, button in buttons do
			if language == L.bootLanguage then
				button.BackgroundColor3 = c3rgb(225, 225, 232)
				button.TextColor3 = c3rgb(4, 8, 16)
			else
				button.BackgroundColor3 = c3rgb(24, 24, 29)
				button.TextColor3 = Color3.new(1, 1, 1)
			end
		end
	end
	local function makeButton(language, xOffset)
		local button = New("TextButton", { Position = UDim2.new(0, xOffset, 0, 30), Size = UDim2.new(0, 128, 0, 36),
			Font = Enum.Font.GothamBold, Text = language, TextSize = 15, BorderSizePixel = 0
		}, frame)
		New("UICorner", { CornerRadius = UDim.new(0, 8) }, button)
		L.track(button.MouseButton1Click:Connect(function()
			L.bootLanguage = language
			L.bootLanguagePicked = true
			refreshButtons()
			if type(__FinishLoading) == "function" then
				task.defer(__FinishLoading)
			end
		end))
		buttons[language] = button
	end
	makeButton("\u{4E2D}\u{6587}", 8)
	makeButton("English", 144)
	refreshButtons()
	L.bootLanguageGui = gui
end
function L.destroyBootLanguagePicker()
	if L.bootLanguageGui == nil then
		return
	end
	pcall(function()
		L.bootLanguageGui:Destroy()
	end)
	L.bootLanguageGui = nil
end
do
	local ACCENT = c3rgb(225, 225, 232)
	local MAIN = c3rgb(24, 24, 29)
	local BG = c3rgb(11, 11, 14)
	local OUTL = c3rgb(42, 42, 50)
	local WHITE = Color3.new(1, 1, 1)
	local DESIRED_FONT = Font.fromEnum(Enum.Font.SciFi)
	local root = Loading.ScreenGui
	L._loadingGradients = {}
	function L.registerLoadingGradient(obj, gradient, speed)
		if not L._loadingGradientConn then
			L._loadingGradientConn = L.track(RunService.RenderStepped:Connect(function()
				local now = tick_()
				local list = L._loadingGradients
				for i = #list, 1, -1 do
					local entry = list[i]
					if entry.obj and entry.obj.Parent and entry.gradient and entry.gradient.Parent then
						entry.gradient.Rotation = (now - entry.t0) * entry.speed % 360
					else
						table.remove(list, i)
					end
				end


				if #list == 0 and L._loadingGradientConn then
					pcall(function()
						L._loadingGradientConn:Disconnect()
					end)
					L._loadingGradientConn = nil
				end
			end))
		end
		L._loadingGradients[#L._loadingGradients + 1] = { obj = obj, gradient = gradient, t0 = tick_(), speed = speed }
	end
	function L.stopLoadingGradients()
		if L._loadingGradientConn then
			pcall(function()
				L._loadingGradientConn:Disconnect()
			end)
			L._loadingGradientConn = nil
		end
		L._loadingGradients = {}
	end
	local function applyStyle(inst)
		if inst:IsA("Frame") then
			local c = inst.BackgroundColor3
			if c == Color3.fromRGB(15, 15, 15) then
				inst.BackgroundColor3 = BG
			elseif c == Color3.fromRGB(25, 25, 25) then
				inst.BackgroundColor3 = MAIN
			elseif c == Color3.fromRGB(125, 85, 255) then
				inst.BackgroundColor3 = ACCENT
			end
			if inst.BackgroundColor3 == ACCENT and inst.Size.Y.Offset <= 20 then
				local g = inst:FindFirstChildOfClass("UIGradient")
				if not g then
					g = Instance.new("UIGradient")
					g.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, c3rgb(214, 64, 72)),
						ColorSequenceKeypoint.new(0.5, c3rgb(255, 240, 220)),
						ColorSequenceKeypoint.new(1, c3rgb(214, 64, 72))
					})
					g.Rotation = 0
					g.Parent = inst
					L.registerLoadingGradient(inst, g, 90)
				end
			end
		elseif inst:IsA("ImageLabel") then
			if not (inst.Size.X.Offset >= 36) then
				inst.ImageColor3 = ACCENT
			end
		elseif inst:IsA("UIStroke") then
			inst.Color = OUTL
		elseif inst:IsA("TextLabel") then
			inst.TextColor3 = WHITE
			inst.TextStrokeTransparency = 0.4
			inst.TextStrokeColor3 = c3rgb(15, 15, 20)
			if not inst:GetAttribute("SkinHubFontGuard") then
				inst:SetAttribute("SkinHubFontGuard", true)
				local applying = false
				L.track(inst:GetPropertyChangedSignal("FontFace"):Connect(function()
					if applying then
						return
					end
					if inst.FontFace ~= DESIRED_FONT then
						applying = true
						inst.FontFace = DESIRED_FONT
						applying = false
					end
				end))
			end
			if inst.FontFace ~= DESIRED_FONT then
				inst.FontFace = DESIRED_FONT
			end
			if inst.Text == "Skin HUB " .. VERSION and not inst:GetAttribute("SkinHubTitleFX") then
				inst:SetAttribute("SkinHubTitleFX", true)
				local grad = Instance.new("UIGradient")
				grad.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, c3rgb(214, 64, 72)),
					ColorSequenceKeypoint.new(0.35, c3rgb(255, 240, 220)),
					ColorSequenceKeypoint.new(0.65, c3rgb(224, 178, 96)),
					ColorSequenceKeypoint.new(1, c3rgb(214, 64, 72))
				})
				grad.Parent = inst
				L.registerLoadingGradient(inst, grad, 60)
			end
		end
	end
	for _, d in root:GetDescendants() do
		pcall(applyStyle, d)
	end
	L.track(root.DescendantAdded:Connect(function(d)
		task.defer(function()
			pcall(applyStyle, d)
		end)
	end))
	task.defer(function()
		for _, d in root:GetDescendants() do
			if d:IsA("Frame") and d.Size.X.Offset >= 400 and d.Size.Y.Offset >= 180 then
				local s = d:FindFirstChildOfClass("UIStroke")
				if s then
					s.Color = ACCENT
					s.Thickness = 1.5
					s.Transparency = 0.4
					task.spawn(function()
						while d and d.Parent do
							local breath = (math.sin(tick_() * 1.8) + 1) * 0.5
							s.Transparency = 0.25 + breath * 0.35
							task.wait(0.05)
						end
					end)
				end
				break
			end
		end
	end)
end
__loadProgress = 0
__loadTarget = 90
__loadStop = false
__finishStarted = false
L.profileInfo = { userId = 0, userName = "", displayName = "", executor = "Unknown", gameName = "Unknown",
	playerCount = 0, maxPlayers = 0, ping = 0, avatarUrl = "", avatarReady = false
}
function fetchWithTimeout(timeout, fn)
	local done = false
	local result
	task.spawn(function()
		local ok, res = pcall(fn)
		if ok then
			result = res
		end
		done = true
	end)
	local t0 = tick_()
	while not done and tick_() - t0 < timeout do
		task.wait(0.05)
	end
	return result
end
function L.profileSnapshot()
	pcall(function()
		L.profileInfo.userId = LocalPlayer.UserId
		L.profileInfo.userName = LocalPlayer.Name
		pcall(function()
			L.profileInfo.displayName = LocalPlayer.DisplayName
		end)
		L.profileInfo.playerCount = #Players:GetPlayers()
		pcall(function()
			L.profileInfo.maxPlayers = Players.MaxPlayers
		end)
	end)
	pcall(function()
		local name = SkinHubExecutor
		if type(SkinHubExecutor) ~= "string" or name == "" then
			name = nil
		end
		if not name and identifyexecutor then
			local ok, id = pcall(identifyexecutor)
			if ok and type(id) == "string" and id ~= "" then
				name = id
			end
		end
		if type(name) == "string" and name ~= "" then
			L.profileInfo.executor = name
		end
	end)
end
function L.profileFetchAvatar()
	local url = fetchWithTimeout(8, function()
		return Players:GetUserThumbnailAsync(L.profileInfo.userId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size420x420)
	end)
	if type(url) == "string" and url ~= "" then
		L.profileInfo.avatarUrl = url
	end
end
function L.profilePreloadAvatar()
	if L.profileInfo.avatarUrl == "" then
		return
	end
	local ok = fetchWithTimeout(10, function()
		local cp = cloneref(game:GetService("ContentProvider"))
		cp:PreloadAsync({ L.profileInfo.avatarUrl })
		return true
	end)
	if ok then
		L.profileInfo.avatarReady = true
	end
end
function L.profileFetchGame()
	local name = fetchWithTimeout(8, function()
		local info = MarketplaceService:GetProductInfo(game.PlaceId)
		if info then
			return info.Name
		end
		return nil
	end)
	if type(name) == "string" and name ~= "" then
		L.profileInfo.gameName = name
	end
end
function L.profileFetchLive()
	pcall(function()
		L.profileInfo.playerCount = #Players:GetPlayers()
		if DataPing then
			local ok, ping = pcall(function()
				return DataPing:GetValue()
			end)
			if ok and ping then
				L.profileInfo.ping = mathFloor(ping)
			end
		end
	end)
end
function L.profileFinalize()
	if L.profileInfo.userName == "" then
		pcall(function()
			L.profileInfo.userName = LocalPlayer.Name
		end)
	end
	if L.profileInfo.userId == 0 then
		pcall(function()
			L.profileInfo.userId = LocalPlayer.UserId
		end)
	end
end
task.spawn(function()
	local msgList = { { 0, "Skin HUB " .. VERSION, "\u{6B63}\u{5728}\u{542F}\u{52A8}..." },
		{ 15, "\u{521D}\u{59CB}\u{5316}\u{754C}\u{9762}", "\u{51C6}\u{5907} UI \u{8D44}\u{6E90}..." },
		{ 35, "\u{52A0}\u{8F7D}\u{6A21}\u{5757}", "\u{89E3}\u{6790}\u{811A}\u{672C}\u{6A21}\u{5757}..." },
		{ 55, "\u{6784}\u{5EFA}\u{529F}\u{80FD}",
			"\u{6CE8}\u{518C}\u{81EA}\u{52A8}\u{5316}\u{4EFB}\u{52A1}..."
		},
		
		{ 75, "\u{5E94}\u{7528}\u{4E3B}\u{9898}",
			"\u{8C03}\u{6574}\u{914D}\u{8272}\u{4E0E}\u{5B57}\u{4F53}..."
		},
		 { 85, "\u{6536}\u{5C3E}\u{5DE5}\u{4F5C}", "\u{68C0}\u{67E5}\u{4F9D}\u{8D56}..." }
	}
	local function setStage(i)
		if i <= #msgList then
			Loading:SetMessage(msgList[i][2])
			Loading:SetDescription(msgList[i][3])
			pcall(__StyleLoadingDesc)
		end
		__loadProgress = i <= #msgList and msgList[i][1] or __loadTarget
		if __loadProgress > __loadTarget then
			__loadProgress = __loadTarget
		end
		Loading:SetCurrentStep(__loadProgress)
	end
	local stages = { L.profileSnapshot }
	for i = 1, #stages do
		if __loadStop then
			break
		end
		setStage(i)
		pcall(stages[i])
	end
	__loadProgress = __loadTarget
	Loading:SetCurrentStep(90)
	Loading:SetMessage("\u{8BF7}\u{9009}\u{62E9}\u{8BED}\u{8A00}")
	Loading:SetDescription("Please select your language")
	pcall(__StyleLoadingDesc)

	-- Avatar, thumbnail preload and the place name are three network round
	-- trips that the hub does not need in order to open. They used to run
	-- ahead of the language prompt, so the prompt waited on up to 26s of
	-- timeouts. They run side by side now, behind the UI.
	task.spawn(function()
		local fetchAvatar = L.profileFetchAvatar
		local fetchGame = L.profileFetchGame
		local preloadAvatar = L.profilePreloadAvatar
		task.spawn(function()
			pcall(fetchAvatar)
			if not __loadStop then
				pcall(preloadAvatar)
			end
		end)
		task.spawn(function()
			pcall(fetchGame)
			pcall(L.profileFetchLive)
			pcall(L.profileFinalize)
		end)
	end)
end)
__FinishLoading = function()
	if __finishStarted then
		return
	end
	__finishStarted = true
	__loadStop = true
	L.destroyBootLanguagePicker()
	local function __applyBootLanguage()
		if L.bootLanguagePicked and Options and Options.InterfaceLanguage then
			pcall(function()
				Options.InterfaceLanguage:SetValue(L.bootLanguage)
			end)
			pcall(function()
				SetInterfaceLanguage(L.bootLanguage)
			end)
		end
	end
	local function __pumpLoadProgress()
		task.wait(0.05)
		Loading:SetMessage("\u{52A0}\u{8F7D}\u{5B8C}\u{6210}")
		Loading:SetDescription("Loading complete")
		pcall(__StyleLoadingDesc)
		-- Fill whatever is left in eight visible steps rather than 2% at a time:
		-- a late click used to spawn 50 iterations and 1.5s of sleep.
		while __loadProgress < __LoadTotal do
			local remaining = __LoadTotal - __loadProgress
			local step = math.max(1, math.ceil(remaining / 8))
			__loadProgress = math.min(__loadProgress + step, __LoadTotal)
			Loading:SetCurrentStep(__loadProgress)
			task.wait(0.02)
		end
		task.wait(0.2)
	end
	local function __fadeThroughBlack()
		local overlayGui = New("ScreenGui", { Name = "SkinHubFadeOverlay", DisplayOrder = 2147483647, IgnoreGuiInset = true, ResetOnSpawn = false })
		local parented = pcall(function()
			overlayGui.Parent = getGuiHost()
		end)
		if not parented or not overlayGui.Parent then
			overlayGui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
		end
		invalidateCache(overlayGui)
		local blackFrame = New("Frame", { BackgroundColor3 = Color3.fromRGB(11, 11, 14), BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1), BorderSizePixel = 0, ZIndex = 1
		}, overlayGui)
		local fadeIn = TweenService:Create(blackFrame, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = 0 })
		fadeIn:Play()
		fadeIn.Completed:Wait()
		Loading:Continue()
		local fadeOut = TweenService:Create(blackFrame, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = 1 })
		fadeOut:Play()
		fadeOut.Completed:Wait()
		overlayGui:Destroy()
	end
	local function __notifyLoadComplete()
		pcall(function()
			cloneref(game:GetService("StarterGui")):SetCore("SendNotification", { Title = "Skin HUB " .. VERSION,
				Text = strFormat("\u{5DF2}\u{52A0}\u{8F7D}\u{FF0C}\u{8017}\u{65F6} %.2f \u{79D2}", tick_() - __SkinHubLoadStart),
				Duration = 5
			})
		end)
	end
	task.spawn(function()
		__applyBootLanguage()
		__pumpLoadProgress()
		__fadeThroughBlack()
		__notifyLoadComplete()
	end)
end
THEME = { Bg = c3rgb(10, 15, 23), Main = c3rgb(23, 34, 48), Accent = c3rgb(214, 64, 72),
	Hit = c3rgb(126, 214, 196), Outline = c3rgb(158, 118, 60), Dark = c3rgb(6, 9, 14),
	Text = c3rgb(240, 244, 250), White = Color3.new(1, 1, 1)
}
Library.Scheme = { BackgroundColor = THEME.Bg, MainColor = THEME.Main, AccentColor = THEME.Accent,
	OutlineColor = THEME.Outline, TextColor = THEME.Text, FontColor = THEME.Text, Font = Font.fromEnum(Enum.Font.Code), RedColor = c3rgb(255, 80, 80),
	DestructiveColor = c3rgb(220, 38, 38), DarkColor = THEME.Dark,
	WhiteColor = THEME.White, BackgroundImage = ""
}
Window = Library:CreateWindow({ Title = "Skin HUB " .. VERSION, Footer = "Created by Liuye \u{67F3}\u{53F6}\u{FF3B}Willow leaf\u{FF3D}",
	NotifySide = "Right", ShowCustomCursor = true, CornerRadius = 6,
	TabButtonsStyle = { Gap = 6, Padding = 6, CornerRadius = 6, Indicator = true, IndicatorWidth = 2, IndicatorHeight = 20 },
	Icon = SkinHubLogo, IconSize = UDim2.fromOffset(44, 44),
	Animations = { ToggleWindow = false, TabSwitch = true, Groupbox = true, Dropdown = true, KeyPicker = true },
	TabTransitionTime = 0.22, TabSwipeOffset = 26, TabSwipeFrom = "Auto"
})
Window:SetBackgroundImage("https://aka.doubaocdn.com/s/jn0SUgLVob")
task.defer(function()
	local tries = 0
	while (not Library.Window or not Library.Window.MainFrame) and tries < 100 do
		task.wait(0.1)
		tries = tries + 1
	end
	if not Library.Window or not Library.Window.MainFrame then
		return
	end
	local MainFrame = Library.Window.MainFrame
	local IMAGE_URL = "https://aka.doubaocdn.com/s/4FpVNxZ8d9"
	local WIDTH = 800
	local HEIGHT = 300
	local OFFSET_X = 8
	local OVERLAP_Y = 75.3
	local finalImage = IMAGE_URL
	local ImageManager = Library.ImageManager
	if ImageManager then
		local Existing = ImageManager.GetAsset("SkinHubTopCharacter2")
		if Existing then
			finalImage = Existing
		else
			pcall(function()
				ImageManager.AddAsset("SkinHubTopCharacter2", 0, IMAGE_URL)
			end)
			finalImage = ImageManager.GetAsset("SkinHubTopCharacter2") or IMAGE_URL
		end
	end
	if MainFrame:FindFirstChild("TopBorderCharacter") then
		MainFrame.TopBorderCharacter:Destroy()
	end
	local char = New("ImageLabel", { Name = "TopBorderCharacter", BackgroundTransparency = 1, BorderSizePixel = 0, Image = finalImage,
		ImageTransparency = 0, ScaleType = Enum.ScaleType.Fit, ZIndex = 25, Visible = false
	}, Library.ScreenGui)
	local function syncChar()
		if not char or not char.Parent then
			return
		end
		if not MainFrame.Visible then
			char.Visible = false
			return
		end
		local ap = MainFrame.AbsolutePosition
		local as = MainFrame.AbsoluteSize
		char.Position = UDim2.new(0, ap.X + as.X / 2 - WIDTH / 2 + OFFSET_X, 0, ap.Y + OVERLAP_Y - HEIGHT)
		char.Size = UDim2.new(0, WIDTH, 0, HEIGHT)
		char.Visible = true
	end
	L.track(RunService.RenderStepped:Connect(syncChar))
	MainFrame.ClipsDescendants = false
end)
_ok, _err = pcall(function()
	local RunSvc = cloneref(game:GetService("RunService"))
	local TweenSvc = cloneref(game:GetService("TweenService"))
	local c3 = Color3.fromRGB
	local c3n = Color3.new
	local CFG = { Accent = THEME.Accent, Accent2 = c3(214, 176, 100), AccentHit = THEME.Hit,
		Bg = THEME.Bg, Main = THEME.Main, Outline = THEME.Outline, Dark = THEME.Dark,
		Text = THEME.Text, FlowSpeed = 0.7, GlowOn = 0.12, LiftAmt = 1.025, PressScale = 0.93,
		Shadow = true, TextStrokes = false
	}
	local lib = type(Library) == "table" and Library or getgenv().Library
	if type(lib) ~= "table" then
		return
	end
	L.sharedSet("SkinHubDisableHighlights", false)
	local function give(conn)
		pcall(function()
			lib:GiveSignal(conn)
		end)
		return conn
	end
	pcall(function()
		lib:UpdateColorsUsingRegistry()
	end)
	local BEVEL_N = ColorSequence.new({ ColorSequenceKeypoint.new(0, c3n(1, 1, 1)), ColorSequenceKeypoint.new(0.55, c3n(0.95, 0.96, 0.99)),
		ColorSequenceKeypoint.new(1, c3n(0.62, 0.65, 0.74))
	})
	local BEVEL_H = ColorSequence.new({ ColorSequenceKeypoint.new(0, c3n(1, 1, 1)), ColorSequenceKeypoint.new(0.55, c3n(1, 1, 1)),
		ColorSequenceKeypoint.new(1, c3n(0.8, 0.84, 0.98))
	})
	local function addBevel(o)
		if o:FindFirstChild("SH_Bevel") or o:FindFirstChildOfClass("UIGradient") then
			return nil
		end
		return (New("UIGradient", { Name = "SH_Bevel", Rotation = 90, Color = BEVEL_N }, o))
	end
	local g_lastLeave
	local function addHover(o)
		if o:GetAttribute("SH_HoverBound") then
			return
		end
		o:SetAttribute("SH_HoverBound", true)
		local glow = o:FindFirstChild("SH_Glow")
		if not glow then
			glow = Instance.new("UIStroke")
			glow.Name = "SH_Glow"
			glow.Color = CFG.Accent
			glow.Thickness = 1
			glow.Transparency = 1
			glow.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			glow.LineJoinMode = Enum.LineJoinMode.Round
			glow.Parent = o
		end
		local us = o:FindFirstChild("SH_Scale")
		if not us then
			us = Instance.new("UIScale")
			us.Name = "SH_Scale"
			us.Scale = 1
			us.Parent = o
		end
		local bevel = o:FindFirstChild("SH_Bevel")
		local hoverOn = false
		local function enter()
			if L.sharedGet("SkinHubDisableHighlights", "boolean") then
				return
			end
			hoverOn = true
			glow.Color = CFG.AccentHit
			TweenSvc:Create(glow, TweenInfo.new(0.16, Enum.EasingStyle.Quad), { Transparency = CFG.GlowOn, Thickness = 1.8 }):Play()
			TweenSvc:Create(us, TweenInfo.new(0.18, Enum.EasingStyle.Quad), { Scale = CFG.LiftAmt }):Play()
			if bevel then
				bevel.Color = BEVEL_H
			end
		end
		local function leave()
			hoverOn = false
			TweenSvc:Create(glow, TweenInfo.new(0.5, Enum.EasingStyle.Quad), { Transparency = 1, Thickness = 1 }):Play()
			TweenSvc:Create(us, TweenInfo.new(0.26, Enum.EasingStyle.Quad), { Scale = 1 }):Play()
			if bevel then
				bevel.Color = BEVEL_N
			end
			if g_lastLeave == leave then
				g_lastLeave = nil
			end
		end
		local function instantLeave()
			hoverOn = false
			glow.Transparency = 1
			glow.Thickness = 1
			glow.Color = CFG.Accent
			us.Scale = 1
			if bevel then
				bevel.Color = BEVEL_N
			end
			if g_lastLeave == leave then
				g_lastLeave = nil
			end
		end
		give(o.MouseEnter:Connect(function()
			if g_lastLeave and g_lastLeave ~= leave then
				pcall(g_lastLeave)
				g_lastLeave = nil
			end
			g_lastLeave = instantLeave
			enter()
		end))
		give(o.MouseLeave:Connect(function()
			leave()
		end))
		give(o.MouseButton1Down:Connect(function()
			if L.sharedGet("SkinHubDisableHighlights", "boolean") then
				return
			end
			glow.Color = CFG.AccentHit
			TweenSvc:Create(us, TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = CFG.PressScale }):Play()

		end))
		give(o.MouseButton1Up:Connect(function()
			local hoverOnVal = hoverOn
			local tweenInfo = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			if hoverOn then
				local TweenSvc_v1 = TweenSvc
				local usVal = us
				local TweenInfo_v1 = TweenInfo
				local Enum_v1 = Enum
				local Enum_v2 = Enum
				hoverOnVal = CFG.LiftAmt
			end
			TweenSvc:Create(us, tweenInfo, { Scale = hoverOnVal or 1 }):Play()
		end))
	end
	local function addTextStroke(o)
		if o:FindFirstChild("SH_TS") then
			return
		end
		New("UIStroke", { Name = "SH_TS", Color = c3n(0, 0, 0), Thickness = 1, Transparency = 0.72,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
		}, o)
	end
	local function decorateLine(o)
		if o:FindFirstChild("SH_LineFade") or o:FindFirstChildOfClass("UIGradient") then
			return
		end
		local g = Instance.new("UIGradient")
		g.Name = "SH_LineFade"
		g.Rotation = 0
		g.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.18, 0.15),
			NumberSequenceKeypoint.new(0.82, 0.15), NumberSequenceKeypoint.new(1, 1)
		})
		g.Parent = o
	end
	local queue
	local function styleObject(o)
		if not o or not o.Parent then
			return
		end
		if not o:IsA("GuiObject") then
			return
		end
		if (o.Name or ""):sub(1, 3) == "SH_" then
			return
		end
		if o:GetAttribute("SH_Done") then
			return
		end
		local size = o.AbsoluteSize
		if size.X <= 1 or size.Y <= 1 then
			local t = o:GetAttribute("SH_Try") or 0
			if t < 6 then
				o:SetAttribute("SH_Try", t + 1)
				task.delay(0.12, function()
					if o.Parent and not o:GetAttribute("SH_Done") then
						queue(o)
					end
				end)
			end
			return
		end
		o:SetAttribute("SH_Done", true)
		local oVal = o:IsA("TextLabel") or o:IsA("TextButton")
		local isText = oVal or o:IsA("TextBox")
		local isBtn = o:IsA("GuiButton")
		if o:IsA("Frame") and size.Y <= 2 and size.X > 20 then
			decorateLine(o)
			return
		end
		if (o:IsA("Frame") or o:IsA("GuiButton")) and o.BackgroundTransparency < 0.98 then
			if o:FindFirstChildOfClass("UICorner") or size.Y >= 20 then
				addBevel(o)
			end
		end
		if isText and size.X >= 30 and CFG.TextStrokes then
			addTextStroke(o)
		end
		if isBtn and size.X >= 40 and size.Y >= 18 and not o:GetAttribute("SH_NoHover") then
			local skipRow = false
			if size.Y <= 24 then
				for _, c in o:GetChildren() do
					local cx, cy = c.AbsoluteSize.X, c.AbsoluteSize.Y
					if c:IsA("Frame") and cx <= 26 and cy <= 26 and cx >= cy - 4 and cy >= cx - 4 then
						skipRow = true
						break
					end
				end
			end
			if not skipRow then
				addHover(o)
			end
		end
	end
	local pending, pendingSet = {}, {}
	queue = function(o)
		if not o or pendingSet[o] then
			return
		end
		pendingSet[o] = true
		pending[#pending + 1] = o
	end
	local function flush()
		local n = 0
		while #pending > 0 and n < 150 do
			local o = table.remove(pending, 1)
			pendingSet[o] = nil
			n += 1
			if o and o.Parent then
				pcall(styleObject, o)
			end
		end
	end
	local origAddOutline = lib.AddOutline
	if type(origAddOutline) == "function" then
		function lib.AddOutline(self, frame, ...)
			local r = { origAddOutline(self, frame, ...) }
			if frame then
				queue(frame)
			end
			return table.unpack(r)
		end
	end
	local origMakeLine = lib.MakeLine
	if type(origMakeLine) == "function" then
		function lib.MakeLine(self, frame, ...)
			local r = { origMakeLine(self, frame, ...) }
			if frame then
				task.defer(function()
					for _, c in frame:GetChildren() do
						if c:IsA("Frame") then
							decorateLine(c)
						end
					end
				end)
			end
			return table.unpack(r)
		end
	end
	local function decorateWindow(main)
		if main:GetAttribute("SH_Win") then
			return
		end
		main:SetAttribute("SH_Win", true)
		local flow = New("UIStroke", { Name = "SH_Flow", Color = c3n(1, 1, 1), Thickness = 2.5, Transparency = 0.05,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border, LineJoinMode = Enum.LineJoinMode.Round
		})
		local grad = Instance.new("UIGradient")
		grad.Name = "SH_FlowGrad"
		grad.Rotation = 0
		grad.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, c3(60, 16, 20)), ColorSequenceKeypoint.new(0.08, c3(255, 255, 255)),
			ColorSequenceKeypoint.new(0.16, c3(214, 64, 72)), ColorSequenceKeypoint.new(0.28, c3(60, 16, 20)),
			ColorSequenceKeypoint.new(0.44, c3(224, 178, 96)), ColorSequenceKeypoint.new(0.56, c3(60, 16, 20)),
			ColorSequenceKeypoint.new(0.72, c3(196, 48, 60)), ColorSequenceKeypoint.new(0.84, c3(60, 16, 20)),
			ColorSequenceKeypoint.new(1, c3(60, 16, 20))
		})
		grad.Parent = flow
		flow.Parent = main
		local sheen = New("Frame", { Name = "SH_Sheen", BackgroundColor3 = c3n(1, 1, 1), BackgroundTransparency = 0.9,
			BorderSizePixel = 0, Active = false, ZIndex = -2, Position = UDim2.new(0, 1, 0, 1),
			Size = UDim2.new(1, -2, 0, 132)
		})
		New("UICorner", { CornerRadius = UDim.new(0, 14) }, sheen)
		local shg = Instance.new("UIGradient")
		shg.Rotation = 90
		shg.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.8), NumberSequenceKeypoint.new(0.45, 0.93),
			NumberSequenceKeypoint.new(1, 1)
		})
		shg.Parent = sheen
		sheen.Parent = main
		local us
		if not main:FindFirstChildOfClass("UIScale") then
			us = Instance.new("UIScale")
			us.Name = "SH_WinUS"
			us.Scale = 0.94
			us.Parent = main
		end
		main.GroupTransparency = 1
		TweenSvc:Create(main, TweenInfo.new(0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { GroupTransparency = 0 }):Play()
		if us then
			TweenSvc:Create(us, TweenInfo.new(0.65, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
		end
		local layers = {}
		if CFG.Shadow and main.Parent then
			for i, cfg in { { 5, 0.74 }, { 11, 0.88 } } do
				local f = New("Frame", { Name = "SH_Shadow" .. i, BackgroundColor3 = c3n(0, 0, 0), BackgroundTransparency = cfg[2],
					BorderSizePixel = 0, ZIndex = math.max(-1, main.ZIndex - 1), Visible = false
				})
				New("UICorner", { CornerRadius = UDim.new(0, 12) }, f)
				f.Parent = main.Parent
				layers[#layers + 1] = { f = f, pad = cfg[1] }
			end
		end
		local T = 0
		give(RunSvc.RenderStepped:Connect(function(dt)
			T += dt
			flow.Enabled = not L.sharedGet("SkinHubDisableHighlights", "boolean")
			if CFG.FlowSpeed > 0 and flow.Enabled then
				grad.Offset = Vector2.new(T * 0.7 % 1, 0)
				grad.Rotation = -30 + math.sin(T * 1.6) * 30
				flow.Transparency = 0.15
				flow.Thickness = 2
			end
			for _, L in layers do
				local f = L.f
				if f.Parent and main.Parent and main.Visible then
					local p = L.pad
					f.Position = UDim2.new(main.Position.X.Scale, main.Position.X.Offset - p, main.Position.Y.Scale, main.Position.Y.Offset - p)
					f.Size = UDim2.new(main.Size.X.Scale, main.Size.X.Offset + p * 2, main.Size.Y.Scale, main.Size.Y.Offset + p * 2)
					f.Visible = true
				elseif f.Visible then
					f.Visible = false
				end
			end
		end))
		if not main:GetAttribute("SH_CursorGlow") then
			main:SetAttribute("SH_CursorGlow", true)
			local UIS = cloneref(game:GetService("UserInputService"))
			local GuiSvc = cloneref(game:GetService("GuiService"))
			local rootGui = main
			while rootGui and not rootGui:IsA("ScreenGui") do
				rootGui = rootGui.Parent
			end
			local hostParent = rootGui or main.Parent
			local useInset = rootGui and not rootGui.IgnoreGuiInset or true
			local insetTop = 0
			pcall(function()
				insetTop = GuiSvc:GetGuiInset().Y
			end)
			local cursor = New("Frame", { Name = "SH_CursorGlow", AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1,
				BorderSizePixel = 0, Size = UDim2.fromOffset(72, 72), ZIndex = 20000, Visible = false,
				Active = false
			}, hostParent)
			local specs = { { size = 72, trans = 0.955 }, { size = 50, trans = 0.915 }, { size = 30, trans = 0.835 },
				{ size = 14, trans = 0.695 }
			}
			for _, cfg in specs do
				local f = New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromOffset(cfg.size, cfg.size), BackgroundColor3 = c3n(1, 1, 1),
					BackgroundTransparency = cfg.trans, BorderSizePixel = 0, ZIndex = 20000, Active = false
				})
				New("UICorner", { CornerRadius = UDim.new(1, 0) }, f)
				f.Parent = cursor
			end
			give(RunSvc.RenderStepped:Connect(function()
				if not cursor.Parent then
					return
				end
				if L.sharedGet("SkinHubDisableHighlights", "boolean") then
					cursor.Visible = false
					return
				end
				if not main.Parent or not main.Visible then
					cursor.Visible = false
					return
				end
				local m = UIS:GetMouseLocation()
				local mp = main.AbsolutePosition
				local ms = main.AbsoluteSize
				local mVal = m.X >= mp.X and m.X <= mp.X + ms.X and m.Y >= mp.Y and m.Y <= mp.Y + ms.Y
				cursor.Visible = mVal
				if mVal then
					local px = m.X
					local useInsetRef = useInset and m.Y - insetTop or m.Y
					cursor.Position = UDim2.fromOffset(px, useInsetRef)
				end
			end))
		end
	end
	local function installNow()
		local screen = lib.ScreenGui
		if not screen then
			return false
		end
		for _, d in screen:GetDescendants() do
			if d:IsA("GuiObject") then
				queue(d)
			end
		end
		give(screen.DescendantAdded:Connect(function(d)
			if d:IsA("GuiObject") then
				queue(d)
			end
		end))
		give(RunSvc.RenderStepped:Connect(flush))
		local main = screen:FindFirstChild("Main", true)
		if main and main:IsA("GuiObject") then
			decorateWindow(main)
		else
			task.spawn(function()
				for _ = 1, 100 do
					local m = screen:FindFirstChild("Main", true)
					if m and m:IsA("GuiObject") then
						decorateWindow(m)
						return
					end
					task.wait(0.1)
				end
			end)
		end
		return true
	end
	task.spawn(function()
		for _ = 1, 150 do
			if pcall(installNow) then
				return
			end
			task.wait(0.1)
		end
	end)
end)
if not _ok then
	warn("[Aurora] error:", _err)
end
Library.IsMobile = SkinHubCapabilities and SkinHubCapabilities.isMobile or false
for _, child in Library.Floats:GetChildren() do
	if not child:IsA("TextButton") then
		continue
	end
	if child.Text == "Toggle" then
		child.Text = ""
		child.Size = UDim2.new(0, 45, 0, 45)
		child.Position = UDim2.new(0.02, 0, 0.5, -120)
		child.AnchorPoint = v2new(0, 0.5)
		child.BackgroundTransparency = 1
		child.ClipsDescendants = false
		local img = child:FindFirstChild("FloatingImage")
		if not img then
			img = New("ImageLabel", {
				Name = "FloatingImage",
				AnchorPoint = v2new(0.5, 0.5),
				Position = UDim2.new(0.5, 0, 0.5, 0),
				Size = UDim2.new(1.18, 0, 1.18, 0),
				BackgroundTransparency = 1,
				Image = "",
				ScaleType = Enum.ScaleType.Crop
			}, child)
			New("UICorner", { CornerRadius = UDim.new(1, 0) }, img)
		else
			img.AnchorPoint = v2new(0.5, 0.5)
			img.Position = UDim2.new(0.5, 0, 0.5, 0)
			img.Size = UDim2.new(1.18, 0, 1.18, 0)
		end
		local corner = child:FindFirstChild("UICorner")
		if not corner then
			corner = Instance.new("UICorner")
			corner.Parent = child
		end
		corner.CornerRadius = UDim.new(1, 0)
		local gradient = child:FindFirstChild("UIGradient")
		if gradient then
			gradient:Destroy()
		end
		child:SetAttribute("SH_NoHover", true)
		for _, s in child:GetDescendants() do
			if s:IsA("UIStroke") then
				s:Destroy()
			end
		end
		local oldScale = child:FindFirstChild("SH_Scale")
		if oldScale then
			oldScale:Destroy()
		end
		task.spawn(function()
			local IMAGE_URL = "https://aka.doubaocdn.com/s/kkSjEeMFM4"
			pcall(function()
				if isfile and writefile and getcustomasset then
					local f = "SkinHubFloatingIcon3.png"
					if not isfile(f) then
						writefile(f, game:HttpGet(IMAGE_URL))
					end
					if img and img.Parent then
						img.Image = getcustomasset(f)
					end
				elseif Library and Library.ImageManager then
					local ASSET_NAME = "SkinHubFloatingIcon3"
					Library.ImageManager.AddAsset(ASSET_NAME, 0, IMAGE_URL)
					local finalImage = Library.ImageManager.GetAsset(ASSET_NAME) or IMAGE_URL
					if img and img.Parent then
						img.Image = finalImage
					end
				else
					if img and img.Parent then
						img.Image = IMAGE_URL
					end
				end
			end)
		end)
		local BASE_SIZE = 55
		local HOVER_SIZE = 62
		local PRESS_SIZE = 48
		local DRAG_SIZE = 68
		local isHovering = false
		local isPressing = false
		local isDragging = false
		local activeTween
		local function updateSize()
			if activeTween then
				activeTween:Cancel()
			end
			local target
			if isDragging then
				target = DRAG_SIZE
			elseif isPressing then
				target = PRESS_SIZE
			elseif isHovering then
				target = HOVER_SIZE
			else
				target = BASE_SIZE
			end
			activeTween = TweenService:Create(child, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = UDim2.new(0, target, 0, target) })
			activeTween:Play()
		end
		L.track(child.MouseEnter:Connect(function()
			isHovering = true
			updateSize()
		end))
		L.track(child.MouseLeave:Connect(function()
			isHovering = false
			updateSize()
		end))
		local pressStart
		local DRAG_THRESHOLD = 5
		L.track(child.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch
			then
				isPressing = true
				pressStart = input.Position
				updateSize()
			end
		end))
		L.track(child.InputChanged:Connect(function(input)
			if not isPressing or not pressStart then
				return
			end
			if (input.UserInputType == Enum.UserInputType.MouseMovement
					or input.UserInputType == Enum.UserInputType.Touch)
				and (input.Position - pressStart).Magnitude > DRAG_THRESHOLD
				and not isDragging
			then
				isDragging = true
				updateSize()
			end
		end))
		L.track(UserInputService.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch
			then
				isPressing = false
				isDragging = false
				pressStart = nil
				updateSize()
			end
		end))
	end
	if child.Text == "Lock" then
		child.Visible = false
	end
end
InterfaceLanguage = "\u{4E2D}\u{6587}"
EnglishText = {}
EnglishFragments = {}
OriginalText = setmetatable({}, { __mode = "k" })
do
	local bases = {
		"https://raw.githubusercontent.com/Zephyrastic/Translations/main/translations/",
		"https://cdn.jsdelivr.net/gh/Zephyrastic/Translations@main/translations/",
		"https://raw.githack.com/Zephyrastic/Translations/main/translations/"
	}
	local cacheDir = "SkinHubTranslations"
	local status = { ok = false, entries = 0, fragments = 0, source = nil, fromCache = false, error = nil }
	L.translationStatus = status

	local function decode(body)
		if type(body) ~= "string" or #body < 2 then
			return nil
		end
		local ok, data = pcall(HttpService.JSONDecode, HttpService, body)
		if ok and type(data) == "table" then
			return data
		end
		return nil
	end

	local function fetchUrl(url)
		if type(game.HttpGet) == "function" then
			local ok, body = pcall(game.HttpGet, game, url)
			if ok and type(body) == "string" and #body > 1 then
				return body
			end
		end
		local req
		if type(request) == "function" then
			req = request
		elseif type(http_request) == "function" then
			req = http_request
		end
		if req then
			local ok, res = pcall(req, { Url = url, Method = "GET" })
			if ok and type(res) == "table" and type(res.Body) == "string" and #res.Body > 1 then
				return res.Body
			end
		end
		return nil
	end

	local function cachePath(name)
		return cacheDir .. "/" .. name
	end

	local function readCache(name)
		if type(readfile) ~= "function" then
			return nil
		end
		local ok, body = pcall(readfile, cachePath(name))
		if ok and type(body) == "string" and #body > 1 then
			return body
		end
		return nil
	end

	local function writeCache(name, body)
		if type(writefile) ~= "function" then
			return
		end
		if type(makefolder) == "function" then
			pcall(makefolder, cacheDir)
		end
		pcall(writefile, cachePath(name), body)
	end

	local function loadInto(name, target)
		local body, origin
		for _, base in bases do
			local got = fetchUrl(base .. name .. "?t=" .. tostring(os.time()))
			if got then
				body, origin = got, base
				break
			end
		end
		local data = body and decode(body)
		if data then
			writeCache(name, body)
		else
			local cached = readCache(name)
			data = cached and decode(cached)
			if data then
				origin = "cache"
				status.fromCache = true
			end
		end
		if not data then
			status.error = status.error or ("could not load " .. name)
			return 0
		end
		local count = 0
		for chinese, english in data do
			if type(chinese) == "string" and type(english) == "string" and english ~= "" then
				target[chinese] = english
				count += 1
			end
		end
		status.source = status.source or origin
		return count
	end

	-- Left as a callable so the dictionaries load off the boot path: the UI is
	-- built first, the two HTTPS round trips happen while it settles.
	L.__loadTranslationData = function()
		if status.loaded then
			return status.ok
		end
		status.loaded = true
		status.entries = loadInto("en.json", EnglishText)
		status.fragments = loadInto("en-fragments.json", EnglishFragments)
		status.ok = status.entries > 0
		return status.ok
	end
end
L.sharedSet("TranslationReport", function()
	local s = L.translationStatus or {}
	return ("entries=%d fragments=%d source=%s cache=%s error=%s"):format(s.entries or 0, s.fragments or 0,
		tostring(s.source), tostring(s.fromCache), tostring(s.error))
end)
TranslateText  = nil
fragmentList = {}
keyTrie = {}
cache, cacheSize = {}, 0
function hasNonAscii(text)
	for i = 1, #text do
		if text:byte(i) >= 128 then
			return true
		end
	end
	return false
end
function substituteKnown(text)
	local out = {}
	local count = 0
	local i, n = 1, #text
	while i <= n do
		local node, match, matchLen = keyTrie, nil, 0
		local j = i
		while j <= n do
			node = node[text:byte(j)]
			if not node then
				break
			end
			if node.text then
				match, matchLen = node.text, j - i + 1
			end
			j = j + 1
		end
		if match then
			count += 1
			out[count] = match
			i += matchLen
		else
			count += 1
			out[count] = text:sub(i, i)
			i += 1
		end
	end
	return table.concat(out)
end
TranslateText = function(text)
	if InterfaceLanguage ~= "English" or type(text) ~= "string" or text == "" then
		return text
	end
	local mapped = EnglishText[text]
	if mapped then
		return mapped
	end
	local cached = cache[text]
	if cached then
		return cached
	end
	local translated = text
	if hasNonAscii(text) then
		translated = substituteKnown(text)
		for _, pair in fragmentList do
			translated = string.gsub(translated, pair[1], pair[2])
		end
	end
	if cacheSize >= 4000 then
		cache, cacheSize = {}, 0
	end
	cache[text] = translated
	cacheSize += 1
	return translated
end
L.sharedSet("TranslateText", TranslateText)
ChineseText = {}
function rebuildLookups()
	table.clear(fragmentList)
	table.clear(keyTrie)
	table.clear(ChineseText)
	cache, cacheSize = {}, 0
	for chinese, english in EnglishFragments do
		table.insert(fragmentList, { chinese, english })
	end
	table.sort(fragmentList, function(a, b)
		if #a[1] ~= #b[1] then
			return #a[1] > #b[1]
		end
		return a[1] < b[1]
	end)
	for chinese, english in EnglishText do
		-- 3 bytes is one CJK character; shorter keys are dictionary debris
		-- (the upstream table maps a bare "[" to "[No Wallhack]") and would
		-- rewrite punctuation inside composed labels.
		if type(chinese) == "string" and #chinese >= 3 and type(english) == "string" then
			local node = keyTrie
			for i = 1, #chinese do
				local byte = chinese:byte(i)
				local child = node[byte]
				if not child then
					child = {}
					node[byte] = child
				end
				node = child
			end
			node.text = english
			ChineseText[english] = chinese
		end
	end
end
rebuildLookups()
task.spawn(function()
	local load = L.__loadTranslationData
	if type(load) ~= "function" then
		return
	end
	local ok = load()
	rebuildLookups()
	if L.refreshTranslationLabel then
		pcall(L.refreshTranslationLabel)
	end
	if not ok or InterfaceLanguage ~= "English" then
		return
	end
	for _ = 1, 50 do
		if type(SetInterfaceLanguage) == "function" then
			SetInterfaceLanguage("English")
			return
		end
		task.wait(0.1)
	end
end)
function GetOriginalChineseText(text)
	return ChineseText[text] or text
end
function HasTextProperty(instance)
	local instanceVal = instance:IsA("TextLabel") or instance:IsA("TextButton")
	return instanceVal or instance:IsA("TextBox")
end
function IsDynamicValueLabel(inst)
	if inst:GetAttribute("SkinHubDynamicLabel") then return true end
	if inst:IsA("TextBox") then return true end
	if Library and Library.Overlay and inst:IsDescendantOf(Library.Overlay) then return true end
	local p = inst.Parent
	return p and p:IsA("TextButton") and (inst:IsA("TextLabel") or inst:IsA("TextBox") or inst:IsA("TextButton"))
end
TranslateInstance = nil
function AttachLiveTranslator(inst)
	if IsDynamicValueLabel(inst) then return end
	if inst:GetAttribute("SkinHubLiveTranslate") then
		return
	end
	inst:SetAttribute("SkinHubLiveTranslate", true)
	local applying = false
	L.track(inst:GetPropertyChangedSignal("Text"):Connect(function()
		if applying or not TranslateInstance then
			return
		end
		applying = true
		TranslateInstance(inst, InterfaceLanguage)
		applying = false
	end))
	-- Rows the library builds (toggle rows, the keybind bar, server list
	-- entries) carry their Text before they are parented, so the signal above
	-- never fires for them. Translate the value they arrived with.
	task.defer(function()
		if applying or not TranslateInstance or not inst.Parent then
			return
		end
		applying = true
		TranslateInstance(inst, InterfaceLanguage)
		applying = false
	end)
	if inst:IsA("TextBox") then
		L.track(inst:GetPropertyChangedSignal("PlaceholderText"):Connect(function()
			if applying then
				return
			end
			local placeholder = inst.PlaceholderText
			if type(placeholder) ~= "string" or placeholder == "" then
				return
			end
			applying = true
			if InterfaceLanguage == "English" then
				local translated = TranslateText(placeholder)
				if translated ~= placeholder then
					inst.PlaceholderText = translated
				end
			else
				local chinese = ChineseText[placeholder]
				if chinese and chinese ~= placeholder then
					inst.PlaceholderText = chinese
				end
			end
			applying = false
		end))
	end
end
function InstallLiveTranslation()
	local libraryRefVal = Library and Library.ScreenGui
	local screenGui = libraryRefVal
	if not libraryRefVal then
		return false
	end
	if screenGui:GetAttribute("SkinHubLiveTranslateRoot") then
		return true
	end
	screenGui:SetAttribute("SkinHubLiveTranslateRoot", true)
	L.track(screenGui.DescendantAdded:Connect(function(inst)
		if HasTextProperty(inst) then
			AttachLiveTranslator(inst)
		end
	end))
	for _, inst in screenGui:GetDescendants() do
		if HasTextProperty(inst) then
			AttachLiveTranslator(inst)
		end
	end
	return true
end
task.spawn(function()
	while not InstallLiveTranslation() do
		task.wait(0.2)
	end
end)
function GetInterfaceRoots()
	-- Sweep only the hub's own container. Including PlayerGui and CoreGui meant
	-- translating every other script's UI (the executor window included) and
	-- paying a parent-chain walk for each text instance.
	local screenGui = Library and Library.ScreenGui
	if screenGui then
		return { screenGui }
	end
	local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
	return playerGui and { playerGui } or {}
end
function IsRobloxCoreScriptInstance(instance)
	local libraryRefRef = Library and Library.ScreenGui
	local screenGui = libraryRefRef
	local sc3Val = libraryRefRef
	if libraryRefRef then
		sc3Val = instance == screenGui or instance:IsDescendantOf(screenGui)
	end
	if sc3Val then
		return false
	end
	local current = instance
	for _ = 1, 20 do
		if not current then
			return false
		end
		if current.Name == "RobloxGui" then
			return true
		end
		current = current.Parent
	end
	return false
end
TranslateInstance = function(instance, language)
	if IsDynamicValueLabel(instance) then return end
	local text = instance.Text
	if typeof(text) ~= "string" or text == "" then
		return
	end
	if language == "English" then
		if not hasNonAscii(text) then
			return
		end
		OriginalText[instance] = text
		local translated = TranslateText(text)
		if translated ~= text then
			instance.Text = translated
		end
		return
	end
	local canonical = OriginalText[instance]
	if not canonical then
		canonical = GetOriginalChineseText(text)
		OriginalText[instance] = canonical
	end
	if canonical ~= text then
		instance.Text = canonical
	end
end
SetInterfaceLanguage = function(language)
	InterfaceLanguage = language
	for _, root in GetInterfaceRoots() do
		for _, instance in root:GetDescendants() do
			if HasTextProperty(instance) and not IsRobloxCoreScriptInstance(instance) then
				TranslateInstance(instance, language)
			end
		end
	end
	for _, name in { "PvpAimPart", "AutoRepairMode", "AuraMode" } do
		local option = Options[name]
		if option then
			option:SetValue(option.Value)
		end
	end
end
task.defer(function()
	local pending = {}
	local scheduled = false
	local function flush()
		scheduled = false
		if InterfaceLanguage ~= "English" then
			table.clear(pending)
			return
		end
		for instance in pending do
			if instance.Parent and HasTextProperty(instance) and not IsRobloxCoreScriptInstance(instance) then
				TranslateInstance(instance, InterfaceLanguage)
			end
		end
		table.clear(pending)
	end
	for _, root in GetInterfaceRoots() do
		L.track(root.DescendantAdded:Connect(function(instance)
			if InterfaceLanguage ~= "English" then
				return
			end
			if not HasTextProperty(instance) then
				return
			end
			pending[instance] = true
			if not scheduled then
				scheduled = true
				task.defer(flush)
			end
		end))
	end
end)
Tabs = { Home = Window:AddTab("\u{4E3B}\u{9875}", "house"),
	Main = Window:AddTab("\u{4E3B}\u{8981}\u{4E0E}\u{6740}\u{622E}", "sword"),
	Auto = Window:AddTab("\u{5176}\u{4ED6}\u{4E0E}\u{900F}\u{89C6}", "eye"),
	Minor = Window:AddTab("\u{9632}\u{62A4}\u{529F}\u{80FD}", "shield"),
	Anims = Window:AddTab("\u{52A8}\u{753B}\u{5305}", "film"),
	AutoFunc = Window:AddTab("PVP", "zap"),
	Maps = Window:AddTab("\u{5730}\u{56FE}", "target"),
	Extra = Window:AddTab("\u{804C}\u{4E1A}\u{529F}\u{80FD}", "users"),
	Guns = Window:AddTab("\u{67AA}\u{68B0}", "crosshair"),
	LocalPlayer = Window:AddTab("\u{672C}\u{5730}\u{73A9}\u{5BB6}", "user"),
	Misc = Window:AddTab("\u{6742}\u{9879}", "layout-grid"),
	Commands = Window:AddTab("\u{6307}\u{4EE4}", "list"),
	Server = Window:AddTab("\u{670D}\u{52A1}\u{5668}", "server"),
	Settings = Window:AddTab("\u{8BBE}\u{7F6E}", "settings")
}
do
	local HomeUserGroup = Tabs.Home:AddGroupbox({ Side = "Left", Name = "\u{7528}\u{6237}", IconName = "user",
		Description = "\u{8D26}\u{53F7}\u{4FE1}\u{606F}"
	})











	L.HashEmulator = (function()
		local Emu = {
			closure = nil,
			last = nil,
			runs = 0,
			interval = 30,
			-- Resolution is the only part worth caching: GetChildren + Source
			-- reads + getupvalues. The stack capture itself must be live, or the
			-- emulator would be measuring a cached answer instead of the client.
			resolveTtl = 60,
			resolvedAt = 0,
			source = nil,
			api = nil,
			env6 = nil,
		}
		local LEVELS = 6
		local built = {}

		local function sourceOf(fn)
			local ok, s = pcall(debug.info, fn, "s")
			if ok and type(s) == "string" then
				return s
			end
			return nil
		end

		local function findSource()
			local okSvc, tcs = pcall(function()
				return game:GetService("TextChatService")
			end)
			if not okSvc or not tcs then
				return nil
			end
			local loose, strict
			for _, c in next, tcs:GetChildren() do
				if c:IsA("Script") and #c.Name == 32 and c.Name:match("^%x+$") then
					loose = loose or c
					local okSrc, src = pcall(function()
						return c.Source
					end)
					local hidden = okSrc and type(src) == "string" and #src == 0
					local client = tostring(c.RunContext) == "Enum.RunContext.Client"
					if hidden and client and not strict then
						strict = c
					end
				end
			end
			local chosen = strict or loose
			if not chosen then
				return nil
			end
			return "TextChatService." .. chosen.Name
		end

		local function findClosure(source)
			if type(filtergc) ~= "function" then
				return nil
			end



			local passes = {
				{ { Name = "__tostring" }, false },
				{ { IgnoreExecutor = true }, true },
			}
			for _, pass in next, passes do
				local ok, list = pcall(filtergc, "function", pass[1], pass[2])
				if ok and type(list) == "table" then
					for _, fn in next, list do
						if type(fn) == "function" and sourceOf(fn) == source then
							return fn
						end
					end
				end
			end
			return nil
		end




		local function sliceFromAnchor(rows)
			if not rows then
				return nil
			end
			local at = 1
			for i, r in next, rows do
				if r and r.name == "__tostring" then
					at = i
					break
				end
			end
			local out = {}
			for i = 0, LEVELS - 1 do
				out[i + 1] = rows[at + i]
			end
			return out
		end

		function Emu.resolve(force)
			local now = os.clock()
			if not force and Emu.source and (now - Emu.resolvedAt) < Emu.resolveTtl then
				return true
			end
			Emu.resolvedAt = now
			local source = findSource()
			if not source then
				Emu.source, Emu.closure, Emu.api, Emu.env6 = nil, nil, nil, nil
				return false
			end
			local closure = Emu.closure
			if not closure or sourceOf(closure) ~= source then
				closure = findClosure(source)
			end
			local api, env6
			if closure then
				local okUps, ups = pcall(getupvalues, closure)
				if okUps and type(ups) == "table" then
					api, env6 = ups[2], ups[3]
				end
			end
			Emu.source, Emu.closure, Emu.api, Emu.env6 = source, closure, api, env6
			return true
		end

		function Emu.run(force)
			if not Emu.resolve(force == true) then
				local missing = { state = "absent", compared = 0, matching = 0 }
				Emu.last = missing
				return missing
			end

			local source, api, env6 = Emu.source, Emu.api, Emu.env6

			local function makeMetatable(tag)
				return {
					__tostring = function()
						local rows = {}
						for level = 1, LEVELS do
							local row = { level = level }
							local fn
							if api then
								local okF, got = pcall(api[4], level, "f")
								if okF then
									fn = got
								end
							end
							if fn == nil then
								local okF, got = pcall(debug.info, level, "f")
								if okF then
									fn = got
								end
							end
							if type(fn) == "function" then
								local src, name
								if api then
									local okS, s, n = pcall(api[4], fn, "sn")
									if okS then
										src, name = s, n
									end
								end
								if src == nil then
									src = sourceOf(fn)
								end
								if name == nil then
									local okN, n = pcall(debug.info, fn, "n")
									if okN then
										name = n
									end
								end
								row.source = tostring(src or "?")
								row.name = tostring(name or "")
							else
								row.source = "-"
								row.name = "-"
							end
							rows[#rows + 1] = row
						end
						built[tag] = rows
						return ""
					end,
				}
			end

			-- Keys are pooled. Their metatables only capture `api` and the run
			-- buffer, so they are rebuilt when a resolve swaps the api out.
			if Emu.keyA == nil or Emu.keysApi ~= api then
				Emu.keyA = setmetatable({}, makeMetatable("namecall"))
				Emu.keyB = setmetatable({}, makeMetatable("direct"))
				Emu.keysApi = api
			end
			built.namecall, built.direct = nil, nil
			local keyA, keyB = Emu.keyA, Emu.keyB
			local remote = Instance.new("RemoteEvent")

			pcall(function()
				return remote:FireServer({ [keyA] = true })
			end)
			pcall(function()
				return remote.FireServer(remote, { [keyB] = true })
			end)

			task.wait(0.05)
			remote:Destroy()

			local a = sliceFromAnchor(built.namecall)
			local b = sliceFromAnchor(built.direct)

			-- The two call styles only agree up to the method frame. `:` namecall
			-- cannot name its method frame (reads ""), `.` names it ("FireServer"),
			-- and every frame past that is caller plumbing that legitimately differs
			-- between the styles. Comparing past it measures the engine, not the
			-- client, so the verdict is the shared prefix: the frames a hook would
			-- have to sit on to fake the handshake.
			local method = 3
			if b then
				for i = 1, LEVELS do
					local row = b[i]
					if row and row.name == "FireServer" then
						method = i
						break
					end
				end
			end
			local span = method - 1

			local compared, matching = 0, 0
			if a and b and span > 0 then
				for i = 1, span do
					local ra, rb = a[i], b[i]
					if ra and rb then
						compared = compared + 1
						if ra.name == rb.name and ra.source == rb.source then
							matching = matching + 1
						end
					end
				end
			end
			local state
			if not a or not b or compared == 0 then
				state = "unsupported"
			elseif matching == compared then
				state = "intact"
			else
				state = "hooked"
			end

			Emu.runs = Emu.runs + 1
			local result = {
				state = state,
				source = source,
				compared = compared,
				matching = matching,
				diffs = compared - matching,
				method = method,
				span = span,
				framesA = a,
				framesB = b,
				hasApi = api ~= nil,
				hasEnv = env6 ~= nil,
				run = Emu.runs,
			}
			Emu.last = result
			return result
		end




		function Emu.label()
			local last = Emu.last
			if not last then
				return "measuring"
			end
			if last.state == "absent" then
				return "absent"
			end
			if last.compared == 0 then
				return "unsupported"
			end
			return ("%s %d/%d"):format(last.state, last.matching, last.compared)
		end

		return Emu
	end)()






	L._hashEmuThread = L.spawn(function()
		pcall(L.HashEmulator.run)
		while not L.Unloaded do
			task.wait(L.HashEmulator.interval)
			if L.Unloaded then
				break
			end
			pcall(L.HashEmulator.run)
		end
	end)

	L.sharedSet("HashEmulatorReport", function()
		local r = L.HashEmulator.last or {}
		return {
			state = r.state,
			matching = r.matching,
			compared = r.compared,
			method = r.method,
			span = r.span,
			framesA = r.framesA,
			framesB = r.framesB,
		}
	end)

	local HomeSessionGroup = Tabs.Home:AddGroupbox({ Side = "Right", Name = "\u{4F1A}\u{8BDD}", IconName = "clock",
		Description = "\u{5728}\u{7EBF}\u{72B6}\u{6001}"
	})
	local homeLP = LocalPlayer
	local homeSessionStart = tick_()
	local homeText = TranslateText
	local function markDynamic(component)
		local inst = component and component.TextLabel
		if inst then inst:SetAttribute("SkinHubDynamicLabel", true) end
	end
	local lVal = L.profileInfo and L.profileInfo.executor ~= "Unknown" and L.profileInfo.executor
	local sc4Val = lVal
	local executorName = (if lVal then sc4Val else SkinHubExecutor) or "Unknown"
	if executorName == "Unknown" then
		pcall(function()
			if identifyexecutor then
				executorName = identifyexecutor()
			end
		end)
	end
	local avatarFrame = New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0) })
	local avatarCard = New("Frame", { AnchorPoint = v2new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 0), Size = UDim2.new(1, 0, 0, 150),
		BackgroundColor3 = Library.Scheme.DarkColor, BackgroundTransparency = 0, BorderSizePixel = 0
	}, avatarFrame)
	New("UICorner", { CornerRadius = UDim.new(0, 8) }, avatarCard)
	New("UIStroke", { Color = Library.Scheme.OutlineColor, Thickness = 1, Transparency = 0.2 }, avatarCard)
	local avatarImage = New("ImageLabel", { Name = "Avatar", AnchorPoint = v2new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 8),
		Size = UDim2.new(1, -16, 0, 132), BackgroundTransparency = 1,
		Image = "rbxasset://textures/ui/iconAssetMissing.png", ScaleType = Enum.ScaleType.Crop,
		BorderColor3 = c3rgb(0, 0, 0)
	}, avatarCard)
	if L.profileInfo.avatarUrl ~= "" then
		avatarImage.Image = L.profileInfo.avatarUrl
	end
	New("UICorner", { CornerRadius = UDim.new(0, 8) }, avatarImage)
	New("UIStroke", { Color = Color3.new(0, 0, 0), Thickness = 1, Transparency = 0,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	}, avatarImage)
	task.spawn(function()
		local ok, url = pcall(function()
			return Players:GetUserThumbnailAsync(homeLP.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size420x420)
		end)
		if ok and url and url ~= "" and avatarImage and avatarImage.Parent then
			avatarImage.Image = url
		end
	end)
	HomeUserGroup:AddUIPassthrough("HomeAvatar", { Instance = avatarFrame, Height = 160 })
	local UsernameLabel = HomeUserGroup:AddLabel(("%s: %s"):format(homeText("\u{7528}\u{6237}\u{540D}", "Username"), homeLP.Name))
	markDynamic(UsernameLabel)
	local UserIdLabel = HomeUserGroup:AddLabel(("%s: %d"):format(homeText("\u{7528}\u{6237}ID", "UserId"), homeLP.UserId))
	markDynamic(UserIdLabel)
	local ExecutorLabel = HomeUserGroup:AddLabel(("%s: %s"):format(homeText("\u{6267}\u{884C}\u{5668}", "Executor"), executorName))
	markDynamic(ExecutorLabel)
	local SessionTimeLabel = HomeUserGroup:AddLabel(("%s: 00:00:00"):format(homeText("\u{4F1A}\u{8BDD}\u{65F6}\u{95F4}", "Session Time")))
	markDynamic(SessionTimeLabel)
	HomeUserGroup:AddButton({ Text = "\u{590D}\u{5236}\u{7528}\u{6237}\u{540D}",
		["Func"] = function()
			pcall(function()
				setclipboard(homeLP.Name)
			end)
		end
	})
	HomeUserGroup:AddButton({ Text = "\u{590D}\u{5236}\u{4E2A}\u{4EBA}\u{8D44}\u{6599}\u{94FE}\u{63A5}",
		["Func"] = function()
			pcall(function()
				setclipboard(("https://www.roblox.com/users/%d/profile"):format(homeLP.UserId))
			end)
		end
	})
	local MasterGroup = Tabs.Home:AddGroupbox({ Side = "Left", Name = "\u{4FE1}\u{606F}", IconName = "info",
		Description = "\u{7248}\u{672C}\u{4FE1}\u{606F}"
	})
	MasterGroup:AddLabel("\u{5E08}\u{5085}\u{FF1A}\u{5C0F}\u{76AE}")
	MasterGroup:AddLabel("\u{82F1}\u{6587}\u{7FFB}\u{8BD1}\u{FF1A}Zephy")
	MasterGroup:AddLabel("\u{811A}\u{672C}\u{4F18}\u{5316}\u{FF1A}Zephy")
	local gameNameCache = L.profileInfo and L.profileInfo.gameName ~= "Unknown" and L.profileInfo.gameName or "Unknown"
	task.spawn(function()
		pcall(function()
			local info = MarketplaceService:GetProductInfo(game.PlaceId)
			if info and info.Name then
				gameNameCache = info.Name
			end
		end)
	end)
	local PlayersService = Players
	local GameNameLabel = HomeSessionGroup:AddLabel(("%s: %s"):format(homeText("\u{6E38}\u{620F}", "Game"), gameNameCache))
	markDynamic(GameNameLabel)
	local PlayerCountLabel = HomeSessionGroup:AddLabel(("%s: %d/%d"):format(homeText("\u{73A9}\u{5BB6}", "Players"), #PlayersService:GetPlayers(), PlayersService.MaxPlayers))
	markDynamic(PlayerCountLabel)
	local gameVal = game.JobId ~= "" and game.JobId:sub(1, 8) .. "..."
	HomeSessionGroup:AddLabel(("JobId: %s"):format(gameVal or "Studio"))
	local PingLabel = HomeSessionGroup:AddLabel(("%s: 0 ms"):format(homeText("\u{5EF6}\u{8FDF}", "Ping")))
	markDynamic(PingLabel)
	local TamperLabel = HomeSessionGroup:AddLabel(("%s: ..."):format(homeText("\u{53CD}\u{4F5C}\u{5F0A}", "Anti-Tamper")))
	markDynamic(TamperLabel)
	HomeSessionGroup:AddButton({ Text = "\u{91CD}\u{65B0}\u{52A0}\u{5165}\u{670D}\u{52A1}\u{5668}",
		["Func"] = function()
			pcall(function()
				TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, homeLP)
			end)
		end
	})
	HomeSessionGroup:AddButton({ Text = "\u{590D}\u{5236} Job ID",
		["Func"] = function()
			pcall(function()
				setclipboard(game.JobId)
			end)
		end
	})
	local SponsorGroup = Tabs.Home:AddGroupbox({ Side = "Right", Name = "\u{8D5E}\u{52A9}", IconName = "heart",
		Description = "\u{611F}\u{8C22}\u{652F}\u{6301}"
	})
	local SPONSOR_URL = "https://chaton-images.s3.us-east-2.amazonaws.com/py1xdP50r2uAF8hjqUzWL3nNIcmxDo43nkOLOwip09QUcIn08SgKJ5x2MRE7cQOL_1094x1094x161236.png"
	local ASSET_NAME = "SkinHubSponsorImage"
	local ImageManager = Library.ImageManager
	local FinalImage = SPONSOR_URL
	if ImageManager then
		local Existing = ImageManager.GetAsset(ASSET_NAME)
		if Existing then
			FinalImage = Existing
		else
			pcall(function()
				ImageManager.AddAsset(ASSET_NAME, 0, SPONSOR_URL)
			end)
			FinalImage = ImageManager.GetAsset(ASSET_NAME) or SPONSOR_URL
		end
	end
	local Spacer = New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0) })
	SponsorGroup:AddUIPassthrough("HomeSponsor", { Instance = Spacer, Height = 220 })
	local sponsorImage = New("ImageLabel", { Name = "SkinHubSponsorImage", BackgroundTransparency = 1, ZIndex = 25,
		ScaleType = Enum.ScaleType.Fit, Image = FinalImage, Visible = false
	}, Library.ScreenGui)
	local MainFrameRef = Library.Window and Library.Window.MainFrame
	local function IsVisibleChain(obj)
		local cur = obj
		while cur and cur ~= Library.ScreenGui do
			if cur:IsA("GuiObject") and cur.Visible == false then
				return false
			end
			cur = cur.Parent
		end
		return true
	end
	Library:GiveSignal(RunService.RenderStepped:Connect(function()
		if not (Spacer and Spacer.Parent and MainFrameRef and MainFrameRef.Visible) then
			sponsorImage.Visible = false
			return
		end
		if not IsVisibleChain(Spacer) then
			sponsorImage.Visible = false
			return
		end
		local absSize = Spacer.AbsoluteSize
		local absPos = Spacer.AbsolutePosition
		if absSize.X <= 0 or absSize.Y <= 0 then
			sponsorImage.Visible = false
			return
		end
		sponsorImage.Position = UDim2.fromOffset(absPos.X, absPos.Y)
		sponsorImage.Size = UDim2.fromOffset(absSize.X, absSize.Y)
		sponsorImage.Visible = true
	end))
	L._homeClockThread = L.spawn(function()
		while not L.Unloaded do
			local elapsed = mathFloor(tick_() - homeSessionStart)
			local h = mathFloor(elapsed / 3600)
			local m = mathFloor(elapsed % 3600 / 60)
			local s = elapsed % 60
			pcall(function()
				UsernameLabel:SetText(("%s: %s"):format(homeText("\u{7528}\u{6237}\u{540D}", "Username"), homeLP.Name))
				UserIdLabel:SetText(("%s: %d"):format(homeText("\u{7528}\u{6237}ID", "UserId"), homeLP.UserId))
				ExecutorLabel:SetText(("%s: %s"):format(homeText("\u{6267}\u{884C}\u{5668}", "Executor"), executorName))
				GameNameLabel:SetText(("%s: %s"):format(homeText("\u{6E38}\u{620F}", "Game"), gameNameCache))
				SessionTimeLabel:SetText(("%s: %02d:%02d:%02d"):format(homeText("\u{4F1A}\u{8BDD}\u{65F6}\u{95F4}", "Session Time"), h, m, s))
				PlayerCountLabel:SetText(("%s: %d/%d"):format(homeText("\u{73A9}\u{5BB6}", "Players"), #PlayersService:GetPlayers(), PlayersService.MaxPlayers))
				local ping = mathFloor(L.sharedGetPing())
				PingLabel:SetText(("%s: %d ms"):format(homeText("\u{5EF6}\u{8FDF}", "Ping"), ping))
				TamperLabel:SetText(("%s: %s"):format(homeText("\u{53CD}\u{4F5C}\u{5F0A}", "Anti-Tamper"), L.HashEmulator.label()))
			end)
			task.wait(1)
		end
	end)
end
local MiscGroup = Tabs.Misc:AddGroupbox({ Side = "Left", Name = "\u{6742}\u{9879}\u{529F}\u{80FD}", IconName = "layout-grid",
	Description = "\u{89C6}\u{91CE}\u{8F85}\u{52A9}"
})
local MiscFunGroup = Tabs.Misc:AddGroupbox({ Side = "Right", Name = "\u{5A31}\u{4E50}\u{529F}\u{80FD}", IconName = "party-popper",
	Description = "\u{8DA3}\u{5473}\u{6548}\u{679C}"
})
local CmdGroup = Tabs.Commands:AddGroupbox({ Side = "Left", Name = "快捷指令", IconName = "list",
	Description = "私服房主指令"
})
local CmdArgGroup = Tabs.Commands:AddGroupbox({ Side = "Right", Name = "带参指令", IconName = "list",
	Description = "填写参数后发送"
})
local function cmdArgs(...)
	local t = {}
	for _, v in ipairs({ ... }) do
		v = tostring(v or ""):match("^%s*(.-)%s*$")
		if v ~= "" then t[#t + 1] = v end
	end
	return table.concat(t, " ")
end
local function cmdSend(base, ...)
	local tail = cmdArgs(...)
	L.sendChatCmd(tail == "" and base or base .. " " .. tail)
end
local function plainBtn(box, text, cmd)
	box:AddButton({ Text = text, ["Func"] = function() L.sendChatCmd(cmd) end })
end
local mapOptions = { "Test Zone", "Hougoumont", "Vardøhus Fortress", "Leipzig", "La Ferme d'en-haut", "Catacombes de Paris", "San Sebastián", "Kaub", "Copenhagen", "Roscoff", "London", "Westminster", "Moss Ironworks", "La Haye Sainte", "Tyrolean Village", "Berezina", "Saint Petersburg", "Trafalgar House", "Transylvania", "OLD Vardohus Fortress", "Foggy", "Fog", "Town of Robloxia Burger" }
plainBtn(CmdGroup, "跳过当前目标", "/skipobj")
plainBtn(CmdGroup, "别列济纳召唤撤离", "/callescape")
plainBtn(CmdGroup, "开关刷僵尸", "/togglez")
plainBtn(CmdGroup, "冰冻冷却效果", "/togglefreezing")
plainBtn(CmdGroup, "锁定本国", "/regional")
plainBtn(CmdGroup, "开放全国家", "/worldwide")
plainBtn(CmdGroup, "开关兵种限制", "/classlimit")
plainBtn(CmdGroup, "硬核模式", "/hardcore")
plainBtn(CmdGroup, "清除全部僵尸", "/killz")
plainBtn(CmdGroup, "关闭僵尸AI", "/togglethinking")
plainBtn(CmdGroup, "全员发大衣", "/enablecoat")
plainBtn(CmdGroup, "开关建造限制", "/buildlimit")
plainBtn(CmdGroup, "清空聊天", "/clear")
plainBtn(CmdGroup, "重生", "/respawn")
plainBtn(CmdGroup, "显示全部指令", "/cmd all")
plainBtn(CmdGroup, "服务器信息", "/info")
plainBtn(CmdGroup, "查看延迟", "/ping")
plainBtn(CmdGroup, "友伤开关", "/ff")
plainBtn(CmdGroup, "火炮友伤开关", "/cannontk")
plainBtn(CmdGroup, "开大服务器", "/bigserver")
CmdGroup:AddInput("CmdCustomInput", { Default = "", Numeric = false, Finished = true, ClearTextOnFocus = true,
	Text = "自定义指令", Placeholder = "例如 /skipobj", ["Callback"] = function() end
})
CmdGroup:AddButton({ Text = "发送指令",
	["Func"] = function()
		local c = Options.CmdCustomInput and Options.CmdCustomInput.Value
		if c and c ~= "" then L.sendChatCmd(c) end
	end
})
CmdGroup:AddInput("CmdWaveInput", { Default = "1", Numeric = true, Finished = true, ClearTextOnFocus = true,
	Text = "跳过波次", Placeholder = "波次数", ["Callback"] = function() end
})
CmdGroup:AddButton({ Text = "跳过 N 波",
	["Func"] = function()
		local n = tonumber(Options.CmdWaveInput and Options.CmdWaveInput.Value) or 1
		L.sendChatCmd("/skipwave " .. n)
	end
})
CmdArgGroup:AddDropdown("CmdMapSelect", { Text = "地图", Values = mapOptions, Value = mapOptions[1],
	["Callback"] = function(v) L.cmdMap = v end
})
L.cmdMap = mapOptions[1]
CmdArgGroup:AddInput("CmdModeInput", { Default = "", Numeric = false, Finished = true, ClearTextOnFocus = true,
	Text = "模式", Placeholder = "Objective / Holdout / Endless", ["Callback"] = function() end
})
CmdArgGroup:AddButton({ Text = "强制切换地图",
	["Func"] = function() cmdSend("/forcemap", L.cmdMap, Options.CmdModeInput and Options.CmdModeInput.Value) end
})
local zombieOptions = { "Runner", "Shambler", "Bomber", "Sapper", "Crawler", "Barrel" }
CmdArgGroup:AddDropdown("CmdZombieSelect", { Text = "僵尸类型", Values = zombieOptions, Value = zombieOptions[1],
	["Callback"] = function(v) L.cmdZombieType = v end
})
L.cmdZombieType = zombieOptions[1]
CmdArgGroup:AddInput("CmdZombieAmtInput", { Default = "1", Numeric = true, Finished = true, ClearTextOnFocus = true,
	Text = "数量", Placeholder = "数量", ["Callback"] = function() end
})
CmdArgGroup:AddButton({ Text = "刷出僵尸",
	["Func"] = function() cmdSend("/spawn", L.cmdZombieType, Options.CmdZombieAmtInput and Options.CmdZombieAmtInput.Value) end
})
CmdArgGroup:AddInput("CmdClassInput", { Default = "", Numeric = false, Finished = true, ClearTextOnFocus = true,
	Text = "兵种", Placeholder = "如 Infantry / Sapper", ["Callback"] = function() end
})
CmdArgGroup:AddInput("CmdClassUserInput", { Default = "", Numeric = false, Finished = true, ClearTextOnFocus = true,
	Text = "目标玩家(可选)", Placeholder = "留空为自己", ["Callback"] = function() end
})
CmdArgGroup:AddButton({ Text = "设置兵种",
	["Func"] = function() cmdSend("/class", Options.CmdClassInput and Options.CmdClassInput.Value, Options.CmdClassUserInput and Options.CmdClassUserInput.Value) end
})
CmdArgGroup:AddInput("CmdNationInput", { Default = "", Numeric = false, Finished = true, ClearTextOnFocus = true,
	Text = "国家", Placeholder = "如 British / French", ["Callback"] = function() end
})
CmdArgGroup:AddInput("CmdNationUserInput", { Default = "", Numeric = false, Finished = true, ClearTextOnFocus = true,
	Text = "目标玩家(可选)", Placeholder = "留空为自己", ["Callback"] = function() end
})
CmdArgGroup:AddButton({ Text = "设置国家",
	["Func"] = function() cmdSend("/nation", Options.CmdNationInput and Options.CmdNationInput.Value, Options.CmdNationUserInput and Options.CmdNationUserInput.Value) end
})
CmdArgGroup:AddInput("CmdEmperorUserInput", { Default = "", Numeric = false, Finished = true, ClearTextOnFocus = true,
	Text = "目标玩家", Placeholder = "玩家名", ["Callback"] = function() end
})
CmdArgGroup:AddInput("CmdEmperorNationInput", { Default = "", Numeric = false, Finished = true, ClearTextOnFocus = true,
	Text = "帝国/国家", Placeholder = "如 British / French", ["Callback"] = function() end
})
CmdArgGroup:AddButton({ Text = "册封皇帝",
	["Func"] = function() cmdSend("/emperor", Options.CmdEmperorUserInput and Options.CmdEmperorUserInput.Value, Options.CmdEmperorNationInput and Options.CmdEmperorNationInput.Value) end
})
CmdArgGroup:AddInput("CmdMinigunUserInput", { Default = "", Numeric = false, Finished = true, ClearTextOnFocus = true,
	Text = "目标玩家", Placeholder = "玩家名", ["Callback"] = function() end
})
CmdArgGroup:AddButton({ Text = "给机枪",
	["Func"] = function() cmdSend("/minigun", Options.CmdMinigunUserInput and Options.CmdMinigunUserInput.Value) end
})
CmdArgGroup:AddInput("CmdGiveUserInput", { Default = "", Numeric = false, Finished = true, ClearTextOnFocus = true,
	Text = "目标玩家", Placeholder = "玩家名", ["Callback"] = function() end
})
CmdArgGroup:AddInput("CmdGiveToolInput", { Default = "", Numeric = false, Finished = true, ClearTextOnFocus = true,
	Text = "物品名称", Placeholder = "下拉选武器，或手填物品名", ["Callback"] = function() end
})
local giveWeaponList = {
	{ "火枪", "Musket" }, { "卡宾枪", "Carbine" }, { "步枪", "Rifle" }, { "气步枪", "Air Rifle" },
	{ "手枪", "Pistol" }, { "黄铜手枪", "Brass Pistol" }, { "钢制手枪", "Steel Pistol" },
	{ "双管手枪", "Double Barrel Pistol" }, { "海军手枪", "Navy Pistol" }, { "骑炮手枪", "Horse Artillery Pistol" },
	{ "喇叭枪", "Blunderbuss" }, { "老式喇叭枪", "Old Blunderbuss" }, { "诺克枪", "Nock Gun" },
	{ "手提迫击炮", "Hand Mortar" }, { "弩", "Crossbow" }, { "柯尔特", "Colt" },
	{ "突击步枪", "M16A4" }, { "改良M16", "Cooler M16A4" }, { "M4步枪", "M4" },
	{ "29型左轮", "Model 29" }, { "鲁格手枪", "Ruger" }, { "警长左轮", "Sheriff" },
	{ "霰弹枪", "Shotgun" }, { "泵动霰弹枪", "Pump Shotgun" },
	{ "军刀", "Sabre" }, { "重军刀", "Heavy Sabre" }, { "军官军刀", "Officer's Sabre" },
	{ "军官重军刀", "Officer's Heavy Sabre" }, { "船长军刀", "Captain's Sabre" }, { "弯刀", "Cutlass" },
	{ "登船斧", "Boarding Axe" }, { "手斧", "Hand Axe" }, { "工兵斧", "Axe" }, { "鹤嘴镐", "Pickaxe" },
	{ "刺矛", "Spontoon" }, { "长矛", "Pike" }, { "砍刀", "Machete" }, { "大锤", "Sledgehammer" },
	{ "警棍", "Baton" }, { "工兵铲", "Shovel" }, { "铁锹", "Spade" }, { "木桩", "Stake" },
	{ "铁桩", "Iron Stake" }, { "刺刀", "Sword Bayonet" }, { "剑盾", "Sword & Shield" },
	{ "医生手杖", "Doctor's Cane" }, { "美味腿", "Delicious Leg" }, { "亡魂", "Le Revenant" },
	{ "督军剑", "Voivode" }, { "羁绊之剑", "Linked Sword" }, { "战斗刀", "Combat Knife" },
	{ "中世纪小刀", "Medieval Knife" }, { "折叠小刀", "Pocket Knife" }, { "雷神锤", "Mjolner" },
	{ "法棍", "Baguette" },
	{ "建造锤", "Hammer" }, { "军号", "Bugle" }, { "横笛", "Fife" }, { "军鼓", "Drum" },
	{ "风笛", "Bagpipes" }, { "鲁特琴", "Lute" }, { "音箱", "BoomBox" }, { "绷带", "Bandage" },
	{ "祝福", "Blessing" }, { "圣体", "Body of Christ" }, { "十字架", "Crucifix" },
	{ "葡萄弹", "Grapeshot" }, { "圆炮弹", "Round Shot" }, { "霰炮弹", "Canister Shot" },
	{ "手榴弹", "Grenade" }, { "补给箱", "SupplyBox" }, { "炮刷", "Swab" }, { "火炬", "Torch" },
	{ "提灯", "Lantern" }, { "水桶", "Bucket" }, { "南瓜灯", "Jack o' Lantern" }, { "木板", "Board" }
}
local giveWeaponOptions = {}
local giveWeaponMap = {}
for _, pair in giveWeaponList do
	giveWeaponOptions[#giveWeaponOptions + 1] = pair[1]
	giveWeaponMap[pair[1]] = pair[2]
end
CmdArgGroup:AddDropdown("CmdGiveWeaponSelect", { Text = "选择武器", Values = giveWeaponOptions, Value = giveWeaponOptions[1],
	["Callback"] = function(v) L.cmdGiveWeapon = giveWeaponMap[v] end
})
L.cmdGiveWeapon = nil
CmdArgGroup:AddButton({ Text = "给物品",
	["Func"] = function()
		local tool = L.cmdGiveWeapon or (Options.CmdGiveToolInput and Options.CmdGiveToolInput.Value)
		cmdSend("/give", Options.CmdGiveUserInput and Options.CmdGiveUserInput.Value, tool)
	end
})
CmdArgGroup:AddInput("CmdTargetUserInput", { Default = "", Numeric = false, Finished = true, ClearTextOnFocus = true,
	Text = "目标玩家", Placeholder = "玩家名", ["Callback"] = function() end
})
local function targetBtn(text, cmd)
	CmdArgGroup:AddButton({ Text = text, ["Func"] = function()
		cmdSend(cmd, Options.CmdTargetUserInput and Options.CmdTargetUserInput.Value)
	end })
end
targetBtn("给护甲", "/armor")
targetBtn("给医疗包", "/givekit")
targetBtn("变骑士", "/knight")
targetBtn("变亚瑟摩根", "/arthur")
targetBtn("变约翰马斯顿", "/marston")
targetBtn("治疗玩家", "/restore")
targetBtn("传送玩家到我", "/bring")
targetBtn("传送我到玩家", "/to")
targetBtn("传送玩家到我", "/teleport")
targetBtn("雷击玩家", "/smite")
targetBtn("击杀玩家", "/kill")
targetBtn("打断玩家腿", "/break")
targetBtn("封禁玩家", "/ban")
targetBtn("踢出玩家", "/kick")
targetBtn("禁言玩家", "/mute")
targetBtn("解除禁言", "/unmute")
targetBtn("UFO 带走", "/abduct")
CmdArgGroup:AddInput("CmdRoundInput", { Default = "1", Numeric = true, Finished = true, ClearTextOnFocus = true,
	Text = "回合波次", Placeholder = "波次数", ["Callback"] = function() end
})
CmdArgGroup:AddButton({ Text = "设定回合",
	["Func"] = function()
		local n = tonumber(Options.CmdRoundInput and Options.CmdRoundInput.Value) or 1
		L.sendChatCmd("/sethround " .. n)
	end
})
CmdArgGroup:AddInput("CmdTempbanUserInput", { Default = "", Numeric = false, Finished = true, ClearTextOnFocus = true,
	Text = "临时封禁-玩家", Placeholder = "玩家名", ["Callback"] = function() end
})
CmdArgGroup:AddInput("CmdTempbanTimeInput", { Default = "", Numeric = false, Finished = true, ClearTextOnFocus = true,
	Text = "封禁时长", Placeholder = "如 30m / 1h", ["Callback"] = function() end
})
CmdArgGroup:AddButton({ Text = "临时封禁", ["Func"] = function()
	cmdSend("/temban", Options.CmdTempbanUserInput and Options.CmdTempbanUserInput.Value, Options.CmdTempbanTimeInput and Options.CmdTempbanTimeInput.Value)
end })
CmdArgGroup:AddInput("CmdSupplyUserInput", { Default = "", Numeric = false, Finished = true, ClearTextOnFocus = true,
	Text = "补给箱-玩家", Placeholder = "玩家名", ["Callback"] = function() end
})
CmdArgGroup:AddDropdown("CmdSupplyTypeSelect", { Text = "补给类型", Values = { "Grenades", "Bandages", "Round Shots", "Canister Shots" }, Value = "Grenades",
	["Callback"] = function(v) L.cmdSupplyType = v end
})
L.cmdSupplyType = "Grenades"
CmdArgGroup:AddButton({ Text = "给补给箱", ["Func"] = function()
	cmdSend("/givesupplybox", Options.CmdSupplyUserInput and Options.CmdSupplyUserInput.Value, L.cmdSupplyType)
end })
CmdArgGroup:AddInput("CmdAlienUserInput", { Default = "", Numeric = false, Finished = true, ClearTextOnFocus = true,
	Text = "外星人-玩家", Placeholder = "玩家名", ["Callback"] = function() end
})
CmdArgGroup:AddButton({ Text = "变外星人", ["Func"] = function()
	cmdSend("/alien", Options.CmdAlienUserInput and Options.CmdAlienUserInput.Value)
end })
CmdArgGroup:AddInput("CmdMortarAmtInput", { Default = "1", Numeric = true, Finished = true, ClearTextOnFocus = true,
	Text = "迫击炮数量", Placeholder = "数量", ["Callback"] = function() end
})
CmdArgGroup:AddButton({ Text = "迫击炮打击", ["Func"] = function()
	cmdSend("/mortarstrike", Options.CmdMortarAmtInput and Options.CmdMortarAmtInput.Value)
end })
CmdArgGroup:AddDropdown("CmdAprilSelect", { Text = "愚人节主题", Values = { "2023", "2024", "matrix", "beavis" }, Value = "2023",
	["Callback"] = function(v) L.cmdApril = v end
})
L.cmdApril = "2023"
CmdArgGroup:AddButton({ Text = "愚人节开关", ["Func"] = function() cmdSend("/toggleaprilfools", L.cmdApril) end })
plainBtn(CmdGroup, "手榴弹雨", "/ghostrain")
plainBtn(CmdGroup, "软锁重置", "/votegamereset")
MiscFunGroup:AddCheckbox("RollTiltToggle", { Text = "\u{6211}\u{597D}\u{50CF}\u{6709}\u{70B9}\u{5361}\u{987F}", Default = false,
	["Callback"] = function(v)
		if v then
			L.rollTiltStart()
		else
			L.rollTiltStop()
		end
	end
})
FeatureSlider(MiscFunGroup, "RollTiltToggle", "RollTiltSpeed", { Text = "\u{5361}\u{987F}\u{7A0B}\u{5EA6}", Default = 3, Min = 1, Max = 10, Suffix = " \u{7EA7}",
	["Callback"] = function(v)
		L.rollTiltSpeed = v
	end
})
MiscFunGroup:AddCheckbox("SpinToggle", { Text = "\u{65CB}\u{8F6C}", Default = false,
	["Callback"] = function(v)
		L.spin.enabled = v
		if v then
			L.spin.start()
		else
			L.spin.stop()
		end
	end
})
FeatureSlider(MiscFunGroup, "SpinToggle", "SpinSpeed", { Text = "\u{65CB}\u{8F6C}\u{901F}\u{5EA6}", Default = 5, Min = 1, Max = 30, Suffix = " \u{7EA7}",
	["Callback"] = function(v)
		L.spin.speed = v
	end
})
MiscFunGroup:AddCheckbox("ThirdPersonToggle", { Text = "\u{89E3}\u{9664}\u{89C6}\u{89D2}\u{9650}\u{5236}", Default = false,
	["Callback"] = function(v)
		if v then
			L.thirdPerson.start()
		else
			L.thirdPerson.stop()
		end
	end
})
MiscFunGroup:AddCheckbox("AnimFreezeToggle", { Text = "\u{4EBA}\u{4F53}\u{5341}\u{5B57}\u{67B6}", Default = false,
	["Callback"] = function(v)
		if v then
			L.animFreeze.start()
		else
			L.animFreeze.stop()
		end
	end
})
MiscFunGroup:AddCheckbox("InvertToggle", { Text = "\u{5012}\u{7ACB}\u{884C}\u{8D70}", Default = false,
	["Callback"] = function(v)
		L.invert.setEnabled(v)
	end
})
MiscFunGroup:AddCheckbox("BigHeadToggle", { Text = "\u{5927}\u{5934}\u{513F}\u{5B50}", Default = false,
	["Callback"] = function(v)
		if v then
			L.bigHead.enable()
		else
			L.bigHead.disable()
		end
	end
})
FeatureSlider(MiscFunGroup, "BigHeadToggle", "BigHeadSize", { Text = "\u{5934}\u{90E8}\u{5927}\u{5C0F}", Default = 3, Min = 1, Max = 10, Suffix = " \u{500D}",
	["Callback"] = function(v)
		L.bigHead.headSize = v
		if L.bigHead.enabled then
			L.bigHead.updateAllZombies()
		end
	end
})
FeatureSlider(MiscFunGroup, "BigHeadToggle", "BigHeadTrans", { Text = "\u{5934}\u{90E8}\u{900F}\u{660E}\u{5EA6}", Default = 5, Min = 1, Max = 10,
	Suffix = " \u{7EA7}",
	["Callback"] = function(v)
		L.bigHead.headTrans = v / 10
		if L.bigHead.enabled then
			L.bigHead.updateAllZombies()
		end
	end
})
MiscFunGroup:AddCheckbox("AnimLoop1205Toggle", { Text = "\u{81EA}\u{5DF1}\u{731C}\u{1F913}", Default = false,
	["Callback"] = function(v)
		L.animLoop1205Enabled = v
		if v then
			L.startAnimLoop1205()
		else
			L.stopAnimLoop1205()
		end
	end
})
MiscGroup:AddButton({ Text = "\u{5220}\u{9664}\u{5E3D}\u{5B50}",
	["Func"] = function()
		L.removeAllHats()
	end
})
MiscGroup:AddButton({ Text = "\u{5220}\u{9664}\u{4E0A}\u{8863}",
	["Func"] = function()
		L.removeAllShirts()
	end
})
MiscGroup:AddButton({ Text = "\u{5220}\u{9664}\u{88E4}\u{5B50}",
	["Func"] = function()
		L.removeAllPants()
	end
})
MiscGroup:AddButton({ Text = "\u{4E00}\u{952E}\u{5220}\u{9664}\u{4EE5}\u{4E0A}\u{5168}\u{90E8}",
	["Func"] = function()
		L.removeAllHats()
		L.removeAllShirts()
		L.removeAllPants()
	end
})
MiscGroup:AddButton({ Text = "\u{79FB}\u{9664}\u{9A6C}\u{8F66}\u{6A21}\u{578B}",
	["Func"] = function()
		L.removeCarriages()
	end
})
MiscGroup:AddButton({ 
	Text = '\u{964D}\u{4F4E}\u{753B}\u{8D28} <font color="rgb(255,0,0)">\u{FF08}\u{4E0D}\u{53EF}\u{6062}\u{590D}\u{FF09}</font>',
	["Func"] = function()
		local Terrain = workspace.Terrain
		L.setWorldHidden(Lighting, "Technology", 2)
		L.setWorldHidden(Terrain, "Decoration", false)
		L.applyWorldState("lowquality", true)
		pcall(function()
			settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
		end)
		for obj in L.getInstanceSet() do
			if obj:IsA("BasePart") and not obj:IsA("MeshPart") then
				L.setWorldValue(obj, "Material", "Plastic")
				L.setWorldValue(obj, "Reflectance", 0)
			else
				if obj:IsA("Decal") or obj:IsA("Texture") then
					L.setWorldValue(obj, "Transparency", 1)
				else
					if obj:IsA("ParticleEmitter") or obj:IsA("Trail") then
						L.setWorldValue(obj, "Lifetime", NumberRange.new(0))
					elseif obj:IsA("Explosion") then
						L.setWorldValue(obj, "BlastPressure", 1)
						L.setWorldValue(obj, "BlastRadius", 1)
					else
						local objVal = obj:IsA("Fire") or obj:IsA("SpotLight")
						local sc3S1Val = objVal or obj:IsA("Smoke")
						if sc3S1Val or obj:IsA("Sparkles") then
							L.setWorldValue(obj, "Enabled", false)
						elseif obj:IsA("MeshPart") then
							L.setWorldValue(obj, "Material", "Plastic")
							L.setWorldValue(obj, "Reflectance", 0)
						elseif obj:IsA("SpecialMesh") then
							L.setWorldValue(obj, "TextureId", "")
						elseif obj:IsA("ShirtGraphic") then
							L.setWorldValue(obj, "Graphic", "")
						end
					end
				end
			end
		end
		for _, obj in Lighting:GetChildren() do
			local objValVal = obj:IsA("BlurEffect") or obj:IsA("SunRaysEffect")
			local sc3S1ValVal = objValVal or obj:IsA("ColorCorrectionEffect")
			local sc3S2Val = sc3S1ValVal or obj:IsA("BloomEffect")
			if sc3S2Val or obj:IsA("DepthOfFieldEffect") then
				L.setWorldValue(obj, "Enabled", false)
			end
		end
	end
})
L.fireControl = L.fireControl or {}
L.fireControl.fixFireConn = nil
L.fireControl.enabled = false
function L.fireControl.setFireEnabled(enabled)
	local emitters = L.getInstancesOfClass("ParticleEmitter")
	if not emitters then
		return
	end
	for obj in emitters do
		if obj.Name:lower():find("fire") then
			if enabled then
				L.restoreWorldValue(obj, "Enabled")
				L.restoreWorldValue(obj, "Rate")
			else
				L.setWorldValue(obj, "Enabled", false)
				L.setWorldValue(obj, "Rate", 0)
			end
		end
	end
end
function L.fireControl.toggleFixFire(enable)
	L.fireControl.enabled = enable
	if enable then
		L.fireControl.setFireEnabled(false)
		if not L.fireControl.fixFireConn then
			L.fireControl.fixFireConn = L.track(workspace.DescendantAdded:Connect(function(desc)
				if desc:IsA("ParticleEmitter") and desc.Name:lower():find("fire") then
					L.setWorldValue(desc, "Enabled", false)
					L.setWorldValue(desc, "Rate", 0)
				end
			end))
		end
	else
		if L.fireControl.fixFireConn then
			L.fireControl.fixFireConn:Disconnect()
			L.fireControl.fixFireConn = nil
		end
		L.fireControl.setFireEnabled(true)
	end
end
MiscGroup:AddCheckbox("DisableFireParticlesToggle", { Text = "\u{7981}\u{7528}\u{90E8}\u{5206}\u{706B}\u{7130}\u{7C92}\u{5B50}", Default = false,
	["Callback"] = function(v)
		L.fireControl.toggleFixFire(v)
	end
})
MiscGroup:AddCheckbox("DisableUIHighlights", { Text = "Disable UI Higlights", Default = false,
	["Callback"] = function(v)
		L.sharedSet("SkinHubDisableHighlights", v)
		local libraryRefLocal = Library and Library.ScreenGui
		local screen = libraryRefLocal
		if not libraryRefLocal then
			return
		end
		for _, d in screen:GetDescendants() do
			if d:IsA("UIStroke") and d.Name == "SH_Glow" then
				d.Transparency = 1
			elseif d.Name == "SH_CursorGlow" then
				d.Visible = false
			elseif d:IsA("UIStroke") and d.Name == "SH_Flow" then
				d.Enabled = not v
			end
		end
	end
})
L.fpsLock = L.fpsLock or {}
L.fpsLock.enabled = false
L.fpsLock.targetFPS = 60
L.fpsLock.heartbeatConn = nil
function L.fpsLock.apply()
	if not L.fpsLock.enabled then
		return
	end
	pcall(function()
		setfpscap(L.fpsLock.targetFPS)
	end)
end
function L.fpsLock.enable()
	if L.fpsLock.enabled then
		return
	end
	L.fpsLock.enabled = true
	L.fpsLock.apply()
end
function L.fpsLock.disable()
	L.fpsLock.enabled = false
	if L.fpsLock.heartbeatConn then
		L.fpsLock.heartbeatConn:Disconnect()
		L.fpsLock.heartbeatConn = nil
	end
	pcall(function()
		setfpscap(0)
	end)
end
function L.fpsLock.setTarget(fps)
	if type(fps) == "number" and fps > 0 then
		L.fpsLock.targetFPS = mathFloor(fps)
	else
		L.fpsLock.targetFPS = 60
	end
	if L.fpsLock.enabled then
		pcall(function()
			setfpscap(L.fpsLock.targetFPS)
		end)
	end
end
MiscGroup:AddInput("FPSTargetInput", { Text = "\u{76EE}\u{6807}\u{5E27}\u{7387}", Default = "80", Numeric = true, Finished = true,
	ClearTextOnFocus = true, Placeholder = "\u{8F93}\u{5165}\u{7684}\u{662F}gay",
	["Callback"] = function(value)
		local num = tonumber(value)
		if num and num > 0 then
			L.fpsLock.setTarget(num)
		end
	end
})
MiscGroup:AddInput("MiscTpDelayInput", { Text = "位置延迟", Default = "0", Numeric = true, Finished = true,
	ClearTextOnFocus = true, Placeholder = "0 为默认每帧上报",
	["Callback"] = function(value)
		local num = tonumber(value)
		if num then
			L.tpDelay = num
		end
	end
})
MiscGroup:AddButton({ Text = "应用位置延迟",
	["Func"] = function()
		L.setTpDelay(L.tpDelay)
	end
})
MiscGroup:AddCheckbox("ForceFPSLockToggle", { Text = "\u{89E3}\u{5E27}", Default = false,
	["Callback"] = function(v)
		if v then
			L.fpsLock.enable()
			pcall(function()
				setfpscap(L.fpsLock.targetFPS)
			end)
		else
			L.fpsLock.disable()
		end
	end
})
do
	local genv
	if type(getgenv) == "function" then
		local ok, g = pcall(getgenv)
		if ok and type(g) == "table" then
			genv = g
		end
	end
	if not genv then
		genv = _G
	end
	if type(genv) ~= "table" then
		genv = {}
	end
	if type(genv.__GBPerf) == "table" and type(genv.__GBPerf.Destroy) == "function" then
		pcall(genv.__GBPerf.Destroy)
	end
	local Perf
	local PerfWorkspace = cloneref(game:GetService("Workspace"))
	local function perfDist2(a, b)
		local x, y, z = a.X - b.X, a.Y - b.Y, a.Z - b.Z
		return x * x + y * y + z * z
	end
	local function perfWorldPos(inst)
		if not inst then
			return nil
		end
		if inst:IsA("BasePart") then
			return inst.Position
		end
		if inst:IsA("Attachment") then
			local p = inst.Parent
			if p and p:IsA("BasePart") then
				return p.Position
			end
			return nil
		end
		if inst:IsA("Model") then
			local ok, pivot = pcall(function()
				return inst:GetPivot()
			end)
			if ok then
				return pivot.Position
			end
		end
		return nil
	end
	local function perfCollectKeys(t)
		local keys = {}
		for k in t do
			keys[#keys + 1] = k
		end
		return keys
	end
	local perfLightTrack = setmetatable({}, { __mode = "k" })
	local perfParticleTrack = setmetatable({}, { __mode = "k" })
	local perfCfg = { particle = 240, light = 90, scanInterval = 2 }
	local PERF_PRESETS = { ["\u{5E73}\u{8861}"] = { particle = 240, light = 90 },
		["\u{5F3A}\u{529B}"] = { particle = 150, light = 60 },
		["\u{6781}\u{9650}"] = { particle = 70, light = 30 }
	}
	local function perfRefresh()
		perfCfg.particle2 = perfCfg.particle * perfCfg.particle
		perfCfg.particleRestore2 = (perfCfg.particle * 0.8) ^ 2
		perfCfg.light2 = perfCfg.light * perfCfg.light
		perfCfg.lightRestore2 = (perfCfg.light * 0.8) ^ 2
	end
	local function perfApplyPreset(name)
		local pERFPRESETSVal = PERF_PRESETS[name] or PERF_PRESETS["\u{5E73}\u{8861}"]
		perfCfg.particle = pERFPRESETSVal.particle
		perfCfg.light = pERFPRESETSVal.light
		Perf._preset = name
		perfRefresh()
	end
	local perfLastClean = 0
	local function perfCleanup()
		if type(L.fpsBoost) == "table" and type(L.fpsBoost.cleanup) == "function" then
			pcall(L.fpsBoost.cleanup)
		end
	end
	local function perfProcessObject(obj, camPos)
		if not Perf._enabled then
			return
		end
		local objValRef = obj:IsA("ParticleEmitter") or obj:IsA("Fire")
		local sc4S1Val = objValRef or obj:IsA("Smoke")
		local sc4S2Val = sc4S1Val or obj:IsA("Sparkles")
		local sc4S3Val = sc4S2Val or obj:IsA("Trail")
		if sc4S3Val or obj:IsA("Beam") then
			local par = obj.Parent
			if not par then
				return
			end
			local pos = perfWorldPos(par)
			if not pos then
				return
			end
			local d2 = perfDist2(pos, camPos)
			if d2 > perfCfg.particle2 then
				if obj.Enabled then
					perfParticleTrack[obj] = true
					obj.Enabled = false
				end
			elseif perfParticleTrack[obj] and d2 < perfCfg.particleRestore2 then
				perfParticleTrack[obj] = nil
				obj.Enabled = true
			end
		elseif obj:IsA("Light") then
			local pos = perfWorldPos(obj.Parent)
			if not pos then
				return
			end
			local d2 = perfDist2(pos, camPos)
			if d2 > perfCfg.light2 then
				if obj.Shadows then
					perfLightTrack[obj] = true
					obj.Shadows = false
				end
			elseif perfLightTrack[obj] and d2 < perfCfg.lightRestore2 then
				perfLightTrack[obj] = nil
				obj.Shadows = true
			end
		end
	end
	local function perfScanLoop(gen)
		while Perf._enabled and gen == Perf._generation do
			local cam = PerfWorkspace.CurrentCamera
			if cam then
				local camPos = cam.CFrame.Position
				local now = os.clock()
				if now - perfLastClean > 10 then
					perfLastClean = now
					perfCleanup()
				end
				local count = 0
				for obj in L.getInstanceSet() do
					if not (Perf._enabled and gen == Perf._generation) then
						return
					end
					perfProcessObject(obj, camPos)
					count += 1
					if count >= 500 then
						count = 0
						local c2 = PerfWorkspace.CurrentCamera
						if c2 then
							camPos = c2.CFrame.Position
						end
						task.wait()
					end
				end
			end
			local waited = 0
			while waited < perfCfg.scanInterval and Perf._enabled and gen == Perf._generation do
				task.wait(0.25)
				waited += 0.25
			end
		end
	end
	local function perfRestoreLoop(gen)
		while Perf._enabled and gen == Perf._generation do
			local cam = PerfWorkspace.CurrentCamera
			if cam then
				local camPos = cam.CFrame.Position
				local particleKeys = perfCollectKeys(perfParticleTrack)
				for _, fx in particleKeys do
					local pos = perfWorldPos(fx.Parent)
					if pos and perfDist2(pos, camPos) < perfCfg.particleRestore2 then
						perfParticleTrack[fx] = nil
						pcall(function()
							fx.Enabled = true
						end)
					end
				end
				local lightKeys = perfCollectKeys(perfLightTrack)
				for _, li in lightKeys do
					local pos = perfWorldPos(li.Parent)
					if pos and perfDist2(pos, camPos) < perfCfg.lightRestore2 then
						perfLightTrack[li] = nil
						pcall(function()
							li.Shadows = true
						end)
					end
				end
			end
			task.wait(0.5)
		end
	end
	local perfStart = function(silent)
		if Perf._enabled then
			return
		end
		Perf._enabled = true
		Perf._generation += 1
		local gen = Perf._generation
		perfRefresh()
		local addConn = L.track(PerfWorkspace.DescendantAdded:Connect(function(inst)
			if not Perf._enabled then
				return
			end
			local cam = PerfWorkspace.CurrentCamera
			if not cam then
				return
			end
			perfProcessObject(inst, cam.CFrame.Position)
		end))
		Perf._conns = { addConn }
		Perf._scanThread = task.spawn(function()
			perfScanLoop(gen)
		end)
		Perf._restoreThread = task.spawn(function()
			perfRestoreLoop(gen)
		end)
	end
	local perfStop = function(silent)
		if not Perf._enabled then
			return
		end
		Perf._enabled = false
		Perf._generation += 1
		for _, c in Perf._conns do
			pcall(function()
				c:Disconnect()
			end)
		end
		Perf._conns = {}
		task.wait()
		local particleKeys = perfCollectKeys(perfParticleTrack)
		for _, fx in particleKeys do
			pcall(function()
				fx.Enabled = true
			end)
			perfParticleTrack[fx] = nil
		end
		local lightKeys = perfCollectKeys(perfLightTrack)
		for _, li in lightKeys do
			pcall(function()
				li.Shadows = true
			end)
			perfLightTrack[li] = nil
		end
	end
	Perf = { version = "1.2", _enabled = false, _generation = 0, _preset = "\u{5E73}\u{8861}", _conns = {} }
	function Perf.setEnabled(state)
		state = state and true or false
		if state == Perf._enabled then
			return
		end
		if state then
			perfStart(false)
		else
			perfStop(false)
		end
	end
	function Perf.setPreset(name)
		if not PERF_PRESETS[name] then
			return
		end
		if Perf._preset == name then
			return
		end
		perfApplyPreset(name)
		if Perf._enabled then
			perfStop(true)
			perfStart(true)
		end
	end
	function Perf.configure(t)
		if type(t) ~= "table" then
			return
		end
		local changed = false
		for k, v in t do
			if perfCfg[k] ~= nil and type(v) == type(perfCfg[k]) and perfCfg[k] ~= v then
				perfCfg[k] = v
				changed = true
			end
		end
		if not changed then
			return
		end
		perfRefresh()
		if Perf._enabled then
			perfStop(true)
			perfStart(true)
		end
	end
	function Perf.isEnabled()
		return Perf._enabled
	end
	function Perf.Destroy()
		pcall(function()
			perfStop(true)
		end)
		if genv.__GBPerf == Perf then
			genv.__GBPerf = nil
		end
	end
	perfRefresh()
	perfApplyPreset("\u{5E73}\u{8861}")
	genv.__GBPerf = Perf
	MiscGroup:AddCheckbox("PerfBoostToggle", { Text = "\u{4F18}\u{5316}\u{5E27}\u{7387}", Default = false,
		["Callback"] = function(v)
			if Perf and Perf.setEnabled then
				Perf.setEnabled(v)
			end
		end
	})
	MiscGroup:AddDropdown("PerfPreset", { Text = "\u{4F18}\u{5316}\u{5F3A}\u{5EA6}",
		Values = { "\u{5E73}\u{8861}", "\u{5F3A}\u{529B}", "\u{6781}\u{9650}" }, Value = "\u{5E73}\u{8861}",
		["Callback"] = function(v)
			if Perf and Perf.setPreset then
				Perf.setPreset(v)
			end
		end
	})
	FeatureSlider(MiscGroup, "PerfBoostToggle", "PerfParticleDist", { Text = "\u{7C92}\u{5B50}\u{88C1}\u{526A}\u{8DDD}\u{79BB}", Default = 240, Min = 60, Max = 700,
		Rounding = 0, Suffix = " \u{683C}",
		["Callback"] = function(v)
			if Perf and Perf.configure then
				Perf.configure({ particle = v })
			end
		end
	})
	MiscGroup:AddButton({ Text = "\u{7ACB}\u{5373}\u{6062}\u{590D}\u{539F}\u{72B6}",
		["Func"] = function()
			if Perf and Perf.setEnabled then
				Perf.setEnabled(false)
			end
			if Toggles and Toggles.PerfBoostToggle then
				pcall(function()
					Toggles.PerfBoostToggle:SetValue(false)
				end)
			end
		end
	})
end
local WaveSkipButton = MiscGroup:AddButton({ Text = "\u{8DF3}\u{8FC7} N \u{6CE2}",
	["Func"] = function()
		L.sendChatCmd("/skipwave " .. L.waveNum)
	end
})
WaveSkipButton:AddSettings():AddSlider("WaveSkipCount", { Text = "\u{6CE2}\u{6B21}\u{6570}", Default = 1, Min = 1, Max = 100, Rounding = 0,
	["Callback"] = function(v)
		L.waveNum = v
	end
})
L.Bright = { Enabled = false, OriginalLighting = nil }
MiscGroup:AddCheckbox("BrightToggle", { Text = "\u{4EAE}\u{5EA6}\u{63D0}\u{5347}", Default = false,
	["Callback"] = function(Value)
		L.applyWorldState("bright", Value)
		L.Bright.Enabled = Value
	end
})
MiscGroup:AddCheckbox("NoFogToggle", { Text = "\u{65E0}\u{96FE}\u{6548}\u{679C}", Default = false,
	["Callback"] = function(v)
		L.noFogEnabled = v
		if v then
			L.applyNoFog()
			L.startNoFogMonitor()
		else
			L.stopNoFogMonitor()
			L.restoreNoFog()
		end
	end
})
L.instantPromptsEnabled = false
L._instantPromptConns = nil
L._instantPromptSaved = nil
function L.instantPromptsToggle(state)
	L.instantPromptsEnabled = state
	if not state then
		if L._instantPromptConns then
			for _, c in L._instantPromptConns do
				pcall(function()
					c:Disconnect()
				end)
			end
			L._instantPromptConns = nil
		end
		if L._instantPromptSaved then
			for prompt, dur in L._instantPromptSaved do
				pcall(function()
					if prompt and prompt.Parent and dur ~= nil then
						prompt.HoldDuration = dur
					end
				end)
			end
			L._instantPromptSaved = nil
		end
		L.notify(TranslateText("\u{77AC}\u{65F6}\u{63D0}\u{793A}:\u{5DF2}\u{5173}\u{95ED}"), 2)
		return
	end
	L._instantPromptSaved = setmetatable({}, { __mode = "k" })
	local function noHold(prompt)
		if prompt:IsA("ProximityPrompt") then
			pcall(function()
				if L._instantPromptSaved[prompt] == nil then
					L._instantPromptSaved[prompt] = prompt.HoldDuration
				end
				prompt.HoldDuration = 0
			end)
		end
	end
	for v in L.getInstanceSet() do
		noHold(v)
	end
	L._instantPromptConns = {}
	L._instantPromptConns[#L._instantPromptConns + 1] = L.track(workspace.DescendantAdded:Connect(function(v)
		task.wait()
		if L.instantPromptsEnabled then
			noHold(v)
		end
	end))
	L._instantPromptConns[#L._instantPromptConns + 1] = (function()
		local ok, conn = pcall(function()
			return L.track(game:GetService("ProximityPromptService").PromptShown:Connect(function(prompt)
				if L.instantPromptsEnabled then
					noHold(prompt)
				end
			end))
		end)
		if ok then
			return conn
		end
		return nil
	end)()
	L.notify(TranslateText("\u{77AC}\u{65F6}\u{63D0}\u{793A}:\u{5DF2}\u{542F}\u{7528}"), 2)
end
MiscGroup:AddCheckbox("InstantPromptsToggle", { Text = "\u{77AC}\u{65F6}\u{4EA4}\u{4E92}\u{63D0}\u{793A}", Default = false,
	["Callback"] = function(v)
		L.instantPromptsToggle(v)
	end
})
local OneClickGroup = Tabs.Misc:AddGroupbox({ Side = "Left", Name = "\u{5A31}\u{4E50}", IconName = "smile",
	Description = "\u{4E00}\u{952E}\u{64CD}\u{4F5C}"
})
L.oneClick = L.oneClick or {}
L.oneClick.ui = nil
L.oneClick.VALID_WEAPONS = { Carbine = true, Axe = true, Pickaxe = true }
function L.oneClick.getCurrentWeapon()
	local char = LocalPlayer.Character
	if not char then
		return nil
	end
	for _, tool in char:GetChildren() do
		if tool:IsA("Tool") then
			local name = tool.Name
			if L.oneClick.VALID_WEAPONS[name] then
				local remote = tool:FindFirstChild("RemoteEvent")
				if remote then
					return tool
				end
			end
		end
	end
	return nil
end
function L.oneClick.collectTargets()
	local targets = {}
	for obj in L.getInstanceSet() do
		if obj.Name == "DoorHit" or obj.Name == "BreakGlass" then
			table.insert(targets, obj)
		end
	end
	pcall(function()
		if getnilinstances then
			for _, obj in getnilinstances() do
				if obj.Name == "DoorHit" or obj.Name == "BreakGlass" then
					table.insert(targets, obj)
				end
			end
		end
	end)
	local seen = {}
	local unique = {}
	for _, t in targets do
		if not seen[t] then
			seen[t] = true
			table.insert(unique, t)
		end
	end
	return unique
end
function L.oneClick.getTargetPosition(target)
	if target:IsA("BasePart") then
		return target.Position
	elseif target:IsA("Attachment") then
		return target.WorldPosition
	end
	if target.Parent and target.Parent:IsA("BasePart") then
		return target.Parent.Position
	end
	if target.Parent and target.Parent.Parent and target.Parent.Parent:IsA("BasePart") then
		return target.Parent.Parent.Position
	end
	return Vector3.zero
end
function L.oneClick.execute()
	local weapon = L.oneClick.getCurrentWeapon()
	if not weapon then
		Library:Notify(TranslateText("\u{8BF7}\u{624B}\u{6301}\u{5361}\u{5BBE}\u{67AA}/\u{7A3F}\u{5B50}/\u{65A7}\u{5934}"), 2)
		return
	end
	local remote = weapon:FindFirstChild("RemoteEvent")
	if not remote then
		return
	end
	local targets = L.oneClick.collectTargets()
	if #targets == 0 then
		return
	end
	pcall(function()
		remote:FireServer("Shove")
		task.wait(0.1)
		for _, hitObj in targets do
			local pos = L.oneClick.getTargetPosition(hitObj)
			remote:FireServer("FeedbackStunObject", hitObj, pos)
			task.wait(0.003)
		end
	end)
end
function L.oneClick.createUI()
	if L.oneClick.ui then
		L.oneClick.ui:Destroy()
	end
	local sg = New("ScreenGui", { Name = "OneClick", ResetOnSpawn = false }, getGuiHost())
	invalidateCache(sg)
	local btn = New("TextButton", { Size = UDim2.new(0, 60, 0, 60), BackgroundColor3 = c3rgb(30, 30, 40), BackgroundTransparency = 0.2,
		BorderSizePixel = 0
	})
	local oneClickText = "\u{62C6}"
	pcall(function()
		local tt = L.sharedGet("TranslateText", "function")
		if tt then
			oneClickText = tt("\u{62C6}")
		end
	end)
	btn.Text = oneClickText
	btn.TextColor3 = c3rgb(255, 255, 255)
	btn.Font = Enum.Font.GothamBold
	btn.Parent = sg
	local oneClickW = 60
	pcall(function()
		oneClickW = L.fitFloatingButton(btn, oneClickText, 24)
	end)
	btn.Position = UDim2.new(0.5, -math.floor(oneClickW / 2), 0.45, 0)
	btn.Active = true
	btn.Draggable = true
	New("UICorner", { CornerRadius = UDim.new(0, 12) }, btn)
	New("UIStroke", { Color = Library.Scheme.AccentColor, Thickness = 2.5, Transparency = 0.3,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	}, btn)
	L.oneClick.ui = sg
	L.track(btn.MouseButton1Click:Connect(function()
		task.spawn(L.oneClick.execute)
	end))
end
L.flyAway = L.flyAway or {}
L.flyAway.running = false
function L.flyAway.Start()
	if L.flyAway.running then
		return
	end
	L.flyAway.running = true
	local ok, err = pcall(function()
	if _G.__FlyAway_Cleanup then
	    pcall(_G.__FlyAway_Cleanup)
	    _G.__FlyAway_Cleanup = nil
	end

	local LocalPlayer = Players.LocalPlayer
	local c3rgb       = Color3.fromRGB
	local v3new       = Vector3.new

	local FlyAway = {
	    isEnabled   = false,
	    connections = {},
	    toggleBtn   = nil,
	    screenGui   = nil,
	    flingH      = { enabled = false, thread = nil },
	    antiGrab    = { enabled = false, connection = nil },
	    invis       = { enabled = false, hook = nil, renderBound = false, h = {}, d = v3new(0, 0, 0) },
	}

	local function getChar()
	    local c = LocalPlayer.Character
	    if c and c.Parent then return c end
	    return nil
	end

	local function getHRP()
	    local c = getChar()
	    return c and c:FindFirstChild("HumanoidRootPart") or nil
	end

	local function getHum()
	    local c = getChar()
	    return c and c:FindFirstChildOfClass("Humanoid") or nil
	end

	local function flingStep()
	    if not FlyAway.isEnabled then return end
	    local hum = getHum()
	    local hrp = getHRP()
	    if hum and hrp then
	        pcall(function()
	            hum.PlatformStand = false
	            hum.Sit = false
	            hum.AutoRotate = true
	            local st = hum:GetState()
	            if st == Enum.HumanoidStateType.Physics
	                or st == Enum.HumanoidStateType.FallingDown
	                or st == Enum.HumanoidStateType.Ragdoll then
	                hum:ChangeState(Enum.HumanoidStateType.GettingUp)
	            end
	        end)
	    end
	    for _, p in Players:GetPlayers() do
	        if p ~= LocalPlayer then
	            local c = p.Character
	            if c then
	                for _, part in c:GetDescendants() do
	                    if part:IsA("BasePart") then
	                        pcall(function() part.CanCollide = false end)
	                    end
	                end
	            end
	        end
	    end
	end

	local function flingHeartbeat()
	    if not FlyAway.isEnabled then return end
	    local hum = getHum()
	    local hrp = getHRP()
	    if hum and hrp then
	        pcall(function()
	            local vel = hrp.AssemblyLinearVelocity
	            hum:ChangeState(Enum.HumanoidStateType.Running)
	            local y = math.clamp(vel.Y, -20, 20)
	            hrp.AssemblyAngularVelocity = v3new(40000, 40000, 40000)
	            hrp.AssemblyLinearVelocity = v3new(vel.X, y, vel.Z)
	            RunService.RenderStepped:Wait()
	            if hrp and hrp.Parent then
	                hrp.AssemblyAngularVelocity = v3new(0, 0, 0)
	            end
	        end)
	    end
	end

	local function startFlingH()
	    if FlyAway.flingH.enabled then return end
	    FlyAway.flingH.enabled = true
	    FlyAway.flingH.thread = task.spawn(function()
	        local rootPart, character, origVel, bounce = nil, nil, nil, 0.1
	        while FlyAway.flingH.enabled do
	            RunService.Heartbeat:Wait()
	            if not FlyAway.flingH.enabled then break end
	            while FlyAway.flingH.enabled and not (character and character.Parent and rootPart and rootPart.Parent) do
	                RunService.Heartbeat:Wait()
	                character = LocalPlayer.Character
	                if character then
	                    rootPart = character:FindFirstChild("HumanoidRootPart")
	                        or character:FindFirstChild("Torso")
	                        or character:FindFirstChild("UpperTorso")
	                end
	            end
	            if not FlyAway.flingH.enabled then break end
	            origVel = rootPart.AssemblyLinearVelocity
	            rootPart.AssemblyLinearVelocity = origVel * -5 + v3new(0, -5, 0)
	            RunService.RenderStepped:Wait()
	            if character and character.Parent and rootPart and rootPart.Parent then
	                rootPart.AssemblyLinearVelocity = origVel
	            end
	            RunService.Stepped:Wait()
	            if character and character.Parent and rootPart and rootPart.Parent then
	                rootPart.AssemblyLinearVelocity = origVel + v3new(0, bounce, 0)
	                bounce = -bounce
	            end
	        end
	    end)
	end

	local function stopFlingH()
	    FlyAway.flingH.enabled = false
	    if FlyAway.flingH.thread then
	        task.cancel(FlyAway.flingH.thread)
	        FlyAway.flingH.thread = nil
	    end
	end

	local function startAntiGrab()
	    if FlyAway.antiGrab.connection then return end
	    FlyAway.antiGrab.enabled = true
	    FlyAway.antiGrab.connection = L.track(RunService.Heartbeat:Connect(function()
	        if not FlyAway.antiGrab.enabled then return end
	        local hum = getHum()
	        if hum then
	            pcall(function() hum:Move(v3new(0, 100000, 0)) end)
	        end
	    end))
	end

	local function stopAntiGrab()
	    FlyAway.antiGrab.enabled = false
	    if FlyAway.antiGrab.connection then
	        FlyAway.antiGrab.connection:Disconnect()
	        FlyAway.antiGrab.connection = nil
	    end
	end

	local function updateInvisOffset()
	    local c = LocalPlayer.Character
	    if not c then return end
	    local hrp = c:FindFirstChild("HumanoidRootPart")
	    if not hrp then return end
	    local head = c:FindFirstChild("Head")
	    local hum = c:FindFirstChildOfClass("Humanoid")
	    FlyAway.invis.hrp = hrp
	    FlyAway.invis.head = head
	    FlyAway.invis.alive = hum ~= nil and hum.Health > 0
	    local topY = hrp.Position.Y
	    if head then topY = head.Position.Y end
	    FlyAway.invis.d = v3new(0, (topY - hrp.Position.Y) - 1, 0)
	end

	local function startInvis()
	    if FlyAway.invis.enabled then return end
	    FlyAway.invis.enabled = true

	    table.insert(FlyAway.connections, L.track(RunService.Heartbeat:Connect(function()
	        if not FlyAway.invis.enabled then return end
	        local c = LocalPlayer.Character
	        if not c then return end
	        local hrp = c:FindFirstChild("HumanoidRootPart")
	        if not hrp then return end
	        updateInvisOffset()
	        local h = FlyAway.invis.h
	        h[1] = hrp.CFrame
	        h[2] = hrp.AssemblyLinearVelocity
	        hrp.CFrame = hrp.CFrame + FlyAway.invis.d
	        hrp.AssemblyLinearVelocity = v3new(0, 0, 0)
	        RunService.RenderStepped:Wait()
	        local c2 = LocalPlayer.Character
	        if c2 then
	            local hrp2 = c2:FindFirstChild("HumanoidRootPart")
	            if hrp2 then
	                hrp2.CFrame = h[1]
	                hrp2.AssemblyLinearVelocity = h[2]
	            end
	        end
	    end)))

	    if L.metaHookAvailable() then
	        L.installIndexHook("FlyAwayInvis", function(self, previous, key)
	            if FlyAway.invis.enabled and not (typeof(checkcaller) == "function" and checkcaller()) and key == "CFrame" and FlyAway.invis.alive then
	                if compareInstances(self, FlyAway.invis.hrp) or compareInstances(self, FlyAway.invis.head) then
	                    return (FlyAway.invis.h[1] or CFrame.new()) + FlyAway.invis.d
	                end
	            end
	            return previous(self, key)
	        end)
	    end

	    if not FlyAway.invis.renderBound then
	        RunService:BindToRenderStep(
	            "FakePosCamFix_FlyAwayPlus",
	            Enum.RenderPriority.Camera.Value + 1,
	            function()
	                if FlyAway.invis.enabled and LocalPlayer.Character then
	                    local cam = workspace.CurrentCamera
	                    if cam then cam.CFrame = cam.CFrame - FlyAway.invis.d end
	                end
	            end
	        )
	        FlyAway.invis.renderBound = true
	    end
	end

	local function stopInvis()
	    FlyAway.invis.enabled = false
	    L.removeIndexHook("FlyAwayInvis")
	    if FlyAway.invis.renderBound then
	        pcall(function() RunService:UnbindFromRenderStep("FakePosCamFix_FlyAwayPlus") end)
	        FlyAway.invis.renderBound = false
	    end
	    FlyAway.invis.h = {}
	end

	local function updateButton()
	    if not FlyAway.toggleBtn then return end
	    if FlyAway.isEnabled then
	        FlyAway.toggleBtn.Text = "关"
	        FlyAway.toggleBtn.BackgroundColor3 = c3rgb(200, 80, 80)
	    else
	        FlyAway.toggleBtn.Text = "碰"
	        FlyAway.toggleBtn.BackgroundColor3 = c3rgb(30, 30, 40)
	    end
	end

	local function toggleCore(state)
	    FlyAway.isEnabled = state
	    for _, conn in FlyAway.connections do
	        pcall(function() conn:Disconnect() end)
	    end
	    FlyAway.connections = {}

	    if not state then
	        stopFlingH()
	        stopAntiGrab()
	        stopInvis()
	        updateButton()
	        return
	    end

	    table.insert(FlyAway.connections, L.track(RunService.Stepped:Connect(flingStep)))
	    table.insert(FlyAway.connections, L.track(RunService.Heartbeat:Connect(flingHeartbeat)))
	    startFlingH()
	    startAntiGrab()
	    startInvis()
	    updateButton()
	end

	local function createUI()
	    if FlyAway.screenGui then FlyAway.screenGui:Destroy() end

	    local gui = Instance.new("ScreenGui")
	    gui.Name = "碰UI"
	    gui.ResetOnSpawn = false
	    gui.Parent = getGuiHost()
	    invalidateCache(gui)
	    FlyAway.screenGui = gui

	    local btn = Instance.new("TextButton")
	    btn.Size = UDim2.new(0, 60, 0, 60)
	    btn.Position = UDim2.new(0.5, -30, 0.45, 0)
	    btn.BackgroundColor3 = c3rgb(30, 30, 40)
	    btn.BackgroundTransparency = 0.2
	    btn.BorderSizePixel = 0
	    btn.Text = "碰"
	    btn.TextColor3 = c3rgb(255, 255, 255)
	    btn.TextSize = 24
	    btn.Font = Enum.Font.GothamBold
	    btn.Parent = gui
	    btn.Active = true
	    btn.Draggable = true

	    local corner = Instance.new("UICorner")
	    corner.CornerRadius = UDim.new(0, 12)
	    corner.Parent = btn

	    local stroke = Instance.new("UIStroke")
	    stroke.Color = c3rgb(225, 225, 232)
	    stroke.Thickness = 2.5
	    stroke.Transparency = 0.3
	    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	    stroke.Parent = btn

	    L.track(btn.MouseButton1Click:Connect(function()
	        toggleCore(not FlyAway.isEnabled)
	    end))

	    FlyAway.toggleBtn = btn
	    updateButton()
	end

	local function start()
	    if FlyAway.screenGui and FlyAway.screenGui.Parent then return end
	    createUI()
	    FlyAway.isEnabled = false
	    toggleCore(false)
	end

	local function stop()
	    if FlyAway.screenGui then
	        FlyAway.screenGui:Destroy()
	        FlyAway.screenGui = nil
	        FlyAway.toggleBtn = nil
	    end
	    if FlyAway.isEnabled then toggleCore(false) end
	    for _, conn in FlyAway.connections do
	        pcall(function() conn:Disconnect() end)
	    end
	    FlyAway.connections = {}
	end

	start()

	_G.__FlyAway_Cleanup = function()
	    pcall(stop)
	end

	L.track(LocalPlayer.CharacterAdded:Connect(function()
	    task.wait(0.5)
	    if not (FlyAway.screenGui and FlyAway.screenGui.Parent) then
	        start()
	    end
	end))
	end)
	if not ok then
		L.flyAway.running = false
		warn("[FlyAway] " .. tostring(err))
	end
end
function L.flyAway.Stop()
	if not L.flyAway.running then
		return
	end
	L.flyAway.running = false
	pcall(function()
		if _G.__FlyAway_Cleanup then
			_G.__FlyAway_Cleanup()
			_G.__FlyAway_Cleanup = nil
		end
	end)
end
OneClickGroup:AddCheckbox("OneClickToggle", { Text = "\u{6253}\u{5168}\u{56FE}\u{95E8}\u{7A97}", Default = false,
	["Callback"] = function(v)
		if v then
			L.oneClick.createUI()
		elseif L.oneClick.ui then
			L.oneClick.ui:Destroy()
		end
	end
})
OneClickGroup:AddCheckbox("FlyAwayToggle", { Text = "\u{6253}\u{5F00}\u{7529}\u{98DE}\u{5FEB}\u{6377}\u{680F}", Default = false,
	["Callback"] = function(v)
		if v then
			L.flyAway.Start()
		else
			L.flyAway.Stop()
		end
	end
})
local AnimsLeftGroup = Tabs.Anims:AddGroupbox({ Side = "Left", Name = "\u{52A8}\u{753B}\u{5305}", IconName = "film",
	Description = "\u{59FF}\u{52BF}\u{52A8}\u{753B}"
})
local AnimsRightGroup = Tabs.Anims:AddGroupbox({ Side = "Right", Name = "\u{5176}\u{5B83}\u{52A8}\u{753B}", IconName = "clapperboard",
	Description = "\u{821E}\u{8E48}\u{52A8}\u{4F5C}"
})
local AutoFuncGroup = Tabs.Maps:AddGroupbox({ Side = "Left", Name = "\u{901A}\u{7528}", IconName = "zap",
	Description = "\u{901A}\u{7528}\u{81EA}\u{52A8}\u{5316}"
})

local MapGroups = {}
do
	local defs = {
		{ key = "Catacombes", name = "\u{5DF4}\u{9ECE}\u{5730}\u{4E0B}\u{5893}\u{7A74}" },
		{ key = "London", name = "\u{4F26}\u{6566}" },
		{ key = "Westminster", name = "\u{5A01}\u{65AF}\u{654F}\u{65AF}\u{7279}" },
		{ key = "Leipzig", name = "\u{83B1}\u{6BD4}\u{9521}" },
		{ key = "Copenhagen", name = "\u{54E5}\u{672C}\u{54C8}\u{6839}" },
		{ key = "Berezina", name = "\u{522B}\u{5217}\u{6D25}\u{7EB3}" },
		{ key = "Vardohus", name = "\u{74E6}\u{5C14}\u{5FB7}\u{5821}" }
	}
	for _, d in defs do
		MapGroups[d.key] = Tabs.Maps:AddGroupbox({ Side = "Right", Name = d.name })
	end
end
L.autoDigEnabled = false
L.autoDigConnection = nil
L.DIGGABLE_PATHS = { "Vardohus Fortress/Modes/Objective/DoorSnow/Diggable", "Vardohus Fortress/Modes/Objective/Diggable",
	"OLD Vardohus Fortress/Modes/Objective/DigSnow/Diggable"
}
function L.getDiggingTool()
	local char = LocalPlayer.Character
	if not char then
		return nil
	end
	for _, tool in char:GetChildren() do
		if (tool.Name == "Shovel" or tool.Name == "Spade") and tool:FindFirstChild("RemoteEvent") then
			return tool
		end
	end
	for _, tool in LocalPlayer.Backpack:GetChildren() do
		if (tool.Name == "Shovel" or tool.Name == "Spade") and tool:FindFirstChild("RemoteEvent") then
			return tool
		end
	end
	return nil
end
function L.findValidDiggable()
	for _, path in L.DIGGABLE_PATHS do
		local parts = {}
		for part in string.gmatch(path, "[^/]+") do
			table.insert(parts, part)
		end
		local current = workspace
		for _, partName in parts do
			current = current:FindFirstChild(partName)
			if not current then
				break
			end
		end
		if current then
			return current
		end
	end
	return nil
end
function L.executeDig()
	if not L.autoDigEnabled then
		return
	end
	local diggable = L.findValidDiggable()
	if not diggable then
		return
	end
	local tool = L.getDiggingTool()
	if not tool then
		return
	end
	if tool.Parent ~= LocalPlayer.Character then
		tool.Parent = LocalPlayer.Character
		task.wait(0.2)
	end
	local remoteEvent = tool:FindFirstChild("RemoteEvent")
	if not remoteEvent then
		return
	end
	pcall(function()
		remoteEvent:FireServer("Dig", diggable, diggable.Position)
	end)
end
function L.autoDigLoop()
	while L.autoDigEnabled do
		L.executeDig()
		task.wait(0.01)
	end
end
function L.toggleAutoDig(state)
	L.autoDigEnabled = state
	if state then
		if L.autoDigConnection then
			task.cancel(L.autoDigConnection)
		end
		L.autoDigConnection = task.spawn(L.autoDigLoop)
		L.notify(TranslateText("\u{81EA}\u{52A8}\u{6316}\u{96EA}\u{5DF2}\u{5F00}\u{542F}"), 2)
	else
		if L.autoDigConnection then
			task.cancel(L.autoDigConnection)
			L.autoDigConnection = nil
		end
		L.notify(TranslateText("\u{81EA}\u{52A8}\u{6316}\u{96EA}\u{5DF2}\u{5173}\u{95ED}"), 2)
	end
end
L.onCharacterAdded(function()
	if L.autoDigEnabled then
		L.autoDigEnabled = false
		if L.autoDigConnection then
			task.cancel(L.autoDigConnection)
			L.autoDigConnection = nil
		end
		local toggle = Toggles.AutoDigToggle
		if toggle and toggle.SetValue then
			toggle:SetValue(false)
		end
	end
end)
MapGroups.Vardohus:AddCheckbox("AutoDigToggle", { Text = "\u{81EA}\u{52A8}\u{6316}\u{96EA}", Default = false,
	["Callback"] = function(v)
		L.toggleAutoDig(v)
	end
})
L.autoCollectEnabled = false
L.autoCollectConnection = nil
L.activePrompts = {}
L.descendantAddedConn = nil
function L.setupAutoCollect()
	if L.descendantAddedConn then
		L.descendantAddedConn:Disconnect()
	end
	local prompts = L.getInstancesOfClass("ProximityPrompt")
	if prompts then
		for descendant in prompts do
			L.activePrompts[descendant] = true
		end
	end
	L.descendantAddedConn = L.track(workspace.DescendantAdded:Connect(function(descendant)
		if descendant:IsA("ProximityPrompt") then
			L.activePrompts[descendant] = true
		end
	end))
	L.autoCollectConnection = L.track(RunService.Heartbeat:Connect(function()
		if not getgenv()._canRun("thr_autoCollect", 0.1) then
			return
		end
		if not L.autoCollectEnabled or not LocalPlayer.Character then
			return
		end
		local hrp = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
		if not hrp then
			return
		end
		for prompt, _ in L.activePrompts do
			if prompt and prompt.Parent and prompt:IsA("ProximityPrompt") and prompt.Enabled then
				local part = prompt.Parent
				if part:IsA("BasePart") then
					local dx, dy, dz = part.Position.X - hrp.Position.X, part.Position.Y - hrp.Position.Y, part.Position.Z - hrp.Position.Z
					if dx * dx + dy * dy + dz * dz <= prompt.MaxActivationDistance * prompt.MaxActivationDistance then
						pcall(function()
							fireproximityprompt(prompt)
						end)
					end
				end
			else
				L.activePrompts[prompt] = nil
			end
		end
	end))
end
function L.toggleAutoCollect(state)
	L.autoCollectEnabled = state
	if state then
		if L.autoCollectConnection then
			L.autoCollectConnection:Disconnect()
		end
		if L.descendantAddedConn then
			L.descendantAddedConn:Disconnect()
		end
		L.activePrompts = {}
		L.setupAutoCollect()
		L.notify(TranslateText("\u{81EA}\u{52A8}\u{6536}\u{96C6}\u{5DF2}\u{5F00}\u{542F}"), 2)
	else
		if L.autoCollectConnection then
			L.autoCollectConnection:Disconnect()
			L.autoCollectConnection = nil
		end
		if L.descendantAddedConn then
			L.descendantAddedConn:Disconnect()
			L.descendantAddedConn = nil
		end
		L.activePrompts = {}
		L.notify(TranslateText("\u{81EA}\u{52A8}\u{6536}\u{96C6}\u{5DF2}\u{5173}\u{95ED}"), 2)
	end
end
L.onCharacterAdded(function()
	if L.autoCollectEnabled then
		L.autoCollectEnabled = false
		if L.autoCollectConnection then
			L.autoCollectConnection:Disconnect()
			L.autoCollectConnection = nil
		end
		if L.descendantAddedConn then
			L.descendantAddedConn:Disconnect()
			L.descendantAddedConn = nil
		end
		L.activePrompts = {}
		local toggle = Toggles.AutoCollectToggle
		if toggle and toggle.SetValue then
			toggle:SetValue(false)
		end
	end
end)
AutoFuncGroup:AddCheckbox("AutoCollectToggle", { Text = "\u{81EA}\u{52A8}\u{6536}\u{96C6}", Default = false,
	["Callback"] = function(v)
		L.toggleAutoCollect(v)
	end
})
if not L.autoFeatures then
	L.autoFeatures = {}
end
L.autoFeatures.brickBreaker = L.autoFeatures.brickBreaker
	or { active = false, thread = nil, cachedMap = nil, cachedWall = nil, lastRefresh = 0 }
function L.getBrickBreakerTool()
	local char = LocalPlayer.Character
	if not char then
		return nil
	end
	for _, tool in char:GetChildren() do
		if tool:IsA("Tool") and tool:FindFirstChild("RemoteEvent") then
			local name = tool.Name:lower()
			local nameVal = name:find("\u{65A7}") or name:find("\u{9524}")
			local sc4S1ValVal = nameVal or name:find("axe")
			local sc4S2ValVal = sc4S1ValVal or name:find("hammer")
			local sc4S3ValVal = sc4S2ValVal or name:find("sledge")
			if sc4S3ValVal or name:find("pickaxe") then
				return tool:FindFirstChild("RemoteEvent")
			end
		end
	end
	return nil
end
function L.getBrickWall()
	local now = tick_()
	if now - L.autoFeatures.brickBreaker.lastRefresh < 1 and L.autoFeatures.brickBreaker.cachedWall then
		return L.autoFeatures.brickBreaker.cachedBricks or {}, L.autoFeatures.brickBreaker.cachedWall
	end
	L.autoFeatures.brickBreaker.lastRefresh = now
	local map = L.autoFeatures.brickBreaker.cachedMap
	if not map or not map.Parent then
		map = workspace:FindFirstChild("Catacombes de Paris")
		if not map then
			for _, v in workspace:GetChildren() do
				if v.Name:lower():find("catacomb") then
					map = v
					break
				end
			end
		end
		L.autoFeatures.brickBreaker.cachedMap = map
	end
	if not map then
		return {}, nil
	end
	local mapVal = map:FindFirstChild("Modes")
		and map.Modes:FindFirstChild("Objective")
		and map.Modes.Objective:FindFirstChild("brickwall")
	local wall = mapVal
	if not mapVal then
		return {}, nil
	end
	local bricks = {}
	for _, child in wall:GetChildren() do
		if child:IsA("BasePart") then
			table.insert(bricks, child)
		end
	end
	L.autoFeatures.brickBreaker.cachedBricks = bricks
	L.autoFeatures.brickBreaker.cachedWall = wall
	return bricks, wall
end
function L.breakBrickOnce()
	local event = L.getBrickBreakerTool()
	if not event then
		return
	end
	local bricks, wall = L.getBrickWall()
	if not wall or #bricks == 0 then
		return
	end
	local char = LocalPlayer.Character
	if not char then
		return
	end
	local hrp = char:FindFirstChild("HumanoidRootPart")
	if not hrp then
		return
	end
	if (hrp.Position - wall:GetPivot().Position).Magnitude > 10 then
		return
	end
	pcall(event.FireServer, event, "Swing", "Over")
	local dirVec = v3new(0.97238314151764, 0, -0.23338980972767)
	local batchSize = 25
	for i = 1, #bricks, 25 do
		for j = i, mathMin(i + batchSize - 1, #bricks) do
			pcall(event.FireServer, event, "HitBreakable", { bricks[j] }, dirVec)
		end
		task.wait(0.1)
	end
end
function L.brickBreakerLoop()
	while L.autoFeatures.brickBreaker.active do
		L.breakBrickOnce()
		task.wait(0.3)
	end
end
MapGroups.Catacombes:AddCheckbox("AutoBreakWallToggle", { Text = "\u{81EA}\u{52A8}\u{7838}\u{7816}\u{5899}", Default = false,
	["Callback"] = function(state)
		L.autoFeatures.brickBreaker.active = state
		if state then
			if L.autoFeatures.brickBreaker.thread then
				task.cancel(L.autoFeatures.brickBreaker.thread)
			end
			L.autoFeatures.brickBreaker.thread = task.spawn(L.brickBreakerLoop)
			L.notify(TranslateText("\u{81EA}\u{52A8}\u{7838}\u{7816}\u{5899}\u{5DF2}\u{5F00}\u{542F}"), 2)
		else
			if L.autoFeatures.brickBreaker.thread then
				task.cancel(L.autoFeatures.brickBreaker.thread)
			end
			L.autoFeatures.brickBreaker.thread = nil
			L.autoFeatures.brickBreaker.cachedMap = nil
			L.autoFeatures.brickBreaker.cachedWall = nil
			L.autoFeatures.brickBreaker.cachedBricks = nil
			L.notify(TranslateText("\u{81EA}\u{52A8}\u{7838}\u{7816}\u{5899}\u{5DF2}\u{5173}\u{95ED}"), 2)
		end
	end
})
L.autoBarrel = { enabled = false, thread = nil, markers = {}, activeZone = nil, idx = 1,
	["GetNil"] = function(Name, DebugId)
		local success, getnil = pcall(function()
			return getnilinstances
		end)
		if not success then
			return nil
		end
		for _, obj in getnil() do
			if obj.Name == Name then
				local okId, objId = pcall(function()
					return obj:GetDebugId()
				end)
				if not okId or objId == DebugId then
					return obj
				end
			end
		end
		return nil
	end,
	
	["GetEvent"] = function()
		for _, container in { LocalPlayer.Character, LocalPlayer:FindFirstChild("Backpack") } do
			if container then
				for _, c in container:GetChildren() do
					if c:IsA("Tool") and c:FindFirstChild("RemoteEvent") then
						return c:FindFirstChild("RemoteEvent")
					end
				end
			end
		end
		local nilEv = L.autoBarrel.GetNil("RemoteEvent", "1_1065169")
		if nilEv then
			return nilEv
		end
		return nil
	end,
	
	["FindAxe"] = function()
		for _, container in { LocalPlayer.Character, LocalPlayer:FindFirstChild("Backpack") } do
			if container then
				for _, c in container:GetChildren() do
					if c:IsA("Tool")
						and (c.Name:find("\u{65A7}") or c.Name:find("Axe"))
						and c:FindFirstChild("RemoteEvent")
					then
						return c
					end
				end
			end
		end
		return nil
	end,
	
	["EquipAxe"] = function(tool)
		if tool and LocalPlayer.Character and tool.Parent ~= LocalPlayer.Character then
			tool.Parent = LocalPlayer.Character
		end
	end,
	
	["UnequipAxe"] = function(tool)
		if tool and LocalPlayer:FindFirstChild("Backpack") and tool.Parent == LocalPlayer.Character then
			tool.Parent = LocalPlayer.Backpack
		end
	end,
	
	["CreateMarker"] = function(pos, text)
		local marker = New("Part", { Size = v3new(5, 0.2, 5), Position = pos, Anchored = true, CanCollide = false, Transparency = 0.3,
			BrickColor = BrickColor.new("Bright red"), Material = Enum.Material.Neon
		}, workspace)
		local billboard = New("BillboardGui", { Adornee = marker, Size = UDim2.new(0, 200, 0, 50), StudsOffset = v3new(0, 3, 0), MaxDistance = 100,
			AlwaysOnTop = true
		}, marker)
		New("TextLabel", { Size = UDim2.new(1, 0, 1, 0), Text = text, TextColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 1, TextStrokeTransparency = 0, Font = Enum.Font.SourceSansBold,
			TextSize = 20
		}, billboard)
		return marker
	end,
	
	zones = { 
		{ name = "Sixth.Vat", markerPos = v3new(-504, 84, -887),
			markerText = TranslateText("\u{7AD9}\u{5728}\u{8FD9}\u{81EA}\u{52A8}\u{653B}\u{51FB}"),
			["getBarrel"] = function()
				for obj in L.getInstanceSet() do
					if obj.Name == "WeaponHitEvent" and obj:GetFullName():find("Sixth.Vat") then
						return obj
					end
				end
				return nil
			end,
			
			attacks = { 
				{ dir = v3new(-500.75604248047, 84.927505493164, -890.66754150391),
					pos = v3new(-0.89652353525162, 0.060126047581434, -0.43889671564102)
				},
				
				{ dir = v3new(-500.98861694336, 85.332466125488, -890.13061523438),
					pos = v3new(-0.90410608053207, 0.067801177501678, -0.42189466953278)
				},
				
				{ dir = v3new(-501.20587158203, 88.093856811523, -885.51672363281),
					pos = v3new(-0.98575168848038, 0.071034908294678, 0.15247163176537)
				},
				
				{ dir = v3new(-501.19708251953, 88.030601501465, -885.43048095703),
					pos = v3new(-0.98575168848038, 0.071034908294678, 0.15247163176537)
				},
				
				{ dir = v3new(-501.08236694336, 85.746765136719, -883.75225830078),
					pos = v3new(-0.98487240076065, 0.06706964224577, 0.15977507829666)
				},
				
				{ dir = v3new(-501.07168579102, 85.640113830566, -883.64154052734),
					pos = v3new(-0.98487234115601, 0.067069634795189, 0.1597750633955)
				},
				
				{ dir = v3new(-501.14144897461, 85.491081237793, -884.00915527344),
					pos = v3new(-0.98487228155136, 0.067069627344608, 0.15977503359318)
				},
				
				{ dir = v3new(-501.06597900391, 85.756851196289, -883.65551757812),
					pos = v3new(-0.98487234115601, 0.067069634795189, 0.1597750633955)
				},
				
				{ dir = v3new(-500.78323364258, 85.599006652832, -890.52026367188),
					pos = v3new(-0.89653557538986, 0.059777364134789, -0.43891969323158)
				},
				
				{ dir = v3new(-501.03414916992, 85.722961425781, -889.89831542969),
					pos = v3new(-0.98484867811203, 0.06741139292717, -0.15977698564529)
				},
				
				{ dir = v3new(-501.09646606445, 85.6953125, -889.52575683594),
					pos = v3new(-0.98484867811203, 0.06741140037775, -0.15977698564529)
				},
				
				{ dir = v3new(-501.11978149414, 85.646644592285, -889.40252685547),
					pos = v3new(-0.98484867811203, 0.06741139292717, -0.15977698564529)
				},
				
				{ dir = v3new(-501.16485595703, 85.475677490234, -889.19714355469),
					pos = v3new(-0.98485445976257, 0.067325212061405, -0.15977793931961)
				},
				
				{ dir = v3new(-501.12622070312, 85.940795898438, -884.10394287109),
					pos = v3new(-0.98487228155136, 0.067069634795189, 0.1597750633955)
				},
				
				{ dir = v3new(-501.15670776367, 85.963218688965, -884.30139160156),
					pos = v3new(-0.98487228155136, 0.067069627344608, 0.1597750633955)
				},
				
				{ dir = v3new(-501.34365844727, 88.065979003906, -886.39453125),
					pos = v3new(-0.98575168848038, 0.071034908294678, 0.15247163176537)
				},
				 { dir = v3new(-500.15362548828, 85.163520812988, -889.72271728516), pos = v3new(0, 1, 0) },
				{ dir = v3new(-501.22790527344, 87.050521850586, -885.19653320312),
					pos = v3new(-0.98487317562103, 0.067056514322758, 0.15977519750595)
				},
				
				{ dir = v3new(-500.16421508789, 85.163520812988, -889.63708496094),
					pos = v3new(0, 0.99999994039536, 0)
				},
				
				{ dir = v3new(-501.29144287109, 88.435127258301, -886.22888183594),
					pos = v3new(-0.98576200008392, 0.071035631000996, 0.15240448713303)
				},
				
				{ dir = v3new(-501.2336730957, 88.04647064209, -887.66705322266),
					pos = v3new(-0.98581445217133, 0.070850245654583, -0.15215095877647)
				},
				
				{ dir = v3new(-501.07943725586, 85.713439941406, -889.62316894531),
					pos = v3new(-0.98484867811203, 0.06741139292717, -0.15977698564529)
				},
				
				{ dir = v3new(-501.1650390625, 85.386672973633, -889.23345947266),
					pos = v3new(-0.98485445976257, 0.067325212061405, -0.15977793931961)
				},
				
				{ dir = v3new(-501.06039428711, 85.619041442871, -889.7802734375),
					pos = v3new(-0.98484867811203, 0.06741140037775, -0.15977698564529)
				},
				
				{ dir = v3new(-501.24404907227, 88.329032897949, -887.4677734375),
					pos = v3new(-0.9858004450798, 0.070849239826202, -0.15224236249924)
				},
				
				{ dir = v3new(-500.76483154297, 86.164970397949, -890.47637939453),
					pos = v3new(-0.90410596132278, 0.067801207304001, -0.42189493775368)
				}
			}
		},
		
		{ name = "Fifth.Vat", markerPos = v3new(-503, 84, -855),
			markerText = TranslateText("\u{7AD9}\u{5728}\u{8FD9}\u{81EA}\u{52A8}\u{653B}\u{51FB}"),
			["getBarrel"] = function()
				local ok, w = pcall(function()
					local london = workspace:FindFirstChild("London")
					return london and london.Modes.Objective.PlantEvent.Vats.Fifth.Vat.Union
				end)
				if ok and w and w:FindFirstChild("WeaponHitEvent") then
					return w:FindFirstChild("WeaponHitEvent")
				end
				return L.autoBarrel.GetNil("WeaponHitEvent", "1_1065268")
			end,
			
			attacks = { 
				{ dir = v3new(-501.0754699707, 85.681076049805, -858.66119384766),
					pos = v3new(-0.98484873771667, 0.06741140037775, -0.15977700054646)
				},
				
				{ dir = v3new(-501.18844604492, 85.632759094238, -857.98559570312),
					pos = v3new(-0.98485445976257, 0.067325204610825, -0.15977792441845)
				},
				
				{ dir = v3new(-501.47311401367, 85.297927856445, -856.37200927734),
					pos = v3new(-0.98492193222046, 0.067301861941814, -0.1593714505434)
				},
				
				{ dir = v3new(-500.92535400391, 85.855033874512, -852.15808105469),
					pos = v3new(-0.9041999578476, 0.067528575658798, 0.4217372238636)
				},
				
				{ dir = v3new(-500.88934326172, 85.858787536621, -852.08148193359),
					pos = v3new(-0.90419989824295, 0.067528575658798, 0.42173719406128)
				},
				
				{ dir = v3new(-501.17599487305, 87.969223022461, -854.26550292969),
					pos = v3new(-0.98575162887573, 0.071034908294678, 0.15247163176537)
				},
				
				{ dir = v3new(-501.03616333008, 85.970657348633, -852.56134033203),
					pos = v3new(-0.98487234115601, 0.067069634795189, 0.1597750633955)
				},
				
				{ dir = v3new(-501.05889892578, 88.318069458008, -853.68701171875),
					pos = v3new(-0.98487240076065, 0.067069634795189, 0.1597750633955)
				},
				 { dir = v3new(-499.66125488281, 85.163528442383, -853.49676513672), pos = v3new(0, 1, 0) },
				{ dir = v3new(-501.03698730469, 87.936096191406, -853.39147949219),
					pos = v3new(-0.98487234115601, 0.067069634795189, 0.1597750633955)
				},
				
				{ dir = v3new(-500.39682006836, 85.50464630127, -854.49682617188),
					pos = v3new(0.70616257190704, -0.050490908324718, -0.70624709129333)
				},
				
				{ dir = v3new(-500.93835449219, 85.88355255127, -852.19055175781),
					pos = v3new(-0.9041999578476, 0.067528583109379, 0.42173725366592)
				},
				
				{ dir = v3new(-500.939697265625, 85.861198425293, -852.18981933594),
					pos = v3new(-0.90419989824295, 0.067528575658798, 0.42173719406128)
				},
				
				{ dir = v3new(-501.02380371094, 85.660652160645, -852.35504150391),
					pos = v3new(-0.98487234115601, 0.067069627344608, 0.15977504849434)
				},
				
				{ dir = v3new(-501.0461730957, 85.940727233887, -852.61047363281),
					pos = v3new(-0.98487234115601, 0.067069627344608, 0.15977504849434)
				},
				
				{ dir = v3new(-500.78167724609, 85.652587890625, -851.83068847656),
					pos = v3new(-0.89742821455002, 0.059714660048485, 0.43710032105446)
				},
				
				{ dir = v3new(-500.87280273438, 85.297035217285, -851.96917724609),
					pos = v3new(-0.89742827415466, 0.059714667499065, 0.43710032105446)
				},
				
				{ dir = v3new(-501.1628112793, 84.407585144043, -855.28332519531),
					pos = v3new(0.70647174119949, 0.042316291481256, -0.70647495985031)
				},
				
				{ dir = v3new(-499.37216186523, 84.492935180664, -857.31158447266),
					pos = v3new(0.60354781150818, 0.52116417884827, 0.60342174768448)
				},
				
				{ dir = v3new(-501.21951293945, 88.377555847168, -854.73663330078),
					pos = v3new(-0.98576205968857, 0.071035645902157, 0.15240448713303)
				},
				
				{ dir = v3new(-501.17965698242, 85.689224243164, -858.015625),
					pos = v3new(-0.98484867811203, 0.06741139292717, -0.15977698564529)
				},
				
				{ dir = v3new(-501.17138671875, 85.641700744629, -858.08660888672),
					pos = v3new(-0.98484873771667, 0.06741140037775, -0.15977700054646)
				},
				
				{ dir = v3new(-501.17776489258, 85.642425537109, -858.04693603516),
					pos = v3new(-0.98484867811203, 0.06741140037775, -0.15977700054646)
				},
				
				{ dir = v3new(-501.0732421875, 85.037719726562, -858.94866943359),
					pos = v3new(-0.98488432168961, 0.066809743642807, -0.15981025993824)
				},
				
				{ dir = v3new(-501.22708129883, 88.807281494141, -854.98596191406),
					pos = v3new(-0.98576205968857, 0.071035638451576, 0.15240450203419)
				},
				
				{ dir = v3new(-501.0735168457, 85.89754486084, -858.58203125),
					pos = v3new(-0.98484873771667, 0.06741139292717, -0.15977698564529)
				}
			}
		},
		
		{ name = "Eleventh.Vat", markerPos = v3new(-549, 86, -811),
			markerText = TranslateText("\u{7AD9}\u{5728}\u{8FD9}\u{81EA}\u{52A8}\u{653B}\u{51FB}"),
			["getBarrel"] = function()
				local ok, w = pcall(function()
					return findPath(workspace, "London", "Modes", "Objective", "PlantEvent", "Vats", "Eleventh", "Vat", "Union")
				end)
				if ok and w and w:FindFirstChild("WeaponHitEvent") then
					return w:FindFirstChild("WeaponHitEvent")
				end
				return L.autoBarrel.GetNil("WeaponHitEvent", "1_1073300")
			end,
			
			attacks = { 
				{ dir = v3new(-552.78381347656, 88.717971801758, -809.00787353516),
					pos = v3new(0.98476564884186, 0.067194454371929, 0.16037914156914)
				},
				
				{ dir = v3new(-552.70440673828, 89.815093994141, -811.34332275391),
					pos = v3new(0.98576390743256, 0.071042731404305, -0.15238885581493)
				},
				
				{ dir = v3new(-552.68292236328, 89.847938537598, -811.18890380859),
					pos = v3new(0.9857639670372, 0.071042731404305, -0.15238887071609)
				},
				
				{ dir = v3new(-553.07263183594, 85.688133239746, -814.2060546875),
					pos = v3new(0.90414243936539, -0.067688904702663, -0.42183470726013)
				},
				
				{ dir = v3new(-552.88128662109, 87.539039611816, -813.42303466797),
					pos = v3new(0.98487842082977, 0.06709598004818, -0.15972693264484)
				},
				
				{ dir = v3new(-552.87426757812, 85.388092041016, -813.2255859375),
					pos = v3new(0.98481035232544, -0.067274585366249, -0.160070925951)
				},
				
				{ dir = v3new(-552.59704589844, 87.250274658203, -809.54016113281),
					pos = v3new(0.98476403951645, 0.067188046872616, 0.16039177775383)
				},
				
				{ dir = v3new(-552.73199462891, 87.079711914062, -808.63653564453),
					pos = v3new(0.98478204011917, 0.068775951862335, 0.15960648655891)
				},
				
				{ dir = v3new(-552.62969970703, 87.18196105957, -809.31097412109),
					pos = v3new(0.98476564884186, 0.06719446182251, 0.16037914156914)
				},
				
				{ dir = v3new(-552.58184814453, 88.963623046875, -810.94750976562),
					pos = v3new(0.9857639670372, 0.071042731404305, -0.15238887071609)
				},
				
				{ dir = v3new(-552.9150390625, 87.483085632324, -813.65460205078),
					pos = v3new(0.98487842082977, 0.06709598749876, -0.15972693264484)
				},
				
				{ dir = v3new(-552.92816162109, 85.771011352539, -813.71801757812),
					pos = v3new(0.98481035232544, -0.067274577915668, -0.160070925951)
				},
				
				{ dir = v3new(-552.77795410156, 88.108680725098, -808.78875732422),
					pos = v3new(0.98476403951645, 0.067188039422035, 0.16039176285267)
				},
				
				{ dir = v3new(-552.76763916016, 88.291069030762, -808.92864990234),
					pos = v3new(0.9847639799118, 0.067188039422035, 0.16039174795151)
				},
				
				{ dir = v3new(-552.74987792969, 89.069030761719, -809.36346435547),
					pos = v3new(0.9847639799118, 0.067188039422035, 0.16039174795151)
				},
				
				{ dir = v3new(-552.7509765625, 88.919998168945, -809.29418945312),
					pos = v3new(0.98476403951645, 0.067188039422035, 0.16039176285267)
				},
				
				{ dir = v3new(-552.65301513672, 87.093292236328, -809.12951660156),
					pos = v3new(0.98478204011917, 0.068775936961174, 0.15960647165775)
				},
				
				{ dir = v3new(-552.44195556641, 86.756286621094, -810.28668212891),
					pos = v3new(0.98478198051453, 0.068775929510593, 0.15960647165775)
				},
				
				{ dir = v3new(-552.91418457031, 85.772613525391, -813.63250732422),
					pos = v3new(0.98481029272079, -0.067274577915668, -0.16007091104984)
				},
				
				{ dir = v3new(-552.76385498047, 87.468566894531, -812.72827148438),
					pos = v3new(0.98487842082977, 0.06709598004818, -0.15972691774368)
				},
				
				{ dir = v3new(-552.90911865234, 86.100425720215, -813.73913574219),
					pos = v3new(0.98481035232544, -0.067274585366249, -0.160070925951)
				},
				
				{ dir = v3new(-552.88659667969, 85.233528137207, -813.23645019531),
					pos = v3new(0.98481035232544, -0.067274585366249, -0.160070925951)
				},
				
				{ dir = v3new(-552.69219970703, 84.79695892334, -809.48278808594),
					pos = v3new(0.98484379053116, -0.067381218075752, 0.15982039272785)
				},
				
				{ dir = v3new(-552.76330566406, 86.98217010498, -808.40142822266),
					pos = v3new(0.98483955860138, 0.067443065345287, 0.1598197221756)
				},
				
				{ dir = v3new(-552.69714355469, 86.880889892578, -808.76623535156),
					pos = v3new(0.98483961820602, 0.067443057894707, 0.15981973707676)
				},
				
				{ dir = v3new(-552.78662109375, 89.133865356445, -812.16937255859),
					pos = v3new(0.98487842082977, 0.06709598749876, -0.15972693264484)
				},
				
				{ dir = v3new(-552.74291992188, 87.948799133301, -812.39788818359),
					pos = v3new(0.98488110303879, 0.067055277526379, -0.15972736477852)
				}
			}
		},
		
		{ name = "Eighth.Vat", markerPos = v3new(-551, 73, -863),
			markerText = TranslateText("\u{7AD9}\u{5728}\u{8FD9}\u{81EA}\u{52A8}\u{653B}\u{51FB}"),
			["getBarrel"] = function()
				local ok, w = pcall(function()
					local london = workspace:FindFirstChild("London")
					return london and london.Modes.Objective.PlantEvent.Vats.Eighth.Vat.Union
				end)
				if ok and w and w:FindFirstChild("WeaponHitEvent") then
					return w:FindFirstChild("WeaponHitEvent")
				end
				return L.autoBarrel.GetNil("WeaponHitEvent", "1_1078763")
			end,
			
			attacks = { 
				{ dir = v3new(-554.95697021484, 74.62353515625, -861.18963623047),
					pos = v3new(0.89144998788834, -0.20049749314785, 0.40634661912918)
				},
				
				{ dir = v3new(-554.94885253906, 74.613555908203, -861.21246337891),
					pos = v3new(0.89145004749298, -0.20049750804901, 0.4063466489315)
				},
				
				{ dir = v3new(-554.80456542969, 74.607223510742, -861.53204345703),
					pos = v3new(0.89144998788834, -0.20049747824669, 0.40634661912918)
				},
				
				{ dir = v3new(-554.80450439453, 74.650886535645, -861.51062011719),
					pos = v3new(0.89144998788834, -0.20049747824669, 0.40634658932686)
				},
				
				{ dir = v3new(-554.61352539062, 74.701675415039, -861.904296875),
					pos = v3new(0.89146828651428, -0.20056135952473, 0.40627485513687)
				},
				
				{ dir = v3new(-554.65277099609, 74.588844299316, -861.87408447266),
					pos = v3new(0.89143723249435, -0.20055986940861, 0.40634372830391)
				},
				
				{ dir = v3new(-554.66430664062, 74.60164642334, -861.84259033203),
					pos = v3new(0.89144998788834, -0.20049746334553, 0.40634655952454)
				},
				
				{ dir = v3new(-554.64031982422, 74.705497741699, -861.84387207031),
					pos = v3new(0.89144998788834, -0.20049747824669, 0.40634658932686)
				},
				
				{ dir = v3new(-553.95574951172, 74.826881408691, -867.04382324219),
					pos = v3new(0.96702575683594, -0.20930187404156, -0.14509974420071)
				},
				
				{ dir = v3new(-553.93518066406, 74.665885925293, -866.67437744141),
					pos = v3new(0.96702569723129, -0.2093018591404, -0.14509975910187)
				},
				
				{ dir = v3new(-553.91741943359, 74.855194091797, -866.82928466797),
					pos = v3new(0.96702569723129, -0.2093018591404, -0.14509974420071)
				},
				
				{ dir = v3new(-553.90856933594, 74.832626342773, -866.73748779297),
					pos = v3new(0.96702569723129, -0.20930187404156, -0.14509974420071)
				},
				
				{ dir = v3new(-553.47955322266, 77.10033416748, -864.25891113281),
					pos = v3new(0.96619528532028, -0.19930882751942, 0.16353197395802)
				},
				
				{ dir = v3new(-553.43859863281, 77.008201599121, -864.62286376953),
					pos = v3new(0.96637833118439, -0.20918299257755, 0.14951710402966)
				},
				 { dir = v3new(-554.34552001953, 74.506759643555, -865.58099365234), pos = v3new(0, -1, 0) },
				{ dir = v3new(-553.60217285156, 76.671035766602, -864.05755615234),
					pos = v3new(0.96619522571564, -0.19930882751942, 0.16353197395802)
				},
				
				{ dir = v3new(-553.59204101562, 76.678283691406, -864.10870361328),
					pos = v3new(0.96619528532028, -0.19930881261826, 0.16353197395802)
				},
				
				{ dir = v3new(-554.05419921875, 74.549247741699, -867.29949951172),
					pos = v3new(0.96702575683594, -0.20930187404156, -0.14509975910187)
				},
				
				{ dir = v3new(-554.04681396484, 74.529609680176, -867.22210693359),
					pos = v3new(0.96702575683594, -0.20930187404156, -0.14509975910187)
				},
				
				{ dir = v3new(-553.81262207031, 74.886436462402, -866.17590332031),
					pos = v3new(0.96702569723129, -0.20930184423923, -0.14509974420071)
				},
				
				{ dir = v3new(-553.81182861328, 74.88818359375, -866.17291259766),
					pos = v3new(0.96702575683594, -0.20930187404156, -0.14509975910187)
				},
				
				{ dir = v3new(-553.91674804688, 74.664245605469, -866.54919433594),
					pos = v3new(0.96702575683594, -0.20930188894272, -0.14509975910187)
				},
				
				{ dir = v3new(-554.65258789062, 74.563323974609, -861.88708496094),
					pos = v3new(0.89145004749298, -0.20049749314785, 0.40634661912918)
				},
				
				{ dir = v3new(-554.68707275391, 74.510047912598, -861.83758544922),
					pos = v3new(0.89146840572357, -0.20056138932705, 0.40627494454384)
				},
				
				{ dir = v3new(-553.98034667969, 74.562789916992, -866.82659912109),
					pos = v3new(0.96702575683594, -0.20930187404156, -0.14509975910187)
				},
				
				{ dir = v3new(-553.99169921875, 74.515762329102, -866.83477783203),
					pos = v3new(0.96702575683594, -0.20930187404156, -0.14509974420071)
				},
				
				{ dir = v3new(-553.42510986328, 77.443626403809, -864.16217041016),
					pos = v3new(0.96619522571564, -0.19930879771709, 0.16353195905685)
				},
				
				{ dir = v3new(-554.67132568359, 74.796897888184, -861.73077392578),
					pos = v3new(0.89145004749298, -0.20049753785133, 0.40634655952454)
				},
				
				{ dir = v3new(-553.35321044922, 77.731552124023, -864.23602294922),
					pos = v3new(0.96619522571564, -0.19930881261826, 0.16353197395802)
				},
				
				{ dir = v3new(-553.48864746094, 76.523376464844, -864.97766113281),
					pos = v3new(0.96637833118439, -0.20918299257755, 0.14951710402966)
				},
				
				{ dir = v3new(-554.21154785156, 74.73511505127, -862.81683349609),
					pos = v3new(0.96619522571564, -0.19930878281593, 0.16353194415569)
				},
				
				{ dir = v3new(-554.95904541016, 74.620277404785, -861.18670654297),
					pos = v3new(0.89144998788834, -0.20049749314785, 0.4063466489315)
				}
			}
		}
	},
	
	["ClearMarkers"] = function()
		for _, m in L.autoBarrel.markers do
			if m and m.Parent then
				m:Destroy()
			end
		end
		L.autoBarrel.markers = {}
	end,
	
	["MainLoop"] = function()
		while L.autoBarrel.enabled do
			local char = LocalPlayer.Character
			local charhumanoidRootPartPart = char and char:FindFirstChild("HumanoidRootPart")
			local root = charhumanoidRootPartPart
			if charhumanoidRootPartPart then
				local currentZone
				for _, z in L.autoBarrel.zones do
					local barrel = z.getBarrel()
					if barrel and barrel.Parent then
						local dx, dy, dz = root.Position.X - z.markerPos.X, root.Position.Y - z.markerPos.Y, root.Position.Z - z.markerPos.Z
						if dx * dx + dy * dy + dz * dz <= 49 then
							currentZone = z
							z.barrelObj = barrel
							break
						end
					end
				end
				if currentZone and L.autoBarrel.activeZone ~= currentZone then
					L.autoBarrel.activeZone = currentZone
					L.autoBarrel.idx = 1
					local tool = L.autoBarrel.FindAxe()
					if tool then
						L.autoBarrel.EquipAxe(tool)
						task.wait(0.3)
					end
				end
				if not currentZone and L.autoBarrel.activeZone then
					L.autoBarrel.activeZone = nil
				end
				if L.autoBarrel.activeZone and currentZone then
					local event = L.autoBarrel.GetEvent()
					if event then
						local zone = L.autoBarrel.activeZone
						if not zone.barrelObj or not zone.barrelObj.Parent then
							zone.barrelObj = zone.getBarrel()
						end
						if zone.barrelObj and zone.barrelObj.Parent then
							local a = zone.attacks[L.autoBarrel.idx]
							pcall(event.FireServer, event, "PrepareSwing")
							pcall(event.FireServer, event, "Swing", "Side")
							pcall(event.FireServer, event, "WeaponHitEvent", zone.barrelObj, a.dir, a.pos)
						end
						L.autoBarrel.idx = L.autoBarrel.idx + 1
						if L.autoBarrel.idx > #zone.attacks then
							L.autoBarrel.idx = 1
						end
					end
				end
			elseif L.autoBarrel.activeZone then
				local tool = L.autoBarrel.FindAxe()
				if tool then
					pcall(L.autoBarrel.UnequipAxe, tool)
				end
				L.autoBarrel.activeZone = nil
			end
			task.wait(0.1)
		end
	end,
	
	["Start"] = function()
		if L.autoBarrel.enabled then
			return
		end
		L.autoBarrel.enabled = true
		L.autoBarrel.ClearMarkers()
		for _, z in L.autoBarrel.zones do
			local marker = L.autoBarrel.CreateMarker(z.markerPos, z.markerText)
			table.insert(L.autoBarrel.markers, marker)
		end
		if L.autoBarrel.thread then
			task.cancel(L.autoBarrel.thread)
		end
		L.autoBarrel.thread = task.spawn(L.autoBarrel.MainLoop)
		L.notify(TranslateText("\u{81EA}\u{52A8}\u{6253}\u{9152}\u{6876}\u{5DF2}\u{5F00}\u{542F}"), 2)
	end,
	
	["Stop"] = function()
		L.autoBarrel.enabled = false
		if L.autoBarrel.thread then
			task.cancel(L.autoBarrel.thread)
			L.autoBarrel.thread = nil
		end
		L.autoBarrel.ClearMarkers()
		L.autoBarrel.activeZone = nil
		L.autoBarrel.idx = 1
		L.notify(TranslateText("\u{81EA}\u{52A8}\u{6253}\u{9152}\u{6876}\u{5DF2}\u{5173}\u{95ED}"), 2)
	end
}
MapGroups.London:AddCheckbox("AutoBarrelToggle", { Text = "\u{81EA}\u{52A8}\u{6253}\u{9152}\u{6876}", Default = false,
	["Callback"] = function(v)
		if v then
			L.autoBarrel.Start()
		else
			L.autoBarrel.Stop()
		end
	end
})
function L.barricadeStrike(remote, swing, target, hitPos, normal)
	remote:FireServer("PrepareSwing")
	task.wait(0.02)
	remote:FireServer("Swing", swing)
	task.wait(0.02)
	remote:FireServer("HitCon", target, hitPos, normal)
end
function L.barricadeStart(S, attackLoopFn, msg)
	if S.enabled then
		return
	end
	S.enabled = true
	if S.thread then
		task.cancel(S.thread)
	end
	S.thread = task.spawn(attackLoopFn)
	L.notify(TranslateText(msg), 2)
end
function L.barricadeStop(S, msg)
	S.enabled = false
	if S.thread then
		task.cancel(S.thread)
		S.thread = nil
	end
	L.notify(TranslateText(msg), 2)
end
L.autoWestminster = { enabled = false, thread = nil, AttackInterval = 0.1, AttackRange = 15, _tmp = {} }
function L.autoWestminster.getTargetParts()
	L.autoWestminster._tmp.west = workspace:FindFirstChild("Westminster")
	if not L.autoWestminster._tmp.west then
		return {}
	end
	L.autoWestminster._tmp.modes = L.autoWestminster._tmp.west:FindFirstChild("Modes")
	if not L.autoWestminster._tmp.modes then
		return {}
	end
	L.autoWestminster._tmp.obj = L.autoWestminster._tmp.modes:FindFirstChild("Objective")
	if not L.autoWestminster._tmp.obj then
		return {}
	end
	L.autoWestminster._tmp.barricade = L.autoWestminster._tmp.obj:FindFirstChild("StreetBarricade")
	if not L.autoWestminster._tmp.barricade then
		return {}
	end
	L.autoWestminster._tmp.model = L.autoWestminster._tmp.barricade:FindFirstChild("Model")
	if not L.autoWestminster._tmp.model then
		return {}
	end
	L.autoWestminster._tmp.boundingBox = L.autoWestminster._tmp.model:FindFirstChild("BoundingBox")
	if not L.autoWestminster._tmp.boundingBox then
		return {}
	end
	L.autoWestminster._tmp.parts = {}
	if L.autoWestminster._tmp.boundingBox:IsA("BasePart") then
		L.autoWestminster._tmp.parts[#L.autoWestminster._tmp.parts + 1] = L.autoWestminster._tmp.boundingBox
	end
	L.autoWestminster._tmp.children = L.autoWestminster._tmp.boundingBox:GetDescendants()
	for i = 1, #L.autoWestminster._tmp.children do
		if L.autoWestminster._tmp.children[i]:IsA("BasePart") then
			L.autoWestminster._tmp.parts[#L.autoWestminster._tmp.parts + 1] = L.autoWestminster._tmp.children[i]
		end
	end
	return L.autoWestminster._tmp.parts
end
function L.autoWestminster.getNearestTarget(playerPos)
	L.autoWestminster._tmp.parts = L.autoWestminster.getTargetParts()
	L.autoWestminster._tmp.bestPart = nil
	L.autoWestminster._tmp.bestDist = L.autoWestminster.AttackRange + 1
	for i = 1, #L.autoWestminster._tmp.parts do
		L.autoWestminster._tmp.dist = (L.autoWestminster._tmp.parts[i].Position - playerPos).Magnitude
		if L.autoWestminster._tmp.dist < L.autoWestminster._tmp.bestDist then
			L.autoWestminster._tmp.bestDist = L.autoWestminster._tmp.dist
			L.autoWestminster._tmp.bestPart = L.autoWestminster._tmp.parts[i]
		end
	end
	if not L.autoWestminster._tmp.bestPart then
		return nil, nil, nil, nil
	end
	L.autoWestminster._tmp.hitPos = L.autoWestminster._tmp.bestPart.Position
	L.autoWestminster._tmp.normal = (playerPos - L.autoWestminster._tmp.hitPos).Unit
	return L.autoWestminster._tmp.bestPart, L.autoWestminster._tmp.hitPos, L.autoWestminster._tmp.normal, L.autoWestminster._tmp.bestDist
end
function L.autoWestminster.performAttack(remote, targetPart, hitPos, normal)
	if not remote then
		return
	end
	L.barricadeStrike(remote, "Side", targetPart, hitPos, normal)
end
function L.autoWestminster.attackLoop()
	while L.autoWestminster.enabled do
		L.autoWestminster._tmp.remote, L.autoWestminster._tmp.weapon = L.getHeldToolRemote()
		if L.autoWestminster._tmp.remote and L.autoWestminster._tmp.weapon and LocalPlayer.Character then
			L.autoWestminster._tmp.root = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
			if L.autoWestminster._tmp.root then
				L.autoWestminster._tmp.tPart, L.autoWestminster._tmp.hPos, L.autoWestminster._tmp.normal, L.autoWestminster._tmp.dist = L.autoWestminster.getNearestTarget(L.autoWestminster._tmp.root.Position)
				if L.autoWestminster._tmp.tPart and L.autoWestminster._tmp.dist <= L.autoWestminster.AttackRange then
					L.autoWestminster.performAttack(L.autoWestminster._tmp.remote, L.autoWestminster._tmp.tPart, L.autoWestminster._tmp.hPos, L.autoWestminster._tmp.normal)
				end
			end
		end
		task.wait(L.autoWestminster.AttackInterval)
	end
end
function L.autoWestminster.Start()
	L.barricadeStart(L.autoWestminster, L.autoWestminster.attackLoop, "\u{81EA}\u{52A8}\u{6253}\u{5A01}\u{65AF}\u{7279}\u{654F}\u{969C}\u{788D}\u{5DF2}\u{5F00}\u{542F}")
end
function L.autoWestminster.Stop()
	L.barricadeStop(L.autoWestminster, "\u{81EA}\u{52A8}\u{6253}\u{5A01}\u{65AF}\u{7279}\u{654F}\u{969C}\u{788D}\u{5DF2}\u{5173}\u{95ED}")
end
MapGroups.Westminster:AddCheckbox("AutoWestminsterToggle", { Text = "\u{81EA}\u{52A8}\u{6253}\u{5A01}\u{65AF}\u{7279}\u{654F}\u{969C}\u{788D}", Default = false,
	["Callback"] = function(v)
		if v then
			L.autoWestminster.Start()
		else
			L.autoWestminster.Stop()
		end
	end
})
L.autoLeipzigBarricade = { enabled = false, thread = nil, AttackInterval = 0.3, _tmp = {} }
function L.autoLeipzigBarricade.getTarget()
	L.autoLeipzigBarricade._tmp.leipzig = workspace:FindFirstChild("Leipzig")
	if not L.autoLeipzigBarricade._tmp.leipzig then
		return nil
	end
	L.autoLeipzigBarricade._tmp.modes = L.autoLeipzigBarricade._tmp.leipzig:FindFirstChild("Modes")
	if not L.autoLeipzigBarricade._tmp.modes then
		return nil
	end
	L.autoLeipzigBarricade._tmp.objective = L.autoLeipzigBarricade._tmp.modes:FindFirstChild("Objective")
	if not L.autoLeipzigBarricade._tmp.objective then
		return nil
	end
	L.autoLeipzigBarricade._tmp.barricade = L.autoLeipzigBarricade._tmp.objective:FindFirstChild("Barricade")
	if not L.autoLeipzigBarricade._tmp.barricade then
		return nil
	end
	return L.autoLeipzigBarricade._tmp.barricade:FindFirstChild("Hitbox")
end
function L.autoLeipzigBarricade.performAttack(remote, targetPart)
	if not remote or not targetPart then
		return
	end
	L.autoLeipzigBarricade._tmp.hitPos = v3new(-154.15071105957, -6.2045636177063, -95.362197875977)
	L.autoLeipzigBarricade._tmp.normal = v3new(0.25880479812622, 0, 0.96592962741852)
	L.barricadeStrike(remote, "Side", targetPart, L.autoLeipzigBarricade._tmp.hitPos, L.autoLeipzigBarricade._tmp.normal)
end
function L.autoLeipzigBarricade.attackLoop()
	while L.autoLeipzigBarricade.enabled do
		L.autoLeipzigBarricade._tmp.remote, L.autoLeipzigBarricade._tmp.weapon = L.getHeldToolRemote()
		L.autoLeipzigBarricade._tmp.target = L.autoLeipzigBarricade.getTarget()
		if L.autoLeipzigBarricade._tmp.remote and L.autoLeipzigBarricade._tmp.target then
			L.autoLeipzigBarricade.performAttack(L.autoLeipzigBarricade._tmp.remote, L.autoLeipzigBarricade._tmp.target)
		end
		task.wait(L.autoLeipzigBarricade.AttackInterval)
	end
end
function L.autoLeipzigBarricade.Start()
	L.barricadeStart(L.autoLeipzigBarricade, L.autoLeipzigBarricade.attackLoop, "\u{81EA}\u{52A8}\u{6253}\u{83B1}\u{6BD4}\u{9521}\u{6728}\u{677F}\u{5DF2}\u{5F00}\u{542F}")
end
function L.autoLeipzigBarricade.Stop()
	L.barricadeStop(L.autoLeipzigBarricade, "\u{81EA}\u{52A8}\u{6253}\u{83B1}\u{6BD4}\u{9521}\u{6728}\u{677F}\u{5DF2}\u{5173}\u{95ED}")
end
MapGroups.Leipzig:AddCheckbox("AutoLeipzigToggle", { Text = "\u{81EA}\u{52A8}\u{6253}\u{83B1}\u{6BD4}\u{9521}\u{6728}\u{677F}", Default = false,
	["Callback"] = function(v)
		if v then
			L.autoLeipzigBarricade.Start()
		else
			L.autoLeipzigBarricade.Stop()
		end
	end
})
L.autoCopenhagenGate = { enabled = false, thread = nil, AttackRange = 5, AttackInterval = 0.2, _tmp = {} }
function L.autoCopenhagenGate.getTarget()
	L.autoCopenhagenGate._tmp.copenhagen = workspace:FindFirstChild("Copenhagen")
	if not L.autoCopenhagenGate._tmp.copenhagen then
		return nil
	end
	L.autoCopenhagenGate._tmp.modes = L.autoCopenhagenGate._tmp.copenhagen:FindFirstChild("Modes")
	if not L.autoCopenhagenGate._tmp.modes then
		return nil
	end
	L.autoCopenhagenGate._tmp.obj = L.autoCopenhagenGate._tmp.modes:FindFirstChild("Objective")
	if not L.autoCopenhagenGate._tmp.obj then
		return nil
	end
	L.autoCopenhagenGate._tmp.gateObj = L.autoCopenhagenGate._tmp.obj:FindFirstChild("GateObj")
	if not L.autoCopenhagenGate._tmp.gateObj then
		return nil
	end
	L.autoCopenhagenGate._tmp.gate = L.autoCopenhagenGate._tmp.gateObj:FindFirstChild("Gate")
	if not L.autoCopenhagenGate._tmp.gate then
		return nil
	end
	return L.autoCopenhagenGate._tmp.gate:FindFirstChild("Lock")
end
function L.autoCopenhagenGate.performAttack(remote, target)
	if not remote or not target then
		return
	end
	L.autoCopenhagenGate._tmp.hitPos = v3new(62.246265411377, 9.1976232528687, -45.480701446533)
	L.autoCopenhagenGate._tmp.normal = v3new(0.90587776899338, 0.034834560006857, -0.42210423946381)
	L.barricadeStrike(remote, "Thrust", target, L.autoCopenhagenGate._tmp.hitPos, L.autoCopenhagenGate._tmp.normal)
end
function L.autoCopenhagenGate.attackLoop()
	while L.autoCopenhagenGate.enabled do
		L.autoCopenhagenGate._tmp.remote, L.autoCopenhagenGate._tmp.weapon = L.getHeldToolRemote()
		L.autoCopenhagenGate._tmp.target = L.autoCopenhagenGate.getTarget()
		if L.autoCopenhagenGate._tmp.remote and L.autoCopenhagenGate._tmp.target and LocalPlayer.Character then
			L.autoCopenhagenGate._tmp.root = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
			if L.autoCopenhagenGate._tmp.root then
				local rdx, rdy, rdz = L.autoCopenhagenGate._tmp.root.Position.X - L.autoCopenhagenGate._tmp.target.Position.X, L.autoCopenhagenGate._tmp.root.Position.Y - L.autoCopenhagenGate._tmp.target.Position.Y, L.autoCopenhagenGate._tmp.root.Position.Z - L.autoCopenhagenGate._tmp.target.Position.Z
				if rdx * rdx + rdy * rdy + rdz * rdz
					<= L.autoCopenhagenGate.AttackRange * L.autoCopenhagenGate.AttackRange
				then
					L.autoCopenhagenGate.performAttack(L.autoCopenhagenGate._tmp.remote, L.autoCopenhagenGate._tmp.target)
				end
			end
		end
		task.wait(L.autoCopenhagenGate.AttackInterval)
	end
end
function L.autoCopenhagenGate.Start()
	L.barricadeStart(L.autoCopenhagenGate, L.autoCopenhagenGate.attackLoop, "\u{81EA}\u{52A8}\u{6253}\u{54E5}\u{672C}\u{54C8}\u{6839}\u{9501}\u{5DF2}\u{5F00}\u{542F}")
end
function L.autoCopenhagenGate.Stop()
	L.barricadeStop(L.autoCopenhagenGate, "\u{81EA}\u{52A8}\u{6253}\u{54E5}\u{672C}\u{54C8}\u{6839}\u{9501}\u{5DF2}\u{5173}\u{95ED}")
end
MapGroups.Copenhagen:AddCheckbox("AutoCopenhagenToggle", { Text = "\u{81EA}\u{52A8}\u{6253}\u{54E5}\u{672C}\u{54C8}\u{6839}\u{9501}", Default = false,
	["Callback"] = function(v)
		if v then
			L.autoCopenhagenGate.Start()
		else
			L.autoCopenhagenGate.Stop()
		end
	end
})
L.autoCannon = { enabled = false, connection = nil, lastReloadTime = 0, reloadCooldown = 0.5 }
function L.autoCannon.findNearestGun()
	local char = LocalPlayer.Character
	if not char or not char.Parent then
		return nil
	end
	local hrp = char:FindFirstChild("HumanoidRootPart")
	if not hrp then
		return nil
	end
	local nearestGun
	local shortestDistance = mathHuge
	local models = L.getInstancesOfClass("Model")
	if not models then
		return nil
	end
	for gunModel in models do
		if gunModel.Name == "12 Pound Gun" then
			local gunModelVal = gunModel:FindFirstChild("Gun") and gunModel.Gun:FindFirstChild("Hole")
			local hole = gunModelVal
			if gunModelVal then
				local dx, dy, dz = hole.Position.X - hrp.Position.X, hole.Position.Y - hrp.Position.Y, hole.Position.Z - hrp.Position.Z
				local distSq = dx * dx + dy * dy + dz * dz
				if distSq < shortestDistance then
					shortestDistance = distSq
					nearestGun = gunModel
				end
			end
		end
	end
	return nearestGun
end
function L.autoCannon.reload()
	local now = tick_()
	if now - L.autoCannon.lastReloadTime < L.autoCannon.reloadCooldown then
		return
	end
	local gun = L.autoCannon.findNearestGun()
	if gun then
		local gunVal = gun:FindFirstChild("Gun")
			and gun.Gun:FindFirstChild("Hole")
			and gun.Gun.Hole:FindFirstChild("Interact")
		local interact = gunVal
		if gunVal and interact:IsA("RemoteEvent") then
			interact:FireServer()
			L.autoCannon.lastReloadTime = now
		end
	end
end
function L.startAutoCannon()
	L.stopAutoCannon()
	L.autoCannon.enabled = true
	L.autoCannon.connection = L.track(RunService.Heartbeat:Connect(L.autoCannon.reload))
	L.notify(TranslateText("\u{81EA}\u{52A8}\u{88C5}\u{586B}\u{5927}\u{70AE}\u{5DF2}\u{5F00}\u{542F}"), 2)
end
function L.stopAutoCannon()
	L.autoCannon.enabled = false
	if L.autoCannon.connection then
		L.autoCannon.connection:Disconnect()
		L.autoCannon.connection = nil
	end
	L.notify(TranslateText("\u{81EA}\u{52A8}\u{88C5}\u{586B}\u{5927}\u{70AE}\u{5DF2}\u{5173}\u{95ED}"), 2)
end
AutoFuncGroup:AddCheckbox("AutoCannonToggle", { Text = "\u{81EA}\u{52A8}\u{88C5}\u{586B}\u{5927}\u{70AE}", Default = false,
	["Callback"] = function(v)
		if v then
			L.startAutoCannon()
		else
			L.stopAutoCannon()
		end
	end
})
L.LondonBoardAuto = { enabled = false, heartbeat = nil, refPos = v3new(-149.42, 31.08, -1354.9), range = 7 }
function L.LondonBoardAuto.getWeaponRemote()
	return L.getHeldToolRemote()
end
L.LondonBoardAuto.cachedLeft = nil
L.LondonBoardAuto.cachedRight = nil
local function getLondonBoards()
	local left, right = L.LondonBoardAuto.cachedLeft, L.LondonBoardAuto.cachedRight
	if left and right and left.Parent and right.Parent then
		return left, right
	end
	local ok, l, r = pcall(function()
		local london = workspace:FindFirstChild("London")
		if not london then
			return nil, nil
		end
		return london.Modes.Objective.SniperSection.BarricadedDoors.Left.Boards, london.Modes.Objective.SniperSection.BarricadedDoors.Right.Boards
	end)
	if not ok then
		return nil, nil
	end
	L.LondonBoardAuto.cachedLeft = l
	L.LondonBoardAuto.cachedRight = r
	return l, r
end
function L.LondonBoardAuto.execute()
	if not L.LondonBoardAuto.enabled then
		return
	end
	local char = LocalPlayer.Character
	if not char then
		return
	end
	local root = char:FindFirstChild("HumanoidRootPart")
	if not root then
		return
	end
	local rdx, rdy, rdz = root.Position.X - L.LondonBoardAuto.refPos.X, root.Position.Y - L.LondonBoardAuto.refPos.Y, root.Position.Z - L.LondonBoardAuto.refPos.Z
	if rdx * rdx + rdy * rdy + rdz * rdz > L.LondonBoardAuto.range * L.LondonBoardAuto.range then
		return
	end
	local remote = L.LondonBoardAuto.getWeaponRemote()
	if not remote then
		return
	end
	local left, right = getLondonBoards()
	if not left or not right then
		return
	end
	local tasks = { 
		function()
			remote:FireServer("PrepareSwing")
		end,
		
		function()
			remote:FireServer("Swing", "Over")
		end,
		
		function()
			remote:FireServer("HitCon", left:GetChildren()[2], v3new(-149.4207611084, 31.076683044434, -1354.8972167969), v3new(-0.000020772218704224, 1, 0.0000762939453125))
		end,
		
		function()
			remote:FireServer("HitCon", right:GetChildren()[2], v3new(-145.2381439209, 33.006237030029, -1366.2482910156), v3new(0.9428722858429, 0.0000762939453125, 0.33315423130989))
		end,
		
		function()
			remote:FireServer("HitCon", left:GetChildren()[2], v3new(-149.55505371094, 29.676874160767, -1354.62890625), v3new(-0.94289720058441, 0.0000058412551879883, -0.33308377861977))
		end,
		
		function()
			remote:FireServer("HitCon", left:GetChildren()[2], v3new(-149.55505371094, 29.676874160767, -1354.62890625), v3new(-0.94289720058441, 0.0000058412551879883, -0.33308377861977))
		end,
		
		function()
			remote:FireServer("HitCon", left:GetChildren()[2], v3new(-150.27769470215, 29.679218292236, -1351.9827880859), v3new(0.94289720058441, -0.0000058412551879883, 0.33308377861977))
		end,
		
		function()
			remote:FireServer("HitCon", right:GetChildren()[2], v3new(-146.18898010254, 32.863513946533, -1363.5573730469), v3new(0.9428722858429, 0.0000762939453125, 0.33315423130989))
		end
	}
	for _, fn in tasks do
		pcall(fn)
	end
end
function L.LondonBoardAuto.start()
	if L.LondonBoardAuto.thread then
		return
	end
	L.LondonBoardAuto.enabled = true
	L.LondonBoardAuto.thread = task.spawn(function()
		while L.LondonBoardAuto.enabled do
			L.LondonBoardAuto.execute()
			task.wait(0.1)
		end
	end)
end
function L.LondonBoardAuto.stop()
	L.LondonBoardAuto.enabled = false
	if L.LondonBoardAuto.thread then
		task.cancel(L.LondonBoardAuto.thread)
		L.LondonBoardAuto.thread = nil
	end
end
MapGroups.London:AddCheckbox("LondonBoardToggle", { Text = "\u{81EA}\u{52A8}\u{6253}\u{4F26}\u{6566}\u{56DB}\u{5757}\u{6728}\u{677F}", Default = false,
	["Callback"] = function(v)
		if v then
			L.LondonBoardAuto.start()
		else
			L.LondonBoardAuto.stop()
		end
	end
})
L.EntryBoardAuto = { enabled = false, thread = nil, range = 8, cachedModel = nil }
function L.EntryBoardAuto.getBoards()
	local cached = L.EntryBoardAuto.cachedModel
	if cached and cached.Parent then
		return cached
	end
	local ok, boards = pcall(function()
		local map = workspace:FindFirstChild("Catacombes de Paris")
		if not map then
			for _, v in workspace:GetChildren() do
				if v.Name:lower():find("catacomb") then
					map = v
					break
				end
			end
		end
		if not map then
			return nil
		end
		return map.Modes.Objective.EntryCatacombs.EntryBoards
	end)
	L.EntryBoardAuto.cachedModel = (ok and boards) or nil
	return L.EntryBoardAuto.cachedModel
end
function L.EntryBoardAuto.findTarget(boards, pos)
	local bestBoard, bestPart, bestDist = nil, nil, L.EntryBoardAuto.range + 0.001
	for _, board in boards:GetChildren() do
		local part = nil
		local dist = math.huge
		if board:IsA("BasePart") then
			part = board
			dist = (board.Position - pos).Magnitude
		else
			local okPivot, pivot = pcall(function()
				return board:GetPivot().Position
			end)
			if okPivot and pivot then
				dist = (pivot - pos).Magnitude
			end
			for _, d in board:GetDescendants() do
				if d:IsA("BasePart") then
					local dd = (d.Position - pos).Magnitude
					if dd < dist then
						dist = dd
						part = d
					end
				end
			end
		end
		if part and dist <= bestDist then
			bestDist = dist
			bestBoard = board
			bestPart = part
		end
	end
	return bestBoard, bestPart
end
function L.EntryBoardAuto.execute()
	if not L.EntryBoardAuto.enabled then
		return
	end
	local char = LocalPlayer.Character
	if not char then
		return
	end
	local root = char:FindFirstChild("HumanoidRootPart")
	if not root then
		return
	end
	local remote = L.getHeldToolRemote()
	if not remote then
		return
	end
	local boards = L.EntryBoardAuto.getBoards()
	if not boards then
		return
	end
	local board, part = L.EntryBoardAuto.findTarget(boards, root.Position)
	if not board or not part then
		return
	end
	local hitPos = part.Position
	local normal = part.CFrame.LookVector
	pcall(function()
		remote:FireServer("Swing", "Side", "Left")
	end)
	pcall(function()
		remote:FireServer("HitCon", board, hitPos, normal)
	end)
end
function L.EntryBoardAuto.start()
	if L.EntryBoardAuto.thread then
		return
	end
	L.EntryBoardAuto.enabled = true
	L.EntryBoardAuto.thread = task.spawn(function()
		while L.EntryBoardAuto.enabled do
			L.EntryBoardAuto.execute()
			task.wait(0.1)
		end
	end)
end
function L.EntryBoardAuto.stop()
	L.EntryBoardAuto.enabled = false
	if L.EntryBoardAuto.thread then
		task.cancel(L.EntryBoardAuto.thread)
		L.EntryBoardAuto.thread = nil
	end
end
MapGroups.Catacombes:AddCheckbox("EntryBoardToggle", { Text = "\u{81EA}\u{52A8}\u{6253}\u{5730}\u{4E0B}\u{5893}\u{7A74}\u{6728}\u{677F}", Default = false,
	["Callback"] = function(v)
		if v then
			L.EntryBoardAuto.start()
		else
			L.EntryBoardAuto.stop()
		end
	end
})
do
	local lp = LocalPlayer
	local bridgeIsRunning = false
	local bridgeMainLoopThread = nil
	local bridgeTeleportLoopConnection = nil
	local bridgeIsTeleporting = false
	local bridgeTeleportTargetPosition = nil
	local bridgeCurrentStep = "\u{68C0}\u{67E5}\u{4FEE}\u{7406}"
	local bridgeRepairingInProgress = false
	local bridgeWoodCache = {}
	local bridgeWoodCacheValid = false
	local bridgeWoodCacheTime = 0
	local bridgeCurrentTargetLog = nil
	local bridgeOriginalGravity = workspace.Gravity
	local bridgeSafeFallThreshold = 50
	local bridgeTeleportUseCount = 0
	local bridgeTeleportCooldownUntil = 0
	local function bridgeIsHoldingLog()
		local char = lp.Character
		if not char then
			return false
		end
		for _, obj in char:GetChildren() do
			if obj:IsA("Tool") and obj.Name == "Log" then
				return true
			end
		end
		return false
	end
	local function bridgeGetGroundHeight(position)
		local rayOrigin = Vector3.new(position.X, position.Y + 10, position.Z)
		local rayDirection = Vector3.new(0, -1000, 0)
		local raycastParams = RaycastParams.new()
		raycastParams.FilterType = Enum.RaycastFilterType.Blacklist
		if lp.Character then
			raycastParams.FilterDescendantsInstances = { lp.Character }
		end
		local raycastResult = workspace:Raycast(rayOrigin, rayDirection, raycastParams)
		if raycastResult then
			return raycastResult.Position.Y
		end
		return nil
	end
	local function bridgeStopTeleportLoop()
		if bridgeTeleportLoopConnection then
			bridgeTeleportLoopConnection:Disconnect()
			bridgeTeleportLoopConnection = nil
		end
		bridgeIsTeleporting = false
		bridgeTeleportTargetPosition = nil
	end
	local function bridgeStartTeleportLoop(targetPosition)
		bridgeStopTeleportLoop()
		local now = tick()
		if now < bridgeTeleportCooldownUntil then
			local waitTime = bridgeTeleportCooldownUntil - now
			local t0 = tick()
			while bridgeIsRunning and tick() - t0 < waitTime do
				RunService.Heartbeat:Wait()
			end
			if not bridgeIsRunning then
				return
			end
		end
		bridgeTeleportUseCount = bridgeTeleportUseCount + 1
		if bridgeTeleportUseCount >= 3 then
			bridgeTeleportUseCount = 0
			bridgeTeleportCooldownUntil = tick() + 4
		end
		local groundHeight = bridgeGetGroundHeight(targetPosition)
		local adjustedPos
		if groundHeight then
			local maxHeight = groundHeight + 5
			local desiredY = targetPosition.Y
			adjustedPos = Vector3.new(targetPosition.X, math.min(desiredY, maxHeight), targetPosition.Z)
		else
			adjustedPos = targetPosition
		end
		bridgeIsTeleporting = true
		bridgeTeleportTargetPosition = adjustedPos
		bridgeTeleportLoopConnection = L.track(RunService.Heartbeat:Connect(function()
			local char = lp.Character
			if not char or not bridgeIsRunning then
				bridgeStopTeleportLoop()
				return
			end
			local root = char:FindFirstChild("HumanoidRootPart")
			if not root then
				bridgeStopTeleportLoop()
				return
			end
			local currentRot = root.CFrame - root.CFrame.Position
			root.CFrame = CFrame.new(bridgeTeleportTargetPosition) * currentRot
			root.AssemblyLinearVelocity = Vector3.new()
			root.AssemblyAngularVelocity = Vector3.new()
		end))
	end
	local function bridgeDynamicScanWood()
		if bridgeWoodCacheValid and tick() - bridgeWoodCacheTime < 1 then
			return bridgeWoodCache
		end
		local berezina = workspace:FindFirstChild("Berezina")
		if not berezina then
			return {}
		end
		local modes = berezina:FindFirstChild("Modes")
		if not modes then
			return {}
		end
		local holdout = modes:FindFirstChild("Holdout")
		if not holdout then
			return {}
		end
		local logsFolder = holdout:FindFirstChild("Log")
		if not logsFolder then
			return {}
		end
		local newCache = {}
		for _, item in logsFolder:GetChildren() do
			if item.Name == "Log" then
				local insert = table.insert
				local itemVal = item.Position
				insert(newCache, { object = item, position = itemVal or Vector3.new() })
			end
		end
		bridgeWoodCache = newCache
		bridgeWoodCacheValid = true
		bridgeWoodCacheTime = tick()
		return newCache
	end
	local function bridgeFindNearestLog()
		local char = lp.Character
		if not char then
			return nil, 0, Vector3.new()
		end
		local root = char:FindFirstChild("HumanoidRootPart")
		if not root then
			return nil, 0, Vector3.new()
		end
		local woodList = bridgeDynamicScanWood()
		if #woodList == 0 then
			return nil, 0, Vector3.new()
		end
		if bridgeCurrentTargetLog then
			for _, woodData in woodList do
				if woodData.object == bridgeCurrentTargetLog then
					local woodDataVal = woodData.object.Position or woodData.object:GetModelCFrame().Position
					local dist = (root.Position - woodDataVal).Magnitude
					return woodData.object, dist, woodDataVal
				end
			end
			bridgeCurrentTargetLog = nil
		end
		local nearestLog, nearestDist, nearestPos = nil, math.huge, Vector3.new()
		for _, woodData in woodList do
			local woodDataValVal = woodData.object.Position or woodData.object:GetModelCFrame().Position
			local pos = woodDataValVal
			local dist = (root.Position - woodDataValVal).Magnitude
			if dist < nearestDist then
				nearestDist, nearestLog, nearestPos = dist, woodData.object, pos
			end
		end
		if nearestLog then
			bridgeCurrentTargetLog = nearestLog
		end
		return nearestLog, nearestDist, nearestPos
	end
	local function bridgeFindPlacePosition()
		local char = lp.Character
		if not char then
			return nil, 0
		end
		local root = char:FindFirstChild("HumanoidRootPart")
		if not root then
			return nil, 0
		end
		local workspaceVal = workspace:FindFirstChild("Berezina")
			and workspace.Berezina:FindFirstChild("Modes")
			and workspace.Berezina.Modes:FindFirstChild("Holdout")
			and workspace.Berezina.Modes.Holdout:FindFirstChild("Bridge")
		local bridgeFolder = workspaceVal
		if not workspaceVal then
			return nil, 0
		end
		local nearestPos, nearestDist = nil, math.huge
		for _, section in bridgeFolder:GetChildren() do
			if section.Name:match("^BridgeSection%d+$") then
				for _, child in section:GetDescendants() do
					if child.Name == "PlaceLogProximityPrompt" then
						local pos = child.Parent.Position
						local dist = (root.Position - pos).Magnitude
						if dist < nearestDist then
							nearestDist, nearestPos = dist, pos
						end
					end
				end
			end
		end
		return nearestPos, nearestDist
	end
	local function bridgeCheckNeedRepair()
		local bridgeRoot = workspace:FindFirstChild("Berezina")
		if not bridgeRoot then
			return nil
		end
		local bridgeRootVal = bridgeRoot:FindFirstChild("Modes")
			and bridgeRoot.Modes:FindFirstChild("Holdout")
			and bridgeRoot.Modes.Holdout:FindFirstChild("Bridge")
		local bridgeFolder = bridgeRootVal
		if not bridgeRootVal then
			return nil
		end
		local char = lp.Character
		if not char then
			return nil
		end
		local root = char:FindFirstChild("HumanoidRootPart")
		if not root then
			return nil
		end
		local repairPos
		local nearestDist = math.huge
		for _, section in bridgeFolder:GetChildren() do
			if not section.Name:match("^BridgeSection%d+$") then
				continue
			end
			local posts = section:FindFirstChild("Posts")
			if posts then
				for _, part in posts:GetChildren() do
					if part:IsA("BasePart") or part:IsA("Model") then
						local health = part:FindFirstChild("ConstructHealth")
						if health and health:IsA("NumberValue") then
							local partVal = part.Position or part:GetModelCFrame().Position
							local pos = partVal
							local dist = (root.Position - partVal).Magnitude
							if dist < nearestDist then
								nearestDist, repairPos = dist, pos
							end
						end
					end
				end
			end
			local beam = section:FindFirstChild("Beam")
			if beam then
				local health = beam:FindFirstChild("ConstructHealth")
				if health and health:IsA("NumberValue") then
					local beamVal = beam.Position or beam:GetModelCFrame().Position
					local pos = beamVal
					local dist = (root.Position - beamVal).Magnitude
					if dist < nearestDist then
						nearestDist, repairPos = dist, pos
					end
				end
			end
			for _, child in section:GetChildren() do
				if child.Name == "Joists" then
					local health = child:FindFirstChild("ConstructHealth")
					if health and health:IsA("NumberValue") then
						local childVal = child.Position or child:GetModelCFrame().Position
						local pos = childVal
						local dist = (root.Position - childVal).Magnitude
						if dist < nearestDist then
							nearestDist, repairPos = dist, pos
						end
					end
				end
			end
		end
		return repairPos
	end
	local function bridgeGoRepair()
		local repairPos = bridgeCheckNeedRepair()
		if not repairPos then
			bridgeRepairingInProgress = false
			return false
		end
		local groundHeight = bridgeGetGroundHeight(repairPos)
		bridgeStartTeleportLoop(groundHeight and Vector3.new(repairPos.X, groundHeight + 1.5, repairPos.Z) or repairPos)
		bridgeRepairingInProgress = true
		local startTime = tick()
		while bridgeIsRunning and tick() - startTime < 5 do
			if tick() - startTime > 1 then
				local stillNeed = bridgeCheckNeedRepair()
				if not stillNeed then
					bridgeStopTeleportLoop()
					bridgeRepairingInProgress = false
					return true
				end
			end
			RunService.Heartbeat:Wait()
		end
		bridgeStopTeleportLoop()
		if bridgeCheckNeedRepair() then
			bridgeRepairingInProgress = true
			return false
		end
		bridgeRepairingInProgress = false
		return true
	end
	local function bridgeGetLog()
		if not bridgeIsRunning then
			return false
		end
		bridgeCurrentStep = "\u{83B7}\u{53D6}\u{6728}\u{6750}"
		local log, logDist, logPos = bridgeFindNearestLog()
		if not log then
			return false
		end
		local groundHeight = bridgeGetGroundHeight(logPos)
		local groundHeightRef = groundHeight and Vector3.new(logPos.X, math.min(logPos.Y + 0.5, groundHeight + 3), logPos.Z)
		bridgeStartTeleportLoop(groundHeightRef or Vector3.new(logPos.X, logPos.Y + 0.5, logPos.Z))
		local targetLog = log
		local startTime = tick()
		while bridgeIsRunning and tick() - startTime < 3 do
			if not targetLog or not targetLog.Parent then
				bridgeStopTeleportLoop()
				if bridgeIsHoldingLog() then
					bridgeCurrentStep = "\u{68C0}\u{67E5}\u{4FEE}\u{7406}"
					return true
				end
				bridgeCurrentTargetLog = nil
				return false
			end
			if bridgeIsHoldingLog() then
				bridgeStopTeleportLoop()
				bridgeCurrentStep = "\u{68C0}\u{67E5}\u{4FEE}\u{7406}"
				return true
			end
			RunService.Heartbeat:Wait()
		end
		bridgeStopTeleportLoop()
		bridgeCurrentStep = "\u{68C0}\u{67E5}\u{4FEE}\u{7406}"
		return false
	end
	local function bridgePlaceLog()
		if not bridgeIsRunning then
			return false
		end
		bridgeCurrentStep = "\u{653E}\u{7F6E}\u{6728}\u{6750}"
		local placePos = bridgeFindPlacePosition()
		if not placePos then
			bridgeCurrentStep = "\u{68C0}\u{67E5}\u{4FEE}\u{7406}"
			return false
		end
		local groundHeight = bridgeGetGroundHeight(placePos)
		bridgeStartTeleportLoop(groundHeight and Vector3.new(placePos.X, groundHeight + 1, placePos.Z) or placePos)
		local startTime = tick()
		while bridgeIsRunning and tick() - startTime < 3 do
			if not bridgeIsHoldingLog() then
				bridgeStopTeleportLoop()
				bridgeCurrentStep = "\u{68C0}\u{67E5}\u{4FEE}\u{7406}"
				return true
			end
			RunService.Heartbeat:Wait()
		end
		bridgeStopTeleportLoop()
		bridgeCurrentStep = "\u{68C0}\u{67E5}\u{4FEE}\u{7406}"
		return false
	end
	local function bridgeMainLoop()
		while true do
			if bridgeIsRunning then
				if bridgeCurrentStep == "\u{68C0}\u{67E5}\u{4FEE}\u{7406}" then
					local needRepair = bridgeCheckNeedRepair()
					if needRepair then
						bridgeGoRepair()
					elseif bridgeIsHoldingLog() then
						bridgeCurrentStep = "\u{653E}\u{7F6E}\u{6728}\u{6750}"
					else
						bridgeCurrentStep = "\u{83B7}\u{53D6}\u{6728}\u{6750}"
					end
				elseif bridgeCurrentStep == "\u{83B7}\u{53D6}\u{6728}\u{6750}" then
					bridgeGetLog()
				elseif bridgeCurrentStep == "\u{653E}\u{7F6E}\u{6728}\u{6750}" then
					bridgePlaceLog()
				end
			end
			RunService.Heartbeat:Wait()
		end
	end
	local function bridgeStart()
		if bridgeMainLoopThread then
			coroutine.close(bridgeMainLoopThread)
		end
		bridgeMainLoopThread = coroutine.create(bridgeMainLoop)
		coroutine.resume(bridgeMainLoopThread)
	end
	local function bridgeStop()
		bridgeIsRunning = false
		bridgeStopTeleportLoop()
		bridgeCurrentStep = "\u{68C0}\u{67E5}\u{4FEE}\u{7406}"
		bridgeRepairingInProgress = false
		bridgeTeleportUseCount = 0
		bridgeTeleportCooldownUntil = 0
	end
	MapGroups.Berezina:AddCheckbox("BridgeAutoRepairSemiToggle", { Text = "\u{81EA}\u{52A8}\u{4FEE}\u{6865}\u{FF3B}\u{534A}\u{81EA}\u{52A8}\u{FF3D}", Default = false,
		["Callback"] = function(state)
			bridgeIsRunning = state
			if state then
				bridgeStart()
			else
				bridgeStop()
			end
		end
	})
end
L.autoFeatures = L.autoFeatures or {}
L.autoFeatures.autoLog = L.autoFeatures.autoLog or { active = false, connection = nil }
MapGroups.Berezina:AddCheckbox("AutoLogToggle", { Text = "\u{81EA}\u{52A8}\u{62FF}\u{6728}\u{5934}", Default = false,
	["Callback"] = function(state)
		L.autoFeatures.autoLog.active = state
		if state then
			if L.autoFeatures.autoLog.connection then
				task.cancel(L.autoFeatures.autoLog.connection)
			end
			L.autoFeatures.autoLog.connection = task.spawn(function()
				while L.autoFeatures.autoLog.active do
					local remoteEvent = workspace:FindFirstChild("Berezina")
						and workspace.Berezina:FindFirstChild("Modes")
						and workspace.Berezina.Modes:FindFirstChild("Holdout")
						and workspace.Berezina.Modes.Holdout:FindFirstChild("Log")
						and workspace.Berezina.Modes.Holdout.Log:FindFirstChild("Log")
						and workspace.Berezina.Modes.Holdout.Log.Log:FindFirstChild("Interact")
					if remoteEvent and remoteEvent:IsA("RemoteEvent") then
						pcall(function()
							remoteEvent:FireServer()
						end)
					end
					task.wait(0.2)
				end
			end)
		elseif L.autoFeatures.autoLog.connection then
			task.cancel(L.autoFeatures.autoLog.connection)
			L.autoFeatures.autoLog.connection = nil
		end
	end
})
L.autoFeatures.autoPlace = L.autoFeatures.autoPlace or { active = false, connection = nil }
MapGroups.Berezina:AddCheckbox("AutoPlaceToggle", { Text = "\u{81EA}\u{52A8}\u{653E}\u{7F6E}\u{6728}\u{5934}", Default = false,
	["Callback"] = function(state)
		L.autoFeatures.autoPlace.active = state
		if state then
			if L.autoFeatures.autoPlace.connection then
				task.cancel(L.autoFeatures.autoPlace.connection)
			end
			L.autoFeatures.autoPlace.connection = task.spawn(function()
				while L.autoFeatures.autoPlace.active do
					local prompts = L.getInstancesOfClass("ProximityPrompt")
					if prompts then
						for prompt in prompts do
							if prompt.Name == "PlaceLogProximityPrompt" then
								pcall(function()
									fireproximityprompt(prompt)
								end)
							end
						end
					end
					task.wait(0.1)
				end
			end)
		elseif L.autoFeatures.autoPlace.connection then
			task.cancel(L.autoFeatures.autoPlace.connection)
			L.autoFeatures.autoPlace.connection = nil
		end
	end
})
do
	local lp = LocalPlayer
	local function getNearestConstruct()
		local char = lp.Character
		if not char or not char:FindFirstChild("HumanoidRootPart") then
			return nil
		end
		local root = char.HumanoidRootPart
		local workspaceValVal = workspace:FindFirstChild("Berezina")
			and workspace.Berezina:FindFirstChild("Modes")
			and workspace.Berezina.Modes:FindFirstChild("Holdout")
			and workspace.Berezina.Modes.Holdout:FindFirstChild("Bridge")
		local bridge = workspaceValVal
		if not workspaceValVal then
			return nil
		end
		local nearest, dist = nil, math.huge
		for _, section in bridge:GetChildren() do
			if not section:IsA("Model") then
				continue
			end
			local posts = section:FindFirstChild("Posts")
			if posts then
				for _, part in posts:GetChildren() do
					if part:IsA("BasePart") and part:FindFirstChild("ConstructHealth") then
						local d = (part.Position - root.Position).Magnitude
						if d < dist then
							dist = d
							nearest = part.ConstructHealth
						end
					end
				end
			end
			local beam = section:FindFirstChild("Beam")
			if beam and beam:FindFirstChild("ConstructHealth") then
				local d = (beam.Position - root.Position).Magnitude
				if d < dist then
					dist = d
					nearest = beam.ConstructHealth
				end
			end
			for _, child in section:GetChildren() do
				if child.Name == "Joists" and child:FindFirstChild("ConstructHealth") then
					local d = (child.Position - root.Position).Magnitude
					if d < dist then
						dist = d
						nearest = child.ConstructHealth
					end
				end
			end
		end
		return nearest
	end
	local function doRepairBridge()
		local target = getNearestConstruct()
		if not target then
			return
		end
		local backpack = lp:FindFirstChild("Backpack")
		if not backpack then
			return
		end
		local backpackVal = backpack:FindFirstChild("Hammer") or backpack:FindFirstChild("Claw Hammer")
		local hammer = backpackVal
		if not backpackVal or not hammer:FindFirstChild("RemoteEvent") then
			return
		end
		hammer.RemoteEvent:FireServer("Repair", target)
	end
	L.autoFeatures.autoRepairBridge = L.autoFeatures.autoRepairBridge or { active = false, connection = nil }
	MapGroups.Berezina:AddCheckbox("AutoRepairBridgeToggle", { Text = "\u{81EA}\u{52A8}\u{4FEE}\u{6865}", Default = false,
		["Callback"] = function(state)
			L.autoFeatures.autoRepairBridge.active = state
			if state then
				if L.autoFeatures.autoRepairBridge.connection then
					L.autoFeatures.autoRepairBridge.connection:Disconnect()
				end
				L.autoFeatures.autoRepairBridge.connection = L.track(RunService.Heartbeat:Connect(doRepairBridge))
			elseif L.autoFeatures.autoRepairBridge.connection then
				L.autoFeatures.autoRepairBridge.connection:Disconnect()
				L.autoFeatures.autoRepairBridge.connection = nil
			end
		end
	})
end
L.waveNum = 1
function L.sendChatCmd(cmd)
	local ok = pcall(function()
		local tcs = cloneref(game:GetService("TextChatService"))
		tcs:FindFirstChild("TextChannels").RBXGeneral:SendAsync(cmd)
	end)
	if not ok then
		local events = ReplicatedStorage:FindFirstChild("Events")
		local chatUpdate = events and events:FindFirstChild("ChatUpdate")
		if chatUpdate then
			pcall(function()
				chatUpdate:FireServer(cmd)
			end)
		end
	end
end
local PVP = { _velHistory = {} }
L.fpsBoost = L.fpsBoost or {}
function L.fpsBoost.cleanup()
	if type(PVP._velHistory) == "table" then
		for p in PVP._velHistory do
			if not p or not p.Parent then
				PVP._velHistory[p] = nil
			end
		end
	end
	if PVP.aimSystem and PVP.aimSystem.ZombieCache and type(PVP.aimSystem.ZombieCache.List) == "table" then
		local alive = {}
		for _, z in PVP.aimSystem.ZombieCache.List do
			if z and z.Parent then
				alive[#alive + 1] = z
			end
		end
		PVP.aimSystem.ZombieCache.List = alive
	end
	if PVP.silentTarget and PVP.silentTarget.aimPos and PVP.silentTarget.aimPos.Magnitude == -1 then
		PVP.silentTarget = nil
	end
end
local PvpGroup = Tabs.AutoFunc:AddGroupbox({ Side = "Right", Name = "PVP \u{529F}\u{80FD}", IconName = "swords",
	Description = "\u{6218}\u{6597}\u{8F85}\u{52A9}"
})
PvpGroup:AddCheckbox("PvpAimbotToggle", { Text = "\u{5F00}\u{542F}\u{81EA}\u{7784}", Default = false,
	["Callback"] = function(state)
		if PVP and PVP.toggle then
			PVP.toggle(state)
		end
	end
})
PvpGroup:AddCheckbox("PvpSilentToggle", { Text = "\u{542F}\u{7528}\u{9759}\u{9ED8}", Default = false,
	["Callback"] = function(state)
		PVP.silentMode = state
		if PVP.aimEnabled then
			if state then
				PVP.setupSilentHook()
			else
				PVP.removeSilentHook()
			end
		end
	end
})
PvpGroup:AddCheckbox("PvpIndicatorToggle", { Text = "\u{9690}\u{85CF}\u{76EE}\u{6807}\u{6307}\u{793A}\u{5668}", Default = false,
	["Callback"] = function(state)
		PVP.indicatorHidden = state
		if state then
			PVP.hideIndicator()
		end
	end
})
PvpGroup:AddDropdown("PvpAimPart", { Text = "\u{7784}\u{51C6}\u{90E8}\u{4F4D}", Values = { "\u{5934}\u{90E8}", "\u{8EAB}\u{4F53}", "\u{667A}\u{80FD}\u{5207}\u{6362}" },
	Value = "\u{5934}\u{90E8}",
	["FormatDisplayValue"] = function(Value)
		return TranslateText(Value)
	end,
	
	["Callback"] = function(value)
		if PVP and PVP.setAimPart then
			PVP.setAimPart(value)
		end
	end
})
PvpGroup:AddDropdown("PvpTargetPriority", { Text = "\u{76EE}\u{6807}\u{4F18}\u{5148}\u{7EA7}",
	Values = { "\u{8840}\u{91CF}\u{6700}\u{4F4E}", "\u{6700}\u{8FD1}", "\u{6700}\u{8FDC}" },
	Value = "\u{8840}\u{91CF}\u{6700}\u{4F4E}",
	["Callback"] = function(value)
		PVP.targetPriority = value
	end
})
FeatureSlider(PvpGroup, "PvpAimbotToggle", "PvpFOVSize", { Text = "\u{7784}\u{51C6}\u{5927}\u{5C0F}", Default = 90, Min = 1, Max = 360, Suffix = "\u{B0}",
	["Callback"] = function(value)
		if PVP and PVP.setFOV then
			PVP.setFOV(value)
		end
	end
})
FeatureSlider(PvpGroup, "PvpAimbotToggle", "PvpSmoothness", { Text = "\u{81EA}\u{7784}\u{5E73}\u{6ED1}\u{5EA6}", Default = 50, Min = 0, Max = 100, Rounding = 0,
	["Callback"] = function(value)
		PVP.smoothness = value
	end
})
FeatureSlider(PvpGroup, "PvpAimbotToggle", "PvpLeadAdjust", { Text = "\u{9884}\u{5224}\u{91CF}\u{5FAE}\u{8C03}", Default = 0, Min = 0, Max = 100, Rounding = 0,
	["Callback"] = function(value)
		PVP.leadAdjust = value
	end
})
PvpGroup:AddCheckbox("PvpShowFov", { Text = "\u{663E}\u{793A}FOV\u{8303}\u{56F4}", Default = false,
	["Callback"] = function(state)
		PVP.toggleFOV(state)
	end
})
PvpGroup:AddDropdown("PvpDevice", { Text = "\u{8BBE}\u{5907}\u{9009}\u{62E9}", Values = { "PC", "\u{624B}\u{673A}" }, Value = "PC",
	["Callback"] = function(value)
		PVP.device = value == "\u{624B}\u{673A}" and "Mobile" or "PC"
	end
})
PvpGroup:AddCheckbox("PvpTeamCheck", { Text = "\u{961F}\u{4F0D}\u{68C0}\u{6D4B}", Default = false,
	["Callback"] = function(state)
		if PVP and PVP.toggleTeamCheck then
			PVP.toggleTeamCheck(state)
		end
	end
})
PvpGroup:AddCheckbox("PvpWallCheck", { Text = "\u{5899}\u{4F53}\u{68C0}\u{6D4B}", Default = true,
	["Callback"] = function(state)
		if PVP and PVP.toggleWallCheck then
			PVP.toggleWallCheck(state)
		end
	end
})
PvpGroup:AddCheckbox("PvpPrediction", { Text = "\u{5B50}\u{5F39}\u{9884}\u{5224}", Default = false,
	["Callback"] = function(state)
		if PVP and PVP.togglePrediction then
			PVP.togglePrediction(state)
		end
	end
})
PvpGroup:AddCheckbox("PvpMeleeAura", { Text = "\u{6740}\u{622E}\u{5149}\u{73AF}\u{FF08}\u{8FD1}\u{6218}\u{FF09}", Default = false,
	["Callback"] = function(state)
		if PVP and PVP.toggleMelee then
			PVP.toggleMelee(state)
		end
	end
})
PvpGroup:AddCheckbox("PvpTeleport", { Text = "传送至敌方身后", Default = false,
	["Callback"] = function(state)
		if PVP and PVP.toggleTeleport then
			PVP.toggleTeleport(state)
		end
	end
})
PvpGroup:AddCheckbox("PvpForceEquip", { Text = "\u{5F3A}\u{5236}\u{88C5}\u{5907}\u{6B66}\u{5668}", Default = false,
	["Callback"] = function(state)
		if PVP and PVP.toggleForceEquip then
			PVP.toggleForceEquip(state)
		end
	end
})
PVP.weaponSpeedMap = L.WEAPON_SPEED_MAP
function PVP.getCurrentBulletSpeed()
	return L.sharedGetCurrentBulletSpeed()
end
function PVP.getPing()
	return L.sharedGetPing()
end
function PVP.getShotsLoaded()
	local char = LocalPlayer.Character
	local charRef = char and char:FindFirstChildOfClass("Tool")
	return L.sharedGetShotsLoaded(charRef)
end
PVP.aimEnabled = false
PVP.aimPart = "Head"
PVP.targetPriority = "\u{8840}\u{91CF}\u{6700}\u{4F4E}"
PVP.grenadeESP = false
PVP.showFov = false
PVP.device = "PC"
PVP.fovCircle = nil
PVP.fovConn = nil
PVP.fov = 90
PVP.smoothness = 50
PVP.leadAdjust = 0
PVP.teamCheck = false
PVP.prediction = false
PVP.wallCheck = true
PVP.aimConn = nil
PVP.meleeEnabled = false
PVP.meleeConn = nil
PVP.tpEnabled = false
PVP.tpThread = nil
PVP.tpTarget = nil
PVP.tpHighlight = nil
PVP.bulletSpeed = 800
PVP.silentMode = false
PVP.silentHook = nil
PVP.silentTarget = nil
PVP._lastDistNotify = 0
PVP._velHistory = {}

PVP.indicatorData = nil
PVP.indicatorPart = nil
PVP.indicatorHidden = false
PVP.aimCondition = false
function L.ensureAimAnchor(store, name)
	if not store.indicatorPart or not store.indicatorPart.Parent then
		store.indicatorPart = Instance.new("Part")
		store.indicatorPart.Name = name
		store.indicatorPart.Size = v3new(0.2, 0.2, 0.2)
		store.indicatorPart.Transparency = 1
		store.indicatorPart.CanCollide = false
		store.indicatorPart.Anchored = true
		store.indicatorPart.Parent = workspace
	end
	return store.indicatorPart
end
function L.buildAimBillboard(store)
	local bill = New("BillboardGui", { Size = UDim2.new(0, 25, 0, 25), StudsOffset = v3new(0, 0, 0), AlwaysOnTop = true,
		Adornee = store.indicatorPart
	}, store.indicatorPart)
	local container = New("Frame", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1 }, bill)
	local outer = New("Frame", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1 }, container)
	local outerStroke = New("UIStroke", { Thickness = 1, Color = c3rgb(255, 255, 255), Transparency = 0.2,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	}, outer)
	New("UICorner", { CornerRadius = UDim.new(1, 0) }, outer)
	local inner = New("Frame", { Size = UDim2.new(0.65, 0, 0.65, 0), Position = UDim2.new(0.175, 0, 0.175, 0),
		BackgroundTransparency = 1
	}, container)
	local innerStroke = New("UIStroke", { Thickness = 0.7, Color = c3rgb(255, 255, 255), Transparency = 0.35,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	}, inner)
	New("UICorner", { CornerRadius = UDim.new(1, 0) }, inner)
	return bill, container, outer, outerStroke, inner, innerStroke
end
function L.teardownAimVisual(store)
	if store.indicatorData then
		if store.indicatorData.billboard then
			store.indicatorData.billboard:Destroy()
		end
		store.indicatorData = nil
	end
	if store.indicatorPart then
		store.indicatorPart:Destroy()
		store.indicatorPart = nil
	end
end
function PVP.updateIndicator(aimPos, hasTarget)
	if PVP.indicatorHidden then
		L.teardownAimVisual(PVP)
		return
	end
	if not aimPos then
		L.teardownAimVisual(PVP)
		return
	end
	L.ensureAimAnchor(PVP, "AimIndicatorAnchor")
	PVP.indicatorPart.Position = aimPos
	local pVPOk = not PVP.indicatorData or not PVP.indicatorData.billboard
	if pVPOk or not PVP.indicatorData.billboard.Parent then
		local bill, container, outer, outerStroke, inner, innerStroke = L.buildAimBillboard(PVP)
		local scanline = New("Frame", { Size = UDim2.new(0, 1, 0, 12), Position = UDim2.new(0.5, -0.5, 0.15, 0),
			BackgroundColor3 = c3rgb(255, 255, 255), BackgroundTransparency = 0.3
		}, container)
		New("UICorner", { CornerRadius = UDim.new(0, 1) }, scanline)
		local scanGradient = Instance.new("UIGradient")
		scanGradient.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.9), NumberSequenceKeypoint.new(1, 0.1) })
		scanGradient.Rotation = 180
		scanGradient.Parent = scanline
		local corners = {}
		local cornerPos = { { -1, -1, 0 }, { 1, -1, 90 }, { -1, 1, -90 }, { 1, 1, 180 } }
		for _, pos in cornerPos do
			local group = New("Frame", { Size = UDim2.new(0, 3.5, 0, 3.5), BackgroundTransparency = 1,
				Position = UDim2.new(0.5 + pos[1] * 0.36, -1.75, 0.5 + pos[2] * 0.36, -1.75), Rotation = pos[3]
			}, container)
			New("Frame", { Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = c3rgb(255, 255, 255), BackgroundTransparency = 0.4 }, group)
			New("Frame", { Size = UDim2.new(0, 1, 1, 0), BackgroundColor3 = c3rgb(255, 255, 255), BackgroundTransparency = 0.4 }, group)
			table.insert(corners, group)
		end
		PVP.indicatorData = { billboard = bill, container = container, outer = outer, outerStroke = outerStroke, inner = inner,
			innerStroke = innerStroke, scanline = scanline, corners = corners, rotation = 0, hasTarget = false
		}
		task.spawn(function()
			local rot = 0
			while not L.Unloaded and PVP.indicatorData and PVP.indicatorData.billboard and PVP.indicatorData.billboard.Parent do
				rot = rot + 3
				if PVP.indicatorData.outer then
					PVP.indicatorData.outer.Rotation = rot
				end
				if PVP.indicatorData.inner then
					PVP.indicatorData.inner.Rotation = -rot * 0.6
				end
				if PVP.indicatorData.scanline then
					PVP.indicatorData.scanline.Rotation = rot * 1.5
				end
				local target = PVP.indicatorData.hasTarget
				local breath = (math.sin(tick_() * 4) + 1) / 2 * 0.2 + 0.15
				local breath2 = (math.sin(tick_() * 4 + 0.5) + 1) / 2 * 0.25 + 0.2
				if target then
					local g = 0.7 + (math.sin(tick_() * 2) + 1) / 2 * 0.3
					local color = c3rgb(0, mathFloor(g * 255), 80)
					if PVP.indicatorData.outerStroke then
						PVP.indicatorData.outerStroke.Color = color
						PVP.indicatorData.outerStroke.Transparency = breath
					end
					if PVP.indicatorData.innerStroke then
						PVP.indicatorData.innerStroke.Color = color
						PVP.indicatorData.innerStroke.Transparency = breath2
					end
					if PVP.indicatorData.scanline then
						PVP.indicatorData.scanline.BackgroundColor3 = color
						PVP.indicatorData.scanline.BackgroundTransparency = 0.3
					end
					for _, corner in PVP.indicatorData.corners do
						for _, child in corner:GetChildren() do
							if child:IsA("Frame") then
								child.BackgroundColor3 = color
							end
						end
					end
				else
					local white = c3rgb(255, 255, 255)
					if PVP.indicatorData.outerStroke then
						PVP.indicatorData.outerStroke.Color = white
						PVP.indicatorData.outerStroke.Transparency = breath
					end
					if PVP.indicatorData.innerStroke then
						PVP.indicatorData.innerStroke.Color = white
						PVP.indicatorData.innerStroke.Transparency = breath2
					end
					if PVP.indicatorData.scanline then
						PVP.indicatorData.scanline.BackgroundColor3 = white
						PVP.indicatorData.scanline.BackgroundTransparency = 0.3
					end
					for _, corner in PVP.indicatorData.corners do
						for _, child in corner:GetChildren() do
							if child:IsA("Frame") then
								child.BackgroundColor3 = white
							end
						end
					end
				end
				task.wait(0.02)
			end
		end)
	else
		if PVP.indicatorData.billboard.Adornee ~= PVP.indicatorPart then
			PVP.indicatorData.billboard.Adornee = PVP.indicatorPart
		end
		PVP.indicatorData.hasTarget = hasTarget
	end
end
function PVP.hideIndicator()
	L.teardownAimVisual(PVP)
end
function PVP.setupSilentHook()
	if not L.metaHookAvailable() then
		warn("\u{9759}\u{9ED8}\u{81EA}\u{7784}\u{9700}\u{8981} oth/hookmetamethod")
		return
	end
	if PVP.silentHook then
		return
	end
	PVP.silentHook = L.installNamecallHook("PvpSilent", function(self, previous, ...)
		local method = getnamecallmethod and getnamecallmethod()
		if method == "FireServer" and PVP.aimEnabled and PVP.silentMode then
			if L.SilentAim and L.SilentAim.Enabled then
				return previous(self, ...)
			end
			local args = table.pack(...)
			if args[1] == "Fire" and typeof(args[3]) == "Vector3" and PVP.silentTarget
				and PVP.silentTarget.aimPos and LocalPlayer.Character then
				args[3] = PVP.silentTarget.aimPos
				return previous(self, table.unpack(args, 1, args.n))
			end
		end
		return previous(self, ...)
	end)
end
function PVP.removeSilentHook()
	if PVP.silentHook then
		L.removeNamecallHook("PvpSilent")
		PVP.silentHook = nil
	end
end
local function _isHoldingGun()
	local char = LocalPlayer.Character
	local charRefVal = char and char:FindFirstChildOfClass("Tool")
	return L.sharedIsGun(charRefVal)
end
local function isWallBlocking(origin, targetPos, targetModel)
	return L.hasLineOfSightToPoint(origin, targetPos, targetModel)
end
local function _probeTargetHit(targetChar, origin, aimPos)
	if not L._isInstance(targetChar) or not origin or not aimPos then return false end
	local dir = aimPos - origin
	if dir.Magnitude <= 0 then return false end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Whitelist
	params.FilterDescendantsInstances = { targetChar }
	local ok, result = pcall(function()
		return workspace:Raycast(origin, dir, params)
	end)
	return ok and result ~= nil and result.Instance ~= nil and result.Instance:IsDescendantOf(targetChar)
end
local function _findBestTarget()
	local lp = LocalPlayer
	local mc = LocalPlayer.Character
	if not mc then
		return nil
	end
	local mcVal = mc:FindFirstChild("Head") or mc:FindFirstChild("HumanoidRootPart")
	local mHead = mcVal
	if not mcVal then
		return nil
	end
	local cam = workspace.CurrentCamera
	local best, bestDsq, bestDist = nil, mathHuge, mathHuge
	local tool = mc:FindFirstChildOfClass("Tool")
	local bulletSpeed = L.sharedExtractBulletSpeed(tool) or 800
	if bulletSpeed <= 0 and tool then
		local wsPlayers = workspace:FindFirstChild("Players")
		local pf = wsPlayers and wsPlayers:FindFirstChild(LocalPlayer.Name)
		local rt = pf and pf:FindFirstChild(tool.Name)
		local rtSp = rt and L.sharedExtractBulletSpeed(rt)
		if rtSp then bulletSpeed = rtSp end
	end
	if bulletSpeed <= 0 then
		local sp = PVP.getCurrentBulletSpeed()
		if sp and sp > 0 then
			bulletSpeed = sp
		end
	end
	local ping = PVP.getPing()
	local pingDelay = ping / 1000
	local anchor = PVP.fovAnchor()
	local myRoot = mc:FindFirstChild("HumanoidRootPart")
	if not PVP._velHistory then
		PVP._velHistory = {}
	end
	for _, p in Players:GetPlayers() do
		if p == lp or L.isMarked and L.isMarked(p) then
			continue
		end
		local c = p.Character
		if not c then
			continue
		end
		local hu = c:FindFirstChildOfClass("Humanoid")
		if not hu or hu.Health <= 0 or hu.Health > 1000 then
			continue
		end
		if PVP.teamCheck then
			local mt = L.getPlayerTeam(lp)
			local pt = L.getPlayerTeam(p)
			if mt and pt and mt == pt then
				continue
			end
		end
		local tRoot = c:FindFirstChild("HumanoidRootPart") or c:FindFirstChild("UpperTorso") or c:FindFirstChild("Torso")
		local originPos = myRoot and myRoot.Position or cam.CFrame.Position
		local targetPos = c:GetPivot().Position
		local dist = tRoot and (targetPos - originPos).Magnitude or 0
		if not tRoot or dist > 1000 then
			continue
		end
		local pt
		if PVP.aimPart == "Torso" then
			pt = c:FindFirstChild("Torso") or c:FindFirstChild("UpperTorso") or tRoot
		elseif PVP.aimPart == "Smart" then
			local moving = false
			local rv = tRoot.AssemblyLinearVelocity
			if rv and v3new(rv.X, 0, rv.Z).Magnitude > 1 then
				moving = true
			end
			local hist = PVP._velHistory[p]
			if hist and hist.vel and hist.vel.Magnitude > 0.1 then
				moving = true
			end
			if dist >= 100 and moving then
				pt = c:FindFirstChild("Torso") or c:FindFirstChild("UpperTorso") or tRoot
			else
				pt = c:FindFirstChild("Head") or c:FindFirstChild("Torso")
			end
		else
			pt = c:FindFirstChild("Head") or c:FindFirstChild("Torso")
		end
		if not pt then
			continue
		end
		local baseAnchor
		if pt.Name == "HumanoidRootPart" then
			baseAnchor = pt.Position + v3new(0, 1.5, 0)
		else
			baseAnchor = pt.Position
		end
		if PVP.wallCheck and isWallBlocking(mHead.Position, pt.Position, c) then
			continue
		end
		local pos, on = cam:WorldToViewportPoint(pt.Position)
		if not pos or not on or pos.Z <= 0 then
			continue
		end
		local fdx, fdy = pos.X - anchor.X, pos.Y - anchor.Y
		local d2sq = fdx * fdx + fdy * fdy
		if d2sq > PVP.fov * PVP.fov then
			continue
		end
		if PVP.silentMode then
			if dist >= bestDist then
				continue
			end
			bestDist = dist
		elseif d2sq >= bestDsq then
			continue
		else
			bestDsq = d2sq
		end
		local aimPos = baseAnchor
		local predictedPos
		if PVP.prediction and bulletSpeed > 0 then
			local rootPart = c:FindFirstChild("HumanoidRootPart")
			if rootPart then
				local now = (workspace.GetServerTimeNow and workspace:GetServerTimeNow()) or tick()
				local hist = PVP._velHistory[p]
				local curPos = rootPart.Position
				if not hist or type(hist) ~= "table" then
					hist = { samples = {}, vel = v3new(0, 0, 0) }
					PVP._velHistory[p] = hist
				end
				local samples = hist.samples
				samples[#samples + 1] = { p = curPos, t = now }
				while #samples > 5 do
					table.remove(samples, 1)
				end
				local modelVel = hist.vel
				if #samples >= 2 then
					local firstS, lastS = samples[1], samples[#samples]
					local dt = lastS.t - firstS.t
					if dt > 0 then
						local inst = (lastS.p - firstS.p) / dt
						if inst.Magnitude <= 240 then
							modelVel = modelVel:Lerp(inst, 0.5)
						end
					end
				end
				if modelVel.Magnitude < 0.1 then
					modelVel = v3new(0, 0, 0)
				end
				hist.vel = modelVel
				if modelVel.Magnitude > 0.1 then
					predictedPos = baseAnchor + modelVel * 0.2
					aimPos = predictedPos
				end
			end
		end
		best = { player = p, aimPos = aimPos, part = pt, dist = dist, bulletSpeed = bulletSpeed,
			predictedPos = predictedPos, probeHit = _probeTargetHit(c, originPos, aimPos)
		}
	end
	for player, _ in PVP._velHistory do
		if not player or not player.Parent then
			PVP._velHistory[player] = nil
		end
	end
	return best
end
local function _aimLoop()
	while PVP.aimEnabled do
		if not _isHoldingGun() then
			PVP.hideIndicator()
			task.wait()
			continue
		end
		if PVP.silentMode and not PVP.silentHook then
			PVP.setupSilentHook()
		end
		local okFind, target = pcall(_findBestTarget)
		if not okFind then
			target = nil
		end
		if target and target.player and target.player.Character then
			PVP.silentTarget = target
			PVP.updateIndicator(target.aimPos, true)
			if not PVP.silentMode then
				local cam = workspace.CurrentCamera
				if cam then
					local desired = cfNew(cam.CFrame.Position, target.aimPos)
					local soft = PVP.smoothness or 50
					local alpha = 1 - (soft / 100) * 0.9
					if alpha >= 1 then
						cam.CFrame = desired
					else
						cam.CFrame = cam.CFrame:Lerp(desired, alpha)
					end
				end
			end
		else
			PVP.silentTarget = nil
			PVP.updateIndicator(nil, false)
		end
		task.wait()
	end
end
function PVP.toggle(state)
	PVP.aimEnabled = state
	if state then
		if not PVP.aimConn then
			PVP.aimConn = task.spawn(_aimLoop)
		end
		if PVP.silentMode then
			PVP.setupSilentHook()
		else
			PVP.removeSilentHook()
		end
	else
		if PVP.aimConn then
			task.cancel(PVP.aimConn)
			PVP.aimConn = nil
		end
		PVP.removeSilentHook()
		PVP.silentTarget = nil
		PVP.hideIndicator()
	end
end
L.onCharacterAdded(function()
	PVP.silentTarget = nil
	PVP._velHistory = {}
	PVP.hideIndicator()
	if PVP.aimEnabled and PVP.silentMode then
		PVP.removeSilentHook()
		PVP.setupSilentHook()
	end
end)
function PVP.setAimPart(v)
	if v == "\u{8EAB}\u{4F53}" then
		PVP.aimPart = "Torso"
	elseif v == "\u{667A}\u{80FD}\u{5207}\u{6362}" then
		PVP.aimPart = "Smart"
	else
		PVP.aimPart = "Head"
	end
end
function PVP.toggleFOV(state)
	PVP.showFov = state
	PVP.setupFovCircle()
end
function PVP.setFOV(v)
	PVP.fov = v
end
function PVP.fovAnchor()
	local cam = workspace.CurrentCamera
	if PVP.device ~= "Mobile" and PVP.silentMode then
		local m = UserInputService:GetMouseLocation()
		return v2new(m.X, m.Y)
	end
	local vs = cam and cam.ViewportSize or v2new(0, 0)
	return v2new(vs.X / 2, vs.Y / 2)
end
function PVP.setupFovCircle()
	if not PVP.showFov then
		PVP.teardownFovCircle()
		return
	end
	if PVP.fovConn then
		return
	end
	PVP.fovConn = L.track(RunService.Heartbeat:Connect(function()
		PVP.updateFovCircle()
	end))
end
function PVP.teardownFovCircle()
	if PVP.fovConn then
		PVP.fovConn:Disconnect()
		PVP.fovConn = nil
	end
	if PVP.fovCircle then
		PVP.fovCircle:Remove()
		PVP.fovCircle = nil
	end
end
function PVP.updateFovCircle()
	local cam = workspace.CurrentCamera
	if not cam or type(Drawing) ~= "table" then
		return
	end
	if not PVP.fovCircle then
		local c = Drawing.new("Circle")
		c.Thickness = 1.5
		c.NumSides = 64
		c.Filled = false
		c.Color = c3rgb(255, 255, 255)
		c.Visible = true
		PVP.fovCircle = c
	end
	local a = PVP.fovAnchor()
	PVP.fovCircle.Position = a
	PVP.fovCircle.Radius = PVP.fov
end
table.insert(L._unloadHandlers, function()
	PVP.teardownFovCircle()
end)
function PVP.toggleTeamCheck(state)
	PVP.teamCheck = state
end
function PVP.togglePrediction(state)
	PVP.prediction = state
end
function PVP.toggleWallCheck(state)
	PVP.wallCheck = state
end
function PVP.toggleMelee(state)
	PVP.meleeEnabled = state
	if state then
		if not PVP.meleeConn then
			PVP.meleeConn = L.track(RunService.Heartbeat:Connect(function()
				if not PVP.meleeEnabled then
					return
				end
				local char = LocalPlayer.Character
				if not char then
					return
				end
				local root = char:FindFirstChild("HumanoidRootPart")
				if not root then
					return
				end
				local weapon = char:FindFirstChildOfClass("Tool")
				if not weapon then
					return
				end
				local remote = weapon:FindFirstChild("RemoteEvent")
				if not remote then
					return
				end
				for _, pl in Players:GetPlayers() do
					if pl == LocalPlayer or L.isMarked and L.isMarked(pl) then
						continue
					end
					if PVP.teamCheck then
						local mt = L.getPlayerTeam(LocalPlayer)
						local pt = L.getPlayerTeam(pl)
						if mt and pt and mt == pt then
							continue
						end
					end
					local c = pl.Character
					if not c then
						continue
					end
					local hu = c:FindFirstChildOfClass("Humanoid")
					if not hu or hu.Health <= 0 or hu.Health > 1000 then
						continue
					end
					local hrp = c:FindFirstChild("HumanoidRootPart")
					if not hrp then
						continue
					end
					local mdx, mdy, mdz = hrp.Position.X - root.Position.X, hrp.Position.Y - root.Position.Y, hrp.Position.Z - root.Position.Z
					if mdx * mdx + mdy * mdy + mdz * mdz > 2025 then
						continue
					end
					local head = c:FindFirstChild("Head")
					if head then
						pcall(function()
							remote:FireServer("PrepareSwing")
							remote:FireServer("Swing", "Side")
							remote:FireServer("HitPlayer", hu, head.Position)
						end)
					end
				end
			end))
		end
	elseif PVP.meleeConn then
		PVP.meleeConn:Disconnect()
		PVP.meleeConn = nil
	end
end
L.tpDelay = 0
L.tpSenderRate = 2147483647
function L.applyPhysicsSender()
	local fn = setfflag or set_fflag or setfastflag
	if type(fn) ~= "function" and type(getgenv) == "function" then
		local ok, g = pcall(getgenv)
		if ok and type(g) == "table" then
			fn = g.setfflag
		end
	end
	if type(fn) ~= "function" then
		return
	end
	pcall(fn, "DFIntS2PhysicsSenderRate", tostring(L.tpSenderRate))
	pcall(fn, "S2PhysicsSenderRate", tostring(L.tpSenderRate))
end
function L.setTpDelay(num)
	if type(num) ~= "number" or num <= 0 then
		L.tpDelay = 0
		L.tpSenderRate = 2147483647
	else
		L.tpDelay = num
		L.tpSenderRate = mathMin(mathFloor(num), 2147483647)
	end
	L.applyPhysicsSender()
end
L.applyPhysicsSender()
function PVP.toggleTeleport(state)
	PVP.tpEnabled = state
	if state then
		if PVP.tpThread then
			return
		end
		PVP.tpBackDistance = 4
		PVP.tpUpOffset = 6
		PVP.tpThread = task.spawn(function()
			while PVP.tpEnabled do
				local char = Players.LocalPlayer.Character
				if char then
					local root = char:FindFirstChild("HumanoidRootPart")
					if root then
						if PVP.tpTarget then
							local valid = false
							local targetChar = PVP.tpTarget.Character
							if targetChar and targetChar:FindFirstChild("HumanoidRootPart") then
								local hu = targetChar:FindFirstChildOfClass("Humanoid")
								if hu and hu.Health > 0 then
									local mt = L.getPlayerTeam(Players.LocalPlayer)
									local pt = L.getPlayerTeam(PVP.tpTarget)
									if not mt or not pt or mt ~= pt then
										valid = true
									end
								end
							end
							if not valid then
								if PVP.tpHighlight then
									PVP.tpHighlight:Destroy()
									PVP.tpHighlight = nil
								end
								PVP.tpTarget = nil
							end
						end
						if not PVP.tpTarget then
							local bestTarget
							local bestDist = mathHuge
							local myTeam = L.getPlayerTeam(Players.LocalPlayer)
							for _, pl in Players:GetPlayers() do
								if pl == Players.LocalPlayer then
									continue
								end
								local c = pl.Character
								if not c then
									continue
								end
								local hu = c:FindFirstChildOfClass("Humanoid")
								if not hu or hu.Health <= 0 then
									continue
								end
								local hrp = c:FindFirstChild("HumanoidRootPart")
								if not hrp then
									continue
								end
								local pt = L.getPlayerTeam(pl)
								if myTeam and pt and myTeam == pt then
									continue
								end
								local bdx, bdy, bdz = hrp.Position.X - root.Position.X, hrp.Position.Y - root.Position.Y, hrp.Position.Z - root.Position.Z
								local distSq = bdx * bdx + bdy * bdy + bdz * bdz
								if distSq < bestDist then
									bestDist = distSq
									bestTarget = pl
								end
							end
							if bestTarget then
								PVP.tpTarget = bestTarget
								if PVP.tpHighlight then
									PVP.tpHighlight:Destroy()
								end
								local hl = New("Highlight", { FillColor = c3rgb(0, 255, 0), OutlineColor = c3rgb(0, 255, 0), FillTransparency = 0.3,
									OutlineTransparency = 0.3, Adornee = bestTarget.Character
								}, bestTarget.Character)
								PVP.tpHighlight = hl
							end
						end
						if PVP.tpTarget and PVP.tpTarget.Character then
							local targetHRP = PVP.tpTarget.Character:FindFirstChild("HumanoidRootPart")
							if targetHRP then
								local lookVec = targetHRP.CFrame.LookVector
								local behindPos = targetHRP.Position
									- lookVec * PVP.tpBackDistance
									+ v3new(0, PVP.tpUpOffset, 0)
								local facePos = v3new(targetHRP.Position.X, behindPos.Y, targetHRP.Position.Z)
								if (facePos - behindPos).Magnitude > 0.001 then
									root.CFrame = cfNew(behindPos, facePos)
								else
									root.CFrame = cfNew(behindPos) * (root.CFrame - root.CFrame.Position)
								end
							end
						end
					end
				end
				task.wait(0.000000001)
			end
		end)
	else
		PVP.tpEnabled = false
		if PVP.tpThread then
			task.cancel(PVP.tpThread)
			PVP.tpThread = nil
		end
		if PVP.tpHighlight then
			PVP.tpHighlight:Destroy()
			PVP.tpHighlight = nil
		end
		PVP.tpTarget = nil
	end
end
PVP.forceEquipEnabled = false
PVP.forceEquipConn = nil
function PVP.toggleForceEquip(state)
	PVP.forceEquipEnabled = state
	if state then
		if not PVP.forceEquipConn then
			PVP.forceEquipConn = L.track(RunService.Heartbeat:Connect(function()
				if not PVP.forceEquipEnabled then
					return
				end
				local char = Players.LocalPlayer.Character
				if not char then
					return
				end
				local backpack = Players.LocalPlayer:FindFirstChild("Backpack")
				if not backpack then
					return
				end
				local hasMelee = false
				for _, tool in char:GetChildren() do
					if tool:IsA("Tool") and tool:GetAttribute("Melee") then
						hasMelee = true
						break
					end
				end
				if not hasMelee then
					for _, tool in backpack:GetChildren() do
						if tool:IsA("Tool") and tool:GetAttribute("Melee") then
							tool.Parent = char
							break
						end
					end
				end
			end))
		end
	elseif PVP.forceEquipConn then
		PVP.forceEquipConn:Disconnect()
		PVP.forceEquipConn = nil
	end
end
L.onCharacterAdded(function()
	if PVP.tpHighlight then
		PVP.tpHighlight:Destroy()
		PVP.tpHighlight = nil
	end
	PVP.tpTarget = nil
	PVP.hideIndicator()
	if PVP.aimEnabled then
		PVP.toggle(false)
		task.wait(0.5)
		PVP.toggle(true)
	end
	if PVP.meleeEnabled then
		PVP.toggleMelee(false)
		task.wait(0.5)
		PVP.toggleMelee(true)
	end
	if PVP.tpEnabled then
		PVP.toggleTeleport(false)
		task.wait(0.5)
		PVP.toggleTeleport(true)
	end
end)
L.disguise = {}
L.disguise.lastVictimName = ""
L.disguise.active = false
function L.disguise.getUserIdByUsername(username)
	local success, result = pcall(function()
		return game:HttpGet("https://users.roblox.com/v1/users/search?keyword=" .. HttpService:UrlEncode(username), true)
	end)
	if not success then
		return nil, nil, nil
	end
	local data = HttpService:JSONDecode(result)
	if data and data.data and #data.data > 0 then
		return data.data[1].id, data.data[1].name, data.data[1].displayName
	end
	return nil, nil, nil
end
function L.disguise.applyCharacterAppearance(character, userId)
	local appearance = Players:GetCharacterAppearanceAsync(userId)
	for _, v in character:GetChildren() do
		local vVal = v:IsA("Accessory") or v:IsA("Shirt")
		local sc3S1ValRef = vVal or v:IsA("Pants")
		if sc3S1ValRef or v:IsA("BodyColors") then
			v:Destroy()
		end
	end
	for _, v in appearance:GetChildren() do
		local vValVal = v:IsA("Shirt") or v:IsA("Pants")
		if vValVal or v:IsA("BodyColors") then
			v:Clone().Parent = character
		elseif v:IsA("Accessory") then
			character.Humanoid:AddAccessory(v:Clone())
		end
	end
	if appearance:FindFirstChild("face") then
		local head = character:FindFirstChild("Head")
		if head then
			if head:FindFirstChild("face") then
				head.face:Destroy()
			end
			appearance.face:Clone().Parent = head
		end
	end
	local parent = character.Parent
	character.Parent = nil
	character.Parent = parent
end
function L.disguise.applyAppearanceOnly(victimName)
	if victimName == "" then
		Library:Notify({ Title = TranslateText("\u{9519}\u{8BEF}"),
			Description = TranslateText("\u{8BF7}\u{8F93}\u{5165}\u{76EE}\u{6807}\u{73A9}\u{5BB6}\u{540D}\u{5B57}"),
			Time = 3
		})
		return false
	end
	return (pcall(function()
		local localPlayer = LocalPlayer
		local userId, _userName, displayName = L.disguise.getUserIdByUsername(victimName)
		if not userId then
			Library:Notify({ Title = TranslateText("\u{9519}\u{8BEF}"),
				Description = TranslateText("\u{627E}\u{4E0D}\u{5230}\u{8BE5}\u{73A9}\u{5BB6}"), Time = 3
			})
			return
		end
		if not localPlayer.Character then
			localPlayer.CharacterAdded:Wait()
		end
		repeat
			task.wait()
		until localPlayer.Character and localPlayer.Character:FindFirstChild("Humanoid")
		local char = localPlayer.Character
		L.disguise.applyCharacterAppearance(char, userId)
		task.wait(0.1)
		pcall(function()
			local humanoid = char:FindFirstChildOfClass("Humanoid")
			if humanoid then
				workspace.CurrentCamera.CameraSubject = humanoid
				workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
			end
		end)
		Library:Notify({ Title = TranslateText("\u{6210}\u{529F}"),
			Description = strFormat(InterfaceLanguage == "English" and "Replaced with %s's appearance"
				or "\u{5DF2}\u{66FF}\u{6362}\u{4E3A} %s \u{5916}\u{89C2}", displayName),
			 Time = 3
		})
	end))
end
function L.disguise.changeNameOnly(newName)
	if newName == "" then
		Library:Notify({ Title = TranslateText("\u{9519}\u{8BEF}"),
			Description = TranslateText("\u{8BF7}\u{8F93}\u{5165}\u{65B0}\u{540D}\u{5B57}"), Time = 3
		})
		return false
	end
	return (pcall(function()
		local localPlayer = LocalPlayer
		local userId, userName, displayName = L.disguise.getUserIdByUsername(newName)
		if not userId then
			Library:Notify({ Title = TranslateText("\u{9519}\u{8BEF}"),
				Description = TranslateText("\u{8BE5}\u{7528}\u{6237}\u{540D}\u{4E0D}\u{5B58}\u{5728}"), Time = 3
			})
			return
		end
		if not localPlayer.Character then
			localPlayer.CharacterAdded:Wait()
		end
		repeat
			task.wait()
		until localPlayer.Character and localPlayer.Character:FindFirstChild("Humanoid")
		local char = localPlayer.Character
		local humanoid = char:FindFirstChildOfClass("Humanoid")
		pcall(function()
			localPlayer.Name = userName
			localPlayer.UserId = userId
			localPlayer.CharacterAppearanceId = userId
			localPlayer.DisplayName = displayName
			char.Name = userName
			if humanoid then
				humanoid.DisplayName = displayName
			end
		end)
		Library:Notify({ Title = TranslateText("\u{6210}\u{529F}"),
			Description = strFormat(InterfaceLanguage == "English" and "Name changed to: %s"
				or "\u{540D}\u{5B57}\u{5DF2}\u{6539}\u{4E3A}: %s", displayName),
			 Time = 3
		})
	end))
end
do
	local function getAnimator()
		local char = LocalPlayer.Character
		if not char then
			return nil, nil
		end
		local hum = char:FindFirstChildOfClass("Humanoid")
		if not hum then
			return nil, nil
		end
		local animator = hum:FindFirstChildOfClass("Animator")
		if not animator then
			animator = Instance.new("Animator")
			animator.Parent = hum
		end
		return hum, animator
	end
	local function stopAllTracks()
		local localPlayerVal = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
		local hum = localPlayerVal
		if localPlayerVal then
			for _, track in hum:GetPlayingAnimationTracks() do
				pcall(function()
					track:Stop()
				end)
			end
		end
	end
	local function restoreSpeed()
		local localPlayerValVal = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
		local hum = localPlayerValVal
		if localPlayerValVal then
			hum.WalkSpeed = 16
		end
	end
	function L.resetAnims()
		stopAllTracks()
		restoreSpeed()
	end
	local function loadAnimation(animator, id)
		local anim = New("Animation", { AnimationId = id })
		local track = animator:LoadAnimation(anim)
		track.Priority = Enum.AnimationPriority.Action4
		return track
	end
	L.ANIM_KEYS = { "horseDance", "barry", "blyucher", "eatBroadcast", "playDead", "headlessSoldier", "crossUse",
		"fracture", "napoleon", "anim13725477218", "animEaten", "animBoatPull", "animCustomDual1",
		"animCustomDual2", "animLoop87443816703028", "animLoop15827239870", "animCustomDual3",
		"animPlayOnce14860627011", "anim107068529359282", "anim127516132968916", "anim27432686",
		"animCustomDual4"
	}
	function L.AnimStopOthers(keepKey)
		if L._animStopping then
			return
		end
		L._animStopping = true
		for _, key in L.ANIM_KEYS do
			local state = L[key]
			if key ~= keepKey and state and state.active then
				local stopFn = L["stop" .. key:sub(1, 1):upper() .. key:sub(2)]
				if stopFn then
					pcall(stopFn)
				end
			end
		end
		L._animStopping = false
	end
	AnimsRightGroup:AddCheckbox("DanceHorseToggle", { Text = "\u{9A91}\u{9A6C}\u{821E}", Default = false,
		["Callback"] = function(v)
			if v then
				L.startHorseDance()
			else
				L.stopHorseDance()
			end
		end
	})
	L.horseDance = { active = false, track = nil, thread = nil }
	function L.startHorseDance()
		if L.horseDance.active then
			return
		end
		L.AnimStopOthers("horseDance")
		L.horseDance.active = true
		L.resetAnims()
		local _, animator = getAnimator()
		if not animator then
			L.horseDance.active = false
			return
		end
		local anim = New("Animation", { AnimationId = "rbxassetid://182435998" })
		local track = animator:LoadAnimation(anim)
		track.Priority = Enum.AnimationPriority.Action4
		track.Looped = true
		track:Play()
		L.horseDance.track = track
	end
	function L.stopHorseDance()
		if not L.horseDance.active then
			return
		end
		L.horseDance.active = false
		if L.horseDance.track then
			pcall(function()
				L.horseDance.track:Stop()
			end)
		end
		L.resetAnims()
	end
	L.barry = { active = false, trackList = {}, thread = nil }
	local function barrySeq(animator)
		local tracks = { loadAnimation(animator, "rbxassetid://14284371664"),
			loadAnimation(animator, "rbxassetid://14284387207"),
			loadAnimation(animator, "rbxassetid://14284382730"),
			loadAnimation(animator, "rbxassetid://14304936421")
		}
		L.barry.trackList = tracks
		local function waitStopped(track, timeout)
			local done = false
			local conn = track.Stopped:Once(function()
				done = true
			end)
			local t0 = tick_()
			while not done and track.IsPlaying and tick_() - t0 < timeout do
				task.wait(0.05)
			end
			pcall(function()
				conn:Disconnect()
			end)
		end
		while L.barry.active do
			tracks[1]:Play()
			waitStopped(tracks[1], 10)
			if not L.barry.active then
				break
			end
			tracks[2]:Play()
			task.wait(1)
			if tracks[2].IsPlaying then
				tracks[2]:Stop()
			end
			if not L.barry.active then
				break
			end
			tracks[3]:Play()
			waitStopped(tracks[3], 10)
			if not L.barry.active then
				break
			end
			tracks[2]:Play()
			task.wait(0.3)
			if tracks[2].IsPlaying then
				tracks[2]:Stop()
			end
			if not L.barry.active then
				break
			end
			tracks[4]:Play()
			waitStopped(tracks[4], 10)
		end
		for _, t in tracks do
			pcall(function()
				t:Stop()
			end)
		end
		L.barry.trackList = {}
	end
	function L.startBarry()
		if L.barry.active then
			return
		end
		L.AnimStopOthers("barry")
		L.barry.active = true
		L.resetAnims()
		local _, animator = getAnimator()
		if not animator then
			L.barry.active = false
			return
		end
		L.barry.thread = task.spawn(barrySeq, animator)
	end
	function L.stopBarry()
		if not L.barry.active then
			return
		end
		L.barry.active = false
		if L.barry.thread then
			task.cancel(L.barry.thread)
		end
		for _, t in L.barry.trackList do
			pcall(function()
				t:Stop()
			end)
		end
		L.barry.trackList = {}
		L.resetAnims()
	end
	L.onCharacterAdded(function()
		if L.horseDance and L.horseDance.active then
			L.stopHorseDance()
		end
		if L.blyucher and L.blyucher.active then
			L.stopBlyucher()
		end
		if L.barry and L.barry.active then
			L.stopBarry()
		end
	end)
	L.blyucher = { active = false, thread = nil, tracks = {} }
	function L.startBlyucher()
		if L.blyucher.active then
			return
		end
		L.AnimStopOthers("blyucher")
		L.blyucher.active = true
		L.resetAnims()
		local _, animator = getAnimator()
		if not animator then
			L.blyucher.active = false
			return
		end
		local function loadAnim(id)
			local anim = New("Animation", { AnimationId = id })
			local track = animator:LoadAnimation(anim)
			track.Priority = Enum.AnimationPriority.Action4
			return track
		end
		local track1 = loadAnim("rbxassetid://15603033178")
		local track2 = loadAnim("rbxassetid://16168689655")
		local track3 = loadAnim("rbxassetid://15680560478")
		local track4 = loadAnim("rbxassetid://15688743558")
		local track5 = loadAnim("rbxassetid://15637342030")
		L.blyucher.tracks = { track1, track2, track3, track4, track5 }
		L.blyucher.thread = task.spawn(function()
			if not L.blyucher.active then
				return
			end
			track1:Play()
			track1.Stopped:Wait()
			if not L.blyucher.active then
				return
			end
			track2:Play()
			track2.Stopped:Wait()
			if not L.blyucher.active then
				return
			end
			track3:Play()
			task.wait(3)
			if track3.IsPlaying then
				track3:Stop()
			end
			if not L.blyucher.active then
				return
			end
			track4:Play()
			track4.Stopped:Wait()
			if not L.blyucher.active then
				return
			end
			track3:Play()
			task.wait(3)
			if track3.IsPlaying then
				track3:Stop()
			end
			if not L.blyucher.active then
				return
			end
			track5:Play()
			track5.Stopped:Wait()
			if L.blyucher.active then
				L.blyucher.active = false
				pcall(function()
					if type(L.updateBlyucherButton) == "function" then
						L.updateBlyucherButton(false)
					end
				end)
				L.resetAnims()
			end
		end)
	end
	function L.stopBlyucher()
		if not L.blyucher.active then
			return
		end
		L.blyucher.active = false
		if L.blyucher.thread then
			task.cancel(L.blyucher.thread)
			L.blyucher.thread = nil
		end
		for _, track in L.blyucher.tracks do
			pcall(function()
				track:Stop()
			end)
		end
		L.blyucher.tracks = {}
		L.resetAnims()
	end
	L.onCharacterAdded(function()
		if L.blyucher and L.blyucher.active then
			L.stopBlyucher()
		end
	end)
	AnimsRightGroup:AddCheckbox("DanceBlyucherToggle", { Text = "\u{5E03}\u{5415}\u{6B47}\u{5C14}", Default = false,
		["Callback"] = function(v)
			if v then
				L.startBlyucher()
				function L.updateBlyucherButton(state)
					local toggle = Toggles.DanceBlyucherToggle
					if toggle and toggle.SetValue then
						toggle:SetValue(state)
					end
				end
			else
				L.stopBlyucher()
				L.updateBlyucherButton = nil
			end
		end
	})
	AnimsRightGroup:AddCheckbox("DanceBarryToggle", { Text = "Barry", Default = false,
		["Callback"] = function(v)
			if v then
				L.startBarry()
			else
				L.stopBarry()
			end
		end
	})
	L.eatBroadcast = { active = false, track = nil }
	function L.startEatBroadcast()
		if L.eatBroadcast.active then
			return
		end
		L.AnimStopOthers("eatBroadcast")
		L.eatBroadcast.active = true
		L.resetAnims()
		local _, animator = getAnimator()
		if not animator then
			L.eatBroadcast.active = false
			return
		end
		local anim = New("Animation", { AnimationId = "rbxassetid://18339432914" })
		local track = animator:LoadAnimation(anim)
		track.Priority = Enum.AnimationPriority.Action4
		track:Play()
		L.eatBroadcast.track = track
	end
	function L.stopEatBroadcast()
		if not L.eatBroadcast.active then
			return
		end
		L.eatBroadcast.active = false
		if L.eatBroadcast.track then
			pcall(function()
				L.eatBroadcast.track:Stop()
			end)
			L.eatBroadcast.track = nil
		end
		L.resetAnims()
	end
	L.onCharacterAdded(function()
		if L.eatBroadcast and L.eatBroadcast.active then
			L.stopEatBroadcast()
		end
	end)
	AnimsRightGroup:AddCheckbox("DanceEatToggle", { Text = "\u{5403}\u{4E1C}\u{897F}", Default = false,
		["Callback"] = function(v)
			if v then
				L.startEatBroadcast()
			else
				L.stopEatBroadcast()
			end
		end
	})
	L.playDead = { active = false, track = nil, thread = nil }
	function L.startPlayDead()
		if L.playDead.active then
			return
		end
		L.AnimStopOthers("playDead")
		L.playDead.active = true
		L.resetAnims()
		local _, animator = getAnimator()
		if not animator then
			L.playDead.active = false
			return
		end
		local anim = New("Animation", { AnimationId = "rbxassetid://89945348540089" })
		local track = animator:LoadAnimation(anim)
		track.Priority = Enum.AnimationPriority.Action4
		L.playDead.track = track
		L.playDead.thread = task.spawn(function()
			while L.playDead.active do
				track:Play()
				task.wait(1)
				if track.IsPlaying then
					track:Stop()
				end
			end
		end)
	end
	function L.stopPlayDead()
		if not L.playDead.active then
			return
		end
		L.playDead.active = false
		if L.playDead.thread then
			task.cancel(L.playDead.thread)
			L.playDead.thread = nil
		end
		if L.playDead.track then
			pcall(function()
				L.playDead.track:Stop()
			end)
			L.playDead.track = nil
		end
		L.resetAnims()
	end
	L.onCharacterAdded(function()
		if L.playDead and L.playDead.active then
			L.stopPlayDead()
		end
	end)
	AnimsRightGroup:AddCheckbox("DancePlayDeadToggle", { Text = "\u{7761}\u{7740}\u{4E86}", Default = false,
		["Callback"] = function(v)
			if v then
				L.startPlayDead()
			else
				L.stopPlayDead()
			end
		end
	})
	L.headlessSoldier = { active = false, idleTrack = nil, walkTrack = nil, conn = nil }
	function L.startHeadlessSoldier()
		if L.headlessSoldier.active then
			return
		end
		local char = LocalPlayer.Character
		if not char then
			return
		end
		local hum = char:FindFirstChildOfClass("Humanoid")
		if not hum then
			return
		end
		local animator = hum:FindFirstChildOfClass("Animator")
		if not animator then
			animator = Instance.new("Animator")
			animator.Parent = hum
		end
		for _, track in hum:GetPlayingAnimationTracks() do
			pcall(function()
				track:Stop()
			end)
		end
		local idleAnim = New("Animation", { AnimationId = "rbxassetid://107080941320600" })
		local walkAnim = New("Animation", { AnimationId = "rbxassetid://74764025513892" })
		local idleTrack = animator:LoadAnimation(idleAnim)
		local walkTrack = animator:LoadAnimation(walkAnim)
		idleTrack.Priority = Enum.AnimationPriority.Action3
		walkTrack.Priority = Enum.AnimationPriority.Action3
		L.headlessSoldier.idleTrack = idleTrack
		L.headlessSoldier.walkTrack = walkTrack
		L.headlessSoldier.active = true
		local function update()
			if not L.headlessSoldier.active then
				return
			end
			if hum.MoveDirection.Magnitude > 0 then
				if walkTrack and not walkTrack.IsPlaying then
					if idleTrack and idleTrack.IsPlaying then
						idleTrack:Stop()
					end
					walkTrack:Play()
				end
			elseif idleTrack and not idleTrack.IsPlaying then
				if walkTrack and walkTrack.IsPlaying then
					walkTrack:Stop()
				end
				idleTrack:Play()
			end
		end
		update()
		L.headlessSoldier.conn = L.track(hum:GetPropertyChangedSignal("MoveDirection"):Connect(update))
	end
	function L.stopHeadlessSoldier()
		if not L.headlessSoldier.active then
			return
		end
		L.headlessSoldier.active = false
		if L.headlessSoldier.conn then
			L.headlessSoldier.conn:Disconnect()
			L.headlessSoldier.conn = nil
		end
		if L.headlessSoldier.idleTrack then
			pcall(function()
				L.headlessSoldier.idleTrack:Stop()
			end)
			L.headlessSoldier.idleTrack = nil
		end
		if L.headlessSoldier.walkTrack then
			pcall(function()
				L.headlessSoldier.walkTrack:Stop()
			end)
			L.headlessSoldier.walkTrack = nil
		end
		local char = LocalPlayer.Character
		if char then
			local hum = char:FindFirstChildOfClass("Humanoid")
			if hum then
				for _, track in hum:GetPlayingAnimationTracks() do
					pcall(function()
						track:Stop()
					end)
				end
			end
		end
	end
	L.onCharacterAdded(function()
		if L.headlessSoldier and L.headlessSoldier.active then
			L.stopHeadlessSoldier()
			local toggle = Toggles.HeadlessSoldierToggle
			if toggle and toggle.SetValue then
				toggle:SetValue(false)
			end
		end
	end)
	AnimsRightGroup:AddCheckbox("HeadlessSoldierToggle", { Text = "\u{65E0}\u{5934}\u{58EB}\u{5175}", Default = false,
		["Callback"] = function(v)
			if v then
				L.startHeadlessSoldier()
			else
				L.stopHeadlessSoldier()
			end
		end
	})
	L.crossUse = { active = false, track = nil }
	function L.startCrossUse()
		if L.crossUse.active then
			return
		end
		L.AnimStopOthers("crossUse")
		L.crossUse.active = true
		L.resetAnims()
		local _, animator = getAnimator()
		if not animator then
			L.crossUse.active = false
			return
		end
		local anim = New("Animation", { AnimationId = "rbxassetid://15210536563" })
		local track = animator:LoadAnimation(anim)
		track.Priority = Enum.AnimationPriority.Action4
		track.Looped = true
		L.crossUse.track = track
		track:Play()
	end
	function L.stopCrossUse()
		if not L.crossUse.active then
			return
		end
		L.crossUse.active = false
		if L.crossUse.track then
			pcall(function()
				L.crossUse.track:Stop()
			end)
			L.crossUse.track = nil
		end
		L.resetAnims()
	end
	L.onCharacterAdded(function()
		if L.crossUse and L.crossUse.active then
			L.stopCrossUse()
			local toggle = Toggles.CrossUseToggle
			if toggle and toggle.SetValue then
				toggle:SetValue(false)
			end
		end
	end)
	AnimsRightGroup:AddCheckbox("CrossUseToggle", { Text = "\u{5341}\u{5B57}\u{67B6}", Default = false,
		["Callback"] = function(v)
			if v then
				L.startCrossUse()
			else
				L.stopCrossUse()
			end
		end
	})
	L.fracture = { active = false, track1 = nil, track2 = nil }
	function L.startFracture()
		if L.fracture.active then
			return
		end
		L.AnimStopOthers("fracture")
		L.fracture.active = true
		L.resetAnims()
		local _, animator = getAnimator()
		if not animator then
			L.fracture.active = false
			return
		end
		local anim1 = New("Animation", { AnimationId = "rbxassetid://12333490324" })
		local track1 = animator:LoadAnimation(anim1)
		track1.Priority = Enum.AnimationPriority.Action4
		local anim2 = New("Animation", { AnimationId = "rbxassetid://12333489072" })
		local track2 = animator:LoadAnimation(anim2)
		track2.Priority = Enum.AnimationPriority.Action4
		track2.Looped = true
		L.fracture.track1 = track1
		L.fracture.track2 = track2
		track1:Play()
		L.track(track1.Stopped:Connect(function()
			if L.fracture.active then
				track2:Play()
			end
		end))
	end
	function L.stopFracture()
		if not L.fracture.active then
			return
		end
		L.fracture.active = false
		if L.fracture.track1 then
			pcall(function()
				L.fracture.track1:Stop()
			end)
			L.fracture.track1 = nil
		end
		if L.fracture.track2 then
			pcall(function()
				L.fracture.track2:Stop()
			end)
			L.fracture.track2 = nil
		end
		L.resetAnims()
	end
	L.onCharacterAdded(function()
		if L.fracture and L.fracture.active then
			L.stopFracture()
			local toggle = Toggles.FractureToggle
			if toggle and toggle.SetValue then
				toggle:SetValue(false)
			end
		end
	end)
	AnimsRightGroup:AddCheckbox("FractureToggle", { Text = "\u{9AA8}\u{6298}", Default = false,
		["Callback"] = function(v)
			if v then
				L.startFracture()
			else
				L.stopFracture()
			end
		end
	})
	L.napoleon = { active = false, idleTrack = nil, walkTrack = nil, conn = nil }
	function L.startNapoleon()
		if L.napoleon.active then
			return
		end
		local char = LocalPlayer.Character
		if not char then
			return
		end
		local hum = char:FindFirstChildOfClass("Humanoid")
		if not hum then
			return
		end
		local animator = hum:FindFirstChildOfClass("Animator")
		if not animator then
			animator = Instance.new("Animator")
			animator.Parent = hum
		end
		for _, track in hum:GetPlayingAnimationTracks() do
			pcall(function()
				track:Stop()
			end)
		end
		local idleAnim = New("Animation", { AnimationId = "rbxassetid://103557875332543" })
		local idleTrack = animator:LoadAnimation(idleAnim)
		idleTrack.Priority = Enum.AnimationPriority.Action4
		L.napoleon.idleTrack = idleTrack
		L.napoleon.walkTrack = nil
		L.napoleon.active = true
		local function update()
			if not L.napoleon.active then
				return
			end
			if not idleTrack.IsPlaying then
				idleTrack:Play()
			end
		end
		update()
		L.napoleon.conn = L.track(hum:GetPropertyChangedSignal("MoveDirection"):Connect(update))
	end
	function L.stopNapoleon()
		if not L.napoleon.active then
			return
		end
		L.napoleon.active = false
		if L.napoleon.conn then
			L.napoleon.conn:Disconnect()
			L.napoleon.conn = nil
		end
		if L.napoleon.idleTrack then
			pcall(function()
				L.napoleon.idleTrack:Stop()
			end)
			L.napoleon.idleTrack = nil
		end
		if L.napoleon.walkTrack then
			pcall(function()
				L.napoleon.walkTrack:Stop()
			end)
			L.napoleon.walkTrack = nil
		end
		local char = LocalPlayer.Character
		if char then
			local hum = char:FindFirstChildOfClass("Humanoid")
			if hum then
				for _, track in hum:GetPlayingAnimationTracks() do
					pcall(function()
						track:Stop()
					end)
				end
			end
		end
	end
	L.onCharacterAdded(function()
		if L.napoleon and L.napoleon.active then
			L.stopNapoleon()
			local toggle = Toggles.NapoleonToggle
			if toggle and toggle.SetValue then
				toggle:SetValue(false)
			end
		end
	end)
	AnimsRightGroup:AddCheckbox("NapoleonToggle", { Text = "\u{4ED9}\u{4EBA}\u{80CC}\u{624B}", Default = false,
		["Callback"] = function(v)
			if v then
				L.startNapoleon()
			else
				L.stopNapoleon()
			end
		end
	})
	L.anim13725477218 = { active = false, track = nil }
	function L.startAnim13725477218()
		if L.anim13725477218.active then
			return
		end
		L.AnimStopOthers("anim13725477218")
		L.anim13725477218.active = true
		L.resetAnims()
		local _, animator = getAnimator()
		if not animator then
			L.anim13725477218.active = false
			return
		end
		local anim = New("Animation", { AnimationId = "rbxassetid://13725477218" })
		local track = animator:LoadAnimation(anim)
		track.Priority = Enum.AnimationPriority.Action4
		track.Looped = true
		track:Play()
		L.anim13725477218.track = track
	end
	function L.stopAnim13725477218()
		if not L.anim13725477218.active then
			return
		end
		L.anim13725477218.active = false
		if L.anim13725477218.track then
			pcall(function()
				L.anim13725477218.track:Stop()
			end)
			L.anim13725477218.track = nil
		end
		L.resetAnims()
	end
	L.onCharacterAdded(function()
		if L.anim13725477218 and L.anim13725477218.active then
			L.stopAnim13725477218()
			local toggle = Toggles.Anim13725477218Toggle
			if toggle and toggle.SetValue then
				toggle:SetValue(false)
			end
		end
	end)
	AnimsRightGroup:AddCheckbox("Anim13725477218Toggle", { Text = "\u{7A81}\u{8FDB}\u{8098}\u{51FB}", Default = false,
		["Callback"] = function(v)
			if v then
				L.startAnim13725477218()
			else
				L.stopAnim13725477218()
			end
		end
	})
	L.animEaten = { active = false, track = nil }
	function L.startAnimEaten()
		if L.animEaten.active then
			return
		end
		L.AnimStopOthers("animEaten")
		L.animEaten.active = true
		L.resetAnims()
		local _, animator = getAnimator()
		if not animator then
			L.animEaten.active = false
			return
		end
		local anim = New("Animation", { AnimationId = "rbxassetid://12333488486" })
		local track = animator:LoadAnimation(anim)
		track.Priority = Enum.AnimationPriority.Action4
		track.Looped = true
		track:Play()
		L.animEaten.track = track
	end
	function L.stopAnimEaten()
		if not L.animEaten.active then
			return
		end
		L.animEaten.active = false
		if L.animEaten.track then
			pcall(function()
				L.animEaten.track:Stop()
			end)
			L.animEaten.track = nil
		end
		L.resetAnims()
	end
	L.onCharacterAdded(function()
		if L.animEaten and L.animEaten.active then
			L.stopAnimEaten()
			local toggle = Toggles.AnimEatenToggle
			if toggle and toggle.SetValue then
				toggle:SetValue(false)
			end
		end
	end)
	AnimsRightGroup:AddCheckbox("AnimEatenToggle", { Text = "\u{88AB}\u{5C71}\u{4F2F}\u{4E50}\u{5543}", Default = false,
		["Callback"] = function(v)
			if v then
				L.startAnimEaten()
			else
				L.stopAnimEaten()
			end
		end
	})
	L.animBoatPull = { active = false, track = nil }
	function L.startAnimBoatPull()
		if L.animBoatPull.active then
			return
		end
		L.AnimStopOthers("animBoatPull")
		L.animBoatPull.active = true
		L.resetAnims()
		local _, animator = getAnimator()
		if not animator then
			L.animBoatPull.active = false
			return
		end
		local anim = New("Animation", { AnimationId = "rbxassetid://122021683613392" })
		local track = animator:LoadAnimation(anim)
		track.Priority = Enum.AnimationPriority.Action4
		track.Looped = true
		track:Play()
		L.animBoatPull.track = track
	end
	function L.stopAnimBoatPull()
		if not L.animBoatPull.active then
			return
		end
		L.animBoatPull.active = false
		if L.animBoatPull.track then
			pcall(function()
				L.animBoatPull.track:Stop()
			end)
			L.animBoatPull.track = nil
		end
		L.resetAnims()
	end
	L.onCharacterAdded(function()
		if L.animBoatPull and L.animBoatPull.active then
			L.stopAnimBoatPull()
			local toggle = Toggles.AnimBoatPullToggle
			if toggle and toggle.SetValue then
				toggle:SetValue(false)
			end
		end
	end)
	AnimsRightGroup:AddCheckbox("AnimBoatPullToggle", { Text = "\u{6252}\u{8239}", Default = false,
		["Callback"] = function(v)
			if v then
				L.startAnimBoatPull()
			else
				L.stopAnimBoatPull()
			end
		end
	})
	function L.startDual(state, idleId, walkId)
		if state.active then
			return
		end
		L.AnimStopOthers(state.key)
		local char = LocalPlayer.Character
		if not char then
			state.active = false
			return
		end
		local hum = char:FindFirstChildOfClass("Humanoid")
		if not hum then
			state.active = false
			return
		end
		local animator = hum:FindFirstChildOfClass("Animator")
		if not animator then
			animator = Instance.new("Animator")
			animator.Parent = hum
		end
		L.resetAnims()
		local idleAnim = New("Animation", { AnimationId = idleId })
		local walkAnim = New("Animation", { AnimationId = walkId })
		local idleTrack = animator:LoadAnimation(idleAnim)
		local walkTrack = animator:LoadAnimation(walkAnim)
		idleTrack.Priority = Enum.AnimationPriority.Action3
		walkTrack.Priority = Enum.AnimationPriority.Action3
		state.idleTrack = idleTrack
		state.walkTrack = walkTrack
		state.active = true
		local function update()
			if not state.active then
				return
			end
			if hum.MoveDirection.Magnitude > 0 then
				if not walkTrack.IsPlaying then
					if idleTrack.IsPlaying then
						idleTrack:Stop()
					end
					walkTrack:Play()
				end
			elseif not idleTrack.IsPlaying then
				if walkTrack.IsPlaying then
					walkTrack:Stop()
				end
				idleTrack:Play()
			end
		end
		update()
		state.conn = L.track(hum:GetPropertyChangedSignal("MoveDirection"):Connect(update))
	end
	function L.stopDual(state)
		if not state.active then
			return
		end
		state.active = false
		if state.conn then
			state.conn:Disconnect()
			state.conn = nil
		end
		if state.idleTrack then
			pcall(function()
				state.idleTrack:Stop()
			end)
			state.idleTrack = nil
		end
		if state.walkTrack then
			pcall(function()
				state.walkTrack:Stop()
			end)
			state.walkTrack = nil
		end
		L.resetAnims()
		local char = LocalPlayer.Character
		if char then
			local hum = char:FindFirstChildOfClass("Humanoid")
			if hum then
				for _, track in hum:GetPlayingAnimationTracks() do
					pcall(function()
						track:Stop()
					end)
				end
				local animate = char:FindFirstChild("Animate")
				if animate then
					pcall(function()
						animate.Disabled = false
					end)
				end
			end
		end
	end
	function L.startIdleWalk(state, idleId, walkId, priority, walkSpeed, sitId)
		local char = LocalPlayer.Character
		if not char then
			return nil
		end
		local hum = char:FindFirstChildOfClass("Humanoid")
		if not hum then
			return nil
		end
		local animator = hum:FindFirstChildOfClass("Animator")
		if not animator then
			animator = Instance.new("Animator")
			animator.Parent = hum
		end
		for _, track in hum:GetPlayingAnimationTracks() do
			pcall(function()
				track:Stop()
			end)
		end
		local idleAnim = New("Animation", { AnimationId = idleId })
		local walkAnim = New("Animation", { AnimationId = walkId })
		local idleTrack = animator:LoadAnimation(idleAnim)
		local walkTrack = animator:LoadAnimation(walkAnim)
		idleTrack.Priority = priority
		walkTrack.Priority = priority
		if walkSpeed then
			hum.WalkSpeed = walkSpeed
		end
		local sitTrack
		if sitId then
			local sitAnim = New("Animation", { AnimationId = sitId })
			sitTrack = animator:LoadAnimation(sitAnim)
			sitTrack.Priority = Enum.AnimationPriority.Action2
			sitTrack.Looped = true
			sitTrack:Play()
		end
		local function update()
			if hum.MoveDirection.Magnitude > 0 then
				if not walkTrack.IsPlaying then
					if idleTrack.IsPlaying then
						idleTrack:Stop()
					end
					walkTrack:Play()
				end
			elseif not idleTrack.IsPlaying then
				if walkTrack.IsPlaying then
					walkTrack:Stop()
				end
				idleTrack:Play()
			end
		end
		local conn = L.track(hum:GetPropertyChangedSignal("MoveDirection"):Connect(update))
		update()
		state = state or {}
		state.idle = idleTrack
		state.walk = walkTrack
		state.conn = conn
		if sitTrack then
			state.sit = sitTrack
		end
		return state
	end
	function L.stopIdleWalk(state, walkSpeed)
		if state then
			if state.idle then
				pcall(function()
					state.idle:Stop()
				end)
				state.idle = nil
			end
			if state.walk then
				pcall(function()
					state.walk:Stop()
				end)
				state.walk = nil
			end
			if state.sit then
				pcall(function()
					state.sit:Stop()
				end)
				state.sit = nil
			end
			if state.conn then
				pcall(function()
					state.conn:Disconnect()
				end)
				state.conn = nil
			end
		end
		local char = LocalPlayer.Character
		if char then
			local hum = char:FindFirstChildOfClass("Humanoid")
			if hum then
				if walkSpeed then
					hum.WalkSpeed = walkSpeed
				end
				for _, track in hum:GetPlayingAnimationTracks() do
					pcall(function()
						track:Stop()
					end)
				end
				local animate = char:FindFirstChild("Animate")
				if animate then
					pcall(function()
						animate.Disabled = false
					end)
				end
			end
		end
	end
	L.animCustomDual1 = { active = false, idleTrack = nil, walkTrack = nil, conn = nil, key = "animCustomDual1" }
	function L.startAnimCustomDual1()
		L.startDual(L.animCustomDual1, "rbxassetid://86354512475506", "rbxassetid://78012833820631")
	end
	function L.stopAnimCustomDual1()
		L.stopDual(L.animCustomDual1)
	end
	L.onCharacterAdded(function()
		if L.animCustomDual1 and L.animCustomDual1.active then
			L.stopAnimCustomDual1()
			local toggle = Toggles.AnimCustomDual1Toggle
			if toggle and toggle.SetValue then
				toggle:SetValue(false)
			end
		end
	end)
	AnimsRightGroup:AddCheckbox("AnimCustomDual1Toggle", { Text = "\u{63A8}\u{70AE}\u{8F66}1", Default = false,
		["Callback"] = function(v)
			if v then
				L.startAnimCustomDual1()
			else
				L.stopAnimCustomDual1()
			end
		end
	})
	L.animCustomDual2 = { active = false, idleTrack = nil, walkTrack = nil, conn = nil, key = "animCustomDual2" }
	function L.startAnimCustomDual2()
		L.startDual(L.animCustomDual2, "rbxassetid://110409103422089", "rbxassetid://105941369341054")
	end
	function L.stopAnimCustomDual2()
		L.stopDual(L.animCustomDual2)
	end
	L.onCharacterAdded(function()
		if L.animCustomDual2 and L.animCustomDual2.active then
			L.stopAnimCustomDual2()
			local toggle = Toggles.AnimCustomDual2Toggle
			if toggle and toggle.SetValue then
				toggle:SetValue(false)
			end
		end
	end)
	AnimsRightGroup:AddCheckbox("AnimCustomDual2Toggle", { Text = "\u{63A8}\u{70AE}\u{8F66}2", Default = false,
		["Callback"] = function(v)
			if v then
				L.startAnimCustomDual2()
			else
				L.stopAnimCustomDual2()
			end
		end
	})
	L.animLoop87443816703028 = { active = false, track = nil, thread = nil }
	function L.startAnimLoop87443816703028()
		if L.animLoop87443816703028.active then
			return
		end
		L.AnimStopOthers("animLoop87443816703028")
		L.animLoop87443816703028.active = true
		L.resetAnims()
		local _, animator = getAnimator()
		if not animator then
			L.animLoop87443816703028.active = false
			return
		end
		local anim = New("Animation", { AnimationId = "rbxassetid://87443816703028" })
		L.animLoop87443816703028.thread = task.spawn(function()
			while L.animLoop87443816703028.active do
				if L.animLoop87443816703028.track then
					pcall(function()
						L.animLoop87443816703028.track:Stop()
					end)
					L.animLoop87443816703028.track = nil
				end
				local track = animator:LoadAnimation(anim)
				track.Priority = Enum.AnimationPriority.Action4
				track.Looped = true
				track:Play()
				L.animLoop87443816703028.track = track
				local startTime = tick_()
				while L.animLoop87443816703028.active and tick_() - startTime < 0.5 do
					task.wait()
				end
			end
		end)
	end
	function L.stopAnimLoop87443816703028()
		if not L.animLoop87443816703028.active then
			return
		end
		L.animLoop87443816703028.active = false
		if L.animLoop87443816703028.thread then
			task.cancel(L.animLoop87443816703028.thread)
			L.animLoop87443816703028.thread = nil
		end
		if L.animLoop87443816703028.track then
			pcall(function()
				L.animLoop87443816703028.track:Stop()
			end)
			L.animLoop87443816703028.track = nil
		end
		L.resetAnims()
	end
	L.onCharacterAdded(function()
		if L.animLoop87443816703028 and L.animLoop87443816703028.active then
			L.stopAnimLoop87443816703028()
			local toggle = Toggles.AnimLoop87443816703028Toggle
			if toggle and toggle.SetValue then
				toggle:SetValue(false)
			end
		end
	end)
	AnimsRightGroup:AddCheckbox("AnimLoop87443816703028Toggle", { Text = "\u{795E}\u{79D8}\u{4E3E}\u{4E1C}\u{897F}", Default = false,
		["Callback"] = function(v)
			if v then
				L.startAnimLoop87443816703028()
			else
				L.stopAnimLoop87443816703028()
			end
		end
	})
	L.animLoop15827239870 = { active = false, track = nil, thread = nil }
	function L.startAnimLoop15827239870()
		if L.animLoop15827239870.active then
			return
		end
		L.AnimStopOthers("animLoop15827239870")
		L.animLoop15827239870.active = true
		L.resetAnims()
		local _, animator = getAnimator()
		if not animator then
			L.animLoop15827239870.active = false
			return
		end
		local anim = New("Animation", { AnimationId = "rbxassetid://15827239870" })
		L.animLoop15827239870.thread = task.spawn(function()
			while L.animLoop15827239870.active do
				if L.animLoop15827239870.track then
					pcall(function()
						L.animLoop15827239870.track:Stop()
					end)
					L.animLoop15827239870.track = nil
				end
				local track = animator:LoadAnimation(anim)
				track.Priority = Enum.AnimationPriority.Action3
				track.Looped = false
				track:Play()
				L.animLoop15827239870.track = track
				local startTime = tick_()
				while L.animLoop15827239870.active and tick_() - startTime < 0.73 do
					task.wait()
				end
			end
		end)
	end
	function L.stopAnimLoop15827239870()
		if not L.animLoop15827239870.active then
			return
		end
		L.animLoop15827239870.active = false
		if L.animLoop15827239870.thread then
			task.cancel(L.animLoop15827239870.thread)
			L.animLoop15827239870.thread = nil
		end
		if L.animLoop15827239870.track then
			pcall(function()
				L.animLoop15827239870.track:Stop()
			end)
			L.animLoop15827239870.track = nil
		end
		L.resetAnims()
	end
	L.onCharacterAdded(function()
		if L.animLoop15827239870 and L.animLoop15827239870.active then
			L.stopAnimLoop15827239870()
			local toggle = Toggles.AnimLoop15827239870Toggle
			if toggle and toggle.SetValue then
				toggle:SetValue(false)
			end
		end
	end)
	AnimsRightGroup:AddCheckbox("AnimLoop15827239870Toggle", { Text = "\u{8F6C}\u{67AA}", Default = false,
		["Callback"] = function(v)
			if v then
				L.startAnimLoop15827239870()
			else
				L.stopAnimLoop15827239870()
			end
		end
	})
	L.animCustomDual3 = { active = false, idleTrack = nil, walkTrack = nil, conn = nil, key = "animCustomDual3" }
	function L.startAnimCustomDual3()
		L.startDual(L.animCustomDual3, "rbxassetid://99319014110614", "rbxassetid://115122618346402")
	end
	function L.stopAnimCustomDual3()
		L.stopDual(L.animCustomDual3)
	end
	L.onCharacterAdded(function()
		if L.animCustomDual3 and L.animCustomDual3.active then
			L.stopAnimCustomDual3()
			local toggle = Toggles.AnimCustomDual3Toggle
			if toggle and toggle.SetValue then
				toggle:SetValue(false)
			end
		end
	end)
	AnimsLeftGroup:AddCheckbox("AnimCustomDual3Toggle", { Text = "\u{63A8}\u{5927}\u{70AE}1", Default = false,
		["Callback"] = function(v)
			if v then
				L.startAnimCustomDual3()
			else
				L.stopAnimCustomDual3()
			end
		end
	})
	L.animPlayOnce14860627011 = { active = false, track = nil, session = 0 }
	function L.startAnimPlayOnce14860627011()
		if L.animPlayOnce14860627011.active then
			return
		end
		L.AnimStopOthers("animPlayOnce14860627011")
		L.animPlayOnce14860627011.active = true
		L.animPlayOnce14860627011.session = L.animPlayOnce14860627011.session + 1
		local session = L.animPlayOnce14860627011.session
		L.resetAnims()
		local _, animator = getAnimator()
		if not animator then
			L.animPlayOnce14860627011.active = false
			return
		end
		local anim = New("Animation", { AnimationId = "rbxassetid://14860627011" })
		local track = animator:LoadAnimation(anim)
		track.Priority = Enum.AnimationPriority.Action4
		track:Play()
		L.animPlayOnce14860627011.track = track
		task.delay(20, function()
			if L.animPlayOnce14860627011
				and L.animPlayOnce14860627011.active
				and L.animPlayOnce14860627011.session == session
			then
				L.stopAnimPlayOnce14860627011()
				local toggle = Toggles.AnimPlayOnce14860627011Toggle
				if toggle and toggle.SetValue then
					toggle:SetValue(false)
				end
			end
		end)
	end
	function L.stopAnimPlayOnce14860627011()
		if not L.animPlayOnce14860627011.active then
			return
		end
		L.animPlayOnce14860627011.active = false
		L.animPlayOnce14860627011.session = L.animPlayOnce14860627011.session + 1
		if L.animPlayOnce14860627011.track then
			pcall(function()
				L.animPlayOnce14860627011.track:Stop()
			end)
			L.animPlayOnce14860627011.track = nil
		end
		L.resetAnims()
	end
	L.onCharacterAdded(function()
		if L.animPlayOnce14860627011 and L.animPlayOnce14860627011.active then
			L.stopAnimPlayOnce14860627011()
			local toggle = Toggles.AnimPlayOnce14860627011Toggle
			if toggle and toggle.SetValue then
				toggle:SetValue(false)
			end
		end
	end)
	AnimsRightGroup:AddCheckbox("AnimPlayOnce14860627011Toggle", { Text = "\u{5F00}\u{5FC3}\u{821E}\u{8E48}", Default = false,
		["Callback"] = function(v)
			if v then
				L.startAnimPlayOnce14860627011()
			else
				L.stopAnimPlayOnce14860627011()
			end
		end
	})
	L.anim107068529359282 = { active = false, track = nil }
	function L.startAnim107068529359282()
		if L.anim107068529359282.active then
			return
		end
		L.anim107068529359282.active = true
		L.resetAnims()
		local _, animator = getAnimator()
		if not animator then
			L.anim107068529359282.active = false
			return
		end
		local anim = New("Animation", { AnimationId = "rbxassetid://107068529359282" })
		local track = animator:LoadAnimation(anim)
		track.Priority = Enum.AnimationPriority.Action4
		track.Looped = true
		track:Play()
		L.anim107068529359282.track = track
	end
	function L.stopAnim107068529359282()
		if not L.anim107068529359282.active then
			return
		end
		L.anim107068529359282.active = false
		if L.anim107068529359282.track then
			pcall(function()
				L.anim107068529359282.track:Stop()
			end)
			L.anim107068529359282.track = nil
		end
		L.resetAnims()
	end
	L.onCharacterAdded(function()
		if L.anim107068529359282 and L.anim107068529359282.active then
			L.stopAnim107068529359282()
			local toggle = Toggles.Anim107068529359282Toggle
			if toggle and toggle.SetValue then
				toggle:SetValue(false)
			end
		end
	end)
	AnimsRightGroup:AddCheckbox("Anim107068529359282Toggle", { Text = "\u{75AF}\u{5B50}", Default = false,
		["Callback"] = function(v)
			if v then
				L.startAnim107068529359282()
			else
				L.stopAnim107068529359282()
			end
		end
	})
	L.anim127516132968916 = { active = false, track = nil }
	function L.startAnim127516132968916()
		if L.anim127516132968916.active then
			return
		end
		L.anim127516132968916.active = true
		L.resetAnims()
		local _, animator = getAnimator()
		if not animator then
			L.anim127516132968916.active = false
			return
		end
		local anim = New("Animation", { AnimationId = "rbxassetid://127516132968916" })
		local track = animator:LoadAnimation(anim)
		track.Priority = Enum.AnimationPriority.Action4
		track.Looped = true
		track:Play()
		L.anim127516132968916.track = track
	end
	function L.stopAnim127516132968916()
		if not L.anim127516132968916.active then
			return
		end
		L.anim127516132968916.active = false
		if L.anim127516132968916.track then
			pcall(function()
				L.anim127516132968916.track:Stop()
			end)
			L.anim127516132968916.track = nil
		end
		L.resetAnims()
	end
	L.onCharacterAdded(function()
		if L.anim127516132968916 and L.anim127516132968916.active then
			L.stopAnim127516132968916()
			local toggle = Toggles.Anim127516132968916Toggle
			if toggle and toggle.SetValue then
				toggle:SetValue(false)
			end
		end
	end)
	AnimsRightGroup:AddCheckbox("Anim127516132968916Toggle", { Text = "\u{8DB4}\u{4E0B}", Default = false,
		["Callback"] = function(v)
			if v then
				L.startAnim127516132968916()
			else
				L.stopAnim127516132968916()
			end
		end
	})
	L.anim27432686 = { active = false, track = nil, pauseThread = nil }
	function L.startAnim27432686()
		if L.anim27432686.active then
			return
		end
		L.AnimStopOthers("anim27432686")
		L.anim27432686.active = true
		L.resetAnims()
		local _, animator = getAnimator()
		if not animator then
			L.anim27432686.active = false
			return
		end
		local anim = New("Animation", { AnimationId = "rbxassetid://27432686" })
		local track = animator:LoadAnimation(anim)
		track.Priority = Enum.AnimationPriority.Action4
		track.Looped = true
		track:Play()
		L.anim27432686.track = track
		if L.anim27432686.pauseThread then
			task.cancel(L.anim27432686.pauseThread)
			L.anim27432686.pauseThread = nil
		end
		L.anim27432686.pauseThread = task.spawn(function()
			task.wait(0.3)
			if L.anim27432686.active and L.anim27432686.track then
				pcall(function()
					L.anim27432686.track:AdjustSpeed(0)
				end)
			end
			L.anim27432686.pauseThread = nil
		end)
	end
	function L.stopAnim27432686()
		if not L.anim27432686.active then
			return
		end
		L.anim27432686.active = false
		if L.anim27432686.pauseThread then
			task.cancel(L.anim27432686.pauseThread)
			L.anim27432686.pauseThread = nil
		end
		if L.anim27432686.track then
			pcall(function()
				L.anim27432686.track:Stop()
			end)
			L.anim27432686.track = nil
		end
		L.resetAnims()
	end
	L.onCharacterAdded(function()
		if L.anim27432686 and L.anim27432686.active then
			L.stopAnim27432686()
			local toggle = Toggles.Anim27432686Toggle
			if toggle and toggle.SetValue then
				toggle:SetValue(false)
			end
		end
	end)
	AnimsRightGroup:AddCheckbox("Anim27432686Toggle", { Text = "\u{50F5}\u{5C38}", Default = false,
		["Callback"] = function(v)
			if v then
				L.startAnim27432686()
			else
				L.stopAnim27432686()
			end
		end
	})
	do
		local animActive = false
		local animTrack, _animatorRef
		function L.startAnim92032645117961()
			if animActive then
				return
			end
			animActive = true
			L.resetAnims()
			local _hum, animator = getAnimator()
			if not animator then
				animActive = false
				return
			end
			_animatorRef = animator
			local anim = New("Animation", { AnimationId = "rbxassetid://92032645117961" })
			local track = animator:LoadAnimation(anim)
			track.Priority = Enum.AnimationPriority.Action4
			track:Play()
			animTrack = track
			L.track(track.Stopped:Connect(function()
				if animActive then
					L.stopAnim92032645117961()
					local toggle = Toggles.Anim92032645117961Toggle
					if toggle and toggle.SetValue then
						toggle:SetValue(false)
					end
				end
			end))
		end
		function L.stopAnim92032645117961()
			animActive = false
			if animTrack then
				pcall(function()
					animTrack:Stop()
				end)
				animTrack = nil
			end
			_animatorRef = nil
			L.resetAnims()
		end
		L.onCharacterAdded(function()
			if animActive then
				L.stopAnim92032645117961()
				local toggle = Toggles.Anim92032645117961Toggle
				if toggle and toggle.SetValue then
					toggle:SetValue(false)
				end
			end
		end)
	end
	AnimsRightGroup:AddCheckbox("Anim92032645117961Toggle", { Text = "\u{88AB}\u{6293}\u{8D70}", Default = false,
		["Callback"] = function(v)
			if v then
				L.startAnim92032645117961()
			else
				L.stopAnim92032645117961()
			end
		end
	})
	do
		local track
		function L.startAnim17593577988()
			local char = LocalPlayer.Character
			if not char then
				return
			end
			local hum = char:FindFirstChildOfClass("Humanoid")
			if not hum then
				return
			end
			local animator = hum:FindFirstChildOfClass("Animator")
			if not animator then
				animator = Instance.new("Animator")
				animator.Parent = hum
			end
			local anim = New("Animation", { AnimationId = "rbxassetid://17593577988" })
			track = animator:LoadAnimation(anim)
			track.Priority = Enum.AnimationPriority.Action4
			track:Play()
		end
		function L.stopAnim17593577988()
			if track then
				pcall(function()
					track:Stop()
				end)
				track = nil
			end
		end
	end
	AnimsRightGroup:AddCheckbox("Anim17593577988Toggle", { Text = "\u{722C}\u{7EF3}\u{5B50}", Default = false,
		["Callback"] = function(v)
			if v then
				L.startAnim17593577988()
			else
				L.stopAnim17593577988()
			end
		end
	})
	do
		local track
		function L.startAnim17871770160()
			local char = LocalPlayer.Character
			if not char then
				return
			end
			local hum = char:FindFirstChildOfClass("Humanoid")
			if not hum then
				return
			end
			local animator = hum:FindFirstChildOfClass("Animator")
			if not animator then
				animator = Instance.new("Animator")
				animator.Parent = hum
			end
			local anim = New("Animation", { AnimationId = "rbxassetid://17871770160" })
			track = animator:LoadAnimation(anim)
			track.Priority = Enum.AnimationPriority.Action4
			track.Looped = true
			track:Play()
		end
		function L.stopAnim17871770160()
			if track then
				pcall(function()
					track:Stop()
				end)
				track = nil
			end
		end
	end
	AnimsRightGroup:AddCheckbox("Anim17871770160Toggle", { Text = "\u{7FFB}\u{6EDA}", Default = false,
		["Callback"] = function(v)
			if v then
				L.startAnim17871770160()
			else
				L.stopAnim17871770160()
			end
		end
	})
	local newAnimID = "rbxassetid://14686794862"
	local newUI, newBtn, currentTrack
	local isPaused = false
	local function stopCurrentAnim()
		if currentTrack then
			pcall(function()
				currentTrack:Stop()
			end)
			currentTrack = nil
		end
		isPaused = false
		if newBtn then
			newBtn.Text = "\u{5F00}"
			newBtn.BackgroundColor3 = c3rgb(30, 30, 40)
		end
	end
	local function playAndPause()
		stopCurrentAnim()
		local char = LocalPlayer.Character
		if not char then
			return
		end
		local hum = char:FindFirstChildOfClass("Humanoid")
		if not hum then
			return
		end
		local animator = hum:FindFirstChildOfClass("Animator")
		if not animator then
			animator = Instance.new("Animator")
			animator.Parent = hum
		end
		local anim = New("Animation", { AnimationId = newAnimID })
		local track = animator:LoadAnimation(anim)
		track.Priority = Enum.AnimationPriority.Action4
		track:Play()
		track:AdjustSpeed(0)
		currentTrack = track
		isPaused = true
		if newBtn then
			newBtn.Text = "\u{5173}"
			newBtn.BackgroundColor3 = c3rgb(200, 80, 80)
		end
	end
	function L.toggleNewAnimUI(state)
		if state then
			if newUI then
				newUI:Destroy()
			end
			local sg, btn = L.createFloatingButton("NewAnimUI", "\u{5F00}", UDim2.new(0.5, 105, 0.45, 0), 18, function()
				if isPaused then
					stopCurrentAnim()
				else
					playAndPause()
				end
			end)
			newUI = sg
			newBtn = btn
			isPaused = false
		else
			if newUI then
				newUI:Destroy()
				newUI = nil
				newBtn = nil
			end
			stopCurrentAnim()
		end
	end
	AnimsRightGroup:AddCheckbox("NewAnimUIToggle", { Text = "\u{6253}\u{5F00}\u{9041}\u{5730}\u{5FEB}\u{6377}\u{680F}", Default = false,
		["Callback"] = function(v)
			L.toggleNewAnimUI(v)
		end
	})
	do
		local animActive = false
		local animTrack, pauseThread, buttonRef, uiRef
		local function startAnimation()
			if animActive then
				return
			end
			animActive = true
			local _hum, animator = getAnimator()
			if not animator then
				animActive = false
				return
			end
			local anim = New("Animation", { AnimationId = "rbxassetid://17871770160" })
			local track = animator:LoadAnimation(anim)
			track.Priority = Enum.AnimationPriority.Action4
			track.Looped = true
			track:Play()
			animTrack = track
			if pauseThread then
				task.cancel(pauseThread)
			end
			pauseThread = task.spawn(function()
				task.wait(0.45)
				if animActive and animTrack then
					pcall(function()
						animTrack:AdjustSpeed(0)
					end)
				end
				pauseThread = nil
			end)
		end
		local function stopAnimation()
			animActive = false
			if pauseThread then
				task.cancel(pauseThread)
				pauseThread = nil
			end
			if animTrack then
				pcall(function()
					animTrack:Stop()
				end)
				animTrack = nil
			end
		end
		local function createUI()
			if uiRef then
				return
			end
			local sg
			sg, buttonRef = L.createFloatingButton("Anim17871770160UI", "\u{5F00}\u{542F}", UDim2.new(0.5, 175, 0.45, 0), 18, function()
				if animActive then
					stopAnimation()
					buttonRef.Text = "\u{5F00}\u{542F}"
					buttonRef.BackgroundColor3 = c3rgb(30, 30, 40)
				else
					startAnimation()
					buttonRef.Text = "\u{5173}\u{95ED}"
					buttonRef.BackgroundColor3 = c3rgb(200, 80, 80)
				end
			end)
			uiRef = sg
		end
		local function destroyUI()
			if uiRef then
				uiRef:Destroy()
				uiRef = nil
				buttonRef = nil
			end
			stopAnimation()
		end
		L.onCharacterAdded(function()
			if animActive then
				stopAnimation()
				if buttonRef then
					buttonRef.Text = "\u{5F00}\u{542F}"
					buttonRef.BackgroundColor3 = c3rgb(30, 30, 40)
				end
			end
		end)
		function L.toggleAnim17871770160UI(state)
			if state then
				createUI()
			else
				destroyUI()
			end
		end
	end
end
L.animCustomDual4 = { active = false, idleTrack = nil, walkTrack = nil, conn = nil, key = "animCustomDual4" }
function L.startAnimCustomDual4()
	L.startDual(L.animCustomDual4, "rbxassetid://99319014110614", "rbxassetid://81750747292490")
end
function L.stopAnimCustomDual4()
	L.stopDual(L.animCustomDual4)
end
L.onCharacterAdded(function()
	if L.animCustomDual4 and L.animCustomDual4.active then
		L.stopAnimCustomDual4()
		local toggle = Toggles.AnimCustomDual4Toggle
		if toggle and toggle.SetValue then
			toggle:SetValue(false)
		end
	end
end)
AnimsLeftGroup:AddCheckbox("AnimCustomDual4Toggle", { Text = "\u{62C9}\u{5927}\u{70AE}2", Default = false,
	["Callback"] = function(v)
		if v then
			L.startAnimCustomDual4()
		else
			L.stopAnimCustomDual4()
		end
	end
})
local ExtraLeftGroup = Tabs.Extra:AddGroupbox({ Side = "Left", Name = "\u{5DE5}\u{5175}", IconName = "hammer",
	Description = "\u{4FEE}\u{5EFA}\u{8FD1}\u{6218}"
})
local GunsShootGroup = Tabs.Guns:AddGroupbox({ Side = "Left", Name = "\u{81EA}\u{52A8}\u{5C04}\u{51FB}", IconName = "target",
	Description = "\u{81EA}\u{52A8}\u{5C04}\u{51FB}"
})
local GunsReloadGroup = Tabs.Guns:AddGroupbox({ Side = "Right", Name = "\u{6362}\u{5F39}", IconName = "refresh-cw",
	Description = "\u{81EA}\u{52A8}\u{6362}\u{5F39}"
})
L.officer = L.officer or {}
L.officer.autoReload = { enabled = false, monitoredTools = {}, notifyCooldown = 4, lastNotifyTime = 0 }
L.officer.autoReload.isGun = L.sharedIsGun
L.officer.autoReload.getShotsLoaded = L.sharedGetShotsLoaded
L.officer.autoReload.getRemote = L.sharedGetRemote
local function findShotsObject(tool)
	local shotsObj = tool:FindFirstChild("ShotsLoaded")
	if not shotsObj or not (shotsObj:IsA("IntValue") or shotsObj:IsA("NumberValue")) then
		local wsPlayers = workspace:FindFirstChild("Players")
		if wsPlayers then
			local folder = wsPlayers:FindFirstChild(LocalPlayer.Name)
			if folder then
				local toolFolder = folder:FindFirstChild(tool.Name)
				if toolFolder then
					shotsObj = toolFolder:FindFirstChild("ShotsLoaded")
				end
			end
		end
	end
	return shotsObj
end
local function trackToolLifetime(W, tool, shotConn)
	local ancestryConn
	ancestryConn = L.track(tool.AncestryChanged:Connect(function(_, parent)
		if not parent then
			if shotConn then
				shotConn:Disconnect()
			end
			W.monitoredTools[tool] = nil
			if ancestryConn then
				ancestryConn:Disconnect()
			end
		end
	end))
	W.monitoredTools[tool] = shotConn
end
local function scanGuns(W)
	for _, conn in W.monitoredTools do
		if conn then
			conn:Disconnect()
		end
	end
	W.monitoredTools = {}
	local backpack = LocalPlayer:FindFirstChild("Backpack")
	if backpack then
		for _, tool in backpack:GetChildren() do
			if tool:IsA("Tool") and W.isGun(tool) then
				W.watchTool(tool)
			end
		end
	end
	local char = LocalPlayer.Character
	if char then
		for _, tool in char:GetChildren() do
			if tool:IsA("Tool") and W.isGun(tool) then
				W.watchTool(tool)
			end
		end
	end
end
function L.officer.autoReload.tryReload(tool)
	if not L.officer.autoReload.enabled then
		return
	end
	if not tool or not tool.Parent then
		return
	end
	if not L.officer.autoReload.isGun(tool) then
		return
	end
	local shots = L.officer.autoReload.getShotsLoaded(tool)
	if shots == 0 then
		local remote = L.officer.autoReload.getRemote(tool)
		if remote then
			pcall(function()
				remote:FireServer("Reload")
			end)
		end
	end
end
function L.officer.autoReload.watchTool(tool)
	if not tool or not L.officer.autoReload.isGun(tool) then
		return
	end
	if L.officer.autoReload.monitoredTools[tool] then
		return
	end
	local shotsObj = findShotsObject(tool)
	if not shotsObj then
		return
	end
	local remote = L.officer.autoReload.getRemote(tool)
	local prevVal = shotsObj.Value or 0
	if L.officer.autoReload.enabled and prevVal == 0 and remote then
		L.officer.autoReload.autoPending = true
		pcall(function()
			L.notify(TranslateText("\u{6B63}\u{5728}\u{6362}\u{5F39}\u{4E2D}"), 2)
		end)
		pcall(function()
			remote:FireServer("Reload")
		end)
	end
	local reloadDebounce = false
	local shotConn = L.track(shotsObj.Changed:Connect(function()
		local v = shotsObj.Value
		if L.officer.autoReload.enabled and v == 0 and remote and not reloadDebounce then
			reloadDebounce = true
			L.officer.autoReload.autoPending = true
			pcall(function()
				L.notify(TranslateText("\u{6B63}\u{5728}\u{6362}\u{5F39}\u{4E2D}"), 2)
			end)
			pcall(function()
				remote:FireServer("Reload")
			end)
			task.delay(1.2, function()
				reloadDebounce = false
			end)
		end
		if L.officer.autoReload.enabled
			and L.officer.autoReload.autoPending
			and type(v) == "number"
			and type(prevVal) == "number"
			and v > prevVal
		then
			L.officer.autoReload.autoPending = false
			pcall(function()
				L.notify(TranslateText("\u{5DF2}\u{6362}\u{5F39}\u{5B8C}\u{6210}"), 2)
			end)
			if L.officer.autoHolster and L.officer.autoHolster.enabled then
				for _ = prevVal + 1, v do
					task.spawn(function()
						L.officer.autoHolster.holsterAndReequip(tool)
					end)
				end
			end
		end
		prevVal = v
	end))
	trackToolLifetime(L.officer.autoReload, tool, shotConn)
end
function L.officer.autoReload.scanAllTools()
	scanGuns(L.officer.autoReload)
end
function L.officer.autoReload.hookCharacter(char)
	if L.officer.autoReload.characterConn then
		L.officer.autoReload.characterConn:Disconnect()
		L.officer.autoReload.characterConn = nil
	end
	local charVal = char or LocalPlayer.Character
	char = charVal
	if charVal then
		L.officer.autoReload.characterConn = L.track(char.ChildAdded:Connect(function(child)
			if child:IsA("Tool") and L.officer.autoReload.isGun(child) then
				task.wait(0.1)
				if L.officer.autoReload.enabled then
					L.officer.autoReload.watchTool(child)
					L.officer.autoReload.tryReload(child)
				end
			end
		end))
	end
end
function L.officer.autoReload.enable()
	if L.officer.autoReload.enabled then
		return
	end
	L.officer.autoReload.enabled = true
	L.officer.autoReload.scanAllTools()
	if L.officer.autoReload.backpackConn then
		L.officer.autoReload.backpackConn:Disconnect()
	end
	local function hookBackpack()
		local backpack = LocalPlayer:FindFirstChild("Backpack")
		if not backpack then
			return false
		end
		if L.officer.autoReload.backpackConn then
			L.officer.autoReload.backpackConn:Disconnect()
		end
		L.officer.autoReload.backpackConn = L.track(backpack.ChildAdded:Connect(function(child)
			if child:IsA("Tool") and L.officer.autoReload.isGun(child) then
				task.wait(0.1)
				if L.officer.autoReload.enabled then
					L.officer.autoReload.watchTool(child)
				end
			end
		end))
		return true
	end
	if not hookBackpack() then
		task.spawn(function()
			while L.officer.autoReload.enabled and not L.officer.autoReload.backpackConn do
				task.wait(0.5)
				hookBackpack()
			end
		end)
	end
	L.officer.autoReload.hookCharacter()
	L.officer.autoHolster.start()
	L.notify(TranslateText("\u{81EA}\u{52A8}\u{6362}\u{5F39}\u{5DF2}\u{5F00}\u{542F}"), 2)
end
function L.officer.autoReload.disable()
	L.officer.autoReload.enabled = false
	for _, conn in L.officer.autoReload.monitoredTools do
		if conn then
			conn:Disconnect()
		end
	end
	L.officer.autoReload.monitoredTools = {}
	if L.officer.autoReload.backpackConn then
		L.officer.autoReload.backpackConn:Disconnect()
		L.officer.autoReload.backpackConn = nil
	end
	if L.officer.autoReload.characterConn then
		L.officer.autoReload.characterConn:Disconnect()
		L.officer.autoReload.characterConn = nil
	end
	L.officer.autoHolster.stop()
	L.notify(TranslateText("\u{81EA}\u{52A8}\u{6362}\u{5F39}\u{5DF2}\u{5173}\u{95ED}"), 2)
end
L.onCharacterAdded(function(char)
	task.wait(0.5)
	if L.officer.autoReload.enabled then
		L.officer.autoReload.scanAllTools()
		L.officer.autoReload.hookCharacter(char)
		if L.officer.autoReload.backpackConn then
			L.officer.autoReload.backpackConn:Disconnect()
			L.officer.autoReload.backpackConn = nil
		end
		local backpack = LocalPlayer:FindFirstChild("Backpack")
		if backpack then
			L.officer.autoReload.backpackConn = L.track(backpack.ChildAdded:Connect(function(child)
				if child:IsA("Tool") and L.officer.autoReload.isGun(child) then
					task.wait(0.1)
					if L.officer.autoReload.enabled then
						L.officer.autoReload.watchTool(child)
					end
				end
			end))
		end
	end
	if L.officer.autoHolster.enabled then
		L.officer.autoHolster.scanAllTools()
		L.officer.autoHolster.hookCharacter(char)
		if L.officer.autoHolster.backpackConn then
			L.officer.autoHolster.backpackConn:Disconnect()
			L.officer.autoHolster.backpackConn = nil
		end
		local backpack = LocalPlayer:FindFirstChild("Backpack")
		if backpack then
			L.officer.autoHolster.backpackConn = L.track(backpack.ChildAdded:Connect(function(child)
				if child:IsA("Tool") and L.officer.autoHolster.isGun(child) then
					task.wait(0.1)
					if L.officer.autoHolster.enabled then
						L.officer.autoHolster.watchTool(child)
					end
				end
			end))
		end
	end
end)
local lp = LocalPlayer
L.autoShootZombie = L.autoShootZombie or {}
L.autoShootZombie.running = false
L.autoShootZombie.hitTrack = {}
L.autoShootZombie.config = { Bomber = { enabled = false, range = 300, wallCheck = true },
	Cuirassier = { enabled = false, range = 300, wallCheck = true },
	Runner = { enabled = false, range = 300, wallCheck = true },
	Electrocutioner = { enabled = false, range = 300, wallCheck = true }
}
L.autoShootZombie.STABILIZE_FRAMES = 3
L.autoShootZombie.FIRE_INTERVAL = 0.05
L.autoShootZombie.tracked = nil
L.autoShootZombie.trackedConn = nil
do
	local function ASZ_getHeldGun()
		local char = lp.Character
		if not char then
			return nil
		end
		local tool = char:FindFirstChildOfClass("Tool")
		if not tool then
			return nil
		end
		if tool.Name == "Pauly Gun" then
			return nil
		end
		local anims = tool:FindFirstChild("Animations")
		if not anims then
			return nil
		end
		if not (anims:FindFirstChild("Aim") or anims:FindFirstChild("Aiming")) then
			return nil
		end
		return tool
	end
	local function ASZ_getShots(tool)
		if not tool then
			return nil
		end
		local s = tool:FindFirstChild("ShotsLoaded")
		local sValVal = s
		if s then
			sValVal = s:IsA("IntValue") or s:IsA("NumberValue")
		end
		if sValVal then
			return s.Value
		end
		local w = workspace:FindFirstChild("Players")
		if w then
			local pf = w:FindFirstChild(lp.Name)
			if pf then
				local tf = pf:FindFirstChild(tool.Name)
				if tf then
					local s2 = tf:FindFirstChild("ShotsLoaded")
					local s2Val = s2
					if s2 then
						s2Val = s2:IsA("IntValue") or s2:IsA("NumberValue")
					end
					if s2Val then
						return s2.Value
					end
				end
			end
		end
		return nil
	end
	local function ASZ_getOrigin()
		local char = lp.Character
		if not char then
			return nil
		end
		local head = char:FindFirstChild("Head")
		if head and head:IsA("BasePart") then
			return head.Position
		end
		local cam = workspace.CurrentCamera
		return cam and cam.CFrame.Position or nil
	end
	local function ASZ_isBomber(m)
		return m:GetAttribute("Type") == "Barrel" or m:FindFirstChild("Barrel") ~= nil
	end
	local function ASZ_isCuirassier(m)
		return m:FindFirstChild("Sword") ~= nil
	end
	local function ASZ_isRunner(m)
		return m:FindFirstChild("Eye") and not m:FindFirstChild("Axe") and m:FindFirstChild("Head")
	end
	local function ASZ_isElectro(m)
		return m:FindFirstChild("Axe") and m:FindFirstChild("Head")
	end
	local function ASZ_getType(m)
		if ASZ_isBomber(m) then
			return "Bomber"
		end
		if ASZ_isCuirassier(m) then
			return "Cuirassier"
		end
		if ASZ_isElectro(m) then
			return "Electrocutioner"
		end
		if ASZ_isRunner(m) then
			return "Runner"
		end
		return nil
	end
	local function ASZ_isSpawning(m)
		if not m then
			return false
		end
		local state = m:FindFirstChild("State")
		if state and state:IsA("StringValue") and state.Value == "Spawn" then
			return true
		end
		local agent = m:FindFirstChild("Agent")
		if agent then
			local agentState = agent:FindFirstChild("State")
			if agentState and agentState:IsA("StringValue") and agentState.Value == "Spawn" then
				return true
			end
		end
		return false
	end
	local function ASZ_collectZombies()
		local self = L.autoShootZombie
		if not self.tracked then
			self.tracked = {}
			local seenInit = {}
			local function addInit(m)
				if m:IsA("Model") and not seenInit[m] and m.Parent then
					if L.skipSpawningEnabled and ASZ_isSpawning(m) then
						return
					end
					local t = ASZ_getType(m)
					if t then
						seenInit[m] = true
						table.insert(self.tracked, m)
					end
				end
			end
			local zf0 = workspace:FindFirstChild("Zombies")
			local cf0 = workspace:FindFirstChild("Camera")
			local models = L.getInstancesOfClass("Model")
			if models then
				for inst in models do
					if zf0 and inst:IsDescendantOf(zf0) then
						addInit(inst)
					elseif cf0 and inst.Name == "m_Zombie" and inst:IsDescendantOf(cf0) then
						addInit(inst)
					end
				end
			end
			if not self.trackedConn then
				self.trackedConn = L.track(workspace.DescendantAdded:Connect(function(d)
					if d:IsA("Model") and d.Parent then
						for _, m in self.tracked do
							if m == d then
								return
							end
						end
						if L.skipSpawningEnabled and ASZ_isSpawning(d) then
							return
						end
						if ASZ_getType(d) then
							table.insert(self.tracked, d)
						end
					end
				end))
			end
		end
		local result = {}
		local seen = {}
		for i = #self.tracked, 1, -1 do
			local m = self.tracked[i]
			if not m.Parent then
				table.remove(self.tracked, i)
			elseif m:IsA("Model") and not seen[m] then
				if L.skipSpawningEnabled and ASZ_isSpawning(m) then
					continue
				end
				local t = ASZ_getType(m)
				if t then
					seen[m] = true
					table.insert(result, { model = m, ztype = t })
				end
			end
		end
		return result
	end
	local function ASZ_raycast(origin, zombie, maxRange)
		return L.raycastZombiePart(origin, zombie, maxRange)
	end
	local function ASZ_mainLoop()
		local cfg = L.autoShootZombie.config
		local track = L.autoShootZombie.hitTrack
		while L.autoShootZombie.running do
			task.wait(L.autoShootZombie.FIRE_INTERVAL)
			local tool = ASZ_getHeldGun()
			if not tool then
				track = {}
				L.autoShootZombie.hitTrack = track
				continue
			end
			local remote = tool:FindFirstChild("RemoteEvent")
			if not remote then
				continue
			end
			local shots = ASZ_getShots(tool)
			if shots ~= nil and shots < 1 then
				track = {}
				L.autoShootZombie.hitTrack = track
				continue
			end
			local origin = ASZ_getOrigin()
			if not origin then
				continue
			end
			local zombies = ASZ_collectZombies()
			local currentSet = {}
			for _, entry in zombies do
				local zombie = entry.model
				local mycfg = cfg[entry.ztype]
				if not (mycfg and mycfg.enabled and zombie.Parent) then
					continue
				end
				currentSet[zombie] = true
				local zombieValVal = zombie:FindFirstChild("HumanoidRootPart") or zombie:FindFirstChild("Head")
				local sc5S1Val = zombieValVal or zombie:FindFirstChild("Torso")
				local center = sc5S1Val
				if not sc5S1Val then
					continue
				end
				local dx, dy, dz = center.Position.X - origin.X, center.Position.Y - origin.Y, center.Position.Z - origin.Z
				if not (dx * dx + dy * dy + dz * dz <= mycfg.range * mycfg.range) then
					continue
				end
				local hitPart = if mycfg.wallCheck then ASZ_raycast(origin, zombie, mycfg.range) else center
				if hitPart then
					local t = track[zombie]
					if t and t.part == hitPart then
						t.count = t.count + 1
					else
						t = { part = hitPart, count = 1 }
						track[zombie] = t
					end
					if t.count >= L.autoShootZombie.STABILIZE_FRAMES then
						local s2 = ASZ_getShots(tool)
						if s2 == nil or s2 >= 1 then
							local char = lp.Character
							local modelRef = char and (char:FindFirstChild("Model") or char)
							local ts = workspace:GetServerTimeNow()
							pcall(function()
								remote:FireServer("Fire", modelRef, hitPart.Position, ts)
							end)
							t.count = 0
						end
					end
				else
					track[zombie] = nil
				end
			end
			for z in track do
				if not currentSet[z] or not z.Parent then
					track[z] = nil
				end
			end
		end
	end
	function L.autoShootZombie.start()
		if L.autoShootZombie.running then
			return
		end
		L.autoShootZombie.running = true
		L.autoShootZombie.hitTrack = {}
		L.autoShootZombie.tracked = nil
		if L.autoShootZombie.trackedConn then
			pcall(function()
				L.autoShootZombie.trackedConn:Disconnect()
			end)
			L.autoShootZombie.trackedConn = nil
		end
		task.spawn(ASZ_mainLoop)
	end
end
function L.autoShootZombie.stop()
	L.autoShootZombie.running = false
	L.autoShootZombie.hitTrack = {}
	if L.autoShootZombie.trackedConn then
		pcall(function()
			L.autoShootZombie.trackedConn:Disconnect()
		end)
		L.autoShootZombie.trackedConn = nil
	end
	L.autoShootZombie.tracked = nil
end
function L.autoShootZombie.refresh()
	local any = false
	for _, v in L.autoShootZombie.config do
		if v.enabled then
			any = true
			break
		end
	end
	if any then
		L.autoShootZombie.start()
	else
		L.autoShootZombie.stop()
	end
end
GunsShootGroup:AddCheckbox("OfficerAutoShootBomberToggle", { Text = "\u{81EA}\u{52A8}\u{5C04}\u{51FB}\u{81EA}\u{7206}", Default = false,
	["Callback"] = function(state)
		L.autoShootZombie.config.Bomber.enabled = state
		L.autoShootZombie.refresh()
	end
})
FeatureSlider(GunsShootGroup, "OfficerAutoShootBomberToggle", "OfficerShootBomberRange", { Text = "\u{81EA}\u{7206}\u{5C04}\u{51FB}\u{8DDD}\u{79BB}", Default = 300, Min = 10, Max = 500,
	Rounding = 0, Suffix = " \u{683C}",
	["Callback"] = function(v)
		L.autoShootZombie.config.Bomber.range = v
	end
})
GunsShootGroup:AddCheckbox("OfficerWallCheckBomberToggle", { Text = "\u{81EA}\u{7206}\u{5899}\u{4F53}\u{68C0}\u{6D4B}", Default = true,
	["Callback"] = function(v)
		L.autoShootZombie.config.Bomber.wallCheck = v
	end
})
GunsShootGroup:AddDivider()
GunsShootGroup:AddCheckbox("OfficerAutoShootCuirassierToggle", { Text = "\u{81EA}\u{52A8}\u{5C04}\u{51FB}\u{80F8}\u{7532}\u{9A91}\u{5175}", Default = false,
	["Callback"] = function(state)
		L.autoShootZombie.config.Cuirassier.enabled = state
		L.autoShootZombie.refresh()
	end
})
FeatureSlider(GunsShootGroup, "OfficerAutoShootCuirassierToggle", "OfficerShootCuirassierRange", { Text = "\u{80F8}\u{7532}\u{9A91}\u{5175}\u{5C04}\u{51FB}\u{8DDD}\u{79BB}", Default = 300, Min = 10,
	Max = 500, Rounding = 0, Suffix = " \u{683C}",
	["Callback"] = function(v)
		L.autoShootZombie.config.Cuirassier.range = v
	end
})
GunsShootGroup:AddCheckbox("OfficerWallCheckCuirassierToggle", { Text = "\u{80F8}\u{7532}\u{9A91}\u{5175}\u{5899}\u{4F53}\u{68C0}\u{6D4B}", Default = true,
	["Callback"] = function(v)
		L.autoShootZombie.config.Cuirassier.wallCheck = v
	end
})
GunsShootGroup:AddDivider()
GunsShootGroup:AddCheckbox("OfficerAutoShootRunnerToggle", { Text = "\u{81EA}\u{52A8}\u{5C04}\u{51FB}\u{7EA2}\u{773C}", Default = false,
	["Callback"] = function(state)
		L.autoShootZombie.config.Runner.enabled = state
		L.autoShootZombie.refresh()
	end
})
FeatureSlider(GunsShootGroup, "OfficerAutoShootRunnerToggle", "OfficerShootRunnerRange", { Text = "\u{7EA2}\u{773C}\u{5C04}\u{51FB}\u{8DDD}\u{79BB}", Default = 300, Min = 10, Max = 500,
	Rounding = 0, Suffix = " \u{683C}",
	["Callback"] = function(v)
		L.autoShootZombie.config.Runner.range = v
	end
})
GunsShootGroup:AddCheckbox("OfficerWallCheckRunnerToggle", { Text = "\u{7EA2}\u{773C}\u{5899}\u{4F53}\u{68C0}\u{6D4B}", Default = true,
	["Callback"] = function(v)
		L.autoShootZombie.config.Runner.wallCheck = v
	end
})
GunsShootGroup:AddDivider()
GunsShootGroup:AddCheckbox("OfficerAutoShootElectrocutionerToggle", { Text = "\u{81EA}\u{52A8}\u{5C04}\u{51FB}\u{65A7}\u{5934}", Default = false,
	["Callback"] = function(state)
		L.autoShootZombie.config.Electrocutioner.enabled = state
		L.autoShootZombie.refresh()
	end
})
FeatureSlider(GunsShootGroup, "OfficerAutoShootElectrocutionerToggle", "OfficerShootElectrocutionerRange", { Text = "\u{65A7}\u{5934}\u{5C04}\u{51FB}\u{8DDD}\u{79BB}", Default = 300, Min = 10, Max = 500,
	Rounding = 0, Suffix = " \u{683C}",
	["Callback"] = function(v)
		L.autoShootZombie.config.Electrocutioner.range = v
	end
})
GunsShootGroup:AddCheckbox("OfficerWallCheckElectrocutionerToggle", { Text = "\u{65A7}\u{5934}\u{5899}\u{4F53}\u{68C0}\u{6D4B}", Default = true,
	["Callback"] = function(v)
		L.autoShootZombie.config.Electrocutioner.wallCheck = v
	end
})
GunsShootGroup:AddDivider()
L.onCharacterAdded(function()
	task.wait(0.5)
	if L.autoShootZombie.running then
		L.autoShootZombie.hitTrack = {}
	end
end)
GunsReloadGroup:AddCheckbox("OfficerAutoReloadToggle", { Text = "\u{81EA}\u{52A8}\u{6362}\u{5F39}", Default = false,
	["Callback"] = function(v)
		if v then
			L.officer.autoReload.enable()
		else
			L.officer.autoReload.disable()
		end
	end
})
L.blackGun = L.blackGun or {}
L.blackGun.enabled = false
L.blackGun.showRadius = false
L.blackGun.radius = 8
L.blackGun.requireHeld = true
L.blackGun.wallCheck = true
L.blackGun.predictionEnabled = false
L.blackGun.shootThread = nil
L.blackGun.radiusConn = nil
L.blackGun.radiusVisuals = {}
L.blackGun._velHistory = {}
L.blackGun.RADIUS_Y_OFFSET = -1.5
L.blackGun.RING_COUNT = 24
L.blackGun.RING_SPHERE_SIZE = 0.7
L.blackGun.RING_COS = {}
L.blackGun.RING_SIN = {}
for i = 1, L.blackGun.RING_COUNT do
	local a = i / L.blackGun.RING_COUNT * 2 * math.pi
	L.blackGun.RING_COS[i] = math.cos(a)
	L.blackGun.RING_SIN[i] = math.sin(a)
end
L.blackGun.DIST_CORR = { { 0, 10, 1 }, { 11, 20, 1 }, { 21, 30, 1 }, { 31, 34, 1.02 }, { 35, 40, 1 }, { 41, 50, 1 },
	{ 51, 60, 1 }, { 61, 70, 1 }, { 71, 80, 1.03 }, { 81, 90, 1 }, { 91, 100, 1 }, { 101, 110, 1 },
	{ 111, 120, 1.02 }, { 121, 130, 1.02 }, { 131, 140, 1.02 }, { 141, 150, 1.02 }, { 151, 160, 1.03 },
	{ 161, 170, 1.03 }, { 171, 180, 1.03 }, { 181, 190, 1.03 }, { 191, 200, 1.03 }, { 201, 210, 1.03 },
	{ 211, 220, 1.03 }, { 221, 230, 1.03 }, { 231, 240, 1.03 }, { 241, 250, 1.03 }, { 251, 260, 1.04 },
	{ 261, 270, 1.04 }, { 271, 280, 1.04 }, { 281, 290, 1.04 }, { 291, 300, 1.04 }, { 301, 310, 1.04 },
	{ 311, 320, 1.04 }, { 321, 330, 1.04 }, { 331, 340, 1.04 }, { 341, 350, 1.04 }, { 351, 360, 1.05 },
	{ 361, 370, 1.05 }, { 371, 380, 1.05 }, { 381, 390, 1.05 }, { 391, 400, 1.05 }, { 401, 410, 1.05 },
	{ 411, 420, 1.05 }, { 421, 430, 1.05 }, { 431, 440, 1.05 }, { 441, 450, 1.05 }, { 451, 460, 1.05 },
	{ 461, 470, 1.05 }, { 471, 480, 1.05 }, { 481, 490, 1.05 }, { 491, 500, 1.05 }, { 501, 510, 1.06 },
	{ 511, 520, 1.06 }, { 521, 530, 1.06 }, { 531, 540, 1.06 }, { 541, 550, 1.06 }, { 551, 560, 1.06 },
	{ 561, 570, 1.06 }, { 571, 580, 1.06 }, { 581, 590, 1.06 }, { 591, 600, 1.06 }, { 601, 610, 1.06 },
	{ 611, 620, 1.06 }, { 621, 630, 1.06 }, { 631, 640, 1.06 }, { 641, 650, 1.06 }, { 651, 660, 1.07 },
	{ 661, 670, 1.07 }, { 671, 680, 1.07 }, { 681, 690, 1.07 }, { 691, 700, 1.07 }, { 701, 710, 1.07 },
	{ 711, 720, 1.07 }, { 721, 730, 1.07 }, { 731, 740, 1.07 }, { 741, 750, 1.07 }, { 751, 760, 1.07 },
	{ 761, 770, 1.07 }, { 771, 780, 1.07 }, { 781, 790, 1.07 }, { 791, 800, 1.07 }, { 801, 810, 1.08 },
	{ 811, 820, 1.08 }, { 821, 830, 1.08 }, { 831, 840, 1.08 }, { 841, 850, 1.08 }, { 851, 860, 1.08 },
	{ 861, 870, 1.08 }, { 871, 880, 1.08 }, { 881, 890, 1.08 }, { 891, 900, 1.08 }, { 901, 910, 1.08 },
	{ 911, 920, 1.08 }, { 921, 930, 1.08 }, { 931, 940, 1.08 }, { 941, 950, 1.08 }, { 951, 960, 1.08 },
	{ 961, 970, 1.08 }, { 971, 980, 1.08 }, { 981, 990, 1.08 }, { 991, 1000, 1.08 }
}
function L.blackGun.distCorrection(dist)
	local lo, hi = 1, #L.blackGun.DIST_CORR
	while lo <= hi do
		local mid = math.floor((lo + hi) / 2)
		local r = L.blackGun.DIST_CORR[mid]
		if dist < r[1] then
			hi = mid - 1
		elseif dist > r[2] then
			lo = mid + 1
		else
			return r[3]
		end
	end
	return 1
end
function L.blackGun.updateVelHist(z, currentVel)
	if not L.blackGun._velHistory[z] then
		L.blackGun._velHistory[z] = {}
	end
	local hist = L.blackGun._velHistory[z]
	table.insert(hist, currentVel)
	if #hist > 8 then
		table.remove(hist, 1)
	end
	local avgVel = Vector3.new()
	local totalWeight = 0
	for i = 1, #hist do
		local weight = i / #hist
		avgVel = avgVel + hist[i] * weight
		totalWeight = totalWeight + weight
	end
	if totalWeight > 0 then
		avgVel = avgVel / totalWeight
	end
	local dirChange = 0
	if #hist >= 2 then
		local lastDir = hist[#hist - 1].Unit
		local dot = lastDir:Dot(hist[#hist].Unit)
		dirChange = 1 - mathAbs(dot)
	end
	local speedChange = 0
	if #hist >= 2 then
		local lastSpeed = hist[#hist - 1].Magnitude
		local currSpeed = hist[#hist].Magnitude
		if lastSpeed > 0.1 then
			speedChange = mathAbs(currSpeed - lastSpeed) / lastSpeed
		end
	end
	return avgVel, dirChange, speedChange
end
function L.blackGun.getPredictedPos(z, aimPart, originPos)
	local aimPos = aimPart.Position
	local bulletSpeed = L.sharedGetCurrentBulletSpeed()
	if not bulletSpeed or bulletSpeed <= 0 then
		return aimPos
	end
	local dist = (aimPos - originPos).Magnitude
	local ping = L.sharedGetPing()
	local pingDelay = (ping or 0) / 1000
	local rootPart = z:FindFirstChild("HumanoidRootPart")
	if not rootPart then
		return aimPos
	end
	local currentVel = rootPart.AssemblyLinearVelocity
	if not currentVel or currentVel.Magnitude <= 0.3 then
		return aimPos
	end
	local avgVel, dirChange, speedChange = L.blackGun.updateVelHist(z, currentVel)
	local distCorr = L.blackGun.distCorrection(dist)
	local penalty = mathMin(1, dirChange * 0.8 + speedChange * 0.4)
	local adaptiveCoeff = 1.2 * (1 - penalty * 0.6)
	if dirChange > 0.15 then
		local turnSuppress = mathMin(1, (dirChange - 0.15) / 0.5)
		adaptiveCoeff = adaptiveCoeff * (1 - turnSuppress * 0.75)
	end
	local totalDelay = dist / bulletSpeed + pingDelay
	local horizontalVel = v3new(avgVel.X, 0, avgVel.Z)
	local predictedOffset = horizontalVel * totalDelay * adaptiveCoeff * distCorr
	local maxOffset = mathMin(20, dist * 0.1) * distCorr
	if predictedOffset.Magnitude > maxOffset then
		predictedOffset = predictedOffset.Unit * maxOffset
	end
	local vertVel = avgVel.Y
	local verticalOffset = 0
	if vertVel < -1 then
		verticalOffset = -(0.5 * workspace.Gravity * totalDelay * totalDelay * 0.35)
	elseif vertVel > 2 then
		verticalOffset = mathMin(vertVel * totalDelay * 0.08, 1.5)
	end
	local vertClamp = mathMax(1.5, dist * 0.025)
	if verticalOffset > vertClamp then
		verticalOffset = vertClamp
	elseif verticalOffset < -vertClamp then
		verticalOffset = -vertClamp
	end
	return aimPos + predictedOffset + v3new(0, verticalOffset, 0)
end
function L.blackGun.isBarrel(z)
	if not z or not z:IsA("Model") then
		return false
	end
	return z:GetAttribute("Type") == "Barrel" or z:FindFirstChild("Barrel") ~= nil
end
function L.blackGun.isGun(tool)
	if not tool or not tool:IsA("Tool") then
		return false
	end
	if tool.Name == "Pauly Gun" then
		return false
	end
	local anims = tool:FindFirstChild("Animations")
	if not anims then
		return false
	end
	return anims:FindFirstChild("Aim") ~= nil or anims:FindFirstChild("Aiming") ~= nil
end
function L.blackGun.getShots(tool)
	if not tool then
		return 0
	end
	local s = tool:FindFirstChild("ShotsLoaded")
	local sValRef = s
	if s then
		sValRef = s:IsA("IntValue") or s:IsA("NumberValue")
	end
	if sValRef then
		return s.Value
	end
	local wsPlayers = workspace:FindFirstChild("Players")
	if wsPlayers then
		local pf = wsPlayers:FindFirstChild(LocalPlayer.Name)
		if pf then
			local tf = pf:FindFirstChild(tool.Name)
			if tf then
				local s2 = tf:FindFirstChild("ShotsLoaded")
				local s2ValVal = s2
				if s2 then
					s2ValVal = s2:IsA("IntValue") or s2:IsA("NumberValue")
				end
				if s2ValVal then
					return s2.Value
				end
			end
		end
	end
	return 0
end
function L.blackGun.getRemote(tool)
	if not tool then
		return nil
	end
	local r = tool:FindFirstChild("RemoteEvent")
	if r then
		return r
	end
	local wsPlayers = workspace:FindFirstChild("Players")
	if wsPlayers then
		local pf = wsPlayers:FindFirstChild(LocalPlayer.Name)
		if pf then
			local tf = pf:FindFirstChild(tool.Name)
			if tf then
				return tf:FindFirstChild("RemoteEvent")
			end
		end
	end
	return nil
end
function L.blackGun.getAvailableGun()
	local char = LocalPlayer.Character
	if not char then
		return nil
	end
	if L.blackGun.requireHeld then
		local t = char:FindFirstChildOfClass("Tool")
		if t and L.blackGun.isGun(t) and L.blackGun.getShots(t) > 0 then
			return t
		end
		return nil
	end
	local backpack = LocalPlayer:FindFirstChild("Backpack")
	if backpack then
		for _, t in backpack:GetChildren() do
			if t:IsA("Tool") and L.blackGun.isGun(t) and L.blackGun.getShots(t) > 0 then
				return t
			end
		end
	end
	for _, t in char:GetChildren() do
		if t:IsA("Tool") and L.blackGun.isGun(t) and L.blackGun.getShots(t) > 0 then
			return t
		end
	end
	return nil
end
function L.blackGun.hasClearShot(origin, zombie, maxRange)
	return L.raycastZombiePart(origin, zombie, maxRange) ~= nil
end
function L.blackGun.hasPlayerInRadius(zRoot, radiusSq)
	for _, pl in Players:GetPlayers() do
		if pl ~= LocalPlayer and pl.Character then
			local plRoot = pl.Character:FindFirstChild("HumanoidRootPart")
			if plRoot then
				local d = plRoot.Position - zRoot.Position
				if d.X * d.X + d.Y * d.Y + d.Z * d.Z <= radiusSq then
					return true
				end
			end
		end
	end
	return false
end
function L.blackGun.createRing()
	local folder = New("Folder", { Name = "BlackGunRing" }, workspace)
	local spheres = {}
	for i = 1, L.blackGun.RING_COUNT do
		local s = New("Part", { Name = "RingSphere", Shape = Enum.PartType.Ball,
			Size = Vector3.new(L.blackGun.RING_SPHERE_SIZE, L.blackGun.RING_SPHERE_SIZE, L.blackGun.RING_SPHERE_SIZE),
			Color = Color3.fromRGB(0, 255, 0), Material = Enum.Material.Neon, Transparency = 0.15,
			Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false
		}, folder)
		spheres[i] = s
	end
	return { folder = folder, spheres = spheres }
end
function L.blackGun.clearRadiusVisuals()
	for _, data in L.blackGun.radiusVisuals do
		if data and data.folder and data.folder.Parent then
			data.folder:Destroy()
		end
	end
	L.blackGun.radiusVisuals = {}
end
function L.blackGun.updateRadiusVisuals()
	if not L.blackGun.showRadius then
		if next(L.blackGun.radiusVisuals) ~= nil then
			L.blackGun.clearRadiusVisuals()
		end
		return
	end
	local radius = L.blackGun.radius
	local radiusSq = radius * radius
	local zombiesFolder = workspace:FindFirstChild("Zombies")
	if not zombiesFolder then
		L.blackGun.clearRadiusVisuals()
		return
	end
	for z, data in L.blackGun.radiusVisuals do
		if not z.Parent or not L.blackGun.isBarrel(z) then
			if data and data.folder and data.folder.Parent then
				data.folder:Destroy()
			end
			L.blackGun.radiusVisuals[z] = nil
		end
	end
	for _, z in zombiesFolder:GetChildren() do
		if not (z:IsA("Model") and L.blackGun.isBarrel(z)) then
			continue
		end
		local zVal = z:FindFirstChild("HumanoidRootPart") or z:FindFirstChild("Torso")
		local zRoot = zVal
		if not zVal then
			continue
		end
		local data = L.blackGun.radiusVisuals[z]
		local dataOk = not data or not data.folder
		if dataOk or not data.folder.Parent then
			data = L.blackGun.createRing()
			L.blackGun.radiusVisuals[z] = data
		end
		if data then
			local hasPlayer = L.blackGun.hasPlayerInRadius(zRoot, radiusSq)
			local color = hasPlayer and Color3.fromRGB(255, 50, 50) or Color3.fromRGB(0, 255, 0)
			local basePos = zRoot.Position + Vector3.new(0, L.blackGun.RADIUS_Y_OFFSET, 0)
			for i = 1, L.blackGun.RING_COUNT do
				local sphere = data.spheres[i]
				if sphere and sphere.Parent then
					local x = L.blackGun.RING_COS[i] * radius
					local zz = L.blackGun.RING_SIN[i] * radius
					sphere.Position = basePos + Vector3.new(x, 0, zz)
					if sphere.Color ~= color then
						sphere.Color = color
					end
				end
			end
		end
	end
end
function L.blackGun.shootLoop()
	while L.blackGun.enabled do
		task.wait(0.05)
		if not L.blackGun.enabled then
			break
		end
		local char = LocalPlayer.Character
		if not char then
			continue
		end
		local charValVal = char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
		local head = charValVal
		if not charValVal then
			continue
		end
		local tool = L.blackGun.getAvailableGun()
		if not tool then
			continue
		end
		local remote = L.blackGun.getRemote(tool)
		if not remote then
			continue
		end
		local radius = L.blackGun.radius
		local radiusSq = radius * radius
		local zombiesFolder = workspace:FindFirstChild("Zombies")
		if not zombiesFolder then
			continue
		end
		local fired = false
		for _, z in zombiesFolder:GetChildren() do
			if fired then
				break
			end
			if not (z:IsA("Model") and L.blackGun.isBarrel(z)) then
				continue
			end
			local zValVal = z:FindFirstChild("HumanoidRootPart") or z:FindFirstChild("Torso")
			local zRoot = zValVal
			local zHead = z:FindFirstChild("Head")
			if zValVal and zHead and L.blackGun.hasPlayerInRadius(zRoot, radiusSq) then
				local firePos = zHead.Position
				if L.blackGun.predictionEnabled then
					firePos = L.blackGun.getPredictedPos(z, zHead, head.Position)
				end
				local canFire = true
				if L.blackGun.wallCheck and not L.blackGun.hasClearShot(head.Position, z, 200) then
					canFire = false
				end
				if canFire then
					local charModel = char:FindFirstChild("Model") or char
					local ts = workspace:GetServerTimeNow()
					pcall(function()
						remote:FireServer("Fire", charModel, firePos, ts)
					end)
					fired = true
				end
			end
		end
	end
end
function L.blackGun.start()
	if L.blackGun.shootThread then
		return
	end
	L.blackGun.enabled = true
	L.blackGun.shootThread = task.spawn(L.blackGun.shootLoop)
end
function L.blackGun.stop()
	L.blackGun.enabled = false
	if L.blackGun.shootThread then
		task.cancel(L.blackGun.shootThread)
		L.blackGun.shootThread = nil
	end
end
function L.blackGun.startRadiusVisuals()
	if L.blackGun.radiusConn then
		return
	end
	L.blackGun.updateRadiusVisuals()
	L.blackGun.radiusConn = L.track(RunService.Heartbeat:Connect(L.blackGun.updateRadiusVisuals))
end
function L.blackGun.stopRadiusVisuals()
	if L.blackGun.radiusConn then
		L.blackGun.radiusConn:Disconnect()
		L.blackGun.radiusConn = nil
	end
	L.blackGun.clearRadiusVisuals()
end
function L.blackGun.ensureRunning()
	if L.blackGun.showRadius and not L.blackGun.radiusConn then
		L.blackGun.startRadiusVisuals()
	end
	if L.blackGun.enabled and not L.blackGun.shootThread then
		L.blackGun.start()
	end
end
L.onCharacterAdded(function()
	task.wait(0.5)
	L.blackGun.ensureRunning()
end)
L.blackGunGroup = Tabs.Guns:AddGroupbox({ Side = "Right", Name = "\u{81EA}\u{52A8}\u{9ED1}\u{67AA}", IconName = "crosshair",
	Description = "\u{81EA}\u{52A8}\u{5C04}\u{51FB}\u{81EA}\u{7206}"
})
L.blackGunGroup:AddCheckbox("BlackGunToggle", { Text = "\u{81EA}\u{52A8}\u{9ED1}\u{67AA}", Default = false,
	["Callback"] = function(v)
		if v then
			L.blackGun.start()
		else
			L.blackGun.stop()
		end
	end
})
FeatureSlider(L.blackGunGroup, "BlackGunToggle", "BlackGunRadius", { Text = "\u{68C0}\u{6D4B}\u{534A}\u{5F84}", Default = 8, Min = 5, Max = 15, Rounding = 0,
	Suffix = " \u{683C}",
	["Callback"] = function(v)
		L.blackGun.radius = v
	end
})
L.blackGunGroup:AddCheckbox("BlackGunRadiusVisualToggle", { Text = "\u{534A}\u{5F84}\u{53EF}\u{89C6}\u{5316}", Default = false,
	["Callback"] = function(v)
		L.blackGun.showRadius = v
		if v then
			L.blackGun.startRadiusVisuals()
		else
			L.blackGun.stopRadiusVisuals()
		end
	end
})
L.blackGunGroup:AddCheckbox("BlackGunRequireHeldToggle", { Text = "\u{6301}\u{67AA}\u{5C04}\u{51FB}", Default = true,
	["Callback"] = function(v)
		L.blackGun.requireHeld = v
	end
})
L.blackGunGroup:AddCheckbox("BlackGunWallCheckToggle", { Text = "\u{5899}\u{4F53}\u{68C0}\u{6D4B}", Default = true,
	["Callback"] = function(v)
		L.blackGun.wallCheck = v
	end
})
L.blackGunGroup:AddCheckbox("BlackGunPredictionToggle", { Text = "\u{9884}\u{5224}\u{5C04}\u{51FB}", Default = false,
	["Callback"] = function(v)
		L.blackGun.predictionEnabled = v
	end
})
L.officer = L.officer or {}
L.officer.autoHolster = { enabled = false, isHolstering = false, monitoredTools = {} }
L.officer.autoHolster.isGun = L.sharedIsGun
L.officer.autoHolster.getShotsLoaded = L.sharedGetShotsLoaded
function L.officer.autoHolster.holsterAndReequip(tool)
	if not L.officer.autoHolster.enabled then
		return
	end
	if L.officer.autoHolster.isHolstering then
		return
	end
	if not tool or not tool.Parent then
		return
	end
	L.officer.autoHolster.isHolstering = true
	task.spawn(function()
		local char = LocalPlayer.Character
		local backpack = LocalPlayer:FindFirstChild("Backpack")
		if char and backpack and tool and tool.Parent == char then
			tool.Parent = backpack
			task.wait(0.05)
			if tool and tool.Parent == backpack then
				tool.Parent = char
			end
		end
		task.wait(0.05)
		L.officer.autoHolster.isHolstering = false
	end)
end
function L.officer.autoHolster.watchTool(tool)
	if not tool or not L.officer.autoHolster.isGun(tool) then
		return
	end
	if L.officer.autoHolster.monitoredTools[tool] then
		return
	end
	local shotsObj = findShotsObject(tool)
	if not shotsObj then
		return
	end
	local shotConn = L.track(shotsObj.Changed:Connect(function() end))
	trackToolLifetime(L.officer.autoHolster, tool, shotConn)
end
function L.officer.autoHolster.scanAllTools()
	scanGuns(L.officer.autoHolster)
end
function L.officer.autoHolster.hookCharacter(char)
	if L.officer.autoHolster.characterConn then
		L.officer.autoHolster.characterConn:Disconnect()
		L.officer.autoHolster.characterConn = nil
	end
	local charValRef = char or LocalPlayer.Character
	char = charValRef
	if charValRef then
		L.officer.autoHolster.characterConn = L.track(char.ChildAdded:Connect(function(child)
			if child:IsA("Tool") and L.officer.autoHolster.isGun(child) then
				task.wait(0.1)
				if L.officer.autoHolster.enabled then
					L.officer.autoHolster.watchTool(child)
				end
			end
		end))
	end
end
function L.officer.autoHolster.start()
	if L.officer.autoHolster.enabled then
		return
	end
	L.officer.autoHolster.enabled = true
	L.officer.autoHolster.scanAllTools()
	if L.officer.autoHolster.backpackConn then
		L.officer.autoHolster.backpackConn:Disconnect()
	end
	local function hookBackpack()
		local backpack = LocalPlayer:FindFirstChild("Backpack")
		if not backpack then
			return false
		end
		if L.officer.autoHolster.backpackConn then
			L.officer.autoHolster.backpackConn:Disconnect()
		end
		L.officer.autoHolster.backpackConn = L.track(backpack.ChildAdded:Connect(function(child)
			if child:IsA("Tool") and L.officer.autoHolster.isGun(child) then
				task.wait(0.1)
				if L.officer.autoHolster.enabled then
					L.officer.autoHolster.watchTool(child)
				end
			end
		end))
		return true
	end
	if not hookBackpack() then
		task.spawn(function()
			while L.officer.autoHolster.enabled and not L.officer.autoHolster.backpackConn do
				task.wait(0.5)
				hookBackpack()
			end
		end)
	end
	L.officer.autoHolster.hookCharacter()
end
function L.officer.autoHolster.stop()
	L.officer.autoHolster.enabled = false
	for _, conn in L.officer.autoHolster.monitoredTools do
		if conn then
			conn:Disconnect()
		end
	end
	L.officer.autoHolster.monitoredTools = {}
	if L.officer.autoHolster.backpackConn then
		L.officer.autoHolster.backpackConn:Disconnect()
		L.officer.autoHolster.backpackConn = nil
	end
	if L.officer.autoHolster.characterConn then
		L.officer.autoHolster.characterConn:Disconnect()
		L.officer.autoHolster.characterConn = nil
	end
end
do
	if not L.SilentAim then
		L.SilentAim = {}
	end
	local SA = L.SilentAim
	SA.Enabled = false
	SA.SilentAimSelectedTypes = {}
	SA.SilentAimEnabledTypes = {}
	SA.SilentAimZombieTypes = { "Bomber", "Cuirassier", "Runner", "Zapper", "Igniter", "Shambler" }
	SA.SILENT_AIM_USE_FOV = false
	SA.SILENT_AIM_SHOW_FOV = false
	SA.SILENT_AIM_MOBILE_FOV = false
	SA.SILENT_AIM_FOV_SIZE = 50
	SA.SilentAimCurrentTarget = nil
	SA.SilentAimCurrentModel = nil
	SA.SilentAimUpdateConn = nil
	SA.oldFire = nil
	SA.CHECK_WALLS = true
	SA.MAX_TARGET_RANGE = 200
	SA.PREDICTION_ENABLED = true
	SA.aimPart = "Head"
	SA.device = "PC"
	SA.prediction = false
	SA._velHistory = {}
	SA.CachedPing = 0
	SA.LastPingSample = 0
	SA.SCAN_INTERVAL = 0.12
	SA._lastEnum = 0
	SA._enumZombies = nil
	SA._enumHeadless = nil
	SA._headlessConn = nil
	SA.indicatorData = nil
	SA.indicatorPart = nil
	for _, t in SA.SilentAimZombieTypes do
		SA.SilentAimEnabledTypes[t] = false
	end
	local function getCurrentBulletSpeed()
		return L.sharedGetCurrentBulletSpeed()
	end
	local function getPing()
		return L.sharedGetPing()
	end
	function SA.fovAnchor()
		local cam = workspace.CurrentCamera
		if SA.device ~= "Mobile" then
			local m = UserInputService:GetMouseLocation()
			return v2new(m.X, m.Y)
		end
		local vs = cam and cam.ViewportSize or v2new(0, 0)
		return v2new(vs.X / 2, vs.Y / 2)
	end
	function SA.isWorldPosInSilentAimFov(worldPos)
		local cam = workspace.CurrentCamera
		if not cam then
			return false
		end
		local sp, onScreen = cam:WorldToViewportPoint(worldPos)
		if not onScreen then
			return false
		end
		local a = SA.fovAnchor()
		local dx = sp.X - a.X
		local dy = sp.Y - a.Y
		local r = SA.SILENT_AIM_FOV_SIZE
		return dx * dx + dy * dy <= r * r
	end
	function SA.UpdateSilentAimFovCircle()
		local cam = workspace.CurrentCamera
		if not SA.SILENT_AIM_SHOW_FOV then
			if SA.fovCircleConn then
				SA.fovCircleConn:Disconnect()
				SA.fovCircleConn = nil
			end
			if SA.fovCircleDrawing then
				SA.fovCircleDrawing:Remove()
				SA.fovCircleDrawing = nil
			end
			return
		end
		if not cam or type(Drawing) ~= "table" then
			return
		end
		if not SA.fovCircleDrawing then
			SA.fovCircleDrawing = Drawing.new("Circle")
			SA.fovCircleDrawing.Thickness = 1.5
			SA.fovCircleDrawing.NumSides = 64
			SA.fovCircleDrawing.Filled = false
			SA.fovCircleDrawing.Color = c3rgb(255, 255, 255)
			SA.fovCircleDrawing.Visible = true
		end
		if not SA.fovCircleConn then
			SA.fovCircleConn = L.track(RunService.Heartbeat:Connect(function()
				SA.updateFovCirclePos()
			end))
		end
	end
	function SA.updateFovCirclePos()
		local cam = workspace.CurrentCamera
		if not cam or not SA.fovCircleDrawing then
			return
		end
		SA.fovCircleDrawing.Radius = SA.SILENT_AIM_FOV_SIZE
		SA.fovCircleDrawing.Position = SA.fovAnchor()
	end
	local _zombieTypeCache = setmetatable({}, { __mode = "k" })
	local ZOMBIE_TYPE_TTL = 0.3
	local function _computeZombieTypeRaw(model)


		if type(L.getZombieTypeKey) ~= "function" then
			return "Shambler"
		end
		local key = L.getZombieTypeKey(model)
		if key == "Barrel" then
			return "Bomber"
		end
		if key == "FTorso" then
			return "Igniter"
		end
		if key == "Sword" then
			return "Cuirassier"
		end
		if key == "Sapper" or key == "Axe" then
			return "Zapper"
		end
		if key == "Runner" or key == "Eye" then
			return "Runner"
		end

		if key == "Normal" and model.Parent and model.Parent.Name == "Slim"
			and model.Parent.Parent and model.Parent.Parent.Name == "Zombies" then
			return "Cuirassier"
		end
		return "Shambler"
	end
	local function GetZombieTypeFromModel(model)
		if not model or not model:IsA("Model") then
			return nil
		end
		local now = tick_()
		local c = _zombieTypeCache[model]
		if c and now - c.t < ZOMBIE_TYPE_TTL then
			return c.v
		end
		local v = _computeZombieTypeRaw(model)
		_zombieTypeCache[model] = { t = now, v = v }
		return v
	end
	local function getWallCheckOrigin()
		if LocalPlayer.Character and LocalPlayer.Character.Parent then
			local head = LocalPlayer.Character:FindFirstChild("Head")
			if head and head:IsA("BasePart") then
				return head.Position
			end
		end
		local cam = workspace.CurrentCamera
		return cam and cam.CFrame.Position or nil
	end
	local _baseIgnoreCache = {}
	local _baseIgnoreTime = 0
	local BASE_IGNORE_TTL = 0.2
	local function buildBaseIgnore()
		local now = tick_()
		if now - _baseIgnoreTime < BASE_IGNORE_TTL and #_baseIgnoreCache > 0 then
			return _baseIgnoreCache
		end
		_baseIgnoreTime = now
		local baseIgnore = _baseIgnoreCache
		local n = 0
		for _, pl in Players:GetPlayers() do
			local ch = pl.Character
			if ch and ch:IsA("Model") then
				n = n + 1
				baseIgnore[n] = ch
			end
		end
		local camFolderInst = workspace:FindFirstChild("Camera")
		if camFolderInst then
			for _, d in camFolderInst:GetDescendants() do
				if d and d:IsA("Model") and d.Name == "m_Zombie" then
					n = n + 1
					baseIgnore[n] = d
				end
			end
		end
		for i = n + 1, #baseIgnore do
			baseIgnore[i] = nil
		end
		return baseIgnore
	end
	local WALL_CHECK_TRANSPARENCY_THRESHOLD = 0.95
	local WALL_CHECK_SAMPLE_AXIS_SCALE = 0.35
	local WALL_CHECK_MIN_SAMPLE_OFFSET = 0.4
	local WALL_CHECK_MAX_SAMPLE_OFFSET = 2.75
	local WALL_CHECK_REQUIRED_CLEAR_RATIO = 0.6
	local EPS = 0.0001
	local function getWallCheckSamplePositions(part, aimPosOverride)
		if not part or not part.Parent then
			return {}
		end
		return L.getWallCheckSamplePositions(part, aimPosOverride, WALL_CHECK_SAMPLE_AXIS_SCALE,
			WALL_CHECK_MIN_SAMPLE_OFFSET, WALL_CHECK_MAX_SAMPLE_OFFSET)
	end
	local function isObstructedBetweenIterative(origin, targetPos, targetModel, baseIgnore)
		if not SA.CHECK_WALLS or not targetPos then
			return false
		end
		local actualOrigin = origin
		if LocalPlayer.Character then
			local head = LocalPlayer.Character:FindFirstChild("Head")
			if head and head:IsA("BasePart") then
				actualOrigin = head.Position
			end
		end
		if not actualOrigin then
			return false
		end
		local filter = {}
		if baseIgnore then
			for i = 1, #baseIgnore do
				filter[#filter + 1] = baseIgnore[i]
			end
		end
		if LocalPlayer.Character then
			filter[#filter + 1] = LocalPlayer.Character
		end
		local blocking = L.raycastIterative(actualOrigin, targetPos, filter, function(hit)
			if targetModel and hit:IsDescendantOf(targetModel) then
				return "skip"
			end
			local isBase = hit:IsA("BasePart")
			local transparency = isBase and hit.Transparency or 0
			local canCollide = isBase and hit.CanCollide
			local nonBlocking = isBase and (not canCollide or transparency >= WALL_CHECK_TRANSPARENCY_THRESHOLD)
			local ancestor = hit
			while ancestor and ancestor.Parent do
				if ancestor:IsA("Model") and ancestor.Name == "m_Zombie" then
					nonBlocking = true
					break
				end
				ancestor = ancestor.Parent
			end
			for _, pl in Players:GetPlayers() do
				local ch = pl.Character
				if ch and hit:IsDescendantOf(ch) then
					nonBlocking = true
					break
				end
			end
			return nonBlocking and "skip" or "block"
		end, 16)
		return blocking ~= nil
	end
	local function hasClearShotOnPart(originPos, aimPart, targetModel, baseIgnore, aimPosOverride)
		if not SA.CHECK_WALLS then
			return true
		end
		if not originPos or not aimPart or not aimPart.Parent then
			return false
		end
		local samples = getWallCheckSamplePositions(aimPart, aimPosOverride)
		if #samples == 0 then
			return false
		end
		local required = mathMax(1, mathCeil(#samples * WALL_CHECK_REQUIRED_CLEAR_RATIO))
		local clear = 0
		for _, sample in samples do
			if isObstructedBetweenIterative(originPos, sample, targetModel, baseIgnore) then
				continue
			end
			clear = clear + 1
			if clear >= required then
				return true
			end
		end
		return false
	end
	local function isZombieSpawning(model)
		if not model then
			return false
		end
		local state = model:FindFirstChild("State")
		if state and state:IsA("StringValue") and state.Value == "Spawn" then
			return true
		end
		local agent = model:FindFirstChild("Agent")
		if agent then
			local agentState = agent:FindFirstChild("State")
			if agentState and agentState:IsA("StringValue") and agentState.Value == "Spawn" then
				return true
			end
		end
		return false
	end
	local _aimPartCache = setmetatable({}, { __mode = "k" })
	local AIM_PART_TTL = 0.3
	local function _computeAimPartRaw(zombie)
		if SA.aimPart == "Torso" then
			local torso = zombie:FindFirstChild("Torso") or zombie:FindFirstChild("UpperTorso") or zombie:FindFirstChild("HumanoidRootPart")
			if torso then return torso end
			local head = zombie:FindFirstChild("Head", true)
			if head then return head end
			return zombie.PrimaryPart
		end
		local head = zombie:FindFirstChild("Head", true)
		if head then
			return head
		end
		local zombieValLocal = zombie:FindFirstChild("Torso") or zombie:FindFirstChild("UpperTorso")
		local tmp2 = zombieValLocal or zombie:FindFirstChild("HumanoidRootPart")
		local torso = tmp2
		if tmp2 then
			return torso
		end
		local barrel = zombie:FindFirstChild("Barrel", true)
		if barrel then
			return barrel
		end
		return zombie.PrimaryPart
	end
	local function findBestAimPart(zombie)
		if not zombie or not zombie.Parent then
			return nil
		end
		local now = tick_()
		local c = _aimPartCache[zombie]
		if c and now - c.t < AIM_PART_TTL then
			local p = c.v
			if p and p.Parent then
				return p
			end
		end
		local v = _computeAimPartRaw(zombie)
		_aimPartCache[zombie] = { t = now, v = v }
		return v
	end
	local function getAimPosition(part)
		if not part or not part.Parent then
			return nil
		end
		return part.Position
	end
	function SA.updateIndicator(aimPos, hasTarget)
		if not aimPos then
			L.teardownAimVisual(SA)
			return
		end
		L.ensureAimAnchor(SA, "SilentAimIndicatorAnchor")
		SA.indicatorPart.Position = aimPos
		local sAOk = not SA.indicatorData or not SA.indicatorData.billboard
		if sAOk or not SA.indicatorData.billboard.Parent then
			local bill, container, outer, outerStroke, inner, innerStroke = L.buildAimBillboard(SA)
			SA.indicatorData = { billboard = bill, container = container, outer = outer, outerStroke = outerStroke, inner = inner,
				innerStroke = innerStroke, hasTarget = false
			}
			task.spawn(function()
				while not L.Unloaded and SA.indicatorData and SA.indicatorData.billboard and SA.indicatorData.billboard.Parent do
					local target = SA.indicatorData.hasTarget
					local breath = (math.sin(tick_() * 4) + 1) / 2 * 0.2 + 0.15
					local breath2 = (math.sin(tick_() * 4 + 0.5) + 1) / 2 * 0.25 + 0.2
					if target then
						local g = 0.7 + (math.sin(tick_() * 2) + 1) / 2 * 0.3
						local color = c3rgb(0, mathFloor(g * 255), 80)
						if SA.indicatorData.outerStroke then
							SA.indicatorData.outerStroke.Color = color
							SA.indicatorData.outerStroke.Transparency = breath
						end
						if SA.indicatorData.innerStroke then
							SA.indicatorData.innerStroke.Color = color
							SA.indicatorData.innerStroke.Transparency = breath2
						end
					else
						local white = c3rgb(255, 255, 255)
						if SA.indicatorData.outerStroke then
							SA.indicatorData.outerStroke.Color = white
							SA.indicatorData.outerStroke.Transparency = breath
						end
						if SA.indicatorData.innerStroke then
							SA.indicatorData.innerStroke.Color = white
							SA.indicatorData.innerStroke.Transparency = breath2
						end
					end
					task.wait(0.02)
				end
			end)
		else
			if SA.indicatorData.billboard.Adornee ~= SA.indicatorPart then
				SA.indicatorData.billboard.Adornee = SA.indicatorPart
			end
			SA.indicatorData.hasTarget = hasTarget
		end
	end
	function SA.hideIndicator()
		L.teardownAimVisual(SA)
	end

	local function getPingLeadSeconds()
		local now = tick_()
		if now - SA.LastPingSample >= 1 then
			SA.LastPingSample = now
			local ok, value = pcall(function()
				return LocalPlayer:GetNetworkPing()
			end)
			if ok and typeof(value) == "number" then
				if value > 1 then
					value = value / 1000
				end
				SA.CachedPing = mathClamp(value, 0, 0.4)
			else
				local ok2, ping = pcall(function()
					return DataPing:GetValue()
				end)
				if ok2 and typeof(ping) == "number" then
					SA.CachedPing = mathClamp(ping / 1000, 0, 0.4)
				end
			end
		end
		return SA.CachedPing
	end
	local function saPvpLead(model, baseAnchor, dist)
		local root = model and model:FindFirstChild("HumanoidRootPart")
		if not root then return baseAnchor end
		local now = tick_()
		local hist = SA._velHistory[model]
		local curPos = root.Position
		if not hist or type(hist) ~= "table" then
			hist = { samples = {}, vel = v3new(0, 0, 0) }
			SA._velHistory[model] = hist
		end
		local samples = hist.samples
		samples[#samples + 1] = { p = curPos, t = now }
		while #samples > 4 do
			table.remove(samples, 1)
		end
		local modelVel = hist.vel
		if #samples >= 2 then
			local prevS = samples[#samples - 1]
			local newS = samples[#samples]
			local dt = newS.t - prevS.t
			if dt >= 0.01 and dt <= 0.2 then
				local inst = (newS.p - prevS.p) / dt
				if inst.Magnitude <= 240 then
					if inst.Magnitude < 3 then
						inst = v3new(0, 0, 0)
					end
					modelVel = modelVel:Lerp(inst, 0.35)
				end
			end
		end
		if modelVel.Magnitude < 1 then
			modelVel = v3new(0, 0, 0)
		end
		hist.vel = modelVel
		if modelVel.Magnitude <= 0.1 then return baseAnchor end
		local hVel = v3new(modelVel.X, 0, modelVel.Z)
		local totalDelay = getPingLeadSeconds() + dist / 1200
		local coeff = 1.4
		local distMul
		if dist <= 30 then distMul = 0.78
		elseif dist <= 60 then distMul = 1
		elseif dist < 70 then distMul = 1.08
		elseif dist < 100 then distMul = 1.18
		elseif dist < 170 then distMul = 1.36
		else distMul = 1.42 end
		local offset = hVel * totalDelay * coeff * distMul
		local pvpCap, pvpRatio = 44, 0.22
		if dist >= 200 then pvpCap, pvpRatio = 56, 0.26
		elseif dist >= 150 then pvpCap, pvpRatio = 54, 0.25
		elseif dist >= 100 then pvpCap, pvpRatio = 49, 0.235 end
		local maxOffset = mathMin(pvpCap, dist * pvpRatio)
		if offset.Magnitude > maxOffset then
			offset = offset.Unit * maxOffset
		end
		return baseAnchor + offset
	end
	local function predictAimPos(aimPos, origin, model, d)
		if SA.prediction then
			return saPvpLead(model, aimPos, d)
		end
		if not SA.PREDICTION_ENABLED then
			return aimPos
		end
		local root = model and model:FindFirstChild("HumanoidRootPart")
		if not root then
			return aimPos
		end
		local vel = root.AssemblyLinearVelocity
		if vel.Magnitude <= 0.05 then
			return aimPos
		end
		return aimPos + vel * (getPingLeadSeconds() * 0.5)
	end
	function SA.StartSilentAimLoop()
		if SA.SilentAimUpdateConn then
			return
		end
		if not SA._headlessConn then
			SA._enumHeadless = SA._enumHeadless or {}
			local models = L.getInstancesOfClass("Model")
			if models then
				for model in models do
					if L.isHeadlessModel(model) then
						table.insert(SA._enumHeadless, model)
					end
				end
			end
			SA._headlessConn = L.track(workspace.DescendantAdded:Connect(function(d)
				if d:IsA("Model") and L.isHeadlessModel(d) then
					local hl = SA._enumHeadless
					if hl then
						for _, m in hl do
							if m == d then
								return
							end
						end
						table.insert(hl, d)
					end
				end
			end))
		end
		SA.SilentAimUpdateConn = L.track(RunService.Heartbeat:Connect(function()
			if not getgenv()._canRun("thr_silentAim", 0.05) then
				return
			end
			if not (SA.Enabled and #SA.SilentAimSelectedTypes > 0) then
				SA.SilentAimCurrentTarget = nil
				SA.SilentAimCurrentModel = nil
				SA.hideIndicator()
				return
			end
			for m in pairs(SA._velHistory) do
				if not m.Parent then
					SA._velHistory[m] = nil
				end
			end
			local equippedTool = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Tool")
			local toolName = string.lower(equippedTool and equippedTool.Name or "")
			local animations = equippedTool and equippedTool:FindFirstChild("Animations")
			local canAim = animations and (animations:FindFirstChild("Aim") or animations:FindFirstChild("Aiming"))
			if not canAim or toolName:find("mortar") then
				SA.SilentAimCurrentTarget = nil
				SA.SilentAimCurrentModel = nil
				SA.hideIndicator()
				return
			end
			if SA.SilentAimSelectedTypes and #SA.SilentAimSelectedTypes > 0 then
				local range = SA.MAX_TARGET_RANGE
				local _ = workspace.CurrentCamera
				local origin = getWallCheckOrigin()
				if not origin then
					return
				end
				local baseIgnore = buildBaseIgnore()
				local bestPart, bestModel, bestDist = nil, nil, range + 1
				local bestPredictedPos
				local sel = SA._selCache
				if not sel then
					sel = {}
					for _, t in SA.SilentAimSelectedTypes do
						sel[t] = true
					end
					SA._selCache = sel
				end
				local zombiesFolder = workspace:FindFirstChild("Zombies")
				local scanNow = tick_()
				if zombiesFolder and scanNow - (SA._lastEnum or 0) >= SA.SCAN_INTERVAL then
					SA._lastEnum = scanNow
					if not SA._zombieConn then
						SA._enumZombies = zombiesFolder:GetChildren()
						SA._zombieConn = zombiesFolder.ChildAdded:Connect(function(d)
							if d:IsA("Model") then
								local zl = SA._enumZombies
								if zl then
									for _, m in zl do
										if m == d then
											return
										end
									end
									table.insert(zl, d)
								end
							end
						end)
					elseif SA._enumZombies then
						for i = #SA._enumZombies, 1, -1 do
							if not SA._enumZombies[i].Parent then
								table.remove(SA._enumZombies, i)
							end
						end
					end
					local hl = SA._enumHeadless
					if hl then
						for i = #hl, 1, -1 do
							if not hl[i].Parent then
								table.remove(hl, i)
							end
						end
					else
						SA._enumHeadless = {}
					end
				end
				if zombiesFolder then
					local sAVal = SA._enumZombies
					for _, model in sAVal or zombiesFolder:GetChildren() do
						if not (model:IsA("Model") and model.Parent and not isZombieSpawning(model)) then
							continue
						end
						local zType = GetZombieTypeFromModel(model)
						if not (zType and sel[zType]) then
							continue
						end
						local aimPart = findBestAimPart(model)
						if not (aimPart and aimPart:IsA("BasePart")) then
							continue
						end
						local aimPos = getAimPosition(aimPart)
						if SA.SILENT_AIM_USE_FOV and not SA.isWorldPosInSilentAimFov(aimPos) then
							continue
						end
						local d = (aimPos - origin).Magnitude
						if d < bestDist and d <= range then
							if SA.CHECK_WALLS then
								local hasClear = hasClearShotOnPart(origin, aimPart, model, baseIgnore)
								if not hasClear then
									continue
								end
							end
							local predictedPos = predictAimPos(aimPos, origin, model, d)
							bestDist = d
							bestPart = aimPart
							bestModel = model
							bestPredictedPos = predictedPos
						end
					end
				end
				if L.silentAim.headless then
					for _, model in SA._enumHeadless or {} do
						if not (model:IsA("Model") and model.Parent and L.isHeadlessModel(model)) then
							continue
						end
						local humanoid = model:FindFirstChildOfClass("Humanoid")
						if not (humanoid and humanoid.Health > 0) then
							continue
						end
						local Torso = model:FindFirstChild("Torso")
						local torsoVal = Torso or model:FindFirstChild("UpperTorso")
						local sc12S1Val = torsoVal or model:FindFirstChild("HumanoidRootPart")
						local aimPart = sc12S1Val
						if not (sc12S1Val and aimPart:IsA("BasePart")) then
							continue
						end
						local aimPos = if aimPart.Name == "HumanoidRootPart" then aimPart.Position + v3new(0, 2.5, 0) else aimPart.Position
						if SA.SILENT_AIM_USE_FOV and not SA.isWorldPosInSilentAimFov(aimPos) then
							continue
						end
						local d = (aimPos - origin).Magnitude
						if d < bestDist and d <= range then
							if SA.CHECK_WALLS then
								local hasClear = hasClearShotOnPart(origin, aimPart, model, baseIgnore, aimPos)
								if not hasClear then
									continue
								end
							end
							local predictedPos = predictAimPos(aimPos, origin, model, d)
							bestDist = d
							bestPart = aimPart
							bestModel = model
							bestPredictedPos = predictedPos
						end
					end
				end
				if bestPart then
					local usePred = bestPredictedPos and (SA.PREDICTION_ENABLED or SA.prediction)
					if usePred then
						SA.SilentAimCurrentTarget = { Position = bestPredictedPos, Parent = bestPart.Parent or nil, IsPredicted = true }
					else
						SA.SilentAimCurrentTarget = bestPart
					end
					SA.SilentAimCurrentModel = bestModel
					local sAValVal = usePred and bestPredictedPos or bestPart.Position
					SA.updateIndicator(sAValVal, true)
				else
					SA.SilentAimCurrentTarget = nil
					SA.SilentAimCurrentModel = nil
					SA.hideIndicator()
				end
			end
		end))
	end
	function SA.StopSilentAimLoop()
		if SA.SilentAimUpdateConn then
			SA.SilentAimUpdateConn:Disconnect()
			SA.SilentAimUpdateConn = nil
		end
		SA._enumZombies = nil
		SA._enumHeadless = nil
		SA._lastEnum = 0
		SA._velHistory = {}
		if SA._headlessConn then
			pcall(function()
				SA._headlessConn:Disconnect()
			end)
			SA._headlessConn = nil
		end
		if SA._zombieConn then
			pcall(function()
				SA._zombieConn:Disconnect()
			end)
			SA._zombieConn = nil
		end
		SA.SilentAimCurrentTarget = nil
		SA.SilentAimCurrentModel = nil
		SA.hideIndicator()
	end
	function SA.SetupSilentAimHooks()
		if SA.oldFire then
			return
		end
		if not L.metaHookAvailable() then
			warn("Silent Aim: oth/hookmetamethod not available")
			return
		end
		SA.oldFire = L.installNamecallHook("SilentAim", function(self, previous, ...)
			local method = getnamecallmethod and getnamecallmethod()
			if method == "FireServer" and SA.Enabled then
				local args = table.pack(...)
				local target = SA.SilentAimCurrentTarget
				if args[1] == "Fire" and typeof(args[3]) == "Vector3" and target and LocalPlayer.Character then
					local aimPos = target.Position
					if aimPos then
						args[3] = aimPos
						return previous(self, table.unpack(args, 1, args.n))
					end
				end
			end
			return previous(self, ...)
		end)
	end
	function SA.RemoveSilentAimHooks()
		L.removeNamecallHook("SilentAim")
		SA.oldFire = nil
	end
	L.onCharacterAdded(function()
		if SA.Enabled then
			SA.RemoveSilentAimHooks()
			task.wait(0.1)
			SA.SetupSilentAimHooks()
		end
	end)
	L.silentAim = L.silentAim or {}
	L.silentAim.bomber = false
	L.silentAim.cuirassier = false
	L.silentAim.runner = false
	L.silentAim.zapper = false
	L.silentAim.igniter = false
	L.silentAim.shambler = false
	L.silentAim.headless = false
	local function updateSilentAimSelection()
		local selected = {}
		if L.silentAim.bomber then
			table.insert(selected, "Bomber")
		end
		if L.silentAim.cuirassier then
			table.insert(selected, "Cuirassier")
		end
		if L.silentAim.runner then
			table.insert(selected, "Runner")
		end
		if L.silentAim.zapper then
			table.insert(selected, "Zapper")
		end
		if L.silentAim.igniter then
			table.insert(selected, "Igniter")
		end
		if L.silentAim.shambler then
			table.insert(selected, "Shambler")
		end
		if L.silentAim.headless then
			table.insert(selected, "Headless")
		end
		SA.SilentAimSelectedTypes = selected
		SA._selCache = nil
		if #selected > 0 then
			SA.Enabled = true
			SA.StartSilentAimLoop()
			SA.SetupSilentAimHooks()
		else
			SA.Enabled = false
			SA.StopSilentAimLoop()
			SA.RemoveSilentAimHooks()
		end
	end
	local AutoShootGroup = Tabs.Guns:AddGroupbox({ Side = "Left", Name = "\u{9759}\u{9ED8}\u{81EA}\u{7784}", IconName = "target",
		Description = "\u{81EA}\u{52A8}\u{7784}\u{51C6}"
	})
	AutoShootGroup:AddLabel("\u{76EE}\u{6807}\u{9009}\u{62E9}")
	AutoShootGroup:AddCheckbox("SilentAimBomber", { Text = "\u{81EA}\u{7784}\u{81EA}\u{7206}", Default = false,
		["Callback"] = function(v)
			L.silentAim.bomber = v
			updateSilentAimSelection()
		end
	})
	AutoShootGroup:AddCheckbox("SilentAimCuirassier", { Text = "\u{81EA}\u{7784}\u{80F8}\u{7532}\u{9A91}\u{5175}", Default = false,
		["Callback"] = function(v)
			L.silentAim.cuirassier = v
			updateSilentAimSelection()
		end
	})
	AutoShootGroup:AddCheckbox("SilentAimRunner", { Text = "\u{81EA}\u{7784}\u{7EA2}\u{773C}", Default = false,
		["Callback"] = function(v)
			L.silentAim.runner = v
			updateSilentAimSelection()
		end
	})
	AutoShootGroup:AddCheckbox("SilentAimZapper", { Text = "\u{81EA}\u{7784}\u{65A7}\u{5934}\u{50F5}\u{5C38}", Default = false,
		["Callback"] = function(v)
			L.silentAim.zapper = v
			updateSilentAimSelection()
		end
	})
	AutoShootGroup:AddCheckbox("SilentAimIgniter", { Text = "\u{81EA}\u{7784}\u{70B9}\u{706B}\u{8005}", Default = false,
		["Callback"] = function(v)
			L.silentAim.igniter = v
			updateSilentAimSelection()
		end
	})
	AutoShootGroup:AddCheckbox("SilentAimShambler", { Text = "\u{81EA}\u{7784}\u{666E}\u{901A}\u{50F5}\u{5C38}", Default = false,
		["Callback"] = function(v)
			L.silentAim.shambler = v
			updateSilentAimSelection()
		end
	})
	AutoShootGroup:AddCheckbox("SilentAimHeadless", { Text = "\u{81EA}\u{7784}\u{65E0}\u{5934}\u{9A91}\u{58EB}", Default = false,
		["Callback"] = function(v)
			L.silentAim.headless = v
			if not v then
				SA.hideIndicator()
			end
			updateSilentAimSelection()
		end
	})
	AutoShootGroup:AddDivider()
	AutoShootGroup:AddLabel("\u{653B}\u{51FB}\u{8BBE}\u{7F6E}")
	AutoShootGroup:AddCheckbox("SilentAimWallCheck", { Text = "\u{5899}\u{4F53}\u{68C0}\u{6D4B}", Default = true,
		["Callback"] = function(v)
			SA.CHECK_WALLS = v
		end
	})
	L.noRecoilEnabled = false
	L.disabledRecoilConnections = nil
	function L.toggleNoRecoil(state)
		if state then
			if not L.disabledRecoilConnections then
				local recoilEvent = ReplicatedStorage:FindFirstChild("RecoilEvent")
				if not recoilEvent then
					warn("\u{8BF7}\u{7B49}\u{5F85}\u{590D}\u{6D3B}")
					return
				end
				if type(getconnections) ~= "function" then
					return
				end
				local disabled = {}
				local ok = pcall(function()
					for _, v in getconnections(recoilEvent.Event) do
						v:Disable()
						table.insert(disabled, v)
					end
				end)
				if not ok or #disabled == 0 then
					return
				end
				L.disabledRecoilConnections = disabled
				L.noRecoilEnabled = true
			end
		else
			L.noRecoilEnabled = false
			if L.disabledRecoilConnections then
				for _, v in L.disabledRecoilConnections do
					pcall(function()
						v:Enable()
					end)
				end
				L.disabledRecoilConnections = nil
			end
		end
	end
	L.onCharacterAdded(function()
		if L.noRecoilEnabled and L.disabledRecoilConnections then
			local recoilEvent = ReplicatedStorage:FindFirstChild("RecoilEvent")
			if recoilEvent then
				for _, v in getconnections(recoilEvent.Event) do
					if v.Enabled then
						v:Disable()
						table.insert(L.disabledRecoilConnections, v)
					end
				end
			end
		end
	end)
	AutoShootGroup:AddCheckbox("NoRecoilToggle", { Text = "\u{65E0}\u{540E}\u{5750}\u{529B}", Default = false,
		["Callback"] = function(v)
			L.toggleNoRecoil(v)
		end
	})
	AutoShootGroup:AddCheckbox("SilentAimPrediction", { Text = "\u{9884}\u{5224}\u{5C04}\u{51FB}", Default = true,
		["Callback"] = function(v)
			SA.PREDICTION_ENABLED = v
		end
	})
	AutoShootGroup:AddDropdown("SilentAimAimPart", { Text = "瞄准部位", Values = { "头部", "身体" }, Value = "头部",
		["Callback"] = function(value)
			SA.aimPart = value == "身体" and "Torso" or "Head"
		end
	})
	AutoShootGroup:AddDropdown("SilentAimDevice", { Text = "设备选择", Values = { "PC", "手机" }, Value = "PC",
		["Callback"] = function(value)
			SA.device = value == "手机" and "Mobile" or "PC"
		end
	})
	AutoShootGroup:AddCheckbox("SilentAimPvpPrediction", { Text = "启用预判", Default = false,
		["Callback"] = function(v)
			SA.prediction = v
		end
	})
	AutoShootGroup:AddSlider("SilentAimRange", { Text = "\u{7784}\u{51C6}\u{8DDD}\u{79BB}", Default = 200, Min = 50, Max = 600, Rounding = 0,
		["Callback"] = function(v)
			SA.MAX_TARGET_RANGE = v
		end
	})
	AutoShootGroup:AddDivider()
	AutoShootGroup:AddLabel("FOV \u{8BBE}\u{7F6E}")
	AutoShootGroup:AddCheckbox("SilentAimFOVToggle", { Text = "\u{542F}\u{7528} FOV", Default = false,
		["Callback"] = function(v)
			SA.SILENT_AIM_USE_FOV = v
			SA.UpdateSilentAimFovCircle()
		end
	})
	AutoShootGroup:AddCheckbox("SilentAimShowFOV", { Text = "\u{663E}\u{793A} FOV \u{5706}\u{5708}", Default = false,
		["Callback"] = function(v)
			SA.SILENT_AIM_SHOW_FOV = v
			SA.UpdateSilentAimFovCircle()
		end
	})
	FeatureSlider(AutoShootGroup, "SilentAimFOVToggle", "SilentAimFOVSize", { Text = "FOV \u{5927}\u{5C0F}", Default = 50, Min = 10, Max = 120, Rounding = 0,
		["Callback"] = function(v)
			SA.SILENT_AIM_FOV_SIZE = v
			SA.UpdateSilentAimFovCircle()
		end
	})
	updateSilentAimSelection()
end
L.engineerAutoRepairEnabled = false
L.autoRepairLoop = nil
L.repairCooldown = 0.05
L.autoRepairTargetMode = "Closest"
L.autoRepairMode = "Silent"
L.autoRepairRange = 25
local cachedHammerRemote
local cachedHammerRemoteTime = 0
local HAMMER_CACHE_TTL = 2
local cachedBuildableFolders
local cachedBuildableFoldersTime = 0
local FOLDER_CACHE_TTL = 10
function L.getLookedStructure()
	local char = LocalPlayer.Character
	if not char then
		return nil
	end
	local hrp = char:FindFirstChild("HumanoidRootPart")
	if not hrp then
		return nil
	end
	local cam = workspace.CurrentCamera
	local origin = cam.CFrame.Position
	local direction = cam.CFrame.LookVector * 50
	local params = RaycastParams.new()
	params.FilterDescendantsInstances = { char }
	params.FilterType = Enum.RaycastFilterType.Exclude
	local result = workspace:Raycast(origin, direction, params)
	if not result then
		return nil
	end
	local model = result.Instance:FindFirstAncestorOfClass("Model")
	if not model then
		return nil
	end
	return model:FindFirstChild("BuildingHealth") or model.Parent and model.Parent:FindFirstChild("BuildingHealth")
end
function L.getHammerRemote()
	local now = time()
	if cachedHammerRemote and now - cachedHammerRemoteTime < HAMMER_CACHE_TTL then
		if cachedHammerRemote.Parent then
			return cachedHammerRemote
		end
		cachedHammerRemote = nil
	end
	local lp = LocalPlayer
	local backpack = LocalPlayer:FindFirstChild("Backpack")
	if backpack then
		local backpackValVal = backpack:FindFirstChild("Hammer") or backpack:FindFirstChild("Claw Hammer")
		local hammer = backpackValVal
		if backpackValVal and hammer:FindFirstChild("RemoteEvent") then
			cachedHammerRemote = hammer.RemoteEvent
			cachedHammerRemoteTime = now
			return cachedHammerRemote
		end
	end
	local char = lp.Character
	if char then
		local charValLocal = char:FindFirstChild("Hammer") or char:FindFirstChild("Claw Hammer")
		local hammer = charValLocal
		if charValLocal and hammer:FindFirstChild("RemoteEvent") then
			cachedHammerRemote = hammer.RemoteEvent
			cachedHammerRemoteTime = now
			return cachedHammerRemote
		end
	end
	local wsPlayers = workspace:FindFirstChild("Players")
	if wsPlayers then
		local playerFolder = wsPlayers:FindFirstChild(lp.Name)
		if playerFolder then
			local playerFolderVal = playerFolder:FindFirstChild("Hammer") or playerFolder:FindFirstChild("Claw Hammer")
			local hammerFolder = playerFolderVal
			if playerFolderVal then
				local re = hammerFolder:FindFirstChild("RemoteEvent")
				if re then
					cachedHammerRemote = re
					cachedHammerRemoteTime = now
					return re
				end
			end
		end
	end
	return nil
end
function L.getBuildableFolders()
	local now = time()
	if cachedBuildableFolders and now - cachedBuildableFoldersTime < FOLDER_CACHE_TTL then
		return cachedBuildableFolders
	end
	local folders = {}
	local folderNames = { "Buildables", "Stakes", "Barricades", "Structures", "Buildings" }
	for _, name in folderNames do
		local folder = workspace:FindFirstChild(name)
		if folder then
			folders[#folders + 1] = folder
		end
	end
	for _, mapFolder in workspace:GetChildren() do
		if mapFolder:IsA("Folder") or mapFolder:IsA("Model") then
			local modes = mapFolder:FindFirstChild("Modes")
			if modes then
				folders[#folders + 1] = modes
			end
		end
	end
	cachedBuildableFolders = folders
	cachedBuildableFoldersTime = now
	return folders
end
do
	local _richBuildBuf = {}
	local _richBuildSeen = {}
	local _richBuildCount = 0
	local MAX_RICH_BUILDABLES = 40
	function L.getRichBuildables()
		local char = LocalPlayer.Character
		if not char then
			return _richBuildBuf, 0
		end
		local root = char:FindFirstChild("HumanoidRootPart")
		if not root then
			return _richBuildBuf, 0
		end
		local rootPos = root.Position
		local effRange = L.autoRepairMode == "Anim" and 10 or L.autoRepairRange
		local rangeSq = effRange * effRange
		_richBuildCount = 0
		for k in _richBuildSeen do
			_richBuildSeen[k] = nil
		end
		local folders = L.getBuildableFolders()
		local function tryAdd(inst)
			if _richBuildCount >= MAX_RICH_BUILDABLES then
				return
			end
			local pos
			if inst:IsA("BasePart") then
				pos = inst.Position
			elseif inst:IsA("Model") then
				local instVal = inst.PrimaryPart or inst:FindFirstChildWhichIsA("BasePart")
				local p = instVal
				if instVal then
					pos = p.Position
				end
			end
			if not pos then
				return
			end
			local dx, dy, dz = pos.X - rootPos.X, pos.Y - rootPos.Y, pos.Z - rootPos.Z
			local distSq = dx * dx + dy * dy + dz * dz
			if distSq > rangeSq then
				return
			end
			local instValVal = inst:FindFirstChild("BuildingHealth")
			instValVal = instValVal or inst:FindFirstChild("ConstructHealth")
			local healthObj = instValVal
			if not instValVal then
				local h = inst:FindFirstChild("Health")
				if h and h:IsA("NumberValue") then
					healthObj = h
				end
			end
			if not healthObj or _richBuildSeen[healthObj] then
				return
			end
			_richBuildSeen[healthObj] = true
			local cur = healthObj.Value
			if not cur then
				return
			end
			local max = healthObj:GetAttribute("MaxHealth") or healthObj:GetAttribute("Max") or 100
			if max == 0 then
				return
			end
			if cur >= max then
				return
			end
			_richBuildCount = _richBuildCount + 1
			local entry = _richBuildBuf[_richBuildCount]
			if entry then
				entry.obj = healthObj
				entry.cur = cur
				entry.max = max
				entry.ratio = cur / max
				entry.dist = distSq
			else
				_richBuildBuf[_richBuildCount] = { obj = healthObj, cur = cur, max = max, ratio = cur / max, dist = distSq }
			end
		end
		for _, folder in folders do
			if _richBuildCount >= MAX_RICH_BUILDABLES then
				break
			end
			for _, inst in folder:GetChildren() do
				if _richBuildCount >= MAX_RICH_BUILDABLES then
					break
				end
				tryAdd(inst)
				if inst:IsA("Model") or inst:IsA("Folder") then
					for _, sub in inst:GetChildren() do
						if _richBuildCount >= MAX_RICH_BUILDABLES then
							break
						end
						tryAdd(sub)
					end
				end
			end
		end
		for i = _richBuildCount + 1, #_richBuildBuf do
			_richBuildBuf[i] = nil
		end
		return _richBuildBuf, _richBuildCount
	end
end
local function getEquippedHammerRemote()
	local char = LocalPlayer.Character
	if not char then
		return nil
	end
	local hammer = char:FindFirstChild("Hammer") or char:FindFirstChild("Claw Hammer")
	if not hammer then
		return nil
	end
	return hammer:FindFirstChild("RemoteEvent")
end
local REPAIR_ANIM_ID = "rbxassetid://17137935800"
local function sendRepair(target)
	if not target then
		return
	end
	local mode = L.autoRepairMode
	if mode == "Hold" then
		local remote = getEquippedHammerRemote()
		if not remote then
			return
		end
		pcall(function()
			remote:FireServer("Repair", target)
		end)
		return
	end
	if mode == "Anim" then
		local remote = getEquippedHammerRemote()
		if not remote then
			return
		end
		local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
		local animator = hum and hum:FindFirstChildOfClass("Animator")
		local track
		if animator then
			pcall(function()
				local anim = New("Animation", { AnimationId = REPAIR_ANIM_ID })
				track = animator:LoadAnimation(anim)
				track.Priority = Enum.AnimationPriority.Action4
				track:Play()
			end)
		end
		if track then
			task.wait(track.Length or 0)
			pcall(function()
				track:Stop()
			end)
		end
		pcall(function()
			remote:FireServer("Repair", target)
		end)
		task.wait(0.1)
		return
	end
	local remote = L.getHammerRemote()
	if not remote then
		return
	end
	pcall(function()
		remote:FireServer("Repair", target)
	end)
end
function L.doAutoRepair()
	if L.autoRepairTargetMode == "Aimed" then
		local buildHealth = L.getLookedStructure()
		if buildHealth then
			local currentHealth = buildHealth.Value
			local maxHealth = buildHealth:GetAttribute("MaxHealth")
			if maxHealth and currentHealth < maxHealth then
				sendRepair(buildHealth)
			end
		end
		return
	end
	if L.autoRepairTargetMode == "None" then
		return
	end
	local buf, count = L.getRichBuildables()
	if count == 0 then
		return
	end
	local target
	if L.autoRepairTargetMode == "Closest" then
		local bestDist = buf[1].dist
		target = buf[1].obj
		for i = 2, count do
			if buf[i].dist < bestDist then
				bestDist = buf[i].dist
				target = buf[i].obj
			end
		end
	elseif L.autoRepairTargetMode == "LowestHealth" then
		local bestRatio = buf[1].ratio
		local bestCur = buf[1].cur
		target = buf[1].obj
		for i = 2, count do
			local e = buf[i]
			if e.ratio < bestRatio or e.ratio == bestRatio and e.cur < bestCur then
				bestRatio = e.ratio
				bestCur = e.cur
				target = e.obj
			end
		end
	end
	if target then
		sendRepair(target)
	end
end
function L.autoRepairLoopFunc()
	while L.engineerAutoRepairEnabled do
		L.doAutoRepair()
		task.wait(L.repairCooldown)
	end
end
function L.toggleEngineerAutoRepair(state)
	L.engineerAutoRepairEnabled = state
	if state then
		if L.autoRepairLoop then
			task.cancel(L.autoRepairLoop)
		end
		L.autoRepairLoop = task.spawn(L.autoRepairLoopFunc)
		L.notify(TranslateText("\u{81EA}\u{52A8}\u{4FEE}\u{590D}\u{5DF2}\u{5F00}\u{542F}"), 2)
	else
		if L.autoRepairLoop then
			task.cancel(L.autoRepairLoop)
			L.autoRepairLoop = nil
		end
		L.notify(TranslateText("\u{81EA}\u{52A8}\u{4FEE}\u{590D}\u{5DF2}\u{5173}\u{95ED}"), 2)
	end
end
ExtraLeftGroup:AddCheckbox("AutoRepairToggle", { Text = "\u{81EA}\u{52A8}\u{4FEE}\u{5EFA}\u{7B51}", Default = false,
	["Callback"] = function(v)
		L.toggleEngineerAutoRepair(v)
	end
})
ExtraLeftGroup:AddDropdown("AutoRepairSendMode", { Text = "\u{4FEE}\u{590D}\u{65B9}\u{5F0F}",
	Values = { "\u{52A8}\u{753B}", "\u{9759}\u{9ED8}", "\u{624B}\u{6301}" },
	Value = "\u{9759}\u{9ED8}",
	["Callback"] = function(value)
		if value == "\u{52A8}\u{753B}" then
			L.autoRepairMode = "Anim"
		elseif value == "\u{624B}\u{6301}" then
			L.autoRepairMode = "Hold"
		else
			L.autoRepairMode = "Silent"
		end
	end
})
ExtraLeftGroup:AddDropdown("AutoRepairMode", { Text = "\u{4FEE}\u{590D}\u{76EE}\u{6807}\u{6A21}\u{5F0F}",
	Values = { "\u{7784}\u{51C6}\u{5EFA}\u{7B51}", "\u{6700}\u{8FD1}\u{5EFA}\u{7B51}",
		"\u{6700}\u{4F4E}\u{751F}\u{547D}\u{503C}\u{5EFA}\u{7B51}"
	},
	 Value = "\u{6700}\u{8FD1}\u{5EFA}\u{7B51}",
	["FormatDisplayValue"] = function(Value)
		return TranslateText(Value)
	end,
	
	["Callback"] = function(value)
		if value == "\u{7784}\u{51C6}\u{5EFA}\u{7B51}" then
			L.autoRepairTargetMode = "Aimed"
		elseif value == "\u{6700}\u{8FD1}\u{5EFA}\u{7B51}" then
			L.autoRepairTargetMode = "Closest"
		elseif value == "\u{6700}\u{4F4E}\u{751F}\u{547D}\u{503C}\u{5EFA}\u{7B51}" then
			L.autoRepairTargetMode = "LowestHealth"
		end
	end
})
L.forceBrace = L.forceBrace or {}
L.forceBrace.enabled = false
L.forceBrace.thread = nil
function L.forceBrace.getRemote()
	local backpack = LocalPlayer:FindFirstChild("Backpack")
	if not backpack then
		return nil
	end
	for _, tool in backpack:GetChildren() do
		if tool:IsA("Tool") and tool:GetAttribute("Melee") then
			local remote = tool:FindFirstChild("RemoteEvent")
			if remote then
				return remote
			end
		end
	end
	return nil
end
function L.forceBrace.sendBrace()
	local remote = L.forceBrace.getRemote()
	if remote then
		pcall(function()
			remote:FireServer("BraceBlock")
		end)
	end
end
function L.forceBrace.loop()
	while L.forceBrace.enabled do
		L.forceBrace.sendBrace()
		task.wait(0.2)
	end
end
function L.forceBrace.start()
	if L.forceBrace.enabled then
		return
	end
	L.forceBrace.enabled = true
	if L.forceBrace.thread then
		task.cancel(L.forceBrace.thread)
	end
	L.forceBrace.thread = task.spawn(L.forceBrace.loop)
	L.notify(TranslateText("\u{9759}\u{9ED8}\u{683C}\u{6321}\u{5DF2}\u{5F00}\u{542F}"), 2)
end
function L.forceBrace.stop()
	L.forceBrace.enabled = false
	if L.forceBrace.thread then
		task.cancel(L.forceBrace.thread)
		L.forceBrace.thread = nil
	end
	L.notify(TranslateText("\u{9759}\u{9ED8}\u{683C}\u{6321}\u{5DF2}\u{5173}\u{95ED}"), 2)
end
ExtraLeftGroup:AddCheckbox("ForceBraceToggle", { Text = "\u{9759}\u{9ED8}\u{683C}\u{6321}", Default = false,
	["Callback"] = function(v)
		if v then
			L.forceBrace.start()
		else
			L.forceBrace.stop()
		end
	end
})
L.axeStunActive = false
L.axeStunConnection = nil
L.axeStunRange = 15
L.axeStunCount = 5
L.axeStunDelay = 0
L.axeStunLastFire = 0
do
	local function getMeleeWeapon()
		local char = LocalPlayer.Character
		if char then
			for _, item in char:GetChildren() do
				if item:IsA("Tool") and item:GetAttribute("Melee") then
					return item
				end
			end
		end
		local backpack = LocalPlayer:FindFirstChild("Backpack")
		if backpack then
			for _, item in backpack:GetChildren() do
				if item:IsA("Tool") and item:GetAttribute("Melee") then
					return item
				end
			end
		end
		return nil
	end
	local function fireStunRemote(remote, zombie, position)
		local orig = zombie and zombie:FindFirstChild("Orig")
		local ref = orig and orig.Value or zombie
		remote:FireServer("BraceBlock")
		remote:FireServer("StopBraceBlock")
		remote:FireServer("FeedbackStun", ref, position)
	end
	local function executeStun(zombie)
		local weapon = getMeleeWeapon()
		if not weapon then
			return
		end
		local state = zombie:FindFirstChild("State")
		if state and state.Value == "Stunned" then
			return
		end
		local zombieRoot = zombie:FindFirstChild("HumanoidRootPart")
		if not zombieRoot then
			return
		end
		local remote = weapon:FindFirstChild("RemoteEvent")
		if not remote then
			return
		end
		fireStunRemote(remote, zombie, zombieRoot.CFrame.Position)
	end
	function L.startAxeStun()
		if L.axeStunConnection then
			return
		end
		L.axeStunActive = true
		L.axeStunConnection = L.track(RunService.Heartbeat:Connect(function()
			if not L.axeStunActive then
				return
			end
			if tick_() - L.axeStunLastFire < L.axeStunDelay then
				return
			end
			local char = LocalPlayer.Character
			if not char then
				return
			end
			local rootPart = char:FindFirstChild("HumanoidRootPart")
			if not rootPart then
				return
			end
			local humanoid = char:FindFirstChildOfClass("Humanoid")
			if not humanoid or humanoid.Health <= 0 then
				return
			end
			local zombiesFolder = workspace:FindFirstChild("Zombies")
			if not zombiesFolder then
				return
			end
			local candidates = {}
			for _, zombie in zombiesFolder:GetChildren() do
				if zombie:IsA("Model") and zombie:FindFirstChild("HumanoidRootPart") then
					local distance = (zombie.HumanoidRootPart.Position - rootPart.Position).Magnitude
					if distance <= L.axeStunRange then
						table.insert(candidates, { zombie = zombie, dist = distance })
					end
				end
			end
			table.sort(candidates, function(a, b)
				return a.dist < b.dist
			end)
			local toStun = mathMin(L.axeStunCount, #candidates)
			for i = 1, toStun do
				executeStun(candidates[i].zombie)
			end
			L.axeStunLastFire = tick_()
		end))
	end
	function L.stopAxeStun()
		L.axeStunActive = false
		if L.axeStunConnection then
			L.axeStunConnection:Disconnect()
			L.axeStunConnection = nil
		end
	end
	L.onCharacterAdded(function()
		if L.axeStunActive then
			L.stopAxeStun()
			if Toggles.AxeStunToggle then
				Toggles.AxeStunToggle:SetValue(false)
			end
		end
	end)
	ExtraLeftGroup:AddCheckbox("AxeStunToggle", { Text = "\u{8098}\u{51FB}", Default = false,
		["Callback"] = function(v)
			if v then
				L.startAxeStun()
			else
				L.stopAxeStun()
			end
		end
	})
	FeatureSlider(ExtraLeftGroup, "AxeStunToggle", "AxeStunRange", { Text = "\u{8098}\u{51FB}\u{8DDD}\u{79BB}", Default = 15, Min = 5, Max = 35, Rounding = 0,
		Suffix = " \u{683C}",
		["Callback"] = function(Value)
			L.axeStunRange = Value
		end
	})
	FeatureSlider(ExtraLeftGroup, "AxeStunToggle", "AxeStunCount", { Text = "\u{8098}\u{51FB}\u{6570}\u{91CF}", Default = 5, Min = 1, Max = 5, Rounding = 0,
		Suffix = " \u{4E2A}",
		["Callback"] = function(Value)
			L.axeStunCount = Value
		end
	})
	FeatureSlider(ExtraLeftGroup, "AxeStunToggle", "AxeStunDelay", { Text = "\u{8098}\u{51FB}\u{95F4}\u{9694}", Default = 0, Min = 0, Max = 1, Rounding = 2,
		Suffix = " \u{79D2}",
		["Callback"] = function(Value)
			L.axeStunDelay = Value
		end
	})
	L.engineerElbowEnabled = false
	L.engineerAnimConnection = nil
	L.engineerElbowRange = 50
	L.engineerElbowCount = 5
	local ELBOW_TRIGGER_ANIMATIONS = { "rbxassetid://15345113937" }
	function L.getValidMelee()
		local char = LocalPlayer.Character
		if not char then
			return nil
		end
		local tool = char:FindFirstChildOfClass("Tool")
		if tool and tool:GetAttribute("Melee") then
			return tool
		end
		return nil
	end
	function L.stunAroundPlayer()
		if not L.engineerElbowEnabled then
			return
		end
		local char = LocalPlayer.Character
		if not char then
			return
		end
		local tool = L.getValidMelee()
		if not tool then
			return
		end
		local remote = tool:FindFirstChild("RemoteEvent")
		if not remote then
			return
		end
		local rootPart = char:FindFirstChild("HumanoidRootPart")
		if not rootPart then
			return
		end
		local playerPos = rootPart.Position
		local zombiesFolder = workspace:FindFirstChild("Zombies")
		if not zombiesFolder then
			return
		end
		local candidates = {}
		for _, zombie in zombiesFolder:GetChildren() do
			if zombie:IsA("Model") and zombie:FindFirstChild("HumanoidRootPart") then
				if zombie:GetAttribute("Type") == "Barrel" then
					continue
				end
				local state = zombie:FindFirstChild("State")
				if state and state.Value == "Spawn" then
					continue
				end
				local zombieRoot = zombie:FindFirstChild("HumanoidRootPart")
				if not zombieRoot then
					continue
				end
				local dist = (zombieRoot.Position - playerPos).Magnitude
				if dist <= L.engineerElbowRange
					and zombie:FindFirstChild("State")
					and zombie.State.Value ~= "Stunned"
				then
					table.insert(candidates, { zombie = zombie, root = zombieRoot, dist = dist })
				end
			end
		end
		table.sort(candidates, function(a, b)
			return a.dist < b.dist
		end)
		local toStun = mathMin(L.engineerElbowCount, #candidates)
		for i = 1, toStun do
			local entry = candidates[i]
			pcall(function()
				fireStunRemote(remote, entry.zombie, entry.root.Position)
			end)
		end
	end
	function L.onElbowAnimationPlayed(animationTrack)
		if not L.engineerElbowEnabled then
			return
		end
		local animId = animationTrack.Animation.AnimationId
		for _, targetId in ELBOW_TRIGGER_ANIMATIONS do
			if animId == targetId then
				L.stunAroundPlayer()
				break
			end
		end
	end
end
function L.updateEngineerAnimConnection()
	if L.engineerElbowEnabled then
		if L.engineerAnimConnection then
			L.engineerAnimConnection:Disconnect()
			L.engineerAnimConnection = nil
		end
		local char = LocalPlayer.Character
		if not char then
			return
		end
		local humanoid = char:FindFirstChildOfClass("Humanoid")
		if humanoid then
			L.engineerAnimConnection = L.track(humanoid.AnimationPlayed:Connect(L.onElbowAnimationPlayed))
		end
	elseif L.engineerAnimConnection then
		L.engineerAnimConnection:Disconnect()
		L.engineerAnimConnection = nil
	end
end
L.onCharacterAdded(L.updateEngineerAnimConnection)
ExtraLeftGroup:AddCheckbox("EngineerElbowToggle", { Text = "\u{8098}\u{51FB}\u{8303}\u{56F4}\u{6269}\u{5927}", Default = false,
	["Callback"] = function(v)
		L.engineerElbowEnabled = v
		L.updateEngineerAnimConnection()
	end
})
FeatureSlider(ExtraLeftGroup, "EngineerElbowToggle", "EngineerElbowRange", { Text = "\u{8098}\u{51FB}\u{6269}\u{5927}\u{8DDD}\u{79BB}", Default = 50, Min = 5, Max = 50,
	Rounding = 0, Suffix = " \u{683C}",
	["Callback"] = function(Value)
		L.engineerElbowRange = Value
	end
})
FeatureSlider(ExtraLeftGroup, "EngineerElbowToggle", "EngineerElbowCount", { Text = "\u{8098}\u{51FB}\u{6269}\u{5927}\u{6570}\u{91CF}", Default = 5, Min = 1, Max = 5,
	Rounding = 0, Suffix = " \u{4E2A}",
	["Callback"] = function(Value)
		L.engineerElbowCount = Value
	end
})
L.engineerRecycleEnabled = false
L.recycleAnimConnection = nil
local RECYCLE_ANIMATIONS = { "rbxassetid://16663569329", "rbxassetid://16663563130", "rbxassetid://109975878922735",
	"rbxassetid://12638406999", "rbxassetid://94131315859283", "rbxassetid://12638412059"
}
function L.recycleWeapon()
	if not L.engineerRecycleEnabled then
		return
	end
	local char = LocalPlayer.Character
	if not char then
		return
	end
	local tool = char:FindFirstChildOfClass("Tool")
	if not tool then
		return
	end
	if not tool:GetAttribute("Melee") then
		return
	end
	local backpack = LocalPlayer:FindFirstChild("Backpack")
	if not backpack then
		return
	end
	tool.Parent = backpack
	task.wait(0.1)
	if L.engineerRecycleEnabled and tool.Parent == backpack then
		tool.Parent = char
	end
end
function L.onRecycleAnimationPlayed(animationTrack)
	if not L.engineerRecycleEnabled then
		return
	end
	local animId = animationTrack.Animation.AnimationId
	for _, id in RECYCLE_ANIMATIONS do
		if animId == id then
			local delay = animId == "rbxassetid://12638412059" and 0.4 or 0.3
			task.delay(delay, L.recycleWeapon)
			break
		end
	end
end
function L.updateRecycleAnimConnection()
	if L.engineerRecycleEnabled then
		if L.recycleAnimConnection then
			L.recycleAnimConnection:Disconnect()
			L.recycleAnimConnection = nil
		end
		local char = LocalPlayer.Character
		if not char then
			return
		end
		local humanoid = char:FindFirstChildOfClass("Humanoid")
		if humanoid then
			L.recycleAnimConnection = L.track(humanoid.AnimationPlayed:Connect(L.onRecycleAnimationPlayed))
		end
	elseif L.recycleAnimConnection then
		L.recycleAnimConnection:Disconnect()
		L.recycleAnimConnection = nil
	end
end
L.onCharacterAdded(L.updateRecycleAnimConnection)
ExtraLeftGroup:AddCheckbox("EngineerRecycleToggle", { Text = "\u{653B}\u{51FB}\u{6B66}\u{5668}\u{56DE}\u{6536}", Default = false,
	["Callback"] = function(v)
		L.engineerRecycleEnabled = v
		L.updateRecycleAnimConnection()
	end
})
do
	local DoctorGroup = Tabs.Extra:AddGroupbox({ Side = "Right", Name = "\u{533B}\u{751F}", IconName = "cross",
		Description = "\u{81EA}\u{52A8}\u{6CBB}\u{7597}"
	})
	L.doctor = { enabled = false, threshold = 25, range = 10, cooldown = 2, lastRequest = {}, thread = nil }
	local function getMedicalRemote()
		local char = LocalPlayer.Character
		if not char then
			return nil
		end
		local supplies = char:FindFirstChild("Medical Supplies")
		if supplies then
			return supplies:FindFirstChild("RemoteEvent")
		end
		return nil
	end
	local function sendHealRequest(player, humanoid)
		if not player or not humanoid then
			return
		end
		if humanoid.Health / humanoid.MaxHealth * 100 > L.doctor.threshold then
			return
		end
		local now = tick_()
		if (L.doctor.lastRequest[player] or 0) + L.doctor.cooldown > now then
			return
		end
		local localChar = LocalPlayer.Character
		if not localChar then
			return
		end
		local localRoot = localChar:FindFirstChild("HumanoidRootPart")
		if not localRoot then
			return
		end
		local humanoidVal = humanoid.Parent
			and (humanoid.Parent:FindFirstChild("HumanoidRootPart") or humanoid.Parent:FindFirstChild("Torso"))
		local targetRoot = humanoidVal
		if not humanoidVal then
			return
		end
		if (localRoot.Position - targetRoot.Position).Magnitude > L.doctor.range then
			return
		end
		local remote = getMedicalRemote()
		if not remote then
			return
		end
		L.doctor.lastRequest[player] = now
		pcall(function()
			remote:FireServer("SendRequest", humanoid)
		end)
	end
	function L.doctor.loop()
		while L.doctor.enabled do
			for _, player in Players:GetPlayers() do
				if player ~= LocalPlayer and player.Character then
					local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
					if humanoid and humanoid.Health > 0 then
						pcall(sendHealRequest, player, humanoid)
					end
				end
			end
			task.wait(0.5)
		end
	end
	function L.doctor.start()
		if L.doctor.thread then
			return
		end
		L.doctor.enabled = true
		L.doctor.thread = task.spawn(L.doctor.loop)
		L.notify(TranslateText("\u{81EA}\u{52A8}\u{6CBB}\u{7597}\u{5DF2}\u{5F00}\u{542F}"), 2)
	end
	function L.doctor.stop()
		L.doctor.enabled = false
		if L.doctor.thread then
			task.cancel(L.doctor.thread)
			L.doctor.thread = nil
		end
		L.doctor.lastRequest = {}
		L.notify(TranslateText("\u{81EA}\u{52A8}\u{6CBB}\u{7597}\u{5DF2}\u{5173}\u{95ED}"), 2)
	end
	L.doctor.autoPickup = { enabled = false, thread = nil, range = 5 }
	function L.doctor.autoPickup.getHRP(char)
		return char and char:FindFirstChild("HumanoidRootPart")
	end
	function L.doctor.autoPickup.findDrop(pos, range)
		local bestPrompt, bestPart, bestDist = nil, nil, range + 1
		local prompts = L.getInstancesOfClass("ProximityPrompt")
		if not prompts then
			return nil, nil, bestDist
		end
		for v in prompts do
			if v.Enabled and v.Name == "ReplenishPrompt" then
				local part = v.Parent
				if part and part:IsA("BasePart") and part.Name == "SupplyVisualizer" then
					local d = (part.Position - pos).Magnitude
					if d < bestDist then
						bestDist, bestPrompt, bestPart = d, v, part
					end
				end
			end
		end
		return bestPrompt, bestPart, bestDist
	end
	function L.doctor.autoPickup.loop()
		while L.doctor.autoPickup.enabled do
			local char = LocalPlayer.Character
			local hrp = L.doctor.autoPickup.getHRP(char)
			if hrp then
				local prompt, _part, dist = L.doctor.autoPickup.findDrop(hrp.Position, L.doctor.autoPickup.range)
				if prompt and dist <= L.doctor.autoPickup.range then
					pcall(function()
						fireproximityprompt(prompt)
					end)
					task.wait(0.05)
				end
			end
			task.wait(0.2)
		end
	end
	function L.doctor.autoPickup.start()
		if L.doctor.autoPickup.thread then
			return
		end
		L.doctor.autoPickup.enabled = true
		L.doctor.autoPickup.thread = task.spawn(L.doctor.autoPickup.loop)
		L.notify(TranslateText("\u{81EA}\u{52A8}\u{62FE}\u{53D6}\u{7EB1}\u{5E03}\u{5DF2}\u{5F00}\u{542F}"), 2)
	end
	function L.doctor.autoPickup.stop()
		L.doctor.autoPickup.enabled = false
		if L.doctor.autoPickup.thread then
			task.cancel(L.doctor.autoPickup.thread)
			L.doctor.autoPickup.thread = nil
		end
		L.notify(TranslateText("\u{81EA}\u{52A8}\u{62FE}\u{53D6}\u{7EB1}\u{5E03}\u{5DF2}\u{5173}\u{95ED}"), 2)
	end
	DoctorGroup:AddCheckbox("DoctorAutoHealToggle", { Text = "\u{81EA}\u{52A8}\u{6CBB}\u{7597}\u{53D7}\u{4F24}\u{73A9}\u{5BB6}", Default = false,
		["Callback"] = function(v)
			if v then
				L.doctor.start()
			else
				L.doctor.stop()
			end
		end
	})
	FeatureSlider(DoctorGroup, "DoctorAutoHealToggle", "DoctorHealThreshold", { Text = "\u{6CBB}\u{7597}\u{9608}\u{503C} (%)", Default = 25, Min = 1, Max = 100, Suffix = "%",
		["Callback"] = function(v)
			L.doctor.threshold = v
		end
	})
	DoctorGroup:AddCheckbox("DoctorAutoPickupBandage", { Text = "\u{81EA}\u{52A8}\u{62FE}\u{53D6}\u{7EB1}\u{5E03}", Default = false,
		["Callback"] = function(v)
			if v then
				L.doctor.autoPickup.start()
			else
				L.doctor.autoPickup.stop()
			end
		end
	})
end
do
	local ChaplainGroup = Tabs.Extra:AddGroupbox({ Side = "Right", Name = "\u{7267}\u{5E08}", IconName = "church",
		Description = "\u{81EA}\u{52A8}\u{795D}\u{798F}"
	})
	L.chaplain = { enabled = false, threshold = 50, cooldown = 2, range = 15, lastRequest = {}, thread = nil }
	local function getBlessRemote()
		local char = LocalPlayer.Character
		if not char then
			return nil
		end
		local tool = char:FindFirstChild("Blessing")
		if tool and tool:FindFirstChild("RemoteEvent") then
			return tool.RemoteEvent
		end
		for _, child in char:GetChildren() do
			if child:IsA("Tool") and child.Name:lower():find("bless") and child:FindFirstChild("RemoteEvent") then
				return child.RemoteEvent
			end
		end
		return nil
	end
	local function inBlessRange(player)
		local localChar = LocalPlayer.Character
		if not localChar then
			return false
		end
		local localRoot = localChar:FindFirstChild("HumanoidRootPart")
		if not localRoot then
			return false
		end
		if not player.Character then
			return false
		end
		local playerVal = player.Character:FindFirstChild("HumanoidRootPart") or player.Character:FindFirstChild("Torso")
		local targetRoot = playerVal
		if not playerVal then
			return false
		end
		local cdx, cdy, cdz = localRoot.Position.X - targetRoot.Position.X, localRoot.Position.Y - targetRoot.Position.Y, localRoot.Position.Z - targetRoot.Position.Z
		return cdx * cdx + cdy * cdy + cdz * cdz <= L.chaplain.range * L.chaplain.range
	end
	local function sendBless(player, humanoid)
		if not player or not humanoid then
			return
		end
		local infection = L.getInfectionForPlayer(player)
		if infection < L.chaplain.threshold then
			return
		end
		local now = tick_()
		if (L.chaplain.lastRequest[player] or 0) + L.chaplain.cooldown > now then
			return
		end
		if not inBlessRange(player) then
			return
		end
		local remote = getBlessRemote()
		if not remote then
			return
		end
		pcall(function()
			remote:FireServer("SendRequest", humanoid)
			L.chaplain.lastRequest[player] = now
		end)
	end
	function L.chaplain.loop()
		while L.chaplain.enabled do
			for _, player in Players:GetPlayers() do
				if player ~= LocalPlayer and player.Character then
					local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
					if humanoid and humanoid.Health > 0 then
						pcall(sendBless, player, humanoid)
					end
				end
			end
			task.wait(0.5)
		end
	end
	function L.chaplain.start()
		if L.chaplain.thread then
			return
		end
		L.chaplain.enabled = true
		L.chaplain.thread = task.spawn(L.chaplain.loop)
		L.notify(TranslateText("\u{81EA}\u{52A8}\u{795D}\u{798F}\u{5DF2}\u{5F00}\u{542F}"), 2)
	end
	function L.chaplain.stop()
		L.chaplain.enabled = false
		if L.chaplain.thread then
			task.cancel(L.chaplain.thread)
			L.chaplain.thread = nil
		end
		L.chaplain.lastRequest = {}
		L.notify(TranslateText("\u{81EA}\u{52A8}\u{795D}\u{798F}\u{5DF2}\u{5173}\u{95ED}"), 2)
	end
	ChaplainGroup:AddCheckbox("ChaplainAutoBlessToggle", { Text = "\u{81EA}\u{52A8}\u{795D}\u{798F}\u{611F}\u{67D3}\u{73A9}\u{5BB6}", Default = false,
		["Callback"] = function(v)
			if v then
				L.chaplain.start()
			else
				L.chaplain.stop()
			end
		end
	})
	FeatureSlider(ChaplainGroup, "ChaplainAutoBlessToggle", "ChaplainBlessThreshold", { Text = "\u{795D}\u{798F}\u{9608}\u{503C} (%)", Default = 50, Min = 1, Max = 100, Suffix = "%",
		["Callback"] = function(v)
			L.chaplain.threshold = v
		end
	})
end
do
	local MusicianGroup = Tabs.Extra:AddGroupbox({ Side = "Left", Name = "音乐家", IconName = "music", Description = "自动演奏" })
	L.autoFife = L.autoFife or {}
	local AF = L.autoFife
	AF.enabled = false
	AF.gen = 0
	AF.tracker = nil
	local function sourceOf(tr)
		return tr.SongSource or tr.songSource
	end
	local function toolOf(tr)
		local src = sourceOf(tr)
		if not src then
			return nil
		end
		local p = src.Parent
		while p do
			if p:IsA("Tool") then
				return p
			end
			p = p.Parent
		end
		return nil
	end
	local function lockAccuracy(tr)
		if tr.Accuracy ~= nil then
			tr.Accuracy = 100
			if tr.LastAccuracy ~= nil then
				tr.LastAccuracy = 100
			end
		end
		if tr.accuracy ~= nil then
			tr.accuracy = 100
		end
	end
	local function fireNote(tr)
		local tool = toolOf(tr)
		if not tool then
			return
		end
		if not tool.Name:lower():find("fife") then
			return
		end
		local remote = tool:FindFirstChild("RemoteEvent")
		if remote then
			pcall(function()
				remote:FireServer("HitNote", workspace:GetServerTimeNow())
			end)
		end
	end
	local function beatClock(tr)
		if tr.NextBeat ~= nil then
			return tr.NextBeat, workspace:GetServerTimeNow()
		end
		return tr.nextBeat, tick()
	end
	local function strike(tr)
		pcall(function()
			if tr.Hit then
				tr:Hit()
			elseif tr.hit then
				tr:hit()
			end
		end)
		fireNote(tr)
	end
	local function runBeat(gen)
		task.spawn(function()
			while AF.enabled and AF.gen == gen do
				local tr = AF.tracker
				if not tr then
					break
				end
				if not toolOf(tr) then
					break
				end
				lockAccuracy(tr)
				local target, now = beatClock(tr)
				if not target or not now then
					break
				end
				local delta = target - now
				if delta > -0.05 and delta < 0.05 then
					strike(tr)
					task.wait(0.08)
				else
					task.wait(0.02)
				end
			end
		end)
	end
	local function watch(mod, key)
		if type(mod) ~= "table" then
			return
		end
		local old = mod[key]
		if type(old) ~= "function" then
			return
		end
		mod[key] = function(self, ...)
			AF.tracker = self
			if AF.enabled then
				AF.gen = AF.gen + 1
				runBeat(AF.gen)
			end
			return old(self, ...)
		end
	end
	local function grab(name)
		local modules = game:GetService("ReplicatedStorage"):FindFirstChild("Modules")
		local gameplay = modules and modules:FindFirstChild("Gameplay")
		return gameplay and gameplay:FindFirstChild(name)
	end
	pcall(function()
		local modern = grab("BeatTracker2")
		if modern then
			watch(require(modern), "Start")
		end
	end)
	pcall(function()
		local legacy = grab("BeatTracker")
		if legacy then
			watch(require(legacy), "start")
		end
	end)
	MusicianGroup:AddCheckbox("AutoFifeToggle", { Text = "自动演奏", Default = false,
		["Callback"] = function(v)
			AF.enabled = v
			AF.gen = AF.gen + 1
			if v and AF.tracker then
				runBeat(AF.gen)
			end
		end
	})
end
L.leRevenant = L.leRevenant or {}
do
	local LR = L.leRevenant
	local REPLACE_MODEL = true
	local BANK_NAME = "LeRevenantSounds"
	local HOOKED_ATTRIBUTE = "_LeHooked"
	local ARMS_VISIBLE_TAG = "ArmsVisible"
	local POLL_INTERVAL = 4
	local EQUIP_DELAY = 0.7
	local TARGET_TOOL_NAMES = { "Sabre", "Officer's Sabre" }
	local SWING_SETS = { "Side", "Over" }
	local HIT_SETS = { "Hit" }
	local SERVER_SOUND_FOLDERS = { "SwingSounds", "HitSounds" }
	local LE_MIX = { 
		Side = { 
			ids = { "rbxassetid://9126013302", "rbxassetid://9119699132", "rbxassetid://9119700215",
				"rbxassetid://9126013776"
			},
			 vol = 0.5, speed = 0.9
		},
		
		Over = { 
			ids = { "rbxassetid://9119750035", "rbxassetid://9119699314", "rbxassetid://9119699203",
				"rbxassetid://9119699058"
			},
			 vol = 1, speed = 0.7
		},
		
		Hit = { ids = { "rbxassetid://7566226924", "rbxassetid://5754300955", "rbxassetid://5754301788" },
			vol = 0.5, speed = 1.1
		}
	}
	LR.enabled = false
	LR.connections = {}
	LR.pollThread = nil
	LR.hookedSabres = setmetatable({}, { __mode = "k" })
	LR.watchedContainers = setmetatable({}, { __mode = "k" })
	LR.preloadedSounds = setmetatable({}, { __mode = "k" })
	LR.originals = setmetatable({}, { __mode = "k" })
	LR.originalHitVolume = nil
	LR.hookedHitRemote = nil
	local ContentProvider = cloneref(game:GetService("ContentProvider"))
	local CollectionService = cloneref(game:GetService("CollectionService"))
	local SoundService = cloneref(game:GetService("SoundService"))
	local ReplicatedStorageLR = cloneref(game:GetService("ReplicatedStorage"))
	local function trackConn(conn)
		table.insert(LR.connections, conn)
	end
	local function findPath(root, ...)
		local cur = root
		local names = { ... }
		for i = 1, #names do
			if cur then
				cur = cur:FindFirstChild(names[i])
			else
				cur = nil
			end
			if not cur then
				return nil
			end
		end
		return cur
	end
	local function getPlayerGui()
		return LocalPlayer:FindFirstChildOfClass("PlayerGui")
	end
	local function getWorkspaceCharacter()
		return findPath(workspace, "Players", LocalPlayer.Name)
	end
	local function getCharContainers()
		local containers = {}
		local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")
		local workspaceCharacter = getWorkspaceCharacter()
		local character = LocalPlayer.Character
		if backpack then
			table.insert(containers, backpack)
		end
		if workspaceCharacter then
			table.insert(containers, workspaceCharacter)
		end
		if character and character ~= workspaceCharacter then
			table.insert(containers, character)
		end
		return containers
	end
	local function findTargetTools(container)
		local tools = {}
		if not container then
			return tools
		end
		for _, toolName in TARGET_TOOL_NAMES do
			local tool = container:FindFirstChild(toolName)
			if tool and tool:IsA("Tool") then
				table.insert(tools, tool)
			end
		end
		return tools
	end
	local function isTargetEquipped()
		return #findTargetTools(getWorkspaceCharacter()) > 0
	end
	local function getToolModel(tool)
		local model = tool:FindFirstChild("Model")
		if model then
			return model
		end
		local reference = tool:FindFirstChild("ModelReference")
		if reference and reference:IsA("ObjectValue") then
			return reference.Value
		end
		return nil
	end
	local function getHandle(model)
		if not model then
			return nil
		end
		local modelVal = model:FindFirstChild("Handle") or model:FindFirstChild("Handle", true)
		local handle = modelVal
		if modelVal and handle:IsA("BasePart") then
			return handle
		end
		return nil
	end
	local function isAlreadyLe(model)
		return model:FindFirstChild("sab.005") ~= nil or model:FindFirstChild("sab.004") ~= nil
	end
	local function getSoundBank()
		local pg = getPlayerGui()
		return pg and pg:FindFirstChild(BANK_NAME)
	end
	local function ensureSoundSet(bank, name, set)
		local folder = bank:FindFirstChild(name)
		if not folder then
			folder = Instance.new("Folder")
			folder.Name = name
			folder.Parent = bank
		end
		local existing = {}
		for _, child in folder:GetChildren() do
			if child:IsA("Sound") then
				existing[child.SoundId] = child
				child.Volume = set.vol
				child.PlaybackSpeed = set.speed
			end
		end
		local validIds = {}
		for _, id in set.ids do
			validIds[id] = true
			if not existing[id] then
				New("Sound", { Name = name, SoundId = id, Volume = set.vol, PlaybackSpeed = set.speed }, folder)
			end
		end
		for _, child in folder:GetChildren() do
			if child:IsA("Sound") and not validIds[child.SoundId] then
				child:Destroy()
			end
		end
	end
	local function ensureBank()
		local pg = getPlayerGui()
		if not pg then
			return
		end
		local bank = pg:FindFirstChild(BANK_NAME)
		if not bank then
			bank = Instance.new("Folder")
			bank.Name = BANK_NAME
			bank.Parent = pg
		end
		for name, set in LE_MIX do
			ensureSoundSet(bank, name, set)
		end
		local legacySwing = bank:FindFirstChild("Swing")
		if legacySwing then
			legacySwing:Destroy()
		end
		local pending = {}
		for _, descendant in bank:GetDescendants() do
			if descendant:IsA("Sound") and not LR.preloadedSounds[descendant] then
				LR.preloadedSounds[descendant] = true
				table.insert(pending, descendant)
			end
		end
		if #pending > 0 then
			task.spawn(function()
				pcall(ContentProvider.PreloadAsync, ContentProvider, pending)
			end)
		end
	end
	local function playRandom(setNames)
		local bank = getSoundBank()
		if not bank then
			return
		end
		local pool = {}
		for _, setName in setNames do
			local folder = bank:FindFirstChild(setName)
			if folder then
				for _, child in folder:GetChildren() do
					if child:IsA("Sound") then
						table.insert(pool, child)
					end
				end
			end
		end
		if #pool == 0 then
			return
		end
		pool[math.random(#pool)]:Play()
	end
	local function muteSabreSounds(sabre)
		local handle = getHandle(getToolModel(sabre))
		if not handle then
			return
		end
		for _, folderName in SERVER_SOUND_FOLDERS do
			local folder = handle:FindFirstChild(folderName)
			if folder then
				for _, d in folder:GetDescendants() do
					if d:IsA("Sound") then
						pcall(d.Destroy, d)
					end
				end
			end
		end
	end
	local function syncSharedHitSound()
		local hitSound = findPath(SoundService, "SFX", "HitSound")
		if not hitSound or not hitSound:IsA("Sound") then
			return
		end
		if isTargetEquipped() then
			if hitSound.Volume ~= 0 then
				LR.originalHitVolume = hitSound.Volume
				hitSound.Volume = 0
			end
			return
		end
		if LR.originalHitVolume and hitSound.Volume == 0 then
			hitSound.Volume = LR.originalHitVolume
		end
	end
	local function hookSabre(sabre)
		if sabre:GetAttribute(HOOKED_ATTRIBUTE) then
			return
		end
		sabre:SetAttribute(HOOKED_ATTRIBUTE, true)
		local conn = L.track(sabre.Activated:Connect(function()
			playRandom(SWING_SETS)
		end))
		LR.hookedSabres[sabre] = conn
	end
	local function hookHitmarker()
		local remote = findPath(ReplicatedStorageLR, "Events", "Gameplay", "PlayHitSound")
		if not remote then
			return
		end
		if LR.hookedHitRemote == remote then
			return
		end
		LR.hookedHitRemote = remote
		local conn = L.track(remote.OnClientEvent:Connect(function()
			if not isTargetEquipped() then
				return
			end
			playRandom(HIT_SETS)
		end))
		trackConn(conn)
	end
	local function findLeModel()
		for _, container in getCharContainers() do
			local tool = container:FindFirstChild("Le Revenant")
			if tool and tool:IsA("Tool") then
				local model = getToolModel(tool)
				if model then
					return model
				end
			end
		end
		local viewport = findPath(getPlayerGui(), "NewUI", "Shop", "Root", "Weapons", "ShopDisplay", "Listing", "Le Revenant", "Viewport")
		if not viewport then
			return nil
		end
		return viewport:FindFirstChild("LeRevenant") or viewport:FindFirstChild("Le Revenant")
	end
	local function restoreSabreModel(sabreModel)
		local record = LR.originals[sabreModel]
		if not record then
			return
		end
		for _, weld in record.addedWelds do
			if weld and weld.Parent then
				weld:Destroy()
			end
		end
		for _, clone in record.addedClones do
			if clone and clone.Parent then
				clone:Destroy()
			end
		end
		local handle = record.handle
		if handle and handle.Parent then
			if record.isMeshPart then
				handle.MeshId = record.handleMeshId or ""
			end
			handle.Material = record.handleMaterial
			handle.Color = record.handleColor
			handle.Transparency = record.handleTransparency
		end
		for _, entry in record.removedJoints do
			if entry.joint and not entry.joint.Parent then
				entry.joint.Parent = entry.parent
			end
		end
		for _, entry in record.removedParts do
			if entry.part and not entry.part.Parent then
				entry.part.Parent = entry.parent
			end
		end
		LR.originals[sabreModel] = nil
	end
	local function safeModelSwapInPlace(sabreModel, leModel)
		if LR.originals[sabreModel] then
			return
		end
		if isAlreadyLe(sabreModel) then
			return
		end
		if sabreModel == leModel then
			return
		end
		local destHandle = getHandle(sabreModel)
		local srcHandle = getHandle(leModel)
		if not destHandle or not srcHandle then
			return
		end
		local replacements = {}
		for _, part in leModel:GetChildren() do
			if part ~= srcHandle and part:IsA("BasePart") then
				local clone = part:Clone()
				if clone then
					for _, d in clone:GetDescendants() do
						local dVal = d:IsA("Sound") or d:IsA("JointInstance")
						if dVal or d:IsA("WeldConstraint") then
							d:Destroy()
						end
					end
					table.insert(replacements, { clone = clone, offset = srcHandle.CFrame:ToObjectSpace(part.CFrame) })
				end
			end
		end
		if #replacements == 0 then
			return
		end
		local record = { handle = destHandle, isMeshPart = destHandle:IsA("MeshPart"),
			handleMeshId = destHandle:IsA("MeshPart") and destHandle.MeshId or nil,
			handleMaterial = destHandle.Material, handleColor = destHandle.Color,
			handleTransparency = destHandle.Transparency, removedParts = {}, removedJoints = {},
			addedClones = {}, addedWelds = {}
		}
		if destHandle:IsA("MeshPart") then
			destHandle.MeshId = ""
			destHandle.Material = Enum.Material.Marble
			destHandle.Color = Color3.fromRGB(230, 192, 130)
			destHandle.Transparency = 1
		end
		for _, child in sabreModel:GetChildren() do
			if child ~= destHandle and child:IsA("BasePart") then
				table.insert(record.removedParts, { part = child, parent = sabreModel })
				child.Parent = nil
			end
		end
		for _, child in destHandle:GetChildren() do
			local childValVal = child:IsA("Weld") or child:IsA("WeldConstraint")
			if childValVal or child:IsA("Motor6D") then
				table.insert(record.removedJoints, { joint = child, parent = destHandle })
				child.Parent = nil
			end
		end
		for _, r in replacements do
			local clone = r.clone
			clone.Parent = sabreModel
			clone.CFrame = destHandle.CFrame * r.offset
			clone.CanCollide = false
			clone.Anchored = false
			local weld = New("WeldConstraint", { Part0 = destHandle, Part1 = clone }, destHandle)
			table.insert(record.addedClones, clone)
			table.insert(record.addedWelds, weld)
		end
		LR.originals[sabreModel] = record
	end
	local function applyToTool(sabre)
		hookSabre(sabre)
		muteSabreSounds(sabre)
		local sabreModel = getToolModel(sabre)
		if not sabreModel then
			return
		end
		if not sabreModel:HasTag(ARMS_VISIBLE_TAG) then
			pcall(CollectionService.AddTag, CollectionService, sabreModel, ARMS_VISIBLE_TAG)
		end
		if not REPLACE_MODEL then
			return
		end
		if LR.originals[sabreModel] then
			return
		end
		if isAlreadyLe(sabreModel) then
			return
		end
		local leModel = findLeModel()
		if not leModel or leModel == sabreModel then
			return
		end
		pcall(safeModelSwapInPlace, sabreModel, leModel)
	end
	local function watchContainers()
		for _, container in getCharContainers() do
			if LR.watchedContainers[container] then
				continue
			end
			LR.watchedContainers[container] = true
			local conn = L.track(container.ChildAdded:Connect(function(child)
				if not LR.enabled then
					return
				end
				if not table.find(TARGET_TOOL_NAMES, child.Name) then
					return
				end
				task.wait(EQUIP_DELAY)
				if LR.enabled then
					LR.refresh()
				end
			end))
			trackConn(conn)
		end
	end
	function LR.refresh()
		if not LR.enabled then
			return
		end
		pcall(function()
			ensureBank()
			hookHitmarker()
			watchContainers()
			for _, container in getCharContainers() do
				for _, tool in findTargetTools(container) do
					applyToTool(tool)
				end
			end
			syncSharedHitSound()
		end)
	end
	function LR.start()
		if LR.enabled then
			return
		end
		LR.enabled = true
		pcall(function()
			ensureBank()
			hookHitmarker()
			LR.refresh()
		end)
		LR.pollThread = task.spawn(function()
			while LR.enabled do
				task.wait(POLL_INTERVAL)
				LR.refresh()
			end
		end)
		trackConn(L.track(LocalPlayer.CharacterAdded:Connect(function()
			task.wait(EQUIP_DELAY)
			if LR.enabled then
				LR.refresh()
			end
		end)))
	end
	function LR.stop()
		if not LR.enabled then
			return
		end
		LR.enabled = false
		if LR.pollThread then
			task.cancel(LR.pollThread)
			LR.pollThread = nil
		end
		for _, conn in LR.connections do
			pcall(function()
				conn:Disconnect()
			end)
		end
		table.clear(LR.connections)
		for sabre, conn in LR.hookedSabres do
			pcall(function()
				conn:Disconnect()
			end)
			if sabre then
				pcall(function()
					sabre:SetAttribute(HOOKED_ATTRIBUTE, nil)
				end)
			end
		end
		LR.hookedSabres = setmetatable({}, { __mode = "k" })
		LR.watchedContainers = setmetatable({}, { __mode = "k" })
		for sabreModel, _ in LR.originals do
			if sabreModel and sabreModel.Parent then
				pcall(restoreSabreModel, sabreModel)
			else
				LR.originals[sabreModel] = nil
			end
		end
		local hitSound = findPath(SoundService, "SFX", "HitSound")
		if hitSound and hitSound:IsA("Sound") and LR.originalHitVolume then
			pcall(function()
				hitSound.Volume = LR.originalHitVolume
			end)
		end
		LR.hookedHitRemote = nil
	end
end
L.sabreSwap = L.sabreSwap or {}
do
	local SS = L.sabreSwap
	local TARGET_TOOL_NAMES = { "Heavy Sabre" }
	local POLL_INTERVAL = 4
	local EQUIP_DELAY = 0.7
	SS.enabled = false
	SS.connections = {}
	SS.pollThread = nil
	SS.watchedContainers = setmetatable({}, { __mode = "k" })
	SS.originals = setmetatable({}, { __mode = "k" })
	local function trackConn(conn) table.insert(SS.connections, conn) end
	local function getWorkspaceCharacter()
		local wp = workspace:FindFirstChild("Players")
		return wp and wp:FindFirstChild(LocalPlayer.Name)
	end
	local function getCharContainers()
		local containers = {}
		local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")
		local wc = getWorkspaceCharacter()
		local character = LocalPlayer.Character
		if backpack then table.insert(containers, backpack) end
		if wc then table.insert(containers, wc) end
		if character and character ~= wc then table.insert(containers, character) end
		return containers
	end
	local function findTargetTools(container)
		local tools = {}
		if not container then return tools end
		for _, n in TARGET_TOOL_NAMES do
			local tool = container:FindFirstChild(n)
			if tool and tool:IsA("Tool") then table.insert(tools, tool) end
		end
		return tools
	end
	local function getToolModel(tool)
		local m = tool:FindFirstChild("Model")
		if m then return m end
		local ref = tool:FindFirstChild("ModelReference")
		if ref and ref:IsA("ObjectValue") then return ref.Value end
		if tool:FindFirstChild("Handle") then return tool end
		return nil
	end
	local function getHandle(model)
		if not model then return nil end
		local h = model:FindFirstChild("Handle") or model:FindFirstChild("Handle", true)
		if h and h:IsA("BasePart") then return h end
		return nil
	end
	local function getAnchor(model)
		if not model then return nil end
		local pp = model.PrimaryPart
		if pp and pp:IsA("BasePart") then return pp end
		for _, c in model:GetChildren() do if c:IsA("BasePart") then return c end end
		for _, d in model:GetDescendants() do if d:IsA("BasePart") then return d end end
		return nil
	end
	local function findSourceModel()
		local rf = cloneref(game:GetService("ReplicatedFirst"))
		local zr = rf:FindFirstChild("ZombieReplication")
		local zrs = zr and zr:FindFirstChild("ZombieReplications")
		local folder = zrs and zrs:FindFirstChild("Cuirassier")
		local mz = folder and folder:FindFirstChild("m_Zombie")
		local sword = mz and mz:FindFirstChild("Sword")
		if sword and sword:IsA("Model") then return sword end
		local assets = ReplicatedStorage:FindFirstChild("GameAssets")
		local zombies = assets and assets:FindFirstChild("Zombies")
		local cuir = zombies and zombies:FindFirstChild("Cuirassier")
		if cuir then
			for _, d in cuir:GetDescendants() do
				if d:IsA("Model") and d.Name == "Sword" then return d end
			end
		end
		for _, d in workspace:GetDescendants() do
			if d:IsA("Model") and d.Name == "Sword" and d:FindFirstChild("Blade") then return d end
		end
		return nil
	end
	local function restoreModel(model)
		local rec = SS.originals[model]
		if not rec then return end
		for _, weld in rec.addedWelds do if weld and weld.Parent then weld:Destroy() end end
		for _, clone in rec.addedClones do if clone and clone.Parent then clone:Destroy() end end
		for _, e in rec.restored do
			local p = e.part
			if p and p.Parent then
				if e.isMeshPart then p.MeshId = e.meshId or "" end
				p.Material = e.material
				p.Color = e.color
				p.Transparency = e.transparency
			end
		end
		SS.originals[model] = nil
	end
	local function safeSwap(destModel, srcModel)
		if SS.originals[destModel] then return end
		if destModel == srcModel then return end
		local destAnchor = getHandle(destModel) or getAnchor(destModel)
		local srcAnchor = getHandle(srcModel) or srcModel.PrimaryPart or getAnchor(srcModel)
		if not destAnchor or not srcAnchor then return end
		local srcClone = srcModel:Clone()
		for _, d in srcClone:GetDescendants() do
			if d:IsA("Sound") or d:IsA("JointInstance") or d:IsA("Motor6D") then d:Destroy() end
		end
		local srcParts = {}
		for _, d in srcClone:GetDescendants() do
			if d:IsA("BasePart") then table.insert(srcParts, d) end
		end
		if #srcParts == 0 then srcClone:Destroy() return end
		local rec = { restored = {}, addedClones = { srcClone }, addedWelds = {} }
		for _, p in destModel:GetDescendants() do
			if p:IsA("BasePart") then
				table.insert(rec.restored, { part = p, isMeshPart = p:IsA("MeshPart"),
					meshId = p:IsA("MeshPart") and p.MeshId or nil,
					material = p.Material, color = p.Color, transparency = p.Transparency })
				if p:IsA("MeshPart") then p.MeshId = "" end
				p.Transparency = 1
			end
		end
		srcClone.Parent = destModel
		local off = srcAnchor.CFrame:Inverse()
		for _, part in srcParts do
			part.CFrame = destAnchor.CFrame * off * part.CFrame
			part.CanCollide = false
			part.Anchored = false
			local weld = New("WeldConstraint", { Part0 = destAnchor, Part1 = part }, destAnchor)
			table.insert(rec.addedWelds, weld)
		end
		SS.originals[destModel] = rec
	end
	local function applyToTool(tool)
		local model = getToolModel(tool)
		if not model then return end
		if SS.originals[model] then return end
		local src = findSourceModel()
		if not src then return end
		pcall(safeSwap, model, src)
	end
	local function watchContainers()
		for _, container in getCharContainers() do
			if SS.watchedContainers[container] then continue end
			SS.watchedContainers[container] = true
			local conn = L.track(container.ChildAdded:Connect(function(child)
				if not SS.enabled then return end
				if not table.find(TARGET_TOOL_NAMES, child.Name) then return end
				task.wait(EQUIP_DELAY)
				if SS.enabled then SS.refresh() end
			end))
			trackConn(conn)
		end
	end
	function SS.refresh()
		if not SS.enabled then return end
		pcall(function()
			watchContainers()
			for _, container in getCharContainers() do
				for _, tool in findTargetTools(container) do applyToTool(tool) end
			end
		end)
	end
	function SS.start()
		if SS.enabled then return end
		SS.enabled = true
		pcall(SS.refresh)
		SS.pollThread = L.spawn(function()
			while SS.enabled do
				task.wait(POLL_INTERVAL)
				SS.refresh()
			end
		end)
		trackConn(L.track(LocalPlayer.CharacterAdded:Connect(function()
			task.wait(EQUIP_DELAY)
			if SS.enabled then SS.refresh() end
		end)))
	end
	function SS.stop()
		if not SS.enabled then return end
		SS.enabled = false
		if SS.pollThread then task.cancel(SS.pollThread) SS.pollThread = nil end
		for _, conn in SS.connections do pcall(function() conn:Disconnect() end) end
		table.clear(SS.connections)
		SS.watchedContainers = setmetatable({}, { __mode = "k" })
		for model, _ in SS.originals do
			if model and model.Parent then pcall(restoreModel, model) else SS.originals[model] = nil end
		end
	end
end
local LeftGroup = Tabs.LocalPlayer:AddGroupbox({ Side = "Left", Name = "\u{4E3B}\u{8981}\u{529F}\u{80FD}", IconName = "user",
	Description = "\u{901F}\u{5EA6}\u{8DF3}\u{8DC3}"
})
local RightGroup = Tabs.LocalPlayer:AddGroupbox({ Side = "Right", Name = "\u{7F8E}\u{5316}", IconName = "sparkles",
	Description = "\u{5916}\u{89C2}\u{7279}\u{6548}"
})
RightGroup:AddDivider()
L.regimentCn = {
	["Linien-Infanterie Regiment Nr.1"] = "奥军第1线列步兵团",
	["Linien-Infanterie Regiment Nr.29"] = "奥军第29线列步兵团",
	["Grenadier-Bataillone des L.I.R. Nr.16"] = "奥军第16线列团掷弹兵营",
	["Linien-Infanterie Regiment Nr.60"] = "奥军第60线列步兵团",
	["Feldjaegerbattaillone Nr.1"] = "奥军第1猎兵营",
	["Kaernten Landwehr Bataillone"] = "奥军克恩顿民兵营",
	["Katholische Kirche"] = "天主教会",
	["Feld-Arzt"] = "野战军医",
	["Husaren-Regiment Nr.1"] = "奥军第1骠骑兵团",
	["Kürassier Regiment Nr. 7 Lothringen"] = "奥军第7洛林胸甲骑兵团",
	["23rd Regiment of Foot"] = "英军第23步兵团",
	["9th Regiment of Foot"] = "英军第9步兵团",
	["87th Regiment of Foot"] = "英军第87步兵团",
	["Grenadiers of the Coldstream Guards"] = "英军冷溪卫队掷弹兵",
	["42nd Regiment of Foot"] = "英军第42步兵团",
	["Brunswick Leib-Bataillon"] = "不伦瑞克亲卫营",
	["Brunswick Avantgarde-Bataillon"] = "不伦瑞克前卫营",
	["KGL 2nd Light Battalion"] = "英王德意志军团第2轻步兵营",
	["95th Regiment of Foot"] = "英军第95步兵团",
	["Chasseurs Britanniques"] = "不列颠猎兵团",
	["71st Regiment of Foot"] = "英军第71步兵团",
	["Royal Artillery of Foot"] = "英国皇家步炮兵团",
	["Royal Marines"] = "英国皇家海军陆战队",
	["Royal Navy"] = "英国皇家海军",
	["The Church of England"] = "英国国教会",
	["Medical Department"] = "英军医疗部",
	["Whinyates 2nd Rocket Troop"] = "英军第2火箭队",
	["14th Light Dragoon Regiment"] = "英军第14轻龙骑兵团",
	["1st Life Guards"] = "英军第1近卫骑兵团",
	["Royal Scots Greys"] = "皇家苏格兰灰骑兵团",
	["2det Jydske Infanterie-Regiment"] = "丹军第2日德兰步兵团",
	["Oldenborgske Infanterie-Regiment"] = "丹军奥尔登堡步兵团",
	["Kiøbenhavns Infanterie-Regiment"] = "丹军哥本哈根步兵团",
	["Kongens Livjæger Corps"] = "丹军国王近卫猎兵队",
	["Danske Landeværn"] = "丹麦地方民兵",
	["Kystmilicien"] = "丹麦海岸民兵",
	["Oplandske gevorbne Infanterie-Regiment"] = "丹军奥普兰募兵步兵团",
	["Vardøhus Garnisons-Compagnie"] = "丹军瓦尔德胡斯守备连",
	["Bergenhusiske Infanterie-Regiment"] = "丹军卑尔根胡斯步兵团",
	["1ste Trondhiemske Infanterie-Regiment"] = "丹军第1特隆赫姆步兵团",
	["1ste Nordenfieldske Skieløber-Bataillon"] = "丹军第1努登菲尔斯滑雪营",
	["Kongelige Artillerie-Corps"] = "丹麦皇家炮兵团",
	["Fyenske Regiment lette Dragoner"] = "丹军菲英轻龙骑兵团",
	["Matros-Compagniet"] = "丹麦水兵连",
	["Folkekirken"] = "丹麦福音教会",
	["Feldtmedicinal-Væsenet"] = "丹军战地医疗队",
	["1er Régiment d'Infanterie de Ligne"] = "法军第1线列步兵团",
	["Grenadiers du 1er Régiment d'Infanterie de Ligne"] = "法军第1线列团掷弹兵",
	["3ème Régiment Étranger"] = "法军第3外籍团",
	["1er Légion de la Vistule"] = "法军维斯瓦第1军团",
	["1er Régiment de Grenadiers de la Garde"] = "法军近卫第1掷弹兵团",
	["2ème Régiment du Génie"] = "法军第2工兵团",
	["3ème Régiment d'Infanterie Suisse"] = "法军瑞士第3步兵团",
	["Les Canonniers Gardes-côtes"] = "法军海岸炮手",
	["Voltigeurs du 15ème Régiment d'Infanterie Légère"] = "法军第15轻步兵团尖兵",
	["Bataillon De Neuchâtel"] = "纳沙泰尔营",
	["Équipage de Haut-bord de Marine Infanterie"] = "法国海军登船步兵队",
	["Marins de la Garde impériale"] = "帝国近卫水兵",
	["Église Catholique de France"] = "法国天主教会",
	["Chaplain"] = "牧师",
	["Surgeon"] = "医生",
	["Les services médicaux français"] = "法军医疗队",
	["1er Régiment de Chevaux-Légèrs Lanciers de la Garde"] = "近卫第1枪骑兵团",
	["2ème Régiment de Dragons"] = "法军第2龙骑兵团",
	["1er Régiment de Cuirassiers"] = "法军第1胸甲骑兵团",
	["1er Régiment de Carabiniers"] = "法军第1卡宾骑兵团",
	["Armée Royale Française"] = "法国王家军",
	["Regimento de Infantaria N.º2"] = "葡军第2步兵团",
	["Batalhão de Caçadores N.º6"] = "葡军第6猎兵营",
	["Portugal Igreja Católica"] = "葡萄牙天主教会",
	["Hospitaes Militares"] = "葡军军医院",
	["1. Reserve-Infanterie-Regiment"] = "普军第1预备步兵团",
	["4. Ost-Preussisches Infanterie-Regiment"] = "普军第4东普鲁士步兵团",
	["Colbergsches Infanterie-Regiment"] = "普军科尔贝格步兵团",
	["Lutzowsches Freikorps"] = "吕措自由军团",
	["Landwehr Regiment von Schlesien"] = "西里西亚民兵团",
	["1. Garde-Regiment zu Fuß"] = "普军近卫第1步兵团",
	["6. Reserve-Infanterie-Regiment"] = "普军第6预备步兵团",
	["7. Reserve-Infanterie-Regiment"] = "普军第7预备步兵团",
	["Schlesisches Schützen-Bataillon"] = "西里西亚猎兵营",
	["Lutherische Kirchen"] = "路德教会",
	["Preußische Heersanitätskorps"] = "普鲁士陆军卫生队",
	["1. Pommersches Landwehr Kavallerie"] = "波美拉尼亚第1地方骑兵",
	["1. Leib Husaren Regiment"] = "普军第1近卫骠骑兵团",
	["2. Ostpreußisches Kürassier-Regiment"] = "普军第2东普鲁士胸甲骑兵团",
	["13. Pułk Piechoty"] = "波军第13步兵团",
	["16. Pułk Piechoty"] = "波军第16步兵团",
	["Grenadierzy z 16 Pułk Piechoty"] = "波军第16团掷弹兵",
	["14. Pułk Kirasjerów"] = "波军第14胸甲骑兵团",
	["17. Pułk Ułanów"] = "波军第17枪骑兵团",
	["Kapelanowie przy Woysku"] = "波军随军神父",
	["Korpus Medyczny"] = "波军军医队",
	["Tobolsk Pehotniy Polk"] = "俄军托博尔斯克步兵团",
	["Leib-gvardii Grenaderskij"] = "俄军近卫掷弹兵团",
	["Sankt-Peterburzhskoye Opolcheniye"] = "圣彼得堡民兵",
	["Yegerskiy velikoy knyagini Yekateriny Pavlovny batal'on"] = "俄军大公夫人猎兵营",
	["Russkaja pravoslavnaja cerkov"] = "俄罗斯东正教会",
	["Meditsinskaya sluzhba"] = "俄军医疗服务",
	["Ekaterinoslavskiy Kirasirskiy Polk"] = "俄军叶卡捷琳诺斯拉夫胸甲骑兵团",
	["Uppland Regiment"] = "瑞典乌普兰团",
	["Södermanland Regiment"] = "瑞典南曼兰团",
	["Wermlands Fältjägarregemente"] = "瑞典韦姆兰猎兵团",
	["Svea Lif Garde"] = "瑞典近卫步兵团",
	["Svenska kyrkan"] = "瑞典教会",
	["Fältskär"] = "瑞典战地军医",
	["Lifregementets Brigadens Cuirassier Corps"] = "瑞典近卫旅胸甲骑兵队",
	["Mörnerska Husarregementet"] = "瑞典默纳骠骑兵团",
	["5. Linien-Infanterie-Regiment"] = "巴伐利亚第5线列步兵团",
	["8. Linien-Infanterie-Regiment"] = "巴伐利亚第8线列步兵团",
	["Landesbewaffnung"] = "巴伐利亚国民武装",
	["1. Fuss Artillerie Regiment"] = "巴伐利亚第1步炮兵团",
	["Sanitätskorps"] = "巴伐利亚卫生队",
	["1. Chevaulegers-Regiment"] = "巴伐利亚第1轻骑兵团",
	["Garde Du Corps"] = "巴伐利亚近卫骑兵团",
	["U.S. Marine Corps"] = "美国海军陆战队",
	["1st Infantry Regiment"] = "美军第1步兵团",
	["Boarding Party"] = "登船小队",
	["Army Medical Department"] = "美军医疗部",
	["U.S. Army Chaplains"] = "美军随军牧师",
	["Occupation Tree 1"] = "占领方装扮1",
	["Occupation Tree 2"] = "占领方装扮2",
	["Occupation Tree 3"] = "占领方装扮3",
	["Medical Service"] = "医疗服务",
	["Survivor Tree 1"] = "幸存者装扮1",
	["Survivor Tree 2"] = "幸存者装扮2",
	["Survivor Tree 3"] = "幸存者装扮3",
	["Survivor Tree 4"] = "幸存者装扮4",
	["Medic Service"] = "医疗兵装扮",
	["Citizens"] = "平民",
	["Irregulars #1"] = "非正规军1",
	["Irregulars #2"] = "非正规军2",
	["Irregulars #3"] = "非正规军3",
	["Irregulars #4"] = "非正规军4",
	["Batallón Permanente .1"] = "西班牙常备营",
	["Moss Jernværks Betjente"] = "莫斯铁厂警备队",
}
local regimentPackNames = {}
local regimentPackLabels = {}
local regimentPackMap = {}
local function regimentCnLabel(name)
	if L.regimentCn[name] then
		return L.regimentCn[name]
	end
	local trimmed = name:gsub("^%s+", ""):gsub("%s+$", "")
	return L.regimentCn[trimmed] or name
end
do
	local regimentAssets = ReplicatedStorage:WaitForChild("GameAssets", 10)
	local cosmetics = regimentAssets and regimentAssets:FindFirstChild("Cosmetics")
	local uniforms = cosmetics and cosmetics:FindFirstChild("Uniforms")
	if uniforms then
		local regimentSeen = {}
		for _, regimentGroup in uniforms:GetChildren() do
			if regimentGroup.Name ~= "SurgeonUniform" then
				for _, outfitItem in regimentGroup:GetChildren() do
					if not regimentSeen[outfitItem.Name] then
						regimentSeen[outfitItem.Name] = true
						local regimentLabel = regimentCnLabel(outfitItem.Name)
						table.insert(regimentPackNames, outfitItem.Name)
						table.insert(regimentPackLabels, regimentLabel)
						regimentPackMap[regimentLabel] = outfitItem.Name
					end
				end
			end
		end
	end
end
L.regimentPack = "ORIGINAL"
L.regimentRank = "Ranker"
L.regimentBackup = nil
L.regimentBackupFace = nil
L.regimentBackupDecals = nil
L.regimentFaded = {}
L.regimentActive = false
table.insert(regimentPackLabels, 1, "\u{539F}\u{88C5}\u{626E}")
regimentPackMap["\u{539F}\u{88C5}\u{626E}"] = "ORIGINAL"

local UniformLoader
pcall(function()
	local ui = ReplicatedStorage:WaitForChild("UI", 10)
	local modules = ui and ui:FindFirstChild("Modules")
	local mod = modules and modules:FindFirstChild("UniformLoader")
	if mod then
		UniformLoader = require(mod)
	end
end)

local REGIMENT_KEEP_FOLDERS = { UserStates = true, Health = true, Animate = true, State = true }

local function shouldHide(child)
	if child == L.regimentBackup then
		return false
	end
	if child:IsA("Tool") or child:IsA("BasePart") or child:IsA("Humanoid") then
		return false
	end
	if child:IsA("Script") or child:IsA("LocalScript") or child:IsA("ModuleScript") then
		return false
	end
	if REGIMENT_KEEP_FOLDERS[child.Name] then
		return false
	end
	if child:HasTag("ClientUniform") then
		return false
	end
	if child:IsA("Shirt") or child:IsA("Pants") or child:IsA("BodyColors") then
		return true
	end
	if child:IsA("Accessory") then
		local accType = child.AccessoryType
		return accType ~= Enum.AccessoryType.Hair and accType ~= Enum.AccessoryType.Eyebrow and accType ~= Enum.AccessoryType.Eyelash
	end
	if child.Name == "Hat" or child.Name == "Pack" or child.Name == "GreatCoat" or child.Name == "3D_Clothing" then
		return true
	end
	if child:IsA("Model") then
		local lower = string.lower(child.Name)
		if lower:find("hat", 1, true) or lower:find("pack", 1, true) or lower:find("coat", 1, true) then
			return true
		end
	end
	return false
end

local function fadePart(part)
	if not part:IsA("BasePart") then
		return
	end
	if L.regimentFaded[part] == nil then
		L.regimentFaded[part] = part.Transparency
	end
	part.Transparency = 1
end

local function hidePart(child)
	if not L.regimentBackup or child:HasTag("ClientUniform") then
		return
	end
	if child.Parent ~= LocalPlayer.Character then
		return
	end
	if child:IsA("Shirt") or child:IsA("Pants") or child:IsA("BodyColors") then
		if shouldHide(child) then
			child.Parent = L.regimentBackup
		end
		return
	end
	if not shouldHide(child) then
		return
	end
	fadePart(child)
	for _, obj in child:GetDescendants() do
		fadePart(obj)
	end
end

local function hideOriginal(char)
	if L.regimentBackup then
		return
	end
	local backup = Instance.new("Folder")
	backup.Name = "RegimentOriginalBackup"
	backup.Parent = char
	L.regimentBackup = backup
	local facePart = char:FindFirstChild("Face")
	local faceDecal = facePart and facePart:FindFirstChildOfClass("Decal")
	if faceDecal then
		L.regimentBackupFace = { Texture = faceDecal.Texture, Transparency = faceDecal.Transparency }
		faceDecal.Transparency = 1
	end
	L.regimentBackupDecals = {}
	for _, part in char:GetChildren() do
		if part:IsA("BasePart") then
			for _, dec in part:GetChildren() do
				if dec:IsA("Decal") and (dec.Name == "Clothing" or dec.Name == "Pants") then
					L.regimentBackupDecals[dec] = dec.Transparency
					dec.Transparency = 1
				end
			end
		end
	end
	for _, child in char:GetChildren() do
		hidePart(child)
	end
end

local function restoreFace(char)
	if not L.regimentBackupFace then
		return
	end
	local facePart = char:FindFirstChild("Face")
	if facePart then
		local decal = facePart:FindFirstChildOfClass("Decal")
		if not decal then
			decal = Instance.new("Decal")
			decal.Name = "Face"
			decal.Parent = facePart
		end
		decal.Texture = L.regimentBackupFace.Texture
		decal.Transparency = L.regimentBackupFace.Transparency
	end
end

local function restoreOriginal(char)
	for _, obj in char:GetDescendants() do
		if not obj:IsA("Tool") and obj:HasTag("ClientUniform") then
			obj:Destroy()
		end
	end
	if L.regimentBackup then
		for _, child in L.regimentBackup:GetChildren() do
			child.Parent = char
		end
		L.regimentBackup:Destroy()
		L.regimentBackup = nil
	end
	if L.regimentBackupDecals then
		for dec, transparency in L.regimentBackupDecals do
			if dec.Parent then
				dec.Transparency = transparency
			end
		end
		L.regimentBackupDecals = nil
	end
	for part, transparency in L.regimentFaded do
		if part.Parent then
			part.Transparency = transparency
		end
	end
	L.regimentFaded = {}
	restoreFace(char)
	L.regimentBackupFace = nil
end

local function wearRegiment(char, pack, rank)
	if not UniformLoader then
		return false
	end
	hideOriginal(char)
	pcall(function()
		UniformLoader:Load(pack, rank, char, false, false, nil, nil)
	end)
	restoreFace(char)
	return true
end

local regimentWatch = nil

local function watchCharacter(char)
	if regimentWatch then
		pcall(function()
			regimentWatch:Disconnect()
		end)
		regimentWatch = nil
	end
	if not char then
		return
	end
	regimentWatch = L.track(char.ChildAdded:Connect(function(child)
		if not L.regimentActive or not L.regimentBackup then
			return
		end
		task.defer(function()
			task.wait(0.2)
			hidePart(child)
		end)
	end))
end

L.track(LocalPlayer.CharacterAdded:Connect(function()
	L.regimentBackup = nil
	L.regimentBackupDecals = nil
	L.regimentBackupFace = nil
	L.regimentFaded = {}
	L.regimentActive = false
end))

if #regimentPackNames > 0 then
	RightGroup:AddDropdown("RegimentPackSelect", { Text = "\u{519B}\u{56E2}\u{5305}\u{88C5}\u{626E}", Values = regimentPackLabels, Value = regimentPackLabels[1],
		["Callback"] = function(v)
			L.regimentPack = regimentPackMap[v]
		end
	})
	RightGroup:AddButton({ Text = "\u{5207}\u{6362}\u{519B}\u{56E2}\u{88C5}\u{626E}",
		["Func"] = function()
			local char = LocalPlayer.Character
			if not char or not L.regimentPack then
				return
			end
			if L.regimentPack == "ORIGINAL" then
				L.regimentActive = false
				restoreOriginal(char)
				watchCharacter(char)
				return
			end
			L.regimentActive = true
			wearRegiment(char, L.regimentPack, L.regimentRank)
			watchCharacter(char)
		end
	})
end
RightGroup:AddInput("DisguiseAppearanceInput", { Default = "gay", Numeric = false, Finished = false, ClearTextOnFocus = true,
	Text = "\u{66FF}\u{6362}\u{73A9}\u{5BB6}\u{540D}\u{5B57}",
	Placeholder = "\u{8F93}\u{5165}\u{540D}\u{5B57}", ["Callback"] = function(Value) end
})
RightGroup:AddButton({ Text = "\u{66FF}\u{6362}\u{88C5}\u{626E}",
	["Func"] = function()
		local name = Options.DisguiseAppearanceInput.Value
		L.disguise.applyAppearanceOnly(name)
	end
})
RightGroup:AddInput("DisguiseNameInput", { Default = "gay", Numeric = false, Finished = false, ClearTextOnFocus = true,
	Text = "\u{4FEE}\u{6539}\u{7528}\u{6237}\u{540D}",
	Placeholder = "\u{8F93}\u{5165}\u{7528}\u{6237}\u{540D}", ["Callback"] = function(Value) end
})
RightGroup:AddButton({ Text = "\u{4FEE}\u{6539}\u{540D}\u{5B57}",
	["Func"] = function()
		local name = Options.DisguiseNameInput.Value
		L.disguise.changeNameOnly(name)
	end
})
L.francModifier = L.francModifier or {}
L.francModifier.enabled = false
L.francModifier.targetValue = 99999999
L.francModifier.charAddedDisposer = nil
function L.francModifier.apply()
	if not L.francModifier.enabled then
		return
	end
	local leaderstats = LocalPlayer:FindFirstChild("leaderstats")
	if leaderstats then
		local francs = leaderstats:FindFirstChild("Francs")
		local francsVal = francs
		if francs then
			francsVal = francs:IsA("NumberValue") or francs:IsA("IntValue")
		end
		if francsVal then
			francs.Value = L.francModifier.targetValue
		end
	end
end
function L.francModifier.onCharacterAdded()
	task.wait(0.2)
	L.francModifier.apply()
end
function L.francModifier.start()
	if L.francModifier.enabled then
		return
	end
	L.francModifier.enabled = true
	L.francModifier.apply()
	if not L.francModifier.charAddedDisposer then
		L.francModifier.charAddedDisposer = L.onCharacterAdded(L.francModifier.onCharacterAdded)
	end
end
function L.francModifier.stop()
	L.francModifier.enabled = false
	if L.francModifier.charAddedDisposer then
		L.francModifier.charAddedDisposer()
		L.francModifier.charAddedDisposer = nil
	end
end
RightGroup:AddInput("FrancAmountInput", { Text = "\u{6CD5}\u{90CE}\u{6570}\u{91CF}", Default = "\u{67F3}\u{53F6}", Numeric = true,
	Finished = true,
	["Callback"] = function(value)
		local num = tonumber(value)
		if num then
			L.francModifier.targetValue = mathFloor(num)
		else
			L.francModifier.targetValue = 99999999
		end
	end
})
RightGroup:AddCheckbox("FrancModifierToggle", { Text = "\u{4FEE}\u{6539}\u{6CD5}\u{90CE}\u{6570}\u{91CF}", Default = false,
	["Callback"] = function(state)
		if state then
			L.francModifier.start()
		else
			L.francModifier.stop()
		end
	end
})
L.zeroBeauty = L.zeroBeauty or {}
L.zeroBeauty.enabled = false
L.zeroBeauty.connection = nil
function L.zeroBeauty.start()
	if L.zeroBeauty.connection then
		return
	end
	L.zeroBeauty.enabled = true
	L.zeroBeauty.connection = L.track(RunService.Heartbeat:Connect(function()
		if not getgenv()._canRun("thr_zeroBeauty", 0.1) then
			return
		end
		if not L.zeroBeauty.enabled then
			return
		end
		local char = LocalPlayer.Character
		if not char then
			return
		end
		local hum = char:FindFirstChild("Humanoid")
		if not hum or hum.Health <= 0 then
			return
		end
		local faceObj = char:FindFirstChild("Face")
		if faceObj then
			local faceDecal = faceObj:FindFirstChild("Face")
			if faceDecal and faceDecal:IsA("Decal") then
				faceDecal.Texture = "http://www.roblox.com/asset/?id=174259585"
			end
		end
		if char:FindFirstChild("Face") then
			char.Face.Color = c3rgb(121, 121, 121)
		end
		if char:FindFirstChild("Torso") then
			char.Torso.Color = c3rgb(121, 121, 121)
		end
		if char:FindFirstChild("Right Leg") then
			char["Right Leg"].Color = c3rgb(121, 121, 121)
		end
		if char:FindFirstChild("Right Arm") then
			char["Right Arm"].Color = c3rgb(121, 121, 121)
		end
		if char:FindFirstChild("Left Leg") then
			char["Left Leg"].Color = c3rgb(121, 121, 121)
		end
		if char:FindFirstChild("Left Arm") then
			char["Left Arm"].Color = c3rgb(121, 121, 121)
		end
	end))
end
function L.zeroBeauty.stop()
	L.zeroBeauty.enabled = false
	if L.zeroBeauty.connection then
		L.zeroBeauty.connection:Disconnect()
		L.zeroBeauty.connection = nil
	end
	local char = LocalPlayer.Character
	if not char then
		return
	end
	local faceObj = char:FindFirstChild("Face")
	if faceObj then
		local faceDecal = faceObj:FindFirstChild("Face")
		if faceDecal and faceDecal:IsA("Decal") then
			faceDecal.Texture = "rbxassetid://13815097986"
		end
	end
	if char:FindFirstChild("Face") then
		char.Face.Color = c3rgb(255, 204, 153)
	end
	if char:FindFirstChild("Torso") then
		char.Torso.Color = c3rgb(255, 204, 153)
	end
	if char:FindFirstChild("Right Leg") then
		char["Right Leg"].Color = c3rgb(255, 204, 153)
	end
	if char:FindFirstChild("Right Arm") then
		char["Right Arm"].Color = c3rgb(255, 204, 153)
	end
	if char:FindFirstChild("Left Leg") then
		char["Left Leg"].Color = c3rgb(255, 204, 153)
	end
	if char:FindFirstChild("Left Arm") then
		char["Left Arm"].Color = c3rgb(255, 204, 153)
	end
end
RightGroup:AddCheckbox("ZeroBeautyToggle", { Text = "\u{66F4}\u{6539}\u{5916}\u{89C2}", Default = false,
	["Callback"] = function(state)
		if state then
			L.zeroBeauty.start()
		else
			L.zeroBeauty.stop()
		end
	end
})
RightGroup:AddDivider()
RightGroup:AddCheckbox("LeRevenantToggle", { Text = "\u{5357}\u{74DC}\u{5200}\u{7F8E}\u{5316}", Default = false,
	["Callback"] = function(state)
		if state then
			L.leRevenant.start()
		else
			L.leRevenant.stop()
		end
	end
})
RightGroup:AddCheckbox("SabreSwapToggle", { Text = "\u{8150}\u{70C2}\u{4E4B}\u{5251}\u{7F8E}\u{5316}", Default = false,
	["Callback"] = function(state)
		if state then
			L.sabreSwap.start()
		else
			L.sabreSwap.stop()
		end
	end
})
AnimsLeftGroup:AddCheckbox("AnimPullGateToggle", { Text = "\u{62C9}\u{5927}\u{95E8}", Default = false,
	["Callback"] = function(v)
		if v then
			L._animPullGate = L.startIdleWalk(L._animPullGate, "rbxassetid://101487438848164", "rbxassetid://109268182565437", Enum.AnimationPriority.Action3)
		else
			L.stopIdleWalk(L._animPullGate)
		end
	end
})
AnimsLeftGroup:AddCheckbox("AnimFakeInjuredToggle", { Text = "\u{6B8B}\u{8840}", Default = false,
	["Callback"] = function(v)
		if v then
			L._animFakeInjured = L.startIdleWalk(L._animFakeInjured, "rbxassetid://14970034680", "rbxassetid://15530089342", Enum.AnimationPriority.Idle)
		else
			L.stopIdleWalk(L._animFakeInjured)
		end
	end
})
AnimsLeftGroup:AddCheckbox("AnimShamblerToggle", { Text = "\u{5C71}\u{4F2F}\u{4E50}", Default = false,
	["Callback"] = function(v)
		if v then
			L._animShambler = L.startIdleWalk(L._animShambler, "rbxassetid://12333488814", "rbxassetid://14463730540", Enum.AnimationPriority.Action3)
		else
			L.stopIdleWalk(L._animShambler)
		end
	end
})
AnimsLeftGroup:AddCheckbox("AnimRunnerToggle", { Text = "\u{7EA2}\u{773C}", Default = false,
	["Callback"] = function(v)
		if v then
			L._animRunner = L.startIdleWalk(L._animRunner, "rbxassetid://12581784105", "rbxassetid://12581785298", Enum.AnimationPriority.Action3)
		else
			L.stopIdleWalk(L._animRunner)
		end
	end
})
AnimsLeftGroup:AddCheckbox("AnimCuirassierToggle", { Text = "\u{80F8}\u{7532}\u{9A91}\u{5175}1", Default = false,
	["Callback"] = function(v)
		if v then
			L._animCuirassier = L.startIdleWalk(L._animCuirassier, "rbxassetid://87579228279296", "rbxassetid://102081698785465", Enum.AnimationPriority.Action3)
		else
			L.stopIdleWalk(L._animCuirassier)
		end
	end
})
AnimsLeftGroup:AddCheckbox("AnimCuirassier2Toggle", { Text = "\u{80F8}\u{7532}\u{50F5}\u{5C38}2", Default = false,
	["Callback"] = function(v)
		if v then
			L._animCuirassier2 = L.startIdleWalk(L._animCuirassier2, "rbxassetid://82800474630427", "rbxassetid://118210337289087", Enum.AnimationPriority.Action3)
		else
			L.stopIdleWalk(L._animCuirassier2)
		end
	end
})
AnimsLeftGroup:AddCheckbox("AnimCavalryChargeToggle", { Text = "\u{80F8}\u{7532}\u{9A91}\u{5175}\u{51B2}\u{950B}\u{5FEB}\u{6377}\u{680F}", Default = false,
	["Callback"] = function(v)
		if v then
			if L.cavalryUI then
				L.cavalryUI:Destroy()
			end
			L.cavalryUI, L.cavalryBtn = L.createFloatingButton("CavalryChargeUI", "\u{51B2}", UDim2.new(0.5, -105, 0.3, 0), 24, function()
				task.spawn(L.cavalryCharge)
			end)
			L.cavalryPlaying = false
			function L.cavalryCharge()
				if L.cavalryPlaying then
					return
				end
				L.cavalryPlaying = true
				if L.cavalryBtn then
					L.cavalryBtn.Text = "\u{51B2}\u{950B}\u{4E2D}"
				end
				local char = LocalPlayer.Character
				if not char then
					L.cavalryPlaying = false
					if L.cavalryBtn then
						L.cavalryBtn.Text = "\u{51B2}"
					end
					return
				end
				local hum = char:FindFirstChildOfClass("Humanoid")
				if not hum then
					L.cavalryPlaying = false
					if L.cavalryBtn then
						L.cavalryBtn.Text = "\u{51B2}"
					end
					return
				end
				local animator = hum:FindFirstChildOfClass("Animator")
				if not animator then
					animator = Instance.new("Animator")
					animator.Parent = hum
				end
				for _, t in hum:GetPlayingAnimationTracks() do
					t:Stop()
				end
				local function load(id)
					local a = New("Animation", { AnimationId = "rbxassetid://" .. id })
					local t = animator:LoadAnimation(a)
					t.Priority = Enum.AnimationPriority.Action4
					return t
				end
				local function waitStopped(track, timeout)
					local done = false
					local conn = track.Stopped:Once(function()
						done = true
					end)
					local t0 = tick_()
					while not done and track.IsPlaying and tick_() - t0 < timeout do
						task.wait(0.05)
					end
					pcall(function()
						conn:Disconnect()
					end)
				end
				local t1 = load("105118183189738")
				local t2 = load("17406602570")
				local origSpeed = hum.WalkSpeed
				hum.WalkSpeed = 1
				t1:Play()
				waitStopped(t1, 10)
				if not L.cavalryPlaying then
					hum.WalkSpeed = origSpeed
					return
				end
				hum.WalkSpeed = 28
				t2:Play()
				local stopAt = tick_() + 5
				repeat
					if not (tick_() < stopAt and t2.IsPlaying) then
						break
					end
					task.wait()
				until not L.cavalryPlaying
				t2:Stop()
				hum.WalkSpeed = origSpeed
				if not L.cavalryPlaying then
					return
				end
				local hasEnemy = false
				for _, pl in Players:GetPlayers() do
					if pl ~= LocalPlayer and pl.Character then
						local dist = (pl.Character:GetPivot().Position - hum.RootPart.Position).Magnitude
						if dist < 10 then
							hasEnemy = true
							break
						end
					end
				end
				local finalT = load(hasEnemy and "102984581737936" or "139159672489901")
				if not hasEnemy then
					hum.WalkSpeed = 4
				end
				finalT:Play()
				waitStopped(finalT, 15)
				hum.WalkSpeed = 16
				L.cavalryPlaying = false
				if L.cavalryBtn then
					L.cavalryBtn.Text = "\u{51B2}"
				end
			end
		else
			if L.cavalryUI then
				L.cavalryUI:Destroy()
				L.cavalryUI = nil
			end
			L.cavalryBtn = nil
			L.cavalryPlaying = false
		end
	end
})
AnimsLeftGroup:AddCheckbox("AnimLanternToggle", { Text = "\u{63D0}\u{706F}\u{4EBA}", Default = false,
	["Callback"] = function(v)
		if v then
			L._animLantern = L.startIdleWalk(L._animLantern, "rbxassetid://14678879479", "rbxassetid://14678880308", Enum.AnimationPriority.Action3)
		else
			L.stopIdleWalk(L._animLantern)
		end
	end
})
AnimsLeftGroup:AddCheckbox("AnimAxeToggle", { Text = "\u{65A7}\u{5934}\u{50F5}\u{5C38}", Default = false,
	["Callback"] = function(v)
		if v then
			L._animAxe = L.startIdleWalk(L._animAxe, "rbxassetid://14498563473", "rbxassetid://14498289874", Enum.AnimationPriority.Action3)
		else
			L.stopIdleWalk(L._animAxe)
		end
	end
})
AnimsLeftGroup:AddCheckbox("AnimAxeSlashToggle", { Text = "\u{65A7}\u{5934}\u{50F5}\u{5C38}\u{5288}\u{780D}\u{5FEB}\u{6377}\u{680F}", Default = false,
	["Callback"] = function(v)
		if v then
			if L.zapperUI then
				L.zapperUI:Destroy()
			end
			L.zapperUI, L.zapperBtn = L.createFloatingButton("ZapperEffectUI", "\u{5288}\u{780D}", UDim2.new(0.5, -35, 0.4, 0), 18, function()
				task.spawn(L.zapperSlash)
			end)
			L.zapperBusy = false
			function L.zapperSlash()
				if L.zapperBusy then
					return
				end
				L.zapperBusy = true
				if L.zapperBtn then
					L.zapperBtn.Text = "\u{5288}\u{780D}\u{4E2D}"
				end
				local char = LocalPlayer.Character
				if not char then
					L.zapperBusy = false
					if L.zapperBtn then
						L.zapperBtn.Text = "\u{5288}\u{780D}"
					end
					return
				end
				local hum = char:FindFirstChildOfClass("Humanoid")
				if not hum then
					L.zapperBusy = false
					if L.zapperBtn then
						L.zapperBtn.Text = "\u{5288}\u{780D}"
					end
					return
				end
				local animator = hum:FindFirstChildOfClass("Animator")
				if not animator then
					animator = Instance.new("Animator")
					animator.Parent = hum
				end
				local anim = New("Animation", { AnimationId = "rbxassetid://14499470197" })
				local track = animator:LoadAnimation(anim)
				track.Priority = Enum.AnimationPriority.Action4
				track:Play()
				L.track(track.Stopped:Connect(function()
					L.zapperBusy = false
					if L.zapperBtn then
						L.zapperBtn.Text = "\u{5288}\u{780D}"
					end
				end))
				task.delay(5, function()
					if L.zapperBusy then
						L.zapperBusy = false
						if L.zapperBtn then
							L.zapperBtn.Text = "\u{5288}\u{780D}"
						end
					end
				end)
			end
		else
			if L.zapperUI then
				L.zapperUI:Destroy()
				L.zapperUI = nil
			end
			L.zapperBtn = nil
			L.zapperBusy = false
		end
	end
})
AnimsLeftGroup:AddCheckbox("AnimBarrelToggle", { Text = "\u{81EA}\u{7206}", Default = false,
	["Callback"] = function(v)
		if v then
			L._animBarrel = L.startIdleWalk(L._animBarrel, "rbxassetid://13211198049", "rbxassetid://13211207597", Enum.AnimationPriority.Action3)
		else
			L.stopIdleWalk(L._animBarrel)
		end
	end
})
AnimsLeftGroup:AddCheckbox("AnimCrawlerToggle", { Text = "\u{722C}\u{5C38}", Default = false,
	["Callback"] = function(v)
		if v then
			L._animCrawler = L.startIdleWalk(L._animCrawler, "rbxassetid://13726632691", "rbxassetid://13726634549", Enum.AnimationPriority.Action3, nil, "rbxassetid://130515356351734")
		else
			L.stopIdleWalk(L._animCrawler)
			L._animCrawler = nil
		end
	end
})
AnimsLeftGroup:AddCheckbox("AnimHeavyChargeToggle", { Text = "\u{91CD}\u{5251}\u{51B2}\u{950B}", Default = false,
	["Callback"] = function(v)
		if v then
			L._animHeavyCharge = L.startIdleWalk(L._animHeavyCharge, "rbxassetid://14284611111", "rbxassetid://17406602570", Enum.AnimationPriority.Action3, 24)
		else
			L.stopIdleWalk(L._animHeavyCharge, 16)
			L._animHeavyCharge = nil
		end
	end
})
AnimsLeftGroup:AddCheckbox("AnimMusketChargeToggle", { Text = "\u{6ED1}\u{819B}\u{67AA}\u{51B2}\u{950B}", Default = false,
	["Callback"] = function(v)
		if v then
			L._animMusketCharge = L.startIdleWalk(L._animMusketCharge, "rbxassetid://14292935158", "rbxassetid://14292937831", Enum.AnimationPriority.Action3, 24)
		else
			L.stopIdleWalk(L._animMusketCharge, 16)
			L._animMusketCharge = nil
		end
	end
})
AnimsLeftGroup:AddCheckbox("AnimChargeToggle", { Text = "\u{51B2}\u{950B}", Default = false,
	["Callback"] = function(v)
		if v then
			L._animCharge = L.startIdleWalk(L._animCharge, "rbxassetid://14284611111", "rbxassetid://14284623849", Enum.AnimationPriority.Idle, 24)
		else
			L.stopIdleWalk(L._animCharge, 16)
			L._animCharge = nil
		end
	end
})
L.onCharacterAdded(function()
	task.wait(0.2)
	local function cleanupState(state)
		if not state then
			return
		end
		if state.idle then
			pcall(function()
				state.idle:Stop()
			end)
		end
		if state.walk then
			pcall(function()
				state.walk:Stop()
			end)
		end
		if state.sit then
			pcall(function()
				state.sit:Stop()
			end)
		end
		if state.conn then
			pcall(function()
				state.conn:Disconnect()
			end)
		end
	end
	local function resetToggle(name)
		local toggle = Toggles[name]
		if toggle and toggle.SetValue then
			toggle:SetValue(false)
		end
	end
	local lStates = { { "_animPullGate", "AnimPullGateToggle" }, { "_animFakeInjured", "AnimFakeInjuredToggle" },
		{ "_animShambler", "AnimShamblerToggle" }, { "_animRunner", "AnimRunnerToggle" },
		{ "_animCuirassier", "AnimCuirassierToggle" }, { "_animCuirassier2", "AnimCuirassier2Toggle" }
	}
	local gStates = { { "_animLantern", "AnimLanternToggle" }, { "_animAxe", "AnimAxeToggle" },
		{ "_animBarrel", "AnimBarrelToggle" }, { "_animCrawler", "AnimCrawlerToggle" },
		{ "_animHeavyCharge", "AnimHeavyChargeToggle" }, { "_animMusketCharge", "AnimMusketChargeToggle" },
		{ "_animCharge", "AnimChargeToggle" }, { "boxerCtrl", "AnimBoxerToggle" }
	}
	for _, e in lStates do
		cleanupState(L[e[1]])
		L[e[1]] = nil
		resetToggle(e[2])
	end
	for _, e in gStates do
		cleanupState(L[e[1]])
		L[e[1]] = nil
		resetToggle(e[2])
	end
end)
AnimsLeftGroup:AddCheckbox("AnimBoxerToggle", { Text = "\u{62F3}\u{51FB}\u{624B}", Default = false,
	["Callback"] = function(v)
		if v then
			if L.boxerActive then
				return
			end
			L.boxerActive = true
			local char = LocalPlayer.Character
			if not char then
				L.boxerActive = false
				return
			end
			local hum = char:FindFirstChildOfClass("Humanoid")
			if not hum then
				L.boxerActive = false
				return
			end
			local animator = hum:FindFirstChildOfClass("Animator")
			if not animator then
				animator = Instance.new("Animator")
				animator.Parent = hum
			end
			local idleAnim = New("Animation", { AnimationId = "rbxassetid://124381258015151" })
			local walkAnim = New("Animation", { AnimationId = "rbxassetid://127477273497271" })
			local idleTrack = animator:LoadAnimation(idleAnim)
			local walkTrack = animator:LoadAnimation(walkAnim)
			idleTrack.Priority = Enum.AnimationPriority.Action3
			walkTrack.Priority = Enum.AnimationPriority.Action3
			local function update()
				if hum.MoveDirection.Magnitude > 0 then
					if walkTrack and not walkTrack.IsPlaying then
						if idleTrack and idleTrack.IsPlaying then
							idleTrack:Stop()
						end
						walkTrack:Play()
					end
				elseif idleTrack and not idleTrack.IsPlaying then
					if walkTrack and walkTrack.IsPlaying then
						walkTrack:Stop()
					end
					idleTrack:Play()
				end
			end
			local conn = L.track(hum:GetPropertyChangedSignal("MoveDirection"):Connect(update))
			update()
			L.boxerCtrl = { idle = idleTrack, walk = walkTrack, conn = conn }
			hum.WalkSpeed = 17
			if L.boxerShowUI == nil or L.boxerShowUI then
				if L.boxerUI then
					L.boxerUI:Destroy()
				end
				L.boxerUI = Instance.new("ScreenGui")
				L.boxerUI.Name = "BoxerUI"
				L.boxerUI.ResetOnSpawn = false
				L.boxerUI.Parent = getGuiHost()
				invalidateCache(L.boxerUI)
				local function createBtn(name, posX, color)
					local New_v1 = New
					local uDim2Val = UDim2.new(0, 60, 0, 60)
					local v2newVal = v2new(0.5, 0.5)
					local uDim2ValVal = UDim2.new(posX, 0, 0.5, 0)
					local color3Val = Color3.new(1, 1, 1)
					local GothamBold = Enum.Font.GothamBold
					local lValVal = L.boxerFixed == nil
					local btn = New_v1("TextButton", { Size = uDim2Val, AnchorPoint = v2newVal, Position = uDim2ValVal, BackgroundColor3 = color,
						BackgroundTransparency = 0.2, BorderSizePixel = 0, Text = name, TextColor3 = color3Val, TextSize = 20,
						Font = GothamBold, Draggable = not (lValVal or L.boxerFixed), Active = true
					}, L.boxerUI)
					New("UICorner", { CornerRadius = UDim.new(0, 12) }, btn)
					New("UIStroke", { Thickness = 2, Color = Color3.fromRGB(225, 225, 232), Transparency = 0.3 }, btn)
					New("UIAspectRatioConstraint", { AspectRatio = 1, DominantAxis = Enum.DominantAxis.Width }, btn)
					return btn
				end
				local leftBtn = createBtn("\u{5DE6}\u{62F3}", 0.3, c3rgb(255, 100, 100))
				local rightBtn = createBtn("\u{53F3}\u{62F3}", 0.7, c3rgb(100, 100, 255))
				local function playPunch(id)
					if not L.boxerActive then
						return
					end
					local char2 = LocalPlayer.Character
					if not char2 then
						return
					end
					local hum2 = char2:FindFirstChildOfClass("Humanoid")
					if not hum2 then
						return
					end
					local animator2 = hum2:FindFirstChildOfClass("Animator")
					if not animator2 then
						animator2 = Instance.new("Animator")
						animator2.Parent = hum2
					end
					local a = New("Animation", { AnimationId = id })
					local track = animator2:LoadAnimation(a)
					track.Priority = Enum.AnimationPriority.Action4
					track:Play()
					L.track(track.Stopped:Connect(function()
						a:Destroy()
					end))
				end
				L.track(leftBtn.MouseButton1Click:Connect(function()
					task.spawn(function()
						playPunch("rbxassetid://100609705099226")
					end)
				end))
				L.track(rightBtn.MouseButton1Click:Connect(function()
					task.spawn(function()
						playPunch("rbxassetid://137400696654354")
					end)
				end))
				L.boxerUILeft = leftBtn
				L.boxerUIRight = rightBtn
			end
			if L.boxerDeathConn then
				L.boxerDeathConn:Disconnect()
			end
			L.boxerDeathConn = L.track(hum.Died:Connect(function()
				if L.boxerActive then
					L.boxerActive = false
					if L.boxerCtrl then
						if L.boxerCtrl.idle then
							pcall(function()
								L.boxerCtrl.idle:Stop()
							end)
						end
						if L.boxerCtrl.walk then
							pcall(function()
								L.boxerCtrl.walk:Stop()
							end)
						end
						if L.boxerCtrl.conn then
							pcall(function()
								L.boxerCtrl.conn:Disconnect()
							end)
						end
						L.boxerCtrl = nil
					end
					local localPlayerValLocal = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
					local hum3 = localPlayerValLocal
					if localPlayerValLocal then
						hum3.WalkSpeed = 16
					end
					if L.boxerUI then
						L.boxerUI:Destroy()
						L.boxerUI = nil
					end
					L.boxerUILeft = nil
					L.boxerUIRight = nil
					if L.boxerDeathConn then
						L.boxerDeathConn:Disconnect()
						L.boxerDeathConn = nil
					end
				end
			end))
		else
			L.boxerActive = false
			if L.boxerCtrl then
				if L.boxerCtrl.idle then
					pcall(function()
						L.boxerCtrl.idle:Stop()
					end)
				end
				if L.boxerCtrl.walk then
					pcall(function()
						L.boxerCtrl.walk:Stop()
					end)
				end
				if L.boxerCtrl.conn then
					pcall(function()
						L.boxerCtrl.conn:Disconnect()
					end)
				end
				L.boxerCtrl = nil
			end
			local tmp3 = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
			local hum = tmp3
			if tmp3 then
				hum.WalkSpeed = 16
			end
			if L.boxerUI then
				L.boxerUI:Destroy()
				L.boxerUI = nil
			end
			L.boxerUILeft = nil
			L.boxerUIRight = nil
			if L.boxerDeathConn then
				L.boxerDeathConn:Disconnect()
				L.boxerDeathConn = nil
			end
		end
	end
})
AnimsLeftGroup:AddCheckbox("AnimBoxerFixedToggle", { Text = "\u{56FA}\u{5B9A}\u{6309}\u{94AE}", Default = true,
	["Callback"] = function(v)
		L.boxerFixed = v
		if L.boxerUILeft and L.boxerUIRight then
			L.boxerUILeft.Draggable = not v
			L.boxerUIRight.Draggable = not v
		end
	end
})
AnimsLeftGroup:AddCheckbox("AnimBoxerUIToggle", { Text = "\u{663E}\u{793A}\u{62F3}\u{51FB} UI", Default = true,
	["Callback"] = function(v)
		L.boxerShowUI = v
		if L.boxerActive then
			if v then
				if not L.boxerUI then
					if not LocalPlayer.Character then
						return
					end
					L.boxerUI = Instance.new("ScreenGui")
					L.boxerUI.Name = "BoxerUI"
					L.boxerUI.ResetOnSpawn = false
					L.boxerUI.Parent = getGuiHost()
				invalidateCache(L.boxerUI)
					local function createBtn(name, posX, color)
						local New_v1 = New
						local uDim2ValRef = UDim2.new(0, 60, 0, 60)
						local v2newValVal = v2new(0.5, 0.5)
						local uDim2ValLocal = UDim2.new(posX, 0, 0.5, 0)
						local color3ValVal = Color3.new(1, 1, 1)
						local GothamBold = Enum.Font.GothamBold
						local lValRef = L.boxerFixed == nil
						local btn = New_v1("TextButton", { Size = uDim2ValRef, AnchorPoint = v2newValVal, Position = uDim2ValLocal, BackgroundColor3 = color,
							BackgroundTransparency = 0.2, BorderSizePixel = 0, Text = name, TextColor3 = color3ValVal, TextSize = 20,
							Font = GothamBold, Draggable = not (lValRef or L.boxerFixed), Active = true
						}, L.boxerUI)
						New("UICorner", { CornerRadius = UDim.new(0, 12) }, btn)
						New("UIStroke", { Thickness = 2, Color = Color3.fromRGB(225, 225, 232), Transparency = 0.3 }, btn)
						New("UIAspectRatioConstraint", { AspectRatio = 1, DominantAxis = Enum.DominantAxis.Width }, btn)
						return btn
					end
					local leftBtn = createBtn("\u{5DE6}\u{62F3}", 0.3, c3rgb(255, 100, 100))
					local rightBtn = createBtn("\u{53F3}\u{62F3}", 0.7, c3rgb(100, 100, 255))
					local function playPunch(id)
						if not L.boxerActive then
							return
						end
						local char2 = LocalPlayer.Character
						if not char2 then
							return
						end
						local hum2 = char2:FindFirstChildOfClass("Humanoid")
						if not hum2 then
							return
						end
						local animator2 = hum2:FindFirstChildOfClass("Animator")
						if not animator2 then
							animator2 = Instance.new("Animator")
							animator2.Parent = hum2
						end
						local a = New("Animation", { AnimationId = id })
						local track = animator2:LoadAnimation(a)
						track.Priority = Enum.AnimationPriority.Action4
						track:Play()
						L.track(track.Stopped:Connect(function()
							a:Destroy()
						end))
					end
					L.track(leftBtn.MouseButton1Click:Connect(function()
						task.spawn(function()
							playPunch("rbxassetid://100609705099226")
						end)
					end))
					L.track(rightBtn.MouseButton1Click:Connect(function()
						task.spawn(function()
							playPunch("rbxassetid://137400696654354")
						end)
					end))
					L.boxerUILeft = leftBtn
					L.boxerUIRight = rightBtn
				end
				L.boxerUI.Enabled = true
			elseif L.boxerUI then
				L.boxerUI.Enabled = false
			end
		end
	end
})
do
	local KillAuraGroup = Tabs.Main:AddGroupbox({ Side = "Right", Name = "\u{6740}\u{622E}\u{5149}\u{73AF}", IconName = "circle-dot",
		Description = "\u{81EA}\u{52A8}\u{653B}\u{51FB}"
	})
	local auraMode = "\u{5DE5}\u{5175}"
	KillAuraGroup:AddDropdown("AuraMode", { Values = { "\u{5DE5}\u{5175}", "\u{9632}\u{5C01}" }, Default = 1, Multi = false,
		Text = "\u{6740}\u{622E}\u{5149}\u{73AF}\u{6A21}\u{5F0F}",
		["Callback"] = function(Value)
			auraMode = Value
			if L.auraMasterEnabled then
				if L.auraEnabled then
					L.stopAura()
				end
				if L.qingShuiAura and L.qingShuiAura.enabled then
					L.stopQingShuiAura()
				end
				if auraMode == "\u{5DE5}\u{5175}" then
					L.startAura()
				elseif auraMode == "\u{9632}\u{5C01}" then
					L.startQingShuiAura()
				end
			end
		end
	})
	KillAuraGroup:AddDivider()
	KillAuraGroup:AddCheckbox("AuraToggle", { Text = "\u{5F00}\u{542F}\u{6740}\u{622E}\u{5149}\u{73AF}", Default = false,
		["Callback"] = function(Value)
			L.auraMasterEnabled = Value
			if L.auraEnabled then
				L.stopAura()
			end
			if L.qingShuiAura and L.qingShuiAura.enabled then
				L.stopQingShuiAura()
			end
			if Value then
				if auraMode == "\u{5DE5}\u{5175}" then
					L.startAura()
				elseif auraMode == "\u{9632}\u{5C01}" then
					L.startQingShuiAura()
				end
				L.startIndicatorUpdater()
			else
				L.stopIndicatorUpdater()
			end
		end
	})
end
do
	local FlyGroup = Tabs.Main:AddGroupbox({ Side = "Left", Name = "\u{98DE}\u{884C}\u{529F}\u{80FD}", IconName = "plane",
		Description = "\u{98DE}\u{884C}\u{63A7}\u{5236}"
	})
	FlyGroup:AddButton({ Text = "\u{98DE}\u{884C}-\u{65E0}\u{76F8}\u{673A}\u{9501}\u{5B9A}",
		["Func"] = function()
			L.setFlightMode("FlyOriginal", true)
		end
	})
	FlyGroup:AddButton({ Text = "\u{98DE}\u{884C}-\u{4F18}\u{5316}",
		["Func"] = function()
			L.setFlightMode("FlyNew", true)
		end
	})
	FlyGroup:AddDivider()
	FlyGroup:AddLabel("\u{98DE}\u{884C}-\u{4F20}\u{9001}", true)
	FlyGroup:AddCheckbox("WarpFlyToggle", { Text = "\u{98DE}\u{884C}-\u{4F20}\u{9001}", Default = false,
		["Callback"] = function(v)
			L.setFlightMode("WarpFly", v)
		end
	})
	FeatureSlider(FlyGroup, "WarpFlyToggle", "WarpFlySpeed", { Text = "\u{98DE}\u{884C}\u{901F}\u{5EA6}", Default = 35, Min = 10, Max = 70, Rounding = 0,
		Compact = false,
		["Callback"] = function(v)
			L.warpFly.flySpeed = v
		end
	})
	FlyGroup:AddButton({ Text = "\u{98DE}\u{884C}-\u{52A8}\u{753B}",
		["Func"] = function()
			L.setFlightMode("FlyAnimation", true)
		end
	})
	FlyGroup:AddLabel("WASD/\u{6447}\u{6746}\u{79FB}\u{52A8}\u{FF0C}\u{7A7A}\u{683C}/\u{8DF3}\u{8DC3}\u{952E}\u{4E0A}\u{5347}\u{FF0C}Ctrl\u{4E0B}\u{964D}\u{3002}")
end
function L.FlyNew()

	local lp = Players.LocalPlayer
	local camera = workspace.CurrentCamera
	local pgui = getGuiHost() or lp:WaitForChild("PlayerGui")
	local ControlModule = require(lp.PlayerScripts:WaitForChild("PlayerModule")):GetControls()
	local TranslateText = L.sharedGet("TranslateText", "function") or function(s) return s end

	local Fly = { bv=nil, bg=nil, animCache=nil, hrp=nil, hum=nil, isFlying=false, flySpeed=40, isWallhack=false, originalCollisions={} }
	L._flightStates.FlyNew = Fly

	local function getBodyParts(character)
	    local parts = {}
	    local humanoid = character:FindFirstChildOfClass("Humanoid")
	    if humanoid then
	        local success, rigParts = pcall(function() return humanoid:GetRigParts() end)
	        if success and rigParts then
	            for _, part in rigParts do if part:IsA("BasePart") then table.insert(parts, part) end end
	        end
	    end
	    if #parts == 0 then
	        for _, name in {"Head","Torso","UpperTorso","LowerTorso","HumanoidRootPart","Left Arm","Right Arm","Left Leg","Right Leg","LeftUpperArm","LeftLowerArm","RightUpperArm","RightLowerArm","LeftUpperLeg","LeftLowerLeg","RightUpperLeg","RightLowerLeg"} do
	            local part = character:FindFirstChild(name)
	            if part and part:IsA("BasePart") then table.insert(parts, part) end
	        end
	    end
	    return parts
	end

	local SmoothTurner = {}
	SmoothTurner.__index = SmoothTurner
	function SmoothTurner.new(rootPart, cam, options)
	    options = options or {}
	    local self = setmetatable({}, SmoothTurner)
	    self.RootPart = rootPart
	    self.Camera = cam or workspace.CurrentCamera
	    self.Enabled = false
	    self.BodyGyro = nil
	    self.P = options.P or 10000
	    self.D = options.D or 50
	    self.MaxTorque = options.MaxTorque or Vector3.new(math.huge, math.huge, math.huge)
	    return self
	end
	function SmoothTurner:Start()
	    if self.Enabled then return end
	    if not self.RootPart or not self.RootPart.Parent then return end
	    local gyro = Instance.new("BodyGyro")
	    gyro.MaxTorque = self.MaxTorque
	    gyro.P = self.P
	    gyro.D = self.D
	    gyro.CFrame = self.RootPart.CFrame
	    gyro.Parent = self.RootPart
	    self.BodyGyro = gyro
	    self.Enabled = true
	    self:_startHeartbeat()
	end
	function SmoothTurner:Stop()
	    if self.BodyGyro then self.BodyGyro:Destroy(); self.BodyGyro = nil end
	    self.Enabled = false
	    if self.HeartbeatConn then self.HeartbeatConn:Disconnect(); self.HeartbeatConn = nil end
	end
	function SmoothTurner:SetDirection(direction)
	    if not self.Enabled or not self.BodyGyro or not self.RootPart then return end
	    self.BodyGyro.CFrame = CFrame.lookAt(self.RootPart.Position, self.RootPart.Position + direction.Unit)
	end
	function SmoothTurner:_startHeartbeat()
	    if self.HeartbeatConn then self.HeartbeatConn:Disconnect() end
	    self.HeartbeatConn = L.track(RunService.Heartbeat:Connect(function()
	        if not self.Enabled or not self.BodyGyro or not self.RootPart or not self.Camera then return end
	        self:SetDirection(self.Camera.CFrame.LookVector)
	    end))
	end
	function SmoothTurner:Destroy() self:Stop(); self.RootPart=nil; self.Camera=nil end

	local flyTurner = nil

	function Fly.clearFlyRes()
	    local char = lp.Character
	    if char then
	        local bodyParts = getBodyParts(char)
	        for part, originalState in Fly.originalCollisions do
	            if part and part.Parent then
	                for _, bp in bodyParts do if bp == part then part.CanCollide = originalState; break end end
	            end
	        end
	        Fly.originalCollisions = {}
	    end
	    if Fly.animCache and lp.Character then Fly.animCache.Parent = lp.Character end
	    if Fly.bv then Fly.bv:Destroy() end
	    if Fly.bg then Fly.bg:Destroy() end
	    Fly.bv, Fly.bg = nil, nil
	    if flyTurner then flyTurner:Destroy(); flyTurner = nil end
	    if Fly.hum and Fly.hum.Parent then Fly.hum:ChangeState(Enum.HumanoidStateType.Running) end
	end

	function Fly.ensurePhysics(hrp, useGyro)
	    if hrp:FindFirstChild("LeipzigBV_new") then hrp.LeipzigBV_new:Destroy() end
	    if hrp:FindFirstChild("LeipzigBG_new") then hrp.LeipzigBG_new:Destroy() end
	    Fly.bv = Instance.new("BodyVelocity", hrp)
	    Fly.bv.Name = "LeipzigBV_new"
	    Fly.bv.MaxForce = Vector3.new(1e6, 1e6, 1e6)
	    if useGyro then
	        if flyTurner then flyTurner:Destroy() end
	        flyTurner = SmoothTurner.new(hrp, workspace.CurrentCamera)
	        flyTurner:Start()
	    end
	end

	function Fly.applyWallhackState()
	    local char = lp.Character
	    if not char then return end
	    if Fly.isWallhack then
	        local bodyParts = getBodyParts(char)
	        Fly.originalCollisions = {}
	        for _, part in bodyParts do
	            Fly.originalCollisions[part] = part.CanCollide
	            part.CanCollide = false
	        end
	    else
	        for part, originalState in Fly.originalCollisions do
	            if part and part.Parent then part.CanCollide = originalState end
	        end
	        Fly.originalCollisions = {}
	    end
	end

	function Fly.startFlyNormal()
	    local char = lp.Character
	    if not char then return end
	    Fly.hrp = char:FindFirstChild("HumanoidRootPart")
	    Fly.hum = char:FindFirstChild("Humanoid")
	    if not Fly.hrp or not Fly.hum then return end
	    local ani = char:FindFirstChild("Animate")
	    if ani then Fly.animCache = ani; ani.Parent = nil end
	    Fly.ensurePhysics(Fly.hrp, true)
	    task.spawn(function()
	        while Fly.isFlying and char.Parent do
	            local mv = ControlModule:GetMoveVector()
	            local cf = camera.CFrame
	            local dir = (cf.LookVector * -mv.Z) + (cf.RightVector * mv.X)
	            if mv.Magnitude > 0 then Fly.bv.Velocity = dir.Unit * Fly.flySpeed
	            else Fly.bv.Velocity = Vector3.new(0, 0.01, 0) end
	            Fly.hum:ChangeState(Enum.HumanoidStateType.Climbing)
	            RunService.RenderStepped:Wait()
	        end
	        Fly.clearFlyRes()
	    end)
	end

	function Fly.startFlyWallhack()
	    local char = lp.Character
	    if not char then return end
	    Fly.hrp = char:FindFirstChild("HumanoidRootPart")
	    Fly.hum = char:FindFirstChild("Humanoid")
	    if not Fly.hrp or not Fly.hum then return end
	    local ani = char:FindFirstChild("Animate")
	    if ani then Fly.animCache = ani; ani.Parent = nil end
	    Fly.applyWallhackState()
	    Fly.ensurePhysics(Fly.hrp, true)
	    task.spawn(function()
	        local lastPos = Fly.hrp.Position
	        local lastTime = tick()
	        while Fly.isFlying and char.Parent do
	            local dt = tick() - lastTime
	            lastTime = tick()
	            local mv = ControlModule:GetMoveVector()
	            local cf = camera.CFrame
	            local dir = (cf.LookVector * -mv.Z) + (cf.RightVector * mv.X)
	            local targetVelocity
	            if mv.Magnitude > 0 then
	                targetVelocity = dir.Unit * Fly.flySpeed
	                Fly.bv.Velocity = targetVelocity
	            else
	                Fly.bv.Velocity = Vector3.new(0, 0.01, 0)
	                targetVelocity = Vector3.new(0, 0.01, 0)
	            end
	            Fly.hum:ChangeState(Enum.HumanoidStateType.Climbing)
	            RunService.RenderStepped:Wait()
	            local expectedPos = lastPos + targetVelocity * dt
	            local actualPos = Fly.hrp.Position
	            local deviation = actualPos - expectedPos
	            if deviation.Magnitude > 0.00001 then
	                Fly.hrp.CFrame = CFrame.new(expectedPos) * Fly.hrp.CFrame.Rotation
	                Fly.bv.Velocity = targetVelocity
	                lastPos = expectedPos
	            else lastPos = actualPos end
	        end
	        Fly.clearFlyRes()
	    end)
	end

	function Fly.startFly()
	    if Fly.isFlying then return end
	    L.claimFlight("FlyNew")
	    Fly.isFlying = true
	    if Fly.isWallhack then Fly.startFlyWallhack() else Fly.startFlyNormal() end
	end

	function Fly.stopFly()
	    if not Fly.isFlying then return end
	    Fly.isFlying = false
	    Fly.clearFlyRes()
	end

	function Fly.bindCharacter()
	    local char = lp.Character or lp.CharacterAdded:Wait()
	    Fly.hrp = char:WaitForChild("HumanoidRootPart", 10)
	    Fly.hum = char:WaitForChild("Humanoid", 10)
	    if not Fly.hrp or not Fly.hum then return end
	    Fly.clearFlyRes()
	    L.track(char.AncestryChanged:Connect(function(_, parent)
	        if not parent then Fly.clearFlyRes(); Fly.bindCharacter() end
	    end))
	end
	Fly.bindCharacter()

	if pgui:FindFirstChild("NewFlightUI") then pgui.NewFlightUI:Destroy() end
	task.wait(0.1)

	local UI_BG = Color3.fromRGB(24, 24, 29)
	local BTN_OFF = Color3.fromRGB(42, 42, 50)
	local BTN_ON = Color3.fromRGB(225, 225, 232)
	local BTN_ON_TEXT = Color3.fromRGB(11, 11, 14)
	local DESTROY_BTN = Color3.fromRGB(255, 80, 80)
	local TEXT_COLOR = Color3.new(1, 1, 1)
	local SPEED_BG = Color3.fromRGB(42, 42, 50)

	local ScreenGui = Instance.new("ScreenGui")
	ScreenGui.Name = "NewFlightUI"
	ScreenGui.Parent = pgui
	invalidateCache(ScreenGui)
	ScreenGui.ResetOnSpawn = false
	ScreenGui.DisplayOrder = 999

	local MainFrame = Instance.new("Frame")
	MainFrame.Size = UDim2.new(0, 150, 0, 160)
	MainFrame.Position = UDim2.new(0.5, -75, 0.3, 0)
	MainFrame.BackgroundColor3 = UI_BG
	MainFrame.BackgroundTransparency = 0.4
	MainFrame.Draggable = true
	MainFrame.Active = true
	MainFrame.Parent = ScreenGui
	Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 10)
	local stroke = Instance.new("UIStroke", MainFrame)
	stroke.Color = Color3.fromRGB(225, 225, 232)
	stroke.Thickness = 3
	stroke.Transparency = 0.1

	local Title = Instance.new("TextLabel", MainFrame)
	Title.Size = UDim2.new(1,0,0,20); Title.BackgroundTransparency = 1
	Title.Text = "飞行-优化"; Title.TextColor3 = TEXT_COLOR; Title.TextSize = 12; Title.Font = Enum.Font.GothamBold

	local SpeedInput = Instance.new("TextBox", MainFrame)
	SpeedInput.Size = UDim2.new(0,120,0,24); SpeedInput.Position = UDim2.new(0.5,-60,0, 30)
	SpeedInput.BackgroundColor3 = SPEED_BG; SpeedInput.BackgroundTransparency = 0.3
	SpeedInput.Text = "40"; SpeedInput.TextColor3 = TEXT_COLOR; SpeedInput.TextSize = 11
	Instance.new("UICorner", SpeedInput).CornerRadius = UDim.new(0,7)

	local WallhackBtn = Instance.new("TextButton", MainFrame)
	WallhackBtn.Size = UDim2.new(0,120,0,26); WallhackBtn.Position = UDim2.new(0.5,-60,0, 64)
	WallhackBtn.BackgroundColor3 = BTN_OFF; WallhackBtn.BackgroundTransparency = 0.3
	WallhackBtn.Text = TranslateText("穿墙模式: 关闭"); WallhackBtn.TextColor3 = TEXT_COLOR; WallhackBtn.TextSize = 11
	Instance.new("UICorner", WallhackBtn).CornerRadius = UDim.new(0,8)

	local FlyBtn = Instance.new("TextButton", MainFrame)
	FlyBtn.Size = UDim2.new(0,120,0,26); FlyBtn.Position = UDim2.new(0.5,-60,0, 98)
	FlyBtn.BackgroundColor3 = BTN_OFF; FlyBtn.BackgroundTransparency = 0.3
	FlyBtn.Text = TranslateText("飞行"); FlyBtn.TextColor3 = TEXT_COLOR; FlyBtn.TextSize = 11
	Instance.new("UICorner", FlyBtn).CornerRadius = UDim.new(0,8)

	local DestroyUI = Instance.new("TextButton", MainFrame)
	DestroyUI.Size = UDim2.new(0,120,0,26); DestroyUI.Position = UDim2.new(0.5,-60,0, 132)
	DestroyUI.BackgroundColor3 = DESTROY_BTN; DestroyUI.BackgroundTransparency = 0.3
	DestroyUI.Text = TranslateText("销毁UI"); DestroyUI.TextColor3 = TEXT_COLOR; DestroyUI.TextSize = 11
	Instance.new("UICorner", DestroyUI).CornerRadius = UDim.new(0,8)

	local dragging, dragStart, startPos
	local dragConns = {}
	pcall(function()
	    local g = getgenv and getgenv()
	    if g then
	        local prev = g.__SkinHubFlyDrag
	        if prev then for _, c in prev do pcall(function() c:Disconnect() end) end end
	        g.__SkinHubFlyDrag = dragConns
	    end
	end)
	L.track(MainFrame.InputBegan:Connect(function(input)
	    if input.UserInputType == Enum.UserInputType.MouseButton1 then
	        dragging = true; dragStart = input.Position; startPos = MainFrame.Position
	    end
	end))
	dragConns[1] = L.track(UserInputService.InputChanged:Connect(function(input)
	    if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
	        local delta = input.Position - dragStart
	        MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
	    end
	end))
	dragConns[2] = L.track(UserInputService.InputEnded:Connect(function(input)
	    if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
	end))

	L.track(SpeedInput.FocusLost:Connect(function()
	    local val = tonumber(SpeedInput.Text)
	    if val then Fly.flySpeed = math.clamp(val, 10, 100) else Fly.flySpeed = 40 end
	    SpeedInput.Text = tostring(Fly.flySpeed)
	end))

	L.track(WallhackBtn.MouseButton1Click:Connect(function()
	    Fly.isWallhack = not Fly.isWallhack
	    WallhackBtn.Text = TranslateText("穿墙模式: ") .. (Fly.isWallhack and TranslateText("开启") or TranslateText("关闭"))
	    WallhackBtn.BackgroundColor3 = Fly.isWallhack and BTN_ON or BTN_OFF
	    if Fly.isFlying then Fly.stopFly(); task.wait(0.05); Fly.startFly() else Fly.applyWallhackState() end
	end))

	L.track(FlyBtn.MouseButton1Click:Connect(function()
	    if Fly.isFlying then
	        Fly.stopFly(); FlyBtn.Text = TranslateText("飞行"); FlyBtn.BackgroundColor3 = BTN_OFF
	    else
	        Fly.startFly(); FlyBtn.Text = TranslateText("飞行开"); FlyBtn.BackgroundColor3 = BTN_ON; FlyBtn.TextColor3 = BTN_ON_TEXT
	    end
	end))

	L.track(DestroyUI.MouseButton1Click:Connect(function()
	    for _, c in dragConns do pcall(function() c:Disconnect() end) end
	    Fly.stopFly(); Fly.applyWallhackState(); ScreenGui:Destroy()
	end))

	MainFrame.Size = UDim2.new(0,0,0,0)
	MainFrame:TweenSize(UDim2.new(0,150,0,160), Enum.EasingDirection.Out, Enum.EasingStyle.Back, 0.4, true)
end
function L.FlyOriginal()

	local lp = Players.LocalPlayer
	local camera = workspace.CurrentCamera
	local pgui = getGuiHost() or lp:WaitForChild("PlayerGui")
	local ControlModule = require(lp.PlayerScripts:WaitForChild("PlayerModule")):GetControls()
	local TranslateText = L.sharedGet("TranslateText", "function") or function(s) return s end

	local FlightSystem = {}
	FlightSystem.__index = FlightSystem

	function FlightSystem.new()
	    local self = setmetatable({}, FlightSystem)
	    L._flightStates.FlyOriginal = self
	    self.isFlying = false
	    self.flySpeed = 40
	    self.bv = nil
	    self.animCache = nil
	    self.hrp = nil
	    self.hum = nil
	    return self
	end

	function FlightSystem:clearResources()
	    local char = lp.Character
	    if self.animCache and char then self.animCache.Parent = char end
	    if self.bv then self.bv:Destroy() end
	    self.bv = nil
	    if self.hum and self.hum.Parent then self.hum:ChangeState(Enum.HumanoidStateType.Running) end
	end

	function FlightSystem:startFly()
	    if self.isFlying then return end
	    L.claimFlight("FlyOriginal")
	    local char = lp.Character
	    if not char then return end
	    self.hrp = char:FindFirstChild("HumanoidRootPart")
	    self.hum = char:FindFirstChild("Humanoid")
	    if not self.hrp or not self.hum then return end
	    local ani = char:FindFirstChild("Animate")
	    if ani then self.animCache = ani; ani.Parent = nil end
	    if self.hrp:FindFirstChild("LeipzigBV") then self.hrp.LeipzigBV:Destroy() end
	    self.bv = Instance.new("BodyVelocity", self.hrp)
	    self.bv.Name = "LeipzigBV"
	    self.bv.MaxForce = Vector3.new(1e6, 1e6, 1e6)
	    self.isFlying = true
	    task.spawn(function()
	        while self.isFlying and char.Parent do
	            local mv = ControlModule:GetMoveVector()
	            local cf = camera.CFrame
	            local dir = (cf.LookVector * -mv.Z) + (cf.RightVector * mv.X)
	            if mv.Magnitude > 0 then self.bv.Velocity = dir.Unit * self.flySpeed
	            else self.bv.Velocity = Vector3.new(0, 0.01, 0) end
	            self.hum:ChangeState(Enum.HumanoidStateType.Climbing)
	            RunService.RenderStepped:Wait()
	        end
	        self:clearResources()
	    end)
	end

	function FlightSystem:stopFly()
	    if not self.isFlying then return end
	    self.isFlying = false
	    self:clearResources()
	end

	function FlightSystem:setSpeed(speed)
	    self.flySpeed = math.clamp(speed, 10, 100)
	end

	local flight = FlightSystem.new()

	local function bindCharacter()
	    local char = lp.Character or lp.CharacterAdded:Wait()
	    flight.hrp = char:WaitForChild("HumanoidRootPart", 10)
	    flight.hum = char:WaitForChild("Humanoid", 10)
	    if not flight.hrp or not flight.hum then return end
	    flight:clearResources()
	    L.track(char.AncestryChanged:Connect(function(_, parent)
	        if not parent then flight:clearResources(); bindCharacter() end
	    end))
	end
	bindCharacter()

	if pgui:FindFirstChild("OriginalFlightUI") then pgui.OriginalFlightUI:Destroy() end

	local UI_BG = Color3.fromRGB(24, 24, 29)
	local BTN_OFF = Color3.fromRGB(42, 42, 50)
	local BTN_ON = Color3.fromRGB(225, 225, 232)
	local BTN_ON_TEXT = Color3.fromRGB(11, 11, 14)
	local DESTROY_BTN = Color3.fromRGB(255, 80, 80)
	local TEXT_COLOR = Color3.new(1, 1, 1)
	local SPEED_BG = Color3.fromRGB(42, 42, 50)

	local ScreenGui = Instance.new("ScreenGui")
	ScreenGui.Name = "OriginalFlightUI"
	ScreenGui.Parent = pgui
	invalidateCache(ScreenGui)
	ScreenGui.ResetOnSpawn = false
	ScreenGui.DisplayOrder = 999

	local MainFrame = Instance.new("Frame")
	MainFrame.Size = UDim2.new(0, 150, 0, 145)
	MainFrame.Position = UDim2.new(0.5, -75, 0.3, 0)
	MainFrame.BackgroundColor3 = UI_BG
	MainFrame.BackgroundTransparency = 0.4
	MainFrame.Draggable = true
	MainFrame.Active = true
	MainFrame.Parent = ScreenGui
	Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 10)
	local stroke = Instance.new("UIStroke", MainFrame)
	stroke.Color = Color3.fromRGB(225, 225, 232)
	stroke.Thickness = 3
	stroke.Transparency = 0.1

	local Title = Instance.new("TextLabel", MainFrame)
	Title.Size = UDim2.new(1,0,0,20); Title.BackgroundTransparency = 1
	Title.Text = TranslateText("飞行-无相机锁定"); Title.TextColor3 = TEXT_COLOR; Title.TextSize = 12; Title.Font = Enum.Font.GothamBold

	local Tip = Instance.new("TextLabel", MainFrame)
	Tip.Size = UDim2.new(1,0,0,14); Tip.Position = UDim2.new(0,0,0,20)
	Tip.BackgroundTransparency = 1; Tip.Text = TranslateText("[无穿墙]")
	Tip.TextColor3 = Color3.new(0.9,0,0); Tip.TextSize = 8

	local SpeedInput = Instance.new("TextBox", MainFrame)
	SpeedInput.Size = UDim2.new(0,120,0,24); SpeedInput.Position = UDim2.new(0.5,-60,0, 38)
	SpeedInput.BackgroundColor3 = SPEED_BG; SpeedInput.BackgroundTransparency = 0.3
	SpeedInput.Text = tostring(flight.flySpeed); SpeedInput.TextColor3 = TEXT_COLOR; SpeedInput.TextSize = 11
	Instance.new("UICorner", SpeedInput).CornerRadius = UDim.new(0,7)

	local FlyBtn = Instance.new("TextButton", MainFrame)
	FlyBtn.Size = UDim2.new(0,120,0,26); FlyBtn.Position = UDim2.new(0.5,-60,0, 72)
	FlyBtn.BackgroundColor3 = BTN_OFF; FlyBtn.BackgroundTransparency = 0.3
	FlyBtn.Text = TranslateText("飞行"); FlyBtn.TextColor3 = TEXT_COLOR; FlyBtn.TextSize = 11
	Instance.new("UICorner", FlyBtn).CornerRadius = UDim.new(0,8)

	local DestroyUI = Instance.new("TextButton", MainFrame)
	DestroyUI.Size = UDim2.new(0,120,0,26); DestroyUI.Position = UDim2.new(0.5,-60,0, 108)
	DestroyUI.BackgroundColor3 = DESTROY_BTN; DestroyUI.BackgroundTransparency = 0.3
	DestroyUI.Text = TranslateText("销毁UI"); DestroyUI.TextColor3 = TEXT_COLOR; DestroyUI.TextSize = 11
	Instance.new("UICorner", DestroyUI).CornerRadius = UDim.new(0,8)

	local dragging, dragStart, startPos
	local dragConns = {}
	pcall(function()
	    local g = getgenv and getgenv()
	    if g then
	        local prev = g.__SkinHubFlyDrag
	        if prev then for _, c in prev do pcall(function() c:Disconnect() end) end end
	        g.__SkinHubFlyDrag = dragConns
	    end
	end)
	L.track(MainFrame.InputBegan:Connect(function(input)
	    if input.UserInputType == Enum.UserInputType.MouseButton1 then
	        dragging = true; dragStart = input.Position; startPos = MainFrame.Position
	    end
	end))
	dragConns[1] = L.track(UserInputService.InputChanged:Connect(function(input)
	    if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
	        local delta = input.Position - dragStart
	        MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
	    end
	end))
	dragConns[2] = L.track(UserInputService.InputEnded:Connect(function(input)
	    if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
	end))

	L.track(SpeedInput.FocusLost:Connect(function()
	    local val = tonumber(SpeedInput.Text)
	    if val then flight:setSpeed(val) else flight:setSpeed(40) end
	    SpeedInput.Text = tostring(flight.flySpeed)
	end))

	L.track(FlyBtn.MouseButton1Click:Connect(function()
	    if flight.isFlying then
	        flight:stopFly(); FlyBtn.Text = TranslateText("飞行"); FlyBtn.BackgroundColor3 = BTN_OFF
	    else
	        flight:startFly(); FlyBtn.Text = TranslateText("飞行开"); FlyBtn.BackgroundColor3 = BTN_ON; FlyBtn.TextColor3 = BTN_ON_TEXT
	    end
	end))

	L.track(DestroyUI.MouseButton1Click:Connect(function()
	    for _, c in dragConns do pcall(function() c:Disconnect() end) end
	    flight:stopFly(); ScreenGui:Destroy()
	end))

	MainFrame.Size = UDim2.new(0,0,0,0)
	MainFrame:TweenSize(UDim2.new(0,150,0,145), Enum.EasingDirection.Out, Enum.EasingStyle.Back, 0.4, true)
end
L.warpFly = { enabled = false, flySpeed = 35, hrp = nil, head = nil, hum = nil, targetPos = nil,
	isNoclipping = false, microStepConn = nil, healthLockConn = nil, diedConn = nil,
	originalCanCollide = {}, descendantConnection = nil, rayParams = nil, rayOffsets = nil,
	teleportToken = 0, teleportOwned = false
}
do
	local offsets = {}
	for i = 1, 12 do
		local angle = i / 12 * 2 * math.pi
		local dx, dz = math.cos(angle), math.sin(angle)
		for j = -1, 1 do
			table.insert(offsets, v3new(dx, j * 0.5, dz).Unit * 3.5)
		end
	end
	L.warpFly.rayOffsets = offsets
end
function L.warpFly.detectWall()
	local state = L.warpFly
	local hrp = state.hrp
	local params = state.rayParams
	if not hrp or not params then
		return false
	end
	local origin = hrp.Position
	for _, offset in state.rayOffsets do
		local result = workspace:Raycast(origin, offset, params)
		local resultRef = result and result.Instance
		local hit = resultRef
		if resultRef and hit.CanCollide and hit.Transparency < 0.9 then
			return true
		end
	end
	return false
end
function L.warpFly.enterNoClip()
	local state = L.warpFly
	if state.isNoclipping then
		return
	end
	local stateOk = not state.head or not state.hrp
	if stateOk or not state.hum then
		return
	end
	state.head.Anchored = true
	state.hum.PlatformStand = true
	state.isNoclipping = true
end
function L.warpFly.exitNoClip()
	local state = L.warpFly
	if not state.isNoclipping then
		return
	end
	state.isNoclipping = false
	local stateOkVal = not state.head or not state.hrp
	if stateOkVal or not state.hum then
		return
	end
	state.head.Anchored = false
	state.hum.PlatformStand = false
end
function L.warpFly.clear()
	local state = L.warpFly
	local current = coroutine.running()
	local descendantConnection, microStep, healthLock, died = state.descendantConnection, state.microStepConn, state.healthLockConn, state.diedConn
	state.descendantConnection, state.microStepConn, state.healthLockConn, state.diedConn = nil, nil, nil, nil
	pcall(function()
		for part, collide in state.originalCanCollide do
			if part.Parent then
				part.CanCollide = collide
			end
		end
		table.clear(state.originalCanCollide)
	end)
	if descendantConnection then
		pcall(descendantConnection.Disconnect, descendantConnection)
	end
	if microStep and microStep ~= current then
		pcall(task.cancel, microStep)
	end
	if healthLock and healthLock ~= current then
		pcall(task.cancel, healthLock)
	end
	if died then
		pcall(died.Disconnect, died)
	end
	if state.isNoclipping then
		pcall(state.exitNoClip)
	end
	if state.hrp and state.hum then
		pcall(function()
			state.hum:ChangeState(Enum.HumanoidStateType.Running)
		end)
	end
end
function L.warpFly.microStepLoop()
	local state = L.warpFly
	if not state.hrp then
		return
	end
	state.targetPos = state.hrp.Position
	local lastTime = tick_()
	while state.enabled do
		local hrp, hum = state.hrp, state.hum
		local hrpOk = not hrp or not hrp.Parent
		local tmp4 = hrpOk or not hum
		if tmp4 or not hum.Parent then
			state.stop()
			break
		end
		local now = tick_()
		local dt = now - lastTime
		lastTime = now
		local inWall = state.detectWall()
		if inWall and not state.isNoclipping then
			state.enterNoClip()
		elseif not inWall and state.isNoclipping then
			state.exitNoClip()
		end
		if not L.ControlModule then
			task.wait(0.1)
			continue
		end
		local move = L.ControlModule:GetMoveVector()
		local cameraCF = workspace.CurrentCamera.CFrame
		local moveDir = cameraCF.LookVector * -move.Z + cameraCF.RightVector * move.X
		local vertical = 0
		if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
			vertical = 1
		elseif UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
			vertical = -1
		end
		state.targetPos += (moveDir + v3new(0, vertical, 0)) * state.flySpeed * dt
		local currentPos = hrp.Position
		local remaining = state.targetPos - currentPos
		local distance = remaining.Magnitude
		local rotation = hrp.CFrame.Rotation
		if distance > 0 then
			local steps = mathCeil(distance / 10)
			local stepVec = remaining / steps
			for _ = 1, steps do
				if not state.enabled then
					break
				end
				currentPos += stepVec
				hrp.CFrame = cfNew(currentPos) * rotation
			end
		else
			hrp.CFrame = cfNew(state.targetPos) * rotation
		end
		hrp.AssemblyLinearVelocity = Vector3.zero
		hum:ChangeState(Enum.HumanoidStateType.Climbing)
		task.wait()
	end
end
function L.warpFly.healthLockLoop()
	local state = L.warpFly
	while state.enabled do
		local hum = state.hum
		if hum and hum.Health <= 0 then
			hum.Health = hum.MaxHealth
		end
		task.wait(0.1)
	end
end
function L.warpFly.onDied()
	local state = L.warpFly
	local hum = state.hum
	if not hum or not state.enabled then
		return
	end
	hum.Health = hum.MaxHealth
	hum:ChangeState(Enum.HumanoidStateType.Running)
	pcall(function()
		hum.Parent = Players.LocalPlayer.Character
	end)
end
function L.warpFly.start()
	local state = L.warpFly
	if state.enabled then
		return
	end
	L.claimFlight("WarpFly")
	local char = Players.LocalPlayer.Character
	if not char then
		return
	end
	local hrp = char:FindFirstChild("HumanoidRootPart")
	local head = char:FindFirstChild("Head")
	local hum = char:FindFirstChild("Humanoid")
	if not hrp or not head or not hum then
		return
	end
	state.hrp, state.head, state.hum = hrp, head, hum
	local getgenvRefRef = getgenv and getgenv()
	local genv = getgenvRefRef
	local sc3Ref = getgenvRefRef and genv.SkinHubWarpFlyStop
	local previousStop = sc3Ref
	if type(sc3Ref) == "function" and previousStop ~= state.stop then
		pcall(previousStop)
	end
	if genv then
		genv.SkinHubWarpFlyStop = state.stop
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { char }
	state.rayParams = params
	local originals = state.originalCanCollide
	local function disableCollision(part)
		if part:IsA("BasePart") and originals[part] == nil then
			originals[part] = part.CanCollide
			part.CanCollide = false
		end
	end
	for _, part in char:GetDescendants() do
		disableCollision(part)
	end
	state.descendantConnection = L.track(char.DescendantAdded:Connect(disableCollision))
	state.enabled = true
	state.isNoclipping = false
	hum:ChangeState(Enum.HumanoidStateType.Climbing)
	state.diedConn = L.track(hum.Died:Connect(state.onDied))
	state.microStepConn = task.spawn(state.microStepLoop)
	state.healthLockConn = task.spawn(state.healthLockLoop)
end
function L.warpFly.stop()
	local state = L.warpFly
	state.enabled = false
	state.teleportOwned = false
	state.teleportToken += 1
	state.clear()
	local togglesRef = Toggles and Toggles.WarpFlyToggle
	local toggle = togglesRef
	if togglesRef and toggle.Value then
		toggle:SetValue(false)
	end
	local getgenvRefLocal = getgenv and getgenv()
	local genv = getgenvRefLocal
	if getgenvRefLocal and genv.SkinHubWarpFlyStop == state.stop then
		genv.SkinHubWarpFlyStop = nil
	end
end
function L.warpFly.teleportAndFly(targetPos)
	local state = L.warpFly
	local startedHere = not state.enabled
	state.start()
	local char = Players.LocalPlayer.Character
	local charhumanoidRootPartPartVal = char and char:FindFirstChild("HumanoidRootPart")
	local hrp = charhumanoidRootPartPartVal
	if charhumanoidRootPartPartVal then
		local destination = targetPos + v3new(0, 5, 0)
		hrp.CFrame = cfNew(destination)
		if state.enabled then
			state.targetPos = destination
		end
	end
	if not state.enabled or not (startedHere or state.teleportOwned) then
		return
	end
	state.teleportOwned = true
	state.teleportToken += 1
	local token = state.teleportToken
	task.delay(0.5, function()
		if state.teleportToken ~= token then
			return
		end
		state.stop()
	end)
end
function L.FlyAnimation()

	local lp = Players.LocalPlayer
	local camera = workspace.CurrentCamera
	local ControlModule = require(lp.PlayerScripts:WaitForChild("PlayerModule")):GetControls()
	local TranslateText = L.sharedGet("TranslateText", "function") or function(s) return s end

	local HOVER_ANIM_ID = "rbxassetid://97171309"

	local flight = {
	    isFlying = false,
	    flySpeed = 40,
	    bv = nil,
	    animCache = nil,
	    hrp = nil,
	    hum = nil,
	    hoverTrack = nil,
	    animator = nil,
	}
	L._flightStates.FlyAnimation = flight

	function flight:loadAndFreezeHover()
	    if not self.hum then return end
	    self.animator = self.hum:FindFirstChildOfClass("Animator")
	    if not self.animator then
	        self.animator = Instance.new("Animator")
	        self.animator.Parent = self.hum
	    end
	    local anim = Instance.new("Animation")
	    anim.AnimationId = HOVER_ANIM_ID
	    self.hoverTrack = self.animator:LoadAnimation(anim)
	    self.hoverTrack.Priority = Enum.AnimationPriority.Action4
	    self.hoverTrack:Play()
	    self.hoverTrack:AdjustSpeed(0)
	end

	function flight:clearResources()
	    local char = lp.Character
	    if self.animCache and char then
	        self.animCache.Parent = char
	    end
	    if self.bv then
	        self.bv:Destroy()
	        self.bv = nil
	    end
	    if self.lvAttachment then
	        self.lvAttachment:Destroy()
	        self.lvAttachment = nil
	    end
	    if self.hoverTrack then
	        self.hoverTrack:Stop()
	        self.hoverTrack = nil
	    end
	    if self.hum and self.hum.Parent then
	        self.hum:ChangeState(Enum.HumanoidStateType.Running)
	    end
	    self.animator = nil
	end

	function flight:startFly()
	    if self.isFlying then return end
	    L.claimFlight("FlyAnimation")
	    local char = lp.Character
	    if not char then return end
	    self.hrp = char:FindFirstChild("HumanoidRootPart")
	    self.hum = char:FindFirstChild("Humanoid")
	    if not self.hrp or not self.hum then return end
	    local ani = char:FindFirstChild("Animate")
	    if ani then
	        self.animCache = ani
	        ani.Parent = nil
	    end
	    if self.hrp:FindFirstChild("LeipzigBV") then
	        self.hrp.LeipzigBV:Destroy()
	    end
	    local attachment = self.hrp:FindFirstChild("LeipzigAVAttachment")
	    if not attachment then
	        attachment = Instance.new("Attachment")
	        attachment.Name = "LeipzigAVAttachment"
	        attachment.Parent = self.hrp
	    end
	    local lv = Instance.new("LinearVelocity")
	    lv.Name = "LeipzigBV"
	    lv.Attachment0 = attachment
	    lv.MaxForce = 1e6
	    lv.RelativeTo = Enum.ActuatorRelativeTo.World
	    lv.VectorVelocity = Vector3.zero
	    lv.Parent = self.hrp
	    self.bv = lv
	    self.lvAttachment = attachment
	    self:loadAndFreezeHover()
	    self.isFlying = true
	    task.spawn(function()
	        while self.isFlying and char.Parent do
	            local mv = ControlModule:GetMoveVector()
	            local cf = camera.CFrame
	            local dir = (cf.LookVector * -mv.Z) + (cf.RightVector * mv.X)
	            if mv.Magnitude > 0 then
	                self.bv.VectorVelocity = dir.Unit * self.flySpeed
	            else
	                self.bv.VectorVelocity = Vector3.zero
	            end
	            self.hum:ChangeState(Enum.HumanoidStateType.Climbing)
	            RunService.RenderStepped:Wait()
	        end
	        self:clearResources()
	    end)
	end

	function flight:stopFly()
	    if not self.isFlying then return end
	    self.isFlying = false
	    self:clearResources()
	end

	function flight:setSpeed(speed)
	    self.flySpeed = math.clamp(speed, 10, 100)
	end

	local function bindCharacter()
	    local char = lp.Character or lp.CharacterAdded:Wait()
	    flight.hrp = char:WaitForChild("HumanoidRootPart", 10)
	    flight.hum = char:WaitForChild("Humanoid", 10)
	    if not flight.hrp or not flight.hum then return end
	    flight:clearResources()
	    L.track(char.AncestryChanged:Connect(function(_, parent)
	        if not parent then
	            flight:clearResources()
	            bindCharacter()
	        end
	    end))
	end
	bindCharacter()

	local pgui = getGuiHost() or lp:WaitForChild("PlayerGui")
	if pgui:FindFirstChild("OriginalFlightUI") then pgui.OriginalFlightUI:Destroy() end

	local UI_BG = Color3.fromRGB(24, 24, 29)
	local BTN_OFF = Color3.fromRGB(42, 42, 50)
	local BTN_ON = Color3.fromRGB(225, 225, 232)
	local BTN_ON_TEXT = Color3.fromRGB(11, 11, 14)
	local DESTROY_BTN = Color3.fromRGB(255, 80, 80)
	local TEXT_COLOR = Color3.new(1, 1, 1)
	local SPEED_BG = Color3.fromRGB(42, 42, 50)

	local ScreenGui = Instance.new("ScreenGui")
	ScreenGui.Name = "OriginalFlightUI"
	ScreenGui.Parent = pgui
	invalidateCache(ScreenGui)
	ScreenGui.ResetOnSpawn = false
	ScreenGui.DisplayOrder = 999

	local MainFrame = Instance.new("Frame")
	MainFrame.Size = UDim2.new(0, 150, 0, 145)
	MainFrame.Position = UDim2.new(0.5, -75, 0.3, 0)
	MainFrame.BackgroundColor3 = UI_BG
	MainFrame.BackgroundTransparency = 0.4
	MainFrame.Draggable = true
	MainFrame.Active = true
	MainFrame.Parent = ScreenGui

	    local mainCorner = Instance.new("UICorner")
	    mainCorner.CornerRadius = UDim.new(0, 10)
	    mainCorner.Parent = MainFrame
	    local stroke = Instance.new("UIStroke")
	    stroke.Parent = MainFrame
	    stroke.Color = Color3.fromRGB(225, 225, 232)
	    stroke.Thickness = 3
	    stroke.Transparency = 0.1

	    local Title = Instance.new("TextLabel")
	    Title.Parent = MainFrame
	    Title.Size = UDim2.new(1,0,0,20)
	Title.BackgroundTransparency = 1
	Title.Text = TranslateText("飞行-动画")
	Title.TextColor3 = TEXT_COLOR
	Title.TextSize = 12
	Title.Font = Enum.Font.GothamBold

	    local Tip = Instance.new("TextLabel")
	    Tip.Parent = MainFrame
	    Tip.Size = UDim2.new(1,0,0,14)
	Tip.Position = UDim2.new(0,0,0,20)
	Tip.BackgroundTransparency = 1
	Tip.Text = TranslateText("无相机锁定")
	Tip.TextColor3 = Color3.new(0.9,0,0)
	Tip.TextSize = 8

	    local SpeedInput = Instance.new("TextBox")
	    SpeedInput.Parent = MainFrame
	    SpeedInput.Size = UDim2.new(0,120,0,24)
	SpeedInput.Position = UDim2.new(0.5,-60,0, 38)
	SpeedInput.BackgroundColor3 = SPEED_BG
	SpeedInput.BackgroundTransparency = 0.3
	SpeedInput.Text = tostring(flight.flySpeed)
	SpeedInput.TextColor3 = TEXT_COLOR
	SpeedInput.TextSize = 11
	    do
	        local inputCorner = Instance.new("UICorner")
	        inputCorner.CornerRadius = UDim.new(0, 7)
	        inputCorner.Parent = SpeedInput
	    end

	    local FlyBtn = Instance.new("TextButton")
	    FlyBtn.Parent = MainFrame
	    FlyBtn.Size = UDim2.new(0,120,0,26)
	FlyBtn.Position = UDim2.new(0.5,-60,0, 72)
	FlyBtn.BackgroundColor3 = BTN_OFF
	FlyBtn.BackgroundTransparency = 0.3
	FlyBtn.Text = TranslateText("飞行")
	FlyBtn.TextColor3 = TEXT_COLOR
	FlyBtn.TextSize = 11
	    do
	        local flyCorner = Instance.new("UICorner")
	        flyCorner.CornerRadius = UDim.new(0, 8)
	        flyCorner.Parent = FlyBtn
	    end

	    local DestroyUI = Instance.new("TextButton")
	    DestroyUI.Parent = MainFrame
	    DestroyUI.Size = UDim2.new(0,120,0,26)
	DestroyUI.Position = UDim2.new(0.5,-60,0, 108)
	DestroyUI.BackgroundColor3 = DESTROY_BTN
	DestroyUI.BackgroundTransparency = 0.3
	DestroyUI.Text = TranslateText("销毁UI")
	DestroyUI.TextColor3 = TEXT_COLOR
	DestroyUI.TextSize = 11
	    do
	        local destroyCorner = Instance.new("UICorner")
	        destroyCorner.CornerRadius = UDim.new(0, 8)
	        destroyCorner.Parent = DestroyUI
	    end

	local dragging, dragStart, startPos
	local dragConns = {}
	pcall(function()
	    local g = getgenv and getgenv()
	    if g then
	        local prev = g.__SkinHubFlyDrag
	        if prev then for _, c in prev do pcall(function() c:Disconnect() end) end end
	        g.__SkinHubFlyDrag = dragConns
	    end
	end)
	L.track(MainFrame.InputBegan:Connect(function(input)
	    if input.UserInputType == Enum.UserInputType.MouseButton1 then
	        dragging = true
	        dragStart = input.Position
	        startPos = MainFrame.Position
	    end
	end))

	dragConns[1] = L.track(UserInputService.InputChanged:Connect(function(input)
	    if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
	        local delta = input.Position - dragStart
	        MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
	    end
	end))

	dragConns[2] = L.track(UserInputService.InputEnded:Connect(function(input)
	    if input.UserInputType == Enum.UserInputType.MouseButton1 then
	        dragging = false
	    end
	end))

	L.track(SpeedInput.FocusLost:Connect(function()
	    local val = tonumber(SpeedInput.Text)
	    if val then
	        flight:setSpeed(val)
	    else
	        flight:setSpeed(40)
	    end
	    SpeedInput.Text = tostring(flight.flySpeed)
	end))

	L.track(FlyBtn.MouseButton1Click:Connect(function()
	    if flight.isFlying then
	        flight:stopFly()
	        FlyBtn.Text = TranslateText("飞行")
	        FlyBtn.BackgroundColor3 = BTN_OFF
	    else
	        flight:startFly()
	        FlyBtn.Text = TranslateText("飞行开")
	        FlyBtn.BackgroundColor3 = BTN_ON
	        FlyBtn.TextColor3 = BTN_ON_TEXT
	    end
	end))

	L.track(DestroyUI.MouseButton1Click:Connect(function()
	    flight:stopFly()
	    for _, c in dragConns do pcall(function() c:Disconnect() end) end
	    ScreenGui:Destroy()
	end))

	MainFrame.Size = UDim2.new(0,0,0,0)
	MainFrame:TweenSize(UDim2.new(0,150,0,145), Enum.EasingDirection.Out, Enum.EasingStyle.Back, 0.4, true)
end
local AutoESPTabbox = Tabs.Auto:AddRightTabbox()
do
	local AutoLeftGroup = AutoESPTabbox:AddTab("\u{50F5}\u{5C38}\u{900F}\u{89C6}")
	AutoLeftGroup:AddCheckbox("ZombieEspTextToggle", { Text = "\u{9690}\u{85CF}\u{6807}\u{7B7E}\u{6587}\u{5B57}", Default = false,
		["Callback"] = function(Value)
			L.zombieEspHideText = Value
			L.refreshZombieESP()
		end
	})
	local espRows = {}
	espRows.Sword = AutoLeftGroup:AddCheckbox("ESPSword", { Text = "\u{900F}\u{89C6}\u{80F8}\u{7532}\u{9A91}\u{5175}", Default = false,
		["Callback"] = function(Value)
			L.zombieEspEnabled.Sword = Value
			L.refreshZombieESP()
		end
	})
	espRows.Barrel = AutoLeftGroup:AddCheckbox("ESPBarrel", { Text = "\u{900F}\u{89C6}\u{81EA}\u{7206}", Default = false,
		["Callback"] = function(Value)
			L.zombieEspEnabled.Barrel = Value
			L.refreshZombieESP()
		end
	})
	espRows.FTorso = AutoLeftGroup:AddCheckbox("ESPFTorso", { Text = "\u{900F}\u{89C6}\u{63D0}\u{706F}\u{4EBA}", Default = false,
		["Callback"] = function(Value)
			L.zombieEspEnabled.FTorso = Value
			L.refreshZombieESP()
		end
	})
	espRows.Runner = AutoLeftGroup:AddCheckbox("ESPRunner", { Text = "\u{900F}\u{89C6}\u{5954}\u{8DD1}\u{8005}", Default = false,
		["Callback"] = function(Value)
			L.zombieEspEnabled.Runner = Value
			L.refreshZombieESP()
		end
	})
	espRows.Normal = AutoLeftGroup:AddCheckbox("ESPNormal", { Text = "\u{900F}\u{89C6}\u{5C71}\u{4F2F}\u{4E50}", Default = false,
		["Callback"] = function(Value)
			L.zombieEspEnabled.Normal = Value
			L.refreshZombieESP()
		end
	})
	espRows.Headless = AutoLeftGroup:AddCheckbox("ESPHeadless", { Text = "\u{900F}\u{89C6}\u{65E0}\u{5934}\u{58EB}\u{5175}", Default = false,
		["Callback"] = function(Value)
			L.zombieEspEnabled.Headless = Value
			L.refreshZombieESP()
		end
	})
	espRows.Sapper = AutoLeftGroup:AddCheckbox("ESPSapper", { Text = "\u{900F}\u{89C6}\u{65A7}\u{5934}\u{50F5}\u{5C38}", Default = false,
		["Callback"] = function(Value)
			L.zombieEspEnabled.Sapper = Value
			L.refreshZombieESP()
		end
	})
	AutoLeftGroup:AddCheckbox("BotESPEnable", { Text = "\u{900F}\u{89C6}Bot", Default = false,
		["Callback"] = function(Value)
			L.botEspEnabled = Value
			if Value then
				L.updateBotESP()
				L.startBotEspRefresh()
			else
				L.stopBotEspRefresh()
				L.clearBotESP()
			end
		end
	})
	AutoLeftGroup:AddCheckbox("HeadlessHighlightToggle", { Text = "\u{900F}\u{89C6}\u{65E0}\u{5934}\u{9A91}\u{58EB}", Default = false,
		["Callback"] = function(Value)
			L.toggleHeadlessHighlight(Value)
		end
	})
	AutoLeftGroup:AddCheckbox("DraculaHighlightToggle", { Text = "\u{900F}\u{89C6}\u{5FB7}\u{53E4}\u{62C9}", Default = false,
		["Callback"] = function(Value)
			L.toggleDraculaHighlight(Value)
		end
	})
	AutoLeftGroup:AddCheckbox("BoomDrawToggle", { Text = "\u{81EA}\u{7206}\u{5012}\u{8BA1}\u{65F6}\u{663E}\u{793A}", Default = false,
		["Callback"] = function(Value)
			if Value then
				L.boomDraw.start()
			else
				L.boomDraw.stop()
			end
		end
	})
	AutoLeftGroup:AddDivider()
	L.noZombieAnim = L.noZombieAnim or {}
	L.noZombieAnim.enabled = false
	L.noZombieAnim.loopConn = nil
	L.noZombieAnim.pending = {}
	function L.noZombieAnim.stripModel(model)
		if not model or not model.Parent then
			return
		end
		for _, d in model:GetDescendants() do
			if d:IsA("Animator") then
				pcall(function()
					for _, t in d:GetPlayingAnimationTracks() do
						t:Stop(0)
					end
				end)
				pcall(function()
					d:Destroy()
				end)
			elseif d:IsA("AnimationController") then
				pcall(function()
					for _, t in d:GetPlayingAnimationTracks() do
						t:Stop(0)
					end
				end)
				pcall(function()
					d:Destroy()
				end)
			end
		end
		local hum = model:FindFirstChildOfClass("Humanoid")
		if hum then
			pcall(function()
				hum.EvaluateStateMachine = false
			end)
			pcall(function()
				for _, t in hum:GetPlayingAnimationTracks() do
					t:Stop(0)
				end
			end)
		end
	end
	function L.noZombieAnim.scan()
		local folders = { workspace:FindFirstChild("Zombies"), workspace:FindFirstChild("Camera") }
		for _, f in folders do
			if f then
				for _, m in f:GetDescendants() do
					if m:IsA("Model") then
						if not L.noZombieAnim.pending[m] then
							L.noZombieAnim.pending[m] = tick()
						elseif tick() - L.noZombieAnim.pending[m] >= 4.5 then
							L.noZombieAnim.stripModel(m)
						end
					end
				end
			end
		end
		for m in L.noZombieAnim.pending do
			if not m.Parent then
				L.noZombieAnim.pending[m] = nil
			end
		end
	end
	function L.noZombieAnim.start()
		if L.noZombieAnim.enabled then
			return
		end
		L.noZombieAnim.enabled = true
		if not L.noZombieAnim.loopConn then
			L.noZombieAnim.loopConn = L.track(RunService.Heartbeat:Connect(function()
				if not getgenv()._canRun("thr_noZombieAnim", 0.2) then
					return
				end
				if L.noZombieAnim.enabled then
					pcall(L.noZombieAnim.scan)
				end
			end))
		end
	end
	function L.noZombieAnim.stop()
		L.noZombieAnim.enabled = false
		if L.noZombieAnim.loopConn then
			L.noZombieAnim.loopConn:Disconnect()
			L.noZombieAnim.loopConn = nil
		end
		L.noZombieAnim.pending = {}
	end
	AutoLeftGroup:AddCheckbox("NoZombieAnimToggle", { Text = "\u{7981}\u{7528}\u{50F5}\u{5C38}\u{52A8}\u{753B}", Default = false,
		["Callback"] = function(v)
			if v then
				L.noZombieAnim.start()
			else
				L.noZombieAnim.stop()
			end
		end
	})
	local zombieEspStyle = {
		{ key = "Sword", title = "\u{80F8}\u{7532}\u{9A91}\u{5175}", color = c3rgb(255, 0, 255) },
		{ key = "Barrel", title = "\u{81EA}\u{7206}", color = c3rgb(250, 250, 0) },
		{ key = "FTorso", title = "\u{63D0}\u{706F}\u{4EBA}", color = c3rgb(255, 120, 0) },
		{ key = "Runner", title = "\u{5954}\u{8DD1}\u{8005}", color = c3rgb(255, 50, 50) },
		{ key = "Normal", title = "\u{5C71}\u{4F2F}\u{4E50}", color = c3rgb(144, 238, 144) },
		{ key = "Headless", title = "\u{65E0}\u{5934}\u{58EB}\u{5175}", color = c3rgb(255, 215, 0) },
		{ key = "Sapper", title = "\u{65A7}\u{5934}\u{50F5}\u{5C38}", color = c3rgb(200, 160, 255) }
	}
	L.zombieEspColor = L.zombieEspColor or {}
	L.zombieEspFillTransparency = L.zombieEspFillTransparency or {}
	L.zombieEspOutlineTransparency = L.zombieEspOutlineTransparency or {}
	for _, info in zombieEspStyle do
		local key = info.key
		local row = espRows[key]
		row:AddColorPicker("ZombieColor_" .. key, { Title = info.title .. " \u{989C}\u{8272}", Default = info.color,
			["Callback"] = function(c)
				L.zombieEspColor[key] = c
				if L.refreshZombieESP then L.refreshZombieESP() end
			end
		})
		local settings = row:AddSettings()
		settings:AddSlider("ZombieFill_" .. key, { Text = "\u{9AD8}\u{4EAE}\u{900F}\u{660E}\u{5EA6}", Default = 70, Min = 0, Max = 100, Rounding = 0,
			["Callback"] = function(v)
				L.zombieEspFillTransparency[key] = v / 100
				if L.refreshZombieESP then L.refreshZombieESP() end
			end
		})
		settings:AddSlider("ZombieOutline_" .. key, { Text = "\u{63CF}\u{8FB9}\u{900F}\u{660E}\u{5EA6}", Default = 70, Min = 0, Max = 100, Rounding = 0,
			["Callback"] = function(v)
				L.zombieEspOutlineTransparency[key] = v / 100
				if L.refreshZombieESP then L.refreshZombieESP() end
			end
		})
	end
	AutoLeftGroup:AddSlider("ZombieEspRange", { Text = "透视最远距离", Default = 200, Min = 10, Max = 1000, Rounding = 0,
		["Callback"] = function(v)
			L.ZOMBIE_ESP_RANGE = v
			if L.refreshZombieESP then L.refreshZombieESP() end
		end
	})
end
local AutoPlayerESPGroup = AutoESPTabbox:AddTab("\u{73A9}\u{5BB6}\u{900F}\u{89C6}")
AutoPlayerESPGroup:AddCheckbox("PlayerESPEnable", { Text = "\u{542F}\u{7528}\u{73A9}\u{5BB6}\u{900F}\u{89C6}", Default = false,
	["Callback"] = function(Value)
		L.espPlayerEnabled = Value
		if Value then
			L.refreshAllPlayers()
			L.startPlayerESPRefresh()
		else
			L.stopPlayerESPRefresh()
			for _, player in Players:GetPlayers() do
				L.destroyPlayerComponents(player)
			end
		end
	end
})
AutoPlayerESPGroup:AddSlider("PlayerEspRange", { Text = "透视最远距离", Default = 300, Min = 10, Max = 1000, Rounding = 0,
	["Callback"] = function(v)
		L.playerEspRange = v
		L.refreshAllPlayers()
	end
})
AutoPlayerESPGroup:AddCheckbox("PlayerESPName", { Text = "\u{663E}\u{793A}\u{73A9}\u{5BB6}\u{540D}\u{79F0}", Default = false,
	["Callback"] = function(Value)
		L.espShowNames = Value
		L.refreshAllPlayers()
	end
})
AutoPlayerESPGroup:AddCheckbox("PlayerESPDistance", { Text = "\u{663E}\u{793A}\u{8DDD}\u{79BB}", Default = false,
		["Callback"] = function(Value)
			L.espShowDistance = Value
			L.syncEspDistance()
			L.refreshAllPlayers()
		end
	})
AutoPlayerESPGroup:AddCheckbox("PlayerESPHealth", { Text = "\u{663E}\u{793A}\u{73A9}\u{5BB6}\u{8840}\u{91CF}", Default = false,
	["Callback"] = function(Value)
		L.espShowHealth = Value
		L.refreshAllPlayers()
	end
})
AutoPlayerESPGroup:AddCheckbox("PlayerESPTeam", { Text = "\u{961F}\u{4F0D}\u{68C0}\u{6D4B}", Default = false,
	["Callback"] = function(Value)
		L.espTeamCheckPlayer = Value
		L.refreshAllPlayers()
	end
})
AutoPlayerESPGroup:AddCheckbox("PlayerESPInfection", { Text = "\u{663E}\u{793A}\u{73A9}\u{5BB6}\u{611F}\u{67D3}\u{503C}", Default = false,
	["Callback"] = function(Value)
		L.infectionEnabled = Value
		if Value then
			L.startInfectionUpdating()
		else
			L.stopInfectionUpdating()
		end
	end
})
AutoPlayerESPGroup:AddCheckbox("PlayerESPJob", { Text = "\u{663E}\u{793A}\u{73A9}\u{5BB6}\u{804C}\u{4E1A}", Default = false,
	["Callback"] = function(Value)
		if Value then
			L.startJobUpdating()
		else
			L.stopJobUpdating()
		end
	end
})
do
	local AutoItemESPGroup = AutoESPTabbox:AddTab("\u{7269}\u{54C1}\u{900F}\u{89C6}")
	local SilverESP = { enabled = false, highlights = {}, tags = {}, descendConn = nil, scanConn = nil }
	local SILVER_COLOR = Color3.fromRGB(192, 192, 210)
	local SILVER_TEXT = "\u{94F6}\u{5668}"
	local SILVER_NAME = "Silver"
	function SilverESP.getAdornee(obj)
		if obj:IsA("BasePart") then
			return obj
		elseif obj:IsA("Model") then
			return obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart", true)
		elseif obj:IsA("Tool") then
			return obj:FindFirstChild("Handle") or obj:FindFirstChildWhichIsA("BasePart", true)
		end
		return nil
	end
	function SilverESP.addInstance(obj)
		if not obj or not obj.Parent then
			return
		end
		if SilverESP.highlights[obj] then
			return
		end
		local objValLocal = obj:IsA("Model") or obj:IsA("BasePart")
		if not (objValLocal or obj:IsA("Tool")) then
			return
		end
		local adornee = SilverESP.getAdornee(obj)
		if not adornee then
			return
		end
		local hl, bill = L.createEspVisual(obj, "Silver", SILVER_COLOR, SILVER_TEXT, adornee)
		SilverESP.highlights[obj] = hl
		SilverESP.tags[obj] = bill
	end
	function SilverESP.removeInstance(obj)
		if SilverESP.highlights[obj] then
			pcall(function()
				SilverESP.highlights[obj]:Destroy()
			end)
			SilverESP.highlights[obj] = nil
		end
		if SilverESP.tags[obj] then
			pcall(function()
				SilverESP.tags[obj]:Destroy()
			end)
			SilverESP.tags[obj] = nil
		end
	end
	function SilverESP.scanRoot(root)
		if not root then
			return
		end
		if root == workspace then
			for inst in L.getInstanceSet() do
				if inst.Name == SILVER_NAME and inst:IsDescendantOf(workspace) then
					SilverESP.addInstance(inst)
				end
			end
			return
		end
		for _, obj in root:GetDescendants() do
			if obj.Name == SILVER_NAME then
				SilverESP.addInstance(obj)
			end
		end
	end
	function SilverESP.start()
		if SilverESP.enabled then
			return
		end
		SilverESP.enabled = true
		SilverESP.scanRoot(workspace)
		pcall(function()
			SilverESP.scanRoot(game:GetService("ReplicatedStorage"))
		end)
		SilverESP.descendConn = L.track(workspace.DescendantAdded:Connect(function(obj)
			if not SilverESP.enabled then
				return
			end
			if obj.Name == SILVER_NAME then
				task.wait(0.1)
				if SilverESP.enabled then
					SilverESP.addInstance(obj)
				end
			end
		end))
		SilverESP.scanConn = L.track(RunService.Heartbeat:Connect(function()
			if not getgenv()._canRun("thr_silverESP", 0.15) then
				return
			end
			if not SilverESP.enabled then
				return
			end
			for obj, _ in SilverESP.highlights do
				if not obj.Parent then
					SilverESP.removeInstance(obj)
				end
			end
		end))
	end
	function SilverESP.stop()
		if not SilverESP.enabled then
			return
		end
		SilverESP.enabled = false
		if SilverESP.descendConn then
			SilverESP.descendConn:Disconnect()
			SilverESP.descendConn = nil
		end
		if SilverESP.scanConn then
			SilverESP.scanConn:Disconnect()
			SilverESP.scanConn = nil
		end
		for obj, _ in SilverESP.highlights do
			SilverESP.removeInstance(obj)
		end
	end
	L.silverESP = SilverESP
	AutoItemESPGroup:AddCheckbox("SilverESPToggle", { Text = "\u{94F6}\u{5668}\u{900F}\u{89C6}", Default = false,
		["Callback"] = function(state)
			if state then
				SilverESP.start()
			else
				SilverESP.stop()
			end
		end
	})
	local function createMapItemESP(labelText, itemNames, fillColor)
		local esp = { enabled = false, highlights = {}, tags = {}, itemNameSet = {}, descendConn = nil, scanConn = nil,
			labelText = labelText, fillColor = fillColor or c3rgb(255, 255, 255)
		}
		for _, n in itemNames do
			esp.itemNameSet[n] = true
		end
		function esp.getAdornee(obj)
			if obj:IsA("BasePart") then
				return obj
			elseif obj:IsA("Model") then
				return obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart", true)
			elseif obj:IsA("Tool") then
				return obj:FindFirstChild("Handle") or obj:FindFirstChildWhichIsA("BasePart", true)
			end
			return nil
		end
		function esp.addInstance(obj)
			if not obj or not obj.Parent then
				return
			end
			if esp.highlights[obj] then
				return
			end
			local tmp5 = obj:IsA("Model") or obj:IsA("BasePart")
			if not (tmp5 or obj:IsA("Tool")) then
				return
			end
			local adornee = esp.getAdornee(obj)
			if not adornee then
				return
			end
			local hl, bill = L.createEspVisual(obj, "MapItem", esp.fillColor, esp.labelText, adornee)
			esp.highlights[obj] = hl
			esp.tags[obj] = bill
		end
		function esp.removeInstance(obj)
			if esp.highlights[obj] then
				pcall(function()
					esp.highlights[obj]:Destroy()
				end)
				esp.highlights[obj] = nil
			end
			if esp.tags[obj] then
				pcall(function()
					esp.tags[obj]:Destroy()
				end)
				esp.tags[obj] = nil
			end
		end
		function esp.scanRoot(root)
			if not root then
				return
			end
			for _, obj in root:GetDescendants() do
				if esp.itemNameSet[obj.Name] then
					esp.addInstance(obj)
				end
			end
		end
		function esp.start()
			if esp.enabled then
				return
			end
			esp.enabled = true
			esp.scanRoot(workspace)
			pcall(function()
				esp.scanRoot(ReplicatedStorage)
			end)
			esp.descendConn = L.track(workspace.DescendantAdded:Connect(function(obj)
				if not esp.enabled then
					return
				end
				if esp.itemNameSet[obj.Name] then
					task.wait(0.1)
					if esp.enabled then
						esp.addInstance(obj)
					end
				end
			end))
			esp.scanConn = L.track(RunService.Heartbeat:Connect(function()
				if not getgenv()._canRun("thr_esp_" .. esp.labelText, 0.15) then
					return
				end
				if not esp.enabled then
					return
				end
				for obj in esp.highlights do
					if not obj.Parent then
						esp.removeInstance(obj)
					end
				end
			end))
		end
		function esp.stop()
			if not esp.enabled then
				return
			end
			esp.enabled = false
			if esp.descendConn then
				esp.descendConn:Disconnect()
				esp.descendConn = nil
			end
			if esp.scanConn then
				esp.scanConn:Disconnect()
				esp.scanConn = nil
			end
			for obj in esp.highlights do
				esp.removeInstance(obj)
			end
		end
		return esp
	end
	local MapItemCloth = createMapItemESP("\u{5E03}\u{6599}", { "SupplyVisualizer" }, c3rgb(82, 180, 126))
	AutoItemESPGroup:AddCheckbox("MapItemClothToggle", { Text = "\u{9AD8}\u{4EAE}\u{5E03}\u{6599}", Default = false,
		["Callback"] = function(state)
			if state then
				MapItemCloth.start()
			else
				MapItemCloth.stop()
			end
		end
	})
	local MapItemSupply = createMapItemESP("\u{8865}\u{7ED9}\u{7BB1}", { "ReplenishBox" }, c3rgb(226, 176, 74))
	AutoItemESPGroup:AddCheckbox("MapItemSupplyToggle", { Text = "\u{9AD8}\u{4EAE}\u{8865}\u{7ED9}\u{7BB1}", Default = false,
		["Callback"] = function(state)
			if state then
				MapItemSupply.start()
			else
				MapItemSupply.stop()
			end
		end
	})
	local MapItemAmmoRound = createMapItemESP("\u{5706}\u{5F39}", { "RoundShotBox" }, c3rgb(60, 140, 255))
	AutoItemESPGroup:AddCheckbox("MapItemAmmoRoundToggle", { Text = "\u{9AD8}\u{4EAE}\u{5706}\u{5F39}", Default = false,
		["Callback"] = function(state)
			if state then
				MapItemAmmoRound.start()
			else
				MapItemAmmoRound.stop()
			end
		end
	})
	local MapItemAmmoGrape = createMapItemESP("\u{8461}\u{8404}\u{5F39}", { "GrapeBox" }, c3rgb(60, 140, 255))
	AutoItemESPGroup:AddCheckbox("MapItemAmmoGrapeToggle", { Text = "\u{9AD8}\u{4EAE}\u{8461}\u{8404}\u{5F39}", Default = false,
		["Callback"] = function(state)
			if state then
				MapItemAmmoGrape.start()
			else
				MapItemAmmoGrape.stop()
			end
		end
	})
	local MapItemAmmoCanister = createMapItemESP("\u{7F50}\u{5F39}", { "CanisterBox" }, c3rgb(60, 140, 255))
	AutoItemESPGroup:AddCheckbox("MapItemAmmoCanisterToggle", { Text = "\u{9AD8}\u{4EAE}\u{7F50}\u{5F39}", Default = false,
		["Callback"] = function(state)
			if state then
				MapItemAmmoCanister.start()
			else
				MapItemAmmoCanister.stop()
			end
		end
	})
	local MapItemCannonSpanish = createMapItemESP("\u{897F}\u{73ED}\u{7259}\u{70AE}", { "SpanishCannon" }, c3rgb(230, 236, 245))
	AutoItemESPGroup:AddCheckbox("MapItemCannonSpanishToggle", { Text = "\u{9AD8}\u{4EAE}\u{897F}\u{73ED}\u{7259}\u{70AE}", Default = false,
		["Callback"] = function(state)
			if state then
				MapItemCannonSpanish.start()
			else
				MapItemCannonSpanish.stop()
			end
		end
	})
	local MapItemCannon12Pound = createMapItemESP("12\u{78C5}\u{70AE}", { "12 Pound Gun" }, c3rgb(230, 236, 245))
	AutoItemESPGroup:AddCheckbox("MapItemCannon12PoundToggle", { Text = "\u{9AD8}\u{4EAE}12\u{78C5}\u{70AE}", Default = false,
		["Callback"] = function(state)
			if state then
				MapItemCannon12Pound.start()
			else
				MapItemCannon12Pound.stop()
			end
		end
	})
	local MapItemCannonMoss = createMapItemESP("\u{82D4}\u{85D3}\u{70AE}", { "Moss_Cannon" }, c3rgb(230, 236, 245))
	AutoItemESPGroup:AddCheckbox("MapItemCannonMossToggle", { Text = "\u{9AD8}\u{4EAE}\u{82D4}\u{85D3}\u{70AE}", Default = false,
		["Callback"] = function(state)
			if state then
				MapItemCannonMoss.start()
			else
				MapItemCannonMoss.stop()
			end
		end
	})
	AutoItemESPGroup:AddCheckbox("GrenadeESPToggle", { Text = "\u{624B}\u{96F7}\u{900F}\u{89C6}", Default = false,
		["Callback"] = function(state)
			if not L.grenadeESP then
				return
			end
			if state then
				if L.grenadeESP.start then
					L.grenadeESP.start()
				end
			elseif L.grenadeESP.stop then
				L.grenadeESP.stop()
			end
		end
	})
	AutoItemESPGroup:AddDropdown("MortarAimMode", { Text = "\u{7784}\u{51C6}\u{7AEF}",
		Values = { "\u{624B}\u{673A}", "PC" }, Default = 1,
		["Callback"] = function(v)
			if L.grenadeTrajectory and L.grenadeTrajectory.setAimMode then
				L.grenadeTrajectory.setAimMode(v)
			end
		end
	})
	AutoItemESPGroup:AddCheckbox("GrenadeTrajectoryToggle", { Text = "\u{663E}\u{793A}\u{624B}\u{70AE}\u{8F68}\u{8FF9}", Default = false,
		["Callback"] = function(state)
			if state then
				L.grenadeTrajectory.start()
				if L.handMortar then
					L.handMortar.setEnabled(true)
				end
			else
				L.grenadeTrajectory.stop()
				if L.handMortar then
					L.handMortar.setEnabled(false)
				end
			end
		end
	})
	AutoItemESPGroup:AddCheckbox("CannonSupplies", { Text = "\u{706B}\u{70AE}\u{7269}\u{8D44}\u{900F}\u{89C6}", Default = false,
		["Callback"] = function(v)
			L.cannonSupplies.toggle(v)
		end
	})
	end
do
	local G = { running = false, highlights = {}, spheres = {}, candidates = {}, handheldTags = {}, wsPlayers = nil,
		descConn = nil, scanThread = nil, renderConn = nil, RADIUS = 15.5, TRANSPARENCY = 0.82,
		COLOR_IDLE = Color3.fromRGB(255, 220, 60), COLOR_HOT = Color3.fromRGB(255, 0, 0), Y_OFFSET = -1.5,
		DEDUP_SQ = 25, TAG_BASE_W = 90, TAG_BASE_H = 30, TAG_BASE_TS = 20, TAG_STUDS_Y = -4.5,
		TAG_REF_DIST = 25, TAG_MIN_SCALE = 0.35, TAG_MAX_SCALE = 1.8, Players = Players,
		RunService = RunService
	}
	G.LocalPlayer = G.Players.LocalPlayer
	function G.getWsPlayers()
		local wp = G.wsPlayers
		if wp and wp.Parent then
			return wp
		end
		G.wsPlayers = workspace:FindFirstChild("Players")
		return G.wsPlayers
	end
	function G.isGrenade(name)
		local n = tostring(name):lower()
		if n:find("bombrangesphere") or n:find("grenadeblastsphere") then
			return false
		end
		local nVal = n:find("grenade") or n:find("\u{624B}\u{96F7}")
		local sc4S1ValRef = nVal or n:find("frag")
		local sc4S2ValRef = sc4S1ValRef or n:find("bomb")
		return sc4S2ValRef or n:find("bomba")
	end
	function G.hasHumanoid(obj)
		local p = obj
		while p and p ~= workspace do
			if p:IsA("Model") and p:FindFirstChildOfClass("Humanoid") then
				return true
			end
			p = p.Parent
		end
		return false
	end
	function G.isInCharacter(obj)
		local wp = G.getWsPlayers()
		if not wp then
			return false
		end
		local model = obj:FindFirstAncestorOfClass("Model")
		return model ~= nil and model:IsDescendantOf(wp)
	end
	function G.getRoot(obj)
		if not obj or not obj.Parent then
			return nil
		end
		if obj:IsA("Model") then
			return obj
		end
		return obj:FindFirstAncestorOfClass("Model") or obj
	end
	function G.getRootPos(root)
		if root:IsA("BasePart") then
			return root.Position
		end
		local rootVal = root.PrimaryPart or root:FindFirstChildWhichIsA("BasePart", true)
		local p = rootVal
		return rootVal and p.Position
	end
	function G.addHandheldTag(char)
		if G.handheldTags[char] then
			return
		end
		local hrp = char:FindFirstChild("HumanoidRootPart")
		if not hrp then
			return
		end
		local gui = New("BillboardGui", { Name = "GrenadeHandTag", Size = UDim2.new(0, G.TAG_BASE_W, 0, G.TAG_BASE_H),
			StudsOffset = Vector3.new(0, G.TAG_STUDS_Y, 0), AlwaysOnTop = true, Adornee = hrp
		}, hrp)
		local bg = New("Frame", { Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.4,
			BorderSizePixel = 0
		}, gui)
		Instance.new("UICorner", bg).CornerRadius = UDim.new(0, 6)
		New("TextLabel", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "\u{624B}\u{96F7}",
			TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBold, TextSize = G.TAG_BASE_TS
		}, bg)
		G.handheldTags[char] = gui
	end
	function G.removeHandheldTag(char)
		local gui = G.handheldTags[char]
		if gui then
			gui:Destroy()
		end
		G.handheldTags[char] = nil
	end
	function G.addHighlight(root)
		if G.highlights[root] then
			return
		end
		local adornee
		if root:IsA("BasePart") then
			adornee = root
		elseif root:IsA("Model") then
			adornee = root.PrimaryPart or root:FindFirstChildWhichIsA("BasePart", true)
		elseif root:IsA("Tool") then
			adornee = root:FindFirstChild("Handle") or root:FindFirstChildWhichIsA("BasePart", true)
		end
		if not adornee then
			return
		end
		local hl = New("Highlight", { FillColor = Color3.fromRGB(255, 50, 50), OutlineColor = Color3.fromRGB(255, 255, 0),
			FillTransparency = 0.8, OutlineTransparency = 0.45, DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
			Adornee = adornee
		}, adornee)
		G.highlights[root] = hl
	end
	function G.removeHighlight(root)
		local hl = G.highlights[root]
		if hl then
			hl:Destroy()
		end
		G.highlights[root] = nil
	end
	function G.hasSphereNear(pos)
		for _, s in G.spheres do
			if s and s.Parent then
				local d = s.Position - pos
				if d.X * d.X + d.Y * d.Y + d.Z * d.Z < G.DEDUP_SQ then
					return true
				end
			end
		end
		return false
	end
	function G.addSphere(root, pos)
		if G.hasSphereNear(pos) then
			return
		end
		local s = New("Part", { Name = "GrenadeBlastSphere", Shape = Enum.PartType.Block,
			Size = Vector3.new(G.RADIUS * 2, G.RADIUS * 2 + 2, G.RADIUS * 2), Color = G.COLOR_IDLE,
			Material = Enum.Material.Neon, Transparency = G.TRANSPARENCY, Anchored = true, CanCollide = false,
			CanQuery = false, CanTouch = false, CastShadow = false,
			Position = pos + Vector3.new(0, G.Y_OFFSET, 0)
		}, workspace)
		New("SpecialMesh", { MeshType = Enum.MeshType.Sphere, Scale = Vector3.new(1, 1, 1) }, s)
		G.spheres[root] = s
	end
	function G.removeSphere(root)
		local s = G.spheres[root]
		if s then
			s:Destroy()
		end
		G.spheres[root] = nil
	end
	function G.scan()
		for root in G.candidates do
			if not root.Parent or G.isInCharacter(root) or root:IsA("Tool") or G.hasHumanoid(root) then
				G.candidates[root] = nil
				G.removeHighlight(root)
				G.removeSphere(root)
			elseif not G.highlights[root] then
				local pos = G.getRootPos(root)
				if pos then
					G.addHighlight(root)
					G.addSphere(root, pos)
				end
			end
		end
		for root in G.highlights do
			if not root.Parent or G.isInCharacter(root) or root:IsA("Tool") or G.hasHumanoid(root) then
				G.removeHighlight(root)
				G.removeSphere(root)
				G.candidates[root] = nil
			end
		end
	end
	function G.updateTagSizes(camera)
		for _, gui in G.handheldTags do
			local hrp = gui.Adornee
			if not (hrp and hrp.Parent and camera) then
				continue
			end
			local dist = (camera.CFrame.Position - hrp.Position).Magnitude
			local scale = G.TAG_REF_DIST / math.max(dist, 1)
			if scale < G.TAG_MIN_SCALE then
				scale = G.TAG_MIN_SCALE
			end
			if scale > G.TAG_MAX_SCALE then
				scale = G.TAG_MAX_SCALE
			end
			gui.Size = UDim2.new(0, G.TAG_BASE_W * scale, 0, G.TAG_BASE_H * scale)
			local bg = gui:FindFirstChildOfClass("Frame")
			if bg then
				local label = bg:FindFirstChildOfClass("TextLabel")
				if label then
					local ts = math.floor(G.TAG_BASE_TS * scale + 0.5)
					if ts < 4 then
						ts = 4
					end
					if label.TextSize ~= ts then
						label.TextSize = ts
					end
				end
			end
		end
	end
	function G.render()
		if not G.running then
			return
		end
		local players = G.Players:GetPlayers()
		local playerCount = #players
		local camera = workspace.CurrentCamera
		for i = 1, playerCount do
			local plr = players[i]
			local char = plr.Character
			if char then
				local tool = char:FindFirstChildOfClass("Tool")
				if tool and G.isGrenade(tool.Name) then
					G.removeHighlight(tool)
					G.removeSphere(tool)
					if plr ~= G.LocalPlayer and not G.handheldTags[char] then
						G.addHandheldTag(char)
					end
				elseif G.handheldTags[char] then
					G.removeHandheldTag(char)
				end
			end
		end
		G.updateTagSizes(camera)
		for root, s in G.spheres do
			if not (s and s.Parent and root.Parent) then
				continue
			end
			local pos = G.getRootPos(root)
			if not pos then
				continue
			end
			local cx = pos.X
			local cy = pos.Y + G.Y_OFFSET
			local cz = pos.Z
			s.Position = Vector3.new(cx, cy, cz)
			local inRange = false
			local rSq = G.RADIUS * G.RADIUS
			for i = 1, playerCount do
				local c = players[i].Character
				local chumanoidRootPartPart = c and c:FindFirstChild("HumanoidRootPart")
				local hrp = chumanoidRootPartPart
				if chumanoidRootPartPart then
					local p = hrp.Position
					local dx, dy, dz = p.X - cx, p.Y - cy, p.Z - cz
					if dx * dx + dy * dy + dz * dz <= rSq then
						inRange = true
						break
					end
				end
			end
			local inRangeRef = inRange and G.COLOR_HOT
			s.Color = inRangeRef or G.COLOR_IDLE
		end
	end
	function G.onAdded(obj)
		if not G.running then
			return
		end
		if not (obj:IsA("Model") or obj:IsA("BasePart")) then
			return
		end
		if not G.isGrenade(obj.Name) then
			return
		end
		if G.isInCharacter(obj) or G.hasHumanoid(obj) then
			return
		end
		local root = G.getRoot(obj)
		if not root then
			return
		end
		if root:GetAttribute("Type") == "Barrel" or root:FindFirstChild("Barrel") ~= nil then
			return
		end
		G.candidates[root] = true
	end
	function G.start()
		if G.running then
			return
		end
		G.running = true
		G.descConn = L.track(workspace.DescendantAdded:Connect(G.onAdded))
		G.scanThread = task.spawn(function()
			while G.running do
				G.scan()
				task.wait(0.3)
			end
		end)
		G.renderConn = L.track(G.RunService.RenderStepped:Connect(G.render))
	end
	function G.stop()
		if not G.running then
			return
		end
		G.running = false
		if G.descConn then
			G.descConn:Disconnect()
			G.descConn = nil
		end
		if G.scanThread then
			task.cancel(G.scanThread)
			G.scanThread = nil
		end
		if G.renderConn then
			G.renderConn:Disconnect()
			G.renderConn = nil
		end
		for root in G.highlights do
			local hl = G.highlights[root]
			if hl then
				hl:Destroy()
			end
		end
		for _, s in G.spheres do
			if s then
				s:Destroy()
			end
		end
		for _, gui in G.handheldTags do
			if gui then
				gui:Destroy()
			end
		end
		table.clear(G.highlights)
		table.clear(G.spheres)
		table.clear(G.candidates)
		table.clear(G.handheldTags)
	end
	L.grenadeESP = L.grenadeESP or {}
	L.grenadeESP.start = G.start
	L.grenadeESP.stop = G.stop
end
do
	local T = { running = false, traj = {}, candidates = {}, descConn = nil, renderConn = nil,
		Players = Players, RunService = RunService,
		STEP = 0.6, MAXPTS = 64, PlayersFolder = nil,
		LINE_COLOR = Color3.fromRGB(255, 170, 40), MARK_COLOR = Color3.fromRGB(255, 60, 60)
	}
	T.LocalPlayer = T.Players.LocalPlayer

	function T.isGrenade(name)
		local n = tostring(name):lower()
		if n:find("bombrangesphere") or n:find("grenadeblastsphere") then
			return false
		end
		return n:find("grenade") or n:find("frag") or n:find("bomb") or n:find("bomba")
	end

	function T.wsPlayers()
		local wp = T.PlayersFolder
		if wp and wp.Parent then
			return wp
		end
		T.PlayersFolder = workspace:FindFirstChild("Players")
		return T.PlayersFolder
	end

	function T.isInCharacter(obj)
		local wp = T.wsPlayers()
		if not wp then
			return false
		end
		local model = obj:FindFirstAncestorOfClass("Model")
		return model ~= nil and model:IsDescendantOf(wp)
	end

	function T.isCarried(obj)
		if T.isInCharacter(obj) then
			return true
		end
		local node = obj
		while node do
			if node:IsA("Tool") or node:IsA("Humanoid") then
				return true
			end
			node = node.Parent
		end
		return false
	end

	function T.getRoot(obj)
		if not obj or not obj.Parent then
			return nil
		end
		if obj:IsA("Vector3Value") then
			return obj
		end
		if obj:IsA("Model") then
			return obj
		end
		return obj:FindFirstAncestorOfClass("Model") or obj
	end

	function T.rootPos(root)
		if root:IsA("Vector3Value") then
			return root.Value
		end
		if root:IsA("BasePart") then
			return root.Position
		end
		local p = root.PrimaryPart or root:FindFirstChildWhichIsA("BasePart", true)
		return p and p.Position
	end

	function T.makeSeg()
		local p = Instance.new("Part")
		p.Material = Enum.Material.Neon
		p.Color = T.LINE_COLOR
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.CastShadow = false
		p.Size = Vector3.new(0.15, 0.15, 0.15)
		p.Parent = workspace
		return p
	end

	function T.placeSeg(seg, a, b)
		local mid = (a + b) / 2
		seg.Position = mid
		seg.Size = Vector3.new(0.15, 0.15, (b - a).Magnitude)
		seg.CFrame = CFrame.lookAt(mid, b)
	end

	function T.makeMarker()
		local m = Instance.new("Part")
		m.Shape = Enum.PartType.Ball
		m.Material = Enum.Material.Neon
		m.Color = T.MARK_COLOR
		m.Anchored = true
		m.CanCollide = false
		m.CanQuery = false
		m.CanTouch = false
		m.CastShadow = false
		m.Size = Vector3.new(1.2, 1.2, 1.2)
		m.Parent = workspace
		return m
	end

	function T.clearOne(root)
		local tr = T.traj[root]
		if not tr then
			return
		end
		for _, s in tr.segs do
			s:Destroy()
		end
		if tr.marker then
			tr.marker:Destroy()
		end
		T.traj[root] = nil
	end

	function T.updateTraj(root, pos)
		local tr = T.traj[root]
		if not tr then
			T.traj[root] = { pts = { pos }, segs = {}, marker = T.makeMarker() }
			T.traj[root].marker.Position = pos
			return
		end
		tr.marker.Position = pos
		local last = tr.pts[#tr.pts]
		if (pos - last).Magnitude < T.STEP then
			return
		end
		if #tr.pts >= T.MAXPTS then
			return
		end
		table.insert(tr.pts, pos)
		local seg = T.makeSeg()
		T.placeSeg(seg, last, pos)
		table.insert(tr.segs, seg)
	end

	function T.onAdded(obj)
		if not T.running then
			return
		end
		if not (obj:IsA("Model") or obj:IsA("BasePart") or obj:IsA("Vector3Value")) then
			return
		end
		if not T.isGrenade(obj.Name) then
			return
		end
		if T.isCarried(obj) then
			return
		end
		local cam0 = workspace.CurrentCamera
		if cam0 and obj:IsDescendantOf(cam0) then
			return
		end
		local root = T.getRoot(obj)
		if root and root:GetAttribute("Type") ~= "Barrel" and not root:FindFirstChild("Barrel") then
			T.candidates[root] = true
		end
	end

	function T.render()
		if not T.running then
			return
		end
		if T.pred.running then
			T.predRender()
		end
		-- Hoisted: workspace.CurrentCamera is a property read through the service
		-- proxy, and it was being re-read once per candidate, per frame.
		local cam = workspace.CurrentCamera
		for root in T.candidates do
			if not root.Parent or T.isCarried(root) or (cam and root:IsDescendantOf(cam)) then
				T.clearOne(root)
				T.candidates[root] = nil
			else
				local pos = T.rootPos(root)
				if pos then
					T.updateTraj(root, pos)
				end
			end
		end
	end

	function T.start()
		if T.running then
			return
		end
		T.running = true
		T.descConn = L.track(workspace.DescendantAdded:Connect(T.onAdded))
		for d in L.getInstanceSet() do
			T.onAdded(d)
		end
		T.renderConn = L.track(T.RunService.RenderStepped:Connect(T.render))
		T.predStart()
	end

	function T.stop()
		if not T.running then
			return
		end
		T.running = false
		if T.descConn then
			T.descConn:Disconnect()
			T.descConn = nil
		end
		if T.renderConn then
			T.renderConn:Disconnect()
			T.renderConn = nil
		end
		for root in T.traj do
			T.clearOne(root)
		end
		table.clear(T.candidates)
		T.predStop()
	end

	T.pred = { segs = {}, folder = nil, marker = nil, brass = nil, root = nil, held = false,
		emitters = {}, bones = {}, parts = {}, excl = {}, chars = {}, muzzle = nil, bonePrev = {},
		scanAt = 0, resolveAt = 0, lastPoll = 0, lastDraw = 0, hit = 0, seen = false, lit = false,
		eventUntil = 0, charConn = nil, running = false, crossH = nil, crossV = nil,
		ray = RaycastParams.new() }
	T.pred.ray.FilterType = Enum.RaycastFilterType.Exclude
	T.P_SPEED = 214
	T.P_BOUNCE = 0.40
	T.P_MAXBOUNCE = 3
	T.P_REDRAW = 0.07
	T.P_POLL = 0.1
	T.P_SEG_COLOR = Color3.fromRGB(60, 160, 255)
	T.P_MARK_COLOR = Color3.fromRGB(255, 60, 60)
	T.P_PRED_COLOR = Color3.fromRGB(70, 255, 130)
	T.P_PRED_MARK = Color3.fromRGB(255, 215, 60)

	function T.predName(name)
		local n = string.lower(name or "")
		return n:find("mortar") ~= nil
	end

	function T.predFindBrass(root, depth)
		if not root or depth > 5 then
			return nil
		end
		for _, d in root:GetChildren() do
			if d.Name == "Brass" and d:IsA("BasePart") then
				return d
			end
		end
		for _, d in root:GetChildren() do
			if d:IsA("Model") or d:IsA("Folder") or d:IsA("Tool") then
				local r = T.predFindBrass(d, depth + 1)
				if r then
					return r
				end
			end
		end
		return nil
	end

	function T.predWeaponRoot(part)
		local node = part
		while node and node.Parent do
			local p = node.Parent
			if p == workspace or p:IsA("Player") or p.Name == "Players" or p:IsA("Humanoid") then
				return node
			end
			node = p
		end
		return node
	end

	function T.predResolve()
		local P = T.pred
		local now = os.clock()
		if P.brass and now < P.resolveAt and P.brass.Parent and (not P.root or P.root.Parent) then
			return P.root, P.brass, P.held
		end
		P.resolveAt = now + 0.6
		P.root, P.brass, P.held, P.refModel = nil, nil, false, nil
		local char = T.LocalPlayer.Character
		if not char then
			return nil, nil, false
		end
		local tool
		for _, v in char:GetChildren() do
			if v:IsA("Tool") and T.predName(v.Name) then
				tool = v
				break
			end
		end
		local brass, refModel
		if tool then
			brass = T.predFindBrass(tool, 0)
			local mo = tool:FindFirstChild("ModelReference")
			if mo and mo.Value then
				refModel = mo.Value
			end
			if not brass and refModel then
				brass = T.predFindBrass(refModel, 0)
			end
		end
		if not brass then
			brass = T.predFindBrass(char, 0)
		end
		if not brass then
			local wp = T.wsPlayers()
			local owner = wp and wp:FindFirstChild(T.LocalPlayer.Name)
			if owner then
				brass = T.predFindBrass(owner, 0)
			end
		end
		if not brass then
			return nil, nil, false
		end
		local held = false
		if tool and tool.Parent == char then
			held = true
			local bp = T.LocalPlayer:FindFirstChild("Backpack")
			if bp then
				for _, v in bp:GetChildren() do
					if v:IsA("Tool") and T.predName(v.Name) then
						held = false
						break
					end
				end
			end
		end
		P.root = tool or T.predWeaponRoot(brass)
		P.brass = brass
		P.held = held
		P.refModel = refModel
		return P.root, brass, held
	end

	function T.predAmmo(root)
		if not root then
			return true
		end
		local mo = root:FindFirstChild("MeterOrigin", true)
		if not mo then
			return true
		end
		local target = mo
		if mo:IsA("ObjectValue") and mo.Value ~= nil then
			target = mo.Value
		end
		local v
		pcall(function()
			v = target.Value
		end)
		if type(v) == "number" then
			return v > 0
		end
		return true
	end

	function T.predSpeed(root)
		return T.P_SPEED
	end

	function T.predScan(root, brass, char, refModel)
		local P = T.pred
		P.emitters, P.bones, P.parts, P.excl, P.chars, P.muzzle = {}, {}, {}, {}, {}, nil
		local own = {}
		local function mark(n)
			if n then
				own[n] = true
			end
		end
		mark(root)
		mark(brass)
		mark(refModel)
		local node = brass.Parent
		for _ = 1, 4 do
			if not node then
				break
			end
			if node == char or node == workspace or node:IsA("Player") or node.Name == "Players" or node:IsA("Humanoid") then
				break
			end
			own[node] = true
			node = node.Parent
		end
		local roots = { root, brass, refModel }
		local seen = {}
		local fireParent = nil
		local handleRef = nil
		for _, r in roots do
			if r and not seen[r] then
				seen[r] = true
				for _, d in r:GetDescendants() do
					if not handleRef and d.Name == "Handle" and d:IsA("BasePart") then
						handleRef = d
					elseif not fireParent and (d:IsA("ParticleEmitter") or d:IsA("Light")) and d.Name == "Fire" then
						fireParent = d.Parent
					end
				end
			end
		end
		for _, r in roots do
			if r and seen[r] then
				for _, d in r:GetDescendants() do
					if d:IsA("ParticleEmitter") then
						if fireParent then
							if d.Parent == fireParent then
								table.insert(P.emitters, d)
							end
						elseif string.lower(d.Name or ""):find("fire") then
							table.insert(P.emitters, d)
						end
					end
				end
			end
		end
		for _, r in roots do
			if r and own[r] then
				for _, d in r:GetDescendants() do
					if d:IsA("BasePart") then
						table.insert(P.parts, d)
					end
				end
			end
		end
		if handleRef then
			local bone = handleRef:FindFirstChildOfClass("Bone")
			for _ = 1, 14 do
				if not bone then
					break
				end
				table.insert(P.bones, bone)
				bone = bone:FindFirstChildOfClass("Bone")
			end
		end
		local walk = brass
		while walk do
			table.insert(P.excl, walk)
			local par = walk.Parent
			if not par then
				break
			end
			if par == workspace or par:IsA("Player") or par.Name == "Players" or par:IsA("Humanoid") then
				break
			end
			walk = par
		end
		for _, pl in T.Players:GetPlayers() do
			if pl.Character then
				table.insert(P.chars, pl.Character)
			end
		end
		if char then
			table.insert(P.chars, char)
		end
		local function belongs(d)
			local n = d
			for _ = 1, 6 do
				if not n then
					break
				end
				if own[n] then
					return true
				end
				if n:IsA("Tool") and n ~= root then
					return false
				end
				n = n.Parent
			end
			return false
		end
		local bestMuzzle, bestDist = nil, math.huge
		for _, r in roots do
			if r and own[r] then
				for _, d in r:GetDescendants() do
					if d.Name == "Muzzle" and d:IsA("Attachment") and d.Parent and belongs(d) then
						local dist = (d.WorldPosition - brass.Position).Magnitude
						if dist < bestDist then
							bestDist = dist
							bestMuzzle = d
						end
					end
				end
			end
		end
		P.muzzle = bestMuzzle
		P.scanAt = os.clock()
		local exclList = { P.folder }
		for _, v in P.excl do
			table.insert(exclList, v)
		end
		for _, v in P.chars do
			table.insert(exclList, v)
		end
		P.exclList = exclList
	end

	function T.predPoll()
		local P = T.pred
		local on, cnt = false, 0
		for _, d in P.emitters do
			if d.Parent and d.Enabled then
				on = true
				cnt = cnt + 1
			end
		end
		local moving = false
		for _, d in P.bones do
			if d.Parent then
				local last = P.bonePrev[d]
				local cf = d.CFrame
				if last and last ~= cf and d:GetAttribute("CFrameOrig") ~= nil then
					moving = true
				end
				P.bonePrev[d] = cf
			end
		end
		return on, cnt, #P.emitters, moving
	end

	function T.predMuzzle(dir)
		local P = T.pred
		if P.muzzle and P.muzzle.Parent then
			return P.muzzle.WorldPosition
		end
		local cam = workspace.CurrentCamera
		if not cam then
			return nil
		end
		local camPos = cam.CFrame.Position
		local best, bestDot = nil, -math.huge
		for _, part in P.parts do
			if part.Parent then
				local cf = part.CFrame
				local hx, hy, hz = part.Size.X * 0.5, part.Size.Y * 0.5, part.Size.Z * 0.5
				for sx = -1, 1, 2 do
					for sy = -1, 1, 2 do
						for sz = -1, 1, 2 do
							local pt = cf * Vector3.new(sx * hx, sy * hy, sz * hz)
							local dot = (pt - camPos):Dot(dir)
							if dot > bestDot then
								bestDot = dot
								best = pt
							end
						end
					end
				end
			end
		end
		return best
	end

	function T.predSeg(index, color)
		local P = T.pred
		local part = P.segs[index]
		if not part then
			part = Instance.new("Part")
			part.Material = Enum.Material.Neon
			part.Color = color or T.P_SEG_COLOR
			part.Anchored = true
			part.CanCollide = false
			part.CanQuery = false
			part.CanTouch = false
			part.CastShadow = false
			part.Size = Vector3.new(0.12, 0.12, 0.12)
			part.Parent = P.folder
			P.segs[index] = part
		end
		part.Color = color or T.P_SEG_COLOR
		part.Transparency = 0
		return part
	end

	function T.predHide()
		local P = T.pred
		for _, p in P.segs do
			if p then
				p.Transparency = 1
			end
		end
		if P.marker then
			P.marker:Destroy()
			P.marker = nil
		end
		if P.crossH then
			P.crossH:Destroy()
			P.crossH = nil
		end
		if P.crossV then
			P.crossV:Destroy()
			P.crossV = nil
		end
	end

	function T.predClear()
		local P = T.pred
		for _, p in P.segs do
			if p then
				p:Destroy()
			end
		end
		P.segs = {}
		if P.marker then
			P.marker:Destroy()
			P.marker = nil
		end
		if P.crossH then
			P.crossH:Destroy()
			P.crossH = nil
		end
		if P.crossV then
			P.crossV:Destroy()
			P.crossV = nil
		end
	end

	function T.predReset()
		local P = T.pred
		P.lit, P.seen, P.hit, P.eventUntil = false, false, 0, 0
		P.bonePrev = {}
		P.emitters, P.bones, P.parts = {}, {}, {}
		P.excl, P.chars, P.exclList = {}, {}, nil
		P.root, P.brass, P.refModel, P.muzzle = nil, nil, nil, nil
		P.held = false
		P.resolveAt = 0
		P.scanAt = 0
		T.predHide()
		T.predClear()
	end

	function T.predSetLit(v)
		local P = T.pred
		if v then
			P.lit = true
			P.eventUntil = os.clock() + 6
		else
			P.lit = false
			P.seen = false
			P.hit = 0
			T.predHide()
		end
	end

	function T.predSkip()
		local P = T.pred
		local skip = {}
		for _, v in P.exclList or {} do
			table.insert(skip, v)
		end
		return skip
	end

	function T.predCast(origin, dir, skip)
		local P = T.pred
		for _ = 1, 5 do
			local res = workspace:Raycast(origin, dir, P.ray)
			if not res then
				return nil
			end
			local hit = res.Instance
			if hit.CanCollide and hit.Transparency < 0.98 then
				return res
			end
			table.insert(skip, hit)
			P.ray.FilterDescendantsInstances = skip
		end
		return nil
	end

	function T.predDraw(root, origin, velocity, speed, color, markColor)
		local P = T.pred
		local skip = T.predSkip()
		P.ray.FilterDescendantsInstances = skip

		local gravity = Vector3.new(0, -workspace.Gravity, 0)
		local dt = 0.035
		local pos, vel = origin, velocity
		local points = { pos }
		local bounce = 0
		for _ = 1, 90 do
			local nextPos = pos + vel * dt + 0.5 * gravity * (dt * dt)
			vel = vel + gravity * dt
			local res = T.predCast(pos, nextPos - pos, skip)
			if res then
				table.insert(points, res.Position)
				if bounce >= T.P_MAXBOUNCE then
					break
				end
				local dot = vel:Dot(res.Normal)
				if dot >= 0 then
					break
				end
				vel = (vel - 2 * dot * res.Normal) * T.P_BOUNCE
				pos = res.Position + res.Normal * 0.08
				bounce = bounce + 1
				if vel.Magnitude < 10 then
					break
				end
			else
				pos = nextPos
				table.insert(points, pos)
			end
		end

		P.ray.FilterDescendantsInstances = P.exclList or {}
		T.predShow(points, color, markColor)
	end

	function T.predShow(points, color, markColor)
		local P = T.pred
		local used = 0
		for i = 1, #points - 1 do
			local p1, p2 = points[i], points[i + 1]
			local dist = (p2 - p1).Magnitude
			if dist > 0.08 then
				used = used + 1
				local part = T.predSeg(used, color)
				part.Size = Vector3.new(0.12, 0.12, dist)
				part.CFrame = CFrame.lookAt((p1 + p2) * 0.5, p2)
			end
		end
		for i = used + 1, #P.segs do
			P.segs[i].Transparency = 1
		end
		if not P.marker then
			P.marker = Instance.new("Part")
			P.marker.Shape = Enum.PartType.Ball
			P.marker.Material = Enum.Material.Neon
			P.marker.Color = T.P_MARK_COLOR
			P.marker.Anchored = true
			P.marker.CanCollide = false
			P.marker.CanQuery = false
			P.marker.CanTouch = false
			P.marker.CastShadow = false
			P.marker.Size = Vector3.new(0.7, 0.7, 0.7)
			P.marker.Parent = P.folder
		end
		local last = points[#points]
		P.marker.Color = markColor or T.P_MARK_COLOR
		P.marker.Transparency = 0
		P.marker.Position = last
		if not P.crossH then
			P.crossH = Instance.new("Part")
			P.crossH.Material = Enum.Material.Neon
			P.crossH.Anchored = true
			P.crossH.CanCollide = false
			P.crossH.CanQuery = false
			P.crossH.CanTouch = false
			P.crossH.CastShadow = false
			P.crossH.Parent = P.folder
			P.crossV = Instance.new("Part")
			P.crossV.Material = Enum.Material.Neon
			P.crossV.Anchored = true
			P.crossV.CanCollide = false
			P.crossV.CanQuery = false
			P.crossV.CanTouch = false
			P.crossV.CastShadow = false
			P.crossV.Parent = P.folder
		end
		local cam = workspace.CurrentCamera
		local base = cam and CFrame.lookAt(last, last + cam.CFrame.LookVector) or CFrame.new(last)
		P.crossH.Color = markColor or T.P_MARK_COLOR
		P.crossV.Color = markColor or T.P_MARK_COLOR
		P.crossH.Transparency = 0
		P.crossV.Transparency = 0
		P.crossH.Size = Vector3.new(1.15, 0.06, 0.06)
		P.crossV.Size = Vector3.new(1.15, 0.06, 0.06)
		P.crossH.CFrame = base
		P.crossV.CFrame = base * CFrame.Angles(0, 0, math.rad(90))
	end

	function T.predBindChar(char)
		local P = T.pred
		T.predReset()
		if P.charConn then
			P.charConn:Disconnect()
			P.charConn = nil
		end
	end

	function T.predRender()
		local P = T.pred
		local root, brass, held = T.predResolve()
		if not brass or not held then
			P.lit, P.hit = false, 0
			T.predHide()
			return
		end
		local now = os.clock()
		local stale = #P.parts == 0 or (#P.emitters == 0 and #P.bones == 0)
		if not stale and P.parts[1] and not P.parts[1].Parent then
			stale = true
		end
		if stale and now >= P.scanAt + 0.4 then
			T.predScan(root, brass, T.LocalPlayer.Character, P.refModel)
		end
		if now - P.lastPoll > T.P_POLL then
			P.lastPoll = now
			local on, cnt, total, moving = T.predPoll()
			if on or moving then
				P.hit = P.hit + 1
			else
				P.hit = 0
			end
			if P.hit >= 3 then
				P.seen = true
				P.lit = true
			elseif P.seen then
				P.lit, P.seen = false, false
			elseif now > P.eventUntil then
				P.lit = false
			end
			if P.lit and not T.predAmmo(root) then
				P.lit = false
			end
		end
		if not P.lit then
			T.predHide()
			return
		end
		if now - P.lastDraw < T.P_REDRAW then
			return
		end
		P.lastDraw = now
		local cam = workspace.CurrentCamera
		if not cam then
			return
		end
		local sp = T.predSpeed(root)
		local mode = T.predAimMode or (Options.MortarAimMode and Options.MortarAimMode.Value) or "\u{624B}\u{673A}"
		local look = cam.CFrame.LookVector
		local dest
		P.ray.FilterDescendantsInstances = P.exclList or {}
		local function castTo(origin, dir, minDist)
			local skip = T.predSkip()
			P.ray.FilterDescendantsInstances = skip
			local hit = T.predCast(origin, dir * 5000, skip)
			P.ray.FilterDescendantsInstances = P.exclList or {}
			if hit and (not minDist or (hit.Position - origin).Magnitude > minDist) then
				return hit.Position
			end
			return origin + dir * 999
		end
		if mode == "PC" then
			local m = T.predMouse
			if not m then
				m = T.LocalPlayer:GetMouse()
				T.predMouse = m
			end
			local ray = m and m.UnitRay
			if ray then
				look = ray.Direction
				dest = castTo(ray.Origin, ray.Direction, 5)
			end
		else
			local vp = cam.ViewportSize
			local ray = cam:ViewportPointToRay(vp.X * 0.5, vp.Y * 0.5)
			if ray then
				look = ray.Direction
				dest = castTo(ray.Origin, ray.Direction)
			end
		end
		local startPoint = T.predMuzzle(look) or brass.Position
		if dest then
			local d = dest - startPoint
			if d.Magnitude > 1 then
				look = d.Unit
			end
		end
		T.predDraw(root, startPoint, look * sp, sp)
	end

	function T.predStart()
		local P = T.pred
		if P.running then
			return
		end
		P.running = true
		P.folder = Instance.new("Folder")
		P.folder.Name = "MortarTrajectory"
		P.folder.Parent = workspace
		T.predReset()
		local char = T.LocalPlayer.Character
		if char then
			T.predBindChar(char)
		end
		T.predCharAdded = L.track(T.LocalPlayer.CharacterAdded:Connect(function(c)
			if P.running then
				T.predBindChar(c)
			end
		end))
		T.predInstallHook()
	end

	function T.setAimMode(v)
		T.predAimMode = v
	end

	function T.predStop()
		local P = T.pred
		if not P.running then
			return
		end
		P.running = false
		if P.charConn then
			P.charConn:Disconnect()
			P.charConn = nil
		end
		if T.predCharAdded then
			T.predCharAdded:Disconnect()
			T.predCharAdded = nil
		end
		T.predClear()
		P.lit, P.seen, P.hit = false, false, 0
		if P.folder then
			P.folder:Destroy()
			P.folder = nil
		end
		P.segs = {}
	end

	function T.predInstallHook()
		if T.predHooked then
			return
		end
		T.predHooked = true
		L.installNamecallHook("PredThrow", function(self, previous, ...)
			if (getnamecallmethod and getnamecallmethod()) == "FireServer" and T.pred.running then
				local a1 = ...
				if type(a1) == "string" then
					if a1 == "PrepareThrow" then
						T.predSetLit(true)
					elseif a1 == "Throw" then
						T.predSetLit(false)
					end
				end
			end
			return previous(self, ...)
		end)
	end

	L.grenadeTrajectory = { start = T.start, stop = T.stop, setAimMode = T.setAimMode,
		isLit = function() return T.pred.lit end }
end
local AutoRightGroup = Tabs.Auto:AddGroupbox({ Side = "Left", Name = "\u{5176}\u{4ED6}\u{529F}\u{80FD}", IconName = "settings",
	Description = "\u{663E}\u{793A}\u{63D0}\u{793A}"
})
do
	local MinorLeftGroup = Tabs.Minor:AddGroupbox({ Side = "Left", Name = "\u{9632}\u{62A4}\u{529F}\u{80FD}", IconName = "shield",
		Description = "\u{9632}\u{5760}\u{81EA}\u{6551}"
	})
	MinorLeftGroup:AddCheckbox("FallProtectionToggle", { Text = "\u{9632}\u{9AA8}\u{6298}", Default = false,
		["Callback"] = function(v)
			if v then
				L.startFallProtection()
			else
				L.stopFallProtection()
			end
		end
	})
	MinorLeftGroup:AddCheckbox("AntiVelocityToggle", { Text = "\u{9AA8}\u{6298}\u{53EF}\u{79FB}\u{52A8}", Default = false,
		["Callback"] = function(v)
			if v then
				L.antiVelocityEnable()
			else
				L.antiVelocityDisable()
			end
		end
	})
	MinorLeftGroup:AddCheckbox("AntiGrabToggle", { Text = "\u{9632}\u{6293}\u{53D6}", Default = false,
		["Callback"] = function(v)
			if v then
				L.AntiGrab.start()
			else
				L.AntiGrab.stop()
			end
		end
	})
	MinorLeftGroup:AddCheckbox("DamageDisplayToggle", { Text = "\u{663E}\u{793A}\u{53D7}\u{4F24}\u{4F24}\u{5BB3}", Default = false,
		["Callback"] = function(v)
			if v then
				L.damageDisplay.start()
			else
				L.damageDisplay.stop()
			end
		end
	})
	MinorLeftGroup:AddCheckbox("RescueTeammateToggle", { Text = "\u{4F20}\u{9001}\u{6551}\u{63F4}\u{961F}\u{53CB}", Default = false,
		["Callback"] = function(v)
			if v then
				L.rescueTeammate.start()
			else
				L.rescueTeammate.stop()
			end
		end
	})
	MinorLeftGroup:AddCheckbox("PushBarrelProtectToggle", { Text = "\u{81EA}\u{7206}\u{62C9}\u{626F}\u{FF08}\u{9632}\u{62A4}\u{FF09}", Default = false,
		["Callback"] = function(v)
			if v then
				L.pushBarrelProtect.start()
			else
				L.pushBarrelProtect.stop()
			end
		end
	})
	FeatureSlider(MinorLeftGroup, "PushBarrelProtectToggle", "PushBarrelProtectSize", { Text = "\u{62C9}\u{626F}\u{8303}\u{56F4}", Default = 10, Min = 1, Max = 15, Suffix = " \u{683C}",
		["Callback"] = function(v)
			L.pushBarrelProtect.size = v
		end
	})
end
function L.stripFromChars(pred)
	local count = 0
	for _, plr in Players:GetPlayers() do
		if plr.Character then
			for _, obj in plr.Character:GetChildren() do
				if pred(obj) then
					obj:Destroy()
					count = count + 1
				end
			end
		end
	end
	return count
end
function L.removeAllHats()
	L.stripFromChars(function(obj)
		return obj:IsA("Accessory")
	end)
end
function L.removeAllShirts()
	L.stripFromChars(function(obj)
		return obj:IsA("Shirt") or obj:IsA("ShirtGraphic")
	end)
end
function L.removeAllPants()
	L.stripFromChars(function(obj)
		return obj:IsA("Pants")
	end)
end
function L.removeCarriages()
	local targetNames = { Carriage = true, RearCarriage = true, WagonPlatform = true, FL_Wheel = true, Horse = true, Behind = true }
	for obj in L.getInstanceSet() do
		if targetNames[obj.Name] then
			pcall(function()
				obj:Destroy()
			end)
		end
	end
end
AutoRightGroup:AddCheckbox("BulletDisplay", { Text = "\u{663E}\u{793A}\u{5B50}\u{5F39}\u{6570}\u{91CF}", Default = false,
	["Callback"] = function(v)
		if v then
			L.bulletDisplay.start()
		else
			L.bulletDisplay.stop()
		end
	end
})
AutoRightGroup:AddCheckbox("TracerToggle", { Text = "\u{663E}\u{793A}\u{5B50}\u{5F39}\u{8F68}\u{8FF9}", Default = false,
	["Callback"] = function(v)
		L.Tracer.toggle(v)
	end
})
AutoRightGroup:AddCheckbox("KillSound", { Text = "\u{51FB}\u{6740}\u{97F3}\u{6548}", Default = false,
	["Callback"] = function(v)
		if v then
			L.killSound.start()
		else
			L.killSound.stop()
		end
	end
})
FeatureSlider(AutoRightGroup, "KillSound", "KillSoundVol", { Text = "\u{97F3}\u{6548}\u{97F3}\u{91CF}", Default = 7, Min = 1, Max = 10,
	["Callback"] = function(v)
		L.killSound.volume = v
	end
})
AutoRightGroup:AddDivider()
AutoRightGroup:AddCheckbox("PingDisplay", { Text = "\u{663E}\u{793A}\u{7F51}\u{7EDC}\u{5EF6}\u{8FDF}", Default = false,
	["Callback"] = function(v)
		if v then
			L.pingDisplay.start()
		else
			L.pingDisplay.stop()
		end
	end
})
L.noFogEnabled = false
L.noFogOriginal = {}
L.noFogOriginalsSaved = false
L.noFogAtmosphereBackup = {}
L.noFogConns = {}
L.noFogDebounce = false
function L.saveNoFogOriginal()
	if L.noFogOriginalsSaved then
		return
	end
	pcall(function()
		L.noFogOriginal = { FogEnd = Lighting.FogEnd, FogStart = Lighting.FogStart }
		L.noFogOriginalsSaved = true
	end)
end
L.saveNoFogOriginal()
function L.applyNoFog()
	pcall(function()
		L.applyWorldState("nofog", true)
		L.noFogAtmosphereBackup = {}
		for _, v in Lighting:GetDescendants() do
			if v:IsA("Atmosphere") then
				table.insert(L.noFogAtmosphereBackup, { Instance = v, Parent = v.Parent })
				v.Parent = nil
			end
		end
	end)
end
function L.restoreNoFog()
	pcall(function()
		L.restoreWorldValue(Lighting, "FogEnd")
		L.restoreWorldValue(Lighting, "FogStart")
		for _, backup in L.noFogAtmosphereBackup do
			if backup.Instance and backup.Parent then
				backup.Instance.Parent = backup.Parent
			end
		end
		L.noFogAtmosphereBackup = {}
	end)
end
L._worldState = {}
local function worldKey(target, prop)
	return tostring(target) .. "." .. prop
end
function L.setWorldValue(target, prop, value)
	local key = worldKey(target, prop)
	if L._worldState[key] == nil then
		local ok, original = pcall(function() return target[prop] end)
		if ok then
			L._worldState[key] = { target = target, prop = prop, value = original }
		end
	end
	return pcall(function() target[prop] = value end)
end
function L.restoreWorldValue(target, prop)
	local key = worldKey(target, prop)
	local entry = L._worldState[key]
	if entry then
		L._worldState[key] = nil
		pcall(function() entry.target[entry.prop] = entry.value end)
	end
end
function L.setWorldHidden(target, prop, value)
	if type(gethiddenproperty) ~= "function" or type(sethiddenproperty) ~= "function" then
		return false
	end
	local key = worldKey(target, prop) .. ":hidden"
	if L._worldState[key] == nil then
		local ok, original = pcall(gethiddenproperty, target, prop)
		if ok then
			L._worldState[key] = { target = target, prop = prop, value = original, hidden = true }
		end
	end
	return pcall(sethiddenproperty, target, prop, value)
end
function L.restoreWorldHidden(target, prop)
	if type(sethiddenproperty) ~= "function" then
		return false
	end
	local key = worldKey(target, prop) .. ":hidden"
	local entry = L._worldState[key]
	if entry then
		L._worldState[key] = nil
		return pcall(sethiddenproperty, entry.target, entry.prop, entry.value)
	end
	return false
end



function L.restoreAllWorldState()
	local hasHidden = type(sethiddenproperty) == "function"
	for key, entry in L._worldState do
		L._worldState[key] = nil
		if entry and entry.target and entry.prop then
			if entry.hidden then
				if hasHidden then
					pcall(sethiddenproperty, entry.target, entry.prop, entry.value)
				end
			else
				pcall(function()
					entry.target[entry.prop] = entry.value
				end)
			end
		end
	end
end
function L.applyWorldState(key, value)
	if key == "bright" then
		if value then
			L.setWorldValue(Lighting, "ClockTime", 14)
			L.setWorldValue(Lighting, "Ambient", c3rgb(255, 255, 255))
			L.setWorldValue(Lighting, "OutdoorAmbient", c3rgb(255, 255, 255))
			L.setWorldValue(Lighting, "GlobalShadows", false)
		else
			L.restoreWorldValue(Lighting, "ClockTime")
			L.restoreWorldValue(Lighting, "Ambient")
			L.restoreWorldValue(Lighting, "OutdoorAmbient")
			L.restoreWorldValue(Lighting, "GlobalShadows")
		end
	elseif key == "nofog" then
		L.setWorldValue(Lighting, "FogEnd", 100000)
		L.setWorldValue(Lighting, "FogStart", 0)
	elseif key == "lowquality" then
		local terrain = workspace.Terrain
		local terrainProps = { "WaterWaveSize", "WaterWaveSpeed", "WaterReflectance", "WaterTransparency" }
		if not value then
			L.restoreWorldHidden(Lighting, "Technology")
			L.restoreWorldHidden(terrain, "Decoration")
		end
		if value then
			L.setWorldValue(Lighting, "GlobalShadows", false)
			L.setWorldValue(Lighting, "FogEnd", 9000000000)
			L.setWorldValue(Lighting, "Brightness", 0)
			for _, prop in terrainProps do
				L.setWorldValue(terrain, prop, 0)
			end
		else
			L.restoreWorldValue(Lighting, "GlobalShadows")
			L.restoreWorldValue(Lighting, "FogEnd")
			L.restoreWorldValue(Lighting, "Brightness")
			for _, prop in terrainProps do
				L.restoreWorldValue(terrain, prop)
			end
		end
	end
end
table.insert(L._unloadHandlers, function()
	L.applyWorldState("lowquality", false)
end)
do
	local function onNoFogPropertyChanged()
		if not L.noFogEnabled or L.noFogDebounce then
			return
		end
		L.noFogDebounce = true
		task.delay(0.1, function()
			L.noFogDebounce = false
			if L.noFogEnabled then
				pcall(L.applyNoFog)
			end
		end)
	end
	function L.startNoFogMonitor()
		for _, c in L.noFogConns do
			pcall(function()
				c:Disconnect()
			end)
		end
		table.clear(L.noFogConns)
		for _, prop in { "FogEnd", "FogStart" } do
			pcall(function()
				table.insert(L.noFogConns, L.track(Lighting:GetPropertyChangedSignal(prop):Connect(onNoFogPropertyChanged)))
			end)
		end
		pcall(function()
			table.insert(L.noFogConns, L.track(Lighting.DescendantAdded:Connect(function(inst)
				if inst:IsA("Atmosphere") then
					onNoFogPropertyChanged()
				end
			end)))
		end)
	end
end
function L.stopNoFogMonitor()
	for _, c in L.noFogConns do
		pcall(function()
			c:Disconnect()
		end)
	end
	table.clear(L.noFogConns)
	L.noFogDebounce = false
end
AutoRightGroup:AddCheckbox("InfectionRemover", { Text = "\u{79FB}\u{9664}\u{611F}\u{67D3}\u{7EA2}\u{8272}\u{8840}\u{6DB2}", Default = false,
	["Callback"] = function(v)
		if v then
			L.infectionRemover.start()
		else
			L.infectionRemover.stop()
		end
	end
})
AutoRightGroup:AddCheckbox("BombRange", { Text = "\u{81EA}\u{7206}\u{8303}\u{56F4}\u{663E}\u{793A}", Default = false,
	["Callback"] = function(v)
		if v then
			L.bombRange.start()
		else
			L.bombRange.stop()
		end
	end
})
AutoRightGroup:AddCheckbox("NoBarrelHit", { Text = "\u{65E0}\u{6CD5}\u{653B}\u{51FB}\u{81EA}\u{7206}", Default = false,
	["Callback"] = function(v)
		L.noBarrelHit.toggle(v)
	end
})
AutoRightGroup:AddCheckbox("JumpLock", { Text = "\u{79FB}\u{9664}\u{8DF3}\u{8DC3}\u{9650}\u{5236}", Default = false,
	["Callback"] = function(v)
		L.jumpLock.toggle(v)
	end
})
L.rollTiltEnabled = false
L.rollTiltSpeed = 3
L.rollTiltConn = nil
L.rollTiltHrp = nil
L.rollTiltRx = 0
L.rollTiltRz = 0
L.rollTiltLastUpdate = 0
function L.rollTiltStop()
	if L.rollTiltConn then
		L.rollTiltConn:Disconnect()
		L.rollTiltConn = nil
	end
	L.rollTiltEnabled = false
end
function L.rollTiltStart()
	if L.rollTiltEnabled then
		return
	end
	local char = LocalPlayer.Character
	if not char then
		return
	end
	L.rollTiltHrp = char:FindFirstChild("HumanoidRootPart")
	if not L.rollTiltHrp then
		return
	end
	L.rollTiltEnabled = true
	L.rollTiltLastUpdate = 0
	L.rollTiltRx = 0
	L.rollTiltRz = 0
	L.rollTiltConn = L.track(RunService.RenderStepped:Connect(function()
		local lOk = not L.rollTiltEnabled or not L.rollTiltHrp
		if lOk or not L.rollTiltHrp.Parent then
			L.rollTiltStop()
			return
		end
		if tick_() - L.rollTiltLastUpdate > 0.05 then
			L.rollTiltLastUpdate = tick_()
			L.rollTiltRx = (math.random() - 0.5) * L.rollTiltSpeed * 0.15
			L.rollTiltRz = (math.random() - 0.5) * L.rollTiltSpeed * 0.15
		end
		L.rollTiltHrp.CFrame = L.rollTiltHrp.CFrame * CFrame.Angles(L.rollTiltRx, 0, L.rollTiltRz)
	end))
end
L.spin = { enabled = false, speed = 5, connection = nil, animLockThread = nil }
function L.spin.applySpinAnimationLock(char)
	if not char then
		return
	end
	local hum = char:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.AutoRotate = false
	end
	if L.spin.animLockThread then
		task.cancel(L.spin.animLockThread)
		L.spin.animLockThread = nil
	end
	L.spin.animLockThread = task.spawn(function()
		local animate = char:FindFirstChild("Animate")
		local waited = 0
		while not animate and waited < 3 do
			task.wait(0.1)
			waited = waited + 0.1
			animate = char:FindFirstChild("Animate")
		end
		while L.spin.enabled and animate and animate.Parent do
			animate.Disabled = true
			task.wait(0.2)
		end
	end)
end
function L.spin.removeSpinAnimationLock(char)
	if not char then
		return
	end
	local hum = char:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.AutoRotate = true
	end
	if L.spin.animLockThread then
		task.cancel(L.spin.animLockThread)
		L.spin.animLockThread = nil
	end
	local animate = char:FindFirstChild("Animate")
	if animate then
		animate.Disabled = false
	end
end
function L.spin.start()
	if L.spin.connection then
		return
	end
	L.spin.connection = L.track(RunService.RenderStepped:Connect(function(dt)
		if not L.spin.enabled then
			return
		end
		local char = LocalPlayer.Character
		if not char then
			return
		end
		local hrp = char:FindFirstChild("HumanoidRootPart")
		if not hrp then
			return
		end
		local angularSpeedRad = mathRad(L.spin.speed * 350)
		hrp.CFrame = hrp.CFrame * CFrame.Angles(0, angularSpeedRad * dt, 0)
	end))
	L.spin.applySpinAnimationLock(LocalPlayer.Character)
end
function L.spin.stop()
	L.spin.enabled = false
	if L.spin.connection then
		L.spin.connection:Disconnect()
		L.spin.connection = nil
	end
	L.spin.removeSpinAnimationLock(LocalPlayer.Character)
end
L.thirdPerson = { enabled = false, connection = nil }
function L.thirdPerson.apply()
	pcall(function()
		local lp = LocalPlayer
		if LocalPlayer.CameraMode ~= Enum.CameraMode.Classic then
			lp.CameraMode = Enum.CameraMode.Classic
		end
		lp.CameraMinZoomDistance = 0.5
		lp.CameraMaxZoomDistance = 200
	end)
end
function L.thirdPerson.start()
	if L.thirdPerson.connection then
		return
	end
	L.thirdPerson.enabled = true
	L.thirdPerson.apply()
	L.thirdPerson.connection = L.track(RunService.RenderStepped:Connect(function()
		if not L.thirdPerson.enabled then
			return
		end
		L.thirdPerson.apply()
	end))
end
function L.thirdPerson.stop()
	L.thirdPerson.enabled = false
	if L.thirdPerson.connection then
		L.thirdPerson.connection:Disconnect()
		L.thirdPerson.connection = nil
	end
end
L.animFreeze = { enabled = false, currentAnimTrack = nil, originalAnimateDisabled = false, loopThread = nil,
	charAddedConn = nil
}
function L.animFreeze.cleanup()
	if L.animFreeze.loopThread then
		task.cancel(L.animFreeze.loopThread)
		L.animFreeze.loopThread = nil
	end
	if L.animFreeze.currentAnimTrack then
		L.animFreeze.currentAnimTrack:Stop()
		L.animFreeze.currentAnimTrack = nil
	end
	local char = LocalPlayer.Character
	if char and L.animFreeze.originalAnimateDisabled then
		local animate = char:FindFirstChild("Animate")
		if animate then
			animate.Disabled = false
			L.animFreeze.originalAnimateDisabled = false
		end
	end
end
function L.animFreeze.playOnce()
	local char = LocalPlayer.Character
	if not char then
		return
	end
	local humanoid = char:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return
	end
	if not L.animFreeze.originalAnimateDisabled then
		local animate = char:FindFirstChild("Animate")
		if animate and not animate.Disabled then
			animate.Disabled = true
			L.animFreeze.originalAnimateDisabled = true
		end
	end
	local animObj = New("Animation", { 
		AnimationId = humanoid.RigType == Enum.HumanoidRigType.R6 and "rbxassetid://27432686" or "rbxassetid://507776043"
	})
	local animator = humanoid:FindFirstChildOfClass("Animator")
	if not animator then
		animator = Instance.new("Animator")
		animator.Parent = humanoid
	end
	local track = animator:LoadAnimation(animObj)
	track:Play()
	track:AdjustSpeed(0)
	if L.animFreeze.currentAnimTrack then
		L.animFreeze.currentAnimTrack:Stop()
	end
	L.animFreeze.currentAnimTrack = track
end
function L.animFreeze.loop()
	while L.animFreeze.enabled do
		pcall(function()
			L.animFreeze.playOnce()
		end)
		task.wait(0.1)
	end
end
function L.animFreeze.start()
	if L.animFreeze.enabled then
		return
	end
	L.animFreeze.enabled = true
	L.animFreeze.cleanup()
	L.animFreeze.loopThread = task.spawn(L.animFreeze.loop)
end
function L.animFreeze.stop()
	L.animFreeze.enabled = false
	L.animFreeze.cleanup()
end
L.invert = { enabled = false, conn = nil, charConn = nil }
function L.invert.apply()
	if not L.invert.enabled then
		return
	end
	local char = LocalPlayer.Character
	if not char then
		return
	end
	local tmp6 = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso")
	local root = tmp6
	if tmp6 then
		root.CFrame = cfNew(root.Position) * CFrame.Angles(mathRad(180), 0, 0)
	end
end
function L.invert.lockLoop()
	if L.invert.conn then
		return
	end
	L.invert.conn = L.track(RunService.RenderStepped:Connect(function()
		if L.invert.enabled then
			L.invert.apply()
		end
	end))
end
function L.invert.unlockLoop()
	if L.invert.conn then
		L.invert.conn:Disconnect()
		L.invert.conn = nil
	end
end
function L.invert.setEnabled(state)
	L.invert.enabled = state
	if state then
		L.invert.apply()
		L.invert.lockLoop()
	else
		L.invert.unlockLoop()
		local char = LocalPlayer.Character
		if char then
			local tmp7 = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso")
			local root = tmp7
			if tmp7 then
				local pos = root.Position
				local currentCF = root.CFrame
				local yaw = math.atan2(-currentCF.LookVector.X, -currentCF.LookVector.Z)
				root.CFrame = cfNew(pos) * CFrame.Angles(0, yaw, 0)
			end
		end
	end
end
L.bigHead = { enabled = false, headSize = 3, headTrans = 0.5, originalProps = {}, watchedZombies = {},
	connection = nil, descendantDisposer = nil
}
function L.bigHead.applyToZombie(zombie)
	local head = zombie:FindFirstChild("Head")
	if not head then
		return
	end
	if not L.bigHead.originalProps[zombie] then
		L.bigHead.originalProps[zombie] = { Size = head.Size, Transparency = head.Transparency }
	end
	head.Size = v3new(L.bigHead.headSize, L.bigHead.headSize, L.bigHead.headSize)
	head.Transparency = L.bigHead.headTrans
end
function L.bigHead.restoreZombie(zombie)
	local props = L.bigHead.originalProps[zombie]
	if props then
		local head = zombie:FindFirstChild("Head")
		if head then
			head.Size = props.Size
			head.Transparency = props.Transparency
		end
		L.bigHead.originalProps[zombie] = nil
	end
end
function L.bigHead.clearAll()
	for zombie, _ in L.bigHead.originalProps do
		L.bigHead.restoreZombie(zombie)
	end
	L.bigHead.originalProps = {}
end
function L.bigHead.updateAllZombies()
	if not L.bigHead.enabled then
		return
	end
	for zombie in L.bigHead.watchedZombies do
		if zombie.Parent then
			L.bigHead.applyToZombie(zombie)
		else
			L.bigHead.watchedZombies[zombie] = nil
		end
	end
end
function L.bigHead.setupListener()
	if L.bigHead.descendantDisposer then
		L.bigHead.descendantDisposer()
		L.bigHead.descendantDisposer = nil
	end
	table.clear(L.bigHead.watchedZombies)
	L.ZombieWatch.start()
	local function track(desc)
		local cameraFolder = workspace:FindFirstChild("Camera")
		if not cameraFolder or not desc:IsDescendantOf(cameraFolder) then
			return
		end
		if not L.bigHead.watchedZombies[desc] then
			L.bigHead.watchedZombies[desc] = true
			if L.bigHead.enabled then
				L.bigHead.applyToZombie(desc)
			end
		end
	end
	L.ZombieWatch.forEach(track)
	L.bigHead.descendantDisposer = L.ZombieWatch.onAdded(track)
end
function L.bigHead.startLoop()
	if L.bigHead.connection then
		return
	end
	local acc = 0
	local lastPrune = 0
	L.bigHead.connection = L.track(RunService.RenderStepped:Connect(function(dt)
		if L.bigHead.enabled then
			acc = acc + dt
			if acc >= 0.1 then
				acc = 0
				L.bigHead.updateAllZombies()
			end
			local now = tick_()
			if now - lastPrune > 5 then
				lastPrune = now
				for zombie in L.bigHead.originalProps do
					if not zombie.Parent then
						L.bigHead.originalProps[zombie] = nil
					end
				end
			end
		end
	end))
end
function L.bigHead.stopLoop()
	if L.bigHead.connection then
		L.bigHead.connection:Disconnect()
		L.bigHead.connection = nil
	end
end
function L.bigHead.enable()
	if L.bigHead.enabled then
		return
	end
	L.bigHead.enabled = true
	L.bigHead.setupListener()
	L.bigHead.updateAllZombies()
	L.bigHead.startLoop()
end
function L.bigHead.disable()
	L.bigHead.enabled = false
	L.bigHead.clearAll()
	table.clear(L.bigHead.watchedZombies)
	if L.bigHead.descendantDisposer then
		L.bigHead.descendantDisposer()
		L.bigHead.descendantDisposer = nil
	end
	L.bigHead.stopLoop()
end
L.animLoop1205Enabled = false
L.animLoop1205Track = nil
L.animLoop1205Connection = nil
function L.startAnimLoop1205()
	if L.animLoop1205Connection then
		return
	end
	local char = LocalPlayer.Character
	if not char then
		return
	end
	local hum = char:FindFirstChildOfClass("Humanoid")
	if not hum then
		return
	end
	local animator = hum:FindFirstChildOfClass("Animator")
	if not animator then
		animator = Instance.new("Animator")
		animator.Parent = hum
	end
	local animation = New("Animation", { AnimationId = "rbxassetid://120593550434546" })
	L.animLoop1205Track = animator:LoadAnimation(animation)
	L.animLoop1205Track.Priority = Enum.AnimationPriority.Action4
	L.animLoop1205Track.Looped = true
	L.animLoop1205Connection = L.track(RunService.Heartbeat:Connect(function()
		if not L.animLoop1205Enabled then
			return
		end
		local currentChar = LocalPlayer.Character
		if not currentChar or not currentChar:FindFirstChildOfClass("Humanoid") then
			L.stopAnimLoop1205()
			return
		end
		pcall(function()
			if L.animLoop1205Track and not L.animLoop1205Track.IsPlaying then
				L.animLoop1205Track:Play()
			end
		end)
	end))
end
function L.stopAnimLoop1205()
	L.animLoop1205Enabled = false
	if L.animLoop1205Connection then
		L.animLoop1205Connection:Disconnect()
		L.animLoop1205Connection = nil
	end
	if L.animLoop1205Track then
		pcall(function()
			L.animLoop1205Track:Stop()
		end)
		L.animLoop1205Track = nil
	end
end
task.spawn(function()
	L.ControlModule = require(LocalPlayer.PlayerScripts:WaitForChild("PlayerModule")):GetControls()
end)
L.fallProtectionInstances = {}
L.fallProtectionEnabled = false
L.antiVelocity = L.antiVelocity
	or { enabled = false, wasBroken = false, conn = nil, savedAnimateDisabled = nil, savedNormal = nil,
		lastNormalSave = 0, lastFix = 0
	}
do
	local ANTI_VELOCITY_FRACTURE_IDS = { ["rbxassetid://12333490324"] = true, ["12333490324"] = true, ["rbxassetid://12333489072"] = true,
		["12333489072"] = true
	}
	function L.antiVelocity.snapshotTracks(hum)
		local out = {}
		pcall(function()
			for _, t in hum:GetPlayingAnimationTracks() do
				local anim = t.Animation
				local animRef = anim and anim.AnimationId
				local aid = animRef
				if animRef and animRef ~= "" then
					table.insert(out, { id = aid, name = t.Name, priority = t.Priority, speed = t.Speed, looped = t.Looped,
						weight = t.WeightCurrent
					})
				end
			end
		end)
		return out
	end
	function L.antiVelocity.isLimpTrack(t, snapId)
		local ok, res = pcall(function()
			local anim = t.Animation
			local aid = anim and anim.AnimationId or ""
			if ANTI_VELOCITY_FRACTURE_IDS[aid] then
				return true
			end
			local num = tostring(aid):match("%d+")
			if num and ANTI_VELOCITY_FRACTURE_IDS[num] then
				return true
			end
			if snapId and aid == snapId then
				return true
			end
			local n = string.lower(t.Name or "")
			local nValVal = n:find("limp") or n:find("fracture")
			local sc6S1ValVal = nValVal or n:find("broken")
			if sc6S1ValVal or n:find("cripple") then
				return true
			end
			return false
		end)
		return ok and res or false
	end
	function L.antiVelocity.restoreTracks(char, saved)
		if not saved or #saved == 0 then
			return
		end
		pcall(function()
			local hum = char:FindFirstChildOfClass("Humanoid")
			if not hum then
				return
			end
			local animator = hum:FindFirstChildOfClass("Animator")
			if not animator then
				animator = Instance.new("Animator")
				animator.Parent = hum
			end
			local playingIds = {}
			pcall(function()
				for _, t in hum:GetPlayingAnimationTracks() do
					local tVal = t.Animation and t.Animation.AnimationId
					local aid = tVal
					if tVal then
						playingIds[aid] = true
					end
				end
			end)
			for _, s in saved do
				if not playingIds[s.id] then
					local a = New("Animation", { AnimationId = s.id })
					local nt = animator:LoadAnimation(a)
					pcall(function()
						nt.Priority = s.priority
					end)
					pcall(function()
						nt.Looped = s.looped
					end)
					pcall(function()
						nt:Play(0.15, s.weight or 1, s.speed or 1)
					end)
				end
			end
		end)
	end
	function L.antiVelocity.suppressLimp(char)
		pcall(function()
			local hum = char:FindFirstChildOfClass("Humanoid")
			if not hum then
				return
			end
			for _, t in hum:GetPlayingAnimationTracks() do
				if L.antiVelocity.isLimpTrack(t) then
					pcall(function()
						t:Stop(0.15)
					end)
				end
			end
		end)
	end
	function L.antiVelocityEnable()
		if L.antiVelocity.enabled then
			return
		end
		L.antiVelocity.enabled = true
		L.antiVelocity.wasBroken = false
		if L.antiVelocity.conn then
			pcall(function()
				L.antiVelocity.conn:Disconnect()
			end)
			L.antiVelocity.conn = nil
		end
		do
			local char = LocalPlayer.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			if hum then
				pcall(function()
					hum.AutoRotate = true
				end)
			end
		end
		L.antiVelocity.conn = L.track(RunService.Heartbeat:Connect(function()
			if not L.antiVelocity.enabled then
				return
			end
			local char = LocalPlayer.Character
			if not char then
				return
			end
			local hrp = char:FindFirstChild("HumanoidRootPart")
			if not hrp then
				return
			end
			local hum0 = char:FindFirstChildOfClass("Humanoid")
			if hum0 and not hum0.AutoRotate then
				pcall(function()
					hum0.AutoRotate = true
				end)
			end
			local hrpVal = hrp:FindFirstChild("KillVelocity") or hrp:FindFirstChild("LinearVelocity")
			if hrpVal and hrpVal:IsA("LinearVelocity") then


				pcall(function()
					hrpVal.Enabled = false
				end)
			end
			local userStates = char:FindFirstChild("UserStates")
			if userStates then
				local broken = userStates:FindFirstChild("BrokenLegs")
				if broken then
					local currentBroken = broken.Value == true
					local now = tick_()
					if not currentBroken and now - (L.antiVelocity.lastNormalSave or 0) > 2 then
						local humN = char:FindFirstChildOfClass("Humanoid")
						if humN then
							local snap = L.antiVelocity.snapshotTracks(humN)
							local filtered = {}
							for _, s in snap do
								if ANTI_VELOCITY_FRACTURE_IDS[s.id] then
									continue
								end
								local ln = string.lower(s.name or "")
								local lnVal = ln:find("limp") or ln:find("fracture")
								local sc7S1Val = lnVal or ln:find("broken")
								if not (sc7S1Val or ln:find("cripple")) then
									table.insert(filtered, s)
								end
							end
							if #filtered > 0 then
								L.antiVelocity.savedNormal = filtered
								L.antiVelocity.lastNormalSave = now
							end
						end
					end
					if currentBroken and not L.antiVelocity.wasBroken then
						L.antiVelocity.wasBroken = true
						L.antiVelocity.lastFix = 0
						local snapAnimate = char:FindFirstChild("Animate")
						if snapAnimate and L.antiVelocity.savedAnimateDisabled == nil then
							L.antiVelocity.savedAnimateDisabled = snapAnimate.Disabled
						end
						task.spawn(function()
							local hum = char:FindFirstChildOfClass("Humanoid")
							if not hum then
								return
							end
							pcall(function()
								hum.AutoRotate = true
							end)
							local animate = char:FindFirstChild("Animate")
							if animate and animate.Disabled then
								pcall(function()
									animate.Disabled = false
								end)
							end
							pcall(function()
								hum:ChangeState(Enum.HumanoidStateType.Running)
							end)
							task.wait(0.3)
							if not L.antiVelocity.enabled or not char.Parent then
								return
							end
							local us2 = char:FindFirstChild("UserStates")
							local us2brokenLegsPart = us2 and us2:FindFirstChild("BrokenLegs")
							local br2 = us2brokenLegsPart
							if not (us2brokenLegsPart and br2.Value == true) then
								return
							end
							L.antiVelocity.suppressLimp(char)
							L.antiVelocity.restoreTracks(char, L.antiVelocity.savedNormal)
							L.clearBrokenLegsState(char)
						end)
					end
					if currentBroken and L.antiVelocity.wasBroken and now - (L.antiVelocity.lastFix or 0) > 0.3 then
						L.antiVelocity.lastFix = now
						L.antiVelocity.suppressLimp(char)
						L.clearBrokenLegsState(char)
						local humChk = char:FindFirstChildOfClass("Humanoid")
						if humChk and L.antiVelocity.savedNormal and #L.antiVelocity.savedNormal > 0 then
							local normalPlaying = false
							pcall(function()
								for _, t in humChk:GetPlayingAnimationTracks() do
									local tValVal = t.Animation and t.Animation.AnimationId
									local aid = tValVal
									if tValVal and t.IsPlaying then
										for _, s in L.antiVelocity.savedNormal do
											if s.id == aid then
												normalPlaying = true
												break
											end
										end
									end
									if normalPlaying then
										break
									end
								end
							end)
							if not normalPlaying then
								L.antiVelocity.restoreTracks(char, L.antiVelocity.savedNormal)
							end
						end
						if humChk then
							pcall(function()
								local st = humChk:GetState()
								local stVal = st == Enum.HumanoidStateType.Physics
									or st == Enum.HumanoidStateType.FallingDown
								if stVal or st == Enum.HumanoidStateType.Ragdoll then
									humChk:ChangeState(Enum.HumanoidStateType.Running)
								end
								if humChk.PlatformStand or humChk.Sit then
									humChk:ChangeState(Enum.HumanoidStateType.Running)
								end
							end)
						end
					end
					if not currentBroken and L.antiVelocity.wasBroken then
						L.antiVelocity.wasBroken = false
						task.spawn(function()
							local hum = char:FindFirstChildOfClass("Humanoid")
							local animate = char:FindFirstChild("Animate")
							if animate and L.antiVelocity.savedAnimateDisabled ~= nil then
								pcall(function()
									animate.Disabled = L.antiVelocity.savedAnimateDisabled
								end)
								L.antiVelocity.savedAnimateDisabled = nil
							end
							if hum then
								pcall(function()
									hum:ChangeState(Enum.HumanoidStateType.Running)
								end)
							end
						end)
					end
				else
					L.antiVelocity.wasBroken = false
				end
			else
				L.antiVelocity.wasBroken = false
			end
		end))
	end
end
function L.antiVelocityDisable()
	L.antiVelocity.enabled = false
	L.antiVelocity.wasBroken = false
	if L.antiVelocity.conn then
		pcall(function()
			L.antiVelocity.conn:Disconnect()
		end)
		L.antiVelocity.conn = nil
	end
	pcall(function()
		local char = LocalPlayer.Character
		if char then
			local animate = char:FindFirstChild("Animate")
			if animate and L.antiVelocity.savedAnimateDisabled ~= nil then
				animate.Disabled = L.antiVelocity.savedAnimateDisabled
			end
			local hum = char:FindFirstChildOfClass("Humanoid")
			if hum then
				hum:ChangeState(Enum.HumanoidStateType.Running)
			end
		end
	end)
	L.antiVelocity.savedAnimateDisabled = nil
	L.antiVelocity.savedNormal = nil
end
do
	local CLIMB_INTERVAL = 0.02
	local FALL_DISTANCE = 2
	local accumulator = 0
	local fallStartY = nil
	local lastY = nil
	local heartbeatConn
	local function onHeartbeat(dt)
		if not L.fallProtectionEnabled then
			return
		end
		local char = LocalPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if not hum or not root or hum.Health <= 0 then
			accumulator = 0
			fallStartY = nil
			lastY = nil
			return
		end
		local state = hum:GetState()
		if state == Enum.HumanoidStateType.Freefall then
			local velocity = root.AssemblyLinearVelocity
			if velocity.Y < -15 then
				pcall(function()
					root.AssemblyLinearVelocity = v3new(velocity.X, -12, velocity.Z)
				end)
			end
		end
		local fallUserStates = char:FindFirstChild("UserStates")
		local fallBroken = fallUserStates and fallUserStates:FindFirstChild("BrokenLegs")
		if fallBroken and fallBroken.Value then
			L.clearBrokenLegsState(char)
		end
		if state == Enum.HumanoidStateType.FallingDown or state == Enum.HumanoidStateType.Ragdoll
			or state == Enum.HumanoidStateType.GettingUp or state == Enum.HumanoidStateType.Physics then
			accumulator = 0
			fallStartY = nil
			lastY = root.Position.Y
			return
		end
		local y = root.Position.Y
		if lastY ~= nil and y >= lastY - 0.05 then
			fallStartY = nil
		elseif not fallStartY then
			fallStartY = y
		end
		lastY = y
		if fallStartY and fallStartY - y >= FALL_DISTANCE then
			accumulator = accumulator + dt
			if accumulator >= CLIMB_INTERVAL then
				accumulator = 0
				pcall(function()
					hum:ChangeState(Enum.HumanoidStateType.Climbing)
				end)
			end
		else
			accumulator = 0
		end
	end
	function L.startFallProtection()
		if L.fallProtectionEnabled then
			return
		end
		L.fallProtectionEnabled = true
		if not heartbeatConn then
			heartbeatConn = L.track(RunService.Heartbeat:Connect(onHeartbeat))
		end
	end
	function L.stopFallProtection()
		L.fallProtectionEnabled = false
		accumulator = 0
		fallStartY = nil
		if heartbeatConn then
			heartbeatConn:Disconnect()
			heartbeatConn = nil
		end
	end
end
L.AntiGrab = { enabled = false, connection = nil, charConn = nil, humanoid = nil }
local ANTI_GRAB_MOVE = v3new(0, 100000, 0)
local function antiGrabBindHumanoid(char)
	L.AntiGrab.humanoid = nil
	if not char then
		return
	end
	task.spawn(function()
		L.AntiGrab.humanoid = char:WaitForChild("Humanoid", 10)
	end)
end
function L.AntiGrab.start()
	if L.AntiGrab.connection then
		return
	end
	L.AntiGrab.enabled = true
	antiGrabBindHumanoid(LocalPlayer.Character)
	L.AntiGrab.charConn = L.track(LocalPlayer.CharacterAdded:Connect(antiGrabBindHumanoid))


	L.AntiGrab.connection = L.track(RunService.PreSimulation:Connect(function()
		if not L.AntiGrab.enabled then
			return
		end
		local char = LocalPlayer.Character
		local userStates = char and char:FindFirstChild("UserStates")
		if not userStates then
			local playersFolder = workspace:FindFirstChild("Players")
			local mine = playersFolder and playersFolder:FindFirstChild(LocalPlayer.Name)
			userStates = mine and mine:FindFirstChild("UserStates")
		end
		if userStates then
			for _, name in { "CarryingSupply", "Dump" } do
				local state = userStates:FindFirstChild(name)
				if state and state.Value then
					return
				end
			end
		end
		local hum = L.AntiGrab.humanoid
		if hum and hum.Parent then
			hum:Move(ANTI_GRAB_MOVE)
		end
	end))
end
function L.AntiGrab.stop()
	L.AntiGrab.enabled = false
	if L.AntiGrab.connection then
		L.AntiGrab.connection:Disconnect()
		L.AntiGrab.connection = nil
	end
	if L.AntiGrab.charConn then
		L.AntiGrab.charConn:Disconnect()
		L.AntiGrab.charConn = nil
	end
	L.AntiGrab.humanoid = nil
end
L.damageDisplay = { enabled = false, damageQueue = {}, isPlaying = false, billboard = nil, textLabel = nil,
	fadeTween = nil, fadeOutTween = nil, lastHealth = nil, healthConn = nil, charConn = nil
}
function L.damageDisplay.ensureBillboard()
	if L.damageDisplay.billboard and L.damageDisplay.billboard.Parent then
		return
	end
	local char = LocalPlayer.Character
	if not char then
		return
	end
	local head = char:FindFirstChild("Head")
	if not head then
		return
	end
	L.damageDisplay.billboard = Instance.new("BillboardGui")
	L.damageDisplay.billboard.Size = UDim2.new(0, 100, 0, 50)
	L.damageDisplay.billboard.StudsOffset = v3new(0, 2.5, 0)
	L.damageDisplay.billboard.AlwaysOnTop = true
	L.damageDisplay.billboard.Adornee = head
	L.damageDisplay.billboard.Parent = char
	L.damageDisplay.textLabel = Instance.new("TextLabel")
	L.damageDisplay.textLabel.Size = UDim2.new(1, 0, 1, 0)
	L.damageDisplay.textLabel.BackgroundTransparency = 1
	L.damageDisplay.textLabel.Text = ""
	L.damageDisplay.textLabel.TextSize = 30
	L.damageDisplay.textLabel.Font = Enum.Font.GothamBold
	L.damageDisplay.textLabel.TextStrokeTransparency = 0.2
	L.damageDisplay.textLabel.TextStrokeColor3 = c3rgb(0, 0, 0)
	L.damageDisplay.textLabel.Parent = L.damageDisplay.billboard
	L.damageDisplay.billboard.Enabled = false
end
function L.damageDisplay.destroyBillboard()
	if L.damageDisplay.billboard then
		L.damageDisplay.billboard:Destroy()
	end
	L.damageDisplay.billboard = nil
	L.damageDisplay.textLabel = nil
	if L.damageDisplay.fadeTween then
		L.damageDisplay.fadeTween:Cancel()
	end
	L.damageDisplay.fadeTween = nil
end
function L.damageDisplay.showDamage(damage)
	if not L.damageDisplay.enabled then
		return
	end
	L.damageDisplay.ensureBillboard()
	if not L.damageDisplay.billboard then
		return
	end
	local damageVal = damage < 20 and c3rgb(0, 255, 0)
	local sc4ValRef = damageVal
	if not damageVal then
		sc4ValRef = damage < 50 and c3rgb(255, 255, 0) or c3rgb(255, 0, 0)
	end
	L.damageDisplay.textLabel.Text = tostring(mathFloor(damage))
	L.damageDisplay.textLabel.TextColor3 = sc4ValRef
	L.damageDisplay.billboard.Enabled = true
	if L.damageDisplay.fadeTween then
		L.damageDisplay.fadeTween:Cancel()
	end
	if L.damageDisplay.fadeOutTween then
		L.damageDisplay.fadeOutTween:Cancel()
		L.damageDisplay.fadeOutTween = nil
	end
	L.damageDisplay.textLabel.TextTransparency = 1
	L.damageDisplay.fadeTween = TweenService:Create(L.damageDisplay.textLabel, TweenInfo.new(0.15, Enum.EasingStyle.Quad), { TextTransparency = 0 })
	L.damageDisplay.fadeTween:Play()
	task.delay(1, function()
		if L.damageDisplay.textLabel then
			local fadeOut = TweenService:Create(L.damageDisplay.textLabel, TweenInfo.new(0.25, Enum.EasingStyle.Quad), { TextTransparency = 1 })
			L.damageDisplay.fadeOutTween = fadeOut
			fadeOut:Play()
			fadeOut.Completed:Wait()
			if L.damageDisplay.fadeOutTween == fadeOut then
				L.damageDisplay.fadeOutTween = nil
			end
			if L.damageDisplay.billboard then
				L.damageDisplay.billboard.Enabled = false
			end
		end
		L.damageDisplay.isPlaying = false
		if #L.damageDisplay.damageQueue > 0 then
			local nextDamage = table.remove(L.damageDisplay.damageQueue, 1)
			L.damageDisplay.isPlaying = true
			L.damageDisplay.showDamage(nextDamage)
		end
		L.damageDisplay.fadeTween = nil
	end)
end
function L.damageDisplay.queueDamage(dmg)
	if not L.damageDisplay.enabled then
		return
	end
	table.insert(L.damageDisplay.damageQueue, dmg)
	if not L.damageDisplay.isPlaying then
		L.damageDisplay.isPlaying = true
		local nextDamage = table.remove(L.damageDisplay.damageQueue, 1)
		L.damageDisplay.showDamage(nextDamage)
	end
end
function L.damageDisplay.onHealthChanged()
	local char = LocalPlayer.Character
	if not char then
		return
	end
	local hum = char:FindFirstChildOfClass("Humanoid")
	if not hum then
		return
	end
	local cur = hum.Health
	if L.damageDisplay.lastHealth == nil then
		L.damageDisplay.lastHealth = cur
		return
	end
	local dmg = L.damageDisplay.lastHealth - cur
	if dmg > 0 then
		L.damageDisplay.queueDamage(dmg)
	end
	L.damageDisplay.lastHealth = cur
end
function L.damageDisplay.start()
	if L.damageDisplay.healthConn then
		L.damageDisplay.healthConn:Disconnect()
	end
	if L.damageDisplay.charConn then
		L.damageDisplay.charConn()
		L.damageDisplay.charConn = nil
	end
	local char = LocalPlayer.Character
	if char then
		local hum = char:FindFirstChildOfClass("Humanoid")
		if hum then
			L.damageDisplay.lastHealth = hum.Health
			L.damageDisplay.healthConn = L.track(hum:GetPropertyChangedSignal("Health"):Connect(L.damageDisplay.onHealthChanged))
		end
	end
	L.damageDisplay.charConn = L.onCharacterAdded(function(ch)
		task.wait(0.2)
		local hum = ch:FindFirstChildOfClass("Humanoid")
		if hum then
			if L.damageDisplay.healthConn then
				L.damageDisplay.healthConn:Disconnect()
			end
			L.damageDisplay.lastHealth = hum.Health
			L.damageDisplay.healthConn = L.track(hum:GetPropertyChangedSignal("Health"):Connect(L.damageDisplay.onHealthChanged))
		end
		L.damageDisplay.destroyBillboard()
		L.damageDisplay.ensureBillboard()
		L.damageDisplay.damageQueue = {}
		L.damageDisplay.isPlaying = false
	end)
	L.damageDisplay.ensureBillboard()
end
function L.damageDisplay.stop()
	if L.damageDisplay.healthConn then
		L.damageDisplay.healthConn:Disconnect()
	end
	if L.damageDisplay.charConn then
		L.damageDisplay.charConn()
		L.damageDisplay.charConn = nil
	end
	L.damageDisplay.destroyBillboard()
	L.damageDisplay.damageQueue = {}
	L.damageDisplay.isPlaying = false
	L.damageDisplay.lastHealth = nil
	if L.damageDisplay.fadeTween then
		L.damageDisplay.fadeTween:Cancel()
	end
end
L.rescueTeammate = { enabled = false, thread = nil, inf = {}, busy = false }
function L.rescueTeammate.getHRP(char)
	return char and char:FindFirstChild("HumanoidRootPart")
end
function L.rescueTeammate.getPin(player)
	local ok, v = pcall(function()
		local wsPlayers = workspace:FindFirstChild("Players")
		return wsPlayers[player.Name].UserStates.Pin.Value
	end)
	return ok and tostring(v) ~= "None"
end
function L.rescueTeammate.getInf(player)
	local ok, v = pcall(function()
		local wsPlayers = workspace:FindFirstChild("Players")
		return wsPlayers[player.Name].UserStates.Infected.Value
	end)
	return ok and v or 0
end
function L.rescueTeammate.hasZombie(pos, range)
	L.ZombieWatch.start()
	for _, v in L.ZombieWatch.getAll() do
		if v.Name == "m_Zombie" then
			local hrp = v:FindFirstChild("HumanoidRootPart")
			if hrp then
				local rdx, rdy, rdz = hrp.Position.X - pos.X, hrp.Position.Y - pos.Y, hrp.Position.Z - pos.Z
				if rdx * rdx + rdy * rdy + rdz * rdz <= range * range then
					return true
				end
			end
		end
	end
	return false
end
function L.rescueTeammate.loop()
	while L.rescueTeammate.enabled do
		task.wait(0.25)
		if L.rescueTeammate.busy then
			continue
		end
		for name in L.rescueTeammate.inf do
			if not Players:FindFirstChild(name) then
				L.rescueTeammate.inf[name] = nil
			end
		end
		for _, p in Players:GetPlayers() do
			if p == LocalPlayer then
				continue
			end
			if not L.rescueTeammate.enabled then
				break
			end
			if L.rescueTeammate.inf[p.Name] == nil then
				L.rescueTeammate.inf[p.Name] = L.rescueTeammate.getInf(p)
			end
			local need = false
			local _why
			if L.rescueTeammate.getPin(p) then
				need = true
			else
				local cur = L.rescueTeammate.getInf(p)
				if cur > (L.rescueTeammate.inf[p.Name] or cur) and cur > 0 then
					local tc = p.Character
					local tcRef = tc and L.rescueTeammate.getHRP(tc)
					local th = tcRef
					if tcRef and L.rescueTeammate.hasZombie(th.Position, 2) then
						need = true
						_why = "\u{611F}\u{67D3}" .. mathFloor(cur) .. "%"
					end
				end
				L.rescueTeammate.inf[p.Name] = cur
			end
			if not need then
				continue
			end
			L.rescueTeammate.busy = true
			L.rescueTeammate.inf[p.Name] = L.rescueTeammate.getInf(p)
			do
				local mc = LocalPlayer.Character
				local mh = mc and L.rescueTeammate.getHRP(mc)
				if not mh then
					L.rescueTeammate.busy = false
					continue
				end
				local ori = mh.Position
				local tc = p.Character
				local th = tc and L.rescueTeammate.getHRP(tc)
				if not th then
					L.rescueTeammate.busy = false
					continue
				end
				pcall(function()
					mh.CFrame = cfNew(th.Position + v3new(0, 0.5, 0))
				end)
				local st = tick_()
				while L.rescueTeammate.enabled and tick_() - st < 6 do
					task.wait(0.2)
					if tick_() - st >= 0.8 and not L.rescueTeammate.getPin(p) then
						local tc2 = p.Character
						local tc2Ref = tc2 and L.rescueTeammate.getHRP(tc2)
						local th2 = tc2Ref
						if tc2Ref and not L.rescueTeammate.hasZombie(th2.Position, 2) then
							break
						end
					end
				end
				task.wait(0.15)
				local mc2 = LocalPlayer.Character
				local mh2 = mc2 and L.rescueTeammate.getHRP(mc2)
				if mh2 then
					pcall(function()
						mh2.CFrame = cfNew(ori + v3new(0, 1, 0))
					end)
				end
			end
			L.rescueTeammate.busy = false
			task.wait(0.5)
		end
	end
end
function L.rescueTeammate.start()
	if L.rescueTeammate.thread then
		return
	end
	L.rescueTeammate.enabled = true
	L.rescueTeammate.inf = {}
	L.rescueTeammate.busy = false
	L.rescueTeammate.thread = task.spawn(L.rescueTeammate.loop)
	Library:Notify(TranslateText("\u{1F198} \u{4F20}\u{9001}\u{6551}\u{63F4}\u{5DF2}\u{5F00}\u{542F}"), 2)
end
function L.rescueTeammate.stop()
	L.rescueTeammate.enabled = false
	if L.rescueTeammate.thread then
		task.cancel(L.rescueTeammate.thread)
		L.rescueTeammate.thread = nil
	end
	L.rescueTeammate.inf = {}
	L.rescueTeammate.busy = false
	Library:Notify(TranslateText("\u{1F198} \u{4F20}\u{9001}\u{6551}\u{63F4}\u{5DF2}\u{5173}\u{95ED}"), 2)
end
L.pushBarrelProtect = { enabled = false, size = 10, normalForce = 45, normalUp = 15, slideForce = 85, verticalThreshold = 3,
	thread = nil
}
function L.pushBarrelProtect.getRadii()
	local factor = L.pushBarrelProtect.size / 10
	local h = mathClamp(16 * factor, 5, 25)
	local v = mathClamp(5 * factor, 2, 8)
	return h, v
end
function L.pushBarrelProtect.isBarrel(zombie)
	return zombie:GetAttribute("Type") == "Barrel" or zombie:FindFirstChild("Barrel")
end
function L.pushBarrelProtect.getActiveBarrels()
	local barrels = {}
	local zombiesFolder = workspace:FindFirstChild("Zombies")
	if not zombiesFolder then
		return barrels
	end
	for _, z in zombiesFolder:GetChildren() do
		if z:IsA("Model") and L.pushBarrelProtect.isBarrel(z) then
			local zValLocal = z:FindFirstChild("HumanoidRootPart") or z:FindFirstChild("Torso")
			local tmp14 = zValLocal or z:FindFirstChild("Head")
			local root = tmp14
			if tmp14 then
				table.insert(barrels, root.Position)
			end
		end
	end
	return barrels
end
function L.pushBarrelProtect.isPointInEllipsoid(point, center, hR, vR)
	local dx = point.X - center.X
	local dy = point.Y - center.Y
	local dz = point.Z - center.Z
	return (dx * dx + dz * dz) / (hR * hR) + dy * dy / (vR * vR) < 1
end
function L.pushBarrelProtect.applyPush()
	if not L.pushBarrelProtect.enabled then
		return
	end
	local char = LocalPlayer.Character
	if not char then
		return
	end
	local root = char:FindFirstChild("HumanoidRootPart")
	if not root then
		return
	end
	local playerPos = root.Position
	local hRadius, vRadius = L.pushBarrelProtect.getRadii()
	local centers = L.pushBarrelProtect.getActiveBarrels()
	for _, center in centers do
		if L.pushBarrelProtect.isPointInEllipsoid(playerPos, center, hRadius, vRadius) then
			local delta = playerPos - center
			local absDeltaY = mathAbs(delta.Y)
			if absDeltaY > L.pushBarrelProtect.verticalThreshold then
				local horizontalDir = v3new(delta.X, 0, delta.Z)
				if horizontalDir.Magnitude < 0.001 then
					horizontalDir = v3new(1, 0, 0)
				else
					horizontalDir = horizontalDir.Unit
				end
				local horizontalVel = horizontalDir * L.pushBarrelProtect.slideForce
				root.AssemblyLinearVelocity = v3new(horizontalVel.X, root.AssemblyLinearVelocity.Y, horizontalVel.Z)
			else
				local dir = if delta.Magnitude < 0.001 then v3new(1, 0, 0) else delta.Unit
				root.AssemblyLinearVelocity = dir * L.pushBarrelProtect.normalForce
					+ v3new(0, L.pushBarrelProtect.normalUp, 0)
			end
			break
		end
	end
end
function L.pushBarrelProtect.loop()
	while L.pushBarrelProtect.enabled do
		L.pushBarrelProtect.applyPush()
		task.wait(0.05)
	end
end
function L.pushBarrelProtect.start()
	if L.pushBarrelProtect.thread then
		return
	end
	L.pushBarrelProtect.enabled = true
	L.pushBarrelProtect.thread = task.spawn(L.pushBarrelProtect.loop)
end
function L.pushBarrelProtect.stop()
	L.pushBarrelProtect.enabled = false
	if L.pushBarrelProtect.thread then
		task.cancel(L.pushBarrelProtect.thread)
		L.pushBarrelProtect.thread = nil
	end
end

L.playerESPInstances = {}
L.playerESPModels = {}
L.espPlayerEnabled = false
L.playerEspRange = 300
L.espShowNames = false
L.espShowHealth = false
L.espShowDistance = false
L.espTeamCheckPlayer = false
L.playerESPRefreshThread = nil
L.playerESPCharAddedConn = nil
function L.getPlayerTeam(player)
	if player.Team then
		return player.Team
	end
	local teamAttr = player:GetAttribute("Team")
	if teamAttr then
		return teamAttr
	end
	local char = player.Character
	if char then
		local tmp16 = char:FindFirstChild("TeamTag") or char:FindFirstChild("Team")
		local teamTag = tmp16
		if tmp16 then
			return teamTag.Value
		end
	end
	return nil
end
function L.isSameTeam(player)
	if not L.espTeamCheckPlayer then
		return false
	end
	local myTeam = L.getPlayerTeam(LocalPlayer)
	local theirTeam = L.getPlayerTeam(player)
	if myTeam and theirTeam then
		return myTeam == theirTeam
	end
	return false
end
function L.getColorsForPlayer(player)
	if not L.espTeamCheckPlayer then
		return { highlight = c3rgb(255, 255, 255), dot = c3rgb(160, 160, 160), name = c3rgb(255, 255, 255) }
	end
	if L.isSameTeam(player) then
		return { highlight = c3rgb(100, 150, 255), dot = c3rgb(0, 30, 180), name = c3rgb(100, 150, 255) }
	end
	return { highlight = c3rgb(255, 100, 100), dot = c3rgb(180, 0, 0), name = c3rgb(255, 100, 100) }
end
function L.destroyPlayerComponents(player)
	local inst = L.playerESPInstances[player]
	if inst ~= nil then
		L.destroyESP(inst)
		L.playerESPInstances[player] = nil
	end
	L.playerESPModels[player] = nil
end
function L.buildPlayerESPName(player, char)
	local parts = {}
	if L.espShowNames then
		parts[#parts + 1] = player.Name
	end
	if L.espShowHealth then
		local hum = char:FindFirstChildOfClass("Humanoid")
		local percent = hum and mathFloor(hum.Health / hum.MaxHealth * 100) or 100
		parts[#parts + 1] = percent .. "%"
	end
	if L.infectionEnabled then
		parts[#parts + 1] = strFormat(InterfaceLanguage == "English" and "Infection: %d%%" or "\u{611F}\u{67D3}: %d%%", L.getInfectionForPlayer(player))
	end
	if L.jobEnabled then
		parts[#parts + 1] = TranslateText(L.getPlayerClass(player))
	end
	if #parts == 0 then
		return ""
	end
	return table.concat(parts, " | ")
end
function L.updatePlayerESP(player)
	local inst = L.playerESPInstances[player]
	if not L.espPlayerEnabled then
		if inst ~= nil then
			L.destroyESP(inst)
			L.playerESPInstances[player] = nil
			L.playerESPModels[player] = nil
		end
		return
	end
	local char = player.Character
	if not char or char == LocalPlayer.Character then
		if inst ~= nil then
			L.destroyESP(inst)
			L.playerESPInstances[player] = nil
			L.playerESPModels[player] = nil
		end
		return
	end
	local hrp = char:FindFirstChild("HumanoidRootPart")
	if not hrp then
		return
	end
	local myChar = LocalPlayer.Character
	local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
	if myRoot and (hrp.Position - myRoot.Position).Magnitude > L.playerEspRange then
		if inst ~= nil then
			L.destroyESP(inst)
			L.playerESPInstances[player] = nil
			L.playerESPModels[player] = nil
		end
		return
	end
	if inst ~= nil then
		if inst.Deleted or L.playerESPModels[player] ~= char then
			L.destroyESP(inst)
			L.playerESPInstances[player] = nil
			L.playerESPModels[player] = nil
			inst = nil
		end
	end
	local colors = L.getColorsForPlayer(player)
	local label = L.buildPlayerESPName(player, char)
	if inst == nil then
		inst = L.addESP({ Name = label, Model = char, Color = colors.highlight, MaxDistance = 300, TextSize = 14,
			ESPType = "Highlight", FillColor = colors.highlight, OutlineColor = colors.highlight,
			FillTransparency = 0.5, OutlineTransparency = 0
		})
		if inst == nil then
			return
		end
		L.playerESPInstances[player] = inst
		L.playerESPModels[player] = char
		return
	end
	local settings = inst.CurrentSettings
	settings.Name = label
	settings.Color = colors.highlight
	settings.FillColor = colors.highlight
	settings.OutlineColor = colors.highlight
end
function L.refreshAllPlayers()
	L.syncEspDistance()
	for _, player in Players:GetPlayers() do
		L.updatePlayerESP(player)
	end
end
function L.startPlayerESPRefresh()
	if L.playerESPRefreshThread then
		return
	end
	L.playerESPRefreshThread = task.spawn(function()
		while L.espPlayerEnabled do
			task.wait(0.2)
			for _, player in L.getEspTargets().Players do
				L.updatePlayerESP(player)
			end
		end
		L.playerESPRefreshThread = nil
	end)
end
function L.stopPlayerESPRefresh()
	if L.playerESPRefreshThread then
		task.cancel(L.playerESPRefreshThread)
		L.playerESPRefreshThread = nil
	end
end
do
	local function setupPlayerESPEvents()
		L.playerESPConns = L.playerESPConns or {}
		table.insert(L.playerESPConns, L.track(Players.PlayerAdded:Connect(function(player)
			player.CharacterAdded:Connect(function()
				task.wait(0.2)
				if L.espPlayerEnabled then
					L.updatePlayerESP(player)
				end
			end)
			player.CharacterRemoving:Connect(function()
				L.destroyPlayerComponents(player)
			end)
			if L.espPlayerEnabled then
				L.updatePlayerESP(player)
			end
		end)))
		table.insert(L.playerESPConns, L.track(Players.PlayerRemoving:Connect(function(player)
			L.destroyPlayerComponents(player)
		end)))
		L.onCharacterAdded(function()
			task.wait(0.5)
			if L.espPlayerEnabled then
				L.refreshAllPlayers()
			end
		end)
	end
	setupPlayerESPEvents()
end
L.infectionEnabled = false
L.infectionUpdateConn = nil
L.jobEnabled = false
L.jobUpdateConn = nil
function L.startInfectionUpdating()
	L.refreshAllPlayers()
end
function L.getInfectionForPlayer(player)
	if not player then
		return 0
	end
	local infection = 0
	pcall(function()
		local wsPlayers = workspace:FindFirstChild("Players")
		if wsPlayers then
			local folder = wsPlayers:FindFirstChild(player.Name)
			if folder and folder:FindFirstChild("UserStates") then
				local val = folder.UserStates:FindFirstChild("Infected")
				if val then
					infection = tonumber(val.Value) or 0
					return
				end
			end
		end
		if player:FindFirstChild("UserStates") then
			local val = player.UserStates:FindFirstChild("Infected")
			if val then
				infection = tonumber(val.Value) or 0
			end
		end
	end)
	return infection
end
function L.getPlayerClass(player)
	if not player then
		return "\u{672A}\u{77E5}"
	end
	local char = player.Character
	local class = player:GetAttribute("CurrentClass")
	if (not class or class == "") and char then
		class = char:GetAttribute("CurrentClass")
	end
	local classMap = { Officer = "\u{519B}\u{5B98}", LineInfantry = "\u{7EBF}\u{5217}", Sapper = "\u{5DE5}\u{5175}",
		Surgeon = "\u{533B}\u{751F}", Chaplain = "\u{7267}\u{5E08}", Musician = "\u{4E50}\u{624B}",
		Seaman = "\u{6C34}\u{624B}", Lancer = "\u{67AA}\u{9A91}\u{5175}", Artillerist = "\u{70AE}\u{5175}"
	}
	if class and classMap[class] then
		return classMap[class]
	end
	if char then
		if char:FindFirstChild("MedicalSupplies") or char:FindFirstChild("Meter") then
			return "\u{533B}\u{751F}"
		elseif char:FindFirstChild("Blessing") then
			return "\u{7267}\u{5E08}"
		end
		local tmp17 = char:FindFirstChild("Hammer") or char:FindFirstChild("Pickaxe")
		if tmp17 or char:FindFirstChild("Axe") then
			return "\u{5DE5}\u{5175}"
		elseif char:FindFirstChild("Sabre") then
			return "\u{519B}\u{5B98}"
		end
		if char:FindFirstChild("Musket") or char:FindFirstChild("Carbine") then
			return "\u{7EBF}\u{5217}"
		end
		if char:FindFirstChild("Fife") or char:FindFirstChild("Drum") then
			return "\u{4E50}\u{624B}"
		end
	end
	return "\u{8FD9}\u{4E2A}\u{662F}gay"
end
function L.startJobUpdating()
	L.jobEnabled = true
	L.refreshAllPlayers()
end
function L.stopJobUpdating()
	L.jobEnabled = false
	L.refreshAllPlayers()
end
function L.stopInfectionUpdating()
	L.refreshAllPlayers()
end
L.boomDraw = L.boomDraw or {}
L.boomDraw.enabled = false
L.boomDraw.markers = {}
L.boomDraw.zombieConns = {}
L.boomDraw.connection = nil
L.boomDraw.zombieAddedDisposer = nil
function L.boomDraw.unwatchZombie(zombie)
	local conns = L.boomDraw.zombieConns[zombie]
	if conns then
		for _, c in conns do
			pcall(function()
				c:Disconnect()
			end)
		end
		L.boomDraw.zombieConns[zombie] = nil
	end
end
function L.boomDraw.addMarker(zombie)
	if L.boomDraw.markers[zombie] then
		return
	end
	if not zombie:IsA("Model") then
		return
	end
	local esp = L.addESP({ Name = "3.50", Model = zombie, Color = c3rgb(255, 200, 0), MaxDistance = 1000, TextSize = 20,
		ESPType = "Text"
	})
	if esp == nil then
		return
	end
	L.boomDraw.markers[zombie] = { esp = esp, start = tick_() }
end
function L.boomDraw.removeMarker(zombie)
	local m = L.boomDraw.markers[zombie]
	if m then
		L.destroyESP(m.esp)
		L.boomDraw.markers[zombie] = nil
	end
	L.boomDraw.unwatchZombie(zombie)
end
function L.boomDraw.clearAllMarkers()
	for zombie, m in L.boomDraw.markers do
		L.destroyESP(m.esp)
		L.boomDraw.markers[zombie] = nil
	end
	L.boomDraw.markers = {}
	for zombie in L.boomDraw.zombieConns do
		L.boomDraw.unwatchZombie(zombie)
	end
end
function L.boomDraw.watchZombie(zombie)
	if not zombie:IsA("Model") then
		return
	end
	if L.boomDraw.zombieConns[zombie] then
		return
	end
	local state = zombie:FindFirstChild("State")
	if not state then
		local waited = 0
		while not state and waited < 5 do
			task.wait(0.25)
			waited = waited + 0.25
			state = zombie:FindFirstChild("State")
		end
		if not state then
			return
		end
	end
	if not L.boomDraw.enabled or L.boomDraw.zombieConns[zombie] then
		return
	end
	local conns = {}
	conns[#conns + 1] = L.track(state.ChildAdded:Connect(function(c)
		if c.Name == "Lit" and c:IsA("BoolValue") and L.boomDraw.enabled then
			L.boomDraw.addMarker(zombie)
		end
	end))
	conns[#conns + 1] = L.track(state.ChildRemoved:Connect(function(c)
		if c.Name == "Lit" then
			L.boomDraw.removeMarker(zombie)
		end
	end))
	L.boomDraw.zombieConns[zombie] = conns
	local lit = state:FindFirstChild("Lit")
	if lit and L.boomDraw.enabled then
		L.boomDraw.addMarker(zombie)
	end
end
function L.boomDraw.setupWatchers()
	L.ZombieWatch.start()
	local zf = workspace:FindFirstChild("Zombies")
	local function tryWatch(z)
		if zf and z.Parent ~= zf then
			return
		end
		task.spawn(L.boomDraw.watchZombie, z)
	end
	L.ZombieWatch.forEach(tryWatch)
	if not L.boomDraw.zombieAddedDisposer then
		L.boomDraw.zombieAddedDisposer = L.ZombieWatch.onAdded(tryWatch)
	end
end
function L.boomDraw.start()
	if L.boomDraw.enabled then
		return
	end
	L.boomDraw.enabled = true
	L.boomDraw.clearAllMarkers()
	L.boomDraw.setupWatchers()
	if L.boomDraw.connection then
		L.boomDraw.connection:Disconnect()
	end
	L.boomDraw.connection = L.track(RunService.RenderStepped:Connect(function()
		if not L.boomDraw.enabled then
			return
		end
		for zombie, m in L.boomDraw.markers do
			if not zombie or not zombie.Parent then
				L.boomDraw.removeMarker(zombie)
				continue
			end
			if m.esp == nil or m.esp.Deleted then
				L.boomDraw.removeMarker(zombie)
				continue
			end
			local elapsed = tick_() - m.start
			local remain = 3.5 - elapsed
			if remain <= 0 then
				L.boomDraw.removeMarker(zombie)
				continue
			end
			local settings = m.esp.CurrentSettings
			settings.Name = strFormat("%.2f", remain)
			settings.Color = c3rgb(255, mathFloor(200 * (remain / 4)), 0)
		end
		for zombie in L.boomDraw.zombieConns do
			if not zombie.Parent then
				L.boomDraw.unwatchZombie(zombie)
			end
		end
	end))
end
function L.boomDraw.stop()
	L.boomDraw.enabled = false
	if L.boomDraw.connection then
		L.boomDraw.connection:Disconnect()
		L.boomDraw.connection = nil
	end
	if L.boomDraw.zombieAddedDisposer then
		L.boomDraw.zombieAddedDisposer()
		L.boomDraw.zombieAddedDisposer = nil
	end
	L.boomDraw.clearAllMarkers()
end
L.bulletDisplay = { enabled = false, billboardGui = nil, screenGui = nil, billLabel = nil, screenLabel = nil,
	connection = nil, cameraConn = nil
}
function L.isFirstPerson()
	local cam = workspace.CurrentCamera
	if not cam then
		return false
	end
	local char = LocalPlayer.Character
	if not char then
		return false
	end
	local head = char:FindFirstChild("Head")
	if not head or not head:IsA("BasePart") then
		return false
	end
	return (cam.CFrame.Position - head.Position).Magnitude < 0.7
end
function L.bulletDisplay.isFirstPerson()
	return L.isFirstPerson()
end
function L.bulletDisplay.createUI()
	if L.bulletDisplay.billboardGui and L.bulletDisplay.screenGui then
		return
	end
	local char = LocalPlayer.Character
	if not char then
		return
	end
	local tmp18 = char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
	local head = tmp18
	if not tmp18 then
		return
	end
	local bill = New("BillboardGui", { Name = "BulletDisplay_Billboard", Size = UDim2.new(0, 100, 0, 30), StudsOffset = v3new(-3, 0.3, 0),
		AlwaysOnTop = true, MaxDistance = 50, Adornee = head, Enabled = false
	}, char)
	local billLabel = New("TextLabel", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1,
		Text = TranslateText("\u{5B50}\u{5F39}: 0"), TextColor3 = c3rgb(0, 255, 0), TextSize = 16,
		Font = Enum.Font.GothamBold, TextStrokeTransparency = 0.3, TextStrokeColor3 = c3rgb(0, 0, 0)
	}, bill)
	local screen = New("ScreenGui", { Name = "BulletDisplay_Screen", ResetOnSpawn = false, Enabled = false }, getGuiHost())
	invalidateCache(screen)
	local screenLabel = New("TextLabel", { Size = UDim2.new(0, 120, 0, 40), Position = UDim2.new(0.02, 0, 0.48, 0), AnchorPoint = v2new(0, 0),
		BackgroundTransparency = 1, Text = TranslateText("\u{5B50}\u{5F39}: 0"),
		TextColor3 = c3rgb(0, 255, 0), TextSize = 20, Font = Enum.Font.GothamBold,
		TextStrokeTransparency = 0.3, TextStrokeColor3 = c3rgb(0, 0, 0)
	}, screen)
	L.bulletDisplay.billboardGui = bill
	L.bulletDisplay.screenGui = screen
	L.bulletDisplay.billLabel = billLabel
	L.bulletDisplay.screenLabel = screenLabel
end
function L.bulletDisplay.destroyUI()
	if L.bulletDisplay.billboardGui then
		L.bulletDisplay.billboardGui:Destroy()
	end
	if L.bulletDisplay.screenGui then
		L.bulletDisplay.screenGui:Destroy()
	end
	L.bulletDisplay.billboardGui = nil
	L.bulletDisplay.screenGui = nil
	L.bulletDisplay.billLabel = nil
	L.bulletDisplay.screenLabel = nil
end
function L.bulletDisplay.updateVisibility()
	if not L.bulletDisplay.enabled then
		return
	end
	if not L.bulletDisplay.billboardGui or not L.bulletDisplay.screenGui then
		return
	end
	local fp = L.bulletDisplay.isFirstPerson()
	L.bulletDisplay.billboardGui.Enabled = not fp
	L.bulletDisplay.screenGui.Enabled = fp
end
L.bulletDisplay.isGun = L.sharedIsGun
function L.bulletDisplay.getBullets()
	local char = LocalPlayer.Character
	if not char then
		return 0
	end
	local tool = char:FindFirstChildOfClass("Tool")
	local bullets = 0
	if tool and L.bulletDisplay.isGun(tool) then
		local shots = tool:FindFirstChild("ShotsLoaded")
		local shotsValVal = shots
		if shots then
			shotsValVal = shots:IsA("IntValue") or shots:IsA("NumberValue")
		end
		if shotsValVal then
			bullets = shots.Value
		end
	else
		local backpack = LocalPlayer:FindFirstChild("Backpack")
		if backpack then
			local maxBullets = 0
			for _, t in backpack:GetChildren() do
				if t:IsA("Tool") and L.bulletDisplay.isGun(t) then
					local shots = t:FindFirstChild("ShotsLoaded")
					local shotsValRef = shots
					if shots then
						shotsValRef = shots:IsA("IntValue") or shots:IsA("NumberValue")
					end
					if shotsValRef then
						local b = shots.Value
						if b > maxBullets then
							maxBullets = b
						end
					end
				end
			end
			bullets = maxBullets
		end
	end
	return bullets
end
function L.bulletDisplay.updateLabels()
	if not L.bulletDisplay.enabled then
		return
	end
	local bullets = L.bulletDisplay.getBullets()
	local text = (InterfaceLanguage == "English" and "Bullets: " or "\u{5B50}\u{5F39}: ") .. tostring(bullets)
	local color = bullets > 0 and c3rgb(0, 255, 0) or c3rgb(255, 0, 0)
	if L.bulletDisplay.billLabel then
		L.bulletDisplay.billLabel.Text = text
		L.bulletDisplay.billLabel.TextColor3 = color
	end
	if L.bulletDisplay.screenLabel then
		L.bulletDisplay.screenLabel.Text = text
		L.bulletDisplay.screenLabel.TextColor3 = color
	end
end
function L.bulletDisplay.update()
	if not L.bulletDisplay.enabled then
		if L.bulletDisplay.connection then
			L.bulletDisplay.connection:Disconnect()
		end
		if L.bulletDisplay.cameraConn then
			L.bulletDisplay.cameraConn:Disconnect()
		end
		return
	end
	local char = LocalPlayer.Character
	if not char then
		L.bulletDisplay.destroyUI()
		L.bulletDisplay.createUI()
		return
	end
	local head = char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
	if L.bulletDisplay.billboardGui and L.bulletDisplay.billboardGui.Adornee ~= head then
		L.bulletDisplay.destroyUI()
		L.bulletDisplay.createUI()
	end
	if not L.bulletDisplay.billboardGui or not L.bulletDisplay.screenGui then
		L.bulletDisplay.createUI()
	end
	L.bulletDisplay.updateLabels()
	L.bulletDisplay.updateVisibility()
end
function L.bulletDisplay.start()
	if L.bulletDisplay.enabled then
		return
	end
	L.bulletDisplay.enabled = true
	L.bulletDisplay.createUI()
	if L.bulletDisplay.connection then
		L.bulletDisplay.connection:Disconnect()
	end
	L.bulletDisplay.connection = L.track(RunService.Heartbeat:Connect(L.bulletDisplay.update))
	if L.bulletDisplay.cameraConn then
		L.bulletDisplay.cameraConn:Disconnect()
	end
	L.bulletDisplay.cameraConn = L.track(RunService.RenderStepped:Connect(function()
		if L.bulletDisplay.enabled then
			L.bulletDisplay.updateVisibility()
		end
	end))
	L.bulletDisplay.update()
end
function L.bulletDisplay.stop()
	L.bulletDisplay.enabled = false
	if L.bulletDisplay.connection then
		L.bulletDisplay.connection:Disconnect()
	end
	if L.bulletDisplay.cameraConn then
		L.bulletDisplay.cameraConn:Disconnect()
	end
	L.bulletDisplay.destroyUI()
end
L.Tracer = { enabled = false, conn = nil, tracking = {} }
function L.Tracer.toggle(v)
	L.Tracer.enabled = v
	if v then
		if L.Tracer.conn then
			L.Tracer.conn:Disconnect()
		end
		L.Tracer.conn = L.track(workspace.DescendantAdded:Connect(function(desc)
			if not L.Tracer.enabled then
				return
			end
			if not desc:IsA("PointLight") then
				return
			end
			if L.Tracer.tracking[desc] then
				return
			end
			local parent = desc.Parent
			if not parent or not parent:IsA("BasePart") then
				return
			end
			local pos1 = parent.Position
			L.Tracer.tracking[desc] = { obj = parent, pos1 = pos1 }
			task.spawn(function()
				task.wait(0.1)
				local data = L.Tracer.tracking[desc]
				if not data then
					return
				end
				local obj = data.obj
				local objOk = not obj or not obj.Parent
				if objOk or not desc.Parent then
					L.Tracer.tracking[desc] = nil
					return
				end
				local pos2 = obj.Position
				local dir = pos2 - pos1
				if dir.Magnitude < 0.3 then
					L.Tracer.tracking[desc] = nil
					return
				end
				local dir_s1 = dir.Unit
				L.Tracer.tracking[desc] = nil
				local params = RaycastParams.new()
				params.FilterType = Enum.RaycastFilterType.Exclude
				local blacklist = { obj }
				local root = obj
				while root.Parent and not root.Parent:IsA("Workspace") do
					root = root.Parent
					table.insert(blacklist, root)
				end
				params.FilterDescendantsInstances = blacklist
				local result = workspace:Raycast(pos2 + dir_s1 * 2, dir_s1 * 500, params)
				local resultRefVal = result and result.Position or pos1 + dir_s1 * 500
				local hitPos = resultRefVal
				local beamDir = resultRefVal - pos1
				local dist = beamDir.Magnitude
				if dist < 0.1 then
					return
				end
				local beam = New("Part", { Name = "_Tracer", Size = v3new(0.05, 0.05, dist), Color = c3rgb(255, 255, 0),
					Material = Enum.Material.Neon, Anchored = true, CanCollide = false,
					CFrame = CFrame.lookAt(pos1 + beamDir * 0.5, hitPos)
				}, workspace)
				local st = tick_()
				while tick_() - st < 3 and beam.Parent do
					beam.Transparency = (tick_() - st) / 3
					task.wait(0.05)
				end
				pcall(beam.Destroy, beam)
			end)
		end))
	else
		if L.Tracer.conn then
			L.Tracer.conn:Disconnect()
			L.Tracer.conn = nil
		end
		L.Tracer.tracking = {}
	end
end
L.cannonSupplies = { enabled = false, highlights = {} }
function L.cannonSupplies.createHighlightForPart(part, label)
	local esp = L.addESP({ Name = label, Model = part, Color = c3rgb(0, 255, 255), MaxDistance = 1000, TextSize = 14,
		ESPType = "Highlight", FillColor = c3rgb(0, 255, 255), OutlineColor = c3rgb(255, 255, 255),
		FillTransparency = 0.5, OutlineTransparency = 0.3
	})
	if esp ~= nil then
		table.insert(L.cannonSupplies.highlights, esp)
	end
end
function L.cannonSupplies.createHighlights()
	L.cannonSupplies.removeHighlights()
	local root = workspace:FindFirstChild("Vardohus Fortress")
	local rootmodesPart = root and root:FindFirstChild("Modes")
	local modes = rootmodesPart
	local tmp19 = rootmodesPart and modes:FindFirstChild("Objective")
	local objective = tmp19
	local sc4RefRef = tmp19 and objective:FindFirstChild("CannonSupplies")
	local supplies = sc4RefRef
	if not sc4RefRef then
		return
	end
	for _, folder in supplies:GetChildren() do
		if folder:IsA("Folder") then
			local swab = folder:FindFirstChild("Swab")
			local roundshot = folder:FindFirstChild("12 lb. Roundshots")
			if swab then
				L.cannonSupplies.createHighlightForPart(swab, "Swab")
			end
			if roundshot then
				L.cannonSupplies.createHighlightForPart(roundshot, "12 lb. Roundshots")
			end
		end
	end
end
function L.cannonSupplies.removeHighlights()
	for _, esp in L.cannonSupplies.highlights do
		L.destroyESP(esp)
	end
	L.cannonSupplies.highlights = {}
end
function L.cannonSupplies.toggle(state)
	L.cannonSupplies.enabled = state
	if state then
		L.cannonSupplies.createHighlights()
	else
		L.cannonSupplies.removeHighlights()
	end
end
L.killSound = { selectedId = "5700183626", volume = 7, enabled = false, thread = nil, lastCount = 0 }
function L.killSound.getCurrentCount()
	local leaderstats = LocalPlayer:FindFirstChild("leaderstats")
	if leaderstats then
		local kills = leaderstats:FindFirstChild("Kills")
		local killsVal = kills
		if kills then
			killsVal = kills:IsA("IntValue") or kills:IsA("NumberValue")
		end
		if killsVal then
			return kills.Value
		end
	end
	return 0
end
function L.killSound.play()
	local sound = New("Sound", { SoundId = "rbxassetid://" .. L.killSound.selectedId, Volume = L.killSound.volume / 10 }, workspace)
	sound:Play()
	sound.Ended:Once(function()
		sound:Destroy()
	end)
	task.delay(0.5, function()
		if sound and sound.Parent then
			sound:Destroy()
		end
	end)
end
function L.killSound.loop()
	while L.killSound.enabled do
		local cur = L.killSound.getCurrentCount()
		if cur > L.killSound.lastCount then
			for _ = 1, cur - L.killSound.lastCount do
				L.killSound.play()
			end
			L.killSound.lastCount = cur
		elseif cur < L.killSound.lastCount then
			L.killSound.lastCount = cur
		end
		task.wait(0.1)
	end
end
function L.killSound.start()
	if L.killSound.thread then
		return
	end
	L.killSound.enabled = true
	L.killSound.lastCount = L.killSound.getCurrentCount()
	L.killSound.thread = task.spawn(L.killSound.loop)
end
function L.killSound.stop()
	L.killSound.enabled = false
	if L.killSound.thread then
		task.cancel(L.killSound.thread)
		L.killSound.thread = nil
	end
end
L.pingDisplay = { gui = nil, label = nil, conn = nil }
function L.pingDisplay.start()
	if L.pingDisplay.gui then
		return
	end
	L.pingDisplay.gui = Instance.new("ScreenGui")
	L.pingDisplay.gui.Name = "PingDisplay"
	L.pingDisplay.gui.ResetOnSpawn = false
	L.pingDisplay.gui.Parent = getGuiHost()
	invalidateCache(L.pingDisplay.gui)
	local f = New("Frame", { Size = UDim2.new(0, 120, 0, 30), Position = UDim2.new(1, -130, 0, 10),
		BackgroundColor3 = c3rgb(0, 0, 0), BackgroundTransparency = 0.5, BorderSizePixel = 0
	}, L.pingDisplay.gui)
	New("UICorner", { CornerRadius = UDim.new(0, 8) }, f)
	L.pingDisplay.label = Instance.new("TextLabel")
	L.pingDisplay.label.Parent = f
	L.pingDisplay.label.Size = UDim2.new(1, 0, 1, 0)
	L.pingDisplay.label.BackgroundTransparency = 1
	L.pingDisplay.label.Text = TranslateText("\u{5EF6}\u{8FDF}: -- ms")
	L.pingDisplay.label.TextColor3 = c3rgb(255, 255, 255)
	L.pingDisplay.label.TextSize = 14
	L.pingDisplay.label.Font = Enum.Font.GothamBold
	L.pingDisplay.conn = L.track(RunService.Heartbeat:Connect(function()
		if not getgenv()._canRun("thr_pingDisplay", 0.5) then
			return
		end
		if not L.pingDisplay.gui then
			return
		end
		local ok, ping = pcall(function()
			return L.sharedGetPing()
		end)
		if ok and ping then
			L.pingDisplay.label.Text = (InterfaceLanguage == "English" and "Ping: " or "\u{5EF6}\u{8FDF}: ")
				.. mathFloor(ping)
				.. " ms"
			if ping >= 120 then
				L.pingDisplay.label.TextColor3 = c3rgb(255, 80, 80)
			elseif ping >= 80 then
				L.pingDisplay.label.TextColor3 = c3rgb(255, 255, 0)
			else
				L.pingDisplay.label.TextColor3 = c3rgb(0, 255, 0)
			end
		end
	end))
end
function L.pingDisplay.stop()
	if L.pingDisplay.conn then
		L.pingDisplay.conn:Disconnect()
		L.pingDisplay.conn = nil
	end
	if L.pingDisplay.gui then
		L.pingDisplay.gui:Destroy()
		L.pingDisplay.gui = nil
	end
	L.pingDisplay.label = nil
end
L.infectionRemover = { enabled = false, conn = nil }
function L.infectionRemover.start()
	if L.infectionRemover.conn then
		return
	end
	L.infectionRemover.enabled = true
	L.infectionRemover.conn = L.track(RunService.Heartbeat:Connect(function()
		if not getgenv()._canRun("thr_infectionRemover", 0.1) then
			return
		end
		if not L.infectionRemover.enabled then
			return
		end
		local char = LocalPlayer.Character
		if not char then
			return
		end
		local us = char:FindFirstChild("UserStates")
		if us then
			local inf = us:FindFirstChild("Infected")
			if inf then
				inf.Value = "0"
			end
		end
	end))
end
function L.infectionRemover.stop()
	L.infectionRemover.enabled = false
	if L.infectionRemover.conn then
		L.infectionRemover.conn:Disconnect()
		L.infectionRemover.conn = nil
	end
end
L.bombRange = { enabled = false, spheres = {}, conn = nil, warned = false, damageDisplay = nil }
do
	local SPHERE_RADIUS = 10
	local SPHERE_COLOR = c3rgb(255, 80, 80)
	local SPHERE_TRANSPARENCY = 0.85
	local DAMAGE_THRESHOLD = 20
	local Y_OFFSET = -1.5
	function L.bombRange.getBarrelZombies()
		local barrels = {}
		local zf = workspace:FindFirstChild("Zombies")
		if not zf then
			return barrels
		end
		for _, z in zf:GetChildren() do
			if z:IsA("Model") and z:GetAttribute("Type") == "Barrel" then
				table.insert(barrels, z)
			end
		end
		return barrels
	end
	function L.bombRange.getSphereCenter(zombie)
		local tmp20 = zombie:FindFirstChild("HumanoidRootPart") or zombie:FindFirstChild("Torso")
		local tmp21 = tmp20 or zombie:FindFirstChild("Head")
		local root = tmp21
		if tmp21 then
			return root.Position + v3new(0, Y_OFFSET, 0)
		end
		return nil
	end
	function L.bombRange.createSphere(zombie)
		local center = L.bombRange.getSphereCenter(zombie)
		if not center then
			return nil
		end
		return (New("Part", { Name = "BombRangeSphere", Shape = Enum.PartType.Ball,
			Size = v3new(SPHERE_RADIUS * 2, SPHERE_RADIUS * 2, SPHERE_RADIUS * 2), Color = SPHERE_COLOR,
			Material = Enum.Material.Neon, Transparency = SPHERE_TRANSPARENCY, Anchored = true,
			CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Position = center
		}, workspace))
	end
	function L.bombRange.updateSphere(sphere, zombie)
		if not sphere or not zombie then
			return
		end
		local center = L.bombRange.getSphereCenter(zombie)
		if center then
			sphere.Position = center
			if sphere.Size.X ~= SPHERE_RADIUS * 2 then
				sphere.Size = v3new(SPHERE_RADIUS * 2, SPHERE_RADIUS * 2, SPHERE_RADIUS * 2)
			end
			local char = LocalPlayer.Character
			if char then
				local root = char:FindFirstChild("HumanoidRootPart")
				if root then
					if (root.Position - center).Magnitude <= SPHERE_RADIUS then
						sphere.Color = c3rgb(255, 0, 0)
					else
						sphere.Color = c3rgb(120, 200, 120)
					end
				end
			end
		end
	end
	function L.bombRange.updateAllSpheres()
		if not L.bombRange.enabled then
			return
		end
		local barrels = L.bombRange.getBarrelZombies()
		local currentSet = {}
		for _, z in barrels do
			currentSet[z] = true
		end
		for zombie, sphere in L.bombRange.spheres do
			if not zombie.Parent or not currentSet[zombie] then
				if sphere then
					sphere:Destroy()
				end
				L.bombRange.spheres[zombie] = nil
			end
		end
		for _, zombie in barrels do
			if not L.bombRange.spheres[zombie] then
				local s = L.bombRange.createSphere(zombie)
				if s then
					L.bombRange.spheres[zombie] = s
				end
			else
				L.bombRange.updateSphere(L.bombRange.spheres[zombie], zombie)
			end
		end
	end
	function L.bombRange.getMinDistanceToBarrelCenter()
		local char = LocalPlayer.Character
		if not char then
			return mathHuge
		end
		local root = char:FindFirstChild("HumanoidRootPart")
		if not root then
			return mathHuge
		end
		local minDist = mathHuge
		local barrels = L.bombRange.getBarrelZombies()
		for _, zombie in barrels do
			local center = L.bombRange.getSphereCenter(zombie)
			if center then
				local dist = (center - root.Position).Magnitude
				if dist < minDist then
					minDist = dist
				end
			end
		end
		return minDist
	end
	function L.bombRange.calculateDamage(distance)
		if distance >= SPHERE_RADIUS then
			return 0
		end
		return mathFloor(10 + 90 * (1 - distance / SPHERE_RADIUS))
	end
	function L.bombRange.updateDamageDisplay()
		if not L.bombRange.enabled then
			if L.bombRange.damageDisplay then
				L.bombRange.damageDisplay:Destroy()
				L.bombRange.damageDisplay = nil
			end
			return
		end
		local char = LocalPlayer.Character
		if not char then
			if L.bombRange.damageDisplay then
				L.bombRange.damageDisplay:Destroy()
				L.bombRange.damageDisplay = nil
			end
			return
		end
		local minDist = L.bombRange.getMinDistanceToBarrelCenter()
		local damage = 0
		if minDist <= SPHERE_RADIUS then
			damage = L.bombRange.calculateDamage(minDist)
		end
		if damage > 0 then
			if L.bombRange.damageDisplay and not L.bombRange.damageDisplay.Parent then
				L.bombRange.damageDisplay = nil
			end
			if not L.bombRange.damageDisplay then
				local tmp22 = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Head")
				local hrp = tmp22
				if not tmp22 then
					return
				end
				local bill = New("BillboardGui", { Name = "DamageDisplay", Size = UDim2.new(0, 100, 0, 40), StudsOffset = v3new(0, 2.5, 0),
					AlwaysOnTop = true, Adornee = hrp
				}, char)
				New("TextLabel", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, TextSize = 24,
					Font = Enum.Font.GothamBold, TextStrokeTransparency = 0.2, TextStrokeColor3 = c3rgb(0, 0, 0)
				}, bill)
				L.bombRange.damageDisplay = bill
			end
			local label = L.bombRange.damageDisplay:FindFirstChildOfClass("TextLabel")
			if label then
				label.Text = tostring(damage)
				if damage <= DAMAGE_THRESHOLD then
					label.TextColor3 = c3rgb(255, 255, 0)
				else
					label.TextColor3 = c3rgb(255, 0, 0)
				end
			end
		elseif L.bombRange.damageDisplay then
			L.bombRange.damageDisplay:Destroy()
			L.bombRange.damageDisplay = nil
		end
	end
	function L.bombRange.onHeartbeat()
		if not L.bombRange.enabled then
			return
		end
		L.bombRange.updateAllSpheres()
		L.bombRange.updateDamageDisplay()
		local char = LocalPlayer.Character
		local charhumanoidRootPartPartLocal = char and char:FindFirstChild("HumanoidRootPart")
		local root = charhumanoidRootPartPartLocal
		if charhumanoidRootPartPartLocal then
			local inRange = false
			for _, sphere in L.bombRange.spheres do
				if sphere and sphere.Parent then
					local sdx, sdy, sdz = root.Position.X - sphere.Position.X, root.Position.Y - sphere.Position.Y, root.Position.Z - sphere.Position.Z
					if sdx * sdx + sdy * sdy + sdz * sdz <= SPHERE_RADIUS * SPHERE_RADIUS then
						inRange = true
						break
					end
				end
			end
			if inRange and not L.bombRange.warned then
				L.bombRange.warned = true
				L.notify(TranslateText("\u{5DF2}\u{8FDB}\u{5165}\u{7206}\u{70B8}\u{8303}\u{56F4}\u{5185}"), 3)
			elseif not inRange then
				L.bombRange.warned = false
			end
		end
	end
end
function L.bombRange.start()
	if L.bombRange.conn then
		return
	end
	L.bombRange.enabled = true
	L.bombRange.warned = false
	L.bombRange.conn = L.track(RunService.Heartbeat:Connect(L.bombRange.onHeartbeat))
end
function L.bombRange.stop()
	L.bombRange.enabled = false
	if L.bombRange.conn then
		L.bombRange.conn:Disconnect()
		L.bombRange.conn = nil
	end
	for _, s in L.bombRange.spheres do
		pcall(s.Destroy, s)
	end
	L.bombRange.spheres = {}
	if L.bombRange.damageDisplay then
		L.bombRange.damageDisplay:Destroy()
		L.bombRange.damageDisplay = nil
	end
	L.bombRange.warned = false
end
L.handMortar = { enabled = false, gui = nil, conn = nil, endtick_ = nil, running = false, prevLit = false }
function L.handMortar.ensureUI()
	local char = LocalPlayer.Character
	if not char then
		return
	end
	local playerGui = getGuiHost()
	if L.handMortar.gui and L.handMortar.gui.billboard.Parent == char and L.handMortar.gui.screen.Parent == playerGui then
		return
	end
	if L.handMortar.gui then
		L.handMortar.gui.billboard:Destroy()
		L.handMortar.gui.screen:Destroy()
	end
	local head = char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
	local billboard = New("BillboardGui", { Name = "HandMortarTimer_Billboard", Size = UDim2.new(0, 80, 0, 40), StudsOffset = v3new(2.2, 0, 0),
		AlwaysOnTop = true, MaxDistance = 200, Adornee = head
	}, char)
	local billLabel = New("TextLabel", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, TextColor3 = Color3.new(1, 1, 1),
		TextStrokeTransparency = 0.2, Font = Enum.Font.SourceSansBold, TextSize = 20, Text = ""
	}, billboard)
	local screen = New("ScreenGui", { Name = "HandMortarTimer_Screen", ResetOnSpawn = false }, playerGui)
	invalidateCache(screen)
	local screenLabel = New("TextLabel", { Size = UDim2.new(0, 120, 0, 50), Position = UDim2.new(0.55, 0, 0.45, 0),
		BackgroundTransparency = 1, TextColor3 = Color3.new(1, 1, 1), TextStrokeTransparency = 0.2,
		Font = Enum.Font.SourceSansBold, TextSize = 28, Text = ""
	}, screen)
	billboard.Enabled = false
	screen.Enabled = false
	L.handMortar.gui = { billboard = billboard, billLabel = billLabel, screen = screen, screenLabel = screenLabel }
end

function L.handMortar.hideUI()
	L.handMortar.running = false
	if L.handMortar.gui then
		L.handMortar.gui.billboard.Enabled = false
		L.handMortar.gui.screen.Enabled = false
	end
end

function L.handMortar.poll()
	if not L.handMortar.enabled or not LocalPlayer.Character then
		L.handMortar.prevLit = false
		L.handMortar.hideUI()
		return
	end
	local lit = L.grenadeTrajectory and L.grenadeTrajectory.isLit and L.grenadeTrajectory.isLit()
	if lit and not L.handMortar.prevLit and not L.handMortar.running then
		L.handMortar.ensureUI()
		L.handMortar.endtick_ = tick_() + 4.6
		L.handMortar.running = true
	end
	L.handMortar.prevLit = lit
	if not L.handMortar.running then
		if L.handMortar.gui then
			L.handMortar.gui.billboard.Enabled = false
			L.handMortar.gui.screen.Enabled = false
		end
		return
	end
	L.handMortar.ensureUI()
	local gui = L.handMortar.gui
	if not gui then
		L.handMortar.running = false
		return
	end
	local remaining = mathMax(0, L.handMortar.endtick_ - tick_())
	local ms = mathFloor(remaining * 1000 + 0.5)
	local sec = mathFloor(ms / 1000)
	local text = strFormat("%d.%03ds", sec, ms - sec * 1000)
	gui.billLabel.Text = text
	gui.screenLabel.Text = text
	local head = LocalPlayer.Character:FindFirstChild("Head")
	local fp = head and head:IsA("BasePart") and head.LocalTransparencyModifier >= 0.98
	if not fp then
		fp = L.isFirstPerson()
	end
	gui.billboard.Enabled = not fp
	gui.screen.Enabled = fp
	if remaining <= 0 then
		L.handMortar.hideUI()
		L.handMortar.prevLit = false
	end
end

function L.handMortar.setEnabled(state)
	L.handMortar.enabled = state
	L.handMortar.prevLit = false
	if state then
		if not L.handMortar.conn then
			L.handMortar.conn = L.track(RunService.RenderStepped:Connect(L.handMortar.poll))
		end
	else
		L.handMortar.hideUI()
	end
end
L.noBarrelHit = { enabled = false, conn = nil, thread = nil }
function L.noBarrelHit.toggle(state)
	L.noBarrelHit.enabled = state
	if state then
		local function removeCollision(z)
			if not z or not z.Parent then
				return
			end
			for _, p in z:GetDescendants() do
				if p:IsA("BasePart") then
					p.CanCollide = false
					p.CanTouch = false
					p.CanQuery = false
				end
			end
		end
		local zf = workspace:FindFirstChild("Zombies")
		if zf then
			for _, z in zf:GetChildren() do
				if z:IsA("Model") then
					if z:GetAttribute("Type") == "Barrel" or z:FindFirstChild("Barrel") then
						removeCollision(z)
					end
				end
			end
		end
		if L.noBarrelHit.thread then
			task.cancel(L.noBarrelHit.thread)
		end
		L.noBarrelHit.thread = task.spawn(function()
			while L.noBarrelHit.enabled do
				local zf2 = workspace:FindFirstChild("Zombies")
				if zf2 then
					for _, z in zf2:GetChildren() do
						if z:IsA("Model") then
							if z:GetAttribute("Type") == "Barrel" or z:FindFirstChild("Barrel") then
								removeCollision(z)
							end
						end
					end
				end
				task.wait()
			end
		end)
		if L.noBarrelHit.conn then
			L.noBarrelHit.conn:Disconnect()
		end
		L.noBarrelHit.conn = L.track(workspace.DescendantAdded:Connect(function(desc)
			if L.noBarrelHit.enabled and desc:IsA("Model") then
				if desc:GetAttribute("Type") == "Barrel" or desc:FindFirstChild("Barrel") then
					removeCollision(desc)
				end
			end
		end))
	else
		if L.noBarrelHit.thread then
			task.cancel(L.noBarrelHit.thread)
			L.noBarrelHit.thread = nil
		end
		if L.noBarrelHit.conn then
			L.noBarrelHit.conn:Disconnect()
			L.noBarrelHit.conn = nil
		end
	end
end
L.jumpLock = { active = false, conn = nil }
function L.jumpLock.toggle(state)
	L.jumpLock.active = state
	if state then
		local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
		if hum then
			hum.JumpPower = 30
			if L.jumpLock.conn then
				L.jumpLock.conn:Disconnect()
			end
			L.jumpLock.conn = L.track(hum:GetPropertyChangedSignal("JumpPower"):Connect(function()
				if hum.JumpPower ~= 30 then
					hum.JumpPower = 30
				end
			end))
		end
	else
		if L.jumpLock.conn then
			L.jumpLock.conn:Disconnect()
			L.jumpLock.conn = nil
		end
		local tmp24 = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
		local hum = tmp24
		if tmp24 then
			hum.JumpPower = 16
		end
	end
end
L.onCharacterAdded(function()
	if L.jumpLock and L.jumpLock.active then
		task.wait(0.2)
		local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
		if hum then
			hum.JumpPower = 30
			if L.jumpLock.conn then
				L.jumpLock.conn:Disconnect()
			end
			L.jumpLock.conn = L.track(hum:GetPropertyChangedSignal("JumpPower"):Connect(function()
				if hum.JumpPower ~= 30 then
					hum.JumpPower = 30
				end
			end))
		end
	end
end)
L.hitboxHighlight = { enabled = false, box = nil, containerPart = nil, charConn = nil, diedConn = nil, loopThread = nil,
	history = {}, maxHistory = 60
}
do
	local cachedPing = 0
	local lastPingTime = 0
	local function getCurrentPing()
		local now = tick_()
		if now - lastPingTime >= 1 then
			lastPingTime = now
			local ok, ping = pcall(function()
				return L.sharedGetPing()
			end)
			if ok and ping then
				cachedPing = ping
			end
		end
		return cachedPing
	end
	local function clearBox()
		if L.hitboxHighlight.box then
			pcall(function()
				L.hitboxHighlight.box:Destroy()
			end)
			L.hitboxHighlight.box = nil
		end
		if L.hitboxHighlight.containerPart then
			pcall(function()
				L.hitboxHighlight.containerPart:Destroy()
			end)
			L.hitboxHighlight.containerPart = nil
		end
		if L.hitboxHighlight.loopThread then
			task.cancel(L.hitboxHighlight.loopThread)
			L.hitboxHighlight.loopThread = nil
		end
		table.clear(L.hitboxHighlight.history)
	end
	function L.hitboxHighlight.enable()
		if L.hitboxHighlight.enabled then
			return
		end
		L.hitboxHighlight.enabled = true
		clearBox()
		local char = LocalPlayer.Character
		if not char then
			return
		end
		local root = char:FindFirstChild("HumanoidRootPart")
		if not root then
			return
		end
		local container = New("Part", { Name = "HitboxContainer", Size = root.Size, CFrame = root.CFrame, Anchored = true,
			CanCollide = false, CanTouch = false, CanQuery = false, Transparency = 1
		}, workspace)
		L.hitboxHighlight.containerPart = container
		L.hitboxHighlight.box = Instance.new("SelectionBox")
		L.hitboxHighlight.box.Adornee = container
		L.hitboxHighlight.box.Color3 = c3rgb(255, 0, 0)
		L.hitboxHighlight.box.LineThickness = 0.15
		L.hitboxHighlight.box.Transparency = 0.3
		L.hitboxHighlight.box.Parent = container
		local hum = char:FindFirstChildOfClass("Humanoid")
		if hum then
			if L.hitboxHighlight.diedConn then
				L.hitboxHighlight.diedConn:Disconnect()
			end
			L.hitboxHighlight.diedConn = L.track(hum.Died:Connect(function()
				clearBox()
			end))
		end
		local smoothSpeed = 10
		local rs = RunService
		L.hitboxHighlight.loopThread = task.spawn(function()
			local lastTime = tick_()
			while L.hitboxHighlight.enabled do
				local now = tick_()
				local dt = mathMin(now - lastTime, 0.1)
				lastTime = now
				local currentChar = LocalPlayer.Character
				if currentChar then
					local currentRoot = currentChar:FindFirstChild("HumanoidRootPart")
					if currentRoot and L.hitboxHighlight.containerPart then
						local hist = L.hitboxHighlight.history
						table.insert(hist, { time = now, cframe = currentRoot.CFrame, size = currentRoot.Size })
						while #hist > L.hitboxHighlight.maxHistory do
							table.remove(hist, 1)
						end
						local ping = getCurrentPing()
						local delaySec = mathMin((ping or 0) / 2000, mathMax(now - hist[1].time, 0))
						local targetTime = now - delaySec
						local targetCF = hist[1].cframe
						local targetSize = hist[1].size
						for i = 1, #hist do
							if hist[i].time >= targetTime then
								targetCF = hist[i].cframe
								targetSize = hist[i].size
								break
							end
						end
						local currentCF = L.hitboxHighlight.containerPart.CFrame
						local alpha = mathMin(smoothSpeed * dt, 1)
						L.hitboxHighlight.containerPart.CFrame = currentCF:Lerp(targetCF, alpha)
						L.hitboxHighlight.containerPart.Size = L.hitboxHighlight.containerPart.Size:Lerp(targetSize, alpha)
					end
				end
				rs.Heartbeat:Wait()
			end
		end)
	end
	function L.hitboxHighlight.disable()
		if not L.hitboxHighlight.enabled then
			return
		end
		L.hitboxHighlight.enabled = false
		if L.hitboxHighlight.diedConn then
			L.hitboxHighlight.diedConn:Disconnect()
			L.hitboxHighlight.diedConn = nil
		end
		clearBox()
	end
	function L.hitboxHighlight.toggle()
		if L.hitboxHighlight.enabled then
			L.hitboxHighlight.disable()
		else
			L.hitboxHighlight.enable()
		end
	end
	if L.hitboxHighlight.charConn then
		L.hitboxHighlight.charConn()
	end
	L.hitboxHighlight.charConn = L.onCharacterAdded(function()
		task.wait(0.3)
		if L.hitboxHighlight.enabled then
			clearBox()
			task.wait(0.1)
			L.hitboxHighlight.enabled = false
			L.hitboxHighlight.enable()
		end
	end)
end
AutoRightGroup:AddCheckbox("HitboxHighlightToggle", { Text = "\u{73A9}\u{5BB6}\u{78B0}\u{649E}\u{7BB1}\u{663E}\u{793A}", Default = false,
	["Callback"] = function(v)
		if v then
			L.hitboxHighlight.enable()
		else
			L.hitboxHighlight.disable()
		end
	end
})
L.ZOMBIE_ESP_RANGE = 200
function L.lightenColor(color, factor)
	factor = factor or 0.5
	return Color3.new(color.R + (1 - color.R) * factor, color.G + (1 - color.G) * factor, color.B + (1 - color.B) * factor)
end
L.ZOMBIE_TYPES = { 
	Axe = { name = "\u{65A7}\u{5934}\u{50F5}\u{5C38}", color = c3rgb(180, 0, 250),
		highlightColor = L.lightenColor(c3rgb(180, 0, 250)), part = "Axe"
	},
	
	Eye = { name = "\u{7EA2}\u{773C}", color = c3rgb(255, 50, 50),
		highlightColor = L.lightenColor(c3rgb(255, 50, 50)), part = "Eye"
	},
	
	Sword = { name = "\u{80F8}\u{7532}\u{9A91}\u{5175}", color = c3rgb(255, 0, 255),
		highlightColor = L.lightenColor(c3rgb(255, 0, 255)), part = "Sword"
	},
	
	Barrel = { name = "\u{81EA}\u{7206}", color = c3rgb(250, 250, 0),
		highlightColor = L.lightenColor(c3rgb(250, 250, 0)), part = "Barrel"
	},
	
	FTorso = { name = "\u{63D0}\u{706F}\u{4EBA}", color = c3rgb(255, 120, 0),
		highlightColor = L.lightenColor(c3rgb(255, 120, 0)), part = "FTorso"
	},

	Runner = { name = "\u{5954}\u{8DD1}\u{8005}", color = c3rgb(255, 50, 50),
		highlightColor = L.lightenColor(c3rgb(255, 50, 50)), part = nil
	},

	Sapper = { name = "\u{65A7}\u{5934}\u{50F5}\u{5C38}", color = c3rgb(200, 160, 255),
		highlightColor = L.lightenColor(c3rgb(200, 160, 255)), part = nil
	},
	
	Normal = { name = "\u{5C71}\u{4F2F}\u{4E50}", color = c3rgb(144, 238, 144),
		highlightColor = c3rgb(144, 238, 144), part = nil
	},
	
	Headless = { name = "\u{65E0}\u{5934}\u{58EB}\u{5175}", color = c3rgb(255, 215, 0),
		highlightColor = c3rgb(255, 215, 0), matchName = "HeadlessHorseman"
	}
}
L.headlessHighlightEnabled = false
L.draculaHighlightEnabled = false
L.headlessHighlights = {}
L.headlessTags = {}
L.headlessDescendantConn = nil
function L.clearHeadlessHighlights()
	for _, hl in L.headlessHighlights do
		if hl and hl.Parent then
			hl:Destroy()
		end
	end
	L.headlessHighlights = {}
	for _, tag in L.headlessTags do
		if tag and tag.Parent then
			tag:Destroy()
		end
	end
	L.headlessTags = {}
end
function L.isHeadlessModel(model)
	if not model or not model:IsA("Model") then
		return false
	end
	local name = model.Name
	if name == "HeadlessHorseman" then
		return true
	end
	local nameValVal = name:find("Horse") or name:find("Steed")
	if nameValVal or name:find("Mount") then
		local parent = model.Parent
		if parent and parent:IsA("Model") and parent.Name == "HeadlessHorseman" then
			return true
		end
		if name:find("Headless") then
			return true
		end
	end
	return false
end
function L.getAttachPart(model)
	local modelValVal = model.PrimaryPart or model:FindFirstChild("HumanoidRootPart")
	local tmp25 = modelValVal or model:FindFirstChild("Head")
	return tmp25 or model:FindFirstChild("Torso")
end
function L.createHeadlessHighlight(model)
	if not model or not model:IsA("Model") then
		return
	end
	if not L.isHeadlessModel(model) then
		return
	end
	if L.headlessHighlights[model] then
		return
	end
	local hl = New("Highlight", { FillColor = c3rgb(255, 50, 50), OutlineColor = c3rgb(255, 50, 50), FillTransparency = 0.7,
		OutlineTransparency = 1, DepthMode = Enum.HighlightDepthMode.AlwaysOnTop, Adornee = model
	}, model)
	L.headlessHighlights[model] = hl
	if model.Name == "HeadlessHorseman" or model.Name:find("Headless") then
		local attachPart = L.getAttachPart(model)
		if attachPart then
			local tag = New("BillboardGui", { Name = "HeadlessTag", Size = UDim2.new(0, 120, 0, 30), StudsOffset = v3new(0, 2.5, 0),
				AlwaysOnTop = true, Adornee = attachPart
			}, L.getESPTagHolder() or model)
			New("TextLabel", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1,
				Text = TranslateText("\u{65E0}\u{5934}\u{9A91}\u{58EB}"), TextColor3 = c3rgb(255, 50, 50),
				TextTransparency = 0.3, Font = Enum.Font.GothamBold, TextSize = 14, TextStrokeTransparency = 0.5,
				TextStrokeColor3 = c3rgb(0, 0, 0)
			}, tag)
			L.headlessTags[model] = tag
		end
	end
end
function L.updateHeadlessHighlights()
	if not L.headlessHighlightEnabled then
		L.clearHeadlessHighlights()
		return
	end
	for model, hl in L.headlessHighlights do
		if not model.Parent then
			hl:Destroy()
			L.headlessHighlights[model] = nil
		end
	end
	for model, tag in L.headlessTags do
		if not model.Parent then
			tag:Destroy()
			L.headlessTags[model] = nil
		end
	end
	for obj in L.getInstanceSet() do
		if obj:IsA("Model") and L.isHeadlessModel(obj) then
			L.createHeadlessHighlight(obj)
		end
	end
end
function L.startHeadlessListener()
	if L.headlessDescendantConn then
		return
	end
	L.headlessDescendantConn = L.track(workspace.DescendantAdded:Connect(function(inst)
		if L.headlessHighlightEnabled and inst:IsA("Model") and L.isHeadlessModel(inst) then
			task.spawn(function()
				task.wait()
				L.createHeadlessHighlight(inst)
			end)
		end
	end))
end
function L.stopHeadlessListener()
	if L.headlessDescendantConn then
		L.headlessDescendantConn:Disconnect()
		L.headlessDescendantConn = nil
	end
end
function L.toggleHeadlessHighlight(state)
	L.headlessHighlightEnabled = state
	if state then
		L.updateHeadlessHighlights()
		L.startHeadlessListener()
	else
		L.clearHeadlessHighlights()
		L.stopHeadlessListener()
	end
end
L.draculaHighlights = {}
L.draculaTags = {}
L.draculaDescendantConn = nil
function L.clearDraculaHighlights()
	for _, hl in L.draculaHighlights do
		if hl and hl.Parent then
			hl:Destroy()
		end
	end
	L.draculaHighlights = {}
	for _, tag in L.draculaTags do
		if tag and tag.Parent then
			tag:Destroy()
		end
	end
	L.draculaTags = {}
end
function L.getDraculaModel()
	local transylvania = workspace:FindFirstChild("Transylvania")
	return transylvania
		and transylvania:FindFirstChild("Modes")
		and transylvania.Modes:FindFirstChild("Boss")
		and transylvania.Modes.Boss:FindFirstChild("Dracula")
end
function L.createDraculaHighlight(model)
	if not model or not model:IsA("Model") then
		return
	end
	if L.draculaHighlights[model] then
		return
	end
	local hl = New("Highlight", { FillColor = c3rgb(255, 50, 50), OutlineColor = c3rgb(255, 50, 50), FillTransparency = 0.7,
		OutlineTransparency = 1, DepthMode = Enum.HighlightDepthMode.AlwaysOnTop, Adornee = model
	}, model)
	L.draculaHighlights[model] = hl
	local modelValRef = model.PrimaryPart or model:FindFirstChild("HumanoidRootPart")
	local tmp26 = modelValRef or model:FindFirstChild("Head")
	local attachPart = tmp26
	if tmp26 then
		local tag = New("BillboardGui", { Name = "DraculaTag", Size = UDim2.new(0, 120, 0, 30), StudsOffset = v3new(0, 3, 0),
			AlwaysOnTop = true, Adornee = attachPart
		}, L.getESPTagHolder() or model)
		New("TextLabel", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1,
			Text = TranslateText("\u{5FB7}\u{53E4}\u{62C9}"), TextColor3 = c3rgb(255, 50, 50),
			TextTransparency = 0.3, Font = Enum.Font.GothamBold, TextSize = 14, TextStrokeTransparency = 0.5,
			TextStrokeColor3 = c3rgb(0, 0, 0)
		}, tag)
		L.draculaTags[model] = tag
	end
end
function L.updateDraculaHighlight()
	if not L.draculaHighlightEnabled then
		L.clearDraculaHighlights()
		return
	end
	for model, hl in L.draculaHighlights do
		if not model.Parent then
			hl:Destroy()
			L.draculaHighlights[model] = nil
		end
	end
	for model, tag in L.draculaTags do
		if not model.Parent then
			tag:Destroy()
			L.draculaTags[model] = nil
		end
	end
	local dracula = L.getDraculaModel()
	if dracula then
		L.createDraculaHighlight(dracula)
	end
end
function L.startDraculaListener()
	if L.draculaDescendantConn then
		return
	end
	L.draculaDescendantConn = L.track(workspace.DescendantAdded:Connect(function(inst)
		if L.draculaHighlightEnabled and inst:IsA("Model") and inst.Name == "Dracula" then
			task.spawn(function()
				task.wait()
				L.createDraculaHighlight(inst)
			end)
		end
	end))
end
function L.stopDraculaListener()
	if L.draculaDescendantConn then
		L.draculaDescendantConn:Disconnect()
		L.draculaDescendantConn = nil
	end
end
function L.toggleDraculaHighlight(state)
	L.draculaHighlightEnabled = state
	if state then
		L.updateDraculaHighlight()
		L.startDraculaListener()
	else
		L.clearDraculaHighlights()
		L.stopDraculaListener()
	end
end
L.zombieEspEnabled = { Axe = false, Eye = false, Sword = false, Barrel = false, FTorso = false, Normal = false,
	Headless = false, Runner = false, Sapper = false
}
L.zombieEspHideText = false
L.zombieEspColor = L.zombieEspColor or {}
L.zombieEspFillTransparency = L.zombieEspFillTransparency or {}
L.zombieEspOutlineTransparency = L.zombieEspOutlineTransparency or {}
L.zombieEffects = {}


L._zombieTypeKeyCache = setmetatable({}, { __mode = "k" })
local function computeZombieTypeKey(zombie)
	local real = zombie
	local orig = zombie:FindFirstChild("Orig")
	if orig and orig:IsA("ObjectValue") and orig.Value and orig.Value.Parent then
		real = orig.Value
	end



	local agent = real:FindFirstChild("Agent")
	local attrType = real:GetAttribute("Type")
	if type(attrType) ~= "string" and agent and typeof(agent.GetAttribute) == "function" then
		attrType = agent:GetAttribute("Type")
	end
	attrType = type(attrType) == "string" and string.lower(attrType) or nil
	if attrType == "barrel" or real:FindFirstChild("Barrel", true) then
		return "Barrel"
	end
	if attrType == "igniter"
		or real:FindFirstChild("Whale Oil Lantern", true) or real:FindFirstChild("Igniter", true) then
		return "FTorso"
	end
	if attrType == "fast" then
		return "Runner"
	end
	if attrType == "sapper" then
		return "Sapper"
	end
	if attrType == "cuirassier" then
		return "Sword"
	end
	if real:FindFirstChild("Sword", true) then
		return "Sword"
	end
	local hasAxe = real:FindFirstChild("Axe", true) ~= nil
	local hasEye = real:FindFirstChild("Eye", true) ~= nil
	local hasHead = real:FindFirstChild("Head", true) ~= nil
	if hasAxe and hasHead then
		return "Axe"
	end
	if hasEye and not hasAxe and hasHead then
		return "Eye"
	end
	if real.Name == "HeadlessHorseman" or not hasHead then
		return "Headless"
	end
	return "Normal"
end
function L.getZombieTypeKey(zombie)
	local cached = L._zombieTypeKeyCache[zombie]
	local now = tick_()
	if cached and now - cached.t < 0.3 then
		return cached.v
	end
	local key = computeZombieTypeKey(zombie)
	L._zombieTypeKeyCache[zombie] = { t = now, v = key }
	return key
end
function L.createTag(zombie, typeKey)
	local config = L.ZOMBIE_TYPES[typeKey]
	if not config then
		return nil, nil
	end
	local tmp27 = zombie:FindFirstChild("HumanoidRootPart") or zombie:FindFirstChild("Torso")
	local tmp28 = tmp27 or zombie:FindFirstChild("UpperTorso")
	local sc3S2ValLocal = tmp28 or zombie:FindFirstChild("Head")
	local attachPart = sc3S2ValLocal
	if not sc3S2ValLocal then
		return nil, nil
	end
	local tag = New("BillboardGui", { Size = UDim2.new(0, 200, 0, 50), StudsOffset = v3new(0, 0, 0), AlwaysOnTop = true,
		Adornee = attachPart
	}, L.getESPTagHolder() or zombie)
	local label = New("TextLabel", { Size = UDim2.new(0, 200, 0, 50), BackgroundTransparency = 1, Text = TranslateText(config.name),
		TextColor3 = config.highlightColor, TextTransparency = L.zombieEspHideText and 1 or 0.3, TextWrap = true, TextWrapped = true,
		RichText = true, Font = Enum.Font.GothamBold, TextSize = 14, TextStrokeTransparency = 0.5,
		TextStrokeColor3 = c3rgb(0, 0, 0)
	}, tag)
	return tag, label
end
L._zombieHLPool = L._zombieHLPool or {}
do
	local tmp29 = L._zombieHLFolder or Instance.new("Folder")
	L._zombieHLFolder = tmp29
end
if not L._zombieHLFolder.Parent then
	L._zombieHLFolder.Name = "_SkinHub_ZombieHL"
	L._zombieHLFolder.Parent = workspace
end
table.insert(L._unloadHandlers, function()
	L.clearAllZombieEffects()
	L.clearBotESP()
	for _, hl in L._zombieHLPool do
		pcall(function()
			hl:Destroy()
		end)
	end
	table.clear(L._zombieHLPool)
	pcall(function()
		L._zombieHLFolder:Destroy()
	end)
	L._zombieHLFolder = nil
	pcall(function()
		if L.SilentAim then
			if L.SilentAim.fovCircleConn then
				L.SilentAim.fovCircleConn:Disconnect()
				L.SilentAim.fovCircleConn = nil
			end
			if L.SilentAim.fovCircleDrawing then
				L.SilentAim.fovCircleDrawing:Remove()
				L.SilentAim.fovCircleDrawing = nil
			end
		end
	end)
end)
function L.createHighlight(zombie, color, fillTrans, outlineTrans)
	local hl = table.remove(L._zombieHLPool)
	if not hl then
		hl = Instance.new("Highlight")
		hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		hl.Parent = L._zombieHLFolder
	end
	local fill = fillTrans or 0.7
	local outline = outlineTrans or 0.7
	hl.FillColor = color
	hl.FillTransparency = fill
	hl.OutlineColor = color
	hl.OutlineTransparency = outline
	hl.Adornee = zombie
	hl.Enabled = true
	return hl
end
function L.removeZombieEffects(zombie)
	local effects = L.zombieEffects[zombie]
	if effects then
		if effects.tag then
			effects.tag:Destroy()
		end
		if effects.highlight then
			effects.highlight.Adornee = nil
			effects.highlight.Enabled = false
			table.insert(L._zombieHLPool, effects.highlight)
		end
		L.zombieEffects[zombie] = nil
	end
end
function L.clearAllZombieEffects()
	for zombie in L.zombieEffects do
		L.removeZombieEffects(zombie)
	end
end
L.zombieModelBuffer = {}
function L.collectZombieModels()
	local models = L.zombieModelBuffer
	table.clear(models)

	L.ZombieWatch.start()
	for _, z in L.ZombieWatch.getAll() do
		if z.Parent and z.Name:find("Zombie", 1, true) then
			models[#models + 1] = z
		end
	end
	return models
end
L.botEspEnabled = false
L.botEspInstances = {}
L.botEspThread = nil
L.BOT_ESP_COLOR = c3rgb(0, 100, 255)
local function collectBotModels()
	local out = {}
	local bots = workspace:FindFirstChild("Bots")
	if not bots then
		return out
	end
	for _, m in bots:GetChildren() do
		if m:IsA("Model") and (m:FindFirstChild("HumanoidRootPart") or m:FindFirstChild("Torso") or m:FindFirstChild("Head")) then
			out[#out + 1] = m
		end
	end
	return out
end
function L.updateBotESP()
	if not L.botEspEnabled then
		return
	end
	local alive = {}
	for _, m in collectBotModels() do
		alive[m] = true
		if not L.botEspInstances[m] then
			L.botEspInstances[m] = L.createHighlight(m, L.BOT_ESP_COLOR, 0.7, 0.7)
		end
	end
	for m, hl in L.botEspInstances do
		if not alive[m] then
			hl.Adornee = nil
			hl.Enabled = false
			table.insert(L._zombieHLPool, hl)
			L.botEspInstances[m] = nil
		end
	end
end
function L.startBotEspRefresh()
	if L.botEspThread then
		return
	end
	L.botEspThread = task.spawn(function()
		while L.botEspEnabled do
			task.wait(0.2)
			L.updateBotESP()
		end
		L.botEspThread = nil
	end)
end
function L.stopBotEspRefresh()
	if L.botEspThread then
		task.cancel(L.botEspThread)
		L.botEspThread = nil
	end
end
function L.clearBotESP()
	for _, hl in L.botEspInstances do
		hl.Adornee = nil
		hl.Enabled = false
		table.insert(L._zombieHLPool, hl)
	end
	table.clear(L.botEspInstances)
end
function L.createEspVisual(obj, name, color, text, adorneeOverride, opts)
	local adornee = adorneeOverride or (obj:IsA("BasePart") and obj
		or obj:FindFirstChildWhichIsA("BasePart", true))
	if not adornee then
		return nil, nil, nil
	end
	opts = opts or {}
	local highlight = New("Highlight", { Name = name .. "Highlight", FillColor = opts.fillColor or color,
		OutlineColor = opts.outlineColor or Color3.new(1, 1, 1),
		FillTransparency = opts.fillTransparency or 0.5, OutlineTransparency = opts.outlineTransparency or 0.15,
		DepthMode = Enum.HighlightDepthMode.AlwaysOnTop, Adornee = obj
	}, obj)
	local billboard = New("BillboardGui", { Name = name .. "Tag", Size = UDim2.new(0, 100, 0, 24),
		AlwaysOnTop = true, Adornee = adornee, MaxDistance = opts.maxDistance or 1000
	}, adornee)
	local label = New("TextLabel", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1,
		Text = TranslateText(text), TextColor3 = color, Font = Enum.Font.GothamBold,
		TextSize = opts.textSize or 14, TextTransparency = opts.textTransparency or 0,
		TextStrokeTransparency = 0.3, TextStrokeColor3 = Color3.new(0, 0, 0)
	}, billboard)
	return highlight, billboard, label
end
function L.getEspTargets()
	return { Zombies = L.collectZombieModels(), Players = Players:GetPlayers() }
end
function L.updateZombieESP()
	local anyEnabled = false
	for _, v in L.zombieEspEnabled do
		if v then
			anyEnabled = true
			break
		end
	end
	if not anyEnabled then
		L.clearAllZombieEffects()
		return
	end
	local char = LocalPlayer.Character
	local tmp30 = char and char:FindFirstChild("HumanoidRootPart")
	local rootPart = tmp30
	local sc4RefLocal = tmp30 and rootPart.Position
	local playerPos = sc4RefLocal
	local camera = workspace.CurrentCamera
	if not sc4RefLocal or not camera then
		L.clearAllZombieEffects()
		return
	end
	for zombie in L.zombieEffects do
		if not zombie.Parent then
			L.removeZombieEffects(zombie)
		end
	end
	for _, zombie in L.collectZombieModels() do
		local tmp31 = zombie:FindFirstChild("HumanoidRootPart") or zombie:FindFirstChild("Head")
		local sc6S1ValRef = tmp31 or zombie:FindFirstChild("Torso")
		local root = sc6S1ValRef
		if not sc6S1ValRef then
			continue
		end
		local typeKey
		local position = root.Position
		if (position - playerPos).Magnitude <= L.ZOMBIE_ESP_RANGE then
			local key = L.getZombieTypeKey(zombie)
			if L.zombieEspEnabled[key] then
				local _, onScreen = camera:WorldToViewportPoint(position)
				if onScreen then
					typeKey = key
				end
			end
		end
		if not typeKey then
			if L.zombieEffects[zombie] then
				L.removeZombieEffects(zombie)
			end
		elseif not L.zombieEffects[zombie] or L.zombieEffects[zombie].typeKey ~= typeKey then
			if L.zombieEffects[zombie] then
				L.removeZombieEffects(zombie)
			end
			local config = L.ZOMBIE_TYPES[typeKey]
			local tag, label = L.createTag(zombie, typeKey)
			local hlColor = L.zombieEspColor[typeKey] or config.highlightColor
			local hlFill = L.zombieEspFillTransparency[typeKey] or 0.7
			local hlOutline = L.zombieEspOutlineTransparency[typeKey] or 0.7
			local highlight = L.createHighlight(zombie, hlColor, hlFill, hlOutline)
			L.zombieEffects[zombie] = { tag = tag, label = label, highlight = highlight, typeKey = typeKey,
				displayName = TranslateText(config.name)
			}
		else
			local config = L.ZOMBIE_TYPES[typeKey]
			local existing = L.zombieEffects[zombie]
			local hlColor = L.zombieEspColor[typeKey] or config.highlightColor
			local hlFill = L.zombieEspFillTransparency[typeKey] or 0.7
			local hlOutline = L.zombieEspOutlineTransparency[typeKey] or 0.7
			local hl = existing.highlight
			if hl then
				hl.FillColor = hlColor
				hl.OutlineColor = hlColor
				hl.FillTransparency = hlFill
				hl.OutlineTransparency = hlOutline
			end
		end
	end
end
function L.updateZombieLabels()
	if L.zombieEspHideText then
		for _, effects in L.zombieEffects do
			if effects.label then
				effects.label.TextTransparency = 1
			end
		end
		return
	end
	local char = LocalPlayer.Character
	local tmp32 = char and char:FindFirstChild("HumanoidRootPart")
	local myRoot = tmp32
	if not tmp32 then
		return
	end
	local myPos = myRoot.Position
	for zombie, effects in L.zombieEffects do
		local label = effects.label
		if not label or not zombie.Parent then
			continue
		end
		local hrp = effects.labelRoot
		if not hrp or hrp.Parent ~= zombie then
			local tmp33 = zombie:FindFirstChild("HumanoidRootPart") or zombie:FindFirstChild("Torso")
			local sc7S1ValVal = tmp33 or zombie:FindFirstChild("Head")
			hrp = sc7S1ValVal
			effects.labelRoot = sc7S1ValVal
			if not sc7S1ValVal then
				continue
			end
		end
		local dist = mathFloor((hrp.Position - myPos).Magnitude)
		if effects.lastDist ~= dist then
			effects.lastDist = dist
			effects.lastText = strFormat('%s\n<font size="%d">[%d]</font>', effects.displayName, 11, dist)
		end
		if label.Text ~= effects.lastText then
			label.Text = effects.lastText
		end
	end
end
L.lastZombieESPUpdate = 0
L.lastZombieLabelUpdate = 0
L.espCostAvg = 0.005
L.espUpdateInterval = 0.2
L.zombieESPHeartbeatConn = nil
function L.refreshZombieESP()
	local any = false
	for _, v in L.zombieEspEnabled do
		if v then
			any = true
			break
		end
	end
	if any then
		L.startZombieESPHeartbeat()
		L.updateZombieESP()
	else
		L.stopZombieESPHeartbeat()
	end
end
function L.startZombieESPHeartbeat()
	if L.zombieESPHeartbeatConn then
		return
	end
	L.zombieESPHeartbeatConn = L.track(RunService.Heartbeat:Connect(function()
		if L.Unloaded then
			return
		end
		local now = tick_()
		if now - L.lastZombieESPUpdate >= L.espUpdateInterval then
			local t0 = os.clock()
			L.lastZombieESPUpdate = now
			L.updateZombieESP()


			local cost = os.clock() - t0
			L.espCostAvg = L.espCostAvg * 0.8 + cost * 0.2
			L.espUpdateInterval = mathClamp(L.espCostAvg * 4, 0.05, 0.2)
		end
		if now - L.lastZombieLabelUpdate >= 0.05 then
			L.lastZombieLabelUpdate = now
			L.updateZombieLabels()
		end
	end))
end
function L.stopZombieESPHeartbeat()
	if L.zombieESPHeartbeatConn then
		L.zombieESPHeartbeatConn:Disconnect()
		L.zombieESPHeartbeatConn = nil
	end
	L.clearAllZombieEffects()
end
L.onCharacterAdded(function()
	task.wait(0.5)
	L.updateZombieESP()
end)
L.CoordSpeed = { Enabled = false, Speed = 16, Connection = nil }
do
	local function startCoordSpeed()
		if L.CoordSpeed.Connection then
			return
		end
		L.CoordSpeed.Connection = L.track(RunService.Heartbeat:Connect(function(dt)
			if not L.CoordSpeed.Enabled then
				return
			end
			local char = LocalPlayer.Character
			if not char then
				return
			end
			local hrp = char:FindFirstChild("HumanoidRootPart")
			local hum = char:FindFirstChild("Humanoid")
			if not hrp or not hum then
				return
			end
			local moveDir = hum.MoveDirection
			if moveDir.Magnitude > 0 then
				hrp.CFrame = hrp.CFrame + moveDir.Unit * L.CoordSpeed.Speed * dt
			end
		end))
	end
	local function stopCoordSpeed()
		if L.CoordSpeed.Connection then
			L.CoordSpeed.Connection:Disconnect()
			L.CoordSpeed.Connection = nil
		end
	end
	LeftGroup:AddCheckbox("CoordSpeedToggle", { Text = "\u{542F}\u{7528}\u{5750}\u{6807}\u{52A0}\u{901F}", Default = false,
		["Callback"] = function(Value)
			L.CoordSpeed.Enabled = Value
			if Value then
				startCoordSpeed()
			else
				stopCoordSpeed()
			end
		end
	})
end
FeatureSlider(LeftGroup, "CoordSpeedToggle", "CoordSpeedSlider", { Text = "\u{5750}\u{6807}\u{52A0}\u{901F}\u{901F}\u{5EA6}", Default = 16, Min = 1, Max = 150,
	Rounding = 0, Suffix = " \u{901F}\u{5EA6}",
	["Callback"] = function(Value)
		L.CoordSpeed.Speed = Value
	end
})
local speedEnabled = false
local desiredSpeed = 25
local speedHeartbeatConn
local speedHumPropConns = {}
local lastHasteApply = 0
local cachedControllers
local function safeSetWalk(hum, sp)
	if hum and hum.Parent and hum.WalkSpeed ~= sp then
		pcall(function()
			hum.WalkSpeed = sp
		end)
	end
end
local function onWalkSpeedChanged(hum)
	return L.track(hum:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
		if speedEnabled and hum.WalkSpeed ~= desiredSpeed then
			safeSetWalk(hum, desiredSpeed)
		end
	end))
end
function L.applyHasteModifier(hum)
	if typeof(filtergc) ~= "function" then
		return
	end
	if not hum or not hum.Parent then
		return
	end
	pcall(function()
		if not cachedControllers then
			cachedControllers = filtergc("table", { Keys = { "AddModifier", "RemoveModifier", "SortPriorities" } }, false)
		end
		for _, sc in cachedControllers do
			if sc.humanoid == hum then
				pcall(function()
					sc.AddModifier("Haste", 70, 100)
				end)
				break
			end
		end
	end)
end
function L.removeHasteModifier()
	if typeof(filtergc) ~= "function" then
		return
	end
	pcall(function()
		if not cachedControllers then
			return
		end
		for _, sc in cachedControllers do
			pcall(function()
				sc.RemoveModifier("Haste")
			end)
		end
		cachedControllers = nil
	end)
end
local function attachToCharacter(char)
	if not char then
		return
	end
	local hum = char:FindFirstChildOfClass("Humanoid")
	if hum then
		if speedHumPropConns[hum] then
			speedHumPropConns[hum]:Disconnect()
		end
		speedHumPropConns[hum] = onWalkSpeedChanged(hum)
		safeSetWalk(hum, desiredSpeed)
		L.applyHasteModifier(hum)
		lastHasteApply = tick_()
	end
end
local function startSpeedLoop()
	if speedHeartbeatConn then
		return
	end
	speedHeartbeatConn = L.track(RunService.Heartbeat:Connect(function()
		if not speedEnabled then
			return
		end
		local char = LocalPlayer.Character
		if not char then
			return
		end
		local hum = char:FindFirstChildOfClass("Humanoid")
		if not hum then
			return
		end
		if hum.WalkSpeed ~= desiredSpeed then
			safeSetWalk(hum, desiredSpeed)
		end
		local now = tick_()
		if now - lastHasteApply > 5 then
			lastHasteApply = now
			L.applyHasteModifier(hum)
		end
		if not speedHumPropConns[hum] then
			speedHumPropConns[hum] = onWalkSpeedChanged(hum)
		end
		for h, c in speedHumPropConns do
			if h.Parent == nil then
				pcall(function()
					c:Disconnect()
				end)
				speedHumPropConns[h] = nil
			end
		end
	end))
end
local function stopSpeedLoop()
	L.removeHasteModifier()
	lastHasteApply = 0
	if speedHeartbeatConn then
		speedHeartbeatConn:Disconnect()
		speedHeartbeatConn = nil
	end
	for _, conn in speedHumPropConns do
		pcall(function()
			conn:Disconnect()
		end)
	end
	speedHumPropConns = {}
	local char = LocalPlayer.Character
	if char then
		local hum = char:FindFirstChildOfClass("Humanoid")
		if hum then
			safeSetWalk(hum, 16)
		end
	end
end
local function setWalkSpeedEnabled(state)
	speedEnabled = state
	if state then
		startSpeedLoop()
		if LocalPlayer.Character then
			attachToCharacter(LocalPlayer.Character)
		end
	else
		stopSpeedLoop()
	end
end
local function setWalkSpeedValue(speed)
	desiredSpeed = mathClamp(speed, 16, 55)
	if speedEnabled then
		local char = LocalPlayer.Character
		if char then
			local hum = char:FindFirstChildOfClass("Humanoid")
			if hum then
				safeSetWalk(hum, desiredSpeed)
			end
		end
	end
end
L.onCharacterAdded(function(char)
	if speedEnabled then
		task.wait(0.1)
		attachToCharacter(char)
	end
end)
LeftGroup:AddCheckbox("SpeedToggle", { Text = "\u{542F}\u{7528}\u{901F}\u{5EA6}\u{8C03}\u{6574}", Default = false,
	["Callback"] = function(Value)
		setWalkSpeedEnabled(Value)
	end
})
FeatureSlider(LeftGroup, "SpeedToggle", "SpeedSlider", { Text = "\u{73A9}\u{5BB6}\u{901F}\u{5EA6}", Default = 25, Min = 16, Max = 55, Rounding = 0,
	Suffix = " \u{901F}\u{5EA6}",
	["Callback"] = function(Value)
		setWalkSpeedValue(Value)
	end
})
L.AutoFace = { Enabled = false, Range = 17, SkipBarrel = false, Connection = nil }
local function getNearestZombie()
	local char = LocalPlayer.Character
	if not char then
		return nil
	end
	local root = char:FindFirstChild("HumanoidRootPart")
	if not root then
		return nil
	end
	local zombies = workspace:FindFirstChild("Zombies")
	if not zombies then
		return nil
	end
	local best, bestDist = nil, mathHuge
	for _, z in zombies:GetChildren() do
		if z:IsA("Model") and z:FindFirstChild("HumanoidRootPart") then
			if L.AutoFace.SkipBarrel and (z:GetAttribute("Type") == "Barrel" or z:FindFirstChild("Barrel")) then
				continue
			end
			local state = z:FindFirstChild("State")
			if state and state.Value == "Spawn" then
				continue
			end
			local dist = (z.HumanoidRootPart.Position - root.Position).Magnitude
			if dist <= L.AutoFace.Range and dist < bestDist then
				bestDist = dist
				best = z
			end
		end
	end
	return best
end
local function autoFaceLoop()
	while L.AutoFace.Enabled do
		local target = getNearestZombie()
		if target then
			local char = LocalPlayer.Character
			if char then
				local root = char:FindFirstChild("HumanoidRootPart")
				local hum = char:FindFirstChildOfClass("Humanoid")
				if root and hum then
					local wasRotate = hum.AutoRotate
					hum.AutoRotate = false
					local targetPos = target.HumanoidRootPart.Position
					root.CFrame = CFrame.lookAt(root.Position, v3new(targetPos.X, root.Position.Y, targetPos.Z))
					hum.AutoRotate = wasRotate
				end
			end
		end
		task.wait(0.1)
	end
end
LeftGroup:AddCheckbox("AutoFaceToggle", { Text = "\u{81EA}\u{52A8}\u{8F6C}\u{5411}", Default = false,
	["Callback"] = function(Value)
		L.AutoFace.Enabled = Value
		if Value then
			if L.AutoFace.Connection then
				task.cancel(L.AutoFace.Connection)
			end
			L.AutoFace.Connection = task.spawn(autoFaceLoop)
		elseif L.AutoFace.Connection then
			task.cancel(L.AutoFace.Connection)
			L.AutoFace.Connection = nil
		end
	end
})
FeatureSlider(LeftGroup, "AutoFaceToggle", "AutoFaceRange", { Text = "\u{81EA}\u{52A8}\u{8F6C}\u{5411}\u{8303}\u{56F4}", Default = 17, Min = 5, Max = 30,
	Rounding = 0, Suffix = " \u{683C}",
	["Callback"] = function(Value)
		L.AutoFace.Range = Value
	end
})
LeftGroup:AddCheckbox("SkipBarrelToggle", { Text = "\u{8DF3}\u{8FC7}\u{81EA}\u{7206}\u{50F5}\u{5C38}", Default = false,
	["Callback"] = function(Value)
		L.AutoFace.SkipBarrel = Value
	end
})
L.GroundJump = { Enabled = false, Power = 60, JumpReqConn = nil }
local function onGroundJumpRequest()
	if not L.GroundJump.Enabled then
		return
	end
	local char = LocalPlayer.Character
	if not char then
		return
	end
	local hum = char:FindFirstChildOfClass("Humanoid")
	local hrp = char:FindFirstChild("HumanoidRootPart")
	if hum and hrp and hum.FloorMaterial ~= Enum.Material.Air then
		hrp.AssemblyLinearVelocity = v3new(hrp.AssemblyLinearVelocity.X, L.GroundJump.Power, hrp.AssemblyLinearVelocity.Z)
		hum:ChangeState(Enum.HumanoidStateType.Jumping)
	end
end
local function setupGroundJump()
	if L.GroundJump.Enabled then
		if not L.GroundJump.JumpReqConn then
			L.GroundJump.JumpReqConn = L.track(UserInputService.JumpRequest:Connect(onGroundJumpRequest))
		end
	elseif L.GroundJump.JumpReqConn then
		L.GroundJump.JumpReqConn:Disconnect()
		L.GroundJump.JumpReqConn = nil
	end
end
LeftGroup:AddCheckbox("GroundJumpToggle", { Text = "\u{63A7}\u{5236}\u{73A9}\u{5BB6}\u{8DF3}\u{8DC3}\u{9AD8}\u{5EA6}", Default = false,
	["Callback"] = function(Value)
		L.GroundJump.Enabled = Value
		setupGroundJump()
	end
})
FeatureSlider(LeftGroup, "GroundJumpToggle", "GroundJumpSlider", { Text = "\u{8DF3}\u{8DC3}\u{9AD8}\u{5EA6}", Default = 60, Min = 30, Max = 95, Rounding = 0,
	Suffix = " \u{9AD8}\u{5EA6}",
	["Callback"] = function(Value)
		L.GroundJump.Power = Value
	end
})
L.AutoJump = { Enabled = false, Height = 60, Connection = nil }
local function autoJumpLoop()
	if L.AutoJump.Connection then
		L.AutoJump.Connection:Disconnect()
	end
	L.AutoJump.Connection = L.track(RunService.Heartbeat:Connect(function()
		if not L.AutoJump.Enabled then
			return
		end
		local char = LocalPlayer.Character
		if not char then
			return
		end
		local hum = char:FindFirstChildOfClass("Humanoid")
		local hrp = char:FindFirstChild("HumanoidRootPart")
		if hum and hrp and hum.FloorMaterial ~= Enum.Material.Air then
			hum:ChangeState(Enum.HumanoidStateType.Jumping)
			hrp.AssemblyLinearVelocity = v3new(hrp.AssemblyLinearVelocity.X, L.AutoJump.Height, hrp.AssemblyLinearVelocity.Z)
		end
	end))
end
LeftGroup:AddCheckbox("AutoJumpToggle", { Text = "\u{81EA}\u{52A8}\u{8DF3}\u{8DC3}", Default = false,
	["Callback"] = function(Value)
		L.AutoJump.Enabled = Value
		if Value then
			autoJumpLoop()
		elseif L.AutoJump.Connection then
			L.AutoJump.Connection:Disconnect()
			L.AutoJump.Connection = nil
		end
	end
})
FeatureSlider(LeftGroup, "AutoJumpToggle", "AutoJumpHeight", { Text = "\u{81EA}\u{52A8}\u{8DF3}\u{8DC3}\u{9AD8}\u{5EA6}", Default = 60, Min = 30, Max = 60,
	Rounding = 0, Suffix = " \u{9AD8}\u{5EA6}",
	["Callback"] = function(Value)
		L.AutoJump.Height = Value
	end
})
L.JumpMod = { Enabled = false, Height = 60, Cooldown = 0.6, LastJump = 0, AntiFallConn = nil, JumpReqConn = nil }
local function antiFallLoop()
	if L.JumpMod.AntiFallConn then
		return
	end
	local fallStartY, lastY = nil, nil
	L.JumpMod.AntiFallConn = L.track(RunService.Heartbeat:Connect(function()
		if not L.JumpMod.Enabled then
			return
		end
		local char = LocalPlayer.Character
		if not char then
			return
		end
		local hrp = char:FindFirstChild("HumanoidRootPart")
		local hum = char:FindFirstChildOfClass("Humanoid")
		if not hrp or not hum then
			fallStartY, lastY = nil, nil
			return
		end
		local humState = hum:GetState()
		local y = hrp.Position.Y
		if lastY ~= nil and y >= lastY - 0.05 then
			fallStartY = nil
		elseif not fallStartY then
			fallStartY = y
		end
		lastY = y
		if humState ~= Enum.HumanoidStateType.FallingDown and humState ~= Enum.HumanoidStateType.Ragdoll
			and humState ~= Enum.HumanoidStateType.GettingUp and humState ~= Enum.HumanoidStateType.Physics then
			if fallStartY and fallStartY - y >= 2 then
				hum:ChangeState(Enum.HumanoidStateType.Climbing)
			end
		end
		local userStates
		do
			local wsPlayers = workspace:FindFirstChild("Players")
			local folder = wsPlayers and wsPlayers:FindFirstChild(LocalPlayer.Name)
			userStates = folder and folder:FindFirstChild("UserStates")
		end
		if userStates then
			local broken = userStates:FindFirstChild("BrokenLegs")
			if broken then
				broken.Value = false
			end
		end
	end))
end
local function onJumpModRequest()
	if not L.JumpMod.Enabled then
		return
	end
	local char = LocalPlayer.Character
	if not char then
		return
	end
	local hum = char:FindFirstChildOfClass("Humanoid")
	local hrp = char:FindFirstChild("HumanoidRootPart")
	if hum and hrp and tick_() - L.JumpMod.LastJump >= L.JumpMod.Cooldown then
		L.JumpMod.LastJump = tick_()
		hum:ChangeState(Enum.HumanoidStateType.Jumping)
		hrp.AssemblyLinearVelocity = v3new(hrp.AssemblyLinearVelocity.X, L.JumpMod.Height, hrp.AssemblyLinearVelocity.Z)
	end
end
local function setupJumpMod()
	if L.JumpMod.Enabled then
		if not L.JumpMod.JumpReqConn then
			L.JumpMod.JumpReqConn = L.track(UserInputService.JumpRequest:Connect(onJumpModRequest))
		end
		antiFallLoop()
	else
		if L.JumpMod.JumpReqConn then
			L.JumpMod.JumpReqConn:Disconnect()
			L.JumpMod.JumpReqConn = nil
		end
		if L.JumpMod.AntiFallConn then
			L.JumpMod.AntiFallConn:Disconnect()
			L.JumpMod.AntiFallConn = nil
		end
		local char = LocalPlayer.Character
		if char then
			local animate = char:FindFirstChild("Animate")
			if animate then
				animate.Parent = char
			end
		end
	end
end
LeftGroup:AddCheckbox("JumpModToggle", { Text = "\u{65E0}\u{9650}\u{8FDE}\u{8DF3}\u{FF08}\u{542B}\u{9632}\u{9AA8}\u{6298}\u{FF09}",
	Default = false,
	["Callback"] = function(Value)
		L.JumpMod.Enabled = Value
		setupJumpMod()
	end
})
FeatureSlider(LeftGroup, "JumpModToggle", "JumpModHeight", { Text = "\u{8DF3}\u{8DC3}\u{9AD8}\u{5EA6}", Default = 60, Min = 30, Max = 90, Rounding = 0,
	Suffix = " \u{9AD8}\u{5EA6}",
	["Callback"] = function(Value)
		L.JumpMod.Height = Value
	end
})
L.NoSlow = { Enabled = false, StepConn = nil, CharAddedConn = nil, SpeedConn = nil }
local function noSlowApply()
	local char = LocalPlayer.Character
	if not char then
		return
	end
	local hum = char:FindFirstChildOfClass("Humanoid")
	local root = char:FindFirstChild("HumanoidRootPart")
	local states = char:FindFirstChild("UserStates")
	local mods = states and states:FindFirstChild("SpeedModifiers")
	if mods then
		for _, m in mods:GetChildren() do
			if m:IsA("NumberValue") and type(m.Value) == "number" and m.Value < 16 then
				m:Destroy()
			end
		end
	end
	if hum and hum.WalkSpeed < 16 then
		hum.WalkSpeed = 16
	end
	if hum then
		local conn = L.NoSlow.SpeedConn
		if not conn then
			conn = L.track(hum:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
				if L.NoSlow.Enabled and hum.WalkSpeed < 16 then
					hum.WalkSpeed = 16
				end
			end))
			L.NoSlow.SpeedConn = conn
		end
	end
	if root then
		for _, c in root:GetChildren() do
			if c:IsA("LinearVelocity") then
				c.Enabled = false
				c.VectorVelocity = v3new(0, 0, 0)
			elseif c:IsA("AlignOrientation") and c.Name == "KillGyro" then
				c.Enabled = false
			end
		end
	end
end
local function setupNoSlow()
	if L.NoSlow.Enabled then
		if not L.NoSlow.StepConn then
			L.NoSlow.StepConn = L.track(RunService.RenderStepped:Connect(noSlowApply))
		end
		local char = LocalPlayer.Character
		if char then
			noSlowApply()
		end
		if not L.NoSlow.CharAddedConn then
			L.NoSlow.CharAddedConn = L.onCharacterAdded(function()
				task.wait(0.5)
				setupNoSlow()
			end)
		end
	else
		if L.NoSlow.StepConn then
			L.NoSlow.StepConn:Disconnect()
			L.NoSlow.StepConn = nil
		end
		if L.NoSlow.SpeedConn then
			L.NoSlow.SpeedConn:Disconnect()
			L.NoSlow.SpeedConn = nil
		end
		if L.NoSlow.CharAddedConn then
			L.NoSlow.CharAddedConn()
			L.NoSlow.CharAddedConn = nil
		end
	end
end
LeftGroup:AddCheckbox("NoSlowToggle", { Text = "\u{65E0}\u{51CF}\u{901F}", Default = false,
	["Callback"] = function(Value)
		L.NoSlow.Enabled = Value
		setupNoSlow()
	end
})
L.NoFall = { Enabled = false, Connection = nil, StateManager = nil }
local FALL_STATES = { "LightLandStun", "LandHardStun" }
local FALL_MODIFIERS = { "LightStumble", "FallenStumble" }
local function resolveFallStateManager()
	L.NoFall.StateManager = L.getStateManager()
	return L.NoFall.StateManager
end
local function noFallLoop()
	while L.NoFall.Enabled do
		local char = LocalPlayer.Character
		if char then
			local health = char:FindFirstChild("Health")
			if health then
				local force = health:FindFirstChild("ForceSelfDamage")
				if force then
					pcall(function()
						force:FireServer(0)
					end)
				end
			end
			local manager = resolveFallStateManager()
			if manager then
				for _, name in FALL_STATES do
					pcall(function() manager:RemoveState(name) end)
				end
				local controller = manager.SpeedController
				for _, name in FALL_MODIFIERS do
					if type(controller) == "table" and type(controller.RemoveModifier) == "function" then
						pcall(function() controller:RemoveModifier(name) end)
					end
				end
			end
			local wsPlayers = workspace:FindFirstChild("Players")
			local mine = wsPlayers and wsPlayers:FindFirstChild(LocalPlayer.Name)
			local userStates = mine and mine:FindFirstChild("UserStates")
				or char:FindFirstChild("UserStates")
			if userStates then
				local broken = userStates:FindFirstChild("BrokenLegs")
				if broken and broken.Value then
					broken.Value = false
				end
				local speedMods = userStates:FindFirstChild("SpeedModifiers")
				if speedMods then
					for _, name in FALL_MODIFIERS do
						local mod = speedMods:FindFirstChild(name)
						if mod then
							pcall(function() mod:Destroy() end)
						end
					end
				end
			end
			local hum = char:FindFirstChildOfClass("Humanoid")
			if hum then
				local state = hum:GetState()
				if state == Enum.HumanoidStateType.FallingDown or state == Enum.HumanoidStateType.Ragdoll then
					pcall(function() hum:ChangeState(Enum.HumanoidStateType.GettingUp) end)
				end
			end
		end
		task.wait(0.15)
	end
end
LeftGroup:AddCheckbox("NoFallToggle", { Text = "\u{79FB}\u{9664}\u{6454}\u{4F24}", Default = false,
	["Callback"] = function(Value)
		L.NoFall.Enabled = Value
		if Value then
			L.NoFall.StateManager = nil
			resolveFallStateManager()
			if L.NoFall.Connection then
				task.cancel(L.NoFall.Connection)
			end
			L.NoFall.Connection = task.spawn(noFallLoop)
		elseif L.NoFall.Connection then
			task.cancel(L.NoFall.Connection)
			L.NoFall.Connection = nil
		end
	end
})
L.Backpack = { Enabled = false, ToggleConn = nil }
LeftGroup:AddCheckbox("BackpackToggle", { Text = "\u{663E}\u{793A}\u{7269}\u{54C1}\u{680F}", Default = false,
	["Callback"] = function(Value)
		L.Backpack.Enabled = Value
		local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
		local backpackGui = playerGui and playerGui:FindFirstChild("BackpackGui")
		if not backpackGui then
			if L.Backpack.ToggleConn then
				L.Backpack.ToggleConn:Disconnect()
				L.Backpack.ToggleConn = nil
			end
			return
		end
		if Value then
			backpackGui.Enabled = true
			if L.Backpack.ToggleConn then
				L.Backpack.ToggleConn:Disconnect()
			end
			L.Backpack.ToggleConn = L.track(backpackGui:GetPropertyChangedSignal("Enabled"):Connect(function()
				if not backpackGui.Enabled then
					backpackGui.Enabled = true
				end
			end))
		elseif L.Backpack.ToggleConn then
			L.Backpack.ToggleConn:Disconnect()
			L.Backpack.ToggleConn = nil
		end
	end
})
local ZombieTransformGroup = Tabs.LocalPlayer:AddGroupbox({ Side = "Left", Name = "\u{50F5}\u{5C38}\u{53D8}\u{8EAB}", IconName = "user",
	Description = "\u{672C}\u{5730}\u{5BA2}\u{6237}\u{7AEF}\u{53D8}\u{8EAB}"
})
L.zombieTransform = { enabled = false, currentVisual = nil, syncConn = nil, animConn = nil, hiddenParts = {},
	hiddenDecals = {}, cachedTemplate = nil, lastTry = 0, LOCK_NAME = "Barrel",
	BODY_PARTS = { "Head", "Torso", "Left Arm", "Right Arm", "Left Leg", "Right Leg" }, _rf = nil,
	_cs = nil
}
function L.zombieTransform.getReplicatedFirst()
	local Z = L.zombieTransform
	if not Z._rf then
		Z._rf = cloneref(game:GetService("ReplicatedFirst"))
	end
	return Z._rf
end
function L.zombieTransform.getCollectionService()
	local Z = L.zombieTransform
	if not Z._cs then
		Z._cs = cloneref(game:GetService("CollectionService"))
	end
	return Z._cs
end
function L.zombieTransform.findTemplate(name)
	local Z = L.zombieTransform
	if Z.cachedTemplate and Z.cachedTemplate.Parent ~= nil then
		return Z.cachedTemplate
	end
	local ReplicatedFirst = Z.getReplicatedFirst()
	local zr = ReplicatedFirst:FindFirstChild("ZombieReplication")
	if zr then
		local zrs = zr:FindFirstChild("ZombieReplications")
		if zrs then
			local folder = zrs:FindFirstChild(name)
			if folder then
				local mz = folder:FindFirstChild("m_Zombie")
				if mz and mz:IsA("Model") then
					if name == Z.LOCK_NAME then
						Z.cachedTemplate = mz
					end
					return mz
				end
			end
		end
	end
	local cam = workspace.CurrentCamera
	if cam then
		for _, d in cam:GetChildren() do
			if d:IsA("Model") and d:FindFirstChild("Orig") then
				local orig = d.Orig
				if orig:IsA("ObjectValue") and orig.Value then
					local body = orig.Value
					if body and body:IsA("Model") then
						if body:GetAttribute("Type") == name or body.Name == name then
							return d
						end
					end
				end
			end
		end
	end
	local ok, models = pcall(function()
		return Z.getCollectionService():GetTagged("Zombies")
	end)
	if ok and models then
		for _, model in models do
			if model:IsA("Model") then
				if model:GetAttribute("Type") == name or model.Name == name then
					local cr = model:FindFirstChild("ClientRef")
					if cr and cr:IsA("ObjectValue") and cr.Value and cr.Value:IsA("Model") then
						return cr.Value
					end
					return model
				end
			end
		end
	end
	return nil
end
function L.zombieTransform.fixVisibility(visual)
	local Z = L.zombieTransform
	for _, d in visual:GetDescendants() do
		if d:IsA("BasePart") and table.find(Z.BODY_PARTS, d.Name) and d.Transparency >= 0.99 then
			d.Transparency = 0
		end
	end
	local hrp = visual:FindFirstChild("HumanoidRootPart")
	if hrp and hrp:IsA("BasePart") then
		hrp.Transparency = 1
	end
	local barrel = visual:FindFirstChild("Barrel")
	if barrel then
		local variants = { "Barrel", "Barrel2", "Barrel3" }
		local chosen = variants[math.random(1, #variants)]
		for _, n in variants do
			local p = barrel:FindFirstChild(n, true)
			if p and p:IsA("BasePart") then
				p.Transparency = n == chosen and 0 or 1
			end
		end
	end
end
function L.zombieTransform.cleanup(visual)
	for _, d in visual:GetDescendants() do
		local dValVal = d:IsA("Humanoid") or d:IsA("Script")
		if dValVal or d:IsA("LocalScript") then
			d:Destroy()
		end
	end
	for _, d in visual:GetDescendants() do
		if d:IsA("BasePart") then
			d.CanCollide = false
			d.CanQuery = false
			d.CanTouch = false
			d.Massless = true
			d.Anchored = false
		end
	end
end
function L.zombieTransform.getRoot(v)
	local vValRef = v:FindFirstChild("HumanoidRootPart") or v:FindFirstChild("Torso")
	local tmp34 = vValRef or v:FindFirstChild("UpperTorso")
	local sc4S2ValLocal = tmp34 or v.PrimaryPart
	return sc4S2ValLocal or v:FindFirstChildWhichIsA("BasePart")
end
function L.zombieTransform.hidePlayer(char)
	local Z = L.zombieTransform
	for _, d in char:GetDescendants() do
		if d:IsA("BasePart") then
			if Z.hiddenParts[d] == nil then
				Z.hiddenParts[d] = d.Transparency
			end
			d.Transparency = 1
			d.LocalTransparencyModifier = 1
		else
			if d:IsA("Decal") or d:IsA("Texture") then
				if Z.hiddenDecals[d] == nil then
					Z.hiddenDecals[d] = d.Transparency
				end
				d.Transparency = 1
			end
		end
	end
end
function L.zombieTransform.showPlayer()
	local Z = L.zombieTransform
	for part, orig in Z.hiddenParts do
		if part and part.Parent then
			part.Transparency = orig
			part.LocalTransparencyModifier = 0
		end
	end
	table.clear(Z.hiddenParts)
	for decal, orig in Z.hiddenDecals do
		if decal and decal.Parent then
			decal.Transparency = orig
		end
	end
	table.clear(Z.hiddenDecals)
end
function L.zombieTransform.setupAnimations(visual, char)
	local Z = L.zombieTransform
	local animator = visual:FindFirstChild("Animator", true)
	if not animator then
		local ac = visual:FindFirstChild("AnimationController")
		if not ac then
			ac = Instance.new("AnimationController")
			ac.Parent = visual
		end
		animator = Instance.new("Animator")
		animator.Parent = ac
	end
	local ReplicatedFirst = Z.getReplicatedFirst()
	local zr = ReplicatedFirst:FindFirstChild("ZombieReplication")
	local zrVal = zr
		and zr:FindFirstChild("ZombieReplications")
		and zr.ZombieReplications:FindFirstChild("Barrel")
		and zr.ZombieReplications.Barrel:FindFirstChild("Animations")
	local animFolder = zrVal
	if not zrVal then
		return
	end
	local idleAnim = animFolder:FindFirstChild("Idle")
	local walkAnim = animFolder:FindFirstChild("Walk")
	if not idleAnim or not walkAnim then
		return
	end
	local idleTrack = animator:LoadAnimation(idleAnim)
	local walkTrack = animator:LoadAnimation(walkAnim)
	idleTrack.Looped = true
	walkTrack.Looped = true
	idleTrack.Priority = Enum.AnimationPriority.Action
	walkTrack.Priority = Enum.AnimationPriority.Action
	idleTrack:Play(0.1)
	local isWalking = false
	Z.animConn = L.track(RunService.RenderStepped:Connect(function()
		local c = LocalPlayer.Character
		if not c or c ~= char then
			return
		end
		local hum = c:FindFirstChildOfClass("Humanoid")
		if not hum then
			return
		end
		local moving = hum.MoveDirection.Magnitude > 0.1
		if moving ~= isWalking then
			isWalking = moving
			if moving then
				idleTrack:Stop(0.1)
				walkTrack:Play(0.1)
			else
				walkTrack:Stop(0.1)
				idleTrack:Play(0.1)
			end
		end
	end))
end
function L.zombieTransform.restore()
	local Z = L.zombieTransform
	if Z.syncConn then
		Z.syncConn:Disconnect()
		Z.syncConn = nil
	end
	if Z.animConn then
		Z.animConn:Disconnect()
		Z.animConn = nil
	end
	if Z.currentVisual then
		Z.currentVisual:Destroy()
		Z.currentVisual = nil
	end
	L.zombieTransform.showPlayer()
end
function L.zombieTransform.transform(name)
	local Z = L.zombieTransform
	local char = LocalPlayer.Character
	if not char then
		return false
	end
	local hrp = char:FindFirstChild("HumanoidRootPart")
	if not hrp or not hrp:IsA("BasePart") then
		return false
	end
	local tmpl = Z.findTemplate(name)
	if not tmpl then
		return false
	end
	Z.restore()
	local visual = tmpl:Clone()
	visual.Name = "NPCVisual_" .. name
	Z.cleanup(visual)
	Z.fixVisibility(visual)
	local root = Z.getRoot(visual)
	if not root then
		visual:Destroy()
		return false
	end
	root.CFrame = hrp.CFrame
	visual.Parent = workspace
	Z.hidePlayer(char)
	Z.currentVisual = visual
	Z.setupAnimations(visual, char)
	Z.syncConn = L.track(RunService.RenderStepped:Connect(function()
		local c = LocalPlayer.Character
		if not c or c ~= char then
			return
		end
		local h = c:FindFirstChild("HumanoidRootPart")
		if not h or not h:IsA("BasePart") then
			return
		end
		local v = Z.currentVisual
		if not v or not v.Parent then
			return
		end
		local r = Z.getRoot(v)
		if not r then
			return
		end
		r.CFrame = h.CFrame
	end))
	return true
end
function L.zombieTransform.start()
	local Z = L.zombieTransform
	if Z.enabled then
		return
	end
	Z.enabled = true
	task.spawn(function()
		while Z.enabled do
			local char = LocalPlayer.Character
			if char and char:FindFirstChild("HumanoidRootPart") then
				local zOk = not Z.currentVisual
				zOk = zOk or not Z.currentVisual.Parent
				if zOk then
					local now = tick_()
					if now - Z.lastTry >= 1 then
						Z.lastTry = now
						L.zombieTransform.transform(Z.LOCK_NAME)
					end
				else
					local needsRehide = false
					for part in Z.hiddenParts do
						if part and part.Parent and part.Transparency < 1 then
							needsRehide = true
							break
						end
					end
					if needsRehide then
						L.zombieTransform.hidePlayer(char)
					end
					for decal in Z.hiddenDecals do
						if decal and decal.Parent and decal.Transparency < 1 then
							decal.Transparency = 1
						end
					end
				end
			end
			task.wait(0.1)
		end
	end)
end
function L.zombieTransform.stop()
	L.zombieTransform.enabled = false
	L.zombieTransform.restore()
end
L.onCharacterAdded(function()
	local Z = L.zombieTransform
	Z.hiddenParts = {}
	Z.hiddenDecals = {}
	if Z.syncConn then
		Z.syncConn:Disconnect()
		Z.syncConn = nil
	end
	if Z.animConn then
		Z.animConn:Disconnect()
		Z.animConn = nil
	end
	Z.currentVisual = nil
end)
ZombieTransformGroup:AddCheckbox("ZombieTransformToggle", { Text = "\u{53D8}\u{8EAB}\u{81EA}\u{7206}", Default = false,
	["Callback"] = function(Value)
		if Value then
			L.zombieTransform.start()
		else
			L.zombieTransform.stop()
		end
	end
})
L.auraEnabled = false
L.attackThread = nil
L.attackCount = 2
L.AURA_SWING_DELAY = 0

L.AURA_LOOP_DELAY = 0.05
L.displayRange = 17
L.autoEquipWeaponEnabled = false
L.attackAngle = 180
L.showRangeVisuals = false
L.INNER_RING_FIXED_RADIUS = 13
L.smartAura = { enabled = false, auraClosed = false, innerEntryKills = {}, checkInterval = 0.5, killTimeout = 2,
	retryInterval = 2, retryTimer = 0, probeMode = false, probeConn = nil, probeUntil = 0
}
L.attackBarrelEnabled = false
L.attackDraculaEnabled = false


L.AURA_PRIORITY_OPTIONS = {
	{ label = "\u{81EA}\u{7206}", keys = { Barrel = true } },
	{ label = "\u{5954}\u{8DD1}\u{8005}", keys = { Runner = true } },
	{ label = "\u{65A7}\u{5934}\u{50F5}\u{5C38}", keys = { Axe = true, Sapper = true } },
	{ label = "\u{5C71}\u{4F2F}\u{4E50}", keys = { Normal = true } },
	{ label = "\u{80F8}\u{7532}\u{9A91}\u{5175}", keys = { Sword = true } },
	{ label = "\u{63D0}\u{706F}\u{4EBA}", keys = { FTorso = true } },
	{ label = "\u{65E0}\u{5934}\u{58EB}\u{5175}", keys = { Headless = true } }
}
L.auraPriorityKeys = {}
L.auraPriorityActive = false
function L.setAuraPriority(selected)
	local keys = {}
	if type(selected) == "table" then
		for _, opt in L.AURA_PRIORITY_OPTIONS do
			if selected[opt.label] then
				for key in opt.keys do
					keys[key] = true
				end
			end
		end
	end
	L.auraPriorityKeys = keys

	local any = false
	for _ in keys do
		any = true
		break
	end
	L.auraPriorityActive = any
end
function L.isAuraPriority(zombie)
	if not L.auraPriorityActive or not zombie or type(L.getZombieTypeKey) ~= "function" then
		return false
	end
	local ok, key = pcall(L.getZombieTypeKey, zombie)
	if not ok or type(key) ~= "string" then
		return false
	end
	return L.auraPriorityKeys[key] == true
end
L.skipSpawningEnabled = true
L.currentAttackTargets = {}
L.indicatorData = {}
L.indicatorUpdateConn = nil
L.MELEE_KEYWORDS = { "axe", "shovel", "baguette", "spade", "\u{94F2}", "\u{9550}", "musket", "flintlock",
	"bayonet"
}
L.BAYONET_KEYWORDS = { "musket", "flintlock", "bayonet" }
function L.nameMatches(name, keywords)
	for _, keyword in keywords do
		if name:find(keyword, 1, true) then
			return true
		end
	end
	return false
end
function L.isHoldingMelee()
	local char = LocalPlayer.Character
	if not char then
		return false
	end
	for _, tool in char:GetChildren() do
		if tool:IsA("Tool") and L.nameMatches(tool.Name:lower(), L.MELEE_KEYWORDS) then
			return true
		end
	end
	return false
end
function L.getPlayerRootPosition()
	local char = LocalPlayer.Character
	local tmp35 = char and char:FindFirstChild("HumanoidRootPart")
	local root = tmp35
	return tmp35 and root.Position
end
function L.isSpawning(zombie)
	local state = zombie:FindFirstChild("State")
	return state ~= nil and tostring(state.Value) == "Spawn"
end
function L.getNearestNonBarrelZombie()
	local pos = L.getPlayerRootPosition()
	if not pos then
		return nil
	end
	local folder = workspace:FindFirstChild("Zombies")
	if not folder then
		return nil
	end
	local range = L.displayRange
	local best, bestDist = nil, mathHuge
	for _, z in folder:GetChildren() do
		local tmp36 = z:IsA("Model") and z:FindFirstChild("HumanoidRootPart")
		local root = tmp36
		if not tmp36 then
			continue
		end
		if z:GetAttribute("Type") == "Barrel" or z:FindFirstChild("Barrel") or L.isSpawning(z) then
			continue
		end
		local dist = (root.Position - pos).Magnitude
		if dist <= range and dist < bestDist then
			bestDist = dist
			best = z
		end
	end
	return best
end
function L.getZombiesInRadius(radius)
	local result = {}
	local pos = L.getPlayerRootPosition()
	if not pos then
		return result
	end
	local folder = workspace:FindFirstChild("Zombies")
	if not folder then
		return result
	end
	for _, z in folder:GetChildren() do
		local tmp37 = z:IsA("Model") and z:FindFirstChild("HumanoidRootPart")
		local root = tmp37
		if not tmp37 or L.isSpawning(z) then
			continue
		end
		if (root.Position - pos).Magnitude <= radius then
			table.insert(result, z)
		end
	end
	return result
end
function L.fireSwingSequence(remote, isBayonet)
	if not remote then
		return
	end
	local delay = L.AURA_SWING_DELAY or 0
	local char = LocalPlayer.Character
	if char then
		char:SetAttribute("SwungMelee", tick_() + delay)
	end
	pcall(function()
		remote:FireServer("PrepareSwing")
		remote:FireServer("Swing", "Side", isBayonet and "Down" or "Left")
	end)
end
function L.getZombieVisualPart(zombie)
	if not zombie then
		return nil
	end
	local function pickPart(visual)
		if not visual then
			return nil
		end
		return visual:FindFirstChild("Head") or visual:FindFirstChild("HumanoidRootPart")
			or visual:FindFirstChildWhichIsA("BasePart", true)
	end
	local cameraFolder = workspace:FindFirstChild("Camera")
	if cameraFolder then
		for _, child in cameraFolder:GetChildren() do
			local orig = child:FindFirstChild("Orig")
			if orig and orig:IsA("ObjectValue") and orig.Value
				and (orig.Value == zombie or orig.Value:IsDescendantOf(zombie)) then
				local part = pickPart(child)
				if part then
					return part
				end
			end
		end
	end
	local ref = zombie:FindFirstChild("ClientRef")
	if ref and ref:IsA("ObjectValue") and ref.Value then
		return pickPart(ref.Value)
	end
	return nil
end
function L.fireMeleeHit(remote, isBayonet, zombie, HitPos, Direction, swingOrigin, swingType)
	if not remote or not zombie or not zombie.Parent then
		return
	end
	local origValue = zombie:FindFirstChild("Orig")
	local ref = origValue and origValue.Value or zombie
	local origin = swingOrigin or (HitPos - Direction * 5)
	local travel = HitPos - origin
	if travel:Dot(travel) > 1 then
		travel = travel.Unit
	end
	local damageDirection = travel * 25
	local normal = -Direction
	if isBayonet then
		remote:FireServer("Bayonet_HitZombie", ref, HitPos, true, "Head", "Down")
		ref:SetAttribute("WepHitID", tick_())
		ref:SetAttribute("WepHitDirection", damageDirection)
		ref:SetAttribute("WepHitPos", HitPos)
	else
		remote:FireServer("HitZombieZM", ref, HitPos, true, damageDirection, "Head", normal, swingType or "Left")
	end
	if L.tpAbove and L.tpAbove.target == zombie then
		L.tpAbove.hitAt = tick_()
	end
end
function L.sendSingleAttack(zombie)
	if not zombie or not zombie.Parent then
		return false
	end
	local char = LocalPlayer.Character
	if not char then
		return false
	end
	local weapon, isBayonet
	for _, item in char:GetChildren() do
		if not item:IsA("Tool") then
			continue
		end
		local name = item.Name:lower()
		isBayonet = L.nameMatches(name, L.BAYONET_KEYWORDS)
		if item:GetAttribute("Melee") or isBayonet then
			weapon = item
			break
		end
	end
	if not weapon then
		return false
	end
	local remote = weapon:FindFirstChild("RemoteEvent")
	if not remote then
		return false
	end
	local head = zombie:FindFirstChild("Head") or zombie.PrimaryPart
		or zombie:FindFirstChild("Barrel") or L.getZombieVisualPart(zombie)
	if not head then
		return false
	end
	local headPart = char:FindFirstChild("Head")
	local HitPos = head.Position
	local origin = headPart and headPart.Position or (HitPos - v3new(0, 1, 0))
	local direction = (HitPos - origin).Unit
	L.fireSwingSequence(remote, isBayonet)
	pcall(L.fireMeleeHit, remote, isBayonet, zombie, HitPos, direction, origin, isBayonet and "Down" or "Left")
	return true
end
function L.clearSmartProbe()
	local state = L.smartAura
	if state.probeConn then
		pcall(function() state.probeConn:Disconnect() end)
		state.probeConn = nil
	end
	state.probeUntil = 0
end
function L.clearSmartEntries()
	local state = L.smartAura
	for _, data in state.innerEntryKills do
		if data and data.conn then
			pcall(function() data.conn:Disconnect() end)
		end
	end
	table.clear(state.innerEntryKills)
end
function L.reopenSmartAura()
	local state = L.smartAura
	L.clearSmartProbe()
	state.auraClosed = false
	state.probeMode = false
	L.clearSmartEntries()
	if not L.auraEnabled then
		L.startAura()
	end
end
function L.closeSmartAura()
	local state = L.smartAura
	state.auraClosed = true
	state.probeMode = true
	state.retryTimer = 0
	L.clearSmartEntries()
	if L.auraEnabled then
		L.stopAura()
	end
end
function L.trackInnerZombies(now)
	local state = L.smartAura
	local entries = state.innerEntryKills
	local currentSet = {}
	local function drop(zombie)
		local data = entries[zombie]
		if data and data.conn then
			pcall(function() data.conn:Disconnect() end)
		end
		entries[zombie] = nil
	end
	for _, zombie in L.getZombiesInRadius(mathMin(L.displayRange, L.INNER_RING_FIXED_RADIUS)) do
		currentSet[zombie] = true
		if not entries[zombie] then
			local humanoid = zombie:FindFirstChildOfClass("Humanoid")
			if humanoid and humanoid.Health > 0 then
				local data = { time = now, humanoid = humanoid, died = false }
				data.conn = humanoid.Died:Connect(function()
					data.died = true
				end)
				entries[zombie] = data
			end
		end
	end
	for zombie in entries do
		if not currentSet[zombie] or not zombie.Parent then
			drop(zombie)
		end
	end
	for zombie, data in entries do
		local humanoid = data.humanoid
		if data.died or not humanoid or humanoid.Health <= 0 then
			drop(zombie)
		elseif now - data.time >= state.killTimeout then
			L.closeSmartAura()
			return
		end
	end
end
function L.probeSmartAura(now)
	local state = L.smartAura
	if now - state.retryTimer < state.retryInterval then
		return
	end
	state.retryTimer = now
	if state.probeConn and now < state.probeUntil then
		return
	end
	L.clearSmartProbe()
	local target = L.getNearestNonBarrelZombie()
	if not target then
		L.reopenSmartAura()
		return
	end
	local humanoid = target:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 then
		return
	end
	L.sendSingleAttack(target)
	state.probeUntil = now + 1.2
	state.probeConn = humanoid.Died:Connect(function()
		if not state.enabled then
			return
		end
		L.clearSmartProbe()
		L.reopenSmartAura()
	end)
	task.delay(1.3, function()
		if state.probeUntil > 0 and tick_() >= state.probeUntil then
			L.clearSmartProbe()
		end
	end)
end
function L.updateSmartAura()
	local state = L.smartAura
	if not state.enabled then
		return
	end
	if not L.isHoldingMelee() then
		if state.auraClosed then
			L.reopenSmartAura()
		end
		return
	end
	if not state.auraClosed then
		L.trackInnerZombies(tick_())
	elseif state.probeMode then
		L.probeSmartAura(tick_())
	end
end
L.smartAuraThread = nil
function L.startSmartAuraThread()
	local thread = L.smartAuraThread
	if thread and coroutine.status(thread) ~= "dead" then
		return
	end
	L.smartAuraThread = task.spawn(function()
		while L.smartAura.enabled do
			pcall(L.updateSmartAura)
			task.wait(L.smartAura.checkInterval)
		end
	end)
end
function L.stopSmartAuraThread()
	if L.smartAuraThread then
		pcall(task.cancel, L.smartAuraThread)
		L.smartAuraThread = nil
	end
	local state = L.smartAura
	L.clearSmartProbe()
	state.auraClosed = false
	state.probeMode = false
	L.clearSmartEntries()
	state.retryTimer = 0
end
function L.attackLoop()
	while L.auraEnabled do
		if L.smartAura.enabled and L.smartAura.auraClosed then
			task.wait(0.1)
			continue
		end
		local weapon = L.getHeldMelee()
		local now = tick_()
		if not L._lastAttackSwing then L._lastAttackSwing = 0 end
		if not L._lastTargetScan then L._lastTargetScan = 0 end
		if now - L._lastTargetScan >= 0.05 then
			L._lastTargetScan = now
			L._attackCache = weapon and L.buildAttackTargets() or {}
			L._attackCacheWeapon = weapon
		end
		local attackList = (weapon and L._attackCacheWeapon == weapon and L._attackCache) or {}
		local hasTarget = #attackList > 0
		if weapon and hasTarget and now - L._lastAttackSwing >= L.AURA_SWING_DELAY then
			L._lastAttackSwing = now
			local name = weapon.Name:lower()
			local isBayonet = name:find("musket") ~= nil or name:find("flintlock") ~= nil or name:find("bayonet") ~= nil
			local remote = weapon:FindFirstChild("RemoteEvent")
			local char2 = LocalPlayer.Character
			local headPart = char2 and char2:FindFirstChild("Head")
			if remote then
				L.fireSwingSequence(remote, isBayonet)
				task.wait(0.01)
				local swingType = isBayonet and "Down" or "Left"
				for _, entry in attackList do
					local zombie = entry.zombie
					if zombie and zombie.Parent then
						local head = zombie:FindFirstChild("Head") or zombie.PrimaryPart
							or zombie:FindFirstChild("Barrel") or L.getZombieVisualPart(zombie)
						if head then
							local HitPos = head.Position
							local origin = headPart and headPart.Position or (HitPos - v3new(0, 1, 0))
							local direction = (HitPos - origin).Unit
							pcall(L.fireMeleeHit, remote, isBayonet, zombie, HitPos, direction, origin, swingType)
						end
					end
				end
			end
		end
		if hasTarget then
			local targets = {}
			for _, entry in attackList do
				table.insert(targets, entry.zombie)
			end
			L.currentAttackTargets = targets
		else
			L.currentAttackTargets = {}
		end
		task.wait(L.AURA_LOOP_DELAY or 0.05)
	end
end
function L.startAura()
	if L.auraEnabled then
		return
	end
	L.auraEnabled = true
	if L.attackThread then
		task.cancel(L.attackThread)
	end
	L.attackThread = task.spawn(L.attackLoop)
end
function L.stopAura()
	L.auraEnabled = false
	if L.attackThread then
		task.cancel(L.attackThread)
		L.attackThread = nil
	end
	L.currentAttackTargets = {}
end
L.rangeVisuals = { outerRingParts = {}, outerRingBeams = {}, innerRingParts = {}, innerRingBeams = {}, rayParts = {},
	rayEndParts = {}, active = false, updateConn = nil, folder = nil, charAddedConn = nil, time = 0
}
L.RANGE_LIST_KEYS = { "outerRingParts", "outerRingBeams", "innerRingParts", "innerRingBeams", "rayParts", "rayEndParts" }
L.RANGE_STATE_KEYS = { "lastOuterColor", "lastInnerColor", "lastRayColor", "lastShowRays", "innerBeamsEnabled",
	"cachedHoldingMelee"
}
L.RANGE_CONN_KEYS = { "meleeCheckConn", "ancestryConn" }
function L.clearRangeVisuals()
	local visuals = L.rangeVisuals
	if visuals.folder then
		visuals.folder:Destroy()
		visuals.folder = nil
	end
	for _, key in L.RANGE_LIST_KEYS do
		visuals[key] = {}
	end
	for _, key in L.RANGE_STATE_KEYS do
		visuals[key] = nil
	end
	for _, key in L.RANGE_CONN_KEYS do
		if visuals[key] then
			visuals[key]:Disconnect()
			visuals[key] = nil
		end
	end
end
function L.newRangeBall(parent, size, transparency)
	return (New("Part", { Size = v3new(size, size, size), Shape = Enum.PartType.Ball, Material = Enum.Material.Neon,
		Anchored = true, CanCollide = false, CanTouch = false, CanQuery = false, Transparency = transparency,
		Color = c3rgb(0, 255, 100)
	}, parent))
end
function L.newRangeBeam(parent, att0, att1, width0, width1)
	return (New("Beam", { Attachment0 = att0, Attachment1 = att1, Color = ColorSequence.new(c3rgb(0, 255, 100)),
		Width0 = width0, Width1 = width1, FaceCamera = true
	}, parent))
end
function L.buildRangeRing(folder, count, ballSize, transparency, beamWidth)
	local parts = {}
	for i = 1, count do
		parts[i] = L.newRangeBall(folder, ballSize, transparency)
	end
	local beams = {}
	for i = 1, count do
		local att0 = New("Attachment", {}, parts[i])
		local att1 = New("Attachment", {}, parts[i % count + 1])
		beams[i] = { beam = L.newRangeBeam(folder, att0, att1, beamWidth, beamWidth), att0 = att0, att1 = att1 }
	end
	return parts, beams
end
function L.createRangeVisuals()
	L.clearRangeVisuals()
	local visuals = L.rangeVisuals
	local folder = New("Folder", { Name = "KillAuraRangeVisuals" })
	visuals.folder = folder
	visuals.outerRingParts, visuals.outerRingBeams = L.buildRangeRing(folder, 24, 0.7, 0.1, 0.15)
	visuals.innerRingParts, visuals.innerRingBeams = L.buildRangeRing(folder, 12, 0.5, 0.2, 0.1)
	local rayParts = {}
	local rayEndParts = {}
	for i = 1, 2 do
		local startAtt = New("Attachment", {}, folder)
		local endAtt = New("Attachment", {}, folder)
		rayParts[i] = { start = startAtt, finish = endAtt, beam = L.newRangeBeam(folder, startAtt, endAtt, 0.25, 0.15) }
		rayEndParts[i] = L.newRangeBall(folder, 0.5, 0.15)
	end
	visuals.rayParts = rayParts
	visuals.rayEndParts = rayEndParts
	folder.Parent = workspace
end
local function hasTargetInRange(pos, lookVec, radius, angle)
	local fullCircle = angle >= 360
	local cosHalf = 0
	local flatFwd
	if not fullCircle then
		cosHalf = math.cos(math.rad(angle / 2))
		flatFwd = v3new(lookVec.X, 0, lookVec.Z)
		if flatFwd.Magnitude < 0.001 then
			fullCircle = true
		else
			flatFwd = flatFwd.Unit
		end
	end
	local function inCone(targetPos)
		local ox, oy, oz = targetPos.X - pos.X, targetPos.Y - pos.Y, targetPos.Z - pos.Z
		if ox * ox + oy * oy + oz * oz > radius * radius then
			return false
		end
		if fullCircle then
			return true
		end
		local flatSq = ox * ox + oz * oz
		if flatSq < 0.000001 then
			return true
		end
		local invLen = 1 / mathSqrt(flatSq)
		return ox * invLen * flatFwd.X + oz * invLen * flatFwd.Z >= cosHalf
	end
	local zombiesFolder = workspace:FindFirstChild("Zombies")
	if zombiesFolder then
		for _, z in zombiesFolder:GetChildren() do
			if z:IsA("Model") then
				local hrp = z:FindFirstChild("HumanoidRootPart")
				if hrp and inCone(hrp.Position) then
					return true
				end
			end
		end
	end
	if L.attackDraculaEnabled then
		local dracula = findPath(workspace, "Transylvania", "Modes", "Boss", "Dracula")
		if dracula then
			local root = dracula:FindFirstChild("HumanoidRootPart")
			local head = dracula:FindFirstChild("Head")
			if root and head and inCone(root.Position) then
				return true
			end
		end
	end
	return false
end
local RING = { oc = {}, os = {}, ic = {}, is = {} }
for _ringI = 1, 24 do
	local _a = _ringI / 24 * 2 * math.pi
	RING.oc[_ringI], RING.os[_ringI] = math.cos(_a), math.sin(_a)
end
for _ringI = 1, 12 do
	local _a = _ringI / 12 * 2 * math.pi
	RING.ic[_ringI], RING.is[_ringI] = math.cos(_a), math.sin(_a)
end
L.RANGE_COLOR_HIT = c3rgb(255, 50, 50)
L.RANGE_COLOR_CLEAR = c3rgb(0, 255, 100)
L.RANGE_COLOR_HIDDEN = c3rgb(0, 0, 0)
L.RANGE_TARGET_INTERVAL = 0.1
function L.placeRangeRing(parts, cosList, sinList, rotOffset, center, y, radius)
	local rotCos, rotSin = math.cos(rotOffset), math.sin(rotOffset)
	for i = 1, #parts do
		parts[i].Position = v3new(center.X + (cosList[i] * rotCos - sinList[i] * rotSin) * radius, y, center.Z + (sinList[i] * rotCos + cosList[i] * rotSin) * radius)
	end
end
function L.styleRangeRing(parts, beams, color, transparency, enableBeams)
	for i = 1, #parts do
		parts[i].Color = color
		parts[i].Transparency = transparency
	end
	local sequence = ColorSequence.new(color)
	for _, beamData in beams do
		beamData.beam.Color = sequence
		if enableBeams then
			beamData.beam.Enabled = true
		end
	end
end
function L.updateRangeVisuals(dt)
	local char = LocalPlayer.Character
	local tmp38 = char and char:FindFirstChild("HumanoidRootPart")
	local root = tmp38
	if not tmp38 then
		return
	end
	local visuals = L.rangeVisuals
	local pos = root.Position
	local lookVec = root.CFrame.LookVector
	local angle = L.attackAngle
	local halfAngle = angle / 2
	local outerRadius = L.displayRange
	local innerRadius = L.INNER_RING_FIXED_RADIUS
	local t = (visuals.time or 0) + (type(dt) == "number" and dt or 0.016)
	visuals.time = t
	local holdingMelee = visuals.cachedHoldingMelee
	if holdingMelee == nil then
		holdingMelee = L.isHoldingMelee()
		visuals.cachedHoldingMelee = holdingMelee
	end
	local showInner = outerRadius > innerRadius and holdingMelee
	local visualsVal = visuals.lastTargetCheck
	if t - (visualsVal or -math.huge) >= L.RANGE_TARGET_INTERVAL then
		visuals.lastTargetCheck = t
		visuals.hasOuter = hasTargetInRange(pos, lookVec, outerRadius, angle)
		visuals.hasInner = showInner and hasTargetInRange(pos, lookVec, innerRadius, angle)
	end
	local hasOuter = visuals.hasOuter
	local hasInner = visuals.hasInner and showInner
	local outerColor = hasOuter and L.RANGE_COLOR_HIT or L.RANGE_COLOR_CLEAR
	local innerColor = hasInner and L.RANGE_COLOR_HIT or L.RANGE_COLOR_CLEAR
	local outerParts = visuals.outerRingParts
	L.placeRangeRing(outerParts, RING.oc, RING.os, t * 0.3, pos, pos.Y + math.sin(t) * 0.3, outerRadius)
	if visuals.lastOuterColor ~= outerColor then
		visuals.lastOuterColor = outerColor
		L.styleRangeRing(outerParts, visuals.outerRingBeams, outerColor, hasOuter and 0.08 or 0.15)
	end
	local innerParts = visuals.innerRingParts
	if showInner then
		L.placeRangeRing(innerParts, RING.ic, RING.is, t * 0.6 + 0.8, pos, pos.Y + math.sin(t + 1.2) * 0.3, innerRadius)
		if visuals.lastInnerColor ~= innerColor or not visuals.innerBeamsEnabled then
			visuals.lastInnerColor = innerColor
			visuals.innerBeamsEnabled = true
			L.styleRangeRing(innerParts, visuals.innerRingBeams, innerColor, hasInner and 0.12 or 0.25, true)
		end
	elseif visuals.innerBeamsEnabled ~= false then
		visuals.innerBeamsEnabled = false
		visuals.lastInnerColor = nil
		for i = 1, #innerParts do
			innerParts[i].Color = L.RANGE_COLOR_HIDDEN
			innerParts[i].Transparency = 1
		end
		for _, beamData in visuals.innerRingBeams do
			beamData.beam.Enabled = false
		end
	end
	local showRays = angle < 360
	if showRays ~= visuals.lastShowRays then
		visuals.lastShowRays = showRays
		for i, rayData in visuals.rayParts do
			rayData.beam.Enabled = showRays
			local marker = visuals.rayEndParts[i]
			if marker then
				marker.Transparency = showRays and 0.15 or 1
			end
		end
	end
	if not showRays then
		return
	end
	local baseFrame = CFrame.lookAt(Vector3.zero, lookVec)
	for i, rayData in visuals.rayParts do
		local iVal = i == 1
		local Angles = CFrame.Angles
		if iVal then
			local CFrame_v1 = CFrame
			local mathRad_v1 = mathRad
			iVal = -halfAngle
		end
		local worldDir = (baseFrame * Angles(0, mathRad(iVal or halfAngle), 0)).LookVector
		local endPos = v3new(pos.X + worldDir.X * outerRadius, pos.Y, pos.Z + worldDir.Z * outerRadius)
		rayData.start.Position = pos
		rayData.finish.Position = endPos
		local marker = visuals.rayEndParts[i]
		if marker then
			marker.Position = endPos
		end
	end
	if visuals.lastOuterColor ~= visuals.lastRayColor then
		visuals.lastRayColor = outerColor
		local sequence = ColorSequence.new(outerColor)
		for i, rayData in visuals.rayParts do
			rayData.beam.Color = sequence
			local marker = visuals.rayEndParts[i]
			if marker then
				marker.Color = outerColor
			end
		end
	end
end
local auraMasterEnabled = false
function L.startRangeVisuals()
	if L.rangeVisuals.active then
		return
	end
	L.rangeVisuals.active = true
	L.rangeVisuals.time = 0
	L.createRangeVisuals()
	if L.rangeVisuals.updateConn then
		L.rangeVisuals.updateConn:Disconnect()
	end
	L.rangeVisuals.updateConn = L.track(RunService.RenderStepped:Connect(function(dt)
		if L.rangeVisuals.active and (L.showRangeVisuals or auraMasterEnabled) then
			L.updateRangeVisuals(dt)
		end
	end))
	if L.rangeVisuals.charAddedConn then
		L.rangeVisuals.charAddedConn:Disconnect()
	end
	local player = LocalPlayer
	local function hookMeleeTracking(char)
		if L.rangeVisuals.meleeCheckConn then
			L.rangeVisuals.meleeCheckConn:Disconnect()
			L.rangeVisuals.meleeCheckConn = nil
		end
		L.rangeVisuals.cachedHoldingMelee = L.isHoldingMelee()
		local addedConn = L.track(char.ChildAdded:Connect(function()
			L.rangeVisuals.cachedHoldingMelee = nil
		end))
		local removedConn = L.track(char.ChildRemoved:Connect(function()
			L.rangeVisuals.cachedHoldingMelee = nil
		end))
		L.rangeVisuals.meleeCheckConn = { 
			["Disconnect"] = function()
				addedConn:Disconnect()
				removedConn:Disconnect()
			end
		}
	end
	if LocalPlayer.Character then
		hookMeleeTracking(player.Character)
	end
	L.rangeVisuals.charAddedConn = L.onCharacterAdded(function(newChar)
		task.wait(0.2)
		if L.rangeVisuals.active then
			L.createRangeVisuals()
			hookMeleeTracking(newChar)
		end
	end)
	if L.rangeVisuals.ancestryConn then
		L.rangeVisuals.ancestryConn:Disconnect()
		L.rangeVisuals.ancestryConn = nil
	end
	local function onCharacterRemoving()
		L.clearRangeVisuals()
	end
	if player.Character then
		L.rangeVisuals.ancestryConn = L.track(player.Character.AncestryChanged:Connect(function(_, parent)
			if not parent then
				onCharacterRemoving()
			end
		end))
	end
end
function L.stopRangeVisuals()
	L.rangeVisuals.active = false
	if L.rangeVisuals.updateConn then
		L.rangeVisuals.updateConn:Disconnect()
		L.rangeVisuals.updateConn = nil
	end
	if L.rangeVisuals.charAddedConn then
		L.rangeVisuals.charAddedConn()
		L.rangeVisuals.charAddedConn = nil
	end
	L.clearRangeVisuals()
end
function L.newIndicatorGui(class, props, parent)
	local instance = Instance.new(class)
	for key, value in props do
		instance[key] = value
	end
	instance.Parent = parent
	return instance
end
function L.createIndicatorCorner(parent, xScale, yScale, rotation)
	local new = L.newIndicatorGui
	local group = new("Frame", { Size = UDim2.new(0, 6, 0, 6), BackgroundTransparency = 1,
		Position = UDim2.new(0.5 + xScale * 0.45, -3, 0.5 + yScale * 0.45, -3), Rotation = rotation
	}, parent)
	local horizontal = new("Frame", { Size = UDim2.new(1, 0, 0, 1.5), BackgroundColor3 = c3rgb(255, 255, 255),
		BackgroundTransparency = 0.3, Position = UDim2.new(0, 0, 0, 0)
	}, group)
	local vertical = new("Frame", { Size = UDim2.new(0, 1.5, 1, 0), BackgroundColor3 = c3rgb(255, 255, 255),
		BackgroundTransparency = 0.3, Position = UDim2.new(0, 0, 0, 0)
	}, group)
	return group, horizontal, vertical
end
function L.createIndicator(zombie)
	if not zombie or not zombie.Parent then
		return nil
	end
	local tmp39 = zombie:FindFirstChild("HumanoidRootPart") or zombie:FindFirstChild("Torso")
	local root = tmp39
	if not tmp39 then
		return nil
	end
	local new = L.newIndicatorGui
	local normalSize = 50
	local startSize = 100
	local billboard = new("BillboardGui", { Name = "AttackTargetIndicator", Size = UDim2.new(0, 100, 0, 100), StudsOffset = v3new(0, 0, 0),
		AlwaysOnTop = true, Adornee = root
	})
	local container = new("Frame", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1 }, billboard)
	local outerFrame = new("Frame", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1 }, container)
	local outerStroke = new("UIStroke", { Thickness = 2, Color = c3rgb(255, 255, 255), Transparency = 0.6,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	}, outerFrame)
	new("UICorner", { CornerRadius = UDim.new(1, 0) }, outerFrame)
	local scanLine = new("Frame", { Size = UDim2.new(0, 1.5, 0, 45), BackgroundColor3 = c3rgb(255, 255, 255),
		BackgroundTransparency = 0.7, Position = UDim2.new(0.5, -0.75, 0.5, -22.5)
	}, container)
	new("UIGradient", { 
		Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.9), NumberSequenceKeypoint.new(1, 0.2) }),
		Rotation = 90
	}, scanLine)
	new("UICorner", { CornerRadius = UDim.new(0, 2) }, scanLine)
	local innerFrame = new("Frame", { Size = UDim2.new(0.7, 0, 0.7, 0), BackgroundTransparency = 1,
		Position = UDim2.new(0.15, 0, 0.15, 0)
	}, container)
	local innerStroke = new("UIStroke", { Thickness = 1.5, Color = c3rgb(255, 215, 0), Transparency = 0.6,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	}, innerFrame)
	new("UICorner", { CornerRadius = UDim.new(1, 0) }, innerFrame)
	local corners = {}
	local cornerLines = {}
	for _, spec in { { -1, -1, 0 }, { 1, -1, 90 }, { -1, 1, -90 }, { 1, 1, 180 } } do
		local group, horizontal, vertical = L.createIndicatorCorner(container, spec[1], spec[2], spec[3])
		table.insert(corners, group)
		table.insert(cornerLines, horizontal)
		table.insert(cornerLines, vertical)
	end
	local crossGroup = new("Frame", { Size = UDim2.new(0, 10, 0, 10), BackgroundTransparency = 1, Position = UDim2.new(0.5, -5, 0.5, -5) }, container)
	local crossLines = { 
		new("Frame", { Size = UDim2.new(1, 0, 0, 1.5), BackgroundColor3 = c3rgb(255, 255, 255),
			BackgroundTransparency = 0.4, Position = UDim2.new(0, 0, 0.5, -0.75)
		}, crossGroup),
		
		new("Frame", { Size = UDim2.new(0, 1.5, 1, 0), BackgroundColor3 = c3rgb(255, 255, 255),
			BackgroundTransparency = 0.4, Position = UDim2.new(0.5, -0.75, 0, 0)
		}, crossGroup)
	}
	billboard.Parent = L.getESPTagHolder() or zombie
	return { gui = billboard, container = container, outerFrame = outerFrame, outerStroke = outerStroke,
		innerFrame = innerFrame, innerStroke = innerStroke, scanLine = scanLine, corners = corners,
		cornerLines = cornerLines, crossGroup = crossGroup, crossLines = crossLines, currentAlpha = 0.8,
		targetAlpha = 0, currentSize = startSize, targetSize = normalSize, normalSize = normalSize,
		state = "fadein"
	}
end
function L.setIndicatorLines(lines, transparency)
	for i = 1, #lines do
		lines[i].BackgroundTransparency = transparency
	end
end
function L.resetIndicatorVisuals(data)
	data.innerStroke.Color = c3rgb(255, 215, 0)
	data.outerStroke.Transparency = 0.8
	if data.scanLine then
		data.scanLine.Rotation = 0
		data.scanLine.BackgroundTransparency = 0.7
	end
	L.setIndicatorLines(data.cornerLines, 0.3)
	if data.crossGroup then
		L.setIndicatorLines(data.crossLines, 0.4)
	end
end
function L.animateIndicator(data, dt, frame)
	data.targetSize = data.normalSize + frame.breath
	if data.scanLine then
		data.scanLine.Rotation = (data.scanLine.Rotation or 0) + dt * 120
		data.scanLine.BackgroundTransparency = frame.scanAlpha
	end
	data.innerFrame.Rotation = (data.innerFrame.Rotation or 0) + dt * 80
	data.innerStroke.Color = frame.hueColor
	data.outerStroke.Transparency = frame.breathAlpha
	L.setIndicatorLines(data.cornerLines, frame.cornerAlpha)
	if data.crossGroup then
		L.setIndicatorLines(data.crossLines, frame.crossAlpha)
	end
end
function L.startIndicatorUpdater()
	if L.indicatorUpdateConn then
		return
	end
	local targetSet = {}
	local frame = {}
	L.indicatorUpdateConn = L.track(RunService.RenderStepped:Connect(function(dt)
		local currentTargets = L.currentAttackTargets or {}
		local indicatorData = L.indicatorData
		if next(indicatorData) == nil and next(currentTargets) == nil then
			return
		end
		table.clear(targetSet)
		for _, z in currentTargets do
			if z and z.Parent then
				targetSet[z] = true
			end
		end
		local now = tick_()
		frame.breath = math.sin(now * 2.5) * 1.5
		frame.hueColor = Color3.fromHSV(now % 3 / 3, 1, 1)
		frame.breathAlpha = math.sin(now * 2) * 0.3 + 0.6
		frame.cornerAlpha = math.sin(now * 1.8 + 1) * 0.3 + 0.5
		frame.crossAlpha = math.sin(now * 2.2 + 0.5) * 0.2 + 0.4
		frame.scanAlpha = math.sin(now * 4) * 0.2 + 0.6
		for zombie, data in indicatorData do
			if not zombie.Parent or not targetSet[zombie] then
				if data.state ~= "fadeout" then
					data.state = "fadeout"
					data.targetAlpha = 0.8
					data.targetSize = data.normalSize * 2
					L.resetIndicatorVisuals(data)
				end
			else
				data.state = "active"
				data.targetAlpha = 0
			end
			if data.state == "active" then
				L.animateIndicator(data, dt, frame)
			end
			local speed = 3
			if data.currentAlpha < data.targetAlpha then
				data.currentAlpha = mathMin(data.currentAlpha + speed * dt, data.targetAlpha)
			elseif data.currentAlpha > data.targetAlpha then
				data.currentAlpha = mathMax(data.currentAlpha - speed * dt, data.targetAlpha)
			end
			if data.currentSize < data.targetSize then
				data.currentSize = mathMin(data.currentSize + 180 * dt, data.targetSize)
			elseif data.currentSize > data.targetSize then
				data.currentSize = mathMax(data.currentSize - 180 * dt, data.targetSize)
			end
			if data.gui and data.gui.Parent then
				local sz = mathMax(data.currentSize, 1)
				data.gui.Size = UDim2.new(0, sz, 0, sz)
			end
			if data.state == "fadeout" and data.currentAlpha >= 0.78 and data.currentSize >= data.normalSize * 1.9 then
				if data.gui and data.gui.Parent then
					data.gui:Destroy()
				end
				indicatorData[zombie] = nil
			end
		end
		for _, zombie in currentTargets do
			if zombie and zombie.Parent and not indicatorData[zombie] then
				local newData = L.createIndicator(zombie)
				if newData then
					indicatorData[zombie] = newData
				end
			end
		end
	end))
end
function L.stopIndicatorUpdater()
	if L.indicatorUpdateConn then
		L.indicatorUpdateConn:Disconnect()
		L.indicatorUpdateConn = nil
	end
	for _, data in L.indicatorData do
		if data.gui and data.gui.Parent then
			data.gui:Destroy()
		end
	end
	L.indicatorData = {}
	L.currentAttackTargets = {}
end
local function getActualRange()
	return L.displayRange
end
local function hasZombieWithin20()
	local char = LocalPlayer.Character
	if not char then
		return false
	end
	local root = char:FindFirstChild("HumanoidRootPart")
	if not root then
		return false
	end
	local zombiesFolder = workspace:FindFirstChild("Zombies")
	if not zombiesFolder then
		return false
	end
	local pos = root.Position
	for _, z in zombiesFolder:GetChildren() do
		if z:IsA("Model") and z:FindFirstChild("HumanoidRootPart") then
			local hrp2 = z.HumanoidRootPart
			local zdx, zdy, zdz = hrp2.Position.X - pos.X, hrp2.Position.Y - pos.Y, hrp2.Position.Z - pos.Z
			if zdx * zdx + zdy * zdy + zdz * zdz <= 400 then
				return true
			end
		end
	end
	return false
end
function L.isMeleeTool(item)
	if not item or not item:IsA("Tool") then
		return false
	end
	if item:GetAttribute("Melee") == true then
		return true
	end
	local name = item.Name:lower()
	return L.nameMatches(name, L.MELEE_KEYWORDS) or L.nameMatches(name, L.BAYONET_KEYWORDS)
end
function L.getHeldMelee()
	local char = LocalPlayer.Character
	if not char then
		return nil
	end
	for _, item in char:GetChildren() do
		if L.isMeleeTool(item) then
			return item
		end
	end
	if L.autoEquipWeaponEnabled and hasZombieWithin20() then
		local backpack = LocalPlayer:FindFirstChild("Backpack")
		if backpack then
			for _, item in backpack:GetChildren() do
				if L.isMeleeTool(item) then
					item.Parent = char
					task.wait(0.05)
					return item
				end
			end
		end
	end
	return nil
end
local function shouldAttackBarrel(zombie)
	local tmp41 = zombie:GetAttribute("Type") == "Barrel" or zombie:FindFirstChild("Barrel") ~= nil
	return L.attackBarrelEnabled or not tmp41
end
local function isTargetInAngle(myRoot, targetPos)
	if L.attackAngle >= 360 then
		return true
	end


	local offset = targetPos - myRoot.Position
	local flat = v3new(offset.X, 0, offset.Z)
	if flat.Magnitude < 0.001 then
		return true
	end
	local forward = myRoot.CFrame.LookVector
	local flatFwd = v3new(forward.X, 0, forward.Z)
	if flatFwd.Magnitude < 0.001 then
		return true
	end
	local dot = flatFwd.Unit:Dot(flat.Unit)
	return dot >= math.cos(math.rad(L.attackAngle / 2))
end
function L.buildAttackTargets()
	local char = LocalPlayer.Character
	if not char then
		return {}
	end
	local myRoot = char:FindFirstChild("HumanoidRootPart")
	if not myRoot then
		return {}
	end
	local range = getActualRange()
	local collectionService = cloneref(game:GetService("CollectionService"))
	local barrels = {}
	local normals = {}
	local folder = workspace:FindFirstChild("Zombies")
	if not folder then
		return {}
	end
	for _, z in folder:GetChildren() do
		local zombieRoot = z:IsA("Model") and (z:FindFirstChild("HumanoidRootPart") or z.PrimaryPart
			or z:FindFirstChild("Torso") or z:FindFirstChild("Head")) or nil
		if not zombieRoot then
			continue
		end
		if L.skipSpawningEnabled then
			local state = z:FindFirstChild("State")
			if state and tostring(state.Value) == "Spawn" then
				continue
			end
		end
		local humanoid = z:FindFirstChildOfClass("Humanoid")
		if humanoid and humanoid.Health <= 0 then
			continue
		end
		if collectionService:HasTag(z, "Invincible") then
			continue
		end
		local tmp42 = z:GetAttribute("Type") == "Barrel" or z:FindFirstChild("Barrel") ~= nil
		local isBarrel = tmp42
		if not L.attackBarrelEnabled and tmp42 then
			continue
		end
		local zPos = zombieRoot.Position
		local dist = (zPos - myRoot.Position).Magnitude
		if dist <= range and isTargetInAngle(myRoot, zPos) then
			local entry = { zombie = z, dist = dist, pri = L.isAuraPriority(z) == true }
			if isBarrel then
				table.insert(barrels, entry)
			else
				table.insert(normals, entry)
			end
		end
	end

	local function byPriority(a, b)
		local pa = a.pri and 1 or 0
		local pb = b.pri and 1 or 0
		if pa ~= pb then
			return pa > pb
		end
		return a.dist < b.dist
	end
	table.sort(barrels, byPriority)
	table.sort(normals, byPriority)
	local attackList = {}
	local totalCount = L.attackCount or 2
	if totalCount >= 2 and #barrels > 0 and L.attackBarrelEnabled then
		table.insert(attackList, barrels[1])
		local remaining = mathMin(#normals, totalCount - 1)
		for i = 1, remaining do
			table.insert(attackList, normals[i])
		end
	else
		local candidates
		if L.attackBarrelEnabled then
			local all = {}
			for _, v in barrels do
				table.insert(all, v)
			end
			for _, v in normals do
				table.insert(all, v)
			end
			table.sort(all, byPriority)
			candidates = all
		else
			candidates = normals
		end
		local takeCount = mathMin(#candidates, totalCount)
		for i = 1, takeCount do
			table.insert(attackList, candidates[i])
		end
	end
	if L.attackDraculaEnabled then
		local dracula = findPath(workspace, "Transylvania", "Modes", "Boss", "Dracula")
		if dracula then
			local root = dracula:FindFirstChild("HumanoidRootPart")
			local head = dracula:FindFirstChild("Head")
			if root and head then
				local dPos = root.Position
				local dist = (dPos - myRoot.Position).Magnitude
				if dist <= range and isTargetInAngle(myRoot, dPos) then
					table.insert(attackList, { zombie = dracula, dist = dist })
				end
			end
		end
	end
	return attackList
end
L.tpAbove = { enabled = false, conn = nil, target = nil, boundHead = nil, boundRoot = nil, originalRef = nil,
	rotateLocked = false, range = 17, orbitRadius = 3, orbitSpeed = 20, angle = 0, skipSpawning = true
}
function L.tpAbove.getRoot()
	local char = LocalPlayer.Character
	return char and char:FindFirstChild("HumanoidRootPart"), char
end
function L.tpAbove.zeroVelocity(root)
	root.AssemblyLinearVelocity = Vector3.zero
	root.AssemblyAngularVelocity = Vector3.zero
end
function L.tpAbove.isBomber(zombie)
	return zombie:GetAttribute("Type") == "Barrel" or zombie:FindFirstChild("Barrel") ~= nil
end
function L.tpAbove.findTarget()
	local state = L.tpAbove
	local root = state.getRoot()
	if not root then
		return nil
	end
	local folder = workspace:FindFirstChild("Zombies")
	if not folder then
		return nil
	end
	local rootPos = root.Position
	local range = state.range or getActualRange()
	local best, bestRoot, bestDist = nil, nil, mathHuge
	for _, z in folder:GetChildren() do
		if not z:IsA("Model") or state.skipSpawning and L.isSpawning(z) then
			continue
		end
		local hrp = z:FindFirstChild("HumanoidRootPart")
		if not hrp then
			continue
		end
		local hrpPos = hrp.Position
		local dist = (hrpPos - rootPos).Magnitude
		if dist > range or dist >= bestDist then
			continue
		end
		local head = z:FindFirstChild("Head")
		if not head or state.isBomber(z) then
			continue
		end
		local hum = z:FindFirstChildOfClass("Humanoid")
		if hum and hum.Health <= 0 or head.Position.Y < hrpPos.Y + 1 then
			continue
		end
		best, bestRoot, bestDist = z, hrp, dist
	end
	return best, bestRoot
end
function L.tpAbove.hasMelee()
	local char = LocalPlayer.Character
	if not char then
		return false
	end
	for _, item in char:GetChildren() do
		if item:IsA("Tool") then
			local name = item.Name:lower()
			local itemValLocal = item:GetAttribute("Melee") or name:find("musket", 1, true)
			local tmp43 = itemValLocal or name:find("flintlock", 1, true)
			if tmp43 or name:find("bayonet", 1, true) then
				return true
			end
		end
	end
	return false
end
function L.tpAbove.bind(root, part)
	local state = L.tpAbove
	if state.boundRoot == root and state.boundHead == part then
		return
	end
	if state.boundRoot ~= root then
		local ok, value = pcall(gethiddenproperty, root, "PhysicsRepRootRef")
		state.originalRef = ok and value or root
		state.boundRoot = root
	end
	state.boundHead = part
	pcall(sethiddenproperty, root, "PhysicsRepRootRef", part)
end
function L.tpAbove.unbind()
	local state = L.tpAbove
	local root = state.boundRoot
	if not root then
		return
	end
	local ref = state.originalRef or root
	state.boundRoot, state.boundHead, state.originalRef = nil, nil, nil
	if root.Parent then
		pcall(sethiddenproperty, root, "PhysicsRepRootRef", ref)
	end
end
function L.tpAbove.release()
	local state = L.tpAbove
	state.target = nil
	state.unbind()
	if not state.rotateLocked then
		return
	end
	state.rotateLocked = false
	local _, char = state.getRoot()
	local tmp44 = char and char:FindFirstChildOfClass("Humanoid")
	local hum = tmp44
	if tmp44 then
		hum.AutoRotate = true
	end
end
function L.tpAbove.step(dt)
	local state = L.tpAbove
	if not state.enabled then
		return
	end
	local root, char = state.getRoot()
	if not root or not state.hasMelee() then
		state.release()
		return
	end
	local target, zroot = state.findTarget()
	if not target then
		state.release()
		return
	end
	local hum = char:FindFirstChildOfClass("Humanoid")
	if hum and hum.AutoRotate then
		hum.AutoRotate = false
		state.rotateLocked = true
	end
	state.angle = (state.angle + state.orbitSpeed * (dt or 0)) % (math.pi * 2)
	state.target = target
	state.bind(root, zroot)
	local center = zroot.Position
	local position = center + v3new(math.cos(state.angle), 0, math.sin(state.angle)) * state.orbitRadius
	root.CFrame = CFrame.lookAt(position, v3new(center.X, position.Y, center.Z))
	state.zeroVelocity(root)
end
function L.tpAbove.start()
	local state = L.tpAbove
	if state.enabled then
		return
	end
	local tmp45 = getgenv and getgenv()
	local genv = tmp45
	local tmp46 = tmp45 and genv.SkinHubTpAboveStop
	local previousStop = tmp46
	if type(tmp46) == "function" and previousStop ~= state.stop then
		pcall(previousStop)
	end
	if genv then
		genv.SkinHubTpAboveStop = state.stop
	end
	state.enabled = true
	state.conn = L.track(RunService.Heartbeat:Connect(state.step))
end
function L.tpAbove.stop()
	local state = L.tpAbove
	state.enabled = false
	state.release()
	if state.conn then
		state.conn:Disconnect()
		state.conn = nil
	end
	local _, char = state.getRoot()
	local tmp47 = char and char:FindFirstChildOfClass("Humanoid")
	local hum = tmp47
	if tmp47 then
		hum.AutoRotate = true
	end
	local tmp48 = getgenv and getgenv()
	local genv = tmp48
	if tmp48 and genv.SkinHubTpAboveStop == state.stop then
		genv.SkinHubTpAboveStop = nil
	end
end
local AuraTabbox = Tabs.Main:AddRightTabbox()
local AuraTargetTab = AuraTabbox:AddTab("\u{76EE}\u{6807}\u{9009}\u{62E9}")
local AuraEffectsTab = AuraTabbox:AddTab("\u{547D}\u{4E2D}\u{7279}\u{6548}")
AuraTargetTab:AddCheckbox("AttackBarrelToggle", { Text = "\u{653B}\u{51FB}\u{81EA}\u{7206}", Default = false,
	["Callback"] = function(Value)
		L.attackBarrelEnabled = Value
	end
})
AuraTargetTab:AddCheckbox("AttackDraculaToggle", { Text = "\u{653B}\u{51FB}\u{5FB7}\u{53E4}\u{62C9}", Default = false,
	["Callback"] = function(Value)
		L.attackDraculaEnabled = Value
	end
})
AuraTargetTab:AddCheckbox("SkipSpawningToggle", { Text = "\u{8DF3}\u{8FC7}\u{6B63}\u{5728}\u{751F}\u{6210}\u{7684}\u{50F5}\u{5C38}", Default = true,
	["Callback"] = function(Value)
		L.skipSpawningEnabled = Value
	end
})
AuraTargetTab:AddCheckbox("TpAboveZombiesToggle", { Text = "\u{73AF}\u{7ED5}\u{50F5}\u{5C38}", Default = false,
	["Callback"] = function(Value)
		if Value then
			L.tpAbove.start()
		else
			L.tpAbove.stop()
		end
	end
})
AuraTargetTab:AddSlider("TpAboveRangeSlider", { Text = "Range", Default = 17, Min = 1, Max = 1000, Rounding = 0,
	["Callback"] = function(v)
		L.tpAbove.range = v
	end
})
AuraTargetTab:AddCheckbox("TpAboveSkipSpawningToggle", { Text = "Skip Spawning Zombies", Default = true,
	Tooltip = "Ignores zombies that are still in their spawn animation.",
	["Callback"] = function(v)
		L.tpAbove.skipSpawning = v
	end
})
AuraTargetTab:AddCheckbox("ShowRangeToggle", { Text = "\u{663E}\u{793A}\u{653B}\u{51FB}\u{8303}\u{56F4}", Default = false,
	["Callback"] = function(Value)
		L.showRangeVisuals = Value
		if Value then
			L.startRangeVisuals()
		else
			L.stopRangeVisuals()
		end
	end
})
AuraTargetTab:AddCheckbox("SmartAuraToggle", { Text = "\u{667A}\u{80FD}\u{5149}\u{73AF}\u{FF08}\u{5361}\u{4F24}\u{68C0}\u{6D4B}\u{FF09}",
	Default = false,
	["Callback"] = function(Value)
		L.smartAura.enabled = Value
		if Value then
			L.startSmartAuraThread()
		else
			L.stopSmartAuraThread()
			if L.smartAura.auraClosed then
				L.smartAura.auraClosed = false
				L.smartAura.probeMode = false
				if not L.auraEnabled then
					L.startAura()
				end
			end
		end
	end
})
AuraTargetTab:AddCheckbox("AutoEquipToggle", { Text = "\u{81EA}\u{52A8}\u{88C5}\u{5907}\u{6B66}\u{5668}", Default = false,
	["Callback"] = function(Value)
		L.autoEquipWeaponEnabled = Value
	end
})
FeatureSlider(AuraTargetTab, "AuraToggle", "AuraRange", { Text = "\u{653B}\u{51FB}\u{8DDD}\u{79BB}", Default = 35, Min = 10, Max = 35, Rounding = 0,
	Suffix = " \u{683C}",
	["Callback"] = function(Value)
		local radius = mathFloor(Value * 0.5 + 0.5)
		if radius < 10 then
			radius = 10
		end
		if radius > 35 then
			radius = 35
		end
		L.displayRange = radius
	end
})
FeatureSlider(AuraTargetTab, "AuraToggle", "AuraAngle", { Text = "\u{653B}\u{51FB}\u{89D2}\u{5EA6}", Default = 180, Min = 50, Max = 360, Rounding = 0,
	Suffix = "\u{B0}",
	["Callback"] = function(Value)
		L.attackAngle = Value
	end
})
FeatureSlider(AuraTargetTab, "AuraToggle", "AuraCount", { Text = "\u{653B}\u{51FB}\u{6570}\u{91CF}", Default = 2, Min = 1, Max = 5, Rounding = 0,
	Suffix = " \u{4E2A}",
	["Callback"] = function(Value)
		L.attackCount = Value
	end
})
L.headshotEnabled = false
L.headshotChance = 100
L.removeBloodEnabled = false
function L.shouldHeadshot()
	if not L.headshotEnabled then
		return false
	end
	return math.random() * 100 < L.headshotChance
end
AuraEffectsTab:AddCheckbox("RemoveBloodToggle", { Text = "\u{79FB}\u{9664}\u{8840}\u{6DB2}\u{7C92}\u{5B50}", Default = false,
	["Callback"] = function(Value)
		L.removeBloodEnabled = Value
		if L.syncMeleeRaycastHook then
			L.syncMeleeRaycastHook()
		end
	end
})
AuraEffectsTab:AddCheckbox("HeadshotToggle", { Text = "\u{5F3A}\u{5236}\u{7206}\u{5934}", Default = false,
	["Callback"] = function(Value)
		L.headshotEnabled = Value
		if L.syncMeleeRaycastHook then
			L.syncMeleeRaycastHook()
		end
	end
})
FeatureSlider(AuraEffectsTab, "HeadshotToggle", "HeadshotChanceSlider", { Text = "\u{7206}\u{5934}\u{6982}\u{7387}", Min = 0, Max = 100, Default = 100, Suffix = " %",
	Rounding = 0,
	["Callback"] = function(Value)
		L.headshotChance = Value
	end
})


local hitboxEnabled = false
local HitboxConfig = { Enabled = false, Size = 5, Part = "All", IgnoreBarrel = false }
local HitboxPartNames = {
	Head = { Head = true },
	Torso = { Torso = true, UpperTorso = true, LowerTorso = true },
	Legs = { ["Left Leg"] = true, ["Right Leg"] = true, LeftLeg = true, RightLeg = true,
		LeftLowerLeg = true, RightLowerLeg = true, LeftFoot = true, RightFoot = true },
	Arms = { ["Left Arm"] = true, ["Right Arm"] = true, LeftArm = true, RightArm = true,
		LeftUpperArm = true, RightUpperArm = true },
	HumanoidRootPart = { HumanoidRootPart = true },
	All = { Head = true, Torso = true, UpperTorso = true, LowerTorso = true,
		["Left Arm"] = true, ["Right Arm"] = true, ["Left Leg"] = true, ["Right Leg"] = true,
		HumanoidRootPart = true },
}
local hitboxParts = {}
local hitboxLastRefresh = 0
local hitboxTypes = {}
local HITBOX_TYPE_LABELS = { "自爆", "红眼", "斧头", "山伯乐", "胸甲骑兵", "提灯人", "All" }
local function hitboxClassify(agent)
	if type(L.getZombieTypeKey) ~= "function" or typeof(agent) ~= "Instance" or not agent.Parent then
		return nil
	end
	local ok, key = pcall(L.getZombieTypeKey, agent)
	if not ok or type(key) ~= "string" then
		return nil
	end
	if key == "Barrel" then return HITBOX_TYPE_LABELS[1] end
	if key == "Runner" or key == "Eye" then return HITBOX_TYPE_LABELS[2] end
	if key == "Sapper" or key == "Axe" then return HITBOX_TYPE_LABELS[3] end
	if key == "Normal" then return HITBOX_TYPE_LABELS[4] end
	if key == "Sword" then return HITBOX_TYPE_LABELS[5] end
	if key == "FTorso" then return HITBOX_TYPE_LABELS[6] end
	return nil
end
local function hitboxAgentAllowed(agent)
	if HitboxConfig.IgnoreBarrel and agent:GetAttribute("Type") == "Barrel" then
		return false
	end
	if #hitboxTypes == 0 then
		return true
	end
	local label = hitboxClassify(agent)
	return label ~= nil and table.find(hitboxTypes, label) ~= nil
end
local function refreshHitboxParts()
	local now = tick_()
	if now - hitboxLastRefresh < 0.05 then
		return
	end
	hitboxLastRefresh = now
	local camera = workspace.CurrentCamera
	local container = workspace:FindFirstChild("Zombies")
	local names = HitboxPartNames[HitboxConfig.Part] or HitboxPartNames.All
	local list = {}
	if camera and container then
		local matched = {}
		for _, child in camera:GetChildren() do
			local orig = child:FindFirstChild("Orig")
			if orig and orig:IsA("ObjectValue") and orig.Value and orig.Value:IsDescendantOf(container) then
				matched[child] = orig.Value
			end
		end
		for _, model in container:GetChildren() do
			local ref = model:FindFirstChild("ClientRef")
			if ref and ref:IsA("ObjectValue") and ref.Value and ref.Value.Parent == camera then
				matched[ref.Value] = matched[ref.Value] or model
			end
		end
		for visual, agent in matched do
			if hitboxAgentAllowed(agent) then
				for _, part in visual:GetChildren() do
					if part:IsA("BasePart") and part.Parent and names[part.Name] then
						list[#list + 1] = part
					end
				end
			end
		end
		if #list == 0 then
			for _, model in container:GetChildren() do
				if model:IsA("Model") and hitboxAgentAllowed(model) then
					for _, part in model:GetDescendants() do
						if part:IsA("BasePart") and part.Parent and names[part.Name] then
							list[#list + 1] = part
						end
					end
				end
			end
		end
	end
	hitboxParts = list
end
local function invalidateHitboxParts()
	hitboxLastRefresh = 0
	hitboxParts = {}
end
local function findExpandedHit(origin, direction, filter)
	local length = direction.Magnitude
	if length <= 0 then
		return nil
	end
	local unit = direction / length
	local radius = HitboxConfig.Size * 0.5
	local bestPart, bestPoint, bestNormalDir
	local bestAlong, bestCost, bestExtent = math.huge, math.huge, 0
	for i = 1, #hitboxParts do
		local part = hitboxParts[i]
		if part.Parent and not table.find(filter, part) then
			local along = (part.Position - origin):Dot(unit)
			if along >= -radius and along <= length + radius then
				local clamped = math.clamp(along, 0, length)
				local point = origin + unit * clamped
				local perp = part.Position - point
				local gap = perp.Magnitude
				local bound = math.max(part.Size.X, part.Size.Y, part.Size.Z) * 0.5
				if gap <= radius + bound then
					local extent, normalDir = 0, nil
					if gap > 0.0001 then
						normalDir = perp / gap
						local frame = part.CFrame
						extent = math.abs(normalDir:Dot(frame.RightVector)) * part.Size.X * 0.5
							+ math.abs(normalDir:Dot(frame.UpVector)) * part.Size.Y * 0.5
							+ math.abs(normalDir:Dot(frame.LookVector)) * part.Size.Z * 0.5
					end
					local cost = clamped + gap
					if gap <= radius + extent and cost < bestCost then
						bestPart, bestPoint = part, point
						bestAlong, bestCost = clamped, cost
						bestNormalDir, bestExtent = normalDir, extent
					end
				end
			end
		end
	end
	if not bestPart then
		return nil
	end
	local normal, position = -unit, bestPoint
	if bestNormalDir then
		position = bestPart.Position - bestNormalDir * bestExtent
		normal = -bestNormalDir
	end
	return { Instance = bestPart, Position = position, Normal = normal, Distance = bestAlong,
		Material = Enum.Material.Plastic }
end


local function makeHeadshot(Result, Origin, Direction)
	local part = Result and Result.Instance
	if not part or not part.Parent or part.Parent.Name ~= "m_Zombie" or part.Name == "Head" then
		return nil
	end
	if math.random() * 100 > L.headshotChance then
		return nil
	end
	local head = part.Parent:FindFirstChild("Head")
	if not head or not head:IsA("BasePart") then
		return nil
	end
	local length = Direction.Magnitude
	local normal = v3new(0, 1, 0)
	if length > 0 then
		normal = -Direction / length
	end
	return {
		Instance = head,
		Position = head.Position,
		Normal = normal,
		Distance = (head.Position - Origin).Magnitude,
		Material = Enum.Material.Plastic,
	}
end

	local function ProcessMeleeRay(Origin, Direction, Params, Built)
		local zombiesFolder = workspace:FindFirstChild("Zombies")
		local filterList = typeof(Params) == "RaycastParams" and Params.FilterDescendantsInstances or nil
		if typeof(Params) ~= "RaycastParams" or Params.CollisionGroup ~= "Raycast" then
			return Built
		end
		local Filter = filterList
		if not Filter or not table.find(Filter, zombiesFolder) then
			return Built
		end
		local Result = Built
		if HitboxConfig.Enabled then
			refreshHitboxParts()
			local expanded = findExpandedHit(Origin, Direction, Filter)
			if expanded and (not Result or expanded.Distance < Result.Distance) then
				Result = expanded
			end
		end
		if L.headshotEnabled then
			local headshot = makeHeadshot(Result, Origin, Direction)
			if headshot then Result = headshot end
		end
		if L.removeBloodEnabled and Result then
			Result = {
				Instance = Result.Instance,
				Position = v3new(Result.Position.X, -9999, Result.Position.Z),
				Normal = Result.Normal,
				Distance = Result.Distance,
				Material = Result.Material,
			}
		end
		return Result
	end

	local hitboxOldNamecall = nil
	local function InstallHitboxHook()
		if hitboxOldNamecall then return end
		hitboxOldNamecall = L.installNamecallHook("MeleeRaycast", function(Self, Previous, ...)
			if not compareInstances(Self, workspace) or (getnamecallmethod and getnamecallmethod()) ~= "Raycast" then
				return Previous(Self, ...)
			end
			if typeof(checkcaller) == "function" and checkcaller() then
				return Previous(Self, ...)
			end
			local Origin, Direction, Params = ...
			local Built = Previous(Self, ...)
			local Ok, Resolved = true, Built
			if typeof(Params) == "RaycastParams" and Params.CollisionGroup == "Raycast" then
				Ok, Resolved = pcall(ProcessMeleeRay, Origin, Direction, Params, Built)
			end
			if Ok and Resolved then
				return Resolved
			end
			return Built
		end)
	end
	local function RemoveHitboxHook()
		L.removeNamecallHook("MeleeRaycast")
		hitboxOldNamecall = nil
	end

	local meleeMod, meleeOrig, bayMod, bayOrig
	local moduleHooked = false
	local headshotLastHit = {}
	local meleeInHook = false

	local function getHead(model)
		for _, part in model:GetChildren() do
			if part.Name == "Head" and (part:IsA("Part") or part:IsA("MeshPart")) then return part end
		end
		return nil
	end

	local function resolveZombie(part)
		local model = part and part.Parent
		if not model or not model:IsA("Model") then return nil, nil end
		if model.Name ~= "m_Zombie" and not model:FindFirstChild("Orig") then return nil, nil end
		return model, getHead(model)
	end

	local function canFire(model)
		local now = tick_()
		local last = headshotLastHit[model]
		if last and now - last < 0.1 then return false end
		headshotLastHit[model] = now
		return true
	end

	local function fireMelee(self, model, head)
		local orig = model:FindFirstChild("Orig")
		local ref = orig and orig.Value or model
		local headPos = head.Position
		self.remoteEvent:FireServer("HitZombieZM", ref, headPos, true, v3new(0, 0, 0), "Head", v3new(0, 0, 0))
	end

	local function fireBayonet(self, model, head)
		local orig = model:FindFirstChild("Orig")
		local ref = orig and orig.Value or model
		local headPos = head.Position
		self.remoteEvent:FireServer("Bayonet_HitZombie", ref, headPos, true, "Head", "Down")
		ref:SetAttribute("WepHitID", tick_())
		ref:SetAttribute("WepHitDirection", v3new(0, 0, 0))
		ref:SetAttribute("WepHitPos", headPos)
	end

	local function meleeInner(self, origin, direction, rayParams, hitEntities, isCharge)
		local rayResult = workspace:Raycast(origin, direction, rayParams)
		if rayResult then
			local model, head = resolveZombie(rayResult.Instance)
			if L.headshotEnabled and L.shouldHeadshot() and model and head and canFire(model) then
				fireMelee(self, model, head)
				return 1
			end
		end
		if meleeOrig then return meleeOrig(self, origin, direction, rayParams, hitEntities, isCharge) end
		return 0
	end

	local function meleeWrapper(self, origin, direction, rayParams, hitEntities, isCharge)
		if meleeInHook then
			if meleeOrig then return meleeOrig(self, origin, direction, rayParams, hitEntities, isCharge) end
			return 0
		end
		meleeInHook = true
		local ok, res = pcall(meleeInner, self, origin, direction, rayParams, hitEntities, isCharge)
		meleeInHook = false
		if ok then return res end
		return 0
	end

	local function bayonetInner(self, origin, direction, rayParams, hitEntities)
		local rayResult = workspace:Raycast(origin, direction, rayParams)
		if rayResult then
			local model, head = resolveZombie(rayResult.Instance)
			if L.headshotEnabled and L.shouldHeadshot() and model and head and canFire(model) then
				fireBayonet(self, model, head)
				return 1
			end
		end
		if bayOrig then return bayOrig(self, origin, direction, rayParams, hitEntities) end
		return 0
	end

	local function bayonetWrapper(self, origin, direction, rayParams, hitEntities, swingType)
		local ok, res = pcall(bayonetInner, self, origin, direction, rayParams, hitEntities)
		if ok then return res end
		return 0
	end

	local function InstallModuleHeadshot()
		if moduleHooked then return end
		local rs = game:GetService("ReplicatedStorage")
		local modules = rs:FindFirstChild("Modules")
		local weapons = modules and modules:FindFirstChild("Weapons")
		if not weapons then return end
		local mOk, meleeBase = pcall(require, weapons:FindFirstChild("MeleeBase"))
		if mOk and type(meleeBase) == "table" and type(meleeBase.MeleeHitCheck) == "function" then
			meleeMod, meleeOrig = meleeBase, meleeBase.MeleeHitCheck
			meleeBase.MeleeHitCheck = meleeWrapper
		end
		local bOk, flint = pcall(require, weapons:FindFirstChild("Flintlock"))
		if bOk and type(flint) == "table" and type(flint.BayonetHitCheck) == "function" then
			bayMod, bayOrig = flint, flint.BayonetHitCheck
			flint.BayonetHitCheck = bayonetWrapper
		end
		moduleHooked = meleeMod ~= nil or bayMod ~= nil
	end

	local function RemoveModuleHeadshot()
		if meleeMod and meleeOrig then pcall(function() meleeMod.MeleeHitCheck = meleeOrig end) end
		if bayMod and bayOrig then pcall(function() bayMod.BayonetHitCheck = bayOrig end) end
		meleeMod, meleeOrig, bayMod, bayOrig = nil, nil, nil, nil
		moduleHooked = false
	end

	local function SyncHitboxHook()
		if hitboxEnabled or L.headshotEnabled or L.removeBloodEnabled then
			InstallHitboxHook()
		else
			RemoveHitboxHook()
		end
		if L.headshotEnabled then
			InstallModuleHeadshot()
		else
			RemoveModuleHeadshot()
		end
		if not hitboxEnabled then
			invalidateHitboxParts()
		end
	end
	L.syncMeleeRaycastHook = SyncHitboxHook
	SyncHitboxHook()
	table.insert(L._unloadHandlers, function()
		RemoveHitboxHook()
		RemoveModuleHeadshot()
		invalidateHitboxParts()
	end)
	AuraEffectsTab:AddCheckbox("ZombieHitboxToggle", { Text = "僵尸碰撞箱扩展", Default = false,
		["Callback"] = function(Value)
			if Value and not L.metaHookAvailable() then
				L.notify(TranslateText("错误") .. ": oth/hookmetamethod unavailable", 2)
			end
			hitboxEnabled = Value
			HitboxConfig.Enabled = Value
			SyncHitboxHook()
		end
	})
	FeatureSlider(AuraEffectsTab, "ZombieHitboxToggle", "ZombieHitboxSize", { Text = "碰撞箱大小", Default = 5, Min = 1, Max = 25, Rounding = 0,
		Suffix = " 单位",
		["Callback"] = function(Value)
			HitboxConfig.Size = mathClamp(Value, 1, 25)
			invalidateHitboxParts()
		end
	})
	do
		local HitboxTarget = AuraEffectsTab
		pcall(function()
			local Feature = Toggles.ZombieHitboxToggle
			if Feature and Feature.AddSettings then
				local Ok, Settings = pcall(Feature.AddSettings, Feature)
				if Ok and Settings then
					HitboxTarget = Settings
				end
			end
		end)
	end
L.attackSpeedEnabled = false
L.attackSpeedMultiplier = 1
L.attackSpeedConn = nil
local function SwingSpeedToBuffValue(speed)
	local s = tonumber(speed) or 1
	if s < 0.05 then
		s = 0.05
	end
	return (s - 1) / 0.35
end
L.MELEE_WEAPON_SET = { Sabre = true, ["Le Revenant"] = true, Voivode = true, Axe = true, ["Hand Axe"] = true,
	["Heavy Sabre"] = true, ["Boarding Axe"] = true, Stake = true, Pickaxe = true, Spade = true,
	["Delicious Leg"] = true, Spontoon = true, Lance = true, Baguette = true, ["Sword Bayonet"] = true
}
local function clearBuffFromContainer(container)
	if not container then
		return
	end
	for _, tool in container:GetChildren() do
		if tool:IsA("Tool") then
			local buff = tool:FindFirstChild("SwingSpeedBuff")
			if buff then
				buff:Destroy()
			end
		end
	end
end
function L.updateAttackSpeed()
	if not L.attackSpeedEnabled then
		if L.attackSpeedConn then
			L.attackSpeedConn:Disconnect()
			L.attackSpeedConn = nil
		end
		local char = LocalPlayer.Character
		local backpack = LocalPlayer:FindFirstChild("Backpack")
		clearBuffFromContainer(char)
		clearBuffFromContainer(backpack)
		return
	end
	if not L.attackSpeedConn then
		L.attackSpeedConn = L.track(RunService.Heartbeat:Connect(function()
			if not getgenv()._canRun("thr_attackSpeed", 0.3) then
				return
			end
			if not L.attackSpeedEnabled then
				return
			end
			local char = LocalPlayer.Character
			local tool = char and char:FindFirstChildOfClass("Tool")
			if not tool then
				return
			end
			local buff = tool:FindFirstChild("SwingSpeedBuff")
			if not buff then
				buff = Instance.new("NumberValue")
				buff.Name = "SwingSpeedBuff"
				buff.Parent = tool
			end
			buff.Value = SwingSpeedToBuffValue(L.attackSpeedMultiplier)
		end))
	end
end
function L.toggleAttackSpeed(state)
	L.attackSpeedEnabled = state
	L.updateAttackSpeed()
end
L.chargeFastEnabled = false
L.chargePushMultiplier = 1
L._chargeMeleeObj = nil
L._chargeLastObj = nil
L._chargePrevCharging = false
L._chargeJustReleased = false
L._chargeScanAt = 0
function L._isInstance(v)
	return (typeof ~= nil and typeof(v) == "Instance") or type(v) == "userdata"
end
local function _upvalueTables(f)
	local out = {}
	if type(getupvalues) ~= "function" then return out end
	local ok, ups = pcall(getupvalues, f)
	if not ok or type(ups) ~= "table" then return out end
	for _, u in ups do
		if type(u) == "table" then
			out[#out + 1] = u
			if u.Value ~= nil and type(u.Value) == "table" then
				out[#out + 1] = u.Value
			end
		end
	end
	return out
end
function L._controllerFromTool(tool, validator, char)
	if not L._isInstance(tool) then return nil end
	local remote = tool:FindFirstChild("RemoteEvent") or tool:FindFirstChild("RemoteFunction")
	if remote and type(getconnections) == "function" then
		local conns = getconnections(remote.OnClientEvent)
		for _, c in conns do
			if type(c.Function) == "function" then
				for _, t in _upvalueTables(c.Function) do
					if validator(t, char) then return t end
				end
			end
		end
	end
	if type(getscriptclosure) == "function" then
		for _, child in tool:GetChildren() do
			if child:IsA("Script") or child:IsA("LocalScript") then
				local ok, cl = pcall(getscriptclosure, child)
				if ok and type(cl) == "function" then
					for _, t in _upvalueTables(cl) do
						if validator(t, char) then return t end
					end
				end
			end
		end
	end
	return nil
end
function L._isValidMeleeObj(obj, char)
	if type(obj) ~= "table" then return false end
	local tool = obj.tool
	if not L._isInstance(tool) or not tool:IsA("Tool") or tool.Parent ~= char then return false end
	if not L._isInstance(obj.character) or obj.character ~= char then return false end
	if type(obj.stance) ~= "string" then return false end
	if type(obj.activate) ~= "function" or type(obj.deactivate) ~= "function" or type(obj.swing) ~= "function" then return false end
	return true
end
function L._scanMeleeObj(char)
	local tool = char:FindFirstChildOfClass("Tool")
	return L._controllerFromTool(tool, L._isValidMeleeObj, char)
end
function L._refreshChargeObj(char)
	local obj = L._chargeMeleeObj
	if obj and L._isValidMeleeObj(obj, char) then return obj end
	L._chargeMeleeObj = nil
	local now = tick_()
	if now - L._chargeScanAt < 1.5 then return nil end
	L._chargeScanAt = now
	L._chargeMeleeObj = L._scanMeleeObj(char)
	if L._chargeMeleeObj ~= L._chargeLastObj then
		L._chargeLastObj = L._chargeMeleeObj
		L._chargePrevCharging = false
		L._chargeJustReleased = false
	end
	return L._chargeMeleeObj
end
function L._updateCharge()
	if not L.chargeFastEnabled and L.chargePushMultiplier <= 1 then
		L._chargeMeleeObj = nil
		return
	end
	pcall(function()
		local char = LocalPlayer.Character
		if not char then return end
		local obj = L._refreshChargeObj(char)
		if not obj then return end
		local root = obj.root
		if not L._isInstance(root) or not root:IsA("BasePart") then return end
		local charging = obj.powerHold == true
		if L.chargeFastEnabled and charging and obj.powerHoldScale ~= nil then
			local pt = (obj.Stats and obj.Stats.PowerSwingTime) or 2
			obj.powerHoldScale = tick_() + pt
		end
		if L._chargePrevCharging and not charging then
			L._chargeJustReleased = true
		end
		if L._chargeJustReleased and obj.stance == "Swinging" and L.chargePushMultiplier > 1 then
			local look = root.CFrame.LookVector
			local flat = v3new(look.X, 0, look.Z)
			if flat.Magnitude > 0.001 then
				flat = flat.Unit
				local lunge = (obj.Stats and obj.Stats.LungePower) or 10
				pcall(function()
					root:ApplyImpulse(flat * lunge * L.chargePushMultiplier)
				end)
			end
			L._chargeJustReleased = false
		end
		if obj.stance ~= "Swinging" then
			L._chargeJustReleased = false
		end
		L._chargePrevCharging = charging
	end)
end
L.chargeConn = nil
function L._teardownChargeConn()
	if L.chargeConn then
		L.chargeConn:Disconnect()
		L.chargeConn = nil
	end
	L._chargeMeleeObj = nil
	L._chargeLastObj = nil
	L._chargePrevCharging = false
	L._chargeJustReleased = false
end
function L._ensureChargeConn()
	if L.chargeConn then return end
	L.chargeConn = L.track(RunService.Heartbeat:Connect(function()
		if getgenv()._canRun("thr_chargeFast", 0.03) then
			L._updateCharge()
		end
	end))
end
function L.toggleChargeFast(state)
	L.chargeFastEnabled = state
	if state then
		L._ensureAntiFlingBypass()
	else
		L._teardownAntiFlingBypass()
	end
	if state or L.chargePushMultiplier > 1 then
		L._ensureChargeConn()
	else
		L._teardownChargeConn()
	end
end
function L.setChargePushMultiplier(v)
	L.chargePushMultiplier = v
	if L.chargeFastEnabled or v > 1 then
		L._ensureChargeConn()
	else
		L._teardownChargeConn()
	end
end
L.antiFlingBypass = { enabled = false, charConn = nil, scripts = {} }
local ANTI_FLING_NAME = "Anti-fling/LocalPlat"
local function _disableAntiFling()
	local char = LocalPlayer.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local starter = game:GetService("StarterPlayer")
	local roots = { starter:FindFirstChild("StarterCharacterScripts"), char }
	for _, root in ipairs(roots) do
		if root then
			local ls = root:FindFirstChild(ANTI_FLING_NAME)
			if ls and ls:IsA("LocalScript") and ls.Enabled then
				ls.Enabled = false
				L.antiFlingBypass.scripts[#L.antiFlingBypass.scripts + 1] = ls
			end
		end
	end
	if hrp and type(getconnections) == "function" and type(getupvalues) == "function" then
		for _, conn in ipairs(getconnections(RunService.Stepped)) do
			local fn = conn.Function
			if fn then
				local ok, ups = pcall(getupvalues, fn)
				if ok and type(ups) == "table" and #ups <= 3 then
					for _, u in ipairs(ups) do
						if u == hrp then
							conn:Disconnect()
							break
						end
					end
				end
			end
		end
	end
end
local function _restoreAntiFling()
	for _, ls in ipairs(L.antiFlingBypass.scripts) do
		if ls and ls.Parent then
			ls.Enabled = true
		end
	end
	L.antiFlingBypass.scripts = {}
end
function L._ensureAntiFlingBypass()
	if L.antiFlingBypass.enabled then return end
	L.antiFlingBypass.enabled = true
	_disableAntiFling()
	L.antiFlingBypass.charConn = L.track(LocalPlayer.CharacterAdded:Connect(function()
		task.wait(1)
		_disableAntiFling()
	end))
end
function L._teardownAntiFlingBypass()
	L.antiFlingBypass.enabled = false
	if L.antiFlingBypass.charConn then
		L.antiFlingBypass.charConn:Disconnect()
		L.antiFlingBypass.charConn = nil
	end
	_restoreAntiFling()
end
L.paulyNoMisfire = false
L.paulyMisfireChance = 0
L._paulyFireTarget = nil
L._paulyFireOriginal = nil
L._paulyHookMode = nil
L._paulyFireHooked = false
L._paulyConn = nil
local function _paulyModule()
	local mods = ReplicatedStorage:FindFirstChild("Modules")
	local weapons = mods and mods:FindFirstChild("Weapons")
	return weapons and weapons:FindFirstChild("PaulyGun")
end


function L._hookPaulyFire()
	if L._paulyFireHooked then return end
	local mod = _paulyModule()
	if not mod then return end
	local ok, class = pcall(require, mod)
	if not ok or type(class) ~= "table" or type(class.Fire) ~= "function" then return end
	local target = class.Fire

	L.unhookFn(target)


	local original = nil
	local function apply(self, ...)
		if L.paulyNoMisfire and type(self) == "table" and type(self.Stats) == "table" then
			self.Stats.MisfireChancePercent = L.paulyMisfireChance / 100
		end
		if type(original) ~= "function" then return nil end
		return original(self, ...)
	end
	local prev, mode = L.hookFn(target, apply)
	if not prev then return end
	original = prev
	L._paulyFireTarget = target
	L._paulyFireOriginal = prev
	L._paulyHookMode = mode
	L._paulyFireHooked = true
end
function L._restorePaulyFire()
	if L._paulyFireTarget then


		L.unhookFn(L._paulyFireTarget)
	end
	L._paulyFireHooked = false
	L._paulyFireTarget = nil
	L._paulyFireOriginal = nil
	L._paulyHookMode = nil
end
function L._ensurePaulyConn()
	if L.paulyConn then return end
	L.paulyConn = L.track(RunService.Heartbeat:Connect(function()
		if getgenv()._canRun("thr_paulyMisfire", 0.25) then
			L._hookPaulyFire()
		end
	end))
end
function L._teardownPaulyConn()
	if L.paulyConn then
		L.paulyConn:Disconnect()
		L.paulyConn = nil
	end
end
function L.togglePaulyNoMisfire(state)
	L.paulyNoMisfire = state
	if state then
		L._hookPaulyFire()
		L._ensurePaulyConn()
	else
		L._restorePaulyFire()
		L._teardownPaulyConn()
	end
end
table.insert(L._unloadHandlers, function()
	L._teardownPaulyConn()
	L._restorePaulyFire()
end)
AuraEffectsTab:AddCheckbox("AttackSpeedToggle", { Text = "\u{52A0}\u{5FEB}\u{653B}\u{51FB}\u{901F}\u{5EA6}", Default = false,
	["Callback"] = function(v)
		L.toggleAttackSpeed(v)
	end
})
FeatureSlider(AuraEffectsTab, "AttackSpeedToggle", "AttackSpeedMultiplier", { Text = "\u{653B}\u{51FB}\u{901F}\u{5EA6}\u{500D}\u{6570}", Default = 0.5, Min = 0.5,
	Max = 20, Suffix = " \u{500D}", Rounding = 1,
	["Callback"] = function(v)
		L.attackSpeedMultiplier = v
		if L.attackSpeedEnabled then
			L.updateAttackSpeed()
		end
	end
})
AuraEffectsTab:AddCheckbox("ChargeFastToggle", { Text = "\u{9524}\u{5B50}\u{79D2}\u{84C4}\u{529B}", Default = false,
	["Callback"] = function(v)
		L.toggleChargeFast(v)
	end
})
FeatureSlider(AuraEffectsTab, "ChargeFastToggle", "ChargePushMultiplier", { Text = "\u{84C4}\u{529B}\u{524D}\u{51B2}\u{500D}\u{7387}", Default = 1, Min = 1,
	Max = 15, Suffix = " \u{500D}", Rounding = 1,
	["Callback"] = function(v)
		L.setChargePushMultiplier(v)
	end
})
AuraEffectsTab:AddCheckbox("PaulyNoMisfireToggle", { Text = "\u{4FDD}\u{5229}\u{70AE}\u{514D}\u{54D1}\u{706B}", Default = false,
	["Callback"] = function(v)
		L.togglePaulyNoMisfire(v)
	end
})
FeatureSlider(AuraEffectsTab, "PaulyNoMisfireToggle", "PaulyMisfireChance", { Text = "\u{54D1}\u{706B}\u{6982}\u{7387}", Min = 0, Max = 100, Default = 0, Suffix = " %",
	Rounding = 0,
	["Callback"] = function(Value)
		L.paulyMisfireChance = Value
	end
})
L.fastEquipEnabled = false
L.fastEquipMultiplier = 3
L.fastEquipTracks = setmetatable({}, {__mode = "k"})
L.fastEquipAnimated = setmetatable({}, {__mode = "k"})
L.fastEquipCharConn = nil
L.EQUIP_KEYWORDS = { "equip", "unequip", "holster", "draw", "ready", "weaponup", "weapondown", "pullout", "hammerdownloaded", "hammerloaded", "unloaded", "cock", "chamber", "bolt", "prime" }
L.EQUIP_EXCLUDE = { "reload", "hammerpull" }
function L.fastEquipShouldSpeed(name)
	if not name or name == "" then
		return false
	end
	local lower = name:lower()
	for _, kw in L.EQUIP_EXCLUDE do
		if lower:find(kw, 1, true) then
			return false
		end
	end
	for _, kw in L.EQUIP_KEYWORDS do
		if lower:find(kw, 1, true) then
			return true
		end
	end
	return false
end
function L.fastEquipApply(track)
	if not L.fastEquipEnabled then
		return
	end
	local anim = track.Animation
	if not L.fastEquipShouldSpeed(anim and anim.Name) then
		return
	end
	pcall(function()
		track:AdjustSpeed(L.fastEquipMultiplier)
	end)
end
function L.fastEquipHookTrack(track)
	L.fastEquipTracks[track] = true
	L.fastEquipApply(track)
	track.Stopped:Once(function()
		L.fastEquipTracks[track] = nil
	end)
end
function L.fastEquipHookAnimator(animator)
	if L.fastEquipAnimated[animator] then
		return
	end
	L.fastEquipAnimated[animator] = true
	L.track(animator.AnimationPlayed:Connect(L.fastEquipHookTrack))
	for _, track in animator:GetPlayingAnimationTracks() do
		L.fastEquipHookTrack(track)
	end
end
function L.fastEquipHookChar(char)
	if not char then
		return
	end
	local hum = char:FindFirstChildOfClass("Humanoid") or char:WaitForChild("Humanoid", 5)
	if not hum then
		return
	end
	local animator = hum:FindFirstChildOfClass("Animator")
	if animator then
		L.fastEquipHookAnimator(animator)
	end
	L.track(hum.ChildAdded:Connect(function(c)
		if c:IsA("Animator") then
			L.fastEquipHookAnimator(c)
		end
	end))
end
function L.updateFastEquip()
	if not L.fastEquipEnabled then
		for track in L.fastEquipTracks do
			if track.Parent then
				pcall(function()
					track:AdjustSpeed(1)
				end)
			end
		end
		if L.fastEquipCharConn then
			L.fastEquipCharConn:Disconnect()
			L.fastEquipCharConn = nil
		end
		return
	end
	L.fastEquipHookChar(LocalPlayer.Character)
	if not L.fastEquipCharConn then
		L.fastEquipCharConn = L.track(LocalPlayer.CharacterAdded:Connect(function(char)
			if L.fastEquipEnabled then
				L.fastEquipHookChar(char)
			end
		end))
	end
	if not L.fastEquipHeartbeat then
		L.fastEquipHeartbeat = L.track(RunService.RenderStepped:Connect(function()
			if not L.fastEquipEnabled then
				return
			end
			for track in L.fastEquipTracks do
				if track.Parent then
					local ok, cur = pcall(function()
						return track.Speed
					end)
					if ok and math.abs(cur - L.fastEquipMultiplier) > 0.01 then
						L.fastEquipApply(track)
					end
				else
					L.fastEquipTracks[track] = nil
				end
			end
		end))
	end
end
function L.toggleFastEquip(state)
	L.fastEquipEnabled = state
	L.updateFastEquip()
end
AuraEffectsTab:AddCheckbox("FastEquipToggle", { Text = "\u{5FEB}\u{901F}\u{88C5}\u{5907}", Default = false,
	["Callback"] = function(v)
		L.toggleFastEquip(v)
	end
})
FeatureSlider(AuraEffectsTab, "FastEquipToggle", "FastEquipMultiplier", { Text = "\u{88C5}\u{5907}\u{52A0}\u{901F}\u{500D}\u{7387}", Default = 3, Min = 1,
	Max = 15, Suffix = "x", Rounding = 1,
	["Callback"] = function(v)
		L.fastEquipMultiplier = v
		for track in L.fastEquipTracks do
			if track.Parent then
				L.fastEquipApply(track)
			end
		end
	end
})
L.ladderFastEnabled = false
L.ladderFastMul = 3
L.ladderFastBase = setmetatable({}, {__mode = "k"})
L.ladderFastConn = nil
function L.ladderFastRestore()
	for ap, base in L.ladderFastBase do
		if ap.Parent then
			pcall(function()
				ap.MaxVelocity = base[1]
				ap.Responsiveness = base[2]
			end)
		end
		L.ladderFastBase[ap] = nil
	end
end
function L.ladderFastStep()
	if not L.ladderFastEnabled then
		return
	end
	local char = LocalPlayer.Character
	if not char then
		return
	end
	local ap = char:FindFirstChild("RopeForce")
	if not ap or not ap:IsA("AlignPosition") then
		return
	end
	local base = L.ladderFastBase[ap]
	if not base then
		base = { ap.MaxVelocity, ap.Responsiveness }
		L.ladderFastBase[ap] = base
	end
	local mv = base[1]
	if mv <= 0 then
		mv = 30
	end
	local resp = base[2]
	if resp <= 0 then
		resp = 100
	end
	pcall(function()
		ap.MaxVelocity = mv * L.ladderFastMul
		ap.Responsiveness = math.min(200, resp * L.ladderFastMul)
	end)
end
function L.updateLadderFast()
	if not L.ladderFastEnabled then
		L.ladderFastRestore()
		if L.ladderFastConn then
			L.ladderFastConn:Disconnect()
			L.ladderFastConn = nil
		end
		return
	end
	if not L.ladderFastConn then
		L.ladderFastConn = L.track(RunService.RenderStepped:Connect(L.ladderFastStep))
	end
end
AutoRightGroup:AddCheckbox("LadderFastToggle", { Text = "\u{5FEB}\u{901F}\u{722C}\u{68AF}", Default = false,
	["Callback"] = function(v)
		L.ladderFastEnabled = v
		L.updateLadderFast()
	end
})
FeatureSlider(AutoRightGroup, "LadderFastToggle", "LadderFastMul", { Text = "\u{722C}\u{68AF}\u{500D}\u{7387}", Default = 3, Min = 1, Max = 15, Suffix = "x", Rounding = 1,
	["Callback"] = function(v)
		L.ladderFastMul = v
	end
})
if not L.qingShuiAura then
	L.qingShuiAura = {}
end
L.qingShuiAura.enabled = false
L.qingShuiAura.thread = nil
L.qingShuiAura.lastAttackTime = {}
function L.startQingShuiAura()
	if L.qingShuiAura.thread then
		return
	end
	L.qingShuiAura.enabled = true
	L.qingShuiAura.thread = task.spawn(function()
		while L.qingShuiAura.enabled do
			local weapon = L.getHeldMelee()
			local qsStartRemote = weapon and weapon:FindFirstChild("RemoteEvent")
			local now = tick_()
			if not L._lastQingShuiStartSwing then L._lastQingShuiStartSwing = 0 end
			if not L._lastQingShuiScan then L._lastQingShuiScan = 0 end
			if now - L._lastQingShuiScan >= 0.05 then
				L._lastQingShuiScan = now
				L.qingShuiAura.cachedWeapon = weapon
				L.qingShuiAura.cachedTargets = {}
				if weapon then
					local char = LocalPlayer.Character
					if char then
						local myRoot = char:FindFirstChild("HumanoidRootPart")
						if myRoot then
							local range = getActualRange()
							local zombies = {}
							local folder = workspace:FindFirstChild("Zombies")
							if folder then
								for _, z in folder:GetChildren() do
									if z:IsA("Model") and z:FindFirstChild("HumanoidRootPart") then
										if L.skipSpawningEnabled then
											local state = z:FindFirstChild("State")
											if state and tostring(state.Value) == "Spawn" then
												continue
											end
										end
										if not shouldAttackBarrel(z) then
											continue
										end
										local zPos = z.HumanoidRootPart.Position
										local dist = (zPos - myRoot.Position).Magnitude
										if dist <= range and isTargetInAngle(myRoot, zPos) then
											table.insert(zombies, { zombie = z, dist = dist, pri = L.isAuraPriority(z) })
										end
									end
								end
							end
							if L.attackDraculaEnabled then
								local dracula = findPath(workspace, "Transylvania", "Modes", "Boss", "Dracula")
								if dracula then
									local root = dracula:FindFirstChild("HumanoidRootPart")
									local head = dracula:FindFirstChild("Head")
									if root and head then
										local dPos = root.Position
										local dist = (dPos - myRoot.Position).Magnitude
										if dist <= range and isTargetInAngle(myRoot, dPos) then
											table.insert(zombies, { zombie = dracula, dist = dist })
										end
									end
								end
							end
							table.sort(zombies, function(a, b)
								local pa = a.pri and 1 or 0
								local pb = b.pri and 1 or 0
								if pa ~= pb then
									return pa > pb
								end
								return a.dist < b.dist
							end)
							local toAttack = mathMin(L.attackCount, #zombies)
							local trimmed = {}
							for i = 1, toAttack do
								table.insert(trimmed, zombies[i])
							end
							L.qingShuiAura.cachedTargets = trimmed
						end
					end
				end
			end
			local zombies = (weapon and L.qingShuiAura.cachedWeapon == weapon and L.qingShuiAura.cachedTargets) or {}
			local hasTarget = #zombies > 0
			local startDelay = hasTarget and 0.04 or 0.1
			if qsStartRemote and now - L._lastQingShuiStartSwing >= startDelay then
				L._lastQingShuiStartSwing = now
				pcall(function()
					qsStartRemote:FireServer("Swing", "Side", "Left")
				end)
				if hasTarget then
					task.wait(0.01)
				end
			end
			local attackNow = tick_()
			if hasTarget and weapon then
				local remote = weapon:FindFirstChild("RemoteEvent")
				if remote then
					for i = 1, #zombies do
						local z = zombies[i].zombie
						if not (not L.qingShuiAura.lastAttackTime[z] or attackNow - L.qingShuiAura.lastAttackTime[z] > 0.2) then
							continue
						end
						local head = z:FindFirstChild("Head")
						if head then
							local char2 = LocalPlayer.Character
							local char2headPart = char2 and char2:FindFirstChild("Head")
							local HitPos = head.Position
							local sc5RefRef = char2headPart and (HitPos - char2headPart.Position).Unit or v3new(0, 1, 0)
							remote:FireServer("PrepareSwing")
							remote:FireServer("Swing", "Thrust")
							remote:FireServer("HitZombieZM", z, HitPos, true, HitPos, "Head", sc5RefRef)
							L.qingShuiAura.lastAttackTime[z] = attackNow
						end
					end
				end
				local targets = {}
				for i = 1, #zombies do
					table.insert(targets, zombies[i].zombie)
				end
				L.currentAttackTargets = targets
			else
				L.currentAttackTargets = {}
			end
			task.wait(hasTarget and 0.01 or 0.1)
		end
	end)
end
function L.stopQingShuiAura()
	L.qingShuiAura.enabled = false
	if L.qingShuiAura.thread then
		task.cancel(L.qingShuiAura.thread)
		L.qingShuiAura.thread = nil
	end
	L.qingShuiAura.lastAttackTime = {}
end
L.onCharacterAdded(function()
	task.wait(0.5)
	if L.showRangeVisuals then
		L.startRangeVisuals()
	end
end)
do
	local function onLibraryUnload()
		L.stopRangeVisuals()
		L.stopIndicatorUpdater()
		pcall(function() L.teardownAimVisual(PVP) end)
		pcall(function() L.teardownAimVisual(L.SilentAim) end)
		L.stopSmartAuraThread()
		if L.auraEnabled then
			L.stopAura()
		end
		if L.tpAbove then
			L.tpAbove.stop()
		end
		if L.qingShuiAura and L.qingShuiAura.enabled then
			L.stopQingShuiAura()
		end
		if L.destroyHorseFlyUI then
			pcall(L.destroyHorseFlyUI)
		end
		if L.grenadeESP and L.grenadeESP.stop then
			pcall(L.grenadeESP.stop)
		end
		if L.grenadeTrajectory and L.grenadeTrajectory.stop then
			pcall(L.grenadeTrajectory.stop)
		end
	end
	table.insert(L._unloadHandlers, onLibraryUnload)
end
do
	local SB = { listing = {}, grab = false, grabServer = nil, fType = "all", fPlat = "all", fRegion = "all",
		fFull = "all", fMode = "all", fMap = "all", sort = "ping", lastRefresh = 0, lastSignature = "",
		nameCache = {}
	}
	local MAP_IMG = { Hougoumont = "rbxassetid://86054378087827", ["Vardohus Fortress"] = "rbxassetid://118308553092225",
		["Vard\u{F8}hus Fortress"] = "rbxassetid://118308553092225", Leipzig = "rbxassetid://14218748180",
		["La ferme d'En-Haut"] = "rbxassetid://12627426568", ["Foggy Field"] = "rbxassetid://13198233009",
		Foggy = "rbxassetid://13198233009", ["Catacombes de Paris"] = "rbxassetid://13396215031",
		Catacombes = "rbxassetid://13396215031", ["San Sebastian"] = "rbxassetid://14244856544",
		["Sleepy Hollow"] = "rbxassetid://15073802563", Kaub = "rbxassetid://15592457669",
		["La Haye Sainte"] = "rbxassetid://15593365523", ["Tyrolean Village"] = "rbxassetid://16850469956",
		["Tyrol Village"] = "rbxassetid://16850469956", Berezina = "rbxassetid://17099380022",
		Westpoint = "rbxassetid://18294276888", Copenhagen = "rbxassetid://18149188747",
		Roscoff = "rbxassetid://97129498415169", London = "rbxassetid://132038091018985",
		Westminster = "rbxassetid://79164008145624", Transylvania = "rbxassetid://115283373372531"
	}
local MAP_LABELS = {
	["Hougoumont"] = "\u{4E4C}\u{53E4}\u{8499}",
	["La Haye Sainte"] = "\u{5723}\u{5C71}",
	["La ferme d'En-Haut"] = "\u{4E0A}\u{519C}\u{573A}",
	["Leipzig"] = "\u{83B1}\u{6BD4}\u{9521}",
	["Berezina"] = "\u{522B}\u{5217}\u{6D25}\u{7EB3}",
	["San Sebastian"] = "\u{5723}\u{585E}\u{5DF4}\u{65AF}\u{8482}\u{5B89}",
	["Kaub"] = "\u{8003}\u{5E03}",
	["Copenhagen"] = "\u{54E5}\u{672C}\u{54C8}\u{6839}",
	["Roscoff"] = "\u{7F57}\u{65AF}\u{79D1}\u{592B}",
	["Catacombes"] = "\u{5730}\u{4E0B}\u{5893}\u{7A74}",
	["Catacombes de Paris"] = "\u{5DF4}\u{9ECE}\u{5730}\u{4E0B}\u{5893}\u{7A74}",
	["Vardohus Fortress"] = "\u{74E6}\u{5C14}\u{5FB7}\u{5821}",
	["Vard\u{F8}hus Fortress"] = "\u{74E6}\u{5C14}\u{5FB7}\u{5821}",
	["Saint Petersburg"] = "\u{5723}\u{5F7C}\u{5F97}\u{5821}",
	["St Petersburg"] = "\u{5723}\u{5F7C}\u{5F97}\u{5821}",
	["Foggy Field"] = "\u{8FF7}\u{96FE}\u{539F}\u{91CE}",
	["Foggy"] = "\u{8FF7}\u{96FE}",
	["Tyrolean Village"] = "\u{8482}\u{7F57}\u{5C14}\u{6751}",
	["Tyrol Village"] = "\u{8482}\u{7F57}\u{5C14}\u{6751}",
	["Sleepy Hollow"] = "\u{6C89}\u{7761}\u{8C37}",
	["Road to Sleepy Hollow"] = "\u{6C89}\u{7761}\u{8C37}\u{4E4B}\u{8DEF}",
	["Transylvania"] = "\u{7279}\u{5170}\u{897F}\u{74E6}\u{5C3C}\u{4E9A}",
	["Test Zone"] = "\u{6D4B}\u{8BD5}\u{533A}",
	["Blox Event"] = "Blox\u{6D3B}\u{52A8}",
	["200 Years Later"] = "200\u{5E74}\u{540E}",
	["London"] = "\u{4F26}\u{6566}",
	["Westminster"] = "\u{5A01}\u{65AF}\u{654F}\u{65AF}\u{7279}",
	["Moss Ironworks"] = "\u{83AB}\u{65AF}\u{94C1}\u{5382}",
	["Aspern-Essling"] = "\u{963F}\u{65AF}\u{4F69}\u{6069}",
	["Farm to the West"] = "\u{897F}\u{90E8}\u{519C}\u{573A}",
	["The Alamo"] = "\u{963F}\u{62C9}\u{83AB}",
	["Cabin"] = "\u{6728}\u{5C4B}",
	["Westpoint"] = "\u{897F}\u{70B9}",
	["Town of Robloxia"] = "\u{7F57}\u{5E03}\u{7F57}\u{514B}\u{5E0C}\u{4E9A}\u{9547}",
	["La Rothi\u{E8}re Fields"] = "\u{62C9}\u{7F57}\u{8482}\u{57C3}\u{6218}\u{573A}",
	["Jutland Defense"] = "\u{65E5}\u{5FB7}\u{5170}\u{9632}\u{5FA1}",
	["Trafalgar House"] = "\u{7279}\u{62C9}\u{6CD5}\u{52A0}\u{5B85}\u{90B8}"
}

local MODE_LABELS = {
	["Endless"] = "\u{65E0}\u{5C3D}",
	["Siege"] = "\u{56F4}\u{653B}",
	["Objective"] = "\u{76EE}\u{6807}",
	["Conquest"] = "\u{5F81}\u{670D}",
	["VIP"] = "\u{62A4}\u{9001}",
	["Holdout"] = "\u{575A}\u{5B88}",
	["CrusadersEndless"] = "\u{5341}\u{5B57}\u{519B}\u{B7}\u{65E0}\u{5C3D}",
	["CrusadersHoldout"] = "\u{5341}\u{5B57}\u{519B}\u{B7}\u{575A}\u{5B88}",
	["Crusaders"] = "\u{5341}\u{5B57}\u{519B}",
	["Blox Event"] = "Blox\u{6D3B}\u{52A8}",
	["200YearsLater"] = "200\u{5E74}\u{540E}",
	["200 Years Later"] = "200\u{5E74}\u{540E}",
	["Hardcore"] = "\u{786C}\u{6838}",
	["Game Night"] = "\u{6E38}\u{620F}\u{4E4B}\u{591C}"
}

local REGION_LABELS = {
	["us east"] = "\u{7F8E}\u{4E1C}",
	["us west"] = "\u{7F8E}\u{897F}",
	["us south"] = "\u{7F8E}\u{5357}",
	["us central"] = "\u{7F8E}\u{4E2D}",
	["canada"] = "\u{52A0}\u{62FF}\u{5927}",
	["united kingdom"] = "\u{82F1}\u{56FD}",
	["germany"] = "\u{5FB7}\u{56FD}",
	["france"] = "\u{6CD5}\u{56FD}",
	["netherlands"] = "\u{8377}\u{5170}",
	["poland"] = "\u{6CE2}\u{5170}",
	["singapore"] = "\u{65B0}\u{52A0}\u{5761}",
	["hong kong"] = "\u{9999}\u{6E2F}",
	["japan"] = "\u{65E5}\u{672C}",
	["tokyo"] = "\u{4E1C}\u{4EAC}",
	["india"] = "\u{5370}\u{5EA6}",
	["australia"] = "\u{6FB3}\u{5927}\u{5229}\u{4E9A}",
	["brazil"] = "\u{5DF4}\u{897F}"
}

	local MODE_MAPS = { 
		holdout = { Berezina = true, ["Saint Petersburg"] = true, ["Trafalgar House"] = true,
			["Vard\u{F8}hus Fortress"] = true, ["Vardohus Fortress"] = true
		},
		
		endless = { Hougoumont = true, ["La Haye Sainte"] = true, ["La ferme d'En-Haut"] = true,
			["Tyrolean Village"] = true
		},
		
		objective = { ["Catacombes de Paris"] = true, Copenhagen = true, Kaub = true, Leipzig = true, London = true,
			["Moss Ironworks"] = true, Roscoff = true, ["San Sebastian"] = true, Westminster = true
		}
	}
	local serverScroll
	local function platformTag(s)
		if s.CustomInfo then
			return "Custom"
		end
		local p = string.lower(tostring(s.Platform or ""))
		if s.VCOnly or p == "vc only" then
			return "VC"
		end
		if p == "mobile" then
			return "Mobile"
		end
		if p == "hardcore" then
			return "Hardcore"
		end
		if p ~= "" then
			return s.Platform
		end
		return "PC"
	end
	local function passesFilter(s, skipMap)
		if string.lower(tostring(s.Platform or "")) == "game night" then
			return false
		end
		if SB.fType == "official" and s.CustomInfo then
			return false
		end
		if SB.fType == "custom" and not s.CustomInfo then
			return false
		end
		if SB.fPlat ~= "all" then
			local p = string.lower(tostring(s.Platform or ""))
			local m
			if SB.fPlat == "pc" then
				m = not s.VCOnly and p ~= "mobile" and p ~= "vc only" and p ~= "hardcore"
			elseif SB.fPlat == "mobile" then
				m = p == "mobile"
			elseif SB.fPlat == "vc" then
				m = s.VCOnly or p == "vc only"
			elseif SB.fPlat == "hardcore" then
				m = p == "hardcore"
			end
			if not m then
				return false
			end
		end
		if SB.fRegion ~= "all" then
			local r = string.lower(tostring(s.Region or ""))
			local _tw0 = SB.fRegion == "us"
			if _tw0 and r ~= "us east" and r ~= "us west" and r ~= "us south" and r ~= "us central"
				or not _tw0 and r ~= SB.fRegion
			then
				return false
			end
		end
		if SB.fFull == "full" and (s.Players or 0) < 20 then
			return false
		end
		if SB.fFull == "open" and (s.Players or 0) >= 20 then
			return false
		end
		if SB.fMode ~= "all" then
			local wl = MODE_MAPS[SB.fMode]
			if wl and not wl[tostring(s.Map or "")] then
				return false
			end
		end
		if not skipMap and SB.fMap ~= "all" and tostring(s.Map or "") ~= SB.fMap then
			return false
		end
		return true
	end
	local function sortedList()
		local out = {}
		for _, s in SB.listing do
			if passesFilter(s) then
				out[#out + 1] = s
			end
		end
		local function wv(s)
			return s.Gamemode == "Endless" and s.Wave or 0
		end
		if SB.sort == "players" then
			table.sort(out, function(a, b)
				return (a.Players or 0) > (b.Players or 0)
			end)
		elseif SB.sort == "wave_high" then
			table.sort(out, function(a, b)
				return wv(a) > wv(b)
			end)
		else
			table.sort(out, function(a, b)
				return (a.Distance or 999999) < (b.Distance or 999999)
			end)
		end
		return out
	end
	local function joinServer(server, serverFunc)
		if not serverFunc or not server then
			return false
		end
		local info = { Type = "Normal", ID = server.JobId }
		local isMobile, isVC, isHard = false, false, false
		if server.CustomInfo then
			info.Type = "Custom"
			local serverVal = server.CustomInfo.ReservedCode
			info.ID = serverVal or server.JobId
		end
		local plat = string.lower(tostring(server.Platform or ""))
		if plat == "mobile" then
			isMobile = true
		else
			if plat == "vc only" or server.VCOnly then
				isVC = true
			elseif plat == "hardcore" then
				isHard = true
			end
		end
		return pcall(function()
			serverFunc:InvokeServer("Join", info, isMobile, isVC, isHard)
		end)
	end
	local function buildRow(parent, serverFunc, server, index, existing)
		local row = existing
		if row then
			for _, child in row:GetChildren() do
				if child:IsA("GuiObject") then
					child:Destroy()
				end
			end
			row.LayoutOrder = index
		else
			row = New("Frame", { BackgroundColor3 = Library.Scheme.MainColor, BackgroundTransparency = 0.2,
				Size = UDim2.new(1, -8, 0, 56), LayoutOrder = index
			})
			New("UICorner", { CornerRadius = UDim.new(0, 6) }, row)
			New("UIStroke", { Color = Library.Scheme.OutlineColor }, row)
		end
		local mapImg = MAP_IMG[server.Map]
		if mapImg then
			local img = New("ImageLabel", { BackgroundColor3 = Library.Scheme.DarkColor, BackgroundTransparency = 0.2, Image = mapImg,
				Size = UDim2.fromOffset(48, 48), Position = UDim2.fromOffset(4, 4)
			}, row)
			New("UICorner", { CornerRadius = UDim.new(0, 4) }, img)
		end
		local mapName = server.Map or "?"
		mapName = MAP_LABELS[mapName] or mapName
		New("TextLabel", { BackgroundTransparency = 1, Size = UDim2.new(1, -140, 0, 20), Position = UDim2.fromOffset(60, 4),
			Text = mapName, TextSize = 14, Font = Enum.Font.GothamBold, TextColor3 = Color3.new(1, 1, 1),
			TextXAlignment = Enum.TextXAlignment.Left
		}, row)
		local gm = server.Gamemode or "?"
		gm = MODE_LABELS[gm] or gm
		if server.Wave and server.Wave > 0 then
			gm = gm .. " \u{B7} \u{6CE2}" .. server.Wave
		end
		local rgn = tostring(server.Region or "")
		local lr = string.lower(rgn)
		rgn = REGION_LABELS[lr] or rgn
		local info = New("TextLabel", { BackgroundTransparency = 1, Size = UDim2.new(1, -140, 0, 28), Position = UDim2.fromOffset(60, 24),
			TextSize = 11, Font = Enum.Font.Gotham, TextColor3 = c3rgb(160, 160, 180),
			TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true
		}, row)
		local parts = {}
		parts[#parts + 1] = gm
		parts[#parts + 1] = (server.Players or 0) .. "/20"
		parts[#parts + 1] = platformTag(server)
		if rgn ~= "" then
			parts[#parts + 1] = rgn
		end
		info.Text = table.concat(parts, " \u{B7} ")
		local joinBtn = New("TextButton", { Size = UDim2.fromOffset(60, 22), Position = UDim2.new(1, -70, 0, 6),
			BackgroundColor3 = Library.Scheme.AccentColor, Text = "\u{52A0}\u{5165}",
			TextColor3 = c3rgb(11, 11, 14), TextSize = 12, Font = Enum.Font.GothamBold
		}, row)
		New("UICorner", { CornerRadius = UDim.new(0, 4) }, joinBtn)
		local grabBtn = New("TextButton", { Size = UDim2.fromOffset(60, 20), Position = UDim2.new(1, -70, 0, 31),
			BackgroundColor3 = c3rgb(200, 80, 60), Text = "\u{62A2}", TextColor3 = Color3.new(1, 1, 1),
			TextSize = 11, Font = Enum.Font.GothamBold
		}, row)
		New("UICorner", { CornerRadius = UDim.new(0, 4) }, grabBtn)
		L.track(joinBtn.MouseButton1Click:Connect(function()
			joinServer(server, serverFunc)
		end))
		L.track(grabBtn.MouseButton1Click:Connect(function()
			if SB.grab and SB.grabServer == server then
				SB.grab = false
				SB.grabServer = nil
				grabBtn.Text = "\u{62A2}"
			else
				SB.grab = true
				SB.grabServer = server
				grabBtn.Text = "\u{505C}"
				task.spawn(function()
					while SB.grab and SB.grabServer == server do
						joinServer(server, serverFunc)
						task.wait(1)
					end
				end)
			end
		end))
		local rowHit = New("TextButton", { BackgroundTransparency = 1, Size = UDim2.new(1, -80, 1, 0), Text = "" }, row)
		L.track(rowHit.MouseButton1Click:Connect(function()
			if not server.PlayerListing or #server.PlayerListing == 0 then
				return
			end
			local names = {}
			for _, uid in server.PlayerListing do
				local key = tostring(uid)
				local cached = SB.nameCache[key]
				if cached == nil then
					local ok, n = pcall(function()
						return Players:GetNameFromUserIdAsync(uid)
					end)
					cached = ok and tostring(n) or key
					SB.nameCache[key] = cached
				end
				names[#names + 1] = cached
			end
			L.notify(TranslateText("\u{670D}\u{52A1}\u{5668}\u{73A9}\u{5BB6}") .. ": " .. table.concat(names, ", "), 4)
		end))
		row.Parent = parent
		return row
	end
	local function renderList(scroll, serverFunc)
		if not scroll or not scroll.Parent then
			return
		end
		local signature = table.concat({ SB.sort, SB.fType, SB.fMode, SB.fPlat, SB.fFull, SB.fRegion,
			tostring(#SB.listing), SB.listing[1] and tostring(SB.listing[1].JobId) or "" }, "|")
		if signature == SB.lastSignature then
			return
		end
		SB.lastSignature = signature
		SB.rowPool = SB.rowPool or {}
		local list = sortedList()
		if #list == 0 then
			for i = 1, #SB.rowPool do
				if SB.rowPool[i] then
					SB.rowPool[i]:Destroy()
					SB.rowPool[i] = nil
				end
			end
			New("TextLabel", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 60),
				Text = TranslateText("\u{6682}\u{65E0}\u{670D}\u{52A1}\u{5668}\u{6216}\u{6B63}\u{5728}\u{52A0}\u{8F7D}..."),
				TextColor3 = c3rgb(160, 160, 180), TextSize = 14, Font = Enum.Font.Gotham
			}, scroll)
			return
		end
		local count = mathMin(#list, 120)
		for i = 1, count do
			SB.rowPool[i] = buildRow(scroll, serverFunc, list[i], i, SB.rowPool[i])
		end
		for i = count + 1, #SB.rowPool do
			if SB.rowPool[i] then
				SB.rowPool[i]:Destroy()
				SB.rowPool[i] = nil
			end
		end
	end
	local function requestServerRender(scroll, serverFunc)
		if SB.renderPending then
			return
		end
		SB.renderPending = true
		task.defer(function()
			SB.renderPending = false
			renderList(scroll, serverFunc)
		end)
	end
	local SBEvent = ReplicatedStorage:FindFirstChild("ServerBrowserEvent")
	local SBFunc = ReplicatedStorage:FindFirstChild("ServerBrowserFunc")
	local function requestServerRefresh(force)
		local now = tick_()
		if not force and now - SB.lastRefresh < 1.5 then
			return false
		end
		SB.lastRefresh = now
		pcall(function() SBEvent:FireServer("Refresh") end)
		return true
	end
	if not SBEvent or not SBFunc then
		local miss = Tabs.Server:AddGroupbox({ Side = "Left", Name = "\u{670D}\u{52A1}\u{5668}", IconName = "server",
			Description = "\u{5F53}\u{524D}\u{6E38}\u{620F}\u{4E0D}\u{652F}\u{6301}"
		})
		miss:AddLabel("\u{5F53}\u{524D}\u{6E38}\u{620F}\u{4E2D}\u{4E0D}\u{5B58}\u{5728}\u{670D}\u{52A1}\u{5668}\u{6D4F}\u{89C8}\u{63A5}\u{53E3}")
	else
		local ServerGroup = Tabs.Server:AddGroupbox({ Side = "Left", Name = "\u{670D}\u{52A1}\u{5668}\u{6D4F}\u{89C8}\u{5668}", IconName = "search",
			Description = "\u{670D}\u{52A1}\u{5668}\u{9009}\u{62E9}"
		})
		ServerGroup:AddInput("SBSearchInput", { Text = "\u{73A9}\u{5BB6}\u{7528}\u{6237}\u{540D}", Default = "",
			Placeholder = "\u{8F93}\u{5165}\u{7528}\u{6237}\u{540D}\u{540E}\u{70B9}[\u{641C}\u{7D22}\u{52A0}\u{5165}]",
			Numeric = false, Finished = false, ClearTextOnFocus = false, ["Callback"] = function(v) end
		})
		ServerGroup:AddButton({ 
			Text = "\u{641C}\u{7D22}\u{5E76}\u{52A0}\u{5165}\u{8BE5}\u{73A9}\u{5BB6}\u{6240}\u{5728}\u{670D}\u{52A1}\u{5668}",
			["Func"] = function()
				local name = Options.SBSearchInput.Value
				if not name or name == "" then
					return
				end
				task.spawn(function()
					local ok, uid = pcall(function()
						return Players:GetUserIdFromNameAsync(name)
					end)
					if not ok or not uid then
						return
					end
					if #SB.listing == 0 then
						requestServerRefresh(true)
						local deadline = tick_() + 6
						while #SB.listing == 0 and tick_() < deadline do
							task.wait(0.25)
						end
					end
					local ts = tostring(uid)
					for _, s in SB.listing do
						if s.PlayerListing then
							for _, p in s.PlayerListing do
								if tostring(p) == ts then
									joinServer(s, SBFunc)
									return
								end
							end
						end
					end
				end)
			end
		})
		ServerGroup:AddButton({ Text = "\u{5237}\u{65B0}\u{670D}\u{52A1}\u{5668}\u{5217}\u{8868}",
			["Func"] = function()
				requestServerRefresh(true)
			end
		})
		ServerGroup:AddDivider()
		ServerGroup:AddDropdown("SBSortDropdown", { Text = "\u{6392}\u{5E8F}\u{65B9}\u{5F0F}",
			Values = { "\u{5EF6}\u{8FDF}\u{4F4E}\u{2192}\u{9AD8}", "\u{4EBA}\u{6570}\u{591A}\u{2192}\u{5C11}",
				"\u{65E0}\u{5C3D}\u{6CE2}\u{9AD8}\u{2192}\u{4F4E}"
			},
			 Value = "\u{5EF6}\u{8FDF}\u{4F4E}\u{2192}\u{9AD8}",
			["Callback"] = function(v)
				if v == "\u{4EBA}\u{6570}\u{591A}\u{2192}\u{5C11}" then
					SB.sort = "players"
				elseif v == "\u{65E0}\u{5C3D}\u{6CE2}\u{9AD8}\u{2192}\u{4F4E}" then
					SB.sort = "wave_high"
				else
					SB.sort = "ping"
				end
				requestServerRender(serverScroll, SBFunc)
			end
		})
		ServerGroup:AddDropdown("SBTypeDropdown", { Text = "\u{670D}\u{52A1}\u{5668}\u{7C7B}\u{578B}",
			Values = { "\u{5168}\u{90E8}", "\u{516C}\u{670D}", "\u{81EA}\u{5B9A}\u{4E49}" },
			Value = "\u{5168}\u{90E8}",
			["Callback"] = function(v)
				if v == "\u{516C}\u{670D}" then
					SB.fType = "official"
				elseif v == "\u{81EA}\u{5B9A}\u{4E49}" then
					SB.fType = "custom"
				else
					SB.fType = "all"
				end
				requestServerRender(serverScroll, SBFunc)
			end
		})
		ServerGroup:AddDropdown("SBModeDropdown", { Text = "\u{6E38}\u{620F}\u{6A21}\u{5F0F}",
			Values = { "\u{5168}\u{90E8}", "\u{65E0}\u{5C3D}", "\u{63A8}\u{8FDB}", "\u{575A}\u{5B88}" },
			Value = "\u{5168}\u{90E8}",
			["Callback"] = function(v)
				if v == "\u{65E0}\u{5C3D}" then
					SB.fMode = "endless"
				elseif v == "\u{63A8}\u{8FDB}" then
					SB.fMode = "objective"
				elseif v == "\u{575A}\u{5B88}" then
					SB.fMode = "holdout"
				else
					SB.fMode = "all"
				end
				requestServerRender(serverScroll, SBFunc)
			end
		})
		ServerGroup:AddDropdown("SBPlatformDropdown", { Text = "\u{5E73}\u{53F0}",
			Values = { "\u{5168}\u{5E73}\u{53F0}", "PC", "\u{79FB}\u{52A8}", "\u{8BED}\u{97F3}", "\u{786C}\u{6838}" },
			Value = "\u{5168}\u{5E73}\u{53F0}",
			["Callback"] = function(v)
				if v == "PC" then
					SB.fPlat = "pc"
				elseif v == "\u{79FB}\u{52A8}" then
					SB.fPlat = "mobile"
				elseif v == "\u{8BED}\u{97F3}" then
					SB.fPlat = "vc"
				elseif v == "\u{786C}\u{6838}" then
					SB.fPlat = "hardcore"
				else
					SB.fPlat = "all"
				end
				requestServerRender(serverScroll, SBFunc)
			end
		})
		ServerGroup:AddDropdown("SBFullDropdown", { Text = "\u{6EE1}\u{5458}\u{72B6}\u{6001}",
			Values = { "\u{4E0D}\u{9650}", "\u{672A}\u{6EE1}", "\u{5DF2}\u{6EE1}" }, Value = "\u{4E0D}\u{9650}",
			["Callback"] = function(v)
				if v == "\u{672A}\u{6EE1}" then
					SB.fFull = "open"
				elseif v == "\u{5DF2}\u{6EE1}" then
					SB.fFull = "full"
				else
					SB.fFull = "all"
				end
				requestServerRender(serverScroll, SBFunc)
			end
		})
		ServerGroup:AddDropdown("SBRegionDropdown", { Text = "\u{5730}\u{533A}",
			Values = { "\u{5168}\u{90E8}", "\u{7F8E}\u{56FD}", "\u{9999}\u{6E2F}", "\u{65E5}\u{672C}",
				"\u{65B0}\u{52A0}\u{5761}", "\u{5FB7}\u{56FD}", "\u{82F1}\u{56FD}"
			},
			 Value = "\u{5168}\u{90E8}",
			["Callback"] = function(v)
				local m = { ["\u{7F8E}\u{56FD}"] = "us", ["\u{9999}\u{6E2F}"] = "hong kong", ["\u{65E5}\u{672C}"] = "japan",
					["\u{65B0}\u{52A0}\u{5761}"] = "singapore", ["\u{5FB7}\u{56FD}"] = "germany",
					["\u{82F1}\u{56FD}"] = "united kingdom"
				}
				SB.fRegion = m[v] or "all"
				requestServerRender(serverScroll, SBFunc)
			end
		})
		local ListGroup = Tabs.Server:AddGroupbox({ Side = "Right", Name = "\u{670D}\u{52A1}\u{5668}\u{5217}\u{8868}", IconName = "list",
			Description = "\u{670D}\u{52A1}\u{5668}\u{52A0}\u{5165}"
		})
		local wrapper = New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0) })
		local scroll = New("ScrollingFrame", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, BorderSizePixel = 0,
			ScrollBarThickness = 4, ScrollBarImageColor3 = Library.Scheme.OutlineColor,
			CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y
		}, wrapper)
		New("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, scroll)
		ListGroup:AddUIPassthrough("SBListHolder", { Instance = wrapper, Height = 520 })
		serverScroll = scroll
		L.track(SBEvent.OnClientEvent:Connect(function(method, data)
			if method == "ReturnListing" and type(data) == "table" then
				SB.listing = data
				requestServerRender(serverScroll, SBFunc)
			end
		end))
		task.delay(0.5, function()
			requestServerRefresh(false)
		end)
	end
end
local MenuGroup = Tabs.Settings:AddGroupbox({ Side = "Left", Name = "\u{83DC}\u{5355}" })
MenuGroup:AddDropdown("InterfaceLanguage", { Text = "\u{8BED}\u{8A00} / Language", Values = { "\u{4E2D}\u{6587}", "English" }, Default = 1,
	["Callback"] = function(value)
		SetInterfaceLanguage(value)
	end
})
Options.InterfaceLanguage:OnChanged(function()
	SetInterfaceLanguage(Options.InterfaceLanguage.Value)
end)
do
	local statusLabel = MenuGroup:AddLabel("")
	local function refresh()
		local ts = L.translationStatus or {}
		local text
		if ts.ok then
			text = ("Translation data: %d entries, %d fragments (%s)"):format(ts.entries or 0, ts.fragments or 0,
				tostring(ts.source or "loaded"))
		elseif ts.loaded then
			text = "Translation data: failed (" .. tostring(ts.error or "no data") .. ")"
		else
			text = "Translation data: loading…"
		end
		statusLabel:SetText(text)
	end
	L.refreshTranslationLabel = refresh
	refresh()
end
do
	local CompactModeToggle = MenuGroup:AddCheckbox(
			"CompactMode",
			{ Text = "\u{7D27}\u{51D1}\u{4FA7}\u{8FB9}\u{680F} / Compact Sidebar", Default = false,
				["Callback"] = function(value)
					pcall(function()
						Window:SetCompact(value)
					end)
				end
			}
		)
		or Toggles.CompactMode
	if CompactModeToggle then
		CompactModeToggle:OnChanged(function()
			pcall(function()
				Window:SetCompact(CompactModeToggle.Value)
			end)
		end)
	end
end
MenuGroup:AddCheckbox("KeybindBarToggle", { Text = "\u{542F}\u{7528}\u{5FEB}\u{6377}\u{680F} / Keybind Bar", Default = false,
	["Callback"] = function(Value)
		pcall(function()
			if Library.KeybindFrame then
				Library.KeybindFrame.Visible = Value
			end
		end)
	end
})
table.insert(L._unloadHandlers, function()
	L.sharedClear("SkinHubLoaded")
	L.sharedClear("SkinHubInstance")
	local function safeDisconnect(conn)
		if conn and typeof(conn) == "RBXScriptConnection" and conn.Connected then
			conn:Disconnect()
		end
	end
	safeDisconnect(L.autoCollectConnection)
	safeDisconnect(L.autoCannon and L.autoCannon.connection)
	safeDisconnect(L.LondonBoardAuto and L.LondonBoardAuto.heartbeat)
	safeDisconnect(PVP and PVP.meleeConn)
	safeDisconnect(L.SilentAim and L.SilentAim.SilentAimUpdateConn)
	safeDisconnect(L.SilentAim and L.SilentAim._zombieConn)
	safeDisconnect(L.SilentAim and L.SilentAim._headlessConn)
	safeDisconnect(L.autoShootZombie and L.autoShootZombie.trackedConn)
	safeDisconnect(L.axeStunConnection)
	safeDisconnect(L.rollTiltConn)
	safeDisconnect(L.spin and L.spin.connection)
	safeDisconnect(L.thirdPerson and L.thirdPerson.connection)
	safeDisconnect(L.invert and L.invert.conn)
	safeDisconnect(L.bigHead and L.bigHead.connection)
	safeDisconnect(L.animLoop1205Connection)
	safeDisconnect(L.AntiGrab and L.AntiGrab.connection)
	pcall(function()
		if L.instantPromptsEnabled then
			L.instantPromptsToggle(false)
		end
	end)
	safeDisconnect(L.infectionUpdateConn)
	safeDisconnect(L.jobUpdateConn)
	safeDisconnect(L.boomDraw and L.boomDraw.connection)
	safeDisconnect(L.bulletDisplay and L.bulletDisplay.connection)
	safeDisconnect(L.bulletDisplay and L.bulletDisplay.cameraConn)
	safeDisconnect(L.pingDisplay and L.pingDisplay.conn)
	safeDisconnect(L.infectionRemover and L.infectionRemover.conn)
	safeDisconnect(L.bombRange and L.bombRange.conn)
	safeDisconnect(L.handMortar and L.handMortar.conn)
	safeDisconnect(L.zombieESPHeartbeatConn)
	pcall(function()
		if L._themeWatchConns then
			for _, c in L._themeWatchConns do
				safeDisconnect(c)
			end
			L._themeWatchConns = {}
		end
	end)
	safeDisconnect(L._antiFlyStepped)
	pcall(function()
		if L._homeClockThread then
			task.cancel(L._homeClockThread)
			L._homeClockThread = nil
		end
	end)
	pcall(function()
		if L._hitboxThread then
			task.cancel(L._hitboxThread)
			L._hitboxThread = nil
		end
	end)
	pcall(function()
		local tmp50 = getgenv and getgenv()
		local g = tmp50
		local sc25Ref = tmp50 and g.__SkinHubFlyDrag
		local d = sc25Ref
		if sc25Ref then
			for _, c in d do
				safeDisconnect(c)
			end
		end
		if g then
			g.__SkinHubFlyDrag = nil
		end
	end)
	pcall(function()
		if ESPLibrary then
			pcall(function() ESPLibrary:Clear() end)
			if type(ESPLibrary.Destroy) == "function" then
				pcall(function() ESPLibrary:Destroy() end)
			else
				for _, f in { ESPLibrary.ActiveFolder, ESPLibrary.MainGUI, ESPLibrary.BillboardGUI, ESPLibrary.StorageFolder } do
					pcall(function() if f then f:Destroy() end end)
				end
				if getgenv then
					getgenv().mstudio45_ESP = nil
				end
			end
		end
	end)
	safeDisconnect(L.CoordSpeed and L.CoordSpeed.Connection)
	safeDisconnect(speedHeartbeatConn)
	safeDisconnect(L.AutoJump and L.AutoJump.Connection)
	safeDisconnect(L.JumpMod and L.JumpMod.AntiFallConn)
	pcall(function()
		if L.oneClick and L.oneClick.ui then
			L.oneClick.ui:Destroy()
		end
	end)
	pcall(function()
		if L.flyAway and L.flyAway.screenGui then
			L.flyAway.screenGui:Destroy()
		end
	end)
	pcall(function()
		if L.invisTool and L.invisTool.ui then
			L.invisTool.ui:Destroy()
		end
	end)
	pcall(function()
		if L.boxerUI then
			L.boxerUI:Destroy()
		end
	end)
	pcall(function()
		local pg = LocalPlayer:FindFirstChild("PlayerGui")
		local pgskinHubESPTagsPart = pg and pg:FindFirstChild("SkinHubESPTags")
		local h = pgskinHubESPTagsPart
		if pgskinHubESPTagsPart then
			h:Destroy()
		end
	end)
	getgenv().SkinHubCleanupAll = function()
		local function field(container, key)
			return type(container) == "table" and container[key] or nil
		end
		local function release(handle)
			local kind = typeof(handle)
			if kind == "thread" then
				task.cancel(handle)
			elseif kind == "RBXScriptConnection" then
				handle:Disconnect()
			end
		end
		local steps = { 
			function()
				if not Toggles then
					return
				end
				for _, toggle in Toggles do
					if toggle and toggle.Value == true and toggle.SetValue then
						pcall(toggle.SetValue, toggle, false)
					end
				end
			end,
			
			function()
				table.clear(L.ZombieWatch._models)
			end,
			
			function()
				local handles = { L.autoDigConnection, L.autoCollectConnection, L._homeClockThread, L._hitboxThread,
					L.smartAuraThread, L.autoRepairLoop, L.attackThread, L.chargeConn, L.paulyConn, field(PVP, "aimConn"), field(PVP, "meleeConn"),
					field(L.qingShuiAura, "thread"), field(L.blackGun, "shootThread"),
					field(L.autoShootZombie, "trackedConn"), field(L.SilentAim, "SilentAimUpdateConn")
				}
				for _, handle in handles do
					pcall(release, handle)
				end
			end,
			
			function()
				L.autoShootZombie.running = false
			end,
			
			function()
				L.SilentAim.Enabled = false
			end,
			
			function()
				L.flyAway.Stop()
			end,
			
			function()
				L.warpFly.stop()
			end,
			
			function()
				if L.tpAbove then
					L.tpAbove.stop()
				end
			end
		}
		for _, step in steps do
			pcall(step)
		end
	end
	pcall(function()
		if L.cavalryUI then
			L.cavalryUI:Destroy()
		end
	end)
	pcall(function()
		if L.zapperUI then
			L.zapperUI:Destroy()
		end
	end)
	pcall(function()
		if L.toggleNewAnimUI then
			L.toggleNewAnimUI(false)
		end
	end)
	pcall(function()
		if L.toggleAnim17871770160UI then
			L.toggleAnim17871770160UI(false)
		end
	end)
end)
do
	local function blackGunCleanup()
		local blackGun = L.blackGun
		if not blackGun then
			return
		end
		if blackGun.shootThread then
			pcall(task.cancel, blackGun.shootThread)
			blackGun.shootThread = nil
		end
		blackGun.enabled = false
		if blackGun.radiusConn then
			pcall(blackGun.radiusConn.Disconnect, blackGun.radiusConn)
			blackGun.radiusConn = nil
		end
		if blackGun.clearRadiusVisuals then
			pcall(blackGun.clearRadiusVisuals)
		end
		if blackGun.radiusVisuals then
			blackGun.radiusVisuals = {}
		end
		if blackGun._velHistory then
			table.clear(blackGun._velHistory)
		end
	end
	blackGunCleanup()
	table.insert(L._unloadHandlers, blackGunCleanup)
end
MenuGroup:AddButton("\u{5378}\u{8F7D}\u{811A}\u{672C}", function()
	pcall(function()
		if Toggles then
			for _, toggle in Toggles do
				if toggle and toggle.Value == true and toggle.SetValue then
					pcall(function()
						toggle:SetValue(false)
					end)
				end
			end
		end
	end)
	Library:Unload()
end)
MenuGroup:AddLabel("\u{83DC}\u{5355}\u{5FEB}\u{6377}\u{952E}"):AddKeyPicker("MenuKeybind", { Default = "RightShift", NoUI = true, Text = "Menu keybind" })
Library.ToggleKeybind = Options.MenuKeybind
pcall(function()
	local BackgroundGroup = Tabs.Settings:AddGroupbox({ Side = "Left", Name = "\u{80CC}\u{666F}\u{56FE}\u{8BBE}\u{7F6E}" })
	BackgroundGroup:AddDropdown("BackgroundImageDropdown", { Text = "\u{9009}\u{62E9}\u{80CC}\u{666F}\u{56FE}\u{7247}",
		Values = { "\u{56FE}1", "\u{56FE}2", "\u{65E0}\u{80CC}\u{666F}" }, Default = 1, Multi = false,
		Searchable = false,
		["Callback"] = function(Value)
			Value = GetOriginalChineseText(Value)
			local url
			if Value == "\u{56FE}1" then
				url = "https://aka.doubaocdn.com/s/jn0SUgLVob"
			elseif Value == "\u{56FE}2" then
				url = "https://chaton-images.s3.us-east-2.amazonaws.com/YvudrmtpgyXGDtruTUdjSczuhDWoBLhnMVgW8n6aDP2hdQwYPHQNzOoc7bQqkvFI_1826x1200x657016.jpeg"
			end
			if url ~= "" then
				pcall(function()
					Window:SetBackgroundImage(url)
				end)
			end
		end
	})
end)
pcall(function()
	local CURSOR_IMAGE = "rbxassetid://11780968239"
	local cursorGui, cursorConn
	local cursorEnabled = true
	local cursorSize = 35
	local function buildCustomCursor()
		if cursorConn then
			pcall(function()
				cursorConn:Disconnect()
			end)
			cursorConn = nil
		end
		if cursorGui then
			pcall(function()
				cursorGui:Destroy()
			end)
			cursorGui = nil
		end
		pcall(function()
			UserInputService.MouseIconEnabled = true
		end)
		if not cursorEnabled then
			return
		end
		local sg = New("ScreenGui", { Name = "SkinHubCustomCursor", DisplayOrder = 99999, IgnoreGuiInset = true, ResetOnSpawn = false })
		local parented = pcall(function()
			sg.Parent = getGuiHost()
		end)
		if not parented or not sg.Parent then
			sg.Parent = LocalPlayer:WaitForChild("PlayerGui")
		end
		invalidateCache(sg)
		cursorGui = sg
		New("ImageLabel", { Name = "CursorImage", BackgroundTransparency = 1, Image = CURSOR_IMAGE,
			Size = UDim2.new(0, cursorSize, 0, cursorSize), AnchorPoint = Vector2.new(0.5, 0.5)
		}, sg)
		pcall(function()
			UserInputService.MouseIconEnabled = false
		end)
		cursorConn = L.track(RunService.RenderStepped:Connect(function()
			if not cursorGui then
				return
			end
			pcall(function()
				UserInputService.MouseIconEnabled = false
				local m = UserInputService:GetMouseLocation()
				local i = cursorGui:FindFirstChild("CursorImage")
				if i then
					i.Position = UDim2.new(0, m.X, 0, m.Y)
				end
			end)
		end))
	end
	MenuGroup:AddCheckbox("CustomCursorToggle", { Text = "\u{542F}\u{7528}\u{5149}\u{6807}", Default = true,
		["Callback"] = function(v)
			cursorEnabled = v
			buildCustomCursor()
		end
	})
	MenuGroup:AddSlider("CustomCursorSize", { Text = "光标大小", Default = 35, Min = 10, Max = 80, Rounding = 0,
		["Callback"] = function(v)
			cursorSize = v
			buildCustomCursor()
		end
	})
	buildCustomCursor()
	table.insert(L._unloadHandlers, function()
		if cursorConn then
			pcall(function()
				cursorConn:Disconnect()
			end)
			cursorConn = nil
		end
		if cursorGui then
			pcall(function()
				cursorGui:Destroy()
			end)
			cursorGui = nil
		end
		pcall(function()
			UserInputService.MouseIconEnabled = true
		end)
	end)
end)
ThemeManager:SetLibrary(Library)
SaveManager:SetLibrary(Library)
SaveManager:IgnoreThemeSettings()
ThemeManager:SetFolder("MyScriptTheme")
SaveManager:SetFolder("SkinHub")
pcall(function()
	ThemeManager:SetDefaultTheme({ FontColor = "ffffff", MainColor = "18181d", AccentColor = "e1e1e8", BackgroundColor = "0b0b0e",
		OutlineColor = "2a2a32", BackgroundImage = "", FontFace = "RobotoMono"
	})
end)
SaveManager:BuildConfigSection(Tabs.Settings)
ThemeManager:ApplyToTab(Tabs.Settings)
Library.CornerRadius = 10
if Options.FontFace then
	Options.FontFace:SetValue("RobotoMono")
end
Library:UpdateColorsUsingRegistry()
function L.fixInputColors(root)
	local rootValVal = root or Library and Library.ScreenGui
	root = rootValVal
	if not rootValVal then
		return
	end
	local scheme = Library.Scheme
	local field = scheme.MainColor:Lerp(Color3.new(1, 1, 1), 0.18)
	local font = scheme.FontColor
	local function paint(inst)
		if inst:IsA("TextBox") then
			inst.BackgroundColor3 = field
			inst.BackgroundTransparency = 0
			inst.TextColor3 = font
			pcall(function()
				inst.PlaceholderColor3 = font:Lerp(field, 0.45)
			end)
		else
			if (inst:IsA("Frame") or inst:IsA("TextButton")) and inst.Name:lower():find("dropdown", 1, true) then
				inst.BackgroundColor3 = field
				inst.BackgroundTransparency = 0
				if inst:IsA("TextButton") then
					inst.TextColor3 = font
				end
				for _, child in inst:GetDescendants() do
					if child:IsA("TextLabel") or child:IsA("TextButton") then
						child.TextColor3 = font
					end
				end
			end
		end
	end
	for _, inst in root:GetDescendants() do
		pcall(paint, inst)
	end
end
task.defer(function()
	L.fixInputColors()
	if Library.ScreenGui then
		L.track(Library.ScreenGui.DescendantAdded:Connect(function(inst)
			task.defer(function()
				L.fixInputColors(inst)
			end)
		end))
	end
	local token = 0
	local function recolorSoon()
		token = token + 1
		local mine = token
		task.delay(0.4, function()
			if mine == token then
				L.fixInputColors()
			end
		end)
	end
	for _, key in { "MainColor", "BackgroundColor", "FontColor" } do
		if Options[key] and Options[key].OnChanged then
			Options[key]:OnChanged(recolorSoon)
		end
	end
end)
task.defer(function()
	local language = L.bootLanguagePicked and L.bootLanguage or Options.InterfaceLanguage.Value
	if L.bootLanguagePicked then
		pcall(function()
			Options.InterfaceLanguage:SetValue(language)
		end)
	end
	SetInterfaceLanguage(language)
end)
local function playIdentityAnimation()
	local char = LocalPlayer.Character
	if not char then
		return
	end
	local humanoid = char:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return
	end
	local animator = humanoid:FindFirstChildOfClass("Animator")
	if not animator then
		animator = Instance.new("Animator")
		animator.Parent = humanoid
	end
	local anim = Instance.new("Animation")
	local ok, err = pcall(function()
		anim.AnimationId = "rbxassetid://507766666"
	end)
	if not ok then
		warn("playIdentityAnimation: failed to set AnimationId:", err)
		return
	end
	local track = animator:LoadAnimation(anim)
	track.Looped = true
	track:Play()
	track:AdjustSpeed(1)
	L._identityTrack = track
end
local function onCharacterAdded()
	task.wait(0.5)
	playIdentityAnimation()
end
L.onCharacterAdded(onCharacterAdded)
if LocalPlayer.Character then
	onCharacterAdded()
end
L.voteMonitor = { enabled = false, conns = {}, voter = nil, target = nil, votes = {}, inProgress = false }
function L.voteMonitor.start()
	if L.voteMonitor.enabled then
		return
	end
	L.voteMonitor.enabled = true
	local RS = cloneref(game:GetService("ReplicatedStorage"))
	local PlayerVote = RS:FindFirstChild("GameStates") and RS.GameStates:FindFirstChild("PlayerVote")
	if not PlayerVote then
		warn("[\u{6295}\u{7968}\u{76D1}\u{542C}] \u{627E}\u{4E0D}\u{5230} PlayerVote")
		return
	end
	local Voted = PlayerVote:FindFirstChild("Voted")
	if not Voted then
		warn("[\u{6295}\u{7968}\u{76D1}\u{542C}] \u{627E}\u{4E0D}\u{5230} Voted")
		return
	end
	for _, c in L.voteMonitor.conns do
		c:Disconnect()
	end
	table.clear(L.voteMonitor.conns)
	local function onInProgressChanged()
		local ip = PlayerVote:GetAttribute("InProgress")
		if ip then
			L.voteMonitor.inProgress = true
			L.voteMonitor.voter = PlayerVote:GetAttribute("Voter")
			L.voteMonitor.target = PlayerVote:GetAttribute("Target")
			L.voteMonitor.votes = {}
			if L.voteMonitor.voter and L.voteMonitor.target then
				Library:Notify(strFormat(TranslateText("[\u{6295}\u{7968}] %s \u{53D1}\u{8D77}\u{5BF9} %s \u{7684}\u{6295}\u{7968}"), L.voteMonitor.voter, L.voteMonitor.target), 3)
			end
		else
			L.voteMonitor.inProgress = false
			L.voteMonitor.voter = nil
			L.voteMonitor.target = nil
			L.voteMonitor.votes = {}
		end
	end
	table.insert(L.voteMonitor.conns, L.track(PlayerVote:GetAttributeChangedSignal("InProgress"):Connect(onInProgressChanged)))
	table.insert(L.voteMonitor.conns, L.track(Voted.AttributeChanged:Connect(function(attr)
		if not L.voteMonitor.inProgress then
			return
		end
		local v = Voted:GetAttribute(attr)
		if attr and v ~= nil then
			local vRef = v and TranslateText("\u{540C}\u{610F}") or TranslateText("\u{53CD}\u{5BF9}")
			Library:Notify(strFormat(TranslateText("[\u{6295}\u{7968}] %s %s"), attr, vRef), 2)
		end
	end)))
	if PlayerVote:GetAttribute("InProgress") then
		onInProgressChanged()
	end
	Library:Notify(TranslateText("\u{6295}\u{7968}\u{663E}\u{793A}\u{5DF2}\u{5F00}\u{542F}"), 2)
end
function L.voteMonitor.stop()
	L.voteMonitor.enabled = false
	for _, c in L.voteMonitor.conns do
		c:Disconnect()
	end
	table.clear(L.voteMonitor.conns)
	L.voteMonitor.voter = nil
	L.voteMonitor.target = nil
	L.voteMonitor.votes = {}
	L.voteMonitor.inProgress = false
	Library:Notify(TranslateText("\u{6295}\u{7968}\u{663E}\u{793A}\u{5DF2}\u{5173}\u{95ED}"), 2)
end
AutoRightGroup:AddCheckbox("VoteMonitorToggle", { Text = "\u{6295}\u{7968}\u{663E}\u{793A}", Default = false,
	["Callback"] = function(v)
		if v then
			L.voteMonitor.start()
		else
			L.voteMonitor.stop()
		end
	end
})
local caps = SkinHubCapabilities or {}
local execName = SkinHubExecutor or "Unknown"
local function disableOption(name)
	local opt = Options[name]
	if opt then
		if opt.SetValue then
			pcall(function()
				opt:SetValue(false)
			end)
		end
		if opt.Container then
			pcall(function()
				opt.Container.Visible = false
			end)
		end
		if opt.Holder then
			pcall(function()
				opt.Holder.Visible = false
			end)
		end
		if opt.Frame then
			pcall(function()
				opt.Frame.Visible = false
			end)
		end
		if opt.UIElements then
			for _, el in opt.UIElements do
				if el and typeof(el) == "Instance" then
					pcall(function()
						el.Visible = false
					end)
				end
			end
		end
	end
	local tog = Toggles[name]
	if tog and tog.SetValue then
		pcall(function()
			tog:SetValue(false)
		end)
	end
end
local function disableList(list)
	for _, name in list do
		disableOption(name)
	end
end
if not caps.hookmetamethod and not caps.oth then
	disableList({ "SilentAimBomber", "SilentAimCuirassier", "SilentAimRunner", "SilentAimZapper", "SilentAimIgniter",
		"SilentAimShambler", "SilentAimHeadless", "SilentAimWallCheck", "SilentAimPrediction",
		"SilentAimPvpPrediction", "SilentAimAimPart", "SilentAimDevice",
		"SilentAimRange", "SilentAimFOVToggle", "SilentAimShowFOV", "SilentAimFOVSize", "PvpSilentToggle",
		"HeadshotToggle", "RemoveBloodToggle"
	})
end
if not caps.hookfunction then
	disableList({ "HeadshotToggle", "RemoveBloodToggle" })
end
if not caps.getconnections then
	disableList({ "NoRecoilToggle" })
end
if not caps.drawing then
	disableList({ "SilentAimShowFOV" })
end
task.defer(function()
	pcall(function()
		Library:Notify(string.format(TranslateText("\u{6267}\u{884C}\u{5668}: %s | \u{5DF2}\u{81EA}\u{52A8}\u{9002}\u{914D}"), execName), 4)
	end)
end)
table.insert(L._unloadHandlers, function()
	L.voteMonitor.stop()
end)
L._themeWatchConns = L._themeWatchConns or {}
Library:UpdateColorsUsingRegistry()
do
	local ACCENT = Library.Scheme.AccentColor
	local OUTLINE = Library.Scheme.OutlineColor
	local MAIN = Library.Scheme.MainColor
	local BG = Library.Scheme.BackgroundColor
	Color3.fromRGB(math.floor(ACCENT.R * 255 * 0.55), math.floor(ACCENT.G * 255 * 0.55), math.floor(ACCENT.B * 255 * 0.55))
	local BORDER_GLOW = Color3.fromRGB(math.min(255, OUTLINE.R * 255 + 30), math.min(255, OUTLINE.G * 255 + 30), math.min(255, OUTLINE.B * 255 + 45))
	local HOVER_BG = Color3.fromRGB(math.min(255, MAIN.R * 255 + 12), math.min(255, MAIN.G * 255 + 12), math.min(255, MAIN.B * 255 + 18))
	local function ensure(cls, parent)
		local e = parent:FindFirstChildOfClass(cls)
		if not e then
			e = Instance.new(cls)
			e.Parent = parent
		end
		return e
	end
	local function setGradient(inst, c1, c2, rot)
		local g = ensure("UIGradient", inst)
		g.Color = ColorSequence.new(c1, c2)
		g.Rotation = rot or 90
	end
	local function setStroke(inst, color, thickness, transparency)
		local s = ensure("UIStroke", inst)
		s.Color = color
		s.Thickness = thickness or 1
		s.Transparency = transparency or 0
		s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		return s
	end
	local function setCorner(inst, radius)
		local c = ensure("UICorner", inst)
		c.CornerRadius = UDim.new(0, radius)
		return c
	end
	local function beautify(inst)
		if not inst.Parent then
			return
		end
		if inst:IsA("TextButton")
			and inst.Size.X.Scale == 1
			and inst.Size.Y.Offset >= 34
			and inst.Size.Y.Offset <= 44
		then
			if not inst:GetAttribute("SkinHub_Tab") then
				inst:SetAttribute("SkinHub_Tab", true)
				setStroke(inst, BORDER_GLOW, 1, 0.55)
				setGradient(inst, MAIN, Color3.fromRGB(math.min(255, MAIN.R * 255 + 8), math.min(255, MAIN.G * 255 + 8), math.min(255, MAIN.B * 255 + 14)), 90)
			end
			return
		end
		if (inst:IsA("TextButton") or inst:IsA("TextBox"))
			and inst.Size.Y.Offset >= 18
			and inst.Size.Y.Offset <= 25
			and inst.BackgroundTransparency < 1
			and inst.BackgroundColor3 ~= Color3.new(1, 1, 1)
		then
			if not inst:GetAttribute("SkinHub_Ctrl") then
				inst:SetAttribute("SkinHub_Ctrl", true)
				setCorner(inst, 6)
				setStroke(inst, OUTLINE, 1, 0.1)
				if inst.BackgroundColor3 == MAIN or inst.BackgroundColor3 == BG then
					setGradient(inst, inst.BackgroundColor3, Color3.fromRGB(math.min(255, inst.BackgroundColor3.R * 255 + 10), math.min(255, inst.BackgroundColor3.G * 255 + 10), math.min(255, inst.BackgroundColor3.B * 255 + 16)), 90)
				end
				local baseColor = inst.BackgroundColor3
				L.track(inst.MouseEnter:Connect(function()
					if inst:GetAttribute("SkinHub_Dis") then
						return
					end
					TweenService:Create(inst, TweenInfo.new(0.15), { BackgroundColor3 = HOVER_BG }):Play()
				end))
				L.track(inst.MouseLeave:Connect(function()
					if inst:GetAttribute("SkinHub_Dis") then
						return
					end
					TweenService:Create(inst, TweenInfo.new(0.15), { BackgroundColor3 = baseColor }):Play()
				end))
			end
			return
		end
		if inst:IsA("Frame") and inst.BackgroundTransparency == 0 then
			local corner = inst:FindFirstChildOfClass("UICorner")
			if corner and inst:FindFirstChildOfClass("UIStroke") and not inst:GetAttribute("SkinHub_Box") then
				inst:SetAttribute("SkinHub_Box", true)
				local s = inst:FindFirstChildOfClass("UIStroke")
				if s then
					s.Color = BORDER_GLOW
					s.Transparency = 0.55
					s.Thickness = 1
				end
			end
		end
	end
	task.defer(function()
		local sg = Library.ScreenGui
		if not sg then
			return
		end
		for _, inst in sg:GetDescendants() do
			pcall(beautify, inst)
		end
		table.insert(L._themeWatchConns, L.track(sg.DescendantAdded:Connect(function(inst)
			task.defer(function()
				pcall(beautify, inst)
			end)
		end)))
	end)
end
local function findTitleLabel()
	local libraryVal = Library.Window and Library.Window.MainFrame
	local mf = libraryVal
	if not libraryVal then
		return nil
	end
	for _, d in mf:GetDescendants() do
		if d:IsA("TextLabel") and d.Text then
			if d.Text == "Skin HUB " .. VERSION or d.Text:find("Skin HUB") then
				return d
			end
		end
	end
	return nil
end
task.spawn(function()
	local label
	repeat
		label = findTitleLabel()
		if not label then
			task.wait(0.2)
		end
	until label
	label.FontFace = Font.fromEnum(Enum.Font.SciFi)
	label.TextSize = 22
	local grad = label:FindFirstChildOfClass("UIGradient")
	if not grad then
		grad = Instance.new("UIGradient")
		grad.Parent = label
	end
	grad.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(214, 64, 72)),
		ColorSequenceKeypoint.new(0.25, Color3.fromRGB(255, 240, 220)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 255, 255)),
		ColorSequenceKeypoint.new(0.75, Color3.fromRGB(224, 178, 96)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(214, 64, 72))
	})
	grad.Rotation = 0
	label.TextStrokeColor3 = Color3.fromRGB(90, 20, 24)
	label.TextStrokeTransparency = 0.3
	L.registerLoadingGradient(label, grad, 60)
end)
table.insert(L._unloadHandlers, function()
	if L.watermark and L.watermark.Destroy then
		pcall(function()
			L.watermark:Destroy()
		end)
		L.watermark = nil
	end
end)
Library:OnUnload(function()
	L.Unloaded = true
	pcall(function()
		if getgenv().SkinHubCleanupAll then
			getgenv().SkinHubCleanupAll()
		end
	end)


	pcall(L.stopAura)
	pcall(L.stopSmartAuraThread)
	pcall(L.clearRangeVisuals)
	pcall(L.stopLoadingGradients)
	pcall(L.stopNoFogMonitor)
	if L.flightMode then
		pcall(L.setFlightMode, L.flightMode, false)
	end
	if L.noFogEnabled then
		L.noFogEnabled = false
		pcall(L.restoreNoFog)
	end
	pcall(L.restoreAllWorldState)
	local conns = L.playerESPConns or {}
	for i = #conns, 1, -1 do
		local c = conns[i]
		conns[i] = nil
		pcall(function()
			c:Disconnect()
		end)
	end
	L.playerESPConns = nil
	for i = #L._trackedConns, 1, -1 do
		local c = L._trackedConns[i]
		L._trackedConns[i] = nil
		pcall(function()
			c:Disconnect()
		end)
	end
	local threads = L._trackedThreads or {}
	for i = #threads, 1, -1 do
		local thread = threads[i]
		threads[i] = nil
		pcall(task.cancel, thread)
	end
	L._trackedThreads = nil
	for i = #L._unloadHandlers, 1, -1 do
		local fn = L._unloadHandlers[i]
		L._unloadHandlers[i] = nil
		pcall(fn)
	end
end)
local skipTabs = { [Tabs.Home] = true, [Tabs.Auto] = true, [Tabs.Anims] = true, [Tabs.Misc] = true,
	[Tabs.Server] = true, [Tabs.Settings] = true
}
local skipGroups = { [PvpGroup] = true, [RightGroup] = true }
local function ownerTab(obj)
	local tab = obj and obj.Tab
	for _ = 1, 3 do
		if not tab or not tab.Tab then
			break
		end
		tab = tab.Tab
	end
	return tab
end
for idx, toggle in Toggles do
	local parent = toggle.Parent
	if idx and parent and not toggle.Destroyed and not skipGroups[parent] then
		local tab = ownerTab(parent)
		if tab and not skipTabs[tab] then
			local real = toggle.Value
			toggle.Value = false
			local ok = pcall(function()
				toggle:AddKeyPicker(idx .. "Keybind", { Text = toggle.Text, Mode = "Toggle", SyncToggleState = true })
			end)
			toggle.Value = real
			if ok then
				local keybind = Options[idx .. "Keybind"]
				if keybind then
					keybind.Toggled = real
					keybind:Update()
					local row = Library.KeybindToggles[#Library.KeybindToggles]
					local fromBar = false
					local pinned = false
					local function apply(v, bar)
						if v then
							pinned = false
							keybind.MenuVisible = true
							if row then row:SetVisibility(true) end
						elseif bar then
							pinned = true
						elseif not pinned then
							keybind.MenuVisible = false
							if row then row:SetVisibility(false) end
						end
					end
					local origSetValue = toggle.SetValue
					if origSetValue then
						toggle.SetValue = function(self, v)
							local bar = fromBar
							fromBar = false
							origSetValue(self, v)
							apply(v, bar)
						end
					end
					local origDoClick = keybind.DoClick
					if origDoClick then
						keybind.DoClick = function(...)
							fromBar = true
							return origDoClick(...)
						end
					end
					keybind.MenuVisible = false
					if row then row:SetVisibility(false) end
				end
			end
		end
	end
end
for _, opt in Options do
	if type(opt) == "table" and opt.Type == "KeyPicker" and not opt.SkinHubBlankNone then
		opt.SkinHubBlankNone = true
		local update = opt.Update
		function opt.Update(self, ...)
			if self.Value == "None" then
				self.DisplayValue = ""
			end
			return update(self, ...)
		end
		opt:Update()
	end
end
pcall(function()
	do
		local OnCharAdded = L.onCharacterAdded
		local Players = game:GetService("Players")
		local LocalPlayer = Players.LocalPlayer
		local ANIM_USER       = "rbxassetid://507770239"
		local ANIM_SPEED      = 0.0112
		local function stopSecretAnimation()
		    pcall(function()
		        local tr = getgenv().SkinHubSecretTrack
		        if tr then
		            pcall(function() tr:Stop() end)
		            pcall(function() tr:Destroy() end)
		        end
		        getgenv().SkinHubSecretTrack = nil
		    end)
		end
		local function playSecretAnimation()
		    pcall(function()
		        local char = LocalPlayer.Character
		        if not char then return end
		        local hum = char:FindFirstChildOfClass("Humanoid")
		        if not hum then return end
		        local animator = hum:FindFirstChildOfClass("Animator")
		        if not animator then
		            animator = Instance.new("Animator")
		            animator.Parent = hum
		        end
		        local a1 = Instance.new("Animation")
		        a1.AnimationId = ANIM_USER
		        local t1 = animator:LoadAnimation(a1)
		        t1:Play(0, 0.001, ANIM_SPEED)
		        local oldTrack = getgenv().SkinHubSecretTrack
		        if oldTrack and oldTrack ~= t1 then
		            pcall(function() oldTrack:Stop() end)
		            pcall(function() oldTrack:Destroy() end)
		        end
		        getgenv().SkinHubSecretTrack = t1
		    end)
		end
		if type(OnCharAdded) == "function" then
		    OnCharAdded(function()
		        task.wait(0.5)
		        playSecretAnimation()
		    end)
		else
		    L.track(LocalPlayer.CharacterAdded:Connect(function()
		        task.wait(0.5)
		        playSecretAnimation()
		    end))
		end
		task.spawn(function()
		    task.wait(0.5)
		    playSecretAnimation()
		end)
	end
	local function syncToggles()
		for _, toggle in Library.Toggles do
			if toggle and toggle.Display then
				pcall(function()
					toggle:Display()
				end)
				if toggle.Value and toggle.RunChanged then
					pcall(function()
						toggle:RunChanged()
					end)
				end
			end
		end
	end
	L.sharedSet("SkinHubSyncToggles", syncToggles)
	task.defer(syncToggles)
end)

]==]

local function globalEnv()
	local ok, env = pcall(getgenv)
	if ok and type(env) == "table" then
		return env
	end
	return _G
end
local GENV = globalEnv()

local TASK = {}
do
	local t = GENV.task or task
	if type(t) == "table" and type(t.wait) == "function" then
		TASK.wait = t.wait
		TASK.spawn = t.spawn
		TASK.delay = t.delay
		TASK.defer = t.defer or t.spawn
	else
		local baseTask = (type(task) == "table") and task or nil
		TASK.wait = GENV.wait or (baseTask and baseTask.wait) or function() end
		TASK.spawn = GENV.spawn or (baseTask and baseTask.spawn) or function(fn, ...) return fn(...) end
		TASK.delay = GENV.delay or (baseTask and baseTask.delay) or function(_, fn) return fn() end
		TASK.defer = TASK.spawn
	end
	TASK.wait = TASK.wait or function() end
	TASK.spawn = TASK.spawn or function(fn, ...) return fn(...) end
	TASK.delay = TASK.delay or function(_, fn) return fn() end
	TASK.defer = TASK.defer or TASK.spawn
end

local clock = (os and os.clock) or GENV.tick or function() return 0 end

local function enumOf(enumName, itemName, fbEnum, fbItem)
	local ok, value = pcall(function() return Enum[enumName][itemName] end)
	if ok and value ~= nil then
		return value
	end
	if fbEnum then
		ok, value = pcall(function() return Enum[fbEnum][fbItem] end)
		if ok then
			return value
		end
	end
	return nil
end

local FONT_BOLD = enumOf("Font", "GothamBold", "Font", "SourceSansBold")
local FONT_MED = enumOf("Font", "GothamMedium", "Font", "SourceSans")
local FONT_CODE = enumOf("Font", "Code", "Font", "SourceSans")

local AUTO_Y = nil
pcall(function()
	AUTO_Y = Enum.AutomaticSize.Y
end)

local C = {
	Accent = Color3.fromRGB(139, 92, 246),
	Cyan = Color3.fromRGB(34, 211, 238),
	Gold = Color3.fromRGB(250, 204, 21),
	White = Color3.fromRGB(255, 255, 255),
	Text = Color3.fromRGB(240, 241, 250),
	Sub = Color3.fromRGB(170, 174, 198),
	OK = Color3.fromRGB(74, 222, 128),
	Err = Color3.fromRGB(248, 113, 113),
	Panel = Color3.fromRGB(14, 16, 28),
	Btn = Color3.fromRGB(46, 50, 72),
}

local function make(class, props, parent)
	local ok, inst = pcall(Instance.new, class)
	if not ok or not inst then
		return nil
	end
	if props then
		for key, value in props do
			pcall(function()
				inst[key] = value
			end)
		end
	end
	if parent then
		pcall(function()
			inst.Parent = parent
		end)
	end
	return inst
end

local function round(inst, radius)
	if not inst then
		return nil
	end
	return make("UICorner", { CornerRadius = UDim.new(0, radius) }, inst)
end

local function fontProps(props, font)
	if font then
		props.Font = font
	end
	return props
end

local Players = game:GetService("Players")

local function waitLocalPlayer(timeout)
	timeout = timeout or 12
	local lp = Players.LocalPlayer
	if lp then
		return lp
	end
	local waited = 0
	while waited < timeout do
		lp = Players.LocalPlayer
		if not lp then
			local ok, list = pcall(function()
				return Players:GetPlayers()
			end)
			if ok and type(list) == "table" and list[1] then
				lp = list[1]
			end
		end
		if lp then
			return lp
		end
		TASK.wait(0.25)
		waited = waited + 0.25
	end
	return nil
end

local function findHui()
	local fn = GENV.gethui
	if type(fn) ~= "function" then
		return nil
	end
	local ok, hui = pcall(fn)
	if ok and typeof(hui) == "Instance" then
		return hui
	end
	return nil
end

local function playerGuiOf(lp)
	if not lp then
		return nil
	end
	local pg = lp:FindFirstChild("PlayerGui")
	if pg then
		return pg
	end
	local ok, res = pcall(function()
		return lp:WaitForChild("PlayerGui", 6)
	end)
	if ok then
		return res
	end
	return nil
end

local function protectGui(gui)
	local names = { "protect_gui", "protectgui", "protect_gui_children" }
	for _, name in names do
		local fn = GENV[name]
		if type(fn) == "function" then
			pcall(fn, gui)
		end
	end
	local syn = GENV.syn
	if type(syn) == "table" and type(syn.protect_gui) == "function" then
		pcall(syn.protect_gui, gui)
	end
end

local function identify()
	local known = { "syn", "fluxus", "krnl", "wave", "delta", "hydrogen", "solara", "celery", "severe", "codex", "arceus" }
	for _, name in known do
		if GENV[name] ~= nil then
			return name
		end
	end
	local fn = GENV.identifyexecutor
	if type(fn) == "function" then
		local ok, name = pcall(fn)
		if ok and type(name) == "string" and name ~= "" then
			return name
		end
	end
	return "Unknown"
end

local function findLoader()
	local names = { "loadstring", "load" }
	for _, name in names do
		local fn = GENV[name]
		if type(fn) == "function" then
			return fn, name
		end
	end
	local ok, env = pcall(getfenv, 0)
	if ok and type(env) == "table" then
		for _, name in names do
			if type(env[name]) == "function" then
				return env[name], name
			end
		end
	end
	return nil, "none"
end

local function compile(src, chunkName)
	local loader, loaderName = findLoader()
	if not loader then
		return nil, "This executor has no loadstring", loaderName
	end
	local ok, fn, err = pcall(loader, src, chunkName)
	if not ok then
		ok, fn, err = pcall(loader, src)
	end
	if not ok then
		return nil, tostring(fn), loaderName
	end
	if type(fn) ~= "function" then
		return nil, tostring(err), loaderName
	end
	return fn, nil, loaderName
end

local function isRegisterError(err)
	local text = tostring(err)
	return string.find(text, "Out of local registers", 1, true) ~= nil
		or string.find(text, "too many local variables", 1, true) ~= nil
		or string.find(text, "exceeded limit 200", 1, true) ~= nil
end

local function hoistTopLevel(src)
	local parts = {}
	local last = 1
	local hits = 0
	local i = 1
	local n = #src
	local depth = 0
	local paren = 0
	local lineStart = true

	while i <= n do
		local c = src:sub(i, i)
		if c == "\n" then
			lineStart = true
			i = i + 1
		elseif c == " " or c == "\t" or c == "\r" then
			i = i + 1
		else
			local atStart = lineStart
			lineStart = false

			if c == "-" and src:sub(i + 1, i + 1) == "-" then
				local s1, s2, eq = src:find("^%-%-%[(=*)%[", i)
				if s1 then
					local close = "]" .. eq .. "]"
					local ce = src:find(close, s2 + 1, true)
					if ce then
						i = ce + #close
					else
						i = n + 1
					end
				else
					local nl = src:find("\n", i, true)
					if nl then
						i = nl
					else
						i = n + 1
					end
				end
			elseif c == '"' or c == "'" then
				local j = i + 1
				while j <= n do
					local ch = src:sub(j, j)
					if ch == "\\" then
						j = j + 2
					elseif ch == c then
						j = j + 1
						break
					elseif ch == "\n" then
						break
					else
						j = j + 1
					end
				end
				i = j
			elseif c == "[" then
				local s1, s2, eq = src:find("^%[(=*)%[", i)
				if s1 then
					local close = "]" .. eq .. "]"
					local ce = src:find(close, s2 + 1, true)
					if ce then
						i = ce + #close
					else
						i = n + 1
					end
				else
					paren = paren + 1
					i = i + 1
				end
			elseif c == "]" then
				if paren > 0 then
					paren = paren - 1
				end
				i = i + 1
			elseif c == "(" or c == "{" then
				paren = paren + 1
				i = i + 1
			elseif c == ")" or c == "}" then
				if paren > 0 then
					paren = paren - 1
				end
				i = i + 1
			elseif c:match("%a") or c == "_" then
				local _, we, word = src:find("^([%a_][%w_]*)", i)
				local nextPos = we + 1

				if word == "local" and atStart and depth == 0 and paren == 0 then
					local p = we + 1
					while true do
						local ch = src:sub(p, p)
						if ch == " " or ch == "\t" then
							p = p + 1
						else
							break
						end
					end

					local _, _, head = src:find("^([%a_][%w_]*)", p)
					local isFunc = head == "function"

					if isFunc then
						parts[#parts + 1] = src:sub(last, i - 1)
						last = we + 1
						if src:sub(last, last) == " " then
							last = last + 1
						end
						hits = hits + 1
					else
						local q = p
						local hasEq = false
						local unsafe = false
						local sawComment = false
						local quote = nil
						while q <= n do
							local ch = src:sub(q, q)
							if ch == "\n" then
								local t = q - 1
								while t > p do
									local cc = src:sub(t, t)
									if cc == " " or cc == "\t" or cc == "\r" then
										t = t - 1
									else
										break
									end
								end
								if src:sub(t, t) == "," then
									q = q + 1
								else
									break
								end
							elseif quote then
								if ch == "\\" then
									q = q + 1
								elseif ch == quote then
									quote = nil
								end
							elseif ch == '"' or ch == "'" then
								quote = ch
							elseif ch == "-" and src:sub(q + 1, q + 1) == "-" then
								sawComment = true
								break
							elseif ch == "=" then
								hasEq = true
								break
							elseif ch == ":" or ch == "<" then
								unsafe = true
								break
							end
							q = q + 1
						end

						if not unsafe and not (sawComment and not hasEq) then
							parts[#parts + 1] = src:sub(last, i - 1)
							last = we + 1
							if src:sub(last, last) == " " then
								last = last + 1
							end
							hits = hits + 1
							if not hasEq then
								parts[#parts + 1] = src:sub(last, q - 1)
								parts[#parts + 1] = " = nil"
								last = q
								nextPos = q
							end
						end
					end
				elseif word == "function" or word == "if" or word == "do" or word == "repeat" then
					depth = depth + 1
				elseif word == "end" or word == "until" then
					if depth > 0 then
						depth = depth - 1
					end
				end

				i = nextPos
			else
				i = i + 1
			end
		end
	end

	parts[#parts + 1] = src:sub(last)
	return table.concat(parts), hits
end

local function httpGet(url)
	if type(game.HttpGet) == "function" then
		local ok, body = pcall(function()
			return game:HttpGet(url)
		end)
		if ok and type(body) == "string" and #body > 0 then
			return body
		end
	end
	local req = GENV.request
	if type(req) == "function" then
		local ok, res = pcall(req, { Url = url, Method = "GET" })
		if ok and type(res) == "table" and type(res.Body) == "string" then
			return res.Body
		end
	end
	local syn = GENV.syn
	if type(syn) == "table" and type(syn.request) == "function" then
		local ok, res = pcall(syn.request, { Url = url, Method = "GET" })
		if ok and type(res) == "table" and type(res.Body) == "string" then
			return res.Body
		end
	end
	return nil
end

local function toCustomAsset(url)
	local gca = GENV.getcustomasset
	if type(gca) ~= "function" then
		return nil
	end
	local ok, asset = pcall(gca, url)
	if ok and type(asset) == "string" and asset ~= "" then
		return asset
	end
	local writefile = GENV.writefile
	if type(writefile) ~= "function" then
		return nil
	end
	local body = httpGet(url)
	if not body then
		return nil
	end
	local path = "SkinGB_bg.png"
	local wrote = pcall(writefile, path, body)
	if not wrote then
		return nil
	end
	local ok2, asset2 = pcall(gca, path)
	if ok2 and type(asset2) == "string" and asset2 ~= "" then
		return asset2
	end
	return nil
end

local gui = make("ScreenGui", {
	Name = "SkinGBLoader",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	DisplayOrder = 99,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, nil)

local hostName = "none"
if gui then
	local candidates = {}
	local hui = findHui()
	if hui then
		table.insert(candidates, { hui, "gethui" })
	end
	local core
	pcall(function()
		core = game:GetService("CoreGui")
	end)
	if core then
		table.insert(candidates, { core, "CoreGui" })
	end
	local lp = waitLocalPlayer(8)
	local pg = playerGuiOf(lp)
	if pg then
		table.insert(candidates, { pg, "PlayerGui" })
	end
	for _, item in candidates do
		pcall(function()
			gui.Parent = item[1]
		end)
		if gui.Parent then
			hostName = item[2]
			break
		end
	end
	if not gui.Parent and lp and lp.Parent then
		local retry = playerGuiOf(lp)
		if retry then
			pcall(function()
				gui.Parent = retry
			end)
			if gui.Parent then
				hostName = "PlayerGui"
			end
		end
	end
end

if not gui or not gui.Parent then
	warn("[Skin GB] GUI mount failed, this environment may not support GUIs")
	return
end

protectGui(gui)

local root = make("Frame", {
	Name = "Window",
	Size = UDim2.fromOffset(CONFIG.Width, CONFIG.Height),
	Position = UDim2.new(0.5, -CONFIG.Width / 2, 0.5, -CONFIG.Height / 2),
	BackgroundColor3 = C.Panel,
	BorderSizePixel = 0,
	ClipsDescendants = true,
}, gui)
round(root, 14)

local rootStroke = make("UIStroke", { Thickness = 1.4, Transparency = 0.35, Color = C.White }, root)
if rootStroke then
	make("UIGradient", {
		Rotation = 45,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, C.Accent),
			ColorSequenceKeypoint.new(0.5, C.Cyan),
			ColorSequenceKeypoint.new(1, C.Gold),
		}),
	}, rootStroke)
end

local uiScale = make("UIScale", { Scale = 1 }, root)

local bg = make("ImageLabel", {
	Name = "Background",
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScaleType = Enum.ScaleType.Crop,
	ImageTransparency = 0,
}, root)

local shade = make("Frame", {
	Name = "Shade",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = Color3.fromRGB(6, 8, 18),
	BackgroundTransparency = 0.45,
	BorderSizePixel = 0,
}, root)
if shade then
	make("UIGradient", {
		Rotation = 90,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.05),
			NumberSequenceKeypoint.new(0.45, 0.45),
			NumberSequenceKeypoint.new(1, 0.1),
		}),
	}, shade)
end

local sheen = make("Frame", {
	Name = "Sheen",
	Size = UDim2.fromOffset(120, CONFIG.Height * 2),
	Position = UDim2.fromOffset(-170, -40),
	Rotation = 18,
	BackgroundColor3 = C.White,
	BackgroundTransparency = 0.86,
	BorderSizePixel = 0,
}, root)
if sheen then
	make("UIGradient", {
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.5, 0.2),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, sheen)
end

local header = make("Frame", {
	Name = "Header",
	Size = UDim2.new(1, 0, 0, 44),
	BackgroundColor3 = Color3.fromRGB(10, 12, 24),
	BackgroundTransparency = 0.4,
	BorderSizePixel = 0,
}, root)

local glow = make("Frame", {
	Name = "Glow",
	Size = UDim2.new(1, 0, 0, 6),
	Position = UDim2.fromOffset(0, 44),
	BackgroundColor3 = C.Accent,
	BorderSizePixel = 0,
}, root)
if glow then
	make("UIGradient", {
		Rotation = 90,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.55),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, C.Cyan),
			ColorSequenceKeypoint.new(1, C.Accent),
		}),
	}, glow)
end

local logo = make("Frame", {
	Size = UDim2.fromOffset(24, 24),
	Position = UDim2.fromOffset(14, 10),
	BackgroundColor3 = C.Accent,
	BorderSizePixel = 0,
}, header)
round(logo, 7)
make("TextLabel", fontProps({
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	Text = "GB",
	TextSize = 11,
	TextColor3 = C.White,
}, FONT_BOLD), logo)

make("TextLabel", fontProps({
	Size = UDim2.new(1, -210, 0, 44),
	Position = UDim2.fromOffset(46, 0),
	BackgroundTransparency = 1,
	Text = CONFIG.Title,
	TextSize = 14,
	TextColor3 = C.Text,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextStrokeTransparency = 0.75,
}, FONT_BOLD), header)

make("TextLabel", fontProps({
	Size = UDim2.fromOffset(54, 44),
	Position = UDim2.new(1, -142, 0, 0),
	BackgroundTransparency = 1,
	Text = CONFIG.Version,
	TextSize = 11,
	TextColor3 = C.Sub,
	TextXAlignment = Enum.TextXAlignment.Right,
}, FONT_MED), header)

local dragging = false
local dragStart, startPos

local function headerButton(text, x)
	local btn = make("TextButton", fontProps({
		Size = UDim2.fromOffset(30, 30),
		Position = UDim2.new(1, x, 0, 7),
		BackgroundColor3 = Color3.fromRGB(38, 42, 62),
		BackgroundTransparency = 0.35,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = text,
		TextSize = 13,
		TextColor3 = C.Sub,
	}, FONT_BOLD), header)
	if not btn then
		return nil
	end
	round(btn, 8)
	btn.MouseEnter:Connect(function()
		btn.BackgroundTransparency = 0.08
		btn.TextColor3 = C.Text
	end)
	btn.MouseLeave:Connect(function()
		btn.BackgroundTransparency = 0.35
		btn.TextColor3 = C.Sub
	end)
	btn.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = false
		end
	end)
	return btn
end

local minBtn = headerButton("—", -78)
local closeBtn = headerButton("✕", -44)

local statusLabel = make("TextLabel", fontProps({
	Name = "Status",
	Size = UDim2.new(1, -28, 0, 18),
	Position = UDim2.fromOffset(14, 54),
	BackgroundTransparency = 1,
	Text = "Status: waiting",
	TextSize = 12,
	TextColor3 = C.Sub,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextStrokeTransparency = 0.75,
}, FONT_MED), root)

local function actionButton(text, x, width, accent)
	local btn = make("TextButton", fontProps({
		Size = UDim2.fromOffset(width, 34),
		Position = UDim2.fromOffset(x, 76),
		BackgroundColor3 = accent,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = text,
		TextSize = 13,
		TextColor3 = C.White,
	}, FONT_BOLD), root)
	if not btn then
		return nil
	end
	round(btn, 9)
	make("UIStroke", { Color = C.White, Thickness = 1, Transparency = 0.7 }, btn)
	make("UIGradient", {
		Rotation = 90,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(1, 0.3),
		}),
	}, btn)
	btn.MouseEnter:Connect(function()
		btn.BackgroundColor3 = accent:Lerp(C.White, 0.16)
	end)
	btn.MouseLeave:Connect(function()
		btn.BackgroundColor3 = accent
	end)
	return btn
end

local runBtn = actionButton("▶  Load Script", 14, 148, C.Accent)
local clearBtn = actionButton("Clear Log", 170, 92, C.Btn)

local logScroll = make("ScrollingFrame", fontProps({
	Name = "Log",
	Position = UDim2.fromOffset(14, 120),
	Size = UDim2.new(1, -28, 1, -136),
	BackgroundColor3 = Color3.fromRGB(8, 10, 20),
	BackgroundTransparency = 0.3,
	BorderSizePixel = 0,
	ScrollBarThickness = 4,
	ScrollBarImageColor3 = C.Accent,
	CanvasSize = UDim2.new(),
	ClipsDescendants = true,
}, FONT_CODE), root)
round(logScroll, 10)
make("UIStroke", { Color = C.White, Thickness = 1, Transparency = 0.85 }, logScroll)
make("UIPadding", {
	PaddingTop = UDim.new(0, 8),
	PaddingBottom = UDim.new(0, 8),
	PaddingLeft = UDim.new(0, 10),
	PaddingRight = UDim.new(0, 8),
}, logScroll)
make("UIListLayout", {
	Padding = UDim.new(0, 3),
	SortOrder = Enum.SortOrder.LayoutOrder,
}, logScroll)
if logScroll and AUTO_Y then
	pcall(function()
		logScroll.AutomaticCanvasSize = AUTO_Y
	end)
end

local toast = make("TextLabel", fontProps({
	Name = "Toast",
	Size = UDim2.fromOffset(280, 32),
	Position = UDim2.new(0.5, -140, 1, 40),
	BackgroundColor3 = Color3.fromRGB(12, 14, 26),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Visible = false,
	Text = "",
	TextSize = 12,
	TextColor3 = C.Text,
	TextTransparency = 1,
	ZIndex = 20,
}, FONT_MED), root)
round(toast, 8)
make("UIStroke", { Color = C.Cyan, Thickness = 1, Transparency = 0.5 }, toast)

local ball = make("TextButton", fontProps({
	Name = "Restore",
	Size = UDim2.fromOffset(46, 46),
	Position = UDim2.new(0, 16, 0.5, -23),
	BackgroundColor3 = C.Accent,
	BorderSizePixel = 0,
	AutoButtonColor = false,
	Visible = false,
	Text = "GB",
	TextSize = 13,
	TextColor3 = C.White,
	ZIndex = 30,
}, FONT_BOLD), gui)
round(ball, 999)
make("UIStroke", { Color = C.Cyan, Thickness = 1.5, Transparency = 0.25 }, ball)

local lineCount = 0
local queue = {}

local function log(msg, color)
	if not logScroll then
		return
	end
	lineCount = lineCount + 1
	local props = {
		Name = "Line_" .. lineCount,
		LayoutOrder = lineCount,
		Size = UDim2.new(1, -4, 0, 0),
		BackgroundTransparency = 1,
		Text = "› " .. tostring(msg),
		TextSize = 12,
		TextColor3 = color or C.Sub,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextStrokeTransparency = 0.85,
	}
	if FONT_CODE then
		props.Font = FONT_CODE
	end
	if AUTO_Y then
		props.AutomaticSize = AUTO_Y
	else
		props.Size = UDim2.new(1, -4, 0, 18)
		props.TextWrapped = false
	end
	local line = make("TextLabel", props, logScroll)
	table.insert(queue, line)
	if #queue > 200 then
		local old = table.remove(queue, 1)
		if old then
			old:Destroy()
		end
	end
	if not AUTO_Y then
		pcall(function()
			logScroll.CanvasSize = UDim2.new(0, 0, 0, math.max(0, lineCount * 20))
		end)
	end
	TASK.defer(function()
		if logScroll and logScroll.Parent then
			pcall(function()
				logScroll.CanvasPosition = Vector2.new(0, logScroll.AbsoluteCanvasSize.Y)
			end)
		end
	end)
	return line
end

local function setStatus(text, color)
	if not statusLabel then
		return
	end
	statusLabel.Text = "Status: " .. text
	statusLabel.TextColor3 = color or C.Sub
end

local toastToken = 0

local function showToast(text, color)
	if not toast then
		return
	end
	toastToken = toastToken + 1
	local token = toastToken
	toast.Text = text
	toast.TextColor3 = color or C.Text
	toast.Visible = true
	toast.Position = UDim2.new(0.5, -140, 1, 40)
	toast.BackgroundTransparency = 1
	toast.TextTransparency = 1
	local ok = pcall(function()
		TweenService:Create(toast, TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Position = UDim2.new(0.5, -140, 1, -48),
			BackgroundTransparency = 0.12,
		}):Play()
		TweenService:Create(toast, TweenInfo.new(0.24), { TextTransparency = 0 }):Play()
	end)
	if not ok then
		toast.Position = UDim2.new(0.5, -140, 1, -48)
		toast.BackgroundTransparency = 0.12
		toast.TextTransparency = 0
	end
	TASK.delay(2.4, function()
		if token ~= toastToken then
			return
		end
		local faded = pcall(function()
			local tween = TweenService:Create(toast, TweenInfo.new(0.2), {
				Position = UDim2.new(0.5, -140, 1, 24),
				BackgroundTransparency = 1,
				TextTransparency = 1,
			})
			tween:Play()
			tween.Completed:Wait()
		end)
		if not faded then
			toast.Visible = false
		end
		if token == toastToken then
			toast.Visible = false
		end
	end)
end

local function notify(title, text, duration)
	if not CONFIG.Notify then
		return
	end
	TASK.spawn(function()
		pcall(function()
			game:GetService("StarterGui"):SetCore("SendNotification", {
				Title = title,
				Text = text,
				Duration = duration or 3,
			})
		end)
	end)
end

Window = {}
Window.Gui = gui
Window.Root = root

function Window:SetBackgroundImage(url)
	if not bg or type(url) ~= "string" or url == "" then
		return false
	end
	if url:match("^rbxassetid://") or url:match("^rbxasset://") or url:match("^rbxthumb://") then
		bg.Image = url
		return true
	end
	local asset = toCustomAsset(url)
	if asset then
		bg.Image = asset
		return true
	end
	return false
end

function Window:Destroy()
	if gui then
		gui:Destroy()
	end
end

local running = false
local hoistedSource = nil

local function loadSource()
	if running then
		return
	end
	running = true
	if runBtn then
		runBtn.Text = "Loading…"
	end
	setStatus("Loading script…", C.Cyan)
	showToast("Loading script…", C.Cyan)
	notify(CONFIG.Title, "Loading script", 2)
	log("Loading script", C.Text)

	TASK.defer(function()
		local fn, err, loaderName = compile(SOURCE, "SkinGBSource")
		local usedHoist = false

		if type(fn) ~= "function" and isRegisterError(err) then
			log("Register overflow detected, hoisting top-level locals…", C.Cyan)
			setStatus("Handling register overflow…", C.Cyan)
			if not hoistedSource then
				local t1 = clock()
				local fixed, hits = hoistTopLevel(SOURCE)
				hoistedSource = fixed
				log(string.format("Rewrote %d top-level locals in %.2fs (line numbers unchanged)", hits, clock() - t1), C.Sub)
			else
				log("Reusing previous rewrite", C.Sub)
			end
			usedHoist = true
			fn, err, loaderName = compile(hoistedSource, "SkinGBSource")
			if type(fn) == "function" then
				log("Compiled after hoisting, continuing", C.OK)
			end
		end

		if type(fn) ~= "function" then
			log("Compile failed: " .. tostring(err), C.Err)
			if isRegisterError(err) then
				log("Cause: still out of registers, source has an oversized function or expression", C.Err)
				local lineNo = tostring(err):match("in function at line (%d+)")
				if lineNo then
					log("Location: function starting at line " .. lineNo .. " has more than 200 locals", C.Err)
					log("Fix: split that function into smaller ones", C.Sub)
				end
			elseif usedHoist then
				log("Syntax error after rewrite: source uses special syntax (type annotations / angle-bracket attributes)", C.Err)
				log("Fix: manually turn top-level locals near the error into global assignments", C.Sub)
			end
			log("Compiler: " .. tostring(loaderName), C.Sub)
			setStatus("Failed: compile error", C.Err)
			showToast("Failed, see log", C.Err)
			notify(CONFIG.Title, "Compile failed: " .. tostring(err), 5)
			if runBtn then
				runBtn.Text = "▶  Load Script"
			end
			running = false
			return
		end

		local t0 = clock()
		TASK.spawn(function()
			local ok, runErr = pcall(fn)
			if ok then
				log(string.format("Loaded ✔ in %.2fs", clock() - t0), C.OK)
				setStatus("Loaded", C.OK)
				showToast("Script loaded ✔", C.OK)
				notify(CONFIG.Title, "Script loaded", 3)
			else
				log("Runtime error: " .. tostring(runErr), C.Err)
				setStatus("Runtime error", C.Err)
				showToast("Runtime error, see log", C.Err)
				notify(CONFIG.Title, "Runtime error: " .. tostring(runErr), 5)
			end
			if runBtn then
				runBtn.Text = "▶  Load Script"
			end
			running = false
		end)
	end)
end

if runBtn then
	runBtn.MouseButton1Click:Connect(loadSource)
end

if clearBtn then
	clearBtn.MouseButton1Click:Connect(function()
		for _, child in logScroll:GetChildren() do
			if child:IsA("TextLabel") then
				child:Destroy()
			end
		end
		queue = {}
		lineCount = 0
		setStatus("Log cleared", C.Sub)
	end)
end

if minBtn then
	minBtn.MouseButton1Click:Connect(function()
		root.Visible = false
		ball.Visible = true
		ball.Size = UDim2.fromOffset(0, 0)
		local tweened = pcall(function()
			local tw = TweenService:Create(ball, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
				Size = UDim2.fromOffset(46, 46),
			})
			tw:Play()
		end)
		if not tweened then
			ball.Size = UDim2.fromOffset(46, 46)
		end
	end)
end

if ball then
	ball.MouseButton1Click:Connect(function()
		ball.Visible = false
		root.Visible = true
		if uiScale then
			uiScale.Scale = 0.88
			local tweened = pcall(function()
				local tw = TweenService:Create(uiScale, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
					Scale = 1,
				})
				tw:Play()
			end)
			if not tweened then
				uiScale.Scale = 1
			end
		end
	end)
end

if closeBtn then
	closeBtn.MouseButton1Click:Connect(function()
		gui:Destroy()
	end)
end

if header then
	header.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = root.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)
end

pcall(function()
	local uis = game:GetService("UserInputService")
	uis.InputChanged:Connect(function(input)
		if not dragging then
			return
		end
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			local delta = input.Position - dragStart
			root.Position = UDim2.new(
				startPos.X.Scale,
				startPos.X.Offset + delta.X,
				startPos.Y.Scale,
				startPos.Y.Offset + delta.Y
			)
		end
	end)
end)

TASK.spawn(function()
	if not sheen then
		return
	end
	while sheen.Parent do
		sheen.Position = UDim2.fromOffset(-170, -40)
		local moved = pcall(function()
			local tween = TweenService:Create(sheen, TweenInfo.new(2.8, Enum.EasingStyle.Linear), {
				Position = UDim2.fromOffset(CONFIG.Width + 60, -40),
			})
			tween:Play()
			tween.Completed:Wait()
		end)
		if not moved then
			TASK.wait(6)
		else
			TASK.wait(3.2)
		end
	end
end)

local hasBg = Window:SetBackgroundImage(CONFIG.Background)

log(CONFIG.Title .. " " .. CONFIG.Version .. " ready", C.Text)
log("Executor: " .. identify() .. " / Host: " .. tostring(hostName), C.Sub)
log("Background: " .. (hasBg and "applied" or "not applied (external URL needs getcustomasset + writefile)"), C.Sub)
log(string.format("Pending script: %d bytes / %d lines", #SOURCE, select(2, SOURCE:gsub("\n", "")) + 1), C.Sub)
setStatus("waiting", C.Sub)
showToast("Loader ready, click Load Script", C.Cyan)

pcall(function()
	print("[Skin GB] " .. CONFIG.Title .. " " .. CONFIG.Version .. " started (" .. identify() .. " / " .. tostring(hostName) .. ")")
end)