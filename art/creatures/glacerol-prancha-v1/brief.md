# glacerol - overworld animation v1

Canonical source: `art/creatures/soulmonsters-overworld-v2/glacerol/duas-vistas.png`. 112x112 cells, SW/NW, anchor(56,100), logical height 84px. Identity, source face angle, proportions and ornament attachment/side take precedence over attractive poses.

Motion: Ice guardian: exact white/blue frosty creature with crystal ears/antlers, pale face/muzzle, blue ornamental wing/paper panels and attached flowing ribbon tails. Preserve exact count, shape and layering of visible limbs/panels/antlers in source. Locomotion is light hovering with restrained wing/panel stroke and connected ribbons following; NO extra anatomy or generic bird/wolf face redesign.

Idle authored in Aseprite from original rest source, four frames per view, only two interior pixels vary, 750/200/750/200ms. Source silhouette, head, feet and center fixed. Deliberately very subtle; no lunge. Preserve any existing feet even when hovering; do not invent/remove anatomy.

Walk six generated poses per view, common sheet scale and source palette/alpha finalization in Aseprite. Output20frames ASE, PNG atlases and GIFs; independent source comparison with >=7 and no BLOCKING required. No runtime/video/Git changes.

## Exterior check learned in this batch

Future generation briefs should explicitly forbid white sticker borders/halos. This is a forward rule, not a change to historical prompts. Inspect the exterior visually even with binary alpha and source-only palette: white contamination can map to source cream and still alter the silhouette. If present, remove only exterior connected contamination in Aseprite, protecting enclosed pale anatomy, then remeasure the actual body before normalization.
