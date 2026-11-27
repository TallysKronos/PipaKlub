# Kael encontra Retalho mascarada — cinematic v1

REJEITADO PELO AUTOR: personagens inventados e identidades inconsistentes no vídeo. Não integrar. Substituído pela tentativa de plano único em `art/retalho-cinematic-v2/`. Imagens-guia corretas não validaram a animação produzida.

Estado: três tomadas aceitas pelo H3 local em 02/11/2026 sem erros de validação, uma em renderização e duas na fila. Coletor/montador iniciado em segundo plano. Vídeo e movimento ainda não revisados; nenhuma aprovação de animação presumida.

## Decisão explícita do dono

Em 02/11/2026 o autor determinou que o primeiro encontro deve usar **Retalho masked, feroz**. Isso substitui a hipótese inicial desta produção de usar a forma original ereta. Referência: C selvagem e corcunda aprovada, com máscara berinjela física, olhos âmbar, cicatrizes coral, grandes orelhas de pipa, velas nos antebraços e rabiola presa ao nó de expedição.

Não presumir que a máscara exige uma cena de possessão, carretel negro ou transformação. O vídeo apresenta a criatura já nessa identidade. Não antecipar a revelação de Heleana ou a adoção.

## Local e continuidade

Referência de ambiente: captura existente `documentation/qa/retalho-bosque-d/01-encontro.png`, da campanha atualizada. Clareira elevada no Bosque D, árvore densa ao fundo, terra ocre e rampa conectada. Não foi feita nova captura nesta sessão. A versão atual do código ainda chama `retalho-original` Nv.22; este vídeo aplica a nova decisão artística sem modificar o runtime.

Três tomadas independentes, aproximadamente 5 segundos cada, H3 local, unidas com cortes secos:

1. Câmera baixa acompanha dois passos de Kael; ele para ao ouvir folhas e um galho.
2. Retalho mascarada avança curvada dois passos, finca as garras, rosna e inclina as orelhas. Movimento de câmera lateral e aproximação curta.
3. Contraplano: Kael recua meio passo, ergue a mão, recupera a postura e prepara o carretel. Termina antes do duelo.

Sem rabiola cortada, amarração entre Kael e Retalho, ferimento, morte ou vitória. Não inventar novos poderes. Ausência de Rabbito nos recortes não altera o parceiro de jogo.

## Arte e ferramentas

Três guias em `fontes/01-chegada.png`, `02-retalho-mascarada.png` e `03-kael-reacao.png`. Ferramenta integrada image_gen; prompts integrais em `image-prompts.json`. Referências de identidade preservadas em fontes; originais gerados também preservados em `.codex/generated_images/01a17924-9eaf-7951-8ded-c6920198ad3f/`.

Anime 2D cel simples, contorno limpo, cores chapadas e sombras econômicas. Máscara, corcunda, olho âmbar, braços longos, duas pernas, bambus, nós e rabiola conferidos nos guias. A prancha original foi consultada antes da correção do autor, mas não alimenta os novos planos de Retalho no H3.

## Fluxo local

`tools/retalho-cinematic-v1.py prepare|submit|collect` reutiliza a infraestrutura das tomadas de Gollia, com nomes, saída, prompts e imagens próprios. Os padrões do Gollia permanecem iguais. Sem API paga, download de modelos, alteração de jogo ou push.

Grafos em `workflows/`, recibos em `jobs.json`, tomadas recolhidas em `video-original/`. Saída montada: `kael-encontro-retalho-mascarada-v1.mp4`. Codec/audio, duração e frames são registrados após conclusão em `video-report.json`; conferir `video-contact-sheet.jpg` e o movimento antes de aprovar.
