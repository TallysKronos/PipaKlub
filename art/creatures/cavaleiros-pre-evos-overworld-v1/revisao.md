# Revisão independente — pré-evoluções

Brief: 51 formas existentes, duas vistas estáticas de câmera elevada, canvas 80×80, escala crescente por estágio, anatomia e identidade dos concepts preservadas. Contorno escuro, sombra em clusters, até24 cores, alpha binário. Poses geradas/normalizadas não validam animação ou movimento no cenário.

## Lote 1 — nove formas

Revisor independente: `alvacordo_pixel_critic`. Inspeção em tamanho nativo e ampliado sobre fundo claro.

Farpim 8/10; Papisco 8/10; Velcão 8,5/10; Gambalhote bebê 8/10; Gambalhote criança 8/10; Gambalhote jovem 8/10; Anaconda criança 8/10; Anaconda jovem 8/10; Gotim 8/10. Sem BLOCKING.

Farpim mantém32px de altura da versão aprovada, variação aceita sobre a meta aproximada28. Gambalhote bebê conserva sua frente SE original; criança e jovem conservam SW. Velcão permanece quadrúpede. Anacondas mantêm continuidade serpentina, padrões e pipa terminal; o jovem adiciona membranas. Gotim mantém silhueta de folha, rosto e pendente. Nenhuma correção localizada obrigatória.

## Lote 2 — capivaras

Capivara-boia 8/10; Remansa 8/10; Capiboia Contensor 8/10; Capiboia Condutor 8/10. Sem BLOCKING. Corpo quadrúpede e vela da criança preservados; Remansa mantém duas velas e membranas; Contensor é baixo e largo; Condutor mantém postura bípede e membranas nos braços. Escala crescente e ligações anatômicas coerentes. Nenhuma correção obrigatória.

## Lote 3 — anaconda, Caramund e Tramassauro

Anaconda bebê 7,5/10; Caramund bebê, criança e jovem 8/10 cada; Tramassauro 7,5/10. Sem BLOCKING. A cabeça da anaconda bebê se sobrepõe à volta do corpo, reduzindo ligeiramente a definição em 1×. Caramund mantém orelhas assimétricas, folha e rabiola, com velas mais presentes no jovem. Tramassauro mantém crista, nadadeira, mãos e cauda, com frente SE e costas oblíquas à esquerda, mais próximas de perfil. A câmera dele é menos elevada que a do conjunto. Nenhuma correção obrigatória nos pixels; orientação registrada no manifesto.

## Lote 4 — Chaspiral e Mestre dos Fios

Infusim 8/10; Chaspiral 7,5/10; Chavalsa 8/10; Mestre dos Fios 8/10. Sem BLOCKING. A alça da xícara de Infusim fica mais clara nas costas; o cetro de Chaspiral perde definição junto aos cachos em 1×. Chavalsa tem frente com rotação discreta, quase frontal; Mestre dos Fios tem costas próximas de uma vista traseira reta. Nenhuma correção obrigatória nos pixels.

## Lote 5 — Dóber e Flautrevo

Dobrinco, Dobrim, Dóber, Sussurim, Flautrevo e Vesperina: 8/10 cada, sem BLOCKING. Dóber tem pernas mais longas, pescoço erguido e rabiola maior que Dobrim; a traseira se aproxima de perfil. Flautrevo ganha corpo e asas em relação a Sussurim; a flauta de Vesperina sobrepõe o peito na frente, com pegada legível. Sem juntas cortadas, asas soltas ou rabiolas interrompidas. Nenhuma correção obrigatória.

## Lote 6 — Gata Lunar

Bebê 8/10; criança 8/10; jovem 7,5/10. Sem BLOCKING. A pipa felina, meia-lua, pendente e rabiola são legíveis no bebê; postura sentada distingue a criança; o jovem tem estrutura mais esguia e membranas laterais. O verde dos olhos do jovem perde destaque em 1×. Caudas e patas visualmente conectadas. Nenhuma correção obrigatória.

## Lote 7 — lobo e Rabbito

Lãzinho, Lobo-Cordeiro, Fiafalso e Velalvo: 8/10 cada. Rabbito: 7,5/10. Sem BLOCKING. Capuz, vela, guizo e rabiola mantêm continuidade; Fiafalso e Velalvo diferenciam-se pelo focinho, rolos, juba e amplitude da vela. Lobo-Cordeiro tem frente SE, registrada no manifesto. As costas de Rabbito ficam próximas do perfil, com o dorso do manto visível. Nenhuma correção obrigatória.

## Lote 8 — Riscaz, Tramino, Trinca, Viúva e Yaguarú

Riscotim, Riscaz, Riscavela, Traminho, Rastro dos Ventos, Braseco, Trincaguarda, Viúva bebê, Yaguim, Yaguarú e Yaguarda receberam 8/10. Trinca-brasas e Viúva criança receberam 7,5/10. As três cabeças são distinguíveis nas três formas da Trinca. As cabeças laterais de Trinca-brasas ficam próximas da central em 1×. A sobreposição das pernas da Viúva criança dificulta contar todos os apoios em 1×.

A revisão apontou dois ajustes. O fio da Viúva jovem ficou separado das velas superiores. A correção conectou o fio vermelho aos suportes nas duas vistas e eliminou pontas duplicadas na frente. A comparação independente aprovou a versão corrigida com 8/10 e distinguiu quatro velas e quatro apoios em ambas as vistas. A segunda vista de Tramino mostrava a faixa dos olhos e o focinho. A correção substituiu apenas a pose traseira por uma vista NW, com o rosto oculto pela cabeça e o dorso visível.

A comparação independente aprovou a nova pose de Tramino com 8/10. A nuca, o dorso e a raiz da cauda sustentam a leitura de costas. A frente permaneceu idêntica pixel a pixel. A revisão das 51 folhas foi concluída com notas entre 7,5 e 8,5 e os dois ajustes confirmados.

## Método técnico

O `validate` anunciado pelo MCP não está exposto na sessão. `tools/validate-pngs.ps1` lê os PNGs exportados independentemente: tamanho, alpha, cores, margens, fonte editável e equivalência pixel a pixel entre a folha e as vistas. O relatório é `validacao.json`. Pivôs permanecem propostas sem teste em movimento.

## Escopo confirmado

O usuário escolheu somente formas já desenhadas. As oito famílias dracônicas sem pré-evoluções e o bebê não documentado de Rabbito não receberam designs inventados. Rastro e Mestre são ramos alternativos do chart; sua produção não cria parentesco novo entre as rotas.
