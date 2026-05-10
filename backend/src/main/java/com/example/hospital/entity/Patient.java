package com.example.hospital.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import lombok.*;
import lombok.experimental.FieldDefaults;

import java.time.LocalDate;

@Entity(name = "Patient")
@Table(name = "`Patient`")
@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder(toBuilder = true)
@FieldDefaults(level = AccessLevel.PRIVATE)
public class Patient {
    @Id
    String id;
    String name;
    @Column(name = "date_of_birth")
    LocalDate dateOfBirth;
    String gender;
    String address;
    String email;
}
