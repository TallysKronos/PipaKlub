# Cenários regionais de Kronasta

## Escala e contatos

Os 15 arquivos em `mapas/` usam as plantas de campanha em `godot/assets/overworld/maps/`. Uma célula mede 1 m na cena Blender. X corresponde a u e −Y a v. A câmera ortográfica vê as faces +u e +v a 30° de elevação. O losango projeta 64 × 32 pixels no Godot. O desnível de 1,633 m projeta 64 pixels. As medidas físicas são uma convenção de autoria. A escala observável continua sendo a grade da campanha.

Cada arquivo contém terreno, escarpas, travessias, objetos vinculados por malha e os contatos de campanha como marcadores de editor. Os relevos usam as cotas e as duas extremidades de cada rampa. Os marcos grandes ocupam as pegadas das peças existentes. O altar de Estratonte e as chaminés junto de Tricórdio ocupam células de água ou lava. As incrustações dos quatro guardiões são recortadas por célula, nível e material para terminar na borda do patamar.

## Integração

O overworld usa a geometria e as cores exportadas pelo Blender. O Godot ilumina cada modelo em um SubViewport ortográfico e reutiliza a sua vista nas instâncias do mesmo mapa. A ordenação, a oclusão, a câmera, os atores e as interações continuam no canvas da campanha. O perfil de escarpa é a mesma malha normalizada nos dois ambientes. O jogo adapta cada extremidade às cotas de corte da câmera. Os shaders existentes mantêm o movimento da água e da lava. Os baús, balizas de mergulho e pipas de missão continuam sob o controle de seus sistemas de jogo.

## Reprodução

1. Execute `blender -b --python-exit-code 1 --python art/overworld/kronasta-blender/build.py` na raiz do projeto para gerar os arquivos editáveis e o kit de runtime.
2. Execute `blender -b --python-exit-code 1 --python art/overworld/kronasta-blender/proof.py` para reabrir os 15 mapas e renderizar a praça com material cinza, com acabamento e em vista oblíqua.
3. Execute `godot --path godot --script res://tools/kronasta_blender_capture.gd` em uma sessão gráfica para capturar os 15 destinos e a entrada do Trono das Marés pela cena de campanha. O roteiro usa uma sessão fictícia em memória.
4. Para explorar uma área específica sem avançar um save, use por exemplo `godot --path godot res://scenes/overworld_preview.tscn -- --area=planicie-d --art-preview`.

As capturas de cenário ficam em `provas/`. A foto `campanha-trono.png` inclui Kael, a Capiboia, o guardião e o HUD de campanha. As outras capturas do Godot isolam a arte para revisão.
