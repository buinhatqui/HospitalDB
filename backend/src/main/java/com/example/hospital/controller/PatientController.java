package com.example.hospital.controller;

import com.example.hospital.dto.request.PatientCreateRequest;
import com.example.hospital.dto.request.PatientUpdateRequest;
import com.example.hospital.dto.response.ApiResponse;
import com.hospital.backend.dto.response.appointment.AppointmentResponse;
import com.hospital.backend.dto.response.inpatient.CurrentInpatientResponse;
import com.example.hospital.dto.response.PatientBillResponse;
import com.example.hospital.entity.Patient;
import com.example.hospital.service.PatientService;
import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import lombok.AccessLevel;
import lombok.RequiredArgsConstructor;
import lombok.experimental.FieldDefaults;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDate;
import java.util.List;

@Validated
@RestController
@RequiredArgsConstructor
@FieldDefaults(level = AccessLevel.PRIVATE, makeFinal = true)
public class PatientController {

    PatientService patientService;

    // =====================================================
    // 3.1 - PATIENT CRUD
    // =====================================================
    @GetMapping("/patients")
    public ApiResponse<List<Patient>> getPatients() {

        return ApiResponse.<List<Patient>>builder()
                .code(1000)
                .message("Lấy danh sách bệnh nhân thành công")
                .result(patientService.getPatients())
                .build();
    }

    @GetMapping("/patients/{id}")
    public ApiResponse<Patient> getPatient(
            @PathVariable("id")
            String id
    ) {

        return ApiResponse.<Patient>builder()
                .code(1000)
                .message("Lấy thông tin bệnh nhân thành công")
                .result(patientService.getPatient(id))
                .build();
    }

    @PostMapping("/patients")
    public ApiResponse<Void> createPatient(
            @RequestBody
            @Valid
            PatientCreateRequest request
    ) {

        patientService.createPatient(request);

        return ApiResponse.<Void>builder()
                .code(1000)
                .message("Thêm bệnh nhân thành công")
                .build();
    }

    @PutMapping("/patients/{id}")
    public ApiResponse<Void> updatePatient(
            @PathVariable("id")
            String id,

            @RequestBody
            @Valid
            PatientUpdateRequest request
    ) {

        patientService.updatePatient(id, request);

        return ApiResponse.<Void>builder()
                .code(1000)
                .message("Cập nhật bệnh nhân thành công")
                .build();
    }

    @DeleteMapping("/patients/{id}")
    public ApiResponse<Void> deletePatient(
            @PathVariable("id")
            String id
    ) {

        patientService.deletePatient(id);

        return ApiResponse.<Void>builder()
                .code(1000)
                .message("Xóa bệnh nhân thành công")
                .build();
    }

    // =====================================================
    // 3.2 - APPOINTMENT SEARCH
    // =====================================================

    @GetMapping("/appointments/search")
    public ApiResponse<List<AppointmentResponse>> searchAppointments(

            @RequestParam
            @NotBlank(message = "Mã bác sĩ không được để trống")
            String doctorId,

            @RequestParam
            LocalDate date
    ) {

        return ApiResponse
                .<List<AppointmentResponse>>builder()
                .code(1000)
                .message("Lấy danh sách lịch khám thành công")
                .result(
                        patientService.searchAppointments(
                                doctorId,
                                date
                        )
                )
                .build();
    }

    // =====================================================
    // 3.2 - CURRENT INPATIENTS
    // =====================================================

    @GetMapping("/inpatients/current")
    public ApiResponse<List<CurrentInpatientResponse>>
    getCurrentInpatients(

            @RequestParam
            @NotBlank(message = "Mã khoa không được để trống")
            String departmentId
    ) {

        return ApiResponse
                .<List<CurrentInpatientResponse>>builder()
                .code(1000)
                .message("Lấy danh sách bệnh nhân nội trú thành công")
                .result(
                        patientService.getCurrentInpatients(
                                departmentId
                        )
                )
                .build();
    }

    // =====================================================
    // 3.2 - PATIENT TOTAL BILL
    // =====================================================

    @GetMapping("/statistics/patient-bills")
    public ApiResponse<List<PatientBillResponse>>
    getPatientBills(

            @RequestParam
            LocalDate startDate,

            @RequestParam
            LocalDate endDate
    ) {

        return ApiResponse
                .<List<PatientBillResponse>>builder()
                .code(1000)
                .message("Lấy thống kê chi phí bệnh nhân thành công")
                .result(
                        patientService.getPatientBills(
                                startDate,
                                endDate
                        )
                )
                .build();
    }

    // =====================================================
    // 3.3 - COUNT SERVICE BY TYPE
    // =====================================================

    @GetMapping("/statistics/service-count")
    public ApiResponse<Integer> countServiceByType(

            @RequestParam
            @NotBlank(message = "Mã bệnh nhân không được để trống")
            String patientId,

            @RequestParam
            @NotBlank(message = "Loại dịch vụ không được để trống")
            String serviceType
    ) {

        return ApiResponse.<Integer>builder()
                .code(1000)
                .message("Đếm số lượng dịch vụ thành công")
                .result(
                        patientService.countServiceByType(
                                patientId,
                                serviceType
                        )
                )
                .build();
    }

    // =====================================================
    // 3.3 - COUNT WORKING DAYS
    // =====================================================
    @GetMapping("/statistics/working-days")
    public ApiResponse<Integer> countWorkingDays(
            @RequestParam
            @NotBlank(message = "Mã nhân viên không được để trống")
            String staffId
    ) {

        return ApiResponse.<Integer>builder()
                .code(1000)
                .message("Đếm số ngày làm việc thành công")
                .result(
                        patientService.countWorkingDays(
                                staffId
                        )
                )
                .build();
    }
}