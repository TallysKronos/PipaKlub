# dobrim - overworld animation v1

Canonical source: `art/creatures/soulmonsters-overworld-v2/dobrim/duas-vistas.png`. 112x112 cells, SW/NW, anchor(56,100), logical height 55px. Prioritize exact baby/child proportions, source camera, face, limbs and ornament attachment side over expressive poses.

Anatomy and motion: Small child doberman kite puppy with cream/charcoal/orange markings, two upright paper-kite ears, short legs, connected orange/cream kite ribbon tail and cord details. Four-paw short puppy steps, alternating contacts and passing, preserve short child body and exact head/muzzle. No adult stretched legs, saddle or rider.

Idle4 per view from approved original rest: head/feet/silhouette/center fixed, only two interior pixels vary in chest or tail pennant (not baby faces). 750/200/750/200ms cycle, subtle and possibly almost imperceptible at1x. Walk6 per view generated in sheet, common sheet normalization plus source-palette/alpha finalization in Aseprite; no regional body warps.

No white sticker border/halo permitted; visually inspect exterior even if binary alpha and source palette pass. Do not treat white mapped to source cream as real anatomy. Preserve source/prompt history and backups; no runtime/Git/video changes. Independent source comparison per model >=7 with no BLOCKING needed.
