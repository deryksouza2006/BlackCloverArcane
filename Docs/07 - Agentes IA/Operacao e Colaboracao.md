# Operação e colaboração

## Protocolo obrigatório de sprint

Aplicação aprovada por Deryk na Sprint 02.5 em 24/12/2026. As regras permanentes ficam no AGENTS.md da raiz.

| Etapa | Registro exigido | Evidência de passagem |
| --- | --- | --- |
| 1. Pré-validação | Branch, base, alterações locais, binário disponível, reserva da engine e pré-requisitos. | Pré-validação e checkpoint quando houver trabalho local. |
| 2. Planejamento | Contrato da tarefa, responsável, escopo, arquivos reservados, dependências e riscos. | Critérios de aceitação observáveis e plano de testes proporcionais. |
| 3. Implementação incremental | Alterações pequenas e verificáveis dentro do escopo aprovado. | Resultado por incremento e falhas encontradas. |
| 4. Checkpoint | Fonte avaliada, estado de arquivos, próxima ação autorizada e evidências. | Cópia verificada ou checkpoint Git autorizado, com handoff atualizado. |
| 5. Validação técnica | Comandos, ambiente, build, testes, revisão e limitações. | Resultados efetivos separados de simulações e histórico. |
| 6. Validação humana | Roteiro, observações e decisão do desenvolvedor. | Aprovação ou reprovação explícita. |
| 7. Encerramento e versionamento | Decisão, débitos transferidos e resumo das alterações. | Commit ou push somente com autorização específica. Encerramento administrativo e evidência técnica têm campos próprios. |

## Contrato de tarefa independente de fornecedor

Use uma linha do [[08 - Roadmap/Backlog por Sprint|backlog]] e este contrato para Codex, Antigravity/Gemini, DeepSeek, Claude ou outro cliente. O consumidor recebe apenas o contexto necessário.

| Campo | Conteúdo obrigatório |
| --- | --- |
| Identificador e objetivo | ID estável e resultado esperado. |
| Responsável exclusivo | Pessoa ou agente que edita os recursos atribuídos. Principal responsável pela integração. |
| Contexto mínimo | Estado Atual, notas e decisões pertinentes. |
| Branch ou worktree | Caminho, branch e commit-base, incluindo alterações locais relevantes. |
| Escopo e arquivos permitidos | Lista explícita, mapas e Blueprints reservados, duração da reserva e dependências. |
| Riscos | Hipóteses de falha, fontes/binários, ciclo de vida, concorrência e pontos de recuperação aplicáveis. |
| Aceitação e testes | Resultado observável, testes exigidos e limites da autorização de execução. |
| Modelo e esforço | Seleção efetiva por complexidade e cliente, incluindo motivo de eventual escalada. |
| Evidências | Comando, revisão ou hashes, ambiente, data, resultado e código de saída. |
| Handoff | Último checkpoint, arquivos tocados, falhas, próxima ação autorizada e bloqueios. |
| Revisão humana | Revisor, resultado e autorização específica de integração/versionamento. |

## Contexto entre sessões

[[00 - Visao Geral/Visao Geral|Visão Geral]] cumpre o papel de PROJECT_CONTEXT. [[00 - Visao Geral/Estado Atual|Estado Atual]] centraliza CURRENT_STATE e HANDOFF. O backlog cumpre TASKS. O AGENTS contém regras permanentes. Essa distribuição evita cópias paralelas do mesmo estado.

Uma sessão começa por Estado Atual e tarefa atribuída, consulta decisões aplicáveis e confere o Git. Durante a tarefa, use saídas resumidas e busca por seção. Descubra as ferramentas MCP necessárias e retenha a descoberta durante a sessão. Atualize o checkpoint antes de troca de agente ou interrupção.

## Concorrência e sincronização

Cada tarefa de edição usa branch/worktree própria quando houver trabalho paralelo. Há um único proprietário por arquivo, mapa ou Blueprint. O responsável pela engine fica registrado em Estado Atual. Builds e execuções externas pesadas são serializados. A reserva entre máquinas precisa ser coordenada pelo responsável humano, pois o arquivo de lock local cobre somente uma cópia de trabalho.

Windows é a estação Unreal principal. Linux Mint pode apoiar revisão, notas e scripts portáteis, conforme as ferramentas disponíveis. A integração retorna ao ambiente Windows aprovado. Adaptadores de cada cliente ficam locais e consomem o mesmo contrato.

O vault sincronizado deve indicar branch e base. Só um responsável edita cada nota de tarefa. Uma worktree auxiliar mantém suas alterações de documentação na própria branch até integração coordenada, evitando misturá-las ao vault sincronizado de outra branch. Git registra código, assets e documentos versionados. Syncthing distribui as notas e mantém histórico local. Configurações de fornecedor e credenciais permanecem locais. O MCP usa acesso privado.

## Recuperação focada de crash

1. Suspenda novas operações pesadas e registre processo, horário, mapa e última ação. Preserve arquivos locais com checkpoint antes de editar ou recuperar.
2. Leia o relatório fatal e o trecho pertinente do log. Consulte Autosaves/Backup somente para os recursos afetados. Compare cópias e hashes antes de restaurar.
3. Compare os arquivos modificados e as dependências envolvidas com o último checkpoint. Classifique a causa como confirmada, provável ou inconclusiva.
4. Confira fonte/binário e possíveis patches de Live Coding. Para mudança estrutural, salve, feche o editor e faça build convencional autorizado.
5. Corrija apenas a causa identificada e execute testes proporcionais, incluindo encerramento se timers, delegates ou componentes estiverem envolvidos.
6. Registre recuperação, evidência, limitações e próxima ação. Restauração destrutiva ou conflito entre cópias exige autorização. A investigação se expande quando a evidência indicar impacto além dos arquivos afetados.

## Métricas e relatórios

O coletor usa registros incrementais do Codex CLI 0.179.0 confirmados localmente. Deduplica por response_id, conserva a atualização mais recente e ignora acumuladores de turno/sessão. Campos ausentes permanecem nulos. task_complete representa encerramento registrado pelo cliente, enquanto a aprovação humana é registrada no contrato. Quantidade de task_started descreve tentativas registradas de turno. Resultado final da tarefa, retrabalho e tentativas de build exigem registros próprios.

Selecione explicitamente arquivos e, quando necessário, TurnId. O rótulo TaskId associa a amostra escolhida à tarefa e precisa ser conferido pelo responsável. Duração só é publicada quando duration_ms existe no evento de conclusão. Os dados publicados incluem modelo, esforço, tokens, eventos de falha e tentativas disponíveis. Tokens não representam custo monetário do plano Plus.

Os relatórios usam uma lista permitida de campos e descartam mensagens, raciocínio textual, argumentos de ferramentas e credenciais. Guarde saídas brutas em Saved. Um resumo destinado ao Git passa por revisão humana de privacidade. Os formatos locais podem mudar com a versão do cliente. Consulte [[07 - Agentes IA/Agentes IA|Agentes IA]] e `Scripts/README.md` para os comandos.

[[Indice|Índice]]
