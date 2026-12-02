# tools/build_ngtt_data.py — Phase 2B Task 1
# Parse nguồn Kinh Dịch Ngô Tất Tố (data_sources/kinh_dich_ngo_tat_to.md) → 64 file JSON
# Chạy: python -I tools/build_ngtt_data.py
# KHÔNG network. Nguồn: bản số hóa của chủ nhân (data_sources/, đã .gitignore).
#
# Schema JSON: xem docs/superpowers/plans/2026-12-01-tinhque-phase2b-ngo-tat-to.md
#   {
#     "kingWen": 1, "ten": "Kiền",
#     "thoanTu": "...", "thoanTuProse": [{"ten": "...", "doan": ["..."]}],
#     "thoanTruyen": [{"so": 1, "dichNghia": "...", "prose": [...]}],
#     "vanNgon": [{"so": 1, "dichNghia": "...", "prose": [...]}],
#     "tuongTruyen": {"dichNghia": "...", "prose": [...]},
#     "giaiNghiaQue": [{"ten": "...", "doan": ["..."]}],
#     "hao": [{"n": 1, "ten": "Sơ cửu", "dichNghia": "...",
#              "nghia": [...], "tuongHao": {"dichNghia": "...", "prose": [...]}}]
#   }
#
# Nguyên tắc: KHÔNG mất prose. Mọi đoạn giải nghĩa đều phải tìm được trong asset.

import io
import json
import os
import re
import sys
from collections import defaultdict

sys.stdout.reconfigure(encoding="utf-8")

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = os.path.join(ROOT, "data_sources", "kinh_dich_ngo_tat_to.md")
OUT_DIR = os.path.join(ROOT, "assets", "data", "kinh_dich", "ngtt")

# ---- Regex mốc tầng (chấp nhận typo nguồn) ----
RE_TD = re.compile(r"^(?:Truyện|Bản Nghĩa) của Tr(?:ình|inh) Di\.?\s*")
RE_CH = re.compile(r"^Bản Nghĩa của Chu Hy\.?\s*")
RE_CH_VARIANT = re.compile(r"^Lời bàn của Chu Hy\.?\s*")
RE_TN = re.compile(r"^Lời bàn của tiên Nho\.?\s*")
# Tên commentator: "Hồ Vân Phong nói rằng:" / "Lời bàn của Nguyễn Văn Đồng bàn rằng:"
RE_NEW = re.compile(
    r"^(?:Lời bàn của\s+)?([A-ZÀ-ỹĐ][A-Za-zÀ-ỹĐ ]{2,30}?)\s+"
    r"(?:nói rằng|bàn rằng|nói rằng:)\s*:"
)
# Bóc tiền tố "Hào X:" khỏi Dịch nghĩa — chấp nhận : ; . và ; (fullwidth)
RE_PREFIX = re.compile(r"^(?:Hào|Háo|Dụng|dụng)\s+[^:;.]{0,20}?[:;.；;]\s*")
RE_PREFIX_D = re.compile(r"^(?:Hào|Háo|Dụng|dụng)\s+[^:;.]{0,20}?[:;.；;]")

TIER_NAMES = {
    "trinhDi": "Trình Di",
    "chuHy": "Chu Hy",
    "tienNho": "tiên Nho",
}

SECTIONS = (
    "Thoán từ", "Thoán truyện", "Văn ngôn", "Tượng truyện",
    "Giải nghĩa mở đầu", "Hào từ", "Tượng hào", "Dụng cửu", "Dụng lục",
)


def tier_of(p):
    """Trả về (tên tầng, phần đầu đoạn) hoặc (None, None) nếu đoạn không phải mốc tầng."""
    m = RE_TD.match(p)
    if m:
        return "trinhDi", m.group(0)
    m = RE_CH.match(p)
    if m:
        return "chuHy", m.group(0)
    m = RE_CH_VARIANT.match(p)
    if m:
        return "chuHy", m.group(0)
    m = RE_TN.match(p)
    if m:
        return "tienNho", m.group(0)
    m = RE_NEW.match(p)
    if m:
        return "nguoi:" + m.group(1).strip(), m.group(0)
    return None, None


def tach_tang(doan):
    """Chia list đoạn thành list {ten, doan}; đoạn không mốc → nối vào tầng đang mở."""
    out = []
    cur_key = None
    for p in doan:
        key, _ = tier_of(p)
        if key is not None:
            ten = TIER_NAMES.get(key, key.split(":", 1)[1] if key.startswith("nguoi:") else key)
            cur_key = ten
            out.append({"ten": ten, "doan": [p]})
        elif cur_key is not None:
            for t in reversed(out):
                if t["ten"] == cur_key:
                    t["doan"].append(p)
                    break
        else:
            # Chưa mở tầng nào → tầng "Chưa rõ" (vẫn lưu, không xóa)
            cur_key = "Chưa rõ"
            out.append({"ten": "Chưa rõ", "doan": [p]})
    return out


def boc_tien_to(s):
    """Bỏ tiền tố 'Hào Chín Đầu:' / 'Dụng cửu:' ... khỏi chuỗi Dịch nghĩa."""
    return RE_PREFIX.sub("", s).strip()


def sec_type(h):
    for t in SECTIONS:
        if h.startswith(t):
            return t
    return None


def count_chars(tiers):
    return sum(len(d) for t in tiers for d in t["doan"])


# ---- Đọc nguồn ----
with io.open(SRC, encoding="utf-8") as f:
    lines = f.read().split("\n")

# ---- Parse: quẻ → section ----
que = None
que_ten = {}
sections = []
cur = None
i = 0
while i < len(lines):
    L = lines[i]
    m3 = re.match(r"^###\s+Quẻ\s+(\d+)\s*:\s*(.+)$", L)
    if m3:
        que = int(m3.group(1))
        que_ten[que] = m3.group(2).strip()
        cur = None
        i += 1
        continue
    m4 = re.match(r"^####\s+(.+)$", L)
    if m4:
        h = m4.group(1).strip()
        cur = {
            "que": que, "type": sec_type(h), "heading": h,
            "fields": {}, "direct": [], "blocks": [],
        }
        sections.append(cur)
        i += 1
        continue
    if L.strip() == "##### Giải nghĩa":
        paras = []
        j = i + 1
        while j < len(lines) and not re.match(r"^#{3,5}\s", lines[j]):
            s = lines[j].strip()
            if s:
                paras.append(s)
            j += 1
        if cur is not None:
            cur["blocks"].append(paras)
        i = j
        continue
    mf = re.match(r"^-\s+\*\*(.+?):\*\*\s*(.*)$", L)
    if mf and cur is not None:
        cur["fields"][mf.group(1)] = mf.group(2).strip()
    elif cur is not None and L.strip():
        cur["direct"].append(L.strip())
    i += 1

# ---- Gom theo quẻ ----
by_que = defaultdict(lambda: {
    "thoanTu": "", "thoanTuProse": [], "thoanTruyen": [],
    "vanNgon": [], "tuongTruyen": None, "giaiNghiaQue": [],
})
hao_index = defaultdict(dict)

for s in sections:
    t = s["type"]
    q = s["que"]
    if t is None:
        # 2 heading đặc biệt: 'Tượng Dụng cửu' / 'Tượng Dụng lục' → gắn vào hào 7/8
        prose = list(s["direct"])
        for b in s["blocks"]:
            prose.extend(b)
        tiers = tach_tang(prose) if prose else []
        dh = s["fields"].get("Dịch nghĩa", "")
        if s["heading"].startswith("Tượng Dụng cửu"):
            if 7 in hao_index[q]:
                hao_index[q][7]["tuongHao"] = {"dichNghia": dh, "prose": tiers}
        elif s["heading"].startswith("Tượng Dụng lục"):
            if 8 in hao_index[q]:
                hao_index[q][8]["tuongHao"] = {"dichNghia": dh, "prose": tiers}
        continue

    # Nối các block '##### Giải nghĩa' của cùng section thành 1 list đoạn
    prose = list(s["direct"])
    for b in s["blocks"]:
        prose.extend(b)

    tiers = tach_tang(prose) if prose else []
    dh = s["fields"].get("Dịch nghĩa", "")

    if t == "Thoán từ":
        d = by_que[q]
        # 'Thoán từ (tiếp)' là lời quẻ duy nhất → nối, không tách
        d["thoanTu"] = (d["thoanTu"] + " " + dh).strip()
        d["thoanTuProse"].extend(tiers)
    elif t == "Thoán truyện":
        m = re.search(r"(\d+)$", s["heading"])
        by_que[q]["thoanTruyen"].append({
            "so": int(m.group(1)) if m else 0, "dichNghia": dh, "prose": tiers,
        })
    elif t == "Văn ngôn":
        m = re.search(r"(\d+)$", s["heading"])
        by_que[q]["vanNgon"].append({
            "so": int(m.group(1)) if m else 0, "dichNghia": dh, "prose": tiers,
        })
    elif t == "Tượng truyện":
        by_que[q]["tuongTruyen"] = {"dichNghia": dh, "prose": tiers}
    elif t == "Giải nghĩa mở đầu":
        by_que[q]["giaiNghiaQue"] = tiers
    elif t in ("Hào từ", "Dụng cửu", "Dụng lục"):
        m = re.match(r"^Hào từ\s+(\d+)\.\s*(.+)$", s["heading"])
        if m:
            n = int(m.group(1))
            ten = m.group(2).strip()
        elif s["type"] == "Dụng cửu":
            n = 7
            ten = "Dụng cửu"
        elif s["type"] == "Dụng lục":
            n = 8
            ten = "Dụng lục"
        else:
            n = 0
            ten = ""
        hao_index[q][n] = {
            "n": n, "ten": ten, "dichNghia": boc_tien_to(dh),
            "nghia": tiers, "tuongHao": None,
        }
    elif t == "Tượng hào":
        m = re.match(r"^Tượng hào\s+(\d+)\.", s["heading"])
        n = int(m.group(1)) if m else 0
        if n in hao_index[q]:
            hao_index[q][n]["tuongHao"] = {"dichNghia": dh, "prose": tiers}

# ---- Kiểm chứng: 0 mất prose ----
src_prose = 0
src_by_type = defaultdict(int)
for s in sections:
    prose = list(s["direct"])
    for b in s["blocks"]:
        prose.extend(b)
    n = sum(len(p) for p in prose)
    src_prose += n
    # type None = 'Tượng Dụng cửu'/'Tượng Dụng lục' → về asset nằm trong tuongHao
    src_by_type[s["type"] or "Tượng hào"] += n

out_prose = 0
out_by_type = defaultdict(int)
for q in range(1, 65):
    d = by_que[q]
    out_prose += count_chars(d["thoanTuProse"])
    out_by_type["Thoán từ"] += count_chars(d["thoanTuProse"])
    for x in d["thoanTruyen"]:
        out_prose += count_chars(x["prose"])
        out_by_type["Thoán truyện"] += count_chars(x["prose"])
    for x in d["vanNgon"]:
        out_prose += count_chars(x["prose"])
        out_by_type["Văn ngôn"] += count_chars(x["prose"])
    if d["tuongTruyen"]:
        out_prose += count_chars(d["tuongTruyen"]["prose"])
        out_by_type["Tượng truyện"] += count_chars(d["tuongTruyen"]["prose"])
    out_prose += count_chars(d["giaiNghiaQue"])
    out_by_type["Giải nghĩa mở đầu"] += count_chars(d["giaiNghiaQue"])
    for n in hao_index[q]:
        h = hao_index[q][n]
        out_prose += count_chars(h["nghia"])
        # hào 7 = Dụng cửu, hào 8 = Dụng lục (ngoài 384 hào)
        out_by_type["Dụng cửu" if n == 7 else ("Dụng lục" if n == 8 else "Hào từ")] += count_chars(h["nghia"])
        if h["tuongHao"]:
            out_prose += count_chars(h["tuongHao"]["prose"])
            out_by_type["Tượng hào"] += count_chars(h["tuongHao"]["prose"])

print("=== KIỂM CHỨNG KHÔNG MẤT PROSE ===")
print(f"  prose nguồn  : {src_prose}")
print(f"  prose trong asset: {out_prose}")
if src_prose != out_prose:
    print(f"  !!! MẤT {src_prose - out_prose} ký tự prose")
    sys.exit(1)
print("  OK: 0 mất prose")
print()
print("=== PROSE THEO LOẠI SECTION ===")
for k in sorted(src_by_type):
    same = "OK" if src_by_type[k] == out_by_type.get(k, 0) else "!!! LỆCH"
    print(f"  {same} {k:<20} nguồn {src_by_type[k]:>7}  asset {out_by_type.get(k, 0):>7}")
print()

# ---- Assert: 8 điều kiện bắt buộc của plan ----
errors = []

# (1) đúng 64 quẻ
if len(by_que) != 64:
    errors.append(f"số quẻ = {len(by_que)}, phải = 64")
# (2) mỗi quẻ (khác 1, 2) có hào 1..6
for q in range(1, 65):
    if q in (1, 2):
        continue
    for n in range(1, 7):
        if n not in hao_index[q]:
            errors.append(f"quẻ {q} thiếu hào n={n}")
# (3) quẻ 1 có n=7 (Dụng cửu)
if 7 not in hao_index[1]:
    errors.append("quẻ 1 thiếu hào n=7 (Dụng cửu)")
# (4) quẻ 2 có n=8 (Dụng lục)
if 8 not in hao_index[2]:
    errors.append("quẻ 2 thiếu hào n=8 (Dụng lục)")
# (5) không quẻ nào khác 1, 2 có n=7 / n=8
for q in range(1, 65):
    if q in (1, 2):
        continue
    for n in (7, 8):
        if n in hao_index[q]:
            errors.append(f"quẻ {q} có hào n={n} (chỉ 1 và 2 được phép)")
# (6) tổng số hào = 386
tong_hao = sum(len(hao_index[q]) for q in range(1, 65))
if tong_hao != 386:
    errors.append(f"tổng số hào = {tong_hao}, phải = 386")
# (7) không hào nào có dichNghia rỗng sau khi bóc tiền tố
for q in range(1, 65):
    for n in hao_index[q]:
        if not hao_index[q][n]["dichNghia"].strip():
            errors.append(f"quẻ {q} hào {n}: dichNghia rỗng")
# (8) mọi section phải được phân loại vào nhóm nào
KNOWN_UNCLASSIFIED = ("Tượng Dụng cửu", "Tượng Dụng lục")
for s in sections:
    if s["type"] is None and not s["heading"].startswith(KNOWN_UNCLASSIFIED):
        errors.append(f"section chưa phân loại: quẻ {s['que']} '{s['heading']}'")
# (9) tổng prose trong asset == 798.332
if src_prose != 798332:
    errors.append(f"tổng prose nguồn = {src_prose}, phải = 798332")

if errors:
    print("!!! CANH BAO — KIỂM CHỨNG THẤT BẠI:")
    for e in errors:
        print("   - " + e)
    sys.exit(1)

# ---- Sinh 64 file JSON ----
if not os.path.isdir(OUT_DIR):
    os.makedirs(OUT_DIR)

total_bytes = 0
tong_hao = 0
for q in range(1, 65):
    d = by_que[q]
    obj = {
        "kingWen": q,
        "ten": que_ten.get(q, ""),
        "thoanTu": d["thoanTu"],
        "thoanTuProse": d["thoanTuProse"],
        "thoanTruyen": sorted(d["thoanTruyen"], key=lambda x: x["so"]),
        "vanNgon": sorted(d["vanNgon"], key=lambda x: x["so"]),
        "tuongTruyen": d["tuongTruyen"] or {"dichNghia": "", "prose": []},
        "giaiNghiaQue": d["giaiNghiaQue"],
        "hao": [hao_index[q][n] for n in sorted(hao_index[q])],
    }
    tong_hao += len(obj["hao"])
    path = os.path.join(OUT_DIR, "que_%02d.json" % q)
    text = json.dumps(obj, ensure_ascii=False, separators=(",", ":")) + "\n"
    with io.open(path, "w", encoding="utf-8", newline="\n") as f:
        f.write(text)
    total_bytes += len(text.encode("utf-8"))

print("=== ĐÃ SINH FILE ===")
print("OK assets/data/kinh_dich/ngtt/: 64 file")
print(f"OK: {tong_hao} hao (384 chinh + 2 dung hao)")
print("OK: 64 thoan tu (2 que co 2 doan -> da noi)")
print(f"OK: {out_prose} ky tu prose giu nguyen (0 mat)")
print()
print("=== KÍCH THƯỚC JSON ===")
for q in (1, 45, 48, 64):
    p = os.path.join(OUT_DIR, "que_%02d.json" % q)
    print(f"  quẻ {q:2}: {os.path.getsize(p):7} bytes")
print(f"  TỔNG 64 file: {total_bytes} bytes = {total_bytes / 1024:.0f} KB")
print(f"  trung bình: {total_bytes // 64} bytes/quẻ")
