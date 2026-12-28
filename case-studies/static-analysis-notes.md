# Notas de análise estática defensiva

## Objetivo

Avaliar scripts Luau de forma preventiva para encontrar decisões de segurança que estejam sendo tomadas no cliente, validações ausentes no servidor e caminhos que possam permitir abuso de funcionalidades.

A análise é feita sobre o código disponível, fora do ambiente de jogo. Não executo exploits em jogos de terceiros, não tento obter acesso não autorizado e não testo vulnerabilidades em servidores de produção.

## Roteiro de inspeção

1. **Mapear a superfície de comunicação**
   - Localizar `RemoteEvent` e `RemoteFunction`.
   - Identificar quais dados o cliente envia e quais ações cada endpoint dispara.
   - Rastrear os handlers correspondentes no servidor.

2. **Verificar autoridade e validação**
   - Confirmar se o servidor verifica tipo, faixa, quantidade e formato dos argumentos.
   - Verificar se a ação é permitida para aquele jogador naquele contexto.
   - Conferir se o servidor valida distância, estado do personagem, cooldown e pré-requisitos.
   - Procurar decisões confiadas exclusivamente ao cliente, como preço, dano, recompensa ou nível de acesso.

3. **Revisar recursos e permissões**
   - Para itens e skins, verificar se o servidor consulta o inventário/autorização real do jogador antes de equipar, transferir ou conceder.
   - Para permissões, conferir se cargos, grupos e privilégios são resolvidos no servidor.
   - Procurar caminhos em que um identificador enviado pelo cliente seja aceito sem checagem de propriedade.

4. **Avaliar abuso e resiliência**
   - Verificar limites de frequência por jogador.
   - Examinar tratamento de valores inválidos, números não finitos e tabelas inesperadas.
   - Conferir se erros ou dados manipulados podem causar estados inconsistentes.
   - Considerar latência, respawn e mecânicas legítimas antes de classificar uma anomalia.

## Exemplo de achado

**Categoria:** validação de propriedade ausente.

**Sinal no código:** um handler recebe do cliente o identificador de uma skin e atualiza o personagem sem consultar a fonte de dados de inventário mantida pelo servidor.

**Risco:** o servidor pode aceitar uma solicitação para equipar um recurso que o jogador não possui.

**Correção recomendada:** tratar o identificador recebido como entrada não confiável, consultar o inventário no servidor, validar elegibilidade e só então efetuar a alteração.

O exemplo descreve uma classe de falha e sua correção. Não inclui execução de exploit nem instruções para abusar de uma experiência real.

## Registro e reporte responsável

Para cada achado, registrar:
- arquivo e trecho relevante;
- comportamento esperado e comportamento observado no código;
- impacto potencial, sem exagerar a severidade;
- pré-condições necessárias;
- correção sugerida;
- limitações da análise estática.

Compartilhar o relatório apenas com os responsáveis pelo projeto, por canal privado e com detalhes suficientes para reproduzir a revisão de forma autorizada. A confirmação dinâmica deve ocorrer somente em ambiente próprio ou com autorização explícita.

## Limitações

Análise estática não prova, por si só, que uma falha é explorável. Código incompleto, módulos externos, configuração de remotes e lógica de outros serviços podem alterar a conclusão. Achados devem ser tratados como hipóteses técnicas até serem revisados pelos responsáveis.
