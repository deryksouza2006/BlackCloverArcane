# Testes e bugs

## Validação planejada da V0.1

O [[09 - Testes e Bugs/Prototipo V0.1|documento de aceitação]] define cenários observáveis, automação mínima e protocolo de desempenho proposto. Use os identificadores CA para relacionar evidências e bugs aos itens no [[08 - Roadmap/Backlog por Sprint|backlog]].

Durante a execução, registre revisão avaliada, ambiente, comando/passos, esperado/observado, código de saída e evidência. Classifique cada critério e associe desvios aos débitos. A [[09 - Testes e Bugs/Rastreabilidade V0.1|matriz atual]] distingue o estado por entrega. Evidências históricas mantêm sua data e limites.

[[Indice|Índice do projeto]]

## Sprint 01

Os resultados da sessão no editor e da [[09 - Testes e Bugs/Sprint 01 - Arena e Lock-on#Compilação convencional e automação|compilação convencional e automação]] estão na nota da Sprint 01. Deryk [[09 - Testes e Bugs/Sprint 01 - Arena e Lock-on#Aprovação manual do diretor|aprovou a sprint após os testes manuais]], com média de 8,4/10.

## Sprint 02

O roteiro, os resultados e as pendências de validação ficam na [[09 - Testes e Bugs/Sprint 02 - Fundacao de Combate|nota da fundação de combate]].

O [[09 - Testes e Bugs/Incidente Sprint 02|registro do incidente]] contém o diagnóstico do Live Coding e as evidências da recuperação.

A Sprint 02 foi encerrada por decisão do desenvolvedor em 24/12/2026. Débitos OP01 e TD01 a TD05 estão em [[10 - Decisoes Tecnicas/Requisitos Pendentes#Débitos técnicos e pré-requisitos operacionais|registro próprio]], com responsável e momento de validação.

## Sprint 02.5

[[09 - Testes e Bugs/Sprint 02.5 - Infraestrutura|Infraestrutura]] registra testes leves dos scripts, links, preservação e autoavaliação documental. Simulação de build/teste prepara comandos. Análise de log histórico lê resultados anteriores. Execução atual tem relatório e código próprios. O [[07 - Agentes IA/Operacao e Colaboracao#Protocolo obrigatório de sprint (7 etapas)|protocolo]] disciplina revisão técnica e humana.

## Correções pré-Sprint 03

[[09 - Testes e Bugs/PRE03-INFRA - Correcoes de Infraestrutura|PRE03-INFRA]] registra correções pontuais de automação, validação documental, checkpoints leves, protocolo multi-IA e testes portáteis Python após a auditoria independente.

A [[09 - Testes e Bugs/PRE03-INFRA - Correcoes de Infraestrutura#Revisão técnica Windows|revisão Windows]] reproduziu e corrigiu falhas de fixtures, recibos, logs, timeout, seleção do Python, campos de encerramento e equivalência de fingerprints. Foram aprovadas 56 verificações PowerShell 5.1 e 14 testes Python, com 766 objetos Git LFS íntegros. A nota registra os códigos esperados de rejeição, o log histórico e as pendências de recibos reais em OP01.

Deryk aprovou a revisão PRE03-INFRA e autorizou encerramento, commit, publicação e integração à main. Os resultados individuais foram preservados em [evidências PRE03-INFRA](<Evidencias PRE03-INFRA.json>). OP01 permanece pré-requisito operacional antes da Sprint 03 e inclui renovar os recibos devido ao novo formato de fingerprint.
