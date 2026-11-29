"""Gera os três redesigns a partir da referência de acabamento do Hiponilo."""
import json
from pathlib import Path
import time
import requests

ROOT = Path(__file__).resolve().parent
SERVER = "http://127.0.0.1:8188"
REFERENCE = Path.home() / ".codex/skills/pipamonsters/assets/hiponilo-reference.png"
designs = {
    "SM-0001": "Estrondorso: an adult thunderclap beast. Imagine a living sprung thunder jaw. Its body silhouette is a huge tilted zigzag: massive crouching hind haunches, two short hooked grounding foreclaws, very small low wedge-shaped reptile head tucked into a great forward-facing crescent collar. Two rows of swept-back lightning-blade plates interlock like jaws along its spine. They slam shut to produce thunder; show them parted around ONE luminous cyan arc. Copper tension tendons connect the blades into the living indigo back; ivory beak and bold ivory cheek stripe. Show the beast skidding around a corner as it unleashes the clap. Wide asymmetric angular silhouette.",
    "SM-0002": "Jubanévoa: an adult airborne custodian of fog. A hovering living cathedral bell, not shaped like an ordinary whale. Huge hollow inverted bell chest in three descending scalloped pleats, a small toothed whale brow integrated into its top rim, knowing turquoise eyes, two tapering split tail streamers rise above it. The gill arches curve OUTSIDE its body like a crescent carrying a suspended pearl clapper inside the bell. As it swings, a single graphic ring of mist curls from the hollow belly. Two short folded flippers steer. Mist-lavender, deep petrol, ivory. Tilt the whole bell mid-swing so the opening is clear in three-quarter view.",
    "SM-0003": "Tapifluxo: an adult amphibious braided sluice monster. A muscular pear-shaped body pitching forward on TWO oversized crescent paddle forearms, compact hindquarters, little webbed rear feet, small round tapir ears. Its SHORT prehensile tapir snout hooks into a bridle that opens the front gate of its immense chest. A clean open negative-space waterwheel is the central ribcage: three curved teal membranes drawn taut between spring spars, current passing THROUGH its side. Draw one paddle sweeping water and the other bearing weight, neck compressed, face intense, not smiling. Petrol green, burnt vermilion and bone. Emphasize the paddle knuckles and open side window.",
}
with REFERENCE.open("rb") as file:
    upload = requests.post(SERVER + "/upload/image", files={"image": ("hiponilo-estilo.png", file, "image/png")}, timeout=30)
upload.raise_for_status()
for tag, brief in designs.items():
    graph = json.loads((ROOT.parent / (tag + ".api.json")).read_text(encoding="utf8"))
    graph["9"] = {"class_type":"LoadImage", "inputs":{"image":upload.json()["name"]}}
    graph["4"]["inputs"].update({"images.image_1":["9",0], "vae":["3",0], "prompt":
        "Design a completely different species in the same creature collection as the supplied illustration. Use its ink line, bold material breaks and folded tension surfaces only. Replace its entire anatomy, face, colors and silhouette. " + brief +
        " Full body solitary original monster, powerful expressive face, strong organic weight, few flat cel shadows, bamboo ribs embedded in anatomy, subtle stepped outer ink. White background, no typography, no ornaments from the example."})
    graph["7"]["inputs"]["filename_prefix"] = "soulmonsters-lab/redesign/" + tag
    response = requests.post(SERVER+"/prompt", json={"prompt":graph}, timeout=30)
    response.raise_for_status()
    job = response.json()["prompt_id"]
    while True:
        resp = requests.get(SERVER+"/history/"+job, timeout=30)
        resp.raise_for_status()
        history = resp.json().get(job)
        if history:
            break
        time.sleep(3)
    if "7" not in history["outputs"]:
        raise RuntimeError(history["status"])
    output = requests.get(SERVER+"/view", params=history["outputs"]["7"]["images"][0], timeout=60)
    output.raise_for_status()
    (ROOT/(tag+".png")).write_bytes(output.content)
    (ROOT/(tag+".api.json")).write_text(json.dumps(graph, indent=2), encoding="utf8")
    print(tag, flush=True)
