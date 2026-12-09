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
`godot --headless --path . --editor --import --quit`
`godot --headless --path . --script res://tests/smoke.gd`
`godot --headless --path . --script res://tests/phase_smoke.gd`

Testes de jogo necessários: atravessar todos os portões a alta velocidade, morrer em cada arena, verificar dano e colisões, vencer sem usar dash/laser/raio individualmente, reiniciar após vitória, medir duração e FPS em PC/mobile. Meta de 10–15 min não é garantida: precisa de playtest e ajuste de ritmo. Nesta entrega a engine não estava disponível no ambiente, portanto não há confirmação de execução. Arte, áudio e balanceamento são provisórios; fase subaquática e chefe combinatório foram adiados para não expandir o escopo.
