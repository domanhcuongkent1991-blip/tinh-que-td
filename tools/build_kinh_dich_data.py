# tools/build_kinh_dich_data.py — Task 6
# Ghép nguồn cục bộ (đã seal trong data_sources/) → asset JSON + king_wen_map.dart
# Chạy: python -I tools/build_kinh_dich_data.py
# KHÔNG network. Nguồn: nhatnguyet (CC BY 4.0) + Hán văn Chu Dịch (public
# domain) đối chiếu Legge 1899 (public domain) cho giaiThuong — xem
# translations/que_64_giai_thuong_legge_vi.json và data_sources/legge1899/.
import csv, json, os, sys

sys.stdout.reconfigure(encoding='utf-8')
DS = 'data_sources'
OUT_JSON = 'assets/data/kinh_dich/que_64_vi.json'
OUT_MAP = 'lib/kinhdich/data/king_wen_map.dart'
# Bản dịch VI của giaiThuong, dịch mới 12/12/2026 từ Hán văn thoán từ Chu Dịch
# (public domain) đối chiếu Legge 1899 (public domain) — file tracked trong
# repo, KHÔNG nằm trong data_sources/ (vốn .gitignore). Script overlay file
# này lên asset, nên chạy lại script KHÔNG làm mất bản dịch.
TRANS_VI = 'translations/que_64_giai_thuong_legge_vi.json'
# luanGiai để trống có chủ đích — nguồn cũ không có giấy phép đã gỡ, xem
# docs/nghien-cuu/giai-quyet-ban-quyen.md R4. Chỉ điền khi có nội dung tự
# viết từ một file nguồn riêng được phép.
LUAN_GIAI_PLACEHOLDER = (
    '(Chưa có đoạn luận giải tổng hợp: nguồn gốc của trường này không nằm '
    'trong bản Kinh Dịch Ngô Tất Tố. Xem phần giải nghĩa Ngô Tất Tố ở tab '
    'Giải nghĩa.)'
)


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

# ── nhatnguyet 64 quẻ ─────────────────────────────────────────────
rows = list(csv.DictReader(open(f'{DS}/nhatnguyet_64que.csv', encoding='utf-8-sig')))
assert len(rows) == 64, f'64 quẻ — thấy {len(rows)}'

TEN_QUE_AI = {'Càn': 1, 'Đoài': 2, 'Ly': 3, 'Chấn': 4, 'Tốn': 5, 'Khảm': 6, 'Cấn': 7, 'Khôn': 8}

out = []
thiếu_vi = []

# ── bản dịch VI giaiThuong (Hán văn + Legge 1899) ─────────────────
trans_vi = {}
if os.path.exists(TRANS_VI):
    trans_vi = json.load(open(TRANS_VI, encoding='utf-8'))
    trans_vi = {k: v for k, v in trans_vi.items() if not k.startswith('_')}
else:
    print(f'CANH BAO: khong tim thay {TRANS_VI} — giaiThuong se de trong')

for r in rows:
    kw = int(r['so'])
    ten_quai_t = r['que_thuong'].strip()
    ten_quai_h = r['que_ha'].strip()
    assert ten_quai_t in TEN_QUE_AI and ten_quai_h in TEN_QUE_AI, (kw, ten_quai_t, ten_quai_h)
    # Thiếu bản dịch → để rỗng và in cảnh báo, KHÔNG làm script fail (để còn
    # build được asset khung); không còn bản tiếng Anh nào để lấp chỗ.
    giai_thuong_vi = trans_vi.get(str(kw), {}).get('giaiThuong') or ''
    if not giai_thuong_vi:
        thiếu_vi.append(kw)
    out.append({
        'kingWen': kw,
        'ten': r['ten'].strip(),
        'tenHan': r['ten_han'].strip(),
        'binary': r['hao'].strip(),  # bottom→top (cột hao nhatnguyet)
        'quaiThuong': TEN_QUE_AI[ten_quai_t],
        'quaiHa': TEN_QUE_AI[ten_quai_h],
        'giaiThuong': giai_thuong_vi,
        'giaiImage': r['tuong'].strip(),
        # luanGiai placeholder có chủ đích (xem LUAN_GIAI_PLACEHOLDER ở trên).
        'luanGiai': LUAN_GIAI_PLACEHOLDER,
        'hao': [],
    })

out.sort(key=lambda x: x['kingWen'])
assert [x['kingWen'] for x in out] == list(range(1, 65))
assert len({x['binary'] for x in out}) == 64, 'binary phải unique 64'

os.makedirs(os.path.dirname(OUT_JSON), exist_ok=True)
with open(_khoa_dich(OUT_JSON), 'w', encoding='utf-8', newline='\n') as f:
    json.dump(out, f, ensure_ascii=False, indent=1)
print(f'OK {OUT_JSON}: 64 quẻ')
if thiếu_vi:
    print(f'CANH BAO: {len(thiếu_vi)} quẻ chua co ban dich VI '
          f'(giaiThuong de trong): {thiếu_vi}')
else:
    print('OK: 64/64 giaiThuong da ban dich tieng Viet')

# ── king_wen_map.dart (chéo với hardcode Task 4) ─────────────────
lines = [f"  '{x['binary']}': {x['kingWen']}," for x in out]
src = ('// SINH TỰ ĐỘNG từ data_sources/nhatnguyet_64que.csv (cột hao, bottom→top)\n'
       '// bởi tools/build_kinh_dich_data.py — CẤM sửa tay.\n'
       'const kingWenByBinary = <String, int>{\n' + '\n'.join(lines) + '\n};\n')
open(_khoa_dich(OUT_MAP), 'w', encoding='utf-8', newline='\n').write(src)
print(f'OK {OUT_MAP}: 64 dòng')
