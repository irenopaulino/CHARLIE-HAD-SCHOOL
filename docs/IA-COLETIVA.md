# Inteligência coletiva — ecologia 03
Base 2b3995b372cc14c932280dcb8f56a98804ee4cab. DIRETRIZ-MESTRE §1.1, ECOLOGIA-COMBATE.md, IA-INIMIGOS.md. Escopo: seis ondas existentes, sem mudar HP, dano, geometria, poderes, arte ou quantidade.

## Composição de encontros
| Onda | Núcleos de formação | Intenção |
|---|---|---|
| A1 | cinético + escoltas; pesado + suporte | dash obrigatório, alvos livres e pressão terrestre |
| A2 | magnético + escoltas; pesado + suporte | magneto na frente, exige laser; flancos livres |
| A3 | três núcleos pesados | alternância entre ângulos, cargas físicas, grupos condutores |
| B1 | pesado e dois grupos de suporte | pressão de chão e ar, cadeia de raio |
| B2 | blindado + escoltas; dois pesados | curto-circuito obrigatório, grupos próximos |
| B3 | guarda de trava + escoltas; dois pesados | laser + superforça obrigatório, abertura desfaz a escolta |
Os índices constam em A_SQUADS/B_SQUADS; todo slot tem exatamente um grupo e um papel. Intro e Colosso não são redesenhados. Nenhuma nova imunidade.

## Algoritmo
IDs estáveis por arena/onda/grupo; slot 0 âncora. Escolta comum recebe alvo de formação baseado na posição real da âncora e direção de Charlie; magnético à frente, flancos/recuo dos aliados; outros núcleos aproximam aliados em pares laterais, com espaço e possibilidade de arco elétrico. Mistura 55% no ar, 35% horizontal no chão, velocidade limitada ao perfil existente. Nenhum teleporte, física de contato nova ou linha de proteção artificial. Paredes, distância >520, âncora morta, agarrada, arremessada, atordoada ou em pausa local desfazem o vínculo; não recruta novo líder. Guarda aberto libera escoltas. Formação retoma apenas se âncora elegível voltar. Ataques e movimento individual têm prioridade durante windup e stun; alvo fora da faixa de combate volta à IA individual. Não adiciona desenhos de linhas/escudos; mantém indicações existentes.

Fila ofensiva: conserva dois windups, intervalo global e exigência de visibilidade; bônus limitado 0,18 s para grupo e ângulo distintos em empates próximos, sem ultrapassar espera longa. Nenhum ataque simultâneo adicional ou sincronização artificial. Checkpoint preserva IDs/slots, sem referências persistentes entre atores.

## Validação
Testes de planos completos, orientação, velocidade, ruptura e retorno individual, parede, guarda aberto, prioridade limitada e checkpoint. Integração da fase existente. Formação emergente não garante que um raio sempre encontre quatro alvos, nem proteção total do grupo. Ajustes experimentais de espaçamento e prioridade; FPS mobile, variedade, clareza, dificuldade, rotas alternativas e fases especializadas ainda exigem playtest. Busca de líder linear por escolta, limitada ao elenco já existente; não ampliar número de inimigos sem perfil de desempenho.
