# Fase 01 — estudo de setores, ritmo e pipeline de produção
Proposta de design, não implementação. Base auditada: 346f3ab4f168a18c66a39b8253a606e7b2202a68 (test). Autoridade: AGENTS.md e DIRETRIZ-MESTRE.md §1.1. Preservar poderes, controles, física, fantasia de poder e game feel. Microsetores especializados não substituem fases inteiras especializadas na campanha. Não modificar main.

## Diagnóstico
A fase atual (scripts/fase_01.gd) mede 11000×2400 u, com duas arenas de três ondas, descida corrosiva, dois relés, porta térmica, corredor de mísseis, Colosso e saída. Último CI #84: 73 derrotas, vitória em 49,67 s convencional e 46,28 s instantâneo, zero mortes; isso não mede duração humana. Dash aprovado a 4500 u/s atravessaria a largura inteira em 2,44 s em espaço livre. Aumentar largura ou HP não resolve a duração. Avisos atuais duram 2,5 s; HUD continua dizendo relés quando já é preciso derreter a porta. Teste usa laser e raio simultaneamente em trechos, portanto não demonstra domínio independente. Checkpoint copia paredes e atores; controlar entidades ativas ao ampliar o mapa.

## Métodos
Introduzir → desenvolver → variar → concluir; composição de ameaças complementares (combat chess); alternância de picos de combate e respiros ativos; orientação por geometria, silhueta, cor + texto/ícone e marco de saída. Greybox iterativo, seguido de vertical slice representativa. Sem importar sistemas novos de outros jogos.
Core loop: avançar → reconhecer ameaça/objetivo → resolver com repertório disponível → receber feedback de impacto/destruição → liberar passagem → avançar. Arena fechada só quando há combate obrigatório. Cada setor tem um objetivo principal legível e uma regra nova no máximo; alternar especialização e liberdade. Não exigir uma quota de uso; a condição física é que determina a habilidade necessária.

## Beat chart — 18 minutos alvo, primeira vitória sem mortes
Tempos de projeto, não timers, não previsões medidas. Meta inicial 15–20 min. Jogador experiente pode terminar muito antes. Cada setor inclui microdesafios variados e transição jogável, não ondas copiadas.
| Setor | Tempo | Protagonismo | Aprendizado, variação e conclusão |
|---|---:|---|---|
| S00 Entrada | 0:45 | Voo/dash livre | Voo seguro, frear e inverter; alvos frágeis e saída visível. |
| S01 Galeria cinética | 1:45 | Dash | Cinético isolado, depois trajetória V/Z em diferentes alturas; alvos livres como recompensa. |
| S02 Travessia | 1:00 | Levitação | Primeiro passagem ampla segura, depois corrosão sinalizada e deslocamento preciso. |
| S03 Segurança térmica | 2:00 | Laser | Magnético isolado, variação em altura e porta térmica; feixe sustentado e rajada como opções onde suficientes. |
| S04 Rede elétrica | 1:45 | Raio | Blindado isolado, grupos próximos (saltos até 235 u), ameaça móvel e cadeia; alvos livres complementares. |
| S05 Pátio físico | 2:00 | Superforça | Agarrar robô ou módulo, largar, lançar e SMASH; alvos posicionados para colisão; carga reserva acessível. |
| S06 Trava e aríete | 1:30 | Laser + superforça | Guarda com trava térmica: laser abre, impacto físico resolve. Ensinar separado antes de misturar escoltas. |
| S07 Arena mista | 2:30 | Livre + especialistas | Raio controla grupo, dash atravessa cinéticos, laser elimina magnéticos, superforça usa cenário. Sequência raio→dash incentivada, não exigência fictícia. |
| S08 Corredor de mísseis | 1:45 | Laser + voo | Interceptar ou esquivar mísseis, destruir relés, derreter portão e atravessar precisão. Sem lançadores fora da tela. |
| S09 Colosso | 2:30 | Repertório completo | Escudo laser, circuito raio, blindagem física, núcleo dash; ataques ensinados antes. Duração alvo condicionada ao balanceamento, sem HP inflado ou invulnerabilidade passiva. |
| S10 Saída | 0:30 | Livre | Descompressão, conclusão e storytelling a aprovar. |
Total 18:00. Revisar duração após playtest; se a rota permanece curta, adicionar decisões e desafios distintos, nunca espera vazia.

## Matriz de obrigatoriedade
Dash: cinético só recebe impacto direto. Laser: magnético/porta/trava. Raio: blindado elétrico exclusivo. Superforça: guarda aberto requer arremesso/SMASH. Levitação: precisão por geometria, mas ainda não demonstrada indispensabilidade distinta da locomoção/dash; testar contorno em todos modos e velocidades. Combinação necessária comprovável laser→superforça; demais combos incentivados até regra funcional validada. Mísseis são interceptáveis pelo laser e esquiváveis; não fingir que interceptar é sempre obrigatório. Nenhum botão desativado para ensinar. Super Dash não pode ignorar regras de dano e gates.

## Clareza e anti-softlock
Cada setor define objetivo persistente (verbo + alvo + condição), contador quando pertinente, marcador local de saída/objetivo inclusive fora do quadro, texto curto ao falhar por canal incompatível e sinal visual distinto do ambiente. Exemplo: DERRETA A TRAVA → ARREMESSE O GUARDA → SAÍDA ABERTA. Avisos temporários apenas reforçam. Não esconder ameaça ou condição atrás do HUD; checar 3 presets, PC e tela mobile pequena. Não usar cor como único código. Instrução contextual ao ficar sem progresso por tempo calibrável, sem pausar nem penalizar. Primeiro contato de cada regra em segurança; checkpoints antes de cada desafio significativo e depois de desbloqueios persistentes. Reposição de carga física se necessária; nunca reaparecer enquanto agarrada. Testar perda de foco, morte durante gesto, restauração da trava/porta, saída e reinício.

## Arquitetura proposta
Extrair descrição declarativa de setor (id, região, entrada, saída, condição de conclusão, grupos, perigos, objetivo, hint contextual, checkpoint). Manter scene fase_01 como interface, solver de laboratorio.gd como autoridade, HUD atual ligado a objetivo contextual; migrar incrementalmente, sem reescrever física. Adaptar progressão/testes hardcoded stage 0–7 por ids estáveis e critérios de setor. Separar collision shape/logic de visual nodes para trocar placeholders por arte sem alterar alcance ou abertura. Só entidades relevantes ativas; limitar projéteis, FX, partículas e custos de checkpoint. Manter controle/câmera aprovados; resolver divergência main/test separadamente.

## Ordem de produção proposta (não decisão de arte aprovada)
A: mapa e beat chart da campanha, sem construir campanha toda.
B: fase 01 greybox completa e jogável; placeholders comunicativos (proporções, silhuetas, contraste, indicadores e efeitos existentes). Medir ritmo, obstáculos, uso de poderes, compreensão.
C em paralelo: identidade artística, personagem/escala, câmera/enquadramento, kit modular mínimo, UI, efeitos e áudio. Não produzir todos os assets nem fixar estilo visual sem aprovação.
D: vertical slice de 2–3 min proposta, usando setor misto representativo, com arte/áudio/feedback quase finais, mobile e PC. Validar legibilidade em velocidade, custo de assets, FPS e pipeline. Ajustar greybox se arte revela problemas.
E: após aprovação da slice e da fase greybox, finalizar arte da fase 01 inteira e balancear Colosso pela curva de aprendizado. Playtest final. F: replicar pipeline nas demais fases. Não deixar arte toda para o fim; não polir layout instável.

## Validação
CI: cinco suítes existentes e rotas de integração por modo, velocidades extremas, reset, entradas touch, canais de dano individuais, ausência de poderes um por vez, combinação necessária, passagem/colisão, checkpoint, contadores, softlock, telegraph e FPS real separado. Instrumentar duração por setor, tentativas, progresso, dano, tempo sem progresso e uso efetivo dos poderes; não coletar dados pessoais. Testes humanos (meta inicial 5 novos jogadores) em PC e mobile sem explicar controles externamente; medir mediana e intervalo de primeira vitória, mortes, clareza da próxima ação, repetição e satisfação. Não usar tempo do bot como meta humana. Alterar uma variável por iteração; meta 15–20 min sujeita a validação. Não declarar fase comercial antes de aprovação.

## Referências
Diretriz mestre, ECOLOGIA-COMBATE.md, DASH-SEQUENCIAL.md, LASER-LEVEL-DESIGN.md, RAIO-ELETRICO.md, SUPERFORCA.md, COLOSSO.md, GAMEFEEL.md.
Epic, Project Setup and Level Blockout: https://dev.epicgames.com/documentation/unreal-engine/designer-01-project-setup-and-level-blockout-in-unreal-engine
Game Developer, What you should take out of Pre-Production: https://www.gamedeveloper.com/game-platforms/what-you-should-take-out-of-pre-production
Unity, The placeholder asset problem: https://unity.com/blog/placeholder-asset-problem

## Implementação greybox — primeira passagem
A cena inicial passa a ser fase_01_expandida.tscn, com 17 salas nos 11 setores; fase_01.tscn permanece como cenário de regressão. Portões físicos, objetivos persistentes, geometria de voo e checkpoints por sala. Tempos alvo não são impostos. A duração e pressão do Colosso ainda precisam de playtest e expansão iterativa; não há arte final.

## Iteração 2 — expansão por variedade
A primeira versão com 17 salas completou os dois modos no CI #87 (554 verificações, zero erros; 40,25 s convencional e 36,33 s instantâneo, 58 inimigos). Foi insuficiente como orçamento de conteúdo, não uma medida humana. Expandida para 26 salas: respiro de destruição livre, segunda travessia de precisão, desafios adicionais por habilidade, duas câmaras de mísseis/relés, novos arranjos de cobertura e cargas, sinal persistente de objetivo e dica contextual. Cura por mudança de setor, não por micro-sala (checkpoint ainda restaura vida). Mantidos HP, poderes e controles. Ainda é greybox, duração humana precisa ser medida.

## Revisão após playtest do responsável
Reprovados: repetição em 2 minutos, inimigos fracos e indistintos, dash dominante, levitação sem função, ausência de puzzles reais e chefe ilegível. Antes de arte final/duração, validar a linguagem visual funcional. Primeira intervenção: leitor espacial contínuo (estático e móvel) e transporte de módulo por vão até encaixe, com reposição se perdido; silhuetas procedurais distintas, feedback de rejeição, mudança física de defesa no Colosso, interceptadores tardios com mísseis interceptáveis. Sem redução do dash ou aumento de HP. Substitui uma sala repetitiva por puzzle; total de inimigos reduzido. Necessidade de levitação em sentido estrito (versus pulsos de dash com parada) ainda precisa de auditoria; objetivo é vantagem de controle fino, não bloquear botões. Próximas iterações: variar tarefas, ajustar ameaça, playtest sem texto, contrafactuais.
