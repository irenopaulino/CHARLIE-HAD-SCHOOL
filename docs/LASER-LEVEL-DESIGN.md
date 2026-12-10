# Laser e level design — prototipo

## Referencias
- DOOM Eternal: https://www.gamedeveloper.com/design/the-aggressive-resource-management-of-i-doom-eternal-i- — inimigos com funcoes distintas estimulam troca de armas; evitar que toda a arena exija uma unica resposta.
- https://www.pcgamer.com/doom-eternals-director-says-the-marauder-is-good-actually/ — mudancas bruscas de ritmo podem dividir jogadores.
- Metroid Prime: https://threewave.com/metroid-stories — sinais visuais de portas e estado do disparo.
- https://mcvuk.com/business-news/publishing/video-nintendos-level-design-secrets-in-four-steps/ — introduzir, desenvolver, variar e concluir.

## Tres escolhidas
1. Porta termica: depois dos dois reles, o portao fica vulneravel apenas ao laser. 540 HP termicos; cerca de 1,2 s de contato a 450 DPS. Checkpoint apos desbloquear e apos derreter. Sem enfraquecer outras portas.
2. Um robo magnetico na segunda onda da primeira arena, substitui um inimigo existente. 180 HP, campo ciano, repele dash, imune a dano fisico e eletrico e agarrar; laser direto o destroi. O blindado eletrico original continua distinto.
3. Corredor de misseis na etapa dos reles: lancador visivel, aviso antes de disparar, ate tres misseis em voo, perseguicao com giro limitado e duracao finita. Laser intercepta; contato com Charlie detona e ignora invulnerabilidade do dash. Impacto em parede e expiracao continuam removendo projeteis. Nao existe chuva infinita na saida corrosiva.

## Banco de ideias
Sentinelas em passagens letais; formacoes alinhadas; torres atras de grades; inimigos explosivos; prensas e maquinas; tanques explosivos; defesa de objetivo; cortar cabos e suportes; minas de proximidade; laminas; regeneradores; gerador de escudo coletivo; transportadores; canhoes com nucleo exposto; sensores de seguranca; cristais e reatores. Adiar por agora: maior custo, redundancia ou risco de interromper o combate.

## Calibracao experimental
Laser 450 DPS, 75% da velocidade de voo normal, tolerancia de contato +4 unidades. Sem mudar dano de dash, raio eletrico, HP do jogador ou quantidade de robos. Sem cooldown ou stamina. A regra existente de hit-stop do dash nao faz parte deste commit. Testar no celular e medir erros de mira, danos por misseis, tempo de arena, mortes, e uso espontaneo do laser.

## Experimento: sweep e trava de alvo
No celular, segurar LASER mantém o feixe de 450 DPS. Um swipe curto partindo do botão e soltando em até 240 ms, com deslocamento mínimo de 32 unidades, dispara três projéteis direcionais de 36 de dano (4200 u/s, alcance 1100, intervalo visual 45 ms). A direção é a do gesto; sem homing, sem botão adicional, sem cooldown artificial. O feixe pode aparecer durante o gesto curto. A trava do feixe tátil considera cone de aquisição de 12 graus, linha de visão e alcance, solta ao mudar a intenção além de 26 graus, perder o alvo ou soltar o comando. Preserva mira manual, interceptação e portas térmicas; os projéteis param na primeira colisão física. PC conserva o feixe original. Efeitos: rastro, mira, recoil direcional, som e faíscas; valores experimentais, playtest pendente.

## Lapidacao experimental do laser
- Swipe touch ou mouse: 320 ms / 26 unidades logicas, tres tiros de 36 (45 ms de intervalo), cada disparo sai da posicao atual dos olhos. Mouse usa direcao do cursor ao soltar. Segurar continua sendo feixe; cancelamento nao dispara. Sem novo botao, cooldown ou mudanca de DPS, alcance ou dash.
- Trava touch: cone de aquisicao 16 graus, soltura 30 graus, prioridade ao gesto intencional e linha de visao. Mira desktop manual em coordenadas estaveis, independente de tremor.
- Recoil direcional e oscilacao visual local do laser, mais forte nos impactos; sem hit-stop global. Testes e playtest em aparelho real necessarios.

## Controle pela raiz
Direcao do thumb aplicada imediatamente, sem interpolacao angular. Deadzone de 8 unidades, flick registrado durante arraste (20 unidades), inclusive retorno ao neutro antes de soltar. Trava cede a mudanca manual e volta a adquirir apos 70 ms de estabilizacao. Ondas de pressao transferidas do dash para a emissao de cada tiro; camera do laser preservada. Rajada continua confirmada na soltura, sem cooldown de jogador.

## Calibrador do laser — branch test
Ajustes experimentais padrão: zona morta 6, sweep 14 unidades e 350 ms, aquisição 16 graus e soltura aquisição+4 graus. Limiares táteis relativos à escala dos controles. Mudança angular acumulada de 3 graus quebra a trava e conserva a espera existente de 70 ms para reacquirir, sem atrasar a mira manual. Assistência pode ser desligada; PC conserva mira manual, agora a partir do ponto de emissão e registra flick durante movimento mesmo retornando ao início. Rajadas permanecem na soltura (três tiros, 36 de dano, 4200 u/s, intervalo 45 ms); segurar além da janela não dispara rajada. CALIBRAR/F2 > AJUSTAR LASER, quatro sliders, ON/OFF, restaurar, salvar ou cancelar; parâmetros persistem junto aos presets. Sem alteração da arte, camshake, pressão, dano, alcance, dash ou superforça. Testes de regressão, UI e playtest real necessários.
