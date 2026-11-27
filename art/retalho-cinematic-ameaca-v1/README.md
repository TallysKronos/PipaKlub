# Retalho — atuação monstruosa do plano central

Revisão solicitada pelo autor em03/11/2026: o plano anterior parece estático e falando. Regenerar só esse plano com ação de criatura, rosnado/grunhido e aura monstruosa. Preservar passos e reação já produzidos.

## Direção

Um único gesto animal: antecipação visível no tórax/ombros → agachar e apoiar garras → um rosnado sustentado → mandíbula fecha e permanece fechada. Não alternar formas de boca como palavras. A aura plum escura com bordas coral nasce atrás da corcunda e desloca folhas/grama, sem ocultar máscara ou adicionar criatura. É um efeito audiovisual pedido; não define causa de possessão, poder de batalha, evolução ou lore.

Dois braços podem se apoiar na grama no agachamento: continuam braços com garras e velas de antebraço, não novas pernas ou transformação de espécie. Os dois pés traseiros permanecem distintos. Máscara física berinjela, olhos âmbar, duas orelhas de pipa, marcas coral e rabiola presa ao nó preservados.

## Produção

Quadro de pico criado com image_gen integrada editando o plano existente de corpo completo. Original preservado em `C:/Users/user/.codex/generated_images/01a17924-9eaf-7951-8ded-c6920198ad3f/exec-25710242-e7d0-4354-ba53-0f4771369261.png`. Fonte copiada em `fontes/02-pico-ameaca.png`. Começo/fim reutilizam a pose de vigília; pico diferente condicionado no frame48 para forçar ação corporal no meio, não só manter a boca aberta no fim.

H3 local,124quadros solicitados,864×480,24fps. Um latente com guias0/48/-1, três referências da mesma criatura, nenhuma humana. Seed3112026301. Prompt integral em `video-prompts.json`, gráfico em `workflows/`. Sem API paga.

`tools/retalho-ameaca-v1.py collect` recolhe a tomada e executa a nova montagem em `art/retalho-cinematic-direcao-v2/kael-retalho-ameaca-v2.mp4`:2s de passos,5,17s de ação inteira e4,5s de reação, aproximadamente11,67s. O script verifica duração final<=12s e decodificação.

Verificar no MP4: um rosnado não verbal, mandíbula abre e fecha uma vez, máscara/anatomia estáveis na passagem de bípede curvada ao apoio das mãos e volta, aura sem novos membros/rostos, ambos os pés plantados, ausência de fala. Prompt não garante áudio correto. Escuta e revisão contínua pendentes; não declarar aprovado apenas pelo novo quadro.
