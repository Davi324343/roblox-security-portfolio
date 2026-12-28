# Laboratório: detecção defensiva de movimento

**Tipo:** laboratório conceitual para experiência própria  
**Status:** parâmetros ilustrativos; requer testes e calibração no Roblox Studio.

## Objetivo

Descrever como um servidor pode identificar deslocamentos incompatíveis com as regras de movimento de uma experiência, sem tratar uma única anomalia como prova conclusiva de trapaça.

## Sinais observados

- deslocamento horizontal por intervalo de amostragem;
- variação vertical;
- deslocamentos muito grandes entre amostras;
- repetição de amostras anormais;
- recuperação do comportamento dentro dos limites esperados.

O módulo [MovementGuard.luau](../modules/MovementGuard.luau) mantém uma amostra por jogador, aplica tolerâncias configuráveis e acumula strikes. Ao atingir o limite configurado, chama a função `OnFlag`.

## Por que a tolerância importa

A movimentação legítima pode variar por causa de latência, física, rampas, saltos, habilidades, veículos, impulsos, teletransportes previstos pelo jogo e mudanças de personagem. Um limite fixo sem contexto pode gerar falsos positivos.

Antes de ativar a detecção, documente:
- velocidade normal e máxima permitida;
- habilidades que alteram velocidade ou altura;
- locais em que teleporte é legítimo;
- veículos, plataformas móveis e forças físicas;
- estados em que o personagem não deve ser monitorado.

## Plano de testes no Studio

1. **Movimento normal:** caminhar, correr e pular dentro dos limites do jogo.
2. **Condições de rede:** repetir testes com latência simulada e observar falsos positivos.
3. **Habilidades legítimas:** testar cada habilidade, impulso, veículo e teleporte autorizado.
4. **Amostra anormal isolada:** confirmar que um único sinal não provoca punição automática.
5. **Anomalias repetidas:** confirmar que a sinalização ocorre no limiar configurado.
6. **Respawn e saída:** confirmar que o estado anterior é limpo e não contamina o personagem seguinte.

## Critérios de avaliação

| Critério | Resultado a registrar |
| --- | --- |
| Falsos positivos | Quantos movimentos legítimos geraram sinal |
| Detecção | Quais cenários de teste foram sinalizados |
| Latência | Como a tolerância afetou os resultados |
| Respawn | Se a amostra foi reiniciada corretamente |
| Desempenho | Custo do monitoramento com a quantidade esperada de jogadores |

## Resposta recomendada

Use a sinalização para telemetria e revisão. Combine múltiplos sinais, contexto do jogo e histórico antes de tomar medidas. Evite banimento automático baseado somente em velocidade ou em um único deslocamento.

## Limitações conhecidas

Este módulo é uma base didática, não um anti-cheat completo. Não conhece automaticamente as habilidades específicas do jogo, não valida toda a física e não substitui testes com cenários reais. Os valores padrão e os exemplos de configuração não devem ser copiados para produção sem calibração.
