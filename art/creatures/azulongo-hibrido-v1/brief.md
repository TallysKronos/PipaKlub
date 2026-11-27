# Azulongo — animação híbrida de nado

Manter a cabeça, a expressão, os chifres, os bigodes e os pequenos braços da folha aprovada, em células nativas de 112 × 112 px. Frente SW, costas NW, âncora de colocação (56, 100). A fonte está em `../soulmonsters-overworld-v2/azulongo/duas-vistas.png`.

A animação chamada `walk` no contrato do jogo representa o deslocamento nadado desta criatura. Os vídeos SW/NW forneceram a referência da onda que atravessa o tronco e termina na cauda. Seis curvas centrais foram desenhadas, com o volume da faixa azul/creme reconstruído em torno de cada curva. Seis placas dorsais de papel, o cordão dourado e seus nós acompanham essa articulação.

Quatro poses de idle usam a mesma reconstrução com amplitude menor. Os tempos são 400/150/400/150 ms no idle e 140/100/120/140/100/120 ms no deslocamento. Cabeça e braços permanecem estáveis para conservar a expressão e a leitura. O ponto mais baixo pode variar com a onda; não há normalização individual dos limites de cada quadro.

Todos os pixels são da arte nítida de origem ou de desenho nativo no Aseprite. A paleta de vinte cores da fonte é preservada. Não há extração de pixels borrados do vídeo nem deformação regional da imagem original. O editável tem camadas de placas, volume corporal, detalhes e cabeça preservada.
