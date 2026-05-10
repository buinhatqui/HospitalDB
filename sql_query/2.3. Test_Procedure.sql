-- =====================================================
-- TEST GetAppointmentsByDoctorAndDate
-- =====================================================

-- TEST 1: Thành công
-- Mong đợi:
-- Hiển thị danh sách lịch khám của ST01 trong ngày 2026-05-01
CALL GetAppointmentsByDoctorAndDate(
    'ST01',
    '2026-05-01'
);

-- TEST 2: doctor_id bị NULL
-- Mong đợi:
-- "Lỗi: Mã bác sĩ không được để trống."
CALL GetAppointmentsByDoctorAndDate(
    NULL,
    '2026-05-01'
);

-- TEST 3: date bị NULL
-- Mong đợi:
-- "Lỗi: Ngày khám không được để trống."
CALL GetAppointmentsByDoctorAndDate(
    'ST01',
    NULL
);

-- TEST 4: doctor_id không tồn tại
-- Mong đợi:
-- "Lỗi: Mã bác sĩ không tồn tại."
CALL GetAppointmentsByDoctorAndDate(
    'ST999',
    '2026-05-01'
);

-- =====================================================
-- TEST GetCurrentInpatients
-- =====================================================

-- TEST 5: Thành công
-- Mong đợi:
-- Hiển thị danh sách bệnh nhân đang nằm viện ở khoa K01
CALL GetCurrentInpatients(
    'K01'
);

-- TEST 6: department_id bị NULL
-- Mong đợi:
-- "Lỗi: Mã khoa không được để trống."
CALL GetCurrentInpatients(
    NULL
);

-- TEST 7: department_id không tồn tại
-- Mong đợi:
-- "Lỗi: Mã khoa không tồn tại."
CALL GetCurrentInpatients(
    'K999'
);

-- =====================================================
-- TEST GetPatientTotalBill
-- =====================================================

-- TEST 8: Thành công
-- Mong đợi:
-- Hiển thị tổng chi phí bệnh nhân từ 2026-05-01 đến 2026-05-07
CALL GetPatientTotalBill(
    '2026-05-01',
    '2026-05-07'
);

-- TEST 9: start_date bị NULL
-- Mong đợi:
-- "Lỗi: Ngày bắt đầu không được để trống."
CALL GetPatientTotalBill(
    NULL,
    '2026-05-07'
);

-- TEST 10: end_date bị NULL
-- Mong đợi:
-- "Lỗi: Ngày kết thúc không được để trống."
CALL GetPatientTotalBill(
    '2026-05-01',
    NULL
);

-- TEST 11: start_date > end_date
-- Mong đợi:
-- "Lỗi: Ngày bắt đầu không được lớn hơn ngày kết thúc."
CALL GetPatientTotalBill(
    '2026-05-10',
    '2026-05-01'
);