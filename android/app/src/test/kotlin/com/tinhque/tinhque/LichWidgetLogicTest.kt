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
        // Hướng ngang cao thật 110dp là quá thấp cho dải giờ.
        assertFalse(LichWidgetLogic.hienDaiGio(ngang.caoDp))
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
        assertTrue(LichWidgetLogic.hienDaiGio(118))
        assertFalse(LichWidgetLogic.hienDaiGio(117))
        // Triện ẩn khi thấp để nút › không vẽ đè; kéo cao mới hiện.
        assertTrue(LichWidgetLogic.hienTrien(340, 260))
        assertTrue(LichWidgetLogic.hienTrien(240, 180))
        assertFalse(LichWidgetLogic.hienTrien(340, 179))
        assertFalse(LichWidgetLogic.hienTrien(340, 130))
        assertFalse(LichWidgetLogic.hienTrien(239, 260))
    }
}
