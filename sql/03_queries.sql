-- 03_queries.sql
-- 15 truy vấn SQL của dự án (Task 2 – Task 4 trong README).

-- =========================================================
-- Task 2: Truy vấn cơ bản
-- =========================================================

-- 2.1. Liệt kê tất cả bệnh nhân
SELECT * FROM BenhNhan;

-- 2.2. Nhân viên có chức vụ là bác sĩ
SELECT * FROM NhanVien WHERE ChucVu = 'Bác sĩ';

-- 2.3. Dịch vụ có đơn giá dưới 500.000
SELECT * FROM DichVu WHERE DonGia < 500000;

-- 2.4. Hồ sơ bệnh án của bệnh nhân BN001
SELECT * FROM HoSoBenhAn WHERE MaBN = 'BN001';

-- 2.5. Thông tin thuốc Paracetamol 500mg
SELECT * FROM Thuoc WHERE TenThuoc = 'Paracetamol 500mg';

-- =========================================================
-- Task 3: Truy vấn lồng nhau
-- =========================================================

-- 3.1. Bệnh nhân đã sử dụng dịch vụ 'Khám tổng quát'
SELECT * FROM BenhNhan
WHERE MaBN IN (
    SELECT MaBN FROM HoSoBenhAn
    WHERE MaHSBA IN (
        SELECT MaHSBA FROM ChiTietDichVu
        WHERE MaDV = (SELECT MaDV FROM DichVu WHERE TenDV = 'Khám tổng quát')
    )
);

-- 3.2. Bác sĩ đã từng khám cho bệnh nhân 'Nguyễn Văn An'
SELECT * FROM NhanVien
WHERE MaNV IN (
    SELECT MaNV FROM HoSoBenhAn
    WHERE MaBN = (SELECT MaBN FROM BenhNhan WHERE HoTen = 'Nguyễn Văn An')
);

-- 3.3. Dịch vụ được dùng trong nhiều hơn 2 hồ sơ khám
SELECT TenDV FROM DichVu
WHERE MaDV IN (
    SELECT MaDV FROM ChiTietDichVu
    GROUP BY MaDV
    HAVING COUNT(DISTINCT MaHSBA) > 2
);

-- 3.4. Bệnh nhân chưa từng được kê đơn thuốc (bản đã sửa: lấy MaHSBA từ DonThuoc)
-- Bản gốc trong báo cáo dùng "SELECT MaHSBA FROM Thuoc". Bảng Thuoc không có cột MaHSBA,
-- nên Oracle hiểu MaHSBA là cột của bảng HoSoBenhAn bên ngoài và điều kiện luôn đúng.
SELECT HoTen FROM BenhNhan
WHERE MaBN NOT IN (
    SELECT MaBN FROM HoSoBenhAn
    WHERE MaHSBA IN (SELECT MaHSBA FROM DonThuoc)
);

-- 3.5. Dịch vụ có giá cao nhất
SELECT * FROM DichVu
WHERE DonGia = (SELECT MAX(DonGia) FROM DichVu);

-- =========================================================
-- Task 4: Truy vấn nhóm và hàm thống kê
-- =========================================================

-- 4.1. Số hồ sơ bệnh án của mỗi bệnh nhân
SELECT MaBN, COUNT(*) AS SoLuongHoSo
FROM HoSoBenhAn
GROUP BY MaBN;

-- 4.2. Tổng tiền dịch vụ của mỗi hồ sơ bệnh án
SELECT ct.MaHSBA, SUM(dv.DonGia * ct.SoLuong) AS TongTienDichVu
FROM ChiTietDichVu ct
JOIN DichVu dv ON ct.MaDV = dv.MaDV
GROUP BY ct.MaHSBA;

-- 4.3. Số bệnh nhân được khám bởi từng nhân viên
SELECT MaNV, COUNT(DISTINCT MaBN) AS SoLuongBenhNhan
FROM HoSoBenhAn
GROUP BY MaNV;

-- 4.4. Số lần sử dụng của từng dịch vụ
SELECT dv.TenDV, SUM(ct.SoLuong) AS TongSoLanSuDung
FROM ChiTietDichVu ct
JOIN DichVu dv ON ct.MaDV = dv.MaDV
GROUP BY dv.TenDV;

-- 4.5. Tổng số lượng và chi phí thuốc theo từng đơn thuốc
SELECT dt.MaDT,
       SUM(ct.SoLuong)            AS TongSoLuongThuoc,
       SUM(ct.SoLuong * t.DonGia) AS TongTienThuoc
FROM ChiTietDonThuoc ct
JOIN Thuoc t     ON ct.MaThuoc = t.MaThuoc
JOIN DonThuoc dt ON ct.MaDT = dt.MaDT
GROUP BY dt.MaDT;
