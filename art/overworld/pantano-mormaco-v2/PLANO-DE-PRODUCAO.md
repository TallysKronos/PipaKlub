# Pântano do Mormaço v2 — plano de produção visual

15/11/2026. Entrega atual: plano e inventário. Não iniciou geração de arte, alteração dos mapas ou substituição de assets. A planta de intenção está em `planta/PLANTA.md` e `planta/planta-geral.png`.

## Resultado desejado

Construir A, B e C como uma região contínua: posto ambiental contemporâneo, canal com margens profundas, ponte metálica, escada natural e lago do guardião. O concept determina conteúdo e silhuetas; Kael, NPCs e cenários aprovados determinam densidade, contorno, luz e acabamento. Cada trecho precisa funcionar ao caminhar com um seguidor, com entradas, alturas e interações legíveis.

Aplicar o processo usado no laboratório, casa e loja: tradução → geometria → quadro-chave → aprovação → separação em peças → montagem → revisão de convivência. O mapa completo será montado com terreno e objetos independentes, permitindo profundidade, navegação e animação.

## Referências e autoridade

| Papel | Arquivo ou conjunto |
| --- | --- |
| Conteúdo principal | `art/overworld/conceitos/pantano-mormaco-v1/vista-geral.png` |
| Construção e detalhes | `posto-embarques.png`, `margens-ponte.png`, `lago-guardiao.png`, na mesma pasta |
| Processo obrigatório | `documentation/art/PIPELINE-CONCEPT-PARA-JOGO.md` |
| Escala humana | `godot/assets/kael-video/iso-v2/idle.png` e `godot/assets/npc-ds/` |
| Acabamento construído | `art/professor-laboratorio-v2/`, `art/casa-kael-v2/fachada/kit/` |
| Prova de convivência | `art/overworld/estilo/loja-piloto-v2/interior/modernizacao/convivencia-nativa.png` e versões cinza/2× |
| Paleta compartilhada | `art/overworld/estilo/paleta-mestra.hex` e `paleta-cenario.hex` |
| Contrato de terreno | `documentation/continuidade-terreno-isometrico.md` |
| Remar e história | briefs de Pântano/Remar, bíblia e âncoras registradas em `planta/PLANTA.md` |

Usar os próprios concepts e recortes como entrada da edição de imagem. Ler o texto não substitui inspecionar os volumes. O modelo aprovado do Mormaço permanece intacto.

## Diagnóstico do consumidor atual

Inspecionado `godot/scripts/overworld/swamp_structures.gd`: árvores são exibidas com filtro linear e escalas fracionárias `.14`/`.19`; grama também utiliza filtro linear. A ponte é desenhada em segmentos com postes e cordas. Isso exige revisão específica nesta região para alcançar o acabamento pedido e a estrutura metálica do concept. Esses achados não provam, isoladamente, a causa de todo defeito visual.

Não trocar filtros globalmente. O kit v2 terá sprites dimensionados para sua projeção real, exibidos a 1× com nearest, importação sem perdas e sem mipmaps. Terreno e efeitos terão tratamento próprio. Oclusão e colisão serão derivadas das bases, não do retângulo inteiro da imagem.

## Direção visual e régua

- Projeção 2:1, célula 64 × 32 px; um nível de terreno corresponde a 64 px. Kael: aproximadamente 70 px visíveis na referência.
- Um pixel do asset corresponde a um pixel da régua nativa no zoom de referência. Não reduzir uma imagem grande e tratar o resultado automaticamente como pixel art final. Ampliação de revisão será inteira e nearest.
- Contorno econômico, escuro e colorido conforme o material; evitar contorno preto grosso ao redor de cada folha ou objeto. Curvas com sequências de degraus regulares, clusters coesos e sem halo.
- Luz principal de cima/esquerda da tela, coerente com personagens; sombras em massas, contato visível na base e contraste menor no fundo. Confirmar em prancha conjunta.
- Água escura em massas amplas, faixa rasa controlada, terra clara úmida e mata oliva. Detalhes concentram-se em grupos. A trilha não disputa atenção com personagens.
- Paleta parte da extensão existente: vegetação `#29463F #3D6850 #527D56 #789661 #A5B77A`; terra `#533C3D #755044 #A07457 #C59A70 #DFBB92`; metal `#3C4357 #596177 #788497 #9DA9B5 #C8CDD1`; água `#18394E #22566D #34798A #589CA6 #95C8C5`. São cores existentes de partida, não amostras já extraídas do concept. A ficha de tradução registrará as amostras reais e a correspondência escolhida.
- Não impor 16–20 cores ao cenário inteiro. Cada material terá poucos tons bem separados; a paleta regional será compartilhada entre famílias.

Medidas propostas para o blockout, sujeitas à captura com Kael: porta do posto 80–90 px; corpo construído 120–150 px; corrimão 30–40 px; arbustos 25–55 px; árvores próximas 140–210 px, variando a espécie e mantendo a base física coerente. Uma árvore pode ser maior que o personagem sem aumentar o tamanho dos seus pixels.

O posto reserva 6 × 5 células: base isométrica de referência 352 × 176 px, antes da altura e beirais. O canvas final será calculado pela silhueta completa e apoio. Árvores, pontes e escadas também terão canvas definido após geometria, sem recortes apertados ou escalas compensatórias no jogo.

## Inventário por família

As quantidades são escopo inicial de produção, não contagem de PNGs já concluídos. Cantos, estados e eixos necessários serão fechados no blockout.

| ID | Família | Peças/variações previstas | Uso e restrição |
| --- | --- | --- | --- |
| T01 | Solo | terra úmida, cobertura vegetal e pedra; transições e máscaras | Materiais contínuos entre células, repetição 3 × 3 sem emenda evidente |
| T02 | Barranco | faces +u/+v, topo, base, cantos internos/externos | Derivados do mesmo contorno e altura; textura na mesma fase |
| T03 | Margens | rasa, profunda, raiz exposta e cantos | Mesmo recorte para solo, face e água; sem folhagem escondendo juntas |
| T04 | Rampas e escada | direções u−/v− necessárias, pés, laterais e patamares | Piso e espelho regulares, boca aberta no barranco |
| A01 | Água | superfície, faixa rasa, reflexo e contato | Canal A respeita Remar; lago C propõe −24 px; animação discreta |
| P01 | Ponte metálica | duas cabeceiras, deck, laterais/corrimões e suportes | Geometria do vão definida primeiro; corrimão próximo ordenado separadamente |
| P02 | Embarques | plataforma, suporte, corrimão e abertura de acesso | Duas margens atuais preservadas; sem poste na passagem |
| P03 | Posto ambiental | paredes/base, telhado/solar, porta e equipamento | Fonte contemporânea do concept; sem inventar interior jogável |
| V01 | Árvores | três silhuetas complementares e uma variação seca | Tronco e copa separados quando a oclusão exigir; raízes em solo firme |
| V02 | Sub-bosque | três grupos de arbustos, juncos e forrações | Variação de massa, escala e orientação, evitando carimbo repetido |
| O01 | Rochas e raízes | dois grupos de rochas e três raízes compatíveis com margem | Base e sombra próprias; não usar para ocultar falha de terreno |
| O02 | Pesquisa e marco | mastros/sensor, caixas, resgate dobrado, fragmento antigo | Objetos agrupados por função, sem novas missões implícitas |
| F01 | Vida ambiente | vapor, leve ondulação e movimento seletivo de folhas | Desligáveis para inspeção; sem esconder rosto, trilha ou sinais de interação |

Reusar um asset existente só depois de conferir encaixe na cena-piloto. Espelhar não pode inverter iluminação, equipamentos assimétricos ou a orientação estrutural de uma ponte.

## Etapas, entregas e portões

### 0 — tradução e ficha técnica

Criar `traducao.md`: obrigatórios E1…En a partir das quatro imagens; detalhes que podem simplificar; amostras hex; medidas com Kael; ocupação e folgas por objeto; distinção entre terreno, ocupantes e efeitos. Conferir acessos de todos os itens e meta regional de terraços. Fechar o inventário técnico com IDs, pegada, pivô, direção, variantes, colisão e dependências.

Saída: ficha e inventário revisados contra a planta. Se a silhueta exigir mais área, apresentar a necessidade antes de encolher objetos ou bloquear caminhos.

### 1 — blockout da região e prova da câmera

Construir A/B/C em cinza e com cores diagnósticas por cota. Inserir Kael, seguidor e volume de referência do Mormaço. Auditar percurso principal, ramais de itens, retornos, embarques, escada, cabeceiras e área da história. Delimitar apoio e água em seções.

Entregar geral por área, enquadramentos no zoom de jogo, detalhes de juntas, seção da margem e sobreposição ao concept dos volumes de referência. **Portão: aprovação da geometria e silhuetas antes do quadro-chave.**

### 2 — trecho-piloto de acabamento

Produzir primeiro uma cena representativa em lote de ensaio, com dimensões definidas pelo blockout: terra e vegetação, margem com raiz, água, trecho de ponte e equipamento. Usar o concept e recortes como entradas, mantendo a câmera aprovada. Fazer limpeza em ferramenta de pixel art, conferir silhueta, clusters, paleta, bordas e alpha. Preservar fonte editável e imagem original.

Entregar `piloto/quadro-chave.png`, `piloto/comparativo.png` (concept | piloto | jogo atual), `piloto/convivencia-nativa.png`, cinza e ampliações 2×. Kael, Rabbito e NPC de referência devem conviver na mesma escala. **Portão: aprovação do acabamento antes do lote de assets.**

### 3 — quadros-chave dos lugares

Aplicar o piloto aprovado à chegada/posto, à travessia e ao lago/clareira. Usar a mesma biblioteca visual, sem gerar três estilos independentes. Validar cada obrigatório da ficha em `checklist.md`. Produzir comparativos por lugar. **Portão: aprovação dos quadros-chave antes do corte do kit correspondente.**

### 4 — kit modular e fontes editáveis

Separar as peças a partir dos quadros aprovados. Pintar as regiões necessárias atrás das copas, corrimões e objetos removidos para não deixar buracos. Exportar PNGs com transparência limpa e dimensões nativas; manter documentos editáveis com camadas nomeadas. Produzir `kit.json` seguindo o consumidor local, sem substituir o formato por um manifesto genérico.

Cada peça registra ID, caminho, canvas, pegada, apoio em pixels, altura de apoio, orientações, colisão, chave de profundidade, relação de oclusão e, se animada, frames/durações. O apoio será medido no documento; não presumir centro inferior para todas as peças. Prompts, entradas e ajustes ficam junto aos fontes.

Terreno e pontes precisam de geometria compartilhada. O quadro-chave fornece acabamento e peças, enquanto suportes, recortes e ordenação obedecem à planta.

### 5 — integração por trecho

Montar primeiro sala de testes de juntas; depois A, B e C em pequenos lotes. Preservar IDs, flags, entradas, saídas, recursos e comportamento de Remar. Registrar substituições antes de retirar referências ao kit anterior. Não apagar assets antigos enquanto houver consumidores; qualquer limpeza será separada e verificável.

Capturar a montagem e comparar ao quadro-chave aprovado. Só marcar integrado quando o jogo da pasta principal estiver usando os novos arquivos. Não realizar push, merge ou alteração de campanha como parte implícita da produção visual.

### 6 — revisão final

Percorrer com Kael e seguidor: ponte nos dois sentidos, embarques, todas as rampas e escadas, itens, descanso e gatilhos da história. Conferir cada junta ampliada com efeitos desligados e sem atores cobrindo o defeito. Conferir A/B/C no zoom natural, cor/cinza e movimento. Executar as auditorias de mapas aplicáveis ao que foi alterado; preservar evidências e relatar limitações.

## Critérios de reprovação

- Cenário com detalhes suaves ou pixels maiores que os personagens no mesmo zoom.
- Contorno preto grosso, halo, serrilhado irregular ou textura salpicada.
- Árvores com bases ocultas ou copas cobrindo pontos obrigatórios de interação.
- Água pintada sobre chão contínuo, barranco sem face ou vazamento sob a margem.
- Ponte flutuante, corrimão atravessando Kael, escada torta ou patamar obstruído.
- Cor e contraste que façam trilha, muro e água parecerem a mesma superfície.
- Fonte de alta resolução reduzida automaticamente sem revisão de pixel e convivência.
- Preview bonito que não possa ser remontado com os mesmos volumes no jogo.

## Organização e economia

`art/overworld/pantano-mormaco-v2/`: planejamento, referências vinculadas, blockout, piloto, quadros-chave, fontes, kit e evidências. Runtime futuro: `godot/assets/overworld/kits/pantano-v2/`, com adaptação pontual dos construtores existentes.

Economizar por dependência: resolver geometria antes da pintura, aprovar uma cena-piloto, produzir por famílias com a mesma referência e gerar variações apenas quando a composição pedir. Terreno reutilizável e peças estruturais têm prioridade; animações ambientais vêm depois da leitura estática. Não iniciar vídeo ou geração em massa. Não estimar quantidade de chamadas ou prazo sem o piloto.

## Próxima ação concreta

Completar a ficha de tradução e executar o blockout A/B/C da planta apresentada. A próxima entrega visual é a região com volumes e personagens de escala; em seguida o trecho-piloto comprova o acabamento. Este documento não declara assets finais produzidos ou mapas já integrados.
