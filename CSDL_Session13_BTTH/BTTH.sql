USE RikkeiClinicDB;


DROP TRIGGER IF EXISTS AutoDeductWallet;

DELIMITER //

CREATE TRIGGER AutoDeductWallet
BEFORE INSERT ON Service_Usages
FOR EACH ROW
BEGIN
    DECLARE v_ServicePrice DECIMAL(18,2);
    DECLARE v_WalletBalance DECIMAL(18,2);
    DECLARE v_WalletStatus VARCHAR(20);

    SELECT price INTO v_ServicePrice 
    FROM Services 
    WHERE service_id = NEW.service_id;

    SELECT balance, status INTO v_WalletBalance, v_WalletStatus 
    FROM Wallets 
    WHERE patient_id = NEW.patient_id;

    IF v_WalletStatus = 'Inactive' THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Thất bại: Ví trả trước đang bị khóa';
    END IF;

    IF v_WalletBalance < v_ServicePrice THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Thất bại: Số dư ví không đủ để thanh toán';
    END IF;

    SET NEW.actual_price = v_ServicePrice;

    UPDATE Wallets 
    SET balance = balance - v_ServicePrice 
    WHERE patient_id = NEW.patient_id;

END //

DELIMITER ;


INSERT INTO Service_Usages (patient_id, service_id) VALUES (1, 1);

SELECT patient_id, balance, status 
FROM Wallets 
WHERE patient_id = 1;

INSERT INTO Service_Usages (patient_id, service_id) VALUES (3, 1);

INSERT INTO Service_Usages (patient_id, service_id) VALUES (2, 1);


