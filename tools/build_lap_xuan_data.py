#!/usr/bin/env python3
"""Sinh asset mốc Lập Xuân từ data_sources/nhatnguyet_moc_tiet_khi.csv.

Tiết khí kinh độ 315 = Lập Xuân. Mỗi năm 1 mốc (ngày + giờ/phút).
Output: assets/data/kinh_dich/lap_xuan_map.json  →  {"1900": "1900-02-04T12:52:00", ...}

KHÔNG network. Chỉ đọc file cục bộ đã seal.
"""
import csv
import json
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DS = os.path.join(ROOT, "data_sources")
CSV_TIET_KHI = os.path.join(DS, "nhatnguyet_moc_tiet_khi.csv")
OUT = os.path.join(ROOT, "assets", "data", "kinh_dich", "lap_xuan_map.json")

# Kinh độ tiết khí: Lập Xuân = 315.
KINH_DO_LAP_XUAN = "315"


def main() -> int:
    if not os.path.exists(CSV_TIET_KHI):
        print("MISSING: %s" % CSV_TIET_KHI, file=sys.stderr)
        return 1

    result = {}
    with open(CSV_TIET_KHI, encoding="utf-8-sig", newline="") as f:
        for row in csv.DictReader(f):
            if row["kinh_do"].strip() != KINH_DO_LAP_XUAN:
                continue
            nam = row["nam"].strip()
            ngay = row["ngay_bat_dau"].strip()
            gio = row["gio"].strip()
            phut = row["phut"].strip()
            # `phut` có thể âm (sai số múi giờ) — chỉ dùng phút trong [0,59].
            try:
                phutInt = int(phut)
            except ValueError:
                continue
            if not (0 <= phutInt <= 59):
                continue
            try:
                gioInt = int(gio)
            except ValueError:
                continue
            if not (0 <= gioInt <= 23):
                continue
            result[nam] = "%sT%02d:%02d:00" % (ngay, gioInt, phutInt)

    if not result:
        print("KHONG tim thay moc Lap Xuan", file=sys.stderr)
        return 2

    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    # Chống path traversal: đích ghi phải nằm trong repo root.
    repo = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    try:
        nam_ngoai = os.path.commonpath([repo, os.path.realpath(OUT)]) != repo
    except ValueError:  # khác ổ đĩa
        nam_ngoai = True
    if nam_ngoai:
        print("Dich ghi nam ngoai repo, tu choi: %s" % OUT, file=sys.stderr)
        return 2
    with open(OUT, "w", encoding="utf-8") as f:
        json.dump(dict(sorted(result.items())), f, ensure_ascii=False, indent=1)
        f.write("\n")

    print("OK: %d nam -> %s" % (len(result), OUT))
    return 0


if __name__ == "__main__":
    sys.exit(main())
