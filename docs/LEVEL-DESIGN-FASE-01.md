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
