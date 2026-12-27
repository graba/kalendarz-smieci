#!/usr/bin/env python3
"""Generuje obrazki 600x800 (skala szarości) dla Kindle'a 8. gen na lodówce.

Dla każdego dnia D powstaje kindle/D.png: najbliższy odbiór od D+1 wzwyż
(„JUTRO …” na czarnym tle, gdy to D+1) i lista kolejnych terminów.
kindle/brak.png wyświetla się, gdy dla danego dnia nie ma obrazka
(np. czekamy na nowy harmonogram gminy).

Użycie: python3 render_kindle.py
"""
import json
import os
import shutil
from collections import defaultdict
from datetime import date, timedelta

from PIL import Image, ImageDraw, ImageFont

W, H = 600, 800
M = 32  # margines
OUT = "kindle"

DNI = ["poniedziałek", "wtorek", "środa", "czwartek", "piątek", "sobota", "niedziela"]
DNI_KR = ["pn", "wt", "śr", "cz", "pt", "sb", "nd"]

FONT_DIRS = ["/usr/share/fonts/truetype/liberation", "/usr/share/fonts/truetype/dejavu"]


def font(names, size):
    for d in FONT_DIRS:
        for n in names:
            p = os.path.join(d, n)
            if os.path.exists(p):
                return ImageFont.truetype(p, size)
    return ImageFont.load_default()


REG = ["LiberationSans-Regular.ttf", "DejaVuSans.ttf"]
BOLD = ["LiberationSans-Bold.ttf", "DejaVuSans-Bold.ttf"]


def wrap(draw, text, fnt, width):
    words, lines, cur = text.split(), [], ""
    for w in words:
        t = (cur + " " + w).strip()
        if draw.textlength(t, font=fnt) <= width:
            cur = t
        else:
            if cur:
                lines.append(cur)
            cur = w
    if cur:
        lines.append(cur)
    return lines


def fit_lines(draw, text, sizes, width, max_lines):
    """Największa czcionka, przy której tekst mieści się w max_lines liniach."""
    for s in sizes:
        f = font(BOLD, s)
        lines = wrap(draw, text, f, width)
        if len(lines) <= max_lines:
            return f, lines
    f = font(BOLD, sizes[-1])
    return f, wrap(draw, text, f, width)[:max_lines]


def ddmm(d):
    return f"{d.day}.{d.month:02d}"


def render_day(today, days, okres):
    img = Image.new("L", (W, H), 255)
    dr = ImageDraw.Draw(img)
    y = M

    dr.text((M, y), "ODBIÓR ŚMIECI", font=font(BOLD, 22), fill=0)
    stamp = f"{DNI_KR[today.weekday()]} {ddmm(today)}"
    f = font(REG, 22)
    dr.text((W - M - dr.textlength(stamp, font=f), y), stamp, font=f, fill=0)
    y += 44

    upcoming = [d for d in sorted(days) if d > today]
    first = upcoming[0]
    tomorrow = first == today + timedelta(1)
    fr = ", ".join(days[first])

    if tomorrow:
        when = f"JUTRO · {DNI[first.weekday()]} {ddmm(first)}"
        hint = "Wystaw dziś wieczorem"
    else:
        n = (first - today).days
        when = f"{DNI[first.weekday()].upper()} {ddmm(first)} · za {n} dni"
        hint = None

    # ramka z najbliższym odbiorem
    pad = 22
    fw, lines = fit_lines(dr, fr, [64, 56, 48, 42, 36], W - 2 * M - 2 * pad, 3)
    line_h = int(fw.size * 1.15)
    f_when, f_hint, f_lab = font(BOLD, 26), font(REG, 24), font(REG, 18)
    label = None if tomorrow else "NASTĘPNY ODBIÓR"
    box_h = pad + (26 if label else 0) + 44 + line_h * len(lines) + (40 if hint else 0) + pad
    bg, fg = (0, 255) if tomorrow else (255, 0)
    dr.rectangle([M, y, W - M, y + box_h], fill=bg, outline=0, width=5)
    ty = y + pad
    if label:
        dr.text((M + pad, ty), label, font=f_lab, fill=fg)
        ty += 26
    dr.text((M + pad, ty), when, font=f_when, fill=fg)
    ty += 44
    for ln in lines:
        dr.text((M + pad, ty), ln, font=fw, fill=fg)
        ty += line_h
    if hint:
        dr.text((M + pad, ty + 6), hint, font=f_hint, fill=fg)
    y += box_h + 30

    # kolejne terminy
    dr.text((M, y), "POTEM", font=font(BOLD, 20), fill=0)
    y += 32
    f_d, f_f = font(REG, 26), font(BOLD, 26)
    col = M + 130
    for d in upcoming[1:]:
        flines = wrap(dr, ", ".join(days[d]), f_f, W - M - col)
        row_h = 36 * len(flines) + 14
        if y + row_h > H - 60:
            break
        dr.line([M, y, W - M, y], fill=0, width=2)
        y += 10
        dr.text((M, y), f"{DNI_KR[d.weekday()]} {ddmm(d)}", font=f_d, fill=0)
        for i, ln in enumerate(flines):
            dr.text((col, y + 36 * i), ln, font=f_f, fill=0)
        y += row_h - 10
    dr.line([M, y, W - M, y], fill=0, width=2)

    foot = f"Harmonogram {okres} · odbiór od 6:30"
    dr.text((M, H - M - 18), foot, font=font(REG, 16), fill=0)
    return img


def render_brak(okres):
    img = Image.new("L", (W, H), 255)
    dr = ImageDraw.Draw(img)
    dr.text((M, M), "ODBIÓR ŚMIECI", font=font(BOLD, 22), fill=0)
    y = 260
    for ln in ["Brak kolejnych", "terminów"]:
        f = font(BOLD, 52)
        dr.text(((W - dr.textlength(ln, font=f)) / 2, y), ln, font=f, fill=0)
        y += 64
    y += 30
    for ln in wrap(dr, "Czekam na nowy harmonogram gminy. Ekran zaktualizuje się sam, gdy tylko się pojawi.", font(REG, 26), W - 2 * M):
        f = font(REG, 26)
        dr.text(((W - dr.textlength(ln, font=f)) / 2, y), ln, font=f, fill=0)
        y += 36
    dr.text((M, H - M - 18), f"Ostatni harmonogram: {okres}", font=font(REG, 16), fill=0)
    return img


def main():
    d = json.load(open("harmonogram.json", encoding="utf-8"))
    days = defaultdict(list)
    for frakcja, daty in d["terminy"].items():
        for s in daty:
            days[date.fromisoformat(s)].append(frakcja)
    okres = d.get("okres", "")

    shutil.rmtree(OUT, ignore_errors=True)
    os.makedirs(OUT)
    last = max(days)
    start = max(min(days) - timedelta(1), date.today() - timedelta(3))
    n = 0
    cur = start
    while cur < last:
        render_day(cur, days, okres).save(os.path.join(OUT, f"{cur.isoformat()}.png"))
        cur += timedelta(1)
        n += 1
    render_brak(okres).save(os.path.join(OUT, "brak.png"))
    print(f"{n} obrazków dziennych + brak.png -> {OUT}/")


if __name__ == "__main__":
    main()
