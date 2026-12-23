# Game design

## Project Arcane — GDD oficial V1.0

Este documento registra os requisitos aprovados por Deryk, diretor do projeto. Os detalhes de cada área ficam na nota indicada.

- **Aprovado** identifica uma decisão de produto ou técnica já tomada. O [[09 - Testes e Bugs/Prototipo V0.1|recorte da V0.1]] identifica o que pertence à primeira entrega.
- **Proposta técnica** identifica um desenho de implementação, uma sequência de trabalho ou um protocolo de validação em avaliação.
- **Pendente** identifica uma decisão ainda aberta. O [[10 - Decisoes Tecnicas/Requisitos Pendentes|registro de requisitos pendentes]] indica quem decide e quando a decisão é necessária.

### Identidade e sistemas

- [[00 - Visao Geral/Visao Geral#Resumo executivo|Identidade, plataforma e proposta de jogo]]
- [[04 - Combate e Magias/Combate e Magias|Combate, magia, controles e IA de duelo]]
- [[05 - Exploracao/Exploracao|Exploração, mundo e comportamento local dos inimigos]]
- [[02 - Universo e Historia/Universo e Historia|Campanha, capítulos, missões e diálogos]]
- [[03 - Personagens/Personagens|Personagens, progressão e regras de seleção]]

### Direção artística e desempenho

**Aprovado.** Cel shading cinematográfico com contornos adaptativos à câmera e à iluminação. Cenários estilizados com iluminação detalhada. Animações fluidas combinadas com movimentos cinematográficos, expressões faciais básicas e efeitos intensos de impacto. Objetos destrutíveis e marcas no terreno. Câmera cinematográfica em momentos especiais do combate.

A meta final é 1080p a 60 FPS com configurações gráficas escaláveis.

| Componente | Hardware de referência aprovado |
| --- | --- |
| Processador | Ryzen 5 5600 |
| GPU | RTX 2060 Super com 8 GB de VRAM |
| Memória | 16 GB de RAM |
| Armazenamento | SSD Netac |

### Interface

**Aprovado.**

- **HUD de combate.** Vida dos combatentes, mana ou energia, transformação, quebra de guarda, contador de combos, cronômetro configurável, indicadores dos dois suportes, quatro habilidades com tempos de recarga, indicador de Ultimate, marcador de lock-on e objetivos especiais.
- **HUD de exploração.** Minimapa, objetivo da missão, indicador de interação, marcadores de destinos, notificações de itens, indicador de salvamento, diálogos e legendas, vida e energia e nome da região.
- **Menus.** Menu principal e de pausa, seleção de capítulos, personagens, arenas e suportes, inventário, mapa do reino, equipamento de habilidades, registro de missões, configurações gráficas e de áudio, remapeamento de controles, galeria de colecionáveis, resultados da batalha e tela de carregamento.

### Áudio e localização

**Aprovado.** Trilha orquestral com rock e elementos épicos de anime, música fixa por arena e temas especiais de transformação. Dublagem parcial em batalhas e cutscenes, com vozes em português brasileiro e japonês e legendas em português, inglês e japonês. Efeitos exclusivos por personagem e habilidade. Ambiente sonoro dinâmico conforme região, horário e clima. A produção combina material original, IA e bibliotecas licenciadas.

### Modos de jogo

| Modo | Requisitos aprovados |
| --- | --- |
| História | Continuar campanha, novo jogo, múltiplos espaços de salvamento, seleção e repetição de capítulos, ajuste de dificuldade, revisualização de cutscenes e registro de progresso. |
| Batalha Livre | Jogador contra CPU, jogador contra jogador local e CPU contra CPU. Seleção de personagens, versões, suportes e arenas. Configuração de tempo, rounds e dificuldade, revanche rápida e estatísticas após a batalha. |
| Treinamento | Vida e energia infinitas, suportes sem recarga, transformações ilimitadas, configuração do adversário, histórico de comandos, visualização de hitboxes e hurtboxes, informações de dano, lista de combos e habilidades, reinicialização de posições e tutoriais interativos. |

O [[09 - Testes e Bugs/Prototipo V0.1|protótipo V0.1]] contém somente o recorte aprovado para validar o combate. Os três modos completos ficam para fases posteriores.

### Planejamento e governança

- [[06 - Arquitetura Tecnica/Arquitetura Tecnica|Arquitetura técnica]]
- [[10 - Decisoes Tecnicas/Decisoes Tecnicas|Registro de decisões técnicas]]
- [[08 - Roadmap/Roadmap|Roadmap de desenvolvimento]]
- [[08 - Roadmap/Backlog por Sprint|Backlog por sprint]]
- [[Indice|Índice do projeto]]
