# AGENTS.md — CHARLIE HAD SCHOOL

## Leitura obrigatória e autoridade
Antes de qualquer trabalho, ler [docs/DIRETRIZ-MESTRE.md](docs/DIRETRIZ-MESTRE.md). É a diretriz principal de todo desenvolvimento. Ler também os documentos do sistema afetado e verificar código/testes atuais. Em conflito, prevalecem a instrução explícita mais recente do responsável e a diretriz mestre sobre documentos históricos. Não aplicar regras de outros jogos do proprietário.

## Regras inegociáveis
- Gênero: BEAT 'EM UP SIDE-SCROLLING com combate aéreo, superpoderes e destruição física.
- Preservar liberdade, fantasia de poder, controle manual e game feel aprovado. Não adicionar novos poderes/botões, cooldown, estamina, mana, progressão por atributos, mira automática do dash ou hit-stop global obrigatório.
- **Domínio obrigatório de todas as habilidades / antimonotonia:** toda a campanha deve exigir aprendizado e uso efetivo de dash, laser, raio elétrico, superforça e levitação, com combinações necessárias em momentos pontuais. Nenhum poder sozinho pode resolver o jogo inteiro. Level design, inimigos, arenas, obstáculos e chefes são fiéis da balança: freiam estratégias dominantes por propriedades legíveis e recompensam as demais. Cada habilidade deve ter uma fase inteira de protagonismo exclusivo como solução de combate/desafio principal, além de momentos próprios nas fases mistas. Não confundir liberdade de comando com liberdade de ignorar o aprendizado. Aplicar os critérios obrigatórios de DIRETRIZ-MESTRE.md §1.1 antes de aprovar qualquer conteúdo; não criar bloqueios arbitrários de controles, mana ou cooldown.
- Dash sequencial mantém ON/OFF e modo contínuo original; reset de inércia após impacto com inimigo, sem pausa global; paredes não acionam latch. OFF por padrão até decisão do responsável.
- Trabalhar na branch test a partir do HEAD verificado. Somente main e test; não criar branches. Não modificar main sem autorização explícita.
- Alterar somente o pacote solicitado. Não interpretar o roadmap como autorização para executar todas as propostas. Prioridades: controle → interações dos poderes → inimigos → game feel → core loop/chefes → validação e feature freeze.
- Godot 4.5 Compatibility, PC e mobile/Web. Preservar compatibilidade, controles e performance.
- Validar com GitHub Actions e testes existentes; criar testes para comportamento novo. Não afirmar aprovação de testes sem logs; separar teste automatizado de playtest humano. Relatar limitações, riscos, falhas e escolhas.
- Entregar sempre repositório, branch e hash completo juntos. Não alterar diretriz mestre sem aprovação do responsável.

## Documentos
- [Diretriz mestre](docs/DIRETRIZ-MESTRE.md)
- [Dash sequencial](docs/DASH-SEQUENCIAL.md)
- [Laser e level design](docs/LASER-LEVEL-DESIGN.md)
- [Game feel histórico](GAMEFEEL.md)
- [Fase 01 histórica](FASE-01.md)
