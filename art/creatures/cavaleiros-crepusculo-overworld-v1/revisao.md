# Revisão de pixel art

Brief: duas vistas de overworld diagonal por cavaleiro, 80×80 por célula, câmera elevada e mesma linguagem do Alvacordo aprovado. Preservar identidade do concept, anatomia, armas e acessórios; contorno escuro, sombras em blocos, até 24 cores opacas e alpha binário. Revisão independente pelo agente `alvacordo_pixel_critic`.

## Lote 1

Anaconda cavaleiro 8/10; Bradamara 8/10; Capibaluarte 8/10; Caramund 7,5/10; Chaspiral Imperial 8/10; Cidraco 7,5/10. Sem BLOCKING.

Limitações registradas: a espada de Caramund mistura-se parcialmente às placas inferiores; o sabre de Cidraco tem pouco destaque à cintura; câmera menos acentuada em Bradamara/Cidraco. Nenhum exige nova rodada de correção.

## Lote 2

Dobrácula 8/10; Vesperália 8/10; Noctiluna 7,5/10; Geordraco 8/10; Joanacendra 8/10; Lacustrel 8/10; Voto do Elo 8/10. Sem BLOCKING.

Limitação registrada: os olhos verdes de Noctiluna perderam destaque. Sem cortes transversais na anatomia, membros flutuantes ou acessórios sem ligação visual identificados. Nenhuma correção obrigatória.

## Lote 3

Rabbitknight 8/10; Conde da Última Hora 7,5/10; Riscárion 8/10. Sem BLOCKING. Relógio do Conde perde definição em tamanho nativo, sem comprometer a identidade. Frente e costas com escala compatível; nenhuma correção obrigatória.

## Lote 4

Gambalhote adulto 7,5/10; Rolandor 8/10. Sem BLOCKING. O controlador flutuante e o cavaleiro do Gambalhote agora estão separados, com fios legíveis; o problema anterior de identidade foi resolvido. Seu corpo fica perceptivelmente menor que os demais adultos para acomodar o controlador no canvas, reduzindo os detalhes do rosto. O conjunto continua reconhecível. Rolandor preserva cabeça dracônica, corpo serpentino, lâmina e estruturas dorsais. Nenhuma correção obrigatória.

## Lote 5

Tomoeryu 8/10; Tramadraco 8/10. Sem BLOCKING. Mãos envolvem a haste de Tomoeryu, lâmina e rabiola ligadas; Tramadraco mantém cabeça dracônica, ombreiras e espada legíveis. Frente e costas com escala compatível; nenhuma correção obrigatória.

## Lote 6 e fechamento

Tricórdio 8/10; Valdrisa 8/10; Seraf-Seda 7,5/10; Yaguarion 8/10. Sem BLOCKING. Seraf-Seda mantém corretamente dois braços e quatro asas; o fio entre as mãos tem pouca legibilidade no tamanho nativo. Yaguarion preserva rosto felino, manchas, faixas e cauda nas duas vistas.

Auditoria dos 24 novos concluída: nenhum BLOCKING restante. Alvacordo reutiliza a folha anteriormente aprovada. Nenhuma nova rodada exigida. Verificação técnica final: 25/25 folhas, 50/50 direções, 25/25 fontes editáveis, sem falhas de tamanho, alpha, orçamento de cores, margens ou equivalência entre folha e direções.

## Correção de identidade antes da exportação

Gambalhote adulto: a primeira geração fundiu a pipa controladora ao capacete do cavaleiro. A nova base separa a pipa flutuante e o capacete inferior, conectados por fios. A primeira base permanece como histórico (`geracao-v1-fundida.png`).

A pré-auditoria levantou uma possível falta de braços em Seraf-Seda. A inspeção do concept em tamanho integral confirmou um par de braços e quatro asas. Foi preservada essa anatomia, sem acrescentar membros ao desenho.

## Alcance da avaliação

As notas avaliam poses estáticas em tamanho nativo e ampliado, comparadas aos concepts. Não comprovam animação, movimento, encaixe no cenário ou aprovação do usuário para substituir os sprites atuais. O Alvacordo reutiliza integralmente sua folha já aprovada.

O comando `validate` anunciado pelo MCP Aseprite não está exposto nesta sessão. A verificação técnica usa leitura independente dos PNGs exportados: tamanho, alpha, cores, limites da silhueta, existência de fonte editável e equivalência pixel a pixel entre a folha e as duas direções. Resultados em `validacao.json`.
