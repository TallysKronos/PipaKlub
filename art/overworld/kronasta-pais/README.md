# Kronasta em pixel art

Abra `KRONASTA.cmd` na raiz do projeto. Kael começa na Bacia do Primeiro Vento. As bandeiras junto à borda indicam as passagens. Para chegar a Vila Campina, siga a trilha do posto para oeste. A saída sul leva às Portas da Capital.

| Comando | Ação |
| --- | --- |
| Setas | Caminhar |
| Shift + setas | Correr |
| E | Conversar com um morador ou observar o marco próximo |
| M | Alternar a vista do setor |
| Tab | Abrir ou fechar o atlas nacional |
| J | Abrir ou fechar o Caderno de Campo |

O atlas indica a posição de Kael e conta os setores visitados na sessão. Cada travessia carrega a planta de destino e coloca o parceiro na mesma cabeceira. As coordenadas das plantas são as da grade isométrica. No atlas, as estradas são esquemáticas.

## Construção e edição

- `territorio.py` define as províncias, a disposição dos setores, seus marcos e as conexões entre as fronteiras.
- `construir_pais.py` compõe o terreno, as travessias, o casario, a fauna e as peças do acervo. A Bacia utiliza seu compilador original em `art/overworld/bacia-2d`.
- `urbanismo.py` define fachadas, portas, passeios, faixas e o traçado central de Campina, Matriz e Porto.
- `fronteiras.py` renderiza o terreno visível além das saídas usando as plantas vizinhas. O Mundo Studio recompõe as vistas dependentes ao aplicar uma edição.
- `moradores.py` associa os moradores às localidades e às conversas do percurso.
- `cartografia.py` desenha a carta nacional a partir das plantas e grava os retângulos usados para localizar o jogador.
- Para reconstruir o país, rode `python art/overworld/kronasta-pais/construir_pais.py` com Pillow instalado. O resultado fica em `godot/assets/overworld/kronasta-pais`.
- Abra `MUNDO-STUDIO.cmd`, escolha **Kronasta em pixel art** e selecione o setor. **Conferir alterações** recompila a prévia. **Aplicar ao Godot** grava a planta, os atlas e as edições autorais do setor. Após editar terrenos, execute `python art/overworld/kronasta-pais/cartografia.py` para atualizar a carta nacional.
- A entrada jogável é `godot/scenes/kronasta-pais.tscn`. A cena da Bacia isolada continua acessível por `BACIA-PONTE-2D.cmd`.

## Escala

Os 18 setores novos medem 48 × 36 células cada. A Bacia mede 40 × 39. Juntos somam 32.664 células, distribuídas por 19 setores, com 27 conexões de mão dupla. Este mundo de exploração tem entrada própria e progresso de visita por sessão. Os eventos e desbloqueios da campanha utilizam seus mapas de campanha.


## Caderno de campo e habitats

Há um pedido em cada setor, com dois objetivos e um registro de campo ao entregar. Na Bacia, o primeiro pedido começa no terminal da estação. Nos outros setores, os moradores oferecem os pedidos. O losango claro marca um pedido ou uma entrega. O losango dourado indica o objetivo ativo. Os pedidos podem ser feitos em paralelo durante a exploração. Selecione um pedido em andamento no caderno para acompanhar o destino no atlas.

Os textos, as espécies de cada habitat e as âncoras dos objetivos ficam em `godot/assets/overworld/kronasta-pais/vida.json`. As sprites de flora e dos instrumentos são produzidas por `flora.py`. O jogo escolhe a posição exata a partir da planta carregada, considerando o acesso, oclusão e afastamento das travessias. Os Soulmonsters de campo observados ficam em trajetos curtos no seu habitat. Os registros acompanham o jogador durante a sessão de exploração de Kronasta.


## Entrada pela campanha

Depois da primeira montagem no ateliê, o **Ressonador dos Elos** abre uma passagem do laboratório do Sr. Assis para a Bacia. O ressonador da Bacia devolve Kael ao ponto de onde saiu. No modo campanha, os pedidos são dados por Soulmonsters locais e o parceiro equipado acompanha Kael. As visitas e o Caderno de Campo ficam no save da jornada. Reabrir a jornada no outro mundo restaura o setor e a última posição registrada.
