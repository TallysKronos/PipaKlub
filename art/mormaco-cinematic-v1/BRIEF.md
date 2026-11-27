# Mormaço — aparição no Lago profundo

Estado: H3 concluído com sucesso, MP4 recolhido e prancha temporal inspecionada. Autor aprovou o vídeo e enviou `C:/Users/user/Downloads/Video Project 84.mp4` em 02/11/2026; esse arquivo tem 369 quadros a 30 fps (12,3 segundos). Não integrado ao jogo.

## Correção do dono

O primeiro quadro ficou raso e pouco imponente. A versão seguinte precisa de lago profundo e opaco: cabeça e alto da carapaça emergem, com pernas, garras, ventre e cauda invisíveis debaixo da água. Kael pequeno na margem comunica escala. Não inventar uma ilha de apoio.

Acabamento: anime antigo 2D básico, contorno limpo, cores chapadas, uma sombra dura por material. Simplificar folhagem, reflexos e vapor; evitar acabamento digital pintado e brilhos excessivos.

## Continuidade

- Local real: `kronasta-pantano-c`, Pântano · Lago profundo. Capturas e análise em `documentation/cinematics/mormaco/local-v1/`.
- Kael na margem próxima esquerda, olhando à direita. Mormaço na água à direita, voltado à esquerda. Não cruzar o eixo de câmera.
- Forma livre e possuída seguem as pranchas aprovadas em `art/soulgen/campaign-redesigns-v1/references/mormaco-git/`.
- A posse escurece corpo e carapaça, acende olhos/losangos violetas e prende cordas negras com filamentos violetas. Dois gêiseres permanecem reconhecíveis.
- O fio negro entra fora de quadro; a cena não define quem o opera.
- Aparição livre → posse → reação de Kael. Essa introdução é proposta audiovisual; o encontro atual já começa possuído. A integração narrativa ainda precisará ajustar esse gatilho.

## Produção

Imagens: ferramenta integrada image_gen, referências locais inspecionadas. Preservar os rascunhos sem usar a primeira versão rasa como guia final de vídeo.

Vídeo planejado: H3 local instalado, sem API paga, usando quadros temporais no latente e os modelos do fluxo anterior de abertura. Validar os novos quadros antes de submeter; não gerar com a profundidade rejeitada.

## Execução de 02/11/2026

- Fluxo local: `workflows/mormaco-lago-h3-local.json`.
- Prompt completo de vídeo: `video-prompt.txt`.
- Duração: 288 quadros, 24 fps, 12 segundos; geração 864×480. Não confundir eventual ampliação com resolução nativa.
- Guias temporais: 0 (livre), 120 (dor durante a transformação), 192 (possuído), -1 (Kael).
- Job: `25fb5296-b75d-4697-8486-6fd30798b66f`. Servidor local `127.0.0.1:8188`; nenhum nó de API paga. Submissão sem erros de validação.
- A sequência enviada pelo dono, `fontes/transicao-autoral.png`, orienta a ordem dos estados. Ela não é enviada ao H3 como uma imagem de múltiplos personagens: o guia intermediário foi desenhado no próprio lago para evitar que uma prancha apareça no vídeo.
- Critérios de revisão: profundidade sem patas visíveis, mesmo corpo e escala durante a posse, cordas ancoradas na carapaça, dois gêiseres, reação dolorosa antes da mudança completa, Kael na margem, eixo preservado e ausência de HUD.
- A imagem intermediária ainda tem brilho localizado nas marcas; o prompt de vídeo pede cores chapadas e sombra dura para conter acabamento digital.
