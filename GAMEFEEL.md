# GAME FEEL — CHARLIE HAD SCHOOL

Baseline aprovada: 8a38aebb11cd983a410fba5cf2c4308701fc1b73. Godot 4.5, Compatibility, PC/mobile.

## Diretrizes
Controle, espaço físico simulado e feedback sensorial. Preservar levitação 360°, propulsão analógica, poderes combináveis, dano, massas, aceleração, frenagem e invulnerabilidade. Sem estamina, mana ou cooldown. Contraste entre silêncio e violência. Efeitos não devem bloquear input.

## Roteiro 1–9 (primeira implementação experimental)
1. Hit-stop local não acumulativo: drones 0–1 frame, médios 1–2, pesados 2–3, estruturas até 4 frames de apresentação. Nenhuma pausa global. Laser e raio contínuos não param o jogador.
2. Carcaça cosmética com massa/tamanho, impulso recebido, rotação, gravidade, colisão de cenário simplificada e descarte em 6 s. Máximo 24. Não é um novo inimigo nem causa dano extra.
3. Câmera antecipatória limitada a 18% do viewport, suavização exponencial, zona segura, recoil direcional e shake limitado a 14 unidades.
4. Estouro na entrada de alta velocidade, rastro, linhas de velocidade e inclinação corporal suavizada. Parâmetros de movimento originais intactos.
5. Laser: contatos incandescentes, acúmulo e dissipação de calor em robôs e paredes, partículas localizadas. Sem mudança de dano/alcance.
6. Raio: carga visual, arcos, vibração mecânica cosmética e partículas. Mesma seleção de alvos e dano.
7. Mix provisório: impacto com intensidade/tom variáveis, três camadas sintéticas contínuas (voo, laser, raio), fade e one-shots originais. Não é mix cinematográfico final.
8. Vibração nativa opcional, desativada por padrão; limitada em frequência. Depende de plataforma/permissões.
9. Limites de efeitos (24 carcaças, 64 ondas, 450 fragmentos), limitação de emissão contínua, reset limpo, smoke tests ampliados. Comparação com baseline ainda precisa de execução real.

## Testes
`godot --headless --path . --editor --import --quit`
`godot --headless --path . --script res://tests/smoke.gd`
Teste manual no PC e Android/HTML5: atravesse 3+ inimigos sem soltar propulsão, faça inversões 180°, solte para frear, combine laser/raio com voo, compare controle e FPS com a baseline. Verifique som sem clipping, câmera nas bordas, limpeza de carcaças e resposta tátil (se habilitada). Ajuste no Inspector: impact_pause_scale, camera_fx_scale, continuous_audio, mobile_haptics. Aprovado somente após teste real; nesta revisão foi feita inspeção estática.

## Referências
- Steve Swink, Game Feel.
- https://arxiv.org/abs/2011.09201
- https://arxiv.org/abs/2208.06155
- https://docs.godotengine.org/en/4.5/classes/class_input.html
- https://docs.godotengine.org/en/4.5/classes/class_audiostreamwav.html


## Test branch — deliberate impact chaining
Impact mode (optional, original remains default): 150 ms local combat freeze after contact, even on destruction; touch input continues, no auto targeting or forced direction. 15-degree deliberate direction change or neutral/repress rearms. Flight remains steerable. The next dash starts on the first available tick. Touch laser has a 26-unit deadzone and 8 rad/s maximum turn speed; laser and grab positions exchanged. Hover 450 u/s (+25%); weapon damage unchanged. Initial tuning choices, not validated human playtest results.
