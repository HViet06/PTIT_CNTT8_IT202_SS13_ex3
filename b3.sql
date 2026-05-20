USE RikkeiClinicDB;

/*
Phân tích
thêm bảng Price_Changes_Log gồm:
Mã log
Mã thuốc
Giá cũ
Giá mới
Trạng thái thay đổi
Số tiền chênh lệch
Thời gian thay đổi

dùng trigger before update vì phải kiểm tra giá trước rồi mới cập nhật, có thể chặn dữ liệu ngay khi nhập không hợp lệ
trong trường hợp new.price<=0 thì chặn cập nhật và báo lỗi, new.price=old.price thì ko ghi log
giá mới lớn hơn giá cũ thì ghi log tăng giá, và ngược lại thì giảm giá 
*/


CREATE TABLE Price_Changes_Log (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    medicine_id INT NOT NULL,
    old_price DECIMAL(18,2) NOT NULL,
    new_price DECIMAL(18,2) NOT NULL,
    change_type VARCHAR(20) NOT NULL,
    difference DECIMAL(18,2) NOT NULL,
    changed_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (medicine_id) REFERENCES Medicines(medicine_id)
);

CREATE TABLE Price_Changes_Log (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    medicine_id INT NOT NULL,
    old_price DECIMAL(18,2) NOT NULL,
    new_price DECIMAL(18,2) NOT NULL,
    change_type VARCHAR(20) NOT NULL,
    difference DECIMAL(18,2) NOT NULL,
    changed_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (medicine_id) REFERENCES Medicines(medicine_id)
);
DELIMITER //

CREATE TRIGGER trg_log_medicine_price_changes
BEFORE UPDATE ON Medicines
FOR EACH ROW
BEGIN
    IF NEW.price <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Lỗi: Giá thuốc mới không hợp lệ';
    END IF;
    IF NEW.price != OLD.price THEN
        IF NEW.price > OLD.price THEN
        
            INSERT INTO Price_Changes_Log(
                medicine_id,
                old_price,
                new_price,
                change_type,
                difference
            )
            VALUES(
                OLD.medicine_id,
                OLD.price,
                NEW.price,
                'TĂNG GIÁ',
                NEW.price - OLD.price
            );

        ELSE
        
            INSERT INTO Price_Changes_Log(
                medicine_id,
                old_price,
                new_price,
                change_type,
                difference
            )
            VALUES(
                OLD.medicine_id,
                OLD.price,
                NEW.price,
                'GIẢM GIÁ',
                OLD.price - NEW.price
            );

        END IF;

    END IF;

END //

DELIMITER ;

UPDATE Medicines
SET price = 20000
WHERE medicine_id = 1;
UPDATE Medicines
SET price = 3000
WHERE medicine_id = 2;
UPDATE Medicines
SET stock = 200
WHERE medicine_id = 1;
UPDATE Medicines
SET price = -5000
WHERE medicine_id = 1;