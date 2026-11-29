from pathlib import Path
import json
import time
import requests
from PIL import Image, ImageDraw, ImageFont

root = Path(__file__).resolve().parent
adult = root.parent / "SM-0002.png"
server = "http://127.0.0.1:8188"
briefs = {
    "Baby": "A single tiny inverted teardrop of lavender living kite paper curled like a seed, absolutely minimal. ONE fold opens like a pocket at its side, one ivory pearl on a short cord bumps the fold. Two turquoise dot eyes blinking in surprise, no limbs, no horns, no wings. Floating sideways, rocking. Smooth round back, pointed lower corner. Very simple silhouette.",
    "Child": "A playful horizontal leaping creature with a split ribbon tail and two little cheek fins. Broad smiling scooped chin shaped like an open scallop, tiny pleats under the chin; a single ivory pearl swings just below its jaw. Proudly shaking its head to call a friend. Compact torpedo silhouette, whale calf influence, turquoise expressive eyes, short rounded brow and lavender skin. Build an actual animal with a shell chin and paper tension fins.",
    "Jovem": "A long angular CRESCENT-shaped adolescent sky leviathan in a hard banking turn, viewed from above and to one side. A sickle-shaped muscular body, head and long forked tail sweep towards one another, generous white negative space inside the C. An exposed bowed bamboo gill arch spans this white opening like a lyre string guide; a single ivory pearl slides along its cord. Three pleats under its slender jaw, short asymmetric steering flippers, fierce turquoise eye. Dynamic awkward momentum; striking graphic flowing curved silhouette, nothing bell-shaped yet.",
}
with adult.open("rb") as art:
    upload = requests.post(server+"/upload/image", files={"image":("jubanevoa-adulta-referencia.png", art, "image/png")}, timeout=30)
upload.raise_for_status()
for index, (stage, brief) in enumerate(briefs.items()):
    graph = json.loads((root.parent/"SM-0002.api.json").read_text())
    graph["9"]["inputs"]["image"] = upload.json()["name"]
    graph["4"]["inputs"]["prompt"] = brief + " Draw ONLY this younger evolutionary relative. The attached adult defines family colors, eye color and ink style. Change the anatomy completely as described. Original Soulmonster production concept. Clean dark manga outlines, flat shadows, rich lavender, deep petrol and ivory. Full body isolated on PURE WHITE, no ground shadow, no fog, text or labels."
    graph["5"]["inputs"]["seed"] = 58019 + index
    graph["7"]["inputs"]["filename_prefix"] = "jubanevoa-line/"+stage
    response = requests.post(server+"/prompt", json={"prompt":graph}, timeout=30)
    response.raise_for_status()
    job = response.json()["prompt_id"]
    while True:
        response = requests.get(server+"/history/"+job, timeout=30)
        response.raise_for_status()
        history = response.json().get(job)
        if history:
            break
        time.sleep(3)
    if "7" not in history["outputs"]:
        raise RuntimeError(history["status"])
    image = requests.get(server+"/view", params=history["outputs"]["7"]["images"][0], timeout=60)
    image.raise_for_status()
    (root/(stage+".png")).write_bytes(image.content)
    (root/(stage+".api.json")).write_text(json.dumps(graph, indent=2), encoding="utf8")
    print(stage, flush=True)

sheet = Image.new("RGB", (1440,510), "white")
draw = ImageDraw.Draw(sheet)
font = ImageFont.truetype("C:/Windows/Fonts/segoeuib.ttf", 25)
for col, stage in enumerate([*briefs, "Adulto"]):
    art = Image.open(adult if stage=="Adulto" else root/(stage+".png")).convert("RGB")
    mask = art.convert("L").point(lambda x: 255 if x<195 else 0)
    bounds = mask.getbbox()
    art = art.crop(bounds)
    mask = mask.crop(bounds)
    art.thumbnail((334,316))
    x = col*360+180
    sheet.paste(art,(x-art.width//2,28+(316-art.height)//2))
    # Fill the outer contour for a silhouette test at thumbnail scale.
    mask.thumbnail((96,96),Image.Resampling.NEAREST)
    mask = mask.point(lambda v:255 if v else 0)
    padded = Image.new("L",(mask.width+2,mask.height+2))
    padded.paste(mask,(1,1))
    ImageDraw.floodfill(padded,(0,0),128)
    silhouette = padded.point(lambda v:255 if v==128 else 20)
    sheet.paste(silhouette,(x-silhouette.width//2,350+(98-silhouette.height)//2))
    draw.text((x,475),stage,font=font,fill="#262339",anchor="mm")
sheet.save(root/"comparacao.png")
