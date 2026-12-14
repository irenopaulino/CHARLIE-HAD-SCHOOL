# Fase 01 — triagem e catálogo de acontecimentos (P1)
Base: 284afe757f03a3c54aa595eb81da982ed8cf8caa, test. Autoridade: PROTOCOLO-MUDANCA-DE-PARADIGMA.md. Proposta de design, não build, nem playtest. Nenhuma mudança de física, comandos ou main.
 
## Diagnóstico estático
project.godot abre fase_01_expandida.tscn. ROOMS contém 26 salas, 10 machine, 8 fight, 2 puzzle, 1 scan, 1 precision, 1 turbine, 1 free, 1 boss, 1 exit. reset cria 25 portões, enter_room limpa inimigos e projéteis e fecha o portão anterior, finish_room abre o seguinte. advance_stage concentra a progressão em conclusão local. A abertura inclui leitor obrigatório e quatro combates de um especialista cada em sequência. Isso explica estruturalmente a repetição relatada, mas não mede diversão ou duração. As duas salas puzzle têm condição de destruição de relés e porta térmica, não uma inferência comprovada.
 
## Triagem de todos os trechos (ordem real; ID estável do código)
| ID | Trecho | Decisão candidata | Motivo |
|---|---|---|---|
| 0 | Acesso | Ampliar | Entrada livre e superioridade, revelar ameaça |
| 1 | Leitor | Retirar da rota | Seguir marcador é tarefa; manter como acervo |
| 2 | Galeria cinética | Transformar | Integrar perseguição/impactos ao combate |
| 7 | Escudo magnético | Transformar | Especialista em contexto de defesa mista |
| 10 | Curto-circuito | Transformar | Rede de inimigos móvel, sem sala de demonstração |
| 13 | Pátio físico | Transformar | Objetos úteis no combate, não chave única |
| 3 | Transmissão de torque | Opcional | Retomar só se teste de inferência passar |
| 8 | Distribuidor óptico | Transformar | Dedução espacial por pistas e feedback |
| 5 | Corrosão | Ampliar | Travessia vertical por rota alternativa e precisão |
| 4 | Turbina | Transformar | Ameaça ativa e decisão de rota, não procedimento |
| 9 | Colapso em cascata | Ampliar | Mudança persistente de espaço e ameaça |
| 15 | Galeria de demolição | Ampliar | Prazer livre, segredos e consequências |
| 6 | Poço de indução | Opcional | Exploração, rever inferência e execução |
| 11 | Rede de capacitores | Transformar | Problema lógico de distribuição, se pistas justas |
| 16 | Trava térmica | Transformar | Combinação legível dentro de combate |
| 14 | Prensa de forja | Transformar | Confronto com ambiente móvel e cobertura |
| 12 | Subestação em curto | Retirar da rota | Evitar repetição de ativação/desativação |
| 17 | Elevador de contrapesos | Transformar | Equilíbrio físico com inferência real |
| 19 | Posto de segurança | Ampliar | Adversários defendem objetivo, permitem contorno |
| 18 | Compressor alternado | Opcional | Somente se oferecer rota/decisão singular |
| 22 | Mísseis e relés | Transformar | Interceptação de ameaça em curso, não puzzle |
| 20 | Central de contenção | Transformar | Clímax causal; escolhas mudam arena seguinte |
| 21 | Defesa da central | Ampliar | Combate misto com objetivo além de eliminação |
| 23 | Bateria de mísseis | Retirar da rota | Duplicação de relés; reutilizar como ameaça |
| 24 | Colosso | Transformar | Ler ataques, explorar ambiente, combinar repertório |
| 25 | Saída | Preservar | Descompressão e conclusão, mostrar consequências |
 
Nenhuma remoção de código autorizada por esta triagem. Avaliar máquinas individualmente em playtest antes de decidir sua implementação final.
 
## Catálogo de 40 candidatos
Cada entrada identifica acontecimento / decisão / consequência. São alternativas de produção, não 40 portões ou obrigação de inserir todas na primeira fase. Contexto candidato: instalação de contenção robótica em crise, sem fixar narrativa ou arte final.
 
| # | Acontecimento | Decisão e dinâmica | Consequência |
|---|---|---|---|
| 01 | Fuga do hangar | Sair pela abertura ou romper destroços em voo | Rota e cobertura distintas |
| 02 | Patrulha dispersa | Ignorar robôs em retirada ou derrubá-los em sequência | Pressão e liberdade variam |
| 03 | Drone mensageiro | Interceptar antes de alcançar posto ou enfrentar reforços | Alarme muda combate |
| 04 | Emboscada vertical | Romper linha inimiga ou buscar altura protegida | Abre rota superior |
| 05 | Perseguição por túnel | Cortar caminho destrutível ou seguir curva segura | Posição relativa muda |
| 06 | Enxame de interceptadores | Agrupar ameaças ou separar em altitude | Reação em cadeia ou duelo |
| 07 | Colapso de passarela | Cruzar antes da queda ou usar rota sob destroços | Geometria muda |
| 08 | Galeria aberta de destruição | Escolher objetos e sequência de impactos | Descoberta de passagem opcional |
| 09 | Duelo aéreo com elite | Variar altura, ataque e ângulo | Elite abandona cobertura |
| 10 | Comboio de robôs | Interromper transporte de energia ou seguir veículo | Destino e reforços variam |
| 11 | Fábrica de reforços | Enfrentar produção ou interromper alimentação visível | Fluxo de inimigos cessa |
| 12 | Robôs em retirada | Avançar ou cortar retirada antes da reorganização | Composição do próximo encontro muda |
| 13 | Defesa de abrigo | Proteger estrutura de robôs enquanto escapa | Abrigo e rota preservados |
| 14 | Artilharia móvel | Usar estruturas como cobertura ou fechar distância | Campo de fogo muda |
| 15 | Barragem de projéteis | Interceptar no ar ou atravessar vãos seguros | Acesso sem exterminar tudo |
| 16 | Gigante atravessa cenário | Escolher seguir, passar por baixo ou contornar | Gigante altera terreno |
| 17 | Perseguição em poço | Alternar precisão vertical e explosões de velocidade | Escapa antes de confinamento |
| 18 | Inundação corrosiva | Subir por rotas que permanecem abertas | Acesso baixo fica indisponível |
| 19 | Turbina em funcionamento | Observar ciclos ou abrir caminho alternativo | Rota segura distinta |
| 20 | Guindaste desgovernado | Usar carga móvel como escudo ou afastar-se | Cobertura se desloca |
| 21 | Sala de gravidade física | Ler massas e contrapesos para equilibrar plataforma | Acesso por equilíbrio |
| 22 | Rede óptica | Inferir ângulo/oclusão pelas marcas e posicionar refletor | Sinal chega a destino |
| 23 | Distribuição de energia | Deduzir cargas compatíveis por diagrama e capacidades | Circuito estável |
| 24 | Rotas de sustentação | Identificar qual apoio mantém passagem utilizável | Estrutura cai de modo previsível |
| 25 | Arquivo contraditório | Cruzar registros para localizar saída real | Descobre acesso escondido |
| 26 | Mapa fragmentado | Reconstituir conexões espaciais por marcos visíveis | Atalho reconhecido |
| 27 | Dilema de contenção | Preservar máquina instável para obter evidência ou desligá-la | Informação ou segurança |
| 28 | Câmara silenciosa | Explorar vestígios e perceber função anterior | Contexto da aventura |
| 29 | Sinal distante | Desviar voluntariamente para investigar origem | Descoberta, retorno à rota |
| 30 | Laboratório lacrado | Achar entrada alternativa por geometria | Área secreta opcional |
| 31 | Colapso em cadeia | Escolher cobertura e rota durante alteração progressiva | Arena posterior reconfigurada |
| 32 | Prensa e combate | Usar ritmo da máquina para isolar inimigos ou buscar desvio | Ameaças mudam de posição |
| 33 | Campo de destroços | Improvisar cobertura e arremesso entre fragmentos | Linha de visão muda |
| 34 | Rede de escudos | Separar protetores móveis ou atacar outra frente | Formação inimiga perde coesão |
| 35 | Duas ameaças concorrentes | Decidir qual ameaça resolver primeiro, sem resposta prescrita | Segunda ameaça evolui |
| 36 | Ruptura de contenção | Destruir a fonte ou escapar antes de expansão | Próximo espaço muda |
| 37 | Retorno por espaço conhecido | Reconhecer caminho agora alterado pelo próprio combate | Atalho/reinterpretação do cenário |
| 38 | Colosso em movimento | Ler ataques e usar terreno para abrir oportunidades | Mudança de fase do chefe |
| 39 | Clímax de desabamento | Escapar por rotas criadas durante confronto | Consequência física da vitória |
| 40 | Saída contemplativa | Observar ou investigar consequências da crise | Fechamento, antecipação narrativa |
 
## Abertura candidata: 7 acontecimentos, referência ~2 minutos sem timer
1. Hangar aberto: saída da contenção; voo livre e patrulha dispersa (01+02, tratados como um beat).
2. Mensageiro em fuga: objetivo interceptar ou lidar com alarme (03).
3. Emboscada vertical motivada pela segurança (04); não exigir matar todos.
4. Passarela rompe em consequência da crise (07); desvio em altura.
5. Galeria destrutível livre (08), segredo opcional.
6. Arquivo contraditório com pistas ambientais (25), curta dedução sem HUD entregar solução.
7. Gigante cruza o cenário (16), sinaliza ameaça maior e transição ao complexo.
 
As escolhas acima são propostas e não decisões narrativas aprovadas. Verificar domínio integral de habilidades ao longo da fase, não impor uso de todos em cada beat. Se houver dependência de um único poder, justificar pela física e sinalização. Preservar controles e assets atuais.
 
## Próximo gate de implementação
Reconstruir primeiro a abertura, com estado dos acontecimentos separado das condições de portões; reutilizar solver atual e IDs estáveis quando viável. Ações e consequências persistem até checkpoint conforme regras existentes; impedir softlocks, limpar estados em reset, testar ambos modos de dash e controles touch. Validar sem orientação externa, comparar primeira diversão, primeiro tédio, compreensão, variedade, vontade de continuar e FPS. Não publicar candidata como aprovada sem playtest. Não iniciar fase 2. Este documento é apenas triagem estática e catálogo, não demonstra que as situações foram implementadas, que puzzles são válidos ou que a abertura é divertida.
