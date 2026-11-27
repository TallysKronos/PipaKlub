# Reconstrução das animações de overworld

## Alvo aprovado

Viúva jovem, aprovada no GIF do Godot em 13/11/2026. Preservar o sprite original nítido e usar os vídeos como referência de ação, sem incorporar sua textura instável. A aprovação do método não certifica os vídeos ou as próximas criaturas.

## Ordem desta etapa

1. Viúva jovem: integrada e aprovada pelo usuário.
2. Azulfazo: reconstrução das asas, conferência das duas vistas e integração individual.
3. Aurorastro jovem: quadrúpede; conferir apoios alternados e movimento relativo da cauda.
4. Anaconda cavaleiro e Azulongo: aproveitar as tomadas inspecionadas somente depois de resolver mão/arma e cauda, respectivamente.

Anaconda jovem e a vista NW de Avelince bebê precisam de correção das tomadas ou novas poses autoradas: os vídeos revisados alteraram a anatomia/orientação. Não publicar essas extrações.

`fila-reconstrucao.csv` é uma fotografia dos 194 modelos, com disponibilidade dos clipes. Não é uma lista de aprovação artística e não controla a fila GPU. Os processos que geram vídeos continuam independentes.

## Contrato por criatura

- Células 112×112; SW na primeira linha do atlas, NW na segunda; apoio (56,100), escala de runtime 1.
- Quantidade de poses definida pela ação. Registrar cada duração de idle e os quadros de cada estado; a caminhada do runtime acompanha distância percorrida.
- Cabeça, rosto e detalhes reconhecíveis conservam a linguagem da base. Redesenhar os membros e as sobreposições que a pose exigir, em vez de deformar faixas de pixels.
- Paleta da base e transparência binária. Sem reamostragem suave ou normalização individual pelo bounding box.
- Editável Aseprite, atlas, GIFs das duas vistas, brief e revisão próprios. Conferir a folha animada e a emenda do ciclo.
- Crítica independente, nota mínima 7/10 e nenhum bloqueio, conforme a skill de Aseprite; registrar limitações, sem converter checks geométricos em aprovação visual.

## Integração e evidência

Após revisão, `scripts/overworld-xprite-v2/hybrid-review.py --id <id> --publish` verifica o contrato e copia os pixels exatos para o runtime. O script não decide qualidade artística. O publicador regional antigo preserva entradas identificadas como `hybrid-*`.

Executar os testes de animação e o playtest gráfico `overworld_visual_playtest.gd -- --hybrid-only`, que seleciona todos os híbridos integrados. Conferir caminhada, corrida, idle, SW/NW, espelhamento, oclusão e escala 1. `hybrid-runtime-gifs.py` produz os GIFs a partir das capturas reais do teste, para avaliação humana da cadência.

Os testes de estados e as capturas não garantem ausência de deslizamento dos pés nem substituem a avaliação do movimento. Registrar o que foi efetivamente observado antes de avançar cada modelo.
