USE HospitalDB;
DELIMITER $$

#1. Một bệnh nhân không thể đăng ký nhiều ca khám trùng thời điểm.
CREATE TRIGGER trg_check_patient_schedule_overlap
BEFORE INSERT ON Sign_Up_For
FOR EACH ROW
BEGIN
    IF EXISTS (
        SELECT 1 FROM Sign_Up_For suf
        JOIN Appointment a ON suf.appointment_id = a.id
        JOIN Appointment new_a ON new_a.id = NEW.appointment_id
        WHERE suf.patient_id = NEW.patient_id
        AND a.id <> NEW.appointment_id
		AND a.status != 'Cancelled'
        AND new_a.status != 'Cancelled'
		AND new_a.start_time < a.end_time 
		AND new_a.end_time > a.start_time
    ) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Bệnh nhân đã có ca khám khác trùng thời điểm này.';
    END IF;
END $$ 

#2.Một nhân viên không thể tham gia hai ca làm việc trùng thời gian trong cùng một ngày.
CREATE TRIGGER trg_check_staff_shift_overlap
BEFORE INSERT ON Participate_In
FOR EACH ROW
BEGIN
	DECLARE new_start_time DATETIME;
    DECLARE new_end_time DATETIME;
    SELECT start_time, end_time INTO new_start_time, new_end_time FROM Work_Shift WHERE id = NEW.work_shift_id;
    IF EXISTS(
		SELECT 1 FROM Participate_In p
		JOIN Work_Shift w ON p.work_shift_id = w.id
        WHERE p.staff_id = NEW.staff_id
        AND p.work_shift_id <> NEW.work_shift_id
        AND DATE(w.start_time) = DATE(new_start_time)
        AND(new_start_time < w.end_time AND new_end_time > w.start_time)
    )THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Nhân viên có ca làm việc bị trùng lặp thời gian trong ngày.';
    END IF;
END $$


#3. Một ca khám chỉ dành cho một bệnh nhân
CREATE TRIGGER trg_check_unique_appointment_patient
BEFORE INSERT ON Sign_Up_For
FOR EACH ROW
BEGIN
	IF EXISTS(
		SELECT 1 FROM Sign_Up_For WHERE appointment_id = NEW.appointment_id
	) THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Ca khám này đã được đăng kí bởi bệnh nhân khác';
	END IF;
END $$

#4. Mỗi ca khám được thực hiện bởi đúng 1 bác sĩ
CREATE TRIGGER trg_check_one_doctor
BEFORE INSERT ON Appointment
FOR EACH ROW
BEGIN
	IF NEW.doctor_id IS NULL THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Ca khám phải có bác sĩ phụ trách';
        END IF;
END $$

#5. Bác sĩ chỉ được khám bệnh trong khoa mình đang làm việc
CREATE TRIGGER trg_check_doctor_department
BEFORE INSERT ON Appointment
FOR EACH ROW
BEGIN 
	DECLARE doc_dept VARCHAR(10);
    SELECT department_id INTO doc_dept FROM Staff WHERE id = NEW.doctor_id;
    IF NEW.department_id != doc_dept THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Bác sĩ không được phép khám trái khoa';
        END IF;
END $$

#6. Bác sĩ phụ trách ca khám sẽ là bác sĩ kê đơn thuốc
CREATE TRIGGER trg_check_prescription_doctor
BEFORE UPDATE ON Medical_Record
FOR EACH ROW
BEGIN
	DECLARE appt_doctor VARCHAR(10);
    DECLARE pres_doctor VARCHAR(10);
    IF NEW.prescription_id IS NOT NULL THEN 
		SELECT doctor_id INTO appt_doctor FROM Appointment WHERE id = NEW.appointment_id;
        SELECT doctor_id INTO pres_doctor FROM Prescription WHERE id = NEW.prescription_id;
        IF appt_doctor != pres_doctor THEN
			SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Bác sĩ kê đơn phải là người thực hiện ca khám này.'; 
		END IF;
    END IF;
END $$

#7. Đơn thuốc chỉ được tạo sau khi có chẩn đoán của bác sĩ
CREATE TRIGGER trg_check_prescription_after_diagnosis
BEFORE UPDATE ON Medical_Record
FOR EACH ROW
BEGIN
	IF NEW.prescription_id IS NOT NULL AND (NEW.diagnosis IS NULL OR NEW.diagnosis = '') THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Bác sĩ phải điền chẩn đoán trước khi kê đơn thuốc';
	END IF;
END $$

#8. Thuốc không được phép kê nếu đã hết hạn sử dụng
CREATE TRIGGER trg_check_medicine_expired
BEFORE INSERT ON Contain
FOR EACH ROW
BEGIN
	DECLARE p_date DATE;
    DECLARE m_expiry DATE;
    SELECT date INTO p_date FROM Prescription WHERE id = NEW.prescription_id;
    SELECT expiry_date INTO m_expiry FROM Medicine WHERE id = NEW.medicine_id;
    IF m_expiry < p_date THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Không được kê thuốc đã hết hạn sử dụng';
	END IF;
END $$

#9. Hóa đơn viện phí chỉ được tạo khi có hồ sơ khám bệnh
CREATE TRIGGER trg_check_bill_require_record
BEFORE INSERT ON Bill
FOR EACH ROW
BEGIN
	IF NOT EXISTS (
		SELECT 1 FROM Include_Service WHERE medical_record_id = NEW.medical_record_id
    ) AND NOT EXISTS(
		SELECT 1 FROM Contain c
        JOIN Medical_Record mr ON c.prescription_id = mr.prescription_id
        WHERE mr.id = NEW.medical_record_id
    ) 
    THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Không thể xuất hóa đơn khi bệnh nhân chưa có hồ sơ khám bệnh';
	END IF;
END $$

#10. Tài khoản bị khóa không được thao tác
CREATE TRIGGER trg_check_locked_account
BEFORE UPDATE ON User_Account
FOR EACH ROW
BEGIN
    IF OLD.status = 'Locked' AND NEW.status = 'Locked' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Tài khoản đang bị khóa.';
    END IF;
END $$

CREATE TRIGGER trg_check_patient_dob
BEFORE INSERT ON Patient
FOR EACH ROW
BEGIN
    IF NEW.date_of_birth >= CURDATE() THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Ngày sinh của bệnh nhân phải nhỏ hơn ngày hiện tại.';
    END IF;
END $$

DELIMITER ;