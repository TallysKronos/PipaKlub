# mormaco — animação de overworld v1

Fonte canônica `art/creatures/soulmonsters-overworld-v2/mormaco/duas-vistas.png`. Células112×112, SW/NW, apoio(56,100), altura lógica84px. Prioridade: rosto, ângulo de câmera, volume e anatomia precisam dizer a mesma criatura da fonte; poses bonitas não compensam redesign acidental.

Caminhada: seis poses por vista em folhas ImageGen. Grade, escala comum por folha, paleta fonte e alfa finalizados no Aseprite. Anatomia/movimento: Large bulky burgundy purple orange reptilian kite beast, rounded armored body, short stout paws, orange flattened head and TWO blue water-jet chimneys on back. Keep exact source diamond armor, kite flag and burgundy tassels. Slow heavy four-paw gait, source body stays broad and low with little vertical bounce; connected water jets can ripple slightly without switching anatomy. No gorilla humanoid or extra head, no scenery/water pool under it.

Idle: oito poses totais autoradas da fonte original, quatro por vista, ciclo750/200/750/200ms. Apenas dois pixels internos variam por vista; cabeça, apoios, silhueta e centro mantêm os pixels originais. Não é caminhada reduzida nem translação global. A sutileza pode ser quase imperceptível em1×.

Entregar atlas idle448×224, walk672×224, ASE20quadros/GIFs/metadados/auditorias. Crítica independente por criatura deve comparar explicitamente com a fonte, sobretudo identidade e perspectiva, e só liberar sem BLOCKING com nota≥7. Runtime não modificado nesta etapa.
