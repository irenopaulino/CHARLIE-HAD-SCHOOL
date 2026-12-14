# PROTOCOLO DE MUDANÇA DE PARADIGMA — CHARLIE HAD SCHOOL

**Marco: transição de protótipo mecânico para produto de entretenimento.**
Base auditada: branch test, 10059baae150040246f57651886454a9368bf13b. Protocolo de produção baseado na nova orientação do diretor. Complementa a DIRETRIZ-MESTRE.md; não altera seus limites técnicos nem declara feature freeze. Não é autorização para publicar em main.

## 1. Princípio soberano
O jogo é o produto. A mecânica trabalha para o jogo, nunca o contrário.
Identidade: beat 'em up side-scrolling de ação, combate aéreo, superpoderes, destruição, exploração e puzzles de raciocínio. Não é casual de tarefas, laboratório de poderes ou sequência de fechaduras.
Toda decisão começa pela experiência que queremos proporcionar, não pelo poder que queremos obrigar o jogador a apertar. Preservar o domínio integral das habilidades previsto na diretriz mestre, por meio de situações, propriedades físicas e adversários, não de listas de comandos.

## 2. Diagnóstico e interrupção do ciclo anterior
Na base auditada, 26 salas incluem dez de máquinas e oito de combate. O diretor relata monotonia em aproximadamente dois minutos. A evolução técnica não substituiu a experiência repetitiva de pegar, transportar, soltar e usar o poder indicado para abrir a próxima passagem.
Suspender a expansão de demonstrações mecânicas, tarefas de entrega, encaixes repetidos, corredores de preenchimento, arenas copiadas e HUD que entrega soluções fora do tutorial. Preservar o código útil como acervo, sem obrigá-lo a permanecer na rota principal. Não apagar sistemas aprovados por conveniência.

## 3. Preservar e amplificar
Conservar controle manual, dash e seus modos, laser, raio elétrico, superforça, voo, física, colisões, destruição, controles mobile/desktop e interações aprovadas. Sem novos poderes, botões, mana, estamina, cooldown artificial ou nerf global. Não reescrever a engine para criar conteúdo.
Amplificar situações em que velocidade, força, destruição, improvisação e domínio sejam prazerosos por si. Inimigos comuns oferecem liberdade; especialistas e combinações pontuais cobram domínio real. Não transformar toda ameaça em fechadura de cor.

## 4. Método obrigatório: experiência primeiro
Antes de implementar um encontro, descrever: acontecimento; objetivo do jogador; comportamento e intenção dos inimigos; geografia; mudança de estado do mundo; decisões relevantes; recompensa; transição seguinte. Só então escolher mecânicas existentes que tornem a experiência possível.
Um acontecimento pode atravessar várias áreas; uma área pode conter acontecimentos simultâneos. A fase deve ter continuidade espacial, causal e narrativa, sem depender de um corredor de testes. Alternar combate, superioridade, tensão, fuga, exploração, descoberta, respiro intelectual e clímax. Repetir propriedades físicas, nunca a mesma tarefa sem variação significativa.
Pergunta eliminatória: se a situação existe apenas para justificar o uso de um poder, redesenhar ou remover da rota obrigatória.

## 5. Variedade como requisito de produção
Criar um catálogo de pelo menos 40 situações candidatas genuinamente distintas; não confundir catálogo com 40 salas ou prometer que todas cabem na fase 1. Diferenciar objetivo, ameaça, geometria, dinâmica temporal, escolha e consequência. Selecionar e integrar as melhores em uma sequência coerente.
Famílias iniciais: perseguição e interceptação; emboscada vertical; enxames; duelo aéreo; defesa de posição; inimigos em retirada; fábrica de reforços; artilharia com cobertura móvel; reação em cadeia; colapso de estrutura; descida supersônica; fuga de ambiente instável; encontro com máquina gigante; rota alternativa destrutível; exploração de ruínas; puzzle de lógica; equilíbrio físico; clímax com chefe.
Não contar troca de skin, HP, quantidade de inimigos, cor ou ordem de botões como situação nova. Sem aumentar duração por preenchimento.

## 6. Puzzles: respiro intelectual, não trabalho braçal
Inserir poucos puzzles significativos entre picos de ação. Categorias: lógica/dedução, matemática intuitiva (proporção, massa, torque), física (impulso, sustentação, centro de massa), espacial (rotas, dependências, geometria) e filosófica/narrativa (evidências, decisões e consequências; sem resposta moral arbitrária).
Cada puzzle precisa de um problema compreensível, pistas ambientais suficientes, regras consistentes, inferência não trivial, solução verificável, feedback causal e recuperação de erros. O jogador deve descobrir o que fazer, não receber uma ordem de transporte. A execução após descobrir a solução deve ser breve ou divertida. Não exigir conhecimento externo não ensinado, contas tediosas, tentativa cega ou espera. Oferecer dicas graduais quando necessário.
Teste eliminatório: retirar a dificuldade motora. Se ainda houver algo interessante para pensar, pode ser puzzle; se restar apenas pegar e soltar, classificar como tarefa e condensar, tornar opcional ou eliminar. Dilemas narrativos não precisam de solução única; exigem consequências compreensíveis.

## 7. Combate, mundo e exploração
Inimigos têm finalidade além de atacar: defender, perseguir, interceptar, recuar, proteger aliados ou operar instalações. Variar condições de vitória: vencer resistência, sobreviver, interromper ameaça, escapar, alcançar objetivo ou transformar ambiente. Arenas finitas continuam válidas quando justificadas; não fazer de toda porta uma recompensa por exterminar inimigos.
O cenário tem função antes da chegada de Charlie; destruição modifica rotas, cobertura, ameaças e oportunidades. Consequências são físicas e persistentes dentro das regras de checkpoint, não apenas partículas. Exploração recompensa curiosidade com caminhos, vistas, descobertas, segredos ou contexto; não introduzir economia obrigatória. Chefe testa leitura, adaptação e combinação de poderes, com sinais inequívocos e oportunidades aprendidas anteriormente.

## 8. Plano de transição da fase 1
A — inventariar todos os trechos atuais: manter/ampliar, transformar, tornar opcional, retirar da rota. Identificar tarefas redundantes e trechos de alto prazer.
B — construir storyboard espacial da aventura inteira com acontecimentos e transições causais. Não começar pela lista de poderes. Elaborar a matriz de domínio por fase da diretriz mestre somente após definir a experiência.
C — primeira entrega jogável: reconstruir a abertura de dois minutos como prioridade, com meta inicial de 6–8 acontecimentos diferentes integrados ao contexto (não cronômetro nem quota de salas), incluindo ação, destruição, descoberta e pelo menos uma mudança ambiental. O jogador deve perceber transformação imediatamente.
D — expandir os demais setores em blocos jogáveis, eliminar repetição obrigatória, inserir puzzles reais e exploração. Revisar o Colosso e conectar o clímax às consequências anteriores.
E — integrar, medir desempenho, testar a fase completa, corrigir falhas e publicar candidata. Comparar com a base anterior. Só avançar à fase 2 após aceite explícito do diretor.
A sequência é proposta de produção, não conteúdo implementado nem autorização para refazer poderes.

## 9. Gates de qualidade (reprovação obrigatória)
- Identidade: o trecho parece ação/aventura side-scrolling, não tutorial casual?
- Novidade: oferece decisão ou experiência diferente das anteriores? Não basta quantidade de objetos.
- Agência: há alternativas onde a natureza do desafio permite, e consequências reais?
- Domínio: todos os poderes necessários ao longo da fase mista, com contrapesos legíveis e combinações pontuais; teste contrafactual de uma habilidade só e omissão de cada uma. Sem comandos prescritos repetitivos.
- Puzzle: exige inferência, com pistas justas? Se não, não chamar de puzzle.
- Ritmo: os primeiros dois minutos superam a monotonia relatada? Depois, há contraste e vontade de ver o próximo acontecimento?
- Técnica: regressões, colisão, checkpoints, recuperação, controles, desempenho Web/mobile e testes específicos aprovados.
- Produto: playtest humano real, sem orientação externa, com reação observada. CI verde não prova diversão. Se não houver playtest, status permanece candidato; não declarar aprovado.

## 10. Governança e entrega
Trabalhar exclusivamente na branch test, a partir do HEAD; não criar branches ou alterar main. Manter a DIRETRIZ-MESTRE.md intacta até aprovação explícita de alterações. Entregar por blocos integrados e jogáveis, não somente planos ou relatórios. Cada entrega informa acontecimentos novos perceptíveis, evidências de teste, regressões, limitações, repo, branch, hash e link publicado pelo GAME-SERVER quando validado. A publicação técnica não substitui aceite de experiência. Registrar feedback humano e iterar sobre o produto, não sobre métricas de volume de código.
Indicadores qualitativos: momento da primeira diversão, primeiro tédio, vontade de continuar, variedade percebida, descobertas espontâneas, clareza das ameaças e qualidade do raciocínio. Duração, número de commits e testes são diagnósticos, não objetivos.
**Regra final: não aprovar conteúdo apenas porque funciona. Aprovar quando funciona, respeita a identidade e é interessante de jogar.**
