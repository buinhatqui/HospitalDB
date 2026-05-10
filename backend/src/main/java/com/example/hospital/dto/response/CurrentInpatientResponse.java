package com.hospital.backend.dto.response.inpatient;

import lombok.*;
import lombok.experimental.FieldDefaults;

import java.time.LocalDateTime;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
@FieldDefaults(level = AccessLevel.PRIVATE)
public class CurrentInpatientResponse {
    String patientId;
    String patientName;
    String roomName;
    String bedId;
    LocalDateTime admissionTime;
}