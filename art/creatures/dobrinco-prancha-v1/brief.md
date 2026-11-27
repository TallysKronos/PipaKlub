# dobrinco - overworld animation v1

Canonical source: `art/creatures/soulmonsters-overworld-v2/dobrinco/duas-vistas.png`. 112x112 cells, SW/NW, anchor(56,100), logical height 41px. Prioritize exact baby/child proportions, source camera, face, limbs and ornament attachment side over expressive poses.

Anatomy and motion: Tiny baby doberman paper-kite head creature: cream/charcoal/orange face, two short triangular upright ears, compact diamond paper form, attached short orange string/ribbon. No full adult torso or developed canine legs. Locomotion is gentle in-place floating kite sway and small attached ribbon follow-through; source face/ears/paper shape must stay baby-simple.

Idle4 per view from approved original rest: head/feet/silhouette/center fixed, only two interior pixels vary in chest or tail pennant (not baby faces). 750/200/750/200ms cycle, subtle and possibly almost imperceptible at1x. Walk6 per view generated in sheet, common sheet normalization plus source-palette/alpha finalization in Aseprite; no regional body warps.

No white sticker border/halo permitted; visually inspect exterior even if binary alpha and source palette pass. Do not treat white mapped to source cream as real anatomy. Preserve source/prompt history and backups; no runtime/Git/video changes. Independent source comparison per model >=7 with no BLOCKING needed.
