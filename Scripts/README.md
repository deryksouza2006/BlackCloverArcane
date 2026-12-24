# Automação do Project Arcane

## Compatibilidade por ambiente

| Ferramenta | Windows (PS 5.1 / Win64) | Linux Mint (Python 3 stdlib) | Finalidade |
| --- | :---: | :---: | --- |
| `Test-ArcanePreflight.ps1` | Sim | Não | Git, fingerprint, recibo por configuração e diagnóstico de patches Live Coding. |
| `Build-Arcane.ps1` | Sim | Não | Build convencional UBT (≤2 ações), recibo por configuração e preservação de stdout/stderr/exit code. |
| `Test-ArcaneNative.ps1` | Sim | Não | Execução headless (`NullRHI`) e `-AnalyzeLog` com JSON único válido. |
| `Test-ArcaneLfs.ps1` | Sim | Não | Presença/hashes LFS e regras para todas as extensões de `.gitattributes` (suporta lista vazia). |
| `Save-ArcaneCheckpoint.ps1` | Sim | Não | Checkpoint operacional `Lightweight` (padrão) ou `Full` (verificado). |
| `Select-ArcaneLog.ps1` | Sim | Não | Triagem heurística de logs em 9 categorias com resumo de contagens. |
| `Measure-ArcaneAIUsage.ps1` | Sim | Não | Métricas incrementais Codex CLI `0.179.0` com tolerância a registros inválidos/ausentes. |
| `Test-ArcaneDocs.ps1` | Sim | Não | Validação documental completa + consistência com Git. |
| `Test-ArcaneTaskClosure.ps1` | Wrapper | Não | Encaminha ao `validate_task_closure.py` usando Python do PATH ou `-PythonExecutable`. |
| `Test-ArcaneInfrastructure.ps1` | Sim | Não | Suíte sintética Windows PowerShell 5.1. `-PythonExecutable` habilita integração Python/PowerShell. |
| `validate_arcane_docs.py` | Sim | Sim | Valida `Docs/`, `README.md`, `AGENTS.md`, `Scripts/README.md`, links locais, arquivos e Git. |
| `validate_task_closure.py` | Sim | Sim | Valida encerramento documental de tarefas com 5 vereditos/códigos verificáveis. |
| `arcane_checkpoint.py` | Sim | Sim | Coleta determinística de Git e checkpoints `lightweight`/`full` portáteis. |
| `test_arcane_portable.py` | Sim | Sim | Testes reais dos scripts Python + validação estática dos `.ps1`. |

Os scripts `.ps1` usam **UTF-8 com BOM** e sintaxe compatível com **Windows PowerShell 5.1**. Os scripts `.py` usam apenas a biblioteca padrão do Python 3.

## Exemplos rápidos

Windows (PowerShell ou Git Bash):
- `powershell.exe -NoProfile -File Scripts/Test-ArcanePreflight.ps1 -Configuration Development`
- `powershell.exe -NoProfile -File Scripts/Build-Arcane.ps1 -DryRun -Configuration Development`
- `powershell.exe -NoProfile -File Scripts/Test-ArcaneNative.ps1 -DryRun -Configuration Development`
- `powershell.exe -NoProfile -File Scripts/Test-ArcaneNative.ps1 -AnalyzeLog Saved/Logs/Sprint02-Recovery-Automation-Final.log`
- `powershell.exe -NoProfile -File Scripts/Test-ArcaneTaskClosure.ps1 -TaskFile "Docs/09 - Testes e Bugs/PRE03-INFRA - Correcoes de Infraestrutura.md"`

Os utilitários portáteis exigem Python 3.10 ou superior. Se o PATH contiver apenas aliases da Microsoft Store, informe `-PythonExecutable "CAMINHO_DO_PYTHON/python.exe"` nos scripts de encerramento e infraestrutura. O Python fornecido pela engine pode ser selecionado explicitamente. A execução desses utilitários usa apenas a biblioteca padrão do Python.

Linux Mint / Windows (Python 3):
- `python3 Scripts/validate_arcane_docs.py`
- `python3 Scripts/arcane_checkpoint.py --collect-git`
- `python3 Scripts/arcane_checkpoint.py --task-id T01 --owner agente --summary "Resumo" --mode lightweight`
- `python3 Scripts/validate_task_closure.py --task "Docs/09 - Testes e Bugs/PRE03-INFRA - Correcoes de Infraestrutura.md"`
- `python3 Scripts/test_arcane_portable.py`

## Configuração e segurança

A engine é resolvida por `-EngineRoot`, `ARCANE_ENGINE_ROOT`, `Scripts/Arcane.local.json` (ignorado pelo Git) ou registro Windows (`HKLM`). Versão exigida: UE `5.9.0`.

- **Recibos separados por configuração:** `Build-Arcane.ps1` grava `Saved/Automation/BuildReceipt-Development.json` ou `BuildReceipt-DebugGame.json` (e atualiza `BuildReceipt.json`). `Test-ArcanePreflight.ps1` e `Test-ArcaneNative.ps1` validam `Configuration`, `Succeeded`, `ExitCode`, `SourceFingerprint` e `BinarySha256`. Recibos ausentes, inválidos, corrompidos ou de configuração divergente retornam status explícito (`MissingReceipt`, `InvalidReceipt`, `ConfigurationMismatch`, `BuildFailed`, `SourceMismatch`, `MissingBinary`, `BinaryMismatch`).
- **Logs em falha de build:** stdout e stderr são sempre gravados em `Build-<Config>-<id>.streams.log` (e copiados para o `.log` principal caso o UBT não o crie). Em falha, um recibo `Succeeded = false` preserva o `ExitCode` original e o script sai com esse código.
- **Timeout e processos:** em timeout, `Stop-ArcaneOwnedProcessTree` encerra apenas a árvore do PID iniciado pelo próprio script (`taskkill /PID <id> /T /F` no Windows). Processos externos nunca são encerrados.
  O resultado preserva stdout/stderr, registra `TimedOut = true` e usa código `124`. Falhas de inicialização do processo e ausência da DLL após saída zero geram recibo de falha com código `2`.
- **Fingerprint:** cobre `Source/**/*.{h,cpp,cs,inl}`, `Config/**/*.ini` e `.uproject`, normalizando `CRLF`/`CR` para `LF` antes do SHA-256.
  Python e PowerShell usam UTF-8 de registros `caminho + NUL + SHA256 + LF`, ordenados por unidades UTF-16 ordinais. Esse formato substitui a serialização JSON anterior e requer renovar recibos gerados com o formato antigo. Recibos legados continuam sujeitos à comparação de fingerprint e hash.
- **Live Coding patches:** `Get-ArcaneLiveCodingPatches` diagnostica arquivos `Binaries/Win64/*_patch_*.dll|pdb` **sem excluí-los**.
- **Checkpoints:** modo padrão `Lightweight` grava apenas manifesto, hashes e estado Git (sem copiar binários/assets). Modo `Full` copia arquivos selecionados, verifica SHA-256 e emite aviso acima de `MaxCopyMB` (padrão 100 MB). Nenhum script exclui backups/checkpoints existentes.
- **LFS:** `Test-ArcaneLfs.ps1` deriva extensões dinamicamente de `.gitattributes` e trata listas vazias sem erro de indexação.

## Categorias de log e códigos de saída

`ConvertTo-ArcaneLogCategory` e `Select-ArcaneLog.ps1` separam: `Fatal`, `Assertion`, `Ensure`, `ProjectError`, `EngineError`, `Warning`, `UnknownError`, `TestResult`, `BuildResult`. No `Get-ArcaneTestLog`:
- Bloqueiam por padrão: `Fatal`, `Assertion` e `ProjectError` (além de falha de teste, fila incompleta ou saída != 0).
- `Ensure`, `EngineError` e `Warning` são contabilizados separadamente sem falsos positivos do projeto (flags opcionais `-FailOnEnsure` e `-FailOnEngineError` permitem endurecer).
  Mensagens informativas de `LogAIAssistant` ficam em `Info`, avisos de `LogGameplayAbilities` ficam em `Warning`. Erros desconhecidos aparecem em `UnknownError` e também bloqueiam com `-FailOnEngineError`.
- `QueueCount` é validado contra `TotalUniqueTests` (todos os testes reportados no log), garantindo que testes extras fora do filtro não quebrem a comparação e que nenhum teste fique faltando.

Códigos de saída:
- Scripts gerais: `0` sucesso, `1` problemas/dados incompletos/falha de teste, `2` erro de execução/pré-requisito/inconsistência.
- `Build-Arcane.ps1`: `0` sucesso, `ExitCode` nativo em falha do UBT, `2` erro de pré-requisito.
- `validate_task_closure.py` / `Test-ArcaneTaskClosure.ps1`: `0` `DOCUMENTED`, `1` `INCOMPLETE`, `2` `INCONSISTENT`, `10` `AWAITING_HUMAN_APPROVAL`, `11` `BLOCKED`. A validação é puramente documental e **não certifica correção técnica**.

## Métricas de IA

`Measure-ArcaneAIUsage.ps1` lê exclusivamente `token_usage_record` incremental do Codex CLI `0.179.0`, deduplicando por `response_id`. Campos ou timestamps ausentes/inválidos são contabilizados em `InvalidUsageRecords`/`MalformedLines` (saída `1`) sem interromper a coleta. Outros clientes (Antigravity, Gemini, DeepSeek, Claude) geram aviso neutro sem inventar tokens nem estimar custo monetário do plano ChatGPT Plus.
