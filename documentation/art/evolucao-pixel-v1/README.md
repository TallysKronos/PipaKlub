# Evolução em pixel art

Referência de comportamento: commit `2be6e806`. O fluxo conserva criatura brilhando → ovo azul luminoso → rachadura → quebra da casca → evolução. A apresentação dura 6,2 segundos e pode ser pulada após a gravação da evolução.

## Direção e integração

Usa os atlas idle registrados de todas as 31 formas da tabela evolutiva, incluindo aliases Carcará e Mata Verde. Sprites mantêm cores, contorno e pose de apoio. Efeitos são desenhados no Godot numa grade de 384×216; o palco cresce por múltiplos inteiros com filtro nearest. Não há interpolação de escala, retratos de concepts ou vídeos durante a transformação.

A escolha dos ramos, a confirmação e o resultado agora também usam sprites animados. A lista de ramos ganhou grade rolável e acompanhamento de foco. A rotina de evolução e seus requisitos permanecem os mesmos. O nascimento inicial usa seu componente próprio e não foi substituído.

Ovo azul com facetas cel-shaded, iluminação superior esquerda, sigilo de pipa/Elo pulsando por dentro, coronas discretas e linha em órbita. Fissuras luminosas progressivas e seis fragmentos serrilhados. Sem clarão de tela inteira. Modo de movimento reduzido chega diretamente ao resultado; pular não repete o consumo de itens.

## Validação

- `evolution_checks.gd`: OK com sessão e diretório de teste isolados, confirmação/cancelamento, gravação, consumo único, botão pular e modo de movimento reduzido.
- `evolution_pixel_checks.gd`: 298 verificações, zero falhas, incluindo atlas das 31 formas, enquadramento, cronologia, término único e 63 capturas gráficas.
- Palco conferido no fluxo real em 960×540, 1280×720, 1600×900 e 1920×1080, sem recorte do palco.
- Revisão visual independente da versão com ovo: 8/10, sem bloqueantes. Aprovação do usuário ainda pendente.
- O ambiente de teste exibiu aviso de cache de shaders sem permissão; a renderização OpenGL ocorreu normalmente. Controle físico e áudio não foram avaliados manualmente.

`evolucao.gif` é uma prévia ampliada por nearest das capturas do palco no Godot. `no-jogo-1280x720.png` mostra a integração na interface. Fontes: `evolution_ritual.gd`, `evolution_pixel_stage.gd`, `evolution_pixel_sprite.gd` e `evolution_pixel.gdshader`.
