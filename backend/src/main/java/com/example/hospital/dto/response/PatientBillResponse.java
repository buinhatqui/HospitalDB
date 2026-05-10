package com.example.hospital.dto.response;

import lombok.*;
import lombok.experimental.FieldDefaults;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
@FieldDefaults(level = AccessLevel.PRIVATE)
public class PatientBillResponse {
    private String patientId;
    private String name;
    private Integer totalSpent;
}