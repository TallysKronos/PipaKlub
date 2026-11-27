# Revisão independente — Rai, Retalho Mascarada e correção de Azulíneo

Revisão somente dos arquivos, comparando atlas nativos, filmstrips ampliados, referências canônicas e tempos dos GIFs. Nenhum pixel foi editado nesta revisão. O resultado não substitui aprovação do usuário nem a conferência de cadência e deslizamento no cenário.

| Forma | Nota | Decisão |
| --- | ---: | --- |
| Rai | 7,5/10 | Sem bloqueante identificado |
| Retalho Mascarada | 7,5/10 | Sem bloqueante identificado |
| Azulíneo, correção B | 7/10 | Bloqueante pontual resolvido |

## Rai

O rosto felino, as marcas vermelhas, a pequena pipa dorsal, o sino e os três enfeites da cauda permanecem reconhecíveis em relação ao rig e à folha original. A caminhada troca a pata dianteira recolhida com a apoiada, preservando a conexão ao corpo; a traseira mantém a câmera NW, sem expor um rosto frontal indevido. Não identifiquei membros duplicados, recortes ou pequenas ilhas adicionais nas doze poses da caminhada. O idle conserva o apoio e não apresenta avanço brusco.

## Retalho Mascarada

Conserva a postura corcunda, o focinho estreito, as grandes orelhas de vareta, a pelagem rasgada e o leque de cauda do modelo aprovado. Na vista NW a face fica encoberta pela nuca; o corpo não frontaliza. A caminhada bípede alterna pernas e apoio, com braços acompanhando o movimento. As mãos e os pés continuam ligados às respectivas cadeias; não identifiquei pé duplicado ou fragmento solto. A atuação permanece contida, mas não se limita a mover pixels das pontas. O idle mantém o centro estável.

## Azulíneo — comparação A/B

Prefiro B em `tmp/azulao-evolucoes-overworld/azulineo-pixel-AB.png`: remove a pequena ilha escura da caminhada NW, quadro 5, coordenada local (18,86), preservando o contorno restante. A é a versão com o resíduo. A correção resolve a única pendência específica registrada na revisão das quatro evoluções; não altera a nota nem constitui uma nova aprovação geral.

## Limite do parecer

Os ciclos são funcionalmente legíveis nos arquivos examinados. A leitura por quadros e tempos não certifica o contato com o chão durante o deslocamento do jogo. Conferir o estado idle/walk e a velocidade do seguidor no renderer antes de considerar a integração concluída.

## Rodada seguinte — capivaras e Tecelão da Aurora

| Forma | Nota | Resultado |
| --- | ---: | --- |
| Marevia | 6,5/10 | Bloqueante: contrapasso dianteiro insuficiente |
| Capiboia Porto | 6/10 | Bloqueante: repetição de meia passada dianteira |
| Capiboia Tececorrente | 7,5/10 | Sem bloqueante identificado |
| Tecelão da Aurora | 6,5/10 | Bloqueante: repetição de meia passada dianteira |

As quatro identidades foram comparadas com os concepts canônicos e as folhas estáticas, além dos atlas nativos. Marevia mantém os quatro apoios, o casaco, a vela dorsal e a câmera NW: o pequeno focinho lateral não se torna uma face frontal. Contudo, a pata dianteira mais estendida reaparece quase igual nos quadros SW 1 e 4, sem uma oposição igualmente clara na outra pata. Exigir a troca reconhecível do par de apoio na segunda metade do ciclo.

Porto preserva casco aberto, rosto e quatro patas. A cadeia dianteira próxima repete quase a mesma posição nos pares SW 1/4, 2/5 e 3/6; a outra pata realiza a extensão mais evidente. Isso não demonstra uma passada completa alternada. Primeiro ajuste: refazer apenas 4–6 com contrapasso das dianteiras e correspondente par diagonal, sem alterar face/casco.

Tececorrente conserva rosto, arma, ombreiras e rabiola. A marcha bípede troca perna à frente e atrás, com pés ligados às canelas; o pé escuro tem contraste limitado, mas ainda se separa do outro apoio. A vista NW mantém a nuca e a projeção superior. Idle estável; sem fragmento ou corte evidente identificado.

Tecelão conserva a anatomia quadrúpede e as grandes orelhas de seda do concept. Entretanto, a dianteira distante estende à esquerda em 1/4 e recolhe em 3/6, enquanto a próxima permanece majoritariamente sob o mesmo ponto, variando em altura. Primeiro ajuste: poses 4–6 com a próxima em extensão/apoio e a distante recolhida; preservar casco e face. Os idles destes quatro não apresentam investida à frente.

Diagnóstico ampliado de pernas das capivaras: `tmp/critic-capi-legs.png`. As três reprovações acima são de movimento, não de identidade ou de acabamento geral.

## Arauto da Tempestade e Velocista Relâmpago

| Forma | Nota | Resultado |
| --- | ---: | --- |
| Arauto da Tempestade | 7,5/10 | Sem bloqueante identificado |
| Rabbito Velocista Relâmpago | 7,5/10 | Sem bloqueante identificado |

Comparação com os concepts canônicos `rabbito-family-v1/arauto-da-tempestade/concept-v2/concept.png` e `rabbito-family-v1/velocista-relampago/concept-v1/concept.png`, folhas estáticas e atlas idle/walk. A face angular, as orelhas de vareta, o peito e os três laços permanecem reconhecíveis. As vistas NW conservam nuca e costas, sem frontalização.

Nos dois bípedes, os quadros 1 e 4 mudam qual perna fica estendida e qual recolhe; 3 e 6 mostram a passagem da perna oposta. O deslocamento envolve coxa/canela/pé, não somente a ponta ou a sombra. Braços acompanham a troca de pose e a rabiola permanece ligada ao corpo. Os idles não avançam à frente. Não identifiquei membros duplicados, recortes ou pequenas ilhas adicionais nos atlas examinados. Diagnóstico ampliado: `tmp/critic-rabbito2.png`. Conferir a cadência em relação à velocidade do personagem no jogo.

## Capivaras — retorno da comparação A/B R1

Escolhas realizadas sem consultar a chave da comparação em `comparacao-gait-r1`:

| Forma | Melhor opção | Nota após correção | Resultado restrito |
| --- | --- | ---: | --- |
| Marevia | B | 7/10 | Contrapasso dianteiro identificado; bloqueante anterior resolvido |
| Capiboia Porto | A | 7/10 | Troca de apoio identificada; bloqueante anterior resolvido |

As poses 4–6 escolhidas mudam o par de apoio em vez de somente repetir a primeira meia passada. Porto recolhe a dianteira que antes retornava à mesma extensão, enquanto a outra assume a projeção dianteira. Marevia também diferencia a segunda metade e preserva as ligações sob o casaco. Face, câmera, casco/vela e rabiola permanecem consistentes com os arquivos anteriores. Comparei filmstrips ampliados e atlas a 1x; a checagem auxiliar não encontrou componentes menores que cinco pixels nas opções escolhidas.

As patas escuras têm detalhe limitado, mas ainda se conectam e separam funcionalmente do corpo no tamanho nativo. Não identifiquei novo bloqueante nesta correção pontual. A nota indica ciclo funcional mínimo, não uma certificação de atuação refinada. Mantém-se a necessidade de conferir a cadência com o deslocamento no jogo. Tecelão da Aurora continua pendente da correção específica já indicada.

## Tecelão da Aurora — comparação A/B e retratação do aceite

A comparação inicial preferiu B e lhe atribuiu 7/10. Esse aceite foi incorreto: a conferência posterior mostrou que B é byte-exato ao atlas original anteriormente reprovado (SHA256 `9B83508D0BDAB8DFD19A21AD6823E1DBCFB5326721B87A978E78140BB88DDD45`). Não havia nova evidência de movimento para alterar a decisão anterior. **Retirado o aceite de B; permanece 6,5/10 e pendente de contrapasso.**

A é a versão com trajetórias novas (SHA256 `D0B3E01385E344F7FDE75D7C2277C662A95E08B98C60350F5ABA7443D2D92C16`), mas tem rastros de pés anteriores e saliências de contorno. **Nenhum dos dois candidatos está aprovado nesta rodada.** Primeiro ajuste: preservar o contrapasso de A e limpar estes pontos locais por célula de 112 px, com quadros numerados desde 1:

- SW4: filete escuro em x55–57,y97 junto à borda do pé.
- SW5: saliência em x52,y99.
- SW6: meia-lua residual do pé antigo em x35–37,y90–94 e filete em x60,y88–91/y93.
- NW4: esporão horizontal em x51–57,y98 e ponta em x61,y97 sob a canela.

Alguns rastros ficam conectados por diagonais e por isso não aparecem como componentes isolados na QA. Diagnósticos `tmp/overworld-poderes/critic-tecelao-grid.png` e `critic-tecelao-grid45.png`. Comparar a próxima correção com A, sem retornar ao atlas B antigo. Rosto, casco, orelhas e rabiola não precisam de novo desenho.

## Tecelão — retorno C após limpeza localizada

Comparados A (passada nova antes da limpeza) e C em `tmp/overworld-poderes/tecelao-comp-{a,c}-edge-review.png`, além do atlas C nativo. **C é melhor, 7/10, sem bloqueante residual identificado nesta comparação pontual.** Os esporões de contorno e a meia-lua do pé antigo em SW6 foram retirados. O contrapasso de 4–6 permanece distinto da primeira metade, com apoios conectados e identidade preservada. Esta decisão aceita a passada nova limpa de C; não restaura o aceite incorreto de B, que continua sendo o original sem contrapasso suficiente. Seguir à conferência de cadência no renderer.
