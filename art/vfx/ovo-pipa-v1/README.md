# Ovo-pipa — concept do usuário em pixel art

Papel marfim, varetas e nós azuis, sigilo de Elo e fita em espiral. A casca abre em pétalas de papel, preservando os pontos de apoio.

Fonte `ovo-pipa.aseprite`: 16 frames, quatro camadas. Ordem de composição obrigatória:

1. `fita-tras` — passagem azul mais escura, escondida pela casca.
2. `casulo-fundo`.
3. `casulo-frente`.
4. `fita-frente` — passagem ciano iluminada sobre a casca.

Cada camada tem PNG + JSON; células 192×192 em atlas 3072×192. O composto pronto está em `ovo-pipa.png` + JSON. `fita.png` é um composto isolado das duas passagens apenas para inspeção; desenhá-lo inteiro sobre o ovo perde a oclusão. Na integração, usar os quatro passes na ordem acima ou a imagem composta pronta.

Formação 1–4; pulsação 5–8; despertar 9–12; abertura 13–16. Sequência de 2,68s, tempos não uniformes. A fita afina nas laterais e seu raio acompanha a abertura. O ciclo fechado é uma oscilação suave, sem completar uma órbita.

Prévia atual: `previa-profundidade.gif`; ciclo fechado: `ovo-fechado-profundidade.gif`. `prancha.png` mostra os 16 frames. Paleta compartilhada de 14 slots e alpha binário. Composição das quatro camadas confere exatamente com o PNG completo; oclusão traseira e passagem frontal verificadas em cada pose fechada no manifesto.

Integrado localmente ao fluxo de evolução do Godot. O núcleo recebe a silhueta dinâmica do parceiro atual durante a incubação e da nova forma durante a abertura; não há criatura fixa pintada. Veja `documentation/art/evolucao-ovo-pipa-v1/`. Sem push.

Revisão independente da profundidade: 8,5/10, sem bloqueantes. A fita desaparece atrás da casca, reaparece nas laterais e mantém continuidade durante a abertura.
