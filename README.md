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
