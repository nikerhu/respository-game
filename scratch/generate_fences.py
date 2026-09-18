import json
from PIL import Image

def generate_fence_objects():
    fences = []
    
    def add_h(name, x, y):
        fences.append({
            "id": name,
            "name": name,
            "category": "13_fence_horizontal",
            "res_path": "res://assets/map_components/13_fence_horizontal/sprite.png",
            "x": round(float(x), 1),
            "y": round(float(y), 1),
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
            "x": round(float(x), 1),
            "y": round(float(y), 1),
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

    def add_post(name, x, y, flip_h=False):
        fences.append({
            "id": name,
            "name": name,
            "category": "16_fence_post",
            "res_path": "res://assets/map_components/16_fence_post/sprite.png",
            "x": round(float(x), 1),
            "y": round(float(y), 1),
            "width": 52.0,
            "height": 80.0,
            "orig_width": 52.0,
            "orig_height": 80.0,
            "scale_x": 1.0,
            "scale_y": 1.0,
            "rotation": 0.0,
            "flip_h": flip_h,
            "flip_v": False,
            "layer": 2,
            "z_index": 0,
            "centered": False
        })

    # 1. Left Vertical Fence (x = 96.0, y from 160.0 to 1452.0, step = 68.0)
    y = 160.0
    while y <= 1452.0:
        add_v(f"fence_left_{int(y)}", 96.0, y)
        y += 68.0
    # SW Corner post (capping intersection at x=96, y=1515)
    add_post("fence_post_sw", 89.0, 1488.0, flip_h=False)

    # 2. Bottom Horizontal Fence (y = 1515.0, x from 96.0 to 1816.0, step = 86.0)
    x = 96.0
    while x <= 1816.0:
        add_h(f"fence_bot_{int(x)}", x, 1515.0)
        x += 86.0
    # SE Corner post (capping intersection at x=1910, y=1515)
    add_post("fence_post_se", 1900.0, 1488.0, flip_h=True)

    # 3. Right Vertical Fence:
    # Lower segment (y from 350.0 to 1452.0, step = 68.0, starting from south lantern)
    # To match 1452 at bottom: step backwards from 1452 or downwards from 364
    # Let's align downwards from 350: 350, 418, 486, 554, 622, 690, 758, 826, 894, 962, 1030, 1098, 1166, 1234, 1302, 1370, 1438
    y = 350.0
    while y <= 1438.0:
        add_v(f"fence_right_{int(y)}", 1910.0, y)
        y += 68.0

    # Upper segment (y = 182.0 down to 250.0 north lantern)
    add_v("fence_right_182", 1910.0, 182.0)
    # NE Corner post
    add_post("fence_post_ne", 1900.0, 197.0, flip_h=True)

    # 4. Top East Fence (from farmhouse right side x=1558 to right border x=1910, y=224.0, step=86.0)
    x = 1558.0
    while x <= 1816.0:
        add_h(f"fence_top_east_{int(x)}", x, 224.0)
        x += 86.0

    # 5. Courtyard Fence (west of farmhouse, y=224.0)
    # East segment (X: 884..1142, connects cleanly to house left wall)
    for cx in [884.0, 970.0, 1056.0]:
        add_h(f"fence_yard_e_{int(cx)}", cx, 224.0)
    # East gate post (smooth side facing west into gate, stubs point east into fence)
    add_post("fence_post_gate_e", 877.0, 197.0, flip_h=False)

    # Gate opening at X: 798..884 (86px opening, completely walkable!)
    # West gate post (smooth side facing east into gate, stubs point west into fence)
    add_post("fence_post_gate_w", 788.0, 197.0, flip_h=True)
    # West segment (X: 540..798)
    for cx in [540.0, 626.0, 712.0]:
        add_h(f"fence_yard_w_{int(cx)}", cx, 224.0)
    # West end post (smooth side facing west into forest)
    add_post("fence_post_yard_w_end", 533.0, 197.0, flip_h=False)

    # 6. Northwest Connector (from left vertical fence x=96, y=160 towards waterfall cliff)
    add_h("fence_nw_conn", 96.0, 160.0)
    add_post("fence_post_nw", 89.0, 133.0, flip_h=False)

    return fences

if __name__ == "__main__":
    fences = generate_fence_objects()
    print(f"Generated {len(fences)} coherent fence objects.")
    
    # Save preview
    sprites = {
        '13_fence_horizontal': Image.open('assets/map_components/13_fence_horizontal/sprite.png').convert('RGBA'),
        '14_fence_vertical': Image.open('assets/map_components/14_fence_vertical/sprite.png').convert('RGBA'),
        '16_fence_post': Image.open('assets/map_components/16_fence_post/sprite.png').convert('RGBA')
    }
    
    canvas = Image.new('RGBA', (2048, 1664), (45, 65, 35, 255))
    
    # Draw house
    import os
    house_p = 'assets/map_components/32_houses/house_level_2_traditional_house.png'
    if os.path.exists(house_p):
        house_im = Image.open(house_p).convert('RGBA').resize((418, 280), Image.Resampling.LANCZOS)
        canvas.paste(house_im, (1142, 186), house_im)
    
    # Draw lanterns
    lantern_p = 'assets/map_components/18_stone_lantern_post/sprite.png'
    if os.path.exists(lantern_p):
        lantern_im = Image.open(lantern_p).convert('RGBA').resize((48, 96), Image.Resampling.LANCZOS)
        canvas.paste(lantern_im, (1930, 250), lantern_im)
        canvas.paste(lantern_im, (1930, 350), lantern_im)
        
    # Draw fences sorted by Y-sort (y + height)
    sorted_fences = sorted(fences, key=lambda f: f['y'] + f['height'])
    for f in sorted_fences:
        cat = f['category']
        sp = sprites[cat].copy()
        if f['flip_h']:
            sp = sp.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
        canvas.paste(sp, (int(f['x']), int(f['y'])), sp)
        
    canvas.save('scratch/full_coherent_fences_preview.png')
    print("Saved scratch/full_coherent_fences_preview.png")
