#!/usr/bin/env python3
"""Test quy tắc cứng tên file APK bàn giao trong build_release.py.

Chạy: python3 -m unittest tools.test_build_release
hoặc: python3 tools/test_build_release.py
"""

import importlib.util
import unittest
from pathlib import Path

_spec = importlib.util.spec_from_file_location(
    "build_release", Path(__file__).with_name("build_release.py")
)
br = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(br)


class TenFileBanGiaoTest(unittest.TestCase):
    def test_mau_chuan_theo_ma_ban(self):
        self.assertEqual(br.ten_file_ban_giao(2007), "TinhQue-v2-07.apk")
        self.assertEqual(br.ten_file_ban_giao(2008), "TinhQue-v2-08.apk")
        self.assertEqual(br.ten_file_ban_giao(2010), "TinhQue-v2-10.apk")

    def test_ten_dung_quy_tac_duoc_chap_nhan(self):
        for ten in ("TinhQue-v2-08.apk", "TinhQue-v2-10.apk", "a.apk"):
            self.assertEqual(br.kiem_ten_file_ban_giao(ten), ten)

    def test_ten_sai_quy_tac_bi_tu_choi(self):
        # Các tên đã thật sự làm chủ nhân không cài được + biến thể.
        for ten in (
            "TinhQue-Test-1.0.0-2006.apk",  # dấu chấm thừa trong số bản
            "TinhQue-v2.07.apk",  # dấu chấm thay gạch ngang
            "TinhQue-v2-08",  # mất đuôi .apk
            "TinhQue-v2-08.APK",  # đuôi chữ hoa
            "TinhQue v2-08.apk",  # khoảng trắng
            ".apk",  # không có phần tên
            "TinhQue-v2-08.apk ",  # thừa khoảng trắng cuối
            "thu-muc/TinhQue-v2-08.apk",  # chứa đường dẫn
        ):
            with self.assertRaises(SystemExit, msg=ten):
                br.kiem_ten_file_ban_giao(ten)


if __name__ == "__main__":
    unittest.main()
