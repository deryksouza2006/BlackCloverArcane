# Diretrizes para agentes no Project Arcane

## Entrada e economia de tokens

- Leia `Docs/00 - Visao Geral/Estado Atual.md`, confira o Git e localize apenas a tarefa ativa.
- Use checkpoints para retomar contexto. Não releia o GDD ou o vault inteiros fora de auditoria autorizada.
- Use `rg` (quando disponível) com `.rgignore`. Em Linux sem `rg`, use `git grep`. Filtre logs antes de ler.
- Prefira `git diff` incremental e scripts determinísticos para dados de Git, datas, arquivos e validações.
- Descubra ferramentas MCP apenas uma vez por sessão. Interrompa loops repetitivos sem progresso.

## Desenvolvimento e segurança

- Siga o GDD e o escopo autorizado. Preserve trabalho local, backups e alterações de outros responsáveis.
- Use C++ nas regras centrais e Blueprints na configuração e apresentação.
- Git é fonte de verdade de código e assets (binários em Git LFS). Obsidian/Syncthing sincroniza `Docs` no vault principal; não edite a pasta sincronizada diretamente a partir de uma cópia/branch isolada.
- Commits, pushes, restaurações destrutivas e exclusão de arquivos/backups exigem autorização.
- Credenciais ficam fora do Git e das notas. Mantenha Unreal MCP privado e preserve configurações globais.

## Unreal e ambientes

- Windows executa Unreal Engine 5.9.0, MCP, build C++, testes nativos e integração de Blueprints (PowerShell 5.1 / Git Bash).
- Linux Mint apoia auditoria, revisão, documentação, planejamento e scripts portáteis Python (stdlib).
- Um agente por vez detém o editor e cada mapa/Blueprint reservado.
- Live Coding é proibido para alterações estruturais. Prefira build convencional com editor fechado (até 2 ações paralelas) e uma operação pesada por vez.
- Diagnostique patches residuais `*_patch_*.dll` sem excluí-los automaticamente. Encerre apenas processos iniciados pela própria automação.
- Salve assets antes de fechar o editor. Avise antes de abrir novas instâncias ou janelas em tela cheia.
- Separe evidência histórica, validação estática, execução atual, simulação e validação humana. Periférico físico exige teste real.

## Tarefas, checkpoints e encerramento

- Siga o protocolo em `Docs/07 - Agentes IA/Operacao e Colaboracao.md`.
- Estados permitidos: `Planejada`, `Em andamento`, `Em validação`, `Bloqueada`, `Concluída`, `Aguardando aprovação humana`.
- Atualize somente os documentos relevantes ao tipo de tarefa ao encerrar. Nenhuma tarefa vira `Concluída` sem os registros obrigatórios validados por `Scripts/validate_task_closure.py`.
- Registre checkpoints leves nos momentos obrigatórios (risco, etapa funcional, bloqueio, interrupção, handoff, fim de sessão/tarefa). Não prometa checkpoint após interrupção abrupta.
- Delegue apenas com aprovação e benefício concreto. Limite: 2 subagentes simultâneos, sem delegação recursiva.
- Selecione modelo/esforço proporcional à complexidade. Registre métricas apenas quando disponíveis; não invente valores nem estime custo do ChatGPT Plus por tokens.
- Estado mutável (branch, base, tarefa, checkpoint, binários, bloqueios) vive somente em `Docs/00 - Visao Geral/Estado Atual.md`.
