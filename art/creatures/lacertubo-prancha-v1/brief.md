# lacertubo — animação de overworld v1

Fonte canônica `art/creatures/soulmonsters-overworld-v2/lacertubo/duas-vistas.png`. Células112×112, SW/NW, apoio(56,100), altura lógica84px. Prioridade: rosto, ângulo de câmera, volume e anatomia precisam dizer a mesma criatura da fonte; poses bonitas não compensam redesign acidental.

Caminhada: seis poses por vista em folhas ImageGen. Grade, escala comum por folha, paleta fonte e alfa finalizados no Aseprite. Anatomia/movimento: Large quadruped orange/teal paper-kite lizard/dragon with FOUR legs and paws, broad elongated low torso, angular reptile head and attached long segmented kite tail. Preserve source multi-panel dorsal kite sail, spars, knots and recognizable muzzle. Strong grounded four-paw diagonal gait, bend joints and alternating planted support; torso/head/sail keep same mass, no generic winged dragon redesign or new horns.

Idle: oito poses totais autoradas da fonte original, quatro por vista, ciclo750/200/750/200ms. Apenas dois pixels internos variam por vista; cabeça, apoios, silhueta e centro mantêm os pixels originais. Não é caminhada reduzida nem translação global. A sutileza pode ser quase imperceptível em1×.

Entregar atlas idle448×224, walk672×224, ASE20quadros/GIFs/metadados/auditorias. Crítica independente por criatura deve comparar explicitamente com a fonte, sobretudo identidade e perspectiva, e só liberar sem BLOCKING com nota≥7. Runtime não modificado nesta etapa.
