# FASE 01 — Greybox / V0.3

Base aprovada: c6a19d689890d96912ce17228a680ef33085059a. A cena inicial agora é `scenes/fase_01.tscn`. O laboratório V0.2 continua em `scenes/laboratorio.tscn` (F6 no editor).

## Estrutura
1. Introdução com 4 inimigos opcionais.
2. Arena de superfície: três ondas finitas (8, 10, 12), portões físicos.
3. Descida vertical pelo bunker: plataformas rompíveis e 4 drones opcionais.
4. Arena subterrânea: três ondas (9, 11, 13); apenas um blindado especializado na segunda onda.
5. Puzzle: destruir dois relés por impacto, laser, raio direto ou arremesso de objeto; passagem abre sem exigir ordem.
6. Colosso de 360 unidades de diâmetro, 2350 HP, quatro escoltas, ataque de energia em leque; todos os poderes causam dano, mas não pode ser agarrado. Nenhum puzzle complexo de chefe ainda.
7. Saída e tela de conclusão.

## Regras de combate
Vida 100. Disparos são energia experimental, não balas comuns; 4 pontos leves, 7 pesados, 12 do colosso. Janela de 100 ms contra sobreposição excessiva de projéteis, sem invulnerabilidade durante dash. Morte restaura checkpoint em 1,1 s. A vida é recuperada ao chegar nos checkpoints. As tecnologias de defesa não desativam comandos. Blindado especial: 780 HP (2 impactos de 405 no máximo teórico, geralmente 2–3 dependendo da velocidade); laser com DPS original; raio elétrico causa curto letal. Outros inimigos preservados. Sem stamina, mana ou cooldown.

## Checkpoints
Snapshot profundo de paredes/portões/relés, lista de inimigos vivos, posição, estágio, onda e contagem de derrotados. A morte não apaga confrontos anteriores; a arena atual retorna à primeira onda. Vida volta a 100, projéteis/FX são limpos, 0,75 s de proteção de retorno. R/reiniciar começa uma nova fase completa. N/+ inimigos desativados na campanha. Destruição persiste até morte; rollback restaura o estado do checkpoint.

## Arquitetura e validação
O script de fase herda a mecânica V0.2. O laboratório mantém suas dimensões, ausência de dano e ondas originais. Portões e rocha são estruturas fixas e bloqueiam deslocamento, laser, raio e projéteis; obstáculos comuns continuam destrutíveis. A fase limita os inimigos a suas regiões e usa movimento separado por eixo. Não há gerador infinito na campanha. O projeto continua Godot 4.5/Compatibility.

Executar:
`godot --headless --path . --editor --import`
`godot --headless --path . --script res://tests/smoke.gd`
`godot --headless --path . --script res://tests/phase_smoke.gd`
`godot --headless --path . --script res://tests/phase_integration.gd`

Testes de jogo necessários: atravessar todos os portões a alta velocidade, morrer em cada arena, verificar dano e colisões, vencer sem usar dash/laser/raio individualmente, reiniciar após vitória, medir duração e FPS em PC/mobile. Meta de 10–15 min não é garantida: precisa de playtest e ajuste de ritmo. A engine Godot 4.5 stable foi executada pelo GitHub Actions. O teste local headless desativa somente a reprodução de áudio para evitar vazamento do backend dummy; a configuração e o áudio normal no jogo permanecem habilitados. Arte, áudio e balanceamento são provisórios; fase subaquática e chefe combinatório foram adiados para não expandir o escopo.

## Auditoria realizada
- [Execução GitHub Actions #48430845352](https://github.com/irenopaulino/CHARLIE-HAD-SCHOOL/actions/runs/48430845352) sobre o commit `57d7e50fbcd0b68cb4777a10b8ef5e1821afc590`: 64 verificações bem-sucedidas (regressão do laboratório, smoke test da campanha e teste de integração), sem erros de script, falhas de asserção ou avisos de recursos no log final.
- Auditoria geométrica independente: 14 verificações de conectividade e progressão por grade de 25 unidades com raio de 15, usando estruturas e portões (obstáculos rompíveis omitidos). Caminho entre todas as regiões confirmado e saídas fechadas não têm rota alternativa nessa modelagem.
- Teste de integração determinístico, seed 42: controle tátil simulado, sem alterar vida, HP, posição, estágio ou portões diretamente. Vitória em 38,77 segundos de simulação, 69 inimigos derrotados e nenhuma morte. A fase prevê 76 inimigos, incluindo 8 opcionais. O bot usa mira precisa e combina laser/choque; o tempo não representa um playtest humano. A meta de duração de 10–15 minutos está **não atingida/validada**; não inflar HP ou corredores para compensar sem testar a diversão.
- Ainda pendentes: teste humano do ritmo e desafio, áudio real (não reproduzido em headless), controles em aparelho físico, estabilidade/FPS em mobile e arte final. Não há garantia de ausência de defeitos não cobertos pelos testes.


## Test branch — precision traversal
Two offset corrosive gaps on the shaft, one after the relay puzzle, one after the boss. Hazards are visible, lethal on contact at any speed, swept against the player radius, and do not disable dash. No active enemy fire during traversal. Four former shaft enemies moved into first bunker wave; total count preserved. Existing arena/boss/puzzle retained. Human duration and difficulty remain unverified.
