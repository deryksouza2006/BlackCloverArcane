# Arquitetura técnica

## Diretrizes aprovadas

C++ para regras centrais e lógica complexa. Blueprints para configuração, animações, integração visual e especializações. Os sistemas devem ser modulares, orientados a dados e se comunicar por eventos. A ativação de tecnologias acompanha a necessidade de cada entrega.

| Área | Tecnologias aprovadas para o projeto |
| --- | --- |
| Regras, dados e entrada | Gameplay Ability System, Gameplay Tags, Enhanced Input e Primary Data Assets |
| IA | StateTree ou Behavior Trees, com escolha pendente |
| Animação, efeitos e cinematografia | Animation Blueprints, Animation Montages, Niagara e Sequencer |
| Interface | UMG e Common UI |
| Mundo, persistência, física e áudio | Level Streaming, SaveGame, Chaos Physics e MetaSounds |

O descritor do projeto já declara StateTree e GameplayStateTree habilitados. A disponibilidade desses plugins é um dado da configuração atual. A escolha da tecnologia de IA continua em [[10 - Decisoes Tecnicas/Requisitos Pendentes#Definições técnicas e de produção|avaliação]].

## Separação de responsabilidades proposta

| Sistema | Responsabilidade e limite |
| --- | --- |
| Combate | Resolve ataques, defesa, esquiva e dash. Consome atributos, habilidades e targeting por interfaces de gameplay e publica resultados do duelo. |
| Habilidades | Executa habilidades e aplica custos, recargas e efeitos via Gameplay Ability System. Gameplay Tags identificam estados e requisitos. |
| Combos | Controla janelas e transições da sequência de ataques. Encaminha comandos válidos ao combate e usa marcadores de animação para sincronização. |
| Atributos | Mantém valores e aplica efeitos de gameplay. Expõe mudanças e esgotamento da vida ao encontro e à apresentação. |
| Câmera | Consome estado do encontro e alvo selecionado para enquadrar o combate. |
| Targeting | Seleciona e valida alvos e publica mudanças para câmera, HUD e ações que precisam de alvo. |
| Encontros | Coordena transição entre exploração e combate, participantes, resultado e reinicialização. |
| Suportes | Coordena disponibilidade e ativação de assistências por meio das habilidades e das regras do encontro. |
| Transformações | Avalia condições do personagem e aplica a mudança de forma, atributos e habilidades. |
| Exploração | Coordena movimento livre, interações e mundo. Solicita encontros e reage a seu encerramento. |
| Missões | Mantém objetivos e etapas da história e reage a eventos de exploração e resultados de encontros. |
| Progressão | Resolve evolução de atributos e desbloqueios narrativos com base no progresso. |
| Personagens | Define dados de combatentes, versões, formas e habilidades em Primary Data Assets. Os dados descrevem configurações compartilhadas e a sessão mantém o estado em execução. |
| Salvamento | Persiste e restaura um retrato do progresso de campanha via SaveGame. |
| IA inimiga | Decide localmente e solicita ações pelas mesmas interfaces usadas pelo jogador. |
| Entrada e apresentação | Enhanced Input traduz teclado, mouse e controle em ações. HUD, animações, efeitos, áudio e câmera recebem eventos ou leem o estado exposto pelos sistemas. |

**Fluxo proposto para a V0.1.** O encontro ativa o estado de combate. Entrada e IA solicitam ações. Combate, combos e habilidades atualizam atributos e publicam resultados. O HUD reflete o estado por eventos. O encontro resolve a vitória ou derrota e restaura a sessão no reinício. O targeting informa o alvo à câmera e à apresentação.

O recorte prioriza entrada, encontro, câmera, targeting, atributos e combate básico. A implementação da divisão por responsabilidades pode começar no módulo de runtime existente. A abertura de novos módulos e o uso de tecnologias da visão final dependem da necessidade demonstrada. Consulte o [[08 - Roadmap/Backlog por Sprint|backlog]] e o [[10 - Decisoes Tecnicas/Decisoes Tecnicas|registro de decisões]].

## Fundação de combate da Sprint 02

Cada personagem na variante é dono do Ability System Component e do Attribute Set e também é avatar do GAS. Em BeginPlay, inicializa informações do ator, registra explicitamente o Attribute Set e aplica o efeito instantâneo de inicialização. Defaults ficam no Blueprint. Mudanças dos oito atributos e derrota possuem eventos.

Um comando do Enhanced Input abre uma janela no componente de golpe. A cada amostra, o componente consulta a caixa definida pelo golpe, confere as hurtboxes e verifica obstruções no canal Visibility. Cada alvo gera um contato por identificador de execução. A lógica de dano recebe o contato, valida fonte e alvo e aplica um Gameplay Effect por meio do ASC. A execução captura ataque e defesa conforme o tipo do dano. O Attribute Set consome o dano, limita a vida e sinaliza a primeira derrota.

As tags nativas registram combate, derrota e os tipos de dano. A arena anterior e a sua classe de personagem continuam sendo a referência da Sprint 01. A [[09 - Testes e Bugs/Sprint 02 - Fundacao de Combate|nota da Sprint 02]] descreve os controles, os parâmetros e a validação.

## Classes, dependências e contratos existentes

Implementação existente da Sprint 02 encerrada. A [[09 - Testes e Bugs/Rastreabilidade V0.1|matriz]] identifica fontes e evidências históricas. O ciclo atual de BeginPlay inicializa as informações do ator antes do registro explícito do Attribute Set.

| Classe ou estrutura | Responsabilidade existente |
| --- | --- |
| AMeuProjetoCharacter | Movimento e câmera do template. |
| AArcanePrototypeCharacter | Exploração/combate, targeting e enquadramento. Base estável da 01. |
| AArcaneSprint02Character | Herda a base, implementa IAbilitySystemInterface e integra GAS, contatos, entrada e depuração. |
| UArcaneCombatAttributes | Oito atributos, IncomingDamage transitório, limites e derrota. |
| FArcaneCombatEffects | Validação central e aplicação de efeitos. |
| UArcaneInitializeAttributesEffect | Overrides instantâneos SetByCaller. Máximos precedem recursos atuais. |
| UArcaneCombatDamageEffect e UArcaneDamageExecution | Execução instantânea captura ataque/defesa do mesmo tipo. |
| UArcaneStrikeComponent e FArcaneStrikeDefinition | Janela, amostragem espacial, deduplicação e contatos. |
| UArcaneHurtboxComponent | Caixa WorldDynamic, QueryOnly, independente da malha. |

As classes ficam no módulo MeuProjeto em Source/MeuProjeto/Arcane. Dependências acrescentadas pela 02 são GameplayAbilities, GameplayTags e GameplayTasks. EnhancedInput já existia. As variantes do template conservam arquitetura própria, incluindo outro fluxo de dano em Variant_Combat. O protótipo opera localmente por autoridade. Replicação é um contrato futuro.

## Inicialização GAS e observação

O construtor cria ASC, Attribute Set, StrikeDetector e Hurtbox. BeginPlay chama Super primeiro, depois InitAbilityActorInfo(this, this), AddAttributeSetSubobject, inscrições dos eventos e inicialização por Gameplay Effect quando há autoridade.

O evento Blueprint BeginPlay pode executar durante Super antes dos defaults GAS. Consumidores devem ler o retrato após o retorno completo da inicialização e observar OnCombatAttributeChanged nas mudanças seguintes. O código atual não expõe evento dedicado de prontidão. Consumidores que precisem dessa garantia devem resolver TD03 antes de sua integração. O teste atual chama DispatchBeginPlay e consulta depois do retorno.

| Evento | Emissor e contrato |
| --- | --- |
| OnGameplayStateChanged | Base informa estado/alvo. A derivada atualiza tag de combate e encerra janela ao sair. |
| OnCombatAttributeChanged | Personagem publica atributo, valor anterior e novo. Ao se inscrever, o consumidor também consulta o retrato inicial. |
| OnContact | Detector publica ator, definição e GUID. Deduplicação precede a resolução. |
| OnWindowEnded | Encerramento normal/expiração publica GUID e contatos. EndPlay limpa sem emitir esse evento. |
| OnDefeated e OnPrototypeDefeated | Attribute Set sinaliza passagem de vida positiva a zero uma vez usando tag de derrota. Personagem encerra janela e retransmite. Inicialização em zero marca derrotado sem evento de transição. |

FArcaneCombatEffects::ApplyDamage rejeita fonte/alvo inadequados, autoacerto, derrotados e parâmetros inválidos. O ASC aplica o efeito. O Attribute Set consome e zera IncomingDamage. Ressurreição e reinício no mesmo ator dependem de regras futuras. O targeting atual mantém o derrotado elegível segundo as regras da base, enquanto dano adicional fica bloqueado.

## Ciclo de vida de componentes

OpenStrike valida geometria, mundo, proprietário e autoridade, cria GUID e amostra imediatamente. Timer com intervalo de até 0,02 s amostra até expirar. CloseStrike invalida execução, limpa alvos e cancela timer. EndPlay limpa timer/execução/alvos com guarda de mundo e handle. A guarda está nas fontes e possui build histórico isolado. O binário principal segue OP01.

Callbacks nativos usam AddUObject, respeitando validade do UObject. O personagem remove binding dinâmico de estado e contexto de entrada no encerramento. UnPossessed encerra janela e remove mapeamentos. Consumidores futuros liberam inscrições próprias e testam encerramento/retomada ao alterar seus recursos. TD04 registra cobertura adicional de obstrução e teardown. O [[07 - Agentes IA/Operacao e Colaboracao|protocolo]] orienta conferência de fonte/binário, timers e referências.
