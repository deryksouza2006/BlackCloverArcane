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
| DT06 | Proposta | Começar no módulo existente, com as fronteiras e o fluxo descritos na [[06 - Arquitetura Tecnica/Arquitetura Tecnica#Separação de responsabilidades proposta|arquitetura proposta]]. | Definir contratos entre sistemas antes de decidir uma eventual divisão em módulos de compilação. |
| DT07 | Pendente | Escolher StateTree ou Behavior Trees para IA. | A decisão depende dos comportamentos e requisitos de depuração do adversário. Consulte PT01 nas [[10 - Decisoes Tecnicas/Requisitos Pendentes#Definições técnicas e de produção|pendências]]. |

[[Indice|Índice do projeto]]
