# DIRETRIZ MESTRE — CHARLIE KILLING ROBOTS

## 1. Princípio soberano
**O JOGO É O PRODUTO. A MECÂNICA TRABALHA PARA O JOGO, NUNCA O CONTRÁRIO.**

Esta é a diretriz soberana de produção, juntamente com AGENTS.md e o protocolo vigente. Revoga todas as ordens anteriores que tratavam o projeto como laboratório, protótipo de poderes, sequência de provas de domínio ou programa de fechamento mecânico. Documentos históricos não têm autoridade operacional.

## 2. Identidade
**Direção explícita do diretor (15/12): beat 'em up side-scrolling com puzzles ambientais.** A descoberta da origem de Charlie e da origem dos próprios robôs é o fio narrativo, não uma mecânica de detetive. O jogador não precisa rastrear alvos, perseguir pistas ou ler arquivos para progredir. A progressão é espacial: combate, travessia, puzzles e chefe. Os robôs perseguem Charlie, não o contrário. Roteiros históricos de investigação mecânica ficam sem autoridade sobre a cena ativa.

Beat 'em up side-scrolling de ação, combate aéreo, superpoderes, destruição física, aventura, exploração, puzzles de raciocínio e acontecimentos cinematográficos. Charlie já é poderoso. O jogador deve sentir liberdade, impacto, surpresa, perigo, curiosidade e vontade de continuar.

Não é casual de transporte e encaixe, nem tutorial permanente. A campanha não é organizada por habilidades, quotas de uso, contrafactuais de omissão obrigatória, fases exclusivas de poderes ou matrizes de demonstração. Nenhuma situação existe apenas para justificar um comando. Especialistas e combinações são aceitáveis quando surgem de conflitos, propriedades físicas e objetivos que fazem sentido no mundo, não para cumprir uma lista.

## Premissa narrativa oficial — decisão do diretor (15/12/2026)

Charlie é um menino com superpoderes que descobre não ser humano ao mesmo tempo em que passa a ser perseguido por um exército de robôs. Enquanto enfrenta e destrói essas máquinas, descobre pistas tanto sobre sua verdadeira origem quanto sobre a origem dos próprios robôs. No final, Charlie descobre que sua origem não define quem ele é: o que importa é onde ele deseja estar.

Tema central: pertencimento e liberdade de escolha. A descoberta das duas origens é a motivação da história; o combate contra o exército de robôs é a ação central do jogo. Revelações devem integrar os acontecimentos e a apresentação cinematográfica, sem transformar a campanha em rastreamento, coleta de pistas ou tarefas de investigação obrigatórias. As pistas podem ser reveladas durante e entre combates, por acontecimentos, elementos do cenário e momentos cinematográficos, sem substituir as condições de vitória de cada sala. A relação entre as duas origens permanece em aberto. A identidade de sua espécie, a origem e a motivação exata dos robôs e os acontecimentos específicos de cada fase ainda não foram definidos pelo diretor. Não fixá-los sem aprovação.

## Estrutura oficial da campanha — decisão do diretor (15/12/2026)

| Fase | Cenário |
| --- | --- |
| 01 | Cidade |
| 02 | Floresta |
| 03 | Dentro da água |
| 04 | Bunker subaquático inimigo |
| 05 | Planeta de origem |

Esta ordem substitui a divisão anterior de ambientes da Fase 01. São cinco fases distintas, não cinco setores da primeira fase. A Fase 01 deve permanecer na cidade durante toda a sua progressão; o level design, cenários, obstáculos e encontros devem ser urbanos. Não antecipar floresta, travessia subaquática, bunker subaquático inimigo ou planeta de origem na Fase 01. Preservar a identidade beat 'em up side-scrolling com puzzles ambientais em todas as fases. Não introduzir investigação como loop de gameplay, rastreamento ou perseguição de pistas; preservar a descoberta narrativa das duas origens e o fato de Charlie ser perseguido pelos robôs. Os detalhes de cada fase, chefes e transições ainda não definidos pelo diretor devem ser tratados como propostas, não decisões aprovadas.

## 3. Sistemas existentes
Preservar os poderes, controles, física, colisões, velocidades, modos de dash, destruição, game feel aprovado, câmera e configurações mobile/desktop vigentes. Dash sequencial mantém ON/OFF e modo original, sem mira automática ou pausa global; paredes não acionam latch. Não inventar novos poderes ou botões, mana, estamina, cooldown artificial, árvore de atributos ou nerfs globais. Não substituir sistemas estáveis por experimentos. Correções pontuais são permitidas quando necessárias para entregar uma experiência funcional, sem alterar decisões aprovadas unilateralmente.

## Core loop obrigatório — salas e arenas

A campanha é uma sequência de salas conectadas em side-scrolling. O jogador entra em uma sala, as passagens são fechadas, cumpre as condições locais e a saída abre para avançar. Existem três tipos oficiais:
- Combate: derrotar todos os inimigos da sala, incluindo reforços programados, para liberar a saída.
- Puzzle: resolver o puzzle ambiental para liberar a saída; não exige combate.
- Mista: resolver o puzzle e derrotar todos os inimigos; a saída permanece fechada enquanto qualquer condição estiver pendente.

O chefe é uma arena de combate. O voo e a destruição não permitem contornar a condição de saída por cima ou por baixo. Variar geografia, composição dos robôs, obstáculos e puzzles sem abandonar este ciclo. Não impor sequência fixa entre puzzle e combate numa sala mista, salvo necessidade específica do design. Não exigir rastreamento ou busca de pistas para abrir salas.

## 4. Produção de gameplay
Partir sempre da experiência: o que acontece, por que acontece, qual objetivo faz sentido, que decisão o jogador pode tomar, como o ambiente reage e o que vem depois. Escolher os sistemas existentes somente depois de definir o acontecimento.

Construir fases reais, integradas e completas: ação, confrontos, emboscadas, destruição, exploração, descobertas, perigos, fugas, mudanças ambientais, puzzles e clímax. Variar propósito, composição, geografia, ritmo, escala, consequência e intenção dos inimigos. O fechamento das salas e a liberação da saída obedecem ao core loop obrigatório acima. A variedade vem do conteúdo e da combinação de combate e puzzles, não de abandonar o ciclo. Inimigos defendem, perseguem, interceptam, protegem, recuam ou operam instalações. Chefes exigem leitura, adaptação e decisões interessantes, não quatro fechaduras de poderes nem HP inflado.

Puzzles são problemas reais de lógica, dedução, física, matemática intuitiva, espaço ou decisões narrativas. Fornecer pistas justas, regras coerentes, consequências visíveis e recuperação. Pegar, levar e encaixar não constitui puzzle por si só. Após descobrir a solução, execução breve ou divertida.

## Integração estrutural obrigatória — assets e puzzles

Todos os assets e puzzles devem fazer parte da estrutura da fase. O level design, a direção de arte, a geometria física, as colisões, a destruição, o combate e os puzzles devem ser concebidos em conjunto, por sala, dentro do ambiente da fase.

- Cada asset deve ter função espacial, visual, narrativa ou de gameplay coerente com o local. Elementos decorativos e camadas de parallax são permitidos quando pertencem à composição do ambiente; não precisam ter colisão ou interação.
- Elementos sólidos e interativos devem coincidir com sua representação visual: paredes, portas, plataformas, suportes, máquinas, obstáculos e objetos destrutíveis. Não usar obstáculos invisíveis, falsos objetos interativos ou puzzles abstratos colocados aleatoriamente sobre o cenário.
- Cada puzzle deve nascer de uma propriedade, mecanismo ou problema daquele espaço e modificar seu estado de forma perceptível. Integrar componentes, pistas, solução, consequências e abertura da passagem à arquitetura da sala.
- Nas salas mistas, integrar os inimigos ao ambiente e ao puzzle, sem alterar a regra de que todos os inimigos e o puzzle devem ser resolvidos antes da liberação da saída.
- Produzir assets na escala, perspectiva, paleta e camadas do cenário real; verificar encaixe, leitura e colisão no jogo. Não tratar mockups ou imagens avulsas como entrega de integração.
- Fase 01: todos os elementos devem pertencer à cidade; a floresta, a água, o bunker subaquático e o planeta de origem possuem conjuntos e problemas próprios nas fases correspondentes.

### Repertório de objetos por ambiente

O diretor especificou objetos urbanos (carros, caçambas de lixo, ônibus) e naturais (pedras, troncos) como exemplos do princípio. Usar objetos reconhecíveis e pertencentes à arquitetura e ao contexto de cada sala, em vez de caixas, pesos, relés ou blocos genéricos repetidos por toda a campanha.

| Fase | Objetos e componentes coerentes |
| --- | --- |
| Cidade | Carros, caçambas de lixo, ônibus, postes, portões, semáforos, hidrantes, contêineres, estruturas de construção e elevadores. |
| Floresta | Pedras, troncos, galhos, árvores caídas, raízes, barrancos, cursos de água e formações rochosas. |
| Dentro da água | Rochas submersas, âncoras, destroços, correntes, algas e objetos flutuantes. |
| Bunker subaquático inimigo | Comportas, tubulações, válvulas, cabos, tanques, turbinas, guindastes e máquinas. |
| Planeta de origem | Objetos, materiais, estruturas e mecanismos próprios da civilização local; a identidade visual e tecnológica ainda depende de definição. |

Os exemplos além dos fornecidos pelo diretor constituem repertório de produção sugerido, não uma lista obrigatória nem um roteiro aprovado. Dar aos objetos interativos propriedades coerentes de massa, resistência, dimensões e comportamento usando os sistemas existentes. Nem todo elemento precisa ser destrutível ou móvel. O jogador deve reconhecer o objeto e compreender sua possível utilidade no combate ou no puzzle a partir da aparência e da situação. Não adicionar poderes, comandos ou restrições artificiais para justificar o repertório.

## 5. Ritmo, exploração e apresentação
Alternar superioridade, tensão, ação intensa, descoberta, respiro intelectual e clímax. Não repetir a mesma tarefa com pequenas mudanças, alongar corredores, multiplicar inimigos ou elevar HP para fabricar duração. Recompensar curiosidade com rotas, segredos, vistas, descobertas e consequências.
Cenários têm função própria e destruição altera cobertura, rotas e oportunidades. Garantir leitura de ameaças, continuidade espacial e causal, impacto audiovisual proporcional, boa câmera, som e ergonomia mobile. Arte, áudio, animação e acabamento fazem parte do produto desde o início, não são prêmio por concluir uma etapa de mecânicas.

## 6. Prioridade de produção
Finalizar a Fase 01 — Cidade — como uma fase urbana completa. Identificar o que é divertido e ampliar; retirar da rota obrigatória o que é repetitivo, vazio ou prescritivo. Criar situações novas em quantidade e diversidade suficientes para eliminar a monotonia. Integrar abertura, desenvolvimento, exploração, puzzles, clímax, chefe, consequência e conclusão. Entregar blocos jogáveis que evoluem a campanha, não bancos de experiências ou planos sem implementação. Não iniciar a fase seguinte antes do aceite da primeira.

## 7. Qualidade do produto
Avaliar a fase pelo interesse em continuar, variedade percebida, decisões, prazer de ação, clareza, raciocínio, ritmo, impacto, coesão, controles, desempenho e acabamento. A aprovação do diretor depende de jogar a versão real. Nenhum número de commits, asserções verdes ou duração simulada substitui isso.
Manter QA técnico e automação de regressão para impedir bugs, travamentos, perda de progresso, problemas de colisão, input e desempenho. QA é verificação de integridade do produto, não objetivo de design nem fase de desenvolvimento de poderes. Não remover cobertura para mascarar falhas; distinguir resultado automatizado de avaliação humana.

## 8. Governança
Trabalhar exclusivamente em game-development, a partir do HEAD confirmado. Não criar branches nem modificar main/test sem autorização expressa. Godot 4.5 Compatibility, PC/mobile/Web. Entregar repositório, branch, hash completo, mudanças perceptíveis, evidências e limitações reais; link jogável quando disponível e validado. Não afirmar publicação, teste ou aceite sem evidência.
Não restabelecer diretrizes revogadas. Mudanças de identidade, poderes ou escopo exigem autorização explícita do diretor.

## 9. Gate único de entrega da Fase 01
A produção da Fase 01 deve avançar integralmente sem compilações, execuções do GitHub Actions, publicações ou pedidos de avaliação ao diretor a cada alteração ou pacote intermediário. Commits intermediários são permitidos como registro de trabalho, sem disparo automático na game-development. Executar a validação integrada e gerar a versão jogável somente após completar o conteúdo e acabamento previstos para a fase. Corrigir falhas do gate final antes de entregar ao diretor. O diretor avaliará exclusivamente a fase completa; não solicitar aprovação intermediária. Preservar as suítes de regressão e a possibilidade de execução manual do workflow.
