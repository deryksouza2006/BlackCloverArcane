# MeuProjeto

Projeto Unreal Engine em C++ para Windows. O módulo de runtime `MeuProjeto` tem dois targets do Unreal Build Tool, `MeuProjeto` (Game) e `MeuProjetoEditor` (Editor).

## Ambiente verificado

| Componente | Versão ou configuração |
| --- | --- |
| Unreal Engine | Associação `5.9` no projeto. Editor em execução com `5.9.0-61469031+++UE5+Release-5.9`. |
| Sistema operacional | Windows 11 Home de 64 bits, build 26200. |
| Ferramentas C++ | Visual Studio 2026 Build Tools `18.13.12514.329`. O arquivo `.vsconfig` lista os componentes do ambiente. |
| Windows SDK | `10.0.26100.0`, detectado pelo Unreal Build Tool nos logs locais. |
| Git | Git for Windows `2.53.0.windows.1` e Git LFS `3.7.1`. |
| Unreal MCP | Conexão validada com uma consulta Python de leitura que retornou a versão do editor e o caminho do projeto aberto. |

## Estrutura

| Caminho | Conteúdo |
| --- | --- |
| `MeuProjeto.uproject` | Descritor do projeto. Declara Modeling Tools Editor Mode (editor), StateTree, GameplayStateTree, Control Rig e Full Body IK. |
| `Source/` | Código C++, regras do módulo e targets. Inclui as variantes existentes Combat, Platforming e Side Scrolling. |
| `Config/` | Arquivos INI com as configurações padrão do projeto. |
| `Content/` | Pacotes da Unreal, incluindo mapas, atores e objetos externos. No inventário inicial havia 749 arquivos `.uasset` e quatro `.umap`. |
| `Docs/` | Pasta reservada para documentação e futura integração com Obsidian. |

## Uso local

1. Use o Unreal Engine 5.9 e os componentes de C++ indicados no `.vsconfig`.
2. Abra `MeuProjeto.uproject` no Unreal Editor. Para trabalhar no código, gere os arquivos de projeto do Visual Studio a partir do `.uproject` e use o target `MeuProjetoEditor` para Win64 em Development.
3. Em cada cópia de trabalho, instale o Git LFS e execute `git lfs install --local` antes de adicionar assets ao Git.

O `.gitattributes` encaminha pacotes Unreal e formatos binários de arte, áudio e vídeo ao Git LFS. O `.gitignore` exclui caches, saídas de build, soluções geradas e configurações locais das IDEs. O `.vsconfig` pode ser versionado.

A preparação inicial criou o repositório local na branch `main`. O primeiro commit depende de aprovação. A configuração do Obsidian e a validação de uma compilação limpa ficam para uma etapa posterior.
