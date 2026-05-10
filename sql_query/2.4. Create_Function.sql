USE HospitalDB

DELIMITER $$

CREATE FUNCTION count_service_by_type(
    p_patient_id VARCHAR(10),
    p_type VARCHAR(20)
)
RETURNS INT
DETERMINISTIC
BEGIN
    DECLARE done INT DEFAULT FALSE;
    DECLARE mr_id VARCHAR(10);
    DECLARE service_type VARCHAR(20);
    DECLARE cnt INT DEFAULT 0;

    DECLARE cur CURSOR FOR
        SELECT s.type
        FROM Medical_Record m
        JOIN Include_Service i ON m.id = i.medical_record_id
        JOIN Services s ON s.id = i.services_id
        WHERE m.patient_id = p_patient_id;
        
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;

    IF p_patient_id IS NULL OR p_type IS NULL THEN
        RETURN 0;
    END IF;

    OPEN cur;

    read_loop: LOOP
        FETCH cur INTO service_type;

        IF done THEN
            LEAVE read_loop;
        END IF;

        IF service_type = p_type THEN
            SET cnt = cnt + 1;
        END IF;

    END LOOP;

    CLOSE cur;

    RETURN cnt;

END$$

DELIMITER ;


DELIMITER $$

CREATE FUNCTION count_working_days(
    p_staff_id VARCHAR(10)
)
RETURNS INT
DETERMINISTIC
BEGIN
    DECLARE done INT DEFAULT FALSE;
    DECLARE work_date DATE;
    DECLARE prev_date DATE DEFAULT NULL;
    DECLARE cnt INT DEFAULT 0;

    DECLARE cur CURSOR FOR
        SELECT DATE(check_in_time)
        FROM Participate_In
        WHERE staff_id = p_staff_id
          AND check_in_time IS NOT NULL
        ORDER BY DATE(check_in_time);

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;

    IF p_staff_id IS NULL THEN
        RETURN 0;
    END IF;

    OPEN cur;

    read_loop: LOOP
        FETCH cur INTO work_date;

        IF done THEN
            LEAVE read_loop;
        END IF;

        IF prev_date IS NULL OR work_date <> prev_date THEN
            SET cnt = cnt + 1;
        END IF;

        SET prev_date = work_date;

    END LOOP;

    CLOSE cur;

    RETURN cnt;

END$$

DELIMITER ;