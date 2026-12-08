import os
import re

src_dir = os.path.expanduser("./.themes/XL/openbox-3")
dst_dir = os.path.expanduser("./.themes/XL/icons")
os.makedirs(dst_dir, exist_ok=True)

mapping = {
    "iconify.xbm": ("window-minimize-symbolic", "#CCFF00"),
    "max.xbm": ("window-maximize-symbolic", "#00ADD8"),
    "max_toggled.xbm": ("window-restore-symbolic", "#00ADD8"),
    "close.xbm": ("window-close-symbolic", "#FF1493"),
}

def xbm_to_svg(xbm_path, svg_path, color):
    with open(xbm_path, "r") as f:
        text = f.read()
    w = int(re.search(r'#define\s+\S+_width\s+(\d+)', text).group(1))
    h = int(re.search(r'#define\s+\S+_height\s+(\d+)', text).group(1))
    bytes_hex = re.findall(r'0x[0-9a-fA-F]+', text)
    vals = [int(b, 16) for b in bytes_hex]
    row_bytes = (w + 7) // 8
    rects = []
    for y in range(h):
        for x in range(w):
            byte_val = vals[y * row_bytes + (x // 8)]
            if (byte_val >> (x % 8)) & 1:
                rects.append(f'<rect x="{x}" y="{y}" width="1" height="1" fill="{color}"/>')
    svg = f'<?xml version="1.0" encoding="UTF-8"?>\n<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}" shape-rendering="crispEdges">{"".join(rects)}</svg>'
    with open(svg_path, "w") as f:
        f.write(svg)

for xbm_name, (out_base, hover_color) in mapping.items():
    xbm_file = os.path.join(src_dir, xbm_name)
    xbm_to_svg(xbm_file, os.path.join(dst_dir, f"{out_base}.svg"), "#000000")
    xbm_to_svg(xbm_file, os.path.join(dst_dir, f"{out_base}-hover.svg"), hover_color)
