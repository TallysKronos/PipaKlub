"""Package the existing runtime species and documented charts for the Godot Dex.

Stable numbering: preserve the previous generated catalog and append new IDs only.
No mechanics, lore, element, dimension or evolution requirement is invented here.
"""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
def read(path):
    return json.loads((ROOT / path).read_text(encoding="utf-8-sig"))

OUT = ROOT / "godot/assets/campaign/soul-dex.json"
ALIASES = {"carcara":"basica", "basic-carcara":"basica", "mata-verde":"mata",
           "basic-mata-verde":"mata", "basic-azulao":"azulao", "raio-de-sol":"raio",
           "basic-raio-de-sol":"raio", "platyx":"platyx-draft",
           "mormaco-normal":"mormaco", "mormaco-livre":"mormaco",
           "araruna":"araruna-memoria", "caimbira":"caimbira-memoria",
           "tamoata":"tamoata-memoria", "javali-de-biscoito":"javali-biscoito"}
def canonical(key): return ALIASES.get(key, key)

# Homonymous chart entries retain distinct sprites and evolution branches.
CHART_IDS = {
    ("alvorraia", "raivela"): "marivela-alvorraia",
    ("caramastro", "caramastro"): "caramastro-bisao",
    ("cervarco-family-v1", "brotim"): "brotim-cervarco",
}

# This node is present in Rai's chart as an external parent of Entreflor.
EXTERNAL_CHART_NODES = {("rai", "arauto-da-tempestade")}

def chart_id(family, key):
    return CHART_IDS.get((family["id"], key), canonical(key))

def add_illustrated_atlas(entries, edges):
    atlas = Path("documentation/creatures/atlas-evolutivo-v1")
    families = {}
    for node in read("art/creatures/overworld-atlas-ramificado/inventario.json"):
        family = node["family"]
        key = canonical(node.get("reutilizar", node["sprite"]))
        families.setdefault(family, {})[node["id"]] = key
        row = entries[key]
        row["family"] = family
        row["stage"] = ("Bebê", "Criança", "Jovem", "Adulto")[node["stage"]]
        if node["name"] != node["id"]:
            row["name"] = node["name"]
        row["sources"].append(node["source"])

    def link(start, end):
        edges.setdefault((start, end), {"from": start, "to": end, "implemented": False,
                                        "kind": "chart", "note": "Ramo ilustrado no atlas da família."})

    charts = read(atlas / "ramificacoes/charts.json")
    guardians = {g["title"] for g in read(atlas / "guardioes/linhagens.json").values()}
    glacials = {path.stem.capitalize() for path in (ROOT / atlas / "glaciais").glob("*.png")}
    branched = {chart["familia"] for chart in charts} | guardians | glacials
    charts.extend(chart for chart in read(atlas / "rotas.json")
                  if chart["familia"] in families and chart["familia"] not in branched
                  and "ligacoes_ilustradas" in chart)
    covered = set()
    for chart in charts:
        family = chart["familia"]
        keys = families[family]
        for edge in chart.get("ligacoes", chart.get("ligacoes_ilustradas", [])):
            link(keys[edge["origem"]], keys[edge["destino"]])
        covered.add(family)

    # Guardian and glacial sheets share the same illustrated 1/2/3/3 layout.
    assert families.keys() - covered == guardians | glacials
    for family in sorted(guardians | glacials):
        nodes = list(families[family].values())
        assert [entries[k]["stage"] for k in nodes] == ["Bebê"] + ["Criança"]*2 + ["Jovem"]*3 + ["Adulto"]*3
        for parent, child in ((0,1),(0,2),(1,3),(2,4),(2,5),(3,6),(4,7),(5,8)):
            link(nodes[parent], nodes[child])

def main():
    sheets = read("godot/assets/campaign/overworld-v2/manifest.json")
    combat = read("godot/assets/campaign/content.json")["combat"]
    forms = read("godot/assets/campaign/evolutions.json")["forms"]
    families = read("documentation/creatures/familias/catalogo.json")["families"]
    web = read("assets/pipa-dex.json")["entries"]
    live = set(canonical(key) for key in list(sheets) + list(combat) + list(forms))
    entries = {key: {"id":key,"name":key.removesuffix("-draft").replace("-"," ").title(),
                     "family":"", "stage":"", "title":"", "story":"", "habitat":"",
                     "origin":"A catalogar", "sources":[]} for key in live}
    for family in families:
        for node in family["nodes"]:
            if (family["id"], node["id"]) in EXTERNAL_CHART_NODES:
                continue
            key = chart_id(family, node["id"])
            if key not in entries: continue
            row = entries[key]
            row.update(name=node["name"],family=family["name"])
            if node.get("grade") in [1,2,3,4]: row["stage"]={1:"Bebê",2:"Criança",3:"Jovem",4:"Adulto"}[node["grade"]]
            row["sources"].append(node.get("source",""))
    for key, sheet in sheets.items():
        row = entries[canonical(key)]
        if sheet.get("name") not in [None,"Bebê","Criança","Jovem","Adulto","Baby","Child","Young","Adult"]:
            row["name"] = sheet["name"]
        if sheet.get("stage") in ["Bebê","Criança","Jovem","Adulto"]: row["stage"] = sheet["stage"]
        row["sources"].append("overworld-v2/manifest.json")
    for record in web:
        key = canonical(record.get("model") or record["id"])
        if key not in entries: continue
        entries[key].update(name=record["name"],title=record.get("title",""),
                            story="\n\n".join(record.get("story",[])),habitat=record.get("habitat",""),
                            origin={"common":"Inicial","event":"Evento","story":"História","companion":"Companheiro"}.get(record.get("group"),"A catalogar"))
        entries[key]["sources"].append("assets/pipa-dex.json")
    for key, form in forms.items():
        row = entries[canonical(key)]
        row["name"] = form["name"]
        row["stage"] = {"bebe":"Bebê","crianca":"Criança","jovem":"Jovem","adulto":"Adulto"}.get(form.get("stage"),row["stage"])
        row["sources"].append("evolutions.json")
    edges = {}
    for row in entries.values():
        if row["name"] in ["Bebê","Criança","Jovem","Adulto"] and row["family"]:
            row["name"] = row["family"] + " · " + row["name"]
    for family in families:
        for edge in family.get("edges",[]):
            a,b = chart_id(family,edge["from"]),chart_id(family,edge["to"])
            if a not in live or b not in live or a == b: continue
            edges[(a,b)] = {"from":a,"to":b,"implemented":False,"kind":edge.get("kind","chart"),
                            "note":edge.get("reason",edge.get("route","Chart documentado; condições ainda não implementadas."))}
    add_illustrated_atlas(entries, edges)
    for key, form in forms.items():
        for parent in form.get("from",[]):
            a,b = canonical(parent),canonical(key)
            edges[(a,b)] = {"from":a,"to":b,"implemented":True,"kind":"campaign",
                            "level":form.get("level",1),"items":form.get("items",[]),"flags":form.get("flags",[]),
                            "note":"Evolução implementada na campanha."}
    prior = json.loads(OUT.read_text(encoding="utf-8"))["entries"] if OUT.exists() else []
    order = [row["id"] for row in prior if row["id"] in live]
    if not order:
        order = list(dict.fromkeys(canonical(row.get("model") or row["id"]) for row in web if canonical(row.get("model") or row["id"]) in live))
    order += sorted(live-set(order))
    old_numbers = {row["id"]:row["number"] for row in prior}
    next_number = max(old_numbers.values(),default=0)+1
    for key in order:
        entries[key]["number"] = old_numbers.get(key,next_number)
        if key not in old_numbers: next_number+=1
        entries[key]["sources"] = sorted(set(entries[key]["sources"]))
    packaged = {"version":1,"aliases":ALIASES,"entries":[entries[key] for key in order],
                "edges":list(edges.values()),"policy":"Runtime art catalog; documentary edges do not unlock gameplay evolutions."}
    OUT.write_text(json.dumps(packaged,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")
    print(f"Soul Dex: {len(order)} forms, {len(edges)} links ({sum(e['implemented'] for e in edges.values())} campaign).")

if __name__ == "__main__": main()
