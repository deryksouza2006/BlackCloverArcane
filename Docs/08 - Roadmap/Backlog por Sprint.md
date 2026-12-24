# Backlog por sprint

Sequência aprovada por Deryk em 24/12/2026. CA referencia [[09 - Testes e Bugs/Prototipo V0.1#Critérios de aceitação propostos|critérios do protótipo]]. A [[09 - Testes e Bugs/Rastreabilidade V0.1|matriz]] liga implementação e evidência. Cada atribuição utiliza o [[07 - Agentes IA/Operacao e Colaboracao#Contrato neutro de tarefa (multi-IA)|contrato obrigatório]].

## Sprint 01 — Arena, movimentação, câmera e lock-on

Encerrada, commit-base 5f7ae4a. Integração histórica pelo agente principal e aprovação de Deryk. Arquivos ArcanePrototype* e Content/Arcane/{Blueprints,Input,Maps}. Dependência histórica foi o template. Evidências em [[09 - Testes e Bugs/Sprint 01 - Arena e Lock-on|Sprint 01]].

| ID | Entrega | Aceitação |
| --- | --- | --- |
| S1.1 | Arena e combatentes | CA01. |
| S1.2 | Entrada, movimento e transição | CA02, CA03. |
| S1.3 | Câmera, seleção e perda de alvo | CA04. |
| S1.4 | Validar aquisição/perda, enquadramento e colisão | CA04. |
| S1.5 | Evidências e regressão | CA01 a CA04, início de CA14. |

## Sprint 02 — Atributos, GAS, hitboxes e dano

Encerrada por decisão do desenvolvedor. Fontes, sete assets e configuração GAS versionados em d9b207e8155b38b68553923e6f362b29eb525d8d. Integração histórica pelo principal, dependente da Sprint 01. Riscos e débitos transferidos em [[10 - Decisoes Tecnicas/Requisitos Pendentes#Débitos técnicos e pré-requisitos operacionais|pendências]].

| ID | Entrega | Aceitação e evidência histórica |
| --- | --- | --- |
| S2.1 | Oito atributos e eventos GAS | CA05, AttributesAndDamage. |
| S2.2 | Janela de golpe e hurtboxes | CA06, StrikeWindow. |
| S2.3 | Dano físico/mágico, mitigação e derrota | CA05, CA06, parte de CA13, AttributesAndDamage. |
| S2.4 | Personagens e entrada | CA14, CombatantIntegration, EncounterAndLockOn e PIE. |

Os arquivos e requisitos específicos estão na [[09 - Testes e Bugs/Rastreabilidade V0.1#Sprint 02 e requisitos específicos|matriz da Sprint 02]].

## Sprint 02.5 — Infraestrutura e produtividade

Responsável exclusivo nesta execução é o agente principal, com revisão de Deryk. Reserva abrange AGENTS.md, README.md, .codex/agents, .gitignore, .rgignore, Scripts e notas atribuídas em Docs. A engine fica sem proprietário de edição nesta etapa. Dependência é a auditoria aprovada de 72/100 e o estado local preservado. Riscos são perder histórico, confundir validação antiga/atual e coletar conteúdo privado.

Sprint encerrada por decisão de Deryk em 24/12/2026. Estado operacional e integração à `main` ficam centralizados em [[00 - Visao Geral/Estado Atual|Estado Atual]].

| ID | Objetivo | Aceitação |
| --- | --- | --- |
| S025.1 | Estado e planejamento | Sprints 01/02 encerradas, sequência até 07 coerente e pré-requisito da 03 explícito. |
| S025.2 | Contratos e operação | Ciclo de vida documentado e protocolo de sete etapas. |
| S025.3 | Automação | Parâmetros, códigos de saída, falhas tratadas e simulação dos comandos pesados. |
| S025.4 | Contexto e multi-IA | Estado Atual, handoff, reservas, seleção de modelo e privacidade definidos. |
| S025.5 | Validação | Links, perfis, rastreabilidade, fixtures, métricas e preservação, conforme [[09 - Testes e Bugs/Sprint 02.5 - Infraestrutura|registro]]. |

## Sprint 03 — Ataques animados e combos terrestres

Futura, aguardando autorização. Responsável e arquivos serão definidos no contrato antes da execução. Depende da fundação de acertos e do build indicado em Estado Atual. Riscos são sincronização de animação, janela e dano duplicado.

| ID | Objetivo | Aceitação planejada |
| --- | --- | --- |
| S3.1 | Ataque animado provisório | CA06, janela acompanha a ação e permite erro por alcance. |
| S3.2 | Combo terrestre | CA07, dois golpes encadeados e interrupção fora da janela. |
| S3.3 | Automação e validação humana | CA14, encadeamento/interrupção e regressões pertinentes. |

## Sprint 04 — Defesa, esquiva e dash

Futura. Contrato definirá responsável e arquivos. Depende de ataques testáveis. Riscos são conflito de estados, deslocamento e janelas.

| ID | Objetivo | Aceitação planejada |
| --- | --- | --- |
| S4.1 | Defesa configurável | CA08, regra provisória registrada e mitigação observável. |
| S4.2 | Esquiva e dash | CA09, CA10, direção, duração e retorno do controle. |
| S4.3 | Regressão | CA14. |

## Sprint 05 — Inteligência artificial do adversário

Futura. Contrato definirá responsável e arquivos. Depende de ações básicas e PT01. Riscos são decisões incompatíveis com estados e validação offline insuficiente.

| ID | Objetivo | Aceitação planejada |
| --- | --- | --- |
| S5.1 | Escolher e integrar IA local | DT07/PT01, justificativa de edição e depuração. |
| S5.2 | Aproximar e atacar | CA11, ações compartilhadas e operação offline. |
| S5.3 | Validação | CA14 e roteiro humano. |

## Sprint 06 — HUD e finalização das batalhas

Futura. Contrato definirá responsável e arquivos. Depende de atributos, ações e adversário. Riscos são inscrições duplicadas em eventos e estado residual.

| ID | Objetivo | Aceitação planejada |
| --- | --- | --- |
| S6.1 | HUD provisório | CA12, vida e lock-on acompanham eventos/reinícios. |
| S6.2 | Resultado e reinício | CA13, resultado único e dois reinícios consecutivos. |
| S6.3 | Automação | CA14, resultado e limpeza. |

## Sprint 07 — Integração, testes e otimização

Futura. Contrato definirá responsável e arquivos. Depende das entregas anteriores e PT04. Riscos são cobertura incompleta e contenção de recursos.

| ID | Objetivo | Aceitação planejada |
| --- | --- | --- |
| S7.1 | Integrar o duelo V0.1 | CA01 a CA14, evidências e revisão humana. |
| S7.2 | Desempenho | CA15, condições reproduzíveis e investigação do débito histórico. |
| S7.3 | Regressões e estabilidade | CA14 e decisão do diretor. |

## Refinamento após a Sprint 01

Débito transferido para consideração na Sprint 07. Refinar lock-on e enquadramento perto de obstáculos. A [[09 - Testes e Bugs/Sprint 01 - Arena e Lock-on#Aprovação manual do diretor|avaliação de 8,4/10]] é referência histórica. O contrato definirá critérios mensuráveis antes das alterações.

[[08 - Roadmap/Roadmap|Roadmap]] · [[00 - Visao Geral/Estado Atual|Estado Atual]]
