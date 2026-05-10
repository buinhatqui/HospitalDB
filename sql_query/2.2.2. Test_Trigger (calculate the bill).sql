USE HospitalDB;

-- =========================================================
-- TEST DATA FOR TRIGGER 2.2.2
-- Kiểm tra trigger cập nhật total_cost của Bill
-- =========================================================

-- Tạo dữ liệu bệnh nhân và ca khám
INSERT INTO Patient VALUES ('BN21', 'Test BN21', '2000-01-01', 'Male', 'HCM', 'bn21@gmail.com');

INSERT INTO Appointment VALUES (
    'A21',
    '2026-05-10 08:00:00',
    '2026-05-10 09:00:00',
    'CHECKUP',
    'DONE',
    'ST01',
    'K01',
    'R01'
);

INSERT INTO Sign_Up_For VALUES ('BN21', 'A21');

INSERT INTO Prescription VALUES (
    'PR31',
    '2026-05-10',
    'test prescription',
    'ST01',
    'ST02'
);

INSERT INTO Medical_Record VALUES (
    'MR31',
    '2026-05-10 09:10:00',
    'flu',
    'fever',
    'BN21',
    'A21',
    'PR31'
);

-- Thêm thuốc ban đầu
INSERT INTO Contain VALUES ('PR31', 'M01', 2, '2 pills/day');
INSERT INTO Contain VALUES ('PR31', 'M14', 1, '1 injection');

-- Thêm dịch vụ ban đầu
INSERT INTO Include_Service VALUES ('MR31', 'S01');
INSERT INTO Include_Service VALUES ('MR31', 'S02');

-- Khởi tạo bill
INSERT INTO Bill VALUES (
    'B21',
    '2026-05-10 10:00:00',
    'PENDING',
    'CASH',
    0,
    'BN21',
    'MR31',
    'ST03'
);

-- =========================================================
-- TEST 1:
-- Kiểm tra total_cost ban đầu
-- Mong đợi: total_cost = tổng tiền thuốc + dịch vụ hiện có
-- =========================================================
SELECT *
FROM Bill
WHERE id = 'B21';

-- =========================================================
-- TEST 2:
-- INSERT thêm dịch vụ
-- Trigger: trg_service_insert_update_bill
-- Mong đợi: total_cost tăng tương ứng giá dịch vụ S03
-- =========================================================
INSERT INTO Include_Service VALUES ('MR31', 'S03');

SELECT *
FROM Bill
WHERE id = 'B21';

-- =========================================================
-- TEST 3:
-- DELETE dịch vụ
-- Trigger: trg_service_delete_update_bill
-- Mong đợi: total_cost giảm tương ứng giá dịch vụ S01
-- =========================================================
DELETE FROM Include_Service
WHERE medical_record_id = 'MR31' AND services_id = 'S01';

SELECT *
FROM Bill
WHERE id = 'B21';

-- =========================================================
-- TEST 4:
-- INSERT thêm thuốc
-- Trigger: trg_medicine_insert_update_bill
-- Mong đợi: total_cost tăng theo giá thuốc M02
-- =========================================================
INSERT INTO Contain VALUES ('PR31', 'M02', 1, '1 pill/day');

SELECT *
FROM Bill
WHERE id = 'B21';

-- =========================================================
-- TEST 5:
-- DELETE thuốc
-- Trigger: trg_medicine_delete_bill
-- Mong đợi: total_cost giảm theo giá thuốc M01
-- =========================================================
DELETE FROM Contain
WHERE prescription_id = 'PR31' AND medicine_id = 'M01';

SELECT *
FROM Bill
WHERE id = 'B21';