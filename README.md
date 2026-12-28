# ghost | Roblox Security Portfolio

Portfólio técnico voltado à **cibersegurança defensiva**, à segurança de experiências Roblox e à implementação de controles anti-cheat em Luau.

Meu foco é desenvolver sistemas que validem ações no servidor, reduzam a superfície de abuso e produzam sinais úteis para investigação, sem transformar variações normais de conexão em punições indevidas.

## Competências

- **Arquitetura client-server:** aplicação do princípio *Never Trust the Client*. O cliente solicita; o servidor valida e decide.
- **RemoteEvents e RemoteFunctions:** validação de tipos, limites, contexto da solicitação e frequência de chamadas.
- **Anti-cheat server-side:** monitoramento de movimento, sinalização progressiva e tratamento cuidadoso de latência e falsos positivos.
- **Análise estática defensiva:** leitura de código para localizar validações ausentes, confiança excessiva no cliente e pontos de abuso.
- **Automação com Python:** apoio à organização, inspeção e análise de código e dados.

## Experiência prática

Atuação como scripter e responsável por segurança/anti-cheat no projeto **Exército Brasileiro Real**, uma experiência da plataforma Roblox.

Atividades desenvolvidas no contexto do projeto:
- planejamento de detecção automática de comportamentos incompatíveis com as regras da experiência;
- desenvolvimento e manutenção de interfaces e sistemas de jogo;
- implementação e integração de mecânicas como sprint R6 e Shift Lock;
- suporte a sistemas de patenteamento/rankeamento e controles relacionados.

Também realizo análise estática preventiva de scripts públicos, procurando falhas de validação no servidor e possíveis caminhos de abuso, como alterações indevidas de posse de itens, skins ou permissões. Essa análise é feita fora do ambiente de jogo: não executo exploits em experiências de terceiros nem testo acesso não autorizado em servidores de produção.

## Projetos deste repositório

| Arquivo | Objetivo |
| --- | --- |
| [RemoteGuard.luau](modules/RemoteGuard.luau) | Validação de dados recebidos e rate limit por jogador. |
| [MovementGuard.luau](modules/MovementGuard.luau) | Monitoramento server-side de deslocamento, com tolerância e sinalizações. |
| [static-analysis-notes.md](case-studies/static-analysis-notes.md) | Processo de análise estática e reporte responsável. |

## Princípios de implementação

1. **Autoridade no servidor:** moeda, inventário, dano, permissões, recompensas e progressão são decididos no servidor.
2. **Validação em camadas:** tipo, faixa, contexto, propriedade e frequência devem ser verificados conforme a ação.
3. **Sinalizar antes de punir:** uma anomalia isolada não prova uso de exploit. Latência, física e condições da experiência precisam ser consideradas.
4. **Telemetria proporcional:** registrar somente o necessário para investigar e corrigir problemas.
5. **Segurança responsável:** testar apenas em experiências próprias ou com autorização explícita.

## Estrutura

```text
roblox-security-portfolio/
├── README.md
├── modules/
│   ├── RemoteGuard.luau
│   └── MovementGuard.luau
└── case-studies/
    └── static-analysis-notes.md
```

## Contato

- **Discord:** `ghost`

---

*Os módulos são exemplos de referência e precisam ser ajustados aos limites, às mecânicas e à topologia de cada experiência antes de uso em produção.*
