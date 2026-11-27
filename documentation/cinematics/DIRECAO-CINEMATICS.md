# Direção de cinematics — Soulmonsters

Decisão do autor em03/11/2026: dirigir cenas para transmitir emoção e usar H3 com inteligência. **Cada cinematic entregue terá no máximo12 segundos.** Não confundir duração solicitada ao modelo com duração medida do MP4.

## Antes da geração

Escrever uma frase: o que o jogador sente no começo e o que muda no fim? Escolher uma ação legível por plano e no máximo três momentos, conforme a cena. Uma transformação não é apenas recolorir; uma reação não é apenas aproximar a câmera. Gesto, pausa, direção do olhar e som precisam contar a mesma intenção.

Conferir o local real e a identidade aprovada. O design físico mascarado do Retalho e suas marcas não autorizam inventar causa de possessão. Não antecipar revelações. O vídeo termina numa situação que se conecta ao próximo gesto de gameplay.

## Decupagem e continuidade

- Cortes motivados: um ruído interrompe a caminhada; corte revela sua causa; contraplano mostra consequência emocional. Não cortar apenas para preencher tempo.
- Preservar eixo de olhar e geografia, apoio no solo, roupa, rosto, número de membros e pontos de amarração.
- As referências têm funções explícitas: primeiro quadro/câmera, último quadro/ação, identidade completa e cenário. Não duplicar um recorte esperando que o modelo conheça o personagem inteiro.
- Não incluir criatura numa referência de tomada só de pés: ela pode surgir no quadro indevidamente. Restringir elenco ao necessário para aquela tomada. Em reação com ambos, usar cena conjunta para fixar relação/escala.
- Escolher entre um latente com guias temporais e tomadas separadas conforme a ação. Latente único não garante identidade; cortes separados não garantem ritmo. Evitar pedir troca de câmera, aparecimento, atuação complexa e transformação simultaneamente sem guias.

## Uso do H3 local

Reutilizar modelos e fluxo já instalados, sem API paga. Não regenerar planos bons para corrigir a montagem. Primeiro testar o plano que falhou; só multiplicar o método após inspecionar o resultado. Fornecer poses iniciais/finais coerentes e ações pequenas que possam interpolar sem inventar anatomia.

O modelo pode renderizar ~5 segundos mesmo para uma ação útil de2: selecionar o trecho vivo na edição, sem acelerar arbitrariamente gestos ou manter espera vazia. Medir o arquivo final; limite absoluto12s, margem preferida9–11s conforme a cena. Filmes anteriores mais longos não são automaticamente alterados por esta regra; aplicar a novas entregas e revisões solicitadas.

## Som e revisão

Som deve ligar causa e reação: passos, galho, papel e respiração. Não presumir que áudio gerado tem fala correta nem adicionar locução por conveniência. Cortes de som não podem mascarar deriva visual. Escuta e reprodução contínua são verificações distintas de decodificação e prancha de frames.

Aceite técnico: MP4 decodifica integralmente, duração<=12s, sem frame preto acidental, rosto e figurino consistentes, sem personagem ou criatura extra, anatomia/pivôs mantidos, eixo e apoio legíveis. Rever movimento e áudio antes de chamar aprovado. Quadros-guia corretos e prompt rigoroso não comprovam fidelidade do vídeo.

Registrar fonte, prompts, modelos, seed, recibos, decisões de montagem e limitações. Nunca promover rejeição do autor para asset integrado; preservar rascunho como histórico e indicar a versão candidata.
