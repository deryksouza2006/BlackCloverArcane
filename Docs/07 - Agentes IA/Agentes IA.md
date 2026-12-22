# Agentes IA

Voltar ao [[Indice|índice do projeto]].

As diretrizes completas estão no arquivo `AGENTS.md` na raiz do projeto.

- **Ambiente.** Unreal Engine 5.9 no Windows, com C++, Blueprints e Unreal MCP. Use Git Bash como terminal padrão, Git e Git LFS para versionamento, e Obsidian com Syncthing para a documentação.
- **Desenvolvimento.** Consulte as notas pertinentes antes de implementar. Reserve C++ para sistemas centrais e lógica complexa. Use Blueprints para configuração, animações, integração visual e especializações. Priorize módulos reutilizáveis e orientados a dados, evite duplicação e ciclos e preserve os recursos existentes dentro do escopo aprovado.
- **Validação.** Compile alterações relevantes em C++, valide mudanças feitas pelo MCP e execute testes quando aplicáveis. Apresente evidências e registre erros, limitações e pendências.
- **Git.** Verifique o estado do repositório antes de editar, preserve o trabalho de outros agentes e use LFS para assets binários. Commits, pushes e operações destrutivas exigem autorização.
- **Conhecimento.** Consulte apenas a documentação necessária, registre decisões técnicas e suas razões e atualize as notas quando uma implementação mudar uma decisão. Esclareça dúvidas relevantes e requisitos ausentes.
- **Delegação.** Use subagentes somente mediante solicitação explícita ou aprovação. Distribua tarefas independentes, evite edições simultâneas no mesmo recurso e mantenha os relatórios breves. O agente principal integra e valida o trabalho.
- **Segurança.** Mantenha credenciais fora do Git e da documentação, preserve o acesso privado ao MCP e obtenha autorização antes de excluir arquivos importantes.

## Perfis especializados do Codex

O Codex CLI 0.179.0 carrega os perfis do projeto em `.codex/agents/`. Cada perfil segue o `AGENTS.md` da raiz. O arquivo `.codex/config.toml` limita a sessão a dois subagentes simultâneos além do agente principal. No modo V1, `max_depth = 1` impede que subagentes criem outros agentes. No V2 essa opção não se aplica, por isso os perfis também instruem cada subagente a trabalhar sem delegar.

| Perfil | Modelo e esforço | Responsabilidade e limite |
| --- | --- | --- |
| `architect` | GPT-6.2 Sol · High | Planeja a arquitetura e revisa dependências. Implementação exige autorização no escopo da tarefa. |
| `gameplay` | GPT-6.2 Sol · High | Implementa sistemas aprovados em C++ e Blueprints e valida as mudanças. Preserva mecânicas fora do escopo. |
| `unreal` | GPT-6.2 Sol · High | Usa o Unreal MCP para inspecionar, criar e configurar Blueprints e assets autorizados. Valida o resultado no editor. |
| `world_designer` | GPT-6.2 Sol · Medium | Organiza exploração, mapas, NPCs e missões a partir do design documentado. Edições no mapa exigem autorização no escopo. |
| `technical_artist` | GPT-6.2 Sol · High | Trabalha com materiais, shaders, animações, Niagara e otimização visual. Preserva a lógica de gameplay. |
| `qa` | GPT-6.2 Sol · Medium | Executa testes, investiga bugs e mede regressões e desempenho. Corrige recursos somente quando a tarefa inclui essa autorização. |
| `documentation` | GPT-6 Luna · Medium | Atualiza as notas do Obsidian e registra decisões técnicas confirmadas. Atua em `Docs/`. |

## Como invocar

Abra uma sessão do Codex CLI na raiz confiável do projeto. Peça ao agente principal para delegar pelo nome e informe o escopo. Use `/subagents` para acompanhar as sessões. O Unreal MCP precisa estar disponível na sessão principal que delegar uma tarefa de editor.

| Perfil | Exemplo de pedido ao agente principal |
| --- | --- |
| `architect` | Peça ao `architect` para revisar as dependências do módulo indicado e listar os riscos. |
| `gameplay` | Delegue ao `gameplay` a implementação do sistema aprovado descrito na nota indicada. |
| `unreal` | Peça ao `unreal` para inspecionar o Blueprint indicado usando o Unreal MCP e relatar a configuração atual. |
| `world_designer` | Peça ao `world_designer` para revisar o mapa e as missões indicadas com base nas notas de design. |
| `technical_artist` | Peça ao `technical_artist` para avaliar os materiais e o desempenho visual da cena indicada. |
| `qa` | Peça ao `qa` para executar os testes indicados e registrar evidências de regressão. |
| `documentation` | Delegue ao `documentation` o registro da decisão aprovada na nota indicada. |

Referências oficiais: [Subagentes do Codex](https://learn.chatgpt.com/docs/agent-configuration/subagents) e [esquema do Codex CLI 0.179.0](https://raw.githubusercontent.com/openai/codex/rust-v0.179.0/codex-rs/core/config.schema.json).
