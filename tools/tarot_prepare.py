#!/usr/bin/env python3
"""Chuan hoa anh tarot thanh bo bai trong assets/.

Input : thu muc raw (anh goc), VD G:\\_KIEMDINH\\<ngay>\\<goi>\\raw
Output: assets/tarot/decks/<deck_id>/ (cards/*.webp + back.webp + manifest.json)

Chay:
    python tools/tarot_prepare.py --raw <thu-muc-raw> --deck-id rws_1910 \
        --ten "Rider-Waite 1910" --tac-gia "Pamela Colman Smith" \
        --nguon "Wikimedia Commons" --license "Public domain" \
        --width 480 --height 822 --quality 68

Chi can ffmpeg (khong can Pillow). Khong chay file trong G:\\_KIEMDINH truc khi
da co !VERIFIED.txt.
"""
from __future__ import annotations

import argparse
import json
import os
import shutil
import subprocess
import sys

# 78 la: index -> (ten tieng Viet, ten file goc trong thu muc raw)
MAJOR = [
    ("Người Ngốc", "00_The_Fool"),
    ("Nhà Ảo Ranh", "01_The_Magician"),
    ("Nữ Thần Tốc Cao", "02_The_High_Priestess"),
    ("Hoàng Hậu", "03_The_Empress"),
    ("Hoàng Đế", "04_The_Emperor"),
    ("Giáo Sư", "05_The_Hierophant"),
    ("Tình Nhân", "06_The_Lovers"),
    ("Xe Xa", "07_The_Chariot"),
    ("Sức Mạnh", "08_Strength"),
    ("Ẩn Sĩ", "09_The_Hermit"),
    ("Bánh Xe Xa Số", "10_Wheel_of_Fortune"),
    ("Công Lý", "11_Justice"),
    ("Kẻ Treo", "12_The_Hanged_Man"),
    ("Tử Thần", "13_Death"),
    ("Kẻ Kiểm Hãn", "14_Temperance"),
    ("Ma Quỷ", "15_The_Devil"),
    ("Tháp", "16_The_Tower"),
    ("Sao", "17_The_Star"),
    ("Trăng", "18_The_Moon"),
    ("Mặt Trời", "19_The_Sun"),
    ("Tòa Xét", "20_Judgement"),
    ("Thế Giới", "21_The_World"),
]

SUITS = [
    ("Gậy", "Wands"),
    ("Chén", "Cups"),
    ("Kiếm", "Swords"),
    ("Đồng Tiền", "Pentacles"),
]

# ten file goc theo bo (RWS Tarot 1910 tren Commons): "<Suit>_01_(Ace).png", "<Suit>_02.png", ...
SLUG_VI = {
    "Ace": "ace", "02": "hai", "03": "ba", "04": "bon", "05": "nam",
    "06": "sau", "07": "bay", "08": "tam", "09": "chin", "10": "muoi",
    "11": "ba", "12": "hiep_si", "13": "nu_hoang", "14": "vua",
}

NUMBER_WORDS = {
    1: "Ace", 2: "02", 3: "03", 4: "04", 5: "05", 6: "06", 7: "07",
    8: "08", 9: "09", 10: "10", 11: "11", 12: "12", 13: "13", 14: "14",
}

# hau to trong ten file goc (RWS Tarot 1910 tren Commons)
RAW_SUFFIX = {
    1: "_(Ace)",
    11: "_(Page)",
    12: "_(Knight)",
    13: "_(Queen)",
    14: "_(King)",
}

VI_NUM = {
    1: "Át", 2: "Hai", 3: "Ba", 4: "Bốn", 5: "Năm", 6: "Sáu", 7: "Bảy",
    8: "Tám", 9: "Chín", 10: "Mười", 11: "Bà", 12: "Hiệp Sĩ",
    13: "Nữ Hoàng", 14: "Vua",
}

MAJOR_SLUG = [
    "the_fool", "the_magician", "the_high_priestess", "the_empress",
    "the_emperor", "the_hierophant", "the_lovers", "the_chariot",
    "strength", "the_hermit", "wheel_of_fortune", "justice",
    "the_hanged_man", "death", "temperance", "the_devil", "the_tower",
    "the_star", "the_moon", "the_sun", "judgement", "the_world",
]


def raw_suffix(n: int) -> str:
    return RAW_SUFFIX.get(n, "")


def build_card_list() -> list[dict]:
    """Danh sach 78 la theo thu tu id 0-77, kem ten file raw + ten tieng Viet."""
    cards: list[dict] = []
    for i, (vi, raw) in enumerate(MAJOR):
        cards.append({
            "id": i,
            "ten": vi,
            "nhom": "Trọng",
            "raw": raw + ".png",
            "slug": MAJOR_SLUG[i],
        })
    idx = 22
    for suit_vi, suit_en in SUITS:
        for n in range(1, 15):
            word = NUMBER_WORDS[n]
            raw = "%s_%02d%s" % (suit_en, n, raw_suffix(n))
            cards.append({
                "id": idx,
                "ten": "%s %s" % (suit_vi, VI_NUM[n]),
                "nhom": suit_vi.lower(),
                "raw": raw + ".png",
                "slug": "%s_%s" % (suit_en.lower(), SLUG_VI[word]),
            })
            idx += 1
    return cards


def ffmpeg_convert(src: str, dst: str, w: int, h: int, quality: int) -> None:
    """Resize + crop (khong meo) + xuat WebP."""
    vf = (
        "scale=%d:%d:force_original_aspect_ratio=increase,"
        "crop=%d:%d" % (w, h, w, h)
    )
    cmd = [
        "ffmpeg", "-y", "-loglevel", "error",
        "-i", src,
        "-vf", vf,
        "-c:v", "libwebp", "-quality", str(quality),
        "-compression_level", "6",
        dst,
    ]
    res = subprocess.run(cmd, capture_output=True, text=True)
    if res.returncode != 0:
        raise RuntimeError("ffmpeg that bai cho %s: %s" % (src, res.stderr[:300]))


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--raw", required=True, help="thu muc anh goc")
    ap.add_argument("--deck-id", required=True)
    ap.add_argument("--ten", required=True)
    ap.add_argument("--tac-gia", default="")
    ap.add_argument("--nguon", default="")
    ap.add_argument("--license", default="")
    ap.add_argument("--tieu-le", default="")
    ap.add_argument("--width", type=int, default=480)
    ap.add_argument("--height", type=int, default=822)
    ap.add_argument("--quality", type=int, default=68)
    ap.add_argument("--out", default="assets/tarot/decks")
    ap.add_argument("--back", default="back_grimaud_1898.jpg",
                    help="ten file anh lung trong thu muc raw")
    ap.add_argument("--allow-unverified", action="store_true",
                    help="bo qua kiem tra !VERIFIED.txt (chi dung khi bien lai da seal)")
    args = ap.parse_args()

    raw = os.path.abspath(args.raw)
    if not os.path.isdir(raw):
        print("Khong tim thay thu muc raw: %s" % raw, file=sys.stderr)
        return 2

    # deck-id va --out phai la duong dan don: khong cho phep ".." hay dau tach
    # de script khong ghi ra ngoai thu muc dich.
    deck_id = args.deck_id.strip()
    if not deck_id or "/" in deck_id or "\\" in deck_id or deck_id in (".", ".."):
        print("deck-id khong hop le: %r" % args.deck_id, file=sys.stderr)
        return 2
    if ".." in args.out:
        print("--out khong hop le: %r" % args.out, file=sys.stderr)
        return 2
    # Ten file anh lung phai nam trong thu muc raw, khong duoc escape ra ngoai.
    if os.path.isabs(args.back) or ".." in args.back.split("/"):
        print("--back khong hop le: %r" % args.back, file=sys.stderr)
        return 2

    # Kiem tra seal: thu muc cha co !VERIFIED.txt o cap cha thi khong duoc dung.
    parent = os.path.dirname(raw)
    seal = os.path.join(parent, "!VERIFIED.txt")
    if not args.allow_unverified and not os.path.exists(seal):
        print("THIEU SEAL: khong thay %s" % seal, file=sys.stderr)
        print("Chi duoc dung anh da qua kiem dinh.", file=sys.stderr)
        return 3

    # Bao ham: moi duong dan ghi ra phai nam trong thu muc dich.
    out_root = os.path.abspath(args.out)
    out_dir = os.path.join(out_root, deck_id)
    out_root_real = os.path.realpath(out_root)
    out_dir_real = os.path.realpath(out_dir)
    if os.path.commonpath([out_root_real, out_dir_real]) != out_root_real:
        print("Thu muc dich nam ngoai %s — tu cho lai." % out_root, file=sys.stderr)
        return 2
    cards_dir = os.path.join(out_dir_real, "cards")
    if os.path.isdir(cards_dir):
        shutil.rmtree(cards_dir)
    os.makedirs(cards_dir, exist_ok=True)

    cards = build_card_list()
    entries = []
    missing = []
    for c in cards:
        src = os.path.join(raw, c["raw"])
        if not os.path.exists(src):
            missing.append(c["raw"])
            continue
        fname = "%02d_%s.webp" % (c["id"], c["slug"])
        dst = os.path.join(cards_dir, fname)
        ffmpeg_convert(src, dst, args.width, args.height, args.quality)
        entries.append({
            "id": c["id"],
            "ten": c["ten"],
            "nhom": c["nhom"],
            "file": "cards/" + fname,
        })

    # Anh lung
    back_src = os.path.join(raw, args.back)
    back_dst = os.path.join(out_dir_real, "back.webp")
    if os.path.exists(back_src):
        ffmpeg_convert(back_src, back_dst, args.width, args.height, args.quality)
    else:
        print("Khong tim thay anh lung: %s" % back_src, file=sys.stderr)
        return 4

    manifest = {
        "id": deck_id,
        "ten": args.ten,
        "tacGia": args.tac_gia,
        "nguon": args.nguon,
        "license": args.license,
        "tieuLe": args.tieu_le,
        "anhLung": "back.webp",
        "kichThuoc": {"rong": args.width, "cao": args.height},
        "la": entries,
    }
    mpath = os.path.join(out_dir_real, "manifest.json")
    if os.path.commonpath([out_root_real, os.path.realpath(mpath)]) != out_root_real:
        print("manifest.json nam ngoai thu muc dich.", file=sys.stderr)
        return 2
    with open(mpath, "w", encoding="utf-8") as f:
        json.dump(manifest, f, ensure_ascii=False, indent=2)

    total = 0
    for root, _dirs, files in os.walk(out_dir_real):
        for fn in files:
            p = os.path.join(root, fn)
            if os.path.islink(p):
                continue  # symlink có thể trỏ ra ngoài out_dir — bỏ qua
            total += os.path.getsize(p)

    print("Bo bai: %s" % args.deck_id)
    print("  la:      %d / 78" % len(entries))
    print("  kich thuoc: %dx%d  WebP q%d" % (args.width, args.height, args.quality))
    print("  tong dung luong: %.2f MB" % (total / 1048576))
    print("  output: %s" % out_dir)
    if missing:
        print("  THIEU %d file: %s" % (len(missing), ", ".join(missing[:10])))
        return 5
    return 0


if __name__ == "__main__":
    sys.exit(main())
