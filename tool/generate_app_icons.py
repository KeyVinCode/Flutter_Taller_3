"""Genera los iconos de la aplicación a partir de un diseño vectorial simple.

Uso:
    python tool/generate_app_icons.py

El diseño representa una agenda: una página de calendario con anillos,
filas de tareas y una marca de completado. No requiere dependencias fuera de
Pillow y mantiene un único origen visual para Android, Web y PWA.
"""

from pathlib import Path

from PIL import Image, ImageDraw


ROOT = Path(__file__).resolve().parents[1]
BASE_SIZE = 1024
SUPERSAMPLE = 4

INDIGO_TOP = (57, 73, 171)       # AppColors.primary (#3949AB)
INDIGO_BOTTOM = (40, 53, 147)    # #283593
INDIGO_HEADER = (92, 107, 192)   # #5C6BC0
WHITE = (255, 255, 255, 255)
PAGE_SHADOW = (16, 24, 64, 55)
RING = (197, 202, 233, 255)      # #C5CAE9
LINE = (225, 226, 234, 255)      # AppColors.border (#E1E2EA)
ORANGE = (255, 179, 0, 255)      # #FFB300
PINK = (216, 27, 96, 255)        # #D81B60
TEAL = (0, 137, 123, 255)        # #00897B
GREEN = (46, 125, 50, 255)       # AppColors.success (#2E7D32)


def _gradient(size: int) -> Image.Image:
    image = Image.new("RGBA", (size, size))
    draw = ImageDraw.Draw(image)
    for y in range(size):
        t = y / max(size - 1, 1)
        color = tuple(
            round(start + (end - start) * t)
            for start, end in zip(INDIGO_TOP, INDIGO_BOTTOM)
        )
        draw.line([(0, y), (size, y)], fill=(*color, 255))
    return image


def _box(size: int, values: tuple[float, float, float, float]) -> tuple[int, int, int, int]:
    scale = size / BASE_SIZE
    return tuple(round(value * scale) for value in values)


def _width(size: int, value: float) -> int:
    return max(1, round(value * size / BASE_SIZE))


def _draw_glyph(image: Image.Image, size: int, adaptive: bool = False) -> None:
    """Dibuja la agenda; en modo adaptive no incluye fondo."""
    draw = ImageDraw.Draw(image, "RGBA")

    if adaptive:
        page = (250, 286, 774, 778)
        shadow = (250, 302, 774, 794)
        header = (250, 286, 774, 454)
        ring_x = (350, 512, 674)
        ring_top, ring_bottom = 232, 330
        rows = ((500, 560), (590, 650), (680, 740))
        bullet_x = 326
        line_x = (408, 704)
        badge_center = (716, 716)
        badge_radius = 78
        check = ((672, 716), (700, 744), (760, 674))
    else:
        page = (168, 204, 844, 834)
        shadow = (168, 222, 844, 852)
        header = (168, 204, 844, 420)
        ring_x = (300, 512, 724)
        ring_top, ring_bottom = 142, 272
        rows = ((500, 596), (620, 716), (740, 836))
        bullet_x = 250
        line_x = (330, 744)
        badge_center = (756, 756)
        badge_radius = 96
        check = ((706, 756), (740, 790), (810, 710))

    page_box = _box(size, page)
    shadow_box = _box(size, shadow)
    radius = _width(size, 82)

    draw.rounded_rectangle(
        shadow_box,
        radius=radius,
        fill=PAGE_SHADOW,
    )
    draw.rounded_rectangle(
        page_box,
        radius=radius,
        fill=WHITE,
    )

    header_box = _box(size, header)
    draw.rounded_rectangle(
        header_box,
        radius=radius,
        fill=INDIGO_HEADER,
    )
    # El encabezado tiene las esquinas superiores redondeadas y las inferiores rectas.
    header_bottom = header[3]
    draw.rectangle(
        _box(size, (header[0], header_bottom - 84, header[2], header_bottom)),
        fill=INDIGO_HEADER,
    )

    ring_radius = _width(size, 21)
    for x in ring_x:
        draw.rounded_rectangle(
            _box(size, (x - 21, ring_top, x + 21, ring_bottom)),
            radius=ring_radius,
            fill=RING,
        )

    row_colors = (ORANGE, PINK, TEAL)
    for (row_y, row_bottom), color in zip(rows, row_colors):
        draw.rounded_rectangle(
            _box(size, (bullet_x, row_y, bullet_x + 46, row_y + 46)),
            radius=_width(size, 12),
            fill=color,
        )
        draw.rounded_rectangle(
            _box(size, (line_x[0], row_y + 9, line_x[1], row_bottom - 20)),
            radius=_width(size, 11),
            fill=LINE,
        )

    center = _box(size, (*badge_center, *badge_center))
    badge_radius_px = _width(size, badge_radius)
    draw.ellipse(
        (
            center[0] - badge_radius_px,
            center[1] - badge_radius_px,
            center[2] + badge_radius_px,
            center[3] + badge_radius_px,
        ),
        fill=GREEN,
    )
    draw.line(
        [_box(size, (*point, *point))[:2] for point in check],
        fill=WHITE,
        width=_width(size, 28),
        joint="curve",
    )


def render_legacy(size: int) -> Image.Image:
    """Icono clásico: fondo completo + agenda."""
    working = _gradient(size * SUPERSAMPLE)
    _draw_glyph(working, size * SUPERSAMPLE)
    return working.resize((size, size), Image.Resampling.LANCZOS)


def render_foreground(size: int) -> Image.Image:
    """Capa frontal para adaptive icons; sin fondo."""
    working = Image.new("RGBA", (size * SUPERSAMPLE, size * SUPERSAMPLE), (0, 0, 0, 0))
    _draw_glyph(working, size * SUPERSAMPLE, adaptive=True)
    return working.resize((size, size), Image.Resampling.LANCZOS)


def render_maskable(size: int) -> Image.Image:
    """Icono maskable: fondo completo y contenido dentro de la zona segura."""
    working = _gradient(size * SUPERSAMPLE)
    _draw_glyph(working, size * SUPERSAMPLE, adaptive=True)
    return working.resize((size, size), Image.Resampling.LANCZOS)


def main() -> None:
    outputs: list[tuple[Path, int, str]] = [
        (ROOT / "assets" / "icon" / "app_icon.png", 1024, "legacy"),
        (ROOT / "android/app/src/main/res/mipmap-mdpi/ic_launcher.png", 48, "legacy"),
        (ROOT / "android/app/src/main/res/mipmap-hdpi/ic_launcher.png", 72, "legacy"),
        (ROOT / "android/app/src/main/res/mipmap-xhdpi/ic_launcher.png", 96, "legacy"),
        (ROOT / "android/app/src/main/res/mipmap-xxhdpi/ic_launcher.png", 144, "legacy"),
        (ROOT / "android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png", 192, "legacy"),
        (ROOT / "android/app/src/main/res/drawable-mdpi/ic_launcher_foreground.png", 108, "foreground"),
        (ROOT / "android/app/src/main/res/drawable-hdpi/ic_launcher_foreground.png", 162, "foreground"),
        (ROOT / "android/app/src/main/res/drawable-xhdpi/ic_launcher_foreground.png", 216, "foreground"),
        (ROOT / "android/app/src/main/res/drawable-xxhdpi/ic_launcher_foreground.png", 324, "foreground"),
        (ROOT / "android/app/src/main/res/drawable-xxxhdpi/ic_launcher_foreground.png", 432, "foreground"),
        (ROOT / "web/icons/Icon-192.png", 192, "legacy"),
        (ROOT / "web/icons/Icon-512.png", 512, "legacy"),
        (ROOT / "web/icons/Icon-maskable-192.png", 192, "maskable"),
        (ROOT / "web/icons/Icon-maskable-512.png", 512, "maskable"),
        (ROOT / "web/favicon.png", 32, "legacy"),
    ]

    for path, size, mode in outputs:
        path.parent.mkdir(parents=True, exist_ok=True)
        image = {
            "legacy": render_legacy,
            "foreground": render_foreground,
            "maskable": render_maskable,
        }[mode](size)
        image.save(path, "PNG", optimize=True)
        print(f"{path.relative_to(ROOT)}: {size}x{size} ({mode})")


if __name__ == "__main__":
    main()
