# Superforça — lapidação de controle e física

Base f7a143d63556943c3766e3902ecd531083d96a08, branch test. Autoridade: AGENTS.md e DIRETRIZ-MESTRE.md §4.4. Preserva aquisição no primeiro toque, retenção ao soltar, toque posterior para largar, sweep posterior para lançar, dash armado para captura e SMASH.

## Auditoria
- Direção de lançamento apagada ao voltar ao centro; momentum lateral desviava a intenção manual.
- Alvos ordenados pela distância de centro, com pouco peso para a direção.
- SMASH detectava robôs pela trajetória carregada, mas paredes eram danificadas apenas pelo dash do jogador.
- Vítimas recém-arremessadas por colisão podiam atualizar ainda no mesmo tick dependendo da ordem do array; módulos retangulares usavam raio circular máximo contra robôs.
- Desgaste de objeto em colisões não era considerado, foco perdido podia deixar gesto de superforça pendente.

## Arquitetura e calibração
Mira de arremesso mantém último sweep deliberado (14 unidades relativas à escala de controle); PC registra mouse durante gesto de E; retorno neutro preserva intenção. Segundo toque sem arraste continua soltando, cancelamento mantém carga. Momentum herdado somente na componente positiva alinhada ao lançamento, sem desviar a direção. Velocidade nominal 18000 u/s, limite 22000, massa e fórmula existentes preservadas; seleção pondera distância de superfície e intenção, mantendo alcance de centro 125 u e bloqueio por paredes.

Aríete: para carga à frente alinhada ao movimento real de Charlie, sweep de translação no subpasso antes de reposicionar carga, extents do objeto, primeira geometria sólida, sem dano por giro estacionário. Dano existente smash_damage conforme massa/velocidade; parede fixa/laser-only interrompe, latches de contato e mapa de paredes já danificadas no tick impedem dano duplicado. Não altera solver do dash vazio, nem força movimento do jogador. Mantém carga e feedback cinemático existente. Paredes resistentes podem exigir novo contato; não cria aura de dano.

Arremessos: módulos retangulares usam extents separados (aproximação AABB expandida); novos projéteis humanos não existem, apenas robôs e objetos. Robôs recém-lançados em cadeia integram voo a partir do próximo tick (snapshot de ativos), e impactos físicos já existentes mantêm impulso/dano/limite de seis contatos por voo/tick. Desgaste gradual de módulos, 12% do dano próprio acumulado, mantendo quebra em impacto rígido. Carcaças pesadas existentes continuam reutilizáveis, sem aumentar limite de destroços. Colosso e magnético permanecem não agarráveis na campanha; proteção térmica intacta.

## Limites
Colisões contínuas contra geometria estática e robôs, não solução geral entre dois módulos simultaneamente em voo. Feedback já aprovado (impacto por material, ondas, áudio, câmera) reaproveitado; sem assets novos ou mudanças estéticas. Testes sintéticos e integração de campanha não substituem playtest mobile, áudio e FPS. Ajustes de pontuação, desgaste e herança longitudinal são experimentais.
