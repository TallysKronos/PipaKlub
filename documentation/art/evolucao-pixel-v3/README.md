# Ovo almático — casca luminosa

Refinamento do sprite conforme a referência do usuário. A casca ganha rampas de luz mais próximas do núcleo, borda acesa, reflexos agrupados e fita de energia com espessura. A aura fica numa camada separada no Aseprite, combinada com a casca apenas ao exportar `ovo.png`.

Preservados: os Soulmonsters, a plataforma, os losangos ascendentes, o feixe, a sequência de 6,2 segundos e os 16 frames de formação/ovo/fissuras/quebra. Nenhum código de evolução foi alterado nesta revisão.

Fonte editável: `art/vfx/evolution-elo-v2/elo-evolucao.aseprite` (cinco camadas). Consumidor: `godot/assets/campaign/evolution-elo-v2/ovo.png` (3072×192, células 192×192). Mesma paleta compartilhada de 10 cores, alpha binário, cópia runtime exata e fragmentos completos nas células. Manifesto e validação atualizados.

304 verificações do palco passaram, incluindo 63 capturas OpenGL. `antes-depois.png` mostra anterior à esquerda e novo à direita; `evolucao.gif` mostra a versão integrada no Godot. A prévia é ampliada por nearest, sem alterar os sprites nativos. Cache de shaders indisponível no sandbox, sem impedir a renderização.

Aprovação visual do usuário pendente; sem push nesta etapa.

Revisão visual independente: 8,5/10, sem bloqueantes. Rachadura tem menos contraste no núcleo claro, mas a separação da casca continua legível.
