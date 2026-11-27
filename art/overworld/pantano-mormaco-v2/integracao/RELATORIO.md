# Pântano do Mormaço v2 no Godot

Os mapas A, B e C carregam o kit `pantano-v2` nas entradas normais da campanha. A implantação reúne o posto e os embarques de Marisol, os canais com pontes e o lago do Mormaço. Os maciços de fundo sobem a +128 e +192 px. A mata da frente fica mais baixa para liberar a porta do posto e a aproximação da clareira. Os pontos de campanha, itens, saídas e células de mato mantêm as coordenadas originais.

O quadro-chave r2 aprovado está em `../piloto/fontes/quadro-chave-r2.png`. Os arquivos em `../fontes/` são as gerações de referência e os documentos em `../kit/` guardam a revisão no Aseprite. O sprite do posto gerado tinha linhas fora dos eixos do mapa. A fachada foi reaproveitada como textura em planos na projeção 2:1. Pontes, escadas, embarques, sensores e barrancos são montados no Godot. Árvores, vegetação baixa, equipamento de resgate, pedras, raízes e vapor usam recortes próprios. As dimensões e âncoras estão no `kit.json` do jogo.

O canal de Remar em A mantém a água na cota 0, como exige a travessia original. O canal de B tem rebaixo visual de 16 px e o lago de C, de 24 px. A guarda da ponte tem ordenação própria. A abertura para a água usa o mesmo contorno do piso, da margem e da superfície.

O Godot produziu 16 capturas e executou 21 percursos completos em ambas as direções com Kael e seguidor. Os testes de Remar passaram em 39 verificações e os da história do Mormaço em 55. A conferência de movimento usou comandos simulados. O acabamento aplicado preserva áreas amplas de piso com pouco detalhe e fica mais simples que a pintura do quadro-chave. A inspeção foi feita na execução local do Godot, sem aferir desempenho em outros dispositivos.

## Refino de acabamento

A travessia B recebeu um módulo próprio de ponte com madeira em tons alternados, veio e fixações, vigas de aço, placas de base e cabeceiras de concreto. Cada trecho de guarda tem sua própria referência de profundidade. Os oito degraus ganharam espelhos de pedra, juntas e um perfil que termina no mesmo nível do patamar. Juncos, pedras e folhagem foram agrupados nas laterais da travessia. A água recebeu faixas de profundidade, reflexos horizontais e sombra sob o tabuleiro. As margens receberam bordas de capim e a trilha ganhou transições irregulares.

Na área A, o posto recebeu soleira, base, chapa do telhado e marquise com espessura. Os embarques ganharam estrias e guardas laterais com abertura no eixo da travessia. As três áreas usam a escada e os materiais compartilhados. Foram geradas 18 capturas nesta rodada, incluindo os detalhes da escada e da cabeceira sul em 2×. Os 21 percursos de ida e volta passaram novamente no Godot com Kael e seguidor. A composição mais detalhada foi feita em B.
