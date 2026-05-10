USE HospitalDB; 
 
DELIMITER $$

CREATE TRIGGER trg_bill_before_insert
BEFORE INSERT ON Bill
FOR EACH ROW
BEGIN
    DECLARE service_total INT DEFAULT 0;
    DECLARE medicine_total INT DEFAULT 0;

    -- 1. CHECK có service hoặc medicine không
    IF (
        (SELECT COUNT(*) 
         FROM Include_Service 
         WHERE medical_record_id = NEW.medical_record_id) = 0
        AND
        (SELECT COUNT(*) 
         FROM Medical_Record mr
         JOIN Prescription p ON mr.prescription_id = p.id
         JOIN Contain c ON c.prescription_id = p.id
         WHERE mr.id = NEW.medical_record_id) = 0
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Bill must have at least one service or medicine';
    END IF;

    -- 2. Tính tổng service
    SELECT IFNULL(SUM(s.cost),0) INTO service_total
    FROM Include_Service i
    JOIN Services s ON i.services_id = s.id
    WHERE i.medical_record_id = NEW.medical_record_id;

    -- 3. Tính tổng medicine
    SELECT IFNULL(SUM(m.price * c.quantity),0) INTO medicine_total
    FROM Medical_Record mr
    JOIN Prescription p ON mr.prescription_id = p.id
    JOIN Contain c ON c.prescription_id = p.id
    JOIN Medicine m ON m.id = c.medicine_id
    WHERE mr.id = NEW.medical_record_id;

    -- 4. Gán tổng vào bill
    SET NEW.total_cost = service_total + medicine_total;

END$$

DELIMITER ;

DELIMITER $$

CREATE TRIGGER trg_service_insert_update_bill
AFTER INSERT ON Include_Service
FOR EACH ROW
BEGIN
    DECLARE v_bill_id VARCHAR(10);

    SELECT id INTO v_bill_id
    FROM Bill
    WHERE medical_record_id = NEW.medical_record_id
    LIMIT 1;

    IF v_bill_id IS NOT NULL THEN

        UPDATE Bill
        SET total_cost =
        (
            SELECT IFNULL(SUM(s.cost),0)
            FROM Include_Service i
            JOIN Services s ON s.id = i.services_id
            WHERE i.medical_record_id = NEW.medical_record_id
        )
        +
        (
            SELECT IFNULL(SUM(m.price * c.quantity),0)
            FROM Medical_Record mr
            JOIN Prescription p ON mr.prescription_id = p.id
            JOIN Contain c ON c.prescription_id = p.id
            JOIN Medicine m ON m.id = c.medicine_id
            WHERE mr.id = NEW.medical_record_id
        )
        WHERE id = v_bill_id;

    END IF;

END$$

DELIMITER ;

DELIMITER $$

CREATE TRIGGER trg_service_delete_update_bill
AFTER DELETE ON Include_Service
FOR EACH ROW
BEGIN
    DECLARE v_bill_id VARCHAR(10);

    SELECT id INTO v_bill_id
    FROM Bill
    WHERE medical_record_id = OLD.medical_record_id
    LIMIT 1;

    IF v_bill_id IS NOT NULL THEN

        UPDATE Bill
        SET total_cost =
        (
            SELECT IFNULL(SUM(s.cost),0)
            FROM Include_Service i
            JOIN Services s ON s.id = i.services_id
            WHERE i.medical_record_id = OLD.medical_record_id
        )
        +
        (
            SELECT IFNULL(SUM(m.price * c.quantity),0)
            FROM Medical_Record mr
            JOIN Prescription p ON mr.prescription_id = p.id
            JOIN Contain c ON c.prescription_id = p.id
            JOIN Medicine m ON m.id = c.medicine_id
            WHERE mr.id = OLD.medical_record_id
        )
        WHERE id = v_bill_id;

    END IF;

END$$

DELIMITER ;

DELIMITER $$

CREATE TRIGGER trg_medicine_insert_update_bill
AFTER INSERT ON Contain
FOR EACH ROW
BEGIN
    DECLARE v_bill_id VARCHAR(10);

    SELECT id INTO v_bill_id
    FROM Bill
    WHERE medical_record_id = (
        SELECT mr.id
        FROM Medical_Record mr
        JOIN Prescription p ON mr.prescription_id = p.id
        WHERE p.id = NEW.prescription_id
        LIMIT 1
    )
    LIMIT 1;

    IF v_bill_id IS NOT NULL THEN

        UPDATE Bill
        SET total_cost =
        (
            SELECT IFNULL(SUM(s.cost),0)
            FROM Include_Service i
            JOIN Services s ON s.id = i.services_id
            WHERE i.medical_record_id =
            (
                SELECT mr.id
                FROM Medical_Record mr
                JOIN Prescription p ON mr.prescription_id = p.id
                WHERE p.id = NEW.prescription_id
                LIMIT 1
            )
        )
        +
        (
            SELECT IFNULL(SUM(m.price * c.quantity),0)
            FROM Medical_Record mr
            JOIN Prescription p ON mr.prescription_id = p.id
            JOIN Contain c ON c.prescription_id = p.id
            JOIN Medicine m ON m.id = c.medicine_id
            WHERE mr.id =
            (
                SELECT mr.id
                FROM Medical_Record mr
                JOIN Prescription p ON mr.prescription_id = p.id
                WHERE p.id = NEW.prescription_id
                LIMIT 1
            )
        )
        WHERE id = v_bill_id;

    END IF;

END$$

DELIMITER $$

CREATE TRIGGER trg_medicine_delete_bill
AFTER DELETE ON Contain
FOR EACH ROW
BEGIN
    DECLARE v_mr_id VARCHAR(10);
    DECLARE v_pr_id VARCHAR(10);

    -- lấy prescription_id từ OLD (an toàn hơn dùng join vòng)
    SET v_pr_id = OLD.prescription_id;

    -- map sang medical_record
    SELECT mr.id INTO v_mr_id
    FROM Medical_Record mr
    WHERE mr.prescription_id = v_pr_id
    LIMIT 1;

    IF v_mr_id IS NOT NULL THEN

        UPDATE Bill
        SET total_cost =
        (
            -- SERVICE PART (giống INSERT)
            SELECT IFNULL(SUM(s.cost),0)
            FROM Include_Service i
            JOIN Services s ON s.id = i.services_id
            WHERE i.medical_record_id = v_mr_id
        )
        +
        (
            -- MEDICINE PART (recompute full)
            SELECT IFNULL(SUM(c.quantity * m.price),0)
            FROM Contain c
            JOIN Medicine m ON m.id = c.medicine_id
            WHERE c.prescription_id = v_pr_id
        )
        WHERE medical_record_id = v_mr_id;

    END IF;

END$$

DELIMITER ;

DELIMITER $$

CREATE TRIGGER trg_service_update_bill
AFTER UPDATE ON Include_Service
FOR EACH ROW
BEGIN
    DECLARE v_bill_id VARCHAR(10);

    SELECT id INTO v_bill_id
    FROM Bill
    WHERE medical_record_id = NEW.medical_record_id
    LIMIT 1;

    IF v_bill_id IS NOT NULL THEN

        UPDATE Bill
        SET total_cost =
        (
            SELECT IFNULL(SUM(s.cost),0)
            FROM Include_Service i
            JOIN Services s ON s.id = i.services_id
            WHERE i.medical_record_id = NEW.medical_record_id
        )
        +
        (
            SELECT IFNULL(SUM(m.price * c.quantity),0)
            FROM Medical_Record mr
            JOIN Prescription p ON mr.prescription_id = p.id
            JOIN Contain c ON c.prescription_id = p.id
            JOIN Medicine m ON m.id = c.medicine_id
            WHERE mr.id = NEW.medical_record_id
        )
        WHERE id = v_bill_id;

    END IF;

END$$

DELIMITER ;

DELIMITER $$

CREATE TRIGGER trg_medicine_update_bill
AFTER UPDATE ON Contain
FOR EACH ROW
BEGIN
    DECLARE v_bill_id VARCHAR(10);

    SELECT id INTO v_bill_id
    FROM Bill
    WHERE medical_record_id = (
        SELECT mr.id
        FROM Medical_Record mr
        JOIN Prescription p ON mr.prescription_id = p.id
        WHERE p.id = NEW.prescription_id
        LIMIT 1
    )
    LIMIT 1;

    IF v_bill_id IS NOT NULL THEN

        UPDATE Bill
        SET total_cost =
        (
            SELECT IFNULL(SUM(s.cost),0)
            FROM Include_Service i
            JOIN Services s ON s.id = i.services_id
            WHERE i.medical_record_id =
            (
                SELECT mr.id
                FROM Medical_Record mr
                JOIN Prescription p ON mr.prescription_id = p.id
                WHERE p.id = NEW.prescription_id
                LIMIT 1
            )
        )
        +
        (
            SELECT IFNULL(SUM(m.price * c.quantity),0)
            FROM Medical_Record mr
            JOIN Prescription p ON mr.prescription_id = p.id
            JOIN Contain c ON c.prescription_id = p.id
            JOIN Medicine m ON m.id = c.medicine_id
            WHERE mr.id =
            (
                SELECT mr.id
                FROM Medical_Record mr
                JOIN Prescription p ON mr.prescription_id = p.id
                WHERE p.id = NEW.prescription_id
                LIMIT 1
            )
        )
        WHERE id = v_bill_id;

    END IF;

END$$

DELIMITER ;