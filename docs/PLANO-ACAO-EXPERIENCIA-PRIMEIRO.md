# PLANO DE AÇÃO — FASE 01, EXPERIÊNCIA PRIMEIRO
14/12/2026 | Base test b10a65bc1a20bc262701b209fc989086a6f74b8c
Status: plano executável, não implementação nem aceite. Autoridade: protocolo de mudança de paradigma do diretor; complementar à diretriz mestre, que permanece intacta. Somente test a partir do HEAD; main intocada, sem novas branches.
 
## 0. Evidência e decisão
A cena de entrada é fase_01_expandida.tscn. ROOMS tem 26 salas, 10 de máquinas, 8 de combate e 25 gates. enter_room limpa inimigos/projéteis e fecha a passagem anterior; finish_room abre a seguinte. advance_stage é condicionado a conclusão local. Isso dificulta perseguições, consequências entre áreas e escolhas de rota. A abertura é leitor obrigatório seguido de especialistas isolados. O CI #49207487744 do HEAD base concluiu com sucesso (https://github.com/irenopaulino/CHARLIE-HAD-SCHOOL/actions/runs/49207487744); o workflow executa smoke, phase_smoke, phase_integration, sector_integration, display_smoke e combat_smoke. Não há playtest novo nesta análise. Feedback humano de monotonia em ~2 minutos prevalece sobre CI verde.
 
Preservar laboratorio.gd, superforca.gd, controles, modos do dash, velocidades, solver, laser, raio, levitação, destruição e HUD de calibração. Sem novos poderes, botões, cooldown, stamina, atributos ou HP inflado. Preservar a fase antiga como referência de regressão se for necessário desacoplar a nova cena. Não criar engine genérica de eventos por antecipação.
 
Referências consultadas: ritmo e playtest https://book.leveldesignbook.com/process/preproduction/pacing e https://book.leveldesignbook.com/process/blockout/playtesting ; bloco jogável https://book.leveldesignbook.com/process/blockout ; GDC Celeste https://gdcvault.com/play/1024307/Level-Design-Workshop-Designing-Celeste ; DOOM combat roles https://www.gamedeveloper.com/design/-make-me-think-make-me-move-new-i-doom-i-s-deceptively-simple-design ; descoberta em puzzles https://www.gamedeveloper.com/design/indiecade-inside-jonathan-blow-s-puzzle-design-process . Aplicação autoral, sem copiar sistemas.
 
## 1. Caminho crítico, por entregas verificáveis
| ID | Pacote | Dependência | Entrega / gate |
|---|---|---|---|
| P0 | Baseline e proteção | nenhuma | HEAD/main registrados, CI base preservado, cena antiga/regressão acessíveis; inventário de interfaces e referências rígidas |
| P1 | Abertura integrada | P0 | Sete beats conectados; sem leitor ou quatro salas de poder obrigatórios; duas decisões com consequência; build Web candidata para diretor |
| P2 | Corpo da aventura | P1 com feedback | Dois blocos integrados de combate, exploração, perseguição e risco ambiental; eliminar tarefas redundantes da rota; mundo reage |
| P3 | Puzzles reais | P1; integrar em P2 | Dois problemas obrigatórios de naturezas distintas (dedução e física), terceiro opcional se funcionar; pistas, recuperação e playtest cego |
| P4 | Clímax e Colosso | P2+P3 | Combate gigante legível, mudanças de estratégia, transformação ambiental e fuga/conclusão; matriz de domínio completa |
| P5 | Integração, apresentação e aceite | P4 | Fase inteira, PC/mobile, CI, regressão, performance, comparação A/B e aceite explícito |
 
P1 é a primeira entrega de gameplay; P0 é preparação curta, não um ciclo de ferramentas. P2/P3 não devem ser iniciados em escala antes do feedback de P1. P4 não aumenta HP para preencher duração. P5 não autoriza main ou fase 2. Nenhuma estimativa de prazo ou duração é garantia; não usar cronômetro artificial. Cada pacote termina em candidato jogável quando tecnicamente estável, não só relatório.
 
## 2. P0 — proteção e implementação incremental
- Verificar HEAD de test e main antes de cada alteração; registrar baseline sem criar branch/tag de trabalho. Reutilizar cenas existentes e commit como referência.
- Mapear interfaces reset, enter_room, finish_room, advance_stage, save_checkpoint, restore_checkpoint, objective_text/detail/target/hint, spawn_room_roster, update_enemies, enemy_motion_goal, break_wall, room_region e hooks de colisão. Identificar testes que dependem de ROOMS/id/ordem. Não alterar solver global para acomodar layout.
- Preservar a cena expandida existente como fixture de regressão e construir candidata em cena/script de composição separados se isso evitar romper os testes. Decisão de implementação: escolher menor diff sustentável após mapear herança; sem duplicar 90 KB de código ou criar segundo solver. Trocar run/main_scene para a candidata apenas quando o pacote P1 integrar um percurso completo até a fase antiga ou conclusão explícita da slice; não apresentar slice como fase final.
- Definir estado mínimo por acontecimento (inativo/ativo/concluído, resultado, atores relevantes, mudança física); região e progressão deixam de ser sinônimos. Atores persistem entre regiões adjacentes enquanto relevantes; desativar fora do alcance por orçamento, não matar/sumir diante do jogador. Portões só com justificativa. Não criar editor ou DSL.
- Checkpoint por marco causal, incluindo resultado do mensageiro, geometria alterada, atores, descobertas e objetivo. Restaurar deterministicamente; não duplicar reforços, recompensas, paredes ou efeitos. Morte/reinício preservam regras anteriores.
 
## 3. P1 — os primeiros dois minutos de referência
Contexto candidato: instalação robótica de contenção em crise, Charlie busca sair; nenhum detalhe narrativo canônico aprovado. Layout contínuo, rotas superiores e inferiores onde couberem, não sete salas com sete gates. Tempos são orçamento editorial para um jogador inicial, não timers nem garantia.
| Beat | Contexto/objetivo | Decisão | Resultado observável | Gate de design |
|---|---|---|---|---|
| 1 (0–15 s) | Hangar em pane, Charlie sai | Cruzar ou destruir destroços e patrulha | Abertura e sensação de poder | Sem tutorial compulsório ou exterminar todos |
| 2 (15–30 s) | Mensageiro voa ao posto | Interceptar por múltiplos meios ou avançar | Alarme altera composição da emboscada | Dois resultados jogáveis, sem falha instantânea |
| 3 (30–55 s) | Defesa tenta conter Charlie em alturas diferentes | Escolher altura, cobertura, ataques ou contorno | Abre rota, inimigos podem recuar | Objetivo espacial, não só contagem de mortes |
| 4 (55–70 s) | Passarela cede na crise | Passar por cima ou por baixo | Destroços bloqueiam um caminho e liberam outro | Ambas rotas alcançáveis, sem morte inevitável |
| 5 (70–85 s) | Galeria frágil e piso rachado | Investigar ou seguir | Descoberta opcional atrás de estrutura | Sem coletável obrigatório ou novo botão |
| 6 (85–110 s) | Placas/arquivo apontam saídas incompatíveis | Deduzir qual rota realmente conecta à saída | Atalho/rota alternativa; erro dá feedback | Problema justo e breve, sem HUD entregar resposta |
| 7 (110–120 s) | Gigante de manutenção cruza hangar | Acompanhar ou contornar | Geometria e ameaça do setor seguinte mudam | Escala e impacto sem cutscene que retire controle |
 
Mapa lógico: hangar -> túnel do mensageiro -> pátio vertical -> passarela -> galeria com segredo -> observatório/arquivo -> corredor do gigante. Mensageiro interceptado / escapou muda defesa seguinte; nenhuma decisão pode softlockar. Não adicionar pressão de tempo global: apenas eventos com movimento e sinalização coerentes. Os 7 beats podem se sobrepor; não forçar tempo por paredes. Sem violência contra humanos: alvos robóticos e instalações ficcionais.
 
Primeira entrega técnica: código da abertura, geometria legível, dois resultados de alarme, rotas alternativas, segredo real, puzzle curto, gigante e transição. Testes: ambos resultados, ambas rotas, morte antes/depois do colapso, sair sem segredo, reiniciar, modo convencional/instantâneo, touch e desktop. Se o gigante exigir sistema novo amplo, usar ator/estrutura cinemática existente com colisão e feedback, não cortar sua consequência espacial.
 
## 4. P2 — corpo e ritmo da fase
- Bloco A: poço vertical com ameaça móvel, galeria de destruição/cascata, fábrica que fornece reforços, puzzle espacial ou lógico, respiro de exploração. Usar IDs 5/9/15/19 e mecanismos selecionados; não preservar ordem dos antigos setores por obrigação.
- Bloco B: pressão de artilharia, trânsito por máquinas ativas, defesa mista com proteção/retirada, contrapesos e central instável. IDs 14/17/20/21/22 são acervo; IDs 1/12/23 saem da rota obrigatória conforme triagem; 3/6/18 só voltam se agregarem descoberta própria.
- Inimigos: mensageiro comunica alarme; interceptador disputa espaço; protetor mantém aliados vivos; artilheiro cobre área; especialista contrabalança poder por propriedade visível; comuns são alvos livres. Pelo menos três condições de sucesso (atravessar, interromper ameaça, vencer resistência); não contar variação de HP como variedade.
- Reutilizar os 40 candidatos de FASE-01-TRIAGEM-E-CATALOGO-40.md; escolher os que criam causalidade. Meta inicial proposta para fase inteira: 15–20 beats distintos incluindo a abertura, não 15–20 salas; quantidade/duração ajustáveis por teste humano.
 
## 5. P3 — puzzles com especificação verificável
A. Dedução da rota (abertura): mapa mostra conexões A/B e um bloqueio real visível; placas antigas e indicador atual são distinguíveis. Jogador cruza informação para escolher a rota funcional. Erro não mata nem reinicia. Não apontar solução no HUD. Execução: atravessar.
B. Contrapeso: plataforma necessita equilíbrio; marcas de massa e distâncias visíveis. Exemplo autoral: contrapeso fixo 6 unidades a 2 marcas do pivô; módulos 3 e 4 unidades; posições disponíveis 1–4 marcas. 3 a 4 marcas ou 4 a 3 equilibram, se módulos forem alternativas. Feedback de inclinação e possibilidade de recuperar carga. Usar abstração física legível, sem exigir cálculo externo. Execução breve. Validar que a geometria impede contornar obstáculo com dash por acidente.
C. Opcional: rede de alimentação com três cargas identificadas e dois circuitos com capacidades; deduzir distribuição sem exceder limites; reação visível. Só produzir se A/B passarem por playtest cego. Não contar destruir relés ou transportar caixa como puzzle.
 
Cada puzzle: estado inicial, pistas suficientes, hipótese, ações possíveis, solução(s), feedback de erro, recuperação, teste sem dificuldade motora. Não implantar dezenas de máquinas antes de validar dois problemas.
 
## 6. P4 — Colosso
O gigante da abertura antecipa escala. Na central, Colosso defende contenção por comportamento legível. Primeiro confronta Charlie com espaço/ataque aéreo; depois sistemas de defesa e cobertura alteram arena, abrindo oportunidades de combinação; clímax de fuga por estrutura transformada. Reutilizar as quatro defesas existentes quando legíveis, evitando sequência de quatro cadeados desconectados. Sinais de postura, geometria e reação física precedem texto. A combinação obrigatória precisa ter justificativa causal (ex.: laser abre proteção térmica, superforça desloca componente exposto); confirmar com testes. Não aumentar HP ou cadência indiscriminadamente.
 
Matriz de domínio candidata da fase mista: dash em interceptação/impacto contra cinéticos com condição física necessária; laser em defesa magnética e proteção térmica; raio em blindado/circuito sob pressão; superforça em componente pesado que outros ataques não deslocam; levitação em precisão/estabilidade espacial. São hipóteses de design: se o dash pulsado contornar precisão ou outro poder resolver ponto obrigatório, redesenhar geometria/comportamento sem nerf. Testar um poder de combate por vez + locomoção básica e omissão de cada habilidade; combinação isolada deve falhar quando necessária. Não obrigar todos os poderes em cada beat; não usar quota de apertos.
 
## 7. P5 — apresentação e gates
- Antes de polimento: bloco jogável, legibilidade da geometria e contrastes, referências visuais, dinâmica de câmera já aprovada. Som e partículas reforçam causa e consequência; sem reescrever gamefeel aprovado. Arte final após layout estável.
- CI existente: importar Godot 4.5 e seis suítes, manter cobertura antiga; nova suíte para eventos e rotas candidata, reproduzir fluxo com input real/simulado sem setar estados de vitória diretamente. Não remover asserções antigas apenas para verde. Testar colisão swept, estados, persistência, checkpoint, reset, saída, HUD, touch, três perfis de câmera, fullscreen e ambos dash. Testes de CPU/FPS em aparelho físico não são substituídos por headless.
- Playtest: comparar build anterior e candidata, diretor primeiro; se possível 3–5 jogadores novos sem instrução externa, PC e mobile. Registrar ponto de primeira diversão/tédio, escolhas espontâneas, entendimento de objetivos, solução dos puzzles, mortes, vontade de continuar, duração e FPS. Meta de referência: perceber variedade antes de 2 minutos; não transformar isso em quota de timers. Puzzles aprovados só se raciocínio for observado. Resultado humano não pode ser fabricado; sem teste, status candidato.
- Gates do protocolo: identidade, diversão, originalidade, agência, inteligência, ritmo, técnica e validação humana. Todos registrados por encontro. Reprovação obriga revisar/remover; não avançar fase 2 sem aceite explícito.
- Entrega: repo, branch, SHA completo, link jogável associado ao SHA pelo fluxo GAME-SERVER, mudanças perceptíveis, resultados reais, limitações. Sem merge em main sem autorização. O CI comprova comportamentos, não diversão.
 
## 8. Riscos e decisões
Portões/IDs hardcoded: manter fixtures antigas e migrar teste novo por estados de evento. Atores persistentes: orçamento e limpeza fora de vista. Geometria mutável: validar rotas e rollback. Excesso de cenas: usar acontecimentos que se sobrepõem. Especialistas virarem cadeados: distribuir função no combate. Puzzle vira transporte: reduzir execução e testar inferência. Performance mobile: reutilizar entidades, medir no hardware. Narrativa/hangar/tempos/quantidade de beats são propostas, não canon ou prazo aprovado.
 
PRÓXIMA AÇÃO: P0 e implementação da abertura P1 como uma entrega jogável, sem esperar por outro estudo. Este commit é documentação do plano, não alteração de gameplay.
