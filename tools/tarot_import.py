#!/usr/bin/env python3
"""Chuyển gói bài "Tarot Việt" (Thái Dương) sang schema app Tinh Quẻ.

Nguồn : C:/Users/Admin/Desktop/bài tarot/tarot-viet-app-nhe/
Đích  : assets/tarot/decks/thai_duong/

Sinh ra:
  manifest.json  — schema app (id số 0..77, kichThuoc, la[])
  meanings.json  — nghĩa 78 lá theo bộ (id số)
  cards/*.webp   — 78 lá (copy từ bundle/)
  back.webp      — mặt lưng (copy từ bundle/00-mat-sau.webp)

Chạy: python -I tools/tarot_import.py
"""

from __future__ import annotations

import json
import shutil
import sys
from pathlib import Path

SRC = Path(r"C:\Users\Admin\Desktop\bài tarot\tarot-viet-app-nhe")
MEANING_SRC = Path(
    r"C:\Users\Admin\Desktop\bài tarot\y-nghia-tarot-viet\y-nghia-tarot-viet.json"
)
DEST = Path(__file__).resolve().parent.parent / "assets" / "tarot" / "decks" / "thai_duong"

DECK_ID = "thai_duong"
DECK_TEN = "Thái Dương"
DECK_TAC_GIA = "Tự thiết kế"
DECK_NGUON = "Bộ bài tự thiết kế của chủ nhân"
DECK_LICENSE = "Tự thiết kế"
DECK_TIEU_LE = (
    "Thái Dương — bộ Tarot Việt 78 lá, thiết kế riêng. "
    "Nghĩa lá kèm theo bộ, độc lập với bộ Rider–Waite."
)

# Thứ tự suit trong app: Gậy(22..35), Chén(36..49), Kiếm(50..63), Tiền(64..77)
SUIT_ORDER = ["wands", "cups", "swords", "pentacles"]
SUIT_VI = {"wands": "Gậy", "cups": "Chén", "swords": "Kiếm", "pentacles": "Đồng Tiền"}
RANK_VI = {
    1: "Át",
    2: "Hai",
    3: "Ba",
    4: "Bốn",
    5: "Năm",
    6: "Sáu",
    7: "Bảy",
    8: "Tám",
    9: "Chín",
    10: "Mười",
    11: "Tiểu Đồng",
    12: "Trang Sĩ",
    13: "Hoàng Hậu",
    14: "Quân Vương",
}


def numeric_id(card: dict) -> int:
    """Map id chuỗi của gói nguồn → id số 0..77 của app."""
    if card["arcana"] == "major":
        return int(card["number"])
    suit = card["suit"]
    if suit not in SUIT_ORDER:
        raise ValueError(f"suit lạ: {suit}")
    return 22 + SUIT_ORDER.index(suit) * 14 + (int(card["number"]) - 1)


def ten_hien_thi(card: dict) -> str:
    """Tên lá theo cách gọi của bộ Thái Dương (giữ đúng nguồn)."""
    return card["name_vi"]


def main() -> int:
    if not SRC.is_dir():
        print(f"LỖI: không thấy nguồn {SRC}", file=sys.stderr)
        return 2
    if not MEANING_SRC.is_file():
        print(f"LỖI: không thấy file nghĩa {MEANING_SRC}", file=sys.stderr)
        return 2

    deck = json.loads((SRC / "deck.json").read_text(encoding="utf-8"))
    meanings_raw = json.loads(MEANING_SRC.read_text(encoding="utf-8"))

    cards = deck["cards"]
    if len(cards) != 78:
        print(f"LỖI: nguồn có {len(cards)} lá, cần 78", file=sys.stderr)
        return 3

    # Nghĩa nguồn: id chuỗi → nghĩa
    meaning_by_id: dict[str, dict] = {c["id"]: c for c in meanings_raw["cards"]}
    if len(meaning_by_id) != 78:
        print(f"LỖI: file nghĩa có {len(meaning_by_id)} lá, cần 78", file=sys.stderr)
        return 3

    # Sắp theo id số để manifest ổn định 0..77
    cards_sorted = sorted(cards, key=numeric_id)
    ids = [numeric_id(c) for c in cards_sorted]
    if ids != list(range(78)):
        print(f"LỖI: id số không liên tục 0..77: {ids[:5]}…", file=sys.stderr)
        return 4

    dest_cards = DEST / "cards"
    dest_cards.mkdir(parents=True, exist_ok=True)

    la_entries = []
    meaning_entries = []
    for c in cards_sorted:
        nid = numeric_id(c)
        src_img = SRC / c["image"]["bundle"]
        if not src_img.is_file():
            print(f"LỖI: thiếu ảnh {src_img}", file=sys.stderr)
            return 5
        # Giữ tên file gốc (slug tiếng Việt không dấu) — ổn định, dễ đọc
        dest_name = src_img.name
        shutil.copyfile(src_img, dest_cards / dest_name)

        la_entries.append(
            {
                "id": nid,
                "ten": ten_hien_thi(c),
                "file": f"cards/{dest_name}",
            }
        )

        m = meaning_by_id.get(c["id"])
        if m is None:
            print(f"LỖI: thiếu nghĩa cho {c['id']}", file=sys.stderr)
            return 6
        meaning_entries.append(
            {
                "id": nid,
                "ten": ten_hien_thi(c),
                "nhom": "Trọng" if c["arcana"] == "major" else SUIT_VI[c["suit"]],
                "so": int(c["number"]),
                "tuKhoa": list(m.get("keywords_upright") or []),
                "tuKhoaNguoc": list(m.get("keywords_reversed") or []),
                "thuan": m.get("meaning_upright") or "",
                "nguoc": m.get("meaning_reversed") or "",
                "yDien": (m.get("advice") or "").strip(),
                "tinhYeu": (m.get("love") or "").strip(),
                "suNghiep": (m.get("career") or "").strip(),
            }
        )

    # Mặt lưng
    back_src = SRC / deck["card_back"]["image"]["bundle"]
    if not back_src.is_file():
        print(f"LỖI: thiếu ảnh lưng {back_src}", file=sys.stderr)
        return 7
    shutil.copyfile(back_src, DEST / "back.webp")

    manifest = {
        "id": DECK_ID,
        "ten": DECK_TEN,
        "tacGia": DECK_TAC_GIA,
        "nguon": DECK_NGUON,
        "license": DECK_LICENSE,
        "tieuLe": DECK_TIEU_LE,
        "anhLung": "back.webp",
        "kichThuoc": {"rong": 640, "cao": 960},
        "nghiaFile": "meanings.json",
        "la": la_entries,
    }
    (DEST / "manifest.json").write_text(
        json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
    )
    (DEST / "meanings.json").write_text(
        json.dumps({"deckId": DECK_ID, "la": meaning_entries}, ensure_ascii=False, indent=2)
        + "\n",
        encoding="utf-8",
    )

    total = sum((dest_cards / Path(e["file"]).name).stat().st_size for e in la_entries)
    total += (DEST / "back.webp").stat().st_size
    # Console Windows mặc định cp1252 → ép UTF-8 để in tiếng Việt không lỗi.
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8", errors="replace")
    print(f"OK: {len(la_entries)} lá + 1 mặt lưng → {DEST}")
    print(f"    dung lượng ảnh: {total / 1048576:.2f} MB")
    print(f"    manifest: {(DEST / 'manifest.json').stat().st_size} bytes")
    print(f"    meanings: {(DEST / 'meanings.json').stat().st_size} bytes")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
