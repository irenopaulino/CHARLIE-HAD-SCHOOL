# Raio elétrico — auditoria, arquitetura e fechamento experimental

Base: cdb30e07923e2f6e3580dc8a2fee4dcd50ec82f6, branch test. Autoridade: AGENTS.md e docs/DIRETRIZ-MESTRE.md §4.3.

## Diagnóstico
Mira elétrica escrevia aim compartilhado com movimento e superforça; escolha recalculada sem estabilidade; stun = 0.12 sobrescrevia stuns físicos mais longos; Colosso permanecia incapaz de atacar enquanto sob descarga; laboratório ignorava paredes; relés podiam receber dano sem arco visível simultaneamente à cadeia. Sem redefinir função do poder.

## Arquitetura
Entrada independente electric_aim; thumb relativo à escala dos controles (8 u), direção imediata, segue intenção comum até primeiro arraste. PC mouse direito capturado, coordenadas sem shake. Soltura/foco/reset limpam apenas canais relevantes. Seleção de raiz pondera distância e ângulo, histerese de 55 u de score para empates, mudança manual acumulada de 8° invalida trava; alcance/cone/visibilidade obrigatórios inclusive para retenção. Cadeia ordenada sem repetição, até 4 alvos, saltos inferiores a 235 u, instantânea no tick; rota congelada antes de dano para manter propagação no tick da morte do condutor. Magnético e alvo agarrado excluídos. Paredes bloqueiam todo salto e arco vazio. Relé mantém interação direta quando não há cadeia em robôs; nenhuma porta térmica recebe dano elétrico por esta alteração.

## Regras e calibração
180 DPS raiz; 129,6 / 93,312 / 67,18464 DPS nos saltos; total ideal 470,09664 DPS. Alcance 700, quatro alvos, multiplicador 0,72 preservados. Blindado especializado mantém destruição instantânea. Stun normal 0,12 s renovável, max com stun anterior. Colosso: orçamento de exposição 0,35 s, recuperação 1,1 s (stun residual até 0,12 s), dano integral durante recuperação. Isso não é cooldown do jogador nem imunidade de dano. Exposição limpa depois que a carga elétrica residual desaparece, ou ao fim da recuperação. Valores experimentais a testar; ataques físicos continuam independentes.

## Feedback
Arco angular adaptado à distância, espessura por posição na cadeia, pequenas faíscas nos contatos existentes, sem adicionar alvos decorativos. Som zap existente imediatamente na ativação e +3 dB quando em contato, sem novos assets, sem alteração de câmera/dash/laser. Sem flash global, sem alteração de direção artística. Nenhuma haptic adicional para evitar conflito com dash. Testes sintéticos e integração campanha; escuta, ergonomia e FPS reais dependem de playtest.
