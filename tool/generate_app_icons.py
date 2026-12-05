"""
generate_app_icons.py
Generates master icon (assets/icons/app_icon.png) and 
adaptive foreground (assets/icons/app_icon_foreground.png)
for "N3R- WALLPAPERS" with NO background boxes/frames.
Clean, iconic, high-contrast cybernetic N3R insignia.
"""
import os
import math
from PIL import Image, ImageDraw, ImageFilter

def generate_icons(output_dir="assets/icons"):
    os.makedirs(output_dir, exist_ok=True)
    
    # 2x supersampling for ultra-crisp antialiasing
    scale = 2
    size = 1024 * scale
    center = size // 2
    
    # -------------------------------------------------------------
    # 1. Foreground Layer (Transparent base, pure N3R emblem)
    # -------------------------------------------------------------
    fg_layer = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    
    # Ambient Neon Glow around N3R in the safe zone
    glow_layer = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    draw_glow = ImageDraw.Draw(glow_layer)
    
    # Glow puffs for N (Cyan), 3 (Magenta), R (Violet)
    draw_glow.ellipse(
        [center - 280*scale, center - 180*scale, center - 40*scale, center + 180*scale],
        fill=(0, 229, 255, 60)
    )
    draw_glow.ellipse(
        [center - 130*scale, center - 180*scale, center + 130*scale, center + 180*scale],
        fill=(255, 46, 147, 65)
    )
    draw_glow.ellipse(
        [center + 40*scale, center - 180*scale, center + 280*scale, center + 180*scale],
        fill=(108, 99, 255, 65)
    )
    glow_layer = glow_layer.filter(ImageFilter.GaussianBlur(radius=30*scale))
    fg_layer.alpha_composite(glow_layer)
    
    # Monogram Drawing Layer
    draw_fg = ImageDraw.Draw(fg_layer)
    
    c_cyan = (0, 229, 255, 255)
    c_magenta = (255, 46, 147, 255)
    c_indigo = (108, 99, 255, 255)
    c_white = (255, 255, 255, 255)
    
    # Sizing for 66% Android safe zone:
    # Glyph height: ~300px * scale (from center - 150 to center + 150)
    y_top = center - int(150 * scale)
    y_bot = center + int(120 * scale)
    h_total = y_bot - y_top
    w_bar = int(32 * scale)
    r_corner = int(8 * scale)
    
    # --- LETTER "N" (Left: x from -260 to -110) ---
    x_n_left = center - int(250 * scale)
    x_n_right = center - int(105 * scale)
    
    # Left vertical stem
    draw_fg.rounded_rectangle(
        [x_n_left, y_top, x_n_left + w_bar, y_bot],
        radius=r_corner,
        fill=c_cyan
    )
    # Right vertical stem
    draw_fg.rounded_rectangle(
        [x_n_right - w_bar, y_top, x_n_right, y_bot],
        radius=r_corner,
        fill=c_cyan
    )
    # Diagonal beam
    diag_pts = [
        (x_n_left + int(4*scale), y_top),
        (x_n_left + w_bar + int(4*scale), y_top),
        (x_n_right - int(4*scale), y_bot),
        (x_n_right - w_bar - int(4*scale), y_bot)
    ]
    draw_fg.polygon(diag_pts, fill=c_cyan)
    
    # --- NUMBER "3" (Center: x from -65 to +65) ---
    x_3_left = center - int(65 * scale)
    x_3_right = center + int(65 * scale)
    y_mid = y_top + h_total // 2
    
    # Top bar
    draw_fg.rounded_rectangle(
        [x_3_left, y_top, x_3_right, y_top + w_bar],
        radius=r_corner,
        fill=c_magenta
    )
    # Middle bar
    draw_fg.rounded_rectangle(
        [x_3_left + int(15*scale), y_mid - w_bar//2, x_3_right, y_mid + w_bar//2],
        radius=r_corner,
        fill=c_magenta
    )
    # Bottom bar
    draw_fg.rounded_rectangle(
        [x_3_left, y_bot - w_bar, x_3_right, y_bot],
        radius=r_corner,
        fill=c_magenta
    )
    # Upper-right vertical bar
    draw_fg.rounded_rectangle(
        [x_3_right - w_bar, y_top, x_3_right, y_mid],
        radius=r_corner,
        fill=c_magenta
    )
    # Lower-right vertical bar
    draw_fg.rounded_rectangle(
        [x_3_right - w_bar, y_mid, x_3_right, y_bot],
        radius=r_corner,
        fill=c_magenta
    )
    
    # --- LETTER "R" (Right: x from +105 to +250) ---
    x_r_left = center + int(105 * scale)
    x_r_right = center + int(250 * scale)
    
    # Left vertical stem
    draw_fg.rounded_rectangle(
        [x_r_left, y_top, x_r_left + w_bar, y_bot],
        radius=r_corner,
        fill=c_indigo
    )
    # Top loop: top bar
    draw_fg.rounded_rectangle(
        [x_r_left, y_top, x_r_right, y_top + w_bar],
        radius=r_corner,
        fill=c_indigo
    )
    # Top loop: right vertical
    draw_fg.rounded_rectangle(
        [x_r_right - w_bar, y_top, x_r_right, y_mid + int(6*scale)],
        radius=r_corner,
        fill=c_indigo
    )
    # Top loop: bottom bar
    draw_fg.rounded_rectangle(
        [x_r_left, y_mid - w_bar + int(6*scale), x_r_right, y_mid + int(6*scale)],
        radius=r_corner,
        fill=c_indigo
    )
    # Diagonal leg kick
    leg_pts = [
        (x_r_left + w_bar, y_mid - int(2*scale)),
        (x_r_left + w_bar + int(30*scale), y_mid - int(2*scale)),
        (x_r_right, y_bot),
        (x_r_right - int(30*scale), y_bot)
    ]
    draw_fg.polygon(leg_pts, fill=c_indigo)
    
    # --- Specular Star Flare in top right corner of R ---
    gx = x_r_right + int(8 * scale)
    gy = y_top - int(8 * scale)
    draw_fg.line([(gx - 32*scale, gy), (gx + 32*scale, gy)], fill=(255, 255, 255, 240), width=int(3 * scale))
    draw_fg.line([(gx, gy - 32*scale), (gx, gy + 32*scale)], fill=(255, 255, 255, 240), width=int(3 * scale))
    draw_fg.ellipse([gx - 8*scale, gy - 8*scale, gx + 8*scale, gy + 8*scale], fill=(255, 255, 255, 255))
    
    # --- Gradient Horizon Laser Underline Beam ---
    beam_w = 230 * scale
    beam_y = y_bot + int(36 * scale)
    for i in range(-beam_w, beam_w, 4*scale):
        t = (i + beam_w) / (2 * beam_w)
        cr = int(0 * (1 - t) + 108 * t)
        cg = int(229 * (1 - t) + 99 * t)
        cb = 255
        alpha = int(math.sin(t * math.pi) * 230)
        draw_fg.line(
            [(center + i, beam_y), (center + i + 4*scale, beam_y)],
            fill=(cr, cg, cb, alpha),
            width=int(4 * scale)
        )
    
    # -------------------------------------------------------------
    # 2. Background Layer (Pure Clean AMOLED #06080D)
    # -------------------------------------------------------------
    bg_layer = Image.new('RGBA', (size, size), (6, 8, 13, 255))
    
    # Subtle ambient radial vignette (very soft, no boxes/borders)
    draw_bg = ImageDraw.Draw(bg_layer)
    for r in range(center, 0, -12):
        factor = r / center
        val = int(6 + (1 - factor) * 14)
        draw_bg.ellipse(
            [center - r, center - r, center + r, center + r],
            fill=(val, val + 2, val + 8, 255)
        )
    
    # -------------------------------------------------------------
    # 3. Downsample & Output (1024x1024 Lanczos)
    # -------------------------------------------------------------
    fg_1024 = fg_layer.resize((1024, 1024), Image.Resampling.LANCZOS)
    bg_1024 = bg_layer.resize((1024, 1024), Image.Resampling.LANCZOS)
    
    # Master Icon: Opaque AMOLED background + pure N3R emblem
    master_1024 = bg_1024.copy()
    master_1024.alpha_composite(fg_1024)
    
    master_path = os.path.join(output_dir, "app_icon.png")
    foreground_path = os.path.join(output_dir, "app_icon_foreground.png")
    
    master_1024.save(master_path, "PNG")
    fg_1024.save(foreground_path, "PNG")
    
    print(f"Generated: {master_path} (1024x1024, clean AMOLED base)")
    print(f"Generated: {foreground_path} (1024x1024, 100% transparent background)")

if __name__ == "__main__":
    generate_icons()
