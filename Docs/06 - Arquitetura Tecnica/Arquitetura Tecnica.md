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
