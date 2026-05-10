package com.hospital.backend.dto.response.appointment;

import lombok.*;
import lombok.experimental.FieldDefaults;

import java.time.LocalDateTime;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
@FieldDefaults(level = AccessLevel.PRIVATE)
public class AppointmentResponse {
    String appointmentId;
    LocalDateTime startTime;
    LocalDateTime endTime;
    String status;
    String doctorName;
    String roomName;
    String departmentName;
}