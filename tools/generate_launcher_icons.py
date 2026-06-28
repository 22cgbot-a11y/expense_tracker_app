#!/usr/bin/env python3
"""
Generate Android mipmap launcher icons by auto-cropping transparent border
from assets/icons/Icon.png and resizing to standard sizes.

Usage:
  python tools/generate_launcher_icons.py

Requires: Pillow (pip install pillow)
"""
from PIL import Image, ImageChops
import os

ROOT = os.path.dirname(os.path.dirname(__file__))
SRC = os.path.join(ROOT, 'assets', 'icons', 'Icon.png')
MIPMAP_DIR = os.path.join(ROOT, 'android', 'app', 'src', 'main', 'res')

SIZES = {
    'mipmap-mdpi': 48,
    'mipmap-hdpi': 72,
    'mipmap-xhdpi': 96,
    'mipmap-xxhdpi': 144,
    'mipmap-xxxhdpi': 192,
}

BACKUP_DIR = os.path.join(ROOT, 'android', 'app', 'src', 'main', 'res', 'backup_old_icons')


def autocrop(im):
    # Only works if image has an alpha channel
    if im.mode in ('RGBA', 'LA'):
        bg = Image.new(im.mode, im.size, (0,0,0,0))
        diff = ImageChops.difference(im, bg)
        bbox = diff.getbbox()
        if bbox:
            return im.crop(bbox)
    return im


def main():
    if not os.path.exists(SRC):
        print('Source icon not found at', SRC)
        return
    im = Image.open(SRC).convert('RGBA')
    cropped = autocrop(im)
    # Optionally, pad to square using the larger dimension
    maxdim = max(cropped.size)
    squared = Image.new('RGBA', (maxdim, maxdim), (0,0,0,0))
    x = (maxdim - cropped.size[0]) // 2
    y = (maxdim - cropped.size[1]) // 2
    squared.paste(cropped, (x,y), cropped)

    os.makedirs(BACKUP_DIR, exist_ok=True)

    for folder, size in SIZES.items():
        src_folder = os.path.join(MIPMAP_DIR, folder)
        if not os.path.isdir(src_folder):
            print('Skipping missing folder', src_folder)
            continue
        out = squared.resize((size, size), Image.LANCZOS)
        out_path = os.path.join(src_folder, 'ic_launcher.png')
        # backup existing
        if os.path.exists(out_path):
            base = os.path.basename(out_path)
            backup_path = os.path.join(BACKUP_DIR, f"{folder}_{base}")
            if not os.path.exists(backup_path):
                os.rename(out_path, backup_path)
        out.save(out_path, optimize=True)
        print('Wrote', out_path)

    print('Done. Please rebuild your app to see updated launcher icons.')

if __name__ == '__main__':
    main()
