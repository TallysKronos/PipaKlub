# Pântano do Mormaço — planta de intenção

15/11/2026. Etapa: planta para aprovação, anterior ao blockout e à integração.
Fonte de conteúdo: `art/overworld/conceitos/pantano-mormaco-v1/`, vista geral e três pranchas de detalhe. O concept define a paisagem; acabamento futuro segue os personagens e o laboratório aprovado.

## Percurso

```text
                         C: retorno atual para A (24,0)
                                      ↑
                         perímetro seco do lago
                      /                       \
             terraço lateral     LAGO      terraço lateral
                      \          Mormaço      /
                       clareira de chegada (24,29)
                                      ↑
                         B: margem norte aberta
                          ↖ trilha     escada → mirante
                              ponte à direita
                          ↗ trilha     canal sinuoso
                         B: chegada (24,37)
                                      ↑
                         A: saída para B (24,0)
                            margem norte
                      Remar opcional | ponte a pé
                            margem sul
                        posto + descanso + pista
                         A: entrada (24,37)
```

Cada parte mantém 48 × 40 células. `u` cresce para a direita na prancha, `v` para baixo; isso é vista superior, não as direções de tela do jogo. No Godot, projeção 64 × 32: `x=(u−v)32`, `y=(u+v)16−h64`. Kael tem aproximadamente 70 px visíveis. A passagem principal reserva 3 células; pontes pelo menos 2; patamares de chegada pelo menos 2 livres. A moldura terá 4–7 células de mata e sustentação, interrompida nas conexões existentes.

## A — posto e aprendizado

Chegada aberta em solo firme. Posto ambiental de pegada proposta 6 × 5 em `(8,29)`, com porta voltada para o caminho de chegada. Solar, mastros e caixas compõem um único conjunto. O posto é ambientação; não cria NPC ou missão. Acessos não passam por sua pegada, e o item existente em `(15,30)` fica do lado de fora.

Canal entre as margens norte e sul. Embarques permanecem exatamente em `(16.5,18.5)` e `(16.5,25.5)`, mantendo seis células internas navegáveis e as duas margens secas. O eixo de Remar mantém o contrato atual de cota 0, inclusive a água, até aprovação de uma adaptação específica do movimento. O rebaixo visual do lago C não será aplicado automaticamente aqui. Ponte independente à direita, tabuleiro na mesma cota das cabeceiras; vão aproximado `u33..35, v19..25`, com apoio além das duas extremidades. Ponte e Remar levam à mesma margem.

Pista de ar parado `(24.5,31.5)` e descanso `(21.5,30.5)` permanecem livres. Caminho da entrada ao ponto da história, ao descanso e aos embarques antes de qualquer zona de encontros.

## B — travessia deslocada

Trilha leva da chegada à direita, atravessa o canal em torno de `(34,22)` e abre novamente na margem norte. A sinuosidade diferencia B de A. Cabeceiras em `v18` e `v26`, em solo firme; água corre sob o tabuleiro. Escada opcional de duas células de largura em `u38..40, v12..16` sobe em `v−` para o terraço +1, com espaço de chegada ao fundo. O mirante oferece vista e acesso à exploração, sem obrigar o jogador a subir e descer na rota principal.

Desvio da margem à esquerda oferece encontros opcionais. Os itens existentes continuam como âncoras de exploração, com acesso a resolver no blockout. Mata em massas sobre os terraços enquadra o canal; nenhuma copa deve ocultar as duas cabeceiras ou a boca da escada.

## C — lago e clareira

Lago irregular em torno de `(24,17)`, raio aproximado 9 células, dentro do perímetro seco. Água proposta a −24 px, margem e clareira na cota 0. Mesmo contorno gera recorte do solo, face e água. Lago sem ilha, altar ou ponte. A reserva roxa na prancha indica somente a área visual da criatura; não é uma plataforma.

Entrada `(24,37)` abre em clareira seca em torno de `(24,29)`. Interação da história `(24.5,28.5)` e descanso `(21.5,30.5)` permanecem em solo firme. Reservar ao menos 8 × 5 células de área livre ao redor da aproximação, com Kael e seguidor legíveis. Mormaço será o modelo aprovado, dimensionado em captura isométrica antes da arte.

Dois ramais secos contornam o lago, unem-se no fundo e chegam à saída atual `(24,0)` para A. A conexão será mantida como está na campanha; esta planta não acrescenta bloqueio por vitória. Fragmento de nó antigo e sensor propostos em torno de `(35,27)`, fora da passagem. Vapor distante e discreto, sem cobrir o guardião.

## Âncoras preservadas

| Área | Entrada | Saídas e chegadas existentes | Itens existentes |
| --- | --- | --- | --- |
| A | (24,37) | (24,0) → B (24,37) | (15,30), (5,15), (32,8) |
| B | (24,37) | (24,39) → A (24,2); (24,0) → C (24,37) | (15,30), (5,15), (32,8) |
| C | (24,37) | (24,39) → B (24,2); (24,0) → A (24,37) | (7,16), (5,8), (41,18) |

Coordenadas obtidas dos JSON atuais, sem modificar IDs, inventário ou recompensas. Trilhas secundárias e rampas para cada item serão determinadas e auditadas na blocagem; pontos amarelos não significam acesso já validado. A parte D citada no concept fica fora deste lote, pois a ligação exige conferência própria; não inventar uma saída agora.

## Elementos que precisam sobreviver à arte

1. Posto contemporâneo compacto, solar e equipamento ambiental.
2. Duas margens de embarque com acesso seco e Remar opcional.
3. Ponte apoiada nas duas margens, com canal livre por baixo.
4. Barranco com topo, face, raiz e base correspondentes.
5. Escada larga, visível, com chegada livre no terraço.
6. Lago amplo, irregular, profundo e vazio para o guardião.
7. Clareira diante do lago com espaço para o evento e seguidor.
8. Vegetação agrupada em solo visível e trilhas úmidas claras.
9. Fragmento antigo, sensor discreto e vapor contido.

Paleta da prancha é funcional, não paleta final de assets: mata #334B42, solo #A5AD86, terraço #697E57, água #164D59, trilha #E3CF9F, equipamento #D0DED7. A extensão final da paleta deve ser amostrada e comparada com Kael na peça-teste.

## Conferência e próximo portão

Conferidos: dimensões e eventos atuais A/B/C, coordenadas da história e Remar, posição proposta de ponte e lago na planta. Não alterados arquivos de runtime ou mapas existentes. A prancha foi renderizada para revisão visual.

Pendente no blockout: corredores e rampas até todos os itens, proporção de terraços ≥40% (meta regional), geometria 2 × 2 dos platôs, alcançabilidade automática, apoios, ordenação, enquadramento de câmera, escala do Mormaço, caminhada e seguidor. Os contornos desta planta são envelopes de intenção; não são células finais compiladas.

Após aprovação desta planta: blockout isométrico com Kael e Mormaço, cores por cota e detalhes das cabeceiras, margem e escada. Parar nesse portão antes de produzir o kit de arte.
