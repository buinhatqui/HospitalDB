package com.hospital.backend.dto.response.patient;

import lombok.*;
import lombok.experimental.FieldDefaults;

import java.time.LocalDate;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
@FieldDefaults(level = AccessLevel.PRIVATE)
public class PatientResponse {
    String id;
    String name;
    LocalDate dateOfBirth;
    String gender;
    String address;
    String email;
}