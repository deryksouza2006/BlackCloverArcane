# Combate e magias

## Implementação existente no protótipo

Sprints 01 e 02 encerradas por decisão do desenvolvedor. Movimento/targeting e atributos/acertos/dano têm evidências históricas na [[09 - Testes e Bugs/Rastreabilidade V0.1|matriz]]. A [[06 - Arquitetura Tecnica/Arquitetura Tecnica#Inicialização GAS e observação|arquitetura implementada]] descreve contratos. A [[09 - Testes e Bugs/Sprint 02 - Fundacao de Combate|nota da 02]] registra fórmula e controles. Ataques animados/combos estão planejados na 03 com autorização futura. As próximas seções registram requisitos aprovados da visão final.

## Combate

**Aprovado.** Duelos em arenas 3D no cenário de exploração. O formato principal é 1v1 com até dois personagens de suporte.

- Combos terrestres e aéreos, lock-on automático, dash mágico e esquiva direcional.
- Defesa, quebra de defesa, contra-ataque e escape de combo.
- Mana e seu carregamento, ataques a distância e magias especiais.
- Ultimate cinematográfica, transformações e personagens de suporte.
- Confronto de poderes, destruição de cenário, dano visual e finalização especial.

## Sistema mágico

**Aprovado.**

- Afinidade principal com poderes secundários e uso de grimórios, armas e artefatos mágicos.
- Consumo de mana e tempo de recarga. Personagens sem mana usam recursos energéticos alternativos.
- Quatro habilidades equipadas, além da Ultimate.
- Transformações com condições exclusivas por personagem e evolução das magias pela história.
- Interações específicas entre habilidades. A arquitetura deve acomodar diferentes poderes e estilos de combate.

## Controles e regras de batalha

**Aprovado.**

- Câmera dinâmica com foco automático no adversário.
- Tempo limite configurável conforme o modo.
- Dificuldades fácil, normal, difícil e extremo.
- Condições especiais de vitória vinculadas à narrativa.
- Remapeamento completo e combos simplificados opcionais.

O mapeamento definitivo dos botões requer [[10 - Decisoes Tecnicas/Requisitos Pendentes#Decisões de Deryk|aprovação posterior]].

## IA de duelo

**Aprovado para a visão final.** A IA inimiga opera localmente, sem depender de APIs de modelos de linguagem.

- Combos terrestres e aéreos, defesa inteligente, esquiva estratégica e contra-ataques.
- Gerenciamento de mana, controle de distância, uso de suportes, transformações e Ultimate estratégica.
- Adaptação ao jogador, personalidade de combate, fases de chefes, interação com o cenário e erros intencionais conforme a dificuldade.

O adversário básico da V0.1 segue os critérios do [[09 - Testes e Bugs/Prototipo V0.1|protótipo]]. O comportamento inimigo durante a exploração pertence à nota de [[05 - Exploracao/Exploracao|Exploração]].
