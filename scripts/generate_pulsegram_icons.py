#!/usr/bin/env python3

import argparse
import os

from PIL import Image, ImageDraw, ImageOps


SIZES = {
    "mdpi": 48,
    "hdpi": 72,
    "xhdpi": 96,
    "xxhdpi": 144,
    "xxxhdpi": 192,
}


def square_icon(source: Image.Image, size: int) -> Image.Image:
    return ImageOps.fit(source.convert("RGBA"), (size, size), method=Image.Resampling.LANCZOS)


def monochrome_icon(source: Image.Image, size: int) -> Image.Image:
    alpha = source.convert("RGBA").getchannel("A")
    gray = source.convert("RGBA").convert("L")
    mask = ImageOps.fit(alpha, (size, size), method=Image.Resampling.LANCZOS)
    silhouette = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    silhouette.putalpha(mask)
    return silhouette


def round_icon(source: Image.Image, size: int) -> Image.Image:
    icon = square_icon(source, size)
    mask = Image.new("L", (size, size), 0)
    ImageDraw.Draw(mask).ellipse((0, 0, size - 1, size - 1), fill=255)
    icon.putalpha(mask)
    return icon


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("source")
    parser.add_argument("--resource-dir", default="TMessagesProj/src/main/res")
    args = parser.parse_args()

    source = Image.open(args.source)
    source.load()
    os.makedirs(args.resource_dir, exist_ok=True)

    for density, base_size in SIZES.items():
        directory = os.path.join(args.resource_dir, f"mipmap-{density}")
        os.makedirs(directory, exist_ok=True)
        square_icon(source, base_size).save(os.path.join(directory, "ic_launcher.png"))
        round_icon(source, base_size).save(os.path.join(directory, "ic_launcher_round.png"))
        square_icon(source, base_size * 2).save(os.path.join(directory, "ic_launcher_foreground.png"))
        square_icon(source, base_size).save(os.path.join(directory, "ic_launcher_sa.png"))
        round_icon(source, base_size).save(os.path.join(directory, "ic_launcher_sa_round.png"))
        square_icon(source, base_size).save(os.path.join(directory, "icon_foreground.png"))
        round_icon(source, base_size).save(os.path.join(directory, "icon_foreground_round.png"))
        square_icon(source, base_size).save(os.path.join(directory, "icon_foreground_sa.png"))
        square_icon(source, base_size).save(os.path.join(directory, "icon_2_launcher.png"))
        round_icon(source, base_size).save(os.path.join(directory, "icon_2_launcher_round.png"))
        square_icon(source, base_size).save(os.path.join(directory, "icon_3_launcher.png"))
        round_icon(source, base_size).save(os.path.join(directory, "icon_3_launcher_round.png"))
        square_icon(source, base_size).save(os.path.join(directory, "icon_4_launcher.png"))
        round_icon(source, base_size).save(os.path.join(directory, "icon_4_launcher_round.png"))
        square_icon(source, base_size).save(os.path.join(directory, "icon_5_launcher.png"))
        round_icon(source, base_size).save(os.path.join(directory, "icon_5_launcher_round.png"))
        square_icon(source, base_size).save(os.path.join(directory, "icon_6_launcher.png"))
        round_icon(source, base_size).save(os.path.join(directory, "icon_6_launcher_round.png"))

        mono_size = base_size
        mono_directory = os.path.join(args.resource_dir, "drawable")
        os.makedirs(mono_directory, exist_ok=True)
        monochrome_icon(source, mono_size).save(
            os.path.join(mono_directory, f"icon_pulsegram_monochrome_{density}.png")
        )

    monochrome = os.path.join(args.resource_dir, "drawable", "icon_pulsegram_monochrome.xml")
    with open(monochrome, "w", encoding="utf-8") as output:
        output.write(
            '<?xml version="1.0" encoding="utf-8"?>\n'
            '<vector xmlns:android="http://schemas.android.com/apk/res/android"\n'
            '    android:width="108dp"\n'
            '    android:height="108dp"\n'
            '    android:viewportWidth="108"\n'
            '    android:viewportHeight="108">\n'
            '    <path android:pathData="M54,54m-54,0a54,54 0 1,0 108,0a54,54 0 1,0 -108,0"\n'
            '        android:fillColor="#000000"/>\n'
            '</vector>\n'
        )


if __name__ == "__main__":
    main()
