"""HR PT XYZ charts in the portfolio site's palette. Same data and headlines as the Power BI dashboard."""
import sys
from pathlib import Path
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib import font_manager as fm
from matplotlib.patches import FancyBboxPatch

FD = Path(__file__).parent / "fonts"  # Bricolage Grotesque Bold + IBM Plex Sans Regular/SemiBold (Google Fonts)
for f in ["Bric-Bold.ttf", "Plex-Reg.ttf", "Plex-Semi.ttf"]:
    fm.fontManager.addfont(str(FD / f))
DISPLAY, BODY, SEMI = "Bric Display", "Plex Body", "Plex Semi"

BG, PANEL, INK, MUTED = "#f2f4f3", "#fbfcfb", "#14212a", "#56656e"
RULE, ACCENT, MARK, BASE = "#cdd6d4", "#0d5868", "#8a5c12", "#c9d3d1"
plt.rcParams.update({"font.family": BODY, "text.color": INK, "axes.labelcolor": MUTED,
                     "xtick.color": MUTED, "ytick.color": INK, "font.size": 11})

A = [("Design", 26.7), ("Engineering - Frontend", 24.3), ("Product", 24.0), ("QA", 22.6), ("Security", 21.6),
     ("Marketing", 20.0), ("Operations", 20.0), ("IT Infrastructure", 18.5), ("Data & Analytics", 18.4), ("HR", 17.2),
     ("Customer Success", 16.0), ("Finance", 12.5), ("Engineering - Backend", 12.0), ("Sales", 11.9), ("Legal", 10.3)]
E = [("Data & Analytics", 2.78, 19.87), ("HR", 5.65, 22.63), ("Product", 7.22, 22.10), ("Design", 10.99, 28.99),
     ("Security", 11.69, 19.90), ("Finance", 13.09, 24.00), ("IT Infrastructure", 17.26, 18.11),
     ("Customer Success", 17.68, 27.11), ("QA", 18.30, 17.17), ("Sales", 19.66, 20.61), ("Legal", 20.54, 25.75),
     ("Marketing", 21.62, 17.41), ("Engineering - Backend", 24.65, 22.79), ("Engineering - Frontend", 24.90, 21.00),
     ("Operations", 31.78, 18.25)]
id_ = lambda v, d=1: f"{v:.{d}f}".replace(".", ",")


def clean(ax, keep_x=False):
    for s in ax.spines.values():
        s.set_visible(False)
    ax.set_facecolor(PANEL)
    ax.tick_params(length=0)
    if not keep_x:
        ax.set_xticks([])


def chart_a(ax):
    names, vals = [a[0] for a in A], [a[1] for a in A]
    y = range(len(A))
    ax.barh(y, vals, color=[ACCENT if i < 3 else BASE for i in y], height=0.68)
    ax.set_yticks(list(y), names, fontsize=11)
    ax.invert_yaxis()
    for i, v in enumerate(vals):
        ax.text(v + 0.4, i, id_(v), va="center", fontsize=10.5, color=INK if i < 3 else MUTED,
                fontfamily=SEMI if i < 3 else BODY,
                bbox=dict(boxstyle="square,pad=0.12", fc=PANEL, ec="none"), zorder=4)
    ax.axvline(18.1, color=MARK, lw=1.4, ls=(0, (4, 3)), zorder=0.5)
    ax.text(18.1, -0.95, "rata-rata 18,1%", color=MARK, fontsize=10.5, ha="center", fontfamily=SEMI)
    ax.set_xlim(0, 30)
    ax.set_ylim(len(A) - 0.5, -1.4)
    clean(ax)


def chart_e(ax):
    names = [e[0] for e in E]
    y = list(range(len(E)))
    h = 0.38
    ax.barh([i - h / 2 for i in y], [e[1] for e in E], height=h, color=ACCENT, label="Anggaran per orang")
    ax.barh([i + h / 2 for i in y], [e[2] for e in E], height=h, color=BASE, label="Gaji rata-rata")
    ax.set_yticks(y, names, fontsize=11)
    ax.invert_yaxis()
    for i, e in enumerate(E):
        ax.text(e[1] + 0.3, i - h / 2, id_(e[1]), va="center", fontsize=9.5, color=ACCENT, fontfamily=SEMI)
    ax.set_xlim(0, 35)
    ax.set_ylim(len(E) - 0.4, -1.7)
    ax.set_xticks([0, 10, 20, 30], ["0", "10 jt", "20 jt", "30 jt"], fontsize=10)
    ax.grid(axis="x", color=RULE, lw=0.6)
    ax.set_axisbelow(True)
    ax.legend(loc="upper right", ncol=2, frameon=False, fontsize=10.5,
              handlelength=1.1, handleheight=0.9, borderaxespad=0.2, columnspacing=1.6)
    clean(ax, keep_x=True)


def columns(ax, labels, vals, hi, d, top):
    x = range(len(vals))
    ax.bar(x, vals, color=[ACCENT if i == hi else BASE for i in x], width=0.58)
    for i, v in enumerate(vals):
        ax.text(i, v + top * 0.03, id_(v, d), ha="center", va="bottom", fontsize=15,
                fontfamily=DISPLAY, color=ACCENT if i == hi else MUTED)
    ax.set_xticks(list(x), labels, fontsize=11, color=INK)
    ax.set_ylim(0, top)
    ax.set_yticks([])
    clean(ax, keep_x=True)
    ax.spines["bottom"].set_visible(True)
    ax.spines["bottom"].set_color(RULE)


def chart_b(ax):
    columns(ax, ["Bertahan (274)", "Keluar (49)"], [45.6, 30.6], 1, 1, 56)


def chart_c(ax):
    columns(ax, ["Skor < 3 (26)", "Skor 3–4 (10)", "Skor ≥ 4 (20)"], [8.11, 8.69, 7.91], 2, 2, 10.5)


PANELS = {
    "a": ("Tim produk paling banyak kehilangan karyawan", "Exit rate per departemen (%)", chart_a),
    "e": ("Anggaran departemen tidak cocok dengan biaya gaji", "Anggaran per orang vs gaji rata-rata, per bulan (Rp)", chart_e),
    "b": ("Yang keluar bukan karyawan berkinerja rendah", "% karyawan dengan skor kinerja terakhir < 3", chart_b),
    "c": ("Skor tinggi tidak diikuti kenaikan gaji lebih besar", "Rata-rata kenaikan gaji pokok (%), tanpa 1 outlier", chart_c),
}


def panel(fig, key, x, y, w, h, pad_l):
    """Rounded card with headline + subtitle; chart axes inside. Coordinates in figure fraction."""
    fig.add_artist(FancyBboxPatch((x, y), w, h, boxstyle="round,pad=0,rounding_size=0.006",
                                  transform=fig.transFigure, fc=PANEL, ec=RULE, lw=0.8, zorder=-5))
    title, sub, fn = PANELS[key]
    fw, fh = fig.get_size_inches()
    px = 0.28 / fw
    fig.text(x + px, y + h - 0.32 / fh, title, fontfamily=DISPLAY, fontsize=17, va="top", color=INK)
    fig.text(x + px, y + h - 0.68 / fh, sub, fontsize=11.5, va="top", color=MUTED)
    ax = fig.add_axes([x + pad_l / fw, y + 0.35 / fh, w - pad_l / fw - 0.4 / fw, h - 1.35 / fh])
    fn(ax)
    return ax


def dashboard(out):
    fw, fh = 16, 11.2
    fig = plt.figure(figsize=(fw, fh), facecolor=BG)
    m, g = 0.3 / fw, 0.25 / fw
    cw = (1 - 2 * m - g) / 2
    fig.text(m, 1 - 0.3 / fh, "Analisis Turnover Karyawan PT XYZ", fontfamily=DISPLAY, fontsize=26, va="top")
    fig.text(m, 1 - 0.82 / fh, "Berdasarkan kinerja dan kenaikan gaji  ·  data HR sintetis NgulikData", fontsize=13,
             va="top", color=MUTED)
    top_y, top_h = 4.15 / fh, 5.75 / fh
    bot_y, bot_h = 0.62 / fh, 3.3 / fh
    panel(fig, "a", m, top_y, cw, top_h, 2.15)
    panel(fig, "e", m + cw + g, top_y, cw, top_h, 2.15)
    panel(fig, "b", m, bot_y, cw, bot_h, 0.4)
    panel(fig, "c", m + cw + g, bot_y, cw, bot_h, 0.4)
    fig.text(m, 0.22 / fh, "Exit rate = (resigned + terminated) / jumlah karyawan. Biaya gaji = gaji bulanan × 12. "
             "Grafik kenaikan gaji tanpa 1 outlier (PRF0214, gaji turun 20,3%).", fontsize=10, color=MUTED, va="center")
    fig.savefig(out, dpi=150, facecolor=BG)
    plt.close(fig)


def single(key, out):
    tall = key in ("a", "e")
    fw, fh = 8, (6.6 if tall else 4.2)
    fig = plt.figure(figsize=(fw, fh), facecolor=BG)
    m = 0.2
    panel(fig, key, m / fw, m / fh, 1 - 2 * m / fw, 1 - 2 * m / fh, 2.15 if tall else 0.4)
    fig.savefig(out, dpi=200, facecolor=BG)
    plt.close(fig)


if __name__ == "__main__":
    o = Path(sys.argv[1])
    o.mkdir(parents=True, exist_ok=True)
    dashboard(o / "dashboard.png")
    for k in "abce":
        single(k, o / f"chart_{k}.png")
    print("done", o)
