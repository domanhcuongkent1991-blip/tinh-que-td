# tools/test_build_tuvi_dien_giai.py — test build_tuvi_dien_giai.py
# Chạy: python -I tools/test_build_tuvi_dien_giai.py
# Fixture giả lập nằm trong C:\tmp\ZCodeScratch\tuvi-task134\fixtures\
import json
import os
import subprocess
import sys

SCRATCH = r'C:\tmp\ZCodeScratch\tuvi-task134\fixtures'


def viet_fixture():
    os.makedirs(SCRATCH, exist_ok=True)
    f = lambda name, rows: open(
        os.path.join(SCRATCH, name), 'w', encoding='utf-8').write(
        '\n'.join(json.dumps(r, ensure_ascii=False) for r in rows) + '\n')

    f('major-star-in-palace.jsonl', [
        {
            'unit_id': 'major-star-in-palace/zi-wei.life.zi',
            'star': 'zi-wei', 'star_vi': 'Tử Vi',
            'palace': 'life', 'palace_vi': 'Mệnh',
            'branch': 'zi', 'branch_vi': 'Tý',
            'texts': [{'kind': 'interpretation',
                       'text_vi': 'Tử Vi ở Mệnh Tý: sao đế vương, có tài tổ chức.'},
                      {'kind': 'classical', 'text_vi': 'CỖ: 紫微午子戌宫'}],
            'classical': [], 'lookup_keys': [], 'rule_ids': [],
            'attribution': 'Data: Nhat Nguyet',
        },
        {
            'unit_id': 'major-star-in-palace/tai-yang.chou.yin',
            'star': 'tai-yang', 'star_vi': 'Thái Dương',
            'palace': 'chou', 'palace_vi': 'Huynh Đệ',
            'branch': 'yin', 'branch_vi': 'Dần',
            'texts': [{'kind': 'interpretation', 'text_vi': 'Thái Dương ở Dần sáng.'}],
            'classical': [], 'lookup_keys': [], 'rule_ids': [],
            'attribution': 'Data: Nhat Nguyet',
        },
    ])
    f('star.jsonl', [
        {'unit_id': 'star/zi-wei', 'star': 'zi-wei', 'star_vi': 'Tử Vi',
         'texts': [{'kind': 'interpretation', 'text_vi': 'Tử Vi: chủ về tôn quý.'}],
         'classical': [], 'lookup_keys': [], 'rule_ids': [],
         'attribution': 'Data: Nhat Nguyet'},
        {'unit_id': 'star/tai-yang', 'star': 'tai-yang', 'star_vi': 'Thái Dương',
         'texts': [], 'classical': [], 'lookup_keys': [], 'rule_ids': [],
         'attribution': 'Data: Nhat Nguyet'},
    ])


def chay(output):
    r = subprocess.run(
        [sys.executable, '-I',
         os.path.join(os.path.dirname(os.path.abspath(__file__)), 'build_tuvi_dien_giai.py'),
         '--src', SCRATCH, '--out', output],
        capture_output=True, text=True, encoding='utf-8', errors='replace')
    return r


def test_sinh_du_lieu():
    out = os.path.join(
        os.path.dirname(os.path.dirname(os.path.abspath(__file__))),
        'assets', 'data', 'tuvi', '_test_out.json')  # đích tạm trong repo (gate)
    r = chay(out)
    assert r.returncode == 0, r.stderr
    assert os.path.exists(out), 'không sinh file out'
    data = json.load(open(out, encoding='utf-8'))
    assert data['nguon'].startswith('nhatnguyet/ziwei-knowledge')
    # key = star|branch|palace, chỉ text_vi kind=interpretation
    m = data['m']
    assert set(m) == {'zi-wei|zi|life', 'tai-yang|yin|chou'}, set(m)
    assert 'sao đế vương' in m['zi-wei|zi|life']
    assert 'CỖ' not in json.dumps(m, ensure_ascii=False), 'không được lẫn cổ tịch Hán'
    # nền sao (s): chỉ sao có text_vi
    s = data['s']
    assert set(s) == {'zi-wei'}, set(s)
    assert 'tôn quý' in s['zi-wei']
    # map tên tiếng Việt → key sao, lấy từ mọi bảng
    assert data['sao']['Tử Vi'] == 'zi-wei'
    assert data['sao']['Thái Dương'] == 'tai-yang'
    os.remove(out)
    print('PASS test_sinh_du_lieu')


def test_gate_dich_ngoai_repo():
    # ngoài repo → từ chối (đích trong repo đã test ở test_sinh_du_lieu)
    out_ngoai = r'C:\tmp\ngoai-repo.json'
    r2 = chay(out_ngoai)
    assert r2.returncode != 0, 'phải từ chối ghi ngoài repo'
    assert not os.path.exists(out_ngoai), 'không được ghi file ngoài repo'
    print('PASS test_gate_dich_ngoai_repo')


if __name__ == '__main__':
    viet_fixture()
    test_sinh_du_lieu()
    test_gate_dich_ngoai_repo()
    print('ALL PASS')
