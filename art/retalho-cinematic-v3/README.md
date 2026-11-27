# Retalho — cortes dinâmicos com referências completas

Correção do autor: preservar o caminhar e cortes de anime. A direção de plano amplo contínuo v2 foi interrompida, somente seu job `32042660-9a0d-41dc-9e1a-0cf9a50238bb`, para não gastar GPU na proposta substituída.

Diagnóstico: v1 alimentava o H3 com o mesmo recorte duplicado como referência, sem identidade humana completa. Isso deixou espaço para inventar um monstro no plano de botas e um humano no plano de Retalho. Prompts negativos sozinhos não impediram a deriva.

## Piloto primeiro

Uma tomada de caminhada de124 frames solicitados, 864×480, 24fps. Três referências: começo com o pé suspenso; fim com ambos os pés no chão; Kael completo como identidade, sem mostrar seu fundo branco nem mudar a câmera. Guias latentes no primeiro e último quadro. Nenhuma referência do Retalho entra nessa tomada: a criatura deve ficar fora do enquadramento.

Quadro final gerado com image_gen integrada a partir de `art/retalho-cinematic-v1/fontes/01-chegada.png`: mesma câmera e figurino, modificar só a passada para ambos os pés plantados, sem criatura ou novo objeto. Original preservado: `C:/Users/user/.codex/generated_images/01a17924-9eaf-7951-8ded-c6920198ad3f/exec-76346cda-2357-4981-b0a4-574b046e02ea.png`.

Job local aceito sem erros: `c9761d74-09d0-4909-872c-af21239097bb`. Vídeo ainda em geração. Não chamar o piloto corrigido antes de inspecionar animação, anatomia e ausência de criaturas.

Atualização: piloto concluído (124 quadros, 5,17s); amostras temporais inspecionadas, sem criatura inventada, duas pernas e roupa preservadas. A passada se resolve cedo; cortar para2,5s na montagem final. Isso não equivale a aprovação do dono ou revisão de áudio.

Continuação iniciada após o teste: novos quadros finais image_gen em `restantes/fontes/02-retalho-rosnado.png` e `04-kael-fim.png`, com a mesma câmera e identidade, mudando somente mandíbula/garras/rabiola do Retalho e expressão/palma do Kael. Prompts integrais das imagens em `restantes/image-prompts.json`.

Jobs aceitos sem erros: aparição `e89c3804-4761-45f6-a0cb-4ecff80b3e77`; reação `771faeac-7b2b-42fb-89f8-305e13363d62`. Para não convocar humano indevido, a tomada da criatura não recebe imagem humana; somente corpo completo antes/depois. A reação recebe começo/fim, identidade completa do Kael e cena ampla dos dois. Coletor `tools/collect-retalho-v3-final.py` salva tudo e monta os três planos. Destino `kael-encontro-retalho-masked-v3.mp4`, cerca de13s, ainda sem revisão final. Sem integração no jogo.

## Continuação após conferir o piloto

Preservar montagem em três cortes: passos de Kael → aparição feroz do Retalho masked → reação de Kael. Para os próximos planos, incluir a cena ampla com os dois personagens como referência de escala/localização e a identidade completa de cada personagem pertinente. Gerar início e fim de cada ação, com movimentos curtos, sem revelar personagens fora da referência, evoluir ou transformar identidade. Não gerar novamente todos os vídeos antes de validar esta mudança de método.

`tools/retalho-cinematic-v3.py prepare|submit|collect` usa a infraestrutura local H3, sem API paga; recolhe o MP4 sem recodificar uma tomada única. Recibos, grafo e prompts completos nesta pasta. O arquivo é um piloto da primeira tomada, não a cinematic completa. Nenhuma integração de jogo ou push.
