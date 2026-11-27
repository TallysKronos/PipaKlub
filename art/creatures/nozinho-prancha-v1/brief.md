# nozinho — animação de overworld v1

Fonte canônica `art/creatures/soulmonsters-overworld-v2/nozinho/duas-vistas.png`. Células112×112, SW/NW, apoio(56,100), altura lógica55px. Prioridade: rosto, ângulo de câmera, volume e anatomia precisam dizer a mesma criatura da fonte; poses bonitas não compensam redesign acidental.

Caminhada: seis poses por vista em folhas ImageGen. Grade, escala comum por folha, paleta fonte e alfa finalizados no Aseprite. Anatomia/movimento: Small golden yellow knot/rope mouse-like kite creature. Preserve round blue face disk, round loop ears, golden knotted body and attached short tail. Small child biped with two hind feet and two short forepaws: gentle alternating foot contacts, restrained arm counterbalance. Do not change circular face or invent humanoid proportions.

Idle: oito poses totais autoradas da fonte original, quatro por vista, ciclo750/200/750/200ms. Apenas dois pixels internos variam por vista; cabeça, apoios, silhueta e centro mantêm os pixels originais. Não é caminhada reduzida nem translação global. A sutileza pode ser quase imperceptível em1×.

Entregar atlas idle448×224, walk672×224, ASE20quadros/GIFs/metadados/auditorias. Crítica independente por criatura deve comparar explicitamente com a fonte, sobretudo identidade e perspectiva, e só liberar sem BLOCKING com nota≥7. Runtime não modificado nesta etapa.
