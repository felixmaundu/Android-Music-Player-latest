"""
Run: python create_icon.py
Generates the Muzica app icon (assets/icon/app_icon.png)
Requires: pip install Pillow
"""

try:
    from PIL import Image, ImageDraw, ImageFont
    import math, os

    SIZE = 1024
    img = Image.new('RGBA', (SIZE, SIZE), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)

    # Rounded rectangle background (purple gradient approximated)
    radius = int(SIZE * 0.22)
    # Fill background
    draw.rounded_rectangle([0, 0, SIZE-1, SIZE-1], radius=radius,
                            fill='#7C3AED')

    # Darker gradient overlay
    for y in range(SIZE):
        alpha = int(80 * y / SIZE)
        draw.line([(0, y), (SIZE, y)],
                  fill=(91, 33, 182, alpha))

    # Music note - white
    cx, cy = SIZE * 0.5, SIZE * 0.52

    # Stem
    stem_x = cx + SIZE * 0.02
    stem_top = cy - SIZE * 0.22
    stem_bot = cy + SIZE * 0.08
    stem_w = SIZE * 0.04
    draw.rectangle([stem_x - stem_w/2, stem_top,
                    stem_x + stem_w/2, stem_bot],
                   fill='white')

    # Note head (ellipse)
    head_cx = cx - SIZE * 0.07
    head_cy = cy + SIZE * 0.08
    hw, hh = SIZE * 0.12, SIZE * 0.10
    draw.ellipse([head_cx - hw, head_cy - hh,
                  head_cx + hw, head_cy + hh],
                 fill='white')

    # Flag (curved line from stem top)
    flag_pts = []
    for t in range(20):
        tt = t / 19
        fx = stem_x + tt * SIZE * 0.18
        fy = stem_top + tt * tt * SIZE * 0.22
        flag_pts.append((fx, fy))
    draw.line(flag_pts, fill='white', width=int(SIZE * 0.038))

    # Glowing circle behind note
    glow_r = SIZE * 0.38
    for i in range(12, 0, -1):
        alpha = int(15 * i / 12)
        r = glow_r + i * SIZE * 0.012
        draw.ellipse([cx - r, cy - r * 0.9, cx + r, cy + r * 0.9],
                     fill=(255, 255, 255, alpha))

    # App name "M" initial at bottom
    try:
        font = ImageFont.truetype("arial.ttf", int(SIZE * 0.08))
    except Exception:
        font = ImageFont.load_default()

    os.makedirs('assets/icon', exist_ok=True)
    img.save('assets/icon/app_icon.png', 'PNG')

    # Also save foreground for adaptive icon
    fg = Image.new('RGBA', (SIZE, SIZE), (0, 0, 0, 0))
    fg_draw = ImageDraw.Draw(fg)

    # Music note on transparent
    fg_draw.rectangle([stem_x - stem_w/2, stem_top,
                       stem_x + stem_w/2, stem_bot], fill='white')
    fg_draw.ellipse([head_cx - hw, head_cy - hh,
                     head_cx + hw, head_cy + hh], fill='white')
    fg_draw.line(flag_pts, fill='white', width=int(SIZE * 0.038))
    fg.save('assets/icon/app_icon_foreground.png', 'PNG')

    print("✓ Icons generated successfully!")
    print("  - assets/icon/app_icon.png")
    print("  - assets/icon/app_icon_foreground.png")

except ImportError:
    print("Pillow not installed. Run: pip install Pillow")
    print("Or create the icon manually in assets/icon/app_icon.png (1024x1024)")
