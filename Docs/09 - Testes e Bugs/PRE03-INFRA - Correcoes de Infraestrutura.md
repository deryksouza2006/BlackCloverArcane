# PRE03-INFRA — Correções de infraestrutura pré-Sprint 03

| Campo | Valor |
| --- | --- |
| Identificador | `PRE03-INFRA` |
| Objetivo | Corrigir falhas de automação identificadas na auditoria independente, centralizar estado mutável em `Estado Atual`, instituir protocolo obrigatório de atualização do Obsidian, checkpoints leves e validação determinística de encerramento. |
| Sprint relacionada | Pré-Sprint 03 (Sprints 01, 02 e 02.5 permanecem encerradas) |
| Agente responsável | Implementação Antigravity/Gemini Helium. Revisão e correções Windows por Codex. |
| Modelo utilizado | Gemini Helium conforme informado pelo diretor para a implementação. Modelo específico da sessão de revisão indisponível. |
| Nível de raciocínio | Alto registrado na implementação. Nível da revisão indisponível. |
| Estado atual | Concluída |
| Branch | `fix/pre-sprint-03-infrastructure` |
| Commit-base | `b0d675b8ef93054a964a214dbbf0c155e70ce454` |
| Arquivos modificados | `.gitignore`, `AGENTS.md`, `README.md`, `Scripts/README.md`, `Scripts/*.ps1`, `Scripts/validate_arcane_docs.py`, `Scripts/validate_task_closure.py`, `Scripts/arcane_checkpoint.py`, `Scripts/test_arcane_portable.py`, `Docs/00 - Visao Geral/Estado Atual.md`, `Docs/07 - Agentes IA/Operacao e Colaboracao.md`, `Docs/07 - Agentes IA/Agentes IA.md`, `Docs/08 - Roadmap/Roadmap.md`, `Docs/08 - Roadmap/Backlog por Sprint.md`, `Docs/09 - Testes e Bugs/Sprint 02.5 - Infraestrutura.md`, `Docs/09 - Testes e Bugs/Testes e Bugs.md`, `Docs/09 - Testes e Bugs/PRE03-INFRA - Correcoes de Infraestrutura.md`, `Docs/10 - Decisoes Tecnicas/Decisoes Tecnicas.md`, `Docs/Indice.md`, `Docs/10 - Decisoes Tecnicas/Requisitos Pendentes.md`, `Docs/09 - Testes e Bugs/Evidencias PRE03-INFRA.json` |
| Documentos atualizados | `AGENTS.md`, `README.md`, `Scripts/README.md`, `Docs/00 - Visao Geral/Estado Atual.md`, `Docs/07 - Agentes IA/Operacao e Colaboracao.md`, `Docs/07 - Agentes IA/Agentes IA.md`, `Docs/08 - Roadmap/Roadmap.md`, `Docs/08 - Roadmap/Backlog por Sprint.md`, `Docs/09 - Testes e Bugs/Sprint 02.5 - Infraestrutura.md`, `Docs/09 - Testes e Bugs/Testes e Bugs.md`, `Docs/10 - Decisoes Tecnicas/Decisoes Tecnicas.md`, `Docs/Indice.md`, `Docs/10 - Decisoes Tecnicas/Requisitos Pendentes.md`, `Docs/09 - Testes e Bugs/Evidencias PRE03-INFRA.json` |
| Decisões técnicas relevantes | `DT16`, `DT17`, `DT18` em [[10 - Decisoes Tecnicas/Decisoes Tecnicas|Decisões técnicas]]. |
| Testes executados | Revisão Windows com PowerShell 5.1.26100.9818 e Python 3.13.17. Suíte de infraestrutura com 56 verificações, 14 testes portáteis, validadores documentais, Git LFS, recibos sintéticos, DryRun Development/DebugGame e análise de log histórico. Comandos e evidências abaixo. |
| Resultados e evidências | Evidências duráveis em `Docs/09 - Testes e Bugs/Evidencias PRE03-INFRA.json`, com as 56 verificações individuais, 14 testes Python, relatórios documentais, LFS, DryRun, análise histórica e hashes dos 12 arquivos de origem. Infraestrutura e Python com saída `0`, LFS `0`. Logs originais em `Saved/Reviews/PRE03-INFRA-Windows/` e `Saved/Automation/Infrastructure-66f63a026ee64e2c962252da33f3327f/Validation.json`. |
| Problemas encontrados | Reproduzidos e corrigidos erros na fixture CRLF, tipos de recibos, classificação de mensagens, persistência de falhas, seleção de Python e validação de campos obrigatórios. Fingerprints Python/PowerShell divergiam e foram uniformizados. Checkpoint Linux original ausente nesta estação, substituído por checkpoint local de revisão. |
| Pendências | OP01 permanece pré-requisito operacional antes da Sprint 03, exigindo build convencional e testes Unreal reais mediante autorização própria. Recibos anteriores precisam ser renovados devido ao novo formato de fingerprint. Recibos Development/DebugGame reais ausentes na revisão. |
| Próxima ação recomendada | Planejar OP01 com autorização específica, mantendo a renovação dos recibos como requisito de correspondência entre fonte e binário. |
| Checkpoint | `Saved/Checkpoints/PRE03-INFRA-20261224T052754-78cc1f5d/Checkpoint.json` |
| Data e horário do checkpoint | `2026-12-24T05:27:54.4470660Z` |

## Classificação de validações

| Categoria | Escopo |
| --- | --- |
| Validação estática | UTF-8 BOM, ausência de operadores PS 7+, balanceamento de chaves/parênteses e presença das proteções nos 11 scripts `.ps1`. |
| Teste realmente executado | `Scripts/test_arcane_portable.py`, `Scripts/validate_arcane_docs.py`, `Scripts/arcane_checkpoint.py` e `Scripts/validate_task_closure.py` em Python 3.12.3 (Linux Mint). |
| Execução Windows da revisão | Suíte PowerShell, LFS, documentos, preflight, checkpoints e métricas executados. Build e testes nativos avaliados em DryRun e fixtures sintéticas. Parser também aplicado ao log histórico. |
| Teste pendente no Unreal | OP01 (build convencional principal com editor fechado, diagnóstico de `*_patch_*.dll`, suíte `ProjectArcane.Prototype` real). |
| Inconclusivo | Impacto exato de Ray Tracing/Substrate/Lumen no pico histórico de 913,03 ms (`TD02`) — não investigado por restrição de escopo. |

## Evidência histórica da implementação Linux

O registro original informa Python 3.12.3, 12 testes portáteis aprovados, validação documental com saída `0` e encerramento com saída `10`. Scripts PowerShell tiveram apenas revisão estática naquela etapa. O checkpoint Linux original foi referenciado antes da revisão Windows e permaneceu local à máquina de origem.

## Revisão técnica Windows

A revisão comparou exclusivamente o diff contra a main, a partir do commit esperado. A árvore estava limpa antes da troca para a branch solicitada. Os 29 arquivos do diff foram preservados em `Saved/Reviews/PRE03-INFRA-Windows/Before/`, com hashes em `BeforeManifest.json`.

### Falhas reproduzidas e correções

| Item | Evidência e correção |
| --- | --- |
| Fixture CRLF | A suíte original saiu com `1`. O uso de Set-Content no PS 5.1 acrescentava BOM e uma quebra de linha, enquanto a comparação LF removia ambos. A fixture passou a variar somente a terminação de linha. |
| Recibos | `Succeeded="false"` era aceito como verdadeiro. ExitCode textual inválido lançava exceção. Schema 2 exige booleano e código inteiro, com InvalidReceipt para tipos inválidos. Recibo legado com campos válidos permanece aceito. |
| Logs | Display do AIAssistant era EngineError e Warning de GAS também. As categorias agora respeitam a severidade dessas mensagens. |
| Falhas de processos | Timeout lançava exceção antes da gravação de stdout/stderr. Agora retorna `124` e preserva a saída. Exceção ao iniciar processo ou DLL ausente após saída zero invalida recibo anterior e grava a falha. |
| Python no Windows | O wrapper selecionava o alias da Microsoft Store e saía com `9009`. Agora ignora esse alias, retorna erro JSON `2` quando necessário e aceita `-PythonExecutable`. Foi usado o Python 3.13.17 da engine. |
| Encerramento | O validador podia aceitar tarefa concluída sem decisões técnicas e problemas encontrados. Os dois campos passaram a ser obrigatórios conforme o protocolo. Leitura aceita UTF-8 com BOM. |
| Fingerprint portátil | Para as mesmas fontes, o cálculo PowerShell retornava `96d944ef…` e Python `089280ae…`. A ordenação e a serialização eram distintas. O formato canônico compartilhado agora produz `8dc4db429202925a8b0a12836425758649ecefaf0c2a9fa21235da7f1fda9a03` em ambos. Recibos antigos precisam de renovação por build autorizado. |

### Resultados observados

| Verificação | Resultado | Código |
| --- | --- | --- |
| Parser real Windows PowerShell 5.1 | 11 scripts sem erros de sintaxe | `0` |
| Test-ArcaneInfrastructure | 56 verificações aprovadas | `0` |
| test_arcane_portable.py | 14 testes aprovados | `0` |
| Docs em PowerShell e Python | Validadores executados com Problems vazio, evidência em Docs-PowerShell.json e Docs-Python.json | `0` |
| Git LFS e fsck | 766 objetos, 766 assets e hashes verificados | `0` |
| DryRun build e testes | Development e DebugGame, quatro comandos preparados | `0` |
| Preflight real | MissingReceipt nas duas configurações, nenhum patch Live Coding encontrado | `0` |
| RequireCurrentBinary | Recibos reais ausentes rejeitados nas duas configurações | `2`, esperado |
| Driver de build sintético | Falha normal preservou saída e código `6`, timeout `124`, exceção e DLL ausente `2` | Verificações aprovadas |
| Checkpoints | Lightweight sem cópia, Full com hash correspondente e caminho externo rejeitado | Verificações aprovadas |
| Encerramento | Registro aguardando aprovação humana, sem campos ausentes ou inconsistências | `10`, esperado |
| Higiene do diff | git diff --check válido, diff vazio em Source, Content, Config, uproject e .codex | `0` |

As fixtures do driver substituem a execução de processos por respostas controladas em Saved. O teste de timeout usa um processo PowerShell leve iniciado pela própria suíte. O teste Full copia somente Docs/Indice.md. Esses cenários preservam os assets e os recibos reais do projeto.

### Interpretação do log histórico

`Saved/Logs/Sprint02-Recovery-Automation-Final.log` contém quatro testes com Success, fila de quatro e saída da engine `0`. A análise padrão retorna `0`. O parser contabiliza 15 EngineError, cinco Warning e dois UnknownError. Os erros desconhecidos são falhas do listener HTTP/MCP ao vincular a porta 8000. Há 14 Condition failed de LogAutomationTest e uma falha WebBrowserWindow de LogAIAssistant. Com FailOnEngineError, a análise retorna `1` conforme esperado. Os registros permanecem visíveis no relatório. Esta revisão apenas reanalisou a evidência histórica.

### Reprodução das validações leves

```powershell
$pythonExe = 'E:\UE_5.9\Engine\Binaries\ThirdParty\Python3\3.13\Win64\python.exe'
powershell.exe -NoProfile -File Scripts/Test-ArcaneInfrastructure.ps1 -EngineRoot E:\UE_5.9 -PythonExecutable $pythonExe
& $pythonExe Scripts/test_arcane_portable.py
powershell.exe -NoProfile -File Scripts/Test-ArcaneLfs.ps1 -VerifyContent
powershell.exe -NoProfile -File Scripts/Test-ArcaneDocs.ps1
& $pythonExe Scripts/validate_arcane_docs.py
powershell.exe -NoProfile -File Scripts/Test-ArcaneTaskClosure.ps1 -TaskFile 'Docs/09 - Testes e Bugs/PRE03-INFRA - Correcoes de Infraestrutura.md' -PythonExecutable $pythonExe
```

Deryk aprovou a revisão técnica e as correções Windows e autorizou seu encerramento, commit, publicação da branch e integração à main. OP01 continua como pré-requisito operacional antes da Sprint 03. O novo cálculo de fingerprint foi uma decisão da revisão para garantir equivalência entre os ambientes.

## Aprovação e encerramento

O diretor aprovou explicitamente as correções e autorizou o commit `fix: resolve cross-platform infrastructure review findings`, a publicação da branch original e a integração à main preferencialmente por fast-forward. O Git registra os hashes efetivos da publicação. A branch original deve ser preservada.

O checkpoint final foi gerado com Complete verdadeiro, 14 arquivos e 0 bytes copiados. O validador de encerramento retornou `DOCUMENTED`, saída `0`, sem campos ausentes, inconsistências ou avisos. O relatório de encerramento e os metadados do checkpoint também estão preservados no JSON de evidências.

Os resultados anteriores foram preservados em [evidências duráveis](<Evidencias PRE03-INFRA.json>), com a data original da suíte e os hashes dos relatórios locais. Este encerramento reutiliza as verificações já aprovadas. As validações desta etapa limitam-se ao registro final, checkpoint, encerramento documental, diff, LFS e referências Git.

OP01 abrange a compilação convencional do projeto principal e os testes reais antes da Sprint 03. Os recibos produzidos pelo formato de fingerprint anterior precisam ser renovados em uma futura execução autorizada. O acompanhamento consta em [[10 - Decisoes Tecnicas/Requisitos Pendentes#Débitos técnicos e pré-requisitos operacionais|requisitos pendentes]].

## Roteiro original de revisão técnica no Windows

> Os manifests em `Saved/Checkpoints/` permanecem locais na máquina Linux e não são enviados ao Git. As evidências duráveis para revisão constam nesta nota e no histórico da branch `fix/pre-sprint-03-infrastructure`.

1. `git checkout fix/pre-sprint-03-infrastructure` e revisar `git diff main -- .gitignore AGENTS.md README.md Scripts Docs`.
2. `python Scripts/validate_arcane_docs.py` e `python Scripts/test_arcane_portable.py` (ou `py -3`).
3. `powershell.exe -NoProfile -File Scripts/Test-ArcaneInfrastructure.ps1`
4. `powershell.exe -NoProfile -File Scripts/Test-ArcaneLfs.ps1`
5. `powershell.exe -NoProfile -File Scripts/Test-ArcaneDocs.ps1`
6. `powershell.exe -NoProfile -File Scripts/Test-ArcanePreflight.ps1` (confirmar diagnóstico somente leitura de eventuais `*_patch_*.dll`).
7. Ao validar em outra máquina sem `Saved/`, executar `Test-ArcaneTaskClosure.ps1 -TaskFile "Docs/09 - Testes e Bugs/PRE03-INFRA - Correcoes de Infraestrutura.md"` sabendo que a ausência local do `Checkpoint.json` de outra máquina gerará aviso/inconsistência esperada de `Saved/` local até um novo checkpoint ser gerado na máquina de revisão.

[[00 - Visao Geral/Estado Atual|Estado Atual]] · [[Indice|Índice]]
