# Evolução — Elo ascendente

Direção baseada nos dois rascunhos enviados pelo usuário: plataforma de pipa luminosa, losangos que ascendem convertendo o Soulmonster em luz, ovo azul com núcleo de Elo e segunda luz que revela a evolução depois da quebra.

## Assets editáveis e integração

Fonte: `art/vfx/evolution-elo-v2/elo-evolucao.aseprite`. Quatro camadas: plataforma, coluna, elos e ovo. Cada atlas PNG tem 16 células de 192×192 em uma linha (3072×192), fundo transparente, 10 cores compartilhadas, sem filtro suave. Apoio de referência em (96,165); origem no palco em (96,5), que mantém o solo em y170. Cada PNG possui JSON do Aseprite e há um manifesto do kit.

Tags da fonte: formação 1–4, ovo 5–8, fissuras 9–12, quebra 13–16. O runtime usa plataformas/elos/feixe em ciclos independentes e sincroniza os estágios do ovo ao relógio de 6,2s. Os sprites aprovados de cada criatura permanecem separados dos efeitos; os mesmos assets atendem todas as famílias.

Consumidor: `godot/scripts/campaign/evolution_pixel_stage.gd`. A luz ascendente usa máscara de pixels para atingir o corpo de baixo para cima; a evolução aparece inicialmente luminosa e ganha sua paleta após a quebra. O kit de nascimento inicial permanece separado.

## Verificação

- 304 verificações do palco e animação: zero falhas.
- Testes de evolução/sessão: OK, incluindo consumo único, pular e redução de movimento.
- Capturas da interface em 960×540, 1280×720, 1600×900 e 1920×1080, sem recorte do palco.
- Atlas com alpha binário e cópias runtime idênticas; fragmentos finais do ovo inteiros nas células.
- Prévia `evolucao.gif` montada de 63 capturas do Godot, ampliadas por nearest; não é uma animação de concept art.
- Aviso ambiental: cache de shaders indisponível no sandbox, sem impedir renderização OpenGL. Áudio e controle físico não auditados manualmente.

Aguardando aprovação visual do usuário. Sem push nesta etapa.

Revisão visual independente: 8,5/10, sem bloqueantes. Confirma fluxo legível, identidade pipa/Elo e continuidade do apoio; áudio não avaliado.
