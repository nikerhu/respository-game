import json
from PIL import Image

im_h = Image.open('assets/map_components/13_fence_horizontal/sprite.png').convert('RGBA')
im_v = Image.open('assets/map_components/14_fence_vertical/sprite.png').convert('RGBA')
im_p = Image.open('assets/map_components/16_fence_post/sprite.png').convert('RGBA')

# Map size is 2048 x 1664
# Let's create a scaled canvas (downsampled by 4: 512 x 416) or test on full resolution
print("Generating coherent fence layout...")

fences = []

def add_h(name, x, y):
    fences.append({
        "id": name,
        "name": name,
        "category": "13_fence_horizontal",
        "res_path": "res://assets/map_components/13_fence_horizontal/sprite.png",
        "x": float(x),
        "y": float(y),
        "width": 120.0,
        "height": 53.0,
        "orig_width": 120.0,
        "orig_height": 53.0,
        "scale_x": 1.0,
        "scale_y": 1.0,
        "rotation": 0.0,
        "flip_h": False,
        "flip_v": False,
        "layer": 2,
        "z_index": 0,
        "centered": False
    })

def add_v(name, x, y):
    fences.append({
        "id": name,
        "name": name,
        "category": "14_fence_vertical",
        "res_path": "res://assets/map_components/14_fence_vertical/sprite.png",
        "x": float(x),
        "y": float(y),
        "width": 53.0,
        "height": 79.0,
        "orig_width": 53.0,
        "orig_height": 79.0,
        "scale_x": 1.0,
        "scale_y": 1.0,
        "rotation": 0.0,
        "flip_h": False,
        "flip_v": False,
        "layer": 2,
        "z_index": 0,
        "centered": False
    })

def add_post(name, x, y):
    fences.append({
        "id": name,
        "name": name,
        "category": "16_fence_post",
        "res_path": "res://assets/map_components/16_fence_post/sprite.png",
        "x": float(x),
        "y": float(y),
        "width": 52.0,
        "height": 80.0,
        "orig_width": 52.0,
        "orig_height": 80.0,
        "scale_x": 1.0,
        "scale_y": 1.0,
        "rotation": 0.0,
        "flip_h": False,
        "flip_v": False,
        "layer": 2,
        "z_index": 0,
        "centered": False
    })

# 1. Left Vertical Fence (x=96, y from 160 to 1520, step=68)
y = 160.0
idx = 0
while y <= 1460.0:
    add_v(f"fence_left_{int(y)}", 96.0, y)
    y += 68.0
    idx += 1
# SW Corner post at (96, 1500)
add_post("fence_post_sw", 96.0, 1490.0)

# 2. Bottom Horizontal Fence (y=1520, x from 100 to 1910, step=86)
x = 96.0
idx = 0
while x <= 1840.0:
    add_h(f"fence_bot_{int(x)}", x, 1515.0)
    x += 86.0
    idx += 1
# SE Corner post at (1920, 1490)
add_post("fence_post_se", 1920.0, 1490.0)

# 3. Right Vertical Fence: Lower segment (y from 350 to 1500, step=68)
y = 350.0
add_post("fence_post_east_exit_s", 1920.0, 335.0)
while y <= 1460.0:
    add_v(f"fence_right_{int(y)}", 1920.0, y)
    y += 68.0

# Right Vertical Fence: Upper segment (y from 224 to 260)
add_v("fence_right_224", 1920.0, 224.0)
add_post("fence_post_east_exit_n", 1920.0, 260.0)

# 4. Top East Fence (from house right wall x=1560 to right border x=1920, y=224, step=86)
x = 1560.0
while x <= 1860.0:
    add_h(f"fence_top_east_{int(x)}", x, 224.0)
    x += 86.0
add_post("fence_post_ne", 1920.0, 200.0)

# 5. Courtyard Fence (west of farmhouse x=1142, y=224)
# East segment: x from 884 to 1142 (connects to house left wall!)
for cx in [884.0, 970.0, 1056.0]:
    add_h(f"fence_yard_e_{int(cx)}", cx, 224.0)
add_post("fence_post_gate_e", 870.0, 200.0)

# Gate opening at x: 800..884 (clear for walking!)
# West segment: x from 540 to 800
add_post("fence_post_gate_w", 800.0, 200.0)
for cx in [540.0, 626.0, 712.0]:
    add_h(f"fence_yard_w_{int(cx)}", cx, 224.0)
add_post("fence_post_yard_w_end", 525.0, 200.0)

# 6. Northwest Connection (x from 96 to 192, y=160)
add_h("fence_nw_conn", 96.0, 160.0)
add_post("fence_post_nw", 96.0, 140.0)

print(f"Total new coherent fence objects generated: {len(fences)}")
