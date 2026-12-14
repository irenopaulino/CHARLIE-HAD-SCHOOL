# Inteligência individual — ecologia 02
Base 7273a78fb3eb03781d56cf1b739400808cfac74c; DIRETRIZ-MESTRE §1.1 e ECOLOGIA-COMBATE.md. Escopo: IA dos inimigos existentes na Fase 01; laboratório, poderes e arte base intactos. Não redesenhar Colosso nem acrescentar famílias ainda.

## Arquitetura
Perfil por papel e família, separado das regras de dano. Ciclo: reposicionar → esperar slot → sinalizar direção e dispersão → executar → recuperar. Fila por maior espera elegível, dois windups simultâneos, intervalo global existente 0,22 s, limite de projéteis existente. Visibilidade nas duas molduras, alcance e linha de visão necessários até disparo. Atordoamento, agarrão, arremesso e pausa local cancelam a preparação. Mira é congelada no início da preparação. Estado transitório reinicia em checkpoint, propriedades do alvo permanecem. Sem ataques novos de contato ou teleporte.
## Perfis
| Família | Movimento | Ataque | Contrapeso / oportunidade |
|---|---|---|---|
| Drone | órbita e separação suave | tiro direto | alvo livre, cadeia elétrica e destruição |
| Terrestre | mantém ~145 u horizontal, recua se perto | dois tiros em leque curto | pressiona chão, favorece aproximação e agarrão |
| Interceptador | antecipa movimento atual e corta lateralmente | tiro rápido com antecipação limitada a 95 u | desafia voo previsível, abre janela para dash/raio |
| Pesado | mantém ~210 u, firma posição na preparação | dois tiros em leque | massa favorece superforça |
| Cinético | aproximação direta, mantém alvo acessível | tiro curto direto | exige dash, sem evasão infinita |
| Magnético | posiciona-se à frente do voo | tiro direto | reflexão existente, exige laser |
| Blindado | distância média, firma posição | leque mais aberto, aviso longo | raio obrigatório |
| Guarda | aproximação lenta, ainda mais lento aberto | tiro direto | laser abre, arremesso conclui |
| Colosso | perseguição original | leque de três original | chefe definitivo pendente |
Lançador fixo preservado. Não se cria proteção mútua artificial, novos HP ou imunidades. Os parâmetros de movimento, dispersão, velocidade de projéteis e recuperação são calibração experimental de IA; dois tiros podem elevar pressão, testar no aparelho. Dano individual pesado 5 por tiro (antes 7 único), terrestre 4 por tiro. Sinais de leque reutilizam desenho existente, não são arte final. Separação limitada a 45 u/s; busca local O(n²) só para drones/interceptadores de mesma arena; medir FPS no aparelho. Testes verificam perfis, comportamento, scheduler e regressão da fase inteira; não provam aprovação humana, nem dificuldade ideal.
