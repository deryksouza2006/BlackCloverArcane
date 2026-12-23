# Backlog por sprint

Os códigos CA referenciam os [[09 - Testes e Bugs/Prototipo V0.1#Critérios de aceitação propostos|critérios de aceitação]]. O recorte da Sprint 1 segue a autorização de Deryk. A ordem das entregas posteriores é proposta, sem calendário ou estimativas aprovados.

## Sprint 1 — Arena, movimentação e encontro

**Objetivo.** Demonstrar dois combatentes provisórios na mesma arena, com movimento livre e transição para um estado de combate que adquira o adversário automaticamente.

| Ordem | Entrega | Critérios |
| --- | --- | --- |
| S1.1 | Selecionar arena e combatentes provisórios, definir pontos iniciais e registrar como reproduzir a sessão. | CA01 |
| S1.2 | Configurar ações provisórias de movimento e transição com Enhanced Input e verificar teclado, mouse e controle. Depende de S1.1. | CA02, CA03 |
| S1.3 | Integrar estado do encontro, aquisição automática do adversário e câmera dinâmica. Depende de S1.2. | CA03, CA04 |
| S1.4 | Validar aquisição automática, perda de alvo, enquadramento e colisão da câmera. | CA04 |
| S1.5 | Registrar evidências do fluxo no editor e automatizar transição de estado, targeting e movimento relativo ao adversário. | CA01–CA04, início de CA14 |

**Demonstração de saída.** Abrir a arena, mover o jogador com as duas formas de entrada, alternar entre exploração e combate e verificar a aquisição e a perda do alvo. Verificar a aproximação, o afastamento e o deslocamento lateral em combate, o enquadramento da câmera e os primeiros testes automatizados.

## Sprint 2 — Regras de combate e adversário

Depende da arena, da movimentação e da transição da Sprint 1.

| Ordem | Entrega | Critérios |
| --- | --- | --- |
| S2.0 | Definir atributos mínimos de vida e disponibilizar mudanças por eventos. | CA05 |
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

## Refinamento após a Sprint 01

- **Pendente, sem sprint definida.** Refinar a aquisição e a retenção do lock-on e o enquadramento dos dois combatentes, inclusive perto de obstáculos e quinas. Usar a [[09 - Testes e Bugs/Sprint 01 - Arena e Lock-on#Aprovação manual do diretor|avaliação manual da Sprint 01]] como referência.

[[08 - Roadmap/Roadmap|Roadmap]] · [[Indice|Índice do projeto]]
