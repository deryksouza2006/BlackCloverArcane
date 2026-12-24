# Project Arcane

RPG de ação 3D offline em Unreal Engine 5.9.0 para Windows PC. C++ concentra regras centrais e Blueprints configuram apresentação. O GDD V1.0 está aprovado por Deryk.

## Entrada no projeto

1. Consulte [Estado Atual](<Docs/00 - Visao Geral/Estado Atual.md>) para branch, binário, tarefa, checkpoint e débitos.
2. Leia [AGENTS.md](AGENTS.md) e a tarefa no [backlog](<Docs/08 - Roadmap/Backlog por Sprint.md>). Consulte as notas pertinentes.
3. Execute powershell.exe -NoProfile -File Scripts/Test-ArcanePreflight.ps1 e preserve alterações locais antes de editar.

As Sprints 01 e 02 estão encerradas por decisão do desenvolvedor. A Sprint 02.5 trata infraestrutura, estabilidade e produtividade. O [roadmap](<Docs/08 - Roadmap/Roadmap.md>) organiza a V0.1 até a Sprint 07. Cada início requer autorização.

## Estrutura implementada

| Caminho | Conteúdo |
| --- | --- |
| Source/MeuProjeto/Arcane | Movimento, encontro, câmera, targeting, GAS, atributos, acertos, dano e quatro testes nativos. |
| Content/Arcane | Arena e Blueprints da Sprint 01 e variante em Sprint02. |
| Source/MeuProjeto/Variant_* | Variantes originais do template, incluindo seu próprio fluxo de combate. |
| Config | Configuração Unreal. O mapa inicial continua sendo o template de terceira pessoa. |
| Docs | Vault Obsidian por área, sincronizado pelo Syncthing. |
| Scripts | Automações PowerShell e configuração local opcional. |
| .codex | Perfis especializados e limites de concorrência. |
| Saved | Logs, checkpoints e recuperação locais ignorados pelo Git. |

## Ambiente e operação

Use Unreal Engine 5.9.0 e as ferramentas C++ de .vsconfig. Targets MeuProjetoEditor e MeuProjeto, Win64. Git e Git LFS devem estar no PATH. Instalação de LFS em uma nova cópia é uma operação explícita do responsável. Assets seguem .gitattributes.

[Scripts/README.md](Scripts/README.md) documenta parâmetros e códigos de saída. A engine é selecionada por parâmetro, configuração local ou registro. DryRun prepara comandos sem executar a engine. O build convencional usa até duas ações paralelas.

O [protocolo operacional](<Docs/07 - Agentes IA/Operacao e Colaboracao.md>) define sprints, recuperação e colaboração multi-IA. O [índice](Docs/Indice.md) reúne design, arquitetura e evidências.

## Arenas e pré-requisito operacional

L_ArcaneSprint01 fica em Content/Arcane/Maps. L_ArcaneSprint02 fica em Content/Arcane/Sprint02/Maps. Abrir no mapa padrão é uma configuração existente.

A DLL principal observada é anterior à correção de EndPlay. Build convencional do projeto principal com editor fechado é pré-requisito operacional da Sprint 03. A correção possui evidência histórica na cópia isolada. Estado Atual distingue encerramento das sprints e débitos técnicos.
