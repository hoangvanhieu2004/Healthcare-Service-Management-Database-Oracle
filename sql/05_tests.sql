-- 05_tests.sql
-- Kiểm thử procedure, trigger và truy vấn 3.4. Chạy sau 04_plsql.sql.
-- Nên chạy TỪNG KHỐI một (bôi đen khối rồi bấm Run) để chụp ảnh kết quả từng ca.

SET SERVEROUTPUT ON;

-- ---------------------------------------------------------
-- Ca 1: Procedure thêm bệnh nhân mới → thành công
-- ---------------------------------------------------------
BEGIN
    sp_ThemBenhNhan('BN031', N'Nguyễn Thị Test', DATE '1995-05-20', 'Nữ', '0900000031', N'TP.HCM');
    DBMS_OUTPUT.PUT_LINE('Thêm bệnh nhân BN031 thành công.');
END;
/
SELECT * FROM BenhNhan WHERE MaBN = 'BN031';

-- ---------------------------------------------------------
-- Ca 2: Procedure thêm trùng mã → lỗi ORA-20001: Mã bệnh nhân đã tồn tại!
-- ---------------------------------------------------------
BEGIN
    sp_ThemBenhNhan('BN031', N'Trùng Mã', DATE '1990-01-01', 'Nam', '0900000032', N'TP.HCM');
END;
/

-- ---------------------------------------------------------
-- Ca 3: Trigger chặn ngày sinh ở tương lai → lỗi ORA-20002: Ngày sinh không hợp lệ!
-- ---------------------------------------------------------
INSERT INTO BenhNhan VALUES ('BN032', N'Test Trigger', DATE '2030-01-01', 'Nam', '0900000033', N'TP.HCM');

-- ---------------------------------------------------------
-- Ca 4: Truy vấn 3.4 đã sửa (bệnh nhân chưa từng được kê đơn thuốc)
-- ---------------------------------------------------------
SELECT HoTen FROM BenhNhan
WHERE MaBN NOT IN (
    SELECT MaBN FROM HoSoBenhAn
    WHERE MaHSBA IN (SELECT MaHSBA FROM DonThuoc)
);

-- ---------------------------------------------------------
-- Dọn dữ liệu test để số liệu trở lại 30 bệnh nhân
-- ---------------------------------------------------------
DELETE FROM BenhNhan WHERE MaBN IN ('BN031', 'BN032');
COMMIT;
