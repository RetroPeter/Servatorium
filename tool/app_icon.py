"""Erzeugt das App-Symbol (Entwurf L11 „Gehäuse“) für Android und iOS aus einer Zeichnung.

Aufruf im Projektordner: python3 tool/app_icon.py   (braucht rsvg-convert und Pillow)
"""

import io
import subprocess
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
GROUND, CASE, TRAY, FRAME, LED = '#0E1113', '#1A1F23', '#2A3137', '#47515A', '#4FD6A0'


def drawing(mono: bool = False) -> str:
    """Gehäuse mit drei Trägern auf 100 × 100. Einfarbig nur Umrisse, für Androids Themen-Symbole."""
    fill = (lambda c: 'none') if mono else (lambda c: c)
    line = '#FFFFFF' if mono else FRAME
    dot = '#FFFFFF' if mono else LED

    def tray(y: int) -> str:
        return (
            f'<rect x="23" y="{y}" width="54" height="13" rx="3" fill="{fill(TRAY)}" stroke="{line}" stroke-width="1.5"/>'
            f'<circle cx="31" cy="{y + 6.5}" r="2.6" fill="{dot}"/>'
            f'<circle cx="68" cy="{y + 6.5}" r="3" fill="none" stroke="{line}" stroke-width="1.5"/>'
        )

    return (
        f'<rect x="16" y="14" width="68" height="70" rx="10" fill="{fill(CASE)}" stroke="{line}" stroke-width="3"/>'
        f'<circle cx="25" cy="22" r="2" fill="{dot}"/>'
        + ('' if mono else f'<circle cx="32" cy="22" r="2" fill="{TRAY}"/>')
        + tray(29) + tray(46) + tray(63)
        + f'<rect x="24" y="84" width="12" height="4" rx="1.5" fill="{line}"/>'
        f'<rect x="64" y="84" width="12" height="4" rx="1.5" fill="{line}"/>'
    )


def svg(body: str, view: str = '0 0 100 100', ground: str | None = GROUND, radius: float = 0) -> str:
    back = f'<rect x="-50" y="-50" width="200" height="200" fill="{ground}"/>' if ground else ''
    clip = f'<clipPath id="r"><rect width="100" height="100" rx="{radius}"/></clipPath>' if radius else ''
    group = ' clip-path="url(#r)"' if radius else ''
    return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="{view}"><defs>{clip}</defs><g{group}>{back}{body}</g></svg>'


def render(source: str, size: int, path: Path, opaque: bool = False) -> None:
    png = subprocess.run(
        ['rsvg-convert', '-w', str(size), '-h', str(size)], input=source.encode(), capture_output=True, check=True
    ).stdout
    image = Image.open(io.BytesIO(png))
    # iOS lehnt Symbole mit Transparenz ab
    (image.convert('RGB') if opaque else image).save(path)


def main() -> None:
    res = ROOT / 'android/app/src/main/res'
    # Ältere Android-Fassungen: fertiges Symbol mit runden Ecken
    for folder, px in {'mdpi': 48, 'hdpi': 72, 'xhdpi': 96, 'xxhdpi': 144, 'xxxhdpi': 192}.items():
        out = res / f'mipmap-{folder}'
        render(svg(drawing(), radius=22), px, out / 'ic_launcher.png')
        # Ab Android 8 legt das System die Form selbst fest: Vordergrund ohne Hintergrund, in der sicheren
        # Mitte (66 von 108 dp), dazu die einfarbige Fassung für Themen-Symbole ab Android 13
        render(svg(drawing(), '-11 -10 122 122', None), px * 9 // 4, out / 'ic_launcher_foreground.png')
        render(svg(drawing(mono=True), '-11 -10 122 122', None), px * 9 // 4, out / 'ic_launcher_monochrome.png')
    (res / 'mipmap-anydpi-v26').mkdir(exist_ok=True)
    (res / 'mipmap-anydpi-v26/ic_launcher.xml').write_text(
        '<?xml version="1.0" encoding="utf-8"?>\n'
        '<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">\n'
        '    <background android:drawable="@color/ic_launcher_background"/>\n'
        '    <foreground android:drawable="@mipmap/ic_launcher_foreground"/>\n'
        '    <monochrome android:drawable="@mipmap/ic_launcher_monochrome"/>\n'
        '</adaptive-icon>\n'
    )
    (res / 'values/ic_launcher_background.xml').write_text(
        '<?xml version="1.0" encoding="utf-8"?>\n'
        f'<resources>\n    <color name="ic_launcher_background">{GROUND}</color>\n</resources>\n'
    )
    # Für die Anmeldeseite der App; die Ecken rundet die App selbst
    (ROOT / 'assets/icon').mkdir(exist_ok=True)
    render(svg(drawing()), 264, ROOT / 'assets/icon/app_icon.png', opaque=True)
    # iOS: volle Fläche, das System rundet die Ecken selbst
    icons = ROOT / 'ios/Runner/Assets.xcassets/AppIcon.appiconset'
    for file in icons.glob('Icon-App-*.png'):
        size, scale = file.stem.removeprefix('Icon-App-').split('@')
        render(svg(drawing()), round(float(size.split('x')[0]) * int(scale[0])), file, opaque=True)


if __name__ == '__main__':
    main()
