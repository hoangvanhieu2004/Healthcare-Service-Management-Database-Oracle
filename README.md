# 📊 Healthcare Service Management Database | SQL, PL/SQL (Oracle)

_Thiết kế và cài đặt cơ sở dữ liệu cho phần mềm quản lý dịch vụ chăm sóc sức khỏe trên Oracle: từ mô hình ERD, truy vấn SQL, PL/SQL đến phân quyền và sao lưu._

- **Business question:** Làm sao để một phòng khám lưu trữ và tra cứu thông tin bệnh nhân, hồ sơ bệnh án, dịch vụ, đơn thuốc và lịch hẹn một cách chính xác, nhất quán và an toàn, thay cho giấy tờ thủ công?
- **Domain:** Y tế / quản lý dịch vụ chăm sóc sức khỏe

Author: Hoàng Văn Hiếu
Date: 2025
Tools Used: Oracle Database, Oracle SQL Developer, SQL, PL/SQL

> Bài tập lớn học phần **Hệ quản trị cơ sở dữ liệu Oracle**, Trường Đại học Công nghệ Đông Á (mã đề 17).

---

## 📑 Table of Contents

1. [📌 Background & Overview](#-background--overview)
2. [📂 Dataset Description & Data Structure](#-dataset-description--data-structure)
3. [⚒️ Main Process](#️-main-process)
4. [🔎 Final Conclusion & Recommendations](#-final-conclusion--recommendations)

---

## 📌 Background & Overview

### 📖 What is this project about? What Business Question will it solve?

Các cơ sở y tế cần lưu trữ và truy xuất nhanh thông tin bệnh nhân, bác sĩ, hồ sơ khám, đơn thuốc và lịch hẹn. Quản lý bằng giấy tờ dễ sai sót và khó tra cứu. Dự án xây dựng cơ sở dữ liệu trên Oracle để:

✔️ Thiết kế mô hình dữ liệu (ERD) với 11 bảng, đảm bảo toàn vẹn bằng khóa chính và khóa ngoại.
✔️ Viết truy vấn SQL để tra cứu và thống kê: bệnh nhân, bác sĩ, dịch vụ, chi phí, đơn thuốc.
✔️ Tự động hoá nghiệp vụ bằng PL/SQL: view, function, procedure, trigger, các cấu trúc IF, FOR, WHILE.
✔️ Quản trị người dùng theo nguyên tắc quyền tối thiểu, sao lưu và phục hồi dữ liệu.
✔️ Kiểm thử 5 chức năng chính: thêm bệnh nhân, tìm hồ sơ bệnh án, thêm đơn thuốc, tính chi phí dịch vụ, đặt lịch hẹn.

**Phạm vi:** tập trung vào cơ sở dữ liệu, không bao gồm giao diện người dùng (frontend).

### 👤 Who is this project for?

✔️ Quản lý phòng khám và nhân viên y tế: tra cứu, thống kê hoạt động khám chữa bệnh
✔️ Đội phát triển phần mềm y tế: dùng làm nền tảng dữ liệu cho ứng dụng
✔️ Người học SQL và PL/SQL trên Oracle

---

## 📂 Dataset Description & Data Structure

### 📌 Data Source

- **Source:** Dữ liệu mẫu tự tạo, nhập trực tiếp vào Oracle. Môi trường gốc đã gỡ; script tạo bảng và dữ liệu mẫu trong [`sql/`](sql/) được dựng lại từ ảnh kết quả của báo cáo, và tái tạo đúng mọi con số trong các ảnh đó
- **Size:** 11 bảng; dữ liệu mẫu gồm 30 bệnh nhân, 30 dịch vụ, 12 bác sĩ, cùng hồ sơ bệnh án, đơn thuốc và lịch hẹn
- **Format:** Bảng quan hệ trên Oracle Database; script `.sql` trong [`sql/`](sql/)

### 📊 Data Structure & Relationships

#### 1️⃣ Tables Used

11 bảng: `BenhNhan`, `NhanVien`, `DichVu`, `PhongKham`, `HoSoBenhAn`, `ChiTietDichVu`, `Thuoc`, `DonThuoc`, `ChiTietDonThuoc`, `LichHen`, `TaiKhoan`.

![Sơ đồ ERD](images/erd.png)

| Quan hệ | Loại | Mô tả |
|---|---|---|
| `BenhNhan` → `HoSoBenhAn` | 1 – n | Một bệnh nhân có nhiều hồ sơ bệnh án |
| `NhanVien` → `HoSoBenhAn` | 1 – n | Một nhân viên phụ trách nhiều hồ sơ |
| `HoSoBenhAn` ↔ `DichVu` | n – n | Qua bảng trung gian `ChiTietDichVu` (khóa ghép `MaHSBA`, `MaDV`) |
| `HoSoBenhAn` → `DonThuoc` | 1 – n | Một hồ sơ có thể có nhiều đơn thuốc |
| `DonThuoc` ↔ `Thuoc` | n – n | Qua bảng trung gian `ChiTietDonThuoc` (khóa ghép `MaDT`, `MaThuoc`) |
| `BenhNhan`, `NhanVien`, `PhongKham` → `LichHen` | 1 – n | Mỗi lịch hẹn gắn với một bệnh nhân, một nhân viên, một phòng khám |
| `NhanVien` → `TaiKhoan` | 1 – 1 | Mỗi nhân viên có một tài khoản đăng nhập |

#### 2️⃣ Table Schema & Data Snapshot

Bảng chính: `HoSoBenhAn` (hồ sơ bệnh án)

| Column Name | Data Type | Constraint | Description |
|---|---|---|---|
| `MaHSBA` | VARCHAR2(10) | PRIMARY KEY | Mã hồ sơ bệnh án |
| `MaBN` | VARCHAR2(10) | FOREIGN KEY → BenhNhan | Mã bệnh nhân |
| `MaNV` | VARCHAR2(10) | FOREIGN KEY → NhanVien | Mã nhân viên |
| `NgayKham` | DATE | | Ngày khám |
| `ChanDoan` | NVARCHAR2(200) | | Chẩn đoán |

<details>
<summary>Các bảng còn lại (bấm để mở)</summary>

**BenhNhan**

| Column Name | Data Type | Constraint | Description |
|---|---|---|---|
| `MaBN` | VARCHAR2(10) | PRIMARY KEY | Mã bệnh nhân |
| `HoTen` | NVARCHAR2(100) | | Họ tên |
| `NgaySinh` | DATE | | Ngày sinh |
| `GioiTinh` | VARCHAR2(10) | | Giới tính |
| `SDT` | VARCHAR2(15) | | Số điện thoại |
| `DiaChi` | NVARCHAR2(200) | | Địa chỉ |

**NhanVien**

| Column Name | Data Type | Constraint | Description |
|---|---|---|---|
| `MaNV` | VARCHAR2(10) | PRIMARY KEY | Mã nhân viên |
| `HoTen` | NVARCHAR2(100) | | Họ tên |
| `ChucVu` | VARCHAR2(50) | | Chức vụ |
| `SDT` | VARCHAR2(15) | | Số điện thoại |

**DichVu**

| Column Name | Data Type | Constraint | Description |
|---|---|---|---|
| `MaDV` | VARCHAR2(10) | PRIMARY KEY | Mã dịch vụ |
| `TenDV` | NVARCHAR2(100) | | Tên dịch vụ |
| `DonGia` | NUMBER(10,2) | | Đơn giá |

**PhongKham**

| Column Name | Data Type | Constraint | Description |
|---|---|---|---|
| `MaPK` | VARCHAR2(10) | PRIMARY KEY | Mã phòng khám |
| `TenPK` | NVARCHAR2(100) | | Tên phòng khám |
| `DiaChi` | NVARCHAR2(200) | | Địa chỉ |

**ChiTietDichVu**

| Column Name | Data Type | Constraint | Description |
|---|---|---|---|
| `MaHSBA` | VARCHAR2(10) | PK, FK → HoSoBenhAn | Mã hồ sơ bệnh án |
| `MaDV` | VARCHAR2(10) | PK, FK → DichVu | Mã dịch vụ |
| `SoLuong` | NUMBER | | Số lượng |

**Thuoc**

| Column Name | Data Type | Constraint | Description |
|---|---|---|---|
| `MaThuoc` | VARCHAR2(10) | PRIMARY KEY | Mã thuốc |
| `TenThuoc` | NVARCHAR2(100) | | Tên thuốc |
| `DonViTinh` | VARCHAR2(20) | | Đơn vị tính |
| `DonGia` | NUMBER(10,2) | | Đơn giá |

**DonThuoc**

| Column Name | Data Type | Constraint | Description |
|---|---|---|---|
| `MaDT` | VARCHAR2(10) | PRIMARY KEY | Mã đơn thuốc |
| `MaHSBA` | VARCHAR2(10) | FK → HoSoBenhAn | Mã hồ sơ bệnh án |
| `NgayKeDon` | DATE | | Ngày kê đơn |

**ChiTietDonThuoc**

| Column Name | Data Type | Constraint | Description |
|---|---|---|---|
| `MaDT` | VARCHAR2(10) | PK, FK → DonThuoc | Mã đơn thuốc |
| `MaThuoc` | VARCHAR2(10) | PK, FK → Thuoc | Mã thuốc |
| `SoLuong` | NUMBER | | Số lượng |

**LichHen**

| Column Name | Data Type | Constraint | Description |
|---|---|---|---|
| `MaLH` | VARCHAR2(10) | PRIMARY KEY | Mã lịch hẹn |
| `MaBN` | VARCHAR2(10) | FK → BenhNhan | Mã bệnh nhân |
| `MaNV` | VARCHAR2(10) | FK → NhanVien | Mã nhân viên |
| `MaPK` | VARCHAR2(10) | FK → PhongKham | Mã phòng khám |
| `ThoiGianHen` | DATE | | Thời gian hẹn |
| `GhiChu` | NVARCHAR2(200) | | Ghi chú |

**TaiKhoan**

| Column Name | Data Type | Constraint | Description |
|---|---|---|---|
| `TenDangNhap` | VARCHAR2(50) | PRIMARY KEY | Tên đăng nhập |
| `MatKhau` | VARCHAR2(100) | | Mật khẩu |
| `MaNV` | VARCHAR2(10) | FK → NhanVien | Mã nhân viên |

_Kiểu dữ liệu theo sơ đồ ERD._

</details>

---

## ⚒️ Main Process

1️⃣ Thiết kế cơ sở dữ liệu → 2️⃣ Truy vấn SQL → 3️⃣ Lập trình PL/SQL → 4️⃣ Quản trị người dùng & sao lưu → 5️⃣ Kiểm thử chức năng

---

### Task 1: Thiết kế cơ sở dữ liệu (ERD)

Thiết kế đúng ngay từ đầu giúp dữ liệu không bị trùng lặp và luôn nhất quán. Từ nghiệp vụ phòng khám, xác định 11 thực thể và quan hệ giữa chúng. Hai quan hệ nhiều – nhiều (hồ sơ ↔ dịch vụ, đơn thuốc ↔ thuốc) được tách thành bảng trung gian `ChiTietDichVu` và `ChiTietDonThuoc` với khóa chính ghép.

![Sơ đồ ERD](images/erd.png)

**Observation:** Bảng `HoSoBenhAn` là trung tâm của mô hình: nối bệnh nhân, nhân viên, dịch vụ và đơn thuốc. Mọi bảng đều có khóa chính, và mọi liên kết đều dùng khóa ngoại để đảm bảo toàn vẹn dữ liệu.

---

### Task 2: Truy vấn cơ bản: tra cứu nhanh

Đây là các thao tác tra cứu hằng ngày của nhân viên: xem danh sách bệnh nhân, tìm bác sĩ, lọc dịch vụ theo giá, xem hồ sơ của một bệnh nhân, tìm thuốc theo tên.

**2.1. Liệt kê tất cả bệnh nhân**

```sql
SELECT * FROM BenhNhan;
```

![Kết quả 2.1](images/q01.png)

**2.2. Nhân viên có chức vụ là bác sĩ**

```sql
SELECT * FROM NhanVien WHERE ChucVu = 'Bác sĩ';
```

![Kết quả 2.2](images/q02.png)

**2.3. Dịch vụ có đơn giá dưới 500.000**

```sql
SELECT * FROM DichVu WHERE DonGia < 500000;
```

![Kết quả 2.3](images/q03.png)

**2.4. Hồ sơ bệnh án của bệnh nhân BN001**

```sql
SELECT * FROM HoSoBenhAn WHERE MaBN = 'BN001';
```

![Kết quả 2.4](images/q04.png)

**2.5. Thông tin thuốc Paracetamol 500mg**

```sql
SELECT * FROM Thuoc WHERE TenThuoc = 'Paracetamol 500mg';
```

![Kết quả 2.5](images/q05.png)

**Observation:** Hệ thống có 30 bệnh nhân và 12 bác sĩ; 29 trên 30 dịch vụ có giá dưới 500.000. Bệnh nhân BN001 có 1 hồ sơ (HSBA001, khám ngày 10/01/2023, chẩn đoán viêm họng cấp).

---

### Task 3: Truy vấn lồng nhau: trả lời câu hỏi nhiều bảng

Câu hỏi nghiệp vụ thường cần dữ liệu từ nhiều bảng, ví dụ "ai đã dùng dịch vụ X". Truy vấn lồng nhau (`IN`, `NOT IN`, subquery với `MAX`, `GROUP BY ... HAVING`) trả lời các câu hỏi đó mà không cần nhiều bước.

**3.1. Bệnh nhân đã sử dụng dịch vụ "Khám tổng quát"**

```sql
SELECT * FROM BenhNhan
WHERE MaBN IN (
    SELECT MaBN FROM HoSoBenhAn
    WHERE MaHSBA IN (
        SELECT MaHSBA FROM ChiTietDichVu
        WHERE MaDV = (SELECT MaDV FROM DichVu WHERE TenDV = 'Khám tổng quát')
    )
);
```

![Kết quả 3.1](images/q06.png)

**3.2. Bác sĩ đã từng khám cho bệnh nhân "Nguyễn Văn An"**

```sql
SELECT * FROM NhanVien
WHERE MaNV IN (
    SELECT MaNV FROM HoSoBenhAn
    WHERE MaBN = (SELECT MaBN FROM BenhNhan WHERE HoTen = 'Nguyễn Văn An')
);
```

![Kết quả 3.2](images/q07.png)

**3.3. Dịch vụ được dùng trong nhiều hơn 2 hồ sơ khám**

```sql
SELECT TenDV FROM DichVu
WHERE MaDV IN (
    SELECT MaDV FROM ChiTietDichVu
    GROUP BY MaDV
    HAVING COUNT(DISTINCT MaHSBA) > 2
);
```

![Kết quả 3.3](images/q08.png)

**3.4. Bệnh nhân chưa từng được kê đơn thuốc**

```sql
SELECT HoTen FROM BenhNhan
WHERE MaBN NOT IN (
    SELECT MaBN FROM HoSoBenhAn
    WHERE MaHSBA IN (SELECT MaHSBA FROM DonThuoc)
);
```

> 📝 **Kết quả mong đợi** _(không có ảnh chụp cho bản đã sửa)_
> Danh sách họ tên những bệnh nhân có hồ sơ khám nhưng chưa có đơn thuốc nào, cùng những bệnh nhân chưa có hồ sơ.
>
> _Bản gốc của truy vấn lấy `MaHSBA` từ bảng `Thuoc` (bảng này không có cột `MaHSBA`) nên trả về rỗng. Code bên trên đã sửa thành `FROM DonThuoc`._

<details>
<summary>Ảnh trong báo cáo gốc: bản truy vấn cũ, kết quả rỗng (bấm để mở)</summary>

![Kết quả 3.4 bản gốc](images/q09.png)

</details>

**3.5. Dịch vụ có giá cao nhất**

```sql
SELECT * FROM DichVu
WHERE DonGia = (SELECT MAX(DonGia) FROM DichVu);
```

![Kết quả 3.5](images/q10.png)

**Observation:** Hơn một nửa số bệnh nhân (16/30) đã dùng **Khám tổng quát**, đây là dịch vụ "cửa vào" của phòng khám. Bệnh nhân Nguyễn Văn An do bác sĩ Nguyễn Thành Đạt (NV001) khám. Dịch vụ đắt nhất là **Nội soi dạ dày** (500.000).

---

### Task 4: Truy vấn nhóm và hàm thống kê: báo cáo quản lý

Quản lý cần số liệu tổng hợp: mỗi bệnh nhân khám bao nhiêu lần, mỗi hồ sơ tốn bao nhiêu tiền, bác sĩ nào khám nhiều, dịch vụ nào dùng nhiều, mỗi đơn thuốc trị giá bao nhiêu. Các truy vấn dùng `GROUP BY` với `COUNT`, `SUM` và `JOIN`.

**4.1. Số hồ sơ bệnh án của mỗi bệnh nhân**

```sql
SELECT MaBN, COUNT(*) AS SoLuongHoSo
FROM HoSoBenhAn
GROUP BY MaBN;
```

![Kết quả 4.1](images/q11.png)

**4.2. Tổng tiền dịch vụ của mỗi hồ sơ bệnh án**

```sql
SELECT ct.MaHSBA, SUM(dv.DonGia * ct.SoLuong) AS TongTienDichVu
FROM ChiTietDichVu ct
JOIN DichVu dv ON ct.MaDV = dv.MaDV
GROUP BY ct.MaHSBA;
```

![Kết quả 4.2](images/q12.png)

**4.3. Số bệnh nhân được khám bởi từng nhân viên**

```sql
SELECT MaNV, COUNT(DISTINCT MaBN) AS SoLuongBenhNhan
FROM HoSoBenhAn
GROUP BY MaNV;
```

![Kết quả 4.3](images/q13.png)

**4.4. Số lần sử dụng của từng dịch vụ**

```sql
SELECT dv.TenDV, SUM(ct.SoLuong) AS TongSoLanSuDung
FROM ChiTietDichVu ct
JOIN DichVu dv ON ct.MaDV = dv.MaDV
GROUP BY dv.TenDV;
```

![Kết quả 4.4](images/q14.png)

**4.5. Tổng số lượng và chi phí thuốc theo từng đơn thuốc**

```sql
SELECT dt.MaDT,
       SUM(ct.SoLuong)            AS TongSoLuongThuoc,
       SUM(ct.SoLuong * t.DonGia) AS TongTienThuoc
FROM ChiTietDonThuoc ct
JOIN Thuoc t     ON ct.MaThuoc = t.MaThuoc
JOIN DonThuoc dt ON ct.MaDT = dt.MaDT
GROUP BY dt.MaDT;
```

![Kết quả 4.5](images/q15.png)

**Observation:**
- **Khám tổng quát** (16 lần) và **Vật lý trị liệu** (8 lần) là hai dịch vụ dùng nhiều nhất; phần lớn dịch vụ khác chỉ dùng 1–3 lần.
- Chi phí dịch vụ mỗi hồ sơ dao động khoảng 250.000 – 700.000.
- Đơn thuốc có giá trị khác nhau nhiều: từ 15.000 (DT013) đến 80.000 (DT011).
- Trong dữ liệu mẫu, mỗi bệnh nhân hầu như chỉ có 1 hồ sơ và mỗi bác sĩ khám 1 bệnh nhân, nên chưa phản ánh được tần suất tái khám.

---

### Task 5: Lập trình PL/SQL: view, function, procedure, trigger

Đóng gói các nghiệp vụ hay dùng vào đối tượng trong database giúp tái sử dụng, giảm lỗi nhập liệu và kiểm tra dữ liệu ngay tại tầng database.

**5.1. View `v_ThongTinBenhNhan`: thông tin bệnh nhân kèm tổng số hồ sơ**

Dùng `LEFT JOIN` để giữ cả bệnh nhân chưa có hồ sơ (số hồ sơ = 0).

```sql
CREATE OR REPLACE VIEW v_ThongTinBenhNhan AS
SELECT bn.MaBN, bn.HoTen, bn.NgaySinh, COUNT(hs.MaHSBA) AS SoHoSoBenhAn
FROM BenhNhan bn
LEFT JOIN HoSoBenhAn hs ON bn.MaBN = hs.MaBN
GROUP BY bn.MaBN, bn.HoTen, bn.NgaySinh;
```

![Kết quả 5.1](images/plsql_view.png)

**5.2. Function `fn_TinhTongTienThuoc`: tổng tiền thuốc theo mã đơn**

```sql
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

-- Gọi thử
SELECT fn_TinhTongTienThuoc('DT001') FROM dual;
```

![Kết quả 5.2](images/plsql_function.png)

**5.3. Procedure `sp_ThemBenhNhan`: thêm bệnh nhân, báo lỗi nếu trùng mã**

```sql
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
```

```sql
-- Gọi thử: lần 1 thêm mới, lần 2 cố ý trùng mã
EXEC sp_ThemBenhNhan('BN031', N'Nguyễn Thị Test', DATE '1995-05-20', 'Nữ', '0900000031', N'TP.HCM');
EXEC sp_ThemBenhNhan('BN031', N'Trùng Mã', DATE '1990-01-01', 'Nam', '0900000032', N'TP.HCM');
```

> 📝 **Kết quả mong đợi** _(suy ra từ code, không có ảnh chụp)_
> - Lần 1: `PL/SQL procedure successfully completed.`, bệnh nhân BN031 được thêm vào bảng.
> - Lần 2: `ORA-20001: Mã bệnh nhân đã tồn tại!`, không có dòng nào được thêm.

**5.4. Trigger `trg_KiemTraTuoiBN`: chặn ngày sinh không hợp lệ khi thêm bệnh nhân**

```sql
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
```

```sql
-- Gọi thử: ngày sinh ở tương lai
INSERT INTO BenhNhan VALUES ('BN032', N'Test Trigger', DATE '2030-01-01', 'Nam', '0900000033', N'TP.HCM');
```

> 📝 **Kết quả mong đợi** _(suy ra từ code, không có ảnh chụp)_
> `ORA-20002: Ngày sinh không hợp lệ! Tuổi phải lớn hơn 0`, câu lệnh INSERT bị chặn.


**Observation:** `fn_TinhTongTienThuoc('DT001')` trả về **30.000**, khớp với kết quả truy vấn 4.5 cho đơn DT001. Function cho ra đúng số liệu như truy vấn SQL.

---

### Task 6: Cấu trúc điều khiển IF, FOR, WHILE

Các khối PL/SQL ẩn danh minh hoạ cách xử lý điều kiện và vòng lặp cho các nghiệp vụ tuần tự.

**6.1. IF: kiểm tra bệnh nhân đã có hồ sơ khám chưa**

```sql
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
```

![Kết quả 6.1](images/plsql_if.png)

**6.2. FOR: in danh sách 10 bệnh nhân đầu tiên**

```sql
BEGIN
    FOR bn IN (SELECT HoTen, MaBN FROM BenhNhan WHERE ROWNUM <= 10) LOOP
        DBMS_OUTPUT.PUT_LINE('Mã BN: ' || bn.MaBN || ' - Họ tên: ' || bn.HoTen);
    END LOOP;
END;
```

![Kết quả 6.2](images/plsql_for.png)

**6.3. WHILE + CURSOR: tính tổng tiền thuốc của đơn DT001**

```sql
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
```

![Kết quả 6.3](images/plsql_while.png)

**Observation:** Vòng lặp WHILE với cursor cũng cho tổng tiền thuốc DT001 là **30.000**. Như vậy cả 3 cách (truy vấn SQL, function, cursor) đều ra cùng một kết quả.

---

### Task 7: Quản trị người dùng và sao lưu dữ liệu

Dữ liệu y tế nhạy cảm nên mỗi vai trò chỉ được cấp đúng quyền cần thiết (nguyên tắc quyền tối thiểu), và dữ liệu phải được sao lưu để phục hồi khi có sự cố.

**7.1. Tạo user và phân quyền**

```sql
-- Tạo user cho nhân viên y tế và quản trị viên
CREATE USER nhanvien  IDENTIFIED BY matkhau123;
CREATE USER admin_yte IDENTIFIED BY admin123;

-- Nhân viên: chỉ đăng nhập, thao tác bệnh nhân và xem hồ sơ
GRANT CREATE SESSION TO nhanvien;
GRANT SELECT, INSERT, UPDATE ON BenhNhan TO nhanvien;
GRANT SELECT ON HoSoBenhAn TO nhanvien;

-- Quản trị viên: toàn quyền
GRANT DBA TO admin_yte;
```

**7.2. Quản trị user**

```sql
SELECT username, account_status FROM dba_users;              -- xem danh sách user
SELECT * FROM dba_tab_privs WHERE grantee = 'NHANVIEN';      -- kiểm tra quyền đã cấp
ALTER USER nhanvien IDENTIFIED BY matkhau_moi;               -- đổi mật khẩu
DROP USER nhanvien CASCADE;                                  -- xoá user
```

**7.3. Sao lưu và phục hồi**

Dùng **SQL Developer → Schema → Export** để xuất toàn bộ cấu trúc và dữ liệu ra file `.sql`. Khi cần phục hồi, chạy lại file `.sql` hoặc dùng **Tools → Database Copy**.

![Thiết lập export](images/backup_export_settings.png)

![File .sql sau khi sao lưu](images/backup_sql_file.png)

**Observation:** Nhân viên y tế không được xoá bệnh nhân và chỉ được xem hồ sơ bệnh án, nhờ đó giảm rủi ro sửa hoặc xoá nhầm dữ liệu y tế.

---

### Task 8: Kiểm thử chức năng

Mỗi chức năng chính được chạy với dữ liệu mẫu trên SQL Developer để xác nhận database hoạt động đúng nghiệp vụ.

**8.1. Thêm bệnh nhân** (BN001 – Nguyễn Văn Anh; BN002 – Trần Thị Bình)

![Kết quả 8.1](images/test_add_patient.png)

**8.2. Tìm hồ sơ bệnh án theo mã bệnh nhân** (BN001)

![Kết quả 8.2](images/test_search_record.png)

**8.3. Thêm đơn thuốc** (DT001 – HSBA001 – 10/01/2023)

![Kết quả 8.3](images/test_add_prescription.png)

**8.4. Thống kê chi phí dịch vụ của một hồ sơ** (HSBA001)

![Kết quả 8.4](images/test_service_cost.png)

**8.5. Đặt lịch hẹn khám** (LH001 – BN001 – NV001 – PK001 – 15/02/2023 8:00)

![Kết quả 8.5](images/test_appointment.png)

| # | Chức năng | Kết quả |
|---|---|---|
| 1 | Thêm bệnh nhân | ✅ Thêm thành công |
| 2 | Tìm hồ sơ bệnh án theo mã bệnh nhân | ✅ Trả về HSBA001 – Viêm họng cấp |
| 3 | Thêm đơn thuốc | ✅ Thêm thành công |
| 4 | Thống kê chi phí dịch vụ của một hồ sơ | ✅ Tổng chi phí đúng theo số lượng × đơn giá |
| 5 | Đặt lịch hẹn khám | ✅ Tạo lịch hẹn thành công |

**Observation:** Cả 5 chức năng đều chạy đúng với dữ liệu mẫu.

---

## 🔎 Final Conclusion & Recommendations

👉🏻 Dựa trên kết quả thiết kế, truy vấn và kiểm thử, đề xuất cho **quản lý phòng khám và đội phát triển** như sau:

| # | Key Insight | Recommendation | Bộ phận |
|---|---|---|---|
| 1 | **Khám tổng quát là dịch vụ "cửa vào"**: 16/30 bệnh nhân đã dùng, gấp đôi dịch vụ đứng thứ hai (Vật lý trị liệu, 8 lần) | Dùng Khám tổng quát làm điểm bắt đầu để giới thiệu thêm dịch vụ chuyên sâu | Quản lý phòng khám |
| 2 | **Database đã chạy đúng nghiệp vụ**: 5/5 chức năng kiểm thử đạt; truy vấn, function và cursor cho cùng tổng tiền đơn DT001 (30.000) | Dùng làm nền tảng dữ liệu, xây thêm giao diện (frontend) để nhân viên thao tác trực tiếp | Đội phát triển |
| 3 | **Bảo mật mới ở mức cơ bản**: mật khẩu trong bảng `TaiKhoan` lưu dạng thường, phân quyền mới có 2 vai trò | Mã hoá mật khẩu và dữ liệu nhạy cảm; phân quyền chi tiết theo vai trò (bác sĩ, lễ tân, dược sĩ) | Đội phát triển, quản trị hệ thống |
| 4 | **Chưa kiểm thử với dữ liệu lớn và nhiều người dùng**; dữ liệu mẫu hầu như mỗi bệnh nhân chỉ có 1 hồ sơ | Kiểm thử hiệu năng, thêm index cho các khóa ngoại hay truy vấn (`MaBN`, `MaHSBA`) | Đội phát triển |

**Hạn chế:**
- Chưa có giao diện người dùng.
- Dữ liệu mẫu nhỏ.
- Trigger tính tuổi chỉ theo năm sinh, chưa xét ngày và tháng.
- Bảo mật và sao lưu mới ở mức thủ công.

**Hướng phát triển:**
- Xây giao diện người dùng.
- Thêm thống kê nâng cao, ví dụ dịch vụ dùng nhiều nhất và xu hướng bệnh lý.
- Phân quyền theo vai trò.
- Tối ưu hiệu năng.
- Tích hợp với hệ thống y tế lớn hơn.

<details>
<summary>Cách chạy lại & cấu trúc thư mục (bấm để mở)</summary>

Chạy trên [Oracle Live SQL](https://livesql.oracle.com) (miễn phí, chạy trên trình duyệt) hoặc Oracle Database cài trên máy, theo thứ tự:

| File | Nội dung |
|---|---|
| [`sql/01_create_tables.sql`](sql/01_create_tables.sql) | Tạo 11 bảng theo ERD |
| [`sql/02_insert_data.sql`](sql/02_insert_data.sql) | Dữ liệu mẫu (dựng lại từ báo cáo) |
| [`sql/03_queries.sql`](sql/03_queries.sql) | 15 truy vấn SQL (Task 2 – 4) |
| [`sql/04_plsql.sql`](sql/04_plsql.sql) | View, function, procedure, trigger, IF / FOR / WHILE (Task 5 – 6) |
| [`sql/05_tests.sql`](sql/05_tests.sql) | Kiểm thử procedure, trigger và truy vấn 3.4 |
| [`sql/06_user_admin.sql`](sql/06_user_admin.sql) | Tạo user, phân quyền (cần quyền DBA, không chạy được trên Live SQL) |
| [`sql/00_drop_all.sql`](sql/00_drop_all.sql) | Xoá toàn bộ để chạy lại từ đầu |

```text
.
├── sql/           # Script tạo bảng, dữ liệu mẫu, truy vấn, PL/SQL, kiểm thử, phân quyền
├── images/        # Sơ đồ ERD, ảnh kết quả truy vấn, PL/SQL, sao lưu, kiểm thử
└── README.md
```

</details>
