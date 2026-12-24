# Rastreabilidade V0.1

## Critérios e entregas

Estado em 24/12/2026. Sprints 01 e 02 encerradas por decisão do desenvolvedor. Evidências abaixo descrevem execuções anteriores. Os [[09 - Testes e Bugs/Prototipo V0.1#Critérios de aceitação propostos|critérios CA]] mantêm o escopo. O [[08 - Roadmap/Backlog por Sprint|backlog]] atribui entregas futuras.

| ID | Entrega | Implementação ou previsão | Evidência e estado |
| --- | --- | --- | --- |
| CA01 | Arena e combatentes | S1.1, L_ArcaneSprint01 e variante 02 | Sprint 01 em 5f7ae4a, carregamento histórico. |
| CA02 | Movimento e entrada | S1.2, AArcanePrototypeCharacter e template | PIE histórico e aprovação humana da 01. |
| CA03 | Exploração/combate | S1.2, ToggleCombatMode e evento de estado | EncounterAndLockOn e PIE históricos. |
| CA04 | Câmera/lock-on | S1.3, AArcanePrototypeCharacter | Automação e validação humana históricas, TD01 transferido. |
| CA05 | Atributos | S2.1/S2.3, Attribute Set e efeitos | AttributesAndDamage e CombatantIntegration históricos. |
| CA06 | Acerto básico | S2.2/S2.3, StrikeComponent e Hurtbox | StrikeWindow e CombatantIntegration históricos. Animação na 03. |
| CA07 | Combo terrestre | S3.2 | Funcionalidade futura. |
| CA08 | Defesa | S4.1 | Funcionalidade futura. |
| CA09 | Esquiva | S4.2 | Funcionalidade futura. |
| CA10 | Dash | S4.2 | Funcionalidade futura. |
| CA11 | Adversário básico | S5.1/S5.2 | Futuro, PT01 pendente. |
| CA12 | HUD provisório | S6.1 | Futuro. Feedback de depuração da 02 permanece documentado. |
| CA13 | Resultado e reinício | Derrota na 02, ciclo completo em S6.2 | Derrota única histórica. Reinício de duelo dentro da sessão é futuro. |
| CA14 | Automação | Quatro testes atuais, ampliação nas 03 a 07 | Suíte histórica com 4 Success e saída 0. Cobertura futura planejada. |
| CA15 | Desempenho | S7.2 e PT04 | Captura histórica abaixo da meta, TD02 transferido. |

## Sprint 02 e requisitos específicos

DT08 a DT10 identificam decisões provisórias implementadas. A implementação está no commit d9b207e8155b38b68553923e6f362b29eb525d8d, sobre a base 5f7ae4a. Fingerprint e binários em [[00 - Visao Geral/Estado Atual|Estado Atual]]. O commit registra as fontes avaliadas anteriormente, sem atribuir nova execução aos testes históricos.

| Aceitação | Fonte existente | Teste ou evidência histórica |
| --- | --- | --- |
| Oito atributos e defaults configuráveis | `Source/MeuProjeto/Arcane/ArcaneCombatAttributes.h` e `Source/MeuProjeto/Arcane/ArcaneCombatEffects.cpp` | Combat.AttributesAndDamage verifica defaults e máximos customizados. |
| Limites e notificações | `Source/MeuProjeto/Arcane/ArcaneCombatAttributes.cpp` | Redução de máximos, recursos limitados e notificação de vida. Demais eventos expostos em C++. |
| Dano físico/mágico e defesas correspondentes | `Source/MeuProjeto/Arcane/ArcaneCombatEffects.cpp` | Físico 200/25 produz 160, mágico 80/100 produz 40. |
| Potência nula, negativa, não finita e autoacerto | FArcaneCombatEffects::ApplyDamage | AttributesAndDamage. Proteções de escala e enum têm cobertura adicional em TD04. |
| Origem, caixa, alcance, janela e execução | `Source/MeuProjeto/Arcane/ArcaneStrikeComponent.h` | StrikeWindow verifica GUID distinto, janela ativa e expiração. |
| Autoacerto, duplicação e novo golpe | `Source/MeuProjeto/Arcane/ArcaneStrikeComponent.cpp` | StrikeWindow verifica múltiplas hurtboxes/amostras e nova execução. |
| Alcance e hurtbox real | Detector e personagem | CombatantIntegration verifica 900 cm sem dano e 120 cm com aplicação única. |
| Derrota única e bloqueio posterior | Attribute Set e resolvedor | AttributesAndDamage e PIE históricos. |
| GAS nos dois personagens | `Source/MeuProjeto/Arcane/ArcaneSprint02Character.cpp` | CombatantIntegration nativo e integração Blueprint histórica. |
| F/G/H e controle | Personagem e IMC_ArcaneSprint02 | Entrada injetada/PIE históricos. Periférico físico da 02 em TD05. |
| Regressão de encontro/lock-on | `Source/MeuProjeto/Arcane/ArcanePrototypeTests.cpp` | EncounterAndLockOn em 5f7ae4a e suíte histórica. |

Testes adicionais em `Source/MeuProjeto/Arcane/ArcaneCombatAttributeTests.cpp` e `Source/MeuProjeto/Arcane/ArcaneStrikeTests.cpp`. O integrado invoca o detector diretamente em mundo transitório. Enhanced Input, compilação e persistência Blueprint têm evidências históricas separadas.

## Evidências locais e preservação

| Artefato | Revisão e resultado |
| --- | --- |
| Saved/Logs/Sprint02-Recovery-Automation-Final.log | Cópia isolada antes do ajuste posterior de EndPlay, 4 Success e status 0. |
| Saved/Logs/Sprint02-Main-Conventional.log | Build principal anterior ao ajuste, Result Succeeded. |
| Saved/Logs/Sprint02-Teardown-Conventional.log | Cópia isolada compilou componente e vinculou DLL após ajuste, Result Succeeded. |
| Saved/Logs/MeuProjeto.log, UTC 24/12 às 02h23 | Editor com patch de corpo de método, quatro Success após correção. |
| Saved/Logs/Sprint02-1080p.log e CSV | Cópia com correção, saída 0. Métricas históricas na nota da 02. |

Os artefatos estão em Saved, fora do Git. Este resumo preserva identidade e limites. Logs rotativos exigem cópia em checkpoint antes de nova execução. Validações futuras geram recibos/sumários próprios e resumo no contrato.

[[09 - Testes e Bugs/Testes e Bugs|Testes e débitos]] · [[Indice|Índice]]
