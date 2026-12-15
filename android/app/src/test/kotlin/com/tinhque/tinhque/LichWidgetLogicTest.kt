package com.tinhque.tinhque

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

/**
 * Test logic widget tờ lịch bloc: nút ‹ › kẹp ±30 ngày, tự về hôm
 * nay sau nửa đêm, ngày lưu hỏng. Chạy JVM thuần:
 * ./gradlew testThuDebugUnitTest (offline, junit từ local-maven).
 */
class LichWidgetLogicTest {

    private val homNay = "2026-12-12"

    @Test
    fun `chua luu trang thai thi xem hom nay`() {
        assertEquals(homNay, LichWidgetLogic.ngayDangXemHieuLuc(null, null, homNay))
        assertEquals(homNay, LichWidgetLogic.ngayDangXemHieuLuc("", "", homNay))
    }

    @Test
    fun `dang xem ngay khac trong cung ngay thi giu nguyen`() {
        assertEquals(
            "2026-12-20",
            LichWidgetLogic.ngayDangXemHieuLuc("2026-12-20", homNay, homNay),
        )
        assertEquals(
            "2026-11-20",
            LichWidgetLogic.ngayDangXemHieuLuc("2026-11-20", homNay, homNay),
        )
    }

    @Test
    fun `qua nua dem tu ve hom nay`() {
        // Bấm xem 20/12 vào ngày 12/12; sang 13/12 widget về 13/12.
        assertEquals(
            "2026-12-13",
            LichWidgetLogic.ngayDangXemHieuLuc(
                "2026-12-20",
                "2026-12-12",
                "2026-12-13",
            ),
        )
        // Đồng hồ máy bị chỉnh lùi cũng về hôm nay mới.
        assertEquals(
            "2026-12-10",
            LichWidgetLogic.ngayDangXemHieuLuc(
                "2026-12-20",
                "2026-12-12",
                "2026-12-10",
            ),
        )
    }

    @Test
    fun `ngay luu hong thi ve hom nay`() {
        assertEquals(
            homNay,
            LichWidgetLogic.ngayDangXemHieuLuc("khong-phai-ngay", homNay, homNay),
        )
        assertEquals(
            homNay,
            LichWidgetLogic.ngayDangXemHieuLuc("2026-02-31", homNay, homNay),
        )
        assertEquals(
            homNay,
            LichWidgetLogic.ngayDangXemHieuLuc("2026-13-01", homNay, homNay),
        )
    }

    @Test
    fun `ngay luu ngoai khoang thi kep ve bien 30 ngay`() {
        assertEquals(
            "2027-01-11",
            LichWidgetLogic.ngayDangXemHieuLuc("2027-03-01", homNay, homNay),
        )
        assertEquals(
            "2026-11-12",
            LichWidgetLogic.ngayDangXemHieuLuc("2026-10-01", homNay, homNay),
        )
    }

    @Test
    fun `nut chuyen ngay cong tru mot ngay qua thang qua nam`() {
        assertEquals(
            "2026-12-13",
            LichWidgetLogic.chuyenNgay(homNay, 1, homNay),
        )
        assertEquals(
            "2026-12-11",
            LichWidgetLogic.chuyenNgay(homNay, -1, homNay),
        )
        assertEquals(
            "2027-01-01",
            LichWidgetLogic.chuyenNgay("2026-12-31", 1, "2026-12-31"),
        )
        assertEquals(
            "2026-02-28",
            LichWidgetLogic.chuyenNgay("2026-03-01", -1, "2026-03-01"),
        )
        // Năm nhuận 2028 có 29/02.
        assertEquals(
            "2028-02-29",
            LichWidgetLogic.chuyenNgay("2028-02-28", 1, "2028-02-28"),
        )
    }

    @Test
    fun `nut chuyen ngay dung o bien 30 ngay`() {
        // Đang ở +30, bấm › nữa vẫn ở +30 và nút › khóa.
        assertEquals(
            "2027-01-11",
            LichWidgetLogic.chuyenNgay("2027-01-11", 1, homNay),
        )
        assertFalse(LichWidgetLogic.conNgaySau("2027-01-11", homNay))
        assertTrue(LichWidgetLogic.conNgaySau("2027-01-10", homNay))
        // Đang ở -30, bấm ‹ nữa vẫn ở -30 và nút ‹ khóa.
        assertEquals(
            "2026-11-12",
            LichWidgetLogic.chuyenNgay("2026-11-12", -1, homNay),
        )
        assertFalse(LichWidgetLogic.conNgayTruoc("2026-11-12", homNay))
        assertTrue(LichWidgetLogic.conNgayTruoc("2026-11-13", homNay))
        // Ở hôm nay cả hai nút đều bấm được.
        assertTrue(LichWidgetLogic.conNgayTruoc(homNay, homNay))
        assertTrue(LichWidgetLogic.conNgaySau(homNay, homNay))
    }

    @Test
    fun `chuyen ngay tu trang thai hong thi tinh tu hom nay`() {
        assertEquals(
            "2026-12-13",
            LichWidgetLogic.chuyenNgay("hong", 1, homNay),
        )
    }

    @Test
    fun `khoa trang thai rieng theo tung widget`() {
        // Widget mới đặt (id khác) không thừa hưởng trạng thái của
        // widget cũ: khóa khác nhau, và khóa cũ dùng chung bị nhận
        // diện để xóa, không bao giờ được đọc làm trạng thái.
        assertEquals("ngay_dang_xem_7", LichWidgetLogic.khoaNgayDangXem(7))
        assertEquals("ngay_goc_7", LichWidgetLogic.khoaNgayGoc(7))
        assertTrue(LichWidgetLogic.khoaNgayDangXem(7) != LichWidgetLogic.khoaNgayDangXem(8))
        assertTrue(LichWidgetLogic.laKhoaTrangThaiWidget("ngay_dang_xem"))
        assertTrue(LichWidgetLogic.laKhoaTrangThaiWidget("ngay_goc"))
        assertTrue(LichWidgetLogic.laKhoaTrangThaiWidget("ngay_dang_xem_7"))
        assertTrue(LichWidgetLogic.laKhoaTrangThaiWidget("ngay_goc_7"))
        assertFalse(LichWidgetLogic.laKhoaTrangThaiWidget("anh_chup_json"))
        assertFalse(LichWidgetLogic.laKhoaTrangThaiWidget("moc_json"))
    }

    @Test
    fun `widget moi dat trang thai trong thi hom nay khong nut hom nay`() {
        // Máy thật 12/12/2026: hôm nay Thứ Bảy 12, widget mới phải
        // hiện 12 (không phải Chủ nhật 13) và nút Hôm nay ẩn vì
        // ngày xem == hôm nay.
        val ngayXem = LichWidgetLogic.ngayDangXemHieuLuc(null, null, homNay)
        assertEquals("2026-12-12", ngayXem)
        assertEquals(homNay, ngayXem)
    }

    @Test
    fun `trang thai cu ngay goc hom nay xem cong mot khong ap cho widget moi`() {
        // Trạng thái cũ (dùng chung 2008 hoặc widget khác) đang ở +1
        // trong cùng ngày: widget mới đọc khóa riêng trống → hôm nay.
        // Hàm hiệu lực chỉ giữ +1 khi đúng khóa của chính widget đó.
        assertEquals(
            "2026-12-13",
            LichWidgetLogic.ngayDangXemHieuLuc("2026-12-13", homNay, homNay),
        )
        assertEquals(
            homNay,
            LichWidgetLogic.ngayDangXemHieuLuc(null, null, homNay),
        )
    }

    @Test
    fun `bam sau sang ngay mai bam hom nay ve thu bay 12`() {
        // Từ trạng thái trống bấm › → Chủ nhật 13; bấm Hôm nay → 12.
        assertEquals(
            "2026-12-13",
            LichWidgetLogic.ngaySauNutBam(null, null, homNay, 1),
        )
        assertEquals(
            "2026-12-12",
            LichWidgetLogic.ngaySauNutBam("2026-12-13", homNay, homNay, 0),
        )
        assertEquals(
            "2026-12-11",
            LichWidgetLogic.ngaySauNutBam(null, null, homNay, -1),
        )
        // Bấm tiếp từ +1 sang +2, không nhảy cóc.
        assertEquals(
            "2026-12-14",
            LichWidgetLogic.ngaySauNutBam("2026-12-13", homNay, homNay, 1),
        )
    }

    @Test
    fun `cong ngay va hieu so ngay`() {
        assertEquals("2027-01-11", LichWidgetLogic.congNgay(homNay, 30))
        assertEquals("2026-11-12", LichWidgetLogic.congNgay(homNay, -30))
        assertNull(LichWidgetLogic.congNgay("2026-02-31", 1))
        assertEquals(30, LichWidgetLogic.hieuSoNgay("2027-01-11", homNay))
        assertEquals(-30, LichWidgetLogic.hieuSoNgay("2026-11-12", homNay))
        assertEquals(0, LichWidgetLogic.hieuSoNgay(homNay, homNay))
        assertNull(LichWidgetLogic.hieuSoNgay("hong", homNay))
    }

    @Test
    fun `options doc dung cap kich thuoc theo huong man hinh`() {
        // Máy thật 13/12/2026: widget kéo cao khi cầm dọc nhưng
        // minHeight (chiều cao hướng ngang) thấp; đọc minHeight làm
        // chiều cao dọc từng ẩn mất dải Giờ hoàng đạo.
        val doc = LichWidgetLogic.kichThuocHienTai(
            minWidth = 340,
            minHeight = 110,
            maxWidth = 560,
            maxHeight = 260,
            ngangManHinh = false,
            rongMacDinh = 250,
            caoMacDinh = 130,
        )
        assertEquals(340, doc.rongDp)
        assertEquals(260, doc.caoDp)
        assertTrue(LichWidgetLogic.hienDaiGio(doc.caoDp))

        val ngang = LichWidgetLogic.kichThuocHienTai(
            minWidth = 340,
            minHeight = 110,
            maxWidth = 560,
            maxHeight = 260,
            ngangManHinh = true,
            rongMacDinh = 250,
            caoMacDinh = 130,
        )
        assertEquals(560, ngang.rongDp)
        assertEquals(110, ngang.caoDp)
        // Ngưỡng dải giờ 110dp (B1): khổ ngang 110dp vẫn chứa
        // được lõi + dải giờ theo ngân sách dọc.
        assertTrue(LichWidgetLogic.hienDaiGio(ngang.caoDp))
    }

    @Test
    fun `options thieu so thi roi ve mac dinh va khong an dai gio`() {
        val thieu = LichWidgetLogic.kichThuocHienTai(
            minWidth = 0,
            minHeight = 0,
            maxWidth = 0,
            maxHeight = 0,
            ngangManHinh = false,
            rongMacDinh = 250,
            caoMacDinh = 130,
        )
        assertEquals(250, thieu.rongDp)
        assertEquals(130, thieu.caoDp)
        // Thiếu số hướng dọc thì về mặc định, không mượn bề ngang
        // hướng ngang (560) làm bề rộng dọc.
        val thieuDoc = LichWidgetLogic.kichThuocHienTai(
            minWidth = 0,
            minHeight = 110,
            maxWidth = 560,
            maxHeight = 0,
            ngangManHinh = false,
            rongMacDinh = 250,
            caoMacDinh = 130,
        )
        assertEquals(250, thieuDoc.rongDp)
        assertEquals(130, thieuDoc.caoDp)
        assertTrue(LichWidgetLogic.hienDaiGio(0))
        // Sàn 4x2 thực tế 117dp vẫn hiện dải giờ (B1); chỉ khổ
        // ngang cực thấp dưới 110dp mới ẩn.
        assertTrue(LichWidgetLogic.hienDaiGio(117))
        assertTrue(LichWidgetLogic.hienDaiGio(110))
        assertFalse(LichWidgetLogic.hienDaiGio(109))
    }

    @Test
    fun `tang lon theo ngan sach doc that khong chi nguong cao`() {
        // Khổ mặc định 4x2 không kéo (276x130): âm lịch + can chi
        // (mang nhãn hoàng/hắc) + sự kiện đều vừa phần giữa như
        // mẫu, kể cả phóng chữ 130% — số học tổng chiều cao cột
        // phải, không chỉ ngưỡng bật/tắt (B1).
        for (fs in listOf(1f, 1.3f)) {
            val macDinh = LichWidgetLogic.tangLon(276, 130, fs)
            assertTrue(macDinh.hienCanChiNgay)
            assertTrue(macDinh.hienSuKien)
            assertFalse(macDinh.hienTietKhi)
            assertFalse(macDinh.hienCanChiThang)
            assertFalse(macDinh.hienVienThuoc)
            assertFalse(macDinh.hienDaiTuan)
            assertTrue(
                macDinh.chieuCaoCotPhaiDp <= macDinh.nganSachGiuaDp,
            )
        }
        // Thứ tự hy sinh theo ngân sách: tiết khí mất trước can
        // chi tháng; đủ ngân sách thì can chi tháng hiện cả ở
        // 135dp (ngưỡng cứng cũ 140 từng ẩn thừa).
        val t145 = LichWidgetLogic.tangLon(340, 145, 1f)
        assertFalse(t145.hienTietKhi)
        assertTrue(t145.hienCanChiThang)
        assertTrue(t145.hienSuKien)
        val t135 = LichWidgetLogic.tangLon(340, 135, 1f)
        assertTrue(t135.hienCanChiThang)
        assertTrue(t135.hienSuKien)
        assertTrue(t135.chieuCaoCotPhaiDp <= t135.nganSachGiuaDp)
        // Kéo cao 4x3 có dải tuần: viên thuốc giữ, tiết khí/can
        // chi tháng/sự kiện hy sinh trước (B2, test riêng dưới).
        val du = LichWidgetLogic.tangLon(340, 190, 1f)
        assertTrue(du.hienDaiTuan)
        assertTrue(du.hienVienThuoc)
        assertFalse(du.hienTietKhi)
        assertFalse(du.hienCanChiThang)
        assertFalse(du.hienSuKien)
        assertTrue(LichWidgetLogic.tangLon(276, 190, 1f).amRutGon)
        // Dải tuần từ 185dp (4x3), tắt khi phóng quá 130% hoặc
        // quá hẹp.
        assertTrue(LichWidgetLogic.tangLon(340, 185, 1f).hienDaiTuan)
        assertFalse(LichWidgetLogic.tangLon(340, 184, 1f).hienDaiTuan)
        assertFalse(LichWidgetLogic.tangLon(259, 230, 1f).hienDaiTuan)
        assertTrue(LichWidgetLogic.tangLon(340, 190, 1.3f).hienDaiTuan)
        assertFalse(LichWidgetLogic.tangLon(340, 190, 1.5f).hienDaiTuan)
    }

    @Test
    fun `B1 kho san 117 den 130 nhan hoang hac luon co cho`() {
        // Phản ví dụ B1: 117-121dp bản cũ mất hẳn nhãn hoàng/hắc
        // và 117dp mất dải giờ. Chuỗi âm dự kiến trong ngân sách
        // là ca dài nhất tháng nhuận + Rằm, sự kiện dài 1 dòng.
        for (cao in listOf(117, 122, 130)) {
            for (fs in listOf(1f, 1.3f)) {
                val t = LichWidgetLogic.tangLon(276, cao, fs)
                assertTrue(
                    "cột phải vượt phần giữa ở 276x$cao fs=$fs",
                    t.chieuCaoCotPhaiDp <= t.nganSachGiuaDp,
                )
                assertTrue(
                    "nhãn hoàng/hắc mất chỗ ở 276x$cao fs=$fs",
                    t.hienVienThuoc || t.hienCanChiNgay ||
                        t.nhanGopDongAm,
                )
                assertTrue(LichWidgetLogic.hienDaiGio(cao))
            }
        }
        // 117dp cả phóng 100% lẫn 130%: hy sinh sự kiện trước,
        // nhãn gộp dòng can chi — không bao giờ mất nhãn.
        for (fs in listOf(1f, 1.3f)) {
            val san = LichWidgetLogic.tangLon(276, 117, fs)
            assertFalse(san.hienSuKien)
            assertTrue(san.hienCanChiNgay)
            assertFalse(san.nhanGopDongAm)
        }
        // Phóng cực đoan 200% ở khổ mặc định: lõi âm + nhãn vẫn
        // vừa ngân sách nhờ hạ cỡ âm.
        val cucDoan = LichWidgetLogic.tangLon(276, 130, 2f)
        assertTrue(cucDoan.nhanGopDongAm)
        assertTrue(
            cucDoan.chieuCaoCotPhaiDp <= cucDoan.nganSachGiuaDp,
        )
    }

    @Test
    fun `B2 dai tuan hy sinh tiet thang su kien o 4x3`() {
        // Phản ví dụ B2: dải tuần bật ở 185dp từng kẹp phần lõi
        // nặng hơn cả khổ mặc định. Nay ô tuần 2 dòng + hy sinh
        // tiết khí/can chi tháng/sự kiện, cột phải vừa phần giữa
        // ở 185/210dp kể cả phóng 130%.
        for (cao in listOf(185, 210)) {
            for (fs in listOf(1f, 1.3f)) {
                val t = LichWidgetLogic.tangLon(276, cao, fs)
                assertTrue(t.hienDaiTuan)
                assertFalse(t.hienTietKhi)
                assertFalse(t.hienCanChiThang)
                assertFalse(t.hienSuKien)
                assertTrue(
                    "cột phải vượt phần giữa ở 276x$cao fs=$fs",
                    t.chieuCaoCotPhaiDp <= t.nganSachGiuaDp,
                )
                assertTrue(
                    t.hienVienThuoc || t.hienCanChiNgay ||
                        t.nhanGopDongAm,
                )
            }
        }
        // Kéo cao hẳn 4x4 (230dp): ngân sách đủ thì tiết/tháng/
        // sự kiện xét lại theo ngân sách, không hy sinh thừa.
        val caoHan = LichWidgetLogic.tangLon(340, 230, 1f)
        assertTrue(caoHan.hienDaiTuan)
        assertTrue(caoHan.hienTietKhi)
        assertTrue(caoHan.hienCanChiThang)
        assertTrue(caoHan.hienSuKien)
        assertTrue(
            caoHan.chieuCaoCotPhaiDp <= caoHan.nganSachGiuaDp,
        )
        // Rộng 260dp + phóng 130%: ô tuần quá hẹp cho "14/25" nên
        // ẩn dải tuần thay vì cắt chữ ô.
        assertFalse(
            LichWidgetLogic.tangLon(260, 185, 1.3f).hienDaiTuan,
        )
    }

    @Test
    fun `N-a o gio noi minWidth theo phong chu o rong 250`() {
        // Phản ví dụ N-a: minWidth cố định 58dp cắt "Ngọ 11-13"
        // khi phóng 130%. Nay nhân hệ số vật lý ~1,14.
        val heSo = LichWidgetLogic.heSoPhongChu(1.3f)
        val minWidth = LichWidgetLogic.minWidthOGioNoi(250, 1.3f)
        assertEquals(58f * heSo, minWidth, 0.01f)
        // Chữ ô nổi 9 ký tự ở 11sp vừa minWidth.
        assertTrue(9 * 0.55f * 11f * heSo <= minWidth)
        // Tổng bề ngang dải giờ ở 250dp: nhãn rút "Giờ tốt" + ô
        // nổi + 5 ô chi thường vẫn trong lòng dải (250-36dp).
        val tong = 7 * 0.55f * 11f * heSo + minWidth +
            5 * 2 * 0.55f * 11f * heSo
        assertTrue(tong <= 250 - 36)
        // Không phóng chữ: giữ nguyên 58/64dp như mẫu.
        assertEquals(58f, LichWidgetLogic.minWidthOGioNoi(276, 1f), 0.01f)
        assertEquals(64f, LichWidgetLogic.minWidthOGioNoi(340, 1f), 0.01f)
    }

    @Test
    fun `N-b mo ta TalkBack o dai tuan`() {
        val tuan = LichWidgetLogic.daiTuan("2026-12-18", "2026-12-15")
        assertEquals(
            "Thứ Ba ngày 15, hôm nay, bấm để xem",
            LichWidgetLogic.moTaONgayTuan(tuan[1], "15"),
        )
        assertEquals(
            "Thứ Sáu ngày 18, đang xem, bấm để xem",
            LichWidgetLogic.moTaONgayTuan(tuan[4], "18"),
        )
        assertEquals(
            "Chủ nhật ngày 20, bấm để xem",
            LichWidgetLogic.moTaONgayTuan(tuan[6], "20"),
        )
    }

    @Test
    fun `dai tuan T2 den CN hom nay va ngay xem danh dau rieng`() {
        // 15/12/2026 thứ Ba; tuần 14-20/12.
        val tuan = LichWidgetLogic.daiTuan("2026-12-15", "2026-12-15")
        assertEquals(7, tuan.size)
        assertEquals("2026-12-14", tuan.first().ngay)
        assertEquals("T2", tuan.first().thuNgan)
        assertEquals("2026-12-20", tuan.last().ngay)
        assertEquals("CN", tuan.last().thuNgan)
        assertTrue(tuan[1].laHomNay)
        assertTrue(tuan[1].laNgayXem)
        // Xem ngày khác trong tuần: hai dấu tách nhau.
        val tuan2 = LichWidgetLogic.daiTuan("2026-12-18", "2026-12-15")
        assertTrue(tuan2[1].laHomNay)
        assertFalse(tuan2[1].laNgayXem)
        assertTrue(tuan2[4].laNgayXem)
        assertFalse(tuan2[4].laHomNay)
        // Chủ nhật thuộc tuần kết thúc hôm đó; thứ Hai mở tuần mới.
        assertEquals(
            "2026-12-14",
            LichWidgetLogic.daiTuan("2026-12-20", "2026-12-20").first().ngay,
        )
        assertEquals(
            "2026-12-21",
            LichWidgetLogic.daiTuan("2026-12-21", "2026-12-21").first().ngay,
        )
        // Qua năm: tuần chứa 1/1/2027 (thứ Sáu) là 28/12-3/1.
        val tuanNam = LichWidgetLogic.daiTuan("2027-01-01", "2027-01-01")
        assertEquals("2026-12-28", tuanNam.first().ngay)
        assertEquals("2027-01-03", tuanNam.last().ngay)
        assertTrue(LichWidgetLogic.daiTuan("hong", homNay).isEmpty())
    }

    @Test
    fun `khung gio gan nhat dang dien ra sap toi va qua nua dem`() {
        val khung = LichWidgetLogic.khungGioTuChuoi(
            "Tý 23–1 · Sửu 1–3 · Mão 5–7 · Ngọ 11–13 · Thân 15–17 · Dậu 17–19",
        )
        assertEquals(6, khung.size)
        assertEquals("Ngọ 11–13", khung[3].nhanDayDu)
        // Đang trong khung Ngọ.
        assertEquals(3, LichWidgetLogic.khungGioGanNhat(khung, 12, true))
        // 10h: sắp tới Ngọ 11h gần hơn Thân.
        assertEquals(3, LichWidgetLogic.khungGioGanNhat(khung, 10, true))
        // 22h: vòng qua nửa đêm tới Tý 23h.
        assertEquals(0, LichWidgetLogic.khungGioGanNhat(khung, 22, true))
        // 0h đang trong Tý 23-1.
        assertEquals(0, LichWidgetLogic.khungGioGanNhat(khung, 0, true))
        // 20h: gần nhất là Tý 23h (3h) hơn Sửu 1h (5h).
        assertEquals(0, LichWidgetLogic.khungGioGanNhat(khung, 20, true))
        // Ngày khác hôm nay: khung đầu ngày.
        assertEquals(0, LichWidgetLogic.khungGioGanNhat(khung, 12, false))
        // Chuỗi hỏng/rỗng không sập.
        assertTrue(LichWidgetLogic.khungGioTuChuoi("").isEmpty())
        assertEquals(-1, LichWidgetLogic.khungGioGanNhat(emptyList(), 12, true))
    }

    @Test
    fun `bu phong chu va widget nho keo cao`() {
        assertEquals(1f, LichWidgetLogic.buPhongChu(1f), 0.001f)
        assertEquals(1f, LichWidgetLogic.buPhongChu(0.85f), 0.001f)
        // Bù một phần 1/sqrt: phóng 130% chữ lớn thật ~14%.
        assertEquals(0.877f, LichWidgetLogic.buPhongChu(1.3f), 0.001f)
        assertEquals(0.707f, LichWidgetLogic.buPhongChu(2f), 0.001f)
        assertEquals("Mùng một", LichWidgetLogic.nhanNgayAm(1))
        assertEquals("Rằm", LichWidgetLogic.nhanNgayAm(15))
        assertEquals("", LichWidgetLogic.nhanNgayAm(14))
        assertEquals("", LichWidgetLogic.nhanNgayAm(0))
        assertFalse(LichWidgetLogic.nhoMoRong(150, 1f))
        assertTrue(LichWidgetLogic.nhoMoRong(180, 1f))
        assertFalse(LichWidgetLogic.nhoMoRong(180, 1.5f))
    }

    // ---- MT-01: hình học glyph số ngày (thiết kế gộp 1.5) ----

    /** Bề rộng bảo thủ hai chữ số ở cỡ danh nghĩa [sp]. */
    private fun beRongBaoThu(sp: Float, fontScale: Float): Float =
        LichWidgetLogic.BE_RONG_HAI_CHU_SO_EM * sp *
            LichWidgetLogic.heSoPhongChu(fontScale)

    @Test
    fun `MT01 ma tran hinh hoc so ngay lon nho khong tran kha dung`() {
        val rongs = intArrayOf(110, 130, 150, 180, 240, 276, 300, 340)
        val caos = intArrayOf(117, 122, 130, 165, 185)
        val phong = floatArrayOf(1f, 1.15f, 1.3f, 1.5f)
        for (rong in rongs) for (cao in caos) for (fs in phong) {
            // Widget lớn: hộp 80dp, bảo thủ ≤ khả dụng − 2dp biên.
            val coLon = LichWidgetLogic.coSoNgayLon(rong, cao, fs)
            assertTrue(
                "lon $rong x $cao fs$fs co$coLon",
                beRongBaoThu(coLon, fs) <=
                    LichWidgetLogic.HOP_SO_NGAY_LON_DP - 2f + 0.01f,
            )
            // Widget nhỏ: khả dụng rộng − 64dp.
            val coNho = LichWidgetLogic.coSoNgayNho(rong, cao, fs)
            assertTrue(
                "nho $rong x $cao fs$fs co$coNho",
                beRongBaoThu(coNho, fs) <= rong - 64f - 2f + 0.01f,
            )
        }
        // Trần danh nghĩa đúng số thiết kế 1.3.
        assertEquals(60.9f, LichWidgetLogic.tranCoSoNgay(80f, 1f), 0.1f)
        assertEquals(56.8f, LichWidgetLogic.tranCoSoNgay(80f, 1.15f), 0.1f)
        assertEquals(53.4f, LichWidgetLogic.tranCoSoNgay(80f, 1.3f), 0.1f)
        assertEquals(49.8f, LichWidgetLogic.tranCoSoNgay(80f, 1.5f), 0.1f)
        // Phóng 100% giữ bậc 60sp; 130% hạ còn ~53,4sp trọn số.
        assertEquals(60f, LichWidgetLogic.coSoNgayLon(340, 190, 1f), 0.01f)
        assertEquals(53.4f, LichWidgetLogic.coSoNgayLon(340, 190, 1.3f), 0.1f)
        // Nhỏ rộng 130dp: trần 50,0/43,9/40,8sp ở 100/130/150%.
        assertEquals(50f, LichWidgetLogic.tranCoSoNgay(66f, 1f), 0.1f)
        assertEquals(43.9f, LichWidgetLogic.tranCoSoNgay(66f, 1.3f), 0.1f)
        assertEquals(40.8f, LichWidgetLogic.tranCoSoNgay(66f, 1.5f), 0.1f)
    }

    @Test
    fun `MT01 hoi quy cu 72dp 60sp va cong thuc nho rong tru 48 phai do`() {
        // Cặp cũ hộp 72dp + 60sp ở phóng 130% tràn bảo thủ: chính
        // lỗi cắt "15" thành "1" trên máy thật, không được quay lại.
        assertTrue(beRongBaoThu(60f, 1.3f) > 72f - 2f)
        // Công thức nhỏ cũ khả dụng rộng − 48dp ở rộng 130dp phóng
        // 130% cho bậc 48sp rộng bảo thủ 66,1dp > khả dụng thật 66dp.
        assertTrue(beRongBaoThu(48f, 1.3f) > 130f - 64f)
        assertTrue(
            LichWidgetLogic.coSoNgayNho(130, 165, 1.3f) < 48f,
        )
    }

    @Test
    fun `M1 tran co so ngay khong san 20sp o kho cuc hep`() {
        // Khả dụng 30dp phóng 200%: công thức cho ~15,5sp; sàn
        // 20sp cũ rộng bảo thủ vượt khả dụng và cắt hai chữ số.
        val tran = LichWidgetLogic.tranCoSoNgay(30f, 2f)
        assertTrue("tran $tran phai duoi san cu 20sp", tran < 20f)
        assertTrue(beRongBaoThu(tran, 2f) <= 30f - 2f + 0.01f)
        // Widget nhỏ rộng 90dp (dưới ma trận thiết kế) phóng
        // 150%: cỡ áp vẫn trọn hai chữ số trong khả dụng 26dp.
        val coNho = LichWidgetLogic.coSoNgayNho(90, 117, 1.5f)
        assertTrue(beRongBaoThu(coNho, 1.5f) <= 90f - 64f - 2f + 0.01f)
        // Khả dụng ≤ biên mép: trần 0, không âm.
        assertEquals(0f, LichWidgetLogic.tranCoSoNgay(2f, 1f), 0.01f)
    }

    @Test
    fun `MT01 ngan sach doc cot phai rong tru 115 nhan luon co cho`() {
        // Cột phải khổ 276dp còn 161dp sau hộp 80dp; không sàn giả.
        for (cao in intArrayOf(117, 122, 130)) {
            val tang = LichWidgetLogic.tangLon(276, cao, 1.3f)
            assertEquals(161f, tang.cotPhaiDp, 0.01f)
            // Nhãn hoàng/hắc luôn có chỗ: viên thuốc, gộp can chi,
            // hoặc gộp dòng âm — không mất nhãn ở khổ sàn.
            assertTrue(
                "cao $cao",
                tang.hienVienThuoc || tang.hienCanChiNgay ||
                    tang.nhanGopDongAm,
            )
            // Cột phải vừa ngân sách giữa (không tràn dọc).
            assertTrue(
                "cao $cao cot ${tang.chieuCaoCotPhaiDp} " +
                    "giua ${tang.nganSachGiuaDp}",
                tang.chieuCaoCotPhaiDp <= tang.nganSachGiuaDp + 0.01f,
            )
        }
        // Khổ cực hẹp lộ cột dưới 80dp, không coerceAtLeast che.
        assertEquals(
            65f,
            LichWidgetLogic.tangLon(180, 130, 1f).cotPhaiDp,
            0.01f,
        )
        // Dải tuần bật (185dp) hy sinh tiết/tháng/sự kiện trước,
        // nhãn vẫn có chỗ; tắt ở 130dp cùng rộng/phóng.
        val tuan = LichWidgetLogic.tangLon(276, 185, 1.3f)
        assertTrue(tuan.hienDaiTuan)
        assertFalse(tuan.hienTietKhi)
        assertFalse(tuan.hienCanChiThang)
        assertFalse(tuan.hienSuKien)
        assertTrue(tuan.hienVienThuoc || tuan.hienCanChiNgay)
        assertFalse(LichWidgetLogic.tangLon(276, 130, 1.3f).hienDaiTuan)
        // Glyph dòng lõi: âm rút tháng nhuận + Rằm 10,60em ở cỡ âm
        // phóng 130% xuống tối đa 2 dòng trong cột 161dp (maxLines
        // 2, không ellipsis dòng lõi).
        val tang130 = LichWidgetLogic.tangLon(276, 130, 1.3f)
        val beDongAm = 10.60f * tang130.coAmSp *
            LichWidgetLogic.heSoPhongChu(1.3f)
        assertTrue(beDongAm <= 2 * tang130.cotPhaiDp)
    }

    @Test
    fun `MT01 TalkBack so ngay va nhan hoang hac`() {
        assertEquals(
            "Ngày 15, Hắc đạo",
            LichWidgetLogic.moTaSoNgay("15", "Hắc đạo"),
        )
        assertEquals(
            "Ngày 1, Hoàng đạo",
            LichWidgetLogic.moTaSoNgay("1", "Hoàng đạo"),
        )
        assertEquals("Ngày 15", LichWidgetLogic.moTaSoNgay("15", ""))
    }
}
