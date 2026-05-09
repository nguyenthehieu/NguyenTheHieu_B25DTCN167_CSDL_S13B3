CREATE TABLE Price_Changes_Log (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    medicine_id INT NOT NULL,
    old_price DECIMAL(12,2) NOT NULL,
    new_price DECIMAL(12,2) NOT NULL,
    change_type VARCHAR(20) NOT NULL,
    difference DECIMAL(12,2) NOT NULL,
    changed_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

DELIMITER //
CREATE TRIGGER CheckMedicinePriceBeforeUpdate
BEFORE UPDATE ON Medicines
FOR EACH ROW
BEGIN
    IF NEW.price <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Lỗi: Giá thuốc mới không hợp lệ';
    END IF;
END //

CREATE TRIGGER LogMedicinePriceChanges
AFTER UPDATE ON Medicines
FOR EACH ROW
BEGIN
    IF NEW.price > OLD.price THEN
        INSERT INTO Price_Changes_Log (medicine_id, old_price, new_price, change_type, difference)
        VALUES 
        (OLD.medicine_id, OLD.price, NEW.price,'TĂNG GIÁ', NEW.price - OLD.price);

    ELSEIF NEW.price < OLD.price THEN
        INSERT INTO Price_Changes_Log ( medicine_id, old_price, new_price, change_type, difference)
        VALUES 
        (OLD.medicine_id, OLD.price, NEW.price, 'GIẢM GIÁ', OLD.price - NEW.price);
    END IF;
END //
DELIMITER ;

UPDATE Medicines
SET price = 60000
WHERE medicine_id = 101;

UPDATE Medicines
SET price = 55000
WHERE medicine_id = 101;

UPDATE Medicines
SET stock = 200
WHERE medicine_id = 101;

UPDATE Medicines
SET price = -5000
WHERE medicine_id = 101;

SELECT * FROM Price_Changes_Log;