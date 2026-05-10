USE HospitalDB;

DELIMITER $$

CREATE TRIGGER check_doctor_appointment_overlap_insert
BEFORE INSERT ON Appointment 
FOR EACH ROW
BEGIN 
    IF EXISTS (
        SELECT 1 
        FROM Appointment 
        WHERE doctor_id = NEW.doctor_id 
          AND NEW.start_time < end_time
          AND NEW.end_time > start_time
    )
    THEN 
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Lỗi: Bác sĩ đã có lịch khám trong khoảng thời gian này.';
    END IF;
END$$

CREATE TRIGGER check_doctor_appointment_overlap_update
BEFORE UPDATE ON Appointment
FOR EACH ROW
BEGIN
    IF EXISTS (
        SELECT 1
        FROM Appointment
        WHERE doctor_id = NEW.doctor_id
          AND id <> OLD.id
          AND NEW.start_time < end_time
          AND NEW.end_time > start_time
    )
    THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Lỗi: Bác sĩ đã có lịch khám trong khoảng thời gian này.';
    END IF;
END$$

DELIMITER ;