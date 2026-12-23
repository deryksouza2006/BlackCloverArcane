# Sprint 01 — Arena e lock-on

## Abrir e testar

Abra [L_ArcaneSprint01](unreal-asset:/Game/Arcane/Maps/L_ArcaneSprint01.L_ArcaneSprint01) em `Content/Arcane/Maps` no Content Browser e inicie **Play In Editor**. Quinn surge em exploração e Manny fica do outro lado da arena.

| Ação | Teclado e mouse | Controle |
| --- | --- | --- |
| Movimento | WASD ou setas | Analógico esquerdo |
| Câmera livre em exploração | Mouse | Analógico direito |
| Alternar exploração e combate | F | Clique no analógico direito |
| Salto do template | Espaço | Botão inferior |

Em exploração, ande e orbite a câmera. Alterne para combate. Mova para frente para se aproximar de Manny, para trás para se afastar e lateralmente para contorná-lo. Alterne novamente para recuperar a câmera livre. Para reproduzir a perda automática sem chegar ao canto da arena, configure temporariamente `Maximum Lock Distance` para 1.400 cm no Blueprint da Quinn antes de iniciar PIE. Entre em combate e afaste-se até a câmera voltar ao modo livre. Volte ao alcance para poder adquirir o alvo novamente. Depois do teste, restaure o valor de 2.200 cm.

## Implementação

- `AArcanePrototypeCharacter` herda o personagem de terceira pessoa do template. Expõe estado, referência ao alvo e o evento `OnGameplayStateChanged` ao Blueprint. No combate, aplica movimento radial e lateral em relação ao oponente. Ao sair, restaura o modo de movimentação e retorna à distância e ao pivô de exploração.
- O lock-on procura o personagem elegível mais próximo na entrada em combate. Nesta arena, a tag de ator `ArcaneOpponent` marca Manny. Distância excessiva, remoção da tag, ocultação do ator ou destruição tornam o alvo inválido e fazem o jogador voltar à exploração. A linha de visão através do cenário ainda fica fora do critério de targeting.
- A câmera interpola a rotação, o pivô e a distância para enquadrar os dois combatentes. A geometria pode restringir a posição do pivô e encurtar o braço da câmera. No Blueprint da Quinn, as categorias Arcane permitem configurar alcance, velocidade de combate, enquadramento e limites nominais de distância. O spring arm conserva os ajustes de colisão e de exploração.
- O GameMode vale somente na arena e reutiliza o controlador do template. Quinn e Manny usam o Animation Blueprint de locomoção existente. Malhas e animações são configuradas nos Blueprints, permitindo substituição futura.

### Arquivos da sprint

- `Source/MeuProjeto/Arcane/ArcanePrototypeCharacter.h` e `ArcanePrototypeCharacter.cpp` definem a classe e suas regras. `ArcanePrototypeTests.cpp` registra a automação.
- [BP_ArcanePrototypeCharacter](unreal-asset:/Game/Arcane/Blueprints/BP_ArcanePrototypeCharacter.BP_ArcanePrototypeCharacter), [BP_ArcanePrototypeOpponent](unreal-asset:/Game/Arcane/Blueprints/BP_ArcanePrototypeOpponent.BP_ArcanePrototypeOpponent) e [BP_ArcanePrototypeGameMode](unreal-asset:/Game/Arcane/Blueprints/BP_ArcanePrototypeGameMode.BP_ArcanePrototypeGameMode) configuram os dois participantes e a sessão.
- [IA_ArcaneToggleCombat](unreal-asset:/Game/Arcane/Input/IA_ArcaneToggleCombat.IA_ArcaneToggleCombat) e [IMC_ArcanePrototype](unreal-asset:/Game/Arcane/Input/IMC_ArcanePrototype.IMC_ArcanePrototype) configuram a transição por Enhanced Input.
- A arena, o [[08 - Roadmap/Backlog por Sprint|backlog]], a nota de [[09 - Testes e Bugs/Testes e Bugs|testes]] e o [[Indice|índice]] completam a entrega.

## Testes realizados

| Verificação | Resultado |
| --- | --- |
| C++ no Unreal Editor 5.9.0 | Live Coding compilou e aplicou a classe e o enum. O erro inicial C4458, por uma variável local que ocultava um membro herdado, foi corrigido antes da compilação bem-sucedida. O UBT registrou aviso sobre a versão preferida do compilador do Visual Studio. |
| Blueprints | Compilação bem-sucedida de personagem, oponente e GameMode. Mapa salvo e reaberto com o GameMode correto. |
| Automação `ProjectArcane.Prototype.EncounterAndLockOn` | 1 aprovado, 0 falhas. Cobriu transições, seleção do oponente mais próximo marcado, expansão e restauração da câmera, perda por alcance, destruição do alvo e aquisição posterior. A destruição gerou um aviso do contexto do mundo transitório usado pelo teste. |
| Entrada em PIE | Injeção de W, S, D, eixo horizontal do mouse, movimento e câmera pelos analógicos e clique no analógico direito. Soltar W parou o movimento. F e clique no analógico direito alternaram o estado. |
| Movimento e alvo em PIE | Após a entrada em combate, W reduziu a separação de cerca de 686 para 565 cm, S aumentou para 767 cm e D produziu cerca de 247 cm de deslocamento lateral. Afastar Manny para fora do alcance limpou o alvo, preservou o mapa e restaurou a exploração. Ao reposicioná-lo, foi possível adquirir o alvo novamente. |
| Câmera em PIE | Projeção e captura do viewport confirmaram os dois combatentes no quadro. Ao mover Manny lateralmente, o yaw se reajustou em cerca de 39°. O braço nominal chegou ao limite de 1.600 cm no teste com maior separação. A correção de colisão no muro oeste foi observada em exploração e em combate. |

## Aprovação manual do diretor

Deryk aprovou a Sprint 01 após a validação manual. Todos os testes de teclado e mouse foram aprovados. O teste com controle físico também foi realizado como parte dessa validação.

| Critério | Nota |
| --- | --- |
| Fluidez da movimentação | 9/10 |
| Responsividade dos controles | 9/10 |
| Enquadramento da câmera | 8/10 |
| Lock-on | 7/10 |
| Suavidade das transições | 9/10 |
| **Média** | **8,4/10** |

## Pendências

- Refinar o lock-on e o enquadramento da câmera em sprints futuras. O item está no [[08 - Roadmap/Backlog por Sprint#Refinamento após a Sprint 01|backlog]].
- Avaliar as animações de recuo e deslocamento lateral com a locomoção provisória. A medição de desempenho da V0.1 acompanha a validação do duelo completo.
## Compilação convencional e automação

- **Build aprovado.** O Unreal Build Tool compilou `MeuProjetoEditor Win64 Development` com o editor fechado e `-NoHotReloadFromIDE`. Compilou `ArcanePrototypeCharacter.cpp` e `ArcanePrototypeTests.cpp`, vinculou `UnrealEditor-MeuProjeto.dll` e registrou `Result: Succeeded`. O aviso sobre a versão preferida do compilador do Visual Studio voltou a aparecer.
- **Automação aprovada.** O editor de linha de comando carregou a DLL convencional e executou o filtro `ProjectArcane.Prototype`. O único teste, `ProjectArcane.Prototype.EncounterAndLockOn`, retornou `Result={Success}`. A fila encerrou com `Automation Test Queue Empty 1 tests performed` e status 0.
- **Diagnóstico do log local** `Saved/Logs/Sprint01-Automation.log`. Nas linhas 1808–1821, 14 mensagens `Condition failed` aparecem durante os smoke tests de inicialização da engine, antes de entrar na fila do Arcane. As mensagens genéricas do adaptador de testes de baixo nível não informam o teste nem a expressão que falhou. O mesmo bloco também apareceu na inicialização do editor interativo. Na linha 2307, o AI Assistant tentou abrir um `WebBrowserWindow`. O WebBrowser retorna uma janela nula quando a aplicação não pode renderizar, condição desta execução com `-NullRHI`.
- **Aviso do teste do Arcane.** A destruição de um adversário no mundo transitório emitiu `UWorld::DestroyActor: World has no context!`. O aviso consta nos eventos do teste (linhas 2465–2467), que passou. Nenhuma falha do protótipo foi registrada nessa execução.

[[09 - Testes e Bugs/Prototipo V0.1|Critérios da V0.1]] · [[Indice|Índice do projeto]]
