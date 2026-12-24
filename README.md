# Project Arcane

RPG de ação 3D offline em Unreal Engine 5.9.0 para Windows PC. C++ concentra regras centrais e Blueprints configuram apresentação. O GDD V1.0 está aprovado por Deryk.

## Entrada no projeto

1. Consulte [Estado Atual](<Docs/00 - Visao Geral/Estado Atual.md>) para branch, binários, tarefa ativa, checkpoint, bloqueios e próxima ação autorizada.
2. Leia [AGENTS.md](AGENTS.md) e o registro da tarefa ou item no [backlog](<Docs/08 - Roadmap/Backlog por Sprint.md>).
3. Preserve alterações locais antes de editar. No Windows, rode `powershell.exe -NoProfile -File Scripts/Test-ArcanePreflight.ps1`; no Linux/Windows com Python 3, use `python3 Scripts/validate_arcane_docs.py`.

As Sprints 01, 02 e 02.5 estão encerradas. O [roadmap](<Docs/08 - Roadmap/Roadmap.md>) organiza a V0.1 até a Sprint 07. Cada início exige autorização.

## Estrutura

| Caminho | Conteúdo |
| --- | --- |
| Source/MeuProjeto/Arcane | Movimento, encontro, câmera, targeting, GAS, atributos, acertos, dano e quatro testes nativos. |
| Content/Arcane | Arena e Blueprints da Sprint 01 e variante em Sprint02. |
| Source/MeuProjeto/Variant_* | Variantes originais do template. |
| Config | Configuração Unreal (mapa inicial ainda é o template de terceira pessoa). |
| Docs | Vault Obsidian sincronizado pelo Syncthing no repositório principal. |
| Scripts | Automações Windows PowerShell 5.1 e utilitários portáteis Python 3 (stdlib). |
| .codex | Perfis especializados do Codex e limites de concorrência. |
| Saved | Logs, recibos, checkpoints e recuperação locais ignorados pelo Git. |

## Ambientes

- **Windows:** Unreal Engine 5.9.0, ferramentas C++ de `.vsconfig`, Unreal MCP, builds (`MeuProjetoEditor` / `MeuProjeto`, Win64), testes nativos e Git LFS.
- **Linux Mint:** Antigravity, auditoria, revisão, documentação, planejamento e scripts portáteis Python 3 (sem exigir engine ou PowerShell).

Consulte [Scripts/README.md](Scripts/README.md) para parâmetros e códigos de saída, [Operação e Colaboração](<Docs/07 - Agentes IA/Operacao e Colaboracao.md>) para o protocolo contínuo de documentação/multi-IA e o [índice](Docs/Indice.md) para navegação.
