# Ecologia de combate — primeira implementação
Base 5bc9404334a523c3a5ff3d2757adce14b5cda59d; diretriz mestre §1.1. Escopo: vertical slice existente, não campanha final.

## Auditoria e matriz
- Drone comum: alvo livre, alimenta fantasia de poder e combinações. Não mudar dano.
- Terrestre: pressão de chão, projétil, fonte de munição física. Livre.
- Interceptador: corta direção de voo com antecipação limitada e deslocamento lateral; ameaça espacial, não imunidade.
- Magnético: existente, exclusivo laser; rejeita dash, raio e agarrão; sinal ciano.
- Blindado: antes HP 780 e curto instantâneo, mas todos os outros poderes podiam matá-lo. Agora isolamento elétrico obrigatório (apenas raio destrói); não agarrável. Sinal RAIO e placa original.
- Cinético: substitui drone índice 0, arena A onda 1. Núcleo resiste a energia e cargas externas, só impacto direto de dash (incluindo super dash); não agarrável. Sinal DASH vermelho.
- Guarda de trava: substitui pesado índice 2, arena B onda 3. Trava térmica 90 pontos, laser abre mas não reduz HP; nenhuma outra fonte abre. Aberto: agarrar e lançar contra geometria ou atingir com carga em SMASH/arremesso. Dano de dash e raio não elimina. Sinal laranja e ARREMESSE após abrir. Estado persistido no checkpoint. Pode aprender pela indicação e interagir sem cronômetro.
- Lançador de mísseis e Colosso permanecem existentes; não alegar arquitetura final dos chefes.

## Arquitetura
Canal explícito de dano na função hurt: dash, laser (feixe e tiros), electric, throw, smash, generic (dano secundário legado). Sem alteração de DPS, botões, energia, cooldown ou potência normal. Canal incorreto não reduz HP; projéteis físicos rebatem de alvo incompatível; stun elétrico não neutraliza alvo isolado. Can_grab_target protege especialistas. Mantém 73 inimigos originais e geometria da fase. Sinais textuais transitórios e rótulos de papel reutilizam desenho existente.
## Fase mista
Arena A exige dash e laser; descida exige travessia precisa por geometria de corrosão; B exige raio, laser e superforça na combinação; relés + porta térmica mantidos. Ainda não prova que dash é indispensável à travessia ou levitação é uma habilidade separada da locomoção básica, nem que há fase inteira especializada em cada habilidade. Não se trata de campanha final. Teste de integração usa entradas reais simuladas; teste contrafactual de canais e montagem de arena, não simulação exaustiva de todos os jogadores/rotas. Validar feedback, dificuldade, acessibilidade e desempenho no aparelho. Próximos pacotes: arenas de especialização, lançador móvel, chefe de múltiplas habilidades e matriz completa da campanha.
