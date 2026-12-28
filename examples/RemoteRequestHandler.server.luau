--!strict
-- Exemplo didático de handler server-side.
-- Estruture o catálogo e o inventário de acordo com seu jogo.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local RemoteGuard = require(ServerScriptService.Security.RemoteGuard)
local PurchaseRequest = ReplicatedStorage.Remotes.PurchaseRequest

local CATALOG: {[string]: number} = {
  Medkit = 75,
  Flashlight = 120,
}

PurchaseRequest.OnServerEvent:Connect(function(player: Player, itemId: any, quantity: any)
  if not RemoteGuard.AllowRequest(player, "PurchaseRequest", 4, 2) then
    return
  end

  local validId, safeItemId = RemoteGuard.ValidateString(itemId, 1, 32)
  local validQuantity, safeQuantity = RemoteGuard.ValidateNumber(quantity, 1, 5, false)

  if not validId or safeItemId == nil then
    return
  end

  if not validQuantity or safeQuantity == nil or safeQuantity % 1 ~= 0 then
    return
  end

  -- O preço vem do catálogo do servidor, nunca do cliente.
  local unitPrice = CATALOG[safeItemId]
  if unitPrice == nil then
    return
  end

  local leaderstats = player:FindFirstChild("leaderstats")
  local coins = leaderstats and leaderstats:FindFirstChild("Coins")
  if coins == nil or not coins:IsA("IntValue") then
    return
  end

  local totalPrice = unitPrice * safeQuantity
  if coins.Value < totalPrice then
    return
  end

  -- Em produção, faça a concessão do item no inventário autoritativo
  -- e a atualização da moeda de forma consistente/persistente.
  coins.Value -= totalPrice
end)
