# Pré-evoluções dos cavaleiros — overworld v1

O lote reúne 51 designs existentes em duas poses estáticas de exploração por forma. Cada vista ocupa uma célula de 80×80 e a folha mede 160×80. `elenco.json` registra os concepts, os estágios e o estado original de cada decisão.

## Escopo

51 formas documentadas: bebês, crianças e jovens das famílias com desenhos existentes; Velalvo entra como forma natural anterior/relacionada ao Voto do Elo. Os jovens Rastro dos Ventos e Mestre dos Fios entram como ramos alternativos de Rabbito, sem inventar uma ligação direta com os dois adultos cavaleiros. As três formas jovens da capivara são preservadas como alternativas, sem decidir a rota de Capibaluarte.

As famílias de Geordraco, Lacustrel, Valdrisa, Joanacendra, Cidraco, Tomoeryu, Bradamara e Rolandor só têm adultos desenhados no catálogo consultado. Suas pré-evoluções não estão definidas e exigem concepts; não foram preenchidas com parentesco inventado. O usuário confirmou nesta tarefa: por enquanto, somente as formas já desenhadas. O bebê de Rabbito também não está documentado.

## Escala e arquivos

Canvas comum 80×80 com ocupação crescente: aproximadamente 28 px para bebês, 42 para crianças e 54 para jovens; anatomias largas podem ocupar menos altura. Esses valores são metas de projeção, não novos dados biológicos. Pivô proposto (40,66), sem validação em movimento. Fontes reaproveitadas do Alvacordo mantêm seu alinhamento aprovado (40,65).

Cada pasta traz vistas transparentes, folha, atlas, fonte Aseprite e prompt. O lote reutiliza Farpim, Papisco e Velcão e reenquadra os três estágios do Gambalhote no canvas comum. O manifesto registra as variações de orientação, incluindo a frente SE do Gambalhote bebê e do Lobo-Cordeiro e as costas oblíquas do Tramassauro. Use a ordem das vistas e a orientação registrada para identificar cada pose.

## Produção

Novas bases: ferramenta integrada image_gen, concept local como identidade e Alvacordo aprovado como referência de câmera/acabamento. Aseprite headless para grade, enquadramento, alpha binário, paleta de até 24 cores, contorno e exportação. Geração assistida e normalização não equivalem a desenho integral manual. Prompts e proveniência acompanham os arquivos.

`index.html` compara os estágios com os adultos do lote anterior. `preview-todos.png` reúne as 51 folhas a 2×. As 51 folhas passaram na verificação de dimensões, cores, transparência, margens e correspondência com as vistas separadas. A conferência também encontrou as 51 fontes Aseprite. Consulte `validacao.json` para as medidas e `revisao.md` para o parecer visual.
