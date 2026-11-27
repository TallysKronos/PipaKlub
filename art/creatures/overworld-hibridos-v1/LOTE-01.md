# Lote 01 — animações híbridas

Concluído localmente em 13/11/2026. Três novos modelos: Azulfazo, Aurorastro jovem e Azulongo. Cada um tem quatro poses de idle e seis de deslocamento em SW/NW, 20 quadros no editável Aseprite, paleta da fonte, transparência binária, apoio (56,100) e escala 1. As versões antigas permanecem como histórico nas pastas de produção.

| Modelo | Revisão independente | Situação |
| --- | --- | --- |
| Viúva jovem | 8/10, sem bloqueio | Piloto integrado e aprovado pelo usuário |
| Azulfazo | 7/10, sem bloqueio após correção | Integrado; asas com superfície mais contínua que na base |
| Aurorastro jovem | 7,5/10, sem bloqueio | Integrado; membros um pouco mais finos/angulosos |
| Azulongo | 7,5/10, sem bloqueio | Integrado; barriga e cordão simplificados |

A aprovação da Viúva autorizou continuar o método; as revisões independentes dos três modelos novos não substituem eventual avaliação individual do usuário.

## Verificações finais

- Animação: 3.954 verificações, zero falhas.
- Companheiros: 518 verificações, zero falhas.
- Playtest gráfico dos quatro híbridos: 1.342 verificações, zero falhas.
- Total das suítes específicas: 5.814 verificações, sem falhas nelas. Não equivale a regressão completa da campanha.
- 40 capturas de movimento e 12 de idle por modelo. Caminhada, corrida, direções, espelhamento, oclusão e escala nativa. Evidência em `tmp/overworld-hybrid/playtest/`.
- PNGs do runtime são cópias exatas dos atlas de Aseprite; nenhuma extração de textura do vídeo foi incorporada.
- O publicador regional anterior foi executado e preservou integralmente pixels e metadados dos dois híbridos integrados naquele momento; o mesmo desvio protege os seguintes.

As capturas foram inspecionadas para integridade e escala; não há certificação de ausência de deslizamento dos pés. Os GIFs permitem conferir a cadência. Permanecem avisos legados de identidade de NPCs/carregamento do editor nos logs do cenário, fora da alteração de animações.

## Continuidade

Quatro dos 194 modelos usam o fluxo híbrido; 190 ainda usam os ciclos regionais anteriores. A fila de vídeos continua independente e não foi interrompida nem regravada pelo lote. O próximo candidato já inspecionado é a Anaconda cavaleiro; não importar os vídeos reprovados da Anaconda jovem ou Avelince bebê NW como se fossem poses finais.
