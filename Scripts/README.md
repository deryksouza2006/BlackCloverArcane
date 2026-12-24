# Automação do Project Arcane

Requer Windows PowerShell 5.1 ou PowerShell 7, Git e Git LFS disponíveis no PATH. Os scripts usam o projeto ao lado de Scripts por padrão. `-ProjectRoot` ou `-ProjectFile` selecionam outra cópia. Execute pela raiz usando PowerShell ou invocando `powershell.exe -NoProfile -File Scripts/Nome.ps1` no Git Bash.

## Comandos

| Script | Uso | Efeito |
| --- | --- | --- |
| Test-ArcanePreflight.ps1 | `powershell.exe -NoProfile -File Scripts/Test-ArcanePreflight.ps1` | Leitura de projeto, Git, LFS e correspondência por recibo. |
| Build-Arcane.ps1 | `powershell.exe -NoProfile -File Scripts/Build-Arcane.ps1 -EngineRoot CAMINHO_DA_ENGINE -DryRun` | Simulação por padrão neste exemplo. Retire DryRun apenas em tarefa autorizada. |
| Test-ArcaneNative.ps1 | `powershell.exe -NoProfile -File Scripts/Test-ArcaneNative.ps1 -EngineRoot CAMINHO_DA_ENGINE -DryRun` | Simula o comando headless. RequireCurrentBinary exige recibo compatível na execução real. |
| Test-ArcaneNative.ps1 | `powershell.exe -NoProfile -File Scripts/Test-ArcaneNative.ps1 -AnalyzeLog Saved/Logs/Sprint02-Recovery-Automation-Final.log` | Analisa evidência histórica sem iniciar a engine. |
| Test-ArcaneLfs.ps1 | `powershell.exe -NoProfile -File Scripts/Test-ArcaneLfs.ps1` | Confere objetos locais, materialização e regras de assets. VerifyContent também lê hashes dos objetos rastreados. |
| Select-ArcaneLog.ps1 | `powershell.exe -NoProfile -File Scripts/Select-ArcaneLog.ps1 -Path Saved/Logs/Sprint02-Recovery-Automation-Final.log -MaxEntries 12` | Triagem limitada por categorias, com contexto configurável. |
| Test-ArcaneDocs.ps1 | `powershell.exe -NoProfile -File Scripts/Test-ArcaneDocs.ps1` | Confere notas, títulos, assets locais, fontes citadas, ordem das sprints, critérios CA e estrutura básica dos perfis. |
| Save-ArcaneCheckpoint.ps1 | `powershell.exe -NoProfile -File Scripts/Save-ArcaneCheckpoint.ps1 -TaskId S025 -Owner principal -Summary "Checkpoint de infraestrutura"` | Copia alterações locais para Saved/Checkpoints e confere hashes. Files restringe a seleção. |
| Measure-ArcaneAIUsage.ps1 | `powershell.exe -NoProfile -File Scripts/Measure-ArcaneAIUsage.ps1 -SessionPath CAMINHO_DO_ROLLOUT -TaskId S025` | Lê JSONL selecionado e exporta somente métricas permitidas. TurnId restringe o turno. OutputPath salva JSON. |
| Test-ArcaneInfrastructure.ps1 | `powershell.exe -NoProfile -File Scripts/Test-ArcaneInfrastructure.ps1 -EngineRoot CAMINHO_DA_ENGINE` | Executa validações leves, fixtures e DryRun. Mantém artefatos de verificação em Saved/Automation. |

## Configuração e segurança

A engine é resolvida por EngineRoot, variável ARCANE_ENGINE_ROOT, Scripts/Arcane.local.json ou registro local da instalação. Copie Arcane.local.example.json para Arcane.local.json e informe a raiz da engine, se necessário. A configuração pessoal é ignorada pelo Git. A versão exigida é 5.9.0.

DryRun valida caminhos e imprime argumentos. Preserva os artefatos de build e teste. Operações reais usam log exclusivo em Saved/Automation, verificam processos existentes e mantêm lock exclusivo local. O build usa o .NET distribuído com a engine e UBT com NoHotReloadFromIDE e no máximo duas ações paralelas. Salve assets e confira gravações antes de fechar o editor. Avise o desenvolvedor antes de qualquer nova instância. Testes reais iniciam UnrealEditor-Cmd com NullRHI.

Um recibo de build vincula hashes de Source e descritor à DLL produzida. A conferência identifica divergências posteriores. Builds externos conservam suas evidências próprias. RequireCurrentBinary permite exigir verificação por recibo quando isso fizer parte da tarefa. A ausência de recibo significa correspondência desconhecida e aparece na pré-validação.

## Resultados e limites

Códigos de saída usam 0 para operação bem-sucedida, 1 para problemas detectados ou dados incompletos e 2 para erro de execução/pré-requisito. Código 0 de uma simulação significa apenas comando preparado. O build preserva o código nativo no recibo/log. O teste real preserva resultados individuais e saída da engine, falhando se faltar a quantidade mínima, conclusão da fila, status zero ou houver falha de teste/erro fatal. MinimumTests deve acompanhar a suíte em futuras sprints.

O verificador de infraestrutura usa 1 para falha de uma verificação. Seus testes sintéticos exercitam caminhos de falha sem executar a engine. Scripts são gravados em UTF-8 com BOM para compatibilidade com Windows PowerShell 5.1.

AnalyzeLog lê resultados existentes e pode devolver zero para uma execução histórica bem-sucedida. Não representa nova execução. Outros erros do log são contados no resumo e continuam sujeitos a diagnóstico. O filtro de logs é triagem heurística. Categoria Unknown conserva erros sem atribuição confirmada.

O validador de documentação confirma destinos locais. Coerência semântica, APIs, links externos e correção de Blueprints exigem revisão específica. A verificação LFS padrão confere presença. VerifyContent confere integridade dos objetos. Nenhuma delas atesta disponibilidade dos objetos no servidor remoto.

Checkpoint preserva arquivos modificados, novos e registro de exclusões, sem aplicar restauração. Um manifesto Complete só é emitido depois das cópias verificadas. Saved permanece local e deve ter política de backup definida pelo desenvolvedor.

O coletor de IA usa exclusivamente usage incremental por response_id. Soma campos apenas quando todos os registros selecionados possuem o valor. Modelos e esforços ausentes permanecem desconhecidos. TaskOutcome fica nulo para receber validação humana. Erros e tentativas são eventos registrados pelo cliente. Saídas não incluem conteúdo de conversas. Seleções com linhas JSON inválidas retornam 1 e preservam a indicação de incompletude. Formatos sem registros incrementais produzem métricas desconhecidas, com aviso.
