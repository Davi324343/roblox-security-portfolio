--!strict
-- Exemplo de inicialização em um Script do servidor.

local ServerScriptService = game:GetService("ServerScriptService")
local MovementGuard = require(ServerScriptService.Security.MovementGuard)

MovementGuard.Start({
  MaxHorizontalSpeed = 24,
  MaxVerticalStep = 42,
  TeleportDistance = 90,
  SampleInterval = 0.20,
  LatencyAllowance = 0.35,
  StrikesToFlag = 3,

  OnFlag = function(player: Player, reason: string, strikes: number)
    warn(string.format(
      "[SECURITY REVIEW] %s | %s | strikes=%d",
      player.Name,
      reason,
      strikes
    ))

    -- Registre para revisão. Não aplique ban automático por um único sinal.
  end,
})
