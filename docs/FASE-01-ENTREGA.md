# Plano 04 — Fase 01: A Noite da Ruptura

Candidata de produção para gate integrado, não aprovação humana. Entrada real: scenes/fase_01_definitiva.tscn. A fase anterior permanece somente como fixture histórica de regressão.

## Conteúdo da candidata
- Novo mapa de 19.800 x 2.700 unidades, compartimentos conectados por rotas verticais, contenção física, bifurcações, desvio industrial e exterior.
- Oito momentos: ruptura, caçada, contraofensiva no átrio, forja, arquivos, Colosso, colapso e conclusão.
- Mensageiro com percurso, comandante que controla uma saída, demolição por robô gigante, ameaças em diferentes alturas, consequências do alerta e da escolha de rota.
- Prensa com colisão móvel, estruturas suspensas que caem fisicamente, desvio associado ao alívio de pressão.
- Investigação de quatro depoimentos em dois níveis; exatamente duas afirmações verdadeiras e um suspeito correto. Registros opcionais.
- Colosso aéreo com ataque de investida, rajadas, mísseis, faixa de perigo e destruição de cobertura; sem bloqueio por tipo de poder.
- Fuga com colapso progressivo, cargas suspensas e perseguição exterior.
- Identidades visuais procedurais distintas por setor, sinais de ataque, título não bloqueante, música original sintetizada e variação de intensidade. Arte e áudio ainda sujeitos a refinamento por observação real.
- Engine de poderes e controles reaproveitados em scripts/runtime; sem herança das fases de teste na cena ativa.

## Validação
Auditoria geométrica aproximada em grade de 25 unidades: contenção fechada sem passagem; contenção aberta, rotas superior e inferior, átrio, forja, desvio, dois registros, terminal de dedução, chefe e saída conectados. Isso não é simulação da Godot.
Suite anterior preservada. adventure_integration valida entrada com input real e eventos/checkpoints por fixtures; não equivale a um percurso humano completo. A duração alvo de 10–15 min, diversão, qualidade artística, áudio e desempenho real continuam não comprovados.

Este commit aciona o gate final existente de Godot 4.5, regressões e exportação Web. Não publicar como aprovado antes da conclusão do gate e avaliação do diretor.
