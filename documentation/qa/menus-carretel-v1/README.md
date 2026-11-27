# Lobby, equipe e mochila — Carretel v1

## Integração

- Lobby: oito destinos e três ações inferiores, cartões azul/ciano ilustrados, foco branco, dicas contextuais, nome e moedas reais. Mantém bloqueios de documentos, oficina e salvamento conforme a etapa da campanha/batalha.
- Equipe: oito parceiros visíveis (cinco acima, três abaixo), detalhes da seleção à direita, Linha, Armação e XP reais; evolução, cuidado, equipar, depósito e recompensas conectados às rotas existentes. A organização visual não cria uma nova regra de cinco combatentes ou limite de oito: todos os parceiros da campanha continuam acessíveis por paginação.
- Mochila: dez espaços por página, abas, subcategorias com contagem, quantidades, indicação de novidade e painel de detalhes. Textos longos têm uma ação de descrição completa, navegável como diálogo nativo. Kit de Remendo e Apito de Elo preservam seus usos e bloqueios.

As telas compartilham `hud_carretel_kit.gd`. O canvas lógico 1280×720 é escalado como conjunto com proporção preservada; controles mantêm áreas internas de texto. Os ícones estão em cache para impedir que recursos temporários desapareçam durante o desenho.

## Verificado

- `carretel_menu_checks.gd`: 381 verificações/0 falhas. Inclui limites de botões/rótulos, navegação direcional por eventos de input, seleção e detalhes, filtros vazios, erro/retry, paginação de 30 parceiros e 14 itens, descrição completa, abertura nas rotas reais e equipar persistido em save isolado.
- Capturas renderizadas no Godot/OpenGL em 960×540, 1280×720, 1600×900 e 1920×1080. A suíte também passou em headless; os eventos direcionais usam o input nativo do Godot.
- Campanha: 207 verificações/0 falhas. Evolução: `evolution_checks: OK`.
- Não houve teste com controle físico nem auditoria ampliada da opção de texto grande. A navegação utiliza botões nativos e as dicas reconhecem os bindings existentes.
- Este ambiente restrito registra avisos de gravação do log/cache em `user://`; algumas fixtures completas também mantêm recursos ao encerrar. Os saves usados nos testes ficam em `tmp/`, separados dos saves do jogador.

Alterações locais, sem push ou merge. As demais telas (missões, emblemas, perfil, oficina, salvar e configurações) conservam seus fluxos; o lobby passa a abrir as novas telas de equipe e mochila.
