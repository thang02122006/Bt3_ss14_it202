/*
- Dữ liệu đầu vào: nhận 3 thông tin là mã bệnh nhân , mã thuốc và số lượng
- Duwxx liệu đầu ra: Thông báo trạng thái
- Tham số phù hợp IN , OUT vì hệ thống cần nhận dữ liệu người dùng và trả về 
kết quả sử lý
- Các bước thực hiện:
B1: Transaction
B2: Kiểm tra số lượng tồn kho
B3: Trừ số lượng thuốc trong kho
B4: TÍnh tiền cộng công nợ
B5: Cộng dồn nợ cho bệnh nhân
B6 Xác nhận
*/
-- code
-- Tạo database
CREATE DATABASE baitap03;
USE baitap03;

-- Bảng bệnh nhân
CREATE TABLE patients (
    patient_id INT PRIMARY KEY AUTO_INCREMENT,
    patient_name VARCHAR(100),
    debt DECIMAL(10,2) DEFAULT 0
);

-- Bảng thuốc
CREATE TABLE medicines (
    medicine_id INT PRIMARY KEY AUTO_INCREMENT,
    medicine_name VARCHAR(100),
    stock INT,
    price DECIMAL(10,2)
);

INSERT INTO patients(patient_name, debt)
VALUES
('Nguyen Van A', 0),
('Tran Thi B', 0);

INSERT INTO medicines(medicine_name, stock, price)
VALUES
('VitaminC', 50, 5000),
('VitaminD', 5, 12000);

DELIMITER //

CREATE PROCEDURE dispense_medicine(
    IN p_patient_id INT,
    IN p_medicine_id INT,
    IN p_quantity INT,
    OUT p_message VARCHAR(255)
)
BEGIN
    -- Khai báo biến
    DECLARE v_stock INT;
    DECLARE v_price DECIMAL(10,2);
    DECLARE v_total DECIMAL(10,2);
    -- Bắt đầu transaction
    START TRANSACTION;
    -- Lấy tồn kho và đơn giá thuốc
    SELECT stock, price
    INTO v_stock, v_price
    FROM medicines
    WHERE medicine_id = p_medicine_id;
    -- Kiểm tra tồn kho
    IF v_stock < p_quantity THEN
        -- Hoàn tác nếu không đủ hàng
        ROLLBACK;
        -- Trả thông báo lỗi
        SET p_message = ' Số lượng tồn kho không đủ';
    ELSE
        -- Trừ số lượng trong kho
        UPDATE medicines
        SET stock = stock - p_quantity
        WHERE medicine_id = p_medicine_id;
        -- Tính tổng tiền
        SET v_total = p_quantity * v_price;
        -- Cộng công nợ cho bệnh nhân
        UPDATE patients
        SET debt = debt + v_total
        WHERE patient_id = p_patient_id;
        -- Lưu giao dịch
        COMMIT;
        -- Trả thông báo thành công
        SET p_message = 'Đã cấp phát thành công';
    END IF;

END//

DELIMITER ;