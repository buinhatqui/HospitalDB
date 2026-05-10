-- 1. Khoa & SĐT Khoa
INSERT INTO Department VALUES ('K01', 'Noi Khoa', 'Kham tong quat', 'Tang 1 - Khu A');
INSERT INTO Department_Phone_Number VALUES ('K01', '0281234567');

-- 2. Tài khoản & Nhân viên
INSERT INTO User_Account VALUES ('ACC01', 'bsminh', 'pass123', 'Active', 'Doctor');
INSERT INTO User_Account VALUES ('ACC02', 'ytalan', 'pass123', 'Active', 'Nurse');
INSERT INTO User_Account VALUES ('ACC03', 'tn_hoa', 'pass123', 'Active', 'Cashier');
INSERT INTO User_Account VALUES ('ACC_BN01', 'an_patient', 'an123', 'Active', 'Patient');
INSERT INTO Staff VALUES ('ST01', 'Nguyen Van Minh', 'Male', '1985-05-20', 'ACC01', 'K01');
INSERT INTO Staff VALUES ('ST02', 'Le Thi Lan', 'Female', '1992-10-15', 'ACC02', 'K01');
INSERT INTO Staff VALUES ('ST03', 'Tran Thi Hoa', 'Female', '1994-02-28', 'ACC03', 'K01');

-- 3. Chuyên biệt hóa
INSERT INTO Doctor VALUES ('ST01', 'Thac si', 'Noi tiet');
INSERT INTO Nurse VALUES ('ST02', 8);
INSERT INTO Cashier VALUES ('ST03', 'Quay 01');

-- 4. Bệnh nhân & Tài khoản BN
INSERT INTO Patient VALUES ('BN01', 'Hoang Van An', '2000-01-01', 'Male', 'Dian, Binh Duong', 'an@gmail.com');
INSERT INTO Patient_Account VALUES ('BN01', 'ACC_BN01'); -- Gia su co ACC_BN01 trong User_Account

-- 5. Cơ sở vật chất
INSERT INTO Room VALUES ('K01', 'P101', 'Phong Kham 1', 'Clinic', 2, 'Available');
INSERT INTO Bed VALUES ('K01', 'P101', 'B01', 'Available');

-- 6. Ca làm việc & Phân ca
INSERT INTO Work_Shift VALUES ('WS01', '2026-05-10 07:00:00', '2026-05-10 15:00:00', 'Sang');
INSERT INTO Participate_In VALUES ('ST01', 'WS01', 8.0, '2026-05-10 07:00:00', '2026-05-10 15:00:00');

-- 7. Ca khám
INSERT INTO Appointment VALUES ('AP01', '2026-05-10 08:00:00', '2026-05-10 09:00:00', 'Tong quat', 'Done', 'ST01', 'K01', 'P101');
INSERT INTO Sign_Up_For VALUES ('BN01', 'AP01');

-- 8. Thuốc & Dịch vụ
INSERT INTO Medicine VALUES ('M01', 'Paracetamol', 'Vien', 'VN Pharma', 1500, '2030-12-31');
INSERT INTO Medicine VALUES ('M_EXP', 'Thuoc Het Han', 'Goi', 'Hat Tay', 5000, '2020-01-01');
INSERT INTO Services VALUES ('S01', 'Xet nghiem mau', 'Lab', 250000, 'Kiem tra cong thuc mau');

-- 9. Đơn thuốc & Hồ sơ
INSERT INTO Prescription VALUES ('PR01', '2026-05-10', 'Uong sau khi an no', 'ST01', 'ST02');
INSERT INTO Medical_Record VALUES ('MR01', '2026-05-10 08:30:00', 'Cam cum nhe', 'Sot cao, ho', 'BN01', 'AP01', 'PR01');

-- 10. Chi tiết điều trị & Hóa đơn
INSERT INTO Include_Service VALUES ('MR01', 'S01');
INSERT INTO Contain VALUES ('PR01', 'M01', 10, '2 vien/ngay');
INSERT INTO Bill VALUES ('B01', '2026-05-10 10:00:00', 'Paid', 'Banking', 265000, 'BN01', 'MR01', 'ST03');


-- TEST TRIGGER 1: Bệnh nhân trùng lịch khám
INSERT INTO Appointment
VALUES ('AP_FAIL', '2026-05-10 08:15:00', '2026-05-10 09:15:00', 'Tong quat', 'Pending', 'ST01', 'K01', 'P101');
INSERT INTO Sign_Up_For
VALUES ('BN01', 'AP_FAIL');

-- TEST TRIGGER 2: Nhân viên trùng ca làm việc trong ngày
INSERT INTO Work_Shift VALUES ('WS02', '2026-05-10 08:00:00', '2026-05-10 16:00:00', 'HanhChinh');
INSERT INTO Participate_In VALUES ('ST01', 'WS02', 8.0, '2026-05-10 08:00:00', NULL);

-- TEST TRIGGER 3: 1 ca khám chỉ dành cho 1 bệnh nhân
INSERT INTO Sign_Up_For VALUES ('BN02', 'AP01');

-- TEST TRIGGER 4: Ca khám phải có bác sĩ
INSERT INTO Appointment VALUES ('AP_NO_DOC', '2026-05-10 13:00:00', '2026-05-10 14:00:00', 'Kham', 'Pending', NULL, 'K01', 'R01');

-- TEST TRIGGER 5: Bác sĩ khám trái khoa
INSERT INTO Department VALUES ('K02', 'Ngoai Khoa', 'Surgery', 'Area B');
INSERT INTO Room VALUES ('K02', 'R02', 'Phong 201', 'Exam', 5, 'Available');
INSERT INTO Appointment VALUES ('AP_WRONG_K', '2026-05-10 15:00:00', '2026-05-10 16:00:00', 'Kham', 'Pending', 'ST01', 'K02', 'R02');

-- TEST TRIGGER 6: Bác sĩ kê đơn không phải người khám
INSERT INTO User_Account VALUES ('ACC_DX', 'docx', '123', 'Active', 'Doctor');
INSERT INTO Staff VALUES ('STX', 'Doctor X', 'Male', '1980-01-01', 'ACC_DX', 'K01');
INSERT INTO Doctor VALUES ('STX', 'MD', 'Test');
INSERT INTO Prescription VALUES ('PR_WRONG', '2026-05-10', 'Wrong doctor', 'STX', 'ST02');
UPDATE Medical_Record
SET prescription_id = 'PR_WRONG'
WHERE id = 'MR01';

-- TEST TRIGGER 7: Phải có chẩn đoán mới được kê đơn
UPDATE Medical_Record
SET diagnosis = NULL WHERE id = 'MR01';

-- TEST TRIGGER 8: Kê thuốc hết hạn
INSERT INTO Contain(prescription_id, medicine_id, quantity)
VALUES ('PR01', 'M_EXP', 5);

-- TEST TRIGGER 9: Xuất hóa đơn cho hồ sơ trống
INSERT INTO Bill VALUES ('B_EMPTY', '2026-05-10 12:00:00', 'Paid', 'Cash', 50000, 'BN01', 'MR_TEST', 'ST03');

-- TEST TRIGGER 10: Tài khoản Locked không được cập nhật
UPDATE User_Account SET status = 'Locked' WHERE id = 'ACC01';
UPDATE User_Account SET password = 'newpassword' WHERE id = 'ACC01';