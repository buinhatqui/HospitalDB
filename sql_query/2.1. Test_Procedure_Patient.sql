-- =========================================
-- TEST 1: Thêm bệnh nhân hợp lệ
-- Mong đợi: INSERT thành công
-- =========================================
CALL sp_InsertPatient(
    'BN99',
    'Nguyen Van Test',
    '2001-05-20',
    'Male',
    'Thu Duc, Ho Chi Minh',
    'test99@gmail.com'
);

-- =========================================
-- TEST 2: Trùng mã bệnh nhân
-- Mong đợi: Báo lỗi duplicate ID
-- =========================================
CALL sp_InsertPatient(
    'BN99',
    'Duplicate ID',
    '2000-01-01',
    'Male',
    'HCM',
    'duplicate@gmail.com'
);

-- =========================================
-- TEST 3: Ngày sinh lớn hơn hiện tại
-- Mong đợi: Báo lỗi ngày sinh không hợp lệ
-- =========================================
CALL sp_InsertPatient(
    'BN97',
    'Future Person',
    '2030-01-01',
    'Male',
    'Da Nang',
    'future@gmail.com'
);

-- =========================================
-- TEST 4: Giới tính không hợp lệ
-- Mong đợi: Báo lỗi gender
-- =========================================
CALL sp_InsertPatient(
    'BN96',
    'Alex',
    '2000-01-01',
    'Unknown',
    'Can Tho',
    'alex@gmail.com'
);

-- =========================================
-- TEST 5: Email sai định dạng
-- Mong đợi: Báo lỗi email không hợp lệ
-- =========================================
CALL sp_InsertPatient(
    'BN98',
    'Tran Thi Loi',
    '2002-01-01',
    'Female',
    'Bien Hoa, Dong Nai',
    'email_sai@@gmail.com'
);

-- =========================================
-- TEST 6: Trùng email
-- Mong đợi: Báo lỗi duplicate email
-- =========================================
CALL sp_InsertPatient(
    'BN95',
    'Duplicate Email',
    '2000-01-01',
    'Female',
    'HCM',
    'test99@gmail.com'
);

-- =========================================
-- TEST 7: Cập nhật toàn bộ thông tin bệnh nhân
-- Mong đợi: UPDATE thành công
-- =========================================
CALL sp_UpdatePatient(
    'BN99',
    '1999-09-09',
    'Female',
    'District 1, Ho Chi Minh',
    'updated_bn99@gmail.com'
);

-- =========================================
-- TEST 8: Cập nhật từng phần (partial update)
-- Chỉ cập nhật ngày sinh
-- =========================================
CALL sp_UpdatePatient(
    'BN99',
    '1999-09-27',
    NULL,
    NULL,
    NULL
);

-- =========================================
-- TEST 9: Update ngày sinh không hợp lệ
-- Mong đợi: Báo lỗi DOB
-- =========================================
CALL sp_UpdatePatient(
    'BN02',
    '2040-01-01',
    NULL,
    NULL,
    NULL
);

-- =========================================
-- TEST 10: Cập nhật từng phần (partial update)
-- Chỉ cập nhật địa chỉ
-- Mong đợi: Chỉ address thay đổi
-- =========================================
CALL sp_UpdatePatient(
    'BN99',
    NULL,
    NULL,
    'Ha Noi',
    NULL
);

-- =========================================
-- TEST 11: Update email bị trùng
-- Mong đợi: Báo lỗi duplicate email
-- =========================================
CALL sp_UpdatePatient(
    'BN99',
    NULL,
    NULL,
    NULL,
    'an.nguyen@gmail.com'
);

-- =========================================
-- TEST 12: Update email sai định dạng
-- Mong đợi: Báo lỗi email không hợp lệ
-- =========================================
CALL sp_UpdatePatient(
    'BN99',
    NULL,
    NULL,
    NULL,
    'an.nguyen@@gmail.com'
);

-- =========================================
-- TEST 13: Chỉ cập nhật email
-- =========================================
CALL sp_UpdatePatient(
    'BN99',
    NULL,
    NULL,
    NULL,
    'helloworld@gmail.com'
);

-- =========================================
-- TEST 14: Update bệnh nhân không tồn tại
-- Mong đợi: Báo lỗi không tìm thấy
-- =========================================
CALL sp_UpdatePatient(
    'BN404',
    '2000-01-01',
    'Male',
    'HCM',
    'someone@gmail.com'
);

-- =========================================
-- TEST 15: Xóa bệnh nhân chưa có dữ liệu liên quan
-- Mong đợi: DELETE thành công
-- =========================================
CALL sp_DeletePatient('BN99');

-- =========================================
-- TEST 16: Xóa bệnh nhân không tồn tại
-- Mong đợi: Báo lỗi không tìm thấy patient
-- =========================================
CALL sp_DeletePatient('BN404');

-- =========================================
-- TEST 17: Xóa bệnh nhân đã có hồ sơ bệnh án
-- Mong đợi: Báo lỗi không thể xóa
-- =========================================
CALL sp_DeletePatient('BN01');