# Cavaleiros — overworld diagonal v1

Escopo: todos os 24 registros do grupo temático `cavaleiros` em `documentation/creatures/familias/grupos.json`, mais Alvacordo, conforme confirmação do usuário. O título coletivo desta pasta não redefine facções da história.

## Contrato visual e técnico

- Duas poses estáticas por personagem: frente SW e costas NW. Cada célula mede 80×80; folha horizontal 160×80.
- Câmera elevada, vista do topo da cabeça e ombros, tronco e pernas encurtados pela projeção. Rosto adulto preservado.
- Até 24 cores opacas por personagem, alpha binário, contorno externo escuro definido, sombras em blocos, sem suavização na ampliação.
- Pivô inicial proposto (40,66), definido pelo contato com o solo. Armas, capas e caudas não determinam o chão. O Alvacordo preserva seu pivô anterior (40,65).
- Luz superior esquerda. Os desenhos locais aprovados definem armaduras, anatomia, paleta e acessórios; Alvacordo define a linguagem de overworld.

## Arquivos

`elenco.json` registra a identidade de origem. Cada pasta contém a geração, o prompt, as duas direções transparentes, a folha, atlas e fonte `.aseprite`. Alvacordo reutiliza integralmente o par aprovado em `alvacordo-family-v1/alvacordo/overworld-diagonal-v1`.

`index.html` permite avaliar todas as folhas em escala nativa e ampliada, sobre três fundos. `preview-todos.png` reúne as 25 folhas em ampliação inteira 2×. `validacao.json` registra medidas e verificações reais dos PNGs. `revisao.md` registra a revisão visual independente e as limitações encontradas.

Entrega concluída: 25 folhas, 50 direções e 25 fontes editáveis. Verificação técnica: 25/25 aprovadas. Revisão independente dos 24 novos: 7,5–8/10, sem bloqueadores restantes. Gambalhote teve a separação do controlador corrigida; seu corpo é menor para acomodar a pipa flutuante na célula. Alvacordo reutiliza o par aprovado.

## Produção e limites

As novas bases são adaptações geradas com image_gen usando os concepts existentes como identidade. A normalização de grade, enquadramento, paleta, alpha e bordas é feita no Aseprite headless. Isso não representa desenho integral manual nem recuperação comprovada de uma grelha nativa da geração.

As fontes têm dois frames de orientação, não animação. Não foram substituídos sprites no jogo nem alterado código de runtime. Movimento, animação e oclusão no cenário exigem sua própria etapa de validação. Os pivôs são propostas para essa etapa.
