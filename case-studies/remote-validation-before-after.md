# Estudo de caso: validação de RemoteEvents

**Tipo:** estudo defensivo / revisão de arquitetura  
**Escopo:** exemplo hipotético de uma experiência Roblox própria  
**Status:** material didático; não representa auditoria de um jogo publicado.

## Cenário

Uma interface de loja envia ao servidor o identificador do item e a quantidade desejada. O cliente é controlado pelo jogador e, portanto, pode enviar argumentos diferentes dos exibidos pela interface, repetir chamadas ou tentar solicitar itens inexistentes.

A falha de projeto aparece quando o servidor confia em valores calculados pelo cliente, como preço, saldo final ou confirmação de compra.

## Padrão vulnerável

O exemplo abaixo é intencionalmente inseguro e serve apenas para ilustrar o erro:

```lua
-- NÃO use este padrão.
PurchaseRequest.OnServerEvent:Connect(function(player, itemId, price)
    player.leaderstats.Coins.Value -= price
    -- O cliente influencia diretamente o preço.
end)
```

Problemas:
- o preço é recebido do cliente;
- não há validação do tipo ou faixa dos argumentos;
- não há rate limit;
- não há verificação de saldo suficiente;
- não há confirmação de que o item existe e pode ser comprado.

## Padrão defensivo

O servidor deve receber apenas a intenção do jogador e decidir se a operação é válida.

1. Aplicar rate limit por jogador e por ação.
2. Validar tipo, tamanho e faixa de cada argumento.
3. Consultar um catálogo mantido no servidor.
4. Confirmar saldo, permissões, pré-requisitos e limites de quantidade.
5. Atualizar moeda e inventário no servidor, com tratamento consistente de falhas.
6. Registrar eventos relevantes sem expor dados desnecessários.

O exemplo de implementação deste repositório está em [RemoteRequestHandler.server.luau](../examples/RemoteRequestHandler.server.luau), com os utilitários em [RemoteGuard.luau](../modules/RemoteGuard.luau).

## Matriz de revisão

| Entrada / condição | Verificação esperada |
| --- | --- |
| ID do item | String, tamanho permitido e item presente no catálogo server-side |
| Quantidade | Número finito, inteiro e dentro do limite |
| Frequência | Rate limit aplicado no servidor |
| Saldo | Consultado no estado autoritativo do servidor |
| Inventário | Concessão feita pelo servidor, sem confiar em confirmação do cliente |
| Repetição | Operação protegida contra chamadas duplicadas e inconsistência |

## Casos de teste autorizados

- Enviar um ID inexistente e confirmar que nenhum estado é alterado.
- Enviar quantidade zero, negativa, fracionária, excessiva ou não numérica.
- Repetir a solicitação rapidamente e confirmar que o rate limit bloqueia o excesso.
- Tentar comprar sem saldo suficiente.
- Confirmar que o cliente não consegue escolher o preço.
- Verificar que falhas na concessão do item não deixam moeda debitada sem uma política de compensação.

## Limitações e próximos passos

O handler de demonstração valida a solicitação e desconta a moeda, mas deixa a concessão do item e a persistência para integração com o sistema de inventário real. Em produção, a compra deve ser tratada como uma transação lógica: validar, reservar/atualizar os dados necessários e garantir que moeda e inventário não fiquem divergentes caso uma etapa falhe.

Este estudo não afirma que uma experiência de terceiros foi explorada ou auditada. Os testes devem ocorrer somente em projetos próprios ou com autorização explícita.
