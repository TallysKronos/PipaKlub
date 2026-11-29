# Mundo Studio · Kronasta

Execute `npm run studio:mundo` e abra `http://127.0.0.1:5258/`.

## Da planta à malha

1. Escolha o bioma, a semente, a largura e a altura. A prévia começa nas Planícies de Kronasta. A semente gera o mesmo terreno no editor e no Node para as mesmas dimensões.
2. Em **Planta**, corte o lote e desenhe o percurso. Na vista **Isométrica**, acerte as cotas, as rampas e as margens. Para pintar água ou lava, a cota define a altura da superfície, e o pincel rebaixa o leito. Arraste com o botão direito para mover a câmera.
3. Coloque a entrada e distribua árvores, marcos ou modelos GLB. O modelo externo aparece como marcador durante a edição. O JSON de posições registra caminhos relativos e coordenadas 3D.
4. Salve o `.world.json` como fonte editável. Importe o `.glb` no Blender ou no Godot como geometria de cenário. A malha inclui chão, faces expostas e líquido. Baixe também a cena .tscn para posicionar os GLBs no Godot. Os objetos de referência viram marcadores na cena. O JSON fornece as posições para scripts de montagem no Blender.
5. Teste a navegação, a colisão, as juntas e os pontos de entrada na cena do jogo antes de publicar a região.

O seletor **Mapa do jogo** abre uma cópia de um mapa já compilado. O importador traduz o relevo e os pontos das peças para a prévia. Para preservar regras de gameplay, continue usando o Mapa Studio a partir da fonte Tiled para editar eventos, saídas e colisões dos mapas existentes.

## Geração por código

```powershell
New-Item -ItemType Directory -Force tmp/mundo | Out-Null
node tools/mundo-studio/cli.mjs gerar vulcao tmp/mundo/tricordio 123 64 48
node tools/mundo-studio/cli.mjs exportar tmp/mundo/tricordio.world.json tmp/mundo/tricordio-revisado
node tools/mundo-studio/atlas.mjs tmp/mundo/kronasta 123
```

A CLI também grava uma cena Godot .tscn ao lado do GLB. Importe o conjunto na mesma pasta do projeto Godot, com os GLBs externos nos caminhos relativos indicados.

O atlas cria oito rascunhos, cada um com fonte, malha, cena Godot e posições. O `atlas.json` registra os pontos correspondentes de sete conexões entre regiões. Use regiões distintas para superfície, interior de gruta e fundo do mar. O editor representa uma superfície por célula, com rampas e leito de água. Tetos de cavernas, pisos sobrepostos e travessias precisam de peças adicionais na cena 3D.

Os rascunhos são projetos de blocagem. A integração jogável de cada região inclui caminhos entre as conexões, colisões e eventos da campanha. O servidor é local e só lê arquivos.

