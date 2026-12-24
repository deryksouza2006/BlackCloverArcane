# Incidente da Sprint 02

## Leitura do histórico

Registro histórico dos incidentes e da recuperação em 23/12/2026 BRT. As seções iniciais descrevem o estado encontrado naquele momento. Retomada no projeto principal e Falha posterior registram eventos seguintes. A Sprint 02 está encerrada por decisão do desenvolvedor comunicada em 24/12. O estado vigente e OP01 estão em [[00 - Visao Geral/Estado Atual|Estado Atual]]. O protocolo permanente está em [[07 - Agentes IA/Operacao e Colaboracao#Recuperação focada de crash|recuperação focada]].

## Diagnóstico

Em 23/12/2026, o editor encerrou durante a aplicação do Live Coding. O relatório do processo registra `EXCEPTION_ACCESS_VIOLATION` no endereço nulo e mostra `Z_Construct_UPackage__Script_MeuProjeto` em `UnrealEditor_MeuProjeto_patch_0`, chamado pelo Live Coding. O ponto de falha durante o registro do pacote de reflexão está confirmado. A causa interna do acesso nulo permanece inconclusiva.

Relatórios separados mostram o ensure `NvapiStatus == NVAPI_OK` em D3D12RayTracing tanto antes quanto após o incidente. O relatório fatal informa `bIsOOM=0` e cerca de 5,5 GiB de RAM disponíveis na captura. A evidência atribui a falha fatal ao caminho do Live Coding, sem vínculo demonstrado com aquele ensure, esgotamento de memória, regras de dano ou código de Blueprint.

## Preservação e recuperação

- A branch local `feature/sprint-02-combat-foundation` parte de `5f7ae4a`, também retornado pelo GitHub para `main`. No inventário inicial havia 7 arquivos rastreados modificados, 18 arquivos novos e nenhum arquivo excluído. Os 25 arquivos foram copiados e conferidos por SHA-256 em `Saved/Recovery/Sprint02-20261223-050531`, com manifesto e patch rastreado.
- A arena da Sprint 01 e seus seis pacotes permanecem iguais ao commit aprovado. O Git LFS local validou os ponteiros e os objetos desse commit. Os sete novos pacotes da Sprint 02 têm assinatura de pacote Unreal e apareceram no registro de assets. `Saved/Autosaves` continha apenas o manifesto sem pacotes recuperáveis, e `Saved/Backup` estava ausente.
- Na abertura inicial da recuperação, o editor mostrou o mapa padrão de terceira pessoa. A [arena Sprint 02](unreal-asset:/Game/Arcane/Sprint02/Maps/L_ArcaneSprint02.L_ArcaneSprint02) estava salva. Aquele processo ainda carregava o binário da Sprint 01 e não disponibilizava a nova classe nativa. As seções posteriores registram a integração realizada.
- O registro de assets resolveu 62 pacotes locais por arena na busca recursiva de dependências, sem pacote local ausente. As referências fora de `/Game` usam os montes existentes Engine, ACLPlugin e ControlRig. A inspeção no editor não deixou pacotes de conteúdo pendentes de gravação.

## Regressão da Sprint 01

O mapa abriu com Quinn e Manny. Os três Blueprints associados foram carregados e compilados no editor. Em PIE, WASD, mouse, eixo e clique de controle injetados responderam. A alternância por F, o lock-on, a aproximação, o afastamento e a movimentação lateral mantiveram os dois combatentes no quadro no trecho aberto. O lock-on foi liberado ao ultrapassar o alcance. A câmera corrigiu colisão junto ao muro oeste. O teste `ProjectArcane.Prototype.EncounterAndLockOn` passou no editor (1 teste, 0 falhas), com o aviso conhecido de destruição no mundo transitório. Controle físico exige uma execução manual nesta recuperação.

## Auditoria inicial da Sprint 02

| Área | Estado encontrado após reabrir |
| --- | --- |
| GAS, ASC, Attribute Set, inicialização, vida, mana, ataques e defesas | Implementados no código e ainda sem validação no binário carregado. |
| Efeitos, tags, aplicação centralizada e eventos de derrota | Implementados em C++. A execução dos testes aguardava o binário convencional. |
| Hurtboxes, caixa ofensiva, colisão, duração, autoacerto e duplicidade | Implementados por componentes. A detecção integrada aguardava o binário e os Blueprints. |
| Ações de ataque e mapeamento | Assets salvos. A ligação com as ações da classe nativa ainda precisava ser aplicada aos Blueprints. |
| Personagens e arena | Parcial. O mapa referencia os Blueprints locais, mas o jogador ainda herda a classe da Sprint 01 e o oponente ainda não implementa GAS. |
| Testes de atributos e de janela de golpe | Implementados em C++. O teste de lock-on permaneceu disponível no editor reaberto. |

## Compilação convencional e testes após a recuperação

O UBT compilou e vinculou `MeuProjetoEditor Win64 Development` em uma cópia isolada do projeto sob `Saved/BuildValidation`, com `-NoHotReloadFromIDE` e até duas ações simultâneas. A compilação final saiu com código 0. O executável de linha de comando usou a DLL dessa cópia. O editor principal manteve o binário estável.

Foram acrescentadas verificações para potência zero e não finita, expiração da janela e o percurso entre dois atores nativos, hurtbox e alteração de vida pelo GAS. A primeira execução da suíte ampliada saiu com código 3 porque o teste de expiração avançava um mundo transitório sem contexto registrado. O contexto foi registrado na preparação do teste. A verificação de expiração foi mantida.

| Teste externo `ProjectArcane.Prototype` | Resultado final | Evidência |
| --- | --- | --- |
| `Combat.AttributesAndDamage` | Success | Atributos iniciais, limites, notificações, dano físico e mágico, mitigação, rejeição de potência inválida e autoacerto, derrota única e bloqueio após derrota. |
| `Combat.CombatantIntegration` | Success | Dois atores nativos iniciaram com vida 1.000 e mana 100. O ataque fora do alcance preservou a vida. O contato repetido no alcance deixou o alvo com 933,3 de vida, sem dano ao atacante. |
| `EncounterAndLockOn` | Success | Regressão dos estados, targeting e câmera da Sprint 01. |
| `StrikeWindow` | Success | Alcance, filtros de alvo, múltiplas hurtboxes, deduplicação, encerramento, expiração e novo golpe válido. |

A execução final saiu com código **0**, com 4 testes concluídos. Evidências locais em `Saved/Logs/Sprint02-Recovery-Build-Final.log`, `Saved/Logs/Sprint02-Recovery-Automation.log` (primeira execução) e `Saved/Logs/Sprint02-Recovery-Automation-Final.log`. A inicialização headless voltou a registrar os smoke tests genéricos da engine e o aviso do navegador do AI Assistant em NullRHI. O GAS avisou que procura Gameplay Cues em todo `/Game` por falta de caminho específico. O teste da Sprint 01 manteve o aviso conhecido do mundo transitório.

## Linha de base de desempenho

Medição da Sprint 01 no projeto principal, em PIE no viewport de **969 × 550**, com DX12, qualidade de escalabilidade 3 nos grupos medidos e `r.ScreenPercentage=0` (configuração automática do viewport em uso). A amostra incluiu movimento, alternância de estado e lock-on. A automação externa e a compilação já tinham terminado.

| Métrica | Medição |
| --- | ---: |
| Duração e amostras de quadro | 12,0 s, 1.350 frames |
| FPS médio | 112,2 |
| Tempo de quadro médio, p95 e máximo | 8,92 ms, 10,39 ms e 43,36 ms |
| CPU total e CPU do editor | 48,1% e 33,4% |
| GPU e VRAM no adaptador | 77,9% e 5.329 MiB de 8.192 MiB |
| RAM em uso no sistema e residente do editor | 8,77 GiB e 1,96 GiB |

Os contadores do sistema foram amostrados 10 vezes ao redor da captura, em 19,5 s. Um novo PIE restaurou posições e estado de exploração. A medição não certifica a meta de 1080p a 60 FPS. A sessão repetida de combate com dano e a estabilidade da Sprint 02 em 1080p ainda precisam ser medidas.

## Retomada no projeto principal

O build convencional do projeto principal foi confirmado no log `Saved/Logs/Sprint02-Main-Conventional.log` antes de alterar os Blueprints. Quinn e Manny foram ligados a `AArcaneSprint02Character`. As ações de combate e o GameMode foram configurados, compilados e salvos. O mapa reabriu em outra sessão do editor com essas referências e sem pacotes pendentes de gravação. Os assets da Sprint 01 mantiveram os mesmos bytes do commit aprovado.

## Falha posterior na limpeza do componente

Uma segunda exceção, distinta da falha anterior do Live Coding, foi registrada em `Saved/Crashes/UECC-Windows-DF4E68A24DF7CF1746A4A994B8EB639E_0001`. O relatório mostra `EXCEPTION_ACCESS_VIOLATION` lendo `0x278` em `UArcaneStrikeComponent::EndPlay`. A linha obtinha o gerenciador de timers por `GetWorld()` sem verificar se o mundo ainda existia. O log mostra que a falha ocorreu durante a criação de outra sessão PIE, após ciclos de abertura e encerramento. A evidência é compatível com limpeza de um componente que já havia perdido o acesso ao mundo.

O cancelamento agora consulta o gerenciador somente se houver mundo e timer válido. Ele também invalida o identificador local quando o mundo já se desligou. A mudança ficou nos corpos dos métodos C++. Depois da correção, foram executados quatro combates completos com reinício de PIE e a automação do namespace passou novamente. O [[09 - Testes e Bugs/Sprint 02 - Fundacao de Combate#Estado de validação|registro da Sprint 02]] reúne os resultados da arena.

[[09 - Testes e Bugs/Sprint 02 - Fundacao de Combate|Fundação de combate]] · [[09 - Testes e Bugs/Testes e Bugs|Testes e bugs]]
