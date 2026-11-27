"""Install a reviewed companion sheet and its idle/walk atlases in Godot."""
import argparse
import hashlib
import json
from pathlib import Path
import shutil

from PIL import Image


ROOT = Path(__file__).resolve().parents[2]
ART = ROOT / 'art/creatures'
CAMPAIGN = ROOT / 'godot/assets/campaign'


def read(path):
    return json.loads(path.read_text(encoding='utf-8'))


def write(path, value):
    path.write_text(json.dumps(value, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')


def register(model, score):
    folder = ART / f'{model}-prancha-v1'
    spec_path = folder / 'manifest.json'
    spec = read(spec_path)
    source = folder / spec['static'] if spec.get('static') else ROOT / spec['source']
    assert source.is_relative_to(ART) and spec['id'] == model
    assert spec['anchor'] == [56, 100] and spec['cell'] == [112, 112]
    assert spec['views'] == ['sw', 'nw'] and score >= 7
    with Image.open(source) as original:
        sheet = original.convert('RGBA')
    assert sheet.size == (224, 112)
    height = []
    for x in (0, 112):
        bounds = sheet.crop((x, 0, x + 112, 112)).getbbox()
        assert bounds and bounds[3] == 100
        height.append(bounds[3] - bounds[1])
    assert abs(height[0] - height[1]) <= 3

    animations = {}
    frame_counts = {}
    for action, count in [('idle', 4), ('walk', 6)]:
        details = spec['animations'][action]
        path = folder / details['image']
        assert details['frames'] == count and len(details['durations_ms']) == count
        assert all(duration > 0 for duration in details['durations_ms'])
        with Image.open(path) as original:
            atlas = original.convert('RGBA')
        assert atlas.size == (112 * count, 224)
        for row in range(2):
            for column in range(count):
                region = atlas.crop((112 * column, 112 * row, 112 * (column + 1), 112 * (row + 1)))
                assert region.getbbox() and set(region.getchannel('A').get_flattened_data()) == {0, 255}
        animations[action] = path
        frame_counts[action] = count

    static_dir = CAMPAIGN / 'overworld-v2'
    animation_dir = CAMPAIGN / 'overworld-animations-v1'
    static_data = read(static_dir / 'manifest.json')
    animation_data = read(animation_dir / 'manifest.json')
    forms = read(CAMPAIGN / 'evolutions.json')['forms']
    form = forms.get(model, {})
    canonical_reference = spec.get('canonical_reference', spec['source'])
    source_dir = ART / 'soulmonsters-overworld-v2' / model
    source_dir.mkdir(exist_ok=True)
    normalized_source = source_dir / 'duas-vistas.png'
    if source.resolve() != normalized_source.resolve():
        shutil.copy2(source, normalized_source)
    source_path = normalized_source.relative_to(ROOT).as_posix()
    spec.update(source=source_path, canonical_reference=canonical_reference)
    if not (source_dir / 'duas-vistas.json').exists():
        write(source_dir / 'duas-vistas.json', dict(cell=[112, 112], views=['sw', 'nw'],
            anchors=dict(sw=[56, 100], nw=[56, 100]), image='duas-vistas.png'))
    static_data[model] = dict(id=model, name=form.get('name', model), family=form.get('family', ''),
                              stage=form.get('stage', ''), height=height[0],
                              image=f'res://assets/campaign/overworld-v2/{model}/duas-vistas.png',
                              sha256=hashlib.sha256(source.read_bytes()).hexdigest(), source=source_path)
    animation_data[model] = dict(frame_counts=frame_counts,
                                 idle_durations=[ms / 1000 for ms in spec['animations']['idle']['durations_ms']],
                                 art_version='sheet-v1', source_folder=folder.relative_to(ROOT).as_posix())
    (static_dir / model).mkdir(exist_ok=True)
    (animation_dir / model).mkdir(exist_ok=True)
    shutil.copy2(source, static_dir / model / 'duas-vistas.png')
    for action, path in animations.items():
        shutil.copy2(path, animation_dir / model / f'{action}.png')
        animation_data[model][action] = f'res://assets/campaign/overworld-animations-v1/{model}/{action}.png'
    write(static_dir / 'manifest.json', static_data)
    write(animation_dir / 'manifest.json', animation_data)
    spec.update(review_score=score, blocking_findings=[], runtime_replaced=True)
    write(spec_path, spec)


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('model')
    parser.add_argument('--review-score', type=float, required=True)
    args = parser.parse_args()
    register(args.model, args.review_score)
