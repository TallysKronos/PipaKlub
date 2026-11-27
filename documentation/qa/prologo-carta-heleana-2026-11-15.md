# Prólogo: voz mental, amanhecer e carta de Heleana

Implementação local na pasta principal pipa-club. Não foi publicado no Git nesta tarefa.

## Fluxo

- Checkpoint 11: nome escolhido, ligação animada, reação de Kael, primeira voz mental do parceiro e explicação de Heleana. A mãe permanece no quarto durante a conversa.
- Fechamento em fade de tela inteira. Checkpoint 12: amanhecer no quarto, janelas e varanda diurnas, Kael e parceiro sem a mãe. A escada devolve o controle à cena da sala.
- Checkpoint 13: Heleana orienta a visita ao professor. Ao concluir o diálogo, a carta é entregue uma única vez no mesmo commit do checkpoint 14.
- Checkpoint 14: saída caminhável para a Vila. O professor recebe a carta na conversa, antes do treino normal.

## Consequências

O item carta-heleana-assis fica em Missão / Documentos. Apenas selecionar o item não revela o conteúdo. Ler carta dentro da casa (incluindo o quarto e o prólogo) é interrompido pela mãe e não grava conhecimento.

A leitura fora da casa grava heleanaLetterRead antes de mostrar a carta. Entregar a carta não grava esse conhecimento; remove o item e grava heleanaLetterDelivered. O conhecimento permanece após a entrega e após recarregar o save.

retalho_trust.can_recruit e claim conferem heleanaLetterRead: quem leu não pode criar outro laço com Retalho, mesmo chamando o serviço sem passar pela interface. A decisão mostra retorno à mãe ou adiamento. Sem leitura, acolher / recusar / adiar continuam disponíveis. A conversa posterior com Heleana reconhece quando Kael já sabe a identidade de Retalho.

Não há aviso antecipado dessa consequência na mochila, na missão ou na carta. O conteúdo permanece uma descoberta opcional.

## Verificação

- campaign_checks.gd: 207 verificações aprovadas.
- heleana_letter_checks.gd: 58 aprovadas (tentativas em casa, entrega, leitura, recarga, recrutamento e recusa).
- opening_night_review.gd: 47 aprovadas na cena real, com capturas da primeira voz mental, amanhecer e entrega.
- heleana_letter_ui_review.gd: 14 aprovadas na mochila real e nos botões reais da escolha de Retalho.
- journey_playthrough.gd: 62 verificações aprovadas no modo --prologue-only, que percorre a criação, nomeação, noite, manhã, saída, entrega ao professor e entrada no treino. Executar headless com --max-fps 60: o roteiro mede esperas em frames.

Capturas: art/casa-kael-v2/interior/prologo/12-primeira-voz-mental.png, 13-amanhecer-no-quarto.png e 15-ler-carta.png.

O roteiro ampliado da jornada conseguiu entrar no treino, perder, tentar novamente e vencer. A etapa posterior da oficina falhou em "rods placed through view gestures": run_workshop ainda simula o fluxo antigo de cinco etapas (incluindo corte e equilíbrio), enquanto workshop_view usa o fluxo holográfico atual (varetas, papel, nós/alma). Essa incompatibilidade do roteiro fica registrada separadamente; esta alteração não modifica a oficina.

## Revisão após o GIF — 15/11/2026

- Janela e porta da varanda usam a arte noturna desde o checkpoint 2. O quarto continua iluminado até o comando de Larixa; apagar as luzes não mistura novamente a paisagem diurna.
- A última fala de Heleana observa a correria e pede descanso. Ela não responde à conversa mental de Kael com Brisa.
- Ao amanhecer, o parceiro começa junto de Kael num trecho caminhável, com o trajeto inicial livre da colisão da cama. A revisão exercita deslocamento real e acompanha posição, distância e segurança do seguidor.
- A carta é persistida no momento da fala de entrega, antes do banner. receive_letter é idempotente; concluir a conversa não duplica o item. O banner reutiliza hud_key_item_banner com bloqueio de comandos e o ícone exclusivo carta-heleana-assis.svg (128×128, fundo transparente, mesma linguagem vetorial dos itens da HUD).
- opening_polish_review.gd: 19 verificações aprovadas. Nova regressão: 47 no prólogo noturno, 58 na carta/Retalho e 207 na campanha; total de 331, sem falhas.

Evidências: 16-janelas-noturnas-inicio.png, 17-brisa-seguindo-amanhecer.png e 18-carta-banner-recebido.png em art/casa-kael-v2/interior/prologo/. O GIF prologo-completo.gif registra a versão anterior a esta revisão.

## Aplicação do módulo de registro almático — 15/11/2026

A carta física foi substituída pelo item modulo-registro-almatico. Heleana já avisou Assis por mensagem, mas entrega os registros físicos que guardava com a rabiola para a análise presencial do parceiro. O professor confirma que recebeu a mensagem e recebe o módulo antes do treino.

O PNG aprovado está em art/items/modulo-registro-almatico-v1/modulo-registro-almatico.png e foi copiado para godot/assets/ui/key-items/modulo-registro-almatico.png. São 1254×1254 pixels RGBA, com transparência; a HUD usa filtragem linear para reduzir esta ilustração sem alterar o filtro dos sprites de pixel art.

A mochila oferece Examinar registros. A mãe impede a consulta dentro de casa. Fora dela, os registros pessoais identificam Retalho, com a mesma consequência permanente para o recrutamento. Nenhum diálogo ainda trata o item como uma carta.

Os nomes internos heleanaLetterReceived/Read/Delivered e os recibos de operações foram preservados por compatibilidade. State.migrate_progression troca a antiga carta por um único módulo em saves existentes, preserva conhecimento e entrega e não recria itens já entregues. A migração é idempotente e não altera o snapshot de entrada.

Verificações: 67 testes de estado, conhecimento, entrega e migração; 207 da campanha; 19 da apresentação; 14 da mochila/escolhas de Retalho; e 64 do percurso do prólogo até a batalha com Assis. As execuções concluíram sem falhas. Captura do banner atualizado: art/casa-kael-v2/interior/prologo/19-modulo-banner-recebido.png.
