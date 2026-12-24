# Diretrizes para agentes no MeuProjeto

## Entrada e contexto

- Leia `Docs/00 - Visao Geral/Estado Atual.md`, confira o Git e localize a tarefa no backlog.
- Consulte somente as notas, decisões e fontes vinculadas à tarefa. A leitura integral do vault é reservada às auditorias autorizadas.
- Use `rg` com as exclusões de `.rgignore`. Históricos Syncthing, caches e Saved entram apenas em investigações direcionadas.
- Use Unreal Engine 5.9.0 no Windows, Git Bash como terminal padrão e scripts PowerShell para automação local.

## Desenvolvimento e segurança

- Siga o GDD e o escopo autorizado. Preserve trabalho local, recursos existentes e alterações de outros responsáveis.
- Use C++ nas regras centrais e Blueprints na configuração e apresentação. Priorize dados, eventos, modularidade e reutilização.
- Código e assets têm o Git como fonte de verdade, com binários em Git LFS. Documentação compartilhada fica em Docs pelo Obsidian e Syncthing.
- Commits, pushes, restaurações destrutivas e exclusão de arquivos importantes exigem autorização.
- Credenciais ficam fora do Git e das notas. Mantenha o Unreal MCP privado e preserve configurações globais.

## Unreal e validação

- Um agente por vez detém o editor. Registre responsável e reserva de mapas e Blueprints antes das edições.
- Use Unreal MCP nas operações do editor e descubra somente as ferramentas pertinentes. Registre indisponibilidade e alternativas.
- Live Coding é proibido para alterações estruturais, incluindo classes refletidas, propriedades, herança e assinaturas.
- Prefira build convencional com editor fechado. Salve assets e confira gravações pendentes antes de fechar. Avise antes de abrir novas instâncias ou janelas em tela cheia.
- Limite builds inicialmente a duas ações paralelas. Execute uma operação pesada por vez, incluindo editor, build e testes externos.
- Confira correspondência entre fontes e binário. Após alterações relevantes em C++, compile e execute os testes pertinentes conforme autorização.
- Revise referências, timers, delegates e ciclo de vida. Inclua encerramento de componentes na validação quando aplicável.
- Registre separadamente evidência histórica, execução atual, simulação e validação humana. Resultado de periférico físico exige teste real.
- Preserve checkpoint após etapas funcionais e antes de interrupções. Em crash, siga o protocolo focado nos arquivos envolvidos.

## Coordenação e encerramento

- Use o protocolo de sete etapas e o contrato em `Docs/07 - Agentes IA/Operacao e Colaboracao.md`.
- Delegue apenas com solicitação ou aprovação e benefício concreto. Limite a dois subagentes simultâneos. Subagentes estão proibidos de delegar.
- Atribua arquivos exclusivos e dependências antes de delegar. O principal integra e valida, evitando sobreposição no mesmo arquivo ou asset.
- Selecione modelo disponível e esforço por complexidade. Rotina delimitada usa esforço baixo, implementação e revisão comuns usam médio, problemas estruturais e diagnóstico difícil usam alto. Registre a seleção e eleve mediante evidência de necessidade.
- Perfis herdam modelo e esforço da sessão, salvo seleção explícita na tarefa. Disponibilidade depende do cliente e da conta.
- Relate resultado, arquivos, evidências e pendências de forma concisa. Atualize Estado Atual, decisões e handoff ao interromper ou concluir.
