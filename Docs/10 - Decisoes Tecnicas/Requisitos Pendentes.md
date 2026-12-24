# Registro de requisitos pendentes

## Decisões de Deryk

| ID | Decisão aberta | Quando é necessária |
| --- | --- | --- |
| PD01 | Aprovar o mapeamento definitivo de teclado, mouse e controle. | Antes de fechar as configurações padrão e a interface de remapeamento. A V0.1 usa comandos provisórios. |
| PD02 | Aprovar detalhes narrativos, trama, arcos e capítulos da campanha. | Antes da produção do conteúdo correspondente. |
| PD03 | Aprovar elenco, nomes de personagens e nomes definitivos do universo. | Antes de comprometer arte, diálogos ou localização definitivos. |
| PD04 | Aprovar poderes específicos, afinidades por personagem e condições de suas transformações. | Antes de criar conjuntos de habilidades definitivos. |

## Definições técnicas e de produção

| ID | Decisão aberta | Responsável proposto e momento |
| --- | --- | --- |
| PT01 | Escolher entre StateTree e Behavior Trees, com justificativa de edição, depuração e adequação. | Engenharia, antes da integração da IA na Sprint 05. |
| PT02 | Atendido. Quinn, Manny, arenas e controles provisórios definidos. Mapeamento definitivo continua em PD01. | Evidências históricas nas notas das Sprints 01 e 02. |
| PT03 | Parcialmente atendido. Atributos, fórmula e alcance estão na nota da 02. Definir janelas de combo na 03 e regras de defesa/esquiva/dash na 04. | Engenharia e design nas respectivas tarefas futuras. |
| PT04 | Definir build, preset, duração, hardware e limiar da validação de desempenho da V0.1. A captura histórica preserva suas condições. | Engenharia e QA, antes da captura da Sprint 07. |
| PT05 | Definir datas, duração, responsáveis e capacidade de cada sprint. | Direção, ao autorizar a execução. O backlog já propõe a ordem por dependência. |

## Débitos técnicos e pré-requisitos operacionais

Registro de 24/12/2026. Sprints 01 e 02 permanecem encerradas. Esses itens têm acompanhamento próprio.

| ID | Tipo e situação | Responsável e momento | Evidência ou aceitação |
| --- | --- | --- | --- |
| OP01 | Pré-requisito operacional antes da Sprint 03. DLL principal anterior à correção de EndPlay e recibos a renovar devido ao novo formato de fingerprint. | Engenharia, mediante autorização própria, antes da implementação da Sprint 03. | Build convencional do projeto principal com editor fechado, recibo Development renovado e correspondência fonte/DLL, seguido de testes pertinentes. Recibos anteriores precisam de renovação, inclusive DebugGame quando utilizado. Evidências anteriores em PRE03-INFRA e estado operacional em Estado Atual. |
| TD01 | Refinamento de lock-on e enquadramento. | Engenharia/design, Sprint 07. | Partir da avaliação humana da 01, definir cenário/critério mensurável no contrato. |
| TD02 | Captura histórica abaixo de 60 FPS e pico sem causa isolada. | Engenharia/QA, Sprint 07 e PT04. | Reproduzir com condições controladas e registrar amostra completa. Investigação adiada nesta etapa. |
| TD03 | Contrato de prontidão inicial do GAS. | Engenharia, antes de integrar consumidores dependentes dessa prontidão. | Resolver leitura durante Blueprint BeginPlay, documentar sinal/ordem e testar o consumidor. |
| TD04 | Cobertura adicional de obstrução, teardown, enum/escala inválidos e integração de bindings Blueprint. | Engenharia/QA, nas tarefas que alterarem esses recursos. | Testes direcionados ao risco, preservando verificações existentes. |
| TD05 | Ausência de evidência física da Sprint 02. | Desenvolvedor, nas próximas validações humanas de controles. | Roteiro executado com teclado/mouse e controle real, com resultado identificado. |

O registro de [[09 - Testes e Bugs/Sprint 02 - Fundacao de Combate|Sprint 02]] preserva resultados anteriores. O [[00 - Visao Geral/Estado Atual|checkpoint atual]] informa binários e próxima ação. O [[08 - Roadmap/Roadmap|roadmap]] substitui o cronograma inicial de três sprints.

[[01 - Game Design/Game Design|GDD oficial V1.0]] · [[10 - Decisoes Tecnicas/Decisoes Tecnicas|Registro de decisões técnicas]] · [[Indice|Índice do projeto]]
