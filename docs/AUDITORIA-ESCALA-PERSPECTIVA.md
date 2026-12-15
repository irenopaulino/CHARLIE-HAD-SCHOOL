# Perspectiva e escala — revisão de produção
## Referências técnicas
- Godot 4.5, 2D Parallax: https://docs.godotengine.org/en/4.5/tutorials/2d/2d_parallax.html — fatores em X/Y, repetição precisa e atenção ao zoom.
- Odd Bug Studio / Tails of Iron: https://unity.com/how-to/use-2d-lights-unity-set-mood — assets separados em profundidade e iluminação por plano. Não usar seus assets.
- Moon Studios / Ori: https://mcvuk.com/development-news/unity-focus-making-ori-and-the-blind-forest/ — composição de níveis, arte pintada, streaming e orçamento de desempenho.
- Itay Keren / GDC 2015: https://gdcvault.com/play/1022244/Scroll-Back-The-Theory-and — câmera adequada à mecânica, não cópia de uma câmera de plataforma horizontal.
## Regras adotadas
Charlie neutro = 1,30 m como convenção de produção (não altura narrativa confirmada). Rig medido em runtime; geometria de nível nominal 44 unidades de altura. Preservar 17% de altura de tela, os presets e a câmera de voo. Não ampliar arquitetura por largura de viewport. Escala uniforme nos eixos. Uma porta no plano próximo é usada como régua; os fatores de deslocamento e o tamanho aparente são separados, com fundos menores e contraste reduzido. O céu é a única placa ajustada para cobrir a tela.
- Casa: porta 2,05 m; bairro: garagem 2,30 m; floresta: segmento visível de árvore 4,80 m; ferrovia: sinal 3,80 m; fábrica: portão 3,50 m; profundezas: porta 2,10 m; complexo: porta 2,40 m; Colosso: porta de serviço 2,10 m. Medidas em pixels aproximadas dos recortes.
- O plano próximo usa altura de referência do atlas, centro da câmera, baseline do terreno e deslocamento em Y. Objetos físicos usam o topo do slab real; a arte de fundo não segue plataformas móveis nem altera colisões.
- Quarto: 220×104 unidades, aproximadamente 6,5×3,1 m; janela livre 48 unidades para colisão de 30. Mobília, vigia, sinal e início da perseguição ajustados. Bairro: alturas 100–157 unidades, porta 70, postes 150. Árvores físicas: 145–225 unidades (4,3–6,6 m, sem contar folhagem), troncos 18. Instalações e chefes monumentais por design; puzzles especiais não foram redimensionados.
## Gate
O teste de GDScript cobre atlas, proporção, tamanho independente da largura da tela, cobertura do céu e transição. Não executado aqui: Godot não instalado. Também precisa de avaliação real da saída da janela, colisão, câmera, voo extremo, emendas e desempenho. As pranchas recortadas têm perspectiva pintada e alfa aproximado; não são ainda assets semânticos totalmente isolados. Não alegar acabamento final sem capturas e playtest.
