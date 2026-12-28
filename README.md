# ghost | Roblox Security Portfolio

<p align="center">
  <img src="assets/ghost-security-banner.svg" alt="GHOST Roblox Security Portfolio" width="100%" />
</p>

<p align="center">
  <strong>Defensive Security • Luau • Roblox • Server-side Validation</strong>
</p>

Portfólio técnico focado em **segurança defensiva para experiências Roblox**, arquitetura client-server e desenvolvimento de controles anti-cheat em Luau.

O princípio central deste trabalho é simples: **o cliente solicita; o servidor valida e decide**. Sistemas de segurança devem reduzir oportunidades de abuso sem transformar lag, física legítima ou situações incomuns em punições automáticas.

## Áreas de atuação

- **Arquitetura client-server:** aplicação do princípio *Never Trust the Client*.
- **RemoteEvents e RemoteFunctions:** validação de tipos, limites, contexto, propriedade e frequência de chamadas.
- **Anti-cheat server-side:** monitoramento de movimento, sinais graduais e consideração de latência e falsos positivos.
- **Análise estática defensiva:** revisão de código para localizar validações ausentes e confiança excessiva no cliente.
- **Automação com Python:** apoio à organização, inspeção e análise de código e dados.

## Arquitetura de segurança

<p align="center">
  <img src="assets/client-server-security.svg" alt="Fluxo seguro de validação entre cliente, servidor e dados autoritativos" width="100%" />
</p>

O cliente nunca deve ser a fonte definitiva de informações sensíveis. Valores como moeda, inventário, dano, recompensas, permissões e progressão precisam ser conferidos e controlados pelo servidor.

## Projetos

| Projeto | O que demonstra |
| --- | --- |
| [RemoteGuard.luau](modules/RemoteGuard.luau) | Validação de números, strings e instâncias, além de rate limit por jogador. |
| [MovementGuard.luau](modules/MovementGuard.luau) | Monitoramento server-side de deslocamento com tolerância, strikes e callback de sinalização. |
| [Notas de análise estática](case-studies/static-analysis-notes.md) | Processo de revisão defensiva, exemplos de achados e reporte responsável. |

## Pipeline de análise de movimento

<p align="center">
  <img src="assets/movement-review-pipeline.svg" alt="Pipeline de coleta, análise, sinalização e revisão de movimento" width="100%" />
</p>

O monitor de movimento é um exemplo de referência. Seus limites precisam ser calibrados para velocidade, habilidades, veículos, teletransportes legítimos, física e condições de rede de cada experiência. Uma sinalização não equivale, por si só, a uma prova de trapaça.

## Experiência prática

Atuação como scripter e responsável por segurança/anti-cheat no projeto **Exército Brasileiro Real**, uma experiência da plataforma Roblox.

Atividades desenvolvidas no contexto do projeto:
- planejamento de detecção automática de comportamentos incompatíveis com as regras da experiência;
- desenvolvimento e manutenção de interfaces e sistemas de jogo;
- implementação e integração de mecânicas como sprint R6 e Shift Lock;
- suporte a sistemas de patenteamento/rankeamento e controles relacionados.

Também realizo análise estática preventiva de scripts públicos, procurando falhas de validação no servidor e possíveis caminhos de abuso, como alterações indevidas de posse de itens, skins ou permissões. Essa análise é feita fora do ambiente de jogo: não executo exploits em experiências de terceiros nem testo acesso não autorizado em servidores de produção.

## Princípios de implementação

1. **Autoridade no servidor:** decisões importantes não são delegadas ao cliente.
2. **Validação em camadas:** tipo, faixa, contexto, propriedade e frequência são verificados conforme a ação.
3. **Sinalizar antes de punir:** uma anomalia isolada não prova uso de exploit.
4. **Telemetria proporcional:** registrar somente o necessário para investigar e corrigir problemas.
5. **Segurança responsável:** testar apenas em experiências próprias ou com autorização explícita.

## Estrutura

```text
roblox-security-portfolio/
├── README.md
├── assets/
│   ├── ghost-security-banner.svg
│   ├── client-server-security.svg
│   └── movement-review-pipeline.svg
├── modules/
│   ├── RemoteGuard.luau
│   └── MovementGuard.luau
└── case-studies/
    └── static-analysis-notes.md
```

## Contato

- **Discord:** `ghost`

---

*Os módulos e diagramas são materiais de demonstração técnica. Revise, teste e ajuste cada implementação antes de utilizá-la em produção.*
