USE RikkeiClinicDB;
/*
Đầu vào:
IN p_patient_id INT: Mã bệnh nhân
IN p_medicine_id INT: Mã thuốc
IN p_quantity INT: Số lượng cấp phát
Đầu ra:
p_message VARCHAR(50): Thông báo"Lỗi: Số lượng tồn kho không đủ" và 'Đã cấp phát thành công'
*/
/*
Giải pháp giao dịch
START TRANSACTION: Bắt đầu giao dịch.
Kiểm tra tồn kho: Nếu p_quantity > stock: thì ROLLBACK và thông báo lỗi.
Trừ kho: Giảm số lượng tồn trong bảng Medicines.
Cập nhật công nợ: Lấy p_quantity * price cộng vào Patient_Invoices.total_due.
COMMIT: Nếu không lỗi xác nhận giao dịch
*/

DELIMITER //

CREATE PROCEDURE DispenseMedicine(
    IN p_patient_id INT,
    IN p_medicine_id INT,
    IN p_quantity INT,
    OUT p_message VARCHAR(100)
)
BEGIN
    DECLARE stock_check INT;
    DECLARE price_check DECIMAL(18,2);
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_message = 'Lỗi: Hệ thống gặp sự cố!';
    END;

    -- Lấy tồn kho và giá thuốc
    SELECT stock, price INTO stock_check, price_check
    FROM Medicines
    WHERE medicine_id = p_medicine_id;

    START TRANSACTION;
    -- Kiểm tra tồn kho
    IF stock_check < p_quantity THEN
        ROLLBACK;
        SET p_message = 'Lỗi: Số lượng tồn kho không đủ';
    ELSE
        UPDATE Medicines 
        SET stock = stock - p_quantity 
        WHERE medicine_id = p_medicine_id;
        
        UPDATE Patient_Invoices 
        SET total_due = total_due + (p_quantity * price_check) 
        WHERE patient_id = p_patient_id;
        COMMIT;
        SET p_message = 'Đã cấp phát thành công';
    END IF;
END //

DELIMITER ;
CALL DispenseMedicine(1, 1, 5, @msg);
SELECT @msg;
-- Kiểm lỗi 
CALL DispenseMedicine(1, 2, 10, @msg);
SELECT @msg;