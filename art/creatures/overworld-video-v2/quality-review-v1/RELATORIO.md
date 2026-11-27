# Auditoria de qualidade — 21 clipes, sete anatomias

Fotografia do lote no início desta revisão: 260 clipes concluídos, um marcado como falha de processamento e geração em andamento. O lote permanece ativo, conforme a solicitação anterior. A revisão usa uma amostra fixa de 21 clipes: deslocamento SW/NW e idle SW de sete criaturas. Não certifica os demais vídeos.

**Conclusão: a geração de vídeo melhorou as poses, mas os resultados não devem ser integrados em bloco.** Há material aproveitável com acabamento e tomadas cuja anatomia exige nova geração. Um MP4 concluído não equivale a um spritesheet aprovado.

## Comparação

- [Comparação animada: original × recortes atuais × poses do vídeo](comparar.html), em1× e2×, sobre um recorte de captura real do mapa. É um visualizador diagnóstico, não um playtest no Godot.
- [Vídeos e extrações](index.html).
- [Prancha de poses](comparacao.png): cada linha apresenta originalSW, quatro quadrosSW, originalNW, quatro quadrosNW.
- [Métricas](metrics.json).

## Destino recomendado

| Criatura/anatomia | Resultado | Próxima ação |
| --- | --- | --- |
| Viúva jovem / multipatas | Melhor candidata da amostra: patas articulam em grupos, corpo e ornamentos reconhecíveis, vistas consistentes | Aproveitar o vídeo; limpar juntas/patas finas e conferir contatos/loop antes do jogo |
| Azulfazo / voador | Batida verdadeira com abertura e recolhimento das asas; identidade e vistas reconhecíveis | Aproveitar poses; finalizar contornos, rosto e emenda do ciclo |
| Aurorastro jovem / quadrúpede | Passada e cauda têm movimento relativo, com identidade preservada nas vistas inspecionadas | Selecionar ciclo e limpar pixels; separar oscilação da cauda de deriva do tronco |
| Anaconda cavaleiro / bípede | Escorços e passada novos; rosto, capacete e equipamentos reconhecíveis | Aproveitar com limpeza temporal de detalhes; rever mão/arma e emenda do ciclo |
| Azulongo / nadador | Ondulação adequada; cabeça e direção reconhecíveis, variação grande da cauda | Aproveitar com seleção/limpeza; fixar referência no centro corporal, sem normalizar cada bounding box |
| Anaconda jovem / serpentino | Falha anatômica na caminhada: SW perde as voltas ornamentadas; NW transforma cabeça/pescoço numa grande argola | Regenerar os dois deslocamentos; preservar o idleSW, que mantém melhor a identidade |
| Avelince bebê / forma pequena alada | SW e idle têm batida real e rosto reconhecível; NW gira até vista traseira simétrica e troca a cauda de lado | Aproveitar SW/idle com limpeza; regenerar o deslocamentoNW com orientação mais restrita |

A revisão independente de quatro dessas anatomias avaliou os vídeos de Anaconda jovem em3/10, Azulongo e Viúva jovem em7/10 e Avelince bebê em5/10. As respectivas extrações receberam3/10,6/10,6/10 e5/10. Essas notas pertencem à amostra revisada e não foram extrapoladas para o catálogo. As avaliações de Azulfazo, Aurorastro e Anaconda cavaleiro acima vêm da inspeção direta das pranchas pelo agente principal.

## O que os números mostram — e o que não mostram

- Nenhum dos 21 clipes perdeu conteúdo na janela de extração nativa medida. As transformações anatômicas vistas nas serpentes já estão nos vídeos; não foram causadas pelo recorte.
- A sobreposição das máscaras entre o primeiro e último quadro ficou entre0,974 e1,000. Condicionar o início/fim ajuda a reencontrar a silhueta, mas **não garante continuidade dos detalhes, da velocidade ou da fase**.
- Não foram detectadas ilhas opacas de um/dois pixels nas extrações amostradas. Isso não comprova ausência de ruído de cor, serrilhados, linhas internas quebradas ou defeitos nas patas.
- A cor/clusters de contorno ainda variam entre os quadros, mesmo com paleta compartilhada. É necessária uma passada temporal de pixel art; não basta limitar o número de cores.
- Variação de área em asas e caudas é esperada. Avelince muda de41 para26px de altura em uma pose frontal ao recolher as asas; esse número sozinho não prova encolhimento do corpo.
- A borda inferior de Azulongo varia de86 a104px principalmente pela cauda. Não deslocar automaticamente cada quadro até o fundo: isso apagaria o movimento correto e introduziria deriva no centro corporal.

## Ordem de refinamento

1. Fechar um caso forte: Viúva jovem, com limpeza dos oito quadros em ambas as vistas, seleção por contatos das patas e conferência do loop.
2. Conferir essa folha no renderer do jogo em escala1, sem alterar os demais modelos.
3. Usar os critérios do caso fechado para separar o restante em aproveitar, limpar e regenerar.
4. Refazer apenas as tomadas reprovadas, com foco em anatomia/direção; não desperdiçar os idles ou a vista oposta que já funcionaram.

Nenhum atlas integrado foi substituído nesta revisão. O fluxo de geração permanece em execução; os resultados de qualidade ficam separados da fila ativa para evitar sobrescrever seu progresso.
