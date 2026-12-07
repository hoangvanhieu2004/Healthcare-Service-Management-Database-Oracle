-- 00_drop_all.sql
-- Xoá toàn bộ đối tượng để chạy lại từ đầu. Chỉ cần chạy khi đã tạo bảng trước đó.
-- Đối tượng nào chưa tồn tại sẽ được bỏ qua, không báo lỗi.

BEGIN
    FOR obj IN (
        SELECT 'VIEW v_ThongTinBenhNhan'                 AS stmt FROM dual UNION ALL
        SELECT 'FUNCTION fn_TinhTongTienThuoc'                   FROM dual UNION ALL
        SELECT 'PROCEDURE sp_ThemBenhNhan'                       FROM dual UNION ALL
        SELECT 'TABLE TaiKhoan CASCADE CONSTRAINTS'              FROM dual UNION ALL
        SELECT 'TABLE LichHen CASCADE CONSTRAINTS'               FROM dual UNION ALL
        SELECT 'TABLE ChiTietDonThuoc CASCADE CONSTRAINTS'       FROM dual UNION ALL
        SELECT 'TABLE DonThuoc CASCADE CONSTRAINTS'              FROM dual UNION ALL
        SELECT 'TABLE Thuoc CASCADE CONSTRAINTS'                 FROM dual UNION ALL
        SELECT 'TABLE ChiTietDichVu CASCADE CONSTRAINTS'         FROM dual UNION ALL
        SELECT 'TABLE HoSoBenhAn CASCADE CONSTRAINTS'            FROM dual UNION ALL
        SELECT 'TABLE PhongKham CASCADE CONSTRAINTS'             FROM dual UNION ALL
        SELECT 'TABLE DichVu CASCADE CONSTRAINTS'                FROM dual UNION ALL
        SELECT 'TABLE NhanVien CASCADE CONSTRAINTS'              FROM dual UNION ALL
        SELECT 'TABLE BenhNhan CASCADE CONSTRAINTS'              FROM dual
    ) LOOP
        BEGIN
            EXECUTE IMMEDIATE 'DROP ' || obj.stmt;
        EXCEPTION
            WHEN OTHERS THEN
                IF SQLCODE NOT IN (-942, -4043) THEN RAISE; END IF;  -- bỏ qua "không tồn tại"
        END;
    END LOOP;
END;
/
