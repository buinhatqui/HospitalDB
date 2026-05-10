package com.example.hospital.service;

import com.example.hospital.dto.request.PatientCreateRequest;
import com.example.hospital.dto.request.PatientUpdateRequest;
import com.hospital.backend.dto.response.appointment.AppointmentResponse;
import com.hospital.backend.dto.response.inpatient.CurrentInpatientResponse;
import com.example.hospital.dto.response.PatientBillResponse;
import com.example.hospital.entity.Patient;
import com.example.hospital.repository.PatientRepository;
import jakarta.transaction.Transactional;
import lombok.AccessLevel;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import org.springframework.stereotype.Service;

import java.sql.Timestamp;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;

@Service
@RequiredArgsConstructor
@FieldDefaults(level = AccessLevel.PRIVATE, makeFinal = true)
public class PatientService {

    PatientRepository patientRepository;

    // =====================================================
    // 3.1 - CRUD PATIENT
    // =====================================================

    @Transactional
    public void createPatient(PatientCreateRequest request) {

        patientRepository.insertPatient(
                request.getId(),
                request.getName(),
                request.getDob(),
                request.getGender(),
                request.getAddress(),
                request.getEmail()
        );
    }

    @Transactional
    public void updatePatient(
            String id,
            PatientUpdateRequest request
    ) {

        if (id == null || id.isBlank()) {
            throw new RuntimeException(
                    "Mã bệnh nhân không được để trống"
            );
        }

        patientRepository.updatePatient(
                id,
                request.getDob(),
                request.getGender(),
                request.getAddress(),
                request.getEmail()
        );
    }

    @Transactional
    public void deletePatient(String id) {

        if (id == null || id.isBlank()) {
            throw new RuntimeException(
                    "Mã bệnh nhân không được để trống"
            );
        }

        patientRepository.deletePatientProcedure(id);
    }

    // =====================================================
    // GET PATIENT
    // =====================================================

    public List<Patient> getPatients() {
        return patientRepository.findAll();
    }

    public Patient getPatient(String id) {

        if (id == null || id.isBlank()) {
            throw new RuntimeException(
                    "Mã bệnh nhân không được để trống"
            );
        }

        return patientRepository.findById(id)
                .orElseThrow(() ->
                        new RuntimeException(
                                "Không tìm thấy bệnh nhân"
                        )
                );
    }

    // =====================================================
    // 3.2 - APPOINTMENT SEARCH
    // =====================================================

    public List<AppointmentResponse> searchAppointments(
            String doctorId,
            LocalDate date
    ) {

        if (doctorId == null || doctorId.isBlank()) {
            throw new RuntimeException(
                    "Mã bác sĩ không được để trống"
            );
        }

        if (date == null) {
            throw new RuntimeException(
                    "Ngày khám không được để trống"
            );
        }

        List<Object[]> rows =
                patientRepository.getAppointmentsByDoctorAndDate(
                        doctorId,
                        date
                );

        return rows.stream()
                .map(row -> AppointmentResponse.builder()
                        .appointmentId((String) row[0])
                        .startTime(toLocalDateTime(row[1]))
                        .endTime(toLocalDateTime(row[2]))
                        .status((String) row[3])
                        .doctorName((String) row[4])
                        .roomName((String) row[5])
                        .departmentName((String) row[6])
                        .build())
                .toList();
    }

    // =====================================================
    // 3.2 - CURRENT INPATIENTS
    // =====================================================

    public List<CurrentInpatientResponse> getCurrentInpatients(
            String departmentId
    ) {

        if (departmentId == null || departmentId.isBlank()) {
            throw new RuntimeException(
                    "Mã khoa không được để trống"
            );
        }

        List<Object[]> rows =
                patientRepository.getCurrentInpatients(
                        departmentId
                );

        return rows.stream()
                .map(row -> CurrentInpatientResponse.builder()
                        .patientId((String) row[0])
                        .patientName((String) row[1])
                        .roomName((String) row[2])
                        .bedId((String) row[3])
                        .admissionTime(toLocalDateTime(row[4]))
                        .build())
                .toList();
    }

    // =====================================================
    // 3.2 - PATIENT TOTAL BILL
    // =====================================================

    public List<PatientBillResponse> getPatientBills(
            LocalDate startDate,
            LocalDate endDate
    ) {

        if (startDate == null || endDate == null) {
            throw new RuntimeException(
                    "Ngày bắt đầu và ngày kết thúc không được để trống"
            );
        }

        if (endDate.isBefore(startDate)) {
            throw new RuntimeException(
                    "Ngày kết thúc không được nhỏ hơn ngày bắt đầu"
            );
        }

        List<Object[]> rows =
                patientRepository.getPatientTotalBill(
                        startDate,
                        endDate
                );

        return rows.stream()
                .map(row -> PatientBillResponse.builder()
                        .patientId((String) row[0])
                        .name((String) row[1])
                        .totalSpent(
                                row[2] == null
                                        ? 0
                                        : (int) ((Number) row[2]).doubleValue()
                        )
                        .build())
                .toList();
    }

    // =====================================================
    // 3.3 - COUNT SERVICE BY TYPE
    // =====================================================

    public Integer countServiceByType(
            String patientId,
            String serviceType
    ) {

        if (patientId == null || patientId.isBlank()) {
            throw new RuntimeException(
                    "Mã bệnh nhân không được để trống"
            );
        }

        if (serviceType == null || serviceType.isBlank()) {
            throw new RuntimeException(
                    "Loại dịch vụ không được để trống"
            );
        }

        return patientRepository.countServiceByType(
                patientId,
                serviceType
        );
    }

    // =====================================================
    // 3.3 - COUNT WORKING DAYS
    // =====================================================

    public Integer countWorkingDays(String staffId) {

        if (staffId == null || staffId.isBlank()) {
            throw new RuntimeException(
                    "Mã nhân viên không được để trống"
            );
        }

        return patientRepository.countWorkingDays(staffId);
    }

    // =====================================================
    // UTIL
    // =====================================================

    private LocalDateTime toLocalDateTime(Object value) {

        if (value == null) {
            return null;
        }

        if (value instanceof Timestamp timestamp) {
            return timestamp.toLocalDateTime();
        }

        return (LocalDateTime) value;
    }
}
