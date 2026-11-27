# Soulmonster Dex — integração Godot

## Acesso e navegação

Pausa → Pipamons → Soulmonster Dex. A equipe tem um novo atalho na barra inferior. A Dex abre próxima do parceiro equipado; clicar em um card abre sua árvore. Setas/controle navegam nos cards e nós, a rolagem acompanha o foco e Voltar/Escape retorna primeiro da árvore à lista, depois à equipe.

Busca por nome ou número, ordenação por numeração/nome, filtros de estágio, origem, registros e favoritos. A ilustração usa a arte existente. Idle e caminhada usam os spritesheets existentes e suas durações; opções indisponíveis ficam bloqueadas. Habitat é uma ficha de consulta, sem viagem rápida implícita. Na árvore, esse botão passa a mostrar as condições da forma selecionada.

## Conteúdo e descoberta

O catálogo contém **229 formas únicas com arte integrada**, depois de consolidar aliases como Carcará/basica, Mata-verde/mata e Mormaço livre/normal. Não representa as 420 entradas documentais de concepts como criaturas já disponíveis no jogo.

A primeira numeração prioriza a ordem da Dex antiga e acrescenta as outras formas. Após criada, a tabela preserva os números existentes e anexa novos IDs; o gerador é idempotente. Código-fonte: `tools/build_soul_dex.py`. Pacote de execução: `godot/assets/campaign/soul-dex.json`.

Fontes: Dex anterior, catálogo documental de famílias, manifestos dos sprites integrados, arte de batalha e `evolutions.json`. A tabela consolida **142 conexões**, sendo **36 implementadas na campanha** e 106 documentais. Linhas sólidas ciano representam regras reais do jogo. Linhas tracejadas representam charts documentados, sem desbloquear evoluções nem inventar níveis/itens. Formas sem nome próprio usam família e estágio como identificação provisória de catálogo.

A descoberta vem de `sightings`, `acquiredModels` e parceiros possuídos. Registros não encontrados exibem número e silhueta com nome oculto. Abrir a Dex não descobre espécies, concede XP, cria parceiros ou altera evoluções. O contador reflete o save; as capturas de revisão 229/229 usam uma fixture isolada que conhece todas as formas.

Favoritos usam o campo opcional `player.dexFavorites`, validado e salvo pelo sistema de checkpoints existente. Com autosave desligado, seguem a política normal de gravação da campanha. Altura, peso, elementos e raridade não foram deduzidos de cores ou dos números ilustrativos das referências. Dados ausentes permanecem a catalogar.

## Verificação

- `soul_dex_checks.gd`: **1.040 verificações, zero falhas**, com renderização OpenGL. IDs e números únicos, arte das 229 formas, endpoints das árvores, correspondência entre conexões sólidas e regras da campanha, aliases, pesquisa, filtros, vazio, favoritos, árvore, direção das setas e input direcional nativo.
- Abre a rota real da campanha, salva favoritos, recarrega o arquivo do slot e confirma que consultar/favoritar não concede XP.
- Capturas da lista e árvore em **960×540, 1280×720, 1600×900 e 1920×1080**, mais um save com registros não descobertos.
- Regressão dos menus: 385 verificações/0 falhas. Campanha: 207/0. Gerador executado novamente sem modificar o hash do catálogo.
- Teclado e controle foram exercitados por eventos nativos; controle físico e leitor de tela não foram testados. O ambiente restrito informa indisponibilidade do log/cache em `user://`; fixtures completas também podem avisar sobre recursos ainda referenciados ao encerrar.

## Escopo

A consulta da árvore não executa evolução. A ação Evoluir da equipe mantém o fluxo já existente de requisitos, confirmação, salvamento e cinematic em tela cheia. Nenhum redesign de criatura foi gerado para esta interface. Sem merge ou push.
