# Estado Atual

> Fonte única de verdade para estado mutável do repositório. Outras notas devem linkar para cá em vez de duplicar branch, hashes, bloqueios ou status operacional.

## Snapshot operacional

| Campo | Estado observado |
| --- | --- |
| Branch | `fix/pre-sprint-03-infrastructure` |
| Commit-base | `b0d675b8ef93054a964a214dbbf0c155e70ce454` (`main` e `origin/main` após integração das Sprints 02 e 02.5). |
| Integrações concluídas na `main` | Sprint 01 (`5f7ae4a`), Sprint 02 (`d9b207e`) e Sprint 02.5 (`b0d675b`). Todas **encerradas**; não reabrir. |
| Tarefa ativa | `PRE03-INFRA` — Correções de infraestrutura e protocolo de documentação contínua. Estado: `Aguardando aprovação humana`. |
| Responsável | Antigravity (agente principal). |
| Ambiente atual desta sessão | Linux Mint (revisão, scripts portáteis, documentação e testes Python; sem UE 5.9.0 / PowerShell 5.1 / LFS local). |
| Último checkpoint | `Saved/Checkpoints/PRE03-INFRA-20261224T045534-1d310ebe/Checkpoint.json` (modo `Lightweight`, `Complete: true`, 29 arquivos, 0 bytes copiados; local em `Saved/`). |
| Última revisão de gameplay com evidência | `d9b207e` (evidência histórica de 23/12 em cópia isolada; ver [[09 - Testes e Bugs/Rastreabilidade V0.1|rastreabilidade]]). |
| Estado dos binários | `Binaries/` ausente nesta cópia Linux. No Windows principal, **OP01** permanece pendente: DLL principal observada em 23/12 às 02h19 BRT era anterior à correção de `EndPlay` (23h20 BRT). Sem recibo de build validado para `Development`/`DebugGame`. |
| Próxima ação autorizada | Revisão humana (e revisão pelo Codex no Windows, se desejado), seguida de autorização explícita para commit/merge de `fix/pre-sprint-03-infrastructure` e execução dos testes `.ps1` pendentes no Windows. Sprint 03 aguarda autorização própria. |

## Bloqueios e débitos técnicos

- **OP01 (pré-requisito antes da Sprint 03):** build convencional do projeto principal no Windows com editor fechado (≤2 ações paralelas), diagnóstico de eventuais `*_patch_*.dll` e execução real de `Test-ArcaneNative.ps1` com recibo `Development`.
- **TD01:** refinamento de câmera/lock-on (Sprint 07).
- **TD02:** desempenho histórico abaixo de 60 FPS e pico de 913,03 ms em 1080p (Sprint 07). Observação registrada na auditoria independente: `Config/DefaultEngine.ini` mantém Ray Tracing, Substrate e Lumen ativos (não alterados nesta tarefa).
- **TD03:** prontidão inicial do GAS durante Blueprint `BeginPlay`.
- **TD04:** cobertura adicional de obstrução, teardown, enum/escala inválidos e bindings Blueprint.
- **TD05:** validação com periférico físico da Sprint 02 pendente.
- **Infraestrutura Windows pendente:** executar `Scripts/Test-ArcaneInfrastructure.ps1` e `Scripts/Test-ArcaneLfs.ps1` no Windows PowerShell 5.1 para confirmar as correções `.ps1` feitas nesta branch.

Detalhes de pendências e donos em [[10 - Decisoes Tecnicas/Requisitos Pendentes|Requisitos Pendentes]]. Registro desta tarefa em [[09 - Testes e Bugs/PRE03-INFRA - Correcoes de Infraestrutura|PRE03-INFRA]].

## Retomada rápida (handoff)

1. Confira `git status` e `git branch --show-current`.
2. Leia apenas a tarefa em [[09 - Testes e Bugs/PRE03-INFRA - Correcoes de Infraestrutura|PRE03-INFRA]] e o último checkpoint em `Saved/Checkpoints/`.
3. Execute `python3 Scripts/validate_arcane_docs.py` (Linux/Windows) ou `Scripts/Test-ArcanePreflight.ps1` (Windows).
4. Não altere a pasta sincronizada pelo Syncthing fora da integração revisada no repositório principal.

[[Indice|Índice]]
