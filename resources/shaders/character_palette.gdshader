shader_type canvas_item;

uniform vec4 skin_color : source_color = vec4(0.97, 0.70, 0.56, 1.0);
uniform vec4 hair_color : source_color = vec4(0.35, 0.20, 0.13, 1.0);
uniform vec4 shirt_color : source_color = vec4(0.38, 0.45, 0.54, 1.0);
uniform vec4 pants_color : source_color = vec4(0.30, 0.30, 0.23, 1.0);
uniform vec4 hat_color : source_color = vec4(0.12, 0.12, 0.15, 1.0);
uniform int accessory_type : hint_range(0, 4) = 0; // 0: 经典黑帽, 1: 田园竹斗笠, 2: 农夫草帽, 3: 额前红带, 4: 无配饰

void fragment() {
	vec4 col = texture(TEXTURE, UV);
	if (col.a < 0.05) {
		COLOR = col;
	} else {
		float r = col.r;
		float g = col.g;
		float b = col.b;
		float lum = (r + g + b) / 3.0;

		// 1. Check if Skin (peach / flesh tones: r > g > b, r > 0.5, b < 0.7)
		bool is_skin = (r > 0.55 && g > 0.30 && g < 0.85 && b > 0.20 && b < 0.70 && r > g && g >= b);
		
		// 2. Check if Hair (dark warm brown tones visible near cheeks/ears: r in [0.25, 0.55], g in [0.12, 0.35], b < 0.25)
		bool is_hair = (r > 0.22 && r < 0.58 && g > 0.10 && g < 0.38 && b > 0.08 && b < 0.30 && r > g && g > b);

		// 3. Check if Shirt (slate blue / blue-grey: b > r, b > 0.25)
		bool is_shirt = (b > r * 1.05 && b > 0.25 && g > 0.20 && r < 0.55 && lum < 0.65);

		// 4. Check if Pants (khaki / olive-drab: g in [0.22, 0.48], r in [0.20, 0.48], b < 0.35, not blue)
		bool is_pants = (g > b * 1.08 && r > b * 1.02 && r > 0.18 && r < 0.50 && g > 0.20 && g < 0.50 && b < 0.38 && lum < 0.45 && !is_shirt);

		// 5. Check if Hat / Headgear (very dark tones in upper half, lum < 0.25)
		bool is_hat = (!is_skin && !is_hair && !is_shirt && !is_pants && UV.y < 0.50 && lum > 0.04 && lum < 0.28);

		if (is_skin) {
			float skin_lum = lum / 0.75;
			COLOR = vec4(skin_color.rgb * skin_lum, col.a);
		} else if (is_hair) {
			float hair_lum = lum / 0.32;
			COLOR = vec4(hair_color.rgb * hair_lum, col.a);
		} else if (is_shirt) {
			float shirt_lum = lum / 0.45;
			COLOR = vec4(shirt_color.rgb * shirt_lum, col.a);
		} else if (is_pants) {
			float pants_lum = lum / 0.32;
			COLOR = vec4(pants_color.rgb * pants_lum, col.a);
		} else if (is_hat) {
			if (accessory_type == 0) {
				float hat_lum = lum / 0.16;
				COLOR = vec4(hat_color.rgb * hat_lum, col.a);
			} else if (accessory_type == 1) {
				// 田园竹斗笠 (Golden bamboo weave)
				vec3 bamboo = vec3(0.88, 0.72, 0.38);
				float b_lum = (lum - 0.05) / 0.20;
				COLOR = vec4(bamboo * (0.6 + 0.6 * b_lum), col.a);
			} else if (accessory_type == 2) {
				// 农夫草帽 (Warm straw with dark red band)
				vec3 straw = vec3(0.92, 0.82, 0.52);
				if (UV.y > 0.34 && UV.y < 0.40) {
					COLOR = vec4(vec3(0.75, 0.18, 0.18), col.a);
				} else {
					COLOR = vec4(straw * (lum / 0.16), col.a);
				}
			} else if (accessory_type == 3) {
				// 额前红带 (Hair with red headband)
				if (UV.y > 0.36 && UV.y < 0.44) {
					COLOR = vec4(vec3(0.85, 0.15, 0.15), col.a);
				} else {
					float h_lum = lum / 0.18;
					COLOR = vec4(hair_color.rgb * h_lum, col.a);
				}
			} else if (accessory_type == 4) {
				// 无帽子 (Full hair)
				float h_lum = lum / 0.18;
				COLOR = vec4(hair_color.rgb * h_lum, col.a);
			}
		} else {
			COLOR = col;
		}
	}
}
