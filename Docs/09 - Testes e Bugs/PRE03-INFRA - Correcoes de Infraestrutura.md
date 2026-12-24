# PRE03-INFRA — Correções de infraestrutura pré-Sprint 03

| Campo | Valor |
| --- | --- |
| Identificador | `PRE03-INFRA` |
| Objetivo | Corrigir falhas de automação identificadas na auditoria independente, centralizar estado mutável em `Estado Atual`, instituir protocolo obrigatório de atualização do Obsidian, checkpoints leves e validação determinística de encerramento. |
| Sprint relacionada | Pré-Sprint 03 (Sprints 01, 02 e 02.5 permanecem encerradas) |
| Agente responsável | Antigravity (agente principal) |
| Modelo utilizado | Não exposto automaticamente ao script; registrado conforme sessão pelo usuário |
| Nível de raciocínio | Alto |
| Estado atual | Aguardando aprovação humana |
| Branch | `fix/pre-sprint-03-infrastructure` |
| Commit-base | `b0d675b8ef93054a964a214dbbf0c155e70ce454` |
| Arquivos modificados | `.gitignore`, `AGENTS.md`, `README.md`, `Scripts/README.md`, `Scripts/*.ps1`, `Scripts/validate_arcane_docs.py`, `Scripts/validate_task_closure.py`, `Scripts/arcane_checkpoint.py`, `Scripts/test_arcane_portable.py`, `Docs/00 - Visao Geral/Estado Atual.md`, `Docs/07 - Agentes IA/Operacao e Colaboracao.md`, `Docs/07 - Agentes IA/Agentes IA.md`, `Docs/08 - Roadmap/Roadmap.md`, `Docs/08 - Roadmap/Backlog por Sprint.md`, `Docs/09 - Testes e Bugs/Sprint 02.5 - Infraestrutura.md`, `Docs/09 - Testes e Bugs/Testes e Bugs.md`, `Docs/09 - Testes e Bugs/PRE03-INFRA - Correcoes de Infraestrutura.md`, `Docs/10 - Decisoes Tecnicas/Decisoes Tecnicas.md`, `Docs/Indice.md` |
| Documentos atualizados | `AGENTS.md`, `README.md`, `Scripts/README.md`, `Docs/00 - Visao Geral/Estado Atual.md`, `Docs/07 - Agentes IA/Operacao e Colaboracao.md`, `Docs/07 - Agentes IA/Agentes IA.md`, `Docs/08 - Roadmap/Roadmap.md`, `Docs/08 - Roadmap/Backlog por Sprint.md`, `Docs/09 - Testes e Bugs/Sprint 02.5 - Infraestrutura.md`, `Docs/09 - Testes e Bugs/Testes e Bugs.md`, `Docs/10 - Decisoes Tecnicas/Decisoes Tecnicas.md`, `Docs/Indice.md` |
| Decisões técnicas relevantes | `DT16`, `DT17`, `DT18` em [[10 - Decisoes Tecnicas/Decisoes Tecnicas|Decisões técnicas]]. |
| Testes executados | `python3 Scripts/test_arcane_portable.py` (12 testes), `python3 Scripts/validate_arcane_docs.py` e `python3 Scripts/validate_task_closure.py` no Linux Mint (Python 3.12.3). Scripts `.ps1` apenas sob validação estática (sem PowerShell 5.1 no Linux). |
| Resultados e evidências | Resumo durável versionado nesta nota (checkpoints locais em `Saved/` não são sincronizados pelo Git). `validate_arcane_docs.py`: exit `0` (`Notes=23`, `DocsScanned=26`, `WikiLinks=160`, `MarkdownLinks=7`, `AssetLinks=11`, `FileRefs=69`, `Problems=[]`). `test_arcane_portable.py`: exit `0` (`Ran 12 tests ... OK`). `validate_task_closure.py`: exit `10` (`AWAITING_HUMAN_APPROVAL`, `Missing=[]`, `Inconsistencies=[]`, `Warnings=[]`). Higiene: `git diff --check` OK, zero padrões de credenciais e zero alterações em `Source/`, `Content/`, `Config/`, `MeuProjeto.uproject` ou `.codex/`. |
| Problemas encontrados | Sem `pwsh`/`powershell.exe`, `git-lfs` ou `rg` no ambiente Linux Mint; testes `.ps1` reais e OP01 permanecem pendentes no Windows. `.gitignore` atualizado para ignorar `__pycache__/` e `*.py[cod]`. |
| Pendências | Execução no Windows de `Scripts/Test-ArcaneInfrastructure.ps1`, `Scripts/Test-ArcaneLfs.ps1`, `Scripts/Test-ArcaneDocs.ps1`, `Scripts/Test-ArcaneTaskClosure.ps1` e `OP01` (build convencional + `Test-ArcaneNative.ps1` real). Integração à `main` depende de aprovação posterior. |
| Próxima ação recomendada | Revisão técnica no Windows sobre `fix/pre-sprint-03-infrastructure` antes de qualquer integração à `main` ou início da Sprint 03. |
| Checkpoint | `Saved/Checkpoints/PRE03-INFRA-20261224T045534-1d310ebe/Checkpoint.json` |
| Data e horário do checkpoint | `2026-12-24T04:55:34Z` |

## Classificação de validações

| Categoria | Escopo |
| --- | --- |
| Validação estática | UTF-8 BOM, ausência de operadores PS 7+, balanceamento de chaves/parênteses e presença das proteções nos 11 scripts `.ps1`. |
| Teste realmente executado | `Scripts/test_arcane_portable.py`, `Scripts/validate_arcane_docs.py`, `Scripts/arcane_checkpoint.py` e `Scripts/validate_task_closure.py` em Python 3.12.3 (Linux Mint). |
| Teste pendente no Windows | `Scripts/Test-ArcaneInfrastructure.ps1`, `Scripts/Test-ArcaneLfs.ps1`, `Scripts/Build-Arcane.ps1`, `Scripts/Test-ArcanePreflight.ps1`, `Scripts/Test-ArcaneNative.ps1`, `Scripts/Save-ArcaneCheckpoint.ps1`, `Scripts/Select-ArcaneLog.ps1`, `Scripts/Measure-ArcaneAIUsage.ps1`, `Scripts/Test-ArcaneDocs.ps1`, `Scripts/Test-ArcaneTaskClosure.ps1`. |
| Teste pendente no Unreal | OP01 (build convencional principal com editor fechado, diagnóstico de `*_patch_*.dll`, suíte `ProjectArcane.Prototype` real). |
| Inconclusivo | Impacto exato de Ray Tracing/Substrate/Lumen no pico histórico de 913,03 ms (`TD02`) — não investigado por restrição de escopo. |

## Roteiro de revisão técnica no Windows

> Os manifests em `Saved/Checkpoints/` permanecem locais na máquina Linux e não são enviados ao Git. As evidências duráveis para revisão constam nesta nota e no histórico da branch `fix/pre-sprint-03-infrastructure`.

1. `git checkout fix/pre-sprint-03-infrastructure` e revisar `git diff main -- .gitignore AGENTS.md README.md Scripts Docs`.
2. `python Scripts/validate_arcane_docs.py` e `python Scripts/test_arcane_portable.py` (ou `py -3`).
3. `powershell.exe -NoProfile -File Scripts/Test-ArcaneInfrastructure.ps1`
4. `powershell.exe -NoProfile -File Scripts/Test-ArcaneLfs.ps1`
5. `powershell.exe -NoProfile -File Scripts/Test-ArcaneDocs.ps1`
6. `powershell.exe -NoProfile -File Scripts/Test-ArcanePreflight.ps1` (confirmar diagnóstico somente leitura de eventuais `*_patch_*.dll`).
7. Ao validar em outra máquina sem `Saved/`, executar `Test-ArcaneTaskClosure.ps1 -TaskFile "Docs/09 - Testes e Bugs/PRE03-INFRA - Correcoes de Infraestrutura.md"` sabendo que a ausência local do `Checkpoint.json` de outra máquina gerará aviso/inconsistência esperada de `Saved/` local até um novo checkpoint ser gerado na máquina de revisão.

[[00 - Visao Geral/Estado Atual|Estado Atual]] · [[Indice|Índice]]
