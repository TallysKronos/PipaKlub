# RevisÃ£o â€” carcara

Data: 2026-11-13. CrÃ­tica independente: `/root/animation_pixel_critic`, 7.5/10. Sem achados bloqueantes nesta revisÃ£o; pronto para comparaÃ§Ã£o de ritmo no renderer, sob responsabilidade da integraÃ§Ã£o.

## MÃ©todo e verificaÃ§Ãµes

Duas geraÃ§Ãµes ImageGen de caminhada, seis poses por vista. ImportaÃ§Ã£o de grade, escala comum por folha, paleta e alfa finalizadas no Aseprite. Nenhum desenho regional de membros foi aplicado por deformaÃ§Ã£o. Idle autorado da pose de repouso aprovada, com quatro quadros por vista e ciclo 750/200/750/200 ms.

A auditoria confirma cabeÃ§a, apoios, silhueta e pixels fora da regiÃ£o de peito idÃªnticos Ã  fonte. A variaÃ§Ã£o de 2â€“4 pixels internos Ã© sutil e pode ser quase imperceptÃ­vel a 1Ã—; nÃ£o hÃ¡ arranco ou translaÃ§Ã£o global.

QA: 20 poses, zero erros mecÃ¢nicos de alfa/paleta/limites/ilhas mÃ­nimas. ASE reaberto: 20 quadros, trÃªs camadas, quatro tags, pixels achatados idÃªnticos aos atlas exportados. Arquivos: `validacao.json`, `auditoria-aseprite.json`, `idle-regioes-protegidas.json`.

A aprovaÃ§Ã£o mecÃ¢nica nÃ£o substitui a avaliaÃ§Ã£o visual; a integraÃ§Ã£o nÃ£o foi modificada. O lote contÃ©m 12 geraÃ§Ãµes de walk (10 iniciais + duas correÃ§Ãµes do Rabbito), 72 poses geradas e 40 quadros de idle autorados; os atlas finais contÃªm 60 poses walk + 40 idle, sem vÃ­deos e sem geraÃ§Ãµes de idle. NÃ£o hÃ¡ mediÃ§Ã£o comparÃ¡vel para afirmar economia percentual de tempo ou tokens.

## Integração e teste

Integrado localmente. Rodada final: 4.042 verificações de animação e 1.672 verificações gráficas dos cinco modelos, sem falhas nessas suítes. Caminhada, corrida, direções, espelhamento, oclusão e escala nativa. Por modelo: 40 capturas de movimento e 16 de idle (2,4 s), em tmp/overworld-pranchas-lote-03/playtest/. Inspeção de captura confirmou integridade e escala; não certifica ausência de deslizamento nem equivale a regressão completa da campanha. PNGs de fonte e runtime são idênticos.

## Reprovação posterior pelo usuário

O usuário identificou perda de identidade nesta animação. A revisão anterior e os checks técnicos não capturaram a mudança de rosto, perspectiva e simplificação das asas. Esta versão foi retirada do runtime, restaurando os atlas anteriores. Não considerar a nota ou os testes acima como aprovação atual. Uma correção com corpo/rosto/rabiola da fonte bloqueados está sendo produzida separadamente, sem apagar este histórico.
