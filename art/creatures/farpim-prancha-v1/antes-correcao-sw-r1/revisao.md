# Revisao - farpim

2026-11-13. Critico independente `/root/animation_pixel_critic`: 6.5/10. BLOCKING: SW face changes source oblique focused amber eyes into front-facing large droopy vertical eyes; preserve rigid original face.. Revisao com comparacao explicita a fonte `art/creatures/soulmonsters-overworld-v2/farpim/duas-vistas.png`. Rosto, perspectiva, porte baby/child, anatomia e lados dos ornamentos priorizados; testes mecanicos nao aprovam design.

Duas geracoes ImageGen de walk (seis poses por vista). Grade, escala comum por folha, paleta fonte e alfa finalizados no Aseprite, sem deformacoes regionais de corpo. Idle autorado do repouso original, somente dois pixels internos de peito/flamula por vista, cabeca/apoios/silhueta/centro byteexatos. Ciclo750/200/750/200ms muito discreto, possivelmente quase imperceptivel em1x.

20poses finais, zero erros mecanicos de paleta/alfa/limites/ilhas minimas. ASE reaberto20quadros/3camadas/4tags, PNGs identicos pixel a pixel. Provas: validacao.json, auditoria-aseprite.json, idle-regioes-protegidas.json.

Lote06:10geracoes,60poses walk geradas+40quadros idle autorados. Sem video ou geracao de idle; nao ha medicao comparavel para afirmar economia percentual de tokens/tempo. Sem runtime/Git/queue alterados. Aceite humano e teste de ritmo no renderer permanecem separados.
