# FASE 01 — A FUGA DA INSTALAÇÃO
Plano de produção do produto | 14/12/2026 | Branch game-development
Base conferida: f829c70268c5e25f268356d3c948fae7a7bb3c63. Autoridade: DIRETRIZ-MESTRE.md, AGENTS.md e PROTOCOLO-MUDANCA-DE-PARADIGMA.md. Título, ambientação e acontecimentos novos são propostas de design, não cânone aprovado. Não é implementação nem aceite.

## Objetivo
Entregar uma fase completa de ação e aventura aérea, do hangar à fuga após o Colosso. Charlie escapa de uma instalação robótica em crise; a resistência inimiga reage às suas escolhas e a destruição modifica a rota. O jogador deve querer descobrir o que vem a seguir. Meta editorial inicial: 12–18 minutos na primeira conclusão, sem mortes; ajustar pelo interesse real, não por cronômetro, HP ou deslocamento vazio. Sem fases ou encontros destinados a demonstrar poderes.

## Diagnóstico e fontes
project.godot abre scenes/fase_01_produto.tscn. scripts/fase_01_produto.gd herda fase_01_expandida.gd e já contém mundo de largura 16200, hangar, mensageiro, fábrica (até 10 reforços), carga suspensa, defesa de relé/atalho, segredo, transporte de suprimento, circuito de quatro contatos, Colosso e saída. Eventos principais iniciam por limiares de X e podem ficar pendentes se o jogador avançar rápido; o estado lógico atual resolve ao obter máscara 3, e a conclusão após o chefe depende de alcançar X de saída. Há fundamento para expandir, mas não evidência de que o atual conteúdo seja divertido. Não tratar a fase anterior de 26 salas como rota vigente.
Fontes históricas consultadas como evidência e banco de ideias, não ordens: archive/snapshot/docs/FASE-01-TRIAGEM-E-CATALOGO-40.md; PLANO-ACAO-EXPERIENCIA-PRIMEIRO.md; FASE-01-PRODUTO-CANDIDATA.md; FASE-01-COMBATE-COM-PROPOSITO.md; FASE-01-EXPLORACAO.md; FASE-01-SETORES-E-PRODUCAO.md. Reutilizar ritmo, ameaças complementares, causalidade, exploração e problemas intelectuais; descartar obrigatoriedade de habilidades e fases especializadas.

## Roteiro de 20 acontecimentos
Os acontecimentos podem se sobrepor; não são 20 salas, portões ou quotas. Os tempos por ato são referências de ritmo.

| Ato | Acontecimento | Experiência, decisão e consequência |
|---|---|---|
| I — fuga (2–3 min) | 1. Hangar em pane | Liberdade imediata, patrulha dispersa, estruturas frágeis; fugir ou demolir. Sem leitor obrigatório. |
| I | 2. Mensageiro em fuga | Perseguir/interceptar ou continuar; alarme muda intensidade da defesa. |
| I | 3. Emboscada em três alturas | Escoltas protegem retirada; escolher altura e frente; rota não depende de exterminar todos. |
| I | 4. Passarela rompida | A crise derruba apoio, transforma cobertura e libera trajeto inferior; sinalização antes da queda. |
| I | 5. Gigante cruza o cenário | Máquina de manutenção altera estrutura ao passar; seguir ou desviar. Antecipação do clímax sem retirar controle. |
| II — setor industrial (3–4 min) | 6. Fábrica ativa | Escolher destruir produção, ignorar ou usar destroços contra escoltas; reforços limitados repercutem na perseguição. |
| II | 7. Comboio em movimento | Perseguir transportador por trajetos alternativos; suprimento entregue altera defesa posterior. |
| II | 8. Prensa em funcionamento | Combate em ambiente móvel; usar cobertura, timing ou desvio; sem procedimento de botões. |
| II | 9. Galeria de demolição | Espaço de prazer livre, reação em cadeia e passagem secreta opcional. |
| III — central de segurança (3–4 min) | 10. Cerco à ponte | Sabotadores atacam relé; preservar atalho ou aceitar rota inferior mais perigosa. |
| III | 11. Barragem de artilharia | Interceptar, contornar cobertura ou eliminar fonte; avançar sem matar todos. |
| III | 12. Arquivo de manutenção | Respiro; cruzar pistas e mapa para descobrir atalho opcional e contexto. |
| III | 13. Distribuição de energia | Puzzle lógico obrigatório: escolher configuração que alimenta dois serviços sem exceder capacidade. |
| IV — descida à contenção (2–3 min) | 14. Poço corrosivo | Avançar por rota alta ou rota protegida; queda de destroços muda caminho, sem morte inevitável. |
| IV | 15. Equilíbrio da comporta | Puzzle físico obrigatório: inferir massas e braços de alavanca; estado reversível, alternativas equivalentes. |
| IV | 16. Ruptura da contenção | Duas ameaças simultâneas, cobertura e rota se transformam. Reação causal, não lista de interruptores. |
| V — Colosso e fuga (2–4 min) | 17. Chegada à central | Visualizar gigante e condições herdadas: alarme, fábrica, transporte, rotas. Espaço para recuperação. |
| V | 18. Colosso | Duelo aéreo em arena vertical, ataques legíveis, oportunidades por posicionamento e terreno, não quatro fechaduras de poderes. |
| V | 19. Desabamento | Vitória altera ambiente; fuga jogável por aberturas reais e destroços sinalizados; não mera linha de chegada. |
| V | 20. Exterior | Descompressão, visão das consequências e gancho narrativo a aprovar; conclusão clara. |

## Puzzles concretos
A — circuito: fonte capacidade 5; ventilação exige 2, comporta 3, guindaste 4, luz auxiliar 1. Dois serviços principais precisam operar juntos; diagramas e indicadores mostram capacidades. Configuração alvo 2+3; excesso desarma de modo reversível; testar se pistas são suficientes sem apresentar resposta. Reaproveitar contatos existentes, não multiplicar máquinas ou pedir sequência arbitrária. Os números são proposta de design.
B — equilíbrio: dois braços de alavanca com distâncias 1 e 2; carga de massa 4 no braço curto; peças disponíveis de massas 1, 2, 3. O jogador infere que massa 2 no braço longo equilibra 4×1=2×2. Marcas visuais, inclinação real, peças recuperáveis; aceitar qualquer equilíbrio físico válido permitido pelo cenário. Se execução virar transporte longo, encurtar. Não criar solver global novo.
C — arquivo opcional: cruzar mapa de manutenção, marcação de piso e registro de interdição para descobrir qual rota permanece conectada; observar cenário basta. Recompensa: atalho/descoberta, sem moeda ou atributo. Propostas sujeitas a avaliação humana; não contar como conteúdo já pronto.

## Arquitetura de conteúdo
Preservar cena produto, física, solver, controles, velocidades, modos de dash, laser, raio, superforça, câmera, calibradores, HUD e checkpoints. Trabalhar por mudanças localizadas em fase_01_produto.gd e cena/atores pertinentes; não reescrever motor. Evitar novos sistemas genéricos, clones da fase ou arquivos de laboratório. Separar espaço físico de estado do acontecimento, manter atores relevantes entre regiões. Eventos indispensáveis devem iniciar por condição espacial/causal robusta a alta velocidade e ordem de visita; eventos opcionais têm resultado explícito se ignorados. Estado de alarme, produção, suprimento, ponte, destruição e descobertas persiste conforme checkpoint. Rotas principais sempre recuperáveis. Limitar inimigos, projéteis, FX e física ativos para Web/mobile. Não inventar narrativa canônica, poderes ou comandos.
Conservar especializações de inimigos quando fazem sentido no conflito, sem forçar quotas de poder. Revisar chefe herdado para retirar sequência prescritiva de quatro canais exclusivos na rota produto; preservar ataques, escala, telegraph e sistemas estáveis quando compatíveis. A vitória deve decorrer de combate e decisões, não de um roteiro de quatro botões. Não aumentar HP por duração.

## Produção em cinco blocos internos (entrega única no final)
1. Abertura: acontecimentos 1–5, geometria, câmera e consequências de alarme; primeira impressão perceptivelmente nova. Manter ligação à fase restante funcional.
2. Industrial: 6–9, fábrica, perseguição, prensa, demolição e segredo. Conectar efeitos com a central. Não duplicar perseguição do mensageiro: transporte tem defesa, rota e consequência diferentes.
3. Central e descida: 10–16, rotas reais, artilharia, dois puzzles e descoberta opcional; legibilidade e recuperação integradas. Substituir circuito de contato simplista pelo problema lógico, não adicionar uma segunda fechadura redundante.
4. Clímax: 17–20, Colosso, terreno mutável, consequências acumuladas, fuga e final. Evitar vitória seguida apenas de deslocamento vazio.
5. Acabamento integral: ritmo, som, arte, câmera, feedback, dificuldade, transições e otimização; publicar candidata integral e submeter ao diretor. Cada bloco inclui alterações visuais/sonoras pertinentes. Não compilar, publicar ou solicitar avaliação a cada bloco. A validação integrada ocorre após concluir todos.

## Gate de qualidade
A fase deve ser jogável do início ao fim em ambos modos de dash e PC/mobile; sem travamentos, eventos essenciais pulados, colisores surgindo sobre Charlie, estados contraditórios, duplicação em checkpoint, fuga impossível ou quebra de reinício. Cobrir ambos resultados de alarme/ponte/transporte, fábrica ignorada/destruída, rotas e segredos opcionais, configurações inválidas/corretas de puzzles, morte em cada marco e vitória/fuga. Não exigir poderes por quota nem modificar QA para mascarar falha. Usar CI existente e ajustar cobertura da cena produto onde necessário; testes automatizados verificam integridade, não diversão. Avaliação humana do interesse nos primeiros minutos, ritmo, variedade, clareza, decisões, dificuldade, satisfação, controles, áudio e performance real. Sem playtest humano: candidata, não aprovada.
Entregar repo/branch/hash e link jogável validado; não iniciar fase 2, não modificar main/test, não criar branches. Este plano não muda código nem declara duração ou narrativa aprovadas.

## Regra de execução aprovada pelo diretor
A produção da Fase 01 deve avançar integralmente sem compilações, execuções do GitHub Actions, publicações ou pedidos de avaliação ao diretor a cada alteração ou pacote intermediário. Commits intermediários são permitidos como registro de trabalho, sem disparo automático na game-development. Executar a validação integrada e gerar a versão jogável somente após completar o conteúdo e acabamento previstos para a fase. Corrigir falhas do gate final antes de entregar ao diretor. O diretor avaliará exclusivamente a fase completa; não solicitar aprovação intermediária. Preservar as suítes de regressão e a possibilidade de execução manual do workflow.
