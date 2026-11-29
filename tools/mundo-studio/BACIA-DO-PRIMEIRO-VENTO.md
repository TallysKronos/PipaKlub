# Bacia do Primeiro Vento

## Região jogável em pixel art

Abra `BACIA-PRIMEIRO-VENTO.cmd` para explorar a região 2D de 40 × 39 células. As setas movem Kael, **E** abre a observação do marco próximo, **M** enquadra a Bacia e **B** alterna a blocagem. A Ponte das Copas cruza o rio no vale. A Ponte do Degelo cruza a nascente no patamar superior.

O Mundo Studio abre a planta em **Bacia em pixel art**. A fonte dos biomas, dos percursos e dos patamares é `art/overworld/bacia-2d/regiao.py`. O gerador `construir.py` usa Pillow, lê as edições da IDE e compila os atlas. Os desenhos do arco e da frente de gelo estão em `arco.py`. A adaptação das folhas dos Soulmonsters para a superfície do lago está em `fauna.py`.

As capturas de exploração, as capturas de geometria na mesma câmera e a gravação da caminhada estão em `art/overworld/bacia-2d/regiao/`. A exploração local começa no trecho do posto.

## Versão 3D para comparação

Abra `BACIA-3D-COMPARACAO.cmd` para a cena anterior. Os controles e a montagem descritos abaixo são os da versão 3D.

A região segue a água. O glaciar alimenta o rio, o rio divide as terras altas e o bosque, e o lago recebe água e minerais da caldeira. O posto de campo marca o começo da exploração. Duas pontes fecham o circuito e dão acesso aos dois lados do vale.

| Território | Marco | Fauna |
| --- | --- | --- |
| Campos | Posto da Bacia e Campos da Rabiola | Rabbito e Carcará |
| Bosque | Bosque das Copas e travessia do rio | Folhante, Brotim e Fendafolha |
| Serra | Serra dos Três Ventos | Azulão e Caravento |
| Glaciar | Glaciar do Alvorecer e Ponte do Degelo | Alvaneve e Aurorastro Jovem |
| Caldeira | Cratera de lava | Braseco e Brasim |
| Galeria | Passagem coberta entre o lago e o vulcão | Dirum e Dirubalu |
| Lago | Margens do Lago das Caldeiras | Capiboia e Mormaço |

Caminhe com WASD ou setas, corra com Shift, observe um marco com E e abra a vista geral com M. Escape volta à cena da campanha. A exploração desta cena funciona sem save.

A cena de comparação lê `godot/assets/overworld/bacia-do-primeiro-vento/regiao.json`.

O terreno visível e o movimento usam os mesmos vértices de altura. As pontes têm um piso sobre o leito do rio. A galeria atravessa um arco de basalto com aproximações em rampa. O teto se oculta quando Kael entra. A fauna usa as folhas de idle e walk do projeto e circula no habitat dela. Os marcos explicam a paisagem dentro do jogo.

## Geografia e montagem

O corte transversal começa no gelo, acima da Ponte do Degelo. A água despenca 6,4 unidades entre as linhas 32 e 33 do terreno, passa pela Ponte das Copas e deságua no Lago das Caldeiras. A margem nordeste tem depósitos minerais e borbulhamento. Mormaço e Capiboia circulam na água.

O gerador grava a cota do leito e a cota do líquido em cada vértice. O Godot usa a mesma diagonal para recortar a margem, posicionar a fauna aquática e testar o passo do jogador. A caldeira tem uma abertura a sudeste por onde o magma escorre. Os afloramentos ficam agrupados nos lábios da queda, na frente glacial, nas ombreiras da galeria e nas margens do lago.

Na câmera de exploração, os carvalhos, capins, flores e a biruta vêm dos kits do overworld. A rotação fixa da câmera permite agrupá-los em lotes no espaço 3D, com a base de cada peça na altura do terreno.

