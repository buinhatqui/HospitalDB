package com.example.hospital.repository;

import com.example.hospital.entity.Patient;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.jpa.repository.query.Procedure;
import org.springframework.data.repository.query.Param;

import java.time.LocalDate;
import java.util.List;

public interface PatientRepository extends JpaRepository<Patient, String> {

    // =====================================================
    // 3.1 - CRUD PROCEDURES
    // =====================================================

    @Procedure(procedureName = "sp_InsertPatient")
    void insertPatient(
            @Param("p_id") String id,
            @Param("p_name") String name,
            @Param("p_dob") LocalDate dob,
            @Param("p_gender") String gender,
            @Param("p_address") String address,
            @Param("p_email") String email
    );

    @Procedure(procedureName = "sp_UpdatePatient")
    void updatePatient(
            @Param("p_id") String id,
            @Param("p_new_dob") LocalDate dob,
            @Param("p_new_gender") String gender,
            @Param("p_new_address") String address,
            @Param("p_new_email") String email
    );

    @Procedure(procedureName = "sp_DeletePatient")
    void deletePatientProcedure(
            @Param("p_id") String id
    );

    // =====================================================
    // 3.2 - APPOINTMENT SEARCH
    // =====================================================

    @Query(
            value = """
                    CALL GetAppointmentsByDoctorAndDate(
                        :p_doctor_id,
                        :p_date
                    )
                    """,
            nativeQuery = true
    )
    List<Object[]> getAppointmentsByDoctorAndDate(
            @Param("p_doctor_id") String doctorId,
            @Param("p_date") LocalDate date
    );

    // =====================================================
    // 3.2 - CURRENT INPATIENTS
    // =====================================================

    @Query(
            value = """
                    CALL GetCurrentInpatients(
                        :p_department_id
                    )
                    """,
            nativeQuery = true
    )
    List<Object[]> getCurrentInpatients(
            @Param("p_department_id") String departmentId
    );

    // =====================================================
    // 3.2 - PATIENT TOTAL BILL
    // =====================================================

    @Query(
            value = """
                    CALL GetPatientTotalBill(
                        :p_start_date,
                        :p_end_date
                    )
                    """,
            nativeQuery = true
    )
    List<Object[]> getPatientTotalBill(
            @Param("p_start_date") LocalDate startDate,
            @Param("p_end_date") LocalDate endDate
    );

    // =====================================================
    // 3.3 - FUNCTION: COUNT SERVICE BY TYPE
    // =====================================================

    @Query(
            value = """
                    SELECT count_service_by_type(
                        :p_patient_id,
                        :p_type
                    )
                    """,
            nativeQuery = true
    )
    Integer countServiceByType(
            @Param("p_patient_id") String patientId,
            @Param("p_type") String serviceType
    );

    // =====================================================
    // 3.3 - FUNCTION: COUNT WORKING DAYS
    // =====================================================

    @Query(
            value = """
                    SELECT count_working_days(
                        :p_staff_id
                    )
                    """,
            nativeQuery = true
    )
    Integer countWorkingDays(
            @Param("p_staff_id") String staffId
    );

    // =====================================================
    // EXTRA
    // =====================================================

    boolean existsByEmail(String email);
}