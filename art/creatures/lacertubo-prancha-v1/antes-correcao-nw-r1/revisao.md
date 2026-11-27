# RevisÃ£o â€” lacertubo

Data2026-11-13. CrÃ­tica independente pendente, com comparaÃ§Ã£o explÃ­cita Ã  fonte `art/creatures/soulmonsters-overworld-v2/lacertubo/duas-vistas.png`. Identidade, rosto, perspectiva e porte tÃªm prioridade sobre atuaÃ§Ã£o; os testes mecÃ¢nicos abaixo nÃ£o aprovam arte.

## ProduÃ§Ã£o e verificaÃ§Ã£o

Duas geraÃ§Ãµes ImageGen de caminhada (6poses por vista); grade, escala comum por folha, alfa e paleta fonte finalizadas no Aseprite. Idle fonte autorado: quatro poses por vista, somente2pixels internos variam; cabeÃ§a, apoios, silhueta e centro exatos. Ciclo750/200/750/200ms, sem lunge/translaÃ§Ã£o. RespiraÃ§Ã£o deliberadamente sutil, possivelmente quase imperceptÃ­vel em1Ã—.

20poses, zero erros mecÃ¢nicos de alfa/paleta/limites/ilhas mÃ­nimas. ASE reaberto20quadros,3camadas,4tags e PNGs idÃªnticos. EvidÃªncias: validacao.json, auditoria-aseprite.json, idle-regioes-protegidas.json.

Lote04:10geraÃ§Ãµes,60poses walk e40quadros idle autorados; sem vÃ­deos/geraÃ§Ãµes de idle. NÃ£o foi medida economia percentual de tempo ou tokens. Nenhum runtime/Git alterado. O aceite humano permanece separado da revisÃ£o independente.
