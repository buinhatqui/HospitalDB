USE HospitalDB;

-- =====================================================
-- TEST FUNCTION: count_service_by_type
-- =====================================================

-- TEST 1: Thành công
-- Mong đợi:
-- Trả về số lượng dịch vụ loại Imaging của BN01
SELECT count_service_by_type(
    'BN01',
    'Imaging'
) AS imaging_service_count;

-- TEST 2: Bệnh nhân có dùng dịch vụ loại General
-- Mong đợi:
-- Trả về >= 1 nếu có dùng
SELECT count_service_by_type(
    'BN03',
    'General'
) AS general_service_count;

-- TEST 3: Loại dịch vụ không tồn tại
-- Mong đợi:
-- Trả về 0
SELECT count_service_by_type(
    'BN01',
    'UnknownType'
) AS invalid_type_count;

-- TEST 4: patient_id bị NULL
-- Mong đợi:
-- Trả về 0
SELECT count_service_by_type(
    NULL,
    'Imaging'
) AS null_patient_result;

-- TEST 5: type bị NULL
-- Mong đợi:
-- Trả về 0
SELECT count_service_by_type(
    'BN01',
    NULL
) AS null_type_result;

-- =====================================================
-- TEST FUNCTION: count_working_days
-- =====================================================

-- TEST 6: Thành công
-- Mong đợi:
-- Trả về số ngày đi làm của ST01
SELECT count_working_days(
    'ST01'
) AS working_days;

-- TEST 7: Nhân viên có nhiều ca trong nhiều ngày
-- Mong đợi:
-- Trả về số ngày DISTINCT
SELECT count_working_days(
    'ST15'
) AS distinct_working_days;

-- TEST 8: staff_id không tồn tại
-- Mong đợi:
-- Trả về 0
SELECT count_working_days(
    'ST999'
) AS invalid_staff_result;

-- TEST 9: staff_id bị NULL
-- Mong đợi:
-- Trả về 0
SELECT count_working_days(
    NULL
) AS null_staff_result;