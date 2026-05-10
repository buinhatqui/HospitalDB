USE HospitalDB;

DROP PROCEDURE IF EXISTS GetAppointmentsByDoctorAndDate;
DROP PROCEDURE IF EXISTS GetCurrentInpatients;
DROP PROCEDURE IF EXISTS GetDoctorWorkload;
DROP PROCEDURE IF EXISTS GetPatientTotalBill;

DELIMITER $$

-- =====================================================
-- 1. Lấy ca khám theo bác sĩ và ngày
-- Validate:
-- - doctor_id không được NULL/rỗng
-- - date không được NULL
-- - doctor_id phải tồn tại trong bảng Doctor
-- =====================================================
CREATE PROCEDURE GetAppointmentsByDoctorAndDate(
   IN p_doctor_id VARCHAR(10),
   IN p_date DATE
)
BEGIN
   IF p_doctor_id IS NULL OR TRIM(p_doctor_id) = '' THEN
      SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Lỗi: Mã bác sĩ không được để trống.';
   ELSEIF p_date IS NULL THEN
      SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Lỗi: Ngày khám không được để trống.';
   ELSEIF NOT EXISTS (SELECT 1 FROM Doctor WHERE id = p_doctor_id) THEN
      SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Lỗi: Mã bác sĩ không tồn tại.';
   ELSE
      SELECT 
         a.id AS appointment_id,
         a.start_time,
         a.end_time,
         a.status,
         d.name AS doctor_name,
         r.room_name,
         dep.name AS department_name
      FROM Appointment a JOIN Doctor doc ON a.doctor_id = doc.id
        	JOIN Staff d ON doc.id = d.id
        	JOIN Room r ON a.department_id = r.department_id AND a.room_id = r.room_id
        	JOIN Department dep ON a.department_id = dep.id
      WHERE a.doctor_id = p_doctor_id AND DATE(a.start_time) = p_date
      ORDER BY a.start_time ASC;
   END IF;
END $$

-- =====================================================
-- 2. Lấy danh sách bệnh nhân đang nằm viện theo khoa
-- Validate:
-- - department_id không được NULL/rỗng
-- - department_id phải tồn tại
-- =====================================================
CREATE PROCEDURE GetCurrentInpatients(
   IN p_department_id VARCHAR(10)
)
BEGIN
   IF p_department_id IS NULL OR TRIM(p_department_id) = '' THEN
      SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Lỗi: Mã khoa không được để trống.';
   ELSEIF NOT EXISTS (SELECT 1 FROM Department WHERE id = p_department_id) THEN
      SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Lỗi: Mã khoa không tồn tại.';
   ELSE
      SELECT 
         p.id AS patient_id,
         p.name AS patient_name,
         r.room_name,
         b.bed_id,
         at.admission_time
      FROM Assign_To at JOIN Patient p ON at.patient_id = p.id
      	JOIN Bed b ON at.department_id = b.department_id AND at.room_id = b.room_id AND at.bed_id = b.bed_id
        	JOIN Room r ON b.department_id = r.department_id AND b.room_id = r.room_id
      WHERE at.discharge_time IS NULL AND at.department_id = p_department_id
      ORDER BY at.admission_time DESC;
   END IF;
END $$

-- =====================================================
-- 3. Tổng chi phí theo bệnh nhân trong khoảng ngày
-- Validate:
-- - start_date không được NULL
-- - end_date không được NULL
-- - start_date không được lớn hơn end_date
-- =====================================================
CREATE PROCEDURE GetPatientTotalBill(
   IN p_start_date DATE,
   IN p_end_date DATE
)
BEGIN
   IF p_start_date IS NULL THEN
      SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Lỗi: Ngày bắt đầu không được để trống.';
   ELSEIF p_end_date IS NULL THEN
      SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Lỗi: Ngày kết thúc không được để trống.';
   ELSEIF p_start_date > p_end_date THEN
      SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Lỗi: Ngày bắt đầu không được lớn hơn ngày kết thúc.';
   ELSE
      SELECT 
         p.id AS patient_id,
         p.name AS patient_name,
         SUM(b.total_cost) AS total_spent
      FROM Bill b JOIN Patient p ON b.patient_id = p.id
      WHERE DATE(b.time) BETWEEN p_start_date AND p_end_date
      GROUP BY p.id, p.name
      ORDER BY total_spent DESC;
   END IF;
END $$

DELIMITER ;