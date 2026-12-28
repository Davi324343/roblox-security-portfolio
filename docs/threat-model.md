# Modelo de ameaças: experiência Roblox

**Escopo:** guia de revisão defensiva para uma experiência Roblox própria.  
**Objetivo:** identificar decisões e dados que precisam permanecer sob autoridade do servidor.

## Ativos que precisam de proteção

- moeda, inventário e propriedade de itens;
- dano, saúde, recompensas e progressão;
- permissões, cargos e ações administrativas;
- estado de partidas, objetivos e resultados;
- dados persistentes e compras.

## Limite de confiança

O cliente controla a interface e pode solicitar ações por meio de remotes. O servidor deve tratar cada solicitação como entrada não confiável. Ocultar botões, desabilitar controles ou validar apenas no LocalScript não protege a operação.

## Superfícies de entrada

| Superfície | Risco | Controle defensivo |
| --- | --- | --- |
| RemoteEvents | Argumentos adulterados ou chamadas repetidas | Validação server-side, contexto e rate limit |
| RemoteFunctions | Solicitações abusivas ou retorno de dados indevidos | Validar entrada, limitar frequência e filtrar dados retornados |
| Movimento | Deslocamento incompatível com regras do jogo | Monitoramento contextual e tolerância |
| Sistemas de compra | Preço, quantidade ou saldo manipulados | Catálogo e transação controlados pelo servidor |
| Administração | Ações sem autorização | Permissão verificada no servidor em cada ação |
| Persistência | Dados inconsistentes ou duplicados | Validação, tratamento de falhas e operações idempotentes quando aplicável |

## Princípios de mitigação

1. O servidor calcula valores sensíveis e confirma propriedade/permissões.
2. Todo remote valida tipo, faixa, tamanho, contexto e frequência.
3. Operações econômicas verificam saldo e estado no servidor.
4. Ações administrativas exigem autorização server-side.
5. Detecções são sinais, não prova isolada.
6. Logs guardam somente informações necessárias à investigação.
7. Testes são feitos em ambientes próprios ou com autorização explícita.

## Prioridade de revisão

- **Crítica:** cliente pode conceder moeda, itens, permissões ou dano sem validação server-side.
- **Alta:** remote aceita argumentos sem limites ou permite spam com impacto relevante.
- **Média:** validação existe, mas falta contexto, controle de repetição ou tratamento de falhas.
- **Baixa:** mensagens, telemetria ou documentação podem ser melhoradas sem impacto direto na autoridade do servidor.

A prioridade deve considerar impacto, facilidade de abuso e exposição real da funcionalidade.

## Checklist de auditoria

- [ ] O servidor é a autoridade para dados e ações sensíveis?
- [ ] Cada remote valida os argumentos recebidos?
- [ ] Existe rate limit por jogador e por operação?
- [ ] O servidor verifica propriedade, saldo e permissões?
- [ ] Chamadas duplicadas podem causar concessões repetidas?
- [ ] Falhas parciais deixam dados inconsistentes?
- [ ] A detecção considera habilidades e mecânicas legítimas?
- [ ] Logs evitam dados pessoais desnecessários?
- [ ] O teste foi autorizado e documentado?

## Fora do escopo

Este documento não descreve exploração de jogos de terceiros, evasão de anti-cheat ou acesso não autorizado. É um roteiro para proteger e testar sistemas sob controle do desenvolvedor.
