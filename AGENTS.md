# AGENTS.md — CHARLIE KILLING ROBOTS

Antes de trabalhar, ler [DIRETRIZ-MESTRE](docs/DIRETRIZ-MESTRE.md) e [PROTOCOLO DE PRODUÇÃO](docs/PROTOCOLO-MUDANCA-DE-PARADIGMA.md). São as únicas diretrizes de design vigentes, subordinadas à instrução explícita mais recente do diretor. A pasta docs/archive contém somente registros históricos sem autoridade.

- O jogo é o produto; a mecânica serve ao jogo. Produzir uma aventura beat 'em up side-scrolling de ação com combate aéreo, superpoderes, destruição, exploração e puzzles reais.
- Não criar laboratórios, demonstrações, fases de treinamento de poderes, quotas de uso, tarefas repetitivas ou desafios cujo único propósito seja exigir uma habilidade. Não abrir novo ciclo de desenvolvimento experimental de mecânicas.
- Preservar sistemas e controles aprovados. Sem novos poderes/botões, mana, estamina, cooldown artificial, atributos, mira automática de dash ou hit-stop global obrigatório. Manter modos de dash ON/OFF, reset de inércia no inimigo, não na parede.
- Premissa oficial: Charlie descobre que não é humano e é perseguido por um exército de robôs. Destrói robôs enquanto busca sua origem; no desfecho, compreende que importa onde deseja estar, não de onde veio. Essa busca é narrativa, não uma mecânica de investigação. Não inventar a espécie, motivações dos inimigos ou detalhes do final ainda não aprovados.
- Priorizar acontecimentos, inimigos com propósito, decisões, diversidade, exploração, ritmo, narrativa ambiental, game feel e acabamento. Integrar mudanças à campanha real; finalizar a Fase 01 antes de avançar.
- Trabalhar apenas em game-development a partir do HEAD verificado. Não modificar outras branches nem criar novas.
- Godot 4.5 Compatibility, PC/mobile/Web. Preservar QA automatizado e regressões como controle de qualidade, não como objetivo do jogo. Não declarar aprovação sem evidência humana ou técnica correspondente.
- Entregar repositório, branch, hash completo e mudanças perceptíveis; link jogável quando verificado. Informar limitações e falhas.

- **Regra de produção e entrega:** A produção da Fase 01 deve avançar integralmente sem compilações, execuções do GitHub Actions, publicações ou pedidos de avaliação ao diretor a cada alteração ou pacote intermediário. Commits intermediários são permitidos como registro de trabalho, sem disparo automático na game-development. Executar a validação integrada e gerar a versão jogável somente após completar o conteúdo e acabamento previstos para a fase. Corrigir falhas do gate final antes de entregar ao diretor. O diretor avaliará exclusivamente a fase completa; não solicitar aprovação intermediária. Preservar as suítes de regressão e a possibilidade de execução manual do workflow.

- **Separação arquitetural obrigatória:** a campanha ativa herda exclusivamente de `scripts/runtime/world_runtime.gd` → `campaign_runtime.gd` → `power_engine.gd`. Nenhuma cena ou script da campanha pode herdar ou instanciar `laboratorio.gd`, `fase_01.gd`, `fase_01_expandida.gd` ou seus sistemas de salas experimentais. Arquivos históricos e testes permanecem fora da cadeia de execução da campanha. Novas fases definem geometria, acontecimentos e progressão próprias; o runtime fornece apenas serviços compartilhados. Alterações de poderes aprovados exigem autorização explícita.

- **Campanha vigente:** cinco fases — Cidade, Floresta, Dentro da água, Bunker subaquático inimigo, Planeta de origem. Fase 01 exclusivamente urbana; o mapa atual ainda precisa dessa adequação. Sem rota exploratória de rastreamento. A branch oficial continua exclusivamente `game-development`. Cena ativa: `scenes/fase_01_inocencia.tscn`.

- A campanha anterior de exploração extensa é fixture histórica (`tests/fixtures/inocencia_exploratoria.tscn`), não a cena ativa. A progressão atual é combate em arena, puzzles locais e chefe. A travessia integral da nova campanha precisa de QA próprio antes de qualquer publicação.
