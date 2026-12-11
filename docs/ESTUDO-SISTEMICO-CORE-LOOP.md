# Estudo sistêmico de CHARLIE HAD SCHOOL — profundidade, identidade e desafio
Base auditada: 182cb3413a4ef6daf4bd8347623b2fc89f8d7ca9 (test). Status: estudo e proposta para validação, NÃO implementação. Prevalecem AGENTS.md e DIRETRIZ-MESTRE.md. Feedback do responsável: fase repetitiva, inimigos fracos, dash dominante, levitação inútil, puzzles de minigame, fase horizontal rasa, falta de alma, contexto narrativo e satisfação. O jogo deve exigir pensamento, execução, direção, timing e domínio de poderes sem enfraquecer Charlie. Manter main, controles e física aprovados, sem novas habilidades/botões, mana, cooldown, XP, atributos ou mira automática de dash. Arte final depois do gameplay; comunicação funcional desde o greybox.

## Diagnóstico
26 salas, 97 inimigos, leitor de ocupação, transporte de célula, relés e Colosso. CI #91: 554 verificações positivas, zero erros, vitória 76,30 s convencional e 68,67 s instantâneo, zero mortes. Isso não mede diversão nem duração humana. Bot combina laser/raio frequentemente, não demonstra escolhas independentes. A fase repete portão, alvo, eliminação, avanço. Leitor: ocupar e esperar. Célula: pegar e encaixar. Relés: destruir objetos. Boss: quatro canais sucessivos. Blindado elétrico morre no primeiro contato (electric_damage). Projéteis comuns não ferem durante dash efetivo; mísseis/corrosão podem ferir. Ataques cancelam por stun e elegibilidade. Teto contínuo y=1450 deixa quase toda a fase em corredor horizontal. Não compensar com mais salas ou HP.

## Referências
DOOM 2016: movimento, individualidade de inimigos, armas distintas, fantasia de poder e decisões rápidas (combat chess): https://www.gamedeveloper.com/design/-make-me-think-make-me-move-new-i-doom-i-s-deceptively-simple-design
GDC Push Forward: https://www.gdcvault.com/play/1024940/Embracing-Push-Forward-
IA: https://www.gamedeveloper.com/design/cyber-demons-the-ai-of-doom-2016-
Rational Design de Rayman Origins: decompor desafio em competências e calibrar aprendizado/exigência: https://www.gamedeveloper.com/design/rational-design-the-core-of-i-rayman-origins-i-
Aprendizado progressivo: https://www.gamedeveloper.com/design/gated-learning-in-rayman-origins-
Narrativa espacial/ambiental: https://www.tandfonline.com/doi/full/10.1080/14626268.2024.2389886
Adaptar os princípios, não copiar economia de munição, sistema de progressão ou restrições de armas.

## Inventário real
| Poder | Implementado | Função estratégica |
|---|---|---|
| Levitação (V) | 360°, 450 u/s, aceleração/frenagem; laser limita voo sem dash a 75% | posição, ângulo, precisão, estabilidade, observação e carga |
| Dash (D) | instantâneo 4500 u/s, ajuste até 18000; convencional/sequencial; 65–405 por contato, lock .22s, Super Dash 405 | impacto, ruptura, reposicionamento, velocidade e aríete |
| Laser (L) | 450 DPS, 1100 u, rajada 3×36, trava touch, calor, interceptação | corte, precisão, exposição, alteração da estrutura |
| Raio (R) | 180 DPS, 700 u, até 4 alvos, salto <235, queda .72, stun .12s, blindado instantâneo | cadeia, interrupção, propagação, controle de grupos |
| Superforça (F) | alcance 125, pega/retém/larga/lança; 18000 nominal/cap 22000, balístico até 650, SMASH até 1100 | massa, trajetória, transformar cenário/inimigos em recursos |
Super Dash é extensão do dash. Limites: laser bloqueado por geometria, calor em grande parte visual; raio não conduz por qualquer módulo; colisão geral entre dois módulos em voo não implementada; dash 10x mais rápido que levitação, que deve ser vantajosa por controle e não distância. Não presumir propriedades ainda inexistentes.

## Matriz das dez duplas
E = existente parcialmente, P = proposta ambiental nova. Ativar duas habilidades juntas não prova sinergia.
| Dupla | Relação causal e aplicação |
|---|---|
| V+D | alinhar, cruzar abertura móvel, frear em área segura E/P |
| V+L | seguir alvo móvel e cortar fecho em ângulo preciso E/P |
| V+R | ajustar cone e alcance para cadeia indireta E/P |
| V+F | controlar carga por vão, anteparo móvel E/P |
| D+L | corte cria janela de travessia/impacto E/P |
| D+R | interrupção cria flanco para impacto E/P; .12s atual insuficiente para janela humana |
| D+F | massa e trajetória permitem SMASH contra estrutura E/P |
| L+R | cortar isolante, energizar circuito P |
| L+F | abrir guarda E; cortar sustentação para capturar carga P |
| R+F | stun e captura E; reposicionar condutor para arco P |

## Dez trios: catálogo para protótipos
V+D+L: alinhar ao rotor, abrir fecho, atravessar e romper acoplamento. V+D+R: acompanhar campo móvel, interromper emissor, cruzar zona exposta. V+D+F: guiar massa, alinhar impacto de aríete. V+L+R: manter linha de tiro e exposição, ativar circuito antes de proteção retornar. V+L+F: cortar peça suspensa e capturar na queda, estabilizar. V+R+F: montar cadeia indireta e manter posição de alimentação. D+L+R: derreter isolante, curto-circuitar proteção, romper núcleo. D+L+F: cortar suporte, capturar, demolir com carga. D+R+F: interromper escolta, capturar alvo e romper formação com SMASH. L+R+F: expor circuito, posicionar condutor, energizar. Não implementar dez sistemas diferentes: compartilhar componentes. Todas propostas dependem de regras físicas verificadas. Combos de quatro/cinco poderes surgem por composição de dois estados, nunca uma sequência de botões arbitrária. Ex.: V/L/R para desligar campo de turbina, F/D para deslocar e romper seu eixo.

## Estrutura de desafio
Objetivo legível, regra observável, problema não trivial, hipótese do jogador, preparação, janela física, execução e resultado transformador. Quatro eixos: compreensão, decisão, precisão/timing e pressão. Ensinar isolado, variar, combinar, inverter, cobrar sob pressão. Janela vem de rotor, mola, circuito, recuperação do inimigo, queda, não de cronômetro artificial. Não ler botões para validar solução. Inicialmente avisos 0,8–1,2 s, janelas 2,5–4 s; avançado 1,2–2 s, hipóteses calibráveis. 900 u em dash a 4500 são 0,20 s, voo a 450 leva 2 s mais aceleração. Planejar distância, direção, mira e mudança de gesto. Não exigir três dedos. Sem mortes instantâneas na introdução; falhas recuperáveis localmente. Se o jogador descobre solução criativa que respeita propriedades, não invalidar gratuitamente.

## Encontros de referência (não implementados)
A. TURBINA — V/L/D. Câmara vertical com rotor e abertura móvel. Flutuar acompanhando vão e localizar fecho térmico. Cortar libera contrapeso por janela curta; dash diagonal atravessa abertura e rompe eixo, frear do outro lado. Se falhar, mecanismo retorna e nova oportunidade. Recompensa: máquina para e revela poço inferior. Avançado: variante com fogo cruzado. Perigo pela geometria em movimento e luz de aviso, não texto. Movimento de rotor exige sweep relativo/colisão contínua; não teletransportar.
B. QUEDA EM CASCATA — L/F/V/D. Poço com carga suspensa, dois suportes visíveis, estrutura reforçada abaixo. Cortar suporte permite queda; capturar na trajetória ou recuperar em plataforma; estabilizar e lançar/SMASH no ângulo certo. Romper suporte abre passagem e derruba elementos ligados pelo grafo. Alternativa: arremesso em cunha vulnerável. Não simular desabamento geral; poucos elementos conectados. Recuperação de carga e rotas sem softlock.
C. CIRCUITO SOB PRESSÃO — V/L/F/R. Fonte e receptor fora de alcance direto/linha de visão; isolante, cadeia descontínua, condutor móvel. Abrir tampa com laser; reposicionar condutor, flutuar no ângulo de ligação e energizar. Campo cai temporariamente, revela passagem ou opção D. Arcos reais mostram conexão; nenhuma ativação pelo simples toque de tecla. Alternativas de posição dentro do alcance físico. Novo componente condutor usa regras existentes de cadeia e LOS; validar origem, limite de saltos e retenção.
D. CAÇADA VERTICAL — V/D/R/L. Arena em três alturas, interceptadores, escudos e lançadores visíveis; inimigo importante se desloca entre níveis. Priorizar escolta ou interceptar projéteis, abrir brecha e escolher eixo de ataque; perseguir verticalmente e não apenas horizontal. Vence pela leitura das formações, não barra maior. Combinação livre com objetivo obrigatório de desmontar proteção.
E. ARÍETE EM CONTRATEMPO — F/V/D. Estrutura de fechamento cíclico protege ponto de impacto. Escolher carga disponível por massa, alinhar voo, acelerar quando a abertura aparece. Um dash vazio não basta por resistência da estrutura; arremesso com massa suficiente e trajetória livre também pode funcionar. Colisão e desgaste reais. Efeito de ruptura transforma arena, não apenas abre portão.
F. COLOSSO COMO SISTEMA — V/L/R/F/D. Integrar módulos já ensinados: corte de proteção expõe circuito; descarga interrompe defesa; carga física explora posição de blindagem; dash conclui abertura. Chefe altera postura e espaço (mísseis, faixa, mudança de ângulo), sem apagar todos ataques no impacto leve. Não obrigar todos os poderes em todo segundo nem inflar HP. Ler forma do módulo, aviso e motivo da falha. Balancear após validar A–E. Propostas não alteram luta atual.

## Espaço e narrativa: não construir corredor disfarçado
Fase 01 com introdução e contextualização de Charlie; galeria de demonstração de poder; subida de descoberta; câmara de máquinas com V/L/D; descida por ruptura; combate 360°; retorno por nível inferior transformado; arena final e consequência. Usar altura real, bifurcações pequenas, rotas de retorno com mudança de estado e marcos legíveis. Não virar labirinto ou exigir retrocesso vazio. Cada lugar tem função no universo (máquina, contenção, manutenção, transporte), inimigos têm propósito local. Os acontecimentos específicos da história de Charlie, motivação, adversário, lugar e tom não estão aprovados neste estudo: não inventar cânone. Planejar momentos narrativos por ação: descoberta inicial, reação do mundo aos poderes, revelação de ameaça, escolha/tensão e consequência. Mostrar por arquitetura, reações, marcas, som e ambiente; não depender de cutscenes ou de HUD. Fase inicial acessível, com desafio opcional expressivo e conclusão combinada. Campanha cresce por interdependência, velocidade, decisão e domínio, incluindo fases dedicadas já acordadas; sem tornar início tedioso. Arte final depois; silhuetas, materiais e estados físicos agora.

## Core loop
Macro: motivação narrativa -> explorar espaço -> descobrir ameaça/objetivo -> aprender relações -> superar encontro -> transformar ambiente -> descobrir consequência/revelação -> avançar. Micro: observar -> planejar rapidamente -> preparar -> executar -> adaptar -> receber resposta física -> escolher próximo movimento. Alternar domínio devastador, risco, descoberta, concentração e descarga de poder; não repetir arena/puzzle fixamente. Recompensa principal: sensação de autoria e competência; não pontos, XP ou prêmio artificial. Checkpoints preservam progresso sem apagar consequências; opcionalmente rotas habilidosas mais eficientes, não barreiras extras. Dar espaço para jogador dominar sistema e dizer que fez aquilo por habilidade.

## Implementação por dependências (não autorizada como execução neste documento)
1. Validar conceito narrativo e layout vertical. Usar a versão aprovada como baseline de regressão.
2. Protótipo A (2–3 minutos humanos como alvo, não medição), com motor mecânico e leitor de estado. Separar colisão/estado/visual. Movimento contínuo, aviso, telegraph e recuperação.
3. Componentes reaproveitáveis: suporte destruível e grafo de dependência; condutor; janela física; obstáculo móvel; sinais por geometria/movimento/áudio. Não reescrever laboratorio.gd, não adicionar botão. Testar paredes móveis com dash em velocidade extrema, pausa, checkpoint, carga, raios e laser.
4. B/C com componentes compartilhados e rotas alternativas; depois D/E. Redesenhar mapa em blocos verticais e retirar salas redundantes. F por último.
5. Validação antes de ampliar: bot por poder isolado, omissão individual, sequência fora de ordem, fora da janela, direção errada, solução correta, alternativas, morte/respawn, perda de carga, diferentes modos/velocidades, 3 presets e mobile. Não modificar testes para mascarar falha. Medir estado alterado por poder, timing, causas de morte, tempo sem progresso e retomada. Teste humano sem explicação externa; perguntar o que ameaça/objetivo parecia ser, se jogador conseguiu executar voluntariamente, se quis repetir, e se sentiu autoria; 5 jogadores iniciais como proposta. Não declarar diversão a partir de CI. Meta anterior 15–20 min só após densidade satisfatória.
6. Após aprovação de mecânica, ritmo e narrativa ambiental: vestir fase com arte, animação, som e efeitos. Expandir demais fases sem repetir template de salas.

## Critérios de rejeição
Tarefa A→B sem decisão, botão certo como único desafio, temporizador sem causa, corredor vazio, inimigo com HP aumentado como dificuldade, punição invisível, solução dependente de texto, ação inevitável fora da tela, uso artificial de poder, toda arena igual, solução humana impossível em touch, cena sem função narrativa. O jogo precisa exigir, comunicar e recompensar domínio; testes verdes são requisito técnico, não aprovação de design.

## Execução 01 — câmara vertical e leitura de dano
Substituída a sala repetida de cinéticos por câmara alta com passagem superior, latch térmico, mola de retorno (1,25s), abertura oscilante e eixo cinético. Geometria real impede atravessar por baixo ou contornar por cima. Laser abre a janela, voo alinha, dash cruza a distância e rompe o eixo. Se perder a janela, retorno pela entrada e nova tentativa; sem reiniciar a fase. Dentes causam 30 de dano por contato sujeito à graça; demais perigos mantêm regras anteriores. Sweep conservador combina posição anterior/atual dos dentes (não solver geral de corpos móveis). Protótipo de máquina, não arte final. A janela é hipótese experimental, inclusive no mobile; não prova obrigatoriedade absoluta da levitação. Dano por projétil, míssil, faixa e hazard registra contato/direção real só após perda de HP; rejeição protegida não imita dano. Sem texto de causa de dano. Os demais encontros e a narrativa completa ainda não foram implementados.
