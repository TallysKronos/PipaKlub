# Bacia do Primeiro Vento · Mata e Ponte das Copas

A ponte marca o ponto em que Kael sai da sombra da mata e volta a enxergar a nascente. A clareira abre a vista do poço abaixo da cachoeira. Duas flâmulas com o losango de Soulmonsters assinalam a travessia. O posto meteorológico tem painel solar e antena.

## Régua e enquadramento

- A célula mede 48 × 24 pixels de mundo. O Kael da campanha usa escala 0,56 neste trecho. Uma árvore adulta ocupa 52 a 72 pixels de altura e os juncos chegam a 12 pixels. Julgue proporções com o personagem parado ao lado do tronco na câmera de exploração.
- Bases e colisões usam coordenadas da planta. O tronco determina a ordem de desenho da copa. O relevo é interpolado na direção da rampa. A ponte usa o plano do tabuleiro.
- Na mata, intercale copa vertical, copa larga com raízes e copa aberta. Reserve as flores para pequenos grupos. Concentre rochedos e juncos nos pés dos barrancos e mantenha as cabeceiras livres para a passagem da dupla.

## Luz e movimento

| Material | Tons de referência | Leitura na câmera |
| --- | --- | --- |
| Campo | `#81aa69` · `#90b770` · `#a5c67e` | Manchas contínuas entre células, lâminas concentradas em ilhas de capim |
| Trilha | `#cbb27b` · `#e2bc86` · `#e9c997` | Borda de terra batida e centro claro |
| Barranco | `#5d5b52` · `#8a7c68` · `#c0a580` | Lajes com topo iluminado, o lado mais escuro voltado para a direita da imagem |
| Poço | `#317e91` · `#52aaa9` · `#a6d5b8` | Fundo profundo escuro, transição para água clara medida a partir da margem |
| Marcação do posto | `#326077` · `#a7e3d2` · `#edc678` | Losango claro em tecido azul e pequena amarração quente |

O tronco fica apoiado enquanto a parte superior da copa se desloca até dois pixels. Os ciclos das árvores se defasam de acordo com a posição. A queda desenha a água a partir da borda superior. A célula inferior desenha a espuma sobre o poço. O horizonte usa cores próximas entre si e acompanha apenas parte do deslocamento aparente da câmera.

## Trabalhar na IDE

Abra `MUNDO-STUDIO.cmd` e escolha **Bacia em pixel art**. Selecione material, peça ou relevo e clique no losango. As cotas inicial e final iguais formam um patamar. Uma diferença de até oito pixels forma uma rampa. Use **Conferir alterações** para recompilar a prévia. **Aplicar ao Godot** grava as edições, a planta e os atlas. Reabra a cena pelo `BACIA-PONTE-2D.cmd`. As setas movem Kael e **B** alterna a blocagem.

O gerador `construir.py` usa Pillow e lê `edicoes.json` na mesma pasta quando há edições. `pecas.py` identifica as artes originais da coleção e produz recortes, sombras, ciclos e horizonte. O editor aceita o caminho de um Python com Pillow pela variável `MUNDO_STUDIO_PYTHON`.

Para revisar uma edição, atravesse a ponte e a rampa nos dois sentidos com o parceiro. Pare junto às duas margens e observe um ciclo completo da queda. Passe atrás e à frente de um tronco antes de aprovar um novo agrupamento.

