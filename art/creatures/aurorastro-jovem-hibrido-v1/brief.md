# Aurorastro jovem — animação híbrida

Reconstruir uma marcha quadrúpede nítida em células de 112 × 112 px, apoio (56, 100), frente SW e costas NW. A referência de identidade é a folha estática `../soulmonsters-overworld-v2/aurorastro-jovem/duas-vistas.png`.

Os vídeos de walk SW/NW orientam a alternância, a flexão e a leitura dos contatos. Foram desenhadas quatro cadeias de quadril/joelho/tornozelo/pata na grade final. Um par diagonal apoia enquanto o outro levanta, passa e alcança o próximo contato. A marcha tem seis poses e tempos de 140/100/120/140/100/120 ms.

Rosto, pelagem, corpo e padrões da grande cauda usam os pixels da fonte. A cauda faz uma acomodação rígida de um pixel por chave; o encaixe é coberto pela pelagem original, e os desenhos turquesa e lilás permanecem íntegros. O idle tem quatro poses, patas da fonte apoiadas e acomodação discreta da cauda.

Camadas distintas no Aseprite guardam a cauda, as quatro patas e o corpo. Alpha binário, paleta aprovada de vinte cores e amostragem sem filtro. A ondulação ampla da cauda observada no vídeo não foi incorporada nesta versão. Nenhum pixel do vídeo foi incorporado aos atlas.
