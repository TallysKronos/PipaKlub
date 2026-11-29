# Kronasta | revisão urbana

**Decisão recomendada.** Começar pela Praça do Mercado, em Vila Campina. Ela reúne num único enquadramento a porta pequena, a conversa encoberta, a rua sem passeio e a travessia fragmentada. Uma mudança global de escala ampliaria também as pás que já cobrem o jogador.

## O que o jogador vê

- **Vila Campina.** Ao aparecer “Lalau · E conversar”, as pás de um moinho atravessam o encontro. Restam **17 dos 65 pixels de altura** da silhueta de Kael. O mercado tem cor e vitrine reconhecíveis, mas sua soleira desemboca na grama. A trilha e vários tabuleiros disputam a mesma entrada. [Conversa](capturas/campina-c.png) · [Fachada anotada](campina-c-leitura.png)
- **Porto Novo.** A conversa com Jurandir está disponível quando **zero pixels de Kael** aparecem. O barco e a água estão no canto inferior esquerdo, enquanto dois sobrados iguais dominam o centro. Ao andar até a frente de um sobrado, o degrau do terreno parece continuar através da entrada. A primeira leitura é de bairro residencial. Levar o encontro ao patamar do cais, enquadrando o barco entre a alfândega e a água. [Conversa](capturas/costa-c.png) · [Fachada anotada](costa-c-leitura.png)
- **Praça da Matriz.** A torre já domina a silhueta. Sua porta parece curta e a margem azul surge junto à base. Pequenas ilhas de pavimento recebem cada prédio, enquanto as faixas de tijolo atravessam o espaço de Oriel. Fixar a torre num patamar seco com passeio contínuo e organizar o fluxo pelos lados da praça. [Conversa](capturas/matriz-b.png) · [Fachada anotada](matriz-b-leitura.png)

Na referência enviada, a transição entre asfalto, guia, passeio e quintal permite prever onde o personagem vai andar. A cerca termina na esquina e a travessia aponta para o outro passeio. Para Soulmonsters, esse é o detalhe mais valioso: o chão explica como chegar à porta mesmo quando Kael e o parceiro cobrem parte dela.

## Régua medida

Capturas Godot a 1280 × 720, zoom de exploração 1,65×. Comparei dois quadros da mesma câmera, ocultando só Kael no segundo. À frente das três fachadas, a diferença mede **28 × 65 px**. As medidas de vãos abaixo são estimativas visuais da abertura aparente, com incerteza de aproximadamente 3–5 px por causa da planta, do toldo e da inclinação. Todas as medidas desta tabela são pixels de tela.

| Fachada observada | Vão aparente L × A | Leitura vertical | Implantação atual |
|---|---:|---|---|
| Mercado de Campina | ~24 × 44 | A cabeça de Kael ultrapassaria a verga por ~21 px. O toldo e a planta comem parte do vão. | Base aparente ~185 px de largura. Apoio em (20,59; 14,61), a 6,2 células do apoio do moinho mais próximo. |
| Torre da Matriz | ~31 × 44 | Faixas de pavimento superiores espaçadas em cerca de 42–49 px, abaixo da altura de Kael. O recorte superior da torre fora de quadro é aceitável para um marco. | Base aparente ~200 px. Apoio em (21,73; 12,76), a 6,6 células do café. |
| Sobrado do Porto | ~22 × 42 | Intervalo de andar na fachada de aproximadamente 80–90 px. A casa comporta dois pisos visualmente; o vão inferior e o acesso concentram o erro. | Base aparente ~205 px. Apoio em (26,24; 13,73), a 5,7 células do armazém. |

A grade mede **48 × 24 px de mundo**, cerca de **79 × 40 px de tela** por losango. Pela largura projetada das bases, cada prédio acima cobre o equivalente a cerca de **4,7–5,2 células somando os dois lados** de uma pegada retangular alinhada. O PNG sozinho não determina a profundidade de cada lado. O jogo trata todos esses prédios como círculos de raio **1,1 célula**. Os números de distância acima são entre apoios. Para medir o corredor livre entre paredes e dar acesso fiel à soleira, é preciso cadastrar a pegada e a porta de cada edifício.

O gerador pinta a faixa central dos caminhos com cerca de **1,94 célula** e alarga as bordas até **3,4**. As estradas se juntam na praça, e o edifício busca um ponto livre à sua volta. Falta uma ligação entre orientação da porta, divisa do lote e direção do acesso. A calçada demarcada junto às três portas tem **zero células explicitamente reservadas**. Fontes: `construir_pais.py` (rotas e colocação), `bacia_ponte_2d.gd` (projeção, profundidade e movimento).

## Régua proposta para a blocagem

A altura de Kael equivale a ~39 px de mundo. Usar o enquadramento anterior em todos os testes. Medidas projetadas de largura de vias **perpendiculares** a uma rua alinhada à grade usam ~35 px de tela por célula.

| Peça | Faixa proposta | Teste de aprovação |
|---|---|---|
| Porta de uso humano | Vão de 46–53 px de mundo de altura e 22–29 px de largura aparente, cerca de 76–87 × 36–48 px de tela (A × L). | Kael na soleira, com a cabeça abaixo da verga e ombros dentro do vão no enquadramento da entrada. |
| Casa | Pegada 2,5–3,5 × 2–3 células. Pavimento de 55–65 px de mundo (91–107 px na tela). | Porta, peitoril e beiral legíveis, lateral caminhável coincide com o limite da base. |
| Comércio | 3–4 × 2,5–3,5 células; soleira e toldo próprios. | Ao sair da ponte, jogador aponta a entrada pela vitrine e pelo retorno do passeio. |
| Edifício público | 4–6 × 3–5 células; andar térreo de 60–75 px de mundo. | Entrada visível em aproximação, fundação seca e pátio livre para o encontro. |
| Passeio | 1,5–2 células úteis, ~53–71 px de tela na transversal. | Caminhar com parceiro entre a esquina e a porta sem cair na rua ou sumir sob o beiral. |
| Rua local | 3–4 células, ~106–142 px na transversal. | As duas guias continuam até a esquina; rebaixos opostos se alinham com uma travessia. |
| Praça | Clareira útil de 4 × 3 a 6 × 5 células. | NPC, Kael e parceiro inteiros durante a fala e linha de visão até o destino seguinte. |

## Revisão dos 19 setores

**Crítica** prejudica uma interação principal. **Alta** compromete orientação, escala ou identidade do destino. **Média** permite navegar, com perda de clareza ou ritmo. Cada link abre a câmera de exploração. A vista geral correspondente tem o sufixo `-geral.png` na pasta de capturas.

| Setor | Gravidade | O que preservar e o que falha | O que validar no jogo |
|---|---|---|---|
| [Colinas do Feno](capturas/campina-a.png) | Média | Os sulcos e o moinho anunciam a lavoura. Os dois volumes térreos ficam soltos na bifurcação. | Caminhar de um terreiro de carga à entrada sem cortar a plantação. |
| [Estrada das Cooperativas](capturas/campina-b.png) | Alta | A lavoura orienta o olhar. O prédio estreito de vários pisos compete com a sede e não se vê o trajeto de carga. | Identificar o galpão e sua baia antes de chegar ao NPC. |
| [Vila Campina](capturas/campina-c.png) | Crítica | A fachada coral identifica o mercado. Os três moinhos e os trechos de tabuleiro quebram a hierarquia. | Conversar com Lalau à vista e alcançar a porta por um passeio contínuo. |
| [Passo das Araucárias](capturas/serra-a.png) | Média | Neve e pinheiros situam o passo. A massa do guardião/fauna junto ao cruzamento pesa mais que o abrigo. | Reconhecer o abrigo e a passagem entre encostas na mesma aproximação. |
| [Altos da Geada](capturas/serra-b.png) | Alta | Água e fauna destacam o degelo. O tabuleiro irregular ocupa parte excessiva da pequena bacia. | Distinguir duas cabeceiras e enxergar água contínua sob a travessia. |
| [Observatório Boreal](capturas/serra-c.png) | Média | A cúpula é um bom marco. Os abrigos laterais não desenham a chegada à estação. | Seguir a partir da neve até um patamar seco sob a porta da cúpula. |
| [Escarpas da Hematita](capturas/ferro-a.png) | Alta | O terreno mineral e o maquinário têm identidade. A textura da via se mistura ao cascalho das bancadas. | Encontrar a oficina a partir do equipamento pela faixa de carga. |
| [Bairro das Caldeiras](capturas/ferro-b.png) | Alta | A central térmica destaca o distrito. A bifurcação chega à caldeira e ao prédio genérico com peso parecido. | Ler um pátio de manutenção e uma passagem pública fora dele. |
| [Entreposto do Trilho](capturas/ferro-c.png) | Alta | Oficina e tanque enquadram o encontro. Falta um trilho ou plataforma legível fazendo a ligação entre carga e estrada. | Apontar na câmera onde a carga muda de transporte. |
| [Bacia do Primeiro Vento](capturas/bacia.png) | Média | Posto, cachoeira, tabuleiro e bandeiras dão direção. Na fronteira o terreno termina abruptamente. | Conservar a vista do posto à água e prolongar a moldura pelo menos até a troca de setor. |
| [Várzea dos Buritis](capturas/veredas-a.png) | Média | Canal, buritis e cruzamento funcionam juntos. A casa térrea está solta junto à cabeceira. | Ler a implantação da comporta e chegar a ela por margem firme. |
| [Beira-Canal](capturas/veredas-b.png) | Alta | O canal é uma direção forte. As peças de ponte se juntam em leque junto ao mercado. | Reconhecer a ponte e o acesso lateral à banca como percursos distintos. |
| [Ilhas das Palafitas](capturas/veredas-c.png) | Alta | A mata estreita a leitura das margens. As construções térreas e o terreno seco escondem a diferença entre ilha e palafita. | Ver pilar, água e uma passarela presa na mesma cota do piso habitado. |
| [Portas da Capital](capturas/matriz-a.png) | Alta | A torre anuncia a capital. Ela também rouba o primeiro plano do terminal e deixa o NPC espremido entre volumes. | Reconhecer terminal e embarque antes de procurar a torre ao fundo. |
| [Praça da Matriz](capturas/matriz-b.png) | Alta | Torre e árvores floridas criam uma hierarquia útil. As vias convergem sobre o ponto de conversa. | Contornar a praça pelo passeio e reconhecer a porta da torre a partir de Oriel. |
| [Distrito dos Ateliês](capturas/matriz-c.png) | Alta | Os sobrados dão densidade. Fachadas repetidas deixam a cartografia indistinta entre serviços. | Encontrar o ateliê pelo letreiro, vitrine e área de trabalho. |
| [Dunas do Aracati](capturas/costa-a.png) | Média | Areia, árvores baixas e barco assinalam litoral. O casario urbano disperso pesa tanto quanto a estação das dunas. | Avistar a estação sobre a duna e seguir até a praia sem confundir ressalto com trilha. |
| [Enseada dos Mastros](capturas/costa-b.png) | Alta | A enseada recorta bem a vista geral. No clube, predominam acessos terrestres e sobrados. | Enquadrar no mesmo percurso clube, rampa de barcos e água abrigada. |
| [Porto Novo](capturas/costa-c.png) | Crítica | Barco, árvores inclinadas e armazém são bons recursos. O sobrado cobre o encontro e a ligação com o cais desaparece. | Kael, parceiro e Jurandir visíveis, com destino portuário identificável ao fundo. |

## Percurso e profundidade

Percorri por roteiro automatizado no Godot as 54 rotas do centro até a fronteira, nos dois sentidos das 27 ligações. Todas carregaram o destino esperado, com o parceiro em célula válida. Fiz comparação visual dos dois lados de três travessias: [Campina → Serra](capturas/campina-c-saida.png) / [chegada](capturas/campina-c-chegada.png), [Porto → Ateliês](capturas/costa-c-saida.png) / [chegada](capturas/costa-c-chegada.png) e [Matriz → Ferro](capturas/matriz-b-saida.png) / [chegada](capturas/matriz-b-chegada.png). A bandeira localiza a saída. Em cada uma, a estrada termina na borda do diorama com o horizonte à vista e o material muda de uma vez. Proponho uma faixa de aproximação nos dois setores, compartilhando cerca, piso de transição e silhueta distante.

Nas sondas à frente dos três edifícios, a silhueta inteira mede 65 px. Logo atrás dos três, o edifício a cobre por inteiro. Isso é plausível em um beco posterior, mas compromete uma conversa agendada nesse lugar. Na [copa](capturas/bacia-fundo.png) a altura visível passou de 65 para 58 px na amostra. Na [caldeira](capturas/bacia-barranco.png) o movimento da célula (30,12) à (30,13) foi bloqueado pelo desnível de 20 px de mundo. São amostras localizadas; o teste de rotas não audita cada fachada, cada margem ou todas as juntas do país.

## Quadra piloto e ordem de produção

[Planta em células](planta.png) · [Implantação sobre a captura do mercado](implantacao.png)

1. **Reservar o encontro.** Retirar o moinho do primeiro plano da Praça do Mercado. Manter um moinho no limite da área cultivada e posicionar Lalau no largo de feira, com espaço para a aproximação pelos dois lados.
2. **Assentar a quadra.** Preservar a posição aproximada do mercado em (20,6; 14,6). Desenhar uma rua de três células, dois passeios de 1,5 célula e o retorno lateral à porta. Uma casa com jardim faz a segunda frente urbana. Reunir as travessias próximas numa ponte curta, com o canal contínuo sob o tabuleiro. Confirmar cota do apoio na borda leste antes de fixar o vão.
3. **Trabalhar as fachadas pela escala humana.** Reaproveitar as vitrines, a cor coral, o motivo da pipa, o telhado da casa, a vegetação cultivada e as bandeiras. Redesenhar o módulo de porta, térreo e soleira; criar guia com canto, rebaixo de esquina, encontro de passeio com cabeceira, fundação lateral e sombra de contato para cada pegada. Reservar a melhor vitrine para o lado público.
4. **Provar no controle.** Entrar pela ponte, cruzar a rua, falar com Lalau, chegar à porta e voltar com o parceiro. Conferir as duas aproximações, o pé do muro, o canto de passeio e a cabeceira. Aprovar quando o jogador reconhece a rota com HUD oculto, a porta comporta Kael e ambos os sprites ficam visíveis durante a conversa.

A planta e a sobreposição são estudos para aprovação. A entrada é um destino de percurso proposto; a revisão não testa interação com interiores. A próxima decisão é autorizar a blocagem **desta quadra** e confrontar as faixas propostas com o controle real antes de expandir.
