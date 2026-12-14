# CHARLIE HAD SCHOOL — A Inocência

**Campanha em produção** | Godot 4.5 / Compatibility | PC e mobile/Web

A entrada da campanha é `scenes/fase_01_inocencia.tscn`. A extensão especificada é 675.000 unidades, com oito setores: Casa, Bairro, Floresta, Ferrovia, Fábrica, Profundezas, Complexo e Colosso.

A ordem de produção vigente está refletida em [AGENTS.md](AGENTS.md). As versões e testes anteriores permanecem para proteção contra regressões. Os arquivos históricos não definem a nova fase.

A nova campanha usa serviços de poderes extraídos da base test, streaming por trechos e persistência em checkpoints. A implementação ainda depende da aprovação dos testes e de playtest humano; dados definidos no código não comprovam qualidade, duração ou completude.

## Validação
- Importar o projeto no Godot 4.5.
- Executar todas as suítes históricas do workflow e `tests/inocencia_integration.gd`.
- Executar `tests/inocencia_traversal.gd` para a tentativa integral com controles reais.
- Publicar o Web somente após o gate final e validação de ponta a ponta.

## Controles
Os controles e calibradores históricos foram preservados. No PC: WASD/setas, Shift/Espaço, mouse esquerdo/direito, E e R. No mobile: analógicos, poderes, opções de dash e tela cheia. Nenhum novo botão obrigatório.

