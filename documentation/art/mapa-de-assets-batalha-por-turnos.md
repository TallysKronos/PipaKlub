# Mapa de assets da batalha por turnos

Inventário de produção para o duelo Godot. A primeira entrega é uma batalha em que o jogador identifica quem age, qual técnica escolheu, o que ela pode atingir e o que mudou no campo. As duas arenas de referência são a Clareira e a Gruta gelada. As quantidades propostas abaixo são unidades de trabalho de arte e som.

## O que já existe

| Evidência no projeto | Cobertura encontrada | Decisão |
|---|---|---|
| `godot/assets/campaign/turn-species.json` e `turn-battlers/` | 427 espécies com células de 192 × 192. As seis espécies do duelo padrão e as quatro formas de Dóber têm oito quadros por pose e vista. As demais usam quatro | Revisar por família. Presença do arquivo atesta cobertura técnica; aprovação depende de comparar o sprite com o concept e com a arena. |
| `godot/assets/ui/turn-duel/faces.png` e `faces.json` | 427 entradas de retrato, células de 128 × 128 | Conferir retratos depois de cada redesign, inclusive o recorte pequeno da reserva. |
| `turn_duel_signature.gd` | 6 motivos configurados por espécie. As outras 421 usam o motivo de elo compartilhado | Priorizar assinaturas vistas na abertura, guardiões e parceiros do jogador. Uma técnica exclusiva já pode ter nome e regras próprios mesmo enquanto usa arte compartilhada. |
| `godot/assets/ui/turn-duel/` e `fx/` | Duas arenas selecionáveis, flor PNG, estalactite SVG, três peles de botão, molduras, ícones e dois atlas de FX elementais | Aproveitar os assets ativos. Revisar objeto, impacto, personagem e HUD juntos. |
| `godot/assets/audio/sfx-v1/battle/`, `music/` e `guardioes-nordicos-v1/` | Banco existente com golpes, assinatura, início de rodada, vitória e sons de guardiões | Audicionar e verificar ligação com os eventos do duelo. Arquivo em disco e som ouvido no jogo são verificações separadas. |

[Inventário pesquisável das 427 espécies](inventario-batalha-por-especie.csv) · [Guia ilustrado de redesign](guia-redesign-soulmonsters.html)

## Primeira entrega jogável

| Lote / responsável | Assets necessários | Quando aprovar |
|---|---|---|
| P0 · UI / comandos | Refinar as três peles azuis existentes. Desenhar quatro pictogramas coerentes para Atacar, Defender, Equipe e Itens. Dar tratamento a repouso, foco de teclado/mouse, pressionado e indisponível. Concentrar retícula e linhas de mangá nas extremidades. | Os quatro verbos aparecem no primeiro turno. Um botão em foco tem mudança de contorno e luminosidade. Texto e custo têm espaço com nomes longos. |
| P0 · UI / informação | Duas placas espelhadas de combatente, moldura de reserva, PV com perda/cura, placa de rodada e indicador de PA cheio, gasto e previsto. Quatro cartões de técnica reutilizáveis e nove glifos elementais. | Jogador identifica o lado, o turno, o alvo e o custo antes do clique. Abrir técnicas preserva a cabeça e o gesto do aliado em primeiro plano. |
| P0 · UI / alvo | Um marcador de alvo de criatura e um de objeto, com silhuetas distintas. Foco sincronizado entre cartão e cena. Quatro sinais de consequência para queimar, liberar esporos, derreter e derrubar. | Ao alternar entre Nozinho e o gelo, o marcador muda de posição na arena. A previsão explica quem receberá o efeito e desaparece ao cancelar. |
| P0 · cenário / clareira | Fundo existente, área de apoio próxima e distante, sombra de contato e peça separada para a flor. Flor fechada, botão distendido, abertura, cálice vazio, flor chamuscada. Um emissor de pólen e outro de cinza. | O fogo deixa um cálice queimado. O golpe de pedra ou planta abre a flor e a nuvem parte do miolo em direção ao rival. O vestígio gasto nunca recebe foco. |
| P0 · cenário / gruta | Fundo existente; revisar teto, encaixe e contraste do gelo sobre o mon. Gelo inteiro, rachado, em queda, ponta derretendo e encaixe vazio. Gotas, lascas e impacto no chão. | Fogo gera água junto ao teto; Terremoto abre a rachadura e o impacto acontece depois da queda. A estalactite deve ser visível mesmo atrás de um adversário alto. |
| P0 · criatura / dupla piloto | Rabbito e Nozinho, frente, costas e retrato. Para Rabbito, desenhar compressão das patas, impulso e atraso da rabiola. Para Nozinho, preparar laços sob tensão, soltura e acomodação. | Assistir ao mesmo ataque com ambos, desligando os FX. Deve ser possível distinguir quem atacou pelo gesto. Conferir apoio, pivô e espaço negativo nas duas vistas. |
| P0 · FX / leitura de regras | Preparação, emissão, contato e dissipação. Criar famílias visuais de projétil, golpe corporal, área, cura, escudo e condição. Um aviso breve de passiva sobre o beneficiado, com nome e gatilho. | Cura sobe junto ao beneficiado; dano reage no atingido. Uma passiva de entrada aparece quando o parceiro entra, uma de impacto quando é atingido. Nenhuma exige comando do jogador. |
| P0 · som | Audicionar navegação, confirmação, cancelamento, ação indisponível, gasto de PA, golpe e defesa. Preparar abertura seca da flor, sopro de esporos, crepitação, gotejo, fissura, queda e impacto. | Ouvir em separado a preparação, o contato e a consequência. Um único ataque contra a flor gera um único som de confirmação de ação. O resultado também é legível com áudio desligado. |

O GIF da gruta expõe uma prioridade concreta: o fundo contém gelo decorativo e o objeto selecionável fica junto à cabeça de Nozinho. A posição da âncora no teto, o marcador de foco e o contorno de contraste precisam ser aprovados em conjunto. Um botão de alvo claro ainda deixa dúvida se a peça correspondente some na silhueta do inimigo.

**Primeira revisão integrada.** A escolha de alvo agora desloca a mira na arena. O rival recebe colchetes ciano e uma seta; a peça interativa recebe colchetes dourados e um losango. A flor tem cálice aberto e cálice queimado. O gelo tem uma fase rachada, queda com lascas, derretimento com gotas e encaixe residual. A decisão de arte foi testada na Clareira e na Gruta com Nozinho como adversário. Em seguida, o teste com Torvargo, Brancofaro, Pteralis e Vertim revelou sobreposições na posição anterior. A flor foi deslocada na clareira e o rival reposicionado na gruta. As quatro combinações foram gravadas em jogo com os novos sons de esporos, combustão, gotejo, fissura e impacto; os cinco eventos usam o canal SFX.

## Expansão após validar as duas arenas

| Lote | Entregas de produção | Regra de reutilização |
|---|---|---|
| P1 · condições e combate | Ícones para veneno, queimadura, regeneração, escudo, marca, fraqueza, encharcado, contra-ataque, impulso e interferência. Indicador de duração quando houver; sinais para resistência, fraqueza elemental e queda. | Um símbolo por regra. Esporos são a causa visual; veneno é o estado que persiste. |
| P1 · itens e equipe | Seis ícones do inventário de duelo, estados de quantidade e seleção, alvo válido/inválido; entrada da reserva, retirada, desmaio e retorno. | Aproveitar o ícone de mochila e os retratos existentes. Usar a mesma arte de item na preparação, no alvo e na confirmação. |
| P1 · fluxo completo | Preparação da equipe e da arena, entrada dos parceiros, transição de turno, vitória, derrota e revanche. Trilhas de combate com loop e encerramento; testar música normal e de guardião. | Molduras e tipografia vêm do mesmo kit. Reservar splash de mangá para assinatura e desfecho. |
| P1 · técnicas | Biblioteca dos nove elementos com emissão, trajetória e impacto. Variações para golpe físico, projétil, área, cura, preparo e reação, conforme as técnicas reais de cada elemento. Onomatopeias por material, como estalo de papel, choque de pedra e rompimento de linha. | Para cada técnica registrar ID, família de movimento, elemento, ponto de emissão, alvo, FX de contato e som. Gerar combinações usadas pelo catálogo. Ataques parecidos podem compartilhar impacto. |
| P1 · próxima família | Dobrinco, Dobrim, Dóber e Dobrácula. Confirmar a revisão da forma adulta e alinhar os quatro retratos. Animar abas, sanfona, velas e capa com tempos próprios. | Compartilhar o comportamento da linha e a cor das amarras. Cada forma recebe pose e movimento próprios. |
| P2 · elenco completo | Para cada ID do CSV, revisar concept, duas vistas, retrato, técnica de assinatura, gesto de impacto e cry. Guardiões recebem preparação e ataque característicos. | Trabalhar por família e ordem de encontro na campanha. Aprovar um exemplar no campo antes de multiplicar um tratamento por dezenas de espécies. |
| P2 · arenas regionais | Propostas de direção: Planícies e Vila Campina com chão de terra e praça urbana; Gruta do Moinho com pedra e engrenagens; Vulcão com basalto; Serra com gelo; Abismo com plano submerso; Mormaço com margem e água. | Para cada nova arena produzir fundo, dois apoios de combate, máscaras de oclusão se necessárias, luz e ambiência. Objetos novos dependem de uma reação de jogo definida. |

## Contrato de entrega e revisão

- **Sprites de batalha.** Fonte editável Aseprite, transparência limpa, duas vistas e folha Godot no formato atual. Ordem das linhas: repouso, ataque, impacto de frente, depois os mesmos três estados de costas. Quatro ou oito quadros por linha, conforme a largura da folha. A duração do ciclo é a mesma nos dois formatos. Conferir todos os quadros com filtro nearest, no campo e sob a HUD.
- **Objetos de cenário.** Exportar separados do fundo com pivô marcado, silhueta de seleção, ponto de origem de FX e vestígio final. Para uma peça suspensa, marcar encaixe no teto e ponto de impacto separadamente.
- **HUD.** Texto, PV, PA, nomes e quantidades ficam dinâmicos. Testar mouse, teclado e controle nas telas de preparação, comandos, técnicas, alvos, itens e equipe. Testar nome longo, último PA, parceiro derrotado e item indisponível.
- **Som e FX.** Associar o arquivo ao evento e conferir em velocidade normal. Testar uma reação que derrota o alvo e outra que encerra o turno: nenhum efeito deve reaparecer sobre o parceiro que entra depois.
- **Aceite do lote.** Entregar a fonte editável, o export integrado, uma captura com a HUD aberta e um trecho em movimento. Arte, integração e revisão em jogo são três estados distintos na produção.

