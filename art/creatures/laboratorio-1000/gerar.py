"""Renderiza os IDs informados no ComfyUI local. Exemplo: python gerar.py SM-0001"""
import json
import sys
import time
from pathlib import Path
from urllib.parse import urlencode
from urllib.request import Request, urlopen

ROOT = Path(__file__).resolve().parent
SERVER = "http://127.0.0.1:8188"
ART_DIRECTION = {
    "SM-0001": "A brass lightning kite comes alive as a broad LOW four-footed stegosaur. The unmistakable silhouette is THREE enormous diamond-shaped kite sails rising from its spine: bright lemon ripstop membranes, visible crossed copper spars and a taut black cord connecting their tips with a jagged cyan spark. Indigo round muscular belly, ivory square beak, four short weight-bearing feet. Tail terminates in twin copper tuning forks. Bracing against wind, cheeky narrow eyes. Clean collectible monster key art, full body, flat manga inks and one cel shadow, plain ivory background, no writing.",
    "SM-0002": "Flying fog-whale fantasy creature. Its TWO gigantic pectoral fins are translucent lavender diamond KITES with visible purple bamboo cross spars and knotted white bridle cords. Three large dew pearls hang from each bridle. Tiny slate-blue whale body between the massive fins, white folded-paper chin, plump curled tail emerging from a single ring of fog. Sideways banking flight, curious knowing eye. Clean bold flat 2D manga collectible creature illustration, ivory background, no writing.",
    "SM-0003": "A swift river-ferry tapir monster racing on FOUR short hoofed legs. Two large opposed turquoise kite sails grow from its spine like a pair of slalom rudders. Copper spars and tension cords visibly bend the fins. Compact barrel body, white eye mask, small round ears, SHORT mobile tapir snout, dark teal belly. A little stream of water swoops between the two fins. Dynamic galloping side view, bold adult proportions, elegant clean flat-color manga creature art, ivory background, full body, no text.",
}


def node(kind, **inputs):
    return {"class_type": kind, "inputs": inputs}


def render(preset):
    tag = preset["id"]
    graph = {
        "1": node("UNETLoader", unet_name="qwen_image_2.1_int8_convrot.safetensors", weight_dtype="default"),
        "2": node("CLIPLoader", clip_name="qwen3vl_8b_int8_convrot.safetensors", type="qwen_image", device="default"),
        "3": node("VAELoader", vae_name="qwen_image_2.1_vae_bf16.safetensors"),
        "4": node("TextEncodeQwenImage21", clip=["2", 0], prompt=ART_DIRECTION.get(tag, preset["prompt"]), negative_prompt="", resolution=1024),
        "5": node("KSampler", model=["1", 0], positive=["4", 0], negative=["4", 1], latent_image=["4", 2], seed=preset["seed"], steps=25, cfg=1, sampler_name="euler", scheduler="simple", denoise=1),
        "6": node("VAEDecode", samples=["5", 0], vae=["3", 0]),
        "7": node("SaveImage", images=["6", 0], filename_prefix="soulmonsters-lab/" + tag),
    }
    request = Request(SERVER + "/prompt", json.dumps({"prompt": graph}).encode(), {"Content-Type": "application/json"})
    with urlopen(request, timeout=30) as response:
        job = json.load(response)["prompt_id"]
    print(tag, job, flush=True)
    while True:
        with urlopen(SERVER + "/history/" + job, timeout=30) as response:
            history = json.load(response).get(job)
        if history:
            break
        time.sleep(3)
    if "7" not in history["outputs"]:
        raise RuntimeError(history["status"])
    image = history["outputs"]["7"]["images"][0]
    with urlopen(SERVER + "/view?" + urlencode(image), timeout=60) as response:
        (ROOT / (tag + ".png")).write_bytes(response.read())
    (ROOT / (tag + ".api.json")).write_text(json.dumps(graph, indent=2, ensure_ascii=False), encoding="utf8")
    print(tag, "OK", flush=True)


if __name__ == "__main__":
    catalog = {p["id"]: p for p in json.loads((ROOT / "presets.json").read_text(encoding="utf8"))}
    if not sys.argv[1:] or any(key not in catalog for key in sys.argv[1:]):
        sys.exit("Informe IDs do catálogo, por exemplo SM-0001 SM-0002")
    for key in sys.argv[1:]:
        render(catalog[key])
