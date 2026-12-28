--!strict
-- RemoteGuard.luau
-- Utilitários defensivos para validar dados recebidos do cliente.
-- Este módulo deve ser requerido e utilizado por scripts do servidor.

local Players = game:GetService("Players")

local RemoteGuard = {}

type RateState = {
	windowStartedAt: number,
	count: number,
}

local rateStates: {[Player]: {[string]: RateState}} = {}

-- Verifica números finitos. NaN é o único valor que não é igual a si mesmo.
function RemoteGuard.IsFiniteNumber(value: any): boolean
	return typeof(value) == "number"
		and value == value
		and value ~= math.huge
		and value ~= -math.huge
end

-- Valida um número com limites opcionais.
function RemoteGuard.ValidateNumber(
	value: any,
	minimum: number?,
	maximum: number?,
	allowNegative: boolean?
): (boolean, number?)
	if not RemoteGuard.IsFiniteNumber(value) then
		return false, nil
	end

	local numberValue = value :: number

	if allowNegative ~= true and numberValue < 0 then
		return false, nil
	end

	if minimum ~= nil and numberValue < minimum then
		return false, nil
	end

	if maximum ~= nil and numberValue > maximum then
		return false, nil
	end

	return true, numberValue
end

-- Confere tipo, tamanho e conteúdo básico de uma string.
function RemoteGuard.ValidateString(
	value: any,
	minLength: number?,
	maxLength: number?
): (boolean, string?)
	if typeof(value) ~= "string" then
		return false, nil
	end

	local stringValue = value :: string
	local length = #stringValue

	if minLength ~= nil and length < minLength then
		return false, nil
	end

	if maxLength ~= nil and length > maxLength then
		return false, nil
	end

	return true, stringValue
end

-- Confere se um valor é uma instância de uma classe permitida.
function RemoteGuard.ValidateInstance(value: any, className: string): (boolean, Instance?)
	if typeof(value) ~= "Instance" then
		return false, nil
	end

	local instanceValue = value :: Instance
	if not instanceValue:IsA(className) then
		return false, nil
	end

	return true, instanceValue
end

-- Rate limit por jogador e por chave.
-- Retorna true quando a chamada pode prosseguir.
function RemoteGuard.AllowRequest(
	player: Player,
	key: string,
	maxRequests: number,
	windowSeconds: number
): boolean
	if player.Parent ~= Players then
		return false
	end

	if maxRequests < 1 or windowSeconds <= 0 then
		return false
	end

	local now = os.clock()
	local playerStates = rateStates[player]

	if playerStates == nil then
		playerStates = {}
		rateStates[player] = playerStates
	end

	local state = playerStates[key]
	if state == nil or now - state.windowStartedAt >= windowSeconds then
		playerStates[key] = {
			windowStartedAt = now,
			count = 1,
		}
		return true
	end

	if state.count >= maxRequests then
		return false
	end

	state.count += 1
	return true
end

-- Remove o estado de limitação de chamadas de um jogador.
function RemoteGuard.ForgetPlayer(player: Player)
	rateStates[player] = nil
end

Players.PlayerRemoving:Connect(RemoteGuard.ForgetPlayer)

return RemoteGuard
