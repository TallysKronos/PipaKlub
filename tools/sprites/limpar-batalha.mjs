import { readFileSync, writeFileSync, renameSync } from "node:fs";
import { fileURLToPath } from "node:url";
import { PNG } from "pngjs";
import { snapPalette } from "@xprite/pixelate";

const campaign = new URL("../../godot/assets/campaign/", import.meta.url);
const species = Object.keys(JSON.parse(readFileSync(new URL("turn-species.json", campaign), "utf8")));
const selected = process.argv.length > 2 ? process.argv.slice(2) : species;
if (selected.some(id => !species.includes(id))) throw new Error("Espécie desconhecida");
for (const id of selected) {
    const file = fileURLToPath(new URL("turn-battlers/" + id + ".png", campaign));
    const atlas = PNG.sync.read(readFileSync(file));
    // Remove translucent fringe before choosing one palette for both views and every pose.
    for (let p = 0; p < atlas.data.length; p += 4) {
        if (atlas.data[p + 3] < 128) atlas.data.fill(0, p, p + 4);
        else atlas.data[p + 3] = 255;
    }
    const clean = snapPalette(atlas, {colors: 32});
    writeFileSync(file + ".tmp", PNG.sync.write(clean));
    renameSync(file + ".tmp", file);
}
console.log("Xprite:", selected.length, "folhas");
