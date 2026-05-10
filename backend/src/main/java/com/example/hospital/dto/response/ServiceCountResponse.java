package com.hospital.backend.dto.response.statistics;

import lombok.*;
import lombok.experimental.FieldDefaults;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
@FieldDefaults(level = AccessLevel.PRIVATE)
public class ServiceCountResponse {

    String patientId;

    String serviceType;

    Integer totalServices;
}