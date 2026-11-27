# Blockout do Mormaço — conferência

15/11/2026. Protótipo isolado para aprovação. Não está registrado no índice de mapas, não substitui os mapas ativos e não grava campanha.

## Arquivos e reprodução

- `tools/mapa-studio/desenhar-pantano-mormaco-v2.mjs`: gerador determinístico, preservando eventos e âncoras da fonte atual.
- Nesta pasta, `a/b/c.tmj` e `a/b/c.json`: plantas Tiled com tileset embutido e compilação usando o importador existente. O caminho do atlas do tileset é relativo à pasta de entrega.
- `capturar.gd`: usa o modelo de alturas/movimento real do Godot, renderiza os volumes e registra conferência contra o oráculo do compilador.
- `compor.gd`: prancha geral, anotações do concept e amostras de cores.
- `auditoria.json`, `conferencia-godot.json`: resultados reproduzíveis.

Executar da raiz:

```powershell
node tools/mapa-studio/desenhar-pantano-mormaco-v2.mjs
& .local/godot/Godot_v4.7.2-stable_win64_console.exe --path godot --rendering-method gl_compatibility --script ../art/overworld/pantano-mormaco-v2/blockout/capturar.gd
& .local/godot/Godot_v4.7.2-stable_win64_console.exe --path godot --rendering-method gl_compatibility --script ../art/overworld/pantano-mormaco-v2/blockout/compor.gd
```

## Resultado automático

| Área | Erros / avisos Mapa Studio | Células alcançáveis | Âncoras exatas acessíveis | Células elevadas | Divergências no Godot |
| --- | --- | ---: | ---: | ---: | ---: |
| A | 0 / 0 | 1035 | 10 | 44,6% | 0 / 7680 passos comparados |
| B | 0 / 0 | 1058 | 7 | 43,7% | 0 / 7680 passos comparados |
| C | 0 / 0 | 1008 | 9 | 44,3% | 0 / 7680 passos comparados |

O percentual elevado inclui a moldura de mata em nível 1; não significa que 40% do terreno seja explorável no alto. Foram comparadas todas as adjacências de cada célula nos quatro sentidos, incluindo passos bloqueados, com o modelo independente `map_model.gd`. Isso cobre transições de altura e bloqueios discretos, não o comportamento completo do seguidor.

Itens e saídas continuam nas coordenadas atuais. Pista em A, descanso e interação de C são alcançáveis exatamente, além da regra normal de alcance por vizinhança. A geometria B foi corrigida durante a conferência: rampa oeste passou para v14..15 e recebe acesso pela margem norte; o item oculto não foi movido. Não há evento ou peça sólida nas rampas.

## Evidência visual

30 capturas individuais: por área, geral, diagnóstico, chegada, travessia, terraço, saída e quatro juntas ampliadas. Mais `prancha-blockout.png` e `blockout-sobre-concept.png`.

Inspecionados nesta entrega: gerais A/C e prancha conjunta; aproximações da chegada; travessia B; terraço B; rampas oeste A e leste A/B; margem próxima C. O renderer apresenta a água de C rebaixada, terraços sustentados e cabeceiras apoiadas. Os volumes cinza ainda usam bordas de células; a etapa de arte deve compartilhar contorno natural com a geometria, sem pintar curvas que sugiram passagem inexistente.

## O que ainda não foi verificado

- Não houve caminhada manual, cliques na campanha, Remar em movimento, persistência ou perseguição real do seguidor. Os atores mostrados são referências estáticas na captura.
- A árvore de cena usada para a conferência é um render de blocagem separado, e não o construtor final da região. A ordenação final entre copas, corrimãos e atores precisa ser validada na integração.
- Escadas ainda são superfícies inclinadas de apoio; degraus e suportes detalhados não estão produzidos. O Mormaço é um envelope de volume provisório.
- Não há arte final, textura, vegetação de produção ou validação de desempenho do kit futuro.
- A comparação de marcos sobre o concept é anotada, sem calibração exata da câmera da ilustração.
- O Godot registrou impossibilidade de criar cache de shader no perfil restrito. Renderizou e salvou as capturas; este script de fonte usa leitura de PNG local e não é uma cena de exportação do jogo.

## Parada de aprovação

A próxima produção é o trecho-piloto de acabamento, depois da aprovação do blockout. A sequência e o portão estão em `../PLANO-DE-PRODUCAO.md` e no pipeline obrigatório. Não foram pintados assets enquanto os volumes estão em revisão.

Branch local criada: `codex/pantano-mormaco-v2`, a partir da pasta consolidada. O commit não foi criado porque o Git deste ambiente não possui identidade de autor configurada (`user.name` / `user.email`). Não foi inventada identidade nem alterada a configuração global. Sem push ou merge.
