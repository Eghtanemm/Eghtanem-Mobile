"""Compose the Google Play feature graphic: 1024 x 500 PNG."""

from pathlib import Path

from arabic_reshaper import ArabicReshaper
from arabic_reshaper.reshaper_config import config_for_true_type_font
from bidi.algorithm import get_display
from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = Path(__file__).resolve().parents[1]
OUT = Path(__file__).resolve().parent / "feature-graphic.png"
LOGO = ROOT / "assets" / "logo" / "logo.png"
FONT_BOLD = ROOT / "assets" / "fonts" / "Almarai-ExtraBold.ttf"
FONT_REG = ROOT / "assets" / "fonts" / "Almarai-Bold.ttf"

W, H = 1024, 500
CREAM = (246, 234, 218)
INK = (29, 29, 27)
GOLD = (148, 121, 91)


def shape(text: str, font_path: Path) -> str:
    # Almarai has no isolated forms for alef and waw, so those letters
    # must stay as the base glyphs or waw is drawn as a bare stroke.
    reshaper = ArabicReshaper(configuration=config_for_true_type_font(str(font_path)))
    return get_display(reshaper.reshape(text))


def knock_out_cream(src: Image.Image) -> Image.Image:
    img = src.convert("RGBA")
    pixels = img.load()
    cr, cg, cb = CREAM
    for y in range(img.height):
        for x in range(img.width):
            r, g, b, a = pixels[x, y]
            dist = ((r - cr) ** 2 + (g - cg) ** 2 + (b - cb) ** 2) ** 0.5
            if dist < 22:
                alpha = 0
            elif dist < 48:
                alpha = int((dist - 22) / 26 * 255)
            else:
                alpha = a
            pixels[x, y] = (r, g, b, alpha)
    return img


def main() -> None:
    canvas = Image.new("RGB", (W, H), CREAM)
    draw = ImageDraw.Draw(canvas)

    # Soft gold frame, kept inside the store-listing safe area.
    inset = 18
    draw.rectangle((inset, inset, W - inset - 1, H - inset - 1), outline=GOLD, width=2)
    draw.rectangle(
        (inset + 6, inset + 6, W - inset - 7, H - inset - 7),
        outline=(210, 186, 150),
        width=1,
    )

    mark = knock_out_cream(Image.open(LOGO))
    bbox = mark.getbbox()
    mark = mark.crop(bbox)
    target_h = 400
    target_w = round(mark.width * (target_h / mark.height))
    mark = mark.resize((target_w, target_h), Image.Resampling.LANCZOS)

    title_font = ImageFont.truetype(str(FONT_BOLD), 92)
    sub_font = ImageFont.truetype(str(FONT_REG), 32)
    title = shape("اغتنم", FONT_BOLD)
    subtitle = shape("اغتنم وقتك", FONT_REG)

    title_box = draw.textbbox((0, 0), title, font=title_font)
    sub_box = draw.textbbox((0, 0), subtitle, font=sub_font)
    title_w = title_box[2] - title_box[0]
    sub_w = sub_box[2] - sub_box[0]

    gap = 48
    group_w = target_w + gap + max(title_w, sub_w)
    group_x = (W - group_w) // 2
    text_right = group_x + max(title_w, sub_w)
    mark_x = text_right + gap
    mark_y = (H - target_h) // 2

    shadow = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    shadow.paste(mark, (mark_x, mark_y + 6), mark)
    alpha = shadow.getchannel("A").point(lambda p: int(p * 0.16))
    shadow.putalpha(alpha)
    shadow = shadow.filter(ImageFilter.GaussianBlur(8))
    canvas.paste(Image.alpha_composite(canvas.convert("RGBA"), shadow).convert("RGB"))
    canvas.paste(mark, (mark_x, mark_y), mark)

    draw = ImageDraw.Draw(canvas)
    block_h = (title_box[3] - title_box[1]) + 22 + (sub_box[3] - sub_box[1])
    text_top = (H - block_h) // 2 - 6

    draw.text(
        (text_right, text_top),
        title,
        font=title_font,
        fill=INK,
        anchor="ra",
    )

    rule_y = text_top + (title_box[3] - title_box[1]) + 8
    rule_w = 72
    draw.line(
        (text_right - rule_w, rule_y, text_right, rule_y),
        fill=GOLD,
        width=3,
    )

    draw.text(
        (text_right, rule_y + 16),
        subtitle,
        font=sub_font,
        fill=GOLD,
        anchor="ra",
    )

    canvas.save(OUT, "PNG", optimize=True)
    print(f"saved {OUT} {canvas.size} {OUT.stat().st_size} bytes")


if __name__ == "__main__":
    main()
