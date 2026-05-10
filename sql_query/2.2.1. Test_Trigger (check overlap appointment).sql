-- =========================================
-- TEST 1: Bác sĩ bị trùng lịch khám
-- ST01 đã có lịch:
-- 2026-05-01 08:00 -> 09:00
-- Mong đợi:
-- Báo lỗi:appointment_overlap
-- "Lỗi: Bác sĩ đã có lịch khám trong khoảng thời gian này."
-- =========================================
INSERT INTO Appointment
VALUES (
    'AP99',
    '2026-05-01 08:30:00',
    '2026-05-01 09:30:00',
    'Exam',
    'Pending',
    'ST01',
    'K01',
    'R01'
);

-- =========================================
-- TEST: UPDATE gây trùng lịch khám bác sĩ
-- AP01 của ST01: 2026-05-01 08:00 -> 09:00
-- Tạo AP100 không trùng trước Sau đó UPDATE để bị overlap
-- Mong đợi: "Lỗi: Bác sĩ đã có lịch khám trong khoảng thời gian này."
-- =========================================

-- Tạo appointment hợp lệ trước
INSERT INTO Appointment
VALUES (
    'AP100',
    '2026-05-01 10:00:00',
    '2026-05-01 11:00:00',
    'Exam',
    'Pending',
    'ST01',
    'K01',
    'R01'
);

-- UPDATE gây overlap với AP01
UPDATE Appointment
SET
    start_time = '2026-05-01 08:30:00',
    end_time   = '2026-05-01 09:30:00'
WHERE id = 'AP100';