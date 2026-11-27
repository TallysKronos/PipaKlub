# Geração integral autorizada — 13/11/2026

O usuário solicitou explicitamente gerar toda a lista enquanto dorme, incluindo o perfil experimental já testado. Foram selecionados os 771 clipes restantes; os cinco pilotos concluídos são preservados. Isso autoriza gerar os vídeos de estudo, não aprova automaticamente sua qualidade visual nem a substituição dos sprites do jogo.

O processo independente usa `overnight-overworld-video.mjs`, iniciado pelo wrapper `run-video-overnight.ps1`, sem janela. Executa um trabalho por vez, salva o vídeo/workflow/histórico após cada conclusão e atualiza a galeria. Uma falha individual é registrada e o processo tenta os demais. Problemas globais de modelo/nó interrompem a execução; indisponibilidade temporária ou fila ocupada por terceiros é aguardada, sem cancelar trabalhos alheios.

O progresso local está em [overnight.json](overnight.json), atualizado durante a execução. A [galeria](index.html) é atualizada após cada vídeo recolhido; recarregue a página para ver as mudanças. Os logs estão em `tmp/overworld-anim/overnight.log`. IDs reais ficam em `queue.json`, para evitar repetir clipes já submetidos. As gravações de estado são atômicas.

Enquanto o wrapper vive, solicita ao Windows impedir a suspensão automática; o monitor pode apagar. A solicitação é liberada ao encerrar. Isso não impede desligamento ou suspensão manual. Os testes de continuidade com servidor simulado confirmaram: falha no primeiro trabalho, conclusão e recolhimento do segundo, estado final correto e liberação do bloqueio de execução duplicada.

O tempo estimado é de aproximadamente 14 horas para o restante, com base nos cinco pilotos; a estimativa varia com carga e eventuais falhas. Não foi instalada uma automação recorrente e o processo não depende deste chat permanecer ativo. Não interromper o ComfyUI durante o processamento. Nenhum atlas do jogo é alterado automaticamente.
