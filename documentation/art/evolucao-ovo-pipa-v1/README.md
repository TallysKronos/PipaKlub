# Ovo-pipa aplicado à evolução

Prévia real do Godot: Rabbito → incubação → Rastro dos Ventos. O mesmo componente resolve a forma atual e a nova forma pela tabela de evolução.

1. Losangos ascendentes convertem o parceiro em luz.
2. A criatura sobe até o núcleo, enquanto papel e varetas formam o ovo.
3. O papel fica translúcido: a silhueta real do parceiro permanece dentro, recortada pela lente interna.
4. A casca abre em pétalas e mostra a silhueta da evolução.
5. A nova criatura ganha cores e assenta na plataforma, enquanto a casca se dissolve.

A fita usa passagens separadas atrás e à frente. Os sprites dos Soulmonsters não foram redesenhados, esticados ou substituídos. A forma em incubação fica centralizada por seus pixels opacos; a revelação usa posições inteiras e mantém o apoio final.

## Verificado

- 310 verificações do palco/animação: zero falhas.
- Suíte `evolution_checks.gd`: OK, com progresso isolado, requisitos, consumo único, confirmação/cancelamento, pular e movimento reduzido.
- Interface capturada em 960×540, 1280×720, 1600×900 e 1920×1080, sem recorte do palco.
- Quatro atlas usados pelo Godot conferem exatamente com os exportados do Aseprite.
- Revisão independente: 8/10, sem bloqueantes. A leitura completa da nova forma ocorre com o fade final da casca, pois o vão das pétalas é estreito.
- Cache de shaders sem permissão no sandbox; renderização OpenGL ocorreu normalmente. Áudio e controle físico não auditados manualmente.

`rabbito-evoluindo.gif` reúne 63 capturas do palco no Godot, ampliadas em 2× nearest. `sequencia.png` mostra oito momentos; `no-jogo-1280x720.png` mostra o ritual na interface. Integração local; sem push.

A suíte de sessão foi repetida em headless e encerrou com código 0. A coleta gráfica imprimiu OK e produziu as capturas, mas seu processo precisou ser encerrado após ficar pendente no fechamento.
