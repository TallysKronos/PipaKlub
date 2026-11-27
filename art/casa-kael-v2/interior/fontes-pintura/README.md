# Pintura do interior da casa do Kael

As três pranchas foram geradas com o ImageGen integrado, usando o concept do quarto e a prancha da casa para o desenho dos objetos. As capturas do jogo definem a posição e a orientação dos móveis. O laboratório do professor serve de referência para a câmera e a densidade dos pixels.

- **Quarto** — Atlas 3 × 2 com fundo transparente. Cama individual com enxoval azul e estante no pé, bancada de pipas com notebook, fones, luminária e tapete de corte, cadeira com rodízios, armário com duas caixas, TV com aparador e estante de livros. Madeira mel, tecidos azuis, luz de cima à esquerda e contorno seletivo.
- **Térreo** — Atlas 3 × 2 com fundo verde uniforme. Sofá azul com almofadas, mesa de centro com caneca e livro, mesa de jantar com flores, cadeira individual, geladeira e vaso. A prancha do térreo define os materiais e a captura define as orientações.
- **Arquitetura** — Atlas 2 × 2 com fundo verde uniforme. Cozinha contínua com armários creme e azuis, pia, indução e azulejos, quadro de pipa, janela panorâmica com cortinas e porta de vidro com vista para o guarda-corpo azul.

Executar `godot --headless --path godot --script res://tools/casa_kael_pintura_interior.gd` a partir da raiz produz os 16 PNGs em `godot/assets/campaign/kael-interior-painted/`. O conversor remove o fundo, verifica a folga dos recortes, ajusta a inclinação de paredes para 2:1 e prepara transparência binária. O Godot desenha cada peça separadamente em escala nativa, com filtro nearest e profundidade conforme sua pegada. Escadas, piso, paredes e colisões usam a mesma planta do teste de circulação.

Os nove móveis com bases rígidas também têm medidas de apoio nas pranchas. O conversor corrige as duas inclinações em relação ao canto dianteiro e imprime o ponto de contato de cada PNG. Em jogo, esse ponto se alinha ao canto dianteiro da pegada do móvel.
