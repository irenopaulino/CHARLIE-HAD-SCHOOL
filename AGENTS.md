# AGENTS.md — CHARLIE HAD SCHOOL

## Leitura obrigatória e autoridade
Antes de qualquer trabalho, ler [docs/DIRETRIZ-MESTRE.md](docs/DIRETRIZ-MESTRE.md). É a diretriz principal de todo desenvolvimento. Ler também os documentos do sistema afetado e verificar código/testes atuais. Em conflito, prevalecem a instrução explícita mais recente do responsável e a diretriz mestre sobre documentos históricos. Não aplicar regras de outros jogos do proprietário.

## Regras inegociáveis
- Gênero: BEAT 'EM UP SIDE-SCROLLING com combate aéreo, superpoderes e destruição física.
- Preservar liberdade, fantasia de poder, controle manual e game feel aprovado. Não adicionar novos poderes/botões, cooldown, estamina, mana, progressão por atributos, mira automática do dash ou hit-stop global obrigatório.
- **Princípio soberano:** o jogo é o produto. Habilidades servem à experiência; não criar fases exclusivas obrigatórias, quotas de uso ou desafios para justificar poderes. Variedade nasce do mundo, dos conflitos e das decisões do jogador.
- Dash sequencial mantém ON/OFF e modo contínuo original; reset de inércia após impacto com inimigo, sem pausa global; paredes não acionam latch. OFF por padrão até decisão do responsável.
- Trabalhar exclusivamente em `game-development`, a partir do HEAD verificado. `main` e `test` são referências preservadas; não modificá-las sem autorização explícita.
- Desenvolver, implementar, lapidar, expandir e finalizar o jogo em marcos de produto. Preservar sistemas aprovados e priorizar a experiência jogável; testes mecânicos são regressões, não objetivos de design.
- Godot 4.5 Compatibility, PC e mobile/Web. Preservar compatibilidade, controles e performance.
- Validar com GitHub Actions e testes existentes; criar testes para comportamento novo. Não afirmar aprovação de testes sem logs; separar teste automatizado de playtest humano. Relatar limitações, riscos, falhas e escolhas.
- Entregar sempre repositório, branch e hash completo juntos. Não alterar diretriz mestre sem aprovação do responsável.

## Documentos
- [Diretriz mestre](docs/DIRETRIZ-MESTRE.md)
- [Dash sequencial](docs/DASH-SEQUENCIAL.md)
- [Laser e level design](docs/LASER-LEVEL-DESIGN.md)
- [Game feel histórico](GAMEFEEL.md)
- [Fase 01 histórica](FASE-01.md)
