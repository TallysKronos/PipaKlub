# Gollia — evolução sombria, cinematic v1

Estado em 02/11/2026: três tomadas H3 concluídas e montagem recolhida: 18,33 segundos, 440 quadros, 24 fps, 864×480, áudio nativo H3 e dois cortes secos. Decodificação integral passou sem erros. Revisadas amostras temporais gerais e da evolução a cada 0,7 segundo; reprodução contínua e escuta de áudio não verificadas. A evolução acontece rapidamente, com crescimento anatômico menos gradual que o solicitado. Aprovação do autor pendente. Sem integração no jogo ou push.

O autor pediu cortes de anime para substituir a primeira composição estática. A produção usa três vídeos independentes, com cortes secos na montagem e áudio nativo H3, sem dissolvência entre os rostos/enquadramentos.

## Tomadas

| Plano | Ação | Comprimento solicitado | Job local |
|---|---|---|---|
| 01 | Mãos giram o eixo do Carretel Negro, pulso corre pela linha | 124 frames a 24 fps | f1139c58-31d6-4191-b8f7-eee207b8fd5f |
| 02 | Azulão se debate, anatomia evolui e Azulfazo sombrio abre as asas; câmera recua e olha de baixo | 192 frames a 24 fps | 67e4d4a5-2d0b-44bb-81f4-cf047fa927a9 |
| 03 | Corte para o rosto de Gollia: vento, sombra de asa e resistência no carretel | 124 frames a 24 fps | 9d73b837-38a9-4dd1-83f7-2fbf73204473 |

A duração exata será registrada em `video-report.json` após decodificação; o H3 pode arredondar o número de frames. Aproximadamente 18 segundos, nativo 864×480. Não é vídeo em 720p nativo.

## Arquivos

- `BRIEF.md`: identidade, lugar e narrativa.
- `image-prompts.json`: prompts integrais das imagens, ferramenta image_gen integrada.
- `video-prompts.json`: prompts integrais dos três vídeos.
- `fontes/01-carretel.png`, `02-azulao-tensao.png`, `03-azulfazo-revelacao.png`, `04-gollia-reacao.png`: quadros de cinema.
- `fontes/continuidade-*.png`: composições amplas de referência, não tomadas finais.
- `workflows/`: grafos executáveis locais, H3 ref2va + Qwen NVFP4 + VAEs instalados, sem nós de API paga.
- `jobs.json`: recibos da fila.
- `video-original/`: tomadas recolhidas quando terminarem.
- `gollia-evolucao-sombria-v1.mp4`: destino da montagem automática.
- `video-contact-sheet.jpg`: destino da prancha temporal para revisão.

O coletor foi iniciado em segundo plano, grava histórico por tomada e interrompe a montagem se houver erro. Não submete novas gerações. Para retomar apenas o recolhimento: `python tools/gollia-cinematic-v1.py collect`. Não executar `submit` novamente: o script bloqueia IDs já registrados.

## Conferência dos quadros

Preservados: Gollia masculino robusto, mecha azul, polo de nuvens, carretel preto, linha ligada à criatura; Azulão losangular e evolução A, identidade índigo/lavanda/magenta e nós negros; depósito e canal abaixo do patamar. Cortes alternam objeto, criatura e emoção em vez de manter apenas o plano amplo.

Limites a conferir no MP4: mãos/eixo realmente se articulam, carretel continua negro em todos os ângulos, crista e asas não se duplicam, a transformação mostra crescimento anatômico em vez de troca instantânea, linha permanece conectada, rabiola não se solta, Gollia não muda de idade ou escala. As pontas das asas chegam perto da borda nos planos de impacto; preservar ao menos cabeça, juntas e crista. Áudio e continuidade dos cortes ainda não aprovados.

As capturas de mapa são evidência de QA existente da campanha atualizada, não novas capturas desta sessão. Abertura do vídeo do Mormaço enviada pelo autor foi inspecionada por amostragem como referência de acabamento.
