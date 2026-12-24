# Sprint 02 — Fundação de combate

## Encerramento e evidências históricas

Sprint encerrada por decisão do desenvolvedor, comunicada na autorização da Sprint 02.5 em 24/12/2026. Os resultados descrevem execuções de 23/12 BRT. Débitos e pré-requisito de build foram transferidos para [[10 - Decisoes Tecnicas/Requisitos Pendentes#Débitos técnicos e pré-requisitos operacionais|registro próprio]]. [[00 - Visao Geral/Estado Atual|Estado Atual]] identifica fontes/binários. A [[09 - Testes e Bugs/Rastreabilidade V0.1#Sprint 02 e requisitos específicos|matriz]] lista classes, critérios e testes. O roteiro manual permanece como referência para futuras validações autorizadas.

Implementação versionada em d9b207e8155b38b68553923e6f362b29eb525d8d, mensagem feat: implement combat foundation and gameplay attributes. O commit reúne 19 arquivos de fontes, configuração GAS e assets. Documentação revisada/consolidada integra o commit da Sprint 02.5.

O [[09 - Testes e Bugs/Incidente Sprint 02|incidente da Sprint 02]] registra o estado recuperado e a validação da base. O roteiro abaixo é para a variante com os Blueprints ligados à classe de combate.

## Arena e controles

Abra [L_ArcaneSprint02](unreal-asset:/Game/Arcane/Sprint02/Maps/L_ArcaneSprint02.L_ArcaneSprint02) e inicie **Play In Editor**. Use **F** ou o clique no analógico direito para entrar em combate. Pressione **G** ou **X (botão esquerdo)** para testar dano físico. Pressione **H** ou **Y (botão superior)** para testar dano mágico. O mapeamento está em [IMC_ArcaneSprint02](unreal-asset:/Game/Arcane/Sprint02/Input/IMC_ArcaneSprint02.IMC_ArcaneSprint02).

1. Ative o combate na posição inicial e tente um golpe. A distância inicial deixa Manny fora da caixa de ataque.
2. Aproxime-se com **W** ou o analógico esquerdo e alterne os golpes. A mensagem informa alvo, tipo e quantidade de dano, vida, mana e identificador da execução.
3. Repita até a vida do adversário chegar a zero e confirme a mensagem de derrota. Um novo contato com o adversário derrotado deve mostrar dano zero.
4. Para alterar parâmetros, abra os defaults do [personagem jogável](unreal-asset:/Game/Arcane/Sprint02/Blueprints/BP_ArcaneSprint02Character.BP_ArcaneSprint02Character) ou do [oponente](unreal-asset:/Game/Arcane/Sprint02/Blueprints/BP_ArcaneSprint02Opponent.BP_ArcaneSprint02Opponent). As categorias Arcane expõem os atributos, a caixa de ataque, a janela e a escala da defesa. A opção de depuração fica no componente ArcaneStrikeDetector.

## Atributos e regra provisória

| Atributo | Valor inicial |
| --- | ---: |
| Vida atual e máxima | 1.000 |
| Mana atual e máxima | 100 |
| Ataque físico e mágico | 100 |
| Defesa física e mágica | 50 |

O GAS inicia os combatentes por um Gameplay Effect instantâneo. Cada contato elegível é encaminhado para a resolução GAS, que aplica o efeito de dano com os valores físicos ou mágicos correspondentes. O dano provisório é **potência × ataque × K ÷ (K + defesa)**, com potência inicial 1 e K inicial 100. A defesa tem efeito gradual e K ajusta a intensidade da mitigação. Com os atributos iniciais, ambos os golpes causam aproximadamente 66,67 de dano antes do limite da vida. A mana permanece inalterada durante esses golpes de teste.

A janela padrão dura 0,12 s. A caixa alcança 185 cm a partir da origem, tem 90 cm de largura e 130 cm de altura e acompanha a rotação do atacante. A detecção usa hurtboxes consultáveis, aceita um contato por alvo durante cada execução e gera um novo identificador para cada golpe. FArcaneCombatEffects rejeita dano inválido, autoacerto e dano contra alvo derrotado. O Attribute Set limita os recursos e publica a derrota ao cruzar zero pela primeira vez.

## Estado de validação

O build convencional do projeto principal passou antes da integração. Os Blueprints de Quinn, Manny e do GameMode foram compilados e salvos. Uma nova sessão do editor reabriu o mapa com os dois combatentes derivados de `AArcaneSprint02Character`, com as ações de ataque e com o mapeamento de alternância persistidos.

Uma falha posterior no encerramento de um componente durante a abertura de outro PIE foi corrigida. O [[09 - Testes e Bugs/Incidente Sprint 02#Falha posterior na limpeza do componente|registro do incidente]] detalha a causa e a correção. Após o ajuste, quatro ciclos de combate e reinício de PIE foram concluídos no mesmo processo do editor. O quarto foi seguido pela execução de todo o namespace `ProjectArcane.Prototype`. Os testes `Combat.AttributesAndDamage`, `Combat.CombatantIntegration`, `EncounterAndLockOn` e `StrikeWindow` passaram. O aviso conhecido do mundo transitório apareceu em `EncounterAndLockOn`. Dois ciclos finais em janelas flutuantes também foram encerrados durante uma tentativa de golpe, sem reproduzir o crash.

Em cada combate, F ou clique injetado do analógico direito adquiriu Manny. O golpe fora do alcance preservou **1.000 de vida**. G reduziu a vida para **933,33** e H para **866,67**. Manter o primeiro golpe pressionado por 0,28 s registrou uma aplicação. A automação de atributos verificou separadamente defesa física e mágica com valores diferentes. A derrota ocorreu uma vez por combate, e outro contato causou zero de dano. Vida de Quinn e mana dos dois combatentes permaneceram nos valores iniciais.

## Captura em 1920 × 1080

Uma compilação convencional da correção passou na cópia isolada. A execução separada da arena usou a DLL dessa compilação e os assets salvos do projeto principal. A resolução foi **1920 × 1080**, com DX12, escala de renderização de 100%, VSync desligado e sem limitador de FPS. O log registrou erro por alcance, acertos dos dois tipos, derrota e dois contatos posteriores com dano zero. A execução encerrou com código 0.

| Amostra do CSV | Quadros e duração | FPS médio | Tempo médio | P95 | Máximo |
| --- | --- | ---: | ---: | ---: | ---: |
| Captura completa | 2.400 quadros, 57,8 s | 41,52 | 24,08 ms | 20,81 ms | 913,03 ms |
| Primeiro acerto até os contatos pós-derrota | 211 quadros, 3,55 s | 59,47 | 16,82 ms | 21,03 ms | 25,62 ms |

O pico fora do trecho de golpes permanece na amostra. A causa do pico ainda não foi isolada. Oito amostras do sistema, colhidas após a derrota com o editor principal aberto, indicaram GPU a 98%, VRAM em cerca de 5,6 GiB e RAM em 14,2 GiB. A captura completa ficou abaixo da meta de 60 FPS.

Evidências locais em `Saved/Logs/Sprint02-Teardown-Conventional.log`, `Saved/Logs/Sprint02-1080p.log` e `Saved/Logs/Sprint02-1080p.csv`. A correção de limpeza foi aplicada à sessão do editor por Live Coding sem mudança de classe refletida. Um build convencional no projeto principal ainda é necessário para incorporar a correção à DLL carregada na próxima abertura.

## Validação manual

1. Na arena, mova-se com WASD e use o mouse para girar a câmera em exploração. Entre em combate com F e veja se a câmera acompanha Manny.
2. Ainda perto do ponto de partida, pressione G e H e confirme o aviso de erro e a vida intacta. Aproxime-se e use G e H. Confira a caixa de depuração e a redução indicada para cada tipo.
3. Mantenha G pressionado por cerca de meio segundo e verifique uma redução. Solte e pressione novamente para produzir outro golpe válido.
4. Leve Manny a zero, verifique a mensagem única de derrota e tente outro golpe. Encerre e reabra o PIE e confira vida e mana restauradas.
5. Em um controle físico, repita com o analógico esquerdo para mover, direito para girar a câmera, clique no analógico direito para alternar o combate e X/Y para atacar. O mapeamento foi verificado com entradas injetadas. A validação do periférico físico permanece pendente.

[[06 - Arquitetura Tecnica/Arquitetura Tecnica#Fundação de combate da Sprint 02|Arquitetura da Sprint 02]] · [[10 - Decisoes Tecnicas/Decisoes Tecnicas#Decisões da Sprint 02|Decisões técnicas]] · [[Indice|Índice]]
