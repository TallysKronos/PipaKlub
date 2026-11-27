# Correção de oclusão do ovo-pipa

Correções pedidas pelo usuário:

- Removidos o círculo azul desenhado no núcleo, a transparência do papel e a silhueta durante a incubação fechada.
- O ovo fechado permanece opaco, com o sigilo e sua fita.
- Na abertura, a silhueta da evolução é recortada somente pelo vão real entre as costuras das pétalas, com largura sincronizada à pose do atlas.
- O corpo completo não é desenhado atrás da casca durante o fade. Ele aparece na coluna de luz apenas a partir de 4,65s, quando a casca já terminou de sair, e então pousa e ganha suas cores.

As artes aprovadas do ovo e dos Soulmonsters foram preservadas. A correção está na composição, máscara e cronologia do consumidor Godot.

Verificação: 320 verificações do palco, zero falhas; suíte de evolução/sessão imprime OK. Testes adicionais verificam ovo fechado sem ghost e ausência de corpo desmascarado nos instantes 3,85/4,0/4,2/4,4/4,64s. O teste de sessão reporta duas instâncias e um recurso ainda em uso no encerramento; isso não é validação de ausência de vazamentos de memória. Cache de shaders continua indisponível no sandbox, mas as 63 capturas OpenGL foram produzidas.

Prévia real: `rabbito-evoluindo-corrigido.gif`, ampliada em 2× nearest. `sequencia.png` mostra os momentos críticos. Integração local; sem push.

Revisão independente dos quadros críticos: 8/10, sem bloqueantes nestes dois defeitos; confirma casca fechada sem janela e ausência de membros vazando. O processo de teste de sessão foi encerrado após imprimir OK e ficar pendente no fechamento.
