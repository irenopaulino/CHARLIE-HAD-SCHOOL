> **DIRETRIZ PRINCIPAL:** [docs/DIRETRIZ-MESTRE.md](docs/DIRETRIZ-MESTRE.md). Gênero: **beat 'em up side-scrolling** de combate aéreo e destruição física. Todos os agentes devem seguir [AGENTS.md](AGENTS.md). As seções de versões anteriores abaixo são registros históricos e podem conter parâmetros superados; a diretriz mestre e o código vigente prevalecem.

# CHARLIE HAD SCHOOL — Fase 01 (V0.3)
Projeto Godot 4.5 / GDScript / Compatibility. A cena inicial é a primeira fase greybox, com voo 360°, propulsão meteórica, laser, raio, superforça, vida, morte e checkpoints.

## Executar
Abra `project.godot` no Godot 4.5, aguarde a importação e pressione F5. Para comparar a mecânica aprovada, abra `scenes/laboratorio.tscn` e pressione F6.

## Controles
PC: WASD/setas para levitar; Shift/Espaço para meteoro; mouse esquerdo laser, direito raio, E agarrar/arremessar, R reiniciar. Mobile: analógicos e botões de poderes da versão aprovada; arraste o botão de poder para mirar. A morte retorna automaticamente ao checkpoint. Reiniciar começa a fase do início. N/+ inimigos funciona apenas no laboratório.

## Documentação e testes
- [FASE-01.md](FASE-01.md): desenho, regras, arquitetura, critérios de teste e limitações.
- [GAMEFEEL.md](GAMEFEEL.md): estudo da versão V0.2.
- `godot --headless --path . --editor --import`
- `godot --headless --path . --script res://tests/smoke.gd`
- `godot --headless --path . --script res://tests/phase_smoke.gd`
- `godot --headless --path . --script res://tests/phase_integration.gd`
- [GitHub Actions — Godot 4.5](https://github.com/irenopaulino/CHARLIE-HAD-SCHOOL/actions/workflows/godot-tests.yml)

Arte, áudio e balanceamento são provisórios; o objetivo é validar o loop completo da fase, não uma campanha final.

---

## Registro da versão original

# CHARLIE HAD SCHOOL — laboratório V0.1 (Godot)

Projeto nativo em GDScript para Godot 4.5, renderizador Compatibility. Sem plugins, dependências externas, HTML ou assets de terceiros. Arte e áudio provisórios. Não é uma conversão por WebView.

## Abrir
1. Descompacte todo o ZIP.
2. No gerenciador do Godot 4.5, clique em Importar e selecione `project.godot`.
3. Abra o projeto, aguarde a importação dos WAV e pressione F6 (cena principal aberta) ou F5 (projeto).

## Controles
PC: WASD/setas = levitação livre; Shift/Espaço = propulsão (use WASD para direção ou mouse se nenhuma direção estiver pressionada); mouse esquerdo = laser contínuo; mouse direito = eletricidade em cadeia; E = agarrar o alvo próximo ou lançar na direção da mira; N = nova onda; R = reiniciar.

Mobile: analógico esquerdo = deslocamento; analógico direito = direção e intensidade da propulsão; LASER/RAIO = segurar para ativar, arrastar para mirar; AGARRAR = capturar/lançar. Use modo paisagem. Os botões aparecem ao detectar toque. Não há mana, estamina, cooldown de jogador ou barra de vida.

## Teste de mecânica
- Fique parado no ar: deve manter a altura. Voe em qualquer direção e solte o controle para frear.
- Acelere atravessando vários robôs: impulso proporcional à velocidade e à massa do alvo; blindados resistem mais a investidas lentas.
- Use laser contra seções de parede; elas não reaparecem entre ondas.
- Use raio em um grupo de robôs: até quatro alvos recebem descarga e ficam temporariamente atordoados.
- Aproxime-se de uma caixa ou robô, pressione E, mire e pressione E novamente para lançar.
- Elimine todos os robôs para chamar automaticamente a próxima onda. Os tiros dos inimigos não ferem o protagonista.

## Estrutura
- `scenes/laboratorio.tscn`: cena principal, HUD em CanvasLayer.
- `scripts/laboratorio.gd`: input, voo, colisões por subpassos, combate, arena, IA, efeitos e parâmetros exportados.
- `scripts/alvo.gd`: dados de quatro classes de inimigos (drone, robô terrestre, blindado, interceptador).
- `scripts/hud.gd`: interface e controles táteis.
- `audio/`: três efeitos sonoros sintéticos originais.
- `tests/smoke.gd`: roteiro automatizado de validação a executar no Godot.

## Limites desta versão
A física é cinemática customizada em GDScript, não uma simulação estrutural com RigidBody2D. Os fragmentos são temporários; não são todos agarráveis. A arte é geométrica. Não há campanha, exportação Android ou Web nem publicação no GitHub. O executável do Godot não estava disponível no ambiente de criação; a execução real, importação e testes dentro da engine ainda precisam ser confirmados. O arquivo de teste é fornecido, não foi executado aqui.

Teste local (após importar): `godot --headless --path . --script res://tests/smoke.gd`.

## Tela cheia no celular / Web
Toque **TELA CHEIA** no canto superior direito do HUD (ou F11 no PC). O botão alterna para **SAIR DA TELA** enquanto a tela cheia estiver ativa. Use o preset `Web` com Canvas Resize Policy = Adaptive; a janela usa stretch aspect expand, sem deformar a imagem. Recomenda-se jogar na horizontal. Reexporte o projeto a partir do commit atualizado. Caso a página seja incorporada em iframe, o host precisa permitir fullscreen (`allowfullscreen` ou `allow="fullscreen"`) e dimensionar o iframe para toda a tela; se a WebView bloquear, abra a URL do jogo diretamente no navegador. A aplicação não pode alterar permissões de um host externo. Testes headless não validam a permissão do navegador físico.

## Experimento de combate V0.4 (test)
- DASH POR IMPACTO: OFF preserva o voo meteórico contínuo. ON mantém direção e intensidade livres durante o voo, para no primeiro robô atingido e espera apenas um novo gesto. Mude a direção (zona de tolerância de aproximadamente 8 graus), a intensidade em 12 pontos percentuais ou retorne o analógico ao centro e relance em qualquer direção, inclusive a mesma. Sem tempo de espera obrigatório, mira automática ou sequência automática de alvos. O relançamento ocorre no primeiro tick de física após o novo comando, com a potência original.
- Projéteis não causam dano durante deslocamento meteórico efetivo acima de 450 u/s. Parado contra obstáculo não protege.
- Laser intercepta primeiro projétil no raio, respeita paredes, segura o comprimento do feixe por 3 frames de física antes de nova interceptação. No voo normal, laser reduz velocidade a 50%; arraste o próprio botão para mirar independentemente do movimento. Dash simultâneo continua permitido.
- Campanha: até dois robôs preparando tiros, intervalo global de 0,22s entre salvas, aviso de 0,35s (0,55s para chefe) e proibição de iniciar/disparar fora da câmera. Mira é fixada no início do aviso. Raio elétrico, vida, danos e ondas preservados. Checkpoint no começo de cada onda, sem cura automática entre ondas; restauração continua com vida cheia.
- Valores iniciais de calibração, não substituem playtest humano mobile.
