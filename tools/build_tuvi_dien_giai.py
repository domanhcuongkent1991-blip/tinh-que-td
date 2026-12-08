# tools/build_tuvi_dien_giai.py — đợt 1 diễn giải offline Tử Vi
# Đọc dataset ziwei-knowledge (jsonl, CC BY-NC 4.0 — đã !VERIFIED tại
# G:\_KIEMDINH\2026-12-08\ziwei-knowledge) → sinh assets/data/tuvi/dien_giai.json
# Chỉ giữ text tiếng Việt hiện đại (texts[].text_vi, kind=interpretation);
# KHÔNG nhúng cổ tịch Hán.
#
# Chạy: python -I tools/build_tuvi_dien_giai.py [--src <vùng jsonl>] [--out <json>]
import argparse
import json
import os

MAC_DINH_SRC = r'G:\_KIEMDINH\2026-12-08\ziwei-knowledge'

NGUON = 'nhatnguyet/ziwei-knowledge (CC BY-NC 4.0) — Data: Nhat Nguyet'


def _khoa_dich(duong_dan):
    """Chống path traversal: đích ghi phải nằm trong repo root."""
    repo = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    real = os.path.realpath(duong_dan)
    try:
        nam_ngoai = os.path.commonpath([repo, real]) != repo
    except ValueError:  # khác ổ đĩa
        nam_ngoai = True
    if nam_ngoai:
        raise SystemExit(f'Đích ghi nằm ngoài repo, từ chối: {duong_dan}')
    return duong_dan


def doc_jsonl(duong_dan):
    rows = []
    with open(duong_dan, encoding='utf-8') as f:
        for line in f:
            line = line.strip()
            if line:
                rows.append(json.loads(line))
    return rows


def text_vi_dau_tien(row):
    for t in row.get('texts', []):
        if t.get('kind') == 'interpretation' and t.get('text_vi'):
            return t['text_vi'].strip()
    return None


def sinh(src):
    """Trả về dict asset từ vùng jsonl (src)."""
    sao = {}          # star_vi -> star (key Latin)
    m = {}            # 'star|branch|palace' -> text_vi
    s = {}            # 'star' -> text_vi (nghĩa nền, chỉ khi có vi)

    for row in doc_jsonl(os.path.join(src, 'major-star-in-palace.jsonl')):
        tv = text_vi_dau_tien(row)
        if tv:
            m[f"{row['star']}|{row['branch']}|{row['palace']}"] = tv
        if row.get('star_vi'):
            sao[row['star_vi']] = row['star']

    # Nền sao từ star.jsonl (bảng 71 sao — lấy mọi tên vi làm map, kể cả khi
    # không có text_vi).
    for row in doc_jsonl(os.path.join(src, 'star.jsonl')):
        if row.get('star_vi'):
            sao[row['star_vi']] = row['star']
        tv = text_vi_dau_tien(row)
        if tv:
            s[row['star']] = tv

    return {'nguon': NGUON, 'sao': sao, 'm': m, 's': s}


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--src', default=MAC_DINH_SRC)
    ap.add_argument('--out', default=os.path.join(
        'assets', 'data', 'tuvi', 'dien_giai.json'))
    args = ap.parse_args()

    data = sinh(args.src)
    if not data['m']:
        raise SystemExit(f'Không đọc được dòng nào từ {args.src} — dừng.')

    os.makedirs(os.path.dirname(args.out), exist_ok=True)
    _khoa_dich(args.out)
    with open(args.out, 'w', encoding='utf-8', newline='\n') as f:
        json.dump(data, f, ensure_ascii=False, separators=(',', ':'))
    mb = os.path.getsize(args.out) / 1e6
    print(f"OK {args.out}: {mb:.2f} MB, "
          f"m={len(data['m'])} s={len(data['s'])} sao-map={len(data['sao'])}")


if __name__ == '__main__':
    main()
