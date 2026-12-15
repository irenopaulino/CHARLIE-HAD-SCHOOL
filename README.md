# CHARLIE KILLING ROBOTS

Beat 'em up side-scrolling de ação, combate aéreo, superpoderes, destruição física, exploração e puzzles de raciocínio.

## Sinopse
Charlie é um menino com superpoderes que descobre não ser humano ao mesmo tempo em que passa a ser perseguido por um exército de robôs. Enquanto enfrenta e destrói essas máquinas, descobre pistas sobre sua verdadeira origem e sobre a origem dos próprios robôs. No final, Charlie descobre que sua origem não define quem ele é: o que importa é onde ele deseja estar.

**O jogo é o produto. A mecânica trabalha para o jogo, nunca o contrário.**

## Core loop
Entrar na sala → fechar passagens → derrotar todos os robôs, resolver o puzzle ou cumprir ambas as condições (sala mista) → abrir saída → avançar.

## Desenvolvimento
- [Diretriz mestre vigente](docs/DIRETRIZ-MESTRE.md)
- [Protocolo de produção](docs/PROTOCOLO-MUDANCA-DE-PARADIGMA.md)
- [Instruções para agentes](AGENTS.md)

Branch de trabalho: game-development. Godot 4.5 Compatibility, PC/mobile/Web. Abrir project.godot e executar com F5 para jogar a campanha configurada. Mobile em paisagem, com tela cheia quando o navegador permite.

## Qualidade técnica
[GitHub Actions](https://github.com/irenopaulino/CHARLIE-HAD-SCHOOL/actions) verifica regressões. Resultados técnicos não equivalem a aprovação de diversão ou de desempenho em aparelho real.

A documentação anterior encontra-se em docs/archive exclusivamente como histórico técnico. Suas ordens estão revogadas; não constituem roteiro de produção.

## Campanha oficial
1. Cidade
2. Floresta
3. Dentro da água
4. Bunker subaquático inimigo
5. Planeta de origem

Cena ativa: `scenes/fase_01_inocencia.tscn`. O mapa em desenvolvimento ainda precisa ser adequado integralmente ao cenário urbano da Fase 01. A validação de fixtures históricas não substitui a validação da campanha ativa.
