# TV de Kael — canais em pixel art

## Design e origem

Produção no Aseprite 1.3.18.6 a partir da identidade dos cenários e das pipas almáticas do jogo. Arte original do apresentador e do anime, sem personagens de outras franquias. A disputa usa silhuetas vermelha/dourada e azul/branca inspiradas nos Soulmonsters da transmissão anterior.

Fonte editável: tv-canais.aseprite. Célula: 96×54. Atlas de runtime: godot/assets/campaign/tv-canais-v1/canais.png e canais.json, 20 frames em faixa horizontal de 1920×54. Paleta de até 24 cores; pixels opacos, sem suavização ou dithering.

- jornal: frames 0–3, 400/200/400/200 ms; apresentador, bancada, monitor da cidade e faixa de notícias.
- anime: frames 4–9, 160/100/100/100/160/300 ms; herói original, cachecol e lâmina almática com preparação, golpe e retorno.
- campeonato: frames 10–15, 160/100/80/100/160/300 ms; estádio, duas pipas, domadores, linhas e impacto; placar 1–1.
- troca: frames 16–19, 50/50/50/100 ms; barras, quebra horizontal e apagamento. Movimento reduzido usa apenas o quadro escuro.

## Integração

A abertura principal começa pelo vídeo pipa-tv-abertura-v4.ogv: locutor, pipeiros, batalha e Kael assistindo no quarto. Ao terminar ou pular, o fluxo entra diretamente no checkpoint 2, com o quarto nativo e a TV exibindo o campeonato em sprites. A TV é desligada quando Kael segue para a bancada.

O modo explícito sprite_review apresenta jornal → troca → anime → troca → campeonato durante 14 segundos para revisar as artes. Essa sequência e tv-no-jogo.gif são uma demonstração dos canais; não são a cinematic principal. tv_screen_surface.gd mapeia cada frame para o quadrilátero interno do sprite Painted_tv. A câmera aproxima Kael e a TV com escala inteira e retorna à câmera nativa ao terminar ou pular a abertura. O quarto e os atores são preservados. As janelas já usam a variante noturna.

Pausa congela programação e desativa o pulo. O encerramento solicita a operação existente finish_broadcast, sem dar criaturas, recursos ou avançar duas vezes. A TV entra em espera quando Kael começa sua fala sobre o regional.

## Revisão

Crítica independente: 7,8/10, sem achados bloqueantes. A sugestão pontual de separar os números do placar foi aplicada. O encaixe foi inspecionado no quarto do jogo. Paleta verificada no Aseprite: nenhuma cor fora da paleta. O atlas foi conferido por dimensões, alpha, contagem, duração e cobertura dos quatro tags; a ferramenta MCP validate não está exposta nesta sessão.

Prévia da arte: canais.gif. Evidências no jogo: ingame-jornal.png, ingame-anime.png, ingame-campeonato.png, ingame-troca.png e ingame-volta-quarto.png. A gravação da cena está em tv-no-jogo.gif.

Valida��o da integra��o: tv_channels_review.gd (18 verifica��es), campaign_checks.gd (207) e journey_playthrough.gd --prologue-only (64), todas sem falhas. A grava��o do GIF foi validada por decodifica��o integral.

Confirmação do fluxo cinematográfico: tv_video_handoff_review.gd exercita o vídeo real, pausa, retomada, término natural e passagem direta ao jogo. Nenhum vídeo novo foi gerado nesta revisão.
