--!strict
-- MovementGuard.luau
-- Monitor defensivo de deslocamento. Não aplica punições automaticamente.
-- Requerido por um Script do servidor, nunca por LocalScript.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local MovementGuard = {}

export type Config = {
	MaxHorizontalSpeed: number?,
	MaxVerticalStep: number?,
	TeleportDistance: number?,
	SampleInterval: number?,
	LatencyAllowance: number?,
	StrikeDecaySeconds: number?,
	StrikesToFlag: number?,
	OnFlag: ((Player, string, number) -> ())?,
}

type PlayerSample = {
	position: Vector3,
	timestamp: number,
	strikes: number,
	lastStrikeAt: number,
}

local DEFAULTS = {
	MaxHorizontalSpeed = 24,
	MaxVerticalStep = 42,
	TeleportDistance = 90,
	SampleInterval = 0.20,
	LatencyAllowance = 0.35,
	StrikeDecaySeconds = 8,
	StrikesToFlag = 3,
}

local samples: {[Player]: PlayerSample} = {}
local heartbeatConnection: RBXScriptConnection? = nil
local characterConnections: {[Player]: RBXScriptConnection} = {}
local activeConfig: Config = {}

local function getNumber(config: Config, key: string, fallback: number): number
	local value = (config :: any)[key]
	if typeof(value) == "number" and value == value and value > 0 then
		return value
	end
	return fallback
end

local function clearPlayer(player: Player)
	samples[player] = nil

	local connection = characterConnections[player]
	if connection ~= nil then
		connection:Disconnect()
		characterConnections[player] = nil
	end
end

local function resetCharacter(player: Player)
	local character = player.Character
	if character == nil then
		samples[player] = nil
		return
	end

	local root = character:FindFirstChild("HumanoidRootPart")
	if root == nil or not root:IsA("BasePart") then
		samples[player] = nil
		return
	end

	local now = os.clock()
	samples[player] = {
		position = root.Position,
		timestamp = now,
		strikes = 0,
		lastStrikeAt = now,
	}
end

local function flag(player: Player, reason: string, strikes: number)
	local callback = activeConfig.OnFlag
	if callback ~= nil then
		task.spawn(callback, player, reason, strikes)
	else
		warn(string.format(
			"[MovementGuard] %s sinalizado: %s (strikes: %d)",
			player.Name,
			reason,
			strikes
		))
	end
end

local function addStrike(player: Player, reason: string, now: number)
	local sample = samples[player]
	if sample == nil then
		return
	end

	local decaySeconds = getNumber(activeConfig, "StrikeDecaySeconds", DEFAULTS.StrikeDecaySeconds)
	if now - sample.lastStrikeAt > decaySeconds then
		sample.strikes = 0
	end

	sample.strikes += 1
	sample.lastStrikeAt = now

	local threshold = math.floor(getNumber(activeConfig, "StrikesToFlag", DEFAULTS.StrikesToFlag))
	if sample.strikes == math.max(1, threshold) then
		flag(player, reason, sample.strikes)
	end
end

local function inspectPlayer(player: Player, now: number)
	local character = player.Character
	if character == nil then
		return
	end

	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local root = character:FindFirstChild("HumanoidRootPart")

	if humanoid == nil or root == nil or not root:IsA("BasePart") then
		return
	end

	if humanoid.Health <= 0 or humanoid.SeatPart ~= nil then
		resetCharacter(player)
		return
	end

	local previous = samples[player]
	if previous == nil then
		resetCharacter(player)
		return
	end

	local elapsed = now - previous.timestamp
	local interval = getNumber(activeConfig, "SampleInterval", DEFAULTS.SampleInterval)

	if elapsed < interval then
		return
	end

	local currentPosition = root.Position
	local displacement = currentPosition - previous.position
	local horizontalDistance = Vector3.new(displacement.X, 0, displacement.Z).Magnitude
	local verticalDistance = math.abs(displacement.Y)

	local latencyAllowance = getNumber(activeConfig, "LatencyAllowance", DEFAULTS.LatencyAllowance)
	local toleratedTime = elapsed + latencyAllowance

	local maxSpeed = getNumber(activeConfig, "MaxHorizontalSpeed", DEFAULTS.MaxHorizontalSpeed)
	local maxHorizontalDistance = maxSpeed * toleratedTime

	local maxVerticalStep = getNumber(activeConfig, "MaxVerticalStep", DEFAULTS.MaxVerticalStep)
	local teleportDistance = getNumber(activeConfig, "TeleportDistance", DEFAULTS.TeleportDistance)

	-- Grandes deslocamentos são sinalizados separadamente de velocidade elevada.
	-- A tolerância evita tratar um único intervalo atrasado como prova de trapaça.
	if displacement.Magnitude > teleportDistance then
		addStrike(player, "deslocamento incompatível com o limite configurado", now)
	elseif horizontalDistance > maxHorizontalDistance * 1.5 then
		addStrike(player, "velocidade horizontal acima da tolerância", now)
	elseif verticalDistance > maxVerticalStep + (latencyAllowance * maxSpeed) then
		addStrike(player, "variação vertical acima da tolerância", now)
	elseif horizontalDistance <= maxHorizontalDistance then
		-- Uma amostra normal reduz gradualmente a pressão acumulada.
		previous.strikes = math.max(0, previous.strikes - 1)
	end

	previous.position = currentPosition
	previous.timestamp = now
end

function MovementGuard.Start(config: Config?)
	if not RunService:IsServer() then
		error("MovementGuard só pode ser iniciado no servidor.")
	end

	if heartbeatConnection ~= nil then
		heartbeatConnection:Disconnect()
		heartbeatConnection = nil
	end

	activeConfig = config or {}

	for _, player in Players:GetPlayers() do
		resetCharacter(player)

		if characterConnections[player] ~= nil then
			characterConnections[player]:Disconnect()
		end

		characterConnections[player] = player.CharacterAdded:Connect(function()
			task.defer(resetCharacter, player)
		end)
	end

	heartbeatConnection = RunService.Heartbeat:Connect(function()
		local now = os.clock()
		for _, player in Players:GetPlayers() do
			inspectPlayer(player, now)
		end
	end)
end

function MovementGuard.Stop()
	if heartbeatConnection ~= nil then
		heartbeatConnection:Disconnect()
		heartbeatConnection = nil
	end

	for player in pairs(characterConnections) do
		clearPlayer(player)
	end

	table.clear(samples)
	activeConfig = {}
end

function MovementGuard.GetStrikeCount(player: Player): number
	local sample = samples[player]
	return if sample ~= nil then sample.strikes else 0
end

Players.PlayerAdded:Connect(function(player)
	characterConnections[player] = player.CharacterAdded:Connect(function()
		task.defer(resetCharacter, player)
	end)
end)

Players.PlayerRemoving:Connect(clearPlayer)

return MovementGuard
