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
