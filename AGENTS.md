# Diretrizes para agentes no MeuProjeto

## Ambiente

- Use Unreal Engine 5.9 em uma estação de desenvolvimento Windows.
- Trabalhe com uma arquitetura híbrida de C++ e Blueprints.
- Use o Unreal MCP para operações no editor.
- Use Git e Git LFS para versionamento.
- Use Obsidian e Syncthing para a documentação compartilhada.
- Use Git Bash como terminal padrão.

## Regras de desenvolvimento

- Consulte a documentação relevante em `Docs/` antes de implementar uma tarefa.
- Use C++ para sistemas centrais e lógica complexa.
- Use Blueprints para configurações, animações, integração visual e especializações de classes.
- Priorize uma arquitetura modular, reutilizável e orientada a dados.
- Evite dependências circulares e código duplicado.
- Preserve os recursos existentes.
- Mantenha a implementação dentro do escopo aprovado.

## Regras de validação

- Compile após alterações relevantes em C++.
- Valide as alterações efetuadas pelo Unreal MCP.
- Execute testes quando aplicáveis.
- Apresente evidências antes de declarar uma funcionalidade concluída.
- Documente erros, limitações e pendências.

## Versionamento

- Revise o estado do Git antes de modificar arquivos.
- Use Git LFS para assets binários.
- Preserve as alterações de outros agentes.
- Obtenha autorização antes de fazer commits, pushes ou operações destrutivas.

## Gestão de conhecimento

- Consulte apenas os documentos necessários para cada tarefa, economizando contexto.
- Atualize a documentação quando uma implementação alterar uma decisão técnica.
- Registre as decisões técnicas e seus motivos.
- Baseie-se nos requisitos documentados. Solicite esclarecimento se faltar um requisito ou houver uma dúvida relevante.

## Subagentes

- Delegue somente quando houver solicitação explícita ou aprovação.
- Priorize tarefas independentes.
- Evite alterações simultâneas no mesmo arquivo, Blueprint ou mapa.
- Retorne relatórios objetivos e resumidos.
- O agente principal é responsável pela integração e pela validação final.

## Segurança

- Mantenha credenciais fora do Git e da documentação.
- Mantenha o servidor Unreal MCP restrito ao acesso privado.
- Obtenha autorização antes de excluir arquivos importantes.
