"""テーマ紹介カード用の拡大画像を docs/themes/*.pdf から切り出す（pdftoppm が必要）．
使い方（パッケージのフォルダで）:  python3 docs/make_crops.py
"""
import subprocess, pathlib

DPI = 220
W, H = 841.89, 473.56          # スライドの大きさ（pt）
NAMES = ["default-theme", "BlackBoard", "Simple", "Tropical", "StateTV", "Psychedelic", "Island",
         "Snowfall", "Frost", "Holiday", "Hatch", "Scroll", "Clay", "Hiiro", "Meiji", "Showa",
         "Cyber", "Space", "Oshogatsu", "Chocolate", "Notebook", "Sakura", "Washi", "Terracotta", "Protest"]
# (ページ, x0, y0, x1, y1)：スライド上の割合
NUMBER = (3, .70, 0, 1, .24)
PROGRESS = (5, 0, .84, 1, 1)
SPECIAL = {
    "BlackBoard": {"progress": (5, 0, 0, 1, .13)},
    "Hatch": {"progress": (7, .70, 0, 1, .24)},
    "Showa": {"progress": (5, .62, .76, 1, 1)},
    "Hiiro": {"number": (3, .70, 0, 1, .2)},
    "Protest": {"progress": (7, 0, .74, 1, 1)},
}

root = pathlib.Path(__file__).parent
out = root / "showcase" / "crops"
out.mkdir(parents=True, exist_ok=True)
s = DPI / 72
for name in NAMES:
    for kind, spec in (("number", NUMBER), ("progress", PROGRESS)):
        page, x0, y0, x1, y1 = SPECIAL.get(name, {}).get(kind, spec)
        subprocess.run([
            "pdftoppm", "-png", "-singlefile", "-r", str(DPI), "-f", str(page), "-l", str(page),
            "-x", str(int(x0 * W * s)), "-y", str(int(y0 * H * s)),
            "-W", str(int((x1 - x0) * W * s)), "-H", str(int((y1 - y0) * H * s)),
            str(root / "themes" / f"{name}.pdf"), str(out / f"{name}-{kind}"),
        ], check=True)
print("ok")
