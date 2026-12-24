# Operação e colaboração

> Regras permanentes residem em `AGENTS.md`. Estado mutável (branch, hash, bloqueios, binários) reside exclusivamente em [[00 - Visao Geral/Estado Atual|Estado Atual]].

## Protocolo obrigatório de sprint (7 etapas)

| Etapa | Registro exigido | Evidência de passagem |
| --- | --- | --- |
| 1. Pré-validação | Branch, base, alterações locais, binário disponível, reserva da engine e pré-requisitos. | Pré-validação e checkpoint leve inicial. |
| 2. Planejamento | Contrato neutro, responsável, escopo, arquivos reservados, dependências e riscos. | Critérios observáveis e plano de testes proporcionais. |
| 3. Implementação incremental | Alterações pequenas e verificáveis dentro do escopo aprovado. | Resultado por incremento e falhas encontradas. |
| 4. Checkpoint | Manifesto leve (ou `Full` quando necessário) e próxima ação autorizada. | `Checkpoint.json` com `Complete: true`. |
| 5. Validação técnica | Comandos, ambiente, resultados e limites separados (estático, executado, pendente, inconclusivo). | Saídas e códigos reais. |
| 6. Validação humana | Roteiro, observações e decisão do desenvolvedor. | Aprovação ou reprovação explícita. |
| 7. Encerramento e versionamento | Validação documental por `validate_task_closure.py`, débitos transferidos e resumo. | Commit/push somente com autorização específica. |

## Atualização obrigatória do Obsidian por tarefa

Aplica-se de forma independente do cliente de IA (**OpenAI Codex**, **Google Antigravity**, **Gemini**, **DeepSeek**, **Claude** ou equivalente).

### Estados permitidos

`Planejada` · `Em andamento` · `Em validação` · `Bloqueada` · `Concluída` · `Aguardando aprovação humana`

Nenhuma tarefa pode ser marcada como `Concluída` sem os campos obrigatórios abaixo validados deterministicamente por `Scripts/validate_task_closure.py`.

### Campos obrigatórios (proporcionais à complexidade)

| Campo | Descrição objetiva |
| --- | --- |
| Identificador | ID único estável (ex.: `PRE03-INFRA`). |
| Objetivo | Resultado esperado em 1–2 frases. |
| Sprint relacionada | Sprint ou faixa (ex.: `Pré-Sprint 03`). |
| Agente responsável | Pessoa ou agente que editou os recursos. |
| Modelo utilizado | Quando disponível (não inventar). |
| Nível de raciocínio | Quando disponível (não inventar). |
| Estado atual | Um dos 6 estados permitidos. |
| Branch e Commit-base | Coletados via Git (`arcane_checkpoint.py --collect-git`). |
| Arquivos modificados | Lista objetiva dos caminhos alterados. |
| Decisões técnicas relevantes | Apenas se houver decisão nova (ou `Nenhuma`). |
| Testes executados | Comandos/escopo efetivamente rodados (ou motivo de não execução). |
| Resultados e evidências | Saídas, códigos e caminhos de logs/manifestos. |
| Problemas encontrados | Falhas ou riscos identificados. |
| Pendências | O que ficou aberto ou dependente de outro ambiente. |
| Próxima ação recomendada | Próximo passo concreto. |
| Checkpoint e Data/horário | Caminho do `Checkpoint.json` e timestamp UTC/local. |

### Documentos a atualizar por tipo de tarefa

Atualize **somente** o que foi afetado (não exigir alteração de GDD/Roadmap/Arquitetura quando não houver mudança nessas áreas):

| Tipo de tarefa | Documentos mínimos a atualizar |
| --- | --- |
| Alteração de código | Registro da tarefa, `Estado Atual`, Backlog (se mudar entrega), Arquitetura Técnica (apenas se afetar estrutura/contratos), evidências pertinentes. |
| Correção de bug | Registro da tarefa, `Testes e Bugs` (ou nota do incidente), `Estado Atual`. |
| Decisão arquitetural | `Decisoes Tecnicas`, Arquitetura Técnica relacionada, `Estado Atual`. |
| Documentação / infraestrutura | Documento diretamente afetado, registro da tarefa, `Estado Atual` (se mudar estado operacional). |

### Validação determinística de encerramento

Execute `python3 Scripts/validate_task_closure.py --task <nota.md ou .json>` (ou `Scripts/Test-ArcaneTaskClosure.ps1` no Windows). Códigos:
- `0` (`DOCUMENTED`): corretamente documentada.
- `1` (`INCOMPLETE`): faltam campos, evidências para testes aprovados ou documentos obrigatórios.
- `2` (`INCONSISTENT`): diverge do Git, checkpoint ausente/incompleto, referências inválidas ou erro de entrada.
- `10` (`AWAITING_HUMAN_APPROVAL`): completa e aguardando revisão humana.
- `11` (`BLOCKED`): tarefa bloqueada com registro mínimo.

> O validador **não** certifica correção técnica da implementação — apenas integridade documental e consistência verificável. Dados determinísticos (data, branch, HEAD, arquivos modificados) devem ser coletados por script (`arcane_checkpoint.py --collect-git`), sem chamadas extras de IA.

## Checkpoints e recuperação

### 7 momentos obrigatórios

1. Antes de alterações de risco.
2. Após etapas funcionais relevantes.
3. Antes de finalizar uma sessão.
4. Quando uma tarefa for bloqueada.
5. Quando uma tarefa for interrompida.
6. Antes de transferir trabalho a outra IA (handoff).
7. Ao finalizar uma tarefa.

> Não é garantido gerar checkpoint após interrupção abrupta (queda de energia, kill forçado). Priorize checkpoints incrementais leves durante a execução.

### Modo leve vs backup completo

- **Lightweight (padrão):** gera `Saved/Checkpoints/<TaskId>-<UTC>-<id>/Checkpoint.json` com manifesto, SHA-256 dos arquivos tocados, referência Git (`Branch`, `Head`, `SourceFingerprint`), estado, validações realizadas/pendentes, problemas e próxima ação. **Não copia binários nem assets.**
- **Full (backups de risco):** copia arquivos explicitamente selecionados com verificação SHA-256 antes/depois e alerta quando ultrapassar `MaxCopyMB` (padrão 100 MB).
- **Retenção e deduplicação:** prefira `Lightweight` no dia a dia e use o Git como histórico principal de texto. Backups `Full` anteriores nunca são excluídos automaticamente sem autorização humana.

### Recuperação focada de crash

1. Suspenda operações pesadas; registre processo, horário, mapa e última ação.
2. Leia o relatório fatal e filtre o log com `Select-ArcaneLog.ps1`.
3. Confira `Binaries/Win64/*_patch_*.dll` via `Test-ArcanePreflight.ps1` (diagnóstico apenas; não exclua automaticamente).
4. Compare arquivos afetados com o último checkpoint. Classifique a causa (confirmada, provável ou inconclusiva).
5. Corrija somente a causa identificada e execute testes proporcionais em build convencional autorizado.
6. Registre evidências, limites e próxima ação.

## Contrato neutro de tarefa (multi-IA)

Use este bloco mínimo em qualquer cliente (Codex, Antigravity, Gemini, DeepSeek, Claude):

```markdown
| Campo | Valor |
| --- | --- |
| Identificador | |
| Contexto mínimo | Estado Atual + links estritamente necessários |
| Objetivo | |
| Escopo autorizado | |
| Arquivos permitidos | |
| Arquivos reservados | (mapas, Blueprints, notas) |
| Dependências | |
| Responsável | |
| Critérios de aceitação | |
| Testes necessários | |
| Estado atual | Planejada |
| Evidências | |
| Handoff | (checkpoint, falhas, próxima ação) |
| Aprovação humana | Necessária antes de commit/push/merge |
```

## Concorrência, Git, Obsidian e Syncthing

- Limite de **2 subagentes simultâneos**, sem delegação recursiva (`.codex/config.toml` e `AGENTS.md`).
- Propriedade exclusiva por arquivo, mapa, Blueprint e editor. Duas IAs nunca editam os mesmos arquivos simultaneamente.
- **Git** é fonte de verdade para código, assets (LFS) e integração entre branches/computadores.
- **Obsidian** é a base de conhecimento do projeto. **Syncthing** sincroniza o vault principal.
- **Isolamento:** uma cópia/worktree/branch independente (ex.: Linux Mint) **não** deve editar diretamente a pasta sincronizada pelo Syncthing; alterações documentais voltam ao repositório principal após revisão e integração via Git.

## Economia de tokens

- Leia apenas os arquivos pertinentes e use checkpoints/handoff para retomar contexto.
- Evite reler o GDD ou o vault inteiros.
- Filtre logs com `Select-ArcaneLog.ps1` antes de enviar ao modelo.
- Use `git diff` para revisões incrementais e scripts para coletar dados determinísticos.
- Descubra ferramentas MCP uma vez por sessão.
- Mantenha relatórios concisos e pare loops repetitivos sem progresso.
- Ajuste modelo e esforço à complexidade; delegue somente com ganho concreto.

## Compatibilidade Windows e Linux Mint

- **Windows:** Unreal Engine 5.9.0, Unreal MCP, compilação C++, testes nativos, integração de Blueprints e scripts `.ps1` (PowerShell 5.1).
- **Linux Mint:** Antigravity, auditoria, revisão de código, documentação, planejamento e scripts Python 3 portáteis (`validate_arcane_docs.py`, `validate_task_closure.py`, `arcane_checkpoint.py`, `test_arcane_portable.py`).

## Métricas

Registre apenas métricas efetivamente disponíveis: modelo, nível de raciocínio, tempo de execução, tokens, tokens em cache, retrabalho, falhas, tentativas e resultado da tarefa. Não invente métricas, não estime custo monetário do plano ChatGPT Plus por tokens e mantenha credenciais e conteúdo privado fora do Git. Consulte `Scripts/README.md` para o coletor Codex CLI `0.179.0`.

[[Indice|Índice]]
