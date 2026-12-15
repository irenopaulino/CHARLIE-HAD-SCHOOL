# Passagem de escala, câmera, rig e cenário
- Enquadramento normal usa a altura alfa real do rig em pose neutra. Piso-alvo 95%, deslocamento lateral suavizado pela orientação de voo (34% / 66% da tela em área livre), antecipação limitada por velocidade.
- Corrigido o espelhamento ao inverter voo; mira inativa não decide orientação. Voo comum inclina até 11 graus; dash mantém a pose aprovada.
- Idle com mais oscilação dos membros e do tecido. Vento reage à velocidade com suavização, cache em níveis discretos e preservação da pose completa de dash. A aba/laço existente do chapéu deforma em voo comum.
- Sala inicial redimensionada, plataformas intermediárias rompíveis dividem a altura das arenas, sem reduzir física ou poderes. Não se alterou o comprimento total de 16000.
- Cenário procedural em desenho cartoon de cores planas e contorno escuro, sem grade de laboratório: escola, pátio, bunker, fábrica e segurança; materiais e portões têm leitura própria. Fundo e detalhes não são colisões novas.
- Testes de enquadramento e rig atualizados. Requer validação de Godot, captura real, playtest e aprovação estética.
