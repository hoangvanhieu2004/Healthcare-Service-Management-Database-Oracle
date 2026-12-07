-- 04_plsql.sql
-- View, function, procedure, trigger và các khối IF / FOR / WHILE (Task 5 – Task 6 trong README).
-- Chạy sau 02_insert_data.sql. Mỗi khối PL/SQL kết thúc bằng dấu "/" trên một dòng riêng.

SET SERVEROUTPUT ON;

-- =========================================================
-- Task 5: View, function, procedure, trigger
-- =========================================================

-- 5.1. View: thông tin bệnh nhân kèm tổng số hồ sơ bệnh án
CREATE OR REPLACE VIEW v_ThongTinBenhNhan AS
SELECT bn.MaBN, bn.HoTen, bn.NgaySinh, COUNT(hs.MaHSBA) AS SoHoSoBenhAn
FROM BenhNhan bn
LEFT JOIN HoSoBenhAn hs ON bn.MaBN = hs.MaBN
GROUP BY bn.MaBN, bn.HoTen, bn.NgaySinh;

SELECT * FROM v_ThongTinBenhNhan;

-- 5.2. Function: tổng tiền thuốc theo mã đơn thuốc
CREATE OR REPLACE FUNCTION fn_TinhTongTienThuoc (p_MaDT IN VARCHAR2)
RETURN NUMBER IS
    v_Tong NUMBER := 0;
BEGIN
    SELECT SUM(ct.SoLuong * t.DonGia) INTO v_Tong
    FROM ChiTietDonThuoc ct
    JOIN Thuoc t ON ct.MaThuoc = t.MaThuoc
    WHERE ct.MaDT = p_MaDT;
    RETURN NVL(v_Tong, 0);
END;
/

SELECT fn_TinhTongTienThuoc('DT001') FROM dual;

-- 5.3. Procedure: thêm bệnh nhân, báo lỗi nếu trùng mã
CREATE OR REPLACE PROCEDURE sp_ThemBenhNhan (
    p_MaBN IN VARCHAR2, p_HoTen IN NVARCHAR2, p_NgaySinh IN DATE,
    p_GioiTinh IN VARCHAR2, p_SDT IN VARCHAR2, p_DiaChi IN NVARCHAR2
) AS
    v_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_count FROM BenhNhan WHERE MaBN = p_MaBN;
    IF v_count > 0 THEN
        RAISE_APPLICATION_ERROR(-20001, 'Mã bệnh nhân đã tồn tại!');
    END IF;
    INSERT INTO BenhNhan VALUES (p_MaBN, p_HoTen, p_NgaySinh, p_GioiTinh, p_SDT, p_DiaChi);
    COMMIT;
END;
/

-- 5.4. Trigger: chặn ngày sinh không hợp lệ (tuổi <= 0) khi thêm bệnh nhân
CREATE OR REPLACE TRIGGER trg_KiemTraTuoiBN
BEFORE INSERT ON BenhNhan
FOR EACH ROW
DECLARE
    v_Tuoi NUMBER;
BEGIN
    v_Tuoi := EXTRACT(YEAR FROM SYSDATE) - EXTRACT(YEAR FROM :NEW.NgaySinh);
    IF v_Tuoi <= 0 THEN
        RAISE_APPLICATION_ERROR(-20002, 'Ngày sinh không hợp lệ! Tuổi phải lớn hơn 0');
    END IF;
END;
/

-- =========================================================
-- Task 6: Cấu trúc điều khiển IF, FOR, WHILE
-- =========================================================

-- 6.1. IF: kiểm tra bệnh nhân đã có hồ sơ khám chưa
DECLARE
    v_SoLuong NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_SoLuong FROM HoSoBenhAn WHERE MaBN = 'BN001';
    IF v_SoLuong = 0 THEN
        DBMS_OUTPUT.PUT_LINE('Bệnh nhân chưa từng khám.');
    ELSE
        DBMS_OUTPUT.PUT_LINE('Bệnh nhân đã có hồ sơ.');
    END IF;
END;
/

-- 6.2. FOR: in danh sách 10 bệnh nhân đầu tiên
BEGIN
    FOR bn IN (SELECT HoTen, MaBN FROM BenhNhan WHERE ROWNUM <= 10) LOOP
        DBMS_OUTPUT.PUT_LINE('Mã BN: ' || bn.MaBN || ' - Họ tên: ' || bn.HoTen);
    END LOOP;
END;
/

-- 6.3. WHILE + CURSOR: tính tổng tiền thuốc của đơn DT001
DECLARE
    CURSOR cur IS
        SELECT ct.SoLuong, t.DonGia
        FROM ChiTietDonThuoc ct
        JOIN Thuoc t ON ct.MaThuoc = t.MaThuoc
        WHERE ct.MaDT = 'DT001';
    v_row      cur%ROWTYPE;
    v_TongTien NUMBER := 0;
BEGIN
    OPEN cur;
    FETCH cur INTO v_row;
    WHILE cur%FOUND LOOP
        v_TongTien := v_TongTien + (v_row.SoLuong * v_row.DonGia);
        FETCH cur INTO v_row;
    END LOOP;
    CLOSE cur;
    DBMS_OUTPUT.PUT_LINE('Tổng tiền thuốc: ' || v_TongTien);
END;
/
