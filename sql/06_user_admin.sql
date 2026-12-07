-- 06_user_admin.sql
-- Tạo user, phân quyền và quản trị user (Task 7 trong README).
-- LƯU Ý: cần chạy bằng tài khoản có quyền DBA (ví dụ SYSTEM) trên Oracle cài trên máy.
-- Oracle Live SQL không cho tạo user, nên file này không chạy được trên Live SQL.

-- Tạo user cho nhân viên y tế và quản trị viên
CREATE USER nhanvien  IDENTIFIED BY matkhau123;
CREATE USER admin_yte IDENTIFIED BY admin123;

-- Nhân viên: chỉ đăng nhập, thao tác bệnh nhân và xem hồ sơ
GRANT CREATE SESSION TO nhanvien;
GRANT SELECT, INSERT, UPDATE ON BenhNhan TO nhanvien;
GRANT SELECT ON HoSoBenhAn TO nhanvien;

-- Quản trị viên: toàn quyền
GRANT DBA TO admin_yte;

-- Quản trị user
SELECT username, account_status FROM dba_users;              -- xem danh sách user
SELECT * FROM dba_tab_privs WHERE grantee = 'NHANVIEN';      -- kiểm tra quyền đã cấp
ALTER USER nhanvien IDENTIFIED BY matkhau_moi;               -- đổi mật khẩu
DROP USER nhanvien CASCADE;                                  -- xoá user
