# DIRETRIZ MESTRE DE DESENVOLVIMENTO — CHARLIE HAD SCHOOL

Status: diretriz principal estabelecida pelo responsável do projeto após a auditoria de gameplay.
Base técnica auditada: `0ec7ae995d5db39f87a7f411163b623d0d0b84f5` (branch test; Godot 4.5 Compatibility).
Escopo: toda decisão futura de gameplay, game feel, core loop, inimigos, level design, campanha e fechamento mecânico. Este documento prevalece sobre descrições e parâmetros históricos conflitantes. Não é uma declaração de que todas as propostas já estejam implementadas ou validadas.

## 1. Identidade inegociável

**BEAT 'EM UP SIDE-SCROLLING**, com combate aéreo, superpoderes e destruição física. Charlie começa muito poderoso; o jogador evolui principalmente pelo domínio das habilidades. A dificuldade cresce pela complexidade dos encontros, não pelo enfraquecimento artificial do protagonista.

Pilares: liberdade de controle; impacto físico; combate fluido; decisões emergentes; variedade de situações; leitura clara; performance mobile.
Objetivo de fechamento: chegar ao ponto em que novas fases possam ser construídas apenas com cenários, composição de encontros e regras já existentes, sem programar novos poderes.

### 1.1 Diretriz inegociável de design — domínio integral das habilidades e antimonotonia

Estabelecida explicitamente pelo responsável em 10/12/2026. Aplica-se a todo o projeto: gameplay, level design, inimigos, arenas, puzzles, obstáculos, chefes, progressão, tutorial, balanceamento e critérios de aceite. Em caso de conflito com orientações históricas de liberdade irrestrita de solução, esta diretriz prevalece: **a liberdade é de execução e criatividade; o domínio de todas as habilidades é obrigatório.**

**Objetivo:** impedir que o jogador escolha uma única habilidade favorita, aprenda apenas ela e consiga atravessar a campanha inteira apoiado nela. O jogador precisa aprender, usar e dominar todas as habilidades existentes, inclusive combiná-las em momentos pontuais como condição real para progredir. A dificuldade nasce do domínio do repertório, não de enfraquecer Charlie.

#### Regras obrigatórias

1. Toda habilidade deve ter uma função própria, uma vantagem decisiva e situações em que seja necessária para resolver o problema. Usar efetivamente significa contribuir para vencer um inimigo, resolver um obstáculo, sobreviver ou avançar; ativar um poder sem efeito não conta.
2. Em fases mistas, distribuir momentos significativos de dash, laser, raio elétrico, superforça e levitação. Não exigir todos em todo inimigo ou toda arena, nem alternar poderes por cronômetro. A composição ao longo da fase deve impedir a estratégia de uma única habilidade.
3. Cada habilidade deve receber pelo menos uma fase inteira de protagonismo exclusivo no repertório de resolução dos desafios principais da campanha. Para quem gosta daquele poder, é uma recompensa e demonstração de domínio; para quem o evita, é uma prova obrigatória de aprendizado. Desenhar a fase para que aquele poder seja a solução necessária de seus desafios centrais, mantendo a locomoção básica e os controles disponíveis. Não confundir protagonismo exclusivo com desativar artificialmente botões ou impossibilitar ações auxiliares. A quantidade, ordem, duração e ambientação das fases serão definidas no planejamento de campanha, sem fixá-las neste adendo.
4. Exigir combinações em pontos deliberadamente projetados: um poder prepara, abre uma oportunidade, neutraliza uma defesa ou transforma o ambiente; outro aproveita essa condição e permite concluir o desafio. Pode haver sequência ou simultaneidade quando ergonomicamente viável em PC e mobile. A combinação deve ser necessária naquele ponto, mas não impor uma lista de combos fixos ao restante do combate.
5. Inimigos são **fiéis da balança**. Cada arquétipo deve ter função explícita na ecologia do combate: qual hábito dominante freia, qual habilidade incentiva ou exige, como comunica essa propriedade e quais aliados complementam seu papel. Resistências, imunidades pontuais, reflexão, posicionamento, alcance, pressão e proteção mútua podem contrabalançar poderes. Não tornar todo inimigo imune a tudo menos uma habilidade; misturar especialistas com alvos que recompensam liberdade e destruição.
6. Level design também deve atuar como fiel da balança: geometria, distâncias, passagens, estruturas e objetivos exploram propriedades reais dos poderes, não apenas distribuição de HP. Obstáculos obrigatórios não podem ser contornados pela habilidade favorita ou por uma rota acidental.
7. Ensinar cada regra isoladamente, dar oportunidade segura de experimentar, desenvolver com variações e cobrar a aplicação sob pressão. A fase especializada desafia quem ainda não domina a habilidade, mas oferece feedback claro e chances de aprender. Punição de design não significa frustração arbitrária, perda de controle ou bloqueio sem explicação.
8. Preservar a fantasia de poder: nenhum nerf global, mana, estamina, cooldown artificial ou desativação de comandos para forçar alternância. O mundo e os adversários são responsáveis pela necessidade de adaptação. Não criar novos poderes para cumprir esta diretriz.

#### Matriz obrigatória de planejamento e auditoria

Para cada fase, registrar quais desafios exigem cada habilidade, qual poder é protagonista (ou se é fase mista), quais combinações são necessárias, quais inimigos/obstáculos freiam o abuso de cada poder e como o jogador aprende a solução. Para cada inimigo, registrar o poder que freia, o que favorece/exige, suas alternativas quando cabíveis, sinal visual/sonoro e papel no encontro. Para cada chefe, registrar as mudanças de estratégia e combinações exigidas, com regras ensinadas antes.

Validar por tentativa contrafactual: tentar concluir as fases mistas e a campanha usando somente uma habilidade de combate, mais a locomoção indispensável. Nenhuma estratégia monocromática deve vencer toda a campanha. Tentar também ignorar individualmente cada habilidade; deve existir um desafio obrigatório que impeça a progressão sem ela. Nas fases especializadas, verificar que o poder protagonista é realmente necessário e suficiente para os desafios centrais com locomoção básica. Nos pontos de combinação obrigatória, verificar que uma habilidade isolada não basta e que a combinação ensinada resolve o problema. Testar com controles reais e observar aprendizado, clareza, satisfação, acessibilidade e possíveis softlocks. Frequência de uso pode ser medida para diagnóstico, mas não é quota artificial nem prova de domínio.

Exemplos ilustrativos a desenvolver, não autorização de implementação: magnético freia dash e exige laser; blindado especializado exige curto-circuito; estruturas resistentes podem exigir aríete/arremesso; corredores e janelas de reação podem exigir supervelocidade; travessias de precisão exigem levitação. Uma combinação pode interromper uma ameaça pelo raio e abrir uma oportunidade física de dash, ou remover uma defesa pelo laser e aproveitar a abertura pela superforça. As regras específicas serão projetadas e testadas; não declarar exemplos como sistemas existentes.

## 2. Referências de design e lições

Estas são referências de estudo, não metas de copiar arte, personagens ou sistemas inteiros:
- Marvel Cosmic Invasion: utilizar toda a altura da arena e acomodar combate aéreo.
- Streets of Rage 4: impacto, leitura de inimigos, controle de multidões e composição deliberada dos encontros.
- TMNT: Shredder's Revenge: ritmo arcade e aprendizado através dos encontros.
- The Dishwasher: Vampire Smile: ação aérea 2D veloz e variedade para evitar repetição.
- Shank 2: agarrões, arremessos e destruição com apresentação cinematográfica.
- DOOM Eternal: especialização de ameaças, troca de armas e risco de restringir demais a solução.
- Metroid Prime: identificação visual consistente de portas e interações específicas.
- Super Mario 3D World: introduzir, desenvolver, variar e concluir uma mecânica.

Estudos anteriores com referências e links: [LASER-LEVEL-DESIGN.md](LASER-LEVEL-DESIGN.md), [GAMEFEEL.md](../GAMEFEEL.md). Aplicar princípios ao contexto de Charlie, sem importar mecânicas que contradigam a identidade.

## 3. Estado da base (auditoria, não metas futuras)

- Levitação 360°, velocidade 450 u/s; dash meteórico até 1800 u/s, aceleração 7200 u/s², frenagem 5200 u/s².
- Dash contínuo preservado; dash sequencial experimental ON/OFF, OFF por padrão, limiar direcional 15°, sem pausa global ou cooldown. Novo comando inicia no tick físico seguinte; durante voo livre permanece a inércia. Detalhes em [DASH-SEQUENCIAL.md](DASH-SEQUENCIAL.md).
- Laser: 450 DPS, 75% da velocidade normal de levitação, alcance 1100 u, tolerância radial +9 u, velocidade angular da mira tátil 8 rad/s; projétil mais próximo interrompe alcance por 50 ms. Portas térmicas, robô magnético e corredor de mísseis já prototipados.
- Raio: 180 DPS no primeiro alvo, até quatro alvos em cadeia, multiplicador 0,72 por salto, cerca de 470 DPS agregados em condição ideal. Atordoamento renovado enquanto ativo. Alcance inicial 700 u; salto 235 u.
- Agarrar e arremessar robôs/objetos; impulso, massa, colisão e dano. Carcaças e muitos fragmentos apenas cosméticos.
- Vida 100, energia experimental causa dano, checkpoints por onda/trecho. Projéteis normais não ferem durante deslocamento meteórico efetivo; mísseis e corrosão são exceções. Sem mana, estamina ou cooldown de jogador.
- Fase 01 greybox: introdução, duas arenas com três ondas cada, descida, relés/porta térmica/mísseis, Colosso e saída.
- Inimigos atuais compartilham boa parte da IA; boss atual é um Colosso com 2350 HP, escoltas e disparos em leque. Arte, áudio e campanha final ainda provisórios.
- CI da base: [execução 48456377337](https://github.com/irenopaulino/CHARLIE-HAD-SCHOOL/actions/runs/48456377337), 109 verificações OK; integração percorreu a fase com 73 derrotados, 0 mortes, 50,9 segundos simulados. Isso não mede duração humana, dificuldade, qualidade audiovisual ou FPS real. Não confundir com aprovação final do gameplay.

## 4. Lapidação dos poderes — escopo finito

### 4.1 Dash (prioridade máxima)
- Controle manual; trajetória em V/Z, sequência intencional de impactos, sem soltar o dedo a cada alvo.
- Reset de inércia exclusivamente no contato válido com inimigo normal no modo sequencial; novo comando direcional ou neutral/repress relança imediatamente na potência solicitada. Sem alvo automático, pausa obrigatória, cooldown ou sequenciamento automático. Preservar curva natural em voo livre e efeitos locais no alvo.
- Paredes e caixas destrutíveis conservam a regra de momentum físico; barreiras fixas bloqueiam sem travar novo comando. Escudo magnético conserva reflexão. Analógico esquerdo permanece independente.
- Manter botão ON/OFF e modo original até aprovação explícita; não remover ou alterar os modos unilateralmente.
- Lapidar pose, rastro, câmera, tolerância angular, massa, som de impactos e colisões. Corrigir aprisionamento entre robô e parede e contatos duplicados. Avaliar em teste comparativo se o primeiro dash também deve iniciar instantaneamente ou se isso fica reservado ao relançamento após impacto.
- Fechamento: sequência de dez alvos sob controle humano, sem interrupções artificiais, com precisão e satisfação; também validar 180°, frenagem, paredes e retorno ao modo original.

### 4.2 Laser
Função: precisão, destruição contínua, alcance, interceptação e interação térmica. Preservar potência atual até avaliação humana; não escalar dano sem evidência. Distinguir feedback de metal, energia e superfícies, calor, faíscas, deformação e derretimento. Consolidar porta térmica, magnético e mísseis; implementar reação em cadeia de mísseis como evolução da regra existente (atualmente explosão essencialmente visual). Evitar sobrecarga de projéteis, preservar esquiva habilidosa e clareza. Míssil só é interceptável pelo laser entre os poderes; colisão e expiração obedecem regras físicas. Não enfraquecer o dash para promover laser.

### 4.3 Raio elétrico
Função: controle coletivo, desorganizar ataques, preparar sequências de dash. Preservar força contra inimigos comuns e curto-circuito do blindado especializado. Investigar atordoamento indefinido do chefe; propor resistência específica à renovação de stun para chefes, mantendo dano elétrico e feedback, sem nerf geral. Agrupamentos e composição dão valor ao raio.

### 4.4 Superforça
Função: transformar inimigos e objetos em armas físicas. Prioridade logo após controle. Melhorar seleção por distância, intenção e linha de visão (evitar agarrar através de paredes); manter comandos atuais. Lapidar arremessos, colisões contínuas, transferência de impulso, massa, impacto no cenário e destruição em cadeia. Diferenciar robô pesado de caixa leve. Alguns destroços maiores podem ser agarráveis; maioria continua cosmética, com limites de desempenho. Não criar sistema complexo de mira nem novo botão.

### 4.5 Levitação
Domínio espacial: voo livre 360°, frenagem previsível, precisão em corredores e escolha de posição para ataque. Preservar a mobilidade atual, ajustar apenas por playtest. Hazards legíveis e passagem segura verificável. Sentinelas na entrada podem incentivar laser antes do voo preciso, sem transformar todo trecho de travessia em combate.

## 5. Combos emergentes

Não criar listas de comandos fixos. A profundidade nasce das interações dos poderes existentes. Testar e oferecer situações para:
- dash → dash → dash (cadeia manual);
- raio → dash (controle e finalização);
- laser → dash (retirar defesa magnética e avançar);
- agarrar → arremessar → dash (destruição coletiva e sobreviventes);
- levitação → laser (precisão em movimento);
- dash → agarrar → arremessar (aproveitar alvo próximo);
- laser → explosão ambiental (destruição indireta);
- raio + laser (controle coletivo e dano concentrado, quando ergonomicamente viável).

O jogador inventa seus combos na maior parte dos encontros. Conforme §1.1, projetar pontos obrigatórios em que a resolução exige combinação real de habilidades, além das interações específicas de poder (portas térmicas, magnéticos e futuras regras aprovadas). Exigir a interação funcional, não uma coreografia de botões arbitrária.

## 6. Bestiário e inteligência

Escopo alvo de seis famílias, aproveitando o que existe, sem expansão indiscriminada. Variantes existentes devem ser preservadas até aprovação de consolidação:
1. Drone comum: frágil, abundante, alimenta combos.
2. Robô terrestre: ocupa chão, pressão à distância, arremessável.
3. Interceptador: ágil, disputa espaço aéreo, exige direção precisa.
4. Família pesada/blindada: massa e resistência física, variante especializada vulnerável ao curto-circuito elétrico; não tornar todos os pesados especializados sem teste.
5. Magnético: defesa ciano legível, repele dash, laser exclusivo; presença esparsa.
6. Lançador de mísseis: ameaça persistente e interceptável, evoluir protótipo fixo para arquétipo reutilizável.

Diversificar comportamento, posição, silhueta, preparação, ataque, recuperação e reações. IA não deve simplesmente perseguir e atirar com HP diferente. Planejar arenas com funções complementares, não apenas número de robôs. Exemplo conceitual: 6 drones, 2 pesados, 1 magnético e 1 lançador. Calibrar quantidade em playtest, não fixar esse exemplo como composição obrigatória.

Preservar telegraph, limite de ataques simultâneos e proibição de iniciar/disparar fora da câmera. Ameaça compreensível; erro deve ser atribuível a uma decisão do jogador. Usar inimigos especialistas como fiéis da balança, conforme §1.1. Alternar especialistas que exigem ou favorecem poderes diferentes com alvos livres; evitar que a campanha inteira seja dominada por uma única exigência ou por uma única estratégia. Em fase especializada, a exigência do poder protagonista é deliberada.

## 7. Game feel definitivo

Sensação de força não depende de congelamento global. Manter feedback responsivo, proporcional e coerente.
| Evento | Apresentação alvo |
|---|---|
| Início de dash | Propulsão curta e clara |
| Alta velocidade | Rastro, pose e deslocamento |
| Impacto leve | Som seco, destruição rápida |
| Impacto pesado | Recuo, deformação, fragmentos maiores |
| Sequência | Impactos distintos, cadência audiovisual |
| Laser | Metal aquecido, faíscas, derretimento |
| Raio | Estalos, descarga, falha mecânica |
| Arremesso | Peso, rotação, colisão |
| Estruturas | Destroços e som por material |
| Dano recebido | Origem e aviso inequívocos |

Câmera: manter antecipação, suavização e recoil existentes; calibrar visibilidade do próximo alvo, enquadramento e tremor sem prejudicar mira.
Áudio: substituir provisórios por mix coerente e diferenciado por material, ataque e massa; variações, prioridade de vozes e controle de sobreposição para cadeias rápidas. Validar reprodução real no navegador/celular e PC. Não confundir headless com teste de som.
Destruição: interação física consistente, persistência entre ondas, rollback correto no checkpoint; poucos destroços grandes interativos, fragmentos cosméticos limitados. Não reconstruir todo motor físico sem necessidade demonstrada.

## 8. Core loop

Micro: OBSERVAR → ESCOLHER → ATACAR → DESTRUIR → TRANSFORMAR → REAVALIAR. Alterações no ambiente criam novas decisões.
Macro: avançar/explorar → arena finita → eliminar resistência → passagem liberada → obstáculo/puzzle → confronto mais complexo → chefe → conclusão.
Alternar ritmo: tensão, pico, respiro, desafio ambiental, clímax. Não preencher tempo com corredores vazios, HP inflado ou ondas repetitivas. Desafios ensinam por disposição, comportamento e feedback antes de combinar sistemas. Cada fase tem identidade, mas todas reutilizam o mesmo vocabulário mecânico. Aplicar §1.1: momentos de uso necessário de todas as habilidades nas fases mistas, fases inteiras especializadas e combinações obrigatórias pontuais; alternar desafio de domínio e recompensa sem transformar o jogo em uma sequência de comandos prescritos.

## 9. Campanha e fechamento narrativo

Plano mestre histórico inicial de cinco fases, nomes funcionais e cenários conceituais; ainda requer desenho, produção, ritmo e aprovação narrativa. Revisar esta distribuição para atender à diretriz §1.1 de fases especializadas em cada habilidade, fases mistas e combinações necessárias. O número cinco não é limite de campanha nem substitui a obrigação de protagonismo por habilidade. Não interpretar como arte final, duração obrigatória ou fases já entregues.
1. A superioridade: grandes espaços, alvos frágeis, dash e fantasia de poder.
2. A resistência: bunker, portas térmicas, blindados, magnéticos, precisão.
3. A interceptação: corredores de mísseis, combate à distância e laser.
4. O massacre mecânico: fábrica, multidões, superforça, raio, destruição e combos.
5. O confronto definitivo: combinação das regras, chefe final e resolução narrativa.

Usar a Fase 01 atual como laboratório vertical de mecânicas, não recomeçar o projeto.
Chefe final: exigir domínio combinado de todo o repertório ao longo do confronto, com momentos em que cada habilidade contribui necessariamente. Testar defesa magnética (laser), pressão com mísseis e auxiliares, e colapso da defesa para finalização livre após cumprir os desafios de domínio. Sem longas janelas de invulnerabilidade passiva nem teste puramente de HP. Ensinar regras antes, exigir aprendizado, culminar em vitória satisfatória e final narrativo. Colosso atual permanece provisório até validação. A história específica e a apresentação final precisam de aprovação.

## 10. Limites de escopo

Não introduzir novos poderes, novos botões de combate, estamina/mana, cooldown artificial, árvore de habilidades, progressão por atributos, mira automática do dash, hit-stop global obrigatório, mundo aberto, crafting/inventário ou ondas infinitas na campanha. O laboratório pode manter ondas de teste. Exceções somente com autorização explícita do responsável e justificativa. A meta é amadurecer o jogo, não descaracterizá-lo.

## 11. Roadmap obrigatório de fechamento

Executar em pacotes pequenos, testáveis, preservando o que já foi aprovado. Não interpretar este documento como autorização para implementar toda a campanha de uma vez.

| Pacote | Escopo | Condição de saída |
|---|---|---|
| P1 Controle definitivo | Dash, colisão, frenagem, sensibilidade, mobile | Precisão e fluidez aprovadas, regressões verdes |
| P2 Interações dos poderes | Superforça, arremessos, combos emergentes, reação de mísseis, raio | Combinações úteis e consistentes |
| P3 Inimigos definitivos | Seis famílias, funções, IA, composição de encontros e matriz de contrapesos §1.1 | Ameaças legíveis, papéis de contrapeso e diversidade comprovada |
| P4 Game feel definitivo | Câmera, pose, efeitos, áudio, destruição | Impacto e leitura aprovados no aparelho |
| P5 Core loop e chefes | Ritmo, fases especializadas e mistas, obstáculos, combinações necessárias, encontros, chefe final | Vertical slice e regras reutilizáveis; campanha planejada conforme §1.1 |
| P6 Validação e congelamento | Testes, desempenho, playtest, aceite | Aprovação explícita para feature freeze |

P1–P6 ainda não considerados integralmente concluídos. Relatório principal define a direção; números de calibração e detalhes de implementação são hipóteses a testar, não resultados comprovados.

## 12. Critérios de aceite e feature freeze

- Comandos de combate respondem no próximo tick físico quando elegíveis; verificar latência de input real separadamente.
- Alvo de 60 FPS em aparelhos de referência a definir, inclusive Web/mobile; medir estabilidade e frame time.
- Nenhum travamento físico, softlock ou erro de script nos cenários testados. Regressão de colisão robô/parede, checkpoint, morte, conclusão, reinício e ON/OFF.
- Dash: dez impactos intencionais sem falha mecânica ou pausa artificial; teste sintético não substitui jogador.
- Todos os poderes têm vantagens perceptíveis e uso efetivamente obrigatório ao longo da campanha; cada um possui sua fase especializada, e fases mistas exigem variedade. Combinações pontuais são necessárias. Nenhuma habilidade isolada resolve a campanha. Validar contrafactuais e matriz de design de §1.1; não impor quotas de frequência nem enfraquecer artificialmente o jogador.
- Inimigos e sinais de ataque reconhecíveis, origem do dano compreensível.
- Chefe exige aprendizado, não somente HP; trajetória completa sem bloquear progresso.
- Game feel aprovado no PC e no celular real; áudio, câmera, controles e desempenho avaliados.
- Buscar pelo menos cinco jogadores novos, sem explicação externa, observando aprendizado, uso espontâneo dos poderes, mortes, tempo por encontro, dificuldade, satisfação e problemas de controle. Cinco é uma meta inicial qualitativa, não amostra estatística representativa.

Após atender aos critérios e obter aceite explícito do responsável, congelar o vocabulário mecânico. Após feature freeze: somente correção de bugs, balanceamento, produção de fases e acabamento audiovisual, salvo autorização explícita. Fechamento não significa garantir que nunca existirá bug ou necessidade de ajuste.

## 13. Governança e registro

- Repositório irenopaulino/CHARLIE-HAD-SCHOOL. Apenas branches main e test. Trabalho de evolução na test; main protegida por processo de aprovação do responsável. Não criar novas branches.
- Partir do HEAD atual, consultar este documento e AGENTS.md, evitar regressões e mudanças fora do pacote autorizado.
- Rodar CI Godot 4.5: smoke, phase_smoke, phase_integration, display_smoke, combat_smoke. Não enfraquecer asserts para mascarar defeitos; novos comportamentos exigem testes específicos. Registrar resultado real e limitações.
- Entregar repositório, branch e hash completo juntos, informar decisões de calibração, falhas e validação humana pendente. Não anunciar teste aprovado sem evidência.
- Manter este documento como fonte da verdade de design. Alteração de pilares, escopo ou ordem de prioridades exige decisão explícita do responsável. Atualizar documentos históricos apenas para esclarecer status, não apagar registros.
