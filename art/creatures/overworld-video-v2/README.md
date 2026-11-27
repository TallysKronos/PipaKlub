# Vídeos curtos para animação dos Soulmonsters

## Direção

O dono considerou insuficientes as animações regionais anteriores: os recortes simulavam movimento, sem desenhar as novas poses necessárias. Esta etapa usa geração local de vídeo para obter poses articuladas, seguida de extração e restauração em pixel art. Os assets e animações atualmente integrados continuam preservados até a revisão dos substitutos.

## Lista e perfil de teste

- 194 criaturas; idle e deslocamento; vistas SW e NW: **776 clipes**. SE/NE serão espelhadas, sem geração duplicada.
- Piloto: H3 local instalado, 384×384, **56 quadros a24fps (~2,33s)**, 12 passos, referências em modo `match`.
- Câmera fixa, movimento no lugar, pose original condicionando início/fim. Fundos planos contrastantes escolhidos pela paleta de cada criatura, sem áudio no arquivo final.
- H3 informa faixa de treino aproximada de124–362quadros;56 está na grade suportada17k+5, mas abaixo dessa faixa. Portanto o perfil curto é experimental e depende do resultado, não apenas da validação da API.
- Cada criatura/vista tem imagem de identidade própria, semente estável, prompt específico da anatomia, escala de referência e transformação inversa registradas.

`queue.json` é o estado retomável, com IDs reais do ComfyUI, tempos, erros e saídas. `lista.csv` espelha a fila para planejamento. `index.html` permite filtrar a lista e assistir aos pilotos. `benchmark.json` calcula a média observada e uma projeção grosseira para o lote; não é prazo garantido nem comparação medida com o perfil antigo.

O perfil anterior de montaria era512×512/124quadros/16passos. Reduzimos as três dimensões de custo, porém o carregamento dos modelos e a codificação da referência continuam tendo custo fixo. Não atribuir o ganho apenas à resolução, nem inferir velocidade linear em outras máquinas.

## Execução econômica e segura para o trabalho em andamento

Use a URL pronta descoberta pelo Pinokio, com os clientes em `pinokio_agent/skills/api/comfy-git/clients/`. O cliente individual oferece `submit`, `status`, `collect`; o cliente `batch-overworld-video.mjs` executa sequencialmente um limite explícito, com filtro opcional por criatura/ID. Ele não reenfileira IDs existentes nem cancela a fila de outros trabalhos; falhas interrompem o lote para inspeção. Não utiliza serviços pagos, instala modelos ou altera o servidor.

Exemplo genérico:

```
node pinokio_agent/skills/api/comfy-git/clients/batch-overworld-video.mjs <URL-descoberta> art/creatures/overworld-video-v2 --limit=4 --only=<criatura>
```

O lote inteiro não é lançado automaticamente ao preparar a lista. Primeiro, confira se o modelo cria uma passada/batida completa e mantém rosto, direção, membros e volume. Refaça apenas as tomadas ruins, elevando duração/resolução se o perfil curto perder consistência. A validação de um bípede não comprova os demais tipos de anatomia.

## Do vídeo à folha

1. `extract-video-pilot.py`: oito amostras de poses por tomada; vídeo original preservado. Remove o fundo plano e aplica a transformação inversa **fixa** da referência. Não normaliza cada frame pelo bounding box, pois isso alteraria apoio, volume e deslocamento.
2. `restore-video-pilot.mjs`: restauração Xprite/TwoStage para112×112 usando a instalação local já empregada no estudo anterior.
3. `preview-video-pilot.py`: paleta única copiada da base aprovada, transparência binária, spritesheet/GIF experimentais. A prévia respeita a duração original aproximada do ciclo.
4. Conferência de poses, rosto, contornos, pixels soltos, apoio, volume e emenda do loop. Finalização no Aseprite antes de substituir qualquer atlas do jogo.

Os arquivos de `review/` são **rascunhos**, não sprites finais aprovados. Gerar um vídeo consistente não garante automaticamente uma folha limpa de pixel art. MP4s, workflows, seeds e históricos mantêm a origem das poses verificável.

## Primeiro benchmark medido

| Tomada | Tempo real de execução |
| --- | ---: |
| Alvacordo walk SW | 68,757s |
| Alvacordo walk NW | 62,369s |
| Alvacordo idle SW | 69,680s |
| Papisco walk SW | 59,058s |
| Azulfazo walk SW | 59,695s |

Cinco clipes concluídos, com média de63,912s neste equipamento. Uma extrapolação simples daria cerca de13,8horas para776 clipes; não inclui revisões/regerações e não constitui previsão garantida. Não há execução automática dos771 restantes.

A revisão independente do Alvacordo confirmou novas poses articuladas e identidade/vistas reconhecíveis. Encontrou compressão de volume na caminhada frontal, braços abrindo juntos na traseira e apoio variável. A primeira extração também omitira a pose terminal e apresentava emenda brusca; a seleção agora inclui essa pose, mas o loop precisa de nova conferência. Portanto **o perfil ainda não está aprovado para produção em massa**.

A amostra Papisco também revelou um problema na anotação reaproveitada: a criança aprovada é bípede; o jovem Velcao é quadrúpede. Os próximos prompts preparados do Papisco foram corrigidos. O vídeo já gerado foi preservado com sua descrição original e marcado para refazer; não basta confiar no rótulo de família.

Azulfazo mostra batida com novas posições das asas; permanece um estudo de movimento, sujeito à conferência de volume, rostro, pixelização e loop. O próximo trabalho é fechar um ciclo aprovado por anatomia antes de liberar o lote. Os cinco vídeos e as folhas experimentais estão disponíveis na galeria.
