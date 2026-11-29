export const stages={
  Baby:'Baby. Redesenhe como uma única massa viva simples. Mostre o primeiro reflexo que aciona o órgão da família.',
  Child:'Child. Mude as proporções para uma criança da espécie. Mostre o gesto curto que ela aprendeu a controlar.',
  Jovem:'Jovem. Mude o eixo e os apoios. Mostre o movimento de compensação que o jovem precisa para acionar seu órgão.',
  Adulto:'Adulto. O mecanismo reorganiza a anatomia e sustenta uma ação reconhecível em miniatura.'
};
const organs={
  'Trovão':'Two facing jaws of conductive plates close across a white gap like a thunderclap.',
  'Âmbar':'The central mass curls around one translucent seed-vault; spars are its ribs and living resin is its membrane.',
  'Maré':'Two opposing scoops form a tidal chamber through the body.',
  'Bruma':'A hanging dew reservoir inside a pleated hollow throat rings when it banks.',
  'Eco':'A deep flared resonating cavity takes up half the silhouette.',
  'Geada':'Spring ribs stretch a single crescent of ice into a load-bearing joint.',
  'Cinza':'A great accordion bellows folds into the torso, expelling ash through one folded vent.',
  'Aurora':'Twin ribbons of living skin stretch across a forked arch to split the light.',
  'Magnetita':'Two separated lobes hold a floating spindle in the gap between them.',
  'Musgo':'A wide water-bearing cushion changes the balance of the body as it fills.',
  'Vidro':'A glass keel grows through a hinged reed frame; the whole body turns to aim it.',
  'Vento':'One asymmetric living airfoil pulls the body sideways on a taut tendon.',
  'Sal':'Three salt chambers grow inside one broad sieve-like hollow.',
  'Sombras':'Two overlapping membranes swallow light inside an open fork.',
  'Sol':'A radial pleated organ opens to focus light from its rim.',
  'Lava':'A ceramic trough curls through the body and flares at the outlet.',
  'Pólen':'A pair of inflated kite bladders pulls taut before launching pollen.',
  'Argila':'A flexible lattice bears three immense clay masses with flexible joints between them.',
  'Luar':'A crescent membrane swings around an off-center pivot to catch moonlight.',
  'Chuva':'A funnel-shaped body channels raindrops through three taut grooves.',
  'Areia':'A broad waxed underside and offset fin carve a trench in one sweeping turn.',
  'Prisma':'A suspended diamond lens sits in an open tension frame in the torso.',
  'Semente':'One living launch-cup and a bridle propel winged seeds as the creature recoils.',
  'Sino':'Three graduated hollow ribs knock together when a single tendon flexes.',
  'Correnteza':'Water runs through an open ribcage controlled by two muscular rudders.'
};
export function concept(p,stage){
  const directed={
    Javarime:'A squat adult frost boar monster with a living bellows built into its ribcage. The torso flares wide at the shoulders and narrows into a short hindbody. Two great wedge-shaped gills project sideways directly from the ribs. A bent ivory cartilage rib tensions each mint membrane as it breathes. The body compresses a dark accordion lung under three open ivory rib arches. One forehoof stamps as a puff of frost shoots backwards through the gills. Show its exposed short angular boar muzzle, rose nose, two short tusks, narrow icy eyes, four chunky legs. Deep navy body with icy mint membranes and a tiny rose accent. Strong low three-quarter stance, bold economical 2D ink and clean cel shading.',
    Polvivitro:'A living octopus periscope. The mantle is a huge flattened triangular bottle-green glass lens in a sprung frame made from two braided muscular arms. The six remaining short sucker arms grip the floor like the feet of a swiveling tripod. A small beaked face hangs BELOW the lens, triangular pupils. Tilt the entire lens forward to project a signal through the body. Emphasize the hollow space between the frame and eye; three large graphic color masses.',
    Morsieco:'A living bass instrument. Two giant ivory walrus tusks curve outward and back under a small plum-colored muzzle to form an enormous open horseshoe. A single taut cyan kite membrane spans its lower half like a kettledrum. Two enlarged paddle-knuckles strike it from below; compact bell-shaped floating hindbody, tiny alert ears and a tight angular brow. Show the instant of contact and a single sound ring between tusks.'
  };
  const organ=directed[p.nome]??(p.id==='SM-0411'
    ? 'A living amber seed-lock. A SMALL charcoal angular fox mask and two pointed ears emerge from a low jade spring body. One ENORMOUS crescent tail arches over the face like a scorpion, forming the upper jaw of a seed press. The deep lower jaw is its ribcage. One honey amber teardrop with a dark seed hangs in the open gap. Two sweeping bamboo ribs and thick black living tendons pull the two jaws shut. Three bold color masses. Show the animal poised to seal the seed. Its arched tail changes its center of gravity.'
    : organs[p.tema]+' Bind this organ into the skeleton at the location in the brief. Change the body axis, locomotion and face around it.');
  return 'Original creature-collection manga key art. '+organ+' Family: '+p.nome+' ('+p.animal+' / '+p.tema+'). Function: '+p.ficha+' Palette: '+p.paleta+'. '+stages[stage]+' Use organic volume, dark economical outlines and flat cel shadows. Make the membrane and tension frame load-bearing parts of the creature. One complete individual on white, expressive face and readable negative space. No lettering.';
}
