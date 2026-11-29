# Revisão do mapa jogável de Kronasta

## O que fazia a cidade parecer quebrada

O pior defeito aparecia quando o jogo convidava o jogador a conversar. Em Campina, o texto identificava Lalau, mas as pás de um moinho cobriam quase todo Kael. No Porto, era possível falar com Jurandir enquanto um sobrado escondia Kael inteiro. Nas duas situações, a ação funcionava. Era o desenho do lugar que dizia ao jogador que algo tinha dado errado.

| Onde olhar | O que se via ao jogar | O que mudou no mapa |
| --- | --- | --- |
| Largo do mercado de Vila Campina | Três moinhos disputavam o enquadramento. A vitrine dava para a grama e os pedaços de tabuleiro sugeriam várias maneiras de cruzar a mesma vala. | O mercado tem frente para o passeio. A banca e Lalau ocupam o largo, a faixa aponta para o outro passeio e o tabuleiro atravessa as duas margens. O moinho continua servindo de referência na saída rural. |
| Praça da Matriz | Os ladrilhos das vias, da praça e da base dos prédios tinham quase o mesmo peso. A torre era visível de longe, mas de perto era difícil reconhecer a entrada ou saber onde parar para falar com Oriel. | A torre ganhou soleira, fundação seca e porta de duas folhas. A rua tem um valor mais escuro, o passeio é claro e o espaço de conversa fica fora da faixa de travessia. |
| Porto Novo | Dois sobrados dominavam o quadro. O degrau parecia atravessar uma fachada. O barco ficava no canto e o jogador precisava adivinhar a relação de Jurandir com o porto. | A chegada organiza a vista em rua, passeio, cais e água. Jurandir está no desembarque. Mastro, embarcação e borda do píer permitem reconhecer o destino na câmera normal. |
| Escala das fachadas | Nas três fachadas medidas anteriormente, a altura aparente do vão era de 42–44 pixels de tela para um personagem de 65. Aumentar o sprite inteiro também aumentaria beirais e cobertura sobre o jogador. | Mercado, casa, sobrado e torre receberam portas desenhadas no plano da parede. Os vãos têm 22–27 pixels de largura e cerca de 46 de altura na arte, aproximadamente 36–45 por 76 na câmera. O volume extra foi concentrado no térreo. |
| Encaixe e profundidade | Um mesmo círculo de colisão servia para construções de formatos diferentes. Sombras ovais e mudanças de altura junto à soleira faziam o prédio parecer solto do piso. | A implantação usa um retângulo na grade, terreno de apoio nivelado e sombra de contato na fundação. Kael pode passar atrás de uma construção. O espaço reservado à conversa fica fora da projeção que o esconderia. |
| Cabeceiras | Onde a estrada corria quase paralela à água, a regra antiga podia desenhar tábuas ao longo da margem. O jogador via madeira, mas não reconhecia de onde vinha a ponte nem onde terminava. | A geração procura as duas margens, limita a extensão do tabuleiro e separa travessias próximas. Em Campina a largura acompanha o alinhamento da rua e dos passeios. |
| Saídas de setor | A estrada acabava numa diagonal sobre o fundo distante. Visualmente parecia um precipício, inclusive onde a passagem era plana. | Na aproximação, aparece uma faixa renderizada a partir da planta vizinha. Os dois lados compartilham um trecho de transição do piso. A placa continua marcando onde ocorre a troca de setor. |

## Como a revisão foi verificada

- **Mesma câmera.** O [comparativo das três cidades](antes-depois.png) usa as coordenadas originais e o mesmo zoom de exploração de 1,65×. As imagens originais e novas têm 1280 × 720. As linhas do painel foram reduzidas igualmente. O ponto de interação novo do Porto aparece no [enquadramento do cais](costa-c.png).
- **Silhueta no ponto de encontro.** Comparei o mesmo quadro com Kael visível e oculto. Em Campina passaram a aparecer os 65 pixels verticais, ante 17. No Porto passaram de zero a 65. Nos 19 pontos centrais testados, a caixa dos pixels diferentes mediu 28 × 65. A medida verifica esse enquadramento específico.
- **Lotes.** Foram conferidas as 87 pegadas cadastradas. Nenhum par se intercepta e nenhuma contém o centro de uma célula de água ou de ponte. A conferência inclui a implantação gerada dos 18 setores nacionais. A Bacia inicial conserva a geometria da sua própria cena.
- **Movimento.** O teste caminhou com a rotina de movimento do jogo pelas 27 conexões nos dois sentidos. As 54 travessias chegaram ao destino esperado com o parceiro dentro da planta. A busca de caminhos também alcançou a vizinhança dos 64 marcos, a menos de 2,3 células de cada um. Isso comprova acesso, não a execução dos diálogos ou missões.
- **Percurso de perto.** A [gravação de Campina](praca-mercado.gif) acompanha Kael e o parceiro do largo à soleira e depois até a margem oposta. São 73 quadros do Godot, 7,3 segundos. Ela permite julgar a largura da passagem e a continuidade da caminhada.
- **Fronteiras.** O [comparativo das saídas](fronteiras.png) registra as aproximações Campina–Serra, Matriz–Trilho e Porto–Ateliês.

## O que ainda destoa

Na saída de Campina, a neve já explica para onde a estrada leva, mas a mudança de densidade entre lavoura e pinheiros ainda desenha uma diagonal visível. Em Porto Novo, alguns sobrados ainda repetem a silhueta de telhado plano. Na Matriz, trechos longos de asfalto têm poucos pontos de interesse fora da praça. Essas três questões pedem composição local. A correção estrutural de lotes e circulação abrange os setores gerados. A nova composição feita endereço por endereço se concentra nas três cidades descritas acima.

A caminhada foi testada até a soleira. Não foram criadas cenas interiores nesta revisão. As 54 travessias foram exercitadas no mundo de exploração acessado por `KRONASTA.cmd`; a integração dos eventos da campanha é independente.
