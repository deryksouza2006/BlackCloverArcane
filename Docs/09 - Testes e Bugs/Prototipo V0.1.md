# Protótipo V0.1

## Escopo aprovado

Validar exclusivamente o combate com dois combatentes provisórios e uma arena de testes. As linhas abaixo abrangem as 14 entregas aprovadas, com arena e combatentes como condição comum. Os resultados e testes serão registrados em [[09 - Testes e Bugs/Testes e Bugs|Testes e bugs]].

Ficam para fases posteriores os modos História, Batalha Livre e Treinamento completos, regiões exploráveis definitivas, campanha e missões, modelos definitivos, magia avançada, suportes, transformações, dublagem, cutscenes, inventário e progressão completa. A finalização avaliada na V0.1 é o encerramento do duelo. A finalização especial pertence ao [[04 - Combate e Magias/Combate e Magias#Combate|combate da visão final]].

## Critérios de aceitação propostos

| ID | Entrega | Resultado observável na arena |
| --- | --- | --- |
| CA01 | Arena e combatentes de teste | Uma sessão reproduzível inicia com um combatente controlável e um adversário provisório em posições distintas da mesma arena. |
| CA02 | Movimentação básica | O jogador desloca o combatente e para ao liberar o comando. O fluxo básico pode ser exercitado com teclado e mouse e com controle usando comandos provisórios. |
| CA03 | Alternância de estados | O gatilho provisório alterna entre exploração e combate dentro da arena. O estado muda de forma observável e a transição pode ser repetida sem troca de mapa. |
| CA04 | Câmera e lock-on | Ao entrar em combate, o adversário válido é adquirido automaticamente e a câmera o acompanha durante o deslocamento. A saída de combate libera o lock-on. |
| CA05 | Sistema de atributos | Cada combatente inicia com sua vida configurada. Um efeito de dano válido reduz a vida da entidade correta, respeita o limite inferior e comunica a mudança aos consumidores. |
| CA06 | Combate básico | Um ataque acertado na janela válida reduz a vida do alvo. O mesmo ataque fora de alcance deixa a vida intacta. |
| CA07 | Combo terrestre | Entradas válidas encadeiam pelo menos dois golpes no chão. Uma entrada fora da janela encerra a sequência. |
| CA08 | Defesa | Diante do mesmo ataque válido, a defesa ativa reduz ou bloqueia o dano segundo a regra provisória registrada. |
| CA09 | Esquiva | Durante combate, a ação desloca o jogador na direção comandada e permite evitar o ataque de teste ao sair da área de acerto. |
| CA10 | Dash | O comando produz um avanço breve na direção prevista pela regra provisória e devolve o controle de movimento ao fim da ação. |
| CA11 | Adversário básico | O adversário aproxima-se e tenta atacar conforme alcance ou condição de teste. A sessão funciona com o computador offline. |
| CA12 | HUD provisório | Mostra a vida dos dois combatentes e o estado do lock-on. Os indicadores acompanham acertos, mudanças de alvo e reinícios. |
| CA13 | Finalização e reinicialização | A vida zerada gera um único resultado de vitória ou derrota. Dois reinícios consecutivos restauram posições, atributos e estado inicial na mesma arena, limpando o resultado anterior. |
| CA14 | Testes automatizados | A suíte exercita inicialização e transição do encontro, limites de vida e aplicação de dano, encadeamento e interrupção do combo, defesa, resultado único e reinícios consecutivos. Registre identificação e resultado de cada teste. |
| CA15 | Teste de desempenho | Execute uma captura reproduzível de movimentação, combate e reinício em Windows a 1080p. Registre hardware, build, configuração gráfica, duração da amostra, FPS médio, tempos de quadro e picos. Compare com a meta final de 60 FPS e registre desvios. |

A evidência manual é proposta para CA01 a CA13, com automação complementar em CA14 e captura em CA15. A meta final está aprovada no [[01 - Game Design/Game Design#Direção artística e desempenho|GDD]]. O orçamento e o limiar de aprovação de desempenho da V0.1 permanecem [[10 - Decisoes Tecnicas/Requisitos Pendentes#Definições técnicas e de produção|pendentes]].

[[08 - Roadmap/Backlog por Sprint|Backlog por sprint]] · [[Indice|Índice do projeto]]
