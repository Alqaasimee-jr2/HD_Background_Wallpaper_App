"""
generate_proposed_n3r_icon.py
Generates the proposed flagship app icon for "N3R- WALLPAPERS"
with AMOLED dark theme, prismatic neon gradients, and cyber-geometric typography.
"""
import os
import math
from PIL import Image, ImageDraw, ImageFilter

def create_n3r_icon(output_path="assets/icons/proposed_n3r_icon.png"):
    os.makedirs(os.path.dirname(output_path), exist_ok=True)
    
    scale = 2
    size = 1024 * scale
    center = size // 2
    
    # 1. Base Layer: Deep AMOLED with subtle radial vignette
    img = Image.new('RGBA', (size, size), (6, 9, 14, 255))
    draw = ImageDraw.Draw(img)
    
    for r in range(center, 0, -12):
        factor = r / center
        v = int(6 + (1 - factor) * 20)
        draw.ellipse(
            [center - r, center - r, center + r, center + r],
            fill=(v, v + 2, v + 12, 255)
        )
        
    # 2. Ambient Prismatic Glow in the background
    glow = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    glow_draw = ImageDraw.Draw(glow)
    
    # Dual-tone radiant aura: Cyan on left, Violet on right, Magenta at bottom
    glow_draw.ellipse(
        [center - 380*scale, center - 380*scale, center + 380*scale, center + 380*scale],
        fill=(0, 229, 255, 30)
    )
    glow_draw.ellipse(
        [center - 320*scale, center - 320*scale, center + 320*scale, center + 320*scale],
        fill=(108, 99, 255, 45)
    )
    glow_draw.ellipse(
        [center - 240*scale, center - 200*scale, center + 240*scale, center + 280*scale],
        fill=(255, 46, 147, 35)
    )
    glow = glow.filter(ImageFilter.GaussianBlur(radius=36*scale))
    img.alpha_composite(glow)
    
    # 3. Outer Squircle Frame (Wallpaper Canvas Silhouette)
    frame_layer = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    f_draw = ImageDraw.Draw(frame_layer)
    
    pad = 140 * scale
    radius = 160 * scale
    # Outer glowing squircle
    f_draw.rounded_rectangle(
        [pad, pad, size - pad, size - pad],
        radius=radius,
        outline=(255, 255, 255, 25),
        width=int(4 * scale)
    )
    
    # Inner phone/screen bezel accent
    pad2 = 158 * scale
    radius2 = 144 * scale
    f_draw.rounded_rectangle(
        [pad2, pad2, size - pad2, size - pad2],
        radius=radius2,
        outline=(0, 229, 255, 60),
        width=int(2 * scale)
    )
    
    # Top dynamic notch indicator (modern phone wallpaper preview vibe)
    notch_w = 90 * scale
    notch_h = 10 * scale
    f_draw.rounded_rectangle(
        [center - notch_w, pad2 + 16*scale, center + notch_w, pad2 + 16*scale + notch_h],
        radius=5*scale,
        fill=(0, 229, 255, 120)
    )
    
    img.alpha_composite(frame_layer)
    
    # 4. Monogram Layer: Sharp Cybernetic "N 3 R -"
    mono_layer = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    m_draw = ImageDraw.Draw(mono_layer)
    
    # We will construct a bespoke, high-precision geometric vector insignia
    # Colors:
    c_cyan = (0, 229, 255, 255)
    c_indigo = (108, 99, 255, 255)
    c_magenta = (255, 46, 147, 255)
    c_white = (255, 255, 255, 255)
    
    w_bar = int(24 * scale)
    y_top = center - int(120 * scale)
    y_bot = center + int(70 * scale)
    h_total = y_bot - y_top
    
    # --- LETTER "N" (Left section: x from -260 to -110) ---
    x_n_left = center - int(250 * scale)
    x_n_right = center - int(120 * scale)
    
    # Left vertical stem
    m_draw.rounded_rectangle(
        [x_n_left, y_top, x_n_left + w_bar, y_bot],
        radius=int(6*scale),
        fill=c_cyan
    )
    # Right vertical stem
    m_draw.rounded_rectangle(
        [x_n_right - w_bar, y_top, x_n_right, y_bot],
        radius=int(6*scale),
        fill=c_cyan
    )
    # Diagonal beam
    diag_pts = [
        (x_n_left + int(4*scale), y_top),
        (x_n_left + w_bar + int(4*scale), y_top),
        (x_n_right - int(4*scale), y_bot),
        (x_n_right - w_bar - int(4*scale), y_bot)
    ]
    m_draw.polygon(diag_pts, fill=c_cyan)
    
    # --- NUMBER "3" (Center section: x from -75 to +75) ---
    x_3_left = center - int(65 * scale)
    x_3_right = center + int(65 * scale)
    y_mid = y_top + h_total // 2
    
    # Top horizontal bar
    m_draw.rounded_rectangle(
        [x_3_left, y_top, x_3_right, y_top + w_bar],
        radius=int(6*scale),
        fill=c_magenta
    )
    # Middle horizontal bar
    m_draw.rounded_rectangle(
        [x_3_left + int(20*scale), y_mid - w_bar//2, x_3_right, y_mid + w_bar//2],
        radius=int(6*scale),
        fill=c_magenta
    )
    # Bottom horizontal bar
    m_draw.rounded_rectangle(
        [x_3_left, y_bot - w_bar, x_3_right, y_bot],
        radius=int(6*scale),
        fill=c_magenta
    )
    # Upper right vertical segment
    m_draw.rounded_rectangle(
        [x_3_right - w_bar, y_top, x_3_right, y_mid],
        radius=int(6*scale),
        fill=c_magenta
    )
    # Lower right vertical segment
    m_draw.rounded_rectangle(
        [x_3_right - w_bar, y_mid, x_3_right, y_bot],
        radius=int(6*scale),
        fill=c_magenta
    )
    
    # --- LETTER "R" (Right section: x from +110 to +240) ---
    x_r_left = center + int(115 * scale)
    x_r_right = center + int(245 * scale)
    
    # Left vertical stem
    m_draw.rounded_rectangle(
        [x_r_left, y_top, x_r_left + w_bar, y_bot],
        radius=int(6*scale),
        fill=c_indigo
    )
    # Top loop: top bar
    m_draw.rounded_rectangle(
        [x_r_left, y_top, x_r_right, y_top + w_bar],
        radius=int(6*scale),
        fill=c_indigo
    )
    # Top loop: right vertical
    m_draw.rounded_rectangle(
        [x_r_right - w_bar, y_top, x_r_right, y_mid + int(4*scale)],
        radius=int(6*scale),
        fill=c_indigo
    )
    # Top loop: bottom bar
    m_draw.rounded_rectangle(
        [x_r_left, y_mid - w_bar + int(4*scale), x_r_right, y_mid + int(4*scale)],
        radius=int(6*scale),
        fill=c_indigo
    )
    # Diagonal leg kick
    leg_pts = [
        (x_r_left + w_bar, y_mid - int(4*scale)),
        (x_r_left + w_bar + int(24*scale), y_mid - int(4*scale)),
        (x_r_right, y_bot),
        (x_r_right - int(24*scale), y_bot)
    ]
    m_draw.polygon(leg_pts, fill=c_indigo)
    
    # --- HYPHEN / LASER DASH "-" (x from +255 to +295) ---
    x_dash_left = center + int(255 * scale)
    x_dash_right = center + int(295 * scale)
    m_draw.rounded_rectangle(
        [x_dash_left, y_mid - int(10*scale), x_dash_right, y_mid + int(10*scale)],
        radius=int(5*scale),
        fill=c_white
    )
    
    # 5. Bottom Horizon Subtitle Bar: "WALLPAPERS" or "WALLAPERS" sub-accent
    # Subtle glowing underline beam
    beam_w = 260 * scale
    beam_h = 3 * scale
    beam_y = y_bot + int(40 * scale)
    
    # Gradient beam
    for i in range(-beam_w, beam_w, 4*scale):
        t = (i + beam_w) / (2 * beam_w)
        cr = int(0 * (1 - t) + 108 * t)
        cg = int(229 * (1 - t) + 99 * t)
        cb = 255
        alpha = int(math.sin(t * math.pi) * 220)
        m_draw.line([(center + i, beam_y), (center + i + 4*scale, beam_y)], fill=(cr, cg, cb, alpha), width=int(3*scale))
        
    # Micro 4K Ultra badge
    badge_y = beam_y + int(26 * scale)
    badge_w = 80 * scale
    badge_h = 18 * scale
    m_draw.rounded_rectangle(
        [center - badge_w, badge_y, center + badge_w, badge_y + badge_h],
        radius=int(6*scale),
        fill=(15, 20, 35, 220),
        outline=(0, 229, 255, 120),
        width=int(1.5*scale)
    )
    
    # 6. Specular Glint & Flare in top-right
    flare_x = center + int(240 * scale)
    flare_y = center - int(160 * scale)
    m_draw.line([(flare_x - 30*scale, flare_y), (flare_x + 30*scale, flare_y)], fill=(255, 255, 255, 230), width=int(2.5*scale))
    m_draw.line([(flare_x, flare_y - 30*scale), (flare_x, flare_y + 30*scale)], fill=(255, 255, 255, 230), width=int(2.5*scale))
    m_draw.ellipse([flare_x - 8*scale, flare_y - 8*scale, flare_x + 8*scale, flare_y + 8*scale], fill=(255, 255, 255, 255))
    
    img.alpha_composite(mono_layer)
    
    # 7. Final Output Resampling (Lanczos for crisp edges at 1024x1024)
    final_img = img.resize((1024, 1024), Image.Resampling.LANCZOS)
    final_img.save(output_path, "PNG")
    print(f"Generated proposed icon at: {output_path}")

if __name__ == "__main__":
    create_n3r_icon()
