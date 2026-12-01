# tools/build_hao_data.py — Phase 2A, Task 1
# Trích lời hào từ Hán văn CC0 (opencosmos-ai/iching) → CSV trung gian.
# Chạy: python -I tools/build_hao_data.py
# KHÔNG network. Nguồn: data_sources/opencosmos_zhouyi/NN.md (CC0).
#
# Vì sao dùng Hán văn chứ không dùng Wilhelm–Baynes:
#   wilhelm_lines (Baynes 1950) còn bản quyền → chỉ dùng để ĐỐI CHIẾU NGHĨA
#   khi dịch, không ghi vào file tracked. Hán văn CC0 thì sạch hoàn toàn.
import csv
import io
import os
import re
import sys

sys.stdout.reconfigure(encoding='utf-8')

DS = 'data_sources'
OUT_CSV = f'{DS}/hao_386_han.csv'

# Mục trích trong mỗi file NN.md. CHỈ lấy 爻辭 (lời hào) — không lấy
# 彖傳 / 大象傳 / 小象傳 / 文言傳 (những mục đó cũng có câu Hán nhưng KHÁC nghĩa).
MUC_YAO = re.compile(r'^## 爻辭\s*$', re.M)
MUC_TIEPTHEO = re.compile(r'^## ', re.M)

# Nhãn hào: 初X/X二/X三/X四/X五/上X là hào chính 1..6; 用九/用六 là dụng hào.
RE_DONG = re.compile(
    r'^(初九|九二|九三|九四|九五|上九|初六|六二|六三|六四|六五|上六|用九|用六)[:：]\s*(.+)$'
)

# Nhãn → số hào (bottom→top: 1 = dưới cùng).
SO_HAO = {
    '初九': 1, '初六': 1,
    '九二': 2, '六二': 2,
    '九三': 3, '六三': 3,
    '九四': 4, '六四': 4,
    '九五': 5, '六五': 5,
    '上九': 6, '上六': 6,
    '用九': 7,  # dụng hào Càn (quẻ 1)
    '用六': 8,  # dụng hào Khôn (quẻ 2)
}

# Quẻ nào có dụng hào, và dụng hào đó là số mấy.
DUNG_HAO = {1: 7, 2: 8}


def trich_hao(noi_dung):
    """Trích các dòng 爻辭 từ nội dung 1 file NN.md → list (label, text)."""
    mo = MUC_YAO.search(noi_dung)
    if not mo:
        return []
    bat_dau = mo.end()
    moc_sau = MUC_TIEPTHEO.search(noi_dung, bat_dau)
    khoi = noi_dung[bat_dau:moc_sau.start()] if moc_sau else noi_dung[bat_dau:]

    ket_qua = []
    for dong in khoi.split('\n'):
        dong = dong.strip()
        if not dong:
            continue
        m = RE_DONG.match(dong)
        if not m:
            continue
        ket_qua.append((m.group(1), m.group(2).strip()))
    return ket_qua


def main():
    rows = []
    for kw in range(1, 65):
        path = f'{DS}/opencosmos_zhouyi/{kw:02d}.md'
        if not os.path.exists(path):
            print(f'LOI: thieu file {path}', file=sys.stderr)
            return 1
        with io.open(path, encoding='utf-8') as f:
            noi_dung = f.read()

        for label, text in trich_hao(noi_dung):
            so = SO_HAO[label]
            # Chỉ quẻ 1 có dụng hào 7, quẻ 2 có dụng hào 8.
            if so >= 7 and kw not in DUNG_HAO:
                print(f'LOI: quẻ {kw} có dụng hào không hợp lệ ({label})',
                      file=sys.stderr)
                return 1
            if so >= 7 and so != DUNG_HAO[kw]:
                print(f'LOI: quẻ {kw} dụng hào phải là {DUNG_HAO[kw]}, thấy {so}',
                      file=sys.stderr)
                return 1
            rows.append({
                'kingWen': kw,
                'line_no': so,
                'label_han': label,
                'text_han': text,
            })

    # ── Tự kiểm: đúng 386 dòng, mỗi quẻ (trừ 1, 2) đủ 6 hào ────────
    tong = len(rows)
    if tong != 386:
        print(f'LOI: tổng {tong} dòng, phải là 386', file=sys.stderr)
        return 1

    dem = {}
    for r in rows:
        dem.setdefault(r['kingWen'], []).append(r['line_no'])

    for kw in range(1, 65):
        so = sorted(dem.get(kw, []))
        if kw in DUNG_HAO:
            mong_doi = [1, 2, 3, 4, 5, 6, DUNG_HAO[kw]]
        else:
            mong_doi = [1, 2, 3, 4, 5, 6]
        if so != mong_doi:
            print(f'LOI: quẻ {kw} có hào {so}, mong đợi {mong_doi}',
                  file=sys.stderr)
            return 1

    os.makedirs(os.path.dirname(OUT_CSV), exist_ok=True)
    with io.open(OUT_CSV, 'w', encoding='utf-8', newline='\n') as f:
        w = csv.DictWriter(f, fieldnames=['kingWen', 'line_no',
                                          'label_han', 'text_han'])
        w.writeheader()
        w.writerows(rows)

    print(f'OK {OUT_CSV}: {tong} dong (384 hao chinh + 2 dung hao Can/Khon)')
    return 0


if __name__ == '__main__':
    sys.exit(main())
