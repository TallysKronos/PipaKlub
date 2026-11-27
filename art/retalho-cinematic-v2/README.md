# Kael e Retalho masked — plano contínuo v2

SUPERADO: autor esclareceu que deseja manter os cortes dinâmicos e o caminhar. Job local interrompido durante geração. Não integrar; método revisado em `art/retalho-cinematic-v3/`.

Geração local iniciada: job `32042660-9a0d-41dc-9e1a-0cf9a50238bb`, sem erros de validação. Uma tomada de192 quadros solicitados, 24fps, 864×480, guias em0 e-1. Coletor em segundo plano; cópia final preserva o MP4 original sem recodificar. Vídeo ainda não revisado. Não presumir fidelidade apenas porque o prompt a exige.

A montagem v1 foi rejeitada pelo autor: a tomada dos pés inventou um Soulmonster e outra tomada perdeu identidade humana. A prancha temporal confirmou um animal sem relação com o design no plano1 e um humano não referenciado durante o plano2. Não integrar nem usar v1 como referência de identidade.

Nova direção pedida: um vídeo único, como o Mormaço. Uma geração H3 de cerca de8 segundos, com ambos os personagens presentes nos dois quadros-guia. Kael na esquerda, Retalho mascarada corcunda na direita; mesmo cenário, mesma câmera, sem troca de elenco nem cortes independentes.

Ação contida: vigília, um passo curto e rosnado do Retalho, meio passo para trás de Kael, mão aberta e tensão antes do duelo. Movimento físico com câmera lateral curta. Nenhuma criatura adicional, transformação, captura, corte de rabiola ou revelação sobre Heleana.

Referências de criação de imagem: Kael aprovado em `art/pipa-tv-cinematic-v3/fontes/pipatv-v3-kael-identidade.png`; Retalho masked C em `art/soulgen/campaign-redesigns-v1/retalho-mascarada/concept-v2/prancha.png`; captura existente do Bosque D em `art/retalho-cinematic-v1/fontes/local-jogo.png`. As pranchas não são enviadas ao H3: apenas os dois quadros de cena contendo ambos os personagens.

Ferramenta de imagem integrada image_gen, prompts integrais em `image-prompts.json`. Vídeo H3 local, mesmo conjunto de modelos da cinematic do Mormaço. Guias no começo e fim de um único latente. Sem API paga e sem mudança de runtime. O encontro de jogo ainda usa outra forma; a nova identidade foi determinada explicitamente pelo autor nesta conversa.

Fluxo `tools/retalho-cinematic-v2.py prepare|submit|collect`; recibo `jobs.json`, gráfico em `workflows/`, prompt em `video-prompts.json`. Coleta automática preserva o MP4 original e gera uma prancha de amostras. Nenhuma animação está aprovada só por possuir quadros-guia corretos; verificar identidades do primeiro ao último frame.
