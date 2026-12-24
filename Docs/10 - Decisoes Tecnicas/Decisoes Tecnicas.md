# Decisões técnicas

## Registro de decisões do GDD V1.0

**Origem.** Diretrizes de Deryk no GDD V1.0. Os motivos abaixo registram a finalidade técnica de cada decisão.

| ID | Estado | Decisão | Motivo |
| --- | --- | --- | --- |
| DT01 | Aprovado | Arquitetura híbrida C++ e Blueprints. | Concentrar regras centrais em código e permitir configuração e integração no editor. |
| DT02 | Aprovado | Arquitetura modular, orientada a dados e comunicação por eventos. | Separar responsabilidades e acomodar diferentes personagens, poderes e estilos. |
| DT03 | Aprovado | Usar o conjunto de tecnologias listado em [[06 - Arquitetura Tecnica/Arquitetura Tecnica#Diretrizes aprovadas|Arquitetura técnica]] e ativá-las conforme a necessidade. | Atender à visão de longo prazo com dependências proporcionais a cada entrega. |
| DT04 | Aprovado | IA inimiga local e operação do jogo offline. | Permitir combate sem dependência de rede ou de APIs de modelos de linguagem. |
| DT05 | Aprovado | Usar dois combatentes provisórios e uma arena para validar a V0.1 com testes automatizados e medição de desempenho. | Obter evidência do ciclo de combate antes de expandir os sistemas. |
| DT06 | Implementação existente | Sistemas da 01/02 estão no módulo MeuProjeto. Fronteiras futuras permanecem na [[06 - Arquitetura Tecnica/Arquitetura Tecnica#Separação de responsabilidades proposta|proposta]]. | Evitar abertura prematura de módulos. Constatação do código na auditoria de 23/12 e registro de 24/12, base 5f7ae4a com fontes locais. |
| DT07 | Pendente | Escolher StateTree ou Behavior Trees para IA. | A decisão depende dos comportamentos e requisitos de depuração do adversário. Consulte PT01 nas [[10 - Decisoes Tecnicas/Requisitos Pendentes#Definições técnicas e de produção|pendências]]. |

## Decisões da Sprint 02

| ID | Estado | Decisão | Motivo |
| --- | --- | --- | --- |
| DT08 | Implementação existente | Cada combatente é dono de ASC e Attribute Set com efeitos instantâneos. Arranjo provisório do protótipo. | Estado local junto ao ator e eventos para apresentação. Evidência histórica em CombatantIntegration. |
| DT09 | Implementação existente | Janelas com uma aplicação por alvo/GUID. | Múltiplas hurtboxes convergem para um contato e nova janela permite novo golpe. Evidência histórica em StrikeWindow. |
| DT10 | Implementação existente | Fórmula provisória potência × ataque × K ÷ (K + defesa), com K configurável e tipos correspondentes. | Mitigação gradual e ajustável. Validação histórica de AttributesAndDamage, parâmetros na [[09 - Testes e Bugs/Sprint 02 - Fundacao de Combate|nota]]. |

DT08 a DT10 foram constatadas no código e mantidas no encerramento da Sprint 02. A classificação registra existência. As fontes foram versionadas em d9b207e8155b38b68553923e6f362b29eb525d8d e as evidências históricas são delimitadas na [[09 - Testes e Bugs/Rastreabilidade V0.1|matriz]].

## Decisões operacionais da Sprint 02.5

| ID | Estado | Decisão e motivo | Origem e rastreabilidade |
| --- | --- | --- | --- |
| DT11 | Requisito aprovado | Sequência 01, 02, 02.5 e 03 a 07, com encerramento das 01/02 e débitos separados. | Deryk, autorização de 24/12/2026, roadmap e S025.1. |
| DT12 | Requisito aprovado | Build convencional preferencial, até duas ações, operação pesada exclusiva e Live Coding estrutural proibido. | Deryk, 24/12, incidentes anteriores, AGENTS e S025.2. |
| DT13 | Requisito aprovado | Estado Atual, contrato independente de fornecedor, recursos exclusivos e checkpoints. | Deryk, 24/12, recuperação de contexto e coordenação, S025.4. |
| DT14 | Implementação existente | Automação PowerShell e recibo fonte/DLL, modos DryRun e relatórios locais. | Escolha de implementação do principal na 02.5, PowerShell 5.1 disponível. Validação leve em S025.3/S025.5. Execução pesada permanece futura. |
| DT15 | Implementação existente | Perfis herdam modelo/esforço, selecionados no contrato por complexidade. | Principal, 24/12, evita parâmetros fixos independentes da tarefa. AGENTS e S025.4. |

## Decisões de infraestrutura pré-Sprint 03 (`PRE03-INFRA`)

| ID | Estado | Decisão e motivo | Origem e rastreabilidade |
| --- | --- | --- | --- |
| DT16 | Implementação existente | Protocolo obrigatório de atualização do Obsidian por tarefa com 6 estados e validação determinística (`validate_task_closure.py`). | `PRE03-INFRA`, 24/12/2026; independência de fornecedor e encerramento verificável. |
| DT17 | Implementação existente | Checkpoints operacionais `Lightweight` por padrão (`Full` sob demanda) e utilitários portáteis Python 3 stdlib para Linux Mint/Windows. | `PRE03-INFRA`, 24/12/2026; evitar cópia desnecessária de binários e suportar revisão fora do Windows. |
| DT18 | Implementação existente | Recibos de build separados por configuração (`Development`/`DebugGame`), preservação de logs/exit code em falha, fingerprint LF com `Config/*.ini` e diagnóstico somente leitura de patches Live Coding. | `PRE03-INFRA`, 24/12/2026; correções da auditoria independente. |

A revisão Windows de PRE03-INFRA uniformizou o fingerprint Python/PowerShell por registros UTF-8 de caminho, NUL, SHA-256 e LF, em ordem ordinal UTF-16. A serialização JSON anterior produzia hashes diferentes para o mesmo projeto. Recibos com fingerprint antigo exigem renovação por build autorizado. O timeout preserva streams e usa código `124`. Evidências e limites em [[09 - Testes e Bugs/PRE03-INFRA - Correcoes de Infraestrutura#Revisão técnica Windows|revisão técnica]].

## Classificação e revisão

Requisito aprovado registra decisão do diretor. Proposta técnica registra desenho em avaliação. Implementação existente identifica código/configuração constatados. Implementação validada exige revisão, ambiente e evidência delimitados. Pendência conserva decisão ou verificação em aberto. Funcionalidade futura segue o roadmap. A classificação Aprovado dos registros originais equivale a requisito aprovado. Detalhes provisórios conservam essa condição no texto.

Uma mudança de decisão atualiza origem, motivo, impacto, responsável e evidência. O [[07 - Agentes IA/Operacao e Colaboracao|contrato]] registra revisor e autorização de integração.

[[Indice|Índice do projeto]]
