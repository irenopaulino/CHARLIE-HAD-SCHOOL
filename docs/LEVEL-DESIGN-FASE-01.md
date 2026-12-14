# Fase 01 — Level design / primeira montagem
## Enquadramento aprovado
Charlie em pose vertical neutra: 17% da altura útil do viewport na calibração normal.
Piso de referência: 95% quando próximo do chão; 5% abaixo da linha.
Câmera acompanha voo e mantém antecipação limitada. Presets manuais e câmera especial do Super Dash preservados; não alteram a escala física.
## Implementação inicial
- Sala de entrada com teto baixo e saída destrutível, rota por cima.
- Arena de superfície com cobertura aérea destrutível.
- Sótão opcional e porão de manutenção com entrada destrutível e caminho vertical; descobertas contabilizadas, mantidas após morte, resetadas em novo jogo.
- Descida corrosiva, arena subterrânea e puzzle de relés preservados; novos obstáculos aéreos e objetivo térmico explícito.
- Colosso: três padrões por vida (leque simples, leque aberto, mísseis interceptáveis). Sem novo poder.
## Escopo restante
Esta é uma primeira montagem de geometria e câmera sobre a fase existente, não a fase integral de 30 minutos. Puzzles de múltiplas soluções, novos encontros narrativos, acabamento visual e duração precisam de implementação e playtest adicionais. Nenhuma alteração na direção mestre. Testes de regressão e novos asserts de enquadramento/segredos incluídos; resultado depende do CI.

## Expansão beat 'em up — branch level-design
Rota principal: escola → arena de superfície (3 ondas) → descida e segredos → arena do bunker (3 ondas) → relés térmicos/mísseis → fábrica (2 ondas) → manutenção em dois níveis → segurança (2 ondas) → sala de comando → Colosso → saída. Quatro arenas finitas, portões físicos e checkpoints. A fábrica oferece cobertura, objetos arremessáveis e blindado; a segurança combina drones, interceptadores, blindado e magnético. A manutenção abre duas barreiras por relés em setores distintos; cada relé pode ser destruído por poderes existentes. Terceiro segredo na galeria superior. O chefe conserva HP e três padrões; raio visual/collision radius reduzido para caber melhor na câmera de 17%. Mundo de 16000 x 2400. Sem novo botão ou alteração de dano/velocidades. Testes de percurso e de progressão atualizados; execução e tempo humano ainda não confirmados. Não declarar 30 minutos nem arte final.
