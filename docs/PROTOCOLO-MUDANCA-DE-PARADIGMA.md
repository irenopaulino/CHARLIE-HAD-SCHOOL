# PROTOCOLO DE PRODUÇÃO — EXPERIÊNCIA PRIMEIRO

Diretriz complementar à [diretriz mestre](DIRETRIZ-MESTRE.md). Toda regra anterior incompatível está revogada.

## Diagnóstico
O diretor identificou monotonia em aproximadamente dois minutos. Repetir tarefas de entrega, encaixes, salas de poder e ondas não produz a aventura pretendida. A evolução técnica já alcançada é infraestrutura para o produto.

## Estrutura obrigatória
Salas de combate, salas de puzzle e salas mistas. Ao entrar, as passagens fecham. A saída abre somente após derrotar todos os inimigos, resolver o puzzle ou cumprir ambas as condições, conforme o tipo. A variedade dos encontros não altera esse core loop.

## Método obrigatório
1. Definir acontecimento e propósito antes de escolher as habilidades que o jogador poderá utilizar.
2. Descrever objetivo, intenção inimiga, geografia, decisão, reação do mundo, recompensa e transição.
3. Integrar o conteúdo diretamente à fase jogável. Reutilizar e ampliar o que funciona.
4. Eliminar o que existe exclusivamente para demonstrar ou obrigar um poder. Se a situação seria desinteressante sem o comando prescrito, redesenhar.
5. Alternar combate, descoberta, superioridade, perigo, perseguição, fuga, transformação ambiental, puzzles reais e clímax. Não confundir diversidade com número de salas.
6. Selecionar situações distintas de um repertório amplo (perseguição, interceptação, emboscada, duelo aéreo, fábrica, artilharia, colapso, gigante, caminhos alternativos, ruínas, enigmas). O catálogo não é quota de produção.
7. Puzzles: problema, pistas, inferência, solução, feedback, recuperação. Evitar tarefas de transporte disfarçadas.
8. Integrar e revisar o conteúdo durante a produção; executar a validação e entregar a fase completa para avaliação somente no gate final. Só aprovar pelo produto efetivamente jogado.

## Integração de cenário e puzzles
Projetar cada sala como uma unidade de level design, arte, colisões, objetos, combate e puzzle. A arquitetura deve explicar a função dos assets e mecanismos; a solução deve modificar perceptivelmente o espaço ou o sistema local e permitir a progressão conforme o tipo de sala. Validar encaixe no jogo, não em mockups isolados. Elementos decorativos e parallax continuam permitidos como partes coerentes do ambiente.

## Fase 01
Reconstruir o fluxo inteiro como aventura: abertura interessante, acontecimentos conectados, variedade crescente, exploração, decisões, perigos, respiros intelectuais, Colosso e conclusão. Aproveitar a base existente sem perpetuar a antiga rota de salas de poderes. A prioridade é novidade perceptível e qualidade do produto. Não refazer poderes ou controles para cumprir este plano.

## Entrega
Branch única de trabalho: game-development. Relatar mudanças jogáveis, evidências e limitações. QA protege a integridade do jogo; não constitui um programa de experimentação mecânica. Main e test permanecem intocadas.

## Gate único
A produção da Fase 01 deve avançar integralmente sem compilações, execuções do GitHub Actions, publicações ou pedidos de avaliação ao diretor a cada alteração ou pacote intermediário. Commits intermediários são permitidos como registro de trabalho, sem disparo automático na game-development. Executar a validação integrada e gerar a versão jogável somente após completar o conteúdo e acabamento previstos para a fase. Corrigir falhas do gate final antes de entregar ao diretor. O diretor avaliará exclusivamente a fase completa; não solicitar aprovação intermediária. Preservar as suítes de regressão e a possibilidade de execução manual do workflow.
