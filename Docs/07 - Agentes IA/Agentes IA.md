# Agentes IA

Regras permanentes ficam em AGENTS.md. O [[07 - Agentes IA/Operacao e Colaboracao|protocolo]] define tarefas, recuperação e colaboração entre clientes. Comece pela tarefa e pelo [[00 - Visao Geral/Estado Atual|Estado Atual]].

## Perfis especializados do Codex

Os sete perfis em .codex/agents preservam responsabilidades específicas e herdam modelo/esforço da sessão. O principal escolhe explicitamente por complexidade quando necessário e registra no contrato. A alteração vale para carregamentos posteriores do cliente. Agentes já iniciados precisam receber o contrato atualizado.

| Perfil | Responsabilidade atribuída |
| --- | --- |
| architect | Arquitetura, contratos e dependências. Implementação depende do escopo. |
| gameplay | Regras C++ e testes. Assets exigem atribuição explícita. |
| unreal | MCP e configuração dos Blueprints/mapas reservados. |
| qa | Evidências, regressões e medições autorizadas. |
| documentation | Notas, links, decisões e handoff. |
| technical_artist | Materiais, animações e efeitos reservados. |
| world_designer | Planejamento e recursos de mundo autorizados. |

.codex/config.toml limita a dois subagentes simultâneos além do principal. max_depth 1 cobre o mecanismo que o suporta. AGENTS também proíbe delegação recursiva para clientes que não a impõem tecnicamente. Um agente detém a engine por vez.

## Modelo, esforço e consulta seletiva

Use esforço baixo em rotinas delimitadas, médio em implementação/revisão comum e alto em diagnóstico difícil ou mudanças estruturais. Escolha modelos disponíveis no cliente/conta. Registre mudanças e avalie duração, retrabalho e qualidade antes de generalizar preferências. Delegação depende de autorização e benefício concreto.

Leia notas/seções pertinentes. .rgignore exclui históricos Syncthing, caches e Saved das buscas normais. Logs entram por caminho explícito em diagnóstico. No MCP, descubra ferramentas pertinentes e limite as saídas ao objetivo.

## Métricas disponíveis

Codex CLI 0.179.0 foi confirmado localmente no Windows. `Scripts/Measure-ArcaneAIUsage.ps1` lê `token_usage_record` incremental, deduplica por `response_id`, trata campos/timestamps inválidos sem interromper a coleta e mantém ausências nulas. Outros clientes (Antigravity, Gemini, DeepSeek, Claude) ainda não possuem parser automático de sessão — registre métricas apenas quando efetivamente disponíveis no cliente, sem inventar valores nem estimar custo monetário do plano ChatGPT Plus.

Históricos incluem clientes de outras versões. Conteúdo de mensagens, credenciais e limites de plano são descartados. Consulte [[07 - Agentes IA/Operacao e Colaboracao|Operação e Colaboração]] e `Scripts/README.md`.

Referências oficiais consultadas na auditoria de 23/12/2026, [modo não interativo](https://learn.chatgpt.com/docs/non-interactive-mode) e [subagentes](https://learn.chatgpt.com/docs/agent-configuration/subagents). A Sprint 02.5 verifica o formato local instalado.

[[Indice|Índice]]
