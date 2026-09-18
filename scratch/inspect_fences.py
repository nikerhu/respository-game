import json

data = json.load(open('data/farm_map_custom.json', 'r', encoding='utf-8'))
fences = [o for o in data['objects'] if 'fence' in o.get('category', '')]
print(f'Total fence objects: {len(fences)}')
by_cat = {}
for f in fences:
    by_cat.setdefault(f['category'], []).append(f)
for k, v in by_cat.items():
    print(f'=== {k} (count={len(v)}) ===')
    for item in v:
        print(f"  {item['name']}: pos=({item['x']}, {item['y']}), size=({item['width']}, {item['height']})")
