# Oficina holográfica — integração local

## Revisão: nascimento e evolução em tela cheia

As duas cinematics agora usam todo o canvas, com cenário opaco, sem título de menu, identificação de Kael, dicas, legenda ou botão sobre a animação. O indicador de salvamento fica oculto durante a apresentação e retorna na saída. No nascimento, diálogo, bônus e continuar aparecem somente depois do término; na evolução, o resultado permanece em sua tela própria. Escape/voltar pode pular a animação sem repetir a operação já salva.

O fundo nativo se expande ao redor do centro, mantendo escala inteira e filtro nearest dos sprites. A abertura do ovo acompanha o deslocamento desse centro, para não deslocar a máscara que contém a criatura. Capturas `nascimento-tela-cheia-*.png` e `evolucao-tela-cheia-*.png`: 960×540, 1280×720, 1600×900 e 1920×1080.

Após esta revisão: oficina 171 verificações/0 falhas; pixel e máscara 265/0; fluxo de evolução `OK`. O GIF `montagem-nascimento.gif` foi regravado com a versão em tela cheia.

## Fluxo

1. Varetas: arrastar ou selecionar uma peça e confirmar o encaixe no apoio destacado.
2. Papéis: encaixar cada recorte no setor correspondente da pipa genérica.
3. Linha e alma: escolher os apoios, segurar/soltar os nós na faixa ciano e conectar a alma com o Carretel. A faixa dourada concede o Elo perfeito.

Não há mãos, braços ou retratos na montagem nem no nascimento deste fluxo. O Carretel fica apoiado na bancada. A pipa montada se envolve no ovo-pipa aprovado e revela o parceiro em pixel art. O ovo fechado não mostra uma janela nem o corpo vazando por trás.

## Salvamento e compatibilidade

Protocolo `holo-v1`: estados internos 0 → 2 → 1 → 4 → 5; a interface apresenta três etapas. A qualidade usa varetas, papel e nós, sem atribuir nota a uma fase de voo removida. Bônus total permanece limitado a 12%.

Montagens antigas são migradas ao abrir a bancada. Varetas e nós concluídos são preservados; o corte antigo é convertido à aplicação de recortes, reiniciando apenas o progresso do papel quando necessário, sem cobrar material na migração. Estados que já passaram pelo papel seguem para a conexão. Soltar um controle ao pausar ou recarregar não consome linha. A conclusão só é enviada depois do checkpoint salvo e o parceiro é criado antes da apresentação visual, evitando duplicação.

## Verificação

- `holo_workshop_checks.gd`: 169 verificações, zero falhas. Três dificuldades, etapas, encaixes inválidos e repetidos, JSON, migração dos seis estados antigos, pausa, falha de salvamento, resultado único, abertura da interface real, retomada e criação efetiva do parceiro.
- `campaign_checks.gd`: 207 verificações, zero falhas, com diretório de save isolado.
- `evolution_pixel_checks.gd`: 257 verificações, zero falhas.
- Capturas renderizadas no Godot/OpenGL em 960×540, 1280×720, 1600×900 e 1920×1080. Área de texto interna revisada; ícones, guia e controles permanecem dentro da tela.
- Os testes automatizados acionam métodos/ações de interface; não substituem uma rodada manual com controle físico.

Neste ambiente restrito o Godot informa que não consegue gravar seu log/cache em `user://`. Os testes usam saves isolados dentro de `tmp/`; as verificações terminaram normalmente. Nenhum save do jogador foi modificado.

Uma execução da fixture completa também informou quatro instâncias ObjectDB e dois recursos ainda referenciados ao encerrar. As 169 asserções passaram; esse aviso intermitente de encerramento da sessão de testes continua registrado, sem afirmar uma saída livre de avisos.

Na última repetição, a fixture publicou o resultado de 169/0 e permaneceu no encerramento; somente esse processo isolado foi interrompido após o resultado. A suíte de campanha e a verificação pixel encerraram normalmente.

## Reproduzir

Na raiz canônica `C:/Users/user/produto/pipa-club`, abrir `godot/project.godot`. A bancada da campanha usa a nova oficina tanto no primeiro parceiro quanto nas invocações por rabiola. Saves que já concluíram a bancada não repetem o tutorial automaticamente.

Teste: `.local/godot/Godot_v4.7.2-stable_win64_console.exe --headless --path godot --script tests/holo_workshop_checks.gd`.

Capturas: executar `tests/holo_workshop_preview.gd` com renderização gráfica. Galeria: `index.html` nesta pasta.
