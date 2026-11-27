# Revisão — rabbito

Data: 2026-11-13. Crítica independente: `/root/animation_pixel_critic`, 6.5/10. BLOQUEADO: recuperar volume da cabeça/peito e patas curtas nas caminhadas. A fonte SW tem 1.439 pixels opacos; walk SW tem 1.097–1.203 (menos 16–24%). A silhueta aparenta idade acima da fonte.

## Método e verificações

Duas gerações ImageGen de caminhada, seis poses por vista. Importação de grade, escala comum por folha, paleta e alfa finalizadas no Aseprite. Nenhum desenho regional de membros foi aplicado por deformação. Idle autorado da pose de repouso aprovada, com quatro quadros por vista e ciclo 750/200/750/200 ms.

A auditoria confirma cabeça, apoios, silhueta e pixels fora da região de peito idênticos à fonte. A variação de 2–4 pixels internos é sutil e pode ser quase imperceptível a 1×; não há arranco ou translação global.

QA: 20 poses, zero erros mecânicos de alfa/paleta/limites/ilhas mínimas. ASE reaberto: 20 quadros, três camadas, quatro tags, pixels achatados idênticos aos atlas exportados. Arquivos: `validacao.json`, `auditoria-aseprite.json`, `idle-regioes-protegidas.json`.

A aprovação mecânica não substitui a avaliação visual; a integração não foi modificada. O lote contém 10 gerações iniciais de walk, 60 poses geradas e 40 quadros de idle autorados, sem vídeos e sem gerações de idle. Não há medição comparável para afirmar economia percentual de tempo ou tokens.
