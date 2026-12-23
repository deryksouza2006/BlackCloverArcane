# Backlog por sprint

**Proposta de execução da V0.1.** Os códigos CA referenciam os [[09 - Testes e Bugs/Prototipo V0.1#Critérios de aceitação propostos|critérios de aceitação]]. A divisão por sprint é proposta, sem calendário ou estimativas aprovados.

## Sprint 1 — Arena, movimentação e encontro

**Objetivo.** Demonstrar dois combatentes provisórios na mesma arena, com movimento livre e transição para um estado de combate que adquira o adversário automaticamente.

| Ordem | Entrega | Critérios |
| --- | --- | --- |
| S1.1 | Selecionar arena e combatentes provisórios, definir pontos iniciais e registrar como reproduzir a sessão. | CA01 |
| S1.2 | Configurar ações provisórias de movimento e transição com Enhanced Input e verificar teclado, mouse e controle. Depende de S1.1. | CA02, CA03 |
| S1.3 | Integrar estado do encontro, aquisição automática do adversário e câmera dinâmica. Depende de S1.2. | CA03, CA04 |
| S1.4 | Definir atributos mínimos e expor alterações via eventos para a próxima sprint. A configuração depende apenas dos combatentes da S1.1. | CA05 |
| S1.5 | Registrar evidências do fluxo no editor e automatizar transição de estado e limites de vida. Propor o cenário e as condições da medição de desempenho. | CA01–CA05, início de CA14 e CA15 |

**Demonstração de saída.** Abrir a arena, mover o jogador com as duas formas de entrada, alternar entre exploração e combate e verificar a aquisição de alvo e a câmera. Apresentar também a inicialização dos atributos e a execução dos primeiros testes automatizados.

## Sprint 2 — Regras de combate e adversário

Depende da arena, da transição e dos atributos da Sprint 1.

| Ordem | Entrega | Critérios |
| --- | --- | --- |
| S2.1 | Implementar ataque básico e aplicar dano somente em acertos válidos. | CA06 |
| S2.2 | Encadear ataques terrestres com uma janela de entrada. | CA07 |
| S2.3 | Adicionar defesa, esquiva direcional e dash, integrados ao movimento e ao estado de combate. | CA08–CA10 |
| S2.4 | Integrar o adversário local básico com aproximação e ataque. | CA11 |
| S2.5 | Ampliar a automação de combate conforme as regras provisórias da arena. | CA14 |

**Demonstração de saída.** Duelar contra o adversário e reproduzir acerto, erro de alcance, combo, defesa, esquiva e dash.

## Sprint 3 — Ciclo completo e validação

Depende das regras de ataque e defesa e do adversário da Sprint 2.

| Ordem | Entrega | Critérios |
| --- | --- | --- |
| S3.1 | Integrar HUD provisório ao estado dos combatentes e do encontro. | CA12 |
| S3.2 | Resolver vitória ou derrota e permitir reinício na mesma arena. | CA13 |
| S3.3 | Completar testes automatizados, com ênfase no resultado e nos reinícios consecutivos. Revisar as evidências manuais. | CA14 |
| S3.4 | Medir desempenho e registrar configuração, resultados, desvios e gargalos observados. | CA15 |

**Demonstração de saída.** Iniciar, concluir e reiniciar um duelo na mesma arena. Entregar resultados da automação e da medição de desempenho.

[[08 - Roadmap/Roadmap|Roadmap]] · [[Indice|Índice do projeto]]
