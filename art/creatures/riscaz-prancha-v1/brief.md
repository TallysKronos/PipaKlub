# riscaz — animação de overworld v1

Fonte canônica `art/creatures/soulmonsters-overworld-v2/riscaz/duas-vistas.png`. Células112×112, SW/NW, apoio(56,100), altura lógica55px. Prioridade: rosto, ângulo de câmera, volume e anatomia precisam dizer a mesma criatura da fonte; poses bonitas não compensam redesign acidental.

Caminhada: seis poses por vista em folhas ImageGen. Grade, escala comum por folha, paleta fonte e alfa finalizados no Aseprite. Anatomia/movimento: Small charcoal cream rat-like kite creature with pointed muzzle, long ears, angular green leaf/paper panels, short legs and attached long thin hooked tail. Four-legged low scamper with four connected paws, alternating support/passing, same distinctive source head and chest. Never wolf/cat redesign, no humanoid body.

Idle: oito poses totais autoradas da fonte original, quatro por vista, ciclo750/200/750/200ms. Apenas dois pixels internos variam por vista; cabeça, apoios, silhueta e centro mantêm os pixels originais. Não é caminhada reduzida nem translação global. A sutileza pode ser quase imperceptível em1×.

Entregar atlas idle448×224, walk672×224, ASE20quadros/GIFs/metadados/auditorias. Crítica independente por criatura deve comparar explicitamente com a fonte, sobretudo identidade e perspectiva, e só liberar sem BLOCKING com nota≥7. Runtime não modificado nesta etapa.
