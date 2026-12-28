# GHOST | Roblox Security Portfolio

<p align="center">
  <img src="assets/ghost-security-banner.svg" alt="GHOST Roblox Security Portfolio" width="100%" />
</p>

<p align="center">
  <strong>ROBLOX • LUAU • DEFENSIVE SECURITY • ANTI-CHEAT</strong>
</p>

<p align="center">
  <img src="assets/ghost-roblox-lab.svg" alt="GHOST Roblox Luau Security Lab, com avatar estilizado e código Luau" width="100%" />
</p>

Sou **ghost**, desenvolvedor focado em scripts Luau e segurança defensiva para experiências Roblox. Este repositório reúne módulos, exemplos de implementação e estudos técnicos sobre proteção server-side.

> **Regra principal:** Never Trust the Client. O cliente envia solicitações; o servidor valida os dados, confere o contexto e toma a decisão.

---

## O que você encontra aqui

- Proteção de **RemoteEvents** e **RemoteFunctions**.
- Validação de argumentos com Luau e `--!strict`.
- Rate limit por jogador para reduzir spam de remotes.
- Monitoramento server-side de movimento e sinalização progressiva.
- Análise estática defensiva de scripts.
- Exemplos comentados para adaptar em projetos Roblox.

## Arquitetura client-server

<p align="center">
  <img src="assets/client-server-security.svg" alt="Diagrama de segurança client-server: cliente, validação no servidor e dados autoritativos" width="100%" />
</p>

O cliente não deve decidir valores sensíveis. Moeda, inventário, dano, recompensas, permissões e progressão precisam ser verificados e controlados no servidor.

## Código em destaque

### 1. Validação de RemoteEvent

Exemplo reduzido de `examples/RemoteRequestHandler.server.luau`:

```lua
if not RemoteGuard.AllowRequest(player, "PurchaseRequest", 4, 2) then
    return
end

local validId, safeItemId =
    RemoteGuard.ValidateString(itemId, 1, 32)

local validQuantity, safeQuantity =
    RemoteGuard.ValidateNumber(quantity, 1, 5, false)

if not validId or not validQuantity then
    return
end

-- O preço é consultado no catálogo do servidor.
local unitPrice = CATALOG[safeItemId]
if unitPrice == nil then
    return
end
```

O cliente informa o item e a quantidade desejada. O servidor aplica limite de chamadas, valida os argumentos e consulta seu próprio catálogo. O exemplo completo está em [RemoteRequestHandler.server.luau](examples/RemoteRequestHandler.server.luau).

### 2. Monitoramento de movimento

Exemplo de inicialização em um Script do servidor:

```lua
MovementGuard.Start({
    MaxHorizontalSpeed = 24,
    MaxVerticalStep = 42,
    TeleportDistance = 90,
    SampleInterval = 0.20,
    LatencyAllowance = 0.35,
    StrikesToFlag = 3,

    OnFlag = function(player, reason, strikes)
        warn("[SECURITY REVIEW]", player.Name, reason, strikes)
    end,
})
```

A detecção gera sinais para revisão. Não é recomendável aplicar banimento automático com base em uma única amostra. Veja [MovementGuardSetup.server.luau](examples/MovementGuardSetup.server.luau).

## Módulos principais

| Arquivo | Responsabilidade |
| --- | --- |
| [RemoteGuard.luau](modules/RemoteGuard.luau) | Validação de números, strings e instâncias; rate limit por jogador. |
| [MovementGuard.luau](modules/MovementGuard.luau) | Monitoramento server-side de deslocamento, tolerância e strikes. |
| [RemoteRequestHandler.server.luau](examples/RemoteRequestHandler.server.luau) | Exemplo de validação de uma solicitação de compra. |
| [MovementGuardSetup.server.luau](examples/MovementGuardSetup.server.luau) | Exemplo de configuração do monitor de movimento. |
| [Notas de análise estática](case-studies/static-analysis-notes.md) | Processo de revisão defensiva e reporte responsável. |\n| [Estudo: validação de remotes](case-studies/remote-validation-before-after.md) | Comparação entre padrão vulnerável e fluxo defensivo de compra. |\n| [Laboratório: movimento](case-studies/movement-detection-lab.md) | Plano de testes, tolerâncias e avaliação de falsos positivos. |\n| [Modelo de ameaças](docs/threat-model.md) | Ativos, superfícies de entrada, riscos e checklist de auditoria. |

## Pipeline de análise anti-cheat

<p align="center">
  <img src="assets/movement-review-pipeline.svg" alt="Etapas de coleta, análise, sinalização e revisão de movimento" width="100%" />
</p>

Os limites do monitor precisam ser calibrados para cada experiência: velocidade, habilidades, veículos, teletransportes legítimos, física e condições de rede. Os valores mostrados são parâmetros de demonstração, não uma configuração universal.

## Experiência em Roblox

Atuação como scripter e responsável por segurança/anti-cheat no projeto **Exército Brasileiro Real**, uma experiência Roblox.

Atividades desenvolvidas no contexto do projeto:
- planejamento de detecção automática de comportamentos incompatíveis com as regras da experiência;
- desenvolvimento e manutenção de interfaces e sistemas de jogo;
- implementação e integração de mecânicas como sprint R6 e Shift Lock;
- suporte a sistemas de patenteamento/rankeamento e controles relacionados.

Também realizo análise estática preventiva de scripts públicos, procurando falhas de validação server-side e possíveis caminhos de abuso, como alterações indevidas de posse de itens, skins ou permissões. A análise é feita sobre o código, fora do ambiente de jogo. Não executo exploits em experiências de terceiros nem testo acesso não autorizado em servidores de produção.

## Estudos técnicos e pesquisa\n\nAlém dos módulos Luau, o repositório agora inclui estudos de caso e documentação de revisão:\n\n- [Validação de RemoteEvents: antes e depois](case-studies/remote-validation-before-after.md)\n- [Laboratório de detecção de movimento](case-studies/movement-detection-lab.md)\n- [Modelo de ameaças para experiências Roblox](docs/threat-model.md)\n\nOs estudos descrevem cenários didáticos e planos de teste autorizados. Eles não são apresentados como auditorias independentes nem como resultados de testes em produção.\n\n## Meu padrão de segurança

1. **Servidor como autoridade:** decisões importantes não são delegadas ao cliente.
2. **Validação em camadas:** tipo, faixa, contexto, propriedade e frequência.
3. **Sinalizar antes de punir:** uma anomalia isolada não prova uso de exploit.
4. **Telemetria proporcional:** registrar somente o necessário para investigar.
5. **Testes autorizados:** somente em experiências próprias ou com permissão explícita.

## Estrutura do repositório

```text
roblox-security-portfolio/
├── README.md
├── assets/
│   ├── ghost-security-banner.svg
│   ├── ghost-roblox-lab.svg
│   ├── client-server-security.svg
│   └── movement-review-pipeline.svg
├── modules/
│   ├── RemoteGuard.luau
│   └── MovementGuard.luau
├── examples/
│   ├── RemoteRequestHandler.server.luau
│   └── MovementGuardSetup.server.luau
└── case-studies/
    └── static-analysis-notes.md
```

## Contato

- **GitHub:** [Davi324343](https://github.com/Davi324343)
- **Discord:** `ghost`

---

<sub>Este portfólio apresenta implementações de referência e exemplos didáticos. Revise, teste e adapte cada módulo às mecânicas e à arquitetura do seu jogo antes de usar em produção.</sub>
