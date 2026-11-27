# Animações faltantes — entrega integrada

14 formas receberam idle e walk nas vistas sudoeste e noroeste; os arquivos usados pelo jogo são cópias exatas dos atlas revisados. A galeria `index.html` reúne prévias e links para GIFs capturados no jogo. O inventário está em `entrega-audit.json`.

O Retalho Original também passou a seguir Kael no exterior, usando seus sprites existentes em oito direções.

Validação: 4.675 verificações de animação e 5.034 verificações gráficas do percurso, sem falhas. Evidências em `tmp/unificacao-final/`, nos grupos indicados pelo inventário, e `retalho-overworld-r3`. Esta validação cobre animações, acompanhamento e oclusão; não substitui uma regressão completa da campanha.

Fontes editáveis: `art/creatures/<id>-prancha-v1/`, com Aseprite e tags explícitas. Células de 112×112, apoio em (56,100), quatro frames de idle e seis de walk por vista.

Decisões visuais: Azulígero mantém 56–57 px de altura para preservar sua silhueta larga de 106 px. Tecelão, Marévia e Porto Vivo têm passadas curtas. O contorno adicional do runtime foi desativado nas folhas revisadas para evitar bordas duplas.

As 14 formas foram integradas localmente em `codex/unificacao-final`; a aprovação visual do usuário permanece separada da revisão técnica.
