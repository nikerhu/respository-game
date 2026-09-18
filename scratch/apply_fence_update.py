import json
import os
import sys

sys.path.append('scratch')
import generate_fences

map_path = 'data/farm_map_custom.json'
with open(map_path, 'r', encoding='utf-8') as f:
    data = json.load(f)

old_objs = data.get('objects', [])
non_fence_objs = [o for o in old_objs if 'fence' not in o.get('category', '') and 'fence' not in o.get('id', '')]
old_fence_objs = [o for o in old_objs if 'fence' in o.get('category', '') or 'fence' in o.get('id', '')]

new_fences = generate_fences.generate_fence_objects()

data['objects'] = non_fence_objs + new_fences

with open(map_path, 'w', encoding='utf-8') as f:
    json.dump(data, f, indent=2, ensure_ascii=False)

print(f"Original total objects: {len(old_objs)}")
print(f"Old irregular fences removed: {len(old_fence_objs)}")
print(f"Non-fence objects preserved: {len(non_fence_objs)}")
print(f"New coherent fences added: {len(new_fences)}")
print(f"New total objects: {len(data['objects'])}")
