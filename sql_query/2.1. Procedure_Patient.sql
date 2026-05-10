USE HospitalDB;

DROP PROCEDURE IF EXISTS sp_ManagePatient;

DELIMITER //

CREATE PROCEDURE sp_InsertPatient(
   IN p_id VARCHAR(10), 
   IN p_name VARCHAR(100), 
   IN p_dob DATE, 
   IN p_gender VARCHAR(10), 
   IN p_address VARCHAR(255), 
   IN p_email VARCHAR(100)
)
BEGIN
	IF p_id IS NULL OR TRIM(p_id) = '' THEN
   	SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Lỗi: Mã bệnh nhân không được để trống.';
   ELSEIF EXISTS (SELECT 1 FROM Patient WHERE id = p_id) THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Lỗi: Mã bệnh nhân đã tồn tại.';
   ELSEIF p_name IS NULL OR TRIM(p_name) = '' THEN
      SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Lỗi: Tên bệnh nhân không được để trống.';
   ELSEIF p_dob >= CURDATE() THEN
      SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Lỗi: Ngày sinh không hợp lệ.';
	ELSEIF p_gender NOT IN ('Male', 'Female') THEN
      SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Lỗi: Giới tính chỉ được là Male hoặc Female.';
	ELSEIF p_email IS NULL OR p_email NOT REGEXP '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$' THEN
      SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Lỗi: Định dạng Email không hợp lệ.'; 
   ELSEIF EXISTS (SELECT 1 FROM Patient WHERE email = p_email) THEN
      SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Lỗi: Email đã được sử dụng bởi bệnh nhân khác.';
   ELSE
      INSERT INTO Patient (id, name, date_of_birth, gender, address, email)
      VALUES (p_id, p_name, p_dob, p_gender, p_address, p_email);
   END IF;
END //

CREATE PROCEDURE sp_UpdatePatient(
   IN p_id VARCHAR(10), 
   IN p_new_dob DATE,
   IN p_new_gender VARCHAR(10),
   IN p_new_address VARCHAR(255),
   IN p_new_email VARCHAR(100)
)
BEGIN
   IF NOT EXISTS (SELECT 1 FROM Patient WHERE id = p_id) THEN
      SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Lỗi: Không tìm thấy bệnh nhân.';
   END IF;
   
   IF p_new_dob IS NOT NULL AND p_new_dob >= CURDATE() THEN
      SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Lỗi: Ngày sinh không hợp lệ.';
   END IF;

   IF p_new_gender IS NOT NULL AND p_new_gender NOT IN ('Male', 'Female') THEN
      SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Lỗi: Giới tính chỉ được là Male hoặc Female.';
   END IF;

   IF p_new_email IS NOT NULL AND p_new_email NOT REGEXP '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$' THEN
      SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Lỗi: Email không đúng định dạng.';
   END IF;
   IF p_new_email IS NOT NULL AND EXISTS (SELECT 1 FROM Patient WHERE email = p_new_email AND id <> p_id) THEN
      SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Lỗi: Email đã tồn tại.';
   END IF;

   UPDATE Patient 
	SET
      date_of_birth = COALESCE(p_new_dob, date_of_birth),
      gender = COALESCE(p_new_gender, gender),
      address = COALESCE(p_new_address, address),
      email = COALESCE(p_new_email, email)
   WHERE id = p_id;
END //

CREATE PROCEDURE sp_DeletePatient(
   IN p_id VARCHAR(10)
)
BEGIN
   IF NOT EXISTS (SELECT 1 FROM Patient WHERE id = p_id) THEN
      SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Lỗi: Mã bệnh nhân không tồn tại.';
   ELSEIF EXISTS (SELECT 1 FROM Medical_Record WHERE patient_id = p_id) THEN
      SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Lỗi: Không thể xóa bệnh nhân đã có hồ sơ bệnh án.';
   ELSEIF EXISTS (SELECT 1 FROM Sign_Up_For WHERE patient_id = p_id) THEN
      SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Lỗi: Không thể xóa bệnh nhân đã đăng ký lịch khám.';
   ELSE
      DELETE FROM Patient
      WHERE id = p_id;
   END IF;
END //

DELIMITER ;