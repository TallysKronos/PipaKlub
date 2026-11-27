# Mormaço v2 — ficha de tradução

Etapas 0 e 1, 15/11/2026. A planta e o plano de produção foram apresentados antes desta blocagem. O concept de autoridade é `../conceitos/pantano-mormaco-v1/vista-geral.png`, acompanhado das pranchas `posto-embarques.png`, `margens-ponte.png` e `lago-guardiao.png`.

## Obrigatórios

| ID | Conteúdo que precisa permanecer | Tradução e conferência nesta etapa |
| --- | --- | --- |
| E1 | Posto compacto contemporâneo claro, esquadrias escuras, cobertura com solar | Volume 6 × 5 células em A, altura 130 px, painel de referência e porta 83 px. Equipamentos ficam para o quadro-chave. |
| E2 | Monitoramento ambiental, mastro, caixas e resgate dobrado | Reservados junto ao posto. Não são novos NPCs nem missões. |
| E3 | Canal que separa duas margens de terra firme | Recorte efetivo por células de água em A/B, atravessado pela ponte. |
| E4 | Dois pequenos embarques com suportes e abertura | Reservas em A, nas coordenadas reais de Remar. Contorno de referência sobre solo, sem elevar a superfície de apoio. |
| E5 | Ponte metálica com deck, corrimãos e apoios nas duas margens | Vão central e cabeceiras em A/B, corrimãos em volume simples. Apoios detalhados pertencem ao quadro-chave/kit. |
| E6 | Barrancos, borda superior, raízes e base junto à água | Faces derivadas das alturas vizinhas; amostra de margem rebaixada em C. Raízes ainda sem arte. |
| E7 | Escada natural larga entre patamares | Conexões estruturais representadas por rampas largas v−; escada receberá pisos/espelhos mantendo a mesma superfície de movimento. |
| E8 | Lago dominante irregular arredondado | Lago de C com recorte, solo 0 e água −24 px. Contorno celular provisório para navegação; arredondamento final deve manter sólido conservador e contorno compartilhado. |
| E9 | Clareira ampla antes do lago | Zona plana 9 × 6 em torno da interação atual, com Kael e Rabbito. |
| E10 | Mormaço aprovado, sem ilha, altar ou ponte no lago | Envelope cinza de escala com duas saliências para os gêiseres. Não redesenha o personagem nem valida sua escala final. |
| E11 | Vegetação agrupada apoiada em solo visível | Moldura escura marca área reservada, sem produção de copas ou árvores finais. |
| E12 | Fragmento antigo, sensor discreto e vapor contido | Reservas descritas na planta. São ambientação, sem alteração de lore ou gameplay. |

## Simplificação permitida

Reduzir inscrições do equipamento, parafusos, nervuras de folhas, pequenas pedras e ondulações distantes a clusters legíveis. Preservar silhueta, áreas de uso, volume e função. Não simplificar o posto para uma cabana, trocar metal por cordas, preencher o lago com árvores ou esconder encaixes com vegetação.

## Cor e materiais

`amostras-concept.json` registra pixels exatos do PNG original (1672 × 941), reproduzíveis em `blockout/compor.gd`:

| Papel | Pixel da imagem fonte | Cor amostrada | Uso pretendido |
| --- | --- | --- | --- |
| Água profunda | (900,230) | #063C36 | Escuro central, sem textura salpicada |
| Solo claro | (600,350) | #ECB986 | Trilha e patamares iluminados |
| Folhagem em sombra | (1470,850) | #2A3E20 | Massa vegetal de enquadramento |
| Raiz/contato escuro | (1230,650) | #251F1C | Acento localizado de contato |
| Parede do posto | (140,650) | #EEC796 | Corpo claro contemporâneo |
| Estrutura/contato próximo à ponte | (1295,492) | #1A2D2B | Escuro estrutural; não representa toda a rampa metálica |

São amostras de referência de materiais, não uma paleta final de seis cores. A extensão já aprovada em `art/overworld/estilo/paleta-cenario.hex` oferece rampas de verde, terra, metal e água. A correspondência definitiva entre amostras e paleta será conferida com os personagens no piloto, em cor e cinza. Cinzas e cores diagnósticas desta entrega servem à geometria.

## Régua e implantação

- Grade 64 × 32 px, projeção 2:1 e nível de terreno de 64 px. Kael visível ≈70 px, cerca de 1,09 níveis de altura; altura do sprite não é comprimento de uma célula no chão.
- Posto 6 × 5 células, base projetada 352 × 176 px; corpo de 130 px, aproximadamente 1,86 alturas visíveis do Kael. Porta de 83 px, cerca de 1,19 Kael. É construção térrea, sem interior ou segundo andar implícito.
- Desnível dos terraços 64 px. Rampas com 2 células de largura e 2 de comprimento. A futura escada pode dividir os 64 px em 8 espelhos de 8 px, preservando apoio contínuo do modelo.
- Pontes com 3 células de largura, incluindo folga para corrimão; área central de caminhada fica livre. Embarques A preservam as margens (16.5,18.5) e (16.5,25.5), com seis células internas de água na cota 0.
- Água de C a −24 px; profundidade não aplicada ao eixo de Remar A. Cota 0 de água/solo em A é compatibilidade de gameplay a revisar antes de qualquer mudança vertical nessa travessia.
- A/B/C permanecem 48 × 40. O posto cabe na reserva; não houve redução para caber em lote. A sombra, teto, mastros e vegetação precisam de folga visual a conferir na arte.
- Reserva do Mormaço: corpo de 224 px de largura por envelope baixo, mais duas saliências de referência. Valor provisório para comparação; sua renderização final deve usar a forma aprovada.

## Estado e portão

Produzidos mapas Tiled isolados, JSON compilados, vistas isométricas cinza e diagnósticas, aproximações 1× e juntas 2×, com Kael/Rabbito como régua. A anotação `blockout/blockout-sobre-concept.png` correlaciona marcos da fonte; não é uma reprojeção matemática entre as duas câmeras.

Próximo portão: aprovação da composição, escala e volumes. O pipeline local determina: “Não passe da etapa 1 sem isso.” Fonte: `documentation/art/PIPELINE-CONCEPT-PARA-JOGO.md`, etapa 1. Por isso a pintura do piloto e o lote de assets aguardam esse aceite.
